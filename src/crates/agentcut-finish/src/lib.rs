// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Determinism and broadcast finishing for agentcut:
//! - Deterministic PRNG seeding (`seed_to_f32` / `SplitMix64`) so every random
//!   shader or choice re-renders identically.
//! - Draft and final export presets ([`ExportPreset`]).
//! - Broadcast audio measurement (ITU-R BS.1770-4 K-weighted LUFS/LRA and
//!   4× oversampled polyphase Kaiser-sinc true peak).
//! - Lookahead speech-triggered sidechain ducking and closed-loop loudness
//!   normalisation (default `-14 LUFS`, `-1 dBTP`).

pub mod loudness;
pub mod master;
pub mod preset;
pub mod seed;
pub mod types;

pub use loudness::{LoudnessMetrics, SAMPLE_RATE, measure_stereo_f32, true_peak_envelope};
pub use master::{
    FinishReport, NormalizeOutcome, apply_ducking, finish_mix, limit_true_peak, normalize_loudness,
};
pub use preset::{PresetDefaults, fit_draft_dimensions};
pub use seed::{SplitMix64, seed_to_f32};
pub use types::{
    AudioFinishSpec, DEFAULT_DUCK_ATTACK_MS, DEFAULT_DUCK_HOLD_MS, DEFAULT_DUCK_LOOKAHEAD_MS,
    DEFAULT_DUCK_REDUCTION_DB, DEFAULT_DUCK_RELEASE_MS, DEFAULT_DUCK_THRESHOLD_DB,
    DEFAULT_MAX_GAIN_DB, DEFAULT_TARGET_LUFS, DEFAULT_TRUE_PEAK_DBTP, DuckingSpec, ExportPreset,
    LoudnessSpec, TrackRole,
};
