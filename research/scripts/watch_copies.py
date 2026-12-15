#!/usr/bin/env python3
"""Copies of Roblox's API that projects in the collection keep in their repository, and how old each is (pain 67).

    python3 research/scripts/watch_copies.py /tmp/rc/repos 2026-12-15

Two kinds: selene's Roblox standard library (`roblox.toml`, `roblox.yml`), which selene's linter checks
code against, and luau-lsp's type definitions (`globalTypes*.d.luau`). A copy checks code against the
Roblox of the day it was written, until someone writes it again. The age is from the newest commit
that touched any copy in the project, to the date given.
"""
import datetime
import os
import statistics
import subprocess
import sys

SKIP = {"node_modules", ".git", "Packages", "_Index", "vendor", "extern"}
# Where the copies come from, not copies.
SOURCES = {"JohnnyMorganz_luau-lsp", "Kampfkarren_selene"}


def kind(name):
    if name in ("roblox.toml", "roblox.yml", "roblox.yaml"):
        return "selene's Roblox standard library"
    if name.startswith("globalTypes") and name.endswith((".d.luau", ".d.lua")):
        return "luau-lsp's Roblox types"
    return None


def main():
    clones, today = sys.argv[1], datetime.date.fromisoformat(sys.argv[2])
    newest = {}
    for project in sorted(os.listdir(clones)):
        root = os.path.join(clones, project)
        if project in SOURCES or not os.path.isdir(os.path.join(root, ".git")):
            continue
        for base, dirs, files in os.walk(root):
            dirs[:] = [d for d in dirs if d not in SKIP]
            for f in files:
                k = kind(f)
                if not k:
                    continue
                rel = os.path.relpath(os.path.join(base, f), root)
                day = subprocess.run(["git", "-C", root, "log", "-1", "--format=%cs", "--", rel],
                                     capture_output=True, text=True).stdout.strip()
                if day:
                    key = (k, project)
                    newest[key] = max(newest.get(key, ""), day)
    print("| Copy | Projects | Median age | Oldest | Newest | Written in the last 30 days |")
    print("|---|---|---|---|---|---|")
    for k in ("selene's Roblox standard library", "luau-lsp's Roblox types"):
        ages = sorted((today - datetime.date.fromisoformat(d)).days for (kk, _), d in newest.items() if kk == k)
        print(f"| {k} | {len(ages)} | {statistics.median(ages):,.0f} days | {max(ages):,} days | {min(ages):,} days | "
              f"{sum(1 for a in ages if a <= 30)} |")
    for (k, project), d in sorted(newest.items(), key=lambda kv: kv[1]):
        if k == "luau-lsp's Roblox types":
            print(f"  {project}: {d}", file=sys.stderr)


if __name__ == "__main__":
    main()
