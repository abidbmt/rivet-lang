#!/usr/bin/env python3
"""Hunts compiler bugs with random Rivet programs.

    python3 tools/random/run.py                      a minute of programs
    python3 tools/random/run.py --check              the same 120 programs each time, for a pull request
    python3 tools/random/run.py --seconds 3600 --keep /tmp/found
    python3 tools/random/run.py --programs 1 --seed 7010    one program again
    python3 tools/random/run.py --off await,defer    programs without these kinds of code

Each program (programs.py) runs at -O0 and at -O1, there in native code too, and beside a twin (twins.py)
that is written another way and must print the same; every fourth has players,
saves, tags and synced values, and runs on the stand-in server. A difference, a crash of
the compiler, or Luau that Luau refuses is a finding, cut down (cut.py) to a
short program, and the run fails. A program Rivet refuses is only counted, by
its error.

It needs `cargo build --release` in compiler/, or the rivet in $RIVET, and the
Luau that `sh tools/build-luau.sh` builds, or the one in $RIVET_LUAU.
"""

import argparse
import collections
import multiprocessing
import os
import random
import re
import signal
import subprocess
import sys
import tempfile
import threading
import time
import traceback
from pathlib import Path

import cut
import programs
import twins

ROOT = Path(__file__).resolve().parents[2]
RIVET = os.environ.get("RIVET") or str(ROOT / "compiler/target/release/rivet")
LUAU = os.environ.get("RIVET_LUAU") or str(
    Path(os.environ.get("RIVET_LUAU_HOME") or Path.home() / ".cache/rivet-luau")
    / (ROOT / "tools/luau-version").read_text().strip()
    / "build/luau"
)
STAND_IN = (ROOT / "tests/stand-in.luau").read_text()
SLOW = 2  # seconds a program may run before it is left out
HEAVY = ("slow", "calls itself too deep")  # how a program goes that is left out
HANGS = 20  # seconds the compiler may take; its slowest honest program so far, 4,800 lines, took 2


def start(*command, seconds=SLOW):
    """What a command wrote, or nothing when it took too long: then all it started is ended with it."""
    env = dict(os.environ, RIVET_LUAU=LUAU)
    p = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env=env, start_new_session=True)
    try:
        out, err = p.communicate(timeout=seconds)
    except subprocess.TimeoutExpired:
        if os.name == "nt":
            subprocess.run(["taskkill", "/F", "/T", "/PID", str(p.pid)], capture_output=True)
        else:
            os.killpg(p.pid, signal.SIGKILL)
        p.communicate()
        return None
    return subprocess.CompletedProcess(command, p.returncode, out, err)


def on_server(text):
    """Whether a program has a test to run on the stand-in server, not only lines."""
    return '\ntest("random")' in text


def write(text, scratch):
    """Writes a program out, a file or two (`twins.in_two`), and gives the one to run."""
    shared, two, main = text.partition(f"{twins.MAIN}\n")
    if not two:
        source = scratch / "random.rivet"
        source.write_text(text)
        return source
    game = scratch / "game"
    game.mkdir(exist_ok=True)
    (game / "shared.rivet").write_text(shared)
    (game / "main.rivet").write_text(main)
    return game / "main.rivet"


def run(text, level, scratch, seconds=SLOW, native=()):
    """What a program did at one level: `(how it went, what it said)`."""
    source, script = write(text, scratch), scratch / "random.luau"
    made = start(RIVET, "luau", source, level, seconds=HANGS)
    if not made:
        return "the compiler hangs", ""
    if made.returncode not in (0, 1) or "panicked" in made.stderr:
        return "the compiler crashes", made.stderr[-600:]
    if made.returncode == 1:
        errors = [line for line in made.stderr.splitlines() if "error[" in line]
        return "refused", re.sub(r"^\S*: |\d+", "", errors[0]) if errors else made.stderr[-600:]
    if on_server(text):
        return played(source, level, seconds)
    luau = made.stdout.split("\n", 1)[1]
    script.write_text(f"local function program()\n{luau}end\n{STAND_IN}")
    ran = start(LUAU, "-O2", *native, script, seconds=seconds)
    if not ran:
        return "slow", ""
    if "stack overflow" in ran.stdout:
        return "calls itself too deep", ""
    if ran.stderr:
        return "Luau refuses the Luau", ran.stderr[-600:]
    return ("an address is printed" if "table: 0x" in ran.stdout else "ran"), ran.stdout


def played(source, level, seconds):
    """What a program's test did on the stand-in server."""
    ran = start(RIVET, "test", source, level, "--verbose", seconds=seconds * 2)
    if not ran:
        return "slow", ""
    if "error[" in ran.stderr:
        return "refused", ran.stderr[-600:]
    out = re.sub(r"^      ", "", ran.stdout, flags=re.M)
    out = re.sub(r"^sent.*\n", "", out, flags=re.M)
    if "skip  random" in out:
        return "refused", "the stand-in can't run it: " + "".join(out.splitlines()[1:2])
    if "stack overflow" in out:
        return "calls itself too deep", ""
    if "WRONG: " in out:
        return "a player has another value than the server", out
    if any(end in out for end in ("the test still ran after", "waited past a day")):
        return "slow", ""
    if "FAIL  random" in out and ".rivet:" not in out:
        return "a stop names no line", out
    return "ran", out


def stops(out):
    """What a run said, a stop by its own line alone: which calls Luau inlines, and so the calls it names, differs."""
    out = re.sub(r"^  (at|in) .*\n", "", out, flags=re.M)
    # A function given to `task.delay` stops at a line of the Luau.
    return re.sub(r"\bthread: 0x\w+", "thread", re.sub(r"\S*random\.luau:\d+: ", "", out))


def told(out):
    """What a run said, without the lines a twin moves and the code it writes another way."""
    out = re.sub(r"\b(random|main|shared)\.rivet:\d+: ", "", stops(out))
    out = re.sub(r"(error: ).*( can't go from )", r"\1a place\2", out)
    return re.sub(r"`[^`]*` is nil", "nil", out)


def endless(text, level, scratch):
    """Whether a program that was slow doesn't end with more time either."""
    return run(text, level, scratch, SLOW * 5)[0] == "slow"


def look(root, changes, scratch, how=None):
    """How a program fails, if it does, and what each way of running it said.

    With `how`, only that failure is looked for, which takes fewer runs.
    """
    text = root.text()
    kind, plain = run(text, "-O1", scratch)
    if kind == "slow" and run(text, "-O0", scratch)[0] == "ran" and endless(text, "-O1", scratch):
        return "it ends at -O0, not at -O1", [(text, "")]
    if kind != "ran":
        return kind, [(text, plain)]
    if how is None or how == "the levels differ" or "-O0" in how:
        other, zero = run(text, "-O0", scratch)
        if other == "slow" and endless(text, "-O0", scratch):
            return "it ends at -O1, not at -O0", [(text, "")]
        if other not in ("ran", *HEAVY):
            return f"{other} at -O0", [(text, zero)]
        if other == "ran" and stops(zero) != stops(plain):
            return "the levels differ", [(text, zero), (text, plain)]
    if not on_server(text) and (how is None or "native" in how):
        other, said = run(text, "-O1", scratch, native=("--codegen",))
        if other not in ("ran", *HEAVY):
            return f"{other} in native code", [(text, said)]
        if other == "ran" and stops(said) != stops(plain):
            return "native code differs", [(text, plain), (text, said)]
    if changes and (how is None or "twin" in how):
        copy, made = twins.twin(root, changes)
        if made:
            twin = copy.text()
            other, said = run(twin, "-O1", scratch)
            if other == "refused":
                return "the twin is refused", [(text, plain), (twin, said)]
            if other == "slow" and endless(twin, "-O1", scratch):
                return "it ends, and not its twin", [(text, plain), (twin, "")]
            if other not in ("ran", *HEAVY):
                return f"{other}, in the twin", [(twin, said)]
            if other == "ran" and told(said) != told(plain):
                return "the twin differs", [(text, plain), (twin, said)]
    return None, []


FINE = {None, "refused", *HEAVY, "the twin is refused"}


def one(job):
    seed, off, only, short = job
    rng = random.Random(seed)
    try:
        root = programs.make(rng, off, world=seed % 4 == 0)
    except Exception:
        return seed, "no program was written", f"## Seed {seed}\n\n```text\n{traceback.format_exc()}```\n"
    changes = twins.choose(root, rng, only)
    with tempfile.TemporaryDirectory() as scratch:
        scratch = Path(scratch)
        how, runs = look(root, changes, scratch)
        if how in FINE:
            return seed, how, runs[-1][1] if runs else ""
        if short:
            played = on_server(root.text())

            def fails(r, c):
                return on_server(r.text()) == played and look(r, c, scratch, how)[0] == how

            root, changes = cut.cut(root, changes, fails)
            _, runs = look(root, changes, scratch, how)
    names = ", ".join(sorted({c[0] for c in changes})) if "twin" in how else ""
    parts = [f"## Seed {seed}: {how}{f' ({names})' if names else ''}\n"]
    for text, said in runs:
        parts.append(f"```rivet\n{text}```\n\n```text\n{said}```\n")
    return seed, how, "\n".join(parts)


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("--check", action="store_true", help="the programs a pull request is checked with")
    ask.add_argument("--programs", type=int, help="how many programs, instead of a time")
    ask.add_argument("--seconds", type=float, default=60)
    ask.add_argument("--seed", type=int, help="the first program's seed; the time of day unless given")
    ask.add_argument("--off", default="", help="kinds of code to leave out, by their names in programs.py")
    ask.add_argument("--all", action="store_true", help="also the kinds of code known.txt leaves out")
    ask.add_argument("--only", default="", help="kinds of twin to make, by their names in twins.py")
    ask.add_argument("--keep", type=Path, help="a folder for the findings")
    ask.add_argument("--whole", action="store_true", help="don't cut findings down")
    ask.add_argument("--most", type=int, default=0, help="stop after this many findings")
    ask.add_argument("--jobs", type=int, default=os.cpu_count())
    given = ask.parse_args()

    if given.check:
        given.programs, given.seed = 120, 1
    first = given.seed if given.seed is not None else int(time.time()) * 1000
    off = [n for n in given.off.split(",") if n] + ([] if given.all else programs.known())
    only = [n for n in given.only.split(",") if n]
    ends = None if given.programs else time.time() + given.seconds

    over = threading.Event()
    room = threading.Semaphore(given.jobs * 2)  # or the pool would take every job there will be at once

    def jobs():
        seed = first
        while (seed < first + given.programs) if given.programs else time.time() < ends:
            room.acquire()
            if over.is_set():
                return
            yield seed, off, only, not given.whole
            seed += 1

    went, refused, found = collections.Counter(), collections.Counter(), 0
    began = time.time()
    with multiprocessing.Pool(given.jobs) as pool:
        try:
            for seed, how, said in pool.imap_unordered(one, jobs()):
                room.release()
                went[how or "the same every way"] += 1
                if how in ("refused", "the twin is refused"):
                    refused[said.strip()] += 1
                if how in FINE:
                    continue
                found += 1
                print(said, flush=True)
                if given.keep:
                    given.keep.mkdir(parents=True, exist_ok=True)
                    (given.keep / f"{seed}.md").write_text(said)
                if given.most and found >= given.most:
                    break
        finally:
            over.set()
            room.release()

    print(f"{sum(went.values())} programs from seed {first} in {time.time() - began:.0f} s:")
    for how, n in went.most_common():
        print(f"  {n:6} {how}")
    for error, n in refused.most_common(12):
        print(f"  {n:6} refused: {error}")
    if sum(refused.values()) > sum(went.values()) / 20:
        print("Too many are refused: programs.py writes a form that Rivet no longer has.")
        return 1
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
