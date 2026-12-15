#!/usr/bin/env python3
"""Every signal in the collection, and where each came from (pain 59, research/events.md).

    python3 research/scripts/signals.py /tmp/rc/repos > research/out/signals.tsv

A signal is a Luau file, not a test, named for one (signal, event, emitter, or an init file in a
folder so named) that defines a method to connect a handler and one to fire it: `Connect` or
`connect` beside `Fire`, `fire`, `Emit` or `emit`, with a disconnect somewhere. A larger module
that holds one inside (ProfileService, a remote library) is counted apart, and a remote's wrapper
(a file named for a remote or a server) is left out: remotes.md has those.

Each is compared with every signal library the collection holds (REFS below): comment and blank
lines left out and spaces folded, the share of the file's lines that the library has too. A file
that shares at least 60% of its lines with one is a copy of it (the nearest, if several). The rest
are grouped the same way among themselves, the longest first, each group named by its first file:
a group of one is a project's own signal. A row a file:

    project, file, lines, nearest library, share, copy of (a library, or a group), built on BindableEvent

then a summary: how many projects hold a signal, and how many hold each library's or group's copy.
The libraries' own files are not counted as copies of themselves.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
SKIP_DIR = re.compile(r"^(\.git|node_modules|tests?|specs?|__tests__|benches|benchmarks?|examples?|docs)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.luau?$", re.I)
CONNECT = re.compile(r"function\s+[\w.]+[.:][Cc]onnect\s*\(|\b[Cc]onnect\s*=\s*function\b")
FIRE = re.compile(r"function\s+[\w.]+[.:]([Ff]ire|[Ee]mit)\s*\(|\b([Ff]ire|[Ee]mit)\s*=\s*function\b")
DISCONNECT = re.compile(r"[Dd]isconnect")
NAMED = re.compile(r"signal|event|emitter", re.I)

# The signal libraries in the collection, by the name research/events.md gives each.
REFS = {
    "GoodSignal": "PysephWasntAvailable_MethodTween/Packages/_Index/stravant_goodsignal@0.2.1/goodsignal/src/init.lua",
    "sleitnick/signal": "Sleitnick_RbxUtil/modules/signal/init.luau",
    "LemonSignal": "npm/lemon-signal/package/src/init.luau",
    "LimeSignal": "CavefulGames_LimeSignal/src/lib.luau",
    "LuauSignal": "ffrostflame_LuauSignal/src/init.luau",
    "LastTalon's signal": "LastTalon_signal/lib/init.lua",
    "Javelin": "lettuce-magician_Javelin/src/init.lua",
    "AcidSignal": "thecogumeta_rbx-acidsignal/lib/init.luau",
    "Wire": "Elentium_Wire/src/init.luau",
    "object-event": "ddavness_roblox-object-event/init.lua",
    "Nevermore Signal": "Quenty_NevermoreEngine/src/signal/src/Shared/Signal.lua",
    "Nevermore OldSignal": "Quenty_NevermoreEngine/src/signal/src/Shared/OldSignal.lua",
    "@rbxts/signal": "npm/signal/package/init.lua",
    "red-blox Signal": "red-blox_Util/libs/Signal/Signal.luau",
}
HOMES = {path.split("/")[0] for path in REFS.values()}


def norm(text):
    out = []
    for line in text.replace("\r\n", "\n").split("\n"):
        line = re.sub(r"--.*$", "", line) if not re.search(r"[\"'`].*--", line) else line
        line = re.sub(r"\s+", " ", line).strip()
        if line:
            out.append(line)
    return out


def share(lines, ref):
    have = collections.Counter(ref)
    hit = 0
    for line in lines:
        if have[line] > 0:
            have[line] -= 1
            hit += 1
    return hit / max(len(lines), 1)


def files(project_dir):
    for top, dirs, names in os.walk(project_dir):
        dirs[:] = [d for d in dirs if not SKIP_DIR.match(d)]
        for name in names:
            if name.endswith((".lua", ".luau")) and not SKIP_FILE.search(name):
                yield os.path.join(top, name)


def main():
    refs = {}
    for name, path in REFS.items():
        with open(os.path.join(REPOS, path), encoding="utf-8", errors="replace") as f:
            refs[name] = norm(f.read())
    projects = sorted(d for d in os.listdir(REPOS) if os.path.isdir(os.path.join(REPOS, d)) and d not in ("npm", "wally", "pesde", "forest"))
    print("project\tfile\tlines\tnearest\tshare\tcopy of\tBindableEvent")
    holding = collections.defaultdict(set)
    inside = set()
    rows = []
    for project in projects:
        for path in files(os.path.join(REPOS, project)):
            try:
                text = open(path, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if not (CONNECT.search(text) and FIRE.search(text) and DISCONNECT.search(text)):
                continue
            lines = norm(text)
            if len(lines) < 10:
                continue
            best, best_share = max(((name, share(lines, ref)) for name, ref in refs.items()), key=lambda x: x[1])
            rel = os.path.relpath(path, os.path.join(REPOS, project))
            if os.path.join(project, rel) in REFS.values():
                continue
            base = os.path.basename(path)
            named = NAMED.search(base) or (re.match(r"init\.luau?$", base) and NAMED.search(os.path.basename(os.path.dirname(path)) + os.path.basename(os.path.dirname(os.path.dirname(path)))))
            if not named:
                inside.add(project)
                continue
            # A remote's wrapper (RemoteSignal, ClientRemoteSignal, a server's signal) crosses the
            # network: pain 12, remotes.md.
            if re.search(r"remote|server", base, re.I):
                continue
            rows.append([project, rel, lines, best, best_share, best if best_share >= 0.6 else None, "yes" if "BindableEvent" in text else ""])
    # The rest, grouped among themselves, the longest first.
    groups = []
    for row in sorted((r for r in rows if r[5] is None), key=lambda r: -len(r[2])):
        for name, rep in groups:
            if share(row[2], rep) >= 0.6:
                row[5] = name
                break
        else:
            row[5] = f"{row[0]}/{row[1]}"
            groups.append((row[5], row[2]))
    for project, rel, lines, best, best_share, copy, bindable in rows:
        print(f"{project}\t{rel}\t{len(lines)}\t{best}\t{best_share:.2f}\t{copy}\t{bindable}")
        holding[copy].add(project)
    every = set().union(*holding.values()) if holding else set()
    print()
    print(f"# {len(rows)} signal files in {len(every)} projects; {len(inside - every)} more projects hold one only inside a larger module")
    for name, owners in sorted(holding.items(), key=lambda x: (-len(x[1]), x[0])):
        print(f"# {name}\t{len(owners)} projects\t{', '.join(sorted(owners))}")


main()
