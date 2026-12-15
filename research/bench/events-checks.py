#!/usr/bin/env python3
"""What each checker says of two slips in game 21's `gathered` (research/bench/events/checks/): a fire
that sends a string for the nectar, and a handler that names a fourth value the event never sends.

    python3 research/bench/events-checks.py <work folder> <rivet binary>

Each library's check is the event typed as far as its own types go, as a typed game would write it.
Luau checks go to luau-lsp 1.71.0 with Roblox's types and a Rojo sourcemap that mounts every library
as research/bench/mounts.txt does for `events`, so a library's own types count; each check is
`--!strict`. The roblox-ts checks, and the npm packages written in Luau, which roblox-ts games use
through their own `.d.ts`, go to roblox-ts 3.0.0 in a copy of events/ts with every package
installed. Rivet's is events.rivet, to the compiler. A slip is caught when the checker says something
it did not say of the check without it; the first new message is printed.
"""
import json
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
REPOS = os.environ.get("REPOS", "/tmp/rc/repos")
LUAU_LSP = os.path.join(TOOLS, "luau-lsp", "luau-lsp")
DEFS = os.path.join(TOOLS, "defs", "globalTypes.d.luau")
ROJO = os.path.join(TOOLS, "rojo", "rojo")

FIRE = "a fire with a string for the nectar"
EXTRA = "a handler that names a fourth value"

# name: (kind, file)
VERSIONS = {
    "by hand, a list": ("luau", "by-hand.luau"),
    "by hand, a BindableEvent": ("luau", "bindable.luau"),
    "Rivet event fn": ("rivet", "events.rivet"),
    "GoodSignal": ("luau", "goodsignal.luau"),
    "sleitnick/signal": ("luau", "sleitnick.luau"),
    "LemonSignal": ("ts", "lemon-signal.ts"),
    "LimeSignal": ("luau", "limesignal.luau"),
    "LuauSignal": ("luau", "luausignal.luau"),
    "LastTalon's signal": ("luau", "lasttalon.luau"),
    "Javelin": ("luau", "javelin.luau"),
    "AcidSignal": ("luau", "acidsignal.luau"),
    "Wire": ("luau", "wire.luau"),
    "object-event": ("luau", "object-event.luau"),
    "Nevermore Signal": ("luau", "nevermore.luau"),
    "red-blox Signal": ("luau", "redblox.luau"),
    "SignalPlus": ("luau", "signalplus.luau"),
    "TrueSignal": ("luau", "truesignal.luau"),
    "stratiz Signal": ("luau", "stratiz.luau"),
    "@rbxts/signal": ("ts", "rbxts-signal.ts"),
    "@rbxts/goodsignal": ("ts", "goodsignal.ts"),
    "rbx-better-signal": ("ts", "rbx-better-signal.ts"),
    "hidden-signal": ("ts", "hidden-signal.ts"),
    "lightsignal": ("ts", "lightsignal.ts"),
    "Beacon": ("ts", "beacon.ts"),
    "BetterSignal": ("ts", "bettersignal.ts"),
    "Ping": ("ts", "ping.ts"),
    "SignalsTooling": ("ts", "signals-tooling.ts"),
    "Emitter": ("ts", "emitter.ts"),
    "EventEmitter": ("ts", "eventemitter.ts"),
    "signal-plus": ("ts", "signal-plus.ts"),
}
SLIPS = {
    "luau": {
        FIRE: ('Instance.new("Part"), 5)', 'Instance.new("Part"), "five")'),
        EXTRA: ("function(bee, flower, nectar)", "function(bee, flower, nectar, scent)"),
    },
    "ts": {
        FIRE: ('new Instance("Part"), 5)', 'new Instance("Part"), "five")'),
        EXTRA: ("(bee, flower, nectar) =>", "(bee, flower, nectar, scent) =>"),
    },
    "rivet": {
        FIRE: ("    gathered(bee, flower, nectar)", '    gathered(bee, flower, "five")'),
        EXTRA: ("    on gathered until life |bee| {", "    on gathered until life |bee, flower, nectar, scent| {"),
    },
}
# The npm packages the TypeScript checks need beside events/ts's own, at npm.lock's versions.
NPM = ["@rbxts/lemon-signal", "@rbxts/goodsignal", "@rbxts/rbx-better-signal", "@rbxts/hidden-signal",
       "@rbxts/lightsignal", "@rbxts/signal", "@rbxts/signal-plus"]


def run(cmd, cwd):
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    return p.stdout + p.stderr


def mutate(path, change):
    text = open(path, encoding="utf-8").read()
    old, new = change
    if text.count(old) != 1:
        sys.exit(f"events-checks.py: {os.path.basename(path)} holds {text.count(old)} of {old!r}")
    open(path, "w", encoding="utf-8").write(text.replace(old, new))
    return text


def packages(root):
    """The `events` mounts as a Rojo tree: `a/b=path` puts path at Packages.a.b. Rojo takes no file
    named init.lua or init.luau alone, so such a module is copied under its mount's name."""
    tree = {"$className": "Folder"}
    specs = [("StratizSignal", os.path.join(REPOS, "forest", "signal")),
             ("Nevermore/signal", os.path.join(REPOS, "Quenty_NevermoreEngine", "src", "signal", "src"))]
    for line in open(os.path.join(HERE, "mounts.txt"), encoding="utf-8"):
        parts = line.split()
        if parts and parts[0] == "events":
            for spec in parts[1:]:
                name, path = spec.split("=", 1)
                if not name.startswith(("node_modules", "rbxts_include")):
                    specs.append((name, os.path.join(REPOS, path)))
    for name, path in specs:
        if os.path.basename(path) in ("init.lua", "init.luau"):
            os.makedirs(os.path.join(root, "files"), exist_ok=True)
            copy = os.path.join(root, "files", name.replace("/", "-") + os.path.splitext(path)[1])
            shutil.copy(path, copy)
            path = copy
        node = tree
        steps = name.split("/")
        for step in steps[:-1]:
            node = node.setdefault(step, {"$className": "Folder"})
        node[steps[-1]] = {"$path": path}
    return tree


def luau_project(work):
    root = os.path.join(work, "luau")
    shutil.rmtree(root, ignore_errors=True)
    os.makedirs(os.path.join(root, "src"))
    for f in os.listdir(os.path.join(HERE, "events", "checks")):
        if f.endswith(".luau"):
            shutil.copy(os.path.join(HERE, "events", "checks", f), os.path.join(root, "src", f))
    tree = {"$className": "DataModel", "ReplicatedStorage": {"$className": "ReplicatedStorage", "Packages": packages(root), "Game": {"$path": "src"}}}
    json.dump({"name": "events", "tree": tree}, open(os.path.join(root, "default.project.json"), "w"), indent=1)
    out = run([ROJO, "sourcemap", "default.project.json", "-o", "sourcemap.json"], root)
    if not os.path.exists(os.path.join(root, "sourcemap.json")):
        sys.exit("events-checks.py: rojo made no sourcemap: " + out)
    return root


def luau_says(root, file):
    out = run([LUAU_LSP, "analyze", "--sourcemap=sourcemap.json", f"--definitions:@roblox={DEFS}", os.path.join("src", file)], root)
    # A message may go on over the lines after it, each starting with a tab or "but got".
    messages = []
    for line in out.splitlines():
        if re.match(r"^(\t|but got|Expected the)", line) and messages:
            messages[-1] += " " + line.strip()
        else:
            messages.append(line)
    return [m for m in messages if re.search(rf"\bsrc/{re.escape(file)}\b", m) and "): " in m]


ANSI = re.compile(r"\x1b\[[0-9;]*m")


def ts_project(work):
    root = os.path.join(work, "ts")
    shutil.rmtree(root, ignore_errors=True)
    shutil.copytree(os.path.join(HERE, "events", "ts"), root, ignore=shutil.ignore_patterns("node_modules", "out", "src"))
    os.makedirs(os.path.join(root, "src"))
    for f in os.listdir(os.path.join(HERE, "events", "checks", "ts")):
        shutil.copy(os.path.join(HERE, "events", "checks", "ts", f), os.path.join(root, "src", f))
    lock = dict(line.split() for line in open(os.path.join(HERE, "npm.lock"), encoding="utf-8") if line.strip())
    package = json.load(open(os.path.join(root, "package.json"), encoding="utf-8"))
    for name in NPM:
        package["dependencies"][name] = lock[name]
    json.dump(package, open(os.path.join(root, "package.json"), "w"), indent="\t")
    out = run(["npm", "install", "--ignore-scripts", "--no-audit", "--no-fund", "--loglevel=error"], root)
    if not os.path.exists(os.path.join(root, "node_modules", ".bin", "rbxtsc")):
        sys.exit("events-checks.py: npm install failed: " + out)
    return root


def ts_says(root, file):
    out = ANSI.sub("", run([os.path.join(root, "node_modules", ".bin", "rbxtsc")], root))
    return [line for line in out.splitlines() if "error" in line and file in line]


def rivet_says(rivet, path):
    out = run([rivet, "luau", path], os.path.dirname(path))
    return [line for line in out.splitlines() if ": error: " in line]


def verdict(before, after, kind):
    """The first new message, an error before a lint; a lint alone only warns. Rivet's are errors."""
    def bare(line):
        return re.sub(r"\s+", " ", re.sub(r"^.*?\(\d+,\d+\): |^.*?- error |^.*?:\d+:\d+: error: ", "", line))
    old = {bare(line) for line in before}
    new = [bare(line) for line in after if bare(line) not in old]
    errors = [m for m in new if kind == "rivet" or re.match(r"(TypeError|SyntaxError|TS\d+)", m)]
    if errors:
        return f"caught: {errors[0][:200]}"
    if new:
        return f"only a lint warns: {new[0][:200]}"
    return "not caught"


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    work, rivet = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
    os.makedirs(work, exist_ok=True)
    kinds = {kind for kind, _ in VERSIONS.values()}
    luau = luau_project(work) if "luau" in kinds else None
    ts = ts_project(work) if "ts" in kinds else None
    print("version | slip | what the checker says")
    for name, (kind, file) in VERSIONS.items():
        if kind == "luau":
            path = os.path.join(luau, "src", file)
            says = lambda: luau_says(luau, file)  # noqa: E731
        elif kind == "ts":
            path = os.path.join(ts, "src", file)
            says = lambda: ts_says(ts, file)  # noqa: E731
        else:
            folder = os.path.join(work, "rivet")
            shutil.rmtree(folder, ignore_errors=True)
            os.makedirs(folder)
            path = os.path.join(folder, file)
            shutil.copy(os.path.join(HERE, file), path)
            says = lambda: rivet_says(rivet, path)  # noqa: E731
        before = says()
        if before:
            print(f"{name} | as written | {before[0][:200]}")
        for slip, change in SLIPS[kind].items():
            text = mutate(path, change)
            after = says()
            open(path, "w", encoding="utf-8").write(text)
            print(f"{name} | {slip} | {verdict(before, after, kind)}")


if __name__ == "__main__":
    main()
