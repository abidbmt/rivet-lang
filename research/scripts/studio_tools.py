#!/usr/bin/env python3
"""Projects in the collection that run game code somewhere closer to a live server than Studio's Play
(pain 56, research/studio-and-live.md).

    python3 research/scripts/studio_tools.py /tmp/rc/repos > research/out/studio-tools.tsv

For each project, the calls that do it, counted in its own code (not in type definitions, API dumps or
lists of class names, which name every class):

    studio test    StudioTestService's methods: a plugin starts Play, Run or a test with several
                   clients, adds players, reads the test's arguments, ends it
    lag            NetworkSettings' simulated delay, jitter, loss and replication lag, named in a file
                   that names NetworkSettings. A candidate only: copies of Roblox's API name them too,
                   so each was read by hand (research/studio-and-live.md says which set them)
    cloud task     Open Cloud's Luau execution tasks: code run on a server of a published place
    run-in-roblox  the run-in-roblox tool, which opens Studio and runs a script in it

A row a project and kind, with the count and the methods seen, then totals: projects per kind.
Roblox's creator-docs is left out: its code samples are documentation, not a tool. So are generated
bindings (a `Generated` folder), which name every member. Studio's device and player emulators and
VirtualUser are not counted: in Roblox 0.751 no plugin or game script may call them
(RobloxScriptSecurity and LocalUserSecurity).
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
SKIP_DIR = re.compile(r"^(\.git|node_modules|_Index|Packages|\.lune|\.lpm|target|dist|Generated|[Vv]endor)$")
SKIP_PROJECT = {"Roblox_creator-docs"}
CODE = re.compile(r"\.(luau?|tsx?|js|mjs|rs|py|go|cs|sh|ya?ml)$", re.I)
SKIP_FILE = re.compile(r"\.d\.ts$|\.d\.luau$|globalTypes|api[-_]?dump|API-Dump|ReflectionMetadata|classes?\.(lua|json)", re.I)

KINDS = [
    ("studio test", re.compile(
        r"\b(ExecuteMultiplayerTestAsync|ExecutePlayModeAsync|ExecuteRunModeAsync|AddPlayers|GetTestArgs|"
        r"CanLeaveTest|LeaveTest|EndTest)\s*\(")),
    ("lag", re.compile(r"\b(IncomingReplicationLag|(?:In|Out)boundNetwork(?:JitterMs|LossPercent|MinDelayMs))\b")),
    ("cloud task", re.compile(r"luau-execution-session-tasks|luau-execution-sessions|LuauExecutionSessionTask")),
    ("run-in-roblox", re.compile(r"run-in-roblox\s+(run\b|--place|--script)|run_in_roblox\s*\(")),
]
# StudioTestService's EndTest and LeaveTest share their names with other things, so a file counts
# for "studio test" only if it names the service too; a file counts for "lag" only if it names
# NetworkSettings, and each setting it names is counted, since tools set them by name from a table.
NEEDS = {
    "studio test": re.compile(r"StudioTestService"),
    "lag": re.compile(r"GetService\(\s*[\"']NetworkSettings|settings\(\)\.Network|NETWORK_SERVICE|NetworkSettings\b"),
}


def projects(root):
    for name in sorted(os.listdir(root)):
        if name == "npm":
            npm = os.path.join(root, name)
            for pkg in sorted(os.listdir(npm)):
                yield f"npm/{pkg}", os.path.join(npm, pkg)
        elif os.path.isdir(os.path.join(root, name)) and name not in SKIP_PROJECT:
            yield name, os.path.join(root, name)


def files(path):
    for base, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if not SKIP_DIR.match(d)]
        for f in names:
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def main():
    totals = collections.Counter()
    print("project\tkind\tcalls\twhat")
    for name, path in projects(REPOS):
        found = collections.defaultdict(collections.Counter)
        for f in files(path):
            try:
                text = open(f, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if len(text) > 2_000_000:
                continue
            for kind, pattern in KINDS:
                if kind in NEEDS and not NEEDS[kind].search(text):
                    continue
                for m in pattern.finditer(text):
                    what = m.group(m.lastindex) if m.lastindex else m.group(0)
                    found[kind][what] += 1
        for kind, _ in KINDS:
            if found[kind]:
                calls = sum(found[kind].values())
                what = ", ".join(f"{k} {v}" for k, v in found[kind].most_common())
                print(f"{name}\t{kind}\t{calls}\t{what}")
                totals[kind] += 1
    for kind, _ in KINDS:
        print(f"*\t{kind}\t{totals[kind]} projects\t")


main()
