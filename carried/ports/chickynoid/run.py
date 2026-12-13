"""Plays the Chickynoid port: the original Luau and the Rivet, each on the same stand-in and the same drive,
at every level of Luau's (-O0, -O1, -O2, and natively) and, for the Rivet, at every level of Rivet's. Each run
must print expected.out. tools/test.py runs it; it can be run alone:

    python3 tests/ports/chickynoid/run.py            check every side at every level
    python3 tests/ports/chickynoid/run.py --accept   write expected.out from the original at -O2
    python3 tests/ports/chickynoid/run.py --show rivet|original|hand    print one program, as run

It runs on the measuring host (tools/measure/host.cpp, built by tools/measure/build.sh) with --vector-members,
since the command-line `luau` gives a vector no Magnitude, Unit or Dot, which both sides call. Prints how many
runs matched and ends with 0 when every run matches (run.out); otherwise prints each difference and ends with 1.
"""
import os
import subprocess
import sys
import tempfile
from pathlib import Path

here = Path(__file__).resolve().parent
root = here.parents[2]
rivet = Path(os.environ.get("RIVET", root / "compiler/target/release/rivet"))
LEVELS = [["-O0"], ["-O1"], ["-O2"], ["-O2", "--native"]]
# Rivet's levels, as tools/test.py names them: each takes out one of the compiler's ways of writing checks faster.
RIVET_LEVELS = [{}, {"RIVET_ONE_TEST": "off"}, {"RIVET_LOOP_LOCALS": "off"}, {"RIVET_INLINE": "off"},
                {"RIVET_HOLD": "off"}, {"RIVET_CLEAR": "off"}]


def host():
    return subprocess.run(["sh", str(root / "tools/measure/build.sh")], capture_output=True, text=True,
                          check=True).stdout.strip()


def original(play):
    o = here / "original"
    return ((here / "roblox.luau").read_text()
            + "script.Parent.MathUtils = (function()\n" + (o / "MathUtils.lua").read_text() + "\nend)()\n"
            + "local Simulation = (function()\n" + (o / "Simulation.lua").read_text() + "\nend)()\n"
            + "local SIDE = 'original'\n"
            + "local function NEW(id) return Simulation.new(id) end\n"
            + "local function STEP(sim, cmd) sim:ProcessCommand(cmd) end\n"
            + "local function SAVE(sim) return sim:WriteState() end\n"
            + "local function LOAD(sim, saved) sim:ReadState(saved) end\n"
            + play)


def built(luau, play):
    """The Rivet's Luau, or careful hand Luau of the same meaning, on the stand-in; `--!optimize 2` stays first."""
    first, _, rest = luau.partition("\n")
    return (first + "\n" + (here / "roblox.luau").read_text() + rest
            + "local SIDE = 'rivet'\n"
            + "local NEW, STEP, SAVE, LOAD = newSimulation, processCommand, writeState, readState\n"
            + play)


def compile_rivet(env=None):
    done = subprocess.run([str(rivet), "build", str(here / "simulation.rivet")], capture_output=True, text=True,
                          env={**os.environ, **(env or {})})
    if done.returncode != 0:
        raise SystemExit(f"simulation.rivet is refused at {env}:\n{done.stderr}")
    return done.stdout


def run(h, program, flags):
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "port.luau"
        path.write_text(program)
        done = subprocess.run([h, "--vector-members", *flags, str(path)], capture_output=True, text=True,
                              timeout=120)
    out = done.stdout
    if done.returncode != 0:
        out += f"[stopped with code {done.returncode}]\n" + done.stderr.replace(str(path), "port.luau")
    return out


def main():
    play = (here / "play.luau").read_text()
    if "--show" in sys.argv:
        side = sys.argv[sys.argv.index("--show") + 1]
        if side == "original":
            print(original(play), end="")
        elif side == "hand":
            print(built((here / "hand.luau").read_text(), play), end="")
        else:
            print(built(compile_rivet(), play), end="")
        return 0
    h = host()
    expected = here / "expected.out"
    if "--accept" in sys.argv:
        expected.write_text(run(h, original(play), ["-O2"]))
    want = expected.read_text()
    failed = []
    programs = [("the original", original(play))]
    programs += [(f"the Rivet at {env or 'default'}", built(compile_rivet(env), play)) for env in RIVET_LEVELS]
    if (here / "hand.luau").exists():
        programs.append(("the hand Luau", built((here / "hand.luau").read_text(), play)))
    for name, program in programs:
        for flags in LEVELS:
            got = run(h, program, flags)
            if got != want:
                failed.append(f"{name} at Luau {' '.join(flags)} differs from expected.out\n--- got\n{got}---")
    for f in failed:
        print(f)
    if not failed:
        print(f"{len(programs) * len(LEVELS)} runs, {len(programs)} programs at {len(LEVELS)} levels of Luau's, "
              "each printed expected.out")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
