# Alloy

Alloy is a language for Roblox that compiles to Luau, with its compiler written in Rust. It adds structs, payload enums, `match`, traits, `Result`, derives and attributes to Luau, and its docs point to Rust for several of them: derives that clone "the way Rust's derive clones", an `@allow` that works "the way Rust's `#[allow]` does", naming defaults that "follow Rust". This file says what it has, feature by feature, and which Anvil area each feature touches. It decides nothing.

**Read:** Alloy 0.1.9, tag `v0.1.9` (commit `c682fe4`, 2026-11-10), from 2026-11-14 to 2026-11-15, by one thread with no helpers. The compiler's `main` had one later commit (`43eadb7`, 2026-11-10, a language-server fix). Re-check before relying on a fact: Alloy shipped ten versions in its first eighteen days, 0.1.0 on 2026-10-23 to 0.1.9 on 2026-11-10 (from its tags; 0.1.6 has a release commit, `4aa776e` of 2026-11-04, and no tag).

## Why this file exists

The owner, 2026-11-14:

> I would like to add that aside from Rust, Alloy (https://alloy-luau.github.io/) is also a great source of inspiration. Its a very similar project as ours which is also inspired off of Rust. It seems pretty well made and has a lot of features which i want to also see in anvil.

They said much the same on 2026-11-03 ([reference/owner-material/2026-11-03-game-scripting-languages.md](../reference/owner-material/2026-11-03-game-scripting-languages.md)). On 2026-11-15 the owner added Alloy to the starting sheet in [CLAUDE.md](../CLAUDE.md) as a second point of comparison: each choice also says what Alloy does, where it has the feature, and why Anvil matches it or differs. The sheet still says that what another language chose is never a reason by itself. So in an Anvil case, Alloy's form is shown beside Rust's and the options found from the problem, and is judged on the criteria like them. Which of Alloy's features the owner wants is theirs to say when the area comes up.

## The sources

| Short name | What it is | How it was read |
|---|---|---|
| The book | Alloy's docs are compiled into the compiler: `alloy doc <topic>` prints an entry, and the website renders the same entries. 168 entries in `crates/alloy/src/docs/table.rs`. | Read at `v0.1.9`. Each link below goes to the line of the entry. |
| The website | [alloy-luau.github.io](https://alloy-luau.github.io/), built from [its own repository](https://github.com/alloy-luau/alloy-luau.github.io), whose last commit (`4384b40`, 2026-10-25) is titled "the doc table, tour and playground of Alloy 0.1.3". The live page header says "v 0.1.3". | Compared entry by entry with 0.1.9's book by script: every entry matches word for word except `attribute`, the markup article and the ingots article, and 0.1.9 adds no entry. So a website page shows what 0.1.9 does, except on those three. The links below go to the 0.1.9 source; the website's page for the same section is named where one exists. |
| Golden tests | `crates/alloy/tests/cases/`: 145 files, each `.aly` source beside the `.luau` the compiler must emit, run by `crates/alloy/tests/golden.rs`. | Read at `v0.1.9`. |
| Runtime | `crates/alloy/std/alloy.luau`, 4,413 lines, the module emitted code requires. | Read at `v0.1.9`. |
| RFCs | [github.com/alloy-luau/rfcs](https://github.com/alloy-luau/rfcs), 11 RFCs, last commit `b865799` (2026-10-23). | Read at that commit. |
| History | The compiler's git log: 911 commits up to `v0.1.9`, from 2026-09-05 to 2026-11-10. | Read with git. |

What could not be read or run is listed under [Not confirmed](#not-confirmed). The most important: **the compiler was not built or run**, because running the downloaded code was refused in this session. Every emit shown here is a golden test's expected output, not a run.

## What Alloy is

- "A strict superset of Luau that compiles to plain Luau, line for line." "Every Luau file is already an Alloy file." ([README][readme])
- "Each construct compiles to fixed Luau on the same line, so a stack trace, a breakpoint, and an analyzer diagnostic all point at the line you wrote." ([README][readme])
- "The compiler never looks at a type. Luau's own checker types the emitted code through luau-lsp." ([website introduction][intro]) The library's header says the same: "It does not own a type solver; luau-lsp checks the emitted Luau." ([lib.rs][lib]) It does read the types a file writes in places: `destroy x after n` "picks by the type the file shows, and asks `typeof(x)` at run time when the file shows none" ([book: destroy][b-destroy]), and the `parallel` check knows an Instance by "an annotation or a cast with an Instance class", among other signs ([book: parallel][b-parallel]). So it infers no types of its own and reads the ones written down.
- What it checks itself: "the contracts the checker cannot see: exhaustive matches, complete struct construction, implemented traits, sealed structs, and data-only remotes" ([website introduction][intro]; the list is in [book: strict][b-strict]).
- Its design rule: "A feature earns its place when it removes a pattern that Roblox code writes by hand, has one fixed emit, and adds no line." ([website introduction][intro])
- One compile writes two outputs: `ship`, the code Roblox runs, and `check`, what luau-lsp sees, with the types kept ([book: build][b-build]). The type errors luau-lsp finds in `check` are mapped back to Alloy lines ([book: flux][b-flux]), and a module named `shapes` "turns the checker's printed types back into the names the source wrote" ([lib.rs][lib-shapes]).
- Emitted code requires one runtime, written as `alloy.luau` at the output root ([book: build][b-build]).

## One program, and what it becomes

From Alloy's [README][readme]:

```luau
struct Player
    name: string
    hp: number = 100
end

enum Msg
    Join(Player)
    Leave(Player)
end

local function greet(m: Msg): string
    match m with
        case Join(p) then return `welcome, {p.name}`
        case Leave(p) then return `bye, {p.name}`
    end
end

local hp = workspace->Arena->Boss?.Humanoid?.Health ?? 0
```

What a payload enum and a `match` become, from the golden test [05_enums_match.luau][g-enums] (cut down; each constructor is one line in the file, and the type follows on the `end` line):

```luau
local __alloy = require("@alloy") local Msg = {} Msg.__index = Msg
    function Msg.Join(_1: Player): ... return (setmetatable({ tag = "Join", _1 = _1 }, Msg) :: any) end
    -- one constructor per variant, then Msg.is, Msg.__tostring and `type Msg = ...`

local function describe(msg: Msg): string
    return (
        if type(msg) == "table" and msg.tag == "Join" then `{msg._1.Name} joined`
        elseif type(msg) == "table" and msg.tag == "Chat" and (#msg._2 > 200) then `{msg._1.Name} sent a wall of text`
        elseif type(msg) == "table" and msg.tag == "Chat" then `{msg._1.Name}: {msg._2}`
        elseif type(msg) == "table" and msg.tag == "Leave" then `{msg._1.Name} left` else error("match: no arm covers this value", 2)
    )
end
```

What the nil operators become, from [safe_access.luau][g-safe] (source line, then emit):

```luau
local b = t?.x?.y.z
-- local _1 = (if t == nil then nil else t.x) local b = (if _1 == nil then nil else _1.y.z)
local i = w->Map->Spawns->Spawn1
-- _1 = (if w == nil then nil else w:FindFirstChild("Map")) local _2 = (if _1 == nil then nil else _1:FindFirstChild("Spawns")) local i = (if _2 == nil then nil else _2:FindFirstChild("Spawn1"))
local o = t?.x ?? 0
-- _1 = (if t == nil then nil else t.x) local o = (if _1 == nil then 0 else _1)
```

## The survey, by Anvil area

The areas are those of [sketch/areas.md](../sketch/areas.md), in its working order. Each line is what Alloy does, with its source. "Not found" means the book's 168 entries were searched for it and hold nothing; it does not mean Alloy could not do it some other way.

### 1. How code is written down

- **Blocks** close with `end`, as Luau's do: "Every Alloy block closes with `end`." ([golden 05][g-enums-src]) Statements need no separator, as in Luau ([README][readme]: every Luau file is an Alloy file).
- **Declaration headers.** A body on the lines below needs no word after the name; `enum Color as Red, Green end` puts the members on the header's line, and `alloy fmt` removes an `as` that a body below doesn't need ([book: as][b-as]). Enum members separate by a new line, `,` or `;` ([golden 05][g-enums-src]).
- **Keywords are contextual.** Nearly every word Alloy adds is "also free as a name": `local remote = folder.Hit` is a variable, and `remote` declares only "before a name or `function` on the same line" ([book: remote][b-remote]; the same "also free as a name" note is on `struct`, `enum`, `match`, `import`, `const`, `async`, `await`, `try`, `new`, `delete` and the rest). Why: a reserved `remote` turned away ordinary Luau files ([RFC: Luau parity][rfc-parity]).
- **Comments** are Luau's. A `---` comment documents the next code for Moonwave and luau-lsp, and the emit keeps it where the source put it (commit [`a347dd9`][c-docs], 0.1.6).
- **Comments that steer tools.** `--@alloy-ignore`, `--@alloy-ignore-start` and `-end`, `--@alloy-expect-error`, `--@alloy-nocheck`, `--@alloy-lint name=level` and `--@alloy-preserve` change what the diagnostics report for a line, a region or a file; Luau's `--!strict` passes through ([book: directives][b-directives]).
- **Error codes.** "Every diagnostic carries the book section it belongs to as its code, `Alloy(4.2)`; the number links to the section in the editor, and `alloy doc 4.2` prints it." ([book: directives][b-directives])
- **Naming** is a lint, `naming_convention`, whose defaults "follow Rust": snake_case for variables, functions, methods, parameters and fields; PascalCase for structs, enums, variants, traits, interfaces, types, namespaces and remotes; a `const` either snake_case or SCREAMING_SNAKE_CASE. It warns by default, and `alloy fmt` and `alloy flux --fix` rename, except names another file or saved data reads ([book: naming][b-naming]).
- **The formatter**, Anneal, defaults to two-space indents, single quotes, column 100, parentheses on every call (`call_parentheses = "always"`) and no block collapsed onto one line (`collapse_simple_statement = "never"`) ([book: fmt][b-fmt]).
- **A value from a condition:** a ternary `c ? a : b` ([book: ?][b-ternary]), beside Luau's `if c then a else b`.
- **A `match` arm's value** is its last line, "as in a Rust block", and "A line that starts with `(`, `[`, `{`, `-`, or a string does not join the line above" there ([book: match][b-match]).
- `[[` stays Luau's long string, so a nested array is written `[ [1, 2] ]` ([book: array literal][b-array-lit]).

### 2. Values and variables

- `local`, and `const`, which is Luau's own and passes through; a reassignment is a compile error. The freeze is shallow: a field of a `const` table can still be written ([book: const][b-const]).
- A `local` that nothing assigns again is rewritten to `const` by the formatter (`prefer_const = true` by default) and reported by the `prefer_const` lint ([book: fmt][b-fmt], [book: naming][b-naming]). The pedantic lint `const_mutation` reports writes into a `const` table's fields ([book: const][b-const]).
- **Destructuring:** `local { name, hp = health } = player`, `local [first, ...rest] = xs`, and a let-else, `local Ok(v) = result else return end`, whose `else` must leave ("An `else` that can reach its `end` is a compile error"). A parameter takes the table pattern: `function draw({ x, y }: Point)` ([book: local][b-local]).
- `a ??= b` sets `a` when it is nil ([book: ??=][b-coalesce-assign]).
- **State a file shares** lives in a module: `export local`, read through `import`. The `stale_export` lint reports a later write to an exported `local`, since an importer copies the value at require time ([book: export][b-export]).

### 3. Built-in types

- Numbers are Luau's `number`. The book has no whole-number type; widths appear only as wire attributes on a remote's parameters and fields, `@u8` to `@f32` ([book: @u8][b-u8]).
- **Bitwise operators are words:** `bor`, `band`, `bxor`, `bnot`, `shl`, `shr`, each emitting the `bit32` call ([book: bor][b-bor]).
- `x in t` searches an Array by value, a Set or HashMap by `:has`, a string by substring and a table by key; `2 in { 5, 6 }` is an error, because the items sit under keys 1 and 2 ([book: in][b-in]).
- `x is T` tests a type and narrows `x` in the branch; it emits `type`, `typeof`, `IsA` or a metatable check, by the name ([book: is][b-is]).
- Type negation, `~T`: "every value that is not a `T`", as a Luau type function ([book: ~][b-neg]).
- `Symbol`, a key no string can collide with ([book: Symbol][b-symbol]).

### 4. How values are shared and changed: the model

- A struct is a Luau table with a metatable ([book: struct][b-struct]), and a method writes its fields in place, `self.count += 1` ([book: private][b-private]). `==` on two structs is identity unless the struct derives `Eq`: the `identity_compare` lint warns that "`==` on two tables compares identity, so a value built in the comparison equals no other" ([lints][l-identity]). A copy is asked for: `@derive(Clone)` writes `clone`, "field by field, the way Rust's derive clones", and an Instance stays shared ([book: Clone][b-clone]).
- `read x: T` and `write x: T` make a field read-only or write-only, and `read T[]` an array without its writers ([book: read][b-read], [book: ReadArray][b-readarray]); `Readonly<T>` and `Sink<T>` do it for every field of a type ([book: Readonly][b-readonly]).

### 5. Control flow

- `match e with case P then ... default ... end`, as a statement or an expression, with several values at once, `match a, b with`, and `as name` for the value under match ([book: match][b-match]).
- **Patterns:** a variant with its payload, `_` or a lowercase name, a literal, a dotted path `Color.Red`, a struct `Vec2 { x = 0, y }`, an array `[first, ...rest]`, `or` between alternatives, and a guard `case n where n > 5`. "a bare name with a capital is a unit variant", and `case MAX` with a `MAX` in scope is an error ([book: match][b-match]).
- **Exhaustive:** a `match` with no `default` must cover every variant, and the error names the missing one; a literal, struct or array match needs a `default`; "A guarded arm proves nothing about coverage." A `default` under arms that already cover everything draws the `unreachable_default` lint, "because that default would hide the next variant added" ([book: exhaustive][b-exhaustive]).
- **Emit:** an if-chain on the tag that ends in `error("match: no arm covers this value", 2)` ([golden 05][g-enums]).
- **Bind and test in one step:** `if local x = f() where cond then`, chained with `;`, `while local job = queue:pop() do`, and the guard form `if not local x = f() then return end` ([book: where][b-where]).
- **A loop filter:** `for _, p in players where p.Team ~= nil do`, emitted as `if not (cond) then continue end` on the `do` line; the loop head destructures, `for _, { x, y } in points do` ([book: for][b-for], [book: where][b-where]).
- `$matches(e, Ok(_))` tests a pattern without a `match` ([book: $matches][b-matches]).

### 6. Functions and closures

- Luau's functions. A top-level `function` is a local of its file (commit [`f1c0931`][c-toplocal], 2026-09-14).
- A return type may be written `-> T` after the parameters ([book: ->][b-arrow]); the style guide writes it that way ([style][style]).
- `obj:method` without a call is the method bound to `obj`, a function to pass along ([book: :][b-colon]).
- Luau's `@native`, `@checked`, `@inline`, `@noinline` and `@deprecated` pass through ([book: @native][b-native]).
- **Macros:** `macro name(params) ... end`, called as `$name(...)`, a compile-time template whose locals are renamed per expansion, exported and imported like a name ([book: macro][b-macro]). Built-in ones: `$dbg`, `$todo`, `$unreachable`, `$assert`, `$assert_eq`, `$nameof`, `$stringify` ([book: $dbg][b-dbg]). [sketch/areas.md](../sketch/areas.md) has no area for macros; the owner named macros for the Roblox API area (17).

### 7. Generic code: the notation

- `<T>` on functions, structs, enums and type aliases. A bound, `<T: Ord>` or `<T: Display & Debug>`, goes on a function or method only, "because a Luau type alias checks no bound" ([book: bound][b-bound]).
- Explicit type arguments are written `f<<T>>(x)`, `new Stack<<string>>()`: "Luau reads none at a call, so the emit casts the result instead" ([book: <<][b-typeargs]).

### 8. Collections

- `[1, 2, 3]` is an `Array<T>` with methods on its metatable, so `xs:map(f)` works; `T[]` names the same type ([book: array literal][b-array-lit], [book: Array][b-array]).
- `$set[1, 2, 3]` and `$map[["a", 1], ["b", 2]]` build a `Set` and a `HashMap` ([book: $set][b-set-lit], [book: $map][b-map-lit]).
- The std also has `BitSet` (one bit per number in a buffer; the book says `add` and `has` "run about 2x faster" than a `Set<number>`, a claim not checked here), `Queue`, `Heap` and a lazy `Iter` ([book: BitSet][b-bitset], [book: Queue][b-queue], [book: Heap][b-heap], [book: Iter][b-iter]).
- Table spread, `{ ...base, x = 1 }` ([book: ...][b-spread]).

### 9. Absent values and errors

- **Nine nil operators** "cover the nil checks that Roblox code writes by hand" ([website: safe access](https://alloy-luau.github.io/docs/language/safe/)): `a?.b`, `a?[k]`, `a?:m(x)`, `f?(x)`, `a ?? b`, `a ??= b`, `a!`, and two Instance lookups, `a->b` and `a=>b` (under area 17). "The `?` guards the rest of the chain, and `!` ends the guard." ([book: ?.][b-safe]) `??` lets `false` through, unlike `or` ([book: ??][b-coalesce]). `a!` throws with the source text in the message ([book: !][b-bang]).
- The `optional_access` lint warns when a value typed `T?` is indexed with no guard ([lints][l-optional]).
- **`Result<T, E>`**, `Ok`, `Err`, from the std, read with `match`, `if local Ok(v) = r`, or methods ([book: Result][b-result]). `try expr` returns the `Err` early; `try do ... end` turns a throw into an `Err` with the traceback; `try await` does it for a Future; `Result.pcall` wraps a call that throws ([book: try][b-try]). An `Err` carries a `trace` ([book: Err][b-err]).
- The `dropped_result` lint warns on "a call of a `Result` function whose value nothing reads" ([lints][l-dropped]).
- **Its guidance:** "Return an `Err`. Do not throw and then catch your own throw." "`Result.pcall` is for a foreign call that throws. [...] Do not spread `Result.pcall` through game logic." "Throw with `error` or `assert` when the failure means the code is wrong. [...] A Result that every caller unwraps is a throw with more steps." ([book: results and futures][b-resfut])
- `throw` and an `Error` type are accepted in an RFC ([RFC: errors and exceptions][rfc-errors], status "Accepted") and have no entry in the 0.1.9 book.

### 10. Types you define

- **Structs:** `struct Name ... end` with typed fields and defaults ([book: struct][b-struct]). Construction always takes `new`: `new Name { x = 1 }` fills the fields, and "every field without a default is set; no unknown field" is checked at compile time ([book: struct][b-struct], [book: strict][b-strict]). `new Name(...)` calls the impl's constructor; braces after it set fields and set `Parent` last, "so an Instance enters the tree with its properties set" ([book: new][b-new]).
- `print(v)` shows `Name { x = 1, y = 2 }` with no derive ([book: struct][b-struct]).
- **Visibility:** `private` fields and methods reach only the struct's own `impl`, checked in the check output and by the `private_access` lint; `public` is the default ([book: private][b-private]).
- `@sealed` makes a write to an undeclared field raise at run time, through `__newindex` ([book: @sealed][b-sealed]).
- **Derives:** `Eq`/`PartialEq` (`__eq` by fields), `Ord` (`__lt` and `__le` in field order), `Debug`, `Clone`, `Default` (each field at its type's zero, `Vector3.zero` included), `Serialize` and `Deserialize` (area 20) ([book: @derive][b-derive], [book: Default][b-default]).
- **Enums:** "A unit enum is a string union at runtime; a payload enum is a tagged table." Enums take type parameters, and `impl Name` adds methods ([book: enum][b-enum]).
- `interface` is a structural shape, "sugar over `type`", with `extends` ([book: interface][b-interface]); `type` aliases pass through to Luau ([book: type][b-type]); `expr satisfies T` checks a literal against a type ([book: satisfies][b-satisfies]); `Partial<T>` makes every field optional ([book: Partial][b-partial]).
- `class` from Luau's classes RFC parses, and "does not compile yet" ([book: class][b-class]).
- `namespace Name ... end` groups declarations under one name, with `private` members ([book: namespace][b-namespace]).
- **What a struct costs, by Alloy's account:** "A field read is a plain table read [...] A method call takes one metatable lookup [...] `@alias` and `@sealed` add a metamethod on each read or write of an absent key, so leave them off a struct in a hot loop." ([book: structs or tables][b-structs-tables])

### 11. How values are shared and changed: the cases

Nothing beyond area 4.

### 12. Generic code and shared behaviour: the rest

- `trait Name ... end` holds method signatures, a body being a default; `impl Trait for Name` implements it, checked for every method "with the trait's arity" ([book: trait][b-trait], [book: strict][b-strict]). A trait emits a type, and an `impl` "Emits functions on the class table" ([book: impl][b-impl]).
- **Operator traits write metamethods:** `Add` writes `__add`, `Eq` `__eq`, `Lt` and `Le`, `Display` (`to_string`, `__tostring`), `Call`, `Len`, `Concat`, and `Drop`, which `delete` runs as `Destroy` ([book: trait][b-trait], [book: Traits][b-traits]).
- **Extensions:** `impl Vector3` or `impl string` adds methods to a type Alloy doesn't own. It needs `export` and works project wide, and "Its method replaces the type's own method of the same name" ([book: impl][b-impl]).
- **Attribute contracts:** `attribute service on impl as requires public function Start(self) ... end` makes the compiler check that what carries `@service` has those members; `each` writes one clause per list entry, so `@provider({ lifecycles = [ Init, Start ] })` asks for exactly those methods ([book: requires][b-requires], [book: each][b-each]). "The check is structural" ([book: requires][b-requires]).

### 13. Files, modules and packages

- `import { a, b as c, type T } from "./m"`, `import * as M`, default imports, and `export` on any declaration ([book: import][b-import], [book: export][b-export]). A type-only import emits no `require`, so two modules may name each other's types ([book: type][b-type]).
- **The std is imported, not ambient:** `[std] globals = "none"` is the default, apart from the names the language owns (`Future`, `Result`, `Ok`, `Err`, `Array`, the traits) ([book: std][b-std]). Why, from its RFC: with every std name ambient, "A reader cannot tell where a name comes from" ([RFC: std imports][rfc-std]).
- **Roblox services are imports:** `import { Players, ReplicatedStorage } from "@game"` lowers to `game:GetService` on the import's own line ([book: import][b-import]).
- A `.json` or `.toml` file imports as a table, built into a Luau module ([book: data][b-data]).
- `.d.aly` files declare globals every file sees ([book: declare][b-declare]).
- `global` was removed (area 16 and the history below) ([book: global][b-global]).
- **Packages** come from Ember, `embr add` ([llms.txt][llms]); the init wizard offers Ember, pesde, Wally or none ([book: init][b-init]). An import into another project builds that project by its own `alloy.toml` ([book: build][b-build]).
- `circular_import` reports two files that import each other ([book: flux][b-flux]).

### 14. Waiting and running at the same time

- `async function f()` returns a `Future`; "The body runs on `task.spawn` under `xpcall`, and the Future memoizes the result." `async do ... end` is an expression whose value is that Future ([book: async][b-async]).
- `await` needs a thread the runtime owns: an `async` body, an `after` block, the top level of a `*.server.aly` or `*.client.aly` script, or a function written in the call to `task.spawn`, a signal's `Connect` and the like. "Anywhere else it reports." The reason given: "a caller that is C code, such as a `table.sort` comparator, kills the thread on Roblox" ([book: await][b-await]).
- `Future.all`, `race`, `any`, `delay` ([book: Future][b-future]). An error in a Future no one awaits is lost: "nothing prints it" ([book: Future][b-future]).
- `after 3 do ... end` runs a block later through `task.delay`; `after 3 where alive do` reads its condition when the timer fires ([book: after][b-after]).
- **Parallel Luau:** `parallel do ... end` emits `task.desynchronize()` on its first line and `task.synchronize()` on its `end` line. Inside it the compiler refuses writes to Instances it can see, `Instance.new`, `Destroy`, `await`, and a `return` or `break` that leaves the block. "This check is a guard rail, not a proof. It reads this file and no further." ([book: parallel][b-parallel]) A script named `x.server.actor.aly` builds as an Actor ([book: actor][b-actor]), and `message Step(dt: number)` declares a typed channel between actors, with an optional `reply(...)` ([book: message][b-message]).
- A typed `Signal`, with the shape of `RBXScriptSignal` ([book: Signal][b-signal]).

### 15. Lifetime and cleanup

- `delete x` cleans up whatever `x` is: an Instance is destroyed, a connection disconnected, a thread cancelled, a function called, and a table's own `Destroy` or `Disconnect` run ([book: delete][b-delete]).
- `destroy x after n` waits first, through `Debris:AddItem` for an Instance ([book: destroy][b-destroy]).
- `Scope`, a cleanup bag: `scope:add(...)` takes anything `delete` takes, and `delete scope` runs them newest first ([book: Scope][b-scope]).
- The `Drop` trait writes `Destroy`, which `delete` calls ([book: trait][b-trait]).

### 16. Features and how a game is put together

- **Server and client by file name:** `.server.aly` and `.client.aly` decide what the file is, and which half of a `remote` it sees ([book: global][b-global]).
- **`@cfg(server)`** and the other conditions (`client`, `studio`, `edit`, `running`, `test`) are read at run time: "Each condition is a read of RunService when the code runs", and "no form is removed at build time". A function with no value returns at once on the wrong side; one that owes a value raises there ([book: @cfg][b-cfg]; the emit is in [golden cfg.luau][g-cfg]).
- **Where code lands in the place:** Alloy writes a Rojo project file from `[project]` and `[mount]` in `alloy.toml` ([book: config][b-config]); `alloy init` for a game lays out `src/client`, `src/server` and `src/shared` ([book: init][b-init]).
- **Attributes as run-time metadata:** `attribute icon(asset: string) on struct` declares one, and `Attributes.get(Sword, icon)` reads it at run time ([book: Attributes][b-attributes]). The book's examples of contracts (area 12) are a `service` attribute that requires a `Start` method and a `provider` that requires the `Init` and `Start` lifecycle methods it lists ([book: requires][b-requires], [book: each][b-each]).

### 17. The Roblox API

- `new Vector3(0, 10, 0)` and `new Instance("Part") { Position = origin }` emit `Vector3.new(...)`; the `prefer_new` lint reports the `.new` form ([book: new][b-new], [style][style]).
- `a->b` is `a:FindFirstChild("b")`, nil when either is missing ([book: ->][b-arrow]); `a=>b` is `a:WaitForChild("b")`, given a timeout by `[emit] wait_timeout`, which `alloy init` sets to five seconds, so that `=>` may return nil ([book: =>][b-wait], [book: config][b-config]).
- `Player.Character` types as `R15Character?` or `R6Character?`, each body part optional, by `[roblox] rig` ([book: R15Character][b-r15]).
- A `roblox` lint group of five: `deprecated_global`, `manual_child_lookup`, `deprecated_method`, `instance_new_parent` and `deprecated_body_mover` ([lints][l-start]). A `perf` lint, `service_in_loop`, reports `game:GetService` inside a loop.
- `Signal` has snake_case twins of its methods, `connect` beside `Connect` ([book: Signal][b-signal]). Roblox's own names are otherwise kept as Roblox writes them in every example read.

### 18. Using existing Luau code

- Every Luau file is an Alloy file ([README][readme]). A plain `.luau` beside the sources is copied to the output as it is ([book: build][b-build]), and a plain Luau module imports as the value it returns ([book: import][b-import]).
- `--@alloy-nocheck` silences every diagnostic in a generated or vendored file ([book: directives][b-directives]).

### 19. Networking

- `remote Damage(@u16 amount: number, crit: boolean) from client` declares a typed remote; `remote function Name(...): R` one that answers; `from` names the side that starts the exchange ([book: remote][b-remote]). A server handler gets the sender first, typed `Player` ([book: remote][b-remote]).
- **The wire:** the compiler reads a layout from the parameter types and "picks the encoding that sends fewer bytes": one `buffer` when a parameter packs smaller there, otherwise Roblox's own table encoding; `@wire(buffer)` and `@wire(table)` choose. Numbers take their width attribute or 64 bits; a value that doesn't fit raises at the fire. Structs, records and arrays pack field by field; Instances and datatypes travel beside the buffer ([book: wire][b-wire], [book: @wire][b-wire-attr]).
- **The receiver checks every packet** "against its type and width, an Instance against its class, a datatype against its `typeof`, and every length against the bytes the packet holds", and drops one that doesn't fit ([book: wire][b-wire]).
- A parameter typed as a function, thread, Future or Signal is a compile error, with "a remote carries only data" ([book: wire][b-wire]).
- `@ratelimit(count, seconds)`, a per-player token bucket counted before the packet is read; `@validate(fn)`, a server predicate before the handler; `@timeout` on a remote function; `@unreliable`, with a report when a payload can pass Roblox's 900 bytes ([book: @ratelimit][b-ratelimit], [book: @validate][b-validate], [book: @timeout][b-timeout], [book: @unreliable][b-unreliable], [book: wire][b-wire]).
- **Batching is documented and not built.** `@immediate` says a fire "goes out at once instead of joining the per-frame batch" ([book: @immediate][b-immediate]), while the runtime says: "This is the plain transport; the buffered, batched one replaces it later behind the same surface" ([runtime, lines 3355 to 3357][rt-batch]).
- The emit: one `__alloy.remote({ name = ..., wire = { ... } })` call per declaration ([golden wire.luau][g-wire]).

### 20. Saving data

- `@derive(Serialize, Deserialize)` writes `to_table` and `from_table`. Nested structs, arrays and maps of them go through their own methods. A payload enum gets its metatable back on load. An enum field takes a variant only, so "an old save's `"Uncommon"` never reads as another rarity". A missing key keeps the field's default, "so an older save loads" ([book: Serialize][b-serialize], [book: Deserialize][b-deserialize]).
- Field options after serde: `@rename`, `@skip`, `@alias` (a second key for one field), `@rename_all("camelCase")` and `@deny_unknown_fields` ([book: @rename][b-rename], [book: @skip][b-skip], [book: @alias][b-alias], [book: @rename_all][b-rename-all], [book: @deny_unknown_fields][b-deny]).
- DataStore work is shown as an `async function` that answers with a `Result` ([book: results and futures][b-resfut]). A DataStore wrapper of its own: not found.

### 21. Interface code

- `.alx` files hold markup "the way JSX sits in TypeScript", lowered to calls on a factory the project names: React's `createElement` by default, or a table form for Vide or Fusion ([book: markup][b-markup]). An attribute's value is type-checked against the property it sets ([book: markup][b-markup]).
- A `.alx` that starts with `<script>` is a component file, "after Svelte" (commit [`7a90557`][c-script], 0.1.7).
- The `static_conditional_child` lint flags a conditional child built once ([book: markup][b-markup]).

### 22. Many entities on a fixed step

- No construct for a fixed step, entities or systems was found. What bears on it: `BitSet` for dense ids ([book: BitSet][b-bitset]); `parallel` blocks and actors (area 14); Luau's `@native` passed through (area 6); and the cost notes on structs (area 10).
- The emit keeps the source's lines ([README][readme]). Code that can never run is kept, not removed: a statement after a `break` stays in the output with the `break` fenced in `do ... end` ([golden dead_code.luau][g-dead]). The old record 0168 read "No IR, no inlining, no constant folding, no dead-code removal" from the source at 0.1.5; the rest of that was not re-checked in 0.1.9.

### 23. Testing

- `@test` marks a test beside the code; the ship output blanks it line for line, and `alloy test` writes a lest spec that holds the tests and only the top-level code they reach ([book: @test][b-test], [book: test][b-test-topic]). `@test namespace` makes each public function a test.
- `$expect(hp):toBe(100)`, with jest's matcher names; `$assert_eq` names both source texts and both values ([book: $expect][b-expect], [book: $assert_eq][b-assert-eq]).
- An `async` test is awaited; with `shim = true` a `task.wait` parks its thread and the spec steps parked threads until the Future settles ([book: test][b-test-topic]).
- `--@alloy-expect-error` keeps a line that must hold an error, and reports when the line comes clean ([book: expect-error][b-expect-error]).

### 24. Tooling

- **One binary:** `alloy build` (`-W` watches), `check`, `flux` (compile, luau-lsp type check and every lint), `lint`, `fmt`, `test`, `doc`, `mcp`, `migrate`, `self`, `init` ([README][readme], [llms.txt][llms]).
- **75 lints in eight groups**, counted from the lint table: style 22, correctness 18, suspicious 12, pedantic 8, complexity 6, roblox 5, perf 3, naming 1 ([lints][l-start]). "A lint whose rewrite keeps the program the same carries it, and `--fix` applies those" ([book: lint][b-lint]). `@allow(name)` quiets one over a declaration, and reads rustc's and Clippy's names for the lints Alloy shares, `unused_variables` and `dead_code` among them ([book: @allow][b-allow]).
- **The language server** is "a proxy over luau-lsp" ([README][readme]), with a VS Code extension ([README][readme]).
- **For coding agents:** `alloy mcp` serves the docs over MCP, and `alloy init` can write an `AGENTS.md` or `CLAUDE.md` that holds the style rules "word for word" ([book: init][b-init]).
- **Configuration:** `alloy.toml`, checked against a JSON schema, or a `.config.aly` module that runs on load ([book: config][b-config]). Three style presets, `anneal`, `temper` and `forge` ([book: init][b-init]).
- **Ingots**, extensions that run as their own executables, may transform the source, edit the output, lint, format, and answer hovers, completions, code actions, colors and tokens ([book: ingots][b-ingots]); ingot macros came in 0.1.7 ([`7a90557`][c-script]) and the tokens hook in 0.1.8 ([`c153afd`][c-tokens]).
- A build rewrites only files that changed, "so a Rojo sync stays quiet" ([book: build][b-build]).
- A browser playground runs the compiler as WebAssembly (the website's `public/play/alloy_web_bg.wasm`); not opened here.

## Where Alloy differs from an answer agreed here

Only areas 1 and 2 have answers so far. Agreed means agreed or a confirmed working answer; the sketch says which. Nothing here reopens an answer: it records where Alloy's form is different, for the thread that next touches the case.

| Anvil's answer | Alloy | Alloy's source |
|---|---|---|
| Model A: keywords close blocks, statements run free ([00-written](../sketch/00-written/README.md)) | The same: Luau's blocks with `end` | [golden 05][g-enums-src] |
| Anvil's own names are snake_case; types PascalCase, constants SCREAMING_CASE ([00-written](../sketch/00-written/README.md#casing)) | The same defaults, though a `const` may also be snake_case | [book: naming][b-naming] |
| 23 G: a miscased declaration is refused with the fix in the message, Roblox's names are not checked, and a field that must match an outside key names the key as text (working answer) | A lint that warns by default, with an automatic rename; a local bound to `require` or `GetService` takes its module's case; `@rename` gives a serialized field its outside key | [book: naming][b-naming], [book: @rename][b-rename] |
| 6 A: reserved words are reserved everywhere; 7 A: no escape ([questions](../sketch/00-written/questions.md)) | Almost every word is reserved only where it starts its form, because Alloy must read every Luau file | [book: remote][b-remote], [RFC: Luau parity][rfc-parity] |
| 9 A: Luau's words Anvil does not use, such as `until` and `local`, are allowed as names and respelled in the output | Luau's words stay reserved, as in Luau, since an Alloy file is Luau with more | [README][readme] |
| 10 D: `--` comments, and `--` straight after code on its left is refused | Luau's comments: `health--damage` is `health` and a comment | [README][readme] (every Luau file is Alloy) |
| 11 A: line comments only | Luau's `--[[ ]]` block comments stay | [README][readme] |
| 12 A: `---` doc comments | The same | commit [`a347dd9`][c-docs] |
| 13 A: a comment never changes what a tool does | `--@alloy-` comments steer the diagnostics, and Luau's `--!strict` sets the checker's mode | [book: directives][b-directives] |
| 4: a line that is only a value is refused; 5: a block's value follows `give` (working answers) | A `match` arm's value, an `async do` body's and a `try do` body's is the last line | [book: match][b-match], [book: async][b-async], [book: try][b-try] |
| 15 D, 16 A: no `;` (working answers) | Luau's optional `;`; enum members and chained bindings separate with `;` | [book: where][b-where], [golden 05][g-enums-src] |
| 17 C, 18 A: guards and functions on one line, any other one-line block refused (working answers) | Luau's rule: any block may be typed on one line, as `if p.AccountAge < 7 then print("new player") end` in a golden test. The formatter's `collapse_simple_statement` defaults to `"never"` | [golden 05][g-enums-src], [book: fmt][b-fmt] |
| 19: an `if` that gives a value always closes with `end` (working answer) | Luau's `if c then a else b` with no `end`, and a ternary `c ? a : b` | [book: ?][b-ternary] |
| 20 A: every call has parentheses | Luau's `f "text"` and `f { }` still read; the formatter adds parentheses by default; `import "./m"` is written without | [book: fmt][b-fmt], [book: import][b-import] |
| Set 1: `let`, `let mut`, `const` ([01-values](../sketch/01-values/README.md)) | `local` and `const`; a never-reassigned `local` is rewritten to `const` | [book: const][b-const], [book: fmt][b-fmt] |
| Set 1 cases 6 and 7: `let (x, y) = (3, 4)`, always parentheses | Luau's `local x, y = 3, 4`, and arrays destructured `local [a, b] = xs` | [book: local][b-local] |
| Set 1 case 9: a block gives its value with `give` | The book shows a block that gives a value only as an `async do` body, a `try do` body and a `match` arm, each giving its last line | [book: async][b-async], [book: try][b-try], [book: match][b-match] |

## What Alloy's own record says it got wrong

From its RFCs and its history, in its own words. Each is what Alloy found, not a finding about Anvil.

1. **`global` removed.** "In one week the feature drew seven" bugs, and "Every feature that reads names across files paid a tax for globals" ([RFC: globals removal][rfc-globals]).
2. **Reserved words broke the superset.** `local remote = ...` reported "`remote` is a reserved word", and `[[` opened a nested array instead of a long string; both "turned away the files a Luau user tries first" ([RFC: Luau parity][rfc-parity]).
3. **Four forms compiled to something the author did not mean, three with no report:** `case MAX` bound a new name, `2 in { 5, 6 }` searched keys, `case _` was reported as not exhaustive, and `case n and n > 5` read as one condition. The guard became `where` ([RFC: Luau parity][rfc-parity]); `and` still reads, and the `match_guard_and` lint rewrites it ([book: match][b-match]).
4. **The std went from ambient to imported**, because "A reader cannot tell where a name comes from" ([RFC: std imports][rfc-std]).
5. **A top-level `function` became a local of its file** (commit [`f1c0931`][c-toplocal]).
6. **Wrong output found late and in bulk:** "stop shipping wrong Luau from a clean build" (commit [`f91d66e`][c-wrong]); seven daily bug hunts, each building "a small game from a fresh `alloy init` project", fixed "about 150 issues", under a heading "Silent bugs fixed (wrong output, no report)" (commit [`7b2759b`][c-hunts]).
7. **Docs ahead of code:** remote batching (area 19), `throw` (area 9) and `class` (area 10).
8. **Its RFC process is written and not followed:** the README asks that "Every open RFC stays open for at least two weeks" with a shepherd ([RFC README][rfc-readme]); the commits that add the eleven RFC files carry no pull request number, while two later edits came through pull requests, #6 and #7 (the RFC repository's git log). Read from history, not stated by Alloy.

## Since the old project's record (Alloy 0.1.5, 2026-11-03)

[reference/research/0168-game-scripting-languages.md](../reference/research/0168-game-scripting-languages.md) read Alloy 0.1.5 for the old project. It was read after this pass, as a check on what was missed, and its findings agree with this file where both speak. What has changed since it was written:

- Four releases: 0.1.6 (2026-11-04, release commit, no tag), 0.1.7 (2026-11-05), 0.1.8 (2026-11-07), 0.1.9 (2026-11-10), from the tags. New in them: doc comments kept in place, `<script>` component files, ingot macros, the ingot tokens hook, and fixes ([`a347dd9`][c-docs], [`7a90557`][c-script], [`c153afd`][c-tokens], [`1770cbb`][c-issues]).
- 0168 found "0 issues ever". Commit [`1770cbb`][c-issues] (2026-11-10) closes issues #80 and #83, so issues now exist.
- 0168 counted one contributor, with 869 of 902 commits. At `v0.1.9` the history holds 911: `savruun` 869 and `andrew` 41, whose commits share one GitHub noreply address and so read as one person, and the first commit under another name (`b8f338c`, 2026-11-10, a fix for mounting a single file).
- The website still shows 0.1.3, which 0168 did not note.
- Still true at 0.1.9: batching is not built, `class` does not compile, `throw` is not built.

0168 also compared Alloy with the old project's design (its records D1 to D43 and anvilc's output). Those comparisons are to decisions this project does not carry, so they are not repeated here.

## Not confirmed

- **The compiler was not run.** Building it was refused in this session, as running downloaded code. So no emit here comes from a run, and no claim of speed (BitSet's "about 2x") was checked.
- **The size of the project** is a rough count: at `v0.1.9`, 250,669 lines in `.rs` files under `crates/` and 2,748 `#[test]` markers, counted with `wc` and `grep`. 0168 gave "about 249k lines of Rust and 2,734 tests" at 0.1.5, counted another way.
- **Reception**: stars, forks, downloads, DevForum or Discord threads. GitHub's API and search were not open to this session for other repositories, and no search was run.
- **Not read:** the [examples](https://github.com/alloy-luau/examples) and [extensions](https://github.com/alloy-luau/extensions) repositories, the playground, and most of the language server's source.
- **How well the features work in a real game**: nothing here tested that. Alloy's own bug hunts (history item 6) are the only evidence of it found.

[readme]: https://github.com/alloy-luau/alloy/blob/v0.1.9/README.md
[llms]: https://alloy-luau.github.io/llms.txt
[intro]: https://github.com/alloy-luau/alloy-luau.github.io/blob/4384b408379ef8fe65b96ae54d60bb247abc2752/components/DocsProse.tsx#L19-L25
[lib]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/lib.rs#L1-L6
[lib-shapes]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/lib.rs#L36-L39
[style]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/style.md
[rt-batch]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/std/alloy.luau#L3354-L3357
[g-enums]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/tests/cases/05_enums_match.luau
[g-enums-src]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/tests/cases/05_enums_match.aly
[g-safe]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/tests/cases/safe_access.luau
[g-cfg]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/tests/cases/cfg.luau
[g-wire]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/tests/cases/wire.luau
[g-dead]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/tests/cases/dead_code.luau
[l-start]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/lint/mod.rs#L369
[l-optional]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/lint/mod.rs#L372
[l-dropped]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/lint/mod.rs#L386
[l-identity]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/lint/mod.rs#L484
[c-docs]: https://github.com/alloy-luau/alloy/commit/a347dd9
[c-script]: https://github.com/alloy-luau/alloy/commit/7a90557
[c-tokens]: https://github.com/alloy-luau/alloy/commit/c153afd
[c-issues]: https://github.com/alloy-luau/alloy/commit/1770cbb
[c-toplocal]: https://github.com/alloy-luau/alloy/commit/f1c0931
[c-wrong]: https://github.com/alloy-luau/alloy/commit/f91d66e
[c-hunts]: https://github.com/alloy-luau/alloy/commit/7b2759b
[rfc-readme]: https://github.com/alloy-luau/rfcs/blob/b865799fb81d61658c2011b103ffe78279ae5512/README.md
[rfc-parity]: https://github.com/alloy-luau/rfcs/blob/b865799fb81d61658c2011b103ffe78279ae5512/docs/syntax-luau-parity.md
[rfc-globals]: https://github.com/alloy-luau/rfcs/blob/b865799fb81d61658c2011b103ffe78279ae5512/docs/globals-removal.md
[rfc-std]: https://github.com/alloy-luau/rfcs/blob/b865799fb81d61658c2011b103ffe78279ae5512/docs/config-std-imports.md
[rfc-errors]: https://github.com/alloy-luau/rfcs/blob/b865799fb81d61658c2011b103ffe78279ae5512/docs/std-errors-and-exceptions.md
[b-actor]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L247
[b-after]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L222
[b-alias]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L363
[b-allow]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L379
[b-array]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L485
[b-array-lit]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L56
[b-arrow]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L48
[b-as]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L154
[b-assert-eq]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L292
[b-async]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L190
[b-attributes]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L558
[b-await]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L194
[b-bang]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L68
[b-bitset]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L481
[b-bor]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L84
[b-bound]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L64
[b-build]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L602
[b-cfg]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L359
[b-class]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L463
[b-clone]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L338
[b-coalesce]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L28
[b-coalesce-assign]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L20
[b-colon]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L16
[b-config]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L606
[b-const]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L186
[b-data]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L675
[b-dbg]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L276
[b-declare]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L467
[b-default]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L342
[b-delete]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L214
[b-deny]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L371
[b-derive]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L355
[b-deserialize]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L350
[b-destroy]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L218
[b-directives]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L627
[b-each]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L141
[b-enum]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L129
[b-err]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L506
[b-exhaustive]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L574
[b-expect]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L296
[b-expect-error]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L639
[b-export]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L166
[b-flux]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L586
[b-fmt]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L594
[b-for]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L178
[b-future]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L497
[b-global]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L170
[b-heap]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L522
[b-immediate]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L419
[b-impl]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L113
[b-import]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L162
[b-in]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L80
[b-ingots]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L667
[b-init]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L619
[b-interface]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L121
[b-is]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L76
[b-iter]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L530
[b-lint]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L582
[b-local]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L182
[b-macro]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L202
[b-map-lit]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L309
[b-markup]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L659
[b-match]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L133
[b-matches]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L313
[b-message]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L239
[b-namespace]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L206
[b-naming]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L651
[b-native]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L383
[b-neg]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L24
[b-new]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L210
[b-parallel]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L235
[b-partial]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L546
[b-private]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L259
[b-queue]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L518
[b-r15]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L510
[b-ratelimit]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L423
[b-read]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L267
[b-readarray]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L489
[b-readonly]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L550
[b-remote]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L231
[b-rename]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L403
[b-rename-all]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L367
[b-requires]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L137
[b-resfut]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L570
[b-result]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L501
[b-safe]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L32
[b-satisfies]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L255
[b-scope]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L526
[b-sealed]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L562
[b-serialize]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L346
[b-set-lit]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L305
[b-signal]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L538
[b-skip]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L407
[b-spread]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L72
[b-std]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L610
[b-strict]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L566
[b-struct]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L109
[b-structs-tables]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L614
[b-symbol]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L534
[b-ternary]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L12
[b-test]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L411
[b-test-topic]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L590
[b-timeout]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L427
[b-trait]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L117
[b-traits]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L542
[b-try]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L198
[b-type]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L125
[b-typeargs]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L60
[b-u8]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L435
[b-unreliable]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L415
[b-validate]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L431
[b-wait]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L52
[b-where]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L251
[b-wire]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L578
[b-wire-attr]: https://github.com/alloy-luau/alloy/blob/v0.1.9/crates/alloy/src/docs/table.rs#L375
