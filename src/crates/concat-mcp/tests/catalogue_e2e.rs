// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! End-to-end MCP tests for M3 catalogue metadata, licence policy enforcement,
//! new built-in packages (`kdenlive.luma-wipe`, `daedal.*`, `kdenlive.*`,
//! `gl.*`), and `.cube` LUT import (`lut_import` / `catalogue.importLut`).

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
                "clientInfo": { "name": "catalogue-e2e", "version": "1" },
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
                .recv_timeout(Duration::from_secs(120))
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
}

impl Drop for McpAgent {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

/// Writes a valid 2x2x2 `.cube` LUT that swaps red and blue channels so its
/// visual effect is immediately verifiable in rendered frames.
fn write_swap_rb_cube(path: &Path) {
    let mut text = String::from("TITLE \"Swap Red Blue\"\nLUT_3D_SIZE 2\n");
    for b in 0..2 {
        for g in 0..2 {
            for r in 0..2 {
                text.push_str(&format!("{b}.0 {g}.0 {r}.0\n"));
            }
        }
    }
    std::fs::write(path, text).expect("write cube");
}

#[test]
fn catalogue_metadata_and_lut_import_work_end_to_end() {
    let scratch = tempfile::tempdir().expect("tempdir");
    let home = scratch.path().join("home");
    std::fs::create_dir_all(&home).expect("mkdir home");

    let mut agent = McpAgent::spawn(&home);

    // 1. Capabilities include "luts" and tools/list includes lut_import.
    let version = agent.call_ok("concat_version", json!({}));
    let caps: Vec<&str> = version["capabilities"]
        .as_array()
        .expect("capabilities array")
        .iter()
        .filter_map(Value::as_str)
        .collect();
    assert!(caps.contains(&"luts"), "expected `luts` in {caps:?}");

    let (_, tools_reply) = agent.ask("tools/list", json!({}));
    let tool_names: Vec<&str> = tools_reply["result"]["tools"]
        .as_array()
        .expect("tools array")
        .iter()
        .filter_map(|t| t["name"].as_str())
        .collect();
    assert!(
        tool_names.contains(&"lut_import"),
        "expected `lut_import` in {tool_names:?}"
    );

    // 2. Built-in catalogue exposes licence, family, semantics, Kdenlive luma wipe,
    //    DAEDAL & Kdenlive CC0 LUTs, and clean GL Transitions (excluding adapted ones).
    let transitions = agent.call_ok("effects_list", json!({ "kind": "transition" }));
    let tr_list = transitions.as_array().expect("transitions array");

    let luma_wipe = tr_list
        .iter()
        .find(|p| p["id"] == "kdenlive.luma-wipe")
        .expect("kdenlive.luma-wipe present");
    assert_eq!(luma_wipe["family"], "luma-wipe");
    assert_eq!(luma_wipe["licence"]["spdx"], "CC0-1.0");
    assert_eq!(luma_wipe["licence"]["author"], "Massimo Stella");
    let luma_param = luma_wipe["params"]
        .as_array()
        .expect("params")
        .iter()
        .find(|p| p["key"] == "luma")
        .expect("luma param");
    assert_eq!(luma_param["labels"].as_array().map(Vec::len), Some(18));

    let gl_count = tr_list
        .iter()
        .filter(|p| p["id"].as_str().is_some_and(|id| id.starts_with("gl.")))
        .count();
    assert!(
        gl_count >= 440,
        "expected >= 440 clean gl.* transitions, got {gl_count}"
    );
    for excluded in ["gl.burn-through", "gl.perlin-dissolve", "gl.cross-zoom"] {
        assert!(
            !tr_list.iter().any(|p| p["id"] == excluded),
            "adapted shader `{excluded}` must be excluded"
        );
    }
    let page_curl = tr_list
        .iter()
        .find(|p| p["id"] == "gl.inverted-page-curl")
        .expect("gl.inverted-page-curl present");
    assert_eq!(page_curl["licence"]["spdx"], "BSD-3-Clause");
    let stereo = tr_list
        .iter()
        .find(|p| p["id"] == "gl.stereo-viewer")
        .expect("gl.stereo-viewer present");
    assert_eq!(stereo["licence"]["spdx"], "BSD-2-Clause");

    let filters = agent.call_ok("effects_list", json!({ "kind": "filter" }));
    let fl_list = filters.as_array().expect("filters array");
    for expected in [
        "daedal.stock-250d",
        "daedal.mono-contrast",
        "kdenlive.teal-orange",
        "kdenlive.cinematic",
    ] {
        let pkg = fl_list
            .iter()
            .find(|p| p["id"] == expected)
            .unwrap_or_else(|| panic!("expected built-in LUT `{expected}`"));
        assert_eq!(pkg["licence"]["spdx"], "CC0-1.0");
        assert!(!pkg["family"].as_str().unwrap_or("").is_empty());
    }

    // 3. lut_import rejects malformed .cube files and disallowed licences (NC / SA).
    let bad_cube = home.join("broken.cube");
    std::fs::write(&bad_cube, "LUT_3D_SIZE 2\n0 0 0\n").expect("write bad cube");
    let bad_res = agent.call_result("lut_import", json!({ "file": bad_cube.to_string_lossy() }));
    assert_eq!(
        bad_res["isError"], true,
        "broken .cube must fail: {bad_res}"
    );

    let swap_cube = home.join("swap_rb.cube");
    write_swap_rb_cube(&swap_cube);
    let nc_res = agent.call_result(
        "lut_import",
        json!({
            "file": swap_cube.to_string_lossy(),
            "name": "Blocked NC",
            "licence": {
                "spdx": "CC-BY-NC-4.0",
                "author": "Someone",
                "source": "https://example.com/nc.cube",
                "evidence": "page",
                "checked": "2026-12-07"
            }
        }),
    );
    assert_eq!(nc_res["isError"], true, "NC licence must fail: {nc_res}");

    // 4. lut_import accepts a valid .cube LUT with CC0-1.0 licence, immediately registers
    //    it in the live catalogue, and renders through spec_apply + preview_frame.
    let imported = agent.call_ok(
        "lut_import",
        json!({
            "file": swap_cube.to_string_lossy(),
            "name": "Swap RB",
            "space": "display",
            "family": "test-lut",
            "semantics": ["swap", "test"],
            "licence": {
                "spdx": "CC0-1.0",
                "author": "agentcut test",
                "source": "https://example.com/swap-rb.cube",
                "evidence": "test fixture",
                "checked": "2026-12-07"
            }
        }),
    );
    assert_eq!(imported["id"], "user.swap-rb");
    assert_eq!(imported["kind"], "filter");
    assert_eq!(imported["family"], "test-lut");
    assert_eq!(imported["licence"]["spdx"], "CC0-1.0");

    let filters_after = agent.call_ok("effects_list", json!({ "kind": "filter" }));
    assert!(
        filters_after
            .as_array()
            .expect("filters")
            .iter()
            .any(|p| p["id"] == "user.swap-rb"),
        "newly imported LUT must appear in effects_list immediately"
    );

    // Build a quick project with red title/colour + imported LUT + kdenlive.luma-wipe
    // via spec_apply to prove end-to-end spec validation & GPU rendering!
    let proj_root = home.join("projects");
    std::fs::create_dir_all(&proj_root).expect("mkdir projects");
    agent.call_ok(
        "project_create",
        json!({
            "location": proj_root.to_string_lossy(),
            "name": "LutTest",
            "video": { "width": 160, "height": 90, "rateNum": 30, "rateDen": 1 }
        }),
    );
    let proj_path = proj_root.join("LutTest").to_string_lossy().into_owned();

    // Generate a solid red test image.
    let red_png = home.join("red.png");
    {
        let mut buf = Vec::new();
        let mut enc = png::Encoder::new(&mut buf, 64, 36);
        enc.set_color(png::ColorType::Rgba);
        enc.set_depth(png::BitDepth::Eight);
        let mut w = enc.write_header().expect("png header");
        let pixels: Vec<u8> = [230u8, 30, 20, 255].repeat(64 * 36);
        w.write_image_data(&pixels).expect("png data");
        drop(w);
        std::fs::write(&red_png, buf).expect("write red.png");
    }

    let spec = json!({
        "version": 1,
        "video": { "width": 160, "height": 90, "rateNum": 30, "rateDen": 1 },
        "media": {
            "red": { "file": red_png.to_string_lossy() }
        },
        "tracks": [
            {
                "id": "V1",
                "items": [
                    {
                        "kind": "clip",
                        "id": "c1",
                        "media": "red",
                        "start": 0.0,
                        "duration": 1.0,
                        "effects": [
                            { "package": "user.swap-rb", "params": { "intensity": 100.0 } }
                        ]
                    },
                    {
                        "kind": "clip",
                        "id": "c2",
                        "media": "red",
                        "start": 1.0,
                        "duration": 1.0
                    }
                ]
            },
            {
                "id": "V_tr",
                "items": [
                    {
                        "kind": "transition",
                        "id": "tr1",
                        "start": 0.75,
                        "duration": 0.5,
                        "package": "kdenlive.luma-wipe",
                        "params": { "luma": 4.0, "softness": 0.1 }
                    }
                ]
            }
        ]
    });

    let applied = agent.call_ok("spec_apply", json!({ "path": proj_path, "spec": spec }));
    assert!(applied["changed"].as_bool().unwrap_or(false), "{applied}");

    let frame_out = home.join("swapped.png");
    agent.call_ok(
        "preview_frame",
        json!({
            "path": proj_path,
            "time": 0.25,
            "width": 160,
            "height": 90,
            "output": frame_out.to_string_lossy()
        }),
    );
    let bytes = std::fs::read(&frame_out).expect("read rendered png");
    let dec = png::Decoder::new(std::io::Cursor::new(bytes));
    let mut reader = dec.read_info().expect("decode png");
    let mut img = vec![0u8; reader.output_buffer_size()];
    let info = reader.next_frame(&mut img).expect("frame");
    let mid = ((info.height / 2) * info.width + (info.width / 2)) as usize * 4;
    let (r, g, b) = (img[mid], img[mid + 1], img[mid + 2]);
    // Input was red (230, 30, 20); after R<->B swap LUT, blue must dominate over red!
    assert!(
        b > 180 && r < 60,
        "expected R<->B swap LUT to turn red into blue, got RGB=({r}, {g}, {b})"
    );
}
