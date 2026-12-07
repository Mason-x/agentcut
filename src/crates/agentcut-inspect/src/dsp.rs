// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Broadcast audio DSP at 48 kHz stereo:
//! - ITU-R BS.1770-4 / EBU R128 K-weighted integrated loudness (LUFS),
//!   400 ms momentary max, 3 s short-term max, and EBU Tech 3342 loudness
//!   range (LRA).
//! - 4× oversampled polyphase FIR true peak (dBTP).
//! - Silence span detection.
//! - Clipping burst detection.
//! - Cut-boundary step-discontinuity (pop/click) detection.

use agentcut_finish::loudness::{
    db_to_linear, linear_to_db, measure_stereo_f32, true_peak_envelope,
};

use crate::types::{AudioReport, AudioReportOptions, ClippingEvent, SilenceSpan};

/// Sample rate of the engine's audio mixer (`48_000` Hz).
pub const SAMPLE_RATE: u32 = concat_media::audio::MIX_RATE;

/// Default silence threshold in dBFS RMS.
pub const DEFAULT_SILENCE_THRESHOLD_DB: f64 = -50.0;
/// Default minimum silence span duration in seconds.
pub const DEFAULT_MIN_SILENCE_DURATION: f64 = 0.5;
/// Default clipping sample threshold in dBFS (`~0.9943` linear, catches both
/// s16 full-scale rail clipping and float overshoot while leaving `-0.3 dBFS`
/// mastered audio untouched).
pub const DEFAULT_CLIP_THRESHOLD_DBFS: f64 = -0.05;
/// Default minimum single-sample step amplitude for cut-pop detection (~-22 dBFS).
pub const DEFAULT_POP_MIN_STEP: f64 = 0.08;
/// Default minimum ratio of cut step vs surrounding local RMS step delta.
pub const DEFAULT_POP_MIN_RATIO: f64 = 4.0;

/// Converts a linear amplitude (`> 0`) to decibels, returning `None` for zero.
pub fn lin_to_db(amp: f64) -> Option<f64> {
    linear_to_db(amp)
}

/// Converts decibels to linear amplitude.
pub fn db_to_lin(db: f64) -> f64 {
    db_to_linear(db)
}

/// Analyses interleaved stereo 48 kHz float samples (`[L0, R0, L1, R1, ...]`)
/// over timeline window `[from, to)` and returns an [`AudioReport`].
pub fn analyse_stereo_f32(
    interleaved: &[f32],
    from: f64,
    to: f64,
    has_audio: bool,
    options: &AudioReportOptions,
) -> AudioReport {
    let frames = interleaved.len() / 2;
    let sr = f64::from(SAMPLE_RATE);
    let duration = (to - from).max(0.0);

    let silence_threshold_db = options
        .silence_threshold_db
        .unwrap_or(DEFAULT_SILENCE_THRESHOLD_DB);
    let min_silence_duration = options
        .min_silence_duration
        .unwrap_or(DEFAULT_MIN_SILENCE_DURATION)
        .max(0.01);
    let clip_threshold_dbfs = options
        .clip_threshold_dbfs
        .unwrap_or(DEFAULT_CLIP_THRESHOLD_DBFS);
    let clip_lin = db_to_lin(clip_threshold_dbfs);

    if frames == 0 {
        let silences = if duration >= min_silence_duration {
            vec![SilenceSpan {
                start: from,
                end: to,
                duration,
                avg_dbfs: None,
            }]
        } else {
            Vec::new()
        };
        return AudioReport {
            from,
            to,
            duration,
            sample_rate: SAMPLE_RATE,
            has_audio,
            integrated_lufs: None,
            momentary_max_lufs: None,
            short_term_max_lufs: None,
            loudness_range_lu: None,
            true_peak_dbtp: None,
            true_peak_time: None,
            sample_peak_dbfs: None,
            total_clipped_samples: 0,
            silences,
            clipping: Vec::new(),
            ducking_applied: false,
            normalize_applied: false,
            applied_gain_db: None,
        };
    }

    let mut left = Vec::with_capacity(frames);
    let mut right = Vec::with_capacity(frames);
    for pair in interleaved.chunks_exact(2) {
        left.push(pair[0]);
        right.push(pair[1]);
    }

    // 1. ITU-R BS.1770-4 loudness + 4× oversampled true peak via agentcut-finish
    //    (single source of truth shared with the loudness normaliser).
    let metrics = measure_stereo_f32(interleaved);
    let frame_tp = true_peak_envelope(interleaved);
    let (true_peak_idx, true_peak_amp) = frame_tp.iter().copied().enumerate().fold(
        (None, 0.0_f64),
        |(best_idx, best_val), (idx, val)| {
            if val > best_val {
                (Some(idx), val)
            } else {
                (best_idx, best_val)
            }
        },
    );
    let true_peak_time = true_peak_idx
        .filter(|_| true_peak_amp > 1e-10)
        .map(|i| from + (i as f64) / sr);

    // 3. Clipping detection (merged within 50 ms).
    let merge_gap = (0.050 * sr).round() as usize;
    let mut total_clipped_samples: u64 = 0;
    let mut clipping: Vec<ClippingEvent> = Vec::new();
    struct ActiveClip {
        start_idx: usize,
        end_idx: usize,
        peak_sample: f64,
        peak_tp: f64,
        count: u64,
    }
    let mut current: Option<ActiveClip> = None;

    for i in 0..frames {
        let lp = f64::from(left[i]).abs();
        let rp = f64::from(right[i]).abs();
        let tp = frame_tp[i];
        let mut clipped_here: u64 = 0;
        if lp >= clip_lin {
            clipped_here += 1;
        }
        if rp >= clip_lin {
            clipped_here += 1;
        }
        // Also catch pure inter-sample overshoots (> 0 dBTP when clip_threshold <= 0).
        let is_clipped = clipped_here > 0 || (clip_threshold_dbfs <= 0.0 && tp > 1.001);
        if is_clipped {
            total_clipped_samples += clipped_here.max(1);
            let sp = lp.max(rp);
            match &mut current {
                Some(active) if i <= active.end_idx + merge_gap => {
                    active.end_idx = i;
                    active.peak_sample = active.peak_sample.max(sp);
                    active.peak_tp = active.peak_tp.max(tp);
                    active.count += clipped_here.max(1);
                }
                Some(active) => {
                    clipping.push(finalize_clip_event(active, from, sr));
                    *active = ActiveClip {
                        start_idx: i,
                        end_idx: i,
                        peak_sample: sp,
                        peak_tp: tp,
                        count: clipped_here.max(1),
                    };
                }
                None => {
                    current = Some(ActiveClip {
                        start_idx: i,
                        end_idx: i,
                        peak_sample: sp,
                        peak_tp: tp,
                        count: clipped_here.max(1),
                    });
                }
            }
        }
    }
    if let Some(active) = current.as_ref() {
        clipping.push(finalize_clip_event(active, from, sr));
    }

    fn finalize_clip_event(active: &ActiveClip, from: f64, sr: f64) -> ClippingEvent {
        let start = from + (active.start_idx as f64) / sr;
        let end = from + ((active.end_idx + 1) as f64) / sr;
        ClippingEvent {
            start,
            end,
            duration: (end - start).max(0.0),
            peak_dbfs: lin_to_db(active.peak_sample).unwrap_or(0.0),
            peak_dbtp: lin_to_db(active.peak_tp).unwrap_or(0.0),
            clipped_samples: active.count,
        }
    }

    // 4. Silence span detection (10 ms RMS frames = 480 samples at 48 kHz).
    let silences = detect_silences(
        &left,
        &right,
        from,
        silence_threshold_db,
        min_silence_duration,
    );

    AudioReport {
        from,
        to,
        duration,
        sample_rate: SAMPLE_RATE,
        has_audio,
        integrated_lufs: metrics.integrated_lufs,
        momentary_max_lufs: metrics.momentary_max_lufs,
        short_term_max_lufs: metrics.short_term_max_lufs,
        loudness_range_lu: metrics.loudness_range_lu,
        true_peak_dbtp: metrics.true_peak_dbtp,
        true_peak_time,
        sample_peak_dbfs: metrics.sample_peak_dbfs,
        total_clipped_samples,
        silences,
        clipping,
        ducking_applied: false,
        normalize_applied: false,
        applied_gain_db: None,
    }
}

/// Detects contiguous silence spans whose 10 ms stereo RMS stays below
/// `threshold_db` for at least `min_duration` seconds.
fn detect_silences(
    left: &[f32],
    right: &[f32],
    from: f64,
    threshold_db: f64,
    min_duration: f64,
) -> Vec<SilenceSpan> {
    let frames = left.len().min(right.len());
    let sr = f64::from(SAMPLE_RATE);
    let win = (SAMPLE_RATE as usize) / 100; // 10 ms = 480 samples
    let thresh_sq = db_to_lin(threshold_db).powi(2);

    let mut silences = Vec::new();
    let mut run_start: Option<usize> = None;
    let mut run_energy_sum = 0.0_f64;
    let mut run_samples = 0usize;

    let mut pos = 0usize;
    while pos < frames {
        let end = (pos + win).min(frames);
        let len = end - pos;
        let mut sq = 0.0_f64;
        for i in pos..end {
            let l = f64::from(left[i]);
            let r = f64::from(right[i]);
            sq += 0.5 * (l * l + r * r);
        }
        let mean_sq = sq / (len as f64);
        if mean_sq < thresh_sq {
            if run_start.is_none() {
                run_start = Some(pos);
                run_energy_sum = 0.0;
                run_samples = 0;
            }
            run_energy_sum += sq;
            run_samples += len;
        } else if let Some(start_idx) = run_start.take() {
            let start_s = from + (start_idx as f64) / sr;
            let end_s = from + (pos as f64) / sr;
            let dur = end_s - start_s;
            if dur >= min_duration {
                let rms = (run_energy_sum / (run_samples.max(1) as f64)).sqrt();
                silences.push(SilenceSpan {
                    start: start_s,
                    end: end_s,
                    duration: dur,
                    avg_dbfs: lin_to_db(rms),
                });
            }
        }
        pos = end;
    }
    if let Some(start_idx) = run_start {
        let start_s = from + (start_idx as f64) / sr;
        let end_s = from + (frames as f64) / sr;
        let dur = end_s - start_s;
        if dur >= min_duration {
            let rms = (run_energy_sum / (run_samples.max(1) as f64)).sqrt();
            silences.push(SilenceSpan {
                start: start_s,
                end: end_s,
                duration: dur,
                avg_dbfs: lin_to_db(rms),
            });
        }
    }
    silences
}

/// Measurements of a detected waveform discontinuity (pop/click) at a cut.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct PopDetection {
    /// Exact timeline instant of the peak discontinuity, in seconds.
    pub time: f64,
    /// Instantaneous sample-to-sample jump amplitude (`|x[k] - x[k-1]|`).
    pub step_amplitude: f64,
    /// Ratio of `step_amplitude` to the local surrounding RMS sample delta
    /// (capped to `999.0` when the surrounding audio is silent/DC).
    pub local_ratio: f64,
}

/// Inspects an interleaved stereo 48 kHz buffer (starting at timeline `origin`)
/// around `cut_time` for an abrupt waveform step discontinuity (pop/click).
///
/// Looks in a `±6 ms` search window around `cut_time` (absorbing integer-ms
/// `adelay` rounding in the audio mixer) and compares the peak single-sample
/// jump `|x[k] - x[k-1]|` against the surrounding RMS delta in `[cut - 26 ms,
/// cut - 6 ms]` and `[cut + 6 ms, cut + 26 ms]`.
pub fn detect_pop_at_cut(
    interleaved: &[f32],
    origin: f64,
    cut_time: f64,
    min_step: f64,
    min_ratio: f64,
) -> Option<PopDetection> {
    let frames = interleaved.len() / 2;
    if frames < 4 {
        return None;
    }
    let sr = f64::from(SAMPLE_RATE);
    let centre = ((cut_time - origin) * sr).round() as isize;
    let search_half = (0.006 * sr).round() as isize; // ±6 ms
    let ref_span = (0.020 * sr).round() as isize; // 20 ms baseline each side

    let lo = (centre - search_half).max(1) as usize;
    let hi = (centre + search_half).min((frames - 1) as isize);
    if (lo as isize) > hi {
        return None;
    }
    let hi = hi as usize;

    let mut best: Option<PopDetection> = None;

    for ch in 0..2usize {
        let sample = |i: usize| f64::from(interleaved[i * 2 + ch]);

        // Peak single-sample step inside the cut search window.
        let mut peak_step = 0.0_f64;
        let mut peak_idx = lo;
        for i in lo..=hi {
            let step = (sample(i) - sample(i - 1)).abs();
            if step > peak_step {
                peak_step = step;
                peak_idx = i;
            }
        }
        if peak_step < min_step {
            continue;
        }

        // Surrounding RMS first-difference baseline before and after the window.
        let rms_delta = |start: isize, end: isize| -> Option<f64> {
            let s = start.max(1) as usize;
            let e = end.min((frames - 1) as isize);
            if (s as isize) >= e {
                return None;
            }
            let e = e as usize;
            let mut sum_sq = 0.0_f64;
            let count = e - s;
            for i in s..e {
                let d = sample(i) - sample(i - 1);
                sum_sq += d * d;
            }
            Some((sum_sq / (count as f64)).sqrt())
        };

        let before = rms_delta(centre - search_half - ref_span, centre - search_half);
        let after = rms_delta(
            centre + search_half + 1,
            centre + search_half + 1 + ref_span,
        );
        let local_ref = match (before, after) {
            (Some(a), Some(b)) => a.max(b),
            (Some(a), None) | (None, Some(a)) => a,
            (None, None) => 0.0,
        };
        let ratio = if local_ref < 1e-6 {
            999.0
        } else {
            (peak_step / local_ref).min(999.0)
        };
        if ratio >= min_ratio {
            let det = PopDetection {
                time: origin + (peak_idx as f64) / sr,
                step_amplitude: peak_step,
                local_ratio: ratio,
            };
            if best.is_none_or(|prev| det.step_amplitude > prev.step_amplitude) {
                best = Some(det);
            }
        }
    }

    best
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sine_stereo(freq: f64, amp: f64, seconds: f64) -> Vec<f32> {
        let frames = (seconds * f64::from(SAMPLE_RATE)).round() as usize;
        let mut out = Vec::with_capacity(frames * 2);
        for i in 0..frames {
            let t = (i as f64) / f64::from(SAMPLE_RATE);
            let s = (amp * (2.0 * std::f64::consts::PI * freq * t).sin()) as f32;
            out.push(s);
            out.push(s);
        }
        out
    }

    /// EBU Tech 3341 Test 1: stereo 1 kHz sine at -23 dBFS peak (both channels
    /// driven equally) measures -23.0 LUFS (±0.1 LU) under BS.1770-4.
    #[test]
    fn integrated_lufs_matches_ebu_tech_3341_reference() {
        // Stereo 1 kHz sine with amplitude 10^(-23/20) = 0.0707946:
        // Each channel has mean square amp^2 / 2, sum of L+R = amp^2,
        // K-weight gain at 1 kHz = +0.691 dB, offset = -0.691 dB -> -23.00 LUFS!
        let amp = db_to_lin(-23.0);
        let pcm = sine_stereo(1000.0, amp, 4.0);
        let report = analyse_stereo_f32(&pcm, 0.0, 4.0, true, &AudioReportOptions::default());
        let lufs = report.integrated_lufs.expect("lufs");
        assert!(
            (lufs - (-23.0)).abs() < 0.1,
            "expected -23.0 LUFS ±0.1, got {lufs:.3}"
        );
        let tp = report.true_peak_dbtp.expect("true peak");
        assert!(
            (tp - (-23.0)).abs() < 0.1,
            "expected -23.0 dBTP ±0.1, got {tp:.3}"
        );
        assert!(report.silences.is_empty());
        assert!(report.clipping.is_empty());
    }

    /// True peak 4× oversampling catches +3.01 dB inter-sample peaks on an
    /// fs/4 (12 kHz) 45°-phase sine whose raw samples only hit ±0.7071 (-3.01 dBFS).
    #[test]
    fn true_peak_catches_intersample_peaks() {
        let frames = SAMPLE_RATE as usize; // 1 s
        let mut pcm = Vec::with_capacity(frames * 2);
        for i in 0..frames {
            // 12 kHz at 48 kHz sampled at pi/4 + i*pi/2 -> ±sqrt(2)/2 = ±0.7071
            let angle = std::f64::consts::FRAC_PI_4 + (i as f64) * std::f64::consts::FRAC_PI_2;
            let s = angle.sin() as f32;
            pcm.push(s);
            pcm.push(s);
        }
        let report = analyse_stereo_f32(&pcm, 0.0, 1.0, true, &AudioReportOptions::default());
        let sp = report.sample_peak_dbfs.expect("sample peak");
        let tp = report.true_peak_dbtp.expect("true peak");
        assert!(
            (sp - (-3.01)).abs() < 0.05,
            "sample peak should be ~-3.01 dBFS, got {sp:.3}"
        );
        assert!(
            tp.abs() < 0.15,
            "true peak should reconstruct ~0.0 dBTP (+3 dB above samples), got {tp:.3}"
        );
    }

    /// Detects silence spans accurately without false positives on active tone.
    #[test]
    fn detects_embedded_silence_span() {
        let sr = SAMPLE_RATE as usize;
        let mut pcm = sine_stereo(440.0, 0.25, 3.0);
        // Zero out [1.0s, 2.0s).
        for sample in &mut pcm[sr * 2..sr * 4] {
            *sample = 0.0;
        }
        let report = analyse_stereo_f32(&pcm, 0.0, 3.0, true, &AudioReportOptions::default());
        assert_eq!(
            report.silences.len(),
            1,
            "expected 1 silence span: {report:?}"
        );
        let span = &report.silences[0];
        assert!((span.start - 1.0).abs() <= 0.02, "start={}", span.start);
        assert!((span.end - 2.0).abs() <= 0.02, "end={}", span.end);
    }

    /// Detects clipping bursts when float audio exceeds 0 dBFS.
    #[test]
    fn detects_clipping_burst_above_full_scale() {
        let sr = SAMPLE_RATE as usize;
        let mut pcm = sine_stereo(440.0, 0.3, 2.0);
        // Overdrive [0.5s, 0.8s) to 1.4x full scale.
        for i in (sr / 2)..(sr * 4 / 5) {
            let t = (i as f64) / f64::from(SAMPLE_RATE);
            let s = (1.4 * (2.0 * std::f64::consts::PI * 440.0 * t).sin()) as f32;
            pcm[i * 2] = s;
            pcm[i * 2 + 1] = s;
        }
        let report = analyse_stereo_f32(&pcm, 0.0, 2.0, true, &AudioReportOptions::default());
        assert!(!report.clipping.is_empty(), "expected clipping event");
        assert!(report.total_clipped_samples > 100);
        assert!(report.true_peak_dbtp.expect("tp") > 2.5);
    }

    /// Detects a step discontinuity pop at a cut while ignoring a clean fade.
    #[test]
    fn detects_pop_at_abrupt_cut_and_ignores_faded_cut() {
        let sr = SAMPLE_RATE as usize;
        // Abrupt cut: cosine starts at +0.6 at t=0.5s (instant 0.6 jump from silence).
        let mut pop_pcm = vec![0.0_f32; sr * 2];
        for i in (sr / 2)..sr {
            let t = ((i - sr / 2) as f64) / f64::from(SAMPLE_RATE);
            let s = (0.6 * (2.0 * std::f64::consts::PI * 440.0 * t).cos()) as f32;
            pop_pcm[i * 2] = s;
            pop_pcm[i * 2 + 1] = s;
        }
        let pop = detect_pop_at_cut(
            &pop_pcm,
            0.0,
            0.5,
            DEFAULT_POP_MIN_STEP,
            DEFAULT_POP_MIN_RATIO,
        );
        assert!(pop.is_some(), "expected pop at abrupt 0.6 step cut");
        assert!(pop.unwrap().step_amplitude > 0.55);

        // Clean cut: 15 ms quadratic fade-in from 0.5s.
        let mut clean_pcm = vec![0.0_f32; sr * 2];
        let fade_samples = (0.015 * f64::from(SAMPLE_RATE)) as usize;
        for i in (sr / 2)..sr {
            let k = i - sr / 2;
            let env = if k < fade_samples {
                let f = (k as f64) / (fade_samples as f64);
                f * f
            } else {
                1.0
            };
            let t = (k as f64) / f64::from(SAMPLE_RATE);
            let s = (env * 0.6 * (2.0 * std::f64::consts::PI * 440.0 * t).cos()) as f32;
            clean_pcm[i * 2] = s;
            clean_pcm[i * 2 + 1] = s;
        }
        let no_pop = detect_pop_at_cut(
            &clean_pcm,
            0.0,
            0.5,
            DEFAULT_POP_MIN_STEP,
            DEFAULT_POP_MIN_RATIO,
        );
        assert!(
            no_pop.is_none(),
            "faded cut should not trigger pop: {no_pop:?}"
        );
    }
}
