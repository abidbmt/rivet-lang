"""Times the Chickynoid port: the original Luau and the Rivet's Luau, each stepping 200 characters for 600 steps
(drive.luau), interpreted at -O2 and natively, on the measuring host with --vector-members. Five full runs; in each,
every form runs PROCS processes, taking turns. Then reads them as the starting sheet reads a share (2026-12-08,
docs/sheet/runs-rows/): every process is one time; a form's time is the middle of its processes; the share of the
original over the Rivet gets a 95% interval from resampling each form's processes 10,000 times with a fixed seed.
Every process must end its characters at the same place.

    python3 tests/ports/chickynoid/bench/bench.py > tests/ports/chickynoid/bench/bench.out

Also times the stand-in's sweep alone on the calls one run makes (sweep.luau), which is the same Luau in every form.
"""
import random
import subprocess
import sys
from pathlib import Path
from statistics import median

here = Path(__file__).resolve().parent
sys.path.insert(0, str(here.parent))
import run  # noqa: E402

RUNS, PROCS = 5, 3
LEVELS = {"interpreted": ["-O2"], "native": ["-O2", "--native"]}


def main():
    h = run.host()
    drive = (here / "drive.luau").read_text()
    forms = {"original": run.original(drive), "rivet": run.built(run.compile_rivet(), drive)}
    times, ends = {}, set()
    for r in range(RUNS):
        for _ in range(PROCS):
            for level, flags in LEVELS.items():
                for name, program in forms.items():
                    out = run.run(h, program, flags)
                    us, side, *_ = out.split()
                    ends.add(out.split("ends")[1].strip())
                    times.setdefault(level, {}).setdefault(name, []).append(float(us))
    sweep = {level: run.run(h, run.built(run.compile_rivet(), (here / "sweep.luau").read_text()), flags).strip()
             for level, flags in LEVELS.items()}
    rng = random.Random(2026_12_13)
    print(f"{RUNS} full runs, {PROCS} processes a form a run; every process ends the same: {len(ends) == 1}")
    for level, by in times.items():
        o, v = by["original"], by["rivet"]
        boots = sorted(100 * median([rng.choice(o) for _ in o]) / median([rng.choice(v) for _ in v]) for _ in range(10_000))
        s, lo, hi = 100 * median(o) / median(v), boots[250], boots[9749]
        word = "level" if lo <= 100 <= hi else ("the Rivet ahead" if lo > 100 else "the original ahead")
        print(f"{level}: original {median(o):.4f}, rivet {median(v):.4f} us a character a step; "
              f"original over rivet {s:.1f}% [{lo:.1f}, {hi:.1f}], {word}")
        print(f"  of which the stand-in's sweep, the same Luau in both: {sweep[level]}")


main()
