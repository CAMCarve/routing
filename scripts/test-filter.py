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
  or `<stem>/tests.rs`, and a changed integration-test file under `tests/` — a file nested in a
  test binary's module tree (SolidCraft's `tests/unit/...`) runs the tests of the module path the
  walk gives it in that binary, found by following the binary's `mod` declarations (including
  `#[path]` attributes and inline block modules) the way rustc resolves them. A file pulled in
  with `include!` belongs to the module of whoever includes it, so changing it runs that whole
  test binary. A heavy package whose changed files hold no tests (say a field added to an
  exhaustive match) is compiled by clippy and not tested at all. The phase-end full CI runs
  everything.
- The tests in scripts/baseline-tests.txt (the Baseline CI Failures in docs/STATUS.md, which fail
  on this machine whatever the branch) are left out.
"""
import json
import os
import re
import subprocess
import sys
import tomllib

HEAVY = {
    "solidcraft", "solidcraft-cli", "solidcraft-engine", "solidcraft-engine-app", "solidcraft-ui-egui",
    "solidcraft-mcp", "solidcraft-mcp-server", "solidcraft-web", "solidcraft-gpu", "solidcraft-kernel",
    "solidcraft-kernel-solidcore", "solidcraft-sketch", "solidcore-kernel",
}
HERE = os.path.dirname(os.path.abspath(__file__))

# --- reading Rust source well enough to follow `mod` and `include!` ---------------------------


def clean_rust(text, strip_strings=True):
    """The text with comments blanked out (and, with `strip_strings`, string and char-literal
    bodies too), newlines and length kept, so brace counting and the declaration regexes below
    cannot be fooled by prose inside them. With `strip_strings` off, string literals stay — for
    reading `#[path = "..."]` values and `include!("...")` arguments, which are strings."""
    out = list(text)
    i, n, cdepth = 0, len(text), 0
    ident = re.compile(r"[A-Za-z0-9_]")
    while i < n:
        c = text[i]
        if cdepth:
            if text.startswith("/*", i):
                cdepth += 1
                out[i] = out[i + 1] = " "
                i += 2
                continue
            if text.startswith("*/", i):
                cdepth -= 1
                out[i] = out[i + 1] = " "
                i += 2
                continue
            if c == "\n":
                i += 1
                continue
            out[i] = " "
            i += 1
            continue
        if text.startswith("//", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
            continue
        if text.startswith("/*", i):
            cdepth = 1
            out[i] = out[i + 1] = " "
            i += 2
            continue
        if not strip_strings:
            i += 1
            continue
        at_word = i > 0 and bool(ident.match(text[i - 1]))
        m = re.compile(r'r(#*)"').match(text, i)
        if m and not at_word:  # raw string r"..." r#"..."# (no escapes inside)
            term = '"' + m.group(1)
            j = text.find(term, m.end())
            j = n if j < 0 else j + len(term)
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        if c in "bc" and not at_word and i + 1 < n and text[i + 1] == '"':
            i += 1  # b"...", c"...": a plain string with escapes
            c = '"'
        if c == '"':
            j = i + 1
            while j < n:
                if text[j] == "\\":
                    j += 2
                    continue
                if text[j] == '"':
                    j += 1
                    break
                j += 1
            else:
                j = n
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        if c == "'":  # a char literal (not a lifetime): 'x', '\n', '\u{1F600}'
            j = i + 1
            if j < n and text[j] == "\\":
                j += 1
                if j < n and text[j] == "u":
                    k = text.find("}", j)
                    j = n if k < 0 else k + 1
                elif j < n and text[j] == "x":
                    j += 3  # \xNN
                else:
                    j += 1
            if j < n and text[j] == "'":
                for k in range(i, j + 1):
                    if out[k] != "\n":
                        out[k] = " "
                i = j + 1
                continue
        i += 1
    return "".join(out)


_PATH_ATTR = re.compile(r'#\[\s*path\s*=\s*"([^"]*)"\s*\]')
_MOD = re.compile(r'(?m)^[ \t]*(?:pub[ \t]*(?:\([^)]*\))?[ \t]+)?mod[ \t]+([A-Za-z_]\w*)[ \t]*(\{|;)')
_INCLUDE = re.compile(r'(?m)^[ \t]*include![ \t]*\([ \t]*"([^"]*)"[ \t]*\)')
_ATTR_LINE = re.compile(r'^[ \t]*#!?\[')


def path_attr_before(noc, pos):
    """The `#[path = "..."]` of the declaration starting at `pos`: the attribute lines just above
    it (rustfmt keeps attributes on their own lines, directly above what they apply to). Read
    from the comment-stripped source, whose strings are intact."""
    line_start = noc.rfind("\n", 0, pos) + 1
    found = None
    while line_start > 0:
        prev_end = line_start - 1
        prev_start = noc.rfind("\n", 0, prev_end) + 1
        line = noc[prev_start:prev_end]
        if not _ATTR_LINE.match(line):
            break
        m = _PATH_ATTR.search(line)
        if m:
            found = m.group(1)
        line_start = prev_start
    return found


def walk(rel, prefix, binary, mapping, warnings, ancestors=(), is_root=False):
    """Follows one file's `mod` and `include!` declarations, recording in `mapping` which file a
    module loads from: rel -> [(binary, module path or None for "the whole binary")]. `rel` is
    repo-relative; `prefix` is the module path of `rel`'s items inside `binary`. `is_root`: a test
    binary's root, whose bare `mod`s load from its own directory (as a crate root's do); a bare
    `mod` in any other non-`mod.rs` file loads from a directory named after that file, the way
    rustc does it. `include!` is textual, so an included file keeps the includer's root-ness."""
    if rel in ancestors:
        warnings.append(f"{rel}: module/include cycle through {' -> '.join(ancestors)}")
        return
    try:
        raw = open(rel, encoding="utf-8", errors="replace").read()
    except OSError:
        return
    text = clean_rust(raw)
    noc = clean_rust(raw, strip_strings=False)
    d = os.path.dirname(rel)
    stem = os.path.basename(rel)[:-3]
    # Where bare `mod X;` declarations in this file load from: a binary root's or a `mod.rs`'s
    # own directory; any other file's directory named after the file (rustc's rule for
    # non-`mod.rs` files). An inline module's location adds its own name to this (see below).
    base = d if is_root or os.path.basename(rel) == "mod.rs" else os.path.join(d, stem)
    events = sorted([(m.start(), "mod", m) for m in _MOD.finditer(text)] +
                    [(m.start(), "include", m) for m in _INCLUDE.finditer(noc)])
    depth, stack = 0, []  # stack entries: [depth when the block opened, its location, name]
    ei = 0
    for i, c in enumerate(text):
        while ei < len(events) and events[ei][0] <= i:
            pos, kind, m = events[ei]
            ei += 1
            names = prefix + [e[2] for e in stack]
            p = path_attr_before(noc, pos)
            if kind == "include":
                inc = os.path.normpath(os.path.join(d, m.group(1)))
                mapping.setdefault(inc, []).append((binary, None))
                walk(inc, names, binary, mapping, warnings, ancestors + (rel,), is_root)
                continue
            name, opens = m.group(1), m.group(2) == "{"
            if opens:
                # An inline module's location: its `#[path]` if it has one (relative to this
                # file's directory), else this file's location plus the module's own name.
                loc = os.path.normpath(os.path.join(d, p)) if p else os.path.join(stack[-1][1] if stack else base, name)
                stack.append([depth, loc, name])
            else:
                here = stack[-1][1] if stack else base
                if p:
                    cand = os.path.normpath(os.path.join(d, p))
                    cands = [cand if cand.endswith(".rs") else os.path.join(cand, "mod.rs")]
                else:
                    cands = [os.path.join(here, name + ".rs"), os.path.join(here, name, "mod.rs")]
                hit = next((c for c in cands if os.path.exists(c)), None)
                if hit is None:
                    warnings.append(f"{rel}: `mod {name};` resolves to none of {cands}")
                else:
                    mapping.setdefault(hit, []).append((binary, names + [name]))
                    walk(hit, names + [name], binary, mapping, warnings, ancestors + (rel,))
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            while stack and depth <= stack[-1][0]:
                stack.pop()


def test_binaries(d):
    """The package's test binaries: {package-relative root file: binary name}, from Cargo.toml's
    `[[test]]` sections and (when `autotests` is not off) every top-level tests/*.rs."""
    meta = tomllib.load(open(os.path.join(d, "Cargo.toml"), "rb"))
    binaries = {}
    for t in meta.get("test", []):
        if isinstance(t, dict) and t.get("path"):
            binaries[t["path"]] = t.get("name") or os.path.splitext(os.path.basename(t["path"]))[0]
    if meta.get("package", {}).get("autotests", True):
        tdir = os.path.join(d, "tests")
        if os.path.isdir(tdir):
            for f in sorted(os.listdir(tdir)):
                if f.endswith(".rs"):
                    binaries.setdefault(f"tests/{f}", f[:-3])
    return binaries


def heavy_selection(name, d, changed):
    """nextest filters for one touched HEAVY package, or None when the change means "the whole
    package" (a test file no binary's walk reaches)."""
    binaries = test_binaries(d)
    mapping, warnings = {}, []
    for root, bname in binaries.items():
        walk(os.path.join(d, root), [], bname, mapping, warnings, is_root=True)
    for w in warnings:
        print(f"test-filter: warning: {name}: {w}", file=sys.stderr)
    sel, all_tests = [], False
    for path in changed:
        if not path.startswith(d + "/") or not path.endswith(".rs") or not os.path.exists(path):
            continue
        rel = path[len(d) + 1:]
        if not rel.startswith("tests/"):
            continue
        if rel in binaries:
            sel.append(f"binary_id(={name}::{binaries[rel]})")
        elif path in mapping:  # mapping keys are repo-relative, like `path`
            for binary, prefix in mapping[path]:
                if prefix is None:
                    sel.append(f"binary_id(={name}::{binary})")
                else:
                    sel.append("test(/^" + re.escape("::".join(prefix)) + "::/)")
        else:
            # Under tests/ but no binary's walk reaches it: never silently skip its tests.
            print(f"test-filter: warning: {name}: {rel} is in no test binary's module tree; "
                  f"running all of the package's tests", file=sys.stderr)
            all_tests = True
    if all_tests:
        return None
    return sel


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
        d = dirs[name].rstrip("/")
        sel = []
        for path in changed:
            if not path.startswith(d + "/") or not path.endswith(".rs") or not os.path.exists(path):
                continue
            rel = path[len(d) + 1:]
            if rel.startswith("tests/"):
                continue  # handled by heavy_selection below, with the module tree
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
        tests_sel = heavy_selection(name, d, changed)
        if tests_sel is None:
            pkgs.append(name)
            parts.append(f"package(={name})")
            continue
        sel = sorted(set(sel + tests_sel))
        if sel:
            pkgs.append(name)
            parts.append(f"(package(={name}) & ({' | '.join(sel)}))")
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
