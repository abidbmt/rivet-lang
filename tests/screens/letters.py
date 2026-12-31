#!/usr/bin/env python3
"""Asks a real server how wide each letter of Roblox's fonts is.

    python3 tests/screens/letters.py

Runs letters.luau as a Luau execution task on the test place, and writes
compiler/src/standin/letters.luau, which `rivet story` lays text out with.

Which signs no font has comes from signs.txt, what signs.luau said on a player's
own Roblox: a server lacks fonts that a player's Roblox fetches, and would say
that ★ is missing too.
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))

ran = subprocess.run(
    [sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), os.path.join(HERE, "letters.luau")],
    capture_output=True, text=True,
)
fonts, sizes, beside, more = [], [], [], None


def quoted(text):
    """A text as Luau writes it between quotes."""
    for sign, written in ("\\", "\\\\"), ('"', '\\"'), ("\t", "\\t"), ("\n", "\\n"):
        text = text.replace(sign, written)
    return text


for line in ran.stdout.splitlines():
    what, _, rest = line.partition(" ")
    if what == "font":
        name, _, widths = rest.partition(" ")
        fonts.append((name, widths))
    elif what == "sizes":
        name, _, off = rest.partition(" ")
        # The old font is Arial, half as large again: screen.luau asks for that.
        if name != "Legacy":
            sizes.append((name, quoted("\n".join("\t".join(pair) for pair in json.loads(off)))))
    elif what == "beside":
        name, _, lines = rest.partition(" ")
        if name != "Legacy" and json.loads(lines):
            beside.append((name, quoted("\n".join(json.loads(lines)))))
    elif what == "more":
        more = rest
if ran.returncode != 0 or not fonts or not sizes or more is None:
    sys.exit(f"the letters were not measured:\n{ran.stdout}{ran.stderr}")
with open(os.path.join(HERE, "signs.txt")) as f:
    said = f.read().split("; lacks ")[1].split()
ranges = [[int(end, 16) for end in part.split("-")] for part in said]
lacks = " ".join(f"{r[0]}-{r[-1]}" for r in ranges if r[0] >= 0x2000 and not 0x3000 <= r[0] < 0x1F000)
with open(os.path.join(ROOT, "compiler", "src", "standin", "letters.luau"), "w") as f:
    f.write("-- How wide each letter from 32 to 126 is in each of Roblox's fonts, in 10,000ths of the text's size, and\n")
    f.write("-- other letters in BuilderSans, and the signs none of them has. Written by `python3 tests/screens/letters.py`, never by hand.\n")
    f.write("return {\n\tfonts = {\n")
    for name, widths in fonts:
        f.write(f'\t\t{name} = "{widths}",\n')
    f.write("\t},\n\t-- At each size from 5 to 60 the letters that are a pixel narrower than that, and those that are one wider.\n\tsizes = {\n")
    for name, off in sizes:
        f.write(f'\t\t{name} = "{off}",\n')
    f.write("\t},\n\t-- What is added to a letter's share where it stands before certain others: the number, then each letter and those.\n\tbeside = {\n")
    for name, lines in beside:
        f.write(f'\t\t{name} = "{lines}",\n')
    f.write(f'\t}},\n\tmore = "{more}",\n\tlacks = "{lacks}",\n}}\n')
print(f"{len(fonts)} fonts")
