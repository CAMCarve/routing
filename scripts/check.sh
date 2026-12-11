#!/usr/bin/env bash
# The everyday check of a work package: SolidCraft's own `cargo xtask fast`, against `routing`,
# with a private home folder and at full speed (see private-home.sh). It checks what the branch
# changes since `routing`: format, the quick repository checks (layers, licences when a manifest
# changed, ...), clippy, the tests of the packages the change touches, and, for a solidcore/
# change, clippy over solidcore, the tests of every solidcore crate but the two slow ones, and
# solidcore's wasm check. Minutes, not the full CI's 25–40.
#
# Usage: scripts/check.sh [extra arguments for `cargo xtask fast`, e.g. --units ID,...]
# The log goes to solidcraft/target/check-<branch>.log; its last line is `CHECK EXIT: <code>`.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
cd "$here/../solidcraft"
# shellcheck source=private-home.sh
. "$here/private-home.sh"

git fetch -q origin routing || { echo "check: could not fetch origin/routing" >&2; exit 1; }
log="target/check-${branch:-detached}.log"
echo "Check on $(git rev-parse --short HEAD) ($branch) against origin/routing, log: solidcraft/$log"
start=$(date +%s)
HOME="$ci_home" cargo xtask fast --base origin/routing "$@" >"$log" 2>&1
code=$?
echo "CHECK EXIT: $code (in $(( ($(date +%s) - start) / 60 )) min)" | tee -a "$log"
exit "$code"
