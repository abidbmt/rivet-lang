# Frontier: a strategy game

The strategy game of plan.md step 22, written, since the collection holds no licensed strategy game. A real-time strategy game in the line of Age of Empires 2 and StarCraft 2: gather, build, train an army, and break every other side's buildings. Its kind's difficulties are in [research/large-games/strategy.md](../../research/large-games/strategy.md).

## The features

Written before any Rivet, from what Age of Empires 2 and StarCraft 2 do and what Astro Force and Conquest: Napoleonic Wars found on Roblox. Each is done when it plays so on real Roblox.

**A match**

1. Up to 8 sides on one map, each a player or the computer. Between matches a lobby: each player takes a side, picks a team or none, and adds or takes out computer sides. The match starts when everyone is ready, or 30 seconds after the first is, with at least two sides; a player alone plays the computer.
2. A side wins when every side not on its team has lost; a side loses when it has no buildings and no units left, or resigns. The end shows the winner and each side's score: units made and lost, buildings, resources gathered, kills.
3. A player who leaves during a match hands their side to the computer.
4. Each player's record is saved: matches, wins, losses and a rating, on the leaderboard.

**The map**

5. A grid of 128 by 128 cells of 4 studs, made from a seed: grass, water that nothing crosses, forests, gold, stone and berry bushes. Every client makes the same map from the seed, so only the seed is sent.
6. Each side starts at its own place on a ring, with a town center, three workers, a scout, and berries, trees, gold and stone nearby, the same for every side.
7. Fog of war: a side sees what its units and buildings see. Ground it saw once stays shown, dimmed, with the buildings it saw there as it last saw them. The server never sends a player a unit or building their side can't see.

**The economy**

8. Four resources, food, wood, gold and stone. A worker gathers from a tree, a mine, a bush or a farm, carries up to 10, and walks it to the nearest town center or camp that takes it, then goes back for more; when the spot runs out it finds the nearest of the same.
9. Population: each unit takes one place, each house gives 5 and a town center 5, up to 200.
10. Buildings, placed on free cells by workers, who build them over time; several workers build faster: town center, house, lumber camp, mining camp, mill, farm, barracks, archery range, stable, siege workshop, blacksmith, tower, wall.
11. Each building that trains or researches has a queue of 5, paid when queued, refunded when cancelled, and a rally point where what it trains walks.
12. Research at the blacksmith (+1 melee attack, +1 ranged attack, +1 armor, twice each) and the town center (gathering 25% faster, carrying 5 more), each once.

**The army**

13. Units: worker, scout, spearman, swordsman, archer, knight and ram. Each has health, attack, armor against melee and ranged, range, sight, speed and cost. Counters: spearmen beat cavalry, archers beat spearmen, knights beat archers, rams beat buildings and take little from arrows.
14. Melee hits at once; arrows fly and land, and a tower shoots arrows at what comes into range.
15. Units fight on their own: idle units attack what comes into their sight, and chase it a short way.
16. Orders: move, attack a unit or building, attack-move (fight whatever is met on the way), gather, build or repair, and stop. Several units sent to one place go there together, each finding its own spot.
17. Paths go around water, forests and buildings, and a group going to one place shares one path search.
18. Units don't stand inside each other: they push apart.

**Playing it**

19. A camera from above, moved with the keys, the stick or the screen's edge, and zoomed.
20. Select with a click or a dragged box, add with Shift. Select every idle worker with one key and the whole army with another.
21. The right button gives the order that fits what is under it: attack an enemy, gather a resource, build an unfinished building, or move.
22. A panel shows what is selected, its health and what it can do: buildings to place, units to train, research, with their costs and keys. Placing a building shows where it goes, and whether it fits.
23. The top bar shows food, wood, gold, stone and population; a minimap shows the map, what the side sees, and where the camera is.
24. It plays with a keyboard and mouse, a gamepad, and touch.

**The computer**

25. A computer side plays the same game through the same orders a player sends: it trains workers, gathers, builds houses before it runs out of room, builds barracks and an archery range, trains an army, and attacks in waves that grow.

**Under it, from the study**

26. The server steps the match 10 times a second (Age of Empires' turns, Planetary Annihilation's ticks), and every client draws between steps.
27. The simulation is in whole numbers, with its own random numbers, so a match played again from its seed and its orders comes out the same: off Roblox and on it, interpreted and native, at every optimization level. Each match ends with a check number of its state, and a test replays a match to the same number. (Pain 75.)
28. Each player is sent, 10 times a second, only the units and buildings their side sees, and of those only what changed since they last heard, rounded to what the screen needs. (Pains 73 and 74.)
29. Scale: 1,600 units, 8 sides at 200, step within the server's frame; the bytes each player gets a second are measured beside careful hand-written Luau.

## Playing it

About 6,000 lines of Rivet in 22 files. Every client makes the map from the seed; the server runs the match and sends each player what their side sees.

```sh
cd compiler
cargo run -- place ../examples/frontier            # build/place.rbxl: open it in Studio and press Play
cargo run -- test ../examples/frontier --roblox    # the tests, and those that reach Roblox on a real server
cargo run -- bench ../examples/frontier            # a step of 1,600 units at war
```

In the lobby, press Ready; a player alone plays the computer, and more computers can be added. Then:

| Do | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Move the camera | arrow keys, or the screen's edge | left stick | the minimap |
| Zoom | `-` and `=` | L2 and R2 | |
| Select | click, or drag a box; Shift adds | A; Select adds | Select; Add adds |
| Order | right click | B | Order |
| What the panel offers | Q W E R A S D F | X, Y, L1, R1, D-pad | its buttons |
| Every idle worker | `.` | L3 | Idle worker |
| The whole army | `,` | R3 | Army |

| File | What it holds |
|---|---|
| [numbers.rivet](numbers.rivet) | Whole-number space: cells, steps of 1/64 stud, the eight ways, facing, the square root, the dice |
| [rules.rivet](rules.rivet) | Resources and costs, units, buildings, research, and the blows each deals |
| [map.rivet](map.rivet) | The map from a seed: land, what is left to gather, what stands where |
| [state.rivet](state.rivet) | A match: its sides, units, buildings, arrows, and the buckets units are found by |
| [paths.rivet](paths.rivet) | Flow fields, walked out only as far as a unit needs, at most 4,000 cells a step, and sliding along what blocks |
| [sight.rivet](sight.rivet) | Fog of war, stamped and unstamped as units move |
| [units.rivet](units.rivet) | Walking, fighting, arrows, towers, and pushing apart |
| [work.rivet](work.rivet) | Gathering, carrying, building, farming |
| [halls.rivet](halls.rivet) | Placing, finishing and razing buildings; queues and research |
| [orders.rivet](orders.rivet) | The commands a side gives, checked, logged with their step, and carried out |
| [computer.rivet](computer.rivet) | The computer side, through the same commands |
| [step.rivet](step.rivet) | One step, the check number, a match of computers, and a replay |
| [record.rivet](record.rivet) | Each player's saved record and rating |
| [play.rivet](play.rivet) | The lobby, the match on the server, its end and records |
| [wire.rivet](wire.rivet) | What each player is told: the units and buildings their side sees that changed |
| [show.rivet](show.rivet) | The client's world: the map, fog, units and buildings drawn between steps |
| [view.rivet](view.rivet) | The camera |
| [controls.rivet](controls.rivet) | Selecting, ordering, placing, and the panel's acts |
| [screen.rivet](screen.rivet) | The lobby, the top bar, the minimap, the panel, the end |
| [look.rivet](look.rivet) | Colors, sizes and materials |
| [scale.rivet](scale.rivet) | Eight armies of 200 at war: the step's bench, and each player's bytes |
| [main.rivet](main.rivet) | Players coming and going, and the lobby's clock |

## The pains it removes

73. **Each player is sent only what they may see,** and 74, **only what changed.** Not yet a form: `unit_news` in wire.rivet keeps what each player was told and compares, as Astro Force does by hand. What Rivet does give: the lists of structs go packed by shape, each field in the bytes its bounds need, with no table per unit.
75. **A simulation that comes out the same everywhere.** Ints are exact in Rivet and every optimization level keeps results (limit 1), so a match played from its seed and commands gives one check number off Roblox, on a real server, interpreted and native. The tests hold it to that.
13. **Sending less by hand.** `see_units(player, gone, fresh, moved)` is a call; the compiler packs it.
16. **Rate limits and checks.** `@limit(per_second: 30, units: 200)` on `command`, and every command is checked against the side's own units and buildings in orders.rivet.
41. **Every device.** One `input struct` gives keyboard, gamepad and touch their bindings: `@keys(.MouseLeftButton, .ButtonA, touch: "Select") pick: Aim`.
50. **NPCs at scale.** 1,600 units with no Humanoid and no part on the server: data in an `entity struct`, parts only on clients.
57. **What a client gets.** A client never hears of a unit its side can't see, so a cheat can't show it.
60. **State machines.** A unit's `Task` and the lobby's `Phase` are enums matched in full.

## Numbers

Measured on 2026-12-15, in this container (Luau 0.750), off Roblox unless said.

| What | Rivet | Careful Luau by hand |
|---|---|---|
| A step of 1,600 units at war (`rivet bench`) | 15 ms native, 21 interpreted | about 4.0 ms (see below) |
| A step of a match of eight computers, 10 minutes | 0.25 ms on average, 2.5 at most, native; 0.5 and 7.4 interpreted | |
| Bytes each player gets a second, 8 players, 1,600 units at war | 13,413 | 15,445 |
| `rivet build` | 0.25 s | |
| `rivet check` | 0.06 s | |
| Editor: a file opened to its errors / an edit to its errors / completion / hover | 59 / 36 / 17 / 0 ms | |

The step is not yet within a server's frame. A profile (`rivet profile`) puts 76% of it in pushing apart, and two thirds of that in `rivet_slot`, the check that an entity was not removed, which the compiler calls on every read of an entity's field in a list (`Unit_x[rivet_slot(Unit, unit)]`). The same Luau with that check taken out runs a step in 4.0 ms native instead of 14.0: the compiler has to look an entity up once where nothing can remove it. A careful hand writer packs facing and act into one byte, 8 bytes a moving unit; Rivet packs x, z, facing, health and act as one number of 5 bytes, 7 with the id.

The bytes are counted by the packing the compiler writes for `see_units` (scale.rivet), at 9 bytes a call, before Roblox's own compression.

## What it found in Rivet

- A remote field built by a function, `x: quarter(unit.x)`, took a varint, and an `entity struct`'s field of the same name, `unit.act = STILL`, made every struct's `act` unknown. Both fixed here (compiler/src/ranges.rs): a call gives the bounds of what its function gives, and an entity's field is its own.
- Entities in a plain list (`m.buckets[b]`) are checked at every field read; see Numbers.
- `for unit in Unit` goes in an order that depends on what was removed before, so a simulation that must come out the same keeps its own list, `m.units`, in the order made.
- `x ?? { ... }` isn't a form; `if let` or `?? return` did each job.
- `return f()` where `f` gives nothing is an error, so a function that ends a branch with one takes two lines.
- `if let Troop(id) = at` and names in `|` patterns aren't built yet: a `match` with an arm each.
- A struct field's default can't read a constant from another file.
- `camera.WorldToViewportPoint` gives `any`, so the box select works on the ground instead.
- `Released` of an `Aim` gives no point; the drag box keeps the last one.
- A `for` in a screen whose rows change what it reads is an error, so the panel has eight fixed buttons.
