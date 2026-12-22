# Luau runtime, native code and speed: the one-time sweep

Read 2026-12-14, for plan.md's "Keeping up": every Luau release and every Roblox release note since January 2022, every announcement since then, luau.org's posts, today's docs and Lute, each item asked "what can Anvil do with this?". Through Luau 0.750 (2026-12-11), Roblox release 750 (2026-12-09), DevForum to 2026-12-11, luau.org at `1cd6a91` (2026-11-28), the Creator Hub docs at `creator-docs` `f1ece7c` (2026-12-12) and Lute's tag of 2026-12-13.

**This file's area:** Luau's compiler, VM and runtime, native code, the collector, the C API, Luau's command-line tools, the standard library's functions, speed and memory, profilers, Parallel Luau, and Lute. The other half of each Luau release (types, the type checker, autocomplete, the parser and syntax, lints, `require`, config files) and every RFC are in [luau-language.md](luau-language.md). Roblox's engine, its networking and services, and Studio, Open Cloud and the community's tools are in the other files of this folder.

**Each line** is one item: its kind, the item as its source words it, and what Anvil can do with it. The kinds are plan.md's:

- **Faster**: the compiler could write faster Luau with it. **Opens**: Anvil could do something new. **Pain**: a pain on plan.md's list eased or added. **Breaks**: something Anvil writes stops working. **Rival**: a rival moved.
- **Nothing**, and why: *fix*, a fix inside Luau or Roblox that Anvil's Luau gets unchanged; *line info*, the same for line information, which the line map reads as before; *native*, native code's own work, which changes nothing Anvil writes; *both faster*, a speed-up that Anvil's Luau and the hand-written bar both get with no change; *C API*, for programs that embed Luau, while Anvil writes Luau source; *build*, Luau's own build, tests or docs, built the same by `tools/build-luau.sh`; *embedder*, for hosts, which Roblox decides; *not on Roblox*, behind a flag or off Roblox; *CLI*, Luau's command-line tools, which Anvil uses only in tests; *integers*, part of the 64-bit integer work removed in 0.747, which nothing Anvil wrote used; *Studio tool*, a profiler or debugger in Studio, with nothing for Anvil to build. Plain **Nothing** gives its reason. **Elsewhere** points at another file of this folder.

## What came of it

- **Four briefs under "Start now"** in the state file, written out below: Faster Luau on Roblox, Parallel step, Profile labels, Tests off Roblox. Two more items of this area are other sweeps' briefs: buffers (networking) and thread cleanup (language); this file adds a line to the first.
- **Breaks: none.** Nothing Anvil writes (`--!optimize 2`, `local function`, `table.insert`, `table.clear`, `table.freeze`, `vector.magnitude`/`normalize`, `task.cancel`, `pcall`, `debug.info`, generalized `for`) was removed or changed in meaning. The integer work Luau removed in 0.747 (2026-11-13) was never used.
- **Pains.** 9 eased: a local stops counting toward the 200 after its last use, and a literal constant takes no slot (Luau 0.743, Roblox 743, Live); the top-level spill into `anvil_top` stays. 37 narrows: native code reached Android clients (Creator Roadmap, 2025 and 2026) but is still opted into by hand. 38 and 39: LuauHeap, memory categories, the Script Profiler with its export, the MicroProfiler and LibMP exist, all naming Luau, not Anvil (brief "Profile labels"). 13 and 20 open: buffers and `coroutine.finally` (the networking and language sweeps' briefs "Remote values packed into buffers" and "Thread cleanup"). 31: Lute reached 1.0.0 (2026-04-16).
- **Rival: none** moved in this area.

## Counts

| Source | Its own list | In this area | Elsewhere |
|---|---|---|---|
| Luau releases, [luau-lang/luau](https://github.com/luau-lang/luau) | 247 release numbers, 0.501 to 0.750: 245 release pages, 0.502 and 0.508 synced but never tagged, 0.585 to 0.587 never released. 2,039 notes in the "Sync to upstream/release" commits, and 337 more items only the release pages have | 757 notes and 166 release-page lines | 1,238 notes and 171 release-page items in luau-language.md; 44 lines of prose |
| Roblox release notes, [Creator Hub](https://create.roblox.com/docs/release-notes) | 508 (2022-01-06) to 750 (2026-12-09): 243 numbers, 240 pages with notes (585 has no page, 586 and 587 list none), 3,423 notes | 201 | 3,222 |
| DevForum announcements since 2022-01-01 | 1,458 topics: Announcements and the Luau category's 3 | 40 | 1,418 |
| [luau.org news](https://luau.org/news/) | 36 posts | 219 runtime items | the posts themselves, in luau-language.md |
| Today's docs | the 16 pages on speed, native code, profilers, Parallel Luau and the libraries, below | 16 | the Open Cloud reference, in the Studio and tooling file |
| Lute, [luau-lang/lute](https://github.com/luau-lang/lute) | 312 tags, 1,092 changes | 1,092 | none |
| Luau RFCs | in luau-language.md | | |

**How it was read.** Luau: the "Sync to upstream/release" commits of a clone of `luau-lang/luau`, each note one item, and the 245 release pages through a browser for the lines only they have (GitHub's API was closed to this session). A keyword pass split the 2,039 notes into 1,042 to judge here and 997 for the language file; all 1,042 were read and judged, and the 997 were read again by hand, which brought 20 back. Roblox: every page's own data (`__NEXT_DATA__`); a keyword pass picked 621 notes to read, 201 of them in this area. DevForum: the first post of every topic (`devforum.roblox.com/raw/<id>/1`), its updates included; 146 mention this area's words and were read whole. luau.org: its site repository. Lute: its tags and commits through git; each change is judged from its title, and the runtime ones were read.

## The briefs

Each is under "Start now" in `rivet/state.md`, in three lines: what is missing, what done looks like, how to prove it.

**Faster Luau on Roblox** (Faster; pains 36, 37; step 12's ground).
- *Missing:* Anvil writes no `--!native`, `@native` or type annotation, and uses the `vector` library only for `Magnitude` and `Unit`. Native code runs on Roblox servers ([DevForum](https://devforum.roblox.com/t/2961746), 2024-05-08) and `@native` marks one function (Roblox 630, 2024-06-21); native code drops type checks an annotation already made (Luau 0.703, 2025-12-12) and reads properties of `CFrame`, `Vector2` and four other types "up to 20x" faster when locals are annotated (Roblox 701, 2025-12-03); `vector` calls are "~10%" faster than `Vector3` methods (Roblox 650, 2024-11-07); `table.create` is a fast call (Luau 0.745, 2026-10-30).
- *Done:* the Luau writer marks hot functions `@native` (each step, each loop over a list), writes the annotations Anvil's types already know where native code reads them, writes `vector.*` for `Vector3` math that has a twin, and sizes known lists with `table.create`. Each change stays only if the bench says so.
- *Prove:* `bench/wave-step` on and off Roblox, interpreted and native, middle of nine runs, each change alone; every case prints the same at every level under `luau --codegen`; `debug.dumpcodesize()` keeps a game under the native limit ([Creator Hub](https://create.roblox.com/docs/luau/native-code-gen): 1 million instructions a module). Roblox 747 (Pending, 2026-11-10) rebuilds native code for the types it meets, so measure annotations with and without.
- *Since, 2026-12-14 (speed targets thread, PR 60 and PR 70):* types on locals, `@native`, `vector` twins and typed columns are written. `table.create` is not: no list in a step-11 target, the 50,000-enemy step or a game is built at a known size on a hot path (each makes its lists once), so there is nothing to measure it on. It waits for a game that builds a list of known size every step.

**Buffers** (pain 13) are the networking sweep's brief "Remote values packed into buffers", already under "Start now" ([networking-data-services.md](networking-data-services.md)). This area adds one line to it: buffers run as native code ([DevForum](https://devforum.roblox.com/t/2961746), 2024-05-08), `buffer.readbits`/`writebits` pack bits (Roblox 656, 2025-01-15, Live), and reading or writing a whole vector at once is Pending (Roblox 747; out of Luau's debug flag in 0.750).

**Thread cleanup** (pains 18, 20) is the language sweep's brief, under "Start now" from [luau-language.md](luau-language.md), which also checked on real Roblox that the callback runs on `task.cancel` and on an error. What this area found for it: `coroutine.finally(co, fn)` calls `fn` with `"finished"`, `"error"` or `"cancelled"`; ungated in Luau 0.742 (2026-10-09), Live in Roblox 742 (2026-10-08), on the [Creator Hub](https://create.roblox.com/docs/reference/engine/libraries/coroutine) page.

**Parallel step** (Faster).
- *Missing:* an Anvil game steps every system on one core. Parallel Luau is live since 2022-06-16 (Actors, `task.desynchronize`, `ConnectParallel`; [DevForum](https://devforum.roblox.com/t/1836187)), with Actor messages and `SharedTable` since 2023-05-31 ([DevForum](https://devforum.roblox.com/t/2399970)); `RunService:BindToSimulationParallel` is Pending (Roblox 743, 2026-10-15).
- *Done:* a system that changes only its own data steps under Actors, written by the compiler from the same Anvil code.
- *Prove:* the 50,000-enemy step split across Actors on real Roblox, against the serial step, middle of nine runs, with the same results.
- *Checked on Roblox 0.750.0.7502040, 2026-12-14 (speed targets thread):* it can't be timed through Open Cloud. A Luau execution task's DataModel is not running (`RunService:IsRunning()` is false there), so no Script starts in it: a model sent as the task's input with a Script under each of two Actors, a plain Script, the same Scripts disabled and enabled again, one cloned into the workspace, and one under an Actor made in the task; none ran. Parallel Luau needs a running server: Studio's Play, or a live game with a player. The step waits for one of those.

**Profile labels** (Opens; pains 38, 39).
- *Missing:* Roblox's profilers name Luau functions, lines and modules, never Anvil's systems and lines. There are `debug.profilebegin`/`profileend` labels ([DevForum](https://devforum.roblox.com/t/2025360), 2022-10-17), `debug.setmemorycategory` for LuauHeap ([DevForum](https://devforum.roblox.com/t/2808362), 2024-01-25), the Script Profiler's JSON export with each function's name, source and line ([Creator Hub](https://create.roblox.com/docs/studio/optimization/scriptprofiler)), LibMP in every live game since October 2026 ([DevForum](https://devforum.roblox.com/t/4703136)), and `luau --profile` and Lute's profiler off Roblox.
- *Done:* a profile of a built game shows Anvil's system and handler names, and `anvil` turns a Script Profiler export or a `luau --profile` dump into Anvil files and lines through the line map.
- *Prove:* game 2's step profiled on real Roblox shows the Anvil system by name; the bench shows the labels cost nothing it can measure, or they go in a profile build only.

**Tests off Roblox** (Opens; pains 28, 31).
- *Missing:* `anvil test` turns away a test that waits and cannot say which Anvil lines the tests ran. `luau --coverage` reports covered lines since Luau 0.507 (2021-12-10); Lute 1.0.0 (2026-04-16) runs Luau off Roblox with `task.wait`, `task.delay`, `task.spawn` and `task.defer`, and has coverage and a profiler (2026-01-16).
- *Done:* `anvil test` runs tests that wait, on Lute or on a scheduler of Anvil's own with a clock the test moves, and `anvil test --coverage` lists the Anvil lines no test reached.
- *Prove:* a case whose test waits passes in CI in under a second; game 8's tests report coverage in Anvil lines.

## Luau releases

Every release, newest first. A line for each note in this area, read in the sync commit that carries it; then the lines only the GitHub release page has; then how many notes are the language file's.

### 0.750 · 2026-12-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.750)

- Nothing, native · NCG/JIT Inliner: Ensure use of macros for TValue accesses.
- Nothing, native · NCG: Fix alignment of TValue in A64 lowering of `GET_TABLE`/`SET_TABLE`.
- Nothing, native · NCG: Add lowerings for embedder-specialized userdata reads.
- Nothing, native · NCG: Use an iterative algorithm to kill blocks after a fallback instead of a recursive one.
- Nothing, native · NCG: Fix a bug involving lazy restore locations.
- Nothing, C API · Made coroutine resume more resilient against incorrect Luau C API use on suspended threads.
- Nothing · Move the buffer vector library out from behind a debug flag. · The buffer vector functions leave the debug flag (still off by default). Part of brief "Remote values packed into buffers".
- Other: 9 in the language file.

### 0.749 · 2026-12-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.749)

- Nothing, fix · Fixed `coroutine.wrap` erroring without clearing finalizers, allowing `coroutine.close` to still run said finalizers.
- Nothing, native · Added NCG fallbacks for class-related bytecodes.
- Nothing, embedder · Optimized fp64 vector allocation and garbage collection.
- Nothing, fix · Fixed table constant not being recorded when replacing a previous constant, plus constant records not being preserved correctly in nested scopes and between loop iterations. (#3132)
- Nothing, both faster · Constant folding cost model no longer treats Unknown records as constants.
- Nothing, both faster · Constant folding cost model includes cost of an IIFE body.
- Nothing, fix · Fixed a miscompilation in the Inliner with inlined variadic function parameter reads within loops. · A miscompile when an inlined function read a variadic parameter inside a loop. Anvil writes no variadic functions.
- Nothing · Introduced a new attribute, `@noinline`, which prevents both compile-time and runtime function inlining. · `@noinline` keeps a function out of inlining. Anvil wants Luau to inline (decisions.md: local functions at -O2); nothing to write. Roblox 749 lists it ExperimentalStudio.
- Other: 9 in the language file.

### 0.748 · 2026-11-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.748)

- Nothing, fix · Fixed a bug where inlined functions might clobber captured values: ```luau local function test() local f f = function() f = nil end f = (function() return f() end)() -- We need to make sure we get the correct `f` here. return f end ```
- Nothing, native · In NCG, allow loads of immutable data (like constants) to be moved from block-to-block when safe.
- Other: 4 in the language file.

### 0.747 · 2026-11-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.747)

- Nothing, embedder · Add `luau_loadlazy`: This function is the same as `luau_load`, but only the main function is built. Other functions are lazy stubs that are loaded on their first use.
- Nothing, not on Roblox · Do not use removed collapsed phis in BytecodeGraphParser
- Nothing, fix · Fix https://github.com/luau-lang/luau/issues/3082 · Loop unrolling at -O2 turned a `-0` loop start into `+0` (issue #3082). A difference only between levels; Anvil's loops start at whole numbers.
- Nothing · Implement `buffer.readvector*f32` and `buffer.writevector*f32` per https://github.com/luau-lang/rfcs/pull/198 · `buffer.readvectorf32x3` and `writevectorf32x3` put a `Vector3` in a buffer with one call. Off by default in Luau's own build; Roblox's release note 747 marks them Live. Part of brief "Remote values packed into buffers".
- Nothing · Clip all in-progress integer code. See https://github.com/luau-lang/rfcs/pull/269 for details · The 64-bit integer work is removed. Anvil's `int` is a Luau number (decisions.md, game 10), so nothing breaks; pain 7 stays Anvil's to answer.
- Nothing, native · Add support accelerated direct userdata access
- Nothing, native · Add support for frozen metatable cache access
- Nothing, native · Improved runtime rebuild error handling and a loop trip fix
- Nothing, native · Exit sync restore for expected tags
- Nothing, native · Runtime rebuild log and result callbacks
- Nothing, not on Roblox · Lower thresholds before promotion to native code
- Nothing, native · Add a runtime rebuild log and result callbacks to better track VM promotion.
- Nothing, native · Fix register array overflow in LOP_FASTCALL bytecode analysis
- Nothing, native · Perform store forwarding for split stores as well
- Other: 7 in the language file.

### 0.746 · 2026-11-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.746)

- Nothing, fix · Added hash salting for interning string table when `lua_setpointerencodekey` is called to avoid crafted string sets from slowing down string operations
- Nothing, C API · Fixed a crash that could happen in `luau_load` if embedder exposes GC controls to Luau code
- Nothing, not on Roblox · Functions calling `require` directly are no longer considered for runtime inlining because that can change require path resolution
- Nothing, both faster · Runtime recompilation now gathers information on tags and userdata types to specialize the code in arithmetic, field access and namecalls · Native code is rebuilt for the types it actually meets (Roblox release note 747, Pending). Anvil's Luau gets it once it is native (brief "Faster Luau on Roblox").
- Nothing, native · Inlining of memory operands into instructions on x64 is now performed only if there are no conflicting writes
- Other: 7 in the language file, 1 lines of prose, not items.

### 0.745 · 2026-10-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.745)

- **Faster** · `table.create` and `table.clear` are now recognized as fast calls. · `table.create` is now a fast call. Anvil writes `{}` for every new list, even where it knows the size (a list built from a range or from another list's length); `table.create(n)` skips the regrowth. Brief "Faster Luau on Roblox".
- Nothing, not on Roblox · Native code generation can now auto-promote frequently-executed functions to native based on call and loop-iteration counts. · Hot functions promoted to native without `--!native`, if the host opts in. Roblox's flag for it, `FFlagLuauCodegenAutoPromote`, is in no public feed (luau.md, 2026-11-24). Brief "Faster Luau on Roblox" stays needed until Roblox turns it on.
- Nothing, C API · `lua_EmbedderGc` now returns `int`: the embedder returns nonzero while it is still making progress, and the GC repeatedly re-invokes it to reach a fixed point across the VM and embedder heaps. ---------
- Other: 4 in the language file.

### 0.744 · 2026-10-23 · [release](https://github.com/luau-lang/luau/releases/tag/0.744)

- Nothing, native · Fix a bug in DSE(Dead Store Elimination) caused by not invalidating tags when the corresponding load was overwritten
- Nothing, native · Fix an Arm64 crash caused by functions w/ more than 256 constants overflowing the arm64 immediate size.
- Nothing, build · Support Intel Mac libunwind (we just assume you're using libc++)
- Nothing, native · INVOKE_FASTPCALL should be registered as being able to invalidate SafeEnv
- Nothing, fix · Fix a crash found by our fuzzer due to slot allocations.
- Nothing, fix · Handful of correctness fixes to Luau integer and bit32 operations - this affects bit32.lrotate, integer.lrotate, integer.extract/replace.
- Nothing, fix · Fix a bug caused by silently casting a uint8_t to an int8_t in the compiler.
- Nothing, fix · Fixes a bug in FORGLOOP register reservation.
- Other: 3 in the language file, 1 lines of prose, not items.

### 0.743 · 2026-10-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.743)

- Nothing, both faster · `table.find` is faster, especially on small arrays and when the value you're looking for has no `__eq` metamethod
- **Pain** · Locals no longer count toward the 200-local limit after their last use, even within the same block. Some code that used to fail with "out of local registers" now compiles: ```lua local a, b, c = ... local d = a * b + c local e = ... -- if a/b/c are no longer used below, 'e' can take their slot ``` · Eases pain 9: a local stops counting toward the 200 after its last use. Inside a function Anvil's Luau has more room; the top-level spill into `anvil_top` (past 180 names) stays, since top-level names live as long as the module.
- Nothing, fix · At debug level 2, constant locals are no longer kept as extra locals and upvalues. · Constant locals take no slot at debug level 2 (pain 9). Anvil's optimizer already puts constant `let`s in place.
- Other: 4 in the language file.

### 0.742 · 2026-10-09 · [release](https://github.com/luau-lang/luau/releases/tag/0.742)

- Nothing, fix · Mark table as mutable for constant propagation if metamethods are involved.
- Nothing, not on Roblox · Correctly remap `CALLFB` slot instruction targets in `expandJumps`.
- Nothing, fix · Fix LuauCompileMoveElision when current argument target still needs evaluation.
- Nothing, not on Roblox · Fix fuzzer crash where `CALLFB` Protos were stale.
- Nothing, native · NCG: Continue applying possible optimizations when `ConstPropState` hits a limit.
- Nothing, native · NCG: Fix bug in Proto counter logic.
- Nothing, native · NCG: Do not mark lazy restore locations as materialized under a conditional spill block.
- Nothing, native · NCG: Exit sync anti-clobber restores have to be delayed until after the state synchronization is complete.
- Nothing, native · NCG: Do not let buffer offset scale go down to zero.
- Nothing, native · NCG: In exit sync, restore registers in rematerializable locations that can be clobbered.
- **Opens** · Stop gating `coroutine.finally` behind a debug flag. · `coroutine.finally(co, fn)` runs `fn` when a thread ends, fails or is closed. Anvil's threads (`spawn`, `after`) cannot run cleanup when `task.cancel` stops them today (pains 18 and 20). Roblox's release note 742 lists it as Pending; its flags are on in all five public feeds (luau.md). Brief "Thread cleanup".
- Nothing, C API · Allow the Luau finalizer function to only be called once.
- Nothing, C API · Resume protected calls started by error continuations in Luau.
- Nothing, fix · Support cancellation in `lua_pushfinalizerfunction` and fix coroutine.close issues. ---
- On the release page only:
  - Nothing, both faster · `string.gsub` faster for patterns with no special characters (community, #2988)
  - Nothing, build · Copyright year (community, #2446)
  - Nothing, build · Link to the C API in the README (community, #3033)
  - Nothing, build · Fix an IrAssemblyTest assertion on Windows (community, #3040)
- Other: 13 in the language file.

### 0.741 · 2026-10-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.741)

- Nothing, native · Add new tracking logic that allows local registers to be reused after their last use.
- Nothing, native · NCG: Guard against register counter overflow.
- Nothing, native · NCG: Fix a bug in the buffer range checking logic.
- Nothing, not on Roblox · Preserve phi registers in loops during inlining.
- Nothing, not on Roblox · Fix bugs relating to how the bytecode graph models loop instructions' interactions with values.
- Nothing, not on Roblox · Add a representation of feedback slots to the bytecode graph.
- Nothing, C API · Rename `lua_setbuffercage` to `lua_setmemorycage`. ---
- On the release page only:
  - Nothing, fix · Fix the GC allocation rate underflowing when the heap shrinks (community, #2996)
- Other: 5 in the language file.

### 0.740 · 2026-09-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.740)

- Nothing, fix · Fixed an issue where OOMing during table re-hashing or freezing could leave the underlying table in an unexpected state.
- Nothing, CLI · When dumping bytecode, upvalues are now prefixed with `U`
- Nothing, integers · Fixed `integer.idiv(x, y)` not being floored in some configurations, resulting in differing behavior across the interpreter, NCG backends, and constant folding. ---
- On the release page only:
  - Nothing, native · Array iteration fast path in A64 `FORGLOOP` (community, #2683)
  - Nothing, C API · `luaL_sandbox` freezes the vector metatable (community, #2583)
  - Nothing, native · Optional tagged userdata types remapped at load (community, #2699)
  - Nothing, both faster · `string.split` faster (community, #2981)
  - Nothing, native · Fix an x64 register allocator spill on reload (community, #2987)
  - Nothing, build · CMake options for four-wide and double-precision vectors (community, #2622)
  - Nothing, build · Missing direct includes (community, #2687)
  - Nothing, build · CMake with tests off on MSVC (community, #2980)
- Other: 5 in the language file.

### 0.739 · 2026-09-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.739)

- Nothing, both faster · Inline Luau-to-Luau metamethod call path.
- Nothing, both faster · Improve performance of slow paths in Luau VM table get/set.
- Nothing, fix · Fixed integer overflow after table.move causing an OOB access.
- Nothing, both faster · Add a metamethod lookup cache to frozen metatables.
- Other: 5 in the language file, 1 lines of prose, not items.

### 0.738 · 2026-09-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.738)

- Nothing, embedder · Add initial embedder support for isolated heaps.
- Nothing, fix · Fix `luaV_equalval` passing t1's metatable twice for TOBJECT `__eq`. See https://github.com/luau-lang/luau/pull/2727
- Nothing, both faster · Improvement to the Luau SCCP pass
- Nothing, fix · Adjust local debug and type info range after undoEmit
- Nothing · Prototype `coroutine.finally` implementation on the Luau VM side. See https://github.com/luau-lang/rfcs/pull/187 · The first `coroutine.finally`, behind a debug flag; ungated in 0.742 (below).
- Nothing, CLI · Add local names to the Dump_Locals output in the Luau compiler
- Nothing, fix · Fix off-by-one bug in `BytecodeBuilder::expandJumps`
- Nothing, both faster · Unrolling of loops with a trip count of zero should be zero cost
- Nothing, native · Fixed incorrect tag propagation to the entry block. This could cause incorrect optimization. ---------
- Other: 9 in the language file.

### 0.737 · 2026-09-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.737)

- Nothing, fix · Fixed handling of upvalues in `repeat..until` loops with `continue`
- Nothing, fix · Fixed a rare issue where large jump distances were not rejected
- Nothing, both faster · Removed generation of unreachable upvalue close instructions in statement blocks
- Nothing, C API · Fixed an issue with `lua_weakref`/`lua_weakunref` API where new entries could occupy previous collected slots
- Nothing, not on Roblox · Improved removal of dead code blocks
- Nothing, not on Roblox · Fixed handling of userdata namecall instruction
- Nothing, not on Roblox · Improved validation of the produced bytecode
- On the release page only:
  - Nothing, build · .editorconfig (community, #2722)
- Other: 10 in the language file, 1 lines of prose, not items.

### 0.736 · 2026-08-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.736)

- Nothing, not on Roblox · many correctness bug fixes for JIT Bytecode Inliner
- Nothing, both faster · reduced unnecessary move instructions around static function inlining
- Nothing, build · Use the Bitset iterator to iterate through the k-v pairs in DenseHashMap2
- Nothing, build · fixed a memory leak in DenseHash2 and its erase implementation
- Nothing, build · more benchmarks ---------
- Other: 8 in the language file.

### 0.735 · 2026-08-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.735)

- Nothing, C API · Changed the Luau pointer encoding implementation to use SipHash2-4 + a Feistel cipher
- Nothing, build · Added a bunch of benchmarks for the Runtime
- Nothing, both faster · Added new LOP_FASTPCALL instruction: pcall/xpcall overhead should be around two times lower. · `pcall` costs about half as much. Anvil's `try` on a Roblox call is a `pcall`, so it gets this as is.
- Other: 7 in the language file, 1 lines of prose, not items.

### 0.734 · 2026-08-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.734)

- Nothing, C API · Fix missing links in `luaC_enumheap`
- Nothing, native · Luau CodeGen: flow known tag info in and through fallback blocks ---------------------- ---------
- Other: 7 in the language file.

### 0.733 · 2026-08-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.733)

- Nothing, both faster · VM: Made an improvement to `table.move` performance in certain scenarios.
- Nothing, C API · VM: Promote `luaL_[p]callyieldable` to `lua_[p]callyieldable`.
- Nothing, native · NCG: Do buffer write value tag check even when too many arguments are provided. --------------------------------- And, as always, thanks to all our contributors!
- Other: 7 in the language file.

### 0.732 · 2026-07-31 · [release](https://github.com/luau-lang/luau/releases/tag/0.732)

- Nothing, build · Fixups for `DenseHash2`
- Nothing, embedder · Add bytecode version for double-precision vector constants + options fix
- Nothing, C API · Switch Luau C Closure debugname from `const char*` to `TString*`
- Nothing, native · Luau NCG: fixed an issue where linear code blocks generated unreachable code
- Nothing, native · Luau NCG: improved spill restore location hints which should reduce spill slot pressure
- Nothing, native · Luau NCG: improved unnecessary tag check removal optimization
- Nothing, native · Fixed https://github.com/luau-lang/luau/issues/1893 --------------------------------- And, as always, thanks to all our contributors! --------- · A native code lowering bug (issue #1893).
- Other: 6 in the language file.

### 0.731 · 2026-07-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.731)

- Nothing, embedder · Added support for building the Luau VM with double-precision `vector`s rather than single precision. Due to the extra space requirements, these are heap allocated rather than entirely stack allocated.
- Nothing, C API · _Several_ new C APIs that were previously internal have been added to the offcial interface:
- Nothing, C API · `lua_atbreakpoint` - provides code called from a debug hook to check if are at a breakpoint instruction, useful to resume from single step mode
- Nothing, C API · `lua_allocationrate` - determines the allocation rate of the VM in order to pace the GC externally
- Nothing, C API · `LUA_GCISPAUSED` for lua_gc - determine if GC is running, but in a paused state at the moment
- Nothing, C API · `lua_memorydump` - dump heap state to a json file for use with Luau tools
- Nothing, C API · `lua_setpointerencodekey` - setup keys for lua_encodepointer which was not possible with public API despite lua_encodepointer being public
- Nothing, C API · `lua_callhook` - official Luau way to enter the debug hook mode when debugging outside of a debug hook callback
- Nothing, C API · `lua_hascustomexecution` and `lua_incustomexecution` - determine information about a call frame related to NCG or other custom execution plugin
- Nothing, C API · Introduce new APIs for integrating embedder defined objects into how Luau traces the heap for garbage collection.
- Nothing, C API · `lua_unref` now unconditionally returns `LUA_NOREF`, similar to `lua_weakunref`.
- Nothing, both faster · Always attempt to inline immediately invoked lambdas ```luau function test(x) local a, b, c = x + 1, x + 2, x + 3 -- We will always attempt to inline this lambda, even though -- it is normally "too costly" to inline. local r = (function() for i in 0, a do for j in 0, b do if i + j >= c then return 42 end end end return 67 end)() return r + 5 end ``` · Immediately invoked function expressions are always inlined. Anvil writes none (a value that needs statements becomes statements), so nothing changes.
- Nothing, fix · Fixed an instance where the error reported for a stack overflow on a synchronous versus asynchronous path was different. ---------
- Other: 4 in the language file.

### 0.730 · 2026-07-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.730)

- Nothing, fix · Fix math.round on negative zero in SSE 4.1 mode.
- Nothing, C API · Make sure to mark direct access callbacks to cover corner cases.
- Nothing, native · Sink instructions only used by multiple exit sync blocks into them.
- Nothing, native · Fix A64 emitBuiltin in DebugCodegenChaosA64 mode.
- Nothing, native · Add an option to output information about register spill and restore events.
- Nothing, native · Fix the range of registers marked dead in multi-return builtin fastcalls. ---------
- Other: 6 in the language file.

### 0.729 · 2026-07-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.729)

- Nothing, build · Introduced `DenseHash2`; this is based on [LLVM's recent improvements to their _own_ dense hash table implementation, detailed in this blog post](https://maskray.me/blog/2026-06-07-recent-llvm-hash-table-improvements). We hope for this to entirely replace `DenseHash` as, for our workloads, it is as-good or better than `DenseHash`, supports erasing elements, _and_ does not require elements to be default constructible, meaning some uses of `std::unordered_map` can now be `DenseHashMap`.
- Nothing, C API · Fixed a garbage collection issue with `lua_registeruserdatadirectfieldget`, where depending on the GC phase, we may erroneously consider an allocated dispatch table to be unreachable.
- Nothing, native · NCG: When replacing an instruction, we now more consistently attempt to substitute it with a precomputed value. E.g., if we replace an IR instruction with one that has already been computed, we can potentially emit a `STORE` rather than said instruction _and_ an additional `STORE`. ---------
- On the release page only:
  - Nothing, CLI · `luau-compile -t` documented in its help (community, #2455)
  - Nothing, C API · `luaL_checkudatatagged`, `lua_getuserdataname` (community, #2483)
- Other: 9 in the language file.

### 0.728 · 2026-07-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.728)

- Nothing, integers · Fixed rare data corruption when using *mod/*div/*rem family of functions from the `integer` library
- Nothing, build · Fixed test failures in `LUA_VECTOR_SIZE` == 4 mode
- Other: 2 in the language file.

### 0.727 · 2026-06-26 · [release](https://github.com/luau-lang/luau/releases/tag/0.727)

- Nothing, not on Roblox · This release introduces JIT Bytecode-to-Bytecode inliner library. To activate it `Luau::JitInliner::setup` should be called on `lua_State`. To use it in conformance tests or luau CLI `--jit-inliner` flag should be passed. · A JIT bytecode inliner for embedders. Roblox's flag names carry `FFlagLuauJitInliner` and no public feed turns it on (luau.md). Nothing until Roblox runs it.
- Nothing, fix · fixed incorrect reporting of visited bytes for tables
- Nothing, native · DSE hints should only be provided for full tag+value kills
- Nothing, build · Makes Luau::Set pick the null tombstone by default when the key is a pointer type
- Nothing, build · Make DenseHashMap/Set optionally default initializable when the key is a pointer type [afriesen@roblox.com](mailto:afriesen@roblox.com) [hgoldstein@roblox.com](mailto:hgoldstein@roblox.com) [irezvov@roblox.com](mailto:irezvov@roblox.com) [jmcnellis@roblox.com](mailto:jmcnellis@roblox.com) [skanosue@roblox.com](mailto:skanosue@roblox.com) [tschollenberger@roblox.com](mailto:tschollenberger@roblox.com) [vvijay@roblox.com](mailto:vvijay@roblox.com) ---------
- Other: 4 in the language file.

### 0.726 · 2026-06-19 · [release](https://github.com/luau-lang/luau/releases/tag/0.726)

- Nothing, native · General improvements to the Bytecode Graph, including better parsing, serialization, and inlining.
- Other: 7 in the language file, 1 lines of prose, not items.

### 0.725 · 2026-06-12 · [release](https://github.com/luau-lang/luau/releases/tag/0.725)

- Nothing, C API · Luau C API will now auto-reserve required stack slots to reduce API errors, eliminating the need for manual stack management with `lua_checkstack`
- Nothing, C API · Add support for yieldable protected C calls for custom Luau libraries via `luaL_pcallyieldable`
- Nothing, native · NCG: Remove the use of shared execution callback data for register spills
- Nothing, C API · Updates the garbage collector to visit cached tagged userdata metatables, preventing premature collection and making the lua_setuserdatametatable API less error-prone.
- Other: 7 in the language file.

### 0.724 · 2026-06-05 · [release](https://github.com/luau-lang/luau/releases/tag/0.724)

- Nothing, fix · VM: Fix direct userdata access patching already deoptimized instructions
- Nothing, both faster · Compiler: Exploit more opportunities for constant table folding.
- Nothing, both faster · Compiler: Inline table function expressions.
- Nothing, both faster · Bytecode: Implement inlining of calls in bytecode. ---
- Other: 5 in the language file.

### 0.723 · 2026-05-29 · [release](https://github.com/luau-lang/luau/releases/tag/0.723)

- Nothing, CLI · Compiler: Improve dump output for Luau table constants (e.g. when using `luau-compile`).
- Nothing, native · NCG: Record block exit info for all blocks.
- Nothing, native · NCG: Reduce spill pressure by using dead VM register store locations. ---
- Other: 3 in the language file.

### 0.722 · 2026-05-22 · [release](https://github.com/luau-lang/luau/releases/tag/0.722)

- Nothing, native · Introduced a new `CMPPROTO` bytecode instruction to be used with just-in-time bytecode inlining.
- Nothing, native · NCG: Fixed a bug where an optimization pass would cause us to treat a known `nil` value as potentially garbage collected. ---
- Other: 2 in the language file, 1 lines of prose, not items.

### 0.721 · 2026-05-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.721)

- Nothing, both faster · Adjust the FASTCALL3 inlining cost model to line up with other fastcalls.
- Nothing, build · Reduce Luau VM interpreter loop stack pressure in Debug/NoOpt builds
- Nothing, build · Optimize the constant folding pass in the compiler
- Nothing, native · Introduce ExitSync blocks to help avoid synchronizing the VM stack unnecessarily.
- Nothing, native · NCG VM exit sync cannot include register from blocks not in a chain.
- Nothing, native · Add CALLFB instruction and feedback vectors in proto. This will be used to help the runtime know which function calls can be inlined.
- Nothing, native · Handle repeated IrCmd::LOAD_ENV and switch from table RegisterLink information to SSA info.
- Other: 9 in the language file.

### 0.720 · 2026-05-08 · [release](https://github.com/luau-lang/luau/releases/tag/0.720)

- Nothing, both faster · Fixes a discrepancy where string interpolation would sometimes emit a redundant `MOVE` instruction that an equivalent `string.format` call would not, when the target register was already correct. (#2324 from @9382, thanks!)
- Other: 6 in the language file, 1 lines of prose, not items.

### 0.719 · 2026-05-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.719)

- Nothing, embedder · Added `lua_registeruserdatadirectfieldget` API to register fastcall-like handlers for tagged userdata property reads. Without call frame creation and Luau state interaction, simple values can be fetched up to 4x faster.
- Nothing, both faster · Added constant propagation for table fields: ```luau local config = { a = 2, b = 4 } local function foo(x) return x * config.a -- config table is not captured and there is no runtime field lookup end ``` For the optimization to take place, table cannot be directly or indirectly modified. We expect that some of the restrictions will get lifted in the future. · A table that is never changed has its fields read at compile time. Anvil's optimizer already puts constant `let` values in place; a constant struct at the top level now gets the same from Luau.
- Nothing, C API · Fixed an issue with `lua_registeruserdatadirectaccess` API when a `newproxy` object is encountered
- Nothing, integers · Added native lowering for `buffer.readinteger` and `buffer.writeinteger`
- Nothing, native · Added 'nopPadding' code generation option which inserts nop instructions to randomize code layout
- Nothing, integers · Fixed handling of `integer.min/max/clamp` fastcalls which could produce an incorrect result before
- Nothing, native · Fixed buffer read/write operations with constant offsets incorrectly taking a VM assist when last byte is touched
- Nothing, CLI · luau and luau-compile binaries now accept --codegen-cold option to natively compile all functions --- · `--codegen-cold` compiles every function natively, top level too. Brief "Faster Luau on Roblox" can run every case this way to check native gives the same output (hard limit 1).
- Other: 4 in the language file.

### 0.718 · 2026-04-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.718)

- Nothing, integers · NCG integer lowerings for x64 and Arm64 were added by @tommyscholly (HUGE!)
- Nothing, integers · FASTCALL2K support for integers and other integer fastcall fixes
- Nothing, integers · Test coverage for integers was improved
- Nothing, native · BytecodeGraph representation is introduced for coming Bytecode -> Bytecode inliner and optimizer
- Other: 2 in the language file, 1 lines of prose, not items.

### 0.717 · 2026-04-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.717)

- Nothing, integers · Added `FASTCALL` support for `buffer.writeinteger` and `buffer.readinteger` (#2326)
- Nothing, native · NCG: Fixed a bug in which `buffer` writes did not invalidate the heap data of buffers. In practice this did not occur due to this codepath mostly incuring a VM exit, but the bug was visible in the IR output.
- Nothing, native · NCG: Reworked how we track whether IR instructions return values, fixing a class of performance issues (increased register pressure from dead instructions) and potential correctness issues.
- Nothing, native · NCG: Avoid potentially spilling a register _onto_ the frame pointer on ARM, which could cause unwinding crashes or other issues while debugging.
- Nothing, integers · NCG: Fixed a bug in the NCG integer implementation where optimizing a comparison to an integer would cause us to jump to a nonsense position (the arguments given to `JUMP` were erroneous).
- Nothing, native · NCG: Fixed a bug where writes to `userdata` would not invalidate the store cache, meaning we may incorrectly assume a read result has not changed.
- Nothing, native · NCG: Improved how values are passed between function calls on x86, opening up further optimization opportunities by avoiding some register spills. --- ---------
- Other: 1 lines of prose, not items.

### 0.716 · 2026-04-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.716)

- Nothing, both faster · 10-30% performance improvement for Luau userdata property accesses via new property descriptor bytecode caching · Property reads on Roblox's objects 10 to 30% faster; Anvil's Luau and the bar both get it.
- Nothing, fix · Increased precision for `math.noise()`
- Nothing, fix · Fixed a bug where generic `for` loops were incorrectly optimized when the global environment was modified ```luau local env = getfenv(1) env.next = {1, 2, 3} -- This will now disable `LOP_FORGPREP_NEXT` optimization, and run successfully local ok, err = pcall(function() for k, v in next, {} do end end) ```
- Nothing, native · NCG: fixed an issue where certain fast-call sequences with multiple return values could cause incorrect register tracking
- Nothing, native · NCG: improved compiler performance by caching register tags and computing them only when consumed by an instruction
- Nothing, build · Improved `lldb` debugger support by adding visualization for `lua_State`, including a new `set_userdata_type_name` method to configure the debugger for custom `userdata` structures. -------------------------------------- Thank you to all our contributors this week! ---------
- Other: 6 in the language file, 1 lines of prose, not items.

### 0.715 · 2026-04-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.715)

- Nothing, native · NCG: Propagate register tags across block chains.
- Nothing, native · NCG: Fix a bug in how register information was set up when entering a new block.
- Nothing, native · NCG: Fix a bug where register tag information for non-live registers was incorrectly propagated.
- Nothing, native · NCG: Remove duplicate stores of doubles and integers.
- Nothing, native · NCG: Unconditionally provide tags to read/write functions for buffers.
- Nothing, build · Various Makefile, lldb_formatter, and lldb-dap improvements. --- ---------
- Other: 4 in the language file, 1 lines of prose, not items.

### 0.714 · 2026-03-27 · [release](https://github.com/luau-lang/luau/releases/tag/0.714)

- Nothing, fix · Fix `DUPTABLE` constant packing not respecting side-effects.
- Nothing, native · NCG: fix removal of stores that are still needed in VM exits.
- Nothing, native · NCG: fix a bug that caused buffer access ranges to be computed incorrectly.
- Nothing, fix · Fix #2293. · String interpolation stripped `\0` characters (issue #2293).
- Nothing, build · Various `Makefile` improvements.
- Nothing, build · Add lldb providers for `Proto`.
- Nothing, CLI · Add new `--dump-constants` flag to `luau-compile`. ---
- Other: 2 in the language file, 1 lines of prose, not items.

### 0.713 · 2026-03-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.713)

- Nothing, both faster · Table literal "shapes" can now encorporate constant values at bytecode compile time. We store the shape of constant tables if all their keys are constants, which allows slightly faster insertion when building said literals (we can preallocate a table in a particular shape). Now, we can also store constant values, making construction a single bytecode. For example: ```luau -- This snippet ... return { x = 1, y = 2 } ``` ```luau -- ... used to compile to bytecode like ... DUPTABLE R0 2 LOADN R1 1 SETTABLEKS R1 R0 K0 ['x'] LOADN R1 2 SETTABLEKS R1 R0 K1 ['y'] RETURN R0 1 ``` ```luau -- ... and now compiles to something like ... DUPTABLE R0 4 RETURN R0 1 ``` · A table literal whose keys are all constants keeps its shape in the bytecode; Anvil's struct literals have constant keys, so they get it.
- Nothing, not on Roblox · Introduced a `@debugnoinline` attribute behind a debug flag. We do not actively plan to ship this but have added it to help test compiler and runtime optimizations.
- Nothing, native · Fixed a bug where setting a breakpoint in a natively compiled function could crash on ARM64.
- Nothing, native · NCG: The data section of generated code is no longer allocated as executable, preventing a class of potential exploits. ---
- Other: 6 in the language file.

### 0.712 · 2026-03-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.712)

- Nothing, fix · Do not constant-fold strings that are longer than 4096 characters. This helps to avoid pathalogical misoptimizations that could result in the compiling bytecode growing very large.
- Nothing, native · fix constant placement into the CHECK_BUFFER_LEN 'double source' argument ---------
- Other: 3 in the language file.

### 0.711 · 2026-03-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.711)

- Nothing · Adds a collection of new math constants to Luau's `math` library per [luau-lang/rfcs#169](https://github.com/luau-lang/rfcs/pull/169). · New `math` constants. Anvil's optimizer folds numbers itself; nothing to write.
- Nothing, C API · In #2256, adds a state parameter to the `useratom` callback for consistency with other callbacks.
- Nothing, both faster · Improves the compiler's type inference for vector component access, numerical for loops, function return types and singleton type annotations, fixing #2244 #2235 and #2255. · Luau's compiler now reads more types (vector components, numeric loops, return types, singleton annotations) for native code. Bears on brief "Faster Luau on Roblox".
- Nothing, native · Fixes a bug where some operations on x86_64 would produce integers that would take up more than 32-bits when a 32-bit integer is expected. We resolve these issues by properly truncating to 32-bits in these situations.
- Nothing, native · Improves dead store elimination for conditional jumps and fastcalls arguments, improving overall native codegen performance by about 2% on average in benchmarks, with some benchmarks as high as 25%. ---------
- Other: 5 in the language file, 1 lines of prose, not items.

### 0.710 · 2026-02-27 · [release](https://github.com/luau-lang/luau/releases/tag/0.710)

- Nothing, fix · In a fast-call fallback sequence, `GETGLOBAL`/`GETUPVAL` will never use extra registers (Fixes #2248)
- Nothing, CLI · A counter system has been added which is used by native execution to report regular/fallback block execution and VM side exit statistics. When using `--codegen` together with `--counters` in Luau REPL, `callgrind.out` file is written containing the counter data to view in callgrind/cachegrind tools. · `--codegen --counters` reports how often native code falls back to the interpreter. A tool for the speed work (step 12) on Anvil's Luau.
- Nothing, native · Fixed an issue where `setfenv` change could have been ignored, executing fast-paths for longer than is allowed
- Nothing, native · Stability improvements ---
- On the release page only:
  - Nothing, C API · A state parameter for `useratom` (community, #2256)
- Other: 3 in the language file, 1 lines of prose, not items.

### 0.709 · 2026-02-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.709)

- Nothing, fix · Fix a use-after-free in `table.find`.
- Nothing, native · Fix a bug in NCG caused by using an incorrect operand in a buffer length check.
- Nothing, native · NCG now unmaps executable pages when functions are garbage-collected.
- Nothing, native · Provide a native implementation for `math.isnan` --- ---------
- Other: 4 in the language file, 1 lines of prose, not items.

### 0.708 · 2026-02-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.708)

- Nothing, native · Support lowering for `bit32.band`/`bor`/`bxor`/`btest` called with a single argument.
- Nothing, native · Add missing table data invalidations to load-store optimization.
- Nothing, native · Fix missing condition for new dead store optimization.
- Nothing, native · Implement load-store propagation for table nodes and array elements.
- Nothing, build · Various improvements to our lldb formatter under `tools`: better compatibility with older Python versions and support for `TString` and `TValue`. --- ---------
- Other: 6 in the language file.

### 0.707 · 2026-01-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.707)

- Nothing, both faster · Inlining at bytecode compile time now retains information about builtin symbols, so `FASTCALL`s can be emitted when appropriate, such as in: ```luau local function tryWithZero(f, x) return f(x, 0) end return function (n) -- If we inline `tryWithZero`, we'll be able to emit a -- FASTCALL opcode when compiling the now inlined -- `math.max(n, 0)` return tryWithZero(math.max, n) end ```
- Nothing, native · NCG: Fixed a crash resulting from partially eliminated dead store instructions: we would incidentally mark a floating point value as a potential pointer into the heap, which could crash during garbage collection.
- Nothing, native · NCG: Add vectorized instruction support for `min`, `max`, `floor`, `ceil`, and `abs`
- Nothing, native · NCG: Fixed a crash when constant folding a buffer access using an offset outside the representable range of integers.
- Nothing, both faster · Add support for constant folding vector component access at bytecode compile time. ---
- Other: 1 in the language file, 1 lines of prose, not items.

### 0.706 · 2026-01-23 · [release](https://github.com/luau-lang/luau/releases/tag/0.706)

- Nothing, native · Improve vector handling in binary operations
- Nothing, native · Fix missed optimization causing an assertion failure
- Nothing, native · Propagate loads of STORE_VECTOR components produced by UINT_TO_FLOAT
- Nothing, native · Constant-fold new operand of CHECK_BUFFER_LEN
- Nothing, native · For register load-store propagation, use the second operand only for LOAD_FLOAT
- Nothing, native · TValue store cannot be removed when it's partially over-written
- Nothing, native · Rework equality and ordering comparisons to fix issues and be more type aware
- Nothing, native · Migrate Luau NCG IrInst operands representation to SmallVector
- Nothing, build · Fix 64-bit countrz to build on 32 bit Windows.
- Nothing, fix · Remap Luau local debug and type information after performing jump expansion
- Nothing, build · Add support for building Luau as a shared library
- Nothing, both faster · Luau should be able to make fastcalls even if library name is obscured by a local polyfill
- Nothing, C API · https://github.com/luau-lang/luau/pull/2167
- Other: 5 in the language file, 1 lines of prose, not items.

### 0.705 · 2026-01-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.705)

- Nothing, native · Fixes a crash in `getOffsetBase` when the passed in IrOp is not an IrInst.
- Nothing, native · Improves inlining support by passing the argument value as the initializer for the temporary being allocated in cases like anonymous function arguments or referring to upvalues in a function body.
- Nothing, native · Fixes the function end byte offset value, along side a number of other internal values that could lead to incorrect code size values.
- Nothing, native · Adds a more direct implementation of code generation for `vector` equality and inequality that leads to fewer instructions in the IR and a smaller number of produced basic blocks.
- Nothing, native · Adds a more optimized code generation flow for situations where we're indexing a table with keys that have unexpected type tags.
- Nothing, native · Fixes a bug where NCG would sometimes mistakenly optimize away necessary entry tag checks.
- Nothing, native · Introduces a customizable per-VM storage for use from "execution callbacks" system, with NCG as its first consumer for extra spill spaces. This adds 32x 8-byte spill slots on arm64 (on top of existing 22) and 64x 8-byte spill slots on x64 (on top of existing 12*).
- Nothing, both faster · Changes codegen for bit32 operations to use guards, rather than normal control flow, leading to significant (~30%) performance improvements in some benchmarks that heavily leverage these operations.
- Nothing, native · Adds a combined instruction `UINT_TO_FLOAT` to replace instances where we needed to emit `UINT_TO_NUM` and `NUM_TO_FLOAT` paired up. This leads to some very modest performance improvements.
- Nothing, fix · We previously added constant string constant folding with the results stored in AST allocator. This release also moves interpolation formatting strings to AST allocator to resolve #1965.
- Nothing, build · #2069 adds support for using `os.clock` in Emscripten build targets, like the [Luau Playground](https://play.luau.org).
- Nothing, C API · #2054 fixes a bugged comparison in `api_update_top` that would cause an unnecessary runtime error if the API was used in a way that should be a noop.
- On the release page only:
  - Nothing, build · Bigger stack for Luau.CLI.Test in MSVC Debug (community, #1976)
- Other: 12 in the language file, 1 lines of prose, not items.

### 0.704 · 2026-01-09 · [release](https://github.com/luau-lang/luau/releases/tag/0.704)

- Nothing, native · `vector` library operations are now performed with 32-bit floating-point precision, matching the results of the interpreter and improving performance by skipping unnecessary 32-bit to 64-bit conversions · Before 0.704 native and interpreted vector arithmetic could give different results (hard limit 1). Anvil's tests run on 0.750, past it.
- Nothing, both faster · 2-argument `vector.create` constructor will now use native lowering instead of calling out to a slower C++ fastcall function
- Nothing, both faster · Added native support for vector flooring division operator `//` instead of calling out to a slower C++ VM utility function
- Nothing, both faster · Identical calls to the math library (`math.cos`, `math.sin` and many others) are now eliminated
- Nothing, both faster · A larger set of identical operations on vector values are now eliminated
- Nothing, both faster · Buffer length checks are now merged together when possible ```luau -- only one range check return buffer.readf64(b, i) * buffer.readf64(b, i + 8) * buffer.readf64(b, i + 16) -- when stride multiplier is used, it still produces only a single range check return buffer.readf64(b, i * 8) * buffer.readf64(b, (i + 1) * 8) * buffer.readf64(b, (i + 2) * 8) ``` · Reads from one buffer close together share one range check; brief "Remote values packed into buffers" gets it by reading fields in order.
- Nothing, native · Fixed missing constant fold of `TRUNCATE_UINT` which could cause a lowering failure under 'LuauCodegenNumIntFolds2' flag
- Other: 10 in the language file, 1 lines of prose, not items.

### 0.703 · 2025-12-12 · [release](https://github.com/luau-lang/luau/releases/tag/0.703)

- Nothing, native · We now internally encode true float registers, as opposed to treating all floats as doubles (as Luau does). This allows us to skip conversions to and from a double when lowering operations on floats. Additionally, we've added several optimizations for converting in between different kinds of numbers (32-bit integers, 32-bit unsigned integers, floats, doubles, etc.). Consequently, an important notice for users of `CodeGen::HostIrHooks`: we are updating the behavior of `LOAD_FLOAT`, `DOT_VEC`, `EXTRACT_VEC`, `BUFFER_READF32`, `BUFFER_WRITEF32`, and `STORE_VECTOR` to produce or consume single floating-point number instead of a double. When `FFlag::LuauCodegenSplitFloat` is enabled, `FLOAT_TO_NUM` and `NUM_TO_FLOAT` have to be used for explicit conversions.
- Nothing, native · Double the amount of registers that are spilt for ints and floats on x64. This fixes NCG failing to compile snippets that end up generating many transient numbers. Fixes #1468.
- Nothing, native · Fix a bug where NCG might improperly claim a stored value (and its tag) can be elided after a GC check.
- Nothing, native · NCG now optimizes buffer and userdata loads that can be computed from previous stores (e.g. if you write `42` to the nth byte in a buffer and then immediately read said byte).
- Nothing, native · NCG will now try to remove unused temporary userdata allocations
- Nothing, native · Fix a bug where NCG might claim a spilt register has been restored but not actually do so, causing a garbage read from a register.
- Nothing, native · NCG now optimizes upvalue loads and stores.
- Nothing, native · NCG now optimizes `and` and `or` without generating basic blocks, allowing more optimizations to occur.
- Nothing, native · Fix a bug where NCG on arm64, restoring spilling registers may require using an (already occupied) temporary register.
- **Faster** · Runtime type checks internal to a function that are redundant with type checks added through annotations are now elided. · Native code drops its own type checks where a parameter's annotation already checked the type. Anvil knows every type and writes none. Brief "Faster Luau on Roblox".
- Nothing, both faster · NCG had an off-by-one bug where loop step detection was not kicking in for non-constant end ranges in for-in loops: `i = 1,10` would be optimized and `i = 1,#t` would not be.
- Other: 14 in the language file.

### 0.702 · 2025-12-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.702)

- Nothing, both faster · Reevaluate the inlining cost model using constant function arguments.
- Nothing, both faster · Constant-fold `string.char` and `string.sub`.
- Nothing, native · Fix a perfermance regression that could happen when running out of registers.
- Nothing, native · 32-bit integer addition and subtraction using bit32 library can be performed by integer instructions without extra double conversions · `bit32` sums wrap at 32 bits; Anvil's ints are Luau numbers, so this does not apply to them.
- Other: 10 in the language file, 1 lines of prose, not items.

### 0.701 · 2025-11-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.701)

- Nothing, build · Fixed building fuzzers using make
- Nothing, embedder · Fixed serialization of userdata type mappings from `userdataTypes` compiler option which caused a crash on bytecode load
- Nothing, both faster · Added load-store optimizations for loading components of a vector in Native Code Generation (NCG). This should reduce the need to place repeatedly accessed vector components in locals and improve vector component shuffling · Native code keeps a vector's components in registers, so Anvil's shared reads of `.X` into locals (share.rs) matter less in native code; they still help the interpreter.
- Nothing, native · NCG will exit to VM earlier when unsafe environment is detected, reducing work it has to throw away
- Nothing, native · NCG will now optimize better across interrupt callback invocations; interrupts are to observe state and error/yield, general modification of VM state is not allowed in it
- Other: 5 in the language file, 1 lines of prose, not items.

### 0.700 · 2025-11-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.700)

- Other: 15 in the language file.

### 0.699 · 2025-11-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.699)

- Nothing, C API · Introduced `lua_rawgetptagged` and `lua_rawsetptagged`, as well as Lua 5.2+ compatibility macros `lua_rawgetp` and `lua_rawsetp`, to be able to perform lookups into tables using tagged or untagged `lightuserdata` without additional calls and stack manipulation. This enables a more efficient lookup way for `lightuserdata` keys similar to how `lua_rawgetfield` and `lua_rawgeti` avoid extra operations for their corresponding types. --- ---------
- Other: 6 in the language file.

### 0.698 · 2025-10-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.698)

- Other: 14 in the language file.

### 0.697 · 2025-10-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.697)

- Other: 4 in the language file, 1 lines of prose, not items.

### 0.696 · 2025-10-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.696)

- Nothing, native · Do not replace known constant value with a load propagation in STORE_TVALUE ---------
- Other: 7 in the language file, 1 lines of prose, not items.

### 0.695 · 2025-10-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.695)

- Nothing, native · Fix a bug with the argument ordering for the `vblendvps` and `vblendvpd` instructions in our Native Code Generation IR that led to `vector.lerp` having the wrong argument order in some situations when using NCG. `vector.lerp` should now behave correctly under NCG.
- Nothing, native · Remove an incorrect debug assertion in Native Code Generation's register allocation implementation for A64 assembly (i.e. for ARM's 64-bit architecture). --- ---------
- Other: 1 lines of prose, not items.

### 0.694 · 2025-10-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.694)

- Nothing, native · Fixed an assertion in native code generation in a sequence of `nil` and `boolean` stores to a local
- Nothing, native · Fixed incorrect lowering in rare cases when LuauCodegenDirectCompare was enabled
- Other: 7 in the language file, 1 lines of prose, not items.

### 0.693 · 2025-09-26 · [release](https://github.com/luau-lang/luau/releases/tag/0.693)

- Nothing, fix · Implement "stackless" `pcall` / `xpcall` in yieldable contexts: this lets recursive calls to `pcall` nest further, erroring at the Luau call stack limit (20000 calls as of this writing) rather than the C call stack limit (200 calls as of this writing) --- --------- · A recursion through `pcall` stops at 20,000 calls instead of 200. Anvil's `try` on a Roblox call is a `pcall`; nothing to change.
- Other: 9 in the language file.

### 0.692 · 2025-09-19 · [release](https://github.com/luau-lang/luau/releases/tag/0.692)

- On the release page only:
  - Nothing, both faster · Interpolated strings constant-folded
  - Nothing, fix · Fix an empty string from constant folding
  - Nothing, C API · Helper macros in Bytecode.h
  - Nothing, native · Branchless `==` and `~=` in native code
- Other: 8 in the language file.

### 0.691 · 2025-09-12 · [release](https://github.com/luau-lang/luau/releases/tag/0.691)

- Nothing, build · Fix gcc compile error
- Nothing, native · Unwind info has support on Android
- Nothing, native · Introduced a separate ctypeof function which does not constant-fold for vector arguments.
- Nothing, both faster · We now perform string concatenation at compile time if possible (there is a known issue with the optimization that we will address next week) · Luau folds constant string joins now; Anvil's optimizer already folds them before Luau sees them.
- Nothing, native · Make vector.lerp and math.lerp more efficient with FMA
- Nothing, native · Record STORE_SPLIT_TVALUE as a potential restore operation to reduce number of spills to stack
- Nothing, native · When native execution is disabled, we now mark the call frame as not executing natively, making resumption safer --- ---------
- Other: 8 in the language file.

### 0.690 · 2025-09-05 · [release](https://github.com/luau-lang/luau/releases/tag/0.690)

- Nothing, native · Lowering to arm64 for some local heavy functions will now succeed whereas prior they failed due to running out of registers for live values. ---
- Other: 9 in the language file.

### 0.689 · 2025-08-29 · [release](https://github.com/luau-lang/luau/releases/tag/0.689)

- Nothing, fix · Fixed the `xpcall` continuation to handle errors handling the same way as main execution path.
- Nothing, build · The fuzzer now enables all Luau flags..
- Nothing, build · The fuzzer will now add attributes and create table literal expressions.
- Nothing, native · Implement native codegen lowering for `vector.lerp`
- Other: 9 in the language file.

### 0.688 · 2025-08-22 · [release](https://github.com/luau-lang/luau/releases/tag/0.688)

- On the release page only:
  - Nothing · `vector.lerp` as a fast call · `Vector3:Lerp` has this twin; brief "Faster Luau on Roblox".
  - Nothing, native · `CMP_INT` in native code for `bit32.btest`
- Other: 8 in the language file.

### 0.687 · 2025-08-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.687)

- Nothing, C API · `lua_cpcall` C API function has been restored both for compatibility with Lua 5.1 and as a safe way to enter protected call environment to work with Luau C API functions that may error Instead of ``` if (!lua_checkstack(L, 2)) return -1; lua_pushcfunction(L, test, nullptr); lua_pushlightuserdata(L, context); int status = lua_pcall(L, 1, 0, 0); ``` you can simply do ``` int status = lua_cpcall(L, test, context); ```
- Other: 8 in the language file, 1 lines of prose, not items.

### 0.686 · 2025-08-08 · [release](https://github.com/luau-lang/luau/releases/tag/0.686)

- Nothing, native · Fixes REX encoding of extended byte registers for the x86 assembly code generation.
- Nothing, fix · Fixes for table shape constant data encoding ---
- Other: 11 in the language file, 1 lines of prose, not items.

### 0.685 · 2025-08-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.685)

- On the release page only:
  - Nothing, build · Documentation for `FORGPREP_INEXT` and `FORGPREP_NEXT` (community, #1933)
- Other: 8 in the language file.

### 0.684 · 2025-07-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.684)

- Nothing, C API · Luau heap dump correctly reports the size of a string, now including overhead for the string type
- Nothing, fix · Prevent yields from Luau `xpcall` error handling function.
- Other: 5 in the language file.

### 0.683 · 2025-07-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.683)

- Other: 6 in the language file.

### 0.682 · 2025-07-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.682)

- Nothing, native · Fixed native compilation lowering of the new global lookup instruction, which caused code generation to fail with an error or to evaluate incorrect results. Issue affected 678-681 releases when all flags were enabled. ---
- Other: 4 in the language file.

### 0.681 · 2025-07-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.681)

- Nothing, native · Fix a bug where Codegen could sometimes try to execute a non-executable page --- ---------
- Other: 8 in the language file, 1 lines of prose, not items.

### 0.680 · 2025-06-27 · [release](https://github.com/luau-lang/luau/releases/tag/0.680)

- Other: 8 in the language file.

### 0.679 · 2025-06-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.679)

- Nothing, both faster · Include constant-folding information in Luau cost model for inlining and loop unrolling / ~1% improvement in compile times
- Other: 7 in the language file.

### 0.678 · 2025-06-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.678)

- Nothing, native · Specialized Luau Codegen instruction for fetching an import. As a reminder, an import is an expression like `global.thing` and covers stuff like libraries without fastcalls `coroutine.resume`) and atomic extern libraries.
- Other: 8 in the language file, 1 lines of prose, not items.

### 0.677 · 2025-06-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.677)

- Nothing, fix · Garbage collection will no longer run out of memory itself, which could have happened when resizing arrays to a smaller size
- Other: 7 in the language file, 1 lines of prose, not items.

### 0.676 · 2025-05-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.676)

- Nothing, build · `clang-format`ed new code. Keep your code tidy!
- Nothing, build · Disable some Luau tests that are broken currently.
- Nothing, C API · Make sure `lua_unref` doesn't accept refs which did not exist in the table. --- ---------
- Other: 5 in the language file.

### 0.675 · 2025-05-22 · [release](https://github.com/luau-lang/luau/releases/tag/0.675)

- Nothing, native · Dynamically disable native execution for functions that incur a slowdown (relative to bytecode execution). · Native code that runs slower than the interpreter is switched off for that function. Marking more functions native costs less than it did. Bears on brief "Faster Luau on Roblox".
- Nothing, C API · Improve names for `thread`/`closure`/`proto` in the Luau heap dump. --- ---------
- Other: 9 in the language file.

### 0.674 · 2025-05-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.674)

- Nothing, C API · Avoid throwing an exception from `luau_load` if we run out of memory.
- Nothing, C API · Fix some instances of Luau C API functions reading invalid debug information (generally when the first or last instruction of a block was being inspected). Fixes #1369.
- Nothing, fix · Avoid potential signed integer overflow when doing bounds checks on tables.
- Nothing, C API · Support 16 byte aligned userdata objects when system allocation alignment is also 16 bytes.
- Other: 13 in the language file.

### 0.673 · 2025-05-09 · [release](https://github.com/luau-lang/luau/releases/tag/0.673)

- Nothing, build · Remove a `static_assert` that prevented Luau from building on 32-bit targets.
- Other: 9 in the language file.

### 0.672 · 2025-05-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.672)

- Other: 15 in the language file, 1 lines of prose, not items.

### 0.671 · 2025-04-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.671)

- Nothing, C API · Support yieldable Luau C functions calling other functions
- Other: 12 in the language file.

### 0.670 · 2025-04-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.670)

- Nothing, native · Fix an assertion caused by failing to allocate native code pages.
- On the release page only:
  - Nothing, build · Arch Linux install instructions (community, #1774)
  - Nothing, CLI · The CLI no longer stores file extensions in chunk names (community, #1772)
- Other: 13 in the language file.

### 0.669 · 2025-04-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.669)

- Nothing, build · We updated Luau's license year to 2025!
- Other: 10 in the language file.

### 0.668 · 2025-04-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.668)

- Nothing, build · Bump minimum supported CMake version to 3.10 since GitHub is phasing out the currently supported minimum version 3.0, released 11 years ago.
- Nothing, build · Fix compilation when `HARDSTACKTESTS` is enabled.
- Other: 11 in the language file.

### 0.667 · 2025-03-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.667)

- Other: 18 in the language file.

### 0.666 · 2025-03-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.666)

- Nothing, build · #1720 (thank you!)
- Other: 10 in the language file, 1 lines of prose, not items.

### 0.665 · 2025-03-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.665)

- Nothing, C API · This release fixes #1710: `lua_setuserdatametatable` is being changed so that it _only_ operates on the top of the stack: the `idx` parameter is being removed. Prior to this, `lua_setuserdatametable` would set the metatable of the value in the stack at `idx`, but _always_ pop the top of the stack. The old behavior is available in this release as `lua_setuserdatametatable_DEPRECATED`.
- Other: 9 in the language file.

### 0.664 · 2025-03-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.664)

- Other: 11 in the language file.

### 0.663 · 2025-02-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.663)

- Other: 12 in the language file, 1 lines of prose, not items.

### 0.662 · 2025-02-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.662)

- Nothing, build · Fixed rare misaligned memory access in Compiler/Typechecker on 32 bit platforms (Closes #1572)
- Other: 12 in the language file.

### 0.661 · 2025-02-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.661)

- Nothing, C API · Fix a stack overflow caused by `luaL_checkstack` consuming stack space even if the function fails to reserve memory.
- Nothing, fix · Using '%c' with a 0 value in Luau string.format will append a '\0'. Resolves https://github.com/luau-lang/luau/issues/1650
- Other: 10 in the language file.

### 0.660 · 2025-02-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.660)

- Nothing, build · Fix compilation error in Luau buffer bit operations for big-endian machines.
- Other: 8 in the language file, 1 lines of prose, not items.

### 0.659 · 2025-01-31 · [release](https://github.com/luau-lang/luau/releases/tag/0.659)

- Nothing, C API · a03c92095f6 #unflagged CLI-141149 Added lua_clonetable (#97902) d66c43f36aa #flagged CLI-140903: Do not crash on duplicate keys in table literals (#97833) 8a2687f1690 #nonprod Luau: fix a test configuration issue breaking OSS CI. (#97878) 7add6d9dde9 #nojira CI-debugger revert #unflagged CLI-132461 Luau: refactor subtyping to also include the generic mapping it came up with. (#97872) 0c731fd3cc4 #flag-removal Clip `LuauNewSolverVisitErrorExprLvalues` (#96942) 2fe783b9615 #unflagged CLI-132461 Luau: refactor subtyping to also include the generic mapping it came up with. (#97803) 0cc41a0afae #unflagged CLI-141053 Luau buffer readbits/writebits implementation for big endian machines (#97826) ae50bf04f99 #nonprod CLI-140027 Simplify require-by-string path resolution, fix bug when running CLI tools on unprefixed path (#97468) 77004599a6f #flag-removal Cleanup Luau VM and Compiler flags (#97799) 86777e269dd #flag-removal Remove LuauUserTypeFunPrintToError, LuauUserTypeFunNoExtraConstraint, LuauUserTypeFunUpdateAllEnvs, LuauUserTypeFunThreadBuffer and LuauUserTypeFunExportedAndLocal (#97624) 349b133fdc4 #nojira CI-debugger revert #unflagged CLI-132461 Luau: refactor subtyping to also include the generic mapping it came up with. (#97759) 2e820646ffa #flagged CLI-139615: Treat user defined type functions as opaque in eqSatSimplify (#96897) c0845205e37 #flag-removal CLI-140688 Clean up `FFlagLuauIntersectNormalsNeedsToTrackResourceLimits` as `true`. (#97719) 3e07876a043 #flagged CLI-140571: Track interior free table types generated during constraint solving (#97498) 199b558dc36 #unflagged CLI-132461 Luau: refactor subtyping to also include the generic mapping it came up with. (#95646) fd9255f62d3 #nonprod CLI-140762 unittest for fragment ac crash (#97669) e9c710e017f #flag-removal FFlagLuauStoreCommentsForDefinitionFiles (#93359) b184b940d55 CLI-140702 #unflagged Fix most clang-tidy warnings in TypeChecker2 (#97604) 1fc857f1bb3 CLI-140489 #unflagged Fix a potential hash collision bug in StringCache. (#97539) 58f62f900a2 #nonprod Some new unit testing macros for Luau tests. (#97336) ab43a354b25 #flag-removal Remove LuauVectorMetatable and LuauVectorDefinitionsExtra (#97528) c4c28694390 #flagged CLI-140485 Do not retain the Def/RefinementKey arenas when retainFullTypeGraphs is false (#97422)

### 0.658 · 2025-01-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.658)

- Nothing · Allow 2-argument vector.create in Luau. · Two-value `vector.create`; Anvil's `Vector3` always has three.
- Nothing, C API · Add lua_tolstringatom C API which returns the string length (whether or not the atom exists) and which extends the existing lua_tostringatom function the same way lua_tolstring/lua_tostring do.
- Other: 8 in the language file.

### 0.657 · 2025-01-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.657)

- Other: 6 in the language file.

### 0.656 · 2025-01-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.656)

- Nothing, build · All code has been re-formatted by `clang-format`; this is not mechanically enforced, so Luau may go out-of-sync over the course of the year.
- Nothing, native · Add a limit to how many Luau codegen slot nodes addresses can be in use at the same time (fixes #1605, fixes #1558).
- Nothing, both faster · Added constant folding for vector arithmetic (fixes #1553).
- Nothing · Added support for `buffer.readbits` and `buffer.writebits` (see: https://github.com/luau-lang/rfcs/pull/18). --- · `buffer.readbits` and `writebits` pack flags and small whole numbers into bits. Part of brief "Remote values packed into buffers".
- On the release page only:
  - Nothing, build · Ast no longer depends on CLI.Lib (#1571)
  - Nothing, build · CLI split into include and src (#1573)
  - Nothing · `math.lerp` (#1608) · Anvil's Luau reaches the `math` library already; an Anvil form for it would write this call.
- Other: 4 in the language file.

### 0.655 · 2024-12-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.655)

- Nothing, embedder · Support disabling specific built-in functions from being fast-called or constant-evaluated (Closes #1538)
- Nothing, embedder · New compiler option `disabledBuiltins` accepts a list of library function names like "tonumber" or "math.cos"
- Nothing, both faster · Added constant folding for vector arithmetic
- Nothing, both faster · Added constant propagation and type inference for vector globals (Fixes #1511)
- Nothing, embedder · New compiler option `librariesWithKnownMembers` accepts a list of libraries for members of which a request for constant value and/or type will be made
- Nothing, embedder · `libraryMemberTypeCb` callback is called to get the type of a global, return one of the `LuauBytecodeType` values. 'boolean', 'number', 'string' and 'vector' type are supported.
- Nothing, embedder · `libraryMemberConstantCb` callback is called to setup the constant value of a global. To set a value, C API `luau_set_compile_constant_*` or C++ API `setCompileConstant*` functions should be used. --- ---------
- Other: 8 in the language file.

### 0.654 · 2024-12-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.654)

- Nothing, native · Luau: support dead store elimination for STORE_VECTOR instruction
- Nothing, embedder · Provide properties and a metatable for Luau built-in vector type
- Other: 8 in the language file.

### 0.653 · 2024-11-22 · [release](https://github.com/luau-lang/luau/releases/tag/0.653)

- Nothing, both faster · Optimized the vector dot product by up to 24%
- Nothing, embedder · Allow for x/y/z/X/Y/Z vector field access by registering a `vector` metatable with an `__index` method
- Nothing, both faster · Optimized `k*n` and `k+n` when types are known
- Other: 4 in the language file.

### 0.652 · 2024-11-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.652)

- On the release page only:
  - Nothing, native · Dot product lowering with its own IR instruction (#1512)
  - Nothing, build · Fix the mesh-normal-vector benchmark (#1514)
- Other: 7 in the language file.

### 0.651 · 2024-11-08 · [release](https://github.com/luau-lang/luau/releases/tag/0.651)

- On the release page only:
  - Nothing, build · Old site URLs replaced (community, #1505)
- Other: 10 in the language file.

### 0.650 · 2024-11-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.650)

- **Faster** · New `vector` library! See https://rfcs.luau.org/vector-library.html for details · The `vector` library. Roblox's release note 650 says it is about 10% faster than `Vector3` methods. Anvil writes only `Magnitude` and `Unit` with it (decisions.md 2026-12-14); `Dot`, `Cross`, `Lerp`, `Floor`, `Ceil`, `Abs`, `Min`, `Max` and `Angle` have twins too. Brief "Faster Luau on Roblox".
- Nothing, build · Replace the use of non-portable `strnlen` with `memchr`. `strnlen` is not part of any C or C++ standard.
- Nothing, C API · Introduce `lua_newuserdatataggedwithmetatable` for faster tagged userdata creation of userdata with metatables registered with `lua_setuserdatametatable` Old Solver
- Other: 6 in the language file.

### 0.649 · 2024-10-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.649)

- On the release page only:
  - Nothing, fix · The VM checks the coroutine stack size before resuming
- Other: 8 in the language file.

### 0.648 · 2024-10-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.648)

- Nothing · Added `math.map` function to the standard library, based on https://rfcs.luau-lang.org/function-math-map.html · `math.map`. Anvil's Luau reaches Luau's `math` library already (`math.random`); nothing new to write.
- Other: 4 in the language file.

### 0.647 · 2024-10-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.647)

- Nothing, C API · Track VM allocations for telemetry --- ---------
- Other: 6 in the language file.

### 0.646 · 2024-10-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.646)

- Other: 10 in the language file.

### 0.645 · 2024-09-27 · [release](https://github.com/luau-lang/luau/releases/tag/0.645)

- Nothing, build · Fix a compilation error on Ubuntu (fixes #1437) ---
- Other: 7 in the language file, 1 lines of prose, not items.

### 0.644 · 2024-09-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.644)

- Other: 7 in the language file, 1 lines of prose, not items.

### 0.643 · 2024-09-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.643)

- Nothing, build · Fixed running Luau conformance tests in LUA_VECTOR_SIZE == 4 configuration
- On the release page only:
  - Nothing, build · Default "out" folder for CMake in Visual Studio (community, #1394)
- Other: 6 in the language file.

### 0.642 · 2024-09-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.642)

- Other: 1 in the language file.

### 0.641 · 2024-08-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.641)

- Other: 6 in the language file, 1 lines of prose, not items.

### 0.640 · 2024-08-23 · [release](https://github.com/luau-lang/luau/releases/tag/0.640)

- Nothing, native · Fixed codegen issue on arm, where number->vector cast could corrupt that number value for the next time it's read
- Other: 5 in the language file.

### 0.639 · 2024-08-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.639)

- Nothing, C API · Fix a bug in lua_resume where too many values might be removed from stack when resume throws an error --- ---------
- Other: 4 in the language file.

### 0.638 · 2024-08-09 · [release](https://github.com/luau-lang/luau/releases/tag/0.638)

- Other: 5 in the language file.

### 0.637 · 2024-08-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.637)

- Nothing, build · Code refactoring with a new clang-format
- Other: 6 in the language file.

### 0.636 · 2024-07-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.636)

- Nothing, fix · Restored global metatable lookup for `typeof` on lightuserdata to fix unintentional API change (Fixes #1335) ---
- Other: 5 in the language file.

### 0.635 · 2024-07-19 · [release](https://github.com/luau-lang/luau/releases/tag/0.635)

- Other: 7 in the language file.

### 0.634 · 2024-07-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.634)

- Other: 7 in the language file.

### 0.633 · 2024-07-08 · [release](https://github.com/luau-lang/luau/releases/tag/0.633)

- Other: 7 in the language file.

### 0.632 · 2024-06-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.632)

- Nothing, native · Add additional codegen specialization for `math.sign`
- Nothing, native · Cleaned up a large number of outstanding fflags in the code.
- Other: 9 in the language file.

### 0.631 · 2024-06-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.631)

- Nothing, both faster · Added support for a specialized 3-argument fast-call instruction to improve performance of `vector` constructor, `buffer` writes and a few `bit32` methods --- · `FASTCALL3`: `vector.create`, `buffer` writes and some `bit32` calls with three values are faster; Anvil's `Vector3(x, y, z)` gets it as is.
- Other: 5 in the language file.

### 0.630 · 2024-06-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.630)

- Nothing, build · A bug in exception handling in GCC(11/12/13) on MacOS prevents our test suite from running.
- **Faster** · With this change, expressions such as `local x = @native function(x) return x+1 end` and `f(@native function(x) return x+1 end)` are now valid. · `@native` on a function expression too. Brief "Faster Luau on Roblox".
- **Faster** · Added support for `@native` attribute - we can now force native compilation of individual functions if the `@native` attribute is specified before the `function` keyword (works for lambdas too). · `@native` makes one function native, not the whole module. Anvil could mark only its hot functions (each `step`, a remote's body, a loop over a list of structs), which keeps the rest of the module small. Brief "Faster Luau on Roblox".
- Nothing, fix · Updated description of Garbage Collector invariant ---
- Other: 7 in the language file.

### 0.629 · 2024-06-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.629)

- Nothing, C API · Added `lua_setuserdatametatable` and `lua_getuserdatametatable` C API methods for a faster userdata metatable fetch compared to `luaL_getmetatable`. Note that metatable reference has to still be pinned in memory!
- Nothing, embedder · Add IR lowering hooks for custom host userdata types
- Nothing, embedder · Add IR to create new tagged userdata objects
- Nothing, native · Remove outdated NativeState ---
- On the release page only:
  - Nothing, build · Fix a comment in lgc.h (#1288)
  - Nothing, build · Conformance tests follow the array invariant (#1289)
- Other: 5 in the language file.

### 0.628 · 2024-05-31 · [release](https://github.com/luau-lang/luau/releases/tag/0.628)

- Nothing, fix · Remove a case of unsound `table.move` optimization
- Nothing, CLI · Add Luau stack slot reservations that were missing in REPL (fixes
- Nothing, native · Fix an optimization that splits TValue store only when its value and its tag are compatible
- Nothing, embedder · Implement a system to plug additional type information for custom host userdata types ---
- Other: 7 in the language file.

### 0.627 · 2024-05-26 · [release](https://github.com/luau-lang/luau/releases/tag/0.627)

- Nothing, fix · Removed new `table.move` optimization because of correctness problems.
- Nothing, native · Use templated `luaV_doarith` to speedup vector operation fallbacks.
- Nothing, native · Various small changes to better support arm64 on Windows.
- Other: 5 in the language file.

### 0.626 · 2024-05-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.626)

- Other: 4 in the language file.

### 0.625 · 2024-05-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.625)

- Nothing, build · Fix warning issued when Cmake version is too low (contributed by OSS community)
- Nothing, native · Fix incorrect assertion check in loadBytecodeTypeInfo ---
- Other: 5 in the language file.

### 0.624 · 2024-05-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.624)

- Nothing, both faster · Optimize table.maxn. This function is now 5-14x faster
- Nothing, fix · Reserve Luau stack space for error message.
- Nothing, native · Type propagation and temporary register type hints
- Nothing, native · Direct vector property access should only happen for names of right length
- Nothing, native · BytecodeAnalysis will only predict that some of the vector value fields are numbers ---
- On the release page only:
  - Nothing, native · Fix a typo in the x64 (dis)assembler (#1238)
  - Nothing, build · Benchmarks for native code with type information (#1244)
- Other: 3 in the language file.

### 0.623 · 2024-04-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.623)

- Nothing, native · Improve register type info lookup by program counter.
- Nothing, native · Generate type information for locals and upvalues ---
- Other: 9 in the language file.

### 0.622 · 2024-04-19 · [release](https://github.com/luau-lang/luau/releases/tag/0.622)

- Nothing, fix · Refactor `luaM_getnextgcopage` to `luaM_getnextpage` (generally removing `gco` prefix where appropriate).
- Nothing, both faster · Optimize `table.move` between tables for large ranges of elements.
- Nothing, build · Reformat a bunch of code automatically using `clang-format`.
- Nothing, native · Improve translation for userdata key get/set and userdata/vector namecall.
- Nothing, native · Provide `[top level]` and `[anonymous]` as function names to `FunctionStats` as appropriate when no function name is available.
- Nothing, native · Disable unwind support on Android platforms since it is unsupported. * ---
- Other: 13 in the language file.

### 0.621 · 2024-04-12 · [release](https://github.com/luau-lang/luau/releases/tag/0.621)

- Nothing, embedder · Added support for shared code generation between multiple Luau VM instances
- Nothing, native · Fixed issue in load-store propagation and new tagged LOAD_TVALUE instructions
- Nothing, native · Fixed issues with partial register dead store elimination causing failures in GC assists ---
- Other: 9 in the language file.

### 0.620 · 2024-03-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.620)

- Nothing, native · Work on the Native Code Generation(NCG) allocator continues ---
- Other: 5 in the language file.

### 0.619 · 2024-03-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.619)

- Nothing, native · Fixed `IrCmd::CHECK_TRUTHY` lowering in a specific case
- Nothing, native · Detailed compilation errors are now supported
- Nothing, native · More work on the new allocator ---
- Other: 6 in the language file.

### 0.618 · 2024-03-22 · [release](https://github.com/luau-lang/luau/releases/tag/0.618)

- Nothing, C API · Values after a 'continue' statement should not be accessible by debugger in the 'until' condition
- Nothing, native · Initial steps toward a shared code allocator ---
- Other: 2 in the language file.

### 0.617 · 2024-03-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.617)

- Nothing, fix · Fix a case where the stack wasn't completely cleaned up where `debug.info` errored when passed `"f"` option and a thread.
- Nothing, fix · Fix a case of uninitialized field in `luaF_newproto`.
- Nothing, native · Fix dead store optimization issues caused by partial stores. ---
- Other: 8 in the language file.

### 0.616 · 2024-03-08 · [release](https://github.com/luau-lang/luau/releases/tag/0.616)

- Nothing, both faster · Add a compiler hint to improve Luau memory allocation inlining
- Nothing, native · Implement optimization to eliminate dead stores
- Nothing, native · Optimize vector ops for X64 when the source is computed (thanks, @zeux!)
- Nothing, native · Use more efficient lowering for UNM_* (thanks, @zeux!) ---
- Other: 8 in the language file.

### 0.615 · 2024-03-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.615)

- Nothing, both faster · Luau allocation scheme was changed to handle allocations in 513-1024 byte range internally without falling back to global allocator
- Nothing, both faster · coroutine/thread creation no longer requires any global allocations, making it up to 15% faster (vs libc malloc)
- Nothing, both faster · table construction for 17-32 keys or 33-64 array elements is up to 30% faster (vs libc malloc)
- Nothing, native · Fixed TAG_VECTOR skip optimization to not break instruction use counts (broken optimization wasn't included in 614)
- Nothing, native · Fixed missing side-effect when optimizing generic loop preparation instruction ---
- Other: 7 in the language file.

### 0.614 · 2024-02-23 · [release](https://github.com/luau-lang/luau/releases/tag/0.614)

- Nothing, CLI · Add program argument passing to scripts run using the Luau REPL! You can now pass `--program-args` (or shorthand `-a`) to the REPL which will treat all remaining arguments as arguments to pass to executed scripts. These values can be accessed through variadic argument expansion. You can read these values like so: ``` local args = {...} -- gets you an array of all the arguments ``` For example if we run the following script like `luau test.lua -a test1 test2 test3`: ``` -- test.lua print(...) ``` you should get the output: ``` test1 test2 test3 ```
- Nothing, native · Improve A64 lowering for vector operations by using vector instructions
- Nothing, native · Fix lowering issue in IR value location tracking!
- Nothing, native · A developer reported a divergence between code run in the VM and Native Code Generation which we have now fixed · A native result that differed from the interpreter's, fixed. Anvil's tests run every case interpreted; brief "Faster Luau on Roblox" runs them native too (hard limit 1).
- Other: 4 in the language file.

### 0.613 · 2024-02-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.613)

- Nothing, fix · Compiler now targets bytecode version 5 by default, this includes support for vector type literals and sub/div opcodes with a constant on lhs
- Nothing, native · `CodeGen::compile` now returns more specific causes of a code generation failure
- Nothing, native · Fixed linking issues on platforms that don't support unwind frame data registration ---
- Other: 3 in the language file.

### 0.612 · 2024-02-09 · [release](https://github.com/luau-lang/luau/releases/tag/0.612)

- Other: 4 in the language file.

### 0.611 · 2024-02-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.611)

- Nothing, native · Fixed an UAF relating to reusing a hash key after a weak table has undergone some GC.
- Nothing, native · Fixed a bounds check on arm64 to allow access to the last byte of a buffer.
- Other: 10 in the language file.

### 0.610 · 2024-01-26 · [release](https://github.com/luau-lang/luau/releases/tag/0.610)

- Nothing, fix · Check interrupt handler inside the pattern match engine to eliminate potential for programs to hang during string library function execution.
- Nothing, native · Use in-place memory operands for math library operations on x64.
- Nothing, native · Replace opaque bools with separate enum classes in IrDump to improve code maintainability.
- Nothing, native · Translate operations on inferred vectors to IR.
- Nothing, embedder · Enable support for debugging native-compiled functions in Roblox Studio.
- Other: 9 in the language file.

### 0.609 · 2024-01-19 · [release](https://github.com/luau-lang/luau/releases/tag/0.609)

- Nothing, native · Fixed inference for number / vector operation that caused an unnecessary VM assist ---
- Other: 3 in the language file.

### 0.608 · 2024-01-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.608)

- Other: 4 in the language file.

### 0.607 · 2023-12-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.607)

- Nothing, build · Fix up the `std::iterator_traits` definitions for some Luau data structures.
- Nothing, build · Update some of the documentation links in comments throughout the codebase to correctly point to the moved repository.
- Other: 7 in the language file.

### 0.606 · 2023-12-08 · [release](https://github.com/luau-lang/luau/releases/tag/0.606)

- Nothing, native · Improvements to data flow analysis Native Code Generation
- Nothing, native · Block limit is now per-function instead of per-module
- Other: 1 in the language file.

### 0.605 · 2023-12-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.605)

- Nothing, both faster · Added SUBRK and DIVRK bytecode instructions to speed up constant-number and constant/number operations
- Nothing, CLI · Added `--vector-lib`, `--vector-ctor` and `--vector-type` options to luau-compile to support code with vectors New Solver · `luau-compile --vector-lib=Vector3 --vector-ctor=new` compiles `Vector3.new` as a vector constructor, as Roblox does. The off-Roblox bench (`bench/wave-step/stand-in.luau`) could compile that way to match Roblox more closely; a note for the speed target (step 11).
- Nothing, native · Improvements to dataflow analysis Native Code Generation
- Nothing, native · Added bytecode analysis pass to predict type tags used in operations
- Nothing, native · Fixed rare cases of numerical loops being generated without an interrupt instruction
- Nothing, native · Restored optimization data propagation into the linear block
- Nothing, native · Duplicate buffer length checks are optimized away Miscellaneous
- Nothing, build · Introduced more scripts for fuzzing Luau and processing the results, including fuzzer build support for CMake ---------
- Other: 4 in the language file.

### 0.604 · 2023-11-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.604)

- Nothing, native · Fix a lowering issue with buffer.writeu8 and 0x80-0xff values: A constant argument wasn't truncated to the target type range and that causes an assertion failure in `build.mov`.
- Nothing, native · Store full lightuserdata value in loop iteration protocol lowering
- Nothing, CLI · Add analysis to compute function bytecode distribution
- Nothing, CLI · This includes a class to analyze the bytecode operator distribution per function and a CLI tool that produces a JSON report. See the new cmake target `Luau.Bytecode.CLI` ---------
- Other: 5 in the language file.

### 0.603 · 2023-11-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.603)

- Nothing, fix · Implement stricter UTF-8 validations as per the RFC (https://github.com/luau-lang/rfcs/pull/1)
- Nothing, fix · Changed errors produced by some `buffer` builtins to be a bit more generic to avoid platform-dependent error messages.
- Nothing, both faster · Improve dead code elimination for some `if` statements with complex always-false conditions
- Nothing, native · Implement support for `buffer` builtins to its IR for x64 and A64.
- Nothing, both faster · Optimized `table.insert` by not inserting a table barrier if it is fastcalled with a constant.
- Other: 11 in the language file.

### 0.602 · 2023-11-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.602)

- Nothing, CLI · Add a compiler flag to specify the name of the statistics output file.
- Nothing, native · Expanded some of the statistics recorded during compilation to include the number of instructions and blocks.
- Nothing, native · Introduce instruction and block count limiters for controlling what bytecode is translated into native code. · A function past these limits runs as bytecode even when marked native. Their values were not read; brief "Faster Luau on Roblox" checks that Anvil's hot functions stay under them.
- Nothing, native · Implement code generation for byteswap instruction.
- Other: 8 in the language file.

### 0.601 · 2023-10-27 · [release](https://github.com/luau-lang/luau/releases/tag/0.601)

- Nothing · `bit32.byteswap` added ([RFC](https://github.com/luau-lang/rfcs/blob/4f543ec23b6a1b53396e0803dd253c83041bae62/docs/function-bit32-byteswap.md)) · `bit32.byteswap`. Packing would use `buffer`, which writes little-endian on every platform, so nothing needs it.
- **Opens** · Buffer library implementation ([RFC](https://github.com/luau-lang/rfcs/blob/4f543ec23b6a1b53396e0803dd253c83041bae62/docs/type-byte-buffer.md)) · The `buffer` library: fixed-layout bytes. Anvil's remotes send tables of values today; packed into a buffer they send fewer bytes, with no hand-written packing (pain 13). Brief "Remote values packed into buffers".
- Nothing, build · Fixed a missing `stdint.h` include
- Nothing, native · Fixed a pair of issues when lowering `bit32.extract`
- Nothing, native · Fixed a narrow edge case that could result in an infinite loop without an interruption
- Nothing, native · Fixed a negative array out-of-bounds access issue
- Nothing, native · Temporarily reverted linear block predecessor value propagation
- Nothing, native · Removed "none ptr" from lea instruction disassembly logging
- Nothing, build · CMake configuration now validates dependencies to maintain separation between components
- Nothing, build · Improvements to the fuzzer coverage
- Nothing, build · Deduplicator for fuzzed callstacks ---------
- Other: 5 in the language file.

### 0.600 · 2023-10-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.600)

- Nothing, CLI · Adds a new option to the compiler `--record-stats` to record and output compilation statistics
- Nothing, both faster · `if...then...else` expressions are now optimized into `AND/OR` form when possible.
- Nothing · Add a new `buffer` type to Luau based on the [buffer RFC](https://github.com/Roblox/luau/pull/739) and additional C API functions to work with it; this release does not include the library. · The `buffer` type in the VM, with no library yet; the library came in 601, the next line.
- Nothing, C API · Internal C API to work with string buffers has been updated to align with Lua version more closely
- Nothing, native · Added support for new X64 instruction (rev) and new A64 instruction (bswap) in the assembler
- Nothing, native · Simplified the way numerical loop condition is translated to IR
- Other: 4 in the language file.

### 0.599 · 2023-10-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.599)

- Nothing, CLI · Improve POSIX compliance in `CLI/FileUtils.cpp` by @SamuraiCrow #1064
- Nothing, fix · Do not do further analysis in O2 on self functions
- Nothing, native · Instruction last use locations should follow the order in which blocks are lowered
- Nothing, native · Add a bonus assertion to IrLoweringA64::tempAddr ---
- Other: 9 in the language file.

### 0.598 · 2023-10-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.598)

- Nothing, build · Include `windows.h` rather than `Windows.h` to make things compile on MinGW.
- Nothing, fix · Custom implementation of timegm/os.time for all platforms
- Nothing, fix · Disable builtin constant folding when getfenv/setfenv are used · Anvil's Luau never calls `getfenv` or `setfenv`, so builtins stay folded.
- Nothing, fix · Fixes https://github.com/Roblox/luau/issues/1042 · The inliner could break `repeat ... until` loops with `continue` (issue #1042). Anvil writes no `repeat` loops.
- Nothing, fix · Fixes https://github.com/Roblox/luau/issues/1043 New Type Checker · `continue` in `repeat ... until` closed upvalues too early (issue #1043). Anvil writes no `repeat` loops.
- Nothing, native · Fix native code generation for dead loops
- Nothing, native · Annotate top-level functions as cold · A module's top-level code is never compiled to native code. Anvil's hot loops sit in functions (`step`), so this costs nothing today; a step written at the top level would lose native code.
- Nothing, native · Slightly smaller/faster x64 Luau calls
- Nothing, native · emitInstCall used to not set savedpc itself, but now it does for consistency with all other implementations
- Nothing, native · Implement cmov support for X64
- Nothing, CLI · Fix assertion in luau-compile when module is empty
- Nothing, native · Optimize A64 calls at some code size cost
- Nothing, native · Inline constant array index offset into the load/store instruction
- Nothing, native · Increase x64 spill slots from 5 to 13 ---------
- Other: 3 in the language file.

### 0.597 · 2023-09-29 · [release](https://github.com/luau-lang/luau/releases/tag/0.597)

- Nothing, native · Remove cached slot lookup for `executeSETTABLEKS` function because it is a fallback in the event of a cache miss, making the cached slot lookup redundant.
- Nothing, native · Optimized repeated array lookups, e.g. `a[3]` in `a[3] = a[3] / 2` is done once.
- Nothing, build · On some platforms, it is necessary to use `gmtime_s` with the arguments reversed to get the current time. You can now define `DOCTEST_CONFIG_USE_GMTIME_S` to build and run unit tests on those platforms. ---------
- Other: 5 in the language file.

### 0.596 · 2023-09-22 · [release](https://github.com/luau-lang/luau/releases/tag/0.596)

- Nothing, native · Reduce stack spills caused by FINDUPVAL and STORE_TAG
- Nothing, native · Improve Generate SHL/SHR/SAR/rotates with immediate operands in X64
- Nothing, native · Removed redundant case re-check in table lookup fallback ---------
- Other: 9 in the language file.

### 0.595 · 2023-09-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.595)

- Nothing, build · Rerun clang-format on the code
- Nothing, native · Lowering statistics for assembly
- Nothing, embedder · Make executable allocation size/limit configurable without a rebuild. Use `FInt::LuauCodeGenBlockSize` and `FInt::LuauCodeGenMaxTotalSize`. ---------
- Other: 8 in the language file.

### 0.594 · 2023-09-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.594)

- Nothing, both faster · Improved performance of numerical loops with a constant step
- Nothing, native · Simplified IR for `bit32.extract` calls extracting first/last bits
- Nothing, native · Improved performance of NaN checks
- Other: 3 in the language file.

### 0.593 · 2023-09-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.593)

- Nothing, build · Updated Roblox copyright to 2023
- Nothing, native · Fixed macOS test failure (wrong spill restore offset)
- Nothing, native · Fixed clobbering of non-volatile xmm registers on Windows
- Nothing, native · Fixed wrong storage location of SSA reg spills
- Nothing, native · Implemented A64 support for add/sub extended
- Nothing, native · Eliminated zextReg from A64 lowering
- Nothing, native · Remove identical table slot lookups
- Nothing, native · Propagate values from predecessor into the linear block
- Nothing, native · Disabled reuse slot optimization
- Nothing, native · Keep `LuaNode::val` check for nil when optimizing `CHECK_SLOT_MATCH`
- Nothing, native · Implemented IR translation of `table.insert` builtin
- Nothing, native · Fixed mmap error handling on macOS/Linux
- Nothing, build · Used `|` as a column separator instead of `+` in `bench.py`
- Nothing, build · Added a `table.sort` micro-benchmark
- Nothing, build · Switched `libprotobuf-mutator` to a less problematic version
- Other: 6 in the language file.

### 0.592 · 2023-08-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.592)

- Nothing, embedder · Native code support is enabled by default and `native=1` (make)/`LUAU_NATIVE` (CMake)/`-DLUA_CUSTOM_EXECUTION` configuration is no longer required
- Nothing, native · Loops with non-numeric parameters are now handled by VM to streamline native code · A numeric `for` whose start, end or step is not a number runs in the interpreter; Anvil's `for i in a..b` always has numbers.
- Nothing, native · Array size check can be optimized away in SETLIST
- Nothing, native · On failure, CodeGen::compile returns a reason
- Nothing, native · Fixed clobbering of non-volatile xmm registers on Windows
- Other: 6 in the language file.

### 0.591 · 2023-08-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.591)

- Nothing, C API · Fix stability issue with debugger onprotectederror callback allowing break in non-yieldable contexts
- Nothing, native · Added function to compute iterated dominance frontier
- Nothing, native · Optimize barriers in SET_UPVALUE when tag is known
- Nothing, native · Cache lua_State::global in a register on A64
- Nothing, native · Optimize constant stores in A64 lowering
- Nothing, native · Track table array size state to optimize array size checks
- Nothing, native · Add split tag/value store into a VM register
- Nothing, native · Check that spills can outlive the block only in specific conditions ---------
- Other: 6 in the language file.

### 0.590 · 2023-08-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.590)

- Nothing, both faster · `string.format` with %s is now ~2x faster on strings smaller than 100 characters
- Nothing, native · All VM side exits will block return to the native execution of the current function to preserve correctness
- Nothing, native · Fixed executable page allocation on Apple platforms when using hardened runtime
- Nothing, native · Added statistics for code generation (no. of functions compiler, memory used for different areas)
- Nothing, native · Fixed issue with function entry type checks performed more that once in some functions
- On the release page only:
  - Nothing, C API · `const char* const*` in the API (community, #1005)
  - Nothing, build · luau-compile in .gitignore (community, #995)
- Other: 2 in the language file.

### 0.589 · 2023-08-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.589)

- Nothing, C API · Luau heap graph enumeration improvements: / Weak references are not reported / Added tag as a fallback name of non-string table links
- Nothing, C API · Included top Luau function information in thread name to understand where thread might be suspended
- Nothing, both faster · Constant folding for `math.pi` and `math.huge` at -O2
- Nothing, both faster · Optimize `string.format` and `%*`
- Nothing, both faster · This change makes string interpolation 1.5x-2x faster depending on the number and type of formatted components, assuming a few are using primitive types, and reduces associated GC pressure.
- Nothing, native · Add IrCmd::CHECK_TRUTHY for improved assert fast-calls
- Nothing, native · Do not compute type map for modules without types
- Nothing, native · Capture metatable+readonly state for NEW_TABLE IR instructions
- Nothing, native · Replace JUMP_CMP_ANY with CMP_ANY and existing JUMP_EQ_INT
- Nothing, native · Add support for exits to VM with reentry lock in VmExit ---------
- On the release page only:
  - Nothing, build · Dark theme for the site (community, #991)
- Other: 4 in the language file.

### 0.588 · 2023-07-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.588)

- Nothing, both faster · Updated inline/loop unroll cost model to better handle assignments (Fixes https://github.com/Roblox/luau/issues/978)
- Nothing, both faster · `math.noise` speed was improved by ~30%
- Nothing, both faster · `table.concat` speed was improved by ~5-7%
- Nothing, both faster · `tonumber` and `tostring` now have fastcall paths that execute ~1.5x and ~2.5x faster respectively (fixes #777)
- Nothing, C API · Fixed crash in `luaL_typename` when index refers to a non-existing value
- Nothing, fix · Fixed potential out of memory scenario when using `string.sub` or `string.char` in a loop
- Nothing, fix · Fixed behavior of some fastcall builtins when called without arguments under -O2 to match original functions
- Nothing, embedder · Support for native code execution in VM is now enabled by default (note: native code still has to be generated explicitly)
- **Faster** · `Codegen::compile` now accepts `CodeGen_OnlyNativeModules` flag. When set, only modules that have a `--!native` hot-comment at the top will be compiled to native code · `--!native` is born here: a host set to compile only modules that ask (as Roblox is) compiles a module that starts with `--!native`. Anvil writes it nowhere (state.md, pain 37), and native ran its step 3.3 times faster off Roblox (bench, game 10). Brief "Faster Luau on Roblox".
- Nothing, native · 'DebugLuauAbortingChecks' flag is now supported on A64
- Nothing, native · LOP_NEWCLOSURE has been translated to IR
- On the release page only:
  - Nothing, build · README lists Gentoo (community, #976)
  - Nothing, build · Document `table.remove`'s return value (#987)
  - Nothing, build · Improved demo site (community, #990)
- Other: 13 in the language file.

### 0.584 · 2023-07-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.584)

- Nothing, C API · Added luaC_enumheap for building debug tools that need a graph of Luau heap
- Nothing, native · Fixed unhandled value type in NOT_ANY lowering
- Nothing, native · Fast-call tag checks will exit to VM on failure, instead of relying on a native fallback
- Nothing, native · Added vector type to the type information
- Nothing, native · Eliminated redundant direct jumps across dead blocks
- Nothing, native · Debugger APIs are now disabled for call frames executing natively
- Nothing, native · Implemented support for unwind registration on macOS 14
- Other: 2 in the language file.

### 0.583 · 2023-07-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.583)

- Nothing, CLI · Add console output codepage for Windows: https://github.com/Roblox/luau/pull/967
- Nothing, fix · luau_load should check GC
- Nothing, native · Fix accidental bailout for math.frexp/modf/sign in A64
- Nothing, native · Do not propagate Luau IR constants of wrong type into load instructions
- Nothing, native · CHECK_SAFEENV exits to VM on failure
- Nothing, native · Implement error handling in A64 reg allocator
- Nothing, native · Inline the string.len builtin
- Nothing, native · Do not enter native code of a function if arguments don’t match ---------
- Other: 8 in the language file.

### 0.582 · 2023-06-23 · [release](https://github.com/luau-lang/luau/releases/tag/0.582)

- Nothing, CLI · Added '--target' argument to luau-compile to test multiple architectures different from host architecture
- Nothing, native · GC barrier tag check is skipped if type is already known to be GC-collectable
- Nothing, native · Added GET_TYPE/GET_TYPEOF instructions for type/typeof fast-calls
- Nothing, native · Improved code size of interrupt handlers on X64
- Other: 6 in the language file.

### 0.581 · 2023-06-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.581)

- Nothing, CLI · Remove --compile support from the REPL. You can just use luau-compile instead.
- Nothing, native · Save testable type annotations to bytecode · The first step of native code reading type annotations, which later makes annotated code faster (brief "Faster Luau on Roblox").
- Nothing, native · Improve block placement for linearized blocks
- Nothing, native · Add support for lea reg, [rip+offset] for labels
- Nothing, native · Unify X64 and A64 codegen for RETURN
- Nothing, native · Outline interrupt handlers for X64
- Nothing, native · Remove global rArgN in favor of build.abi
- Nothing, native · Change A64 INTERRUPT lowering to match X64 ---------
- On the release page only:
  - Nothing, build · Build and use luau-compile in CI (#952)
  - Nothing, build · Arch Linux install instructions (community, #953)
- Other: 4 in the language file.

### 0.580 · 2023-06-09 · [release](https://github.com/luau-lang/luau/releases/tag/0.580)

- Nothing, CLI · Added luau-compile executable target to build/test compilation without having full REPL included. · `luau-compile`, which Anvil's tests already run on every Roblox program's Luau.
- Nothing, native · Outlined X64 return instruction code to improve code size
- Nothing, native · Improved performance of return instruction on A64
- Nothing, native · Added construction of a dominator tree for future optimizations
- On the release page only:
  - Nothing, build · Fix the website demo's string highlighting (community, #942)
  - Nothing, build · performance.md updated (community, #948) · The page as it is today is read below, under today's docs.
- Other: 4 in the language file.

### 0.579 · 2023-06-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.579)

- Nothing, native · Fix missing variadic register invalidation in FALLBACK_GETVARARGS
- Nothing, fix · Add a missing null pointer check for the result of luaT_gettm ---------
- Other: 1 in the language file.

### 0.578 · 2023-05-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.578)

- Nothing, build · Fixed gcc warning about uninitialized `std::optional`
- Nothing, fix · Fixed inlining of functions when they are used to compute their own arguments
- Nothing, native · We eliminated the call instruction overhead when native code support is enabled in the VM
- Nothing, native · Small optimizations to arm64 lowering
- Nothing, native · Reworked LOP_GETIMPORT handling to reduce assembly code size
- Nothing, native · Fixed non-deterministic binary output
- Nothing, native · Fixed bad code generation caused by incorrect SSA to VM register links invalidation ---------
- Other: 5 in the language file.

### 0.577 · 2023-05-19 · [release](https://github.com/luau-lang/luau/releases/tag/0.577)

- Nothing, fix · Minor cleanup of `luau_precall`
- Nothing, fix · Internal change to make L->top handling slightly more uniform
- Nothing, both faster · Optimize SETGLOBAL & GETGLOBAL fallback C functions. · Anvil's Luau reads services and names as locals, not globals.
- Nothing, build · https://github.com/Roblox/luau/pull/929
- Nothing, build · The syntax to the `luau-reduce` commandline tool has changed. It now accepts a script, a command to execute, and an error to search for. It no longer automatically passes the script to the command which makes it a lot more flexible. Also be warned that it edits the script it is passed **in place**. Do not point it at something that is not in source control! New solver
- Nothing, C API · https://github.com/Roblox/luau/pull/931
- Nothing, native · Fuse key.value and key.tt loads for CEHCK_SLOT_MATCH in A64
- Nothing, native · Implement remaining aliases of BFM for A64
- Nothing, native · Implement new callinfo flag for A64
- Nothing, native · Add instruction simplification for int->num->int conversion chains
- Nothing, native · Don't even load execdata for X64 calls
- Nothing, native · Treat opcode fallbacks the same as manually written fallbacks ---------
- Other: 6 in the language file.

### 0.576 · 2023-05-12 · [release](https://github.com/luau-lang/luau/releases/tag/0.576)

- Nothing, C API · Fixed search for closest executable breakpoint line. Previously, breakpoints might have been skipped in `else` blocks at the end of a function
- Nothing, native · Use of arm64 target on M1 now requires macOS 13
- Nothing, native · Entry into native code has been optimized. This is especially important for coroutine call/pcall performance as they involve going through a C call frame
- Nothing, native · LOP_LOADK(X) translation into IR has been improved to enable type tag/constant propagation
- Nothing, native · arm64 can use integer immediate values to synthesize floating-point values
- Nothing, native · x64 assembler removes duplicate 64bit numbers from the data section to save space
- Nothing, CLI · Linux `perf` can now be used to profile native Luau code (when running with --codegen-perf CLI argument) · `--codegen-perf` lets Linux `perf` profile native Luau; the speed work (step 12) can use it on Anvil's Luau off Roblox.
- On the release page only:
  - Nothing, build · Missing include for integer types (community, #925)
- Other: 5 in the language file.

### 0.575 · 2023-05-05 · [release](https://github.com/luau-lang/luau/releases/tag/0.575)

- Nothing, native · Fix unwind registration when libunwind is used on Linux
- Nothing, native · Fixed replaced IR instruction use count
- Nothing, native · Convert X64 unwind info generation to standard prologue
- Nothing, native · Implement A64 unwind info support for Dwarf2
- Nothing, native · Live in/out data for linear blocks is now created
- Nothing, native · Add side-exit VM register requirements to the IR dump
- Nothing, native · Reuse ConstPropState between block chains
- Nothing, native · Remove redundant base update ---------
- Other: 8 in the language file.

### 0.574 · 2023-04-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.574)

- Nothing, fix · Added a limit on how many instructions the Compiler can safely produce (reported by @TheGreatSageEqualToHeaven) · A cap on how much bytecode one function may become (pain 9's family). Anvil's largest functions are far from it; the writer already guards Luau's 200-local cap.
- Nothing, native · Fixed MIN_NUM and MAX_NUM constant fold when one of the arguments is NaN
- Nothing, native · Added constant folding for number conversions and bit operations
- Nothing, native · Value spilling and rematerialization is now supported on arm64
- Nothing, native · Improved FASTCALL2K IR generation to support second argument constant
- Nothing, native · Added value numbering and load/store propagation optimizations
- Nothing, native · Added STORE_VECTOR on arm64, completing the IR lowering on this target
- Other: 7 in the language file.

### 0.573 · 2023-04-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.573)

- Nothing, CLI · Add timing info to the Luau REPL compilation output We've also fixed some bugs and crashes in the new solver as we march toward readiness.
- Nothing, native · Implement register spilling/restore for A64
- Nothing, native · Correct Luau IR value restore location tracking
- Nothing, native · Fixed use-after-free in x86 register allocator spill restore
- Nothing, native · Use btz for bit tests
- Nothing, native · Finish branch assembly support for A64
- Nothing, native · Codesize and performance improvements for A64
- Nothing, native · The bit32 library has been implemented for arm and x64 ---------
- Other: 8 in the language file.

### 0.572 · 2023-04-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.572)

- Nothing, C API · `lua_topointer` now returns a pointer for strings
- Nothing, native · arm64 lowering is almost complete with support for 99% of IR commands and all fastcalls
- Nothing, native · Fixed x64 assembly encoding for extended byte registers
- Nothing, native · More external x64 calls are aware of register allocator
- Nothing, native · `math.min`/`math.max` with more than 2 arguments are now lowered to IR as well
- Nothing, native · Fixed correctness issues with `math` library calls with multiple results in variadic context and with x64 register conflicts
- Nothing, native · x64 register allocator learnt to restore values from VM memory instead of always using stack spills
- Nothing, native · x64 exception unwind information now supports multiple functions and fixes function start offset in Dwarf2 info
- Other: 9 in the language file.

### 0.571 · 2023-04-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.571)

- Nothing, both faster · `table.sort` was improved further. It now guarentees N*log(N) time complexity in the worst case.
- Nothing, fix · Fix https://github.com/Roblox/luau/issues/880 We are also working on fixing final bugs and crashes in the new type solver. · The VM no longer calls the error handler for out-of-memory errors (issue #880).
- Nothing, native · We have a smarter register allocator for the x86 JIT
- Nothing, native · We lower more instructions on arm64
- Nothing, native · The vector constructor builtin is now translated to IR ---------

### 0.570 · 2023-03-31 · [release](https://github.com/luau-lang/luau/releases/tag/0.570)

- Other: 1 lines of prose, not items.

### 0.569 · 2023-03-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.569)

- Other: 1 lines of prose, not items.

### 0.568 · 2023-03-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.568)

- Nothing, both faster · Fixed large performance drop and increased memory consumption when array is filled at an offset (Fixes https://github.com/Roblox/luau/issues/590)
- Nothing, native · `LOP_NAMECALL` has been translated to IR
- Nothing, native · `type` and `typeof` builtin fastcalls have been translated to IR/assembly
- Nothing, native · Additional steps were taken towards arm64 support
- Other: 7 in the language file.

### 0.567 · 2023-03-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.567)

- Nothing, C API · Fix #850
- Nothing, both faster · Optimize math.floor/ceil/round with SSE4.1 / Results in a ~7-9% speedup on the math-cordic benchmark.
- Nothing, both faster · Optimized table.sort.
- Nothing, both faster · table.sort is now ~4.1x faster (when not using a predicate) and ~2.1x faster when using a simple predicate. Performance may improve further in the future.
- Nothing, native · Fixed lowering of Luau IR mod instruction when first argument is a constant
- Nothing, native · Added VM register data-flow/capture analysis
- Nothing, native · Fixed issues with optimizations in unreachable blocks ---------
- Other: 2 in the language file, 1 lines of prose, not items.

### 0.566 · 2023-03-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.566)

- Nothing · Marked `table.getn`/`foreach`/`foreachi` as deprecated ([RFC: Deprecate table.getn/foreach/foreachi](https://github.com/Roblox/luau/blob/master/rfcs/deprecate-table-getn-foreach.md)) · Anvil's Luau never calls `table.getn`, `foreach` or `foreachi`.
- Nothing, both faster · With -O2 optimization level, we now optimize builtin calls based on known argument/return count. Note that this change can be observable if `getfenv/setfenv` is used to substitute a builtin, especially if arity is different. Fastcall heavy tests show a 1-2% improvement. · At -O2 builtin calls are specialized by argument count; Anvil's modules start with `--!optimize 2` and never use `getfenv`, so they get it.
- Nothing, build · Luau can now be built with clang-cl (Fixes https://github.com/Roblox/luau/issues/736) We also made many improvements to our experimental components.
- Nothing, native · Added min and max IR instructions mapping to vminsd/vmaxsd on x64
- Nothing, native · We now speculatively extract direct execution fast-paths based on expected types of expressions which provides better optimization opportunities inside a single basic block
- Nothing, native · Translated existing math fastcalls to IR form to improve tag guard removal and constant propagation
- Other: 12 in the language file.

### 0.565 · 2023-02-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.565)

- Nothing, both faster · We've made a few small changes to reduce the amount of stack we use when typechecking nested method calls (eg `foo:bar():baz():quux()`). We've also fixed a small bytecode compiler issue that caused us to emit redundant jump instructions in code that conditionally uses `break` or `continue`. On the new solver, we've switched to a new, better way to handle augmentations to unsealed tables. We've also made some substantial improvements to type inference and error reporting on function calls. These things should both be on par with the old solver now. The main improvements to the native code generator have been elimination of some redundant type tag checks. Also, we are starting to inline particular fastcalls directly to IR. ---------

### 0.564 · 2023-02-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.564)

- Other: 1 lines of prose, not items.

### 0.563 · 2023-02-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.563)

- Other: 2 in the language file.

### 0.562 · 2023-02-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.562)

- Nothing · Native code generation for AoT/JiT compilation of VM bytecode into x64 (avx)/arm64 instructions Both of these components are far from finished and we don't provide documentation on building and using them at this point. However, curious community members expressed interest in learning about changes that go into these components each week, so we are now listing them here in the 'sync' pull request descriptions. --- New typechecker can be enabled by setting DebugLuauDeferredConstraintResolution flag to 'true'. It is considered unstable right now, so try it at your own risk. Even though it already provides better type inference than the current one in some cases, our main goal right now is to reach feature parity with current typechecker. Features which improve over the capabilities of the current typechecker are marked as '(NEW)'. · The start of native code, unfinished and undocumented in 562. What Anvil can do with it comes when Roblox opens it (2023-08 and on, below; brief "Faster Luau on Roblox").
- Nothing, native · Additional math library fast calls are now lowered to x64: math.ldexp, math.round, math.frexp, math.modf, math.sign and math.clamp
- Other: 9 in the language file.

### 0.561 · 2023-01-27 · [release](https://github.com/luau-lang/luau/releases/tag/0.561)

- Nothing, C API · Fix a potential debugger crash by adding checks for invalid stack index values ---------

### 0.560 · 2023-01-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.560)

- Nothing, build · Fixed build issue on gcc 11 and up (Fixes https://github.com/Roblox/luau/issues/806)
- Other: 3 in the language file.

### 0.559 · 2023-01-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.559)

- Nothing, fix · Fix a potential crash surrounding improper use of `%*` in a string format specifier
- Nothing, build · All Python scripts now invoke Python via `python3` rather than `python`.
- Other: 2 in the language file.

### 0.558 · 2023-01-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.558)

- Nothing, both faster · LOP_MOVE with the same source and target registers is no longer generated (Fixes https://github.com/Roblox/luau/issues/793)
- Other: 1 in the language file.

### 0.557 · 2023-01-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.557)

- Other: 2 in the language file.

### 0.556 · 2022-12-09 · [release](https://github.com/luau-lang/luau/releases/tag/0.556)

- Other: 2 in the language file.

### 0.555 · 2022-12-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.555)

- Nothing, fix · Fixed miscompilation of multiple assignment statements (Fixes https://github.com/Roblox/luau/issues/754) · Luau's compiler wrote some multiple assignments wrongly; Anvil writes them (`enemy.goal, enemy.goal_1 = ...`), and the tests run on a Luau long past the fix.
- Other: 6 in the language file.

### 0.554 · 2022-11-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.554)

- Other: 1 in the language file.

### 0.553 · 2022-11-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.553)

- Other: 7 in the language file.

### 0.552 · 2022-11-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.552)

- Other: 2 in the language file.

### 0.551 · 2022-10-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.551)

- Nothing, both faster · 1% reduction in executed instruction count by removing a check in fast call dispatch
- Nothing, fix · Additional fixes to reported error location of OOM errors in VM
- Nothing, both faster · Improve `math.sqrt`, `math.floor` and `math.ceil` performance on additional compilers and platforms (1-2% geomean improvement including 8-9% on math-cordic)
- Other: 7 in the language file.

### 0.550 · 2022-10-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.550)

- Nothing, fix · Fix rare cases of incorrect stack traces for out of memory errors at runtime
- Other: 2 in the language file.

### 0.549 · 2022-10-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.549)

- Nothing, both faster · Reoptimized math.min/max/bit32 builtins assuming at least 2 arguments are used (1-2% lift on some benchmarks)
- Nothing · Luau REPL now supports --compile=remarks which displays the source code with optimization remarks embedded as comments · `--compile=remarks` (now `luau-compile --remarks`) prints what Luau inlined and unrolled. A tool for the speed work (plan step 12) to read on Anvil's Luau; no work by itself.
- Nothing, both faster · Builtin calls are slightly faster when called with 1-2 arguments (~1% improvement in some benchmarks)
- Other: 1 in the language file.

### 0.548 · 2022-10-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.548)

- Nothing, CLI · Reduce profiling skew when using --profile with very high frequencies
- Nothing, both faster · Improve performance of `lua_getinfo` (`debug.info`, `debug.traceback` and profiling overhead are now 20% faster/smaller)
- Nothing, both faster · Improve performance of polymorphic comparisons (1-2% lift on some benchmarks)
- Nothing, both faster · Improve performance of closure creation (1-2% lift on some benchmarks)
- Nothing, both faster · Improve string comparison performance (4% lift on string sorting)
- Other: 4 in the language file.

### 0.547 · 2022-09-29 · [release](https://github.com/luau-lang/luau/releases/tag/0.547)

- Nothing, both faster · setmetatable/getmetatable are now ~2x faster
- Nothing, CLI · tools/perfstat.py can be used to display statistics about profiles captured via --profile switch
- Other: 3 in the language file.

### 0.546 · 2022-09-23 · [release](https://github.com/luau-lang/luau/releases/tag/0.546)

- On the release page only:
  - Nothing, C API · `lua_rawiter`, table iteration from C about 2x faster than `lua_next`
  - Nothing, C API · `lua_cleartable` (community, #678)

### 0.545 · 2022-09-15 · [release](https://github.com/luau-lang/luau/releases/tag/0.545)

- Nothing, both faster · Reduce size of upvalue objects by 8 bytes on 64-bit platforms
- Nothing, both faster · Reduce I$ footprint of interpreter by 1.5KB
- Nothing, both faster · Reduce GC pause during atomic stage for programs with a lot of threads
- Nothing, fix · Remove support for bytecode v2
- Other: 2 in the language file.

### 0.544 · 2022-09-08 · [release](https://github.com/luau-lang/luau/releases/tag/0.544)

- Nothing, C API · Add `lua_costatus` to retrieve extended thread status (similar to `coroutine.status`)
- Nothing, both faster · Improve GC sweeping performance (2-10% improvement on allocation-heavy benchmarks)
- Other: 1 in the language file.

### 0.543 · 2022-09-01 · [release](https://github.com/luau-lang/luau/releases/tag/0.543)

- Nothing, fix · Compiler now generates bytecode version 3 in all configurations
- Nothing, both faster · Improve performance of comparisons against numeric constants on AArch64
- On the release page only:
  - Nothing, fix · The compiler can no longer write bytecode version 2
- Other: 3 in the language file.

### 0.542 · 2022-08-25 · [release](https://github.com/luau-lang/luau/releases/tag/0.542)

- Nothing, both faster · Simplify garbage collection treatment of upvalues, reducing cache misses during sweeping stage and reducing the cost of upvalue assignment (SETUPVAL); supersedes #643
- Nothing, both faster · Simplify garbage collection treatment of sleeping threads
- Nothing, both faster · Simplify sweeping of alive threads, reducing cache misses during sweeping stage
- Nothing, both faster · Simplify management of string buffers, removing redundant linked list operations
- Other: 4 in the language file.

### 0.541 · 2022-08-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.541)

- Nothing, both faster · Improve performance of bit32.extract/replace when width is implied (~3% faster chess)
- Nothing, both faster · Improve performance of bit32.extract when field/width are constants (~10% faster base64)
- Nothing, CLI · Heap dump now annotates thread stacks with local variable/function names · A heap dump for programs that embed Luau. On Roblox the Luau heap profiler in Studio does this (pain 38).
- Other: 3 in the language file.

### 0.540 · 2022-08-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.540)

- Nothing, build · Also adjust benchmark runs to use config=profile and run clang for all benchmarks + gcc for runtime
- On the release page only:
  - Nothing, both faster · Multiple assignments compiled to better instruction sequences, some benchmarks 10% faster · Anvil writes multiple assignments (`enemy.goal, enemy.goal_1 = ...`), so it gets this.
  - Nothing, C API · Fix weak keys and values in heapgraph.py
  - Nothing, build · Fix CodeGen tests on big-endian machines
- Other: 3 in the language file.

### 0.539 · 2022-08-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.539)

- On the release page only:
  - Nothing, both faster · Comparisons with constants 10 to 50% faster with clang
  - Nothing, fix · Bytecode version 3
  - Nothing, fix · `foo:bar` on a missing method gives a precise error
  - Nothing, CLI · Ctrl-C handling in the REPL (community, #537)
  - Nothing · `%*` in `string.format` (community, #619) · A format for any value; Anvil's string joins already call `tostring` where needed.
- Other: 2 in the language file.

### 0.538 · 2022-07-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.538)

- On the release page only:
  - Nothing, build · Fix Xcode 14 warnings
  - Nothing, both faster · `debug.traceback` 1.15 to 1.75x faster
  - Nothing, fix · Assignment of a missing key calls `__newindex` with Lua 5.2 rules; frozen tables handled
- Other: 2 in the language file.

### 0.537 · 2022-07-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.537)

- On the release page only:
  - Nothing, both faster · `local foo = bar :: type` is free when neither local changes · Anvil's shared reads copy fields into locals (share.rs); such a copy costs nothing more.
  - Nothing, fix · Clearer error messages for table operations
  - Nothing, build · Documentation of `math.round` tie-breaking (community, #602)
- Other: 5 in the language file.

### 0.536 · 2022-07-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.536)

- On the release page only:
  - Nothing · `--!optimize` sets the optimization level from source · Anvil's modules already start with `--!optimize 2` (decisions.md 2026-12-14).
  - Nothing, both faster · At -O2 builtin calls with known arguments become constants
  - Nothing, both faster · Builtin calls counted in the inlining and unrolling cost model
  - Nothing, C API · `lua_breakpoint` places the breakpoint at the next executable line
  - Nothing, C API · `useratom` called lazily
  - Nothing, build · Better description of `bit32.extract` (community, #585)
  - Nothing, C API · `lua_setuserdatatag` (community, #588)
- Other: 5 in the language file.

### 0.535 · 2022-07-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.535)

- On the release page only:
  - Nothing, fix · Fix negative zero in vector components when vectors are table keys
  - Nothing, both faster · Interpreter's instruction cache footprint smaller
- Other: 9 in the language file.

### 0.534 · 2022-06-30 · [release](https://github.com/luau-lang/luau/releases/tag/0.534)

- On the release page only:
  - Nothing · `__len` on tables and `rawlen` · Anvil never sets `__len`, so `#` on its lists stays the plain length.
  - Nothing, both faster · Table iteration faster
- Other: 3 in the language file.

### 0.533 · 2022-06-23 · [release](https://github.com/luau-lang/luau/releases/tag/0.533)

- On the release page only:
  - Nothing, build · `LUAU_EXTERN_C` CMake option
- Other: 2 in the language file.

### 0.532 · 2022-06-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.532)

- On the release page only:
  - Nothing, build · C++20 builds, and `require` as an identifier (under Analysis)
  - Nothing, fix · Fix closing argument upvalues in inlined functions (-O2)
  - Nothing, both faster · Functions used where many values are taken can be inlined when they return one value (-O2)
- Other: 1 in the language file.

### 0.531 · 2022-06-16 · [release](https://github.com/luau-lang/luau/releases/tag/0.531)

- On the release page only:
  - Nothing, C API · Fix `lua_clonefunction` pushing
  - Nothing, C API · `lua_getmetatable`, `lua_getfenv` wake threads
  - Nothing, C API · `lua_objlen` thread wakeup
  - Nothing, fix · The recursion limit is 19,999 frames, not 16,383
  - Nothing, build · Fix the build with newer GCC (community, #522)
  - Nothing, embedder · `vec4` constructor with 3 or 4 arguments (community, #511)
- Other: 3 in the language file.

### 0.530 · 2022-06-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.530)

- Nothing, build · Run clang-format
- Nothing, fix · Reduce stack usage by some recursive functions
- Nothing, fix · Remove some GC related flags from VM
- Other: 2 in the language file.

### 0.529 · 2022-05-26 · [release](https://github.com/luau-lang/luau/releases/tag/0.529)

- Nothing, native · Adds a currently unused x86-64 assembler as a prerequisite for possible future JIT compilation
- Nothing, fix · Fix a bug in table iteration (closes Possible table iteration bug #504)
- Nothing, fix · Fix a bug with unsandboxed iteration with pairs()
- Nothing, CLI · Bytecode output for tests/debugging now has labels
- Nothing, both faster · Improvements to loop unrolling cost estimation
- Other: 3 in the language file.

### 0.528 · 2022-05-20 · [release](https://github.com/luau-lang/luau/releases/tag/0.528) (tag 0.528 points at the 0.527 sync commit; its notes are on the release page only)

- On the release page only:
  - Nothing, both faster · At -O2 functions with nested closures can be inlined and loops with them unrolled
  - Nothing, both faster · Better bytecode for `return a :: type`
- Other: 7 in the language file.

### 0.527 · 2022-05-13 · [release](https://github.com/luau-lang/luau/releases/tag/0.527)

- On the release page only:
  - Nothing, both faster · Returning several locals is cheaper when they sit in consecutive registers
  - Nothing, build · Bytecode compilation about 1% faster
  - Nothing, build · Bigger stack in MSVC Debug builds (#417)
  - Nothing, build · Fix a gcc11 build warning
- Other: 1 in the language file.

### 0.526 · 2022-05-05 · [release](https://github.com/luau-lang/luau/releases/tag/0.526)

- On the release page only:
  - Nothing · Local function inlining at -O2 · Anvil already relies on it: every module starts with `--!optimize 2` and writes `local function` (decisions.md 2026-12-14).
  - Nothing, fix · Fix `table.unpack(8000)` not raising a stack limit error
  - Nothing, CLI · Fix non-C locale issues in the REPL (community, #474)
  - Nothing, build · Fix the site's feed link (community, #476)
- Other: 2 in the language file.

### 0.525 · 2022-04-28 · [release](https://github.com/luau-lang/luau/releases/tag/0.525)

- On the release page only:
  - Nothing, fix · Fix loop unrolling when the loop variable is changed in the loop
  - Nothing, C API · Tag-based destructors get the state pointer
- Other: 1 in the language file.

### 0.524 · 2022-04-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.524)

- On the release page only:
  - Nothing, build · GCC 9 warnings fixed (under Analysis)
  - Nothing, build · Bytecode compiler about 5% faster
  - Nothing, both faster · At -O2 the compiler unrolls short `for` loops · Anvil's modules start with `--!optimize 2`, so its short loops (`for _ in 1..3`) get it.
  - Nothing, both faster · Incremental GC pacing more even
  - Nothing, both faster · Slower sweeping pace, less frame time per GC step
- Other: 3 in the language file.

### 0.523 · 2022-04-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.523)

- On the release page only:
  - Nothing, fix · Fix undefined behavior in the bytecode compiler
  - Nothing, both faster · A bytecode cost model for later optimizations
  - Nothing, fix · Fix a crash in the new boundary invariant during table literals
- Other: 4 in the language file.

### 0.522 · 2022-04-07 · [release](https://github.com/luau-lang/luau/releases/tag/0.522)

- On the release page only:
  - Nothing, both faster · Better branch optimization for `X and Y or X or Y` when X is known at compile time
- Other: 3 in the language file.

### 0.521 · 2022-03-31 · [release](https://github.com/luau-lang/luau/releases/tag/0.521)

- On the release page only:
  - Nothing, fix · `luau_load` requires bytecode version 2
  - Nothing · Tables keep element `#t` in the array part; `#t` worst case O(log n) · Anvil's lists never hold `nil` (decisions.md 2026-12-14), so `#` is exact for them either way (pain 6).
- Other: 2 in the language file.

### 0.520 · 2022-03-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.520)

- On the release page only:
  - Nothing, both faster · Less GC overhead: metrics off by default
  - Nothing, embedder · Faster `pcall`/resume on macOS with `LUA_USE_LONGJMP`
- Other: 5 in the language file.

### 0.519 · 2022-03-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.519)

- On the release page only:
  - Nothing, C API · Memory category C API (`lua_setmemcat`, `lua_totalbytes`)
  - Nothing, fix · `typeof()` returns `__type` for untagged host userdata
  - Nothing, C API · Fix `lua_clonefunction` when `LUA_API` is customized
  - Nothing, build · Fix 32-bit Windows builds with clang-cl
  - Nothing, both faster · Table rehashing about 15% faster
  - Nothing, C API · Yielding from interrupt callbacks (community, #413)
- Other: 6 in the language file.

### 0.518 · 2022-03-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.518)

- On the release page only:
  - Nothing, C API · `LUAI_GC*` parameters removed from luaconf.h
  - Nothing, C API · `luaL_typename` follows `typeof`
- Other: 5 in the language file.

### 0.517 · 2022-03-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.517)

- On the release page only:
  - Nothing · `table.clone` (#362) · A library call the Luau writer can use when an Anvil form copies a list or a struct; none needs it yet.
  - Nothing, C API · `lua_stackdepth` C API
  - Nothing, both faster · Freeing tables about 5% faster
- Other: 5 in the language file.

### 0.516 · 2022-02-24 · [release](https://github.com/luau-lang/luau/releases/tag/0.516)

- On the release page only:
  - Nothing, both faster · The paged sweeper fully on: GC sweeping 2-3x faster, 16 bytes less per object
  - Nothing, C API · Lua API: return types for table getters (community, #389)
  - Nothing, C API · `lua_Alloc` loses its `lua_State*` argument (breaking, embedders only)
- Other: 3 in the language file.

### 0.515 · 2022-02-17 · [release](https://github.com/luau-lang/luau/releases/tag/0.515)

- On the release page only:
  - Nothing, both faster · Coroutines 24 bytes smaller
  - Nothing, both faster · `coroutine.close` skips stack reallocation in some cases
  - Nothing, build · Fix unity (amalgamated) builds
  - Nothing, build · .natvis files for VM debugging in Visual Studio
  - Nothing, CLI · Metatables in the Repl's Tab completion
  - Nothing, CLI · Fix function line numbers in code coverage reports · `luau --coverage`, which brief "Tests off Roblox" would use.
- Other: 3 in the language file.

### 0.514 · 2022-02-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.514)

- On the release page only:
  - Nothing, fix · Fix an off-by-one bug in the `select(_, ...)` optimization
  - Nothing, C API · Fix heap dump interaction with the paged sweeper
  - Nothing, CLI · `-gN` argument to the luau CLI for the debug information level
  - Nothing, CLI · Fix stack and heap leaks in the CLI's Tab completion
  - Nothing, build · Build option to link with the static CRT (community, #343)
- Other: 5 in the language file.

### 0.513 · 2022-02-03 · [release](https://github.com/luau-lang/luau/releases/tag/0.513)

- On the release page only:
  - Nothing, fix · Fix the `select(_, ...)` optimization for negative indices
  - Nothing, CLI · The Repl uses isocline
- Other: 5 in the language file.

### 0.512 · 2022-01-27 · [release](https://github.com/luau-lang/luau/releases/tag/0.512)

- Nothing, both faster · Optimize `select(_, ...)` to run in constant time (~2.7x faster on VariadicSelect benchmark)
- Nothing, fix · Improve debug line information for multi-line assignments
- Nothing, both faster · Improve compilation of table literals when table keys are constant expressions/variables · Anvil writes a struct as one table literal with constant keys, so it gets this as is.
- Nothing, both faster · Use forward GC barrier for `setmetatable` which slightly accelerates GC progress
- On the release page only:
  - Nothing, CLI · The Repl prints values with `_PRETTYPRINT`
- Other: 3 in the language file.

### 0.511 · 2022-01-21 · [release](https://github.com/luau-lang/luau/releases/tag/0.511)

- Nothing, build · Work around significant MSVC 2022 performance regression, bringing it more or less in line with MSVC 2019
- Nothing, both faster · Compiler now predicts array size for newly allocated tables when the table is filled in a short loop · The compiler sizes a table filled in a short loop; Anvil's Luau gets it where it writes such a loop.
- Nothing, build · Small improvements in compilation throughput (~2% faster)
- Nothing, both faster · Implement paged sweeper for GC which improves sweep throughput 2-3x and reduces memory consumption by 8 bytes per object (once it is stabilized we will see additional 8 bytes per object of savings)
- Nothing, CLI · Repl now supports -i (interactive mode to run code in context of a script's environment) and -On (to control optimization flags)
- On the release page only:
  - Nothing, build · Documentation fixes (community, #314)
  - Nothing, build · Copyright years (community, #323)
- Other: 5 in the language file.

### 0.510 · 2022-01-14 · [release](https://github.com/luau-lang/luau/releases/tag/0.510)

- On the release page only:
  - Nothing, build · MSVC warning C4244 fixes (community, #308)
  - Nothing, build · compatibility.md marks coroutine.close as supported (community, #309)
- Other: 6 in the language file.

### 0.509 · 2022-01-06 · [release](https://github.com/luau-lang/luau/releases/tag/0.509)

- Nothing, both faster · Implement new number printing algorithm (Schubfach) which makes tostring() produce precise (round-trippable) and short decimal output up to 10x faster
- Nothing, fix · Fix lua_Debug::linedefined to point to the line with the function definition instead of the first statement (fixes #265)
- Nothing, CLI · Repl now saves/restores command history in ~/.luau_history
- On the release page only:
  - Nothing, both faster · `tonumber(x)` about 2x faster
  - Nothing, build · CodeMirror editor for the web demo (community, #228)
- Other: 7 in the language file.

### 0.508 · 2022-01-06 · [sync commit](https://github.com/luau-lang/luau/commit/d323237b6cf8f5e6147a9e5d78eab96e896f6eeb) (synced, never tagged: no release page)

- Other: 1 lines of prose, not items.

### 0.507 · 2021-12-10 · [release](https://github.com/luau-lang/luau/releases/tag/0.507)

- **Opens** · Add coverage reporting support to Repl (--coverage command line argument) and lua_getcoverage C API · `luau --coverage` reports which lines ran. `anvil test` could report which Anvil lines the tests ran, through the line map (pain 28). See brief "Tests off Roblox".
- Nothing, build · Work around code signing issues during Makefile builds on macOS
- Nothing, both faster · Improve performance of truthiness checks in some cases, particularly on Apple M1, resulting in 10-25% perf gains on qsort benchmark depending on the CPU/compiler
- Nothing, build · Fix support for little-endian systems; IBM s390x here we go!
- On the release page only:
  - Nothing, C API · C APIs like `lua_equal` no longer trip GC assertions with metatables
- Other: 9 in the language file, 1 lines of prose, not items.

### 0.506 · 2021-12-02 · [release](https://github.com/luau-lang/luau/releases/tag/0.506)

- Nothing, fix · Fix debug line information for multi-line chained call sequences (Add function name information for "attempt to call a nil value" #255)
- Nothing, C API · lua_newuserdata now takes 2 arguments to match Lua/LuaJIT APIs better; lua_newuserdatatagged should be used if the third argument was non-0.
- Nothing, C API · lua_ref can no longer be used with LUA_REGISTRYINDEX to prevent mistakes when migrating Lua FFI (Inconsistency with lua_ref #247)
- Nothing, C API · Fix assertions and possible crashes when executing script code indirectly via metatable dispatch from lua_equal/lua_lessthan/lua_getfield/etc. (Hitting a crash in an assert after lua_equal is called. #259)
- Nothing, build · Fix flamegraph scripts to run under Python 2
- On the release page only:
  - Nothing, C API · `luaL_checkboolean`, `luaL_optboolean` (community, #221)
  - Nothing, embedder · Vectors widened to 4 components by a compile-time switch (community, #214)
  - Nothing, C API · `LUALIB_API` removed from method bodies (community, #235)
  - Nothing, C API · `LUA_GCCOUNTB` for `lua_gc` (community, #254)
  - Nothing, C API · Fix `luaL_sandbox` leaving a value on the stack (community, #253)
  - Nothing, build · VM defaults set by build defines (community, #260)
  - Nothing, C API · `luau_load` env by absolute index, `lua_absindex` (community, #263)
  - Nothing, C API · `lua_isvector`, `luaL_checkvector`, `luaL_optvector` (community, #261)
- Other: 6 in the language file.

### 0.505 · 2021-11-18 · [release](https://github.com/luau-lang/luau/releases/tag/0.505)

- Nothing, C API · Implement a C-friendly interface for compiler (luacode.h)
- Nothing, C API · Remove C++ features from lua.h (removed default arguments from luau_load and lua_pushcfunction)
- Nothing, C API · Fix lua_breakpoint behavior when enabled=false
- Nothing · Implement coroutine.close (RFC RFC: coroutine.close #88) Note, this introduces small breaking changes in lua.h: · `coroutine.close`. Anvil stops its threads with Roblox's `task.cancel` (`runtime.rs`, `until owner`); this adds nothing there.
- Nothing, C API · luau_load env argument is now required, pass an extra 0
- Nothing, C API · lua_pushcfunction now must be called with 3 arguments; if you were calling it with 2 arguments, pass an extra NULL; if you were calling it with 4, use lua_pushcclosure. These changes are necessary to make sure lua.h can be used from pure C - the future release will make it possible by adding an option to luaconf.h to change function name mangling to be C-compatible. We don't anticipate breaking the FFI interface in the future, but this change was necessary to restore C compatibility. Closes #121 Fixes #213
- Other: 2 in the language file.

### 0.504 · 2021-11-11 · [release](https://github.com/luau-lang/luau/releases/tag/0.504)

- Nothing, fix · Fix string.pack bug on ARM when packing negative numbers using unsigned formats
- Nothing · Implement bit32.countlz/countrz (RFC RFC: bit32.countlz/countrz #89) · A library call the Luau writer can use when an Anvil form needs to count bits; none does yet.
- Nothing, build · Minor compiler throughput optimization (~2% faster compilation)
- Nothing, build · Build fixes for fuzzing targets
- On the release page only:
  - Nothing, both faster · Length of a constant string folded at compile time (community, #141)
  - Nothing, CLI · REPL and analyze look for .luau before .lua (community, #124)
  - Nothing, C API · userdata in `lua_Callbacks` (community, #168)
  - Nothing, C API · Registry cannot be made read-only (community, #184)
  - Nothing, C API · Roblox-specific mutable globals removed (community, #185)
  - Nothing, CLI · Save bytecode to a file through the CLI (community, #170)
  - Nothing, build · Web REPL with Emscripten (community, #138)
  - Nothing, build · Fix compiling on an Android device (community, #199)
- Other: 4 in the language file.

### 0.503 · 2021-11-04 · [release](https://github.com/luau-lang/luau/releases/tag/0.503)

- Nothing, build · Fix a few issues encountered by UBSAN (and maybe fix s390x builds)
- Nothing, build · Fix gcc-11 test builds
- Nothing, fix · Fix a rare corner case where luau_load wouldn't wake inactive threads which could result in a use-after-free due to GC
- Nothing, CLI · Fix CLI crash when error object that's not a string escapes to top level
- Nothing, build · Fix Makefile suffixes on macOS
- On the release page only:
  - Nothing, build · Spelling fixes (community, #119)
- Other: 2 in the language file.

### 0.502 · 2021-11-04 · [sync commit](https://github.com/luau-lang/luau/commit/49b0c59eecbca8feb0996526636032742f08153d) (synced, never tagged: no release page)

- Nothing, build · Support for time tracing for analysis/compiler (not currently exposed through CLI)
- Nothing, fix · Remove last STL dependency from Luau.VM
- Nothing, build · Minor VS2022 performance tuning
- Other: 3 in the language file.

### 0.501 · 2021-10-29 · [release](https://github.com/luau-lang/luau/releases/tag/0.501)

- On the release page only:
  - Nothing · First open-source release · Luau's source opens; Anvil builds its test Luau from it (`tools/build-luau.sh`).

## Roblox release notes

Every release since January 2022, newest first: the Creator Hub page, the DevForum topic and its date. A line for each note in this area, with its status on the page when read (2026-12-14); then how many notes are other areas'.

### 750 · 2026-12-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-750) · [DevForum](https://devforum.roblox.com/t/5025242)

- Nothing, Studio tool · Updated the look of the Luau Heap profiler, fixing the window resize issues. (Pending)
- Other: 57 of 58 notes are other areas'.

### 749 · 2026-12-01 · [notes](https://create.roblox.com/docs/release-notes/release-notes-749) · [DevForum](https://devforum.roblox.com/t/5011481)

- Nothing · `@noinline` can be added as an attribute on functions to prevent the Luau compiler and runtime from attempting to inline them. (Pending) · `@noinline` on Roblox (Pending). Anvil wants Luau to inline; nothing to write.
- Nothing, Studio tool · Fixes an issue where MicroProfiler text would disappear. (Pending)
- Other: 26 of 28 notes are other areas'.

### 748 · 2026-11-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-748) · [DevForum](https://devforum.roblox.com/t/4994771)

- Other: 41 of 41 notes are other areas'.

### 747 · 2026-11-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-747) · [DevForum](https://devforum.roblox.com/t/4985911)

- Nothing, both faster · Improves performance of interacting with the `Datatype.Instance` type from Luau code with `--!native` by up to 15%. (Live) · Native code works with Instances up to 15% faster. Anvil's Luau gets it once native (brief "Faster Luau on Roblox").
- Nothing, both faster · Improves performance of metamethod lookup operation in Luau code with `--!native` by up to 17%. (Live) · Metamethod lookup in native code up to 17% faster.
- Nothing · Implements `Library.buffer.readvectorf32x2`, `Library.buffer.readvectorf32x3`, `Library.buffer.writevectorf32x2`, and `Library.buffer.writevectorf32x3`, which can be used to read/write vectors from/to buffers in a single instruction. This can be 2-3× faster than reading/writing individual float32s. (Pending) · The buffer vector functions on Roblox. Part of brief "Remote values packed into buffers".
- Nothing, Studio tool · Adds a server Microprofiler label when large streaming sets are present in streaming components. (Pending)
- Nothing, both faster · 1.5× faster `Datatype.CFrame` translation and 2× faster `Datatype.CFrame`/vector multiplication with Luau `--!native` on supported platforms. (Pending) · `CFrame` translation 1.5x and `CFrame` times vector 2x faster in native code (Pending). Anvil's Luau gets it once native (brief "Faster Luau on Roblox").
- Nothing · Luau code with `--!native` will be dynamically rebuilt to specialize hot-path execution for specific types without requiring manual type annotations (if the initial inferred type guess was wrong). (Pending) · Native code rebuilt for the types it meets, with no annotation needed (Pending). If it goes live, annotations may matter less; brief "Faster Luau on Roblox" measures with and without.
- Other: 25 of 31 notes are other areas'.

### 746 · 2026-11-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-746) · [DevForum](https://devforum.roblox.com/t/4977079)

- Other: 33 of 33 notes are other areas'.

### 745 · 2026-10-27 · [notes](https://create.roblox.com/docs/release-notes/release-notes-745) · [DevForum](https://devforum.roblox.com/t/4960754)

- Other: 29 of 29 notes are other areas'.

### 744 · 2026-10-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-744) · [DevForum](https://devforum.roblox.com/t/4949081)

- Nothing, fix · Fixes Luau `--!native` code crashing on an error on Intel-based Macbooks. (Live)
- Nothing, fix · Fixes an issue where an engine API whose yield was rejected could later resume the same thread at an unrelated suspension point. (Pending) · An engine call whose yield was rejected could resume the same thread later at another point. Anvil's threads wait on Roblox calls (`await`).
- Other: 15 of 17 notes are other areas'.

### 743 · 2026-10-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-743) · [DevForum](https://devforum.roblox.com/t/4936061)

- **Pain** · Immutable Luau locals which hold a literal constant value will not count towards the 200 local or upvalue limits. (Live) · Eases pain 9: a local holding a literal constant takes no slot. Anvil's optimizer already puts constant `let`s in place.
- **Pain** · Luau locals will stop counting towards the 200 local limit after their last use point in the enclosing scope rather than at the very end of the scope. (Live) · Eases pain 9 inside functions: a local stops counting after its last use. Anvil's top-level spill into `anvil_top` stays, since top-level names live as long as the module.
- Nothing, both faster · Improves performance of searching for an element (with no `__eq` metamethod) using `table.find` by 2-3x. (Live)
- **Faster** · Adds `Class.RunService:BindToSimulationParallel|BindToSimulationParallel` and `Class.RunService:BindToAnimationParallel|BindToAnimationParallel` as parallel Luau equivalents to `Class.RunService:BindToSimulation|BindToSimulation` and `Class.RunService:BindToAnimation|BindToAnimation`. (Pending) · `RunService:BindToSimulationParallel` and `BindToAnimationParallel` (Pending): a step bound to run in parallel. Anvil's `on step` runs serially on one VM. Brief "Parallel step".
- Other: 29 of 33 notes are other areas'.

### 742 · 2026-10-08 · [notes](https://create.roblox.com/docs/release-notes/release-notes-742) · [DevForum](https://devforum.roblox.com/t/4921935)

- Nothing, both faster · Optimizes the runtime speed of the `string.split` Luau API (open-source contribution from @gemtool). (Live)
- **Opens** · Adds `coroutine.finally` function which can be used to attach callbacks to coroutines which will be called when coroutine runs to completion or is explicitly cancelled. (Live) · `coroutine.finally` is Live on Roblox (742): a callback runs when a thread finishes or is cancelled. Anvil's `until owner` cancels threads with `task.cancel` (runtime.rs) and nothing runs after; cleanup a thread set up (a part, a connection) can now run (pains 18, 20). Brief "Thread cleanup".
- Other: 25 of 27 notes are other areas'.

### 741 · 2026-09-30 · [notes](https://create.roblox.com/docs/release-notes/release-notes-741) · [DevForum](https://devforum.roblox.com/t/4906281)

- Other: 17 of 17 notes are other areas'.

### 740 · 2026-09-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-740) · [DevForum](https://devforum.roblox.com/t/4888724)

- Other: 15 of 15 notes are other areas'.

### 739 · 2026-09-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-739) · [DevForum](https://devforum.roblox.com/t/4876745)

- Nothing, both faster · Improves performance of Luau tables when accessing with a dynamic key (`t[x]` - 10-18% faster read, 18-25% faster write) as well as improving performance of a rehash on a new key insertion. Non-numeric key insertion no longer causes pre-allocated array part to shrink (`t = table.create(N); t.x = y`). (Live)
- Nothing, both faster · Reduces the function dispatch cost of Luau metamethods by 5-25%. (Live)
- Nothing, both faster · Greatly reduces the overhead of Luau metamethod lookup for metatables frozen by `table.freeze`. (Live) · Metamethod lookup on frozen metatables is cheaper. Anvil's Luau sets no metatables; the bar sets none either.
- Other: 19 of 22 notes are other areas'.

### 738 · 2026-09-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-738) · [DevForum](https://devforum.roblox.com/t/4861725)

- Other: 26 of 26 notes are other areas'.

### 737 · 2026-09-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-737) · [DevForum](https://devforum.roblox.com/t/4848058)

- Other: 22 of 22 notes are other areas'.

### 736 · 2026-08-27 · [notes](https://create.roblox.com/docs/release-notes/release-notes-736) · [DevForum](https://devforum.roblox.com/t/4833635)

- Other: 17 of 17 notes are other areas'.

### 735 · 2026-08-20 · [notes](https://create.roblox.com/docs/release-notes/release-notes-735) · [DevForum](https://devforum.roblox.com/t/4821778)

- Other: 12 of 12 notes are other areas'.

### 734 · 2026-08-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-734) · [DevForum](https://devforum.roblox.com/t/4805175)

- Nothing · Fixes OverlapParams not being sent via `Class.Actor:SendMessage`. (Live) · `Actor:SendMessage` carries `OverlapParams`. Anvil sends no Actor messages yet (brief "Parallel step").
- Other: 25 of 26 notes are other areas'.

### 733 · 2026-08-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-733) · [DevForum](https://devforum.roblox.com/t/4779079)

- Other: 19 of 19 notes are other areas'.

### 732 · 2026-07-29 · [notes](https://create.roblox.com/docs/release-notes/release-notes-732) · [DevForum](https://devforum.roblox.com/t/4763851)

- Nothing, Studio tool · Fixes an issue where the MicroProfiler only showed local IP addresses when connecting to it. (Live)
- Nothing, Studio tool · Fixes a long-standing issue where MicroProfiler mislabeled code regions defined with `debug.profilebegin`/`profileend`. (Pending) · `debug.profilebegin`/`profileend` regions were mislabeled in the MicroProfiler. Anvil could label each handler and step with its Anvil name this way (brief "Profile labels").
- Other: 19 of 21 notes are other areas'.

### 731 · 2026-07-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-731) · [DevForum](https://devforum.roblox.com/t/4754888)

- Other: 14 of 14 notes are other areas'.

### 730 · 2026-07-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-730) · [DevForum](https://devforum.roblox.com/t/4737858)

- Other: 12 of 12 notes are other areas'.

### 729 · 2026-07-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-729) · [DevForum](https://devforum.roblox.com/t/4722823)

- Other: 14 of 14 notes are other areas'.

### 728 · 2026-07-01 · [notes](https://create.roblox.com/docs/release-notes/release-notes-728) · [DevForum](https://devforum.roblox.com/t/4712597)

- Other: 11 of 11 notes are other areas'.

### 727 · 2026-06-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-727) · [DevForum](https://devforum.roblox.com/t/4701561)

- Other: 28 of 28 notes are other areas'.

### 726 · 2026-06-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-726) · [DevForum](https://devforum.roblox.com/t/4687936)

- Other: 14 of 14 notes are other areas'.

### 725 · 2026-06-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-725) · [DevForum](https://devforum.roblox.com/t/4677220)

- Other: 19 of 19 notes are other areas'.

### 724 · 2026-06-04 · [notes](https://create.roblox.com/docs/release-notes/release-notes-724) · [DevForum](https://devforum.roblox.com/t/4668339)

- Other: 22 of 22 notes are other areas'.

### 723 · 2026-05-27 · [notes](https://create.roblox.com/docs/release-notes/release-notes-723) · [DevForum](https://devforum.roblox.com/t/4656384)

- Nothing, Studio tool · Fixes an issue where in-game zooming would affect MicroProfiler zoom even when it was not in focus. (Live)
- Other: 16 of 17 notes are other areas'.

### 722 · 2026-05-21 · [notes](https://create.roblox.com/docs/release-notes/release-notes-722) · [DevForum](https://devforum.roblox.com/t/4647110)

- Other: 13 of 13 notes are other areas'.

### 721 · 2026-05-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-721) · [DevForum](https://devforum.roblox.com/t/4636110)

- Nothing · Live Script reload now works for Parallel Luau. (Live) · Live script reload works for Parallel Luau. Brief "Parallel step".
- Other: 20 of 21 notes are other areas'.

### 720 · 2026-05-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-720) · [DevForum](https://devforum.roblox.com/t/4623772)

- Other: 12 of 12 notes are other areas'.

### 719 · 2026-04-30 · [notes](https://create.roblox.com/docs/release-notes/release-notes-719) · [DevForum](https://devforum.roblox.com/t/4606704)

- Other: 15 of 15 notes are other areas'.

### 718 · 2026-04-23 · [notes](https://create.roblox.com/docs/release-notes/release-notes-718) · [DevForum](https://devforum.roblox.com/t/4591930)

- Nothing, Studio tool · Adds Scene Analysis to Roblox Studio. This feature gives creators feedback on Script Memory, Audio Memory, Animation Memory, Instances and other project resource usage. See the developer forum for the full announcement. (Live) · Scene Analysis in Studio reports script memory (pain 38).
- Other: 20 of 21 notes are other areas'.

### 717 · 2026-04-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-717) · [DevForum](https://devforum.roblox.com/t/4579703)

- Other: 16 of 16 notes are other areas'.

### 716 · 2026-04-08 · [notes](https://create.roblox.com/docs/release-notes/release-notes-716) · [DevForum](https://devforum.roblox.com/t/4565301)

- Nothing, fix · Fixes a precision issue in `Library.math.noise()` for very large input values. (Pending) · `math.noise` gives more precise results for very large inputs; a game that seeds terrain with it may see small changes. Anvil's tests do not call it.
- Other: 20 of 21 notes are other areas'.

### 715 · 2026-04-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-715) · [DevForum](https://devforum.roblox.com/t/4556577)

- Nothing, Studio tool · Caps stack depth of in-game microprofiler to avoid buffer overrun crash. (Live)
- Other: 11 of 12 notes are other areas'.

### 714 · 2026-03-26 · [notes](https://create.roblox.com/docs/release-notes/release-notes-714) · [DevForum](https://devforum.roblox.com/t/4539851)

- Other: 16 of 16 notes are other areas'.

### 713 · 2026-03-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-713) · [DevForum](https://devforum.roblox.com/t/4526768)

- Nothing, fix · Fixes a bug that caused a crash by setting a breakpoint on native compiled function. (Live)
- Other: 14 of 15 notes are other areas'.

### 712 · 2026-03-12 · [notes](https://create.roblox.com/docs/release-notes/release-notes-712) · [DevForum](https://devforum.roblox.com/t/4515354)

- Other: 15 of 15 notes are other areas'.

### 711 · 2026-03-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-711) · [DevForum](https://devforum.roblox.com/t/4473831)

- Nothing · Implements several new math constants: `math.nan`, `math.e`, `math.phi`, `math.sqrt2`, and `math.tau`. (Live) · New `math` constants on Roblox; Anvil's optimizer folds numbers itself.
- Other: 18 of 19 notes are other areas'.

### 710 · 2026-02-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-710) · [DevForum](https://devforum.roblox.com/t/4441397)

- Other: 17 of 17 notes are other areas'.

### 709 · 2026-02-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-709) · [DevForum](https://devforum.roblox.com/t/4407584)

- Other: 16 of 16 notes are other areas'.

### 708 · 2026-02-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-708) · [DevForum](https://devforum.roblox.com/t/4354334)

- Other: 10 of 10 notes are other areas'.

### 707 · 2026-02-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-707) · [DevForum](https://devforum.roblox.com/t/4336810)

- Other: 15 of 15 notes are other areas'.

### 706 · 2026-01-30 · [notes](https://create.roblox.com/docs/release-notes/release-notes-706) · [DevForum](https://devforum.roblox.com/t/4313018)

- Nothing, Studio tool · Fixed an issue with **Performance** and **MicroProfiler** text display being corrupted. (Live)
- Other: 16 of 17 notes are other areas'.

### 705 · 2026-01-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-705) · [DevForum](https://devforum.roblox.com/t/4282121)

- Other: 21 of 21 notes are other areas'.

### 704 · 2026-01-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-704) · [DevForum](https://devforum.roblox.com/t/4260296)

- Other: 24 of 24 notes are other areas'.

### 703 · 2026-01-08 · [notes](https://create.roblox.com/docs/release-notes/release-notes-703) · [DevForum](https://devforum.roblox.com/t/4232806)

- Nothing, Studio tool · Ensure microprofiler displays memory categories when memory tracking is enabled. (Live)
- Other: 27 of 28 notes are other areas'.

### 702 · 2025-12-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-702) · [DevForum](https://devforum.roblox.com/t/4138975)

- Nothing, both faster · `string.char` and `string.sub` function calls can now be optimized to a string constant if the arguments are constants. (Live)
- Nothing, both faster · Luau compiler will inline function calls with constant arguments more often if those constants considerably simplify the called method body (cause branches to be removed). (Live)
- Nothing, Studio tool · Fixes an issue where text in Microprofiler and performance windows could take a long time to appear. (Live)
- Other: 22 of 25 notes are other areas'.

### 701 · 2025-12-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-701) · [DevForum](https://devforum.roblox.com/t/4114229)

- Nothing, both faster · Improves performance of `Class.Instance:GetChildren()` by 30-65%. (Live) · `Instance:GetChildren()` 30 to 65% faster.
- **Faster** · Improves property access performance in Luau `--!native` code for `Vector2`, `CFrame`, `RaycastResult`, `UDim`, `Color3`, and `NumberRange` type values when locals are properly type-annotated. This can make property access performance up to 20x faster. (Live) · In `--!native` code, reading properties of `Vector2`, `CFrame`, `RaycastResult`, `UDim`, `Color3` and `NumberRange` is up to 20x faster when the local is type-annotated. Anvil knows every type and writes no annotation. Brief "Faster Luau on Roblox".
- Nothing · Adds `math.isnan`, `math.isinf` and `math.isfinite` functions based on the Luau [math.isnan, math.isinf and math.isfinite for Math Library](https://rfcs.luau.org/math-isnan-isfinite-isinf.html) RFC. (Live) · `math.isnan`, `isinf`, `isfinite`. Anvil tests a sum for an infinity or NaN with `x * 0 == 0` (`runtime::WHOLE`); which is faster on Roblox is unmeasured, a question for step 12.
- Other: 14 of 17 notes are other areas'.

### 700 · 2025-11-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-700) · [DevForum](https://devforum.roblox.com/t/4083282)

- Nothing, both faster · Improves Luau buffer handling speed in `Class.HttpService:JSONEncode()` by 20-70% and in `Class.HttpService:JSONDecode()` by 20-140%. (Live) · `HttpService:JSONEncode`/`JSONDecode` 20 to 140% faster. Anvil's saved data goes through JSON (`anvil_encode`), so saving and loading get it.
- Other: 28 of 29 notes are other areas'.

### 699 · 2025-11-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-699) · [DevForum](https://devforum.roblox.com/t/4066099)

- Nothing, Studio tool · Fixes `Rx` "Batch Data" network events not expanding properly in the Microprofiler (`Tx` still not supported). (Live)
- Nothing, Studio tool · Fixed an issue where MicroProfiler and Performance panel text display was corrupted. (Live)
- Nothing, both faster · Improves performance of `Class.Instance` return by 30% with extra improvements for `Class.Instance:GetDescendants()` and `Class.Instance:QueryDescendants()` where large arrays are returned. (Live) · Returning an `Instance` to Luau 30% faster, more for `GetDescendants` and `QueryDescendants`.
- Nothing, Studio tool · Splits up the Microprofiler `Sound` scope into more meaningful phases of execution. (Live)
- Other: 18 of 22 notes are other areas'.

### 698 · 2025-11-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-698) · [DevForum](https://devforum.roblox.com/t/4050958)

- Nothing, Studio tool · The MicroProfiler's bottom-right line graph is now synchronized with the main profiler view. Your selected frame range is now highlighted in green on this graph, and you can left-click anywhere on it to instantly re-center the main profiler to that specific frame, making it much faster to find and inspect performance spikes. (Live)
- Nothing, Studio tool · Fix an issue that when inspecting the gui/fontdata memory category in the developer console, the client would crash. (Live)
- Nothing, Studio tool · Fixed an issue that caused MicroProfiler to capture too few frames. (Live)
- Other: 18 of 21 notes are other areas'.

### 697 · 2025-10-29 · [notes](https://create.roblox.com/docs/release-notes/release-notes-697) · [DevForum](https://devforum.roblox.com/t/4032740)

- Other: 17 of 17 notes are other areas'.

### 696 · 2025-10-23 · [notes](https://create.roblox.com/docs/release-notes/release-notes-696) · [DevForum](https://devforum.roblox.com/t/4021878)

- Nothing, Studio tool · MicroProfiler and Performance Panels now render using DPI-aware fonts and support multiple font sizes. (Live)
- Other: 10 of 11 notes are other areas'.

### 695 · 2025-10-16 · [notes](https://create.roblox.com/docs/release-notes/release-notes-695) · [DevForum](https://devforum.roblox.com/t/4010604)

- Nothing, Studio tool · Fixes drag in on-screen MicroProfiler when using touch input. (Live)
- Nothing, fix · Fixes incorrect `vector.lerp()` behavior for some inputs in Luau Native Code Generation. (Live)
- Other: 14 of 16 notes are other areas'.

### 694 · 2025-10-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-694) · [DevForum](https://devforum.roblox.com/t/3986332)

- Nothing, fix · Errors that are thrown before Luau thread was able to start like 'C stack overflow', 'Not running script because past shutdown deadline' and others will now include information about the call target. (Live)
- Nothing, fix · If Luau native code generation is not available on the device, only a single error message will be reported. (Live) · A device without native code reports one error, not many. PC, Mac and iOS clients have no native code (luau.md); an Anvil client module marked native would cost nothing there.
- Nothing, Studio tool · MicroProfiler: When the on-screen UI is switched to Hidden mode, clicks now pass through it as expected. (Live)
- Other: 16 of 19 notes are other areas'.

### 693 · 2025-10-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-693) · [DevForum](https://devforum.roblox.com/t/3972635)

- Nothing, fix · Using Luau 'pcall' and 'xpcall' functions no longer counts towards the C call stack limit, extending potential recursion depth with protected calls from 200 to 20000 (note that 'pcall'/'xpcall' call itself still counts towards the Luau call stack limit). (Live) · A recursion through `pcall` reaches 20,000 calls, not 200. Anvil's `try` on a Roblox call is a `pcall`.
- Nothing, Studio tool · MicroProfiler counters now display a breakdown of Luau Heap memory use of each DataModel and VM group. Additionally, execution time of each VM will be displayed. 'lua/heap' group has been split into 'Luau/heap' and 'Luau/heap_core' to exclude plugin and core script memory use from the existing memory category. (Live) · The MicroProfiler shows Luau heap use and time per VM, Actors included (pains 38, 39).
- Nothing, Studio tool · Microprofiler no longer incurs additional CPU overhead when turned off when previously enabled in the same client session. (Live)
- Other: 18 of 21 notes are other areas'.

### 692 · 2025-09-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-692) · [DevForum](https://devforum.roblox.com/t/3956673)

- Nothing, both faster · When the expression inside an interpolated string is known to be a string, it's embedded into a formatting string during compilation. If an interpolated string contains only constant strings, it’s replaced with a single constant. (Live)
- Other: 16 of 17 notes are other areas'.

### 691 · 2025-09-18 · [notes](https://create.roblox.com/docs/release-notes/release-notes-691) · [DevForum](https://devforum.roblox.com/t/3941935)

- Nothing, fix · Fixes an issue where `typeof` with a vector value known at compile time would incorrectly return "vector" instead of "Vector3". (Live)
- Other: 14 of 15 notes are other areas'.

### 690 · 2025-09-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-690) · [DevForum](https://devforum.roblox.com/t/3930113)

- Nothing, fix · Luau native code generation has been improved to avoid cases of lowering failures on arm64. One failure case was compiling certain hashing algorithm implementations like Blake2b. (Live)
- Other: 11 of 12 notes are other areas'.

### 689 · 2025-09-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-689) · [DevForum](https://devforum.roblox.com/t/3917086)

- Other: 20 of 20 notes are other areas'.

### 688 · 2025-08-27 · [notes](https://create.roblox.com/docs/release-notes/release-notes-688) · [DevForum](https://devforum.roblox.com/t/3903938)

- Nothing · Adds `vector.lerp()` to the standard Luau library. (Live) · `vector.lerp` on Roblox, the twin of `Vector3:Lerp`. Brief "Faster Luau on Roblox".
- Nothing · Improves the error message thrown if `Actor:BindToMessage` is called in a ModuleScript. (Live) · A clearer error for `Actor:BindToMessage` in a ModuleScript. Brief "Parallel step".
- Other: 15 of 17 notes are other areas'.

### 687 · 2025-08-20 · [notes](https://create.roblox.com/docs/release-notes/release-notes-687) · [DevForum](https://devforum.roblox.com/t/3891303)

- Nothing, Studio tool · Fixes an issue where Studio would crash when mouse is hovering the "Help" menu item of the MicroProfiler. (Live)
- Nothing, Studio tool · MicroProfiler can now display more blocks on large zoom out without UI elements disappearing. (Live)
- Other: 19 of 21 notes are other areas'.

### 686 · 2025-08-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-686) · [DevForum](https://devforum.roblox.com/t/3880341)

- Nothing · Fixed crashes when calling SharedTable:Clone. (Live) · A `SharedTable:Clone` crash, fixed. Brief "Parallel step".
- Other: 24 of 25 notes are other areas'.

### 685 · 2025-08-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-685) · [DevForum](https://devforum.roblox.com/t/3866679)

- Nothing, Studio tool · In the MicroProfiler, adds a new category under X-Ray mode that allows you to view network traffic. Before generating a dump, select a verbosity level in the MicroProfiler overlay "Network" menu. When viewing the dump, select "Network" in the X-Ray menu. (Live)
- Other: 19 of 20 notes are other areas'.

### 684 · 2025-07-31 · [notes](https://create.roblox.com/docs/release-notes/release-notes-684) · [DevForum](https://devforum.roblox.com/t/3852272)

- Nothing, Studio tool · Restores Luau Heap snapshot grouping by `ModuleScript`. (Live)
- Nothing, Studio tool · Luau Heap report now includes string object data overhead in the string object size. (Live)
- Other: 15 of 17 notes are other areas'.

### 683 · 2025-07-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-683) · [DevForum](https://devforum.roblox.com/t/3838375)

- Other: 29 of 29 notes are other areas'.

### 682 · 2025-07-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-682) · [DevForum](https://devforum.roblox.com/t/3819078)

- Other: 12 of 12 notes are other areas'.

### 681 · 2025-07-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-681) · [DevForum](https://devforum.roblox.com/t/3808110)

- Nothing, Studio tool · The `Info` section of MicroProfiler dumps has been reformatted, being properly encoded when exporting as JSON. (Pending)
- Other: 15 of 16 notes are other areas'.

### 680 · 2025-07-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-680) · [DevForum](https://devforum.roblox.com/t/3808107)

- Other: 22 of 22 notes are other areas'.

### 679 · 2025-06-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-679) · [DevForum](https://devforum.roblox.com/t/3781819)

- Nothing, Studio tool · Fixes an issue where the Luau Heap report displayed the same path information in the Unique References section. (Live)
- Other: 12 of 13 notes are other areas'.

### 678 · 2025-06-20 · [notes](https://create.roblox.com/docs/release-notes/release-notes-678) · [DevForum](https://devforum.roblox.com/t/3763630)

- Other: 15 of 15 notes are other areas'.

### 677 · 2025-06-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-677) · [DevForum](https://devforum.roblox.com/t/3708177)

- Other: 26 of 26 notes are other areas'.

### 676 · 2025-06-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-676) · [DevForum](https://devforum.roblox.com/t/3678740)

- Nothing, both faster · Optimized module script loading leading to reduced memory usage, especially for Windows users. (Live) · ModuleScript loading uses less memory; Anvil's game is one module a side.
- Other: 12 of 13 notes are other areas'.

### 675 · 2025-05-29 · [notes](https://create.roblox.com/docs/release-notes/release-notes-675) · [DevForum](https://devforum.roblox.com/t/3669501)

- Nothing, Studio tool · Improves display names of threads, closures, and their prototypes in the Luau Heap Profiler using "thread at name:line source", "name:line source" and "proto name:line source" formats. (Live)
- Other: 13 of 14 notes are other areas'.

### 674 · 2025-05-21 · [notes](https://create.roblox.com/docs/release-notes/release-notes-674) · [DevForum](https://devforum.roblox.com/t/3659855)

- Other: 25 of 25 notes are other areas'.

### 673 · 2025-05-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-673) · [DevForum](https://devforum.roblox.com/t/3650413)

- Other: 11 of 11 notes are other areas'.

### 672 · 2025-05-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-672) · [DevForum](https://devforum.roblox.com/t/3641779)

- Nothing, Studio tool · Renames the `?` tab in MicroProfiler HTML dumps to `Info` for better clarity. (Live)
- Other: 14 of 15 notes are other areas'.

### 671 · 2025-05-01 · [notes](https://create.roblox.com/docs/release-notes/release-notes-671) · [DevForum](https://devforum.roblox.com/t/3634028)

- Other: 20 of 20 notes are other areas'.

### 670 · 2025-04-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-670) · [DevForum](https://devforum.roblox.com/t/3625072)

- Other: 19 of 19 notes are other areas'.

### 669 · 2025-04-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-669) · [DevForum](https://devforum.roblox.com/t/3609229)

- Other: 17 of 17 notes are other areas'.

### 668 · 2025-04-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-668) · [DevForum](https://devforum.roblox.com/t/3600357)

- Nothing, Studio tool · Fixes long heap profiler entries to be properly cut off instead of disappearing. (Live)
- Other: 22 of 23 notes are other areas'.

### 667 · 2025-04-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-667) · [DevForum](https://devforum.roblox.com/t/3592590)

- Other: 28 of 28 notes are other areas'.

### 666 · 2025-03-26 · [notes](https://create.roblox.com/docs/release-notes/release-notes-666) · [DevForum](https://devforum.roblox.com/t/3574777)

- Nothing, Studio tool · MicroProfiler on-screen UI can be easily closed now. (Live)
- Other: 13 of 14 notes are other areas'.

### 665 · 2025-03-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-665) · [DevForum](https://devforum.roblox.com/t/3557987)

- Other: 16 of 16 notes are other areas'.

### 664 · 2025-03-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-664) · [DevForum](https://devforum.roblox.com/t/3548793)

- Other: 19 of 19 notes are other areas'.

### 663 · 2025-03-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-663) · [DevForum](https://devforum.roblox.com/t/3530644)

- Other: 13 of 13 notes are other areas'.

### 662 · 2025-02-27 · [notes](https://create.roblox.com/docs/release-notes/release-notes-662) · [DevForum](https://devforum.roblox.com/t/3513171)

- Nothing, Studio tool · `Runtime/Sleep` profiles in the MicroProfiler are now visually semi-transparent. (Live)
- Other: 11 of 12 notes are other areas'.

### 661 · 2025-02-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-661) · [DevForum](https://devforum.roblox.com/t/3489952)

- Nothing, Studio tool · MicroProfiler now shows the links between scopes that are part of the same job. (Live)
- Nothing, fix · Using `%c` with a 0 value in Luau `Library.string.format()` now appends `\0` to the string instead of skipping the value. (Live)
- Other: 8 of 10 notes are other areas'.

### 660 · 2025-02-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-660) · [DevForum](https://devforum.roblox.com/t/3474781)

- Nothing, fix · Improves script paths in the Luau error message call stack section in cases where scripts are cloned/moved in the DataModel. (Live) · Clearer script paths in Luau error stacks. Anvil's line map turns Roblox's lines into Anvil's (`tools/roblox-run.py`); nothing to change.
- Other: 16 of 17 notes are other areas'.

### 659 · 2025-02-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-659) · [DevForum](https://devforum.roblox.com/t/3450287)

- Other: 16 of 16 notes are other areas'.

### 658 · 2025-01-30 · [notes](https://create.roblox.com/docs/release-notes/release-notes-658) · [DevForum](https://devforum.roblox.com/t/3429284)

- Other: 12 of 12 notes are other areas'.

### 657 · 2025-01-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-657) · [DevForum](https://devforum.roblox.com/t/3405042)

- Other: 15 of 15 notes are other areas'.

### 656 · 2025-01-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-656) · [DevForum](https://devforum.roblox.com/t/3383932)

- Nothing · Adds `buffer.readbits` and `buffer.writebits` functions to the Luau buffer library. (Live) · `buffer.readbits`/`writebits` on Roblox. Part of brief "Remote values packed into buffers".
- Nothing · Adds Luau `math.lerp` method to interpolate numbers. (Live) · `math.lerp` on Roblox; Anvil reaches the `math` library already.
- Nothing, Studio tool · Corrects inaccurate median calculation in the web-based MicroProfiler JSON export. (Live)
- Nothing, fix · Fixes an issue where "Function encountered an internal lowering failure" was reported on native functions with a large number of table accesses. (Live)
- Other: 19 of 23 notes are other areas'.

### 655 · 2025-01-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-655) · [DevForum](https://devforum.roblox.com/t/3363431)

- Other: 22 of 22 notes are other areas'.

### 654 · 2024-12-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-654) · [DevForum](https://devforum.roblox.com/t/3301650)

- Other: 6 of 6 notes are other areas'.

### 653 · 2024-12-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-653) · [DevForum](https://devforum.roblox.com/t/3295145)

- Other: 17 of 17 notes are other areas'.

### 652 · 2024-11-21 · [notes](https://create.roblox.com/docs/release-notes/release-notes-652) · [DevForum](https://devforum.roblox.com/t/3268227)

- Other: 16 of 16 notes are other areas'.

### 651 · 2024-11-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-651) · [DevForum](https://devforum.roblox.com/t/3258550)

- Other: 16 of 16 notes are other areas'.

### 650 · 2024-11-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-650) · [DevForum](https://devforum.roblox.com/t/3250394)

- **Faster** · Adds extended vector library based on [Vector RFC](https://rfcs.luau.org/vector-library.html). Using library functions instead of Vector3 methods provides ~10% improvement in performance. (Live) · Roblox's `vector` library, "~10% improvement in performance" over `Vector3` methods. Anvil writes it for `Magnitude` and `Unit` only. Brief "Faster Luau on Roblox".
- Nothing, both faster · Adds native code generation for Luau vector library functions to improve performance. (Live)
- Nothing, both faster · Optimized Luau atomic type creation (Vector2, CFrame, and others) three times faster. As an example, this makes Vector2 operations returning Vector2 (operators, Min/Max) operations 30% faster. (Live) · `Vector2`, `CFrame` and other value types made 3x faster; `Vector2` operations 30% faster.
- Other: 24 of 27 notes are other areas'.

### 649 · 2024-10-31 · [notes](https://create.roblox.com/docs/release-notes/release-notes-649) · [DevForum](https://devforum.roblox.com/t/3238080)

- Other: 19 of 19 notes are other areas'.

### 648 · 2024-10-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-648) · [DevForum](https://devforum.roblox.com/t/3226790)

- Nothing · Adds `math.map` function to Luau which allows remapping a value from one range onto a different range. More info can be found in the proposal: [https://rfcs.luau.org/function-math-map.html](https://rfcs.luau.org/function-math-map.html) (Live) · `math.map` on Roblox; Anvil reaches the `math` library already.
- Other: 19 of 20 notes are other areas'.

### 647 · 2024-10-18 · [notes](https://create.roblox.com/docs/release-notes/release-notes-647) · [DevForum](https://devforum.roblox.com/t/3218531)

- Nothing, Studio tool · MicroProfiler in Roblox Studio now includes a flamegraph profiler for memory allocation frequency inside Luau scripts. (Live) · The MicroProfiler's flame graph of Luau allocations (pain 38).
- Other: 11 of 12 notes are other areas'.

### 646 · 2024-10-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-646) · [DevForum](https://devforum.roblox.com/t/3189472)

- Nothing, Studio tool · MicroProfiler in Studio now includes a flame-graph option for Luau Script profiler, without the need to open Developer Tools. (Live)
- Nothing, Studio tool · Fixes a possible crash if more than 48 groups are added in the MicroProfiler. (Live)
- Other: 12 of 14 notes are other areas'.

### 645 · 2024-10-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-645) · [DevForum](https://devforum.roblox.com/t/3181332)

- Nothing · Adds parallel-script reads in the `Class.Lighting` singleton for the `Class.Lighting:GetMoonDirection()|GetMoonDirection()`, `Class.Lighting:GetSunDirection()|GetSunDirection()`, and `Class.Lighting:GetMinutesAfterMidnight()|GetMinutesAfterMidnight()` methods. (Live) · `Lighting` reads allowed in parallel. Brief "Parallel step".
- Nothing, fix · Fixes an issue where scripts could not be destroyed while yielding via `task.wait()/delay()/desynchronize()` with Deferred signaling enabled. (Live)
- Nothing, Studio tool · Fixes mouse interactions with MicroProfiler when device emulation is used and scaling is "Physical Size" or "Fit to Window". (Live)
- Other: 12 of 15 notes are other areas'.

### 644 · 2024-09-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-644) · [DevForum](https://devforum.roblox.com/t/3172374)

- Other: 17 of 17 notes are other areas'.

### 643 · 2024-09-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-643) · [DevForum](https://devforum.roblox.com/t/3172373)

- Nothing, Studio tool · Adds MicroProfiler scopes relating to async light chunk processing. (Live)
- Other: 8 of 9 notes are other areas'.

### 642 · 2024-09-12 · [notes](https://create.roblox.com/docs/release-notes/release-notes-642) · [DevForum](https://devforum.roblox.com/t/3155875)

- Nothing · Fixes a bug with updating SharedTable values. (Live) · A `SharedTable` fix. Brief "Parallel step".
- Other: 13 of 14 notes are other areas'.

### 641 · 2024-09-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-641) · [DevForum](https://devforum.roblox.com/t/3147585)

- Nothing, Studio tool · MicroProfiler dumps can now be compared with each other. (Live)
- Other: 9 of 10 notes are other areas'.

### 640 · 2024-08-29 · [notes](https://create.roblox.com/docs/release-notes/release-notes-640) · [DevForum](https://devforum.roblox.com/t/3139165)

- Other: 17 of 17 notes are other areas'.

### 639 · 2024-08-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-639) · [DevForum](https://devforum.roblox.com/t/3129928)

- Nothing, both faster · Optimizes the performance of reflection for `Class.WorldRoot:GetPartsInPart()`, `Class.WorldRoot:GetPartBoundsInBox()`, and `Class.WorldRoot:GetPartBoundsInRadius()`. (Live) · Faster reflection for `GetPartsInPart` and the bounds queries.
- Other: 11 of 12 notes are other areas'.

### 638 · 2024-08-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-638) · [DevForum](https://devforum.roblox.com/t/3119723)

- Other: 11 of 11 notes are other areas'.

### 637 · 2024-08-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-637) · [DevForum](https://devforum.roblox.com/t/3109516)

- Nothing · Changes the error message to clarify that `BindToMessage(Parallel)` can be called from ModuleScripts, just not while the module is being required. (Live) · `BindToMessageParallel` from a ModuleScript. Anvil writes no parallel code yet (brief "Parallel step").
- Other: 20 of 21 notes are other areas'.

### 636 · 2024-07-31 · [notes](https://create.roblox.com/docs/release-notes/release-notes-636) · [DevForum](https://devforum.roblox.com/t/3096692)

- Other: 15 of 15 notes are other areas'.

### 635 · 2024-07-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-635) · [DevForum](https://devforum.roblox.com/t/3087073)

- Other: 9 of 9 notes are other areas'.

### 634 · 2024-07-18 · [notes](https://create.roblox.com/docs/release-notes/release-notes-634) · [DevForum](https://devforum.roblox.com/t/3076149)

- Other: 11 of 11 notes are other areas'.

### 633 · 2024-07-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-633) · [DevForum](https://devforum.roblox.com/t/3064346)

- Other: 13 of 13 notes are other areas'.

### 632 · 2024-07-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-632) · [DevForum](https://devforum.roblox.com/t/3064345)

- Other: 18 of 18 notes are other areas'.

### 631 · 2024-06-28 · [notes](https://create.roblox.com/docs/release-notes/release-notes-631) · [DevForum](https://devforum.roblox.com/t/3042904)

- Nothing · The linter now issues warnings for using `@native` attribute on functions in native modules. (Live) · A lint on `@native` inside a `--!native` module; Anvil writes neither yet (brief "Faster Luau on Roblox").
- Other: 10 of 11 notes are other areas'.

### 630 · 2024-06-21 · [notes](https://create.roblox.com/docs/release-notes/release-notes-630) · [DevForum](https://devforum.roblox.com/t/3033527)

- Nothing, Studio tool · Improves the flame graph UI for **Microprofiler**. (Live)
- **Faster** · Introduces `@native` attribute to enable native compilation of individual Luau functions. (Live) · `@native` on Roblox: one function compiled natively. Anvil writes neither `--!native` nor `@native` (pain 37). Brief "Faster Luau on Roblox".
- Other: 26 of 28 notes are other areas'.

### 629 · 2024-06-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-629) · [DevForum](https://devforum.roblox.com/t/3021453)

- Nothing, Studio tool · MicroProfiler can now show memory allocation intensity, export summary graphs on CPU and memory usage, and captures are now five times more compact. (Live)
- Nothing, both faster · Optimized reflection for all Lua APIs that take arrays of instances as parameters. (Live) · Faster reflection for every API that takes an array of Instances.
- Nothing, fix · Fixed an issue with 'cannot resume dead coroutine' being reported when using `task.cancel` on a thread that is waiting inside an async Roblox API method. (Live) · `task.cancel` on a thread waiting inside an async Roblox call no longer errors. Anvil's `until owner` cancels such threads.
- Nothing · Fixed an issue where calling `ConnectParallel` from a ModuleScript being required would cause an error even if it was required by a script descended from an Actor. (Live) · `ConnectParallel` from a required ModuleScript under an Actor. Brief "Parallel step".
- Other: 13 of 17 notes are other areas'.

### 628 · 2024-06-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-628) · [DevForum](https://devforum.roblox.com/t/3006260)

- Nothing, Studio tool · Luau Heap Profiler (in Developer Console) snapshotting process has been optimized to prevent timeouts when it is used on live game servers. (Live) · The Luau Heap snapshot no longer times out on live servers (pain 38).
- Nothing · Improved error detection and reporting for `RBXScriptSignal::ConnectParallel`. (Live) · Better errors for `ConnectParallel`. Brief "Parallel step".
- Other: 9 of 11 notes are other areas'.

### 627 · 2024-05-30 · [notes](https://create.roblox.com/docs/release-notes/release-notes-627) · [DevForum](https://devforum.roblox.com/t/2996252)

- Other: 13 of 13 notes are other areas'.

### 626 · 2024-05-30 · [notes](https://create.roblox.com/docs/release-notes/release-notes-626) · [DevForum](https://devforum.roblox.com/t/2996431)

- Nothing, fix · Luau garbage collection now has a chance to collect the result table of a `Class.ModuleScript` after Destroy has been called. The `Class.ModuleScript` can only be required after Destroy if either it has never been required before or if scripts still hold a reference to the result table/function from the `require`. (Live)
- Other: 9 of 10 notes are other areas'.

### 625 · 2024-05-16 · [notes](https://create.roblox.com/docs/release-notes/release-notes-625) · [DevForum](https://devforum.roblox.com/t/2971866)

- Other: 8 of 8 notes are other areas'.

### 624 · 2024-05-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-624) · [DevForum](https://devforum.roblox.com/t/2963809)

- Nothing, both faster · Improves `table.maxn()` method to be 5-14x times faster than before. Does not affect `table.getn()` or `#t`. (Live)
- Nothing, both faster · Optimizes the `table.concat` method to perform 2x faster when delimiter string parameter is not used or empty; improves performance by 40% when delimiter is used. (Live)
- Other: 13 of 15 notes are other areas'.

### 623 · 2024-05-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-623) · [DevForum](https://devforum.roblox.com/t/2954693)

- Other: 14 of 14 notes are other areas'.

### 622 · 2024-04-26 · [notes](https://create.roblox.com/docs/release-notes/release-notes-622) · [DevForum](https://devforum.roblox.com/t/2946654)

- Nothing, Studio tool · Fixes an issue where DevConsole may error while using the ScriptProfiler with Live updating enabled. (Live)
- Other: 12 of 13 notes are other areas'.

### 621 · 2024-04-18 · [notes](https://create.roblox.com/docs/release-notes/release-notes-621) · [DevForum](https://devforum.roblox.com/t/2935932)

- Nothing, Studio tool · ScriptProfiler now remembers the state of expanded entries in the Callgraph view. (Live)
- Other: 9 of 10 notes are other areas'.

### 620 · 2024-04-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-620) · [DevForum](https://devforum.roblox.com/t/2924543)

- Nothing, Studio tool · Replaces utility buttons in the ScriptProfiler with a dedicated settings screen on mobile platforms. (Live)
- **Pain** · Adds a new ScriptProfilerService that's accessible from plugin scripts to control the ScriptProfiler and request profiling data. (Pending) · Eases pain 39: `ScriptProfilerService` lets a plugin start the ScriptProfiler and read its data (Pending). Anvil's Studio sync (step 8) could show a profile by Anvil line through the line map. Noted for step 8; no work now.
- Nothing, Studio tool · Fixes an issue where the ScriptProfiler throws an error when Average is set, and Live Update is being used. (Live)
- Other: 12 of 15 notes are other areas'.

### 619 · 2024-04-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-619) · [DevForum](https://devforum.roblox.com/t/2911292)

- Nothing, fix · Luau Native Code beta will now report more detailed error messages for script compilation failures. (Live)
- Other: 12 of 13 notes are other areas'.

### 618 · 2024-03-28 · [notes](https://create.roblox.com/docs/release-notes/release-notes-618) · [DevForum](https://devforum.roblox.com/t/2893956)

- Nothing, Studio tool · In the ScriptProfiler Functions view, anonymous entries now display their source location by default, instead of "<anonymous>". (Live)
- Nothing, Studio tool · Fixed an issue where ScriptProfiler does not display the source code location information of a node when that node is set as the root node. (Live)
- Nothing, Studio tool · Adds a toggle to ScriptProfiler to show or hide GC overhead in timing displays. (Live)
- Nothing, Studio tool · ScriptProfiler now remembers the state of expanded entries in the Callgraph view. (Live)
- Other: 10 of 14 notes are other areas'.

### 617 · 2024-03-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-617) · [DevForum](https://devforum.roblox.com/t/2885564)

- Nothing, Studio tool · Luau Heap tool in Developer Console now includes memory taken by functions compiled natively (under Luau Native Code Studio beta). (Live)
- Nothing, fix · Fixes a bug where threads created by task.spawn have a suspended status on completion if they return a value. (Live)
- Nothing, Studio tool · Fix DevConsole tabs list not scrolling far enough to select ScriptProfiler and LuauHeap tabs on mobile devices. (Live)
- Other: 18 of 21 notes are other areas'.

### 616 · 2024-03-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-616) · [DevForum](https://devforum.roblox.com/t/2876210)

- Other: 20 of 20 notes are other areas'.

### 615 · 2024-03-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-615) · [DevForum](https://devforum.roblox.com/t/2868216)

- Nothing, both faster · Improves the Luau object allocation scheme that affects coroutine/thread creation performance (up to 15% faster) as well as table construction for 17-32 keys or 33-64 array elements (up to 30% faster). (Live)
- Other: 21 of 22 notes are other areas'.

### 614 · 2024-02-29 · [notes](https://create.roblox.com/docs/release-notes/release-notes-614) · [DevForum](https://devforum.roblox.com/t/2860242)

- Nothing, Studio tool · Adds a toggle to the ScriptProfiler to hide GC overhead in listed timings. (Live)
- Nothing, Studio tool · In the **LuauHeap** section of the Developer Console, it is now possible to click on '...' entries of the snapshot graph to expand all the hidden keys. (Live)
- Nothing, Studio tool · Shows a simpler UI layout for ScriptProfiler on small form factor devices. (Live)
- Other: 17 of 20 notes are other areas'.

### 613 · 2024-02-26 · [notes](https://create.roblox.com/docs/release-notes/release-notes-613) · [DevForum](https://devforum.roblox.com/t/2854274)

- Nothing, Studio tool · Fixed server-side Luau Heap capture not displaying any data in the Developer Console. (Live)
- Nothing, Studio tool · Adds a checkbox to ScriptProfiler to hide or show code executed by plugins. (Pending)
- Other: 13 of 15 notes are other areas'.

### 612 · 2024-02-20 · [notes](https://create.roblox.com/docs/release-notes/release-notes-612) · [DevForum](https://devforum.roblox.com/t/2845879)

- Other: 10 of 10 notes are other areas'.

### 611 · 2024-02-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-611) · [DevForum](https://devforum.roblox.com/t/2830001)

- Other: 9 of 9 notes are other areas'.

### 610 · 2024-02-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-610) · [DevForum](https://devforum.roblox.com/t/2819834)

- Other: 10 of 10 notes are other areas'.

### 609 · 2024-01-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-609) · [DevForum](https://devforum.roblox.com/t/2808706)

- Nothing, Studio tool · Adds a checkbox to ScriptProfiler to hide or show code executed by plugins. (Live)
- Other: 7 of 8 notes are other areas'.

### 608 · 2024-01-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-608) · [DevForum](https://devforum.roblox.com/t/2799963)

- Nothing, Studio tool · Adds an export utility to ScriptProfiler to save profiling data to disk. (Live)
- Nothing, fix · Luau 'tostring' function no longer adds '.' in scientific notation of numbers like '1e+24' (when there is no fractional part). (Live)
- Other: 12 of 14 notes are other areas'.

### 607 · 2024-01-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-607) · [DevForum](https://devforum.roblox.com/t/2788808)

- Nothing, Studio tool · LuauHeap tool inside Developer Console will allow Luau VM memory use exploration on both Client and RCC with an additional ability to compare memory consumption changes over time and find unparented DataModel instance references pinned inside scripts. (Live) · The Luau Heap tool in the Developer Console, on client and server (pain 38).
- Nothing, Studio tool · Fixes an issue where the Script Profiler may display an incorrect session duration value while live updating is enabled. (Live)
- Nothing, Studio tool · Fixes the "Functions" view in the Script Profiler not displaying averaged results when using the "Average" button. (Live)
- Nothing, Studio tool · Fixes live updating not working within the "Functions" view of the Script Profiler. (Live)
- Nothing, Studio tool · Fixes ordering of entries in the "Functions" tab of the Script Profiler to be sorted by longest duration to shortest duration. (Live)
- Other: 19 of 24 notes are other areas'.

### 606 · 2024-01-16 · [notes](https://create.roblox.com/docs/release-notes/release-notes-606) · [DevForum](https://devforum.roblox.com/t/2795983)

- Other: 19 of 19 notes are other areas'.

### 605 · 2023-12-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-605) · [DevForum](https://devforum.roblox.com/t/2747255)

- Nothing, Studio tool · Adds a settings button to display averaged values in Script Profiler. (Live)
- Nothing, Studio tool · Implements search-term filtering in Script Profiler. (Live)
- Other: 13 of 15 notes are other areas'.

### 604 · 2023-12-01 · [notes](https://create.roblox.com/docs/release-notes/release-notes-604) · [DevForum](https://devforum.roblox.com/t/2726071)

- Nothing · Adds :Ceil(), :Floor(), and :Round() functions to Vector2 and Vector3 for component-wise integer rounding. (Live) · `Vector3:Floor`, `Ceil` and `Round`, whose `vector.floor` and `vector.ceil` twins brief "Faster Luau on Roblox" covers.
- Other: 7 of 8 notes are other areas'.

### 603 · 2023-11-16 · [notes](https://create.roblox.com/docs/release-notes/release-notes-603) · [DevForum](https://devforum.roblox.com/t/2703779)

- Nothing, both faster · Luau compiler now detects cases when a 'then' body in an 'if..then' statement doesn't need to be evaluated. Previously, in some rare cases, these weren't handled. (Live)
- Nothing · SharedTable string keys can now contain embedded null characters. (Live) · `SharedTable` string keys may hold `\0`. Brief "Parallel step".
- Other: 15 of 17 notes are other areas'.

### 602 · 2023-11-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-602) · [DevForum](https://devforum.roblox.com/t/2694799)

- Other: 6 of 6 notes are other areas'.

### 601 · 2023-11-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-601) · [DevForum](https://devforum.roblox.com/t/2688858)

- Nothing · bit32 library now provides a byteswap function for working with big-endian binary data (thanks to Dekkonot for the contribution) (Live) · `bit32.byteswap` on Roblox; `buffer` writes little-endian everywhere, so nothing needs it.
- Other: 7 of 8 notes are other areas'.

### 600 · 2023-10-27 · [notes](https://create.roblox.com/docs/release-notes/release-notes-600) · [DevForum](https://devforum.roblox.com/t/2663077)

- Nothing, Studio tool · Add a tab to ScriptProfiler that displays all recorded functions in a flat list, sorted by aggregated execution time. (Live)
- Nothing, Studio tool · Adds live updating of Script Profiler data while the profiler is running. (Pending)
- Other: 14 of 16 notes are other areas'.

### 599 · 2023-10-20 · [notes](https://create.roblox.com/docs/release-notes/release-notes-599) · [DevForum](https://devforum.roblox.com/t/2654078)

- Nothing, Studio tool · Add a toggle to ScriptProfiler to run the profiler for predetermined lengths of time. (Live)
- Other: 12 of 13 notes are other areas'.

### 598 · 2023-10-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-598) · [DevForum](https://devforum.roblox.com/t/2645213)

- Other: 7 of 7 notes are other areas'.

### 597 · 2023-10-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-597) · [DevForum](https://devforum.roblox.com/t/2634731)

- Nothing, Studio tool · Fix a ScriptProfiler issue where the state of the profiler UI is reset upon minimizing DevConsole. (Live)
- Nothing, Studio tool · Adds a field to the ScriptProfiler window that displays the length of the profiling session. (Live)
- Other: 10 of 12 notes are other areas'.

### 596 · 2023-09-28 · [notes](https://create.roblox.com/docs/release-notes/release-notes-596) · [DevForum](https://devforum.roblox.com/t/2622122)

- Other: 13 of 13 notes are other areas'.

### 595 · 2023-09-21 · [notes](https://create.roblox.com/docs/release-notes/release-notes-595) · [DevForum](https://devforum.roblox.com/t/2608812)

- Nothing, Studio tool · Fixes an issue with some Roblox API functions not being recorded in the Script Profiler, such as `Class.AudioAnalyzer.GetSpectrum`, `Class.Terrain.ReadVoxels`, and `Class.Instance.GetDescendants`. (Live)
- Other: 5 of 6 notes are other areas'.

### 594 · 2023-09-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-594) · [DevForum](https://devforum.roblox.com/t/2593808)

- Other: 6 of 6 notes are other areas'.

### 593 · 2023-09-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-593) · [DevForum](https://devforum.roblox.com/t/2583715)

- Nothing, Studio tool · Fixes a ScriptProfiler issue where scripts running in response to engine signals were being attributed more time spent than intended. (Live)
- Nothing · Add `Abs` and `Sign` methods on Vector2 and Vector3 which apply component-wise `math.sign` and `math.abs`, returning a new vector. (Live) · `Vector3:Abs` and `Sign`, whose `vector.abs` and `vector.sign` twins brief "Faster Luau on Roblox" covers.
- Other: 13 of 15 notes are other areas'.

### 592 · 2023-09-01 · [notes](https://create.roblox.com/docs/release-notes/release-notes-592) · [DevForum](https://devforum.roblox.com/t/2574702)

- Nothing, fix · Fixes "cannot resume dead coroutine" error coming from cancelled threads that were suspended on Wait/WaitForChild call. (Live) · Threads cancelled while waiting in `Wait` or `WaitForChild` no longer error with "cannot resume dead coroutine". Anvil cancels threads for `until owner`.
- Nothing, Studio tool · Fixes an issue where some text in the microprofiler displays incorrectly. (Live)
- Other: 13 of 15 notes are other areas'.

### 591 · 2023-08-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-591) · [DevForum](https://devforum.roblox.com/t/2560337)

- Other: 7 of 7 notes are other areas'.

### 590 · 2023-08-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-590) · [DevForum](https://devforum.roblox.com/t/2544753)

- Nothing, both faster · string.format with %s specifier is now approximately twice as fast for short/medium strings. (Live)
- Other: 20 of 21 notes are other areas'.

### 589 · 2023-08-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-589) · [DevForum](https://devforum.roblox.com/t/2520377)

- Nothing, both faster · Expressions that use math.pi/math.huge are now optimized more thoroughly. (Live)
- Nothing, both faster · String interpolation has been optimized and is 1.5x-2x faster depending on the number and types of formatted expressions. (Live)
- Other: 12 of 14 notes are other areas'.

### 588 · 2023-08-04 · [notes](https://create.roblox.com/docs/release-notes/release-notes-588) · [DevForum](https://devforum.roblox.com/t/2506459)

- Nothing, both faster · tostring is now ~2x faster, tonumber is now ~1.5x faster (Live)
- Other: 11 of 12 notes are other areas'.

### 587 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-587) (the page lists no notes)

### 586 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-586) (the page lists no notes)

### 585 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-585) (no page)

### 584 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-584)

- Other: 21 of 21 notes are other areas'.

### 583 · 2023-07-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-583) · [DevForum](https://devforum.roblox.com/t/2469288)

- Nothing, both faster · Improves the performance of code under the workspace which is bottlenecked on property sets by ~3%. This includes things like scaling, moving, and changing the transparency of models. (Live) · Code bottlenecked on property sets about 3% faster.
- Other: 12 of 13 notes are other areas'.

### 582 · 2023-07-04 · [notes](https://create.roblox.com/docs/release-notes/release-notes-582) · [DevForum](https://devforum.roblox.com/t/2452399)

- Nothing, Studio tool · Fixes Microprofiler displaying unused UserTokens, enables searching timers by user-defined labels, and fixes hover tooltip displaying "$UserToken". (Live)
- Other: 14 of 15 notes are other areas'.

### 581 · 2023-06-23 · [notes](https://create.roblox.com/docs/release-notes/release-notes-581) · [DevForum](https://devforum.roblox.com/t/2435422)

- Other: 13 of 13 notes are other areas'.

### 580 · 2023-06-16 · [notes](https://create.roblox.com/docs/release-notes/release-notes-580) · [DevForum](https://devforum.roblox.com/t/2427142)

- Other: 9 of 9 notes are other areas'.

### 579 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-579)

- Other: 6 of 6 notes are other areas'.

### 578 · 2023-06-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-578) · [DevForum](https://devforum.roblox.com/t/2402160)

- Nothing, both faster · Luau compiler will now inline simple functions that are used in nested calls to compute arguments to other invocations of themselves, such as `add(x, add(y, z))` (Live)
- Other: 9 of 10 notes are other areas'.

### 577 · 2023-06-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-577) · [DevForum](https://devforum.roblox.com/t/2402159)

- Other: 8 of 8 notes are other areas'.

### 576 · 2023-05-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-576) · [DevForum](https://devforum.roblox.com/t/2387242)

- Other: 9 of 9 notes are other areas'.

### 575 · 2023-05-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-575) · [DevForum](https://devforum.roblox.com/t/2337946)

- Nothing, Studio tool · Updates Luau Script Profiler to correctly place callbacks executed during Parallel Luau stage into 'Parallel Luau' category instead of generic 'callCallback' category. (Live)
- Other: 5 of 6 notes are other areas'.

### 574 · 2023-05-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-574) · [DevForum](https://devforum.roblox.com/t/2320858)

- Other: 9 of 9 notes are other areas'.

### 573 · 2023-04-28 · [notes](https://create.roblox.com/docs/release-notes/release-notes-573) · [DevForum](https://devforum.roblox.com/t/2313554)

- Other: 10 of 10 notes are other areas'.

### 572 · 2023-04-20 · [notes](https://create.roblox.com/docs/release-notes/release-notes-572) · [DevForum](https://devforum.roblox.com/t/2304077)

- Other: 12 of 12 notes are other areas'.

### 571 · 2023-04-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-571) · [DevForum](https://devforum.roblox.com/t/2295079)

- Nothing, Studio tool · Adds support for SharedTable in Studio Watch windows. (Live)
- Nothing, both faster · Luau's table.sort() now has a guaranteed complexity of NlogN regardless of the input. Performance should not change on reasonable inputs. (Live)
- Other: 9 of 11 notes are other areas'.

### 570 · 2023-04-08 · [notes](https://create.roblox.com/docs/release-notes/release-notes-570) · [DevForum](https://devforum.roblox.com/t/2277105)

- Nothing · Enables printing for SharedTables. (Live) · `SharedTable` values print. Brief "Parallel step".
- Other: 5 of 6 notes are other areas'.

### 569 · 2023-04-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-569) · [DevForum](https://devforum.roblox.com/t/2271904)

- Nothing · Added `debug.getmemorycategory` function, which returns the name of the active Luau VM memory category. Updated `debug.setmemorycategory` to return the name of the previous Luau VM memory category name. (Live) · `debug.getmemorycategory`, `setmemorycategory`: memory charged to a named category (pain 38). Anvil could name categories after its own systems. Brief "Profile labels".
- Other: 2 of 3 notes are other areas'.

### 568 · 2023-03-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-568) · [DevForum](https://devforum.roblox.com/t/2228411)

- Other: 13 of 13 notes are other areas'.

### 567 · 2023-03-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-567) · [DevForum](https://devforum.roblox.com/t/2221379)

- Nothing, both faster · Optimizes math.floor, math.ceil, and math.round. These functions perform ~20% faster on desktop/console hardware. (Live)
- Nothing, both faster · Optimizes table.sort performance. Now table.sort performs ~4.1x faster (when not using a predicate) and ~2.1x faster when using a simple predicate. Performance may improve further in the future. (Live)
- Other: 13 of 15 notes are other areas'.

### 566 · 2023-03-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-566) · [DevForum](https://devforum.roblox.com/t/2213867)

- Nothing, Studio tool · ScriptProfiler: <root> node is now expanded by default. (Live)
- Other: 8 of 9 notes are other areas'.

### 565 · 2023-03-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-565) · [DevForum](https://devforum.roblox.com/t/2206742)

- Nothing · Parallel scripts are now scheduled to run at multiple resumptions points instead of only once per frame. (Live) · Parallel scripts get several resumption points a frame. Brief "Parallel step".
- Nothing, both faster · Luau compiler better optimizes branches with break/continue inside conditionals with else/elseif. (Live)
- Nothing · Resolves a minor issue where parallel signals might not execute within the current resumption point and instead execute at the next resumption point. (Live) · Parallel signals run in the current resumption point. Brief "Parallel step".
- Other: 6 of 9 notes are other areas'.

### 564 · 2023-02-23 · [notes](https://create.roblox.com/docs/release-notes/release-notes-564) · [DevForum](https://devforum.roblox.com/t/2196195)

- Other: 8 of 8 notes are other areas'.

### 563 · 2023-02-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-563) · [DevForum](https://devforum.roblox.com/t/2186504)

- Other: 7 of 7 notes are other areas'.

### 562 · 2023-02-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-562) · [DevForum](https://devforum.roblox.com/t/2182990)

- Nothing, Studio tool · ScriptProfiler: add a toggle-able, high-frequency sampling mode (Live)
- Other: 5 of 6 notes are other areas'.

### 561 · 2023-02-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-561) · [DevForum](https://devforum.roblox.com/t/2182989)

- Other: 6 of 6 notes are other areas'.

### 560 · 2023-02-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-560) · [DevForum](https://devforum.roblox.com/t/2182988)

- Other: 6 of 6 notes are other areas'.

### 559 · 2023-02-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-559) · [DevForum](https://devforum.roblox.com/t/2182986)

- Other: 11 of 11 notes are other areas'.

### 558 · 2023-01-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-558) · [DevForum](https://devforum.roblox.com/t/2137421)

- Other: 3 of 3 notes are other areas'.

### 557 · 2023-01-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-557) · [DevForum](https://devforum.roblox.com/t/2137418)

- Other: 4 of 4 notes are other areas'.

### 556 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-556)

- Other: 5 of 5 notes are other areas'.

### 555 · 2023-01-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-555) · [DevForum](https://devforum.roblox.com/t/2096967)

- Nothing, both faster · HttpService: the performance of JSONDecode has been substantially improved. (Live) · `HttpService:JSONDecode` much faster; Anvil's saved data loads through JSON.
- Nothing, fix · Fixes a memory leak related to Lua Events. (Live) · A memory leak in Lua events, fixed.
- Other: 12 of 14 notes are other areas'.

### 554 · 2022-12-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-554) · [DevForum](https://devforum.roblox.com/t/2070592)

- Nothing, both faster · HttpService: the behavior of JSONEncode is now more consistent across platforms; the performance of JSONEncode has been substantially improved. (Live) · `HttpService:JSONEncode` much faster and the same on every platform; Anvil's saved data saves through JSON.
- Other: 4 of 5 notes are other areas'.

### 553 · 2022-11-18 · [notes](https://create.roblox.com/docs/release-notes/release-notes-553) · [DevForum](https://devforum.roblox.com/t/2058352)

- Other: 1 of 1 notes are other areas'.

### 552 · 2022-11-15 · [notes](https://create.roblox.com/docs/release-notes/release-notes-552) · [DevForum](https://devforum.roblox.com/t/2055227)

- Other: 2 of 2 notes are other areas'.

### 551 · 2022-11-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-551) · [DevForum](https://devforum.roblox.com/t/2046474)

- Nothing, Studio tool · ScriptProfiler: starting a new profiling session resets previously collected profiling data. (Live)
- Nothing, Studio tool · ScriptProfiler: fix an issue where large amounts of time were incorrectly attributed to event handlers that are executed under an Actor (Live)
- Other: 3 of 5 notes are other areas'.

### 550 · 2022-11-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-550) · [DevForum](https://devforum.roblox.com/t/2046427)

- Other: 2 of 2 notes are other areas'.

### 549 · 2022-11-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-549) · [DevForum](https://devforum.roblox.com/t/2046426)

- Other: 9 of 9 notes are other areas'.

### 548 · 2022-11-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-548) · [DevForum](https://devforum.roblox.com/t/2046424)

- Nothing, both faster · debug.info and debug.traceback are now ~20% faster (Live)
- Other: 11 of 12 notes are other areas'.

### 547 · 2022-11-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-547) · [DevForum](https://devforum.roblox.com/t/2046423)

- Nothing, both faster · getmetatable/setmetatable are now ~2x faster (Live)
- Other: 4 of 5 notes are other areas'.

### 546 · 2022-11-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-546) · [DevForum](https://devforum.roblox.com/t/2046418)

- Other: 8 of 8 notes are other areas'.

### 545 · 2022-10-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-545) · [DevForum](https://devforum.roblox.com/t/2005678)

- **Pain** · Late Release Note: Script Profiler Frontend has been added to the Developer Console (Live) · Eases pain 39: the Script Profiler in the Developer Console, on live servers too. It names Luau functions and lines, and Anvil's Luau is laid out for speed, not to look like the Anvil. Brief "Profile labels".
- Nothing, both faster · Reduce atomic GC pauses for programs with a lot of threads (Live)
- Other: 6 of 8 notes are other areas'.

### 544 · 2022-09-16 · [notes](https://create.roblox.com/docs/release-notes/release-notes-544) · [DevForum](https://devforum.roblox.com/t/1986435)

- Other: 4 of 4 notes are other areas'.

### 543 · 2022-09-12 · [notes](https://create.roblox.com/docs/release-notes/release-notes-543) · [DevForum](https://devforum.roblox.com/t/1982694)

- Other: 13 of 13 notes are other areas'.

### 542 · 2022-09-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-542) · [DevForum](https://devforum.roblox.com/t/1969454)

- Other: 6 of 6 notes are other areas'.

### 541 · 2022-08-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-541) · [DevForum](https://devforum.roblox.com/t/1940089)

- Nothing, both faster · bit32.extract and bit32.replace are now using the optimized implementation when width argument is omitted. (Live)
- Nothing, both faster · bit32.extract is now noticeably faster when last two parameters (f and w) are constants. (Live)
- Other: 11 of 13 notes are other areas'.

### 540 · 2022-08-19 · [notes](https://create.roblox.com/docs/release-notes/release-notes-540) · [DevForum](https://devforum.roblox.com/t/1928225)

- Nothing, both faster · Luau compiler now produces more efficient bytecode for assignment of multiple variables in one statement, performing direct copies when possible and only using temporary registers when a variable on the left hand side is assigned before it's used on the right hand side. (Live)
- Other: 10 of 11 notes are other areas'.

### 539 · 2022-08-11 · [notes](https://create.roblox.com/docs/release-notes/release-notes-539) · [DevForum](https://devforum.roblox.com/t/1919343)

- Nothing, Studio tool · Improved how MicroProfiler handles mouse input to avoid unwanted interactions between UI elements. (Live)
- Nothing, both faster · Luau now uses more optimized structure for equality comparisons to constants, yielding gains up to 50% on internal benchmarks when running on the server. (Live)
- Nothing · string.format now supports %* in preparation for string interpolation support (thanks, Kampfkarren!) (Live) · `%*` in `string.format`; Anvil's joins already call `tostring` where needed.
- Other: 11 of 14 notes are other areas'.

### 538 · 2022-08-05 · [notes](https://create.roblox.com/docs/release-notes/release-notes-538) · [DevForum](https://devforum.roblox.com/t/1909699)

- Other: 8 of 8 notes are other areas'.

### 537 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-537)

- Nothing, both faster · Luau compiler can now remove redundant moves when reassigning locals, eg ``` local foo = bar :: number ``` is now free if foo/bar aren't modified. (Live)
- Other: 6 of 7 notes are other areas'.

### 536 · 2022-07-21 · [notes](https://create.roblox.com/docs/release-notes/release-notes-536) · [DevForum](https://devforum.roblox.com/t/1888549)

- Nothing, both faster · Luau bytecode compiler now implements constant folding for builtin calls which is active in aggressive optimization mode (which is to say, in live games). Calls like `math.sqrt(2)`, `string.byte("A")` and `bit32.or(1, 2)` are now 🆓. (Live)
- Other: 9 of 10 notes are other areas'.

### 535 · 2022-07-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-535) · [DevForum](https://devforum.roblox.com/t/1878105)

- Other: 6 of 6 notes are other areas'.

### 534 · 2022-07-07 · [notes](https://create.roblox.com/docs/release-notes/release-notes-534) · [DevForum](https://devforum.roblox.com/t/1862952)

- Nothing · Fix an issue that prevented plugins from using Parallel Lua features. (Live) · Parallel Luau in plugins. Brief "Parallel step".
- Nothing · Luau now supports `_*len` metamethod for tables; `#v` will call `len` if defined; `*_len` must return a number. Additionally, Luau now implements `rawlen` function that computes the length of the table without using the metamethod dispatch, although note that this function is rarely useful and is going to be slower than `#v`. (Live) · `__len` and `rawlen`; Anvil never sets `__len`.
- Other: 7 of 9 notes are other areas'.

### 533 · 2022-06-30 · [notes](https://create.roblox.com/docs/release-notes/release-notes-533) · [DevForum](https://devforum.roblox.com/t/1852293)

- Nothing · Team:GetPlayers and Players:GetPlayers can be used during parallel execution. (Live) · `Players:GetPlayers` and `Team:GetPlayers` work in parallel code. Anvil writes no parallel code yet (brief "Parallel step").
- Other: 10 of 11 notes are other areas'.

### 532 · 2022-06-23 · [notes](https://create.roblox.com/docs/release-notes/release-notes-532) · [DevForum](https://devforum.roblox.com/t/1843685)

- Nothing · Luau bytecode compiler will now inline local functions and unroll short loops when it's profitable to do so. This only affects live games and is disabled in Studio as it interferes with debugging. (Live) · Live games inline local functions and unroll short loops; Studio does not, for debugging. Anvil's modules start with `--!optimize 2`, so Studio play runs what live games run (decisions.md 2026-12-14).
- Nothing, fix · Fixed an issue with values being leaked by the Lua stack (Live) · Values leaked on the Lua stack, fixed.
- Other: 14 of 16 notes are other areas'.

### 531 · 2022-06-16 · [notes](https://create.roblox.com/docs/release-notes/release-notes-531) · [DevForum](https://devforum.roblox.com/t/1835727)

- Other: 11 of 11 notes are other areas'.

### 530 · 2022-06-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-530) · [DevForum](https://devforum.roblox.com/t/1827785)

- Nothing, fix · Resolved crash with `task.cancel`. An error is now reported when it is not possible to cancel a thread. (Live)
- Other: 6 of 7 notes are other areas'.

### 529 · 2022-06-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-529) · [DevForum](https://devforum.roblox.com/t/1819576)

- Other: 3 of 3 notes are other areas'.

### 528 · 2022-05-26 · [notes](https://create.roblox.com/docs/release-notes/release-notes-528) · [DevForum](https://devforum.roblox.com/t/1812590)

- Other: 5 of 5 notes are other areas'.

### 527 · 2022-05-20 · [notes](https://create.roblox.com/docs/release-notes/release-notes-527) · [DevForum](https://devforum.roblox.com/t/1798095)

- Other: 7 of 7 notes are other areas'.

### 526 · 2022-05-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-526) · [DevForum](https://devforum.roblox.com/t/1790486)

- Nothing, fix · Fix a bug with table.unpack that, under rare circumstances, would allow unpacking arrays of size 8000 or larger. (Live)
- Nothing, Studio tool · Disable microprofiler scopes corresponding to property indexing on mobile to avoid the high timer overhead distorting overall script execution timings. (Live)
- Other: 4 of 6 notes are other areas'.

### 525 · 2022-05-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-525) · [DevForum](https://devforum.roblox.com/t/1781537)

- Other: 4 of 4 notes are other areas'.

### 524 · 2022-04-28 · [notes](https://create.roblox.com/docs/release-notes/release-notes-524) · [DevForum](https://devforum.roblox.com/t/1771368)

- Other: 10 of 10 notes are other areas'.

### 523 · 2022-04-22 · [notes](https://create.roblox.com/docs/release-notes/release-notes-523) · [DevForum](https://devforum.roblox.com/t/1763626)

- Other: 7 of 7 notes are other areas'.

### 522 · 2022-04-14 · [notes](https://create.roblox.com/docs/release-notes/release-notes-522) · [DevForum](https://devforum.roblox.com/t/1755462)

- Other: 4 of 4 notes are other areas'.

### 521 · 2022-04-08 · [notes](https://create.roblox.com/docs/release-notes/release-notes-521) · [DevForum](https://devforum.roblox.com/t/1747383)

- Other: 7 of 7 notes are other areas'.

### 520 · 2022-03-31 · [notes](https://create.roblox.com/docs/release-notes/release-notes-520) · [DevForum](https://devforum.roblox.com/t/1738936)

- Other: 11 of 11 notes are other areas'.

### 519 · 2022-03-25 · [notes](https://create.roblox.com/docs/release-notes/release-notes-519) · [DevForum](https://devforum.roblox.com/t/1731797)

- Other: 6 of 6 notes are other areas'.

### 518 · 2022-03-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-518) · [DevForum](https://devforum.roblox.com/t/1717170)

- Other: 11 of 11 notes are other areas'.

### 517 · 2022-03-10 · [notes](https://create.roblox.com/docs/release-notes/release-notes-517) · [DevForum](https://devforum.roblox.com/t/1702306)

- Nothing · Implement `table.clone` which takes a table and returns a new table that has the same keys/values/metatable. The cloning is shallow - if some keys refer to tables that need to be cloned, that can be done manually by modifying the resulting table. (Live) · `table.clone` on Roblox; a call the Luau writer can use when an Anvil form copies a list or a struct.
- Other: 9 of 10 notes are other areas'.

### 516 · 2022-03-03 · [notes](https://create.roblox.com/docs/release-notes/release-notes-516) · [DevForum](https://devforum.roblox.com/t/1688529)

- Other: 6 of 6 notes are other areas'.

### 515 · 2022-02-24 · [notes](https://create.roblox.com/docs/release-notes/release-notes-515) · [DevForum](https://devforum.roblox.com/t/1680108)

- Other: 9 of 9 notes are other areas'.

### 514 · 2022-02-17 · [notes](https://create.roblox.com/docs/release-notes/release-notes-514) · [DevForum](https://devforum.roblox.com/t/1670979)

- Nothing · Introduced a new method which cancels a scheduled thread Updated scheduling methods to return the thread they create so it can be cancelled (Live) · `task.cancel`, and scheduling calls return their thread. Anvil's `until owner` is built on it (runtime.rs).
- Other: 2 of 3 notes are other areas'.

### 513 · 2022-02-09 · [notes](https://create.roblox.com/docs/release-notes/release-notes-513) · [DevForum](https://devforum.roblox.com/t/1662071)

- Nothing, both faster · select() is now faster when used on variadic arguments (when the second argument is `...`). The gains scale with the number of variadic arguments, with 10 arguments it's ~3x faster (Live)
- Other: 12 of 13 notes are other areas'.

### 512 · 2022-02-02 · [notes](https://create.roblox.com/docs/release-notes/release-notes-512) · [DevForum](https://devforum.roblox.com/t/1653667)

- Nothing, both faster · Luau compiler now optimizes table literals where keys are constant variables the same way as if they were constants, eg ``` local r, g, b = 1, 2, 3 local col = { [r] = 255, [g] = 0, [b] = 255 } ``` (Live)
- Nothing, Studio tool · Adding the capability for new microprofile scopes to the conditional on FFlags (Live)
- Other: 9 of 11 notes are other areas'.

### 511 · 2022-02-01 · [notes](https://create.roblox.com/docs/release-notes/release-notes-511) · [DevForum](https://devforum.roblox.com/t/1651599)

- Other: 4 of 4 notes are other areas'.

### 510 · no DevForum topic · [notes](https://create.roblox.com/docs/release-notes/release-notes-510)

- Other: 6 of 6 notes are other areas'.

### 509 · 2022-01-13 · [notes](https://create.roblox.com/docs/release-notes/release-notes-509) · [DevForum](https://devforum.roblox.com/t/1626377)

- Nothing, both faster · tostring() now uses a new cross-platform number formatting implementation that produces precise, round-trippable, shortest decimal output and does this 10 times faster than our old implementation depending on the platform and the input number. (Live)
- Other: 1 of 2 notes are other areas'.

### 508 · 2022-01-06 · [notes](https://create.roblox.com/docs/release-notes/release-notes-508) · [DevForum](https://devforum.roblox.com/t/1616648)

- Other: 6 of 6 notes are other areas'.

## DevForum announcements

All 1,458 topics posted since 2022-01-01 in Announcements (1,455) and the Luau category (3), each read in its first post. The 40 below touch this area; the other 1,418 are the other files' (engine, networking, Studio, language).

- **Pain** · [2026-09-18](https://devforum.roblox.com/t/4880208) Creator Roadmap 2026: Fall Update: "Android native code gen: Near-native execution speeds for local scripts on Android" · Pain 37: native code on Android clients. Brief "Faster Luau on Roblox".
- Nothing · [2026-08-06](https://devforum.roblox.com/t/4779401) [Full Release] EditableMesh Batching APIs & Parallel Queries: more calls safe in parallel · Brief "Parallel step".
- Nothing · [2026-07-14](https://devforum.roblox.com/t/4737435) Analytics: Break Down Your Client CPU Time By Category · Analytics; nothing Anvil writes changes.
- Nothing, Studio tool · [2026-06-26](https://devforum.roblox.com/t/4704417) Automated Performance Profiling with MicroProfiler and Assistant · Studio's tool.
- **Opens** · [2026-06-25](https://devforum.roblox.com/t/4703136) [Studio Beta] Introducing LibMP: the MicroProfiler API: all MicroProfiler data from Luau; live in all games since October 2026, with `SetMemTargetMB()`; snapshots analysed off Roblox in Lute · Pain 39: Anvil could ship its own profile view with Anvil names. Brief "Profile labels".
- Nothing · [2026-06-02](https://devforum.roblox.com/t/4665165) Scale Your Game Performance With Extended Services for Compute: more server CPU, 100K free playtime hours a month · A paid service; the services file judges it. Nothing Anvil writes changes.
- **Pain** · [2026-05-08](https://devforum.roblox.com/t/4625473) Creator Roadmap 2026: Spring Update: "Native code generation for Android, Ongoing -> Mid 2026" · Pain 37 as it stands.
- **Pain** · [2025-12-16](https://devforum.roblox.com/t/4156739) Creator Roadmap: 2025 End of Year Recap: "Native Code Generation for Android" listed · Pain 37 narrows: native code reaches Android clients.
- Nothing · [2025-11-03](https://devforum.roblox.com/t/4044040) Launching even more Server CPU!: server CPU scales with the players connected, from 2025-11-10 · More budget per server; the speed check measures the step's time, not the budget.
- Nothing · [2025-10-09](https://devforum.roblox.com/t/3986299) An Update to Memory Tracking: `MemoryTrackingEnabled`; memory tracking off on most Android devices since 2025-12-04 · Memory categories may not show on those devices; Anvil's labels would still work elsewhere (pain 38).
- Nothing, Studio tool · [2025-09-26](https://devforum.roblox.com/t/3959442) The MicroProfiler can now be easily closed! · Studio's tool.
- Nothing, Studio tool · [2025-08-25](https://devforum.roblox.com/t/3899251) Announcing New MicroProfiler Features for Network Profiling · Studio's tool; the networking file judges what it shows.
- Nothing · [2025-01-21](https://devforum.roblox.com/t/3401339) [Plugin Update] Script RunContext: Parallel Luau in plugins · Anvil writes no plugins.
- Nothing · [2024-12-13](https://devforum.roblox.com/t/3304289) Creator Roadmap 2024: End of Year Recap: "Type Inference for Native Compilation" still upcoming · Roadmap. Brief "Faster Luau on Roblox".
- Nothing · [2024-12-04](https://devforum.roblox.com/t/3293192) Even More Server Memory: 6.4 GB + 100 MB per peak player · Nothing Anvil writes changes.
- Nothing, Studio tool · [2024-10-24](https://devforum.roblox.com/t/3226910) Introducing MicroProfiler memory profiling, flame graphs, diffs · Pain 39: Studio's tool; Anvil's `debug.profilebegin` labels would show in it (brief "Profile labels").
- Nothing · [2024-10-21](https://devforum.roblox.com/t/3223490) Creator Roadmap: Fall 2024 Edition: "Type Inference for Native Compilation" again · Roadmap. Brief "Faster Luau on Roblox".
- Nothing · [2024-08-06](https://devforum.roblox.com/t/3105354) Increasing Server Memory Experiments: more than 6.4 GB per server, by a formula · Servers live longer before running out; nothing Anvil writes changes.
- Nothing · [2024-07-22](https://devforum.roblox.com/t/3082271) Luau Recap: July 2024 · The same post as luau.org's; its runtime items are under "luau.org news".
- **Faster** · [2024-05-08](https://devforum.roblox.com/t/2961746) Luau Native Code Generation Preview Update: native code on Roblox servers and Studio with no beta; compiled once for all Actors; faster `bit32`, loops, array and property reads; buffers native; argument annotations used, with SIMD for annotated `Vector3`; breakpoints turn native off for that function · Anvil writes neither `--!native` nor annotations. Brief "Faster Luau on Roblox".
- Nothing · [2024-04-26](https://devforum.roblox.com/t/2946605) Creator Roadmap: Spring 2024 Edition: native code "on RCC and in Studio plugins"; "Type Inference for Native Compilation" planned · Roadmap. Brief "Faster Luau on Roblox".
- Nothing, Studio tool · [2024-02-14](https://devforum.roblox.com/t/2838140) New Features in ScriptProfiler: 10 kHz sampling, a functions view, live update, search, averaging, timed runs; export as JSON coming (each function's name, source and line) · Pain 39: an exported profile could be turned into Anvil lines through the line map. Brief "Profile labels".
- Nothing, Studio tool · [2024-01-25](https://devforum.roblox.com/t/2808362) Introducing the Luau VM memory exploration tools: LuauHeap in the Developer Console, snapshots and diffs; memory categories, named by script or by `debug.setmemorycategory` · Pain 38: Anvil's memory shows under its module names; `debug.setmemorycategory` could name each system. Brief "Profile labels".
- **Opens** · [2023-11-30](https://devforum.roblox.com/t/2724894) Introducing Luau buffer type [Beta]: fixed-size mutable bytes with typed reads and writes; live and replicated over the network 2023-12-13; in DataStores, MemoryStores, MessagingService, TeleportData and `JSONEncode` 2024-02-05 · Pain 13: Anvil's remotes and saves could pack values into buffers with no hand-written offsets. Brief "Remote values packed into buffers".
- Nothing · [2023-11-03](https://devforum.roblox.com/t/2685332) Luau Recap: October 2023 · The same post as luau.org's; its runtime items are under "luau.org news".
- **Faster** · [2023-08-31](https://devforum.roblox.com/t/2572587) Luau Native Code Generation Preview [Studio Beta]: `--!native` per script; "1.5 to 2.5 times faster" for heavy computation; same behaviour; `getfenv`, wrong argument types and non-numbers in `math` fall back; first release on Studio and servers only; type annotations "may be required to extract maximum performance" · Anvil writes no `--!native` (pain 37). Brief "Faster Luau on Roblox".
- Nothing · [2023-08-01](https://devforum.roblox.com/t/2499854) Luau Recap: July 2023 · The same post as luau.org's; its runtime items are under "luau.org news".
- **Faster** · [2023-05-31](https://devforum.roblox.com/t/2399970) Parallel Luau [Version 2 Release]: Actor messaging (`SendMessage`, `BindToMessageParallel`) and `SharedTable`, shared between Actors without copying · What a parallel step would send its work through. Brief "Parallel step".
- Nothing · [2023-04-03](https://devforum.roblox.com/t/2272319) Luau Recap: March 2023 · The same post as luau.org's; its runtime items are under "luau.org news".
- Nothing · [2022-12-02](https://devforum.roblox.com/t/2069408) Luau Recap: November 2022 · The same post as luau.org's; it has no runtime item.
- Nothing · [2022-11-01](https://devforum.roblox.com/t/2040086) Luau Recap: September & October 2022 · The same post as luau.org's; its runtime items are under "luau.org news".
- Nothing, Studio tool · [2022-10-17](https://devforum.roblox.com/t/2025360) ScriptProfiler [Full Release]: a sampling profiler (1 kHz) in the Developer Console, on live clients and servers too (2022-11-30); shows file and line; honours `debug.profilebegin`/`profileend` · Pain 39: it names Luau functions and lines, not Anvil's. Brief "Profile labels".
- Nothing · [2022-08-31](https://devforum.roblox.com/t/1966965) Luau Recap: July & August 2022 · The same post as luau.org's; its runtime items are under "luau.org news".
- Nothing · [2022-07-11](https://devforum.roblox.com/t/1873828) Luau Recap: June 2022 · The same post as luau.org's; its runtime items are under "luau.org news".
- **Faster** · [2022-06-16](https://devforum.roblox.com/t/1836187) Full Release of Parallel Luau V1: scripts under Actors run in parallel after `task.desynchronize` or through `ConnectParallel`; no `require` in the parallel phase; methods that change Instances are unsafe there · Anvil's systems step serially, on one core. Brief "Parallel step".
- Nothing · [2022-06-01](https://devforum.roblox.com/t/1818869) Luau Recap: May 2022 · The same post as luau.org's; its runtime items are under "luau.org news".
- Nothing · [2022-05-03](https://devforum.roblox.com/t/1779524) Luau Recap: April 2022 · The same post as luau.org's; it has no runtime item.
- Nothing · [2022-03-31](https://devforum.roblox.com/t/1738645) Luau Recap: March 2022 · The same post as luau.org's; its runtime items are under "luau.org news".
- Nothing · [2022-03-03](https://devforum.roblox.com/t/1688536) Luau Recap: February 2022 · The same post as luau.org's; its runtime items are under "luau.org news".
- Nothing · [2022-02-01](https://devforum.roblox.com/t/1652661) Luau Recap: January 2022 · The same post as luau.org's; its runtime items are under "luau.org news".

## luau.org news

All 36 posts. The language file lists each post; here, a line for each runtime item in it.

### 2025-12-19 · [Luau Recap for 2025: Runtime](https://luau.org/news/2025-12-19-luau-recap-runtime-2025/)

- **Faster** · The `vector` library built in: fastcalls, vector constants, constant folding and native code · Anvil uses it only for `Magnitude` and `Unit` (brief "Faster Luau on Roblox").
- Nothing · `math.map` · Library form (Roblox 648, Live); Anvil can write it.
- Nothing · `math.lerp` · Library form (Roblox 656, Live); Anvil can write it.
- Nothing · `math.isnan`, `math.isinf`, `math.isfinite` · Live on Roblox (701). Anvil's whole-number check tests `x * 0 == 0`, which needs no call; it stays.
- **Opens** · `buffer.readbits`/`buffer.writebits` · Bit packing for remote data (pain 13, brief "Remote values packed into buffers").
- Elsewhere · The `Luau.Require` library for require by string · Require: platform/sweep/luau-language.md.
- Nothing, C API · `lua_newuserdatataggedwithmetatable`: userdata made 3x faster · C API for embedders.
- Nothing, C API · Userdata aligned to 16 bytes · C API for embedders.
- Nothing, C API · `lua_rawgetp`/`lua_rawsetp` and tagged forms · C API for embedders.
- Nothing, C API · `luaL_callyieldable`: C functions yield from nested calls · C API for embedders.
- **Pain** · `pcall`/`xpcall` stackless when yieldable: no C call depth limit · Anvil's `try` is a `pcall`; recursion through it reaches 20,000 calls, not 200 (Roblox 693).
- Nothing, C API · Out-of-memory: `luaL_where`/`luaL_error` without `lua_checkstack`, `luau_load` and `lua_checkstack` report instead of throw, `lua_cpcall` back · C API for embedders.
- Nothing, fix · `string.format("%c", 0)` appends `\0` · Fix inside Luau.
- Nothing, fix · `xpcall` the same before and after a yield · Fix inside Luau; Anvil's `try` around a wait gets it.
- Nothing, C API · `lua_clonetable`, `lua_tolstringatom`; `lua_unref` stricter · C API for embedders.
- Nothing, both faster · Compiler: vector globals constant-propagated and typed; vector math folded; vector constants in bytecode · Both get it when they write `vector` calls.
- Nothing, both faster · Compiler: `string.char` and `string.sub` folded · Both get it.
- Nothing, both faster · Compiler: constant parts of `..` and interpolated strings folded · Anvil's interpolation gets it.
- Nothing, both faster · Inlining: constant expressions cost nothing · Anvil's `local function`s get it.
- Nothing, both faster · Inlining: code dead under constant locals (`local debug = false`) not counted · Both get it.
- Nothing, both faster · Inlining: functions passed as arguments can be inlined · Both get it.
- Nothing, both faster · Inlining: cost counted per call with constant arguments · Both get it.
- **Faster** · `const * var` and `const + var` become one instruction when `var` is a number by annotation · Anvil writes no annotations (brief "Faster Luau on Roblox").
- Nothing, embedder · Embedders can turn off optimizing a builtin call · Roblox decides.
- **Pain** · Native code on Android, tested in production · Pain 37 as it stands: servers, Android and Studio.
- Nothing, native · Native: every `vector` function lowered; `vector.dot` to a dot instruction · Anvil's vector calls get it (brief "Faster Luau on Roblox").
- Nothing, native · Native: `vector.lerp` and `math.lerp` use fused multiply-add · Native code's own work.
- Nothing, native · Native: load-store propagation for vector components; unused vector stores removed · Native code's own work.
- Nothing, native · Native: longer basic blocks · Native code's own work.
- Nothing, native · Native: `bit32.btest` without a branch · Native code's own work.
- Nothing, native · Native: `==` and `~=` without branches · Native code's own work.
- Nothing, native · Native: `type(x) == "number"` and `typeof(x) == "string"` become tag checks · Anvil's remote checks get it in native code.
- Nothing, native · Native: `and`/`or` on simple values without branches · Native code's own work.
- Nothing, native · Native: `GET_CACHED_IMPORT` for global function calls · Native code's own work.
- **Faster** · Native: environment checks lifted to block start; tag checks skipped on annotated arguments that are not changed · Anvil writes no annotations (brief "Faster Luau on Roblox").
- Nothing, native · Native: load-store propagation for upvalues, buffers and userdata · Native code's own work.
- Nothing, native · Native: buffer stores truncated right for later reads · Native code's own work.
- Nothing, embedder · Native: temporary userdata removed through host IR hooks · For embedders; Roblox decides.
- Nothing, native · Native: integer instructions for `bit32` and buffer results · Native code's own work; Anvil's whole ints are floats (pain 7).
- Nothing, native · Native: identities (`1 * a`, `a * 2`) · Native code's own work.
- Nothing, native · Native: facts flow across glued blocks · Native code's own work.
- Nothing, native · Native: unused GC object stores removed · Native code's own work.
- Nothing, native · Native: float load and store split from conversion · Native code's own work.
- Nothing, native · Native: constants on IR registers · Native code's own work.
- Nothing, native · Native: loop step extraction fixed in more cases · Native code's own work.
- Nothing, native · Native: register spills handled better · Native code's own work.

### 2024-07-23 · [Recap: July 2024](https://luau.org/news/2024-07-23-luau-recap-july-2024/)

- **Faster** · Native code out of preview, fully supported on x64 and A64 · Anvil never writes `--!native` or `@native` (brief "Faster Luau on Roblox").
- Nothing, native · Native: `bit32` faster, numeric loops faster, array and property lookups faster · Native code's own work.
- **Opens** · Native: buffer operations compiled natively · Buffers become the fast way to pack remote data (brief "Remote values packed into buffers").
- **Faster** · Native: code optimized from known result types and from argument type annotations, with SIMD for annotated vectors · Anvil knows every type but writes none (brief "Faster Luau on Roblox").
- **Faster** · `@native` on one function · The finer switch Anvil could write on its hot functions only (brief "Faster Luau on Roblox").
- **Faster** · Native: types followed through locals and table shapes (`type Mesh = {...}`), results inferred · The same brief: one annotated struct type can speed a whole loop.
- Nothing, embedder · `HostIrHooks` for host userdata types · For embedders; Roblox decides.
- Nothing, fix · `utf8` rejects surrogates; `utf8.len` returns `nil` and the offset · Fix inside Luau.
- Nothing, fix · `tostring(1e+30)` is `1e+30`, not `1.e+30` · Anvil's map keys from numbers get it.
- Nothing, both faster · Tables with 17-32 fields or 33-64 elements 30% faster to make · Anvil's bigger structs get it.
- Nothing, both faster · `table.concat` 2x faster without a separator, 40% with one · Both get it.
- Nothing, both faster · `table.maxn` 5-14x faster · Both get it.
- Nothing, both faster · Vector constants stored in the constant table · Both get it.
- Nothing, both faster · `5/x` and `5-x` with a constant on the left faster · Both get it.
- Nothing, fix · A hang in `string` methods can no longer crash the server · Fix inside Luau.

### 2023-11-01 · [Recap: October 2023](https://luau.org/news/2023-11-01-luau-recap-october-2023/)

- Elsewhere · Floor division `//` and `__idiv` · Syntax: platform/sweep/luau-language.md.
- **Faster** · Native code generation preview: x64 (AVX1) and A64; `--codegen` in the CLI; `--!native` in a Studio beta; same results as the interpreter · Anvil never writes `--!native` (brief "Faster Luau on Roblox").
- Nothing, native · Native: repeated field reads on one object (`t.x = t.x + 5`) faster · Native code's own work.
- Nothing, native · Native: numeric `for` loops faster · Native code's own work.
- Nothing, native · Native: constant bit operations faster on x64 · Native code's own work.
- Nothing, native · Native: repeated array reads faster · Native code's own work.
- Nothing, native · Native: calls slightly faster · Native code's own work.
- Nothing, native · Native: wrong results from some `bit32.extract` fixed · Native code's own work.
- Nothing, native · Native: two-argument `table.insert` compiled straight to native code · Anvil's `push` is that call.
- Nothing, native · Native: module code outside functions is not compiled unless it has loops · Anvil's step is a function; nothing changes.
- Nothing, both faster · `string.format` `%*` and `%s` 1.5-2x faster · Both get it.
- Nothing, both faster · `tonumber` 1.5x and `tostring` 2.5x faster on primitives · Both get it.
- Nothing, both faster · `math.pi` and `math.huge` constant-folded at `-O2` · Anvil writes `-O2`; it gets it.
- Nothing, both faster · `if x then x else y` compiled as `x or y` · Anvil's `if` expressions get it.
- Nothing, fix · `repeat ... until` with body locals fixed · Fix inside Luau.
- Nothing, fix · `string.char`/`string.sub` could make unbounded garbage: fixed · Fix inside Luau.
- Nothing, fix · Compiler no longer unrolls loops it should not · Fix inside Luau.

### 2023-07-28 · [Recap: July 2023](https://luau.org/news/2023-07-28-luau-recap-july-2023/)

- Nothing, fix · Out of memory: `xpcall` handlers get "not enough memory" and their result passes on · Fix inside Luau.
- Nothing, both faster · `table.sort` worst case N log N · Both get it.
- Nothing, both faster · `table.concat` 5-7% faster · Both get it.
- Nothing, both faster · `math.noise` ~30% faster · Both get it.
- Nothing, both faster · Functions that compute their own arguments can be inlined; better inline and unroll choices · Anvil's `local function`s get it.
- Nothing, Studio tool · Breakpoints in an `else` at the end of a function no longer skipped · Studio's debugger.

### 2023-03-31 · [Recap: March 2023](https://luau.org/news/2023-03-31-luau-recap-march-2023/)

- Nothing, both faster · `table.sort` ~4.1x faster without a predicate, ~2.1x with a simple one · Both get it.
- Nothing, both faster · `math.floor`, `math.ceil`, `math.round` use processor instructions (7-9% in math benchmarks) · Both get it.
- Nothing, both faster · Builtin fastcalls 1-2% faster · Both get it.
- Nothing, both faster · Arrays filled from an offset (say 10000) resize well · Both get it.
- Nothing, fix · Multiple assignment order fixed (`arr[1], n = n, n - 1`) · Fix inside Luau.

### 2023-02-02 · [String Interpolation](https://luau.org/news/2023-02-02-luau-string-interpolation/)

- No runtime item: the post is about types, analysis or syntax.

### 2022-11-30 · [Recap: November 2022](https://luau.org/news/2022-11-30-luau-recap-november-2022/)

- No runtime item: the post is about types, analysis or syntax.

### 2022-11-04 · [Luau origins and evolution](https://luau.org/news/2022-11-04-luau-origins-and-evolution/)

- Nothing · Essay: a fast interpreter first because native code is barred on many platforms; bytecode compiled on the server; incremental collector; parallel and native code next · No item to act on; the reason pain 37 exists.

### 2022-11-01 · [Recap: September & October 2022](https://luau.org/news/2022-11-01-luau-recap-september-october-2022/)

- Nothing, both faster · Debug info reads faster; `getmetatable`/`setmetatable` faster · Both get it.
- Nothing, Studio tool · A source of debugger freezes removed · Studio's debugger.
- Nothing, both faster · Collector more accurate and faster · Both get it (pain 38).

### 2022-10-31 · [Semantic Subtyping in Luau](https://luau.org/news/2022-10-31-luau-semantic-subtyping/)

- No runtime item: the post is about types, analysis or syntax.

### 2022-08-29 · [Recap: July & August 2022](https://luau.org/news/2022-08-29-luau-recap-august-2022/)

- Nothing · `__len` on tables and `rawlen` · Anvil writes no `__len`.
- Nothing, both faster · Compares with constants 10-50% faster with clang · Both get it.
- Nothing, fix · `foo:bar` on a missing method gives a precise error · Anvil's checks stop missing methods before run time.
- Nothing, both faster · Table iteration faster · Both get it.
- Nothing, fix · Negative zero in vector keys fixed · Fix inside Luau.
- Nothing, both faster · Builtins constant-folded at `-O2` (`string.byte("A")`) · Anvil writes `-O2`; it gets it.
- Nothing, both faster · Builtin costs modelled for inlining and unrolling · Both get it.
- Nothing, both faster · `local x = y :: T` free when neither is changed or captured · Both get it.
- Nothing, both faster · `debug.traceback` 1.15-1.75x faster · Both get it.
- Nothing, fix · `__newindex` called for missing keys (Lua 5.2 rules), NaN keys, frozen tables · Fix inside Luau.
- Nothing, fix · Parser uses less C stack on deep nesting · Fix inside Luau.
- Nothing, both faster · `bit32.extract`/`replace` faster with implied or constant widths · Both get it.
- Nothing · `string.format` `%*` · Library form; Anvil's string interpolation is the backtick form.

### 2022-07-07 · [Recap: June 2022](https://luau.org/news/2022-07-07-luau-recap-june-2022/)

- Nothing, fix · Some small crash fixes and performance improvements · Fixes inside Luau.

### 2022-06-01 · [Recap: May 2022](https://luau.org/news/2022-06-01-luau-recap-may-2022/)

- Nothing, both faster · Collection steps spread more evenly: fewer frame spikes · Both get it (pain 38).
- Nothing, both faster · `return a :: T` and `return a, b, c` slightly cheaper · Both get it.
- Nothing · At `-O2`, inlining of `local function`s and unrolling of loops with constant bounds; off under `getfenv`/`setfenv` · Anvil writes `--!optimize 2` and `local function` for this reason (compiler/README.md).

### 2022-05-02 · [Recap: April 2022](https://luau.org/news/2022-05-02-luau-recap-april-2022/)

- No runtime item: the post is about types, analysis or syntax.

### 2022-03-31 · [Recap: March 2022](https://luau.org/news/2022-03-31-luau-recap-march-2022/)

- Nothing · `table.clone` (shallow) · Library form; Anvil can write it.
- Nothing, Studio tool · Debugger names methods by their property name · Studio's debugger.
- Nothing, both faster · Dictionary resize ~15% faster; freeing tables ~5% faster; less stack reallocation · Both get it (pain 38).
- Nothing, build · Better collector metrics · Luau's own measuring.

### 2022-02-28 · [Recap: February 2022](https://luau.org/news/2022-02-28-luau-recap-february-2022/)

- Nothing, both faster · Collector frees memory 2.5x faster; each table 16 bytes smaller · Both get it (pain 38).
- Nothing, both faster · `select(_, ...)` constant time (~3x with 10 arguments) · Both get it.

### 2022-01-27 · [Recap: January 2022](https://luau.org/news/2022-01-27-luau-recap-january-2022/)

- Nothing, both faster · `tostring` of numbers rewritten (Schubfach): shortest round-trip, up to 10x faster · Anvil's string interpolation and saved JSON get it.
- Nothing, both faster · `tonumber(x)` ~2x faster · Both get it.
- Nothing, both faster · Table literals keyed by constant locals compiled like constants · Both get it.
- **Opens** · `coroutine.close`, for cancelling with `task.defer` · Anvil's `until owner` uses `task.cancel` (runtime.rs); `coroutine.close` is the plain-Luau twin for `anvil test` off Roblox.
- Nothing, CLI · REPL: `--interactive`, optimization level, completion, history · Luau's command-line tools.

### 2021-11-29 · [Recap: November 2021](https://luau.org/news/2021-11-29-luau-recap-november-2021/)

- Nothing, both faster · `#"foo"` compiles to 3 · Both get it.
- Nothing · `bit32.countlz` and `bit32.countrz` · Library forms; Anvil can write them.
- Nothing, both faster · Fewer closure objects made when not needed (closure-heavy benchmarks 5-15%) · Anvil's handlers are closures; they get it.
- Nothing, both faster · Array length cached, `#` faster · Both get it.
- Nothing, fix · `string.pack` of negative numbers in unsigned formats fixed on ARM · Fix inside Luau.

### 2021-11-03 · [Luau Goes Open-Source](https://luau.org/news/2021-11-03-luau-goes-open-source/)

- Nothing, build · Luau's runtime, compiler and tools open under the MIT License · What lets `tools/build-luau.sh` build the same Luau for Anvil's tests.

### 2021-10-31 · [Recap: October 2021](https://luau.org/news/2021-10-31-luau-recap-october-2021/)

- Nothing · `table.freeze` and `table.isfrozen` · Anvil freezes its enum cases and `anvil_err` already (luau.rs, runtime.rs).
- Nothing, both faster · The collector's stop-the-world step 4x shorter, fewer frame spikes · Both get it (pain 38).
- Nothing, both faster · Table construction and resize 10-20% faster · Both get it.
- Nothing, both faster · Compiling giant table literals 3x faster on Zen · Both get it.
- Nothing, both faster · Coroutine resume ~10% faster · Both get it.
- Nothing, both faster · Array reads and writes 1-3% faster · Both get it.

### 2021-09-30 · [Recap: September 2021](https://luau.org/news/2021-09-30-luau-recap-september-2021/)

- Nothing, both faster · `Vector3.new` ~2x faster · Both get it.
- Nothing, both faster · Size prediction also through `setmetatable({}, Klass)` · Both get it.
- Nothing, both faster · Method calls on user objects 2-4% faster · Both get it.
- Nothing, both faster · `debug.traceback` 1.5x faster; `debug.info` still faster · Anvil's stops use `debug.info`.
- Nothing, both faster · `{ [1] = 42 }` literals faster · Both get it.

### 2021-08-31 · [Recap: August 2021](https://luau.org/news/2021-08-31-luau-recap-august-2021/)

- Nothing, both faster · `table.unpack` 2x faster · Both get it.
- Nothing, both faster · Table capacity predicted from fields assigned right after construction · Anvil writes struct literals with every field in one constructor, which is better still.
- Nothing, both faster · Variadic calls ~10% faster; array literals ~7% faster · Both get it.
- Nothing, both faster · Collection moved out of script time into the GcJob part of the frame, skipped when there is budget · Both get it (pain 38).
- Nothing, fix · Crash with own global named `require` fixed; `repeat ... until` line kept when stepping · Fixes inside Luau.

### 2021-07-30 · [Recap: July 2021](https://luau.org/news/2021-07-30-luau-recap-july-2021/)

- Nothing, fix · `table.insert` at index 0 or below no longer shifts elements · Anvil's `push` appends only.

### 2021-06-30 · [Recap: June 2021](https://luau.org/news/2021-06-30-luau-recap-june-2021/)

- Elsewhere · A function's own name hidden in its argument list types · Types: platform/sweep/luau-language.md.
- Nothing, embedder · Actor script memory fixed in Parallel Luau beta · Roblox's runtime.
- Nothing, both faster · Table copy through `table.move` much faster · Both get it.
- Nothing, both faster · `#t` faster, and insertion with it · Both get it.
- Nothing, both faster · Built-in `Vector3` value type on for everyone · Both get it.

### 2021-05-31 · [Recap: May 2021](https://luau.org/news/2021-05-31-luau-recap-may-2021/)

- Nothing, fix · Failed compare errors name the direction (`nil <= number`) · Anvil's checks stop such compares before run time.
- Nothing, both faster · `t["name"]` lookups faster · Both get it.
- Nothing, both faster · Bytecode compiling ~5% faster · Both get it.

### 2021-04-30 · [Recap: April 2021](https://luau.org/news/2021-04-30-luau-recap-april-2021/)

- Nothing, both faster · Internal `vector` value type for `Vector3`: primitive operations up to 10x, heavy benchmarks 2-3x · Both get it.
- Nothing, both faster · String buffers: `lower`, `upper`, `reverse`, `rep`, `table.concat`, `..` faster · Both get it.
- Nothing, both faster · `table.insert`/`table.remove` in the middle much faster; resize 30% faster · Both get it.
- Nothing, both faster · Missing-field checks faster · Both get it.
- Nothing, Studio tool · Debugging Parallel Luau actors in Studio · Studio's debugger.
- Nothing, fix · `__eq` always called for table compares, even with itself · Anvil writes no `__eq`.

### 2021-03-29 · [Recap: March 2021](https://luau.org/news/2021-03-29-luau-recap-march-2021/)

- Nothing, both faster · Non-variadic calls up to 10% faster · Both get it.
- Nothing, both faster · `math.clamp`, `math.sign`, `math.round` 2.3x, 2x, 1.6x faster · Both get it.
- Nothing, both faster · `coroutine.resume` ~10% faster · Both get it.
- Nothing, both faster · Compares with constants (and `nil`) faster · Both get it.
- Nothing, both faster · Builtin calls like `math.abs` faster · Both get it.
- Nothing, both faster · `rawset`, `rawget`, `rawequal`, two-argument `table.insert` 40-50% faster; `table.insert(t, v)` beats `t[#t+1] = v` · Anvil's `push` writes `table.insert(list, v)` (luau.rs), the fast form.
- Nothing, Studio tool · Debugger shows the chain of threads; break on all errors, even inside `pcall` · Studio's debugger; stops inside Anvil's `try` become visible.
- Nothing · `debug.info` with `slnfa` · Anvil's stops read lines through `debug.info` already (runtime.rs).

### 2021-03-01 · [Recap: February 2021](https://luau.org/news/2021-03-01-luau-recap-february-2021/)

- Nothing, both faster · Table key and global assignments ~2% faster · Both get it.
- Nothing, both faster · Luau function calls ~3% faster · Both get it.
- Nothing, both faster · `%` faster on Windows · Both get it.
- Nothing, Studio tool · Coroutines can be debugged (breakpoints, stepping) · Studio's debugger; Anvil's waits run in threads, so this is what lets the owner step through them.
- Nothing · `table.clear` keeps capacity · Anvil writes `table.clear` already (compiler/README.md).
- Nothing, fix · `string.char` errors on out-of-range codes · Fix inside Luau.

### 2020-11-19 · [Luau Type Checking Release](https://luau.org/news/2020-11-19-luau-type-checking-release/)

- Nothing · Type annotations are dropped by the compiler: no speed difference, for now · True in 2020; native code reads them since 2024 (brief "Faster Luau on Roblox").

### 2020-10-30 · [Recap: October 2020](https://luau.org/news/2020-10-30-luau-recap-october-2020/)

- Nothing, fix · `utf8.charpattern` matches Lua 5.3; `string.pack` errors early on huge formats · Fixes inside Luau.
- Nothing, both faster · `:` calls on strings ~10% faster · Both get it.
- Nothing, both faster · `string.sub` ~20% faster · Both get it.

### 2020-08-11 · [Recap: August 2020](https://luau.org/news/2020-08-11-luau-recap-august-2020/)

- **Opens** · `string.pack`/`string.unpack`/`string.packsize` from Lua 5.3 · A way to pack remote data (pain 13); buffers are the faster one today (brief "Remote values packed into buffers").
- Nothing, fix · `%g` and `\0` in patterns; `string.gsub` stricter on `%` in replacements · Anvil writes no patterns of its own.
- Nothing, both faster · Constant locals eliminated when debugging is off (server, client) · Anvil's `let` constants get it.
- Nothing, both faster · Compiling ~5% faster · Both get it.
- Nothing · `math.round` · Library form; Anvil can write it.

### 2020-06-20 · [Recap: June 2020](https://luau.org/news/2020-06-20-luau-recap-june-2020/)

- Nothing · `os.clock` (about 1 us) and `os.date` format strings · `bench/` times with `os.clock`; nothing to change.
- Nothing · `string.byte`/`string.char` ~4x faster when called as `string.byte(s, i)`, not `s:byte(i)` · Fastcall needs the library call form; Anvil's own code never calls them today.
- Nothing, both faster · Coroutine resume ~10% faster · Both get it.
- Nothing, both faster · `typeof()` ~6x faster · Anvil's checks at remotes use `typeof`; they get it.
- Nothing, both faster · New allocator: allocation-heavy code ~15% faster, heap 1-6% smaller · Both get it (pain 38).
- Nothing, both faster · Tables keyed by Instances as fast as by strings · Anvil's maps keyed by players and parts get it.
- Nothing, fix · Optimization bug ("expected number, got table" on `math.` calls) fixed · Fix inside Luau.
- Nothing, both faster · Non-array tables 20% smaller · Anvil's structs are such tables (pain 38).
- Nothing, both faster · Function objects up to 30% smaller · Both get it.

### 2020-05-18 · [Recap: May 2020](https://luau.org/news/2020-05-18-luau-recap-may-2020/)

- **Pain** · Locals limited to 200, upvalues 200, registers 255 per function, with errors at the right place · Pain 9 as it stands; Anvil spills over 180 top-level names into `anvil_top`.
- Nothing · `__gc` removed from the VM; collection ~25% faster · Anvil never writes `__gc`; its cleanup is `until owner`, not finalizers.
- Nothing, both faster · `table.unpack` ~15% faster; `unpack` and `table.unpack` are one function · Both get it.
- Nothing, both faster · Identifier parsing fixed: compiling ~5% faster · Both get it.
- Nothing, both faster · `Vector3` constructors and operators a bit faster · Both get it.
- Nothing, both faster · Strings 8 bytes smaller on 64-bit · Both get it.
- Nothing, both faster · Line tables ~3.2x smaller; bytecode up to 1.5x smaller · Both get it.
- Nothing, both faster · Heap size accounting more accurate, heap ~10% smaller · Both get it.
- Nothing, fix · `coroutine.wrap`/`create` take C functions · Fix inside Luau.
- Nothing, fix · `require` no longer skips errors after a module yields · Fix inside Luau.

### 2020-02-25 · [Recap: February 2020](https://luau.org/news/2020-02-25-luau-recap-february-2020/)

- Nothing, Studio tool · Debugger beta under the Luau VM beta · Studio's debugger.
- Nothing, both faster · Truth checks 2-3% faster · Both get it.
- Nothing, both faster · `table.create` with a value and `table.pack` ~1.5x faster · Both get it.
- Nothing, both faster · Array filling faster (`Terrain:ReadVoxels` ~10%) · Both get it.
- Nothing, both faster · `pcall`/`xpcall` catching engine errors ~1.5x faster · Anvil's `try` is a `pcall`; it gets this unchanged.
- Nothing, both faster · Strings take 8 bytes less · Both get it.
- Nothing, both faster · Closures capturing never-assigned locals up to 2x faster to make · Anvil's `let` is never assigned after, so its closures capture by value already; both get it.
- Nothing, both faster · Windows loop regression fixed; VS2017 ~10% faster · Both get it.
- Nothing, both faster · Lua function calls ~10% faster on Windows · Both get it.
- Nothing, both faster · `{...}` ~3x faster · Both get it.
- Nothing · `LoadLibrary` removed · Anvil never wrote it.

### 2020-01-16 · [Luau Type Checking Beta](https://luau.org/news/2020-01-16-luau-type-checking-beta/)

- No runtime item: the post is about types, analysis or syntax.

### 2019-11-11 · [Recap: November 2019](https://luau.org/news/2019-11-11-luau-recap-november-2019/)

- Nothing, Studio tool · Debugger beta for the new VM · Studio's debugger; Anvil's line map decides what it shows (step 12).
- Nothing, both faster · The `pairs`/`ipairs` loop specialization also works for localized versions and `next, table` · Anvil writes `for _, x in list` plainly (generalized iteration); both get it.
- Nothing, both faster · `a^k` faster for k = 2 and 0.5 · Both get it.
- Nothing, both faster · Calls and property reads on deeply nested Roblox objects ~2x faster · Both get it.
- Nothing, both faster · `.X/.Y/.Z` on Vector types ~30% faster · Both get it.
- Nothing, both faster · Interpreter ~5-6% faster on Windows and Xbox · Both get it.
- Nothing · Fastcall for builtins, when called as a global or localized global (`math.max(x, 1)`); off under `getfenv`/`setfenv` · Anvil writes `math.max(...)` as a global call and never `getfenv`, so its calls take the fast path already.
- Nothing · `table.pack`, `table.unpack`, `table.move`, `coroutine.isyieldable`, `math.log(x, base)` · Library forms Anvil can write; none is needed by a game today.
- **Faster** · `table.create(count, value)` and `table.find` · `table.create` is the sized-list path; Anvil never writes it (brief "Faster Luau on Roblox").
- Elsewhere · `\z`, `\x`, `\u` escapes, binary literals, `_` in numbers · Syntax: platform/sweep/luau-language.md.
- Nothing, fix · Correctness: `-0` kept, `getfenv(0)` deoptimizes, >255 call arguments, very long blocks, NaN compares on Windows Studio · Fixes inside Luau; Anvil's Luau gets them unchanged.
- **Pain** · Upvalue limit raised from 60 to 200 · Pain 9: the same 200 as locals; Anvil's top-level spill (`anvil_top`) keeps under both.

## Today's docs

The pages on speed, native code, profilers, Parallel Luau and the libraries, as they stand: the Creator Hub from [`Roblox/creator-docs`](https://github.com/Roblox/creator-docs) at `f1ece7c` (2026-12-12), luau.org from [`luau-lang/site`](https://github.com/luau-lang/site) at `1cd6a91` (2026-11-28). One line for each thing a page says that bears on Anvil.

### [Native code generation](https://create.roblox.com/docs/luau/native-code-gen) · Creator Hub · 2026-12-12

- **Pain** · "Native code generation is only supported for server-side scripts and client-side scripts on Android devices." · Pain 37 as it stands.
- **Faster** · `--!native` on a script compiles its functions, and the top level "if deemed profitable"; `@native` on one function; "manually placed `--!native` comments are currently required" · Anvil writes neither (brief "Faster Luau on Roblox").
- **Faster** · Costs: compile time at server start, memory, and "a limit on the total allowed amount of natively compiled code in a game", which "a judicious use of the `@native` attribute" addresses · Why the brief marks hot functions, not whole modules.
- Nothing · Code to avoid: `getfenv`/`setfenv`, built-ins given non-numbers, wrong types passed to annotated functions · Anvil writes none of these; its checker keeps types right.
- **Faster** · Type annotations on arguments are checked; "especially recommended to annotate `Vector3` arguments" · Brief "Faster Luau on Roblox".
- Nothing, Studio tool · Breakpoints turn native execution off for that function; locals may be missing in native frames · The debugger shows Luau; Anvil's line map is unchanged.
- Nothing, Studio tool · The Script Profiler marks native functions `<native>`; LuauHeap shows native code as `[native]` · How to check the brief's marks took.
- **Faster** · `debug.dumpcodesize()` in the Command Bar lists native code size per function against the limit · The brief's proof.
- Nothing · Limits: 64K instructions in a block, 32K blocks in a function, 1 million instructions a module, and a memory cap; past them code runs as bytecode · Anvil's functions are far below; the brief checks a whole game.

### [Comments](https://create.roblox.com/docs/luau/comments) · Creator Hub · 2026-12-12

- Nothing · `--!optimize` 0, 1 ("default in Studio testing") or 2 ("default in live games") · Anvil writes `--!optimize 2` on every module, so Studio runs what live games run.
- Nothing · The directives `--!strict`, `--!nonstrict`, `--!nocheck`, `--!native`, `--!nolint` · Anvil writes none but `--!optimize`.

### [Improve performance](https://create.roblox.com/docs/performance-optimization/improve) · Creator Hub · 2026-12-12

- Nothing · Script computation: expensive work on `RunService` frame events, `task.wait` to spread work, multithreading, native code for server scripts · Anvil's `on step` is such work; briefs "Parallel step" and "Faster Luau on Roblox".
- Nothing · Extended Services for Compute for servers that still run out of CPU · A paid service; the services file judges it.
- **Opens** · MicroProfiler scopes and `debug.profilebegin`/`profileend` "for tagging specific code" · Brief "Profile labels".
- Nothing · Memory: LuaHeap, InstanceCount and PlaceScriptMemory in the Developer Console; connections that are never disconnected leak; `Workspace.PlayerCharacterDestroyBehavior` · Pain 18; Anvil's `until owner` disconnects; the engine file judges the property.

### [Script Profiler](https://create.roblox.com/docs/studio/optimization/scriptprofiler) · Creator Hub · 2026-12-12

- **Opens** · 1 kHz or 10 kHz sampling; Export writes JSON whose `Functions` carry `Name`, `Source`, `Line` and an `IsNative` flag · Pain 39: a script can turn it into Anvil lines (brief "Profile labels").

### [Memory usage](https://create.roblox.com/docs/studio/optimization/memory-usage) · Creator Hub · 2026-12-12

- **Opens** · Luau heap: snapshots, a graph from the registry, and Memory Categories, "the same name as the script" unless set with `debug.setmemorycategory` · Pain 38: Anvil's memory shows under module names (brief "Profile labels").

### [Parallel Luau](https://create.roblox.com/docs/scripting/multithreading) · Creator Hub · 2026-12-12

- **Faster** · Actors, `task.desynchronize`/`task.synchronize`, `ConnectParallel`, no `require` in parallel, thread-safety levels, Actor messaging and `SharedTable`; "use more Actors" · Brief "Parallel step".

### Libraries · [buffer](https://create.roblox.com/docs/reference/engine/libraries/buffer), [vector](https://create.roblox.com/docs/reference/engine/libraries/vector), [coroutine](https://create.roblox.com/docs/reference/engine/libraries/coroutine), [debug](https://create.roblox.com/docs/reference/engine/libraries/debug), [task](https://create.roblox.com/docs/reference/engine/libraries/task), [math](https://create.roblox.com/docs/reference/engine/libraries/math), [table](https://create.roblox.com/docs/reference/engine/libraries/table) · Creator Hub · 2026-12-12

- **Opens** · `buffer`: 30 functions, `readbits`/`writebits` and `readvectorf32x2`/`x3`, `writevectorf32x2`/`x3` among them · Brief "Remote values packed into buffers".
- **Faster** · `vector`: `create`, `zero`, `one`, `magnitude`, `normalize`, `cross`, `dot`, `angle`, `floor`, `ceil`, `abs`, `sign`, `clamp`, `lerp`, `max`, `min` · Anvil writes only `magnitude` and `normalize` (brief "Faster Luau on Roblox").
- **Opens** · `coroutine.finally`: the callback gets `"finished"`, `"error"` or `"cancelled"` (from `coroutine.close` or `task.cancel`), last registered first · Brief "Thread cleanup".
- **Opens** · `debug`: `profilebegin`, `profileend`, `getmemorycategory`, `setmemorycategory`, `resetmemorycategory`, `dumpcodesize` · Brief "Profile labels".
- Nothing · `task`: `spawn`, `defer`, `delay`, `desynchronize`, `synchronize`, `wait`, `cancel` · Anvil's Luau uses `spawn`, `defer`, `delay`, `wait` and `cancel` already.
- Nothing · `math`: `isfinite`, `isinf`, `isnan`, `lerp`, `map` and the constants · Anvil's whole-number check `x * 0 == 0` needs no call.
- **Faster** · `table.create(n)` · Brief "Faster Luau on Roblox".

### [How we make Luau fast](https://luau.org/performance) · luau.org · 2026-11-28

- Nothing · `-O2` inlines `local function`s and unrolls constant loops; "deep" constant folding; type information for small peephole steps · Anvil writes `--!optimize 2` and `local function` for this.
- Nothing · Fast calls need the call to be "obvious": `math.max(x, 1)` or a localized global, not a method call · Anvil writes library calls that way.
- Nothing · Generalized `for .. in t` is as fast as `pairs`/`ipairs`; `for i=1,#t` "slightly slower" · Anvil writes `for _, x in list`.
- Nothing · Table literals with every field at once take the template path; `table.insert` is the fastest append of unknown size · Anvil does both.
- **Faster** · "preallocating tables using `table.create`" with known indices "can result in much faster code" · Brief "Faster Luau on Roblox".
- Nothing · Upvalues never assigned are captured by value; closures may be cached · Anvil's `let` gets it.
- Nothing · The allocator, incremental collector, paged sweeper · Pain 38 is eased for both alike.

### [Profiling your Luau code](https://luau.org/profile) · luau.org · 2026-11-28

- **Opens** · `luau --profile` writes `profile.out` and the collector's share; `tools/perfgraph.py` draws a flame graph · Off Roblox, through the line map (brief "Profile labels").

### [Standard Library](https://luau.org/library) · luau.org · 2026-11-28

- Nothing · Has `coroutine.finally`, `math.isfinite`, `table.create`, the `buffer` and `vector` libraries; not `buffer.readvectorf32x3` or the other vector buffer functions · The Creator Hub pages above are newer for Roblox.

## Lute

Every tag of [luau-lang/lute](https://github.com/luau-lang/lute), newest first: 312 tags (309 nightlies, `v1.0.0`, `test-release` and `test-release-2`), 1,092 changes in all. A change is listed under the first tag that holds it; a tag with none adds nothing over the one before. Lute is Luau's official runtime off Roblox (pain 31).

### v1.0.1-nightly.20261214 · 2026-12-13 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261214)

- Nothing · Let lint overrides turn rules back on (#1497) ([6de71752d](https://github.com/luau-lang/lute/commit/6de71752d), 2026-12-13) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20261213 · 2026-12-12 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261213)

- Nothing · Update Luau to 0.750 (#1529) ([25e58dd8d](https://github.com/luau-lang/lute/commit/25e58dd8d), 2026-12-12) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20261212 · 2026-12-12 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261212)

- Nothing · Update Lute to v1.0.1-nightly.20261211 (#1530) ([bdec08404](https://github.com/luau-lang/lute/commit/bdec08404), 2026-12-12) · Lute's own version bump.
- Nothing · Adds .mounts.json mounts to lute run (#1467) ([8db1351ca](https://github.com/luau-lang/lute/commit/8db1351ca), 2026-12-11) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Adds a prefer_const lint for local bindings that are never reassigned (#1499) ([16c88d4b3](https://github.com/luau-lang/lute/commit/16c88d4b3), 2026-12-11) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Update Luau to 0.749 (#1504) ([8f20a1ad3](https://github.com/luau-lang/lute/commit/8f20a1ad3), 2026-12-11) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Checks independent modules in parallel in `lute check`, with `-j<N>` to set the thread count (#1506) ([12cc23aaf](https://github.com/luau-lang/lute/commit/12cc23aaf), 2026-12-11) · Lute's type checking; Anvil writes Luau without annotations.

### v1.0.1-nightly.20261211 · 2026-12-11 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261211)

- Nothing · Adds extends and rules to lute lint config, so configs can build on shared presets (#1487) ([bf9b907c0](https://github.com/luau-lang/lute/commit/bf9b907c0), 2026-12-11) · Lute's own build and CI.
- Nothing · Update Lute to v1.0.1-nightly.20261204 (#1505) ([4366fbaec](https://github.com/luau-lang/lute/commit/4366fbaec), 2026-12-10) · Lute's own version bump.
- Nothing · Honor SSL_CERT_FILE when choosing the CA bundle (#1379) ([3fe7c8c20](https://github.com/luau-lang/lute/commit/3fe7c8c20), 2026-12-10) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · #infra Do not test that lute lint executed w/ paralellism is the same as lute lint in a single thread. (#1517) ([32568d16e](https://github.com/luau-lang/lute/commit/32568d16e), 2026-12-10) · Lute's own build and CI.
- Nothing · Adds ifs_same_cond and if_same_then_else lints for repeated if branches (#1512) ([656e8b1ff](https://github.com/luau-lang/lute/commit/656e8b1ff), 2026-12-10) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Stops `lute check` from retaining full type graphs (#1507) ([56ad669d4](https://github.com/luau-lang/lute/commit/56ad669d4), 2026-12-10) · Lute's type checking; Anvil writes Luau without annotations.

### v1.0.1-nightly.20261210 · 2026-12-09 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261210)

- Nothing · fix markdown rendering for sidebar (#1518) ([d094e2b84](https://github.com/luau-lang/lute/commit/d094e2b84), 2026-12-09) · Lute's own docs.

### v1.0.1-nightly.20261209 · 2026-12-08 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261209)

- Nothing · Adds scoped export publishing contract (#1500) ([bdfeac520](https://github.com/luau-lang/lute/commit/bdfeac520), 2026-12-08) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Add tableext.deepCombine and tableext.isArray (#1515) ([11cd4824c](https://github.com/luau-lang/lute/commit/11cd4824c), 2026-12-08) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20261206 · 2026-12-05 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261206)

- Nothing · Adds a suspicious_reverse_loop lint for backwards for loops missing a step (#1498) ([44dbb5f8b](https://github.com/luau-lang/lute/commit/44dbb5f8b), 2026-12-05) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20261205 · 2026-12-04 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261205)

- Nothing · Add example to lint config overrides docs (#1494) ([adbad029d](https://github.com/luau-lang/lute/commit/adbad029d), 2026-12-04) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Respect off in lint override ruleconfigs (#1493) ([7596105a1](https://github.com/luau-lang/lute/commit/7596105a1), 2026-12-04) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Match lint override paths relative to the config's directory (#1492) ([14d84ad65](https://github.com/luau-lang/lute/commit/14d84ad65), 2026-12-04) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds an empty_loop lint for empty while, repeat, and for bodies (#1491) ([961ab48b6](https://github.com/luau-lang/lute/commit/961ab48b6), 2026-12-04) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Add overrides to lint config (#1486) ([edb5a2200](https://github.com/luau-lang/lute/commit/edb5a2200), 2026-12-04) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20261204 · 2026-12-03 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261204)

- Nothing · Renames the package VFS to packagevfs and shares FileVfs helpers (#1466) ([00e32467d](https://github.com/luau-lang/lute/commit/00e32467d), 2026-12-03) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Adds a parser for the .mounts.json schema (#1465) ([e66b8634a](https://github.com/luau-lang/lute/commit/e66b8634a), 2026-12-03) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Adds coding-agent instructions that follow the lint contributor guide (#1489) ([856359bc5](https://github.com/luau-lang/lute/commit/856359bc5), 2026-12-03) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · 👩🏽‍🎨 Adds a contributor guide for lute lint rules (#1473) ([c4c3785d4](https://github.com/luau-lang/lute/commit/c4c3785d4), 2026-12-03) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · #infra Fix cache invalidation (technically lack of the former) in CI causing slow builds. (#1488) ([913e8acee](https://github.com/luau-lang/lute/commit/913e8acee), 2026-12-03) · Lute's own build and CI.
- Nothing · remove unlink zstd/brotli (#1484) ([364f164f6](https://github.com/luau-lang/lute/commit/364f164f6), 2026-12-03) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · #infra Apparently if you get an older image, it's ccache -V, not ccache -v (#1483) ([cfaeb8024](https://github.com/luau-lang/lute/commit/cfaeb8024), 2026-12-03) · Lute's own build and CI.
- Nothing · Fixes process.run with a timeout making console programs exit at once with no output on Windows (#1449) ([e4c515ae3](https://github.com/luau-lang/lute/commit/e4c515ae3), 2026-12-03) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · #infra set CCACHE_COMPILERCHECK=content to avoid miscellaneous cache misses. (#1482) ([e357375d4](https://github.com/luau-lang/lute/commit/e357375d4), 2026-12-02) · Lute's own build and CI.
- Nothing · #infra Speed up msvc builds (#1480) ([b65ccef86](https://github.com/luau-lang/lute/commit/b65ccef86), 2026-12-02) · Lute's own build and CI.
- Nothing · #infra Speed up CI (#1476) ([6d80549ae](https://github.com/luau-lang/lute/commit/6d80549ae), 2026-12-02) · Lute's own build and CI.

### v1.0.1-nightly.20261202 · 2026-12-02 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261202)

- Nothing · Infra: handle canceled CI runs the same as failed runs (#1477) ([81629cb90](https://github.com/luau-lang/lute/commit/81629cb90), 2026-12-02) · Lute's own build and CI.
- Nothing · bump ci timeout to 30 min (#1474) ([bc31c8acc](https://github.com/luau-lang/lute/commit/bc31c8acc), 2026-12-01) · Lute's own build and CI.
- Nothing · Fixes require failing to resolve aliases and modules through symbolic links (#1444) ([877cce8a7](https://github.com/luau-lang/lute/commit/877cce8a7), 2026-12-01) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · lute lint: follow-ups to the suppression speed-up (span.endsBefore in std, no per-violation lists) (#1462) ([e058168a4](https://github.com/luau-lang/lute/commit/e058168a4), 2026-12-01) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds a strict JSON parser to Lute.Common (#1470) ([11d0cf9a2](https://github.com/luau-lang/lute/commit/11d0cf9a2), 2026-12-01) · Lute's tools for Luau syntax; Anvil reads Anvil.

### v1.0.1-nightly.20261201 · 2026-11-30 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261201)

- Nothing · lute lint: suppression comments are handled by a standalone module (#1461) ([c79d3039e](https://github.com/luau-lang/lute/commit/c79d3039e), 2026-11-30) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fixes crashes and lost calls when a vm.create worker is called repeatedly (#1447) ([6c2b4da3c](https://github.com/luau-lang/lute/commit/6c2b4da3c), 2026-11-30) · Lute's own runtime.
- Nothing · lute lint: an inner lute-lint-report now overrides an outer lute-lint-ignore on a local, for or expression (#1459) ([dbf1e346e](https://github.com/luau-lang/lute/commit/dbf1e346e), 2026-11-30) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · lint: sort autofixes last-to-first with a strict ordering (#1451) ([9594dc3c4](https://github.com/luau-lang/lute/commit/9594dc3c4), 2026-11-30) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fixes lute lint crashing on violations inside table types (#1457) ([aadd22063](https://github.com/luau-lang/lute/commit/aadd22063), 2026-11-30) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Update Luau to 0.748 (#1445) ([685b9e21a](https://github.com/luau-lang/lute/commit/685b9e21a), 2026-11-21) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Makes lute lint exit with a non-zero code when a rule or file fails to lint (#1439) ([a2c9da85c](https://github.com/luau-lang/lute/commit/a2c9da85c), 2026-11-21) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Update Lute to v1.0.1-nightly.20261120 (#1446) ([85c1ca89d](https://github.com/luau-lang/lute/commit/85c1ca89d), 2026-11-21) · Lute's own version bump.

### v1.0.1-nightly.20261120 · 2026-11-19 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261120)

- Nothing · resolve lockfile aliases as directory aliases in pkg run (#1442) ([b4989b052](https://github.com/luau-lang/lute/commit/b4989b052), 2026-11-19) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Fixes snapshot tests failing when the working directory path contains "-" or other Lua pattern characters (#1441) ([20bb62553](https://github.com/luau-lang/lute/commit/20bb62553), 2026-11-19) · Lute's own tests.
- Nothing · Bugfix: pkg run resolves overlapping install roots to the most specific package (#1434) ([bcca727de](https://github.com/luau-lang/lute/commit/bcca727de), 2026-11-19) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Bugfix: pkg run fails on malformed lockfile instead of running with an empty graph (#1433) ([95055dfe2](https://github.com/luau-lang/lute/commit/95055dfe2), 2026-11-19) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Adds pkg run test for divergent transitive dependency (#1435) ([3dc0a03d4](https://github.com/luau-lang/lute/commit/3dc0a03d4), 2026-11-19) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Passes the end-of-file token to lute lint rules so they can see comments after the last statement (#1438) ([4ab590c48](https://github.com/luau-lang/lute/commit/4ab590c48), 2026-11-19) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fixes a flaky net.request timeout test that missed libcurl's "Connection timeout" wording (#1440) ([825c6df13](https://github.com/luau-lang/lute/commit/825c6df13), 2026-11-19) · Lute's own tests.
- Nothing · Fixes lute lint crashing on violations in files with no statements (#1436) ([94f909783](https://github.com/luau-lang/lute/commit/94f909783), 2026-11-19) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds a suppressible rule setting to lute lint to enforce a rule despite suppression comments (#1437) ([152b2861e](https://github.com/luau-lang/lute/commit/152b2861e), 2026-11-19) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20261119 · 2026-11-18 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261119)

- Nothing · Adds io.ewrite to write to standard error (#1431) ([850390478](https://github.com/luau-lang/lute/commit/850390478), 2026-11-18) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds CST support for const functions (#1432) ([b4517c12e](https://github.com/luau-lang/lute/commit/b4517c12e), 2026-11-18) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Bugfix: one malformed version should not break registry resolution (#1410) ([9838c8844](https://github.com/luau-lang/lute/commit/9838c8844), 2026-11-18) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Fixes io.write hanging on Windows when stdout is redirected to a file (#1430) ([1bddd516c](https://github.com/luau-lang/lute/commit/1bddd516c), 2026-11-18) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds a timeout option to net.request (#1429) ([8c6f6cdee](https://github.com/luau-lang/lute/commit/8c6f6cdee), 2026-11-18) · Lute's network library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20261117 · 2026-11-16 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261117)

- Nothing · Pkg install vendor (#1420) ([f9f4526e5](https://github.com/luau-lang/lute/commit/f9f4526e5), 2026-11-16) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261115 · 2026-11-14 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261115)

- Nothing · Fix `Debug/Debug_exception` by deferring call to exception completion handler (#1427) ([ca68c5fe4](https://github.com/luau-lang/lute/commit/ca68c5fe4), 2026-11-14) · Lute's own work.
- Nothing · Update Luau to 0.747 (#1425) ([680d26501](https://github.com/luau-lang/lute/commit/680d26501), 2026-11-14) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20261114 · 2026-11-14 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261114)

- Nothing · Update Lute to v1.0.1-nightly.20261110 (#1426) ([62a183f88](https://github.com/luau-lang/lute/commit/62a183f88), 2026-11-14) · Lute's own version bump.
- Nothing · Adds export support to the lute cst (#1424) ([36226ef29](https://github.com/luau-lang/lute/commit/36226ef29), 2026-11-14) · Lute's tools for Luau syntax; Anvil reads Anvil.

### v1.0.1-nightly.20261110 · 2026-11-09 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261110)

- Nothing · Adds incremental hash construction to the crypto library (#1422) ([c31a4c97e](https://github.com/luau-lang/lute/commit/c31a4c97e), 2026-11-09) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20261108 · 2026-11-07 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261108)

- Nothing · Update Lute to v1.0.1-nightly.20261105 (#1421) ([5a60ac4e2](https://github.com/luau-lang/lute/commit/5a60ac4e2), 2026-11-07) · Lute's own version bump.

### v1.0.1-nightly.20261107 · 2026-11-06 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261107)

- Nothing · Implement metadata to publish (#1419) ([0574afef6](https://github.com/luau-lang/lute/commit/0574afef6), 2026-11-06) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261105 · 2026-11-04 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261105)

- Nothing · Add visitStatConstDeclaration to unused_variable visitor (#1403) ([786115354](https://github.com/luau-lang/lute/commit/786115354), 2026-11-04) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Package store changes to work with content root (#1404) ([91198147b](https://github.com/luau-lang/lute/commit/91198147b), 2026-11-04) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261104 · 2026-11-03 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261104)

- Nothing · Bugfix: add forward checking to solver (#1417) ([fd0edf7da](https://github.com/luau-lang/lute/commit/fd0edf7da), 2026-11-03) · Lute's type checking; Anvil writes Luau without annotations.

### v1.0.1-nightly.20261103 · 2026-11-03 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261103)

- Nothing · Rename loom manifest and lock to pkg and update pkg.md (#1415) ([4d0a0e539](https://github.com/luau-lang/lute/commit/4d0a0e539), 2026-11-03) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Bugfix: preserve solver slots when wiring lockfile dependencies (#1400) ([06f961c07](https://github.com/luau-lang/lute/commit/06f961c07), 2026-11-02) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update Lute to v1.0.1-nightly.20261030 (#1414) ([b14eafe18](https://github.com/luau-lang/lute/commit/b14eafe18), 2026-11-02) · Lute's own version bump.
- Nothing · Update Luau to 0.745 (#1413) ([b275b0313](https://github.com/luau-lang/lute/commit/b275b0313), 2026-11-02) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20261031 · 2026-10-30 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261031)

- Nothing · Publish PR5: implement publish command (#1392) ([ca72250c1](https://github.com/luau-lang/lute/commit/ca72250c1), 2026-10-30) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261030 · 2026-10-29 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261030)

- Nothing · add loom.config.luau to batteries (#1408) ([98f58dccd](https://github.com/luau-lang/lute/commit/98f58dccd), 2026-10-29) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Publish PR4: implement publish call to registry (#1391) ([a1f2b4802](https://github.com/luau-lang/lute/commit/a1f2b4802), 2026-10-29) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Publish PR3: publish ZIP artifact builder (#1390) ([8e4d860fe](https://github.com/luau-lang/lute/commit/8e4d860fe), 2026-10-29) · Lute's own build and CI.
- Nothing · Publish PR2: Flatten manifest for publishing (#1389) ([4921b7bb1](https://github.com/luau-lang/lute/commit/4921b7bb1), 2026-10-29) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261029 · 2026-10-28 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261029)

- Nothing · Add `--mutable-cst` to `lute transform` (#1406) ([7cc922157](https://github.com/luau-lang/lute/commit/7cc922157), 2026-10-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Publish PR1: Implement manifest changes for publish (#1388) ([8d732475c](https://github.com/luau-lang/lute/commit/8d732475c), 2026-10-28) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Bugfix: make --exclude-dev and --locked flags instead of value having args (#1397) ([4d4f4f0c0](https://github.com/luau-lang/lute/commit/4d4f4f0c0), 2026-10-28) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Bugfix: fix registry package index order to sort newest to oldest (#1395) ([7e4f10a62](https://github.com/luau-lang/lute/commit/7e4f10a62), 2026-10-28) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Fix nested registry archive extraction (#1393) ([0eadf7ea4](https://github.com/luau-lang/lute/commit/0eadf7ea4), 2026-10-28) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261028 · 2026-10-27 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261028)

- Nothing · Update Luau to 0.744 (#1380) ([ead84220b](https://github.com/luau-lang/lute/commit/ead84220b), 2026-10-27) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20261027 · 2026-10-26 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261027)

- Nothing · Update Lute to v1.0.1-nightly.20261022 (#1398) ([337662f51](https://github.com/luau-lang/lute/commit/337662f51), 2026-10-26) · Lute's own version bump.

### v1.0.1-nightly.20261022 · 2026-10-21 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261022)

- Nothing · Bugfix for isntall issue (#1385) ([b39453fde](https://github.com/luau-lang/lute/commit/b39453fde), 2026-10-21) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261021 · 2026-10-20 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261021)

- Nothing · Bugfix to fix lock freshness checks (#1383) ([727783aae](https://github.com/luau-lang/lute/commit/727783aae), 2026-10-20) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261020 · 2026-10-19 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261020)

- Nothing · Adds mutable parse APIs to `@lute` (#1387) ([d1a759c40](https://github.com/luau-lang/lute/commit/d1a759c40), 2026-10-19) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fix lute typepack serialization (and also a compile error) (#1384) ([1b47572d5](https://github.com/luau-lang/lute/commit/1b47572d5), 2026-10-19) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update Lute to v1.0.1-nightly.20261016 (#1381) ([70494b3d6](https://github.com/luau-lang/lute/commit/70494b3d6), 2026-10-19) · Lute's own version bump.
- Nothing · Virtual Package Implementation (#1378) ([8be467af9](https://github.com/luau-lang/lute/commit/8be467af9), 2026-10-19) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261017 · 2026-10-16 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261017)

- Nothing · Fix lute lint bug in unused_variable (#1373) ([38ce79164](https://github.com/luau-lang/lute/commit/38ce79164), 2026-10-16) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20261016 · 2026-10-15 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261016)

- Nothing · use new `if local` syntax (#1330) ([e065a086c](https://github.com/luau-lang/lute/commit/e065a086c), 2026-10-15) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · add if-local support to lute lint (#1358) ([c920f89cd](https://github.com/luau-lang/lute/commit/c920f89cd), 2026-10-15) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · update stylua to 2.6.0 (#1377) ([e9f7b4bc9](https://github.com/luau-lang/lute/commit/e9f7b4bc9), 2026-10-15) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20261014 · 2026-10-13 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261014)

- Nothing · Update Lute to v1.0.1-nightly.20261009 (#1375) ([7b97087ae](https://github.com/luau-lang/lute/commit/7b97087ae), 2026-10-13) · Lute's own version bump.

### v1.0.1-nightly.20261009 · 2026-10-08 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261009)

- Nothing · Registry PR5: Implement install changes (#1339) ([662cb95cc](https://github.com/luau-lang/lute/commit/662cb95cc), 2026-10-08) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261007 · 2026-10-06 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261007)

- Nothing · Registry PR 4: Resolution and Lockfile Freshness Changes (#1338) ([90cad0598](https://github.com/luau-lang/lute/commit/90cad0598), 2026-10-06) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261006 · 2026-10-05 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261006)

- Nothing · Update Luau to 0.741 (#1362) ([a69dde6c1](https://github.com/luau-lang/lute/commit/a69dde6c1), 2026-10-05) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to v1.0.1-nightly.20261002 (#1363) ([8217cd378](https://github.com/luau-lang/lute/commit/8217cd378), 2026-10-05) · Lute's own version bump.

### v1.0.1-nightly.20261003 · 2026-10-02 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261003)

- Nothing · Registry PR3: Implement pkg run changes (#1335) ([c4f458d60](https://github.com/luau-lang/lute/commit/c4f458d60), 2026-10-02) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Registry PR2: Update lockfile and registry store changes (#1333) ([f0bcce7e3](https://github.com/luau-lang/lute/commit/f0bcce7e3), 2026-10-02) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20261002 · 2026-10-01 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20261002)

- Nothing · Registry PR1: Implement manifest changes + Registry Url (#1332) ([dea257a52](https://github.com/luau-lang/lute/commit/dea257a52), 2026-10-01) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20260930 · 2026-09-29 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260930)

- Nothing · Update Lute to v1.0.1-nightly.20260929 (#1356) ([db0aacd2e](https://github.com/luau-lang/lute/commit/db0aacd2e), 2026-09-29) · Lute's own version bump.

### v1.0.1-nightly.20260929 · 2026-09-28 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260929)

- Nothing · Update Lute to v1.0.1-nightly.20260925 (#1351) ([f58a1db3f](https://github.com/luau-lang/lute/commit/f58a1db3f), 2026-09-28) · Lute's own version bump.
- Nothing · Update Luau to 0.740 (#1350) ([fbb5d14f5](https://github.com/luau-lang/lute/commit/fbb5d14f5), 2026-09-28) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20260925 · 2026-09-24 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260925)

- Nothing · docs: support doc generation of multiline function declarations (#1346) ([8965cd90c](https://github.com/luau-lang/lute/commit/8965cd90c), 2026-09-24) · Lute's own docs.

### v1.0.1-nightly.20260924 · 2026-09-23 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260924)

- Nothing · Update Lute to v1.0.1-nightly.20260918 (#1337) ([7cf9f8d0d](https://github.com/luau-lang/lute/commit/7cf9f8d0d), 2026-09-23) · Lute's own version bump.
- Nothing · Update Luau to 0.739 (#1336) ([07b6ce85f](https://github.com/luau-lang/lute/commit/07b6ce85f), 2026-09-23) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Fix memory leak in `net.serve` (#1342) ([ba96e04ec](https://github.com/luau-lang/lute/commit/ba96e04ec), 2026-09-23) · Lute's network library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260923 · 2026-09-22 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260923)

- Nothing · Permit top-level yielding in scripts (#1341) ([a92c14789](https://github.com/luau-lang/lute/commit/a92c14789), 2026-09-22) · Lute scripts may wait at the top level.

### v1.0.1-nightly.20260918 · 2026-09-17 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260918)

- Nothing · add timeout opt to process.run / process.system (#1242) ([afc05b8c3](https://github.com/luau-lang/lute/commit/afc05b8c3), 2026-09-17) · Lute's system library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260915 · 2026-09-14 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260915)

- Nothing · Update Lute to v1.0.1-nightly.20260909 (#1328) ([0fe688594](https://github.com/luau-lang/lute/commit/0fe688594), 2026-09-14) · Lute's own version bump.
- Nothing · Add CstStatConst type export to @std/syntax (#1323) ([c000bd252](https://github.com/luau-lang/lute/commit/c000bd252), 2026-09-14) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update Luau to 0.738 (#1327) ([5361fbec7](https://github.com/luau-lang/lute/commit/5361fbec7), 2026-09-14) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Luau to 0.737 (#1324) ([9829b2cbe](https://github.com/luau-lang/lute/commit/9829b2cbe), 2026-09-09) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20260909 · 2026-09-08 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260909)

- Nothing · Update Lute to v1.0.1-nightly.20260904 (#1325) ([b26d9bb4f](https://github.com/luau-lang/lute/commit/b26d9bb4f), 2026-09-08) · Lute's own version bump.
- Nothing · Adds subcommand support to the CLI battery (#1304) ([ad3c7c9ab](https://github.com/luau-lang/lute/commit/ad3c7c9ab), 2026-09-08) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260904 · 2026-09-03 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260904)

- Nothing · Update Luau to 0.736 (#1296) ([c57dec917](https://github.com/luau-lang/lute/commit/c57dec917), 2026-09-03) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to v1.0.1-nightly.20260828 (#1309) ([ac92181a9](https://github.com/luau-lang/lute/commit/ac92181a9), 2026-09-03) · Lute's own version bump.

### v1.0.1-nightly.20260903 · 2026-09-02 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260903)

- Nothing · fix debug documentation (#1321) ([b0070cfe0](https://github.com/luau-lang/lute/commit/b0070cfe0), 2026-09-02) · Lute's own docs.

### v1.0.1-nightly.20260902 · 2026-09-01 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260902)

- Nothing · `lute/debug`: add documentation (#1320) ([d804d157f](https://github.com/luau-lang/lute/commit/d804d157f), 2026-09-01) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute/debug`: set variable and set expression (#1303) ([6fbf1c0a0](https://github.com/luau-lang/lute/commit/6fbf1c0a0), 2026-09-01) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute/debug`: add onSourceLoad (#1319) ([2bb77d54b](https://github.com/luau-lang/lute/commit/2bb77d54b), 2026-09-01) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260829 · 2026-08-28 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260829)

- Nothing · `lute/debug`: exception breakpoints (#1291) ([18d6230ad](https://github.com/luau-lang/lute/commit/18d6230ad), 2026-08-28) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260828 · 2026-08-27 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260828)

- Nothing · `lute/debug`: source breakpoints (#1301) ([ce0d779c8](https://github.com/luau-lang/lute/commit/ce0d779c8), 2026-08-27) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260827 · 2026-08-26 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260827)

- Nothing · `lute/debug`: fix global scoping across files (#1315) ([06e97dfbf](https://github.com/luau-lang/lute/commit/06e97dfbf), 2026-08-26) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260826 · 2026-08-25 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260826)

- Nothing · `lute/debug`: solve race condition bug involving stopping the debugger (#1308) ([6bffea50b](https://github.com/luau-lang/lute/commit/6bffea50b), 2026-08-25) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260825 · 2026-08-24 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260825)

- Nothing · Remove flaky test (#1313) ([4178acb9c](https://github.com/luau-lang/lute/commit/4178acb9c), 2026-08-24) · Lute's own tests.

### v1.0.1-nightly.20260823 · 2026-08-22 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260823)

- Nothing · `lute format`: CLI scaffolding (#1255) ([96c42dd44](https://github.com/luau-lang/lute/commit/96c42dd44), 2026-08-22) · Lute's tools for Luau syntax; Anvil reads Anvil.

### v1.0.1-nightly.20260822 · 2026-08-21 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260822)

- Nothing · `lute/debug`: enable stopping in non-yieldable contexts (#1300) ([ccd1edc56](https://github.com/luau-lang/lute/commit/ccd1edc56), 2026-08-21) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260820 · 2026-08-19 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260820)

- Nothing · `lute/debug`: evaluate expressions (#1290) ([bfe25db94](https://github.com/luau-lang/lute/commit/bfe25db94), 2026-08-19) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260819 · 2026-08-18 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260819)

- Nothing · `lute/debug`: fix thread ordering (#1299) ([2740b1363](https://github.com/luau-lang/lute/commit/2740b1363), 2026-08-18) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute/debug`: add tracking for user-defined global variables (#1298) ([681f8a5c4](https://github.com/luau-lang/lute/commit/681f8a5c4), 2026-08-18) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · Fast tracks bugfixes from Luau 0.734+735 to unblock internal users of Lute (#1287) ([3a6bb75a7](https://github.com/luau-lang/lute/commit/3a6bb75a7), 2026-08-18) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20260816 · 2026-08-15 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260816)

- Nothing · Update Lute to v1.0.1-nightly.20260814 (#1297) ([683160fa0](https://github.com/luau-lang/lute/commit/683160fa0), 2026-08-15) · Lute's own version bump.

### v1.0.1-nightly.20260815 · 2026-08-14 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260815)

- Nothing · `lute/runtime`: fix scheduling issue with blocking on uv event loop (#1250) ([f6bdd78da](https://github.com/luau-lang/lute/commit/f6bdd78da), 2026-08-14) · Lute's own runtime.
- Nothing · fix 2: update logic of resolving ambiguous modules (#1295) ([82067d6e9](https://github.com/luau-lang/lute/commit/82067d6e9), 2026-08-14) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · `lute/debug`: fix stack frame display for multithreaded code (#1293) ([539232b62](https://github.com/luau-lang/lute/commit/539232b62), 2026-08-14) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260814 · 2026-08-13 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260814)

- Nothing · Rename `LuaValueType` -> `LuauValueType` (#1292) ([a623f234b](https://github.com/luau-lang/lute/commit/a623f234b), 2026-08-13) · Lute's own work.

### v1.0.1-nightly.20260813 · 2026-08-12 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260813)

- Nothing · `lute/debug`: inspect variables (#1288) ([526a710d7](https://github.com/luau-lang/lute/commit/526a710d7), 2026-08-12) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · fix: requiring a bare directory without init file should not cause ambiguity (#1289) ([b712e4b43](https://github.com/luau-lang/lute/commit/b712e4b43), 2026-08-12) · Lute's system library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260812 · 2026-08-11 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260812)

- Nothing · Refine and standardize `@batteries/cli` usage and help (#1281) ([70dc7f065](https://github.com/luau-lang/lute/commit/70dc7f065), 2026-08-11) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · `lute/debug`: add stack traces (#1280) ([cbf5298f4](https://github.com/luau-lang/lute/commit/cbf5298f4), 2026-08-11) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260811 · 2026-08-10 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260811)

- Nothing · Update Lute to v1.0.1-nightly.20260807 (#1285) ([89b41351b](https://github.com/luau-lang/lute/commit/89b41351b), 2026-08-10) · Lute's own version bump.
- Nothing · Update Luau to 0.733 (#1284) ([29284cfcc](https://github.com/luau-lang/lute/commit/29284cfcc), 2026-08-10) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20260807 · 2026-08-06 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260807)

- Nothing · `lute/debug`: add stepping (#1267) ([7dab7df8b](https://github.com/luau-lang/lute/commit/7dab7df8b), 2026-08-06) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260806 · 2026-08-05 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260806)

- Nothing · Improve `lute pkg` help text (#1273) ([be1062144](https://github.com/luau-lang/lute/commit/be1062144), 2026-08-05) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20260805 · 2026-08-04 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260805)

- Nothing · `lute/debug`: surface compile errors on launch (#1275) ([9f55c69fd](https://github.com/luau-lang/lute/commit/9f55c69fd), 2026-08-04) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute/debug`: add output redirection (#1269) ([fc3a3a534](https://github.com/luau-lang/lute/commit/fc3a3a534), 2026-08-04) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute/debug`: add refs to threads to stop gc (#1278) ([e666e4887](https://github.com/luau-lang/lute/commit/e666e4887), 2026-08-04) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · infra: update and format README (#1277) ([7710d11f3](https://github.com/luau-lang/lute/commit/7710d11f3), 2026-08-04) · Lute's own docs.
- Nothing · `lute/debug`: inspect threads (#1263) ([355f86a21](https://github.com/luau-lang/lute/commit/355f86a21), 2026-08-04) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute/debug`: fix destructor when in infinite loop (#1244) ([fe0683132](https://github.com/luau-lang/lute/commit/fe0683132), 2026-08-04) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260804 · 2026-08-03 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260804)

- Nothing · infra: enable CI for merge groups (#1276) ([3315749ce](https://github.com/luau-lang/lute/commit/3315749ce), 2026-08-03) · Lute's own build and CI.
- Nothing · Update Luau to 0.732 (#1270) ([186bd0ccb](https://github.com/luau-lang/lute/commit/186bd0ccb), 2026-08-03) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to v1.0.1-nightly.20260730 (#1271) ([f3c6f829f](https://github.com/luau-lang/lute/commit/f3c6f829f), 2026-08-03) · Lute's own version bump.

### v1.0.1-nightly.20260730 · 2026-07-29 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260730)

- Nothing · `lute/debug`: add prototype DAP adapter for breakpoints (#1251) ([1219ec545](https://github.com/luau-lang/lute/commit/1219ec545), 2026-07-29) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · Handle tables with __iter metamethod in `deepClone` (#1264) ([e95f8601b](https://github.com/luau-lang/lute/commit/e95f8601b), 2026-07-29) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260729 · 2026-07-28 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260729)

- Nothing · `lute/fs`: implement `fs.readIntoBuffer` API (#1252) ([658b10312](https://github.com/luau-lang/lute/commit/658b10312), 2026-07-28) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · `lute/debug`: adds multisource support (#1248) ([f5d3e3b38](https://github.com/luau-lang/lute/commit/f5d3e3b38), 2026-07-28) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · Updates codeowners of the debugger library (#1262) ([eb85c2202](https://github.com/luau-lang/lute/commit/eb85c2202), 2026-07-28) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260728 · 2026-07-27 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260728)

- Nothing · Update Lute to v1.0.1-nightly.20260723 (#1254) ([dc497193c](https://github.com/luau-lang/lute/commit/dc497193c), 2026-07-27) · Lute's own version bump.
- Nothing · Update Luau to 0.731 (#1253) ([63d6acc11](https://github.com/luau-lang/lute/commit/63d6acc11), 2026-07-27) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20260725 · 2026-07-24 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260725)

- Nothing · `lute/debug`: initial bindings to Luau (#1232) ([dce8c7436](https://github.com/luau-lang/lute/commit/dce8c7436), 2026-07-24) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute/debug`: buff breakpoint testing (#1249) ([2d418df22](https://github.com/luau-lang/lute/commit/2d418df22), 2026-07-24) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260723 · 2026-07-22 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260723)

- Nothing · `lute/debug`: connect pausing to Runtime (#1233) ([3979c2689](https://github.com/luau-lang/lute/commit/3979c2689), 2026-07-22) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · Add missing visitor methods (#1247) ([54945dd08](https://github.com/luau-lang/lute/commit/54945dd08), 2026-07-22) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · `lute/runtime`: clang-format (#1245) ([67ab0136e](https://github.com/luau-lang/lute/commit/67ab0136e), 2026-07-22) · Lute's own build and CI.

### v1.0.1-nightly.20260722 · 2026-07-21 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260722)

- Nothing · `lute check`: Support loading definition files (#1234) ([747e5a84d](https://github.com/luau-lang/lute/commit/747e5a84d), 2026-07-21) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Create and consolidate root `.config.luau` (#1241) ([1ade1939a](https://github.com/luau-lang/lute/commit/1ade1939a), 2026-07-21) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260721 · 2026-07-20 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260721)

- Nothing · lute pkg: Update resolution.luau (#1240) ([785a0e0e8](https://github.com/luau-lang/lute/commit/785a0e0e8), 2026-07-20) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Add query tests for each CST node type + fixes (#1239) ([c95d22bc6](https://github.com/luau-lang/lute/commit/c95d22bc6), 2026-07-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Add a minimal DAP adapter (#1222) ([7fd640813](https://github.com/luau-lang/lute/commit/7fd640813), 2026-07-20) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · `lute pkg`: Add user-defined credential hooks (#1226) ([2578e6e4c](https://github.com/luau-lang/lute/commit/2578e6e4c), 2026-07-20) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Update Luau to 0.730 (#1235) ([f915a2676](https://github.com/luau-lang/lute/commit/f915a2676), 2026-07-20) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to v1.0.1-nightly.20260717 (#1236) ([a80b2af72](https://github.com/luau-lang/lute/commit/a80b2af72), 2026-07-20) · Lute's own version bump.
- Nothing · lute pkg: refactor resolution.luau (#1230) ([995ceac3c](https://github.com/luau-lang/lute/commit/995ceac3c), 2026-07-19) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20260717 · 2026-07-16 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260717)

- Nothing · `lute self`: Support updating to latest nightly builds (#1231) ([8094bcddc](https://github.com/luau-lang/lute/commit/8094bcddc), 2026-07-16) · Lute's own build and CI.
- Nothing · Add breakpoints actually pausing execution (#1217) ([b506db0ea](https://github.com/luau-lang/lute/commit/b506db0ea), 2026-07-16) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.

### v1.0.1-nightly.20260716 · 2026-07-15 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260716)

- Nothing · Make `self` command casing consistent (#1229) ([41499244d](https://github.com/luau-lang/lute/commit/41499244d), 2026-07-15) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · `lute self`: Host lute installation manager (#1205) ([1ea61ec15](https://github.com/luau-lang/lute/commit/1ea61ec15), 2026-07-15) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Remove some any casts (#1228) ([91d2d6869](https://github.com/luau-lang/lute/commit/91d2d6869), 2026-07-15) · Lute's own work.

### v1.0.1-nightly.20260715 · 2026-07-14 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260715)

- Nothing · lute pkg: add overrides (#1220) ([b4d8c154e](https://github.com/luau-lang/lute/commit/b4d8c154e), 2026-07-14) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Add `values` to `tableext` (#1223) ([222b6783b](https://github.com/luau-lang/lute/commit/222b6783b), 2026-07-15) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260714 · 2026-07-13 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260714)

- Nothing · Update Luau to 0.729 (#1224) ([54aa1ba43](https://github.com/luau-lang/lute/commit/54aa1ba43), 2026-07-13) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to v1.0.1-nightly.20260710 (#1225) ([62352ac04](https://github.com/luau-lang/lute/commit/62352ac04), 2026-07-13) · Lute's own version bump.

### v1.0.1-nightly.20260710 · 2026-07-09 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260710)

- Nothing · Fix io.input() returning trailing line terminator on Windows (#1200) ([0ddb23f8c](https://github.com/luau-lang/lute/commit/0ddb23f8c), 2026-07-09) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Combine CstTableTypeItemStringProperty and CstTableTypeItemProperty (#1181) ([14d3d7d39](https://github.com/luau-lang/lute/commit/14d3d7d39), 2026-07-09) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260709 · 2026-07-08 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260709)

- Nothing · Add reassigned_parameter lint (#1144) ([8468a571c](https://github.com/luau-lang/lute/commit/8468a571c), 2026-07-08) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20260708 · 2026-07-07 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260708)

- Nothing · Update various lint messages (#1216) ([f8fe0caa6](https://github.com/luau-lang/lute/commit/f8fe0caa6), 2026-07-08) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Add `mapConcat` + `deepClone` to `tableext` (#1166) ([6323984ee](https://github.com/luau-lang/lute/commit/6323984ee), 2026-07-07) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Don't show empty paren in CLI help if no alias (#1211) ([c182010c7](https://github.com/luau-lang/lute/commit/c182010c7), 2026-07-07) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260707 · 2026-07-06 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260707)

- Nothing · lute pkg: Use lockfile for dependency resolution (#1201) ([486021958](https://github.com/luau-lang/lute/commit/486021958), 2026-07-06) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Update Luau to 0.728 (#1214) ([c06a72427](https://github.com/luau-lang/lute/commit/c06a72427), 2026-07-06) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to v1.0.1-nightly.20260701 (#1215) ([a31ba2869](https://github.com/luau-lang/lute/commit/a31ba2869), 2026-07-06) · Lute's own version bump.

### v1.0.1-nightly.20260701 · 2026-06-30 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260701)

- Nothing · Add ability to set breakpoints along with a new `lute/debug` library (#1202) ([e0d5979dd](https://github.com/luau-lang/lute/commit/e0d5979dd), 2026-06-30) · Lute's debugger (DAP); the editor extension (step 9) could step through `anvil test` with it, through the line map.
- Nothing · add `--output` flag for outputting lint diagnostics to file (#1198) ([319b44bf8](https://github.com/luau-lang/lute/commit/319b44bf8), 2026-06-30) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Update Luau to 0.727 (#1203) ([8f6a01a53](https://github.com/luau-lang/lute/commit/8f6a01a53), 2026-06-30) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20260630 · 2026-06-29 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260630)

- Nothing · Update Lute to v1.0.1-nightly.20260625 (#1204) ([c17ff4cef](https://github.com/luau-lang/lute/commit/c17ff4cef), 2026-06-29) · Lute's own version bump.

### v1.0.1-nightly.20260625 · 2026-06-24 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260625)

- Nothing · infra: upgrade curl to 8.21.0 (#1197) ([52852e07d](https://github.com/luau-lang/lute/commit/52852e07d), 2026-06-24) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · lute pkg: add dev dependencies (#1194) ([b7260655d](https://github.com/luau-lang/lute/commit/b7260655d), 2026-06-24) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Update Lute to v1.0.1-nightly.20260624 (#1196) ([5bf778e29](https://github.com/luau-lang/lute/commit/5bf778e29), 2026-06-24) · Lute's own version bump.

### v1.0.1-nightly.20260624 · 2026-06-23 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260624)

- Nothing · Fix slackbot formatting (#1193) ([2736b88de](https://github.com/luau-lang/lute/commit/2736b88de), 2026-06-23) · Lute's own build and CI.
- Nothing · lute pkg: update version constraint solving to add backtracking (#1173) ([2a22eca4c](https://github.com/luau-lang/lute/commit/2a22eca4c), 2026-06-23) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Add slackbot notifications for the Update Lute/Luau job (#1189) ([9109ee954](https://github.com/luau-lang/lute/commit/9109ee954), 2026-06-23) · Lute's own build and CI.
- Nothing · Update Luau to 0.726 (#1188) ([099dd96ab](https://github.com/luau-lang/lute/commit/099dd96ab), 2026-06-23) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update create-pr-request version (#1187) ([f6ba0642f](https://github.com/luau-lang/lute/commit/f6ba0642f), 2026-06-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Move lint and transform types into std, add chained aliases pointing to them (#954) ([1c6fa1427](https://github.com/luau-lang/lute/commit/1c6fa1427), 2026-06-23) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fix incorrect severity in lint config docs (#1186) ([fc16e9b18](https://github.com/luau-lang/lute/commit/fc16e9b18), 2026-06-23) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · CST Fixups (#1182) ([f8c2690ba](https://github.com/luau-lang/lute/commit/f8c2690ba), 2026-06-23) · Lute's tools for Luau syntax; Anvil reads Anvil.

### v1.0.1-nightly.20260619 · 2026-06-18 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260619)

- Nothing · Remove watch iterator debug print and restore timeout for test (#1180) ([1f7b39a8e](https://github.com/luau-lang/lute/commit/1f7b39a8e), 2026-06-18) · Lute's own tests.
- Nothing · loom: use GitHub's zipball api to preserve auth for private repos (#1179) ([5c292fb24](https://github.com/luau-lang/lute/commit/5c292fb24), 2026-06-18) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20260618 · 2026-06-17 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260618)

- Nothing · Update Luau to 0.725 (#1171) ([75317753a](https://github.com/luau-lang/lute/commit/75317753a), 2026-06-17) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update actions to support Node.js 24 following Node.js 20 deprecation (#1177) ([7c6acaa67](https://github.com/luau-lang/lute/commit/7c6acaa67), 2026-06-17) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · infra: `lute pkg` tests should be owned by `@luau-lang/lute-pkg-maintainers` (#1176) ([2d499c8bb](https://github.com/luau-lang/lute/commit/2d499c8bb), 2026-06-17) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Add `find` to `tableext` (#1170) ([fc421df8c](https://github.com/luau-lang/lute/commit/fc421df8c), 2026-06-17) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260617 · 2026-06-17 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260617)

- Nothing · `lute pkg`: introduce semver-versioned dependencies as a concept (#1164) ([71ec14ba7](https://github.com/luau-lang/lute/commit/71ec14ba7), 2026-06-16) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Update Lute to v1.0.1-nightly.20260612 (#1160) ([acbdf31fa](https://github.com/luau-lang/lute/commit/acbdf31fa), 2026-06-16) · Lute's own version bump.
- Nothing · infra: fix path to pkg command for CODEOWNERS (#1175) ([2b758bd0d](https://github.com/luau-lang/lute/commit/2b758bd0d), 2026-06-16) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · infra: add a CODEOWNERS file to set up review groups (#1174) ([d5536ed35](https://github.com/luau-lang/lute/commit/d5536ed35), 2026-06-16) · Lute's system library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260612 · 2026-06-11 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260612)

- Nothing · Fix unused-var lint bug (#1167) ([78237f6dd](https://github.com/luau-lang/lute/commit/78237f6dd), 2026-06-11) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20260611 · 2026-06-11 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260611)

- Nothing · One missed spot for ccache -sv in build script (at the end of the build) (#1169) ([6c59e757d](https://github.com/luau-lang/lute/commit/6c59e757d), 2026-06-11) · Lute's own build and CI.
- Nothing · Updates ccache options to not use -v(verbose) (#1168) ([091208dd6](https://github.com/luau-lang/lute/commit/091208dd6), 2026-06-11) · Lute's own build and CI.
- Nothing · Installs ccache for the linux containers used by the release process (#1165) ([d9f3cacce](https://github.com/luau-lang/lute/commit/d9f3cacce), 2026-06-10) · Lute's own build and CI.
- Nothing · Support bundling alias paths prefixed with "~" (#1162) ([e588c4ce5](https://github.com/luau-lang/lute/commit/e588c4ce5), 2026-06-09) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Bumps timeout on concurrent net test (#1159) ([905f1307f](https://github.com/luau-lang/lute/commit/905f1307f), 2026-06-05) · Lute's own tests.
- Nothing · runtime: fix the external device fallback path for `fs.move` (#1148) ([0d1465561](https://github.com/luau-lang/lute/commit/0d1465561), 2026-06-05) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Tweaks readme and gitignore with missing review comments (#1154) ([11f239ce6](https://github.com/luau-lang/lute/commit/11f239ce6), 2026-06-04) · Lute's own build and CI.
- Nothing · Enables ccache in CI to speed up builds (#1153) ([a74262628](https://github.com/luau-lang/lute/commit/a74262628), 2026-06-04) · Lute's own build and CI.

### v1.0.1-nightly.20260604 · 2026-06-03 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260604)

- Nothing · Update Lute to v1.0.1-nightly.20260529 (#1114) ([2763469d1](https://github.com/luau-lang/lute/commit/2763469d1), 2026-06-03) · Lute's own version bump.
- Nothing · Move parsing library into `@lute/syntax` (#1150) ([2c0d71a22](https://github.com/luau-lang/lute/commit/2c0d71a22), 2026-06-03) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Bumps lute ci timeout (#1151) ([23d165562](https://github.com/luau-lang/lute/commit/23d165562), 2026-06-02) · Lute's own build and CI.
- Nothing · Splits syntax library out from luau (#1149) ([10191118c](https://github.com/luau-lang/lute/commit/10191118c), 2026-06-02) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update `luau` version from 0.722 -> 0.723 (#1146) ([258af4ede](https://github.com/luau-lang/lute/commit/258af4ede), 2026-06-01) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Renames ParseResult to CstParseResult (#1145) ([7e0ac2103](https://github.com/luau-lang/lute/commit/7e0ac2103), 2026-06-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactors syntax.Punctuated (#1139) ([b940af130](https://github.com/luau-lang/lute/commit/b940af130), 2026-06-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · lute pkg: refactor `DependencySpec` into a tagged enumeration (#1129) ([32e37a612](https://github.com/luau-lang/lute/commit/32e37a612), 2026-06-01) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · parallelize lute lint (#1088) ([ab1ef8617](https://github.com/luau-lang/lute/commit/ab1ef8617), 2026-06-01) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20260529 · 2026-05-28 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260529)

- Nothing · infra: bootstrap into a separate bootstrap directory (#1130) ([a30d73e1a](https://github.com/luau-lang/lute/commit/a30d73e1a), 2026-05-28) · Lute's own build and CI.
- Nothing · Update Luau to 0.722 (#1102) ([ee4768bf3](https://github.com/luau-lang/lute/commit/ee4768bf3), 2026-05-28) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### v1.0.1-nightly.20260528 · 2026-05-27 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260528)

- Nothing · Renames Ast* node types to Cst* (#1124) ([85698506a](https://github.com/luau-lang/lute/commit/85698506a), 2026-05-27) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update CI so we actually typecheck (#1121) ([ec55a0903](https://github.com/luau-lang/lute/commit/ec55a0903), 2026-05-27) · Lute's own build and CI.
- Nothing · chore: make the `extern/unzip` vendored dependency typecheck in the New Type Solver. (#1125) ([17fa47504](https://github.com/luau-lang/lute/commit/17fa47504), 2026-05-27) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · `@batteries/toml`: clean up a bunch of the TOML library code. (#1123) ([4ac911ab4](https://github.com/luau-lang/lute/commit/4ac911ab4), 2026-05-27) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Refactors signal handling to take a generic lambda, not just a luau callback reference. (#1122) ([e931218fd](https://github.com/luau-lang/lute/commit/e931218fd), 2026-05-27) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Prevent host `SIGSEGV` on deeply nested or cyclic cross-VM tables (#1118) ([df4f31ce0](https://github.com/luau-lang/lute/commit/df4f31ce0), 2026-05-27) · Lute's own runtime.

### v1.0.1-nightly.20260523 · 2026-05-22 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260523)

- Nothing · Fix a few http server bugs (#1056) ([67087b901](https://github.com/luau-lang/lute/commit/67087b901), 2026-05-22) · Lute's network library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260522 · 2026-05-21 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260522)

- Nothing · Even faster JSON (#1104) ([b9c0aa0a2](https://github.com/luau-lang/lute/commit/b9c0aa0a2), 2026-05-21) · Lute's own runtime.
- Nothing · runtime: implement an API for signal handling (#1112) ([67880912d](https://github.com/luau-lang/lute/commit/67880912d), 2026-05-21) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Remove unnecessary wrapper on req server param (#1107) ([089cd1634](https://github.com/luau-lang/lute/commit/089cd1634), 2026-05-21) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · `assert.never` simple impl (#1063) ([e29289810](https://github.com/luau-lang/lute/commit/e29289810), 2026-05-21) · Lute's own tests.

### v1.0.1-nightly.20260521 · 2026-05-20 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260521)

- Nothing · Add cross-VM `buffer` type support (#1111) ([22f2df542](https://github.com/luau-lang/lute/commit/22f2df542), 2026-05-21) · Buffers pass between Lute's VMs.
- Nothing · cli: `lute run` should be able to list scripts in `.lute` (#1110) ([6760d1b13](https://github.com/luau-lang/lute/commit/6760d1b13), 2026-05-20) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Improve JSON correctness for math.huge, nan, and massive serialization parts (#1105) ([2ff96abdb](https://github.com/luau-lang/lute/commit/2ff96abdb), 2026-05-20) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add cross-VM `vector` type support (#1100) ([920301675](https://github.com/luau-lang/lute/commit/920301675), 2026-05-20) · Vectors pass between Lute's VMs.
- Nothing · Update Lute to v1.0.1-nightly.20260515 (#1103) ([2ac4d5da1](https://github.com/luau-lang/lute/commit/2ac4d5da1), 2026-05-20) · Lute's own version bump.
- Nothing · infra: add cmake option for bootstrapping lute without template files (#1099) ([b28e38769](https://github.com/luau-lang/lute/commit/b28e38769), 2026-05-20) · Lute's own build and CI.

### v1.0.1-nightly.20260519 · 2026-05-18 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260519)

- Nothing · Use string_view for server responses to remove an extra copy (#1106) ([d849d6a80](https://github.com/luau-lang/lute/commit/d849d6a80), 2026-05-18) · Lute's network library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260515 · 2026-05-14 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260515)

- Nothing · Separate linting business logic into `lintCore` (#1092) ([10e898a61](https://github.com/luau-lang/lute/commit/10e898a61), 2026-05-14) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20260514 · 2026-05-13 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260514)

- Nothing · Make sure integers are serialized (#1098) ([317c80690](https://github.com/luau-lang/lute/commit/317c80690), 2026-05-13) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Don't include locals in parse results (#1097) ([c30fe44d4](https://github.com/luau-lang/lute/commit/c30fe44d4), 2026-05-13) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Migrate net.request to curl multi (#1084) ([5e853ba33](https://github.com/luau-lang/lute/commit/5e853ba33), 2026-05-12) · Lute's network library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260513 · 2026-05-12 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260513)

- Nothing · loom: implement a parser and constraint solver for semver (#1081) ([3ff6c7964](https://github.com/luau-lang/lute/commit/3ff6c7964), 2026-05-12) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · runtime: change how we handle argument validation to match Luau builtins (#1094) ([3b79c8c79](https://github.com/luau-lang/lute/commit/3b79c8c79), 2026-05-12) · Lute's own runtime.
- Nothing · Remove crlf to lf on process.run (#1091) ([829ae9cd0](https://github.com/luau-lang/lute/commit/829ae9cd0), 2026-05-12) · Lute's system library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260512 · 2026-05-11 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260512)

- Nothing · Split tests and snapshots into separate steps (#1089) ([3a6c3180a](https://github.com/luau-lang/lute/commit/3a6c3180a), 2026-05-11) · Lute's own tests.

### v1.0.1-nightly.20260511 · 2026-05-10 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260511)

- Nothing · Update Lute to v1.0.1-nightly.20260508 (#1083) ([4ee975001](https://github.com/luau-lang/lute/commit/4ee975001), 2026-05-10) · Lute's own version bump.
- Nothing · Update Luau to 0.720 (#1082) ([201114d4f](https://github.com/luau-lang/lute/commit/201114d4f), 2026-05-10) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Upgrade extern dependencies (#1086) ([226d07679](https://github.com/luau-lang/lute/commit/226d07679), 2026-05-09) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20260508 · 2026-05-07 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260508)

- Nothing · Remove assertions fixed in Luau v 716 (#1077) ([b2b700f6a](https://github.com/luau-lang/lute/commit/b2b700f6a), 2026-05-07) · Lute's own tests.
- Nothing · loom: clean up type checking in editor experience (#1075) ([63e2e14c4](https://github.com/luau-lang/lute/commit/63e2e14c4), 2026-05-07) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · `@lute/fs`: clean up some smaller problems in the filesystem implementation code (#1073) ([f9fa2b904](https://github.com/luau-lang/lute/commit/f9fa2b904), 2026-05-07) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Child runtimes inherit the `RequireCtx` of their parent when spawned (#1074) ([eb812defc](https://github.com/luau-lang/lute/commit/eb812defc), 2026-05-07) · Lute's own runtime.

### v1.0.1-nightly.20260507 · 2026-05-06 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260507)

- Nothing · `@lute/fs`: fix a file handle memory leak, double-close race, and exclusive-mode flags (#1071) ([be3b9b92c](https://github.com/luau-lang/lute/commit/be3b9b92c), 2026-05-06) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · `@lute/fs`: fix Windows-specific synchronous call in symlink construction. (#1072) ([449be1e20](https://github.com/luau-lang/lute/commit/449be1e20), 2026-05-06) · Lute's own tests.
- Nothing · loom: unzip into a temporary directory first (#1069) ([28f72400a](https://github.com/luau-lang/lute/commit/28f72400a), 2026-05-06) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · loom: implement a shared store for placing package content. (#1066) ([e9e1bb043](https://github.com/luau-lang/lute/commit/e9e1bb043), 2026-05-06) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Add `no_any` lint (#1070) ([2450af9c8](https://github.com/luau-lang/lute/commit/2450af9c8), 2026-05-06) · Lute's linter; Anvil checks Anvil before it writes Luau.

### v1.0.1-nightly.20260506 · 2026-05-05 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260506)

- Nothing · `@std/fs`: add an `fs.move` operation to move/rename files and directories. (#1067) ([a46ba9bb0](https://github.com/luau-lang/lute/commit/a46ba9bb0), 2026-05-05) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Reverts a name change from server->wsserver (#1068) ([46a732db1](https://github.com/luau-lang/lute/commit/46a732db1), 2026-05-05) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Add a new AST replacement variant which can control whether or not trivia is preserved (#1052) ([834dd71e3](https://github.com/luau-lang/lute/commit/834dd71e3), 2026-05-05) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update Luau to 0.719 (#1062) ([a872dd2c9](https://github.com/luau-lang/lute/commit/a872dd2c9), 2026-05-05) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · loom: update the vendored version of luau-unzip and add more tests for `pkg install` (#1065) ([c78480743](https://github.com/luau-lang/lute/commit/c78480743), 2026-05-05) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.1-nightly.20260502 · 2026-05-01 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260502)

- Nothing · Fixes style for the websocket library (#1061) ([35b4603d1](https://github.com/luau-lang/lute/commit/35b4603d1), 2026-05-01) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Tidies up some code duplication in the websockets library (#1060) ([1856e1edf](https://github.com/luau-lang/lute/commit/1856e1edf), 2026-05-01) · Lute's network library off Roblox; Anvil's games use Roblox's.

### v1.0.1-nightly.20260501 · 2026-04-30 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260501)

- Nothing · Fixes a possible bug in lute compile caused by using argv[0] instead of the process executable path (#1059) ([a7e164462](https://github.com/luau-lang/lute/commit/a7e164462), 2026-04-30) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · infra: C ABI for Lute APIs (#1057) ([a25a7c478](https://github.com/luau-lang/lute/commit/a25a7c478), 2026-04-30) · Lute's own work.
- Nothing · Add a little disclaimer banner to the API documentation. (#1058) ([5d5442a14](https://github.com/luau-lang/lute/commit/5d5442a14), 2026-04-30) · Lute's own docs.

### v1.0.1-nightly.20260430 · 2026-04-28 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260430)

- Nothing · Update Lute to v1.0.1-nightly.20260424 (#999) ([131808a3f](https://github.com/luau-lang/lute/commit/131808a3f), 2026-04-28) · Lute's own version bump.
- Nothing · simple interactive mode for `lute transform` (#942) ([756f863de](https://github.com/luau-lang/lute/commit/756f863de), 2026-04-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update Luau to 0.718 (#1048) ([3a059a197](https://github.com/luau-lang/lute/commit/3a059a197), 2026-04-28) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · @batteries/toml: implement the TOML 1.1 specification (#1053) ([caa3c4b4e](https://github.com/luau-lang/lute/commit/caa3c4b4e), 2026-04-28) · Lute's own tests.
- Nothing · Updates docs README with current flow (#1055) ([962a97fb7](https://github.com/luau-lang/lute/commit/962a97fb7), 2026-04-28) · Lute's own docs.
- Nothing · Recommend luau-lsp in Lute workspace (#1054) ([0be1a6749](https://github.com/luau-lang/lute/commit/0be1a6749), 2026-04-28) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · runtime: implement serialization for `const` bindings (#1051) ([12179d2fd](https://github.com/luau-lang/lute/commit/12179d2fd), 2026-04-27) · Lute's tools for Luau syntax; Anvil reads Anvil.

### v1.0.1-nightly.20260425 · 2026-04-24 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260425)

- Nothing · Make @std/json faster (#1041) ([be339884f](https://github.com/luau-lang/lute/commit/be339884f), 2026-04-24) · Lute's own runtime.

### v1.0.1-nightly.20260424 · 2026-04-23 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260424)

- Nothing · Renames some files to better match our style guide (#1046) ([cbc57ce53](https://github.com/luau-lang/lute/commit/cbc57ce53), 2026-04-23) · Lute's own docs.
- Nothing · Snapshot tests now support a configuration file format to specify additional arguments. (#1040) ([ee9e98c9f](https://github.com/luau-lang/lute/commit/ee9e98c9f), 2026-04-23) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Introduces an abstraction for libuv streams. (#897) ([7baf3f295](https://github.com/luau-lang/lute/commit/7baf3f295), 2026-04-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Create Docker container release system (#1018) ([8dc55bf39](https://github.com/luau-lang/lute/commit/8dc55bf39), 2026-04-23) · Lute's own docs.
- Nothing · Targeted enablement of native (#1045) ([da0a961fc](https://github.com/luau-lang/lute/commit/da0a961fc), 2026-04-23) · Lute runs native code where marked; the same opt-in as Roblox (pain 37).
- Nothing · Fix @std/json compact output (#1042) ([adff99792](https://github.com/luau-lang/lute/commit/adff99792), 2026-04-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Enable codegen (#1043) ([3631702b0](https://github.com/luau-lang/lute/commit/3631702b0), 2026-04-23) · Lute runs native code; Anvil's speed check runs `luau --codegen` already.

### v1.0.1-nightly.20260423 · 2026-04-22 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260423)

- Nothing · Fix use after free with http request (#1038) ([2a133028d](https://github.com/luau-lang/lute/commit/2a133028d), 2026-04-22) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix Lute update automation (#1037) ([33054f64f](https://github.com/luau-lang/lute/commit/33054f64f), 2026-04-22) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Parallel test runners (#1002) ([e488f9003](https://github.com/luau-lang/lute/commit/e488f9003), 2026-04-22) · `lute test` runs tests in parallel; `anvil test` starts one Luau per test already.

### v1.0.1-nightly.20260422 · 2026-04-21 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260422)

- Nothing · docs: implement redirects into vitepress (#1035) ([7bc5845a1](https://github.com/luau-lang/lute/commit/7bc5845a1), 2026-04-21) · Lute's own docs.
- Nothing · Support lookup for system ca certs on linux (#1036) ([e04006581](https://github.com/luau-lang/lute/commit/e04006581), 2026-04-21) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds a verbose mode to `lute test` (#1033) ([ed01ad706](https://github.com/luau-lang/lute/commit/ed01ad706), 2026-04-21) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · documentation: add redirects to fix dead URIs from reference page refactoring (#1032) ([f1a7782a5](https://github.com/luau-lang/lute/commit/f1a7782a5), 2026-04-21) · Lute's own docs.
- Nothing · runtime: extract environment variable reading into a helper function (#1031) ([211ee2164](https://github.com/luau-lang/lute/commit/211ee2164), 2026-04-21) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Loom: Lockfile aliases + field consistency (#1008) ([b58ffc31b](https://github.com/luau-lang/lute/commit/b58ffc31b), 2026-04-21) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Comment on `luthier` migration to `@std` wrappers (#1030) ([42f711edd](https://github.com/luau-lang/lute/commit/42f711edd), 2026-04-21) · Lute's own build and CI.
- Nothing · `@lute/io`: fix a possible hang in `io.read` when reading returns no bytes read (#1029) ([30bd9b040](https://github.com/luau-lang/lute/commit/30bd9b040), 2026-04-21) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · runtime: clean up a few instances of memory leaks and other undefined behavior (#1028) ([1a178186e](https://github.com/luau-lang/lute/commit/1a178186e), 2026-04-21) · Lute's own runtime.
- Nothing · Fix yielding in vm lib (#1006) ([758588edf](https://github.com/luau-lang/lute/commit/758588edf), 2026-04-21) · Lute's own runtime.
- Nothing · Use uv for run loop (#1004) ([963cbd861](https://github.com/luau-lang/lute/commit/963cbd861), 2026-04-21) · Lute's own runtime.

### v1.0.1-nightly.20260421 · 2026-04-20 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260421)

- Nothing · Build Linux release with glibc 2.28 (#1020) ([a207b9291](https://github.com/luau-lang/lute/commit/a207b9291), 2026-04-20) · Lute's own build and CI.
- Nothing · Set macOS target version to 12.0 (#1019) ([f66113e9f](https://github.com/luau-lang/lute/commit/f66113e9f), 2026-04-20) · Lute's own build and CI.
- Nothing · Fix typos and inconsistencies with transform docs (#1010) ([8693e94bd](https://github.com/luau-lang/lute/commit/8693e94bd), 2026-04-20) · Lute's own docs.
- Nothing · Fix heap use after free in process.run (#1005) ([066559050](https://github.com/luau-lang/lute/commit/066559050), 2026-04-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Shrink release binary (#997) ([c2be9bc40](https://github.com/luau-lang/lute/commit/c2be9bc40), 2026-04-20) · Lute's own build and CI.
- Nothing · Use port 0 for net tests (#1003) ([48b0a741e](https://github.com/luau-lang/lute/commit/48b0a741e), 2026-04-20) · Lute's own tests.

### v1.0.1-nightly.20260420 · 2026-04-19 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260420)

- Nothing · Fix luthier --clean on Windows (#1011) ([2d3536e71](https://github.com/luau-lang/lute/commit/2d3536e71), 2026-04-19) · Lute's own build and CI.

### v1.0.1-nightly.20260419 · 2026-04-17 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260419)

- Nothing · Improve test discovery speed (#1001) ([1fee5c0a2](https://github.com/luau-lang/lute/commit/1fee5c0a2), 2026-04-17) · Lute's own tests.

### v1.0.1-nightly.20260417 · 2026-04-17 · [tag](https://github.com/luau-lang/lute/tree/v1.0.1-nightly.20260417)

- Nothing · fix(process): Default process.run stdio hangs when child reads stdin (#996) ([df8354b33](https://github.com/luau-lang/lute/commit/df8354b33), 2026-04-17) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · docs: update README to remove work-in-progress note (#992) ([40d2503e0](https://github.com/luau-lang/lute/commit/40d2503e0), 2026-04-17) · Lute's own docs.
- Nothing · Loom: Path dependencies (#990) ([dd78764ec](https://github.com/luau-lang/lute/commit/dd78764ec), 2026-04-17) · Lute's packages; step 10 weighs them with Wally and pesde.

### v1.0.0-nightly.20260417 · 2026-04-16 · [tag](https://github.com/luau-lang/lute/tree/v1.0.0-nightly.20260417)

- No new change.

### v1.0.0 · 2026-04-16 · [tag](https://github.com/luau-lang/lute/tree/v1.0.0)

- Nothing · infra: bump release number to 1.0.0 (#989) ([a4fbce2b7](https://github.com/luau-lang/lute/commit/a4fbce2b7), 2026-04-16) · Lute's own version bump.
- Nothing · website: write more extensive installation instructions for lute (#988) ([564de6a2f](https://github.com/luau-lang/lute/commit/564de6a2f), 2026-04-16) · Lute's own docs.
- Nothing · Adds documentation comments to @lute functions and some in std/luau (#987) ([24cbb158e](https://github.com/luau-lang/lute/commit/24cbb158e), 2026-04-16) · Lute's own docs.
- Nothing · Fixes docs for std task and failure (#986) ([f504a50f8](https://github.com/luau-lang/lute/commit/f504a50f8), 2026-04-16) · Lute's own docs.
- Nothing · website: move the logo to be public so it actually shows up in prod (#985) ([624b26469](https://github.com/luau-lang/lute/commit/624b26469), 2026-04-16) · Lute's own docs.
- Nothing · Adds a walkthrough for `lute transform` (#948) ([1be78491e](https://github.com/luau-lang/lute/commit/1be78491e), 2026-04-16) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update the website homepage. (#984) ([5baff3575](https://github.com/luau-lang/lute/commit/5baff3575), 2026-04-16) · Lute's own docs.
- Nothing · docs: capture exported types in current doc generation (#982) ([b3067de00](https://github.com/luau-lang/lute/commit/b3067de00), 2026-04-16) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Add WebSocket client and server (#966) ([472aaf7a2](https://github.com/luau-lang/lute/commit/472aaf7a2), 2026-04-16) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds `luau.requires` to `@std` (#889) ([b5786cd4a](https://github.com/luau-lang/lute/commit/b5786cd4a), 2026-04-16) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v0.1.0-nightly.20260416 · 2026-04-15 · [tag](https://github.com/luau-lang/lute/tree/v0.1.0-nightly.20260416)

- Nothing · Loom: resolve transitive dependencies (#972) ([a46f98d8c](https://github.com/luau-lang/lute/commit/a46f98d8c), 2026-04-15) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Adds more information about why you might use @std vs @lute to the API reference documentation (#979) ([777ea1215](https://github.com/luau-lang/lute/commit/777ea1215), 2026-04-15) · Lute's own docs.
- Nothing · @lute/io: implement `io.write` to write to stdout (#980) ([dd61fce76](https://github.com/luau-lang/lute/commit/dd61fce76), 2026-04-15) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Support yielding in net serve handler (#957) ([3c373178b](https://github.com/luau-lang/lute/commit/3c373178b), 2026-04-15) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix docs gen (#978) ([127a2f916](https://github.com/luau-lang/lute/commit/127a2f916), 2026-04-15) · Lute's own docs.

### v0.1.0-nightly.20260415 · 2026-04-14 · [tag](https://github.com/luau-lang/lute/tree/v0.1.0-nightly.20260415)

- Nothing · `@lute/process`: implement stdin support for default and inherit stdio kinds. (#977) ([5bd397363](https://github.com/luau-lang/lute/commit/5bd397363), 2026-04-14) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Orders API Reference tab by std/ then lute/ (#976) ([612c64796](https://github.com/luau-lang/lute/commit/612c64796), 2026-04-14) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### v0.1.0-nightly.20260414 · 2026-04-13 · [tag](https://github.com/luau-lang/lute/tree/v0.1.0-nightly.20260414)

- Nothing · Improve net.request errors (#973) ([c421e8947](https://github.com/luau-lang/lute/commit/c421e8947), 2026-04-13) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Update Luau to 0.716 (#969) ([5577d19f8](https://github.com/luau-lang/lute/commit/5577d19f8), 2026-04-13) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Adds `Runtime::runSource` method (#911) ([af170609d](https://github.com/luau-lang/lute/commit/af170609d), 2026-04-14) · Lute's own runtime.
- Nothing · Update Lute to 0.1.0-nightly.20260409 (#970) ([db111d6d3](https://github.com/luau-lang/lute/commit/db111d6d3), 2026-04-13) · Lute's own version bump.
- Nothing · Fix net server query parsing and empty response bodies (#965) ([e68cb2606](https://github.com/luau-lang/lute/commit/e68cb2606), 2026-04-13) · Lute's tools for Luau syntax; Anvil reads Anvil.

### v0.1.0-nightly.20260411 · 2026-04-11 · [tag](https://github.com/luau-lang/lute/tree/v0.1.0-nightly.20260411)

- Nothing · Fixes invalid yaml in nightly job (#971) ([c7846a5f5](https://github.com/luau-lang/lute/commit/c7846a5f5), 2026-04-10) · Lute's own build and CI.
- Nothing · Fixes the nightly and release jobs to point to the correct file (#967) ([d1096c535](https://github.com/luau-lang/lute/commit/d1096c535), 2026-04-10) · Lute's own build and CI.
- Nothing · `@std/task`: fix documentation generation by renaming `taskLib` to `task` (#964) ([ed1342f59](https://github.com/luau-lang/lute/commit/ed1342f59), 2026-04-09) · Lute's own docs.
- Nothing · @std: add documentation for the standard library API surface (#963) ([17d1124c8](https://github.com/luau-lang/lute/commit/17d1124c8), 2026-04-09) · Lute's own docs.
- Nothing · Fixes vitepress excluding test/ dir in doc generation (#962) ([126376aac](https://github.com/luau-lang/lute/commit/126376aac), 2026-04-09) · Lute's own docs.
- Nothing · runtime: introduce `LuteLibrary` shared interface for runtime modules. (#959) ([86e3dc1bf](https://github.com/luau-lang/lute/commit/86e3dc1bf), 2026-04-09) · Lute's own runtime.
- Nothing · Sets up a release job for Lute (#960) ([adbadb53a](https://github.com/luau-lang/lute/commit/adbadb53a), 2026-04-09) · Lute's own build and CI.
- Nothing · Add support to `lute compile` for bundling .config.luau (#952) ([1665e5a3c](https://github.com/luau-lang/lute/commit/1665e5a3c), 2026-04-09) · Lute's own runtime.
- Nothing · Updates lute lint to default to cwd if no lintee files specified (#961) ([46d7fdbc0](https://github.com/luau-lang/lute/commit/46d7fdbc0), 2026-04-09) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260409 · 2026-04-08 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260409)

- Nothing · runtime: fix a bug where durations from `@lute/fs` would not work correctly without requiring `@lute/time` (#958) ([e381b5559](https://github.com/luau-lang/lute/commit/e381b5559), 2026-04-08) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · infra: fix typechecking of luthier by using `xpcall` instead of `pcall` (#956) ([b8ca12859](https://github.com/luau-lang/lute/commit/b8ca12859), 2026-04-08) · Lute's own build and CI.
- Nothing · Fix luthier command (#955) ([d32052979](https://github.com/luau-lang/lute/commit/d32052979), 2026-04-08) · Lute's own build and CI.
- Nothing · Split net into client and server (#945) ([4542c9a4a](https://github.com/luau-lang/lute/commit/4542c9a4a), 2026-04-08) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · infra: improve luthier error behavior and help dialogues (and update `@batteries/cli` a bit in support of that) (#951) ([1f9971038](https://github.com/luau-lang/lute/commit/1f9971038), 2026-04-08) · Lute's own build and CI.
- Nothing · Contributing glob library to batteries (#935) ([3983c3efa](https://github.com/luau-lang/lute/commit/3983c3efa), 2026-04-08) · Lute's own docs.
- Nothing · Fixes a bug where the runtime will print "cannot resume coroutine" on a killed task (#943) ([0a9047dc6](https://github.com/luau-lang/lute/commit/0a9047dc6), 2026-04-08) · Lute's own runtime.
- Nothing · Allow for forcing unbuffered stdio via env (#953) ([65cf9e1f5](https://github.com/luau-lang/lute/commit/65cf9e1f5), 2026-04-08) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260408 · 2026-04-07 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260408)

- Nothing · Improves ModuleResolver's `resolveModule` by using `LuteReporter` and adds tests (#949) ([c072389cc](https://github.com/luau-lang/lute/commit/c072389cc), 2026-04-07) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update lute transform to use the CLI battery (#950) ([cd03b4fe8](https://github.com/luau-lang/lute/commit/cd03b4fe8), 2026-04-07) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update Lute to 0.1.0-nightly.20260403 (#938) ([5d61f576e](https://github.com/luau-lang/lute/commit/5d61f576e), 2026-04-07) · Lute's own version bump.
- Nothing · Add github.com auth token handling to loom (#936) ([0977b1fda](https://github.com/luau-lang/lute/commit/0977b1fda), 2026-04-07) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Adds support for a variadic argument to the CLI battery (#946) ([38681ac0b](https://github.com/luau-lang/lute/commit/38681ac0b), 2026-04-07) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Make loom's security check more robust (#940) ([3ebc38177](https://github.com/luau-lang/lute/commit/3ebc38177), 2026-04-07) · Lute's packages; step 10 weighs them with Wally and pesde.

### 0.1.0-nightly.20260407 · 2026-04-06 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260407)

- Nothing · Threads a reporter through the lute `Runtime` (#944) ([305cccfb0](https://github.com/luau-lang/lute/commit/305cccfb0), 2026-04-06) · Lute's own runtime.
- Nothing · Update Luau to 0.715 (#937) ([30d6c597d](https://github.com/luau-lang/lute/commit/30d6c597d), 2026-04-06) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Ensures that CI and local development workflows behave the same (#941) ([e77905c8e](https://github.com/luau-lang/lute/commit/e77905c8e), 2026-04-06) · Lute's own build and CI.

### 0.1.0-nightly.20260404 · 2026-04-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260404)

- Nothing · Makes `lute check` a blocking check (#933) ([e711f1fe3](https://github.com/luau-lang/lute/commit/e711f1fe3), 2026-04-03) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260403 · 2026-04-02 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260403)

- Nothing · Moves test.run() into @std/test/runner (#930) ([bf9347fac](https://github.com/luau-lang/lute/commit/bf9347fac), 2026-04-02) · Lute's own tests.
- Nothing · Refactors time library to expose camelCased method names (#931) ([d1df8083c](https://github.com/luau-lang/lute/commit/d1df8083c), 2026-04-02) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactors the task library to conform to style conventions (#928) ([f971a7a92](https://github.com/luau-lang/lute/commit/f971a7a92), 2026-04-02) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260402 · 2026-04-01 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260402)

- Nothing · Renames strcontains and strnotcontains assertions to be camelCased (#929) ([4655472e9](https://github.com/luau-lang/lute/commit/4655472e9), 2026-04-01) · Lute's own tests.
- Nothing · Refactors the test library to conform to our style standards Pt1 (#927) ([6e09c2656](https://github.com/luau-lang/lute/commit/6e09c2656), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactors @std/process and @lute/process to be more consistent (#926) ([a1433549f](https://github.com/luau-lang/lute/commit/a1433549f), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactor fs functions to be camelCased (#925) ([458c03fe2](https://github.com/luau-lang/lute/commit/458c03fe2), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactors std/syntax library to match conventions (#923) ([db08288e6](https://github.com/luau-lang/lute/commit/db08288e6), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactor std/system lib to match conventions (#924) ([db897e80f](https://github.com/luau-lang/lute/commit/db897e80f), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactors stringext library to match conventions (#922) ([75115a5cd](https://github.com/luau-lang/lute/commit/75115a5cd), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactor path library to match conventions (#921) ([eea0256f1](https://github.com/luau-lang/lute/commit/eea0256f1), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Refactors std APIs `json`, `luau`, `tableext` functions to be camelCase (#920) ([a83c39fd3](https://github.com/luau-lang/lute/commit/a83c39fd3), 2026-04-01) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260401 · 2026-03-31 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260401)

- **Opens** · Exposes @std/task as a wrapper around functions defined in @lute/task (#906) ([f62bf2a4f](https://github.com/luau-lang/lute/commit/f62bf2a4f), 2026-03-31) · `@std/task` off Roblox (brief "Tests off Roblox").
- Nothing · Consolidates `assert` equality checks into `assert.eq`, unexposing `tableeq` and `buffereq` (#904) ([07ad00b92](https://github.com/luau-lang/lute/commit/07ad00b92), 2026-03-31) · Lute's own tests.
- Nothing · Refactor AST expr and singleton string type types (#915) ([1e5ca65de](https://github.com/luau-lang/lute/commit/1e5ca65de), 2026-03-31) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Refactor stat AST types (#916) ([dc745a67a](https://github.com/luau-lang/lute/commit/dc745a67a), 2026-03-31) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Refactor type and type pack AST types (#917) ([795c35b4f](https://github.com/luau-lang/lute/commit/795c35b4f), 2026-03-31) · Lute's type checking; Anvil writes Luau without annotations.
- **Opens** · `Profiler`: single source for `sampling frequency` (#918) ([aa83e3f9a](https://github.com/luau-lang/lute/commit/aa83e3f9a), 2026-03-31) · Profiles and coverage off Roblox (pains 28, 39); briefs "Tests off Roblox" and "Profile labels".

### 0.1.0-nightly.20260331 · 2026-03-30 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260331)

- Nothing · Resolves typecheck errors in `lute test` (#914) ([23498af01](https://github.com/luau-lang/lute/commit/23498af01), 2026-03-30) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · Refactors Token and Span so their properties are camelCased (#913) ([c6c74590a](https://github.com/luau-lang/lute/commit/c6c74590a), 2026-03-30) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fixes some type errors in lute lint (#912) ([cc50860a0](https://github.com/luau-lang/lute/commit/cc50860a0), 2026-03-30) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Update Lute to 0.1.0-nightly.20260327 (#910) ([1155970d5](https://github.com/luau-lang/lute/commit/1155970d5), 2026-03-30) · Lute's own version bump.
- Nothing · Update Luau to 0.714 (#909) ([59b2f35bf](https://github.com/luau-lang/lute/commit/59b2f35bf), 2026-03-30) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Renames `assert.errors` to `assert.throws` and `assert.erroreq` to `assert.throwsWith` (#905) ([4fef00f3c](https://github.com/luau-lang/lute/commit/4fef00f3c), 2026-03-30) · Lute's own tests.

### 0.1.0-nightly.20260328 · 2026-03-27 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260328)

- Nothing · Adds `argnames` field in serialization of function Type (#907) ([6ed3142c9](https://github.com/luau-lang/lute/commit/6ed3142c9), 2026-03-27) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Adds a tutorial on how to write tests with lute (#890) ([0d36ec718](https://github.com/luau-lang/lute/commit/0d36ec718), 2026-03-27) · Lute's own docs.

### 0.1.0-nightly.20260327 · 2026-03-26 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260327)

- Nothing · Use embedded sources for `@std`, `@lute`, and `@batteries` in `lute check` (#862) ([12c0ca395](https://github.com/luau-lang/lute/commit/12c0ca395), 2026-03-27) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Support non-prefixed relative paths in script configuration files (#902) ([e23b2cd28](https://github.com/luau-lang/lute/commit/e23b2cd28), 2026-03-26) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260326 · 2026-03-25 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260326)

- Nothing · Changes the standard library implementation of `@std/time` to be backed by `@lute/time` (#900) ([de58e838a](https://github.com/luau-lang/lute/commit/de58e838a), 2026-03-25) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix `task.awaitall` (#901) ([6e159beaf](https://github.com/luau-lang/lute/commit/6e159beaf), 2026-03-25) · Lute's own runtime.
- Nothing · Finish lint config structure assertion (#858) ([0c157326e](https://github.com/luau-lang/lute/commit/0c157326e), 2026-03-25) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds `utils.isRequireCall` (#887) ([4798710fb](https://github.com/luau-lang/lute/commit/4798710fb), 2026-03-25) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Rename remaining lute API types to `PascalCase` (#899) ([d855c6e73](https://github.com/luau-lang/lute/commit/d855c6e73), 2026-03-25) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Fixes `TOML` deserialization (#877) ([884a72bcc](https://github.com/luau-lang/lute/commit/884a72bcc), 2026-03-25) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Enables CLI commands to use the lute version string defined in C++ (#898) ([5dd934517](https://github.com/luau-lang/lute/commit/5dd934517), 2026-03-25) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds `assert.that` to `@std/assert` (#896) ([9d81c53ab](https://github.com/luau-lang/lute/commit/9d81c53ab), 2026-03-25) · Lute's own tests.

### 0.1.0-nightly.20260325 · 2026-03-24 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260325)

- Nothing · Update Lute to 0.1.0-nightly.20260320 (#880) ([e97dc2505](https://github.com/luau-lang/lute/commit/e97dc2505), 2026-03-24) · Lute's own version bump.
- Nothing · `luthier`: change `constexpr` to `const` (#870) ([1bf2caaee](https://github.com/luau-lang/lute/commit/1bf2caaee), 2026-03-24) · Lute's own build and CI.
- Nothing · Update Luau to 0.713 (#894) ([87210a453](https://github.com/luau-lang/lute/commit/87210a453), 2026-03-24) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### 0.1.0-nightly.20260324 · 2026-03-23 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260324)

- Nothing · Rename all types to be PascalCase in lute APIs (#892) ([556e65d3c](https://github.com/luau-lang/lute/commit/556e65d3c), 2026-03-23) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260322 · 2026-03-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260322)

- Nothing · Add a lint rule to warn on functions which assign to global namespace (#893) ([991e5a148](https://github.com/luau-lang/lute/commit/991e5a148), 2026-03-20) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260321 · 2026-03-20 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260321)

- Nothing · Implements a `lute new <project>` subcommand. (#888) ([6024ee4d4](https://github.com/luau-lang/lute/commit/6024ee4d4), 2026-03-20) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Restricts codemod replacements to just strings (#891) ([5d3c690d1](https://github.com/luau-lang/lute/commit/5d3c690d1), 2026-03-20) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fixes the task.spawn, task.defer, and task.resume methods (#874) ([c3c821c5d](https://github.com/luau-lang/lute/commit/c3c821c5d), 2026-03-20) · Lute's own runtime.

### 0.1.0-nightly.20260320 · 2026-03-19 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260320)

- Nothing · Added path normalization in `check.luau` (#882) ([96d1afa75](https://github.com/luau-lang/lute/commit/96d1afa75), 2026-03-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds a simple guessing game tutorial to the guides/ section (#886) ([7f9b2a751](https://github.com/luau-lang/lute/commit/7f9b2a751), 2026-03-19) · Lute's own docs.
- Nothing · Fixes/silences type errors in the syntax library (#865) ([bdcb23627](https://github.com/luau-lang/lute/commit/bdcb23627), 2026-03-19) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260319 · 2026-03-18 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260319)

- Nothing · Adds a hello world section to the guide/ for Lute (#885) ([e0faf05ee](https://github.com/luau-lang/lute/commit/e0faf05ee), 2026-03-18) · Lute's own docs.
- Nothing · Updates AstNode types so that they are never also Tokens (#872) ([16bfc7e67](https://github.com/luau-lang/lute/commit/16bfc7e67), 2026-03-18) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260318 · 2026-03-17 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260318)

- Nothing · Use the new `math.nan` constant instead of `0 / 0` (#883) ([d9325d848](https://github.com/luau-lang/lute/commit/d9325d848), 2026-03-17) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260317 · 2026-03-16 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260317)

- Nothing · Update Luau to 0.712 (#879) ([6d6659e60](https://github.com/luau-lang/lute/commit/6d6659e60), 2026-03-16) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### 0.1.0-nightly.20260315 · 2026-03-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260315)

- Nothing · Renames `resolverequire` to `resolveModule` and return `path` instead of `string` (#876) ([6c347614b](https://github.com/luau-lang/lute/commit/6c347614b), 2026-03-12) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Renames `loadbypath` API to `loadModule` (#875) ([6c0514a3a](https://github.com/luau-lang/lute/commit/6c0514a3a), 2026-03-12) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260312 · 2026-03-11 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260312)

- Nothing · Modifies `assert.strcontains` so that specifying 1 instance asserts for exactly 1 instance (#864) ([0987045d3](https://github.com/luau-lang/lute/commit/0987045d3), 2026-03-11) · Lute's own tests.
- Nothing · camelCases luau test case names (#869) ([689712fb1](https://github.com/luau-lang/lute/commit/689712fb1), 2026-03-11) · Lute's own tests.

### 0.1.0-nightly.20260311 · 2026-03-10 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260311)

- Nothing · Updates luau test case style to be a bit more consistent (#868) ([93a18677d](https://github.com/luau-lang/lute/commit/93a18677d), 2026-03-10) · Lute's own tests.
- Nothing · Update Luau to 0.711 (#860) ([324a211e4](https://github.com/luau-lang/lute/commit/324a211e4), 2026-03-10) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Adds `process.args` property (#866) ([2a3e3ede8](https://github.com/luau-lang/lute/commit/2a3e3ede8), 2026-03-10) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Update Lute to 0.1.0-nightly.20260306 (#861) ([29b1bb6fb](https://github.com/luau-lang/lute/commit/29b1bb6fb), 2026-03-10) · Lute's own version bump.
- Nothing · chore: clean up a bunch of the type errors and analysis warnings in the codebase (#857) ([e746f0c64](https://github.com/luau-lang/lute/commit/e746f0c64), 2026-03-10) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Modifies ParseResult's line offsets to be 1-indexed (#867) ([d136b60e0](https://github.com/luau-lang/lute/commit/d136b60e0), 2026-03-10) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260310 · 2026-03-09 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260310)

- Nothing · Freezes parsed AST nodes to be immutable (#839) ([e8cc449b6](https://github.com/luau-lang/lute/commit/e8cc449b6), 2026-03-09) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260307 · 2026-03-06 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260307)

- Nothing · Embeds `lute` modules so that we can surface the typedefinition files for typechecking. (#859) ([1089c21f1](https://github.com/luau-lang/lute/commit/1089c21f1), 2026-03-06) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260306 · 2026-03-05 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260306)

- Nothing · Refactors luthier - this should abstract away the hashing logic (#856) ([0c4310e70](https://github.com/luau-lang/lute/commit/0c4310e70), 2026-03-05) · Lute's own build and CI.
- Nothing · Update Lute to 0.1.0-nightly.20260220 (#838) ([f2032d573](https://github.com/luau-lang/lute/commit/f2032d573), 2026-03-05) · Lute's own version bump.
- Nothing · lute/luau: make `span`s into an ordinary frozen table (#854) ([35e12a73f](https://github.com/luau-lang/lute/commit/35e12a73f), 2026-03-05) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Update Luau to 0.710 (#851) ([574b5c58a](https://github.com/luau-lang/lute/commit/574b5c58a), 2026-03-05) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Fixes fs.open not creating a file when opening said file in 'w' mode. (#855) ([cc98e3bc2](https://github.com/luau-lang/lute/commit/cc98e3bc2), 2026-03-05) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · chore: configure Auto Assign Github bot to assign PR authors as "assignees" (#842) ([adff4658f](https://github.com/luau-lang/lute/commit/adff4658f), 2026-03-04) · Lute's own work.

### 0.1.0-nightly.20260303 · 2026-03-02 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260303)

- Nothing · Adds empty if block lint rule (#835) ([baf8d2702](https://github.com/luau-lang/lute/commit/baf8d2702), 2026-03-02) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260228 · 2026-02-27 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260228)

- Nothing · Fix some @std/fs typechecking errors (#849) ([9e25dc23a](https://github.com/luau-lang/lute/commit/9e25dc23a), 2026-02-27) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260227 · 2026-02-26 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260227)

- Nothing · Fix Failing Tests (#850) ([a6b90ff0e](https://github.com/luau-lang/lute/commit/a6b90ff0e), 2026-02-26) · Lute's own tests.
- Nothing · Add basic docs on lute lint's configuration system (#843) ([22d808bb4](https://github.com/luau-lang/lute/commit/22d808bb4), 2026-02-26) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Support Loading Local Rules from Lint Config (#822) ([ef4fbc493](https://github.com/luau-lang/lute/commit/ef4fbc493), 2026-02-26) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Implement comparison operators for instants. (#847) ([8a4a73b99](https://github.com/luau-lang/lute/commit/8a4a73b99), 2026-02-26) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Move crypto `runtime` tests into `lute` (#848) ([540be0cb3](https://github.com/luau-lang/lute/commit/540be0cb3), 2026-02-26) · Lute's own tests.
- Nothing · Updates unused_variable lint rule to allow configuring write-only APIs (#834) ([ece8ccecf](https://github.com/luau-lang/lute/commit/ece8ccecf), 2026-02-26) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260225 · 2026-02-24 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260225)

- Nothing · Write `.luaurc` to generated typedefs folder (#844) ([d3ab7a818](https://github.com/luau-lang/lute/commit/d3ab7a818), 2026-02-24) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260224 · 2026-02-23 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260224)

- Nothing · typing: rewrite `deque` to indicate it has a metatable (#840) ([ada5bd2a1](https://github.com/luau-lang/lute/commit/ada5bd2a1), 2026-02-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · typing: various random fixes / comment rewrites (#841) ([4ecb0b2f8](https://github.com/luau-lang/lute/commit/4ecb0b2f8), 2026-02-23) · Lute's own work.

### 0.1.0-nightly.20260221 · 2026-02-20 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260221)

- Nothing · Adds a snapshot testing framework for lute test (#833) ([ed6e07597](https://github.com/luau-lang/lute/commit/ed6e07597), 2026-02-20) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · Updates AST nodes to only have read props (#837) ([36bd95fc9](https://github.com/luau-lang/lute/commit/36bd95fc9), 2026-02-20) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Lute Lint: ensure `rootLocation` is always absolute (#836) ([9defcd034](https://github.com/luau-lang/lute/commit/9defcd034), 2026-02-20) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260220 · 2026-02-19 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260220)

- Nothing · Cleans up some Luau AST types (#826) ([a0e2e926f](https://github.com/luau-lang/lute/commit/a0e2e926f), 2026-02-19) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Separates internal lint types into another file (#832) ([1d89775ee](https://github.com/luau-lang/lute/commit/1d89775ee), 2026-02-19) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fix various Luau type errors and update Lute's workspace to enable all flags (#829) ([214d09b98](https://github.com/luau-lang/lute/commit/214d09b98), 2026-02-19) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260219 · 2026-02-19 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260219)

- Nothing · Add support custom rules and config in lint test helper (#831) ([4fad1905d](https://github.com/luau-lang/lute/commit/4fad1905d), 2026-02-18) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Don't Error when Loading Invalid Lint Rule (#827) ([28c16a86c](https://github.com/luau-lang/lute/commit/28c16a86c), 2026-02-18) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Support custom rule severity in lint config (#823) ([7835f9890](https://github.com/luau-lang/lute/commit/7835f9890), 2026-02-17) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260218 · 2026-02-17 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260218)

- Nothing · support turning rules off via lint config (#824) ([7a70d830d](https://github.com/luau-lang/lute/commit/7a70d830d), 2026-02-17) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fixes bug when serializing nested `MetatableType` (#825) ([c9efa80b7](https://github.com/luau-lang/lute/commit/c9efa80b7), 2026-02-17) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Adds unnecessary tag to unused variable lint rule violations (#819) ([edf8eda64](https://github.com/luau-lang/lute/commit/edf8eda64), 2026-02-17) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Update Lute to 0.1.0-nightly.20260213 (#821) ([f5b0f8e42](https://github.com/luau-lang/lute/commit/f5b0f8e42), 2026-02-17) · Lute's own version bump.
- Nothing · Adds a no-default-lints option to lute lint (#820) ([394a2118c](https://github.com/luau-lang/lute/commit/394a2118c), 2026-02-17) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260214 · 2026-02-13 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260214)

- Nothing · Lint Config: Support Passing `Context` thru to Rules (#808) ([8bb105835](https://github.com/luau-lang/lute/commit/8bb105835), 2026-02-13) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds duplicate keys lint rule (#818) ([1c69fb62d](https://github.com/luau-lang/lute/commit/1c69fb62d), 2026-02-13) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Improves fs.watch implementation by using deque (#811) ([97b8e2f81](https://github.com/luau-lang/lute/commit/97b8e2f81), 2026-02-13) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260213 · 2026-02-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260213)

- Nothing · Introduces an explicit Batteries VFS to handle requires from @std libraries and cli commands. (#813) ([c7d23fc3c](https://github.com/luau-lang/lute/commit/c7d23fc3c), 2026-02-12) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Refactors lint tests (#809) ([73d8e169e](https://github.com/luau-lang/lute/commit/73d8e169e), 2026-02-12) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds unused variable docs and links violations to it (#812) ([e8f783660](https://github.com/luau-lang/lute/commit/e8f783660), 2026-02-12) · Lute's own docs.
- Nothing · Updates serialization of MetatableType and ExternType with tests (#814) ([71edcc8bf](https://github.com/luau-lang/lute/commit/71edcc8bf), 2026-02-12) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260212 · 2026-02-11 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260212)

- Nothing · Fixes Windows absolute path parsing to support forward slashes after drive separator (#810) ([7f9871dfa](https://github.com/luau-lang/lute/commit/7f9871dfa), 2026-02-11) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Fixes a few typechecking errors in lute (#806) ([fe43d3d5f](https://github.com/luau-lang/lute/commit/fe43d3d5f), 2026-02-11) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Boilerplate for Lute Lint Configuration System + Support for Ignores (#784) ([c245f71ce](https://github.com/luau-lang/lute/commit/c245f71ce), 2026-02-11) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Uses batteries argparsing in lute test (#805) ([008656848](https://github.com/luau-lang/lute/commit/008656848), 2026-02-11) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · Extends AST serialization to support AstExprInstantiate (#801) ([fd0b4dd07](https://github.com/luau-lang/lute/commit/fd0b4dd07), 2026-02-11) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Adds targets to documented lint rules (#802) ([cbeda68d8](https://github.com/luau-lang/lute/commit/cbeda68d8), 2026-02-11) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds color reporting to `lute test` (#804) ([4fff7fd21](https://github.com/luau-lang/lute/commit/4fff7fd21), 2026-02-11) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · Updates serialization of TypePack, VariadicTypePack, GenericTypePack (#799) ([21a89fe53](https://github.com/luau-lang/lute/commit/21a89fe53), 2026-02-10) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Define `LUTE_ASSERT` and `LUTE_UNREACHABLE` in Lute.Common library (#803) ([56bf72d89](https://github.com/luau-lang/lute/commit/56bf72d89), 2026-02-10) · Lute's own tests.
- Nothing · Net library: fix undefined behavior from calling `writeFunction` with wrong expected parameter type (#800) ([bf407e125](https://github.com/luau-lang/lute/commit/bf407e125), 2026-02-10) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260211 · 2026-02-10 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260211)

- Nothing · Fixes bootstrap builds failing due to not creating an empty batteries file (#798) ([06ef228aa](https://github.com/luau-lang/lute/commit/06ef228aa), 2026-02-10) · Lute's own build and CI.
- Nothing · Separate ignore and glob parsing into isolated module (#796) ([af58f26b6](https://github.com/luau-lang/lute/commit/af58f26b6), 2026-02-10) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Bundles the batteries utilities for use by lute cli commands (#792) ([bb9a62abe](https://github.com/luau-lang/lute/commit/bb9a62abe), 2026-02-10) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Updates lute lint to not parse outputs of fs walker (#794) ([fd2715122](https://github.com/luau-lang/lute/commit/fd2715122), 2026-02-10) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Remove `lute helloworld` (#797) ([d62387d19](https://github.com/luau-lang/lute/commit/d62387d19), 2026-02-10) · Lute's own work.
- Nothing · Adds a lint rule for unused locals (#786) ([846e92edf](https://github.com/luau-lang/lute/commit/846e92edf), 2026-02-10) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260210 · 2026-02-09 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260210)

- Nothing · lute check doesn't need to check parser test examples (#795) ([ac7e7fb9a](https://github.com/luau-lang/lute/commit/ac7e7fb9a), 2026-02-09) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Adds handling cyclic type references in `TypeSerializer` + tests (#787) ([b8f00e1a4](https://github.com/luau-lang/lute/commit/b8f00e1a4), 2026-02-09) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260209 · 2026-02-09 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260209)

- Nothing · Infra: fix bootstrap builds not using bootstrapped Lute (#793) ([7e9a8ccda](https://github.com/luau-lang/lute/commit/7e9a8ccda), 2026-02-09) · Lute's own build and CI.
- Nothing · Try to fix `ubuntu-22.04-arm` release by bootstrapping builds (#791) ([146a5db49](https://github.com/luau-lang/lute/commit/146a5db49), 2026-02-09) · Lute's own build and CI.
- Nothing · Update Luau to 0.708 (#788) ([d2cbbaed8](https://github.com/luau-lang/lute/commit/d2cbbaed8), 2026-02-08) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to 0.1.0-nightly.20260205 (#789) ([64c44a875](https://github.com/luau-lang/lute/commit/64c44a875), 2026-02-08) · Lute's own version bump.
- Nothing · Fixes std/path metatable type errors (#785) ([4c0f2dbe1](https://github.com/luau-lang/lute/commit/4c0f2dbe1), 2026-02-05) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260205 · 2026-02-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260205)

- Nothing · Update Lute to 0.1.0-nightly.20260130 (#775) ([6d3b9960e](https://github.com/luau-lang/lute/commit/6d3b9960e), 2026-02-03) · Lute's own version bump.
- Nothing · Update Luau to 0.707 (#774) ([df96f331d](https://github.com/luau-lang/lute/commit/df96f331d), 2026-02-03) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Adds tests to TypeSerializer pt 1 (#778) ([9561ac408](https://github.com/luau-lang/lute/commit/9561ac408), 2026-02-03) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260204 · 2026-02-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260204)

- Nothing · Removes unused step from release CI (#782) ([acf35e970](https://github.com/luau-lang/lute/commit/acf35e970), 2026-02-03) · Lute's own build and CI.
- Nothing · Ensures that the lute runtime initializes it's own event loop (#781) ([bf9740c3a](https://github.com/luau-lang/lute/commit/bf9740c3a), 2026-02-03) · Lute's own runtime.
- Nothing · Cleans up `TypeSerialize` (#780) ([8ad3cc522](https://github.com/luau-lang/lute/commit/8ad3cc522), 2026-02-03) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Adds suggested fixes for divide by zero lint rule (#779) ([076ac50c5](https://github.com/luau-lang/lute/commit/076ac50c5), 2026-02-02) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260131 · 2026-01-30 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260131)

- Nothing · Adds `TypeSerializer` and updates `luau.typeofmodule` to return a `TypePack` of `Type`s (#769) ([5ace6e7ce](https://github.com/luau-lang/lute/commit/5ace6e7ce), 2026-01-30) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260130 · 2026-01-29 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260130)

- Nothing · Infra: store Slack channel ID as secret (#772) ([e44b73521](https://github.com/luau-lang/lute/commit/e44b73521), 2026-01-29) · Lute's own build and CI.
- Nothing · Testing: fix bootstrap builds on primary (#771) ([4bab870b0](https://github.com/luau-lang/lute/commit/4bab870b0), 2026-01-29) · Lute's own build and CI.
- Nothing · Testing: break bootstrap builds on `primary` (#770) ([35c3a7aa3](https://github.com/luau-lang/lute/commit/35c3a7aa3), 2026-01-29) · Lute's own build and CI.
- Nothing · CI improvements: no unnecessary bootstrapping and Slack bot integration (#768) ([5671753c3](https://github.com/luau-lang/lute/commit/5671753c3), 2026-01-29) · Lute's own build and CI.
- Nothing · Updates `AstStatDo` to have an `AstStatBlock` as its body (#766) ([22aa4b6d6](https://github.com/luau-lang/lute/commit/22aa4b6d6), 2026-01-29) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260129 · 2026-01-28 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260129)

- Nothing · Removes the `AstFunctionBody` type (#765) ([889c9546b](https://github.com/luau-lang/lute/commit/889c9546b), 2026-01-28) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Fix bug preventing `lute pkg run` from detecting files with `require-by-string` semantics (#764) ([046e9544c](https://github.com/luau-lang/lute/commit/046e9544c), 2026-01-28) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Adds documentation for default lint rules (#760) ([3afcabebc](https://github.com/luau-lang/lute/commit/3afcabebc), 2026-01-28) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Loom: Rename `loom` folder to `loom-core` (#762) ([f88aa0483](https://github.com/luau-lang/lute/commit/f88aa0483), 2026-01-27) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Update Luau to 0.706 (#756) ([f8383b29d](https://github.com/luau-lang/lute/commit/f8383b29d), 2026-01-27) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Makes the tools/check.luau script deterministic (#763) ([d20c8ec5e](https://github.com/luau-lang/lute/commit/d20c8ec5e), 2026-01-27) · Lute's own work.

### 0.1.0-nightly.20260128 · 2026-01-27 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260128)

- Nothing · Update Lute to 0.1.0-nightly.20260123 (#757) ([97692a5da](https://github.com/luau-lang/lute/commit/97692a5da), 2026-01-27) · Lute's own version bump.
- Nothing · Adds dev readme to docs (#759) ([79f6dfe03](https://github.com/luau-lang/lute/commit/79f6dfe03), 2026-01-27) · Lute's own docs.

### 0.1.0-nightly.20260124 · 2026-01-23 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260124)

- **Opens** · Adds a profiler to `lute run` (#746) ([e1b8fcb8b](https://github.com/luau-lang/lute/commit/e1b8fcb8b), 2026-01-23) · Profiles and coverage off Roblox (pains 28, 39); briefs "Tests off Roblox" and "Profile labels".
- Nothing · Adds a CI job that prevents us from adding new type errors to the lute repo. (#751) ([3c1156874](https://github.com/luau-lang/lute/commit/3c1156874), 2026-01-23) · Lute's own build and CI.
- Nothing · Embed and expose the package manager prototype under `lute pkg install` and `lute pkg run` (#715) ([4cd8fca45](https://github.com/luau-lang/lute/commit/4cd8fca45), 2026-01-23) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Support `target` in lint diagnostics (#752) ([19805ad73](https://github.com/luau-lang/lute/commit/19805ad73), 2026-01-23) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fixes excessive spinning of the runtime when there is no work to do (#755) ([5d57b69a3](https://github.com/luau-lang/lute/commit/5d57b69a3), 2026-01-23) · Lute's own runtime.
- Nothing · Fix `lute compile` fails to detect a luaurc when the entry point is not in the same directory as the luaurc (#753) ([799bad3d5](https://github.com/luau-lang/lute/commit/799bad3d5), 2026-01-22) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds module path specification to `lute doc` CLI (#754) ([d9c20cbb6](https://github.com/luau-lang/lute/commit/d9c20cbb6), 2026-01-22) · Lute's own docs.

### 0.1.0-nightly.20260123 · 2026-01-22 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260123)

- Nothing · Group tableext methods pertaining to arrays and dicts (#700) ([26ebb02b5](https://github.com/luau-lang/lute/commit/26ebb02b5), 2026-01-22) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds initial `lute doc` CLI (#748) ([da6fa502d](https://github.com/luau-lang/lute/commit/da6fa502d), 2026-01-22) · Lute's own docs.
- Nothing · Ensures `fs.exists`, `fs.link`, `fs.symlink`, `fs.copy` are all asynchronous (#745) ([f41409930](https://github.com/luau-lang/lute/commit/f41409930), 2026-01-22) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Change `std.path.types.pathlike` to be the union of POSIX and Win32 path-like types (#749) ([6f627987c](https://github.com/luau-lang/lute/commit/6f627987c), 2026-01-21) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Refactors `fileutils` into Lute.Common (#750) ([16caf0569](https://github.com/luau-lang/lute/commit/16caf0569), 2026-01-21) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260122 · 2026-01-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260122)

- Nothing · Updates `fs.mkdir` to no longer support setting permissions (#737) ([1660a6177](https://github.com/luau-lang/lute/commit/1660a6177), 2026-01-21) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Add executable bit to release binaries (#747) ([5155a5b46](https://github.com/luau-lang/lute/commit/5155a5b46), 2026-01-21) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260121 · 2026-01-20 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260121)

- Nothing · Lute Lint: Ensure `suggestedfix` is included in lsp diagnostic (#742) ([1145bea89](https://github.com/luau-lang/lute/commit/1145bea89), 2026-01-20) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Fixes a crash in listdir (#744) ([0a54699e2](https://github.com/luau-lang/lute/commit/0a54699e2), 2026-01-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Ensures `fs.rmdir` is asynchronous (#743) ([3cfa63fd1](https://github.com/luau-lang/lute/commit/3cfa63fd1), 2026-01-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Ensures `fs.stat` and `fs.type` are asynchronous (#741) ([0f59bf921](https://github.com/luau-lang/lute/commit/0f59bf921), 2026-01-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update Lute to 0.1.0-nightly.20260116 (#739) ([52e037727](https://github.com/luau-lang/lute/commit/52e037727), 2026-01-20) · Lute's own version bump.
- Nothing · Update Luau to 0.705 (#738) ([4f79486cc](https://github.com/luau-lang/lute/commit/4f79486cc), 2026-01-20) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### 0.1.0-nightly.20260117 · 2026-01-16 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260117)

- Nothing · Edits lint and transform docs (#735) ([f22a0e8be](https://github.com/luau-lang/lute/commit/f22a0e8be), 2026-01-16) · Lute's linter; Anvil checks Anvil before it writes Luau.
- **Opens** · Brings in profiler and codecoverage from Luau (#730) ([40508262c](https://github.com/luau-lang/lute/commit/40508262c), 2026-01-16) · Profiles and coverage off Roblox (pains 28, 39); briefs "Tests off Roblox" and "Profile labels".
- Nothing · Updates lute documentation for the run, test, and compile cli commands (#734) ([b525e23a3](https://github.com/luau-lang/lute/commit/b525e23a3), 2026-01-16) · Lute's own docs.
- Nothing · Improve reference docs (#726) ([9c3d25a19](https://github.com/luau-lang/lute/commit/9c3d25a19), 2026-01-16) · Lute's own docs.
- Nothing · Add CLI docs (#725) ([398ef2547](https://github.com/luau-lang/lute/commit/398ef2547), 2026-01-16) · Lute's own docs.
- Nothing · Adds a lint rule for constant table comparison (#732) ([43eba8777](https://github.com/luau-lang/lute/commit/43eba8777), 2026-01-16) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds a readme to lute lint folder (#733) ([77ebef570](https://github.com/luau-lang/lute/commit/77ebef570), 2026-01-15) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260116 · 2026-01-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260116)

- Nothing · Ensures `fs.mkdir` is asynchronous (#731) ([012552626](https://github.com/luau-lang/lute/commit/012552626), 2026-01-15) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Ensures `fs.remove` is asynchronous (#729) ([3ad0e7191](https://github.com/luau-lang/lute/commit/3ad0e7191), 2026-01-14) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260115 · 2026-01-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260115)

- Nothing · Adds autofix support to `lute lint` (#723) ([923f0e89a](https://github.com/luau-lang/lute/commit/923f0e89a), 2026-01-14) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20260114 · 2026-01-13 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260114)

- Nothing · Adds a default lint rule for parenthesized conditions (#722) ([27ddf0a20](https://github.com/luau-lang/lute/commit/27ddf0a20), 2026-01-13) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds suggested fix as a lint violation field (#721) ([a15af3454](https://github.com/luau-lang/lute/commit/a15af3454), 2026-01-13) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds any and all (for array-like tables) to tableext (#720) ([f08bc5d6c](https://github.com/luau-lang/lute/commit/f08bc5d6c), 2026-01-13) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260113 · 2026-01-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260113)

- Nothing · Extends `lute lint` to support linting an input string (#719) ([2736876f0](https://github.com/luau-lang/lute/commit/2736876f0), 2026-01-12) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Ensure `ExprTableItem` nodes are serialized with `location` (#718) ([abebecc81](https://github.com/luau-lang/lute/commit/abebecc81), 2026-01-12) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fix `parseGlob` handling of `.` character (#716) ([8bcd1f7de](https://github.com/luau-lang/lute/commit/8bcd1f7de), 2026-01-12) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20260112 · 2026-01-10 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260112)

- Nothing · Update Lute to 0.1.0-nightly.20260109 (#714) ([972b0836e](https://github.com/luau-lang/lute/commit/972b0836e), 2026-01-10) · Lute's own version bump.

### 0.1.0-nightly.20260111 · 2026-01-10 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260111)

- Nothing · Update Luau to 0.704 (#713) ([a9ed8df52](https://github.com/luau-lang/lute/commit/a9ed8df52), 2026-01-10) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### 0.1.0-nightly.20260109 · 2026-01-08 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260109)

- Nothing · Lute check uses the new solver by default (#711) ([102c38850](https://github.com/luau-lang/lute/commit/102c38850), 2026-01-08) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20260107 · 2026-01-06 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260107)

- Nothing · Improves lute runtime performance when scheduling many threads (#706) ([a1794874e](https://github.com/luau-lang/lute/commit/a1794874e), 2026-01-06) · Lute's own runtime.
- Nothing · Add `tableext.toset` (#699) ([157a116f7](https://github.com/luau-lang/lute/commit/157a116f7), 2026-01-05) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20260106 · 2026-01-05 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260106)

- Nothing · Runs `lute test` as part of CI (#705) ([79e311022](https://github.com/luau-lang/lute/commit/79e311022), 2026-01-05) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.

### 0.1.0-nightly.20260104 · 2026-01-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20260104)

- Nothing · Update Lute to 0.1.0-nightly.20251220 (#688) ([49760c9c6](https://github.com/luau-lang/lute/commit/49760c9c6), 2026-01-03) · Lute's own version bump.

### 0.1.0-nightly.20251220 · 2025-12-19 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251220)

- Nothing · Hierarchical run command discovery (#695) ([2326c7f29](https://github.com/luau-lang/lute/commit/2326c7f29), 2025-12-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251217 · 2025-12-16 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251217)

- Nothing · Enables the `@lute` libraries in spawned VMs by implementing a new `LuteVfs` (#696) ([fc19ad0b2](https://github.com/luau-lang/lute/commit/fc19ad0b2), 2025-12-16) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251216 · 2025-12-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251216)

- Nothing · Make `@std` and `@lute` aliases nonoverridable (#694) ([6a8e5f0de](https://github.com/luau-lang/lute/commit/6a8e5f0de), 2025-12-15) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Update Luau to 0.703 (#687) ([68dd5bd81](https://github.com/luau-lang/lute/commit/68dd5bd81), 2025-12-15) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Remove `net.serve` API from `@std` (#693) ([cde4c7cce](https://github.com/luau-lang/lute/commit/cde4c7cce), 2025-12-15) · Lute's network library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251213 · 2025-12-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251213)

- Nothing · Option for print line numbers in prettydiff (#659) ([dc79710df](https://github.com/luau-lang/lute/commit/dc79710df), 2025-12-12) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Enable UBSan in CI (#441) ([29551114d](https://github.com/luau-lang/lute/commit/29551114d), 2025-12-12) · Lute's own build and CI.
- Nothing · Fixes JSON string deserialization (#686) ([be77b2e76](https://github.com/luau-lang/lute/commit/be77b2e76), 2025-12-12) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Updates lute lint to return an error code if any lint violations are found (#682) ([3c3a61f30](https://github.com/luau-lang/lute/commit/3c3a61f30), 2025-12-12) · Lute's linter; Anvil checks Anvil before it writes Luau.

### test-release-2 · 2025-12-12 · [tag](https://github.com/luau-lang/lute/tree/test-release-2)

- No new change.

### test-release · 2025-12-12 · [tag](https://github.com/luau-lang/lute/tree/test-release)

- Nothing · Disables bootstrapping in CI on macOS (#683) ([13501bb08](https://github.com/luau-lang/lute/commit/13501bb08), 2025-12-11) · Lute's own build and CI.
- Nothing · Supports parsing Luau-syntax lock files in `lute pkgrun <file>` (#678) ([139e48374](https://github.com/luau-lang/lute/commit/139e48374), 2025-12-11) · Lute's packages; step 10 weighs them with Wally and pesde.

### 0.1.0-nightly.20251212 · 2025-12-11 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251212)

- Nothing · Adds CI jobs which call luthier with a bootstrapped lute (#680) ([3e7b585d4](https://github.com/luau-lang/lute/commit/3e7b585d4), 2025-12-11) · Lute's own build and CI.
- Nothing · Extends `lute setup` to generate `@lint` alias (#679) ([79cd65369](https://github.com/luau-lang/lute/commit/79cd65369), 2025-12-11) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Exposes `net.serve` through `@std/net` and adds its missing return type (#676) ([f005d8841](https://github.com/luau-lang/lute/commit/f005d8841), 2025-12-11) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Adds test for std/json object() and asobject() (#675) ([bdf062d8d](https://github.com/luau-lang/lute/commit/bdf062d8d), 2025-12-11) · Lute's own tests.
- Nothing · @std/test Tech Debt: Refactor how we provide debug information via assertions + make runtime error detection less brittle (#651) ([7bb6cdd55](https://github.com/luau-lang/lute/commit/7bb6cdd55), 2025-12-11) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Ensures that Lute will not block other runtime threads during basic file system operations (open, close, read, write) (#661) ([5e354a471](https://github.com/luau-lang/lute/commit/5e354a471), 2025-12-10) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251211 · 2025-12-10 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251211)

- Nothing · Fixes JSON string serialization and deserialization and adds tests (#674) ([b8a337b19](https://github.com/luau-lang/lute/commit/b8a337b19), 2025-12-10) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fixes issues with gitignore parsing in commands lib (#654) ([5efe8279b](https://github.com/luau-lang/lute/commit/5efe8279b), 2025-12-10) · Lute's own build and CI.
- Nothing · Creates a new `@std/net` library with the `request` API exposed (#672) ([be632d945](https://github.com/luau-lang/lute/commit/be632d945), 2025-12-10) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Implements `lute pkgrun <file>`: a subcommand that runs Lute with package awareness (#657) ([180d2b41d](https://github.com/luau-lang/lute/commit/180d2b41d), 2025-12-10) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Add JSON object and structure tests and small fixes (#673) ([8124bed76](https://github.com/luau-lang/lute/commit/8124bed76), 2025-12-10) · Lute's own tests.
- Nothing · Fixes JSON array deserialization and adds tests (#671) ([278743203](https://github.com/luau-lang/lute/commit/278743203), 2025-12-10) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fixes JSON number deserialization and adds a test suite (#670) ([d0192078e](https://github.com/luau-lang/lute/commit/d0192078e), 2025-12-10) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Sets `lute` to enable all `Luau*` flags by default (#669) ([389c3f402](https://github.com/luau-lang/lute/commit/389c3f402), 2025-12-09) · Lute's own work.
- Nothing · CLI refactor: move out require setup code into separate source files (#668) ([c9b66014a](https://github.com/luau-lang/lute/commit/c9b66014a), 2025-12-09) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20251210 · 2025-12-09 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251210)

- Nothing · Cleans up method names in the syntax visitor library (#666) ([47e16e6cf](https://github.com/luau-lang/lute/commit/47e16e6cf), 2025-12-09) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Comment out print statements in `compile_command_e2e` unit test (#667) ([2b711dd14](https://github.com/luau-lang/lute/commit/2b711dd14), 2025-12-09) · Lute's own tests.
- Nothing · Cleans up the std path library and adds `path.relative` (#658) ([4defe3c75](https://github.com/luau-lang/lute/commit/4defe3c75), 2025-12-09) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Surfaces some require errors in `lute run` (#660) ([eef10e92d](https://github.com/luau-lang/lute/commit/eef10e92d), 2025-12-09) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Implements flag arguments to specify test case and test suite to run for `lute test` (#558) ([3589bf434](https://github.com/luau-lang/lute/commit/3589bf434), 2025-12-09) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · adds timeout for `run-lutecli-luau-tests` workflow in CI (#665) ([0c0d643ff](https://github.com/luau-lang/lute/commit/0c0d643ff), 2025-12-09) · Lute's own build and CI.
- Nothing · Ensures that do blocks are seralized (#662) ([6730315ed](https://github.com/luau-lang/lute/commit/6730315ed), 2025-12-09) · Lute's own work.
- Nothing · Adds a global ignore directive to `lute lint` (#664) ([2e2a2812d](https://github.com/luau-lang/lute/commit/2e2a2812d), 2025-12-09) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Adds support for luaurc files in executables from `lute compile` (#626) ([a65a47875](https://github.com/luau-lang/lute/commit/a65a47875), 2025-12-09) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Updates CI to automatically generate release notes (#663) ([e4df9d866](https://github.com/luau-lang/lute/commit/e4df9d866), 2025-12-09) · Lute's own build and CI.

### 0.1.0-nightly.20251209 · 2025-12-08 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251209)

- Nothing · Update Lute to 0.1.0-nightly.20251205 (#655) ([8fa3cc2aa](https://github.com/luau-lang/lute/commit/8fa3cc2aa), 2025-12-08) · Lute's own version bump.
- Nothing · Battery for Text Diffing (#620) ([081f421a9](https://github.com/luau-lang/lute/commit/081f421a9), 2025-12-08) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251207 · 2025-12-05 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251207)

- Nothing · Update Luau to 0.702 (#645) ([365a86d91](https://github.com/luau-lang/lute/commit/365a86d91), 2025-12-05) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · tidy: Split the tests in `test.test.luau` into two different test suites (#656) ([ccf62ed4d](https://github.com/luau-lang/lute/commit/ccf62ed4d), 2025-12-05) · Lute's own tests.

### 0.1.0-nightly.20251206 · 2025-12-05 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251206)

- Nothing · Lute.Require: delete all "fake root" logic and replace with new `to_alias_fallback` Luau.Require API (#647) ([32045b7ea](https://github.com/luau-lang/lute/commit/32045b7ea), 2025-12-05) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Update Lute to 0.1.0-nightly.20251204 (#646) ([e14bfb80f](https://github.com/luau-lang/lute/commit/e14bfb80f), 2025-12-05) · Lute's own version bump.
- Nothing · Support negative numbers in the json std lib (#649) ([c76f1af9e](https://github.com/luau-lang/lute/commit/c76f1af9e), 2025-12-05) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251205 · 2025-12-04 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251205)

- Nothing · lute lint: add report directive (#637) ([bf1faee68](https://github.com/luau-lang/lute/commit/bf1faee68), 2025-12-04) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · fix: fs.watch test (#640) ([13522a686](https://github.com/luau-lang/lute/commit/13522a686), 2025-12-04) · Lute's own tests.
- Nothing · lute lint: respect gitignores (#644) ([a56da82aa](https://github.com/luau-lang/lute/commit/a56da82aa), 2025-12-04) · Lute's own build and CI.
- Nothing · lute lint: json output (#635) ([0a2fa0f47](https://github.com/luau-lang/lute/commit/0a2fa0f47), 2025-12-04) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Deque Battery (#636) ([b4e920849](https://github.com/luau-lang/lute/commit/b4e920849), 2025-12-03) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · lute lint: add verbosity option (#641) ([b6843725c](https://github.com/luau-lang/lute/commit/b6843725c), 2025-12-03) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20251204 · 2025-12-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251204)

- Nothing · lute lint: fix tab pretty printing (#638) ([2c8489603](https://github.com/luau-lang/lute/commit/2c8489603), 2025-12-03) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · lute lint: warning suppression comments (#627) ([89c09d307](https://github.com/luau-lang/lute/commit/89c09d307), 2025-12-03) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · feature: Lute test runs all the tests (#557) ([5b0676bdd](https://github.com/luau-lang/lute/commit/5b0676bdd), 2025-12-02) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · stdlib: re-implement `fs.watch` as an iterator (#616) ([b66569d5f](https://github.com/luau-lang/lute/commit/b66569d5f), 2025-12-02) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · fix: fix heap-use-after-free in `task.wait` (#633) ([29914634c](https://github.com/luau-lang/lute/commit/29914634c), 2025-12-02) · Lute's own runtime.

### 0.1.0-nightly.20251203 · 2025-12-02 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251203)

- Nothing · stdlib: assert tests + fixes (#632) ([4c5adb2b9](https://github.com/luau-lang/lute/commit/4c5adb2b9), 2025-12-02) · Lute's own tests.
- Nothing · Add a test for `luau.resolverequire` API (#631) ([24a30f85b](https://github.com/luau-lang/lute/commit/24a30f85b), 2025-12-02) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · tidy: Lute shouldn't pull in the filesystem header (#628) ([9e48899e8](https://github.com/luau-lang/lute/commit/9e48899e8), 2025-12-02) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Add `resolverequire` API to standard library with filepath semantics (#630) ([a81d354a6](https://github.com/luau-lang/lute/commit/a81d354a6), 2025-12-02) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Infra: opt out of concurrency grouping for CI running on the `primary` branch (#629) ([0a85afb03](https://github.com/luau-lang/lute/commit/0a85afb03), 2025-12-02) · Lute's own build and CI.

### 0.1.0-nightly.20251202 · 2025-12-01 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251202)

- Nothing · Update Lute to 0.1.0-nightly.20251127 (#622) ([ae14f3f59](https://github.com/luau-lang/lute/commit/ae14f3f59), 2025-12-01) · Lute's own version bump.
- Nothing · lute lint: default lint rules (#624) ([637f247f3](https://github.com/luau-lang/lute/commit/637f247f3), 2025-12-01) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · add transform and lint options to lute --help (#625) ([c5cd64021](https://github.com/luau-lang/lute/commit/c5cd64021), 2025-12-01) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · stdlib: Some fixups to assert functions (#623) ([537a042c0](https://github.com/luau-lang/lute/commit/537a042c0), 2025-12-01) · Lute's own tests.

### 0.1.0-nightly.20251127 · 2025-11-26 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251127)

- Nothing · add assert.strcontains (#619) ([32d689e42](https://github.com/luau-lang/lute/commit/32d689e42), 2025-11-26) · Lute's own tests.

### 0.1.0-nightly.20251126 · 2025-11-25 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251126)

- Nothing · lute lint: Support multiple lintee files (#617) ([802532bcb](https://github.com/luau-lang/lute/commit/802532bcb), 2025-11-25) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · lute lint: gracefully handle rules that error (#618) ([1a77294c8](https://github.com/luau-lang/lute/commit/1a77294c8), 2025-11-25) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · Update Lute to 0.1.0-nightly.20251121 (#613) ([e97e76f74](https://github.com/luau-lang/lute/commit/e97e76f74), 2025-11-25) · Lute's own version bump.
- Nothing · Update Luau to 0.701 (#612) ([010c26049](https://github.com/luau-lang/lute/commit/010c26049), 2025-11-25) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Add optional `msg` param to asserts (#614) ([4cca9b84c](https://github.com/luau-lang/lute/commit/4cca9b84c), 2025-11-25) · Lute's own tests.
- Nothing · lute lint: support multiple lint rules (#615) ([03b635c34](https://github.com/luau-lang/lute/commit/03b635c34), 2025-11-25) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20251125 · 2025-11-24 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251125)

- Nothing · refactor: split process.run and process.shell into separate functions (#609) ([40e09cf63](https://github.com/luau-lang/lute/commit/40e09cf63), 2025-11-24) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · transform: Add output directory optional argument (#610) ([efd3d9851](https://github.com/luau-lang/lute/commit/efd3d9851), 2025-11-24) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20251121 · 2025-11-20 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251121)

- Nothing · feature: add location field to Luau AST types (#608) ([26b8e251a](https://github.com/luau-lang/lute/commit/26b8e251a), 2025-11-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · stdlib: cleanup @std/fs (renaming/removing APIs) (#606) ([668b6c12b](https://github.com/luau-lang/lute/commit/668b6c12b), 2025-11-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · First version of lute lint (#597) ([dc6b1780b](https://github.com/luau-lang/lute/commit/dc6b1780b), 2025-11-20) · Lute's linter; Anvil checks Anvil before it writes Luau.
- Nothing · stdlib: luacase @std/luau (#605) ([3a25262d3](https://github.com/luau-lang/lute/commit/3a25262d3), 2025-11-20) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · actually report failing windows tests (#601) ([1f5dd8ff2](https://github.com/luau-lang/lute/commit/1f5dd8ff2), 2025-11-20) · Lute's own tests.
- Nothing · stdlib: update stringext funcs to hasprefix and hassuffix (#604) ([a849b5467](https://github.com/luau-lang/lute/commit/a849b5467), 2025-11-20) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · stdlib: update tableext by removing unnecessary funcs and types (#603) ([683df4e15](https://github.com/luau-lang/lute/commit/683df4e15), 2025-11-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · stdlib: remove vectorext (#602) ([0236055e4](https://github.com/luau-lang/lute/commit/0236055e4), 2025-11-20) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251120 · 2025-11-19 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251120)

- Nothing · lute/luau: implement a `span` userdata to replace serializing location and position as tables. (#595) ([eba310dc6](https://github.com/luau-lang/lute/commit/eba310dc6), 2025-11-18) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · docs: change sidebar naming from "definitions" to "lute" (#599) ([0becd2770](https://github.com/luau-lang/lute/commit/0becd2770), 2025-11-18) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · fix: correctly exclude test folder for docgen + require build-docs-site success in CI to merge (#598) ([9bec3e920](https://github.com/luau-lang/lute/commit/9bec3e920), 2025-11-18) · Lute's own build and CI.

### 0.1.0-nightly.20251119 · 2025-11-18 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251119)

- Nothing · fix: exclude `docs/test/` from doc gen and fix file naming (#596) ([ea169e749](https://github.com/luau-lang/lute/commit/ea169e749), 2025-11-18) · Lute's own docs.
- Nothing · std/syntax: `visitor.visit` should support table items (`luau.AstExprTableItem`) (#594) ([c1b25b440](https://github.com/luau-lang/lute/commit/c1b25b440), 2025-11-18) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · docs: support doc comments in lute doc gen (#589) ([d2179be99](https://github.com/luau-lang/lute/commit/d2179be99), 2025-11-18) · Lute's own docs.
- Nothing · std/tableext: implement `combine`, `foreach`, and `keys` (#584) ([946a6912a](https://github.com/luau-lang/lute/commit/946a6912a), 2025-11-17) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251118 · 2025-11-17 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251118)

- Nothing · stdlib: query:findall and query:flatmap (#591) ([b21795467](https://github.com/luau-lang/lute/commit/b21795467), 2025-11-17) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · stdlib: Fix Lute test assertions (#592) ([fe2f923b7](https://github.com/luau-lang/lute/commit/fe2f923b7), 2025-11-17) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · crypto: add optional key argument for seal in definition files. (#590) ([31626ba31](https://github.com/luau-lang/lute/commit/31626ba31), 2025-11-17) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20251116 · 2025-11-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251116)

- Nothing · stdlib: fs.walk (#583) ([018efd96b](https://github.com/luau-lang/lute/commit/018efd96b), 2025-11-14) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251115 · 2025-11-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251115)

- Nothing · stdlib: luacase some ast node fields (#588) ([e6148d4ab](https://github.com/luau-lang/lute/commit/e6148d4ab), 2025-11-14) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update Lute to 0.1.0-nightly.20251114 (#587) ([4d3203d03](https://github.com/luau-lang/lute/commit/4d3203d03), 2025-11-14) · Lute's own version bump.
- Nothing · Update Luau to 0.700 (#586) ([e6dbdfce0](https://github.com/luau-lang/lute/commit/e6dbdfce0), 2025-11-14) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · stdlib: Printing AST replacements preserves trivia (#580) ([5ff55dc16](https://github.com/luau-lang/lute/commit/5ff55dc16), 2025-11-14) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20251114 · 2025-11-13 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251114)

- Nothing · bugfix: lute setup should destroy the typedefs folder (#574) ([9f576a208](https://github.com/luau-lang/lute/commit/9f576a208), 2025-11-13) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Support token selection in selectFromRoot (#577) ([22a162891](https://github.com/luau-lang/lute/commit/22a162891), 2025-11-13) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fix missed `Package::RequireVfs` renames from #339 (#578) ([d81aeba71](https://github.com/luau-lang/lute/commit/d81aeba71), 2025-11-13) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · bugfix: initialize status variable (#576) ([827638ead](https://github.com/luau-lang/lute/commit/827638ead), 2025-11-13) · Lute's own work.
- Nothing · bugfix: lute check supports ~ in luaurc paths (#573) ([caf674a9d](https://github.com/luau-lang/lute/commit/caf674a9d), 2025-11-12) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Support executing `require` in dynamically generated, library-aware virtual filesystems (#339) ([9cb35ed34](https://github.com/luau-lang/lute/commit/9cb35ed34), 2025-11-12) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251113 · 2025-11-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251113)

- Nothing · lute stdlib: Update createVisitor to take a default callback (#569) ([24491fbc7](https://github.com/luau-lang/lute/commit/24491fbc7), 2025-11-12) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · crypto: include the ability to separately generate a key before sealing (#571) ([fc347ac95](https://github.com/luau-lang/lute/commit/fc347ac95), 2025-11-12) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · stdlib: Update utils type annotations (#570) ([755d11be6](https://github.com/luau-lang/lute/commit/755d11be6), 2025-11-12) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · crypto: implement a secretbox interface for authenticated encryption (#552) ([bcb476914](https://github.com/luau-lang/lute/commit/bcb476914), 2025-11-12) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · bugfix: remaining failing windows tests (#560) ([d7ca1cce9](https://github.com/luau-lang/lute/commit/d7ca1cce9), 2025-11-12) · Lute's own tests.
- Nothing · lute std: Move AST-related functions and types from @std/luau to @std/syntax (#565) ([d2d3ede04](https://github.com/luau-lang/lute/commit/d2d3ede04), 2025-11-12) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · perf: base64 decoder with buffer-based LUT and stricter validation (#559) ([0eae84cc4](https://github.com/luau-lang/lute/commit/0eae84cc4), 2025-11-12) · Lute's own runtime.
- Nothing · bugfix: Use after free in fs.cpp's watch method (#568) ([ee1b79636](https://github.com/luau-lang/lute/commit/ee1b79636), 2025-11-11) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · site: link folder and page names together for api docs & fix nav (#567) ([98807faf9](https://github.com/luau-lang/lute/commit/98807faf9), 2025-11-11) · Lute's own docs.
- Nothing · stdlib: Reworking AST queries (#506) ([372b1daff](https://github.com/luau-lang/lute/commit/372b1daff), 2025-11-11) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · fix: fs.open mode should handle optional mode (#566) ([67acd8c0e](https://github.com/luau-lang/lute/commit/67acd8c0e), 2025-11-11) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251112 · 2025-11-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251112)

- Nothing · infra: install a batteries-only version of the .luaurc file for CI. (#564) ([7f5ccf789](https://github.com/luau-lang/lute/commit/7f5ccf789), 2025-11-11) · Lute's own build and CI.
- Nothing · lute parse: fix serialization of union type separators (#563) ([ba9338dee](https://github.com/luau-lang/lute/commit/ba9338dee), 2025-11-11) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · stdlib tests: add tests to stringext, tableext, vectorext (#562) ([a8485be8a](https://github.com/luau-lang/lute/commit/a8485be8a), 2025-11-11) · Lute's own tests.
- Nothing · API: luau.typeofmodule v1 (#531) ([7264d3599](https://github.com/luau-lang/lute/commit/7264d3599), 2025-11-11) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · lute transform: pass parsed ASTs to codemods (#556) ([0e0ccbfd4](https://github.com/luau-lang/lute/commit/0e0ccbfd4), 2025-11-11) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · bugfix: createdirectory creates the wrong path on windows machines (#555) ([be99217bf](https://github.com/luau-lang/lute/commit/be99217bf), 2025-11-10) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251111 · 2025-11-10 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251111)

- Nothing · bugfix: windows path api needs to be able to get the drive letter for a path (#554) ([00db049bd](https://github.com/luau-lang/lute/commit/00db049bd), 2025-11-10) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · cli: update tc.cpp to use Luau resolvers (#553) ([0ed842ecb](https://github.com/luau-lang/lute/commit/0ed842ecb), 2025-11-10) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · refactor: StaticRequireTracer should be reworked to use the resolveRequire api (#527) ([c0c887474](https://github.com/luau-lang/lute/commit/c0c887474), 2025-11-10) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · site: fix path in sidebar generation (#550) ([3bb5806ee](https://github.com/luau-lang/lute/commit/3bb5806ee), 2025-11-10) · Lute's own docs.
- Nothing · site: use vitepress-sidebar to generate sidebar (#549) ([8412e5c98](https://github.com/luau-lang/lute/commit/8412e5c98), 2025-11-10) · Lute's own docs.
- Nothing · Remove infinite loop test for .config.luau (#548) ([96461b78c](https://github.com/luau-lang/lute/commit/96461b78c), 2025-11-10) · Lute's own tests.
- Nothing · refactor: Suppress printing to stdout in test cases by logging to a reporter (#533) ([699b90941](https://github.com/luau-lang/lute/commit/699b90941), 2025-11-10) · Lute's linter; Anvil checks Anvil before it writes Luau.

### 0.1.0-nightly.20251109 · 2025-11-08 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251109)

- Nothing · Fetch out-of-date dependencies and force configure in Luthier for `build` and `run` subcommands (#545) ([f4cc6a21e](https://github.com/luau-lang/lute/commit/f4cc6a21e), 2025-11-08) · Lute's own build and CI.
- Nothing · Update Luau to 0.699 (#542) ([e2992c198](https://github.com/luau-lang/lute/commit/e2992c198), 2025-11-08) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Update Lute to 0.1.0-nightly.20251107 (#543) ([0f7e8a488](https://github.com/luau-lang/lute/commit/0f7e8a488), 2025-11-08) · Lute's own version bump.
- Nothing · Add clang-format rules to enforce include order rules (#544) ([60db8692d](https://github.com/luau-lang/lute/commit/60db8692d), 2025-11-07) · Lute's own build and CI.

### 0.1.0-nightly.20251108 · 2025-11-07 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251108)

- Nothing · Feature: Lute Config and Module Resolvers (#535) ([8f67b0483](https://github.com/luau-lang/lute/commit/8f67b0483), 2025-11-07) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Fix infinite recursion in ignore (#540) ([4f98891e9](https://github.com/luau-lang/lute/commit/4f98891e9), 2025-11-07) · Lute's own work.
- Nothing · refactor: luacase std test (#529) ([bc466b049](https://github.com/luau-lang/lute/commit/bc466b049), 2025-11-07) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · refactor: Split up std test (#528) ([41da77717](https://github.com/luau-lang/lute/commit/41da77717), 2025-11-07) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · cmake: Fix error when depending on lute due to module path misconfiguration (#539) ([fa61b06e2](https://github.com/luau-lang/lute/commit/fa61b06e2), 2025-11-07) · Lute's own build and CI.

### 0.1.0-nightly.20251107 · 2025-11-06 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251107)

- Nothing · docs: add build-docs-site to CI and fix (#538) ([576d564ef](https://github.com/luau-lang/lute/commit/576d564ef), 2025-11-06) · Lute's own build and CI.
- Nothing · fix: update paths in lute site doc gen (#537) ([6bb7ea3ec](https://github.com/luau-lang/lute/commit/6bb7ea3ec), 2025-11-06) · Lute's own docs.
- Nothing · feature: list all discovered tests (#505) ([3b2f2528c](https://github.com/luau-lang/lute/commit/3b2f2528c), 2025-11-06) · Lute's own tests.
- Nothing · docs: Add basic standard library docs to lute.luau.org (#534) ([10feb1b59](https://github.com/luau-lang/lute/commit/10feb1b59), 2025-11-06) · Lute's own docs.

### 0.1.0-nightly.20251106 · 2025-11-05 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251106)

- Nothing · Refactor: move std/time.duration into proper submodule (#532) ([f71012320](https://github.com/luau-lang/lute/commit/f71012320), 2025-11-05) · Lute's own build and CI.
- Nothing · refactor: stdlib string, table, task, vector file formats (#523) ([5b5d0b69a](https://github.com/luau-lang/lute/commit/5b5d0b69a), 2025-11-05) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · cli: fix the paths used in lute setup to correctly install definitions in the correct location (#530) ([25c102239](https://github.com/luau-lang/lute/commit/25c102239), 2025-11-05) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · feature: lute compile supports multiple files and static require tracing. (#515) ([f4a1ad2ba](https://github.com/luau-lang/lute/commit/f4a1ad2ba), 2025-11-05) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · stdlib: tweak error msg in tests with runtime errors (#525) ([9e301f6de](https://github.com/luau-lang/lute/commit/9e301f6de), 2025-11-05) · Lute's own tests.

### 0.1.0-nightly.20251105 · 2025-11-04 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251105)

- Nothing · refactor: misc. stdlib restyling for time, header comments for assert, json, luau, test, and examples (#524) ([5dd84e413](https://github.com/luau-lang/lute/commit/5dd84e413), 2025-11-04) · Lute's own docs.
- Nothing · refactor: stdlib fs, io, process, and system file formats (#521) ([b736b0541](https://github.com/luau-lang/lute/commit/b736b0541), 2025-11-04) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · refactor: stdlib/syntax file formats (#520) ([8d504a07f](https://github.com/luau-lang/lute/commit/8d504a07f), 2025-11-04) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · stdlib: lute test shouldn't point to xpcall for error msg (#518) ([d258dc94d](https://github.com/luau-lang/lute/commit/d258dc94d), 2025-11-03) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.

### 0.1.0-nightly.20251104 · 2025-11-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251104)

- Nothing · stdlib: add kinds to ast types (#510) ([5cedca01d](https://github.com/luau-lang/lute/commit/5cedca01d), 2025-11-03) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · refactor: Add some utilities for reading and writing Lute Executables in a more systematic fashion (#490) ([f5be7a668](https://github.com/luau-lang/lute/commit/f5be7a668), 2025-11-03) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add `luau.resolverequire` API (#496) ([f80716f92](https://github.com/luau-lang/lute/commit/f80716f92), 2025-11-03) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · bugfix: UAF in fs callbacks (#514) ([ad7a86127](https://github.com/luau-lang/lute/commit/ad7a86127), 2025-11-03) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251102 · 2025-10-31 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251102)

- Nothing · Support `.config.luau` files in Lute (#512) ([e11f8b0c0](https://github.com/luau-lang/lute/commit/e11f8b0c0), 2025-10-31) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251101 · 2025-10-31 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251101)

- Nothing · Update Lute to 0.1.0-nightly.20251031 (#508) ([c8632045b](https://github.com/luau-lang/lute/commit/c8632045b), 2025-10-31) · Lute's own version bump.
- Nothing · Update Luau to 0.698 (#507) ([ba9102319](https://github.com/luau-lang/lute/commit/ba9102319), 2025-10-31) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### 0.1.0-nightly.20251031 · 2025-10-30 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251031)

- Nothing · @std/fs: replace mkdir with createdirectory to handle pathlike objects and create intermediate directories (#491) ([293f25dd8](https://github.com/luau-lang/lute/commit/293f25dd8), 2025-10-30) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · stdlib: add `__tostring` to paths (#500) ([7a6d5f7a2](https://github.com/luau-lang/lute/commit/7a6d5f7a2), 2025-10-30) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · refactor: update test files to use `system.tmpdir` (#504) ([83e180748](https://github.com/luau-lang/lute/commit/83e180748), 2025-10-30) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · stdlib: expose test environment from test library (#503) ([1e67500bd](https://github.com/luau-lang/lute/commit/1e67500bd), 2025-10-30) · Lute's own tests.
- Nothing · Run clang-format on all .cpp/h files in `lute` directory (#502) ([0bc7f7c01](https://github.com/luau-lang/lute/commit/0bc7f7c01), 2025-10-30) · Lute's own build and CI.
- Nothing · Feature: Fetch all .spec.luau files / .test.luau files (#499) ([b8e3352b3](https://github.com/luau-lang/lute/commit/b8e3352b3), 2025-10-30) · Lute's own tests.
- Nothing · stdlib: add table.extend to the lute standard library (#501) ([0d9618441](https://github.com/luau-lang/lute/commit/0d9618441), 2025-10-30) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Feature: lute test subcommand (#498) ([760ea45da](https://github.com/luau-lang/lute/commit/760ea45da), 2025-10-30) · `lute test`, Lute's test runner; `anvil test` runs on Luau's own CLI and turns its lines into Anvil's.
- Nothing · refactor: rename exprifelse field names (#493) ([f42c262d8](https://github.com/luau-lang/lute/commit/f42c262d8), 2025-10-30) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20251030 · 2025-10-29 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251030)

- Nothing · refactor: stdlib/path/init.luau file to follow style of `definitions/` (#497) ([70e4df925](https://github.com/luau-lang/lute/commit/70e4df925), 2025-10-29) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · restructure std tests (#495) ([061c1a82a](https://github.com/luau-lang/lute/commit/061c1a82a), 2025-10-29) · Lute's own tests.
- Nothing · lute transform: add exhaustive match back (#494) ([f708ab37c](https://github.com/luau-lang/lute/commit/f708ab37c), 2025-10-29) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · refactor: add std tests folder and rename astSerializer to parser (#492) ([a22651ec7](https://github.com/luau-lang/lute/commit/a22651ec7), 2025-10-29) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20251029 · 2025-10-28 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251029)

- Nothing · feature: Introduce a multifile payload format for embedding into the lute binary (#484) ([311cd7e11](https://github.com/luau-lang/lute/commit/311cd7e11), 2025-10-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Use visitor pattern for exhaustivity in IO stream handling (#487) ([4a781d882](https://github.com/luau-lang/lute/commit/4a781d882), 2025-10-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Use `std::destroy_at` instead of manually invoking destructors (#489) ([ae9b5d873](https://github.com/luau-lang/lute/commit/ae9b5d873), 2025-10-28) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Lute transform can use stdlib loadbypath (#488) ([49707fefc](https://github.com/luau-lang/lute/commit/49707fefc), 2025-10-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · stdlib: loadbypath (#461) ([0ccff127b](https://github.com/luau-lang/lute/commit/0ccff127b), 2025-10-28) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Port codemod into lute (#454) ([e83a02624](https://github.com/luau-lang/lute/commit/e83a02624), 2025-10-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Change create-pull-request action to use luau-lang version (#486) ([e66c4c58b](https://github.com/luau-lang/lute/commit/e66c4c58b), 2025-10-28) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251028 · 2025-10-27 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251028)

- Nothing · stdlib: fix memory leak in luau.compile (#485) ([153d5f232](https://github.com/luau-lang/lute/commit/153d5f232), 2025-10-27) · Lute's own runtime.
- Nothing · Fix multiple runtime APIs that were incorrectly using `std::string::reserve` (#478) ([f27ec6fdb](https://github.com/luau-lang/lute/commit/f27ec6fdb), 2025-10-27) · Lute's own runtime.

### 0.1.0-nightly.20251025 · 2025-10-24 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251025)

- Nothing · Create workflow to update Luau and Lute weekly (#481) ([177e6bc5a](https://github.com/luau-lang/lute/commit/177e6bc5a), 2025-10-24) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Fix CI and pin foreman lute version (#480) ([232f989ed](https://github.com/luau-lang/lute/commit/232f989ed), 2025-10-24) · Lute's own build and CI.
- Nothing · stdlib: wrap tmpdir result in path (#473) ([fbbebdca1](https://github.com/luau-lang/lute/commit/fbbebdca1), 2025-10-24) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · infra: specify that tune files are TOML (#477) ([727f04c73](https://github.com/luau-lang/lute/commit/727f04c73), 2025-10-24) · Lute's own tests.
- Nothing · stdlib: path join shouldn't mutate argument objects (#475) ([b11dfdd87](https://github.com/luau-lang/lute/commit/b11dfdd87), 2025-10-24) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · feature: Implement a Static Require Tracer in order to bundle files correctly when bytecode compiling them. (#452) ([b6c90ba67](https://github.com/luau-lang/lute/commit/b6c90ba67), 2025-10-24) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · fix: clang-cl build (#474) ([225d10a9e](https://github.com/luau-lang/lute/commit/225d10a9e), 2025-10-24) · Lute's own build and CI.
- Nothing · infra: set LUTE_ROOT_DIR in CI to the checkout (#476) ([6cd4c996d](https://github.com/luau-lang/lute/commit/6cd4c996d), 2025-10-24) · Lute's own build and CI.

### 0.1.0-nightly.20251024 · 2025-10-23 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251024)

- Nothing · docs fix: use lute lib instead of std for `reference.luau` (#471) ([717977c33](https://github.com/luau-lang/lute/commit/717977c33), 2025-10-23) · Lute's own docs.
- Nothing · stdlib: add `std/fs` and `std/process` to handle file paths as luau `path` and `pathlike` types instead of `string` (#462) ([6ce00f143](https://github.com/luau-lang/lute/commit/6ce00f143), 2025-10-23) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · std/json: distinguish more explicitly between array and object (#468) ([abe1a07b5](https://github.com/luau-lang/lute/commit/abe1a07b5), 2025-10-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · feature: Create a Virtual File System implementation that can restore code from a bytecode bundle. (#450) ([2457656c6](https://github.com/luau-lang/lute/commit/2457656c6), 2025-10-23) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Change base URL in VitePress config (#470) ([d9b47a84f](https://github.com/luau-lang/lute/commit/d9b47a84f), 2025-10-23) · Lute's own docs.
- Nothing · Port AST serializer tests to new runner (#469) ([6b32999de](https://github.com/luau-lang/lute/commit/6b32999de), 2025-10-23) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Improve luau API usage by using `pushlstring` where size is known. (#467) ([e17579f80](https://github.com/luau-lang/lute/commit/e17579f80), 2025-10-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251023 · 2025-10-22 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251023)

- Nothing · runtime: implement `system.tmpdir` to provide access to the temporary files directory. (#466) ([68e696fad](https://github.com/luau-lang/lute/commit/68e696fad), 2025-10-22) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix race condition in release workflow (#464) ([2128b8070](https://github.com/luau-lang/lute/commit/2128b8070), 2025-10-21) · Lute's own build and CI.

### 0.1.0-nightly.20251022 · 2025-10-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251022)

- Nothing · docs: update docs site config to have latest definitions (#460) ([97f75988a](https://github.com/luau-lang/lute/commit/97f75988a), 2025-10-21) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · fix: rename `io.read()` in definitions (#459) ([bbae2db78](https://github.com/luau-lang/lute/commit/bbae2db78), 2025-10-21) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Refactor `lute setup` to write to luaurc, add std type defs (#447) ([1f0aa30d8](https://github.com/luau-lang/lute/commit/1f0aa30d8), 2025-10-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Move `getExecPath` logic to Lute.Process and clean up all uses of `argv[0]` in Lute.CLI (#458) ([e1520fce2](https://github.com/luau-lang/lute/commit/e1520fce2), 2025-10-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · fix: Fix typecheck errors in std library (#457) ([53411325b](https://github.com/luau-lang/lute/commit/53411325b), 2025-10-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Call `uv_setup_args` at `lute` and `lute-tests` entry points (#455) ([b60c005dd](https://github.com/luau-lang/lute/commit/b60c005dd), 2025-10-20) · Lute's own tests.

### 0.1.0-nightly.20251021 · 2025-10-20 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251021)

- Nothing · Update license year to include 2025 (#456) ([ce1c5f021](https://github.com/luau-lang/lute/commit/ce1c5f021), 2025-10-20) · Lute's own build and CI.
- Nothing · Feature: add support for user input in `@std/io` (#437) ([bf5d1d40c](https://github.com/luau-lang/lute/commit/bf5d1d40c), 2025-10-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Add a simple CONTRIBUTING.md file (#443) ([5e7322b07](https://github.com/luau-lang/lute/commit/5e7322b07), 2025-10-20) · Lute's own docs.
- Nothing · Add ``errors`` assertion (#444) ([1934ced2d](https://github.com/luau-lang/lute/commit/1934ced2d), 2025-10-20) · Lute's own tests.
- Nothing · Rename "Gated Commits" to "CI" (#453) ([93c35ac89](https://github.com/luau-lang/lute/commit/93c35ac89), 2025-10-20) · Lute's own build and CI.
- Nothing · feat: add `process.execpath` to get the current lute executable (#431) ([59b1beb10](https://github.com/luau-lang/lute/commit/59b1beb10), 2025-10-20) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · refactor: Modulepath takes std::function instead of a function pointer (#449) ([29d70016f](https://github.com/luau-lang/lute/commit/29d70016f), 2025-10-20) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20251020 · 2025-10-18 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251020)

- Nothing · Fix AstStatForIn type definition (#448) ([eeaa35ac2](https://github.com/luau-lang/lute/commit/eeaa35ac2), 2025-10-18) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Break bidirectional dependencies between Lute.Runtime and every runtime library (#442) ([5d95623a2](https://github.com/luau-lang/lute/commit/5d95623a2), 2025-10-18) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Fix 4 extra spaces on first level on json pretty serialize (#446) ([49f4be526](https://github.com/luau-lang/lute/commit/49f4be526), 2025-10-18) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fix new path lib incorrectly checking OS (#445) ([cb0af2952](https://github.com/luau-lang/lute/commit/cb0af2952), 2025-10-18) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251019 · 2025-10-17 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251019)

- Nothing · stdlib: filepath library (#427) ([8ca39638b](https://github.com/luau-lang/lute/commit/8ca39638b), 2025-10-17) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · [Infra] Enable AddressSanitizer in CI builds (#438) ([56ae06a5f](https://github.com/luau-lang/lute/commit/56ae06a5f), 2025-10-17) · Lute's own build and CI.
- Nothing · stdlib: Update the testing api with some more test lifecycle methods + testing assertions (#411) ([3d063d501](https://github.com/luau-lang/lute/commit/3d063d501), 2025-10-17) · Lute's own tests.
- Nothing · std: adopt underscore prefixes for internal data in std/time (#435) ([8079e8371](https://github.com/luau-lang/lute/commit/8079e8371), 2025-10-17) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Reserve stack space for creating thread refs in `getRefForThread` itself (#436) ([b564ea0fe](https://github.com/luau-lang/lute/commit/b564ea0fe), 2025-10-17) · Lute's own runtime.

### 0.1.0-nightly.20251017 · 2025-10-16 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251017)

- Nothing · fix: reserve stack slot for thread (#432) ([2cabbe677](https://github.com/luau-lang/lute/commit/2cabbe677), 2025-10-16) · Lute's own runtime.

### 0.1.0-nightly.20251016 · 2025-10-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251016)

- Nothing · luacase field names in lute's APIs (#430) ([a70354de1](https://github.com/luau-lang/lute/commit/a70354de1), 2025-10-15) · Lute's own work.
- Nothing · Replace unnecessary `reinterpret_cast`s with `static_cast`s (#429) ([3d84ba537](https://github.com/luau-lang/lute/commit/3d84ba537), 2025-10-15) · Lute's own work.
- Nothing · Add a typedef for process.exit() (#428) ([b299d8b75](https://github.com/luau-lang/lute/commit/b299d8b75), 2025-10-15) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · fix: cleanup/free filesystem requests and data (#425) ([7b4e269ba](https://github.com/luau-lang/lute/commit/7b4e269ba), 2025-10-15) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251015 · 2025-10-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251015)

- Nothing · refactor: split `cliruntimefixture` into .h and .cpp (#426) ([551c4e87b](https://github.com/luau-lang/lute/commit/551c4e87b), 2025-10-14) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · stdlib: add `system` and boolean environment checks (#416) ([491e05dc8](https://github.com/luau-lang/lute/commit/491e05dc8), 2025-10-14) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251014 · 2025-10-13 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251014)

- Nothing · Add draft release step to release workflow for uploading artifacts (#423) ([4eca5c73e](https://github.com/luau-lang/lute/commit/4eca5c73e), 2025-10-13) · Lute's own build and CI.

### 0.1.0-nightly.20251013 · 2025-10-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251013)

- Nothing · Fix use-after-free bug in `process.cpp` (#421) ([9dfa2218b](https://github.com/luau-lang/lute/commit/9dfa2218b), 2025-10-12) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Use system CA store on net.request (#422) ([385e190fe](https://github.com/luau-lang/lute/commit/385e190fe), 2025-10-12) · Lute's network library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20251012 · 2025-10-11 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251012)

- Nothing · stdlib: Make the json library part of the lute std library (#418) ([92e85d445](https://github.com/luau-lang/lute/commit/92e85d445), 2025-10-11) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix release workflow by stripping away extraneous information from `get_version.cmake` output (#419) ([63019277d](https://github.com/luau-lang/lute/commit/63019277d), 2025-10-11) · Lute's own build and CI.
- Nothing · infra: Set up the ability to write .test.luau files that get automatically executed by our CI (#417) ([cb6fc4103](https://github.com/luau-lang/lute/commit/cb6fc4103), 2025-10-10) · Lute's own build and CI.
- Nothing · [CLI] Use require-by-string semantics during file discovery (#407) ([fd2c7cab2](https://github.com/luau-lang/lute/commit/fd2c7cab2), 2025-10-09) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · [net.serve] Integrate app with main libuv event loop to prevent blocking the task scheduling system (#404) ([325f74508](https://github.com/luau-lang/lute/commit/325f74508), 2025-10-09) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Register argc and argv for cli commands (#403) ([392899ad8](https://github.com/luau-lang/lute/commit/392899ad8), 2025-10-09) · Lute's own runtime.
- Nothing · Enable alias discovery even when ancestors in VFS are technically ambiguous (#405) ([f23a9460f](https://github.com/luau-lang/lute/commit/f23a9460f), 2025-10-09) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · bugfix: Lute's testing framework swaps tests passed and tests failed (#406) ([77b2591ff](https://github.com/luau-lang/lute/commit/77b2591ff), 2025-10-09) · Lute's own tests.
- Nothing · Infra: stop running in-progress CI workflow when a new commit is pushed (#402) ([83dbed3f7](https://github.com/luau-lang/lute/commit/83dbed3f7), 2025-10-08) · Lute's own build and CI.
- Nothing · Prevent merging failing PRs by making CI aggregator fail when `build`, `test`, or `check-format` jobs fail (#401) ([dbf53864b](https://github.com/luau-lang/lute/commit/dbf53864b), 2025-10-08) · Lute's own build and CI.
- Nothing · Fix incorrect bootstrapped executable name in setup-and-build workflow (#400) ([a745c291f](https://github.com/luau-lang/lute/commit/a745c291f), 2025-10-08) · Lute's own build and CI.
- Nothing · Run configure explicitly in bootstrap.sh (#399) ([0940db6fa](https://github.com/luau-lang/lute/commit/0940db6fa), 2025-10-08) · Lute's own build and CI.
- Nothing · Add longer lute command delimiter (#398) ([a89822ac4](https://github.com/luau-lang/lute/commit/a89822ac4), 2025-10-08) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · infra: make some minor improvements to the bootstrap script and the build system (#396) ([696b3e7bc](https://github.com/luau-lang/lute/commit/696b3e7bc), 2025-10-08) · Lute's own build and CI.
- Nothing · clicommands: typedef setup command should try to create the full path where the typedefs are stored (#397) ([7f9cbc284](https://github.com/luau-lang/lute/commit/7f9cbc284), 2025-10-08) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20251008 · 2025-10-07 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251008)

- Nothing · stdlib: Introduce a small standard library utility for writing tests in lute (#393) ([f28ca52dc](https://github.com/luau-lang/lute/commit/f28ca52dc), 2025-10-07) · Lute's own tests.

### 0.1.0-nightly.20251005 · 2025-10-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251005)

- Nothing · Create lute --version command (#390) ([3d94c93a1](https://github.com/luau-lang/lute/commit/3d94c93a1), 2025-10-03) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Upgrade Luau to 0.690 (#391) ([92379b8ee](https://github.com/luau-lang/lute/commit/92379b8ee), 2025-10-03) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).

### 0.1.0-nightly.20251004 · 2025-10-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251004)

- Nothing · Update the bootstrap script to actually build two copies of lute (#386) ([9c4b28ef7](https://github.com/luau-lang/lute/commit/9c4b28ef7), 2025-10-03) · Lute's own build and CI.
- Nothing · Bump lute in toolchain managers (#388) ([93cdd017e](https://github.com/luau-lang/lute/commit/93cdd017e), 2025-10-03) · Lute's own version bump.

### 0.1.0-nightly.20251003 · 2025-10-02 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20251003)

- Nothing · infra: copy compile_commands to `build/` in the configure step (#387) ([1d0129cca](https://github.com/luau-lang/lute/commit/1d0129cca), 2025-10-02) · Lute's own build and CI.
- Nothing · Fix issue where the body in a response issued by the local server is truncated on a null terminator (#385) ([ac91f91dd](https://github.com/luau-lang/lute/commit/ac91f91dd), 2025-10-02) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · infra: Bootstrap shell script for downloading lute dependencies on macOS/linux (#383) ([1542e4fa5](https://github.com/luau-lang/lute/commit/1542e4fa5), 2025-10-02) · Lute's own build and CI.

### 0.1.0-nightly.20250930 · 2025-09-29 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250930)

- Nothing · Manually get the full body including any \0 instead of relying on the string length (#379) ([9f92dcdcc](https://github.com/luau-lang/lute/commit/9f92dcdcc), 2025-09-29) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Escape json strings with `"` (#381) ([ce7f89922](https://github.com/luau-lang/lute/commit/ce7f89922), 2025-09-29) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Switch fs.exists to use uv_fs_access (#376) ([dda7f0eb2](https://github.com/luau-lang/lute/commit/dda7f0eb2), 2025-09-29) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250924 · 2025-09-23 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250924)

- **Opens** · Implement task.delay (#372) ([331a6c6ac](https://github.com/luau-lang/lute/commit/331a6c6ac), 2025-09-23) · `task.delay` off Roblox (brief "Tests off Roblox").

### 0.1.0-nightly.20250923 · 2025-09-22 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250923)

- Nothing · Add printType function (#377) ([774eba75c](https://github.com/luau-lang/lute/commit/774eba75c), 2025-09-22) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250917 · 2025-09-16 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250917)

- Nothing · Allow required modules to return string and numeric values (#373) ([a479ae725](https://github.com/luau-lang/lute/commit/a479ae725), 2025-09-16) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250905 · 2025-09-04 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250905)

- Nothing · RequireVfs: Remove all `default` blocks in favor of being explicit (#371) ([99bd39409](https://github.com/luau-lang/lute/commit/99bd39409), 2025-09-04) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250902 · 2025-09-01 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250902)

- Nothing · Add printStatement func to printer (#361) ([c489e33cf](https://github.com/luau-lang/lute/commit/c489e33cf), 2025-09-01) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fix luau.load type signature (#366) ([ab4104726](https://github.com/luau-lang/lute/commit/ab4104726), 2025-09-01) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Add lute setup to cli help (#368) ([2de180110](https://github.com/luau-lang/lute/commit/2de180110), 2025-09-01) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250828 · 2025-08-26 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250828)

- Nothing · Refactor base64 battery lib (#365) ([d5c966315](https://github.com/luau-lang/lute/commit/d5c966315), 2025-08-26) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250821 · 2025-08-20 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250821)

- Nothing · Add WARP.md to gitignore (#364) ([35f49c815](https://github.com/luau-lang/lute/commit/35f49c815), 2025-08-20) · Lute's own build and CI.

### 0.1.0-nightly.20250808 · 2025-08-07 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250808)

- Nothing · Fix `luau.load` type definition (#355) ([a58e4e11a](https://github.com/luau-lang/lute/commit/a58e4e11a), 2025-08-07) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · luacasetls (#359) ([01a804438](https://github.com/luau-lang/lute/commit/01a804438), 2025-08-07) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Run tests on Windows and MacOS (#338) ([63f8f7110](https://github.com/luau-lang/lute/commit/63f8f7110), 2025-08-06) · Lute's own tests.
- Nothing · Auto-generate reference docs on site (#358) ([285e43190](https://github.com/luau-lang/lute/commit/285e43190), 2025-08-06) · Lute's own docs.
- Nothing · fix(fs): Prevent string truncation on embedded null characters (#340) (#357) ([8a1bbfd06](https://github.com/luau-lang/lute/commit/8a1bbfd06), 2025-08-07) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250722 · 2025-07-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250722)

- Nothing · Fix require of `@std` (#354) ([c046d5477](https://github.com/luau-lang/lute/commit/c046d5477), 2025-07-21) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250718 · 2025-07-16 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250718)

- Nothing · Runtime type definitions setup (#304) ([76fa819ee](https://github.com/luau-lang/lute/commit/76fa819ee), 2025-07-17) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250714 · 2025-07-13 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250714)

- Nothing · Move syntax library from batteries to std (#350) ([409f9de33](https://github.com/luau-lang/lute/commit/409f9de33), 2025-07-13) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add fs.stat, fix compilation with clang-cl (#349) ([f523ee552](https://github.com/luau-lang/lute/commit/f523ee552), 2025-07-13) · Lute's own build and CI.

### 0.1.0-nightly.20250707 · 2025-07-06 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250707)

- Nothing · full type definitions for all lute std (#351) ([17983e4ab](https://github.com/luau-lang/lute/commit/17983e4ab), 2025-07-06) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250701 · 2025-06-30 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250701)

- Nothing · Set __type for duration and instant (#344) ([a73d44344](https://github.com/luau-lang/lute/commit/a73d44344), 2025-06-30) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Implement ambient file discovery from a .lute folder (#346) ([a0610d067](https://github.com/luau-lang/lute/commit/a0610d067), 2025-06-30) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Adds the functions fs.exists, fs.copy, fs.link, fs.symlink, and fs.watch (#347) ([cb8b6812f](https://github.com/luau-lang/lute/commit/cb8b6812f), 2025-06-30) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250620 · 2025-06-19 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250620)

- Nothing · Use <= instead of < (visitInterpolatedString) (#345) ([55012ff06](https://github.com/luau-lang/lute/commit/55012ff06), 2025-06-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250617 · 2025-06-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250617)

- Nothing · Fix C style cast in `system.cpp` not caught in code review (#343) ([06dc55f9e](https://github.com/luau-lang/lute/commit/06dc55f9e), 2025-06-16) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250616 · 2025-06-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250616)

- Nothing · Add lineOffsets field to Luau parser output (#342) ([87238c46a](https://github.com/luau-lang/lute/commit/87238c46a), 2025-06-15) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250612 · 2025-06-11 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250612)

- Nothing · Remove luthier.py since it's been superseded entirely by the Luau implementation. (#337) ([e34934f8e](https://github.com/luau-lang/lute/commit/e34934f8e), 2025-06-11) · Lute's own build and CI.
- Nothing · Add unit tests for require-by-string implementation in lute (#336) ([2b74d3818](https://github.com/luau-lang/lute/commit/2b74d3818), 2025-06-11) · Lute's own tests.
- Nothing · Improve ModulePath API to facilitate building library VFS subtrees (#335) ([4addd3d18](https://github.com/luau-lang/lute/commit/4addd3d18), 2025-06-11) · Lute's own build and CI.
- Nothing · Pull Lute.Require out of Lute.Runtime (#334) ([cba8f35f0](https://github.com/luau-lang/lute/commit/cba8f35f0), 2025-06-11) · Lute's own runtime.

### 0.1.0-nightly.20250610 · 2025-06-09 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250610)

- Nothing · Pull out new Lute.CLI.lib target to simplify testing (#333) ([ef2c3e88f](https://github.com/luau-lang/lute/commit/ef2c3e88f), 2025-06-09) · Lute's own tests.

### 0.1.0-nightly.20250607 · 2025-06-06 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250607)

- Nothing · Upgrade lute to latest nightly (#331) ([0a0e28ef3](https://github.com/luau-lang/lute/commit/0a0e28ef3), 2025-06-05) · Lute's own build and CI.

### 0.1.0-nightly.20250606 · 2025-06-06 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250606)

- Nothing · Fix bad path in release workflow (#330) ([b375dfe88](https://github.com/luau-lang/lute/commit/b375dfe88), 2025-06-05) · Lute's own build and CI.
- Nothing · Fix bad path in release workflow (#329) ([fab7a1702](https://github.com/luau-lang/lute/commit/fab7a1702), 2025-06-05) · Lute's own build and CI.
- Nothing · Support manual nightly release with python option (#328) ([6c3fccc15](https://github.com/luau-lang/lute/commit/6c3fccc15), 2025-06-05) · Lute's own build and CI.
- Nothing · Build releases on 22.04 (#327) ([0e300f68d](https://github.com/luau-lang/lute/commit/0e300f68d), 2025-06-05) · Lute's own build and CI.
- Nothing · Hash tune files to avoid unnecessary re-fetch when configuring (#326) ([81315ef7f](https://github.com/luau-lang/lute/commit/81315ef7f), 2025-06-05) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Remove file extensions from relative paths in `ModulePath` (#325) ([87a10ecf9](https://github.com/luau-lang/lute/commit/87a10ecf9), 2025-06-05) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Clean up a typo in CMake. (#324) ([858a37f7f](https://github.com/luau-lang/lute/commit/858a37f7f), 2025-06-05) · Lute's own build and CI.
- Nothing · Implement task.spawn (#320) ([c8fdc9b5f](https://github.com/luau-lang/lute/commit/c8fdc9b5f), 2025-06-05) · Lute's own runtime.
- Nothing · Implement password submodule for `@lute/crypto`. (#319) ([430d75733](https://github.com/luau-lang/lute/commit/430d75733), 2025-06-04) · Lute's own build and CI.
- Nothing · Use CMAKE_MODULE_PATH for uSockets and uWebSockets (#318) ([f6f2525c9](https://github.com/luau-lang/lute/commit/f6f2525c9), 2025-06-04) · Lute's own build and CI.
- Nothing · Improve the build system (#271) ([d58aa9f17](https://github.com/luau-lang/lute/commit/d58aa9f17), 2025-06-04) · Lute's own build and CI.
- Nothing · Clean up `cli/main.cpp` headers (#317) ([7114d26e2](https://github.com/luau-lang/lute/commit/7114d26e2), 2025-06-04) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Remove unnecessary `<iostream>` include (#316) ([e974de1ee](https://github.com/luau-lang/lute/commit/e974de1ee), 2025-06-03) · Lute's own work.

### 0.1.0-nightly.20250604 · 2025-06-03 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250604)

- Nothing · Add support for multi-file CLI command scripts embedded into the lute executable (#314) ([dfbd9f88a](https://github.com/luau-lang/lute/commit/dfbd9f88a), 2025-06-03) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Require-by-string: add `ModulePath` and nested virtual filesystem abstractions: `RequireVfs`, `FileVfs`, `StdLibVfs`. (#303) ([1a1625b83](https://github.com/luau-lang/lute/commit/1a1625b83), 2025-06-02) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix functions returned from `luau.load` not being able to call `require` (#301) ([af141e13a](https://github.com/luau-lang/lute/commit/af141e13a), 2025-06-03) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix uninitialized memory issue where `get_alias` is never initialized to nullptr, therefore causing a configuration error (#312) ([89bc6b16f](https://github.com/luau-lang/lute/commit/89bc6b16f), 2025-06-02) · Lute's own runtime.

### 0.1.0-nightly.20250601 · 2025-05-31 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250601)

- Nothing · Fix visitor after API changes (#311) ([ebce7f8b0](https://github.com/luau-lang/lute/commit/ebce7f8b0), 2025-05-31) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250531 · 2025-05-30 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250531)

- Nothing · Replace argv[0] with 'lute' in help commands to save screen space (fixes #309) (#310) ([ebfdbebcd](https://github.com/luau-lang/lute/commit/ebfdbebcd), 2025-05-31) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250530 · 2025-05-29 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250530)

- Nothing · Add a few type definitions that I had to write today for the sake of demoing things. (#302) ([7dfbbd827](https://github.com/luau-lang/lute/commit/7dfbbd827), 2025-05-29) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · CST: Use a buffer to print instead of string concatenation (#300) ([e9fdcd76f](https://github.com/luau-lang/lute/commit/e9fdcd76f), 2025-05-29) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Improve parse API (#295) ([b4db59b6c](https://github.com/luau-lang/lute/commit/b4db59b6c), 2025-05-29) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Sync to Luau 0.675; Handle chained function types (#293) ([0a94a1ea1](https://github.com/luau-lang/lute/commit/0a94a1ea1), 2025-05-29) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250529 · 2025-05-28 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250529)

- Nothing · Add basic compile command (#267) ([5e31e4406](https://github.com/luau-lang/lute/commit/5e31e4406), 2025-05-28) · Lute's own runtime.

### 0.1.0-nightly.20250526 · 2025-05-24 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250526)

- Nothing · Add definitions for fs and luau parsing (#294) ([f5dcd0e51](https://github.com/luau-lang/lute/commit/f5dcd0e51), 2025-05-25) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250523 · 2025-05-22 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250523)

- Nothing · Implement system statistic functions into `@lute/system` (#283) ([5af8715ce](https://github.com/luau-lang/lute/commit/5af8715ce), 2025-05-22) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250522 · 2025-05-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250522)

- Nothing · Implement `Runtime::runOnce()` and use it in the internal scheduler loop (#286) ([03765f43e](https://github.com/luau-lang/lute/commit/03765f43e), 2025-05-21) · Lute's own runtime.
- Nothing · Simplify CST node existence checking during serialization (#289) ([738fa1830](https://github.com/luau-lang/lute/commit/738fa1830), 2025-05-21) · Lute's tools for Luau syntax; Anvil reads Anvil.
- **Opens** · Implement `task.wait()` (#287) ([b12cef8f3](https://github.com/luau-lang/lute/commit/b12cef8f3), 2025-05-21) · `task.wait` off Roblox: a test that waits could run (brief "Tests off Roblox").
- Nothing · Run tests in CI (#290) ([d74d4d20f](https://github.com/luau-lang/lute/commit/d74d4d20f), 2025-05-20) · Lute's own build and CI.

### 0.1.0-nightly.20250518 · 2025-05-17 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250518)

- Nothing · Add Lute.Test target for C++ unit tests (#281) ([aee8ec3c8](https://github.com/luau-lang/lute/commit/aee8ec3c8), 2025-05-17) · Lute's own tests.
- Nothing · CST: Fix colon positions and minor improvements (#284) ([fafb5c50d](https://github.com/luau-lang/lute/commit/fafb5c50d), 2025-05-17) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Sync to upstream Luau 0.673 (#277) ([694ea3778](https://github.com/luau-lang/lute/commit/694ea3778), 2025-05-17) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · fix AstStatForIn's 'values' type in the syntax battery (#278) ([0b3ce47d7](https://github.com/luau-lang/lute/commit/0b3ce47d7), 2025-05-17) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Remove the misinformation in @batteries/pp's FIXME comments. (#282) ([53ae257aa](https://github.com/luau-lang/lute/commit/53ae257aa), 2025-05-16) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250517 · 2025-05-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250517)

- Nothing · Fix certain invalid `@lute/` runtime requires giving a nonsensical error (#280) ([cb1dc27d3](https://github.com/luau-lang/lute/commit/cb1dc27d3), 2025-05-16) · Lute's network library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250514 · 2025-05-13 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250514)

- Nothing · Explicit port reuse in net.serve (#276) ([1e82c96c0](https://github.com/luau-lang/lute/commit/1e82c96c0), 2025-05-13) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Make Lute a single-folder VS Code workspace (#279) ([3626d660e](https://github.com/luau-lang/lute/commit/3626d660e), 2025-05-13) · Lute's own docs.

### 0.1.0-nightly.20250513 · 2025-05-12 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250513)

- Nothing · CST: Improve serialization of functions, handle AstTypeFunction (#275) ([b997df093](https://github.com/luau-lang/lute/commit/b997df093), 2025-05-12) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250512 · 2025-05-11 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250512)

- Nothing · CST: Handle generic definitions (#268) ([445ea7bfe](https://github.com/luau-lang/lute/commit/445ea7bfe), 2025-05-11) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · CST: Handle type packs (#265) ([95b1ffdf5](https://github.com/luau-lang/lute/commit/95b1ffdf5), 2025-05-11) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update tags to start from 800. (#270) ([478e18b09](https://github.com/luau-lang/lute/commit/478e18b09), 2025-05-11) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250511 · 2025-05-09 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250511)

- Nothing · CST: Handle table types (#255) ([5fde7d3d6](https://github.com/luau-lang/lute/commit/5fde7d3d6), 2025-05-10) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250510 · 2025-05-09 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250510)

- Nothing · net: request (#263) ([9cef98ccc](https://github.com/luau-lang/lute/commit/9cef98ccc), 2025-05-08) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · CST: Serialize union and intersection types (#249) ([dcfbec235](https://github.com/luau-lang/lute/commit/dcfbec235), 2025-05-09) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250508 · 2025-05-07 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250508)

- Nothing · Tagged userdata headers (#262) ([fdfd5d56f](https://github.com/luau-lang/lute/commit/fdfd5d56f), 2025-05-07) · Lute's own work.
- Nothing · CST: Handle type functions (#256) ([b6265883c](https://github.com/luau-lang/lute/commit/b6265883c), 2025-05-07) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · CST: Improve support for conditionals (#248) ([ef23dc3a0](https://github.com/luau-lang/lute/commit/ef23dc3a0), 2025-05-07) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250506 · 2025-05-05 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250506)

- Nothing · Ansi color battery improvements (#257) ([f3b4ae439](https://github.com/luau-lang/lute/commit/f3b4ae439), 2025-05-05) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Re-enable Linux arm releases (#258) ([d29a4a17d](https://github.com/luau-lang/lute/commit/d29a4a17d), 2025-05-05) · Lute's own build and CI.

### 0.1.0-nightly.20250505 · 2025-05-04 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250505)

- Nothing · Update ansi.luau (#160) ([30084dc0b](https://github.com/luau-lang/lute/commit/30084dc0b), 2025-05-04) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Disable linux arm64 release builds for now (#254) ([956f8517a](https://github.com/luau-lang/lute/commit/956f8517a), 2025-05-03) · Lute's own build and CI.
- Nothing · CST: Serialize and print EOF trivia properly (#247) ([7f0501da4](https://github.com/luau-lang/lute/commit/7f0501da4), 2025-05-04) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add result to @batteries (#159) ([ad9e43859](https://github.com/luau-lang/lute/commit/ad9e43859), 2025-05-03) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Implement task.resume (#218) ([a0e328075](https://github.com/luau-lang/lute/commit/a0e328075), 2025-05-03) · Lute's own runtime.
- Nothing · Create Luau version of Luthier (#171) ([8696479e2](https://github.com/luau-lang/lute/commit/8696479e2), 2025-05-03) · Lute's own build and CI.
- Nothing · Properly handle process.env GC (#253) ([3b61c9b20](https://github.com/luau-lang/lute/commit/3b61c9b20), 2025-05-02) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · CST: Improve serialization of table expressions (#250) ([f1ad5fe54](https://github.com/luau-lang/lute/commit/f1ad5fe54), 2025-05-03) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Maintain a ref for the new thread created in net.serve request handling (#252) ([5a8b250e3](https://github.com/luau-lang/lute/commit/5a8b250e3), 2025-05-02) · Lute's network library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250503 · 2025-05-02 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250503)

- Nothing · Fix query parsing in net.serve (#246) ([61f23b0bc](https://github.com/luau-lang/lute/commit/61f23b0bc), 2025-05-02) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fix release builds by marking assert variable with maybe_unused (#245) ([0a72929d0](https://github.com/luau-lang/lute/commit/0a72929d0), 2025-05-02) · Lute's own build and CI.
- Nothing · CST: Handle type assertions (#240) ([e5bc9af53](https://github.com/luau-lang/lute/commit/e5bc9af53), 2025-05-02) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Pretty Print Improvements (#243) ([854341298](https://github.com/luau-lang/lute/commit/854341298), 2025-05-02) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add process.exit() function with error code feedback (#237) ([f717976fd](https://github.com/luau-lang/lute/commit/f717976fd), 2025-05-02) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Update Luau dependency to 0.671 to remove require-by-string hacks (#242) ([f27e0f38c](https://github.com/luau-lang/lute/commit/f27e0f38c), 2025-05-01) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Introduce @lute/time runtime library (#220) ([bcaeab7ba](https://github.com/luau-lang/lute/commit/bcaeab7ba), 2025-05-01) · Lute's own runtime.

### 0.1.0-nightly.20250501 · 2025-04-30 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250501)

- Nothing · CST: Handle interpolated strings (#239) ([0d064fef7](https://github.com/luau-lang/lute/commit/0d064fef7), 2025-04-30) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Improve stack trace when debugging required modules (#238) ([c7a105f67](https://github.com/luau-lang/lute/commit/c7a105f67), 2025-04-30) · Lute's own runtime.
- Nothing · CST: Handle parsing expressions directly (#232) ([f9c9f9ab3](https://github.com/luau-lang/lute/commit/f9c9f9ab3), 2025-04-30) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Implement `@lute/crypto` with `digest` function. (#187) ([dc85cd3f6](https://github.com/luau-lang/lute/commit/dc85cd3f6), 2025-04-29) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix net.serve not being yieldable (#219) ([160e3c5b5](https://github.com/luau-lang/lute/commit/160e3c5b5), 2025-04-30) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Exit the process when the last thread errors and there is no work to do (#235) ([9657d0277](https://github.com/luau-lang/lute/commit/9657d0277), 2025-04-30) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250430 · 2025-04-29 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250430)

- Nothing · CST: Add initial support for types (#231) ([d33b00103](https://github.com/luau-lang/lute/commit/d33b00103), 2025-04-29) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · CST: Handle named function declarations (#230) ([e7f5fb6a9](https://github.com/luau-lang/lute/commit/e7f5fb6a9), 2025-04-29) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Handle normal + compound assignment (#224) ([278d1d846](https://github.com/luau-lang/lute/commit/278d1d846), 2025-04-29) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Remove restriction on the type of require results. (#227) ([7e88715e3](https://github.com/luau-lang/lute/commit/7e88715e3), 2025-04-28) · Lute's type checking; Anvil writes Luau without annotations.

### 0.1.0-nightly.20250429 · 2025-04-28 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250429)

- Nothing · CST: Handle for loops (#223) ([942a04aba](https://github.com/luau-lang/lute/commit/942a04aba), 2025-04-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add optional raw string display mode and fix non-primitive table key handling in pp function (#172) ([54fa59f00](https://github.com/luau-lang/lute/commit/54fa59f00), 2025-04-28) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Fix API casing inconsistencies (#217) ([69b23b4de](https://github.com/luau-lang/lute/commit/69b23b4de), 2025-04-28) · Lute's own work.
- Nothing · Add stdio option to process.run (#199) ([128db4a1a](https://github.com/luau-lang/lute/commit/128db4a1a), 2025-04-27) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Avoid allocation on net.serve with single chunk request body (#221) ([5c470d0f4](https://github.com/luau-lang/lute/commit/5c470d0f4), 2025-04-27) · Lute's network library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250428 · 2025-04-27 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250428)

- Nothing · TLS on net.serve (#213) ([c4f887ddf](https://github.com/luau-lang/lute/commit/c4f887ddf), 2025-04-27) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix terminating/aborting on Linux when attempting to run a directory (#215) ([4b108f055](https://github.com/luau-lang/lute/commit/4b108f055), 2025-04-27) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Rename `process.create` to `process.run` (#212) ([6b955e97b](https://github.com/luau-lang/lute/commit/6b955e97b), 2025-04-26) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250427 · 2025-04-26 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250427)

- Nothing · CST: Handle repeat, break and continue (#210) ([3510109c4](https://github.com/luau-lang/lute/commit/3510109c4), 2025-04-26) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250426 · 2025-04-25 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250426)

- Nothing · CST: Handle AstStatWhile (#209) ([39e806ef9](https://github.com/luau-lang/lute/commit/39e806ef9), 2025-04-26) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Handle AstExprVarargs (#208) ([2d623e4e2](https://github.com/luau-lang/lute/commit/2d623e4e2), 2025-04-26) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Handle AstExprUnary (#207) ([0ef1136f3](https://github.com/luau-lang/lute/commit/0ef1136f3), 2025-04-26) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update release.yml to vendor release CI action. (#211) ([3f16f52d4](https://github.com/luau-lang/lute/commit/3f16f52d4), 2025-04-25) · Lute's own build and CI.
- Nothing · CST: Handle AstExprIndexExpr (#206) ([075f69896](https://github.com/luau-lang/lute/commit/075f69896), 2025-04-26) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Handle AstExprGroup (#204) ([b70930559](https://github.com/luau-lang/lute/commit/b70930559), 2025-04-25) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Add initial support for anonymous functions (#203) ([e6c1c2f5d](https://github.com/luau-lang/lute/commit/e6c1c2f5d), 2025-04-25) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Generate hash checksum for `std/libs` libraries to track stale generated files (#205) ([6212731a8](https://github.com/luau-lang/lute/commit/6212731a8), 2025-04-24) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · CST: Handle if statements (excluding elseif) and nils (#202) ([c6f8e0844](https://github.com/luau-lang/lute/commit/c6f8e0844), 2025-04-25) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Move Lute to Luau's new Luau.Require library (#138) ([ec45150f7](https://github.com/luau-lang/lute/commit/ec45150f7), 2025-04-24) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · CST: Handle AstExprConstantNumber (#201) ([baa52fc76](https://github.com/luau-lang/lute/commit/baa52fc76), 2025-04-24) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · CST: Handle AstExprTable and AstExprConstantBool (#200) ([b3e1af5ec](https://github.com/luau-lang/lute/commit/b3e1af5ec), 2025-04-24) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Update CI actions for luau-lang security policy. (#198) ([a3a75a182](https://github.com/luau-lang/lute/commit/a3a75a182), 2025-04-23) · Lute's own build and CI.
- Nothing · Use new repository link in docs (#196) ([fa9bdb448](https://github.com/luau-lang/lute/commit/fa9bdb448), 2025-04-23) · Lute's own docs.
- Nothing · Only allow `run` flags before the script (#192) ([cf60d18fc](https://github.com/luau-lang/lute/commit/cf60d18fc), 2025-04-23) · Lute's own work.
- Nothing · Fix Process Termination on Coroutine Errors (#173) ([29b81fc76](https://github.com/luau-lang/lute/commit/29b81fc76), 2025-04-23) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Remove errors immediately killing the process (#195) ([58b3a707b](https://github.com/luau-lang/lute/commit/58b3a707b), 2025-04-23) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Reorganize system library to match ordering in other libraries. (#189) ([5584050ab](https://github.com/luau-lang/lute/commit/5584050ab), 2025-04-23) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Set docs base to /lute/ (#190) ([798f852fd](https://github.com/luau-lang/lute/commit/798f852fd), 2025-04-23) · Lute's own docs.
- Nothing · Use upload-pages-artifact (#188) ([2ba3386d9](https://github.com/luau-lang/lute/commit/2ba3386d9), 2025-04-23) · Lute's own build and CI.
- Nothing · Create super basic docs site (#186) ([96327373a](https://github.com/luau-lang/lute/commit/96327373a), 2025-04-23) · Lute's own docs.
- Nothing · Split run and check commands (#183) ([79bd2110d](https://github.com/luau-lang/lute/commit/79bd2110d), 2025-04-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Migrate to BoringSSL. (#185) ([dec496b5a](https://github.com/luau-lang/lute/commit/dec496b5a), 2025-04-23) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · disable fetchDependencies in configure for my sanity (#184) ([ab18d49f4](https://github.com/luau-lang/lute/commit/ab18d49f4), 2025-04-22) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Remove top-level yield error (#180) ([0c200f418](https://github.com/luau-lang/lute/commit/0c200f418), 2025-04-22) · Lute's own runtime.

### 0.1.0-nightly.20250423 · 2025-04-22 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250423)

- Nothing · Attach trailing trivia to tokens (#102) ([fe56f841b](https://github.com/luau-lang/lute/commit/fe56f841b), 2025-04-22) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Run clang-format on all source files (#175) ([57efe0cdb](https://github.com/luau-lang/lute/commit/57efe0cdb), 2025-04-22) · Lute's own build and CI.

### 0.1.0-nightly.20250422 · 2025-04-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250422)

- Nothing · System API for getting os, architecture, processor count (#149) ([f89d48362](https://github.com/luau-lang/lute/commit/f89d48362), 2025-04-21) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Rename the CST flag. (#168) ([24c507982](https://github.com/luau-lang/lute/commit/24c507982), 2025-04-21) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Start making the CST usable in Lute (#71) ([bc7d3df48](https://github.com/luau-lang/lute/commit/bc7d3df48), 2025-04-22) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Remove vcpkg from CI (#142) ([67b50df85](https://github.com/luau-lang/lute/commit/67b50df85), 2025-04-21) · Lute's own build and CI.
- Nothing · Add module name to failed requires (#163) ([87058f9d9](https://github.com/luau-lang/lute/commit/87058f9d9), 2025-04-21) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Add homedir & cwd process APIs (#153) ([b93275d45](https://github.com/luau-lang/lute/commit/b93275d45), 2025-04-21) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Format examples with StyLua (#156) ([18f53a7b4](https://github.com/luau-lang/lute/commit/18f53a7b4), 2025-04-21) · Lute's own docs.
- Nothing · Update StyLua configuration (#155) ([006b37b3a](https://github.com/luau-lang/lute/commit/006b37b3a), 2025-04-21) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250421 · 2025-04-20 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250421)

- Nothing · Enable new solver in VSCode configuration (#157) ([4d5225d5f](https://github.com/luau-lang/lute/commit/4d5225d5f), 2025-04-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Set up some Luau tooling (luau-lsp settings, stylua, rokit) (#154) ([611140fb8](https://github.com/luau-lang/lute/commit/611140fb8), 2025-04-20) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Format process.cpp (#152) ([9182257d9](https://github.com/luau-lang/lute/commit/9182257d9), 2025-04-19) · Lute's tools for Luau syntax; Anvil reads Anvil.

### 0.1.0-nightly.20250420 · 2025-04-18 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250420)

- Nothing · Remove setfenv & getfenv (#148) ([619a7b1da](https://github.com/luau-lang/lute/commit/619a7b1da), 2025-04-18) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250417 · 2025-04-15 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250417)

- Nothing · Only disable uws zlib on windows (#141) ([fa24693f8](https://github.com/luau-lang/lute/commit/fa24693f8), 2025-04-15) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Disable uws usage of zlib (#139) ([260f5e595](https://github.com/luau-lang/lute/commit/260f5e595), 2025-04-15) · Lute's standard library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250409 · 2025-04-08 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250409)

- Nothing · Improve luthier's git version extraction on macOS (#136) ([49d48b1de](https://github.com/luau-lang/lute/commit/49d48b1de), 2025-04-08) · Lute's own build and CI.

### 0.1.0-nightly.20250406 · 2025-04-05 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250406)

- Nothing · Free me from the sisyphean hell of curl trying to link brotli and zlib in spite of it being set to `OFF`. (#134) ([df9c063e8](https://github.com/luau-lang/lute/commit/df9c063e8), 2025-04-04) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Improve luthier to check out by revision when possible. (#133) ([6bc351c02](https://github.com/luau-lang/lute/commit/6bc351c02), 2025-04-04) · Lute's own build and CI.

### 0.1.0-nightly.20250404 · 2025-03-31 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250404)

- Nothing · Process: env (#130) ([3e5d5a340](https://github.com/luau-lang/lute/commit/3e5d5a340), 2025-03-31) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250401 · 2025-03-31 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250401)

- Nothing · Process (#129) ([6c5152eab](https://github.com/luau-lang/lute/commit/6c5152eab), 2025-03-31) · Lute's system library off Roblox; Anvil's games use Roblox's.

### 0.1.0-nightly.20250330 · 2025-03-28 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250330)

- Nothing · Skip unchanged nightly builds (#123) ([b5306d0bd](https://github.com/luau-lang/lute/commit/b5306d0bd), 2025-03-28) · Lute's own build and CI.

### 0.1.0-nightly.20250329 · 2025-03-25 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250329)

- No new change.

### 0.1.0-nightly.20250328 · 2025-03-25 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250328)

- No new change.

### 0.1.0-nightly.20250327 · 2025-03-25 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250327)

- No new change.

### 0.1.0-nightly.20250326 · 2025-03-25 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250326)

- Nothing · ansi library (#118) ([a9ea859ed](https://github.com/luau-lang/lute/commit/a9ea859ed), 2025-03-25) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Add compilation/loading for bytecode (#120) ([8dd7a99ab](https://github.com/luau-lang/lute/commit/8dd7a99ab), 2025-03-25) · Lute's own runtime.

### 0.1.0-nightly.20250325 · 2025-03-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250325)

- No new change.

### 0.1.0-nightly.20250324 · 2025-03-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250324)

- No new change.

### 0.1.0-nightly.20250323 · 2025-03-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250323)

- No new change.

### 0.1.0-nightly.20250322 · 2025-03-21 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250322)

- Nothing · Add HTTP Server to `net` (#105) ([e22c15487](https://github.com/luau-lang/lute/commit/e22c15487), 2025-03-21) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Create composite action for build (#116) ([0383a8104](https://github.com/luau-lang/lute/commit/0383a8104), 2025-03-20) · Lute's own build and CI.
- Nothing · Freeze `@batteries/cli` module. (#113) ([ea2befc42](https://github.com/luau-lang/lute/commit/ea2befc42), 2025-03-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Freeze the `@batteries/toml` module. (#112) ([c878a0451](https://github.com/luau-lang/lute/commit/c878a0451), 2025-03-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Manage dependencies via luthier (#111) ([f5180a6d5](https://github.com/luau-lang/lute/commit/f5180a6d5), 2025-03-19) · Lute's own build and CI.
- Nothing · Cleaning up whitespace in luau code. (#110) ([caabb5223](https://github.com/luau-lang/lute/commit/caabb5223), 2025-03-18) · Lute's own work.
- Nothing · Rename `@batteries/cliargs` to `@batteries/cli` and clean up the code. (#109) ([02923c5ef](https://github.com/luau-lang/lute/commit/02923c5ef), 2025-03-18) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Implement CLI Argument Parser (#95) ([e6b8774e1](https://github.com/luau-lang/lute/commit/e6b8774e1), 2025-03-18) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Perform a handful of housekeeping tasks (#108) ([f23c4ca6d](https://github.com/luau-lang/lute/commit/f23c4ca6d), 2025-03-18) · Lute's own runtime.

### 0.1.0-nightly.20250319 · 2025-03-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250319)

- No new change.

### 0.1.0-nightly.20250318 · 2025-03-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250318)

- No new change.

### 0.1.0-nightly.20250317 · 2025-03-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250317)

- No new change.

### 0.1.0-nightly.20250316 · 2025-03-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250316)

- No new change.

### 0.1.0-nightly.20250315 · 2025-03-14 · [tag](https://github.com/luau-lang/lute/tree/0.1.0-nightly.20250315)

- Nothing · Fix error handling for scandir call (#103) ([104f37776](https://github.com/luau-lang/lute/commit/104f37776), 2025-03-14) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Release workflow (#104) ([99fe2bf3e](https://github.com/luau-lang/lute/commit/99fe2bf3e), 2025-03-14) · Lute's own build and CI.
- Nothing · Sync Luau to 663 release. (#100) ([58e9cf2d9](https://github.com/luau-lang/lute/commit/58e9cf2d9), 2025-03-02) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Don't parse flags as files (#97) ([640396984](https://github.com/luau-lang/lute/commit/640396984), 2025-03-02) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Traverse directories for files when type checking (#98) ([72b1c85f0](https://github.com/luau-lang/lute/commit/72b1c85f0), 2025-03-02) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Fix argument parsing: Properly handle `--` to separate files and script arguments (#90) ([1ebb12026](https://github.com/luau-lang/lute/commit/1ebb12026), 2025-02-26) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Implement TOML serdes std library (#79) ([b2cab3c8a](https://github.com/luau-lang/lute/commit/b2cab3c8a), 2025-02-24) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Upgrade Luau to 0.662. (#88) ([254d9502c](https://github.com/luau-lang/lute/commit/254d9502c), 2025-02-23) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Split some libraries from `std` into `batteries`. (#87) ([3f789b25e](https://github.com/luau-lang/lute/commit/3f789b25e), 2025-02-23) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Add various filesystem operations (#84) ([651ad53dc](https://github.com/luau-lang/lute/commit/651ad53dc), 2025-02-23) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Fix unicode codepoint serialization/deserialization (#80) ([c79e037ae](https://github.com/luau-lang/lute/commit/c79e037ae), 2025-02-23) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Freeze lute and std libs (#81) ([c6ae29cdc](https://github.com/luau-lang/lute/commit/c6ae29cdc), 2025-02-21) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Enable strict for `@std` and fix `@std/pp` in strict mode. (#73) ([7917eca36](https://github.com/luau-lang/lute/commit/7917eca36), 2025-02-19) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Improve Performance of `read` and `readfiletostring` Functions (#70) ([c7e7389ed](https://github.com/luau-lang/lute/commit/c7e7389ed), 2025-02-19) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Changed `@std/time` to use the new `setmetatable` type function. (#72) ([d1d2e1693](https://github.com/luau-lang/lute/commit/d1d2e1693), 2025-02-19) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Update ci.yml to rename task. (#69) ([b3ec2a394](https://github.com/luau-lang/lute/commit/b3ec2a394), 2025-02-11) · Lute's own build and CI.
- Nothing · Create a README.md (#68) ([4a16d8575](https://github.com/luau-lang/lute/commit/4a16d8575), 2025-02-11) · Lute's own docs.
- Nothing · Implement JSON serdes std library (#67) ([3ff41e798](https://github.com/luau-lang/lute/commit/3ff41e798), 2025-02-07) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Rename whimsical `luthier configure` subcommand to `luthier tune`. (#66) ([7f45e7795](https://github.com/luau-lang/lute/commit/7f45e7795), 2025-02-04) · Lute's own build and CI.
- Nothing · Add a Python support script for managing cmake and ninja in one place. (#65) ([c2257af3e](https://github.com/luau-lang/lute/commit/c2257af3e), 2025-02-04) · Lute's own build and CI.
- Nothing · Rename the project to `lute`. (#62) ([dfe09d37e](https://github.com/luau-lang/lute/commit/dfe09d37e), 2025-02-04) · Lute's own work.
- Nothing · Refactor `spawn` and `defer` to `vm` and `task` library. (#56) ([5a9fa68ac](https://github.com/luau-lang/lute/commit/5a9fa68ac), 2025-01-24) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Clean up `@lrt/fs`. (#57) ([f2b08b833](https://github.com/luau-lang/lute/commit/f2b08b833), 2025-01-24) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Add explicit support to `pp` for primitives. (#55) ([1289e39bc](https://github.com/luau-lang/lute/commit/1289e39bc), 2025-01-19) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · `table` and `vector` Libraries (#52) ([5980ff614](https://github.com/luau-lang/lute/commit/5980ff614), 2025-01-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Upgrade to the latest version of Luau. (#53) ([b1f290baa](https://github.com/luau-lang/lute/commit/b1f290baa), 2025-01-19) · Lute's own tests.
- Nothing · Fix build on Linux. (#54) ([5b554bad4](https://github.com/luau-lang/lute/commit/5b554bad4), 2025-01-19) · Lute's own build and CI.
- Nothing · Add initial `std/time` library with a `duration` type. (#50) ([e48f2b7c8](https://github.com/luau-lang/lute/commit/e48f2b7c8), 2025-01-19) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Switch `std/collections` and `std/task` libraries to luacase. (#51) ([a90846bac](https://github.com/luau-lang/lute/commit/a90846bac), 2025-01-05) · Lute's own runtime.
- Nothing · Refactor runtime libraries to be explicitly required. (#48) ([bc181279a](https://github.com/luau-lang/lute/commit/bc181279a), 2025-01-05) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add type definitions for array and dictionary types to std/collections. (#49) ([8b963f21f](https://github.com/luau-lang/lute/commit/8b963f21f), 2025-01-05) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Add an initial collections library. (#47) ([a077602fe](https://github.com/luau-lang/lute/commit/a077602fe), 2024-12-27) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Rename queijo executable to lrt. (#46) ([32635be6a](https://github.com/luau-lang/lute/commit/32635be6a), 2024-12-26) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Fixed writing files larger than 4kb and an issue with global temporary (#45) ([be720829f](https://github.com/luau-lang/lute/commit/be720829f), 2024-12-19) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Fixes for allocator/name table memory management and stack reservations (#44) ([1ed096dff](https://github.com/luau-lang/lute/commit/1ed096dff), 2024-12-19) · Lute's own runtime.
- Nothing · Add a simple validation for tasks in await/awaitAll (#43) ([b35899d07](https://github.com/luau-lang/lute/commit/b35899d07), 2024-12-19) · Lute's own runtime.
- Nothing · Implement locals in the parser and build a simple linter example with it. (#42) ([a3b3bc500](https://github.com/luau-lang/lute/commit/a3b3bc500), 2024-12-19) · Lute's own build and CI.
- Nothing · Added a simple definition for 'spawn' (#41) ([e3d668c5f](https://github.com/luau-lang/lute/commit/e3d668c5f), 2024-12-19) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Disable more stuff from external libraries (#40) ([8aa3a4663](https://github.com/luau-lang/lute/commit/8aa3a4663), 2024-12-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · A silly parallel sort example (#39) ([bdb6dba5e](https://github.com/luau-lang/lute/commit/bdb6dba5e), 2024-12-19) · Lute's own docs.
- Nothing · Clean up parse error reporting in luau library. (#38) ([0314fef07](https://github.com/luau-lang/lute/commit/0314fef07), 2024-12-19) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Add a luau library with support for parsing. (#32) ([41d243122](https://github.com/luau-lang/lute/commit/41d243122), 2024-12-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Do not use uv.h in a header since that brings Windows.h too broadly (#37) ([f152df275](https://github.com/luau-lang/lute/commit/f152df275), 2024-12-19) · Lute's own runtime.
- Nothing · Make sure the Runtime thread is responsible for removing Ref (#33) ([1d66d92dc](https://github.com/luau-lang/lute/commit/1d66d92dc), 2024-12-19) · Lute's own runtime.
- Nothing · Fix uninitialized activeTokens counter (#36) ([61c768b57](https://github.com/luau-lang/lute/commit/61c768b57), 2024-12-19) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Queijo does typechecking now (#34) ([c76f41f11](https://github.com/luau-lang/lute/commit/c76f41f11), 2024-12-19) · Lute's type checking; Anvil writes Luau without annotations.
- Nothing · Move libraries that we expect people to use to 'std' (#35) ([23bc6ce8b](https://github.com/luau-lang/lute/commit/23bc6ce8b), 2024-12-19) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Added helper ResumeToken and changed scheduler to be able to write async calls without tasks (#31) ([d59067296](https://github.com/luau-lang/lute/commit/d59067296), 2024-12-19) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · Split parts of queijo.cpp (#30) ([3bc736841](https://github.com/luau-lang/lute/commit/3bc736841), 2024-12-19) · Lute's own work.
- Nothing · Adding 'spawn' to create an async table interface to a module in a different VM (#29) ([c3db945b7](https://github.com/luau-lang/lute/commit/c3db945b7), 2024-12-19) · Lute's own runtime.
- Nothing · Implement readasync to read a file asynchronously in the libuv event loop (#28) ([cfc90579d](https://github.com/luau-lang/lute/commit/cfc90579d), 2024-12-18) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Switch async network requests to libuv work queue (#26) ([c32f7eac4](https://github.com/luau-lang/lute/commit/c32f7eac4), 2024-12-18) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · tweak file api once more to be more useful + fix w+ flags (#27) ([20c505027](https://github.com/luau-lang/lute/commit/20c505027), 2024-12-18) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · replace license with mit license, all contributors are roblox employees right now (#25) ([15aaafb23](https://github.com/luau-lang/lute/commit/15aaafb23), 2024-12-18) · Lute's own build and CI.
- Nothing · Example of async network requires with await library (#24) ([e4ed4e10e](https://github.com/luau-lang/lute/commit/e4ed4e10e), 2024-12-18) · Lute's own docs.
- Nothing · Switch libuv to be statically linked (#23) ([43f360987](https://github.com/luau-lang/lute/commit/43f360987), 2024-12-18) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Try building CI in parallel (#21) ([957bbafde](https://github.com/luau-lang/lute/commit/957bbafde), 2024-12-17) · Lute's own build and CI.
- Nothing · some trivial example scripts in examples (#22) ([f73b61755](https://github.com/luau-lang/lute/commit/f73b61755), 2024-12-17) · Lute's own docs.
- Nothing · Vendor dependencies with git-subrepo. (#20) ([ab6d3b480](https://github.com/luau-lang/lute/commit/ab6d3b480), 2024-12-17) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Try running CI in Debug configuration (#19) ([4773900a4](https://github.com/luau-lang/lute/commit/4773900a4), 2024-12-17) · Lute's own build and CI.
- Nothing · register require-by-string (#17) ([be803e3ac](https://github.com/luau-lang/lute/commit/be803e3ac), 2024-12-17) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · A way nicer way to resume an async operation (#18) ([897afb424](https://github.com/luau-lang/lute/commit/897afb424), 2024-12-17) · Lute's own work.
- Nothing · Implement the first pass at a filesystem api - open, close, writestring, readstring are all implemented (#15) ([4ab160cf2](https://github.com/luau-lang/lute/commit/4ab160cf2), 2024-12-17) · Lute's own tests.
- Nothing · Added Runtime library and async network request method (#16) ([be1362fdd](https://github.com/luau-lang/lute/commit/be1362fdd), 2024-12-17) · Lute's own runtime.
- Nothing · depend on Luau.CLI.lib for FileUtils and Require, remove copied FileUtils files (#14) ([5d8c22ba7](https://github.com/luau-lang/lute/commit/5d8c22ba7), 2024-12-17) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Setup a magic CMake policy to make 'set' work (#13) ([5f64ee72a](https://github.com/luau-lang/lute/commit/5f64ee72a), 2024-12-17) · Lute's own build and CI.
- Nothing · Setup a runtime loop that allows yielding in the evaluated file (#12) ([5bcf6b456](https://github.com/luau-lang/lute/commit/5bcf6b456), 2024-12-17) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · Add 'net' library with the first 'get' test method (#11) ([ee331555f](https://github.com/luau-lang/lute/commit/ee331555f), 2024-12-16) · Lute's own tests.
- Nothing · Add WolfSSL and configure cURL to use it (#10) ([ce54e7d93](https://github.com/luau-lang/lute/commit/ce54e7d93), 2024-12-16) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Check if CodeGen is available before initializing it (#9) ([0e3aab4ad](https://github.com/luau-lang/lute/commit/0e3aab4ad), 2024-12-16) · Lute's own runtime.
- Nothing · Do not build Luau tests of CLI (#8) ([5b1e664f4](https://github.com/luau-lang/lute/commit/5b1e664f4), 2024-12-16) · Lute's own build and CI.
- Nothing · Merge pull request #7 from aatxe/cmake-in-ci ([23cafb5af](https://github.com/luau-lang/lute/commit/23cafb5af), 2024-12-16) · Lute's own build and CI.
- Nothing · Not using ctest ([b3d1f8c10](https://github.com/luau-lang/lute/commit/b3d1f8c10), 2024-12-16) · Lute's own tests.
- Nothing · Submodule initialization ([e2d09f703](https://github.com/luau-lang/lute/commit/e2d09f703), 2024-12-16) · Lute's own build and CI.
- Nothing · Merge pull request #6 from aatxe/link-curl ([51c306e6d](https://github.com/luau-lang/lute/commit/51c306e6d), 2024-12-16) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Extra fix ([1d83c8a4d](https://github.com/luau-lang/lute/commit/1d83c8a4d), 2024-12-16) · Lute's own work.
- Nothing · Merge fix ([e6558b00d](https://github.com/luau-lang/lute/commit/e6558b00d), 2024-12-16) · Lute's own work.
- Nothing · Update and rename cmake-multi-platform.yml to ci.yml ([ba71736bd](https://github.com/luau-lang/lute/commit/ba71736bd), 2024-12-16) · Lute's own build and CI.
- Nothing · Create cmake-multi-platform.yml ([105c8cc6a](https://github.com/luau-lang/lute/commit/105c8cc6a), 2024-12-16) · Lute's own build and CI.
- Nothing · Merge remote-tracking branch 'remotes/origin/primary' into link-curl ([036d97baf](https://github.com/luau-lang/lute/commit/036d97baf), 2024-12-16) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Merge pull request #5 from aatxe/extern-folder ([2b13d09e5](https://github.com/luau-lang/lute/commit/2b13d09e5), 2024-12-16) · Lute's own work.
- Nothing · move vendored dependencies to extern folder ([715e25475](https://github.com/luau-lang/lute/commit/715e25475), 2024-12-16) · Lute's packages; step 10 weighs them with Wally and pesde.
- Nothing · Merge remote-tracking branch 'remotes/origin/primary' into link-curl ([0ea525f92](https://github.com/luau-lang/lute/commit/0ea525f92), 2024-12-16) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Add curl ([763ba4b42](https://github.com/luau-lang/lute/commit/763ba4b42), 2024-12-16) · Lute's network library off Roblox; Anvil's games use Roblox's.
- Nothing · Merge pull request #4 from aatxe/separate-libraries ([bc1d33a7a](https://github.com/luau-lang/lute/commit/bc1d33a7a), 2024-12-16) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · refactor into separate libraries per domain ([0c9ac1663](https://github.com/luau-lang/lute/commit/0c9ac1663), 2024-12-16) · Lute's tools for Luau syntax; Anvil reads Anvil.
- Nothing · update luau to 0.655 ([81f1ec87c](https://github.com/luau-lang/lute/commit/81f1ec87c), 2024-12-16) · Lute moves to a newer Luau; Anvil's tests build their own (`tools/build-luau.sh`).
- Nothing · Merge pull request #1 from aatxe/tweak-builds ([b86f2aded](https://github.com/luau-lang/lute/commit/b86f2aded), 2024-12-16) · Lute's own build and CI.
- Nothing · 1. Cmake now produces compile_commands by default 2. Queijo.lib now links in Lua.VM 3. simple registration functions for loading the queijo runtime ([d7ac3e734](https://github.com/luau-lang/lute/commit/d7ac3e734), 2024-12-15) · Lute's own build and CI.
- Nothing · Merge pull request #2 from aatxe/vvijay-link-libuv ([d45f1d9d6](https://github.com/luau-lang/lute/commit/d45f1d9d6), 2024-12-16) · Lute's standard library off Roblox; Anvil's games use Roblox's.
- Nothing · Merge pull request #3 from aatxe/windows-build-fix ([d392218a3](https://github.com/luau-lang/lute/commit/d392218a3), 2024-12-16) · Lute's own build and CI.
- Nothing · Fix a missing include for building on Windows ([1ce1bf016](https://github.com/luau-lang/lute/commit/1ce1bf016), 2024-12-16) · Lute's own build and CI.
- Nothing · link libuv in cmake ([a74e090df](https://github.com/luau-lang/lute/commit/a74e090df), 2024-12-16) · Lute's own build and CI.
- Nothing · bringing in fileutils from luau and a shim for executing a file as luau ([297c20693](https://github.com/luau-lang/lute/commit/297c20693), 2024-10-22) · Lute's system library off Roblox; Anvil's games use Roblox's.
- Nothing · set up cmake ([324cc18fc](https://github.com/luau-lang/lute/commit/324cc18fc), 2024-10-19) · Lute's own build and CI.
- Nothing · add clang-format from luau ([0287dc7e6](https://github.com/luau-lang/lute/commit/0287dc7e6), 2024-10-19) · Lute's own build and CI.
- Nothing · add BSD 2-clause LICENSE ([a47d74499](https://github.com/luau-lang/lute/commit/a47d74499), 2024-10-19) · Lute's own build and CI.
- Nothing · .gitignore ([32ecc718c](https://github.com/luau-lang/lute/commit/32ecc718c), 2024-10-19) · Lute's own build and CI.
- Nothing · initialize repo with luau submodule ([5dc993ba8](https://github.com/luau-lang/lute/commit/5dc993ba8), 2024-10-19) · Lute's own build and CI.
