// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Serializable types for export presets, track roles, loudness normalisation,
//! and speech-triggered ducking.

use serde::{Deserialize, Serialize};

/// Default integrated loudness target in LUFS (web/streaming standard).
pub const DEFAULT_TARGET_LUFS: f64 = -14.0;
/// Default true-peak ceiling in dBTP.
pub const DEFAULT_TRUE_PEAK_DBTP: f64 = -1.0;
/// Default maximum positive makeup gain applied during normalisation (dB).
pub const DEFAULT_MAX_GAIN_DB: f64 = 24.0;

/// Default speech sidechain trigger threshold (dBFS RMS).
pub const DEFAULT_DUCK_THRESHOLD_DB: f64 = -32.0;
/// Default gain reduction applied to ducked tracks while speech is active (dB).
pub const DEFAULT_DUCK_REDUCTION_DB: f64 = -12.0;
/// Default ducking attack time (ms).
pub const DEFAULT_DUCK_ATTACK_MS: f64 = 30.0;
/// Default ducking hold time between syllables/phrases (ms).
pub const DEFAULT_DUCK_HOLD_MS: f64 = 120.0;
/// Default ducking release time back to unity (ms).
pub const DEFAULT_DUCK_RELEASE_MS: f64 = 300.0;
/// Default ducking lookahead before speech onset (ms).
pub const DEFAULT_DUCK_LOOKAHEAD_MS: f64 = 20.0;

fn default_true() -> bool {
    true
}

fn default_target_lufs() -> f64 {
    DEFAULT_TARGET_LUFS
}

fn default_true_peak_dbtp() -> f64 {
    DEFAULT_TRUE_PEAK_DBTP
}

fn default_max_gain_db() -> f64 {
    DEFAULT_MAX_GAIN_DB
}

fn default_duck_threshold_db() -> f64 {
    DEFAULT_DUCK_THRESHOLD_DB
}

fn default_duck_reduction_db() -> f64 {
    DEFAULT_DUCK_REDUCTION_DB
}

fn default_duck_attack_ms() -> f64 {
    DEFAULT_DUCK_ATTACK_MS
}

fn default_duck_hold_ms() -> f64 {
    DEFAULT_DUCK_HOLD_MS
}

fn default_duck_release_ms() -> f64 {
    DEFAULT_DUCK_RELEASE_MS
}

fn default_duck_lookahead_ms() -> f64 {
    DEFAULT_DUCK_LOOKAHEAD_MS
}

/// Render quality preset.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum ExportPreset {
    /// Fast 720p draft (CRF 28, veryfast, 128 kbps audio).
    Draft,
    /// Full-res final (CRF 18, slow, 192 kbps audio, -14 LUFS / -1 dBTP default).
    Final,
}

impl ExportPreset {
    /// Parses `"draft"` or `"final"` (case-insensitive).
    pub fn parse(name: &str) -> Option<Self> {
        match name.trim().to_ascii_lowercase().as_str() {
            "draft" => Some(Self::Draft),
            "final" => Some(Self::Final),
            _ => None,
        }
    }

    /// Wire name (`"draft"` or `"final"`).
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Draft => "draft",
            Self::Final => "final",
        }
    }
}

/// Track role for automatic speech ducking.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum TrackRole {
    /// Primary video track.
    Video,
    /// Speech/narration (triggers ducking).
    Speech,
    /// Music bed (ducked under speech).
    Music,
    /// Sound effects (not auto-ducked).
    Sfx,
    /// Ambience bed (ducked under speech).
    Ambience,
}

/// Loudness normalisation and true-peak ceiling.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct LoudnessSpec {
    /// Enable normalisation (default true).
    #[serde(default = "default_true")]
    pub enabled: bool,
    /// Integrated target in LUFS (default -14, -36..-5).
    #[serde(default = "default_target_lufs")]
    pub target_lufs: f64,
    /// 4x true-peak ceiling in dBTP (default -1, -6..0).
    #[serde(default = "default_true_peak_dbtp")]
    pub true_peak_dbtp: f64,
    /// Max positive gain in dB (default 24, 0..48).
    #[serde(default = "default_max_gain_db")]
    pub max_gain_db: f64,
}

impl Default for LoudnessSpec {
    fn default() -> Self {
        Self {
            enabled: true,
            target_lufs: DEFAULT_TARGET_LUFS,
            true_peak_dbtp: DEFAULT_TRUE_PEAK_DBTP,
            max_gain_db: DEFAULT_MAX_GAIN_DB,
        }
    }
}

impl LoudnessSpec {
    /// Validates numeric ranges, returning a descriptive error if invalid.
    pub fn validate(&self) -> Result<(), String> {
        if !self.target_lufs.is_finite() || !(-36.0..=-5.0).contains(&self.target_lufs) {
            return Err(format!(
                "targetLufs must be in [-36.0, -5.0], got {}",
                self.target_lufs
            ));
        }
        if !self.true_peak_dbtp.is_finite() || !(-6.0..=0.0).contains(&self.true_peak_dbtp) {
            return Err(format!(
                "truePeakDbtp must be in [-6.0, 0.0], got {}",
                self.true_peak_dbtp
            ));
        }
        if !self.max_gain_db.is_finite() || !(0.0..=48.0).contains(&self.max_gain_db) {
            return Err(format!(
                "maxGainDb must be in [0.0, 48.0], got {}",
                self.max_gain_db
            ));
        }
        Ok(())
    }
}

/// Sidechain ducking under speech.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct DuckingSpec {
    /// Enable ducking (default true).
    #[serde(default = "default_true")]
    pub enabled: bool,
    /// Speech track ids (defaults to tracks with role "speech").
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub speech_tracks: Vec<String>,
    /// Ducked track ids (defaults to "music"/"ambience" tracks).
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub ducked_tracks: Vec<String>,
    /// Trigger threshold in dBFS RMS (default -32, -60..0).
    #[serde(default = "default_duck_threshold_db")]
    pub threshold_db: f64,
    /// Gain reduction in dB (default -12, -36..0).
    #[serde(default = "default_duck_reduction_db")]
    pub reduction_db: f64,
    /// Attack ms (default 30, 1..500).
    #[serde(default = "default_duck_attack_ms")]
    pub attack_ms: f64,
    /// Hold ms (default 120, 0..2000).
    #[serde(default = "default_duck_hold_ms")]
    pub hold_ms: f64,
    /// Release ms (default 300, 10..3000).
    #[serde(default = "default_duck_release_ms")]
    pub release_ms: f64,
    /// Lookahead ms (default 20, 0..200).
    #[serde(default = "default_duck_lookahead_ms")]
    pub lookahead_ms: f64,
}

impl Default for DuckingSpec {
    fn default() -> Self {
        Self {
            enabled: true,
            speech_tracks: Vec::new(),
            ducked_tracks: Vec::new(),
            threshold_db: DEFAULT_DUCK_THRESHOLD_DB,
            reduction_db: DEFAULT_DUCK_REDUCTION_DB,
            attack_ms: DEFAULT_DUCK_ATTACK_MS,
            hold_ms: DEFAULT_DUCK_HOLD_MS,
            release_ms: DEFAULT_DUCK_RELEASE_MS,
            lookahead_ms: DEFAULT_DUCK_LOOKAHEAD_MS,
        }
    }
}

impl DuckingSpec {
    /// Validates numeric ranges, returning a descriptive error if invalid.
    pub fn validate(&self) -> Result<(), String> {
        if !self.threshold_db.is_finite() || !(-60.0..=0.0).contains(&self.threshold_db) {
            return Err(format!(
                "thresholdDb must be in [-60.0, 0.0], got {}",
                self.threshold_db
            ));
        }
        if !self.reduction_db.is_finite() || !(-36.0..=0.0).contains(&self.reduction_db) {
            return Err(format!(
                "reductionDb must be in [-36.0, 0.0], got {}",
                self.reduction_db
            ));
        }
        if !self.attack_ms.is_finite() || !(1.0..=500.0).contains(&self.attack_ms) {
            return Err(format!(
                "attackMs must be in [1.0, 500.0], got {}",
                self.attack_ms
            ));
        }
        if !self.hold_ms.is_finite() || !(0.0..=2000.0).contains(&self.hold_ms) {
            return Err(format!(
                "holdMs must be in [0.0, 2000.0], got {}",
                self.hold_ms
            ));
        }
        if !self.release_ms.is_finite() || !(10.0..=3000.0).contains(&self.release_ms) {
            return Err(format!(
                "releaseMs must be in [10.0, 3000.0], got {}",
                self.release_ms
            ));
        }
        if !self.lookahead_ms.is_finite() || !(0.0..=200.0).contains(&self.lookahead_ms) {
            return Err(format!(
                "lookaheadMs must be in [0.0, 200.0], got {}",
                self.lookahead_ms
            ));
        }
        Ok(())
    }
}

/// Timeline-level or export-level audio finishing configuration.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct AudioFinishSpec {
    /// Integrated loudness normalisation and 4× true-peak limiter settings.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub normalize: Option<LoudnessSpec>,
    /// Automatic ducking of music/ambience under speech.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub ducking: Option<DuckingSpec>,
}

impl AudioFinishSpec {
    /// Whether either normalisation or ducking is active.
    pub fn is_active(&self) -> bool {
        self.normalize.as_ref().is_some_and(|n| n.enabled)
            || self.ducking.as_ref().is_some_and(|d| d.enabled)
    }

    /// Validates both sub-specs when present.
    pub fn validate(&self) -> Result<(), String> {
        if let Some(norm) = &self.normalize {
            norm.validate()?;
        }
        if let Some(duck) = &self.ducking {
            duck.validate()?;
        }
        Ok(())
    }
}
