#!/usr/bin/env bash
# Prepare a working copy of the Routing project: the code checkout in solidcraft/ (the private
# mirror CAMCarve/routing-solidcraft), with upstream fetch-only, and CAMCarve's commit identity
# in both repositories. Safe to run again.
set -euo pipefail
cd "$(dirname "$0")/.."
here=$PWD

git config user.name CAMCarve
git config user.email camcarve@users.noreply.github.com

if [ ! -d solidcraft/.git ]; then
  git clone https://github.com/CAMCarve/routing-solidcraft.git solidcraft
fi
cd solidcraft
git config user.name CAMCarve
git config user.email camcarve@users.noreply.github.com
git remote get-url upstream >/dev/null 2>&1 || git remote add upstream https://github.com/tangency-labs/solidcraft.git
# Stealth: nothing is ever pushed to SolidCraft from here (AGENTS.md, section 1).
git remote set-url --push upstream DISABLED-no-pushes-to-upstream
git fetch -q origin
git rev-parse -q --verify routing >/dev/null || git switch -q -c routing --track origin/routing

echo "Routing project ready:"
echo "  plan repo:  $here ($(git -C "$here" config user.email))"
echo "  code repo:  $here/solidcraft, branch $(git branch --show-current) ($(git config user.email))"
git remote -v | sed 's/^/  /'
