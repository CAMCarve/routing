#!/usr/bin/env bash
# Notes one of GitHub's machines' free memory, used swap and free disk (MB) every 10 seconds, for
# the run's summary page (github-summary.py). Started in the background by build.yml.
dir="${RUNNER_TEMP:?only for GitHub\'s machines}/build-log"
mkdir -p "$dir"
while :; do
  awk '/^MemAvailable/{m=$2} /^SwapTotal/{t=$2} /^SwapFree/{f=$2} END{printf "%d\t%d\t", m/1024, (t-f)/1024}' /proc/meminfo
  df -m --output=avail / | tail -1 | tr -d ' '
  sleep 10
done >>"$dir/machine.tsv"
