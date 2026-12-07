---
name: agentcut-editor
description: Author, validate, inspect, and export video timelines declaratively with agentcut EditSpec over MCP or CLI JSON-RPC.
---

# agentcut Editor Skill

Use this workflow whenever assembling, editing, grading, captioning, or finishing a video with `agentcut` (`concat-mcp` or `concat-cli api`).

## Core Principles

1. **Declarative first**: Always author or modify timelines through `spec_validate` -> `spec_apply` -> `project_save` rather than issuing dozens of imperative `clip_add`/`clip_trim` calls.
   - Choose clear symbolic IDs (`media`: `"ch_01"`, `"vo"`, `"bgm"`; `tracks`: `"V1"`, `"V_overlay_1"`, `"FX_grade"`, `"A_speech"`, `"A_music"`; `items`: `"shot_01"`, `"tr_01"`).
   - `spec_apply` is idempotent and commits one atomic undo step; re-applying an unchanged spec returns `changed: false`.
2. **Deterministic seeding**: Always set an explicit integer `seed` on `EditSpec` (and pass it to `export_start`) so procedural shaders (`agentcut.film_grain`, `agentcut.light_leak`, etc.) render bit-identically across draft, preview, and final exports.
3. **Hard cuts by default**: Use hard cuts between adjacent clips unless an intentional beat shift calls for a transition. When placing a transition (`kind: "transition"` on a track above `V1`), ensure each adjacent clip has sufficient duration (`duration <= 0.8 * min(prev, next)`).
4. **Semantic audio roles & finishing**:
   - Tag tracks with `role: "speech"`, `"music"`, `"sfx"`, or `"ambience"`.
   - Enable `audio.ducking` (default `-12 dB` on `music`/`ambience` under `speech`) and `audio.loudness` (`targetLufs: -14.0`, `truePeakDbtp: -1.0`).
   - Add short `fadeIn` / `fadeOut` (`0.015`–`0.05`s) on cut audio clips to eliminate `audio_pop_at_cut`.
5. **Commercial asset hygiene**:
   - Built-in LUTs (`effects_list(kind="filter")`) and built-in overlays (`overlays_list`) are pre-vetted for commercial use.
   - Whenever you use a `CC-BY*` asset (e.g. `noto.*` animated emoji overlays), record attribution from `overlays_list` / `effects_list` in your project credits.

## Standard Assembly & Export Loop

1. `concat_version` -> verify capabilities (`spec`, `inspect`, `luts`, `finish`, `overlays`, `voice`).
2. `project_create` (or `project_open` if existing). Keep project open within the same MCP/JSON-RPC session; never open the same folder from two processes concurrently.
3. `spec_validate(path, spec)` -> fix every reported `errors[]` field path before touching the timeline.
4. `spec_apply(path, spec)` -> `project_save(path)`.
5. **Inspect before rendering**:
   - `timeline_lint(path, checkVideoFrames=true, maxStaticGap=4.0)` -> fix `gap`, `flash_frame`, `text_outside_safe_area`, `overlapping_titles`, `transition_longer_than_clip`, `audio_pop_at_cut`, `blank_frame`, `long_still`.
   - `audio_report(path)` -> verify integrated LUFS near target, true peak `<= -1.0 dBTP`, zero clipping, no unintended long silences.
   - `cuts_filmstrip(path)` and `contact_sheet(path)` -> visually verify transitions, titles, overlays, and pacing.
6. **Draft -> Final**:
   - Render fast `quality: "draft"` (`1280x720`, CRF 28) for review.
   - Render `quality: "final"` (full res, CRF 18, `-14 LUFS` / `-1 dBTP` enforced).
   - Run `audio_report(file=final_mp4)` to verify the muxed deliverable itself.
7. **NLE Handoff (optional)**: Call `spec_export_otio(path, output="timeline.otio")` for DaVinci Resolve / Premiere review.
