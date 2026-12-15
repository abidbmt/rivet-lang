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
| [main.rivet](main.rivet) | The start, empty until the game is rewritten in Rivet |
| [place/](place) | The rest, as the place holds it: the world, each child of a service a model file (binary `.rbxm` past 2 MB), and every script as Luau at its path |
| [original/](original) | The license, its notice and the item credits, from the original repository |

## Where it stands

Every script is still the original Luau: 653 files, 45,600 lines, and 22 scripts left inside the
models because another instance there has the same name. `rivet convert` keeps a script as Luau when
it reads `script` (each machine's script finds its parts that way) or sets a global, and a module
that kept Luau requires. Rewriting it in Rivet's forms, system by system,
comes next: saving, then bases and machines, then ore, then the screens.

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
