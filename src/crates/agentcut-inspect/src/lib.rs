// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Eyes and ears for agentcut: visual inspection sheets, broadcast audio
//! analysis, and timeline fault linting.
//!
//! Four entry points operate directly on an open [`concat_host::Session`]:
//! - [`cuts_filmstrip`] — composite strip of frames before and after every
//!   visual cut on the active timeline.
//! - [`contact_sheet`] — grid overview of evenly sampled frames across the
//!   timeline.
//! - [`audio_report`] — ITU-R BS.1770-4 / EBU R128 loudness (LUFS), 4×
//!   oversampled true peak (dBTP), silence spans, and clipping events.
//! - [`timeline_lint`] — detects visual gaps, flash frames, text outside the
//!   title-safe area, overlapping titles, transitions longer than their clips,
//!   and audible pops/clicks at audio cuts.

pub mod dsp;
pub mod image;
pub mod lint;
pub mod types;
pub mod visual;

use std::collections::HashMap;
use std::path::Path;

use concat_doc::model::Model;
use concat_export::{ClipKind, audio_buses, audio_pieces};
use concat_host::Session;
use concat_media::audio::AudioClip;

pub use lint::timeline_lint;
pub use types::{
    AudioReport, AudioReportOptions, ClippingEvent, ContactSheetFrame, ContactSheetOptions,
    ContactSheetResult, CutKind, CutRow, CutsFilmstripOptions, CutsFilmstripResult, FilmstripTile,
    InspectError, LintCode, LintIssue, LintItemRef, LintSeverity, NormalizedRect, SilenceSpan,
    TimelineLintOptions, TimelineLintReport,
};
pub use visual::{contact_sheet, cuts_filmstrip};

/// Mixes the active timeline's audio over `[from, to)` into interleaved stereo
/// 32-bit float samples at 48 kHz using the exact export audio pipeline.
///
/// Returns `(samples, has_audio)`. When no audible clip overlaps `[from, to)`,
/// returns `(Vec::new(), false)` without invoking FFmpeg.
pub(crate) fn mix_timeline_f32(
    model: &Model,
    project_dir: Option<&Path>,
    from: f64,
    to: f64,
) -> Result<(Vec<f32>, bool), InspectError> {
    let Some(sequence) = model.view.showing else {
        return Ok((Vec::new(), false));
    };
    if to <= from {
        return Ok((Vec::new(), false));
    }

    let flattened = concat_export::flatten::clips(model, sequence, project_dir);
    let mut probed: HashMap<&str, bool> = HashMap::new();
    let audible: Vec<_> = flattened
        .iter()
        .filter(|clip| matches!(clip.kind, ClipKind::Audio | ClipKind::Video) && !clip.muted)
        .filter(|clip| {
            clip.has_audio.unwrap_or_else(|| {
                *probed.entry(clip.path.as_str()).or_insert_with(|| {
                    concat_media::probe(&clip.path).is_ok_and(|info| info.audio.is_some())
                })
            })
        })
        .collect();

    let pieces: Vec<AudioClip> = audible.iter().flat_map(|c| audio_pieces(c)).collect();
    let has_in_window = pieces
        .iter()
        .any(|c| c.start < to && c.start + c.duration > from);
    if !has_in_window {
        return Ok((Vec::new(), false));
    }

    let buses = audio_buses(&flattened);
    let mut pcm = Vec::new();
    concat_media::audio::mix_f32(&pieces, &buses, from, to, |chunk| {
        pcm.extend_from_slice(chunk);
        Ok(())
    })
    .map_err(|e| InspectError::Failed(format!("could not mix timeline audio: {e}")))?;

    Ok((pcm, true))
}

/// Mixes the open project's active timeline audio and returns broadcast
/// loudness (LUFS), 4× oversampled true peak (dBTP), silence spans, and
/// clipping events.
pub fn audio_report(
    session: &Session,
    options: &AudioReportOptions,
) -> Result<AudioReport, InspectError> {
    let document = session.document();
    let duration = document.showing_end().display_seconds();
    if duration <= 0.0 {
        return Err(InspectError::Refused(
            "There is nothing on the timeline to inspect".to_owned(),
        ));
    }
    let from = options.from.unwrap_or(0.0);
    let to = options.to.unwrap_or(duration);
    if !from.is_finite() || from < 0.0 {
        return Err(InspectError::Invalid(format!(
            "`from` must be a non-negative finite number, got {from}"
        )));
    }
    if !to.is_finite() || to <= from {
        return Err(InspectError::Invalid(format!(
            "`to` ({to}) must be greater than `from` ({from})"
        )));
    }
    if let Some(db) = options.silence_threshold_db
        && (!db.is_finite() || db > 0.0)
    {
        return Err(InspectError::Invalid(format!(
            "`silenceThresholdDb` must be <= 0.0, got {db}"
        )));
    }
    if let Some(min_s) = options.min_silence_duration
        && (!min_s.is_finite() || min_s <= 0.0)
    {
        return Err(InspectError::Invalid(format!(
            "`minSilenceDuration` must be > 0.0, got {min_s}"
        )));
    }
    if let Some(clip_db) = options.clip_threshold_dbfs
        && !(-60.0..=6.0).contains(&clip_db)
    {
        return Err(InspectError::Invalid(format!(
            "`clipThresholdDbfs` must be in [-60.0, 6.0], got {clip_db}"
        )));
    }

    let (pcm, has_audio) = mix_timeline_f32(&document, Some(Path::new(session.path())), from, to)?;
    Ok(dsp::analyse_stereo_f32(&pcm, from, to, has_audio, options))
}
