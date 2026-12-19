#!/usr/bin/env bash
# Saves what Cargo compiled from solidcore/ and vendor/ between GitHub builds (build.yml). It is
# SolidCraft's code, the first and slowest of a build, and a Routing PR does not change it.
#
# A build must never test old code, so two things hold together:
# - the key is a hash of everything in those folders, as git has it, with the manifests, the lock
#   file, the toolchain and the profile. Any change there is another key: nothing is found, and
#   Cargo compiles it all. There is no "nearest" key to fall back on.
# - Cargo goes by the files' dates, and a checkout dates every file now. So only after the very same
#   key was found, `restore` dates those files before what was compiled from them.
# The app's own crates are never saved: Cargo compiles them on every run.
#
# Usage, from the SolidCraft checkout: github-saved.sh key <part> | restore <archive> | save <archive>
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
folders=(solidcore vendor)
case "${1:-}" in
key)
  # Uncommitted changes would not be in the hash.
  [ -z "$(git status --porcelain -- "${folders[@]}")" ] || { echo "github-saved: ${folders[*]} changed since the commit" >&2; exit 1; }
  {
    for f in "${folders[@]}" Cargo.toml Cargo.lock rust-toolchain.toml .cargo; do echo "$f $(git rev-parse "HEAD:$f")"; done
    rustc -vV
    env | LC_ALL=C sort | grep -E '^(CARGO_PROFILE|CARGO_INCREMENTAL|RUSTFLAGS|CARGO_ENCODED_RUSTFLAGS)' || true
    pwd
    cat "$here/github-saved.sh"
  } | sha256sum | awk -v part="$2" '{print "saved-" part "-" $1}'
  ;;
restore)
  mkdir -p target/debug
  tar -xf "$2" -C target/debug
  find "${folders[@]}" -exec touch -h -d 2000-01-01T00:00:00Z {} +
  ;;
save)
  names=$(cargo metadata --locked --format-version 1 | python3 -I -c '
import json, os, sys
m = json.load(sys.stdin)
for p in m["packages"]:
    top = os.path.relpath(p["manifest_path"], m["workspace_root"]).split(os.sep)[0]
    if p["source"] is None and top in sys.argv[1:]:
        print(p["name"])' "${folders[@]}")
  mkdir -p "$(dirname "$2")"
  cd target/debug
  # A piece is `<package>-<16 hex>` in .fingerprint and build, `[lib]<crate>-<16 hex>.*` in deps.
  for n in $names; do
    find .fingerprint build -maxdepth 1 -regextype posix-extended -regex "[^/]+/$n-[0-9a-f]{16}"
    find deps -maxdepth 1 -regextype posix-extended -regex "deps/(lib)?${n//-/_}-[0-9a-f]{16}(\..*)?"
  done | tar --format=posix -cf "$2" -T -
  ls -lh "$2" | awk '{print "saved: " $5}'
  ;;
*) echo "usage: github-saved.sh key <part> | restore <archive> | save <archive>" >&2; exit 2 ;;
esac
