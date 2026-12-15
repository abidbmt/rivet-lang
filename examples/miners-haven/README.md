# Large game: Miner's Haven

Miner's Haven, by Andrew Bereza (berezaa), as he released it in 2019 under the Apache 2.0 license:
a tycoon where you build a factory on your base out of mines, conveyors, upgraders and furnaces,
sell the ore it makes, and are reborn to start again with better machines. It is the first of
plan.md's large games (step 22), the automation and building kind. What its makers struggled
with, and what Rivet could do about it, is [research/large-games/miners-haven.md](../../research/large-games/miners-haven.md).

It came in whole, from its place file, with one command:

```sh
cd compiler
cargo run -- convert minershaven.rbxl ../examples/miners-haven --keep ReplicatedStorage/PlayerDataFormat
cargo run -- place ../examples/miners-haven   # build/place.rbxl, the whole game
```

`PlayerDataFormat` is kept by name because the game clones it for each player, as an Instance,
before it requires the copy.

| Path | What it holds |
|---|---|
| [main.rivet](main.rivet) | The start: each machine placed on a base starts there |
| [world.rivet](world.rivet) | The island, a base, a machine, a player's values, and what `ServerStorage` and `ReplicatedStorage` hold, as typed Instance trees |
| [ore.rivet](ore.rivet) | A new ore, as the original's `OreLibrary.newOre` made it |
| [mine.rivet](mine.rivet) | A mine: what its ore is worth, when it drops, how its ore looks |
| [mines.rivet](mines.rivet) | Every mine, by its name in `Items`, and the buttons and remote that drop some |
| [odd_mines.rivet](odd_mines.rivet) | What the mines that drop by a way of their own do |
| [money.rivet](money.rivet) | Money as the game shows it, `$1.5k`, as the original's `MoneyLib.HandleMoney` |
| [place/](place) | The rest, as the place holds it: the world, each child of a service a model file (binary `.rbxm` past 2 MB), and every script as Luau at its path |
| [original/](original) | The license, its notice and the item credits, from the original repository |

## Where it stands

The mines are Rivet: all 82, a table of `Mine` values and one engine in place of 82 scripts of
2,737 lines ([the decision](../../decisions/2026-12-15-1636-miners-haven-mines-are-data.md)). On a
real server (Roblox 0.751, 2026-12-15), the originals and Rivet's ran side by side on two bases: the
70 that drop on their own made the same ore, worth, look and place, at the same rate. The 12 that
drop when their button is clicked or their owner calls them need a player's remote, which a Luau
execution task has none of; they were read against the originals line by line.

One slip of the original is not copied: Clovium Mine, on a base with no owner, stopped at its first
ore, half made. Seven mines read their base's owner and start only when it has one, as the
originals did: `owned: true` in the table, and a check in the odd ones.

Its tests that reach Roblox wait for the stand-in server to hold the game's `place/` world, which
the mines read from their first line.

Every other script is still the original Luau. Upgraders and furnaces come next, then saving, bases,
the market and the screens.

## Left out

The original place holds things it never uses, and they are not here:

- `ServerStorage`: `OldMap`, `MarketOld`, `OldMarketItems`, `PlatformBuilding`, `ItemNameTable`
  and `Locard's Module Dump`, which no script names.
- `ServerScriptService`: `EggScript` and `InventoryPersistance`, both turned off, and
  `Analytics` with `GameAnalytics`, which sent events to GameAnalytics with keys the release left
  empty.
- The `_CREDITS` and `_NOTICE` modules, which hold only comments; they are in [original/](original).
- An Ore Elevator's `TeleScript`, all comments, and `MapLoader`, empty.

## License

Apache 2.0, in [original/LICENSE](original/LICENSE), with the notice in
[original/NOTICE](original/NOTICE). The "Miner's Haven" name is Andrew Bereza's: the license lets
this be used and changed, not that name used commercially.
