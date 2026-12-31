#!/usr/bin/env python3
"""Compares Rivet's layout of a screen with Roblox's own.

    python3 tests/screens/check.py [trees] [seed] [shown]

Lays screens as somebody would write them (written.luau) and random ones
(trees.luau) out on a real server, thousands of small ones with what grows and
what scrolls (grown.luau) or what a list puts in order (ordered.luau), thousands
of labels in six fonts (labels.luau) and of those that grow (texts.luau), 4,000
texts of many languages in every font (words.luau), 6,000 in boxes that may be
narrower than their words (narrow.luau), 4,000 labels that grow against walls
(walls.luau), 3,000 lists of them that wrap or share their room (chips.luau),
2,400 texts with marks in them (tagged.luau) and 3,000 that may be cut off
(truncated.luau), by its engine and by compiler/src/standin/screen.luau, and
lists where they differ, by as little as a pixel.
Exits 1 when more than 2 written screens in 100 do, 7 objects of the random ones,
0.5 small cases or lists, 3 lists of labels or texts with marks, or 1 label or
text of any other kind. On 2026-12-31, on Roblox 0.753, it was 0, 5.8, 0, 0,
1.5 (lists of labels), 2 (marks), 0.2 (labels), 0 (that grow), 0.3 (languages),
0.3 (narrow), 0 (walls) and 0 (cut off). Of the small cases 27 in 100 aren't
known, of the lists 20, of those of labels 6, of the texts with marks 30, of the
random screens 6, of the texts of many languages 6 and of the written screens
none: why, `screen.luau` says (`unsure`).
"""
import concurrent.futures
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
marks = re.search(r"^\t-- A rich text without its marks.*?^\tfunction S\.marked\(.*?^\tend$", read(STANDIN, "worked.luau"), re.M | re.S)
if marks is None:
    sys.exit("worked.luau has no `S.marked` any more, which screen.luau needs: give it what it needs now")
before = f"""local RIVET_S = {{ Enum = Enum, Vector2 = Vector2, UDim2 = UDim2, Font = Font }}
function RIVET_S{scrolled[1]}
do local S = RIVET_S {marks[0]} end
local RIVET_LAY = (function() {read(STANDIN, "screen.luau")} end)()(RIVET_S, (function() {read(STANDIN, "letters.luau")} end)(), function() {read(STANDIN, "marks.luau")} end)
local RIVET_TREES, RIVET_SEED, RIVET_SHOW = {int(trees)}, {int(seed)}, {int(shown)}
"""


def laid_out(name, says):
    """What the file `name` printed on Roblox, and the numbers that `says` finds in it."""
    with tempfile.TemporaryDirectory() as folder:
        task = os.path.join(folder, name)
        with open(task, "w") as f:
            f.write(before + read(HERE, "loaded.luau") + read(HERE, name))
        ran = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), task], capture_output=True, text=True)
    printed = ran.stdout.split("--- what the task printed ---\n", 1)[-1].split("\n---\n", 1)[0]
    said = re.search(says, printed)
    if ran.returncode != 0 or said is None:
        sys.exit(f"{name} was not laid out on Roblox:\n{ran.stdout}{ran.stderr}")
    return printed, [int(n) for n in said.groups()]


with concurrent.futures.ThreadPoolExecutor() as both:
    by_chance = both.submit(laid_out, "trees.luau", r"(\d+) objects, (\d+) in another place or size; (\d+) texts, (\d+) of another")
    small = both.submit(laid_out, "grown.luau", r"(\d+) small cases, (\d+) otherwise")
    ordered = both.submit(laid_out, "ordered.luau", r"(\d+) lists and shapes, (\d+) otherwise")
    grown_texts = both.submit(laid_out, "texts.luau", r"(\d+) labels that grow, (\d+) otherwise")
    in_boxes = both.submit(laid_out, "labels.luau", r"(\d+) labels, (\d+) of another size")
    written = both.submit(laid_out, "written.luau", r"(\d+) of (\d+) screens, (\d+) not known")
    by_language = both.submit(laid_out, "words.luau", r"(\d+) texts of many languages, (\d+) otherwise")
    narrow = both.submit(laid_out, "narrow.luau", r"(\d+) texts in narrow boxes, (\d+) otherwise")
    walls = both.submit(laid_out, "walls.luau", r"(\d+) labels in small rooms, (\d+) otherwise")
    chips = both.submit(laid_out, "chips.luau", r"(\d+) rows of texts, (\d+) otherwise")
    tagged = both.submit(laid_out, "tagged.luau", r"(\d+) texts with marks, (\d+) otherwise")
    truncated = both.submit(laid_out, "truncated.luau", r"(\d+) texts that may be cut, (\d+) otherwise")
for one in (by_chance, small, ordered, grown_texts, in_boxes, written, by_language, narrow, walls, chips, tagged, truncated):
    print(one.result()[0])
objects, wrong, texts, off = by_chance.result()[1]
cases, otherwise = small.result()[1]
labels, unlike = in_boxes.result()[1]
elsewhere, screens, unknown = written.result()[1]
lists, unordered = ordered.result()[1]
growing, ungrown = grown_texts.result()[1]
words, unread = by_language.result()[1]
held, unheld = narrow.result()[1]
walled, unwalled = walls.result()[1]
rows, unlisted = chips.result()[1]
marked, unmarked = tagged.result()[1]
long, uncut = truncated.result()[1]
sys.exit(
    1
    if wrong > objects * 0.07
    or off > texts * 0.06
    or otherwise > cases * 0.005
    or unordered > lists * 0.005
    or max(unlike / labels, ungrown / growing, unread / words, unheld / held, unwalled / walled, uncut / long) > 0.01
    or max(unlisted / rows, unmarked / marked) > 0.03
    or elsewhere + unknown > screens * 0.02
    else 0
)
