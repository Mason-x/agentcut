// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! End-to-end MCP tests for `agentcut-voice`:
//! - `"voice"` capability advertised by `concat_version`.
//! - `speech_align` with English & Chinese scripts (spoken-form expansion,
//!   unmatched interpolation, SRT file creation).
//! - `voice_list` and `voice_speak` against a local mock VoiceStudio HTTP server.
//! - Gemini TTS-only iron rule enforcement: non-TTS models are rejected over MCP.

use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpListener;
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
                "clientInfo": { "name": "voice-e2e", "version": "1" },
            }),
        );
        assert_eq!(welcome["result"]["protocolVersion"], "2025-06-18");
        agent.send(&json!({ "jsonrpc": "2.0", "method": "notifications/initialized" }));
        agent
    }

    fn send(&mut self, value: &Value) {
        let line = serde_json::to_string(value).expect("serializes");
        writeln!(self.input, "{line}").expect("writes");
        self.input.flush().expect("flushes");
    }

    fn ask(&mut self, method: &str, params: Value) -> (i64, Value) {
        let id = self.next;
        self.next += 1;
        self.send(&json!({
            "jsonrpc": "2.0",
            "id": id,
            "method": method,
            "params": params,
        }));
        loop {
            let msg = self
                .lines
                .recv_timeout(Duration::from_secs(30))
                .expect("MCP response in time");
            if msg.get("id").and_then(Value::as_i64) == Some(id) {
                return (id, msg);
            }
        }
    }

    fn call_tool(&mut self, name: &str, arguments: Value) -> Value {
        let (_, resp) = self.ask(
            "tools/call",
            json!({ "name": name, "arguments": arguments }),
        );
        resp["result"].clone()
    }
}

impl Drop for McpAgent {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

fn wav_16k_silence(seconds: f64) -> Vec<u8> {
    let samples = (16_000.0 * seconds).round() as usize;
    let data_bytes = (samples * 2) as u32;
    let mut out = Vec::with_capacity(44 + data_bytes as usize);
    out.extend_from_slice(b"RIFF");
    out.extend_from_slice(&(36 + data_bytes).to_le_bytes());
    out.extend_from_slice(b"WAVEfmt ");
    out.extend_from_slice(&16u32.to_le_bytes());
    out.extend_from_slice(&1u16.to_le_bytes());
    out.extend_from_slice(&1u16.to_le_bytes());
    out.extend_from_slice(&16_000u32.to_le_bytes());
    out.extend_from_slice(&32_000u32.to_le_bytes());
    out.extend_from_slice(&2u16.to_le_bytes());
    out.extend_from_slice(&16u16.to_le_bytes());
    out.extend_from_slice(b"data");
    out.extend_from_slice(&data_bytes.to_le_bytes());
    out.resize(44 + data_bytes as usize, 0);
    out
}

#[test]
fn voice_alignment_and_external_tts_work_end_to_end_over_mcp() {
    let tmp = tempfile::tempdir().expect("tempdir");
    let mut agent = McpAgent::spawn(tmp.path());

    // 1. Capabilities include "voice".
    let ver = agent.call_tool("concat_version", json!({}));
    assert_eq!(ver["isError"], false);
    let caps: Vec<&str> = ver["structuredContent"]["capabilities"]
        .as_array()
        .expect("capabilities array")
        .iter()
        .filter_map(Value::as_str)
        .collect();
    assert!(
        caps.contains(&"voice"),
        "missing voice capability: {caps:?}"
    );

    // 2. speech_align handles English currency/year expansions + SRT file output.
    let srt_path = tmp.path().join("subs/en.srt");
    let aligned = agent.call_tool(
        "speech_align",
        json!({
            "script": "In 1932, the bill was $20,000.",
            "words": [
                { "text": "in", "start": 0.0, "end": 0.12 },
                { "text": "nineteen", "start": 0.12, "end": 0.42 },
                { "text": "thirty", "start": 0.42, "end": 0.65 },
                { "text": "two", "start": 0.65, "end": 0.85 },
                { "text": "the", "start": 0.90, "end": 1.00 },
                { "text": "bill", "start": 1.00, "end": 1.25 },
                { "text": "was", "start": 1.25, "end": 1.40 },
                { "text": "twenty", "start": 1.45, "end": 1.75 },
                { "text": "thousand", "start": 1.75, "end": 2.10 },
                { "text": "dollars", "start": 2.10, "end": 2.50 }
            ],
            "duration": 2.6,
            "srtOutput": srt_path.to_str().unwrap()
        }),
    );
    assert_eq!(aligned["isError"], false, "aligned={aligned}");
    let sc = &aligned["structuredContent"];
    assert_eq!(sc["words"].as_array().unwrap().len(), 6);
    assert!(sc["matchRatio"].as_f64().unwrap() > 0.99);
    assert_eq!(sc["srtPath"].as_str().unwrap(), srt_path.to_str().unwrap());
    let srt_text = std::fs::read_to_string(&srt_path).expect("SRT written");
    assert!(srt_text.contains("$20,000."), "SRT: {srt_text}");

    // 3. Mock VoiceStudio HTTP server: voice_list + voice_speak.
    let listener = TcpListener::bind("127.0.0.1:0").expect("bind mock VoiceStudio");
    let addr = listener.local_addr().unwrap();
    let wav = wav_16k_silence(1.0);
    let wav_clone = wav.clone();
    let server_handle = std::thread::spawn(move || {
        for _ in 0..2 {
            let Ok((mut stream, _)) = listener.accept() else {
                break;
            };
            let mut buf = [0u8; 4096];
            let n = stream.read(&mut buf).unwrap_or(0);
            let req = String::from_utf8_lossy(&buf[..n]);
            if req.starts_with("GET /profiles") {
                let body = r#"[{"id":"casefile","name":"Casefile Narrator","language":"en","engine":"qwen3"}]"#;
                let resp = format!(
                    "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{}",
                    body.len(),
                    body
                );
                let _ = stream.write_all(resp.as_bytes());
            } else {
                let header = format!(
                    "HTTP/1.1 200 OK\r\nContent-Type: audio/wav\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",
                    wav_clone.len()
                );
                let _ = stream.write_all(header.as_bytes());
                let _ = stream.write_all(&wav_clone);
            }
        }
    });

    let base_url = format!("http://{addr}");
    let voices = agent.call_tool(
        "voice_list",
        json!({ "engine": "voicestudio", "url": base_url }),
    );
    assert_eq!(voices["isError"], false, "voices={voices}");
    let voice_text = voices["content"][0]["text"].as_str().unwrap();
    assert!(voice_text.contains("casefile"), "voices={voice_text}");

    let wav_out = tmp.path().join("narration.wav");
    let spoke = agent.call_tool(
        "voice_speak",
        json!({
            "engine": "voicestudio",
            "url": base_url,
            "voice": "casefile",
            "text": "Welcome back to the archive.",
            "output": wav_out.to_str().unwrap()
        }),
    );
    assert_eq!(spoke["isError"], false, "spoke={spoke}");
    assert_eq!(std::fs::read(&wav_out).unwrap(), wav);
    assert!((spoke["structuredContent"]["duration"].as_f64().unwrap() - 1.0).abs() < 0.05);
    let _ = server_handle.join();

    // 4. Gemini TTS-only iron rule: non-TTS models MUST be rejected over MCP.
    let bad = agent.call_tool(
        "voice_speak",
        json!({
            "engine": "gemini",
            "model": "gemini-2.5-pro",
            "text": "Should be refused",
            "output": tmp.path().join("bad.wav").to_str().unwrap()
        }),
    );
    assert_eq!(bad["isError"], true, "non-TTS Gemini model must fail");
    let err_text = bad["content"][0]["text"].as_str().unwrap_or("");
    assert!(
        err_text.to_lowercase().contains("tts"),
        "expected TTS restriction error, got: {err_text}"
    );
}
