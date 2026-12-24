# Ports

Real Roblox code, written by others under a license, written again in Rivet. Each is a target the compiler must run: the port prints what the original prints, line for line.

| Port | What it is | Rivet | Original |
|---|---|---|---|
| [decimal](decimal/README.md) | Exact money in whole cents, rates and percents | 114 lines | 131 |
| [sha256](sha256/README.md) | SHA-256 from rbx-cryptography | 102 | 241, and 375 it requires |
| [chickynoid](chickynoid/README.md) | Chickynoid's movement step | 392, and 106 for its world | 567 |
| [jecs](jecs/README.md) | jecs's archetype table and query walk | 253 | a piece of its 7,224 |
| [simple-game](simple-game/README.md) | Simple Roblox Game's server: coins, saves, a leaderboard | 240, using the game's two Luau modules | 277 |
| [vesteria-damage](vesteria-damage/README.md) | Vesteria's damage manager: how a hit becomes damage in an MMORPG, one Rivet module in a Luau game | 1,134, and 336 standing in for its other modules | 1,247 |
| [wth-activation](wth-activation/README.md) | Welcome To Hell's activation: how a tower's parts switch on, on a client | 149, and 22 for the game's side | 174, with its Attribute class, Trove and t |

Lines are lines of code, without blanks and comments, without each port's `main.rivet`, which drives it.

## How a port is laid out

- `original/`: the original, unchanged, with its license and where it came from.
- `main.rivet`: the drive. It runs the port and prints what it does. The other `.rivet` files are the port.
- `expected.out`: what the original prints.
- `port.out`, where the port can't print what the original prints, such as a bug Rivet refuses: what the port prints instead. Its README names each line that differs, and why.
- `drive.luau`, where the original runs off Roblox: the same drive in Luau, requiring the original from `original/`.
- `stand-in.luau`, where the port uses Roblox's types off Roblox: what it uses of Roblox (Vector3 as Luau's vector), or a whole stand-in world.
- In a drive or a stand-in, a line `--#include path` is that file of the folder, so a world and an original are written once and kept unchanged; in a stand-in, `--#program` is where the port runs. A port with a client's part, as of a client's module, runs that part.
- `play.luau` and `world.luau`, where the original needs Roblox: its drive and its harness, put together by `run.py`.

## What runs

`cargo test` runs `compiler/tests/ports.rs`: each original's `drive.luau` at Luau -O0, -O2 and natively, and each port at every level of Rivet's, at -O2 and natively; each must print `expected.out`. `RIVET_PORTS=jecs cargo test --test ports` runs one.

`python3 ports/run.py chickynoid` runs the original and the port on real Roblox, in the test place, and checks both print `expected.out`.

## The old ports

`carried/ports/` in [the repository as it was before the overhaul](https://github.com/abidbmt/rivet-lang/tree/afc07e2e24/carried/ports) holds the ports as the old repository had them, written in the old Rivet. A port moves here when it is written in this Rivet; its old harness, benches and old Rivet are dropped, and its old README's lessons are read again against this compiler.
