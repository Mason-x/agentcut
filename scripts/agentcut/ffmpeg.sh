#!/usr/bin/env bash
# Fetches the FFmpeg build that upstream's CI tests against (the row in
# scripts/ci/deps.lock, checked against its SHA-256) and unpacks it into
# src/target/ci-ffmpeg/dev, where env.sh finds it.
#
#     scripts/agentcut/ffmpeg.sh
#
# Why not the system's FFmpeg: when no hardware encoder opens, or hardware
# is off (as in most tests), the engine encodes H.264 with libopenh264. It
# never uses libx264, and some distributions build FFmpeg without
# libopenh264. The CI build has it.
#
# Running it again does nothing until deps.lock names another build, so the
# headers keep their timestamps and nothing is rebuilt for no reason.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) name=ffmpeg-linux64 ;;
  Linux-aarch64) name=ffmpeg-linuxarm64 ;;
  *)
    echo "ffmpeg.sh: no CI FFmpeg build for $(uname -s) $(uname -m)" >&2
    exit 1
    ;;
esac

dir="$root/src/target/ci-ffmpeg"
url="$("$root/scripts/ci/fetch.sh" --url "$name")"

if [ -f "$dir/dev/.agentcut-source" ] && [ "$(cat "$dir/dev/.agentcut-source")" = "$url" ]; then
  echo "ffmpeg.sh: $dir/dev already holds $name"
  exit 0
fi

"$root/scripts/ci/fetch.sh" "$name" "$dir/$name.tar.xz"
rm -rf "$dir/dev.new"
mkdir -p "$dir/dev.new"
tar -xf "$dir/$name.tar.xz" -C "$dir/dev.new" --strip-components=1
printf '%s\n' "$url" >"$dir/dev.new/.agentcut-source"
rm -rf "$dir/dev"
mv "$dir/dev.new" "$dir/dev"
echo "ffmpeg.sh: $name unpacked into $dir/dev"
