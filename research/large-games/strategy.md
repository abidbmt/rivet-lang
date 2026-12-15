# Strategy: what its makers struggled with

Read on 2026-12-15 for plan.md step 22, before the strategy game (`examples/frontier`) was written. The kind's games are in [large-games.md](large-games.md): Age of Empires 2, StarCraft 2, Empire at War, Total War: Warhammer 3, Crusader Kings 3, Battlezone: Combat Commander, Mount & Blade 2, Foxhole. Roblox games came first, since they met the same engine: Astro Force and Conquest: Napoleonic Wars, both real-time strategy games on Roblox whose developers wrote up what went wrong.

Each difficulty: what was hard, with its source and date; whether it holds on Roblox; what Rivet could do.

## On Roblox

**1. Units as Roblox parts the server moves cost too much to send.** Astro Force's first version CFramed a server part per unit every Heartbeat and "the bandwidth was insane"; a second version kept positions in a script, sent them 10 times a second, and let each client interpolate. 100 moving units went from 35 KB/s to 10 KB/s once positions were rounded into 16-bit integers, then halved again by bit-packing 32 bits a unit. Atrazine, [How we reduced bandwidth usage by 60x in Astro Force](https://devforum.roblox.com/t/how-we-reduced-bandwidth-usage-by-60x-in-astro-force-roblox-rts/1202300), 2021-05-03. Conquest: Napoleonic Wars says the same: units are "fake" on the server, data alone, and clients make the models; arrays instead of dictionaries; Vector2int16 for integers; updates every 10 frames, for 800 units. WoloPoints, [How we are developing an RTS game with good performance for more than 200+ units](https://devforum.roblox.com/t/how-we-are-developing-an-rts-game-with-good-performance-for-more-than-200-units/3281168), 2024-12-01. A third developer's 300 to 500 server-moved parts took ping to about 10 seconds, and every answer was "custom replication". [Extreme latency on 300+ units](https://devforum.roblox.com/t/extreme-latency-on-300-units-10k-ms/3462416), 2025-02-10.
- *Roblox:* holds. Roblox replicates every changed property of every part to every client; nothing in the engine sends a value rounded, or only what a player can see.
- *Rivet:* already most of it. A `client remote fn` of a list of structs is packed by shape, an int field whose every value fits 2 bytes goes as 2 bytes (`crate::ranges`), and a list read in one `for` makes no table per item. What is left by hand is the *which*: only what changed since that player last heard, and only what they may see. Pains 73 and 74, below.

**2. Rounding by hand makes code hard to read and caps the map.** Astro Force lists its own costs: coordinates capped at about ±6,553 studs, less accuracy, "harder to read", and a dependence on Vector2int16 staying in the engine; a unit's id is 11 bits, so 2,048 units. Conquest writes `UnitData[1]` for `UnitData.UnitID` to save bytes. Same sources.
- *Roblox:* holds: a remote sends a number as 8 bytes unless the game packs it.
- *Rivet:* answered: the field keeps its name, `x: int` worked out with `math.clamp(…, 0, 65535)` goes as 2 bytes, and the program reads `view.x`.

**3. Ground height by raycast costs too much per unit.** Astro Force reads a unit's height from a heightmap of its grid, "about 10x faster than raycasting"; a thread on 1,000 units asks how to afford two raycasts a unit a second. [How would I manage thousands of units using raycasts](https://devforum.roblox.com/t/how-would-i-manage-thousands-of-units-using-raycasts-to-move-in-an-rts-game/3236096).
- *Roblox:* holds.
- *Rivet:* nothing to add: a game keeps its own grid. Frontier's map is flat cells; heights would be one more column.

**4. Collisions and pathfinding are the game's own.** Units that are data have no physics, so Conquest's readers ask how they collide; the answer is a spatial hash grid and cylinders by hand. Roblox's `PathfindingService` is one search a unit; FastFlow and "Custom Swarm Pathfinding" are flow-field modules for many units going one way, and a reply warns that flow fields fit only when units share a goal. [FastFlow](https://devforum.roblox.com/t/fastflow-fast-flowfield-generation-for-performant-swarm-pathfinding/3280348), 2024.
- *Roblox:* holds: `PathfindingService` is per agent and yields.
- *Rivet:* the game's code, written in Rivet; the speed is the compiler's (limit 2). A flow field is a `buffer` of one byte a cell, filled by a breadth-first walk.

**5. Hidden units must never reach the client.** Fog drawn on a client is only a picture: an exploiter reads every unit it was sent. The server must stop sending what a player can't see. [Fog of War in Astro Force](https://devforum.roblox.com/t/fog-of-war-in-astro-force-rts/1342996); [How do you replicate server changes to only some clients?](https://devforum.roblox.com/t/how-do-you-replicate-server-changes-to-only-some-clients/3137973).
- *Roblox:* holds, and worse: what the server puts in `workspace` goes to every client. Only a remote sent to one player keeps a secret.
- *Rivet:* pain 57 names it ("everything a client gets can be read"). Frontier sends each player only what their side sees. Pain 73 below asks for a form for it.

**6. Moving many parts on a client is slow.** Conquest welds a unit's parts to its root and moves the root, since `PivotTo` "is slow"; a reply measured `BulkMoveTo` 70% faster for 1,000 roots. Same thread, 2025-12-26.
- *Roblox:* holds.
- *Rivet:* `workspace.BulkMoveTo` is Roblox's own and typed; Frontier moves every unit a frame with one call.

## The rest of the kind

**7. A simulation that must come out the same on every machine is the hardest part.** Age of Empires ran the same simulation on every machine and sent only commands, two turns of 200 ms ahead; "difficult to get running initially". Bettner and Terrano, [1500 Archers on a 28.8](https://www.gamedeveloper.com/programming/1500-archers-on-a-28-8-network-programming-in-age-of-empires-and-beyond), GDC 2001. Twenty years on, Age of Empires 2: Definitive Edition still ships fixes for desyncs: a world random number drawn during the loading screen desynced every Arabia game at once (update 145651), a map desynced across platforms (153015). BOID, an RTS of 1,400 units, desynced across processors on floating point and moved to 64-bit fixed point, losing every library that used floats. Hryniv, [Cross platform RTS synchronization and floating point indeterminism](https://gamedeveloper.com/programming/cross-platform-rts-synchronization-and-floating-point-indeterminism), 2015-01-07. Crusader Kings 3 players still report out-of-sync drops every few in-game days after the Travel & Tournaments and Khans of the Steppe updates ([Paradox forum](https://admin-forum.paradoxplaza.com/forum/threads/out-of-sync-multiplayer.1584672)).
- *Roblox:* lockstep between clients doesn't fit: the server is always there and trusted, and a client sent everything reads everything (5). But "the same everywhere" still matters on the server: a match played again from its seed and its commands (a replay, a bug report, a test) must come out the same, off Roblox and on it, interpreted and native.
- *Rivet:* hard limit 1 already says every optimization level gives the same result. An `int` is exact, `//` and `%` on ints are exact, so a simulation in ints is the same everywhere Luau runs; `math.random` and `Random.new` are not the same off Roblox and on it. Pain 75, below. Frontier's simulation is in ints with its own random numbers, and a test plays a whole match from a seed and its commands and checks the result off Roblox and on it.

**8. One path a unit is too slow for armies.** Supreme Commander 2 made one flow field per order, "even if I have 500 units selected — I create one path" (Chris Taylor, [interview](https://www.engadget.com/2009-06-09-interview-chris-taylor-on-supreme-commander-2-part-two.html), 2009-06-09); StarCraft 2 steers groups with flocking on top of a path (GDC 2011, secondhand). [howtorts](https://howtorts.github.io/2014/01/04/basic-flow-fields.html) teaches the same.
- *Roblox:* holds (4).
- *Rivet:* game code. Frontier keeps a flow field a goal, shared by every unit going there, and invalidates them when a building changes the map.

**9. Sending only what changed, predicted ahead.** Planetary Annihilation's server sends each value as a curve, a keyframe only when it changes, linear between them, so a 50-second build is two keyframes; the server doesn't send units a player can't see. Late game, six players, an hour in: under 1 Mbit a player. Forrest Smith, [The Tech of Planetary Annihilation: ChronoCam](https://www.forrestthewoods.com/blog/tech_of_planetary_annihilation_chrono_cam/), 2013-10.
- *Roblox:* holds, and the budget is far smaller: Astro Force calls 40 to 50 KB/s exceptional (1).
- *Rivet:* pain 74. Frontier sends a construction's start and end, a unit's state only when its rounded state changes, and nothing for a unit at rest.

**10. Thousands of units cost CPU in logic, not only drawing.** Total War split battle logic from drawing so the logic runs ahead on other threads, and every projectile is simulated; "check requests must be managed carefully". [Designing Total War: Warhammer II to handle tons of units](https://gamedeveloper.com/design/designing-i-total-war-warhammer-ii-i-to-handle-tons-of-units-and-massive-battles), 2018-02-02. Bannerlord's battle AI is three layers, unit, formation and tactics, and running it for hundreds of agents needed parallel processing; its benchmark is 1,000 against 1,000 ([combat AI blog](https://www.gamebanshee.com/k4h4h); [benchmark](https://mynewsdesk.com/uk/bastion-uk/pressreleases/taleworlds-entertainment-announce-mount-and-blade-ii-bannerlord-benchmark-tool-3141932)).
- *Roblox:* holds; Roblox's Actors are the only way to more cores (pain 64), and an Open Cloud task runs no Actor.
- *Rivet:* limit 3's full server. Frontier steps at 10 ticks a second, with a spatial grid so a unit looks only at its neighbours, and is measured at 1,600 units (8 sides at the cap of 200) and at 5,000.

**11. Line of sight and terrain confuse players.** Ground that looks flat from above blocks a soldier's view, so ordered units walk forward to shoot; the AI's paths look odd at junctions that seem open. Same Total War article.
- *Roblox:* holds for a 3D map. Frontier's map is flat cells, and sight is a circle of cells.
- *Rivet:* nothing.

## What joins the pain list

**73 (Salient's, which found it too). What each player is sent is picked by hand.** Fog of war is a server filter written per game.

**74. Only what changed since a player last heard is worth sending, and finding it is written by hand.** Astro Force, Conquest and Planetary Annihilation each keep, per player, what was sent last and compare by hand. A `synced var` sends everyone everything; a `player struct` sends one player their own. Neither sends "these units, as this player sees them".

**75. A simulation meant to come out the same everywhere has no help.** Floats differ across machines, Roblox's random numbers aren't Luau's off Roblox, and a map's order of keys is Luau's. Replays, bug reports and tests that replay a match need it. Rivet's ints are exact and its optimizations keep results (limit 1); what's missing is a check that a part of the game uses only what comes out the same.

All three are in Frontier's feature list, answered by game code for now, so the code shows what a form would replace.
