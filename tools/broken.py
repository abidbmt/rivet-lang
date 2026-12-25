#!/usr/bin/env python3
"""Whether a game's tests notice when the game is broken.

    python3 tools/broken.py examples/racer                 twenty breaks, chosen by chance
    python3 tools/broken.py examples/racer --breaks 60 --seed 7
    python3 tools/broken.py examples/racer --only JUMP     all breaks of a line or a file with this in it
    python3 tools/broken.py examples/racer --list          what it could break, and breaks nothing
    python3 tools/broken.py examples/farm --each 10        a test that works longer than this is given up: 60 without it

In a copy of the game it swaps two keys, leaves out a sound or a call, or sets a number to nothing or tenfold, one
such break at a time. It runs the game's tests on each, and lists those that no test noticed. A line that no test
runs needs no try. The same seed breaks the same things, as long as the game's code stays.

A break that no player would notice is no gap in the tests. `tools/broken/<game>.txt` names those, a line each,
and they are left out from then on:

    log.rivet: only measures, with MEASURE on
    numbers.rivet STEER_MOST: holds back only a car that hardly rolls

It needs `cargo build --release` in compiler/, or the rivet in $RIVET, and the Luau of `sh tools/build-luau.sh`.
"""

import argparse
import concurrent.futures
import os
import random
import re
import signal
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from copied import copy_game

ROOT = Path(__file__).resolve().parents[1]
RIVET = os.environ.get("RIVET") or str(ROOT / "compiler/target/release/rivet")
LUAU = os.environ.get("RIVET_LUAU") or str(
    Path(os.environ.get("RIVET_LUAU_HOME") or Path.home() / ".cache/rivet-luau")
    / (ROOT / "tools/luau-version").read_text().strip()
    / "build/luau"
)

KINDS = ("keys", "sound", "number", "call")
NUMBER = r"-?\d[\d_]*(?:\.\d+)?"
NAMED = re.compile(rf"^(?:pub )?(?:client )?(?:let|var) (\w+)(?:: \w+)? = ({NUMBER})(?=\s*(?:--.*)?$)")
FIELD = re.compile(rf"\b([a-z_]\w*): ({NUMBER})(?=\s*[,)]|\s*$)")
CALL = re.compile(r"^(\s+)(?:([\w.()]+) => )?((?:await )?[a-z_][\w.!?]*\(.*\))$")

# What only a test, a maker or nobody sees.
TELLS = ("print", "warn", "assert", "expect", "error", "note")
SOUNDS = ("play", "play_shot", "say_aloud")

GIVEN_UP = "broken.py gave this test up"

# What runs each test in Luau's place. A test says how it went in the line below `--rivet--`, and 152 is what a shell
# says of a program that had no time left.
SHORT = """#!/bin/sh
if [ -n "$BROKEN_UNTIL" ] && [ -e "$BROKEN_UNTIL" ]; then
    echo "{given_up}" >&2
    exit 1
fi
said=$(mktemp)
({limit}exec "{luau}" "$@") > "$said"
code=$?
cat "$said"
[ $code = 152 ] && echo "{given_up}" >&2
if [ -n "$BROKEN_UNTIL" ] && grep -A1 -e '^--rivet--$' "$said" | grep -qE '^(error|expect)'; then
    touch "$BROKEN_UNTIL"
fi
rm -f "$said"
exit $code
"""


class Break:
    def __init__(self, kind, file, line, what, name, edits, of=None):
        self.kind, self.file, self.line, self.what, self.name, self.edits = kind, file, line, what, name, edits
        self.place = (file, of or line)  # a whole table of numbers is one place

    def __str__(self):
        return f"{self.file}:{self.line}: {self.what}"


def items(lines):
    """Each line's number with the line that began its top-level item."""
    head = ""
    for n, line in enumerate(lines):
        if line and not line[0].isspace() and line[0] not in ")]}-":
            head = line
        yield n, line, head


def swapped(line):
    """W for S and A for D in the first four keys that one action has."""
    found = re.search(r"@keys\(\((\.\w+), (\.\w+)(?:, (\.\w+), (\.\w+))?\)", line)
    if not found:
        return None
    a, b, c, d = found.groups()
    new = f"@keys(({a}, {d}, {c}, {b})" if c else f"@keys(({b}, {a})"
    return line.replace(found[0], new, 1), f"{b} and {d or a} swapped"


TEST = re.compile(r"(test|bench|story|test fn|@only)\b")


def breaks_in(file, text):
    lines = text.split("\n")
    if sum(bool(TEST.match(head)) for _, _, head in items(lines)) > len(lines) * 0.3:
        return  # a file of tests: what else is in it helps them
    actions = []
    depth = 0  # of brackets that began on an earlier line: a call in there is part of another
    for n, line, head in items(lines):
        inside, code = depth, re.sub(r'"(?:\\.|[^"\\])*"', '""', line).split("--")[0]
        depth = max(depth + sum(code.count(c) for c in "([") - sum(code.count(c) for c in ")]"), 0)
        if TEST.match(head) or not code.strip():
            continue

        if "input struct" in head:
            if new := swapped(line):
                yield Break("keys", file, n + 1, new[1], head.split()[-2], {n: new[0]})
            elif found := re.search(r"@keys\((\.\w+)", line):
                if actions and actions[-1][2] == head and actions[-1][1] != found[1]:
                    before, key, _ = actions[-1]
                    edits = {n: line.replace(found[1], key, 1), before: lines[before].replace(key, found[1], 1)}
                    yield Break("keys", file, n + 1, f"{key} and {found[1]} swapped", head.split()[-2], edits)
                actions.append((n, found[1], head))
            continue

        for found in [NAMED.match(line)] if NAMED.match(line) else FIELD.finditer(code) if re.match(r"(pub )?(client )?let \w", head) else []:
            name, number = found.groups()
            of = re.search(r"(?:let|var) (\w+)", head)[1]
            for new in ("0", str(round(float(number.replace("_", "")) * 10, 6)).removesuffix(".0")):
                if float(new) != float(number.replace("_", "")):
                    edit = line[: found.start(2)] + new + line[found.end(2) :]
                    kind = "sound" if name == "loud" and new == "0" else "number"
                    yield Break(kind, file, n + 1, f"{name} from {number} to {new}", name if name == of else f"{of} {name}", {n: edit}, of)

        found = CALL.match(code.rstrip())
        if found and inside == 0 and code.count("(") == code.count(")"):
            indent, arm, call = found.groups()
            name = re.match(r"(?:await )?([\w.!?]+)", call)[1]
            if name.split(".")[-1].strip("!?") not in TELLS:
                kind = "sound" if name in SOUNDS else "call"
                yield Break(kind, file, n + 1, f"left out: {line.strip()[:90]}", name, {n: f"{indent}{arm} => {{}}" if arm else ""})


def every_break(game):
    known = Path(ROOT / "tools/broken" / f"{game.name}.txt")
    known = [line.split(":")[0].split() for line in known.read_text().splitlines() if line.strip() and line[0] != "#"] if known.exists() else []
    for path in sorted(game.glob("*.rivet")):
        for one in breaks_in(path.name, path.read_text()):
            if not any(k[0] == one.file and (len(k) == 1 or " ".join(k[1:]) in (one.name, *one.name.split())) for k in known):
                yield one


def mixed(breaks, seed):
    """By turns a key, a sound, a number and a call, each by chance, and no place twice before all had their turn."""
    luck = random.Random(seed)
    piles = [[b for b in breaks if b.kind == kind] for kind in KINDS]
    order = []
    for pile in piles:
        luck.shuffle(pile)
        seen, first, later = set(), [], []
        for one in pile:
            (later if one.place in seen else first).append(one)
            seen.add(one.place)
        pile[:] = first + later
    while any(piles):
        order += [pile.pop(0) for pile in piles if pile]
    return order


def run_tests(folder, seconds, luau, *also, until=None):
    """The names of the tests that failed, or None when the game no longer compiles, and what the run said.

    With a file in `until`, which `short_luau` makes when a test fails, no more tests start after the first that fails."""
    env = dict(os.environ, RIVET_LUAU=luau, BROKEN_UNTIL=str(until or ""))
    p = subprocess.Popen([RIVET, "test", folder, *also], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=env, start_new_session=True)
    try:
        out, _ = p.communicate(timeout=seconds)
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        p.communicate()
        return ["they never ended"], ""
    if not re.search(r"^\d+ tests?: ", out, re.M):
        return None, out
    # A test that was given up says nothing of the game.
    ends = re.split(r"^(?=ok    |FAIL  |\d+ tests?: )", out, flags=re.M)
    failed = [end.split("\n")[0][6:] for end in ends if end.startswith("FAIL  ") and GIVEN_UP not in end]
    return failed or (["the run"] if p.returncode and "\nFAIL  " not in "\n" + out else []), out


def short_luau(at, seconds):
    """A Luau that gives a test up after so many seconds of work, which don't count while it waits for its turn."""
    path = Path(at) / "luau"
    path.write_text(SHORT.format(limit=f"ulimit -S -t {seconds} && " if seconds else "", luau=LUAU, given_up=GIVEN_UP))
    path.chmod(0o755)
    return str(path)


def never_run(game, out):
    """The lines that no test ran, as `--coverage` lists them: on the server, and on the players' sides."""
    sides = [set(), set()]
    side = None
    for line in out.splitlines():
        if "coverage: " in line:
            side = sides["players' sides" in line]
        elif side is not None and (found := re.match(r"  ([\w/]+\.rivet):(\d+)(?:-(\d+))?  ", line)):
            file, first, last = found.groups()
            side.update((file, n) for n in range(int(first), int(last or first) + 1))
    server, players = sides

    # A line that is on both sides, and listed on one, may have run on the other: then it is tried.
    unrun = server & players
    for path in game.glob("*.rivet"):
        for n, _, head in items(path.read_text().split("\n")):
            at = (path.name, n + 1)
            if at in players and re.match(r"(pub )?client\b", head):
                unrun.add(at)
    return unrun


def tried(game, one, at, seconds, luau):
    folder = Path(at) / re.sub(r"\W+", "-", str(one))[:80]
    copy_game(game, folder)
    path = folder / one.file
    lines = path.read_text().split("\n")
    for n, new in one.edits.items():
        lines[n] = new
    path.write_text("\n".join(lines))
    began = time.time()
    failed, _ = run_tests(str(folder), seconds, luau, until=folder.with_suffix(".failed"))
    subprocess.run(["rm", "-rf", str(folder)])
    return failed, time.time() - began


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game", type=Path)
    ask.add_argument("--breaks", type=int, default=20, help="how many; those that don't compile aren't counted")
    ask.add_argument("--seed", type=int, default=1)
    ask.add_argument("--only", help="breaks whose file, line or name has this in it, all of them")
    ask.add_argument("--list", action="store_true")
    ask.add_argument("--at-once", type=int, default=2, help="breaks tried side by side; each uses every core as it is")
    ask.add_argument("--each", type=int, default=60, help="gives a test up after so many seconds of work, 0 never")
    ask.add_argument("--seconds", type=int, help="starts no new break after so long")
    said = ask.parse_args()
    game = said.game.resolve()
    order = mixed(list(every_break(game)), said.seed)
    if said.only:
        order = [one for one in order if said.only in f"{one} {one.name}"]
        said.breaks = len(order)
    if said.list:
        print("\n".join(f"{one.kind:7}{one}" for one in order))
        return 0

    with tempfile.TemporaryDirectory() as at, concurrent.futures.ThreadPoolExecutor(said.at_once) as pool, concurrent.futures.ThreadPoolExecutor(1) as aside:
        luau = short_luau(at, said.each)
        began = time.time()
        # Coverage runs one test after another, so the breaks don't wait for it: a line that no test runs is only tried
        # for nothing until it is known.
        enough = Path(at) / "enough"
        covered = aside.submit(run_tests, str(game), 1800, luau, "--coverage", until=enough)
        failed, out = run_tests(str(game), 1800, luau)
        if failed is None or failed:
            print("\n".join(failed) if failed else out[-3000:])
            print(f"{game.name}'s tests fail as it is, so they can't tell what is broken")
            enough.touch()
            return 1
        whole = time.time() - began
        given_up = out.count(GIVEN_UP)
        print(f"{game.name}: its tests take {whole:.0f} s{f', {given_up} of them longer than {said.each} s each and given up' if given_up else ''}", flush=True)
        unrun = set()
        noticed, missed, refused = 0, [], 0
        waits, left = {}, iter(order)

        def more():
            if covered.done() and covered.result()[0] == []:
                unrun.update(never_run(game, covered.result()[1]))
            while len(waits) < said.at_once and noticed + len(missed) + len(waits) < said.breaks and not (said.seconds and time.time() - began > said.seconds):
                one = next(left, None)
                if one is None:
                    return
                if all((one.file, n + 1) in unrun for n in one.edits):
                    missed.append(one)
                    print(f"MISSED   {one}\n         no test runs this line", flush=True)
                    continue
                waits[pool.submit(tried, game, one, at, 60 + whole * 6, luau)] = one

        more()
        while waits:
            for done in concurrent.futures.wait(waits, return_when=concurrent.futures.FIRST_COMPLETED).done:
                one = waits.pop(done)
                failed, _ = done.result()
                if failed is None:
                    refused += 1
                elif failed:
                    noticed += 1
                    print(f"noticed  {one}\n         by: {failed[0]}", flush=True)
                else:
                    missed.append(one)
                    print(f"MISSED   {one}", flush=True)
            more()
        enough.touch()

    print(f"\n{game.name}: {noticed} of {noticed + len(missed)} breaks noticed, {time.time() - began:.0f} s ({refused} more no longer compiled)")
    for one in sorted(missed, key=lambda one: (KINDS.index(one.kind), one.file, one.line)):
        print(f"  {one}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
