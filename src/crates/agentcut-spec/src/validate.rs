// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Validation of declarative [`EditSpec`] documents with exact field-path diagnostics.

use std::collections::{BTreeMap, BTreeSet};

use concat_doc::commands::speed_from_decimal;
use concat_doc::model::{
    FASTEST, Media, MediaKind, SLOWEST, TimeMap, dur_in_range, len_in_range, tick_in_range,
};
use concat_doc::{Rate, Tick, TickDur, TickLen};
use concat_effects::catalogue::INTENSITY;
use concat_effects::{Catalogue, Kind, ParamType};

use crate::error::{SpecDiagnostic, SpecValidation};
use crate::spec::{
    AudioSpec, BackgroundSpec, ClipSpec, CropSpec, CutInSpec, EditSpec, EffectLayerSpec,
    EffectSpec, ItemSpec, KeyPropertySpec, KeyframeSpec, SPEC_VERSION, SoundLayerSpec, TakeSpec,
    TitleSpec, TransformSpec, TransitionSpec, VideoSpec, parse_color,
};

/// Maximum frame dimension accepted by the engine (8K).
pub const MAX_SIDE: u32 = 8192;
/// Maximum frame rate in frames per second accepted by the engine.
pub const MAX_RATE: f64 = 240.0;

/// Expected kind category for an effect package slot.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum EffectSlot {
    /// Picture effects, looks (filters), or generators.
    Visual,
    /// Audio filters.
    Audio,
    /// Two-input transitions.
    Transition,
}

/// Validates `spec` against schema constraints, catalogue definitions, timing and
/// overlap rules, and (when available in `known_media`) media metadata.
///
/// `known_media` maps `spec.media` symbolic keys to probed or existing [`Media`]
/// records. Entries absent from `known_media` skip duration/kind/stream checks
/// (useful for offline structural validation without touching disk).
pub fn validate(
    spec: &EditSpec,
    catalogue: &Catalogue,
    known_media: &BTreeMap<String, Media>,
) -> SpecValidation {
    let mut ctx = Validator {
        spec,
        catalogue,
        known_media,
        errors: Vec::new(),
        warnings: Vec::new(),
        used_media: BTreeSet::new(),
    };
    ctx.run();
    SpecValidation::from_diagnostics(ctx.errors, ctx.warnings)
}

/// Converts a finite non-negative seconds value into a [`Tick`] within `TICK_LIMIT`.
pub(crate) fn seconds_to_non_neg_tick(seconds: f64) -> Result<Tick, &'static str> {
    if !seconds.is_finite() {
        return Err("must be a finite number");
    }
    if seconds < 0.0 {
        return Err("must be >= 0");
    }
    let tick = Tick::from_display_seconds(seconds).ok_or("exceeds engine tick range")?;
    if !tick_in_range(tick) {
        return Err("exceeds engine tick range");
    }
    Ok(tick)
}

/// Converts a finite strictly positive seconds value into a [`TickLen`] within `TICK_LIMIT`.
pub(crate) fn seconds_to_len(seconds: f64) -> Result<TickLen, &'static str> {
    if !seconds.is_finite() {
        return Err("must be a finite number");
    }
    if seconds <= 0.0 {
        return Err("must be > 0");
    }
    let dur = TickDur::from_display_seconds(seconds).ok_or("exceeds engine tick range")?;
    let len = dur.to_len().ok_or("must be at least 1 tick (> 0)")?;
    if !len_in_range(len) {
        return Err("exceeds engine tick range");
    }
    Ok(len)
}

/// Converts a finite non-negative seconds value into a [`TickDur`] within `TICK_LIMIT`.
pub(crate) fn seconds_to_non_neg_dur(seconds: f64) -> Result<TickDur, &'static str> {
    if !seconds.is_finite() {
        return Err("must be a finite number");
    }
    if seconds < 0.0 {
        return Err("must be >= 0");
    }
    let dur = TickDur::from_display_seconds(seconds).ok_or("exceeds engine tick range")?;
    if !dur_in_range(dur) {
        return Err("exceeds engine tick range");
    }
    Ok(dur)
}

/// Converts a finite seconds value (possibly negative, e.g. relative keyframe time)
/// into a [`Tick`] within `TICK_LIMIT`.
pub(crate) fn seconds_to_tick(seconds: f64) -> Result<Tick, &'static str> {
    if !seconds.is_finite() {
        return Err("must be a finite number");
    }
    let tick = Tick::from_display_seconds(seconds).ok_or("exceeds engine tick range")?;
    if !tick_in_range(tick) {
        return Err("exceeds engine tick range");
    }
    Ok(tick)
}

struct Validator<'a> {
    spec: &'a EditSpec,
    catalogue: &'a Catalogue,
    known_media: &'a BTreeMap<String, Media>,
    errors: Vec<SpecDiagnostic>,
    warnings: Vec<SpecDiagnostic>,
    used_media: BTreeSet<String>,
}

impl<'a> Validator<'a> {
    fn error(&mut self, path: impl Into<String>, code: &'static str, message: impl Into<String>) {
        self.errors.push(SpecDiagnostic::new(path, code, message));
    }

    fn warn(&mut self, path: impl Into<String>, code: &'static str, message: impl Into<String>) {
        self.warnings.push(SpecDiagnostic::new(path, code, message));
    }

    fn run(&mut self) {
        if self.spec.version != SPEC_VERSION {
            self.error(
                "version",
                "unsupported_version",
                format!(
                    "unsupported spec version {}; expected {SPEC_VERSION}",
                    self.spec.version
                ),
            );
        }

        self.check_media();

        if let Some(video) = &self.spec.video {
            self.check_video(video);
        }

        self.check_tracks();
        self.check_audio_finish();

        for key in self.spec.media.keys() {
            if !key.trim().is_empty() && !self.used_media.contains(key) {
                self.warn(
                    format!("media.{key}"),
                    "unused_media",
                    format!("media `{key}` is declared in the bin but not referenced by any clip or background"),
                );
            }
        }
    }

    fn check_audio_finish(&mut self) {
        let Some(audio) = &self.spec.audio else {
            return;
        };
        if let Some(norm) = &audio.normalize
            && let Err(msg) = norm.validate()
        {
            self.error("audio.normalize", "out_of_range", msg);
        }
        if let Some(duck) = &audio.ducking {
            if let Err(msg) = duck.validate() {
                self.error("audio.ducking", "out_of_range", msg);
            }
            let track_ids: BTreeSet<&str> =
                self.spec.tracks.iter().map(|t| t.id.as_str()).collect();
            for (i, id) in duck.speech_tracks.iter().enumerate() {
                if !track_ids.contains(id.as_str()) {
                    self.error(
                        format!("audio.ducking.speechTracks[{i}]"),
                        "unknown_track",
                        format!("track `{id}` is not declared in spec.tracks"),
                    );
                }
            }
            for (i, id) in duck.ducked_tracks.iter().enumerate() {
                if !track_ids.contains(id.as_str()) {
                    self.error(
                        format!("audio.ducking.duckedTracks[{i}]"),
                        "unknown_track",
                        format!("track `{id}` is not declared in spec.tracks"),
                    );
                }
                if duck.speech_tracks.contains(id) {
                    self.error(
                        format!("audio.ducking.duckedTracks[{i}]"),
                        "conflicting_track",
                        format!("track `{id}` cannot be in both speechTracks and duckedTracks"),
                    );
                }
            }
            if duck.enabled
                && duck.speech_tracks.is_empty()
                && !self
                    .spec
                    .tracks
                    .iter()
                    .any(|t| t.role == Some(agentcut_finish::TrackRole::Speech))
            {
                self.warn(
                    "audio.ducking",
                    "no_speech_tracks",
                    "ducking is enabled but no track has role \"speech\" or is listed in speechTracks",
                );
            }
        }
    }

    fn check_media(&mut self) {
        for (key, media) in &self.spec.media {
            if key.trim().is_empty() {
                self.error("media", "blank_id", "media key must not be blank");
                continue;
            }
            if media.file.trim().is_empty() {
                self.error(
                    format!("media.{key}.file"),
                    "blank_path",
                    "media file path must not be blank",
                );
            }
            if let Some(name) = &media.name
                && name.trim().is_empty()
            {
                self.error(
                    format!("media.{key}.name"),
                    "blank_name",
                    "media display name must not be blank when provided",
                );
            }
            if let Some(color) = &media.color
                && parse_color(color).is_none()
            {
                self.error(
                    format!("media.{key}.color"),
                    "invalid_color",
                    format!("invalid hex colour {color:?}; expected #rrggbb or #rrggbbaa"),
                );
            }
            if let Some(fps) = media.fps
                && (!fps.is_finite() || fps <= 0.0 || fps > MAX_RATE)
            {
                self.error(
                    format!("media.{key}.fps"),
                    "out_of_range",
                    format!("overlay fps {fps} must be in (0, {MAX_RATE}]"),
                );
            }
            if let Some(size) = media.size
                && (size == 0 || size > MAX_SIDE)
            {
                self.error(
                    format!("media.{key}.size"),
                    "out_of_range",
                    format!("overlay size {size} must be in 1..={MAX_SIDE}"),
                );
            }
        }
    }

    fn check_video(&mut self, video: &VideoSpec) {
        if let Some(name) = &video.name
            && name.trim().is_empty()
        {
            self.error(
                "video.name",
                "blank_name",
                "timeline name must not be blank",
            );
        }
        if video.width == 0 || video.width > MAX_SIDE {
            self.error(
                "video.width",
                "out_of_range",
                format!("width {} must be in 1..={MAX_SIDE}", video.width),
            );
        }
        if video.height == 0 || video.height > MAX_SIDE {
            self.error(
                "video.height",
                "out_of_range",
                format!("height {} must be in 1..={MAX_SIDE}", video.height),
            );
        }
        if video.rate_num == 0 {
            self.error(
                "video.rateNum",
                "out_of_range",
                "frame rate numerator must be > 0",
            );
        }
        if video.rate_den == 0 {
            self.error(
                "video.rateDen",
                "out_of_range",
                "frame rate denominator must be > 0",
            );
        }
        if video.rate_num > 0 && video.rate_den > 0 {
            match Rate::new(video.rate_num, video.rate_den) {
                Ok(_) => {
                    let fps = f64::from(video.rate_num) / f64::from(video.rate_den);
                    if !fps.is_finite() || fps <= 0.0 || fps > MAX_RATE {
                        self.error(
                            "video.rateNum",
                            "out_of_range",
                            format!("frame rate {fps:.3} fps must be in (0, {MAX_RATE}]"),
                        );
                    }
                }
                Err(err) => {
                    self.error("video.rateNum", "invalid_rate", err.to_string());
                }
            }
        }
        if let Some(canvas) = &video.canvas
            && parse_color(canvas).is_none()
        {
            self.error(
                "video.canvas",
                "invalid_color",
                format!("`{canvas}` is not a valid #rrggbb or #rrggbbaa colour"),
            );
        }
        if let Some(bg) = &video.background {
            self.check_background("video.background", bg);
        }
    }

    fn check_background(&mut self, prefix: &str, bg: &BackgroundSpec) {
        match bg {
            BackgroundSpec::None => {}
            BackgroundSpec::Blur { amount } => {
                if !amount.is_finite() || !(0.0..=1.0).contains(amount) {
                    self.error(
                        format!("{prefix}.amount"),
                        "out_of_range",
                        format!("blur amount {amount} must be finite and in 0..=1"),
                    );
                }
            }
            BackgroundSpec::Color { color } => {
                if parse_color(color).is_none() {
                    self.error(
                        format!("{prefix}.color"),
                        "invalid_color",
                        format!("`{color}` is not a valid #rrggbb or #rrggbbaa colour"),
                    );
                }
            }
            BackgroundSpec::Image { media } => {
                if !self.spec.media.contains_key(media) {
                    self.error(
                        format!("{prefix}.media"),
                        "unknown_media",
                        format!("background references unknown media `{media}`"),
                    );
                } else {
                    self.used_media.insert(media.clone());
                    if let Some(info) = self.known_media.get(media)
                        && info.kind != MediaKind::Image
                    {
                        self.error(
                            format!("{prefix}.media"),
                            "wrong_media_kind",
                            format!("background media `{media}` must be a still image"),
                        );
                    }
                }
            }
        }
    }

    fn check_tracks(&mut self) {
        let mut seen_tracks: BTreeMap<String, usize> = BTreeMap::new();
        let mut seen_items: BTreeMap<String, String> = BTreeMap::new();
        // Non-transition spans per track index, used to check transition placement (Rule 38).
        let mut non_transition_spans: Vec<Vec<(Tick, Tick)>> =
            vec![Vec::new(); self.spec.tracks.len()];
        let mut transitions_to_check: Vec<(usize, usize, Tick, Tick)> = Vec::new();

        for (ti, track) in self.spec.tracks.iter().enumerate() {
            let track_path = format!("tracks[{ti}]");
            if track.id.trim().is_empty() {
                self.error(
                    format!("{track_path}.id"),
                    "blank_id",
                    "track id must not be blank",
                );
            } else if let Some(prev) = seen_tracks.insert(track.id.clone(), ti) {
                self.error(
                    format!("{track_path}.id"),
                    "duplicate_id",
                    format!(
                        "duplicate track id `{}` (already declared at tracks[{prev}].id)",
                        track.id
                    ),
                );
            }

            let mut spans: Vec<(Tick, Tick, usize, &str)> = Vec::with_capacity(track.items.len());

            for (ii, item) in track.items.iter().enumerate() {
                let item_path = format!("{track_path}.items[{ii}]");
                let id = item.id();
                if id.trim().is_empty() {
                    self.error(
                        format!("{item_path}.id"),
                        "blank_id",
                        "item id must not be blank",
                    );
                } else if let Some(prev_path) = seen_items.insert(id.to_owned(), item_path.clone())
                {
                    self.error(
                        format!("{item_path}.id"),
                        "duplicate_id",
                        format!("duplicate item id `{id}` (already declared at {prev_path}.id)"),
                    );
                }

                let start_tick = match seconds_to_non_neg_tick(item.start()) {
                    Ok(t) => Some(t),
                    Err(msg) => {
                        self.error(format!("{item_path}.start"), "invalid_time", msg);
                        None
                    }
                };
                let dur_len = match seconds_to_len(item.duration()) {
                    Ok(l) => Some(l),
                    Err(msg) => {
                        self.error(format!("{item_path}.duration"), "invalid_duration", msg);
                        None
                    }
                };

                let span = match (start_tick, dur_len) {
                    (Some(s), Some(l)) => match s.checked_add(l) {
                        Some(end) if tick_in_range(end) => {
                            spans.push((s, end, ii, id));
                            if item.is_transition() {
                                transitions_to_check.push((ti, ii, s, end));
                            } else {
                                non_transition_spans[ti].push((s, end));
                            }
                            Some((s, l))
                        }
                        _ => {
                            self.error(
                                format!("{item_path}.duration"),
                                "out_of_range",
                                "item end time exceeds engine tick range",
                            );
                            None
                        }
                    },
                    _ => None,
                };

                match item {
                    ItemSpec::Clip(clip) => self.check_clip(&item_path, clip, span),
                    ItemSpec::Transition(tr) => self.check_transition(&item_path, tr),
                    ItemSpec::Title(title) => self.check_title(&item_path, title),
                    ItemSpec::EffectLayer(layer) => self.check_effect_layer(&item_path, layer),
                    ItemSpec::SoundLayer(layer) => self.check_sound_layer(&item_path, layer),
                }
            }

            // Rule 21: no two items overlap on the same track (touching is allowed).
            spans.sort_by_key(|&(start, end, idx, _)| (start, end, idx));
            for pair in spans.windows(2) {
                let (s_a, e_a, idx_a, id_a) = pair[0];
                let (s_b, _e_b, idx_b, id_b) = pair[1];
                if s_b < e_a {
                    self.error(
                        format!("{track_path}.items[{idx_b}].start"),
                        "overlap",
                        format!(
                            "item `{id_b}` (starts at {:.3}s) overlaps item `{id_a}` at {track_path}.items[{idx_a}] ({:.3}s..{:.3}s)",
                            s_b.display_seconds(),
                            s_a.display_seconds(),
                            e_a.display_seconds(),
                        ),
                    );
                }
            }
        }

        // Rule 38: every transition item must overlap at least one non-transition item
        // on a lower track.
        for (ti, ii, t_start, t_end) in transitions_to_check {
            let covered = non_transition_spans[..ti].iter().any(|lower| {
                lower
                    .iter()
                    .any(|&(o_start, o_end)| o_start < t_end && t_start < o_end)
            });
            if !covered {
                self.error(
                    format!("tracks[{ti}].items[{ii}]"),
                    "transition_over_nothing",
                    "transition must overlap at least one non-transition item on a lower track",
                );
            }
        }
    }

    fn check_clip(&mut self, prefix: &str, clip: &ClipSpec, span: Option<(Tick, TickLen)>) {
        if !self.spec.media.contains_key(&clip.media) {
            self.error(
                format!("{prefix}.media"),
                "unknown_media",
                format!("clip references unknown media `{}`", clip.media),
            );
        } else {
            self.used_media.insert(clip.media.clone());
        }

        let src_in = match seconds_to_non_neg_tick(clip.source_start) {
            Ok(t) => Some(t),
            Err(msg) => {
                self.error(format!("{prefix}.sourceStart"), "invalid_time", msg);
                None
            }
        };

        let speed_ok = if !clip.speed.is_finite() {
            self.error(
                format!("{prefix}.speed"),
                "not_finite",
                "speed must be a finite number",
            );
            None
        } else {
            let abs = clip.speed.abs();
            if !(SLOWEST.display()..=FASTEST.display()).contains(&abs) {
                self.error(
                    format!("{prefix}.speed"),
                    "out_of_range",
                    format!(
                        "speed {} magnitude must be within {}..={}",
                        clip.speed,
                        SLOWEST.display(),
                        FASTEST.display()
                    ),
                );
                None
            } else {
                speed_from_decimal(clip.speed)
            }
        };

        if let Some(media) = self.known_media.get(&clip.media) {
            if clip.take == TakeSpec::Sound && media.kind.can_sound() == Some(false) {
                self.error(
                    format!("{prefix}.take"),
                    "wrong_media_kind",
                    format!("cannot take sound from still image media `{}`", clip.media),
                );
            }
            if let Some(stream) = clip.stream
                && !media.streams.is_empty()
                && !media.streams.iter().any(|s| s.index == stream)
            {
                self.error(
                    format!("{prefix}.stream"),
                    "unknown_stream",
                    format!(
                        "media `{}` does not have audio stream index {stream}",
                        clip.media
                    ),
                );
            }
            if media.kind != MediaKind::Image
                && let (Some(src_in), Some(speed), Some((_, len))) = (src_in, speed_ok, span)
            {
                let map = TimeMap::Linear { src_in, speed };
                match (map.source_at(Tick::ZERO), map.source_at(Tick::ZERO + len)) {
                    (Some(a), Some(b)) if tick_in_range(a) && tick_in_range(b) => {
                        let low = a.min(b);
                        let high = a.max(b);
                        if low < Tick::ZERO {
                            self.error(
                                format!("{prefix}.sourceStart"),
                                "window_past_source",
                                format!("clip window starts before 0s in media `{}`", clip.media),
                            );
                        } else if let Some(media_len) = media.length
                            && high > Tick::ZERO + media_len
                        {
                            self.error(
                                format!("{prefix}.duration"),
                                "window_past_source",
                                format!(
                                    "clip reads up to {:.3}s of media `{}`, which is only {:.3}s long",
                                    high.display_seconds(),
                                    clip.media,
                                    media_len.dur().display_seconds(),
                                ),
                            );
                        }
                    }
                    _ => {
                        self.error(
                            format!("{prefix}.duration"),
                            "out_of_range",
                            "clip source window exceeds engine tick range",
                        );
                    }
                }
            }
        }

        if let Some(tr) = &clip.transform {
            self.check_transform(&format!("{prefix}.transform"), tr);
        }
        if let Some(op) = clip.opacity {
            self.check_unit(&format!("{prefix}.opacity"), op);
        }
        if let Some(crop) = &clip.crop {
            self.check_crop(&format!("{prefix}.crop"), crop);
        }
        if let Some(bg) = &clip.background {
            self.check_background(&format!("{prefix}.background"), bg);
        }
        if let Some(audio) = &clip.audio {
            self.check_audio(&format!("{prefix}.audio"), audio);
        }
        self.check_effects_chain(
            &format!("{prefix}.effects"),
            &clip.effects,
            EffectSlot::Visual,
        );
        self.check_effects_chain(
            &format!("{prefix}.filters"),
            &clip.filters,
            EffectSlot::Audio,
        );
        if let Some(cut_in) = &clip.cut_in {
            self.check_cut_in(&format!("{prefix}.cutIn"), cut_in);
        }
        self.check_keyframes(&format!("{prefix}.keyframes"), &clip.keyframes);
    }

    fn check_transition(&mut self, prefix: &str, tr: &TransitionSpec) {
        self.check_effect_fields(
            prefix,
            &tr.package,
            &tr.params,
            &tr.param_keyframes,
            EffectSlot::Transition,
        );
    }

    fn check_cut_in(&mut self, prefix: &str, cut_in: &CutInSpec) {
        if let Err(msg) = seconds_to_len(cut_in.duration) {
            self.error(format!("{prefix}.duration"), "invalid_duration", msg);
        }
        self.check_effect_fields(
            prefix,
            &cut_in.package,
            &cut_in.params,
            &cut_in.param_keyframes,
            EffectSlot::Transition,
        );
    }

    fn check_title(&mut self, prefix: &str, title: &TitleSpec) {
        if let Some(size) = title.font_size
            && (!size.is_finite() || size <= 0.0)
        {
            self.error(
                format!("{prefix}.fontSize"),
                "out_of_range",
                format!("fontSize {size} must be finite and > 0"),
            );
        }
        if let Some(weight) = title.font_weight
            && (!weight.is_finite() || !(100.0..=900.0).contains(&weight))
        {
            self.error(
                format!("{prefix}.fontWeight"),
                "out_of_range",
                format!("fontWeight {weight} must be in 100..=900"),
            );
        }
        if let Some(color) = &title.color
            && parse_color(color).is_none()
        {
            self.error(
                format!("{prefix}.color"),
                "invalid_color",
                format!("`{color}` is not a valid #rrggbb or #rrggbbaa colour"),
            );
        }
        if let Some(op) = title.text_opacity {
            self.check_unit(&format!("{prefix}.textOpacity"), op);
        }
        if let Some(lh) = title.line_height
            && (!lh.is_finite() || lh < 0.5)
        {
            self.error(
                format!("{prefix}.lineHeight"),
                "out_of_range",
                format!("lineHeight {lh} must be >= 0.5"),
            );
        }
        if let Some(tracking) = title.tracking
            && !tracking.is_finite()
        {
            self.error(
                format!("{prefix}.tracking"),
                "not_finite",
                "tracking must be finite",
            );
        }
        for (field, val) in [
            ("maxWidth", title.max_width),
            ("maxHeight", title.max_height),
            ("strokeWidth", title.stroke_width),
            ("platePaddingX", title.plate_padding_x),
            ("platePaddingY", title.plate_padding_y),
            ("plateRadius", title.plate_radius),
        ] {
            if let Some(v) = val
                && (!v.is_finite() || v < 0.0)
            {
                self.error(
                    format!("{prefix}.{field}"),
                    "out_of_range",
                    format!("{field} {v} must be finite and >= 0"),
                );
            }
        }
        if let Some(color) = &title.stroke_color
            && parse_color(color).is_none()
        {
            self.error(
                format!("{prefix}.strokeColor"),
                "invalid_color",
                format!("`{color}` is not a valid #rrggbb or #rrggbbaa colour"),
            );
        }
        if let Some(plate) = &title.plate
            && parse_color(plate).is_none()
        {
            self.error(
                format!("{prefix}.plate"),
                "invalid_color",
                format!("`{plate}` is not a valid #rrggbb or #rrggbbaa colour"),
            );
        }

        // Rule 39: runs must be non-empty, within text length, in order and non-overlapping.
        let char_count = title.text.chars().count() as u32;
        let mut prev_end: u32 = 0;
        for (ri, run) in title.runs.iter().enumerate() {
            let run_path = format!("{prefix}.runs[{ri}]");
            if run.start >= run.end || run.end > char_count {
                self.error(
                    &run_path,
                    "invalid_text_run",
                    format!(
                        "run {}..{} must satisfy start < end <= {char_count}",
                        run.start, run.end
                    ),
                );
            } else if run.start < prev_end {
                self.error(
                    &run_path,
                    "overlapping_text_run",
                    format!(
                        "run {}..{} overlaps or precedes earlier run ending at {prev_end}",
                        run.start, run.end
                    ),
                );
            }
            prev_end = prev_end.max(run.end);
            if let Some(c) = &run.color
                && parse_color(c).is_none()
            {
                self.error(
                    format!("{run_path}.color"),
                    "invalid_color",
                    format!("`{c}` is not a valid #rrggbb or #rrggbbaa colour"),
                );
            }
            if let Some(c) = &run.stroke_color
                && parse_color(c).is_none()
            {
                self.error(
                    format!("{run_path}.strokeColor"),
                    "invalid_color",
                    format!("`{c}` is not a valid #rrggbb or #rrggbbaa colour"),
                );
            }
            if let Some(scale) = run.font_scale
                && (!scale.is_finite() || !(0.1..=10.0).contains(&scale))
            {
                self.error(
                    format!("{run_path}.fontScale"),
                    "out_of_range",
                    format!("fontScale {scale} must be in 0.1..=10.0"),
                );
            }
            if let Some(weight) = run.font_weight
                && (!weight.is_finite() || !(100.0..=900.0).contains(&weight))
            {
                self.error(
                    format!("{run_path}.fontWeight"),
                    "out_of_range",
                    format!("fontWeight {weight} must be in 100..=900"),
                );
            }
        }

        if let Some(tr) = &title.transform {
            self.check_transform(&format!("{prefix}.transform"), tr);
        }
        if let Some(op) = title.opacity {
            self.check_unit(&format!("{prefix}.opacity"), op);
        }
        self.check_effects_chain(
            &format!("{prefix}.effects"),
            &title.effects,
            EffectSlot::Visual,
        );
        self.check_keyframes(&format!("{prefix}.keyframes"), &title.keyframes);
    }

    fn check_effect_layer(&mut self, prefix: &str, layer: &EffectLayerSpec) {
        if let Some(op) = layer.opacity {
            self.check_unit(&format!("{prefix}.opacity"), op);
        }
        self.check_effects_chain(
            &format!("{prefix}.effects"),
            &layer.effects,
            EffectSlot::Visual,
        );
        self.check_keyframes(&format!("{prefix}.keyframes"), &layer.keyframes);
    }

    fn check_sound_layer(&mut self, prefix: &str, layer: &SoundLayerSpec) {
        if let Some(op) = layer.opacity {
            self.check_unit(&format!("{prefix}.opacity"), op);
        }
        if let Some(audio) = &layer.audio {
            self.check_audio(&format!("{prefix}.audio"), audio);
        }
        self.check_effects_chain(
            &format!("{prefix}.filters"),
            &layer.filters,
            EffectSlot::Audio,
        );
        self.check_keyframes(&format!("{prefix}.keyframes"), &layer.keyframes);
    }

    fn check_transform(&mut self, prefix: &str, tr: &TransformSpec) {
        for (field, val) in [
            ("offsetX", tr.offset_x),
            ("offsetY", tr.offset_y),
            ("rotation", tr.rotation),
        ] {
            if !val.is_finite() {
                self.error(
                    format!("{prefix}.{field}"),
                    "not_finite",
                    format!("{field} must be finite"),
                );
            }
        }
        for (field, val) in [
            ("scale", tr.scale),
            ("stretchX", tr.stretch_x),
            ("stretchY", tr.stretch_y),
        ] {
            if !val.is_finite() || val <= 0.0 {
                self.error(
                    format!("{prefix}.{field}"),
                    "out_of_range",
                    format!("{field} {val} must be finite and > 0"),
                );
            }
        }
    }

    fn check_crop(&mut self, prefix: &str, crop: &CropSpec) {
        let mut all_valid = true;
        for (field, val) in [
            ("left", crop.left),
            ("top", crop.top),
            ("right", crop.right),
            ("bottom", crop.bottom),
        ] {
            if !val.is_finite() || !(0.0..1.0).contains(&val) {
                self.error(
                    format!("{prefix}.{field}"),
                    "out_of_range",
                    format!("crop {field} {val} must be finite and in [0, 1)"),
                );
                all_valid = false;
            }
        }
        if all_valid {
            if crop.left + crop.right >= 1.0 {
                self.error(
                    prefix,
                    "out_of_range",
                    format!(
                        "crop left + right ({:.3}) must be < 1.0",
                        crop.left + crop.right
                    ),
                );
            }
            if crop.top + crop.bottom >= 1.0 {
                self.error(
                    prefix,
                    "out_of_range",
                    format!(
                        "crop top + bottom ({:.3}) must be < 1.0",
                        crop.top + crop.bottom
                    ),
                );
            }
        }
    }

    fn check_audio(&mut self, prefix: &str, audio: &AudioSpec) {
        if !audio.volume.is_finite() || audio.volume < 0.0 {
            self.error(
                format!("{prefix}.volume"),
                "out_of_range",
                format!("volume {} must be finite and >= 0", audio.volume),
            );
        }
        if let Err(msg) = seconds_to_non_neg_dur(audio.fade_in) {
            self.error(format!("{prefix}.fadeIn"), "invalid_duration", msg);
        }
        if let Err(msg) = seconds_to_non_neg_dur(audio.fade_out) {
            self.error(format!("{prefix}.fadeOut"), "invalid_duration", msg);
        }
    }

    fn check_unit(&mut self, path: &str, value: f64) {
        if !value.is_finite() || !(0.0..=1.0).contains(&value) {
            self.error(
                path,
                "out_of_range",
                format!("value {value} must be finite and in 0..=1"),
            );
        }
    }

    fn check_effects_chain(&mut self, prefix: &str, chain: &[EffectSpec], slot: EffectSlot) {
        let mut seen_ids: BTreeSet<&str> = BTreeSet::new();
        for (ei, effect) in chain.iter().enumerate() {
            let ep = format!("{prefix}[{ei}]");
            if let Some(id) = &effect.id {
                if id.trim().is_empty() {
                    self.error(
                        format!("{ep}.id"),
                        "blank_id",
                        "effect id must not be blank when provided",
                    );
                } else if id.contains('/') {
                    self.error(
                        format!("{ep}.id"),
                        "invalid_id",
                        "effect id must not contain `/`",
                    );
                } else if !seen_ids.insert(id.as_str()) {
                    self.error(
                        format!("{ep}.id"),
                        "duplicate_id",
                        format!("duplicate effect id `{id}` within chain"),
                    );
                }
            }
            self.check_effect_fields(
                &ep,
                &effect.package,
                &effect.params,
                &effect.param_keyframes,
                slot,
            );
        }
    }

    fn check_effect_fields(
        &mut self,
        prefix: &str,
        package_id: &str,
        params: &BTreeMap<String, f64>,
        param_keyframes: &BTreeMap<String, Vec<KeyframeSpec>>,
        slot: EffectSlot,
    ) {
        if package_id.trim().is_empty() {
            self.error(
                format!("{prefix}.package"),
                "blank_package",
                "effect package id must not be blank",
            );
            return;
        }
        let Some(package) = self.catalogue.get(package_id) else {
            self.error(
                format!("{prefix}.package"),
                "unknown_package",
                format!("effect package `{package_id}` is not in the catalogue"),
            );
            return;
        };
        let kind = package.kind();
        let kind_ok = match slot {
            EffectSlot::Visual => kind.is_visual() && kind != Kind::Transition,
            EffectSlot::Audio => kind == Kind::Audio,
            EffectSlot::Transition => kind == Kind::Transition,
        };
        if !kind_ok {
            let expected = match slot {
                EffectSlot::Visual => "effect, filter, or generator",
                EffectSlot::Audio => "audio",
                EffectSlot::Transition => "transition",
            };
            self.error(
                format!("{prefix}.package"),
                "wrong_package_kind",
                format!("package `{package_id}` is kind `{kind:?}`, expected {expected}"),
            );
        }

        let is_filter = kind == Kind::Filter;
        for (key, &val) in params {
            let path = format!("{prefix}.params.{key}");
            self.check_package_param_value(&path, package, is_filter, key, val);
        }
        for (key, keys) in param_keyframes {
            let base = format!("{prefix}.paramKeyframes.{key}");
            if key.trim().is_empty() {
                self.error(&base, "blank_param", "parameter key must not be blank");
                continue;
            }
            let known = package.manifest.owner(key).is_some() || (is_filter && key == INTENSITY);
            if !known {
                self.error(
                    &base,
                    "unknown_param",
                    format!("`{key}` is not a parameter of `{package_id}`"),
                );
                continue;
            }
            self.check_keyframe_series(&base, keys, |v, p, val| {
                v.check_package_param_value(p, package, is_filter, key, val);
            });
        }
    }

    fn check_package_param_value(
        &mut self,
        path: &str,
        package: &concat_effects::Package,
        is_filter: bool,
        key: &str,
        val: f64,
    ) {
        if key.trim().is_empty() {
            self.error(path, "blank_param", "parameter key must not be blank");
            return;
        }
        if !val.is_finite() {
            self.error(
                path,
                "not_finite",
                format!("parameter `{key}` must be finite"),
            );
            return;
        }
        if is_filter && key == INTENSITY {
            if !(0.0..=100.0).contains(&val) {
                self.error(
                    path,
                    "out_of_range",
                    format!("filter intensity {val} must be in 0..=100"),
                );
            }
            return;
        }
        let Some(param) = package.manifest.owner(key) else {
            self.error(
                path,
                "unknown_param",
                format!("`{key}` is not a parameter of `{}`", package.id()),
            );
            return;
        };
        match param.kind {
            ParamType::Float | ParamType::Int | ParamType::Bool => {
                if !(param.min..=param.max).contains(&val) {
                    self.error(
                        path,
                        "out_of_range",
                        format!(
                            "parameter `{key}` value {val} must be in {}..={}",
                            param.min, param.max
                        ),
                    );
                }
            }
            ParamType::Enum => {
                if !param.values.is_empty() && !param.values.contains(&val) {
                    self.error(
                        path,
                        "out_of_range",
                        format!(
                            "parameter `{key}` value {val} is not among allowed values {:?}",
                            param.values
                        ),
                    );
                }
            }
            ParamType::Point | ParamType::Curve => {
                if !(0.0..=1.0).contains(&val) {
                    self.error(
                        path,
                        "out_of_range",
                        format!("parameter `{key}` value {val} must be in 0..=1"),
                    );
                }
            }
            ParamType::Wheel => {
                if !(-1.0..=1.0).contains(&val) {
                    self.error(
                        path,
                        "out_of_range",
                        format!("parameter `{key}` value {val} must be in -1..=1"),
                    );
                }
            }
            ParamType::Color => {}
        }
    }

    fn check_keyframes(
        &mut self,
        prefix: &str,
        keyframes: &BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
    ) {
        for (&prop, keys) in keyframes {
            let prop_name = match prop {
                KeyPropertySpec::OffsetX => "offsetX",
                KeyPropertySpec::OffsetY => "offsetY",
                KeyPropertySpec::Scale => "scale",
                KeyPropertySpec::Rotation => "rotation",
                KeyPropertySpec::StretchX => "stretchX",
                KeyPropertySpec::StretchY => "stretchY",
                KeyPropertySpec::Opacity => "opacity",
                KeyPropertySpec::Volume => "volume",
            };
            let base = format!("{prefix}.{prop_name}");
            self.check_keyframe_series(&base, keys, |v, p, val| match prop {
                KeyPropertySpec::OffsetX | KeyPropertySpec::OffsetY | KeyPropertySpec::Rotation => {
                    if !val.is_finite() {
                        v.error(p, "not_finite", "keyframe value must be finite");
                    }
                }
                KeyPropertySpec::Scale | KeyPropertySpec::StretchX | KeyPropertySpec::StretchY => {
                    if !val.is_finite() || val <= 0.0 {
                        v.error(p, "out_of_range", format!("value {val} must be > 0"));
                    }
                }
                KeyPropertySpec::Opacity => v.check_unit(p, val),
                KeyPropertySpec::Volume => {
                    if !val.is_finite() || val < 0.0 {
                        v.error(p, "out_of_range", format!("value {val} must be >= 0"));
                    }
                }
            });
        }
    }

    fn check_keyframe_series(
        &mut self,
        base: &str,
        keys: &[KeyframeSpec],
        check_val: impl Fn(&mut Self, &str, f64),
    ) {
        let mut prev_tick: Option<Tick> = None;
        for (ki, key) in keys.iter().enumerate() {
            let kp = format!("{base}[{ki}]");
            match seconds_to_tick(key.at) {
                Ok(t) => {
                    if let Some(prev) = prev_tick
                        && t <= prev
                    {
                        self.error(
                            format!("{kp}.at"),
                            "keys_out_of_order",
                            format!(
                                "keyframe time {:.4}s must be strictly greater than previous {:.4}s",
                                key.at,
                                prev.display_seconds()
                            ),
                        );
                    }
                    prev_tick = Some(t);
                }
                Err(msg) => {
                    self.error(format!("{kp}.at"), "invalid_time", msg);
                }
            }
            check_val(self, &format!("{kp}.value"), key.value);
            if let Some([x1, y1, x2, y2]) = key.ease {
                let finite = [x1, y1, x2, y2].iter().all(|n| n.is_finite());
                if !finite || !(0.0..=1.0).contains(&x1) || !(0.0..=1.0).contains(&x2) {
                    self.error(
                        format!("{kp}.ease"),
                        "invalid_ease",
                        "easing [x1, y1, x2, y2] must be finite with x1 and x2 in 0..=1",
                    );
                }
            }
        }
    }
}
