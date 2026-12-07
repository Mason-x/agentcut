// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! End-to-end MCP tests for M4 determinism and finish:
//! - Deterministic PRNG seeding (`EditSpec.seed` and per-export `seed` override)
//!   producing bit-identical re-renders and distinct renders for distinct seeds.
//! - Draft (`quality: "draft"`, 720p downscale) and Final (`quality: "final"`,
//!   full-res + default `-14 LUFS` / `-1 dBTP` loudness normalisation) presets.
//! - Speech-triggered sidechain ducking verified on both timeline and exported
//!   MP4 via `audio_report` (`path` and `file`).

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
                "clientInfo": { "name": "finish-e2e", "version": "1" },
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

fn write_stereo_wav(path: &Path, sample_rate: u32, samples: &[f32]) {
    let num_samples = samples.len();
    let data_bytes = (num_samples * 2) as u32;
    let riff_size = 36 + data_bytes;
    let byte_rate = sample_rate * 2 * 2;
    let mut out = Vec::with_capacity(44 + data_bytes as usize);
    out.extend_from_slice(b"RIFF");
    out.extend_from_slice(&riff_size.to_le_bytes());
    out.extend_from_slice(b"WAVE");
    out.extend_from_slice(b"fmt ");
    out.extend_from_slice(&16u32.to_le_bytes());
    out.extend_from_slice(&1u16.to_le_bytes()); // PCM
    out.extend_from_slice(&2u16.to_le_bytes()); // stereo
    out.extend_from_slice(&sample_rate.to_le_bytes());
    out.extend_from_slice(&byte_rate.to_le_bytes());
    out.extend_from_slice(&4u16.to_le_bytes()); // block align
    out.extend_from_slice(&16u16.to_le_bytes()); // bits per sample
    out.extend_from_slice(b"data");
    out.extend_from_slice(&data_bytes.to_le_bytes());
    for &s in samples {
        let v = (s.clamp(-1.0, 1.0) * 32767.0).round() as i16;
        out.extend_from_slice(&v.to_le_bytes());
    }
    std::fs::write(path, out).expect("write wav");
}

#[test]
fn seeded_determinism_presets_loudness_and_ducking_work_end_to_end() {
    let scratch = tempfile::tempdir().expect("tempdir");
    let home = scratch.path().join("home");
    let media_dir = scratch.path().join("media");
    std::fs::create_dir_all(&home).expect("mkdir home");
    std::fs::create_dir_all(&media_dir).expect("mkdir media");

    // Create a 1920x1080 mid-grey still (ideal canvas for visible film grain).
    let still_path = media_dir.join("backdrop.png");
    write_solid_png(&still_path, 1920, 1080, [120, 128, 136, 255]);

    // 4.0 s stereo 48 kHz music bed at -6 dBFS (continuous 440 Hz tone).
    let sr = 48_000u32;
    let total_frames = (sr * 4) as usize;
    let mut music = Vec::with_capacity(total_frames * 2);
    let mut speech = Vec::with_capacity(total_frames * 2);
    for i in 0..total_frames {
        let t = i as f64 / f64::from(sr);
        let m = (0.50 * (2.0 * std::f64::consts::PI * 440.0 * t).sin()) as f32;
        music.push(m);
        music.push(m);

        // Speech active on [1.0s, 3.0s) at ~-24 dBFS (amplitude 0.063), silent outside.
        let s = if (1.0..3.0).contains(&t) {
            (0.063 * (2.0 * std::f64::consts::PI * 220.0 * t).sin()) as f32
        } else {
            0.0
        };
        speech.push(s);
        speech.push(s);
    }
    let music_path = media_dir.join("music.wav");
    let speech_path = media_dir.join("speech.wav");
    write_stereo_wav(&music_path, sr, &music);
    write_stereo_wav(&speech_path, sr, &speech);

    let mut agent = McpAgent::spawn(&home);

    // 1. Capabilities include "finish".
    let version = agent.call_ok("concat_version", json!({}));
    let caps: Vec<&str> = version["capabilities"]
        .as_array()
        .expect("capabilities array")
        .iter()
        .filter_map(Value::as_str)
        .collect();
    assert!(caps.contains(&"finish"), "expected `finish` in {caps:?}");

    // 2. Create project and apply declarative spec with seed, track roles,
    //    film grain, and speech-triggered ducking.
    let project_root = home.join("projects");
    let out_dir = home.join("out");
    std::fs::create_dir_all(&project_root).expect("mkdir projects");
    std::fs::create_dir_all(&out_dir).expect("mkdir out");
    let created = agent.call_ok(
        "project_create",
        json!({ "location": project_root.to_string_lossy(), "name": "FinishTest" }),
    );
    let project_path = created["path"]
        .as_str()
        .map(str::to_owned)
        .unwrap_or_else(|| {
            project_root
                .join("FinishTest")
                .to_string_lossy()
                .into_owned()
        });

    let make_spec = |seed: u64| {
        json!({
            "version": 1,
            "seed": seed,
            "video": {
                "name": "FinishTest",
                "width": 1920,
                "height": 1080,
                "rateNum": 30,
                "rateDen": 1
            },
            "media": {
                "still": { "file": still_path.to_string_lossy() },
                "speech": { "file": speech_path.to_string_lossy() },
                "music": { "file": music_path.to_string_lossy() }
            },
            "audio": {
                "ducking": {
                    "enabled": true,
                    "thresholdDb": -36.0,
                    "reductionDb": -12.0,
                    "attackMs": 25.0,
                    "holdMs": 100.0,
                    "releaseMs": 200.0,
                    "lookaheadMs": 20.0
                }
            },
            "tracks": [
                {
                    "id": "V1",
                    "role": "video",
                    "items": [
                        {
                            "kind": "clip",
                            "id": "bg",
                            "media": "still",
                            "start": 0.0,
                            "duration": 4.0,
                            "effects": [
                                { "package": "concat.film-grain", "params": { "amount": 35.0 } }
                            ]
                        }
                    ]
                },
                {
                    "id": "A_speech",
                    "role": "speech",
                    "items": [
                        {
                            "kind": "clip",
                            "id": "vo",
                            "media": "speech",
                            "take": "sound",
                            "start": 0.0,
                            "duration": 4.0
                        }
                    ]
                },
                {
                    "id": "A_music",
                    "role": "music",
                    "items": [
                        {
                            "kind": "clip",
                            "id": "bgm",
                            "media": "music",
                            "take": "sound",
                            "start": 0.0,
                            "duration": 4.0
                        }
                    ]
                }
            ]
        })
    };

    let applied = agent.call_ok(
        "spec_apply",
        json!({ "path": project_path, "spec": make_spec(42) }),
    );
    assert_eq!(applied["changed"], true);

    // 3. Timeline audio_report shows ducking lowers music under speech vs raw.
    let raw_report = agent.call_ok("audio_report", json!({ "path": project_path, "raw": true }));
    assert_eq!(raw_report["duckingApplied"], false);
    assert_eq!(raw_report["normalizeApplied"], false);

    let music_only = agent.call_ok(
        "audio_report",
        json!({ "path": project_path, "from": 0.15, "to": 0.8 }),
    );
    let during_speech = agent.call_ok(
        "audio_report",
        json!({ "path": project_path, "from": 1.3, "to": 2.7 }),
    );
    assert_eq!(music_only["duckingApplied"], true);
    assert_eq!(during_speech["duckingApplied"], true);
    let lufs_open = music_only["integratedLufs"].as_f64().expect("open lufs");
    let lufs_ducked = during_speech["integratedLufs"]
        .as_f64()
        .expect("ducked lufs");
    assert!(
        lufs_open - lufs_ducked >= 6.0,
        "expected ducking to attenuate bed >= 6 LU under speech: open={lufs_open:.2}, ducked={lufs_ducked:.2}"
    );

    // 4. Seeded preview_frame is deterministic and changes across distinct seeds.
    let frame_42a = out_dir.join("frame_42a.png");
    let frame_42b = out_dir.join("frame_42b.png");
    let frame_99 = out_dir.join("frame_99.png");
    agent.call_ok(
        "preview_frame",
        json!({ "path": project_path, "time": 1.5, "width": 320, "height": 180, "output": frame_42a.to_string_lossy() }),
    );
    agent.call_ok(
        "preview_frame",
        json!({ "path": project_path, "time": 1.5, "width": 320, "height": 180, "output": frame_42b.to_string_lossy() }),
    );
    assert_eq!(
        std::fs::read(&frame_42a).expect("read 42a"),
        std::fs::read(&frame_42b).expect("read 42b"),
        "preview_frame with identical seed must be bit-identical"
    );

    agent.call_ok(
        "spec_apply",
        json!({ "path": project_path, "spec": make_spec(99) }),
    );
    agent.call_ok(
        "preview_frame",
        json!({ "path": project_path, "time": 1.5, "width": 320, "height": 180, "output": frame_99.to_string_lossy() }),
    );
    assert_ne!(
        std::fs::read(&frame_42a).expect("read 42a"),
        std::fs::read(&frame_99).expect("read 99"),
        "distinct seeds must produce distinct procedural grain"
    );

    // Restore seed 42 before exports.
    agent.call_ok(
        "spec_apply",
        json!({ "path": project_path, "spec": make_spec(42) }),
    );

    // 5. Draft preset downscales 1920x1080 -> 1280x720.
    let draft_mp4 = out_dir.join("draft.mp4");
    agent.export_and_wait(json!({
        "path": project_path,
        "output": draft_mp4.to_string_lossy(),
        "quality": "draft",
        "codec": "h264"
    }));
    let draft_probe = agent.call_ok(
        "media_probe",
        json!({ "path": draft_mp4.to_string_lossy() }),
    );
    assert_eq!(
        draft_probe["video"]["width"], 1280,
        "draft probe: {draft_probe}"
    );
    assert_eq!(
        draft_probe["video"]["height"], 720,
        "draft probe: {draft_probe}"
    );

    // 6. Final preset exports at full 1920x1080, enables -14 LUFS / -1 dBTP by
    //    default, and two identical exports hash bit-identically.
    let final_a = out_dir.join("final_a.mp4");
    let final_b = out_dir.join("final_b.mp4");
    let final_seed99 = out_dir.join("final_seed99.mp4");
    agent.export_and_wait(json!({
        "path": project_path,
        "output": final_a.to_string_lossy(),
        "quality": "final",
        "codec": "h264"
    }));
    agent.export_and_wait(json!({
        "path": project_path,
        "output": final_b.to_string_lossy(),
        "quality": "final",
        "codec": "h264"
    }));
    let bytes_a = std::fs::read(&final_a).expect("read final_a");
    let bytes_b = std::fs::read(&final_b).expect("read final_b");
    assert!(!bytes_a.is_empty());
    assert_eq!(
        bytes_a, bytes_b,
        "two full final exports of the same spec must be bit-identical"
    );

    let final_probe = agent.call_ok("media_probe", json!({ "path": final_a.to_string_lossy() }));
    assert_eq!(
        final_probe["video"]["width"], 1920,
        "final probe: {final_probe}"
    );
    assert_eq!(
        final_probe["video"]["height"], 1080,
        "final probe: {final_probe}"
    );

    // Per-export seed override produces a distinct video bitstream.
    agent.export_and_wait(json!({
        "path": project_path,
        "output": final_seed99.to_string_lossy(),
        "quality": "final",
        "seed": 99,
        "codec": "h264"
    }));
    let bytes_99 = std::fs::read(&final_seed99).expect("read final_seed99");
    assert_ne!(
        bytes_a, bytes_99,
        "different export seed must change rendered output"
    );

    // 7. Exported final MP4 meets -14 LUFS / -1 dBTP target and retains ducking.
    let file_report = agent.call_ok("audio_report", json!({ "file": final_a.to_string_lossy() }));
    let integrated = file_report["integratedLufs"]
        .as_f64()
        .expect("exported integratedLufs");
    let true_peak = file_report["truePeakDbtp"]
        .as_f64()
        .expect("exported truePeakDbtp");
    assert!(
        (-14.6..=-13.4).contains(&integrated),
        "expected exported final integrated loudness near -14.0 LUFS, got {integrated:.2} LUFS ({file_report})"
    );
    assert!(
        true_peak <= -0.95,
        "expected exported final true peak <= -1.0 dBTP (tol 0.05), got {true_peak:.2} dBTP ({file_report})"
    );

    let file_open = agent.call_ok(
        "audio_report",
        json!({ "file": final_a.to_string_lossy(), "from": 0.15, "to": 0.8 }),
    );
    let file_ducked = agent.call_ok(
        "audio_report",
        json!({ "file": final_a.to_string_lossy(), "from": 1.3, "to": 2.7 }),
    );
    let exported_open = file_open["integratedLufs"].as_f64().expect("open");
    let exported_ducked = file_ducked["integratedLufs"].as_f64().expect("ducked");
    assert!(
        exported_open - exported_ducked >= 5.0,
        "ducking must survive AAC export: open={exported_open:.2}, ducked={exported_ducked:.2}"
    );
}
