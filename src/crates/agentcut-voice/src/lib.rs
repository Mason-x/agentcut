// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Script-aligned Whisper word timing and external TTS backends (`VoiceStudio`
//! HTTP and `Gemini TTS`-only) for agentcut.

#![forbid(unsafe_code)]

pub mod align;
pub mod spoken;
pub mod tokens;
pub mod tts;
pub mod types;

pub use align::{align_script, format_srt, transcribe_and_align};
pub use tts::{
    DEFAULT_GEMINI_TTS_MODEL, DEFAULT_VOICESTUDIO_URL, ensure_gemini_tts_model, list_voices,
    synthesize, voicestudio_healthy, voicestudio_url, wrap_pcm16_wav,
};
pub use types::{
    AlignedCue, AlignedTimeline, AlignedWord, DirectedPassage, ExternalTtsEngine,
    ExternalTtsRequest, ExternalTtsResult, TimedWord, VoiceError, VoiceProfile,
};

#[cfg(test)]
mod tests {
    use std::io::{Read, Write};
    use std::net::TcpListener;

    use super::*;

    #[test]
    fn spoken_forms_cover_english_and_chinese_numbers_years_money_and_math() {
        let has = |tok: &str, want: &[&str]| {
            let target: Vec<String> = want.iter().map(|s| (*s).to_owned()).collect();
            spoken::spoken_forms(tok).contains(&target)
        };
        assert!(has("$20,000", &["twenty", "thousand", "dollars"]));
        assert!(has("1932", &["nineteen", "thirty", "two"]));
        assert!(has("1905", &["nineteen", "oh", "five"]));
        assert!(has("3x", &["three", "x"]));
        assert!(has("x^2", &["x", "squared"]));
        assert!(has("3/4", &["three", "quarters"]));
        assert!(has("3.14", &["three", "point", "one", "four"]));
        assert!(has("15%", &["fifteen", "percent"]));
        assert!(has("22nd", &["twenty", "second"]));
        assert!(has("=", &["equals"]));
        assert!(has("12000", &["一", "万", "两", "千"]));
        assert!(has("15%", &["百", "分", "之", "十", "五"]));
    }

    #[test]
    fn alignment_preserves_script_text_handles_spoken_expansions_and_interpolates() {
        let script = "In 1932, the cost reached $20,000 (3x higher).";
        let heard = vec![
            TimedWord {
                text: "in".into(),
                start: 0.0,
                end: 0.15,
            },
            TimedWord {
                text: "nineteen".into(),
                start: 0.15,
                end: 0.45,
            },
            TimedWord {
                text: "thirty".into(),
                start: 0.45,
                end: 0.70,
            },
            TimedWord {
                text: "two".into(),
                start: 0.70,
                end: 0.90,
            },
            TimedWord {
                text: "the".into(),
                start: 0.95,
                end: 1.05,
            },
            // Deliberate ASR typo: "coast" instead of "cost" -> interpolated cleanly.
            TimedWord {
                text: "coast".into(),
                start: 1.05,
                end: 1.35,
            },
            TimedWord {
                text: "reached".into(),
                start: 1.35,
                end: 1.70,
            },
            TimedWord {
                text: "twenty".into(),
                start: 1.70,
                end: 2.00,
            },
            TimedWord {
                text: "thousand".into(),
                start: 2.00,
                end: 2.35,
            },
            TimedWord {
                text: "dollars".into(),
                start: 2.35,
                end: 2.70,
            },
            TimedWord {
                text: "three".into(),
                start: 2.75,
                end: 2.95,
            },
            TimedWord {
                text: "x".into(),
                start: 2.95,
                end: 3.10,
            },
            TimedWord {
                text: "higher".into(),
                start: 3.10,
                end: 3.50,
            },
        ];
        let tl = align_script(script, &heard, Some(3.6), "test");
        assert_eq!(tl.words.len(), 8);
        assert_eq!(tl.words[1].text, "1932,");
        assert!(tl.words[1].matched);
        assert!((tl.words[1].start - 0.15).abs() < 1e-3);
        assert!((tl.words[1].end - 0.90).abs() < 1e-3);

        // Unmatched "cost" keeps original script text and interpolates between "the" (1.05) and "reached" (1.35).
        assert_eq!(tl.words[3].text, "cost");
        assert!(!tl.words[3].matched);
        assert!((tl.words[3].start - 1.05).abs() < 1e-3);
        assert!((tl.words[3].end - 1.35).abs() < 1e-3);

        assert_eq!(tl.words[5].text, "$20,000");
        assert!(tl.words[5].matched);
        assert!((tl.words[5].start - 1.70).abs() < 1e-3);
        assert!((tl.words[5].end - 2.70).abs() < 1e-3);

        assert_eq!(tl.words[6].text, "(3x");
        assert!(tl.words[6].matched);
        assert_eq!(tl.cues.len(), 1);
        let srt = format_srt(&tl);
        assert!(srt.contains("00:00:00,000 --> 00:00:03,500"));
        assert!(srt.contains("$20,000"));
    }

    #[test]
    fn chinese_tokenization_and_alignment_split_multi_char_heard_pieces() {
        let script = "总面积达到12000平方米。";
        let heard = vec![
            TimedWord {
                text: "总面积".into(),
                start: 0.0,
                end: 0.6,
            },
            TimedWord {
                text: "达到".into(),
                start: 0.6,
                end: 1.0,
            },
            TimedWord {
                text: "一万两千".into(),
                start: 1.0,
                end: 1.8,
            },
            TimedWord {
                text: "平方米".into(),
                start: 1.8,
                end: 2.4,
            },
        ];
        let tl = align_script(script, &heard, Some(2.5), "test-zh");
        assert_eq!(tl.words.len(), 9);
        assert!(tl.match_ratio > 0.99, "match_ratio={}", tl.match_ratio);
        assert_eq!(tl.words[5].text, "12000");
        assert!((tl.words[5].start - 1.0).abs() < 1e-3);
        assert!((tl.words[5].end - 1.8).abs() < 1e-3);
        assert_eq!(tl.cues.len(), 1);
        assert_eq!(tl.cues[0].text, "总面积达到12000平方米。");
    }

    #[test]
    fn gemini_iron_rule_refuses_non_tts_models() {
        assert!(ensure_gemini_tts_model("gemini-3.8-flash-tts").is_ok());
        assert!(ensure_gemini_tts_model("gemini-3.8-flash-lite-tts").is_ok());
        assert!(ensure_gemini_tts_model("gemini-2.5-pro").is_err());
        assert!(ensure_gemini_tts_model("gemini-2.5-flash").is_err());
        assert!(ensure_gemini_tts_model("").is_err());

        let dir = tempfile::tempdir().unwrap();
        let err = synthesize(&ExternalTtsRequest {
            engine: ExternalTtsEngine::Gemini,
            text: "Hello".into(),
            output: dir.path().join("out.wav").to_string_lossy().into_owned(),
            voice: Some("Puck".into()),
            language: Some("en".into()),
            seed: None,
            style: None,
            model: Some("gemini-2.5-flash".into()),
            url: None,
            passages: Vec::new(),
        })
        .expect_err("non-TTS Gemini model must be rejected");
        assert!(err.to_string().contains("restricted to TTS"), "{err}");
    }

    #[test]
    fn voicestudio_client_lists_profiles_and_writes_wav_from_mock_server() {
        let listener = TcpListener::bind("127.0.0.1:0").expect("bind mock voicestudio");
        let addr = listener.local_addr().unwrap();
        let fake_wav = wrap_pcm16_wav(&vec![0u8; 48_000 * 2], 24_000, 1); // 1.0s mono 24kHz WAV
        let wav_clone = fake_wav.clone();

        let handle = std::thread::spawn(move || {
            for _ in 0..3 {
                let Ok((mut stream, _)) = listener.accept() else {
                    break;
                };
                let mut buf = [0u8; 4096];
                let n = stream.read(&mut buf).unwrap_or(0);
                let req = String::from_utf8_lossy(&buf[..n]);
                if req.starts_with("GET /health") {
                    let _ = stream.write_all(
                        b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok",
                    );
                } else if req.starts_with("GET /profiles") {
                    let body =
                        r#"[{"id":"demo1","name":"Narrator","language":"English","kind":"clone"}]"#;
                    let resp = format!(
                        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
                        body.len()
                    );
                    let _ = stream.write_all(resp.as_bytes());
                } else if req.starts_with("POST /generate") {
                    let head = format!(
                        "HTTP/1.1 200 OK\r\nContent-Type: audio/wav\r\nX-Audio-Duration: 1.0\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",
                        wav_clone.len()
                    );
                    let _ = stream.write_all(head.as_bytes());
                    let _ = stream.write_all(&wav_clone);
                }
            }
        });

        let base = format!("http://{addr}");
        assert!(voicestudio_healthy(Some(&base)));
        let profiles = list_voices(ExternalTtsEngine::Voicestudio, Some(&base), None).unwrap();
        assert_eq!(profiles.len(), 1);
        assert_eq!(profiles[0].id, "demo1");

        let dir = tempfile::tempdir().unwrap();
        let out_wav = dir.path().join("narration.wav");
        let res = synthesize(&ExternalTtsRequest {
            engine: ExternalTtsEngine::Voicestudio,
            text: "Hello world.".into(),
            output: out_wav.to_string_lossy().into_owned(),
            voice: Some("demo1".into()),
            language: Some("en".into()),
            seed: Some(42),
            style: Some("calm".into()),
            model: None,
            url: Some(base),
            passages: Vec::new(),
        })
        .expect("synthesize voicestudio");
        assert_eq!(res.engine, "voicestudio");
        assert!((res.duration - 1.0).abs() < 1e-3);
        assert_eq!(std::fs::read(&out_wav).unwrap(), fake_wav);
        let _ = handle.join();
    }
}
