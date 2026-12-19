#!/usr/bin/env bash
# Makes one of GitHub's Linux machines ready to build SolidCraft (.github/workflows/build.yml).
# Run from the SolidCraft checkout. Never run it on your own computer: it removes software.
set -euo pipefail
[ "${GITHUB_ACTIONS:-}" = true ] || { echo "github-machine: only for GitHub's machines" >&2; exit 2; }
# Room for the build: toolkits the machine comes with that nothing here uses.
sudo rm -rf /usr/share/dotnet /usr/local/lib/android /opt/ghc /usr/local/.ghcup /usr/share/swift /opt/hostedtoolcache/CodeQL
# A software graphics driver, for the window's tests.
sudo apt-get update -q
sudo apt-get install -yq --no-install-recommends mesa-vulkan-drivers libvulkan1
# The Rust each workspace pins, now: check.sh forbids rustup to install one by itself.
rustup toolchain install
(cd solidcore && rustup toolchain install)
nproc; free -g; df -h /
