// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Timeline fault linting ([`timeline_lint`]).
//!
//! Detects six fault classes:
//! 1. `gap` — uncovered black holes before or between visual clips.
//! 2. `flash_frame` — ultra-short visual clips/titles (default `<= 3` frames).
//! 3. `text_outside_safe_area` — painted title blocks encroaching outside the
//!    title-safe area or off the visible frame.
//! 4. `overlapping_titles` — two visible titles overlapping in both time and
//!    screen space.
//! 5. `transition_longer_than_clip` — transitions (either standalone transition
//!    items or legacy `cut_in`) whose duration exceeds or overhangs their
//!    adjacent/covered clip(s).
//! 6. `audio_pop_at_cut` — abrupt waveform step discontinuities (clicks/pops)
//!    at audio clip cut boundaries.

use std::collections::BTreeMap;
use std::path::Path;

use agentcut_spec::SymbolMap;
use concat_core::animate::{Ease as AnimEase, Key as AnimKey, Track as AnimTrack};
use concat_doc::TickDur;
use concat_doc::model::{Animated, Content, Ease, Item, ItemId, LaneId, MediaKind, Take};
use concat_host::preview::Monitor;
use concat_host::{Session, Titles};
use serde_json::{Map, json};

use crate::dsp::{DEFAULT_POP_MIN_RATIO, DEFAULT_POP_MIN_STEP, detect_pop_at_cut};
use crate::mix_timeline_f32;
use crate::types::{
    InspectError, LintCode, LintIssue, LintItemRef, LintSeverity, NormalizedRect,
    TimelineLintOptions, TimelineLintReport,
};
use crate::visual::{prepare_visual_clips, render_tile};

const DEFAULT_FLASH_FRAME_MAX_FRAMES: u32 = 3;
const DEFAULT_SAFE_MARGIN: f64 = 0.05;
const DEFAULT_MAX_STATIC_GAP_S: f64 = 4.0;
const DEFAULT_SAMPLE_FPS: f64 = 4.0;
const PIXEL_DIFF_THRESHOLD: f64 = 8.0;
const STATIC_AREA_THRESHOLD: f64 = 0.002;
const BLANK_MIN_MAD: f64 = 4.0;
const BLANK_STD_RATIO: f64 = 0.5;

/// Converts an `Item`'s `Animated<f64>` property into a `concat_core::animate::Track`
/// over the item's `[0, 1]` timeline fraction, matching `concat-export::flatten`.
fn track_of(item: &Item, prop: &Animated<f64>) -> AnimTrack {
    if prop.keys.is_empty() {
        return AnimTrack::new(Vec::new());
    }
    let len = i128::from(item.len.get()).max(1);
    let offset = i128::from(item.offset.get());
    let keys = prop
        .keys
        .iter()
        .map(|k| {
            let at = (i128::from(k.at.get()) - offset) as f64 / (len as f64);
            let ease = match k.ease {
                Ease::Bezier { x1, y1, x2, y2 } => AnimEase::new(x1, y1, x2, y2),
                Ease::Unknown(_) => AnimEase::LINEAR,
            };
            AnimKey {
                at,
                value: k.value,
                ease,
            }
        })
        .collect();
    AnimTrack::new(keys)
}

/// Evaluates an `Animated<f64>` at timeline fraction `frac` (`0..=1`).
fn eval_animated(item: &Item, prop: &Animated<f64>, frac: f64) -> f64 {
    if prop.keys.is_empty() {
        prop.value
    } else {
        track_of(item, prop).value_at(frac, prop.value)
    }
}

/// Collects keyframe timeline timestamps (seconds) of `prop` that fall inside `[lo, hi]`.
fn key_times_in(item: &Item, prop: &Animated<f64>, lo: f64, hi: f64, out: &mut Vec<f64>) {
    let start = item.start.display_seconds();
    let dur = TickDur::from(item.len).display_seconds();
    let len = i128::from(item.len.get()).max(1);
    let offset = i128::from(item.offset.get());
    for k in &prop.keys {
        let frac = (i128::from(k.at.get()) - offset) as f64 / (len as f64);
        let t = start + frac * dur;
        if t >= lo && t <= hi {
            out.push(t);
        }
    }
}

/// Computes a painted title's axis-aligned bounding box in normalised `[0, 1]`
/// frame coordinates at `timeline_time`, using the exact same geometry as
/// `concat-render::Geometry` and `concat-host::Titles` (titles ignore stretch).
fn title_rect_at(
    item: &Item,
    title_opacity: f64,
    block: (u32, u32),
    block_offset: (i32, i32),
    frame_w: u32,
    frame_h: u32,
    timeline_time: f64,
) -> Option<NormalizedRect> {
    if block.0 == 0 || block.1 == 0 {
        return None;
    }
    let start = item.start.display_seconds();
    let dur = TickDur::from(item.len).display_seconds().max(1e-9);
    let frac = ((timeline_time - start) / dur).clamp(0.0, 1.0);

    let opacity =
        (eval_animated(item, &item.picture.opacity, frac) * title_opacity).clamp(0.0, 1.0);
    if opacity <= 1e-4 {
        return None;
    }

    let offset_x = eval_animated(item, &item.picture.offset_x, frac);
    let offset_y = eval_animated(item, &item.picture.offset_y, frac);
    let scale = eval_animated(item, &item.picture.scale, frac).max(1e-6);
    let rot_rad = eval_animated(item, &item.picture.rotation, frac).to_radians();

    let fw = f64::from(frame_w.max(1));
    let fh = f64::from(frame_h.max(1));
    let cx = fw * 0.5 + offset_x * fw;
    let cy = fh * 0.5 + offset_y * fh;

    let half_w = f64::from(block.0) * 0.5;
    let half_h = f64::from(block.1) * 0.5;
    let dx = f64::from(block_offset.0);
    let dy = f64::from(block_offset.1);

    let (sin_r, cos_r) = rot_rad.sin_cos();
    let local_corners = [
        (dx - half_w, dy - half_h),
        (dx + half_w, dy - half_h),
        (dx + half_w, dy + half_h),
        (dx - half_w, dy + half_h),
    ];

    let mut min_x = f64::INFINITY;
    let mut max_x = f64::NEG_INFINITY;
    let mut min_y = f64::INFINITY;
    let mut max_y = f64::NEG_INFINITY;

    for (lx, ly) in local_corners {
        let sx = lx * scale;
        let sy = ly * scale;
        let px = cx + sx * cos_r - sy * sin_r;
        let py = cy + sx * sin_r + sy * cos_r;
        min_x = min_x.min(px / fw);
        max_x = max_x.max(px / fw);
        min_y = min_y.min(py / fh);
        max_y = max_y.max(py / fh);
    }

    Some(NormalizedRect {
        left: min_x,
        top: min_y,
        right: max_x,
        bottom: max_y,
    })
}

fn rect_intersection(a: NormalizedRect, b: NormalizedRect) -> Option<NormalizedRect> {
    let left = a.left.max(b.left);
    let top = a.top.max(b.top);
    let right = a.right.min(b.right);
    let bottom = a.bottom.min(b.bottom);
    if right - left > 1e-4 && bottom - top > 1e-4 {
        Some(NormalizedRect {
            left,
            top,
            right,
            bottom,
        })
    } else {
        None
    }
}

fn item_ref(
    item_id: ItemId,
    lane_id: LaneId,
    rev_items: &BTreeMap<String, String>,
    rev_tracks: &BTreeMap<String, String>,
) -> LintItemRef {
    let id_str = item_id.to_string();
    let track_str = lane_id.to_string();
    LintItemRef {
        symbol: rev_items.get(&id_str).cloned(),
        item_id: id_str,
        track_symbol: rev_tracks.get(&track_str).cloned(),
        track_id: track_str,
    }
}

fn display_ref(r: &LintItemRef) -> String {
    match &r.symbol {
        Some(sym) => format!("`{sym}` ({})", r.item_id),
        None => format!("`{}`", r.item_id),
    }
}

fn code_order(code: LintCode) -> u8 {
    match code {
        LintCode::Gap => 0,
        LintCode::FlashFrame => 1,
        LintCode::TextOutsideSafeArea => 2,
        LintCode::OverlappingTitles => 3,
        LintCode::TransitionLongerThanClip => 4,
        LintCode::AudioPopAtCut => 5,
        LintCode::BlankFrame => 6,
        LintCode::LongStill => 7,
    }
}

/// Inspects an open project's active timeline for edit, layout, transition,
/// audio-cut, and optional pixel-level visual faults.
pub fn timeline_lint(
    session: &Session,
    titles: &Titles,
    options: &TimelineLintOptions,
) -> Result<TimelineLintReport, InspectError> {
    timeline_lint_with_monitor(session, titles, None, options)
}

/// Same as [`timeline_lint`], reusing an existing [`Monitor`] when pixel-level
/// visual checks (`checkVideoFrames` / `maxStaticGap`) are enabled.
pub fn timeline_lint_with_monitor(
    session: &Session,
    titles: &Titles,
    monitor: Option<&Monitor>,
    options: &TimelineLintOptions,
) -> Result<TimelineLintReport, InspectError> {
    let flash_max_frames = options
        .flash_frame_max_frames
        .unwrap_or(DEFAULT_FLASH_FRAME_MAX_FRAMES);
    let safe_margin_x = options.safe_margin_x.unwrap_or(DEFAULT_SAFE_MARGIN);
    let safe_margin_y = options.safe_margin_y.unwrap_or(DEFAULT_SAFE_MARGIN);
    let check_audio_pops = options.check_audio_pops.unwrap_or(true);
    let pop_min_step = options.pop_min_step.unwrap_or(DEFAULT_POP_MIN_STEP);
    let pop_min_ratio = options.pop_min_ratio.unwrap_or(DEFAULT_POP_MIN_RATIO);
    let check_video_frames = options
        .check_video_frames
        .unwrap_or(options.max_static_gap.is_some());
    let max_static_gap = options.max_static_gap.unwrap_or(DEFAULT_MAX_STATIC_GAP_S);
    let sample_fps = options.sample_fps.unwrap_or(DEFAULT_SAMPLE_FPS);

    if !max_static_gap.is_finite() || max_static_gap <= 0.0 {
        return Err(InspectError::Invalid(format!(
            "`maxStaticGap` must be > 0.0, got {max_static_gap}"
        )));
    }
    if !sample_fps.is_finite() || !(0.5..=30.0).contains(&sample_fps) {
        return Err(InspectError::Invalid(format!(
            "`sampleFps` must be in [0.5, 30.0], got {sample_fps}"
        )));
    }

    if !(0.0..0.5).contains(&safe_margin_x) || !safe_margin_x.is_finite() {
        return Err(InspectError::Invalid(format!(
            "`safeMarginX` must be in [0.0, 0.5), got {safe_margin_x}"
        )));
    }
    if !(0.0..0.5).contains(&safe_margin_y) || !safe_margin_y.is_finite() {
        return Err(InspectError::Invalid(format!(
            "`safeMarginY` must be in [0.0, 0.5), got {safe_margin_y}"
        )));
    }
    if !pop_min_step.is_finite() || pop_min_step <= 0.0 || pop_min_step > 2.0 {
        return Err(InspectError::Invalid(format!(
            "`popMinStep` must be in (0.0, 2.0], got {pop_min_step}"
        )));
    }
    if !pop_min_ratio.is_finite() || pop_min_ratio < 1.0 {
        return Err(InspectError::Invalid(format!(
            "`popMinRatio` must be >= 1.0, got {pop_min_ratio}"
        )));
    }

    let document = session.document();
    let settings = session.frame();
    let frame_w = settings.width.get();
    let frame_h = settings.height.get();
    let fps = f64::from(settings.rate.num()) / f64::from(settings.rate.den().max(1));
    let frame_dur = 1.0 / fps;
    let half_frame = 0.5 * frame_dur;
    let duration = document.showing_end().display_seconds();

    let Some(sequence) = document.view.showing else {
        return Ok(TimelineLintReport {
            ok: true,
            duration: 0.0,
            fps,
            error_count: 0,
            warning_count: 0,
            issues: Vec::new(),
        });
    };

    let symbols = SymbolMap::load(&document);
    let rev_tracks = symbols.reverse_tracks();
    let rev_items = symbols.reverse_items();
    let lanes: Vec<LaneId> = document
        .lanes
        .index()
        .of(sequence)
        .map(|(id, _)| id)
        .collect();

    let mut issues: Vec<LintIssue> = Vec::new();

    // Structured collections populated in one pass over the sequence lanes.
    #[derive(Clone)]
    struct VisualClipInfo {
        lane_idx: usize,
        item_ref: LintItemRef,
        start: f64,
        end: f64,
        duration: f64,
        cut_in_dur: Option<f64>,
        cut_in_pkg: Option<String>,
    }
    struct TransitionInfo {
        lane_idx: usize,
        item_ref: LintItemRef,
        start: f64,
        end: f64,
        duration: f64,
        package: String,
    }
    struct TitleInfo<'a> {
        item: &'a Item,
        title_opacity: f64,
        item_ref: LintItemRef,
        start: f64,
        end: f64,
        block: (u32, u32),
        block_offset: (i32, i32),
    }
    struct AudioClipSpan {
        item_ref: LintItemRef,
        start: f64,
        end: f64,
    }

    let mut visual_media: Vec<VisualClipInfo> = Vec::new();
    let mut transitions: Vec<TransitionInfo> = Vec::new();
    let mut audio_spans: Vec<AudioClipSpan> = Vec::new();

    // Paint live titles once so `concat-text` measures exact blocks & offsets.
    struct PaintedTitle {
        block: (u32, u32),
        offset: (i32, i32),
    }
    let title_bounds: BTreeMap<ItemId, PaintedTitle> = titles
        .clips_live(&document, frame_w, frame_h)
        .into_iter()
        .map(|tc| {
            (
                tc.clip_id,
                PaintedTitle {
                    block: tc.block,
                    offset: tc.offset,
                },
            )
        })
        .collect();

    let mut title_infos: Vec<TitleInfo<'_>> = Vec::new();

    for (lane_idx, &lane_id) in lanes.iter().enumerate() {
        let Some(lane) = document.lanes.get(lane_id) else {
            continue;
        };
        for (item_id, _, _) in document.items.index().on_lane(lane_id) {
            let Some(item) = document.items.get(item_id) else {
                continue;
            };
            let start = item.start.display_seconds();
            let dur = TickDur::from(item.len).display_seconds();
            let end = start + dur;
            let iref = item_ref(item_id, lane_id, &rev_items, &rev_tracks);

            match &item.content {
                Content::Media(cut) => {
                    let Some(media) = document.media.get(cut.media) else {
                        continue;
                    };
                    let has_pic = cut.take == Take::Whole && media.kind.has_picture() == Some(true);
                    let has_snd = !lane.muted
                        && !item.sound.muted
                        && (media.kind == MediaKind::Audio || media.has_sound);

                    if lane.visible && has_pic {
                        // Flash frame check on visual media clips.
                        if flash_max_frames > 0
                            && dur <= f64::from(flash_max_frames) * frame_dur + 1e-4
                        {
                            let frames_n = (dur * fps).round().max(1.0) as u32;
                            let mut details = Map::new();
                            details.insert("frames".to_owned(), json!(frames_n));
                            details.insert("maxFrames".to_owned(), json!(flash_max_frames));
                            issues.push(LintIssue {
                                code: LintCode::FlashFrame,
                                severity: LintSeverity::Error,
                                time: start,
                                duration: Some(dur),
                                message: format!(
                                    "visual clip {} is only {frames_n} frame(s) ({:.3}s), at or below the {flash_max_frames}-frame flash-frame limit",
                                    display_ref(&iref),
                                    dur
                                ),
                                items: vec![iref.clone()],
                                rect: None,
                                details,
                            });
                        }

                        // Visual coverage for gap & transition checks.
                        let opacity_nonzero =
                            item.picture.opacity.is_keyed() || item.picture.opacity.value > 1e-4;
                        if opacity_nonzero {
                            visual_media.push(VisualClipInfo {
                                lane_idx,
                                item_ref: iref.clone(),
                                start,
                                end,
                                duration: dur,
                                cut_in_dur: item
                                    .cut_in
                                    .as_ref()
                                    .map(|c| TickDur::from(c.len).display_seconds()),
                                cut_in_pkg: item.cut_in.as_ref().map(|c| c.effect.package.clone()),
                            });
                        }
                    }

                    if has_snd {
                        audio_spans.push(AudioClipSpan {
                            item_ref: iref,
                            start,
                            end,
                        });
                    }
                }
                Content::Title(title) => {
                    if !lane.visible {
                        continue;
                    }
                    if flash_max_frames > 0 && dur <= f64::from(flash_max_frames) * frame_dur + 1e-4
                    {
                        let frames_n = (dur * fps).round().max(1.0) as u32;
                        let mut details = Map::new();
                        details.insert("frames".to_owned(), json!(frames_n));
                        details.insert("maxFrames".to_owned(), json!(flash_max_frames));
                        issues.push(LintIssue {
                            code: LintCode::FlashFrame,
                            severity: LintSeverity::Error,
                            time: start,
                            duration: Some(dur),
                            message: format!(
                                "title {} is only {frames_n} frame(s) ({:.3}s), at or below the {flash_max_frames}-frame flash-frame limit",
                                display_ref(&iref),
                                dur
                            ),
                            items: vec![iref.clone()],
                            rect: None,
                            details,
                        });
                    }
                    if let Some(painted) = title_bounds.get(&item_id) {
                        title_infos.push(TitleInfo {
                            item,
                            title_opacity: title.opacity,
                            item_ref: iref,
                            start,
                            end,
                            block: painted.block,
                            block_offset: painted.offset,
                        });
                    }
                }
                Content::Shape(_) | Content::Layer => {
                    if lane.visible
                        && flash_max_frames > 0
                        && dur <= f64::from(flash_max_frames) * frame_dur + 1e-4
                    {
                        let frames_n = (dur * fps).round().max(1.0) as u32;
                        let mut details = Map::new();
                        details.insert("frames".to_owned(), json!(frames_n));
                        details.insert("maxFrames".to_owned(), json!(flash_max_frames));
                        issues.push(LintIssue {
                            code: LintCode::FlashFrame,
                            severity: LintSeverity::Error,
                            time: start,
                            duration: Some(dur),
                            message: format!(
                                "item {} is only {frames_n} frame(s) ({:.3}s), at or below the {flash_max_frames}-frame flash-frame limit",
                                display_ref(&iref),
                                dur
                            ),
                            items: vec![iref],
                            rect: None,
                            details,
                        });
                    }
                }
                Content::Transition(effect) => {
                    if lane.visible && effect.enabled {
                        transitions.push(TransitionInfo {
                            lane_idx,
                            item_ref: iref,
                            start,
                            end,
                            duration: dur,
                            package: effect.package.clone(),
                        });
                    }
                }
                Content::SoundLayer | Content::Nest(_) | Content::Unknown { .. } => {}
            }
        }
    }

    // -----------------------------------------------------------------------
    // 1. Visual gaps (black holes before or between visual media clips).
    // -----------------------------------------------------------------------
    if !visual_media.is_empty() {
        let mut sorted_vis = visual_media.clone();
        sorted_vis.sort_by(|a, b| a.start.total_cmp(&b.start).then(a.end.total_cmp(&b.end)));

        // Leading gap at timeline start [0, first.start).
        if sorted_vis[0].start >= half_frame {
            let gap_dur = sorted_vis[0].start;
            let mut details = Map::new();
            details.insert("frames".to_owned(), json!((gap_dur * fps).round() as u64));
            details.insert("leading".to_owned(), json!(true));
            issues.push(LintIssue {
                code: LintCode::Gap,
                severity: LintSeverity::Warning,
                time: 0.0,
                duration: Some(gap_dur),
                message: format!(
                    "leading visual gap of {gap_dur:.3}s before {}",
                    display_ref(&sorted_vis[0].item_ref)
                ),
                items: vec![sorted_vis[0].item_ref.clone()],
                rect: None,
                details,
            });
        }

        // Merge covered intervals and flag uncovered interior holes.
        let mut cov_end = sorted_vis[0].end;
        let mut cov_end_ref = sorted_vis[0].item_ref.clone();
        for clip in sorted_vis.iter().skip(1) {
            if clip.start > cov_end + half_frame {
                let gap_start = cov_end;
                let gap_dur = clip.start - cov_end;
                let mut details = Map::new();
                details.insert("frames".to_owned(), json!((gap_dur * fps).round() as u64));
                issues.push(LintIssue {
                    code: LintCode::Gap,
                    severity: LintSeverity::Warning,
                    time: gap_start,
                    duration: Some(gap_dur),
                    message: format!(
                        "visual gap of {gap_dur:.3}s between {} and {}",
                        display_ref(&cov_end_ref),
                        display_ref(&clip.item_ref)
                    ),
                    items: vec![cov_end_ref.clone(), clip.item_ref.clone()],
                    rect: None,
                    details,
                });
            }
            if clip.end > cov_end {
                cov_end = clip.end;
                cov_end_ref = clip.item_ref.clone();
            }
        }
    }

    // -----------------------------------------------------------------------
    // 3. Text outside safe area (or off-frame).
    // -----------------------------------------------------------------------
    let safe_left = safe_margin_x;
    let safe_right = 1.0 - safe_margin_x;
    let safe_top = safe_margin_y;
    let safe_bottom = 1.0 - safe_margin_y;
    let eps_rect = 1e-4;

    for t in &title_infos {
        let mut samples = vec![t.start, 0.5 * (t.start + t.end), t.end];
        key_times_in(
            t.item,
            &t.item.picture.offset_x,
            t.start,
            t.end,
            &mut samples,
        );
        key_times_in(
            t.item,
            &t.item.picture.offset_y,
            t.start,
            t.end,
            &mut samples,
        );
        key_times_in(t.item, &t.item.picture.scale, t.start, t.end, &mut samples);
        key_times_in(
            t.item,
            &t.item.picture.rotation,
            t.start,
            t.end,
            &mut samples,
        );

        let mut worst_overshoot = 0.0_f64;
        let mut worst: Option<(f64, NormalizedRect, Vec<&'static str>, bool)> = None;

        for &sample_t in &samples {
            let Some(rect) = title_rect_at(
                t.item,
                t.title_opacity,
                t.block,
                t.block_offset,
                frame_w,
                frame_h,
                sample_t,
            ) else {
                continue;
            };
            let mut edges = Vec::new();
            let mut overshoot = 0.0_f64;
            if rect.left < safe_left - eps_rect {
                edges.push("left");
                overshoot = overshoot.max(safe_left - rect.left);
            }
            if rect.right > safe_right + eps_rect {
                edges.push("right");
                overshoot = overshoot.max(rect.right - safe_right);
            }
            if rect.top < safe_top - eps_rect {
                edges.push("top");
                overshoot = overshoot.max(safe_top - rect.top);
            }
            if rect.bottom > safe_bottom + eps_rect {
                edges.push("bottom");
                overshoot = overshoot.max(rect.bottom - safe_bottom);
            }
            if !edges.is_empty() && overshoot > worst_overshoot {
                worst_overshoot = overshoot;
                let off_frame = rect.left < -eps_rect
                    || rect.right > 1.0 + eps_rect
                    || rect.top < -eps_rect
                    || rect.bottom > 1.0 + eps_rect;
                worst = Some((sample_t, rect, edges, off_frame));
            }
        }

        if let Some((sample_t, rect, edges, off_frame)) = worst {
            let mut details = Map::new();
            details.insert("violatedEdges".to_owned(), json!(edges));
            details.insert("offFrame".to_owned(), json!(off_frame));
            details.insert("safeMarginX".to_owned(), json!(safe_margin_x));
            details.insert("safeMarginY".to_owned(), json!(safe_margin_y));
            let kind = if off_frame {
                "extends outside the visible frame"
            } else {
                "extends outside the title-safe area"
            };
            issues.push(LintIssue {
                code: LintCode::TextOutsideSafeArea,
                severity: if off_frame {
                    LintSeverity::Error
                } else {
                    LintSeverity::Warning
                },
                time: sample_t,
                duration: Some(t.end - t.start),
                message: format!(
                    "title {} {kind} on edge(s) [{}] (bounds x={:.3}..{:.3}, y={:.3}..{:.3})",
                    display_ref(&t.item_ref),
                    edges.join(", "),
                    rect.left,
                    rect.right,
                    rect.top,
                    rect.bottom
                ),
                items: vec![t.item_ref.clone()],
                rect: Some(rect),
                details,
            });
        }
    }

    // -----------------------------------------------------------------------
    // 4. Overlapping titles (both temporal and spatial overlap).
    // -----------------------------------------------------------------------
    for i in 0..title_infos.len() {
        for j in (i + 1)..title_infos.len() {
            let a = &title_infos[i];
            let b = &title_infos[j];
            let ov_start = a.start.max(b.start);
            let ov_end = a.end.min(b.end);
            if ov_end - ov_start < half_frame {
                continue;
            }
            let mut samples = vec![ov_start, 0.5 * (ov_start + ov_end), ov_end];
            for t in [a, b] {
                key_times_in(
                    t.item,
                    &t.item.picture.offset_x,
                    ov_start,
                    ov_end,
                    &mut samples,
                );
                key_times_in(
                    t.item,
                    &t.item.picture.offset_y,
                    ov_start,
                    ov_end,
                    &mut samples,
                );
                key_times_in(
                    t.item,
                    &t.item.picture.scale,
                    ov_start,
                    ov_end,
                    &mut samples,
                );
                key_times_in(
                    t.item,
                    &t.item.picture.rotation,
                    ov_start,
                    ov_end,
                    &mut samples,
                );
            }

            let mut worst_area = 0.0_f64;
            let mut worst_overlap: Option<(f64, NormalizedRect)> = None;
            for &sample_t in &samples {
                let (Some(ra), Some(rb)) = (
                    title_rect_at(
                        a.item,
                        a.title_opacity,
                        a.block,
                        a.block_offset,
                        frame_w,
                        frame_h,
                        sample_t,
                    ),
                    title_rect_at(
                        b.item,
                        b.title_opacity,
                        b.block,
                        b.block_offset,
                        frame_w,
                        frame_h,
                        sample_t,
                    ),
                ) else {
                    continue;
                };
                if let Some(inter) = rect_intersection(ra, rb) {
                    let area = (inter.right - inter.left) * (inter.bottom - inter.top);
                    if area > worst_area {
                        worst_area = area;
                        worst_overlap = Some((sample_t, inter));
                    }
                }
            }

            if let Some((_, inter)) = worst_overlap {
                let mut details = Map::new();
                details.insert("overlapAreaFraction".to_owned(), json!(worst_area));
                issues.push(LintIssue {
                    code: LintCode::OverlappingTitles,
                    severity: LintSeverity::Error,
                    time: ov_start,
                    duration: Some(ov_end - ov_start),
                    message: format!(
                        "titles {} and {} overlap on screen for {:.3}s (intersection x={:.3}..{:.3}, y={:.3}..{:.3})",
                        display_ref(&a.item_ref),
                        display_ref(&b.item_ref),
                        ov_end - ov_start,
                        inter.left,
                        inter.right,
                        inter.top,
                        inter.bottom
                    ),
                    items: vec![a.item_ref.clone(), b.item_ref.clone()],
                    rect: Some(inter),
                    details,
                });
            }
        }
    }

    // -----------------------------------------------------------------------
    // 5. Transitions longer than their adjacent/covered clip(s).
    // -----------------------------------------------------------------------
    let eps_tr = 1e-4;
    for tr in &transitions {
        let lower: Vec<&VisualClipInfo> = visual_media
            .iter()
            .filter(|c| c.lane_idx < tr.lane_idx)
            .collect();

        // Find cut underneath (matching `concat_export::cut_under`).
        let tr_mid = 0.5 * (tr.start + tr.end);
        let cut = lower
            .iter()
            .filter_map(|&incoming| {
                let cut_t = incoming.start;
                if cut_t < tr.start - half_frame || cut_t > tr.end + half_frame {
                    return None;
                }
                let outgoing = lower.iter().copied().find(|other| {
                    other.item_ref.item_id != incoming.item_ref.item_id
                        && other.lane_idx == incoming.lane_idx
                        && (other.end - cut_t).abs() <= half_frame
                })?;
                Some((outgoing, incoming))
            })
            .min_by(|&(out_a, in_a), &(out_b, in_b)| {
                let da = (in_a.start - tr_mid).abs();
                let db = (in_b.start - tr_mid).abs();
                da.total_cmp(&db)
                    .then(in_b.lane_idx.cmp(&in_a.lane_idx))
                    .then(out_b.lane_idx.cmp(&out_a.lane_idx))
            });

        if let Some((outgoing, incoming)) = cut {
            let mut problems: Vec<String> = Vec::new();
            let mut involved = vec![tr.item_ref.clone()];
            if tr.duration > outgoing.duration + eps_tr || tr.start < outgoing.start - half_frame {
                problems.push(format!(
                    "outgoing clip {} ({:.3}s, {:.3}..{:.3}s)",
                    display_ref(&outgoing.item_ref),
                    outgoing.duration,
                    outgoing.start,
                    outgoing.end
                ));
                involved.push(outgoing.item_ref.clone());
            }
            if tr.duration > incoming.duration + eps_tr || tr.end > incoming.end + half_frame {
                problems.push(format!(
                    "incoming clip {} ({:.3}s, {:.3}..{:.3}s)",
                    display_ref(&incoming.item_ref),
                    incoming.duration,
                    incoming.start,
                    incoming.end
                ));
                involved.push(incoming.item_ref.clone());
            }
            if !problems.is_empty() {
                let mut details = Map::new();
                details.insert("transitionDuration".to_owned(), json!(tr.duration));
                details.insert("outgoingDuration".to_owned(), json!(outgoing.duration));
                details.insert("incomingDuration".to_owned(), json!(incoming.duration));
                details.insert("package".to_owned(), json!(tr.package));
                issues.push(LintIssue {
                    code: LintCode::TransitionLongerThanClip,
                    severity: LintSeverity::Error,
                    time: tr.start,
                    duration: Some(tr.duration),
                    message: format!(
                        "transition {} ({}, {:.3}s) exceeds or overhangs {}",
                        display_ref(&tr.item_ref),
                        tr.package,
                        tr.duration,
                        problems.join(" and ")
                    ),
                    items: involved,
                    rect: None,
                    details,
                });
            }
        } else {
            // Single-clip / hit transition: check the highest visual clip beneath it.
            let covered = lower
                .iter()
                .copied()
                .filter(|c| c.start < tr.end && tr.start < c.end)
                .max_by_key(|c| c.lane_idx);
            if let Some(clip) = covered
                && (tr.duration > clip.duration + eps_tr
                    || tr.start < clip.start - half_frame
                    || tr.end > clip.end + half_frame)
            {
                let mut details = Map::new();
                details.insert("transitionDuration".to_owned(), json!(tr.duration));
                details.insert("clipDuration".to_owned(), json!(clip.duration));
                details.insert("package".to_owned(), json!(tr.package));
                issues.push(LintIssue {
                    code: LintCode::TransitionLongerThanClip,
                    severity: LintSeverity::Error,
                    time: tr.start,
                    duration: Some(tr.duration),
                    message: format!(
                        "transition {} ({}, {:.3}s) exceeds or overhangs clip {} ({:.3}s)",
                        display_ref(&tr.item_ref),
                        tr.package,
                        tr.duration,
                        display_ref(&clip.item_ref),
                        clip.duration
                    ),
                    items: vec![tr.item_ref.clone(), clip.item_ref.clone()],
                    rect: None,
                    details,
                });
            }
        }
    }

    // Legacy `cut_in` transitions stored directly on the incoming clip.
    for incoming in &visual_media {
        let Some(tr_dur) = incoming.cut_in_dur else {
            continue;
        };
        let pkg = incoming.cut_in_pkg.as_deref().unwrap_or("transition");
        let outgoing = visual_media.iter().find(|other| {
            other.item_ref.item_id != incoming.item_ref.item_id
                && other.lane_idx == incoming.lane_idx
                && (other.end - incoming.start).abs() <= half_frame
        });
        let mut problems = Vec::new();
        let mut involved = vec![incoming.item_ref.clone()];
        if tr_dur > incoming.duration + eps_tr {
            problems.push(format!(
                "incoming clip {} ({:.3}s)",
                display_ref(&incoming.item_ref),
                incoming.duration
            ));
        }
        if let Some(out) = outgoing
            && tr_dur > out.duration + eps_tr
        {
            problems.push(format!(
                "outgoing clip {} ({:.3}s)",
                display_ref(&out.item_ref),
                out.duration
            ));
            involved.push(out.item_ref.clone());
        }
        if !problems.is_empty() {
            let mut details = Map::new();
            details.insert("transitionDuration".to_owned(), json!(tr_dur));
            details.insert("incomingDuration".to_owned(), json!(incoming.duration));
            if let Some(out) = outgoing {
                details.insert("outgoingDuration".to_owned(), json!(out.duration));
            }
            details.insert("package".to_owned(), json!(pkg));
            issues.push(LintIssue {
                code: LintCode::TransitionLongerThanClip,
                severity: LintSeverity::Error,
                time: (incoming.start - tr_dur * 0.5).max(0.0),
                duration: Some(tr_dur),
                message: format!(
                    "cut-in transition ({pkg}, {:.3}s) on {} is longer than {}",
                    tr_dur,
                    display_ref(&incoming.item_ref),
                    problems.join(" and ")
                ),
                items: involved,
                rect: None,
                details,
            });
        }
    }

    // -----------------------------------------------------------------------
    // 6. Audio pops / clicks at cut boundaries.
    // -----------------------------------------------------------------------
    if check_audio_pops && !audio_spans.is_empty() && duration > 0.01 {
        // Group interior audio boundary timestamps (quantised to 2 ms buckets).
        let mut cut_buckets: BTreeMap<i64, (f64, Vec<LintItemRef>)> = BTreeMap::new();
        let edge_guard = 0.005;
        for span in &audio_spans {
            for &edge in &[span.start, span.end] {
                if edge <= edge_guard || edge >= duration - edge_guard {
                    continue;
                }
                let bucket = (edge * 500.0).round() as i64; // 2 ms resolution
                let entry = cut_buckets
                    .entry(bucket)
                    .or_insert_with(|| (edge, Vec::new()));
                if !entry.1.iter().any(|r| r.item_id == span.item_ref.item_id) {
                    entry.1.push(span.item_ref.clone());
                }
            }
        }

        if !cut_buckets.is_empty() {
            let min_cut = cut_buckets
                .values()
                .map(|(t, _)| *t)
                .fold(f64::INFINITY, f64::min);
            let max_cut = cut_buckets
                .values()
                .map(|(t, _)| *t)
                .fold(0.0_f64, f64::max);
            let win_from = (min_cut - 0.05).max(0.0);
            let win_to = (max_cut + 0.05).min(duration);

            let (pcm, has_audio) =
                mix_timeline_f32(&document, Some(Path::new(session.path())), win_from, win_to)?;
            if has_audio && !pcm.is_empty() {
                for (cut_t, cut_items) in cut_buckets.into_values() {
                    if let Some(pop) =
                        detect_pop_at_cut(&pcm, win_from, cut_t, pop_min_step, pop_min_ratio)
                    {
                        let mut details = Map::new();
                        details.insert("cutTime".to_owned(), json!(cut_t));
                        details.insert("stepAmplitude".to_owned(), json!(pop.step_amplitude));
                        details.insert("localRatio".to_owned(), json!(pop.local_ratio));
                        let names: Vec<String> = cut_items.iter().map(display_ref).collect();
                        issues.push(LintIssue {
                            code: LintCode::AudioPopAtCut,
                            severity: LintSeverity::Error,
                            time: pop.time,
                            duration: None,
                            message: format!(
                                "audible pop/click at audio cut {:.3}s (step {:.3}, {:.1}x local delta) involving {}; add a short audio fade (e.g. 5–15 ms)",
                                cut_t,
                                pop.step_amplitude,
                                pop.local_ratio,
                                names.join(", ")
                            ),
                            items: cut_items,
                            rect: None,
                            details,
                        });
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------------
    // 7. Pixel-level visual QA (`blank_frame` & `long_still`).
    // -----------------------------------------------------------------------
    if check_video_frames && duration > 0.0 {
        let owned_monitor;
        let active_monitor = match monitor {
            Some(m) => m,
            None => {
                owned_monitor = Monitor::new();
                &owned_monitor
            }
        };
        let step = 1.0 / sample_fps;
        let max_samples = ((duration * sample_fps).ceil() as usize).clamp(1, 2400);
        let actual_step = if max_samples >= 2400 {
            duration / 2400.0
        } else {
            step
        };
        let sample_w: u32 = 160;
        let aspect = f64::from(frame_h.max(1)) / f64::from(frame_w.max(1));
        let sample_h = ((f64::from(sample_w) * aspect).round() as u32).clamp(16, 160);

        let clips = prepare_visual_clips(session, titles, active_monitor);
        let seed = agentcut_spec::load_seed(&document).unwrap_or(0);

        let mut times: Vec<f64> = Vec::with_capacity(max_samples);
        let mut stds: Vec<f64> = Vec::with_capacity(max_samples);
        let mut mads: Vec<f64> = Vec::with_capacity(max_samples);
        let mut areas: Vec<f64> = Vec::with_capacity(max_samples);
        let mut prev_luma: Option<Vec<f32>> = None;

        let mut t = 0.0;
        while t < duration - 1e-4 && times.len() < 2400 {
            let sample_t = t.min((duration - 1.0 / fps.max(1.0)).max(0.0));
            let rgba = render_tile(
                active_monitor,
                &clips,
                &settings,
                sample_t,
                sample_w,
                sample_h,
                seed,
            )?;
            let n_pix = (sample_w as usize) * (sample_h as usize);
            let mut luma = Vec::with_capacity(n_pix);
            let mut sum = 0.0_f64;
            for px in rgba.chunks_exact(4).take(n_pix) {
                let y =
                    0.299 * f64::from(px[0]) + 0.587 * f64::from(px[1]) + 0.114 * f64::from(px[2]);
                sum += y;
                luma.push(y as f32);
            }
            let mean = sum / (n_pix.max(1) as f64);
            let var = luma
                .iter()
                .map(|&v| {
                    let d = f64::from(v) - mean;
                    d * d
                })
                .sum::<f64>()
                / (n_pix.max(1) as f64);
            stds.push(var.sqrt());

            if let Some(prev) = &prev_luma {
                let mut mad_sum = 0.0_f64;
                let mut changed = 0usize;
                for (&a, &b) in prev.iter().zip(&luma) {
                    let diff = (f64::from(a) - f64::from(b)).abs();
                    mad_sum += diff;
                    if diff >= PIXEL_DIFF_THRESHOLD {
                        changed += 1;
                    }
                }
                mads.push(mad_sum / (n_pix.max(1) as f64));
                areas.push((changed as f64) / (n_pix.max(1) as f64));
            }
            prev_luma = Some(luma);
            times.push(sample_t);
            t += actual_step;
        }

        // 7a. Blank frames between two pictures (std drops below 50% of both
        // neighbours while entering and exiting MAD >= 4.0).
        for k in 1..stds.len().saturating_sub(1) {
            let mad_in = mads[k - 1];
            let mad_out = mads[k];
            let min_neigh_std = stds[k - 1].min(stds[k + 1]);
            if mad_in.min(mad_out) >= BLANK_MIN_MAD
                && min_neigh_std > 1e-3
                && stds[k] < BLANK_STD_RATIO * min_neigh_std
            {
                let mut details = Map::new();
                details.insert("lumaStd".to_owned(), json!(stds[k]));
                details.insert("prevLumaStd".to_owned(), json!(stds[k - 1]));
                details.insert("nextLumaStd".to_owned(), json!(stds[k + 1]));
                details.insert("madIn".to_owned(), json!(mad_in));
                details.insert("madOut".to_owned(), json!(mad_out));
                issues.push(LintIssue {
                    code: LintCode::BlankFrame,
                    severity: LintSeverity::Error,
                    time: times[k],
                    duration: Some(actual_step),
                    message: format!(
                        "nearly empty/uniform frame at {:.3}s (luma std {:.1} vs neighbours {:.1}/{:.1})",
                        times[k],
                        stds[k],
                        stds[k - 1],
                        stds[k + 1]
                    ),
                    items: Vec::new(),
                    rect: None,
                    details,
                });
            }
        }

        // 7b. Long still stretches (contiguous runs where < 0.2% pixels change).
        let mut run_start: Option<usize> = None;
        let mut run_max_area = 0.0_f64;
        for i in 0..=areas.len() {
            let is_static = i < areas.len() && areas[i] < STATIC_AREA_THRESHOLD;
            if is_static {
                if run_start.is_none() {
                    run_start = Some(i);
                    run_max_area = areas[i];
                } else {
                    run_max_area = run_max_area.max(areas[i]);
                }
            } else if let Some(start_idx) = run_start.take() {
                let end_idx = i.min(times.len().saturating_sub(1));
                let span_start = times[start_idx];
                let span_end = if i == areas.len() {
                    duration
                } else {
                    times[end_idx]
                };
                let span_dur = (span_end - span_start).max(0.0);
                if span_dur > max_static_gap {
                    let mut details = Map::new();
                    details.insert("maxStaticGap".to_owned(), json!(max_static_gap));
                    details.insert("sampleFps".to_owned(), json!(1.0 / actual_step));
                    details.insert("maxChangedFraction".to_owned(), json!(run_max_area));
                    issues.push(LintIssue {
                        code: LintCode::LongStill,
                        severity: LintSeverity::Warning,
                        time: span_start,
                        duration: Some(span_dur),
                        message: format!(
                            "video barely moves for {:.2}s starting at {:.2}s (<0.2% pixels changing; maxStaticGap {:.2}s)",
                            span_dur, span_start, max_static_gap
                        ),
                        items: Vec::new(),
                        rect: None,
                        details,
                    });
                }
            }
        }
    }

    issues.sort_by(|a, b| {
        a.time
            .total_cmp(&b.time)
            .then_with(|| code_order(a.code).cmp(&code_order(b.code)))
            .then_with(|| a.message.cmp(&b.message))
    });

    let error_count = issues
        .iter()
        .filter(|i| i.severity == LintSeverity::Error)
        .count();
    let warning_count = issues
        .iter()
        .filter(|i| i.severity == LintSeverity::Warning)
        .count();

    Ok(TimelineLintReport {
        ok: issues.is_empty(),
        duration,
        fps,
        error_count,
        warning_count,
        issues,
    })
}
