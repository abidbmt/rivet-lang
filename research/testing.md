# Testing: every project in the collection for pain 28

Read on 2026-12-14. Pain 28: "Testing means opening Studio." The census ([census.md](census.md)) puts 47 projects under it. All are here: 14 test frameworks and matcher libraries run on the same six tests (2 more are copies of them), 5 stand-ins for data stores and memory stores (3 of them one library), and 26 tools read for what they do: helpers, coverage, hot reloading, story viewers, runners and emulators. Seven of the tools were read and timed in earlier notes, which this one points to.

The answer first:

- **6 of the 13 run inside Roblox get the six tests right.** That is 12 libraries and a loop of `pcall`s written by hand. frktest, Specium, Lest, lunit and @rbxts/expect report 4 passed and 2 failed, as the loop does. The other 7 have no deep comparison, so `{ 1, { 2 } }` against a copy fails: TestEZ, midori, zest, runit and porcupine compare with `==`, rbxts-jest has only `toBe`, and tester's `toEqual` looks one level deep.
- **6 of the 13 name the line that failed.** frktest, midori, TestEZ, zest, tester and the loop by hand do. zest also prints the check, `expect(4):toBe(5)`. Lest, Specium, lunit, @rbxts/expect and runit say `4` and `5` but not where; rbxts-jest names a line inside itself; porcupine drops the message altogether. Jest Roblox and runtest, off Roblox, name the line too.
- **On Roblox a test costs 1.4 to 251 µs in these frameworks.** frktest 1.4, porcupine 1.5, zest 1.7, tester 1.8, rbxts-jest 2.1, midori 5.7, Specium 6.3, Lest 6.3, TestEZ 23, runit 42, @rbxts/expect 71, lunit 251. The loop by hand, 0.6. That is per test of one check, so for a game's few hundred tests it never matters.
- **`rivet test` gets 4 of the 5 it can write right, and says the most when one fails.** It names the Rivet line, prints the check and both sides (`main.rivet:10: expect(add(2, 2) == 5)`, `left: 4`, `right: 5`), and a test that makes a `Part` does not compile. It has no deep comparison either: `[[1], [2]] == [[1], [2]]` is false.
- **`rivet test` costs 5.5 ms a test in a program of 50 tests and 10.8 ms in one of 200.** It starts one Luau process per test, and each loads the whole program, so the cost grows with the program: 200 tests take 2.2 s. Jest Roblox, the heaviest framework, costs 1.6 ms a test on Lute; runtest, which loads its spec afresh for each test in one process, 11 ms.
- **Jest Lua cannot run as a Luau execution task.** It loads each test file with `debug.loadmodule` or `loadstring` ([jest-runtime/src/init.lua#L1945-L1958](https://github.com/jsdotlua/jest-lua/blob/a5d089ab06021a931f9bb3df9cbc7b5154da8a7b/src/jest-runtime/src/init.lua#L1945-L1958)). On the test place, both are refused: `loadstring() is not available`, `debug.loadmodule is not enabled.` ([bench/testing-probe.out](bench/testing-probe.out)) Yet its roblox-ts typings, @rbxts/jest, are the most fetched testing package, 54,395 a month. jest-portable runs it on Lute instead, where there are no Instances.
- **No stand-in for data stores acts like Roblox on all 16 checks.** On Roblox, buildthomas's MockDataStoreService (and its two copies) gets 11 right. It stores a `Vector3` and NaN, refuses JSON of 4,194,302 to 4,194,304 bytes that Roblox keeps, and gives no key info. lapis-mockdatastore gets 9: it has no `SetAsync` or `IncrementAsync`, and stores functions, `Vector3`s, NaN, strings that are not UTF-8 and values over the size limit. A test that passes on either can fail in the game. Rivet refuses a saved struct in a test, so its saving is not tested off Roblox at all.

How it was measured. Each framework runs the same six tests in its own words ([bench/testing.luau](bench/testing.luau), run by [bench/testing.sh](bench/testing.sh), output in [bench/testing.out](bench/testing.out)): "adds" passes; "fails on purpose" checks 4 against 5; "throws" calls `error("boom")`; "waits" calls `task.wait(0.05)` before its check; "compares tables" checks `{ 1, { 2 } }` against a copy, with the framework's deep comparison if it has one; "makes a Part" makes an Instance and reads it back. Right is 4 passed, 2 failed. Each framework is bundled with its libraries into one Luau file, run off Roblox and as a Luau execution task on the test place, one process or task per framework. Nothing is saved there. The Roblox times are the run of 2026-12-14 after the bench stopped slowing every `type` and `typeof` call there ([bench/README.md](bench/README.md#type-and-typeof-on-roblox)): every framework came out 1.1 to 1.5 times the run before, as Roblox's servers ran that afternoon, and said the same. Speed is 200 tests that each check one number, printing off, the median of 5 runs, per test. Jest Roblox runs on Lute ([bench/testing-jest.sh](bench/testing-jest.sh)), runtest on Lune ([bench/testing-runtest.sh](bench/testing-runtest.sh)), and Rivet's own tests through `rivet test` ([bench/testing-rivet.sh](bench/testing-rivet.sh)); each appends to the same output.

## The six tests in every framework

| Framework | Right, of 6 | What it got wrong | Names the line | Per test on Roblox, µs | Off Roblox, µs |
|---|---|---|---|---|---|
| A loop of `pcall`s, by hand (the bar) | 6 | — | yes | 0.61 | 0.23 |
| frktest (itsfrank `aa72048`) | 6 | — | yes: `TaskScript:2470: 4 == 5` | 1.41 | 0.82 |
| porcupine 1.0.0 (@rbxts) | 5 | compares tables: `assert(a == b)` only | no message at all | 1.54 | 0.67 |
| zest 0.1.0 (@rbxts, roblaudio) | 5 | compares tables: `toBe` only | yes, with `expect(4):toBe(5)` | 1.71 | 1.09 |
| tester 0.1.0 (@rbxts) | 5 | compares tables: `toEqual` one level deep | yes | 1.80 | 1.55 |
| rbxts-jest 0.0.2 (@rbxts) | 5 | compares tables: `toBe` only | no: a line inside the library | 2.08 | 1.16 |
| midori (littensy `b9876ab`) | 5 | compares tables: `assertEqual` is `==` | yes | 5.70 | 2.33 |
| Specium (thecogumeta `6ab143c`) | 6 | — | no: `Expected (===): 5 Received: 4` | 6.25 | 6.23 |
| Lest (lest-luau `c6e12cd`) | 6 | — | no: `expected 4 to be 5` | 6.28 | 4.42 |
| TestEZ (Roblox `26a5247`) | 5 | compares tables: `equal` is `==` | yes, in a traceback | 22.94 | 13.84 |
| runit 1.4.8 (@rbxts) | 5 | compares tables: `Assert.equal` is `===` | no | 41.57 | 20.11 |
| @rbxts/expect 2.0.1, run by the loop | 6 | — | no: `Expected '4' (number) to strictly equal '5' (number)` | 70.98 | 45.73 |
| lunit 4.4.1 (@rbxts) | 6 | — | no: `Expected 4 to equal 5` | 250.53 | 288.90 |
| Jest Roblox 3.20.0, through jest-portable on Lute | 5 | makes a Part: Lute has no `Instance` | yes: `six.spec.luau:15` | — | 1,565 |
| runtest (hardlyardi `792816a`), on Lune | 5 | makes a Part: no `Instance` | yes: `[15]` | — | 11,149 |
| `rivet test` (`d9d5170`) | 4 of 5 | compares tables: `==` on arrays is identity; makes a Part does not compile | yes, with the check and both sides | — | 5,470 (50 tests), 10,837 (200) |

What each does, from its code:

- **frktest** keeps the place of every failure: on an error it takes `debug.info(3, "sl")` ([test.luau#L157-L158](https://github.com/itsfrank/frktest/blob/aa7204871bdb9dda7a92359ba53fd4324ae78b7d/src/test.luau#L157-L158)), and a failed check passes its location to the listeners. It defines its suite functions as globals and runs on any Luau runtime. One trap: `test.reset()` keeps every suite it was given ([test.luau#L255-L262](https://github.com/itsfrank/frktest/blob/aa7204871bdb9dda7a92359ba53fd4324ae78b7d/src/test.luau#L255-L262)), so a second run runs the first run's tests again.
- **TestEZ** puts `expect` into each test function's environment with `getfenv` ([TestRunner.lua#L65](https://github.com/Roblox/testez/blob/26a5247631279154c74425b94583c189b8447d0f/src/TestRunner.lua#L65)), and `expect(a).to.equal(b)` is `==` ([Expectation.lua#L212](https://github.com/Roblox/testez/blob/26a5247631279154c74425b94583c189b8447d0f/src/Expectation.lua#L212)). roblox-ts's copy (`e503e19`) differs only in `Expectation.lua`, where `.a()` uses `typeof`; it was not run apart.
- **midori** runs each test in `xpcall` and warns when one runs past a time limit ([runPlan.lua#L49-L58](https://github.com/littensy/midori/blob/b9876ab5bbf0717e8aafb57bc15b7b21140dff94/src/runPlan.lua#L49-L58)); its one matcher is `assertEqual`, plus `shouldThrow`.
- **zest** records the check as text and its line when it fails ([expect.luau#L13-L21](https://github.com/roblaudio/zest/blob/ea9da1546b37ceffa85ba6783ea6dae6228354d1/src/expect.luau#L13-L21)), the only framework besides Rivet to print the check itself.
- **Lest** keeps a traceback for an error but not for a failed check ([core/init.luau#L384-L399](https://github.com/lest-luau/lest/blob/c6e12cd1f22998c0f0cf4fd1869bf0fa64404d8d/luau/core/init.luau#L384-L399)), so a check that fails says what but not where. Its command line is a Rust program; its cloud backend runs the tests as a Luau execution task, and with `[place] file` set it first uploads the place as a new saved version ([docs/backends.md#L156-L163](https://github.com/lest-luau/lest/blob/c6e12cd1f22998c0f0cf4fd1869bf0fa64404d8d/docs/backends.md#L156-L163)).
- **porcupine** runs a test the moment `it` is called, as `const [success, _] = pcall(f)` ([porcupine.ts#L97](https://github.com/AmaarEbrahim/porcupine/blob/79569fc0463245bff9ef59ec57ded2919937fcbf/src/porcupine.ts#L97)): the error is thrown away, so a failure says only `passed = false`.
- **runit** names the line only when roblox-ts compiles the call through Flamework's transformer: `Assert.equal` takes the call site as a `@metadata macro` argument ([assert.ts#L323-L327](https://github.com/R-unic/runit/blob/388481d8fb12d72956f00e887dff3a192741072c/src/assert.ts#L323-L327)). It needs Flamework's `Reflect` at run time.
- **tester** registers tests only when `_G.test_env == true`, into one list for the whole program, and `runTests` throws once any test fails (`out/init.luau` lines 16 to 46, and 263). Its `toEqual` compares one level of keys with `~=` (line 72).
- **rbxts-jest** has one list too, `toBe`, `toBeDefined` and truthiness checks, and prints `PASS` per test (`out/tests.luau`, `out/expect.luau`).
- **lunit** runs tests written as TypeScript classes, in Studio or under Lune, and hands back its result as a Promise (`runner:run():expect()`).
- **Specium** prints a report of each test with expected and received values. Its license, like porcupine's, is only in its `package.json`.
- **@rbxts/expect** is matchers alone, run here by the loop by hand. Its deep comparison is right, and its messages are built for each check, at 71 µs.
- **Jest Roblox** (and Jest Lua, its open copy) is the most complete: snapshots, mocks, fake timers, `toEqual`. jest-portable makes every require a relative path and swaps Roblox's globals for a runtime it provides, so it runs on Lute ([README.md](https://github.com/PRMS-magnet/jest-portable/blob/c4ef63aeb81460420caffde91de87a04d05e7e05/README.md)). A run of the six, from Lute's start, takes 0.58 s.
- **runtest** runs each test in a fresh load of its spec file, so no test sees another's state; its aliases must point inside the folder it runs in ([get_aliases.luau](https://github.com/hardlyardi/runtest/blob/792816ae5721ac9f68ed75b43940086fe311b123/src/env_require/resolver/get_aliases.luau)). It runs on Lune only.
- **`rivet test`** runs each test in a fresh Luau process with the whole program ([compiler/src/tests.rs](../compiler/src/tests.rs), `run_each`), on a clock of its own, so `await task.wait(30)` takes no time. A test that reaches `workspace`, an Instance, a remote or a saved struct does not compile (language.md, "Tests").

## Stand-ins for data stores and memory stores

Each stand-in met the same 16 checks, each with Roblox's answer from its documentation at creator-docs `f1ece7c` ([bench/mocks.luau](bench/mocks.luau), [bench/mocks.out](bench/mocks.out)): `GetAsync` gives the value and a `DataStoreKeyInfo`, and yields (`GlobalDataStore.yaml`); keys of more than 50 characters and empty keys are refused (codes 102 and 101), and so are values over 4,194,304 bytes (105) and values that do not serialize (104, `error-codes-and-limits.md`); a string must be valid UTF-8 (`SetAsync`). The stand-ins are required from their own modules, never through the switch beside them, so nothing reached a real data store. The Roblox column is the one that counts. buildthomas's stand-in finds what it cannot store with `HttpService:JSONEncode`; off Roblox, Rivet's own stand-in for that refuses a `Vector3` and NaN, but on Roblox `JSONEncode` gives `{"at":null}` and `{"x":{"m":null,"t":"numeric","v":"nan"}}` ([bench/testing-probe.out](bench/testing-probe.out)). So buildthomas's stand-in looks better off Roblox (13) than on it (11).

| Check | Roblox | MockDataStoreService (buildthomas `c428562`) | lapis-mockdatastore 0.3.7 |
|---|---|---|---|
| `GetAsync` gives what `SetAsync` stored | yes | yes | yes, through `UpdateAsync` |
| `GetAsync` gives a copy | yes | yes | yes |
| `GetAsync` also gives the key's info | yes | no: 1 value | yes |
| `GetAsync` of a key not read before waits | yes | yes, 0.2 to 0.5 s | no, unless the test turns waits on |
| `UpdateAsync` gives the new value | yes | yes | yes |
| `IncrementAsync` adds | yes | yes | no `IncrementAsync` |
| `RemoveAsync` gives the old value | yes | yes | yes |
| a function is refused | yes | yes | no: stored |
| a `Vector3` is refused | yes | no: stored | no: stored |
| NaN is refused | yes | no: stored | no: stored |
| a string that is not UTF-8 is refused | yes | yes | no: stored |
| a key of 51 characters is refused | yes | yes | yes |
| an empty key is refused | yes | yes | yes |
| 4,194,304 bytes of JSON are stored | yes | no: its limit is 4,194,301 ([MockDataStoreConstants.lua#L17](https://github.com/buildthomas/MockDataStoreService/blob/c428562d72fa76ac6ff48a2efbc45e40f22c5d8d/lib/MockDataStoreService/MockDataStoreConstants.lua#L17)) | yes |
| 4,194,305 bytes are refused | yes | yes | no: stored |
| a `GetAsync` spends one of its budget | yes | no: 120, then 120 | yes |
| **As Roblox, on Roblox** | | **11 of 16** | **9 of 16** |

- **VernandoGames' MockDataStoreService and @rbxts/mockdatastore 0.0.2 are buildthomas's code.** Every file is the same but for blank lines, so they were not run apart.
- **buildthomas's switch writes to the real data store.** Its `init.lua` hands back Roblox's own `DataStoreService` on a live server, and in Studio first calls `SetAsync("__TEST", ...)` on the real one to see if it may ([init.lua#L11-L26](https://github.com/buildthomas/MockDataStoreService/blob/c428562d72fa76ac6ff48a2efbc45e40f22c5d8d/lib/init.lua#L11-L26)).
- **lapis-mockdatastore** holds only what the saving library Lapis calls (`GetAsync`, `UpdateAsync`, `RemoveAsync`), with budgets, simulated errors and waits the test switches on.
- **MockMemoryStoreService (easy-games `0581579`)**, for memory stores, is the only one of its kind. On Roblox it got 4 of 5: a sorted map's item is gone after its expiration, an expiration over 45 days (`MemoryStoreSortedMap.yaml`) and a key over 128 characters (`sorted-map.md`) are refused, but `GetAsync` answers at once. Off Roblox, on the stand-in's clock, its items did not expire; on Roblox they did.

## The other tools, read

| Project | What it does | Beside Rivet |
|---|---|---|
| **Helpers** | | |
| @rbxts/assert_eq 1.0.0 | its whole code is `assert(a == b)`; the message is `assertion failed!` | `expect(a == b)` |
| jest-extended (christopher-buss `f241062`) | jest-extended's matchers, ported for Jest Lua | — |
| jest-utils (christopher-buss `f1ca25e`) | 47 lines of helpers for roblox-ts tests on Jest | — |
| @rbxts/jest (littensy `aea665d`) | TypeScript types for Jest Lua; 54,395 fetches a month | — |
| fitumi (Bytebit-Org `86b2f8f`) | fake functions and tables for unit tests, after FakeItEasy | none: Rivet tests call real functions |
| rbx-faker (synpixel `d8d0313`) | made-up Roblox data: display names, group icons | — |
| **Coverage** | | |
| roblox-coverage (Unreal-Works `68b109c`) | puts probes into ModuleScripts as they run and writes Istanbul JSON, with functions and branches | `rivet test --coverage` lists the Rivet lines no test ran, from Luau's own `--coverage` |
| rcov (R-unic `984970c`) | a 24-line class that counts lines; something else must call it | |
| **Hot reloading** | | |
| Rewire (sayhisam1 `410a2d5`), @rbxts/rewire 0.3.0 (the same code), @rbxts/hot-reloader 0.5.0 | in Studio, when a ModuleScript changes, require a clone of it and call the game back ([HotReloader.lua#L75-L102](https://github.com/sayhisam1/Rewire/blob/410a2d5827261ba5eb16867d300e03383c3c6e59/src/HotReloader.lua#L75-L102)) | `rivet dev` builds and tests on each save; Studio's Script Sync takes the change |
| @rbxts/hmr 0.1.3 | the same, by `loadstring(module.Source)` (`out/Utils.lua` line 37), which a Luau execution task refuses: `loadstring() is not available` | |
| **Story viewers and UI previews** | | |
| flipbook (flipbook-labs `66e7973`), UI Labs (PepeElToro41 `1e8f45f`, and @rbxts/ui-labs 2.4.2, 11,222 a month), storyblox (bjlarouche `468c580`) | Studio plugins that show one piece of UI alone, without playing the game | none |
| r-interface, once roblox-ui-renderer (Anime-Vanguards `c4d831f`) | runs UI code in an emulated engine outside Roblox and draws it as Studio would; GPL | none |
| rbxts-react-screenshot-plugin (Shadercloud `6df5c95`) | a PNG of a React component, through a Studio window; Windows only | none |
| **Tests with players** | | |
| scrim (omarcoaraujo `0f9b50d`) | specs run inside a real multiplayer Studio session, driven by bots | Rivet's own checks with players run on real Roblox from `tests/roblox/` |
| **Runners and emulators, read before** | | |
| jest-roblox-cli, test-cloud-testez, luau-run, jestir (no license, only counted), rodeo | run tests in Studio, a hidden Studio or an Open Cloud task | [tooling.md](tooling.md), "Testing" |
| r-engine (roblox-engine-emulator), luau-roblox | run Roblox code off Roblox; read place files | [editors-packages-runtimes.md](editors-packages-runtimes.md): r-engine ran all 12 Rivet games |

## Reliability

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Roblox/testez](https://github.com/Roblox/testez) | 554 | 2,017 | Apache-2.0 | 2023-01-30 | 0 | 25 | 12 of 185 | yes |  |  |
| [roblox-ts/testez](https://github.com/roblox-ts/testez) | 196 | 0 | Apache-2.0 | 2022-05-27 | 0 | 29 | 0 of 212 | yes |  | 4,571 |
| [littensy/midori](https://github.com/littensy/midori) | 441 | 0 | MIT | 2024-12-04 | 0 | 3 | 3 of 27 | none |  | 39 |
| [itsfrank/frktest](https://github.com/itsfrank/frktest) | 1,358 | 258 | MIT | 2025-09-07 | 0 | 2 | 6 of 88 | none |  |  |
| [thecogumeta/rbx-specium](https://github.com/thecogumeta/rbx-specium) | 385 | 340 | None; package.json says ISC | 2026-04-07 | 20 | 1 | 3 of 20 | no |  | 61 |
| [lest-luau/lest](https://github.com/lest-luau/lest) | 933 | 1,588 | MIT | 2026-10-02 | 40 | 2 | 0 of 39 | yes |  |  |
| [roblaudio/zest](https://github.com/roblaudio/zest) | 494 | 0 | MPL-2.0 | 2025-07-15 | 0 | 1 | 0 of 1 | none |  | 20 |
| [@rbxts/tester](https://www.npmjs.com/package/@rbxts/tester) | npm only | | | 2026-05-29 (0.1.0) | | | | |  | 63 |
| [@rbxts/rbxts-jest](https://www.npmjs.com/package/@rbxts/rbxts-jest) | npm only | | | 2025-11-25 (0.0.2) | | | | |  | 54 |
| [AmaarEbrahim/porcupine](https://github.com/AmaarEbrahim/porcupine) | 119 | 0 | None; package.json says MIT | 2024-08-15 | 0 | 1 | 0 of 2 | none |  | 24 |
| [brandondkong/lunit](https://github.com/brandondkong/lunit) | 3,151 | 1,645 | MIT | 2026-11-27 | 112 | 3 | 17 of 156 | yes |  | 2,566 |
| [R-unic/runit](https://github.com/R-unic/runit) | 319 | 224 | MIT | 2026-05-14 | 11 | 2 | 18 of 76 | none |  | 1,265 |
| [jsdotlua/jest-lua](https://github.com/jsdotlua/jest-lua) | 23,213 | 33,300 | MIT | 2024-12-23 | 0 | 5 | 63 of 440 | yes |  |  |
| [littensy/rbxts-jest](https://github.com/littensy/rbxts-jest) | 6 | 1 | MIT | 2026-10-02 | 15 | 3 | 2 of 32 | none |  | 54,395 |
| [PRMS-magnet/jest-portable](https://github.com/PRMS-magnet/jest-portable) | 31,841 | 1,193 | MIT | 2026-10-25 | 1 | 1 | 0 of 1 | none |  |  |
| [hardlyardi/runtest](https://github.com/hardlyardi/runtest) | 970 | 595 | MIT | 2025-07-03 | 0 | 1 | 0 of 17 | none |  |  |
| [daymxn/rbxts-expect](https://github.com/daymxn/rbxts-expect) | 2,895 | 2,317 | Apache-2.0 | 2024-11-29 | 0 | 2 | 11 of 82 | yes |  | 155 |
| [@rbxts/assert_eq](https://www.npmjs.com/package/@rbxts/assert_eq) | npm only | | | 2022-04-06 (1.0.0) | | | | |  | 30 |
| [christopher-buss/rbxts-jest-extended](https://github.com/christopher-buss/rbxts-jest-extended) | 2,780 | 4,554 | MIT | 2026-06-27 | 155 | 1 | 17 of 153 | yes |  | 416 |
| [christopher-buss/rbxts-jest-utils](https://github.com/christopher-buss/rbxts-jest-utils) | 47 | 4 | MIT | 2026-03-19 | 12 | 1 | 2 of 12 | no |  | 397 |
| [Bytebit-Org/fitumi](https://github.com/Bytebit-Org/fitumi) | 248 | 580 | MIT | 2021-11-02 | 0 | 2 | 2 of 63 | yes |  | 342 |
| [synpixel/rbx-faker](https://github.com/synpixel/rbx-faker) | 394 | 0 | MIT | 2023-09-13 | 0 | 2 | 3 of 32 | none |  |  |
| [buildthomas/MockDataStoreService](https://github.com/buildthomas/MockDataStoreService) | 1,615 | 2,509 | Apache-2.0 | 2023-03-18 | 0 | 8 | 36 of 172 | no |  |  |
| [VernandoGames/MockDataStoreService](https://github.com/VernandoGames/MockDataStoreService) | 0 | 0 | None; package.json says MIT | 2021-10-06 | 0 | 2 | 0 of 27 | no |  | 88 |
| [@rbxts/mockdatastore](https://www.npmjs.com/package/@rbxts/mockdatastore) | npm only | | | 2025-06-27 (0.0.2) | | | | |  | 47 |
| [@rbxts/lapis-mockdatastore](https://www.npmjs.com/package/@rbxts/lapis-mockdatastore) | npm only | | | 2024-11-03 (0.3.7) | | | | |  | 2,759 |
| [easy-games/mock-memory-store-service](https://github.com/easy-games/mock-memory-store-service) | 261 | 107 | MIT | 2022-02-02 | 0 | 3 | 4 of 22 | yes |  | 78 |
| [R-unic/rcov](https://github.com/R-unic/rcov) | 24 | 0 | None; package.json says ISC | 2025-03-16 | 0 | 1 | 0 of 3 | none |  | 36 |
| [Unreal-Works/roblox-coverage](https://github.com/Unreal-Works/roblox-coverage) | 5,796 | 1,517 | MIT | 2026-01-06 | 61 | 1 | 9 of 61 | yes |  | 127 |
| [sayhisam1/Rewire](https://github.com/sayhisam1/Rewire) | 94 | 0 | MIT | 2022-06-28 | 0 | 3 | 2 of 21 | none |  |  |
| [@rbxts/rewire](https://www.npmjs.com/package/@rbxts/rewire) | npm only | | | 2022-06-28 (0.3.0) | | | | |  | 2,876 |
| [@rbxts/hmr](https://www.npmjs.com/package/@rbxts/hmr) | npm only | | | 2024-12-03 (0.1.3) | | | | |  | 118 |
| [@rbxts/hot-reloader](https://www.npmjs.com/package/@rbxts/hot-reloader) | npm only | | | 2024-11-13 (0.5.0) | | | | |  | 95 |
| [flipbook-labs/flipbook](https://github.com/flipbook-labs/flipbook) | 13,178 | 4,760 | MIT | 2026-12-04 | 157 | 11 | 60 of 404 | yes |  |  |
| [PepeElToro41/ui-labs](https://github.com/PepeElToro41/ui-labs) | 14,776 | 120 | GPL | 2026-08-13 | 24 | 15 | 45 of 197 | no |  |  |
| [@rbxts/ui-labs](https://www.npmjs.com/package/@rbxts/ui-labs) | npm only | | | 2025-10-31 (2.4.2) | | | | |  | 11,222 |
| [bjlarouche/storyblox](https://github.com/bjlarouche/storyblox) | 34,092 | 0 | MIT | 2026-10-10 | 677 | 1 | 4 of 584 | yes |  | 517 |
| [Shadercloud/rbxts-react-screenshot-plugin](https://github.com/Shadercloud/rbxts-react-screenshot-plugin) | 1,830 | 1,645 | MIT | 2026-09-01 | 11 | 1 | 1 of 11 | none |  | 80 |
| [Anime-Vanguards/roblox-ui-renderer](https://github.com/Anime-Vanguards/roblox-ui-renderer) | 35,236 | 525 | GPL | 2026-12-14 | 675 | 5 | 2 of 643 | yes |  |  |
| [omarcoaraujo/scrim](https://github.com/omarcoaraujo/scrim) | 1,340 | 879 | MIT | 2026-10-30 | 66 | 1 | 5 of 66 | yes |  |  |

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py), with the projects in this order. Lines and tests are lines outside and inside test folders, in Luau or TypeScript; bug fixes are commits whose message says fix; npm downloads are the last month's. A package published to npm with no repository in the collection has its npm row only. The seven runners and emulators read before have their rows in [tooling.md](tooling.md) and [editors-packages-runtimes.md](editors-packages-runtimes.md).

Upkeep. Of the 12 libraries run inside Roblox, 5 changed in the last year: lunit (112 commits), Lest (40), Specium (20), runit (11), and @rbxts/tester's one release. TestEZ has not changed since January 2023. Roblox itself uses Jest Lua, its README says; the open copy last changed in December 2024. Lest and lunit run their tests in CI, and Lest has more test lines than code.

## So

- **`rivet test` already says the most when a test fails.** No framework prints the check, both sides and the line together; zest comes closest, without the values. Keep that.
- **A deep comparison is what Rivet lacks that the right frameworks have.** `expect(a == b)` on two arrays or structs compares which table it is, as 7 of 13 frameworks do. Jest, Lest, Specium, frktest, lunit and @rbxts/expect each have a matcher for it.
- **The cost of a Rivet test is the process, and it grows with the program.** 5.5 ms a test at 50 tests, 10.8 ms at 200, against 1.4 to 251 µs in one process. Every program's tests are run on every save by `rivet dev`, so a game of a few hundred tests would wait seconds. Loading the program once and giving each test a fresh copy of its top-level values would keep each test alone without a process each; runtest's way, loading the source again for every test, costs as much as a process here (11 ms).
- **Code that saves cannot be tested off Roblox today, in Rivet or with any stand-in in the collection.** The best stand-in differs from Roblox on 5 of 16 documented behaviours. A stand-in written to Roblox's documented limits, from the start, would be the first to pass all 16.
- **Jest Lua, the testing library roblox-ts users fetch most, cannot run as a Luau execution task**, since the task has neither `loadstring` nor `debug.loadmodule`. The bundled frameworks all ran there, as Rivet's own checks on Roblox do.
