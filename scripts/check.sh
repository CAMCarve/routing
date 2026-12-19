#!/usr/bin/env bash
# The everyday check of a work package, against `routing`, with a private home folder and at full
# speed (see private-home.sh). Minutes, not the full CI's 60–90.
#
# It runs only what the change needs (affected.py works out the "touched" packages, whose files
# changed or which a root manifest or lockfile change names, and the "dependents", every package
# depending on them, across into the app for the solidcore crates it uses):
# - format of the touched packages;
# - clippy -D warnings on the touched packages, all targets (the whole workspace when its lints or
#   shared package fields changed);
# - a compile check of the dependents (`cargo check`, their libraries and binaries): a change must
#   not break the build of anything that uses it. Their code did not change, so they are not
#   linted, and their tests are not run: a crate such as `doc` has most of the app as dependents
#   (the UI's thousands of tests among them), and the phase-end full CI runs all of those;
# - the touched packages' tests (nextest, dev profile: incremental, so a re-run after an edit
#   rebuilds only what changed; the `ci` profile recompiled all of `doc` each time, 7 min vs 2).
#   test-filter.py picks them: all of a small package's tests, but in SolidCraft's big crates
#   (engine, UI, kernel, apps) only the tests in the files the change edits, none when those files
#   hold no tests (P3.1's one-line field additions to engine and ui-egui built their test binaries
#   for hours); and never the Baseline CI Failures (scripts/baseline-tests.txt);
# - the wasm check of the touched library packages;
# - the quick repository checks: `cargo xtask layers`, `app-geometry`, `maths-copies`, `lists`,
#   and `licences --check` when a manifest or lockfile changed;
# - when an app Cargo.toml changed, `io`'s model-cache-key test (every crate the model is computed
#   from must be in the cache's key; a new dependency edge can break it).
# It never runs SolidCraft's `cargo xtask fast`: that is upstream's gate for any change anywhere
# (every solidcore test for any solidcore change, every shared crate for a manifest change), close
# to an hour here. The full CI at each phase end runs everything (AGENTS.md section 5).
#
# Usage: scripts/check.sh [-p <package> ...]   (extra app packages to clippy and test, when a
# change is known to alter a dependent's behaviour)
# CHECK_BASE=<branch on origin> checks against another base (default `routing`). CHECK_CLIPPY_ALL=1
# runs clippy over both whole workspaces. After an upstream sync, `CHECK_BASE=main
# CHECK_CLIPPY_ALL=1 scripts/check.sh` on `routing` checks everything routing adds on top of
# SolidCraft's main against the newly merged upstream code, and upstream's code for the macOS-only
# lint failures its Linux CI never sees (AGENTS.md section 5).
# CHECK_PART=<core|clippy|tests|window|rest> runs only that part of the steps (part_of below), for
# GitHub's machines, which run the five side by side (build.yml). Only all five together are a check.
# `window` is the app tests of the window's packages, `tests` those of every other package.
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
app_touch+=(${extra[@]+"${extra[@]}"})
# The dependents: affected but not touched; compiled, not linted or tested.
not_in() { local x=$1; shift; for y in "$@"; do [ "$x" = "$y" ] && return 1; done; return 0; }
sc_dep=(); for c in ${sc_aff[@]+"${sc_aff[@]}"}; do not_in "$c" ${sc_touch[@]+"${sc_touch[@]}"} && sc_dep+=("$c"); done
app_dep=(); for c in ${app_aff[@]+"${app_aff[@]}"}; do not_in "$c" ${app_touch[@]+"${app_touch[@]}"} && app_dep+=("$c"); done
[ "${CHECK_CLIPPY_ALL:-0}" = 1 ] && { sc_global=yes; app_global=yes; }
manifest=no
[ "$(field solidcore manifest)" = yes ] || [ "$(field app manifest)" = yes ] && manifest=yes
unowned="$(field solidcore unowned) $(field app unowned)"

{
    echo "check: $(printf '%s\n' "$changed" | grep -c .) changed file(s)"
    echo "check: solidcore: touched ${sc_touch[*]:-none}; dependents (compile only) ${sc_dep[*]:-none}; whole workspace: $sc_global"
    echo "check: app: touched ${app_touch[*]:-none}; dependents (compile only) ${app_dep[*]:-none}; whole workspace: $app_global"
    [ -n "${unowned// /}" ] && echo "check: files no package owns (the phase-end full CI covers them):$unowned"
} | tee -a "$log"

failed=()
# The part a step belongs to (CHECK_PART). A step not named here is in `rest`, so none is lost.
part_of() {
    case "$1" in
        "app clippy"*) echo clippy ;;
        "app tests (window)") echo window ;;
        "app tests" | "model cache key") echo tests ;;
        "wasm solidcraft"*) echo rest ;;
        "solidcore "* | "wasm "*) echo core ;;
        *) echo rest ;;
    esac
}
case "${CHECK_PART:-}" in "" | core | clippy | tests | window | rest) ;; *) echo "check: unknown CHECK_PART $CHECK_PART" >&2; exit 2 ;; esac
# Run one step, log it, remember a failure and go on (every step runs).
step() {
    local name=$1; shift
    if [ -n "${CHECK_PART:-}" ] && [ "$(part_of "$name")" != "$CHECK_PART" ]; then
        echo "check: $name left to the part $(part_of "$name")" | tee -a "$log"
        return 0
    fi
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
if [ ${#sc_aff[@]} -gt 0 ] || [ ${#sc_touch[@]} -gt 0 ] || [ "$sc_global" = yes ]; then
    step "solidcore fmt" bash -c 'cd solidcore && cargo fmt --all --check'
    if [ "$sc_global" = yes ]; then
        step "solidcore clippy (workspace)" bash -c 'cd solidcore && cargo clippy --workspace --all-targets -- -D warnings'
    else
        if [ ${#sc_touch[@]} -gt 0 ]; then
            setp "${sc_touch[@]}"
            step "solidcore clippy" bash -c 'cd solidcore && cargo clippy "$@" --all-targets -- -D warnings' _ "${P[@]}"
        fi
    fi
    if [ ${#sc_dep[@]} -gt 0 ]; then
        setp "${sc_dep[@]}"
        step "solidcore dependents compile" bash -c 'cd solidcore && cargo check "$@"' _ "${P[@]}"
    fi
    if [ ${#sc_touch[@]} -gt 0 ]; then
        sel=$(printf '%s\n' "$changed" | python3 -I "$here/test-filter.py" solidcore "${sc_touch[@]}")
        read -r -a tp <<<"$(printf '%s\n' "$sel" | sed -n 1p)"
        if [ ${#tp[@]} -gt 0 ]; then
            setp "${tp[@]}"
            step "solidcore tests" bash -c 'cd solidcore && cargo nextest run --no-tests=pass "$@"' _ "${P[@]}" -E "$(printf '%s\n' "$sel" | sed -n 2p)"
        else
            echo "check: solidcore tests: none in the changed files of ${sc_touch[*]}" | tee -a "$log"
        fi
    fi
    for t in ${sc_touch[@]+"${sc_touch[@]}"}; do
        [ "$t" = xtask ] || [ "$t" = goldens ] && continue
        step "wasm $t" bash -c 'cd solidcore && cargo check -p "$1" --target wasm32-unknown-unknown' _ "$t"
    done
fi

# The app workspace.
if [ ${#app_aff[@]} -gt 0 ] || [ ${#app_touch[@]} -gt 0 ] || [ "$app_global" = yes ]; then
    if [ ${#app_touch[@]} -gt 0 ]; then
        setp "${app_touch[@]}"
        step "app fmt" cargo fmt "${P[@]}" --check
    fi
    if [ "$app_global" = yes ]; then
        step "app clippy (workspace)" cargo clippy --workspace --all-targets -- -D warnings
    else
        if [ ${#app_touch[@]} -gt 0 ]; then
            setp "${app_touch[@]}"
            step "app clippy" cargo clippy "${P[@]}" --all-targets -- -D warnings
        fi
    fi
    if [ ${#app_dep[@]} -gt 0 ]; then
        setp "${app_dep[@]}"
        step "app dependents compile" cargo check "${P[@]}"
    fi
    if [ ${#app_touch[@]} -gt 0 ]; then
        sel=$(printf '%s\n' "$changed" | python3 -I "$here/test-filter.py" . "${app_touch[@]}" -- ${extra[@]+"${extra[@]}"})
        read -r -a tp <<<"$(printf '%s\n' "$sel" | sed -n 1p)"
        if [ ${#tp[@]} -gt 0 ]; then
            filter=$(printf '%s\n' "$sel" | sed -n 2p)
            if [ -z "${CHECK_PART:-}" ]; then
                setp "${tp[@]}"
                step "app tests" cargo nextest run --no-tests=pass "${P[@]}" -E "$filter"
            else
                # In parts, the window's packages apart: the tests of all of them built on one of
                # GitHub's machines ran it out of memory (CAMCarve/routing#43).
                win=(); oth=()
                for c in "${tp[@]}"; do
                    case "$c" in solidcraft | solidcraft-ui-*) win+=("$c") ;; *) oth+=("$c") ;; esac
                done
                if [ ${#oth[@]} -gt 0 ]; then
                    setp "${oth[@]}"
                    step "app tests" cargo nextest run --no-tests=pass "${P[@]}" -E "$filter"
                fi
                if [ ${#win[@]} -gt 0 ]; then
                    setp "${win[@]}"
                    step "app tests (window)" cargo nextest run --no-tests=pass "${P[@]}" -E "$filter"
                fi
            fi
        else
            echo "check: app tests: none in the changed files of ${app_touch[*]}" | tee -a "$log"
        fi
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
# The model cache's key (crates/io/build.rs's EVALUATION_CRATES) must name every crate the model
# is computed from; `io` checks it in one test. A dependency edge added in any app manifest can
# break it, and `io` is usually a dependent here (compiled, not tested), so run that test whenever
# an app Cargo.toml changed. P3.1's `doc` -> `feature-routing` edge got through to the Phase 3
# full CI this way (2026-12-12).
if printf '%s\n' "$changed" | grep -Eq '^(Cargo\.toml|crates/[^/]+/Cargo\.toml|apps/[^/]+/Cargo\.toml)$'; then
    step "model cache key" cargo nextest run --no-tests=fail -p solidcraft-io -E 'test(=design::tests::the_cache_key_covers_every_crate_the_model_is_computed_from)'
fi

code=0
[ ${#failed[@]} -gt 0 ] && code=1
[ $code -ne 0 ] && echo "check: failed: ${failed[*]}" | tee -a "$log"
echo "CHECK EXIT: $code${CHECK_PART:+ for the part $CHECK_PART} (in $(( ($(date +%s) - start) / 60 )) min)" | tee -a "$log"
exit "$code"
