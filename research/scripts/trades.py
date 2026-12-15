#!/usr/bin/env python3
"""What the collection's code does to trade between two players' saves (pain 65, research/trades.md).

    python3 research/scripts/trades.py /tmp/rc/repos research/pains/kinds.tsv > research/out/trades.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a
package folder, with comments taken out (block comments too), it counts:

    trade lines         lines that name a trade: trade, trades, trading, TradeHandler, tradeState...
                        (not "tradeoff")
    trade files         files with such a line
    trade files saving  of those, files that also write a save: UpdateAsync, SetAsync, a store's
                        Set, Save, Update, patch, write or Commit, or a profile's Data
    busy flags          of those, files that mark a player as in a trade, so the rest of the game
                        waits: processing, isTrading, InTrade, a "Trading" folder or attribute
    transactions        calls of a library's trade across saves: txAsync, tx, runTransaction,
                        skilift.transaction, Ledger.Tx, dataforge.transaction, Exchange.Attempt,
                        a store's trade
    gifts               changes sent to a save that is not loaded here: ProfileService's global
                        updates, ProfileStore's messages, geode's mail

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

TRADE = re.compile(r"(?:\b[Tt]rad(?:e|es|ed|ing|er|ers)\b|\bTRADE\w*|\b[Tt]rad(?:e|ing)(?=[A-Z_])|[a-z0-9_]Trad(?:e|ing)(?:s|r|rs)?\b|[a-z0-9_]Trad(?:e|ing)(?=[A-Z_]))(?![Oo]ff)")
SAVES = re.compile(r"\b(?:UpdateAsync|SetAsync)\b|[.:](?:Set|Save\w*|Update|patch|write|Commit|Increment)\s*\(|\.Data\b|\bDataStore2\b")
BUSY = re.compile(r"\b(?:processing|isTrading|IsTrading|InTrade|inTrade|in_trade|trading)\s*=|[\"']Trading[\"']|\bTradeLock\b|\btradeLock\b")
TRANSACTIONS = re.compile(
    r"[.:](?:txAsync|txImmutableAsync|tx|txImmutable|runTransaction)\s*\(|\bskilift\.transaction\s*\(|\bLedger\.Tx\s*\(|"
    r"\bdataforge\.transaction\s*\(|\bExchange\.Attempt\s*\(|\bstore\s*:\s*trade\s*\(")
GIFTS = re.compile(r"\b(?:GlobalUpdates|AddActiveUpdate|GlobalUpdateProfileAsync|LockActiveUpdate|ClearLockedUpdate)\b|"
                   r"[.:]MessageAsync\s*\(|[.:]MessageHandler\s*\(|[.:]mail\s*\(")
ORDER = ["trade lines", "trade files", "trade files saving", "busy flags", "transactions", "gifts"]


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
            text = BLOCK_TS.sub("", text) if f.endswith((".ts", ".tsx")) else BLOCK_LUAU.sub("", text)
            lines = ["" if COMMENT.match(line) else line for line in text.split("\n")]
            body = "\n".join(lines)
            trade = sum(1 for line in lines if TRADE.search(line))
            count["trade lines"] += trade
            if trade:
                count["trade files"] += 1
                if SAVES.search(body):
                    count["trade files saving"] += 1
                if BUSY.search(body):
                    count["busy flags"] += 1
            count["transactions"] += len(TRANSACTIONS.findall(body))
            count["gifts"] += len(GIFTS.findall(body))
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
