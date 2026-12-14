#!/usr/bin/env python3
"""Prints the reliability table of the named projects: tests, bug history and upkeep.

    python3 research/scripts/reliability.py /tmp/rc/repos Janitor=howmanysmall/Janitor \\
        Maid=Quenty/NevermoreEngine:src/maid Trove=Sleitnick/RbxUtil:modules/trove @rbxts/better-maid

A whole repository is read from research/out/census.json (census.py). `repo:path` reads only that
folder of the repository's clone, for a library that lives in a monorepo: its lines and test lines,
its commits, its bug fixes (a commit touching the folder whose first line says it fixes something,
by research/pains/pains.py's FIX, as fixes.py counts them), its last commit and its authors.
A folder with its own license file shows that license. `Label=` names the row. An npm package with no repository shows its newest version and its date.
"""
import glob
import json
import os
import re
import subprocess
import sys

RESEARCH = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RESEARCH, "pains"))
sys.path.insert(0, os.path.join(RESEARCH, "scripts"))
from pains import FIX  # noqa: E402
from census import license_file  # noqa: E402

NOT_FIX = re.compile(r'^\s*(v?\d+\.\d+(\.\d+)?\b|release\b|bump\b|version\b|merge\b|revert\b|"?revert)', re.I)
TEST = re.compile(r"spec|test|bench", re.I)
YEAR_AGO = "2025-12-14"


def git(repo, *args):
    return subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True).stdout


def folder(clones, name, path):
    repo = os.path.join(clones, name.replace("/", "_"))
    lines = tests = 0
    for base, dirs, files in os.walk(os.path.join(repo, path)):
        dirs[:] = [d for d in dirs if d not in (".git", "node_modules")]
        for f in files:
            if f.endswith((".lua", ".luau", ".ts", ".tsx")) and not f.endswith(".d.ts"):
                full = os.path.join(base, f)
                n = sum(1 for line in open(full, encoding="utf-8", errors="replace")
                        if line.strip() and not line.strip().startswith(("--", "//")))
                if TEST.search(os.path.relpath(full, repo)):
                    tests += n
                else:
                    lines += n
    log = git(repo, "log", "--no-merges", "--format=%H%x09%cs%x09%aE%x09%s", "--", path).splitlines()
    fixes = sum(1 for l in log if FIX.search(l.split("\t", 3)[3]) and not NOT_FIX.search(l.split("\t", 3)[3]))
    year = sum(1 for l in log if l.split("\t")[1] >= YEAR_AGO)
    authors = len({l.split("\t")[2] for l in log})
    last = log[0].split("\t")[1] if log else ""
    return lines, tests, last, year, authors, fixes, len(log)


def main():
    clones, *specs = sys.argv[1:]
    rows = {r["name"].lower(): r for r in json.load(open(os.path.join(RESEARCH, "out", "census.json")))}
    print("| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for spec in specs:
        label, _, target = spec.rpartition("=") if "=" in spec else ("", "", spec)
        name, _, path = target.partition(":")
        r = rows.get(name.lower())
        if not r:
            sys.exit(f"{name} is not in the census")
        label = label or r["name"]
        n = lambda x: "" if x is None else f"{x:,}"
        if r["source"] == "npm":
            print(f"| [{label}]({r['link']}) | npm only | | | {r['last']} ({r['head']}) | | | | | {r['notice']} | {n(r['downloads'])} |")
            continue
        ci = "yes" if r["ci"] else "no" if r["ci"] is False else "none"
        link = r["link"] + (f"/tree/{r['head']}/{path}" if path else "")
        lic = r["license"]
        if path:
            lines, tests, last, year, authors, fixes, commits = folder(clones, r["name"], path)
            where = f" (`{path}`)"
            repo = os.path.join(clones, r["name"].replace("/", "_"))
            own = sorted(glob.glob(os.path.join(repo, path, "LICEN[CS]E*")))
            if own:
                lic = license_file(repo, os.path.relpath(own[0], repo)) + f" (the folder's own)"
        else:
            lines, tests, last, year, authors = r["lines"], r["tests"], r["last"], r["commits_year"], r["authors"]
            fixes, commits, where = r["fixes"], r["commits"], ""
        fx = "" if fixes is None else f"{fixes} of {commits}"
        print(f"| [{label}]({link}){where} | {n(lines)} | {n(tests)} | {lic} | {last} | {n(year)} | "
              f"{n(authors)} | {fx} | {ci} | {r['notice']} | {n(r['downloads'])} |")


if __name__ == "__main__":
    main()
