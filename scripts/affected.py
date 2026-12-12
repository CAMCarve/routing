"""Which packages a change can break, in both of SolidCraft's workspaces. Used by check.sh.

Usage: python3 -I affected.py <base commit>   (run from the SolidCraft checkout, `cargo` on PATH)
Reads the changed paths (relative to the checkout, one per line) on stdin. Prints JSON:

  {"solidcore": {...}, "app": {...}}, each with
    "touched":  the workspace's packages whose files changed (or whose own entry in the root
                manifest or lockfile changed)
    "affected": those, the packages depending on them (directly or not), and, for the app, the
                app packages depending on an affected solidcore crate
    "global":   true when the workspace's manifest changed in a way every package sees (its lints,
                its shared package fields): clippy then covers the whole workspace
    "manifest": true when a manifest or lockfile of the workspace changed (licences check)
    "unowned":  changed files no package owns (root config): reported, left to full CI

A change to a root manifest's `[workspace.dependencies]` or to the lockfile counts as a change to
the packages it names (a version, a source, a feature), so only their dependents are affected;
`[profile.*]` changes only how things build and affects nothing. Documentation changes no build.
"""

import json
import subprocess
import sys
import tomllib

ROOT_FILES = {"Cargo.toml", "Cargo.lock"}


def run(*args, cwd="."):
    return subprocess.run(args, check=True, capture_output=True, text=True, cwd=cwd).stdout


def old_text(base, path):
    """The file at the base commit, or "" when it did not exist there."""
    r = subprocess.run(["git", "show", f"{base}:{path}"], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""


def new_text(path):
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except FileNotFoundError:
        return ""


def lock_changes(base, path):
    """Names of the packages whose lockfile entries differ between base and now."""
    def entries(text):
        out = {}
        for p in (tomllib.loads(text).get("package", []) if text else []):
            out.setdefault(p["name"], []).append(json.dumps(p, sort_keys=True))
        return {k: sorted(v) for k, v in out.items()}

    a, b = entries(old_text(base, path)), entries(new_text(path))
    return {n for n in a.keys() | b.keys() if a.get(n) != b.get(n)}


def manifest_changes(base, path):
    """(dependency names changed in [workspace.dependencies], whether anything global changed)."""
    a = tomllib.loads(old_text(base, path) or "")
    b = tomllib.loads(new_text(path) or "")
    wa, wb = a.get("workspace", {}), b.get("workspace", {})
    da, db = wa.get("dependencies", {}), wb.get("dependencies", {})
    names = set()
    for k in da.keys() | db.keys():
        if da.get(k) != db.get(k):
            for d in (da.get(k), db.get(k)):
                names.add(d.get("package", k) if isinstance(d, dict) else k)
    # Members come and go with their folders, which the path rule already sees; profiles change
    # only how things build. Anything else under [workspace] (lints, shared package fields) and any
    # root [package] reaches every member.
    skip = {"dependencies", "members", "exclude"}
    glob = {k: v for k, v in wa.items() if k not in skip} != {k: v for k, v in wb.items() if k not in skip}
    glob |= a.get("package") != b.get("package") or a.get("dependencies") != b.get("dependencies")
    return names, glob


def analyse(ws_dir, prefix, paths, base, seed_names):
    """`paths` relative to the checkout; `prefix` is the workspace folder ("" or "solidcore/")."""
    meta = json.loads(run("cargo", "metadata", "--format-version", "1", "--manifest-path", f"{ws_dir}/Cargo.toml"))
    root = meta["workspace_root"].rstrip("/") + "/"
    members = set(meta["workspace_members"])
    by_id = {p["id"]: p for p in meta["packages"]}
    folder = {i: prefix + by_id[i]["manifest_path"][len(root):].rsplit("/", 1)[0] + "/" for i in members}

    touched, unowned, names = set(), [], set(seed_names)
    glob = manifest = False
    for p in paths:
        rel = p[len(prefix):]
        if rel == "Cargo.lock":
            manifest = True
            names |= lock_changes(base, p)
            continue
        if rel == "Cargo.toml":
            manifest = True
            n, g = manifest_changes(base, p)
            names |= n
            glob |= g
            continue
        if p.endswith("/Cargo.toml"):
            manifest = True
        owner = max((i for i in members if p.startswith(folder[i])), key=lambda i: len(folder[i]), default=None)
        if owner is None:
            unowned.append(p)
        else:
            touched.add(owner)
    # Members named by a manifest or lockfile change count as touched too.
    touched |= {i for i in members if by_id[i]["name"] in names}

    # Everything that depends on a touched member or on a named package, directly or not.
    rev = {}
    for node in meta["resolve"]["nodes"]:
        for d in node["deps"]:
            rev.setdefault(d["pkg"], set()).add(node["id"])
    seeds = touched | {i for i, p in by_id.items() if p["name"] in names}
    seen, stack = set(seeds), list(seeds)
    while stack:
        for parent in rev.get(stack.pop(), ()):
            if parent not in seen:
                seen.add(parent)
                stack.append(parent)
    name = lambda ids: sorted(by_id[i]["name"] for i in ids)
    return {
        "touched": name(touched),
        "affected": name(seen & members),
        "global": glob,
        "manifest": manifest,
        "unowned": unowned,
    }


def main():
    base = sys.argv[1]
    paths = [p.strip() for p in sys.stdin if p.strip()]
    code = [p for p in paths if not p.endswith(".md")]
    core = [p for p in code if p.startswith("solidcore/")]
    app = [p for p in code if not p.startswith("solidcore/")]
    empty = {"touched": [], "affected": [], "global": False, "manifest": False, "unowned": []}
    sc = analyse("solidcore", "solidcore/", core, base, set()) if core else empty
    # An app package that uses an affected solidcore crate is affected too.
    ap = analyse(".", "", app, base, set(sc["affected"])) if (app or sc["affected"]) else empty
    print(json.dumps({"solidcore": sc, "app": ap}))


main()
