// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Diff-and-apply engine: reconciles a validated [`EditSpec`] against an open
//! `concat_doc::Model` inside a single atomic [`Draft`].

use std::collections::{BTreeMap, BTreeSet};
use std::num::NonZeroU32;
use std::path::Path;

use concat_doc::commands::speed_from_decimal;
use concat_doc::model::ids::known;
use concat_doc::model::{
    Animated, Background, Color, Content, Crop, CutIn, Effect, EffectId, Entry, Frame, Item,
    ItemId, Key, Lane, LaneId, Media, MediaCut, MediaId, Model, OrderKey, Param, Picture, Sequence,
    SequenceId, Sound, Take, TimeMap,
};
use concat_doc::{Document, Draft, Rate, Tick, TickDur, TickLen};
use concat_effects::Catalogue;

use crate::error::{SpecDiagnostic, SpecDiffSummary, SpecError, SpecIdMap};
use crate::spec::{
    AudioSpec, BackgroundSpec, BlendSpec, ClipSpec, CutInSpec, EditSpec, EffectLayerSpec,
    EffectSpec, ItemSpec, KeyPropertySpec, KeyframeSpec, SoundLayerSpec, TakeSpec, TitleSpec,
    TransformSpec, TransitionSpec, VideoSpec, ease_to_doc, parse_color, title_to_doc,
};
use crate::symbols::{SymbolMap, scoped_effect_key};
use crate::validate::{
    seconds_to_len, seconds_to_non_neg_dur, seconds_to_non_neg_tick, seconds_to_tick, validate,
};

/// Pre-validated and media-resolved plan ready to execute inside a [`Draft`].
pub struct PreparedSpec {
    /// Media records indexed by agent media symbol: `(existing_id_if_reused, media)`.
    media: BTreeMap<String, (Option<MediaId>, Media)>,
    /// Non-blocking validation warnings collected during preparation.
    pub warnings: Vec<SpecDiagnostic>,
}

/// Output of applying a [`PreparedSpec`] inside a [`Draft`].
#[derive(Clone, Debug)]
pub struct ApplyOutcome {
    /// Counts of added, updated, and removed entities.
    pub summary: SpecDiffSummary,
    /// Agent symbol -> internal id mapping after the apply.
    pub ids: SpecIdMap,
    /// Non-blocking validation warnings.
    pub warnings: Vec<SpecDiagnostic>,
}

/// Default bin display name for a media file path (matches `concat-host`'s probe).
pub(crate) fn default_media_name(file: &str) -> String {
    Path::new(file)
        .file_name()
        .map(|s| s.to_string_lossy().into_owned())
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| file.to_owned())
}

/// Resolves every media entry in `spec` against `document` (probing any file not
/// already present in the bin via `probe`) and runs full spec validation.
///
/// Fails with [`SpecError::Validation`] containing all probe and schema errors
/// before any mutation occurs.
pub fn prepare<F>(
    document: &Document<Model>,
    spec: &EditSpec,
    catalogue: &Catalogue,
    mut probe: F,
) -> Result<PreparedSpec, SpecError>
where
    F: FnMut(&str) -> Result<Media, String>,
{
    let old_symbols = SymbolMap::load(document.tables());
    let mut probe_errors: Vec<SpecDiagnostic> = Vec::new();
    let mut resolved_media: BTreeMap<String, (Option<MediaId>, Media)> = BTreeMap::new();
    let mut known_media: BTreeMap<String, Media> = BTreeMap::new();
    let mut claimed_ids: BTreeSet<MediaId> = BTreeSet::new();

    // First pass: reuse exact symbol mappings whose path still matches.
    for (sym, media_spec) in &spec.media {
        if sym.trim().is_empty() || media_spec.file.trim().is_empty() {
            continue;
        }
        let resolved_path = media_spec.resolved_path();
        if let Some(id_str) = old_symbols.media.get(sym)
            && let Ok(id) = id_str.parse::<MediaId>()
            && let Some(existing) = document.media.get(id)
            && existing.path == resolved_path
            && claimed_ids.insert(id)
        {
            let mut m = existing.as_ref().clone();
            m.name = media_spec
                .name
                .clone()
                .unwrap_or_else(|| default_media_name(&resolved_path));
            known_media.insert(sym.clone(), m.clone());
            resolved_media.insert(sym.clone(), (Some(id), m));
        }
    }

    // Second pass: adopt existing bin media with identical path, or probe new files.
    for (sym, media_spec) in &spec.media {
        if resolved_media.contains_key(sym)
            || sym.trim().is_empty()
            || media_spec.file.trim().is_empty()
        {
            continue;
        }
        let resolved_path = media_spec.resolved_path();
        if let Some((id, existing)) = document
            .media
            .iter()
            .find(|(id, m)| !claimed_ids.contains(id) && m.path == resolved_path)
        {
            claimed_ids.insert(id);
            let mut m = existing.as_ref().clone();
            m.name = media_spec
                .name
                .clone()
                .unwrap_or_else(|| default_media_name(&resolved_path));
            known_media.insert(sym.clone(), m.clone());
            resolved_media.insert(sym.clone(), (Some(id), m));
            continue;
        }
        match probe(&resolved_path) {
            Ok(mut probed) => {
                probed.path.clone_from(&resolved_path);
                probed.name = media_spec
                    .name
                    .clone()
                    .unwrap_or_else(|| default_media_name(&resolved_path));
                known_media.insert(sym.clone(), probed.clone());
                resolved_media.insert(sym.clone(), (None, probed));
            }
            Err(message) => {
                probe_errors.push(SpecDiagnostic::new(
                    format!("media.{sym}.file"),
                    "media_probe_failed",
                    message,
                ));
            }
        }
    }

    let validation = validate(spec, catalogue, &known_media);
    let mut all_errors = probe_errors;
    all_errors.extend(validation.errors);
    if !all_errors.is_empty() {
        return Err(SpecError::Validation(all_errors));
    }

    Ok(PreparedSpec {
        media: resolved_media,
        warnings: validation.warnings,
    })
}

/// Applies a [`PreparedSpec`] onto `draft` as one atomic diff.
///
/// When the spec already matches the document (including its symbol map), this
/// function makes zero mutations and mints zero ids.
pub fn apply_to_draft(
    draft: &mut Draft<Model>,
    spec: &EditSpec,
    prepared: &PreparedSpec,
) -> Result<ApplyOutcome, SpecError> {
    let seq_id: SequenceId = draft
        .tables()
        .view
        .showing
        .ok_or(SpecError::NoActiveSequence)?;
    let old_symbols = SymbolMap::load(draft.tables());
    let mut new_symbols = SymbolMap::default();
    let mut summary = SpecDiffSummary::default();

    // Track all EffectIds currently used by sequences OTHER than `seq_id` so we never
    // accidentally collide with them.
    let mut used_effect_ids: BTreeSet<EffectId> = BTreeSet::new();
    {
        let tables = draft.tables();
        for (lane_id, lane) in tables.lanes.iter() {
            if lane.sequence == seq_id {
                continue;
            }
            for (item_id, _, _) in tables.items.index().on_lane(lane_id) {
                if let Some(item) = tables.items.get(item_id) {
                    collect_item_effect_ids(item, &mut used_effect_ids);
                }
            }
        }
    }

    // ── 1. Media upsert ──────────────────────────────────────────────────────
    let mut media_sym_to_id: BTreeMap<String, MediaId> = BTreeMap::new();
    let mut kept_media_ids: BTreeSet<MediaId> = BTreeSet::new();
    for (sym, (existing_id, target_media)) in &prepared.media {
        let id = match existing_id {
            Some(id) => {
                let changed = draft
                    .tables()
                    .media
                    .get(*id)
                    .is_none_or(|cur| cur.as_ref() != target_media);
                if changed {
                    draft
                        .tables_mut()
                        .media
                        .replace(*id, target_media.clone())
                        .map_err(|e| SpecError::Commit(e.to_string()))?;
                    summary.media_updated += 1;
                }
                *id
            }
            None => {
                let id: MediaId = draft.mint().map_err(|e| SpecError::Commit(e.to_string()))?;
                draft
                    .tables_mut()
                    .media
                    .insert(id, target_media.clone())
                    .map_err(|e| SpecError::Commit(e.to_string()))?;
                summary.media_added += 1;
                id
            }
        };
        media_sym_to_id.insert(sym.clone(), id);
        kept_media_ids.insert(id);
        new_symbols.media.insert(sym.clone(), id.to_string());
    }

    // ── 2. Snapshot existing lanes and items in `seq_id` ─────────────────────
    let existing_lanes: Vec<(LaneId, Lane)> = draft
        .tables()
        .lanes
        .index()
        .of(seq_id)
        .filter_map(|(lane_id, _)| {
            draft
                .tables()
                .lanes
                .get(lane_id)
                .map(|lane| (lane_id, lane.as_ref().clone()))
        })
        .collect();
    let existing_lane_map: BTreeMap<LaneId, Lane> = existing_lanes.iter().cloned().collect();

    let mut existing_items: BTreeMap<ItemId, Item> = BTreeMap::new();
    for (lane_id, _) in &existing_lanes {
        let item_ids: Vec<ItemId> = draft
            .tables()
            .items
            .index()
            .on_lane(*lane_id)
            .map(|(id, _, _)| id)
            .collect();
        for item_id in item_ids {
            if let Some(item) = draft.tables().items.get(item_id) {
                existing_items.insert(item_id, item.as_ref().clone());
            }
        }
    }

    // ── 3. Resolve track symbol -> LaneId ────────────────────────────────────
    let mut track_lane_ids: Vec<Option<LaneId>> = vec![None; spec.tracks.len()];
    let mut claimed_lanes: BTreeSet<LaneId> = BTreeSet::new();

    // First pass: honour existing symbol mappings.
    for (ti, track) in spec.tracks.iter().enumerate() {
        if let Some(id_str) = old_symbols.tracks.get(&track.id)
            && let Ok(id) = id_str.parse::<LaneId>()
            && existing_lane_map.contains_key(&id)
            && claimed_lanes.insert(id)
        {
            track_lane_ids[ti] = Some(id);
        }
    }

    // Second pass: reuse unclaimed existing lanes (in stack order) for new track symbols
    // so fresh projects don't churn their starter lanes.
    let mut free_lanes = existing_lanes
        .iter()
        .map(|(id, _)| *id)
        .filter(|id| !claimed_lanes.contains(id))
        .collect::<std::collections::VecDeque<_>>();
    for slot in &mut track_lane_ids {
        if slot.is_none()
            && let Some(free) = free_lanes.pop_front()
        {
            claimed_lanes.insert(free);
            *slot = Some(free);
        }
    }

    // Compute strictly-increasing OrderKeys preserving existing anchor keys.
    let target_orders = compute_lane_orders(&track_lane_ids, &existing_lane_map);

    // ── 4. Resolve item symbol -> ItemId ─────────────────────────────────────
    let mut item_ids_by_sym: BTreeMap<String, Option<ItemId>> = BTreeMap::new();
    let mut claimed_items: BTreeSet<ItemId> = BTreeSet::new();
    for track in &spec.tracks {
        for item in &track.items {
            let sym = item.id();
            let resolved = old_symbols
                .items
                .get(sym)
                .and_then(|s| s.parse::<ItemId>().ok())
                .filter(|id| existing_items.contains_key(id) && claimed_items.insert(*id));
            item_ids_by_sym.insert(sym.to_owned(), resolved);
        }
    }

    // ── 5. Remove deleted items first ────────────────────────────────────────
    for &old_item_id in existing_items.keys() {
        if !claimed_items.contains(&old_item_id) {
            draft
                .tables_mut()
                .items
                .remove(old_item_id)
                .map_err(|e| SpecError::Commit(e.to_string()))?;
            summary.items_removed += 1;
        }
    }

    // ── 6. Upsert lanes ──────────────────────────────────────────────────────
    let mut final_lane_ids: Vec<LaneId> = Vec::with_capacity(spec.tracks.len());
    let mut kept_lane_ids: BTreeSet<LaneId> = BTreeSet::new();
    for (ti, track) in spec.tracks.iter().enumerate() {
        let order = target_orders[ti].clone();
        let lane_id = match track_lane_ids[ti] {
            Some(id) => {
                let existing = &existing_lane_map[&id];
                let mut target = existing.clone();
                target.order = order;
                target.visible = track.visible;
                target.muted = track.muted;
                if existing != &target {
                    draft
                        .tables_mut()
                        .lanes
                        .replace(id, target)
                        .map_err(|e| SpecError::Commit(e.to_string()))?;
                    summary.tracks_updated += 1;
                }
                id
            }
            None => {
                let id: LaneId = draft.mint().map_err(|e| SpecError::Commit(e.to_string()))?;
                let mut lane = Lane::new(seq_id, order);
                lane.visible = track.visible;
                lane.muted = track.muted;
                draft
                    .tables_mut()
                    .lanes
                    .insert(id, lane)
                    .map_err(|e| SpecError::Commit(e.to_string()))?;
                summary.tracks_added += 1;
                id
            }
        };
        final_lane_ids.push(lane_id);
        kept_lane_ids.insert(lane_id);
        new_symbols
            .tracks
            .insert(track.id.clone(), lane_id.to_string());
    }

    // ── 7. Upsert items ──────────────────────────────────────────────────────
    for (ti, track) in spec.tracks.iter().enumerate() {
        let lane_id = final_lane_ids[ti];
        for item_spec in &track.items {
            let sym = item_spec.id();
            let existing_item_id = item_ids_by_sym.get(sym).copied().flatten();
            let existing_item = existing_item_id.and_then(|id| existing_items.get(&id));

            let built = build_item(
                draft,
                lane_id,
                item_spec,
                existing_item,
                &media_sym_to_id,
                &old_symbols,
                &mut new_symbols,
                &mut used_effect_ids,
            )?;

            let final_id = match existing_item_id {
                Some(id) => {
                    let unchanged = existing_item.is_some_and(|cur| cur == &built);
                    if !unchanged {
                        draft
                            .tables_mut()
                            .items
                            .replace(id, built)
                            .map_err(|e| SpecError::Commit(e.to_string()))?;
                        summary.items_updated += 1;
                    }
                    id
                }
                None => {
                    let id: ItemId = draft.mint().map_err(|e| SpecError::Commit(e.to_string()))?;
                    draft
                        .tables_mut()
                        .items
                        .insert(id, built)
                        .map_err(|e| SpecError::Commit(e.to_string()))?;
                    summary.items_added += 1;
                    id
                }
            };
            new_symbols
                .items
                .insert(sym.to_owned(), final_id.to_string());
        }
    }

    // ── 8. Remove deleted lanes (now empty) ──────────────────────────────────
    for (old_lane_id, _) in &existing_lanes {
        if !kept_lane_ids.contains(old_lane_id) {
            draft
                .tables_mut()
                .lanes
                .remove(*old_lane_id)
                .map_err(|e| SpecError::Commit(e.to_string()))?;
            summary.tracks_removed += 1;
        }
    }

    // ── 9. Update sequence video settings ────────────────────────────────────
    if let Some(video_spec) = &spec.video {
        let existing_seq = draft
            .tables()
            .sequences
            .get(seq_id)
            .ok_or(SpecError::NoActiveSequence)?
            .as_ref()
            .clone();
        let target_seq = build_sequence(&existing_seq, video_spec, &media_sym_to_id)?;
        if existing_seq != target_seq {
            draft
                .tables_mut()
                .sequences
                .replace(seq_id, target_seq)
                .map_err(|e| SpecError::Commit(e.to_string()))?;
            summary.video_updated = true;
        }
    }

    // ── 10. Prune unreferenced media not in `spec.media` ─────────────────────
    let referenced_media = collect_referenced_media(draft.tables());
    let media_to_remove: Vec<MediaId> = draft
        .tables()
        .media
        .ids()
        .filter(|id| !kept_media_ids.contains(id) && !referenced_media.contains(id))
        .collect();
    for id in media_to_remove {
        draft
            .tables_mut()
            .media
            .remove(id)
            .map_err(|e| SpecError::Commit(e.to_string()))?;
        summary.media_removed += 1;
    }

    // ── 11. Persist symbol map and M4 finish metadata in root residual ───────
    let mut track_roles: BTreeMap<String, agentcut_finish::TrackRole> = BTreeMap::new();
    for track in &spec.tracks {
        if let (Some(role), Some(lane_str)) = (track.role, new_symbols.tracks.get(&track.id)) {
            track_roles.insert(lane_str.clone(), role);
        }
    }
    let residual = &mut draft.tables_mut().residual;
    new_symbols.store(residual);
    crate::symbols::store_seed(residual, spec.seed);
    crate::symbols::store_audio_finish(residual, spec.audio.as_ref());
    crate::symbols::store_track_roles(residual, &track_roles);

    let ids = SpecIdMap {
        sequence: seq_id.to_string(),
        media: new_symbols.media,
        tracks: new_symbols.tracks,
        items: new_symbols.items,
        effects: new_symbols.effects,
    };

    Ok(ApplyOutcome {
        summary,
        ids,
        warnings: prepared.warnings.clone(),
    })
}

fn collect_item_effect_ids(item: &Item, out: &mut BTreeSet<EffectId>) {
    for fx in known(&item.effects).chain(known(&item.filters)) {
        out.insert(fx.id);
    }
    if let Content::Transition(fx) = &item.content {
        out.insert(fx.id);
    }
    if let Some(cut) = &item.cut_in {
        out.insert(cut.effect.id);
    }
}

fn collect_referenced_media(model: &Model) -> BTreeSet<MediaId> {
    let mut used = BTreeSet::new();
    for (_, item) in model.items.iter() {
        for media_id in item.media() {
            used.insert(media_id);
        }
    }
    for (_, seq) in model.sequences.iter() {
        if let Some(id) = seq.background.media() {
            used.insert(id);
        }
    }
    if let Some(concat_doc::model::Cover::Picture { media }) = &model.cover {
        used.insert(*media);
    }
    used
}

/// Computes strictly increasing [`OrderKey`]s for `track_lane_ids`, keeping
/// existing lanes' keys intact whenever their relative order is already increasing.
fn compute_lane_orders(
    track_lane_ids: &[Option<LaneId>],
    existing_lanes: &BTreeMap<LaneId, Lane>,
) -> Vec<OrderKey> {
    let n = track_lane_ids.len();
    if n == 0 {
        return Vec::new();
    }

    // Collect `(track_index, existing_order_key)` for all tracks backed by existing lanes.
    let existing_pts: Vec<(usize, &OrderKey)> = track_lane_ids
        .iter()
        .enumerate()
        .filter_map(|(i, id)| Some((i, &existing_lanes.get(&(*id)?)?.order)))
        .collect();

    // Longest strictly increasing subsequence over `existing_pts` by `OrderKey`.
    let m = existing_pts.len();
    let mut dp = vec![1usize; m];
    let mut prev = vec![None::<usize>; m];
    for i in 0..m {
        for j in 0..i {
            if existing_pts[j].1 < existing_pts[i].1 && dp[j] + 1 > dp[i] {
                dp[i] = dp[j] + 1;
                prev[i] = Some(j);
            }
        }
    }

    let mut anchors: Vec<Option<OrderKey>> = vec![None; n];
    if let Some((mut best_idx, _)) = dp.iter().enumerate().max_by_key(|&(_, len)| *len) {
        let mut chain = Vec::new();
        loop {
            chain.push(best_idx);
            match prev[best_idx] {
                Some(p) => best_idx = p,
                None => break,
            }
        }
        for idx in chain {
            let (track_i, key) = existing_pts[idx];
            anchors[track_i] = Some(key.clone());
        }
    }

    // Fill every non-anchor gap with `OrderKey::between`.
    let mut result: Vec<Option<OrderKey>> = anchors;
    let mut i = 0;
    while i < n {
        if result[i].is_some() {
            i += 1;
            continue;
        }
        let gap_start = i;
        while i < n && result[i].is_none() {
            i += 1;
        }
        let gap_end = i;
        let high = result.get(gap_end).and_then(Option::as_ref).cloned();
        let mut low = gap_start.checked_sub(1).and_then(|p| result[p].clone());
        for slot in &mut result[gap_start..gap_end] {
            let key =
                OrderKey::between(low.as_ref(), high.as_ref()).unwrap_or_else(OrderKey::middle);
            low = Some(key.clone());
            *slot = Some(key);
        }
    }

    result
        .into_iter()
        .map(|k| k.unwrap_or_else(OrderKey::middle))
        .collect()
}

fn build_sequence(
    existing: &Sequence,
    video: &VideoSpec,
    media_ids: &BTreeMap<String, MediaId>,
) -> Result<Sequence, SpecError> {
    let width = NonZeroU32::new(video.width)
        .ok_or_else(|| SpecError::Commit("video width must be > 0".to_owned()))?;
    let height = NonZeroU32::new(video.height)
        .ok_or_else(|| SpecError::Commit("video height must be > 0".to_owned()))?;
    let rate = Rate::new(video.rate_num, video.rate_den)
        .map_err(|e| SpecError::Commit(format!("invalid frame rate: {e}")))?;
    let canvas = match &video.canvas {
        Some(c) => parse_color(c)
            .ok_or_else(|| SpecError::Commit(format!("invalid canvas colour {c:?}")))?,
        None => Color::BLACK,
    };
    let background = match &video.background {
        Some(bg) => background_to_doc(bg, media_ids)?,
        None => Background::None,
    };
    Ok(Sequence {
        name: video.name.clone().unwrap_or_else(|| existing.name.clone()),
        frame: Frame {
            width,
            height,
            rate,
            canvas,
            color: video.color_space.to_doc(),
        },
        background,
        linkage: video.linkage.unwrap_or(true),
        markers: existing.markers.clone(),
        residual: existing.residual.clone(),
    })
}

fn background_to_doc(
    bg: &BackgroundSpec,
    media_ids: &BTreeMap<String, MediaId>,
) -> Result<Background, SpecError> {
    match bg {
        BackgroundSpec::None => Ok(Background::None),
        BackgroundSpec::Blur { amount } => Ok(Background::Blur { amount: *amount }),
        BackgroundSpec::Color { color } => parse_color(color)
            .map(Background::Color)
            .ok_or_else(|| SpecError::Commit(format!("invalid background colour {color:?}"))),
        BackgroundSpec::Image { media } => media_ids
            .get(media)
            .copied()
            .map(Background::Image)
            .ok_or_else(|| SpecError::Commit(format!("unknown media `{media}`"))),
    }
}

#[allow(clippy::too_many_arguments)]
fn build_item(
    draft: &mut Draft<Model>,
    lane: LaneId,
    spec: &ItemSpec,
    existing: Option<&Item>,
    media_ids: &BTreeMap<String, MediaId>,
    old_symbols: &SymbolMap,
    new_symbols: &mut SymbolMap,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<Item, SpecError> {
    let start = seconds_to_non_neg_tick(spec.start())
        .map_err(|e| SpecError::Commit(format!("item start: {e}")))?;
    let len = seconds_to_len(spec.duration())
        .map_err(|e| SpecError::Commit(format!("item duration: {e}")))?;

    match spec {
        ItemSpec::Clip(clip) => build_clip_item(
            draft,
            lane,
            start,
            len,
            clip,
            existing,
            media_ids,
            old_symbols,
            new_symbols,
            used_effect_ids,
        ),
        ItemSpec::Transition(tr) => {
            build_transition_item(draft, lane, start, len, tr, existing, used_effect_ids)
        }
        ItemSpec::Title(title) => build_title_item(
            draft,
            lane,
            start,
            len,
            title,
            existing,
            old_symbols,
            new_symbols,
            used_effect_ids,
        ),
        ItemSpec::EffectLayer(layer) => build_effect_layer_item(
            draft,
            lane,
            start,
            len,
            layer,
            existing,
            old_symbols,
            new_symbols,
            used_effect_ids,
        ),
        ItemSpec::SoundLayer(layer) => build_sound_layer_item(
            draft,
            lane,
            start,
            len,
            layer,
            existing,
            old_symbols,
            new_symbols,
            used_effect_ids,
        ),
    }
}

#[allow(clippy::too_many_arguments)]
fn build_clip_item(
    draft: &mut Draft<Model>,
    lane: LaneId,
    start: Tick,
    len: TickLen,
    clip: &ClipSpec,
    existing: Option<&Item>,
    media_ids: &BTreeMap<String, MediaId>,
    old_symbols: &SymbolMap,
    new_symbols: &mut SymbolMap,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<Item, SpecError> {
    let media_id = *media_ids
        .get(&clip.media)
        .ok_or_else(|| SpecError::Commit(format!("unknown media `{}`", clip.media)))?;
    let src_in = seconds_to_non_neg_tick(clip.source_start)
        .map_err(|e| SpecError::Commit(format!("sourceStart: {e}")))?;
    let speed = speed_from_decimal(clip.speed)
        .ok_or_else(|| SpecError::Commit(format!("invalid speed {}", clip.speed)))?;
    let take = match clip.take {
        TakeSpec::Whole => Take::Whole,
        TakeSpec::Sound => Take::Sound,
    };
    let content = Content::Media(MediaCut {
        media: media_id,
        take,
        stream: clip.stream,
        time: TimeMap::Linear { src_in, speed },
        enhanced: None,
    });

    let mut item = Item::new(lane, start, len, content);
    item.name = clip.name.clone().unwrap_or_default();
    item.picture = build_picture(
        clip.transform.as_ref(),
        clip.opacity,
        clip.blend,
        clip.crop.as_ref(),
        clip.background.as_ref(),
        &clip.keyframes,
        media_ids,
    )?;
    item.sound = build_sound(clip.audio.as_ref(), &clip.keyframes)?;

    let existing_effects: Vec<&Effect> = existing
        .map(|it| known(&it.effects).collect())
        .unwrap_or_default();
    let existing_filters: Vec<&Effect> = existing
        .map(|it| known(&it.filters).collect())
        .unwrap_or_default();
    item.effects = build_effect_chain(
        draft,
        &clip.id,
        &clip.effects,
        &existing_effects,
        old_symbols,
        new_symbols,
        used_effect_ids,
    )?;
    item.filters = build_effect_chain(
        draft,
        &clip.id,
        &clip.filters,
        &existing_filters,
        old_symbols,
        new_symbols,
        used_effect_ids,
    )?;

    if let Some(cut_in) = &clip.cut_in {
        let existing_cut_id = existing
            .and_then(|it| it.cut_in.as_ref())
            .map(|c| c.effect.id);
        item.cut_in = Some(build_cut_in(
            draft,
            cut_in,
            existing_cut_id,
            used_effect_ids,
        )?);
    }

    if let Some(prev) = existing {
        item.residual = prev.residual.clone();
    }

    Ok(item)
}

fn build_transition_item(
    draft: &mut Draft<Model>,
    lane: LaneId,
    start: Tick,
    len: TickLen,
    tr: &TransitionSpec,
    existing: Option<&Item>,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<Item, SpecError> {
    let existing_fx_id = existing.and_then(|it| match &it.content {
        Content::Transition(fx) => Some(fx.id),
        _ => None,
    });
    let fx_id = reuse_or_mint_effect_id(draft, existing_fx_id, used_effect_ids)?;
    let effect = build_effect_from_parts(
        fx_id,
        &tr.package,
        tr.enabled,
        &tr.params,
        &tr.param_keyframes,
    )?;
    let mut item = Item::new(lane, start, len, Content::Transition(effect));
    item.name = tr.name.clone().unwrap_or_default();
    if let Some(prev) = existing {
        item.residual = prev.residual.clone();
    }
    Ok(item)
}

#[allow(clippy::too_many_arguments)]
fn build_title_item(
    draft: &mut Draft<Model>,
    lane: LaneId,
    start: Tick,
    len: TickLen,
    title_spec: &TitleSpec,
    existing: Option<&Item>,
    old_symbols: &SymbolMap,
    new_symbols: &mut SymbolMap,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<Item, SpecError> {
    let title = title_to_doc(title_spec).map_err(SpecError::Commit)?;
    let mut item = Item::new(lane, start, len, Content::Title(title));
    item.name = title_spec.name.clone().unwrap_or_default();
    let empty_media = BTreeMap::new();
    item.picture = build_picture(
        title_spec.transform.as_ref(),
        title_spec.opacity,
        title_spec.blend,
        None,
        None,
        &title_spec.keyframes,
        &empty_media,
    )?;
    let existing_effects: Vec<&Effect> = existing
        .map(|it| known(&it.effects).collect())
        .unwrap_or_default();
    item.effects = build_effect_chain(
        draft,
        &title_spec.id,
        &title_spec.effects,
        &existing_effects,
        old_symbols,
        new_symbols,
        used_effect_ids,
    )?;
    if let Some(prev) = existing {
        item.residual = prev.residual.clone();
    }
    Ok(item)
}

#[allow(clippy::too_many_arguments)]
fn build_effect_layer_item(
    draft: &mut Draft<Model>,
    lane: LaneId,
    start: Tick,
    len: TickLen,
    layer: &EffectLayerSpec,
    existing: Option<&Item>,
    old_symbols: &SymbolMap,
    new_symbols: &mut SymbolMap,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<Item, SpecError> {
    let mut item = Item::new(lane, start, len, Content::Layer);
    item.name = layer.name.clone().unwrap_or_default();
    let empty_media = BTreeMap::new();
    item.picture = build_picture(
        None,
        layer.opacity,
        None,
        None,
        None,
        &layer.keyframes,
        &empty_media,
    )?;
    let existing_effects: Vec<&Effect> = existing
        .map(|it| known(&it.effects).collect())
        .unwrap_or_default();
    item.effects = build_effect_chain(
        draft,
        &layer.id,
        &layer.effects,
        &existing_effects,
        old_symbols,
        new_symbols,
        used_effect_ids,
    )?;
    if let Some(prev) = existing {
        item.residual = prev.residual.clone();
    }
    Ok(item)
}

#[allow(clippy::too_many_arguments)]
fn build_sound_layer_item(
    draft: &mut Draft<Model>,
    lane: LaneId,
    start: Tick,
    len: TickLen,
    layer: &SoundLayerSpec,
    existing: Option<&Item>,
    old_symbols: &SymbolMap,
    new_symbols: &mut SymbolMap,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<Item, SpecError> {
    let mut item = Item::new(lane, start, len, Content::SoundLayer);
    item.name = layer.name.clone().unwrap_or_default();
    let empty_media = BTreeMap::new();
    item.picture = build_picture(
        None,
        layer.opacity,
        None,
        None,
        None,
        &layer.keyframes,
        &empty_media,
    )?;
    item.sound = build_sound(layer.audio.as_ref(), &layer.keyframes)?;
    let existing_filters: Vec<&Effect> = existing
        .map(|it| known(&it.filters).collect())
        .unwrap_or_default();
    item.filters = build_effect_chain(
        draft,
        &layer.id,
        &layer.filters,
        &existing_filters,
        old_symbols,
        new_symbols,
        used_effect_ids,
    )?;
    if let Some(prev) = existing {
        item.residual = prev.residual.clone();
    }
    Ok(item)
}

fn build_picture(
    transform: Option<&TransformSpec>,
    opacity: Option<f64>,
    blend: Option<BlendSpec>,
    crop: Option<&crate::spec::CropSpec>,
    background: Option<&BackgroundSpec>,
    keyframes: &BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
    media_ids: &BTreeMap<String, MediaId>,
) -> Result<Picture, SpecError> {
    let mut pic = Picture::default();
    if let Some(tr) = transform {
        pic.offset_x.value = tr.offset_x;
        pic.offset_y.value = tr.offset_y;
        pic.scale.value = tr.scale;
        pic.rotation.value = tr.rotation;
        pic.stretch_x.value = tr.stretch_x;
        pic.stretch_y.value = tr.stretch_y;
        pic.flip_h = tr.flip_h;
        pic.flip_v = tr.flip_v;
    }
    if let Some(op) = opacity {
        pic.opacity.value = op;
    }
    if let Some(b) = blend {
        pic.blend = b.to_doc();
    }
    if let Some(c) = crop {
        pic.crop = Some(Crop {
            left: c.left,
            top: c.top,
            right: c.right,
            bottom: c.bottom,
        });
    }
    if let Some(bg) = background {
        pic.background = Some(background_to_doc(bg, media_ids)?);
    }
    apply_keyframes_to_animated(&mut pic.offset_x, keyframes.get(&KeyPropertySpec::OffsetX))?;
    apply_keyframes_to_animated(&mut pic.offset_y, keyframes.get(&KeyPropertySpec::OffsetY))?;
    apply_keyframes_to_animated(&mut pic.scale, keyframes.get(&KeyPropertySpec::Scale))?;
    apply_keyframes_to_animated(&mut pic.rotation, keyframes.get(&KeyPropertySpec::Rotation))?;
    apply_keyframes_to_animated(
        &mut pic.stretch_x,
        keyframes.get(&KeyPropertySpec::StretchX),
    )?;
    apply_keyframes_to_animated(
        &mut pic.stretch_y,
        keyframes.get(&KeyPropertySpec::StretchY),
    )?;
    apply_keyframes_to_animated(&mut pic.opacity, keyframes.get(&KeyPropertySpec::Opacity))?;
    Ok(pic)
}

fn build_sound(
    audio: Option<&AudioSpec>,
    keyframes: &BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
) -> Result<Sound, SpecError> {
    let mut sound = Sound::default();
    if let Some(a) = audio {
        sound.volume.value = a.volume;
        sound.fade_in = seconds_to_non_neg_dur(a.fade_in)
            .map_err(|e| SpecError::Commit(format!("fadeIn: {e}")))?;
        sound.fade_out = seconds_to_non_neg_dur(a.fade_out)
            .map_err(|e| SpecError::Commit(format!("fadeOut: {e}")))?;
        sound.muted = a.muted;
        sound.keep_pitch = a.keep_pitch;
    }
    apply_keyframes_to_animated(&mut sound.volume, keyframes.get(&KeyPropertySpec::Volume))?;
    Ok(sound)
}

fn apply_keyframes_to_animated(
    anim: &mut Animated<f64>,
    keys: Option<&Vec<KeyframeSpec>>,
) -> Result<(), SpecError> {
    let Some(keys) = keys else {
        return Ok(());
    };
    anim.keys = keys
        .iter()
        .map(|k| {
            let at = seconds_to_tick(k.at)
                .map_err(|e| SpecError::Commit(format!("keyframe time: {e}")))?;
            Ok(Key {
                at,
                value: k.value,
                ease: ease_to_doc(k.ease),
            })
        })
        .collect::<Result<Vec<_>, SpecError>>()?;
    Ok(())
}

fn build_effect_chain(
    draft: &mut Draft<Model>,
    item_sym: &str,
    specs: &[EffectSpec],
    existing_chain: &[&Effect],
    old_symbols: &SymbolMap,
    new_symbols: &mut SymbolMap,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<Vec<Entry<Effect>>, SpecError> {
    let existing_ids: BTreeSet<EffectId> = existing_chain.iter().map(|e| e.id).collect();
    let mut entries = Vec::with_capacity(specs.len());
    for (idx, fx_spec) in specs.iter().enumerate() {
        // Try symbol mapping first (scoped to this item), then positional reuse.
        let candidate = fx_spec
            .id
            .as_deref()
            .and_then(|sym| old_symbols.effects.get(&scoped_effect_key(item_sym, sym)))
            .and_then(|s| s.parse::<EffectId>().ok())
            .filter(|id| existing_ids.contains(id) && !used_effect_ids.contains(id))
            .or_else(|| {
                existing_chain
                    .get(idx)
                    .map(|e| e.id)
                    .filter(|id| !used_effect_ids.contains(id))
            });
        let fx_id = reuse_or_mint_effect_id(draft, candidate, used_effect_ids)?;
        if let Some(sym) = &fx_spec.id {
            new_symbols
                .effects
                .insert(scoped_effect_key(item_sym, sym), fx_id.to_string());
        }
        let fx = build_effect_from_parts(
            fx_id,
            &fx_spec.package,
            fx_spec.enabled,
            &fx_spec.params,
            &fx_spec.param_keyframes,
        )?;
        entries.push(Entry::Known(fx));
    }
    Ok(entries)
}

fn build_cut_in(
    draft: &mut Draft<Model>,
    cut_in: &CutInSpec,
    existing_fx_id: Option<EffectId>,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<CutIn, SpecError> {
    let fx_id = reuse_or_mint_effect_id(draft, existing_fx_id, used_effect_ids)?;
    let effect = build_effect_from_parts(
        fx_id,
        &cut_in.package,
        cut_in.enabled,
        &cut_in.params,
        &cut_in.param_keyframes,
    )?;
    let len = seconds_to_len(cut_in.duration)
        .map_err(|e| SpecError::Commit(format!("cutIn.duration: {e}")))?;
    Ok(CutIn { effect, len })
}

fn reuse_or_mint_effect_id(
    draft: &mut Draft<Model>,
    candidate: Option<EffectId>,
    used_effect_ids: &mut BTreeSet<EffectId>,
) -> Result<EffectId, SpecError> {
    if let Some(id) = candidate
        && used_effect_ids.insert(id)
    {
        return Ok(id);
    }
    let minted: EffectId = draft.mint().map_err(|e| SpecError::Commit(e.to_string()))?;
    used_effect_ids.insert(minted);
    Ok(minted)
}

fn build_effect_from_parts(
    id: EffectId,
    package: &str,
    enabled: bool,
    params: &BTreeMap<String, f64>,
    param_keyframes: &BTreeMap<String, Vec<KeyframeSpec>>,
) -> Result<Effect, SpecError> {
    let mut fx = Effect::new(id, package);
    fx.enabled = enabled;
    for (k, &v) in params {
        fx.params.insert(k.clone(), Param::fixed(Some(v)));
    }
    for (k, keys) in param_keyframes {
        if keys.is_empty() {
            continue;
        }
        let doc_keys = keys
            .iter()
            .map(|key| {
                let at = seconds_to_tick(key.at)
                    .map_err(|e| SpecError::Commit(format!("param keyframe time: {e}")))?;
                Ok(Key {
                    at,
                    value: key.value,
                    ease: ease_to_doc(key.ease),
                })
            })
            .collect::<Result<Vec<_>, SpecError>>()?;
        let entry = fx
            .params
            .entry(k.clone())
            .or_insert_with(|| Param::fixed(None));
        entry.keys = doc_keys;
    }
    Ok(fx)
}

/// Ensures `TickDur` is imported cleanly when unused on some feature paths.
#[allow(dead_code)]
fn _tick_dur_check(_: TickDur) {}
