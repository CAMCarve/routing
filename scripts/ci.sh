#!/usr/bin/env bash
# Run SolidCraft's full `cargo xtask ci` in solidcraft/, at full speed, with a private home folder
# (see private-home.sh). It runs every test of the app workspace, 60–90 minutes: only when
# AGENTS.md section 5 asks for it. For everyday checks use scripts/check.sh.
#
# Usage: scripts/ci.sh [extra arguments for `cargo xtask ci`]
# Run it from a SolidCraft checkout (solidcraft/ or a worktree) to check that checkout; from
# anywhere else it checks solidcraft/. The log goes to <checkout>/target/ci-<branch>.log;
# its last line is `CI EXIT: <code>`.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
# Check the SolidCraft checkout this runs from (a worktree too), else solidcraft/.
top=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [[ -n "$top" && -d "$top/xtask" && -d "$top/solidcore" ]]; then cd "$top"; else cd "$here/../solidcraft"; fi
# shellcheck source=private-home.sh
. "$here/private-home.sh"
take_lock ci

log="target/ci-${branch:-detached}.log"
echo "CI on $(git rev-parse --short HEAD) ($branch), log: $PWD/$log"
start=$(date +%s)
if [ "${GITHUB_ACTIONS:-}" = true ]; then
  # GitHub's own known failures (#86) join upstream's list in this throwaway checkout only.
  python3 -I - "$here/github-known-failing.txt" tests/KNOWN_FAILING_TESTS <<'MERGE' || exit 1
import sys
ours, theirs = sys.argv[1], sys.argv[2]
def cases(path):
    return [l.rstrip("\n") for l in open(path) if l.strip() and not l.lstrip().startswith("#")]
head = [l.rstrip("\n") for l in open(theirs) if l.lstrip().startswith("#")]
merged = sorted(set(cases(theirs)) | set(cases(ours)), key=lambda l: l.split()[0])
open(theirs, "w").write("\n".join(head + merged) + "\n")
MERGE
  echo "Known failures: $(grep -vc '^#' "$here/github-known-failing.txt") GitHub-only tests added to tests/KNOWN_FAILING_TESTS (#86)"
  # On GitHub, the job's own output too: a machine GitHub loses takes the file with it (#43).
  HOME="$ci_home" cargo xtask ci "$@" 2>&1 | tee "$log"
  code=${PIPESTATUS[0]}
else
  HOME="$ci_home" cargo xtask ci "$@" >"$log" 2>&1
  code=$?
fi
echo "CI EXIT: $code (in $(( ($(date +%s) - start) / 60 )) min)" | tee -a "$log"
exit "$code"
