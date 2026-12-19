#!/usr/bin/env python3
"""Writes the summary page of a GitHub build (.github/workflows/build.yml), in Markdown, to stdout.

It reads what github-step.sh and github-watch.sh left in the folder given, Cargo's timing reports
(`--timings`) and check.sh's log, each given as a further argument. Anything missing is left out:
the summary must never fail a build.
"""
import glob
import json
import os
import re
import sys

ANSI = re.compile(r"\x1b\[[0-9;]*m")
MOST = 15


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return ANSI.sub("", f.read())
    except OSError:
        return ""


def code(text):
    """Text from a log as Markdown code, so nothing in it is read as Markdown or HTML."""
    return "`" + re.sub(r"[`|\r\n]", " ", text).strip()[:200] + "`"


def minutes(seconds):
    return f"{seconds / 60:.1f} min" if seconds >= 60 else f"{seconds:.0f} s"


def tests(text):
    """Passed, failed and the failed tests' names, from `cargo test` and `cargo nextest` output."""
    passed = failed = 0
    for p, f in re.findall(r"^test result: \w+\. (\d+) passed; (\d+) failed", text, re.M):
        passed, failed = passed + int(p), failed + int(f)
    for line in re.findall(r"^\s*Summary \[.*tests? run: (.*)$", text, re.M):
        for n, what in re.findall(r"(\d+) (passed|failed|timed out)", line):
            if what == "passed":
                passed += int(n)
            else:
                failed += int(n)
    names = re.findall(r"^test (\S+) \.\.\. FAILED", text, re.M)
    names += re.findall(r"^\s*(?:FAIL|TIMEOUT|SIGABRT|SIGSEGV) \[[^\]]*\]\s+(?:\([^)]*\)\s+)?(.+)$", text, re.M)
    return passed, failed, list(dict.fromkeys(names))


def steps(folder):
    out = []
    for line in read(os.path.join(folder, "steps.tsv")).splitlines():
        part = line.split("\t")
        if len(part) == 4:
            out.append((part[0], int(part[1]), int(part[2]), read(part[3])))
    return out


def units(patterns):
    """Cargo's compiled pieces, slowest first: (seconds, name and target)."""
    found = {}
    for path in sorted({p for pattern in patterns for p in glob.glob(pattern)}):
        data = re.search(r"const UNIT_DATA = (\[.*?\]);\s*$", read(path), re.M | re.S)
        try:
            rows = json.loads(data.group(1)) if data else []
        except ValueError:
            rows = []
        for u in rows:
            name = f"{u.get('name', '?')} {u.get('target', '').strip()}".strip()
            found[name] = max(found.get(name, 0), u.get("duration", 0))
    return sorted(((s, n) for n, s in found.items()), reverse=True)


def summary(folder, timings, check_logs):
    out, failed_names = [], []
    done = steps(folder)
    if done:
        out += ["### Steps", "", "| Step | Result | Time | Compiling | Tests passed | Tests failed |", "|---|---|---|---|---|---|"]
        for name, status, secs, text in done:
            passed, failed, names = tests(text)
            failed_names += names
            built = 0.0
            for h, m, s in re.findall(r"^\s*Finished .* in (?:(\d+)h )?(?:(\d+)m )?([\d.]+)s", text, re.M):
                built += int(h or 0) * 3600 + int(m or 0) * 60 + float(s)
            counts = f"{passed} | {failed}" if passed or failed else "– | –"
            out.append(f"| {name} | {'passed' if status == 0 else f'**failed** ({status})'} | {minutes(secs)} | {minutes(built) if built else '–'} | {counts} |")
        out.append("")
    for path in check_logs:
        text = read(path)
        passed, failed, names = tests(text)
        failed_names += names
        if text:
            end = re.findall(r"^CHECK EXIT: .*$", text, re.M)
            out += [f"check.sh's log: {passed} tests passed, {failed} failed. {code(end[-1]) if end else 'It did not finish.'}", ""]
    for _, _, _, text in done:
        lines = re.findall(r"^check: .+ (?:ok|FAILED) \(\d+s\)$", text, re.M)
        if lines:
            out += ["### Parts of check.sh", ""] + [f"- {code(x[7:])}" for x in lines] + [""]
    if failed_names:
        names = list(dict.fromkeys(failed_names))
        out += ["### Failed tests", ""] + [f"- {code(n)}" for n in names[:50]]
        out += [f"- and {len(names) - 50} more", ""] if len(names) > 50 else [""]
    slow = units(timings)
    if slow:
        out += [f"### Slowest to compile ({len(slow)} pieces)", "", "| Piece | Time |", "|---|---|"]
        out += [f"| {code(n)} | {minutes(s)} |" for s, n in slow[:MOST]] + [""]
    rows = [x.split("\t") for x in read(os.path.join(folder, "machine.tsv")).splitlines()]
    rows = [[int(v) for v in r] for r in rows if len(r) == 3 and all(v.isdigit() for v in r)]
    if rows:
        free, swap, disk = min(r[0] for r in rows), max(r[1] for r in rows), min(r[2] for r in rows)
        out += ["### Machine", "", f"- Lowest free memory: {free / 1024:.1f} GB", f"- Most swap used: {swap / 1024:.1f} GB", f"- Lowest free disk: {disk / 1024:.1f} GB", ""]
    return "\n".join(out) if out else "Nothing to sum up: no step left a log."


if __name__ == "__main__":
    rest = sys.argv[2:]
    print(summary(sys.argv[1], [a for a in rest if a.endswith(".html")], [p for a in rest if a.endswith(".log") for p in glob.glob(a)]))
