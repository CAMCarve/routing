#!/usr/bin/env bash
# Runs one step of .github/workflows/build.yml and keeps its output and its time for the run's
# summary page (github-summary.py).
# Usage: github-step.sh <name> <command> [argument ...]
set -uo pipefail
name=$1; shift
dir="${RUNNER_TEMP:?only for GitHub\'s machines}/build-log"
mkdir -p "$dir"
log="$dir/$(printf '%s' "$name" | tr -c 'A-Za-z0-9' '-').log"
start=$(date +%s)
"$@" 2>&1 | tee "$log"
code=${PIPESTATUS[0]}
printf '%s\t%s\t%s\t%s\n' "$name" "$code" "$(($(date +%s) - start))" "$log" >>"$dir/steps.tsv"
exit "$code"
