// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Public request, reply, and error types for [`crate`].

use serde::{Deserialize, Serialize};
use thiserror::Error;

/// Errors raised during speech alignment or external TTS synthesis.
#[derive(Debug, Error)]
pub enum VoiceError {
    /// Caller supplied invalid parameters or a disallowed model.
    #[error("{0}")]
    Invalid(String),
    /// External TTS service or local Whisper binary is unavailable or failed.
    #[error("{0}")]
    Failed(String),
}

/// One raw recognised word with timestamps in seconds.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TimedWord {
    /// Recognised surface text.
    pub text: String,
    /// Start time in seconds.
    pub start: f64,
    /// End time in seconds.
    pub end: f64,
}

/// One script word aligned to audio timestamps in seconds.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct AlignedWord {
    /// Zero-based index in the aligned word list.
    pub index: usize,
    /// Original script token text (preserving exact spelling & punctuation).
    pub text: String,
    /// Lowercase normalised comparison form.
    pub norm: String,
    /// Start time in seconds.
    pub start: f64,
    /// End time in seconds.
    pub end: f64,
    /// Whether this token matched recognition directly (`false` = interpolated).
    pub matched: bool,
}

/// One sentence-level cue grouping aligned words.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct AlignedCue {
    /// Cue start time in seconds.
    pub start: f64,
    /// Cue end time in seconds.
    pub end: f64,
    /// Rejoined sentence text.
    pub text: String,
    /// Aligned words belonging to this cue.
    pub words: Vec<AlignedWord>,
}

/// Canonical word-level alignment output (compatible with `words.json` / SRT).
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct AlignedTimeline {
    /// Audio or timeline duration in seconds.
    pub duration: f64,
    /// Provenance label (e.g. `"whisper.cpp+script"`, `"words+script"`).
    pub source: String,
    /// Fraction of script words directly matched (`0.0..=1.0`).
    pub match_ratio: f64,
    /// Aligned words in script order.
    pub words: Vec<AlignedWord>,
    /// Sentence cues grouped from `words`.
    pub cues: Vec<AlignedCue>,
    /// Path to generated `.srt` subtitle file, when `srtOutput` was requested.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub srt_path: Option<String>,
}

/// One voice profile offered by an external TTS backend.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct VoiceProfile {
    /// Backend-specific voice/profile id.
    pub id: String,
    /// Display name.
    pub name: String,
    /// Language code or name (e.g. `"en"`, `"zh"`, `"multi"`).
    pub language: String,
    /// Voice category or gender/persona summary.
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub kind: String,
    /// Optional style or persona description.
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub description: String,
}

/// One directed passage for multi-style Gemini TTS synthesis.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct DirectedPassage {
    /// Passage text to speak.
    pub text: String,
    /// Optional per-passage style direction.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub style: Option<String>,
}

/// External TTS backend selector.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum ExternalTtsEngine {
    /// Local VoiceStudio HTTP server (`POST /generate`).
    Voicestudio,
    /// Google Gemini TTS API (`gemini-*-tts` models ONLY).
    Gemini,
}

/// Options for synthesising speech via an external TTS backend.
#[derive(Clone, Debug)]
pub struct ExternalTtsRequest {
    /// Backend engine (`voicestudio` or `gemini`).
    pub engine: ExternalTtsEngine,
    /// Script text to speak (ignored when `passages` is non-empty on Gemini).
    pub text: String,
    /// Destination `.wav` file path.
    pub output: String,
    /// Voice or profile id (VoiceStudio `profile_id`, Gemini `voiceName`).
    pub voice: Option<String>,
    /// Language tag (e.g. `"en"`, `"zh"`).
    pub language: Option<String>,
    /// Optional deterministic seed (VoiceStudio).
    pub seed: Option<i64>,
    /// Optional director style notes (Gemini TTS) or delivery `instruct` (VoiceStudio).
    pub style: Option<String>,
    /// Optional TTS model name (Gemini: must be a `*-tts` model; VoiceStudio: engine override).
    pub model: Option<String>,
    /// Optional VoiceStudio base URL override.
    pub url: Option<String>,
    /// Optional directed passages (Gemini TTS Interactions API).
    pub passages: Vec<DirectedPassage>,
}

/// Result returned by [`crate::tts::synthesize`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ExternalTtsResult {
    /// Backend that synthesized the audio (`"voicestudio"` or `"gemini"`).
    pub engine: String,
    /// Written WAV file path.
    pub output: String,
    /// Synthesized audio duration in seconds.
    pub duration: f64,
    /// Voice/profile id used.
    pub voice: String,
    /// Model or engine name used, when reported.
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub model: String,
    /// Optional word-level alignment when `align: true` was requested.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub alignment: Option<AlignedTimeline>,
}
