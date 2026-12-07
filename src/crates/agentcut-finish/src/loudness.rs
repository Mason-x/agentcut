// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Broadcast audio measurement at 48 kHz stereo:
//! - ITU-R BS.1770-4 / EBU R128 K-weighted integrated loudness (LUFS),
//!   400 ms momentary max, 3 s short-term max, and EBU Tech 3342 loudness
//!   range (LRA).
//! - 4× oversampled polyphase Kaiser-sinc true peak (dBTP).

use std::sync::OnceLock;

/// Sample rate of the engine's audio mixer (`48_000` Hz).
pub const SAMPLE_RATE: u32 = 48_000;

/// Number of FIR taps per polyphase branch for 4× true-peak oversampling
/// (4 phases × 12 taps = 48 taps, matching ITU-R BS.1770-4 Annex 2).
pub(crate) const TP_TAPS: usize = 12;
pub(crate) const TP_PHASES: usize = 4;
/// Centre tap index within the 12-tap polyphase branch (offset 0 = tap 5).
pub(crate) const TP_CENTRE: usize = TP_TAPS / 2 - 1;

/// Broadcast loudness and peak summary over a 48 kHz stereo float buffer.
#[derive(Clone, Copy, PartialEq, Debug, Default)]
pub struct LoudnessMetrics {
    /// ITU-R BS.1770-4 gated integrated loudness in LUFS (`None` when silent).
    pub integrated_lufs: Option<f64>,
    /// Maximum 400 ms momentary loudness in LUFS.
    pub momentary_max_lufs: Option<f64>,
    /// Maximum 3 s short-term loudness in LUFS.
    pub short_term_max_lufs: Option<f64>,
    /// EBU Tech 3342 loudness range (LRA) in LU.
    pub loudness_range_lu: Option<f64>,
    /// Maximum 4× oversampled true peak (linear amplitude).
    pub true_peak_linear: f64,
    /// Maximum 4× oversampled true peak in dBTP (`None` when silent).
    pub true_peak_dbtp: Option<f64>,
    /// Maximum raw sample peak in dBFS (`None` when silent).
    pub sample_peak_dbfs: Option<f64>,
}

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
/// - Phase 0 is the exact identity sample (`1.0` at centre tap `TP_CENTRE`).
/// - Phases 1, 2, 3 are fractional-delay Kaiser-windowed sinc filters
///   (`+0.25`, `+0.50`, `+0.75` samples) normalised to unity DC gain.
pub(crate) fn true_peak_kernels() -> &'static [[f64; TP_TAPS]; TP_PHASES] {
    static KERNELS: OnceLock<[[f64; TP_TAPS]; TP_PHASES]> = OnceLock::new();
    KERNELS.get_or_init(|| {
        let mut table = [[0.0_f64; TP_TAPS]; TP_PHASES];
        let beta = 6.0_f64;
        let denom = bessel_i0(beta);
        let half_span = (TP_TAPS as f64) / 2.0;
        let centre = TP_CENTRE as isize;

        table[0][TP_CENTRE] = 1.0;

        for (phase, row) in table.iter_mut().enumerate().skip(1) {
            let frac = (phase as f64) / (TP_PHASES as f64);
            let mut sum = 0.0_f64;
            for (k, slot) in row.iter_mut().enumerate() {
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

/// Converts a linear amplitude (`>= 0`) to dBFS / dBTP, returning `None` for
/// exact digital silence (`<= 1e-10`).
#[inline]
pub fn linear_to_db(amp: f64) -> Option<f64> {
    if amp <= 1e-10 {
        None
    } else {
        Some(20.0 * amp.log10())
    }
}

/// Converts a decibel gain/level to a linear multiplier.
#[inline]
pub fn db_to_linear(db: f64) -> f64 {
    10.0_f64.powf(db / 20.0)
}

/// Computes the per-frame 4× oversampled true-peak amplitude envelope across
/// both channels of an interleaved stereo 48 kHz `f32` buffer.
///
/// Output length equals `stereo.len() / 2` (number of stereo frames). At frame
/// `i`, `envelope[i]` is the maximum absolute value across L and R over the 4
/// sub-sample phases `[i, i+0.25, i+0.50, i+0.75]`.
pub fn true_peak_envelope(stereo: &[f32]) -> Vec<f64> {
    let frames = stereo.len() / 2;
    let mut env = vec![0.0_f64; frames];
    if frames == 0 {
        return env;
    }
    let kernels = true_peak_kernels();
    let mut hist_l = [0.0_f64; TP_TAPS];
    let mut hist_r = [0.0_f64; TP_TAPS];

    // Feed `frames + TP_TAPS - 1 - TP_CENTRE` steps so the trailing samples
    // pass cleanly through `TP_CENTRE`.
    let tail = TP_TAPS - 1 - TP_CENTRE;
    for step in 0..(frames + tail) {
        let (sl, sr) = if step < frames {
            (f64::from(stereo[step * 2]), f64::from(stereo[step * 2 + 1]))
        } else {
            (0.0, 0.0)
        };
        hist_l.copy_within(1.., 0);
        hist_r.copy_within(1.., 0);
        hist_l[TP_TAPS - 1] = sl;
        hist_r[TP_TAPS - 1] = sr;

        if step >= tail {
            let out_idx = step - tail;
            let mut peak = hist_l[TP_CENTRE].abs().max(hist_r[TP_CENTRE].abs());
            for row in kernels.iter().skip(1) {
                let mut yl = 0.0_f64;
                let mut yr = 0.0_f64;
                for k in 0..TP_TAPS {
                    yl += row[k] * hist_l[k];
                    yr += row[k] * hist_r[k];
                }
                peak = peak.max(yl.abs()).max(yr.abs());
            }
            env[out_idx] = peak;
        }
    }
    env
}

/// Measures ITU-R BS.1770-4 integrated/momentary/short-term loudness, LRA,
/// sample peak, and 4× oversampled true peak on interleaved stereo 48 kHz `f32`
/// samples.
pub fn measure_stereo_f32(stereo: &[f32]) -> LoudnessMetrics {
    let frames = stereo.len() / 2;
    if frames == 0 {
        return LoudnessMetrics::default();
    }

    let mut kw_l = KWeight::new_48k();
    let mut kw_r = KWeight::new_48k();

    // 100 ms sub-blocks (4,800 frames at 48 kHz) for overlapping 400 ms
    // momentary blocks (step = 100 ms) and 3 s short-term blocks (30 sub-blocks).
    let sub_len = (SAMPLE_RATE as usize) / 10; // 4_800 frames
    let mut sub_energies: Vec<f64> = Vec::with_capacity(frames / sub_len + 1);
    let mut cur_energy = 0.0_f64;
    let mut cur_count = 0usize;

    let mut sample_peak = 0.0_f64;
    let mut total_kw_energy = 0.0_f64;

    for i in 0..frames {
        let l = f64::from(stereo[i * 2]);
        let r = f64::from(stereo[i * 2 + 1]);
        sample_peak = sample_peak.max(l.abs()).max(r.abs());

        let kl = kw_l.process(l);
        let kr = kw_r.process(r);
        let e = kl * kl + kr * kr;
        cur_energy += e;
        total_kw_energy += e;
        cur_count += 1;
        if cur_count == sub_len {
            sub_energies.push(cur_energy / (sub_len as f64));
            cur_energy = 0.0;
            cur_count = 0;
        }
    }

    let tp_env = true_peak_envelope(stereo);
    let true_peak_linear = tp_env.into_iter().fold(0.0_f64, f64::max);

    let energy_to_lufs = |mean_sq: f64| -> Option<f64> {
        if mean_sq <= 1e-12 {
            None
        } else {
            Some(-0.691 + 10.0 * mean_sq.log10())
        }
    };

    // 400 ms momentary blocks (4 consecutive 100 ms sub-blocks).
    let mut momentary_energies = Vec::new();
    let mut momentary_max_lufs: Option<f64> = None;
    if sub_energies.len() >= 4 {
        for win in sub_energies.windows(4) {
            let mean_e = (win[0] + win[1] + win[2] + win[3]) * 0.25;
            momentary_energies.push(mean_e);
            if let Some(lufs) = energy_to_lufs(mean_e) {
                momentary_max_lufs = Some(momentary_max_lufs.map_or(lufs, |m| m.max(lufs)));
            }
        }
    } else if frames > 0 {
        let mean_e = total_kw_energy / (frames as f64);
        momentary_energies.push(mean_e);
        momentary_max_lufs = energy_to_lufs(mean_e);
    }

    // BS.1770-4 dual-stage gating for integrated loudness.
    let abs_gate = 10.0_f64.powf((-70.0 + 0.691) / 10.0);
    let above_abs: Vec<f64> = momentary_energies
        .iter()
        .copied()
        .filter(|&e| e > abs_gate)
        .collect();
    let integrated_lufs = if above_abs.is_empty() {
        None
    } else {
        let mean_abs = above_abs.iter().sum::<f64>() / (above_abs.len() as f64);
        let rel_gate = mean_abs * 10.0_f64.powf(-10.0 / 10.0);
        let above_rel: Vec<f64> = above_abs.into_iter().filter(|&e| e > rel_gate).collect();
        if above_rel.is_empty() {
            energy_to_lufs(mean_abs)
        } else {
            let mean_rel = above_rel.iter().sum::<f64>() / (above_rel.len() as f64);
            energy_to_lufs(mean_rel)
        }
    };

    // 3 s short-term blocks (30 consecutive 100 ms sub-blocks) + EBU Tech 3342 LRA.
    let mut short_term_energies = Vec::new();
    let mut short_term_max_lufs: Option<f64> = None;
    if sub_energies.len() >= 30 {
        let mut sum: f64 = sub_energies[..30].iter().sum();
        for i in 0..=(sub_energies.len() - 30) {
            if i > 0 {
                sum += sub_energies[i + 29] - sub_energies[i - 1];
            }
            let mean_e = sum / 30.0;
            short_term_energies.push(mean_e);
            if let Some(lufs) = energy_to_lufs(mean_e) {
                short_term_max_lufs = Some(short_term_max_lufs.map_or(lufs, |m| m.max(lufs)));
            }
        }
    }

    let loudness_range_lu = {
        let st_abs: Vec<f64> = short_term_energies
            .iter()
            .copied()
            .filter(|&e| e > abs_gate)
            .collect();
        if st_abs.len() >= 2 {
            let mean_st = st_abs.iter().sum::<f64>() / (st_abs.len() as f64);
            let rel_lra = mean_st * 10.0_f64.powf(-20.0 / 10.0);
            let mut gated: Vec<f64> = st_abs
                .into_iter()
                .filter(|&e| e > rel_lra)
                .filter_map(energy_to_lufs)
                .collect();
            if gated.len() >= 2 {
                gated.sort_by(|a, b| a.total_cmp(b));
                let p10 = percentile(&gated, 0.10);
                let p95 = percentile(&gated, 0.95);
                Some((p95 - p10).max(0.0))
            } else {
                Some(0.0)
            }
        } else {
            None
        }
    };

    LoudnessMetrics {
        integrated_lufs,
        momentary_max_lufs,
        short_term_max_lufs,
        loudness_range_lu,
        true_peak_linear,
        true_peak_dbtp: linear_to_db(true_peak_linear),
        sample_peak_dbfs: linear_to_db(sample_peak),
    }
}

fn percentile(sorted: &[f64], p: f64) -> f64 {
    if sorted.is_empty() {
        return 0.0;
    }
    let idx = (p.clamp(0.0, 1.0) * (sorted.len() - 1) as f64).round() as usize;
    sorted[idx.min(sorted.len() - 1)]
}
