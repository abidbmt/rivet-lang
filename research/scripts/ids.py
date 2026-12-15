#!/usr/bin/env python3
"""How the collection's code keeps ids, units and amounts apart (pain 66, research/ids.md).

    python3 research/scripts/ids.py /tmp/rc/repos research/pains/kinds.tsv > research/out/ids.tsv
    python3 research/scripts/ids.py /tmp/rc/repos research/pains/kinds.tsv --lines "degrees into radians" > research/out/ids-degrees.txt

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a package
folder, with comments taken out (block comments too), it counts lines:

    degrees by hand       `math.rad(` or `math.deg(`, a conversion written out
    degrees into radians  a number written out past 2π given to `CFrame.Angles`,
                          `CFrame.fromEulerAnglesXYZ`, `fromEulerAnglesYXZ`, `fromEulerAngles` or
                          `fromOrientation` (`CFrame.Angles(0, 90, 0)`): radians are asked for,
                          and 90 radians is a degree count passed for them
    a wait past 100 s     `task.wait(n)`, `task.delay(n, ...)` or `wait(n)` with n written out and
                          at least 100: a wait of minutes, or milliseconds passed for seconds
    milliseconds by hand  `* 1000` or `/ 1000` on a line that names a clock, a wait or
                          milliseconds (`os.clock`, `tick`, `time()`, `DateTime`, `task.`, `ms`,
                          `millis`)
    an id made a string   `tostring(x.UserId)` and the like, a key or a name made from an id
    a name made an id     `tonumber(x.Name)`
    Roblox's User         `User.fromId(`, `User.fromString(`, `.User` read from a player,
                          `GetUserFromGlobalUserIdAsync(`
    a brand               a type that brands a number or a string: Luau's `number & { ... }`,
                          `string & { ... }`, TypeScript's `Brand<`, `Flavor<`, `Tagged<`,
                          `__brand`, `__nominal`
    a unit library        a require or an import of one: @rbxts/brand, @rbxts/timespan, valibot's
                          or rotype's brand, @rbxts/atlas, Nevermore's MetricUnit and
                          TimeDurationUtils, cldr's TimeSpan

A row a project, then totals and the number of projects with each, then the same for the
projects research/pains/kinds.tsv calls games. An npm package's code is in its `out` folder,
which is read there and skipped elsewhere. With `--lines NAME`, each line one count found,
with its project and path, instead: the lines a reader checks.
"""
import collections
import math
import os
import re
import sys

REPOS = sys.argv[1]
KINDS_FILE = sys.argv[2] if len(sys.argv) > 2 and not sys.argv[2].startswith("--") else None
LINES = sys.argv[sys.argv.index("--lines") + 1] if "--lines" in sys.argv else None
SKIP_DIR = re.compile(
    r"^(\.git|node_modules|tests?|specs?|__tests__|fixtures?|benches|benchmarks?|\.lune|\.lpm|target|dist|out|vendor|"
    r"extern)$", re.I)
# Wally's folders are capitalised; a lower-case `packages` is often a project's own source.
SKIP_INSTALLED = re.compile(r"^(_Index|Packages|DevPackages|ServerPackages|roblox_packages|lune_packages)$")
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)
BLOCK_LUAU = re.compile(r"--\[(=*)\[.*?\]\1\]", re.S)
BLOCK_TS = re.compile(r"/\*.*?\*/", re.S)
COMMENT_LUAU = re.compile(r"--.*$")
COMMENT_TS = re.compile(r"(?<!:)//.*$")
# Six repositories re-implement Roblox's engine or list its whole API (pains.py, _ENGINES).
ENGINES = {"Anime-Vanguards_roblox-engine-emulator", "MaximumADHD_Roblox-Client-Tracker", "Qquaded_Kinemium-Engine",
           "Roblox_creator-docs", "JohnnyMorganz_luau-lsp", "Scythe-Technology_luau-roblox"}

DEGREES = re.compile(r"\bmath\.(rad|deg)\s*\(")
ANGLES = re.compile(r"\bCFrame\.(?:Angles|fromEulerAnglesXYZ|fromEulerAnglesYXZ|fromEulerAngles|fromOrientation)\s*\(([^()]*)\)")
NUMBER = re.compile(r"^-?\s*(\d+(?:\.\d*)?|\.\d+)$")
WAIT = re.compile(r"(?:\btask\.wait|\btask\.delay|(?<![.:\w])wait)\s*\(\s*(\d[\d_]*(?:\.\d+)?)\s*[,)]")
THOUSAND = re.compile(r"[*/]\s*1_?000\b(?![\d.])")
CLOCKISH = re.compile(r"\bos\.(clock|time)\b|\btick\s*\(|\btime\s*\(\s*\)|\bDateTime\b|\btask\.|\bms\b|[Mm]illi|Ms\b|\bdelay\b|\bwait\b|\bTimestamp", re.I)
ID_STRING = re.compile(r"\btostring\s*\(\s*[\w.:]*\.?(UserId|userId|PlaceId|placeId|GameId|JobId|AssetId|assetId|ProductId|productId|GamePassId|gamePassId|BadgeId|badgeId|ItemId|itemId)\s*\)")
NAME_ID = re.compile(r"\btonumber\s*\(\s*[\w.:]*\.(Name|name)\s*\)")
ROBLOX_USER = re.compile(r"\bUser\.(fromId|fromString)\s*\(|\bGetUserFromGlobalUserIdAsync\s*\(|\b(player|plr|Player|localPlayer|LocalPlayer|p)\.User\b(?!\w)")
BRAND = re.compile(r"(?:^|[=|(<,:])\s*(?:number|string)\s*&\s*\{|\b(?:Brand|Flavor|Tagged|Opaque)<|\b__brand\b|\b__nominal\w*|\b__flavor\b")
LIBRARY_NAMES = (r"@rbxts/brand\b|@rbxts/timespan\b|@rbxts/atlas\b|@rbxts/rotype\b|@rbxts/valibot\b|\bMetricUnit\b|"
                 r"\bTimeDurationUtils\b|\bTimeSpan\b")
LIBRARIES = re.compile(r"(?:\brequire\s*\(|\bimport\b|\bfrom\s*[\"'])[^\n]*(?:" + LIBRARY_NAMES + r")")
ORDER = ["degrees by hand", "degrees into radians", "a wait past 100 s", "milliseconds by hand", "an id made a string",
         "a name made an id", "Roblox's User", "a brand", "a unit library"]


def degrees_into_radians(line):
    for m in ANGLES.finditer(line):
        for arg in m.group(1).split(","):
            arg = arg.strip().replace("_", "")
            if NUMBER.match(arg) and abs(float(arg.replace(" ", ""))) > 2 * math.pi:
                return True
    return False


def wait_past(line):
    return any(float(n.replace("_", "")) >= 100 for n in WAIT.findall(line))


TESTS = {
    "degrees by hand": lambda line: bool(DEGREES.search(line)),
    "degrees into radians": degrees_into_radians,
    "a wait past 100 s": wait_past,
    "milliseconds by hand": lambda line: bool(THOUSAND.search(line) and CLOCKISH.search(line)),
    "an id made a string": lambda line: bool(ID_STRING.search(line)),
    "a name made an id": lambda line: bool(NAME_ID.search(line)),
    "Roblox's User": lambda line: bool(ROBLOX_USER.search(line)),
    "a brand": lambda line: bool(BRAND.search(line)),
    "a unit library": lambda line: bool(LIBRARIES.search(line)),
}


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
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def main():
    kind_of = {}
    if KINDS_FILE:
        for line in open(KINDS_FILE, encoding="utf-8").read().split("\n")[1:]:
            cells = line.split("\t")
            if len(cells) > 1:
                kind_of[cells[0]] = cells[1]
    if not LINES:
        print("project\t" + "\t".join(ORDER))
    totals, having = collections.Counter(), collections.Counter()
    game_totals, game_having = collections.Counter(), collections.Counter()
    games = sum(1 for k in kind_of.values() if k == "game")
    for name, path in projects(REPOS):
        count = collections.Counter()
        for f in files(path, name.startswith("npm/")):
            try:
                text = open(f, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if len(text) > 3_000_000:
                continue
            ts = f.endswith((".ts", ".tsx"))
            text = BLOCK_TS.sub("", text) if ts else BLOCK_LUAU.sub("", text)
            for number, line in enumerate(text.split("\n"), 1):
                line = (COMMENT_TS if ts else COMMENT_LUAU).sub("", line)
                if not line.strip():
                    continue
                for k in ORDER:
                    if TESTS[k](line):
                        count[k] += 1
                        if LINES == k:
                            print(f"{name}\t{os.path.relpath(f, path)}:{number}\t{line.strip()[:200]}")
        if LINES or not any(count.values()):
            continue
        print("\t".join([name] + [str(count[k]) for k in ORDER]))
        for k in ORDER:
            totals[k] += count[k]
            having[k] += bool(count[k])
            if kind_of.get(name) == "game":
                game_totals[k] += count[k]
                game_having[k] += bool(count[k])
    if LINES:
        return
    print()
    for k in ORDER:
        print(f"{k}\t{totals[k]}\t{having[k]} projects")
    if kind_of:
        print()
        for k in ORDER:
            print(f"{k}, games\t{game_totals[k]}\t{game_having[k]} of {games} games")


main()
