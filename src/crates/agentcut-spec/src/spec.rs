// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Declarative edit specification types.
//!
//! An [`EditSpec`] describes the entire active timeline as one self-contained
//! JSON document: sequence settings, media bin, ordered tracks (bottom to top),
//! and items (clips, transitions, titles, effect layers, and sound layers).
//! Agents choose their own symbolic ids; the engine maps them to internal
//! Concat document ids.

use std::collections::BTreeMap;

use agentcut_finish::{AudioFinishSpec, TrackRole};
use concat_doc::model::{Blend, Color, ColorSpace, Ease, TextAlign, TextCase, Title};
use serde::{Deserialize, Serialize};

/// Current declarative edit specification schema version.
pub const SPEC_VERSION: u32 = 1;

fn default_version() -> u32 {
    SPEC_VERSION
}

fn default_one_u32() -> u32 {
    1
}

fn default_one_f64() -> f64 {
    1.0
}

fn default_true() -> bool {
    true
}

fn is_true(v: &bool) -> bool {
    *v
}

fn is_false(v: &bool) -> bool {
    !*v
}

fn is_zero_f64(v: &f64) -> bool {
    *v == 0.0
}

fn is_one_f64(v: &f64) -> bool {
    *v == 1.0
}

/// A complete declarative edit specification for a project's active timeline.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct EditSpec {
    /// Specification schema version (currently `1`). Defaults to `1`.
    #[serde(default = "default_version")]
    pub version: u32,
    /// Timeline output settings (resolution, frame rate, background, linkage).
    /// When omitted on `spec_apply`, existing sequence settings are preserved.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub video: Option<VideoSpec>,
    /// Media files in the bin, keyed by agent-chosen symbolic id (e.g. `"intro"`).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub media: BTreeMap<String, MediaSpec>,
    /// Tracks ordered from bottom (`tracks[0]`, the main lane) to top.
    #[serde(default)]
    pub tracks: Vec<TrackSpec>,
    /// Deterministic seed for procedural shaders and random choices (default
    /// unseeded / `0`). Persists in project metadata so re-renders hash
    /// identically.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub seed: Option<u64>,
    /// Timeline-level audio finishing settings (loudness normalisation and
    /// ducking under speech).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub audio: Option<AudioFinishSpec>,
}

impl Default for EditSpec {
    fn default() -> Self {
        Self {
            version: SPEC_VERSION,
            video: None,
            media: BTreeMap::new(),
            tracks: Vec::new(),
            seed: None,
            audio: None,
        }
    }
}

/// Output frame and sequence-level settings for the active timeline.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct VideoSpec {
    /// Timeline name. When omitted on apply, the existing sequence name is kept.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    /// Frame width in pixels (`1..=8192`).
    pub width: u32,
    /// Frame height in pixels (`1..=8192`).
    pub height: u32,
    /// Frame rate numerator (e.g. `30`, `60`, `24000`).
    pub rate_num: u32,
    /// Frame rate denominator (e.g. `1`, `1001`). Defaults to `1`.
    #[serde(default = "default_one_u32")]
    pub rate_den: u32,
    /// Colour space (`"sdr"`, `"hlg"`, `"pq"`). Defaults to `"sdr"`.
    #[serde(default, skip_serializing_if = "ColorSpaceSpec::is_sdr")]
    pub color_space: ColorSpaceSpec,
    /// Canvas colour behind uncovered areas as `#rrggbb` or `#rrggbbaa`.
    /// Defaults to `"#000000"`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub canvas: Option<String>,
    /// Background fill behind the lowest picture track.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub background: Option<BackgroundSpec>,
    /// Whether ripple edits on the main lane link other lanes (default `true`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub linkage: Option<bool>,
}

/// Working / output colour space.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Default, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum ColorSpaceSpec {
    /// Rec. 709 SDR.
    #[default]
    Sdr,
    /// Rec. 2020 Hybrid Log-Gamma HDR.
    Hlg,
    /// Rec. 2020 Perceptual Quantiser HDR.
    Pq,
}

impl ColorSpaceSpec {
    fn is_sdr(&self) -> bool {
        matches!(self, Self::Sdr)
    }

    /// Converts to the document's colour space enum.
    pub fn to_doc(self) -> ColorSpace {
        match self {
            Self::Sdr => ColorSpace::Sdr,
            Self::Hlg => ColorSpace::Hlg,
            Self::Pq => ColorSpace::Pq,
        }
    }

    /// Converts from the document's colour space enum.
    pub fn from_doc(space: &ColorSpace) -> Self {
        match space {
            ColorSpace::Hlg => Self::Hlg,
            ColorSpace::Pq => Self::Pq,
            _ => Self::Sdr,
        }
    }
}

/// What fills the frame behind pictures that do not cover it.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "camelCase", deny_unknown_fields)]
pub enum BackgroundSpec {
    /// Plain canvas (black unless `canvas` sets another colour).
    None,
    /// The clip's own picture, enlarged to cover and blurred (`amount` in `0..=1`).
    Blur {
        /// Blur softness in `0..=1`.
        amount: f64,
    },
    /// A solid colour (`#rrggbb` or `#rrggbbaa`).
    Color {
        /// Hex colour string.
        color: String,
    },
    /// A still image from `spec.media`, referenced by its symbolic media key.
    Image {
        /// Symbolic key in `spec.media` pointing to an image asset.
        media: String,
    },
}

/// One media file declared in the bin.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct MediaSpec {
    /// File path on disk.
    pub file: String,
    /// Optional display name in the bin (defaults to the file's basename).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
}

/// One track (lane) in the timeline stack.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct TrackSpec {
    /// Agent-chosen unique symbolic track id (e.g. `"V1"`, `"titles"`, `"A1"`).
    pub id: String,
    /// Optional editorial role (`"video"`, `"speech"`, `"music"`, `"sfx"`,
    /// `"ambience"`) used by automatic speech-triggered ducking.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub role: Option<TrackRole>,
    /// Whether pictures on this track are drawn (default `true`).
    #[serde(default = "default_true", skip_serializing_if = "is_true")]
    pub visible: bool,
    /// Whether sound on this track is muted (default `false`).
    #[serde(default, skip_serializing_if = "is_false")]
    pub muted: bool,
    /// Non-overlapping items placed on this track.
    #[serde(default)]
    pub items: Vec<ItemSpec>,
}

/// One item placed on a track.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "camelCase", deny_unknown_fields)]
pub enum ItemSpec {
    /// A cut of a video, image, or audio file from `spec.media`.
    Clip(ClipSpec),
    /// A transition placed over items on lower tracks.
    Transition(TransitionSpec),
    /// A rendered text title.
    Title(TitleSpec),
    /// An adjustment / look layer applying picture effects to everything beneath it.
    EffectLayer(EffectLayerSpec),
    /// A sound layer applying audio filters to the audible mix over its span.
    SoundLayer(SoundLayerSpec),
}

impl ItemSpec {
    /// Returns the item's agent-chosen symbolic id.
    pub fn id(&self) -> &str {
        match self {
            Self::Clip(c) => &c.id,
            Self::Transition(t) => &t.id,
            Self::Title(t) => &t.id,
            Self::EffectLayer(l) => &l.id,
            Self::SoundLayer(l) => &l.id,
        }
    }

    /// Returns the item's timeline start in seconds.
    pub fn start(&self) -> f64 {
        match self {
            Self::Clip(c) => c.start,
            Self::Transition(t) => t.start,
            Self::Title(t) => t.start,
            Self::EffectLayer(l) => l.start,
            Self::SoundLayer(l) => l.start,
        }
    }

    /// Returns the item's timeline duration in seconds.
    pub fn duration(&self) -> f64 {
        match self {
            Self::Clip(c) => c.duration,
            Self::Transition(t) => t.duration,
            Self::Title(t) => t.duration,
            Self::EffectLayer(l) => l.duration,
            Self::SoundLayer(l) => l.duration,
        }
    }

    /// Whether this item is a standalone transition item.
    pub fn is_transition(&self) -> bool {
        matches!(self, Self::Transition(_))
    }
}

/// What part of a media file a clip plays.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Default, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum TakeSpec {
    /// Everything the file has (video + audio, image, or audio).
    #[default]
    Whole,
    /// Sound alone from a video or audio file.
    Sound,
}

impl TakeSpec {
    fn is_whole(&self) -> bool {
        matches!(self, Self::Whole)
    }
}

/// A cut of a media asset placed on a track.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ClipSpec {
    /// Agent-chosen unique symbolic item id.
    pub id: String,
    /// Optional human-readable label for the clip.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    /// Symbolic media key from `spec.media`.
    pub media: String,
    /// What of the file to play: `"whole"` (default) or `"sound"`.
    #[serde(default, skip_serializing_if = "TakeSpec::is_whole")]
    pub take: TakeSpec,
    /// Optional audio stream index within the file.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub stream: Option<u32>,
    /// Timeline start time in seconds (`>= 0`).
    pub start: f64,
    /// Timeline duration in seconds (`> 0`).
    pub duration: f64,
    /// Source in-point in seconds (`>= 0`, default `0.0`).
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub source_start: f64,
    /// Playback speed factor (`0.0625..=16.0`, or negative for reverse; default `1.0`).
    #[serde(default = "default_one_f64", skip_serializing_if = "is_one_f64")]
    pub speed: f64,
    /// Picture placement, scale, rotation, stretch, and flips.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub transform: Option<TransformSpec>,
    /// Picture opacity in `0..=1` (default `1.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub opacity: Option<f64>,
    /// Blend mode against lower tracks (default `"normal"`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub blend: Option<BlendSpec>,
    /// Edge crop ratios in `0..1`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub crop: Option<CropSpec>,
    /// Clip-specific background fill overriding the timeline's.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub background: Option<BackgroundSpec>,
    /// Audio volume, fades, mute, and pitch preservation.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub audio: Option<AudioSpec>,
    /// Picture effects / looks applied in order.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub effects: Vec<EffectSpec>,
    /// Audio filters applied in order.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub filters: Vec<EffectSpec>,
    /// Optional transition attached directly to the cut into this clip.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cut_in: Option<CutInSpec>,
    /// Optional keyframes on animatable clip properties (`at` in seconds from clip start).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub keyframes: BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
}

/// A standalone transition placed on a track above one or more clips.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct TransitionSpec {
    /// Agent-chosen unique symbolic item id.
    pub id: String,
    /// Optional human-readable label.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    /// Timeline start time in seconds (`>= 0`).
    pub start: f64,
    /// Timeline duration in seconds (`> 0`).
    pub duration: f64,
    /// Transition package id from the catalogue (e.g. `"concat.whip-pan"`).
    pub package: String,
    /// Whether the transition is active (default `true`).
    #[serde(default = "default_true", skip_serializing_if = "is_true")]
    pub enabled: bool,
    /// Parameter overrides keyed by manifest parameter key.
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub params: BTreeMap<String, f64>,
    /// Optional parameter keyframes (`at` in seconds from transition start).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub param_keyframes: BTreeMap<String, Vec<KeyframeSpec>>,
}

/// A transition on the cut into a clip.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CutInSpec {
    /// Transition package id from the catalogue (e.g. `"concat.cross-dissolve"`).
    pub package: String,
    /// Transition length in seconds (`> 0`).
    pub duration: f64,
    /// Whether the transition is active (default `true`).
    #[serde(default = "default_true", skip_serializing_if = "is_true")]
    pub enabled: bool,
    /// Parameter overrides keyed by manifest parameter key.
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub params: BTreeMap<String, f64>,
    /// Optional parameter keyframes (`at` in seconds from clip start).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub param_keyframes: BTreeMap<String, Vec<KeyframeSpec>>,
}

/// A rendered text title placed on a track.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct TitleSpec {
    /// Agent-chosen unique symbolic item id.
    pub id: String,
    /// Optional human-readable label.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    /// Timeline start time in seconds (`>= 0`).
    pub start: f64,
    /// Timeline duration in seconds (`> 0`).
    pub duration: f64,
    /// The text content (newlines allowed).
    pub text: String,
    /// Font family name (defaults to `"Hanken Grotesk"`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub font_family: Option<String>,
    /// Font cap height as a fraction of frame height (`> 0`, default `0.09`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub font_size: Option<f64>,
    /// Font weight (`100..=900`, default `700`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub font_weight: Option<f64>,
    /// Italic styling (default `false`).
    #[serde(default, skip_serializing_if = "is_false")]
    pub italic: bool,
    /// Underline styling (default `false`).
    #[serde(default, skip_serializing_if = "is_false")]
    pub underline: bool,
    /// Strikethrough styling (default `false`).
    #[serde(default, skip_serializing_if = "is_false")]
    pub strikethrough: bool,
    /// Fill colour as `#rrggbb` or `#rrggbbaa` (default `"#ffffff"`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub color: Option<String>,
    /// Text-specific opacity in `0..=1` (default `1.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub text_opacity: Option<f64>,
    /// Line alignment (`"left"`, `"center"`, `"right"`, default `"center"`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub align: Option<TextAlignSpec>,
    /// Text casing transform (`"original"`, `"upper"`, `"lower"`, `"sentence"`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub case: Option<TextCaseSpec>,
    /// Line height multiple (`>= 0.5`, default `1.2`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub line_height: Option<f64>,
    /// Letter tracking as a fraction of frame height (default `0.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tracking: Option<f64>,
    /// Maximum line wrap width as a fraction of frame width (`>= 0`, `0` = no limit).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub max_width: Option<f64>,
    /// Fixed block height as a fraction of frame height (`>= 0`, `0` = auto).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub max_height: Option<f64>,
    /// Outline colour as `#rrggbb` or `#rrggbbaa` (default `"#000000"`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub stroke_color: Option<String>,
    /// Outline thickness as a fraction of frame height (`>= 0`, default `0.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub stroke_width: Option<f64>,
    /// Drop shadow enabled (default `true`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub shadow: Option<bool>,
    /// Optional background plate colour as `#rrggbb` or `#rrggbbaa`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub plate: Option<String>,
    /// Horizontal plate padding as a fraction of frame height (`>= 0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub plate_padding_x: Option<f64>,
    /// Vertical plate padding as a fraction of frame height (`>= 0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub plate_padding_y: Option<f64>,
    /// Plate corner radius as a fraction of frame height (`>= 0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub plate_radius: Option<f64>,
    /// Styled character ranges within `text`.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub runs: Vec<TextRunSpec>,
    /// Picture placement, scale, rotation, stretch, and flips.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub transform: Option<TransformSpec>,
    /// Item opacity in `0..=1` (default `1.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub opacity: Option<f64>,
    /// Blend mode against lower tracks.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub blend: Option<BlendSpec>,
    /// Picture effects applied to the rendered title.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub effects: Vec<EffectSpec>,
    /// Optional keyframes on animatable item properties (`at` in seconds from title start).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub keyframes: BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
}

/// Per-range styling override on characters `[start, end)` of a title's text.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct TextRunSpec {
    /// Start character index (Unicode scalar index, inclusive).
    pub start: u32,
    /// End character index (Unicode scalar index, exclusive; must be `> start`).
    pub end: u32,
    /// Optional fill colour override (`#rrggbb` or `#rrggbbaa`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub color: Option<String>,
    /// Optional size multiplier over the title's font size (`0.1..=10.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub font_scale: Option<f64>,
    /// Optional weight override (`100..=900`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub font_weight: Option<f64>,
    /// Optional italic override.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub italic: Option<bool>,
    /// Optional underline override.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub underline: Option<bool>,
    /// Optional strikethrough override.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub strikethrough: Option<bool>,
    /// Optional stroke colour override (`#rrggbb` or `#rrggbbaa`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub stroke_color: Option<String>,
}

/// An adjustment / look layer treating everything rendered beneath it.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct EffectLayerSpec {
    /// Agent-chosen unique symbolic item id.
    pub id: String,
    /// Optional human-readable label.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    /// Timeline start time in seconds (`>= 0`).
    pub start: f64,
    /// Timeline duration in seconds (`> 0`).
    pub duration: f64,
    /// Layer strength in `0..=1` (default `1.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub opacity: Option<f64>,
    /// Picture effects / looks applied in order.
    #[serde(default)]
    pub effects: Vec<EffectSpec>,
    /// Optional keyframes on animatable layer properties (e.g. `opacity`).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub keyframes: BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
}

/// A sound treatment layer applying audio filters to the mix over its span.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct SoundLayerSpec {
    /// Agent-chosen unique symbolic item id.
    pub id: String,
    /// Optional human-readable label.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    /// Timeline start time in seconds (`>= 0`).
    pub start: f64,
    /// Timeline duration in seconds (`> 0`).
    pub duration: f64,
    /// Wet/dry mix strength in `0..=1` (default `1.0`).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub opacity: Option<f64>,
    /// Optional audio settings (fades, mute, volume).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub audio: Option<AudioSpec>,
    /// Audio filter packages applied in order.
    #[serde(default)]
    pub filters: Vec<EffectSpec>,
    /// Optional keyframes on animatable properties (e.g. `opacity`, `volume`).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub keyframes: BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
}

/// One picture effect, colour look, or audio filter in a chain.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct EffectSpec {
    /// Optional agent-chosen symbolic id for stable id mapping across edits.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub id: Option<String>,
    /// Package id from the catalogue (e.g. `"concat.film"`, `"concat.warm"`).
    pub package: String,
    /// Whether the effect is active (default `true`).
    #[serde(default = "default_true", skip_serializing_if = "is_true")]
    pub enabled: bool,
    /// Parameter values keyed by manifest parameter key (and `"intensity"` in
    /// `0..=100` for `filter` packages).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub params: BTreeMap<String, f64>,
    /// Optional parameter keyframes (`at` in seconds from the owning item's start).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub param_keyframes: BTreeMap<String, Vec<KeyframeSpec>>,
}

/// Picture placement, scale, rotation, stretch, and flips.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct TransformSpec {
    /// Horizontal offset from centre as a share of frame width (default `0.0`).
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub offset_x: f64,
    /// Vertical offset from centre as a share of frame height (default `0.0`).
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub offset_y: f64,
    /// Scale factor over the fitted size (`> 0`, default `1.0`).
    #[serde(default = "default_one_f64", skip_serializing_if = "is_one_f64")]
    pub scale: f64,
    /// Clockwise rotation in degrees (default `0.0`).
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub rotation: f64,
    /// Horizontal stretch factor (`> 0`, default `1.0`).
    #[serde(default = "default_one_f64", skip_serializing_if = "is_one_f64")]
    pub stretch_x: f64,
    /// Vertical stretch factor (`> 0`, default `1.0`).
    #[serde(default = "default_one_f64", skip_serializing_if = "is_one_f64")]
    pub stretch_y: f64,
    /// Mirror horizontally (default `false`).
    #[serde(default, skip_serializing_if = "is_false")]
    pub flip_h: bool,
    /// Mirror vertically (default `false`).
    #[serde(default, skip_serializing_if = "is_false")]
    pub flip_v: bool,
}

impl Default for TransformSpec {
    fn default() -> Self {
        Self {
            offset_x: 0.0,
            offset_y: 0.0,
            scale: 1.0,
            rotation: 0.0,
            stretch_x: 1.0,
            stretch_y: 1.0,
            flip_h: false,
            flip_v: false,
        }
    }
}

impl TransformSpec {
    /// Whether all transform values are at their defaults.
    pub fn is_default(&self) -> bool {
        *self == Self::default()
    }
}

/// Edge crop fractions in `0..1` (`left + right < 1` and `top + bottom < 1`).
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CropSpec {
    /// Fraction cut off the left edge.
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub left: f64,
    /// Fraction cut off the top edge.
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub top: f64,
    /// Fraction cut off the right edge.
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub right: f64,
    /// Fraction cut off the bottom edge.
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub bottom: f64,
}

/// Audio mixing settings for a clip or sound layer.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct AudioSpec {
    /// Linear gain (`>= 0`, `1.0` = unity, default `1.0`).
    #[serde(default = "default_one_f64", skip_serializing_if = "is_one_f64")]
    pub volume: f64,
    /// Head fade-in length in seconds (`>= 0`, default `0.0`).
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub fade_in: f64,
    /// Tail fade-out length in seconds (`>= 0`, default `0.0`).
    #[serde(default, skip_serializing_if = "is_zero_f64")]
    pub fade_out: f64,
    /// Silence this item's audio (default `false`).
    #[serde(default, skip_serializing_if = "is_false")]
    pub muted: bool,
    /// Preserve pitch when speed != 1.0 (default `true`).
    #[serde(default = "default_true", skip_serializing_if = "is_true")]
    pub keep_pitch: bool,
}

impl Default for AudioSpec {
    fn default() -> Self {
        Self {
            volume: 1.0,
            fade_in: 0.0,
            fade_out: 0.0,
            muted: false,
            keep_pitch: true,
        }
    }
}

impl AudioSpec {
    /// Whether all audio fields are at their defaults.
    pub fn is_default(&self) -> bool {
        *self == Self::default()
    }
}

/// Picture blend mode against lower tracks.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Default, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum BlendSpec {
    /// Standard alpha over.
    #[default]
    Normal,
    /// Multiply.
    Multiply,
    /// Screen.
    Screen,
    /// Additive.
    Add,
    /// Lighter of the two.
    Lighten,
    /// Darker of the two.
    Darken,
}

impl BlendSpec {
    /// Converts to the document's blend mode.
    pub fn to_doc(self) -> Blend {
        match self {
            Self::Normal => Blend::Normal,
            Self::Multiply => Blend::Multiply,
            Self::Screen => Blend::Screen,
            Self::Add => Blend::Add,
            Self::Lighten => Blend::Lighten,
            Self::Darken => Blend::Darken,
        }
    }

    /// Converts from the document's blend mode.
    pub fn from_doc(blend: &Blend) -> Self {
        match blend {
            Blend::Multiply => Self::Multiply,
            Blend::Screen => Self::Screen,
            Blend::Add => Self::Add,
            Blend::Lighten => Self::Lighten,
            Blend::Darken => Self::Darken,
            _ => Self::Normal,
        }
    }
}

/// Text line alignment.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Default, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum TextAlignSpec {
    /// Left-aligned on the anchor.
    Left,
    /// Centred on the anchor.
    #[default]
    Center,
    /// Right-aligned on the anchor.
    Right,
}

impl TextAlignSpec {
    /// Converts to the document's text alignment.
    pub fn to_doc(self) -> TextAlign {
        match self {
            Self::Left => TextAlign::Left,
            Self::Center => TextAlign::Center,
            Self::Right => TextAlign::Right,
        }
    }

    /// Converts from the document's text alignment.
    pub fn from_doc(align: &TextAlign) -> Self {
        match align {
            TextAlign::Left => Self::Left,
            TextAlign::Right => Self::Right,
            _ => Self::Center,
        }
    }
}

/// Text casing transformation.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, Default, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum TextCaseSpec {
    /// Render as written.
    #[default]
    Original,
    /// All upper case.
    Upper,
    /// All lower case.
    Lower,
    /// Sentence case.
    Sentence,
}

impl TextCaseSpec {
    /// Converts to the document's text case.
    pub fn to_doc(self) -> TextCase {
        match self {
            Self::Original => TextCase::Original,
            Self::Upper => TextCase::Upper,
            Self::Lower => TextCase::Lower,
            Self::Sentence => TextCase::Sentence,
        }
    }

    /// Converts from the document's text case.
    pub fn from_doc(case: &TextCase) -> Self {
        match case {
            TextCase::Upper => Self::Upper,
            TextCase::Lower => Self::Lower,
            TextCase::Sentence => Self::Sentence,
            _ => Self::Original,
        }
    }
}

/// Animatable properties on a timeline item.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum KeyPropertySpec {
    /// Horizontal offset (`picture.offset_x`).
    OffsetX,
    /// Vertical offset (`picture.offset_y`).
    OffsetY,
    /// Uniform scale (`picture.scale`).
    Scale,
    /// Clockwise degrees (`picture.rotation`).
    Rotation,
    /// Horizontal stretch (`picture.stretch_x`).
    StretchX,
    /// Vertical stretch (`picture.stretch_y`).
    StretchY,
    /// Opacity / layer strength (`picture.opacity`).
    Opacity,
    /// Audio gain (`sound.volume`).
    Volume,
}

/// One keyframe on an animatable item or effect parameter.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct KeyframeSpec {
    /// Time in seconds relative to the item's timeline start (must be strictly
    /// increasing across keyframes of the same property).
    pub at: f64,
    /// Value at this keyframe.
    pub value: f64,
    /// Optional CSS cubic-bezier easing `[x1, y1, x2, y2]` (`x1, x2` in `0..=1`).
    /// Defaults to linear `[0, 0, 1, 1]`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub ease: Option<[f64; 4]>,
}

/// Parses a `#rrggbb` or `#rrggbbaa` hex string into a [`Color`].
pub fn parse_color(text: &str) -> Option<Color> {
    let hex = text.strip_prefix('#')?;
    match hex.len() {
        6 => {
            let r = u8::from_str_radix(&hex[0..2], 16).ok()?;
            let g = u8::from_str_radix(&hex[2..4], 16).ok()?;
            let b = u8::from_str_radix(&hex[4..6], 16).ok()?;
            Some(Color { r, g, b, a: 255 })
        }
        8 => {
            let r = u8::from_str_radix(&hex[0..2], 16).ok()?;
            let g = u8::from_str_radix(&hex[2..4], 16).ok()?;
            let b = u8::from_str_radix(&hex[4..6], 16).ok()?;
            let a = u8::from_str_radix(&hex[6..8], 16).ok()?;
            Some(Color { r, g, b, a })
        }
        _ => None,
    }
}

/// Formats a [`Color`] canonically as `#rrggbb` (when opaque) or `#rrggbbaa`.
pub fn format_color(color: Color) -> String {
    if color.a == 255 {
        format!("#{:02x}{:02x}{:02x}", color.r, color.g, color.b)
    } else {
        format!(
            "#{:02x}{:02x}{:02x}{:02x}",
            color.r, color.g, color.b, color.a
        )
    }
}

/// Converts an optional `[x1, y1, x2, y2]` ease spec into a document [`Ease`].
pub fn ease_to_doc(ease: Option<[f64; 4]>) -> Ease {
    match ease {
        Some([x1, y1, x2, y2]) => Ease::Bezier { x1, y1, x2, y2 },
        None => Ease::LINEAR,
    }
}

/// Converts a document [`Ease`] into an optional `[x1, y1, x2, y2]` ease spec
/// (`None` for linear).
pub fn ease_from_doc(ease: &Ease) -> Option<[f64; 4]> {
    match ease {
        Ease::Bezier { x1, y1, x2, y2 } => {
            if (*x1, *y1, *x2, *y2) == (0.0, 0.0, 1.0, 1.0) {
                None
            } else {
                Some([*x1, *y1, *x2, *y2])
            }
        }
        Ease::Unknown(_) => None,
    }
}

/// Builds a document [`Title`] from a [`TitleSpec`], applying `Title::default()`
/// for omitted optional fields.
pub fn title_to_doc(spec: &TitleSpec) -> Result<Title, String> {
    let mut title = Title::default();
    title.content.clone_from(&spec.text);
    if let Some(ref family) = spec.font_family {
        title.font_family.clone_from(family);
    }
    if let Some(size) = spec.font_size {
        title.font_size = size;
    }
    if let Some(weight) = spec.font_weight {
        title.font_weight = weight;
    }
    title.italic = spec.italic;
    title.underline = spec.underline;
    title.strikethrough = spec.strikethrough;
    if let Some(ref c) = spec.color {
        title.color = parse_color(c).ok_or_else(|| format!("invalid colour {c:?}"))?;
    }
    if let Some(opacity) = spec.text_opacity {
        title.opacity = opacity;
    }
    if let Some(align) = spec.align {
        title.align = align.to_doc();
    }
    if let Some(case) = spec.case {
        title.case = case.to_doc();
    }
    if let Some(lh) = spec.line_height {
        title.line_height = lh;
    }
    if let Some(tracking) = spec.tracking {
        title.tracking = tracking;
    }
    if let Some(mw) = spec.max_width {
        title.max_width = mw;
    }
    if let Some(mh) = spec.max_height {
        title.max_height = mh;
    }
    if let Some(ref sc) = spec.stroke_color {
        title.stroke_color = parse_color(sc).ok_or_else(|| format!("invalid colour {sc:?}"))?;
    }
    if let Some(sw) = spec.stroke_width {
        title.stroke_width = sw;
    }
    if let Some(shadow) = spec.shadow {
        title.shadow = shadow;
    }
    if let Some(ref plate) = spec.plate {
        title.plate = Some(parse_color(plate).ok_or_else(|| format!("invalid colour {plate:?}"))?);
    }
    if let Some(px) = spec.plate_padding_x {
        title.plate_padding_x = px;
    }
    if let Some(py) = spec.plate_padding_y {
        title.plate_padding_y = py;
    }
    if let Some(pr) = spec.plate_radius {
        title.plate_radius = pr;
    }
    title.runs = spec
        .runs
        .iter()
        .map(|run| {
            let color = match &run.color {
                Some(c) => Some(parse_color(c).ok_or_else(|| format!("invalid colour {c:?}"))?),
                None => None,
            };
            let stroke_color = match &run.stroke_color {
                Some(c) => Some(parse_color(c).ok_or_else(|| format!("invalid colour {c:?}"))?),
                None => None,
            };
            Ok(concat_doc::model::TextRun {
                start: run.start,
                end: run.end,
                color,
                font_scale: run.font_scale,
                font_weight: run.font_weight,
                italic: run.italic,
                underline: run.underline,
                strikethrough: run.strikethrough,
                stroke_color,
            })
        })
        .collect::<Result<Vec<_>, String>>()?;
    Ok(title)
}
