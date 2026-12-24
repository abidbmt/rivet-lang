#!/usr/bin/env python3
"""A playtest restarted by a build, on a real Roblox server.

    python3 tests/roblox/live.py

It runs `rivet dev` on a small game that puts coins in the workspace and
syncs a var, takes two builds from it as Rivet's plugin does in a playtest,
three coins then five, and tests/roblox/live.luau puts each into a server of
the test place with the plugin's own `Sync.restart`, then runs the start
script the build sent, as Studio would run it. After the second run the
first run's coins and remotes must be gone, the place's own instances kept,
and the second run's there. A third save changes only a number the game reads
as it runs: `rivet dev` sends it without a model, the plugin's own `Sync.turn`
puts it into the running game, and nothing starts again. The panel with the
numbers is drawn too. Nothing is saved. Exits 1 if a check failed.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
from sync import Dev  # noqa: E402

GAME = """let COINS = {coins}
let SPEED = {speed}    -- studs a second

for i in 1..COINS {{
    Part(
        Name: "Coin",
        Anchored: true,
        Position: Vector3(i * 4, 3, 0),
        Parent: workspace,
    )
}}

synced var round = 1

every(0.1) {{
    workspace.SetAttribute("Speed", SPEED)
}}

client {{
    print("round {{round}}")
}}
"""


def main():
    subprocess.run(
        ["cargo", "build", "--release", "--quiet"],
        cwd=os.path.join(ROOT, "compiler"),
        check=True,
    )
    work = tempfile.mkdtemp(prefix="rivet-live-")
    plugins = os.path.join(work, "plugins")
    os.makedirs(plugins)
    game = os.path.join(work, "coins")
    os.makedirs(game)
    main_rivet = os.path.join(game, "main.rivet")
    with open(main_rivet, "w", encoding="utf-8") as f:
        f.write(GAME.format(coins=3, speed=2))
    sent = []
    dev = Dev(game, plugins)
    try:
        version, texts = dev.sync(0, 0)
        sent.append(texts[0])
        time.sleep(2)
        with open(main_rivet, "w", encoding="utf-8") as f:
            f.write(GAME.format(coins=5, speed=2))
        version, texts = dev.sync(version, 0)
        sent.append(texts[0])
        with open(main_rivet, "w", encoding="utf-8") as f:
            f.write(GAME.format(coins=5, speed=4))
        base = f"http://127.0.0.1:{dev.port}"
        with urllib.request.urlopen(
            f"{base}/sync?after={version}&good=0&playtest=1&starts=1&place=play", timeout=30
        ) as resp:
            build = json.loads(resp.read())
        print(f"  the save of a number: {build['said']!r}, starts {build['starts']}")
        if "model" in build or build["starts"] != 1:
            print("FAIL a save of only a number would start the match again")
            return 1
        with urllib.request.urlopen(f"{base}/numbers?after=0", timeout=30) as resp:
            sent.append(resp.read())
    finally:
        dev.stop()

    with open(os.path.join(HERE, "live.luau"), encoding="utf-8") as f:
        task = f.read()
    with open(os.path.join(ROOT, "compiler", "src", "sync", "plugin.luau"), encoding="utf-8") as f:
        task = task.replace("{{PLUGIN}}", f.read())
    with open(os.path.join(ROOT, "compiler", "src", "sync", "panel.luau"), encoding="utf-8") as f:
        task = task.replace("{{PANEL}}", f.read())
    task_path = os.path.join(work, "live.luau")
    with open(task_path, "w", encoding="utf-8") as f:
        f.write(task)
    input_path = os.path.join(work, "input")
    with open(input_path, "wb") as f:
        f.write(b"\0".join(sent))
    run = subprocess.run(
        [sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), task_path],
        env=dict(os.environ, RIVET_TASK_INPUT=input_path),
        capture_output=True,
        text=True,
    )
    print(run.stdout, end="")
    print(run.stderr, end="", file=sys.stderr)
    shutil.rmtree(work, ignore_errors=True)
    if run.returncode != 0 or "FAIL" in run.stdout or "passed" not in run.stdout:
        print("the playtest restart check failed")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
