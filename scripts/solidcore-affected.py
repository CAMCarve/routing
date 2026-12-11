"""Which solidcore crates a change can break: the crates it touches and every crate that depends on
them, inside the solidcore/ workspace. Used by check.sh.

Reads the changed paths (relative to the repository root, one per line) on stdin. Prints:
  scope: solidcore   when every change is under solidcore/, else `scope: app`
  workspace: yes     when a solidcore file outside its crates changed (manifest, lockfile)
  crates: a b c      the touched crates and their dependents, by package name
Run from solidcraft/, with `cargo` on PATH.
"""

import json
import subprocess
import sys

paths = [p.strip() for p in sys.stdin if p.strip()]
# Documentation and attribution change no build.
code = [p for p in paths if not p.endswith(".md")]
if any(not p.startswith("solidcore/") for p in code):
    print("scope: app")
    sys.exit(0)

meta = json.loads(
    subprocess.run(
        ["cargo", "metadata", "--format-version", "1", "--no-deps", "--manifest-path", "solidcore/Cargo.toml"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
)
root = meta["workspace_root"].rstrip("/") + "/"
# Each member's folder (relative to solidcraft/solidcore/) and its in-workspace dependencies.
folder = {}
deps = {}
names = {p["name"] for p in meta["packages"]}
for p in meta["packages"]:
    folder[p["name"]] = "solidcore/" + p["manifest_path"][len(root):].rsplit("/", 1)[0] + "/"
    deps[p["name"]] = {d["name"] for d in p["dependencies"] if d["name"] in names}

touched = set()
workspace = False
for p in code:
    owner = max((n for n, f in folder.items() if p.startswith(f)), key=lambda n: len(folder[n]), default=None)
    if owner is None or folder[owner] == "solidcore/":
        workspace = True
    else:
        touched.add(owner)

# Add every crate that depends, directly or not, on a touched one.
affected = set(touched)
grew = True
while grew:
    grew = False
    for n, ds in deps.items():
        if n not in affected and ds & affected:
            affected.add(n)
            grew = True

print("scope: solidcore")
print(f"workspace: {'yes' if workspace else 'no'}")
print("crates: " + " ".join(sorted(affected)))
