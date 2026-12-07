#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 agentcut contributors

"""Reproducible M3 catalogue importer for agentcut.

Generates built-in packages under `src/crates/concat-effects/packages/`:
  1. `kdenlive.luma-wipe`: all 18 Kdenlive CC0 HD luma wipes packed into one
     2D grayscale PNG atlas (`256x2592`) with a `luma` enum parameter.
  2. `daedal.*`: 8 CC0-1.0 Rec.709 33-point `.cube` LUTs from DAEDAL Film & Mono Pack.
  3. `kdenlive.*`: 4 CC0-1.0 `.cube` LUTs from Kdenlive (`data/luts/`).
  4. `gl.*`: clean original MIT / BSD-2-Clause / BSD-3-Clause transitions from
     `gl-transitions@3.7.0`, excluding external-texture shaders and any shader
     adapted/ported from Shadertoy, gists, blogs, or other unverified third-party
     sources.

Usage:
    python3 scripts/agentcut/import_m3.py [--sources src/target/m3-sources]
"""

from __future__ import annotations

import argparse
import json
import math
import pathlib
import re
import struct
import zlib
from typing import Any

CHECKED_DATE = "2026-12-07"

# GL Transitions explicitly excluded for provenance or external-texture reasons.
# Every exclusion here was verified from the GLSL header/source in gl-transitions@3.7.0.
EXCLUDED_GL_TRANSITIONS: dict[str, str] = {
    # External texture inputs (Kdenlive CC0 luma wipes are imported separately as kdenlive.luma-wipe)
    "DisplacementMap": "external texture + adapted from Codrops article",
    "LumaWipe": "external texture (replaced by kdenlive.luma-wipe)",
    # Adapted/ported from Shadertoy, gists, blogs, or copy-pasted third-party code
    "BurnThrough": "based on Morgan McGuire Shadertoy 4dS3Wd",
    "ColorDistance": "ported from third-party GitHub gist",
    "CrossZoom": "ported from third-party gist / rendermix / glfx.js",
    "Crosshatch": "adapted from third-party GitHub gist",
    "DefocusBlur": "ported from third-party gist / Wagner",
    "Fold": "ported from third-party GitHub gist",
    "GlitchMemories": "based on third-party work from natewave",
    "GridFlip": "ported from third-party GitHub gist",
    "Hexagonalize": "hexagonal math sourced from third-party blog",
    "HsvFade": "ported from third-party gist + blog HSV functions",
    "LeafWipe": "derived from external curve reference",
    "LuminanceMelt": "copy-pasted Ashima Arts webgl-noise + crosshatch derivative",
    "Mosaic": "ported from third-party GitHub gist",
    "PerlinDissolve": "based on byteblacksmith blog + Morgan McGuire Shadertoy 4dS3Wd",
    "Pixelize": "forked from third-party GitHub gist",
    "RadialWipe": "ported from third-party GitHub gist",
    "SimpleFlip": "ported from third-party GitHub gist",
    "Swirl": "ported from third-party GitHub gist",
    "TangentMotionBlur": "ported from codertw blog post",
    "TilesWave": "ported from third-party GitHub gist",
    "TvStatic": "hash snippet from byteblacksmith blog",
    "UndulatingBurnOut": "adapted from third-party GitHub gist",
    "ZoomInCircles": "ported from third-party GitHub gist",
    # Plain linear cross-fade duplicate (fails halfway_through_a_packaged_transition_is_not_a_dissolve;
    # concat.dissolve already provides linear cross-fade)
    "Fade": "plain dissolve duplicate of concat.dissolve",
}

# Concat transition shader host prelude identifiers that a GL Transition helper
# function or global variable must not shadow.
HOST_IDENTIFIERS = {
    "Frame",
    "Params",
    "VsOut",
    "from_texture",
    "from_sampler",
    "to_texture",
    "to_sampler",
    "frame",
    "params",
    "lut_texture",
    "lut_sampler",
    "luma_texture",
    "luma_sampler",
    "luma_at",
    "sample",
    "from_at",
    "to_at",
    "texel",
    "luma",
    "lut",
    "hash",
    "to_display",
    "from_display",
    "wheel_hue",
    "grade_wheels",
    "curve_at",
    "curve_is_straight",
    "grade_curves",
    "held",
    "look",
    "MID_GREY",
    "exposure",
    "to_log",
    "from_log",
    "contrast",
    "saturation",
    "BRADFORD",
    "CONES",
    "FROM_CONES",
    "planckian",
    "white_cones",
    "white_balance",
    "vs_main",
    "fs_main",
    "transition",
}

# Reserved parameter keys in Concat or WGSL -> safe replacement key.
RESERVED_PARAM_REMAP = {
    "intensity": "strength",
    "index": "slot_index",
    "target": "target_pt",
    "type": "mode",
}

# SPDX normalization from gl-transitions.json `license` field.
SPDX_MAP = {
    "MIT": "MIT",
    "BSD 2 Clause": "BSD-2-Clause",
    "BSD 3 Clause": "BSD-3-Clause",
}

# Kdenlive CC0 HD luma wipe ordering (0..=17) and human-readable labels.
KDENLIVE_LUMAS: list[tuple[str, str]] = [
    ("bi-linear_x.pgm", "Bi-Linear Horizontal"),
    ("bi-linear_y.pgm", "Bi-Linear Vertical"),
    ("burst.pgm", "Burst"),
    ("checkerboard_small.pgm", "Checkerboard Small"),
    ("clock.pgm", "Clock"),
    ("cloud.pgm", "Cloud"),
    ("curtain.pgm", "Curtain"),
    ("horizontal_blinds.pgm", "Horizontal Blinds"),
    ("linear_x.pgm", "Linear Horizontal"),
    ("linear_y.pgm", "Linear Vertical"),
    ("radial-bars.pgm", "Radial Bars"),
    ("radial.pgm", "Radial"),
    ("spiral.pgm", "Spiral"),
    ("spiral2.pgm", "Spiral 2"),
    ("square.pgm", "Square"),
    ("square2-bars.pgm", "Square Bars"),
    ("square2.pgm", "Square 2"),
    ("symmetric_clock.pgm", "Symmetric Clock"),
]

# DAEDAL Film & Mono Pack metadata (8 Rec.709 33-point CC0-1.0 LUTs).
DAEDAL_LUTS: list[dict[str, Any]] = [
    {
        "file": "DAEDAL_01_Stock_250D.cube",
        "id": "daedal.stock-250d",
        "name": "DAEDAL Stock 250D",
        "category": "Film",
        "family": "film-stock",
        "semantics": ["film", "daylight", "balanced", "color_grade"],
        "description": "Balanced daylight colour negative film stock look (Rec.709, CC0).",
    },
    {
        "file": "DAEDAL_02_Stock_500T.cube",
        "id": "daedal.stock-500t",
        "name": "DAEDAL Stock 500T",
        "category": "Film",
        "family": "film-stock",
        "semantics": ["film", "tungsten", "cool_shadows", "night", "color_grade"],
        "description": "Tungsten-balanced cinema film stock look for night and moody scenes (Rec.709, CC0).",
    },
    {
        "file": "DAEDAL_03_Portrait_400.cube",
        "id": "daedal.portrait-400",
        "name": "DAEDAL Portrait 400",
        "category": "Film",
        "family": "film-stock",
        "semantics": ["film", "portrait", "warm_skin", "soft", "color_grade"],
        "description": "Soft portrait film look with gentle roll-off and natural skin tones (Rec.709, CC0).",
    },
    {
        "file": "DAEDAL_04_Reversal_100.cube",
        "id": "daedal.reversal-100",
        "name": "DAEDAL Reversal 100",
        "category": "Film",
        "family": "slide-film",
        "semantics": ["film", "reversal", "vivid", "high_contrast", "color_grade"],
        "description": "Crisp slide reversal film look with punchy contrast and rich colour (Rec.709, CC0).",
    },
    {
        "file": "DAEDAL_05_Expired.cube",
        "id": "daedal.expired",
        "name": "DAEDAL Expired",
        "category": "Retro",
        "family": "vintage-film",
        "semantics": ["retro", "expired", "faded", "nostalgic", "color_grade"],
        "description": "Aged expired film look with shifted hues and lifted shadows (Rec.709, CC0).",
    },
    {
        "file": "DAEDAL_06_Home_Movie.cube",
        "id": "daedal.home-movie",
        "name": "DAEDAL Home Movie",
        "category": "Retro",
        "family": "vintage-film",
        "semantics": ["retro", "home_movie", "warm", "archival", "color_grade"],
        "description": "Warm archival home-movie colour palette (Rec.709, CC0).",
    },
    {
        "file": "DAEDAL_07_Mono_Silver.cube",
        "id": "daedal.mono-silver",
        "name": "DAEDAL Mono Silver",
        "category": "Mono",
        "family": "monochrome",
        "semantics": ["monochrome", "black_and_white", "silver", "classic", "color_grade"],
        "description": "Classic silver-gelatin monochrome film look (Rec.709, CC0).",
    },
    {
        "file": "DAEDAL_08_Mono_Contrast.cube",
        "id": "daedal.mono-contrast",
        "name": "DAEDAL Mono Contrast",
        "category": "Mono",
        "family": "monochrome",
        "semantics": ["monochrome", "black_and_white", "high_contrast", "noir", "color_grade"],
        "description": "Deep high-contrast monochrome film look for dramatic cuts (Rec.709, CC0).",
    },
]

# Kdenlive CC0-1.0 LUTs (`data/luts/`).
KDENLIVE_LUTS: list[dict[str, Any]] = [
    {
        "file": "BLUE_TINT.cube",
        "id": "kdenlive.blue-tint",
        "name": "Kdenlive Blue Tint",
        "category": "Cool",
        "family": "color-tint",
        "semantics": ["cool", "blue_tint", "cold", "color_grade"],
        "description": "Cool blue-tinted colour grade from Kdenlive's CC0 LUT collection.",
    },
    {
        "file": "CINEMATIC.cube",
        "id": "kdenlive.cinematic",
        "name": "Kdenlive Cinematic",
        "category": "Cinematic",
        "family": "cinematic-lut",
        "semantics": ["cinematic", "dramatic", "film", "color_grade"],
        "description": "Balanced cinematic contrast and colour grade from Kdenlive's CC0 LUT collection.",
    },
    {
        "file": "GREEN_TINT.cube",
        "id": "kdenlive.green-tint",
        "name": "Kdenlive Green Tint",
        "category": "Stylized",
        "family": "color-tint",
        "semantics": ["green_tint", "stylized", "tense", "color_grade"],
        "description": "Stylized green-tinted colour grade from Kdenlive's CC0 LUT collection.",
    },
    {
        "file": "TEAL_ORANGE.cube",
        "id": "kdenlive.teal-orange",
        "name": "Kdenlive Teal & Orange",
        "category": "Cinematic",
        "family": "cinematic-lut",
        "semantics": ["teal_orange", "cinematic", "blockbuster", "color_grade"],
        "description": "Classic teal-and-orange split-tone colour grade from Kdenlive's CC0 LUT collection.",
    },
]

LUT_SHADER = (
    "// The table, carried past its ends, and nothing else; the host mixes it\n"
    "// by intensity.\n"
    "fn effect(uv: vec2<f32>) -> vec4<f32> {\n"
    "    let c = sample(uv);\n"
    "    return vec4<f32>(look(c.rgb), c.a);\n"
    "}\n"
)


def toml_str(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def toml_str_list(values: list[str]) -> str:
    return "[" + ", ".join(toml_str(v) for v in values) + "]"


def fmt_num(value: float) -> str:
    if isinstance(value, bool):
        return "1" if value else "0"
    if isinstance(value, int):
        return str(value)
    if math.isfinite(value) and abs(value - round(value)) < 1e-9:
        return str(int(round(value)))
    return f"{value:.6g}"


def to_kebab(name: str) -> str:
    s = re.sub(r"([a-z0-9])([A-Z])", r"\1-\2", name)
    s = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1-\2", s)
    s = re.sub(r"[^a-zA-Z0-9]+", "-", s).strip("-").lower()
    return s


def to_human_name(name: str) -> str:
    s = re.sub(r"([a-z0-9])([A-Z])", r"\1 \2", name)
    s = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1 \2", s)
    return s.replace("_", " ").strip()


def to_snake(name: str) -> str:
    s = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", name)
    s = re.sub(r"[^a-zA-Z0-9_]", "_", s).lower()
    s = re.sub(r"_+", "_", s).strip("_")
    if not s or not (s[0].isalpha() or s[0] == "_"):
        s = "p_" + s
    return s


def encode_gray_png(width: int, height: int, gray: bytes) -> bytes:
    """Writes an 8-bit grayscale (color type 0) PNG without external libraries."""
    assert len(gray) == width * height

    def chunk(tag: bytes, payload: bytes) -> bytes:
        crc = zlib.crc32(tag + payload) & 0xFFFFFFFF
        return struct.pack(">I", len(payload)) + tag + payload + struct.pack(">I", crc)

    raw = bytearray()
    row_len = width
    for y in range(height):
        raw.append(0)  # Filter type 0 (None)
        start = y * row_len
        raw.extend(gray[start : start + row_len])

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 0, 0, 0, 0)
    idat = zlib.compress(bytes(raw), level=9)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", idat)
        + chunk(b"IEND", b"")
    )


def read_pgm_p5(path: pathlib.Path) -> tuple[int, int, bytes]:
    data = path.read_bytes()
    idx = 0
    tokens: list[str] = []
    while len(tokens) < 4:
        while data[idx : idx + 1] in b" \t\r\n":
            idx += 1
        if data[idx : idx + 1] == b"#":
            idx = data.index(b"\n", idx) + 1
            continue
        end = idx
        while data[end : end + 1] not in b" \t\r\n":
            end += 1
        tokens.append(data[idx:end].decode("ascii"))
        idx = end
    assert tokens[0] == "P5", f"{path}: expected P5, got {tokens[0]}"
    w, h, maxval = int(tokens[1]), int(tokens[2]), int(tokens[3])
    assert maxval == 255, f"{path}: expected maxval 255, got {maxval}"
    payload = data[idx + 1 :]
    assert len(payload) == w * h, f"{path}: size mismatch {len(payload)} != {w * h}"
    return w, h, payload


def downsample_gray_area(src_w: int, src_h: int, src: bytes, dst_w: int, dst_h: int) -> bytes:
    """Fast box/area downsampling for 1920x1080 -> 256x144 (exact 7.5x)."""
    out = bytearray(dst_w * dst_h)
    # Precompute source coordinate spans for each destination x and y.
    x_spans = [
        (int(x * src_w / dst_w), max(int(x * src_w / dst_w) + 1, int((x + 1) * src_w / dst_w)))
        for x in range(dst_w)
    ]
    y_spans = [
        (int(y * src_h / dst_h), max(int(y * src_h / dst_h) + 1, int((y + 1) * src_h / dst_h)))
        for y in range(dst_h)
    ]
    for dy, (y0, y1) in enumerate(y_spans):
        row_out = dy * dst_w
        rows = [src[sy * src_w : (sy + 1) * src_w] for sy in range(y0, y1)]
        ny = len(rows)
        for dx, (x0, x1) in enumerate(x_spans):
            total = 0
            for r in rows:
                total += sum(r[x0:x1])
            count = ny * (x1 - x0)
            out[row_out + dx] = (total + count // 2) // count
    return bytes(out)


def import_kdenlive_luma_wipe(sources: pathlib.Path, packages_dir: pathlib.Path) -> None:
    lumas_dir = sources / "kdenlive" / "lumas"
    slice_w, slice_h = 256, 144
    atlas = bytearray()
    for fname, _ in KDENLIVE_LUMAS:
        w, h, payload = read_pgm_p5(lumas_dir / fname)
        atlas.extend(downsample_gray_area(w, h, payload, slice_w, slice_h))

    pkg_dir = packages_dir / "kdenlive.luma-wipe"
    pkg_dir.mkdir(parents=True, exist_ok=True)
    png_bytes = encode_gray_png(slice_w, slice_h * len(KDENLIVE_LUMAS), bytes(atlas))
    (pkg_dir / "lumas.png").write_bytes(png_bytes)

    values_str = ", ".join(str(i) for i in range(len(KDENLIVE_LUMAS)))
    labels_str = toml_str_list([label for _, label in KDENLIVE_LUMAS])
    manifest = f"""format = 2

[effect]
id = "kdenlive.luma-wipe"
name = "Luma Wipe (Kdenlive)"
kind = "transition"
category = "Wipe"
order = 40
description = "Wipes between shots using one of Kdenlive's 18 CC0 grayscale luma patterns."
family = "luma-wipe"
semantics = ["wipe", "luma", "matte", "scene_change", "geometric"]

[licence]
spdx = "CC0-1.0"
author = "Massimo Stella"
source = "https://github.com/KDE/kdenlive/tree/master/data/lumas/HD"
evidence = "REUSE.toml (data/lumas/HD/*.pgm -> CC0-1.0, Massimo Stella)"
checked = {toml_str(CHECKED_DATE)}

[[param]]
key = "luma"
label = "Pattern"
type = "enum"
min = 0
max = {len(KDENLIVE_LUMAS) - 1}
default = 0
values = [{values_str}]
labels = {labels_str}

[[param]]
key = "softness"
label = "Softness"
type = "float"
min = 0
max = 0.5
default = 0.15
step = 0.01

[[param]]
key = "invert"
label = "Invert"
type = "bool"
min = 0
max = 1
default = 0
step = 1

[luma]
file = "lumas.png"

[transition]
entry = "effect.wgsl"
xfade = "wipeleft"

[card]
progress = 0.5
"""
    shader = f"""// SPDX-License-Identifier: AGPL-3.0-or-later
// Luma map atlas: CC0-1.0 Massimo Stella (KDE Kdenlive data/lumas/HD)

struct Params {{
    luma: f32,
    softness: f32,
    invert: f32,
}}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {{
    let p = clamp(progress, 0.0, 1.0);
    let slices = {float(len(KDENLIVE_LUMAS)):.1f};
    let idx = clamp(round(params.luma), 0.0, slices - 1.0);
    let slice_h = {float(slice_h):.1f};
    let half_texel = 0.5 / slice_h;
    let local_y = clamp(uv.y, half_texel, 1.0 - half_texel);
    let atlas_uv = vec2<f32>(clamp(uv.x, 0.0, 1.0), (idx + local_y) / slices);
    var m = luma_at(atlas_uv);
    if (params.invert >= 0.5) {{
        m = 1.0 - m;
    }}
    let soft = clamp(params.softness, 0.0, 0.5);
    let edge = mix(-soft, 1.0 + soft, p);
    var w: f32;
    if (soft <= 1e-4) {{
        w = select(0.0, 1.0, m < p);
    }} else {{
        w = 1.0 - smoothstep(edge - soft, edge + soft, m);
    }}
    w = select(w, 0.0, p <= 0.0);
    w = select(w, 1.0, p >= 1.0);
    return mix(from_at(uv), to_at(uv), w);
}}
"""
    (pkg_dir / "effect.toml").write_text(manifest)
    (pkg_dir / "effect.wgsl").write_text(shader)
    print(f"Imported kdenlive.luma-wipe ({len(KDENLIVE_LUMAS)} slices, lumas.png = {len(png_bytes)} bytes)")


def import_cc0_luts(sources: pathlib.Path, packages_dir: pathlib.Path) -> None:
    daedal_dir = sources / "daedal" / "DAEDAL Film and Mono Pack" / "LUTs"
    for order, entry in enumerate(DAEDAL_LUTS, start=100):
        cube_text = (daedal_dir / entry["file"]).read_text(encoding="utf-8-sig")
        pkg_dir = packages_dir / entry["id"]
        pkg_dir.mkdir(parents=True, exist_ok=True)
        manifest = f"""format = 2

[effect]
id = {toml_str(entry["id"])}
name = {toml_str(entry["name"])}
kind = "filter"
category = {toml_str(entry["category"])}
order = {order}
description = {toml_str(entry["description"])}
family = {toml_str(entry["family"])}
semantics = {toml_str_list(entry["semantics"])}

[licence]
spdx = "CC0-1.0"
author = "DAEDAL"
source = "https://github.com/luciansofronie/daedal-downloads/releases/tag/packs-v1"
evidence = "LICENSE.txt in DAEDAL_Film_and_Mono_Pack.zip (CC0 1.0 Universal)"
checked = {toml_str(CHECKED_DATE)}

[lut]
file = "look.cube"

[wgsl]
entry = "effect.wgsl"
space = "display"
"""
        (pkg_dir / "effect.toml").write_text(manifest)
        (pkg_dir / "effect.wgsl").write_text(LUT_SHADER)
        (pkg_dir / "look.cube").write_text(cube_text)

    kdenlive_luts_dir = sources / "kdenlive" / "luts"
    for order, entry in enumerate(KDENLIVE_LUTS, start=120):
        cube_text = (kdenlive_luts_dir / entry["file"]).read_text(encoding="utf-8-sig")
        pkg_dir = packages_dir / entry["id"]
        pkg_dir.mkdir(parents=True, exist_ok=True)
        manifest = f"""format = 2

[effect]
id = {toml_str(entry["id"])}
name = {toml_str(entry["name"])}
kind = "filter"
category = {toml_str(entry["category"])}
order = {order}
description = {toml_str(entry["description"])}
family = {toml_str(entry["family"])}
semantics = {toml_str_list(entry["semantics"])}

[licence]
spdx = "CC0-1.0"
author = "KDE Kdenlive contributors"
source = "https://github.com/KDE/kdenlive/tree/master/data/luts"
evidence = "REUSE.toml (data/luts/*.cube -> CC0-1.0)"
checked = {toml_str(CHECKED_DATE)}

[lut]
file = "look.cube"

[wgsl]
entry = "effect.wgsl"
space = "display"
"""
        (pkg_dir / "effect.toml").write_text(manifest)
        (pkg_dir / "effect.wgsl").write_text(LUT_SHADER)
        (pkg_dir / "look.cube").write_text(cube_text)

    print(f"Imported {len(DAEDAL_LUTS)} daedal.* LUTs and {len(KDENLIVE_LUTS)} kdenlive.* LUTs")


def pack_rgba_u32(rgba: list[float]) -> int:
    r = max(0, min(255, int(round(float(rgba[0]) * 255.0))))
    g = max(0, min(255, int(round(float(rgba[1]) * 255.0))))
    b = max(0, min(255, int(round(float(rgba[2]) * 255.0))))
    a = max(0, min(255, int(round(float(rgba[3]) * 255.0)))) if len(rgba) >= 4 else 255
    return (r << 24) | (g << 16) | (b << 8) | a


def infer_bounds(
    default_val: float,
    ptype: str,
    pmeta: dict[str, Any],
    key: str,
    comp_idx: int | None = None,
) -> tuple[float, float, float, float]:
    """Returns (min, max, default, step) guaranteed to satisfy min <= default <= max."""
    if ptype == "bool":
        d = 1.0 if default_val else 0.0
        return (0.0, 1.0, d, 1.0)

    def pick_bound(raw: Any) -> float | None:
        if raw is None:
            return None
        if isinstance(raw, list):
            if comp_idx is not None and comp_idx < len(raw):
                return float(raw[comp_idx])
            return float(raw[0]) if raw else None
        return float(raw)

    lo = pick_bound(pmeta.get("min"))
    hi = pick_bound(pmeta.get("max"))
    step = pick_bound(pmeta.get("step"))

    d = float(default_val)
    if ptype in ("int", "ivec2"):
        d = float(int(round(d)))
        if lo is None:
            lo = 1.0 if d >= 1.0 else min(-10.0, d * 2.0)
        if hi is None:
            hi = max(10.0, d * 2.0) if d >= 0.0 else max(0.0, abs(d) * 2.0)
        if step is None or step <= 0:
            step = 1.0
    else:
        klow = key.lower()
        if lo is None or hi is None:
            if any(w in klow for w in ("dir", "offset", "shift", "vec")):
                default_lo, default_hi = -1.0, 1.0
            elif any(w in klow for w in ("center", "centre", "origin", "pos", "pivot", "target")):
                default_lo, default_hi = 0.0, 1.0
            elif d == 0.0:
                default_lo, default_hi = -1.0, 1.0
            elif d > 0.0:
                default_lo, default_hi = 0.0, max(1.0, d * 2.0)
            else:
                default_lo, default_hi = d * 2.0, 0.0
            if lo is None:
                lo = default_lo
            if hi is None:
                hi = default_hi
        if step is None or step < 0:
            step = 0.0

    # Ensure min <= d <= max and min < max.
    if lo > d:
        lo = d
    if hi < d:
        hi = d
    if hi <= lo:
        hi = lo + (1.0 if ptype in ("int", "ivec2") else 1.0)

    return (lo, hi, d, step)


def classify_gl_transition(tags: list[str], name: str) -> tuple[str, str, list[str]]:
    """Returns (category, family, semantics) from gl-transitions tags."""
    clean_tags = []
    seen = set()
    for t in tags or []:
        tok = re.sub(r"[^a-z0-9]+", "_", t.strip().lower()).strip("_")
        if tok and tok not in seen:
            seen.add(tok)
            clean_tags.append(tok)

    tag_set = set(clean_tags)
    lname = name.lower()

    if tag_set & {"wipe", "bars", "blinds", "curtain", "shutter", "stripes"} or "wipe" in lname:
        category, family = "Wipe", "wipe"
    elif tag_set & {"slide", "push", "pan", "swish", "whip"}:
        category, family = "Slide", "slide"
    elif tag_set & {"zoom", "scale", "fly", "tunnel", "dive"}:
        category, family = "Zoom", "zoom"
    elif tag_set & {"3d", "cube", "flip", "fold", "page", "card", "origami", "book", "door"}:
        category, family = "3D", "3d-motion"
    elif tag_set & {"glitch", "digital", "pixel", "pixelate", "mosaic", "crt", "vhs", "tv", "scan"}:
        category, family = "Glitch", "glitch"
    elif tag_set & {"light", "glow", "bloom", "flash", "flare", "burn", "fire", "spark", "lightning"}:
        category, family = "Light", "light-fx"
    elif tag_set & {"blur", "bokeh", "motion", "radial", "spin", "rotate", "whirl", "swirl", "vortex"}:
        category, family = "Motion", "motion-blur"
    elif tag_set & {"dissolve", "fade", "blend", "smoke", "ink", "paint", "watercolor", "organic", "noise", "cloud"}:
        category, family = "Dissolve", "organic-dissolve"
    elif tag_set & {"geometric", "grid", "tile", "tiles", "circle", "polygon", "triangle", "hex", "diamond", "pattern"}:
        category, family = "Geometric", "geometric"
    elif tag_set & {"distort", "distortion", "wave", "ripple", "water", "liquid", "warp", "lens", "refract"}:
        category, family = "Distort", "distortion"
    elif tag_set & {"color", "colour", "chromatic", "rgb", "duotone", "retro", "film", "halftone", "print"}:
        category, family = "Stylized", "stylized"
    else:
        category, family = "Creative", "creative"

    semantics = clean_tags if clean_tags else [family]
    return category, family, semantics


def adapt_gl_wgsl(
    name: str,
    wgsl_text: str,
    params_types: dict[str, str],
    default_params: dict[str, Any],
    params_meta: dict[str, Any],
) -> tuple[list[dict[str, Any]], str]:
    """Adapts a gl-transitions@3.7.0 WGSL file into Concat format-2 transition WGSL.

    Returns (concat_params_list, adapted_wgsl_source).
    """
    # 1. Extract struct Uniforms fields & uniform var name (usually `uniforms`, `unnamed` on LichtenbergBurn).
    um = re.search(r"struct\s+Uniforms\s*\{([^}]*)\}", wgsl_text, re.S)
    if not um:
        raise ValueError(f"{name}: missing struct Uniforms")
    wgsl_fields: dict[str, str] = {}
    for line in um.group(1).splitlines():
        line = line.strip().rstrip(",")
        if ":" in line:
            fk, ft = [x.strip() for x in line.split(":", 1)]
            wgsl_fields[fk] = ft

    uvar_m = re.search(
        r"@group\(0\)\s*@binding\(0\)\s*\n\s*var<uniform>\s+([A-Za-z_][A-Za-z0-9_]*)\s*:\s*Uniforms\s*;",
        wgsl_text,
    )
    if not uvar_m:
        raise ValueError(f"{name}: missing @group(0) @binding(0) uniform var")
    uvar_name = uvar_m.group(1)

    # Identify actual GL transition entry and getFromColor/getToColor function names
    # (LichtenbergBurn has mangled `_u0028_vf2_u003b` suffixes).
    tr_fn_m = re.search(r"^fn\s+(transition(?:_u0028_[A-Za-z0-9_]+)?)\s*\(", wgsl_text, re.M)
    if not tr_fn_m:
        raise ValueError(f"{name}: missing fn transition")
    orig_tr_fn = tr_fn_m.group(1)

    # 2. Strip host-incompatible declarations from the WGSL file:
    #    - header comments (we emit our own provenance header)
    #    - `@group(0) @binding(...) var ...;`
    #    - `var<private> _fragColor` / `var<private> _uv_1`
    #    - `fn main_1()` and `@fragment fn main(...)`
    lines = wgsl_text.splitlines()
    # Drop leading comments
    body_start = 0
    while body_start < len(lines) and (lines[body_start].strip().startswith("//") or not lines[body_start].strip()):
        body_start += 1
    body = "\n".join(lines[body_start:])

    # Strip @fragment fn main(...) and fn main_1() from the tail.
    tail_idx = body.find("\nfn main_1(")
    if tail_idx == -1:
        tail_idx = body.find("\n@fragment")
    if tail_idx == -1:
        raise ValueError(f"{name}: missing fn main_1 / @fragment tail")
    body = body[:tail_idx].rstrip()

    # Replace `struct Uniforms` with `struct GlUniforms` and strip `@group/@binding` globals.
    body = re.sub(r"\bstruct\s+Uniforms\b", "struct GlUniforms", body, count=1)
    body = re.sub(
        r"@group\(\d+\)\s*@binding\(\d+\)\s*\n\s*var(?:<[^>]+>)?\s+[A-Za-z_][A-Za-z0-9_]*\s*:[^;]+;\s*\n?",
        "",
        body,
    )
    body = re.sub(r"^var<private>\s+_fragColor\s*:[^;]+;\s*\n?", "", body, flags=re.M)
    body = re.sub(r"^var<private>\s+_uv_1\s*:[^;]+;\s*\n?", "", body, flags=re.M)

    # Replace getFromColor / getToColor bodies so they call Concat's from_at / to_at
    # and convert linear light -> display encoding (to_display) to match GLSL expectations!
    def replace_sampler_fn(src: str, prefix: str, concat_fn: str) -> str:
        pattern = re.compile(
            rf"(fn\s+{prefix}(?:_u0028_[A-Za-z0-9_]+)?\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*:\s*ptr<function,\s*vec2<f32>>\s*\)\s*->\s*vec4<f32>\s*\{{)[^}}]*\}}",
            re.S,
        )
        m = pattern.search(src)
        if not m:
            raise ValueError(f"{name}: missing {prefix}")
        header, arg = m.group(1), m.group(2)
        replacement = (
            f"{header}\n"
            f"    let _gl_p = (*{arg});\n"
            f"    let _gl_c = {concat_fn}(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));\n"
            f"    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);\n"
            f"}}"
        )
        return src[: m.start()] + replacement + src[m.end() :]

    body = replace_sampler_fn(body, "getFromColor", "from_at")
    body = replace_sampler_fn(body, "getToColor", "to_at")

    # 3. Rename any top-level declarations in `body` that collide with Concat's host prelude.
    #    Keep struct GlUniforms fields untouched!
    decl_names: set[str] = set()
    for m in re.finditer(r"^(?:fn|struct|const|var(?:<[^>]+>)?)\s+([A-Za-z_][A-Za-z0-9_]*)", body, re.M):
        decl_names.add(m.group(1))
    to_rename = sorted(decl_names & HOST_IDENTIFIERS)

    # Split out `struct GlUniforms { ... }` so member names inside it are never renamed.
    su_m = re.search(r"struct\s+GlUniforms\s*\{[^}]*\}", body, re.S)
    assert su_m is not None
    struct_def = su_m.group(0)
    rest = body[: su_m.start()] + body[su_m.end() :]

    for ident in to_rename:
        # Match standalone identifier not preceded by `.` (member access).
        rest = re.sub(rf"(?<!\.)\b{re.escape(ident)}\b", f"gl_{ident}", rest)

    target_tr_fn = f"gl_{orig_tr_fn}" if orig_tr_fn in to_rename else orig_tr_fn

    # 4. Build Concat [[param]] definitions, `struct Params`, and uniform assignments.
    concat_params: list[dict[str, Any]] = []
    params_struct_fields: list[str] = []
    uniform_assigns: list[str] = [
        f"    {uvar_name}.progress = clamp(progress, 0.0, 1.0);",
        f"    {uvar_name}.ratio = frame.size.x / max(frame.size.y, 1.0);",
    ]
    used_keys: set[str] = set()

    def alloc_key(raw: str) -> str:
        k = to_snake(raw)
        k = RESERVED_PARAM_REMAP.get(k, k)
        base = k
        n = 2
        while k in used_keys:
            k = f"{base}_{n}"
            n += 1
        used_keys.add(k)
        return k

    for orig_key, ptype in params_types.items():
        wgsl_field = orig_key if orig_key in wgsl_fields else f"{orig_key}_"
        wgsl_type = wgsl_fields[wgsl_field]
        pmeta = (params_meta or {}).get(orig_key) or {}
        default_val = default_params.get(orig_key, pmeta.get("default"))
        label_base = to_human_name(orig_key)
        is_color = bool(pmeta.get("color")) and ptype in ("vec3", "vec4")

        if is_color:
            ckey = alloc_key(orig_key)
            packed = pack_rgba_u32(default_val)
            concat_params.append(
                {
                    "key": ckey,
                    "label": label_base,
                    "type": "color",
                    "min": 0,
                    "max": 4294967295,
                    "default": packed,
                    "step": 0,
                }
            )
            params_struct_fields.append(f"    {ckey}: vec4<f32>,")
            if ptype == "vec3":
                uniform_assigns.append(f"    {uvar_name}.{wgsl_field} = params.{ckey}.rgb;")
            else:
                uniform_assigns.append(f"    {uvar_name}.{wgsl_field} = params.{ckey};")
        elif ptype in ("float", "int", "bool"):
            ckey = alloc_key(orig_key)
            lo, hi, d, step = infer_bounds(float(default_val), ptype, pmeta, orig_key)
            concat_params.append(
                {
                    "key": ckey,
                    "label": label_base,
                    "type": ptype,
                    "min": lo,
                    "max": hi,
                    "default": d,
                    "step": step,
                }
            )
            params_struct_fields.append(f"    {ckey}: f32,")
            if ptype == "bool":
                uniform_assigns.append(
                    f"    {uvar_name}.{wgsl_field} = select(0i, 1i, params.{ckey} >= 0.5);"
                )
            elif ptype == "int" or wgsl_type == "i32":
                uniform_assigns.append(
                    f"    {uvar_name}.{wgsl_field} = i32(round(params.{ckey}));"
                )
            else:
                uniform_assigns.append(f"    {uvar_name}.{wgsl_field} = params.{ckey};")
        elif ptype in ("vec2", "ivec2", "vec3", "vec4"):
            comp_names = ["x", "y", "z", "w"][: len(default_val)]
            scalar_type = "int" if ptype == "ivec2" else "float"
            comp_exprs = []
            for ci, cname in enumerate(comp_names):
                ckey = alloc_key(f"{orig_key}_{cname}")
                lo, hi, d, step = infer_bounds(
                    float(default_val[ci]), ptype, pmeta, orig_key, comp_idx=ci
                )
                concat_params.append(
                    {
                        "key": ckey,
                        "label": f"{label_base} {cname.upper()}",
                        "type": scalar_type,
                        "min": lo,
                        "max": hi,
                        "default": d,
                        "step": step,
                    }
                )
                params_struct_fields.append(f"    {ckey}: f32,")
                if ptype == "ivec2":
                    comp_exprs.append(f"i32(round(params.{ckey}))")
                else:
                    comp_exprs.append(f"params.{ckey}")
            vec_ctor = "vec2<i32>" if ptype == "ivec2" else f"{ptype}<f32>"
            uniform_assigns.append(
                f"    {uvar_name}.{wgsl_field} = {vec_ctor}({', '.join(comp_exprs)});"
            )
        else:
            raise ValueError(f"{name}: unsupported param type {ptype}")

    params_struct = ""
    if params_struct_fields:
        params_struct = "struct Params {\n" + "\n".join(params_struct_fields) + "\n}\n\n"

    wrapper = (
        f"fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {{\n"
        + "\n".join(uniform_assigns)
        + "\n"
        + "    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);\n"
        + f"    let out = {target_tr_fn}(&gl_uv);\n"
        + "    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));\n"
        + "}\n"
    )

    final_wgsl = (
        f"// Adapted from gl-transitions@3.7.0 ({name})\n"
        f"{params_struct}"
        f"{struct_def}\n\n"
        f"var<private> {uvar_name}: GlUniforms;\n"
        f"{rest}\n\n"
        f"{wrapper}"
    )
    return concat_params, final_wgsl


def import_gl_transitions(sources: pathlib.Path, packages_dir: pathlib.Path) -> tuple[int, int]:
    gl_pkg = sources / "gl-transitions" / "package"
    items = json.loads((gl_pkg / "gl-transitions.json").read_text())

    # Remove any stale gl.* packages from previous runs so exclusions stay clean.
    for old in packages_dir.glob("gl.*"):
        if old.is_dir():
            for child in old.iterdir():
                child.unlink()
            old.rmdir()

    imported = 0
    excluded = 0
    seen_ids: set[str] = set()

    for order, item in enumerate(items, start=200):
        name = item["name"]
        if name in EXCLUDED_GL_TRANSITIONS:
            excluded += 1
            continue
        if item.get("textures"):
            excluded += 1
            continue

        raw_lic = item.get("license", "")
        spdx = SPDX_MAP.get(raw_lic)
        if not spdx:
            raise ValueError(f"{name}: unmapped license `{raw_lic}`")
        author = (item.get("author") or "").strip() or "gl-transitions contributors"

        slug = to_kebab(name)
        pkg_id = f"gl.{slug}"
        if pkg_id in seen_ids:
            raise ValueError(f"Duplicate GL Transition id: {pkg_id} (from {name})")
        seen_ids.add(pkg_id)

        wgsl_path = gl_pkg / "wgsl" / f"{name}.wgsl"
        wgsl_text = wgsl_path.read_text()
        params_types = item.get("paramsTypes") or {}
        default_params = item.get("defaultParams") or {}
        params_meta = item.get("params") or {}

        concat_params, adapted_wgsl = adapt_gl_wgsl(
            name, wgsl_text, params_types, default_params, params_meta
        )

        category, family, semantics = classify_gl_transition(item.get("tags") or [], name)
        desc = (item.get("description") or f"{to_human_name(name)} transition from GL Transitions.").strip()
        preview = item.get("preview")
        if preview is None or not (0.0 <= float(preview) <= 1.0):
            preview = 0.5

        lines = [
            "format = 2",
            "",
            "[effect]",
            f"id = {toml_str(pkg_id)}",
            f"name = {toml_str(to_human_name(name))}",
            'kind = "transition"',
            f"category = {toml_str(category)}",
            f"order = {order}",
            f"description = {toml_str(desc)}",
            f"family = {toml_str(family)}",
            f"semantics = {toml_str_list(semantics)}",
            "",
            "[licence]",
            f"spdx = {toml_str(spdx)}",
            f"author = {toml_str(author)}",
            f'source = "https://github.com/gl-transitions/gl-transitions/blob/master/transitions/{name}.glsl"',
            f'evidence = "npm gl-transitions@3.7.0 gl-transitions.json ({raw_lic})"',
            f"checked = {toml_str(CHECKED_DATE)}",
        ]
        for p in concat_params:
            lines.extend(
                [
                    "",
                    "[[param]]",
                    f"key = {toml_str(p['key'])}",
                    f"label = {toml_str(p['label'])}",
                    f"type = {toml_str(p['type'])}",
                    f"min = {fmt_num(p['min'])}",
                    f"max = {fmt_num(p['max'])}",
                    f"default = {fmt_num(p['default'])}",
                ]
            )
            if p["step"]:
                lines.append(f"step = {fmt_num(p['step'])}")

        lines.extend(
            [
                "",
                "[transition]",
                'entry = "effect.wgsl"',
                "",
                "[card]",
                f"progress = {fmt_num(float(preview))}",
                "",
            ]
        )

        pkg_dir = packages_dir / pkg_id
        pkg_dir.mkdir(parents=True, exist_ok=True)
        (pkg_dir / "effect.toml").write_text("\n".join(lines))
        (pkg_dir / "effect.wgsl").write_text(adapted_wgsl)
        imported += 1

    print(f"Imported {imported} gl.* transitions ({excluded} excluded by provenance/texture/dissolve policy)")
    return imported, excluded


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--sources",
        type=pathlib.Path,
        default=pathlib.Path("src/target/m3-sources"),
        help="Path to downloaded M3 source archives",
    )
    parser.add_argument(
        "--packages",
        type=pathlib.Path,
        default=pathlib.Path("src/crates/concat-effects/packages"),
        help="Output packages directory",
    )
    args = parser.parse_args()
    import_kdenlive_luma_wipe(args.sources, args.packages)
    import_cc0_luts(args.sources, args.packages)
    import_gl_transitions(args.sources, args.packages)


if __name__ == "__main__":
    main()
