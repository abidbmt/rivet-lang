"""Runs Vesteria's damage manager, unchanged, and its port in Rivet, in the same world, and prints what each
prints. `python3 run.py original` or `port`, with `-O0`, `-O1`, `-O2` or `--codegen` after it for Luau's level.
`python3 run.py program original` prints the whole program, for timing or reading."""
import os, subprocess, sys
from pathlib import Path

here = Path(__file__).resolve().parent
root = here.parents[2]
# Luau's tool: RIVET_LUAU, or the release tools/build-luau.sh builds, or `luau` on the PATH.
_built = Path.home() / ".cache/rivet-luau" / (root / "tools/luau-version").read_text().split()[0] / "build/luau"
luau = os.environ.get("RIVET_LUAU") or (str(_built) if _built.exists() else "luau")
# The switches the port needs, each a stand-in (README, "Where Rivet hurt"). Pool-key's check is on since 2026-12-13 (README, "Since pool-key").
FORMS = "client-vector-type,field-any-case"


def read(name):
    return (here / name).read_text()


def port_luau(env=None):
    e = dict(os.environ, **(env or {}))
    e["RIVET_FORMS"] = ",".join(x for x in [e.get("RIVET_FORMS", ""), FORMS] if x)
    out = subprocess.run([str(root / "compiler/target/release/rivet"), "build", str(here / "port/damage.rivet")],
                         capture_output=True, text=True, env=e)
    if out.returncode != 0:
        sys.exit(out.stdout + out.stderr)
    return out.stdout


def program(which, port_text=None):
    world = read("roblox.luau") + read("world.luau")
    if which == "original":
        body = ('local VECTORS = "table"\n' + world + read("modules.luau")
                + "local damageManager = (function()\n" + read("original/manager_damage.lua") + "\nend)()\n"
                + "damageManager.init(Modules)\n")
    else:
        body = 'local VECTORS = "vector"\n' + world + "do\n" + (port_text or port_luau()) + "end\n"
    return body + read("play.luau")


def run(text, flags=()):
    path = Path("/tmp") / f"vesteria-{os.getpid()}.luau"
    path.write_text(text)
    out = subprocess.run([luau, *flags, str(path)], capture_output=True, text=True)
    return out.stdout + out.stderr


if __name__ == "__main__":
    if sys.argv[1] == "program":
        print(program(sys.argv[2]))
    else:
        print(run(program(sys.argv[1]), sys.argv[2:]), end="")
