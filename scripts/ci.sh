#!/usr/bin/env bash
# Run SolidCraft's `cargo xtask ci` in solidcraft/, at full speed, with a private home folder.
#
# SolidCraft finds its per-user data (installed plugins, grants, recovery files, settings) under
# $HOME (`~/Library/Application Support/SolidCraft` on macOS), and some of its tests read it. On
# this machine that folder holds the owner's real SolidCraft and its plugins, which makes the
# icon, toolbar and assistant-listing tests fail and lets tests touch the owner's data. This runs
# CI with HOME pointed at an empty folder, so the tests see a fresh SolidCraft, as upstream's CI
# does. Cargo and rustup keep using the real toolchain and download cache.
#
# Usage: scripts/ci.sh [extra arguments for `cargo xtask ci`]
# The log goes to solidcraft/target/ci-<branch>.log; its last line is `CI EXIT: <code>`.
set -uo pipefail
cd "$(dirname "$0")/../solidcraft"

real_home=$HOME
export CARGO_HOME="${CARGO_HOME:-$real_home/.cargo}"
export RUSTUP_HOME="${RUSTUP_HOME:-$real_home/.rustup}"
export PATH="$CARGO_HOME/bin:$PATH"
# Full speed (AGENTS.md section 5): no job limit, no nice.
unset CARGO_BUILD_JOBS

# macOS leaves a trailing slash on TMPDIR; mktemp would then return a path with a double slash
# (`.../T//routing-ci-home.XXX`), and SolidCraft builds its cache paths two ways — one normalises,
# one concatenates — so tests comparing the two failed on that stray slash.
tmpbase="${TMPDIR:-/tmp}"
ci_home=$(mktemp -d "${tmpbase%/}/routing-ci-home.XXXXXX")
trap 'rm -rf "$ci_home"' EXIT
# git reads the identity from each repository's own config; this keeps git from complaining.
printf '[user]\n\tname = CAMCarve\n\temail = camcarve@users.noreply.github.com\n' >"$ci_home/.gitconfig"
unset XDG_DATA_HOME XDG_CONFIG_HOME XDG_CACHE_HOME

branch=$(git branch --show-current | tr '/' '-')
log="target/ci-${branch:-detached}.log"
mkdir -p target
echo "CI on $(git rev-parse --short HEAD) ($branch), log: solidcraft/$log"
start=$(date +%s)
HOME="$ci_home" cargo xtask ci "$@" >"$log" 2>&1
code=$?
echo "CI EXIT: $code (in $(( ($(date +%s) - start) / 60 )) min)" | tee -a "$log"
exit "$code"
