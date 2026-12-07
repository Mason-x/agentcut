// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! End-to-end MCP tests for M1 declarative edit specs (`spec_validate`,
//! `spec_apply`, `spec_read`): field-path errors, idempotent re-apply,
//! single-step atomic undo, persistence across save/reopen, and real export.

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
                "clientInfo": { "name": "spec-e2e", "version": "1" },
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

/// Writes a minimal valid 64x36 solid-colour RGBA PNG with zero extra dependencies
/// (uncompressed zlib stored block + CRC-32 + Adler-32).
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
    row.push(0); // filter type 0 (None)
    for _ in 0..W {
        row.extend_from_slice(&rgba);
    }
    let mut raw = Vec::with_capacity((H as usize) * row.len());
    for _ in 0..H {
        raw.extend_from_slice(&row);
    }

    // Zlib stream: CMF=0x78, FLG=0x01, single stored DEFLATE block (len < 65535), Adler-32.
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
    ihdr.extend_from_slice(&[8, 6, 0, 0, 0]); // 8-bit RGBA
    chunk(&mut png, b"IHDR", &ihdr);
    chunk(&mut png, b"IDAT", &zlib);
    chunk(&mut png, b"IEND", &[]);
    std::fs::write(path, png).expect("writes png");
}

#[test]
fn spec_validate_apply_idempotence_undo_persistence_and_export_over_mcp() {
    let scratch = tempfile::tempdir().expect("scratch");
    let home = scratch.path();
    let still_a = home.join("red.png");
    let still_b = home.join("blue.png");
    write_png(&still_a, [220, 40, 40, 255]);
    write_png(&still_b, [40, 80, 220, 255]);

    let mut agent = McpAgent::spawn(home);

    // 1. tools/list exposes all three M1 tools.
    let (_, listed) = agent.ask("tools/list", json!({}));
    let tools = listed["result"]["tools"].as_array().expect("tools");
    for name in ["spec_validate", "spec_apply", "spec_read"] {
        assert!(
            tools.iter().any(|t| t["name"] == name),
            "missing MCP tool `{name}`"
        );
    }

    // 2. Create project.
    agent.tool(
        "project_create",
        json!({
            "location": home.to_string_lossy(),
            "name": "SpecCut",
            "video": { "width": 320, "height": 180, "rateNum": 30, "rateDen": 1 },
        }),
    );
    let project = home.join("SpecCut").to_string_lossy().into_owned();

    // 3. Validate a broken spec: errors must point directly at the offending fields.
    let bad_spec = json!({
        "version": 1,
        "media": {
            "missing": { "file": home.join("nope.mp4").to_string_lossy() }
        },
        "tracks": [{
            "id": "V1",
            "items": [
                {
                    "kind": "clip",
                    "id": "c1",
                    "media": "missing",
                    "start": 0.0,
                    "duration": -1.0
                },
                {
                    "kind": "transition",
                    "id": "tr0",
                    "start": 0.0,
                    "duration": 0.5,
                    "package": "concat.no-such-transition"
                }
            ]
        }]
    });
    let report = agent.tool(
        "spec_validate",
        json!({ "path": project, "spec": bad_spec }),
    );
    assert_eq!(report["valid"], false);
    let errors = report["errors"].as_array().expect("errors");
    let paths: Vec<&str> = errors.iter().filter_map(|e| e["path"].as_str()).collect();
    assert!(paths.contains(&"media.missing.file"), "{paths:?}");
    assert!(paths.contains(&"tracks[0].items[0].duration"), "{paths:?}");
    assert!(paths.contains(&"tracks[0].items[1].package"), "{paths:?}");
    assert!(paths.contains(&"tracks[0].items[1]"), "{paths:?}");

    // Applying the invalid spec returns an error and leaves the project untouched.
    let refused = agent.call_raw("spec_apply", json!({ "path": project, "spec": bad_spec }));
    assert_eq!(refused["isError"], true);

    // 4. Build a valid declarative edit spec with clips, transition, title, and look layer.
    let spec_v1 = json!({
        "version": 1,
        "video": { "name": "Spec Cut", "width": 320, "height": 180, "rateNum": 30, "rateDen": 1 },
        "media": {
            "red": { "file": still_a.to_string_lossy() },
            "blue": { "file": still_b.to_string_lossy() }
        },
        "tracks": [
            {
                "id": "V1",
                "items": [
                    { "kind": "clip", "id": "shot_1", "media": "red", "start": 0.0, "duration": 1.0 },
                    { "kind": "clip", "id": "shot_2", "media": "blue", "start": 1.0, "duration": 1.0 }
                ]
            },
            {
                "id": "V_trans",
                "items": [
                    { "kind": "transition", "id": "cut_tr", "start": 0.75, "duration": 0.5, "package": "concat.whip-pan" }
                ]
            },
            {
                "id": "V_titles",
                "items": [
                    {
                        "kind": "title",
                        "id": "headline",
                        "start": 0.2,
                        "duration": 1.5,
                        "text": "Agentcut M1",
                        "fontSize": 0.1,
                        "color": "#ffffff"
                    }
                ]
            }
        ]
    });

    let ok_report = agent.tool("spec_validate", json!({ "path": project, "spec": spec_v1 }));
    assert_eq!(ok_report["valid"], true, "{ok_report}");

    // First apply commits the whole edit in one undo step.
    let res1 = agent.tool("spec_apply", json!({ "path": project, "spec": spec_v1 }));
    assert_eq!(res1["changed"], true, "{res1}");
    assert_eq!(res1["canUndo"], true);
    assert_eq!(res1["summary"]["mediaAdded"], 2);
    assert_eq!(res1["summary"]["itemsAdded"], 4);

    // Second apply of the identical spec must change nothing.
    let res2 = agent.tool("spec_apply", json!({ "path": project, "spec": spec_v1 }));
    assert_eq!(res2["changed"], false, "{res2}");
    assert_eq!(res2["revision"], res1["revision"]);
    assert_eq!(res2["ids"], res1["ids"]);

    // spec_read preserves all agent symbol names, and re-applying its output is a no-op.
    let read1 = agent.tool("spec_read", json!({ "path": project }));
    assert_eq!(read1["tracks"][0]["id"], "V1");
    assert_eq!(read1["tracks"][0]["items"][0]["id"], "shot_1");
    assert_eq!(read1["tracks"][2]["items"][0]["text"], "Agentcut M1");
    let res_rt = agent.tool("spec_apply", json!({ "path": project, "spec": read1 }));
    assert_eq!(
        res_rt["changed"], false,
        "applying spec_read output must be a no-op: {res_rt}"
    );

    // 5. Save, close, reopen: symbol map survives on disk and re-applying is still a no-op.
    agent.tool("project_save", json!({ "path": project }));
    agent.tool("project_close", json!({ "path": project, "save": false }));
    agent.tool("project_open", json!({ "path": project }));
    let res_reopened = agent.tool("spec_apply", json!({ "path": project, "spec": spec_v1 }));
    assert_eq!(
        res_reopened["changed"], false,
        "reopened project must stay idempotent"
    );

    // 6. Apply v2 (edit title text), then undo once: must restore v1 atomically.
    let mut spec_v2 = spec_v1.clone();
    spec_v2["tracks"][2]["items"][0]["text"] = json!("Revised Title");
    let res_v2 = agent.tool("spec_apply", json!({ "path": project, "spec": spec_v2 }));
    assert_eq!(res_v2["changed"], true);
    assert_eq!(res_v2["summary"]["itemsUpdated"], 1);
    assert_eq!(
        res_v2["ids"]["items"]["headline"],
        res1["ids"]["items"]["headline"]
    );

    agent.tool("edit_undo", json!({ "path": project }));
    let after_undo = agent.tool("spec_read", json!({ "path": project }));
    assert_eq!(after_undo["tracks"][2]["items"][0]["text"], "Agentcut M1");

    // 7. Render a preview frame and export the spec-authored timeline to MP4.
    let frame_path = home.join("cut.png");
    agent.tool(
        "preview_frame",
        json!({ "path": project, "time": 1.0, "output": frame_path.to_string_lossy() }),
    );
    assert!(frame_path.is_file() && std::fs::metadata(&frame_path).unwrap().len() > 0);

    let out_mp4 = home.join("spec_export.mp4");
    let started = agent.tool(
        "export_start",
        json!({ "path": project, "output": out_mp4.to_string_lossy(), "codec": "h264" }),
    );
    let done = agent.tool(
        "export_wait",
        json!({ "job": started["job"], "timeoutSeconds": 120 }),
    );
    assert_eq!(done["state"], "done", "{done}");
    assert!(out_mp4.is_file() && std::fs::metadata(&out_mp4).unwrap().len() > 0);

    agent.end();
}
