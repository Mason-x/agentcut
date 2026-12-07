// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Deterministic broadcast audio finishing:
//! - Lookahead speech-triggered sidechain ducking ([`apply_ducking`]).
//! - 4× oversampled true-peak brickwall lookahead limiting ([`limit_true_peak`]).
//! - Closed-loop ITU-R BS.1770-4 loudness normalisation ([`normalize_loudness`]).

use std::collections::VecDeque;

use crate::loudness::{
    LoudnessMetrics, SAMPLE_RATE, TP_CENTRE, TP_TAPS, db_to_linear, linear_to_db,
    measure_stereo_f32, true_peak_envelope,
};
use crate::types::{AudioFinishSpec, DuckingSpec, LoudnessSpec};

/// Outcome of loudness normalisation and true-peak limiting.
#[derive(Clone, Copy, PartialEq, Debug, Default)]
pub struct NormalizeOutcome {
    /// Metrics measured before normalisation.
    pub before: LoudnessMetrics,
    /// Metrics measured after normalisation and limiting.
    pub after: LoudnessMetrics,
    /// Total broadband gain applied in dB (0.0 when untouched or silent).
    pub gain_applied_db: f64,
    /// Peak gain reduction applied by the true-peak limiter in dB (`<= 0.0`).
    pub limiter_max_reduction_db: f64,
}

/// Summary of the complete audio finishing pass (ducking + normalisation).
#[derive(Clone, Copy, PartialEq, Debug, Default)]
pub struct FinishReport {
    /// Whether ducking under speech ran on this mix.
    pub ducking_applied: bool,
    /// Maximum attenuation applied to ducked tracks in dB (`<= 0.0`).
    pub ducking_max_reduction_db: f64,
    /// Whether loudness normalisation ran on this mix.
    pub normalize_applied: bool,
    /// Loudness normalisation metrics, when applied.
    pub normalize: Option<NormalizeOutcome>,
}

/// Applies smooth lookahead sidechain ducking to `ducked` driven by `speech`
/// (both interleaved 48 kHz stereo `f32`).
///
/// Returns the maximum attenuation applied in dB (`<= 0.0`).
pub fn apply_ducking(speech: &[f32], ducked: &mut [f32], spec: &DuckingSpec) -> f64 {
    let frames = (ducked.len() / 2).min(speech.len() / 2);
    if !spec.enabled || frames == 0 || spec.reduction_db >= -1e-6 {
        return 0.0;
    }

    let sr = f64::from(SAMPLE_RATE);
    // 20 ms sliding RMS window on the speech sidechain.
    let rms_win = ((0.020 * sr).round() as usize).max(1);
    let lookahead = ((spec.lookahead_ms * 0.001 * sr).round() as usize).min(frames);
    let hold_frames = (spec.hold_ms * 0.001 * sr).round() as usize;

    let open_thresh_sq = db_to_linear(spec.threshold_db).powi(2);
    // 4 dB hysteresis prevents chatter around the threshold.
    let close_thresh_sq = db_to_linear(spec.threshold_db - 4.0).powi(2);
    let duck_gain = db_to_linear(spec.reduction_db);

    // 1. Sliding mean-square energy of the speech bus.
    let mut rms_sq = vec![0.0_f64; frames];
    let mut sum = 0.0_f64;
    for i in 0..frames {
        let l = f64::from(speech[i * 2]);
        let r = f64::from(speech[i * 2 + 1]);
        let e = 0.5 * (l * l + r * r);
        sum += e;
        if i >= rms_win {
            let ol = f64::from(speech[(i - rms_win) * 2]);
            let or = f64::from(speech[(i - rms_win) * 2 + 1]);
            sum = (sum - 0.5 * (ol * ol + or * or)).max(0.0);
        }
        let denom = (i + 1).min(rms_win) as f64;
        rms_sq[i] = sum / denom;
    }

    // 2. Hysteresis gate with hold + lookahead indexing.
    let mut active = false;
    let mut hold_left = 0usize;
    let attack_tau = (spec.attack_ms * 0.001 * sr).max(1.0);
    let release_tau = (spec.release_ms * 0.001 * sr).max(1.0);
    // Reach ~95% of target within attack_ms / release_ms (3 time constants).
    let alpha_attack = 1.0 - (-3.0 / attack_tau).exp();
    let alpha_release = 1.0 - (-3.0 / release_tau).exp();

    let mut gain = 1.0_f64;
    let mut min_gain = 1.0_f64;

    for i in 0..frames {
        let probe_idx = (i + lookahead).min(frames - 1);
        let energy = rms_sq[probe_idx];
        if energy >= open_thresh_sq {
            active = true;
            hold_left = hold_frames;
        } else if active {
            if energy >= close_thresh_sq {
                hold_left = hold_frames;
            } else if hold_left > 0 {
                hold_left -= 1;
            } else {
                active = false;
            }
        }

        let target = if active { duck_gain } else { 1.0 };
        let alpha = if target < gain {
            alpha_attack
        } else {
            alpha_release
        };
        gain += (target - gain) * alpha;
        min_gain = min_gain.min(gain);

        let g = gain as f32;
        ducked[i * 2] *= g;
        ducked[i * 2 + 1] *= g;
    }

    linear_to_db(min_gain).unwrap_or(spec.reduction_db).min(0.0)
}

/// Lookahead 4× oversampled true-peak brickwall limiter on interleaved stereo
/// 48 kHz `f32` samples.
///
/// Guarantees that the post-limiter 4× oversampled true peak stays at or below
/// `ceiling_dbtp` with smooth 5 ms pre-attack and 80 ms exponential release
/// (no hard clipping or zipper noise). Returns the maximum gain reduction in dB
/// (`<= 0.0`).
pub fn limit_true_peak(stereo: &mut [f32], ceiling_dbtp: f64) -> f64 {
    let frames = stereo.len() / 2;
    if frames == 0 {
        return 0.0;
    }
    let ceiling = db_to_linear(ceiling_dbtp);
    let env = true_peak_envelope(stereo);

    // Fast path: nothing exceeds ceiling.
    let max_tp = env.iter().copied().fold(0.0_f64, f64::max);
    if max_tp <= ceiling {
        return 0.0;
    }

    // Required instantaneous gain at each frame.
    let mut g_req = vec![1.0_f64; frames];
    for i in 0..frames {
        if env[i] > ceiling {
            g_req[i] = (ceiling / env[i]).clamp(0.0, 1.0);
        }
    }

    // Hold each gain trough across the full 12-tap polyphase FIR support
    // (`[i - TP_CENTRE, i + (TP_TAPS - 1 - TP_CENTRE)]` -> radius 6) using an
    // O(N) monotonic deque so the entire oversampling kernel around every peak
    // is scaled uniformly below ceiling.
    let radius = (TP_TAPS - 1 - TP_CENTRE).max(TP_CENTRE); // 6 frames
    let mut g_hold = vec![1.0_f64; frames];
    let mut deque: VecDeque<usize> = VecDeque::with_capacity(radius * 2 + 2);
    // Sliding minimum over `[i.saturating_sub(radius), (i + radius).min(frames - 1)]`.
    let mut right = 0usize;
    for (i, slot) in g_hold.iter_mut().enumerate().take(frames) {
        let want_right = (i + radius).min(frames - 1);
        while right <= want_right {
            while let Some(&back) = deque.back() {
                if g_req[back] >= g_req[right] {
                    deque.pop_back();
                } else {
                    break;
                }
            }
            deque.push_back(right);
            right += 1;
        }
        let min_left = i.saturating_sub(radius);
        while let Some(&front) = deque.front() {
            if front < min_left {
                deque.pop_front();
            } else {
                break;
            }
        }
        *slot = g_req[*deque.front().expect("non-empty window")];
    }

    // Smooth lookahead pre-attack (5 ms = 240 frames) computed in reverse:
    // ensures `g_pre[i] <= g_hold[i]` everywhere while ramping down smoothly
    // ahead of every transient.
    let attack_frames = ((0.005 * f64::from(SAMPLE_RATE)).round() as usize).max(1);
    let attack_slope = 1.0 / (attack_frames as f64);
    let mut g_pre = g_hold;
    for i in (0..frames.saturating_sub(1)).rev() {
        let ramp = (g_pre[i + 1] + attack_slope).min(1.0);
        if ramp < g_pre[i] {
            g_pre[i] = ramp;
        }
    }

    // Smooth 80 ms exponential release in forward pass: never rises above
    // `g_pre[i]`, guaranteeing strict ceiling compliance.
    let release_tau = 0.080 * f64::from(SAMPLE_RATE);
    let alpha_rel = 1.0 - (-1.0 / release_tau).exp();
    let mut g_cur = 1.0_f64;
    let mut min_gain = 1.0_f64;

    for i in 0..frames {
        if g_pre[i] < g_cur {
            g_cur = g_pre[i];
        } else {
            g_cur += (g_pre[i] - g_cur) * alpha_rel;
            if g_cur > g_pre[i] {
                g_cur = g_pre[i];
            }
        }
        min_gain = min_gain.min(g_cur);
        let g = g_cur as f32;
        stereo[i * 2] *= g;
        stereo[i * 2 + 1] *= g;
    }

    linear_to_db(min_gain).unwrap_or(-96.0).min(0.0)
}

/// Normalises interleaved stereo 48 kHz `f32` audio to `spec.target_lufs`
/// (ITU-R BS.1770-4) and limits 4× oversampled true peaks to
/// `spec.true_peak_dbtp - codec_headroom_db`.
///
/// Pass `codec_headroom_db = 0.15` when feeding a lossy AAC/Opus encoder so
/// codec quantization noise does not push peaks past `spec.true_peak_dbtp`, or
/// `0.0` for lossless PCM.
pub fn normalize_loudness(
    stereo: &mut [f32],
    spec: &LoudnessSpec,
    codec_headroom_db: f64,
) -> NormalizeOutcome {
    let before = measure_stereo_f32(stereo);
    if !spec.enabled || stereo.is_empty() {
        return NormalizeOutcome {
            before,
            after: before,
            gain_applied_db: 0.0,
            limiter_max_reduction_db: 0.0,
        };
    }

    let Some(initial_lufs) = before.integrated_lufs else {
        // Silent programme: do not amplify digital noise floor.
        return NormalizeOutcome {
            before,
            after: before,
            gain_applied_db: 0.0,
            limiter_max_reduction_db: 0.0,
        };
    };

    let ceiling_dbtp = (spec.true_peak_dbtp - codec_headroom_db.max(0.0)).max(-12.0);
    let mut total_gain_db = 0.0_f64;
    let mut max_lim_red = 0.0_f64;

    // Closed-loop normalisation (initial gain + up to 2 corrective passes if
    // transient limiting shaved integrated loudness below target).
    let mut current_lufs = initial_lufs;
    for pass in 0..3 {
        let remaining_headroom = (spec.max_gain_db - total_gain_db).max(0.0);
        let needed_db = spec.target_lufs - current_lufs;
        if pass > 0 && needed_db.abs() <= 0.15 {
            break;
        }
        let step_db = needed_db.clamp(-48.0, remaining_headroom);
        if pass > 0 && step_db.abs() < 0.05 {
            break;
        }
        if step_db.abs() > 1e-6 {
            let lin = db_to_linear(step_db) as f32;
            for sample in stereo.iter_mut() {
                *sample *= lin;
            }
            total_gain_db += step_db;
        }
        let red = limit_true_peak(stereo, ceiling_dbtp);
        max_lim_red = max_lim_red.min(red);

        let measured = measure_stereo_f32(stereo);
        match measured.integrated_lufs {
            Some(lufs) => current_lufs = lufs,
            None => break,
        }
    }

    // Final safety ceiling check so true peak never exceeds ceiling_dbtp.
    let final_red = limit_true_peak(stereo, ceiling_dbtp);
    max_lim_red = max_lim_red.min(final_red);
    let after = measure_stereo_f32(stereo);

    NormalizeOutcome {
        before,
        after,
        gain_applied_db: total_gain_db,
        limiter_max_reduction_db: max_lim_red,
    }
}

/// Runs the complete finishing chain over optional separated stems (`speech`,
/// `ducked`, `other`, all interleaved 48 kHz stereo `f32`):
/// 1. Applies speech-triggered ducking to `ducked` when enabled.
/// 2. Sums stems into one stereo master bus.
/// 3. Applies ITU-R BS.1770-4 loudness normalisation + 4× true-peak limiting
///    when enabled.
pub fn finish_mix(
    speech: Option<&[f32]>,
    mut ducked: Option<Vec<f32>>,
    other: Option<&[f32]>,
    spec: &AudioFinishSpec,
    codec_headroom_db: f64,
) -> (Vec<f32>, FinishReport) {
    let mut report = FinishReport::default();

    // 1. Ducking under speech.
    if let (Some(duck_spec), Some(sp), Some(dk)) = (&spec.ducking, speech, ducked.as_deref_mut())
        && duck_spec.enabled
    {
        report.ducking_max_reduction_db = apply_ducking(sp, dk, duck_spec);
        report.ducking_applied = true;
    }

    // 2. Sum all stems into a single interleaved stereo buffer.
    let max_len = [
        speech.map_or(0, <[f32]>::len),
        ducked.as_ref().map_or(0, Vec::len),
        other.map_or(0, <[f32]>::len),
    ]
    .into_iter()
    .max()
    .unwrap_or(0);

    let mut master = vec![0.0_f32; max_len];
    if let Some(sp) = speech {
        for (dst, &src) in master.iter_mut().zip(sp) {
            *dst += src;
        }
    }
    if let Some(dk) = &ducked {
        for (dst, &src) in master.iter_mut().zip(dk) {
            *dst += src;
        }
    }
    if let Some(ot) = other {
        for (dst, &src) in master.iter_mut().zip(ot) {
            *dst += src;
        }
    }

    // 3. Loudness normalisation + 4× true-peak limiting.
    if let Some(norm_spec) = &spec.normalize
        && norm_spec.enabled
    {
        let outcome = normalize_loudness(&mut master, norm_spec, codec_headroom_db);
        report.normalize_applied = true;
        report.normalize = Some(outcome);
    }

    (master, report)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sine_stereo(freq: f64, amp: f64, seconds: f64) -> Vec<f32> {
        let frames = (seconds * f64::from(SAMPLE_RATE)).round() as usize;
        let mut out = Vec::with_capacity(frames * 2);
        for i in 0..frames {
            let t = i as f64 / f64::from(SAMPLE_RATE);
            let s = (amp * (2.0 * std::f64::consts::PI * freq * t).sin()) as f32;
            out.push(s);
            out.push(s);
        }
        out
    }

    fn rms_db(stereo: &[f32], from_s: f64, to_s: f64) -> f64 {
        let i0 = (from_s * f64::from(SAMPLE_RATE)).round() as usize;
        let i1 = ((to_s * f64::from(SAMPLE_RATE)).round() as usize).min(stereo.len() / 2);
        let mut sum = 0.0_f64;
        for i in i0..i1 {
            let l = f64::from(stereo[i * 2]);
            let r = f64::from(stereo[i * 2 + 1]);
            sum += 0.5 * (l * l + r * r);
        }
        let rms = (sum / (i1 - i0).max(1) as f64).sqrt();
        linear_to_db(rms).unwrap_or(-120.0)
    }

    #[test]
    fn normalises_quiet_and_hot_signals_to_minus_14_lufs_and_minus_1_dbtp() {
        // Quiet 1 kHz stereo tone (~-27 LUFS) -> boosted to -14 LUFS.
        let mut quiet = sine_stereo(1000.0, 0.05, 2.0);
        let out = normalize_loudness(&mut quiet, &LoudnessSpec::default(), 0.0);
        let lufs = out.after.integrated_lufs.expect("lufs");
        let tp = out.after.true_peak_dbtp.expect("tp");
        assert!(
            (lufs - (-14.0)).abs() < 0.25,
            "expected ~-14 LUFS, got {lufs}"
        );
        assert!(tp <= -0.99, "expected <= -1.0 dBTP, got {tp}");

        // Hot signal with strong inter-sample peaks -> pulled down and strictly limited.
        let mut hot = sine_stereo(1000.0, 1.5, 2.0);
        // Inject a sharp +6 dB transient impulse burst to stress the true-peak limiter.
        for i in 24_000..24_400 {
            let sign = if (i / 2) % 2 == 0 { 2.0_f32 } else { -2.0_f32 };
            hot[i * 2] = sign;
            hot[i * 2 + 1] = sign;
        }
        let out_hot = normalize_loudness(&mut hot, &LoudnessSpec::default(), 0.0);
        let lufs_h = out_hot.after.integrated_lufs.expect("lufs");
        let tp_h = out_hot.after.true_peak_dbtp.expect("tp");
        assert!(
            (lufs_h - (-14.0)).abs() < 0.35,
            "expected ~-14 LUFS, got {lufs_h}"
        );
        assert!(
            tp_h <= -0.98,
            "true peak exceeded ceiling: got {tp_h:.3} dBTP"
        );
    }

    #[test]
    fn true_peak_limiter_catches_intersample_overshoot() {
        // [+1, +1, -1, -1] at 48 kHz has 0 dBFS sample peak but ~+3 dBTP inter-sample peak!
        let frames = 4800;
        let mut buf = vec![0.0_f32; frames * 2];
        for i in 0..frames {
            let v = if (i / 2) % 2 == 0 { 1.0_f32 } else { -1.0_f32 };
            buf[i * 2] = v;
            buf[i * 2 + 1] = v;
        }
        let before = measure_stereo_f32(&buf).true_peak_dbtp.unwrap();
        assert!(
            before > 2.0,
            "expected > +2 dBTP inter-sample peak, got {before}"
        );
        let red = limit_true_peak(&mut buf, -1.0);
        assert!(red < -3.0, "expected >3 dB limiting, got {red}");
        let after = measure_stereo_f32(&buf).true_peak_dbtp.unwrap();
        assert!(
            after <= -0.99,
            "expected <= -1.0 dBTP after limiting, got {after}"
        );
    }

    #[test]
    fn ducking_attenuates_music_during_speech_and_recovers_afterwards() {
        // 3 seconds total:
        // - Music plays continuously at -12 dBFS (amp ~0.35).
        // - Speech plays during [1.0s, 2.0s) at -12 dBFS.
        let mut music = sine_stereo(220.0, 0.35, 3.0);
        let mut speech = vec![0.0_f32; music.len()];
        let s0 = SAMPLE_RATE as usize;
        let s1 = 2 * SAMPLE_RATE as usize;
        for i in s0..s1 {
            let t = i as f64 / f64::from(SAMPLE_RATE);
            let s = (0.35 * (2.0 * std::f64::consts::PI * 660.0 * t).sin()) as f32;
            speech[i * 2] = s;
            speech[i * 2 + 1] = s;
        }

        let before_mid = rms_db(&music, 1.2, 1.8);
        let spec = DuckingSpec::default(); // -12 dB reduction
        let max_red = apply_ducking(&speech, &mut music, &spec);

        let pre = rms_db(&music, 0.1, 0.8);
        let during = rms_db(&music, 1.2, 1.8);
        let post = rms_db(&music, 2.5, 2.9);

        assert!(
            (pre - before_mid).abs() < 0.2,
            "pre-speech untouched: {pre} vs {before_mid}"
        );
        assert!(
            (during - (before_mid - 12.0)).abs() < 0.8,
            "during speech should duck ~12 dB: before={before_mid:.2}, during={during:.2}"
        );
        assert!(
            (post - before_mid).abs() < 1.0,
            "post-speech should recover: before={before_mid:.2}, post={post:.2}"
        );
        assert!((-12.5..=-11.5).contains(&max_red), "max_red={max_red}");
    }

    #[test]
    fn silence_is_not_boosted_during_normalisation() {
        let mut silence = vec![0.0_f32; SAMPLE_RATE as usize * 2];
        let out = normalize_loudness(&mut silence, &LoudnessSpec::default(), 0.0);
        assert_eq!(out.gain_applied_db, 0.0);
        assert!(silence.iter().all(|&s| s == 0.0));
    }
}
