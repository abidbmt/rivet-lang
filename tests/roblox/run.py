#!/usr/bin/env python3
"""Checks on real Roblox that need players or two servers.

    python3 tests/roblox/run.py saving    # saved structs: loads, saves, locks, old names
    python3 tests/roblox/run.py garden    # game 5 played by a test player
    python3 tests/roblox/run.py screens   # screens that follow, on a server
    python3 tests/roblox/run.py workshop  # game 6 played by a test player, with its screen
    python3 tests/roblox/run.py keep      # game 7 played by a test player, with its screen
    python3 tests/roblox/run.py beacons   # the whole game: a match by two test players, and a purchase
    python3 tests/roblox/run.py lanterns  # game 9 played by two test players, with a screen
    python3 tests/roblox/run.py harbor    # game 10 played by two test players, with a screen
    python3 tests/roblox/run.py quarry    # game 11 played by two test players, with billboards
    python3 tests/roblox/run.py starfall  # game 12 played by two test players: stars and motes as entities
    python3 tests/roblox/run.py hedge     # game 13 played by a test player, chased by the gardener
    python3 tests/roblox/run.py regatta   # game 15: a boat drawn on the screen, sent, checked and built
    python3 tests/roblox/run.py threads   # a stop in a thread names its Rivet lines
    python3 tests/roblox/run.py limit     # what a client may send: how often, how long a string
    python3 tests/roblox/run.py restart   # Roblox's restart notice saves every player
    python3 tests/roblox/run.py wire      # every kind of value packed and read back, and cheats dropped
    python3 tests/roblox/run.py sends     # structs, lists and cases a client sends, read whole, and cheats dropped

Each check is a Luau file here with {{PROGRAM}} where a Rivet program's server
Luau goes, as the body of `program(game, Instance, expose)`: the file passes
its own `game`, with Players standing in for real ones, and its own
`Instance`, which hands back the RemoteEvents for the test to fire. The
program's saved struct is passed to `expose`. Each part runs as a Luau
execution task through tools/roblox-run.py. A program that uses packages
finds them at `PACKAGES`, which its check makes from the game's build/rivet.rbxm,
sent as the task's binary input. Exits 1 if a check failed.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CHECKS = {
    "saving": ("tests/cases/saved.rivet", "Garden", ["one", "two"]),
    "garden": ("examples/garden/main.rivet", "Garden", ["one"]),
    "screens": ("tests/cases/screens.rivet", "Progress", ["one"]),
    "workshop": ("examples/workshop/main.rivet", "Workshop", ["one"]),
    "keep": ("examples/keep/main.rivet", "Hero", ["one"]),
    "beacons": ("examples/beacons/main.rivet", "Fighter", ["one", "two", "three"]),
    "lanterns": ("examples/lanterns/main.rivet", "Keeper", ["one"]),
    "harbor": ("examples/harbor/main.rivet", "Angler", ["one"]),
    "quarry": ("examples/quarry/main.rivet", "Miner", ["one"]),
    "starfall": ("examples/starfall/main.rivet", "Gatherer", ["one"]),
    "hedge": ("examples/hedge/main.rivet", "Keeper", ["one"]),
    "regatta": ("examples/regatta/main.rivet", "Captain", ["one"]),
    "threads": ("tests/cases/threads.rivet", "", ["one"]),
    "limit": ("tests/cases/limit.rivet", "", ["one"]),
    "restart": ("tests/cases/restart.rivet", "Record", ["one"]),
    "wire": ("tests/cases/wire.rivet", "", ["one"]),
    "sends": ("tests/cases/sends.rivet", "", ["one"]),
}

name = sys.argv[1] if len(sys.argv) > 1 else ""
if name not in CHECKS:
    sys.exit(f"usage: run.py {'|'.join(CHECKS)}")
program, saved, parts = CHECKS[name]
luau = subprocess.run(
    ["cargo", "run", "-q", "--", "luau", os.path.join(ROOT, program)],
    cwd=os.path.join(ROOT, "compiler"), check=True, capture_output=True, text=True,
).stdout
env = dict(os.environ)
if "script.Parent.Packages" in luau:
    # The packages go to the task beside it, in the game's own model.
    game = os.path.dirname(os.path.join(ROOT, program))
    subprocess.run(
        ["cargo", "run", "-q", "--", "place", game],
        cwd=os.path.join(ROOT, "compiler"), check=True, capture_output=True, text=True,
    )
    env["RIVET_TASK_INPUT"] = os.path.join(game, "build", "rivet.rbxm")
    luau = luau.replace("script.Parent.Packages", "PACKAGES")
# The client's part, when a check runs it too, with its saved struct passed
# to `expose_client`.
marker = "-- ---- each player's client ----\n"
client = ""
if marker in luau:
    client = luau[luau.index(marker) + len(marker):]
    client = client[: client.index("\nreturn nil\n")]
    client += f"\nexpose_client({saved})"
# The server's part, up to the line a ModuleScript ends with.
luau = luau[: luau.index("\nreturn nil\n")]


def wire(part, pack, unpack):
    """A part's packing of remote values, its block's tables renamed, so a
    check packs and reads values as the program's two sides do."""
    first = "local rivet_pack, rivet_unpack = {}, {}\n"
    if first not in part:
        return ""
    block = part[part.index(first) + len(first):]
    block = block[: block.index("\nend\n") + 5]
    return block.replace("rivet_pack.", pack + ".").replace("rivet_unpack.", unpack + ".")


# The server packs what clients hear and checks what they send; a client packs
# what it sends and reads what it hears.
wired = wire(luau, "wire_pack", "wire_checked") + wire(client, "wire_pack", "wire_unpack")
start = f"rivet_saved_start({{{saved}}}"
luau = luau.replace(start, f"expose({saved})\n{start}")
harness = open(os.path.join(HERE, f"{name}.luau")).read()
prelude = open(os.path.join(HERE, "servers.luau")).read()
failed = False
for part in parts:
    path = os.path.join("/tmp", f"rivet-{name}-{part}.luau")
    text = harness.replace("{{SERVERS}}", prelude.replace("{{WIRE}}", wired)).replace("{{PART}}", part)
    text = text.replace("{{CLIENT}}", client)
    with open(path, "w") as f:
        f.write(text.replace("{{PROGRAM}}", luau))
    out = subprocess.run(
        [sys.executable, os.path.join(ROOT, "tools/roblox-run.py"), path],
        capture_output=True, text=True, env=env,
    )
    print(out.stdout + out.stderr)
    if out.returncode != 0 or "all passed" not in out.stdout:
        failed = True
sys.exit(1 if failed else 0)
