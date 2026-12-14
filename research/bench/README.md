# Speed checks for the library reads

Each benchmark times every library in the collection that does one job, on the same work, beside the same work done by hand. The libraries run from their own code, at the commit or version the census read (research/census.md): nothing in them is changed.

```sh
sh research/pains/clone.sh               # the collection, in /tmp/rc/repos (once)
sh research/bench/fetch-npm.sh           # the npm packages the benchmarks mount, at npm.lock's versions
eval "$(sh tools/build-luau.sh)"         # Luau 0.750
sh research/bench/run.sh cleanup         # off Roblox: interpreted and native
ROBLOX=1 sh research/bench/run.sh cleanup > research/bench/cleanup.out   # and on real Roblox
python3 research/bench/table.py cleanup  # the saved run as tables
sh research/bench/saving.sh > research/bench/saving.out   # saving: requests in one session, off Roblox only
sh research/bench/react-tree.sh          # screens: React's packages laid out as a game holds them (once)
ROBLOX=1 sh research/bench/screens.sh > research/bench/screens.out   # screens: one task on Roblox per library
ROBLOX=1 sh research/bench/packing.sh > research/bench/packing.out   # packing: one task on Roblox per library
sh research/bench/fetch-tools.sh         # tooling: Rojo, Argon, Fuse, the formatters and the rest, into /tmp/rc/tools
python3 research/bench/tools.py all > research/bench/tools.out    # tooling: place builds and formatting, no network
python3 research/bench/runtimes.py > research/bench/runtimes.out  # runtimes: start and Luau's benchmark programs
sh research/bench/rivet-in-r-engine.sh > research/bench/rivet-in-r-engine.out   # every Rivet game in r-engine
sh research/bench/places.sh > research/bench/places.out          # place files read and written back
python3 research/bench/lsp.py > research/bench/lsp.out            # language servers on one project
sh research/bench/grammars.sh > research/bench/grammars.out       # tree-sitter grammars on corpus F
sh research/bench/packages.sh > research/bench/packages.out       # package managers, with the network
sh research/bench/typed-tree.sh          # types and checks: typed's packages laid out as its aliases want (once)
ROBLOX=1 sh research/bench/run.sh validators > research/bench/validators.out   # runtime type checkers, on Roblox too
ROBLOX=1 sh research/bench/run.sh nils > research/bench/nils.out   # helpers for missing values, on Roblox too
python3 research/bench/solvers.py > research/bench/solvers.out    # Luau's two solvers on corpus F
sh research/bench/generics.sh > research/bench/generics.out       # type-level libraries and f<<T>>() on both solvers
ROBLOX=1 sh research/bench/testing.sh > research/bench/testing.out   # testing: the six tests in every framework, on Roblox too
sh research/bench/testing-jest.sh >> research/bench/testing.out   # the same in Jest Roblox, on Lute
sh research/bench/testing-runtest.sh >> research/bench/testing.out   # the same in runtest, on Lune
sh research/bench/testing-rivet.sh >> research/bench/testing.out   # the same in `rivet test`
ROBLOX=1 sh research/bench/run.sh mocks > research/bench/mocks.out   # stand-ins for data stores and memory stores, on Roblox too
python3 tools/roblox-run.py research/bench/testing-probe.luau > research/bench/testing-probe.out   # what Roblox refuses
ROBLOX=1 sh research/bench/ratelimits.sh > research/bench/ratelimits.out   # rate limits: every limiter on the same calls, timed on Roblox too
ROBLOX=1 sh research/bench/frameworks.sh > research/bench/frameworks.out   # frameworks: every one on five traces, and Rivet's; one task on Roblox per framework
ROBLOX=1 sh research/bench/cases.sh > research/bench/cases.out   # enums: every library on the same shapes, its checks and its stops; Rivet's `match`
ROBLOX=1 sh research/bench/results.sh > research/bench/results.out   # errors as values: every Result library, and Rivet's `Result`, `try` and `??`
ROBLOX=1 sh research/bench/logs.sh > research/bench/logs.out   # loggers: what each writes for an error and a debug line, and the cost
ROBLOX=1 sh research/bench/threads.sh > research/bench/threads.out   # a stop in a thread: what the game is told, in every library that starts one, and Rivet's `spawn`
ROBLOX=1 sh research/bench/classes.sh > research/bench/classes.out   # classes: a gun in every class library, two mistakes, and Rivet's struct
ROBLOX=1 sh research/bench/fastcalls.sh > research/bench/fastcalls.out   # a `type` and `typeof` call, with and without the stand-in's assignments
ROBLOX=1 sh research/bench/systems.sh > research/bench/systems.out   # schedulers and hooks: 20 systems a frame in each, a system that stops, and Rivet's `on`
ROBLOX=1 sh research/bench/pools.sh > research/bench/pools.out   # pools: 10,000 bullets as tables, and Parts on Roblox, in every pool and in Rivet's structs
ROBLOX=1 sh research/bench/profilers.sh > research/bench/profilers.out   # profilers: what measuring a system costs in each, in a Studio playtest and on a live server
ROBLOX=1 sh research/bench/tables.sh > research/bench/tables.out   # tables: a scoreboard, a queue, a heap, a set and new states in every library, and what each does with a hole
ROBLOX=1 sh research/bench/reproduce.sh > research/bench/reproduce.out   # playing a bug again: draws that can be saved, and inputs or remote calls kept
```

| File | What it is |
|---|---|
| `x.luau` | a benchmark: the work, and one entry per library |
| `x.out` | its last run, off Roblox and on Roblox |
| `mounts.txt` | which libraries each benchmark mounts, and where they sit in the clones |
| `bundle.py` | puts the libraries and a benchmark into one Luau file, laid out as Rojo would |
| `stand-in.luau` | Roblox's API off Roblox, as much as these benchmarks need; on Roblox it steps aside |
| `stand-in-data.luau` | data stores, ordered stores, MemoryStore, MessagingService and one player, off Roblox, counting every request; a benchmark asks for it with `--!stand-in stand-in-data.luau` on its first line |
| `saving.sh` | runs `saving.luau` once per library, each in its own Luau process |
| `screens.sh` | runs `screens.luau` off Roblox with every library in one file, and on Roblox one Luau execution task per library |
| `screens.rivet` | the same three jobs in Rivet; `screens.sh` compiles it at -O1 and mounts it as `Rivet` |
| `packing.sh` | runs `packing.luau` off Roblox with every library in one file, and on Roblox one Luau execution task per library, since together they are past the 1 MB Roblox takes |
| `tools.py` | times the command-line tools of pains 35, 30 and 33 on the same files and checks what each made: places read back by `tools-dump.luau` (Lune), formatted files compiled again; `tools-corpus.py` picks the files it formats |
| `fetch-tools.sh` | each tool's own release at a pinned version, or a build of its clone where the release does not run here |
| `runtimes.py` | the runtimes of pain 31 on 11 programs from Luau's own benchmark suite, each with a shim in place of its `bench_support` |
| `rivet-in-r-engine.sh` | builds each game in `examples/` into a place, in a scratch folder, and plays the place in r-engine, server and client, for 10 seconds of its clock; then once more with a stop planted |
| `places.sh` | Lune, luau-roblox and `rivet place --template` read and write back three places from the collection; `places-dump.luau` prints every property before and after, `places-values.luau` two values as a script gets them |
| `lsp.py` | an LSP client that times the language servers of pain 32 on one project, as an editor would ask them |
| `grammars.sh` | the tree-sitter grammars for Luau on every file of corpus F that Luau compiles |
| `packages.sh` | Wally, ember and pesde on four real projects' `wally.toml`, each from an empty home folder |
| `validators.luau` | the payload of a remote checked by every runtime type checker, with nine wrong copies |
| `nils.luau` | a count or 0, and a count that must be there, through every helper for missing values |
| `typed-tree.sh` | lays out typed (metamethods/typed) as ember installs it, its engine where its `@packages` alias looks |
| `solvers.py` | luau-lsp and luau-analyze, each with the old solver and the new one, on every file of corpus F that Luau compiles |
| `generics.sh`, `generics/` | three files with planted mistakes, using ClassNameTypePairs, typeforge and `f<<T>>()`, checked by both solvers |
| `testing.luau`, `testing.sh` | six tests (one fails on purpose, one throws, one waits, one compares tables, one makes a Part) in every test framework that runs as Luau, then 200 one-check tests timed; one Luau process or Roblox task per framework |
| `testing-jest.sh`, `testing-jest/` | the six and the 200 as Jest specs, run by jest-portable on Lute |
| `testing-runtest.sh`, `testing-runtest/` | the six and the timed tests as runtest specs, on Lune |
| `testing-rivet.sh`, `testing-rivet/` | the six as Rivet tests, and `rivet test` timed on programs of 1, 50 and 200 tests |
| `mocks.luau` | 16 checks of what Roblox's data stores do, by their documentation, on every stand-in for them, and 5 on the memory store stand-in |
| `testing-probe.luau` | `loadstring`, `debug.loadmodule` and `HttpService:JSONEncode` asked of Roblox in a Luau execution task |
| `ratelimits.luau`, `ratelimits.sh` | every rate limiter that runs alone, set to 4 calls a second per player, on five traces in virtual time, then a check timed with the real clock; Rivet's is the function `ratelimits.rivet` compiles to |
| `frameworks.luau`, `frameworks.sh`, `frameworks-rivet/` | every framework that starts a game's modules, on the same modules and five traces, off Roblox and one task each on Roblox; the same traces as Rivet programs; `nevermore-loader.luau` is a STAND-IN for the loader each Nevermore package finds beside it |
| `cases.luau`, `cases.rivet`, `cases.sh` | a shape of three cases made and matched by every enum and pattern library, with a case left out and a case misspelled; `cases.rivet` is the same in Rivet, and its two mistakes are compiled to show what the compiler says |
| `results.luau`, `results.rivet`, `results.sh` | buying with too few coins through every Result library: a failure passed up, a failure unwrapped, a Result nobody looks at; Rivet's is the program `results.rivet` compiles to |
| `logs.luau`, `logs.sh` | every logger set up as its README sets it up on a live server: what it writes for a failed buy and a debug line, whether it stops the code, and what each costs |
| `threads.luau`, `threads.rivet`, `threads.sh` | a stop two calls deep in a thread, started by every library that starts threads and by Rivet's `spawn`: what the game's error handlers are told and where; then the cost of a thread that ends at once |
| `classes.luau`, `classes.rivet`, `classes.sh` | a gun made, fired and reloaded through every class library and Rivet's struct, with `.` for `:` and a misspelled field |
| `checks-luau/`, `checks-ts/`, `checks-ts.sh` | what the type checkers say before a game runs: `checks-luau/` for luau-analyze with both solvers, `checks-ts/` for TypeScript 5.5.3 with roblox-ts's settings and the packages pinned in its `package.json` |
| `fastcalls.luau`, `fastcalls.sh` | a `type` and `typeof` pair timed in a file that assigns neither and in one that assigns both where it never runs |
| `systems.luau`, `systems.rivet`, `systems-stop.rivet`, `systems.sh` | 20 systems a frame in every scheduler, by hand and as Rivet `on`s; one system stopping on frame 3 and what the game is told; `useThrottle` and `useChange` in every hook library |
| `pools.luau`, `pools.rivet`, `pools.sh` | 10,000 bullets with 500 replaced a frame, as new tables, reused tables, every pool and Rivet's `struct` and `entity struct`; on Roblox, 100 Parts fired and 100 gone a frame through every pool, by hand and with Rivet's `Part(...)` |
| `profilers.luau`, `profilers.sh` | 20 systems a frame measured by `os.clock`, `debug.profilebegin` and every profiler a game calls, and what each keeps |
| `tables.luau`, `tables.rivet`, `tables.sh` | list work on 1,000 players, a queue and a heap of 10,000 out and in, a set of 10,000 ids, and 1,000 changes to a state, in every library, by hand and in Rivet; a map giving `nil` and a filter over a hole in each |
| `reproduce.luau`, `reproduce.sh` | 100,000 draws through `math.random`, `Random` and DebugRandom on Roblox, DebugRandom's saved state checked after each kind of draw and timed coming back; 1,000 inputs or remote calls kept by hand, by input-capturer and by Rivet's runtime, and input-capturer's replay |
| `react-tree.sh` | lays out react-lua and the `@jsdotlua` packages it needs as `node_modules`, at the versions it pins |
| `run.sh`, `table.py`, `fetch-npm.sh`, `npm.lock` | running, printing, fetching (npm, `@flamework/core` for class-validator, two Wally packages: retained-scope for miu, and jecs 0.11.0, which rubine pins; and iter 0.1.4 from its clone, which R-unic's array pins). `run.sh` sends Roblox only the modules a run off Roblox loaded when a bundle is past Roblox's limit |

How a run works. `bundle.py` makes each module a function given its own `script` and `require`, so a library's `require(script.Parent.X)`, `require("./x")`, `require("@self/x")`, an alias from its `.luaurc` (`@pkg/x`) and roblox-ts's `TS.import` find their modules inside the one file. `./` from an `init.luau` means the folder's siblings, as in Luau; older libraries meant the folder's own children, so when no sibling has the name, a child is taken. The roblox-ts packages run with roblox-ts's own RuntimeLib (the `roblox-ts` package, 3.0.0), as in a game. `__bench(title, n, rounds, candidates)` runs the candidates in turns, `rounds` times, and prints each one's median time per operation. On Roblox the same file runs as a Luau execution task on the test place (tools/roblox-run.py): nothing is saved, and a frame passes, untimed, between runs, so deferred work and Roblox's re-entrancy limit don't carry from one run to the next.

What the numbers mean. Only the Roblox column says what a game pays: there, Instances, connections and the task scheduler are Roblox's own. Off Roblox they are the stand-in's, cheap but not the same, so those two columns show what the library's own code costs and nothing about Roblox's part. Runs on Roblox differ by up to a tenth from one to the next.

Checks before timing. A library that does not do the job is not timed: `cleanup.luau` first runs each bag once and fails it if a part is left or a handler still runs when the event fires. The stand-in's objects answer `type()` with `userdata`, as Roblox's do, since some libraries tell a list from one object that way.

One trap, found on 2026-12-14: on Roblox, connecting to the `Event` of a `BindableEvent` that nothing holds any more is two and a half times cheaper than to a live one (262 µs against 704 µs for 1,000 connections by hand), since the Instance is gone. The benchmarks keep every Instance they connect to.

Saving is counted, not timed ([saving.md](../saving.md)). A data store library's cost is its requests, so `saving.luau` drives each library through one player's session in virtual time and counts what reaches the stand-in data store, MemoryStore and MessagingService. Each request takes 0.1 s there. Time moves in steps of half a second, with a `Heartbeat` each step; `task.wait` and `task.delay` wait at least a frame and `task.wait` returns the time waited, as on Roblox, since some libraries pace their autosaves by it. It runs off Roblox only: on Roblox it would write the test place's real data stores.

Screens on Roblox ([screens.md](../screens.md)). Roblox runs a script of at most 1,048,576 bytes, and react-lua alone bundles to 3.6 MB. So `screens.sh` runs each library in its own task: `bundle.py --record` first runs the benchmark off Roblox with that library only and notes each module it loads; `--keep` then bundles only those, `--small` takes out comments, blank lines and indentation (strings kept as they are), and `--only` tells the benchmark which library to run. A library that reaches modules it never required gets its whole package with `--keep-mount`. On Roblox a change is followed by one `task.defer` of the bench's own thread, so the deferred work it queued runs first; Roblox stops a chain of more than 80 defers in one frame ("Maximum re-entrancy depth (80) exceeded calling task.defer"), so a run there makes at most 50 changes. Open Cloud answers 429 when tasks come too fast; `screens.sh` waits and sends again. The stand-in grew for screens: GUI classes and their defaults, `UDim2`, `Color3`, `Vector2`, `Rect`, `Font`, `BrickColor`, `Random`, enums' `FromName` and `GetEnumItems`, `TextService:GetTextSize`, `BindableEvent:Fire`, tags, and `__frame(dt)`, which runs one frame of the stand-in's scheduler.

Tooling is timed off Roblox ([tooling.md](../tooling.md)). A build or a formatter is a program on the developer's machine, so `tools.py` times each tool's own binary on the same files, in a network namespace of its own (`unshare -n`): the cloud environment adds the Open Cloud key to requests to apis.roblox.com, and none of these tools needs the network. What it checks besides time: a place is read back with Lune and printed one Instance a line, so two builds compare line by line; a formatted file must compile to the same bytecode as before (`luau-compile --text -g0 --dump-constants`, with the register type lines left out), and if only the order differs, the file counts as "lines moved"; a second run must change nothing.

Runtimes, editors and packages are timed off Roblox too ([editors-packages-runtimes.md](../editors-packages-runtimes.md)). Each runtime and server runs with no network; the package managers are the one exception, since installing is fetching. A runtime is timed less its start, which is timed on its own. A language server is driven through stdio by `lsp.py` and started fresh for each of five runs. r-engine is GPL-3.0: it runs as its own program and nothing of it is copied.

Types and checks ([types-and-checks.md](../types-and-checks.md)). The runtime checkers run like the other libraries, off Roblox and on it. Their bundle is 1.5 MB, past Roblox's limit, so `run.sh` sends Roblox only the 487 modules the run off Roblox loaded, without comments (759 KB); every checker's verdicts came out the same in both places. The stand-in's `typeof` now says `Vector3` for its vectors, as Roblox does, since checkers test for that name. class-validator's decorators are plain functions of a class and a field name, so the bench calls them on two class tables, with Flamework's `Reflect` (`@flamework/core` 1.3.2) holding what they record. The solver and generics checks are not timed per library: they run luau-lsp and luau-analyze on files, and the times printed are for all the files at once.

Testing ([testing.md](../testing.md)). Each framework runs in a Luau process or Roblox task of its own, since some change the environment their tests run in, and a few keep every test they were ever given: `testing.luau` times those first and divides each run by the tests it held. A framework's failure message counts as naming the line when the first line number in it is a line of the benchmark, where the check was written. `stand-in-data.luau` now steps aside on Roblox, so `mocks.luau` can ask it for `HttpService:JSONEncode` off Roblox and get Roblox's own on it.

Rate limits ([remotes.md](../remotes.md)). Off Roblox the traces run in virtual time: `os.clock` reads the stand-in's clock while they run, and a frame is 1/64 s so every time is exact in binary; libraries timed by `task.delay` or Heartbeat move with the same clock. The traces need Players that join and leave, which a Luau execution task cannot make, so they run off Roblox only; on Roblox only the check is timed, with a table standing for each player. rbx-net makes a folder beside its own module when it loads, which a bundle's folders cannot hold, so `ratelimits.sh` mounts an empty one there.

Frameworks ([frameworks.md](../frameworks.md)). Each run is a new server: `__bundle.reset()` forgets every loaded module, and off Roblox `__drop()` drops every waiting thread and the bench disconnects what was left on RunService's events; on Roblox a run's threads live on, so a module's hooks remember their run and a later run does not hear them. Off Roblox a trace steps 12 s of frames with `__frame()`, so Promise libraries timed on Heartbeat report what they would. roblox-ts packages get a new RuntimeLib each run, and what the last one marked in `_G` is cleared. `bundle.py --values` makes a `.txt` file a StringValue, as Rojo does, for @rbxts/knit's version file. On Roblox the bundle's folders are tables, which the bench makes answer `typeof` as Instances, as the stand-in does; a framework that parents a real folder to its script still cannot. The stand-in grew for frameworks: a parent that is a bundle's folder, `RunService:IsRunMode`, `debug.getmemorycategory`, `OnServerEvent` and `OnClientEvent`.

Cases, errors, threads and classes ([cases-errors-threads-classes.md](../cases-errors-threads-classes.md)). Each job has a Rivet program beside it, compiled at -O1 by the `rivet` built from this repository, and its mistakes are made in copies the scripts write and compile. What the checkers say comes from `checks-luau/` and `checks-ts/`, as for types. On Roblox the threads bench listens to `ScriptContext.Error` and `LogService.MessageOut`, gives each stop 0.3 s to be reported, and gives its waiter at most a second more; off Roblox it times the starters only. Loggers are set up for a live server: `RunService:IsStudio()` is false in both places, and a `LogConfig` module saying `return "Info"` sits where rbxts-sleitnick-log's README puts it. `print` and `warn` are caught to read what each logger wrote, then made to write nothing while it is timed. The stand-in grew for loggers: `DateTime` with its formats, `HttpService:JSONEncode`, `AnalyticsLogLevel`'s values, and a module's `AncestryChanged`, `Destroying`, `IsDescendantOf`, `FindFirstAncestorOfClass` and `GetActor`.

Fast code, pools and profilers ([fast-code.md](../fast-code.md)). Rivet's rows are what `systems.rivet`, `systems-stop.rivet` and `pools.rivet` compile to at -O1; `systems.sh` gives Rivet's `RunService.Heartbeat` the bench's frame event, the same one every scheduler gets. `bundle.py --small` shrinks everything but the Luau Rivet writes, which names its Rivet lines by counting its own. On Roblox `pools.luau` gives each form two seconds of frames first, so the collector finishes the form before's tables, and runs in three tasks. The profilers need more of Roblox: the stand-in says `RunService:IsStudio()` is true when a bench sets `__standin_studio`, to play a Studio playtest; answers `HttpService:RequestAsync` at once, so nothing leaves the machine; keeps `SharedTableRegistry`'s tables by name; has `Stats` and a `RemoteEvent`'s sends to clients, which reach nobody; and its `Random:NextInteger` takes any whole number. On Roblox jabby, ebba and gorp make remotes under their own module, so `profilers.sh` builds with `bundle.py --instances`: there the bundle's folders and modules are real Instances, the ModuleScripts empty and run by the bundle.

Tables ([tables.md](../tables.md)). Rivet's rows are what `tables.rivet` compiles to at -O1; `tables.sh` turns its last line into a table of its functions, so the bench can call them. Each form's answer is checked against the form by hand before it is timed, and after each form the bench checks that the players' list is as it was and puts it back if not. phantom counts from 0 and reverses in place, so its form says so and reverses a copy. Xuleos's `BinaryHeap` is reached by its own module, since the package's `init.lua` leaves it out. On Roblox the run is one task, built with `--small` from the modules a run off Roblox loaded.

Playing a bug again ([reproducing.md](../reproducing.md)). Draws are timed on Roblox only, since the stand-in's `Random` ignores its seed. input-capturer refuses a server, so it runs off Roblox, where the stand-in answers `RunService:IsClient()` as a client when a bench sets `__standin_client`, and `game:IsLoaded()`, which roblox-ts asks on a client. Its published serializer stops as the module loads, so the bench then swaps `serde.luau` for one that passes the list through, with `__bundle.preload`, and runs the rest. Rivet's row is its runtime's `rivet_heard`, copied from `compiler/src/runtime.rs`.

### `type` and `typeof` on Roblox

Found on 2026-12-14: Luau compiles a call to a built-in function, such as `type`, `typeof` or `Vector3.new`, as a fast call only when the file assigns nothing to that name, anywhere, even in code that never runs. The stand-in assigns `type`, `typeof`, `task`, `os`, `debug` and more inside `if __standin then`, and every bundle carried the stand-in to Roblox too. So until then every `type` and `typeof` call in a library ran as a plain call on Roblox: a pair took 0.127 µs there, against 0.036 µs in a file that assigns neither, 0.045 µs more a call ([fastcalls.out](fastcalls.out)). `bundle.py --roblox` now leaves the stand-in's `if __standin then` blocks out, and every script builds what it sends Roblox with it. Off Roblox the stand-in must still replace `typeof`, so there the calls stay slow, and only the Roblox column says what a game pays.

Every timed bench ran again on Roblox that afternoon with the fix. Most rows came out slower than in the first run, up to 2 times, as Roblox's servers ran then; rows that call `type` or `typeof` gained against the rest: the check by hand of a remote's payload went from 0.72 to 0.39 µs, z, boba and tf's `Matches` by a fifth to a third, charliekendle's rate limit from 3.5 to 2.7 µs, and msgpack-luau slowed least of the serializers. Validators, rate limits, cleanup, promises, nils, packing and testing now hold that run, and their notes give its numbers. Screens keeps its first run: each library runs in a task of its own there, the second run's tasks came out 1.1 to 2 times the first, and the two that slowed least, Silo and RoPinia, call neither function where they are timed, so the spread is the servers' ([rerun/screens.out](rerun/screens.out)). Frameworks keeps its first run too: on Roblox its bench replaces `type` and `typeof` itself, so that the bundle's tables answer as Instances, and the fix does not reach it.
