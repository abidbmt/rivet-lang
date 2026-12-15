# Vesteria: ported whole, slice by slice

A large game (plan step 22, MMO and RPG): Vesteria, Vesteria, Inc.'s RPG, from its released code
([berezaa/vesteria](https://github.com/berezaa/vesteria) at `d99de18`, Apache-2.0). What its kind's
makers struggled with is [research/large-games/vesteria.md](../../research/large-games/vesteria.md).

The release holds the code alone: no maps, models, animations or screens. So the port builds its own
world (Mushtown and the Mushroom Forest), draws each monster from parts, and writes every screen in
Rivet; every rule (levels, stats, damage, the monsters' minds, rewards, loot, death) is the
original's, held to its numbers by the tests.

## Slice 1: the first fields

A hero starts in Mushtown with a Stick and 10 gold. South of the town, Baby Shrooms, Shrooms, Elder
Shrooms and Chickens spawn, wander and come for anyone they see, and for each other, as the
original's do. Click to swing (a bow shoots where you aim, with arrows in the bag). A monster's
experience is split among everyone who hit it, and each of them gets their own roll of its loot; a
rare piece goes to one of them. Pick a pile up with its prompt. B opens the bag (wear, use, drop) and
what you wear; C opens your stats, where each level's three points go. A fallen hero leaves a
tombstone and goes home to Mushtown poorer. Night (a day is 20 minutes) brings more monsters, a level
stronger, and now and then a giant.

| File | What it holds |
|---|---|
| [items.rivet](items.rivet) | All 51 released items: name, rarity, icon, slot, damage, bonuses, what using one does, prices |
| [levels.rivet](levels.rivet) | Experience per level, and what a quest or a monster is worth, with tests against the original's numbers |
| [stats.rivet](stats.rivet) | A hero's numbers from level, points, gear and food, and one blow's damage, each the original's formula |
| [hero.rivet](hero.rivet) | The saved `Hero`, the player struct `Vitals`, levelling, the bag, wearing, using and dropping, regen, falling |
| [foes.rivet](foes.rivet) | The five monsters, their state machine `Mood`, sight, roaming, chasing and striking, spawn regions, night, giants, rewards |
| [loot.rivet](loot.rivet) | Piles on the ground, each owner's share, and picking up |
| [fight.rivet](fight.rivet) | The swing and the bow, heard on the server |
| [looks.rivet](looks.rivet) | Each client draws each monster around its body, with its level and health |
| [screen.rivet](screen.rivet) | Health, mana and experience, the bag, the stats, the fallen screen |
| [world.rivet](world.rivet) | Mushtown, the forest, the spawn regions, and the day |

```sh
cd compiler
cargo run -- test ../examples/vesteria            # 16 tests, off Roblox
cargo run -- test ../examples/vesteria --roblox   # and on real servers
cargo run -- place ../examples/vesteria           # build/place.rbxl: open it in Studio and press Play
```

## Pains it removes

- **11, 12, 16:** the original names 360 remotes by string, calls 25 it never made, and one of those
  bans the player. Here every remote is a `server remote fn`, checked whole, with `@limit`.
- **21, 22:** the original saves without a session lock, so a player in two servers duplicates
  items. `saved struct Hero` holds the lock, and a field added later loads its default.
- **26:** a monster's state was a dozen `StringValue`s and `NumberValue`s under its part. Here it is
  `tag struct Foe`, whose fields every client reads typed.
- **60:** the monsters' minds were a table of string states and a `transitionLevel` number. Here
  `Mood` says where each state may go, and a wrong move doesn't compile.
- **46:** in the original a monster's hit on a player is decided by that player's client, which
  sends "I was hit" or doesn't. Here the server decides.
- **41, 47, 49:** one `input struct` for every device; `ray` with `except:`; item icons in an
  `asset struct`, each id checked on Roblox.
- **1, 4:** the original's Chicken uses old field names, so its `maxHealth` is `nil` and it never
  spawns; `KindInfo` has no field a kind can leave out. Items' effects are an enum, `Effect`.

## Where the port differs from the original

Bugs of the original, fixed here:

- The Chicken spawns (its health was `nil`). The pear works (its `activationEffect` reads an
  undefined `item.id`, so eating one stopped with an error).
- Night and giant monsters give their bonus experience, gold and loot: the original works out
  `bonusXPMulti`, `goldMulti` and `bonusLootMulti` and then rewards with local multipliers of 1.
- A monster at night starts at its full health; the original multiplies it by `healthMulti` twice.
- Night monsters far from everyone go at dawn; the original checks `nightBoosted` but sets
  `nightboosted`, so they never did.
- A monster killed while every hitter is dead gives no experience; the original divides by 0.

Choices, since the original's assets and settings were never released:

- Characters are Roblox's own, with the original's walk speed (18) and jump (75). The original's
  stamina, sprint and roll come with abilities, in a later slice.
- Swing time, reach and arc are set here (`fight.rivet`), since they came from animations; the
  damage of each hit is the original's.
- Anyone may take a pile after 60 seconds; the original reads that time from a configuration
  asset never released.
- One place, so a fallen hero and a Mushtown rune go to Mushtown's spawn rather than teleport.
- Level-up and the pufferfish's line go to chat without their colour: Rivet types
  `DisplaySystemMessage` as a plain string, though Roblox reads rich text there.

Not yet ported: abilities and classes, quests and talk, parties, guilds, trading, shops, crafting,
professions, scrolls and name tags, pets, the other places and teleports.
