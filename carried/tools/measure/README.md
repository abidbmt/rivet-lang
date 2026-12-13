# Measuring what a game costs when it runs

`python3 tools/measure.py` prints, for each stage's game, the numbers that shape how the game feels to play, beyond the speed of its step: memory, how even its frames are, the garbage collector, its size, what it sends, and what the compiler takes to build it. The owner asked for it on 2026-12-07: "We should generally start measuring memory too tho and generally anything that has to do with performance and gameplay experience (in relation to performance)", and "Measuring the compiler is also a good idea i think, but it shouldnt hold the language back". CLAUDE.md, "How the work moves", points 4 and 7, says when it runs.

It measures and decides nothing. Speed against the bar is still limit 3's read, by the stage's own bench. These numbers are evidence for criterion 8, which weighs "time, memory and bytes sent", and they show where a game would hitch or grow. The compiler's numbers are watched only, never a reason against a form.

```
eval "$(sh tools/build-luau.sh)"              # Luau, if it is not built yet
python3 tools/measure.py                      # every stage: about ten minutes on 4 cores
python3 tools/measure.py 2-wave-round         # one stage
python3 tools/measure.py --quick              # one run, 120 frames: a check that it runs, 25 seconds
python3 tools/measure.py --json numbers.json  # also every number of every run
```

The compiler reads its switches from the environment as `rivet build` does, so `RIVET_KIND_TABLES=on python3 tools/measure.py` measures the game built under that switch, as a light branch point's answer is built. Other switches: `--runs N` (the round's timed runs, default 3), `--crowd-runs N` (the crowd's, default 1), `--frames N` (the crowd's frames, default 10,000), `--enemies N` (default 50,000). It needs what `tools/test.py` needs, and a C++17 compiler for the host. The process's peak memory needs Linux or macOS; elsewhere it prints n/a.

## What runs

Each stage's game is compiled by the compiler as it is, and run two ways, interpreted at -O2 and natively, as `luau -O2` and `luau --codegen -O2` run it:

- **The round.** The stage's own play, `tests/<stage>/play.luau`, unchanged: the whole round, with players joining, commands and leaving in stage 2. Each heartbeat starts a frame. What it prints must be `tests/<stage>/expected.out`, or the run stops, since the numbers would not be of the same work.
- **The crowd.** The demanding end of limit 3: 50,000 enemies kept on the field at 60 steps a second for 10,000 frames, nearly three minutes of game. 10,000 frames give the worst 0.1% ten frames to rest on: the owner's pick of 2026-12-07, over 600 frames that run in four minutes and 10,000 of native code alone. The stage's driver, [stages/](stages/), sets it up with the game's own functions: 20 turrets and 6 walls placed as the step's bench placed them, the wave started, the base kept from falling so the round goes on, and `spawnWave` called for the enemies. Each frame tops the wave back up to 50,000 with `spawnWave`, then runs the heartbeat as the round's play does. So enemies walk, break walls, are stunned, die at the base and are replaced: the field is full and moving. It is not limit 3's bench world, whose enemies are placed by hand in fixed states.

The driver calls only the game's functions and the stand-in, so the game's Luau may keep its entities as it likes. Only `count`, which reads how many enemies there are, knows how; when a stage changes how it keeps them, change `count` in its driver.

Each is run twice. The **timed** run reads only the clock and the heap: the round's three times, printed as the middle run with the spread of its middle frame time, and the crowd's once, its 10,000 frames being the sample. The **counted** run turns on Luau's interrupt and allocation callbacks, which every loop's back edge and every allocation then calls, so its frames are slower and its times are not printed: it gives the collector's numbers and what each frame makes. The crowd's counted run is its first 600 frames, to keep the run short; the collector's numbers, what each frame makes and the heap's peak in the crowd's rows are of those 600 frames; the times, the live heap and its growth are of all 10,000.

## The host

[host.cpp](host.cpp) is Luau's own VM, the release in `tools/luau-version`, built by [build.sh](build.sh) against the build `tools/build-luau.sh` makes. It runs a file as `luau` does: compiled at -O2, debug level 1, type information level 1, libraries opened, globals sandboxed, the file in a thread of its own, native code compiled with runtime feedback as `luau --codegen` does. It adds a global, `measure`, which [frames.luau](frames.luau) reads: the exact heap the collector counts, the bytes the VM holds from the system, a clock, and with `--gc` the time of each step of the collector and each object made. `host --load-only file.luau` loads a file and prints what loading took and the sizes. [frames.luau](frames.luau) keeps each frame's numbers in lists made before the first frame, so it makes no table and no string while frames run; what those lists take is counted and taken out of every heap number.

## Every number, and what it means for play

| Number | How it is read | Why it matters to a player | Studio? |
|---|---|---|---|
| Compiler: `rivet build` time and peak memory | Wall time of five builds of the game, the middle and the spread; the process's peak resident memory. | Not at all; a developer's wait. Watched only. | No |
| Luau size | Bytes and lines of the Luau the compiler writes. | Script size in the place file; Studio's editor drops highlighting and type checking past its large-file limits (platform/log.md). | No |
| Bytecode size | What Luau's compiler writes at -O2 for the game's Luau alone. | Memory each server and client holds for the script, and what is sent to a client for a client script. | Bytes as Roblox stores them: Studio |
| Native code size | Machine code and its data for the game's Luau alone, and how many functions were compiled. | Memory per server or client; Roblox caps how much native code an experience may have (not read here). | Roblox's own budget: Studio |
| Load time | Compiling the game's Luau to bytecode, loading it, and compiling native code. | Time before the script starts on a server or a joining client. | Roblox compiles scripts its own way and ahead: Studio |
| Heap after loading | What loading the game's Luau adds to the heap. | Memory each server and client holds before anything runs. | No |
| Frame time: middle, worst 1%, worst 0.1%, slowest | The time between one frame's start and the next, as the clock reads it; worst 1% is the frame that 99% of frames are faster than, and worst 0.1% the one 99.9% are faster than (asked by the owner, 2026-12-07: "We should also add 0.1% lows"). The 0.1% rests on a tenth of 1% of the frames: ten in the crowd's 10,000. The rounds are the stages' own plays, under 200 frames, so there it is the slowest frame, and says so. Stand-in work is in it, as in the stage's bench. | The middle is the server's load; the worst 1%, the worst 0.1% and the slowest are hitches a player feels as stutter, which a middle hides. | Frame times on Roblox's scheduler with the engine's other work: Studio (MicroProfiler, Script Profiler) |
| Collector per frame and its longest step | With `--gc`, the time between the start and the end of each step of Luau's incremental collector, summed per frame, and the longest single step. "It never ran": no step in the run, which is so when the frames make little and the heap does not reach the collector's goal. | A long step lands in one frame as a hitch; time per frame is time the game's step does not get. | Roblox paces its collector its own way (not read here): Studio |
| Collector steps and cycles | How many steps ran, and how many whole cycles ended. | How often the collector works at all. | Studio, as above |
| Made per frame: middle and worst 1% | With `--gc`, bytes the frame added to the heap plus bytes the collector swept during it, so a table grown in place counts by its growth; and how many objects and blocks it made. | What the collector will have to sweep later: the cause of its steps. A step that makes nothing per enemy keeps the collector quiet at any size. | No |
| Live heap at start and end, and growth | A full collection, then the heap the collector counts, at the first frame and after the last. | Growth over a whole round is the sign of a leak: a round that ends holding more than it started with will, over many rounds, fill a long-lived server. In the crowd it also moves with the mix of enemies' states, so it is read on the round. | Roblox's heap: Studio (Developer Console, Memory, `PlaceScriptMemory` and `LuaHeap`; the Luau heap tool's snapshots) |
| Heap peak | With `--gc`, the most the collector's count reached, read at each allocation and each step. | The most memory the game's values need at once, garbage not yet swept included. | Studio, as above |
| Held from the system, peak | The most the VM held from the system: its pages and large blocks, at every allocation. Pages are not given back while any object in them lives, so this is above the heap. | What the server or client actually spends on the script's values. | Studio, as above |
| Process peak memory | The host process's peak resident memory: the VM, native code and the host itself. | An upper bound only; the host is not Roblox. | Studio, as above |
| Sent to clients | Calls of the stand-in's remotes towards clients, and the bytes their values carry: a string its length, a number or a reference 8, a boolean or nil 1; the most in one frame. Stage 3's driver counts each message once for each player it goes to, in its stand-in's bytes (the networking map's model: 9 a message, 9 a number, 13 a Vector3, a table its keys and values), and adds what each player was sent, the most and the least, and the most one player was sent in one frame. | Bandwidth per player and how bursty it is. | Bytes on the wire, which add Roblox's own headers and compression: Studio (`Stats.DataSendKbps`, the network stats on screen) |
| Received from clients | Calls of the client's remote the round's play makes, and their bytes, as above. | What a client, hostile or not, sends the server. | Studio, as above |

## Needs Roblox Studio on the owner's machine

None of these run here. Each is named in the table's last column, and is read in Studio or a live server, with the game's Luau from `rivet build`:

1. **Memory on Roblox.** The Developer Console's Memory tab, `PlaceScriptMemory` and `LuaHeap`, and the Luau heap tool's snapshots, with `debug.setmemorycategory` to name the game's own (Roblox's docs, [Memory usage](https://create.roblox.com/docs/studio/optimization/memory-usage), read 2026-12-07). `Stats:GetTotalMemoryUsageMb()` and `GetMemoryUsageMbForTag` read it from a script ([Stats](https://create.roblox.com/docs/reference/engine/classes/Stats), read 2026-12-07).
2. **Frame and script time on Roblox's scheduler**, with the engine's other work beside it: the MicroProfiler (Ctrl+F6), with `debug.profilebegin` labels, and the Script Profiler in the Developer Console, on server and client ([MicroProfiler](https://create.roblox.com/docs/studio/microprofiler), [Script Profiler](https://create.roblox.com/docs/studio/optimization/scriptprofiler), read 2026-12-07). `Stats.HeartbeatTime`.
3. **The collector as Roblox paces it.** Roblox sets its own goal and steps; how is not documented (not found 2026-12-07). Read as collector time in the MicroProfiler.
4. **Bytes on the wire.** `Stats.DataSendKbps` and `DataReceiveKbps`; Roblox's docs give no per-remote breakdown or format (searched 2026-12-07; community posts read Send kBps as an estimate).
5. **Native code on Roblox**: how much of the game is compiled natively there and its memory, under Roblox's limits.
6. **A client's frame rate** on a phone, where a hitch is felt most.

A thread that needs any of these asks the owner on its page, with the steps to read them.

## What a stage needs to be measured

A driver in [stages/](stages/), named as the stage's folder, which defines `_stage.round()` (where a frame starts in the round, usually each heartbeat fired), `_stage.count()`, `_stage.crowd(n)` and `_stage.frame(n, dt)`, and wraps the stand-in's remotes with `_measure.sent` and `_measure.received`; and a line in `STAGES` in [../measure.py](../measure.py). A driver that counts bytes its own way calls `_measure.sent_counted(bytes)` and `_measure.received_counted(bytes)` instead, and may set `_measure.extra()` to add numbers of its own to each run. A stage whose game has a client's half names the client's file last in its `STAGES` line: its round then runs the server's Luau as `server_main` and the client's as `client_main`, as its test plays them, and its crowd runs the server's Luau alone at the file's top, so that the driver can call the game's functions (stage 3).

## The first run, 2026-12-07

[ran-2026-12-07.out](ran-2026-12-07.out) is the whole output, on main at 41ddb70 with Luau 0.749. It checks that the tools run and print every number; it is not a baseline. What it shows, read and not yet weighed:

- Neither round's collector ran a step: each round makes at most 6 KB a frame and holds under 0.5 MB.
- In the crowd, stage 1 (enemies in branch D's store) makes almost nothing a frame, 2 objects at most; stage 2 (an enemy a table) makes 1.5 KB and 11 objects, and its collector ran 1,154 steps in ten seconds, the longest 0.26 ms interpreted.
- Stage 2's crowd grew 6.2 MB in ten seconds at a constant 50,000 enemies. It is not a leak: at 1,200 frames the heap was back where it started (a run of the driver by hand, not kept). An enemy's table grows when it takes on a goal with more fields, such as `Breaking`'s target, and a table never shrinks, so the heap moves with how many enemies have been stunned or have broken a wall: about 125 bytes each.
- The crowd's worst 1% of frames is 1.7 to 2.6 times its middle frame.
- On the default run of 10,000 frames ([ran-2026-12-07-10k.out](ran-2026-12-07-10k.out), 499 seconds), the crowd's worst 0.1% is 2.8 to 3.5 times its middle frame: stage 1 13.8 ms in the middle and 39.2 ms at 0.1% interpreted, 4.2 and 12.9 ms natively; stage 2 16.6 and 51.4 ms, 7.5 and 26.1 ms. The collector's longest step in the first 600 frames was under 0.2 ms, so it does not make these hitches.
