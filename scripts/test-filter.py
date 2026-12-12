#!/usr/bin/env python3
"""Which tests check.sh runs for a change, as nextest arguments.

Usage: test-filter.py <workspace dir> <touched package>... [-- <package>...]   (changed paths on
stdin, relative to the checkout root; packages after `--` run all their tests, as check.sh's
`-p` asks). Run from the checkout root. Prints two lines: the packages to test
(space-separated; may be empty) and a nextest filterset (`-E`) for them.

- A touched package not in HEAVY runs all its tests (Routing's own crates and the smaller
  upstream crates such as `doc`: a couple of minutes at most).
- A touched HEAVY package (SolidCraft's engine, UI, kernel and apps: thousands of tests and test
  binaries that take tens of minutes to build) runs only the tests that live in the files the
  change edits: a source file's own `#[test]`s (by its module path), a sibling `<stem>_tests.rs`
  or `<stem>/tests.rs`, and a changed integration-test file under `tests/`. A heavy package whose
  changed files hold no tests (say a field added to an exhaustive match) is compiled by clippy and
  not tested at all. The phase-end full CI runs everything.
- The tests in scripts/baseline-tests.txt (the Baseline CI Failures in docs/STATUS.md, which fail
  on this machine whatever the branch) are left out.
"""
import json
import os
import re
import subprocess
import sys

HEAVY = {
    "solidcraft", "solidcraft-cli", "solidcraft-engine", "solidcraft-engine-app", "solidcraft-ui-egui",
    "solidcraft-mcp", "solidcraft-mcp-server", "solidcraft-web", "solidcraft-gpu", "solidcraft-kernel",
    "solidcraft-kernel-solidcore", "solidcraft-sketch", "solidcore-kernel",
}
HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    args = sys.argv[2:]
    ws, full = sys.argv[1], set()
    if "--" in args:
        full = set(args[args.index("--") + 1:])
        args = args[: args.index("--")]
    touched = args + sorted(full - set(args))
    changed = [l.strip() for l in sys.stdin if l.strip()]
    meta = json.loads(subprocess.run(["cargo", "metadata", "--no-deps", "--format-version", "1"], cwd=ws,
                                     capture_output=True, text=True, check=True).stdout)
    root = os.path.realpath(".")
    dirs = {p["name"]: os.path.relpath(os.path.dirname(os.path.realpath(p["manifest_path"])), root)
            for p in meta["packages"]}
    pkgs, parts = [], []
    for name in touched:
        if name not in dirs:
            continue
        if name not in HEAVY or name in full:
            pkgs.append(name)
            parts.append(f"package(={name})")
            continue
        d = dirs[name].rstrip("/") + "/"
        sel = []
        for path in changed:
            if not path.startswith(d) or not path.endswith(".rs") or not os.path.exists(path):
                continue
            rel = path[len(d):]
            if rel.startswith("tests/") and rel.count("/") == 1:
                sel.append(f"binary_id(={name}::{rel[6:-3]})")
                continue
            if not rel.startswith("src/"):
                continue
            mod = rel[4:-3].split("/")
            if mod[-1] == "mod":
                mod = mod[:-1]
            if mod in (["lib"], ["main"]):
                mod = []
            prefix = "".join(m + "::" for m in mod)
            if re.search(r"#\[(tokio::)?test\b", open(path, encoding="utf-8", errors="replace").read()):
                # Inline tests: a root file's are `tests::…` (and other root-level modules); a
                # module's are under its path.
                sel.append(f"test(/^{re.escape(prefix)}/)" if prefix else "test(/^tests::/)")
            stem = path[:-3]
            for sib, sub in ((stem + "_tests.rs", (mod[-1] + "_tests") if mod else "tests"), (stem + "/tests.rs", "tests")):
                if os.path.exists(sib):
                    parent = "".join(m + "::" for m in mod[:-1]) if sib.endswith("_tests.rs") else prefix
                    sel.append(f"test(/^{re.escape(parent + sub)}::/)")
        if sel:
            pkgs.append(name)
            parts.append(f"(package(={name}) & ({' | '.join(sorted(set(sel)))}))")
    if not pkgs:
        print()
        print()
        return
    expr = " | ".join(parts)
    base = os.path.join(HERE, "baseline-tests.txt")
    skip = []
    if os.path.exists(base):
        for line in open(base, encoding="utf-8"):
            t = line.split("#", 1)[0].strip()
            if t:
                skip.append(f"test(={t})")
    if skip:
        expr = f"({expr}) & not ({' | '.join(skip)})"
    print(" ".join(pkgs))
    print(expr)


if __name__ == "__main__":
    main()
