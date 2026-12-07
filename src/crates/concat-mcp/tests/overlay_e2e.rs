// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! End-to-end MCP tests for M5 overlays:
//! - Built-in commercially-licensed overlay catalogue (`overlays_list`) across
//!   Noto Lottie (`CC-BY-4.0`), Fluent APNG (`MIT`), and Iconify Lucide / Tabler
//!   / MDI SVG icons (`ISC` / `MIT` / `Apache-2.0`).
//! - Commercial-use licence enforcement on `overlay_import` (rejects NC & GPL).
//! - Importing and placing all four overlay types (Lottie, APNG with `.png`
//!   extension sniffing, numbered PNG image sequence, tinted Iconify SVG) plus
//!   built-in Noto, Fluent, and Lucide assets via `spec_apply` (idempotent).
//! - Frame-exact verification ("overlays land on the right frame") in both
//!   `preview_frame` and the exported H.264 MP4, plus bit-identical final
//!   exports across repeated runs.

use std::io::{BufRead, BufReader, Write};
use std::path::Path;
use std::process::{Child, ChildStdin, ChildStdout, Command, Stdio};
use std::sync::mpsc;
use std::time::Duration;

use serde_json::{Value, json};

struct McpAgent {
    child: Child,
    input: ChildStdin,
    lines: mpsc::Receiver<Value>,
    next: i64,
}

impl McpAgent {
    fn spawn(home: &Path) -> Self {
        let mut command = Command::new(env!("CARGO_BIN_EXE_concat-mcp"));
        command
            .arg("headless")
            .env("HOME", home)
            .env("USERPROFILE", home)
            .env("APPDATA", home.join("AppData"))
            .env("LOCALAPPDATA", home.join("LocalAppData"))
            .env("XDG_CONFIG_HOME", home.join(".config"))
            .env("XDG_DATA_HOME", home.join(".local/share"))
            .env_remove("CONCAT_API_ADDRESS")
            .env_remove("CONCAT_API_TOKEN")
            .env_remove("CONCAT_MCP_ROOTS")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::inherit());
        let mut child = command.spawn().expect("concat-mcp starts");
        let input = child.stdin.take().expect("stdin");
        let output: ChildStdout = child.stdout.take().expect("stdout");
        let (send, lines) = mpsc::channel();
        std::thread::spawn(move || {
            for line in BufReader::new(output).lines() {
                let Ok(line) = line else { return };
                let value: Value = serde_json::from_str(&line)
                    .unwrap_or_else(|_| panic!("stdout carries only JSON-RPC: {line:?}"));
                if send.send(value).is_err() {
                    return;
                }
            }
        });
        let mut agent = Self {
            child,
            input,
            lines,
            next: 1,
        };
        let (_, welcome) = agent.ask(
            "initialize",
            json!({
                "protocolVersion": "2025-06-18",
                "capabilities": {},
                "clientInfo": { "name": "overlay-e2e", "version": "1" },
            }),
        );
        assert_eq!(welcome["result"]["protocolVersion"], "2025-06-18");
        agent.send(&json!({ "jsonrpc": "2.0", "method": "notifications/initialized" }));
        agent
    }

    fn send(&mut self, message: &Value) {
        writeln!(self.input, "{message}").expect("writes");
        self.input.flush().expect("flushes");
    }

    fn ask(&mut self, method: &str, params: Value) -> (Vec<Value>, Value) {
        let id = self.next;
        self.next += 1;
        self.send(&json!({ "jsonrpc": "2.0", "id": id, "method": method, "params": params }));
        let mut notes = Vec::new();
        loop {
            let line = self
                .lines
                .recv_timeout(Duration::from_secs(180))
                .expect("server answers");
            if line.get("id") == Some(&json!(id)) {
                return (notes, line);
            }
            notes.push(line);
        }
    }

    fn call_result(&mut self, tool: &str, arguments: Value) -> Value {
        let (_, reply) = self.ask(
            "tools/call",
            json!({ "name": tool, "arguments": arguments }),
        );
        assert!(reply.get("error").is_none(), "{tool} RPC error: {reply}");
        reply["result"].clone()
    }

    fn call_ok(&mut self, tool: &str, arguments: Value) -> Value {
        let result = self.call_result(tool, arguments);
        assert_ne!(
            result["isError"], true,
            "{tool} returned tool error: {result}"
        );
        let text = result["content"][0]["text"]
            .as_str()
            .expect("first content block is text");
        serde_json::from_str(text).unwrap_or_else(|_| json!(text))
    }

    fn export_and_wait(&mut self, args: Value) -> Value {
        let started = self.call_ok("export_start", args);
        let job = started["job"].as_str().expect("export job id").to_owned();
        let status = self.call_ok("export_wait", json!({ "job": job, "timeoutSeconds": 180 }));
        assert_eq!(
            status["state"], "done",
            "expected export to finish cleanly, got {status}"
        );
        status
    }
}

impl Drop for McpAgent {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

fn write_solid_png(path: &Path, width: u32, height: u32, rgba: [u8; 4]) {
    let file = std::fs::File::create(path).expect("create png");
    let mut encoder = png::Encoder::new(file, width, height);
    encoder.set_color(png::ColorType::Rgba);
    encoder.set_depth(png::BitDepth::Eight);
    let mut writer = encoder.write_header().expect("png header");
    let mut data = Vec::with_capacity((width * height * 4) as usize);
    for _ in 0..(width * height) {
        data.extend_from_slice(&rgba);
    }
    writer.write_image_data(&data).expect("png data");
}

fn write_solid_apng(path: &Path, width: u32, height: u32, frames: &[([u8; 4], u16, u16)]) {
    let file = std::fs::File::create(path).expect("create apng");
    let mut encoder = png::Encoder::new(file, width, height);
    encoder.set_color(png::ColorType::Rgba);
    encoder.set_depth(png::BitDepth::Eight);
    encoder
        .set_animated(frames.len() as u32, 0)
        .expect("set animated");
    let mut writer = encoder.write_header().expect("apng header");
    let mut buf = vec![0u8; (width * height * 4) as usize];
    for &(rgba, num, den) in frames {
        writer.set_frame_delay(num, den).expect("set frame delay");
        for px in buf.chunks_exact_mut(4) {
            px.copy_from_slice(&rgba);
        }
        writer.write_image_data(&buf).expect("write apng frame");
    }
    writer.finish().expect("finish apng");
}

fn read_png_rgba(path: &Path) -> (u32, u32, Vec<u8>) {
    let file = std::fs::File::open(path).expect("open png");
    let mut decoder = png::Decoder::new(file);
    decoder.set_transformations(png::Transformations::ALPHA);
    let mut reader = decoder.read_info().expect("read png info");
    let mut buf = vec![0u8; reader.output_buffer_size()];
    let info = reader.next_frame(&mut buf).expect("decode png");
    let bytes = &buf[..info.buffer_size()];
    let rgba = match info.color_type {
        png::ColorType::Rgba => bytes.to_vec(),
        png::ColorType::Rgb => bytes
            .chunks_exact(3)
            .flat_map(|c| [c[0], c[1], c[2], 255])
            .collect(),
        other => panic!("unexpected PNG color type: {other:?}"),
    };
    (info.width, info.height, rgba)
}

fn pixel_at(w: u32, rgba: &[u8], x: u32, y: u32) -> [u8; 4] {
    let off = ((y * w + x) * 4) as usize;
    [rgba[off], rgba[off + 1], rgba[off + 2], rgba[off + 3]]
}

fn box_has_non_backdrop(
    w: u32,
    rgba: &[u8],
    cx: u32,
    cy: u32,
    half: u32,
    backdrop: [u8; 3],
) -> usize {
    let mut count = 0;
    for y in (cy.saturating_sub(half))..=(cy + half) {
        for x in (cx.saturating_sub(half))..=(cx + half) {
            let p = pixel_at(w, rgba, x, y);
            let diff = p[0].abs_diff(backdrop[0]) as u32
                + p[1].abs_diff(backdrop[1]) as u32
                + p[2].abs_diff(backdrop[2]) as u32;
            if diff > 45 {
                count += 1;
            }
        }
    }
    count
}

fn moving_red_square_lottie() -> &'static str {
    // 128x128 @ 30 fps, 30 frames (1.0s): 32x32 pure-red square moving linearly
    // from x=16 at frame 0 (t=0.0s) to x=112 at frame 30 (t=1.0s), so at
    // t=0.5s (frame 15) it sits directly at x=64 (center).
    r#"{
        "v": "5.7.0",
        "fr": 30,
        "ip": 0,
        "op": 30,
        "w": 128,
        "h": 128,
        "nm": "moving_square",
        "ddd": 0,
        "assets": [],
        "layers": [{
            "ddd": 0,
            "ind": 1,
            "ty": 4,
            "nm": "box",
            "sr": 1,
            "ks": {
                "o": { "a": 0, "k": 100 },
                "r": { "a": 0, "k": 0 },
                "p": {
                    "a": 1,
                    "k": [
                        { "t": 0, "s": [16, 64, 0], "e": [112, 64, 0], "i": { "x": [0.5], "y": [0.5] }, "o": { "x": [0.5], "y": [0.5] } },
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
                    { "ty": "rc", "d": 1, "s": { "a": 0, "k": [32, 32] }, "p": { "a": 0, "k": [0, 0] }, "r": { "a": 0, "k": 0 } },
                    { "ty": "fl", "c": { "a": 0, "k": [1, 0, 0, 1] }, "o": { "a": 0, "k": 100 } },
                    { "ty": "tr", "p": { "a": 0, "k": [0, 0] }, "a": { "a": 0, "k": [0, 0] }, "s": { "a": 0, "k": [100, 100] }, "r": { "a": 0, "k": 0 }, "o": { "a": 0, "k": 100 } }
                ]
            }],
            "ip": 0,
            "op": 30,
            "st": 0
        }]
    }"#
}

fn assert_rgb_close(label: &str, got: [u8; 4], want: [u8; 3], tol: u8) {
    assert!(
        got[0].abs_diff(want[0]) <= tol
            && got[1].abs_diff(want[1]) <= tol
            && got[2].abs_diff(want[2]) <= tol,
        "{label}: expected RGB ~{want:?} (±{tol}), got {got:?}"
    );
}

#[test]
fn overlays_catalogue_import_and_frame_exact_preview_and_export() {
    let scratch = tempfile::tempdir().expect("tempdir");
    let home = scratch.path().join("home");
    let assets_dir = scratch.path().join("assets");
    std::fs::create_dir_all(&home).expect("mkdir home");
    std::fs::create_dir_all(&assets_dir).expect("mkdir assets");

    let mut agent = McpAgent::spawn(&home);

    // 1. Capabilities include "overlays".
    let version = agent.call_ok("concat_version", json!({}));
    let caps: Vec<&str> = version["capabilities"]
        .as_array()
        .expect("capabilities array")
        .iter()
        .filter_map(Value::as_str)
        .collect();
    assert!(
        caps.contains(&"overlays"),
        "expected `overlays` in {caps:?}"
    );

    // 2. Built-in curated catalogue lists Noto Lottie, Fluent APNG, and Iconify SVGs.
    let all = agent.call_ok("overlays_list", json!({}));
    let items = all.as_array().expect("overlays array");
    assert!(
        items.len() >= 68,
        "expected >= 68 built-in overlays, got {}",
        items.len()
    );
    let find_id = |id: &str| {
        items
            .iter()
            .find(|v| v["id"] == id)
            .unwrap_or_else(|| panic!("missing built-in overlay `{id}`"))
    };
    let noto_fire = find_id("noto.fire");
    assert_eq!(noto_fire["kind"], "lottie");
    assert_eq!(noto_fire["licence"]["spdx"], "CC-BY-4.0");
    assert_eq!(noto_fire["licence"]["author"], "Google");

    let fluent_fire = find_id("fluent.fire");
    assert_eq!(fluent_fire["kind"], "apng");
    assert_eq!(fluent_fire["licence"]["spdx"], "MIT");

    let lucide_sparkles = find_id("lucide.sparkles");
    assert_eq!(lucide_sparkles["kind"], "svg");
    assert_eq!(lucide_sparkles["licence"]["spdx"], "ISC");

    let filtered = agent.call_ok(
        "overlays_list",
        json!({ "kind": "svg", "collection": "tabler", "query": "crown" }),
    );
    assert!(
        filtered
            .as_array()
            .expect("filtered array")
            .iter()
            .any(|v| v["id"] == "tabler.crown"),
        "filtered search should return tabler.crown: {filtered}"
    );

    // 3. Prepare synthetic assets for all four overlay formats.
    let lottie_path = assets_dir.join("moving_square.json");
    std::fs::write(&lottie_path, moving_red_square_lottie()).expect("write lottie");

    // 3-frame APNG saved with `.png` extension to verify acTL chunk sniffing:
    // [0.0, 0.1) red, [0.1, 0.2) green, [0.2, 0.3) blue.
    let apng_path = assets_dir.join("rgb_apng.png");
    write_solid_apng(
        &apng_path,
        64,
        64,
        &[
            ([255, 0, 0, 255], 1, 10),
            ([0, 255, 0, 255], 1, 10),
            ([0, 0, 255, 255], 1, 10),
        ],
    );

    // 3-frame numbered PNG sequence (`frame_%04d.png`):
    // frame 0 yellow, frame 1 cyan, frame 2 magenta.
    let seq_dir = assets_dir.join("ycm_seq");
    std::fs::create_dir_all(&seq_dir).expect("mkdir seq");
    write_solid_png(&seq_dir.join("frame_0001.png"), 64, 64, [255, 255, 0, 255]);
    write_solid_png(&seq_dir.join("frame_0002.png"), 64, 64, [0, 255, 255, 255]);
    write_solid_png(&seq_dir.join("frame_0003.png"), 64, 64, [255, 0, 255, 255]);
    let seq_pattern = seq_dir.join("frame_%04d.png");

    // Custom Iconify JSON icon set (MIT) with centered `currentColor` square.
    let iconify_path = assets_dir.join("brand.json");
    std::fs::write(
        &iconify_path,
        serde_json::to_string_pretty(&json!({
            "prefix": "brand",
            "width": 24,
            "height": 24,
            "info": {
                "name": "Brand Test",
                "author": { "name": "Test Author", "url": "https://example.com" },
                "license": { "title": "MIT", "spdx": "MIT", "url": "https://opensource.org/licenses/MIT" }
            },
            "icons": {
                "dot": {
                    "body": "<rect x=\"6\" y=\"6\" width=\"12\" height=\"12\" fill=\"currentColor\"/>"
                }
            }
        }))
        .unwrap(),
    )
    .expect("write iconify json");

    // Disallowed licences must be rejected loudly.
    let nc_reject = agent.call_result(
        "overlay_import",
        json!({
            "file": lottie_path.to_string_lossy(),
            "name": "Rejected NC",
            "licence": {
                "spdx": "CC-BY-NC-4.0",
                "author": "Someone",
                "source": "https://example.com",
                "evidence": "test",
                "checked": "2026-12-07"
            }
        }),
    );
    assert_eq!(nc_reject["isError"], true, "CC-BY-NC must be rejected");

    let gpl_iconify = assets_dir.join("bad_gpl.json");
    std::fs::write(
        &gpl_iconify,
        serde_json::to_string(&json!({
            "prefix": "badgpl",
            "width": 24,
            "height": 24,
            "info": { "license": { "spdx": "GPL-3.0-only", "url": "https://gnu.org" } },
            "icons": { "x": { "body": "<rect width=\"24\" height=\"24\" fill=\"currentColor\"/>" } }
        }))
        .unwrap(),
    )
    .unwrap();
    let gpl_reject = agent.call_result(
        "overlay_import",
        json!({ "file": gpl_iconify.to_string_lossy() }),
    );
    assert_eq!(
        gpl_reject["isError"], true,
        "GPL-3.0-only Iconify pack must be rejected"
    );

    // Import all four compliant overlays.
    let cc0 = json!({
        "spdx": "CC0-1.0",
        "author": "agentcut test",
        "source": "local:test",
        "evidence": "synthetic",
        "checked": "2026-12-07"
    });
    let imp_lottie = agent.call_ok(
        "overlay_import",
        json!({ "file": lottie_path.to_string_lossy(), "name": "Moving Square", "licence": cc0 }),
    );
    assert_eq!(imp_lottie[0]["id"], "user.moving-square");

    let imp_apng = agent.call_ok(
        "overlay_import",
        json!({ "file": apng_path.to_string_lossy(), "name": "RGB APNG", "licence": cc0 }),
    );
    assert_eq!(imp_apng[0]["id"], "user.rgb-apng");

    let imp_seq = agent.call_ok(
        "overlay_import",
        json!({ "file": seq_pattern.to_string_lossy(), "name": "YCM Seq", "fps": 10.0, "licence": cc0 }),
    );
    assert_eq!(imp_seq[0]["id"], "user.ycm-seq");

    let imp_brand = agent.call_ok(
        "overlay_import",
        json!({ "file": iconify_path.to_string_lossy() }),
    );
    assert_eq!(imp_brand[0]["id"], "brand.dot");

    // 4. Build a 640x360 @ 30fps project (0.6s = 18 frames) with dark-grey backdrop
    //    and all 4 synthetic quadrant overlays + 3 built-in overlays down the center.
    let backdrop_path = assets_dir.join("backdrop.png");
    let backdrop_rgb = [32u8, 32, 32];
    write_solid_png(&backdrop_path, 640, 360, [32, 32, 32, 255]);

    let project_root = home.join("projects");
    let out_dir = home.join("out");
    std::fs::create_dir_all(&project_root).unwrap();
    std::fs::create_dir_all(&out_dir).unwrap();

    let created = agent.call_ok(
        "project_create",
        json!({ "location": project_root.to_string_lossy(), "name": "OverlayTest" }),
    );
    let project_path = created["path"]
        .as_str()
        .map(str::to_owned)
        .unwrap_or_else(|| {
            project_root
                .join("OverlayTest")
                .to_string_lossy()
                .into_owned()
        });

    let spec = json!({
        "version": 1,
        "seed": 7,
        "video": { "name": "OverlayGrid", "width": 640, "height": 360, "rateNum": 30, "rateDen": 1 },
        "media": {
            "bg": { "file": backdrop_path.to_string_lossy() },
            "apng_quad": { "file": "overlay:user.rgb-apng", "loop": true },
            "seq_quad": { "file": "overlay:user.ycm-seq", "fps": 10.0, "loop": true },
            "lottie_quad": { "file": "overlay:user.moving-square", "size": 128 },
            "svg_quad": { "file": "overlay:brand.dot", "color": "#00ff88", "size": 128 },
            "noto_fire": { "file": "overlay:noto.fire", "loop": true, "size": 128 },
            "lucide_icon": { "file": "overlay:lucide.sparkles", "color": "#ffcc00", "size": 128 },
            "fluent_fire": { "file": "overlay:fluent.fire", "loop": true, "size": 128 }
        },
        "tracks": [
            {
                "id": "V_bg",
                "items": [{ "kind": "clip", "id": "bg1", "media": "bg", "start": 0.0, "duration": 0.6 }]
            },
            {
                "id": "V_apng",
                "items": [{
                    "kind": "clip", "id": "c_apng", "media": "apng_quad", "start": 0.0, "duration": 0.6,
                    "transform": { "offsetX": -0.25, "offsetY": -0.25, "scale": 0.4 }
                }]
            },
            {
                "id": "V_seq",
                "items": [{
                    "kind": "clip", "id": "c_seq", "media": "seq_quad", "start": 0.0, "duration": 0.6,
                    "transform": { "offsetX": 0.25, "offsetY": -0.25, "scale": 0.4 }
                }]
            },
            {
                "id": "V_lottie",
                "items": [{
                    "kind": "clip", "id": "c_lottie", "media": "lottie_quad", "start": 0.0, "duration": 0.6,
                    "transform": { "offsetX": -0.25, "offsetY": 0.25, "scale": 0.4 }
                }]
            },
            {
                "id": "V_svg",
                "items": [{
                    "kind": "clip", "id": "c_svg", "media": "svg_quad", "start": 0.0, "duration": 0.6,
                    "transform": { "offsetX": 0.25, "offsetY": 0.25, "scale": 0.4 }
                }]
            },
            {
                "id": "V_noto",
                "items": [{
                    "kind": "clip", "id": "c_noto", "media": "noto_fire", "start": 0.0, "duration": 0.6,
                    "transform": { "offsetX": 0.0, "offsetY": -0.32, "scale": 0.22 }
                }]
            },
            {
                "id": "V_lucide",
                "items": [{
                    "kind": "clip", "id": "c_lucide", "media": "lucide_icon", "start": 0.0, "duration": 0.6,
                    "transform": { "offsetX": 0.0, "offsetY": 0.0, "scale": 0.22 }
                }]
            },
            {
                "id": "V_fluent",
                "items": [{
                    "kind": "clip", "id": "c_fluent", "media": "fluent_fire", "start": 0.0, "duration": 0.6,
                    "transform": { "offsetX": 0.0, "offsetY": 0.32, "scale": 0.22 }
                }]
            }
        ]
    });

    let val = agent.call_ok(
        "spec_validate",
        json!({ "path": project_path, "spec": spec }),
    );
    assert_eq!(val["valid"], true, "spec_validate failed: {val}");

    let app1 = agent.call_ok("spec_apply", json!({ "path": project_path, "spec": spec }));
    assert_eq!(app1["changed"], true);

    let app2 = agent.call_ok("spec_apply", json!({ "path": project_path, "spec": spec }));
    assert_eq!(app2["changed"], false, "repeat spec_apply must be no-op");

    let read_back = agent.call_ok("spec_read", json!({ "path": project_path }));
    let app3 = agent.call_ok(
        "spec_apply",
        json!({ "path": project_path, "spec": read_back }),
    );
    assert_eq!(
        app3["changed"], false,
        "spec_apply(spec_read) must be no-op"
    );

    // Helper verifying exact overlay pixels at a given timestamp in a 640x360 frame.
    let verify_frame = |stage: &str, t: f64, png_path: &Path, tol: u8| {
        let (w, h, rgba) = read_png_rgba(png_path);
        assert_eq!((w, h), (640, 360), "{stage} t={t} size");

        // Top-Left (160, 90): 10fps RGB APNG looping every 0.3s.
        let expected_apng = match (t * 10.0).round() as usize % 3 {
            0 => [255, 0, 0],
            1 => [0, 255, 0],
            _ => [0, 0, 255],
        };
        assert_rgb_close(
            &format!("{stage} t={t:.2}s APNG top-left"),
            pixel_at(w, &rgba, 160, 90),
            expected_apng,
            tol,
        );

        // Top-Right (480, 90): 10fps YCM sequence looping every 0.3s.
        let expected_seq = match (t * 10.0).round() as usize % 3 {
            0 => [255, 255, 0],
            1 => [0, 255, 255],
            _ => [255, 0, 255],
        };
        assert_rgb_close(
            &format!("{stage} t={t:.2}s Sequence top-right"),
            pixel_at(w, &rgba, 480, 90),
            expected_seq,
            tol,
        );

        // Bottom-Left: Lottie red square moves from x=106 at t=0.0s to x=160 at t=0.5s.
        if t < 0.05 {
            assert_rgb_close(
                &format!("{stage} t={t:.2}s Lottie at left"),
                pixel_at(w, &rgba, 106, 270),
                [255, 0, 0],
                tol,
            );
            assert_rgb_close(
                &format!("{stage} t={t:.2}s Lottie center empty"),
                pixel_at(w, &rgba, 160, 270),
                backdrop_rgb,
                tol,
            );
        } else if (t - 0.5).abs() < 0.02 {
            assert_rgb_close(
                &format!("{stage} t={t:.2}s Lottie at center"),
                pixel_at(w, &rgba, 160, 270),
                [255, 0, 0],
                tol,
            );
            assert_rgb_close(
                &format!("{stage} t={t:.2}s Lottie left now empty"),
                pixel_at(w, &rgba, 106, 270),
                backdrop_rgb,
                tol,
            );
        }

        // Bottom-Right: Iconify SVG tinted `#00ff88` at center (480, 270),
        // transparent margin at (416, 206) showing untouched backdrop `[32, 32, 32]`.
        assert_rgb_close(
            &format!("{stage} t={t:.2}s SVG center tinted"),
            pixel_at(w, &rgba, 480, 270),
            [0, 255, 136],
            tol,
        );
        assert_rgb_close(
            &format!("{stage} t={t:.2}s SVG corner transparent"),
            pixel_at(w, &rgba, 416, 206),
            backdrop_rgb,
            tol,
        );

        // Center column built-in overlays: Noto Lottie fire (320, 65),
        // Lucide SVG sparkles (320, 180), Fluent APNG fire (320, 295).
        assert!(
            box_has_non_backdrop(w, &rgba, 320, 65, 36, backdrop_rgb) > 40,
            "{stage} t={t:.2}s noto.fire rendered too few visible pixels"
        );
        assert!(
            box_has_non_backdrop(w, &rgba, 320, 180, 36, backdrop_rgb) > 40,
            "{stage} t={t:.2}s lucide.sparkles rendered too few visible pixels"
        );
        assert!(
            box_has_non_backdrop(w, &rgba, 320, 295, 36, backdrop_rgb) > 40,
            "{stage} t={t:.2}s fluent.fire rendered too few visible pixels"
        );
    };

    // 5. Frame-exact checks in PREVIEW (`preview_frame`) at 5 instants.
    for (idx, t) in [0.0, 0.1, 0.2, 0.3, 0.5].into_iter().enumerate() {
        let p = out_dir.join(format!("preview_{idx}.png"));
        agent.call_ok(
            "preview_frame",
            json!({
                "path": project_path,
                "time": t,
                "width": 640,
                "height": 360,
                "output": p.to_string_lossy(),
            }),
        );
        verify_frame("preview", t, &p, 12);
    }

    // 6. Export TWICE with `quality: "final"` and verify byte-for-byte determinism.
    let export_a = out_dir.join("overlays_a.mp4");
    let export_b = out_dir.join("overlays_b.mp4");
    agent.export_and_wait(json!({
        "path": project_path,
        "output": export_a.to_string_lossy(),
        "quality": "final",
        "codec": "h264",
    }));
    agent.export_and_wait(json!({
        "path": project_path,
        "output": export_b.to_string_lossy(),
        "quality": "final",
        "codec": "h264",
    }));
    let bytes_a = std::fs::read(&export_a).expect("read export A");
    let bytes_b = std::fs::read(&export_b).expect("read export B");
    assert!(!bytes_a.is_empty());
    assert_eq!(
        bytes_a, bytes_b,
        "repeated final exports with overlays must be bit-identical"
    );

    // 7. Frame-exact checks on the EXPORTED MP4 itself!
    //    Load `export_a.mp4` into a check project and inspect frames at the exact
    //    same 5 timestamps via `preview_frame`.
    let check_created = agent.call_ok(
        "project_create",
        json!({ "location": project_root.to_string_lossy(), "name": "ExportCheck" }),
    );
    let check_path = check_created["path"]
        .as_str()
        .map(str::to_owned)
        .unwrap_or_else(|| {
            project_root
                .join("ExportCheck")
                .to_string_lossy()
                .into_owned()
        });
    agent.call_ok(
        "spec_apply",
        json!({
            "path": check_path,
            "spec": {
                "version": 1,
                "video": { "name": "Check", "width": 640, "height": 360, "rateNum": 30, "rateDen": 1 },
                "media": { "rendered": { "file": export_a.to_string_lossy() } },
                "tracks": [{
                    "id": "V1",
                    "items": [{ "kind": "clip", "id": "r1", "media": "rendered", "start": 0.0, "duration": 0.6 }]
                }]
            }
        }),
    );

    for (idx, t) in [0.0, 0.1, 0.2, 0.3, 0.5].into_iter().enumerate() {
        let p = out_dir.join(format!("exported_{idx}.png"));
        agent.call_ok(
            "preview_frame",
            json!({
                "path": check_path,
                "time": t,
                "width": 640,
                "height": 360,
                "output": p.to_string_lossy(),
            }),
        );
        // Allow YUV420 H.264 chroma subsampling / quantization tolerance (~32).
        verify_frame("exported_mp4", t, &p, 35);
    }
}
