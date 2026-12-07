// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Diagnostics, results, and errors for declarative edit specifications.

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};

/// One validation diagnostic pointing directly at the offending field path.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SpecDiagnostic {
    /// JSON-style field path where the problem occurred, e.g.
    /// `tracks[0].items[2].duration` or `media.intro.file`.
    pub path: String,
    /// Stable machine-readable code describing the fault.
    pub code: String,
    /// Human-readable explanation of what is wrong and how to fix it.
    pub message: String,
}

impl SpecDiagnostic {
    /// Constructs a new diagnostic.
    pub fn new(
        path: impl Into<String>,
        code: impl Into<String>,
        message: impl Into<String>,
    ) -> Self {
        Self {
            path: path.into(),
            code: code.into(),
            message: message.into(),
        }
    }
}

/// The outcome of validating a declarative edit specification.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SpecValidation {
    /// Whether the specification passed all blocking checks (`errors.is_empty()`).
    pub valid: bool,
    /// Blocking errors that prevent applying the specification.
    #[serde(default)]
    pub errors: Vec<SpecDiagnostic>,
    /// Non-blocking advisories (for example, unreferenced media in the bin).
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub warnings: Vec<SpecDiagnostic>,
}

impl SpecValidation {
    /// Builds a validation result from collected errors and warnings.
    pub fn from_diagnostics(errors: Vec<SpecDiagnostic>, warnings: Vec<SpecDiagnostic>) -> Self {
        Self {
            valid: errors.is_empty(),
            errors,
            warnings,
        }
    }
}

/// Counts of entities changed by applying an edit specification.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SpecDiffSummary {
    /// Whether sequence video settings, name, background, or linkage changed.
    pub video_updated: bool,
    /// Number of media entries added to the bin.
    pub media_added: usize,
    /// Number of existing media entries updated (for example, renamed).
    pub media_updated: usize,
    /// Number of unreferenced media entries removed from the bin.
    pub media_removed: usize,
    /// Number of tracks (lanes) added.
    pub tracks_added: usize,
    /// Number of existing tracks updated (visibility, mute, or stack order).
    pub tracks_updated: usize,
    /// Number of tracks removed.
    pub tracks_removed: usize,
    /// Number of timeline items added.
    pub items_added: usize,
    /// Number of existing timeline items updated.
    pub items_updated: usize,
    /// Number of timeline items removed.
    pub items_removed: usize,
}

impl SpecDiffSummary {
    /// Whether any part of the project changed.
    pub fn is_empty(&self) -> bool {
        !self.video_updated
            && self.media_added == 0
            && self.media_updated == 0
            && self.media_removed == 0
            && self.tracks_added == 0
            && self.tracks_updated == 0
            && self.tracks_removed == 0
            && self.items_added == 0
            && self.items_updated == 0
            && self.items_removed == 0
    }
}

/// Mapping from agent-chosen symbolic names to internal Concat document ids.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SpecIdMap {
    /// The active sequence's internal id (e.g. `tl1`).
    pub sequence: String,
    /// Media symbol -> internal media id (e.g. `m1`).
    #[serde(default)]
    pub media: BTreeMap<String, String>,
    /// Track symbol -> internal lane id (e.g. `t1`).
    #[serde(default)]
    pub tracks: BTreeMap<String, String>,
    /// Item symbol -> internal item id (e.g. `c1`).
    #[serde(default)]
    pub items: BTreeMap<String, String>,
    /// Effect symbol (`<item>/<effect>`) -> internal effect id (e.g. `fx1`).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub effects: BTreeMap<String, String>,
}

/// The outcome of applying a declarative edit specification to a project.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SpecApplyResult {
    /// Whether the project document changed. False when re-applying an identical spec.
    pub changed: bool,
    /// Document revision after the operation.
    pub revision: u64,
    /// Whether the session can undo.
    pub can_undo: bool,
    /// Whether the session can redo.
    pub can_redo: bool,
    /// Counts of added, updated, and removed entities.
    pub summary: SpecDiffSummary,
    /// Agent symbol -> internal engine id mapping after the apply.
    pub ids: SpecIdMap,
    /// Non-blocking validation warnings, if any.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub warnings: Vec<SpecDiagnostic>,
}

/// Errors returned when validating, applying, or reading a spec.
#[derive(thiserror::Error, Debug)]
pub enum SpecError {
    /// The specification failed validation before mutating the document.
    #[error("spec validation failed with {} error(s): {}", .0.len(), format_diagnostics(.0))]
    Validation(Vec<SpecDiagnostic>),
    /// The project has no active timeline sequence.
    #[error("the project has no active timeline")]
    NoActiveSequence,
    /// The document contains an item kind or construct that `spec.read` cannot represent losslessly.
    #[error("unsupported project content at {path}: {message}")]
    Unsupported {
        /// Where the unsupported construct lives.
        path: String,
        /// Why it cannot be represented in the current spec version.
        message: String,
    },
    /// The underlying document model rejected the transaction.
    #[error("document rejected spec transaction: {0}")]
    Commit(String),
}

fn format_diagnostics(diagnostics: &[SpecDiagnostic]) -> String {
    diagnostics
        .iter()
        .take(5)
        .map(|d| format!("{} [{}]: {}", d.path, d.code, d.message))
        .collect::<Vec<_>>()
        .join("; ")
}
