---
name: agentcut-reviewer
description: Structured visual and audio quality review of an agentcut timeline using cuts_filmstrip, contact_sheet, timeline_lint, and audio_report.
---

# agentcut Reviewer Skill

Use this protocol when reviewing a rendered draft or assembled timeline before approving final export.

## Four-Signal Inspection Checklist

Run all four checks before making creative edits:

1. **Structural & Pixel Lint (`timeline_lint`)**
   - Pass `checkVideoFrames: true` and an appropriate `maxStaticGap` (e.g. `3.5`–`5.0`s for fast-paced explainers, `6.0`–`8.0`s for documentaries).
   - **Errors (must fix)**: `flash_frame`, `text_outside_safe_area` (with `offFrame: true`), `overlapping_titles`, `transition_longer_than_clip`, `audio_pop_at_cut`, `blank_frame`.
   - **Warnings (review intentionally)**: `gap` (intentional black beat vs accidental hole), `long_still` (intentional hold vs stuck shot), safe-margin encroachments.
2. **Audio Loudness & Faults (`audio_report`)**
   - Verify `integratedLufs` is within `±1.0 LU` of target (typically `-14.0 LUFS` for web/YouTube).
   - Verify `truePeakDbtp <= -1.0 dBTP` and `totalClippedSamples == 0`.
   - Inspect `silences[]`: any gap > `1.5`s mid-narration usually signals a missing audio stem or mistimed cut.
3. **Cut Boundaries (`cuts_filmstrip`)**
   - Inspect `-2f`, `-1f`, `+0f`, `+1f` around every cut.
   - Check for leftover single frames from the outgoing clip, broken dissolve handles, abrupt grade jumps, or overlays popping off/on one frame early/late.
4. **Film Pacing & Visual Diversity (`contact_sheet`)**
   - Inspect the contact sheet grid for color/exposure continuity, readable titles/lower-thirds, and visual variety across beats.
   - Use per-frame `dhash` values (Hamming distance `< 6`) to spot accidentally duplicated B-roll or frozen chapters.

## Triage & Escalation Discipline

- Separate **mechanical defects** (pops, off-frame text, blank frames, loudness violations) from **creative defects** (pacing, shot choice, grading taste). Fix all mechanical defects first in one atomic `spec_apply`.
- Cap review-and-fix iterations at **2–3 rounds** per draft; if a defect persists after 2 targeted fixes, report exact timestamps, frame indices, and `cuts_filmstrip` evidence to the human director instead of looping blindly.
