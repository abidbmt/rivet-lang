"""Times the original and the port on the same play (bench.luau) and stand-in, at interpreted (-O2) and native
(-O2 --codegen) Luau. Each form runs alone in its own process, taking turns, RUNS times each. The share is the
middle of the original's times over the middle of the port's, with a 95% interval found by resampling the
processes, as limit 3 reads a share; above 100% the port is faster.

    python3 tests/ports/wth-activation/bench.py [RUNS]
"""
import pathlib
import random
import statistics
import subprocess
import sys
import tempfile

here = pathlib.Path(__file__).parent
root = here.parents[2]
luau = __import__("os").environ.get("RIVET_LUAU", "luau")
runs = int(sys.argv[1]) if len(sys.argv) > 1 else 7

stand = "QUIET = true\n" + (here / "roblox.luau").read_text()
play = (here / "bench.luau").read_text()
original = subprocess.run([sys.executable, str(here / "assemble.py")], capture_output=True, text=True,
                          check=True).stdout
original = "QUIET = true\n" + original.replace((here / "play.luau").read_text(), play)
port = subprocess.run([str(root / "compiler/target/release/rivet"), "build", str(here / "activation.rivet")],
                      capture_output=True, text=True, check=True).stdout
programs = {"original": original, "port": stand + port + play}

folder = pathlib.Path(tempfile.mkdtemp())
for name, text in programs.items():
    (folder / f"{name}.luau").write_text(text)


def share(bar, form, draws=10000):
    rng = random.Random(1)
    got = sorted(statistics.median(rng.choices(bar, k=len(bar))) / statistics.median(rng.choices(form, k=len(form)))
                 for _ in range(draws))
    return statistics.median(bar) / statistics.median(form), got[int(draws * 0.025)], got[int(draws * 0.975)]


for flags in (["-O2"], ["-O2", "--codegen"]):
    times = {name: [] for name in programs}
    for _ in range(runs):
        for name in programs:
            out = subprocess.run([luau, *flags, str(folder / f"{name}.luau")], capture_output=True, text=True,
                                 check=True).stdout
            times[name].append(float(out.split()[-1]))
    s, lo, hi = share(times["original"], times["port"])
    print(f"{' '.join(flags):16} original {statistics.median(times['original']) * 1000:7.1f} ms   "
          f"port {statistics.median(times['port']) * 1000:7.1f} ms   share {s:.1%} [{lo:.1%}, {hi:.1%}]")
