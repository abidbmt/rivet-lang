#!/usr/bin/env python3
"""How the collection's code runs on several cores (pain 64, research/cores.md): Actors, the
messages between them, and the libraries that hide both.

    python3 research/scripts/cores.py /tmp/rc/repos research/pains/kinds.tsv > research/out/cores.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a package
folder, with comments taken out (block comments too), it counts lines:

    Actors made        `Instance.new("Actor")`, `new Instance("Actor")`, and in a project's JSON
                       (Rojo's project and model files) an Instance whose class is `Actor`
    messages bound     `BindToMessage(` and `BindToMessageParallel(`
    messages sent      `:SendMessage(` in a file that names `Actor` or binds a message, so that
                       chat's `Speaker:SendMessage` isn't counted
    desynchronize      `task.desynchronize()`
    synchronize        `task.synchronize()`
    ConnectParallel    `:ConnectParallel(`
    SharedTable        `SharedTable` named
    parallel libraries a require or an import of a library that runs work on Actors: luau-thread,
                       Coro, parallel-worker, weave, paralib, PLua, omeganet's parallel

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
    r"^(\.git|node_modules|tests?|specs?|__tests__|fixtures?|benches|benchmarks?|\.lune|\.lpm|target|dist|out|vendor|"
    r"extern)$", re.I)
# Wally's folders are capitalised; a lower-case `packages` is often a project's own source.
SKIP_INSTALLED = re.compile(r"^(_Index|Packages|DevPackages|ServerPackages|roblox_packages|lune_packages)$")
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)
JSON = re.compile(r"\.json$", re.I)
BLOCK_LUAU = re.compile(r"--\[(=*)\[.*?\]\1\]", re.S)
BLOCK_TS = re.compile(r"/\*.*?\*/", re.S)
COMMENT = re.compile(r"^\s*(--|//)")
# Six repositories re-implement Roblox's engine or list its whole API (pains.py, _ENGINES).
ENGINES = {"Anime-Vanguards_roblox-engine-emulator", "MaximumADHD_Roblox-Client-Tracker", "Qquaded_Kinemium-Engine",
           "Roblox_creator-docs", "JohnnyMorganz_luau-lsp", "Scythe-Technology_luau-roblox"}

MADE = re.compile(r"(?:Instance\.new|new\s+Instance)\s*\(\s*[\"']Actor[\"']")
MADE_JSON = re.compile(r"\"(?:\$className|ClassName|className)\"\s*:\s*\"Actor\"")
BOUND = re.compile(r"\bBindToMessage(?:Parallel)?\s*\(")
SENT = re.compile(r":\s*SendMessage\s*\(")
NAMES_ACTOR = re.compile(r"\bActor\b|\bBindToMessage")
DESYNC = re.compile(r"\btask\.desynchronize\s*\(")
SYNC = re.compile(r"\btask\.synchronize\s*\(")
PARALLEL = re.compile(r"[:.]\s*ConnectParallel\s*\(")
SHARED = re.compile(r"\bSharedTable\b")
LIBRARY_NAMES = r"luau-thread|LuauThread|rbxts-coro|@rbxts/coro|parallel-?worker|ParallelWorker|\bweave\b|paralib|\bPLua\b|omeganet/out/parallel"
LIBRARIES = re.compile(r"(?:\brequire\s*\(|\bimport\b|\bfrom\s*[\"'])[^\n]*(?:" + LIBRARY_NAMES + r")")
ORDER = ["Actors made", "messages bound", "messages sent", "desynchronize", "synchronize", "ConnectParallel",
         "SharedTable", "parallel libraries"]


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
        dirs[:] = [d for d in dirs if not SKIP_INSTALLED.match(d) and (not SKIP_DIR.match(d) or (npm and d == "out"))]
        for f in names:
            if (CODE.search(f) and not SKIP_FILE.search(f)) or JSON.search(f):
                yield os.path.join(base, f)


def count_file(text, count):
    lines = ["" if COMMENT.match(line) else line for line in text.split("\n")]
    actor_file = any(NAMES_ACTOR.search(line) for line in lines)
    for line in lines:
        count["Actors made"] += bool(MADE.search(line))
        count["messages bound"] += bool(BOUND.search(line))
        count["messages sent"] += bool(actor_file and SENT.search(line))
        count["desynchronize"] += bool(DESYNC.search(line))
        count["synchronize"] += bool(SYNC.search(line))
        count["ConnectParallel"] += bool(PARALLEL.search(line))
        count["SharedTable"] += bool(SHARED.search(line))
        count["parallel libraries"] += bool(LIBRARIES.search(line))


def main():
    print("project\t" + "\t".join(ORDER))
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
            if JSON.search(f):
                count["Actors made"] += len(MADE_JSON.findall(text))
                continue
            text = BLOCK_TS.sub("", text) if f.endswith((".ts", ".tsx")) else BLOCK_LUAU.sub("", text)
            count_file(text, count)
        if not any(count.values()):
            continue
        print("\t".join([name] + [str(count[k]) for k in ORDER]))
        for k in ORDER:
            totals[k] += count[k]
            if count[k]:
                having[k] += 1
            if kind_of.get(name) == "game":
                game_totals[k] += count[k]
                if count[k]:
                    game_having[k] += 1
    print()
    for k in ORDER:
        print(f"{k}\t{totals[k]}\t{having[k]} projects")
    if kind_of:
        print()
        for k in ORDER:
            print(f"{k}, games\t{game_totals[k]}\t{game_having[k]} of {games} games")


main()
