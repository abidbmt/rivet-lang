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
    python3 tests/roblox/run.py logs      # print and warn with values are structured lines; each handler names its memory
    python3 tests/roblox/run.py limit     # what a client may send: how often, how long a string
    python3 tests/roblox/run.py restart   # Roblox's restart notice saves every player
    python3 tests/roblox/run.py wire      # every kind of value packed and read back, and cheats dropped
    python3 tests/roblox/run.py sends     # structs, lists and cases a client sends, read whole, and cheats dropped
    python3 tests/roblox/run.py answers   # remotes that give back a value: answered, dropped, stopped
    python3 tests/roblox/run.py latest    # @latest remotes: lost and late calls, the newest still arrives
    python3 tests/roblox/run.py synced    # synced names: sent once per moment, only when changed, to who joins
    python3 tests/roblox/run.py party     # a player struct's client copy holding players, sent as user ids and found again
    python3 tests/roblox/run.py gavel     # game 17: two test players at an auction, every screen on the same lot
    python3 tests/roblox/run.py fireflies # game 19: input actions pressed through Roblox, each press sent alone and heard by the server, cheats dropped
    python3 tests/roblox/run.py timber    # game 20: a real R15 character chops, lifts and saws; its moves swapped and given back
    python3 tests/roblox/run.py tidy      # a Studio plugin written in Rivet: its buttons line up and snap real parts
    python3 tests/roblox/run.py assets    # a sound and an image `rivet assets` uploaded, loaded and played by name
    python3 tests/roblox/run.py quarry --server-authority

With --server-authority the check runs under Roblox's Server Authority, as
a game that asks for it in rivet.toml does: it downloads the test place,
saves it as `rivet place` builds Quarry, which asks for it (AuthorityMode =
Server and the five settings it needs), as a
new version, not published, runs each part on that version, then saves the
downloaded place back on top. The test place ends as it began, with two more
entries in its version history. The owner chose this on 2026-12-14 for one
run; ask again before another. Without it nothing is saved.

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
    "saving": ("tests/cases/saved.rivet", "Garden", ["one", "two", "three"]),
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
    "logs": ("tests/cases/logs.rivet", "", ["one"]),
    "limit": ("tests/cases/limit.rivet", "", ["one"]),
    "restart": ("tests/cases/restart.rivet", "Record", ["one"]),
    "wire": ("tests/cases/wire.rivet", "", ["one"]),
    "sends": ("tests/cases/sends.rivet", "", ["one"]),
    "answers": ("tests/cases/answers.rivet", "", ["one"]),
    "latest": ("tests/cases/latest.rivet", "", ["one"]),
    "synced": ("tests/cases/synced.rivet", "", ["one"]),
    "party": ("tests/cases/players-mine-party.rivet", "Partying", ["one"]),
    "gavel": ("examples/gavel/main.rivet", "Collector", ["one"]),
    "fireflies": ("examples/fireflies/main.rivet", "", ["one"]),
    "timber": ("examples/timber/main.rivet", "", ["one"]),
    "tidy": ("examples/tidy/main.rivet", "", ["one"]),
    "assets": ("tests/roblox/assets/main.rivet", "", ["one"]),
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
    env["RIVET_TASK_INPUT"] = os.path.join(game, "build", "rivet.rbxm")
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
    first = "local rivet_pack, rivet_unpack = {}, {}\n"
    if first not in part:
        return ""
    block = part[part.index(first) + len(first):]
    block = block[: block.index("\nend\n") + 5]
    return block.replace("rivet_pack.", pack + ".").replace("rivet_unpack.", unpack + ".")


# The server packs what clients hear and checks what they send; a client packs
# what it sends and reads what it hears.
wired = wire(luau, "wire_pack", "wire_checked") + wire(client, "wire_pack", "wire_unpack")
# A big client's part keeps its constants in a table, which its reading of the
# cases without values names: the check gives that table the server's.
if "rivet_top." in wired:
    cases = re.findall(r'^local (\w+) = (table\.freeze\(\{"\w+"\}\))$', luau, re.M)
    wired = "local rivet_top = {}\n" + "".join(f"rivet_top.{name} = {value}\n" for name, value in cases) + wired
# The `@latest` remotes, whose calls the check numbers as the server does.
for n in re.findall(r'^local \w+ = Instance\.new\("UnreliableRemoteEvent"\)\n\w+\.Name = "(\w+)"', luau, re.M):
    wired += f"wire_latest.{n} = 0\n"
# A game with goals keeps a saved struct of the framework's beside its own.
start = r"rivet_saved_start\(\{" + (rf"(?=[^}}]*\b{saved}\b)" if saved else r"(?=\})")
luau = re.sub(start, lambda found: f"expose({saved})\n{found[0]}", luau)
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
    template = os.path.join("/tmp", "rivet-authority-template.rbxl")
    with open(template, "wb") as f:
        f.write(before)
    subprocess.run(
        ["cargo", "run", "-q", "--", "place", os.path.join(ROOT, "examples/quarry"), "--template", template],
        cwd=os.path.join(ROOT, "compiler"), check=True,
    )
    with open(os.path.join(ROOT, "examples/quarry/build/place.rbxl"), "rb") as f:
        version = archive_run.save(universe, place, f.read())
    print(f"saved the test place with Server Authority as version {version}")
    env["RIVET_PLACE_VERSION"] = str(version)
    restore = lambda: print(f"saved the place as it was back as version {archive_run.save(universe, place, before)}")
failed = False
try:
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
finally:
    if restore:
        restore()
sys.exit(1 if failed else 0)
