# Cleanup and waits: every library in the collection that answers pains 17 and 18

Read on 2026-12-14 for game 4, the lobby. Pain 17: "Any call may wait without saying so"; pain 18: "Connections, threads and parts leak unless you clean them up by hand". Every library in the collected projects (carried/research/real-code/) whose purpose is one of the two is here, at the commit or version the scan counted. Libraries that only wrap one of these (typed wrappers, re-exports) are named with what they add. The choice it led to is in decisions.md, 2026-12-14, "`until owner`" and "`await`".

## Pain 18: cleanup

Every library is a bag: things go in as they are made, and one call ends them all. They differ in what can go in, the order things end, whether an Instance can end the bag, and what happens if something is added while it ends.

| Library | Ends what | Order | Tied to an Instance | Added while ending |
|---|---|---|---|---|
| Maid (Quenty, NevermoreEngine `3e65218`) | functions, Instances, threads, connections, tables with `Destroy` | connections first, then `next()` order | no | allowed; "this will loop indefinitely" if a task adds itself |
| `@rbxts/maid` (osyrisrblx `ddafb3d`) | the same: a port of Maid | the same | no | the same |
| `@rbxts/better-maid` 1.1.0 | the same, plus Promises | by priority, then `next()` order | yes, `LinkToInstance` on `Destroying` | allowed |
| Janitor (howmanysmall `47acf39`) | anything with a method named at `Add`, functions, threads, Promises | `next()` order | yes, `LinkToInstance` on `Destroying` | allowed |
| janitor-utilities (howmanysmall `5d2de84`) | helpers that add to a Janitor | — | — | — |
| `@rbxts/better-janitor` 0.4.0 | functions, connections, Instances, Promises, threads | last added, first ended | no | — |
| Trove (Sleitnick, RbxUtil `5437776`) | functions, threads, connections, Instances, tables with a method | "_not_ guaranteed" | yes, `AttachToInstance` on `Destroying` | an error |
| Fusion's scopes (dphfox `2790f7b`) | Instances, connections, functions, tables with `destroy`/`Destroy`, nested arrays | last added, first ended | no | a scope inside a scope ends with it |
| `@rbxts/libopen-docleanup` 1.0.1 | Fusion's `doCleanup`, copied | last added, first ended | no | — |
| Vide (centau `62d6750`) | `cleanup(x)` adds to the scope that is running | first added, first ended; one error does not stop the rest | no | the scope is found at run time |
| Charm (littensy `af4eb52`) | an effect's cleanup functions | first added, first ended; errors gathered | no | — |
| scoped-collection (MarioChao `2a0afc1`) | a tagged Instance's load and unload, by its ancestors | — | yes: the ancestors decide | — |

What each says, at its source:

- Maid ends connections before anything else, "as we know this is safe", then the rest in `next()` order ([Maid.lua#L251](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/maid/src/Shared/Maid.lua#L251)). A key replaces and ends what it held: `maid.x = conn` ([Maid.lua#L124](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/maid/src/Shared/Maid.lua#L124)). A thread that is running is cancelled with `task.defer`, since `task.cancel` cannot cancel it. The rbxts port does the same ([Maid.lua#L111](https://github.com/osyrisrblx/rbxts-maid/blob/ddafb3dec38f5a8198ff55d313db556b2cf2333b/Maid.lua#L111)).
- Janitor stores `self[object] = methodName` and ends in `next()` order ([init.luau#L262](https://github.com/howmanysmall/Janitor/blob/47acf39d7b265fad409e438e976affa9468ff0a2/src/init.luau#L262), [#L824](https://github.com/howmanysmall/Janitor/blob/47acf39d7b265fad409e438e976affa9468ff0a2/src/init.luau#L824)). `LinkToInstance` ends the Janitor on the Instance's `Destroying` ([#L915](https://github.com/howmanysmall/Janitor/blob/47acf39d7b265fad409e438e976affa9468ff0a2/src/init.luau#L915)). better-maid adds priorities, sorted before the rest are ended (`PullOutPriorities`, out/maid/init.luau line 822 of the 1.1.0 tarball). better-janitor is "a stack-based order" (src/Janitor.lua line 369 of 0.4.0).
- Trove: "The ordering of the objects removed is _not_ guaranteed" ([init.luau#L652](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L652)). Adding while cleaning is an error ([#L343](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L343)). A function is ended with `task.spawn`, a thread with `pcall(task.cancel, ...)` ([#L720](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L720)). `AttachToInstance` connects `Destroying`, and "inverses the ownership" ([#L760](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/trove/init.luau#L760)).
- Fusion iterates backwards "since objects are added in order of construction", and a task ended twice is an error ([doCleanup.luau#L23](https://github.com/dphfox/Fusion/blob/2790f7b6272bdf7cd0bbfee259a2f9d79ea20810/src/Memory/doCleanup.luau#L23)). Every Fusion call takes the scope as its first value.
- Vide finds the scope at run time: `cleanup` outside one is an error, "cannot cleanup outside a stable or reactive scope" ([cleanup.luau#L19](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/cleanup.luau#L19)); each cleanup runs under `xpcall` and the first error is raised after all have run ([graph.luau#L119](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/graph.luau#L119)). Charm gathers every error into one ([init.luau#L179](https://github.com/littensy/charm/blob/af4eb5262d640cf89c56217ab7feb403e939cbd2/packages/charm/src/init.luau#L179)).
- Flamework's components keep an internal Maid; user maids were removed in 1.0 (research/flamework.md, pain 18). Alloy has `using`, `defer` and `Scope`, scoped to the function, and "Nothing ties cleanup to a player or an Instance by itself" (research/alloy.md, pain 18).

What Roblox gives already, from the Creator Docs at `f1ece7c` (2026-12-14): `Destroy` "disconnects all connections, and calls `Destroy()` on all children" ([Instance.yaml](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/classes/Instance.yaml)); `Destroying` fires before "the `Instance` or one of its ancestors is destroyed", or at the next resumption point under deferred signals (same file). `task.cancel` cannot cancel "the currently executing thread" ([task.yaml](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/libraries/task.yaml)). Since 2026-11-11 the server destroys a Player 5 seconds after `PlayerRemoving`, and a character after `CharacterRemoving` (platform/log.md).

So the Instance tree already ends a game's parts and the handlers on their own events. What leaks is what outlives them: handlers on services (`RunService.Heartbeat`, `Players.PlayerRemoving`), timers and threads. Three of the libraries tie a bag to an Instance's `Destroying`, the case game code wants most: a match's arena, a player, a character.

## Pain 17: waits

| Library | What it is |
|---|---|
| Promise (evaera `031d429`) | A+ promises: `andThen`, `catch`, `finally`, `timeout`, `retry`, `fromEvent`, `delay`; `cancel` closes the thread and cancels consumers; `await`/`expect` yield for the value |
| LeanPromise (Distracted-Games `36b53a4`) | a strict-typed rewrite of evaera's, same model |
| typed-promise (lukadev-0 `e56cb0b`) | types over evaera's; the chain loses them: "will return the `Promise` type because of Luau limitations" |
| `@rbxts/light-promise` 0.3.1 | evaera's model, with an `Error` type and cancellation hooks |
| `@rbxts/character-promise` 1.0.2 | waits for a character's parts as a Promise, warning after a time |
| `@rbxts/datastore-promises` 0.1.4 | DataStore calls wrapped as Promises |
| `@rbxts/promise-forward` 1.0.5 | re-exports roblox-ts's Promise |

- A Promise makes a wait visible as a value, and cancellation runs down the chain: `cancel` calls the hook, `coroutine.close`s the thread and cancels every consumer ([init.lua#L1324](https://github.com/evaera/roblox-lua-promise/blob/031d429c82ee458a849e79fa523523bd349d7695/lib/init.lua#L1324)). An unhandled rejection is warned about on the next frame ([#L427](https://github.com/evaera/roblox-lua-promise/blob/031d429c82ee458a849e79fa523523bd349d7695/lib/init.lua#L427)).
- The cost is the shape of the code: straight lines become a chain of functions, and a plain yielding call inside an `andThen` still waits unmarked. LeanPromise's own example of pain 17, waiting for a character "with cancellation support if the player leaves mid-load", is 50 lines of connections, a cleanup function and `onCancel(cleanup)` ([README](https://github.com/Distracted-Games/LeanPromise/blob/36b53a41baa6ec758ffa53f7f2a7eea91da8edd6/README.md)).
- Flamework's remote functions return Promises with timeouts and are cancelled when the player leaves; other yields are unmarked (research/flamework.md, pain 17). Alloy has `async`/`await`, but "a plain function yields into whatever called it" (research/alloy.md, pain 17).

So no library in the collection marks a plain yielding call. A Promise marks a wait by changing every caller into a chain, and makes tables and closures for each step.
