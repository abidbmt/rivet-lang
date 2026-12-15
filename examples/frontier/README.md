# Frontier: a strategy game

The strategy game of plan.md step 22, written, since the collection holds no licensed strategy game. A real-time strategy game in the line of Age of Empires 2 and StarCraft 2: gather, build, train an army, and break every other side's buildings. Its kind's difficulties are in [research/strategy.md](../../research/strategy.md).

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
10. Buildings, placed on free cells by workers, who build them over time; several workers build faster: town center, house, lumber camp, mining camp, mill, farm, barracks, archery range, stable, blacksmith, tower, wall.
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
27. The simulation is in whole numbers, with its own random numbers, so a match played again from its seed and its orders comes out the same: off Roblox and on it, interpreted and native, at every optimization level. Each match ends with a check number of its state, and a test replays a match to the same number. (Pain 69.)
28. Each player is sent, 10 times a second, only the units and buildings their side sees, and of those only what changed since they last heard, rounded to what the screen needs. (Pain 68.)
29. Scale: 1,600 units, 8 sides at 200, step within the server's frame; the bytes each player gets a second are measured beside careful hand-written Luau.
