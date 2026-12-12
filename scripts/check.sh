#!/usr/bin/env bash
# The everyday check of a work package, against `routing`, with a private home folder and at full
# speed (see private-home.sh). Minutes, not the full CI's 60–90.
#
# - A change only under solidcore/ (all of Phase 1): the checks that change can fail, in the
#   solidcore workspace — format; clippy -D warnings on the affected crates (the touched crates and
#   every crate depending on them), or on the whole workspace when its manifest or lockfile
#   changed; the affected crates' tests; the wasm check of the touched crates; then, from the
#   root, `cargo xtask layers`, and `cargo xtask licences --check` when a manifest or lockfile
#   changed. The app workspace does not build solidcore-toolpath, so no app test can reach it.
# - Anything else: SolidCraft's own `cargo xtask fast --base origin/routing` (or CHECK_BASE's; format, the quick
#   repository checks, clippy, the touched packages' tests, and solidcore's suite when solidcore
#   changed too).
#
# Usage: scripts/check.sh [extra arguments for `cargo xtask fast`; ignored on the solidcore path]
# CHECK_BASE=<branch on origin> checks against another base (default `routing`). After an upstream
# sync, `CHECK_BASE=main scripts/check.sh` on `routing` checks everything routing adds on top of
# SolidCraft's main against the newly merged upstream code (AGENTS.md section 5).
# Run it from a SolidCraft checkout (solidcraft/ or a worktree) to check that checkout; from
# anywhere else it checks solidcraft/. The log goes to <checkout>/target/check-<branch>.log;
# its last line is `CHECK EXIT: <code>`.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
# Check the SolidCraft checkout this runs from (a worktree too), else solidcraft/.
top=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [[ -n "$top" && -d "$top/xtask" && -d "$top/solidcore" ]]; then cd "$top"; else cd "$here/../solidcraft"; fi
# shellcheck source=private-home.sh
. "$here/private-home.sh"
take_lock check

base_branch=${CHECK_BASE:-routing}
base="origin/$base_branch"
git fetch -q origin "$base_branch" || { echo "check: could not fetch $base" >&2; exit 1; }
log="target/check-${branch:-detached}.log"
: >"$log"
echo "Check on $(git rev-parse --short HEAD) ($branch) against $base, log: $PWD/$log"
start=$(date +%s)

changed=$( {
    git diff --name-only --no-renames "$base"...HEAD
    git diff --name-only --no-renames HEAD
    git ls-files --others --exclude-standard
} | sort -u)
info=$(printf '%s\n' "$changed" | python3 -I "$here/solidcore-affected.py") || { echo "check: solidcore-affected.py failed" | tee -a "$log"; exit 1; }
scope=$(sed -n 's/^scope: //p' <<<"$info")

failed=()
# Run one step, log it, remember a failure and go on (every step runs, as in xtask fast).
step() {
    local name=$1; shift
    echo "== $name: $*" >>"$log"
    if HOME="$ci_home" "$@" >>"$log" 2>&1; then
        echo "check: $name ok"
    else
        echo "check: $name FAILED"
        failed+=("$name")
    fi
}

if [ "$scope" = solidcore ] && [ -n "$changed" ]; then
    workspace=$(sed -n 's/^workspace: //p' <<<"$info")
    read -r -a crates <<<"$(sed -n 's/^crates: //p' <<<"$info")"
    pkgs=(); for c in "${crates[@]}"; do pkgs+=(-p "$c"); done
    touched=$(printf '%s\n' "$changed" | sed -n 's#^solidcore/crates/\([^/]*\)/.*#\1#p' | sort -u)
    echo "check: solidcore only; affected crates: ${crates[*]:-none}; workspace files changed: $workspace" | tee -a "$log"
    step "solidcore fmt" bash -c 'cd solidcore && cargo fmt --all --check'
    if [ "$workspace" = yes ]; then
        step "solidcore clippy (workspace)" bash -c 'cd solidcore && cargo clippy --workspace --all-targets -- -D warnings'
    elif [ ${#pkgs[@]} -gt 0 ]; then
        step "solidcore clippy" bash -c 'cd solidcore && cargo clippy "$@" --all-targets -- -D warnings' _ "${pkgs[@]}"
    fi
    if [ ${#pkgs[@]} -gt 0 ]; then
        step "solidcore tests" bash -c 'cd solidcore && cargo nextest run --no-tests=pass "$@"' _ "${pkgs[@]}"
    fi
    for t in $touched; do
        step "wasm $t" bash -c 'cd solidcore && cargo check -p "$1" --target wasm32-unknown-unknown' _ "$t"
    done
    step "layers" cargo xtask layers
    if printf '%s\n' "$changed" | grep -qE '(^|/)Cargo\.(toml|lock)$'; then
        step "licences" cargo xtask licences --check
    fi
else
    echo "check: outside solidcore/: cargo xtask fast" | tee -a "$log"
    step "xtask fast" cargo xtask fast --base "$base" "$@"
fi

code=0
[ ${#failed[@]} -gt 0 ] && code=1
[ $code -ne 0 ] && echo "check: failed: ${failed[*]}" | tee -a "$log"
echo "CHECK EXIT: $code (in $(( ($(date +%s) - start) / 60 )) min)" | tee -a "$log"
exit "$code"
