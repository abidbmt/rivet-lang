# Fast code, pools and profilers: every library in the collection for pains 36, 38 and 39

Read on 2026-12-14. Pain 36: "Fast code means awkward rewrites: locals cached by hand, one list per field, no closures in hot loops." Pain 38: "Many small tables mean collector pauses." Pain 39: "Slow code is invisible until you profile it." The census ([census.md](census.md)) puts 49 projects under pain 36, 9 under pain 38 and 17 under pain 39: 75 in all. 35 ran, each on the same job as its rivals, on Roblox and off it, beside the same job by hand and in Rivet. The other 40 were read; [the rest](#the-rest-read-and-not-run) says why each was not run.

The answer first:

- **Fast code: Rivet's swarm ties for the shortest of the 16 forms and, since step 12, runs faster than the code by hand that beats every library.** 50,000 mobs move, burn, die and respawn ([bench/targets](../bench/targets/README.md#entities-swarm)). Rivet's `entity struct` form is 46 lines of game code; djecs is 46 too, jecs 60, the target by hand 68, rblx-ecs 77. On Roblox Rivet runs a step in 1.524 ms against the target's 1.751 in the same hour. On the day the libraries ran, the target took 1.21 ms and the fastest library, jecs, 1.56; pepecs 1.64, ecr-ts 1.70, ecr 1.74. Off Roblox b226 to matter took 8 to 88 times the target, and anatta and stitch ran past the 120 seconds a task may take.
- **Schedulers: 20 systems a frame cost 1.4 µs in one loop by hand, 6.9 µs as Rivet `on`s, and 34 to 68 µs in the 7 schedulers, on Roblox.** Rivet's 0.22 µs a handler over a plain connection buys what no scheduler gives: a stop names the Rivet line and the `on`, a slow run is reported, and the MicroProfiler shows the handler's name. rubine's own tasks stop on every frame (`attempt to index nil with number`): it sets a component to `nil` and reads it back ([rubine.luau#L194](https://github.com/Mark-Marks/rubine/blob/a55033178b645c399f60d1908063b90f9ec06f9f/lib/rubine.luau#L194)).
- **A system that stops: every scheduler skips that one system and goes on; matter, topo-runtime and planck then hide the same error for 10 seconds.** Only one loop by hand, and rubine, lose the 15 systems after the stop for that frame.
- **Hooks, which keep a system's state for it so it needs no closure, cost 4.5 to 6.7 µs a system on Roblox; the same state by hand costs 0.09 to 0.12.** topo-hooks does not load at all: it requires topo-runtime's `src`, and topo-runtime 0.8.0 ships only `lib`.
- **Small tables: Rivet's `entity struct` beats every pool, and its plain `struct` costs what a new table costs.** 10,000 bullets, 500 replaced a frame, on Roblox: an entity struct 484 µs a frame, 1 frame in 100 slower than 765; the old table reused by hand 587 and 974; the best pool, create-pool, 684 and 1,008; a new table by hand 1,005 and 1,608; Rivet's struct in a list 1,063 and 3,029. Two pools are slower than no pool, 2,562 and 3,305 µs: they search a list on every return.
- **Parts: a pool that moves parts out of sight is 3 to 6 times cheaper than `Instance.new` and `Destroy`, and Rivet has none.** 100 fired and 100 gone a frame: moved with `BulkMoveTo` by hand 343 µs, @rbxts/objectcache 395, create-pool 636; `Instance.new` and `Destroy` 2,007, Rivet's `Part(...)` and `Destroy` 1,841. @rbxts/instance-cache takes back no part at all: its `Return` refuses every Instance.
- **Profilers: Rivet already times every handler, at the cost of `os.clock` and `debug.profilebegin` by hand.** Measuring one system on Roblox costs 0.09 µs with `debug.profilebegin`, 0.13 with `os.clock` by hand, 0.10 with tracy-luau (outside Studio it is `debug.profilebegin`), 0.84 with Lori, 1.8 to 1.9 with jabby and ebba, and 2.7 with gorp. In a Studio playtest tracy-luau records 400 bytes a frame for 20 zones and sends them to its viewer through a bridge on the developer's machine; no library names a Rivet line.
- **Parallel code: 8 libraries put work on Actors, and none could run here.** A Luau execution task runs no Script, so no Actor; each was read.
- **Reliability is thin outside jecs.** jecs has 55 authors, 75 commits in the last year and CI that runs 5,269 lines of tests. Of the 6 pools that ran and have a repository, only GoodPool has tests, and no CI runs them. Of the profilers that ran, tracy-luau alone has tests that CI runs; jabby is the most used, with 5,362 npm downloads a month.

How it was measured. Each library runs from its own code at the commit or npm version read, bundled with the job into one Luau file ([bench/README.md](bench/README.md)), off Roblox with Luau 0.750 (interpreted and native) and as a Luau execution task on the test place, built with `bundle.py --roblox`. Nothing is saved there. Rivet's rows are the Luau that `rivet luau` writes at -O1 from a Rivet program beside the bench, at main `a748858`. Times on Roblox are from one task for schedulers, hooks and profilers, and the middle of three tasks for pools, whose frames vary more from server to server (one of the three ran every form 1.2 to 2.9 times slower). The swarm's numbers are bench/targets', not run again.

## Fast code (pain 36)

### The swarm

The job, from step 11 ([bench/targets/swarm](../bench/targets/swarm/)): 50,000 mobs; a mob moves unless frozen and turns back past an edge; a burning mob loses 1 health a step until its fire ends; the dead are removed and as many spawn. Each form is written as its library's documentation writes the fastest way. "Lines" are the form's game code: everything above its timing loop, and the world's setup inside it, without blank lines, comments or the constants every form shares.

| Form | Lines | ms a step on Roblox | interpreted | native |
|---|---|---|---|---|
| **Rivet**, `entity struct Mob`, step 12 ([main.rivet](../bench/targets/swarm/main.rivet)) | 46 | 1.524, target 1.751 the same hour | 1.107, target 1.216 | 0.258, target 0.290 |
| target, by hand: four groups, one list per field | 68 | 1.21 | 1.63 | 0.354 |
| jecs, cached queries walked by archetype | 60 | 1.56 | 2.08 | 0.609 |
| pepecs | 60 | 1.64 | 2.14 | 0.688 |
| ecr-ts | 54 | 1.70 | 2.19 | 0.576 |
| ecr | 54 | 1.74 | 2.27 | 0.563 |
| by hand, one list per field in order | 59 | 2.37 | 3.17 | 1.61 |
| b226 | 50 | | 12.4 | 7.19 |
| djecs | 46 | | 17.0 | 10.4 |
| ecs-lite | 48 | | 42.3 | 25.2 |
| rblx-ecs | 77 | | 51.8 | 31.4 |
| alloyecs | 50 | | 72.1 | 50.5 |
| matter 0.8.4 (ukendio) | 51 | | 138 | 121 |
| matter 0.9.0-beta.0 (matter-ecs) | 51 | | 143 | 116 |
| anatta | 52 | past 285 ms a step | needs Roblox | |
| stitch | 49 | past 285 ms a step | needs Roblox | |

The rows below the target are bench/targets' step 11 ([off.out](../bench/targets/swarm/off.out), [roblox.out](../bench/targets/swarm/roblox.out)); Rivet's row is step 12 ([step12.out](../bench/targets/swarm/step12.out)), where the target ran slower than on the day before. The same burning system, in jecs and in Rivet:

```lua
for _, archetype in burning:archetypes() do
	local columns = archetype.columns_map
	local healths, ends, entities = columns[Health], columns[Burning], archetype.entities
	for row = 1, #entities do
		local h = healths[row] - 1
		healths[row] = h
		if h <= 0 then
			table.insert(dead, entities[row])
		elseif now >= ends[row] then
			table.insert(ended, entities[row])
		end
	end
end
for _, e in ended do
	world:remove(e, Burning)
end
```

```rivet
if let ends = mob.burning {
    mob.health -= 1
    if mob.health <= 0 {
        Mob.remove(mob)
        dead += 1
    } else if now >= ends {
        mob.burning = nil
    }
}
```

jecs asks for the columns by hand and for changes to wait until the query is done; Rivet's compiler keeps mobs in groups by `burning` and `frozen`, as the target does by hand, and walks each group with those known (decisions.md, 2026-12-14).

### Schedulers

The job ([bench/systems.luau](bench/systems.luau), [bench/systems.rivet](bench/systems.rivet), run by [bench/systems.sh](bench/systems.sh), output in [bench/systems.out](bench/systems.out)): 20 named systems on one frame event, each adding 1 to a count, 500 frames, the middle of 9 runs. Each scheduler is set up as its README sets it up. The frame event is a stand-in with `Connect`, the same for every form, so only the scheduler's own cost differs; on Roblox, Roblox's own `BindableEvent` costs 5.26 µs to fire to 20 connections and 0.53 µs to one connection that calls the 20.

| Form | µs a frame of 20, on Roblox | a system | interpreted | native |
|---|---|---|---|---|
| By hand, one loop over 20 functions | 1.38 | 0.069 | 1.00 | 0.95 |
| By hand, a connection each | 2.50 | 0.125 | 1.52 | 1.49 |
| **Rivet**, `on RunService.Heartbeat \|dt\| { ... }` 20 times | 6.90 | 0.345 | 6.43 | 5.32 |
| [rubine](https://github.com/Mark-Marks/rubine/tree/a55033178b645c399f60d1908063b90f9ec06f9f), each system an entity of one, queried | 33.63 | 1.682 | 20.87 | 19.94 |
| rubine's own tasks in a phase | stops every frame | | stops | |
| topo-runtime 0.8.0 (@rbxts), a `schedule` step each | 45.30 | 2.265 | 23.50 | 25.05 |
| [planck](https://github.com/YetAnotherClown/planck/tree/c0c61804f7b2865405036adeb3ed0dac752b31f5), a phase on the event | 48.25 | 2.413 | 27.87 | 28.25 |
| jecs-topo-runtime 0.0.3 (@rbxts), `Loop` | 54.88 | 2.744 | 28.89 | 30.21 |
| [matter](https://github.com/matter-ecs/matter/tree/f31981ba5dbc481f637c08e9fa3765419d566501) 0.9.0-beta.0, `Loop` | 54.97 | 2.749 | 31.83 | 29.76 |
| @rbxts/matter 0.8.5, `Loop` | 60.20 | 3.010 | 49.04 | 34.18 |
| [matter](https://github.com/ukendio/matter/tree/d37078ce9b4eb6171f46acbe0c0fca55472a640c) 0.8.4 (ukendio), `Loop` | 68.29 | 3.414 | 41.33 | 36.09 |

Rivet's `on` is a connection that runs its body in `xpcall`, reads `os.clock` before and after for the slow warning, and wraps it in `debug.profilebegin`; the profilers below price those parts at 0.13 and 0.09 µs, which is its 0.22 µs over a plain connection. A scheduler runs each system in `xpcall` or `pcall` too, and keeps more: matter a `debug.profilebegin` per system, timings for its debugger, and the hook state of every system.

**A stop.** System 5 of 20 errors on frame 3 of 6 ([bench/systems-stop.rivet](bench/systems-stop.rivet) for Rivet). On Roblox, what each told the game:

| Form | Systems run, frames 1 to 6 | What the game is told |
|---|---|---|
| By hand, one loop | 20, 20, 4, 20, 20, 20 | the error and the line, once |
| By hand, a connection each | 20, 20, 19, 20, 20, 20 | the error and the line, once |
| **Rivet** | 20, 20, 19, 20, 20, 20 | `systems-stop.rivet:19: out of ammo`, `at systems-stop.rivet:19`, ``in the `on` at systems-stop.rivet:17`` |
| matter (both), @rbxts/matter, jecs-topo-runtime, topo-runtime | 20, 20, 19, 20, 20, 20 | the error with the system's name, then a warning: "The above error will be suppressed for the next 10 seconds" |
| planck | 20, 20, 19, 20, 20, 20 | the error, then "Error occurred in system 'system5', this error will be ignored for 10 seconds" |
| rubine, systems of one entity | 20, 20, 4, 20, 20, 20 | the error, once |

**Hooks.** Each system calls a hook every frame: `useThrottle(0.5)`, which says yes once per half second, or `useChange({ k })`, which says yes when its value changed (here every 10 frames). The state lives in the scheduler, keyed by the system and the line that called the hook.

| Hook | µs a frame of 20, on Roblox | a system | interpreted | native |
|---|---|---|---|---|
| By hand: a time kept per system | 2.44 | 0.122 | 2.41 | 2.46 |
| By hand: a value kept per system | 1.82 | 0.091 | 1.04 | 1.10 |
| `useThrottle`, jecs-topo-runtime 0.0.3 | 90.52 | 4.526 | 48.46 | 46.30 |
| `useThrottle`, matter 0.9.0-beta.0 | 104.96 | 5.248 | 47.41 | 50.62 |
| `useThrottle`, matter 0.8.4 (ukendio) | 112.30 | 5.615 | 55.94 | 56.30 |
| `useThrottle`, planck's matter hooks plugin | 122.49 | 6.125 | 65.41 | 65.02 |
| `useChange`, [matter-hooks](https://github.com/lasttalon/matter-hooks-types/tree/a67e827aa9fb3acd35e3562dc4a72879b67be66e) (lasttalon) | 104.33 | 5.216 | 65.79 | 55.67 |
| `useChange`, jecs-hooks 0.0.2 (@rbxts) | 124.89 | 6.244 | 77.30 | 74.56 |
| `useChange`, pretty-matter-hooks 0.12.3 (@rbxts) | 133.74 | 6.687 | 89.96 | 75.78 |
| `useThrottle` and `useChange`, topo-hooks 0.5.1 (@rbxts) | does not load: `src is not a valid member of topo-runtime` | | | |

Every hook fired as often as by hand: 20 times in 500 frames for the throttle, 1,020 for the change. Two traps: planck's documentation writes `MatterHooks.new()` ([matter_hooks.md#L79](https://github.com/YetAnotherClown/planck/blob/c0c61804f7b2865405036adeb3ed0dac752b31f5/docs/plugins/matter_hooks.md#L79)), but the module exports `MatterHooks.Plugin` ([init.luau#L168-L175](https://github.com/YetAnotherClown/planck/blob/c0c61804f7b2865405036adeb3ed0dac752b31f5/src/planck_matter_hooks/src/init.luau#L168-L175)); and matter-hooks keys its state on the copy of Matter it requires, so its hooks fire only in that copy's `Loop`.

## Small tables (pain 38)

### Tables

The job ([bench/pools.luau](bench/pools.luau), [bench/pools.rivet](bench/pools.rivet), [bench/pools.sh](bench/pools.sh), [bench/pools.out](bench/pools.out)): 10,000 bullets live, each `{ x, z, vx, vz, life }`; every frame each moves and ages, and the 500 whose life ends are replaced by a new one or one from the pool. 600 frames are timed after 60 untimed. Before each form the collector finishes what the form before left: a full collection off Roblox, and on Roblox, where a script cannot ask for one, two seconds of frames. "1 in 100" is the frame that 6 of the 600 are slower than: the collector's pauses.

| Form | Median frame on Roblox, µs | 1 in 100 slower than | interpreted | native |
|---|---|---|---|---|
| **Rivet: an `entity struct Bullet`** | 484 | 765 | 488 | 120 |
| By hand: the old table reused | 587 | 974 | 666 | 678 |
| [create-pool](https://github.com/sap0bombado/create-utils/tree/b64657a7a77d862ab617c75dd1329abb45aa9bb5/lib/create-pool) (create-utils) | 684 | 1,008 | 797 | 782 |
| [@rbxts/allocator](https://github.com/Velover/allocator-package-rbxts/tree/77124b5ece87a784a465c4c9dec2f615f2a36663) 1.1.2, `ManualObjectPool` | 779 | 1,141 | 869 | 840 |
| [GoodPool](https://github.com/thecogumeta/goodpool/tree/87d5f1db7796355f30610b73f0c88f1ecdad1c80) | 792 | 1,240 | 782 | 783 |
| By hand: a new table | 1,005 | 1,608 | 971 | 944 |
| **Rivet: a `struct Shot` in a list** | 1,063 | 3,029 | 847 | 517 |
| [@rbxts/object-pool](https://github.com/KrissStyle/rbxts-object-pool/tree/02621a28613a39f77d3fb4c88c32db5ac258ab50) 1.1.0, `ObjectPool` | 2,562 | 4,561 | 2,479 | 2,434 |
| @rbxts/allocator 1.1.2, `ObjectPool` | 3,305 | 5,696 | 3,062 | 3,169 |

Every form ends with the same sum, -1.300. Rivet's entity struct keeps each field as a column and reuses a removed bullet's slot, so it makes no table in a frame. A Rivet `struct` is a table like one made by hand, and a game that makes them by the hundred each frame pays what a new table costs; 1 frame in 100 took 2.8 times its median, the widest spread here. object-pool's `ObjectPool` and allocator's `ObjectPool` search a list on every return: `table.find(self.active, object)` ([ObjectPool.lua line 87](https://www.npmjs.com/package/@rbxts/object-pool/v/1.1.0), in `out/`) and `table.find(_used_instances_list_, _instance)` (allocator `out/init.luau` line 89), so a return costs more the more bullets are out. Allocator's `ObjectPool` also hands each call a thread it reuses.

### Parts

The job, on Roblox only, since Parts are Roblox's own: each frame 100 bullets are fired as anchored Parts and the 100 fired 30 frames before go, so 3,000 are out at once; a frame is timed with whatever a pool puts off to the end of it.

| Form | µs a frame on Roblox |
|---|---|
| By hand: a list, moved out of sight with `workspace:BulkMoveTo` | 343 |
| @rbxts/objectcache 1.0.0 | 395 |
| [ObjectCache](https://github.com/Pyseph/ObjectCache/tree/5775fc7a9272ab52a32e363789bd36e1dfa750ed) (Pyseph) | 610 |
| @rbxts/allocator, `ManualObjectPool` | 625 |
| create-pool | 636 |
| By hand: a list, each moved out of sight | 673 |
| @rbxts/object-pool, `InstancePool` | 851 |
| [PartCache](https://github.com/synergence/part-cache/tree/a40205094a0f03f63fc6aa1c25ad2d00389c0894) (synergence) | 922 |
| GoodPool, `forInstance` | 1,332, and 100 more parts left in sight |
| @rbxts/allocator, `ObjectPool` | 1,485 |
| **Rivet: `Part(Anchored: true, ...)` and `part.Destroy()`** | 1,841 |
| By hand: `Instance.new` and `Destroy` | 2,007 |
| By hand: `Clone` and `Destroy` | 2,428 |
| @rbxts/instance-cache 0.1.0-ts.0 | 2,636, and no part ever taken back |

ObjectCache and @rbxts/objectcache move parts to `CFrame.new(2^24, 2^24, 2^24)` with one `BulkMoveTo` a frame ([init.luau#L3-L12](https://github.com/Pyseph/ObjectCache/blob/5775fc7a9272ab52a32e363789bd36e1dfa750ed/src/init.luau#L3-L12)). GoodPool leaves a returned part where it was until it is taken again, and its reset runs then. @rbxts/instance-cache's `Return` begins `if typeof(_instance) == "Instance" then return false end` (`dist/init.lua` line 68), so every part is cloned anew and none is taken back; the package is deprecated on npm. PartCache searches its list of parts out on every return.

## Profilers (pain 39)

The job ([bench/profilers.luau](bench/profilers.luau), [bench/profilers.sh](bench/profilers.sh), [bench/profilers.out](bench/profilers.out)): 20 systems a frame, each 30 multiplications, each measured the way the library's README measures one; 1,000 frames, the middle of 9 runs. The cost is what measuring adds to a system. Off Roblox the stand-in plays a Studio playtest, where tracy-luau and Lori record; on Roblox it is a live server.

| Form | µs a system more than the work, on Roblox, a live server | interpreted, Studio | native, Studio | What it keeps |
|---|---|---|---|---|
| `debug.profilebegin(name)` and `debug.profileend()` | 0.091 | 0.015 | -0.010 | the MicroProfiler's bars, when someone opens it |
| [tracy-luau](https://github.com/JustChooseAndrew/tracy-luau/tree/98fb5e908c4ccd061903e9959954d61077a21162), `ZoneBegin(name)` and `ZoneEnd()` | 0.096 | 0.242 | 0.208 | live: nothing but the MicroProfiler's bars. Studio: 400 bytes a frame, sent every 0.25 s to its bridge |
| By hand: `os.clock()` before and after, a total per system | 0.127 | 0.110 | 0.081 | a total per system |
| [Lori](https://github.com/KYRORBLX/Lori/tree/7377a2add0d7e6cb1c44129c3e8c4e5f39b5b91d), `local done = lori:time(scope, name)`, `done()` | 0.837 | 0.489 | 0.638 | a trace of a call past 8 ms only |
| ebba 0.2.5 (@rbxts), `scheduler:run(id, fn)` | 1.787 | 0.987 | 1.123 | the last 50 frames of each system |
| [jabby](https://github.com/alicesaidhi/jabby/tree/e7f5df6f56cd98cbede224b13dfcf7f40d2075f0) 0.5.1 (@rbxts), `scheduler:run(id, fn)` | 1.886 | 1.034 | 1.335 | the last 50 frames of each system |
| [gorp](https://github.com/ReturnedTrue/gorp-ts/tree/b336a8fb62a13368619f3f5f87620a4fd96d010e) (gorp-ts), `scheduler:system(name, fn)`, `scheduler:finish()` each frame | 2.723 | 1.278 | 1.229 | a rolling average of 50 per system |

The work alone costs 5.79 µs a frame of 20 on Roblox. tracy-luau checks `RunService:IsStudio()` as it loads; outside Studio its `ZoneBegin` is `debug.profilebegin` ([init.luau#L332-L335](https://github.com/JustChooseAndrew/tracy-luau/blob/98fb5e908c4ccd061903e9959954d61077a21162/src/Tracy/init.luau#L332-L335)). In Studio it writes each zone into a buffer and, on Heartbeat, posts the buffer over `HttpService` to `tracy-roblox-bridge` at 127.0.0.1, which feeds the Tracy viewer; the stand-in answered those requests here, and sending 3,516 KB took 2.0 to 4.3 ms of the game's time off Roblox. jabby keeps each system's last 50 frames by `table.insert(frames, 1, frame)` and `table.remove(frames, 51)`, a new table and a shift of 50 on every run (`out/jabby/server/scheduler.luau` lines 138-139). gorp starts a thread on every repeat of a system's name, `task.spawn(assert, ...)`, to warn of a name used twice in a frame ([scheduler.luau#L66-L70](https://github.com/ReturnedTrue/gorp-ts/blob/b336a8fb62a13368619f3f5f87620a4fd96d010e/src/bundled/gorp/server/scheduler.luau#L66-L70)). jabby, ebba and gorp also show worlds and systems in a window on the client; Lori is a client overlay with graphs and live rows.

Rivet's answer is built in (language.md): every handler, timer, `spawn` and remote that can't wait is timed, a run past 4 ms says `slow: the remote crunch ran 17.6 ms in one go (a frame has 16.7 ms)` once in 30 seconds, the MicroProfiler shows it by the same name, and `rivet profile` reads a Studio Script Profiler export in Rivet's names and lines. Its cost is the `os.clock` and `debug.profilebegin` rows above, paid inside every `on`.

## The rest: read and not run

**Parallel code (pain 36), 8 libraries.** Each makes Actors, clones a worker Script into each, and sends it work with `Actor:SendMessage`, or in the parallel-worker packages a `BindableEvent` inside the Actor (`Worker.model.json`): [luau-thread](https://github.com/ReturnedTrue/luau-thread/tree/fbccedab44b1402e261c1ad088a41b5decc8c6dc) ([init.lua#L43-L63](https://github.com/ReturnedTrue/luau-thread/blob/fbccedab44b1402e261c1ad088a41b5decc8c6dc/src/init.lua#L43-L63)) and @rbxts/luau-thread-fixed 1.0.1, another port of the same library, [rbxts-coro](https://github.com/Deepsn/rbxts-coro/tree/89fde11657fe3d94b0af4c0b7cdaac80c87a2b9b) ([index.ts#L14-L20](https://github.com/Deepsn/rbxts-coro/blob/89fde11657fe3d94b0af4c0b7cdaac80c87a2b9b/src/index.ts#L14-L20)), @rbxts/roblox-parallel-worker 0.0.1-ts.1 and @rbxts/parallelworker 0.0.1-ts.1 (the same code; only `package.json` differs), [weave](https://github.com/artzified/weave/tree/89c5b31e120a236eb15437703ce052ea4699e190) ([actor-pool.luau#L50-L98](https://github.com/artzified/weave/blob/89c5b31e120a236eb15437703ce052ea4699e190/src/actor-pool.luau#L50-L98)), [paralib](https://github.com/bajsucks/paralib/tree/ab86972d566ca28e341cf1494af75f8ef7e5fd27) ([init.luau#L93-L100](https://github.com/bajsucks/paralib/blob/ab86972d566ca28e341cf1494af75f8ef7e5fd27/src/init.luau#L93-L100)) and [PLua](https://github.com/rodrick160/PLua/tree/86c07673418ae5dc3711a05a691610552572cfb7) ([init.lua#L77](https://github.com/rodrick160/PLua/blob/86c07673418ae5dc3711a05a691610552572cfb7/src/init.lua#L77)). Results come back through a `BindableEvent`, which copies them, or, in paralib and PLua, a `SharedTable`. None can run in a Luau execution task: checked on 2026-12-14 with an Actor and a Script under it, built with Rojo and sent as the task's binary input, the Script never ran, `task.desynchronize()` said it "may only be called from a script that is a descendant of an Actor", and `script` is nil in a task.

**Other ECS (pain 36), 7.** As bench/targets found: [PludECS](https://github.com/CenturionCodes/PludECS/tree/0eb4f40ccbd83d8baeb1a510927b2b45f3532ebb)'s query gives one component's values without their entities, so a system cannot write back; @rbxts/jade 0.0.1-beta.2's `World:query()` is `todo()`. [toucan](https://github.com/OverlineJunior/toucan/tree/a64143eca3abe60d942cc9a7f1abd8beb4557d48) ("favoring developer experience over raw performance", in alpha), [covenant](https://github.com/cuberootmctoasted/covenant/tree/f69a7ded55a4bae0206643907588a3f757c758fe), @rbxts/flamecs 0.1.0-rc.11, @rbxts/easy_jecs 2.2.12 (deprecated on npm) and @rbxts/jecs-world 1.0.0 query through jecs, timed above.

**jecs helpers (pain 36), 5.** [hammer](https://github.com/Mark-Marks/hammer/tree/666baf4b26dddcc6c0ebd6b1e3573e2c0175575a) (command buffer, observers, refs, collect, intervals), [jecs-utils](https://github.com/PepeElToro41/jecs-utils/tree/98f4c4879b456e4562efe420dc21a886ddac85d6), [jecs-addons](https://github.com/NormalDuck/jecs-addons/tree/914df270405024092b62be17641059a823f80e9a) (collect, observers, refs), @rbxts/jecs-relations 0.2.1 and @rbxts/jecs-braces 1.0.2 (a scheduler, a replicator and a predictor). They add ways to use jecs, and its speed is jecs'.

**Sending a world to clients (pain 36), 5.** @rbxts/matter-sync 0.4.0, [replecs](https://github.com/PepeElToro41/replecs/tree/ef458702d6dfb7af84267b18f74a30169d944aef), [duplecs](https://github.com/demi-dog/duplecs/tree/06085a5b7d4014e0e1da251069612a5bda21c12c), [feces](https://github.com/neond00m/feces/tree/920f502bfc95fb404f08e4dfaed808f8568363dd) and its port [feces-ts](https://github.com/NormalDuck/feces-ts). Their job is remotes, read beside every rival in [remotes.md](remotes.md).

**Also pain 36.** [CullThrottle](https://github.com/boatbomber/CullThrottle/tree/65398ff9916fbed13718dceb5ddace6a02a369c3) and its port CullThrottle-TS run on the client: given every object that wants a small effect each frame, they hand back the ones worth updating, the nearest first, cut off by a time budget. A game in a Luau execution task has no camera. [matter-bootstrap](https://github.com/cmumme/matter-bootstrap/tree/718ea0965f395f18177e8d2004381135af0ed628) starts a Matter world with hot reloading, its debugger and replication; it says it is under rework, and has no license file.

**Pools (pain 38), 1.** [flamework-instance-pooling](https://github.com/R-unic/flamework-instance-pooling/tree/abfc1e0361dedfd4e2a45d4cc35a8d83d2b6253e) is a Flamework component (`@Component`, [instance-pool.ts#L2](https://github.com/R-unic/flamework-instance-pooling/blob/abfc1e0361dedfd4e2a45d4cc35a8d83d2b6253e/src/instance-pool.ts#L2)) and needs Flamework's transformer to build; it has no license file.

**Profilers (pain 39), 11.** Studio plugins and overlays, which a game does not call: [scriptbench](https://github.com/AsynchronousAI/scriptbench/tree/f58e09e062543292067f9bfc3f9a88bce687d7d6) and [rbx-bench](https://github.com/XoifaiI/rbx-bench/tree/6bc76c28a400236fc95e2ca0da6c5562f3517366) time functions against each other in Studio; [FPS-Doctor](https://github.com/Rupiahkuat/FPS-Doctor) audits collisions and shadows; [heatmap-optimizer-plugin](https://github.com/mattydou/heatmap-optimizer-plugin) maps heavy regions of a map, and has no license, so it is only counted; @rbxts/toucan-debugger 1.1.0 shows toucan's entities; @rbxts/rofraps 1.2.7 and [CeiveImOverlay](https://github.com/JakeyWasTaken/CeiveImOverlay) draw frame rates and rows on screen. [PacketProfiler](https://github.com/Pyseph/PacketProfiler/tree/f494c9aed9584dccffdf43b9cea3df8c1b3198f5) shows remote traffic frame by frame, and [RemotePacketSizeCounter](https://github.com/PysephWasntAvailable/RemotePacketSizeCounter) weighs a remote's values; it is ported (MIT) in bench/targets' snapshot. [gorp-ecr-ts](https://github.com/ReturnedTrue/gorp-ecr-ts/tree/3e16ad9e6cdb28e1b0a2858a575eba7ad05ff488) connects gorp to ecr. [RuntimeGameExplorer](https://github.com/TylerAtStarboard/RuntimeGameExplorer) holds a README and no code or license. alicesaidhi/jabby is @rbxts/jabby's repository, run above.

## Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders, or TypeScript for the roblox-ts packages. Bug fixes are commits whose message says fix; npm downloads are the last month's.

**ECS and schedulers (pain 36), those that ran**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Ukendio/jecs](https://github.com/Ukendio/jecs) | 29,899 | 5,269 | MIT | 2026-12-04 | 75 | 55 | 106 of 818 | yes |  |  |
| [PepeElToro41/pepecs](https://github.com/PepeElToro41/pepecs) | 7,968 | 11,132 | MIT | 2026-10-09 | 38 | 2 | 9 of 37 | none |  |  |
| [ReturnedTrue/ecr-ts](https://github.com/ReturnedTrue/ecr-ts) | 1,769 | 0 | MIT | 2025-05-21 | 0 | 1 | 2 of 19 | none |  | 117 |
| [centau/ecr](https://github.com/centau/ecr) | 1,960 | 3,891 | MIT | 2026-09-03 | 6 | 5 | 25 of 235 | yes |  |  |
| [hardlyardi/b226](https://github.com/hardlyardi/b226) | 3,461 | 2,912 | MIT | 2026-04-30 | 4 | 2 | 2 of 25 | yes | no longer maintained |  |
| [@rbxts/djecs](https://www.npmjs.com/package/@rbxts/djecs) | npm only | | | 2024-06-20 (0.1.0) | | | | |  | 25 |
| [danemalloy/ecs-lite](https://github.com/danemalloy/ecs-lite) | 617 | 0 | MIT | 2025-08-01 | 0 | 1 | 4 of 18 | none |  | 37 |
| [@rbxts/rblx-ecs](https://www.npmjs.com/package/@rbxts/rblx-ecs) | npm only | | | 2025-12-18 (1.3.2) | | | | |  | 63 |
| [LithHash/AlloyECS](https://github.com/LithHash/AlloyECS) | 622 | 452 | MIT | 2026-06-18 | 27 | 1 | 4 of 25 | none |  |  |
| [matter-ecs/matter](https://github.com/matter-ecs/matter) | 4,197 | 1,835 | MIT | 2024-11-24 | 0 | 35 | 50 of 345 | yes |  |  |
| [ukendio/matter](https://github.com/ukendio/matter) | 2,016 | 721 | MIT | 2024-10-04 | 0 | 43 | 9 of 610 | yes |  | 448 |
| [@rbxts/anatta](https://www.npmjs.com/package/@rbxts/anatta) | npm only | | | 2022-05-05 (0.0.0-a-ts) | | | | |  | 27 |
| [@rbxts/stitch](https://www.npmjs.com/package/@rbxts/stitch) | npm only | | | 2022-04-06 (1.0.5) | | | | |  | 132 |
| [YetAnotherClown/planck](https://github.com/YetAnotherClown/planck) | 3,329 | 1,096 | MIT | 2026-09-24 | 22 | 9 | 21 of 105 | none |  |  |
| [Mark-Marks/rubine](https://github.com/Mark-Marks/rubine) | 497 | 0 | MIT | 2026-08-25 | 7 | 4 | 29 of 74 | no |  |  |
| [@rbxts/topo-runtime](https://www.npmjs.com/package/@rbxts/topo-runtime) | npm only | | | 2024-12-16 (0.8.0) | | | | |  | 190 |
| [@rbxts/topo-hooks](https://www.npmjs.com/package/@rbxts/topo-hooks) | npm only | | | 2024-11-16 (0.5.1) | | | | |  | 154 |
| [@rbxts/jecs-topo-runtime](https://www.npmjs.com/package/@rbxts/jecs-topo-runtime) | npm only | | | 2024-10-13 (0.0.3) | | | | |  | 48 |
| [@rbxts/jecs-hooks](https://www.npmjs.com/package/@rbxts/jecs-hooks) | npm only | | | 2024-10-13 (0.0.2) | | | | |  | 53 |
| [@rbxts/pretty-matter-hooks](https://www.npmjs.com/package/@rbxts/pretty-matter-hooks) | npm only | | | 2024-10-02 (0.12.3) | | | | |  | 442 |
| [lasttalon/matter-hooks-types](https://github.com/lasttalon/matter-hooks-types) | 340 | 0 | MIT | 2024-06-27 | 0 | 1 | 2 of 10 | no |  | 54 |

**Read and not run (pain 36)**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [CenturionCodes/PludECS](https://github.com/CenturionCodes/PludECS) | 94 | 0 | MIT | 2025-10-19 | 0 | 1 | 0 of 11 | none |  |  |
| [@rbxts/jade](https://www.npmjs.com/package/@rbxts/jade) | npm only | | | 2022-04-06 (0.0.1-beta.2) | | | | |  | 54 |
| [OverlineJunior/toucan](https://github.com/OverlineJunior/toucan) | 1,736 | 3,085 | MIT | 2026-11-06 | 369 | 2 | 79 of 432 | no |  | 242 |
| [cuberootmctoasted/covenant](https://github.com/cuberootmctoasted/covenant) | 2,619 | 0 | None; package.json says ISC | 2026-02-16 | 1 | 2 | 5 of 24 | none |  | 397 |
| [@rbxts/flamecs](https://www.npmjs.com/package/@rbxts/flamecs) | npm only | | | 2025-02-15 (0.1.0-rc.11) | | | | |  | 153 |
| [@rbxts/easy_jecs](https://www.npmjs.com/package/@rbxts/easy_jecs) | npm only | | | 2026-03-07 (2.2.12) | | | | | deprecated on npm | 257 |
| [@rbxts/jecs-world](https://www.npmjs.com/package/@rbxts/jecs-world) | npm only | | | 2025-04-06 (1.0.0) | | | | |  | 27 |
| [Mark-Marks/hammer](https://github.com/Mark-Marks/hammer) | 801 | 407 | MIT | 2026-08-03 | 5 | 3 | 21 of 58 | yes |  |  |
| [PepeElToro41/jecs-utils](https://github.com/PepeElToro41/jecs-utils) | 2,102 | 0 | MIT | 2026-08-05 | 24 | 7 | 12 of 56 | none |  |  |
| [NormalDuck/jecs-addons](https://github.com/NormalDuck/jecs-addons) | 442 | 0 | None; package.json says MIT | 2025-10-11 | 0 | 5 | 8 of 22 | none |  | 1,659 |
| [@rbxts/jecs-relations](https://www.npmjs.com/package/@rbxts/jecs-relations) | npm only | | | 2026-12-07 (0.2.1) | | | | |  | 865 |
| [@rbxts/jecs-braces](https://www.npmjs.com/package/@rbxts/jecs-braces) | npm only | | | 2026-06-25 (1.0.2) | | | | |  | 41 |
| [@rbxts/matter-sync](https://www.npmjs.com/package/@rbxts/matter-sync) | npm only | | | 2024-09-14 (0.4.0) | | | | |  | 250 |
| [PepeElToro41/replecs](https://github.com/PepeElToro41/replecs) | 7,376 | 5,630 | MIT | 2026-10-24 | 64 | 16 | 43 of 216 | yes |  |  |
| [demi-dog/duplecs](https://github.com/demi-dog/duplecs) | 7,154 | 21,870 | MIT | 2026-10-02 | 49 | 3 | 0 of 49 | yes |  |  |
| [neond00m/feces](https://github.com/neond00m/feces) | 583 | 3,496 | MIT | 2026-02-04 | 4 | 2 | 1 of 77 | none |  |  |
| [NormalDuck/feces-ts](https://github.com/NormalDuck/feces-ts) | 708 | 0 | MIT | 2025-05-14 | 0 | 3 | 13 of 69 | none |  | 77 |
| [ReturnedTrue/luau-thread](https://github.com/ReturnedTrue/luau-thread) | 88 | 0 | MIT | 2023-07-12 | 0 | 2 | 0 of 30 | none |  | 93 |
| [@rbxts/luau-thread-fixed](https://www.npmjs.com/package/@rbxts/luau-thread-fixed) | npm only | | | 2025-03-01 (1.0.1) | | | | |  | 39 |
| [Deepsn/rbxts-coro](https://github.com/Deepsn/rbxts-coro) | 113 | 54 | Unlicense | 2024-10-29 | 0 | 1 | 5 of 30 | no |  | 54 |
| [@rbxts/roblox-parallel-worker](https://www.npmjs.com/package/@rbxts/roblox-parallel-worker) | npm only | | | 2022-08-12 (0.0.1-ts.1) | | | | |  | 31 |
| [@rbxts/parallelworker](https://www.npmjs.com/package/@rbxts/parallelworker) | npm only | | | 2022-08-12 (0.0.1-ts.1) | | | | |  | 30 |
| [artzified/weave](https://github.com/artzified/weave) | 421 | 267 | MIT | 2026-04-16 | 110 | 2 | 19 of 111 | no |  |  |
| [bajsucks/paralib](https://github.com/bajsucks/paralib) | 277 | 0 | MIT | 2026-10-08 | 6 | 1 | 3 of 6 | none |  |  |
| [rodrick160/PLua](https://github.com/rodrick160/PLua) | 251 | 0 | MPL-2.0 | 2024-02-23 | 0 | 2 | 4 of 25 | none |  |  |
| [boatbomber/CullThrottle](https://github.com/boatbomber/CullThrottle) | 5,602 | 11,903 | MPL-2.0 | 2026-07-16 | 69 | 1 | 21 of 119 | none |  |  |
| [plasma-node/CullThrottle-TS](https://github.com/plasma-node/CullThrottle-TS) | 1,863 | 0 | MPL-2.0 | 2024-12-07 | 0 | 1 | 0 of 39 | none |  | 49 |
| [cmumme/matter-bootstrap](https://github.com/cmumme/matter-bootstrap) | 316 | 0 | None; package.json says MIT | 2025-11-20 | 0 | 1 | 1 of 9 | none |  | 311 |

**Pools (pain 38)**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [@rbxts/instance-cache](https://www.npmjs.com/package/@rbxts/instance-cache) | npm only | | | 2024-07-28 (0.1.0-ts.0) | | | | | deprecated on npm | 24 |
| [@rbxts/objectcache](https://www.npmjs.com/package/@rbxts/objectcache) | npm only | | | 2026-03-28 (1.0.0) | | | | |  | 23 |
| [KrissStyle/rbxts-object-pool](https://github.com/KrissStyle/rbxts-object-pool) | 127 | 0 | MIT | 2023-11-28 | 0 | 2 | 0 of 12 | none |  | 34 |
| [Pyseph/ObjectCache](https://github.com/Pyseph/ObjectCache) | 134 | 0 | MIT | 2025-03-19 | 0 | 5 | 2 of 24 | none |  |  |
| [create-pool](https://github.com/sap0bombado/create-utils/tree/b64657a7a7/lib/create-pool) (`lib/create-pool`) | 49 | 0 | MIT (the folder's own) | 2026-08-01 | 4 | 1 | 0 of 4 | no |  |  |
| [synergence/part-cache](https://github.com/synergence/part-cache) | 175 | 0 | None; package.json says Unlicense | 2021-08-12 | 0 | 1 | 1 of 4 | none |  | 188 |
| [thecogumeta/goodpool](https://github.com/thecogumeta/goodpool) | 103 | 246 | None; package.json says ISC | 2026-03-22 | 1 | 1 | 0 of 1 | no |  | 23 |
| [Velover/allocator-package-rbxts](https://github.com/Velover/allocator-package-rbxts) | 247 | 0 | None; package.json says MIT | 2025-12-07 | 0 | 1 | 1 of 23 | none |  | 135 |
| [R-unic/flamework-instance-pooling](https://github.com/R-unic/flamework-instance-pooling) | 125 | 0 | None; package.json says ISC | 2024-12-09 | 0 | 1 | 6 of 16 | none |  | 139 |

**Profilers (pain 39)**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [alicesaidhi/jabby](https://github.com/alicesaidhi/jabby) | 10,281 | 920 | MIT | 2026-01-23 | 1 | 4 | 23 of 157 | no |  |  |
| [@rbxts/jabby](https://www.npmjs.com/package/@rbxts/jabby) | npm only | | | 2026-02-28 (0.5.1) | | | | |  | 5,362 |
| [@rbxts/ebba](https://www.npmjs.com/package/@rbxts/ebba) | npm only | | | 2025-07-22 (0.2.5) | | | | |  | 41 |
| [JustChooseAndrew/tracy-luau](https://github.com/JustChooseAndrew/tracy-luau) | 2,107 | 218 | MIT | 2026-11-26 | 20 | 1 | 0 of 20 | yes |  |  |
| [KYRORBLX/Lori](https://github.com/KYRORBLX/Lori) | 2,883 | 0 | MIT | 2026-07-01 | 23 | 2 | 0 of 23 | none |  |  |
| [ReturnedTrue/gorp-ts](https://github.com/ReturnedTrue/gorp-ts) | 6,225 | 0 | MIT | 2025-05-21 | 0 | 2 | 2 of 10 | none |  | 107 |
| [ReturnedTrue/gorp-ecr-ts](https://github.com/ReturnedTrue/gorp-ecr-ts) | 436 | 0 | MIT | 2024-07-10 | 0 | 2 | 1 of 4 | none |  | 55 |
| [@rbxts/toucan-debugger](https://www.npmjs.com/package/@rbxts/toucan-debugger) | npm only | | | 2026-11-13 (1.1.0) | | | | |  | 362 |
| [@rbxts/rofraps](https://www.npmjs.com/package/@rbxts/rofraps) | npm only | | | 2023-02-28 (1.2.7) | | | | |  | 103 |
| [AsynchronousAI/scriptbench](https://github.com/AsynchronousAI/scriptbench) | 7,702 | 396 | MIT | 2026-08-02 | 17 | 4 | 18 of 137 | none |  |  |
| [XoifaiI/rbx-bench](https://github.com/XoifaiI/rbx-bench) | 5,994 | 1,132 | MIT | 2026-11-29 | 12 | 1 | 2 of 11 | none |  |  |
| [mattydou/heatmap-optimizer-plugin](https://github.com/mattydou/heatmap-optimizer-plugin) | 7,078 | 0 | None | 2026-09-09 | 2 | 1 | 0 of 2 | none |  |  |
| [Pyseph/PacketProfiler](https://github.com/Pyseph/PacketProfiler) | 4,587 | 360 | MIT | 2026-09-09 | 6 | 4 | 8 of 87 | no |  |  |
| [PysephWasntAvailable/RemotePacketSizeCounter](https://github.com/PysephWasntAvailable/RemotePacketSizeCounter) | 236 | 0 | MIT | 2026-08-30 | 1 | 4 | 0 of 33 | none |  |  |
| [Rupiahkuat/FPS-Doctor](https://github.com/Rupiahkuat/FPS-Doctor) | 965 | 0 | MIT | 2026-11-25 | 4 | 1 | 0 of 4 | none |  |  |
| [JakeyWasTaken/CeiveImOverlay](https://github.com/JakeyWasTaken/CeiveImOverlay) | 456 | 46 | MIT | 2025-12-24 | 2 | 2 | 0 of 14 | none |  |  |
| [TylerAtStarboard/RuntimeGameExplorer](https://github.com/TylerAtStarboard/RuntimeGameExplorer) | 0 | 0 | None | 2026-06-07 | 13 | 1 | 0 of 13 | none |  |  |

## So

- **Pain 36 is answered where the work is a swarm, and Rivet needs nothing from the ECS libraries.** `entity struct` writes what the fastest code by hand writes, in fewer lines than any library. The schedulers add 1.7 to 3.4 µs a system on Roblox for ordering, hooks and a debugger; Rivet's `on` costs a fifth to a tenth of that and says more when a system stops.
- **A scheduler's one good idea is state kept per system without a closure, and by hand it costs 40 to 70 times less.** A `var` at the top of a Rivet file, or a field of an entity struct, is that state today. A throttle in a handler is `if now - last < 0.5 { return }`.
- **Rivet's plain structs are tables made one at a time, and they pause the collector as tables do.** For things made by the hundred each frame, `entity struct` is already the answer: 2 times faster than a new table on Roblox and with pauses half as long. The gap is a game that makes plain structs in a hot loop; the compiler could say so when one is made inside an `on` that runs every frame.
- **Parts are the gap: Rivet has no pool.** Parts that go out of sight with one `BulkMoveTo` a frame cost less than a fifth of `Part(...)` and `Destroy`. A pool of parts, moved far away together at the end of the frame as ObjectCache does, is the shape to copy, under 140 lines of MIT code; it is language or library work for when a game fires parts by the hundred.
- **Pain 39 needs no library: Rivet's timing costs what `os.clock` and `debug.profilebegin` by hand cost, 0.22 µs a handler, and names the Rivet line.** What the libraries have and Rivet does not is a live window of frames: tracy-luau's viewer, jabby's and gorp's system lists, Lori's graphs. `rivet profile` covers a recorded profile; a live view is tooling for later, and tracy-luau's bridge (MIT) is the one to read first, since it already sends zones from Studio to a real profiler.
- **Parallel code stays open.** Every library here is Actors and `SendMessage`, and none can be timed through Open Cloud; a parallel form in Rivet would need a real server with players, as `tests/roblox/` uses for game checks.
