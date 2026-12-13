"""Runs the networking read: net.luau (Blink's, unchanged) with blink-game.luau, and net.rivet, each on roblox.luau
with play.luau, at every level of Luau's, and checks blink.out and rivet.out. `--bench N` times N full runs of
bench.luau on each side, interpreted and native.

    python3 tests/ports/wth-activation/net/run.py [--bench N]
"""
import os
import pathlib
import random
import statistics
import subprocess
import sys
import tempfile

here = pathlib.Path(__file__).parent
root = here.parents[3]
luau = os.environ.get("RIVET_LUAU", "luau")
LEVELS = [["-O0"], ["-O1"], ["-O2"], ["-O2", "--codegen"]]


def program(side, play, quiet=False):
    head = ("QUIET = true\nlocal print = function() end\n" if quiet else "") + f'SIDE = "{side}"\n' + (here / "roblox.luau").read_text()
    if side == "blink":
        net = (here.parent / "original/net/net.luau").read_text()
        game = f"local function blinkNet()\n{net}\nend\n" + (here / "blink-game.luau").read_text()
    else:
        game = subprocess.run([str(root / "compiler/target/release/rivet"), "build", str(here / "net.rivet")],
                              capture_output=True, text=True, check=True).stdout
    text = head + game + "\n" + (here / play).read_text()
    if quiet:  # the real print, for the time alone
        text = text.replace("print(os.clock() - started)", "_G.print(os.clock() - started)")
    return text


def run(text, flags):
    with tempfile.NamedTemporaryFile("w", suffix=".luau", delete=False) as f:
        f.write(text)
    out = subprocess.run([luau, *flags, f.name], capture_output=True, text=True)
    os.unlink(f.name)
    return out.stdout + out.stderr


def share(bar, form, draws=10000):
    rng = random.Random(1)
    got = sorted(statistics.median(rng.choices(bar, k=len(bar))) / statistics.median(rng.choices(form, k=len(form)))
                 for _ in range(draws))
    return statistics.median(bar) / statistics.median(form), got[int(draws * 0.025)], got[int(draws * 0.975)]


if "--bench" in sys.argv:
    runs = int(sys.argv[sys.argv.index("--bench") + 1])
    texts = {side: program(side, "bench.luau", quiet=True) for side in ("blink", "rivet")}
    for flags in (["-O2"], ["-O2", "--codegen"]):
        times = {side: [] for side in texts}
        for _ in range(runs):
            for side, text in texts.items():
                times[side].append(float(run(text, flags).split()[-1]))
        s, lo, hi = share(times["blink"], times["rivet"])
        print(f"{' '.join(flags):16} blink {statistics.median(times['blink']) * 1000:7.1f} ms   "
              f"rivet {statistics.median(times['rivet']) * 1000:7.1f} ms   share {s:.1%} [{lo:.1%}, {hi:.1%}]")
    sys.exit(0)

bad = 0
for side in ("blink", "rivet"):
    want = (here / f"{side}.out").read_text() if (here / f"{side}.out").exists() else None
    for flags in LEVELS:
        got = run(program(side, "play.luau"), flags)
        if want is None:
            (here / f"{side}.out").write_text(got)
            want = got
        elif got != want:
            print(f"{side} at Luau {' '.join(flags)} differs from {side}.out")
            print("".join(__import__("difflib").unified_diff(want.splitlines(True), got.splitlines(True))))
            bad += 1
print("net: all the same" if bad == 0 else f"net: {bad} differ")
sys.exit(1 if bad else 0)
