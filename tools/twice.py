#!/usr/bin/env python3
"""Names what two games hold twice.

    python3 tools/twice.py                  # every pair of games
    python3 tools/twice.py farm evening     # these alone
    python3 tools/twice.py farm evening --lines 8

Twenty lines in a row that are the same in two games are one thing written
twice, and a mend to one of them never reaches the other. What every game wants
goes into framework/, what a few share into a folder of kits/, which each adds
with `rivet add`. Empty lines don't count, nor how far a line is indented. It
is one step of `lint`.
"""

import argparse
import collections
import glob
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lines_of(game):
    """(file, line number, text) of each line that isn't empty; None ends a file, so that no run goes on into the next."""
    found = []
    for path in sorted(glob.glob(os.path.join(ROOT, "examples", game, "**", "*.rivet"), recursive=True)):
        name = os.path.relpath(path, os.path.join(ROOT, "examples", game))
        # A package's own files come from its folder and are the same in every game on purpose.
        if name.split(os.sep)[0] in ("packages", "build"):
            continue
        with open(path, encoding="utf-8") as file:
            for number, line in enumerate(file, 1):
                if line.strip():
                    found.append((name, number, line.strip()))
        found.append((name, 0, None))
    return found


def windows(lines, least):
    """Where each run of so many lines begins, by its text."""
    at = collections.defaultdict(list)
    texts = [line[2] for line in lines]
    for i in range(len(texts) - least + 1):
        run = tuple(texts[i : i + least])
        if None not in run:
            at[run].append(i)
    return at


def same(one, other, starts, others, least):
    """(how many lines, its first line in `one`, in `other`) of each run that both hold."""
    for run in starts.keys() & others.keys():
        for i in starts[run]:
            for j in others[run]:
                if i and j and one[i - 1][2] is not None and one[i - 1][2] == other[j - 1][2]:
                    continue
                long = least
                while one[i + long][2] is not None and one[i + long][2] == other[j + long][2]:
                    long += 1
                yield long, one[i], other[j]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("games", nargs="*")
    parser.add_argument("--lines", type=int, default=20, help="how many in a row are too many")
    asked = parser.parse_args()

    games = asked.games or sorted(os.path.basename(os.path.dirname(path)) for path in glob.glob(os.path.join(ROOT, "examples", "*", "rivet.toml")))
    lines = {game: lines_of(game) for game in games}
    missing = [game for game in games if not lines[game]]
    if missing:
        sys.exit(f"no game in examples/: {', '.join(missing)}")
    at = {game: windows(lines[game], asked.lines) for game in games}

    found = 0
    for n, game in enumerate(games):
        for other in games[n + 1 :]:
            for long, here, there in sorted(same(lines[game], lines[other], at[game], at[other], asked.lines), reverse=True):
                found += 1
                print(f"{long} lines twice: examples/{game}/{here[0]}:{here[1]} and examples/{other}/{there[0]}:{there[1]}: {here[2][:60]}")

    if found:
        sys.exit("What every game wants goes into framework/, what a few share into kits/: tools/CLAUDE.md says how.")
    print(f"No {asked.lines} lines in a row are the same in two of {len(games)} games.")


if __name__ == "__main__":
    main()
