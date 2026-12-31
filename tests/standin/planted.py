#!/usr/bin/env python3
"""Plants faults in answers that are right, and fails when one of the three that compare them lets a fault through.

    python3 tests/standin/planted.py

Until 2026-12-31 `outside.py` only looked for each of Roblox's lines among ours. So an event fired twice, two events in
the wrong order, a missing one and an error after the last answer all passed, and real faults of the stand-in hid there.
`check.py` and `wrong_answers` in compiler/tests/cases.rs had the same hole. Needs neither Rivet nor the network."""
import sys

import check
import outside

RIGHT = ["a 1", "fired A", "fired B", "fired C", "end ok"]
STOPS = "[error] ./task.luau:9: attempt to index nil with 'x'"
GAP = [outside.GAP + "has no `Folder:Fly`", "[error] the stand-in server has no `Folder:Fly`"]
FAULTS = {
    "an event fired twice": [*RIGHT[:2], "fired A", *RIGHT[2:]],
    "the last event fired twice": [*RIGHT, "end ok"],
    "two events in the other order": ["a 1", "fired B", "fired A", "fired C", "end ok"],
    "an event that comes last": ["a 1", "fired B", "fired C", "end ok", "fired A"],
    "everything the other way round": RIGHT[::-1],
    "an event that never comes": [*RIGHT[:2], *RIGHT[3:]],
    "an event that Roblox hasn't": [*RIGHT[:2], "more 7", *RIGHT[2:]],
    "an error after the last answer": [*RIGHT, STOPS],
    "an error in the middle": [*RIGHT[:2], STOPS],
    "an error before the first answer": [STOPS],
    "no answer at all": [],
    "another value": ["a 2", *RIGHT[1:]],
    "another first word": ["b 1", *RIGHT[1:]],
    "an event that never comes, above a gap": ["a 1", "fired B", *GAP],
    "two in the other order, above a gap": ["fired A", "a 1", "fired B", *GAP],
    "never ends": [*RIGHT[:3], "--late--"],
}
# And what isn't wrong has to stay so: the comparer that calls everything wrong finds every fault too.
FINE = {
    "the same": (RIGHT, 0),
    "the last digit of a number": (["a 1.0000001", *RIGHT[1:]], 0),
    "stops at a gap, and says so": ([*RIGHT[:3], *GAP], 0),
    "a warning in the log": ([*RIGHT[:2], "[warning] argument #1 expects a string", *RIGHT[2:]], 0),
    "an answer that Roblox gives now so, now so": ([*RIGHT[:2], "took 3 frames", *RIGHT[2:]], 1),
}
# Questions with a name, as `check.py` and the Rust test have them.
ASKED = ["one = 1", "two = 2", "three = 3"]
NAMED = {
    "another value": ["one = 1", "two = 5", "three = 3"],
    "two in the other order": ["two = 2", "one = 1", "three = 3"],
    "one that never comes": ["one = 1", "three = 3"],
    "one that Roblox hasn't": [*ASKED, "four = 4"],
    "one given twice": [*ASKED, "three = 3"],
    "an error after the last answer": [*ASKED, STOPS],
}


def main():
    through = []
    for name, ours in FAULTS.items():
        if not outside.compare(RIGHT, ours)[1]:
            through.append(f"outside.py: {name}")
    for name, (ours, unsteady) in FINE.items():
        if wrong := outside.compare(RIGHT, ours, unsteady)[1]:
            through.append(f"outside.py calls this wrong: {name}: {wrong}")
    if not outside.compare(RIGHT, [*RIGHT, "took 3 frames", "took 4 frames"], 1)[1]:
        through.append("outside.py: more answers than the record left out")
    # One file whose answers are held to Roblox's by their questions, and one line by line.
    for file in ("types", "calls"):
        for name, ours in NAMED.items():
            try:
                found = check.differing(file, "\n".join(ASKED), "\n".join(ours))[0]
            except SystemExit as stops:  # two answers to one question
                found = str(stops)
            if not found:
                through.append(f"check.py, {file}: {name}")
        if wrong := check.differing(file, "\n".join(ASKED), "\n".join(ASKED))[0]:
            through.append(f"check.py, {file}, calls this wrong: the same: {wrong}")
    print("\n".join(through) or f"{len(FAULTS) + 2 * len(NAMED) + 1} planted faults, each found; {len(FINE) + 2} right answers, each taken")
    sys.exit(1 if through else 0)


if __name__ == "__main__":
    main()
