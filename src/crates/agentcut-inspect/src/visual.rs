// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Visual inspection renders: [`cuts_filmstrip`] and [`contact_sheet`].

use std::collections::BTreeMap;
use std::path::Path;
use std::sync::Arc;

use agentcut_spec::SymbolMap;
use concat_doc::TickDur;
use concat_doc::model::{Content, ItemId, LaneId, Model, Take};
use concat_export::{ColorSpace, ExportClip};
use concat_host::preview::{FrameSpec, Monitor};
use concat_host::{Session, Titles};

use crate::image::{Canvas, format_timecode};
use crate::types::{
    ContactSheetFrame, ContactSheetOptions, ContactSheetResult, CutKind, CutRow,
    CutsFilmstripOptions, CutsFilmstripResult, FilmstripTile, InspectError,
};

/// Maximum canvas side accepted by inspection sheet builders.
const MAX_SHEET_SIDE: u32 = concat_core::frame::MAX_SIDE;

/// Colours used on rendered inspection sheets.
const BG_CANVAS: [u8; 4] = [20, 22, 26, 255];
const BG_HEADER: [u8; 4] = [32, 36, 44, 255];
const BG_PILL: [u8; 4] = [14, 16, 20, 205];
const FG_TEXT: [u8; 4] = [240, 244, 248, 255];
const FG_MUTED: [u8; 4] = [180, 190, 204, 255];
const CUT_MARKER: [u8; 4] = [245, 158, 11, 255]; // amber vertical cut line
const TRANSITION_MARKER: [u8; 4] = [56, 189, 248, 255]; // cyan for transition cuts

/// Builds the full flattened + live-titled clip list for `session` and caches
/// any in-memory title stills into `monitor`.
pub(crate) fn prepare_visual_clips(
    session: &Session,
    titles: &Titles,
    monitor: &Monitor,
) -> Arc<Vec<ExportClip>> {
    let frame = session.frame();
    let width = frame.width.get();
    let height = frame.height.get();
    let mut clips = session.flattened_clips();
    for title in titles.clips_live(&session.document(), width, height) {
        if let Some(held) = title.held {
            monitor.hold_sparse(Path::new(&title.clip.path), held);
        }
        clips.push(title.clip);
    }
    Arc::new(clips)
}

/// Renders one composited RGBA frame of `clips` at `time` (`tile_w × tile_h`).
pub(crate) fn render_tile(
    monitor: &Monitor,
    clips: &Arc<Vec<ExportClip>>,
    settings: &concat_doc::model::Frame,
    time: f64,
    tile_w: u32,
    tile_h: u32,
    seed: u64,
) -> Result<Vec<u8>, InspectError> {
    monitor
        .frame_seeded(
            Arc::clone(clips),
            settings,
            FrameSpec {
                time,
                width: tile_w,
                height: tile_h,
                moving: false,
                proxy: false,
                color_space: ColorSpace::of(&settings.color),
                canvas: [
                    settings.canvas.r,
                    settings.canvas.g,
                    settings.canvas.b,
                    settings.canvas.a,
                ],
                nearest: false,
            },
            seed,
        )
        .map_err(InspectError::Failed)
}

/// Computes a 64-bit horizontal gradient difference hash (dHash) as 16
/// lowercase hex characters from an RGBA8 frame (`width × height`).
pub fn frame_dhash(rgba: &[u8], width: u32, height: u32) -> String {
    if width == 0 || height == 0 || rgba.len() < (width as usize) * (height as usize) * 4 {
        return "0000000000000000".to_owned();
    }
    const GW: usize = 9;
    const GH: usize = 8;
    let mut grid = [0.0_f64; GW * GH];
    let w = width as usize;
    let h = height as usize;
    for gy in 0..GH {
        let y0 = (gy * h) / GH;
        let y1 = (((gy + 1) * h) / GH).max(y0 + 1).min(h);
        for gx in 0..GW {
            let x0 = (gx * w) / GW;
            let x1 = (((gx + 1) * w) / GW).max(x0 + 1).min(w);
            let mut sum = 0.0_f64;
            let mut count = 0usize;
            for y in y0..y1 {
                let row = y * w * 4;
                for x in x0..x1 {
                    let i = row + x * 4;
                    sum += 0.299 * f64::from(rgba[i])
                        + 0.587 * f64::from(rgba[i + 1])
                        + 0.114 * f64::from(rgba[i + 2]);
                    count += 1;
                }
            }
            grid[gy * GW + gx] = sum / (count.max(1) as f64);
        }
    }
    let mut bits: u64 = 0;
    for gy in 0..GH {
        for gx in 0..8 {
            if grid[gy * GW + gx] < grid[gy * GW + gx + 1] {
                bits |= 1u64 << (gy * 8 + gx);
            }
        }
    }
    format!("{bits:016x}")
}

/// Computes Hamming distance (`0..=64`) between two 16-hex-char dHashes.
pub fn dhash_distance(a: &str, b: &str) -> Option<u32> {
    let va = u64::from_str_radix(a.trim(), 16).ok()?;
    let vb = u64::from_str_radix(b.trim(), 16).ok()?;
    Some((va ^ vb).count_ones())
}

/// One detected visual cut before frame rendering.
#[derive(Clone, Debug)]
struct DetectedCut {
    frame: i64,
    time: f64,
    kind: CutKind,
    track_id: Option<String>,
    track_symbol: Option<String>,
    outgoing_id: Option<String>,
    outgoing_symbol: Option<String>,
    incoming_id: Option<String>,
    incoming_symbol: Option<String>,
    transition_effect: Option<String>,
}

fn cut_priority(kind: CutKind) -> u8 {
    match kind {
        CutKind::Transition => 3,
        CutKind::HardCut => 2,
        CutKind::ClipStart => 1,
        CutKind::ClipEnd => 0,
    }
}

/// Finds distinct visual cut points inside `[from, to]` on the active sequence.
fn detect_visual_cuts(
    model: &Model,
    fps: f64,
    duration: f64,
    from: f64,
    to: f64,
    include_titles: bool,
) -> Vec<DetectedCut> {
    let Some(sequence) = model.view.showing else {
        return Vec::new();
    };
    let symbols = SymbolMap::load(model);
    let rev_tracks = symbols.reverse_tracks();
    let rev_items = symbols.reverse_items();

    let lanes: Vec<LaneId> = model.lanes.index().of(sequence).map(|(id, _)| id).collect();
    let half_frame = 0.5 / fps.max(1.0);

    // Collect enabled transition items `(lane_idx, start, end, package)`.
    let mut transitions: Vec<(usize, f64, f64, String)> = Vec::new();
    for (lane_idx, &lane_id) in lanes.iter().enumerate() {
        let Some(lane) = model.lanes.get(lane_id) else {
            continue;
        };
        if !lane.visible {
            continue;
        }
        for (item_id, _, _) in model.items.index().on_lane(lane_id) {
            if let Some(item) = model.items.get(item_id)
                && let Content::Transition(effect) = &item.content
                && effect.enabled
            {
                let s = item.start.display_seconds();
                let e = s + TickDur::from(item.len).display_seconds();
                transitions.push((lane_idx, s, e, effect.package.clone()));
            }
        }
    }

    let find_transition = |lane_idx: usize, cut_time: f64| -> Option<String> {
        transitions
            .iter()
            .find(|&&(tr_lane, s, e, _)| {
                tr_lane > lane_idx && cut_time >= s - half_frame && cut_time <= e + half_frame
            })
            .map(|(_, _, _, pkg)| pkg.clone())
    };

    struct VisualItem {
        id: ItemId,
        start: f64,
        end: f64,
        cut_in_effect: Option<String>,
    }

    let mut by_frame: BTreeMap<i64, DetectedCut> = BTreeMap::new();
    let mut record = |cand: DetectedCut| {
        if cand.time < from - half_frame || cand.time > to + half_frame {
            return;
        }
        if cand.time <= half_frame || cand.time >= duration - half_frame {
            return;
        }
        match by_frame.get_mut(&cand.frame) {
            Some(existing) => {
                if cut_priority(cand.kind) > cut_priority(existing.kind) {
                    *existing = cand;
                }
            }
            None => {
                by_frame.insert(cand.frame, cand);
            }
        }
    };

    for (lane_idx, &lane_id) in lanes.iter().enumerate() {
        let Some(lane) = model.lanes.get(lane_id) else {
            continue;
        };
        if !lane.visible {
            continue;
        }
        let track_id_str = lane_id.to_string();
        let track_sym = rev_tracks.get(&track_id_str).cloned();

        let mut items: Vec<VisualItem> = Vec::new();
        for (item_id, _, _) in model.items.index().on_lane(lane_id) {
            let Some(item) = model.items.get(item_id) else {
                continue;
            };
            let is_visual = match &item.content {
                Content::Media(cut) => {
                    cut.take == Take::Whole
                        && model
                            .media
                            .get(cut.media)
                            .is_some_and(|m| m.kind.has_picture() == Some(true))
                }
                Content::Title(_) | Content::Shape(_) => include_titles,
                _ => false,
            };
            if !is_visual {
                continue;
            }
            let start = item.start.display_seconds();
            let end = start + TickDur::from(item.len).display_seconds();
            items.push(VisualItem {
                id: item_id,
                start,
                end,
                cut_in_effect: item.cut_in.as_ref().map(|c| c.effect.package.clone()),
            });
        }
        items.sort_by(|a, b| a.start.total_cmp(&b.start));
        if items.is_empty() {
            continue;
        }

        // First clip start if strictly inside timeline.
        let first = &items[0];
        if first.start > half_frame {
            let in_id = first.id.to_string();
            let in_sym = rev_items.get(&in_id).cloned();
            let tr = find_transition(lane_idx, first.start).or_else(|| first.cut_in_effect.clone());
            record(DetectedCut {
                frame: (first.start * fps).round() as i64,
                time: first.start,
                kind: if tr.is_some() {
                    CutKind::Transition
                } else {
                    CutKind::ClipStart
                },
                track_id: Some(track_id_str.clone()),
                track_symbol: track_sym.clone(),
                outgoing_id: None,
                outgoing_symbol: None,
                incoming_id: Some(in_id),
                incoming_symbol: in_sym,
                transition_effect: tr,
            });
        }

        // Pairs on the same lane.
        for pair in items.windows(2) {
            let a = &pair[0];
            let b = &pair[1];
            let a_id = a.id.to_string();
            let b_id = b.id.to_string();
            let a_sym = rev_items.get(&a_id).cloned();
            let b_sym = rev_items.get(&b_id).cloned();

            if (b.start - a.end).abs() <= half_frame {
                let cut_t = b.start;
                let tr = find_transition(lane_idx, cut_t).or_else(|| b.cut_in_effect.clone());
                record(DetectedCut {
                    frame: (cut_t * fps).round() as i64,
                    time: cut_t,
                    kind: if tr.is_some() {
                        CutKind::Transition
                    } else {
                        CutKind::HardCut
                    },
                    track_id: Some(track_id_str.clone()),
                    track_symbol: track_sym.clone(),
                    outgoing_id: Some(a_id),
                    outgoing_symbol: a_sym,
                    incoming_id: Some(b_id),
                    incoming_symbol: b_sym,
                    transition_effect: tr,
                });
            } else {
                // Separate clip end and next clip start (a gap sits between them).
                record(DetectedCut {
                    frame: (a.end * fps).round() as i64,
                    time: a.end,
                    kind: CutKind::ClipEnd,
                    track_id: Some(track_id_str.clone()),
                    track_symbol: track_sym.clone(),
                    outgoing_id: Some(a_id),
                    outgoing_symbol: a_sym,
                    incoming_id: None,
                    incoming_symbol: None,
                    transition_effect: None,
                });
                let tr = find_transition(lane_idx, b.start).or_else(|| b.cut_in_effect.clone());
                record(DetectedCut {
                    frame: (b.start * fps).round() as i64,
                    time: b.start,
                    kind: if tr.is_some() {
                        CutKind::Transition
                    } else {
                        CutKind::ClipStart
                    },
                    track_id: Some(track_id_str.clone()),
                    track_symbol: track_sym.clone(),
                    outgoing_id: None,
                    outgoing_symbol: None,
                    incoming_id: Some(b_id),
                    incoming_symbol: b_sym,
                    transition_effect: tr,
                });
            }
        }

        // Last clip end if strictly before timeline end.
        let last = &items[items.len() - 1];
        if last.end < duration - half_frame {
            let out_id = last.id.to_string();
            let out_sym = rev_items.get(&out_id).cloned();
            record(DetectedCut {
                frame: (last.end * fps).round() as i64,
                time: last.end,
                kind: CutKind::ClipEnd,
                track_id: Some(track_id_str.clone()),
                track_symbol: track_sym.clone(),
                outgoing_id: Some(out_id),
                outgoing_symbol: out_sym,
                incoming_id: None,
                incoming_symbol: None,
                transition_effect: None,
            });
        }
    }

    by_frame.into_values().collect()
}

/// Renders a composite filmstrip showing frames before and after every visual
/// cut on the active timeline.
pub fn cuts_filmstrip(
    session: &Session,
    titles: &Titles,
    monitor: &Monitor,
    output: Option<&Path>,
    options: &CutsFilmstripOptions,
) -> Result<CutsFilmstripResult, InspectError> {
    let before = options.before.unwrap_or(2);
    let after = options.after.unwrap_or(2);
    let step_frames = options.step_frames.unwrap_or(1);
    let tile_height = options.tile_height.unwrap_or(180);
    let max_cuts = options.max_cuts.unwrap_or(24);
    let include_titles = options.include_titles.unwrap_or(false);
    let draw_labels = options.labels.unwrap_or(true);

    if !(1..=6).contains(&before) {
        return Err(InspectError::Invalid(format!(
            "`before` must be between 1 and 6, got {before}"
        )));
    }
    if !(1..=6).contains(&after) {
        return Err(InspectError::Invalid(format!(
            "`after` must be between 1 and 6, got {after}"
        )));
    }
    if !(1..=15).contains(&step_frames) {
        return Err(InspectError::Invalid(format!(
            "`stepFrames` must be between 1 and 15, got {step_frames}"
        )));
    }
    if !(48..=540).contains(&tile_height) {
        return Err(InspectError::Invalid(format!(
            "`tileHeight` must be between 48 and 540 pixels, got {tile_height}"
        )));
    }
    if !(1..=64).contains(&max_cuts) {
        return Err(InspectError::Invalid(format!(
            "`maxCuts` must be between 1 and 64, got {max_cuts}"
        )));
    }

    let document = session.document();
    let settings = session.frame();
    let duration = document.showing_end().display_seconds();
    let fps = f64::from(settings.rate.num()) / f64::from(settings.rate.den().max(1));
    let total_frames = (duration * fps).round().max(0.0) as i64;

    let from = options.from.unwrap_or(0.0);
    let to = options.to.unwrap_or(duration);
    if !from.is_finite() || from < 0.0 {
        return Err(InspectError::Invalid(format!(
            "`from` must be a non-negative finite number, got {from}"
        )));
    }
    if !to.is_finite() || to < from {
        return Err(InspectError::Invalid(format!(
            "`to` ({to}) must be >= `from` ({from})"
        )));
    }

    let aspect = f64::from(settings.width.get()) / f64::from(settings.height.get().max(1));
    let tile_width = ((f64::from(tile_height) * aspect).round() as u32).max(16);

    if duration <= 0.0 || total_frames <= 0 {
        return Ok(CutsFilmstripResult {
            width: 0,
            height: 0,
            tile_width,
            tile_height,
            path: None,
            png: None,
            duration: 0.0,
            total_cuts: 0,
            truncated: false,
            cuts: Vec::new(),
        });
    }

    let all_cuts = detect_visual_cuts(&document, fps, duration, from, to, include_titles);
    let total_cuts = all_cuts.len();
    if total_cuts == 0 {
        return Ok(CutsFilmstripResult {
            width: 0,
            height: 0,
            tile_width,
            tile_height,
            path: None,
            png: None,
            duration,
            total_cuts: 0,
            truncated: false,
            cuts: Vec::new(),
        });
    }

    let truncated = total_cuts > max_cuts as usize;
    let selected = &all_cuts[..total_cuts.min(max_cuts as usize)];

    let cols = before + after;
    let pad = 6u32;
    let gap = 3u32;
    let divider_w = 4u32; // bright vertical marker between -1f and +0f
    let header_h = if draw_labels { 20u32 } else { 0u32 };
    let row_gap = 6u32;

    let sheet_w = pad * 2 + cols * tile_width + (cols - 1) * gap + divider_w;
    let row_h = header_h + tile_height;
    let sheet_h = pad * 2
        + (selected.len() as u32) * row_h
        + (selected.len().saturating_sub(1) as u32) * row_gap;

    if sheet_w > MAX_SHEET_SIDE || sheet_h > MAX_SHEET_SIDE {
        return Err(InspectError::Invalid(format!(
            "cuts filmstrip size {sheet_w}x{sheet_h} exceeds {MAX_SHEET_SIDE}px per side; reduce `tileHeight` or `maxCuts`"
        )));
    }

    let clips = prepare_visual_clips(session, titles, monitor);
    let seed = agentcut_spec::load_seed(&document).unwrap_or(0);
    let mut canvas = Canvas::filled(sheet_w, sheet_h, BG_CANVAS);
    let mut cut_rows = Vec::with_capacity(selected.len());

    // Frame offsets from left to right: e.g. before=2, after=2, step=1 -> [-2, -1, 0, +1].
    let mut offsets: Vec<i64> = Vec::with_capacity(cols as usize);
    for k in (1..=before).rev() {
        offsets.push(-(i64::from(k) * i64::from(step_frames)));
    }
    for k in 0..after {
        offsets.push(i64::from(k) * i64::from(step_frames));
    }

    let last_frame = (total_frames - 1).max(0);

    for (row_idx, cut) in selected.iter().enumerate() {
        let row_y = pad + (row_idx as u32) * (row_h + row_gap);
        if draw_labels {
            canvas.fill_rect(pad, row_y, sheet_w - pad * 2, header_h, BG_HEADER);
            let kind_str = match cut.kind {
                CutKind::HardCut => "HARD CUT",
                CutKind::Transition => "TRANSITION",
                CutKind::ClipStart => "CLIP IN",
                CutKind::ClipEnd => "CLIP OUT",
            };
            let out_label = cut
                .outgoing_symbol
                .as_deref()
                .or(cut.outgoing_id.as_deref())
                .unwrap_or("-");
            let in_label = cut
                .incoming_symbol
                .as_deref()
                .or(cut.incoming_id.as_deref())
                .unwrap_or("-");
            let tr_suffix = cut
                .transition_effect
                .as_deref()
                .map(|e| format!(" [{e}]"))
                .unwrap_or_default();
            let header = format!(
                "CUT #{}  {}  F{}  {}  ({} -> {}){}",
                row_idx + 1,
                format_timecode(cut.time),
                cut.frame,
                kind_str,
                out_label,
                in_label,
                tr_suffix
            );
            canvas.draw_text(pad + 6, row_y + 6, &header, FG_TEXT, 1);
        }

        let tiles_y = row_y + header_h;
        let mut row_tiles = Vec::with_capacity(cols as usize);

        for (col_idx, &offset) in offsets.iter().enumerate() {
            let col = col_idx as u32;
            let extra = if col >= before { divider_w } else { 0 };
            let tile_x = pad + col * (tile_width + gap) + extra;

            let sample_frame = (cut.frame + offset).clamp(0, last_frame);
            let sample_time = (sample_frame as f64) / fps;
            let pixels = render_tile(
                monitor,
                &clips,
                &settings,
                sample_time,
                tile_width,
                tile_height,
                seed,
            )?;
            canvas.blit(tile_x, tiles_y, tile_width, tile_height, &pixels);

            if draw_labels {
                let sign = if offset >= 0 { "+" } else { "" };
                let label = format!("{sign}{offset}F {}", format_timecode(sample_time));
                let pill_y = tiles_y + tile_height.saturating_sub(13);
                let fg = if offset == 0 { CUT_MARKER } else { FG_TEXT };
                canvas.draw_pill(tile_x + 3, pill_y, &label, BG_PILL, fg, 1);
            }

            row_tiles.push(FilmstripTile {
                column: col,
                frame_offset: offset,
                frame: sample_frame,
                time: sample_time,
            });
        }

        // Draw vertical cut line between the last before-tile and first after-tile.
        let marker_x = pad + before * tile_width + before.saturating_sub(1) * gap + gap / 2;
        let marker_color = if cut.kind == CutKind::Transition {
            TRANSITION_MARKER
        } else {
            CUT_MARKER
        };
        canvas.fill_rect(marker_x, tiles_y, divider_w, tile_height, marker_color);

        cut_rows.push(CutRow {
            index: row_idx,
            time: cut.time,
            frame: cut.frame,
            kind: cut.kind,
            track_id: cut.track_id.clone(),
            track_symbol: cut.track_symbol.clone(),
            outgoing_id: cut.outgoing_id.clone(),
            outgoing_symbol: cut.outgoing_symbol.clone(),
            incoming_id: cut.incoming_id.clone(),
            incoming_symbol: cut.incoming_symbol.clone(),
            transition_effect: cut.transition_effect.clone(),
            tiles: row_tiles,
        });
    }

    let (path, png) = match output {
        Some(dest) => {
            canvas.write_png(dest)?;
            (Some(dest.to_string_lossy().into_owned()), None)
        }
        None => (None, Some(canvas.encode_png_base64()?)),
    };

    Ok(CutsFilmstripResult {
        width: sheet_w,
        height: sheet_h,
        tile_width,
        tile_height,
        path,
        png,
        duration,
        total_cuts,
        truncated,
        cuts: cut_rows,
    })
}

/// Renders an evenly spaced contact sheet grid across the active timeline (or
/// optional `[from, to]` sub-window).
pub fn contact_sheet(
    session: &Session,
    titles: &Titles,
    monitor: &Monitor,
    output: Option<&Path>,
    options: &ContactSheetOptions,
) -> Result<ContactSheetResult, InspectError> {
    let count = options.count.unwrap_or(12);
    let columns = options.columns.unwrap_or(4);
    let draw_labels = options.labels.unwrap_or(true);

    if !(1..=64).contains(&count) {
        return Err(InspectError::Invalid(format!(
            "`count` must be between 1 and 64, got {count}"
        )));
    }
    if !(1..=12).contains(&columns) {
        return Err(InspectError::Invalid(format!(
            "`columns` must be between 1 and 12, got {columns}"
        )));
    }

    let document = session.document();
    let settings = session.frame();
    let duration = document.showing_end().display_seconds();
    if duration <= 0.0 {
        return Err(InspectError::Refused(
            "There is nothing on the timeline to inspect".to_owned(),
        ));
    }

    let fps = f64::from(settings.rate.num()) / f64::from(settings.rate.den().max(1));
    let total_frames = (duration * fps).round().max(1.0) as i64;
    let last_frame = (total_frames - 1).max(0);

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

    let start_frame = ((from * fps).round() as i64).clamp(0, last_frame);
    let end_frame = (((to * fps).round() as i64) - 1).clamp(start_frame, last_frame);
    let span_frames = (end_frame - start_frame + 1).max(1) as u32;
    let actual_count = count.min(span_frames);

    let tile_width = match options.tile_width {
        Some(w) if (64..=640).contains(&w) => w,
        Some(w) => {
            return Err(InspectError::Invalid(format!(
                "`tileWidth` must be between 64 and 640 pixels, got {w}"
            )));
        }
        None => (1280 / columns).clamp(120, 480),
    };
    let aspect = f64::from(settings.height.get()) / f64::from(settings.width.get().max(1));
    let tile_height = ((f64::from(tile_width) * aspect).round() as u32).max(16);

    let cols = columns.min(actual_count);
    let rows = actual_count.div_ceil(cols);

    let pad = 6u32;
    let gap = 4u32;
    let header_h = if draw_labels { 22u32 } else { 0u32 };

    let sheet_w = pad * 2 + cols * tile_width + cols.saturating_sub(1) * gap;
    let sheet_h = pad * 2 + header_h + rows * tile_height + rows.saturating_sub(1) * gap;

    if sheet_w > MAX_SHEET_SIDE || sheet_h > MAX_SHEET_SIDE {
        return Err(InspectError::Invalid(format!(
            "contact sheet size {sheet_w}x{sheet_h} exceeds {MAX_SHEET_SIDE}px per side; reduce `tileWidth` or `count`"
        )));
    }

    let clips = prepare_visual_clips(session, titles, monitor);
    let seed = agentcut_spec::load_seed(&document).unwrap_or(0);
    let mut canvas = Canvas::filled(sheet_w, sheet_h, BG_CANVAS);

    if draw_labels {
        canvas.fill_rect(pad, pad, sheet_w - pad * 2, header_h - 2, BG_HEADER);
        let header = format!(
            "CONTACT SHEET  {}  {}X{}  {:.2}FPS  {} FRAMES",
            format_timecode(duration),
            settings.width.get(),
            settings.height.get(),
            fps,
            actual_count
        );
        canvas.draw_text(pad + 6, pad + 6, &header, FG_MUTED, 1);
    }

    let mut frames = Vec::with_capacity(actual_count as usize);
    for idx in 0..actual_count {
        let row = idx / cols;
        let col = idx % cols;
        let frame_idx = if actual_count == 1 {
            start_frame
        } else {
            let frac = f64::from(idx) / f64::from(actual_count - 1);
            start_frame + ((end_frame - start_frame) as f64 * frac).round() as i64
        };
        let time = (frame_idx as f64) / fps;
        let pixels = render_tile(
            monitor,
            &clips,
            &settings,
            time,
            tile_width,
            tile_height,
            seed,
        )?;
        let dhash = frame_dhash(&pixels, tile_width, tile_height);
        let tile_x = pad + col * (tile_width + gap);
        let tile_y = pad + header_h + row * (tile_height + gap);
        canvas.blit(tile_x, tile_y, tile_width, tile_height, &pixels);

        if draw_labels {
            let label = format!("{} F{frame_idx}", format_timecode(time));
            let pill_y = tile_y + tile_height.saturating_sub(13);
            canvas.draw_pill(tile_x + 3, pill_y, &label, BG_PILL, FG_TEXT, 1);
        }

        frames.push(ContactSheetFrame {
            index: idx as usize,
            row,
            column: col,
            time,
            frame: frame_idx,
            dhash: Some(dhash),
        });
    }

    let (path, png) = match output {
        Some(dest) => {
            canvas.write_png(dest)?;
            (Some(dest.to_string_lossy().into_owned()), None)
        }
        None => (None, Some(canvas.encode_png_base64()?)),
    };

    Ok(ContactSheetResult {
        width: sheet_w,
        height: sheet_h,
        duration,
        columns: cols,
        rows,
        tile_width,
        tile_height,
        path,
        png,
        frames,
    })
}
