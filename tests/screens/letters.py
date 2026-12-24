#!/usr/bin/env python3
"""Asks a real server how wide each letter of Roblox's fonts is.

    python3 tests/screens/letters.py

Runs letters.luau as a Luau execution task on the test place, and writes
compiler/src/standin/letters.luau, which `rivet story` lays text out with.
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))

ran = subprocess.run(
    [sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), os.path.join(HERE, "letters.luau")],
    capture_output=True, text=True,
)
fonts, more, lacks = [], None, None
for line in ran.stdout.splitlines():
    what, _, rest = line.partition(" ")
    if what == "font":
        name, _, widths = rest.partition(" ")
        fonts.append((name, widths))
    elif what == "more":
        more = rest
    elif what == "lacks":
        lacks = rest
if ran.returncode != 0 or not fonts or more is None or lacks is None:
    sys.exit(f"the letters were not measured:\n{ran.stdout}{ran.stderr}")
with open(os.path.join(ROOT, "compiler", "src", "standin", "letters.luau"), "w") as f:
    f.write("-- How wide each letter from 32 to 126 is in each of Roblox's fonts, in 10,000ths of the text's size, and\n")
    f.write("-- other letters in BuilderSans, and the signs none of them has. Written by `python3 tests/screens/letters.py`, never by hand.\n")
    f.write("return {\n\tfonts = {\n")
    for name, widths in fonts:
        f.write(f'\t\t{name} = "{widths}",\n')
    f.write(f'\t}},\n\tmore = "{more}",\n\tlacks = "{lacks}",\n}}\n')
print(f"{len(fonts)} fonts")
