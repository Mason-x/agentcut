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

use std::sync::OnceLock;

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

/// Direct Form II Transposed biquad filter in `f64`.
#[derive(Clone, Copy, Debug)]
struct Biquad {
    b0: f64,
    b1: f64,
    b2: f64,
    a1: f64,
    a2: f64,
    z1: f64,
    z2: f64,
}

impl Biquad {
    const fn new(b0: f64, b1: f64, b2: f64, a1: f64, a2: f64) -> Self {
        Self {
            b0,
            b1,
            b2,
            a1,
            a2,
            z1: 0.0,
            z2: 0.0,
        }
    }

    #[inline]
    fn process(&mut self, x: f64) -> f64 {
        let y = self.b0 * x + self.z1;
        self.z1 = self.b1 * x - self.a1 * y + self.z2;
        self.z2 = self.b2 * x - self.a2 * y;
        y
    }
}

/// ITU-R BS.1770-4 K-weighting filter for one channel at 48 kHz.
#[derive(Clone, Copy, Debug)]
struct KWeight {
    stage1: Biquad,
    stage2: Biquad,
}

impl KWeight {
    const fn new_48k() -> Self {
        Self {
            // Stage 1: pre-filter (+4 dB high-shelf, ITU-R BS.1770-4 Table 1).
            stage1: Biquad::new(
                1.53512485958697,
                -2.69169618940638,
                1.19839281085285,
                -1.69065929318241,
                0.73248077421585,
            ),
            // Stage 2: RLB high-pass weighting (ITU-R BS.1770-4 Table 2).
            stage2: Biquad::new(1.0, -2.0, 1.0, -1.99004745483398, 0.99007225036621),
        }
    }

    #[inline]
    fn process(&mut self, x: f64) -> f64 {
        let y1 = self.stage1.process(x);
        self.stage2.process(y1)
    }
}

/// Number of FIR taps per polyphase branch for 4× true-peak oversampling
/// (4 phases × 12 taps = 48 taps, matching ITU-R BS.1770-4 Annex 2).
const TP_TAPS: usize = 12;
const TP_PHASES: usize = 4;

/// Modified Bessel function of the first kind, order 0, for Kaiser windowing.
fn bessel_i0(x: f64) -> f64 {
    let mut sum = 1.0_f64;
    let mut term = 1.0_f64;
    let half_x = x * 0.5;
    for k in 1..=25 {
        term *= (half_x / f64::from(k)).powi(2);
        sum += term;
        if term < 1e-16 * sum {
            break;
        }
    }
    sum
}

/// Polyphase 4× oversampling low-pass FIR kernels (`phases[p][k]`):
/// - Phase 0 is the exact identity sample (`1.0` at centre tap) so integer
///   samples are never attenuated.
/// - Phases 1, 2, 3 are fractional-delay Kaiser-windowed sinc filters (`+0.25`,
///   `+0.50`, `+0.75` samples) normalised to exact unity DC gain.
fn true_peak_kernels() -> &'static [[f64; TP_TAPS]; TP_PHASES] {
    static KERNELS: OnceLock<[[f64; TP_TAPS]; TP_PHASES]> = OnceLock::new();
    KERNELS.get_or_init(|| {
        let mut table = [[0.0_f64; TP_TAPS]; TP_PHASES];
        let beta = 6.0_f64;
        let denom = bessel_i0(beta);
        let half_span = (TP_TAPS as f64) / 2.0; // 6.0 input samples each side
        let centre = (TP_TAPS / 2 - 1) as isize; // tap 5 is offset 0

        // Phase 0: exact sample at `centre`.
        table[0][centre as usize] = 1.0;

        for (phase, row) in table.iter_mut().enumerate().skip(1) {
            let frac = (phase as f64) / (TP_PHASES as f64); // 0.25, 0.50, 0.75
            let mut sum = 0.0_f64;
            for (k, slot) in row.iter_mut().enumerate() {
                // Distance from fractional sample position (centre + frac) to tap k.
                let dt = (k as isize - centre) as f64 - frac;
                let sinc = if dt.abs() < 1e-12 {
                    1.0
                } else {
                    let pi_t = std::f64::consts::PI * dt;
                    pi_t.sin() / pi_t
                };
                let norm_pos = dt / half_span;
                let window = if norm_pos.abs() >= 1.0 {
                    0.0
                } else {
                    bessel_i0(beta * (1.0 - norm_pos * norm_pos).sqrt()) / denom
                };
                let coeff = sinc * window;
                *slot = coeff;
                sum += coeff;
            }
            if sum.abs() > 1e-12 {
                for slot in row.iter_mut() {
                    *slot /= sum;
                }
            }
        }
        table
    })
}

/// Computes the 4× oversampled true peak magnitude at each sample index of a
/// single channel, returning `(max_true_peak, peak_sample_index)` and invoking
/// `on_sample(idx, true_peak_abs)` for every input sample.
fn scan_channel_true_peak(
    samples: &[f32],
    mut on_sample: impl FnMut(usize, f64),
) -> (f64, Option<usize>) {
    let kernels = true_peak_kernels();
    let centre = TP_TAPS / 2 - 1;
    let n = samples.len();
    let mut max_tp = 0.0_f64;
    let mut max_idx = None;
    for i in 0..n {
        let mut local_max = f64::from(samples[i]).abs();
        for phase in kernels.iter().skip(1) {
            let mut acc = 0.0_f64;
            for (k, &h) in phase.iter().enumerate() {
                let src = i as isize + k as isize - centre as isize;
                if src >= 0 && (src as usize) < n {
                    acc += h * f64::from(samples[src as usize]);
                }
            }
            let mag = acc.abs();
            if mag > local_max {
                local_max = mag;
            }
        }
        if local_max > max_tp {
            max_tp = local_max;
            max_idx = Some(i);
        }
        on_sample(i, local_max);
    }
    (max_tp, max_idx)
}

/// Converts a linear amplitude (`> 0`) to decibels, returning `None` for zero.
pub fn lin_to_db(amp: f64) -> Option<f64> {
    if amp > 0.0 && amp.is_finite() {
        Some(20.0 * amp.log10())
    } else {
        None
    }
}

/// Converts decibels to linear amplitude.
pub fn db_to_lin(db: f64) -> f64 {
    10.0_f64.powf(db / 20.0)
}

/// Computes ITU-R BS.1770-4 loudness from a mean-square energy sum `z`.
fn energy_to_lufs(z: f64) -> Option<f64> {
    if z > 0.0 && z.is_finite() {
        Some(-0.691 + 10.0 * z.log10())
    } else {
        None
    }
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
        };
    }

    let mut left = Vec::with_capacity(frames);
    let mut right = Vec::with_capacity(frames);
    let mut sample_peak = 0.0_f64;

    for pair in interleaved.chunks_exact(2) {
        let l = pair[0];
        let r = pair[1];
        left.push(l);
        right.push(r);
        let lp = f64::from(l).abs();
        let rp = f64::from(r).abs();
        if lp > sample_peak {
            sample_peak = lp;
        }
        if rp > sample_peak {
            sample_peak = rp;
        }
    }

    // 1. K-weighted loudness (ITU-R BS.1770-4): 100 ms sub-block energies
    //    (4,800 samples at 48 kHz), summed in 4-step (400 ms) and 30-step (3 s)
    //    windows.
    let hop = (SAMPLE_RATE as usize) / 10; // 4,800 samples = 100 ms
    let mut kw_l = KWeight::new_48k();
    let mut kw_r = KWeight::new_48k();

    let mut hop_energy: Vec<f64> = Vec::with_capacity(frames / hop + 1);
    let mut total_kw_energy = 0.0_f64;
    let mut acc = 0.0_f64;
    let mut in_hop = 0usize;
    for i in 0..frames {
        let fl = kw_l.process(f64::from(left[i]));
        let fr = kw_r.process(f64::from(right[i]));
        let e = fl * fl + fr * fr;
        acc += e;
        total_kw_energy += e;
        in_hop += 1;
        if in_hop == hop {
            hop_energy.push(acc / (hop as f64));
            acc = 0.0;
            in_hop = 0;
        }
    }

    // 400 ms gating blocks (4 consecutive 100 ms hops).
    let mut block_400ms: Vec<f64> = Vec::new();
    if hop_energy.len() >= 4 {
        for w in hop_energy.windows(4) {
            let z = (w[0] + w[1] + w[2] + w[3]) * 0.25;
            block_400ms.push(z);
        }
    }

    let momentary_max_lufs = block_400ms
        .iter()
        .copied()
        .filter_map(energy_to_lufs)
        .reduce(f64::max)
        .or_else(|| {
            let z = total_kw_energy / (frames as f64);
            energy_to_lufs(z).filter(|&l| l > -70.0)
        });

    let integrated_lufs = if !block_400ms.is_empty() {
        let abs_gated: Vec<f64> = block_400ms
            .iter()
            .copied()
            .filter(|&z| energy_to_lufs(z).is_some_and(|l| l > -70.0))
            .collect();
        if abs_gated.is_empty() {
            None
        } else {
            let abs_mean = abs_gated.iter().sum::<f64>() / (abs_gated.len() as f64);
            let rel_thresh = -0.691 + 10.0 * abs_mean.log10() - 10.0;
            let rel_gated: Vec<f64> = abs_gated
                .into_iter()
                .filter(|&z| energy_to_lufs(z).is_some_and(|l| l > rel_thresh))
                .collect();
            if rel_gated.is_empty() {
                None
            } else {
                let rel_mean = rel_gated.iter().sum::<f64>() / (rel_gated.len() as f64);
                energy_to_lufs(rel_mean)
            }
        }
    } else {
        // Clip shorter than 400 ms: fall back to whole-span K-weighted energy.
        let z = total_kw_energy / (frames as f64);
        energy_to_lufs(z).filter(|&l| l > -70.0)
    };

    // 3 s short-term loudness blocks (30 consecutive 100 ms hops).
    let mut st_blocks_z: Vec<f64> = Vec::new();
    if hop_energy.len() >= 30 {
        let mut sum: f64 = hop_energy[..30].iter().sum();
        st_blocks_z.push(sum / 30.0);
        for i in 30..hop_energy.len() {
            sum += hop_energy[i] - hop_energy[i - 30];
            st_blocks_z.push((sum / 30.0).max(0.0));
        }
    }
    let short_term_max_lufs = st_blocks_z
        .iter()
        .copied()
        .filter_map(energy_to_lufs)
        .reduce(f64::max)
        .or(momentary_max_lufs);

    // Loudness Range (EBU Tech 3342): 95th - 10th percentile of gated 3 s blocks.
    let loudness_range_lu = compute_lra(&st_blocks_z);

    // 2. 4× oversampled true peak + per-frame clipping burst tracking.
    let mut frame_tp = vec![0.0_f64; frames];
    let (tp_l, tp_l_idx) = scan_channel_true_peak(&left, |i, tp| {
        frame_tp[i] = tp;
    });
    let (tp_r, tp_r_idx) = scan_channel_true_peak(&right, |i, tp| {
        if tp > frame_tp[i] {
            frame_tp[i] = tp;
        }
    });
    let (true_peak_amp, true_peak_idx) = if tp_l >= tp_r {
        (tp_l, tp_l_idx)
    } else {
        (tp_r, tp_r_idx)
    };
    let true_peak_dbtp = lin_to_db(true_peak_amp);
    let true_peak_time = true_peak_idx
        .filter(|_| true_peak_amp > 0.0)
        .map(|i| from + (i as f64) / sr);
    let sample_peak_dbfs = lin_to_db(sample_peak);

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
        integrated_lufs,
        momentary_max_lufs,
        short_term_max_lufs,
        loudness_range_lu,
        true_peak_dbtp,
        true_peak_time,
        sample_peak_dbfs,
        total_clipped_samples,
        silences,
        clipping,
    }
}

/// Computes EBU Tech 3342 Loudness Range (LRA) from 3 s short-term block
/// mean-square energies.
fn compute_lra(st_blocks_z: &[f64]) -> Option<f64> {
    let abs_gated: Vec<f64> = st_blocks_z
        .iter()
        .copied()
        .filter(|&z| energy_to_lufs(z).is_some_and(|l| l > -70.0))
        .collect();
    if abs_gated.len() < 2 {
        return None;
    }
    let abs_mean = abs_gated.iter().sum::<f64>() / (abs_gated.len() as f64);
    let rel_thresh = -0.691 + 10.0 * abs_mean.log10() - 20.0;
    let mut gated_lufs: Vec<f64> = abs_gated
        .into_iter()
        .filter_map(energy_to_lufs)
        .filter(|&l| l > rel_thresh)
        .collect();
    if gated_lufs.len() < 2 {
        return None;
    }
    gated_lufs.sort_by(f64::total_cmp);
    let p10 = percentile_sorted(&gated_lufs, 0.10);
    let p95 = percentile_sorted(&gated_lufs, 0.95);
    Some((p95 - p10).max(0.0))
}

fn percentile_sorted(sorted: &[f64], p: f64) -> f64 {
    if sorted.is_empty() {
        return 0.0;
    }
    let pos = (p.clamp(0.0, 1.0) * (sorted.len() - 1) as f64).round() as usize;
    sorted[pos.min(sorted.len() - 1)]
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
