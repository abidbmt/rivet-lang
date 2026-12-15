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
| [upgrader.rivet](upgrader.rivet) | An upgrader: the ore it takes, what it does to its worth, how it refuses |
| [upgraders.rivet](upgraders.rivet) | Every upgrader, by its name in `Items`, and the second part of those with two |
| [odd_upgraders.rivet](odd_upgraders.rivet) | What the upgraders that work in a way of their own do |
| [furnace.rivet](furnace.rivet) | A furnace: the ore it takes, what it gives, the research points, how it burns ore |
| [furnaces.rivet](furnaces.rivet) | Every furnace, by its name in `Items` |
| [odd_furnaces.rivet](odd_furnaces.rivet) | What the furnaces that sell in a way of their own do |
| [movers.rivet](movers.rivet) | The teleporters, each sender linked to its receiver, and the Ore Replicator |
| [gear.rivet](gear.rivet) | What players touch: the infusers, particle pads, tool stands, jump pads and security gates |
| [lights.rivet](lights.rivet) | Every lamp, lit by night |
| [gadgets.rivet](gadgets.rivet) | The rest of the machines: belts a script sets, gates, pulsers, base paints, refineries, zombies and show pieces |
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

The upgraders are Rivet too: all 150, a table of `Upgrader` values, 61 of them nothing more, and
hooks for the rest ([the decision](../../decisions/2026-12-15-1806-miners-haven-upgraders-are-data.md)).
On the same real server, each original and Rivet's took the same ores on each of its parts and left
them the same, but for the draws of chance. Four slips of the originals are not copied:

- Caramel Birthday Cake turned back to `Color3.new(170, 85, 0)`, past white; Rivet's turns caramel.
- Great Pumpkin's part has no error sound, so it stopped at the first ore it refused and stayed
  black; Rivet's turns back to hot pink.
- Scorching Heat wrote `hit.Relfectance` for diamond plate ore and stopped before the shine; Rivet
  adds the 0.12 it meant.
- The Ore Tixicator copied each ore's `Cash` onto its tix beside their own, so a tix was worth the
  first ore taken; Rivet's are worth a sixth of the ten, as the code meant.

The Transylvanian Refiner's red side called `PhysicalProperties.new(0, 1)`, which Roblox refuses,
and stopped after the x2.5. Rivet can't write that call, and does the x2.5 alone, as the game did.

Digital Ore Cleaner and Quantum Ore Cleaner, whose names end in a space, had their scripts kept
inside `Items.rbxm`; those are out of it now.

The furnaces are Rivet: all 92, a table of `Furnace` values and hooks for the ones that sell their
own way ([the decision](../../decisions/2026-12-15-1940-miners-haven-furnaces-are-data.md)). So are
the five industrial mines, which burn fuel, and the teleporters and the Ore Replicator. On the same
real server, each original and Rivet's took the same ores and gave the same cash, text and colour,
but for the draws of chance. The research points went to PointsService, which Roblox has taken away;
they go to the player's `Points`. These slips of the originals are not copied:

- Haunted Carnival showed another amount than it gave.
- Sweet Tooth's and the Justices' research text named the wrong number.
- Thingamajig, Fracture, Pirate's Treasure and Eternal Fracture gave NaN for an ore worth less
  than nothing.
- Sunken Past and Dreamer's Fright showed a second draw of chance, not the one they gave.
- Sakura's regrowth read `Multi`, which it never has, so it never regrew.
- Hungry Spirit's branch for 2 and up was never reached.
- Aurora showed x750 and gave x1700.
- Precursor compared `HasTag` with nil, so it never went back to x70.
- The Flying Dutchman gave x32 for 0 to 5 rebirths.
- Great Parasite's smoke was always speed 5.
- Easter Shrine paid the running total, not the egg's reward.
- Dark Illuminator's x1.5 for the Educated was never used.
- Solar Flare's night popup left out the power.
- Book of Knowledge wrote its clamp back into its multiplier.
- Shortcake's teleporter set its lava's colour twice and its small lava's never; Rivet's gives the
  second colour to the small lava, as the other teleporters do.
- Equinox removed from its list in a loop and skipped entries.

The other 124 machine scripts are Rivet too, by kind: what players touch, the lamps, and the rest
([the decision](../../decisions/2026-12-15-2100-miners-haven-machines-by-kind.md)). Side by side on
a real server, 468 looks of their parts, lights, screens and ore matched, but for chance and timing.
Three slips are not copied: Arcane Lightning's belt follows its charge at once, where the original's
handler sat after an endless loop; the Iron Turret Wall takes its turret back, where the server
called a function only a client answers; and a particle pad touched by a character with no root
part goes on working. The Party Boombox has no music in its model, so it only bounces, as the
original did. The Iron Turret Wall's turret is a HopperBin, which Roblox deprecated, so its client
script stays Luau.

Every other script is still the original Luau. Saving, bases, the market and the screens come
next.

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
