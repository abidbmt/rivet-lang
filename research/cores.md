# Running on several cores: every library in the collection for pain 64

Read on 2026-12-15. Pain 64: "Running on several cores needs Actors, a script for each, and messages between them" ([plan.md](../plan.md), rank 51 in [pains/ranking.md](pains/ranking.md)). Anvil has no form for it: [language.md](../language.md) has none, and plan.md's large games say work spread over cores comes "when the first large game needs it". The platform's "Parallel step" brief asks for it ([platform/sweep/luau-runtime.md](../platform/sweep/luau-runtime.md)).

The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts none under pain 64. The census put 8 parallel libraries under pain 36, which [fast-code.md](fast-code.md) read without running. All 8 are read again here, with omeganet's parallel part, Alloy's messages, and the 12 libraries that use Actors for a job of their own.

The answer first:

- **No game in the collection runs on more than one core.** None of the 25 games makes an Actor, binds a message, desynchronizes or names a SharedTable. Actors are made in 24 projects, none of them a game.
- **Nine libraries offer to hide Actors, and one language types their messages.** luau-thread and its npm fork, Coro, ParallelWorker (on npm under two names, the same code), weave, paralib, PLua and omeganet's parallel part hide them. Alloy has `message Step(dt: number) as parallel` and `parallel do ... end`. Ten more libraries, for projectiles, bones, glass, an ocean, a 2D engine, a serializer and a state engine, each build their own Actors inside, and two more run in parallel and leave the Actor to the game. No project requires any of the nine but weave's own examples.
- **A stop in a job reaches the caller in none of the nine, unless paralib's Debug flag is on.** In luau-thread, its fork, Coro, ParallelWorker and PLua the caller waits forever and the Actor is never used again. weave never calls back, and that Actor's next results land at the old places. paralib returns the results with holes. omeganet's parallel part runs nothing: no script binds its message. lattice's fix of 2026-07-06 names this and two more failures of building Actors by hand: a worker whose module wasn't cloned beside it, and a job "sent before the worker's parallel handlers were bound".
- **Messages copy, and the copy costs more than small work.** On Roblox, a table of 10,000 numbers takes 134 µs to send to an Actor and 130 to fire back through a BindableEvent; squaring the 10,000 numbers takes 183. A range of the work is 0.39 µs to send, a SharedTable 0.33 (it isn't copied). A SharedTable costs to fill and to read: 2,265 µs to make from 10,000 numbers, 539 to copy back into a table (paralib does it for every call), 8 times a table's time for a write and 2.8 for a read.
- **Parallel code can't be timed here.** A Luau execution task's script is under no Actor and its DataModel isn't running: `task.desynchronize()` stops ("may only be called from a script that is a descendant of an Actor"), and so do `BindToMessageParallel` and `ConnectParallel`. `SendMessage` and `SharedTable` work. How much faster a job runs on several cores needs a running server: Studio's Play, or a live game with a player.
- **Anvil takes one ask: a job spread over Actors, written once.** The compiler writes the Actors, their worker and the messages; the job goes out as a range, never as data; a stop in it is a stop at the caller; what Roblox forbids in parallel is an error as Anvil compiles. The platform's brief asks for the first part; the rest is what the nine get wrong.

How it was measured. The counts come from [scripts/cores.py](scripts/cores.py), run over the collection's clones (output in `research/out/cores.tsv`); it reads code that is not a test, a fixture, a type file or an installed package, with comments taken out, and Rojo's JSON for Actors. The bug fixes are the 23 that [pains/fixes.py](pains/fixes.py) sampled for pain 64 ([pains/out/fix-samples.json](pains/out/fix-samples.json)), each read. The costs are [bench/cores.luau](bench/cores.luau), run as a Luau execution task on the test place by [bench/cores.sh](bench/cores.sh), once as it is and once with `--!native` at its top ([bench/cores.out](bench/cores.out)); one call of each, the middle of 5 rounds. Roblox's own words are from creator-docs 922ac3d (2026-12-15): `reference/engine/classes/Actor.yaml` and `scripting/multithreading.md`. Which calls are allowed in parallel is from Roblox's API dump of 0.751.0.7511587 (the Roblox-Client-Tracker at c35bde6d5).

## What Roblox asks

From creator-docs 922ac3d:

- "Each `Actor` runs in its own Luau VM." A module required by an Actor is its own copy: "module-level state is isolated per `Actor`".
- "Only the scripts which are descendants of an Actor may bind to its messages."
- "Message arguments are **passed by copy** across Luau VM boundaries", and "Functions ... cannot be passed in messages."
- "You can't use `require()` in a desynchronized parallel phase."
- A SharedTable is sent without a copy, and "every update to a shared table by one actor is immediately visible to all actors".
- Use more Actors than cores: "it's reasonable to use 64 Actors and more instead of just 4, even if you're targeting 4-core systems."

Roblox's API dump marks each member. Of functions, 189 are `Safe` in parallel and 3,457 `Unsafe`: `Instance:SetAttribute`, `Clone`, `Destroy` and `Humanoid:MoveTo` are Unsafe; `WorldRoot:Raycast`, `FindFirstChild`, `GetAttribute` and `BindableEvent:Fire` are Safe. Of properties, 3,925 are `ReadSafe` (read in parallel, written only in serial, such as `BasePart.Position` and `Instance.Name`), 3 `Safe` and 19 `Unsafe`.

## The collection

[scripts/cores.py](scripts/cores.py), lines of code:

| What | Lines | Projects | In games | Most |
|---|---|---|---|---|
| An Actor made (`Instance.new("Actor")`, or an Actor in Rojo's JSON) | 51 | 24 | 0 | Rogen 12 (a sync tool's test projects), MeshCreator 5, jest-roblox-cli 4, GlassmorphicUI 3 |
| A message bound (`BindToMessage`, `BindToMessageParallel`) | 120 | 21 | 0 | Vetra 40, fast-cast-2 16, Vector 8, UpsideEngine 6 |
| A message sent to an Actor (`:SendMessage` in a file that names `Actor`) | 76 | 20 | 0 | Vetra 22, lattice 7, KashTheKing's ocean 6, UpsideEngine 6 |
| `task.desynchronize()` | 400 | 15 | 0 | Gradien 375, SmartBone-2 4 in each of its two copies |
| `task.synchronize()` | 443 | 25 | 0 | Gradien 376, SmartBone-2 14 in each copy, Vetra 4 |
| `:ConnectParallel(` | 46 | 21 | 0 | SmartBone-2 12 and 6, Pyjamas 4, Secure-Cast 2; signal libraries that pass it on |
| `SharedTable` named | 144 | 32 | 0 | Vetra 30, tree-sitter-luau 26 (a list of Roblox's names), PLua 14, KashTheKing's ocean 10 |
| A parallel library required | 2 | 1 | 0 | weave's own benchmark and example |

12 of the 23 sampled fixes are about getting Actors made, started and ready: UpsideEngine 3 ("actor can't be created in server", "actors are not initialized", "actors don't load in studio"), PLua 2 (it made its Actors inside the script that called it, so a call from ReplicatedStorage made Actors whose scripts never ran: [eed5064](https://github.com/rodrick160/PLua/commit/eed50641be)), Coro 2 (a worker's requires, an Actor given back), weave 2, paralib ("Fix actor BindToMessage crash"), jabby ("use waitforchild on actor to hopefully fix bug") and lattice. The rest are types, names and speed, in these and in SmartBone-2, rbxts-solid, UpsideEngine, Alloy, Canopy (whose actor is its own, not Roblox's) and three runtimes and plugins (azul, zune, Lute). lattice's [ea2c8fd](https://github.com/hugodzibetti/lattice/commit/ea2c8fd3bce2c8110c476afc601f3f9d69ac4589) fixes three at once: "require(script.Parent.Payload) broke after cloning RobloxWorker into a fresh Actor with no Payload sibling", "a race where Encode/Decode could be sent before the worker's parallel handlers were bound", and "worker pcall failures ... hanging forever".

## The libraries

Each read at the commit or npm version in the reliability table. None runs here: a Luau execution task binds no Actor's message (above), and ParallelWorker's first lines stop it where the DataModel isn't running (`Cannot require ParallelWorker in edit mode at this time!`).

| Library | What a game writes | Actors | Work goes out as | Results come back as | A stop in a job |
|---|---|---|---|---|---|
| [luau-thread](https://github.com/ReturnedTrue/luau-thread/tree/fbccedab44b1402e261c1ad088a41b5decc8c6dc) | a ModuleScript that returns a function; `thread.spawn(module, ...)`, `thread.join(id)` | one for each job running, made when needed, kept | the module and the arguments, in a message | nothing: `join` only waits | **the joiner waits forever**: no `pcall` around the job ([serverProcessor.server.lua#L11-L20](https://github.com/ReturnedTrue/luau-thread/blob/fbccedab44b1402e261c1ad088a41b5decc8c6dc/src/serverProcessor.server.lua#L11-L20)), and the Actor never goes back to the pool |
| `@rbxts/luau-thread-fixed` 1.0.1 | the same, and `thread.yield(id)` | the same | the same, the send deferred | one value, through a BindableEvent | **the same** |
| [Coro](https://github.com/Deepsn/rbxts-coro/tree/89fde11657fe3d94b0af4c0b7cdaac80c87a2b9b) | `CreateCoro(tree)`, `coro.Spawn(...)`, a Promise | one for each job running; its script is turned off and on again for each job ([coro.ts#L22-L40](https://github.com/Deepsn/rbxts-coro/blob/89fde11657fe3d94b0af4c0b7cdaac80c87a2b9b/src/coro.ts#L22-L40)) | the module and the arguments | one value, through one BindableEvent that every waiting job hears | **the Promise never settles** ([processor-server.server.ts#L16-L25](https://github.com/Deepsn/rbxts-coro/blob/89fde11657fe3d94b0af4c0b7cdaac80c87a2b9b/src/processors/processor-server.server.ts#L16-L25)) |
| ParallelWorker, MaximumADHD's, as `@rbxts/roblox-parallel-worker` and `@rbxts/parallelworker` 0.0.1-ts.1 | a ModuleScript with `Execute`, `Update`, `IsFinished`, `GetResults`; `worker:Dispatch(...)`, `worker:Invoke(...)` | one for each job running, pooled | the module and the arguments, through a BindableEvent in the Actor | `GetResults`' values, through a second BindableEvent | **`Invoke` waits forever**: `Execute` runs with no `pcall` (`out/ParallelTasks.lua`) |
| [weave](https://github.com/artzified/weave/tree/89c5b31e120a236eb15437703ce052ea4699e190) | a worker Script that calls `kernel:On(name, fn)` and `kernel:Ready()`; `dispatcher:Dispatch(name, n, callback, batch, ...)` | a pool of a fixed size, ready before the first job | **a range**: one message for each Actor, its first item and count ([actor-pool.luau#L142](https://github.com/artzified/weave/blob/89c5b31e120a236eb15437703ce052ea4699e190/src/actor-pool.luau#L142)) | each Actor's slice through a BindableEvent, put in place in one table | **the callback never comes**; that Actor's next job starts its results where the stopped one left off, and they land at the stopped job's places ([kernel.luau#L67-L94](https://github.com/artzified/weave/blob/89c5b31e120a236eb15437703ce052ea4699e190/src/kernel.luau#L67-L94)) |
| [paralib](https://github.com/bajsucks/paralib/tree/ab86972d566ca28e341cf1494af75f8ef7e5fd27) | a ModuleScript of functions `(iStart, iEnd, Results, ...)`; `pool:Invoke(n, "Fn", ...)` | a pool of a fixed size | one BindableEvent fired to all; each Actor works out its range | a SharedTable the job writes, copied into a table for each call ([init.luau#L156-L183](https://github.com/bajsucks/paralib/blob/ab86972d566ca28e341cf1494af75f8ef7e5fd27/src/init.luau#L156-L183)) | **holes in the results, nothing said**, unless the pool is made with Debug on; then a warning and a stop ([Boot.luau#L62-L82](https://github.com/bajsucks/paralib/blob/ab86972d566ca28e341cf1494af75f8ef7e5fd27/src/Boot.luau#L62-L82)) |
| [PLua](https://github.com/rodrick160/PLua/tree/86c07673418ae5dc3711a05a691610552572cfb7) | a ModuleScript with `Run`; `CreateThread`, `CreateThreadPool(n, module)`, `Run`, `Join` | one for each thread; the README's example makes 50 | the arguments, in a message | `Run`'s values, in a SharedTable kept in SharedTableRegistry | **`Join` waits forever and `Destroy` refuses**: the status stays `running` ([init.server.lua#L32-L33](https://github.com/rodrick160/PLua/blob/86c07673418ae5dc3711a05a691610552572cfb7/src/ActorInit/ActorInitServer/init.server.lua#L32-L33)) |
| `@rbxts/omeganet` 1.0.1, `parallel/` | `Omega.create({ mode: "parallel" })`, `fireParallel(...)`; `SharedState` | a pool of empty Actors | the arguments, in a message | nothing | **nothing runs**: no script in the package binds `omeganet_fire`, and its README's example adds none |
| [Alloy](https://github.com/alloy-luau/alloy/tree/3e4db567de5d85ca7a237647ac369c215ed29459), a language | `message Step(dt: number) reply(n: number) as parallel`, `Step.on(...)`, `Step.fire(actor, ...)`, `parallel do ... end`, in a file named `x.server.actor.aly` | one for each such file, made by the build | the typed arguments, in a message | `reply(...)`, through a BindableEvent | **no reply comes**: `respond` is called only when the handler gets that far ([remote.luau#L672-L691](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/std/alloy/std/remote.luau#L672-L689)) |

Alloy's messages are typed: for luau-analyze, the build casts each message to its argument types ([parallel.server.actor.check.luau](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/tests/cases/parallel.server.actor.check.luau)). It still makes one Actor for each file, so eight workers are eight Actors the game clones itself, and the `parallel do` block is `task.desynchronize()` and `task.synchronize()` around the code, as written.

**The ones that build Actors for a job of their own.** [Vetra](https://github.com/Vel136/Vetra/blob/76a5ede47de35de87f5fe559659596429fdf1748/src/Occupancy/Coordinator.lua#L33) (projectiles; a pool of workers that bake slabs into a SharedTable), [SmartBone-2](https://github.com/CelnakRBLX/SmartBone-2/blob/99f91fa640170473250823e7e2009f47a519f609/src/init.luau#L593) and its fork (an Actor for each bone object, stepped on `Heartbeat:ConnectParallel`), [Secure-Cast](https://github.com/1Axen/Secure-Cast/blob/fe3c585d5803edc8b6374ecde88ec6b22d7780b5/src/Dispatcher/init.lua#L96) (archived) and `@rbxts/fast-cast-2` 1.0.0 (projectiles), [GlassmorphicUI](https://github.com/boatbomber/GlassmorphicUI/blob/f9d8b8f7324be68d90a33499f5c7d4579cad0076/src/Parallel/init.lua#L50) (rows of a blurred image across workers, back through a SharedTable), [KashTheKing's ocean](https://github.com/KashTheKing/library/blob/32376378c512a26ec0612cacd4d7031dfe33e3d2/packages/src/Ocean/Renderer.luau#L1395), [UpsideEngine](https://github.com/TheHackerPuppy/UpsideEngine/blob/ff62f6227bfeb590b517a3bb45c0f43dc8725f26/src/Classes/Internal/Actor.luau#L16) (a 2D engine), [lattice](https://github.com/hugodzibetti/lattice/blob/98ea3a395ea0696093ba566349959e3c4a66a6e9/src/parallel/RobloxBackend.luau#L96) (a serializer) and [Vector](https://github.com/astroguh01-arch/Vector/blob/87257964bb49a13c0153a1f717663b602e8de4b8/Vector/UnsafeVector.luau#L8) (a state engine, whose two Actors the game places by hand in ServerScriptService). [Gradien](https://github.com/imezx/Gradien/blob/362b9bcdd1a817d8d916787d0aecdd6ec04e028d/src/GradClip.luau#L5) (machine learning) desynchronizes at the start of each of its operations, 375 of them, and [Lumiere](https://github.com/synpixel/lumiere/blob/b6d9f87be8b52d1bb02172a749e5bfcdaea37155/src/useLifecycleEvent.luau#L26) (projectiles) connects in parallel; both leave the Actor to the game, and outside one `task.desynchronize()` stops. Ten pools written for ten jobs, each with its own start, messages and way back.

## What it costs

On Roblox, µs a call, a Luau execution task, the middle of 5 rounds ([bench/cores.out](bench/cores.out), the first run):

| Sent to an Actor | µs | Fired back through a BindableEvent | µs |
|---|---|---|---|
| the topic alone | 0.19 | a number | 0.44 |
| a range: 5 numbers | 0.39 | | |
| a table of 100 numbers | 1.98 | a table of 100 numbers | 1.95 |
| a table of 1,000 numbers | 17.2 | a table of 1,000 numbers | 16.9 |
| a table of 10,000 numbers | **134** | a table of 10,000 numbers | **130** |
| a SharedTable of 10,000 numbers | 0.33 | | |
| a buffer of 10,000 numbers, 80,000 bytes | 11.6 | | |

| Beside it | µs |
|---|---|
| the job: 10,000 numbers squared into a table | **183** |
| 10,000 numbers written into a buffer, and read back | 174, 185 |
| a SharedTable made from a table of 10,000 numbers | **2,265** |
| a SharedTable of 10,000 numbers copied into a table | 539 |
| `SharedTable.clone` of 10,000 numbers | 0.10 |
| a number written: a table, a SharedTable | 0.023, 0.19 |
| a number read: a table, a SharedTable | 0.028, 0.077 |
| `t[1] += 1`, `SharedTable.increment` | 0.031, 0.14 |
| a BindableEvent made, parented and destroyed (paralib, each call) | 5.2 |
| `Actor:SetAttribute` (Coro, each job) | 0.93 |

- **A job's data sent as a message costs as much as the job.** Sending 10,000 numbers and getting 10,000 back is 264 µs; squaring them is 183. A range is 0.39 µs. weave and paralib split a job into ranges, and pass along whatever else the game hands them: paralib's README hands every Actor the whole list. The others send only what the game hands them.
- **A SharedTable is cheap to send and dear to use.** Sending one is a third of a µs, but making one from 10,000 numbers takes 2.3 ms, and every write costs 8 times a table's. paralib makes one for each call and copies it back into a table: 539 µs for 10,000 results, on top of the writes.
- **A buffer is cheap to send, not to fill.** 11.6 µs to send 80,000 bytes, but 174 to write the numbers in and 185 to read them out, one `buffer.writef64` at a time.

With `--!native` at the task's top (the second run), the job takes 204 µs, and nothing is faster than in the first run by more than 4%.

## Anvil

Anvil has nothing for several cores. An Anvil game that wants them would write the Actors, the worker Script, the messages and the way back in Luau beside it, as the collection's ten pools do.

## What Anvil takes

**A job spread over Actors, written once.**

- **Missing.** An Anvil game runs on one core. Spreading a job takes an Actor for each worker, a Script cloned into each where scripts run, a module each requires, a message out and a way back. Nine libraries in the collection offer that and ten more write their own; in none of the nine does a stop in a job reach the caller, unless paralib's Debug flag is on.
- **Done.** One form spreads a job over Actors, and the compiler writes the Actors, their worker and its requires, places them where Scripts run, and sends the first job only once every worker has bound its message. The job goes out as a range, weave's way: 0.39 µs a worker, where its data would be 134 µs for 10,000 numbers. What it reads, it reads where every Actor can: Instances' `ReadSafe` properties, or data each worker was given once and keeps. Each worker's results come back as one slice, put in place by the caller. A stop in a job is a stop at the caller, with its Anvil line, and its worker takes the next job clean. What Roblox forbids in a parallel phase is an error as Anvil compiles, from the dump's thread safety: an `Unsafe` call (3,457 functions), a write to a property, a `require`, and a change to the game's own values, which each Actor holds a copy of.
- **Proof.** Off Roblox, a case for each forbidden thing, an error that names it. On a running server (Studio's Play through `anvil play`, or a live game with a player), the brief's proof: the 50,000-enemy step spread over Actors against the serial step, the middle of nine runs, with the same results; and a job that stops in one worker stops the caller, while the next job's results are right.

Nothing else. The libraries' other offers are their own jobs' (projectiles, bones, blur, an ocean, serializing); each is the job's pain, read in its own note ([hits.md](hits.md) for projectiles).

## Reliability

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [luau-thread](https://github.com/ReturnedTrue/luau-thread) | 88 | 0 | MIT | 2023-07-12 | 0 | 2 | 0 of 30 | none | 93 |
| `@rbxts/luau-thread-fixed` | npm only, MIT (package.json) | | | 2025-03-01 (1.0.1) | | | | | 39 |
| [Coro](https://github.com/Deepsn/rbxts-coro) (TypeScript) | 129 | 3 tests | Unlicense | 2024-10-29 | 0 | 1 | 5 of 30 | no | 54 |
| `@rbxts/roblox-parallel-worker` | npm only, ISC (package.json) | | | 2022-08-12 (0.0.1-ts.1) | | | | | 31 |
| `@rbxts/parallelworker` | npm only, ISC (package.json) | | | 2022-08-12 (0.0.1-ts.1) | | | | | 30 |
| [weave](https://github.com/artzified/weave) | 421 | 267 | MIT | 2026-04-16 | 110 | 2 | 19 of 111 | no | |
| [paralib](https://github.com/bajsucks/paralib) | 277 | 0 | MIT | 2026-10-08 | 6 | 1 | 3 of 6 | none | |
| [PLua](https://github.com/rodrick160/PLua) | 251 | 0 | MPL-2.0 | 2024-02-23 | 0 | 2 | 4 of 25 | none | |
| `@rbxts/omeganet` | npm only, MIT (package.json) | | | 2026-04-21 (1.0.1) | | | | | 32 |
| [Alloy](https://github.com/alloy-luau/alloy) (Rust, the whole language) | 168,046 | 3,337 tests | MIT | 2026-12-11 | 977 | 4 | 62 of 962 | yes | |
| [Vetra](https://github.com/Vel136/Vetra) | 17,135 | 0 | MIT | 2026-08-22 | 10 | 1 | 0 of 10 | none | |
| [Lumiere](https://github.com/synpixel/lumiere) | 252 | 0 | MIT | 2024-07-14 | 0 | 2 | 15 of 73 | no | |
| [SmartBone-2](https://github.com/CelnakRBLX/SmartBone-2) | 22,868 | 392 | MIT | 2026-06-15 | 5 | 8 | 55 of 149 | no | |
| [SmartBone-2, NotMirrox's fork](https://github.com/NotMirrox/SmartBone-2) | 22,885 | 392 | MIT | 2025-03-17 | 0 | 6 | 53 of 147 | no | 132 |
| [Secure-Cast](https://github.com/1Axen/Secure-Cast) | 1,637 | 109 | MIT | 2024-10-21 | 0 | 7 | 13 of 53 | none, archived | |
| [GlassmorphicUI](https://github.com/boatbomber/GlassmorphicUI) | 3,845 | 446 | MPL-2.0 | 2026-08-24 | 3 | 1 | 4 of 17 | none | |
| [KashTheKing's ocean](https://github.com/KashTheKing/library/tree/32376378c5/packages/src/Ocean) | 5,790 | 2,848 | MIT (the folder's own) | 2026-09-28 | 8 | 1 | 0 of 8 | none | |
| [UpsideEngine](https://github.com/TheHackerPuppy/UpsideEngine) | 7,654 | 1,142 | Apache-2.0 | 2026-12-12 | 66 | 5 | 106 of 346 | no | |
| [Vector](https://github.com/astroguh01-arch/Vector) | 1,463 | 0 | MIT | 2026-11-14 | 66 | 1 | 19 of 60 | none | |
| [lattice](https://github.com/hugodzibetti/lattice) | 5,189 | 4,770 | none; pesde.toml says MIT | 2026-07-10 | 135 | 2 | 15 of 102 | none | |
| [Gradien](https://github.com/imezx/Gradien) | 15,980 | 0 | GPL | 2026-05-22 | 17 | 1 | 16 of 137 | no | |

From [scripts/reliability.py](scripts/reliability.py). Of the nine that hide Actors, luau-thread, paralib and PLua have no tests, and the four on npm alone can't be told; weave's 267 test lines aren't run by its CI. Six had no commit or release in the last year.

- **None of the nine tests a job that stops.** weave's 14 tests ([dispatcher.spec.luau](https://github.com/artzified/weave/blob/89c5b31e120a236eb15437703ce052ea4699e190/tests/dispatcher.spec.luau)) check results over batch sizes, sequential and overlapping jobs; Coro's three run jobs that return.

## So

Spreading work over cores is written by hand in every project that does it, and no game in the collection does it. Of the nine libraries that offer to hide it, none brings a stop in a job back to the caller but paralib with its Debug flag, and the job's data goes out in messages, which cost as much as small work. Anvil can write the Actors and the messages itself, send ranges, bring stops back, and check the parallel part as it compiles. How much faster it makes a game waits for a running server.
