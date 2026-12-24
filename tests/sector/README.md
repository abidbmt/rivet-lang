# One front, several servers

What [framework/sector.rivet](../../framework/sector.rivet) must hold when things fail. `cargo test --test sector` runs the first two.

| Path | What it holds |
|---|---|
| `front/` | The front of three towns that [sector.md](../../framework/sector.md) shows word for word, with its tests. |
| `judge/` | A game where every order has a name of its own, and the sector writes down each one it does. |
| `cloud.luau` | A pretend Roblox for `judge/`, and the count: four servers, messages lost, doubled and late, one request in ten failing before or after it was done, servers that close, crash, or stand still for 90 seconds. |
| `run.py` | `python3 tests/sector/run.py 1000` fights that many wars. |
| `mistakes.py` | Plants one mistake at a time in the library, and says whether the wars find it. |
| `on_roblox.py` | `python3 tests/sector/on_roblox.py judge` runs three real servers, `front` two, with real data stores and messages in the "Rivet publish check" place, and leaves what they printed in `out/`. |

In all of them one write in ten says that it failed after it was done, since Roblox's documents say that can happen.
