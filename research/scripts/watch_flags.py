#!/usr/bin/env python3
"""Roblox's user flags that the collection's copies of Roblox scripts ask, and what Roblox says of them now (pain 67).

    python3 research/scripts/watch_flags.py probe /tmp/rc/repos > research/bench/watch-flags.luau
    python3 tools/roblox-run.py research/bench/watch-flags.luau > research/bench/watch-flags.out
    python3 research/scripts/watch_flags.py table /tmp/rc/repos research/bench/watch-flags.out

A copy of Roblox's PlayerModule or Animate script asks `UserSettings():IsUserFeatureEnabled("User...")`
(or through `FlagUtil.getUserFlag`, `GetFlag`), in a pcall, and takes the old path when the call
fails. Roblox removes a flag once its change is out for everyone; then the call raises "does not
exist", and the copy takes the old path again. `probe` writes a Luau file that asks a server for
every name; `table` reads its answers back, per project.
"""
import os
import re
import sys

ASK = re.compile(r'(?:IsUserFeatureEnabled|SafeIsUserFeatureEnabled|getUserFlag|GetFlag)\("(User\w+)"\)')
SKIP_DIRS = {"node_modules", ".git", "Packages", "_Index"}
# Vendored copies of one project in another, and Roblox's own engine stand-in, which names flags to emulate them.
SKIP_PROJECTS = {"Anime-Vanguards_roblox-engine-emulator", "npm"}


def asks(clones):
    found = {}
    for project in sorted(os.listdir(clones)):
        if project in SKIP_PROJECTS:
            continue
        for base, dirs, files in os.walk(os.path.join(clones, project)):
            dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
            for f in files:
                if not f.endswith((".lua", ".luau", ".rbxmx", ".ts")) or f.endswith(".d.ts"):
                    continue
                for line in open(os.path.join(base, f), encoding="utf-8", errors="replace"):
                    if line.lstrip().startswith("--"):
                        continue
                    for name in ASK.findall(line):
                        found.setdefault(project, set()).add(name)
    return found


def main():
    mode, clones = sys.argv[1], sys.argv[2]
    found = asks(clones)
    names = sorted({n for ns in found.values() for n in ns})
    if mode == "probe":
        print("-- Pain 67: what Roblox says now of each user flag the collection's copies of Roblox scripts ask.")
        print("-- Written by research/scripts/watch_flags.py; run with tools/roblox-run.py.")
        print("print(`Roblox {version()}`)")
        print("for _, name in {")
        for n in names:
            print(f'\t"{n}",')
        print("} do")
        print("\tlocal ok, value = pcall(function()")
        print("\t\treturn UserSettings():IsUserFeatureEnabled(name)")
        print("\tend)")
        print('\tprint(`flag | {name} | {if ok then tostring(value) else "gone"}`)')
        print("end")
        return
    said = {}
    version = "?"
    for line in open(sys.argv[3], encoding="utf-8"):
        if line.startswith("Roblox "):
            version = line.split()[1]
        parts = [p.strip() for p in line.split("|")]
        if len(parts) == 3 and parts[0] == "flag":
            said[parts[1]] = parts[2]
    print(f"On Roblox {version}: {len(names)} names; "
          f"{sum(1 for n in names if said.get(n) == 'true')} on, {sum(1 for n in names if said.get(n) == 'false')} off, "
          f"{sum(1 for n in names if said.get(n) == 'gone')} gone.")
    print()
    print("| Project | Flags asked | On | Off | Gone, so the old path runs |")
    print("|---|---|---|---|---|")
    for project, ns in sorted(found.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        on = sum(1 for n in ns if said.get(n) == "true")
        off = sum(1 for n in ns if said.get(n) == "false")
        gone = sorted(n for n in ns if said.get(n) == "gone")
        print(f"| {project.replace('_', '/', 1)} | {len(ns)} | {on} | {off} | {len(gone)}: {', '.join(gone) or '-'} |")


if __name__ == "__main__":
    main()
