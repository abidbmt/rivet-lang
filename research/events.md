# Events between parts of a game: every library in the collection for pain 59

Read on 2026-12-15, for game 21 (Apiary) and Rivet's `event fn`. Pain 59: "Events between parts of a game need a signal library". The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts 14 projects under it. The collection holds 13 more that do the same job: sleitnick/signal, GoodSignal, Nevermore's Signal, red-blox's, SignalPlus, TrueSignal and stratiz/Signal as other projects carry them, and six npm packages from the census of npm (`@rbxts/signal`, `lemon-signal`, `goodsignal`, `rbx-better-signal`, `hidden-signal`, `lightsignal`). All 27 are run beside the same event by hand two ways and in Rivet; one, signal-plus, doesn't load. Seven more are read: reactive signals (pain 40) and wrappers for remotes (pain 12).

The answer first:

- **Rivet's `event fn` fires about as fast as a list by hand, and no other typed way comes close.** A fire heard by three handlers: by hand and Wire 0.16 µs, Rivet 0.20, LuauSignal 0.48, AcidSignal 0.56, eleven more 0.79 to 1.17, a BindableEvent 1.74. Nine libraries start a new thread for every handler at every fire and take 6.33 to 9.19.
- **Its watch is slow.** Connect a handler, fire once, end it: by hand and Wire 0.62 µs, LuauSignal 0.80, Rivet 2.89, 17th of 29. Rivet's `Lifetime` makes about ten tables for it.
- **The libraries disagree on everything games trip on.** Of the 26 that load, 15 call the newest handler first, 10 the oldest, and lightsignal changes from run to run. With Wire's `fire` and in SignalsTooling, a handler that stops ends the whole fire; with Wire's `fire` and by hand, one that waits holds it up. The four built on a BindableEvent run no handler before the fire returns, since the test place's signals are Deferred: a handler ended right after a fire never hears it (0 of 29,998), and a table arrives as a copy without its metatable.
- **Seven have a broken part.** Javelin's end ends the event's first handler, not the one ended. BetterSignal never takes an ended handler off its list, and its wait gives nothing. Ping's wait gives the first value alone. object-event's waits fail when one wakes another. SignalsTooling's waits wake two frames late with the last fire's values. LuauSignal hands every handler 10 values. signal-plus doesn't load.
- **Typing: Rivet catches both slips, and it is not alone.** Seven Luau libraries catch both in `--!strict` once the game writes the event's type out, and so does every typed roblox-ts package. The `event fn` decision said no Luau library could; that is wrong. Rivet needs nothing written. Six Luau versions catch neither.
- **Rivet takes two asks:** a cheaper watch, and a corrected decision. The rest of `event fn` stays: handlers called in place, oldest first, a thread only for a handler that can wait, and a stop that ends its own handler alone and prints Rivet lines.

How it was measured. The job is game 21's `gathered`: a bee sips from a flower, and three parts of the game hear it. Each library's version is a file in [bench/events/](bench/events/) (roblox-ts ones in [bench/events/ts/](bench/events/ts/), compiled by roblox-ts 3.0.0), written as its README writes it. Each hands [bench/events.luau](bench/events.luau) the library's own calls: make an event, connect, end a handler, fire, wait, once. Rivet's is [bench/events.rivet](bench/events.rivet) at -O1, its `on` blocks written in Rivet:

```rivet
pub event fn gathered(bee: Model, flower: Part, nectar: int)

pub fn listen() -> Lifetime {
    let life = Lifetime()

    on gathered until life |_, _, nectar| {
        total += nectar
    }

    life
}

pub fn wait_one(_event: int?) {
    let (_, _, nectar) = await gathered
    got += nectar
}
```

Three jobs are timed, each the middle of 5 rounds in a run:

```
a fire    gathered(bee, flower, nectar), heard by three handlers, 100,000 times
a watch   a fourth handler connected, one fire, the handler ended, 10,000 times
a wait    a thread waits for the next fire and takes its nectar, 10,000 times
```

A job's time ends once every handler has run: Roblox's own events are deferred on the test place (a `BindableEvent`'s handler ran after its `Fire` returned), so the bench lets deferred work run, inside the time. Then each version is asked the questions games trip on: the order handlers run in, a handler that stops with an error, a handler that waits, a handler started or ended during a fire, the values a handler gets, once, what a wait gives, ending a handler twice, and whether the handlers ran before the fire returned.

Every version runs in one Luau execution task, the versions in turn, so all of a run's times come from one server. There are 10 runs; Roblox's servers for these tasks come in two speeds, about 2.2 times apart ([bench/README.md](bench/README.md), "Two server speeds"), so each time is the median of the runs on the speed most runs had ([input-merge.py](bench/input-merge.py)). Every run is in [events-runs.out](bench/events-runs.out), the medians in [events.out](bench/events.out).

## Each one

Each version's answers on Roblox, the same in every run unless the cell says so ([events.out](bench/events.out)):

| Version | Order | A handler stops | A handler waits 0.05 s | Joined mid-fire, hears it | Ended mid-fire, still runs | What a handler gets | Once | What a wait gives | Handlers ran before the fire returned |
|---|---|---|---|---|---|---|---|---|---|
| by hand, a list | 1 2 3 | the rest run | **the fire waits for it** | no | yes | the table | yes | the values | yes |
| by hand, a BindableEvent | 3 2 1 | the rest run | the fire goes on | no | yes | **a copy, no metatable** | yes | a copy of the table | no |
| **Rivet event fn** | 1 2 3 | the rest run | the fire goes on | no | no | the table, the values typed | yes | the values, typed | yes |
| GoodSignal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| sleitnick/signal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| LemonSignal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| LimeSignal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| LuauSignal | 3 2 1 | the rest run | the fire goes on | no | yes | the table, **10 values** | yes | **10 values** | yes |
| LastTalon's signal | 1 2 3 | the rest run | the fire goes on | no | no | the table | none | none | yes |
| Javelin | 1 2 3 | the rest run | the fire goes on | yes | yes | the table | yes | the values | yes |
| AcidSignal | 1 2 3 | the rest run | the fire goes on | no | no | the table | yes | the values | yes |
| Wire | 1 2 3 | **the fire stops there** | **the fire waits for it** | no | no | the table | yes | the values | yes |
| object-event | 1 2 3 | the rest run | the fire goes on | yes | no | the table | none | **fails** in a loop of waits | yes |
| Nevermore Signal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| red-blox Signal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| SignalPlus | 1 2 3 | the rest run | the fire goes on | yes | no | the table | yes | the values | yes |
| TrueSignal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | none | the values | yes |
| stratiz Signal | 1 2 3 | the rest run | the fire goes on | no | no | the table | yes | the values | yes |
| @rbxts/signal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | no |
| @rbxts/goodsignal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| rbx-better-signal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| hidden-signal | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| lightsignal | changes run to run: 2 1 3, 1 3 2 | the rest run | the fire goes on | no/yes | no/yes | the table | yes | the values | yes |
| Beacon | 3 2 1 | the rest run | the fire goes on | no | yes | the table | yes | the values | yes |
| BetterSignal | 1 2 3 | the rest run | the fire goes on | yes | no | the table | none | **nothing** | yes |
| Ping | 3 2 1 | the rest run | the fire goes on | no | yes | **a copy, no metatable** | yes | **the first value only, a copy** | no |
| SignalsTooling | 1 2 3 | **the fire stops there** | the fire goes on | yes | no | the table | yes | **two frames late, the last fire's values** | yes |
| Emitter | 1 2 3 | the rest run | the fire goes on | yes | no | the table | none | none | yes |
| EventEmitter | 3 2 1 | the rest run | the fire goes on | no | yes | **a copy, no metatable** | yes | none | no |

- **A handler that stops.** Everywhere but two, the rest run and the error is printed once, as Roblox prints a stopped thread: `TaskScript:9032: no nectar`. Javelin and AcidSignal print a warning of their own instead (`[Code '4']: Error on a Connection of Event 'gathered'`, `[AcidSignal] ... error in callback`). Rivet prints a warning with Rivet lines, then the error:

  ```
  events.rivet:110: no nectar
    at events.rivet:110
    at events.rivet:79, in ring
    in the `on` at events.rivet:109
  ```

  Wire's `fire` and SignalsTooling call handlers where the fire is, without a `pcall`, so the stop goes up into the code that fired and the handlers after it never run. Wire has `fireSafe` and `fireAsync` for handlers that may stop or wait ([init.luau#L6-L7](https://github.com/Elentium/Wire/blob/e31aa403f376c37168a237c2af5379b1bb1edfbc/src/init.luau#L6-L7)); whoever fires has to know which kind every handler is.
- **A handler that waits** holds the fire up only by hand and in Wire's `fire`. GoodSignal runs a handler on a thread it keeps, and starts a new one when that one waits ([GoodSignal init.lua#L134-L139](https://github.com/PysephWasntAvailable/MethodTween/blob/9d7d954ee0b935eb1b5a68ac30b26a2f6640a2ff/Packages/_Index/stravant_goodsignal@0.2.1/goodsignal/src/init.lua#L134-L139)). Rivet calls each handler in place and starts a thread only for an `on` whose body can wait, which the compiler knows.
- **Built on a BindableEvent:** by hand, `@rbxts/signal`, Ping and EventEmitter. Roblox runs their handlers later, so none has run when the fire returns, a handler connected and ended around one fire hears nothing, and a table reaches the handler as a copy without its metatable.
- **Broken parts.** Javelin gives each handler the id `#parent+1` of the Javelin object, not of the event's list, so it is 1 every time, and ending any handler ends the event's first ([init.lua#L51](https://github.com/lettuce-magician/Javelin/blob/fc3ad78107d0d12a91e828b3338843ff6e51e1b7/src/init.lua#L51)); its watch heard 1 fire of 29,998. BetterSignal's `Disconnect` clears the handler but leaves it on the list ([BetterSignalConnection.ts#L12-L15](https://github.com/TrizaCorporation/BetterSignal-ts/blob/890c3433b675dcf256e43b36655afea401adebcd/src/BetterSignalConnection.ts#L12-L15)), so every fire walks every handler ever connected, and ending one twice stops with `attempt to call missing method 'Disconnect'`; its `Wait` resumes the thread with no values ([BetterSignal.ts#L35](https://github.com/TrizaCorporation/BetterSignal-ts/blob/890c3433b675dcf256e43b36655afea401adebcd/src/BetterSignal.ts#L35)). Ping's `wait` returns `Wait()[0]`, the first value ([index.ts#L108](https://github.com/zyrakia/rbxts-ping/blob/dab22f5f40ce5d9005413181da45488d161beabc/src/index.ts#L108)). object-event's `Fire` resumes the waiting threads of `self.Event.YieldQueue` but empties `self.YieldQueue` ([init.lua#L73-L78](https://github.com/ddavness/roblox-object-event/blob/e7ce6b52bda3517619c0f72afdd39aacc2e0ffff/init.lua#L73-L78)), so a thread is resumed again after it moved on: `cannot spawn non-suspended coroutine with arguments`. SignalsTooling's `Wait` checks once a frame whether a fire came ([Signal.ts#L105-L107](https://github.com/Bytebit-Org/roblox-SignalsTooling/blob/a0f2d5e845347c9e2326d137027568b614b3e750/src/Implementation/Signal.ts#L105-L107)): all 10,000 waits woke two frames late, each with the last of the 10,000 fires' values. LuauSignal passes ten values, whatever was fired ([init.luau#L38-L48](https://github.com/ffrostflame/LuauSignal/blob/52747dfb211851ef4d20c5611b407481ca61f5b2/src/init.luau#L38-L48)), so `select("#", ...)` is 10. signal-plus loads `Packages`, which its npm package doesn't have: `Packages is not a valid member of ModuleScript`.
- LastTalon's, Emitter and EventEmitter have no wait; LastTalon's, object-event, TrueSignal, BetterSignal and Emitter have no once. Every version let a handler be ended twice, but BetterSignal.

## Before it runs

Two slips, each in its own copy of each version's check ([bench/events-checks.py](bench/events-checks.py), [events-checks.out](bench/events-checks.out)): a fire that sends a string for the nectar, and a handler that names a fourth value the event never sends. Each check is the event typed as far as the library's own types go, as a typed game would write it ([bench/events/checks/](bench/events/checks/)):

```lua
--!strict
local gathered: Signal.Signal<Model, Part, number> = Signal.new()

gathered:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
```

Luau checks go to luau-lsp 1.71.0 with Roblox's types and a sourcemap that mounts every library, in `--!strict`. The roblox-ts libraries, and the npm packages written in Luau, which roblox-ts games use through their `.d.ts`, go to roblox-ts 3.0.0. Rivet's go to the compiler.

| Version | As written | A string for the nectar | A fourth value |
|---|---|---|---|
| By hand, a list (typed by the game) |  | `Expected 'number', but got 'string'` | `Expected (Model, Part, number) -> (), but got (Model, Part, number, unknown) -> ()` |
| By hand, a BindableEvent |  | no | no |
| **Rivet `event fn`** |  | `expected int, and this is string` | `this event gives 3 values` |
| GoodSignal | the nectar is `unknown`: `+` refused | no | an error about GoodSignal's own fields (`_handlerListHead`, `_fn` with four values) |
| sleitnick/signal |  | `Expected 'number', but got 'string'` | `Expected (Model, Part, number) -> (), but got (Model, Part, number, unknown) -> ()` |
| LemonSignal |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| LimeSignal |  | `Expected 'number', but got 'string'` | `Expected (Model, Part, number) -> (), but got (Model, Part, number, unknown) -> ()` |
| LuauSignal |  | `Expected 'number', but got 'string'` | `Expected (Model, Part, number) -> (), but got (Model, Part, number, unknown) -> ()` |
| LastTalon's signal | the nectar is `unknown`: `+` refused | no | no |
| Javelin | the nectar is `unknown`: `+` refused | no | no |
| AcidSignal |  | `Expected 'number', but got 'string'` | no |
| Wire |  | no | no |
| object-event | its type has no `Connect` or `Fire` | no | no |
| Nevermore Signal | the nectar is `unknown`: `+` refused | `Expected 'number', but got 'string'` | `Expected 'Model, Part, number', but got 'unknown, unknown, unknown, unknown'` |
| red-blox Signal |  | `Expected 'number', but got 'string'` | `Expected (Model, Part, number) -> (), but got (Model, Part, number, unknown) -> ()` |
| SignalPlus | its constructor gives `Signal<>`, not `Signal<Model, Part, number>` | `Expected 'number', but got 'string'` | `Expected (Model, Part, number) -> (), but got (Model, Part, number, unknown) -> ()` |
| TrueSignal | the nectar is `unknown`: `+` refused | no | no |
| stratiz Signal |  | `Expected 'number', but got 'string'` | `Expected (Model, Part, number) -> (), but got (Model, Part, number, unknown) -> ()` |
| @rbxts/signal |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| @rbxts/goodsignal |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| rbx-better-signal |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| hidden-signal |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| lightsignal | TS2345: a handler that returns nothing is refused (`Type 'void' is not assignable to type 'unknown[]'`) | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| Beacon |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| BetterSignal |  | no | no |
| Ping |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| SignalsTooling |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| Emitter |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| EventEmitter |  | TS2345 `'string' is not assignable to ... 'number'` | TS2345, the four-value handler not assignable |
| signal-plus | TS2307 `Cannot find module '@rbxts/signal-plus' or its corresponding type declarations` | no | TS7006 `Parameter 'scent' implicitly has an 'any' type`: strict TypeScript, not the library |

Rivet catches both with nothing written: `pub event fn gathered(bee: Model, flower: Part, nectar: int)` is the type. It is not alone. In `--!strict`, with the event's type written where it is made, a list by hand, sleitnick/signal, LimeSignal, LuauSignal, red-blox's, SignalPlus, stratiz/Signal and Nevermore's catch both; AcidSignal catches the string alone, and GoodSignal the fourth value alone, through an error about its own fields. Every roblox-ts package with types catches both. What Rivet adds is smaller than the `event fn` decision says: no type to write, no `--!strict` to remember, and messages that say what's wrong.

Six Luau versions catch neither, whatever the game writes: a BindableEvent, LastTalon's, Javelin, Wire, object-event and TrueSignal. BetterSignal's types take any handler. lightsignal's `.d.ts` refuses a handler that returns nothing, which every handler here is, and declares a class `signal` that its Luau doesn't have.

## Speed

µs, the median of the runs on the faster servers, 9 of 10 for every version, Roblox 0.750, 2026-12-15; fastest fire first:

| Version | A fire, three handlers | A watch: connect, fire, end | A wait and its fire |
|---|---|---|---|
| by hand, a list | 0.16 | 0.62 | 3.63 |
| Wire | 0.16 | 0.62 | 3.66 |
| **Rivet event fn** | 0.20 | 2.89 | 3.83 |
| LuauSignal | 0.48 | 0.80 | 4.10 |
| AcidSignal | 0.56 | 1.93 | 35.72 |
| @rbxts/goodsignal | 0.79 | 1.59 | 3.74 |
| hidden-signal | 0.79 | 1.42 | 5.28 |
| lightsignal | 0.80 | 1.38 | 3.56 |
| GoodSignal | 0.83 | 1.70 | 4.85 |
| sleitnick/signal | 0.83 | 1.53 | 5.36 |
| rbx-better-signal | 0.86 | 1.43 | 4.98 |
| SignalPlus | 0.89 | 1.84 | 4.84 |
| LemonSignal | 0.95 | 2.16 | 5.12 |
| red-blox Signal | 0.99 | 1.90 | 4.77 |
| LimeSignal | 1.04 | 2.11 | 5.17 |
| Nevermore Signal | 1.17 | 2.22 | 17.12 |
| by hand, a BindableEvent | 1.74 | 3.30 (heard none) | 6.01 |
| Ping | 2.08 | 4.21 (heard none) | 6.53 (the first value only) |
| EventEmitter | 2.09 | 4.02 (heard none) | none |
| @rbxts/signal | 2.41 | 4.16 (heard none) | 6.43 |
| Beacon | 6.33 | 9.62 | 13.50 |
| LastTalon's signal | 6.35 | 11.05 | none |
| Emitter | 6.35 | 9.79 | none |
| BetterSignal | 6.45 | 89.94 | 247.54 (gave nothing) |
| TrueSignal | 6.81 | 9.13 | 126.20 |
| stratiz Signal | 8.00 | 7.21 | 8.13 |
| object-event | 8.02 | 10.08 | fails |
| Javelin | 8.47 | 1.14 (heard 1; its end ends another handler) | not timed: it checks once a frame |
| SignalsTooling | 9.19 | 9.54 | 7.65 (woke two frames late) |
| signal-plus | doesn't load | | |

- **A fire.** By hand, Wire's `fire` and Rivet call each handler where the fire is: 0.16 to 0.20 µs. LuauSignal and AcidSignal follow, then eleven libraries at 0.79 to 1.17. The four on a BindableEvent take 1.74 to 2.41. The nine at 6.33 to 9.19 start a new thread for every handler at every fire, with `task.spawn` (Beacon, LastTalon's, Emitter, BetterSignal, TrueSignal, stratiz/Signal, object-event, Javelin) or `coroutine.wrap` (SignalsTooling).
- **A watch.** Rivet's 2.89 µs is 17th of 29, 4.7 times by hand. Off Roblox the `event fn` decision measured 0.88 against 0.31, 2.8 times. What it costs is under "What Rivet takes".
- **A wait.** By hand, lightsignal, `@rbxts/goodsignal`, Wire and Rivet take 3.56 to 3.83 µs. Nevermore's takes 17.12, AcidSignal's 35.72, TrueSignal's 126.20, which waits through a Promise, and BetterSignal's 247.54, whose list never shrinks.

## What Rivet takes

`event fn` keeps its design. Of the 29 versions it alone calls handlers in place and still lets a handler that waits leave the fire to go on, because the compiler knows which handlers can wait and starts a thread for those alone. The Luau it writes for two handlers, one that waits:

```lua
rivet_tie(rang:ConnectThread(rivet_thread("`on` at events.rivet:128", function()
	task.wait(0.05)
	table.insert(seen, "1")
end)), life)

rivet_tie(rang:Connect("`on` at events.rivet:133", function()
	table.insert(seen, "2")
end), life)
```

Wire leaves that choice to whoever fires, with three fires; Rivet's compiler makes it once for each handler.

Two asks, for the compiler's thread:

1. **A cheaper watch.** 2.89 µs, against 0.62 by hand. One `on ... until life`, one fire and the end make about ten tables: the `Lifetime`, its `items` and `threads` tables and the weak table's metatable, the handler, a copy of the list on connect and another on end, and on end a list of what to end, a pair for each, and the sort's function. A `Lifetime` could make `items` and `threads` when first used, end a single item without a list or a sort, and keep the sort's function at the top of the file. Target: by hand's 0.62 µs or near it.

   ```rivet
   on gathered until life |_, _, nectar| {
       heard += nectar
   }
   ```

2. **Correct the `event fn` decision** ([decisions.md](../decisions.md), 2026-12-15, `event fn`). It says a fire with a wrong value, or an `on` that names one too many, is "an error, which no Luau library can give": seven Luau libraries give both in `--!strict` once the game writes the type out (above). It says only the libraries that start a thread per handler let the fire go on while a handler waits: all but a list by hand and Wire's `fire` do. And it counts Wire and AcidSignal as without a license: Wire has an Apache-2.0 LICENSE since 2026-02-01, and AcidSignal names ISC in its package.json and MIT in its wally.toml.

## Read, not run

- **Reactive signals**, values that recompute when what they read changes, not events: [roblox/signals](https://github.com/roblox/signals/tree/2acb310643/modules/signals) and [luau-signals](https://github.com/maneetoo/luau-signals) (maneetoo) are run in [screens.md](screens.md) for pain 40, and [RsMan-Dev/rbxts-signals](https://github.com/RsMan-Dev/rbxts-signals) is run there, inside solid.
- **Wrappers for remotes**, whose events cross to the other side: [NetworkedSignals](https://github.com/Bytebit-Org/roblox-NetworkedSignals), [SimpleSignals](https://github.com/tacheometry/SimpleSignals), whose README says it is no longer updated, [net-eventemitter](https://github.com/Mixu78/net-eventemitter) and [rbx-remoteevent](https://github.com/karikera/rbx-remoteevent), compared in [remotes.md](remotes.md) for pain 12.
- **Signals inside other projects.** [scripts/signals.py](scripts/signals.py) finds 96 signal files in 82 projects, and 16 more projects with one inside a larger module ([out/signals.tsv](out/signals.tsv)). 26 projects carry sleitnick/signal and 12 GoodSignal, both run above. 7 carry Replica's own signal, 4 the one in lemur (a test tool's) and 4 Flipper's; each is part of a larger project, not a library of its own, so it is counted, not run.

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit or npm version read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow. A Wally copy inside another project, and an npm package with no repository here, has no history to count.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [GoodSignal](https://github.com/PysephWasntAvailable/MethodTween/tree/9d7d954ee0b935eb1b5a68ac30b26a2f6640a2ff/Packages/_Index/stravant_goodsignal@0.2.1/goodsignal) 0.2.1, Wally only (MethodTween's copy) | 105 | 0 | MIT |  |  |  |  |  |  |
| [sleitnick/signal](https://github.com/Sleitnick/RbxUtil/tree/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/signal) (`modules/signal`) | 312 | 171 | MIT | 2025-01-22 | 0 | 5 | 8 of 35 | yes |  |
| [@rbxts/lemon-signal](https://www.npmjs.com/package/@rbxts/lemon-signal) 1.2.0, npm only; its repository is gone | 221 | 0 | ISC (package.json) | 2024-10-18 (1.2.0) |  | 1 |  |  | 2,626 |
| [LimeSignal](https://github.com/CavefulGames/LimeSignal) | 299 | 18 | MIT | 2024-12-17 | 0 | 7 | 10 of 83 | none |  |
| [LuauSignal](https://github.com/ffrostflame/LuauSignal) | 197 | 616 | MIT | 2026-08-11 | 7 | 4 | 5 of 33 | none |  |
| [LastTalon's signal](https://github.com/LastTalon/signal) | 141 | 248 | MIT | 2023-08-14 | 0 | 1 | 1 of 7 | yes |  |
| [Javelin](https://github.com/lettuce-magician/Javelin) | 214 | 141 | MIT | 2023-07-18 | 0 | 3 | 1 of 11 | none |  |
| [AcidSignal](https://github.com/thecogumeta/rbx-acidsignal) | 320 | 222 | ISC (package.json), MIT (wally.toml) | 2026-04-07 | 8 | 1 | 3 of 8 | no | 32 |
| [Wire](https://github.com/Elentium/Wire) | 283 | 35 | Apache-2.0 | 2026-02-21 | 8 | 1 | 3 of 8 | none |  |
| [object-event](https://github.com/ddavness/roblox-object-event) | 93 | 0 | MIT | 2022-03-24 | 0 | 5 | 3 of 26 | none | 101 |
| [Nevermore Signal](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/signal) (`src/signal`) | 452 | 705 | MIT | 2026-12-08 | 30 | 7 | 19 of 124 | yes |  |
| [red-blox Signal](https://github.com/red-blox/Util/tree/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Signal) (`libs/Signal`) | 71 | 0 | MIT (the folder's own) | 2023-12-02 | 0 | 3 | 1 of 9 | no |  |
| [SignalPlus](https://github.com/NotBlackrus/PlayerAnimator/tree/8fc4c5894a19fe585531be207627705e49993f98/Packages/_Index/alexanderlindholt_signalplus@3.7.2/signalplus) 3.7.2, Wally (PlayerAnimator's copy) | 232 | 0 | MIT |  |  |  |  |  |  |
| [TrueSignal](https://github.com/revvy02/Tenet/tree/2b74c61f84b41ded69094a3867194ead58198039/Packages/_Index/revvy02_truesignal@1.0.2/truesignal) 1.0.2, Wally (Tenet's copy) | 179 | 312 | MIT |  |  |  |  |  |  |
| stratiz/Signal 1.1.1, Forest only | 101 | 0 | MIT |  |  |  |  |  |  |
| [@rbxts/signal](https://github.com/Validark/Roblox-TS-Libraries/tree/7dc35b738d80ef09b81770cec3d252dd5e3c1978/signal) (`signal`) | 34 | 0 | ISC | 2022-09-12 | 0 | 2 | 0 of 10 | none | 13,232 |
| [@rbxts/goodsignal](https://www.npmjs.com/package/@rbxts/goodsignal) 1.0.0, npm only | 105 | 0 | ISC (package.json) | 2023-01-02 (1.0.0) |  | 1 |  |  | 991 |
| [@rbxts/rbx-better-signal](https://www.npmjs.com/package/@rbxts/rbx-better-signal) 2.1.0, npm only | 547 | 0 | MIT (package.json) | 2024-08-04 (2.1.0) |  | 1 |  |  | 2,162 |
| [@rbxts/hidden-signal](https://www.npmjs.com/package/@rbxts/hidden-signal) 1.0.0, npm only | 115 | 0 | ISC (package.json) | 2024-04-08 (1.0.0) |  | 1 |  |  | 32 |
| [@rbxts/lightsignal](https://www.npmjs.com/package/@rbxts/lightsignal) 0.2.0, npm; its repository is on Codeberg | 69 | 0 | GPL-3.0-or-later | 2026-01-18 (0.2.0) |  | 1 |  |  | 21 |
| [Beacon](https://github.com/Sleitnick/rbxts-beacon) | 154 | 0 | MIT | 2023-05-08 | 0 | 2 | 1 of 15 | none | 2,600 |
| [BetterSignal](https://github.com/TrizaCorporation/BetterSignal-ts) | 50 | 0 | MIT | 2023-02-02 | 0 | 1 | 2 of 8 | none | 34 |
| [Ping](https://github.com/zyrakia/rbxts-ping) | 117 | 0 | MIT | 2025-09-20 | 0 | 3 | 3 of 22 | none | 178 |
| [SignalsTooling](https://github.com/Bytebit-Org/roblox-SignalsTooling) | 171 | 9 | MIT | 2024-11-23 | 0 | 4 | 11 of 72 | yes | 262 |
| [Emitter](https://github.com/hero-ku/emitter) | 53 | 0 | MIT | 2023-01-16 | 0 | 1 | 2 of 8 | none | 78 |
| [EventEmitter](https://github.com/Mixu78/eventemitter) | 126 | 127 | ISC (package.json) | 2020-12-17 | 0 | 1 | 0 of 6 | none | 30 |
| [signal-plus](https://github.com/rbxts-libraries/rbxts-signal-plus) | 1 | 0 | MIT | 2023-09-17 | 0 | 1 | 5 of 11 | none | 53 |

- 16 of the 27 have no tests. The most tested are Nevermore's (705 lines, run by CI), LuauSignal (616), TrueSignal (312), LastTalon's (248), AcidSignal (222) and sleitnick/signal (171, run by CI).
- Four had a commit in the last year: Nevermore's (30), AcidSignal (8), Wire (8) and LuauSignal (7).
- Most used on npm: `@rbxts/signal` (13,232 downloads a month, 26 packages depend on it), LemonSignal (2,626) and Beacon (2,600).
- lightsignal is GPL-3.0-or-later, the only copyleft license here.

## So

1. `event fn` stays as it is: handlers called in place, oldest first, a thread only for a handler that can wait, and a stop that ends its own handler alone, printed with Rivet lines. It fires in 0.20 µs, against 0.16 by hand and 0.79 to 1.17 for GoodSignal and the libraries most projects copy.
2. Never build it on a BindableEvent: under Deferred signals, the test place's, a handler ended right after a fire misses it, and a table arrives as a copy.
3. Ask the compiler's thread for a cheaper watch: 2.89 µs now, 0.62 by hand.
4. Correct the `event fn` decision: Luau libraries can type a fire, once the game writes the type and `--!strict`. Rivet's gain is that nothing has to be written.
