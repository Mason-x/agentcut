// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! External TTS backends:
//! - **VoiceStudio** (local HTTP server: `GET /health`, `GET /profiles`,
//!   `POST /generate` multipart/form-data returning `audio/wav`).
//! - **Gemini TTS** (`generativelanguage.googleapis.com` **strictly restricted
//!   to `gemini-*-tts` models and `/v1beta/voices`** — non-TTS models are
//!   unconditionally refused).

use std::io::Read;
use std::path::Path;
use std::time::Duration;

use base64::Engine as _;
use serde_json::{Value, json};

use crate::types::{
    DirectedPassage, ExternalTtsEngine, ExternalTtsRequest, ExternalTtsResult, VoiceError,
    VoiceProfile,
};

/// Default VoiceStudio local HTTP base URL.
pub const DEFAULT_VOICESTUDIO_URL: &str = "http://127.0.0.1:3900";

/// Default Gemini TTS model id.
pub const DEFAULT_GEMINI_TTS_MODEL: &str = "gemini-3.8-flash-tts";

/// Maximum character length per Gemini TTS chunk request.
const GEMINI_CHUNK_CHARS: usize = 1400;

/// Enforces the hard rule that Gemini API access is strictly limited to TTS
/// models (`*-tts`). Refuses any non-TTS model id before any network call.
pub fn ensure_gemini_tts_model(model: &str) -> Result<(), VoiceError> {
    let trimmed = model.trim();
    if trimmed.is_empty() || !trimmed.to_ascii_lowercase().contains("tts") {
        return Err(VoiceError::Invalid(format!(
            "Gemini API is strictly restricted to TTS models (`*-tts`); refused model `{model}`"
        )));
    }
    Ok(())
}

/// Resolves the VoiceStudio base URL from explicit override or env vars.
pub fn voicestudio_url(override_url: Option<&str>) -> String {
    override_url
        .filter(|s| !s.trim().is_empty())
        .map(str::to_owned)
        .or_else(|| {
            std::env::var("AGENTCUT_VOICESTUDIO_URL")
                .ok()
                .filter(|s| !s.is_empty())
        })
        .or_else(|| {
            std::env::var("DP_VOICESTUDIO_URL")
                .ok()
                .filter(|s| !s.is_empty())
        })
        .unwrap_or_else(|| DEFAULT_VOICESTUDIO_URL.to_owned())
        .trim_end_matches('/')
        .to_owned()
}

/// Lists available voice profiles from the selected external TTS backend.
pub fn list_voices(
    engine: ExternalTtsEngine,
    url_override: Option<&str>,
    language: Option<&str>,
) -> Result<Vec<VoiceProfile>, VoiceError> {
    match engine {
        ExternalTtsEngine::Voicestudio => list_voicestudio_profiles(url_override),
        ExternalTtsEngine::Gemini => list_gemini_voices(language),
    }
}

/// Checks whether a local VoiceStudio server answers `GET /health`.
pub fn voicestudio_healthy(url_override: Option<&str>) -> bool {
    let base = voicestudio_url(url_override);
    let agent = ureq::AgentBuilder::new()
        .timeout(Duration::from_secs(4))
        .build();
    agent.get(&format!("{base}/health")).call().is_ok()
}

/// Synthesizes narration WAV audio using the requested external TTS backend.
pub fn synthesize(req: &ExternalTtsRequest) -> Result<ExternalTtsResult, VoiceError> {
    if req.text.trim().is_empty() && req.passages.is_empty() {
        return Err(VoiceError::Invalid(
            "TTS request requires non-empty `text` or `passages`".to_owned(),
        ));
    }
    if req.output.trim().is_empty() {
        return Err(VoiceError::Invalid(
            "TTS request requires non-empty `output` path".to_owned(),
        ));
    }
    match req.engine {
        ExternalTtsEngine::Voicestudio => synth_voicestudio(req),
        ExternalTtsEngine::Gemini => synth_gemini(req),
    }
}

// ── VoiceStudio HTTP backend ────────────────────────────────────────────────

fn normalize_voicestudio_lang(lang: &str) -> String {
    let key = lang
        .trim()
        .to_ascii_lowercase()
        .split(['-', '_'])
        .next()
        .unwrap_or("")
        .to_owned();
    match key.as_str() {
        "en" => "English".to_owned(),
        "zh" => "Chinese".to_owned(),
        "ja" => "Japanese".to_owned(),
        "ko" => "Korean".to_owned(),
        "fr" => "French".to_owned(),
        "de" => "German".to_owned(),
        "es" => "Spanish".to_owned(),
        "it" => "Italian".to_owned(),
        "pt" => "Portuguese".to_owned(),
        "ru" => "Russian".to_owned(),
        _ => lang.trim().to_owned(),
    }
}

fn list_voicestudio_profiles(url_override: Option<&str>) -> Result<Vec<VoiceProfile>, VoiceError> {
    let base = voicestudio_url(url_override);
    let agent = ureq::AgentBuilder::new()
        .timeout(Duration::from_secs(6))
        .build();
    let resp = agent
        .get(&format!("{base}/profiles"))
        .call()
        .map_err(|e| VoiceError::Failed(format!("VoiceStudio GET /profiles failed: {e}")))?;
    let list: Value = resp
        .into_json()
        .map_err(|e| VoiceError::Failed(format!("VoiceStudio /profiles invalid JSON: {e}")))?;
    let arr = list.as_array().ok_or_else(|| {
        VoiceError::Failed("VoiceStudio /profiles did not return a JSON array".to_owned())
    })?;
    Ok(arr
        .iter()
        .map(|p| {
            let id = p
                .get("id")
                .and_then(Value::as_str)
                .unwrap_or_default()
                .to_owned();
            let name = p
                .get("name")
                .and_then(Value::as_str)
                .filter(|s| !s.is_empty())
                .unwrap_or(&id)
                .to_owned();
            let language = p
                .get("language")
                .and_then(Value::as_str)
                .unwrap_or("Auto")
                .to_owned();
            let kind = p
                .get("kind")
                .or_else(|| p.get("voice_type"))
                .and_then(Value::as_str)
                .unwrap_or("clone")
                .to_owned();
            VoiceProfile {
                id,
                name,
                language,
                kind,
                description: String::new(),
            }
        })
        .collect())
}

fn build_multipart_form(fields: &[(&str, String)]) -> (String, Vec<u8>) {
    let boundary = "----agentcutVoiceStudioBoundary7f3a9c";
    let mut body = Vec::new();
    for (name, value) in fields {
        body.extend_from_slice(format!("--{boundary}\r\n").as_bytes());
        body.extend_from_slice(
            format!("Content-Disposition: form-data; name=\"{name}\"\r\n\r\n").as_bytes(),
        );
        body.extend_from_slice(value.as_bytes());
        body.extend_from_slice(b"\r\n");
    }
    body.extend_from_slice(format!("--{boundary}--\r\n").as_bytes());
    (format!("multipart/form-data; boundary={boundary}"), body)
}

fn synth_voicestudio(req: &ExternalTtsRequest) -> Result<ExternalTtsResult, VoiceError> {
    let base = voicestudio_url(req.url.as_deref());
    let mut fields: Vec<(&str, String)> =
        vec![("text", req.text.clone()), ("stream", "false".to_owned())];
    let voice_id = req.voice.clone().unwrap_or_default();
    if !voice_id.is_empty() {
        fields.push(("profile_id", voice_id.clone()));
    }
    if let Some(lang) = &req.language
        && !lang.trim().is_empty()
    {
        fields.push(("language", normalize_voicestudio_lang(lang)));
    }
    if let Some(model) = &req.model {
        let lower = model.trim().to_ascii_lowercase();
        if !lower.is_empty()
            && !matches!(
                lower.as_str(),
                "qwen" | "voicebox" | "voicestudio" | "local"
            )
        {
            fields.push(("engine", model.trim().to_owned()));
        }
    }
    if let Some(seed) = req.seed {
        fields.push(("seed", seed.to_string()));
    }
    if let Some(style) = &req.style
        && !style.trim().is_empty()
    {
        fields.push(("instruct", style.trim().to_owned()));
    }

    let (content_type, body) = build_multipart_form(&fields);
    let agent = ureq::AgentBuilder::new()
        .timeout(Duration::from_secs(1800))
        .build();
    let resp = agent
        .post(&format!("{base}/generate"))
        .set("Content-Type", &content_type)
        .send_bytes(&body)
        .map_err(|e| VoiceError::Failed(format!("VoiceStudio POST /generate failed: {e}")))?;

    let header_dur = resp
        .header("x-audio-duration")
        .and_then(|s| s.parse::<f64>().ok())
        .filter(|d| d.is_finite() && *d > 0.0);

    let mut bytes = Vec::new();
    resp.into_reader()
        .read_to_end(&mut bytes)
        .map_err(|e| VoiceError::Failed(format!("read VoiceStudio audio response: {e}")))?;
    if bytes.len() < 44 {
        return Err(VoiceError::Failed(
            "VoiceStudio returned an empty or truncated WAV response".to_owned(),
        ));
    }

    let out_path = Path::new(&req.output);
    if let Some(parent) = out_path.parent()
        && !parent.as_os_str().is_empty()
    {
        std::fs::create_dir_all(parent)
            .map_err(|e| VoiceError::Failed(format!("create output dir: {e}")))?;
    }
    std::fs::write(out_path, &bytes)
        .map_err(|e| VoiceError::Failed(format!("write WAV {}: {e}", out_path.display())))?;

    let duration = header_dur
        .or_else(|| wav_duration_secs(&bytes))
        .or_else(|| {
            concat_media::probe(out_path)
                .ok()
                .and_then(|i| i.duration.map(|d| d.as_f64()))
        })
        .unwrap_or(0.0);

    Ok(ExternalTtsResult {
        engine: "voicestudio".to_owned(),
        output: req.output.clone(),
        duration,
        voice: voice_id,
        model: req.model.clone().unwrap_or_default(),
        alignment: None,
    })
}

// ── Gemini TTS-only backend ─────────────────────────────────────────────────

const CLASSIC_GEMINI_VOICES: &[(&str, &str, &str)] = &[
    ("Zephyr", "female", "bright"),
    ("Puck", "male", "upbeat"),
    ("Charon", "male", "informative"),
    ("Kore", "female", "firm"),
    ("Fenrir", "male", "excitable"),
    ("Leda", "female", "youthful"),
    ("Orus", "male", "firm"),
    ("Aoede", "female", "breezy"),
    ("Callirrhoe", "female", "easy-going"),
    ("Autonoe", "female", "bright"),
    ("Enceladus", "male", "breathy"),
    ("Iapetus", "male", "clear"),
    ("Umbriel", "male", "easy-going"),
    ("Algieba", "male", "smooth"),
    ("Despina", "female", "smooth"),
    ("Erinome", "female", "clear"),
    ("Algenib", "male", "gravelly"),
    ("Rasalgethi", "male", "informative"),
    ("Laomedeia", "female", "upbeat"),
    ("Achernar", "female", "soft"),
    ("Alnilam", "male", "firm"),
    ("Schedar", "male", "even"),
    ("Gacrux", "female", "mature"),
    ("Pulcherrima", "female", "forward"),
    ("Achird", "male", "friendly"),
    ("Zubenelgenubi", "male", "casual"),
    ("Vindemiatrix", "female", "gentle"),
    ("Sadachbia", "male", "lively"),
    ("Sadaltager", "male", "knowledgeable"),
    ("Sulafat", "female", "warm"),
];

fn gemini_api_key() -> Result<String, VoiceError> {
    std::env::var("GEMINI_API_KEY")
        .or_else(|_| std::env::var("GOOGLE_API_KEY"))
        .ok()
        .filter(|k| !k.trim().is_empty())
        .ok_or_else(|| VoiceError::Invalid("GEMINI_API_KEY is not set".to_owned()))
}

fn list_gemini_voices(language: Option<&str>) -> Result<Vec<VoiceProfile>, VoiceError> {
    let lang_filter = language.map(|l| {
        l.trim()
            .to_ascii_lowercase()
            .split('-')
            .next()
            .unwrap_or("")
            .to_owned()
    });
    if let Ok(key) = gemini_api_key() {
        let agent = ureq::AgentBuilder::new()
            .timeout(Duration::from_secs(30))
            .build();
        let mut all = Vec::new();
        let mut tok = String::new();
        for _ in 0..20 {
            let url = if tok.is_empty() {
                "https://generativelanguage.googleapis.com/v1beta/voices?page_size=1000".to_owned()
            } else {
                format!(
                    "https://generativelanguage.googleapis.com/v1beta/voices?page_size=1000&page_token={tok}"
                )
            };
            if let Ok(resp) = agent.get(&url).set("x-goog-api-key", &key).call()
                && let Ok(val) = resp.into_json::<Value>()
            {
                if let Some(arr) = val.get("voices").and_then(Value::as_array) {
                    for v in arr {
                        let id = v.get("id").and_then(Value::as_str).unwrap_or_default();
                        if id.is_empty() {
                            continue;
                        }
                        let lang = v
                            .get("language_code")
                            .and_then(Value::as_str)
                            .unwrap_or("multi");
                        if let Some(want) = &lang_filter
                            && lang != "multi"
                            && !lang.to_ascii_lowercase().starts_with(want)
                        {
                            continue;
                        }
                        all.push(VoiceProfile {
                            id: id.to_owned(),
                            name: v
                                .get("display_name")
                                .and_then(Value::as_str)
                                .unwrap_or(id)
                                .to_owned(),
                            language: lang.to_owned(),
                            kind: v
                                .get("gender")
                                .and_then(Value::as_str)
                                .unwrap_or_default()
                                .to_owned(),
                            description: v
                                .get("description")
                                .and_then(Value::as_str)
                                .unwrap_or_default()
                                .to_owned(),
                        });
                    }
                }
                tok = val
                    .get("next_page_token")
                    .or_else(|| val.get("nextPageToken"))
                    .and_then(Value::as_str)
                    .unwrap_or_default()
                    .to_owned();
                if tok.is_empty() {
                    break;
                }
            } else {
                break;
            }
        }
        if !all.is_empty() {
            return Ok(all);
        }
    }

    Ok(CLASSIC_GEMINI_VOICES
        .iter()
        .map(|&(name, gender, tone)| VoiceProfile {
            id: name.to_owned(),
            name: name.to_owned(),
            language: "multi".to_owned(),
            kind: gender.to_owned(),
            description: tone.to_owned(),
        })
        .collect())
}

fn chunk_script(text: &str, max_chars: usize) -> Vec<String> {
    let mut out = Vec::new();
    let mut cur = String::new();
    for para in text.split("\n\n").map(str::trim).filter(|p| !p.is_empty()) {
        if !cur.is_empty() && cur.chars().count() + 2 + para.chars().count() > max_chars {
            out.push(std::mem::take(&mut cur));
        }
        if !cur.is_empty() {
            cur.push_str("\n\n");
        }
        cur.push_str(para);
    }
    if !cur.is_empty() {
        out.push(cur);
    }
    if out.is_empty() && !text.trim().is_empty() {
        out.push(text.trim().to_owned());
    }
    out
}

fn chunk_passages(passages: &[DirectedPassage], max_chars: usize) -> Vec<Vec<DirectedPassage>> {
    let mut out = Vec::new();
    let mut cur = Vec::new();
    let mut chars = 0usize;
    for p in passages {
        let len = p.text.chars().count();
        if !cur.is_empty() && chars + len > max_chars {
            out.push(std::mem::take(&mut cur));
            chars = 0;
        }
        chars += len;
        cur.push(p.clone());
    }
    if !cur.is_empty() {
        out.push(cur);
    }
    out
}

fn gemini_synth_chunk(
    key: &str,
    model: &str,
    voice: &str,
    text_or_passages: Result<&str, &[DirectedPassage]>,
    style: Option<&str>,
) -> Result<Vec<i16>, VoiceError> {
    ensure_gemini_tts_model(model)?;
    let (url, body) = match text_or_passages {
        Err(passages) => {
            let content: Vec<Value> = passages
                .iter()
                .map(|p| {
                    let mut obj = json!({ "type": "text", "text": p.text });
                    if let Some(s) = &p.style
                        && !s.trim().is_empty()
                    {
                        obj["annotations"] =
                            json!([{ "type": "speech_metadata", "style": s.trim() }]);
                    }
                    obj
                })
                .collect();
            (
                "https://generativelanguage.googleapis.com/v1beta/interactions".to_owned(),
                json!({
                    "model": model,
                    "input": [{ "type": "user_input", "content": content }],
                    "response_format": { "type": "audio" },
                    "generation_config": { "speech_config": [{ "voice": voice }] },
                }),
            )
        }
        Ok(text) => {
            let prompt = match style.map(str::trim).filter(|s| !s.is_empty()) {
                Some(s) => format!(
                    "### DIRECTOR'S NOTES\n{s}\nRead the transcript exactly as written, nothing else.\n\n### TRANSCRIPT\n{text}"
                ),
                None => text.to_owned(),
            };
            (
                format!(
                    "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
                ),
                json!({
                    "contents": [{ "parts": [{ "text": prompt }] }],
                    "generationConfig": {
                        "responseModalities": ["AUDIO"],
                        "speechConfig": { "voiceConfig": { "prebuiltVoiceConfig": { "voiceName": voice } } },
                    },
                }),
            )
        }
    };

    let agent = ureq::AgentBuilder::new()
        .timeout(Duration::from_secs(300))
        .build();
    let resp = agent
        .post(&url)
        .set("x-goog-api-key", key)
        .send_json(body)
        .map_err(|e| VoiceError::Failed(format!("Gemini TTS request failed: {e}")))?;
    let val: Value = resp
        .into_json()
        .map_err(|e| VoiceError::Failed(format!("Gemini TTS invalid JSON: {e}")))?;

    let b64 = if text_or_passages.is_err() {
        val.get("steps")
            .and_then(Value::as_array)
            .into_iter()
            .flatten()
            .filter(|st| st.get("type").and_then(Value::as_str) == Some("model_output"))
            .flat_map(|st| {
                st.get("content")
                    .and_then(Value::as_array)
                    .into_iter()
                    .flatten()
            })
            .filter(|c| c.get("type").and_then(Value::as_str) == Some("audio"))
            .filter_map(|c| c.get("data").and_then(Value::as_str))
            .next_back()
    } else {
        val.pointer("/candidates/0/content/parts")
            .and_then(Value::as_array)
            .into_iter()
            .flatten()
            .find_map(|p| p.pointer("/inlineData/data").and_then(Value::as_str))
    };

    let b64 = b64.ok_or_else(|| {
        VoiceError::Failed("Gemini TTS response contained no audio payload".to_owned())
    })?;
    let raw = base64::engine::general_purpose::STANDARD
        .decode(b64)
        .map_err(|e| VoiceError::Failed(format!("decode Gemini TTS base64 audio: {e}")))?;
    let pcm_bytes = if raw.starts_with(b"RIFF") {
        extract_wav_data_bytes(&raw).unwrap_or(&raw)
    } else {
        &raw
    };
    let samples: Vec<i16> = pcm_bytes
        .chunks_exact(2)
        .map(|c| i16::from_le_bytes([c[0], c[1]]))
        .collect();
    Ok(trim_edge_silence(&samples, 24_000))
}

fn synth_gemini(req: &ExternalTtsRequest) -> Result<ExternalTtsResult, VoiceError> {
    let model = req
        .model
        .as_deref()
        .filter(|s| !s.trim().is_empty())
        .map(str::to_owned)
        .or_else(|| {
            std::env::var("DP_GEMINI_TTS_MODEL")
                .ok()
                .filter(|s| !s.is_empty())
        })
        .unwrap_or_else(|| DEFAULT_GEMINI_TTS_MODEL.to_owned());
    // Iron-rule check runs BEFORE reading the API key or making any request.
    ensure_gemini_tts_model(&model)?;
    let key = gemini_api_key()?;
    let voice = req
        .voice
        .as_deref()
        .filter(|s| !s.trim().is_empty())
        .unwrap_or("Charon")
        .to_owned();

    let mut joined: Vec<i16> = Vec::new();
    let gap_samples = (24_000.0 * 0.45) as usize;
    if !req.passages.is_empty() {
        let chunks = chunk_passages(&req.passages, GEMINI_CHUNK_CHARS);
        for (i, ch) in chunks.iter().enumerate() {
            let part = gemini_synth_chunk(&key, &model, &voice, Err(ch), req.style.as_deref())?;
            if i > 0 {
                joined.resize(joined.len() + gap_samples, 0);
            }
            joined.extend_from_slice(&part);
        }
    } else {
        let chunks = chunk_script(&req.text, GEMINI_CHUNK_CHARS);
        for (i, ch) in chunks.iter().enumerate() {
            let part = gemini_synth_chunk(&key, &model, &voice, Ok(ch), req.style.as_deref())?;
            if i > 0 {
                joined.resize(joined.len() + gap_samples, 0);
            }
            joined.extend_from_slice(&part);
        }
    }
    // Trailing 0.3s room tone padding.
    joined.resize(joined.len() + (24_000.0 * 0.3) as usize, 0);

    let mut pcm_bytes = Vec::with_capacity(joined.len() * 2);
    for s in &joined {
        pcm_bytes.extend_from_slice(&s.to_le_bytes());
    }
    let wav = wrap_pcm16_wav(&pcm_bytes, 24_000, 1);

    let out_path = Path::new(&req.output);
    if let Some(parent) = out_path.parent()
        && !parent.as_os_str().is_empty()
    {
        std::fs::create_dir_all(parent)
            .map_err(|e| VoiceError::Failed(format!("create output dir: {e}")))?;
    }
    std::fs::write(out_path, &wav)
        .map_err(|e| VoiceError::Failed(format!("write WAV {}: {e}", out_path.display())))?;

    let duration = (joined.len() as f64) / 24_000.0;
    Ok(ExternalTtsResult {
        engine: "gemini".to_owned(),
        output: req.output.clone(),
        duration,
        voice,
        model,
        alignment: None,
    })
}

/// Wraps raw signed 16-bit little-endian PCM bytes in a canonical 44-byte RIFF WAV header.
pub fn wrap_pcm16_wav(pcm_bytes: &[u8], sample_rate: u32, channels: u16) -> Vec<u8> {
    let data_len = pcm_bytes.len() as u32;
    let riff_size = 36u32.saturating_add(data_len);
    let block_align = channels * 2;
    let byte_rate = sample_rate * u32::from(block_align);
    let mut out = Vec::with_capacity(44 + pcm_bytes.len());
    out.extend_from_slice(b"RIFF");
    out.extend_from_slice(&riff_size.to_le_bytes());
    out.extend_from_slice(b"WAVE");
    out.extend_from_slice(b"fmt ");
    out.extend_from_slice(&16u32.to_le_bytes());
    out.extend_from_slice(&1u16.to_le_bytes()); // PCM
    out.extend_from_slice(&channels.to_le_bytes());
    out.extend_from_slice(&sample_rate.to_le_bytes());
    out.extend_from_slice(&byte_rate.to_le_bytes());
    out.extend_from_slice(&block_align.to_le_bytes());
    out.extend_from_slice(&16u16.to_le_bytes());
    out.extend_from_slice(b"data");
    out.extend_from_slice(&data_len.to_le_bytes());
    out.extend_from_slice(pcm_bytes);
    out
}

fn extract_wav_data_bytes(wav: &[u8]) -> Option<&[u8]> {
    if wav.len() < 12 || &wav[0..4] != b"RIFF" || &wav[8..12] != b"WAVE" {
        return None;
    }
    let mut pos = 12;
    while pos + 8 <= wav.len() {
        let id = &wav[pos..pos + 4];
        let size = u32::from_le_bytes(wav[pos + 4..pos + 8].try_into().ok()?) as usize;
        pos += 8;
        if id == b"data" {
            let end = pos.saturating_add(size).min(wav.len());
            return Some(&wav[pos..end]);
        }
        pos = pos.saturating_add(size + (size & 1));
    }
    None
}

fn wav_duration_secs(wav: &[u8]) -> Option<f64> {
    if wav.len() < 44 || &wav[0..4] != b"RIFF" || &wav[8..12] != b"WAVE" {
        return None;
    }
    let mut byte_rate = 0u32;
    let mut data_len = 0usize;
    let mut pos = 12;
    while pos + 8 <= wav.len() {
        let id = &wav[pos..pos + 4];
        let size = u32::from_le_bytes(wav[pos + 4..pos + 8].try_into().ok()?) as usize;
        pos += 8;
        if id == b"fmt " && size >= 16 && pos + 16 <= wav.len() {
            byte_rate = u32::from_le_bytes(wav[pos + 8..pos + 12].try_into().ok()?);
        } else if id == b"data" {
            data_len = size.min(wav.len().saturating_sub(pos));
        }
        pos = pos.saturating_add(size + (size & 1));
    }
    (byte_rate > 0 && data_len > 0).then(|| data_len as f64 / f64::from(byte_rate))
}

fn trim_edge_silence(samples: &[i16], sample_rate: u32) -> Vec<i16> {
    // -50 dBFS ≈ 0.00316 * 32767 ≈ 104
    const THRESH: i16 = 104;
    let pad = (sample_rate / 50) as usize; // keep 20ms soft lead/tail
    let first = samples.iter().position(|&s| s.saturating_abs() >= THRESH);
    let last = samples.iter().rposition(|&s| s.saturating_abs() >= THRESH);
    match (first, last) {
        (Some(f), Some(l)) if f <= l => {
            let lo = f.saturating_sub(pad);
            let hi = (l + 1 + pad).min(samples.len());
            samples[lo..hi].to_vec()
        }
        _ => samples.to_vec(),
    }
}
