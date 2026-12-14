# Cleanup and waits: every library in the collection that answers pains 17, 18 and 19

Read on 2026-12-14 for game 4, the lobby, and widened the same day to every project the census ([census.md](census.md)) puts under these pains, with speed and reliability. Pain 17: "Any call may wait without saying so"; pain 18: "Connections, threads and parts leak unless you clean them up by hand"; pain 19: "`WaitForChild` can wait forever, and `FindFirstChild` chains need a `nil` check at every step". Every library is here at the commit or version the census read. Libraries that only wrap one of these (typed wrappers, re-exports, ports) are named with what they add. The choices it led to are in decisions.md, 2026-12-14, "`until owner`" and "`await`".

How speed was measured: each benchmark is one Luau file built by [bench/run.sh](bench/README.md) from the libraries' own code, run on real Roblox (a Luau execution task on the test place, through Open Cloud) and off Roblox with Luau 0.750, native and interpreted. Off Roblox, Roblox's API is a stand-in written for the benchmarks ([bench/stand-in.luau](bench/stand-in.luau)), so only the Roblox column says what a game pays; the other two show what the library's own code costs. Runs on Roblox differ by up to a tenth from one to the next, and by more from one afternoon to the next: the Roblox column is the run of 2026-12-14 after the bench stopped slowing every `type` and `typeof` call there ([bench/README.md](bench/README.md#type-and-typeof-on-roblox)), which came out 1.1 to 2 times slower in every row than the run before it. The roblox-ts packages run with roblox-ts's own RuntimeLib, as they do in a game.

## Pain 18: cleanup

Every library is a bag: things go in as they are made, and one call ends them all. They differ in what can go in, the order things end, whether an Instance can end the bag, and what happens if something is added while it ends.

| Library | Ends what | Order | Tied to an Instance | Added while ending | One end fails |
|---|---|---|---|---|---|
| Maid (Quenty, NevermoreEngine `3e65218`) | functions, Instances, threads, connections, tables with `Destroy` | connections first, then `next()` order | no | allowed; "this will loop indefinitely" if a task adds itself | the rest are not ended |
| `@rbxts/maid` (osyrisrblx `ddafb3d`) | the same: a port of Maid | the same | no | the same | the same |
| `@rbxts/better-maid` 1.1.0 | the same, plus Promises | by priority, then `next()` order | yes, `LinkToInstance` on `Destroying` | allowed | the rest are not ended |
| Janitor (howmanysmall `47acf39`) | anything with a method named at `Add`, functions, threads, Promises | `next()` order | yes, `LinkToInstance` on `Destroying` | allowed | the rest are not ended |
| `@rbxts/janitor` (OverHash, Roblox-TS-Libraries) | "A port of howmanysmall's janitor module", "monkey patched by OverHash for roblox-ts support" | the same | the same | the same | the same |
| janitor-utilities (howmanysmall `5d2de84`) | helpers that add to a Janitor | — | — | — | — |
| `@rbxts/better-janitor` 0.4.0 | functions, connections, Instances, Promises, threads, each wrapped in a function | last added, first ended | no | — | the rest are not ended |
| Trove (Sleitnick, RbxUtil `5437776`) | functions, threads, connections, Instances, tables with a method | "_not_ guaranteed" | yes, `AttachToInstance` on `Destroying` | an error | the rest are not ended |
| `@rbxts/trove` (Sleitnick `rbxts-trove`), `@rbxts/sleitnick-trove` 1.0.0 | Trove for roblox-ts | the same | the same | the same | the same |
| `@rbxts/trash` 1.0.10, `@rbxts/destroyable` 1.0.11 | functions, connections, Instances, threads, Promises, tables with `destroy`/`Destroy`; destroyable is a class with a trash inside | `next()` order over a set | yes, `linkToInstance` on `Destroying` | allowed | the rest are not ended |
| `@rbxts/dumpster` 1.0.8 | functions, Instances, connections, tables with `destroy`/`Destroy`/`Disconnect` (all it has are called) | `next()` order, one at a time until empty | no | allowed, and ended in the same call | the rest are not ended |
| `@rbxts/cleanser` (robloxiandemo 0.1.8) | functions, threads, connections, anything with `Destroy` | first added, first ended; connections again on the next frame | no | — | the rest are not ended |
| `@rbxts/bin` (osyrisrblx `rbxts-bin`) | functions, connections, threads, tables with `destroy`/`Destroy`/`disconnect`/`Disconnect` | first added, first ended, a linked list | no | ended in the same call | the rest are not ended |
| Bin (berry-blossom `0dc39ba`) | functions, Instances, connections, threads, Promises, tables with `Destroy`/`Disconnect` | `next()` order; keyed slots end when overwritten | no | allowed | each end is in `pcall`: the error is lost, the rest end |
| Bin (red-blox Util `1722554`) | Instances, connections, functions (run in a new thread) | first added, first ended | no | — | functions run in their own thread, so they cannot stop it |
| Fusion's scopes (dphfox `2790f7b`) | Instances, connections, functions, tables with `destroy`/`Destroy`, nested arrays | last added, first ended | no | a scope inside a scope ends with it | the rest are not ended |
| `@rbxts/libopen-docleanup` 1.0.1, `libopen-finally` 1.0.0, `libopen-finallytask` 1.0.0 | Fusion's `doCleanup`, copied; `finally` and `finallyTask` run it when a function or task ends | last added, first ended | no | — | the same as Fusion |
| Vide (centau `62d6750`) | `cleanup(x)` adds to the scope that is running | first added, first ended | no | the scope is found at run time | all run, the first error is raised after |
| Charm (littensy `af4eb52`) | an effect's cleanup functions | first added, first ended | no | — | all run, errors gathered |
| Scythe (synttx/oss `b4fa4e3`) | functions, threads, connections, Instances, tables with `Destroy`/`destroy`/`Disconnect`; the kind is read once, at `add`, into one byte | last added, first ended | no | — | the rest are not ended (`PROTECTED_DISPOSAL = false`) |
| ItemGroup (athar-adv `2aae10f`) | one kind per group, ended by the group's one handler | child groups first, then items in order | no | — | the rest are not ended |
| create-scope (sap0bombado create-utils `b64657a`) | the same kinds as Trove; the bag is a function: `scope(x)` adds, `scope()` ends | last added, first ended | no | — | the rest are not ended |
| scoped-collection (MarioChao `2a0afc1`) | a tagged Instance's load and unload, by its ancestors | — | yes: the ancestors decide | — | — |
| `@rbxts/stagemanager` 0.1.1 | "isolated stages with lifecycle management": a stage is a spot in the world (`allocateStage`) holding the Instances placed on it, in a list, ended with it | first added, first ended | no | — | — |
| `@rbxts/rbx-gc-tracker` 1.0.0 | Arseny Kapoulkine's `GCTracker` (BSD-0): calls a function once a tracked value is collected, when the game calls `update` | when `update` finds it dead | no | — | each in `pcall` |
| `@rbxts/debris` (robloxiandemo) | a timed `Destroy`, Roblox's `Debris` again | by time | no | — | — |
| Wrapper (Moonlets `modules/Wrapper`) | a value made for each Instance with a tag, destroyed when the tag goes | — | yes, by tag | — | — |
| rbxsafeconn (luauberries) | `tag_added`, `player_added`: connect and run for those already there, return a function that disconnects | — | no | — | — |
| RbxObservers (Sleitnick `observeTag`, `observePlayer`, `observeCharacter`, …) | the function a callback returns, run when its tag, player, character or attribute goes | — | yes, by tag, player or character | — | — |
| rbxts-redblox-ts (AcurrzDev) | red-blox's Bin and the rest, typed for roblox-ts | the same | the same | the same | the same |

What each says, at its source:

- Maid ends connections before anything else, "as we know this is safe", then the rest in `next()` order ([Maid.lua#L251](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/maid/src/Shared/Maid.lua#L251)). A key replaces and ends what it held: `maid.x = conn` ([Maid.lua#L124](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/maid/src/Shared/Maid.lua#L124)). A thread that is running is cancelled with `task.defer`, since `task.cancel` cannot cancel it. The rbxts port does the same ([Maid.lua#L111](https://github.com/osyrisrblx/rbxts-maid/blob/ddafb3dec38f5a8198ff55d313db556b2cf2333b/Maid.lua#L111)).
- Janitor stores `self[object] = methodName` and ends in `next()` order ([init.luau#L262](https://github.com/howmanysmall/Janitor/blob/47acf39d7b265fad409e438e976affa9468ff0a2/src/init.luau#L262), [#L824](https://github.com/howmanysmall/Janitor/blob/47acf39d7b265fad409e438e976affa9468ff0a2/src/init.luau#L824)). `LinkToInstance` ends the Janitor on the Instance's `Destroying` ([#L915](https://github.com/howmanysmall/Janitor/blob/47acf39d7b265fad409e438e976affa9468ff0a2/src/init.luau#L915)). better-maid adds priorities, sorted before the rest are ended (`PullOutPriorities`, out/maid/init.luau line 822 of the 1.1.0 tarball). better-janitor is "a stack-based order" (src/Janitor.lua line 369 of 0.4.0).
- Trove: "The ordering of the objects removed is _not_ guaranteed" ([init.luau#L652](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L652)). Adding while cleaning is an error ([#L343](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L343)). A function is ended with `task.spawn`, a thread with `pcall(task.cancel, ...)` ([#L720](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L720)). `AttachToInstance` connects `Destroying`, and "inverses the ownership" ([#L760](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L760)).
- Fusion iterates backwards "since objects are added in order of construction", and a task ended twice is an error ([doCleanup.luau#L23](https://github.com/dphfox/Fusion/blob/2790f7b6272bdf7cd0bbfee259a2f9d79ea20810/src/Memory/doCleanup.luau#L23)). Every Fusion call takes the scope as its first value.
- Vide finds the scope at run time: `cleanup` outside one is an error, "cannot cleanup outside a stable or reactive scope" ([cleanup.luau#L19](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/cleanup.luau#L19)); each cleanup runs under `xpcall` and the first error is raised after all have run ([graph.luau#L119](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/graph.luau#L119)). Charm gathers every error into one ([init.luau#L179](https://github.com/littensy/charm/blob/af4eb5262d640cf89c56217ab7feb403e939cbd2/packages/charm/src/init.luau#L179)).
- Flamework's components keep an internal Maid; user maids were removed in 1.0 (research/flamework.md, pain 18). Alloy has `using`, `defer` and `Scope`, scoped to the function, and "Nothing ties cleanup to a player or an Instance by itself" (research/alloy.md, pain 18).

What Roblox gives already, from the Creator Docs at `f1ece7c` (2026-12-14): `Destroy` "disconnects all connections, and calls `Destroy()` on all children" ([Instance.yaml](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/classes/Instance.yaml)); `Destroying` fires before "the `Instance` or one of its ancestors is destroyed", or at the next resumption point under deferred signals (same file). `task.cancel` cannot cancel "the currently executing thread" ([task.yaml](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/libraries/task.yaml)). Since 2026-11-11 the server destroys a Player 5 seconds after `PlayerRemoving`, and a character after `CharacterRemoving` (platform/log.md).

- Scythe keeps every bag in module-level arrays and reads each item's kind once, at `add`, into a byte (`buffer.readu8(tags, len - 1)`), then ends from the last ([scythe.luau#L303](https://github.com/synttx/oss/blob/b4fa4e3a46ff69eb1c6899b24b5f6dfc8b4c414a/packages/scythe/src/scythe.luau#L303)). `PROTECTED_DISPOSAL` is `false` ([#L74](https://github.com/synttx/oss/blob/b4fa4e3a46ff69eb1c6899b24b5f6dfc8b4c414a/packages/scythe/src/scythe.luau#L74)): one error stops the rest. It is MPL-2.0, which lets us read and copy it with its notice.
- ItemGroup asks for the handler when the group is made, so a group holds one kind: `create(cleanup.disconnect)`. Freeing ends child groups first, then items in order ([init.luau#L45](https://github.com/athar-adv/ItemGroup/blob/2aae10f22cf979cdca9f53566157e24c2a2365cf/src/init.luau#L45)).
- berry-blossom's Bin ends every kind under `pcall`, so an error in one end is swallowed and the rest still end ([init.lua#L62](https://github.com/berry-blossom/bin/blob/0dc39ba2c87a2021b7d92d149b8ed0c1e1e1b41a/src/init.lua#L62)).
- red-blox's Bin is 20 lines: `Bin()` returns an add and a clean function, and functions run through `Spawn` in a fresh thread ([Bin.luau](https://github.com/red-blox/Util/blob/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Bin/Bin.luau)). It takes no threads.
- create-scope's bag is the function itself, and an unknown kind is an error at the end, not at the add ([init.luau#L58](https://github.com/sap0bombado/create-utils/blob/b64657a7a77d862ab617c75dd1329abb45aa9bb5/lib/create-scope/src/init.luau#L58)).
- Dumpster stores `self[item] = finalizer` and ends with `next(self)` until the bag is empty, so what an end adds is ended in the same call (Dumpster.lua, lines 29 to 40 of 1.0.8). A table with both `Destroy` and `Disconnect` has both called.
- trash, compiled by roblox-ts, keeps items as keys of a set and checks each one's shape with `t` (`t.interface({ Disconnect = t.callback })`) when it ends it (out/init.luau and out/utility.luau of 1.0.10).
- Cleanser disconnects connections twice: once now, and again in a `task.defer` (init.lua, line 141 of 0.1.8).

So the Instance tree already ends a game's parts and the handlers on their own events. What leaks is what outlives them: handlers on services (`RunService.Heartbeat`, `Players.PlayerRemoving`), timers and threads. Three of the libraries tie a bag to an Instance's `Destroying`, the case game code wants most: a match's arena, a player, a character.

### Speed

Two jobs, the same for every bag: a character's bag (5 connections, 3 parts, a function and a thread go in, then all end), and a bag of 1,000 connections. "by hand" keeps the same things in a list and ends each by its kind: the bar. Built from [bench/cleanup.luau](bench/cleanup.luau); the full output is [bench/cleanup.out](bench/cleanup.out).

**cleanup, a character's bag of 10**, µs each

| | on Roblox | native | interpreted |
|---|---|---|---|
| by hand | 22.84 | 10.40 | 14.51 |
| Maid (Nevermore) | 25.49 | 15.86 | 18.55 |
| Janitor | 27.70 | 18.47 | 18.04 |
| Trove | 31.31 | 22.60 | 16.12 |
| Fusion scope | 23.68 | 13.51 | 20.82 |
| Scythe | 24.90 | 14.44 | 16.77 |
| ItemGroup | 28.02 | 14.91 | 20.34 |
| Bin (berry-blossom) | 39.14 | 22.10 | 22.54 |
| Bin (red-blox) | 22.27 | 15.84 | 16.57 |
| create-scope | 22.21 | 13.15 | 17.96 |
| Dumpster (@rbxts) | 24.02 | 17.41 | 17.13 |
| better-janitor (@rbxts) | 25.56 | 14.64 | 20.20 |
| better-maid (@rbxts) | 27.52 | 16.83 | 19.86 |
| trash (@rbxts) | 28.61 | 20.86 | 21.94 |
| Cleanser (@rbxts) | 27.08 | 22.49 | 22.12 |
| Vide root | 28.51 | 21.48 | 24.53 |

**cleanup, a bag of 1,000 connections**, µs each

| | on Roblox | native | interpreted |
|---|---|---|---|
| by hand | 947.55 | 765.88 | 713.22 |
| Maid (Nevermore) | 1,226.23 | 1,114.41 | 980.99 |
| Janitor | 1,353.47 | 1,183.23 | 1,080.71 |
| Trove | 1,292.95 | 983.62 | 918.00 |
| Fusion scope | 1,203.97 | 990.94 | 845.17 |
| Scythe | 1,372.79 | 860.88 | 926.38 |
| ItemGroup | 1,284.07 | 783.69 | 725.73 |
| Bin (berry-blossom) | 2,161.95 | 1,282.57 | 1,394.33 |
| Bin (red-blox) | 1,159.65 | 1,109.22 | 958.45 |
| create-scope | 1,105.40 | 876.58 | 890.76 |
| Dumpster (@rbxts) | 1,702.15 | 1,362.01 | 1,190.64 |
| better-janitor (@rbxts) | 1,336.91 | 974.31 | 875.32 |
| better-maid (@rbxts) | 1,764.81 | 1,160.42 | 1,014.46 |
| trash (@rbxts) | 1,277.11 | 1,281.87 | 1,200.47 |
| Cleanser (@rbxts) | 1,075.24 | 1,101.06 | 1,058.72 |
| Vide root | 1,276.99 | 1,050.10 | 1,053.88 |


On Roblox a character's bag costs 23 µs by hand and 22 to 39 µs in a bag. create-scope and red-blox's Bin cost what the bar does, and Fusion's scope, Dumpster and Scythe are within a tenth of it; berry-blossom's Bin costs most, 39 µs, for a `pcall` around each end. For 1,000 connections the bar is 948 µs, most of it Roblox's own connect and disconnect. Most bags add an eighth to a half (1,075 to 1,373 µs); three add more: Dumpster (1,702 µs) and better-maid (1,765 µs), which find each item by `next()` over a hash, and berry-blossom's Bin (2,162 µs). So a bag costs little next to what Roblox charges for the connections themselves; what it ends, in what order and what happens on an error, matters more than its speed. Off Roblox the order is much the same, with the stand-in's connections cheaper than Roblox's.

### Reliability

The numbers are the census's (research/pains, "How each number is made"); a library inside a larger repository is counted on its own folder.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Maid](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/maid) (`src/maid`) | 325 | 43 | MIT | 2026-12-08 | 43 | 4 | 20 of 113 | yes |  |  |
| [Janitor](https://github.com/howmanysmall/Janitor) | 1,267 | 2,967 | MIT | 2025-10-18 | 0 | 10 | 15 of 166 | none |  |  |
| [Trove](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/trove) (`modules/trove`) | 627 | 177 | MIT | 2025-11-06 | 0 | 8 | 5 of 44 | yes |  |  |
| [Fusion](https://github.com/dphfox/Fusion) | 3,759 | 4,469 | MIT | 2026-02-01 | 3 | 54 | 40 of 825 | yes |  |  |
| [Scythe](https://github.com/synttx/oss/tree/b4fa4e3a46/packages/scythe) (`packages/scythe`) | 568 | 743 | MPL-2.0 (the folder's own) | 2026-08-26 | 6 | 1 | 2 of 6 | none |  |  |
| [ItemGroup](https://github.com/athar-adv/ItemGroup) | 76 | 0 | MIT | 2025-12-15 | 3 | 1 | 0 of 8 | none |  |  |
| [Bin (berry-blossom)](https://github.com/berry-blossom/bin) | 178 | 0 | MIT | 2025-03-02 | 0 | 1 | 1 of 7 | none |  | 49 |
| [Bin (red-blox)](https://github.com/red-blox/Util/tree/1722554b81/libs/Bin) (`libs/Bin`) | 20 | 0 | MIT (the folder's own) | 2023-06-06 | 0 | 1 | 1 of 4 | no |  |  |
| [create-scope](https://github.com/sap0bombado/create-utils/tree/b64657a7a7/lib/create-scope) (`lib/create-scope`) | 89 | 0 | MIT (the folder's own) | 2026-08-10 | 9 | 1 | 4 of 9 | no |  |  |
| [Vide](https://github.com/centau/vide) | 1,706 | 3,629 | MIT | 2026-10-26 | 26 | 20 | 41 of 212 | yes |  |  |
| [@rbxts/dumpster](https://www.npmjs.com/package/@rbxts/dumpster) | npm only | | | 2022-04-06 (1.0.8) | | | | |  | 1,760 |
| [@rbxts/better-janitor](https://www.npmjs.com/package/@rbxts/better-janitor) | npm only | | | 2024-09-14 (0.4.0) | | | | |  | 218 |
| [@rbxts/better-maid](https://www.npmjs.com/package/@rbxts/better-maid) | npm only | | | 2025-07-05 (1.1.0) | | | | |  | 46 |
| [@rbxts/trash](https://www.npmjs.com/package/@rbxts/trash) | npm only | | | 2026-05-25 (1.0.10) | | | | |  | 671 |
| [@rbxts/destroyable](https://www.npmjs.com/package/@rbxts/destroyable) | npm only | | | 2026-05-25 (1.0.11) | | | | |  | 675 |
| [osyrisrblx/rbxts-maid](https://github.com/osyrisrblx/rbxts-maid) | 102 | 0 | MIT | 2023-05-09 | 0 | 4 | 1 of 12 | none |  | 11,718 |
| [Sleitnick/rbxts-trove](https://github.com/Sleitnick/rbxts-trove) | 153 | 0 | MIT | 2022-07-24 | 0 | 1 | 0 of 8 | none |  | 1,348 |
| [@rbxts/sleitnick-trove](https://www.npmjs.com/package/@rbxts/sleitnick-trove) | npm only | | | 2026-02-03 (1.0.0) | | | | |  | 25 |
| [osyrisrblx/rbxts-bin](https://github.com/osyrisrblx/rbxts-bin) | 47 | 0 | MIT | 2024-11-08 | 0 | 4 | 1 of 34 | none |  | 194 |
| [howmanysmall/janitor-utilities](https://github.com/howmanysmall/janitor-utilities) | 1,475 | 0 | MIT | 2024-09-21 | 0 | 2 | 4 of 7 | no |  | 31 |
| [MarioChao/scoped-collection](https://github.com/MarioChao/scoped-collection) | 145 | 60 | MIT | 2026-11-17 | 3 | 1 | 0 of 3 | none |  |  |
| [@rbxts/libopen-docleanup](https://www.npmjs.com/package/@rbxts/libopen-docleanup) | npm only | | | 2025-04-03 (1.0.1) | | | | |  | 37 |
| [@rbxts/libopen-finally](https://www.npmjs.com/package/@rbxts/libopen-finally) | npm only | | | 2025-03-03 (1.0.0) | | | | |  | 22 |
| [@rbxts/libopen-finallytask](https://www.npmjs.com/package/@rbxts/libopen-finallytask) | npm only | | | 2025-03-03 (1.0.0) | | | | |  | 22 |
| [@rbxts/stagemanager](https://www.npmjs.com/package/@rbxts/stagemanager) | npm only | | | 2026-01-13 (0.1.1) | | | | |  | 31 |
| [@rbxts/rbx-gc-tracker](https://www.npmjs.com/package/@rbxts/rbx-gc-tracker) | npm only | | | 2023-07-25 (1.0.0) | | | | |  | 35 |
| [rbxts-libraries/rbxts-cleanser](https://github.com/rbxts-libraries/rbxts-cleanser) | 1 | 0 | MIT | 2023-07-13 | 0 | 1 | 5 of 28 | none |  | 41 |
| [rbxts-libraries/rbxts-debris](https://github.com/rbxts-libraries/rbxts-debris) | 0 | 0 | MIT | 2023-07-13 | 0 | 1 | 2 of 11 | none |  | 44 |
| [Wrapper (Moonlets)](https://github.com/ImAvafe/Moonlets) | 1,601 | 137 | MIT | 2026-01-26 | 1 | 3 | 14 of 71 | no |  |  |
| [luauberries (rbxsafeconn)](https://github.com/gaymeowing/luauberries/tree/056d795d7c/libs/rbxsafeconn) (`libs/rbxsafeconn`) | 29 | 0 | MIT | 2025-09-08 | 0 | 2 | 3 of 5 | yes |  |  |
| [OverHash/Roblox-TS-Libraries](https://github.com/OverHash/Roblox-TS-Libraries) | 12,947 | 294 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2026-01-04 | 10 | 13 | 10 of 150 | none | archived | 10,753 |
| [AcurrzDev/rbxts-redblox-ts](https://github.com/AcurrzDev/rbxts-redblox-ts) | 105 | 0 | None; package.json says ISC | 2025-02-17 | 0 | 1 | 2 of 9 | none |  | 23 |

Maid, Fusion and Vide have tests, CI that runs them, and fixes in the last year. Janitor has the most tests and no commit since 2025-10-18. Trove has tests and CI and almost no commits in the last year. Scythe has a test suite from one author. Every other bag, and every roblox-ts package, has no tests. The most used by downloads is `@rbxts/maid` (11,718 a month), a 102-line port with none.

## Pain 17: waits

| Library | What it is | A step runs | An error in a step |
|---|---|---|---|
| Promise (evaera `031d429`) | A+ promises: `andThen`, `catch`, `finally`, `timeout`, `retry`, `fromEvent`, `delay`; `cancel` closes the thread and cancels consumers; `await`/`expect` yield for the value | under `xpcall` when the value comes; each Promise's body starts a thread | caught; warned about on the next frame if no one handles it |
| Promise (Nevermore `src/promise`) | "Promises, but without error handling as this screws with stack traces": `Then`, `Catch`, `Finally`, `Wait`, `Yield` | at once, on the thread that resolves | not caught: it stops the thread that resolved |
| LeanPromise (Distracted-Games `36b53a4`) | a strict-typed rewrite of evaera's, same model | in a new thread (`task.spawn`) | caught |
| typed-promise (lukadev-0 `e56cb0b`) | types over evaera's; the chain loses them: "will return the `Promise` type because of Luau limitations" | evaera's | evaera's |
| `@rbxts/light-promise` 0.3.1 | evaera's model, with an `Error` type and cancellation hooks | evaera's: each body starts a thread | caught |
| Promise (red-blox Util) | `Then`, `Catch`, `Finally`, `Await`; the body runs in `xpcall` in its own thread | when the value comes, under `pcall` | caught |
| Future (red-blox Util) | a value that comes later: `Future(f)` runs `f` in a thread; `After`, `Await` | in a new thread, when `f` returns | not caught, unless made with `Future.Try`, which wraps `f` in `pcall` |
| future (lukadev-0 util.luau) | `Future.new`, `pending`, `spawn`, `all`, `race`; `after`, `await` | on a pooled thread | not caught |
| Vow (synttx/oss `b4fa4e3`) | "a generation-tagged integer handle" into module-level arrays: no tables or closures per promise; `andThen`, `catch`, `await`, `cancel`, `all`, `race`; a Vow lives until `Vow.destroy` | under `pcall`, when the value comes | caught; unhandled ones raised on the next resumption |
| rbxts-rx (lisachandra) | RxJS for roblox-ts: Observables, operators, Subjects | when the source emits | sent down as an error |
| thread-utilities (howmanysmall) | `NoYield` (call a function and error if it yields), a thread pool, `FastSpawn`, `FastDefer` | — | — |
| `@rbxts/libopen-dontyield` 1.0.1 | Fusion's "this must not yield" check, copied | — | — |
| `@rbxts/try` 0.0.1 | "No yield and no error callback wrapper" | — | — |
| race (luauberries) | runs functions side by side and takes the first answer, closing the rest | — | warned |
| `@rbxts/task-queue` 1.0.0 | a queue of cancellable tasks, each started when the last ends | — | — |
| `@rbxts/promisify` 0.2.2 | Roblox's yielding methods as Promise methods; deprecated on npm | evaera's | evaera's |
| `@rbxts/datastore-promises` 0.1.4 | DataStore calls as Promises | evaera's | evaera's |
| `@rbxts/character-promise` 1.0.2, promise-character (Validark) | waits for a character's parts as a Promise, warning after a time | evaera's | evaera's |
| `@rbxts/promise-forward` 1.0.5 | re-exports roblox-ts's Promise | — | — |

- A Promise makes a wait visible as a value, and cancellation runs down the chain: `cancel` calls the hook, `coroutine.close`s the thread and cancels every consumer ([init.lua#L1324](https://github.com/evaera/roblox-lua-promise/blob/031d429c82ee458a849e79fa523523bd349d7695/lib/init.lua#L1324)). An unhandled rejection is warned about on the next frame ([#L427](https://github.com/evaera/roblox-lua-promise/blob/031d429c82ee458a849e79fa523523bd349d7695/lib/init.lua#L427)).
- The cost is the shape of the code: straight lines become a chain of functions, and a plain yielding call inside an `andThen` still waits unmarked. LeanPromise's own example of pain 17, waiting for a character "with cancellation support if the player leaves mid-load", is 50 lines of connections, a cleanup function and `onCancel(cleanup)` ([README](https://github.com/Distracted-Games/LeanPromise/blob/36b53a41baa6ec758ffa53f7f2a7eea91da8edd6/README.md)).
- Flamework's remote functions return Promises with timeouts and are cancelled when the player leaves; other yields are unmarked (research/flamework.md, pain 17). Alloy has `async`/`await`, but "a plain function yields into whatever called it" (research/alloy.md, pain 17).

- Nevermore's Promise runs each step at once, on the thread that called `Resolve` (`_fulfill` calls `_executeThen` for each waiting step: [Promise.lua#L331](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/promise/src/Shared/Promise.lua#L331)), and no step is in `pcall`, so an error keeps its stack ([#L573](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/promise/src/Shared/Promise.lua#L573)). That is why it is the fastest Promise below.
- Vow keeps no table per promise: a handle is a number whose high part is a generation, so a stale handle is caught ([vow.luau#L347](https://github.com/synttx/oss/blob/b4fa4e3a46ff69eb1c6899b24b5f6dfc8b4c414a/packages/vow/src/vow.luau#L347)). The price is by hand: "Settled Vows remain alive until Vow.destroy is called" ([#L15](https://github.com/synttx/oss/blob/b4fa4e3a46ff69eb1c6899b24b5f6dfc8b4c414a/packages/vow/src/vow.luau#L15)). Pain 18 again, inside the wait library.
- red-blox's Future and util.luau's future have no error path of their own: a value comes, or never does. util.luau resumes the waiting threads with `task.spawn` and runs `after` callbacks on a pooled thread ([lib.luau#L62](https://github.com/lukadev-0/util.luau/blob/534e2fc7add2e7d7f7663857ff5ce4989bf47591/packages/future/lib.luau#L62)).
- thread-utilities, libopen-dontyield and try are the other half of pain 17: they do not make a wait visible, they make a call that should not wait fail if it does.

So no library in the collection marks a plain yielding call. A Promise marks a wait by changing every caller into a chain, and makes tables and closures for each step. Two of them, Nevermore's and Vow, show the steps can be cheap; neither makes the wait show at the call.

### Speed

Two jobs: a pending value with one step hung on it, later resolved by hand (the way a remote reply or a data store answer comes), 2,000 at a time; and three steps on a value already there. "callback" (a function called back) and "thread" (a thread that yields until resumed with the value) are the bars, written by hand. Built from [bench/promises.luau](bench/promises.luau); the full output is [bench/promises.out](bench/promises.out). Only the libraries that make a pending value are here; the rest of the table above make none.

**promises, a wait and one step**, µs each

| | on Roblox | native | interpreted |
|---|---|---|---|
| callback | 0.07 | 0.03 | 0.04 |
| thread | 2.67 | 0.82 | 0.99 |
| Promise (evaera) | 20.45 | 12.92 | 12.70 |
| LeanPromise | 16.80 | 9.51 | 11.32 |
| light-promise | 26.00 | 12.56 | 11.82 |
| Promise (red-blox) | 15.62 | 6.88 | 8.04 |
| Promise (Nevermore) | 1.80 | 1.53 | 1.48 |
| Vow | 3.94 | 2.95 | 3.38 |
| Future (red-blox) | 4.15 | 2.69 | 2.38 |
| Future (util.luau) | 1.32 | 0.65 | 0.65 |

**promises, three steps on a resolved value**, µs each

| | on Roblox | native | interpreted |
|---|---|---|---|
| by hand | 0.06 | 0.04 | 0.04 |
| Promise (evaera) | 43.88 | 26.95 | 24.35 |
| LeanPromise | 25.96 | 16.77 | 16.26 |
| light-promise | 38.13 | 24.20 | 20.67 |
| Promise (red-blox) | 19.03 | 13.73 | 12.52 |
| Promise (Nevermore) | 4.69 | 2.96 | 3.04 |
| Vow | 5.15 | 5.22 | 4.92 |


A thread is the bar for a wait: 2.7 µs on Roblox. Nevermore's Promise (1.8 µs) and util.luau's future (1.3 µs) cost less than a thread, since they run the step on the thread that resolves; Vow (3.9 µs) and red-blox's Future (4.2 µs) cost a little more. The A+ Promises, evaera's, LeanPromise, light-promise and red-blox's, cost 16 to 26 µs a wait and 19 to 44 µs for three steps, six to ten times a thread, for a new thread and a closure per step. The steps on a value already there cost nothing by hand (0.06 µs).

### Reliability

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Promise (evaera)](https://github.com/evaera/roblox-lua-promise) | 867 | 1,429 | MIT | 2023-10-15 | 0 | 13 | 22 of 188 | none |  |  |
| [Promise (Nevermore)](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/promise) (`src/promise`) | 938 | 1,192 | MIT | 2026-12-08 | 64 | 5 | 27 of 192 | yes |  |  |
| [LeanPromise](https://github.com/Distracted-Games/LeanPromise) | 93 | 501 | MIT | 2026-10-31 | 15 | 2 | 5 of 15 | none |  |  |
| [@rbxts/light-promise](https://www.npmjs.com/package/@rbxts/light-promise) | npm only | | | 2024-08-08 (0.3.1) | | | | |  | 77 |
| [Vow](https://github.com/synttx/oss/tree/b4fa4e3a46/packages/vow) (`packages/vow`) | 980 | 328 | MPL-2.0 (the folder's own) | 2026-08-26 | 8 | 1 | 2 of 8 | none |  |  |
| [Promise (red-blox)](https://github.com/red-blox/Util/tree/1722554b81/libs/Promise) (`libs/Promise`) | 353 | 0 | MIT (the folder's own) | 2023-07-19 | 0 | 1 | 3 of 6 | no |  |  |
| [Future (red-blox)](https://github.com/red-blox/Util/tree/1722554b81/libs/Future) (`libs/Future`) | 89 | 0 | MIT (the folder's own) | 2023-10-03 | 0 | 2 | 3 of 4 | no |  |  |
| [future (util.luau)](https://github.com/lukadev-0/util.luau/tree/534e2fc7ad/packages/future) (`packages/future`) | 162 | 177 | MIT | 2025-09-02 | 0 | 2 | 1 of 12 | yes |  |  |
| [typed-promise](https://github.com/lukadev-0/rbx-typed-promise) | 100 | 0 | MIT | 2023-06-18 | 0 | 1 | 2 of 7 | none |  |  |
| [rbxts-rx](https://github.com/lisachandra/rbxts-rx) | 7,987 | 55,306 | MIT | 2025-05-13 | 0 | 1 | 2 of 22 | no |  | 102 |
| [thread-utilities](https://github.com/HowManySmall/thread-utilities) | 234 | 0 | MIT | 2025-04-01 | 0 | 2 | 0 of 13 | none |  | 1,972 |
| [@rbxts/promise-forward](https://www.npmjs.com/package/@rbxts/promise-forward) | npm only | | | 2023-07-22 (1.0.5) | | | | |  | 2,229 |
| [@rbxts/promisify](https://www.npmjs.com/package/@rbxts/promisify) | npm only | | | 2022-04-06 (0.2.2) | | | | | deprecated on npm | 79 |
| [@rbxts/task-queue](https://www.npmjs.com/package/@rbxts/task-queue) | npm only | | | 2022-05-09 (1.0.0) | | | | |  | 26 |
| [@rbxts/try](https://www.npmjs.com/package/@rbxts/try) | npm only | | | 2024-09-10 (0.0.1) | | | | |  | 32 |
| [@rbxts/libopen-dontyield](https://www.npmjs.com/package/@rbxts/libopen-dontyield) | npm only | | | 2025-04-03 (1.0.1) | | | | |  | 35 |
| [@rbxts/datastore-promises](https://www.npmjs.com/package/@rbxts/datastore-promises) | npm only | | | 2023-10-01 (0.1.4) | | | | |  | 70 |
| [@rbxts/character-promise](https://www.npmjs.com/package/@rbxts/character-promise) | npm only | | | 2022-04-06 (1.0.2) | | | | |  | 101 |
| [luauberries (race)](https://github.com/gaymeowing/luauberries/tree/056d795d7c/libs/race) (`libs/race`) | 29 | 20 | MIT | 2026-02-02 | 1 | 3 | 8 of 36 | yes |  |  |

evaera's Promise is the most tested (1,429 lines) and has had no commit since 2023-10-15. Nevermore's Promise has tests, CI and 64 commits in the last year. LeanPromise has tests and recent commits. Vow has tests from one author. red-blox's Promise and Future have no tests and no commits since 2023.

## Pain 19: things that may not be there

| Library | Waits for | Gives up | What it returns |
|---|---|---|---|
| WaitFor (Sleitnick RbxUtil `modules/wait-for`) | a child, children, a descendant, descendants, a `PrimaryPart`, by name | after 60 s by default; or when an ancestor is unparented ("rejected if the parent (or any ancestor) is unparented") | an evaera Promise |
| `@rbxts/wait-for` (Sleitnick `rbxts-wait-for`) | the same, for roblox-ts | the same | the same |
| Streamable (Sleitnick RbxUtil `modules/streamable`) | a child or a `PrimaryPart` that streaming adds and removes | never: it calls back each time it comes, with a Trove ended when it goes | a Streamable with `Observe` |
| `@rbxts/streamable` (Sleitnick `rbxts-streamable`) | the same, for roblox-ts | the same | the same |
| Observers (Sleitnick RbxObservers), `@rbxts/roblox-observers` 1.0.13 | a tag, a player, a character, the local character, an attribute, a property, an Instance handle | never: the callback's returned function runs when the thing goes | a function that stops observing |
| Nevermore `instanceutils` (`RxInstanceUtils`) | a child, a property, an ancestor, as Observables of `Brio`s (a value with its own Maid, ended when it goes) | never | an Observable |
| Nevermore `promiseChild`, `promisePropertyValue` | a child by name, a property's value | a timeout, if given | a Nevermore Promise |
| find-up (csqrl `FindUp`, `WaitForSibling`) | an ancestor or a sibling, by name, class, `IsA` or a predicate | a timeout, if given | the Instance, or nil |
| validate-tree (Validark), `promise-child`, `promise-character` | a whole tree of names and classes, written as a Rojo-like table, with its type worked out from the table | promise-tree: when the tree is complete | a type guard, or a Promise of the typed tree |
| `@rbxts/character-promise` 1.0.2 | a character's parts, through validate-tree | warns after a time | an evaera Promise |
| flamework-instance-parser (Fireboltofdeath) | nothing: reads an Instance's attributes, properties and children into a typed struct at once | errors if a part is missing | the struct |
| player-tracker (Velover) | a player's character, humanoid and root part | — | a tracker with signals; `AwaitTracker` is async |
| `@rbxts/roblox-wait-for` 1.0.33 | a path of children | a timeout | a Promise |
| `@rbxts/path-parser` 1.0.2 | nothing: a string path, read to an Instance | — | the Instance |
| `@rbxts/atomic-binding` 0.8.1 | types for Roblox's `AtomicBinding`: a callback once a whole tree of named children exists, again when it changes | never | a binding |

- WaitFor's whole design is two guards that `WaitForChild` lacks: a timeout of 60 s by default, and an ancestor watch that rejects if the parent is unparented ([init.luau#L6](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/wait-for/init.luau#L9), [#L40](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/wait-for/init.luau#L40)).
- Streamable and the Observers drop waiting altogether: code runs each time the thing exists and is ended when it goes. `observeTag` "will fire for each instance that has the given tag", and the returned function runs when it "is either destroyed, loses the given tag, or … goes outside of the allowed ancestors" ([observeTag.luau#L12](https://github.com/Sleitnick/RbxObservers/blob/adabe4a68a69f01279b97833ef45254c602d56b0/lib/observeTag.luau#L12)). This is pain 18's answer and pain 19's at once.
- validate-tree writes the shape once, as a table, and gets both the check and the type from it: `validateTree(o, projectTree)` narrows `o` to the tree's type ([README](https://github.com/Validark/Roblox-TS-Libraries/blob/7dc35b738d80ef09b81770cec3d252dd5e3c1978/validate-tree/README.md)). flamework-instance-parser does the same from a TypeScript interface.

So the libraries split two ways: wait with a timeout and a parent watch (WaitFor, promise-child, find-up), or don't wait and run for as long as the thing exists (Observers, Streamable, Nevermore's Brios). The second needs a bag per thing, which is why both come from authors of cleanup bags. Only validate-tree and the instance parser check a whole shape at once and type it.

### Speed

Not measured: a wait's cost is the time until the thing appears, which the library does not change, and the call around it is one connection and one Promise (evaera's, above) or one callback. A path read at once is `FindFirstChild` per name in every library here.

### Reliability

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Observers](https://github.com/Sleitnick/RbxObservers) | 449 | 0 | MIT | 2026-08-11 | 11 | 4 | 5 of 55 | no |  | 724 |
| [@rbxts/roblox-observers](https://www.npmjs.com/package/@rbxts/roblox-observers) | npm only | | | 2026-02-09 (1.0.13) | | | | |  | 93 |
| [WaitFor](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/wait-for) (`modules/wait-for`) | 216 | 145 | MIT | 2024-12-10 | 0 | 2 | 0 of 7 | yes |  |  |
| [Streamable](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/streamable) (`modules/streamable`) | 214 | 0 | MIT | 2024-12-10 | 0 | 2 | 0 of 14 | yes |  |  |
| [rbxts-wait-for](https://github.com/Sleitnick/rbxts-wait-for) | 146 | 0 | MIT | 2022-06-20 | 0 | 1 | 3 of 12 | none |  | 509 |
| [rbxts-streamable](https://github.com/Sleitnick/rbxts-streamable) | 137 | 0 | MIT | 2022-06-27 | 0 | 1 | 1 of 10 | none |  | 31 |
| [Nevermore instanceutils](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/instanceutils) (`src/instanceutils`) | 401 | 226 | MIT | 2026-12-11 | 66 | 4 | 19 of 231 | yes |  |  |
| [Nevermore promiseChild](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/promise/src/Shared/Utility) (`src/promise/src/Shared/Utility`) | 147 | 185 | MIT | 2026-07-21 | 4 | 3 | 7 of 15 | yes |  |  |
| [find-up](https://github.com/csqrl/find-up) | 241 | 126 | MIT | 2022-10-03 | 0 | 1 | 1 of 22 | yes |  | 41 |
| [flamework-instance-parser](https://github.com/Fireboltofdeath/flamework-instance-parser) | 282 | 0 | None; package.json says ISC | 2025-04-22 | 0 | 1 | 0 of 3 | none |  | 35 |
| [player-tracker](https://github.com/Velover/player-tracker) | 227 | 0 | MIT | 2025-09-27 | 0 | 2 | 4 of 28 | none |  | 93 |
| [validate-tree](https://github.com/Validark/Roblox-TS-Libraries/tree/7dc35b738d/validate-tree) (`validate-tree`) | 222 | 0 | ISC | 2022-08-22 | 0 | 2 | 1 of 13 | none |  | 22,327 |
| [promise-child](https://github.com/Validark/Roblox-TS-Libraries/tree/7dc35b738d/promise-child) (`promise-child`) | 176 | 0 | ISC | 2022-08-22 | 0 | 1 | 1 of 3 | none |  | 22,327 |
| [promise-character](https://github.com/Validark/Roblox-TS-Libraries/tree/7dc35b738d/promise-character) (`promise-character`) | 556 | 0 | ISC | 2021-10-11 | 0 | 2 | 0 of 3 | none |  | 22,327 |
| [@rbxts/character-promise](https://www.npmjs.com/package/@rbxts/character-promise) | npm only | | | 2022-04-06 (1.0.2) | | | | |  | 101 |
| [@rbxts/atomic-binding](https://www.npmjs.com/package/@rbxts/atomic-binding) | npm only | | | 2024-09-14 (0.8.1) | | | | |  | 304 |
| [@rbxts/roblox-wait-for](https://www.npmjs.com/package/@rbxts/roblox-wait-for) | npm only | | | 2026-02-03 (1.0.33) | | | | |  | 238 |
| [@rbxts/path-parser](https://www.npmjs.com/package/@rbxts/path-parser) | npm only | | | 2025-09-24 (1.0.2) | | | | |  | 20 |

Only WaitFor (145 lines of tests, CI) and find-up (126) are tested; Nevermore's folders are tested and busy. The roblox-ts ports, Observers and Streamable have no tests. Validark's libraries have the most downloads (22,327 a month for the repository's packages together) and no commit since 2022.
