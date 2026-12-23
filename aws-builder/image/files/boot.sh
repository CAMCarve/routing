#!/usr/bin/env bash
# Runs one GitHub job on a build machine, then turns the machine off, which terminates it (the
# launch template says so). routing-builder.service starts it at boot, as root.
#
# The launch passes, as the machine's user data: {"jit": "<one runner's registration, good for one
# job>", "max_minutes": N, "idle_minutes": N}.
set -uo pipefail
imds=http://169.254.169.254/latest
say() { echo "routing-builder: $*"; }
# Whatever happens below, the machine goes. A second try is forced.
trap 'say "turning off"; systemctl poweroff || systemctl poweroff --force --force' EXIT

token=$(curl -fsS --retry 5 --retry-connrefused -m 5 -X PUT -H 'X-aws-ec2-metadata-token-ttl-seconds: 21600' "$imds/api/token") || { say "no metadata"; exit 1; }
meta() { curl -fsS -m 5 -H "X-aws-ec2-metadata-token: $token" "$imds/$1"; }
data=$(meta user-data) || { say "no user data"; exit 1; }
if ! { max=$(jq -er '.max_minutes|numbers' <<<"$data") && idle=$(jq -er '.idle_minutes|numbers' <<<"$data") &&
  jit=$(jq -er '.jit|strings' <<<"$data"); }; then
  say "user data not understood"; exit 1
fi
unset data

shutdown -P "+$max" "routing-builder: $max minutes are up"
# A build has no business with the metadata service: only root may ask it.
iptables -I OUTPUT -d 169.254.169.254 -m owner ! --uid-owner 0 -j REJECT || { say "no firewall"; exit 1; }
# Swap, as scripts/github-machine.sh gives GitHub's machines.
if fallocate -l 12G /swapfile && chmod 600 /swapfile && mkswap -q /swapfile; then swapon /swapfile; fi

cd /home/runner/actions-runner || exit 1
export ACTIONS_RUNNER_INPUT_JITCONFIG=$jit
export ACTIONS_RUNNER_HOOK_JOB_STARTED=/opt/routing/job-started.sh
# CARGO_HOME's programs on the path, as on GitHub's own machines.
setsid runuser -u runner -- env HOME=/home/runner USER=runner \
  PATH=/home/runner/.cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin ./run.sh &
runner=$!
unset ACTIONS_RUNNER_INPUT_JITCONFIG jit
say "runner started; at most $max minutes, $idle without a job"

started=$SECONDS had_job=
while kill -0 "$runner" 2>/dev/null; do
  sleep 5
  if [ -z "$had_job" ]; then
    if pgrep -u runner -f Runner.Worker >/dev/null; then
      had_job=1; say "job started"
    elif [ $((SECONDS - started)) -ge $((idle * 60)) ]; then
      say "no job in $idle minutes"; exit 0
    fi
  fi
  # Two minutes' notice before AWS takes a spot machine back. Stop the runner now, so that GitHub
  # hears of it at once and spot-build can start again elsewhere.
  if meta meta-data/spot/instance-action >/dev/null 2>&1; then
    say "AWS is taking this machine back"
    pkill -INT -u runner -f Runner.Listener
    # AWS ends it, not this script: that is how spot-build tells this from a finished job.
    sleep 240
    exit 0
  fi
done
say "runner finished"
