// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Declarative edit specifications for agentcut.
//!
//! Instead of issuing dozens of imperative edit commands and tracking engine
//! internal ids, an agent describes the desired timeline as one [`EditSpec`]
//! document with its own symbolic names:
//!
//! - [`validate`] checks schema rules, overlaps, references, timing bounds, and
//!   effect/transition catalogue parameters, returning diagnostics that point
//!   directly at the offending field path.
//! - [`prepare`] + [`apply_to_draft`] resolve media, diff the spec against the
//!   active timeline, and apply the entire difference in one atomic
//!   `concat_doc::Draft` transaction (one undo step). Applying the same spec a
//!   second time makes zero changes.
//! - [`read_spec`] reads an open project's active timeline back as a canonical
//!   [`EditSpec`], preserving agent symbol mappings across saves and reopens.

#![forbid(unsafe_code)]

pub mod apply;
pub mod error;
pub mod otio;
pub mod read;
pub mod spec;
pub mod symbols;
pub mod validate;

pub use agentcut_finish::{AudioFinishSpec, DuckingSpec, ExportPreset, LoudnessSpec, TrackRole};
pub use apply::{ApplyOutcome, PreparedSpec, apply_to_draft, prepare};
pub use error::{
    SpecApplyResult, SpecDiagnostic, SpecDiffSummary, SpecError, SpecIdMap, SpecValidation,
};
pub use otio::{OtioExportResult, export_otio};
pub use read::read_spec;
pub use spec::{
    AudioSpec, BackgroundSpec, BlendSpec, ClipSpec, ColorSpaceSpec, CropSpec, CutInSpec, EditSpec,
    EffectLayerSpec, EffectSpec, ItemSpec, KeyPropertySpec, KeyframeSpec, MediaSpec, SPEC_VERSION,
    SoundLayerSpec, TakeSpec, TextAlignSpec, TextCaseSpec, TextRunSpec, TitleSpec, TrackSpec,
    TransformSpec, TransitionSpec, VideoSpec,
};
pub use symbols::{
    AUDIO_FINISH_RESIDUAL_KEY, SEED_RESIDUAL_KEY, SYMBOLS_RESIDUAL_KEY, SymbolMap,
    TRACK_ROLES_RESIDUAL_KEY, load_audio_finish, load_seed, load_track_roles,
    resolve_ducking_track_indices, store_audio_finish, store_seed, store_track_roles,
};
pub use validate::validate;
