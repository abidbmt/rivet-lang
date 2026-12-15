#!/usr/bin/env python3
"""What the collection's code does when a life or a round starts and ends (pain 45, research/lives.md).

    python3 research/scripts/lives.py /tmp/rc/repos research/pains/kinds.tsv > research/out/lives.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a
package folder, with comments taken out (block comments too), it counts:

    starts      a character's start heard: CharacterAdded and CharacterAppearanceLoaded
                connected, waited for or used once
    deaths      a humanoid's Died heard
    removals    a character's removal heard: CharacterRemoving
    respawns    LoadCharacter called, and RespawnTime or CharacterAutoLoads set
    clears      a table keyed by a player set to nil: `coins[player] = nil`, the end of a
                player's state written by hand
    resets      a table keyed by a player set back to a start value (0, false, {}, "")
    ties        a cleanup bag tied to an Instance (LinkToInstance, AttachToInstance), or a
                character observed by a library (observeCharacter, CharacterWatcher, and the like)
    round code  functions that start, end or reset a round, and the word intermission
    reset fns   functions named for resetting: reset, Reset, resetRound...

A row a project, then totals and the number of projects with each, then the same for the
projects research/pains/kinds.tsv calls games. An npm package's code is in its `out` folder,
which is read there and skipped elsewhere.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
KINDS_FILE = sys.argv[2] if len(sys.argv) > 2 else None
SKIP_DIR = re.compile(
    r"^(\.git|node_modules|tests?|specs?|__tests__|fixtures?|benches|benchmarks?|_Index|Packages|DevPackages|"
    r"\.lune|\.lpm|target|dist|out|vendor)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)
BLOCK_LUAU = re.compile(r"--\[(=*)\[.*?\]\1\]", re.S)
BLOCK_TS = re.compile(r"/\*.*?\*/", re.S)
COMMENT = re.compile(r"^\s*(--|//)")
# Six repositories re-implement Roblox's engine or list its whole API (pains.py, _ENGINES).
ENGINES = {"Anime-Vanguards_roblox-engine-emulator", "MaximumADHD_Roblox-Client-Tracker", "Qquaded_Kinemium-Engine",
           "Roblox_creator-docs", "JohnnyMorganz_luau-lsp", "Scythe-Technology_luau-roblox"}
HEARD = r"\s*[.:]\s*(?:Connect|connect|Once|Wait|wait)\s*\("
PLAYER = r"(?:player|plr|Player|Plr|p|client|Client|localPlayer|LocalPlayer|target|victim)"
PLAYER_KEY = rf"\[\s*{PLAYER}(?:\.UserId|\.userId|\.Name)?\s*\]"

KINDS = {
    "starts": [rf"\b(?:CharacterAdded|CharacterAppearanceLoaded){HEARD}"],
    "deaths": [rf"\.Died{HEARD}"],
    "removals": [rf"\bCharacterRemoving{HEARD}"],
    "respawns": [r"[.:]LoadCharacter\w*\s*\(", r"\b(?:RespawnTime|CharacterAutoLoads)\s*=(?!=)"],
    "clears": [rf"\b\w+{PLAYER_KEY}\s*=\s*nil\b", rf"\b\w+\s*\.\s*delete\s*\(\s*{PLAYER}\s*\)"],
    "resets": [rf"\b\w+{PLAYER_KEY}\s*=\s*(?:0|false|\{{\s*\}}|\"\")\s*(?:$|[;,)])"],
    "ties": [r"[.:](?:LinkToInstance|AttachToInstance|linkToInstance|LinkToInstances)\s*\(",
             r"\b(?:observeCharacter|ObserveCharacter|observeLocalCharacter|observeCharacterBrio|observeLastCharacterBrio|"
             r"observeLastHumanoidBrio|observeLastAliveHumanoidBrio|CharacterWatcher|PlayerHumanoidBinder)\b"],
    "round code": [r"\bfunction\s+[\w.:]*(?:Start|End|Reset|New|Begin|Finish|Stop|Clean|Next)_?[Rr]ound\w*\s*\(",
                   r"\bfunction\s+[\w.:]*(?:start|end|reset|new|begin|finish|stop|clean|next)_?[Rr]ound\w*\s*\(",
                   r"\bfunction\s+[\w.:]*[Rr]ound_?(?:Start|End|Over|Reset|start|end|over|reset)\w*\s*\(",
                   r"\b(?:Start|End|Reset|start|end|reset)_?[Rr]ound\w*\s*\([^)]*\)\s*(?::\s*\w+\s*)?\{",
                   r"\b[Ii]ntermission\b"],
    "reset fns": [r"\bfunction\s+[\w.:]*(?:[Rr]eset|RESET)\w*\s*\(",
                  r"^\s*(?:public\s+|private\s+|protected\s+)?(?:[Rr]eset)\w*\s*\([^)]*\)\s*(?::\s*\w+\s*)?\{"],
}
PATTERNS = {k: [re.compile(p, re.M) for p in ps] for k, ps in KINDS.items()}


def projects(root):
    for name in sorted(os.listdir(root)):
        if name in ENGINES:
            continue
        path = os.path.join(root, name)
        if name == "npm":
            for pkg in sorted(os.listdir(path)):
                if os.path.isdir(os.path.join(path, pkg)):
                    yield f"npm/{pkg}", os.path.join(path, pkg)
        elif os.path.isdir(path):
            yield name, path


def files(path, npm=False):
    for base, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if not SKIP_DIR.match(d) or (npm and d == "out")]
        for f in names:
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def main():
    order = list(KINDS)
    print("project\t" + "\t".join(order))
    totals = collections.Counter()
    having = collections.Counter()
    kind_of = {}
    if KINDS_FILE:
        for line in open(KINDS_FILE, encoding="utf-8").read().split("\n")[1:]:
            cells = line.split("\t")
            if len(cells) > 1:
                kind_of[cells[0]] = cells[1]
    games = sum(1 for k in kind_of.values() if k == "game")
    game_totals = collections.Counter()
    game_having = collections.Counter()
    for name, path in projects(REPOS):
        count = collections.Counter()
        for f in files(path, name.startswith("npm/")):
            try:
                text = open(f, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if len(text) > 3_000_000:
                continue
            text = BLOCK_TS.sub("", text) if f.endswith((".ts", ".tsx")) else BLOCK_LUAU.sub("", text)
            body = "\n".join("" if COMMENT.match(line) else line for line in text.split("\n"))
            for kind, patterns in PATTERNS.items():
                for p in patterns:
                    count[kind] += len(p.findall(body))
        if not any(count.values()):
            continue
        print("\t".join([name] + [str(count[k]) for k in order]))
        for k in order:
            totals[k] += count[k]
            if count[k]:
                having[k] += 1
            if kind_of.get(name) == "game":
                game_totals[k] += count[k]
                if count[k]:
                    game_having[k] += 1
    print()
    for k in order:
        print(f"{k}\t{totals[k]}\t{having[k]} projects")
    if kind_of:
        print()
        for k in order:
            print(f"{k}, games\t{game_totals[k]}\t{game_having[k]} of {games} games")


main()
