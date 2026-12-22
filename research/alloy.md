# Alloy 0.2.1, by pain

Alloy is a language for Roblox that compiles to Luau, with a compiler written in Rust. This file says which of [plan.md](../plan.md)'s 40 pains Alloy 0.2.1 answers, and how. It decides nothing. [flamework.md](flamework.md) does the same for Flamework, and ends with the two side by side.

**Read:** Alloy 0.2.1, tag `v0.2.1` (commit `4e1de3e`, 2026-12-10), on 2026-12-13. Read only: nothing was built or run. Every link below goes to the line at that tag. The older notes, sorted by Anvil area at 0.1.9, stay in [carried/research/alloy.md](../carried/research/alloy.md). Alloy moves fast: 0.3.0-rc.2 came out a day after 0.2.1 ([After 0.2.1](#after-021)).

| Source | What it is | How it was read |
|---|---|---|
| The book | 195 entries in `crates/alloy/src/docs/table.rs`: what `alloy doc` prints and the website shows | Every entry, pulled out by [scripts/alloy_book.py](scripts/alloy_book.py) |
| Lints | 77 lints in `crates/alloy/src/lint/mod.rs` | Every one |
| Runtime | `crates/alloy/std/alloy/`, 10 files, 6,416 lines | `remote.luau` and `signal.luau` in full, `core.luau` where the book points |
| Compiler | `crates/alloy/src/` | Where a claim needed it: `lib.rs`, `desugar/`, `fflags.rs` |
| Language server | `crates/alloy-lsp/` | Its header and the rename path |
| Tests | 145 golden cases, 42 Rust test files, 29 runtime specs | Counted, not run |
| History | 50 commits from `v0.1.9` to `v0.2.1`, and the 16 after | Read with git |
| RFCs | [alloy-luau/rfcs](https://github.com/alloy-luau/rfcs) at `7da2029` (2026-11-16), the last commit before 0.2.1 | Statuses, and the errors RFC |

## What Alloy is

- "A strict superset of Luau that compiles to plain Luau, line for line." Each construct "compiles to fixed Luau on the same line". ([README][readme-16], [README][readme-21])
- It has no type checker of its own: "It does not own a type solver; luau-lsp checks the emitted Luau." ([lib.rs][lib-head])
- One compile writes two outputs: `ship`, what Roblox runs, and `check`, what luau-lsp sees, with the types kept ([build][b-build]). `alloy flux` runs luau-lsp over `check` and maps each type error back to the Alloy line ([flux][b-flux]).
- The compiler checks what Luau can't see: every match arm, every field of a `new`, every trait method, `@sealed` writes, and data-only remotes ([strict][b-strict]).
- Emitted code requires a runtime folder, `build/alloy` ([build][b-build]).

## What changed since 0.1.9

- The book grew from 168 to 195 entries: 27 added, 8 changed, 160 the same. `scripts/alloy_book.py` makes the diff.
- 0.2.0 (2026-12-08) made 24 features final, among them `$each`, supertypes, `|>`, `:=`, comprehensions, generators, width types, the `Net` library, lambdas, `defer`, `using`, newtypes, `@must_use` and `None` ([186d626][c-186d626]).
- Two stay behind flags, table methods and string methods, because "the check artifact wraps the receiver by the method name alone, so a struct method such as `clone` or `trim` gets the wrong type" ([186d626][c-186d626], [fflags.rs][fflags-exp]).
- The runtime is now a folder of modules. The old single file was 6,002 lines and "held 110 of the 200 locals that Luau gives one chunk" ([f1a39e1][c-f1a39e1]).
- Remotes got `collect()` ([remote][b-remote]). A union of string literals now needs an arm for each literal, as an enum does ([exhaustive][b-exhaustive]).

## At a glance

"Yes" means the pain is gone for code written in Alloy's forms. "Mostly" and "Partly" say how much is left. "No" means Alloy does nothing for it.

| # | Pain | Alloy 0.2.1 | How |
|---|---|---|---|
| 1 | Unexpected `nil` | Partly | Safe access forms, `?? return`, a lint; checked in the editor, not in the game |
| 2 | Typos read `nil` | Partly | `@sealed`, checked `new`, `@deny_unknown_fields`; plain tables unchanged |
| 3 | Types optional, Studio only | Partly | Strict by default, `alloy flux` off Studio; run-time checks only at remotes |
| 4 | No enums with data | Yes | `enum` with payloads, exhaustive `match`, `$each` |
| 5 | No classes, `:` vs `.` | Partly | `struct` + `impl` + `trait`; `class` does not compile yet; a lint for `:` on a static |
| 6 | One table type | Partly | `Array`, `HashMap`, `Set`, `BitSet` types; all still tables |
| 7 | One number type | Partly | Width names for the wire, newtypes; no integers |
| 8 | Errors are text | Partly | `Result`, `try`, tracebacks, lints; typed errors not built |
| 9 | Local and register limits | Partly | Reported at compile time with advice; exports move to a table |
| 10 | Awkward generics | Partly | `f<<T>>()` stays; bounds on functions |
| 11 | Remote validation | Mostly | Every packet checked against the declaration; floats accept NaN and inf |
| 12 | Remote names are strings | Yes | A remote is a declaration |
| 13 | Buffers by hand | Mostly | Packs from the types; no batching yet |
| 14 | Server and client mix | Partly | `@cfg` raises or skips at run time; file names pick a remote's half |
| 15 | Shared code | Partly | One remote declaration types both sides |
| 16 | Rate limits, anti-exploit | Partly | `@ratelimit`, `@validate`, `@timeout` |
| 17 | Hidden yields | Partly | `async`/`await` for its own Futures; other yields unmarked |
| 18 | Leaks and cleanup | Partly | `using`, `defer`, `Scope`, `destroy`; scope is the function |
| 19 | `WaitForChild` forever, `FindFirstChild` chains | Mostly | `a->b`, `a=>b` with a timeout, typed from the sourcemap |
| 20 | Lost thread errors | Partly | Tracebacks kept; an unawaited Future's error is silent |
| 21 | Data store retries, locks | No | Advice only |
| 22 | Save migration | Partly | Defaults, aliases and renames on load; no versions |
| 23 | Saving `Vector3`, `CFrame` | No | Not on save; yes on remotes |
| 24 | `require`, load order, frameworks | Partly | Typed imports, `@game`; no start order |
| 25 | Circular requires | Partly | A lint over the whole project |
| 26 | Untyped attributes and tags | No | Instance children typed; attributes and tags not |
| 27 | Risky refactors | Partly | Its language server renames across modules |
| 28 | Testing | Mostly | `@test`, `alloy test`, coverage, off Roblox |
| 29 | Multiplayer bugs | No | |
| 30 | A tool kit to assemble | Partly | One binary; still needs luau-lsp, lest, Rojo, a package manager |
| 31 | No runtime off Roblox | Partly | Tests run on lest; file and process modules in 0.3.0-rc |
| 32 | No official language server | Partly | Its own server, over luau-lsp |
| 33 | No sync tool | No | Works with Rojo |
| 34 | No package manager | No | Ingots are compiler plug-ins, not packages |
| 35 | No build or CI command | Partly | `check`, `flux`, `test --check` exit codes; no place file |
| 36 | Fast code needs rewrites | No | No optimizer; some forms add closures |
| 37 | Native code opt-in | No | `@native` passes through |
| 38 | Collector pauses | No | |
| 39 | Slow code invisible | No | |
| 40 | Interface code | Partly | `.alx` markup over React, Vide or Fusion |

## By pain

### Writing code

**1. An unexpected `nil`.** Partly: in the editor and in `alloy flux`, not in the running game.

- Safe access: `a?.b` ([?.][b-safe-index]), `a?[k]` ([?[][b-safe-bracket]), `a?:m(x)` ([?:][b-safe-method]), `f?(x)` ([?(][b-safe-call]), `a ?? b` ([??][b-coalesce]), `a ??= b` ([??=][b-coalesce-assign]).
- `a!` throws when `a` is nil, "with the source text in the message", and the type loses its `?` ([!][b-nonnil]).
- A way out: `x ?? return`, `?? break`, `?? continue`. "The checker reads the name as not nil on the lines after it." ([bail][b-bail])
  ```alloy
  local function title(player: Player) -> string
      local character = player.Character ?? return ""
      local head = character->Head ?? return ""
      return head.Name
  end
  ```
- The `optional_access` lint warns when "a value that may be nil is indexed without a guard" ([lint][l-optional-access]).
- The character is typed with every part optional: "a part can be gone by the time the code reads it" ([R15Character][b-r15]).
- `None` is a value for "empty" that a table keeps, since a key set to nil is dropped ([None][b-none]).
- What is left: the types are erased in the game. At run time only `!`, `@sealed` and the remote reader check anything.

**2. A typo reads `nil` or makes a global.** Partly.

- `@sealed` on a struct: "a write to a name it does not declare" is "an error at runtime, with the struct's name and the key", and the check artifact rejects it too. A struct without it is open: "a typo goes unnoticed." ([@sealed][b-sealed])
- `new Name { }` reports a missing field and an unknown one ([strict][b-strict], [structs or tables][b-structs-tables]).
- `@deny_unknown_fields`: "A typo in stored data then shows up at the load instead of as a field that quietly keeps its default." ([@deny_unknown_fields][b-deny])
- The `unused_variable` lint names "a typo in the name that reads it" ([lint][l-unused-variable]).
- Alloy has no `global` keyword. "A value several files share is an `export local` in one module." ([global][b-global])
- What is left: a typo on a plain table, or a new global, is luau-lsp's to catch.

**3. Types are optional, checked only in Studio, and the two checkers disagree.** Partly.

- Strict by default: `alloy init` writes `languageMode = "strict"` ([strict][b-strict]).
- The type check runs off Studio: `alloy flux` runs luau-lsp from the command line, with `new_solver = true` by default ([flux][b-flux]). So Alloy picks Luau's new solver; the two solvers still disagree inside luau-lsp.
- In the game: the remote reader checks every value ([wire][b-wire]); `@checked` passes Luau's own native argument check through ([@checked][b-checked]). Nothing else is checked at run time.

**4. No real enums or cases with data.** Yes.

- `enum` has variants with payloads. "A unit enum is a string union at runtime; a payload enum is a tagged table." ([enum][b-enum])
  ```alloy
  enum Name<T>
      Unit
      Payload(T)
  end
  ```
- A `match` with no `default` must cover every variant, and the compiler names the missing one: "this match is not exhaustive: `Msg` has no arm for `Leave`". The same holds for a union of string literals, and `Mode?` needs `case nil`. "The emit raises on a value that no arm names." ([exhaustive][b-exhaustive], [match][b-match])
- The `unreachable_default` lint flags a `default` that "would hide the next variant added" ([exhaustive][b-exhaustive], [lint][l-unreachable-default]).
- `$each(Phase)` lists the variants in order ([$each][b-each]).
- An enum crosses a remote and is checked on arrival ([remote][b-remote]). On load, an unknown variant raises, "so an old save's `"Uncommon"` never reads as another rarity" ([Deserialize][b-deserialize]).

**5. No classes; `:` versus `.`.** Partly.

- `struct` with `impl` and `trait`, built with `new`. It emits "a table type plus a metatable with `__index` and a `__tostring`" ([struct][b-struct], [impl][b-impl], [trait][b-trait], [new][b-new]).
- Luau's `class` is parsed, but "It does not compile yet: the compiler reports it and blanks the block." ([class][b-class])
- The `static_call` lint warns on "a static of an `impl` called with `:`" ([lint][l-static-call]). The `manual_class` lint points the metatable idiom at `struct` ([lint][l-manual-class]).
- What is left: a method called with `.` is luau-lsp's to catch.

**6. One table type does everything; `#t` lies with holes.** Partly.

- Types for each use: `Array` with an array literal `[1, 2, 3]` ([Array][b-array]), `HashMap` ([HashMap][b-hashmap]), `Set` ([Set][b-set]), `BitSet` ([BitSet][b-bitset]), `Queue` ([Queue][b-queue]), `Heap` ([Heap][b-heap]).
- A hole: `None` keeps a gap in an array where nil would cut it ([None][b-none]).
- Each is still a Luau table with a metatable ([Array][b-array], [structs or tables][b-structs-tables]).

**7. One number type.** Partly.

- `u8` to `f64` are type names, but only a width for the wire: "No value wraps or rounds in a local: `local hp: u8 = 300` passes the checker." ([width types][b-width-types]) `Width.saturate` and `Width.wrap` bring a value back into range by hand ([Width][b-width]).
- A newtype keeps ids apart: `struct UserId(number)`, and "a `PlaceId` does not pass where a `UserId` goes". It is a plain number at run time ([newtype][b-newtype]).
- No integer or money type. The book at 0.2.1 still says "Luau has a 64-bit `integer` type with its own library" ([width types][b-width-types]). That is out of date: Luau 0.747 removed the integer work on 2026-11-13 ([carried/platform/luau.md](../carried/platform/luau.md), the `integer` row).

**8. Errors are plain text; `pcall` loses them.** Partly.

- `Result<T, E>` with `Ok` and `Err`. An `Err` carries `trace`, a traceback. `try expr` returns the `Err` early, and `try do ... end` turns a throw into an `Err` ([Result][b-result], [try][b-try]).
- A guide says when to return an `Err` and when to throw ([results and futures][b-results-futures]).
- Lints: `dropped_result` ([lint][l-dropped-result]), `unused_must_use` with `@must_use` ([lint][l-unused-must-use], [@must_use][b-must-use]), and `raw_pcall`, because "the error loses its traceback" ([lint][l-raw-pcall]).
- Typed errors are not built. The RFC for `Error`, `Exception` and `throw` is "Accepted" at `7da2029`, and its reason is that a `Result`'s error "is usually a `string`" ([RFC][rfc-errors]).

**9. About 200 locals and 255 registers per function.** Partly: reported, not fixed.

- The build runs the output through a Luau compiler at optimization level 0 and turns a limit into a compile error, because "the build, the analyzer and `luau-compile --null` pass it, and Studio refused the module" ([lib.rs][lib-limit]). The error says what to do: "one function holds at most 200 locals, so put some in a table or in a second module" ([lib.rs][lib-limit-text]).
- A module that binds more than 150 names at the top moves its exports onto one table, after "a constants file of 219 `export const` failed in Studio" ([desugar][desugar-exports]).
- What is left: a big function still has to be split by hand. The playground can't see the limits ([lib.rs][lib-limit-wasm]).

**10. Generic code is awkward, such as `f<<T>>()`.** Partly.

- `f<<T>>()` stays. "Luau reads none at a call, so the emit casts the result instead." ([<<][b-typeargs])
- Trait bounds on functions, `function largest<T: Ord>(xs: T[]): T`. A struct, enum or interface takes no bound, "because a Luau type alias checks no bound" ([bounds][b-bound]).
- The `single_angle_call` lint catches `f<T>()` ([lint][l-single-angle]).
- Luau's limits show through: "the third `map` in one chain is `any`" ([Array][b-array]).

### Server, client and remotes

**11. A client can send anything.** Mostly.

- A remote is a typed declaration: `remote Fire(shot: Shot, id: u16) from client` ([remote][b-remote]).
- The receiver checks "every value against its type and width, an Instance against its class, a datatype against its `typeof`, and every length against the bytes the packet holds". A packet that does not fit drops ([wire][b-wire]). The runtime decodes under `pcall` and drops on failure ([remote.luau][rt-incoming]).
- `@validate(fn)` runs a predicate after decoding ([@validate][b-validate]).
- A function, thread, Future or Signal parameter is a compile error ([wire][b-wire]).
- Gap: `number`, `f32` and `f64` accept NaN and ±inf. The size check rejects a non-integer or out-of-range value only for the integer widths ([remote.luau][rt-measure]). The table path runs the same check ([remote.luau][rt-restore]), and a float read from the buffer is not checked ([remote.luau][rt-read-float]).

**12. Remote names are strings.** Yes.

- A remote is a declaration that both sides import, and the runtime makes one instance per declaration under its name ([remote][b-remote], [remote.luau][rt-server-instance]). A rename is a rename of a symbol ([language server][lsp-rename]).

**13. Packing into buffers by hand.** Mostly.

- The compiler reads a layout from the parameter types and "picks the encoding that sends fewer bytes" ([wire][b-wire]):
  ```alloy
  struct Shot
      @f32 x: number
      @f32 y: number
      @u8 power: number
  end

  remote Fire(shot: Shot, @u16 id: number) from client   -- a buffer: 11 bytes
  remote Chat(message: string) from client                 -- a table
  ```
- `@unreliable` checks the 900-byte limit at compile time ([wire][b-wire]).
- Batching is not built. `@immediate` says a fire skips "the per-frame batch" ([@immediate][b-immediate]), but the runtime says "This is the plain transport; the buffered, batched one replaces it later" ([remote.luau][rt-header]), and nothing in the runtime reads `immediate` ([attributes.rs][attrs-remote]).

**14. Server and client code mix.** Partly: clearer run-time errors, no build-time split.

- `@cfg(server)` on a function that returns nothing makes it return at once on the client. On a function that returns a value, it raises, since "a silent nil ... breaks somewhere else instead of naming the mistake" ([@cfg][b-cfg]).
- But "A shared module loads on both sides, so no form is removed at build time. Each condition is a read of RunService when the code runs." ([@cfg][b-cfg], [remote.luau][rt-cfg])
- A `.client.aly` or `.server.aly` file name "says which half of a `remote` the file sees" ([mount][b-mount]).

**15. Shared code is duplicated or split.** Partly.

- One `remote` declaration in a shared file types both halves, and a server handler gets `sender: Player` first ([remote][b-remote]).
- `@cfg` marks the parts of a shared module that run on one side ([@cfg][b-cfg]).

**16. Rate limits, validation and anti-exploit rewritten per game.** Partly.

- `@ratelimit(count, seconds)`: a per-player token bucket. "Each message counts once", and "a player's bucket goes when the player leaves" ([@ratelimit][b-ratelimit], [remote.luau][rt-buckets], [remote.luau][rt-leave]). It counts before decoding, "so a flood costs no decoding" ([wire][b-wire]). `on_ratelimited` hears the refused sender ([remote][b-remote]).
- `@validate` ([@validate][b-validate]) and `@timeout` on remote functions ([@timeout][b-timeout]).
- Nothing else: no movement or authority checks.

### Waiting and lifetime

**17. Any call may wait without saying so.** Partly.

- `async function` returns a `Future`; `await` "needs a thread the runtime owns", and elsewhere it reports ([await][b-await], [async][b-async]).
- But a plain call that yields is not marked: "a plain function yields into whatever called it" ([await][b-await]). `task.wait` and data store calls look like any call.
- `after 3 where alive do` reads its condition "when the timer fires, not when the block is scheduled" ([after][b-after]). Nothing else re-checks the world after a wait.

**18. Leaks without Maid, Janitor or Trove.** Partly.

- `using touch = part.Touched:Connect(print)` drops the value when the function ends, "at a `return`, at the last statement, or at an error" ([using][b-using]).
- `defer` runs a call when the function ends ([defer][b-defer]). `Scope` is a cleanup bag ([Scope][b-scope]). `destroy x after n` uses `Debris` for an Instance ([destroy][b-destroy]).
- What is left: "The scope is the function, not the block" ([defer][b-defer]). Nothing ties cleanup to a player or an Instance by itself. The `prefer_destroy` lint is off by default ([lint][l-prefer-destroy]).

**19. `WaitForChild` forever; `FindFirstChild` chains.** Mostly.

- `a->b` is `FindFirstChild`, nil-safe along the chain ([->][b-child]).
- `a=>b` is `WaitForChild`. With `[emit] wait_timeout` it can return nil and guards the chain; "The file `alloy init` writes sets five seconds" ([=>][b-wait-child]).
- Names are typed from the Rojo sourcemap, and the `manual_child_lookup` lint rewrites `:FindFirstChild("X")` ([lint][l-child-lookup]).

**20. An error in a spawned thread is lost.** Partly; one case is worse than plain Luau.

- An `async` body runs "on `task.spawn` under `xpcall`" and keeps the traceback ([async][b-async], [core.luau][rt-future]).
- But "An error in a body settles its Future as rejected, and the Future keeps it: nothing prints it. An `async do` block or an `async function` call that no code awaits drops its error that way." ([Future][b-future]) Plain `task.spawn` would print it.
- Signal handlers run through `task.spawn`, which "reports a handler error to the console" ([signal.luau][rt-signal]).

### Saving data

**21. Retries, budgets and session locks.** No.

- No data store layer. The guide says to answer data store work with `async function f(): Result<T, E>` ([results and futures][b-results-futures]).

**22. A save's shape changes.** Partly.

- `@derive(Serialize, Deserialize)` writes `to_table` and `from_table` ([Serialize][b-serialize], [Deserialize][b-deserialize]).
- On load: "A key the table lacks leaves the field to its default, so an older save loads." ([Deserialize][b-deserialize]) `@alias("hp")` reads an old key ([@alias][b-alias]), `@rename` sets the key ([@rename][b-rename]), `@skip` leaves a field out ([@skip][b-skip]).
- What is left: no save versions and no migration steps.

**23. `Vector3`, `CFrame` and Instances can't be saved.** No.

- The serde derive converts structs, arrays, `HashMap`, `Set` and enums, and has no case for `Vector3` or `CFrame` ([structs.rs][structs-serde]). Such a field goes into the table as it is.
- On a remote, they travel "beside the buffer in the engine's own encoding" ([wire][b-wire]).

### Structure and scale

**24. `require` paths and load order; frameworks.** Partly.

- `import { a } from "./m"` with types; `import Players from "@game/Players"` for a service ([import][b-import]).
- `@alias` paths become instance paths from the Rojo tree ([mount][b-mount]).
- No start order or service model. A bootstrap is written by hand with `@cfg`: "`startup` calls `start_server` and `start_client`, and each half runs on its own side" ([@cfg][b-cfg]). An `attribute ... as requires ... end` can state what a framework's classes must have ([attribute][b-attribute]).
- Types are not lost between server and client for remotes ([remote][b-remote]).

**25. Circular requires.** Partly.

- The `circular_import` lint reports "two files that import each other" across the whole project in `alloy flux` ([lint][l-circular-import], [flux][b-flux]).
- `import type` both ways is allowed, but "luau-lsp types no cycle of requires", so the import that closes the cycle reads as `any` ([import][b-import]).

**26. Attributes, Instance names and tags are strings.** No.

- Alloy's `attribute` is metadata on Alloy declarations, read with `Attributes.get` ([attribute][b-attribute], [Attributes][b-attributes]). It is not Roblox's Instance attributes.
- Instance children are typed from the sourcemap ([lint][l-child-lookup]). No typed `GetAttribute` or `CollectionService` tag was found in the book or the runtime.

**27. Renaming a field means finding every use.** Partly.

- Its language server answers a rename itself for an exported name: "the rename reaches the declaration, every import list that names it, every use under an unaliased entry, and every `M.name`" ([navigation.rs][lsp-rename]).
- `new Name { }` and `@sealed` catch a renamed field at construction and on writes ([strict][b-strict]).

### Testing and tooling

**28. Testing means playing in Studio.** Mostly.

- A `@test` function sits beside the code and is blanked from the ship output. `alloy test` writes a lest spec per file and `--run`, `--coverage` and `--filter` run it ([test][b-test], [@test][b-test-attr]).
- `$expect(hp):toBe(100)` with jest's matcher names ([$expect][b-expect]).
- A remote fired in a test records its call on `remote.calls` instead of sending ([remote.luau][rt-test-calls]).
- What is left: no stand-ins for Roblox services or Instances beyond a `task.wait` shim ([test][b-test]).

**29. Multiplayer bugs are hard to reproduce.** No.

**30. A tool kit put together by hand.** Partly.

- One binary: `init`, `build`, `check`, `flux`, `lint`, `fmt`, `test`, `doc` ([init][b-init], [build][b-build], [check][b-check], [flux][b-flux], [lint][b-lint], [fmt][b-fmt], [test][b-test]).
- `alloy init` writes `alloy.toml`, the Luau config, a style preset and an `AGENTS.md` or `CLAUDE.md` for coding agents ([init][b-init]).
- Still needs luau-lsp for types ([flux][b-flux]), lest for tests ([test][b-test]), Rojo or Argon for sync ([mount][b-mount]) and a package manager: "Alloy runs no package manager and depends on none" ([init][b-init]).

**31. No good runtime off Roblox.** Partly.

- At 0.2.1 tests run on lest, where "the runtime falls back to plain coroutines" ([test][b-test]).
- 0.3.0-rc added file, process, terminal and system modules off Roblox ([a8398d5][c-a8398d5]).

**32. No official language server.** Partly.

- `alloy-lsp` "desugars each Alloy buffer in memory, feeds the emitted Luau to a child luau-lsp process as shadow documents, and maps every result back" ([main.rs][lsp-main]). It still rests on luau-lsp.

**33. No sync tool that fits.** No.

- Alloy reads a Rojo or Argon project file and writes `.alloy/build.project.json` and `sourcemap.json` for `rojo serve` ([mount][b-mount]). Rojo still syncs.

**34. No package manager.** No.

- The init wizard offers ember, pesde, wally or none ([init][b-init]).
- Ingots are compiler plug-ins fetched from GitHub releases with a lock file, not packages of code ([ingots][b-ingots]).

**35. No command to build a place, run its tests or check it in CI.** Partly.

- `alloy check` exits with one "on any diagnostic or denied lint" ([check][b-check]); `alloy flux` adds the type check ([flux][b-flux]); `alloy test --check` fails when a spec would change ([test][b-test]).
- No place file: Rojo builds it ([mount][b-mount]).

### Speed

**36. Fast code means awkward rewrites.** No.

- Alloy writes "fixed Luau on the same line" ([README][readme-21]). No pass in `crates/alloy/src/` optimizes the output: a search for "optimi" finds only the level-0 compile that looks for the limits ([lib.rs][lib-limit]) and Roblox API names.
- Some forms add a closure called in place: a comprehension ([comprehension][b-comprehension]), a pipe outside a `local`, `return` or assignment ([|>][b-pipe]), and a `?.` chain after `and`, `or` or `??` ([?.][b-safe-index]).
- Perf lints: `concat_in_loop` ([lint][l-concat-loop]), `service_in_loop` ([lint][l-service-loop]), `table_insert_position` ([lint][l-insert-position]).
- Cost notes: "`@alias` and `@sealed` add a metamethod on each read or write of an absent key, so leave them off a struct in a hot loop" ([structs or tables][b-structs-tables]).
- `BitSet` claims `add` and `has` run "about 2x faster" than a `Set` ([BitSet][b-bitset]). Not measured here.

**37. Native code is opted into by hand.** No.

- `@native` and `@inline` pass through to Luau ([@native][b-native], [@inline][b-inline]).

**38. Many small tables mean collector pauses.** No.

- Width types pack only on the wire ([width types][b-width-types]). A struct is a table ([structs or tables][b-structs-tables]).

**39. Slow code is invisible until profiled.** No.

- No profiler labels or timing in the book or the runtime.

### Screens

**40. Interface code.** Partly.

- An `.alx` file is Alloy with markup, "the way JSX sits in TypeScript". It lowers to React by default, or to Vide or Fusion through `[alx.factory]`. A file that starts with `<script>` is a component, "after Svelte" ([markup][b-markup]).
  ```alx
  <TextButton Size={new UDim2(1, 0, 0, 24)} Activated={props.on_pick}>
      {props.item.name} x{props.item.count}
  </TextButton>
  ```
- "An attribute value must fit the type of its property" ([markup][b-markup]).
- Keeping the screen in step with state is left to the library.

## What its own record says it got wrong

From the commits between 0.1.9 and 0.2.1, and comments in the code:

- "A `const` with an initialiser block was nil." ([725f94f][c-725f94f])
- A bare `case None` "chose the std value and dropped the variant with no report" ([28c845e][c-28c845e]).
- An old save's `"Uncommon"` "ran the last arm of every match" before load checked enum values ([structs.rs][structs-uncommon]).
- Modules that passed the build and the analyzer were refused by Studio for the 200-local limit ([lib.rs][lib-limit], [desugar][desugar-exports]). The runtime itself "held 110 of the 200 locals" ([f1a39e1][c-f1a39e1]).
- The runtime's types reached 15,012 type nodes, past the 15,000 that luau-lsp and Studio allow ([80af140][c-80af140]).
- `id<number>(5) < 10` stopped with "a chained comparison goes one way" ([186d626][c-186d626]).
- Table methods on `jecs.World` stopped the checker with "Code is too complex" ([e3100d9][c-e3100d9]).

## Reliability

- 961 commits from 2026-09-05 to 0.2.1; one author wrote 869 and another 90 (`git shortlog`).
- CI runs `cargo fmt --check`, clippy with `-D warnings` and `cargo test --workspace` ([ci.yml][ci]). The 2026-11-24 bug batch reports "2,971 tests" ([725f94f][c-725f94f]).
- Thirteen tagged releases from 0.1.0 (2026-10-23) to 0.2.1 (2026-12-10), about one every four days, plus 21 release candidates (`git tag`).
- MIT license.

## After 0.2.1

0.3.0-rc (2026-12-11) and rc.2, same day:

- Static members, import attributes and conditional contracts, behind flags ([0c8562b][c-0c8562b], [2ff729e][c-2ff729e], [38c891a][c-38c891a]).
- File, process, terminal and system modules off Roblox ([a8398d5][c-a8398d5]); the Roblox layer split from the core by platform ([85bfe9e][c-85bfe9e]).
- Project types in the init wizard ([118d385][c-118d385]); the editor served from the `alloy` binary ([8fd9aea][c-8fd9aea]); `table.shuffle` ([caaebdc][c-caaebdc]).

## Not confirmed

- **Nothing was built or run.** Every behaviour here comes from the book, the source or a commit message. No emit was checked against a run.
- **No speed claim was measured,** such as `BitSet`'s "about 2x".
- **The issue tracker was not read.** This session can clone public repositories but its GitHub API access is limited to Anvil's own repository, so issues, stars and discussions were out of reach.
- **The website** was not compared with the book entry by entry this time. Its last commit (`fbead08`, 2026-12-11) is the 0.3.0-rc.2 docs.
- Whether `@immediate` changes anything: the attribute is accepted on a remote ([attributes.rs][attrs-remote]) and nothing in the runtime reads it.

[readme-16]: https://github.com/alloy-luau/alloy/blob/v0.2.1/README.md#L16
[readme-21]: https://github.com/alloy-luau/alloy/blob/v0.2.1/README.md#L18-L23
[lib-head]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lib.rs#L1-L6
[lib-limit]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lib.rs#L693-L736
[lib-limit-wasm]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lib.rs#L737-L741
[lib-limit-text]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lib.rs#L742-L768
[desugar-exports]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/desugar/mod.rs#L2826-L2835
[structs-serde]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/desugar/structs.rs#L2082-L2210
[structs-uncommon]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/desugar/structs.rs#L2113-L2117
[attrs-remote]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/desugar/attributes.rs#L48
[fflags-exp]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/fflags.rs#L59-L67
[lsp-main]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy-lsp/src/main.rs#L1-L6
[lsp-rename]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy-lsp/src/proxy/navigation.rs#L169-L174
[ci]: https://github.com/alloy-luau/alloy/blob/v0.2.1/.github/workflows/ci.yml#L40-L45
[rt-header]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L15-L19
[rt-cfg]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L39-L60
[rt-server-instance]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L923
[rt-measure]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L264-L330
[rt-read-float]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L523-L526
[rt-restore]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L546-L590
[rt-buckets]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L741-L765
[rt-incoming]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L818-L845
[rt-test-calls]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L870-L899
[rt-leave]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/remote.luau#L926-L927
[rt-future]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/core.luau#L813-L836
[rt-signal]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/std/alloy/std/signal.luau#L83-L114
[rfc-errors]: https://github.com/alloy-luau/rfcs/blob/7da2029/docs/std-errors-and-exceptions.md
[c-186d626]: https://github.com/alloy-luau/alloy/commit/186d626
[c-f1a39e1]: https://github.com/alloy-luau/alloy/commit/f1a39e1
[c-80af140]: https://github.com/alloy-luau/alloy/commit/80af140
[c-725f94f]: https://github.com/alloy-luau/alloy/commit/725f94f
[c-28c845e]: https://github.com/alloy-luau/alloy/commit/28c845e
[c-e3100d9]: https://github.com/alloy-luau/alloy/commit/e3100d9
[c-a8398d5]: https://github.com/alloy-luau/alloy/commit/a8398d5
[c-85bfe9e]: https://github.com/alloy-luau/alloy/commit/85bfe9e
[c-0c8562b]: https://github.com/alloy-luau/alloy/commit/0c8562b
[c-2ff729e]: https://github.com/alloy-luau/alloy/commit/2ff729e
[c-38c891a]: https://github.com/alloy-luau/alloy/commit/38c891a
[c-118d385]: https://github.com/alloy-luau/alloy/commit/118d385
[c-8fd9aea]: https://github.com/alloy-luau/alloy/commit/8fd9aea
[c-caaebdc]: https://github.com/alloy-luau/alloy/commit/caaebdc
[l-optional-access]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L371
[l-dropped-result]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L385
[l-static-call]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L392
[l-unreachable-default]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L406
[l-circular-import]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L490
[l-single-angle]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L498
[l-unused-must-use]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L505
[l-unused-variable]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L540
[l-prefer-destroy]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L576
[l-raw-pcall]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L674
[l-manual-class]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L695
[l-concat-loop]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L788
[l-service-loop]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L795
[l-insert-position]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L802
[l-child-lookup]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs#L817
[b-coalesce-assign]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L20
[b-width]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L44
[b-width-types]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L48
[b-defer]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L76
[b-using]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L80
[b-bail]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L84
[b-newtype]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L92
[b-comprehension]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L104
[b-coalesce]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L120
[b-pipe]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L124
[b-safe-index]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L128
[b-safe-bracket]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L132
[b-safe-method]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L136
[b-safe-call]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L140
[b-child]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L144
[b-wait-child]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L148
[b-typeargs]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L156
[b-bound]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L160
[b-nonnil]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L164
[b-struct]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L205
[b-impl]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L209
[b-trait]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L213
[b-enum]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L225
[b-match]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L229
[b-import]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L258
[b-global]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L266
[b-async]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L286
[b-await]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L290
[b-try]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L294
[b-new]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L306
[b-destroy]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L314
[b-after]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L318
[b-attribute]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L322
[b-remote]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L327
[b-expect]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L392
[b-each]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L396
[b-serialize]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L446
[b-deserialize]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L450
[b-cfg]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L459
[b-alias]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L463
[b-deny]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L471
[b-native]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L483
[b-checked]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L487
[b-must-use]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L495
[b-inline]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L499
[b-rename]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L507
[b-skip]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L511
[b-test-attr]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L515
[b-immediate]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L523
[b-ratelimit]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L527
[b-timeout]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L531
[b-validate]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L535
[b-class]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L567
[b-hashmap]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L577
[b-set]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L581
[b-bitset]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L585
[b-array]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L589
[b-future]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L601
[b-result]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L605
[b-r15]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L614
[b-queue]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L622
[b-heap]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L626
[b-scope]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L630
[b-none]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L642
[b-attributes]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L666
[b-sealed]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L670
[b-strict]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L674
[b-results-futures]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L678
[b-exhaustive]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L682
[b-wire]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L686
[b-lint]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L690
[b-flux]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L694
[b-test]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L698
[b-fmt]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L702
[b-check]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L706
[b-build]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L710
[b-structs-tables]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L722
[b-init]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L727
[b-markup]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L767
[b-ingots]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L775
[b-mount]: https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/docs/table.rs#L779
