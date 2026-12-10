#!/usr/bin/env bash
# Bring SolidCraft's latest main into the private mirror: fast-forward `main` from upstream,
# push it, then merge it into `routing` (AGENTS.md, section 5). Stops on any conflict, leaving
# the merge for you to resolve in its own commit.
set -euo pipefail
cd "$(dirname "$0")/../solidcraft"
test -z "$(git status --porcelain)" || { echo "solidcraft/ has uncommitted changes: commit or stash them first" >&2; exit 1; }
start=$(git branch --show-current)
git fetch -q upstream main
git fetch -q origin
git switch -q main
git merge -q --ff-only upstream/main
git push -q origin main
git switch -q routing
git merge -q --ff-only origin/routing 2>/dev/null || true
if git merge --no-edit -m "Merge SolidCraft main into routing ($(git log -1 --format=%h main))" main; then
  git push -q origin routing
  echo "Synced: main at $(git log -1 --format='%h %cd' --date=short main); routing merged and pushed."
  echo "Record the date as 'Last upstream sync' in docs/STATUS.md."
else
  echo "Merge conflict in routing: resolve it in its own commit, run cargo xtask ci, then push." >&2
  exit 1
fi
git switch -q "$start" 2>/dev/null || true
