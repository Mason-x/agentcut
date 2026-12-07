// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! End-to-end MCP tests for M2 inspection tools (`cuts_filmstrip`,
//! `contact_sheet`, `audio_report`, `timeline_lint`): verifies inline MCP
//! image replies, PNG disk output, audio loudness/silence/clipping detection,
//! and detection of all six planted timeline lint fault classes (plus a clean
//! pass once fixed).

use std::collections::BTreeSet;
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
                "clientInfo": { "name": "inspect-e2e", "version": "1" },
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

    fn call_raw(&mut self, name: &str, arguments: Value) -> Value {
        let (_, reply) = self.ask(
            "tools/call",
            json!({ "name": name, "arguments": arguments }),
        );
        reply
            .get("result")
            .unwrap_or_else(|| panic!("{name}: {reply}"))
            .clone()
    }

    fn tool(&mut self, name: &str, arguments: Value) -> Value {
        let result = self.call_raw(name, arguments);
        assert_eq!(result["isError"], false, "{name}: {result}");
        result["structuredContent"].clone()
    }

    fn end(mut self) {
        drop(self.input);
        for _ in 0..200 {
            if let Ok(Some(status)) = self.child.try_wait() {
                assert!(status.success(), "{status}");
                return;
            }
            std::thread::sleep(Duration::from_millis(50));
        }
        let _ = self.child.kill();
        panic!("concat-mcp did not exit cleanly");
    }
}

/// Writes a minimal valid 64x36 solid RGBA PNG with zero extra dependencies.
fn write_png(path: &Path, rgba: [u8; 4]) {
    const W: u32 = 64;
    const H: u32 = 36;

    fn crc32(data: &[u8]) -> u32 {
        let mut crc = 0xFFFF_FFFFu32;
        for &b in data {
            crc ^= u32::from(b);
            for _ in 0..8 {
                crc = if crc & 1 != 0 {
                    (crc >> 1) ^ 0xEDB8_8320
                } else {
                    crc >> 1
                };
            }
        }
        !crc
    }

    fn chunk(out: &mut Vec<u8>, kind: &[u8; 4], body: &[u8]) {
        out.extend_from_slice(&(body.len() as u32).to_be_bytes());
        let start = out.len();
        out.extend_from_slice(kind);
        out.extend_from_slice(body);
        let crc = crc32(&out[start..]);
        out.extend_from_slice(&crc.to_be_bytes());
    }

    let mut row = Vec::with_capacity(1 + (W as usize) * 4);
    row.push(0);
    for _ in 0..W {
        row.extend_from_slice(&rgba);
    }
    let mut raw = Vec::with_capacity((H as usize) * row.len());
    for _ in 0..H {
        raw.extend_from_slice(&row);
    }

    let mut zlib = Vec::with_capacity(raw.len() + 11);
    zlib.extend_from_slice(&[0x78, 0x01, 0x01]);
    let len = raw.len() as u16;
    zlib.extend_from_slice(&len.to_le_bytes());
    zlib.extend_from_slice(&(!len).to_le_bytes());
    zlib.extend_from_slice(&raw);
    let (mut s1, mut s2) = (1u32, 0u32);
    for &b in &raw {
        s1 = (s1 + u32::from(b)) % 65_521;
        s2 = (s2 + s1) % 65_521;
    }
    zlib.extend_from_slice(&((s2 << 16) | s1).to_be_bytes());

    let mut png = Vec::new();
    png.extend_from_slice(b"\x89PNG\r\n\x1a\n");
    let mut ihdr = Vec::with_capacity(13);
    ihdr.extend_from_slice(&W.to_be_bytes());
    ihdr.extend_from_slice(&H.to_be_bytes());
    ihdr.extend_from_slice(&[8, 6, 0, 0, 0]);
    chunk(&mut png, b"IHDR", &ihdr);
    chunk(&mut png, b"IDAT", &zlib);
    chunk(&mut png, b"IEND", &[]);
    std::fs::write(path, png).expect("writes png");
}

/// Writes a 48 kHz 16-bit stereo PCM WAV generated by `sample_fn(t_seconds)`.
fn write_wav(path: &Path, seconds: f64, sample_fn: impl Fn(f64) -> f64) {
    let sr = 48_000u32;
    let count = (seconds * f64::from(sr)).round() as usize;
    let mut data = Vec::with_capacity(count * 4);
    for i in 0..count {
        let t = (i as f64) / f64::from(sr);
        let v = (sample_fn(t).clamp(-1.0, 1.0) * 32767.0).round() as i16;
        data.extend_from_slice(&v.to_le_bytes());
        data.extend_from_slice(&v.to_le_bytes());
    }
    let mut bytes = Vec::with_capacity(44 + data.len());
    bytes.extend_from_slice(b"RIFF");
    bytes.extend_from_slice(&(36 + data.len() as u32).to_le_bytes());
    bytes.extend_from_slice(b"WAVEfmt ");
    bytes.extend_from_slice(&16u32.to_le_bytes());
    bytes.extend_from_slice(&1u16.to_le_bytes());
    bytes.extend_from_slice(&2u16.to_le_bytes());
    bytes.extend_from_slice(&sr.to_le_bytes());
    bytes.extend_from_slice(&(sr * 4).to_le_bytes());
    bytes.extend_from_slice(&4u16.to_le_bytes());
    bytes.extend_from_slice(&16u16.to_le_bytes());
    bytes.extend_from_slice(b"data");
    bytes.extend_from_slice(&(data.len() as u32).to_le_bytes());
    bytes.extend_from_slice(&data);
    std::fs::write(path, bytes).expect("writes wav");
}

#[test]
fn inspect_tools_detect_all_planted_faults_and_render_sheets_over_mcp() {
    let scratch = tempfile::tempdir().expect("scratch");
    let home = scratch.path();
    let img_a = home.join("red.png");
    let img_b = home.join("blue.png");
    let cos_pos = home.join("cos_pos.wav");
    let cos_neg = home.join("cos_neg.wav");
    write_png(&img_a, [220, 40, 40, 255]);
    write_png(&img_b, [40, 80, 220, 255]);
    write_wav(&cos_pos, 2.0, |t| {
        0.6 * (2.0 * std::f64::consts::PI * 440.0 * t).cos()
    });
    write_wav(&cos_neg, 2.0, |t| {
        -0.6 * (2.0 * std::f64::consts::PI * 440.0 * t).cos()
    });

    let mut agent = McpAgent::spawn(home);

    // 1. Version advertises "inspect" capability and tools/list exposes all 4 M2 tools.
    let version = agent.tool("concat_version", json!({}));
    let caps = version["capabilities"].as_array().expect("capabilities");
    assert!(
        caps.iter().any(|c| c == "inspect"),
        "missing inspect capability: {caps:?}"
    );
    let (_, listed) = agent.ask("tools/list", json!({}));
    let tools = listed["result"]["tools"].as_array().expect("tools");
    for name in [
        "cuts_filmstrip",
        "contact_sheet",
        "audio_report",
        "timeline_lint",
    ] {
        assert!(
            tools.iter().any(|t| t["name"] == name),
            "missing MCP tool `{name}`"
        );
    }

    // Pick a built-in transition package id via effects_list.
    let transitions_raw = agent.call_raw("effects_list", json!({ "kind": "transition" }));
    assert_eq!(transitions_raw["isError"], false);
    let tr_text = transitions_raw["content"][0]["text"]
        .as_str()
        .expect("transitions json");
    let tr_list: Vec<Value> = serde_json::from_str(tr_text).expect("parse transitions");
    let tr_pkg = tr_list[0]["id"].as_str().expect("transition id").to_owned();

    // 2. Create project and apply a planted-fault edit containing all 6 lint faults,
    //    plus silence and audio clipping.
    agent.tool(
        "project_create",
        json!({
            "location": home.to_string_lossy(),
            "name": "InspectTest",
            "video": { "width": 640, "height": 360, "rateNum": 30, "rateDen": 1 },
        }),
    );
    let project = home.join("InspectTest").to_string_lossy().into_owned();

    let faulty_spec = json!({
        "version": 1,
        "video": { "width": 640, "height": 360, "rateNum": 30, "rateDen": 1 },
        "media": {
            "a": { "file": img_a.to_string_lossy() },
            "b": { "file": img_b.to_string_lossy() },
            "s1": { "file": cos_pos.to_string_lossy() },
            "s2": { "file": cos_neg.to_string_lossy() }
        },
        "tracks": [
            {
                "id": "V1",
                "items": [
                    { "kind": "clip", "id": "v1", "media": "a", "start": 0.0, "duration": 1.0 },
                    { "kind": "clip", "id": "v2", "media": "b", "start": 1.0, "duration": 1.0 },
                    // Gap [2.0, 2.5) + 2-frame flash frame at 2.5s
                    { "kind": "clip", "id": "v_flash", "media": "a", "start": 2.5, "duration": 0.0666666667 },
                    { "kind": "clip", "id": "v_end", "media": "b", "start": 2.5666666667, "duration": 2.0 }
                ]
            },
            {
                "id": "TR",
                "items": [
                    // 1.4s transition > both 1.0s clips!
                    { "kind": "transition", "id": "tr_long", "package": tr_pkg, "start": 0.3, "duration": 1.4 }
                ]
            },
            {
                "id": "T1",
                "items": [
                    {
                        "kind": "title",
                        "id": "t_edge",
                        "start": 0.2,
                        "duration": 1.5,
                        "text": "Clipped Bottom Edge",
                        "fontSize": 0.08,
                        "transform": { "offsetY": 0.48 }
                    },
                    {
                        "kind": "title",
                        "id": "t_ov1",
                        "start": 2.8,
                        "duration": 1.5,
                        "text": "Overlap A",
                        "fontSize": 0.09
                    }
                ]
            },
            {
                "id": "T2",
                "items": [
                    {
                        "kind": "title",
                        "id": "t_ov2",
                        "start": 3.0,
                        "duration": 1.2,
                        "text": "Overlap B",
                        "fontSize": 0.09
                    }
                ]
            },
            {
                "id": "A1",
                "items": [
                    // Abrupt phase-inverted cut at 1.0s (pop) + silence gap [2.0, 3.0) + clipping at [3.0, 4.0)
                    { "kind": "clip", "id": "a1", "media": "s1", "start": 0.0, "duration": 1.0 },
                    { "kind": "clip", "id": "a2", "media": "s2", "start": 1.0, "duration": 1.0 },
                    { "kind": "clip", "id": "a3", "media": "s1", "start": 3.0, "duration": 1.0, "audio": { "volume": 2.5 } }
                ]
            }
        ]
    });
    let applied = agent.tool(
        "spec_apply",
        json!({ "path": project, "spec": faulty_spec }),
    );
    assert_eq!(applied["changed"], true);

    // 3. cuts_filmstrip (inline MCP image + structured cut metadata without base64 bloat).
    let strip_raw = agent.call_raw(
        "cuts_filmstrip",
        json!({ "path": project, "tileHeight": 90, "before": 2, "after": 2 }),
    );
    assert_eq!(strip_raw["isError"], false, "{strip_raw}");
    let strip_content = strip_raw["content"].as_array().expect("content");
    assert_eq!(strip_content[0]["type"], "image");
    assert_eq!(strip_content[0]["mimeType"], "image/png");
    assert!(
        strip_content[0]["data"]
            .as_str()
            .is_some_and(|s| s.len() > 200)
    );
    let strip_meta = &strip_raw["structuredContent"];
    assert!(
        strip_meta.get("png").is_none(),
        "png should be stripped from metadata"
    );
    assert!(strip_meta["totalCuts"].as_u64().unwrap_or(0) >= 3);

    // 4. contact_sheet written to disk.
    let sheet_file = home.join("sheet.png");
    let sheet = agent.tool(
        "contact_sheet",
        json!({
            "path": project,
            "output": sheet_file.to_string_lossy(),
            "count": 6,
            "columns": 3,
            "tileWidth": 160
        }),
    );
    assert_eq!(sheet["columns"], 3);
    assert_eq!(sheet["rows"], 2);
    assert!(sheet_file.is_file() && sheet_file.metadata().expect("meta").len() > 500);

    // 5. audio_report finds LUFS, true peak > 0 dBTP, silence span, and clipping burst.
    let audio = agent.tool("audio_report", json!({ "path": project }));
    assert_eq!(audio["hasAudio"], true);
    assert!(audio["integratedLufs"].as_f64().is_some());
    assert!(
        audio["truePeakDbtp"].as_f64().unwrap_or(-99.0) > 2.0,
        "expected > +2 dBTP from volume 2.5: {audio}"
    );
    assert!(
        !audio["silences"].as_array().expect("silences").is_empty(),
        "expected silence in [2.0, 3.0): {audio}"
    );
    assert!(
        !audio["clipping"].as_array().expect("clipping").is_empty(),
        "expected clipping in [3.0, 4.0): {audio}"
    );

    // 6. timeline_lint finds every single one of the 6 planted fault classes.
    let lint = agent.tool("timeline_lint", json!({ "path": project }));
    assert_eq!(lint["ok"], false);
    let codes: BTreeSet<&str> = lint["issues"]
        .as_array()
        .expect("issues")
        .iter()
        .filter_map(|i| i["code"].as_str())
        .collect();
    for expected in [
        "gap",
        "flash_frame",
        "text_outside_safe_area",
        "overlapping_titles",
        "transition_longer_than_clip",
        "audio_pop_at_cut",
    ] {
        assert!(
            codes.contains(expected),
            "missing planted fault `{expected}` in MCP timeline_lint: {lint}"
        );
    }

    // 7. Fix all faults via spec_apply and confirm timeline_lint is now 100% clean.
    let fixed_spec = json!({
        "version": 1,
        "video": { "width": 640, "height": 360, "rateNum": 30, "rateDen": 1 },
        "media": {
            "a": { "file": img_a.to_string_lossy() },
            "b": { "file": img_b.to_string_lossy() },
            "s1": { "file": cos_pos.to_string_lossy() },
            "s2": { "file": cos_neg.to_string_lossy() }
        },
        "tracks": [
            {
                "id": "V1",
                "items": [
                    { "kind": "clip", "id": "v1", "media": "a", "start": 0.0, "duration": 2.0 },
                    { "kind": "clip", "id": "v2", "media": "b", "start": 2.0, "duration": 2.0 }
                ]
            },
            {
                "id": "TR",
                "items": [
                    { "kind": "transition", "id": "tr_ok", "package": tr_pkg, "start": 1.6, "duration": 0.8 }
                ]
            },
            {
                "id": "T1",
                "items": [
                    {
                        "kind": "title",
                        "id": "t_safe",
                        "start": 0.5,
                        "duration": 2.5,
                        "text": "Safe Subtitle",
                        "fontSize": 0.05,
                        "transform": { "offsetY": 0.30 }
                    }
                ]
            },
            {
                "id": "A1",
                "items": [
                    {
                        "kind": "clip",
                        "id": "a1",
                        "media": "s1",
                        "start": 0.0,
                        "duration": 2.0,
                        "audio": { "fadeOut": 0.02 }
                    },
                    {
                        "kind": "clip",
                        "id": "a2",
                        "media": "s2",
                        "start": 2.0,
                        "duration": 2.0,
                        "audio": { "fadeIn": 0.02 }
                    }
                ]
            }
        ]
    });
    agent.tool("spec_apply", json!({ "path": project, "spec": fixed_spec }));
    let clean_lint = agent.tool("timeline_lint", json!({ "path": project }));
    assert_eq!(
        clean_lint["ok"], true,
        "fixed timeline should lint clean, got: {clean_lint}"
    );

    agent.end();
}
