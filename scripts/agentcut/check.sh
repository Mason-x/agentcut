#!/usr/bin/env bash
# The checks upstream's CI runs on the engine, run on this machine with the
# pinned toolchain (src/rust-toolchain.toml): format, clippy with warnings
# as errors, the workspace's tests on a real GPU, the corpus, and the
# documentation's examples. The window crate (`concat`, Slint) is left out:
# agentcut drives the engine headless.
#
#     scripts/agentcut/check.sh [log-folder]
#
# Needs cargo-nextest (`cargo install --locked cargo-nextest`). Each step
# writes <log-folder>/<step>.log; summary.txt has one line a step. Exits
# non-zero when any step fails, after running them all.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
logs="${1:-$root/src/target/agentcut-check}"
mkdir -p "$logs"
logs="$(cd "$logs" && pwd)"

# shellcheck source=env.sh
source "$root/scripts/agentcut/env.sh"
export CARGO_PROFILE_DEV_DEBUG=0

status=0
: >"$logs/summary.txt"

step() {
  local name="$1"
  shift
  local started=$SECONDS
  if (cd "$root/src" && "$@") >"$logs/$name.log" 2>&1; then
    printf '%-9s ok   %5ss\n' "$name" $((SECONDS - started)) | tee -a "$logs/summary.txt"
  else
    printf '%-9s FAIL %5ss  %s\n' "$name" $((SECONDS - started)) "$logs/$name.log" | tee -a "$logs/summary.txt"
    status=1
  fi
}

step fmt      cargo fmt --check
step models   python3 "$root/scripts/models.py" --check
step clippy   cargo clippy --workspace --exclude concat --all-targets -- -D warnings
step tests    env CONCAT_REQUIRE_GPU=1 cargo nextest run --workspace --exclude concat --profile ci -E 'not package(concat-corpus) and not test(=gpu::tests::every_shader_package_draws_a_4k_frame_within_its_budget)'
step gpu      env CONCAT_REQUIRE_GPU=1 cargo nextest run --workspace --exclude concat --profile ci -E 'test(=gpu::tests::every_shader_package_draws_a_4k_frame_within_its_budget)'
step corpus   cargo nextest run --workspace --exclude concat --profile ci -E 'package(concat-corpus)'
step doctests cargo test --workspace --exclude concat --doc

exit "$status"
