#!/usr/bin/env python3
"""Prints the reliability table of the named projects: tests, bug history and upkeep.

    python3 research/scripts/reliability.py /tmp/rc/repos Janitor=howmanysmall/Janitor \\
        Maid=Quenty/NevermoreEngine:src/maid Trove=Sleitnick/RbxUtil:modules/trove @rbxts/better-maid

A whole repository is read from research/out/census.json (census.py); one found for pains 41 to 67
(research/pains/new/projects.tsv), which the census does not list, is read from its clone the same
way, its vendored folders left out. `repo:path` reads only that
folder or file of the repository's clone (several, split by commas), for a library that lives in a monorepo: its lines and test lines,
its commits, its bug fixes (a commit touching the folder whose first line says it fixes something,
by research/pains/pains.py's FIX, as fixes.py counts them), its last commit and its authors.
A folder with its own license file shows that license. `Label=` names the row. An npm package with no repository shows its newest version and its date.

`--any-language` first: a tool is counted in the language most of its code is in (Rust,
TypeScript, Go, C#, Luau...), not in Luau alone, and the table gains a Language column. Its Tests
column then counts tests, not lines (any_language below).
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
from census import CI_TEST, NOTICE, license_file, npm_downloads  # noqa: E402

NOT_FIX = re.compile(r'^\s*(v?\d+\.\d+(\.\d+)?\b|release\b|bump\b|version\b|merge\b|revert\b|"?revert)', re.I)
TEST = re.compile(r"spec|test|bench", re.I)
YEAR_AGO = "2025-12-14"


def git(repo, *args):
    return subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True).stdout


def folder(clones, name, path, skip=(".git", "node_modules")):
    repo = os.path.join(clones, name.replace("/", "_"))
    lines = tests = 0
    paths = path.split(",")
    found = []
    for p in paths:
        top = os.path.join(repo, p)
        if os.path.isfile(top):
            found.append(top)
        for base, dirs, files in os.walk(top):
            dirs[:] = [d for d in dirs if d.lower() not in skip]
            found += [os.path.join(base, f) for f in files]
    for full in found:
        if full.endswith((".lua", ".luau", ".ts", ".tsx")) and not full.endswith(".d.ts"):
            n = sum(1 for line in open(full, encoding="utf-8", errors="replace")
                    if line.strip() and not line.strip().startswith(("--", "//")))
            if TEST.search(os.path.relpath(full, repo)):
                tests += n
            else:
                lines += n
    log = git(repo, "log", "--no-merges", "--format=%H%x09%cs%x09%aE%x09%s", "--", *paths).splitlines()
    fixes = sum(1 for l in log if FIX.search(l.split("\t", 3)[3]) and not NOT_FIX.search(l.split("\t", 3)[3]))
    year = sum(1 for l in log if l.split("\t")[1] >= YEAR_AGO)
    authors = len({l.split("\t")[2] for l in log})
    last = log[0].split("\t")[1] if log else ""
    return lines, tests, last, year, authors, fixes, len(log)


LANGUAGES = {".rs": "Rust", ".ts": "TypeScript", ".tsx": "TypeScript", ".go": "Go", ".zig": "Zig",
             ".cpp": "C++", ".hpp": "C++", ".cc": "C++", ".h": "C++", ".c": "C", ".cs": "C#", ".lua": "Luau",
             ".luau": "Luau", ".js": "JavaScript", ".py": "Python"}
VENDORED = {".git", "node_modules", "vendor", "vendored", "extern", "external", "third_party", "thirdparty", "target", "packages", "dist", "out", "build", "_index", "devpackages", ".pnpm"}
TEST_PATH = re.compile(r"(^|/)(tests?|specs?|__tests__|fixtures|testez)(/|$)|\.(spec|test)\.", re.I)


TEST_MARK = {
    "Rust": re.compile(r"#\[(\w+::)?test\b"),
    "Go": re.compile(r"^func (Test|Fuzz)\w*\(", re.M),
    "C#": re.compile(r"\[(Fact|Theory|Test|TestMethod|TestCase)\b"),
}
TEST_CALL = re.compile(r"(^|[^\w.:])(it|test|bench)\s*\(\s*[\"'`]", re.M)


def any_language(clones, name):
    """The language most of a repository's code is in, its lines of code in it (without blank
    lines, comment lines and vendored folders), and its tests in any language: test functions in Rust, Go and
    C#, wherever they are; `it(`, `test(` and `bench(` calls in files under a test path elsewhere."""
    repo = os.path.join(clones, name.replace("/", "_"))
    code, tests = {}, {}
    for base, dirs, files in os.walk(repo):
        dirs[:] = [d for d in dirs if d.lower() not in VENDORED]
        for f in files:
            lang = LANGUAGES.get(os.path.splitext(f)[1])
            if not lang or f.endswith(".d.ts"):
                continue
            full = os.path.join(base, f)
            text = open(full, encoding="utf-8", errors="replace").read()
            in_tests = TEST_PATH.search(os.path.relpath(full, repo))
            if lang in TEST_MARK:
                tests[lang] = tests.get(lang, 0) + len(TEST_MARK[lang].findall(text))
            elif in_tests:
                tests[lang] = tests.get(lang, 0) + len(TEST_CALL.findall(text))
            if not in_tests:
                code[lang] = code.get(lang, 0) + sum(
                    1 for line in text.splitlines()
                    if line.strip() and not line.strip().startswith(("--", "//", "#", "/*", "*")))
    if not code:
        return "", 0, sum(tests.values())
    lang = max(code, key=code.get)
    return lang, code[lang], sum(tests.values())


def from_clone(clones, name):
    """A project of pains 41 to 67, read from its clone: what the census keeps, but its lines."""
    new = os.path.join(RESEARCH, "pains", "new", "projects.tsv")
    listed = {line.split("\t")[0].lower() for line in open(new, encoding="utf-8")}
    repo = os.path.join(clones, name.replace("/", "_"))
    if name.replace("/", "_").lower() not in listed or not os.path.isdir(repo):
        return None
    ci = None
    wf = os.path.join(repo, ".github", "workflows")
    if os.path.isdir(wf):
        ci = any(CI_TEST.search(open(os.path.join(wf, f), encoding="utf-8", errors="replace").read())
                 for f in os.listdir(wf) if os.path.isfile(os.path.join(wf, f)))
    found = sorted(f for f in os.listdir(repo) if re.match(r"LICEN[CS]E", f, re.I))
    notice = ""
    for f in ("README.md", "readme.md", "README.markdown"):
        if os.path.exists(os.path.join(repo, f)):
            m = NOTICE.search(open(os.path.join(repo, f), encoding="utf-8", errors="replace").read()[:1500])
            notice = m.group(0).lower() if m else ""
            break
    lic = license_file(repo, found[0]) if found else ""
    for manifest, pattern in (("package.json", r'"license"\s*:\s*"([^"]+)"'), ("wally.toml", r'^license\s*=\s*"([^"]+)"')):
        path = os.path.join(repo, manifest)
        m = not lic and os.path.exists(path) and re.search(pattern, open(path, encoding="utf-8").read(), re.M)
        if m:
            lic = f"{m.group(1)} ({manifest})"
    head = git(repo, "rev-parse", "HEAD").strip()
    downloads = npm_downloads().get(name.replace("/", "_").lower(), {}).get("downloads")
    return {"name": name, "link": f"https://github.com/{name}", "source": "repository", "lines": None,
            "license": lic or "none", "head": head, "ci": ci,
            "notice": notice, "downloads": downloads}


def main():
    args = sys.argv[1:]
    languages = "--any-language" in args
    clones, *specs = [a for a in args if a != "--any-language"]
    rows = {r["name"].lower(): r for r in json.load(open(os.path.join(RESEARCH, "out", "census.json")))}
    lang_head, lang_rule = ("Language | ", "---|") if languages else ("", "")
    print(f"| Library | {lang_head}Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |")
    print(f"|---|{lang_rule}---|---|---|---|---|---|---|---|---|---|")
    for spec in specs:
        label, _, target = spec.rpartition("=") if "=" in spec else ("", "", spec)
        name, _, path = target.partition(":")
        r = rows.get(name.lower()) or from_clone(clones, name)
        if not r:
            sys.exit(f"{name} is not in the census, nor in research/pains/new/projects.tsv")
        label = label or r["name"]
        n = lambda x: "" if x is None else f"{x:,}"
        if r["source"] == "npm":
            print(f"| [{label}]({r['link']}) | {'| ' if languages else ''}npm only | | | {r['last']} ({r['head']}) | | | | | {r['notice']} | {n(r['downloads'])} |")
            continue
        ci = "yes" if r["ci"] else "no" if r["ci"] is False else "none"
        link = r["link"] + (f"/tree/{r['head']}/{path.split(',')[0]}" if path else "")
        lic = r["license"]
        if path:
            lines, tests, last, year, authors, fixes, commits = folder(clones, r["name"], path)
            where = f" (`{path}`)"
            repo = os.path.join(clones, r["name"].replace("/", "_"))
            own = sorted(glob.glob(os.path.join(repo, path.split(",")[0], "LICEN[CS]E*")))
            if own:
                lic = license_file(repo, os.path.relpath(own[0], repo)) + f" (the folder's own)"
        elif r.get("lines") is None:
            lines, tests, last, year, authors, fixes, commits = folder(clones, r["name"], ".", VENDORED)
            where = ""
        else:
            lines, tests, last, year, authors = r["lines"], r["tests"], r["last"], r["commits_year"], r["authors"]
            fixes, commits, where = r["fixes"], r["commits"], ""
        lang = ""
        if languages:
            lang, lines, tests = any_language(clones, r["name"])
            lang = f"{lang or 'none'} | "
        fx = "" if fixes is None else f"{fixes} of {commits}"
        print(f"| [{label}]({link}){where} | {lang}{n(lines)} | {n(tests)} | {lic} | {last} | {n(year)} | "
              f"{n(authors)} | {fx} | {ci} | {r['notice']} | {n(r['downloads'])} |")


if __name__ == "__main__":
    main()
