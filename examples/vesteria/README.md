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
| [moves.rivet](moves.rivet) | Running, jumping and stamina |
| [skills.rivet](skills.rivet) | Regeneration and Ground Slam: mana, cooldowns, windup, and the ring each client sees |
| [shop.rivet](shop.rivet) | Mushtown's shelf, buying and selling by the shopkeeper |
| [party.rivet](party.rivet) | Parties of up to six: invitations, joining, leaving, kicking |
| [trade.rivet](trade.rivet) | Trading items and gold, both saves changed together |
| [gather.rivet](gather.rivet) | Trees and rocks: chopping and mining by the hero's woodcutting and mining, regrowth |
| [craft.rivet](craft.rivet) | Crafting the original's eight recipes |
| [fishing.rivet](fishing.rivet) | Ponds, ripples, casting, bites and reeling in |
| [screen.rivet](screen.rivet) | Health, mana and experience, stamina, the skill bar, the bag, the stats, the shop, crafting, the party, the trade, the fallen screen |
| [world.rivet](world.rivet) | Mushtown and its stall, the forest, the spawn regions, and the day |

```sh
cd compiler
cargo run -- test ../examples/vesteria            # 35 tests, off Roblox
cargo run -- test ../examples/vesteria --roblox   # and on real servers
cargo run -- place ../examples/vesteria           # build/place.rbxl: open it in Studio and press Play
```

## Slice 2: running, skills and the shop

Hold Shift (L3 on a gamepad) to run at twice the pace and a stud more: a point of stamina a second,
from 3. Each jump costs half a point. Out of stamina, a hero can neither run nor jump for 2 seconds;
then it all comes back in 3. Press 1 for Regeneration (5 mana, every 10 seconds: heals everyone
within 10 studs by 6) and 2 for Ground Slam (10 mana, every 15 seconds: the hero's own blow on every
monster within 18 studs); each holds the hero still while they wind up. The shopkeeper at Mushtown's
stall sells potions, food, arrows and oak gear, and buys anything from the bag at its price.

## Slice 3: parties and trading

Walk up to another player: E invites them to your party, F asks them to trade. A party holds up to
six, led by whoever asked first; the leader may send anyone out, and if the leader leaves the game
the next to have joined leads. Each member who hits a monster gets a tenth more of its experience
(a fifth in a party of six). A trade shows both offers, items from the bag and gold; when both
say they are ready, it waits six seconds and goes through, and any change in between makes both say
so again. Gold loses three tenths on the way, as in the original.

## Slice 4: gathering, crafting and fishing

Swing at an oak west of the road for Oak Wood, at a rock east of it for Stone, and at the copper
rocks deep in the forest for Copper Ore: each blow wears it down by the hero's woodcutting or mining,
which axes and pickaxes raise, and everyone who hit it shares what it drops. V opens crafting: the
original's eight recipes, from an Oak Axe (10 Oak Wood) to a Copper Sword (30 Copper Ore). With the
Old Fishing Rod, click the pond by Mushtown to cast; when the bobber dips by a ripple, click again
within 2.2 seconds for a Fresh Fish.

## Slice 5: scrolls

Click a scroll in the bag, then the piece to read it on, worn or in the bag. A weapon scroll adds a
point of damage to a weapon, an armour scroll a point of defence to body armour, and a headgear
scroll raises a hat's own stats (the Mushroom Hat's jump) once more. A weapon or body armour takes
seven scrolls and a hat three, failed ones counted too; each that took shows as a star. The
original's scrolls all take, so none fails; a piece keeps its scrolls when it is worn, dropped or
traded, and never stacks with a plain one. Elder Shrooms drop weapon scrolls.

## Slice 6: chests, name tags, ink and the megaphone

Seven of the ten chests in the fields are out each half day, which turns at 1:00 and 13:00 UTC, the
same seven in every server. Hold E by one to break it: once each half day, if the hero is no more than ten
levels under the chest's. It flings out a fifth of the time gold, else a draw from the original's
lottery (potions for heroes up to level 5, armour and weapon scrolls, a megaphone from level 10),
and now and then a second. A Name Tag or an Ink & Quill writes a name or a line of story on a piece
of gear, which Roblox's filter has passed. A Megaphone sends a line to every server of the game.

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
- **11, 46:** a skill's mana, cooldown and damage are checked on the server. The original's client
  says which monsters a Ground Slam hit, and the server takes its word.
- **65:** the original's trade changes both players' data in memory, and each save is written on its
  own later, so a server that stops between the two loses one side's items or copies them.
  `Hero.trade` writes both or neither.
- **60:** a trade's countdown is `after(6) until deal.stage`: any change to the deal's stage ends it,
  where the original polls a ticket in a loop to see whether anything changed.
- **1, 4:** the original's Chicken uses old field names, so its `maxHealth` is `nil` and it never
  spawns; `KindInfo` has no field a kind can leave out. Items' effects are an enum, `Effect`.

- **52:** the megaphone's message comes from `MessagingService` untyped; Rivet has no form for
  servers that talk yet, so `writing.rivet` names the message's shape, `struct Heard`, and
  passes it where Roblox's API says `any`.
- **4, 3:** the original marks a scroll read on a piece as `{id, state}`, `state = -1` for one that
  failed, and the client names the piece by sending its own copy of the piece's data, which the
  server then hunts for. Here a piece holds `scrolls` and `failed`, and the client sends a `Spot`,
  `.Bag(place: 3)` or `.Worn(slot: .Weapon)`.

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
- Regeneration heals: the original's server half of it is empty, so it only drew its ring.
- A skill's rank makes it stronger: the original works the stronger number out and writes it where
  nothing reads it. Each hero has both skills at rank 1, as in the original, which has no way yet
  to raise them, so Regeneration heals 6 and Ground Slam reaches 18 studs.
- The shop checks the hero stands by the shopkeeper; the original's has a `todo` for it.
- A tree or rock that grows back forgets who hit it before; the original's keeps them as owners of
  every later harvest.
- Name tags, ink and megaphones work: the original's item files comment out the `network` module and
  the list of characters they check for, which their prompts and checks still use, so each stopped
  with an error.
- A chest's "too sturdy" line reads as meant: the original's says "too sturdy to for you".

Choices, since the original's assets and settings were never released:

- Characters are Roblox's own, with the original's walk speed (18) and jump (75), running and
  stamina. The original moves its characters itself and keeps stamina on each client; here the
  server keeps it, and a client only says when its hero jumps.
- Ground Slam's blow is the hero's own damage, as the original's is: its listed 25 is never read.
- Mushtown's shelf: the original keeps each shop's stock in its place files, never released.
- Gold that arrives in a trade is rounded down to whole coins; the original keeps the fraction.
- Each tree's and rock's toughness, harvests and regrowth, and the pond's ripples: the original
  reads them from place files never released.
- Fishing levels are left out: the original's never rise, since `grantProfessionExp` checks the
  experience against the next level without ever adding any, and fishing never calls it. The
  pond's catch is Fresh Fish alone, as the live place's pool holds; its test place's second fish
  names an item that was never made.
- Swing time, reach and arc are set here (`fight.rivet`), since they came from animations; the
  damage of each hit is the original's.
- Anyone may take a pile after 60 seconds; the original reads that time from a configuration
  asset never released.
- Ten chests and their levels; the original's are in place files never released. A chest leaves
  out the original's Ethyr, whose item the release doesn't hold, and its treasure-hunt relic, whose
  quest it doesn't either. One opened from too far is refused; the original also raises the
  player's cheat score.
- Names, stories and shouts are filtered with `TextService`, as Roblox asks; the original used
  `Chat:FilterStringForBroadcast`. A Luau execution task can't filter, so the tests check a name's
  rules and what it does to a piece, not the filter.
- One place, so a fallen hero and a Mushtown rune go to Mushtown's spawn rather than teleport.
- Level-up and the pufferfish's line go to chat without their colour: Rivet types
  `DisplaySystemMessage` as a plain string, though Roblox reads rich text there.

Not yet ported: classes and their skills (none of their skills was released), quests and talk (the
release holds only a test quest and a test talk), guilds, pets, the other places and teleports, and
a party's walk through a door to another place.
