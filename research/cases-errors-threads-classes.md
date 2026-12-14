# Cases, errors, threads and classes: every library in the collection for pains 4, 8, 20 and 5

Read on 2026-12-14. Pain 4: "No real enums or cases with data. You use strings and tables, and nothing checks that every case is handled." Pain 8: "Errors are plain text. `pcall` loses what went wrong, and a failure is easy to ignore." Pain 20: "An error in a spawned thread is easy to lose, and hard to trace." Pain 5: "No classes yet, only a prototype behind flags. Objects are metatable boilerplate, and `:` versus `.` is a one-character run-time bug." The census ([census.md](census.md)) puts 7 projects under pain 4, 16 under pain 8, 6 under pain 20 and 4 under pain 5. util.luau, rlog and sentry-roblox sit under both 8 and 20, so this is 30 projects. 26 ran, each on the same job as its rivals, off Roblox and on Roblox, beside the same job by hand and in Rivet. The other 4 were read; [the rest](#the-rest-read-and-not-run) says why each was not run.

The answer first:

- **A `match` that leaves a case out: Rivet names the case before the game runs, and so do rbxts-pattern's types.** Rivet says ``this `match` misses `Tri` ``; rbxts-pattern says `NonExhaustiveError<{ type: "Tri"; ... }>`. ts-pattern says the same but does not load: its files import each other in a circle. variant and better-variant refuse it in an overload error of 2,169 and 3,701 characters, and at run time they return `nil`. Luau's checkers say nothing about a missing case, unless the code ends in a function that takes `never`.
- **Cases in Rivet cost what code by hand costs: 0.079 µs to make and match a shape on Roblox, by hand 0.071.** EnumList costs 0.091, enumerator 0.131, variant 0.73, better-variant 0.87, rbxts-pattern 11.5.
- **A Result nobody looks at is a compile error in Rivet and nowhere else.** Neither Luau solver nor TypeScript says a word about it in any of the 7 Result libraries. On Roblox a Rivet `Ok` passed up by `try` costs 0.033 µs, a failure 0.108; a second return value by hand 0.018 and 0.015; the Result libraries 0.37 to 0.93 µs either way. `error` and `pcall` cost 0.081 µs when nothing fails and 10.3 µs when something does.
- **Only one logger's text names the line that logged: Crecentez's `Error`, which also stops the code.** Of 7 loggers, set up as their READMEs say on a live server: Peek writes no error at all, since it compares level names as strings and `"ERROR" < "INFO"`. 3 stop the code at their error level. A debug line nobody sees costs 0.02 µs behind an `if` by hand and 0.19 to 6.5 µs in the loggers, most of which build the line before they drop it. @rbxts/log takes 109 µs to write one error line on Roblox.
- **A stop in a thread: only Rivet's `spawn` names both the line that stopped and where the thread started, as an error.** evaera's Promise names both in a warning, "Unhandled Promise rejection". Roblox's own `task.spawn` and every thread pool name the line only. red-blox's Promise says nothing unless awaited, and both Futures, util.luau's and red-blox's, leave their waiter waiting forever.
- **Rivet's `spawn` costs twice `task.spawn`: 4.5 µs against 2.3 on Roblox.** The three thread pools, which hand each call a thread that finished instead of making one, cost 0.45 to 0.48 µs. Each is under 30 lines.
- **Classes: Rivet's struct methods (#68) cost 0.088 µs a gun on Roblox, against 0.234 for a metatable class by hand, and both mistakes are compile errors.** Class++ costs 4.3 µs, and 6.2 with its default on, which gives every object a thread that wakes each second until the object is collected. A `.` for `:` stops every Luau library at run time with "attempt to index nil"; a misspelled field goes on without a word in all of them but Class++.
- **Reliability is thin.** Of the 26 that ran, 4 have tests that CI runs: EnumList, util.luau, rust-classes and petra. evaera's Promise, enumerator and rLog have tests that no CI runs. Only @rbxts/log (7,808 npm downloads a month), thread-utilities (1,972) and rust-classes (633) are much used.

How it was measured. Each library runs from its own code at the commit or npm version read, bundled with the job into one Luau file ([bench/README.md](bench/README.md)), off Roblox with Luau 0.750 (interpreted and native) and as a Luau execution task on the test place, built with `bundle.py --roblox` so that `type` and `typeof` are Roblox's own fast calls ([bench/README.md](bench/README.md#type-and-typeof-on-roblox)). Nothing is saved there. Times are medians of 9 runs, per call. Off Roblox `type` and `typeof` stay slow, so only the Roblox column says what a game pays. Rivet's rows are the Luau that `rivet luau` writes at -O1 from a Rivet program beside the bench, at main `97d45ee`. What the checkers say before a game runs: Rivet's compiler on the same program with the mistake made; `luau-analyze` 0.750 with both solvers ([bench/checks-luau/](bench/checks-luau/)); TypeScript 5.5.3, the version roblox-ts 3.0.0 pins, with roblox-ts's settings ([bench/checks-ts/](bench/checks-ts/)). Every verdict was the same off Roblox and on it.

## Cases with data (pain 4)

The job ([bench/cases.luau](bench/cases.luau), [bench/cases.rivet](bench/cases.rivet), run by [bench/cases.sh](bench/cases.sh), output in [bench/cases.out](bench/cases.out)): a shape is a circle with a radius, a rectangle with a width and height, or empty; `area` matches it. Then two mistakes, each in its own copy: a fourth case, a triangle, that the match leaves out, and the match misspelling `Circle` as `Circel`. "Make and match" is one shape made and matched, the three in turn.

| Library | Form | A case left out, before it runs | At run time | `Circel`, before it runs | At run time | µs on Roblox | interpreted | native |
|---|---|---|---|---|---|---|---|---|
| By hand: a `kind` field and an `if` chain | `{ kind = "Circle", r = 2 }` | luau-analyze: nothing | stops with our message, if the chain ends in one | old solver: `Type "Circle" \| "Empty" \| "Rect" cannot be compared with "Circel"`; new: nothing | stops with our message | 0.071 | 0.059 | 0.059 |
| By hand, ending in a function of `never` | the same, then `absurd(s)` | both solvers: ``Expected this to be unreachable, but got '{ b: number, h: number, kind: "Tri" }'`` | | | | | | |
| **Rivet** | `enum Shape { Circle(r: number) ... }`, `match` | ``this `match` misses `Tri` ``, and how to add it | | ``` `Shape` has no case `Circel` ```, did you mean `Circle`?, then twice ``no name `r` here`` | | 0.079 | 0.051 | 0.034 |
| By hand, Rivet's layout | `{ "Circle", 2 }` | | | | | 0.078 | 0.046 | 0.047 |
| [variant](https://github.com/roblox-aurora/rbx-variant/tree/42094534dd71c6d58b570109fffb61ef2fa8ddeb) 1.0.2 (@rbxts) | `variantModule({ Circle: fields<{ r: number }>() })`, `match(s, { Circle: ... })` | TS2769, 3,701 characters, saying ``Property 'default' is missing`` | returns `nil` ([match.ts#L119](https://github.com/roblox-aurora/rbx-variant/blob/42094534dd71c6d58b570109fffb61ef2fa8ddeb/src/match.ts#L119)) | TS2769: ``'Circel' does not exist ... Did you mean to write 'Circle'?`` | returns `nil` | 0.73 | 0.78 | 0.82 |
| better-variant 0.0.9 (@rbxts, npm only) | variant's form | TS2769, 2,169 characters, with ``Property 'Tri' is missing`` | returns `nil` | TS2769: ``'Circel' does not exist`` | returns `nil` | 0.87 | 1.06 | 1.07 |
| rbxts-pattern 1.0.2 (@rbxts, npm only) | `match(s).with({ type: "Circle" }, ...).exhaustive()` | ``NonExhaustiveError<{ type: "Tri"; b: number; h: number; }>``, 147 characters | stops: `Pattern matching error: no pattern matches value {"type":"Tri","h":2,"b":3}`, at the library's line (`out/init.lua` line 86) | ``Type '"Circel"' is not assignable to type 'Pattern<"Empty"> \| undefined'`` | stops, as above | 11.5 | 15.2 | 15.2 |
| ts-pattern 0.0.1 (@rbxts, npm only) | as rbxts-pattern | as rbxts-pattern | does not load: `Detected a circular dependency chain: patterns ⇒ is-matching ⇒ patterns` (`out/patterns.luau` line 10, `out/is-matching.luau` line 3) | TS2820: ``Did you mean '"Circle"'?`` | does not load | | | |
| [enumerator](https://github.com/howmanysmall/enumerator/tree/a0af2c3e25c6b08960861c211bcc83ad9df469eb) (`a0af2c3`) | `enumerator("Shape", { "Circle", "Rect", "Empty" })`, cases without data | nothing: typed `any` | stops with our message | nothing | stops: ``"Circel" (string) is not a valid member of Shape``, at the library's line ([init.lua#L8](https://github.com/howmanysmall/enumerator/blob/a0af2c3e25c6b08960861c211bcc83ad9df469eb/src/init.lua#L8)) | 0.131 | 0.103 | 0.099 |
| [EnumList](https://github.com/Sleitnick/RbxUtil/tree/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/enum-list) (RbxUtil `5437776`) | `EnumList.new("Shape", { ... })`, cases without data | nothing | stops with our message | nothing: `Shape.Circel` is `nil` ([init.luau#L38](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/enum-list/init.luau#L38)) | stops with our message, naming `Circle` | 0.091 | 0.069 | 0.070 |

Data in a case is a field beside the tag in every library: enumerator and EnumList have none, so their shapes keep the radius in a field of their own. Rivet's enums compile to arrays, `{"Circle", r}`, and a `match` to an `if` chain on the first slot; an empty case is one frozen table. The bench writes Rivet's layout by hand too: it costs what Rivet's Luau costs, and both cost what a `kind` field by hand does, within a tenth on Roblox.

## Errors as values (pain 8)

The job ([bench/results.luau](bench/results.luau), [bench/results.rivet](bench/results.rivet), [bench/results.sh](bench/results.sh), [bench/results.out](bench/results.out)): `buy(coins, price)` fails with "need more coins"; `buy_two` buys twice and passes a failure up; then a failure unwrapped, and a call whose Result nobody looks at.

| Library | Form | A Result nobody looks at | A failure passed up holds | A failure unwrapped | µs on Roblox, both bought | the second fails | interpreted, both / fails |
|---|---|---|---|---|---|---|---|
| By hand: a second return | `return nil, "need more coins"` | nothing | the text, no line | stops at our line | 0.018 | 0.015 | 0.017 / 0.014 |
| By hand: `error` and `pcall` | `error("need more coins")` | nothing | the text and the line it came from | stops at our line | 0.081 | 10.3 | 0.041 / 2.25 |
| **Rivet** | `Result[int, BuyError]`, `try`, `??`, `match` | compile error: "this gives back a Result, and nothing looks at it: what went wrong would be lost" | the error value, no line | no unwrap: `match`, `??` or `try` | 0.033 | 0.108 | 0.116 / 0.208 |
| [Result (util.luau)](https://github.com/lukadev-0/util.luau/tree/534e2fc7add2e7d7f7663857ff5ce4989bf47591/packages/result) (`534e2fc`) | `Result.err(e)`, `:unwrap()` | luau-analyze: nothing | the text, no line | stops at the caller's line ([lib.luau#L180-L182](https://github.com/lukadev-0/util.luau/blob/534e2fc7add2e7d7f7663857ff5ce4989bf47591/packages/result/lib.luau#L180-L182)) | 0.78 | 0.72 | 0.54 / 0.46 |
| [Resulty](https://github.com/yoheiyayoi/Resulty/tree/fe187278918697201e28956751d42288bcefa64d) (`fe18727`) | `Result.Err(e)`, `:unwrap()` | nothing | the text, no line | stops at the library's line: "Called unwrap on an Err value" | 0.44 | 0.47 | 0.31 / 0.28 |
| [rust-classes](https://github.com/Dionysusnu/rbxts-rust-classes/tree/341fcc39dc4121dd37000b5c8e53906435a249fc) 0.13.0 (@rbxts) | `Result.err(e)`, `:isErr()`, `:unwrap()` | TypeScript: nothing | the text, no line | stops at the library's line: "called \`Result.unwrap()\` on an \`Err\` value" | 0.92 | 0.91 | 0.61 / 0.57 |
| [oxalate](https://github.com/Axzurey/oxalate/tree/c0dc1aca4e0e555e79a5a7380d3f24ec20fe2bdd) 0.1.4 (@rbxts) | `Err(e)`, `.is_err()` | TypeScript: nothing | the text, no line | stops at the library's line | 0.92 | 0.93 | 0.62 / 0.57 |
| [@rbxts/result](https://github.com/Eisverygoodletter/rbxts-result/tree/06dd6f392c655776b1f1dace26de043cded72318) 1.1.0 | `Err.new(e)`, `.unwrap_ok()` | TypeScript: nothing | the text, no line | stops with a table, no text and no line ([index.ts#L47](https://github.com/Eisverygoodletter/rbxts-result/blob/06dd6f392c655776b1f1dace26de043cded72318/src/index.ts#L47)) | 0.75 | 0.69 | 0.47 / 0.44 |
| fp-source 0.1.0 (@rbxts, npm only) | `Result.err(e)`, `Result.flatMap` | TypeScript: nothing; and its own import fails, `Cannot find module '@rbxts/fp-source'`, since its package names no entry | the text, no line | stops at the library's line: "Tried to unwrap Err" | 0.37 | 0.40 | 0.24 / 0.23 |
| try 0.0.1 (@rbxts, npm only) | `createTry`, `onError` | | the text and its line | | 1.02 | 10.9 | 0.58 / 3.09 |

@rbxts/try does not load as npm lays it out: it requires `pack` from inside its own folder (`out/init.luau` line 5, `script.Parent:WaitForChild("pack")`), where npm never puts it, and `WaitForChild` with no time limit waits until it appears. The row is the bench with `pack` put where try looks. try runs the callback in `pcall`, so it costs what `error` and `pcall` cost. oxalate sets `__eq` and `__tostring` on its shared metatable each time it makes a Result ([result.ts#L4-L13](https://github.com/Axzurey/oxalate/blob/c0dc1aca4e0e555e79a5a7380d3f24ec20fe2bdd/src/std/result.ts#L4-L13)).

Rivet's `Ok` is the value itself and its `Err` a table `{rivet_err, e}`, so `try` is one `type(x) == "table"` test, and only a failure makes a table. A failure carries the error value, an enum, not a line: what went wrong is in the type, and a stop names the Rivet line where the game gave up.

## Loggers (pain 8)

The job ([bench/logs.luau](bench/logs.luau), [bench/logs.sh](bench/logs.sh), [bench/logs.out](bench/logs.out)): a shop logs that a player could not buy a sword with 5 coins when it costs 9, at the logger's error level, and logs a debug line that a live server should not show. Each logger is set up as its README sets it up, on a server outside Studio. Whatever reaches `print` and `warn` is caught. Then the cost of the debug line, and of the error line with `print` and `warn` writing nothing.

| Logger | An error logged writes, on Roblox | Stops the code | The text names the call's line | The debug line, live | µs on Roblox, debug line | error line | interpreted, debug / error |
|---|---|---|---|---|---|---|---|
| By hand: `warn`, and `if DEBUG` | `could not buy sword: 5 coins, needs 9` | no | no | not written | 0.020 | 0.22 | 0.009 / 0.14 |
| Peek 1.0.3 (@rbxts, npm only) | nothing: levels are compared as strings, `logEntry.level >= self.options.logLevel`, and `"ERROR" < "INFO"` (`out/init.luau` lines 5-8, 25, 45) | no | | not written | 0.46 | 0.68 | 0.26 / 0.41 |
| logger 1.0.2 (@rbxts, npm only) | nothing: its error level is `error` itself (`src/init.luau` lines 10-35) | yes: `[ERROR]: could not buy sword: 5 coins, needs 9` | no: the library's | not written outside Studio, but built first | 6.5 | 21.5 | 1.67 / 7.38 |
| [Logger (Crecentez)](https://github.com/Crecentez/Roblox-Logger-Module/tree/b9072bd1d4c989e26d070f0d3039c1dd4766a257) (`b9072bd`), `Error` | nothing: `Error` always throws ([init.lua#L269-L280](https://github.com/Crecentez/Roblox-Logger-Module/blob/b9072bd1d4c989e26d070f0d3039c1dd4766a257/init.lua#L269-L280)) | yes: `[Shop] :: could not buy sword 5 9 [TaskScript:9426]` | yes | written: `[DEBUG] [Shop] :: buying sword`; only a game attribute turns it off, with every warning ([init.lua#L322](https://github.com/Crecentez/Roblox-Logger-Module/blob/b9072bd1d4c989e26d070f0d3039c1dd4766a257/init.lua#L322)) | 1.90 | 13.3 | 0.93 / 4.60 |
| Logger (Crecentez), `Warn` | `[Shop] :: could not buy sword 5 9` | no | no | | | 2.33 | / 1.45 |
| [rLog](https://github.com/daymxn/rlog/tree/f6679f4b532ed2bebe7ae53a0e256c206ce947f0) 0.8.0 (@rbxts) | `[ERROR]: could not buy`, then its data as JSON | no | no | not written: warnings and up outside Studio ([index.ts#L362](https://github.com/daymxn/rlog/blob/f6679f4b532ed2bebe7ae53a0e256c206ce947f0/src/configuration/index.ts#L362)) | 0.19 | 7.0 | 0.12 / 7.90 |
| [Log (rbxts-sleitnick-log)](https://github.com/howmanysmall/rbxts-sleitnick-log/tree/78377d25297a1e5ccf2f6058bbf2fa9b06c33421) 1.1.7 | `TaskScript: [Error] could not buy sword`, then its data as `table: 0x...` | no | no | not written, with the LogConfig its README starts with, `return "Info"`; without one it warns "Missing LogConfig?" and writes debug lines | 1.38 | 2.15 | 0.72 / 1.46 |
| [ez-log](https://github.com/R-unic/rbx-ez-log/tree/63804b7f4cc90af832f76b261826154467a05ff8) 1.0.3 (@rbxts), `fatal` | nothing | yes: `[FATAL] [19:32:20] could not buy ...` | no: the library's | written: it has no levels to drop, so the bench's debug line is `info` | 4.6 | 15.9 | 1.68 / 4.66 |
| ez-log, `warn` | `[WARNING] [19:32:20] could not buy sword: 5 coins, needs 9` | no | no | | | 5.0 | / 2.19 |
| [Log (@rbxts/log)](https://github.com/roblox-aurora/rbx-log/tree/b1dd9edb3c0faa6a3d851e50c81d529abb3df8ad) 0.6.3 | `[ERR] could not buy sword: 5 coins, needs 9` | no | no | not written: Information and up ([Logger.ts#L13](https://github.com/roblox-aurora/rbx-log/blob/b1dd9edb3c0faa6a3d851e50c81d529abb3df8ad/src/Logger.ts#L13)) | 0.37 | 109 | 0.16 / 53.1 |

Where the time goes. logger makes the whole event, its template filled in and a timestamp, before it asks whether a debug line is wanted. sleitnick's Log makes a LogItem and a `debug.traceback` on every call, wanted or not ([init.luau#L664](https://github.com/howmanysmall/rbxts-sleitnick-log/blob/78377d25297a1e5ccf2f6058bbf2fa9b06c33421/src/init.luau#L664)). @rbxts/log parses the template twice for each line it writes, once to fill it in and once to print it, and writes the time as an ISO date and reads it back ([Logger.ts#L81](https://github.com/roblox-aurora/rbx-log/blob/b1dd9edb3c0faa6a3d851e50c81d529abb3df8ad/src/Logger.ts#L81), [LogEventRobloxOutputSink.ts#L35](https://github.com/roblox-aurora/rbx-log/blob/b1dd9edb3c0faa6a3d851e50c81d529abb3df8ad/src/Core/LogEventRobloxOutputSink.ts#L35)); the repository is at 0.7.0, which npm does not have, and both do this. ez-log reads the clock for every line. Crecentez's groups key each line by the millisecond it was logged, so two lines in the same millisecond keep only the second ([init.lua#L191](https://github.com/Crecentez/Roblox-Logger-Module/blob/b9072bd1d4c989e26d070f0d3039c1dd4766a257/init.lua#L191)).

ez-log types its `warn` as returning `never` ([index.ts#L44](https://github.com/R-unic/rbx-ez-log/blob/63804b7f4cc90af832f76b261826154467a05ff8/src/index.ts#L44)), though it returns. With the logger typed, `const logger: Logger = ...`, TypeScript then takes a function that warns and ends without its `return` as complete: no error, where the same function with Roblox's `warn` gets TS2366, "Function lacks ending return statement" ([bench/checks-ts/logs](bench/checks-ts/logs)).

## A stop in a thread (pain 20)

The job ([bench/threads.luau](bench/threads.luau), [bench/threads.rivet](bench/threads.rivet), [bench/threads.sh](bench/threads.sh), [bench/threads.out](bench/threads.out)): a thread runs `job`, which calls `middle`, which calls `deep`, which stops with "out of ammo". Each library starts it its own way. On Roblox the bench listens to `ScriptContext.Error` and `LogService.MessageOut` and prints what the game is told: how many reports, whether one names the line that stopped and where the thread was started. Then whatever waits on the thread, if the library has a way to wait. Speed is a thread that ends at once.

| Starter | What the game is told, on Roblox | Names the line that stopped | Names where it started | The waiter | µs on Roblox | interpreted | native |
|---|---|---|---|---|---|---|---|
| `task.spawn` | an error: `TaskScript:4565: out of ammo`, one frame | yes | no | | 2.32 | 0.42 | 0.43 |
| `task.defer` | the same | yes | no | | 3.31 | 1.96 | 1.85 |
| `coroutine.wrap` | nothing: the stop goes to the caller, as a `pcall` there sees it | | | the caller's `pcall`: `false, out of ammo` | 3.50 | 0.47 | 0.50 |
| **Rivet's `spawn`** | an error: `threads.rivet:5: out of ammo`, `at threads.rivet:5`, ``in the `spawn` at threads.rivet:15`` | yes, the Rivet line | yes | | 4.48 | 1.18 | 2.06 |
| [FastSpawn](https://github.com/HowManySmall/thread-utilities/blob/d513940079600bc88dc2f2be0d706f7c8e1815b5/src/FastSpawn.luau#L28-L40) (thread-utilities `d513940`) | an error, the line and the pool's two frames | yes | no | | 0.45 | 0.25 | 0.27 |
| FastDefer (thread-utilities) | the same | yes | no | | 0.83 | 0.52 | 0.49 |
| [Spawn (red-blox Util)](https://github.com/red-blox/Util/blob/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Spawn/Spawn.luau#L14-L24) (`1722554`) | the same | yes | no | | 0.48 | 0.23 | 0.23 |
| [threadpool (util.luau)](https://github.com/lukadev-0/util.luau/blob/534e2fc7add2e7d7f7663857ff5ce4989bf47591/packages/threadpool/lib.luau#L8-L32) | the same | yes | no | | 0.47 | 0.22 | 0.25 |
| [Future.spawn (util.luau)](https://github.com/lukadev-0/util.luau/blob/534e2fc7add2e7d7f7663857ff5ce4989bf47591/packages/future/lib.luau#L81-L85) | the same | yes | no | waits forever: the future is never finished | 1.46 | 0.58 | 0.49 |
| [Future (red-blox Util)](https://github.com/red-blox/Util/blob/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Future/Future.luau#L91) | the same | yes | no | waits forever | 3.04 | 0.75 | 0.72 |
| [Promise (evaera)](https://github.com/evaera/roblox-lua-promise/tree/031d429c82ee458a849e79fa523523bd349d7695) 4 (`031d429`) | a warning: `Unhandled Promise rejection:` with the line, then `Promise created at:` ([init.lua#L1743](https://github.com/evaera/roblox-lua-promise/blob/031d429c82ee458a849e79fa523523bd349d7695/lib/init.lua#L1743)) | yes | yes | `await` gives `false` and the error | 11.0 | 4.67 | 4.58 |
| [Promise (red-blox Util)](https://github.com/red-blox/Util/blob/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Promise/Promise.luau#L392-L414) | nothing | | | `Await` throws it again, at its own line: `TaskScript:3112: TaskScript:4565: out of ammo` | 6.04 | 3.11 | 3.04 |

On Roblox every traceback had one frame where the code has three: Luau inlined `deep` and `middle` into `job`, and Roblox names `deep`'s line as `function job`. Rivet's trace shows the same one Rivet line, then the `spawn`. evaera's Promise takes a `debug.traceback` each time a Promise is made, to say later where it was made ([init.lua#L350](https://github.com/evaera/roblox-lua-promise/blob/031d429c82ee458a849e79fa523523bd349d7695/lib/init.lua#L350)): that is most of its 11 µs. The three pools keep a thread waiting between calls and reuse it, so a call costs a resume, not a new thread; a stop kills that thread and the next call makes another.

## Classes (pain 5)

The job ([bench/classes.luau](bench/classes.luau), [bench/classes.rivet](bench/classes.rivet), [bench/classes.sh](bench/classes.sh), [bench/classes.out](bench/classes.out)): a gun with ammo, `fire` and `reload`. Made, fired three times and reloaded. Then two mistakes: `gun.fire()` for `gun:fire()`, and `gun.ammmo = 5`. In Rivet a method is always called with `.`, so the first mistake has no Rivet form; the nearest is calling the method on the struct's name, `Gun.fire()`.

| Library | Form | `.` for `:`, before it runs | at run time | `ammmo`, before it runs | at run time | µs on Roblox | interpreted | native |
|---|---|---|---|---|---|---|---|---|
| By hand: a metatable | `Gun.__index = Gun`, `setmetatable({ ammo = n }, Gun)` | both solvers: `Argument count mismatch` | stops: "attempt to index nil with 'ammo'", at the method's line | both: `Cannot add property 'ammmo' to table 'Gun'` | goes on: fires once, gives 9 | 0.234 | 0.286 | 0.234 |
| **Rivet** | `struct Gun { ammo: int  fn fire(self) ... }`, `gun.fire()` | `` `fire` is called on a Gun: `gun.fire(...)` `` | | ``` `Gun` has no field `ammmo` ```, did you mean `ammo`? | | 0.088 | 0.123 | 0.088 |
| [Class++](https://github.com/TenebrisNoctua/ClassPP/tree/3fd1d3b98a37d3a5b4ba6ca45d6035d89ad6731c) 2.3.1 (`3fd1d3b`), its destroy off | `class("Gun")({ constructor = ..., Public = { ammo = 0, fire = ... } })` | new solver: `Argument count mismatch`, and a false `Property ammo of table '{ read ammo: number }' is read-only`; old: `Unknown type used in - operation` | stops, as by hand | nothing | stops: `{Class++}: This class has no member named "ammmo".`, with a stack trace that starts at that line ([init.luau#L331](https://github.com/TenebrisNoctua/ClassPP/blob/3fd1d3b98a37d3a5b4ba6ca45d6035d89ad6731c/src/init.luau#L331)) | 4.34 | 7.27 | 5.07 |
| Class++, its destroy on (the default) | the same | | | | | 6.22 | 13.1 | 7.19 |
| [ClasseV2](https://github.com/Podushka-Hrenov/ClasseV2/tree/5749a2c177f7004f7ac41bde1603ddefc3b2ec38) (`5749a2c`) | `Classe.meta(...)`, `construct`, `build` | new solver: `Cannot call a value of type *error-type*`, among false errors on the class itself (`Type function instance getmetatable<unknown> is uninhabited`); old: nothing | stops, as by hand | new solver: `Cannot add property 'ammmo'`; old: nothing | goes on, gives 9 | 0.274 | 0.441 | 0.294 |
| [petra](https://github.com/luau-ecs/petra/tree/43ce5d55fc88b689e9256b1e5806ee4e64f7135d) (`43ce5d5`) | a trait, `petra.fn()`, then `struct(Fires)({ ammo = petra.prop() })` | new solver: `Argument count mismatch`; old: `Unknown type used in - operation` | stops, as by hand | new solver: `Cannot add property 'ammmo'`; old: nothing | goes on, gives 9 | 0.340 | 0.496 | 0.401 |

Class++ makes each object a `newproxy` with its own metatable and, with `autoObjectDestruction` on, as it ships ([init.luau#L38](https://github.com/TenebrisNoctua/ClassPP/blob/3fd1d3b98a37d3a5b4ba6ca45d6035d89ad6731c/src/init.luau#L38)), starts a thread for each object that wakes every second until the object is collected ([init.luau#L150-L155](https://github.com/TenebrisNoctua/ClassPP/blob/3fd1d3b98a37d3a5b4ba6ca45d6035d89ad6731c/src/init.luau#L150-L155)). ClasseV2 requires its types as `require(script.Types)` ([Classe.luau#L3](https://github.com/Podushka-Hrenov/ClasseV2/blob/5749a2c177f7004f7ac41bde1603ddefc3b2ec38/src/Classe.luau#L3)), a child, while the repository keeps them beside it; the bench mounts them as a child. Rivet's methods compile to plain functions called directly, `Gun_fire(g)`, on a plain table: no metatable and no lookup, which is why Rivet costs less than half the metatable by hand.

## The rest: read and not run

- **[flamework-meta-utils](https://github.com/R-unic/flamework-meta-utility/tree/b0d7ed58625c8024d3eb52a11396a8211af28787)** (pain 4) is macros for Flamework's TypeScript transformer: `enumKey<typeof Abc, Abc.A>()` compiles to `"A"`, and `deunify<T>()` to the list of a union's members ([macros.ts#L5-L11](https://github.com/R-unic/flamework-meta-utility/blob/b0d7ed58625c8024d3eb52a11396a8211af28787/src/macros.ts#L5-L11)). Nothing of it runs without that transformer, so there is no run time to time; what it does at build time is what Rivet's compiler does for its own enums.
- **[rbx-react-error-boundary](https://github.com/cool-organization/rbx-react-error-boundary/tree/3e36ab7c54a12eb735e6302603a91c9c2812b12c)** (pains 8 and 40) is a React component that catches an error in the screen below it and shows a fallback ([error-boundary.lua#L164-L171](https://github.com/cool-organization/rbx-react-error-boundary/blob/3e36ab7c54a12eb735e6302603a91c9c2812b12c/src/error-boundary.lua#L164-L171)). It needs a React for Roblox the bench does not mount, and it answers a stop in a screen, which [screens.md](screens.md) covers.
- **[sentry-roblox](https://github.com/mutex-lock/sentry-roblox/tree/ae6be33b3c98c03936d9fe28b1f844d2a099faff)** (pains 8 and 20) listens to `ScriptContext.Error` and `LogService.MessageOut`, as the threads bench does, and sends each report to Sentry over `HttpService` ([ScriptContextError.luau#L22](https://github.com/mutex-lock/sentry-roblox/blob/ae6be33b3c98c03936d9fe28b1f844d2a099faff/src/Integrations/ScriptContextError.luau#L22), [Transport.luau#L58](https://github.com/mutex-lock/sentry-roblox/blob/ae6be33b3c98c03936d9fe28b1f844d2a099faff/src/Transport.luau#L58)). Running it means sending to an outside service, so it was read only. It can send only what Roblox tells the game, which the threads table shows.
- **[rlog](https://github.com/daymxn/rlog/tree/f6679f4b532ed2bebe7ae53a0e256c206ce947f0)'s contexts** (pain 20) ran as a logger above. A `LogContext` gives every line logged through it the same correlation id ([log-context.ts#L63-L69](https://github.com/daymxn/rlog/blob/f6679f4b532ed2bebe7ae53a0e256c206ce947f0/src/context/log-context.ts#L63-L69)), so lines from one request can be found across waits; the game passes the context by hand.
- **[SecureClasses](https://github.com/Green-Screen/SecureClasses/tree/260e7add4514ec4d6084555c99780b1f4aa2c5c8)** (pain 5) has no license, in its repository or a manifest, so it is only counted.

## Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders, or TypeScript for the roblox-ts packages. Bug fixes are commits whose message says fix; npm downloads are the last month's.

**Cases (pain 4)**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [variant](https://github.com/roblox-aurora/rbx-variant) | 296 | 0 | MPL-2.0 | 2022-12-30 | 0 | 2 | 1 of 13 | none |  | 183 |
| [@rbxts/better-variant](https://www.npmjs.com/package/@rbxts/better-variant) | npm only | | | 2024-06-30 (0.0.9) | | | | |  | 111 |
| [@rbxts/ts-pattern](https://www.npmjs.com/package/@rbxts/ts-pattern) | npm only | | | 2024-10-14 (0.0.1) | | | | |  | 44 |
| [@rbxts/rbxts-pattern](https://www.npmjs.com/package/@rbxts/rbxts-pattern) | npm only | | | 2022-04-06 (1.0.2) | | | | |  | 58 |
| [enumerator](https://github.com/howmanysmall/enumerator) | 709 | 185 | MIT | 2021-11-03 | 0 | 3 | 7 of 52 | no |  | 84 |
| [EnumList](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/enum-list) (`modules/enum-list`) | 79 | 80 | MIT | 2024-12-10 | 0 | 4 | 2 of 10 | yes |  |  |
| [flamework-meta-utils](https://github.com/R-unic/flamework-meta-utility) | 68 | 0 | None; package.json says ISC | 2025-06-23 | 0 | 2 | 1 of 14 | none |  | 150 |

**Errors and logs (pain 8)**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [util.luau result](https://github.com/lukadev-0/util.luau/tree/534e2fc7ad/packages/result) (`packages/result`) | 280 | 373 | MIT | 2025-09-02 | 0 | 2 | 2 of 11 | yes |  |  |
| [Resulty](https://github.com/yoheiyayoi/Resulty) | 197 | 0 | MIT | 2025-11-30 | 0 | 2 | 0 of 7 | none |  |  |
| [rust-classes](https://github.com/Dionysusnu/rbxts-rust-classes) | 1,607 | 668 | MPL-2.0 | 2024-09-19 | 0 | 3 | 42 of 232 | yes |  | 633 |
| [oxalate](https://github.com/Axzurey/oxalate) | 429 | 0 | None; package.json says ISC | 2025-04-25 | 0 | 1 | 0 of 4 | none |  | 61 |
| [@rbxts/result](https://github.com/Eisverygoodletter/rbxts-result) | 64 | 0 | None; package.json says ISC | 2023-07-04 | 0 | 1 | 2 of 9 | none |  | 46 |
| [fp-source](https://www.npmjs.com/package/@rbxts/fp-source) | npm only | | | 2026-09-07 (0.1.0) | | | | |  | 29 |
| [try](https://www.npmjs.com/package/@rbxts/try) | npm only | | | 2024-09-10 (0.0.1) | | | | |  | 32 |
| [Peek](https://www.npmjs.com/package/@rbxts/peek) | npm only | | | 2025-09-15 (1.0.3) | | | | |  | 36 |
| [logger](https://www.npmjs.com/package/@rbxts/logger) | npm only | | | 2025-11-25 (1.0.2) | | | | |  | 38 |
| [Logger (Crecentez)](https://github.com/Crecentez/Roblox-Logger-Module) | 343 | 0 | MIT | 2026-06-20 | 8 | 1 | 1 of 8 | none |  |  |
| [rLog](https://github.com/daymxn/rlog) | 958 | 553 | Apache-2.0 | 2024-09-03 | 0 | 1 | 1 of 7 | no |  | 38 |
| [Log (rbxts-sleitnick-log)](https://github.com/howmanysmall/rbxts-sleitnick-log) | 634 | 0 | MIT | 2024-03-21 | 0 | 2 | 2 of 13 | none |  | 121 |
| [ez-log](https://github.com/R-unic/rbx-ez-log) | 56 | 0 | None; package.json says ISC | 2026-01-13 | 1 | 1 | 1 of 5 | none |  | 52 |
| [Log (@rbxts/log)](https://github.com/roblox-aurora/rbx-log) | 802 | 0 | MIT | 2026-10-28 | 2 | 2 | 13 of 45 | none |  | 7,808 |
| [sentry-roblox](https://github.com/mutex-lock/sentry-roblox) | 853 | 0 | BSD | 2025-07-08 | 0 | 6 | 18 of 130 | no |  | 41 |
| [rbx-react-error-boundary](https://github.com/cool-organization/rbx-react-error-boundary) | 260 | 0 | None; package.json says MIT | 2023-08-04 | 0 | 1 | 0 of 2 | none |  | 37 |

**Threads (pain 20)**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Promise (evaera)](https://github.com/evaera/roblox-lua-promise) | 867 | 1,429 | MIT | 2023-10-15 | 0 | 13 | 22 of 188 | none |  |  |
| [thread-utilities](https://github.com/HowManySmall/thread-utilities) | 234 | 0 | MIT | 2025-04-01 | 0 | 2 | 0 of 13 | none |  | 1,972 |
| [Spawn (red-blox)](https://github.com/red-blox/Util/tree/1722554b81/libs/Spawn) (`libs/Spawn`) | 21 | 0 | MIT (the folder's own) | 2024-01-13 | 0 | 3 | 1 of 6 | no |  |  |
| [Future (red-blox)](https://github.com/red-blox/Util/tree/1722554b81/libs/Future) (`libs/Future`) | 89 | 0 | MIT (the folder's own) | 2023-10-03 | 0 | 2 | 3 of 4 | no |  |  |
| [Promise (red-blox)](https://github.com/red-blox/Util/tree/1722554b81/libs/Promise) (`libs/Promise`) | 353 | 0 | MIT (the folder's own) | 2023-07-19 | 0 | 1 | 3 of 6 | no |  |  |
| [threadpool (util.luau)](https://github.com/lukadev-0/util.luau/tree/534e2fc7ad/packages/threadpool) (`packages/threadpool`) | 27 | 37 | MIT | 2025-09-02 | 0 | 2 | 1 of 8 | yes |  |  |
| [Future (util.luau)](https://github.com/lukadev-0/util.luau/tree/534e2fc7ad/packages/future) (`packages/future`) | 162 | 177 | MIT | 2025-09-02 | 0 | 2 | 1 of 12 | yes |  |  |

**Classes (pain 5)**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Class++](https://github.com/TenebrisNoctua/ClassPP) | 1,081 | 0 | MIT | 2026-06-02 | 30 | 2 | 3 of 108 | no |  |  |
| [ClasseV2](https://github.com/Podushka-Hrenov/ClasseV2) | 219 | 0 | MIT | 2026-04-19 | 16 | 1 | 0 of 16 | none |  |  |
| [petra](https://github.com/luau-ecs/petra) | 6,853 | 1,129 | MIT | 2026-09-04 | 23 | 1 | 0 of 22 | yes |  |  |
| [SecureClasses](https://github.com/Green-Screen/SecureClasses) | 207 | 58 | None | 2026-06-25 | 37 | 1 | 1 of 34 | none |  |  |

## So

- **Cases and classes need nothing from these libraries.** Rivet's `match` and struct methods already do what the best of them do, checked when the game builds, at the cost of code by hand or less. One gap: after an unknown case, ``Circel(r) => ...``, the compiler goes on to say twice that `r` has no name. It should skip the names an arm binds when it does not know the arm's case.
- **A Result costs a `type` test, and a failure a table.** Rivet's `Ok` costs 1.8 times a second return by hand on Roblox and its `Err` 7 times; the libraries cost 20 to 60 times. The compile error on a Result nobody looks at is Rivet's alone, and it stays.
- **If Rivet gets log levels, the level is checked before the line is built.** Every logger here but rLog and @rbxts/log builds most of its line before it drops it, and none says in its text where the line was logged. A dropped line in Rivet should cost what `if DEBUG` costs, 0.02 µs, and a written one should carry its Rivet line, as a stop does.
- **Rivet's `spawn` already says what pain 20 asks; a pool would make it cheaper.** Its trace names the Rivet line and the `spawn`, which no library does as an error. It costs 4.5 µs where `task.spawn` costs 2.3, for the `xpcall`, the two `os.clock` reads and the profiler labels around each thread. Handing the call a thread that finished, as the three pools do, costs 0.47 µs; Rivet's wrapper can sit inside such a pool. That is compiler work, for when a game starts threads by the thousand.
