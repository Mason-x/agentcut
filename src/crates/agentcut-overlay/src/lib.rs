// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Frame-accurate overlay engine for agentcut:
//! - **Lottie** (`.json`) vector animations via `velato` + `vello` (`wgpu`)
//! - **APNG** (`.apng` and animated `.png`) with exact `DisposeOp`/`BlendOp` compositing
//! - **Image sequences** (directories, printf patterns like `frame_%04d.png`, and `.seq.json`)
//! - **SVG icons** (`resvg`) with `currentColor` tinting and straight-alpha output
//! - **Curated commercially-licensed overlay catalogue**: Google Noto Emoji Animation
//!   (CC-BY-4.0 Lottie), Microsoft Fluent UI Animated Emoji (MIT APNG), and Iconify
//!   SVG icon sets (`lucide` ISC, `tabler` MIT, `mdi` Apache-2.0), plus user imports
//!   enforced by the commercial licence policy.

pub mod apng;
pub mod catalogue;
pub mod decoder;
pub mod lottie;
pub mod sequence;
pub mod svg;
pub mod types;
pub mod util;

pub use catalogue::{
    ResolvedAsset, import_overlay, list_overlays, resolve_catalogue_asset, set_user_dir, user_dir,
};
pub use decoder::{OverlayDecoder, OverlayProvider, register};
pub use types::{
    OVERLAY_CATALOGUE_PREFIX, OVERLAY_FILE_PREFIX, OverlayAssetInfo, OverlayError,
    OverlayImportOptions, OverlayKind, OverlayLicence, OverlayOptions, OverlayTarget,
    format_overlay_uri, parse_overlay_uri,
};

#[cfg(test)]
mod tests {
    use super::*;
    use concat_core::time::{FrameRate, Rational};
    use concat_effects::licence::check_licence;
    use concat_media::{DecodeOptions, Decoder, FrameSource, SeekableSource};

    /// Encodes a synthetic multi-frame APNG where each frame fills the whole
    /// canvas with a distinct solid RGBA colour (for exact frame-landing tests).
    fn make_solid_apng(width: u32, height: u32, frames: &[([u8; 4], u16, u16)]) -> Vec<u8> {
        let mut out = Vec::new();
        let mut encoder = png::Encoder::new(&mut out, width, height);
        encoder.set_color(png::ColorType::Rgba);
        encoder.set_depth(png::BitDepth::Eight);
        encoder
            .set_animated(frames.len() as u32, 0)
            .expect("set_animated");
        let mut writer = encoder.write_header().expect("write_header");
        for &(rgba, dnum, dden) in frames {
            writer.set_frame_delay(dnum, dden).expect("set_frame_delay");
            let mut pixels = Vec::with_capacity((width * height * 4) as usize);
            for _ in 0..(width * height) {
                pixels.extend_from_slice(&rgba);
            }
            writer.write_image_data(&pixels).expect("write_image_data");
        }
        writer.finish().expect("finish");
        out
    }

    /// Minimal Lottie animation with a solid square that moves from x=16 at
    /// frame 0 to x=112 at frame 30 on a 128x128 30fps canvas.
    fn make_moving_lottie() -> String {
        serde_json::json!({
            "v": "5.7.4",
            "fr": 30,
            "ip": 0,
            "op": 30,
            "w": 128,
            "h": 128,
            "nm": "MovingSquare",
            "ddd": 0,
            "assets": [],
            "layers": [{
                "ddd": 0,
                "ind": 1,
                "ty": 4,
                "nm": "Box",
                "sr": 1,
                "ks": {
                    "o": { "a": 0, "k": 100 },
                    "r": { "a": 0, "k": 0 },
                    "p": {
                        "a": 1,
                        "k": [
                            { "t": 0, "s": [16, 64, 0], "e": [112, 64, 0] },
                            { "t": 30, "s": [112, 64, 0] }
                        ]
                    },
                    "a": { "a": 0, "k": [0, 0, 0] },
                    "s": { "a": 0, "k": [100, 100, 100] }
                },
                "ao": 0,
                "shapes": [{
                    "ty": "gr",
                    "it": [
                        {
                            "ty": "rc",
                            "d": 1,
                            "s": { "a": 0, "k": [24, 24] },
                            "p": { "a": 0, "k": [0, 0] },
                            "r": { "a": 0, "k": 0 }
                        },
                        {
                            "ty": "fl",
                            "c": { "a": 0, "k": [1, 0.2, 0.1, 1] },
                            "o": { "a": 0, "k": 100 },
                            "r": 1
                        },
                        {
                            "ty": "tr",
                            "p": { "a": 0, "k": [0, 0] },
                            "a": { "a": 0, "k": [0, 0] },
                            "s": { "a": 0, "k": [100, 100] },
                            "r": { "a": 0, "k": 0 },
                            "o": { "a": 0, "k": 100 }
                        }
                    ]
                }],
                "ip": 0,
                "op": 30,
                "st": 0
            }]
        })
        .to_string()
    }

    #[test]
    fn every_builtin_overlay_passes_licence_policy_and_renders() {
        register();
        let all = list_overlays(None, None, None);
        assert!(
            all.len() >= 68,
            "expected >= 68 built-in overlays, got {}",
            all.len()
        );

        let mut lottie_n = 0;
        let mut apng_n = 0;
        let mut svg_n = 0;

        for item in &all {
            assert!(item.builtin);
            check_licence(&item.id, &item.licence.to_engine_licence()).unwrap_or_else(|e| {
                panic!("built-in overlay `{}` failed licence policy: {e}", item.id)
            });
            match item.kind {
                OverlayKind::Lottie => lottie_n += 1,
                OverlayKind::Apng => apng_n += 1,
                OverlayKind::Svg => svg_n += 1,
                OverlayKind::Sequence => {}
            }
        }
        assert_eq!(lottie_n, 16, "16 Noto Lottie emojis");
        assert_eq!(apng_n, 4, "4 Fluent APNG emojis");
        assert_eq!(svg_n, 48, "48 Iconify SVG icons");

        // Verify representative built-in assets of every kind probe and render non-empty alpha.
        for uri in [
            "overlay:noto.fire?size=128",
            "overlay:noto.rocket?size=128&loop=true",
            "overlay:fluent.fire?size=128",
            "overlay:fluent.high-voltage?size=128&loop=true",
            "overlay:lucide.sparkles?color=%23ffcc00&size=128",
            "overlay:tabler.crown?color=%2300ff88&size=128",
            "overlay:mdi.check-decagram?color=%2333aaff&size=128",
        ] {
            let info =
                concat_media::probe(uri).unwrap_or_else(|e| panic!("probe({uri}) failed: {e}"));
            let video = info.video.expect("video stream");
            assert_eq!((video.width, video.height), (128, 128), "size for {uri}");

            let mut dec = Decoder::open(uri, &DecodeOptions::default().scaled_to(128, 128))
                .unwrap_or_else(|e| panic!("open({uri}) failed: {e}"));
            let frame = dec.next_frame().expect("decode").expect("non-empty frame");
            assert_eq!((frame.width(), frame.height()), (128, 128));
            let visible_px = frame.pixels().chunks_exact(4).filter(|p| p[3] > 20).count();
            assert!(
                visible_px > 50,
                "{uri} rendered too few visible pixels ({visible_px})"
            );
        }
    }

    #[test]
    fn apng_decoder_lands_exact_frames_and_loops() {
        register();
        let dir = tempfile::tempdir().expect("tempdir");
        let path = dir.path().join("tri.png"); // intentional .png extension to verify acTL sniffing
        let bytes = make_solid_apng(
            16,
            16,
            &[
                ([255, 0, 0, 255], 1, 10), // [0.0, 0.1): red
                ([0, 255, 0, 255], 1, 10), // [0.1, 0.2): green
                ([0, 0, 255, 255], 1, 10), // [0.2, 0.3): blue
            ],
        );
        std::fs::write(&path, bytes).expect("write apng");
        assert!(apng::is_apng_file(&path));

        let info = concat_media::probe(&path).expect("probe apng");
        let video = info.video.expect("video");
        assert_eq!(video.codec, "apng");
        assert!((info.duration.expect("dur").as_f64() - 0.3).abs() < 1e-4);

        let mut dec = Decoder::open(
            &path,
            &DecodeOptions::default().at_rate(FrameRate::new(Rational::from_int(10))),
        )
        .expect("open apng");
        let f0 = dec.next_frame().unwrap().unwrap();
        let f1 = dec.next_frame().unwrap().unwrap();
        let f2 = dec.next_frame().unwrap().unwrap();
        assert_eq!(f0.pixel(8, 8), Some([255, 0, 0, 255]));
        assert_eq!(f1.pixel(8, 8), Some([0, 255, 0, 255]));
        assert_eq!(f2.pixel(8, 8), Some([0, 0, 255, 255]));

        // Random seek lands on exact frame.
        dec.seek(Rational::new(1, 10)).expect("seek");
        let sought = dec.next_frame().unwrap().unwrap();
        assert_eq!(sought.pixel(8, 8), Some([0, 255, 0, 255]));
    }

    #[test]
    fn lottie_animation_moves_deterministically_frame_by_frame() {
        register();
        let dir = tempfile::tempdir().expect("tempdir");
        let path = dir.path().join("move.json");
        std::fs::write(&path, make_moving_lottie()).expect("write lottie");
        assert!(lottie::is_lottie_file(&path));

        let mut dec = Decoder::open(&path, &DecodeOptions::default().at_rate(FrameRate::THIRTY))
            .expect("open lottie");
        let f0 = dec.next_frame().unwrap().unwrap();
        // At t=0 (x=16): pixel at (16, 64) is red-orange opaque; (100, 64) is transparent.
        let p_left_0 = f0.pixel(16, 64).unwrap();
        let p_right_0 = f0.pixel(100, 64).unwrap();
        assert!(
            p_left_0[3] > 200 && p_left_0[0] > 200,
            "t=0 left: {p_left_0:?}"
        );
        assert_eq!(
            p_right_0[3], 0,
            "t=0 right must be transparent: {p_right_0:?}"
        );

        // Seek to t=0.5s (frame 15 -> x=64, center).
        dec.seek(Rational::new(1, 2)).expect("seek mid");
        let f15 = dec.next_frame().unwrap().unwrap();
        let p_mid_15 = f15.pixel(64, 64).unwrap();
        let p_left_15 = f15.pixel(16, 64).unwrap();
        assert!(
            p_mid_15[3] > 200 && p_mid_15[0] > 200,
            "t=0.5 mid: {p_mid_15:?}"
        );
        assert_eq!(p_left_15[3], 0, "t=0.5 left must now be transparent");

        // Re-seeking to t=0.5s produces bit-identical pixels.
        dec.seek(Rational::new(1, 2)).expect("seek mid again");
        let f15_b = dec.next_frame().unwrap().unwrap();
        assert_eq!(
            f15.pixels(),
            f15_b.pixels(),
            "Lottie render must be deterministic"
        );
    }

    #[test]
    fn image_sequence_pattern_and_directory_decode_in_natural_order() {
        register();
        let dir = tempfile::tempdir().expect("tempdir");
        let colors = [[255, 0, 0, 255], [0, 255, 0, 255], [0, 0, 255, 255]];
        for (idx, rgba) in colors.iter().enumerate() {
            let p = dir.path().join(format!("frame_{:04}.png", idx + 1));
            let mut img = image::RgbaImage::new(16, 16);
            for px in img.pixels_mut() {
                *px = image::Rgba(*rgba);
            }
            img.save(&p).expect("save png");
        }
        let pattern = dir.path().join("frame_%04d.png");
        let uri = format_overlay_uri(
            &OverlayTarget::File(pattern),
            &OverlayOptions {
                fps: Some(10.0),
                looping: Some(true),
                ..Default::default()
            },
        );
        let mut dec = Decoder::open(
            &uri,
            &DecodeOptions::default().at_rate(FrameRate::new(Rational::from_int(10))),
        )
        .expect("open sequence");
        let f0 = dec.next_frame().unwrap().unwrap();
        let f1 = dec.next_frame().unwrap().unwrap();
        let f2 = dec.next_frame().unwrap().unwrap();
        let f3 = dec.next_frame().unwrap().unwrap(); // wraps back to frame 0!
        assert_eq!(f0.pixel(8, 8), Some([255, 0, 0, 255]));
        assert_eq!(f1.pixel(8, 8), Some([0, 255, 0, 255]));
        assert_eq!(f2.pixel(8, 8), Some([0, 0, 255, 255]));
        assert_eq!(f3.pixel(8, 8), Some([255, 0, 0, 255]));
    }

    #[test]
    fn svg_tinting_and_licence_policy_import_checks_hold() {
        let dir = tempfile::tempdir().expect("tempdir");
        let store_dir = dir.path().join("overlays");
        let svg_path = dir.path().join("dot.svg");
        std::fs::write(
            &svg_path,
            r#"<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect x="4" y="4" width="24" height="24" fill="currentColor"/></svg>"#,
        )
        .unwrap();

        // Disallowed NC licence must be rejected.
        let nc_err = import_overlay(
            &store_dir,
            &svg_path,
            &OverlayImportOptions {
                licence: Some(OverlayLicence {
                    spdx: "CC-BY-NC-4.0".to_owned(),
                    author: "Someone".to_owned(),
                    source: "https://example.com".to_owned(),
                    evidence: "page".to_owned(),
                    checked: "2026-12-07".to_owned(),
                }),
                ..Default::default()
            },
        )
        .expect_err("NC licence must fail");
        assert!(nc_err.to_string().contains("CC-BY-NC-4.0"), "{nc_err}");

        // Valid CC0 import succeeds and renders tinted green with transparent corner.
        let imported = import_overlay(
            &store_dir,
            &svg_path,
            &OverlayImportOptions {
                name: Some("Green Dot".to_owned()),
                licence: Some(OverlayLicence {
                    spdx: "CC0-1.0".to_owned(),
                    author: "Test".to_owned(),
                    source: "local".to_owned(),
                    evidence: "test".to_owned(),
                    checked: "2026-12-07".to_owned(),
                }),
                ..Default::default()
            },
        )
        .expect("import valid svg");
        assert_eq!(imported.len(), 1);
        assert_eq!(imported[0].id, "user.green-dot");

        let frame = svg::render_svg_bytes(
            &std::fs::read(&svg_path).unwrap(),
            None,
            Some((64, 64)),
            64,
            Some("#00ff66"),
        )
        .expect("render tinted svg");
        assert_eq!(frame.pixel(32, 32), Some([0, 255, 102, 255]));
        assert_eq!(frame.pixel(0, 0), Some([0, 0, 0, 0]));
    }

    #[test]
    fn vello_semi_transparent_lottie_is_straight_rgba8() {
        // Pure red rectangle at 50% opacity on transparent background.
        // Verifies Vello premultiplied readback is unpremultiplied cleanly to
        // straight RGBA8 (`r ~ 255, g ~ 0, b ~ 0, a ~ 128`) for `concat-render`.
        let lottie_json = r#"{
            "v": "5.7.0",
            "fr": 30,
            "ip": 0,
            "op": 10,
            "w": 64,
            "h": 64,
            "nm": "half_red",
            "ddd": 0,
            "assets": [],
            "layers": [{
                "ddd": 0,
                "ind": 1,
                "ty": 4,
                "nm": "box",
                "sr": 1,
                "ks": {
                    "o": { "a": 0, "k": 50 },
                    "r": { "a": 0, "k": 0 },
                    "p": { "a": 0, "k": [32, 32, 0] },
                    "a": { "a": 0, "k": [0, 0, 0] },
                    "s": { "a": 0, "k": [100, 100, 100] }
                },
                "ao": 0,
                "shapes": [{
                    "ty": "gr",
                    "it": [
                        { "ty": "rc", "d": 1, "s": { "a": 0, "k": [48, 48] }, "p": { "a": 0, "k": [0, 0] }, "r": { "a": 0, "k": 0 } },
                        { "ty": "fl", "c": { "a": 0, "k": [1, 0, 0, 1] }, "o": { "a": 0, "k": 100 } },
                        { "ty": "tr", "p": { "a": 0, "k": [0, 0] }, "a": { "a": 0, "k": [0, 0] }, "s": { "a": 0, "k": [100, 100] }, "r": { "a": 0, "k": 0 }, "o": { "a": 0, "k": 100 } }
                    ]
                }],
                "ip": 0,
                "op": 10,
                "st": 0
            }]
        }"#;
        let anim = lottie::LottieAnimation::from_slice(lottie_json.as_bytes())
            .expect("parse semi-transparent lottie");
        let frame = anim
            .render_frame(Rational::ZERO, 64, 64, false)
            .expect("render semi-transparent lottie");
        let center = frame.pixel(32, 32).expect("center pixel");
        let corner = frame.pixel(0, 0).expect("corner pixel");
        assert_eq!(corner, [0, 0, 0, 0], "corner must be transparent");
        assert!(
            center[0] >= 245
                && center[1] <= 5
                && center[2] <= 5
                && (120..=136).contains(&center[3]),
            "expected straight RGBA ~[255, 0, 0, 128], got {center:?}"
        );
    }
}
