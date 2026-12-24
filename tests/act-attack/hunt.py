#!/usr/bin/env python3
"""Hunts faults of `rivet.act` with random small games on random networks.

    python3 tests/act-attack/hunt.py                              a minute of new games
    python3 tests/act-attack/hunt.py --seconds 3600 --keep /tmp/found
    python3 tests/act-attack/hunt.py --seed 7010                  one game again, cut down
    python3 tests/act-attack/hunt.py --first 1 --games 6000       these games, whatever it takes
    python3 tests/act-attack/hunt.py --all                        with the kinds that are left out while open

It plays them with the library as this checkout has it, without a rebuild: `framework/act.rivet` and
`motion.rivet` are copied beside the games. The first game of each kind of fault is cut down to what it takes,
and the run fails. Seeds go in batches of 40.

It needs `cargo build --release` in compiler/, or the rivet in $RIVET, and the Luau that
`sh tools/build-luau.sh` builds, or the one in $RIVET_LUAU.
"""

import argparse
import collections
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
RIVET = os.environ.get("RIVET") or str(ROOT / "compiler/target/release/rivet")
LUAU = os.environ.get("RIVET_LUAU") or str(
    Path(os.environ.get("RIVET_LUAU_HOME") or Path.home() / ".cache/rivet-luau")
    / (ROOT / "tools/luau-version").read_text().strip()
    / "build/luau"
)
BATCH = 40

# The games are small, and one message holds all of a step's news. In every second batch it holds 60 bytes, so it
# takes several, as on a full server, and some of them get lost.
CUT_WHERE = "if size + buffer.len(part) > MOST_BYTES and"


def play(first, count, cut=False, every_kind=False):
    """What `count` games from `first` said: a line `seed n: fault` for each that went wrong, and the kinds."""
    with tempfile.TemporaryDirectory() as folder:
        copy = Path(folder) / "games"
        shutil.copytree(HERE / "games", copy)
        for name in ("act", "motion"):
            shutil.copy(ROOT / f"framework/{name}.rivet", copy)
        for file in copy.glob("*.rivet"):
            text = re.sub(r"^use rivet\.(act|motion)\.", r"use \1.", file.read_text(), flags=re.M)
            if file.name == "act.rivet" and first // BATCH % 2 == 1:
                assert CUT_WHERE in text, "act.rivet cuts its messages elsewhere now"
                text = text.replace(CUT_WHERE, CUT_WHERE.replace("MOST_BYTES", "60"))
            if file.name == "main.rivet":
                text = re.sub(r"^let FIRST = .*", f"let FIRST = {first}", text, flags=re.M)
                text = re.sub(r"^let COUNT = .*", f"let COUNT = {count}", text, flags=re.M)
                text = re.sub(r"^let CUT = .*", f"let CUT = {str(cut).lower()}", text, flags=re.M)
                if every_kind:
                    text = re.sub(r"^let KNOWN.*?^\]", "let KNOWN: [string] = []", text, flags=re.M | re.S)
            file.write_text(text)
        env = dict(os.environ, RIVET_LUAU=LUAU)
        run = subprocess.run([RIVET, "test", "--verbose", str(copy)], capture_output=True, text=True, env=env)
        said = run.stdout + run.stderr
    if not re.search(r"^ *\d+ of \d+ wrong", said, flags=re.M):
        sys.exit(f"the games from {first} stopped:\n{said}")
    return said


def faults_in(first, count, every_kind):
    """Which of the games went wrong, and how. An error in a step stops no game, so those are found one by one."""
    said = play(first, count, every_kind=every_kind)
    found = [(int(seed), fault) for seed, fault in re.findall(r"^ *seed (\d+): (.*)", said, flags=re.M)]
    error = re.search(r"stopped with an error: \S+ (.*)", said)
    if error and count == 1:
        found.append((first, f"an error in a step: {error[1]}"))
    elif error:
        for seed in range(first, first + count):
            found += [fault for fault in faults_in(seed, 1, every_kind) if kind_of(fault[1]) == "an error in a step"]
    return found


def kind_of(fault):
    return fault.split(":")[0]


def main():
    ask = argparse.ArgumentParser()
    ask.add_argument("--seconds", type=float, default=60)
    ask.add_argument("--first", type=int)
    ask.add_argument("--games", type=int)
    ask.add_argument("--seed", type=int)
    ask.add_argument("--keep", type=Path)
    ask.add_argument("--all", action="store_true")
    ask.add_argument("--jobs", type=int, default=os.cpu_count())
    args = ask.parse_args()

    if args.seed is not None:
        said = play(args.seed, 1, cut=True, every_kind=True)
        print("\n".join(line.strip() for line in said.splitlines() if "side: " not in line))
        sys.exit("seed " in said)

    first = args.first if args.first is not None else random.randrange(10**9)
    aligned = first - first % BATCH
    start = time.time()
    found = collections.defaultdict(list)
    played = 0

    def batch(n):
        if not args.games and time.time() - start > args.seconds:
            return 0
        begin = max(first, aligned + n * BATCH)
        end = aligned + (n + 1) * BATCH
        count = (min(end, first + args.games) if args.games else end) - begin
        for seed, fault in faults_in(begin, count, args.all):
            found[kind_of(fault)].append((seed, fault))
        return count

    batches = -(-(first - aligned + args.games) // BATCH) if args.games else 10**6
    with ThreadPoolExecutor(args.jobs) as pool:
        for step in range(0, batches, args.jobs):
            done = sum(pool.map(batch, range(step, min(step + args.jobs, batches))))
            played += done
            if done == 0:
                break

    print(f"{played} games from {first} in {time.time() - start:.0f} s, {sum(map(len, found.values()))} wrong", flush=True)
    for kind, faults in found.items():
        print(f"{kind}: {sorted(seed for seed, _ in faults)[:12]}", flush=True)

    def shortest(faults):
        if kind_of(faults[0][1]) == "an error in a step":
            return f"    seed {min(faults)[0]}: {min(faults)[1]}"
        said = play(min(faults)[0], 1, cut=True, every_kind=True)
        lines = said[said.index("seed ") : said.index("1 of 1 wrong")].splitlines()
        return "\n".join("    " + line.strip() for line in lines if line.strip())

    with ThreadPoolExecutor(args.jobs) as pool:
        for (kind, faults), short in zip(found.items(), pool.map(shortest, found.values())):
            print(f"\n{kind}, {len(faults)} times:\n{short}", flush=True)
            if args.keep:
                args.keep.mkdir(parents=True, exist_ok=True)
                seeds = sorted(seed for seed, _ in faults)
                (args.keep / f"{seeds[0]}.txt").write_text(f"{kind}\n{short}\nseeds: {seeds}\n")

    sys.exit(bool(found))


main()
