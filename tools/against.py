#!/usr/bin/env python3
"""Names the parts of the framework that were never tried against Roblox's own.

    python3 tools/against.py

The list is framework/against-roblox.md. Four of the largest parts stood there untried until 28 December 2026, and for one
of them a trial had been promised in writing: a promise in a text stops nobody. `wrong()` is for stale.py: a part that the
page doesn't name, one that it names and that is gone, and a row without a day.
"""

import glob
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAGE = "framework/against-roblox.md"
NAME = re.compile(r"`([a-z_]+)`")


def read():
    """The table's rows, each with its parts, and the parts named below it."""
    rows, others = [], []
    with open(os.path.join(ROOT, PAGE), encoding="utf-8") as page:
        for n, line in enumerate(page, 1):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if line.startswith("| `") and len(cells) == 4:
                rows.append((n, NAME.findall(cells[0]), cells))
            elif line.startswith("**") and ":** `" in line:
                others += NAME.findall(line.split(":**", 1)[1])
    return rows, others


def wrong():
    rows, others = read()
    named = [p for _, parts, _ in rows for p in parts] + others
    there = {os.path.basename(f)[:-len(".rivet")] for f in glob.glob(os.path.join(ROOT, "framework", "*.rivet"))}
    for part in sorted(there - set(named)):
        yield f"{PAGE}: framework/{part}.rivet stands nowhere in it: does Roblox have the same, and was it tried?"
    for part in sorted(set(named) - there):
        yield f"{PAGE}: there is no framework/{part}.rivet"
    for n, _, cells in rows:
        if cells[2] != "not yet" and not re.search(r"\d+ [A-Z][a-z]+ 20\d\d", cells[2]):
            yield f"{PAGE}:{n}: `not yet`, or the day of the trial"


if __name__ == "__main__":
    for line in wrong():
        print(line)
    waiting = [cells for _, _, cells in read()[0] if cells[2] == "not yet"]
    print(f"{len(waiting)} never ran against Roblox's own. They are only repaired until they did:")
    for ours, theirs, _, what in waiting:
        print(f"  {ours}\n      Roblox's: {theirs}. {what}")
