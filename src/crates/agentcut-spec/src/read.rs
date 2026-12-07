// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Reads a `concat_doc::Model` back into a canonical declarative [`EditSpec`].

use std::collections::BTreeMap;

use concat_doc::model::ids::known;
use concat_doc::model::{
    Animated, Background, Blend, Color, Content, Effect, Item, Model, Picture, Sound, Take,
    TimeMap, Title,
};
use concat_doc::{Document, Tick};

use crate::apply::default_media_name;
use crate::error::SpecError;
use crate::spec::{
    AudioSpec, BackgroundSpec, BlendSpec, ClipSpec, ColorSpaceSpec, CropSpec, CutInSpec, EditSpec,
    EffectLayerSpec, EffectSpec, ItemSpec, KeyPropertySpec, KeyframeSpec, MediaSpec, SPEC_VERSION,
    SoundLayerSpec, TakeSpec, TextAlignSpec, TextCaseSpec, TextRunSpec, TitleSpec, TrackSpec,
    TransformSpec, TransitionSpec, VideoSpec, ease_from_doc, format_color,
};
use crate::symbols::SymbolMap;

/// Reads the active sequence of `document` into an [`EditSpec`].
///
/// Preserves agent-authored symbols from the document's symbol map and falls
/// back to deterministic Concat ids (`m1`, `t1`, `c1`, ...) for unmapped rows.
pub fn read_spec(document: &Document<Model>) -> Result<EditSpec, SpecError> {
    let model = document.tables();
    let seq_id = model.view.showing.ok_or(SpecError::NoActiveSequence)?;
    let seq = model
        .sequences
        .get(seq_id)
        .ok_or(SpecError::NoActiveSequence)?;

    let symbols = SymbolMap::load(model);
    let track_roles = crate::symbols::load_track_roles(model);
    let rev_media = symbols.reverse_media();
    let rev_tracks = symbols.reverse_tracks();
    let rev_items = symbols.reverse_items();
    let rev_effects = symbols.reverse_effects();

    // Build media bin map and lookup (`MediaId -> symbol`).
    let mut media_spec_map: BTreeMap<String, MediaSpec> = BTreeMap::new();
    let mut media_id_to_sym: BTreeMap<concat_doc::model::MediaId, String> = BTreeMap::new();
    for (media_id, media) in model.media.iter() {
        let id_str = media_id.to_string();
        let sym = rev_media.get(&id_str).cloned().unwrap_or(id_str);
        let default_name = default_media_name(&media.path);
        let name = if media.name == default_name || media.name.is_empty() {
            None
        } else {
            Some(media.name.clone())
        };
        media_id_to_sym.insert(media_id, sym.clone());
        media_spec_map.insert(
            sym,
            MediaSpec {
                file: media.path.clone(),
                name,
            },
        );
    }

    let video = VideoSpec {
        name: Some(seq.name.clone()),
        width: seq.frame.width.get(),
        height: seq.frame.height.get(),
        rate_num: seq.frame.rate.num(),
        rate_den: seq.frame.rate.den(),
        color_space: ColorSpaceSpec::from_doc(&seq.frame.color),
        canvas: if seq.frame.canvas == Color::BLACK {
            None
        } else {
            Some(format_color(seq.frame.canvas))
        },
        background: background_from_doc(&seq.background, &media_id_to_sym)?,
        linkage: if seq.linkage { None } else { Some(false) },
    };

    // Tracks in bottom-to-top stack order.
    let mut tracks = Vec::new();
    for (lane_id, _) in model.lanes.index().of(seq_id) {
        let Some(lane) = model.lanes.get(lane_id) else {
            continue;
        };
        let lane_str = lane_id.to_string();
        let role = track_roles.get(&lane_str).copied();
        let track_sym = rev_tracks.get(&lane_str).cloned().unwrap_or(lane_str);

        let mut items = Vec::new();
        for (item_id, _, _) in model.items.index().on_lane(lane_id) {
            let Some(item) = model.items.get(item_id) else {
                continue;
            };
            let item_str = item_id.to_string();
            let item_sym = rev_items.get(&item_str).cloned().unwrap_or(item_str);
            items.push(item_from_doc(
                &item_sym,
                item,
                &media_id_to_sym,
                &rev_effects,
            )?);
        }

        tracks.push(TrackSpec {
            id: track_sym,
            role,
            visible: lane.visible,
            muted: lane.muted,
            items,
        });
    }

    Ok(EditSpec {
        version: SPEC_VERSION,
        video: Some(video),
        media: media_spec_map,
        tracks,
        seed: crate::symbols::load_seed(model),
        audio: crate::symbols::load_audio_finish(model),
    })
}

fn background_from_doc(
    bg: &Background,
    media_id_to_sym: &BTreeMap<concat_doc::model::MediaId, String>,
) -> Result<Option<BackgroundSpec>, SpecError> {
    match bg {
        Background::None => Ok(None),
        Background::Blur { amount } => Ok(Some(BackgroundSpec::Blur { amount: *amount })),
        Background::Color(c) => Ok(Some(BackgroundSpec::Color {
            color: format_color(*c),
        })),
        Background::Image(media_id) => {
            let sym = media_id_to_sym
                .get(media_id)
                .cloned()
                .unwrap_or_else(|| media_id.to_string());
            Ok(Some(BackgroundSpec::Image { media: sym }))
        }
        Background::Unknown(raw) => Err(SpecError::Unsupported {
            path: "background".to_owned(),
            message: format!("unknown background variant `{}`", raw.as_str()),
        }),
    }
}

fn item_from_doc(
    sym: &str,
    item: &Item,
    media_id_to_sym: &BTreeMap<concat_doc::model::MediaId, String>,
    rev_effects: &BTreeMap<String, String>,
) -> Result<ItemSpec, SpecError> {
    let start = item.start.display_seconds();
    let duration = item.len.dur().display_seconds();
    let name = if item.name.is_empty() {
        None
    } else {
        Some(item.name.clone())
    };
    let offset = item.offset;

    match &item.content {
        Content::Media(cut) => {
            let media_sym = media_id_to_sym
                .get(&cut.media)
                .cloned()
                .unwrap_or_else(|| cut.media.to_string());
            let take = match cut.take {
                Take::Whole => TakeSpec::Whole,
                Take::Sound => TakeSpec::Sound,
                Take::Unknown(ref raw) => {
                    return Err(SpecError::Unsupported {
                        path: format!("item `{sym}`.take"),
                        message: format!("unknown media take `{}`", raw.as_str()),
                    });
                }
            };
            let (source_start, speed) = match &cut.time {
                TimeMap::Linear { src_in: _, speed } => {
                    let src_at_offset = cut.time.source_at(offset).unwrap_or(Tick::ZERO);
                    (src_at_offset.display_seconds(), speed.display())
                }
                TimeMap::Keyed { .. } => {
                    return Err(SpecError::Unsupported {
                        path: format!("item `{sym}`.speed"),
                        message: "keyed speed ramps are not yet supported in EditSpec v1"
                            .to_owned(),
                    });
                }
                TimeMap::Unknown(raw) => {
                    return Err(SpecError::Unsupported {
                        path: format!("item `{sym}`.speed"),
                        message: format!("unknown time map `{}`", raw.as_str()),
                    });
                }
            };
            let mut keyframes = BTreeMap::new();
            let (transform, opacity, blend, crop, background) =
                picture_from_doc(&item.picture, offset, media_id_to_sym, &mut keyframes)?;
            let audio = sound_from_doc(&item.sound, offset, &mut keyframes);
            let effects = effects_from_doc(&item.effects, offset, rev_effects);
            let filters = effects_from_doc(&item.filters, offset, rev_effects);
            let cut_in = item.cut_in.as_ref().map(|c| CutInSpec {
                package: c.effect.package.clone(),
                duration: c.len.dur().display_seconds(),
                enabled: c.effect.enabled,
                params: effect_params_from_doc(&c.effect),
                param_keyframes: effect_param_keys_from_doc(&c.effect, offset),
            });
            Ok(ItemSpec::Clip(ClipSpec {
                id: sym.to_owned(),
                name,
                media: media_sym,
                take,
                stream: cut.stream,
                start,
                duration,
                source_start,
                speed,
                transform,
                opacity,
                blend,
                crop,
                background,
                audio,
                effects,
                filters,
                cut_in,
                keyframes,
            }))
        }
        Content::Transition(fx) => Ok(ItemSpec::Transition(TransitionSpec {
            id: sym.to_owned(),
            name,
            start,
            duration,
            package: fx.package.clone(),
            enabled: fx.enabled,
            params: effect_params_from_doc(fx),
            param_keyframes: effect_param_keys_from_doc(fx, offset),
        })),
        Content::Title(title) => {
            let mut keyframes = BTreeMap::new();
            let (transform, opacity, blend, _, _) =
                picture_from_doc(&item.picture, offset, media_id_to_sym, &mut keyframes)?;
            let effects = effects_from_doc(&item.effects, offset, rev_effects);
            Ok(ItemSpec::Title(title_from_doc(
                sym, name, start, duration, title, transform, opacity, blend, effects, keyframes,
            )))
        }
        Content::Layer => {
            let mut keyframes = BTreeMap::new();
            let (_, opacity, _, _, _) =
                picture_from_doc(&item.picture, offset, media_id_to_sym, &mut keyframes)?;
            let effects = effects_from_doc(&item.effects, offset, rev_effects);
            Ok(ItemSpec::EffectLayer(EffectLayerSpec {
                id: sym.to_owned(),
                name,
                start,
                duration,
                opacity,
                effects,
                keyframes,
            }))
        }
        Content::SoundLayer => {
            let mut keyframes = BTreeMap::new();
            let (_, opacity, _, _, _) =
                picture_from_doc(&item.picture, offset, media_id_to_sym, &mut keyframes)?;
            let audio = sound_from_doc(&item.sound, offset, &mut keyframes);
            let filters = effects_from_doc(&item.filters, offset, rev_effects);
            Ok(ItemSpec::SoundLayer(SoundLayerSpec {
                id: sym.to_owned(),
                name,
                start,
                duration,
                opacity,
                audio,
                filters,
                keyframes,
            }))
        }
        Content::Shape(_) => Err(SpecError::Unsupported {
            path: format!("item `{sym}`"),
            message: "shape items are not yet supported in EditSpec v1".to_owned(),
        }),
        Content::Nest(_) => Err(SpecError::Unsupported {
            path: format!("item `{sym}`"),
            message: "nested sequence items are not yet supported in EditSpec v1".to_owned(),
        }),
        Content::Unknown { kind, .. } => Err(SpecError::Unsupported {
            path: format!("item `{sym}`"),
            message: format!("unknown item kind `{kind}`"),
        }),
    }
}

#[allow(clippy::type_complexity)]
fn picture_from_doc(
    pic: &Picture,
    offset: Tick,
    media_id_to_sym: &BTreeMap<concat_doc::model::MediaId, String>,
    keyframes: &mut BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
) -> Result<
    (
        Option<TransformSpec>,
        Option<f64>,
        Option<BlendSpec>,
        Option<CropSpec>,
        Option<BackgroundSpec>,
    ),
    SpecError,
> {
    let tr = TransformSpec {
        offset_x: pic.offset_x.value,
        offset_y: pic.offset_y.value,
        scale: pic.scale.value,
        rotation: pic.rotation.value,
        stretch_x: pic.stretch_x.value,
        stretch_y: pic.stretch_y.value,
        flip_h: pic.flip_h,
        flip_v: pic.flip_v,
    };
    let transform = if tr.is_default() { None } else { Some(tr) };
    let opacity = if pic.opacity.value == 1.0 {
        None
    } else {
        Some(pic.opacity.value)
    };
    let blend = if pic.blend == Blend::Normal {
        None
    } else {
        Some(BlendSpec::from_doc(&pic.blend))
    };
    let crop = pic.crop.map(|c| CropSpec {
        left: c.left,
        top: c.top,
        right: c.right,
        bottom: c.bottom,
    });
    let background = match &pic.background {
        Some(bg) => background_from_doc(bg, media_id_to_sym)?,
        None => None,
    };
    collect_keys(&pic.offset_x, offset, KeyPropertySpec::OffsetX, keyframes);
    collect_keys(&pic.offset_y, offset, KeyPropertySpec::OffsetY, keyframes);
    collect_keys(&pic.scale, offset, KeyPropertySpec::Scale, keyframes);
    collect_keys(&pic.rotation, offset, KeyPropertySpec::Rotation, keyframes);
    collect_keys(&pic.stretch_x, offset, KeyPropertySpec::StretchX, keyframes);
    collect_keys(&pic.stretch_y, offset, KeyPropertySpec::StretchY, keyframes);
    collect_keys(&pic.opacity, offset, KeyPropertySpec::Opacity, keyframes);
    Ok((transform, opacity, blend, crop, background))
}

fn sound_from_doc(
    sound: &Sound,
    offset: Tick,
    keyframes: &mut BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
) -> Option<AudioSpec> {
    collect_keys(&sound.volume, offset, KeyPropertySpec::Volume, keyframes);
    let spec = AudioSpec {
        volume: sound.volume.value,
        fade_in: sound.fade_in.display_seconds(),
        fade_out: sound.fade_out.display_seconds(),
        muted: sound.muted,
        keep_pitch: sound.keep_pitch,
    };
    if spec.is_default() { None } else { Some(spec) }
}

fn collect_keys(
    anim: &Animated<f64>,
    offset: Tick,
    prop: KeyPropertySpec,
    out: &mut BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
) {
    if anim.keys.is_empty() {
        return;
    }
    let list = anim
        .keys
        .iter()
        .map(|k| KeyframeSpec {
            at: k
                .at
                .checked_since(offset)
                .map_or_else(|| k.at.display_seconds(), |d| d.display_seconds()),
            value: k.value,
            ease: ease_from_doc(&k.ease),
        })
        .collect();
    out.insert(prop, list);
}

fn effects_from_doc(
    entries: &[concat_doc::model::Entry<Effect>],
    offset: Tick,
    rev_effects: &BTreeMap<String, String>,
) -> Vec<EffectSpec> {
    known(entries)
        .map(|fx| EffectSpec {
            id: rev_effects.get(&fx.id.to_string()).cloned(),
            package: fx.package.clone(),
            enabled: fx.enabled,
            params: effect_params_from_doc(fx),
            param_keyframes: effect_param_keys_from_doc(fx, offset),
        })
        .collect()
}

fn effect_params_from_doc(fx: &Effect) -> BTreeMap<String, f64> {
    fx.params
        .iter()
        .filter_map(|(k, p)| Some((k.clone(), p.value?)))
        .collect()
}

fn effect_param_keys_from_doc(fx: &Effect, offset: Tick) -> BTreeMap<String, Vec<KeyframeSpec>> {
    let mut out = BTreeMap::new();
    for (k, p) in &fx.params {
        if p.keys.is_empty() {
            continue;
        }
        let keys = p
            .keys
            .iter()
            .map(|key| KeyframeSpec {
                at: key
                    .at
                    .checked_since(offset)
                    .map_or_else(|| key.at.display_seconds(), |d| d.display_seconds()),
                value: key.value,
                ease: ease_from_doc(&key.ease),
            })
            .collect();
        out.insert(k.clone(), keys);
    }
    out
}

#[allow(clippy::too_many_arguments)]
fn title_from_doc(
    sym: &str,
    name: Option<String>,
    start: f64,
    duration: f64,
    title: &Title,
    transform: Option<TransformSpec>,
    opacity: Option<f64>,
    blend: Option<BlendSpec>,
    effects: Vec<EffectSpec>,
    keyframes: BTreeMap<KeyPropertySpec, Vec<KeyframeSpec>>,
) -> TitleSpec {
    let def = Title::default();
    TitleSpec {
        id: sym.to_owned(),
        name,
        start,
        duration,
        text: title.content.clone(),
        font_family: (title.font_family != def.font_family).then(|| title.font_family.clone()),
        font_size: (title.font_size != def.font_size).then_some(title.font_size),
        font_weight: (title.font_weight != def.font_weight).then_some(title.font_weight),
        italic: title.italic,
        underline: title.underline,
        strikethrough: title.strikethrough,
        color: (title.color != def.color).then(|| format_color(title.color)),
        text_opacity: (title.opacity != def.opacity).then_some(title.opacity),
        align: (title.align != def.align).then(|| TextAlignSpec::from_doc(&title.align)),
        case: (title.case != def.case).then(|| TextCaseSpec::from_doc(&title.case)),
        line_height: (title.line_height != def.line_height).then_some(title.line_height),
        tracking: (title.tracking != def.tracking).then_some(title.tracking),
        max_width: (title.max_width != def.max_width).then_some(title.max_width),
        max_height: (title.max_height != def.max_height).then_some(title.max_height),
        stroke_color: (title.stroke_color != def.stroke_color)
            .then(|| format_color(title.stroke_color)),
        stroke_width: (title.stroke_width != def.stroke_width).then_some(title.stroke_width),
        shadow: (title.shadow != def.shadow).then_some(title.shadow),
        plate: title.plate.map(format_color),
        plate_padding_x: (title.plate_padding_x != def.plate_padding_x)
            .then_some(title.plate_padding_x),
        plate_padding_y: (title.plate_padding_y != def.plate_padding_y)
            .then_some(title.plate_padding_y),
        plate_radius: (title.plate_radius != def.plate_radius).then_some(title.plate_radius),
        runs: title
            .runs
            .iter()
            .map(|r| TextRunSpec {
                start: r.start,
                end: r.end,
                color: r.color.map(format_color),
                font_scale: r.font_scale,
                font_weight: r.font_weight,
                italic: r.italic,
                underline: r.underline,
                strikethrough: r.strikethrough,
                stroke_color: r.stroke_color.map(format_color),
            })
            .collect(),
        transform,
        opacity,
        blend,
        effects,
        keyframes,
    }
}
