#!/usr/bin/env python3
"""Asks Rivet's stand-in server and a real one the same questions.

    python3 tests/standin/check.py

Runs probe.luau and math.luau on real Roblox, each as a Luau execution task on
the test place (tools/roblox-run.py), and on the stand-in (`rivet standin`),
then lists every answer that differs. Roblox's answers are written to
probe.roblox and math.roblox, which `cargo test` compares the stand-in with,
off the network. Exits 1 when an
answer differs.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
PROBES = ["probe", "math", "calls"]


def answers(text):
    """Each answer, without where an error was raised, which names a different
    file on each side, and without what Roblox's Output says beside them."""
    return [
        re.sub(r"^([^=]*= (?:stops: )?)\S*:\d+: ", r"\1", line)
        for line in text.splitlines()
        if not line.startswith(("[ERROR] ", "[WARNING] ", "    "))
    ]


def check(name):
    """How many answers of one file of questions differ."""
    probe = os.path.join(HERE, name + ".luau")
    ran = subprocess.run(
        [sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), probe],
        capture_output=True, text=True,
    )
    printed = ran.stdout.split("--- what the task printed ---\n", 1)[-1].split("\n---\n", 1)[0]
    roblox = answers(printed)
    if ran.returncode != 0 or not roblox:
        sys.exit(f"{name}.luau did not run on Roblox:\n{ran.stdout}{ran.stderr}")
    with open(os.path.join(HERE, name + ".roblox"), "w") as f:
        f.write("\n".join(roblox) + "\n")

    local = subprocess.run(
        ["cargo", "run", "--quiet", "--", "standin", probe],
        cwd=os.path.join(ROOT, "compiler"), capture_output=True, text=True,
    )
    stand_in = answers(local.stdout)
    if not stand_in:
        sys.exit(f"{name}.luau did not run on the stand-in:\n{local.stderr}")
    differ = 0
    for i in range(max(len(roblox), len(stand_in))):
        a = roblox[i] if i < len(roblox) else "(nothing)"
        b = stand_in[i] if i < len(stand_in) else "(nothing)"
        if a != b:
            differ += 1
            print(f"Roblox:   {a}\nstand-in: {b}\n")
    print(f"{name}: {len(roblox)} answers, {differ} differ")
    return differ


sys.exit(1 if sum(check(name) for name in PROBES) else 0)
