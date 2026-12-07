---
name: agentcut-voice-direct
description: Direct narration synthesis (VoiceStudio HTTP or Gemini TTS-only) and script-forced Whisper word alignment for frame-accurate editing and captions.
---

# agentcut Voice Direction & Alignment Skill

Use this skill when generating voiceover tracks, directing vocal tone, and producing word-accurate timestamps / SRT captions with `agentcut`'s `"voice"` tools (`voice_list`, `voice_speak`, `speech_align`).

## Voice Synthesis Backends

1. **Local VoiceStudio HTTP (`engine: "voicestudio"`)**:
   - Call `voice_list(engine="voicestudio")` first to discover available cloned/preset `profile_id` values.
   - Pass `seed` for reproducible takes and `style` (sent as `instruct`) for pacing/mood direction.
   - Configure server URL via `AGENTCUT_VOICESTUDIO_URL` (default `http://127.0.0.1:8000`).
2. **Gemini TTS (`engine: "gemini"`) — TTS-Only Rule**:
   - **ONLY** `gemini-*-tts` models (e.g. `gemini-3.8-flash-tts`, `gemini-3.8-flash-lite-tts`) and `/v1beta/voices` are permitted. Non-TTS models are refused by the engine.
   - Use `voice_list(engine="gemini", language="en-US")` to inspect voices.
   - Use `style` for overall delivery notes, or `passages: [{ text, style }]` for multi-beat dramatic shifts inside a single narration file.
   - Write punctuation for the ear: em-dashes and short sentences create natural breath beats; avoid raw URLs or dense markdown.

## Script-Forced Alignment (`speech_align`)

Raw ASR transcripts frequently misspell names, expand numbers (`$20,000` -> `twenty thousand dollars`), or garble technical terms. Always use `speech_align` instead of raw captions:

1. Pass both `audio` (path to the narration WAV/MP3) and the exact written `script` (or pass `align: true` directly on `voice_speak`).
2. `speech_align` runs Whisper DTW word timing (preferring `whisper-cli -ml 1` with automatic CPU fallback on GPU OOM, falling back to in-process `concat-speech`) and aligns the written script via multi-token spoken-form DP (handling English/Chinese numbers, years, currencies, fractions, percentages, ordinals, and math symbols).
3. Inspect `matchRatio`:
   - `>= 0.90`: clean alignment — safe for frame-accurate cut timing and captions.
   - `0.75..0.90`: inspect unmatched words (`matched: false`); usually caused by a mispronounced proper noun or a retaken line.
   - `< 0.75`: script and audio likely diverge (wrong chapter audio or skipped paragraph) — stop and verify before editing.
4. Pass `srtOutput: "captions.srt"` to generate clean sentence-grouped subtitles directly from the aligned script text.
