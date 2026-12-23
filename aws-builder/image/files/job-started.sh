#!/usr/bin/env bash
# The runner calls this before a job's first step, and a failure here stops the job. The repository
# is public: only build.yml, started by hand, may use this machine, whatever a pull request asks.
set -u
if [ "${GITHUB_REPOSITORY:-}" = CAMCarve/routing ] &&
  [ "${GITHUB_EVENT_NAME:-}" = workflow_dispatch ] &&
  [[ "${GITHUB_WORKFLOW_REF:-}" == CAMCarve/routing/.github/workflows/build.yml@refs/heads/* ]]; then
  exit 0
fi
echo "routing-builder: refused: ${GITHUB_EVENT_NAME:-?} ${GITHUB_WORKFLOW_REF:-?} may not use this machine" >&2
exit 1
