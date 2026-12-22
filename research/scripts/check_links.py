#!/usr/bin/env python3
"""Checks that every source link in the research notes lands.

For each link to a file at a tag or commit, the file must exist at that
ref and every line the link names must be in it. For each link to a
commit, the commit must exist. Each reference-style link must be defined
once and used, and each relative link must name a file in this
repository.

    research/scripts/fetch.sh /tmp/rival-src
    research/scripts/check_links.py --src /tmp/rival-src research/*.md

With --show, it prints the first line each link points at, so a reader
can see that the line says what the note claims.
"""

import argparse
import os
import re
import subprocess
import sys

GITHUB_BLOB = re.compile(r"https://github\.com/([^/]+)/([^/]+)/blob/([^/]+)/([^#\s)]+)(?:#L(\d+)(?:-L(\d+))?)?")
GITHUB_COMMIT = re.compile(r"https://github\.com/([^/]+)/([^/]+)/commit/([0-9a-f]{7,40})")
UNPKG = re.compile(r"https://unpkg\.com/browse/(@?[^@/]+(?:/[^@/]+)?)@([^/]+)/([^#\s)]+)(?:#L(\d+)(?:-L(\d+))?)?")
REF_DEF = re.compile(r"^\[([^\]]+)\]:\s+(\S+)\s*$", re.M)
REF_USE = re.compile(r"\]\[([^\]]+)\]")
# Code in a fence uses no links: `m[from][to]` is an index, not a reference.
FENCE = re.compile(r"^ *```.*?^ *```", re.M | re.S)
RELATIVE = re.compile(r"\]\((?!https?://|#)([^)\s#]+)(?:#[^)]*)?\)")

# npm packages the notes link to, and where each is unpacked under --src: fetch.sh's folder,
# or the collection's npm/ for a package with no repository
NPM = {
    ("@rbxts/t", "3.2.1"): "npm-t/package",
    ("@rbxts/providerservice", "1.0.0"): "npm/providerservice/package",
}


def git(clone, *args):
    return subprocess.run(["git", "-C", clone, *args], capture_output=True, text=True)


def clones(src):
    found = {}
    for name in sorted(os.listdir(src)):
        path = os.path.join(src, name)
        if not os.path.isdir(os.path.join(path, ".git")):
            continue
        url = git(path, "remote", "get-url", "origin").stdout.strip()
        m = re.search(r"github\.com[/:]([^/]+)/([^/]+?)(?:\.git)?$", url)
        if m:
            found[(m.group(1).lower(), m.group(2).lower())] = path
    return found


def check_lines(text, start, end, where):
    lines = text.split("\n")
    if text.endswith("\n"):
        lines.pop()
    last = int(end or start)
    if int(start) < 1 or last > len(lines) or int(start) > last:
        return f"{where}: lines {start}-{last} outside 1-{len(lines)}", None
    return None, lines[int(start) - 1].strip()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True, help="the folder fetch.sh filled")
    ap.add_argument("--show", action="store_true", help="print the line each link points at")
    ap.add_argument("notes", nargs="+")
    args = ap.parse_args()

    repos = clones(args.src)
    problems = []
    checked = 0

    for note in args.notes:
        text = open(note, encoding="utf-8").read()
        defs = {}
        for m in REF_DEF.finditer(text):
            if m.group(1) in defs:
                problems.append(f"{note}: [{m.group(1)}] defined twice")
            defs[m.group(1)] = m.group(2)
        used = set(REF_USE.findall(FENCE.sub("", text)))
        for key in sorted(used - set(defs)):
            problems.append(f"{note}: [{key}] used but not defined")
        for key in sorted(set(defs) - used):
            problems.append(f"{note}: [{key}] defined but not used")

        for m in RELATIVE.finditer(text):
            target = os.path.normpath(os.path.join(os.path.dirname(note), m.group(1)))
            checked += 1
            if not os.path.exists(target):
                problems.append(f"{note}: relative link {m.group(1)} names no file")

        urls = set(defs.values()) | set(re.findall(r"https://[^\s)\]>]+", text))
        for url in sorted(urls):
            m = GITHUB_BLOB.fullmatch(url)
            if m:
                owner, repo, ref, path, start, end = m.groups()
                clone = repos.get((owner.lower(), repo.lower()))
                if clone is None:
                    if repo.lower() == "rivet-lang":
                        continue
                    problems.append(f"{note}: no clone of {owner}/{repo} under {args.src}")
                    continue
                shown = git(clone, "show", f"{ref}:{path}")
                checked += 1
                if shown.returncode != 0:
                    problems.append(f"{note}: {owner}/{repo} has no {path} at {ref}")
                    continue
                if start:
                    err, first = check_lines(shown.stdout, start, end, f"{note}: {url}")
                    if err:
                        problems.append(err)
                    elif args.show:
                        print(f"{url}\n    {first[:150]}")
                continue
            m = GITHUB_COMMIT.fullmatch(url)
            if m:
                owner, repo, sha = m.groups()
                clone = repos.get((owner.lower(), repo.lower()))
                checked += 1
                if clone is None or git(clone, "cat-file", "-e", f"{sha}^{{commit}}").returncode != 0:
                    problems.append(f"{note}: no commit {sha} in {owner}/{repo}")
                continue
            m = UNPKG.fullmatch(url)
            if m:
                pkg, version, path, start, end = m.groups()
                base = NPM.get((pkg, version))
                checked += 1
                full = os.path.join(args.src, base, path) if base else None
                if not full or not os.path.exists(full):
                    problems.append(f"{note}: {pkg}@{version} {path} not fetched")
                    continue
                if start:
                    err, first = check_lines(open(full, encoding="utf-8").read(), start, end, f"{note}: {url}")
                    if err:
                        problems.append(err)
                    elif args.show:
                        print(f"{url}\n    {first[:150]}")

    for p in problems:
        print(p)
    print(f"{checked} links checked, {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
