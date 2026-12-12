#!/usr/bin/env bash
# The everyday check of a work package, against `routing`, with a private home folder and at full
# speed (see private-home.sh). Minutes, not the full CI's 60–90.
#
# It checks what the change can break, in both workspaces, and nothing else (affected.py works it
# out: the packages whose files changed, the packages a root manifest or lockfile change names, and
# every package depending on them, across into the app for the solidcore crates it uses):
# - format of the changed files' packages;
# - clippy -D warnings on the affected packages (the whole workspace when its lints or shared
#   package fields changed);
# - the affected packages' tests (nextest, the `ci` profile, so the full CI's builds are reused);
# - the wasm check of the touched library packages;
# - the quick repository checks: `cargo xtask layers`, `app-geometry`, `maths-copies`, `lists`,
#   and `licences --check` when a manifest or lockfile changed.
# It never runs SolidCraft's `cargo xtask fast`: that is upstream's gate for any change anywhere
# (every solidcore test for any solidcore change, every shared crate for a manifest change), close
# to an hour here. The full CI at each phase end runs everything (AGENTS.md section 5).
#
# Usage: scripts/check.sh [-p <package> ...]   (extra app packages to clippy and test)
# CHECK_BASE=<branch on origin> checks against another base (default `routing`). CHECK_CLIPPY_ALL=1
# runs clippy over both whole workspaces. After an upstream sync, `CHECK_BASE=main
# CHECK_CLIPPY_ALL=1 scripts/check.sh` on `routing` checks everything routing adds on top of
# SolidCraft's main against the newly merged upstream code, and upstream's code for the macOS-only
# lint failures its Linux CI never sees (AGENTS.md section 5).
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

extra=()
while [ $# -gt 0 ]; do
    case "$1" in
        -p | --package) [ $# -ge 2 ] || { echo "check: $1 needs a package" >&2; exit 2; }; extra+=("$2"); shift 2 ;;
        *) echo "check: unknown argument $1 (usage: check.sh [-p <package> ...])" >&2; exit 2 ;;
    esac
done

base_branch=${CHECK_BASE:-routing}
base="origin/$base_branch"
git fetch -q origin "$base_branch" || { echo "check: could not fetch $base" >&2; exit 1; }
mb=$(git merge-base "$base" HEAD) || { echo "check: no merge base with $base" >&2; exit 1; }
log="target/check-${branch:-detached}.log"
: >"$log"
echo "Check on $(git rev-parse --short HEAD) ($branch) against $base, log: $PWD/$log"
start=$(date +%s)

changed=$( {
    git diff --name-only --no-renames "$mb" HEAD
    git diff --name-only --no-renames HEAD
    git ls-files --others --exclude-standard
} | sort -u)
info=$(printf '%s\n' "$changed" | python3 -I "$here/affected.py" "$mb") || { echo "check: affected.py failed" | tee -a "$log"; exit 1; }
field() { python3 -c 'import json,sys; v=json.loads(sys.argv[1])[sys.argv[2]][sys.argv[3]]; print(" ".join(v) if isinstance(v, list) else ("yes" if v else "no"))' "$info" "$1" "$2"; }
read -r -a sc_aff <<<"$(field solidcore affected)"
read -r -a sc_touch <<<"$(field solidcore touched)"
sc_global=$(field solidcore global)
read -r -a app_aff <<<"$(field app affected)"
read -r -a app_touch <<<"$(field app touched)"
app_global=$(field app global)
[ "${CHECK_CLIPPY_ALL:-0}" = 1 ] && { sc_global=yes; app_global=yes; }
manifest=no
[ "$(field solidcore manifest)" = yes ] || [ "$(field app manifest)" = yes ] && manifest=yes
unowned="$(field solidcore unowned) $(field app unowned)"
app_aff+=(${extra[@]+"${extra[@]}"})

{
    echo "check: $(printf '%s\n' "$changed" | grep -c .) changed file(s)"
    echo "check: solidcore: touched ${sc_touch[*]:-none}; affected ${sc_aff[*]:-none}; whole workspace: $sc_global"
    echo "check: app: touched ${app_touch[*]:-none}; affected ${app_aff[*]:-none}; whole workspace: $app_global"
    [ -n "${unowned// /}" ] && echo "check: files no package owns (the phase-end full CI covers them):$unowned"
} | tee -a "$log"

failed=()
# Run one step, log it, remember a failure and go on (every step runs).
step() {
    local name=$1; shift
    echo "== $name: $*" >>"$log"
    local t0; t0=$(date +%s)
    if HOME="$ci_home" "$@" >>"$log" 2>&1; then
        echo "check: $name ok ($(( $(date +%s) - t0 ))s)"
    else
        echo "check: $name FAILED ($(( $(date +%s) - t0 ))s)"
        failed+=("$name")
    fi
}
# macOS's bash 3.2: no mapfile, and an empty array is unbound under `set -u` (hence ${a[@]+...}).
setp() { P=(); for c in "$@"; do P+=(-p "$c"); done; }

# solidcore/
if [ ${#sc_aff[@]} -gt 0 ] || [ "$sc_global" = yes ]; then
    step "solidcore fmt" bash -c 'cd solidcore && cargo fmt --all --check'
    if [ "$sc_global" = yes ]; then
        step "solidcore clippy (workspace)" bash -c 'cd solidcore && cargo clippy --workspace --all-targets -- -D warnings'
    else
        setp ${sc_aff[@]+"${sc_aff[@]}"}
        step "solidcore clippy" bash -c 'cd solidcore && cargo clippy "$@" --all-targets -- -D warnings' _ "${P[@]}"
    fi
    if [ ${#sc_aff[@]} -gt 0 ]; then
        setp "${sc_aff[@]}"
        step "solidcore tests" bash -c 'cd solidcore && cargo nextest run --no-tests=pass "$@"' _ "${P[@]}"
    fi
    for t in ${sc_touch[@]+"${sc_touch[@]}"}; do
        [ "$t" = xtask ] || [ "$t" = goldens ] && continue
        step "wasm $t" bash -c 'cd solidcore && cargo check -p "$1" --target wasm32-unknown-unknown' _ "$t"
    done
fi

# The app workspace.
if [ ${#app_aff[@]} -gt 0 ] || [ "$app_global" = yes ]; then
    if [ ${#app_touch[@]} -gt 0 ]; then
        setp "${app_touch[@]}"
        step "app fmt" cargo fmt "${P[@]}" --check
    fi
    if [ "$app_global" = yes ]; then
        step "app clippy (workspace)" cargo clippy --workspace --all-targets -- -D warnings
    else
        setp ${app_aff[@]+"${app_aff[@]}"}
        step "app clippy" cargo clippy "${P[@]}" --all-targets -- -D warnings
    fi
    if [ ${#app_aff[@]} -gt 0 ]; then
        setp "${app_aff[@]}"
        step "app tests" cargo nextest run --cargo-profile ci --no-tests=pass "${P[@]}"
    fi
    for t in ${app_touch[@]+"${app_touch[@]}"}; do
        # The wasm build is of the library crates: the apps and xtask are native.
        case "$t" in solidcraft | solidcraft-cli | xtask) continue ;; esac
        step "wasm $t" cargo check -p "$t" --target wasm32-unknown-unknown
    done
fi

# The quick repository checks, always.
step "layers" cargo xtask layers
step "app-geometry" cargo xtask app-geometry
step "maths-copies" cargo xtask maths-copies
step "lists" cargo xtask lists
[ "$manifest" = yes ] && step "licences" cargo xtask licences --check

code=0
[ ${#failed[@]} -gt 0 ] && code=1
[ $code -ne 0 ] && echo "check: failed: ${failed[*]}" | tee -a "$log"
echo "CHECK EXIT: $code (in $(( ($(date +%s) - start) / 60 )) min)" | tee -a "$log"
exit "$code"
