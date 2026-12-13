"""Times the original and the port on bench.luau: each in its own processes, taking turns, at -O2 and natively.
Prints each process's ns a round, then for each level the middle of each and the port's share of the original's
speed (the original's middle over the port's) with a 95% interval found by resampling the processes.
`python3 bench.py [processes]`, default 10 a form."""
import random, statistics, sys
sys.path.insert(0, __file__.rsplit("/", 1)[0])
import run

N = int(sys.argv[1]) if len(sys.argv) > 1 else 10
SILENT = "local BENCH, REAL_PRINT, REAL_CLOCK = true, print, os.clock\nlocal print = function(...) end\n"
def program(which):
    text = run.program(which)
    text = text[: text.rindex(run.read("play.luau"))]
    first, rest = text.split("\n", 1)
    return first + "\n" + SILENT + rest + run.read("bench.luau")

forms = {"original": program("original"), "port": program("port")}
for flags in (["-O2"], ["-O2", "--codegen"]):
    times = {k: [] for k in forms}
    for _ in range(N):
        for k, text in forms.items():
            times[k].append(float(run.run(text, flags).strip().splitlines()[-1]))
    mid = {k: statistics.median(v) for k, v in times.items()}
    shares = []
    rng = random.Random(1)
    for _ in range(2000):
        o = statistics.median(rng.choices(times["original"], k=N))
        p = statistics.median(rng.choices(times["port"], k=N))
        shares.append(o / p)
    shares.sort()
    lo, hi = shares[50], shares[1949]
    level = "natively" if "--codegen" in flags else "interpreted"
    print(f"{level}: original {mid['original']:.0f} ns a round, port {mid['port']:.0f} ns; "
          f"the port runs at {mid['original'] / mid['port']:.1%} of the original's speed [{lo:.1%}, {hi:.1%}]")
    print(f"  original: {' '.join(f'{t:.0f}' for t in times['original'])}")
    print(f"  port:     {' '.join(f'{t:.0f}' for t in times['port'])}")
