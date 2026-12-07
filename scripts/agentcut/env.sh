# Build environment for agentcut on Linux. Source it, don't run it:
#
#     source scripts/agentcut/env.sh
#
# FFmpeg: the build upstream's CI tests against, once
# scripts/agentcut/ffmpeg.sh has fetched it. FFMPEG_DIR tells the bindings
# where it is, and LD_LIBRARY_PATH tells the binaries. Without it, the
# bindings find the system's FFmpeg through pkg-config.
#
# ONNX Runtime: ort, its Rust binding, downloads a prebuilt runtime unless
# ORT_LIB_LOCATION points at one, and with its copy-dylibs feature it copies
# every library in that folder into target/. Pointed at /usr/lib, that is
# hundreds of libraries. So when the system has ONNX Runtime, it gets a
# folder of its own that holds only ONNX Runtime's libraries, and the
# binaries link it dynamically, the way upstream's CI and Nix builds do.
# Without a system copy, nothing is set and ort downloads its own.

agentcut_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

if [ -z "${FFMPEG_DIR:-}" ] && [ -d "$agentcut_root/src/target/ci-ffmpeg/dev/lib" ]; then
  export FFMPEG_DIR="$agentcut_root/src/target/ci-ffmpeg/dev"
fi
if [ -n "${FFMPEG_DIR:-}" ]; then
  case ":${LD_LIBRARY_PATH:-}:" in
    *":$FFMPEG_DIR/lib:"*) ;;
    *) export LD_LIBRARY_PATH="$FFMPEG_DIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ;;
  esac
fi

if [ -z "${ORT_LIB_LOCATION:-}" ]; then
  for agentcut_libdir in /usr/lib /usr/lib64 /usr/local/lib; do
    if [ -e "$agentcut_libdir/libonnxruntime.so" ]; then
      agentcut_ort="$agentcut_root/src/target/system-onnxruntime"
      mkdir -p "$agentcut_ort"
      ln -sf "$agentcut_libdir"/libonnxruntime*.so* "$agentcut_ort"/
      export ORT_LIB_LOCATION="$agentcut_ort"
      export ORT_PREFER_DYNAMIC_LINK=1
      # fail the build rather than fall back to a download quietly
      export ORT_SKIP_DOWNLOAD=1
      break
    fi
  done
  unset agentcut_libdir agentcut_ort
fi
