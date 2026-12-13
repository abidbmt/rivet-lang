"""Times the port against the original, as research/real-code/README.md, "How a port runs", point 4 asks.

The work is work.rivet and work.luau, the same ledger and the same texts on each side: 200 amounts summed,
each converted at a rate and a fee taken, added and compared, 2,000 times ("ledger"); and 40,000 amounts parsed
from text and written back ("texts"). Each process runs one form once and prints its two times and a checksum;
the forms take turns, PROCESSES a form in each of RUNS full runs, at Luau -O2 interpreted and natively. Read as
the sheet reads limit 3 (docs/sheet/runs-rows/): a share is the middle of all the bar's processes over the middle
of all the form's, with a 95% interval from resampling the processes, 10,000 times with a fixed seed.

  python3 tests/ports/decimal/bench/bench.py            # needs the compiler built and RIVET_LUAU or luau

Forms:
  original   the original's Luau, as its author wrote it: idiomatic Luau, the speed target's first bar
  rivet      the Luau the compiler writes for decimal.rivet's library and work.rivet
  locals     the original with its functions as locals of the file, as the one-file port calls its own
  hand       careful hand Luau of the port's meaning (hand.luau), where it exists
"""
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from statistics import median

here = Path(__file__).resolve().parent
root = here.parents[3]
luau = os.environ.get("RIVET_LUAU") or shutil.which("luau")
rivet = root / "compiler/target/release/rivet"
RUNS, PROCESSES = 5, 6
LEVELS = {"interpreted": ["-O2"], "native": ["-O2", "--codegen"]}


def inline(text):
    """A `require` of the original written in place, as tools/test.py runs drive.luau."""
    out = []
    for line in text.splitlines(keepends=True):
        m = re.match(r'local (\w+) = require\("\.\./(.+)"\)', line)
        if m:
            module = (here.parent / (m.group(2) + ".luau")).read_text()
            line = f"local {m.group(1)} = (function()\n{module}\nend)()\n"
        out.append(line)
    return "".join(out)


def built():
    library = (here.parent / "decimal.rivet").read_text().split("-- The driver")[0]
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "work.rivet"
        source.write_text(library + (here / "work.rivet").read_text())
        done = subprocess.run([str(rivet), "build", str(source)], capture_output=True, text=True)
    if done.returncode != 0:
        sys.exit(done.stderr)
    return done.stdout


def as_locals():
    """The original with its functions as locals of the work's file, as the one-file Rivet calls them: what calling
    through the module's frozen table costs is taken out of the comparison."""
    module = (here.parent / "original/decimal.luau").read_text().split("--// End")[0]
    work = (here / "work.luau").read_text().split("\n", 2)[2]
    for public, local in [("parse_rate", "parse_rate"), ("parse_percent", "parse_percent")]:
        work = work.replace(f"decimal.{public}", local)
    return module + work.replace("decimal.", "")


forms = {"original": inline((here / "work.luau").read_text()), "rivet": built(), "locals": as_locals()}
if (here / "hand.luau").exists():
    forms["hand"] = inline((here / "hand.luau").read_text())

folder = Path(tempfile.mkdtemp())
for name, text in forms.items():
    (folder / f"{name}.luau").write_text(text)

times = {level: {name: {"ledger": [], "texts": []} for name in forms} for level in LEVELS}
sums = set()
for run in range(RUNS):
    for _ in range(PROCESSES):
        for level, flags in LEVELS.items():
            for name in forms:
                out = subprocess.run([luau, *flags, str(folder / f"{name}.luau")], capture_output=True,
                                     text=True, check=True).stdout
                checksum, timing = out.splitlines()
                sums.add(checksum)
                ledger, texts = (float(x) for x in timing.split()[1:])
                times[level][name]["ledger"].append(ledger * 1000)
                times[level][name]["texts"].append(texts * 1000)
assert len(sums) == 1, sums
rng = random.Random(2026_12_13)
R = 10_000


def resample(xs):
    return [rng.choice(xs) for _ in xs]


version = (root / "tools/luau-version").read_text().split()[0]
print(f"# Luau {version}; {RUNS} full runs, {PROCESSES} processes a form in each; every process printed {sums.pop()}")
for level in LEVELS:
    print(f"== {level}")
    for part in ("ledger", "texts"):
        for name in forms:
            print(f"  {part:6} {name:8} {median(times[level][name][part]):8.2f} ms")
        for top, name in [("original", "rivet"), ("locals", "rivet"), ("original", "locals")] + [
                ("original", "hand")] * ("hand" in forms):
            bar = times[level][top][part]
            mine = times[level][name][part]
            boots = sorted(100 * median(resample(bar)) / median(resample(mine)) for _ in range(R))
            lo, hi = boots[int(0.025 * R)], boots[int(0.975 * R) - 1]
            share = 100 * median(bar) / median(mine)
            verdict = (f"short by {100 - share:.1f} points" if hi < 100
                       else "ahead" if lo > 100 else "level (the interval reaches 100%)")
            print(f"  {part:6} {top} over {name}: {share:.1f}% [{lo:.1f}, {hi:.1f}], {verdict}")
