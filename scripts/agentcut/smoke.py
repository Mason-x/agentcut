#!/usr/bin/env python3
"""Smoke test: drive the engine headless, end to end, and check the export.

    source scripts/agentcut/env.sh
    scripts/agentcut/smoke.py [--bin-dir DIR] [--work DIR]

It makes two 3-second test clips with FFmpeg (1080p30, with a tone each).
Then it does two things:

- Over JSON-RPC (`concat-cli api`), it asks for the version and checks that
  the transition it is about to use is in the catalogue.
- Over MCP (`concat-mcp headless`), it creates a project, imports both
  clips, lays them end to end, puts a transition over the cut, saves, draws
  the frame at the cut, and exports H.264.

ffprobe then checks the export: H.264 at 1920x1080 and 30 fps, 180 frames,
with AAC sound. The script exits non-zero if any step fails.

env.sh first, so the binaries load the FFmpeg they were built against.
"""

import argparse
import hashlib
import json
import os
import pathlib
import shutil
import subprocess
import sys
import time

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
TRANSITION = "concat.whip-pan"


class Failure(Exception):
    pass


def tool_path(name):
    """FFmpeg's own tools from FFMPEG_DIR when env.sh set it, so they load
    the libraries LD_LIBRARY_PATH points at; the system's otherwise."""
    folder = os.environ.get("FFMPEG_DIR")
    if folder and (pathlib.Path(folder) / "bin" / name).exists():
        return str(pathlib.Path(folder) / "bin" / name)
    found = shutil.which(name)
    if not found:
        raise Failure(f"{name} is not on PATH")
    return found


def run(command):
    done = subprocess.run(command, capture_output=True, text=True)
    if done.returncode != 0:
        raise Failure(f"{command[0]} failed: {done.stderr.strip()[-800:]}")
    return done.stdout


def make_clip(out, source, tone):
    run([
        tool_path("ffmpeg"), "-v", "error", "-y",
        "-f", "lavfi", "-i", f"{source}=size=1920x1080:rate=30:duration=3",
        "-f", "lavfi", "-i", f"sine=frequency={tone}:sample_rate=48000:duration=3",
        "-c:v", "mpeg4", "-q:v", "2", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-shortest", str(out),
    ])


def step(name, started, note=""):
    print(f"ok   {name:<22} {time.monotonic() - started:7.2f}s  {note}".rstrip())


def json_rpc(binary):
    """Three calls over the stdin transport, one line each."""
    calls = [
        {"jsonrpc": "2.0", "id": 1, "method": "version"},
        {"jsonrpc": "2.0", "id": 2, "method": "catalogue.list", "params": {"kind": "transition"}},
        {
            "jsonrpc": "2.0",
            "id": 3,
            "method": "spec.validate",
            "params": {
                "spec": {
                    "version": 1,
                    "tracks": [
                        {
                            "id": "V1",
                            "items": [
                                {"kind": "title", "id": "t1", "start": 0.0, "duration": -1.0, "text": "Bad"}
                            ],
                        }
                    ],
                },
                "skipMediaProbe": True,
            },
        },
    ]
    started = time.monotonic()
    out = subprocess.run(
        [binary, "api"],
        input="".join(json.dumps(call) + "\n" for call in calls),
        capture_output=True, text=True, timeout=120,
    )
    if out.returncode != 0:
        raise Failure(f"concat-cli api exited {out.returncode}: {out.stderr.strip()[-800:]}")
    replies = {}
    for line in out.stdout.splitlines():
        message = json.loads(line)
        if "id" in message:
            replies[message["id"]] = message
    for call in calls:
        reply = replies.get(call["id"])
        if reply is None or "error" in reply:
            raise Failure(f"JSON-RPC {call['method']}: {json.dumps(reply)[:800]}")
    step("json-rpc version", started, json.dumps(replies[1]["result"]))
    caps = replies[1]["result"].get("capabilities", [])
    for cap in ("spec", "inspect", "luts", "finish", "overlays"):
        if cap not in caps:
            raise Failure(f"JSON-RPC version missing capability `{cap}`: {caps}")
    ids = [package.get("id") for package in replies[2]["result"]]
    for expected in (TRANSITION, "kdenlive.luma-wipe", "gl.accordion"):
        if expected not in ids:
            raise Failure(f"{expected} is not among the {len(ids)} transitions")
    step("json-rpc catalogue", started, f"{len(ids)} transitions (incl. kdenlive.luma-wipe & gl.*)")
    spec_check = replies[3]["result"]
    err_paths = [e.get("path") for e in spec_check.get("errors", [])]
    if spec_check.get("valid") is not False or "tracks[0].items[0].duration" not in err_paths:
        raise Failure(f"JSON-RPC spec.validate did not flag bad duration: {spec_check}")
    step("json-rpc spec.validate", started, f"flagged {err_paths}")


class Mcp:
    """An MCP client over the server's stdin and stdout."""

    def __init__(self, binary, roots, log):
        self.proc = subprocess.Popen(
            [binary, "headless"],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=log,
            text=True, bufsize=1,
            env=dict(
                os.environ,
                CONCAT_MCP_ROOTS=str(roots),
                XDG_DATA_HOME=str(pathlib.Path(roots) / "xdg-data"),
            ),
        )
        self.last = 0
        self.request("initialize", {
            "protocolVersion": "2025-06-18",
            "capabilities": {},
            "clientInfo": {"name": "agentcut-smoke", "version": "0"},
        })
        self.send({"jsonrpc": "2.0", "method": "notifications/initialized", "params": {}})

    def send(self, message):
        self.proc.stdin.write(json.dumps(message) + "\n")
        self.proc.stdin.flush()

    def request(self, method, params):
        self.last += 1
        self.send({"jsonrpc": "2.0", "id": self.last, "method": method, "params": params})
        while True:
            line = self.proc.stdout.readline()
            if not line:
                raise Failure(f"the MCP server closed during {method}")
            reply = json.loads(line)
            if reply.get("id") != self.last:
                continue
            if "error" in reply:
                raise Failure(f"{method}: {json.dumps(reply['error'])[:800]}")
            return reply["result"]

    def tool(self, name, /, *, note=None, **arguments):
        # name is positional-only: project_create takes a `name` of its own.
        started = time.monotonic()
        result = self.request("tools/call", {"name": name, "arguments": arguments})
        data = result.get("structuredContent")
        if data is None:
            text = "".join(c.get("text", "") for c in result.get("content", []) if c.get("type") == "text")
            try:
                data = json.loads(text)
            except ValueError:
                data = text
        if result.get("isError"):
            raise Failure(f"{name}: {json.dumps(data)[:800]}")
        step(f"mcp {name}", started, note(data) if note else "")
        return data

    def close(self):
        self.proc.stdin.close()
        self.proc.wait(timeout=120)


def check_export(out, expected_size="1920x1080"):
    probe = json.loads(run([
        tool_path("ffprobe"), "-v", "error", "-count_frames",
        "-show_streams", "-show_format", "-of", "json", str(out),
    ]))
    video = [s for s in probe["streams"] if s["codec_type"] == "video"]
    audio = [s for s in probe["streams"] if s["codec_type"] == "audio"]
    if len(video) != 1 or len(audio) != 1:
        raise Failure(f"expected one video and one audio stream, got {len(video)} and {len(audio)}")
    v, a = video[0], audio[0]
    found = {
        "video codec": v["codec_name"],
        "size": f"{v['width']}x{v['height']}",
        "rate": v["r_frame_rate"],
        "frames": v.get("nb_read_frames"),
        "audio codec": a["codec_name"],
    }
    wanted = {
        "video codec": "h264",
        "size": expected_size,
        "rate": "30/1",
        "frames": "180",
        "audio codec": "aac",
    }
    wrong = {k: (found[k], wanted[k]) for k in wanted if found[k] != wanted[k]}
    if wrong:
        raise Failure("the export is not what was asked for: "
                      + ", ".join(f"{k} {got} (wanted {want})" for k, (got, want) in wrong.items()))
    video_dur = float(v["duration"])
    audio_dur = float(a["duration"])
    if abs(audio_dur - video_dur) > 0.04:
        raise Failure(f"audio duration {audio_dur:.3f}s does not match video {video_dur:.3f}s")
    return found, float(probe["format"]["duration"])


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--bin-dir", default=str(ROOT / "src" / "target" / "debug"),
                        help="where concat-mcp and concat-cli are (default: the debug build)")
    parser.add_argument("--work", default=str(ROOT / "src" / "target" / "agentcut-smoke"),
                        help="a folder for the clips, the project and the export; emptied first")
    args = parser.parse_args()

    bin_dir = pathlib.Path(args.bin_dir).resolve()
    work = pathlib.Path(args.work).resolve()
    if work.exists():
        shutil.rmtree(work)
    media = work / "media"
    media.mkdir(parents=True)

    try:
        started = time.monotonic()
        make_clip(media / "a.mp4", "testsrc2", 440)
        make_clip(media / "b.mp4", "smptehdbars", 660)
        step("make test clips", started)

        json_rpc(str(bin_dir / "concat-cli"))

        with open(work / "mcp-stderr.log", "w") as log:
            mcp = Mcp(str(bin_dir / "concat-mcp"), work, log)

            # Verify M3 catalogue filters (DAEDAL + Kdenlive CC0 LUTs) and lut_import.
            filters = mcp.tool(
                "effects_list",
                note=lambda d: f"{len(d)} filters",
                kind="filter",
            )
            filter_ids = {p.get("id") for p in filters}
            for expected in ("daedal.stock-250d", "kdenlive.teal-orange"):
                if expected not in filter_ids:
                    raise Failure(f"missing built-in CC0 LUT `{expected}`")

            smoke_cube = work / "smoke_warm.cube"
            cube_lines = ["TITLE \"Smoke Identity\"", "LUT_3D_SIZE 2"]
            for b in range(2):
                for g in range(2):
                    for r in range(2):
                        cube_lines.append(f"{r}.0 {g}.0 {b}.0")
            smoke_cube.write_text("\n".join(cube_lines) + "\n")
            imported_lut = mcp.tool(
                "lut_import",
                note=lambda d: f"id={d.get('id')}, spdx={(d.get('licence') or {}).get('spdx')}",
                file=str(smoke_cube),
                name="Smoke Identity",
                family="test-lut",
                semantics=["smoke"],
                licence={
                    "spdx": "CC0-1.0",
                    "author": "agentcut smoke",
                    "source": "local:smoke",
                    "evidence": "generated identity table",
                    "checked": "2026-12-07",
                },
            )
            if imported_lut.get("id") != "user.smoke-identity":
                raise Failure(f"unexpected lut_import result: {imported_lut}")

            # Verify M5 built-in overlay catalogue (Noto Lottie, Fluent APNG, Iconify SVGs).
            overlays = mcp.tool(
                "overlays_list",
                note=lambda d: f"{len(d)} overlays",
            )
            overlay_ids = {o.get("id") for o in overlays}
            for expected in ("noto.fire", "fluent.fire", "lucide.sparkles"):
                if expected not in overlay_ids:
                    raise Failure(f"missing built-in overlay `{expected}`")

            created = mcp.tool("project_create", location=str(work), name="project")
            path = (created.get("path") if isinstance(created, dict) else None) or str(work / "project")
            spec = {
                "version": 1,
                "seed": 42,
                "video": {"name": "Smoke", "width": 1920, "height": 1080, "rateNum": 30, "rateDen": 1},
                "media": {
                    "clip_a": {"file": str(media / "a.mp4")},
                    "clip_b": {"file": str(media / "b.mp4")},
                    "fire_emoji": {"file": "overlay:noto.fire", "loop": True, "size": 256},
                    "spark_icon": {"file": "overlay:lucide.sparkles", "color": "#ffcc00", "size": 192},
                },
                "tracks": [
                    {
                        "id": "V1",
                        "items": [
                            {
                                "kind": "clip",
                                "id": "shot_a",
                                "media": "clip_a",
                                "start": 0.0,
                                "duration": 3.0,
                                "effects": [
                                    {"package": "daedal.stock-250d", "params": {"intensity": 60.0}},
                                ],
                                "audio": {"fadeOut": 0.02},
                            },
                            {
                                "kind": "clip",
                                "id": "shot_b",
                                "media": "clip_b",
                                "start": 3.0,
                                "duration": 3.0,
                                "audio": {"fadeIn": 0.02},
                            },
                        ],
                    },
                    {
                        "id": "V_trans",
                        "items": [
                            {
                                "kind": "transition",
                                "id": "tr_1",
                                "start": 2.6,
                                "duration": 0.8,
                                "package": "kdenlive.luma-wipe",
                                "params": {"luma": 4.0, "softness": 0.15},
                            },
                        ],
                    },
                    {
                        "id": "V_overlay_emoji",
                        "items": [
                            {
                                "kind": "clip",
                                "id": "ov_fire",
                                "media": "fire_emoji",
                                "start": 0.0,
                                "duration": 6.0,
                                "transform": {"offsetX": 0.38, "offsetY": -0.34, "scale": 0.22},
                            },
                        ],
                    },
                    {
                        "id": "V_overlay_icon",
                        "items": [
                            {
                                "kind": "clip",
                                "id": "ov_spark",
                                "media": "spark_icon",
                                "start": 0.0,
                                "duration": 6.0,
                                "transform": {"offsetX": -0.38, "offsetY": -0.34, "scale": 0.16},
                            },
                        ],
                    },
                ],
            }
            validated = mcp.tool("spec_validate", path=path, spec=spec)
            if not validated.get("valid"):
                raise Failure(f"spec_validate failed: {json.dumps(validated)[:600]}")
            applied1 = mcp.tool("spec_apply", path=path, spec=spec)
            if not applied1.get("changed"):
                raise Failure(f"first spec_apply reported no changes: {applied1}")
            applied2 = mcp.tool("spec_apply", path=path, spec=spec)
            if applied2.get("changed"):
                raise Failure(f"second spec_apply was not idempotent: {applied2}")
            read_back = mcp.tool("spec_read", path=path)
            applied3 = mcp.tool("spec_apply", path=path, spec=read_back)
            if applied3.get("changed"):
                raise Failure(f"spec_apply(spec_read) was not idempotent: {applied3}")
            mcp.tool("project_save", path=path)
            frame = work / "frame-at-cut.png"
            mcp.tool("preview_frame", path=path, time=3.0, output=str(frame))
            if not frame.is_file() or frame.stat().st_size == 0:
                raise Failure(f"no frame was written to {frame}")

            strip_path = work / "cuts-filmstrip.png"
            strip = mcp.tool(
                "cuts_filmstrip",
                note=lambda d: f"{d.get('totalCuts')} cut(s), {d.get('width')}x{d.get('height')}",
                path=path,
                output=str(strip_path),
                tileHeight=120,
            )
            if not strip_path.is_file() or strip.get("totalCuts") != 1:
                raise Failure(f"cuts_filmstrip unexpected: {strip}")

            sheet_path = work / "contact-sheet.png"
            sheet = mcp.tool(
                "contact_sheet",
                note=lambda d: f"{d.get('columns')}x{d.get('rows')} ({len(d.get('frames', []))} frames), {d.get('width')}x{d.get('height')}",
                path=path,
                output=str(sheet_path),
                count=6,
                columns=3,
                tileWidth=240,
            )
            if not sheet_path.is_file() or len(sheet.get("frames", [])) != 6:
                raise Failure(f"contact_sheet unexpected: {sheet}")
            if not all(isinstance(f.get("dhash"), str) and len(f["dhash"]) == 16 for f in sheet["frames"]):
                raise Failure(f"contact_sheet missing 16-hex dhash: {sheet['frames']}")

            otio_path = work / "timeline.otio"
            otio_res = mcp.tool(
                "spec_export_otio",
                note=lambda d: f"{d.get('trackCount')} tracks, {d.get('itemCount')} items -> {otio_path.name}",
                path=path,
                output=str(otio_path),
            )
            if not otio_path.is_file() or json.loads(otio_path.read_text()).get("OTIO_SCHEMA") != "Timeline.1":
                raise Failure(f"spec_export_otio invalid: {otio_res}")

            srt_path = work / "aligned.srt"
            aligned = mcp.tool(
                "speech_align",
                note=lambda d: f"{len(d.get('words', []))} words, matchRatio={d.get('matchRatio', 0):.2f}",
                script="In 1932, the cost reached $20,000.",
                words=[
                    {"text": "in", "start": 0.0, "end": 0.12},
                    {"text": "nineteen", "start": 0.12, "end": 0.4},
                    {"text": "thirty", "start": 0.4, "end": 0.65},
                    {"text": "two", "start": 0.65, "end": 0.85},
                    {"text": "the", "start": 0.85, "end": 0.95},
                    {"text": "cost", "start": 0.95, "end": 1.25},
                    {"text": "reached", "start": 1.25, "end": 1.55},
                    {"text": "twenty", "start": 1.55, "end": 1.85},
                    {"text": "thousand", "start": 1.85, "end": 2.2},
                    {"text": "dollars", "start": 2.2, "end": 2.6},
                ],
                duration=2.7,
                srtOutput=str(srt_path),
            )
            if not srt_path.is_file() or aligned.get("matchRatio", 0) < 0.99:
                raise Failure(f"speech_align unexpected: {aligned}")

            audio = mcp.tool(
                "audio_report",
                note=lambda d: f"{d.get('integratedLufs', 0):.1f} LUFS, peak {d.get('truePeakDbtp', 0):.2f} dBTP",
                path=path,
            )
            if not audio.get("hasAudio") or audio.get("integratedLufs") is None:
                raise Failure(f"audio_report unexpected: {audio}")

            lint = mcp.tool(
                "timeline_lint",
                note=lambda d: f"ok={d.get('ok')} ({d.get('errorCount')} err, {d.get('warningCount')} warn)",
                path=path,
            )
            if not lint.get("ok"):
                raise Failure(f"smoke timeline_lint expected clean timeline: {lint}")

            draft_out = work / "export-draft.mp4"
            draft_job = mcp.tool(
                "export_start",
                path=path,
                output=str(draft_out),
                quality="draft",
                codec="h264",
            )
            mcp.tool(
                "export_wait",
                note=lambda d: json.dumps(d)[:300],
                job=draft_job["job"],
                timeoutSeconds=600,
            )

            out = work / "export.mp4"
            job = mcp.tool(
                "export_start",
                path=path,
                output=str(out),
                quality="final",
                codec="h264",
            )
            exported = time.monotonic()
            mcp.tool("export_wait", note=lambda d: json.dumps(d)[:300],
                     job=job["job"], timeoutSeconds=600)
            took = time.monotonic() - exported

            out_repeat = work / "export-repeat.mp4"
            job2 = mcp.tool(
                "export_start",
                path=path,
                output=str(out_repeat),
                quality="final",
                codec="h264",
            )
            mcp.tool("export_wait", note=lambda d: json.dumps(d)[:300],
                     job=job2["job"], timeoutSeconds=600)

            exported_audio = mcp.tool(
                "audio_report",
                note=lambda d: f"{d.get('integratedLufs', 0):.2f} LUFS, peak {d.get('truePeakDbtp', 0):.2f} dBTP",
                file=str(out),
            )
            lufs = exported_audio.get("integratedLufs")
            tp = exported_audio.get("truePeakDbtp")
            if lufs is None or not (-14.6 <= lufs <= -13.4):
                raise Failure(f"final export loudness out of -14 LUFS target: {exported_audio}")
            if tp is None or tp > -0.95:
                raise Failure(f"final export true peak exceeded -1.0 dBTP: {exported_audio}")
            mcp.close()

        check_export(draft_out, expected_size="1280x720")
        found, duration = check_export(out, expected_size="1920x1080")
        sha_a = hashlib.sha256(out.read_bytes()).hexdigest()
        sha_b = hashlib.sha256(out_repeat.read_bytes()).hexdigest()
        if sha_a != sha_b:
            raise Failure(f"final export is not bit-identical across runs: {sha_a} != {sha_b}")
        print(f"ok   determinism            sha256={sha_a[:16]}... (2x identical)")
        print(f"ok   export                 {took:7.2f}s  "
              f"{', '.join(f'{k} {v}' for k, v in found.items())}, {duration:.2f} s, "
              f"{int(found['frames']) / took:.0f} frames/s")
        print(f"pass  {out}")
        return 0
    except Failure as failure:
        print(f"FAIL  {failure}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
