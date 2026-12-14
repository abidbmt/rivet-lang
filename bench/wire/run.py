#!/usr/bin/env python3
"""Game 7's round and board as a remote sends them, on real Roblox: bytes a call, as plain
tables (how Rivet sent them before 2026-12-14) and packed into a buffer by the compiler, and
the microseconds the packing and the server's checked reading take.

    python3 bench/wire/run.py          # on Roblox, through tools/roblox-run.py
    python3 bench/wire/run.py --off    # off Roblox, with Luau's own runtime

Bytes are weighed by the model of RemotePacketSizeCounter that bench/targets/snapshot uses, from
its remote-stand-in.luau: a buffer of 100 bytes or more is weighed as Roblox's zstd packs it.
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))

luau = subprocess.run(
    ["cargo", "run", "-q", "--release", "--", "luau", os.path.join(ROOT, "examples/keep/main.rivet")],
    cwd=os.path.join(ROOT, "compiler"), check=True, capture_output=True, text=True,
).stdout
first = "local rivet_pack, rivet_unpack = {}, {}\n"
server = luau[: luau.index("-- ---- each player's client ----")]
client = luau[luau.index("-- ---- each player's client ----"):]


def block(part):
    b = part[part.index(first):]
    return b[: b.index("\nend\n") + 5]


# The server packs; the client reads. Each side's tables get their own names.
wire = block(server).replace("rivet_pack", "server_pack").replace("rivet_unpack", "server_unpack")
wire += block(client).replace("rivet_pack", "client_pack").replace("rivet_unpack", "client_unpack")
stand_in = open(os.path.join(ROOT, "bench/targets/snapshot/remote-stand-in.luau")).read()
weigh = stand_in[: stand_in.index("local rivet_bench_player")]
text = weigh + wire + open(os.path.join(HERE, "game7.luau")).read()
path = "/tmp/rivet-bench-wire.luau"
with open(path, "w") as f:
    f.write(text)
if "--off" in sys.argv:
    off = open(os.path.join(ROOT, "bench/targets/stand-in.luau")).read()
    with open(path, "w") as f:
        f.write(off + "\n" + text)
    sys.exit(subprocess.run([os.environ.get("RIVET_LUAU", "luau"), "-O2", path]).returncode)
sys.exit(subprocess.run([sys.executable, os.path.join(ROOT, "tools/roblox-run.py"), path]).returncode)
