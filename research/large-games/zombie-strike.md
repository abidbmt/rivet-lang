# Zombie Strike: what survival and co-op makers struggled with

Written 15 December 2026, before the port of Zombie Strike (plan.md, step 22: survival and co-op). Zombie Strike is [Kampfkarren/zombie-strike](https://github.com/Kampfkarren/zombie-strike) at `9a3497e`, MPL-2.0, archived April 2023: a co-op shooter on Roblox by Kampfkarren and Megahammer, live from September 2019 to July 2020. Its repository holds 45,582 lines of Lua and 8,245 of TypeScript (roblox-ts 0.3), in two places: the hub (lobby, inventory, shops, trading) and the mission (rooms of zombies, bosses, loot).

Roblox games come first, as plan.md asks, and the first of them is Zombie Strike itself: its 665 commits are the makers' own record of what broke. Then the other Roblox games of its kind, then the games outside Roblox.

Each difficulty: what was hard, with its source and date; whether it holds on Roblox; what Anvil could do.

## Zombie Strike's own history

The 170 commits whose messages say fix, bug, exploit, lag, data or race, read one by one. Grouped by what went wrong:

**Items copied, and trades that broke.**

- *Hard:* items were duplicated, so the makers "poisoned" duplicated inventories: a trade checks that no two items share a UUID, and refuses with "Your inventory has duplicated items" ([76073ad](https://github.com/Kampfkarren/zombie-strike/commit/76073ad), 2019-12-06). Trades broke three more times: an equipped item gone (`if item then`, [9b029f3](https://github.com/Kampfkarren/zombie-strike/commit/9b029f3), 2020-01-27), a trade cancelled for an inventory change that wasn't one ([32a97dd](https://github.com/Kampfkarren/zombie-strike/commit/32a97dd), 2019-11-30), and pets in trades ([55969a2](https://github.com/Kampfkarren/zombie-strike/commit/55969a2), "maybe fix trading bug?", 2020-01-26).
- *Holds on Roblox:* yes. Two saves can't be written together, so a crash between them copies or loses an item (pain 65).
- *Anvil:* `Saved.trade(a, b, |x, y| ...)` already writes both or neither. The port's trades go through it, and the duplicate check stays only if the trade still needs it.

**A save wiped by a slip in an update.**

- *Hard:* opening a treasure chest with a full inventory wiped the inventory: the update function's early `return` gave `nil`, which DataStore2 saved ([ec0d21d](https://github.com/Kampfkarren/zombie-strike/commit/ec0d21d), 2019-12-04). Levels didn't save ([9db297a](https://github.com/Kampfkarren/zombie-strike/commit/9db297a), 2019-09-20). Errors in `UpdateAsync` were handled only after launch, with a mock failure to test retries ([af21687](https://github.com/Kampfkarren/zombie-strike/commit/af21687), 2019-11-13).
- *Holds on Roblox:* yes (pain 21).
- *Anvil:* a `saved struct` is changed in place, so there is no update function to return `nil` from; retries and budgets are Anvil's. Nothing new needed.

**Bandwidth from many hits.**

- *Hard:* a shotgun's every pellet fired its own damage-number remote, which "causes bandwidth problems"; the fix queues them and sends one remote per frame on `Heartbeat` ([2583a07](https://github.com/Kampfkarren/zombie-strike/commit/2583a07), 2020-01-13). Effect names went out as strings ("Shoot", "Explosion", "Shatter") until they were swapped for numbers ([36cf254](https://github.com/Kampfkarren/zombie-strike/commit/36cf254), "Optimize Effect throughput", 2020-02-25).
- *Holds on Roblox:* yes (pain 13, and limit 3's bytes for each player).
- *Anvil:* an enum already goes as a number, and a remote's values are packed. Calls of one remote in one frame each still go as their own send: the port measures the shotgun's bytes, the batched Luau against Anvil's, and if one call per pellet costs more, sending a frame's calls of a remote together is filed for the compiler.

**A zombie's life after it ends.**

- *Hard:* the bomber zombie blew up after it died ([adb227a](https://github.com/Kampfkarren/zombie-strike/commit/adb227a), 2019-11-29), its fuse sound and fire kept going ([46b14be](https://github.com/Kampfkarren/zombie-strike/commit/46b14be), same day), and it broke gates ([2171f0f](https://github.com/Kampfkarren/zombie-strike/commit/2171f0f), 2019-12-03); each fix adds `if not self.alive then return end` or stops one more effect by hand. An error in a death handler stopped the zombies after it, fixed by moving from `coroutine.wrap` to `FastSpawn` ([bbacba2](https://github.com/Kampfkarren/zombie-strike/commit/bbacba2), [8af7506](https://github.com/Kampfkarren/zombie-strike/commit/8af7506), "Truly fix zombie death safety", 2019-11-26). Every zombie carries two Maids, `aliveMaid` and `maid` (`Zombie.lua`).
- *Holds on Roblox:* yes (pains 45, 18 and 20). It is the kind's own pain: hundreds of things that live for seconds, each with sounds, effects, timers and handlers.
- *Anvil:* `until` a zombie's `Lifetime` ends its handlers, timers and threads with it, and a stop in one handler ends that handler alone. The port shows whether one lifetime per zombie reads as well as the two Maids, on the bomber.

**A player's life and the screens that follow it.**

- *Hard:* the death screen sometimes didn't show ([6f1c1f8](https://github.com/Kampfkarren/zombie-strike/commit/6f1c1f8), 2019-11-28), the health vignette didn't come back after a respawn because it heard only the first character ([239a2ed](https://github.com/Kampfkarren/zombie-strike/commit/239a2ed), 2019-11-17), and respawning restarted the mission's countdown ([fac2548](https://github.com/Kampfkarren/zombie-strike/commit/fac2548), 2019-09-24). The code hears `CharacterAdded` 25 times and `Died` 23 (research/lives.md).
- *Holds on Roblox:* yes (pain 45).
- *Anvil:* `Players.entered`, `player struct` and lifetimes. The study for `@life` (research/lives.md) already counts these.

**Reading before it's there.**

- *Hard:* a settings race, fixed with a `spawn` and the comment `-- ?????????` ([042ee1a](https://github.com/Kampfkarren/zombie-strike/commit/042ee1a), 2019-11-27); a pet prompt read the inventory before it loaded (`#(state.inventory or {})`, [7bfaeac](https://github.com/Kampfkarren/zombie-strike/commit/7bfaeac), 2020-01-13); `shots[player]` was `nil` for a player who never shot ([6d3be65](https://github.com/Kampfkarren/zombie-strike/commit/6d3be65), 2020-01-27); a lobby's `Countdown` read after the lobby was destroyed ([32b0019](https://github.com/Kampfkarren/zombie-strike/commit/32b0019), 2019-11-30). The code calls `WaitForChild` 238 times and `FindFirstChild` 100.
- *Holds on Roblox:* yes (pains 1, 17, 19).
- *Anvil:* optional types, `await x as? T`, and a saved struct's `.mine` that is never `nil` on a client.

**The wrong players.**

- *Hard:* a lobby's teleport went to every player in the server, not the lobby's ([0db92ef](https://github.com/Kampfkarren/zombie-strike/commit/0db92ef), 2019-11-26).
- *Holds on Roblox:* yes, but it is a slip of logic, not of the language.
- *Anvil:* nothing in the language. A test of two lobbies catches it, and Anvil's tests can hold several players.

**Screens that redraw too much.**

- *Hard:* the inventory was slow, so `PureComponent` gave way to hand-written `shouldUpdate` ([55e3cd4](https://github.com/Kampfkarren/zombie-strike/commit/55e3cd4), "Eliminates performance issues with the inventory", 2019-10-07). The UI is Roact and Rodux, 232 `createElement` calls and about 18,000 lines.
- *Holds on Roblox:* yes (pain 40).
- *Anvil:* a screen sets again only what reads what changed, and a `for` keeps the rows whose item is the same. The inventory, the largest screen, is where that is measured.

**Humanoids by the dozen.**

- *Hard:* every zombie is a Humanoid model: ten states turned off one by one, shadows turned off part by part, network ownership taken from clients, a `Region3` from a part written with a comment on each line's cost (`Zombie.lua`). 330 lines name `Humanoid`.
- *Holds on Roblox:* yes (pain 50; limit 3).
- *Anvil:* the port keeps Humanoids, since the original plays with them, and measures a full room's server step. Entities without Humanoids are the strategy game's job.

**Strings everywhere.**

- *Hard:* 78 remotes, made in Studio and found by name (`ReplicatedStorage.Remotes.X`); 83 hand checks with the `t` library; 53 value objects (`IntValue`, `StringValue`) as shared state; DataStore2 keys by string.
- *Holds on Roblox:* yes (pains 11, 12, 26).
- *Anvil:* remotes, `synced var`, `player struct` and `saved struct`.

## Other Roblox games of the kind

**Zombie Uprising** ([its updates and roadmap](https://devforum.roblox.com/t/ussf-zombie-uprising-updates-and-roadmap/564488), read 15 December 2026):

- "Fixed zombies being stuck at barricades, caused after a Roblox update" (23 July 2025), and "I disabled the Roblox update that broke the game called the 'Avatar Joint Upgrade' system" (30 March 2026). *Holds:* yes, Roblox changes under a live game (pain 67). *Anvil:* `anvil test --roblox --next`, which the port's tests use.
- "Fixed a cause of bullets being ignored by the anticheat system" (14 July 2024, again 28 July 2025). *Holds:* yes, the server judges a client's shots by hand (pains 16, 46). *Anvil:* nothing yet; the tactical shooter's port (Traitor!) is where the server judging hits belongs.
- "Improved saving and loading when immediately changing servers" (3 October 2025). *Holds:* yes (pains 21, 51). *Anvil:* a saved struct's session lock waits for the other server to let go.
- "Major server-sided optimisations" and "Major optimisations for zombie animations" (3 October 2025). *Holds:* yes (limit 3). *Anvil:* measured on the port's full room.

**Many NPCs on one server**, from DevForum threads, which are anecdotes, not measurements:

- One poster ran about 1,500 NPCs "mostly without lag" by keeping 150 thinking at once ([thread 284180](https://devforum.roblox.com/t/any-optimalization-tips-managed-about-1500-npcs-mostly-without-lag/284180)); others drop Humanoids, drive every NPC from one script, and let clients draw the models ([thread 96250](https://devforum.roblox.com/t/most-efficient-way-to-have-semi-large-amount-of-npcs/96250), [thread 3272684](https://devforum.roblox.com/t/most-efficient-way-of-controlling-hundreds-of-npcs-through-one-script/3272684)). *Holds:* yes (pain 50). *Anvil:* entity structs on the server and drawing on clients; measured by our own benchmark, not these threads.

## Outside Roblox

**Left 4 Dead** (Michael Booth, "The AI Systems of Left 4 Dead", Valve, 2009, [slides](https://steamcdn-a.akamaihd.net/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf)):

- Hundreds of zombies come from a small set of reused ones: the director makes them in the areas around the survivors (the "Active Area Set") and removes them as the area leaves it, keeping each area's count as a number. *Holds:* yes, more so, since a Roblox model costs more than an engine's own entity. *Anvil:* an entity's slot reused as one goes and another comes (`bench/mote-step`), and lifetimes for what goes with it. Zombie Strike spawns each room's zombies as players reach the room, a smaller form of the same.
- Pacing is a loop of build up, peak, peak fade and relax, read from each survivor's "intensity", which rises when they are hurt and near a kill. *Holds:* yes. *Anvil:* a state machine (`->` cases) checks the moves; nothing more.
- Players beat the finales by backing into a corner, so the sequel's finales were made again ([Doug Lombardi, Prima Games](https://primagames.com/?p=532)). *Holds:* design, not engine. *Anvil:* nothing.

**Helldivers 2** (Arrowhead, February 2024): the backend capped players at 450,000 while it fixed "mission payouts and dropped connections", then raised the cap to 700,000; its CEO said it was "a matter of labor. We need to optimize the backend code" ([PC Gamer](https://www.pcgamer.com/helldivers-2-studio-continues-to-wrangle-its-servers-like-a-bucking-bronco-capping-player-count-at-450k-to-avoid-instability), [GameSpot](https://gamespot.com/articles/helldivers-2-increases-server-cap-to-700000-players-but-it-might-not-be-enough/1100-6521321/)). *Holds:* on Roblox the backend is data stores with budgets, so the same failure is a mission's rewards lost when saves are refused. *Anvil:* saved structs queue and retry within the budget; the port's end of mission, which gives every player loot at once, is where that is tried.

**Deep Rock Galactic** (Ghost Ship Games): its makers chose Unreal "since they had a networked FPS game at the core" ([PCGamesN](https://www.pcgamesn.com/deep-rock-galactic/deep-rock-galactic-unreal-engine-4)), and it launched peer-to-peer, so the host does more than the clients ([GamingBolt](https://gamingbolt.com/deep-rock-galactic-interview-heigh-ho-off-to-plunder-we-go)). No source of theirs on swarms was found. *Holds:* on Roblox the server is always Roblox's, so the host's load is the server's step (limit 3).

## What joins the lists

No difficulty here is a new pain: each is one of 1, 11 to 13, 16 to 21, 26, 40, 45, 46, 50, 51, 65 and 67. Two things are filed:

- **For the compiler,** if the port measures it: calls of one remote in one frame sent together, as Zombie Strike's damage numbers had to be by hand.
- **For the platform watch:** nothing new; Roblox updates that break live games are already its job.

## The port's feature list

The port is the original, whole: what it does is what the original does. By place:

- **Mission:** rooms built from the campaign's pieces, with gates that open when a room is cleared; 21 kinds of zombie (common, fast, strong, bomber, shielder, splitter, sniper, taser, lasso, gravity, flamecaster, blizzard, meteor and more), each with its own attack; six campaigns (The Retro City, The Factory, The Firelands, The Frostlands, The Wild Wild West, The Magic Tower) of five difficulties, each with its boss, and three bosses of their own mode (Samurai, Radioactive, Egg), with sequences and attacks drawn on clients; the modes Standard, Arena, Boss and Wave Defense; Ruddev's guns (pistol, rifle, SMG, shotgun, sniper, crystal) with spread, crits and damage numbers, attachments (magazine, laser, silencer), and the grenade and health pack; perks on weapons; armor and helmets; lives, death, spectating and respawns; loot at the mission's end, with its screen; treasure chests bought with Robux; XP and levels; pets that fight; sprays.
- **Hub:** making, joining and starting lobbies, private ones too, and teleporting a lobby to its mission; the inventory, equipment and upgrades; selling; the shopkeeper, the gold shop and the store of cosmetics, with Robux purchases and game passes; trading; the battle pass (Zombie Pass), quests and dailies; vouchers and codes; the collection log; settings; friends and following; news; feedback; soft shutdown.
- **Both:** saved data for each player (DataStore2 in the original), with migrations; admin commands (Cmdr); nametags, outfits, analytics.

The original's place isn't open: its maps, zombie and gun models, animations and the frames its scripts find by name were built in Studio and aren't in the repository. The port builds a stand-in for each from what the code reads of it, and the original Luau and the Anvil port run on the same stand-in, so "plays as the original" compares like with like.
