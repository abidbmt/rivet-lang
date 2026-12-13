"""The port in pool-key's meaning beside the port as main had it before (2db16aa, read with pool-key's check off,
`owners-off`) and the original, on bench.luau, each in its own processes, taking turns, at -O2 and natively.
`python3 bench_before.py [processes]`, default 20 a form (pool-key's finishing work, 2026-12-13)."""
import os, random, statistics, subprocess, sys
from pathlib import Path
here = str(Path(__file__).resolve().parent)
root = Path(here).parent.parent.parent
sys.path.insert(0, here)
import run
SILENT = "local BENCH, REAL_PRINT, REAL_CLOCK = true, print, os.clock\nlocal print = function(...) end\n"
N = int(sys.argv[1]) if len(sys.argv) > 1 else 20
def build_before():
    old = subprocess.run(["git", "show", "2db16aa1:tests/ports/vesteria-damage/port/damage.rivet"], cwd=root,
                         capture_output=True, text=True, check=True).stdout
    path = Path("/tmp") / f"vesteria-before-{os.getpid()}" / "damage.rivet"
    path.parent.mkdir(exist_ok=True)
    path.write_text(old)
    e = dict(os.environ, RIVET_FORMS=",".join([run.FORMS, "owners-off"]))
    return subprocess.run([str(root / "compiler/target/release/rivet"), "build", str(path)], capture_output=True,
                          text=True, env=e, check=True).stdout
def prog(which, port_text=None):
    text = run.program(which, port_text)
    text = text[: text.rindex(run.read("play.luau"))]
    first, rest = text.split("\n", 1)
    return first + "\n" + SILENT + rest + run.read("bench.luau")
forms = {"original": prog("original"), "port": prog("port"),
         "before": prog("port", build_before())}
for flags in (["-O2"], ["-O2", "--codegen"]):
    times = {k: [] for k in forms}
    for _ in range(N):
        for k, t in forms.items():
            times[k].append(float(run.run(t, flags).strip().splitlines()[-1]))
    mid = {k: statistics.median(v) for k, v in times.items()}
    level = "natively" if "--codegen" in flags else "interpreted"
    rng = random.Random(1)
    def share(a, b):
        s = sorted(statistics.median(rng.choices(times[a], k=N)) / statistics.median(rng.choices(times[b], k=N)) for _ in range(2000))
        return f"{mid[a]/mid[b]:.1%} [{s[50]:.1%}, {s[1949]:.1%}]"
    print(f"{level}: original {mid['original']:.0f} ns, port {mid['port']:.0f} ns, port before pool-key {mid['before']:.0f} ns")
    print(f"  port at {share('original','port')} of the original's speed; before pool-key {share('original','before')}; port at {share('before','port')} of before's")
    for k in forms:
        print(f"  {k}: {' '.join(f'{t:.0f}' for t in times[k])}")
