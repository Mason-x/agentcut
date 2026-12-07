// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Public request options, report structures, and error types for
//! `agentcut-inspect`.

use serde::{Deserialize, Serialize};
use thiserror::Error;

/// Errors raised while inspecting an open project's active timeline.
#[derive(Debug, Error)]
pub enum InspectError {
    /// One of the caller's options or ranges is invalid.
    #[error("{0}")]
    Invalid(String),
    /// The project has no active timeline or nothing to inspect.
    #[error("{0}")]
    Refused(String),
    /// Rendering, decoding, mixing, or file writing failed.
    #[error("{0}")]
    Failed(String),
}

// ---------------------------------------------------------------------------
// Cuts filmstrip
// ---------------------------------------------------------------------------

/// Options for [`crate::cuts_filmstrip`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CutsFilmstripOptions {
    /// Start of the timeline window to scan, in seconds; 0 when absent.
    #[serde(default)]
    pub from: Option<f64>,
    /// End of the timeline window to scan, in seconds; timeline end when absent.
    #[serde(default)]
    pub to: Option<f64>,
    /// Frames rendered before each cut point, 1 to 6; 2 when absent.
    #[serde(default)]
    pub before: Option<u32>,
    /// Frames rendered from each cut point onwards (`+0f`, `+1f`, ...), 1 to 6;
    /// 2 when absent.
    #[serde(default)]
    pub after: Option<u32>,
    /// Frame step between adjacent tiles around a cut, 1 to 15; 1 when absent.
    #[serde(default)]
    pub step_frames: Option<u32>,
    /// Height of each frame tile in pixels, 48 to 540; 180 when absent. Width
    /// preserves the timeline aspect ratio.
    #[serde(default)]
    pub tile_height: Option<u32>,
    /// Maximum number of cuts to include, 1 to 64; 24 when absent.
    #[serde(default)]
    pub max_cuts: Option<u32>,
    /// Include title/shape appearance and disappearance edges as cuts; false
    /// when absent (media picture cuts only).
    #[serde(default)]
    pub include_titles: Option<bool>,
    /// Burn row headers and per-tile offset/timestamp labels into the image;
    /// true when absent.
    #[serde(default)]
    pub labels: Option<bool>,
}

/// Classification of a detected visual cut on the timeline.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum CutKind {
    /// Two visual clips meet back-to-back on the same lane without a transition.
    HardCut,
    /// A visual cut covered by an enabled transition clip or `cut_in`.
    Transition,
    /// A visual clip starts without an immediately preceding clip on its lane.
    ClipStart,
    /// A visual clip ends without an immediately following clip on its lane.
    ClipEnd,
}

/// One sampled tile in a cut row of [`CutsFilmstripResult`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct FilmstripTile {
    /// Column index in the cut row (0-based).
    pub column: u32,
    /// Offset in frames relative to the cut frame (negative before, 0 at cut,
    /// positive after).
    pub frame_offset: i64,
    /// Timeline frame index actually sampled (clamped into `[0, total_frames - 1]`).
    pub frame: i64,
    /// Timeline timestamp in seconds.
    pub time: f64,
}

/// One cut row inside a cuts filmstrip composite image.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CutRow {
    /// 0-based row index in the strip.
    pub index: usize,
    /// Timeline instant of the cut in seconds.
    pub time: f64,
    /// Timeline frame index of the cut.
    pub frame: i64,
    /// What kind of visual cut this is.
    pub kind: CutKind,
    /// Internal track id where the primary cut sits, when applicable.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub track_id: Option<String>,
    /// Agent spec symbol for the track, when mapped.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub track_symbol: Option<String>,
    /// Outgoing clip id (internal Concat id), if a clip ends at the cut.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub outgoing_id: Option<String>,
    /// Agent spec symbol for the outgoing clip, when mapped.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub outgoing_symbol: Option<String>,
    /// Incoming clip id (internal Concat id), if a clip starts at the cut.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub incoming_id: Option<String>,
    /// Agent spec symbol for the incoming clip, when mapped.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub incoming_symbol: Option<String>,
    /// Transition package id when `kind == CutKind::Transition`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub transition_effect: Option<String>,
    /// Sampled tiles in this row from left to right.
    pub tiles: Vec<FilmstripTile>,
}

/// Result of [`crate::cuts_filmstrip`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CutsFilmstripResult {
    /// Composite PNG width in pixels (0 when no cuts exist).
    pub width: u32,
    /// Composite PNG height in pixels (0 when no cuts exist).
    pub height: u32,
    /// Width of each individual frame tile in pixels.
    pub tile_width: u32,
    /// Height of each individual frame tile in pixels.
    pub tile_height: u32,
    /// Output PNG file path when written to disk.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub path: Option<String>,
    /// Standard base64-encoded PNG when returned inline (omitted when written
    /// to disk or when there are no cuts).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub png: Option<String>,
    /// Timeline duration in seconds.
    pub duration: f64,
    /// Total visual cuts found inside the requested window before `max_cuts`.
    pub total_cuts: usize,
    /// True when more cuts existed than `max_cuts` allowed.
    pub truncated: bool,
    /// Rendered cut rows, top to bottom.
    pub cuts: Vec<CutRow>,
}

// ---------------------------------------------------------------------------
// Contact sheet
// ---------------------------------------------------------------------------

/// Options for [`crate::contact_sheet`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ContactSheetOptions {
    /// Start of the timeline range to sample, in seconds; 0 when absent.
    #[serde(default)]
    pub from: Option<f64>,
    /// End of the timeline range to sample, in seconds; timeline end when absent.
    #[serde(default)]
    pub to: Option<f64>,
    /// Number of evenly spaced frames to sample, 1 to 64; 12 when absent.
    #[serde(default)]
    pub count: Option<u32>,
    /// Number of columns in the grid, 1 to 12; 4 when absent.
    #[serde(default)]
    pub columns: Option<u32>,
    /// Width of each cell in pixels, 64 to 640; auto-fitted to ~1280 px wide
    /// when absent. Cell height preserves the timeline aspect ratio.
    #[serde(default)]
    pub tile_width: Option<u32>,
    /// Burn header and per-cell timestamp/frame labels into the sheet; true
    /// when absent.
    #[serde(default)]
    pub labels: Option<bool>,
}

/// One cell inside a [`ContactSheetResult`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ContactSheetFrame {
    /// 0-based cell index in reading order.
    pub index: usize,
    /// 0-based row in the grid.
    pub row: u32,
    /// 0-based column in the grid.
    pub column: u32,
    /// Timeline timestamp in seconds.
    pub time: f64,
    /// Timeline frame index.
    pub frame: i64,
    /// 64-bit perceptual difference hash (16 hex chars) for visual similarity checks.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub dhash: Option<String>,
}

/// Result of [`crate::contact_sheet`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ContactSheetResult {
    /// Composite PNG width in pixels.
    pub width: u32,
    /// Composite PNG height in pixels.
    pub height: u32,
    /// Timeline duration in seconds.
    pub duration: f64,
    /// Grid columns.
    pub columns: u32,
    /// Grid rows.
    pub rows: u32,
    /// Width of each frame tile in pixels.
    pub tile_width: u32,
    /// Height of each frame tile in pixels.
    pub tile_height: u32,
    /// Output PNG file path when written to disk.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub path: Option<String>,
    /// Standard base64-encoded PNG when returned inline.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub png: Option<String>,
    /// Sampled cells in reading order.
    pub frames: Vec<ContactSheetFrame>,
}

// ---------------------------------------------------------------------------
// Audio report
// ---------------------------------------------------------------------------

/// Options for [`crate::audio_report`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct AudioReportOptions {
    /// Start of the timeline window to analyse, in seconds; 0 when absent.
    #[serde(default)]
    pub from: Option<f64>,
    /// End of the timeline window to analyse, in seconds; timeline end when absent.
    #[serde(default)]
    pub to: Option<f64>,
    /// RMS level threshold in dBFS below which audio counts as silence;
    /// `-50.0` dBFS when absent.
    #[serde(default)]
    pub silence_threshold_db: Option<f64>,
    /// Minimum contiguous duration in seconds to report a silence span;
    /// `0.5` s when absent.
    #[serde(default)]
    pub min_silence_duration: Option<f64>,
    /// Sample amplitude threshold in dBFS at or above which samples count as
    /// clipping; `-0.05` dBFS when absent.
    #[serde(default)]
    pub clip_threshold_dbfs: Option<f64>,
    /// When `true`, analyse the raw pre-finish timeline mix without applying
    /// the project's `EditSpec.audio` ducking or loudness normalisation.
    #[serde(default)]
    pub raw: bool,
}

/// One contiguous silent stretch detected in the mixed timeline audio.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SilenceSpan {
    /// Start time on the timeline, in seconds.
    pub start: f64,
    /// End time on the timeline, in seconds.
    pub end: f64,
    /// Duration of the silence, in seconds.
    pub duration: f64,
    /// Average RMS level during the span in dBFS, or `None` for digital zero.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub avg_dbfs: Option<f64>,
}

/// One merged clipping region detected in the mixed timeline audio.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ClippingEvent {
    /// Start time of the clipping burst on the timeline, in seconds.
    pub start: f64,
    /// End time of the clipping burst on the timeline, in seconds.
    pub end: f64,
    /// Duration of the clipping burst, in seconds.
    pub duration: f64,
    /// Peak sample level within this burst in dBFS.
    pub peak_dbfs: f64,
    /// Peak 4× oversampled true peak within this burst in dBTP.
    pub peak_dbtp: f64,
    /// Count of channel-samples exceeding the clipping threshold in this burst.
    pub clipped_samples: u64,
}

/// Broadcast loudness, true peak, silence, and clipping analysis of the
/// timeline's mixed audio.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct AudioReport {
    /// Start of the analysed timeline range, in seconds.
    pub from: f64,
    /// End of the analysed timeline range, in seconds.
    pub to: f64,
    /// Analysed duration, in seconds.
    pub duration: f64,
    /// Sample rate of the analysed mix (`48000` Hz).
    pub sample_rate: u32,
    /// True when at least one unmuted audible clip contributed to the window.
    pub has_audio: bool,
    /// EBU R128 / ITU-R BS.1770-4 gated integrated loudness in LUFS, or `None`
    /// when the signal is below the −70 LUFS absolute gate (silence).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub integrated_lufs: Option<f64>,
    /// Maximum 400 ms momentary loudness in LUFS, or `None` for silence.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub momentary_max_lufs: Option<f64>,
    /// Maximum 3 s short-term loudness in LUFS, or `None` for silence.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub short_term_max_lufs: Option<f64>,
    /// EBU Tech 3342 loudness range (LRA) in LU when enough gated short-term
    /// blocks exist.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub loudness_range_lu: Option<f64>,
    /// Maximum 4× oversampled true peak across L/R in dBTP, or `None` for
    /// digital zero.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub true_peak_dbtp: Option<f64>,
    /// Timeline instant in seconds where `true_peak_dbtp` occurs.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub true_peak_time: Option<f64>,
    /// Maximum un-oversampled sample peak in dBFS, or `None` for digital zero.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub sample_peak_dbfs: Option<f64>,
    /// Total count of clipped channel-samples across the window.
    pub total_clipped_samples: u64,
    /// Detected contiguous silence spans.
    pub silences: Vec<SilenceSpan>,
    /// Detected clipping bursts.
    pub clipping: Vec<ClippingEvent>,
    /// True when speech-triggered ducking from `EditSpec.audio` was applied
    /// before measurement.
    #[serde(default)]
    pub ducking_applied: bool,
    /// True when loudness normalisation from `EditSpec.audio` was applied
    /// before measurement.
    #[serde(default)]
    pub normalize_applied: bool,
    /// Broad gain applied by loudness normalisation in dB, when active.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub applied_gain_db: Option<f64>,
}

// ---------------------------------------------------------------------------
// Timeline lint
// ---------------------------------------------------------------------------

/// Options for [`crate::timeline_lint`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TimelineLintOptions {
    /// Maximum clip duration in frames that triggers `flash_frame`; `3` frames
    /// when absent (clips of 1–3 frames are flagged).
    #[serde(default)]
    pub flash_frame_max_frames: Option<u32>,
    /// Horizontal title-safe margin as a fraction of frame width on each side
    /// (`0.0..0.5`); `0.05` (SMPTE 90% title-safe) when absent.
    #[serde(default)]
    pub safe_margin_x: Option<f64>,
    /// Vertical title-safe margin as a fraction of frame height on each side
    /// (`0.0..0.5`); `0.05` (SMPTE 90% title-safe) when absent.
    #[serde(default)]
    pub safe_margin_y: Option<f64>,
    /// Whether to mix and inspect audio cut boundaries for step pops/clicks;
    /// `true` when absent.
    #[serde(default)]
    pub check_audio_pops: Option<bool>,
    /// Minimum instantaneous sample-to-sample step amplitude (`0.0..=2.0`) to
    /// flag an audio pop at a cut; `0.08` (~−22 dBFS) when absent.
    #[serde(default)]
    pub pop_min_step: Option<f64>,
    /// Minimum ratio between the cut step and local surrounding RMS delta to
    /// distinguish a discontinuity pop from normal loud audio; `4.0` when absent.
    #[serde(default)]
    pub pop_min_ratio: Option<f64>,
    /// Render low-res timeline frames to detect `blank_frame` and `long_still` (`false` when absent unless `maxStaticGap` is set).
    #[serde(default)]
    pub check_video_frames: Option<bool>,
    /// Max near-static video span in seconds before flagging `long_still` (`4.0` when frame checks run).
    #[serde(default)]
    pub max_static_gap: Option<f64>,
    /// Frame sampling rate in fps for pixel QA (`0.5..=30.0`, default `4.0`).
    #[serde(default)]
    pub sample_fps: Option<f64>,
}

/// Severity of a [`LintIssue`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum LintSeverity {
    /// Definite edit defect (e.g., off-frame text, transition exceeding clip,
    /// audible cut pop, flash frame).
    Error,
    /// Likely defect or quality issue (e.g., title encroaching safe margin,
    /// visual gap).
    Warning,
}

/// Structured machine-readable fault code emitted by [`crate::timeline_lint`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, Debug, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum LintCode {
    /// Uncovered visual gap on the timeline (black hole between or before clips).
    Gap,
    /// Visual clip or title shorter than or equal to the flash-frame threshold.
    FlashFrame,
    /// Title text bounding box extends outside the title-safe area (or frame).
    TextOutsideSafeArea,
    /// Two visible titles overlap in both time and screen space.
    OverlappingTitles,
    /// Transition duration exceeds its adjacent/covered clip or overhangs it.
    TransitionLongerThanClip,
    /// Abrupt waveform discontinuity (click/pop) at an audio cut boundary.
    AudioPopAtCut,
    /// Nearly empty / uniform frame sandwiched between two pictures at a cut.
    BlankFrame,
    /// Near-static video stretch exceeding `maxStaticGap` seconds.
    LongStill,
}

/// Axis-aligned rectangle in normalised `[0, 1]` frame coordinates (`x` right,
/// `y` down). Values `< 0` or `> 1` lie outside the visible frame.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct NormalizedRect {
    /// Left edge fraction (`0` = left border).
    pub left: f64,
    /// Top edge fraction (`0` = top border).
    pub top: f64,
    /// Right edge fraction (`1` = right border).
    pub right: f64,
    /// Bottom edge fraction (`1` = bottom border).
    pub bottom: f64,
}

/// Reference to a timeline item involved in a [`LintIssue`], carrying both the
/// internal Concat id and its agent spec symbol when mapped.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LintItemRef {
    /// Internal Concat `ItemId` (e.g. `"c1"`).
    pub item_id: String,
    /// Agent spec symbol (e.g. `"intro_title"`), when mapped.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub symbol: Option<String>,
    /// Internal Concat `LaneId` (e.g. `"t1"`).
    pub track_id: String,
    /// Agent spec track symbol (e.g. `"V1"`), when mapped.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub track_symbol: Option<String>,
}

/// One fault detected on the active timeline.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LintIssue {
    /// Structured fault category.
    pub code: LintCode,
    /// Issue severity.
    pub severity: LintSeverity,
    /// Timeline timestamp where the fault starts or occurs, in seconds.
    pub time: f64,
    /// Span duration in seconds, when the fault covers an interval (e.g. gap,
    /// flash frame, overlapping titles, transition).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub duration: Option<f64>,
    /// Human-readable explanation of the fault and measurements.
    pub message: String,
    /// Items involved in this fault.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub items: Vec<LintItemRef>,
    /// Screen bounding box (or overlap box) in normalised `[0, 1]` coordinates,
    /// for spatial title faults.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub rect: Option<NormalizedRect>,
    /// Structured fault-specific measurements (e.g. `stepAmplitude`,
    /// `localRatio`, `violatedEdges`, `frames`).
    #[serde(default, skip_serializing_if = "serde_json::Map::is_empty")]
    pub details: serde_json::Map<String, serde_json::Value>,
}

/// Full lint report returned by [`crate::timeline_lint`].
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TimelineLintReport {
    /// True when zero issues were found.
    pub ok: bool,
    /// Timeline duration in seconds.
    pub duration: f64,
    /// Timeline frame rate in frames per second.
    pub fps: f64,
    /// Number of issues with [`LintSeverity::Error`].
    pub error_count: usize,
    /// Number of issues with [`LintSeverity::Warning`].
    pub warning_count: usize,
    /// All detected issues, sorted by timeline time then code.
    pub issues: Vec<LintIssue>,
}
