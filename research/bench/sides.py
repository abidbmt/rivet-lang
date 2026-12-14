#!/usr/bin/env python3
"""Pains 14 and 15: server and client code, in every tool of the collection that splits them, on one game.

    sh research/bench/fetch-tools.sh                  # luau-lsp, rojo, lute and Alloy
    python3 research/bench/sides.py > research/bench/sides.out

The game is research/bench/sides/: a shop. Shared code holds the prices and `canAfford`; the server
keeps each player's coins, a sale factor and the remote that buys; the client asks to buy a bow.
It is written eight times, the same in each: in Luau as a Rojo project (by hand), as a rogen feature
folder, with Knit, in roblox-ts (by hand), with Flamework and its networking, with ProviderService,
in Alloy and in Rivet. Four mistakes, each made in a fresh copy, as each tool's own docs write the
code:

  A  the client calls the server's code that adds coins
  B  shared code reads the server's sale factor
  C  the client opens a data store, which only a server can
  D  the server reads Players.LocalPlayer, which only a client has

Then the whole project is checked the way the tool checks it before the game runs: luau-lsp
`analyze` on a Rojo sourcemap for Luau (rogen writes its own sourcemap, and its boundary rule runs on
Lute), `rbxtsc` (roblox-ts 3.0.0, with Flamework's transformer where it is used), `alloy flux`,
`rivet build`. A tool that finds nothing leaves the mistake to the game. The clean game's check is
timed, the median of RUNS. Every tool runs with no network.
"""
import json
import os
import re
import shutil
import statistics
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
BUILD = os.environ.get("BUILD", "/tmp/rc/build")
REPOS = os.environ.get("REPOS", "/tmp/rc/repos")
WORK = os.environ.get("WORK", "/tmp/rivet-bench/sides")
RUNS = int(os.environ.get("RUNS", "3"))
LUAU_LSP = os.path.join(TOOLS, "luau-lsp", "luau-lsp")
DEFS = os.path.join(TOOLS, "defs", "globalTypes.d.luau")
ROJO = os.path.join(TOOLS, "rojo", "rojo")
LUTE = os.path.join(TOOLS, "lute", "lute")
ALLOY = os.path.join(BUILD, "alloy", "release", "alloy")
RIVET = os.path.join(ROOT, "compiler", "target", "release", "rivet")
ROGEN_RULE = os.path.join(REPOS, "LDGerrits_rogen", "docs", "public", "lint", "require_boundaries.luau")

# Knit's packages, from their clones, where Wally would put them.
KNIT_PACKAGES = {
    "Knit": "Sleitnick_Knit/src",
    "Promise": "evaera_roblox-lua-promise/lib",
    "Comm": "Sleitnick_RbxUtil/modules/comm",
    "Option": "Sleitnick_RbxUtil/modules/option",
    "Signal": "Sleitnick_RbxUtil/modules/signal",
}

LUTE_CONFIG = """return {
	lute = {
		lint = {
			rulepaths = { "lints" },
			ruleconfigs = {
				require_boundaries = {
					options = {
						sourcemap = "sourcemap.json",
						featureRoots = {
							"ServerScriptService",
							"StarterPlayer.StarterPlayerScripts",
							"ReplicatedStorage.Shared",
						},
						sharedFeatures = {},
					},
				},
			},
		},
	},
}
"""

# ---------------------------------------------------------------- the mistakes
# Each is a list of edits: (file, "append", text), (file, "replace", old, new) or (file, "prepend", text).

LUAU_CLIENT = "src/client/main.client.luau"
LUAU_SERVER = "src/server/main.server.luau"
ROGEN_CLIENT = "src/Shop/client/Main.client.luau"
ROGEN_SERVER = "src/Shop/server/Main.server.luau"

MISTAKES = {
    "luau": {
        "A": [(LUAU_CLIENT, "append", 'local Coins = require(game:GetService("ServerScriptService").Server.Coins)\n'
               'Coins.add(game:GetService("Players").LocalPlayer, 1000)\n')],
        "B": [("src/shared/Shop.luau", "replace", "local Shop = {}\n",
               'local Sale = require(game:GetService("ServerScriptService").Server.Sale)\n\nlocal Shop = {}\n'),
              ("src/shared/Shop.luau", "replace", "coins >= price\n", "coins >= price * Sale.factor\n")],
        "C": [(LUAU_CLIENT, "append", 'local store = game:GetService("DataStoreService"):GetDataStore("coins")\nprint(store.Name)\n')],
        "D": [(LUAU_SERVER, "replace", "\tCoins.add(player, 0)\n", "\tCoins.add(player, 0)\n\tprint(Players.LocalPlayer.Name)\n")],
    },
    "rogen": {
        "A": [(ROGEN_CLIENT, "append", 'local Coins = require(game:GetService("ServerScriptService").Shop.Coins)\n'
               'Coins.add(game:GetService("Players").LocalPlayer, 1000)\n')],
        "B": [("src/Shop/Prices.luau", "replace", "local Prices = {}\n",
               'local Sale = require(game:GetService("ServerScriptService").Shop.Sale)\n\nlocal Prices = {}\n'),
              ("src/Shop/Prices.luau", "replace", "coins >= price\n", "coins >= price * Sale.factor\n")],
        "C": [(ROGEN_CLIENT, "append", 'local store = game:GetService("DataStoreService"):GetDataStore("coins")\nprint(store.Name)\n')],
        "D": [(ROGEN_SERVER, "replace", "\tCoins.add(player, 0)\n", "\tCoins.add(player, 0)\n\tprint(Players.LocalPlayer.Name)\n")],
    },
    "knit": {
        "A": [(LUAU_CLIENT, "replace", '\t\t\tShopService:Buy("Bow")\n',
               '\t\t\tShopService:Buy("Bow")\n\t\t\tShopService:AddCoins(game:GetService("Players").LocalPlayer, 1000)\n')],
        "B": [("src/shared/Shop.luau", "replace", "local Shop = {}\n",
               'local Sale = require(game:GetService("ServerScriptService").Server.Sale)\n\nlocal Shop = {}\n'),
              ("src/shared/Shop.luau", "replace", "coins >= price\n", "coins >= price * Sale.factor\n")],
        "C": [(LUAU_CLIENT, "append", 'local store = game:GetService("DataStoreService"):GetDataStore("coins")\nprint(store.Name)\n')],
        "D": [(LUAU_SERVER, "replace", "\tShopService:AddCoins(player, 0)\n",
               "\tShopService:AddCoins(player, 0)\n\tprint(Players.LocalPlayer.Name)\n")],
    },
    "ts": {
        "A": [("src/client/main.client.ts", "append", 'import { addCoins } from "server/coins";\nimport { Players } from "@rbxts/services";\n'
               "addCoins(Players.LocalPlayer, 1000);\n")],
        "B": [("src/shared/shop.ts", "prepend", 'import { Sale } from "server/sale";\n\n'),
              ("src/shared/shop.ts", "replace", "coins >= price;", "coins >= price * Sale.factor;")],
        "C": [("src/client/main.client.ts", "append", 'import { DataStoreService } from "@rbxts/services";\n'
               'const store = DataStoreService.GetDataStore("coins");\nprint(store.Name);\n')],
        "D": [("src/server/main.server.ts", "append", "Players.PlayerAdded.Connect(() => print(Players.LocalPlayer.Name));\n")],
    },
    "flamework": {
        "A": [("src/client/controllers/shop.ts", "replace", 'import { canAfford } from "shared/shop";\n',
               'import { canAfford } from "shared/shop";\nimport { Players } from "@rbxts/services";\n'
               'import { CoinsService } from "server/services/coins";\n'),
              ("src/client/controllers/shop.ts", "replace", "\tonStart() {\n",
               "\tconstructor(private readonly coins: CoinsService) {}\n\n\tonStart() {\n"
               "\t\tthis.coins.add(Players.LocalPlayer, 1000);\n")],
        "B": [("src/shared/shop.ts", "prepend", 'import { Dependency } from "@flamework/core";\n'
               'import { SaleService } from "server/services/sale";\n\n'),
              ("src/shared/shop.ts", "replace", "coins >= price;", "coins >= price * Dependency<SaleService>().factor;")],
        "C": [("src/client/controllers/shop.ts", "replace", 'import { canAfford } from "shared/shop";\n',
               'import { canAfford } from "shared/shop";\nimport { DataStoreService } from "@rbxts/services";\n'),
              ("src/client/controllers/shop.ts", "replace", "\tonStart() {\n",
               '\tonStart() {\n\t\tprint(DataStoreService.GetDataStore("coins").Name);\n')],
        "D": [("src/server/services/coins.ts", "replace", "\t\tPlayers.PlayerAdded.Connect((player) => this.add(player, 0));\n",
               "\t\tPlayers.PlayerAdded.Connect((player) => this.add(player, 0));\n"
               "\t\tPlayers.PlayerAdded.Connect(() => print(Players.LocalPlayer.Name));\n")],
    },
    "providerservice": {
        "A": [("src/client/main.client.ts", "append", 'import { Players } from "@rbxts/services";\n'
               'const coins = providers.getProvider("CoinsService") as unknown as { addCoins(player: Player, amount: number): void };\n'
               "coins.addCoins(Players.LocalPlayer, 1000);\n")],
        "B": [("src/shared/shop.ts", "prepend", 'import { Sale } from "server/sale";\n\n'),
              ("src/shared/shop.ts", "replace", "coins >= price;", "coins >= price * Sale.factor;")],
        "C": [("src/client/main.client.ts", "append", 'import { DataStoreService } from "@rbxts/services";\n'
               'const store = DataStoreService.GetDataStore("coins");\nprint(store.Name);\n')],
        "D": [("src/server/main.server.ts", "append", "Players.PlayerAdded.Connect(() => print(Players.LocalPlayer.Name));\n")],
    },
    "alloy": {
        "A": [("src/client/main.client.aly", "prepend", "import Players from '@game/Players'\nimport { add_coins } from '@server/coins'\n"),
              ("src/client/main.client.aly", "append", "\nadd_coins(Players.LocalPlayer, 1000)\n")],
        "B": [("src/shared/shop.aly", "prepend", "import { sale_factor } from '@server/sale'\n\n"),
              ("src/shared/shop.aly", "replace", "coins >= price\n", "coins >= price * sale_factor()\n")],
        "C": [("src/client/main.client.aly", "prepend", "import DataStoreService from '@game/DataStoreService'\n"),
              ("src/client/main.client.aly", "append", "\nlocal store = DataStoreService:GetDataStore('coins')\nprint(store.Name)\n")],
        "D": [("src/server/main.server.aly", "replace", "  add_coins(player, 0)\n", "  add_coins(player, 0)\n  print(Players.LocalPlayer.Name)\n")],
    },
    "rivet": {
        "A": [("main.rivet", "replace", "        buy(.Bow)\n    }\n",
               "        buy(.Bow)\n    }\n    if let me = Players.LocalPlayer {\n        add_coins(me, 1000)\n    }\n")],
        "B": [("shop.rivet", "prepend", "use sale.{factor}\n\n"),
              ("shop.rivet", "replace", "coins >= price(item)\n", "coins >= price(item) * factor\n")],
        "C": [("main.rivet", "replace", "        buy(.Bow)\n    }\n",
               '        buy(.Bow)\n    }\n    if let store = DataStoreService.GetDataStore("coins") {\n        print(store.Name)\n    }\n')],
        "D": [("main.rivet", "replace", "    add_coins(player, 0)\n",
               "    add_coins(player, 0)\n    if let me = Players.LocalPlayer {\n        print(me.Name)\n    }\n")],
    },
}

NAMES = {
    "luau": "Luau by hand (Rojo, luau-lsp 1.71.0)",
    "rogen": "rogen 2.0.0-rc.3 (luau-lsp, its boundary rule on Lute)",
    "knit": "Knit 1.7 (luau-lsp)",
    "ts": "roblox-ts 3.0.0 by hand",
    "flamework": "Flamework 1.3.2 (roblox-ts)",
    "providerservice": "ProviderService 1.0.0 (roblox-ts)",
    "alloy": "Alloy 0.3.0-rc.2 at 3e4db56",
    "rivet": "Rivet",
}
WHAT = {
    "A": "the client calls the server's add-coins",
    "B": "shared code reads the server's sale factor",
    "C": "the client opens a data store",
    "D": "the server reads Players.LocalPlayer",
}


def apply(root, edits):
    for edit in edits:
        path = os.path.join(root, edit[0])
        text = open(path, encoding="utf-8").read()
        if edit[1] == "append":
            text = text + edit[2]
        elif edit[1] == "prepend":
            text = edit[2] + text
        else:
            assert edit[2] in text, (edit[0], edit[2])
            text = text.replace(edit[2], edit[3], 1)
        open(path, "w", encoding="utf-8").write(text)


def run(cmd, cwd, env=None):
    p = subprocess.run(["unshare", "-n", *cmd], cwd=cwd, capture_output=True, text=True,
                       env=dict(os.environ, **(env or {})))
    return p.returncode, p.stdout + p.stderr


ANSI = re.compile(r"\x1b\[[0-9;]*m")


def luau_errors(out):
    return [line for line in out.splitlines() if re.search(r"\(\d+,\d+\): \w+Error", line)]


def analyze(root):
    _, out = run([LUAU_LSP, "analyze", "--sourcemap=sourcemap.json", f"--definitions:@roblox={DEFS}", "src"], root)
    return luau_errors(out)


def check_luau(root):
    run([ROJO, "sourcemap", "default.project.json", "-o", "sourcemap.json"], root)
    return analyze(root)


def rogen(root, *args):
    return run(["node", os.path.join(WORK, "rogen", "node_modules", "@ldgerrits", "rogen", "dist", "bundle.cjs"), *args],
               root, {"PATH": f"{os.path.dirname(ROJO)}:{os.environ['PATH']}"})


def lute_lint(root, rule):
    os.makedirs(os.path.join(root, "lints"), exist_ok=True)
    shutil.copy(rule, os.path.join(root, "lints", "require_boundaries.luau"))
    open(os.path.join(root, ".config.luau"), "w").write(LUTE_CONFIG)
    _, out = run([LUTE, "lint", "--no-default-lints", "src"], root)
    out = ANSI.sub("", out)
    found = [line for line in out.splitlines() if line.startswith("error[require_boundaries]")]
    broke = [line for line in out.splitlines() if line.startswith("Error applying lint rule")]
    return found, broke


def check_rogen(root):
    code, out = rogen(root, "check")
    errors = [] if code == 0 else [line for line in ANSI.sub("", out).splitlines() if line.strip()][:3]
    rogen(root, "sourcemap", "-o", "sourcemap.json")
    errors += analyze(root)
    found, _ = lute_lint(root, os.path.join(HERE, "sides", "require_boundaries.luau"))
    return errors + found


def check_knit(root):
    os.makedirs(os.path.join(root, "Packages"), exist_ok=True)
    for name, rel in KNIT_PACKAGES.items():
        shutil.copytree(os.path.join(REPOS, rel), os.path.join(root, "Packages", name))
    return check_luau(root)


def check_rbxtsc(root):
    _, out = run([os.path.join(root, "node_modules", ".bin", "rbxtsc")], root)
    out = ANSI.sub("", out)
    return [line for line in out.splitlines() if " - error " in line or line.startswith("error")]


def check_alloy(root):
    shutil.copy(DEFS, os.path.join(root, "roblox.d.luau"))
    _, out = run([ALLOY, "flux"], root, {"PATH": f"{os.path.dirname(LUAU_LSP)}:{os.environ['PATH']}"})
    return [line for line in out.splitlines() if re.search(r" error\(", line)]


def check_rivet(root):
    _, out = run([RIVET, "build", "."], root)
    return [line for line in out.splitlines() if ": error: " in line]


CHECKS = {
    "luau": check_luau, "rogen": check_rogen, "knit": check_knit, "ts": check_rbxtsc, "flamework": check_rbxtsc,
    "providerservice": check_rbxtsc, "alloy": check_alloy, "rivet": check_rivet,
}


def fresh(form):
    root = os.path.join(WORK, "run", form)
    shutil.rmtree(root, ignore_errors=True)
    shutil.copytree(os.path.join(HERE, "sides", form), root)
    if form in ("ts", "flamework", "providerservice"):
        os.symlink(os.path.join(WORK, "node", "node_modules"), os.path.join(root, "node_modules"))
    return root


# ---------------------------------------------------------------- the code itself

def sources(form):
    base = os.path.join(HERE, "sides", form)
    out = []
    for d, _, files in os.walk(base):
        for f in files:
            if f.endswith((".luau", ".ts", ".aly", ".rivet")):
                out.append(os.path.relpath(os.path.join(d, f), base))
    return sorted(out)


def code_lines(path):
    return sum(1 for line in open(path, encoding="utf-8") if line.strip())


def config_lines(form):
    base = os.path.join(HERE, "sides", form)
    names = ("default.project.json", "default.rogen.json", "tsconfig.json", "alloy.toml", "package.json")
    return sum(code_lines(os.path.join(base, n)) for n in names if os.path.exists(os.path.join(base, n)))


def main():
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(os.path.join(WORK, "node"))
    shutil.copy(os.path.join(HERE, "sides", "package.json"), os.path.join(WORK, "node"))
    npm = ["npm", "install", "--ignore-scripts", "--no-audit", "--no-fund", "--loglevel=error"]
    subprocess.run(npm, cwd=os.path.join(WORK, "node"), check=True, capture_output=True)
    os.makedirs(os.path.join(WORK, "rogen"))
    open(os.path.join(WORK, "rogen", "package.json"), "w").write(
        '{"private": true, "dependencies": {"@ldgerrits/rogen": "2.0.0-rc.3"}}\n')
    subprocess.run(npm, cwd=os.path.join(WORK, "rogen"), check=True, capture_output=True)
    subprocess.run(["cargo", "build", "--release", "-q"], cwd=os.path.join(ROOT, "compiler"), check=True)
    print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, {os.cpu_count()} cores, a shared cloud machine")
    print(f"== the shop in each form: research/bench/sides/; check times are the median of {RUNS}")
    only = os.environ.get("ONLY", "")
    for form in MISTAKES:
        if only and only != form:
            continue
        files = sources(form)
        lines = sum(code_lines(os.path.join(HERE, "sides", form, f)) for f in files)
        times, errors = [], None
        for _ in range(RUNS):
            root = fresh(form)
            start = time.perf_counter()
            errors = CHECKS[form](root)
            times.append((time.perf_counter() - start) * 1000)
        print(f"clean | {NAMES[form]} | {len(files)} files, {lines} lines, {config_lines(form)} lines of config"
              f" | check {statistics.median(times):.0f} ms | {len(errors)} errors"
              + (f", first: {errors[0].strip()[:200]}" if errors else ""))
        for m, edits in MISTAKES[form].items():
            root = fresh(form)
            apply(root, edits)
            errors = CHECKS[form](root)
            verdict = f"found: {len(errors)} errors, first: {errors[0].strip()[:240]}" if errors else "not found before the game runs"
            print(f"mistake | {NAMES[form]} | {m}, {WHAT[m]} | {verdict}")
    if not only or only == "rogen":
        # rogen's rule as its docs publish it, on Lute as fetched
        root = fresh("rogen")
        apply(root, MISTAKES["rogen"]["A"])
        rogen(root, "sourcemap", "-o", "sourcemap.json")
        found, broke = lute_lint(root, ROGEN_RULE)
        lute = subprocess.run([LUTE, "--version"], capture_output=True, text=True).stdout.strip()
        print(f"rule | rogen's require_boundaries as published, on Lute {lute} | mistake A | "
              + (f"found: {found[0]}" if found else f"the rule stops: {broke[0] if broke else 'nothing said'}"))
    if not only or only == "alloy":
        # Alloy's own answer for shared code: `@cfg(server)` on a function the client then calls
        root = fresh("alloy")
        apply(root, [("src/shared/shop.aly", "append", "\nlocal granted: { [Player]: number } = {}\n\n@cfg(server)\n"
                      "export function grant(player: Player, amount: number)\n"
                      "  granted[player] = (granted[player] or 0) + amount\nend\n"),
                     ("src/client/main.client.aly", "prepend", "import Players from '@game/Players'\n"),
                     ("src/client/main.client.aly", "replace", "import { can_afford } from '@shared/shop'",
                      "import { can_afford, grant } from '@shared/shop'"),
                     ("src/client/main.client.aly", "append", "\ngrant(Players.LocalPlayer, 1000)\n")])
        errors = check_alloy(root)
        run([ALLOY, "build"], root, {"PATH": f"{os.path.dirname(LUAU_LSP)}:{os.environ['PATH']}"})
        built = open(os.path.join(root, "build", "shared", "shop.luau"), encoding="utf-8").read()
        guard = next((line.strip() for line in built.splitlines() if "cfg.server" in line), "no guard")
        print(f"probe | Alloy | `@cfg(server) grant` in shared code, called on the client | {len(errors)} errors"
              f" | built into the shared module: {guard}")
    if not only or only == "rivet":
        # where each side's code lands in Rivet's build
        root = fresh("rivet")
        run([RIVET, "build", "."], root)
        client = open(os.path.join(root, "build", "luau", "client.luau"), encoding="utf-8").read()
        server = open(os.path.join(root, "build", "luau", "main.luau"), encoding="utf-8").read()
        for name in ("add_coins", "can_afford", "factor"):
            print(f"lands | Rivet | `{name}` | server script: {'yes' if name in server else 'no'}"
                  f" | client script: {'yes' if name in client else 'no'}")


if __name__ == "__main__":
    main()
