#!/usr/bin/env python3
"""Reproducible importer for agentcut M5 built-in overlay assets.

Downloads and verifies commercially-licensed starter assets from their first-hand
upstream sources and writes `src/crates/agentcut-overlay/assets/`:

1. Google Noto Emoji Animation (16 Lottie JSONs, CC-BY-4.0)
   https://googlefonts.github.io/noto-emoji-animation/
2. Microsoft Fluent UI Animated Emoji (4 APNGs, MIT)
   https://github.com/microsoft/fluentui-emoji-animated
3. Iconify SVG icon sets (48 icons across lucide ISC, tabler MIT, mdi Apache-2.0)
   https://github.com/iconify/icon-sets

Every asset carries full licence provenance (spdx, author, source, evidence, checked)
enforced at test time by `agentcut-overlay`.
"""

import json
import pathlib
import struct
import sys
import urllib.parse
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
ASSETS = ROOT / "src" / "crates" / "agentcut-overlay" / "assets"
CHECKED_DATE = "2026-12-07"

NOTO_EMOJIS = [
    ("fire", "1f525", "Fire", ["emoji", "flame", "hot", "trending", "energy"]),
    ("sparkles", "2728", "Sparkles", ["emoji", "magic", "highlight", "shine", "new"]),
    ("party-popper", "1f389", "Party Popper", ["emoji", "celebration", "confetti", "win"]),
    ("rocket", "1f680", "Rocket", ["emoji", "launch", "growth", "speed", "tech"]),
    ("clapping-hands", "1f44f", "Clapping Hands", ["emoji", "applause", "praise", "congrats"]),
    ("thumbs-up", "1f44d", "Thumbs Up", ["emoji", "approve", "like", "yes", "positive"]),
    ("light-bulb", "1f4a1", "Light Bulb", ["emoji", "idea", "tip", "insight", "eureka"]),
    ("warning", "26a0_fe0f", "Warning", ["emoji", "alert", "caution", "important"]),
    ("check-mark", "2705", "Check Mark", ["emoji", "done", "verified", "success", "ok"]),
    ("thinking-face", "1f914", "Thinking Face", ["emoji", "question", "wonder", "hmm"]),
    ("star-struck", "1f929", "Star Struck", ["emoji", "wow", "amazed", "excited"]),
    ("hundred-points", "1f4af", "Hundred Points", ["emoji", "100", "perfect", "score"]),
    ("alarm-clock", "23f0", "Alarm Clock", ["emoji", "time", "urgent", "deadline", "timer"]),
    ("direct-hit", "1f3af", "Direct Hit", ["emoji", "target", "goal", "bullseye", "focus"]),
    ("high-voltage", "26a1", "High Voltage", ["emoji", "bolt", "fast", "power", "electric"]),
    ("glowing-star", "1f31f", "Glowing Star", ["emoji", "star", "featured", "top", "rating"]),
]

FLUENT_EMOJIS = [
    ("high-voltage", "High voltage", "high_voltage_animated.png", "High Voltage", ["emoji", "bolt", "fast", "power", "fluent"]),
    ("fire", "Fire", "fire_animated.png", "Fire", ["emoji", "flame", "hot", "trending", "fluent"]),
    ("alarm-clock", "Alarm clock", "alarm_clock_animated.png", "Alarm Clock", ["emoji", "time", "urgent", "timer", "fluent"]),
    ("star", "Star", "star_animated.png", "Star", ["emoji", "rating", "highlight", "shine", "fluent"]),
]

ICONIFY_SETS = [
    (
        "lucide",
        "ISC",
        "Lucide Contributors",
        "https://github.com/lucide-icons/lucide",
        "ISC LICENSE in lucide-icons/lucide (via iconify/icon-sets)",
        [
            ("sparkles", ["magic", "highlight", "ai"]),
            ("flame", ["fire", "hot", "trending"]),
            ("zap", ["bolt", "fast", "power"]),
            ("circle-check", ["done", "verified", "success"]),
            ("triangle-alert", ["warning", "caution", "alert"]),
            ("info", ["note", "help", "details"]),
            ("play", ["video", "start", "media"]),
            ("pause", ["stop", "media"]),
            ("volume-2", ["audio", "sound", "speaker"]),
            ("mic", ["voice", "speech", "podcast"]),
            ("camera", ["photo", "video", "lens"]),
            ("clock", ["time", "duration", "timer"]),
            ("arrow-right", ["next", "direction", "pointer"]),
            ("arrow-up-right", ["growth", "trend", "link"]),
            ("trending-up", ["chart", "growth", "finance"]),
            ("bar-chart-3", ["stats", "data", "analytics"]),
            ("globe", ["world", "web", "global"]),
            ("lock", ["security", "private", "safe"]),
            ("shield-check", ["trust", "verified", "security"]),
            ("star", ["rating", "favorite", "featured"]),
            ("heart", ["like", "love", "favorite"]),
            ("rocket", ["launch", "speed", "startup"]),
            ("lightbulb", ["idea", "tip", "insight"]),
            ("target", ["goal", "focus", "bullseye"]),
        ],
    ),
    (
        "tabler",
        "MIT",
        "Paweł Kuna (Tabler Icons)",
        "https://github.com/tabler/tabler-icons",
        "MIT LICENSE in tabler/tabler-icons (via iconify/icon-sets)",
        [
            ("arrow-big-right-filled", ["pointer", "direction", "callout"]),
            ("arrow-big-down-filled", ["pointer", "direction", "callout"]),
            ("rosette-discount-check", ["verified", "badge", "trust"]),
            ("bolt", ["fast", "power", "energy"]),
            ("bulb", ["idea", "tip", "insight"]),
            ("chart-line", ["growth", "analytics", "trend"]),
            ("circle-check", ["done", "ok", "success"]),
            ("clock-hour-4", ["time", "schedule"]),
            ("crown", ["top", "winner", "premium"]),
            ("eye", ["view", "watch", "focus"]),
            ("flame", ["fire", "hot", "trending"]),
            ("map-pin", ["location", "place", "geo"]),
            ("speakerphone", ["announce", "news", "promo"]),
            ("sparkles", ["magic", "shine", "highlight"]),
            ("thumb-up", ["like", "approve", "good"]),
            ("trophy", ["award", "win", "first"]),
        ],
    ),
    (
        "mdi",
        "Apache-2.0",
        "Pictogrammers (Material Design Icons)",
        "https://github.com/Templarian/MaterialDesign",
        "Apache-2.0 LICENSE in Templarian/MaterialDesign (via iconify/icon-sets)",
        [
            ("check-decagram", ["verified", "badge", "approved"]),
            ("fire", ["flame", "hot", "trending"]),
            ("flash", ["bolt", "fast", "electric"]),
            ("rocket-launch", ["launch", "growth", "startup"]),
            ("lightbulb-on", ["idea", "tip", "bright"]),
            ("alert-circle", ["warning", "error", "attention"]),
            ("star-four-points", ["sparkle", "magic", "shine"]),
            ("chart-areaspline", ["chart", "trend", "data"]),
        ],
    ),
]


def fetch(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "agentcut-import-m5/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return resp.read()


def parse_apng_meta(data: bytes) -> dict:
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("not a valid PNG")
    pos = 8
    width = height = 0
    num_frames = 0
    total_dur = 0.0
    while pos + 8 <= len(data):
        length, ctype = struct.unpack(">I4s", data[pos : pos + 8])
        chunk = data[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if ctype == b"IHDR":
            width, height = struct.unpack(">II", chunk[:8])
        elif ctype == b"acTL":
            num_frames, _num_plays = struct.unpack(">II", chunk[:8])
        elif ctype == b"fcTL":
            _seq, _w, _h, _x, _y, dnum, dden = struct.unpack(">IIIIIHH", chunk[:24])
            dden = 100 if dden == 0 else dden
            total_dur += dnum / dden
    if num_frames <= 1:
        raise ValueError(f"APNG has only {num_frames} frame(s)")
    fps = round(num_frames / total_dur, 3) if total_dur > 0 else 30.0
    return {
        "width": width,
        "height": height,
        "frames": num_frames,
        "duration": round(total_dur, 6),
        "fps": fps,
    }


def main() -> int:
    noto_dir = ASSETS / "noto"
    fluent_dir = ASSETS / "fluent"
    iconify_dir = ASSETS / "iconify"
    for d in (noto_dir, fluent_dir, iconify_dir):
        d.mkdir(parents=True, exist_ok=True)

    entries = []

    print("1/3 Fetching Google Noto Emoji Animation (Lottie, CC-BY-4.0)...")
    for slug, cp, name, tags in NOTO_EMOJIS:
        url = f"https://fonts.gstatic.com/s/e/notoemoji/latest/{cp}/lottie.json"
        rel = f"noto/{slug}.json"
        dest = ASSETS / rel
        if dest.is_file():
            compact = dest.read_bytes()
            parsed = json.loads(compact)
        else:
            raw = fetch(url)
            parsed = json.loads(raw)
            # Compact JSON deterministically to save repo space.
            compact = json.dumps(parsed, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
            dest.write_bytes(compact)
        w = int(parsed.get("w", 512))
        h = int(parsed.get("h", 512))
        fr = float(parsed.get("fr", 60.0))
        ip = float(parsed.get("ip", 0.0))
        op = float(parsed.get("op", 60.0))
        frames = max(1, int(round(op - ip)))
        dur = round((op - ip) / fr, 6) if fr > 0 else 1.0
        entries.append(
            {
                "id": f"noto.{slug}",
                "name": f"Noto {name}",
                "kind": "lottie",
                "collection": "noto",
                "tags": tags,
                "asset": rel,
                "width": w,
                "height": h,
                "fps": fr,
                "frames": frames,
                "duration": dur,
                "licence": {
                    "spdx": "CC-BY-4.0",
                    "author": "Google",
                    "source": url,
                    "evidence": "CC BY 4.0 — Google Noto Emoji Animation (https://googlefonts.github.io/noto-emoji-animation/)",
                    "checked": CHECKED_DATE,
                },
            }
        )
        print(f"  ok noto.{slug:18s} {len(compact)//1024:3d} KB  {w}x{h} @ {fr:g}fps ({dur:.2f}s)")

    print("2/3 Fetching Microsoft Fluent UI Animated Emoji (APNG, MIT)...")
    for slug, folder, fname, name, tags in FLUENT_EMOJIS:
        url = (
            "https://media.githubusercontent.com/media/microsoft/fluentui-emoji-animated/main/assets/"
            + urllib.parse.quote(folder)
            + "/animated/"
            + fname
        )
        rel = f"fluent/{slug}.apng"
        dest = ASSETS / rel
        raw = dest.read_bytes() if dest.is_file() else fetch(url)
        meta = parse_apng_meta(raw)
        if not dest.is_file():
            dest.write_bytes(raw)
        entries.append(
            {
                "id": f"fluent.{slug}",
                "name": f"Fluent {name}",
                "kind": "apng",
                "collection": "fluent",
                "tags": tags,
                "asset": rel,
                "width": meta["width"],
                "height": meta["height"],
                "fps": meta["fps"],
                "frames": meta["frames"],
                "duration": meta["duration"],
                "licence": {
                    "spdx": "MIT",
                    "author": "Microsoft Corporation",
                    "source": f"https://github.com/microsoft/fluentui-emoji-animated/blob/main/assets/{urllib.parse.quote(folder)}/animated/{fname}",
                    "evidence": "MIT LICENSE in https://github.com/microsoft/fluentui-emoji-animated",
                    "checked": CHECKED_DATE,
                },
            }
        )
        print(
            f"  ok fluent.{slug:16s} {len(raw)//1024:4d} KB  {meta['width']}x{meta['height']} "
            f"{meta['frames']}f ({meta['duration']:.2f}s)"
        )

    print("3/3 Fetching Iconify SVG icon sets (lucide ISC, tabler MIT, mdi Apache-2.0)...")
    for prefix, spdx, author, source, evidence, icon_specs in ICONIFY_SETS:
        icon_names = [name for name, _ in icon_specs]
        url = f"https://api.iconify.design/{prefix}.json?icons={','.join(icon_names)}"
        data = json.loads(fetch(url))
        icons_map = data.get("icons", {})
        aliases_map = data.get("aliases", {})
        resolved = {}
        missing = []
        for n in icon_names:
            if n in icons_map:
                resolved[n] = icons_map[n]
            elif n in aliases_map and aliases_map[n].get("parent") in icons_map:
                resolved[n] = icons_map[aliases_map[n]["parent"]]
            else:
                missing.append(n)
        if missing:
            raise RuntimeError(f"Iconify `{prefix}` missing icons: {missing}")
        default_w = int(data.get("width", 24))
        default_h = int(data.get("height", 24))
        bundle = {
            "prefix": prefix,
            "width": default_w,
            "height": default_h,
            "icons": resolved,
        }
        rel = f"iconify/{prefix}.json"
        (ASSETS / rel).write_text(
            json.dumps(bundle, separators=(",", ":"), ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        for icon_name, tags in icon_specs:
            item = resolved[icon_name]
            iw = int(item.get("width", default_w))
            ih = int(item.get("height", default_h))
            title = icon_name.replace("-", " ").title()
            entries.append(
                {
                    "id": f"{prefix}.{icon_name}",
                    "name": f"{prefix.capitalize()} {title}",
                    "kind": "svg",
                    "collection": prefix,
                    "tags": ["icon", prefix] + tags,
                    "asset": f"{rel}#{icon_name}",
                    "width": iw,
                    "height": ih,
                    "fps": None,
                    "frames": 1,
                    "duration": None,
                    "licence": {
                        "spdx": spdx,
                        "author": author,
                        "source": source,
                        "evidence": evidence,
                        "checked": CHECKED_DATE,
                    },
                }
            )
        print(f"  ok iconify/{prefix:8s} {len(icon_names):2d} icons ({spdx})")

    manifest = {
        "version": 1,
        "entries": entries,
    }
    (ASSETS / "manifest.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"Wrote {len(entries)} built-in overlays to {ASSETS / 'manifest.json'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
