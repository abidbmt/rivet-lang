# Playing a multiplayer bug again: every project in the collection for pain 29

Read on 2026-12-14. Pain 29: "Multiplayer bugs are hard to reproduce." The census ([census.md](census.md)) puts 3 projects under pain 29, each for a different part of the job: DebugRandom saves where a random generator is, input-capturer records a player's inputs to play them back, and scrim runs tests with bots in a multiplayer Studio session. DebugRandom ran on Roblox; input-capturer ran off Roblox, since it refuses to start on a server; scrim was read, since it launches Studio on the developer's machine. Each is set beside the same job by hand and what Rivet does.

The answer first:

- **Rivet games draw from `math.random`, which nothing saves, so a bug that depends on a draw can't be played again.** 10 of the 16 games call it. DebugRandom keeps a seed and a count of draws, so a stop can print where the generator was: 74 µs per 1,000 draws on Roblox, against 34 for Roblox's `Random` by hand and 25 for `math.random`.
- **DebugRandom brings a state back by drawing again, and is wrong after a wide `NextInteger`.** After 1,000 draws of `NextNumber`, `NextInteger(1, 6)`, `NextInteger(1, 1000000)`, `NextUnitVector` or `Shuffle`, the copy gives the same next 1,000 draws. After `NextInteger(0, 2^32 - 1)` or wider it differs from the first draw: it counts every integer as one `NextInteger(0, 1)` ([init.luau#L144](https://github.com/Tim7775/DebugRandom/blob/9aad9f1e73bc439e47fd66817ba3c7175004b15d/src/init.luau#L144)), and on Roblox a wide one does not move the generator as one `NextInteger(0, 1)` does. Coming back costs 24 ms after 1,000,000 draws.
- **input-capturer does not load as published.** Its `createSerializer<InputData>()` needs rbxts-transformer-flamework to write the schema into the call, and the published 0.1.3 calls `createSerializer()` with nothing, so @rbxts/serio stops while the module loads (`attempt to index nil with number`). With its serializer swapped for one that passes the list through, it records an input in 1.1 µs.
- **input-capturer's replay plays the first of two inputs in the same frame forever.** Its clock moves only on `RenderStepped`, so every input of a frame has the same time, and the replay's loop then says `continue` before `i++` ([index.ts#L65](https://github.com/R-unic/input-capturer/blob/e6662c8a6da19479ca389bd74584548921a0261a/src/index.ts#L65)). Off Roblox it called back with the same key 41 times before the bench stopped it, and its promise never settled. On a client, a callback that does not wait would hold the thread until Roblox stops the script.
- **Rivet already keeps the last 12 calls each server heard, and its tests play players in a fixed order.** A stop names who sent which remote with which values ([decisions.md](../decisions.md), 2026-12-14), for 0.19 µs a call on Roblox. `rivet test --roblox` runs a test such as `join("Ana")`, `offer(...)`, `leave(ana)` on a fresh server, the same way every time.
- **scrim has what Rivet's tests lack: real clients.** Its bots walk with pathfinding in a Studio session with real replication, and it can add ping and jitter. It needs Studio on the machine, so it can't run in CI without a runner that has Studio, where Rivet's tests run on Open Cloud.

How it was measured. Each project runs from its own code at the commit or npm version read, bundled with the job into one Luau file ([bench/README.md](bench/README.md)), off Roblox with Luau 0.750 and as one Luau execution task on the test place. Nothing is saved there. Draws are timed only on Roblox, since the stand-in's `Random` ignores its seed. input-capturer is timed only off Roblox, where the stand-in answers `RunService:IsClient()` as a client would; a Luau execution task is a server. Rivet's row is the function its runtime runs for every server remote, copied from [compiler/src/runtime.rs](../compiler/src/runtime.rs) at main `87fdc3e`. Each time is the middle of 9 runs. The numbers are in [bench/reproduce.out](bench/reproduce.out).

## Randomness

The job: 100,000 draws, a third each of a number in [0, 1), a die from 1 to 6 and a number in [-5, 5).

| Form | µs per 1,000 draws on Roblox | Can its state be saved? |
|---|---|---|
| by hand: `math.random`, Luau's own generator | 25 | no: what Rivet games call |
| by hand: `Random.new(seed)` | 34 | the seed says where it began, not where it is |
| DebugRandom 1.0.3: `new(seed)`, the same calls | 74 | yes: a seed and two counts |

Whether a saved state gives the same draws. Each case makes 1,000 calls of one kind, saves with `Serialize` and with `tostring`, brings each back, and compares the next 1,000 draws of all three.

| 1,000 calls of | DebugRandom brought back |
|---|---|
| `NextNumber()` | the same 1,000 draws |
| `NextNumber(-5, 5)` | the same |
| `NextInteger(1, 6)` | the same |
| `NextInteger(1, 1000000)` | the same |
| `NextNumber` and `NextInteger(1, 6)` in turn | the same |
| `NextUnitVector()` | the same |
| `Shuffle` of 10 | the same |
| `NextInteger(0, 2^32 - 1)` | differs from the first draw |
| `NextInteger(0, 2^32)` | differs from the first draw |
| `NextInteger(0, 2^40)` | differs from the first draw |

`Random:Clone()` by hand gives the same draws after 2,000 mixed ones, but only in memory: a clone can't be printed or saved, so it can't leave the server that hit the bug. DebugRandom brings a state back by drawing again: 0.25 ms after 10,000 draws, 2.4 ms after 100,000, 24 ms after 1,000,000.

## Recording what players did

The job: 1,000 key presses, one a frame, each kept with its kind, state, key and time.

| Form | µs an input or call on Roblox | off Roblox | Keeps |
|---|---|---|---|
| by hand: a table per input in a list | 0.069 | 0.123 | all 1,000 |
| **Rivet**: the last 12 remote calls a server heard | 0.190 | 0.255 | 12, named in a stop |
| input-capturer 0.1.3: `startCapture`, then each `InputBegan` | needs a client | does not load; 1.129 with its serializer swapped | all, up to 4,095 (a `u12` count) |

input-capturer's time is what capturing adds to a frame and an input: the same signals, fired while it is not capturing, cost 0.977 µs and are taken off. Rivet's ring keeps a table of the time, player, name and values for each call, and turns them into text only when a stop prints them.

Replay, off Roblox, with the serializer swapped:

| Recorded | input-capturer's replay gave back | Its promise after 10 s |
|---|---|---|
| 4 keys a frame apart | 97, 97, 98, 98 | resolved |
| the same 4, two of them in one frame | 97 41 times, then the bench stopped it | still running |

## Tests with players: scrim and `rivet test --roblox`

scrim ([omarcoaraujo/scrim](https://github.com/omarcoaraujo/scrim) `0f9b50d`) was read, not run: its command builds the place, launches Studio and reads Studio's log. The same kind of test in each, scrim's from its README and Rivet's from game 14:

```lua
return {
	name = "walk",
	players = 1,
	run = function(ctx)
		const player = ctx.players[1]
		ctx.walk(player, Vector3.new(0, 3, 50))
		ctx.eventually("the player reaches the goal", function()
			return player.Character.PrimaryPart.Position.Z > 45
		end)
	end,
}
```

```rivet
test("an offer leaves with its seller, and the fruit stays theirs") {
    let ana = await join("Ana")
    let bo = await join("Bo")
    Grower.of(ana)!.basket = [.Plum: 2]
    offer(ana, bo, .Plum, 2, 12)
    await leave(ana)
    expect(show_offer.last(bo) == "")
}
```

| | scrim | `rivet test --roblox` |
|---|---|---|
| Where it runs | Studio on the developer's machine, a session per player count | a fresh Roblox server per test, through Open Cloud |
| Players | real clients, run by bots; client code runs | tables the program's Players, remotes and saves accept; no client code runs |
| What a player does | a named query the server asks the client to run, or `ctx.walk` with pathfinding | the game's own remotes, called as that player |
| Latency | `ping` and `jitter`, a Studio setting for the whole session | none |
| A failure says | the spec's error, read from Studio's log | the Rivet line, on that server |
| In CI | needs a runner with Studio | yes |

## Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders, or TypeScript for the roblox-ts packages. Bug fixes are commits whose message says fix; npm downloads are the last month's.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [omarcoaraujo/scrim](https://github.com/omarcoaraujo/scrim) | 1,340 | 879 | MIT | 2026-10-30 | 66 | 1 | 5 of 66 | yes |  |  |
| [Tim7775/DebugRandom](https://github.com/Tim7775/DebugRandom) | 172 | 259 | MIT | 2025-05-10 | 0 | 1 | 2 of 40 | no |  | 36 |
| [R-unic/input-capturer](https://github.com/R-unic/input-capturer) | 84 | 0 | None; package.json says ISC | 2026-03-01 | 3 | 1 | 0 of 7 | none |  | 45 |

## So

1. **Rivet's randomness should be one it can name in a stop.** Today a stop names the remote calls but not the draws, so a bug that hangs on a draw still can't be played again. A seed for each server and a count of draws, printed with the last calls, gives the rest; DebugRandom shows the cost is a counter per draw. Count steps, not calls: make every draw from one `NextNumber`, so a wide integer can't break the count as it breaks DebugRandom's. Bringing a state back by drawing again is fast enough for a test, 24 ms a million.
2. **Keep the ring of the last 12 calls.** At 0.19 µs a call it costs less than any recorder of inputs here, and it is on the server, where the bug's state is.
3. **Recording whole sessions stays with the tools track,** as decided: the one library that records inputs does not load, and its replay loops on the commonest case.
4. **Tests with latency are the gap scrim shows.** Rivet's tests play players on a real server with no delay between them; scrim's ping and jitter are a Studio setting that Open Cloud does not have. A test that delays what a test player sends and hears, as `tests/roblox/run.py latest` already does for `@latest`, would cover it without Studio.
