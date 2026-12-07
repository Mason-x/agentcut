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
use concat_export::{ClipKind, ExportAudioFinish, audio_buses, audio_pieces, mix_finished_f32};
use concat_host::Session;
use concat_media::audio::AudioClip;

pub use lint::{timeline_lint, timeline_lint_with_monitor};
pub use types::{
    AudioReport, AudioReportOptions, ClippingEvent, ContactSheetFrame, ContactSheetOptions,
    ContactSheetResult, CutKind, CutRow, CutsFilmstripOptions, CutsFilmstripResult, FilmstripTile,
    InspectError, LintCode, LintIssue, LintItemRef, LintSeverity, NormalizedRect, SilenceSpan,
    TimelineLintOptions, TimelineLintReport,
};
pub use visual::{contact_sheet, cuts_filmstrip, dhash_distance, frame_dhash};

fn validate_audio_options(
    options: &AudioReportOptions,
    duration: f64,
) -> Result<(f64, f64), InspectError> {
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
    Ok((from, to))
}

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
///
/// Unless `options.raw` is set, applies the project's `EditSpec.audio`
/// ducking and loudness normalisation (over the full timeline before window
/// slicing) so the report reflects the finished mix.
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
    let (from, to) = validate_audio_options(options, duration)?;

    if !options.raw
        && let Some(finish_spec) = agentcut_spec::load_audio_finish(&document)
        && finish_spec.is_active()
        && let Some(sequence) = document.view.showing
    {
        let flattened =
            concat_export::flatten::clips(&document, sequence, Some(Path::new(session.path())));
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

        let has_in_window = audible
            .iter()
            .flat_map(|c| audio_pieces(c))
            .any(|c| c.start < to && c.start + c.duration > from);
        if audible.is_empty() || !has_in_window {
            return Ok(dsp::analyse_stereo_f32(&[], from, to, false, options));
        }

        let (speech_tracks, ducked_tracks) = finish_spec
            .ducking
            .as_ref()
            .filter(|d| d.enabled)
            .map(|duck| {
                agentcut_spec::resolve_ducking_track_indices(document.tables(), sequence, duck)
            })
            .unwrap_or_default();

        let finish_cfg = ExportAudioFinish {
            spec: finish_spec,
            speech_tracks,
            ducked_tracks,
            audio_bitrate_bps: 0,
        };
        let buses = audio_buses(&flattened);
        let (master, finish_report) =
            mix_finished_f32(&audible, &buses, duration, &finish_cfg, 0.0, &|| false)
                .map_err(|e| InspectError::Failed(format!("could not mix timeline audio: {e}")))?;

        let sr = f64::from(dsp::SAMPLE_RATE);
        let total_frames = master.len() / 2;
        let start_frame = ((from * sr).round() as usize).min(total_frames);
        let end_frame = ((to * sr).round() as usize).clamp(start_frame, total_frames);
        let window = &master[start_frame * 2..end_frame * 2];

        let mut report = dsp::analyse_stereo_f32(window, from, to, true, options);
        report.ducking_applied = finish_report.ducking_applied;
        report.normalize_applied = finish_report.normalize_applied;
        report.applied_gain_db = finish_report.normalize.map(|n| n.gain_applied_db);
        return Ok(report);
    }

    let (pcm, has_audio) = mix_timeline_f32(&document, Some(Path::new(session.path())), from, to)?;
    Ok(dsp::analyse_stereo_f32(&pcm, from, to, has_audio, options))
}

/// Decodes and measures an exported media or audio file directly, returning
/// broadcast loudness (LUFS), 4× oversampled true peak (dBTP), silence spans,
/// and clipping events over `[from, to)` (defaulting to the full file).
pub fn audio_report_file(
    file: &Path,
    options: &AudioReportOptions,
) -> Result<AudioReport, InspectError> {
    if !file.is_file() {
        return Err(InspectError::Invalid(format!(
            "audio report file does not exist: {}",
            file.display()
        )));
    }
    let info = concat_media::probe(file)
        .map_err(|e| InspectError::Failed(format!("could not probe {}: {e}", file.display())))?;
    let duration = info.duration.map(|d| d.as_f64()).unwrap_or(0.0);
    if duration <= 0.0 {
        return Err(InspectError::Refused(format!(
            "{} has zero duration",
            file.display()
        )));
    }
    let (from, to) = validate_audio_options(options, duration)?;
    if info.audio.is_none() {
        return Ok(dsp::analyse_stereo_f32(&[], from, to, false, options));
    }

    let clip = AudioClip {
        path: file.to_path_buf(),
        stream: None,
        start: 0.0,
        duration,
        source_start: 0.0,
        speed: 1.0,
        tempo: Vec::new(),
        preserve_pitch: true,
        volume: 1.0,
        volume_curve: concat_core::animate::Track::default(),
        fade_in: 0.0,
        fade_out: 0.0,
        filter_chain: String::new(),
    };
    let mut pcm = Vec::new();
    concat_media::audio::mix_f32(&[clip], &[], from, to, |chunk| {
        pcm.extend_from_slice(chunk);
        Ok(())
    })
    .map_err(|e| {
        InspectError::Failed(format!(
            "could not decode audio from {}: {e}",
            file.display()
        ))
    })?;

    Ok(dsp::analyse_stereo_f32(&pcm, from, to, true, options))
}
