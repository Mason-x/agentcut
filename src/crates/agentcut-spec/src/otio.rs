// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! OpenTimelineIO (`Timeline.1`) JSON exporter for [`EditSpec`].
//!
//! Emits standard OpenTimelineIO 0.16+ schema JSON so any `agentcut` timeline
//! can be handed off to DaVinci Resolve, Premiere, Final Cut Pro (via
//! `otio`), or downstream timeline review tools without losing clips, gaps,
//! transitions, source in/out points, media references, or agentcut metadata.

use agentcut_finish::TrackRole;
use serde_json::{Map, Value, json};

use crate::spec::{EditSpec, ItemSpec, TakeSpec, TrackSpec};

/// Summary returned when exporting an [`EditSpec`] to OpenTimelineIO.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, serde::Serialize, serde::Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct OtioExportResult {
    /// Destination `.otio` path when written to disk.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub path: Option<String>,
    /// Inline OpenTimelineIO `Timeline.1` JSON when `output` was omitted.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub otio: Option<Value>,
    /// Number of exported OTIO tracks.
    pub track_count: usize,
    /// Number of exported OTIO clips and transitions.
    pub item_count: usize,
    /// Total exported timeline duration in seconds.
    pub duration: f64,
}

fn rational_time(seconds: f64, rate: f64) -> Value {
    let frames = (seconds * rate).round();
    json!({
        "OTIO_SCHEMA": "RationalTime.1",
        "value": frames,
        "rate": rate,
    })
}

fn time_range(start_seconds: f64, duration_seconds: f64, rate: f64) -> Value {
    json!({
        "OTIO_SCHEMA": "TimeRange.1",
        "start_time": rational_time(start_seconds, rate),
        "duration": rational_time(duration_seconds.max(0.0), rate),
    })
}

fn target_url_for(file: &str) -> String {
    if file.contains("://") || file.starts_with("overlay:") || file.starts_with("overlay-file:") {
        file.to_owned()
    } else if file.starts_with('/') {
        format!("file://{file}")
    } else {
        file.to_owned()
    }
}

fn track_kind(track: &TrackSpec) -> &'static str {
    if matches!(
        track.role,
        Some(TrackRole::Speech | TrackRole::Music | TrackRole::Sfx | TrackRole::Ambience)
    ) {
        return "Audio";
    }
    if !track.items.is_empty()
        && track.items.iter().all(|item| match item {
            ItemSpec::SoundLayer(_) => true,
            ItemSpec::Clip(c) => c.take == TakeSpec::Sound,
            _ => false,
        })
    {
        return "Audio";
    }
    "Video"
}

/// Converts an [`EditSpec`] into a standard OpenTimelineIO (`Timeline.1`) JSON
/// document, returning `(otio_json, track_count, item_count, duration_seconds)`.
pub fn export_otio(spec: &EditSpec) -> (Value, usize, usize, f64) {
    let rate = spec
        .video
        .as_ref()
        .map(|v| f64::from(v.rate_num.max(1)) / f64::from(v.rate_den.max(1)))
        .unwrap_or(30.0);
    let timeline_name = spec
        .video
        .as_ref()
        .and_then(|v| v.name.clone())
        .unwrap_or_else(|| "Timeline".to_owned());

    let mut otio_tracks: Vec<Value> = Vec::with_capacity(spec.tracks.len());
    let mut item_count = 0usize;
    let mut max_end = 0.0_f64;

    for track in &spec.tracks {
        let mut sorted: Vec<&ItemSpec> = track.items.iter().collect();
        sorted.sort_by(|a, b| a.start().total_cmp(&b.start()));

        let mut children: Vec<Value> = Vec::new();
        let mut cursor = 0.0_f64;
        let eps = 0.5 / rate.max(1.0);

        for item in sorted {
            let start = item.start().max(0.0);
            let duration = item.duration().max(0.0);
            max_end = max_end.max(start + duration);

            if start > cursor + eps {
                let gap_dur = start - cursor;
                children.push(json!({
                    "OTIO_SCHEMA": "Gap.1",
                    "name": "",
                    "source_range": time_range(0.0, gap_dur, rate),
                    "effects": [],
                    "markers": [],
                    "metadata": {},
                }));
                cursor = start;
            }

            match item {
                ItemSpec::Clip(clip) => {
                    let media_entry = spec.media.get(&clip.media);
                    let target_url = media_entry
                        .map(|m| target_url_for(&m.resolved_path()))
                        .unwrap_or_else(|| clip.media.clone());
                    let display_name = clip
                        .name
                        .clone()
                        .or_else(|| media_entry.and_then(|m| m.name.clone()))
                        .unwrap_or_else(|| clip.id.clone());

                    let mut effects: Vec<Value> = Vec::new();
                    if (clip.speed - 1.0).abs() > 1e-6 {
                        effects.push(json!({
                            "OTIO_SCHEMA": "LinearTimeWarp.1",
                            "name": "speed",
                            "effect_name": "LinearTimeWarp",
                            "time_scalar": clip.speed,
                            "metadata": {},
                        }));
                    }
                    for fx in &clip.effects {
                        effects.push(json!({
                            "OTIO_SCHEMA": "Effect.1",
                            "name": fx.id.clone().unwrap_or_else(|| fx.package.clone()),
                            "effect_name": fx.package,
                            "metadata": {
                                "agentcut": {
                                    "enabled": fx.enabled,
                                    "params": fx.params,
                                }
                            },
                        }));
                    }

                    let mut clip_meta = Map::new();
                    clip_meta.insert("id".to_owned(), json!(clip.id));
                    clip_meta.insert("mediaKey".to_owned(), json!(clip.media));
                    if clip.opacity.is_some() {
                        clip_meta.insert("opacity".to_owned(), json!(clip.opacity));
                    }
                    if clip.transform.is_some() {
                        clip_meta.insert("transform".to_owned(), json!(clip.transform));
                    }
                    if clip.audio.is_some() {
                        clip_meta.insert("audio".to_owned(), json!(clip.audio));
                    }

                    let source_dur = duration * clip.speed.abs().max(1e-6);
                    children.push(json!({
                        "OTIO_SCHEMA": "Clip.2",
                        "name": display_name,
                        "source_range": time_range(clip.source_start, source_dur, rate),
                        "media_references": {
                            "DEFAULT_MEDIA": {
                                "OTIO_SCHEMA": "ExternalReference.1",
                                "name": clip.media,
                                "target_url": target_url,
                                "metadata": {},
                            }
                        },
                        "active_media_reference_key": "DEFAULT_MEDIA",
                        "effects": effects,
                        "markers": [],
                        "enabled": true,
                        "metadata": { "agentcut": clip_meta },
                    }));
                    item_count += 1;
                    cursor = cursor.max(start + duration);
                }
                ItemSpec::Transition(tr) => {
                    let half = duration * 0.5;
                    children.push(json!({
                        "OTIO_SCHEMA": "Transition.1",
                        "name": tr.name.clone().unwrap_or_else(|| tr.id.clone()),
                        "transition_type": tr.package,
                        "in_offset": rational_time(half, rate),
                        "out_offset": rational_time(half, rate),
                        "metadata": {
                            "agentcut": {
                                "id": tr.id,
                                "enabled": tr.enabled,
                                "params": tr.params,
                            }
                        },
                    }));
                    item_count += 1;
                }
                ItemSpec::Title(title) => {
                    children.push(json!({
                        "OTIO_SCHEMA": "Clip.2",
                        "name": title.name.clone().unwrap_or_else(|| title.id.clone()),
                        "source_range": time_range(0.0, duration, rate),
                        "media_references": {
                            "DEFAULT_MEDIA": {
                                "OTIO_SCHEMA": "GeneratorReference.1",
                                "name": "agentcut.title",
                                "generator_kind": "agentcut.title",
                                "parameters": {
                                    "text": title.text,
                                    "fontFamily": title.font_family,
                                    "fontSize": title.font_size,
                                    "color": title.color,
                                },
                                "metadata": {},
                            }
                        },
                        "active_media_reference_key": "DEFAULT_MEDIA",
                        "effects": [],
                        "markers": [],
                        "enabled": true,
                        "metadata": { "agentcut": { "id": title.id, "kind": "title" } },
                    }));
                    item_count += 1;
                    cursor = cursor.max(start + duration);
                }
                ItemSpec::EffectLayer(fx) => {
                    children.push(json!({
                        "OTIO_SCHEMA": "Gap.1",
                        "name": fx.name.clone().unwrap_or_else(|| fx.id.clone()),
                        "source_range": time_range(0.0, duration, rate),
                        "effects": fx.effects.iter().map(|e| json!({
                            "OTIO_SCHEMA": "Effect.1",
                            "name": e.id.clone().unwrap_or_else(|| e.package.clone()),
                            "effect_name": e.package,
                            "metadata": { "agentcut": { "enabled": e.enabled, "params": e.params } },
                        })).collect::<Vec<_>>(),
                        "markers": [],
                        "metadata": { "agentcut": { "id": fx.id, "kind": "effectLayer" } },
                    }));
                    item_count += 1;
                    cursor = cursor.max(start + duration);
                }
                ItemSpec::SoundLayer(snd) => {
                    children.push(json!({
                        "OTIO_SCHEMA": "Gap.1",
                        "name": snd.name.clone().unwrap_or_else(|| snd.id.clone()),
                        "source_range": time_range(0.0, duration, rate),
                        "effects": snd.filters.iter().map(|e| json!({
                            "OTIO_SCHEMA": "Effect.1",
                            "name": e.id.clone().unwrap_or_else(|| e.package.clone()),
                            "effect_name": e.package,
                            "metadata": { "agentcut": { "enabled": e.enabled, "params": e.params } },
                        })).collect::<Vec<_>>(),
                        "markers": [],
                        "metadata": { "agentcut": { "id": snd.id, "kind": "soundLayer" } },
                    }));
                    item_count += 1;
                    cursor = cursor.max(start + duration);
                }
            }
        }

        let mut track_meta = Map::new();
        if let Some(role) = track.role {
            track_meta.insert("role".to_owned(), json!(role));
        }
        track_meta.insert("visible".to_owned(), json!(track.visible));
        track_meta.insert("muted".to_owned(), json!(track.muted));

        otio_tracks.push(json!({
            "OTIO_SCHEMA": "Track.1",
            "name": track.id,
            "kind": track_kind(track),
            "children": children,
            "effects": [],
            "markers": [],
            "enabled": track.visible && !track.muted,
            "metadata": { "agentcut": track_meta },
        }));
    }

    let track_count = otio_tracks.len();
    let doc = json!({
        "OTIO_SCHEMA": "Timeline.1",
        "name": timeline_name,
        "global_start_time": rational_time(0.0, rate),
        "tracks": {
            "OTIO_SCHEMA": "Stack.1",
            "name": "tracks",
            "children": otio_tracks,
            "effects": [],
            "markers": [],
            "metadata": {},
        },
        "metadata": {
            "agentcut": {
                "version": spec.version,
                "seed": spec.seed,
                "video": spec.video,
                "audio": spec.audio,
            }
        },
    });
    (doc, track_count, item_count, max_end)
}

#[cfg(test)]
mod tests {
    use std::collections::BTreeMap;

    use super::*;
    use crate::spec::{ClipSpec, MediaSpec, TitleSpec, TransitionSpec, VideoSpec};

    #[test]
    fn exports_valid_opentimelineio_structure_with_gaps_clips_and_transitions() {
        let mut media = BTreeMap::new();
        media.insert(
            "shot1".to_owned(),
            MediaSpec {
                file: "/media/shot1.mp4".to_owned(),
                name: Some("Shot 1".to_owned()),
                ..MediaSpec::default()
            },
        );
        media.insert(
            "vo".to_owned(),
            MediaSpec {
                file: "/media/vo.wav".to_owned(),
                ..MediaSpec::default()
            },
        );

        let spec = EditSpec {
            version: 1,
            video: Some(VideoSpec {
                name: Some("Doc Film".to_owned()),
                width: 1920,
                height: 1080,
                rate_num: 30,
                rate_den: 1,
                color_space: Default::default(),
                canvas: None,
                background: None,
                linkage: None,
            }),
            media,
            tracks: vec![
                TrackSpec {
                    id: "V1".to_owned(),
                    role: Some(TrackRole::Video),
                    visible: true,
                    muted: false,
                    items: vec![
                        ItemSpec::Clip(ClipSpec {
                            id: "c1".to_owned(),
                            name: None,
                            media: "shot1".to_owned(),
                            take: TakeSpec::Whole,
                            stream: None,
                            start: 1.0,
                            duration: 3.0,
                            source_start: 0.5,
                            speed: 1.0,
                            transform: None,
                            opacity: None,
                            blend: None,
                            crop: None,
                            background: None,
                            audio: None,
                            effects: Vec::new(),
                            filters: Vec::new(),
                            cut_in: None,
                            keyframes: BTreeMap::new(),
                        }),
                        ItemSpec::Transition(TransitionSpec {
                            id: "tr1".to_owned(),
                            name: None,
                            start: 3.75,
                            duration: 0.5,
                            package: "concat.dissolve".to_owned(),
                            enabled: true,
                            params: BTreeMap::new(),
                            param_keyframes: BTreeMap::new(),
                        }),
                        ItemSpec::Title(TitleSpec {
                            id: "t1".to_owned(),
                            name: None,
                            start: 4.0,
                            duration: 2.0,
                            text: "Chapter 1".to_owned(),
                            font_family: None,
                            font_size: None,
                            font_weight: None,
                            italic: false,
                            underline: false,
                            strikethrough: false,
                            color: None,
                            text_opacity: None,
                            align: None,
                            case: None,
                            line_height: None,
                            tracking: None,
                            max_width: None,
                            max_height: None,
                            stroke_color: None,
                            stroke_width: None,
                            shadow: None,
                            plate: None,
                            plate_padding_x: None,
                            plate_padding_y: None,
                            plate_radius: None,
                            runs: Vec::new(),
                            transform: None,
                            opacity: None,
                            blend: None,
                            effects: Vec::new(),
                            keyframes: BTreeMap::new(),
                        }),
                    ],
                },
                TrackSpec {
                    id: "A_speech".to_owned(),
                    role: Some(TrackRole::Speech),
                    visible: true,
                    muted: false,
                    items: vec![ItemSpec::Clip(ClipSpec {
                        id: "vo1".to_owned(),
                        name: None,
                        media: "vo".to_owned(),
                        take: TakeSpec::Sound,
                        stream: None,
                        start: 0.0,
                        duration: 6.0,
                        source_start: 0.0,
                        speed: 1.0,
                        transform: None,
                        opacity: None,
                        blend: None,
                        crop: None,
                        background: None,
                        audio: None,
                        effects: Vec::new(),
                        filters: Vec::new(),
                        cut_in: None,
                        keyframes: BTreeMap::new(),
                    })],
                },
            ],
            seed: Some(42),
            audio: None,
        };

        let (otio, track_count, item_count, dur) = export_otio(&spec);
        assert_eq!(otio["OTIO_SCHEMA"], "Timeline.1");
        assert_eq!(otio["name"], "Doc Film");
        assert_eq!(track_count, 2);
        assert_eq!(item_count, 4);
        assert!((dur - 6.0).abs() < 1e-6);

        let tracks = otio["tracks"]["children"].as_array().unwrap();
        assert_eq!(tracks[0]["kind"], "Video");
        assert_eq!(tracks[1]["kind"], "Audio");
        let v1_children = tracks[0]["children"].as_array().unwrap();
        // Leading 1s gap -> clip c1 -> transition tr1 -> title t1
        assert_eq!(v1_children[0]["OTIO_SCHEMA"], "Gap.1");
        assert_eq!(v1_children[0]["source_range"]["duration"]["value"], 30.0);
        assert_eq!(v1_children[1]["OTIO_SCHEMA"], "Clip.2");
        assert_eq!(
            v1_children[1]["media_references"]["DEFAULT_MEDIA"]["target_url"],
            "file:///media/shot1.mp4"
        );
        assert_eq!(v1_children[1]["source_range"]["start_time"]["value"], 15.0);
        assert_eq!(v1_children[1]["source_range"]["duration"]["value"], 90.0);
        assert_eq!(v1_children[2]["OTIO_SCHEMA"], "Transition.1");
        assert_eq!(v1_children[2]["transition_type"], "concat.dissolve");
        assert_eq!(v1_children[3]["OTIO_SCHEMA"], "Clip.2");
    }
}
