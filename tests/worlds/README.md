# What players build is there tomorrow

What [framework/worlds.rivet](../../framework/worlds.rivet) must hold when things fail. `cargo test --test worlds` runs the first four, a few times each.

| Path | What it holds |
|---|---|
| `camp/` | Walls, crates and wrecks as [the guide](../../docs/guides/worlds.md) shows them, with their tests. |
| `judge/` | What the storm's players do: they build walls out of their sandbags, take them down, and fill and empty crates, all at once. |
| `older/` | An older version of that game, which knows only walls, and not all of their fields. |
| `storm.luau` | A pretend Roblox and the count: servers that crash and close, a store that refuses, stalls, and says that it failed after it wrote. |
| `run.py` | `python3 tests/worlds/run.py storms 1000` runs that many. `plug`, `edges` and `week` are its other trials. |
| `size/` | A square kilometre with as many pieces as asked for. |
| `on_roblox.py` | `size 10000` measures that many pieces on a real server. `storm` plays the judge's game on three, one of which dies, with Roblox's own store. Both use the "Rivet publish check" place, and leave what was printed in `out/`. |

A storm ends in calm: everybody joins one server and does nothing. Then the count has to come out. The sandbags in the bags and in the walls are as many as at the start, and so are the shells. Every wall that a player was told of stands, every wreck is there until it has rotted, and nothing remembers a trade any more.
