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
    python3 tests/roblox/run.py threads   # a stop in a thread names its Anvil lines
    python3 tests/roblox/run.py logs      # print and warn with values are structured lines; each handler names its memory
    python3 tests/roblox/run.py limit     # what a client may send: how often, how long a string
    python3 tests/roblox/run.py restart   # Roblox's restart notice saves every player
    python3 tests/roblox/run.py wire      # every kind of value packed and read back, and cheats dropped
    python3 tests/roblox/run.py sends     # structs, lists and cases a client sends, read whole, and cheats dropped
    python3 tests/roblox/run.py answers   # remotes that give back a value: answered, dropped, stopped
    python3 tests/roblox/run.py latest    # @latest remotes: lost and late calls, the newest still arrives
    python3 tests/roblox/run.py synced    # synced names: sent once per moment, only when changed, to who joins
    python3 tests/roblox/run.py gavel     # game 17: two test players at an auction, every screen on the same lot
    python3 tests/roblox/run.py fireflies # game 19: input actions pressed through Roblox, each press sent alone and heard by the server, cheats dropped
    python3 tests/roblox/run.py timber    # game 20: a real R15 character chops, lifts and saws; its moves swapped and given back
    python3 tests/roblox/run.py tidy      # a Studio plugin written in Anvil: its buttons line up and snap real parts
    python3 tests/roblox/run.py assets    # a sound and an image `anvil assets` uploaded, loaded and played by name
    python3 tests/roblox/run.py quarry --server-authority

With --server-authority the check runs under Roblox's Server Authority, as
a game that asks for it in anvil.toml does: it downloads the test place,
saves it as `anvil place` builds Quarry, which asks for it (AuthorityMode =
Server and the five settings it needs), as a
new version, not published, runs each part on that version, then saves the
downloaded place back on top. The test place ends as it began, with two more
entries in its version history. The owner chose this on 2026-12-14 for one
run; ask again before another. Without it nothing is saved.

Each check is a Luau file here with {{PROGRAM}} where an Anvil program's server
Luau goes, as the body of `program(game, Instance, expose)`: the file passes
its own `game`, with Players standing in for real ones, and its own
`Instance`, which hands back the RemoteEvents for the test to fire. The
program's saved struct is passed to `expose`. Each part runs as a Luau
execution task through tools/roblox-run.py. A program that uses packages
finds them at `PACKAGES`, which its check makes from the game's build/anvil.rbxm,
sent as the task's binary input. Exits 1 if a check failed.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CHECKS = {
    "saving": ("tests/cases/saved.av", "Garden", ["one", "two"]),
    "garden": ("examples/garden/main.av", "Garden", ["one"]),
    "screens": ("tests/cases/screens.av", "Progress", ["one"]),
    "workshop": ("examples/workshop/main.av", "Workshop", ["one"]),
    "keep": ("examples/keep/main.av", "Hero", ["one"]),
    "beacons": ("examples/beacons/main.av", "Fighter", ["one", "two", "three"]),
    "lanterns": ("examples/lanterns/main.av", "Keeper", ["one"]),
    "harbor": ("examples/harbor/main.av", "Angler", ["one"]),
    "quarry": ("examples/quarry/main.av", "Miner", ["one"]),
    "starfall": ("examples/starfall/main.av", "Gatherer", ["one"]),
    "hedge": ("examples/hedge/main.av", "Keeper", ["one"]),
    "regatta": ("examples/regatta/main.av", "Captain", ["one"]),
    "threads": ("tests/cases/threads.av", "", ["one"]),
    "logs": ("tests/cases/logs.av", "", ["one"]),
    "limit": ("tests/cases/limit.av", "", ["one"]),
    "restart": ("tests/cases/restart.av", "Record", ["one"]),
    "wire": ("tests/cases/wire.av", "", ["one"]),
    "sends": ("tests/cases/sends.av", "", ["one"]),
    "answers": ("tests/cases/answers.av", "", ["one"]),
    "latest": ("tests/cases/latest.av", "", ["one"]),
    "synced": ("tests/cases/synced.av", "", ["one"]),
    "gavel": ("examples/gavel/main.av", "Collector", ["one"]),
    "fireflies": ("examples/fireflies/main.av", "", ["one"]),
    "timber": ("examples/timber/main.av", "", ["one"]),
    "tidy": ("examples/tidy/main.av", "", ["one"]),
    "assets": ("tests/roblox/assets/main.av", "", ["one"]),
}

args = sys.argv[1:]
authority = "--server-authority" in args
args = [a for a in args if a != "--server-authority"]
name = args[0] if len(args) == 1 else ""
if name not in CHECKS:
    sys.exit(f"usage: run.py {'|'.join(CHECKS)} [--server-authority]")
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
    env["ANVIL_TASK_INPUT"] = os.path.join(game, "build", "anvil.rbxm")
    luau = luau.replace("script.Parent.Packages", "PACKAGES")
# Each side's part, up to the line its ModuleScript ends with: `return nil`,
# or what each file gives Luau code.
def ending(part):
    return part[: part.rindex("\nreturn ")]


# The client's part, when a check runs it too, with its saved struct passed
# to `expose_client`.
marker = "-- ---- each player's client ----\n"
client = ""
if marker in luau:
    client = ending(luau[luau.index(marker) + len(marker):])
    client += f"\nexpose_client({saved})"
    luau = luau[: luau.index(marker)]
luau = ending(luau)


def wire(part, pack, unpack):
    """A part's packing of remote values, its block's tables renamed, so a
    check packs and reads values as the program's two sides do."""
    first = "local anvil_pack, anvil_unpack = {}, {}\n"
    if first not in part:
        return ""
    block = part[part.index(first) + len(first):]
    block = block[: block.index("\nend\n") + 5]
    return block.replace("anvil_pack.", pack + ".").replace("anvil_unpack.", unpack + ".")


# The server packs what clients hear and checks what they send; a client packs
# what it sends and reads what it hears.
wired = wire(luau, "wire_pack", "wire_checked") + wire(client, "wire_pack", "wire_unpack")
# The `@latest` remotes, whose calls the check numbers as the server does.
for n in re.findall(r'^local \w+ = Instance\.new\("UnreliableRemoteEvent"\)\n\w+\.Name = "(\w+)"', luau, re.M):
    wired += f"wire_latest.{n} = 0\n"
start = f"anvil_saved_start({{{saved}}}"
luau = luau.replace(start, f"expose({saved})\n{start}")
harness = open(os.path.join(HERE, f"{name}.luau")).read()
prelude = open(os.path.join(HERE, "servers.luau")).read()
# Each part says which authority mode and signal behaviour it ran under.
prelude = (
    "do\n\tlocal b, heard = Instance.new(\"BindableEvent\"), false\n"
    "\tb.Event:Connect(function() heard = true end)\n\tb:Fire()\n"
    "\tprint(`AuthorityMode {workspace.AuthorityMode.Name}, signals {if heard then \"Immediate\" else \"Deferred\"}`)\n"
    "end\n"
) + prelude
restore = None
if authority:
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    archive_run = __import__("roblox-archive-run")
    universe, place = archive_run.roblox_run.place_ids()
    before = archive_run.download(place)
    if before.startswith(b"PK\x03\x04"):
        sys.exit("the test place came as an archive; --server-authority reads only place files")
    template = os.path.join("/tmp", "anvil-authority-template.rbxl")
    with open(template, "wb") as f:
        f.write(before)
    subprocess.run(
        ["cargo", "run", "-q", "--", "place", os.path.join(ROOT, "examples/quarry"), "--template", template],
        cwd=os.path.join(ROOT, "compiler"), check=True,
    )
    with open(os.path.join(ROOT, "examples/quarry/build/place.rbxl"), "rb") as f:
        version = archive_run.save(universe, place, f.read())
    print(f"saved the test place with Server Authority as version {version}")
    env["ANVIL_PLACE_VERSION"] = str(version)
    restore = lambda: print(f"saved the place as it was back as version {archive_run.save(universe, place, before)}")
failed = False
try:
    for part in parts:
        path = os.path.join("/tmp", f"anvil-{name}-{part}.luau")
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
finally:
    if restore:
        restore()
sys.exit(1 if failed else 0)
