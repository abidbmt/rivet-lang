#!/usr/bin/env python3
"""What the collection's code does to see into a live server (pain 55, research/live.md).

    python3 research/scripts/live.py /tmp/rc/repos research/pains/kinds.tsv > research/out/live.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a
package folder, and not on a line that is a comment or defines a function, it counts:

    prints      print( and warn( calls
    loggers     calls into a logger: Log.Info(, logger:warn(, log.debug( and the like
    flags       debug switches: DEBUG, DEBUG_MODE, VERBOSE, LOG_LEVEL and the like
    log hooks   LogService (MessageOut, GetLogHistory) and ScriptContext.Error
    sinks       logs or errors sent out of the game: Discord webhooks, Sentry, GameAnalytics
    memory      Stats' memory calls, gcinfo() and collectgarbage("count")
    commands    a command registered with a command library (Cmdr, Centurion, conch, Konsole...),
                or a chat command read by hand: a Chatted handler that looks at a prefix or splits
    admins      who counts as an admin, by hand: a table named for admins, mods or owners holding
                numbers, a UserId or the game's CreatorId compared, or a group rank asked
    draws       debug drawing: calls into a draw or gizmo library, and handle adornments made in code
    analytics   AnalyticsService's Log calls and GameAnalytics' calls
    structured  Roblox's structured logging: LogService's Info, Warn, Error, Output and Log, and
                GetLogger
    categories  debug.setmemorycategory, which names a thread's memory in the Developer Console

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
COMMENT = re.compile(r"^\s*(--|//|/?\*)")
# A line that defines a function is not a call into it.
DEFINES = re.compile(r"^\s*(?:local\s+|export\s+)?(?:function\b|(?:public|private|static)\s)")
# Six repositories re-implement Roblox's engine or list its whole API (pains.py, _ENGINES).
ENGINES = {"Anime-Vanguards_roblox-engine-emulator", "MaximumADHD_Roblox-Client-Tracker", "Qquaded_Kinemium-Engine",
           "Roblox_creator-docs", "JohnnyMorganz_luau-lsp", "Scythe-Technology_luau-roblox"}

KINDS = {
    "prints": [r"(?<![\w.:])(print|warn)\s*\("],
    "loggers": [r"\b(?:[Ll]og(?:ger)?|LOG|LOGGER|logs?)\s*[.:]\s*(?:debug|info|warn|warning|error|trace|log|fatal|verbose|"
                r"Debug|Info|Warn|Warning|Error|Trace|Log|Fatal|Verbose|Print)\s*\("],
    "flags": [r"\b(DEBUG|DEBUG_MODE|IS_DEBUG|DebugMode|debugMode|DEBUG_ENABLED|VERBOSE|LOG_LEVEL|LogLevel)\b"],
    "log hooks": [r"\bMessageOut\b", r"[.:]GetLogHistory\s*\(", r"\bScriptContext\b[^\n]{0,40}\bError\b"],
    "sinks": [r"discord(?:app)?\.com/api/webhooks", r"\bsentry\b", r"\bGameAnalytics\s*[.:]\s*(?:addErrorEvent|addDesignEvent|"
              r"addProgressionEvent|addResourceEvent|addBusinessEvent|initServer|initialize)\b"],
    "memory": [r"[.:](GetTotalMemoryUsageMb|GetMemoryUsageMbForTag)\s*\(", r"\bgcinfo\s*\(", r"\bcollectgarbage\s*\(\s*[\"']count"],
    "commands": [r"\b(?:Cmdr|Registry|registry)\s*[.:]\s*Register(?:Command|Commands|DefaultCommands|CommandsIn|Hook|Type)\w*\s*\(",
                 r"@Command\s*\(", r"\bconch\s*[.:]\s*register\w*\s*\(", r"\bKonsole\s*[.:]\s*\w*[Rr]egister\w*\s*\(",
                 r"Instance\.new\(\s*[\"']TextChatCommand[\"']"],
    "admins": [r"\b\w*(?:[Aa]dmins?|ADMINS?|[Mm]ods|MODS|[Mm]oderators|MODERATORS|[Oo]wners|OWNERS|Whitelist|WHITELIST)\w*\s*[=:]\s*\{\s*\[?\d{3,}",
               r"UserId\s*==\s*\d{4,}", r"\bCreatorId\s*==|==\s*game\.CreatorId\b", r"[.:](?:GetRankInGroup|IsInGroup)\s*\("],
    "draws": [r"\b(?:Draw|Gizmo|gizmo|Gizmos|gizmos|Visualize|visualize|VectorViz|DebugDraw|Debug3D|Ceive|ceive)\s*[.:]\s*\w+\s*\(",
              r"Instance\.new\(\s*[\"'](?:Box|Sphere|Cylinder|Cone|Line|Wireframe)HandleAdornment[\"']"],
    "analytics": [r"\bAnalyticsService\s*[.:]\s*Log\w+\s*\(", r"\bGameAnalytics\s*[.:]\s*\w+\s*\("],
    "structured": [r"\bLogService\s*[.:]\s*(?:Info|Warn|Error|Output|Log|GetLogger)\s*\("],
    "categories": [r"\bdebug\.setmemorycategory\s*\("],
}
PATTERNS = {k: [re.compile(p) for p in ps] for k, ps in KINDS.items()}
CHATTED = re.compile(r"\.Chatted\s*[:.]\s*Connect\b|\.Chatted\.connect\b")
BY_HAND = re.compile(r"\b(?:sub|split|match|find|gmatch|startsWith|lower)\s*\(|:sub\(|\.sub\(")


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
            lines = ["" if COMMENT.match(line) or DEFINES.match(line) else line for line in text.split("\n")]
            body = "\n".join(lines)
            for kind, patterns in PATTERNS.items():
                for p in patterns:
                    count[kind] += len(p.findall(body))
            for i, line in enumerate(lines):
                if CHATTED.search(line) and BY_HAND.search("\n".join(lines[i:i + 8])):
                    count["commands"] += 1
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
