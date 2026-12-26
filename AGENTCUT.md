# agentcut

agentcut is a video editing engine for software agents, forked from
[Concat](https://github.com/jub0t/Concat). An agent drives it headless over
MCP or JSON-RPC. The agent describes the cut it wants and checks the result
with the engine's own eyes and ears before exporting.

It is general-purpose. Nothing in it belongs to one client: any program that
speaks MCP or JSON-RPC can use it, and client-specific glue lives in the
client.

## Why Concat

Concat was built API-first, which is why it is the base:

- **Engine and window are separate.** The editing engine lives in its own
  crates, and the window is one client of its API. Apart from the window's
  crate, nothing in the workspace depends on the UI toolkit (Slint).
- **It already has headless transports.**
  - An MCP server whose tools are generated from the API's request types.
  - JSON-RPC over stdio or a socket, with a token and allowed roots.
  - A command line for probing, rendering and previews.
- **Edits are checked transactions, with undo.** Several edits can be sent
  as one batch.
- **Time is kept in flicks** (1/705,600,000 s), so common frame rates and
  sample rates divide it evenly.
- **Compositing runs on the GPU** (wgpu) in linear light. Export links
  FFmpeg directly, with hardware encoders.
- **Effects, transitions and looks are packages.** Each package is a
  manifest with parameter ranges, a WGSL shader and pixel probes that test
  it.

## Branches and upstream

- `main` mirrors upstream `main` and is never committed to. GitHub's
  "Sync fork" keeps it current.
- `agentcut` is where the work happens. It starts from an upstream release
  tag (now `v0.2.13`), and each later upstream release is merged into it.
- Changes are additive where possible: new crates (`agentcut-*`), new effect
  packages and new API methods. An upstream file is edited only when there
  is no other way, and every such edit is listed at the end of this file.
- Nothing is sent upstream.

## Licence

- **The code.** agentcut is AGPL-3.0-or-later, inherited from Concat (see
  `LICENSE` and `LICENSING.md`). Anyone who receives a build, or uses a
  modified build over a network, is entitled to its source, which is this
  repository.
- **Your videos.** Videos made with the engine are not covered by the AGPL.
- **The window.** Concat's window uses Slint under GPL-3.0. agentcut's
  headless builds don't include it.
- **The name.** "Concat" is its author's trademark (`TRADEMARK.md`).
  agentcut builds are not Concat, and a distributed build must not carry
  Concat's name or icon.
- **Assets.** Every asset in agentcut's catalogue will carry its licence,
  and a policy decides what may be used. By default, an asset is admitted
  only if its licence allows commercial use and modification without
  share-alike: CC0 and public domain, CC BY with a named author, MIT, BSD,
  Apache-2.0, ISC and OFL. Non-commercial (NC), no-derivatives (ND),
  share-alike (SA) and unknown licences are rejected.
- **Excluded until checked.** Two upstream assets fail that policy or have
  not been checked against it yet, so agentcut's tools don't use them:
  - the Robust Video Matting weights (GPL-3.0);
  - the sound library Concat downloads from `concatapp/assets` (licences
    not yet checked).

## Building and running

On Linux, fetch the pinned FFmpeg build upstream CI uses (which includes
`libopenh264` and `libkvazaar`) and optionally install Mesa's software Vulkan
driver (`vulkan-swrast` / lavapipe, needed for the GPU driver-crash CPU
fallback test):

```sh
scripts/agentcut/ffmpeg.sh       # fetches CI FFmpeg into src/target/ci-ffmpeg/dev
source scripts/agentcut/env.sh   # points at CI FFmpeg and system ONNX Runtime
cd src                           # the Cargo workspace is src/, not the repo root
cargo build -p concat-mcp -p concat-cli
```

The toolchain is pinned in `src/rust-toolchain.toml`, and rustup installs it
on first use.

**Running it headless.** `target/debug/concat-mcp headless` serves MCP over
stdio. The server writes only under your home folder unless
`CONCAT_MCP_ROOTS` lists other folders. `docs/MCP.md` describes the tools.

**Checks and smoke test.**
- `scripts/agentcut/check.sh [log-folder]` runs upstream CI's engine checks on
  this machine: format, models, clippy with warnings as errors, the workspace
  tests on a real GPU, the uncontested 4K shader budget test, the corpus and
  the doc tests.
- `scripts/agentcut/smoke.py` drives both JSON-RPC (`concat-cli api`,
  including `spec.validate` and capability checks) and MCP (`concat-mcp
  headless`, including `spec_validate`, `spec_apply`, idempotent re-apply,
  `spec_read` round-trip, `preview_frame`, `cuts_filmstrip`, `contact_sheet`,
  `audio_report`, `timeline_lint`, and export) end to end, and checks streams,
  frame count, and audio/video duration parity with `ffprobe`.

## Plan

| Step | What | Done when |
|---|---|---|
| M0 Fork (done) | Fork, pinned toolchain, headless build, upstream's engine checks, smoke test | Checks pass; the smoke test exports |
| M1 Declarative edit spec (done) | The agent sends the whole edit as one document (`agentcut-spec`): tracks, clips, transitions, titles, looks/effect layers, sound layers and audio. Three methods/tools handle it over both JSON-RPC and MCP: `spec_validate` checks the spec, `spec_apply` diffs it against the project and commits the difference as one atomic transaction, and `spec_read` returns the project as a spec. Agent-chosen symbol names map to engine ids and persist in `Model::residual` (`agentcutSpecSymbols`). | Applying the same spec twice changes nothing the second time; errors point at the offending field |
| M2 Eyes and ears (done) | `agentcut-inspect` crate exposing four inspection methods/tools over JSON-RPC (`inspect.*`) and MCP: `cuts_filmstrip` shows the composited frames around each visual cut with labels and cut markers, `contact_sheet` shows the whole cut at a glance, `audio_report` gives ITU-R BS.1770-4 loudness (LUFS / LRA), 4× oversampled true peak (dBTP), silences and clipping on the exact float mix, and `timeline_lint` finds visual gaps, flash frames, text outside the safe area, overlapping titles, transitions longer than their clips, and waveform pops at audio cuts. | Every fault planted in a test project is found |
| M3 Catalogue and licences (done) | Effect manifests gain `[licence]` (SPDX, author, source, evidence, date checked), `family`, `semantics`, and `[luma]` (2D grayscale transition luma atlas bound at `@group(3)` via `luma_at(uv)`). `concat_effects::licence` enforces the commercial-use policy (`every_builtin_package_passes_licence_policy` fails on NC, ND, SA, copyleft-on-assets, or unknown/missing licences). Imports (via `scripts/agentcut/import_m3.py` with GPU probes generated by `concat-render --example gen_probes`): 456 clean MIT/BSD GL Transitions (`gl.*`, 26 adapted/external-texture/dissolve-duplicate shaders excluded), all 18 Kdenlive CC0 HD luma wipes as one `kdenlive.luma-wipe` transition with a `luma` enum parameter, and 12 CC0 Rec.709 `.cube` LUTs (8 `daedal.*` + 4 `kdenlive.*`). API/MCP exposes `family`, `semantics`, `licence` on `PackageInfo` and adds `catalogue.importLut` / `lut_import` (`"luts"` capability). | Catalogue licence test and every new package's GPU probes pass |
| M4 Determinism and finish (done) | `agentcut-finish` crate implements deterministic SplitMix64 seed conversion (`seed_to_f32`), `draft`/`final` render presets (`ExportPreset`), track roles (`TrackRole`), ITU-R BS.1770-4 / 4× true-peak measurement and 3-pass closed-loop loudness normalisation (default −14 LUFS, −1 dBTP with lossy codec headroom), and lookahead speech-triggered sidechain ducking (`apply_ducking`). Shader `Frame.seed` feeds `hash()` in `FORMAT2_BASICS` (no-op at `seed == 0`) across preview, inspection, and export; `AVFMT_FLAG_BITEXACT` guarantees bit-exact muxing. `EditSpec` persists `seed`, track `role`, and `audio` finish settings in `Model::residual`; `export.run` / `export_start` adds `quality` (`"draft"` / `"final"`), `seed`, and `audio` overrides (`"finish"` capability); `inspect.audioReport` / `audio_report` reports finished or `raw` timeline audio and measures exported `file` outputs directly. | Two full exports hash identically; distinct seeds change procedural output; draft downscales to 720p; final meets −14 LUFS / −1 dBTP and ducks music under speech |
| M5 Overlays (done) | `agentcut-overlay` crate adds Lottie (`velato 0.13` + `vello 0.12` on `wgpu 30`), pure-Rust APNG (`.apng` and animated `.png` via `acTL` chunk sniffing with full `DisposeOp`/`BlendOp` canvas compositing), numbered image sequences (directories, printf patterns like `frame_%04d.png`, and `.seq.json` manifests with natural numeric sorting), and `resvg 0.48` SVG icons with `currentColor` tinting. Ships 68 verified commercially-licensed built-in assets fetched via `scripts/agentcut/import_m5.py`: 16 Google Noto Emoji Animation Lottie JSONs (`noto.*`, `CC-BY-4.0`), 4 Microsoft Fluent UI Animated Emoji APNGs (`fluent.*`, `MIT`), and 48 Iconify SVG icons (`lucide.*` `ISC`, `tabler.*` `MIT`, `mdi.*` `Apache-2.0`), all checked by `concat_effects::licence::check_licence`. Pluggable `MediaProvider` hook in `concat-media` keeps `concat-media` GPU-free; `EditSpec.media` supports `overlay:<id>` URIs plus `color`, `fps`, `size`, and `loop` options; API/MCP exposes `overlay.list` / `overlays_list` and `overlay.import` / `overlay_import` (`"overlays"` capability). | Overlays land on the right frame in both preview and export, licence checks reject non-commercial packs, and repeated final exports hash identically |
| M6 Voice, Pixel QA, OTIO & Skills (done) | `agentcut-voice` crate adds script-forced Whisper word alignment (`speech.align` / `speech_align`, multi-token spoken-form DP for English & Chinese numbers/years/currency/ordinals/fractions/math + SRT export, preferring `whisper-cli -ml 1` with CPU fallback and falling back to in-process `concat-speech`) and external TTS backends (`speech.externalSpeak` / `voice_speak`, `speech.externalVoices` / `voice_list`, supporting local VoiceStudio HTTP and strictly TTS-only Gemini `gemini-*-tts` models + `/v1beta/voices`; `"voice"` capability). `agentcut-inspect` adds pixel-level `timeline_lint` checks (`blank_frame`, `long_still` via `checkVideoFrames` / `maxStaticGap` / `sampleFps`) and 64-bit `dhash` visual fingerprints on every `contact_sheet` frame. `agentcut-spec` adds standard OpenTimelineIO (`Timeline.1`) JSON export (`spec.exportOtio` / `spec_export_otio`). Generic agent skills ship under `skills/` (`agentcut-editor`, `agentcut-reviewer`, `agentcut-media-query`, `agentcut-voice-direct`). | Voice E2E, pixel QA (`blank_frame`/`long_still`/`dhash`), OTIO export, smoke test, and full workspace checks pass |
| M7 Picture levels and export speed (done) | An SDR export keeps the levels the compositor works in. A ten-bit file gets ten-bit planes (or sixteen-bit RGBA) straight from the GPU, and an eight-bit file gets deterministic triangular dither instead of plain rounding. Ten-bit SDR footage is read at sixteen bits. Eight-bit footage is read to the nearest level, where swscale's quick paths read it 1–2 levels dark, and ordinary 4:2:0 footage skips the filter graph. White no longer loses 0.4% on its way through swscale's sixteen-bit formats, HDR included. `hevc_nvenc` is given a bitrate ceiling by picture size (45 Mb/s at 4K30), because without one the driver holds a constant-quality file under the main tier of the smallest level that fits, about 22 Mb/s at 4K30 whatever the CRF; it also gets spatial AQ and, from 1440p up, split encoding on cards with two encoders. | A ten-bit file keeps the levels between eight-bit ones from decoding to encoding; CRF steers a 4K HEVC file; two exports hash identically; a ten-bit 4K export takes about as long as an eight-bit one did before |

Clients connect over MCP or JSON-RPC. Upstream already plans editing the
project that is open in the window ("live mode", upstream issue #337), so
agentcut doesn't build that.

## Upstream files changed

- `src/Cargo.toml` / `src/Cargo.lock`: register the additive `agentcut-finish`, `agentcut-overlay`, `agentcut-spec`, `agentcut-inspect`, and `agentcut-voice` workspace crates (and link `png` to `concat-effects` / `concat-mcp`).
- `src/crates/concat-core/src/shader.rs`: add `RevealMap::from_gray()`, `TransitionPass::luma`, and `TransitionPass::seed` for 2D luma wipe maps and deterministic transition seeding.
- `src/crates/concat-effects/{Cargo.toml,build.rs,src/{manifest.rs,licence.rs,catalogue.rs,shader.rs,looks.rs,lib.rs}}`: add `[licence]`, `[luma]`, `family`, and `semantics` to manifests; add `licence` policy validator and `every_builtin_package_passes_licence_policy`; embed built-in `.cube` LUTs and `.png` luma maps; bind `@group(3)` `luma_texture`/`luma_at(uv)` on transitions; add `Frame.seed` mixed into `FORMAT2_BASICS::hash` (no-op when `seed == 0.0`); add `looks::import_with_options()`.
- `src/crates/concat-render/src/{plan.rs,gpu.rs,gpu/tests.rs,reference.rs}`: bind `TransitionPass::luma` at `@group(3)` in `WgpuCompositor::transition_shader` / `encode_transition` (reusing `reveal_layout` and `reveal_group`); add `FramePlan::seed` propagated to effect and transition uniform buffers (with GPU determinism test `a_seed_deterministically_varies_random_shaders`).
- `src/crates/concat-media/src/{provider.rs,lib.rs,probe.rs,decode.rs}`: add a pluggable `MediaProvider` hook (`register_provider`, `probe_handled`, `open_handled`, and `DecoderImpl::Custom`) so `agentcut-overlay` plugs into `probe` and `Decoder::open` while keeping `concat-media` free of `wgpu`/`vello`/`velato`.
- `src/crates/concat-media/src/audio.rs`: track `Feed::end` as `self.end.max(end)` in `mux()` so encoders with B-frames (such as NVENC `p5`) don't pull the video end timestamp backwards on trailing reordered B-frames and truncate the end of the audio stream (with B-frame mux regression test); add `mix_f32()` for unclipped 48 kHz stereo float mixes; add `encode_f32_to_file()` for encoding mastered float mixes at configurable bitrates; set `AVFMT_FLAG_BITEXACT` on audio mix and mux outputs.
- `src/crates/concat-media/src/encode.rs`: honour `hardware: false` for `VideoCodec::Hevc` on Linux and Windows (falling back to `libkvazaar` / `hevc_mf`, matching `VideoCodec::H264`) instead of always picking `hevc_nvenc` first; set `AVFMT_FLAG_BITEXACT` on video encoder container contexts.
- `src/crates/concat-export/{Cargo.toml,src/lib.rs}`: link `agentcut-finish`; add `ExportRequest::{seed, audio_finish}`, `ExportAudioFinish`, `mix_finished_f32()`, and `PreviewSources::with_seed()` to run ducking + loudness mastering during export and propagate `seed` through frames, transitions, previews, and resume keys.
- `src/crates/concat-host/{Cargo.toml,src/{lib.rs,media.rs,session.rs,preview.rs,export.rs,consolidate.rs,export_apart.rs}}`: add `Session::commit_draft()` for atomic undoable spec diffs; add `Monitor::frame_seeded()`; forward `seed`, `audio_finish`, and `overlays_dir` through `export_apart::Order`; add `init_overlays()` and classify `lottie`/`apng`/`image-sequence` overlays as `Video` and `svg` as `Image`.
- `src/crates/concat-host/tests/export.rs`: set `hardware: codec == VideoCodec::Hevc` in the `picture()` test helper to match `an_export_decodes_on_the_hardware_when_preferred`'s `hardware: true` probe at `160x90` (Kvazaar requires dimensions divisible by 8).
- `src/crates/concat-text/src/lib.rs`: allow 1px anti-aliasing tolerance (`right - left <= rendered.block_width + 1`) in `a_box_smaller_than_the_words_grows_to_hold_them` for centred plates whose fractional width rounds down (seen with Liberation Sans on Arch/Omarchy).
- `src/crates/concat-api/{Cargo.toml,src/message.rs,src/contract.rs,src/lib.rs}`: expose `spec.validate`, `spec.apply`, `spec.read`, `spec.exportOtio` (backed by `agentcut-spec`), `inspect.cutsFilmstrip`, `inspect.contactSheet`, `inspect.audioReport` (supporting both open projects with `raw` toggle and direct exported `file` measurement), `inspect.timelineLint` (backed by `agentcut-inspect`, including optional pixel-level `blank_frame`/`long_still` checks), `catalogue.importLut` plus `family`/`semantics`/`licence` on `PackageInfo`, `overlay.list` / `overlay.import` (backed by `agentcut-overlay`), `speech.align` / `speech.externalSpeak` / `speech.externalVoices` (backed by `agentcut-voice`), and `ExportSpec::{quality, seed, audio}` (backed by `agentcut-finish`), advertising `"spec"`, `"inspect"`, `"luts"`, `"finish"`, `"overlays"`, and `"voice"` in `version.capabilities`.
- `src/crates/concat-server/src/json.rs`: update the `capabilities` list assertion for `"spec"`, `"inspect"`, `"luts"`, `"finish"`, `"overlays"`, and `"voice"`.
- `src/crates/concat-mcp/{Cargo.toml,src/schema.rs,src/tools.rs}`: register `spec_validate`, `spec_apply`, `spec_read`, `spec_export_otio`, `cuts_filmstrip`, `contact_sheet`, `audio_report`, `timeline_lint`, `lut_import`, `overlays_list`, `overlay_import`, `speech_align`, `voice_speak`, and `voice_list` MCP tools, document M4 finish/preset/file options on `export_start` and `audio_report`, share `EditSpec` under `$defs`, and raise the schema context budget from `190_000` to `205_000` bytes for the added voice/OTIO/QA tools.
- `src/crates/concat-core/src/frame.rs`: add `YuvLayout::ten_bit` and `sample_bytes()`, and take the layout in `Yuv420::byte_len()`, for ten-bit planes.
- `src/crates/concat-render/src/{compositor.rs,gpu.rs,lib.rs,gpu/tests.rs}`: add `SdrLevels` (`Nearest`, `Dithered`, `Sixteen`) and `Compositor::sdr_levels()`: previews and checks keep rounding to the nearest level, exports ask for dither or for sixteen bits. Read ten-bit planes and sixteen-bit RGBA back from the GPU, and upload sixteen-bit Rec. 709 frames.
- `src/crates/concat-media/src/{decode.rs,yuv.rs,deep.rs,treat.rs,pool.rs,lib.rs}`: read SDR sources of more than eight bits at sixteen when deep frames are asked for; scale eight-bit SDR with exact rounding and interpolated chroma; add `yuv.rs`, which converts video-range 8-bit 4:2:0 pictures at their own size without the filter graph and gives the graph's picture to within one level; add `deep.rs`, which corrects swscale's sixteen-bit white (255 × 256) where rows are copied in or out.
- `src/crates/concat-media/src/{encode.rs,ffi.rs}`: take sixteen-bit SDR frames and ten-bit planes; lend NVENC the finished planes instead of copying them (`ffi::lent`); give `hevc_nvenc` its ceiling (`nvenc_ceiling_kbps`), spatial AQ and split encoding.
- `src/crates/concat-export/src/{lib.rs,parts.rs}`: ask the compositor for the levels the file holds, seed each frame's dither from its exact time, and keep parts written before this change from being joined to new ones.
- `src/crates/concat-host/tests/export/consolidate.rs`: compare frame averages rather than one pixel, since dither moves single pixels by a level before H.264 quantises them.
