#!/usr/bin/env python3
"""How long each tool in the collection takes to follow a new Roblox version (pain 67).

    python3 research/scripts/watch_lag.py DeployHistory.txt HIST [ANVIL]

DeployHistory.txt is Roblox's list of uploaded builds (https://setup.rbxcdn.com/DeployHistory.txt).
Its times carry no zone; they are read as US Pacific time, which puts the community tracker's commit
of the same build 35 to 90 minutes after the upload for 0.747, 0.749, 0.750 and 0.751.

HIST holds bare clones, made with `git clone --bare --filter=blob:none`:
    MaximumADHD_Roblox-Client-Tracker.git  (branch roblox; --filter=tree:0 is enough)
    Roblox_creator-docs.git                (--shallow-since=2026-09-01 is enough)
    JohnnyMorganz_luau-lsp.git, roblox-ts_types.git, 0hirume_tree-sitter-luau.git
ANVIL is this repository, for compiler/roblox/api.txt.

For each weekly version (0.742 to 0.751), the start is its first upload, Studio or player. A tool
that names the version it holds (the tracker's commit subjects, creator-docs' STUDIO_VERSION,
Anvil's api.txt header) is timed to the first commit holding that version. A tool that copies from
another (luau-lsp and roblox-ts/types from the tracker, tree-sitter-luau from creator-docs) is
timed to its first update commit after its source held the version, since it cannot hold it
before. Prints a row per version and a summary per tool, in hours.
"""
import datetime
import os
import re
import statistics
import subprocess
import sys
from zoneinfo import ZoneInfo

PACIFIC = ZoneInfo("America/Los_Angeles")
UTC = datetime.timezone.utc
VERSIONS = range(742, 752)


def git(repo, *args):
    return subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True).stdout


def when(iso):
    return datetime.datetime.fromisoformat(iso).astimezone(UTC)


def uploads(path):
    """The first upload of each version, Studio64 or WindowsPlayer, in UTC."""
    first = {}
    line_re = re.compile(r"New (Studio64|WindowsPlayer) \S+ at (\S+ \S+ [AP]M), file version: 0, (\d+), ")
    for line in open(path, encoding="utf-8", errors="replace"):
        m = line_re.match(line)
        if not m:
            continue
        local = datetime.datetime.strptime(m.group(2), "%m/%d/%Y %I:%M:%S %p").replace(tzinfo=PACIFIC)
        v = int(m.group(3))
        t = local.astimezone(UTC)
        if v not in first or t < first[v]:
            first[v] = t
    return first


def tracker(repo):
    """The first commit of each version on the tracker's roblox branch."""
    first = {}
    for line in git(repo, "log", "--format=%cI %s", "roblox" if git(repo, "rev-parse", "--verify", "-q", "roblox") else "HEAD").splitlines():
        iso, subject = line.split(" ", 1)
        m = re.match(r"0\.(\d+)\.\d+\.\d+$", subject)
        if m:
            v, t = int(m.group(1)), when(iso)
            if v not in first or t < first[v]:
                first[v] = t
    return first


def creator_docs(repo):
    """The first commit whose STUDIO_VERSION names each version."""
    path = "content/en-us/reference/engine/STUDIO_VERSION"
    first = {}
    for line in git(repo, "log", "--format=%H %cI", "--", path).splitlines():
        sha, iso = line.split()
        m = re.match(r"0\.(\d+)\.", git(repo, "show", f"{sha}:{path}"))
        if m:
            v, t = int(m.group(1)), when(iso)
            if v not in first or t < first[v]:
                first[v] = t
    return first


def anvil(repo):
    """The first commit whose api.txt header names each version, and when api.txt was first written."""
    first = {}
    for line in git(repo, "log", "--format=%H %cI", "--", "compiler/roblox/api.txt").splitlines():
        sha, iso = line.split()
        m = re.search(r"Studio 0\.(\d+)\.", git(repo, "show", f"{sha}:compiler/roblox/api.txt")[:400])
        if m:
            v, t = int(m.group(1)), when(iso)
            if v not in first or t < first[v]:
                first[v] = t
    born = min(when(line.split()[1]) for line in git(repo, "log", "--format=%H %cI", "--", "compiler/roblox/api.txt").splitlines())
    return first, born


def updates(repo, subject):
    return sorted(when(line.split(" ", 1)[0]) for line in git(repo, "log", "--format=%cI %s").splitlines()
                  if re.search(subject, line.split(" ", 1)[1]))


def after(times, source):
    """For each version, the first update at or after its source held it."""
    out = {}
    for v, t in source.items():
        later = [u for u in times if u >= t]
        if later:
            out[v] = later[0]
    return out


def hours(a, b):
    return (b - a).total_seconds() / 3600


def main():
    deploy, hist = sys.argv[1], sys.argv[2]
    anvil_repo = sys.argv[3] if len(sys.argv) > 3 else None
    up = uploads(deploy)
    trk = tracker(os.path.join(hist, "MaximumADHD_Roblox-Client-Tracker.git"))
    docs = creator_docs(os.path.join(hist, "Roblox_creator-docs.git"))
    tools = [
        ("Roblox-Client-Tracker", trk),
        ("Roblox's creator-docs", docs),
        ("luau-lsp", after(updates(os.path.join(hist, "JohnnyMorganz_luau-lsp.git"), r"^Update to latest types dump"), trk)),
        ("roblox-ts/types", after(updates(os.path.join(hist, "roblox-ts_types.git"), r"^Update generated files"), trk)),
        ("tree-sitter-luau", after(updates(os.path.join(hist, "0hirume_tree-sitter-luau.git"), r"update Roblox types"), docs)),
    ]
    born = {}
    if anvil_repo:
        got, born["Anvil's api.txt"] = anvil(anvil_repo)
        tools.append(("Anvil's api.txt", got))
    now = datetime.datetime.now(UTC)
    print("version\tfirst upload (UTC)\t" + "\t".join(name for name, _ in tools))
    for v in VERSIONS:
        if v not in up:
            continue
        cells = []
        for name, got in tools:
            if name in born and up[v] < born[name]:
                cells.append("before it")
            else:
                cells.append(f"{hours(up[v], got[v]):.1f}" if v in got else f"none ({hours(up[v], now):.0f} so far)")
        print(f"0.{v}\t{up[v]:%Y-%m-%d %H:%M}\t" + "\t".join(cells))
    print()
    print("tool\tversions\tmedian h\tmost h\tnot yet")
    for name, got in tools:
        since = [v for v in VERSIONS if v in up and not (name in born and up[v] < born[name])]
        lags = [hours(up[v], got[v]) for v in since if v in got]
        missing = [f"0.{v}" for v in since if v not in got]
        if lags:
            print(f"{name}\t{len(lags)}\t{statistics.median(lags):.1f}\t{max(lags):.1f}\t{', '.join(missing) or '-'}")
        else:
            print(f"{name}\t0\t-\t-\t{', '.join(missing)}")


if __name__ == "__main__":
    main()
