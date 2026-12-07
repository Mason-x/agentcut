// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Sequence alignment of a written script onto Whisper word timestamps, plus
//! `whisper-cli` DTW / in-process `concat-speech` transcription helpers.

use std::path::{Path, PathBuf};
use std::process::Command;

use concat_host::AppDirs;
use concat_media::{AudioDecoder, AudioOptions, SampleFormat};
use concat_speech::Transcriber;
use concat_speech::transcribe::TranscribeRequest;

use crate::spoken::spoken_forms;
use crate::tokens::{is_sentence_end, join_tokens, norm, tokenize};
use crate::types::{AlignedCue, AlignedTimeline, AlignedWord, TimedWord, VoiceError};

fn round3(v: f64) -> f64 {
    (v * 1000.0).round() / 1000.0
}

/// Splits multi-character CJK recognised pieces into single characters sharing
/// the piece's time span proportionally by normalised character count.
fn split_heard(heard: &[TimedWord]) -> Vec<TimedWord> {
    let mut out = Vec::with_capacity(heard.len());
    for h in heard {
        let ts = tokenize(&h.text);
        if ts.len() < 2 {
            out.push(h.clone());
            continue;
        }
        let lens: Vec<usize> = ts.iter().map(|t| norm(t).chars().count().max(1)).collect();
        let total: usize = lens.iter().sum::<usize>().max(1);
        let mut t0 = h.start;
        for (tok, len) in ts.into_iter().zip(lens) {
            let d = (h.end - h.start) * (len as f64) / (total as f64);
            out.push(TimedWord {
                text: tok,
                start: round3(t0),
                end: round3(t0 + d),
            });
            t0 += d;
        }
    }
    out
}

/// Aligns every word in `script` onto `heard_raw` recognised timestamps using
/// edit-distance DP with multi-token spoken-form expansion (`3x` ↔ `three x`,
/// `1932` ↔ `nineteen thirty two`, `$20,000` ↔ `twenty thousand dollars`, etc.).
///
/// The original script wording is always preserved; unmatched stretches share
/// the span between neighbouring aligned words weighted by normalised length.
pub fn align_script(
    script: &str,
    heard_raw: &[TimedWord],
    duration: Option<f64>,
    source: impl Into<String>,
) -> AlignedTimeline {
    let words: Vec<String> = tokenize(script)
        .into_iter()
        .filter(|w| !norm(w).is_empty() || spoken_forms(w).len() > 1)
        .collect();
    let heard = split_heard(heard_raw);

    let a: Vec<String> = words.iter().map(|w| norm(w)).collect();
    let b: Vec<String> = heard.iter().map(|w| norm(&w.text)).collect();
    let n = a.len();
    let m = b.len();

    let extra_reads = |t: &str| -> Vec<String> {
        let self_n = norm(t);
        spoken_forms(t)
            .into_iter()
            .filter(|f| f.len() > 1 || f.first().map(String::as_str) != Some(self_n.as_str()))
            .map(|f| f.join(""))
            .filter(|s| !s.is_empty())
            .collect()
    };
    let heard_as: Vec<Vec<String>> = heard.iter().map(|w| extra_reads(&w.text)).collect();
    let said_as: Vec<Vec<String>> = words.iter().map(|w| extra_reads(w)).collect();

    let cols = m + 1;
    let mut dp = vec![0u32; (n + 1) * cols];
    // Backpointer op: 0 = 1:1, 1 = skip script, 2 = skip heard, 3 = 1 heard -> K script, 4 = 1 script -> K heard
    let mut back = vec![0u8; (n + 1) * cols];
    let mut step_k = vec![1usize; (n + 1) * cols];

    for i in 0..=n {
        dp[i * cols] = i as u32;
        back[i * cols] = 1;
    }
    for j in 0..=m {
        dp[j] = j as u32;
        back[j] = 2;
    }

    for i in 1..=n {
        for j in 1..=m {
            let diag = dp[(i - 1) * cols + (j - 1)] + u32::from(a[i - 1] != b[j - 1]);
            let mut best = diag;
            let mut how = 0u8;
            let mut k = 1usize;

            let skip_a = dp[(i - 1) * cols + j] + 1;
            if skip_a < best {
                best = skip_a;
                how = 1;
            }
            let skip_b = dp[i * cols + (j - 1)] + 1;
            if skip_b < best {
                best = skip_b;
                how = 2;
            }

            for want in &heard_as[j - 1] {
                let mut got = String::new();
                for r in 1..=i {
                    got = format!("{}{got}", a[i - r]);
                    if got.len() > want.len() {
                        break;
                    }
                    if got == *want {
                        let cand = dp[(i - r) * cols + (j - 1)];
                        if cand < best {
                            best = cand;
                            how = 3;
                            k = r;
                        }
                        break;
                    }
                }
            }

            for want in &said_as[i - 1] {
                let mut got = String::new();
                for r in 1..=j {
                    got = format!("{}{got}", b[j - r]);
                    if got.len() > want.len() {
                        break;
                    }
                    if got == *want {
                        let cand = dp[(i - 1) * cols + (j - r)];
                        if cand < best {
                            best = cand;
                            how = 4;
                            k = r;
                        }
                        break;
                    }
                }
            }

            dp[i * cols + j] = best;
            back[i * cols + j] = how;
            step_k[i * cols + j] = k;
        }
    }

    let mut span: Vec<Option<(f64, f64)>> = vec![None; n];
    let (mut i, mut j) = (n, m);
    while i > 0 && j > 0 {
        let idx = i * cols + j;
        let how = back[idx];
        let k = step_k[idx];
        match how {
            0 => {
                if a[i - 1] == b[j - 1] {
                    span[i - 1] = Some((heard[j - 1].start, heard[j - 1].end));
                }
                i -= 1;
                j -= 1;
            }
            1 => i -= 1,
            2 => j -= 1,
            3 => {
                let h = &heard[j - 1];
                let lens: Vec<usize> = a[i - k..i]
                    .iter()
                    .map(|x| x.chars().count().max(1))
                    .collect();
                let total: usize = lens.iter().sum::<usize>().max(1);
                let mut t = h.start;
                for (q, len) in lens.into_iter().enumerate() {
                    let d = (h.end - h.start) * (len as f64) / (total as f64);
                    span[i - k + q] = Some((round3(t), round3(t + d)));
                    t += d;
                }
                i -= k;
                j -= 1;
            }
            4 => {
                span[i - 1] = Some((heard[j - k].start, heard[j - 1].end));
                i -= 1;
                j -= k;
            }
            _ => break,
        }
    }

    let mut aligned: Vec<AlignedWord> = words
        .into_iter()
        .enumerate()
        .map(|(index, text)| {
            let nrm = a[index].clone();
            match span[index] {
                Some((start, end)) => AlignedWord {
                    index,
                    text,
                    norm: nrm,
                    start,
                    end,
                    matched: true,
                },
                None => AlignedWord {
                    index,
                    text,
                    norm: nrm,
                    start: 0.0,
                    end: 0.0,
                    matched: false,
                },
            }
        })
        .collect();

    // Interpolate unmatched runs between neighbouring aligned anchors.
    let fallback_end = duration
        .or_else(|| heard.last().map(|w| w.end))
        .unwrap_or(0.0);
    let mut pos = 0;
    while pos < aligned.len() {
        if aligned[pos].matched {
            pos += 1;
            continue;
        }
        let mut end_idx = pos;
        while end_idx < aligned.len() && !aligned[end_idx].matched {
            end_idx += 1;
        }
        let t0 = if pos > 0 { aligned[pos - 1].end } else { 0.0 };
        let t1 = if end_idx < aligned.len() {
            aligned[end_idx].start.max(t0)
        } else {
            fallback_end.max(t0 + 0.35 * (end_idx - pos) as f64)
        };
        let lens: Vec<usize> = aligned[pos..end_idx]
            .iter()
            .map(|w| w.norm.chars().count().max(1))
            .collect();
        let total: usize = lens.iter().sum::<usize>().max(1);
        let mut t = t0;
        for (q, len) in lens.into_iter().enumerate() {
            let d = (t1 - t0) * (len as f64) / (total as f64);
            aligned[pos + q].start = round3(t);
            aligned[pos + q].end = round3(t + d);
            t += d;
        }
        pos = end_idx;
    }

    let matched_count = aligned.iter().filter(|w| w.matched).count();
    let match_ratio = if aligned.is_empty() {
        1.0
    } else {
        round3(matched_count as f64 / aligned.len() as f64)
    };

    let cues = group_cues(&aligned);
    let total_dur = duration
        .or_else(|| aligned.last().map(|w| w.end))
        .unwrap_or(0.0);

    AlignedTimeline {
        duration: round3(total_dur),
        source: source.into(),
        match_ratio,
        words: aligned,
        cues,
        srt_path: None,
    }
}

fn group_cues(words: &[AlignedWord]) -> Vec<AlignedCue> {
    let mut cues = Vec::new();
    let mut cur: Vec<AlignedWord> = Vec::new();
    for (i, w) in words.iter().enumerate() {
        cur.push(w.clone());
        if is_sentence_end(&w.text) || i + 1 == words.len() {
            let start = cur.first().map_or(0.0, |x| x.start);
            let end = cur.last().map_or(start, |x| x.end);
            let toks: Vec<String> = cur.iter().map(|x| x.text.clone()).collect();
            cues.push(AlignedCue {
                start,
                end,
                text: join_tokens(&toks),
                words: std::mem::take(&mut cur),
            });
        }
    }
    cues
}

/// Formats an [`AlignedTimeline`] as standard SubRip (`.srt`) subtitles.
pub fn format_srt(timeline: &AlignedTimeline) -> String {
    let mut out = String::new();
    for (i, cue) in timeline.cues.iter().enumerate() {
        out.push_str(&format!(
            "{}\n{} --> {}\n{}\n\n",
            i + 1,
            format_srt_time(cue.start),
            format_srt_time(cue.end.max(cue.start + 0.05)),
            cue.text
        ));
    }
    out
}

fn format_srt_time(secs: f64) -> String {
    let ms_total = (secs.max(0.0) * 1000.0).round() as u64;
    let h = ms_total / 3_600_000;
    let m = (ms_total % 3_600_000) / 60_000;
    let s = (ms_total % 60_000) / 1000;
    let ms = ms_total % 1000;
    format!("{h:02}:{m:02}:{s:02},{ms:03}")
}

/// Transcribes `audio_path` with `whisper-cli` (DTW word timestamps, auto CPU
/// fallback on GPU OOM) if installed, otherwise via in-process `concat-speech`
/// `Transcriber`, and aligns `script` onto the recognised word timings.
pub fn transcribe_and_align(
    audio_path: &Path,
    script: &str,
    language: &str,
    model_override: Option<&str>,
    dirs: &AppDirs,
    transcriber: Option<&Transcriber>,
) -> Result<AlignedTimeline, VoiceError> {
    if !audio_path.is_file() {
        return Err(VoiceError::Invalid(format!(
            "audio file does not exist: {}",
            audio_path.display()
        )));
    }
    let audio_dur = concat_media::probe(audio_path)
        .ok()
        .and_then(|info| info.duration.map(|d| d.as_f64()));

    // Prefer external `whisper-cli` with `--dtw` word timestamps when available.
    if let Some((bin, detected_model)) = locate_whisper_cli(language) {
        let model = model_override
            .map(PathBuf::from)
            .filter(|p| p.is_file())
            .unwrap_or(detected_model);
        let words = run_whisper_cli(&bin, &model, audio_path, language)?;
        return Ok(align_script(
            script,
            &words,
            audio_dur,
            "whisper-cli+script",
        ));
    }

    // Fall back to in-process `concat_speech::Transcriber` if an installed model exists.
    if let Some(tr) = transcriber {
        let status = Transcriber::status(dirs).map_err(VoiceError::Failed)?;
        let is_en = language.to_ascii_lowercase().starts_with("en");
        let chosen = model_override
            .and_then(|id| status.models.iter().find(|m| m.downloaded && m.id == id))
            .or_else(|| {
                status
                    .models
                    .iter()
                    .find(|m| m.downloaded && (is_en || !m.english_only))
            })
            .or_else(|| status.models.iter().find(|m| m.downloaded));
        if let Some(model) = chosen {
            let req = TranscribeRequest {
                path: audio_path.to_string_lossy().into_owned(),
                audio_stream: None,
                source_start: 0.0,
                window: audio_dur.unwrap_or(3600.0),
                language: (!model.english_only).then(|| language.to_owned()),
                model_id: model.id.clone(),
            };
            let segs = tr
                .transcribe(dirs, &req, |_| {})
                .map_err(|h| VoiceError::Failed(format!("whisper transcription failed: {h:?}")))?;
            let mut heard = Vec::new();
            for seg in segs {
                let toks = tokenize(&seg.text);
                if toks.is_empty() {
                    continue;
                }
                let lens: Vec<usize> = toks
                    .iter()
                    .map(|t| norm(t).chars().count().max(1))
                    .collect();
                let total: usize = lens.iter().sum::<usize>().max(1);
                let mut t = seg.start;
                for (tok, len) in toks.into_iter().zip(lens) {
                    let d = (seg.end - seg.start) * (len as f64) / (total as f64);
                    heard.push(TimedWord {
                        text: tok,
                        start: round3(t),
                        end: round3(t + d),
                    });
                    t += d;
                }
            }
            return Ok(align_script(
                script,
                &heard,
                audio_dur,
                format!("whisper-rs({})+script", model.id),
            ));
        }
    }

    Err(VoiceError::Failed(
        "no Whisper model or `whisper-cli` found; pass pre-transcribed `words`, set AGENTCUT_WHISPER_BIN/AGENTCUT_WHISPER_MODEL, or download a transcriber model via `models.download`"
            .to_owned(),
    ))
}

fn locate_whisper_cli(language: &str) -> Option<(PathBuf, PathBuf)> {
    let home = std::env::var_os("HOME").map(PathBuf::from);
    let bin_candidates = [
        std::env::var_os("AGENTCUT_WHISPER_BIN").map(PathBuf::from),
        std::env::var_os("DP_WHISPER_BIN").map(PathBuf::from),
        Some(PathBuf::from("/usr/bin/whisper-cli")),
        Some(PathBuf::from("/usr/local/bin/whisper-cli")),
        home.as_ref().map(|h| h.join(".local/bin/whisper-cli")),
        Some(PathBuf::from(
            "/mnt/nvme1t/Tools/whisper.cpp/bin/whisper-cli",
        )),
    ];
    let bin = bin_candidates.into_iter().flatten().find(|p| p.is_file())?;

    let is_en = language.to_ascii_lowercase().starts_with("en");
    let model_name = if is_en {
        "ggml-small.en.bin"
    } else {
        "ggml-small.bin"
    };
    let env_model = if is_en {
        std::env::var_os("AGENTCUT_WHISPER_MODEL").or_else(|| std::env::var_os("DP_WHISPER_MODEL"))
    } else {
        std::env::var_os("AGENTCUT_WHISPER_MODEL_MULTI")
            .or_else(|| std::env::var_os("DP_WHISPER_MODEL_MULTI"))
    };
    let model_candidates = [
        env_model.map(PathBuf::from),
        Some(PathBuf::from("/mnt/nvme1t/Tools/whisper.cpp/models").join(model_name)),
        home.as_ref()
            .map(|h| h.join(".local/share/whisper.cpp/models").join(model_name)),
        Some(PathBuf::from("/usr/share/whisper.cpp/models").join(model_name)),
    ];
    let model = model_candidates
        .into_iter()
        .flatten()
        .find(|p| p.is_file())?;
    Some((bin, model))
}

fn decode_to_16k_mono_wav(audio_path: &Path, wav_out: &Path) -> Result<(), VoiceError> {
    let opts = AudioOptions {
        rate: 16_000,
        channels: 1,
        format: SampleFormat::I16,
        ..AudioOptions::default()
    };
    let mut dec = AudioDecoder::open(audio_path, &opts)
        .map_err(|e| VoiceError::Failed(format!("decode audio for whisper: {e}")))?;
    let mut pcm: Vec<u8> = Vec::new();
    while let Some(frame) = dec
        .next_frame()
        .map_err(|e| VoiceError::Failed(format!("read audio frame: {e}")))?
    {
        pcm.extend_from_slice(&dec.bytes_of(&frame));
    }
    let wav = crate::tts::wrap_pcm16_wav(&pcm, 16_000, 1);
    std::fs::write(wav_out, wav)
        .map_err(|e| VoiceError::Failed(format!("write 16kHz temp WAV: {e}")))
}

fn run_whisper_cli(
    bin: &Path,
    model: &Path,
    audio_path: &Path,
    language: &str,
) -> Result<Vec<TimedWord>, VoiceError> {
    let tmp = std::env::temp_dir().join(format!(
        "agentcut-whisper-{}-{}",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map(|d| d.as_nanos())
            .unwrap_or(0)
    ));
    std::fs::create_dir_all(&tmp)
        .map_err(|e| VoiceError::Failed(format!("create temp dir: {e}")))?;
    let wav_16k = tmp.join("in16.wav");
    let out_base = tmp.join("out");

    let result = (|| -> Result<Vec<TimedWord>, VoiceError> {
        decode_to_16k_mono_wav(audio_path, &wav_16k)?;
        let lang_short = language.to_ascii_lowercase();
        let spaced = !(lang_short.starts_with("zh") || lang_short.starts_with("ja"));

        let mut args: Vec<String> = vec![
            "-m".into(),
            model.to_string_lossy().into_owned(),
            "-f".into(),
            wav_16k.to_string_lossy().into_owned(),
            "-l".into(),
            language.to_owned(),
            "-ml".into(),
            "1".into(),
        ];
        if spaced {
            args.push("-sow".into());
        }
        args.extend([
            "-oj".into(),
            "-of".into(),
            out_base.to_string_lossy().into_owned(),
            "-np".into(),
        ]);

        // Infer `--dtw` preset from standard ggml filename.
        if let Some(fname) = model.file_name().and_then(|s| s.to_str()) {
            for preset in [
                "tiny.en",
                "tiny",
                "base.en",
                "base",
                "small.en",
                "small",
                "medium.en",
                "medium",
            ] {
                if fname == format!("ggml-{preset}.bin") {
                    args.push("--dtw".into());
                    args.push(preset.into());
                    break;
                }
            }
        }
        if lang_short.starts_with("zh") {
            args.push("--prompt".into());
            args.push("以下是普通话的句子，使用简体中文。".into());
        }

        let mut out = Command::new(bin)
            .args(&args)
            .output()
            .map_err(|e| VoiceError::Failed(format!("spawn whisper-cli: {e}")))?;

        if !out.status.success() {
            let stderr = String::from_utf8_lossy(&out.stderr);
            let gpu_oom = stderr.contains("OutOfDeviceMemory")
                || stderr.contains("ggml_vulkan")
                || stderr.contains("vk::Device")
                || stderr.contains("CUDA")
                || stderr.contains("out of memory");
            if gpu_oom {
                args.push("-ng".into());
                out = Command::new(bin)
                    .args(&args)
                    .output()
                    .map_err(|e| VoiceError::Failed(format!("spawn whisper-cli -ng: {e}")))?;
            }
        }
        if !out.status.success() {
            return Err(VoiceError::Failed(format!(
                "whisper-cli failed: {}",
                String::from_utf8_lossy(&out.stderr)
            )));
        }

        let json_path = tmp.join("out.json");
        let raw = std::fs::read_to_string(&json_path)
            .map_err(|e| VoiceError::Failed(format!("read whisper-cli JSON: {e}")))?;
        let parsed: serde_json::Value = serde_json::from_str(&raw)
            .map_err(|e| VoiceError::Failed(format!("parse whisper-cli JSON: {e}")))?;

        let mut words = Vec::new();
        if let Some(arr) = parsed.get("transcription").and_then(|v| v.as_array()) {
            for seg in arr {
                let text = seg
                    .get("text")
                    .and_then(|v| v.as_str())
                    .unwrap_or("")
                    .trim();
                let from_ms = seg
                    .pointer("/offsets/from")
                    .and_then(|v| v.as_f64())
                    .unwrap_or(0.0);
                let to_ms = seg
                    .pointer("/offsets/to")
                    .and_then(|v| v.as_f64())
                    .unwrap_or(from_ms);
                if !norm(text).is_empty() || !spoken_forms(text).is_empty() {
                    words.push(TimedWord {
                        text: text.to_owned(),
                        start: round3(from_ms / 1000.0),
                        end: round3(to_ms / 1000.0),
                    });
                }
            }
        }
        Ok(words)
    })();

    let _ = std::fs::remove_dir_all(&tmp);
    result
}
