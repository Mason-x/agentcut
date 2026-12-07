// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Integration tests for declarative edit specifications: validation, atomic
//! diff-apply, idempotence, file persistence, and incremental edits.

use std::collections::BTreeMap;

use agentcut_spec::{
    AudioFinishSpec, AudioSpec, BackgroundSpec, BlendSpec, ClipSpec, ColorSpaceSpec, CropSpec,
    CutInSpec, DuckingSpec, EditSpec, EffectLayerSpec, EffectSpec, ItemSpec, KeyPropertySpec,
    KeyframeSpec, LoudnessSpec, MediaSpec, SPEC_VERSION, SoundLayerSpec, SpecError, TakeSpec,
    TextAlignSpec, TextCaseSpec, TextRunSpec, TitleSpec, TrackRole, TrackSpec, TransformSpec,
    TransitionSpec, VideoSpec, apply_to_draft, load_audio_finish, load_seed, prepare, read_spec,
    resolve_ducking_track_indices, validate,
};
use concat_doc::model::{
    Frame, Lane, Media, MediaKind, Model, OrderKey, Sequence, Size, SoundStream,
};
use concat_doc::{ChangeSet, Document, Origin, Rate, TickLen};
use concat_effects::Catalogue;

fn fresh_doc() -> Document<Model> {
    let base = Document::<Model>::new();
    let mut draft = base.begin("init", Origin(0));
    let seq_id = draft.mint().expect("seq id");
    let seq = Sequence::new("Timeline 1", Frame::hd());
    draft.tables_mut().sequences.insert(seq_id, seq).unwrap();
    // Starter lanes, like Session::open's fresh project.
    let mut prev: Option<OrderKey> = None;
    for _ in 0..4 {
        let lane_id = draft.mint().expect("lane id");
        let order = OrderKey::between(prev.as_ref(), None).unwrap();
        prev = Some(order.clone());
        draft
            .tables_mut()
            .lanes
            .insert(lane_id, Lane::new(seq_id, order))
            .unwrap();
    }
    draft.tables_mut().view.showing = Some(seq_id);
    draft.tables_mut().view.tabs = vec![seq_id];
    draft.commit().expect("valid fresh doc").into_document()
}

fn fake_media(path: &str, kind: MediaKind, seconds: Option<f64>) -> Media {
    let length = seconds.and_then(|s| concat_doc::TickDur::from_display_seconds(s)?.to_len());
    Media {
        path: path.to_owned(),
        name: std::path::Path::new(path)
            .file_name()
            .map(|n| n.to_string_lossy().into_owned())
            .unwrap_or_else(|| path.to_owned()),
        kind: kind.clone(),
        length,
        rate: (kind == MediaKind::Video).then_some(Rate::FPS_30),
        size: (kind != MediaKind::Audio).then(|| Size::new(1920, 1080).unwrap()),
        has_sound: kind != MediaKind::Image,
        streams: if kind != MediaKind::Image {
            vec![SoundStream {
                index: 1,
                channels: 2,
                sample_rate: 48_000,
                codec: "aac".to_owned(),
                language: String::new(),
                title: String::new(),
            }]
        } else {
            Vec::new()
        },
        ..Media::default()
    }
}

fn fake_probe(path: &str) -> Result<Media, String> {
    if path.ends_with(".missing") {
        return Err(format!("file not found: {path}"));
    }
    if path.ends_with(".png") || path.ends_with(".jpg") {
        Ok(fake_media(path, MediaKind::Image, None))
    } else if path.ends_with(".wav") || path.ends_with(".m4a") {
        Ok(fake_media(path, MediaKind::Audio, Some(10.0)))
    } else {
        Ok(fake_media(path, MediaKind::Video, Some(5.0)))
    }
}

fn apply_spec(
    doc: &Document<Model>,
    spec: &EditSpec,
) -> Result<(Document<Model>, agentcut_spec::ApplyOutcome, bool), SpecError> {
    let catalogue = Catalogue::builtin();
    let prepared = prepare(doc, spec, catalogue, fake_probe)?;
    let mut draft = doc.begin("Apply edit spec", Origin(0));
    let outcome = apply_to_draft(&mut draft, spec, &prepared)?;
    let commit = draft
        .commit()
        .map_err(|e| SpecError::Commit(e.to_string()))?;
    let changed = !commit.changes().is_empty();
    Ok((commit.into_document(), outcome, changed))
}

fn pick_package(kind: concat_effects::Kind) -> String {
    Catalogue::builtin()
        .packages()
        .find(|p| p.kind() == kind)
        .unwrap_or_else(|| panic!("no built-in package of kind {kind:?}"))
        .id()
        .to_owned()
}

fn sample_full_spec() -> EditSpec {
    let filter_pkg = pick_package(concat_effects::Kind::Filter);
    let effect_pkg = pick_package(concat_effects::Kind::Effect);
    let audio_pkg = pick_package(concat_effects::Kind::Audio);
    let trans_pkg = "concat.whip-pan".to_owned();

    let mut media = BTreeMap::new();
    media.insert(
        "shot_a".to_owned(),
        MediaSpec {
            file: "/media/a.mp4".to_owned(),
            ..MediaSpec::default()
        },
    );
    media.insert(
        "shot_b".to_owned(),
        MediaSpec {
            file: "/media/b.mp4".to_owned(),
            name: Some("B-Roll".to_owned()),
            ..MediaSpec::default()
        },
    );
    media.insert(
        "bgm".to_owned(),
        MediaSpec {
            file: "/media/bgm.wav".to_owned(),
            ..MediaSpec::default()
        },
    );
    media.insert(
        "bg_still".to_owned(),
        MediaSpec {
            file: "/media/bg.png".to_owned(),
            ..MediaSpec::default()
        },
    );

    let mut clip_kf = BTreeMap::new();
    clip_kf.insert(
        KeyPropertySpec::Scale,
        vec![
            KeyframeSpec {
                at: 0.0,
                value: 1.0,
                ease: None,
            },
            KeyframeSpec {
                at: 3.0,
                value: 1.12,
                ease: Some([0.42, 0.0, 0.58, 1.0]),
            },
        ],
    );

    EditSpec {
        version: SPEC_VERSION,
        seed: None,
        audio: None,
        video: Some(VideoSpec {
            name: Some("Main Cut".to_owned()),
            width: 1920,
            height: 1080,
            rate_num: 30,
            rate_den: 1,
            color_space: ColorSpaceSpec::Sdr,
            canvas: None,
            background: Some(BackgroundSpec::Image {
                media: "bg_still".to_owned(),
            }),
            linkage: None,
        }),
        media,
        tracks: vec![
            TrackSpec {
                id: "V1".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![
                    ItemSpec::Clip(ClipSpec {
                        id: "c_intro".to_owned(),
                        name: Some("Intro".to_owned()),
                        media: "shot_a".to_owned(),
                        take: TakeSpec::Whole,
                        stream: None,
                        start: 0.0,
                        duration: 3.0,
                        source_start: 0.5,
                        speed: 1.0,
                        transform: Some(TransformSpec {
                            scale: 1.05,
                            offset_y: -0.02,
                            ..TransformSpec::default()
                        }),
                        opacity: Some(0.95),
                        blend: Some(BlendSpec::Normal),
                        crop: Some(CropSpec {
                            left: 0.05,
                            top: 0.0,
                            right: 0.05,
                            bottom: 0.0,
                        }),
                        background: None,
                        audio: Some(AudioSpec {
                            volume: 0.9,
                            fade_in: 0.1,
                            fade_out: 0.2,
                            muted: false,
                            keep_pitch: true,
                        }),
                        effects: vec![EffectSpec {
                            id: Some("look".to_owned()),
                            package: filter_pkg.clone(),
                            enabled: true,
                            params: BTreeMap::from([("intensity".to_owned(), 75.0)]),
                            param_keyframes: BTreeMap::new(),
                        }],
                        filters: vec![EffectSpec {
                            id: Some("voice_fx".to_owned()),
                            package: audio_pkg.clone(),
                            enabled: true,
                            params: BTreeMap::new(),
                            param_keyframes: BTreeMap::new(),
                        }],
                        cut_in: None,
                        keyframes: clip_kf,
                    }),
                    ItemSpec::Clip(ClipSpec {
                        id: "c_second".to_owned(),
                        name: None,
                        media: "shot_b".to_owned(),
                        take: TakeSpec::Whole,
                        stream: Some(1),
                        start: 3.0,
                        duration: 3.0,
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
                        cut_in: Some(CutInSpec {
                            package: trans_pkg.clone(),
                            duration: 0.4,
                            enabled: true,
                            params: BTreeMap::new(),
                            param_keyframes: BTreeMap::new(),
                        }),
                        keyframes: BTreeMap::new(),
                    }),
                ],
            },
            TrackSpec {
                id: "V_trans".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![ItemSpec::Transition(TransitionSpec {
                    id: "tr_1".to_owned(),
                    name: Some("Whip".to_owned()),
                    start: 2.6,
                    duration: 0.8,
                    package: trans_pkg,
                    enabled: true,
                    params: BTreeMap::new(),
                    param_keyframes: BTreeMap::new(),
                })],
            },
            TrackSpec {
                id: "V_titles".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![ItemSpec::Title(TitleSpec {
                    id: "t_ch1".to_owned(),
                    name: Some("Chapter Title".to_owned()),
                    start: 0.5,
                    duration: 2.0,
                    text: "Hello World".to_owned(),
                    font_family: None,
                    font_size: Some(0.08),
                    font_weight: Some(800.0),
                    italic: false,
                    underline: false,
                    strikethrough: false,
                    color: Some("#f5f5dc".to_owned()),
                    text_opacity: None,
                    align: Some(TextAlignSpec::Left),
                    case: Some(TextCaseSpec::Upper),
                    line_height: None,
                    tracking: Some(0.005),
                    max_width: Some(0.8),
                    max_height: None,
                    stroke_color: None,
                    stroke_width: Some(0.003),
                    shadow: Some(false),
                    plate: Some("#111111cc".to_owned()),
                    plate_padding_x: None,
                    plate_padding_y: None,
                    plate_radius: None,
                    runs: vec![TextRunSpec {
                        start: 6,
                        end: 11,
                        color: Some("#ffaa00".to_owned()),
                        font_scale: Some(1.2),
                        font_weight: Some(900.0),
                        italic: Some(true),
                        underline: None,
                        strikethrough: None,
                        stroke_color: None,
                    }],
                    transform: Some(TransformSpec {
                        offset_y: 0.3,
                        ..TransformSpec::default()
                    }),
                    opacity: None,
                    blend: Some(BlendSpec::Screen),
                    effects: Vec::new(),
                    keyframes: BTreeMap::new(),
                })],
            },
            TrackSpec {
                id: "FX".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![ItemSpec::EffectLayer(EffectLayerSpec {
                    id: "fx_grade".to_owned(),
                    name: Some("Master Look".to_owned()),
                    start: 0.0,
                    duration: 6.0,
                    opacity: Some(0.6),
                    effects: vec![
                        EffectSpec {
                            id: Some("grade".to_owned()),
                            package: filter_pkg,
                            enabled: true,
                            params: BTreeMap::from([("intensity".to_owned(), 50.0)]),
                            param_keyframes: BTreeMap::new(),
                        },
                        EffectSpec {
                            id: Some("fx".to_owned()),
                            package: effect_pkg,
                            enabled: false,
                            params: BTreeMap::new(),
                            param_keyframes: BTreeMap::new(),
                        },
                    ],
                    keyframes: BTreeMap::new(),
                })],
            },
            TrackSpec {
                id: "A1".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![ItemSpec::Clip(ClipSpec {
                    id: "bgm_1".to_owned(),
                    name: None,
                    media: "bgm".to_owned(),
                    take: TakeSpec::Sound,
                    stream: None,
                    start: 0.0,
                    duration: 6.0,
                    source_start: 1.0,
                    speed: 1.0,
                    transform: None,
                    opacity: None,
                    blend: None,
                    crop: None,
                    background: None,
                    audio: Some(AudioSpec {
                        volume: 0.25,
                        fade_in: 0.5,
                        fade_out: 1.0,
                        muted: false,
                        keep_pitch: true,
                    }),
                    effects: Vec::new(),
                    filters: Vec::new(),
                    cut_in: None,
                    keyframes: BTreeMap::new(),
                })],
            },
            TrackSpec {
                id: "A_bus".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![ItemSpec::SoundLayer(SoundLayerSpec {
                    id: "bus_1".to_owned(),
                    name: None,
                    start: 0.0,
                    duration: 6.0,
                    opacity: Some(0.8),
                    audio: None,
                    filters: vec![EffectSpec {
                        id: Some("f1".to_owned()),
                        package: audio_pkg,
                        enabled: true,
                        params: BTreeMap::new(),
                        param_keyframes: BTreeMap::new(),
                    }],
                    keyframes: BTreeMap::new(),
                })],
            },
        ],
    }
}

#[test]
fn apply_twice_makes_zero_changes_and_round_trips_through_file_save() {
    let doc0 = fresh_doc();
    let spec = sample_full_spec();

    // First apply commits the whole edit.
    let (doc1, out1, changed1) = apply_spec(&doc0, &spec).expect("first apply succeeds");
    assert!(changed1, "first apply must change the document");
    assert_eq!(out1.summary.media_added, 4);
    assert_eq!(out1.summary.items_added, 7);
    assert_eq!(out1.ids.tracks.len(), 6);
    assert_eq!(out1.ids.items.len(), 7);
    assert_eq!(out1.ids.media.len(), 4);

    // Second apply of the exact same spec must be a complete no-op.
    let (doc2, out2, changed2) = apply_spec(&doc1, &spec).expect("second apply succeeds");
    assert!(!changed2, "second apply must change nothing");
    assert!(
        out2.summary.is_empty(),
        "summary must be empty: {:?}",
        out2.summary
    );
    assert_eq!(doc2.revision(), doc1.revision(), "revision must not bump");
    assert_eq!(doc2.mint(), doc1.mint(), "no ids may be minted on no-op");
    assert_eq!(out2.ids, out1.ids, "all symbol -> id mappings stay stable");

    // Save to concat-doc file format and reload: symbol map must survive untouched.
    let bytes = concat_doc::file::write(&doc1);
    let reopened = concat_doc::file::read(bytes.as_bytes())
        .expect("reopens cleanly")
        .document;
    let read_back = read_spec(&reopened).expect("reads back");
    assert_eq!(read_back.tracks.len(), spec.tracks.len());
    assert_eq!(
        read_back
            .tracks
            .iter()
            .map(|t| t.id.as_str())
            .collect::<Vec<_>>(),
        vec!["V1", "V_trans", "V_titles", "FX", "A1", "A_bus"]
    );

    // JSON round-trip of read_back followed by apply must ALSO be a zero-change no-op.
    let json = serde_json::to_string(&read_back).expect("serializes");
    let parsed: EditSpec = serde_json::from_str(&json).expect("deserializes");
    let (doc3, out3, changed3) = apply_spec(&reopened, &parsed).expect("apply read-back succeeds");
    assert!(!changed3, "applying read-back spec must change nothing");
    assert!(out3.summary.is_empty());
    assert_eq!(doc3.revision(), reopened.revision());
}

#[test]
fn incremental_diff_keeps_unchanged_ids_and_prunes_removed_entities() {
    let doc0 = fresh_doc();
    let spec1 = sample_full_spec();
    let (doc1, out1, _) = apply_spec(&doc0, &spec1).expect("v1");

    // Mutate: remove A_bus track, remove c_second clip, move V_titles above FX,
    // adjust c_intro duration, drop unused shot_b from media.
    let mut spec2 = spec1.clone();
    spec2.tracks.retain(|t| t.id != "A_bus");
    spec2.tracks[0].items.retain(|it| it.id() != "c_second");
    if let ItemSpec::Clip(ref mut c) = spec2.tracks[0].items[0] {
        c.duration = 3.5;
    }
    // Reorder V_titles (index 2) and FX (index 3).
    spec2.tracks.swap(2, 3);
    spec2.media.remove("shot_b");

    let (doc2, out2, changed) = apply_spec(&doc1, &spec2).expect("v2");
    assert!(changed);
    assert_eq!(out2.summary.items_removed, 2); // c_second + bus_1
    assert_eq!(out2.summary.items_updated, 1); // c_intro
    assert_eq!(out2.summary.tracks_removed, 1); // A_bus
    assert_eq!(out2.summary.media_removed, 1); // shot_b

    // Unchanged items retain their exact internal IDs.
    assert_eq!(out2.ids.items["c_intro"], out1.ids.items["c_intro"]);
    assert_eq!(out2.ids.items["tr_1"], out1.ids.items["tr_1"]);
    assert_eq!(out2.ids.items["t_ch1"], out1.ids.items["t_ch1"]);
    assert_eq!(out2.ids.items["bgm_1"], out1.ids.items["bgm_1"]);
    assert_eq!(out2.ids.media["shot_a"], out1.ids.media["shot_a"]);

    // Track order reflected by read_spec.
    let read2 = read_spec(&doc2).expect("read v2");
    assert_eq!(
        read2
            .tracks
            .iter()
            .map(|t| t.id.as_str())
            .collect::<Vec<_>>(),
        vec!["V1", "V_trans", "FX", "V_titles", "A1"]
    );

    // Re-applying v2 is again a zero-change no-op.
    let (_, _, changed_again) = apply_spec(&doc2, &spec2).expect("v2 repeat");
    assert!(!changed_again);
}

#[test]
fn fractional_frame_times_round_trip_without_drift() {
    let doc0 = fresh_doc();
    let mut media = BTreeMap::new();
    media.insert(
        "m".to_owned(),
        MediaSpec {
            file: "/media/clip.mp4".to_owned(),
            ..MediaSpec::default()
        },
    );
    let third = 1.0 / 3.0;
    let spec = EditSpec {
        version: SPEC_VERSION,
        seed: None,
        audio: None,
        video: Some(VideoSpec {
            name: Some("Grid".to_owned()),
            width: 1920,
            height: 1080,
            rate_num: 30,
            rate_den: 1,
            color_space: ColorSpaceSpec::Sdr,
            canvas: None,
            background: None,
            linkage: None,
        }),
        media,
        tracks: vec![TrackSpec {
            id: "V1".to_owned(),
            role: None,
            visible: true,
            muted: false,
            items: vec![
                ItemSpec::Clip(ClipSpec {
                    id: "a".to_owned(),
                    name: None,
                    media: "m".to_owned(),
                    take: TakeSpec::Whole,
                    stream: None,
                    start: 0.0,
                    duration: third,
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
                }),
                ItemSpec::Clip(ClipSpec {
                    id: "b".to_owned(),
                    name: None,
                    media: "m".to_owned(),
                    take: TakeSpec::Whole,
                    stream: None,
                    start: third,
                    duration: 2.0 * third,
                    source_start: third,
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
            ],
        }],
    };
    let (doc1, _, changed1) = apply_spec(&doc0, &spec).expect("apply");
    assert!(changed1);
    let json = serde_json::to_string(&read_spec(&doc1).expect("read")).expect("json");
    let reparsed: EditSpec = serde_json::from_str(&json).expect("parse");
    let (_, _, changed2) = apply_spec(&doc1, &reparsed).expect("reapply");
    assert!(
        !changed2,
        "fractional 1/3s timestamps must round-trip with zero drift"
    );
}

#[test]
fn validation_errors_point_to_exact_offending_fields() {
    let catalogue = Catalogue::builtin();
    let filter_pkg = pick_package(concat_effects::Kind::Filter);
    let audio_pkg = pick_package(concat_effects::Kind::Audio);

    let mut media = BTreeMap::new();
    media.insert(
        "vid".to_owned(),
        MediaSpec {
            file: "/a.mp4".to_owned(),
            ..MediaSpec::default()
        },
    );
    media.insert(
        "img".to_owned(),
        MediaSpec {
            file: "/still.png".to_owned(),
            ..MediaSpec::default()
        },
    );
    media.insert(
        "unused".to_owned(),
        MediaSpec {
            file: "/unused.wav".to_owned(),
            ..MediaSpec::default()
        },
    );

    let mut known_media = BTreeMap::new();
    known_media.insert(
        "vid".to_owned(),
        fake_media("/a.mp4", MediaKind::Video, Some(2.0)),
    );
    known_media.insert(
        "img".to_owned(),
        fake_media("/still.png", MediaKind::Image, None),
    );
    known_media.insert(
        "unused".to_owned(),
        fake_media("/unused.wav", MediaKind::Audio, Some(4.0)),
    );

    let bad = EditSpec {
        version: 99,
        seed: None,
        audio: None,
        video: Some(VideoSpec {
            name: Some("   ".to_owned()),
            width: 0,
            height: 99999,
            rate_num: 500,
            rate_den: 1,
            color_space: ColorSpaceSpec::Sdr,
            canvas: Some("not-a-color".to_owned()),
            background: Some(BackgroundSpec::Image {
                media: "vid".to_owned(),
            }),
            linkage: None,
        }),
        media,
        tracks: vec![
            TrackSpec {
                id: "V1".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![
                    // Clip 0: duration exceeds 2.0s media length, bad effect param, wrong kind filter.
                    ItemSpec::Clip(ClipSpec {
                        id: "c1".to_owned(),
                        name: None,
                        media: "vid".to_owned(),
                        take: TakeSpec::Whole,
                        stream: Some(99),
                        start: 0.0,
                        duration: 3.0,
                        source_start: 0.0,
                        speed: 1.0,
                        transform: Some(TransformSpec {
                            scale: 0.0,
                            ..TransformSpec::default()
                        }),
                        opacity: Some(1.5),
                        blend: None,
                        crop: Some(CropSpec {
                            left: 0.6,
                            right: 0.5,
                            top: 0.0,
                            bottom: 0.0,
                        }),
                        background: None,
                        audio: None,
                        effects: vec![
                            EffectSpec {
                                id: None,
                                package: filter_pkg.clone(),
                                enabled: true,
                                params: BTreeMap::from([
                                    ("intensity".to_owned(), 150.0),
                                    ("no_such_param".to_owned(), 1.0),
                                ]),
                                param_keyframes: BTreeMap::new(),
                            },
                            EffectSpec {
                                id: None,
                                package: audio_pkg.clone(),
                                enabled: true,
                                params: BTreeMap::new(),
                                param_keyframes: BTreeMap::new(),
                            },
                        ],
                        filters: Vec::new(),
                        cut_in: None,
                        keyframes: BTreeMap::from([(
                            KeyPropertySpec::Opacity,
                            vec![
                                KeyframeSpec {
                                    at: 1.0,
                                    value: 0.5,
                                    ease: None,
                                },
                                KeyframeSpec {
                                    at: 0.5,
                                    value: 0.8,
                                    ease: Some([1.5, 0.0, 0.5, 1.0]),
                                },
                            ],
                        )]),
                    }),
                    // Clip 1: overlaps c1, takes sound from still image.
                    ItemSpec::Clip(ClipSpec {
                        id: "c2".to_owned(),
                        name: None,
                        media: "img".to_owned(),
                        take: TakeSpec::Sound,
                        stream: None,
                        start: 1.0,
                        duration: 2.0,
                        source_start: 0.0,
                        speed: 20.0,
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
                    // Transition on lowest track (nothing beneath it).
                    ItemSpec::Transition(TransitionSpec {
                        id: "tr_bad".to_owned(),
                        name: None,
                        start: 5.0,
                        duration: 1.0,
                        package: "concat.does-not-exist".to_owned(),
                        enabled: true,
                        params: BTreeMap::new(),
                        param_keyframes: BTreeMap::new(),
                    }),
                ],
            },
            // Duplicate track id and duplicate item id.
            TrackSpec {
                id: "V1".to_owned(),
                role: None,
                visible: true,
                muted: false,
                items: vec![ItemSpec::Title(TitleSpec {
                    id: "c1".to_owned(),
                    name: None,
                    start: 0.0,
                    duration: -1.0,
                    text: "hi".to_owned(),
                    font_family: None,
                    font_size: Some(0.0),
                    font_weight: Some(50.0),
                    italic: false,
                    underline: false,
                    strikethrough: false,
                    color: Some("red".to_owned()),
                    text_opacity: None,
                    align: None,
                    case: None,
                    line_height: Some(0.2),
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
                    runs: vec![TextRunSpec {
                        start: 0,
                        end: 10,
                        color: None,
                        font_scale: None,
                        font_weight: None,
                        italic: None,
                        underline: None,
                        strikethrough: None,
                        stroke_color: None,
                    }],
                    transform: None,
                    opacity: None,
                    blend: None,
                    effects: Vec::new(),
                    keyframes: BTreeMap::new(),
                })],
            },
        ],
    };

    let report = validate(&bad, catalogue, &known_media);
    assert!(!report.valid);
    let paths: Vec<&str> = report.errors.iter().map(|e| e.path.as_str()).collect();
    for expected in [
        "version",
        "video.name",
        "video.width",
        "video.height",
        "video.rateNum",
        "video.canvas",
        "video.background.media",
        "tracks[0].items[0].duration",
        "tracks[0].items[0].stream",
        "tracks[0].items[0].transform.scale",
        "tracks[0].items[0].opacity",
        "tracks[0].items[0].crop",
        "tracks[0].items[0].effects[0].params.intensity",
        "tracks[0].items[0].effects[0].params.no_such_param",
        "tracks[0].items[0].effects[1].package",
        "tracks[0].items[0].keyframes.opacity[1].at",
        "tracks[0].items[0].keyframes.opacity[1].ease",
        "tracks[0].items[1].start",
        "tracks[0].items[1].take",
        "tracks[0].items[1].speed",
        "tracks[0].items[2].package",
        "tracks[0].items[2]",
        "tracks[1].id",
        "tracks[1].items[0].id",
        "tracks[1].items[0].duration",
        "tracks[1].items[0].fontSize",
        "tracks[1].items[0].fontWeight",
        "tracks[1].items[0].color",
        "tracks[1].items[0].lineHeight",
        "tracks[1].items[0].runs[0]",
    ] {
        assert!(
            paths.contains(&expected),
            "expected diagnostic at `{expected}`, got paths: {paths:#?}"
        );
    }

    // Unused media is reported as a warning, not an error.
    assert!(
        report
            .warnings
            .iter()
            .any(|w| w.path == "media.unused" && w.code == "unused_media"),
        "expected unused_media warning, got {:?}",
        report.warnings
    );

    // Probe failure is reported at media.<key>.file and leaves doc untouched.
    let doc0 = fresh_doc();
    let mut missing_spec = EditSpec::default();
    missing_spec.media.insert(
        "bad_clip".to_owned(),
        MediaSpec {
            file: "/nonexistent.missing".to_owned(),
            ..MediaSpec::default()
        },
    );
    let err = apply_spec(&doc0, &missing_spec).expect_err("must fail on missing media");
    match err {
        SpecError::Validation(diags) => {
            assert!(
                diags
                    .iter()
                    .any(|d| d.path == "media.bad_clip.file" && d.code == "media_probe_failed"),
                "got {diags:?}"
            );
        }
        other => panic!("expected Validation error, got {other:?}"),
    }
    let _ = TickLen::ONE;
}

#[test]
fn unknown_json_fields_are_rejected_and_omitted_video_preserves_settings() {
    // Typo in JSON field name fails deserialization loudly rather than silently dropping.
    let typo_json = r#"{
        "version": 1,
        "tracks": [{ "id": "V1", "items": [{ "kind": "title", "id": "t1", "start": 0, "duartion": 2, "text": "Hi" }] }]
    }"#;
    assert!(
        serde_json::from_str::<EditSpec>(typo_json).is_err(),
        "unknown field `duartion` must be rejected"
    );

    // Omitting `video` preserves existing sequence settings; clearing `background` resets it.
    let doc0 = fresh_doc();
    let spec1 = sample_full_spec();
    let (doc1, _, _) = apply_spec(&doc0, &spec1).expect("v1");

    let mut spec_no_video = spec1.clone();
    spec_no_video.video = None;
    let (doc2, out2, changed2) = apply_spec(&doc1, &spec_no_video).expect("no video");
    assert!(
        !changed2,
        "omitting video must not alter existing sequence settings"
    );
    assert!(!out2.summary.video_updated);
    assert_eq!(doc2.revision(), doc1.revision());

    let mut spec_clear_bg = spec1.clone();
    if let Some(ref mut v) = spec_clear_bg.video {
        v.background = None;
    }
    let (doc3, out3, changed3) = apply_spec(&doc2, &spec_clear_bg).expect("clear bg");
    assert!(changed3);
    assert!(out3.summary.video_updated);
    let read3 = read_spec(&doc3).expect("read3");
    assert!(read3.video.unwrap().background.is_none());
}

#[test]
fn seed_track_roles_and_audio_finish_round_trip_and_validate() {
    let doc0 = fresh_doc();
    let mut spec = sample_full_spec();
    spec.seed = Some(42_007);
    spec.tracks[0].role = Some(TrackRole::Speech);
    spec.tracks[4].role = Some(TrackRole::Music);
    spec.audio = Some(AudioFinishSpec {
        normalize: Some(LoudnessSpec {
            enabled: true,
            target_lufs: -14.0,
            true_peak_dbtp: -1.0,
            max_gain_db: 24.0,
        }),
        ducking: Some(DuckingSpec {
            enabled: true,
            speech_tracks: vec!["V1".to_owned()],
            ducked_tracks: Vec::new(),
            threshold_db: -32.0,
            reduction_db: -12.0,
            attack_ms: 30.0,
            hold_ms: 120.0,
            release_ms: 300.0,
            lookahead_ms: 20.0,
        }),
    });

    let (doc1, _out1, changed1) = apply_spec(&doc0, &spec).expect("apply M4 spec");
    assert!(changed1);
    assert_eq!(load_seed(&doc1), Some(42_007));
    assert_eq!(load_audio_finish(&doc1), spec.audio);

    // Second apply is a strict zero-change no-op.
    let (doc2, out2, changed2) = apply_spec(&doc1, &spec).expect("re-apply M4 spec");
    assert!(!changed2, "M4 metadata must be idempotent");
    assert!(out2.summary.is_empty());
    assert_eq!(doc2.revision(), doc1.revision());

    // File save + reload preserves seed, track roles, and audio finish.
    let bytes = concat_doc::file::write(&doc1);
    let reopened = concat_doc::file::read(bytes.as_bytes())
        .expect("reopen")
        .document;
    let read = read_spec(&reopened).expect("read back");
    assert_eq!(read.seed, Some(42_007));
    assert_eq!(read.tracks[0].role, Some(TrackRole::Speech));
    assert_eq!(read.tracks[4].role, Some(TrackRole::Music));
    assert_eq!(read.audio, spec.audio);

    // Track-index resolution for ducking picks V1 (index 0) as speech and A1 (index 4) as ducked.
    let seq_id = reopened.tables().view.showing.expect("active sequence");
    let duck = read.audio.as_ref().unwrap().ducking.as_ref().unwrap();
    let (speech, ducked) = resolve_ducking_track_indices(reopened.tables(), seq_id, duck);
    assert_eq!(speech, vec![0]);
    assert_eq!(ducked, vec![4]);

    // Clearing seed / roles / audio updates the document cleanly.
    let mut cleared = spec.clone();
    cleared.seed = None;
    cleared.audio = None;
    cleared.tracks[0].role = None;
    cleared.tracks[4].role = None;
    let (doc3, _, changed3) = apply_spec(&doc1, &cleared).expect("clear M4 fields");
    assert!(changed3);
    assert_eq!(load_seed(&doc3), None);
    assert_eq!(load_audio_finish(&doc3), None);
    let read3 = read_spec(&doc3).expect("read cleared");
    assert_eq!(read3.tracks[0].role, None);
    assert_eq!(read3.tracks[4].role, None);

    // Validation catches out-of-range loudness/ducking values and unknown/conflicting tracks.
    let catalogue = Catalogue::builtin();
    let mut known = BTreeMap::new();
    known.insert(
        "shot_a".to_owned(),
        fake_media("/media/a.mp4", MediaKind::Video, Some(5.0)),
    );
    known.insert(
        "shot_b".to_owned(),
        fake_media("/media/b.mp4", MediaKind::Video, Some(5.0)),
    );
    known.insert(
        "bgm".to_owned(),
        fake_media("/media/bgm.wav", MediaKind::Audio, Some(10.0)),
    );
    known.insert(
        "bg_still".to_owned(),
        fake_media("/media/bg.png", MediaKind::Image, None),
    );

    let mut invalid = spec.clone();
    invalid.audio = Some(AudioFinishSpec {
        normalize: Some(LoudnessSpec {
            enabled: true,
            target_lufs: -2.0,
            true_peak_dbtp: 1.0,
            max_gain_db: 24.0,
        }),
        ducking: Some(DuckingSpec {
            enabled: true,
            speech_tracks: vec!["NO_SUCH_TRACK".to_owned(), "V1".to_owned()],
            ducked_tracks: vec!["V1".to_owned()],
            threshold_db: -32.0,
            reduction_db: 5.0,
            attack_ms: 30.0,
            hold_ms: 120.0,
            release_ms: 300.0,
            lookahead_ms: 20.0,
        }),
    });
    let report = validate(&invalid, catalogue, &known);
    assert!(!report.valid);
    let paths: Vec<&str> = report.errors.iter().map(|e| e.path.as_str()).collect();
    for expected in [
        "audio.normalize",
        "audio.ducking",
        "audio.ducking.speechTracks[0]",
        "audio.ducking.duckedTracks[0]",
    ] {
        assert!(
            paths.contains(&expected),
            "expected diagnostic `{expected}`, got {paths:#?}"
        );
    }

    // Enabling ducking without any speech track emits a warning.
    let mut no_speech = spec.clone();
    no_speech.tracks[0].role = None;
    no_speech.audio = Some(AudioFinishSpec {
        normalize: None,
        ducking: Some(DuckingSpec {
            enabled: true,
            ..DuckingSpec::default()
        }),
    });
    let warn_report = validate(&no_speech, catalogue, &known);
    assert!(warn_report.valid);
    assert!(
        warn_report
            .warnings
            .iter()
            .any(|w| w.path == "audio.ducking" && w.code == "no_speech_tracks"),
        "expected no_speech_tracks warning, got {:?}",
        warn_report.warnings
    );
}

#[test]
fn overlay_media_options_round_trip_idempotently_and_validate() {
    let doc0 = fresh_doc();
    let mut spec = EditSpec {
        version: SPEC_VERSION,
        video: Some(VideoSpec {
            name: Some("Overlays".to_owned()),
            width: 1280,
            height: 720,
            rate_num: 30,
            rate_den: 1,
            color_space: ColorSpaceSpec::Sdr,
            canvas: None,
            background: None,
            linkage: None,
        }),
        ..EditSpec::default()
    };
    spec.media.insert(
        "fire".to_owned(),
        MediaSpec {
            file: "overlay:noto.fire".to_owned(),
            size: Some(256),
            looping: Some(true),
            ..MediaSpec::default()
        },
    );
    spec.media.insert(
        "icon".to_owned(),
        MediaSpec {
            file: "overlay:lucide.sparkles".to_owned(),
            color: Some("#00ff88".to_owned()),
            size: Some(128),
            ..MediaSpec::default()
        },
    );
    spec.media.insert(
        "seq".to_owned(),
        MediaSpec {
            file: "/tmp/frames/frame_%04d.png".to_owned(),
            fps: Some(12.0),
            looping: Some(true),
            ..MediaSpec::default()
        },
    );

    assert_eq!(
        spec.media["fire"].resolved_path(),
        "overlay:noto.fire?loop=true&size=256"
    );
    assert_eq!(
        spec.media["icon"].resolved_path(),
        "overlay:lucide.sparkles?color=%2300ff88&size=128"
    );
    assert_eq!(
        spec.media["seq"].resolved_path(),
        "overlay-file:/tmp/frames/frame_%2504d.png?fps=12&loop=true"
    );

    let (doc1, _out1, changed1) = apply_spec(&doc0, &spec).expect("apply overlays");
    assert!(changed1);
    let read1 = read_spec(&doc1).expect("read back");
    assert_eq!(read1.media["fire"], spec.media["fire"]);
    assert_eq!(read1.media["icon"], spec.media["icon"]);
    assert_eq!(read1.media["seq"], spec.media["seq"]);

    // Second apply of read-back spec is a strict zero-diff no-op.
    let (_doc2, out2, changed2) = apply_spec(&doc1, &read1).expect("re-apply read-back");
    assert!(
        !changed2,
        "overlay MediaSpec must round-trip with zero diff"
    );
    assert!(out2.summary.is_empty());

    // Invalid overlay options produce exact field-path diagnostics.
    let mut bad = EditSpec::default();
    bad.media.insert(
        "broken".to_owned(),
        MediaSpec {
            file: "overlay:lucide.sparkles".to_owned(),
            color: Some("not-a-hex".to_owned()),
            fps: Some(0.0),
            size: Some(0),
            ..MediaSpec::default()
        },
    );
    let report = validate(&bad, Catalogue::builtin(), &BTreeMap::new());
    assert!(!report.valid);
    let paths: Vec<&str> = report.errors.iter().map(|e| e.path.as_str()).collect();
    for expected in [
        "media.broken.color",
        "media.broken.fps",
        "media.broken.size",
    ] {
        assert!(
            paths.contains(&expected),
            "expected diagnostic `{expected}`, got {paths:#?}"
        );
    }
}
