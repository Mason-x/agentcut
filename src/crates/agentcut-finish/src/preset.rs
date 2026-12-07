// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Draft and final render preset resolution.

use crate::types::{ExportPreset, LoudnessSpec};

/// Resolved defaults supplied by an [`ExportPreset`]. Any explicit caller
/// override (width, height, CRF, encoder preset, or audio normalisation)
/// takes precedence over these values.
#[derive(Clone, PartialEq, Debug)]
pub struct PresetDefaults {
    /// Target frame width in pixels (even).
    pub width: u32,
    /// Target frame height in pixels (even).
    pub height: u32,
    /// Constant rate factor.
    pub crf: u8,
    /// FFmpeg encoder speed/size preset name (e.g. `"veryfast"`, `"slow"`).
    pub encoder_preset: &'static str,
    /// Target audio bitrate in bits per second.
    pub audio_bitrate_bps: usize,
    /// Default loudness normalisation when the caller did not explicitly
    /// configure `audio.normalize`.
    pub default_normalize: Option<LoudnessSpec>,
}

/// Scales `(width, height)` down to fit within a `1280×720` box (or `720×1280`
/// for portrait timelines), preserving aspect ratio and rounding to even
/// dimensions without ever upscaling.
pub fn fit_draft_dimensions(width: u32, height: u32) -> (u32, u32) {
    let (max_w, max_h) = if width >= height {
        (1280u32, 720u32)
    } else {
        (720u32, 1280u32)
    };
    if width <= max_w && height <= max_h {
        return (width.max(2), height.max(2));
    }
    let scale = (f64::from(max_w) / f64::from(width)).min(f64::from(max_h) / f64::from(height));
    let round_even = |v: f64| -> u32 {
        let n = (v.round() as u32).max(2);
        (n & !1).max(2)
    };
    (
        round_even(f64::from(width) * scale),
        round_even(f64::from(height) * scale),
    )
}

impl ExportPreset {
    /// Returns the resolved render defaults for a timeline of `(width, height)`.
    pub fn defaults(self, timeline_width: u32, timeline_height: u32) -> PresetDefaults {
        match self {
            ExportPreset::Draft => {
                let (w, h) = fit_draft_dimensions(timeline_width, timeline_height);
                PresetDefaults {
                    width: w,
                    height: h,
                    crf: 28,
                    encoder_preset: "veryfast",
                    audio_bitrate_bps: 128_000,
                    default_normalize: None,
                }
            }
            ExportPreset::Final => PresetDefaults {
                width: timeline_width,
                height: timeline_height,
                crf: 18,
                encoder_preset: "slow",
                audio_bitrate_bps: 192_000,
                default_normalize: Some(LoudnessSpec::default()),
            },
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn draft_scales_landscape_and_portrait_without_upscaling() {
        assert_eq!(fit_draft_dimensions(1920, 1080), (1280, 720));
        assert_eq!(fit_draft_dimensions(3840, 2160), (1280, 720));
        assert_eq!(fit_draft_dimensions(1080, 1920), (720, 1280));
        assert_eq!(fit_draft_dimensions(640, 360), (640, 360));
    }

    #[test]
    fn final_enables_default_loudness_normalisation() {
        let final_d = ExportPreset::Final.defaults(1920, 1080);
        assert_eq!((final_d.width, final_d.height), (1920, 1080));
        assert_eq!(final_d.crf, 18);
        assert_eq!(final_d.encoder_preset, "slow");
        let norm = final_d.default_normalize.expect("final enables normalize");
        assert!(norm.enabled);
        assert_eq!(norm.target_lufs, -14.0);
        assert_eq!(norm.true_peak_dbtp, -1.0);
    }
}
