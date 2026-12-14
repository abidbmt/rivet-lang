# Luau's limits and native code: every tool in the collection for pains 9 and 37

Read on 2026-12-14. Pain 9: "Hard limits: about 200 locals and 255 registers per function, so big functions stop compiling." Pain 37: "Native code is opted into script by script, and runs only on servers, Android and Studio." No project in the collection is for either ([census.md](census.md), "No project answers"). Their rivals are the tools that write or check Luau, where a limit shows or a native mark is written. For pain 9, four ran on seven shapes of code beside Roblox itself: Luau by hand checked by luau-lsp 1.71.0, roblox-ts 3.0.0, Alloy and Rivet. jest-roblox-cli, vela-rbxts and the game BrickBlast were read. For pain 37, one game's work ran with each way of asking for native code, through Luau 0.750's native code generator. blink, zap, NetRay-Compile, Penumbra, roblox-ts, rbx-tsx, Alloy, darklua and instar were read for what they write or keep. In the ranking pain 9 is 31st of 40 but 11th for games, 0.9% of their bug fixes; pain 37 is 37th, with 0.0% ([ranking.md](pains/ranking.md)).

The answer first:

- **Only Alloy stops every shape past Luau's limits before the game runs. roblox-ts and Rivet stop none, and luau-lsp stops the two its parser and type checker trip on.** Of seven shapes, Roblox refuses five when the script loads (A to E) and runs two (F and G). Rivet, 250 locals in one function:

  ```rivet
  fn big(n: int) -> int {
      let v0 = n + 0
      let v1 = n + 1
      -- and so on, to v249

      v0 + v1 + v2 -- and so on, to v249
  }
  ```

  `rivet build` says nothing. Luau 0.750, on the Luau it wrote:

  ```
  line 205: CompileError: Out of local registers when trying to allocate v199: exceeded limit 200
  ```

  Alloy, on the same function written in Alloy:

  ```
  src/server/B.server.aly:201:3 error(5.1): LuauLimit: Luau cannot compile this module: out of local registers when trying to allocate `v199`: exceeded limit 200; one function holds at most 200 locals, so put some in a table or in a second module
  ```

- **Alloy also stops two shapes that Roblox runs.** It compiles its output with Luau 0.709 at -O0, where every local counts ([lib.rs#L812-L822][alloy-check], [Cargo.lock#L354-L355][alloy-lock]). Since Luau 0.743, live on Roblox from 2026-11-24, a local stops counting after its last use, and a local that holds a constant does not count ([platform/luau.md](../platform/luau.md), "0.741, 0.743"). Shape F, 250 locals each read once right after, and shape G, 250 top-level constants, compile and run on Roblox. Alloy stops both: `F.server.aly:400:3 ... out of local registers when trying to allocate v199`.
- **Rivet's own answer, 180 top-level names, keeps the locals in bounds and then runs out of registers.** In shape A Rivet keeps 179 names as locals and puts 71 in `rivet_top` ([decisions.md](../decisions.md), "Past 180 top-level names"). The sum of the 250 then fails: `line 256: Out of registers when trying to allocate 1 registers: exceeded limit 255`. A long `a + b + c` holds about one register a term until it ends: Luau 0.750 compiles a sum of at most 127 locals, and of at most 252 table fields ([bench/limits-around.out](bench/limits-around.out)).
- **All five, written around the limits, compile on Roblox and print what the code as written means.** Locals past 180 go in a table. A long sum is added into one local in the order written, so the float comes out the same. A closure reads the outer locals past 180 through a table. 300 parts are joined 100 at a time. 1,000 branches split in two under one `if n < 500`. Each printed what the same sum, in the same order, prints in Python, off Roblox and on it. Shape A, written around:

  ```luau
  local v0 = f(0)
  -- and so on, to v179

  local top = {}
  top.v180 = f(180)
  -- and so on, to top.v249

  local sum = v0 + v1
  sum += v2
  -- and so on, to top.v249

  print(string.format("%.17g", sum))
  ```

- **Native code: `--!native` on a whole script, as blink, zap, NetRay-Compile and Penumbra write into every file they make, built 38 times the native code of one `@native` on the step, for the same speed.** 303 functions and 151,180 bytes, against one function and 4,010 bytes. The step took 0.381 and 0.340 ms a frame, against 1.012 as bytecode. Roblox caps the native code of a whole game; past the cap it compiles no more, and the rest runs as bytecode ([native-code-gen.md#L45-L50][docs-drawbacks], [#L110][docs-cap]).
- **Rivet marks the step and nothing else, 4,759 bytes. Its native step is 11% behind the step by hand: 0.379 ms against 0.340.** The gap is the bounds checks on its first reads, `(px[i] or rivet_past_end(px, i))`.
- **No tool in the collection decides where `@native` goes; Rivet does.** roblox-ts keeps a `//!native` at the top of a file as `--!native`, and has no form for one function. rbx-tsx passes a file's directives through. Alloy and darklua keep an `@native` where it was written. instar warns of an `@native` in a file with `--!native`, and of nothing else. Luau can compile hot functions to native code with no mark since 0.745, but Roblox has not turned it on ([platform/luau-coming.md](../platform/luau-coming.md)); off Roblox, `luau --codegen-lazy` promoted only this game's main chunk, and the step stayed bytecode at 0.976 ms.
- **Reliability: the limits are tested in Alloy (1 test), in jest-roblox-cli's Luau compiler (6) and in Rivet (1 case).** vela-rbxts and BrickBlast guard their own files with counts of their own, after each came near the limit or crossed it.

## Pain 9: seven shapes

How it was measured. Each shape is written as each language writes it: Luau by hand, roblox-ts, Alloy and Rivet. Each tool's own check runs first: `luau-lsp analyze` for Luau, `rbxtsc`, `alloy flux`, `rivet build`. Then the Luau each tool wrote goes through `luau-compile` 0.750 at -O1, the level Studio tests at ([platform/luau.md](../platform/luau.md)). The Luau by hand ran on Roblox too, each shape as a Luau execution task on the test place, where nothing is saved: Roblox gave the same message at the same line as `luau-compile` for all seven. Every tool ran with no network. The driver is [bench/limits.py](bench/limits.py); the results are in [bench/limits.out](bench/limits.out).

| Shape | Roblox | Luau by hand: luau-lsp | roblox-ts: `rbxtsc` | Alloy: `alloy flux` | Rivet: `rivet build` |
|---|---|---|---|---|---|
| A. 250 top-level locals, each read at the end | refuses: out of local registers, `v200` | nothing | nothing | stops it | nothing; its Luau is refused: out of registers, 255 |
| B. 250 locals in one function, each read at the end | refuses: out of local registers, `v199` | nothing | nothing | stops it | nothing; refused |
| C. a closure that reads 210 locals of the function around it | refuses: out of upvalue registers, `u200` | nothing | nothing | stops it | nothing; refused |
| D. one string joined from 300 parts of a list | refuses: 300 registers, past 255 | "Code is too complex to typecheck!" | nothing | stops it | nothing; refused |
| E. a function of 1,000 `if`/`elseif` branches | refuses: "Exceeded allowed recursion depth" | stops it, the same words | nothing | stops it | nothing; refused |
| F. 250 locals in one function, each read once, right after | runs | nothing | nothing | stops it | nothing; runs |
| G. 250 top-level locals that hold constants | runs | nothing | nothing | stops it | nothing; runs |

Every Luau the tools wrote failed or compiled as the Luau by hand did, at -O1 and at -O2. The seven checks and builds took 7.2 s with luau-lsp, 18.8 s with `rbxtsc`, 1.8 s with Alloy and 0.19 s with Rivet. Alloy's message names its own line and says what to do; it writes no Luau for a module it stops.

The limits themselves are constants of Luau's bytecode builder, the same in 0.750: 255 registers, 200 upvalues, 200 locals ([BytecodeBuilder.h#L13-L15][luau-limits]), and a parser depth of 1,000 ([Parser.cpp#L17][luau-depth]). Where each falls on real code, at -O1 ([bench/limits-around.out](bench/limits-around.out)):

| Shape | The most that compiles |
|---|---|
| locals alive at once, each read at the end | 200 |
| locals added up in one expression, `v0 + v1 + ...` | 127 |
| table fields added up in one expression | 252 |
| list reads joined with `..` | 252 |
| list reads in one interpolated string | 251 |
| arguments of one call | 253 |
| locals of the function around it that one closure reads | 200 |
| `if`/`elseif` branches in one function | 997 |

So a sum is the narrowest: it holds a register a term while 127 locals hold one each.

The five that fail, written around the limit ([bench/limits-around.py](bench/limits-around.py)). Each value comes from a call, so nothing folds, and each answer is printed with 17 digits:

| Shape | Written around | Off Roblox | On Roblox |
|---|---|---|---|
| A. 250 top-level locals, added up | the first 180 stay locals, the rest go in one table; the sum is added into one local, in order | prints 3112.5000000000005, as Python does | the same |
| B. 250 locals in a function, added up | the same, inside the function | 3362.5000000000005, the same | the same |
| C. a closure over 210 locals | the first 180 stay upvalues, the rest are read through one table | 2404.5000000000005, the same | the same |
| D. 300 parts joined | joined 100 at a time, each piece onto the last | 792 characters, ending `297298299300` | the same |
| E. 1,000 branches | two chains of 500 under one `if n < 500` | `14 1998 0` | the same |

## Pain 9: the rest, read and not run

| Project | What it does | Why not run |
|---|---|---|
| BrickBlast (yoelthewhale/brickblast-roblox `74efd4d`), a game | Its server crossed 200 top-level locals on 2026-08-19 and stopped compiling: no hub, no remotes, players on a bare floor ([AGENTS.md#L24][bb-agents]). Its fix moved locals out ([d2c8d5f][bb-fix]) and added a CI check that counts the top-level `local` lines of two files against budgets of 191 and 198, lines at column zero only ([check-local-registers.luau#L1-L28][bb-check], [#L30-L51][bb-count], [ci.yml#L60][bb-ci]). Its header lists what missed it: the sync tool, the linter, the formatter and the test runner. | It has no license, so it is only counted. Its check counts lines, not what Luau counts: a function's own locals and the registers of an expression are not seen. |
| vela-rbxts (astra-void `7da63bf`), a roblox-ts compiler plugin | The runtime it inlines grew to 177 of a function's 200 locals; its fix grouped the helpers into 13 namespaces, one local each ([CHANGELOG.md#L536-L548][vela]). Its test harness now counts the locals of its own output per function, by indentation, against a budget of 120 ([luau-local-registers.cjs#L1-L4][vela-count], [verify-rbxtsc-output.cjs#L536-L553][vela-budget]). | A guard on a generator's own output, nothing that checks a user's code. |
| jest-roblox-cli (christopher-buss `40001a4`) | Its package `@isentinel/luau-ast` embeds Luau's compiler as WebAssembly ([README.md#L3-L5][jrc-readme]), and 6 tests hold it to the limits, Luau 0.743's two reliefs among them ([compiler.spec.ts#L111-L274][jrc-tests]). The CLI itself imports only the parser ([parser.ts#L1-L2][jrc-parser]). | Nothing in the collection uses its compiler to check code yet. |
| luau-lsp, instar, lunaut, larvae | No check of any limit in their sources. | luau-lsp ran as the bar above. |

## Pain 37: one game's work, marked four ways

How it was measured. The work: 300 setup functions that each run once, a step that moves 20,000 entities, run 300 frames, and a price lookup called 10,000 times. It runs through [bench/native/run.cpp](bench/native/run.cpp), built against Luau 0.750, which compiles to native code only what is marked, as Roblox does ([CodeGenLower.h#L56-L59][luau-gather]). Native code runs only on servers, Android and Studio ([platform/luau.md](../platform/luau.md)), and a Luau execution task through Open Cloud runs none ([decisions.md](../decisions.md), "`@native` on functions with a loop"), so this is off Roblox. Each form ran 5 times in a fresh process; a time is the median. The driver is [bench/native.py](bench/native.py); the results are in [bench/native.out](bench/native.out).

| Marks | Who writes them | Native functions | Native code | Time to build it | Step, a frame | Setup, once |
|---|---|---|---|---|---|---|
| none | Luau by hand, roblox-ts and Alloy unless asked | 0 | 0 | | 1.012 ms | 0.034 ms |
| `--!native` on the script | blink, zap, NetRay-Compile and Penumbra, in every file; roblox-ts for `//!native` | 303 of 303 | 151,180 bytes | 4.95 ms | 0.381 ms | 0.058 ms |
| `@native` on the step | Luau or Alloy by hand; darklua keeps it | 1 | 4,010 bytes | 0.32 ms | 0.340 ms | 0.036 ms |
| Rivet's own | Rivet | 1 | 4,759 bytes | 0.34 ms | 0.379 ms | 0.104 ms |
| none, Rivet's Luau | | 0 | 0 | | 1.083 ms | 0.112 ms |
| none, Luau's own promotion (`luau --codegen-lazy`) | not on Roblox | the main chunk only | | 2.07 ms | 0.976 ms | |

Every form printed the same check, 8990602. The price lookup builds a string a call and took 1.0 to 1.4 ms in every form: native code did not speed it up.

Roblox's page on native code says why the whole script costs: it builds every function "and the top-level scope" ([native-code-gen.md#L22][docs-script]); native code takes memory, and "There's a limit on the total allowed amount of natively compiled code in a game", which `@native` on single functions answers ([#L45-L50][docs-drawbacks]); past the cap, the rest runs as bytecode ([#L110][docs-cap], [#L153-L156][docs-memory]). Clients on PC, Mac and iOS run bytecode whatever the marks ([#L8][docs-where]).

What each tool writes or keeps:

| Tool | What it writes | Where |
|---|---|---|
| blink (1axen `86b04ef`) | `--!native` at the top of every file it generates | [init.luau#L24-L27][blink] |
| zap (red-blox `8cd17ab`) | `--!native` at the top of every file, and of its tooling file | [mod.rs#L213-L216][zap], [tooling.rs#L313-L314][zap-tooling] |
| NetRay-Compile (AstaWasTaken `bf31a77`) | `--!native` at the top of the runtime it writes | [Runtime.luau#L904-L907][netray] |
| Penumbra (Crazyblox `f730e0d`) | `--!native` at the top of every shader it builds, "by default" | [init.luau#L9][penumbra-doc], [#L31][penumbra] |
| roblox-ts 3.0.0 (`68648b0`) | a `//!native` comment at the top of a file becomes `--!native`; no form for one function | [transformSourceFile.ts#L249-L254][rbxts] |
| rbx-tsx (AlroviOfficial `c0ae5f1`) | the source's directives, passed through | [luau-codegen.ts#L13-L14][rbxtsx] |
| Alloy (`3e4db56`) | `@native` where it is written | [native.out](bench/native.out): `@native local function step(xs: { number })` |
| darklua (seaofvoices `83a3a9d`) | `@native` kept through its rewrites; its `remove_attribute` rule removes every attribute unless told which | [token_based.rs#L2709-L2714][darklua], [remove_attribute.md#L16-L18][darklua-remove] |
| instar (`45bc679`) | a warning for `@native` in a file with `--!native` | [layout.rs#L272-L284][instar] |
| Rivet | `@native` on each function with a loop, the functions called in it, and every-frame handlers | [luau.rs](../compiler/src/luau.rs#L1556-L1563), [decisions.md](../decisions.md) |

## Reliability

From `scripts/reliability.py --any-language`, at the commit read. luau-lsp is not in the census. Penumbra and BrickBlast are in the collection but not in the census: their rows are counted the same way by hand, with test files in place of tests.

| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [alloy-luau/alloy](https://github.com/alloy-luau/alloy) | Rust | 168,046 | 3,337 | MIT | 2026-12-11 | 977 | 4 | 62 of 962 | yes |  |
| [roblox-ts/roblox-ts](https://github.com/roblox-ts/roblox-ts) | TypeScript | 15,919 | 1,141 | MIT | 2026-10-01 | 93 | 47 | 376 of 2530 | yes | 28,476 |
| [christopher-buss/jest-roblox-cli](https://github.com/christopher-buss/jest-roblox-cli) | TypeScript | 32,809 | 4,720 | MIT | 2026-12-14 | 768 | 3 | 218 of 766 | yes |  |
| [astra-void/vela-rbxts](https://github.com/astra-void/vela-rbxts) | TypeScript | 8,142 | 56 | MIT | 2026-11-04 | 660 | 5 | 87 of 652 | yes | 1,228 |
| [1axen/blink](https://github.com/1axen/blink) | Luau | 7,022 | 0 | MIT | 2026-09-19 | 13 | 18 | 94 of 470 | yes |  |
| [red-blox/zap](https://github.com/red-blox/zap) | Rust | 8,585 | 18 | MIT | 2026-06-23 | 7 | 25 | 13 of 321 | yes |  |
| [AstaWasTaken/NetRay-Compile](https://github.com/AstaWasTaken/NetRay-Compile) | Luau | 20,115 | 14 | MIT | 2026-12-09 | 37 | 2 | 2 of 35 | yes |  |
| [Crazyblox/Penumbra](https://github.com/Crazyblox/Penumbra) | Luau | 4,566 | 8 files | MIT | 2026-02-12 | 179 | 2 | 5 of 184 | none |  |
| [AlroviOfficial/rbx-tsx](https://github.com/AlroviOfficial/rbx-tsx) | TypeScript | 15,704 | 532 | MIT | 2026-09-08 | 78 | 3 | 24 of 75 | no |  |
| [seaofvoices/darklua](https://github.com/seaofvoices/darklua) | Rust | 43,349 | 675 | MIT | 2026-07-13 | 14 | 10 | 11 of 197 | yes |  |
| [instar-luau/instar](https://github.com/instar-luau/instar) | Rust | 30,231 | 11 | MIT | 2026-12-08 | 478 | 3 | 15 of 478 | no |  |
| [yoelthewhale/brickblast-roblox](https://github.com/yoelthewhale/brickblast-roblox) | Luau | 23,039 | 15 files | None | 2026-08-24 | 211 | 3 | 13 of 168 | yes |  |

Tests on the limits: Alloy 1, 210 locals in one function ([emit.rs#L483-L497][alloy-test]); jest-roblox-cli's compiler 6; Rivet 1, [tests/cases/many-names.rivet](../tests/cases/many-names.rivet), 211 top-level names; vela-rbxts 1 budget in its harness; the other tools none. Tests on native marks: Rivet's case tests hold the Luau with its `@native`s, 35 files; darklua has 24 snapshots of attributes written back; instar's lint has none. BrickBlast's guard is CI, not a test: it fails the build when a file grows past its budget.

## So

1. **Rivet writes around Luau's limits, since Rivet code never names a register.** The five shapes, as measured above: a function's locals past 180 go in one table, as the top level's do now; a closure reads outer locals past 180 through a table; a sum or a joined string past 64 terms is built in pieces, in the order written, so a float comes out the same; a `match` past 900 arms splits in halves. Rivet code does not change. The Luau of shape B, before and after:

   ```luau
   local v199: number = n + 199
   -- refused: Out of local registers when trying to allocate v199
   ```

   ```luau
   local rivet_fn = {}
   rivet_fn.v199 = n + 199
   ```

   And the sum of shape A:

   ```luau
   print(v0 + v1 + v2) -- and so on: refused past 127 locals
   ```

   ```luau
   local sum = v0 + v1
   sum += v2
   -- and so on, to top.v249
   ```

   A case test for each shape, which `cargo test` already compiles at -O0 and -O1.
2. **Count as Roblox counts, not as Alloy does.** Luau 0.750 at -O1 frees a local after its last use and gives a constant no register. Alloy's -O0 count refuses shapes F and G, which Roblox runs; Rivet already writes both, and both run.
3. **Keep `@native` on single functions, never `--!native` on a script.** The whole script built 38 times the native code for the same step, against a cap Roblox sets for the whole game. No rival decides where the marks go; Rivet does already.
4. **Close the native step's 11%: the bounds checks on `px` and `vx`.** That is step 12's work, on its own benchmarks. On PC, Mac and iOS clients, which run bytecode, Rivet's step is 7% behind by hand (1.083 ms against 1.012).
5. **Count a read in a loop as many when choosing what spills.** The spill picks the top-level names read least in the text, so the step, read once in a loop, went into `rivet_top`. At -O2 Luau inlines only local functions ([platform/luau.md](../platform/luau.md)); what the table costs the step was not measured here.

[alloy-check]: https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/lib.rs#L812-L822
[alloy-lock]: https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/Cargo.lock#L354-L355
[alloy-test]: https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/tests/emit.rs#L483-L497
[luau-limits]: https://github.com/luau-lang/luau/blob/d87dca357ec377579c12e68651356f7d08fbedfb/Bytecode/include/Luau/BytecodeBuilder.h#L13-L15
[luau-depth]: https://github.com/luau-lang/luau/blob/d87dca357ec377579c12e68651356f7d08fbedfb/Ast/src/Parser.cpp#L17
[luau-gather]: https://github.com/luau-lang/luau/blob/d87dca357ec377579c12e68651356f7d08fbedfb/CodeGen/src/CodeGenLower.h#L56-L59
[docs-where]: https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/luau/native-code-gen.md#L8
[docs-script]: https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/luau/native-code-gen.md#L22
[docs-drawbacks]: https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/luau/native-code-gen.md#L45-L50
[docs-cap]: https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/luau/native-code-gen.md#L110
[docs-memory]: https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/luau/native-code-gen.md#L153-L156
[bb-agents]: https://github.com/yoelthewhale/brickblast-roblox/blob/74efd4d1e5966737718d3b372a32f5528946bc99/AGENTS.md#L24
[bb-fix]: https://github.com/yoelthewhale/brickblast-roblox/commit/d2c8d5fefca531b95af5405ca3ae5b7a9aaccea6
[bb-check]: https://github.com/yoelthewhale/brickblast-roblox/blob/74efd4d1e5966737718d3b372a32f5528946bc99/scripts/check-local-registers.luau#L1-L28
[bb-count]: https://github.com/yoelthewhale/brickblast-roblox/blob/74efd4d1e5966737718d3b372a32f5528946bc99/scripts/check-local-registers.luau#L30-L51
[bb-ci]: https://github.com/yoelthewhale/brickblast-roblox/blob/74efd4d1e5966737718d3b372a32f5528946bc99/.github/workflows/ci.yml#L60
[vela]: https://github.com/astra-void/vela-rbxts/blob/7da63bf8603cc1a10c0894f734ea62b72d8b4a86/packages/compiler/CHANGELOG.md#L536-L548
[vela-count]: https://github.com/astra-void/vela-rbxts/blob/7da63bf8603cc1a10c0894f734ea62b72d8b4a86/apps/rbxts-harness/scripts/luau-local-registers.cjs#L1-L4
[vela-budget]: https://github.com/astra-void/vela-rbxts/blob/7da63bf8603cc1a10c0894f734ea62b72d8b4a86/apps/rbxts-harness/scripts/verify-rbxtsc-output.cjs#L536-L553
[jrc-readme]: https://github.com/christopher-buss/jest-roblox-cli/blob/40001a4b21df5067e88ad368919569a54c95b9de/packages/luau-ast/README.md#L3-L5
[jrc-tests]: https://github.com/christopher-buss/jest-roblox-cli/blob/40001a4b21df5067e88ad368919569a54c95b9de/packages/luau-ast/test/integration/compiler.spec.ts#L111-L274
[jrc-parser]: https://github.com/christopher-buss/jest-roblox-cli/blob/40001a4b21df5067e88ad368919569a54c95b9de/src/luau/parser.ts#L1-L2
[blink]: https://github.com/1axen/blink/blob/86b04ef50101fea622f7b701eaf936924040e5cd/src/Generator/init.luau#L24-L27
[zap]: https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/output/luau/mod.rs#L213-L216
[zap-tooling]: https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/output/tooling.rs#L313-L314
[netray]: https://github.com/AstaWasTaken/NetRay-Compile/blob/bf31a779fe8d24743d611206d092f97a3c0e950d/src/generator/Runtime.luau#L904-L907
[penumbra-doc]: https://github.com/Crazyblox/Penumbra/blob/f730e0de5592503bcc9b99f313221a5f345aa74a/lib/pipeline/builder/init.luau#L9
[penumbra]: https://github.com/Crazyblox/Penumbra/blob/f730e0de5592503bcc9b99f313221a5f345aa74a/lib/pipeline/builder/init.luau#L31
[rbxts]: https://github.com/roblox-ts/roblox-ts/blob/68648b0c633ef1016009aec7521b528f648ba656/src/TSTransformer/nodes/transformSourceFile.ts#L249-L254
[rbxtsx]: https://github.com/AlroviOfficial/rbx-tsx/blob/c0ae5f12aa1b8a9e42d45c3cd5758830503e7d0b/src/codegen/luau-codegen.ts#L13-L14
[darklua]: https://github.com/seaofvoices/darklua/blob/83a3a9d0a241fb193140807e4e77e81545f6f60d/src/generator/token_based.rs#L2709-L2714
[darklua-remove]: https://github.com/seaofvoices/darklua/blob/83a3a9d0a241fb193140807e4e77e81545f6f60d/site/content/rules/remove_attribute.md#L16-L18
[instar]: https://github.com/instar-luau/instar/blob/45bc679e14117db78d3a829702d833bc78ce1ca7/crates/core/src/lint/layout.rs#L272-L284
