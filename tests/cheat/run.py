#!/usr/bin/env python3
"""Plays cheaters in the games: tests/cheat/README.md.

    python3 tests/cheat/run.py                          # every game
    python3 tests/cheat/run.py crypt --verbose          # one, and what each test printed
    python3 tests/cheat/run.py farm --only late         # the tests with "late" in their name
    python3 tests/cheat/run.py crypt --ping 200 --loss 5
    python3 tests/cheat/run.py crypt --runs 20          # 20 times over, each with a `RUN` of its own
    python3 tests/cheat/run.py depot --roblox           # on a real server

She is 100 ms away unless you say otherwise. What a test prints as `+ Person: won 3, lost 1` is
added up over all the runs.

A game's cheats are in one file here, beside the games and not in them. It is played as a
file of the game: the game is copied to a folder of its own, without its own tests, and
the file put in as `cheat.rivet`.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent

sys.path.insert(0, str(REPO / "tools"))
from copied import copy_game  # noqa: E402

# The Luau that tools/build-luau.sh built, unless $RIVET_LUAU names another.
LUAU = {
    "RIVET_LUAU": str(
        Path.home() / ".cache/rivet-luau" / (REPO / "tools/luau-version").read_text().strip() / "build/luau"
    ),
    **os.environ,
}

# A top-level test in Rivet's one layout: from its line to the next `}` at the margin.
TEST = re.compile(r'^(?:test|bench|story)\("([^\n]*?)"[^\n]*\{\n.*?^\}\n', re.M | re.S)


def rivet():
    if "RIVET" in os.environ:
        return os.environ["RIVET"]
    built = [REPO / "compiler/target" / kind / "rivet" for kind in ("release", "debug")]
    built = [path for path in built if path.exists()]
    if not built:
        sys.exit("no rivet: cargo build --release in compiler/, or name one in $RIVET")
    return str(max(built, key=lambda path: path.stat().st_mtime))


# What of a game's own client a liar's machine doesn't run as it is: the file, the words, and what stands there instead.
# `talks` is in a file of its own, `lies.rivet`.
LIES = {
    "evening": [
        ("kept.rivet", "        still_here()\n", "        if talks {\n            still_here()\n        }\n"),
    ],
}

# What is added up over the runs.
TALLY = re.compile(r"^\s*\+ (.+): (.+)$", re.M)


def play(game, only, more, run):
    with tempfile.TemporaryDirectory() as made:
        folder = Path(made) / game
        copy_game(REPO / "examples" / game, folder)
        for path in folder.rglob("*.rivet"):
            path.write_text(TEST.sub("", path.read_text()))
        for name, line, other in LIES.get(game, []):
            text = (folder / name).read_text()
            if text.count(line) != 1:
                sys.exit(f"{game}/{name} has changed: mend LIES in {__file__}")
            (folder / name).write_text("use lies.{talks}\n" + text.replace(line, other))
            (folder / "lies.rivet").write_text("pub client var talks = true\n")
        cheats = (HERE / f"{game}.rivet").read_text()
        if only:
            cheats = TEST.sub(lambda test: test[0] if only in test[1] else "", cheats)
        cheats = re.sub(r"^let RUN = 1$", f"let RUN = {run}", cheats, flags=re.M)
        (folder / "cheat.rivet").write_text(cheats)
        # What a test prints is shown with --verbose alone.
        return subprocess.run(
            [rivet(), "test", str(folder), "--verbose", *more],
            env=LUAU,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )


def tests_of(said):
    """Without what the compiler says of a game whose tests were taken out: helpers that nothing calls."""
    first = re.search(r"^(?:ok|FAIL) ", said, re.M)
    return said[first.start() :] if first else said


def sums(said):
    """`+ Person: won 3, lost 1` of every run, added up."""
    all = defaultdict(lambda: defaultdict(float))
    for text in said:
        for name, list in TALLY.findall(text):
            for one in list.split(", "):
                word, number = one.rsplit(" ", 1)
                all[name][word] += float(number)
    for name, list in all.items():
        print(f"{name}: " + ", ".join(f"{word} {number:g}" for word, number in list.items()))


def game_ok(game, args, more):
    # Each run is a server and its players: two cores.
    with ThreadPoolExecutor(max(1, (os.cpu_count() or 2) // 2)) as pool:
        ran = [*pool.map(lambda run: play(game, args.only, more, run), range(1, args.runs + 1))]
    ok = all(one.returncode == 0 for one in ran)
    print(f"-- {game}")
    for one in ran:
        if one.returncode != 0 or args.runs == 1 and args.verbose:
            print(tests_of(one.stdout))
    sums(one.stdout for one in ran)
    return ok


def main():
    games = sorted(path.stem for path in HERE.glob("*.rivet"))
    args = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    args.add_argument("games", nargs="*", help=", ".join(games))
    args.add_argument("--only", help="the tests with these words in their name")
    args.add_argument("--runs", type=int, default=1, help="how often each game is played")
    args.add_argument("--verbose", action="store_true", help="all that one run printed")
    asked, more = args.parse_known_args()
    # What `rivet test` takes with a value after it isn't a game.
    named = [game for game in asked.games if game in games]
    if not {"--ping", "--roblox"} & set(more):
        more += ["--ping", "100"]
    more += [word for word in asked.games if word not in games]
    failed = [game for game in named or games if not game_ok(game, asked, more)]
    if failed:
        sys.exit(f"failed: {', '.join(failed)}")


main()
