# Melee and action combat: what its makers struggled with, and the game's features

Written 2026-12-15 for plan.md step 22's melee and action game, before any of its Rivet. The kind's games are in [large-games.md](large-games.md): Chivalry 2, Mount & Blade 2, Dark Souls, Elden Ring, Kingdom Come: Deliverance, Dark and Darker, Brawlhalla, Dragon Ball Xenoverse, Deepwoken, The Strongest Battlegrounds and Attack on Titan: Freedom War. What they lean on: hitboxes timed to animations, combos, many fighters near each other.

Roblox games first, since they met the same engine. None of the Roblox games' own developers has written how their combat works (Deepwoken, The Strongest Battlegrounds: searched 2026-12-15, nothing by Yielding Arts or Monad Studios), so the Roblox rows are the DevForum threads of the people building games like them. The other rows are what the studios said, in talks, blogs and patch notes. Each says whether it holds on Roblox and what Rivet could do.

## What was hard

| # | What was hard | Source | On Roblox | What Rivet could do |
|---|---|---|---|---|
| 1 | **A swing the attacker sees land, the server misses.** The server judges hits where it has the attacker, a little behind where the attacker's client has them, so "the player will see their sword hit but the server will not". | DevForum, [2020-06-07](https://devforum.roblox.com/t/614519); again [2024-04 to 08](https://devforum.roblox.com/t/2910826) | Holds: each client moves its own character, the server hears it late (pain 46). | Judge on the server, but against where the targets were when the attacker swung: the server keeps each fighter's recent places and looks back by the attacker's ping. A game form, written in the game; a form of Rivet's only if a second large game needs it (pain 46). |
| 2 | **Client-side hitboxes feel good and trust the cheat.** The common answer is "client sided hit detection, followed up with a server sided feasibility check" of a "somewhat lenient magnitude"; every game writes its own checks. | DevForum, [2020-06-07](https://devforum.roblox.com/t/614519), [2024-06-03](https://devforum.roblox.com/t/3002930) (106 likes) | Holds. | Nothing a client says decides a hit: it sends only the press (an `input struct`, checked and limited, pains 11, 16). The server's look-back (row 1) is what makes that feel fair. |
| 3 | **Animation markers fail on servers.** `GetMarkerReachedSignal` "stops firing at random" on server-side animations, after 2 or 20 hours or at start, and code that waits on it waits forever; about 8 developers report it, staff asked for a repro, no fix shown. Others "completely stop[ped] using animation markers as they're consistently unreliable". | DevForum, [2023-05-23](https://devforum.roblox.com/t/2391459), [2024-12](https://devforum.roblox.com/t/3331960) | Holds, and markers on the client can't be trusted for hits (row 2). | A move's times are data both sides read: wind-up, the blade's path, recovery, each a number in the move. The server sweeps the blade from that data, the client draws the same data, so the hit is timed to what players see without any event from an animation (pain 48). |
| 4 | **The client sees a server-played animation late.** "On the server, the hitbox and animation are perfectly synchronized. However, on the client, the animation appears to be delayed." | DevForum, [2025](https://devforum.roblox.com/t/3509907) | Holds: animations replicate behind the hit. | The server sends when a swing started as a `Moment`, the clock both sides share (pain 61), and each client draws the swing from that moment, so the client's blade is where the server's is. |
| 5 | **A blade swept frame to frame misses a fast swing and counts one body many times.** RaycastHitbox hit 1 of 5 bodies in a 3-frame swing; ShapecastHitbox and ClientCast told of one body up to 5 times. | Rivet's own run on Roblox, [hits.md](hits.md), 2026-12-15 | Holds for every library in the collection. | Sweep the arc as an arc, not as straight segments: each step asks which bodies' angles the blade passed between last step and this one, within its reach, so a 3-frame swing passes the same bodies as a 12-frame one; and each swing keeps whom it hit. Written in the game; a form if a second game needs it (pain 47). |
| 6 | **Unreal's own traces miss when a frame hitches.** A studio's talk on "melee hit detection with no compromises": caching the weapon's shapes and the animation's transforms to "catch up" the sweeps missed while lagging or hitching. | Unreal Fest Gold Coast, Digital Confectioners, [2024-11-07](https://forums.unrealengine.com/t/2109804) | Holds: a Roblox server frame can stall too. | Same as row 5: a step sweeps from where the blade was at the last step's time to where it is now, however long the step was. |
| 7 | **Hits from the weapon's length, set up by hand, were slow to build.** Chivalry's developers moved to traces that "fire automatically along the weapon's length", from third-person animations, and said lag stays a factor. Chivalry's 2013 patch notes moved kicks and shield bashes to tracers and list desync bugs with counterattacks. | Torn Banner Q&A ([moddb](https://www.moddb.com/news/your-questions-answered), read through search 2026-12-15); [Valve update 10948](https://store.steampowered.com/news/10948) | Holds. | A weapon names its reach and width once; every move of it sweeps them. |
| 8 | **Stuns that end early mid-combo.** A stun kept as a timer that resets only at 0 lets the victim swing back after 0.75 s mid-combo; the answers: each hit sets the stun again, or a counter so the latest stun wins, or an end time. A `task.wait` after a hit lets the victim attack mid-combo. | DevForum, [2021-11-30](https://devforum.roblox.com/t/1570629), [2024-10](https://devforum.roblox.com/t/3224325), [2024-12](https://devforum.roblox.com/t/3313895) | Holds: it is game logic, the same in Luau. | A fighter's stance is a state machine (pain 60): `Staggered(until: Moment)` is a case, so a hit moves it to a new case with a later end, and a swing can only start from the cases that allow one, checked as Rivet compiles. |
| 9 | **Inputs lost between moves.** Games like The Strongest Battlegrounds keep a held key as the buffer, so a block pressed during a stun fires when the stun ends; a community "BufferModule" exists "to help combat input latency". | DevForum, [2024-05-27](https://devforum.roblox.com/t/2985282), [2021](https://devforum.roblox.com/t/954045) | Holds. | A press during recovery is kept for a short time and runs when the fighter can act: game code on the server, from `on X.Pressed`. |
| 10 | **Knockback and ragdolls stutter for everyone else.** A server-side knockback on a player's character "looks laggy to other clients"; network ownership to the server or to the player didn't fix it; the answers were a client-side copy, or moving attachments. Ragdolls in TSB-like games hand ownership around, adding a round trip. | DevForum, [2024-02-19](https://devforum.roblox.com/t/2845470), [2024-09](https://devforum.roblox.com/t/3183722) | Holds: a player's client owns its character's physics. | The player's own client pushes its character, told by a client remote with the push; the server sends it, and keeps the hit's effects. Bots are the server's and move in code, so they never stutter. |
| 11 | **Many Humanoids are slow.** "Hundreds of humanoids" bog a server down in physics; the answers: no Humanoid when it doesn't need physics, an AnimationController, positions set in Heartbeat or `BulkMoveTo`, and only the data needed sent, since "client-side NPCs use no network bandwidth". | DevForum, [2022-04-18](https://devforum.roblox.com/t/1760085), [2019](https://devforum.roblox.com/t/371319), [2023](https://devforum.roblox.com/t/2706625) | Holds (pain 50). | Bots are an `entity struct` on the server, no Instance at all: their place, facing and stance are columns. Each client draws them as its own models, from a few bytes a bot sent unreliably at a fixed rate, packed by Rivet (pain 13). |
| 12 | **A battle of hundreds is CPU bound.** Bannerlord aimed at "800 characters, at 60FPS" on high-end CPUs, and "relies even more on CPU usage than Warband", from "hundreds of characters, more advanced animations, an Inverse Kinematics system, individual AI, formation AI"; it uses Data Oriented Design for parallelism, 60 to 70% of a frame parallel. Warband players found battles CPU bound on one thread. | TaleWorlds dev blog via [wccftech, 2017-09-16](https://wccftech.com/mount-targeting-800-characters-at-60fps/amp/); [Steam discussion](https://steamcommunity.com/app/48700/discussions/3/1840188800802153660) | Holds, harder: one Luau thread unless Actors (pain 64). | Data in columns (`entity struct`), a grid so each fighter asks only its neighbours, and AI that thinks a few times a second, staggered, not every frame. Actors stay out until the step measures past its budget. |
| 13 | **Who sees what, when many fight near each other.** Chivalry 2's patch 2.2.3 made a "major replication fix to address teleporting of players", a fix for warping when players "leave and re-enter the players' field of view", and attacks "not animating when queued from outside a player's view"; the outlet tied some animation issues to server performance. | Chivalry 2 hotfix, [2021-11-10, reported 2021-11-12](https://www.player.one/chivalry-2-patch-223-fixes-rampant-teleporting-and-animation-issues-143721) | Holds: Roblox streams and replicates near players first. | A swing a client starts drawing late, or from out of view, starts from its `Moment`, partway through, never from its start. |
| 14 | **A battlefield with many soldiers in peer-to-peer lagged, and moved to servers.** For Honor's battlefield ran on "a distributed peer-to-peer deterministic simulation"; players reported lag and disconnects, and Ubisoft moved to dedicated servers in 2017. Its AI for many soldiers needed tools and tests "to validate design intent". | GDC 2017, Doll and Guilbeault ([Game Developer](https://gamedeveloper.com/design/video-deterministic-vs-replicated-ai-building-i-for-honor-i-s-battlefield)); [Tom's Hardware](https://www.tomshardware.com/news/for-honor-dedicated-server-update,35103.html) | Roblox has only servers, so the first half is moot. The second holds. | Bots' choices are plain functions of what they see, tested off Roblox with `rivet test`, many fighters at once in a test. |
| 15 | **Latency stretches i-frames and makes hits land at range.** In the Souls games what the attacker sees decides a hit, so someone "in range on their screen" hits you when you aren't on yours; a modder's Dark Souls 3 fix: higher latency increased rolls' invulnerability. | [Steam, Elden Ring discussions](https://steamcommunity.com/app/1245620/discussions/0/3758850346171791546); [Nexus mod 1021](https://www.nexusmods.com/darksouls3/mods/1021) (player and modder claims) | Holds for a look-back (row 1): look back too far and the victim's dodge is undone. | Look back by at most a cap (250 ms), and a dodge's i-frames are judged on the server's clock, never the attacker's. |
| 16 | **Combat timing is tuned by feel, by hand.** A developer of a Deepwoken-like parry "can't find the right values for startup, stun, and cooldowns". | DevForum, [2022](https://devforum.roblox.com/t/1700810) | Holds (pain 54). | Every timing is a number in one table of moves, and tests read the table: a parry window, a stagger and a recovery checked against each other ("a parried light attack leaves the attacker open longer than the parrier's fastest swing"). |
| 17 | **Server Authority caps animation tracks.** Roblox's Server Authority (full release 2026-07-09) runs "eight playing animation tracks per Animator", and its remotes "aren't synchronized with the shared timeline". | [platform/roblox.md](../platform/roblox.md), DevForum [t/4727993](https://devforum.roblox.com/t/4727993) | Holds for games that opt in. | Moves drawn in code, not as layered tracks, keep the game clear of the cap; the game stays off Server Authority for now. |

Rows 1, 3, 5, 8, 11 and 12 shape the game most. None needs Roblox to change. Row 3 is in [platform/roblox.md](../platform/roblox.md) for the platform watch: animation markers failing on servers, open since 2023.

## What it means for the pains

- **46** (where a player is): a look-back of each fighter's places is the melee half; the game writes it, and the tactical shooter's port meets the other half.
- **47** (hits): an arc swept as an arc. `rivet.hits` has `ray` and `players_near`; a swing is neither, and bots aren't players.
- **48** (animations): moves as data, drawn by each client, instead of tracks and markers.
- **50** (NPCs): bots as entities with no Instance on the server.
- **60** (state machines): a fighter's stance.
- **13** (sending less): many bots' state each tick, packed small.
- **36, 38, 63, 64** (speed): the step of many fighters, measured.

## The features, before any Rivet

From what the games above do, written before the game's code so the game isn't picked to fit Rivet's forms.

**The fight**

1. Four weapons, each with its own moves and feel: a sword (even), a greataxe (slow, heavy, wide), a spear (long and narrow, thrusts) and a pair of daggers (fast, short). Picked before each life.
2. Light attacks chain into a combo of three or four moves, each a different swing (left, right, overhead, thrust); the last knocks back.
3. A heavy attack, held to wind up longer, hits harder and breaks a block.
4. Every move has a wind-up others can read, a time the blade can hit, and a recovery.
5. A hit lands where the blade passes in that time: the blade's arc, its reach and height, swept every server step, never missing a fast swing, hitting each fighter once a swing.
6. A blade that meets a wall glances off and staggers its wielder.
7. Block, held: stops hits from the front at the cost of stamina; a heavy hit or no stamina breaks the guard.
8. Parry: a block raised just before a hit lands staggers the attacker, costs nothing, and the parrier's next swing is quicker (a riposte).
9. Feint: a wind-up cancelled by the block key, for stamina.
10. Dodge: a quick step with a moment no hit lands, for stamina, on a short cooldown.
11. Stamina: spent on swings, blocks and dodges, coming back while you rest.
12. Stagger: a hit interrupts a wind-up; each hit sets a new stagger end, so a combo holds its victim, and the finisher knocks back.
13. A press during recovery runs when the fighter can act.
14. Hits feel heavy: a short pause on the swing, sparks or blood, a sound, a number.
15. A hit judged where the target was when the attacker swung, looked back by the attacker's ping, at most 250 ms.

**Many fighters**

16. Two sides, each filled with bots up to a size (40 a side to start), players on top.
17. Bots fight by the same rules and moves as players: they choose a target, close in, keep their distance from friends, circle, swing, block and sometimes parry.
18. At most a few attack one fighter at once; the rest wait their turn around them.
19. A bot thinks a few times a second, its turn staggered among the rest.
20. Bots are data on the server, drawn by each client from a few bytes a bot.
21. Each fighter asks only the fighters near it, through a grid.

**The battle**

22. A battle: each side has reinforcements; a fighter that falls costs one, and a side with none left and nobody standing loses. Ten minutes at most: more left wins.
23. Fallen players come back in waves, picking their weapon while they wait.
24. A field with ruins, walls and a hill, so walls matter.
25. Between battles: the result, the best fighters, then the next battle.

**Around it**

26. A screen: health, stamina, the weapon and the combo's step, each side's reinforcements, the clock, a feed of falls, a board on Tab, the weapon pick while waiting.
27. Saved: each player's falls dealt and taken, battles won, and the weapon they last chose; falls dealt and wins on the leaderboard.
28. Every device: keyboard and mouse, gamepad, touch.
29. The camera faces where the player looks while they fight.

**Measured** (plan step 22): compile time, `rivet check` time and the editor's response on the game; the server's step with every bot fighting; the bytes each player gets a second; and the step's speed beside hand-written Luau of the same work.
