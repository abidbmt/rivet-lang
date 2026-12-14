#!/usr/bin/env python3
"""Checks on real Roblox that need players or two servers.

    python3 tests/roblox/run.py saving    # saved structs: loads, saves, locks, old names
    python3 tests/roblox/run.py garden    # game 5 played by a test player
    python3 tests/roblox/run.py screens   # screens that follow, on a server
    python3 tests/roblox/run.py workshop  # game 6 played by a test player, with its screen
    python3 tests/roblox/run.py keep      # game 7 played by a test player, with its screen
    python3 tests/roblox/run.py beacons   # game 8 played by two test players, with a screen
    python3 tests/roblox/run.py lanterns  # game 9 played by two test players, with a screen
    python3 tests/roblox/run.py harbor    # game 10 played by two test players, with a screen
    python3 tests/roblox/run.py quarry    # game 11 played by two test players, with billboards
    python3 tests/roblox/run.py threads   # a stop in a thread names its Rivet lines
    python3 tests/roblox/run.py restart   # Roblox's restart notice saves every player
    python3 tests/roblox/run.py restart notice   # the same, at a real restart of the test place

`restart notice` schedules a restart of the test place's servers through Open
Cloud, 5 minutes ahead, so the key needs universe:write on the test game.

Each check is a Luau file here with {{PROGRAM}} where a Rivet program's server
Luau goes, as the body of `program(game, Instance, expose)`: the file passes
its own `game`, with Players standing in for real ones, and its own
`Instance`, which hands back the RemoteEvents for the test to fire. The
program's saved struct is passed to `expose`. Each part runs as a Luau
execution task through tools/roblox-run.py. Exits 1 if a check failed.
"""
import os
import re
import json
import subprocess
import sys
import time
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CHECKS = {
    "saving": ("tests/cases/saved.rivet", "Garden", ["one", "two"]),
    "garden": ("examples/garden/main.rivet", "Garden", ["one"]),
    "screens": ("tests/cases/screens.rivet", "Progress", ["one"]),
    "workshop": ("examples/workshop/main.rivet", "Workshop", ["one"]),
    "keep": ("examples/keep/main.rivet", "Hero", ["one"]),
    "beacons": ("examples/beacons/main.rivet", "Fighter", ["one"]),
    "lanterns": ("examples/lanterns/main.rivet", "Keeper", ["one"]),
    "harbor": ("examples/harbor/main.rivet", "Angler", ["one"]),
    "quarry": ("examples/quarry/main.rivet", "Miner", ["one"]),
    "threads": ("tests/cases/threads.rivet", "", ["one"]),
    "restart": ("tests/cases/restart.rivet", "Record", ["one"]),
}



def schedule_restart():
    """A delayed restart of the test place's servers, which makes Roblox send
    each of them its notice. Restarts_LaunchRestart, read 2026-12-14 from
    https://create.roblox.com/docs/cloud/openapi.json (beta)."""
    with open(os.path.join(ROOT, "tools/roblox-test-place.json"), encoding="utf-8") as f:
        ids = json.load(f)
    body = {"bleedOffDurationMinutes": 5, "places": {str(ids["place"]): {}}, "attributes": {"rivet": "check"}}
    headers = {"Content-Type": "application/json", "Accept": "application/json"}
    key = os.environ.get("ROBLOX_API_KEY", "").strip()
    if key:
        headers["x-api-key"] = key
    req = urllib.request.Request(
        f"https://apis.roblox.com/server-management/v1/universes/{ids['universe']}/restarts",
        data=json.dumps(body).encode("utf-8"), headers=headers, method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            print("restart scheduled:", resp.read().decode("utf-8"))
    except urllib.error.HTTPError as err:
        print(f"the restart was not scheduled: {err.code} {err.read().decode('utf-8', 'replace')}")
        if err.code in (401, 403):
            print("The key needs universe:write on the test game for this check.")


name = sys.argv[1] if len(sys.argv) > 1 else ""
if name not in CHECKS:
    sys.exit(f"usage: run.py {'|'.join(CHECKS)}")
program, saved, parts = CHECKS[name]
if name == "restart" and sys.argv[2:] == ["notice"]:
    parts = ["notice"]
luau = subprocess.run(
    ["cargo", "run", "-q", "--", "luau", os.path.join(ROOT, program)],
    cwd=os.path.join(ROOT, "compiler"), check=True, capture_output=True, text=True,
).stdout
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
start = f"rivet_saved_start({{{saved}}})"
luau = luau.replace(start, f"expose({saved})\n{start}")
harness = open(os.path.join(HERE, f"{name}.luau")).read()
prelude = open(os.path.join(HERE, "servers.luau")).read()
failed = False
for part in parts:
    path = os.path.join("/tmp", f"rivet-{name}-{part}.luau")
    text = harness.replace("{{SERVERS}}", prelude).replace("{{PART}}", part)
    text = text.replace("{{CLIENT}}", client)
    with open(path, "w") as f:
        f.write(text.replace("{{PROGRAM}}", luau))
    run = subprocess.Popen(
        [sys.executable, os.path.join(ROOT, "tools/roblox-run.py"), path],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
    )
    if part == "notice":
        # The task waits up to 100 s for the notice once its players load.
        time.sleep(25)
        schedule_restart()
    stdout, stderr = run.communicate()
    print(stdout + stderr)
    if run.returncode != 0 or "all passed" not in stdout:
        failed = True
sys.exit(1 if failed else 0)
