# Types and checks: every library in the collection for pains 1, 2, 3, 10 and 11

Read on 2026-12-14. Pain 1: "A `nil` you didn't expect breaks the game at run time." Pain 2: "A typo in a field or variable name reads `nil` with no error, or makes a new global." Pain 3: "Types are optional and checked only in Studio, never in the running game. Luau's two type checkers disagree on many programs." Pain 10: "Generic code is awkward, such as `f<<T>>()`." Pain 11: "A client can send a remote anything, and every handler checks it by hand."

The census ([census.md](census.md)) puts 10 projects under pain 1, 1 under pain 2, 23 under pain 3 and 4 under pain 10. Pain 11 has 38: the 16 that check values are here, and the 22 networking libraries (Blink, Zap, ByteNet and the rest) are read with remotes and serializers, pains 12, 13 and 16. Some projects sit under two pains, so this is 35 projects. All are here: 15 type checkers, 9 helpers for missing values and 2 type-level libraries were run, and the other 9 are read with why they were not.

The answer first:

- **Of 15 runtime type checkers, none refuses all nine wrong payloads.** Each met the same remote payload, `{ id: number, name: string, items: { { kind: string, count: number } }, pos: Vector3 }`, and nine wrong copies of it, in 17 forms (t and tf have two each). Six forms refuse 8 of 9, as many as the check written by hand: t, t's `strictInterface`, t's fork in KashTheKing's library, typed, z and valibot. Of the 17, 9 let a list with a hole through, 8 a `NaN` id, 16 an infinite id, and 2 a left-out field: tf's `Matches` and roblox-schema. Typer checks no fields at all.
- **Only typed refuses an infinite number.** Rivet's own remote check already does: an `int` is checked with `id // 1 == id and id * 0 == 0`, which refuses `NaN` and both infinities.
- **On Roblox, a check written out costs 0.39 µs on this payload; the libraries cost 0.94 to 42 µs.** z 0.94, boba 1.2, t 1.5, valibot 6.0, typed 11.5, roblox-schema 14, rotype 29, class-validator 42. Guard, whose pieces the game puts together by hand, 0.83. roblox-schema and tf's `Matches` walk the value's keys instead of the type's fields, so a field the value lacks is never looked at.
- **A helper for a missing value costs 3 to 10 times `x or 0` on Roblox.** `counts[name] or 0` takes 0.024 µs; StrictMap 0.08, fp-source's Option 0.10, the Option types of RbxUtil, util.luau, rust-classes and oxalate 0.21 to 0.24. They make a new table for each value they wrap. Rivet's `counts[name] ?? 0` is written as `counts[name] or 0`.
- **A stop for a missing value names the line that asked in 2 of 8.** The check by hand and util.luau's `expect` name the caller's line; RbxUtil, rust-classes, oxalate, fp-source, StrictMap and Must name a line inside the library. Rivet's `counts[name]!` names the Rivet line that asked.
- **Luau's two solvers disagree on 218 of 713 strict files.** luau-lsp 1.71.0 with Roblox's types checked 2,240 real files with the old solver and with the new one. In 131 strict files only the old one reports an error on some line; in 136 only the new one does. The new one took 1.8 times as long.
- **Type functions work in the new solver only, and a big one gives up.** The old solver reads none of typeforge's type functions (`Unknown type 'typeforge.Partial'`). With the new one, `make("Part")` typed through ClassNameTypePairs' 1,800 classes says `Code is too complex to typecheck!` beside the right answer. `none<<string>>()` works in both.

How it was measured. Each runtime library runs from its own code at the version read, bundled with the job into one Luau file ([bench/README.md](bench/README.md)), off Roblox and as a Luau execution task on the test place. Nothing is saved there. Times are medians of 9 runs, per call. Off Roblox `typeof` is a Luau function in the stand-in, so only the Roblox column says what a game pays. Every verdict was the same off Roblox and on it. The checkers' Roblox times were run again on 2026-12-14, after the bench stopped slowing every `type` and `typeof` call on Roblox too ([bench/README.md](bench/README.md#type-and-typeof-on-roblox)): the check by hand went from 0.72 to 0.39 µs, and z, boba and tf's `Matches`, which lean on `typeof`, from 1.29, 1.45 and 1.79 to 0.94, 1.19 and 1.13. The rest came out up to 1.6 times slower, as every bench did on Roblox's servers that afternoon; of them only Issa and tf's `Cast`, 0.08 µs apart before, changed places. The missing-value helpers did not move against each other, so their times stand.

## Runtime type checkers (pains 3 and 11)

The job is the payload a client sends with a remote, checked before the server uses it ([bench/validators.luau](bench/validators.luau), [bench/validators.out](bench/validators.out)). Each wrong payload changes one thing in a fresh copy of the valid one. A check that throws counts as refusing. "An extra field" (`admin = true`) is shown but not counted, since leaving it in is a fair design. Speed is the valid payload, and one with a string `count` in the third item, on Roblox.

| Checker | Refused, of 9 | Let through | Extra field | Valid, µs | Wrong count, µs |
|---|---|---|---|---|---|
| By hand (the bar) | 8 | infinite id | kept | 0.39 | 0.44 |
| t 3.2.1 (osyrisrblx) | 8 | infinite id | kept | 1.49 | 2.16 |
| t, `strictInterface` | 8 | infinite id | refused | 1.83 | 2.44 |
| t (KashTheKing's fork) | 8 | infinite id | kept | 1.59 | 2.12 |
| typed | 8 | hole | kept | 11.54 | 14.07 |
| z (@rbxts) | 8 | infinite id | kept | 0.94 | 1.51 |
| valibot (@rbxts) | 8 | infinite id | kept | 5.96 | 8.92 |
| tf, `Cast` | 7 | infinite id, hole | kept | 4.79 | 4.29 |
| Guard (red-blox) | 7 | infinite id, map | kept | 0.83 | 11.86 |
| ty (@rbxts), with a list check by hand | 7 | NaN, infinite id | kept | 13.19 | 16.57 |
| class-validator (@rbxts) | 7 | NaN, infinite id | refused | 42.39 | 44.76 |
| Issa | 6 | NaN, infinite id, hole | kept | 4.28 | 9.79 |
| boba | 6 | NaN, infinite id, hole | kept | 1.19 | 8.56 |
| tf, `Matches` | 6 | **field left out**, infinite id, hole | refused | 1.13 | 0.90 |
| ty (LibOpen) | 6 | NaN, infinite id, hole | kept | 5.16 | 4.58 |
| rotype (@rbxts) | 5 | NaN, infinite id, hole, map | kept | 28.73 | 30.92 |
| roblox-schema | 4 | **field left out**, NaN, infinite id, hole, map | kept | 13.96 | 20.06 |
| Typer | 1 | all but "not a table" | kept | 0.18 | 0.23 |

The nine: not a table; `name` a number; `name` left out; `id` `NaN`; `id` infinite; `items[3].count` a string; `items` with a hole at 2; `items` a map; `pos` a table with X, Y and Z.

Why some let a field through. roblox-schema's object check walks the value's keys and checks each against the schema, so a key the value lacks is never looked at ([package/src/core/object.ts#L22](https://github.com/tomotdev/roblox-schema/blob/bcf19397b2a255111ba0b92fb06251003795183d/package/src/core/object.ts#L22)). tf's `Struct` does the same in `Matches` but walks the struct in `Cast` ([src/Functions/Tables/Struct.luau#L21](https://github.com/team-fireworks/tf/blob/2262c164f87674a1ca68b6e5e27abd6697cd3255/src/Functions/Tables/Struct.luau#L21), [#L38](https://github.com/team-fireworks/tf/blob/2262c164f87674a1ca68b6e5e27abd6697cd3255/src/Functions/Tables/Struct.luau#L38)), so the two disagree: `Matches` passes a left-out field and refuses an extra one even with `exhaustive = false`. Guard's list check runs `for i = 1, table.maxn(Value)`, and a map has no number keys, so it passes as an empty list ([libs/Guard/Guard.luau#L119](https://github.com/red-blox/Util/blob/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Guard/Guard.luau#L119)). Typer checks only what `typeof` says of each value, so it cannot describe a table's fields. Its `TupleAssertion("table")` was the closest form ([Typer/init.luau#L133](https://github.com/MiaGobble/Typer/blob/2a4c7fa3fb02e3856ea09b3be2e75f9a2ff126b3/Typer/init.luau#L133)).

What each says for the string `count`, on Roblox:

| Checker | Message |
|---|---|
| t, its fork, z | `[interface] bad value for items: [array] bad value for key 3: [interface] bad value for count: number expected, got string` |
| Issa | `{ items = { [3] = { count = "2" ^^^ expected number, got string } } }` |
| typed | `index: items; at index 3: value; index: count: invalid_type - expected number, got string.` |
| ty (@rbxts) | `Expected 'number', got: "2" (AnonymousObject.items[3].count)` |
| roblox-schema | `invalid_type at items.3.count: expected number, received string` |
| valibot | `Invalid type: Expected number but received "2"` (no path) |
| rotype | `Expected number, got string` (no path) |
| class-validator | `items: nested validation failed` |
| tf, ty (LibOpen) | `Type is not {id: number, items: {{count: number, kind: string}}, ...} ...because of the value at key items: ...` |
| boba | the whole type, then `> value at key "items" ...` |
| Guard | `assertion failed!` |
| tf `Matches` | `false`, nothing else |

Speed runs at 2,000 calls a run. A wrong payload costs more where the library builds its message by throwing and catching (Guard 0.83 to 11.86 µs, boba 1.19 to 8.56, Issa 4.28 to 9.79).

### How each is written

| Checker | Form of the payload check | Kind |
|---|---|---|
| t | `t.interface({ id = t.number, items = t.array(t.interface({ ... })), pos = t.Vector3 })`, returns `ok, message` | Luau, Wally and npm |
| typed | `typed.table({ ... })`, `typed.array(...)`, `typed.is("Vector3")`; `parse` gives issues, `formatIssues` prints them | Luau |
| z | t's names and messages, the file marked `--!native` | npm, Luau source |
| valibot | `v.object({ id = v.number(), items = v.array(...) })`, `safeParse`; a Vector3 is a custom check | roblox-ts |
| boba | `Boba.Struct({ ... })`, `match`, `format`; Roblox types from `boba-roblox` | Luau |
| Issa | `Is.Interface({ id = Is.Number(), ... })`, `:Try(value)` | Luau |
| tf, ty (LibOpen) | `tf.Struct({ exhaustive = false }, { ... })`; `:Cast(x)` gives a Maybe, `:Matches(x)` a bool. tf is ty's code, its header says | Luau |
| Guard | `Guard.String(x)` throws; a struct is a function written by hand around such calls, and `Guard.Check(f)` turns its throw into `ok, message` | Luau |
| rotype | `Object({ ... })`, `Array(...)`, `parse` gives a Result | roblox-ts |
| ty (@rbxts) | `ty.object({ id = ty.number, ... })`, a function of the value; no list check, so the bench writes one by hand | roblox-ts |
| roblox-schema | `Schema:object({ ... })`, `safeParse`; zod-shaped | roblox-ts |
| class-validator | decorators on a class: `@IsNumber() id`, `@IsArray() @Nested(() => new Item()) items`; `parseInto(new Payload(), plain)` | roblox-ts with Flamework's Reflect |
| Typer | `Typer.TupleAssertion("table", "number")` on a function's values | Luau |

Each is a second description of a type the game already has. In Luau the type and the check are written twice; in roblox-ts too, except class-validator, where the class is both. Rivet's `server remote fn` writes the check from the remote's own types.

### Not run, and why

| Project | What it is | Why not run |
|---|---|---|
| @rbxts/attributes-validate 1.3.0 | checks an Instance's attributes against type names, through t 2 | a different job: no payload ([npm README](https://www.npmjs.com/package/@rbxts/attributes-validate)) |
| @rbxts/database 1.0.2 | a data store SDK on ProfileStore, each key checked with t: `createSchemaPair(t.number, 0)` | its checks are t's, run above; saving is pain 21 |
| @rbxts/reflector 1.0.0 | metadata on classes and methods ("Metadata Reflection API") | checks nothing |
| @rbxts/table-authenticator 1.0.2 | puts each default back where a value has the wrong type | its README: "this dosen't support arrays", so `items` cannot be checked |
| RegistryFactory | loads ModuleScripts into a typed registry | the check is a function the game writes, called once per module |
| Praxis | Mia Gobble's collection | carries Typer (`src/Packages/Typer`), run above; its `Optional` is `pcall(require)` |
| roblox-ts-reflection, reflection and runtime | types at run time, written by a TypeScript transformer | needs `rbxts-transformer-reflection` in the build; the runtime alone has no types to read |

### Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are lines outside and inside test folders, in Luau or TypeScript; bug fixes are commits whose message says fix; npm downloads are the last month's.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [osyrisrblx/t](https://github.com/osyrisrblx/t) | 1,150 | 543 | MIT | 2025-03-11 | 0 | 19 | 31 of 249 | yes |  |
| [t (KashTheKing fork)](https://github.com/KashTheKing/library/tree/32376378c5/packages/src/t) (`packages/src/t`) | 1,816 | 0 | MIT | 2026-09-26 | 4 | 2 | 0 of 4 | none |  |
| [metatablesnow/Issa](https://github.com/metatablesnow/Issa) | 512 | 0 | MIT | 2026-04-13 | 21 | 1 | 2 of 21 | none |  |
| [wthrblx/boba](https://github.com/wthrblx/boba) | 1,364 | 0 | zlib | 2025-12-22 | 17 | 1 | 3 of 17 | none |  |
| [metamethods/typed](https://github.com/metamethods/typed) | 861 | 0 | MIT | 2026-11-17 | 156 | 3 | 21 of 154 | yes |  |
| [team-fireworks/tf](https://github.com/team-fireworks/tf) | 997 | 0 | MIT | 2025-05-08 | 0 | 1 | 0 of 1 | none | 32 |
| [Guard](https://github.com/red-blox/Util/tree/1722554b81/libs/Guard) (`libs/Guard`) | 240 | 0 | MIT (the folder's own) | 2024-07-25 | 0 | 3 | 2 of 8 | no |  |
| [MiaGobble/Typer](https://github.com/MiaGobble/Typer) | 127 | 0 | MIT | 2026-01-18 | 13 | 2 | 0 of 12 | none |  |
| [tomotdev/roblox-schema](https://github.com/tomotdev/roblox-schema) | 839 | 8 | MIT | 2026-11-08 | 7 | 1 | 0 of 7 | none | 87 |
| [@rbxts/z](https://www.npmjs.com/package/@rbxts/z) | npm only | | | 2024-08-21 (0.0.1) | | | | | 28 |
| [@rbxts/valibot](https://www.npmjs.com/package/@rbxts/valibot) | npm only | | | 2024-10-27 (0.1.0) | | | | | 178 |
| [@rbxts/rotype](https://www.npmjs.com/package/@rbxts/rotype) | npm only | | | 2025-08-11 (0.0.5) | | | | | 27 |
| [@rbxts/ty](https://www.npmjs.com/package/@rbxts/ty) | npm only | | | 2026-02-09 (1.0.1) | | | | | 36 |
| [@rbxts/libopen-ty](https://www.npmjs.com/package/@rbxts/libopen-ty) | npm only | | | 2025-03-04 (1.0.1) | | | | | 56 |
| [@rbxts/class-validator](https://www.npmjs.com/package/@rbxts/class-validator) | npm only | | | 2026-08-22 (1.0.1) | | | | | 91 |
| [@rbxts/attributes-validate](https://www.npmjs.com/package/@rbxts/attributes-validate) | npm only | | | 2022-04-06 (1.3.0) | | | | | 48 |
| [@rbxts/database](https://www.npmjs.com/package/@rbxts/database) | npm only | | | 2026-10-29 (1.0.2) | | | | | 82 |
| [@rbxts/reflector](https://www.npmjs.com/package/@rbxts/reflector) | npm only | | | 2023-07-13 (1.0.0) | | | | | 26 |
| [@rbxts/table-authenticator](https://www.npmjs.com/package/@rbxts/table-authenticator) | npm only | | | 2023-08-21 (1.0.2) | | | | | 57 |
| [PossiblePanda/RegistryFactory](https://github.com/PossiblePanda/RegistryFactory) | 257 | 0 | MIT | 2026-02-15 | 17 | 3 | 3 of 15 | none |  |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |
| [roblox-ts-reflection/reflection](https://github.com/roblox-ts-reflection/reflection) | 5 | 0 | MIT | 2025-01-01 | 0 | 3 | 0 of 8 | none | 51 |
| [roblox-ts-reflection/runtime](https://github.com/roblox-ts-reflection/runtime) | 646 | 0 | MIT | 2025-01-02 | 0 | 3 | 1 of 23 | none | 58 |

CI runs tests for t and typed only. t has the most hands (19 authors) and the longest history (249 commits), and nobody has changed it in the last year.

## Missing values (pains 1 and 2)

Two jobs on the same map of 101 counts ([bench/nils.luau](bench/nils.luau), [bench/nils.out](bench/nils.out)). "A count or 0" asks for 200 names, half of them missing, and a missing one is 0. "Must be there" asks for a name that is there, through a check that stops the game when it is not; then the same check meets the typo `swrod`. Every library gave the right sums. On Roblox, per name:

| Library | A count or 0, µs | Must be there, µs | The typo `swrod` | Its line |
|---|---|---|---|---|
| By hand: `counts[name] or 0`, `if count == nil then error(...)` | 0.024 | 0.024 | stops, our message | the caller's |
| StrictMap: `map:has(name)`, `map:mustGet(name)` | 0.079 | 0.051 | stops: `Attempt to index missing value for key: swrod` | the library's |
| Option (fp-source): `Option.unwrapOr(Option.fromNullable(x), 0)` | 0.095 | 0.194 | stops, our message | the library's |
| Maybe (LibOpen): `Maybe.Some(x)` or `Maybe.None(reason)` | 0.103 | none | | |
| DefaultMap: `DefaultMap.new(function() return 0 end)`, `map:get(name)` | 0.113 | none | | |
| Option (util.luau): `Option.from(x):unwrapOr(0)` | 0.214 | 0.376 | stops, our message | the caller's |
| Option (RbxUtil): `Option.Wrap(x):UnwrapOr(0)` | 0.223 | 0.299 | stops, our message | the library's |
| Option (rust-classes): `Option:wrap(x):unwrapOr(0)` | 0.226 | 0.283 | stops, our message | the library's |
| Option (oxalate): `wrap(x):unwrap_or(0)` | 0.239 | 0.288 | stops, our message | the library's |
| must (roblox-Must): `must(x, message)` | none | 0.092 | stops, our message | the library's |

What Rivet writes for the same two lines today (`rivet luau`, -O1):

```rivet
fn count_of(name: string) -> int {
    counts[name] ?? 0
}
fn must_count(name: string) -> int {
    counts[name]!
}
```

```lua
local function count_of(name)
	return counts[name] or 0
end
local function must_count(name)
	return counts[name] or error("`counts[name]` is nil")
end
```

So Rivet costs what the hand-written line costs, and its stop names the Rivet line through the line map.

What each does besides:

- **The four Option types** (RbxUtil, util.luau, rust-classes, oxalate) wrap each value in a new table with a metatable: RbxUtil's `Option._new` makes `{ ClassName, _v, _s }` ([modules/option/init.luau#L129-L135](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/option/init.luau#L129-L135)). That is the cost in the table. fp-source's Option is a plain table `{ type = "some", value }` read by free functions, half the cost. LibOpen's Maybe is the data shape alone, `{ some = true, value }`, with no way to take the value out or stop.
- **util.luau's `expect` stops with `error(message, 2)`** ([packages/option/lib.luau#L134-L136](https://github.com/lukadev-0/util.luau/blob/534e2fc7add2e7d7f7663857ff5ce4989bf47591/packages/option/lib.luau#L134-L136)), so the stop names the line that asked. RbxUtil's `Expect` uses `assert` inside the library ([#L257-L260](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/option/init.luau#L257-L260)), and so do the rest.
- **DefaultMap keeps every default it gives:** `get` of a missing key stores the default ([src/classes/default-map.ts#L23-L32](https://github.com/noahwillcrow/roblox-ts_default-map/blob/a0c74f88f1437ee229eb8e0fd807105b14f6b128/src/classes/default-map.ts#L23-L32)), so a map read with 100 missing names grows by 100. Its `has` always answers `true` ([#L34-L36](https://github.com/noahwillcrow/roblox-ts_default-map/blob/a0c74f88f1437ee229eb8e0fd807105b14f6b128/src/classes/default-map.ts#L34-L36)), and its own test expects that.
- **StrictMap is the only answer to pain 2 in the collection,** and only for map keys: `mustGet` stops on a key that isn't there. A misspelled field or variable has no library answer. In Luau, the new solver in strict mode reports an unknown field of a sealed table, and a misspelled global everywhere. Rivet stops both when it compiles: `no name \`coin\` here` with `did you mean \`coins\`?`, and `\`Kind\` has no field \`sise\`` (tests/cases/unknown-name.err, type-errors.err).
- **Praxis's `Optional`** is not about values: `Optional.Get(path)` requires a module and gives `nil` if that fails.

Reliability, read as above:

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [Option (RbxUtil)](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/option) (`modules/option`) | 385 | 294 | MIT | 2025-11-07 | 0 | 4 | 3 of 12 | yes |  |
| [Option (util.luau)](https://github.com/lukadev-0/util.luau/tree/534e2fc7ad/packages/option) (`packages/option`) | 321 | 406 | MIT | 2025-09-02 | 0 | 2 | 3 of 14 | yes |  |
| [Dionysusnu/rbxts-rust-classes](https://github.com/Dionysusnu/rbxts-rust-classes) | 1,607 | 668 | MPL-2.0 | 2024-09-19 | 0 | 3 | 42 of 232 | yes | 633 |
| [Axzurey/oxalate](https://github.com/Axzurey/oxalate) | 429 | 0 | None; package.json says ISC | 2025-04-25 | 0 | 1 | 0 of 4 | none | 61 |
| [@rbxts/fp-source](https://www.npmjs.com/package/@rbxts/fp-source) | npm only | | | 2026-09-07 (0.1.0) | | | | | 29 |
| [@rbxts/libopen-maybe](https://www.npmjs.com/package/@rbxts/libopen-maybe) | npm only | | | 2025-03-03 (1.0.0) | | | | | 45 |
| [noahwillcrow/roblox-ts_default-map](https://github.com/noahwillcrow/roblox-ts_default-map) | 44 | 164 | MIT | 2026-01-24 | 3 | 1 | 0 of 3 | none | 31 |
| [Bytebit-Org/roblox-StrictMap](https://github.com/Bytebit-Org/roblox-StrictMap) | 83 | 286 | MIT | 2022-04-05 | 0 | 1 | 1 of 10 | yes | 79 |
| [Bytebit-Org/roblox-Must](https://github.com/Bytebit-Org/roblox-Must) | 7 | 12 | MIT | 2022-04-05 | 0 | 1 | 1 of 12 | yes | 76 |

## Luau's two type checkers (pain 3)

Every file of corpus F that Luau 0.750 compiles (2,240 files from 148 licensed games and libraries, [tooling.md](tooling.md)) was checked with the old solver and with the new one, each file in its own mode ([bench/solvers.py](bench/solvers.py), [bench/solvers.out](bench/solvers.out)). A file is a disagreement when one solver reports a type error on a line where the other reports none. Two checkers: luau-lsp 1.71.0's `analyze` with Roblox's types, as an editor shows a game, and luau-analyze from Luau 0.750, which knows no Roblox type.

| Files | luau-lsp, Roblox types: differ | only old errs | only new errs | luau-analyze 0.750: differ |
|---|---|---|---|---|
| 713 `--!strict` | **218** | 131 | 136 | 221 |
| 27 `--!nonstrict` | 16 | 16 | 1 | 8 |
| 1,473 with no mode (nonstrict) | 846 | 841 | 14 | 140 |
| 27 `--!nocheck` | 1 | 1 | 0 | 0 |
| Time for all 2,240 files | old 4.5 s, new 7.9 s | | | old 1.0 s, new 2.3 s |

In strict files the two are wrong in both directions about equally. Without a mode, almost every difference is the old solver erring where the new one is silent: the new solver's nonstrict mode reports only code that will fail at run time (platform/luau.md, "Modes").

What only one of them says, most often, with luau-lsp:

| Only the old solver | Times | Only the new solver | Times |
|---|---|---|---|
| `Key '…' not found in external type '…'` | 995 | `Expected this to be …`, all its forms | 269 |
| `read keyword is illegal here` | 456 | `Value of type '…' could be nil` | 60 |
| `Key '…' not found in table '…'` | 293 | `Cannot add indexer to table '…'` | 43 |
| `Unknown type '…'` | 110 | `Type '…' does not have key '…'` | 25 |
| `Expected this to be …`, all its forms | 148 | `Table type '…' not compatible with type '…' because the former is missing field '…'` | 24 |

Two strict files, as examples. Chance's `derive` ([src/Functions/derive.luau#L10-L19](https://github.com/AlexeyLegasov63/Chance/blob/93b6c877c62a067a16b225b28fe3f96d37b53cef/src/Functions/derive.luau#L10-L19)) is refused by the old solver and passed by the new one:

```lua
local function derive<T>(derivable: Types.Derivable<T>?): T?
	if not derivable then
		return nil
	end
	local value = derivable
	if type(value) == "function" then
		value = (value :: Types.Derived<T>)()
	end
	return value -- old: Expected this to be 'T?', but got '(() -> T) | T'
end
```

Secure-Cast's benchmark is passed by the old solver and refused by the new one at `Format(Results[1])`: `Expected this to be 'number', but got 'unknown'` ([src/Utility/Benchmark.lua#L116](https://github.com/1Axen/Secure-Cast/blob/fe3c585d5803edc8b6374ecde88ec6b22d7780b5/src/Utility/Benchmark.lua#L116)). Code written for the new solver also breaks the old one: 456 lines with `read` properties and 59 with other new syntax.

## Generic code (pain 10)

Three files, each with planted mistakes marked `-- wrong`, checked with both solvers in both checkers ([bench/generics.sh](bench/generics.sh), [bench/generics/](bench/generics), [bench/generics.out](bench/generics.out)). An error on a marked line is a mistake caught; an error on another line is a false alarm.

```lua
-- instances.luau: ClassNameTypePairs gives Instance.new's class name its type
local function make<K>(className: K & keyof<Classes>): index<Classes, K>
	return Instance.new(className :: any) :: any
end
local part = make("Part")
part.Speed = 3 -- wrong
local count: number = make("Part") -- wrong
make("Prat") -- wrong

-- shapes.luau: typeforge's type functions
type Patch = typeforge.Partial<Save>
local badPatch: Patch = { coins = "three" } -- wrong
type NoName = typeforge.Omit<Save, "name">
local named: NoName = { coins = 1, name = "Ana" } -- wrong

-- calls.luau: Luau's own `f<<T>>()`
local names = none<<string>>()
table.insert(names, 5) -- wrong
local n: number? = first({ "a" }) -- wrong
```

| File | luau-lsp, old | luau-lsp, new | luau-analyze, old | luau-analyze, new |
|---|---|---|---|---|
| instances (3 wrong) | 0 caught, 1 false alarm | 3 caught, 1 false alarm | 0, 2 | 2, 2 |
| shapes (2 wrong) | 0, 2 | 1, 0 | 0, 2 | 1, 0 |
| calls (2 wrong) | 2, 0 | 2, 0 | 2, 0 | 2, 0 |

- The old solver knows neither `keyof` nor `index` nor any type function: its errors are `Unknown type 'keyof'` and `Unknown type 'typeforge.Partial'`, and it misses every planted mistake in the first two files.
- With the new solver, `make("Part")` over ClassNameTypePairs' table of every class says `Code is too complex to typecheck! Consider simplifying the code around this area` on the line that calls it, and still finds the mistakes. luau-lsp names the wrong property oddly: `Property Speed of type 'Part' is read-only`.
- The extra `name` after `Omit` passes: a Luau table type allows more fields than it names.
- `none<<string>>()` parses and checks in both solvers.
- typeforge's own 2,606-line file gives 83 errors under the old solver (`This syntax is not supported`) and 56 under the new one in Luau 0.750, which it was not written for: its rokit.toml pins luau-lsp 1.68.1.

The same mistakes in Rivet, which stops them when it compiles:

```rivet
let part = Part(Anchored: true)
part.Speed = 3                    // error: Part has no `Speed`
let n: number? = first(["a"])     // error: expected number?, and this is string?
```

Not run: **@rbxts/brand** 0.0.3 is TypeScript types, `Brand<number, "user">`, a number that a plain number cannot be passed for; its Luau is `identity` and `make(validator)`, which returns the value unchanged. **roblox-ts-reflection** needs its transformer (above).

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [typeforge-luau/typeforge](https://github.com/typeforge-luau/typeforge) | 1,584 | 929 | MIT | 2026-07-18 | 32 | 4 | 26 of 144 | yes |  |
| [Coffilhg/ClassNameTypePairs](https://github.com/Coffilhg/ClassNameTypePairs) | 7,673 | 0 | Unlicense | 2026-09-18 | 8 | 1 | 0 of 8 | none |  |
| [@rbxts/brand](https://www.npmjs.com/package/@rbxts/brand) | npm only | | | 2024-07-29 (0.0.3) | | | | | 45 |

## So

- **Remotes that carry structs and lists** (planned in language.md, "other values over remotes are planned") should check as the best here do, written out by the compiler: walk the declared fields, not the value's keys; refuse a list with a hole or a non-number key; keep refusing `NaN` and infinities, as Rivet's `int` and `number` checks do now. Seven libraries reach 8 of 9, none 9. The written-out check costs 0.72 µs on Roblox for this payload, and the nearest library is z at 1.29.
- **Extra fields** are refused by 3 of 18 (t's `strictInterface`, tf's `Matches`, class-validator). For a remote, refusing them is the safer default: a client has no reason to send a field the server doesn't read.
- **`??` and `!` stay as they are:** they cost what a hand-written `or` costs, a quarter to a tenth of any library, and `!` names the Rivet line. No Option type is needed for speed or for the message.
- **One checker, in the compiler.** Two Luau solvers disagree on 31% of strict files, so a check in Rivet must not depend on which one Studio runs. Rivet's output already tells Studio not to check it (PR 43).
- **Instance types come from the compiler's Roblox API, not a type-level lookup.** The type-level route makes the new solver give up on 1,800 classes; Rivet knows `Part` has no `Speed` from the API it reads (compiler/roblox).
