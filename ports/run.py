#!/usr/bin/env python3
"""Runs a port, or its original, on real Roblox, and checks it prints the port's expected.out.

    python3 ports/run.py chickynoid port        # anvil place, then the game in the test place
    python3 ports/run.py chickynoid original    # the original, put together with its harness
    python3 ports/run.py chickynoid             # both

The original runs as one Luau file: the port's harness (`world.luau`), each file of `original/` as the
function `require` gives back, then the names the drive needs (below), then the drive (`play.luau`). The
port runs as `tools/roblox-run.py` runs any game. cargo test runs every port off Roblox (compiler/tests/ports.rs);
this is the run on Roblox, for the ports that use Roblox's own types, made by hand.
"""
import subprocess
import sys
from pathlib import Path

ports = Path(__file__).resolve().parent
root = ports.parent

# What each original needs to run on Roblox: its files in the order they are required, each as
# `<name> = (function() <file> end)()`, then the lines that name what the drive calls.
ORIGINALS = {
    "chickynoid": {
        "harness": "world.luau",
        "modules": [("script.Parent.MathUtils", "original/MathUtils.lua"),
                    ("local Simulation", "original/Simulation.lua")],
        "names": """local SIDE = 'original'
local function NEW(id) return Simulation.new(id) end
local function STEP(sim, cmd) sim:ProcessCommand(cmd) end
local function SAVE(sim) return sim:WriteState() end
local function LOAD(sim, saved) sim:ReadState(saved) end
""",
        "drive": "play.luau",
    },
}


def printed(text):
    """What the task printed, without roblox-run.py's lines around it."""
    lines = text.splitlines(True)
    start = lines.index("--- what the task printed ---\n") + 1
    end = max(i for i, line in enumerate(lines) if line == "---\n")
    # A game's run first says which Roblox and which place it ran on.
    if lines[start].startswith("Roblox ") and ", place " in lines[start]:
        start += 1
    return "".join(lines[start:end])


def check(name, which, out):
    out = printed(out)
    want = (ports / name / "expected.out").read_text()
    if out == want:
        print(f"{name} {which}: the {len(want.splitlines())} lines of expected.out, on Roblox")
        return True
    print(f"{name} {which}: not expected.out on Roblox")
    sys.stdout.writelines(out.splitlines(True)[:40])
    return False


def original(name):
    o = ORIGINALS[name]
    here = ports / name
    parts = [(here / o["harness"]).read_text()]
    for target, path in o["modules"]:
        parts.append(f"{target} = (function()\n{(here / path).read_text()}\nend)()\n")
    parts.append(o["names"])
    parts.append((here / o["drive"]).read_text())
    path = here / "build" / f"{name}-original.luau"
    path.parent.mkdir(exist_ok=True)
    path.write_text("".join(parts))
    run = subprocess.run([sys.executable, str(root / "tools/roblox-run.py"), str(path)], capture_output=True, text=True)
    if run.returncode != 0:
        print(run.stdout + run.stderr)
        return False
    return check(name, "original", run.stdout)


def port(name):
    here = ports / name
    anvil = [str(root / "compiler/target/release/anvil")]
    if not Path(anvil[0]).exists():
        anvil = ["cargo", "run", "--release", "--quiet", "--manifest-path", str(root / "compiler/Cargo.toml"), "--"]
    subprocess.run([*anvil, "place", str(here)], check=True, capture_output=True)
    run = subprocess.run([sys.executable, str(root / "tools/roblox-run.py"), str(here)], capture_output=True, text=True)
    if run.returncode != 0:
        print(run.stdout + run.stderr)
        return False
    return check(name, "port", run.stdout)


if __name__ == "__main__":
    if len(sys.argv) not in (2, 3) or sys.argv[1] not in ORIGINALS:
        sys.exit(f"usage: python3 ports/run.py <{'|'.join(ORIGINALS)}> [original|port]")
    name = sys.argv[1]
    sides = sys.argv[2:] or ["original", "port"]
    ok = all([original(name) if s == "original" else port(name) for s in sides])
    sys.exit(0 if ok else 1)
