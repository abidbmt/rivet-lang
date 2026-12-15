# Clocks and timers: every library in the collection for pain 61

Read on 2026-12-15, for game 22 (Clocktower) and Rivet's `Moment`, `after`, `spawn`, `rivet.round.count_down` and `rivet.time`. Pain 61: "Clocks differ between server and client; timers are synced and formatted by hand". The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts 3 under it: Bytebit's Timer, set-timeout and timespan. A scan of all 1,058 projects ([scripts/clocks.py](scripts/clocks.py), [out/clocks.tsv](out/clocks.tsv)) finds 137 files named for a clock or a timer; 14 more libraries among them answer part of the pain. All 17 are run beside the same clocks by hand three ways and in Rivet, with Roblox's six clocks; the rest are read.

The answer first:

- **Rivet's repeat drifts, as the usual loop does.** Every 0.25 s for 10 s: by hand on a schedule, sleitnick's Timer with `AllowDrift = false` and red-blox's Clock ran all 40, the 40th within 16 ms. Rivet's `spawn { loop { await task.wait(n) } }` ran 38, the 40th 591 ms late, with the usual loop, luau-polyfill, rx, zycore and tool_pack's CallbackTimer (590 to 607 ms). set-timeout, tool_pack's Timer and sleitnick's Timer drift too (532 to 549 ms). `rivet.round.count_down` drifts the same way: a count down from 5 showed its 0 83 ms late, 16 ms for each second it counts.
- **Three Heartbeat timers run early.** set-timeout, Bytebit's Timer and tool_pack's Timer add up Heartbeat's steps from the frame they start in, so a one-shot ran a median 11 to 24 ms early, and up to 35 ms early. Every timer on `task` ran a median 8.4 ms late, never more than 17.5 ms.
- **Waiting costs a frame only on Heartbeat.** 2,000 waiting timers cost every frame 0.9 to 1.6 ms on the six Heartbeat libraries and by hand on Heartbeat, 122 ms on droblox-core, and nothing measurable on `task`, Rivet's included. Starting and cancelling one: 1.2 to 2.3 µs by hand, 4.4 in Rivet, 12 in rx, 17 in Bytebit's Timer, 124 in droblox-core's.
- **Three are broken.** jsnatives' `setInterval` never runs: it never calls its first `run()`. Aloha's Timer never runs: its thread yields and nothing resumes it. timespan's README example, `"%{m}m %{s}s"` for 65.5 s, gives `"500m 5s"`, not `"1m 5s"`: `%{m}` is milliseconds. Smaller: Bytebit's Timer refuses 0 seconds; tool_pack's CallbackTimer can't be cancelled from its own callback and keeps running; set-timeout's `throttle`, as a cooldown, runs a held press by itself a second later.
- **A stop ends Rivet's repeat for good.** With a callback that stops every time, Rivet, the usual loop, by hand on `task`, luau-polyfill and zycore ran once and never again; every Heartbeat timer and rx ran 4 or 5 times in 0.55 s. Rivet names the stop's Rivet line.
- **Only Rivet and careful by hand show a round's clock right.** 179.2 s before the end, Rivet shows `3:00`; Nevermore, timespan, zycore and the usual way show `2:59`. 0.4 s before: Rivet `0:01`, the others `0:00` or `0`. Half a second past the end: the usual way and zycore show `-1:59`. An hour and two minutes: timespan drops the hour (`2:05`), the usual way and zycore show `62:05`. Rivet's text costs 0.49 µs, by hand 0.39, zycore 0.66, timespan 5.1, Nevermore 18.7.
- **The shared clock is the right one and the rare one.** `workspace:GetServerTimeNow()`, Rivet's `Moment.now()`, matched `DateTime.now()` to the millisecond on every server; `tick()` was 0.05 to 1.0 s behind it on the server itself, and Nevermore's server clock is `tick()`. Of 1,058 projects, 17 read `GetServerTimeNow`; 82 read `tick()`, 107 `os.time()`.
- **Two decisions' text is out of date.** `Moment` says no project in the collection is for this, since census.tsv files none under pain 61. Nevermore's TimeSyncService, Chrono, zycore's `Time.now` and Scribe's `Clock` are, and the sort of the projects no pain covered files three under pain 61. It also says Roblox's page for `GetServerTimeNow` says nothing; Roblox's docs repository at `f1ece7c` (2026-12-12) says it is monotonic and moves with the local clock to within 0.6%. `rivet.time` says Roblox has no formatter for a span of time: Roblox has none, but Nevermore, timespan and zycore do, and none of them rounds up.
- **Rivet takes three asks:** a repeat that keeps its schedule, `count_down` on the same schedule, and a repeat whose block stops that runs again at its next turn. `Moment`, `after`, `clock_to` and the cooldown on a `Moment` stay.

How it was measured. The jobs are game 22's: a round that ends at a moment, its clock on the screen, a count down, a wind-up that runs once after a delay, a cooldown on a press, and a repeat. Each library's version is a file in [bench/clocks/](bench/clocks/) (roblox-ts ones in [bench/clocks/ts/](bench/clocks/ts/), compiled by roblox-ts 3.0.0), written as its README writes it, handing [bench/clocks.luau](bench/clocks.luau) what it has of: once, a repeat, a cancel, a count down, the round's text, a clock and a cooldown. Rivet's is [bench/clocks.rivet](bench/clocks.rivet), built as a game at -O1, as Clocktower and [docs/style.md](../docs/style.md) write them:

```rivet
pub fn after_one(seconds: number, ran: fn()) -> Lifetime {
    let life = Lifetime()

    after(seconds) until life {
        ran()
    }

    life
}

pub fn every(seconds: number, ran: fn()) -> Lifetime {
    let life = Lifetime()

    spawn until life {
        loop {
            await task.wait(seconds)
            ran()
        }
    }

    life
}

pub fn text(ends: Moment) -> string {
    clock_to(ends)
}
```

The jobs, on every version that has the part:

```
once        200 timers of 0.05 s to 1 s at once, and 200 more cancelled: how late each ran
repeat      every 0.25 s for 10 s: how many ran, and how late the 40th was
count down  from 5, shown each second: what was shown, and how late
a stall     every 0.25 s while the server stops for 1 s: what ran in the 40 ms after, and in all
the cost    a timer started and cancelled, 5,000 times; 2,000 timers waiting 30 s, between two
            Heartbeat handlers, for 15 frames
text        the clock 180, 179.2, 60, 59.5, 0.4, 0, -0.5, 3725 and 90061 s before the end
clocks      a read; how far from GetServerTimeNow; its smallest step; how far it moves
cooldowns   a 1 s cooldown pressed at 0, 0.5 and 1.2 s
```

and the questions: a repeat whose callback stops, one cancelled in its own callback, one whose callback waits longer than its period, a cancel twice and after it ran, and once with 0 seconds. Every version runs in one Luau execution task: the timed jobs one version at a time, the waiting jobs all versions at once. There are 10 runs; each time is the median of the runs on one server speed ([bench/README.md](bench/README.md), "Two server speeds"), and all 10 were on the faster. Every run is in [clocks-runs.out](bench/clocks-runs.out), the medians in [clocks.out](bench/clocks.out), Roblox 0.751.0.7511587 (a task's `version()` the same hour), 2026-12-15.

What the task can't show. It runs on a server with no players, so no client's clock is read. And in a Luau execution task RunService doesn't run: `RunService:IsRunning()` is false, `workspace.DistributedGameTime` and `time()` stay 0 while Heartbeat fires. sleitnick's Timer reads `time()`, so on it no timer ever ticks there; the bench sets its `TimeFunction`, which its docs offer, to `os.clock`.

## Each one

### Once

| Version | How it waits | Ran, of 200 (cancelled that ran) | Late: least, middle, most | Start and cancel | 2,000 waiting, a frame | 0 seconds |
|---|---|---|---|---|---|---|
| by hand: `task` | `task.delay`, `task.cancel` | 200 (0) | 0.2, 8.4, 16.7 ms | 2.25 µs | 0 | the next frame |
| by hand: Heartbeat | a connection each, until `os.clock()` passes | 200 (0) | 0.0, 8.5, 30.5 ms | 1.24 µs | 1,179 µs | the first Heartbeat |
| by hand: the usual way | `task.delay` | 200 (0) | 0.2, 8.2, 17.1 ms | 2.24 µs | 0 | the next frame |
| **Rivet** `after(n) until life` | `task.delay`, the thread tied to the `Lifetime` | 200 (0) | 0.2, 8.5, 17.5 ms | 4.36 µs | 0 | the next frame |
| set-timeout `setTimeout` | Heartbeat, adding up its steps | 200 (0) | **-20.5, -10.9**, 8.5 ms | 1.33 µs | 1,077 µs | the first Heartbeat |
| Bytebit's Timer | Heartbeat, adding up its steps; seven signals a timer | 200 (0) | **-22.6, -12.3**, 7.7 ms | 16.77 µs | 1,628 µs | **stops: "Timer length must be greater than 0"** |
| luau-polyfill `setTimeout` | `task.delay`, in ms; cancel marks it | 200 (0) | 0.3, 8.5, 16.9 ms | 2.46 µs | 0 | the next frame |
| rx `timer` | luau-polyfill's | 200 (0) | 0.2, 8.4, 16.8 ms | 12.02 µs | 0 | the next frame |
| jsnatives `setTimeout` | `task.delay`, in ms; cancel marks it | 200 (0) | 0.2, 8.5, 16.8 ms | 3.78 µs | 0 | the next frame |
| zycore `setTimeout` | a thread on `task.wait`; cancel marks it | 200 (0) | 0.2, 8.3, 17.2 ms | 3.42 µs | 0 | the next frame |
| tool_pack's Timer | Heartbeat, adding up its steps; a BindableEvent | 200 (0) | **-34.6, -24.4, -3.6** ms | 5.43 µs | 1,297 µs | the next frame |
| tool_pack's CallbackTimer | a thread on `task.wait` | 200 (0) | 0.2, 8.5, 17.1 ms | 4.44 µs | 0 | the next frame |
| droblox-core's Timer | `tick()` checked every 0.1 s by `Promise.delay`; three BindableEvents | 200 (0) | 3.7, **62.2, 123.3** ms | **124.35 µs** | **121,863 µs** | the first Heartbeat |
| Nevermore `cancellableDelay` | a thread on `task.wait`; cancel closes it | 200 (0) | 0.2, 8.3, 17.2 ms | 2.56 µs | 0 | the next frame |
| Aloha's Timer | a coroutine that yields until `os.clock()` passes | **0** (0) | never ran | 3.06 µs | 0 | **before the call returned** |

"Late" is from the moment the timer was asked for. A frame is about 16.7 ms: a timer on `task` runs in the first frame after it is due ("after the given amount of time elapses on the next Heartbeat step", Roblox's [scheduler page](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/scripting/scheduler.md)), so half a frame late in the middle. The three that run early add each Heartbeat's step to what has passed, and the first step counts the whole frame they were started in; here all versions started 400 timers in one long frame, so the early runs are as long as that frame. by hand on Heartbeat checks `os.clock()`, so it is never early, and was up to two frames late after that frame. "0" in the frame column is within ±0.2 µs of no timers, the measure's own noise. Every version cancelled twice, or after it ran, did nothing.

### Repeat

| Version | Ran in 10.1 s (40 due) | The 1st, the 40th late | A callback that stops every time: ran in 0.55 s | Cancelled in its first callback: ran in 0.45 s | A callback that waits 0.3 s, every 0.1 s: started, at once | The server stops 1 s: ran in the 40 ms after; in 2.4 s | Start and cancel | 2,000 waiting, a frame |
|---|---|---|---|---|---|---|---|---|
| by hand: `task`, on a schedule | 40 | 16.1 ms, 15.7 ms | 1 | **4 (the cancel stops: "cannot cancel thread")** | 3, 1 | 1; 6 | 2.82 µs | 0 |
| by hand: Heartbeat, on a schedule | 40 | 16.2 ms, 15.8 ms | 5 | 1 | 10, 4 | 1; 6 | 1.15 µs | 1,009 µs |
| by hand: the usual way, a `task.wait` loop | 38 | 16.1 ms, **591 ms** | 1 | **4 ("cannot cancel thread")** | 3, 1 | 1; 5 or 6 | 2.69 µs | 0 |
| **Rivet** `spawn until life { loop { await task.wait(n) } }` | 38 | 16.1 ms, **591 ms** | **1** | 1 | 3, 1 | 1; 5 or 6 | 5.06 µs | 0 |
| sleitnick's Timer | 37 or 38 | 16.1 ms, **549 ms** | 4 or 5 | 1 | 9, 3 | 1; 5 or 6 | 3.41 µs | 897 µs |
| sleitnick's Timer, `AllowDrift = false` | 40 | 16.1 ms, 15.7 ms | 5 | 1 | 10, 4 | **4; 9** | 3.43 µs | 969 µs |
| set-timeout `setInterval` | 38 | -0.6 ms, **532 ms** | 4 or 5 | 1 | 9, 3 | 1; 5 or 6 | 1.22 µs | 1,039 µs |
| luau-polyfill `setInterval` | 37 or 38 | 15.9 ms, **590 ms** | **1** | 1 | 3, 1 | 1; 5 or 6 | 2.52 µs | 0 |
| rx `interval` | 37 or 38 | 16.0 ms, **607 ms** | 4 or 5 | 1 | 3, 1 | 1; 5 | 12.82 µs | 0 |
| jsnatives `setInterval` | **0: never runs** | | 0 | 0 | 0, 0 | 0; 0 | 1.61 µs | 0 |
| red-blox's Clock | 40 | -0.8 ms, -1.1 ms | 5 | 1 | 10, 4 | **3; 9** | 1.55 µs | 909 µs |
| zycore `setInterval` | 37 or 38 | 15.9 ms, **607 ms** | **1** | 1 | 3, 1 | 1; 5 | 3.41 µs | 0 |
| tool_pack's Timer | 38 | -0.8 ms, **532 ms** | 4 or 5 | 1 | 9, 3 | 1; 5 or 6 | 5.41 µs | 1,295 µs |
| tool_pack's CallbackTimer | 37 or 38 | 15.9 ms, **607 ms** | 4 | **4 ("cannot cancel thread")** | 9, 3 | 1; 5 | 4.65 µs | 0 |
| Aloha's Timer | **0: never runs** | | 0 | 0 | 0, 0 | 0; 0 | 3.44 µs | 0 |

A repeat that keeps its schedule runs its 40th within a frame of 10 s. Each one that waits its period after the last run, or after the frame it ran in, loses up to a frame each time: by the 40th, half a second. After a stall of 1 s, the slots in it are missed; one that keeps its schedule but runs every missed slot runs them at once (sleitnick's no-drift Timer 4 in the frame after, red-blox's Clock 3 in 40 ms, one a frame), and comes to 9 in 2.4 s. By hand on a schedule skips them and comes to 6, as many as a drifting repeat. A stop in a callback ends a repeat that runs its callback on its own thread (`task.wait` loops) and not one that is called afresh each time (Heartbeat, rx). by hand on `task` and the usual loop can't cancel the thread they are running on from inside it; Rivet's `life.end()` can, since Rivet cancels a running thread later (`task.defer(task.cancel, item)`).

### Count down

| Version | Shown, from 5 | A second shown: earliest, latest |
|---|---|---|
| by hand: `task`, each wait to the next second from the start | 5 4 3 2 1 0 | 0.003 ms, 16.1 ms late |
| by hand: Heartbeat, the seconds left rounded up | 5 4 3 2 1 **-0** | 0.3 ms, 16.2 ms late |
| by hand: the usual way, `task.wait(1)` in a loop | 5 4 3 2 1 0 | 0.002 ms, **82.5 ms** late |
| **Rivet** `count_down(5, shown)` | 5 4 3 2 1 0 | 0.004 ms, **82.5 ms** late |
| set-timeout `setCountdown`, then 0 when its Promise resolves | 5 4 3 2 1 0 | 0.02 ms, **82.6 ms** late |
| Bytebit's Timer, `secondReached`, then 0 on `completed` | 5 4 3 2 1 0 | 1.0 ms early, 0.07 ms late |

`rivet.round.count_down` is the usual loop (framework/round.rivet), so it ends 16 ms later for every second it counts. The `-0` by hand is Luau's: `math.max(math.ceil(-0.0001), 0)` is `-0`, and `tostring` shows it (Luau 0.750). Bytebit's Timer shows each second within a millisecond, since it changes the number on the frame it changes.

### The round's clock

| Version | 180, 179.2, 60, 59.5, 0.4, 0, -0.5, 3725, 90061 s before the end | A call |
|---|---|---|
| by hand, careful: seconds rounded up, hours when there are some | 3:00, 3:00, 1:00, 1:00, 0:01, 0:00, 0:00, 1:02:05, 25:01:01 | 0.39 µs |
| by hand, the usual way: `string.format("%d:%02d", math.floor(left / 60), math.floor(left % 60))` | **2:59, 2:59**, 1:00 or 0:59, 0:59, 0:00, 0:00 or **-1:59, -1:59, 62:05, 1501:01** | 0.39 µs |
| **Rivet** `clock_to(ends)` | 3:00, 3:00, 1:00, 1:00, 0:01, 0:00, 0:00, 1:02:05, 25:01:01 | 0.49 µs |
| Nevermore `CountdownTextUtils.formatCountdown` | 3:00, **2:59, 60, 59, 0**, 0, 0, 1:02:05, 25:01:01 | **18.65 µs** |
| timespan `TimeSpan.fromSeconds(left).toString("%{M}:%{ss}")` | 3:00, **2:59**, 1:00, **0:59, 0:00**, 0:00, 0:00, **2:05, 1:01** | 5.13 µs |
| zycore `Time.toClockMinutesSeconds` | **02:59, 02:59**, 01:00 or 00:59, **00:59, 00:00**, 00:00 or **-1:59, -1:59, 62:05, 1501:01** | 0.66 µs |

Each is given the moment the round ends, as a game holds it, and reads the clock itself: so 180 s before is a few microseconds under 180 by the time the text is made, and one that rounds down shows `2:59` from the start. Nevermore shows seconds alone under a minute, as its doc says, and `0` for the last 0.99 s; timespan's `%{M}` is the minutes within the hour, so a longer round needs `%{H}`; zycore pads the minutes and shows a negative clock past the end.

### Cooldowns

| Version | Pressed at 0, 0.5 and 1.2 s, a 1 s cooldown | A press |
|---|---|---|
| by hand: the moment it is ready, on `os.clock()` | ran; held; ran | 0.06 µs |
| by hand: the usual flag, cleared by `task.delay` | ran; held; ran | 0.02 µs |
| **Rivet**: the moment it is ready, a `Moment` | ran; held; ran | 0.19 µs |
| Nevermore `DebounceTimer` (`IsDone`, `Restart`) | ran; held; ran | 0.15 µs |
| hammer's `interval` | **held**; held; ran | 0.09 µs |
| set-timeout `throttle` | ran; held, **then ran at 1.0 s with no press**; **held** | 0.22 µs |

hammer's interval starts its clock at the first call, so the first press never runs. set-timeout's throttle is a debounce with a trailing call: the press held at 0.5 s runs at 1.0 s on its own, and the press at 1.2 s is held. Rivet's press reads the server clock, 0.18 µs of its 0.19.

### Clocks

| Clock | A read | Minus `GetServerTimeNow()`, 10 servers | Smallest step | Over a wait |
|---|---|---|---|---|
| `os.clock()` | 0.03 µs | the seconds since the task began (0.45 to 0.54) | 0.08 µs | moves with itself |
| `time()` | 0.04 µs | 0: **it stays 0 in an execution task** | never moved | 0 |
| `tick()` | 0.04 µs | **-0.05 to -1.00 s** | 0.24 µs | moves as `os.clock()` |
| `os.time()` | 0.01 µs | -0.10 to -0.99 s | 1 s | in whole seconds |
| `DateTime.now()` | 0.26 µs | 0.000 to -0.001 s | 1 ms | moves as `os.clock()` |
| `workspace:GetServerTimeNow()` | 0.18 µs | 0 | 0.95 µs | moves as `os.clock()` |
| **Rivet** `Moment.now()` | 0.18 µs | 0 | 0.95 µs | moves as `os.clock()` |
| Nevermore TimeSyncService, on a server (a MasterClock: `tick()`) | 0.08 µs | as `tick()` | 0.24 µs | moves as `os.clock()` |
| zycore `Time.now()` (`GetServerTimeNow`) | 0.20 µs | 0 | 0.95 µs | moves as `os.clock()` |
| atlas `Time.timeZones.utc()` (`os.time()` less the zone `os.date("%z")` gives) | 0.25 µs | as `os.time()` | 1 s | in whole seconds |
| Scribe's `Clock.ServerNow()` (`GetService` and `GetServerTimeNow` each call) | 0.40 µs | 0 | 0.95 µs | moves as `os.clock()` |
| geode's Quartz clock (`DateTime.now()`) | 0.28 µs | 0.000 to -0.001 s | 1 ms | moves as `os.clock()` |

A server's own `tick()` is off the shared clock by up to a second, differently on each server, so a time from `tick()` saved by one server and read by the next is off by up to two. `os.time()` has whole seconds. `DateTime.now()` is the shared clock to the millisecond. Roblox's docs: `GetServerTimeNow` "returns the client's best approximation of the current time on the server", "monotonic", moving "at the same rate as the local clock to within 0.6%" ([Workspace.yaml](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/classes/Workspace.yaml), commit `f1ece7c`, 2026-12-12). atlas subtracts the zone from `os.time()`, which is already UTC: on a client away from UTC its clock is off by the zone, and a zone of `+0530` comes out as 5.3 hours.

## How the collection does it

[scripts/clocks.py](scripts/clocks.py) counts every clock read and wait in every Luau file that isn't a test, in 1,058 projects ([out/clocks.tsv](out/clocks.tsv)):

| Call | Uses | Projects |
|---|---|---|
| `os.clock()` | 3,562 | 276 |
| `os.time()` | 612 | 107 |
| `tick()` | 900 | 82 |
| `os.date()` | 87 | 43 |
| `DateTime.now()` | 108 | 38 |
| `time()` | 137 | 23 |
| `workspace:GetServerTimeNow()` | 82 | 17 |
| `task.wait()` | 3,593 | 252 |
| a frame event (Heartbeat, RenderStepped, Stepped) | 2,225 | 251 |
| `task.delay()` | 798 | 154 |
| `wait()`, Roblox's old one | 932 | 47 |
| `spawn()`, the old one | 457 | 28 |
| `delay()`, the old one | 134 | 18 |

The one clock that every side shares is read in 17 projects; the server's own clocks, which differ from it and between servers, in 82 (`tick()`) and 107 (`os.time()`). The 137 timer and clock files are listed with what each reads.

## What Rivet takes

**1. A repeat that keeps its schedule.** Rivet's repeat, as docs/style.md writes it, is a `spawn` with a `loop` of `await task.wait(n)`, and runs 38 of 40 in 10 s. by hand on a schedule runs all 40 at no cost a frame, and skips what a stall missed rather than running it all at once:

```rivet
spawn until life {
    loop {
        await task.wait(0.25)
        drop_coin()
    }
}
```

```rivet
every(0.25) until life {
    drop_coin()
}
```

```luau
-- what by hand: task does, and what `every` would write
task.spawn(function()
	local next = os.clock() + 0.25

	while true do
		task.wait(next - os.clock())
		next += 0.25

		local now = os.clock()

		if next <= now then
			next += (math.floor((now - next) / 0.25) + 1) * 0.25
		end

		drop_coin()
	end
end)
```

**2. `count_down` on the same schedule.** framework/round.rivet waits 1 s after each second it shows, so a count down from 5 ends 83 ms late. Waiting to the next whole second from the start ends it within a frame, as by hand on `task` did, with no new form:

```rivet
pub fn count_down(seconds: int, shown: fn(int)) {
    var left = seconds

    while left > 0 {
        shown(left)
        await task.wait(1)
        left -= 1
    }

    shown(0)
}
```

```rivet
pub fn count_down(seconds: int, shown: fn(int)) {
    let ends = Moment.now() + seconds
    var left = seconds

    while left > 0 {
        shown(left)
        await task.wait(ends - Moment.now() - (left - 1))
        left -= 1
    }

    shown(0)
}
```

**3. A repeat whose block stops runs again at its next turn.** An `on` block that stops ends that block alone ("A stop in one block ends that block alone", language.md); a `spawn` loop that stops ends the repeat for good, so one bad turn stops a game's coins until the server restarts. Heartbeat timers and rx run the next turn. An `every` block would run each turn on its own, as an `on` block does.

**4. The decisions' text.** `Moment` (decisions.md, 2026-12-15): the collection has libraries for this (Nevermore's TimeSyncService, which syncs a client to the server's `tick()` over a RemoteFunction; Chrono's clock per entity; zycore's `Time.now`; Scribe's `Clock`), and Roblox's docs now say what `GetServerTimeNow` is. Its speed, 0.26 µs a read against 0.06 for `os.clock()`, came out 0.18 against 0.03 here, on the faster servers. `rivet.time`: Nevermore, timespan and zycore have formatters, and the table above shows each against `clock_to`.

What stays: `Moment` is the clock every side shares and the fastest way to read it short of a cache; `after` is `task.delay` with nothing a frame; `clock_to` rounds up, so a round starts at 3:00 and shows 0:00 only at its end; a cooldown on a `Moment` holds the right presses for 0.19 µs.

**Taken** ([decisions/2026-12-15-0816-every-keeps-its-schedule.md](../decisions/2026-12-15-0816-every-keeps-its-schedule.md)): 1 and 3 are `every(0.25) until life { }`, 2 is `count_down` waiting to each whole second from its start, and 4 is in decisions.md. On Roblox, beside by hand on `task` (`ONLY="Rivet,by hand: task" ROBLOX=1 sh research/bench/clocks.sh`, 10 servers, the middle of each, [bench/clocks-every.out](bench/clocks-every.out)):

| | Rivet `every` | by hand: `task` | Rivet's `spawn` loop before |
|---|---|---|---|
| Ran in 10.1 s (40 due) | 40 | 40 | 38 |
| The 1st, the 40th late | 16.5 ms, 16.1 ms | 16.5 ms, 16.1 ms | 16.1 ms, 591 ms |
| A block that stops every time: ran in 0.55 s | 5 | 1 | 1 |
| A block that waits 0.3 s, every 0.1 s: started, at once | 3, 1 | 3, 1 | 3, 1 |
| The server stops 1 s: ran in the 40 ms after; in 2.4 s | 1; 6 | 1; 6 | 1; 5 or 6 |
| Start and cancel | 3.90 µs | 2.30 µs | 5.06 µs |
| 2,000 waiting, a frame | 0 | 0 | 0 |
| A count down from 5: its latest second | 16.5 ms | 16.5 ms | 83 ms (its 0) |

## Read, not run

- **Screens' own timers**, which count for a screen and are pain 40's: Fusion's `Stopwatch` (and KyleHercegg's fusion-3.0 copy), FusionFoundation's `useClock`, vide's `timeout` (and littensy's, synttx's oss and scythe copies), vide-foundation's `useClock`, Chance's `setInterval` (a Heartbeat accumulator that keeps the overshoot), fluid's `interval`, ink's `timer`, promptifier's `Timer` (a bar), and the React hooks: pretty-react-hooks' and pretty-roact-hooks' `useInterval`, `useTimeout` and `useTimer`, roact-hooked-plus, howmanysmall's react-hooks, liquid's `useInterval` and `useOsClock`, hook-bag's `useTimeout`.
- **Clocks for replication**, pain 46's: Chrono (Parihsz, and Tadas-M's rbxts copy), a clock per entity from `os.clock()` and each packet's arrival, smoothed; Lync's `Clock`, a network stamp that wraps.
- **Copies and parts**: Knit's `Timer` (rbxts-knit) is an older sleitnick Timer; reflex's `setInterval` is red-blox's Clock without the drop; replecs' demo `interval` is hammer's; Bytebit's BatchCollector makes Bytebit Timers.
- **Not a timer**: aya's `interval_set` (sets of numbers), EgoMoose's `Timeout` (a yield before Studio's script timeout), central's `TimeRegister` (frames by time), the Game Boy timers in Roblox-Luau-GB, jest-lua's fake timers and react-lua's profiler timer (tests and profiling), and the runtimes' own: luau-run, rodeo's Lute `time`, reasm's template, Phoenix's `std/time`, and roblox-engine-emulator's probes.
- **Games' own**: zombie-strike's `Interval` (`RealDelay` again after each call), its boss, join and day timers, TreasureIsland's and price-point's day clocks, slither's alert timer, RoQuest's time requirement, welcomestohell's `Interval` modifier (also in wthrblx's archive), lattice's bench timer, avalog's time, Lumina's time node, PrototypingPlugin's timer.
- **towerkit's** `timers.luau` and `Timer` (welcomestohell) have no license: counted, not run.

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit or npm version read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow. @rbxts/luau-polyfill is howmanysmall/luau-polyfill; its timers are jsdotlua's, also in @jsdotlua/timers 1.2.7. rx's npm package 7.8.2-rc.1 says Apache-2.0, its repository MIT.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [sleitnick Timer](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/timer) (`modules/timer`) | 192 | 63 | MIT | 2025-11-06 | 0 | 3 | 1 of 16 | yes |  |
| [littensy/set-timeout](https://github.com/littensy/set-timeout) | 242 | 321 | MIT | 2023-04-24 | 0 | 2 | 0 of 11 | no | 9,459 |
| [Bytebit-Org/roblox-Timer](https://github.com/Bytebit-Org/roblox-Timer) | 177 | 9 | MIT | 2023-10-05 | 0 | 4 | 2 of 16 | yes | 240 |
| [howmanysmall/luau-polyfill](https://github.com/howmanysmall/luau-polyfill) | 2,807 | 158 | MIT | 2025-03-16 | 0 | 2 | 5 of 11 | none | 2,646 |
| [lisachandra/rbxts-rx](https://github.com/lisachandra/rbxts-rx) | 7,987 | 55,306 | MIT | 2025-05-13 | 0 | 1 | 2 of 22 | no | 102 |
| [RsMan-Dev/rbxts-jsnatives](https://github.com/RsMan-Dev/rbxts-jsnatives) | 1,303 | 158 | MIT | 2025-05-16 | 0 | 3 | 8 of 31 | none | 197 |
| [red-blox Clock](https://github.com/red-blox/Util/tree/1722554b81/libs/Clock) (`libs/Clock`) | 18 | 0 | MIT (the folder's own) | 2023-06-06 | 0 | 1 | 1 of 3 | no |  |
| [zyrakia/zycore](https://github.com/zyrakia/zycore) | 2,976 | 1,037 | MIT | 2022-06-16 | 0 | 3 | 73 of 324 | none | 420 |
| [Velover/tool_pack](https://github.com/Velover/tool_pack) | 4,335 | 0 | MIT (package.json) | 2025-06-03 | 0 | 2 | 19 of 120 | none | 248 |
| [droblox/core](https://github.com/droblox/core) | 2,454 | 0 | MIT (package.json) | 2021-12-03 | 0 | 1 | 2 of 10 | none | 49 |
| [Nevermore cancellableDelay](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/cancellabledelay) (`src/cancellabledelay`) | 32 | 0 | MIT | 2026-11-25 | 9 | 4 | 14 of 63 | yes |  |
| [Nevermore CountdownTextUtils](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/countdowntext) (`src/countdowntext`) | 39 | 76 | MIT | 2026-12-11 | 37 | 3 | 6 of 69 | yes |  |
| [Nevermore DebounceTimer](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/debounce) (`src/debounce`) | 86 | 0 | MIT | 2026-11-25 | 12 | 4 | 11 of 52 | yes |  |
| [Nevermore TimeSyncService](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/timesyncservice) (`src/timesyncservice`) | 393 | 0 | MIT | 2026-12-11 | 62 | 3 | 16 of 217 | yes |  |
| [thegalaxydev/Aloha](https://github.com/thegalaxydev/Aloha) | 6,077 | 0 | MIT | 2025-02-10 | 0 | 1 | 18 of 95 | none |  |
| [Mark-Marks/hammer](https://github.com/Mark-Marks/hammer) | 801 | 407 | MIT | 2026-08-03 | 5 | 3 | 21 of 58 | yes |  |
| [noahwillcrow/roblox-ts_timespan](https://github.com/noahwillcrow/roblox-ts_timespan) | 307 | 876 | MIT | 2026-01-23 | 5 | 1 | 0 of 13 | none | 43 |
| [surfdev7/atlas](https://github.com/surfdev7/atlas) | 470 | 0 | MIT | 2022-01-09 | 0 | 2 | 7 of 43 | none | 139 |
| [ericplane/Scribe](https://github.com/ericplane/Scribe) | 34,424 | 82,322 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes |  |
| [geode Quartz](https://github.com/qvyra/geode/tree/d7a70addf5/src/Quartz) (`src/Quartz`) | 4,665 | 0 | MIT | 2026-11-24 | 35 | 1 | 13 of 35 | yes | 1,068 |

set-timeout has the most tests for its size and is the most used, and its one-shot runs early and its throttle runs on its own. The two that never run, jsnatives' interval and Aloha's Timer, have no tests of them. Nevermore's parts are kept up most (62 commits to TimeSyncService in a year), but its timer and cooldown have no tests. timespan's tests don't catch its README.

## So

The pain is two pains. The clock: Roblox has one clock every side shares, few games read it, and Rivet's `Moment` already makes it the only one a game can mix with seconds. The timers: no library is both cheap a frame and on schedule. Timers on `task` cost nothing while they wait and are never early, and drift when they repeat; the ones that keep a schedule are on Heartbeat and cost every frame. by hand on `task` with a schedule has both, and is what Rivet's repeat and `count_down` should write. The text: rounding up is what a count down needs, and only Rivet's `clock_to` and careful by hand do it.
