#!/usr/bin/env python3
"""Compares Rivet's layout of a screen with Roblox's own.

    python3 tests/screens/check.py [trees] [seed] [shown]

Lays random screens out on a real server, by its engine and by
compiler/src/standin/screen.luau, and lists where they differ. Exits 1 when
more than 8 objects in 100 do: 6 did on 2026-12-24, on Roblox 0.751, most of
them children sized by a share of a parent that is itself sized by them.
"""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
STANDIN = os.path.join(ROOT, "compiler", "src", "standin")
trees, seed, shown = (sys.argv[1:] + ["300", "1", "6"][len(sys.argv) - 1:])[:3]


def read(*path):
    with open(os.path.join(*path)) as f:
        return f.read()


# What the layout takes from the test server itself.
scrolled = re.search(r"^function S(\.scrolled\(.*?^end)$", read(STANDIN, "server.luau"), re.M | re.S)
if scrolled is None:
    sys.exit("server.luau has no `function S.scrolled` at the left any more, which screen.luau needs: give it what it needs now")
text = f"""local RIVET_S = {{ Enum = Enum, Vector2 = Vector2, UDim2 = UDim2 }}
function RIVET_S{scrolled[1]}
local RIVET_LAY = (function() {read(STANDIN, "screen.luau")} end)()(RIVET_S, (function() {read(STANDIN, "letters.luau")} end)())
local RIVET_TREES, RIVET_SEED, RIVET_SHOW = {int(trees)}, {int(seed)}, {int(shown)}
{read(HERE, "trees.luau")}"""
with tempfile.TemporaryDirectory() as folder:
    task = os.path.join(folder, "trees.luau")
    with open(task, "w") as f:
        f.write(text)
    ran = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), task], capture_output=True, text=True)
printed = ran.stdout.split("--- what the task printed ---\n", 1)[-1].split("\n---\n", 1)[0]
print(printed)
said = re.search(r"(\d+) objects, (\d+) in another place or size; (\d+) texts, (\d+) of another", printed)
if ran.returncode != 0 or said is None:
    sys.exit(f"the screens were not laid out on Roblox:\n{ran.stdout}{ran.stderr}")
objects, wrong, texts, off = map(int, said.groups())
sys.exit(1 if wrong > objects * 0.08 or off > texts * 0.08 else 0)
