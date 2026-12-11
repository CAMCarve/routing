#!/usr/bin/env bash
# Run SolidCraft's full `cargo xtask ci` in solidcraft/, at full speed, with a private home folder
# (see private-home.sh). It runs every test of the app workspace, 25–40 minutes: only when
# AGENTS.md section 5 asks for it. For everyday checks use scripts/check.sh.
#
# Usage: scripts/ci.sh [extra arguments for `cargo xtask ci`]
# The log goes to solidcraft/target/ci-<branch>.log; its last line is `CI EXIT: <code>`.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
cd "$here/../solidcraft"
# shellcheck source=private-home.sh
. "$here/private-home.sh"
take_lock ci

log="target/ci-${branch:-detached}.log"
echo "CI on $(git rev-parse --short HEAD) ($branch), log: solidcraft/$log"
start=$(date +%s)
HOME="$ci_home" cargo xtask ci "$@" >"$log" 2>&1
code=$?
echo "CI EXIT: $code (in $(( ($(date +%s) - start) / 60 )) min)" | tee -a "$log"
exit "$code"
