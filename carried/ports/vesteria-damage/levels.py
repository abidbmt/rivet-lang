"""Plays the original and the port at each of Luau's levels and the port at each of Rivet's, and checks every
run prints expected.out. Prints one line a run and `ok` or what differs."""
import sys
sys.path.insert(0, __file__.rsplit("/", 1)[0])
import run

LUAU = [["-O0"], ["-O1"], ["-O2"], ["-O2", "--codegen"]]
RIVET = [None, {"RIVET_ONE_TEST": "off"}, {"RIVET_LOOP_LOCALS": "off"}, {"RIVET_INLINE": "off"},
         {"RIVET_HOLD": "off"}, {"RIVET_CLEAR": "off"}]
want = (run.here / "expected.out").read_text()
bad = 0
original = run.program("original")
for flags in LUAU:
    ok = run.run(original, flags) == want
    bad += not ok
    print(f"original, Luau {' '.join(flags)}: {'ok' if ok else 'differs'}")
for env in RIVET:
    text = run.program("port", run.port_luau(env))
    for flags in LUAU:
        ok = run.run(text, flags) == want
        bad += not ok
        print(f"port, Rivet {env or 'default'}, Luau {' '.join(flags)}: {'ok' if ok else 'differs'}")
sys.exit(1 if bad else 0)
