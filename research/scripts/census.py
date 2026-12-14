#!/usr/bin/env python3
"""Every project in the collection that answers one of plan.md's 40 pains, with how reliable each is.

    python3 research/scripts/census.py /tmp/rc/repos      # the clones from research/pains/clone.sh

Reads research/census.tsv (which pains each project answers, sorted by hand from its README and
code), research/pains/kinds.tsv (kind, language, lines), research/pains/out/code.json (license,
commit, test lines), research/pains/out/fixes.json (commits and bug fixes), the clones (last commit,
authors, CI, a notice that it is archived or unmaintained), carried/research/real-code/scanned-npm.md
(npm downloads a month) and research/out/npm-packages.json (npm packages with no repository).
Writes research/census.md and research/out/census.json.
"""
import csv
import json
import os
import re
import subprocess
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
RESEARCH = os.path.dirname(HERE)
ROOT = os.path.dirname(RESEARCH)
PAINS = os.path.join(RESEARCH, "pains")
SCAN = os.path.join(ROOT, "carried", "research", "real-code")
TODAY = "2026-12-14"
YEAR_AGO = "2025-12-14"

NAMES = {
    1: "Unexpected nil", 2: "Typo reads nil or makes a global", 3: "Types optional and unchecked at run time",
    4: "No real enums or cases with data", 5: "Objects are metatable boilerplate", 6: "One table type; #t lies",
    7: "One number type", 8: "Errors are plain text", 9: "Local and register limits", 10: "Generic code is awkward",
    11: "Remote handlers check what the client sends by hand", 12: "Remote names are strings",
    13: "Packing data into buffers by hand", 14: "Server and client code mix", 15: "Shared code is duplicated",
    16: "Rate limits and anti-exploit checks again in every game", 17: "A call waits and the world changes",
    18: "Connections, threads and parts leak", 19: "WaitForChild waits forever; FindFirstChild chains",
    20: "An error in a spawned thread is lost", 21: "Data stores need retries, budgets and session locks",
    22: "Changing a save's shape breaks old saves", 23: "Vector3, CFrame and Instances can't be saved",
    24: "require paths and load order by hand; frameworks", 25: "Circular requires", 26: "Attributes, names and tags are untyped strings",
    27: "Renaming in a big codebase is risky", 28: "Testing means opening Studio", 29: "Multiplayer bugs are hard to reproduce",
    30: "Tooling is a kit put together by hand", 31: "No good runtime off Roblox", 32: "No official language server",
    33: "No official sync tool that fits", 34: "No official package manager", 35: "No official build, test or CI command",
    36: "Fast code means awkward rewrites", 37: "Native code is opted into by hand", 38: "Many small tables mean collector pauses",
    39: "Slow code is invisible until profiled", 40: "Interface code by hand; the screen kept in step by hand",
}
NOTICE = re.compile(r"no longer (being )?(maintained|supported|updated|recommended)|\bunmaintained\b|\barchived\b|\bdeprecated\b|\bdiscontinued\b|not maintained", re.I)
CI_TEST = re.compile(r"\b(test|tests|testez|jest|lune run|lute|run-in-roblox|spec)\b", re.I)


def git(repo, *args):
    return subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True).stdout.strip()


def npm_downloads():
    """Downloads a month and package names, per repository and per package, from scanned-npm.md."""
    by = {}
    for line in open(os.path.join(SCAN, "scanned-npm.md"), encoding="utf-8"):
        if not line.startswith("| ["):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        m = re.match(r"\[([^\]]+)\]", cells[0])
        if not m or len(cells) < 20:
            continue
        name = m.group(1)
        key = name if name.startswith("@") else name.replace("/", "_")
        by[key.lower()] = {"downloads": int(cells[18].replace(",", "") or 0), "packages": cells[17]}
    return by


def licenses():
    """The license each scanned table names, per repository, from carried/research/real-code."""
    by = {}
    for table in ("scanned.md", "scanned-discord.md", "scanned-npm.md"):
        for line in open(os.path.join(SCAN, table), encoding="utf-8"):
            m = re.match(r"\| \[([^\]]+)\]\(https://github.com/[^)]+\) \| [^|]* \| ([^|]*) \|", line)
            if m:
                by[m.group(1).replace("/", "_").lower()] = m.group(2).strip()
    return by


def license_file(repo, filename):
    """Names the license in a clone's license file, for repositories the scan tables leave out."""
    if not filename:
        return "none found"
    try:
        text = open(os.path.join(repo, filename), encoding="utf-8", errors="replace").read()[:3000]
    except OSError:
        return "none found"
    for pattern, name in ((r"MIT License|Permission is hereby granted, free of charge", "MIT"), (r"Apache License", "Apache-2.0"),
                          (r"Mozilla Public License", "MPL-2.0"), (r"GNU GENERAL PUBLIC", "GPL"), (r"GNU LESSER", "LGPL"),
                          (r"BSD", "BSD"), (r"zlib", "zlib"), (r"ISC License|Permission to use, copy, modify, and/or distribute", "ISC"),
                          (r"unlicense|public domain", "Unlicense")):
        if re.search(pattern, text, re.I):
            return name
    return "other"


def readme_line(text):
    text = re.sub(r"\s+", " ", text or "").strip()
    return text[:110] + ("…" if len(text) > 110 else "")


def main():
    clones = sys.argv[1] if len(sys.argv) > 1 else "/tmp/rc/repos"
    kinds = {r["repository"]: r for r in csv.DictReader(open(os.path.join(PAINS, "kinds.tsv"), encoding="utf-8"), delimiter="\t")}
    code = json.load(open(os.path.join(PAINS, "out", "code.json")))
    fixes = json.load(open(os.path.join(PAINS, "out", "fixes.json")))
    npm = json.load(open(os.path.join(RESEARCH, "out", "npm-packages.json")))
    downloads = npm_downloads()
    license_of = licenses()
    census = list(csv.DictReader(open(os.path.join(RESEARCH, "census.tsv"), encoding="utf-8"), delimiter="\t"))

    rows = []
    for c in census:
        name = c["project"]
        pains = c["pains"].split(",")
        if name.startswith("@"):
            info = npm[name]
            dl = downloads.get(name.lower(), {})
            rows.append({
                "name": name, "link": f"https://www.npmjs.com/package/{name}", "pains": pains,
                "source": "npm", "kind": "library", "language": "roblox-ts", "lines": None, "tests": None,
                "license": "", "head": info.get("latest") or "", "last": (info.get("modified") or "")[:10],
                "commits_year": None, "authors": None, "commits": None, "fixes": None, "ci": None,
                "notice": "deprecated on npm" if info.get("deprecated") else "",
                "downloads": dl.get("downloads"), "what": readme_line(info.get("desc")),
            })
            continue
        k = kinds[name]
        cj = code[name]
        fj = fixes.get(name, {})
        repo = os.path.join(clones, name)
        last = git(repo, "log", "-1", "--format=%cs")
        authors = len(set(git(repo, "log", "--format=%aE").splitlines()))
        commits_year = len(git(repo, "log", f"--since={YEAR_AGO}", "--format=%H").splitlines())
        ci = None
        wf = os.path.join(repo, ".github", "workflows")
        if os.path.isdir(wf):
            ci = False
            for f in os.listdir(wf):
                try:
                    if CI_TEST.search(open(os.path.join(wf, f), encoding="utf-8", errors="replace").read()):
                        ci = True
                except IsADirectoryError:
                    pass
        notice = ""
        for f in ("README.md", "readme.md", "README.markdown"):
            p = os.path.join(repo, f)
            if os.path.exists(p):
                head = open(p, encoding="utf-8", errors="replace").read()[:1500]
                m = NOTICE.search(head)
                if m:
                    notice = m.group(0).lower()
                break
        owner, _, rest = name.partition("_")
        lines = cj["luau"] + cj["ts"]
        tests = cj["luau_test"] + cj["ts_test"]
        dl = downloads.get(name.lower(), {})
        rows.append({
            "name": f"{owner}/{rest}", "link": f"https://github.com/{owner}/{rest}", "pains": pains,
            "source": "repository", "kind": k["kind"], "language": "roblox-ts" if k["language"] == "rbxts" else k["language"],
            "lines": lines, "tests": tests, "license": license_of.get(name.lower()) or license_file(repo, cj.get("license")), "head": cj["head"][:10], "last": last,
            "commits_year": commits_year, "authors": authors, "commits": fj.get("commits"), "fixes": fj.get("fixes"),
            "ci": ci, "notice": notice, "downloads": dl.get("downloads"), "what": readme_line(k["readme"]),
        })

    json.dump(rows, open(os.path.join(RESEARCH, "out", "census.json"), "w"), indent=1)

    ranking = json.load(open(os.path.join(PAINS, "out", "ranking.json")))
    order = [int(p) for p in ranking["overall"]]
    by_pain = defaultdict(list)
    for r in rows:
        for p in r["pains"]:
            by_pain[p].append(r)

    out = []
    w = out.append
    w("# Every project in the collection that answers a pain\n")
    w(f"Written by `research/scripts/census.py` on {TODAY}. Each of the 1,046 cloned repositories and 353 npm packages with no repository "
      "(research/pains/README.md, \"What was counted\") was read for what it is for, from its README, its manifest and, where those said "
      "too little, its code. A project is listed under a pain when answering that pain is what it is for, or one of the things it is for: "
      "a cleanup bag answers pain 18, a library that only uses one does not. The sorting is in [census.tsv](census.tsv), by hand; "
      f"{len(rows)} projects answer at least one pain. The comparisons of design, speed and reliability are in the notes named in "
      "[README.md](README.md).\n")
    w("Columns: **lines** of code and of tests (Luau and TypeScript, tests in paths with `spec`, `test` or `bench`); **last** commit; "
      "**year**, commits in the year before 2026-12-14; **authors**; **fixes**, bug-fix commits of all commits (research/pains, "
      "\"How each number is made\"); **CI**, whether a GitHub workflow runs tests (yes), runs only other checks (no), or there is none (—); "
      "**notice**, the README or npm saying it is archived, deprecated or unmaintained; **npm**, downloads a month on 2026-12-13. "
      "An npm package with no repository has its newest version and publish date instead.\n")
    names = {**NAMES, "lang": "Languages that compile to Luau"}
    for p in [str(x) for x in order] + ["lang"]:
        if p not in by_pain:
            continue
        lst = sorted(by_pain[p], key=lambda r: (-(r["downloads"] or 0), -(r["lines"] or 0), r["name"].lower()))
        title = f"{p}. {names[int(p)]}" if p.isdigit() else names[p]
        w(f"\n## {title}\n\n{len(lst)} projects.\n")
        w("| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |")
        w("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
        for r in lst:
            def n(x):
                return "" if x is None else f"{x:,}"
            ci = "" if r["source"] == "npm" else ("yes" if r["ci"] else "no" if r["ci"] is False else "—")
            fx = "" if r["fixes"] is None else f"{r['fixes']} of {r['commits']}"
            last = r["last"] if r["source"] == "repository" else f"{r['last']} ({r['head']})"
            what = r["what"].replace("|", "/")
            w(f"| [{r['name']}]({r['link']}) | {r['kind']} | {n(r['lines'])} | {n(r['tests'])} | {r['license'].replace('|', '/')} | {last} | "
              f"{n(r['commits_year'])} | {n(r['authors'])} | {fx} | {ci} | {r['notice']} | {n(r['downloads'])} | {what} |")
    missing = [str(p) for p in NAMES if str(p) not in by_pain]
    w(f"\n## No project answers\n\nPains {', '.join(missing)}: no project in the collection is for any of them.\n")
    open(os.path.join(RESEARCH, "census.md"), "w", encoding="utf-8").write("\n".join(out))
    print(f"{len(rows)} projects; pains with none: {', '.join(missing)}")


if __name__ == "__main__":
    main()
