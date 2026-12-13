"""Times the jecs port's step in each form, as limit 3 reads a share: each form alone in its own process, taking
turns, five full runs at least; a form's time is the middle of its processes, and the share is the middle of the
bar's processes over the middle of the form's, with a 95% interval found by resampling the processes.

    python3 tests/ports/jecs/bench/bench.py [runs]          # needs RIVET_LUAU and the compiler built

Forms (each prints the same state after its steps, checked here):
  jecs     the original, original/jecs.luau, driven by drive.luau: the bar as written, idiomatic careful Luau
  port     the compiler's Luau of query.rivet, the piece ported
  hand     hand.luau: the port's Luau with the checks Rivet's meaning keeps written as carefully as jecs writes
           (written by hand.py)
  store    the compiler's Luau of store.rivet, the same work in Rivet's own store of entities
  sport    the port as written before pool-key (shared-mut/query.rivet, shared-mut's meaning), built with pool-key's
           check left out (`owners-off`), for what pool-key's form costs
  shand    that port's hand form (shared-mut/hand.luau)
What is timed: STEPS steps over N entities, each step moving every entity with a velocity (half of them) by
`set` and wearing down the health of every one with health and no velocity (a sixth). Not the making of the
entities, nor the reads after."""
import os, random, re, statistics, subprocess, sys, tempfile
from pathlib import Path

here = Path(__file__).resolve().parent
port = here.parent
root = port.parents[2]
luau = os.environ.get("RIVET_LUAU", "luau")
rivet = root / "compiler/target/release/rivet"
N, STEPS = 50000, 20
runs = int(sys.argv[1]) if len(sys.argv) > 1 else 5


def timed(text, loop, after):
    """Puts a clock around the steps: before the line `loop` and before the line that starts `after`."""
    lines = text.split("\n")
    i = next(k for k, l in enumerate(lines) if l.startswith(loop))
    lines.insert(i, "local __t0 = os.clock()")
    j = next(k for k, l in enumerate(lines) if k > i + 1 and l.startswith(after))
    lines.insert(j, 'print("time", os.clock() - __t0)')
    return "\n".join(lines)


def rivet_form(name, path=None, env=None):
    source = (path or port / f"{name}.rivet").read_text()
    source = source.replace("const N = 300", f"const N = {N}").replace("const STEPS = 4", f"const STEPS = {STEPS}")
    with tempfile.TemporaryDirectory() as d:
        p = Path(d) / f"{name}.rivet"
        p.write_text(source)
        text = subprocess.run([str(rivet), "build", str(p)], capture_output=True, text=True, check=True,
                              env={**os.environ, **(env or {})}).stdout
    first, _, rest = text.partition("\n")
    text = first + "\n" + (port / "query.roblox.luau").read_text() + rest
    return timed(text, "for _ = 1, STEPS do", "local count = 0")


folder = Path(tempfile.mkdtemp())
(folder / "original").mkdir()
(folder / "original/jecs.luau").write_text((port / "original/jecs.luau").read_text())
drive = (port / "drive.luau").read_text().replace("local N = N or 300", f"local N = {N}").replace(
    "local STEPS = STEPS or 4", f"local STEPS = {STEPS}")
forms = {"jecs": timed(drive, "for _ = 1, STEPS do", "local count, sum, digest"), "port": rivet_form("query"),
         "store": rivet_form("store")}
for name, path in (("hand", here / "hand.luau"), ("shand", here / "shared-mut/hand.luau")):
    hand = path.read_text().replace("local N = 300", f"local N = {N}").replace(
        "local STEPS = 4", f"local STEPS = {STEPS}")
    first, _, rest = hand.partition("\n")
    hand = first + "\n" + (port / "query.roblox.luau").read_text() + rest
    forms[name] = timed(hand, "for _ = 1, STEPS do", "local count = 0")
forms["sport"] = rivet_form("query", here / "shared-mut/query.rivet", {"RIVET_FORMS": "owners-off"})
for name, text in forms.items():
    (folder / f"{name}.luau").write_text(text)

levels = {"interpreted": ["-O2"], "native": ["-O2", "--codegen"]}
times = {(lv, f): [] for lv in levels for f in forms}
states = {}
for run in range(runs):
    for lv, flags in levels.items():
        for name in forms:
            out = subprocess.run([luau, *flags, f"{name}.luau"], cwd=folder, capture_output=True, text=True,
                                 check=True).stdout
            t = float(re.search(r"time\t(\S+)", out).group(1))
            times[(lv, name)].append(t / STEPS / N * 1e9)
            state = [l for l in out.splitlines() if not l.startswith("time")]
            states.setdefault(name, state)
            print(f"run {run + 1} {lv:11} {name:5} {times[(lv, name)][-1]:7.1f} ns an entity a step", flush=True)

# store prints no walk digest: its lines are a part of jecs's
for name, state in states.items():
    if not set(state) <= set(states["jecs"]):
        sys.exit(f"{name} left another state than jecs: {state} against {states['jecs']}")


def share(bar, form, rng=random.Random(7), draws=10000):
    point = statistics.median(bar) / statistics.median(form)
    got = sorted(statistics.median(rng.choices(bar, k=len(bar))) / statistics.median(rng.choices(form, k=len(form)))
                 for _ in range(draws))
    return point, got[int(0.025 * draws)], got[int(0.975 * draws)]


print(f"\nN = {N}, {STEPS} steps, {runs} runs; ns an entity a step, the middle of the runs; share = the bar over the form")
for lv in levels:
    for name in forms:
        p, lo, hi = share(times[(lv, "jecs")], times[(lv, name)])
        print(f"{lv:11} {name:5} {statistics.median(times[(lv, name)]):7.1f} ns   jecs's share {p:6.1%}  ({lo:.1%} to {hi:.1%})")
    for bar, form, what in (("hand", "port", "port against hand, the port's own bar"),
                            ("shand", "sport", "shared-mut's port against its hand"),
                            ("sport", "port", "pool-key's port against shared-mut's, built"),
                            ("shand", "hand", "pool-key's hand against shared-mut's hand")):
        p, lo, hi = share(times[(lv, bar)], times[(lv, form)])
        print(f"{lv:11} {what}: share {p:6.1%}  ({lo:.1%} to {hi:.1%})")
