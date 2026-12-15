# Zombie Strike

A large game (plan.md, step 22: survival and co-op): Kampfkarren and Megahammer's co-op zombie shooter, [Kampfkarren/zombie-strike](https://github.com/Kampfkarren/zombie-strike) at `9a3497e`, MPL-2.0, ported whole into Rivet. The original is 45,582 lines of Lua and 8,245 of TypeScript in two places: the hub (lobbies, inventory, shops, trading) and the mission (rooms of zombies, bosses, loot). What its makers struggled with, and the feature list, are in [research/large-games/zombie-strike.md](../../research/large-games/zombie-strike.md).

The port is under way. Files ported so far, each from the original's:

| Rivet | From the original | Checked against the original |
|---|---|---|
| [items.rivet](items.rivet) | `Core/Loot`, `Core/GunScaling`, `Core/ArmorScaling`, `Core/LootStyles`, `Core/LinearThenLogarithmic`, `Core/AttachmentsConstants`, `Core/QualityDictionary` | every gun type's numbers at five levels and five rarities, armor's health ([numbers.rivet](numbers.rivet)) |
| [campaigns.rivet](campaigns.rivet) | `Core/Campaigns` | written from the original's own tables by `original/campaigns.luau` |

## Running the original

The original's world isn't open: its maps, zombie and gun models, animations and the frames its scripts find by name were built in Studio and live in its places. Its modules that work out numbers run off Roblox, though:

```sh
eval "$(sh ../../tools/build-luau.sh)"
python3 original.py original/gun-stats.luau   # what numbers.rivet holds the port to
```

`original.py` fetches the original at its commit into `~/.cache/rivet/zombie-strike`, compiles its TypeScript with the roblox-ts of its day (0.3.2, from npm), and runs a drive with `luau`, its modules found by their path in the place, on `original/stand-in.luau`.
