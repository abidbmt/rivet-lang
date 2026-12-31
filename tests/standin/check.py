#!/usr/bin/env python3
"""Asks Rivet's stand-in server and a real one the same questions.

    python3 tests/standin/check.py [name ...]

Runs probe.luau and the others of PROBES on real Roblox, each as a Luau execution task on
the test place (tools/roblox-run.py), and on the stand-in (`rivet standin`),
then lists every answer that differs. Roblox's answers are written to
probe.roblox and its like, which `cargo test` compares the stand-in with, off
the network. Exits 1 when an answer differs. With $RIVET set, that Rivet answers and none is built.

Roblox is asked in an empty game as `rivet place` makes one: the version `empty` of our private place
(tools/roblox-test-place.json; `tools/roblox-values.py --begins` makes a new one), or $RIVET_PLACE_VERSION's, if that is set.
"""
import itertools
import json
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
if "RIVET_PLACE_VERSION" not in os.environ:
    with open(os.path.join(ROOT, "tools", "roblox-test-place.json")) as f:
        place = json.load(f)
    os.environ.update(RIVET_UNIVERSE_ID=str(place["universe"]), RIVET_PLACE_ID=str(place["scratch"]), RIVET_PLACE_VERSION=str(place["empty"]))
PROBES = [
    "probe", "math", "calls", "random", "yields", "deep", "states", "light", "taglife", "roots", "move", "beside", "loads", "invokes",
    "thin", "dead", "tweened", "tracks", "acted", "focus", "cursor", "pages", "leaves", "posted", "tag_order", "stopped",
]
# These ask our game's own place: elsewhere a new server has room for fewer requests to its data stores.
IN_THE_GAME = ["calls"]
# Of these the stand-in may also answer that it doesn't know, which is an honest answer.
OR_SAYS_SO = [
    "properties", "order", "json", "saves", "worked", "types", "called", "texts", "ground", "surface",
    "games", "casts", "parents", "begins", "singles", "wrongly", "made", "sounds", "stored", "limited", "tagged", "stats", "fields",
    "strays", "forgotten", "learned",
]
# These begin with head.luau. What is known to be otherwise there stands in otherwise.txt, each with its reason.
HEADED = [
    "wakes", "instances", "tweens", "library", "values", "letters", "pivots", "screens", "services", "odd", "clones",
    "clocks", "chance", "daily", "shops", "turns", "fights", "numbers", "kinds", "nearest", "rigs", "ends", "places",
    "edges", "named", "reasons", "tried", "everyday", "fans", "boxes", "tables", "small", "heard", "turned", "odds", "bent", "rounds", "reset", "rights", "marks", "miscalled",
    "canvas", "ordered",
]
OR_SAYS_SO += HEADED
if twice := {n for n in OR_SAYS_SO + PROBES if (OR_SAYS_SO + PROBES).count(n) > 1}:
    sys.exit(f"two files of questions are called {twice}: which one is the older?")
# And in these the last digit of a number may be off by one.
ROUNDED = ["surface", "games", "casts"] + HEADED


def keyed(text):
    """Each answer by its question, without where in the file an error was raised and without what the logs say."""
    out = {}
    # Not `splitlines`, which also ends a line at characters an answer may hold.
    for line in text.split("\n"):
        if line.startswith(("[", " ", "\t")) or " =" not in line:
            continue
        key, _, answer = re.sub(r"(?:(?:\./)?(?:\w+/)*\w+\.luau|TaskScript):\d+: ", "", line).partition(" =")
        if key in out:
            sys.exit(f"two questions are called {key!r}")
        out[key] = answer.strip()
    return out


def same(roblox, ours, rounded):
    """Whether two answers are the same, where `rounded` numbers may differ by one in their last digit."""
    a, b = roblox.split(" "), ours.split(" ")

    def near(x, y):
        x, y = (re.fullmatch(r"-?\d+\.(\d+)", v) for v in (x, y))
        return x and y and len(x[1]) == len(y[1]) and abs(float(x[0]) - float(y[0])) < 1.5 * 10 ** -len(x[1])

    def about(x, y):
        """`~36/32,`: whole numbers that hang on how long Roblox's frames took. The question says so with its `~`."""
        x, y = ((v, re.findall(r"\d+", v)) if re.fullmatch(r"\|?~\d+(/\d+)*,?", v) else None for v in (x, y))
        return x and y and len(x[1]) == len(y[1]) and all(abs(int(p) - int(q)) <= 5 for p, q in zip(x[1], y[1]))

    return roblox == ours or rounded and len(a) == len(b) and all(x == y or near(x, y) or about(x, y) for x, y in zip(a, b))


def otherwise(name):
    """The questions of one file whose answer is known to differ."""
    with open(os.path.join(HERE, "otherwise.txt")) as f:
        rows = [line.rstrip("\n").split(" :: ") for line in f if " :: " in line]
    return {question for file, question, _ in rows if file == name}


def whole(name):
    """The path of a file of questions as it is run, with its beginning."""
    probe = os.path.join(HERE, name + ".luau")
    if name not in HEADED:
        return probe
    made = os.path.join(tempfile.mkdtemp(prefix="rivet-asks-"), name + ".luau")
    with open(made, "w") as out:
        for part in (os.path.join(HERE, "head.luau"), probe):
            with open(part) as f:
                out.write(f.read())
    return made


def answers(text):
    """Each answer, without where an error was raised, which names a different
    file on each side, and without what Roblox's Output says beside them."""
    return [
        re.sub(r"^([^=]*= (?:stops: )?)\S*:\d+: ", r"\1", line)
        for line in text.removesuffix("\n").split("\n")
        if not line.lower().startswith(("[error] ", "[warning] ", "    "))
    ]


def check(name):
    """How many answers of one file of questions differ."""
    probe = whole(name)
    ran = subprocess.run(
        [sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), probe],
        capture_output=True, text=True,
        env={k: v for k, v in os.environ.items() if name not in IN_THE_GAME or k not in ("RIVET_PLACE_ID", "RIVET_PLACE_VERSION")},
    )
    printed = ran.stdout.split("--- what the task printed ---\n", 1)[-1].split("\n---\n", 1)[0]
    built = os.environ.get("RIVET")
    local = subprocess.run(
        [built, "standin", probe] if built else ["cargo", "run", "--quiet", "--", "standin", probe],
        cwd=os.path.join(ROOT, "compiler"), capture_output=True, text=True,
    )
    loose = name in OR_SAYS_SO
    roblox, stand_in = (keyed if loose else answers)(printed), (keyed if loose else answers)(local.stdout)
    if ran.returncode != 0 or not roblox:
        sys.exit(f"{name}.luau did not run on Roblox:\n{ran.stdout}{ran.stderr}")
    with open(os.path.join(HERE, name + ".roblox"), "w") as f:
        f.write("\n".join(f"{q} = {a}" for q, a in roblox.items()) if loose else "\n".join(roblox))
        f.write("\n")
    if not stand_in:
        sys.exit(f"{name}.luau did not run on the stand-in:\n{local.stderr}")
    if loose:
        pairs = [(f"{q} = {a}", f"{q} = {stand_in.get(q, '(nothing)')}") for q, a in roblox.items()]
    else:
        pairs = list(itertools.zip_longest(roblox, stand_in, fillvalue="(nothing)"))
    differ, unknown = 0, 0
    known = otherwise(name)
    for a, b in pairs:
        if a.partition(" =")[0] in known:
            continue
        if loose and not same(a, b, name in ROUNDED) and "the stand-in" in b:
            unknown += 1
        elif not same(a, b, name in ROUNDED):
            differ += 1
            print(f"Roblox:   {a}\nstand-in: {b}\n")
    print(f"{name}: {len(roblox)} answers, {differ} differ" + (f", {unknown} times it says that it doesn't know" if loose else ""))
    return differ


if __name__ == "__main__":
    asked = sys.argv[1:] or PROBES + OR_SAYS_SO
    sys.exit(1 if sum([check(name) for name in asked]) else 0)
