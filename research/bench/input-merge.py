#!/usr/bin/env python3
"""One library's runs of a bench (input.luau, camera.luau, synced.luau) as one: each line once, in the order first printed,
and each time the median of its runs (a time may be below 0: clocks.luau's timer that ran early).

    python3 research/bench/input-merge.py off <runs file>
    python3 research/bench/input-merge.py on <runs file> <runs folder>

Each run starts with its `server | <library> | a fixed loop | <t> us` line: how fast the machine ran a
fixed loop. Off Roblox every run counts. On Roblox the servers come in two speeds, about two times
apart: a run is on the faster servers when its loop took at most 1.5 times the fastest loop of any
run in the folder (every on-* file), and on the slower otherwise. The medians are taken on one speed
for every library: the faster, when every library has 3 runs there, or else the slower, when every
library has 3 runs there. `on` prints the merged lines, how many runs counted, and how much slower the
slower servers ran this library's work: the middle of its times' ratios, where it ran on both.
"""
import glob
import os
import re
import statistics
import sys

TIME = re.compile(r"(time \| .* \| .*) \| (-?[0-9.]+) us")
LOOP = re.compile(r"server \| .* \| a fixed loop \| ([0-9.]+) us")


def runs(path):
    """Each run's lines, split where a run prints its loop."""
    out = []
    for line in open(path, encoding="utf-8").read().splitlines():
        if LOOP.fullmatch(line) or not out:
            out.append([])
        out[-1].append(line)
    return out


def loop(run):
    for line in run:
        m = LOOP.fullmatch(line)
        if m:
            return float(m.group(1))
    return None


def split(all_runs, bar):
    """The runs on the faster servers and on the slower; a run that failed has no loop and is in neither."""
    faster = [r for r in all_runs if loop(r) is not None and loop(r) <= bar]
    slower = [r for r in all_runs if loop(r) is not None and loop(r) > bar]
    return faster, slower


def times(kept):
    out = {}
    for run in kept:
        for line in run:
            m = TIME.fullmatch(line)
            if m:
                out.setdefault(m.group(1), []).append(float(m.group(2)))
    return out


def merge(kept):
    order, found = [], times(kept)
    for run in kept:
        for line in run:
            if LOOP.fullmatch(line):
                continue
            m = TIME.fullmatch(line)
            key = m.group(1) if m else line
            if key not in order:
                order.append(key)
    for key in order:
        if key in found:
            v = statistics.median(found[key])
            print(f"{key} | {v:.0f} us" if key.endswith("setup, once") else f"{key} | {v:.2f} us")
        else:
            print(key)


def main():
    mode, path = sys.argv[1], sys.argv[2]
    all_runs = runs(path)
    if mode == "off":
        merge(all_runs)
        return
    files = glob.glob(os.path.join(sys.argv[3], "on-*"))
    bar = 1.5 * min(t for f in files for t in map(loop, runs(f)) if t is not None)
    # A library whose every run failed has no loop, and no say in the speed.
    counts = [c for c in (tuple(map(len, split(runs(f), bar))) for f in files) if sum(c) > 0]
    speed = "faster" if min(c[0] for c in counts) >= 3 else "slower" if min(c[1] for c in counts) >= 3 else "faster"
    faster, slower = split(all_runs, bar)
    kept = faster if speed == "faster" else slower
    merge(kept + [r for r in all_runs if loop(r) is None])
    name = next((line.split(" | ")[1] for r in all_runs for line in r if LOOP.fullmatch(line)), "?")
    print(f"server | {name} | runs on the {speed} servers | {len(kept)} of {len(all_runs)}")
    fast, slow = times(faster), times(slower)
    ratios = [statistics.median(slow[k]) / statistics.median(fast[k]) for k in fast if k in slow and not k.endswith("setup, once")]
    if ratios:
        print(f"server | {name} | the slower servers' times over the faster's | {statistics.median(ratios):.2f}")


main()
