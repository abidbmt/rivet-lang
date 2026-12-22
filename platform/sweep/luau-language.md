# Sweep: Luau language and types

The one-time sweep from plan.md's "Keeping up", for Luau's language and type checker: every Luau release, every RFC file and RFC pull request, every post on luau.org/news and every Luau post on the DevForum, read on 2026-12-14 and each asked what Anvil can do with it. Luau's runtime, native code and speed are in [luau-runtime.md](luau-runtime.md), which lists every release too. Roblox's engine, its networking and data, and Studio and Open Cloud have their own files in this folder.

## What it found

Two tasks, written under "Start now" in the state file:

1. **Quiet Studio's checks on Anvil's output.** Studio checks every script in a place. Anvil's output gets one false type error and 73 lint warnings there. Details below.
2. **Thread cleanup.** `coroutine.finally` is live on Roblox. Checked on 2026-12-14 through Open Cloud: its callback runs with `"cancelled"` when `task.cancel` ends a thread, and with `"error"` when the thread errors. A thread that Anvil's `until owner` cancels can now run its own cleanup, so the planned `defer` (language.md) can work inside a thread. RFC: [function-coroutine-finally.md](https://github.com/luau-lang/rfcs/blob/master/docs/function-coroutine-finally.md), merged 2026-10-16; on by default from Luau 0.742 (2026-10-09). Its speed side is in luau-runtime.md.

Nothing in Luau's language history breaks Anvil:

- **New keywords.** Luau adds keywords as contextual words, so old names keep working. The open proposals for `import`, `try`/`catch`, `goto`, `match`, `enum` and labels could add more. A new case, `tests/cases/luau-soft-words`, uses those words as plain names in the Luau Anvil writes, so a release that makes one a full keyword fails the tests once they move to it. On 0.750, 18 such words (`type`, `export`, `const`, `class`, `typeof`, `continue`, `import`, `try`, `catch`, `match`, `goto`, `declare`, `extern`, `public`, `private`, `open`, `extends`, `self`) compile as plain names in 21 kinds of statement, with default flags and with every flag on (classes included).
- **Const functions by default** ([PR 277](https://github.com/luau-lang/rfcs/pull/277), open) would make a function statement's name final. Anvil never assigns to one again: checked over every case and example.
- **Number literals.** Anvil writes numbers in decimal. On 0.750, `100000000000000000000` and `18446744073709551616` read back exactly.
- **On Roblox today** (2026-12-14, Open Cloud): `const x = 1` and `if local v = t.a then` both run; `_VERSION` is `"Luau"`.

What it changes for the pains:

- **Pain 7 added, in the end.** The 64-bit integer type was accepted, built behind flags, and withdrawn on 2026-11-20 ([PR 269](https://github.com/luau-lang/rfcs/pull/269)).
- **Pains eased for Luau writers, not for Anvil:** 1 (`if local`, live 2026-12-02), 2 and 3 (the new solver and new nonstrict mode, general release 2025-11-20), 24 (require-by-string aliases, live 2026-12-07), 25 (cyclic requires, a Studio beta since 2026-11-12). Pain 10 is Luau's own form `f<<T>>()` (explicit instantiation, 0.701). Pain 5's classes run only behind debug flags.
- **Pain 40 stays Anvil's.** Luau said it won't add JSX ([PR 276](https://github.com/luau-lang/rfcs/pull/276)).
- **For step 10 (packages):** packages are reached by string path and aliases (`.config` ModuleScript on Roblox), and a package's types use every type form in the lines below. Anvil's planned `use "@game/..."` is where they meet.

Corrections to [luau-coming.md](../luau-coming.md), made with this file: PR 11 (exact tables) was closed without merging on 2026-10-28; PR 292 (import) on 2026-12-09; PR 180 (`vector.sqrmagnitude`) on 2026-12-06; PR 273 is a typo fix to the 2021 `_VERSION` RFC, not a proposal; PR 186 (export type barrels) has a branch in the repository but is not in GitHub's pull request list.

## Start now: quiet Studio's checks on Anvil's output

Studio runs Luau's new type solver for everyone since 2025-11-20 ([DevForum t/4084991](https://devforum.roblox.com/t/4084991)). A script with no `--!strict` or `--!nocheck` line is checked in nonstrict mode ([new-nonstrict.md](https://github.com/luau-lang/rfcs/blob/master/docs/new-nonstrict.md)), and lints run unless `--!nolint` is there. Anvil's output starts with `--!optimize 2` only.

`luau-analyze` 0.750 with its defaults (nonstrict, new solver), over the 57 Luau files Anvil writes in `tests/cases/` and `examples/`, reports:

- **One false type error.** `tests/cases/results.luau:18`: `TypeError: the function 'string.len' expects to get a string as its 1st argument, but is being given a (((string & ~"") | boolean | buffer | function | number | table | thread | userdata)?) & never`. The old solver reports nothing there.
- **73 lint warnings:** `FunctionUnused` 39, `LocalUnused` 25, `LocalShadow` 7, `UnreachableCode` 1, `ForRange` 1.
- Off Roblox it also calls Roblox's names unknown (1,830 uses of globals, 118 of types, and 75 class-name lints). Studio knows them; with Roblox's types in play it may report more or fewer. Threads can't open Studio, so Studio itself was not checked.

The Luau it flags:

```luau
--!optimize 2
local function check_wish(text, sparks)
	if text == "" then
		return {anvil_err, "Empty"}
	end
	if string.len(text) > 12 then
		return {anvil_err, "TooLong"}
	end
```

With two lines added at the top, `luau-analyze` prints nothing for all 57 files. `--!optimize 2` still applies when it comes third (checked: the same call is inlined).

```luau
--!nocheck
--!nolint
--!optimize 2
```

`--!nocheck` alone keeps the lints. Writing types instead would also help native code, which reads annotations (luau-runtime.md).

## How it was read

- **Releases.** Every tag in `luau-lang/luau` (a fresh clone): 246 tags, which are the 245 versions on GitHub's Releases page (0.501 to 0.750) and a stray `696` on the same commit as 0.696. Each release's notes come from its sync commit. Where a sync commit has no notes or different ones, the GitHub release page was read instead (36 releases: 501, 507, 510, 511, 513 to 528, 531 to 540, 546, 554, 561, 649, 688 and 692), through a fetch tool that returns the page as processed text, so a few items may be worded a little differently from the page. 502 and 508 were synced without a tag and are listed from their commits. 0.528's tag points at the 527 sync commit, and its release page has notes of its own. 585 to 587 were never released.
- **Which file an item is in.** Items about the type checker and new solver, autocomplete, the parser and syntax, lints, require, configuration and new language features are here. Items about the compiler, VM, native code, garbage collector, C API, CLI, builds and speed are in luau-runtime.md. The two sweeps agreed the split and traded the items that sat under the other's heading.
- **RFC files.** Every file ever merged into `rfcs/` in `luau-lang/luau` (2021-05-03 to 2023-10-30) and into `docs/` in `luau-lang/rfcs` (a full clone, master at `ca29938`), from git history.
- **RFC pull requests.** GitHub's pull request list for `luau-lang/rfcs`, and every pull request's branch fetched and read. The date is when it was merged or closed, or when it was opened if it is still open. For `luau-lang/luau`, the pull requests labelled `rfc`.
- **luau.org/news.** Every post, one line per section. After 2021-11 a section repeats release items, which have their own lines below.
- **DevForum.** The Luau category (opened 2026-11-11), the DevForum search for Announcements with "Luau" in the title, and five language announcements without it (type checking beta, string interpolation, new type solver beta, require-by-string, conditional bindings). Each post's first message was read.

## Counts

| Source | Its own list | Here |
|---|---|---|
| Luau releases | 245 on GitHub's Releases page | 247: the 245, plus 502 and 508 |
| Their items | | 2,235: 1,249 here, 986 in luau-runtime.md |
| RFC files | 91 on `luau-lang/rfcs` master: 90 RFCs and `index.md` | 100: the 91, 7 withdrawn, 2 earlier names |
| `luau-lang/rfcs` pull requests | 292: 94 open, 198 closed | 292: 94 open, 88 merged, 110 closed |
| `luau-lang/luau` pull requests labelled `rfc` | 74: 0 open, 74 closed | 74: 42 merged, 32 closed |
| luau.org/news | 36 posts | 36 posts, 218 lines |
| DevForum | Luau category 3, Announcements with "Luau" in the title 55 | 63: the 58, and 5 more |

## How a line reads

Each line says what the item changes for Anvil: **Start now**, **Opens**, **Faster**, a pain eased or added, **Breaks**, **A rival moved**, or **Nothing**. **Runtime** means luau-runtime.md has the line. Where many items share one reason, the line names it with a word in italics:

- *checker*: inside Luau's type checker; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top.
- *editor*: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9).
- *lint*: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top.
- *modules*: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path.
- *tools*: Luau's analysis and syntax library for tools; Anvil embeds none of it.
- *parser*: Luau's parser on code Anvil doesn't write (bad input, error messages or tool entry points); every case's Luau parses on 0.750.
- *library types*: the types Luau's checker gives its library; Anvil types the library in its own checker, and Roblox from the API dump.
- *summary*: the release's own opening words; its items have their own lines.
- *definitions*: definition files, which embedders write to describe their API to Luau's checker; Anvil types Roblox from the API dump and writes none.
- *type form*: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types.

## Releases

### [0.501](https://github.com/luau-lang/luau/releases/tag/0.501), 2021-10-29

0 language and type items; 1 runtime item, in luau-runtime.md.

### [502, a sync with no tag](https://github.com/luau-lang/luau/commit/49b0c59eecbca8feb0996526636032742f08153d), 2021-11-04

3 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Support for type pack arguments in type aliases (#83) | **Nothing now**: *type form* |
| Basic support for require(path) in luau-analyze | **Nothing**: *modules* |
| Add a lint warning for table.move with 0 index as part of TableOperation lint | **Nothing**: *lint* |

### [0.503](https://github.com/luau-lang/luau/releases/tag/0.503), 2021-11-05

1 language and type item; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| A series of major optimizations to type checking performance on complex programs/types (up to two orders of magnitude speedup for programs involving huge tagged unions) | **Nothing**: *checker* |

### [0.504](https://github.com/luau-lang/luau/releases/tag/0.504), 2021-11-12

2 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type mismatch errors now show detailed information for compound types, highlighting the mismatching component | **Nothing**: *checker* |
| Improve transpiler behavior for edge cases and better test coverage (not exposed through CLI at the moment) | **Nothing**: *tools* |

### [0.505](https://github.com/luau-lang/luau/releases/tag/0.505), 2021-11-19

2 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve error recovery during type checking | **Nothing**: *checker* |
| Initial (not fully complete) implementation for singleton types (RFC RFC: Singleton types #37) | **Nothing now**: *type form* |

### [0.506](https://github.com/luau-lang/luau/releases/tag/0.506), 2021-12-02

5 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve autocomplete behavior when assigning a partially written function call (not currently exposed through command line tools) | **Nothing**: *editor* |
| Improve autocomplete type inference feedback for some expressions where previously the type would not be known | **Nothing**: *editor* |
| Improve quantification performance during type checking for large types | **Nothing**: *checker* |
| Improve type checking for table literals when the expected type of the table is known because of a type annotation | **Nothing**: *checker* |
| Fix type checking errors in cases where required module has errors in the resulting type | **Nothing**: *modules* |

### [0.507](https://github.com/luau-lang/luau/releases/tag/0.507), 2021-12-10

6 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type ascription (::) now permits casts between related types in both directions, allowing to refine or loosen the type (RFC #56) | **Nothing now**: *type form* |
| Fix type definition for tonumber to return number? since the input string isn't guaranteed to contain a valid number | **Nothing**: *library types* |
| Fix type refinements for field access via [] | **Nothing**: *checker* |
| Many stability fixes for type checker | **Nothing**: *checker* |
| Provide extra information in error messages for type mismatches in more cases | **Nothing**: *editor* |
| Improve performance of type checking for large unions when union members are string literals | **Nothing**: *checker* |

### [508, a sync with no tag](https://github.com/luau-lang/luau/commit/d323237b6cf8f5e6147a9e5d78eab96e896f6eeb), 2022-01-06

0 language and type items; 1 runtime item, in luau-runtime.md.

### [0.509](https://github.com/luau-lang/luau/releases/tag/0.509), 2022-01-06

4 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Rework transaction log used for type checking which should result in more robust type checking internals with fewer bugs | **Nothing**: *checker* |
| Reduce the amount of memory consumed by type checker on large module graphs | **Nothing**: *checker* |
| Type checker now errors on attempts to change the type of imported module fields | **Nothing**: *checker* |
| The return type of newproxy is now any (fixes #296) | **Nothing**: *checker* |

### [0.510](https://github.com/luau-lang/luau/releases/tag/0.510), 2022-01-14

6 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Default generic arguments are now supported (RFC #61) | **Nothing now**: *type form* |
| Table literals are unsealed by default, so more valid programs pass strict-mode checks (RFC #276) | **Nothing**: *checker* |
| Type checking is better in contexts where the target type is known | **Nothing**: *checker* |
| if-then-else expressions can return different types per branch, producing a union of them | **Nothing**: *checker* |
| Type checking large module graphs uses less memory | **Nothing**: *checker* |
| A type-checking crash with recursive metatables is fixed | **Nothing**: *checker* |

### [0.511](https://github.com/luau-lang/luau/releases/tag/0.511), 2022-01-21

3 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| TableOperations lint warns about table.create(N, {}), since every entry would share one table | **Nothing**: *lint* |
| Type checker handles #v when v is a union | **Nothing**: *checker* |
| Parser rejects a source made up only of an unfinished long comment (#312) | **Nothing**: *parser* |

### [0.512](https://github.com/luau-lang/luau/releases/tag/0.512), 2022-01-27

2 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve refinement support for unions, in particular it's now possible to implement tagged unions as a union of tables where individual branches use a string literal type for one of the fields. | **Nothing**: *checker* |
| Fix `string.split` type information | **Nothing**: *library types* |

### [0.513](https://github.com/luau-lang/luau/releases/tag/0.513), 2022-02-04

4 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type checker knows assert(x) never returns nil (#336) | **Nothing**: *library types* |
| Fixed incorrect reuse of generic types across different function declarations (#332) | **Nothing**: *checker* |
| Type checker stability with multiple modules | **Nothing**: *checker* |
| Type checker stability for deeply nested expressions and complex type hierarchies | **Nothing**: *checker* |

### [0.514](https://github.com/luau-lang/luau/releases/tag/0.514), 2022-02-17

5 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Implement MisleadingAndOr lint to detect cases where and-or expression always evaluates to the last argument | **Nothing**: *lint* |
| Improve detection of deprecated APIs for table members | **Nothing**: *checker* |
| Improve stability and performance of cross-module type checking for large graphs | **Nothing**: *checker* |
| Fix type checking of type aliases that have been forward declared | **Nothing**: *modules* |
| Fix type checking of method calls on string literal types | **Nothing**: *checker* |

### [0.515](https://github.com/luau-lang/luau/releases/tag/0.515), 2022-02-17

3 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| CommentDirective lint warns about misspelled directives | **Nothing**: *lint* |
| Corrects the return type annotation for table.move | **Nothing**: *library types* |
| Fixes the type checker hanging on recursive metatables (#365) | **Nothing**: *checker* |

### [0.516](https://github.com/luau-lang/luau/releases/tag/0.516), 2022-02-24

2 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type checking in branches fixed for values compared against string literals | **Nothing**: *checker* |
| Type checking for property access on unions of tables fixed in some cases | **Nothing**: *checker* |

### [0.517](https://github.com/luau-lang/luau/releases/tag/0.517), 2022-03-04

5 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix type definition for table.freeze to be more generic | **Nothing**: *library types* |
| Fix an edge case when type checking result was dependent on the type pointer values | **Nothing**: *checker* |
| Fix a bug in type checking that would sometimes lead to modification of generic type definitions | **Nothing**: *checker* |
| Fix a bug in type checking that could lead to extension of sealed tables in rare cases | **Nothing**: *checker* |
| Improve 'global is used as local' lint to flag uses of global values that are contained to a function more often | **Nothing**: *lint* |

### [0.518](https://github.com/luau-lang/luau/releases/tag/0.518), 2022-03-11

5 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix crashes when typechecking some setmetatable calls | **Nothing**: *library types* |
| Fix incorrect line number in "duplicate type" type error | **Nothing**: *checker* |
| Fix incorrect type errors in certain variadic/generic functions like pcall | **Nothing**: *library types* |
| Improve error messages for argument count mismatches in variadic functions | **Nothing**: *checker* |
| Improve type checking stability | **Nothing**: *checker* |

### [0.519](https://github.com/luau-lang/luau/releases/tag/0.519), 2022-03-17

6 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix pointer identity issues with declared global types (fixes #409) | **Nothing**: *checker* |
| Improve autocomplete for self calls (via ":") | **Nothing**: *editor* |
| Fix type checking of function definitions when extending a table with string indexer | **Nothing**: *checker* |
| Fix some cases when any type wasn't treated as optional by the type checker | **Nothing**: *checker* |
| Fix some interactions with discriminable unions during type checking | **Nothing**: *checker* |
| Improve type checking stability | **Nothing**: *checker* |

### [0.520](https://github.com/luau-lang/luau/releases/tag/0.520), 2022-03-24

5 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve type errors when types from different modules have the same name | **Nothing**: *checker* |
| Improve type errors for argument count mismatch when the function is variadic | **Nothing**: *checker* |
| Improve type error explanation for table indexer type mismatches | **Nothing**: *checker* |
| Remove legacy Roblox-specific warnings from UnknownType lint | **Nothing**: *lint* |
| Significantly improve type checking performance for programs that have type errors with complex types | **Nothing**: *checker* |

### [0.521](https://github.com/luau-lang/luau/releases/tag/0.521), 2022-03-31

2 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix type checking of function definitions that define a table field that was declared via a type annotation | **Nothing**: *checker* |
| Fix AST line/column information for type aliases followed by a comment | **Nothing**: *tools* |

### [0.522](https://github.com/luau-lang/luau/releases/tag/0.522), 2022-04-07

3 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve type checking stability for programs with module cycles in case when modules are being changed and rechecked in an IDE | **Nothing**: *editor* |
| Fix type checking of array literals when the type is supposed to be a dictionary (#423) | **Nothing**: *checker* |
| Improve syntax error message when ... is used after a type unexpectedly | **Nothing**: *parser* |

### [0.523](https://github.com/luau-lang/luau/releases/tag/0.523), 2022-04-14

4 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type checker now normalizes types which results in cleaner error output | **Nothing**: *checker* |
| Type checking in strict mode will now infer union for return types by combining types from multiple return statements | **Nothing**: *checker* |
| Type checker is now ~10% faster as a result of a series of optimizations | **Nothing**: *tools* |
| Type checker now emits a regular type error instead of an internal error for some deeply nested types | **Nothing**: *checker* |

### [0.524](https://github.com/luau-lang/luau/releases/tag/0.524), 2022-04-21

3 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve type mismatch errors for classes defined in different modules | **Nothing**: *checker* |
| Non-strict type inference now automatically infers function return types, similarly to strict mode | **Nothing**: *checker* |
| Improve output of luau-analyze --annotate for arrays and for loops | **Nothing**: *checker* |

### [0.525](https://github.com/luau-lang/luau/releases/tag/0.525), 2022-04-28

1 language and type item; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type checker stability improvements | **Nothing**: *checker* |

### [0.526](https://github.com/luau-lang/luau/releases/tag/0.526), 2022-05-05

1 language and type item; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Make type checker more robust for large and complex type graphs | **Nothing**: *checker* |

### [0.527](https://github.com/luau-lang/luau/releases/tag/0.527), 2022-05-19

1 language and type item; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type checker now allows comparing different types to each other in strict mode as long as the types have some values in common | **Nothing**: *checker* |

### [0.528](https://github.com/luau-lang/luau/releases/tag/0.528), 2022-05-20

7 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed type checker assertion failures on some valid code | **Nothing**: *library types* |
| In certain cases, the type checker now applies the expected shape of a table literal (#483) | **Nothing**: *checker* |
| Fixed some cases where generic types leaked into outer scopes (#484) | **Nothing**: *checker* |
| Fixed type checking of generic functions where not all arguments or return values were annotated | **Nothing**: *checker* |
| ToStringOptions.hideFunctionSelfArgument (#486) | **Nothing**: *tools* |
| toString for unions and intersections respects useLineBreaks (#487) | **Nothing**: *tools* |
| Fixed findAstAncestry at end of file (#490) | **Nothing**: *tools* |

### [0.529](https://github.com/luau-lang/luau/releases/tag/0.529), 2022-05-26

2 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improved warning method when function is used as a type | **Nothing**: *checker* |
| Type of coroutine.status() is now a union of value types | **Nothing**: *library types* |

### [0.530](https://github.com/luau-lang/luau/releases/tag/0.530), 2022-06-03

1 language and type item; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Contains a preliminary implementation of deferred constraint resolution | **Nothing**: *checker* |

### [0.531](https://github.com/luau-lang/luau/releases/tag/0.531), 2022-06-16

3 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed a bug where a free type was fully replaced by any, causing a use-after-free | **Nothing**: *checker* |
| Falsy narrowing now turns types without an explicit optional into nil | **Nothing**: *checker* |
| Improved parse recovery when a function type uses : where -> belongs | **Nothing**: *parser* |

### [0.532](https://github.com/luau-lang/luau/releases/tag/0.532), 2022-06-16

0 language and type items; 4 runtime items, in luau-runtime.md.

### [0.533](https://github.com/luau-lang/luau/releases/tag/0.533), 2022-06-23

1 language and type item; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed cases where an internal module name appeared in type errors instead of a readable name | **Nothing**: *checker* |

### [0.534](https://github.com/luau-lang/luau/releases/tag/0.534), 2022-06-30

3 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a bug in parser that erroneously permitted type packs with named elements in generic types (Foo&lt;(a: number, b: number)> is invalid) | **Nothing**: *parser* |
| Fix a bug in parser that truncated hexadecimal or binary literals longer than 64 bits; they are now rejected (#518) | **Nothing**: Anvil writes every number in decimal (luau.rs `number`); checked on 0.750 that a 21-digit decimal whole reads back to the same value |
| Fix broken link in typecheck.md (#568) | **Nothing**: *checker* |

### [0.535](https://github.com/luau-lang/luau/releases/tag/0.535), 2022-07-07

7 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Implement support for unknown / never types (RFC #434) | **Nothing now**: *type form* |
| Improve type inference for higher order generic functions | **Nothing**: *checker* |
| Improve type checking for combinations of intersections and generics | **Nothing**: *checker* |
| Fix a bug where type arena ownership invariant could be violated | **Nothing**: *checker* |
| Fix a bug where internal type error could be presented to the user | **Nothing**: *checker* |
| string.gmatch infers returned types based on the pattern when using a literal | **Nothing**: *checker* |
| Store resolved types in astResolvedTypes (#574) | **Nothing**: *tools* |

### [0.536](https://github.com/luau-lang/luau/releases/tag/0.536), 2022-07-14

5 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixes bugs in normalizing self-recursive union types | **Nothing**: *checker* |
| Fixes how never types interact with operator type inference | **Nothing**: *checker* |
| Fixes type widening for functions that return a union of singleton string types | **Nothing**: *checker* |
| string.match and string.find return a more precise type when the pattern is a string literal | **Nothing**: *checker* |
| Type checker accepts strings for functions with string-like APIs even when argument types aren't annotated | **Nothing**: *checker* |

### [0.537](https://github.com/luau-lang/luau/releases/tag/0.537), 2022-07-21

5 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Disable lower bounds calculation mode by default | **Nothing**: *checker* |
| Disable precise computation of returned types in non-strict mode as it makes non-strict mode too strict | **Nothing**: *checker* |
| Fix type checker stability with upcoming lower bounds calculation mode | **Nothing**: *checker* |
| Fix type checking false positives with optionals & nested tables (#596) | **Nothing**: *checker* |
| Fix type checking false positives in non-strict mode when using generalized iteration | **Nothing**: *checker* |

### [0.538](https://github.com/luau-lang/luau/releases/tag/0.538), 2022-07-28

1 language and type item; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Autocomplete improved in certain call-expression cases | **Nothing**: *editor* |

### [0.539](https://github.com/luau-lang/luau/releases/tag/0.539), 2022-08-04

2 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Introduce IntegerParsing lint that warns on uses of integer literals that exceed 2^64 (#518) | **Nothing**: a lint in Studio; Anvil writes whole numbers below 1e21 in all their digits, which can pass 2^64, and Luau reads them exactly (checked on 0.750) |
| Fix minor inconsistencies in synthesized names for types with metatables | **Nothing**: *checker* |

### [0.540](https://github.com/luau-lang/luau/releases/tag/0.540), 2022-08-11

3 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Add ComparisonPrecedence lint to warn about erroneous use of not with comparisons (not a == b) | **Nothing**: *lint* |
| Several stability and performance improvements in the type checker | **Nothing**: *checker* |
| Add autocomplete context to result (#611) | **Nothing**: *editor* |

### [0.541](https://github.com/luau-lang/luau/releases/tag/0.541), 2022-08-18

2 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix autocomplete not suggesting globals defined after the cursor (fixes #622) | **Nothing**: *editor* |
| Improve type checker stability | **Nothing**: *checker* |

### [0.542](https://github.com/luau-lang/luau/releases/tag/0.542), 2022-08-25

3 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix DeprecatedGlobal warning text in cases when the global is deprecated without a suggested alternative | **Nothing**: *checker* |
| Fix an off-by-one error in type error text for incorrect use of string.format | **Nothing**: *library types* |
| Mark interpolated string support as experimental (requires --fflags=LuauInterpolatedStringBaseSupport to enable) | **Nothing**: string interpolation, which Anvil's output uses (`anvil_past_end`, the thread runtime); live on Roblox since 2023 (DevForum t/2127058) |

### [0.543](https://github.com/luau-lang/luau/releases/tag/0.543), 2022-09-01

3 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve ComparisonPrecedence lint suggestions for three-way comparisons (X &lt; Y &lt; Z) | **Nothing**: *lint* |
| Improve type checking stability | **Nothing**: *checker* |
| Improve location information for errors when parsing invalid type annotations | **Nothing**: *parser* |

### [0.544](https://github.com/luau-lang/luau/releases/tag/0.544), 2022-09-08

1 language and type item; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Remove type definitions of `utf8.nfcnormalize`/`nfdnormalize`/`graphemes` that aren't supported by standalone Luau library | **Nothing**: *library types* |

### [0.545](https://github.com/luau-lang/luau/releases/tag/0.545), 2022-09-15

2 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve type error messages for argument count mismatch in certain cases | **Nothing**: *checker* |
| Fix type checking variadic returns when the type is incompatible which type checked in certain cases | **Nothing**: *checker* |

### [0.546](https://github.com/luau-lang/luau/releases/tag/0.546), 2022-09-23

0 language and type items; 2 runtime items, in luau-runtime.md.

### [0.547](https://github.com/luau-lang/luau/releases/tag/0.547), 2022-09-29

3 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type aliases can no longer override primitive types; attempts to do that will result in a type error | **Nothing**: *editor* |
| Fix misleading type error messages for mismatches in expression list length during assignment | **Nothing**: *checker* |
| Fix incorrect type name display in certain cases | **Nothing**: *checker* |

### [0.548](https://github.com/luau-lang/luau/releases/tag/0.548), 2022-10-06

4 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix rare type checking bugs with invalid generic types escaping the module scope | **Nothing**: *checker* |
| Fix type checking of variadic type packs in certain cases | **Nothing**: *checker* |
| Implement type normalization, which resolves a large set of various issues with unions/intersections in type checker | **Nothing**: *checker* |
| Improve parse errors for trailing commas in function calls and type lists | **Nothing**: *parser* |

### [0.549](https://github.com/luau-lang/luau/releases/tag/0.549), 2022-10-14

1 language and type item; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type errors that mention function types no longer have redundant parenthesis around return type | **Nothing**: *checker* |

### [0.550](https://github.com/luau-lang/luau/releases/tag/0.550), 2022-10-21

2 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Support `["prop"]` syntax on class definitions in definition files. (#704) | **Nothing**: *definitions* |
| Improve type checking performance for complex overloaded functions | **Nothing**: *checker* |

### [0.551](https://github.com/luau-lang/luau/releases/tag/0.551), 2022-10-28

3 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improved `Failed to unify type packs` error message to be reported as `Type pack 'X' could not be converted into 'Y'` | **Nothing**: *checker* |
| All thrown exceptions by Luau analysis are derived from `Luau::InternalCompilerError` | **Nothing**: *checker* |
| When a call site has fewer arguments than required, error now reports the location of the function name instead of the argument to the function | **Nothing**: *checker* |

### [0.552](https://github.com/luau-lang/luau/releases/tag/0.552), 2022-11-04

2 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Reduce the stack utilization of type checking. | **Nothing**: *checker* |
| Improve the error message that's reported when a delimiting comma is missing from a table literal. eg | **Nothing**: *parser* |

### [0.553](https://github.com/luau-lang/luau/releases/tag/0.553), 2022-11-10

7 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type inference of `a and b` and `a or b` has been improved (Fixes https://github.com/Roblox/luau/issues/730) | **Nothing**: *checker* |
| Improved error message when `for ... in x` loop iterates over a value that could be 'nil' | **Nothing**: *checker* |
| Return type of `next` not includes 'nil' (Fixes https://github.com/Roblox/luau/issues/706) | **Nothing**: *checker* |
| Improved type inference of `string` type | **Nothing**: *checker* |
| Luau library table type names are now reported as `typeof(string)`/etc instead of just `string` which was misleading | **Nothing**: *library types* |
| Added parsing error when optional type alias type parameter wasn't provided after `=` token | **Nothing**: *parser* |
| Improved tagged union type refinement in conditional expressions, type in `else` branch should no longer include previously handled union options | **Nothing**: *checker* |

### [0.554](https://github.com/luau-lang/luau/releases/tag/0.554), 2022-11-18

1 language and type item; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix string interpolation autocomplete and location (#748) | **Nothing**: *editor* |

### [0.555](https://github.com/luau-lang/luau/releases/tag/0.555), 2022-12-02

6 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type mismatch errors now mention if unification failed in covariant or invariant context, to explain why sometimes derived class can't be converted to base class or why `T` can't be converted into `T?` and so on | **Nothing**: *checker* |
| Class type indexing is no longer an error in non-strict mode (still an error in strict mode) | **Nothing**: *checker* |
| Fixed cyclic type packs not being displayed in the type | **Nothing**: *checker* |
| Added an error when unrelated types are compared with `==`/`~=` | **Nothing**: *checker* |
| Fixed false positive errors involving sub-type tests an `never` type | **Nothing**: *checker* |
| Type inference stability improvements | **Nothing**: *checker* |

### [0.556](https://github.com/luau-lang/luau/releases/tag/0.556), 2022-12-09

2 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| The AST JSON encoder will now stringify infinity and NaN according to the JSON5 spec using the tokens `Infinity`, `-Infinity`, and `NaN`. | **Nothing**: *tools* |
| Improve autocompletion of table keys if the type of that key is a union of string singletons. | **Nothing**: *editor* |

### [0.557](https://github.com/luau-lang/luau/releases/tag/0.557), 2023-01-04

2 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed unions of `nil` types displaying as `?` | **Nothing**: *checker* |
| Internal normalization now handles class types which can make previously failing (incorrectly) sub-typing checks to succeed | **Nothing**: *checker* |

### [0.558](https://github.com/luau-lang/luau/releases/tag/0.558), 2023-01-06

1 language and type item; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed garbage data in module scopes when type graph is not retained | **Nothing**: *checker* |

### [0.559](https://github.com/luau-lang/luau/releases/tag/0.559), 2023-01-13

2 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix autocompletion of if-then-else expressions | **Nothing**: *editor* |
| Improved error handling for string interpolation with too many arguments. | **Nothing**: *checker* |

### [0.560](https://github.com/luau-lang/luau/releases/tag/0.560), 2023-01-20

3 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| For autocomplete, additional information is included in Scope for type alias name locations and names of imported modules | **Nothing**: *editor* |
| Improved autocomplete suggestions in 'for' and 'while' loop headers | **Nothing**: *editor* |
| String match functions return types are now optional strings and numbers because match is not guaranteed at runtime | **Nothing**: *checker* |

### [0.561](https://github.com/luau-lang/luau/releases/tag/0.561), 2023-01-27

0 language and type items; 1 runtime item, in luau-runtime.md.

### [0.562](https://github.com/luau-lang/luau/releases/tag/0.562), 2023-02-03

10 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed rare use-after-free in analysis during table unification A lot of work these past months went into two new Luau components: | **Nothing**: *tools* |
| A near full rewrite of the typechecker using a new deferred constraint resolution system | **Nothing**: *checker* |
| New typechecker can be enabled by setting DebugLuauDeferredConstraintResolution flag to 'true'. It is considered unstable right now, so try it at your own risk. Even though it already provides better type inference th… | **Nothing**: *checker* |
| Regular for loop index and parameters are now typechecked | **Nothing**: *checker* |
| Invalid type annotations on local variables are ignored to improve autocomplete | **Nothing**: *editor* |
| Fixed missing autocomplete type suggestions for function arguments | **Nothing**: *editor* |
| Type reduction is now performed to produce simpler types to be presented to the user (error messages, custom LSPs) | **Nothing**: *editor* |
| Internally, complex types like '((number \| string) & ~(false?)) \| string' can be produced, which is just 'string \| number' when simplified | **Nothing**: *checker* |
| Fixed spots where support for unknown and never types was missing | **Nothing**: *checker* |
| (NEW) Length operator '#' is now valid to use on top table type, this type comes up when doing typeof(x) == "table" guards and isn't available in current typechecker | **Nothing**: *library types* |

### [0.563](https://github.com/luau-lang/luau/releases/tag/0.563), 2023-02-10

2 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a bug where reading a property from an unsealed table caused inference to improperly infer the existence of that property. | **Nothing**: *checker* |
| Fix #827 We have also made a lot of progress on the new solver and the JIT. Both projects are still in the process of being built out. Neither are ready for general use yet. We are mostly working to tighten up how the… | **Nothing**: *checker* |

### [0.564](https://github.com/luau-lang/luau/releases/tag/0.564), 2023-02-18

1 language and type item; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week we only have updates to new type solver and JIT. Both projects are still in the process of being built out. Neither are ready for general use yet. In the new solver, we fixed issues with recursive type alias… | **Nothing**: *summary* |

### [0.565](https://github.com/luau-lang/luau/releases/tag/0.565), 2023-02-24

0 language and type items; 1 runtime item, in luau-runtime.md.

### [0.566](https://github.com/luau-lang/luau/releases/tag/0.566), 2023-03-03

13 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed incorrect lexeme generated for string parts in the middle of an interpolated string (Fixes https://github.com/Roblox/luau/issues/744) | **Nothing**: *checker* |
| DeprecatedApi lint can report some issues without type inference information | **Nothing**: *lint* |
| Fixed performance of autocomplete requests when suggestions have large intersection types (Solves https://github.com/Roblox/luau/discussions/847) | **Nothing**: *editor* |
| Marked `table.getn`/`foreach`/`foreachi` as deprecated ([RFC: Deprecate table.getn/foreach/foreachi](https://github.com/Roblox/luau/blob/master/rfcs/deprecate-table-getn-foreach.md)) | **Nothing**: *tools* |
| Overhauled data flow analysis system, fixed issues with 'repeat' loops, global variables and type annotations | **Nothing**: *checker* |
| Type refinements now work on generic table indexing with a string literal | **Nothing**: *checker* |
| Type refinements will properly track potentially 'nil' values (like t[x] for a missing key) and their further refinements | **Nothing**: *checker* |
| Internal top table type is now isomorphic to `{}` which fixes issues when `typeof(v) == 'table'` type refinement is handled | **Nothing**: *library types* |
| References to non-existent types in type annotations no longer resolve to 'error' type like in old solver | **Nothing**: *checker* |
| Improved handling of class unions in property access expressions | **Nothing**: *checker* |
| Fixed default type packs | **Nothing**: *checker* |
| Unsealed tables can now have metatables | **Nothing**: *checker* |
| Restored expected types for function arguments | **Nothing**: *checker* |

### [0.567](https://github.com/luau-lang/luau/releases/tag/0.567), 2023-03-10

2 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Reorganize the memory ownership of builtin type definitions. | **Nothing**: *checker* |
| This is a small initial step toward affording parallel typechecking. The new type solver is coming along nicely. We are working on fixing crashes and bugs. A few major changes to native codegen landed this week: | **Nothing**: *checker* |

### [0.568](https://github.com/luau-lang/luau/releases/tag/0.568), 2023-03-17

6 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| A small subset of control-flow refinements have been added to recognize type options that are unreachable after a conditional/unconditional code block. (Fixes https://github.com/Roblox/luau/issues/356). Some examples:… | **Nothing**: *library types* |
| Linter has been integrated into the typechecker analysis so that type-aware lint warnings can work in any mode `Frontend::lint` methods were deprecated, `Frontend::check` has to be used instead with `runLintChecks` op… | **Nothing**: *editor* |
| Part of [Type error suppression RFC](https://github.com/Roblox/luau/blob/master/rfcs/type-error-suppression.md) was implemented making subtyping checks with `any` type transitive. | **Nothing**: *tools* |
| `--!nocheck` mode no longer reports type errors | **Nothing**: Anvil writes no `--!nocheck`; checked on 0.750 below ("Studio's checks on Anvil's output") that its output gets no type errors without it |
| New solver will not be used for `--!nonstrict` modules until all issues with strict mode typechecking are fixed | **Nothing**: *checker* |
| Added control-flow aware type refinements mentioned earlier | **Nothing**: *checker* |

### [0.569](https://github.com/luau-lang/luau/releases/tag/0.569), 2023-03-24

1 language and type item; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| All of our changes this week have been focused on the new type solver and the JIT. As we march toward feature parity with the old solver, we've tightened up a bunch of lingering issues with overload resolution, unseal… | **Nothing**: *summary* |

### [0.570](https://github.com/luau-lang/luau/releases/tag/0.570), 2023-03-31

1 language and type item; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Once again, all of our changes this week are for new type solver and the JIT. In the new type solver, we fixed cyclic type alias handling and multiple stability issues. In the JIT, our main progress was for arm64, whe… | **Nothing**: *summary* |

### [0.571](https://github.com/luau-lang/luau/releases/tag/0.571), 2023-04-07

1 language and type item; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix https://github.com/Roblox/luau/issues/880 We are also working on fixing final bugs and crashes in the new type solver. On the CodeGen front we have a few things going on: | **Nothing**: *checker* |

### [0.572](https://github.com/luau-lang/luau/releases/tag/0.572), 2023-04-14

5 language and type items; 12 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed exported types not being suggested in autocomplete | **Nothing**: *editor* |
| `prepareModuleScope` callback has moved from TypeChecker to Frontend | **Nothing**: *checker* |
| For LSPs, AstQuery functions (and `isWithinComment`) can be used without full Frontend data A lot of changes in our two experimental components as well. In our work on the new type-solver, the following issues were fi… | **Nothing**: *editor* |
| Fixed table union and intersection indexing | **Nothing**: *checker* |
| Correct custom type environments are now used | **Nothing**: *checker* |

### [0.573](https://github.com/luau-lang/luau/releases/tag/0.573), 2023-04-21

5 language and type items; 11 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Work toward affording parallel type checking | **Nothing**: *checker* |
| `LazyType` now takes a second callback that is passed the `LazyType&` itself. This new callback is responsible for populating the field `TypeId LazyType::unwrapped`. Multithreaded implementations should acquire a lock… | **Nothing**: *checker* |
| Modules now retain their `humanReadableNames`. This reduces the number of cases where type checking has to call back to a `ModuleResolver`. | **Nothing**: *checker* |
| Add timing info to the Luau REPL compilation output We've also fixed some bugs and crashes in the new solver as we march toward readiness. | **Nothing**: *checker* |
| Refinements are no longer applied to lvalues | **Nothing**: *checker* |

### [0.574](https://github.com/luau-lang/luau/releases/tag/0.574), 2023-04-28

5 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| With work started on read-only and write-only properties, `Property::type` member variable has been replaced with `TypeId type()` and `setType(TypeId)` functions. | **Nothing**: *checker* |
| New `LazyType` unwrap callback now has a `void` return type, all that's required from the callback is to write into `unwrapped` field. In our work on the new type solver, the following issues were fixed: | **Nothing**: *checker* |
| Refinements are no longer applied on l-values, removing some false-positive errors | **Nothing**: *checker* |
| Improved overload resolution against expected result type | **Nothing**: *checker* |
| `Frontend::prepareModuleScope` now works in the new solver | **Nothing**: *checker* |

### [0.575](https://github.com/luau-lang/luau/releases/tag/0.575), 2023-05-05

6 language and type items; 10 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `Luau.Analyze.CLI` now has experimental support for concurrent type checking. Use the option `-jN` where `N` is the number of threads to spawn. | **Nothing**: *checker* |
| Improve typechecking performance by ~17% by making the function `Luau::follow` much more efficient. | **Nothing**: *checker* |
| Tighten up the type of `os.date` | **Nothing**: *library types* |
| Removed `ParseOptions::allowTypeAnnotations` and `ParseOptions::supportContinueStatement` New solver | **Nothing**: *tools* |
| More work toward supporting parallel type checking | **Nothing**: *checker* |
| Fix a bug in inference of `==` and `~=` which would erroneously infer that the operands were `boolean` | **Nothing**: *checker* |

### [0.576](https://github.com/luau-lang/luau/releases/tag/0.576), 2023-05-12

4 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `ClassType` can now have an indexer defined on it. This allows custom types to be used in `t[x]` expressions. | **Nothing**: *checker* |
| Fixed how unification is performed for two optional types `a? <: b?`, previously it might have unified either 'a' or 'b' with 'nil'. Note that this fix is not enabled by default yet (see the list in… | **Nothing**: *modules* |
| Fixed scope used to find out which generic types should be included in the function generic type list | **Nothing**: *checker* |
| Fixed a crash after cyclic bound types were created during unification | **Nothing**: *checker* |

### [0.577](https://github.com/luau-lang/luau/releases/tag/0.577), 2023-05-19

6 language and type items; 12 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a crash that could occur in the presence of a cyclic union. We shouldn't be creating cyclic unions, but we shouldn't be crashing when they arise either. | **Nothing**: *checker* |
| The syntax to the `luau-reduce` commandline tool has changed. It now accepts a script, a command to execute, and an error to search for. It no longer automatically passes the script to the command which makes it a lot… | **Nothing**: *tools* |
| Switch to a greedier but more fallible algorithm for simplifying union and intersection types that are created as part of refinement calculation. This has much better and more predictable performance. | **Nothing**: *checker* |
| Fix a constraint cycle in recursive function calls. | **Nothing**: *checker* |
| Much improved inference of binary addition. Functions like `function add(x, y) return x + y end` can now be inferred without annotations. We also accurately typecheck calls to functions like this. | **Nothing**: *checker* |
| Add support for indexers on class types. This was previously added to the old solver; we now add it to the new one for feature parity. JIT | **Nothing**: *checker* |

### [0.578](https://github.com/luau-lang/luau/releases/tag/0.578), 2023-05-26

5 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type families that are not part of a function signature cannot be resolved at instantiation time and will now produce an error. This will be relaxed in the future when we get constraint clauses on function signatures… | **Nothing**: *checker* |
| `never` type is now comparable | **Nothing**: *checker* |
| Improved typechecking of `for..in` statements | **Nothing**: *checker* |
| Fixed checks for number type in `Add` type family | **Nothing**: *checker* |
| Performance was improved, with particularly large gains on large projects | **Nothing**: *checker* |

### [0.579](https://github.com/luau-lang/luau/releases/tag/0.579), 2023-06-02

1 language and type item; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| When type inference fails to find any matching overload for a function, we were declining to commit any changes to the type graph at all. This was resulting in confusing type errors in certain cases. Now, when a match… | **Nothing**: *checker* |

### [0.580](https://github.com/luau-lang/luau/releases/tag/0.580), 2023-06-09

3 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed the order in which constraints are checked to get more deterministic errors in different environments | **Nothing**: *checker* |
| Fixed `isNumber`/`isString` checks to fix false positive errors in binary comparisons | **Nothing**: *checker* |
| CannotCallNonFunction error is reported when calling an intersection type of non-functions | **Nothing**: *checker* |

### [0.581](https://github.com/luau-lang/luau/releases/tag/0.581), 2023-06-16

3 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Definition files can now ascribe indexers to class types. (https://github.com/Roblox/luau/pull/949) | **Nothing**: *definitions* |
| When an exception is thrown during parallel typechecking (usually an ICE), we now gracefully stop typechecking and drain active workers before rethrowing the exception. New solver | **Nothing**: *checker* |
| Improve the logic that simplifies intersections of tables JIT | **Nothing**: *checker* |

### [0.582](https://github.com/luau-lang/luau/releases/tag/0.582), 2023-06-23

6 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Optimized operations like instantiation and module export for very large types | **Nothing**: *checker* |
| Typechecking of function calls was rewritten to handle more cases correctly | **Nothing**: *checker* |
| Fixed a crash that can happen after self-referential type is exported from a module | **Nothing**: *checker* |
| Fixed a false positive error in string comparison | **Nothing**: *checker* |
| Added handling of `for...in` variable type annotations and fixed issues with the iterator call inside | **Nothing**: *editor* |
| Self-referential 'hasProp' and 'setProp' constraints are now handled correctly | **Nothing**: *checker* |

### [0.583](https://github.com/luau-lang/luau/releases/tag/0.583), 2023-07-07

6 language and type items; 10 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed indexing table intersections using `x["prop"]` syntax: https://github.com/Roblox/luau/pull/971 | **Nothing**: *parser* |
| Added `Frontend::parse` for a fast source graph preparation | **Nothing**: *tools* |
| Work toward a type-diff system for nicer error messages New Solver | **Nothing**: *checker* |
| Further improvements to typechecking of function calls and return statements | **Nothing**: *checker* |
| Propagate refinements drawn from the condition of a while loop into the loop body JIT | **Nothing**: *checker* |
| Work toward bringing type annotation info in | **Nothing**: *checker* |

### [0.584](https://github.com/luau-lang/luau/releases/tag/0.584), 2023-07-14

2 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Added support for async typechecking cancellation using a token passed through frontend options | **Nothing**: *tools* |
| Errors or now suppressed when checking property lookup of error-suppressing unions | **Nothing**: *checker* |

### [0.588](https://github.com/luau-lang/luau/releases/tag/0.588), 2023-07-28

12 language and type items; 11 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `Luau::autocomplete` no longer performs typechecking internally, make sure to run `Frontend::check` before performing autocomplete requests | **Nothing**: *editor* |
| Autocomplete string suggestions without "" are now only suggested inside the "" | **Nothing**: *editor* |
| Autocomplete suggestions now include `function (anonymous autofilled)` key with a full suggestion for the function expression (with arguments included) stored in `AutocompleteEntry::insertText` | **Nothing**: *editor* |
| `AutocompleteEntry::indexedWithSelf` is provided for function call suggestions made with `:` | **Nothing**: *editor* |
| Cyclic modules now see each other type exports as `any` to prevent memory use-after-free (similar to module return type) | **Nothing**: *editor* |
| Generic type packs are no longer considered to be variadic during unification | **Nothing**: *checker* |
| Timeout and cancellation now works in new solver | **Nothing**: *checker* |
| Fixed false positive errors around 'table' and 'function' type refinements | **Nothing**: *checker* |
| Table literals now use covariant unification rules. This is sound since literal has no type specified and has no aliases | **Nothing**: *modules* |
| Fixed issues with blocked types escaping the constraint solver | **Nothing**: *checker* |
| Fixed more places where error messages that should've been suppressed were still reported | **Nothing**: *checker* |
| Fixed errors when iterating over a top table type | **Nothing**: *checker* |

### [0.589](https://github.com/luau-lang/luau/releases/tag/0.589), 2023-08-04

3 language and type items; 11 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Progress toward a diffing algorithm for types. We hope that this will be useful for writing clearer error messages. | **Nothing**: *checker* |
| Add a missing recursion limiter in `Unifier::tryUnifyTables`. This was causing a crash in certain situations. | **Nothing**: *checker* |
| Initial work toward tracking the upper and lower bounds of types accurately. | **Nothing**: *checker* |

### [0.590](https://github.com/luau-lang/luau/releases/tag/0.590), 2023-08-11

2 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Better indentation in multi-line type mismatch error messages | **Nothing**: *checker* |
| Error message clone can no longer cause a stack overflow (when typechecking with retainFullTypeGraphs set to false); fixes https://github.com/Roblox/luau/issues/975 | **Nothing**: *checker* |

### [0.591](https://github.com/luau-lang/luau/releases/tag/0.591), 2023-08-18

6 language and type items; 8 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a use-after-free bug in the new type cloning algorithm | **Nothing**: *checker* |
| Tighten up the type of `coroutine.wrap`. It is now `<A..., R...>(f: (A...) -> R...) -> ((A...) -> R...)` | **Nothing**: *library types* |
| Break `.luaurc` out into a separate library target `Luau.Config`. This makes it easier for applications to reason about config files without also depending on the type inference engine. | **Nothing**: *modules* |
| Move typechecking limits into `FrontendOptions`. This allows embedders more finely-grained control over autocomplete's internal time limits. | **Nothing**: *editor* |
| Initial work toward [Local Type Inference](https://github.com/Roblox/luau/blob/0e1082108fd6fb3a32dfdf5f1766ea3fc1391328/rfcs/local-type-inference.md) | **Nothing**: *checker* |
| Introduce a new subtyping test. This will be much nicer than the old test because it is completely separate both from actual type inference and from error reporting. | **Nothing**: *checker* |

### [0.592](https://github.com/luau-lang/luau/releases/tag/0.592), 2023-08-25

4 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| AST queries at position where function name is will now return AstExprLocal | **Nothing**: *tools* |
| Fixed incorrect string singleton autocomplete suggestions (fixes #858) | **Nothing**: *editor* |
| Improved parsing error messages | **Nothing**: *parser* |
| New subtyping check can now handle generic functions and tables (including those that contain cycles) | **Nothing**: *checker* |

### [0.593](https://github.com/luau-lang/luau/releases/tag/0.593), 2023-09-01

4 language and type items; 17 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Autocomplete now shows `end` within `do` blocks | **Nothing**: *editor* |
| Subtyping tests between metatables and tables | **Nothing**: *checker* |
| Subtyping tests between string singletons and tables | **Nothing**: *checker* |
| Subtyping tests for class types | **Nothing**: *checker* |

### [0.594](https://github.com/luau-lang/luau/releases/tag/0.594), 2023-09-07

3 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed `Frontend::markDirty` not working on modules that were not typechecked yet | **Nothing**: *checker* |
| Fixed generic variadic function unification succeeding when it should have reported an error | **Nothing**: *checker* |
| Implemented semantic subtyping check for function types | **Nothing**: *checker* |

### [0.595](https://github.com/luau-lang/luau/releases/tag/0.595), 2023-09-15

6 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix the variance on indexer result subtyping. This fixes some issues with inconsistent error reporting. | **Nothing**: *checker* |
| Fix a bug in the normalization logic for intersections of strings New Type Solver | **Nothing**: *checker* |
| Subtype tests now correctly treat a generic as its upper bound within that generic's scope | **Nothing**: *checker* |
| Semantic subtyping for negation types | **Nothing**: *checker* |
| Semantic subtyping between strings and compatible table types like `{lower: (string) -> string}` | **Nothing**: *checker* |
| Further work toward finalizing our new subtype test | **Nothing**: *checker* |

### [0.596](https://github.com/luau-lang/luau/releases/tag/0.596), 2023-09-22

8 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Added support for break and continue into control flow analysis | **Nothing**: *checker* |
| The old type unification engine will now report a more fine-grained error at times, indicating that type normalization in particular failed | **Nothing**: *checker* |
| Refactor of Unifier2, the new unification implementation for Luau | **Nothing**: *checker* |
| Completed MVP of new unification implementation | **Nothing**: *checker* |
| Dramatically simplified overload selection logic | **Nothing**: *checker* |
| Type family reduction can now apply sooner to free types that have been solved | **Nothing**: *checker* |
| Subtyping now supports table indexers | **Nothing**: *checker* |
| Generalization now replaces bad generics with unknown | **Nothing**: *checker* |

### [0.597](https://github.com/luau-lang/luau/releases/tag/0.597), 2023-09-29

5 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Implement bidirectional type inference for higher order functions so that we can provide a more precise type improving the autocomplete's human factors. | **Nothing**: *editor* |
| We seal all tables, so we changed the stringification to make it a little lighter on users. | **Nothing**: *tools* |
| Fixed a case of array-out-of-bound access. | **Nothing**: *checker* |
| Type families no longer depends on `TxnLog` and `Unifier`. | **Nothing**: *checker* |
| Type refinements now waits until the free types are sufficiently solved. | **Nothing**: *checker* |

### [0.598](https://github.com/luau-lang/luau/releases/tag/0.598), 2023-10-06

3 language and type items; 14 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixes https://github.com/Roblox/luau/issues/1043 New Type Checker | **Nothing**: *checker* |
| Initial work toward type states. | **Nothing**: *checker* |
| Rework most overloadable operators to use type families. | **Nothing**: *checker* |

### [0.599](https://github.com/luau-lang/luau/releases/tag/0.599), 2023-10-13

7 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `AstStat*::hasEnd` is deprecated; use `AstStatBlock::hasEnd` instead | **Nothing**: *tools* |
| Added a lint for common misuses of the `#` operator | **Nothing**: *lint* |
| Luau now issues deprecated diagnostics for some uses of `getfenv` and `setfenv` | **Nothing**: *checker* |
| We now cache subtype test results to improve performance | **Nothing**: *checker* |
| Improved operator inference mechanics (aka type families) | **Nothing**: *checker* |
| Further work towards type states | **Nothing**: *checker* |
| Work towards [new non-strict mode](https://github.com/Roblox/luau/blob/master/rfcs/new-nonstrict.md) continues | **Nothing**: *tools* |

### [0.600](https://github.com/luau-lang/luau/releases/tag/0.600), 2023-10-20

4 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve readability of unions and intersections by limiting the number of elements of those types that can be presented on a single line (gated under `FFlag::LuauToStringSimpleCompositeTypesSingleLine`) | **Nothing**: *tools* |
| Operator inference now handled by type families | **Nothing**: *checker* |
| Created a new system called `Type Paths` to explain why subtyping tests fail in order to improve the quality of error messages. | **Nothing**: *checker* |
| Systematic changes to implement Data Flow analysis in the new solver (`Breadcrumb` removed and replaced with `RefinementKey`) | **Nothing**: *checker* |

### [0.601](https://github.com/luau-lang/luau/releases/tag/0.601), 2023-10-27

5 language and type items; 11 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed parser limiter for recursive type annotations being kind of weird (fixes #645) | **Nothing**: *parser* |
| We now type check assignments to annotated variables | **Nothing**: *checker* |
| Fixed some test cases under local type inference | **Nothing**: *checker* |
| Moved `isPending` checks for type families to improve performance | **Nothing**: *checker* |
| Optimized our process for testing if a free type is sufficiently solved | **Nothing**: *checker* |

### [0.602](https://github.com/luau-lang/luau/releases/tag/0.602), 2023-11-03

8 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed a bug in type cloning by maintaining persistent types. | **Nothing**: *checker* |
| We now parse imprecise integer literals to report the imprecision as a warning to developers. | **Nothing**: Anvil writes whole numbers exactly, digit for digit, so none is imprecise |
| Renamed `ConstraintGraphBuilder` to `ConstraintGenerator` | **Nothing**: *checker* |
| LValues now take into account the type being assigned during constraint generation. | **Nothing**: *checker* |
| Normalization performance has been improved by 33% by replacing the an internal usage of `std::unordered_set` with `DenseHashMap`. | **Nothing**: *checker* |
| Normalization now has a helper to identify types that are equivalent to `unknown`, which is being used to fix some bugs in subtyping. | **Nothing**: *checker* |
| Uses of the old unifier in the new type solver have been eliminated. | **Nothing**: *checker* |
| Improved error explanations for subtyping errors in `TypeChecker2`. | **Nothing**: *checker* |

### [0.603](https://github.com/luau-lang/luau/releases/tag/0.603), 2023-11-10

13 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Record the location of properties for table types (closes #802) | **Nothing**: *checker* |
| Implement stricter UTF-8 validations as per the RFC (https://github.com/luau-lang/rfcs/pull/1) | **Nothing**: *checker* |
| Implement `buffer` as a new type in both the old and new solvers. | **Nothing**: *checker* |
| Changed errors produced by some `buffer` builtins to be a bit more generic to avoid platform-dependent error messages. | **Nothing**: *checker* |
| Fixed a bug where `Unifier` would copy some persistent types, tripping some internal assertions. | **Nothing**: *library types* |
| Type checking rules on relational operators is now a little bit more lax. | **Nothing**: *checker* |
| Dataflow analysis now generates phi nodes on exit of branches. | **Nothing**: *checker* |
| Dataflow analysis avoids producing a new definition for locals or properties that are not owned by that loop. | **Nothing**: *checker* |
| If a function parameter has been constrained to `never`, report errors at all uses of that parameter within that function. | **Nothing**: *checker* |
| Switch to using the new `Luau::Set` to replace `std::unordered_set` to alleviate some poor allocation characteristics which was negatively affecting overall performance. | **Nothing**: *checker* |
| Subtyping can now report many failing reasons instead of just the first one that we happened to find during the test. | **Nothing**: *checker* |
| Subtyping now also report reasons for type pack mismatches. | **Nothing**: *checker* |
| When visiting `if` statements or expressions, the resulting context are the common terms in both branches. | **Nothing**: *checker* |

### [0.604](https://github.com/luau-lang/luau/releases/tag/0.604), 2023-11-17

4 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| New Solver | **Nothing**: *summary* |
| New algorithm for inferring the types of locals that have no annotations. This algorithm is very conservative by default, but is augmented with some control flow awareness to handle most common scenarios. | **Nothing**: *checker* |
| Fix bugs in type inference of tables | **Nothing**: *checker* |
| Infrastructure to support clearer error messages in strict mode Native Code Generation | **Nothing**: *tools* |

### [0.605](https://github.com/luau-lang/luau/releases/tag/0.605), 2023-12-01

5 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Implemented [Require by String with Relative Paths](https://github.com/luau-lang/rfcs/blob/master/docs/new-require-by-string-semantics.md) RFC | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| Implemented [Require by String with Aliases](https://github.com/luau-lang/rfcs/blob/master/docs/require-by-string-aliases.md) RFC with support for `paths` and `alias` arrays in .luarc | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| Correctness fixes to subtyping | **Nothing**: *checker* |
| Improvements to dataflow analysis Native Code Generation | **Nothing**: *checker* |
| Small performance improvements to new non-strict mode | **Nothing**: *checker* |

### [0.606](https://github.com/luau-lang/luau/releases/tag/0.606), 2023-12-08

2 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| New Solver | **Nothing**: *summary* |
| Improvements to data flow analysis Native Code Generation | **Nothing**: *checker* |

### [0.607](https://github.com/luau-lang/luau/releases/tag/0.607), 2023-12-15

5 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Expanded JSON encoder for AST to support singleton types. | **Nothing**: *tools* |
| Fixed a bug in `luau-analyze` where exceptions in the last module being checked during multithreaded analysis would not be rethrown. | **Nothing**: *tools* |
| Introduce a `refine` type family to handle deferred refinements during type inference, replacing the old `RefineConstraint`. | **Nothing**: *checker* |
| Continued work on the implementation of type states, fixing some known bugs/blockers. | **Nothing**: *checker* |
| Added support for variadic functions in new non-strict mode, enabling broader support for builtins and the Roblox API. | **Nothing**: *checker* |

### [0.608](https://github.com/luau-lang/luau/releases/tag/0.608), 2024-01-12

4 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a bug in the old solver where a user could use the keyword `typeof` as the name of a type alias. | **Nothing**: *checker* |
| Fix stringification of scientific notation to omit a trailing decimal place when not followed by a digit e.g. `1.e+20` -> `1e+20` | **Nothing**: *tools* |
| Continuing work on the New non-strict mode | **Nothing**: *checker* |
| Introduce `keyof` and `rawkeyof` type function for acquiring the type of all keys in a table or class (https://github.com/luau-lang/rfcs/pull/16) | **Nothing now**: *type form* |

### [0.609](https://github.com/luau-lang/luau/releases/tag/0.609), 2024-01-19

3 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Syntax for [read-only and write-only properties](https://github.com/luau-lang/rfcs/pull/15) is now parsed, but is not yet supported in typechecking | **Nothing now**: *type form* |
| `keyof` and `rawkeyof` type operators have been updated to match final text of the [RFC](https://github.com/luau-lang/rfcs/pull/16) | **Nothing now**: *type form* |
| Fixed issues with cyclic type families that were generated for mutable loop variables | **Nothing**: *checker* |

### [0.610](https://github.com/luau-lang/luau/releases/tag/0.610), 2024-01-26

8 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Allow iteration over table properties to pass the old type solver. | **Nothing**: *checker* |
| Rework type inference for boolean and string literals to introduce bounded free types (bounded below by the singleton type, and above by the primitive type) and reworked primitive type constraint to decide which is th… | **Nothing**: *editor* |
| Introduce `FunctionCheckConstraint` to handle bidirectional typechecking for function calls, pushing the expected parameter types from the function onto the arguments. | **Nothing**: *checker* |
| Introduce `union` and `intersect` type families to compute deferred simplified unions and intersections to be employed by the constraint generation logic in the new solver. | **Nothing**: *checker* |
| Implement support for expanding the domain of local types in `Unifier2`. | **Nothing**: *checker* |
| Rework type inference for iteration variables bound by for in loops to use local types. | **Nothing**: *checker* |
| Change constraint blocking logic to use a set to prevent accidental re-blocking. | **Nothing**: *checker* |
| Add logic to detect missing return statements in functions. | **Nothing**: *checker* |

### [0.611](https://github.com/luau-lang/luau/releases/tag/0.611), 2024-02-02

9 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type states now preserves error-suppression, i.e. `local x: any = 5` and `x.foo` does not error. | **Nothing**: *checker* |
| Made error-suppression logic in subtyping more accurate. | **Nothing**: *checker* |
| Subtyping now knows how to reduce type families. | **Nothing**: *checker* |
| Fixed function call overload resolution so that the return type resolves to the correct overload. | **Nothing**: *checker* |
| Fixed a case where we attempted to reduce irreducible type families a few too many times, leading to duplicate errors. | **Nothing**: *checker* |
| Type checker needs to type check annotations in function signatures to be able to report errors relating to those annotations. | **Nothing**: *checker* |
| Fixed an UAF from a pointer to stack-allocated data in Subtyping's `explainReasonings`. | **Nothing**: *checker* |
| Fixed a crash when calling a checked function of the form `math.abs` with an incorrect argument type. | **Nothing**: *library types* |
| Fixed a crash when calling a checked function with a number of arguments that did not exactly match the number of parameters required. | **Nothing**: *checker* |

### [0.612](https://github.com/luau-lang/luau/releases/tag/0.612), 2024-02-09

3 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| New solver | **Nothing**: *summary* |
| Fix bugs where bidirectional type inference would fail to take effect at the proper stage. | **Nothing**: *checker* |
| Improve inference of mutually recursive functions | **Nothing**: *checker* |

### [0.613](https://github.com/luau-lang/luau/releases/tag/0.613), 2024-02-15

2 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Normalizer type inhabitance check has been optimized | **Nothing**: *checker* |
| Added ability to reduce cyclic `and`/`or` type families | **Nothing**: *checker* |

### [0.614](https://github.com/luau-lang/luau/releases/tag/0.614), 2024-02-23

3 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Apply substitution to type families, and emit new constraints to reduce those further | **Nothing**: *checker* |
| More progress on reducing comparison (`lt/le`)type families | **Nothing**: *checker* |
| Resolve two major sources of cyclic types in the new solver | **Nothing**: *checker* |

### [0.615](https://github.com/luau-lang/luau/releases/tag/0.615), 2024-03-01

6 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Cyclic unary negation type families are reduced to `number` when possible | **Nothing**: *checker* |
| Class types are skipped when searching for free types in unifier to improve performance | **Nothing**: *checker* |
| Fixed issues with table type inference when metatables are present | **Nothing**: *checker* |
| Improved inference of iteration loop types | **Nothing**: *checker* |
| Fixed an issue with bidirectional inference of method calls | **Nothing**: *checker* |
| Type simplification will now preserve error suppression markers | **Nothing**: *checker* |

### [0.616](https://github.com/luau-lang/luau/releases/tag/0.616), 2024-03-08

7 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Added a system for recommending explicit type annotations to users in cases where we've inferred complex generic types with type families. | **Nothing**: *checker* |
| Marked string library functions as `@checked` for use in new non-strict mode. | **Nothing**: an attribute for library definitions, which Anvil does not write |
| Fixed a bug with new non-strict mode where we would incorrectly report arity mismatches when missing optional arguments. | **Nothing**: *checker* |
| Implement an occurs check for unifications that would produce self-recursive types. | **Nothing**: *checker* |
| Fix bug where overload resolution would fail when applied to non-overloaded functions. | **Nothing**: *checker* |
| Fix bug that caused the subtyping to report an error whenever a generic was instantiated in an invariant context. | **Nothing**: *checker* |
| Fix crash caused by `SetPropConstraint` not blocking properly. | **Nothing**: *checker* |

### [0.617](https://github.com/luau-lang/luau/releases/tag/0.617), 2024-03-15

7 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| When a local is captured in a function, don't add a new entry to the `DfgScope::bindings` if the capture occurs within a loop. | **Nothing**: *checker* |
| Fix a poor performance characteristic during unification by not trying to simplify an intersection. | **Nothing**: *checker* |
| Fix a case of multiple constraints mutating the same blocked type causing incorrect inferences. | **Nothing**: *checker* |
| Fix a case of assertion failure when overload resolution encounters a return typepack mismatch. | **Nothing**: *library types* |
| When refining a property of the top `table` type, we no longer signal an unknown property error. | **Nothing**: *checker* |
| Fix a misuse of free types when trying to infer the type of a subscript expression. | **Nothing**: *checker* |
| Fix a case of assertion failure when trying to resolve an overload from `never`. | **Nothing**: *library types* |

### [0.618](https://github.com/luau-lang/luau/releases/tag/0.618), 2024-03-22

2 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Many fixes to crashes and hangs | **Nothing**: *checker* |
| Better bidirectional inference of table literal expressions | **Nothing**: *checker* |

### [0.619](https://github.com/luau-lang/luau/releases/tag/0.619), 2024-03-30

6 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Many fixes to crashes, assertions, and hangs | **Nothing**: *library types* |
| Binary type family aliases now have a default parameter | **Nothing**: *modules* |
| Added a debug check for unsolved types escaping the constraint solver | **Nothing**: *checker* |
| Overloaded functions are no longer inferred | **Nothing**: *checker* |
| Unification creates additional subtyping constraints for blocked types | **Nothing**: *checker* |
| Attempt to guess the result type for type families that are too large to resolve timely | **Nothing**: *checker* |

### [0.620](https://github.com/luau-lang/luau/releases/tag/0.620), 2024-04-05

4 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Many more fixes to crashes, assertions, and hangs | **Nothing**: *library types* |
| Annotated locals now countermand the inferred types of locals, meaning that for a type `type MyType = number \| string`, `local foo : MyType = 5` behaves the same as `local foo = 5 :: MyType`, where before, foo would b… | **Nothing**: *checker* |
| Type Normalization now respects resource limits. | **Nothing**: *checker* |
| Subtyping between classes and cyclic tables now supported | **Nothing**: *checker* |

### [0.621](https://github.com/luau-lang/luau/releases/tag/0.621), 2024-04-12

9 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Support for new 'require by string' RFC with relative paths and aliases in now enabled in Luau REPL application | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| Fixed assertion failure on generic table keys (`[expr] = value`) | **Nothing**: *library types* |
| Fixed an issue with type substitution traversing into the substituted parts during type instantiation | **Nothing**: *checker* |
| Fixed crash in union simplification when that union contained uninhabited unions and other types inside | **Nothing**: *editor* |
| Union types in binary type families like `add<a \| b, c>` are expanded into `add<a, c> \| add<b, c>` to handle | **Nothing**: *checker* |
| Added handling for type family solving creating new type families | **Nothing**: *checker* |
| Fixed a bug with normalization operation caching types with unsolved parts | **Nothing**: *checker* |
| Tables with uninhabited properties are now simplified to `never` | **Nothing**: *checker* |
| Fixed failures found by fuzzer | **Nothing**: *checker* |

### [0.622](https://github.com/luau-lang/luau/releases/tag/0.622), 2024-04-19

11 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improved the actual message for the type errors for `cannot call non-function` when attempting to call a union of functions/callable tables. The error now correctly explains the issue is an inability to determine the… | **Nothing**: *checker* |
| Clean up minimally-used or unused constraints in the constraint solver (`InstantiationConstraint`, `SetOpConstraint`, `SingletonOrTopTypeConstraint`). | **Nothing**: *checker* |
| Add a builtin `singleton` type family to replace `SingletonOrTopTypeConstraint` when inferring refinements. | **Nothing**: *checker* |
| Fixed a crash involving type path reasoning by recording when type family reduction has taken place in the path. | **Nothing**: *checker* |
| Improved constraint ordering by blocking on unreduced types families that are not yet proven uninhabitable. | **Nothing**: *checker* |
| Improved the handling of `SetIndexerConstraints` for both better inference quality and to resolve crashes. | **Nothing**: *checker* |
| Fix a crash when normalizing cyclic unions of intersections. | **Nothing**: *checker* |
| Fix a crash when normalizing an intersection with the negation of `unknown`. | **Nothing**: *checker* |
| Fix a number of crashes caused by missing `follow` calls on `TypeId`s. | **Nothing**: *checker* |
| Changed type family reduction to correctly use a semantic notion of uninhabited types, rather than checking for `never` types specifically. | **Nothing**: *checker* |
| Refactor the `union` and `intersect` type families to be variadic. | **Nothing**: *checker* |

### [0.623](https://github.com/luau-lang/luau/releases/tag/0.623), 2024-04-25

8 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Unification of two fresh types no longer binds them together. | **Nothing**: *checker* |
| Replaced uses of raw `emplace` with `emplaceType` to catch cyclic bound types when they are created. | **Nothing**: *checker* |
| `SetIndexerConstraint` is blocked until the indexer result type is not blocked. | **Nothing**: *checker* |
| Fix a case where a blocked type got past the constraint solver. | **Nothing**: *tools* |
| Searching for free types should no longer traverse into `ClassType`s. | **Nothing**: *checker* |
| Fix a corner case that could result in the non-testable type `~{}`. | **Nothing**: *checker* |
| Fix incorrect flagging when `any` was a parameter of some checked function in nonstrict type checker. | **Nothing**: *checker* |
| `IterableConstraint` now consider tables without `__iter` to be iterables. | **Nothing**: *checker* |

### [0.624](https://github.com/luau-lang/luau/releases/tag/0.624), 2024-05-03

3 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Globals can be type-stated, but only if they are already in scope | **Nothing**: *checker* |
| Fix a stack overflow that could occur when normalizing certain kinds of recursive unions of intersections (of unions of intersections...) | **Nothing**: *checker* |
| Fix an assertion failure that would trigger when the __iter metamethod has a bad signature | **Nothing**: *library types* |

### [0.625](https://github.com/luau-lang/luau/releases/tag/0.625), 2024-05-10

4 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix an issue with inhabitance testing of tables with cyclic properties | **Nothing**: *checker* |
| Preserve error suppression during type unification | **Nothing**: *checker* |
| Overhaul type reference counting in the constraint solver | **Nothing**: *checker* |
| Other miscellaneous constraint ordering fixes | **Nothing**: *checker* |

### [0.626](https://github.com/luau-lang/luau/releases/tag/0.626), 2024-05-16

4 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed crash in numeric binary operation type families | **Nothing**: *checker* |
| Results of an indexing operation are now comparable to `nil` without a false positive error | **Nothing**: *checker* |
| Fixed a crash when a type that failed normalization was accessed | **Nothing**: *checker* |
| Iterating on a free value now implies that it is iterable | **Nothing**: *checker* |

### [0.627](https://github.com/luau-lang/luau/releases/tag/0.627), 2024-05-26

4 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improved error messages for type families to describe what's wrong in more detail, and ideally without using the term `type family` at all. | **Nothing**: *checker* |
| Change `boolean` and `string` singletons in type checking to report errors to the user when they've gotten an impossible type (indicating a type error from their context). | **Nothing**: *checker* |
| Split debugging flags for type family reduction (`DebugLuauLogTypeFamilies`) from general solver logging (`DebugLuauLogSolver`). | **Nothing**: *checker* |
| Improve type simplification to support patterns like `(number \| string) \| (string \| number)` becoming `number \| string`. | **Nothing**: *checker* |

### [0.628](https://github.com/luau-lang/luau/releases/tag/0.628), 2024-05-31

6 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Assignments have been completely reworked to fix a case of cyclic constraint dependency | **Nothing**: *checker* |
| When indexing, if the fresh type's upper bound already contains a compatible indexer, do not add another upper bound | **Nothing**: *checker* |
| Distribute type arguments over all type families sans `eq`, `keyof`, `rawkeyof`, and other internal type families | **Nothing**: *checker* |
| Fix a case where `buffers` component weren't read in two places (fixes #1267) | **Nothing**: *checker* |
| Fix a case where things that constitutes a strong ref were slightly incorrect | **Nothing**: *checker* |
| Fix a case where constraint dependencies weren't setup wrt `for ... in` statement | **Nothing**: *checker* |

### [0.629](https://github.com/luau-lang/luau/releases/tag/0.629), 2024-06-07

3 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Implemented parsing logic for attributes | **Nothing here**: attributes exist so `@native` can mark one function; whether Anvil should write `@native` per function is speed, weighed in luau-runtime.md |
| Further improvement to the assignment inference logic | **Nothing**: *checker* |
| Fix many bugs surrounding constraint dispatch order | **Nothing**: *checker* |

### [0.630](https://github.com/luau-lang/luau/releases/tag/0.630), 2024-06-14

6 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Parser now supports leading `\|` or `&` when declaring `Union` and `Intersection` types (#1286) | **Nothing now**: *type form* |
| We now support parsing of attributes on functions as described in the [rfc](https://github.com/luau-lang/rfcs/pull/30) | **Nothing here**: attributes exist so `@native` can mark one function; whether Anvil should write `@native` per function is speed, weighed in luau-runtime.md |
| Many fixes in the new solver for crashes and instability | **Nothing**: *checker* |
| Refinements now use simplification and not normalization in a specific case of two tables | **Nothing**: *checker* |
| Assume that compound assignments do not change the type of the left-side operand | **Nothing**: *editor* |
| Fix error that prevented Class Methods from being overloaded | **Nothing**: *checker* |

### [0.631](https://github.com/luau-lang/luau/releases/tag/0.631), 2024-06-20

4 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Added lint warning for using redundant `@native` attributes on functions inside a `--!native` module | **Nothing**: *editor* |
| Improved typechecking speed in old solver for modules with large types | **Nothing**: *checker* |
| Fixed the length type function sealing the table prematurely | **Nothing**: *checker* |
| Fixed crashes caused by general table indexing expressions | **Nothing**: *checker* |

### [0.632](https://github.com/luau-lang/luau/releases/tag/0.632), 2024-06-28

8 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix #1137 by appropriately retaining additional metadata from definition files throughout the type system. | **Nothing**: *definitions* |
| Improve Frontend for LSPs by appropriately allowing the cancellation of typechecking while running its destructor. | **Nothing**: *editor* |
| Added support for the `rawget` type function. | **Nothing**: *library types* |
| Reduced overall static memory usage of builtin type functions. | **Nothing**: *checker* |
| Fixed a crash where visitors could mutate a union or intersection type and fail to invalidate iteration over them in doing so. | **Nothing**: *checker* |
| Revised autocomplete functionality to not rely on a separate run of the type solver when using the new solver. | **Nothing**: *editor* |
| Implemented a more relaxed semantic rule for casting. | **Nothing**: *tools* |
| Fixed some smaller crashes in the new solver. | **Nothing**: *checker* |

### [0.633](https://github.com/luau-lang/luau/releases/tag/0.633), 2024-07-08

6 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Mostly stability and bugfixes with the new solver. | **Nothing**: *checker* |
| Typechecking with the new solver should respect the no-check hot comment. | **Nothing**: Anvil writes no `--!nocheck`; checked on 0.750 below ("Studio's checks on Anvil's output") that its output gets no type errors without it |
| Record type alias locations and property locations of table assignments | **Nothing**: *tools* |
| Maintain location information for exported table types | **Nothing**: *checker* |
| Stability fixes for normalization | **Nothing**: *checker* |
| Report internal constraint solver errors. | **Nothing**: *checker* |

### [0.634](https://github.com/luau-lang/luau/releases/tag/0.634), 2024-07-12

6 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Performance improvement in the old solver | **Nothing**: *checker* |
| Bugfixes in the new solver | **Nothing**: *checker* |
| Mark types that do not need instantiation when being exported to prevent unnecessary work from being done | **Nothing**: *checker* |
| Refactored instances of "type family" with "type function" | **Nothing**: *checker* |
| Index-out-of-bounds bug fix in the resolution resolver | **Nothing**: *checker* |
| Subtyping reasonings are merged only if all failed | **Nothing**: *checker* |

### [0.635](https://github.com/luau-lang/luau/releases/tag/0.635), 2024-07-19

6 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Bugfixes in the new solver | **Nothing**: *checker* |
| Equality graphs(E-Graphs) data structures were added | **Nothing**: *checker* |
| Refactored even more instances of "type family" with "type function" | **Nothing**: *checker* |
| `table.insert` no longer spuriously warns while selecting an overload for reasonable arguments. | **Nothing**: *library types* |
| Add time tracing for the new solver | **Nothing**: *checker* |
| Miscellaneous fixes to unit tests | **Nothing**: *checker* |

### [0.636](https://github.com/luau-lang/luau/releases/tag/0.636), 2024-07-26

4 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Telemetry support for usage of any type in old/new solver | **Nothing**: *checker* |
| Bug fixes and flag removals with the new solver | **Nothing**: *checker* |
| Fixed constraint ordering bug to infer types more accurately | **Nothing**: *checker* |
| Improved inferring a call to `setmetatable()` | **Nothing**: *library types* |

### [0.637](https://github.com/luau-lang/luau/releases/tag/0.637), 2024-08-02

5 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| More bug fixes / test case fixes in the new solver | **Nothing**: *checker* |
| More precise telemetry collection of `any` types | **Nothing**: *checker* |
| Simplification of two completely disjoint tables combines them into a single table that inherits all properties / indexers | **Nothing**: *checker* |
| Refining a `never & <anything>` does not produce type family types nor constraints | **Nothing**: *checker* |
| Silence "inference failed to complete" error when it is the only error reported | **Nothing**: *checker* |

### [0.638](https://github.com/luau-lang/luau/releases/tag/0.638), 2024-08-09

5 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| New Solver | **Nothing**: *summary* |
| Fix some type inference issues surrounding updates to upvalues eg | **Nothing**: *checker* |
| User-defined type function progress | **Nothing**: *checker* |
| Bugfixes for normalization of negated class types. eg `SomeClass & (class & ~SomeClass)` | **Nothing**: *checker* |
| Fixes to subtyping between tables and the top `table` type. | **Nothing**: *checker* |

### [0.639](https://github.com/luau-lang/luau/releases/tag/0.639), 2024-08-16

4 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Variety of bugfixes in the new solver | **Nothing**: *checker* |
| Fix an issue where we would hit a recursion limit when applying long chains of type refinements. | **Nothing**: *checker* |
| Weaken the types of `table.freeze` and `table.clone` in the new solver so we can accept common code patterns like `local a = table.freeze({x=5, x=0})` at the expense of accepting code like `table.freeze(true)`. | **Nothing**: *library types* |
| Don't warn when the # operator is used on a value of type never | **Nothing**: *checker* |

### [0.640](https://github.com/luau-lang/luau/releases/tag/0.640), 2024-08-23

5 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed many of the false positive errors in indexing of table unions and table intersections | **Nothing**: *checker* |
| It is now possible to run custom checks over Luau AST during typechecking by setting `customModuleCheck` in `FrontendOptions` | **Nothing**: *tools* |
| `error` type now behaves as the bottom type during subtyping checks | **Nothing**: *checker* |
| Fixed the scope that is used in subtyping with generic types | **Nothing**: *checker* |
| Fixed `astOriginalCallTypes` table often used by LSP to match the old solver | **Nothing**: *editor* |

### [0.641](https://github.com/luau-lang/luau/releases/tag/0.641), 2024-08-30

5 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Rename flag to enable new solver from `DebugLuauDeferredConstraintResolution` to `LuauSolverV2` | **Nothing**: *checker* |
| Added support for magic functions for the new type checker (as opposed to the type inference component) | **Nothing**: *checker* |
| Improved handling of `string.format` with magic function improvements | **Nothing**: *library types* |
| Cleaning up some of the reported errors by the new type checker | **Nothing**: *checker* |
| Minor refactoring of `TypeChecker2.cpp` that happens to make the diff very hard to read. | **Nothing**: *checker* |

### [0.642](https://github.com/luau-lang/luau/releases/tag/0.642), 2024-09-06

1 language and type item; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| The type functions `keyof` and `index` now also walk the inheritance chain when they are used on class types like Roblox instances. | **Nothing**: *checker* |

### [0.643](https://github.com/luau-lang/luau/releases/tag/0.643), 2024-09-13

2 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| We now unconditionally generalize functions with explicit generics | **Nothing**: *checker* |
| Bugfixes for how we run builtin tests | **Nothing**: *checker* |

### [0.644](https://github.com/luau-lang/luau/releases/tag/0.644), 2024-09-20

7 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| In this update we improve overall stability of the new type solver and address some type inference issues with it. If you use the new solver and want to use all new fixes included in this release, you have to referenc… | **Nothing**: *summary* |
| Fixed a debug assertion failure in autocomplete (Fixes #1391) | **Nothing**: *editor* |
| Fixed type function distribution issue which transformed `len<>` and `unm<>` into `not<>` (Fixes #1416) | **Nothing**: *checker* |
| Placed a limit on the possible normalized table intersection size as a temporary measure to avoid hangs and out-of-memory issues for complex type refinements | **Nothing**: *checker* |
| Internal recursion limits are now respected in the subtyping operations and in autocomplete, to avoid stack overflow crashes | **Nothing**: *editor* |
| Fixed false positive errors on assignments to tables whose indexers are unions of strings | **Nothing**: *checker* |
| Fixed memory corruption crashes in subtyping of generic types containing other generic types in their bounds | **Nothing**: *checker* |

### [0.645](https://github.com/luau-lang/luau/releases/tag/0.645), 2024-09-27

6 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| In this update, we continue to improve the overall stability of the new type solver. We're also shipping some early bits of two new features, one of the language and one of the analysis API: user-defined type function… | **Nothing**: *summary* |
| Fix a crash where scopes are incorrectly accessed cross-module after they've been deallocated by appropriately zeroing out associated scope pointers for free types, generic types, table types, etc. | **Nothing**: *checker* |
| Fix a crash where we were incorrectly caching results for bound types in generalization. | **Nothing**: *checker* |
| Eliminated some unnecessary intermediate allocations in the constraint solver and type function infrastructure. | **Nothing**: *tools* |
| Built some initial groundwork for an incremental typecheck API for use by language servers. | **Nothing**: *editor* |
| Built an initial technical preview for [user-defined type functions](https://rfcs.luau-lang.org/user-defined-type-functions.html), more work still to come (including calling type functions from other type functions),… | **Nothing now**: *type form* |

### [0.646](https://github.com/luau-lang/luau/releases/tag/0.646), 2024-10-04

9 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix some cases where documentation symbols would not be available when mouseovering at certain positions in the code | **Nothing**: *checker* |
| Scaffolding to help embedders have more control over how `typeof(x)` refines types | **Nothing**: *library types* |
| Refinements to require-by-string semantics. See https://github.com/luau-lang/rfcs/pull/56 for details. | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| Fix many crashes (thanks you for your bug reports!) | **Nothing**: *checker* |
| Type functions can now call each other | **Nothing now**: *type form* |
| Type functions all evaluate in a single VM. This should improve typechecking performance and reduce memory use. | **Nothing**: *checker* |
| `export type function` is now forbidden and fails with a clear error message | **Nothing now**: *type form* |
| Type functions that access locals in the surrounding environment are now properly a parse error | **Nothing**: *parser* |
| You can now use `:setindexer(types.never, types.never)` to delete an indexer from a table type. | **Nothing**: *checker* |

### [0.647](https://github.com/luau-lang/luau/releases/tag/0.647), 2024-10-11

4 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix an old solver crash that occurs in the presence of cyclic `requires()` | **Nothing**: *checker* |
| Improvements to Luau user-defined type function library | **Nothing**: *library types* |
| Avoid asserting on unexpected metatable types | **Nothing**: *library types* |
| Properties in user defined type functions should have a consistent iteration order - in this case it is insertion ordering | **Nothing**: *checker* |

### [0.648](https://github.com/luau-lang/luau/releases/tag/0.648), 2024-10-18

4 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `FileResolver` can provide an implementation of `getRequireSuggestions` to provide auto-complete suggestions for require-by-string | **Nothing**: *editor* |
| In user-defined type functions, `readproperty` and `writeproperty` will return `nil` instead of erroring if property is not found | **Nothing**: *checker* |
| Fixed incorrect scope of variadic arguments in the data-flow graph | **Nothing**: *checker* |
| Fixed multiple assertion failures | **Nothing**: *library types* |

### [0.649](https://github.com/luau-lang/luau/releases/tag/0.649), 2024-10-25

8 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Further progress on the analysis API for fragment type inference | **Nothing**: *editor* |
| Fixed a type normalization bug where intersections ignored resource limits (both solvers) | **Nothing**: *checker* |
| Type normalization tracks cyclic pairs of types during inhabitance checks | **Nothing**: *library types* |
| Fixed an old-solver bug where Unifier might not live long enough | **Nothing**: *checker* |
| table.freeze has typestating support and marks all properties read-only (indexers later) | **Nothing**: *library types* |
| Fixed #1453: missing arity check for string.format | **Nothing**: *library types* |
| Fixed a crash during editing caused by invalid AST states | **Nothing**: *tools* |
| Fixed a crash in type simplification caused by missing follow calls | **Nothing**: *checker* |

### [0.650](https://github.com/luau-lang/luau/releases/tag/0.650), 2024-11-01

5 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| It used to be the case that a module's result type would unconditionally be inferred to be `any` if it imported any module that participates in any import cycle. This is now fixed. New Solver | **Nothing**: *checker* |
| Improve inference of `table.freeze`: We now infer read-only properties on tables after they have been frozen. | **Nothing**: *library types* |
| Fix a bug in user-defined type functions where table properties could be lost if the table had a metatable | **Nothing**: *checker* |
| Reset the random number seed for each evaluation of a type function | **Nothing**: *checker* |
| We now retry subtyping arguments if it failed due to hidden variadics. | **Nothing**: *checker* |

### [0.651](https://github.com/luau-lang/luau/releases/tag/0.651), 2024-11-08

5 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fragment Autocomplete: a new API allows for type checking a small fragment of code against an existing file, significantly speeding up autocomplete performance in large files. | **Nothing**: *editor* |
| E-Graphs have landed: this is an ongoing approach to make the new type solver simplify types in a more consistent and principled manner, based on similar work (see: https://egraphs-good.github.io/). | **Nothing**: *checker* |
| Adds support for exporting / local user type functions (previously they were always exported). | **Nothing now**: *type form* |
| Fixes a set of bugs in which the new solver will fail to complete inference for simple expressions with just literals and operators. | **Nothing**: *checker* |
| Fixes a bug in which whether two `Luau::Symbol`s are equal depends on whether the new solver is enabled. | **Nothing**: *checker* |

### [0.652](https://github.com/luau-lang/luau/releases/tag/0.652), 2024-11-15

4 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Add support for mixed-mode type checking, which allows modules checked in the old type solver to be checked and autocompleted by the new one. | **Nothing**: *editor* |
| Generalize `RequireResolver` to support require-by-string semantics in `luau-analyze`. | **Nothing**: *modules* |
| Fix a bug in incremental autocomplete where `DefId`s associated with index expressions were not correctly picked up. | **Nothing**: *editor* |
| Fix a bug that prevented "complex" types in generic parameters (for example, `local x: X<(() -> ())?>`). | **Nothing**: *checker* |

### [0.653](https://github.com/luau-lang/luau/releases/tag/0.653), 2024-11-22

3 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed a bug preventing consistent recovery from parse errors in table types. | **Nothing**: *parser* |
| Allow fragment autocomplete to handle cases like the automatic insertion of parens, keywords, strings, etc., while maintaining a correct relative positioning | **Nothing**: *editor* |
| Allow for `nil` assignment to tables and classes with indexers | **Nothing**: *checker* |

### [0.654](https://github.com/luau-lang/luau/releases/tag/0.654), 2024-12-02

4 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix parser hang when a separator is used between Luau class declaration properties | **Nothing**: a parser hang in definition files, which Anvil does not write |
| Provide properties and metatable for built-in vector type definition to fix type errors | **Nothing**: *editor* |
| Fix Fragment Autocomplete to ensure correct parentheses insertion behavior. | **Nothing**: *editor* |
| Add support for 'thread' and 'buffer' primitive types in user-defined type functions | **Nothing now**: *type form* |

### [0.655](https://github.com/luau-lang/luau/releases/tag/0.655), 2024-12-13

8 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Type functions should be able to signal whether or not irreducibility is due to an error | **Nothing**: *checker* |
| Do not generate extra expansion constraint for uninvoked user-defined type functions | **Nothing**: *checker* |
| Print in a user-defined type function reports as an error instead of logging to stdout | **Nothing**: *checker* |
| Many e-graphs bugfixes and performance improvements | **Nothing**: *checker* |
| Many general bugfixes and improvements to the new solver as a whole | **Nothing**: *checker* |
| Fixed issue with used-defined type functions not being able to call each other | **Nothing**: *checker* |
| Infer types of globals under new type solver | **Nothing**: *checker* |
| Miscellaneous fixes to make interop with the old solver better | **Nothing**: *editor* |

### [0.656](https://github.com/luau-lang/luau/releases/tag/0.656), 2025-01-10

3 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Track free types interior to a block of code on `Scope`, which should reduce the number of free types that remain un-generalized after type checking is complete (e.g.: less errors like… | **Nothing**: *checker* |
| Fragment autocomplete now does *not* provide suggestions within comments (matching non-fragment autocomplete behavior). | **Nothing**: *editor* |
| Autocomplete now respects iteration and recursion limits (some hangs will now early exit with a "unification too complex error," some crashes will now become internal complier exceptions). | **Nothing**: *editor* |

### [0.657](https://github.com/luau-lang/luau/releases/tag/0.657), 2025-01-17

5 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Add support for generics in user-defined type functions ([RFC](https://rfcs.luau.org/support-for-generic-function-types-in-user-defined-type-functions.html)). | **Nothing now**: *type form* |
| Provide a definition of `math.lerp` to the typechecker. | **Nothing**: *editor* |
| Implement error suppression in `string.format`. | **Nothing**: *library types* |
| Fixes #1587. | **Nothing**: *checker* |
| Ensure function call discriminant types are always filled when resolving `FunctionCallConstraint`. | **Nothing**: *checker* |

### [0.658](https://github.com/luau-lang/luau/releases/tag/0.658), 2025-01-24

8 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Allow types of tables to diverge after using `table.clone` (fixes #1617). | **Nothing**: *library types* |
| Fix a crash when suggesting autocomplete after encountering parsing errors. | **Nothing**: *editor* |
| Luau now retains the DFGs of typechecked modules. | **Nothing**: *checker* |
| We've made a change to the API used to define magic functions. Previously, we had a set of function pointers on each `FunctionType` that would be invoked by the type inference engine at the correct point. The problem… | **Nothing**: *tools* |
| `FunctionType::magicFunction` is now `MagicFunction::handleOldSolver` | **Nothing**: *checker* |
| `FunctionType::dcrMagicFunction` is now `MagicFunction::infer` | **Nothing**: *checker* |
| `FunctionType::dcrMagicRefinement` is now `MagicFunction::refine` | **Nothing**: *checker* |
| `FunctionType::dcrMagicTypeCheck` is now `MagicFunction::typeCheck` https://github.com/luau-lang/luau/compare/0.657...0.658 | **Nothing**: *checker* |

### [0.659](https://github.com/luau-lang/luau/releases/tag/0.659), 2025-01-31

3 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Crashes related to duplicate keys in table literals, fragment AC crashes, and potential hash collisions in the StringCache. | **Nothing**: *editor* |
| We now handle user-defined type functions as opaque and track interior free table types. | **Nothing**: *checker* |
| Require-by-string path resolution was simplified. https://github.com/luau-lang/luau/compare/0.658...0.659 | **Nothing**: *modules* |

### [0.660](https://github.com/luau-lang/luau/releases/tag/0.660), 2025-02-07

8 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This release introduces initial work on a Roundtrippable AST for Luau, and numerous fixes to the new type solver, runtime, and fragment autocomplete. | **Nothing**: *summary* |
| To support tooling around source code transformations, we are extending the parser to retain source information so that we can re-emit the initial source code exactly as the author wrote it. We have made numerous chan… | **Nothing**: *tools* |
| Implement `setmetatable` and `getmetatable` type functions. | **Nothing**: *library types* |
| Fix handling of nested and recursive union type functions to prevent the solver from getting stuck. | **Nothing**: *checker* |
| Free types in both old and new solver now have an upper and lower bound to resolve mixed mode usage of the solvers in fragment autocomplete. | **Nothing**: *editor* |
| Fix infinite recursion during normalization of cyclic tables. | **Nothing**: *checker* |
| Add normalization support for intersections of subclasses with negated superclasses. | **Nothing**: *checker* |
| Add test and bugfixes to fragment autocomplete. | **Nothing**: *editor* |

### [0.661](https://github.com/luau-lang/luau/releases/tag/0.661), 2025-02-14

10 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Additional logging enabled for fragment autocomplete. | **Nothing**: *editor* |
| Add a new `AstNode`, `AstGenericType` | **Nothing**: *tools* |
| Retain source information for `AstExprTypeAssertion` | **Nothing**: *tools* |
| New non-strict mode will report unknown symbol errors, e.g | **Nothing for Anvil**: new nonstrict mode reports unknown names in Studio, which eases pain 2 for Luau writers; Anvil names no unknown global (checked below) |
| Fixed a bug where new non-strict mode failed to visit large parts of the program. | **Nothing**: *checker* |
| We now infer the types of unnanotated local variables in statements with multiple assignments, e.g. `local x: "a", y, z = "a", f()` | **Nothing**: *checker* |
| Fixed bugs in constraint dispatch ordering. | **Nothing**: *checker* |
| Fixed a bug that caused an infinite loop between `Subtyping`, `OverloadResolution`, and `Type Function Reduction`, by preventing calls to `Type Function Reduction` being re-entrant. | **Nothing**: *checker* |
| Fixed a crash in bidirectional type inference caused by asserting read and write properties on a type that was readonly. | **Nothing**: *library types* |
| Miscellaneous small bugfixes for the new solver. https://github.com/luau-lang/luau/compare/0.660...0.661 ---- | **Nothing**: *checker* |

### [0.662](https://github.com/luau-lang/luau/releases/tag/0.662), 2025-02-21

11 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This update brings improvements to the new type solver, roundtrippable AST parsing mode and closes multiple issues reported in this repository. | **Nothing**: *summary* |
| `require` dependency tracing for non-string requires now supports `()` groups in expressions and types as well as an ability to type annotate a value with a `typeof` of a different module path | **Nothing**: *modules* |
| Fixed rare misaligned memory access in Compiler/Typechecker on 32 bit platforms (Closes #1572) | **Nothing**: *checker* |
| Fixed crash/UB in subtyping of type packs (Closes #1449) | **Nothing**: *checker* |
| Fixed incorrect type errors when calling `debug.info` (Closes #1534 and Resolves #966) | **Nothing**: *library types* |
| Fixed incorrect boolean and string equality comparison result in user-defined type functions (Closes #1623) | **Nothing**: *checker* |
| Fixed incorrect class types being produced in user-defined type functions when multiple classes share the same name (Closes #1639) | **Nothing**: *checker* |
| Improved bidirectional typechecking for table literals containing elements that have not been solved yet (Closes #1641) | **Nothing**: *checker* |
| Added source information for `AstStatTypeAlias` | **Nothing**: *tools* |
| Fixed an issue with `AstTypeGroup` node (added in #1643) producing invalid AST json. Contained type is now named 'inner' instead of 'type' | **Nothing**: *tools* |
| Fixed end location of the `do ... end` statement | **Nothing**: *checker* |

### [0.663](https://github.com/luau-lang/luau/releases/tag/0.663), 2025-02-28

12 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hey folks, another week means another Luau release! This one features a number of bug fixes in the New Type Solver including improvements to user-defined type functions and a bunch of work to untangle some of the outs… | **Nothing**: *summary* |
| Fix a bug in user-defined type functions where `print` would incorrectly insert `\1` a number of times. | **Nothing**: *checker* |
| Fix a bug where attempting to refine an optional generic with a type test will cause a false positive type error (fixes #1666) | **Nothing**: *checker* |
| Fix a bug where the `refine` type family would not skip over `*no-refine*` discriminants (partial resolution for #1424) | **Nothing**: *checker* |
| Fix a constraint solving bug where recursive function calls would consistently produce cyclic constraints leading to incomplete or inaccurate type inference. | **Nothing**: *checker* |
| Implement `readparent` and `writeparent` for class types in user-defined type functions, replacing the incorrectly included `parent` method. | **Nothing**: *checker* |
| Add initial groundwork (under a debug flag) for eager free type generalization, moving us towards further improvements to constraint solving incomplete errors. | **Nothing**: *checker* |
| Ease up some assertions to improve stability of mixed-mode use of the two type solvers (i.e. using Fragment Autocomplete on a type graph originally produced by the old type solver) | **Nothing**: *editor* |
| Resolve a bug with type compatibility checks causing internal compiler errors in autocomplete. | **Nothing**: *editor* |
| Improve the accuracy of the roundtrippable AST parsing mode by correctly placing closing parentheses on type groupings. | **Nothing**: *tools* |
| Add a getter for `offset` in the Lexer by @aduermael in #1688 | **Nothing**: *tools* |
| Add a second entry point to the parser to parse an expression, `parseExpr` | **Nothing**: *tools* |

### [0.664](https://github.com/luau-lang/luau/releases/tag/0.664), 2025-03-07

11 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| As always, a weekly Luau update! This week we have further improvements to new type solver, fixing a few of the popular issues reported. The fragment autocomplete is even more stable and we believe it's ready for broa… | **Nothing**: *summary* |
| Fixed data race when multi-threaded typechecking is used, appearing as a random crash at the end of typechecking | **Nothing**: *checker* |
| AST data is now available from `Luau::Module` | **Nothing**: *tools* |
| Fixed type refinements made by function calls which could attach `nil` as an option of a type before (Fixes #1528) | **Nothing**: *checker* |
| Improved bidirectional typechecking in tables (Fixes #1596) | **Nothing**: *checker* |
| Fixed normalization of negated types | **Nothing**: *checker* |
| `getmetatable()` on `any` type should no longer report an error | **Nothing**: *library types* |
| Fixed auto-complete suggestions being provided inside multiline comments | **Nothing**: *editor* |
| Fixed an assertion failure that could happen when old type solver was used | **Nothing**: *editor* |
| Fixed issues with missing suggestions when multiple statements are on the same line | **Nothing**: *editor* |
| Fixed memory safety issues | **Nothing**: *editor* |

### [0.665](https://github.com/luau-lang/luau/releases/tag/0.665), 2025-03-14

7 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This release exposes a generalized implementation of require-by-string's autocomplete logic. `FileResolver` can now be optionally constructed with a `RequireSuggester`, which provides an interface for converting a giv… | **Nothing**: *editor* |
| Fixed a source of potential `Luau::follow detected a Type cycle` internal compiler exceptions when assigning a global to itself. | **Nothing**: *checker* |
| Fixed an issue whereby `*no-refine*` (a type which should not be visible at the end of type checking) was not being properly elided, causing inference of class-like tables to become unreadable / induce crashes in auto… | **Nothing**: *editor* |
| Fixed a case of incomplete constraint solving when performing basic math in a loop | **Nothing**: *checker* |
| Fixed several crashes related to not properly filling in scope information for the fragments | **Nothing**: *editor* |
| Fixed a source of memory corruption by isolating the return type of a fragment when it is type checked. | **Nothing**: *editor* |
| Improved performance by opting not to clone persistent types for the fragment (e.g.: built in types) | **Nothing**: *editor* |

### [0.666](https://github.com/luau-lang/luau/releases/tag/0.666), 2025-03-21

10 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Add typechecking and autocomplete support for user-defined type functions! | **Nothing**: *editor* |
| Improve the display of type paths, making type mismatch errors far more human-readable. | **Nothing**: *checker* |
| Enhance various aspects of the `index` type function: support function type metamethods, fix crashes involving cyclic metatables, and forward `any` types through the type function. | **Nothing**: *checker* |
| Fix incorrect subtyping results involving the `buffer` type. | **Nothing**: *checker* |
| Fix crashes related to typechecking anonymous functions in nonstrict mode. | **Nothing**: *checker* |
| Retain source information for type packs, functions, and type functions. | **Nothing**: *checker* |
| Introduce `AstTypeOptional` to differentiate `T?` from `T \| nil` in the AST. | **Nothing**: *tools* |
| Prevent the transpiler from advancing before tokens when the AST has errors. | **Nothing**: *tools* |
| Introduce demand-based cloning and better module isolation for fragment autocomplete, leading to a substantial speedup in performance. | **Nothing**: *editor* |
| Guard against recursive unions in `autocompleteProps`. | **Nothing**: *editor* |

### [0.667](https://github.com/luau-lang/luau/releases/tag/0.667), 2025-03-28

16 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This release includes an implementation of the `@deprecated` attribute proposed in [this RFC](https://rfcs.luau.org/syntax-attribute-functions-deprecated.html). It relies on the new type solver to propagate deprecatio… | **Nothing**: an attribute read by Luau's checker in Studio; an Anvil game is never checked there, and Anvil's own forms carry their own warnings |
| Add a limit for normalization of function types. | **Nothing**: *checker* |
| Fix type checker to accept numbers as concat operands (Fixes #1671). | **Nothing**: *checker* |
| Fix user-defined type functions failing when used inside type aliases/nested calls (Fixes #1738, Fixes #1679). | **Nothing**: *editor* |
| Improve constraint generation for overloaded functions (in part thanks to @vvatheus in #1694). | **Nothing**: *checker* |
| Improve type inference for indexers on table literals, especially when passing table literals directly as a function call argument. | **Nothing**: *checker* |
| Equate regular error type and intersection with a negation of an error type. | **Nothing**: *checker* |
| Avoid swapping types in 2-part union when RHS is optional. | **Nothing**: *checker* |
| Use simplification when doing `~nil` refinements. | **Nothing**: *checker* |
| `len<>` now works on metatables without `__len` function. | **Nothing**: *checker* |
| Retain source information for `AstTypeUnion` and `AstTypeIntersection`. | **Nothing**: *tools* |
| Print attributes on functions. | **Nothing**: *checker* |
| Allow types in indexers to begin with string literals by @jackdotink in #1750. | **Nothing**: *checker* |
| Evaluate user-defined type functions in ill-formed source code to provide autocomplete. | **Nothing**: *editor* |
| Fix the start location of functions that have attributes. | **Nothing**: *editor* |
| Implement better fragment selection. | **Nothing**: *editor* |

### [0.668](https://github.com/luau-lang/luau/releases/tag/0.668), 2025-04-04

9 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Update resolved types for singleton unions and intersections to avoid crashing when type checking type assertions. | **Nothing**: *library types* |
| Generalize free return type pack of a function type inferred at call site to ensure that the free type does not leak to another module. | **Nothing**: *checker* |
| Fix crash from cyclic indexers by reducing if possible or producing an error otherwise. | **Nothing**: *checker* |
| Fix handling of irreducible type functions to prevent type inference from failing. | **Nothing**: *checker* |
| Fix handling of recursive metatables to avoid infinite recursion. | **Nothing**: *checker* |
| Fix accidental capture of all exceptions in multi-threaded typechecking by converting all typechecking exceptions to `InternalCompilerError` and only capturing those. | **Nothing**: *tools* |
| Add a block based diff algorithm based on class index and span for re-typechecking. This reduces the granularity of fragment autocomplete to avoid flakiness when the fragment does not have enough type information. | **Nothing**: *editor* |
| Fix bugs arising from incorrect scope selection for autocompletion. | **Nothing**: *editor* |
| Store type alias location in `TypeFun` class to ensure it is accessible for exported types as part of the public interface. | **Nothing**: *tools* |

### [0.669](https://github.com/luau-lang/luau/releases/tag/0.669), 2025-04-11

8 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| We fixed a bug where large amounts of errors were being printed when deep intersections of unions error. | **Nothing**: *checker* |
| This release introduces the `Luau.Require` library, which exposes the runtime semantics of require-by-string, including support for the new `@self` alias described in [this RFC](https://github.com/luau-lang/rfcs/pull/… | **Nothing**: *modules* |
| We fixed a memory leak in fragment autocomplete! | **Nothing**: *editor* |
| We've found a infinite iteration error over a type pack. We added a way to detect this error and throw an `InternalCompileError` instead. | **Nothing**: *checker* |
| We fix `table.freeze` not accounting for the first argument not getting type stated. We fall back to regular inference instead. | **Nothing**: *library types* |
| We fix a crash in the old solver with `length_error`. | **Nothing**: *checker* |
| We fix a crash in the new solver stemming from generalization reentrancy. Now we correctly generalize interior free types that do not appear in a function signature. | **Nothing**: *checker* |
| We fix a nil refinement. (Fixes https://github.com/luau-lang/luau/issues/1687 and https://github.com/luau-lang/luau/issues/1451) | **Nothing**: *checker* |

### [0.670](https://github.com/luau-lang/luau/releases/tag/0.670), 2025-04-18

12 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week has been focused primarily on bugfixes, with a ton of usability improvements to the new solver, fragment autocomplete, and the concrete syntax tree project. | **Nothing**: *summary* |
| Fix a bug in simplification of types caused by combinatorial explosion of intersection and union types. | **Nothing**: *checker* |
| Fix a memory leak in fragment autocomplete | **Nothing**: *editor* |
| Improve the isolation of modules in fragment autocomplete | **Nothing**: *editor* |
| Throw errors when users define a type function with the name `typeof` | **Nothing**: *library types* |
| Continue to narrow intersection types which might be `never`. | **Nothing**: *checker* |
| Major rework of generalization continues - we are blazing a new path with eager + non-reentrant generalization and actively working to make these more performant and less error prone. | **Nothing**: *checker* |
| Improve the ability of `and/or` type functions to reduce, even when their arguments are generic. | **Nothing**: *checker* |
| Report arity mismatches for undersaturated calls with unknown parameters | **Nothing**: *checker* |
| Extends the new non-strict mode to report unknown symbols in types | **Nothing for Anvil**: the same, for names in types; eases pain 2 for Luau writers |
| Fix a crash caused by excessive stack usage during typechecking | **Nothing**: *checker* |
| Improvements to Concrete Syntax Tree location tracking for string table props. | **Nothing**: *tools* |

### [0.671](https://github.com/luau-lang/luau/releases/tag/0.671), 2025-04-25

12 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Internally rename `ClassType` to `ExternType`. In definition files, the syntax to define these types has changed to `declare extern type Foo with prop: type end` | **Nothing**: definition files are for embedders; Anvil types Roblox from Roblox's API dump and docs (compiler/roblox/README.md) |
| Add `luarequire_registermodule` to Luau.Require | **Nothing**: *modules* |
| Store return types as `AstTypePack*` on Ast nodes | **Nothing**: *tools* |
| Improve the logic that determines constraint dispatch ordering | **Nothing**: *checker* |
| Fix a crash in the type solver that arose when using multi-return functions with `string.format` | **Nothing**: *library types* |
| Fix https://github.com/luau-lang/luau/issues/1736 | **Nothing**: *checker* |
| Initial steps toward rethinking function generalization: | **Nothing**: *checker* |
| Instead of generalizing every type in a function all at once, we will instead generalize individual type variables once their bounds have been fully resolved. This will make it possible to properly interleave type fun… | **Nothing**: *checker* |
| Magic functions are no longer considered magical in cases where they are not explicitly called by the code. | **Nothing**: *checker* |
| The most prominent example of this is in `for..in` loops where the function call is part of the desugaring process. | **Nothing**: *checker* |
| Almost all magic functions work by directly inspecting the AST, so they can't work without an AST fragment anyway. | **Nothing**: *editor* |
| Further, none of the magic functions we have are usefully used in this way. | **Nothing**: *checker* |

### [0.672](https://github.com/luau-lang/luau/releases/tag/0.672), 2025-05-02

10 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hi there, folks! It's been another busy week in the type mines, trying to bring you all the very best type inference system we can. We've got a bunch of updates to large pain points across the new type solver, and our… | **Nothing**: *summary* |
| Fixes a bug in the CST tooling where the spacing on return type annotations for functions was not being printed correctly. | **Nothing**: *tools* |
| Resolves some issues with the JSON encoding of `AstGenericType` and `AstGenericTypePack` | **Nothing**: *tools* |
| Fixes a crash in the new non-strict mode when visiting function return types in incomplete ASTs (e.g. during editing). | **Nothing**: *tools* |
| Improves type simplification to support intersections of tables with extern types, resolving _one_ of the causes of frequent refinements unexpectedly leading to `never`. | **Nothing**: *checker* |
| Improves type inference to better understand diverging branches in functions, reducing false negatives where the type system fails to learn that a binding must now always be initialized. | **Nothing**: *checker* |
| Fixes a typo in the type definitions for user-defined function types where the `intersection` tag was misspelled. | **Nothing**: *checker* |
| Improves the overall accuracy of free type tracking during constraint solving, leading to better inference results overall. | **Nothing**: *checker* |
| Implements `types.optional` as a new library function for user-defined type functions to make it easier to union a type with `nil`. | **Nothing**: *library types* |
| Resolves a number of bugs caused by local type inference expanding the domain of upvalues | **Nothing**: *checker* |

### [0.673](https://github.com/luau-lang/luau/releases/tag/0.673), 2025-05-09

7 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix `proxyrequire` (see https://github.com/luau-lang/luau/pull/1804) | **Nothing**: *modules* |
| Replace contents API with new `loadname` API in Luau.Require | **Nothing**: *modules* |
| Fix a minor bug in the new incremental autocomplete engine: Properly suggest `else` and `elseif` if the cursor is currently within an `if` block. | **Nothing**: *editor* |
| Allow generics to be substituted for negation types when performing subtype tests | **Nothing**: *checker* |
| Crash fixes | **Nothing**: *checker* |
| Surface subtyping errors more consistently. | **Nothing**: *checker* |
| Avoid creating double-negation types (like `~~(false?)`) when generating constraints. | **Nothing**: *checker* |

### [0.674](https://github.com/luau-lang/luau/releases/tag/0.674), 2025-05-16

10 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Expose an optional `get_alias` API as an alternative to `get_config` in Luau.Require and Luau.RequireNavigator. | **Nothing**: *modules* |
| Avoid double reporting errors when erroneous arguments are provided to type functions. | **Nothing**: *checker* |
| Fix some instances of unresovable cyclic type functions in loops by only considering the first loop cycles. This results in some type inference inaccuracies when the type of a variable in loop through multiple iterati… | **Nothing**: *checker* |
| Better generalize free types that have meaningful lower and upper bounds, especially for table indexers. | **Nothing**: *checker* |
| Report more specific errors when assigning or returning table literal types, instead of citing the *entire* table type. | **Nothing**: *parser* |
| Inference for functions with generic type packs is greatly improved. | **Nothing**: *checker* |
| Fix some internal compiler exceptions when using type-stating functions like `table.freeze` in `if _ then _ else _` expressions and short circuiting binary operations. | **Nothing**: *library types* |
| More consistently simplify unions of primitive types, especially in array-like and dictionary-like tables. | **Nothing**: *checker* |
| Fix a crash when type checking an erroneous type alias containing `typeof` with a type assertion expression, as in: | **Nothing**: *checker* |
| Fix a crash when inferring the type of an index expression where the indexee is invalid (e.g. `nil`). | **Nothing**: *checker* |

### [0.675](https://github.com/luau-lang/luau/releases/tag/0.675), 2025-05-27

9 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Introduce `Frontend::parseModules` for parsing a group of modules at once. | **Nothing**: *tools* |
| Support chained function types in the CST. | **Nothing**: *tools* |
| Enable write-only table properties (described in [this RFC](https://rfcs.luau.org/property-writeonly.html)). | **Nothing now**: *type form* |
| Disable singleton inference for large tables to improve performance. | **Nothing**: *checker* |
| Fix a bug that occurs when we try to expand a type alias to itself. | **Nothing**: *checker* |
| Catch cancelation during the type-checking phase in addition to during constraint solving. | **Nothing**: *checker* |
| Fix stringification of the empty type pack: `()`. | **Nothing**: *tools* |
| Improve errors for calls being rejected on the primitive `function` type. | **Nothing**: *checker* |
| Rework generalization: We now generalize types as soon as the last constraint relating to them is finished. We think this will reduce the number of cases where type inference fails to complete and reduce the number of… | **Nothing**: *tools* |

### [0.676](https://github.com/luau-lang/luau/releases/tag/0.676), 2025-05-30

4 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Enable fragment autocomplete to do tagged union completion for modules typechecked in the old solver. | **Nothing**: *editor* |
| Fix false positives on generic type packs in non-strict mode. | **Nothing**: *checker* |
| Update type signature of `setmetatable` to be `<T, MT>(T, MT) -> setmetatable<T, MT>`. | **Nothing**: *library types* |
| Make local type aliases available in type functions. For example: | **Nothing**: *modules* |

### [0.677](https://github.com/luau-lang/luau/releases/tag/0.677), 2025-06-06

8 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week comes with many improvements to the new type solver and an important fix to the garbage collection to make it more robust in memory constrained scenarios. | **Nothing**: *summary* |
| Type refinements on external types should now work and should no longer normalize the type into `never` | **Nothing**: *checker* |
| Improved error reporting when `string.format` is used with a dynamic format string | **Nothing**: *library types* |
| Updated type signature of `getmetatable` library function to use the corresponding type function and produce better type inference | **Nothing**: *library types* |
| Restored a type mismatch error when converting function types with different number of generic parameters, like `() -> ()` into `<T>() -> ()` | **Nothing**: *checker* |
| Types resulting from compound assignments have been simplified, reducing cyclic type introduction and inference failures | **Nothing**: *checker* |
| Fixed function generic types leaking into tables during bidirectional type inference (Fixes #1808 and #1821 ) | **Nothing**: *checker* |
| Stability and performance improvements (Fixes #1860 ) | **Nothing**: *checker* |

### [0.678](https://github.com/luau-lang/luau/releases/tag/0.678), 2025-06-13

11 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| We've been hard at work fixing bugs in the new type solver and getting it ready to go! | **Nothing**: *summary* |
| Fix an issue that prevented eager generalization from working properly with OO styled code. | **Nothing**: *checker* |
| Avoid copying uninitialized memory in Luau attribute parsing | **Nothing**: *parser* |
| Improve type inference of unsealed tables. | **Nothing**: *checker* |
| This fixes https://github.com/luau-lang/luau/issues/1838 | **Nothing**: *checker* |
| and https://github.com/luau-lang/luau/issues/1859 | **Nothing**: *checker* |
| Infer potential singleton string keys in autocomplete when the expected index type is a union type. | **Nothing**: *editor* |
| Avoid creating cyclic types when reducing types of the form `t1 where t1 = refine<T, t1, Y>` | **Nothing**: *checker* |
| The type cloner now does the same thing for the new and old solvers. | **Nothing**: *checker* |
| Properly infer polarity (aka variance) for divergent table properties. (ie tables whose read type and write type are not the same) | **Nothing**: *checker* |
| Crash fixes. | **Nothing**: *checker* |

### [0.679](https://github.com/luau-lang/luau/releases/tag/0.679), 2025-06-20

5 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `Luau::shallowClone`'s last argument, whether to clone persistent (builtin) types, is now non-optional. | **Nothing**: *tools* |
| Refinements on properties of tables are now computed with a `read` table property. This resolves some issues around refining table properies and then trying to set them. Fixes #1344. Fixes #1651. | **Nothing**: *checker* |
| The type function `keyof` should respect the empty string as a property, as in: | **Nothing**: *checker* |
| Descend into literals to report subtyping errors for function calls: this both improves bidirectional inference and makes errors more specific. Before, the error reporting for a table with incorrect members passed to… | **Nothing**: *checker* |
| Fixes a case where intersecting two tables without any common properties would create `never`, instead of a table with both of their properties. | **Nothing**: *checker* |

### [0.680](https://github.com/luau-lang/luau/releases/tag/0.680), 2025-06-27

8 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week includes many changes to bring the behaviours of the Old and New Luau Type Solver more in line. | **Nothing for Anvil**: the two solvers agree more, which eases pain 3 for Luau writers; Anvil has one checker of its own |
| The old solver now stringifies tables identically to the new solver. Sealed tables are stringified as `{ ... }` and unsealed tables are represented by `{\| ... \|}`, regardless of your choice of solver. | **Nothing**: *tools* |
| Miscellaneous fixes to make the Luau Frontend able to dynamically toggle which solve is used. | **Nothing**: *checker* |
| Small fixes to reduce instances of nondeterminism of the New Type Solver. | **Nothing**: *checker* |
| Issue an error when a function that has multiple non-viable overloads is used. | **Nothing**: *checker* |
| Subtyping now returns more information about the generics for type inference to consume. | **Nothing**: *checker* |
| Stop stuck type-functions from blocking type inference. This should lead to fewer instances of 'type inference failed to complete'. | **Nothing**: *checker* |
| Fixed a bug where incremental autocomplete wouldn't be able to provide results directly on a required module script. `require(script.Module).{request completions here}` will now recommend the properties returned by th… | **Nothing**: *editor* |

### [0.681](https://github.com/luau-lang/luau/releases/tag/0.681), 2025-07-04

9 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Short week, so a slightly shorter release! This one has been focused on improving polish in fragment autocomplete and the new solver. | **Nothing**: *summary* |
| Fix a bug where we didn't infer self types correctly under bidirectional type inference. | **Nothing**: *checker* |
| Improve the memory consumption of the new solver by reducing the number of expensive allocations performed by `Substitution`. | **Nothing**: *checker* |
| The New non strict Mode shouldn't issue errors when we call checked functions with `never` values. | **Nothing**: *checker* |
| Extend the number of cases in which the new non strict mode can report unknown symbols. | **Nothing for Anvil**: more unknown names reported in nonstrict mode; eases pain 2 for Luau writers |
| Fix a bug where `and` and `or` expressions didn't correctly forward information computed by their operands. This should allow more programs using these expressions to complete typechecking correctly. | **Nothing**: *checker* |
| Small performance improvements for `Generalization` | **Nothing**: *checker* |
| Fragment autocomplete provides richer autofill information when typing `self.\|` | **Nothing**: *editor* |
| Fragment autocomplete now uses refinement information computed in the new solver to provide more accurate incremental completion. | **Nothing**: *editor* |

### [0.682](https://github.com/luau-lang/luau/releases/tag/0.682), 2025-07-11

3 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| The code for type functions has been re-organized: instead of _everything_ living in `TypeFunction.h` and `TypeFunction.cpp`, we now have separate files for the type function inference machinery (`TypeFunction.h`), de… | **Nothing**: *checker* |
| Refinements against `*no-refine*`, a sentinel type indicating that no refinements should occur, are now _always_ resolved, even if the target of the refinement would be otherwise pending, such as another type function. | **Nothing**: *checker* |
| Fixed autocomplete to prefer table property completion to string singleton completion. In the below example, the types associated with each member of `foo` will be displayed in autocomplete popups. | **Nothing**: *editor* |

### [0.683](https://github.com/luau-lang/luau/releases/tag/0.683), 2025-07-18

7 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hide errors in all solver modes (not just strict mode) if the only error is that type inference failed to complete. | **Nothing**: *editor* |
| Make various analysis components solver-agnostic (`setType`, `visit`, `Scope` methods). | **Nothing**: *checker* |
| Fix an issue where type inference may fail to complete when assigning a table's member to the table itself. | **Nothing**: *checker* |
| Fix a bug when accessing a table member on a local after the local is assigned to in an if-else block, loop, or other similar language construct. | **Nothing**: *checker* |
| Fixes #1914. | **Nothing**: *checker* |
| Fix type-checking of if-then-else expressions. | **Nothing**: *checker* |
| Fixes #1815. | **Nothing**: *checker* |

### [0.684](https://github.com/luau-lang/luau/releases/tag/0.684), 2025-07-25

5 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Support AstStatDeclareGlobal output as a source string (via @karl-police in #1889) | **Nothing**: *tools* |
| Avoid exponential blowup when normalizing union of normalized free variables. | **Nothing**: *checker* |
| A generic type pack was bound to itself during subtyping. | **Nothing**: *checker* |
| In type pack flattening, when that same generic type pack was now being bound another generic type pack which contained it. | **Nothing**: *checker* |
| Properly simplify `any & (*error-type* \| string)` to `*error-type* \| *error-type* \| string` instead of hanging due to creating a huge union type. | **Nothing**: *checker* |

### [0.685](https://github.com/luau-lang/luau/releases/tag/0.685), 2025-08-01

7 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Do not warn on unknown `require`s in non-strict mode. | **Nothing**: *modules* |
| Improve `Luau::dump`'s output for `DenseHashMap`. | **Nothing**: *checker* |
| Raise type checking errors when we would otherwise be leaking internal error types from modules. | **Nothing**: *checker* |
| Fix a crash that would sometimes occur when calling a function with an incomplete type. | **Nothing**: *checker* |
| Replace uses of `FFlag::LuauSolverV2` in `ClonePublicInterface` with a `solverMode` field. | **Nothing**: *checker* |
| Limit the number of constraints that can be dynamically created to fail more gracefully in complex cases. | **Nothing**: *checker* |
| Fix #1932. | **Nothing**: *checker* |

### [0.686](https://github.com/luau-lang/luau/releases/tag/0.686), 2025-08-08

12 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week has been spent mostly on fixing bugs in incremental autocomplete as well as making the new Type Solver more stable. | **Nothing**: *summary* |
| Fixes a bug where registered "require" aliases were case-sensitive instead of case-insensitive. | **Nothing**: *modules* |
| Adjust literal sub typing logic to account for unreduced type functions | **Nothing**: *checker* |
| Implement a number of subtyping stack utilization improvements | **Nothing**: *checker* |
| Emit a single error if an internal type escapes a module's interface | **Nothing**: *checker* |
| Checked function errors in the New Non Strict warn about incorrect argument use with one-indexed positions, e.g. `argument #1 was used incorrectly` instead of `argument #0 was used incorrectly`. | **Nothing**: *checker* |
| Improvements to type function reduction that let us progress further while reducing | **Nothing**: *checker* |
| Augment the generalization system to not emit duplicate constraints. | **Nothing**: *checker* |
| Fix a bug where we didn't seal tables in modules that failed to complete typechecking. | **Nothing**: *checker* |
| Provide richer autocomplete suggestions inside of for loops | **Nothing**: *editor* |
| Provide richer autocomplete suggestions inside of interpolated string expressions | **Nothing**: *editor* |
| Improve the quality of error messages when typing out interpolated strings. | **Nothing**: *editor* |

### [0.687](https://github.com/luau-lang/luau/releases/tag/0.687), 2025-08-15

8 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week we have an update with an implementation for one of the RFCs we had approved before, an improvement of the new type solver and a small Lua 5.1 C API compatibility improvement. | **Nothing**: *summary* |
| `@deprecated` attribute can now have a custom suggestion for a replacement and a reason message as described in [deprecated attribute parameters RFC](https://rfcs.luau.org/syntax-attribute-functions-deprecated.html) F… | **Nothing**: an attribute read by Luau's checker in Studio; an Anvil game is never checked there, and Anvil's own forms carry their own warnings |
| In Luau CLI, required module return values can now have any type | **Nothing**: *modules* |
| Additional improvements on type refinements used with external types should fix some reported false positive errors where types refined to `never` | **Nothing**: *checker* |
| Fixed an issue in recursive refinement types in a form of `t1 where t1 = refine<t1, _>` getting 'stuck' | **Nothing**: *checker* |
| Fixed an issue in subtyping of generic functions, it is now possible to assign `<T>(T, (T) -> T) -> T` to `(number, <X>(X) -> X) -> number` | **Nothing**: *checker* |
| Fixed an ICE caused by recursive types (Fixes #1686) | **Nothing**: *checker* |
| Added additional iteration and recursion limits to stop the type solver before system resources are used up | **Nothing**: *checker* |

### [0.688](https://github.com/luau-lang/luau/releases/tag/0.688), 2025-08-22

8 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed a crash in the old type solver where committing a transaction log could create a tightly recursive type | **Nothing**: *checker* |
| Autocomplete recognizes loop context: break and continue no longer suggested outside loops | **Nothing**: *editor* |
| Experimental, flag-gated (FFlagDebugLuauStringSingletonBasedOnQuotes): double-quoted and backtick strings typed as string, single-quoted strings get a singleton type | **Nothing now**: *type form* |
| Tables can again mix a number indexer with string properties | **Nothing**: *checker* |
| Type inference faster: most visitors skip bound types | **Nothing**: *tools* |
| Fixed missing errors when a polymorphic type's inferred instantiation is impossible (inserting a string into {number} via table.insert) | **Nothing**: *library types* |
| Resolved false positives caused by variadic ...any in function types | **Nothing**: *checker* |
| Fixed a crash from iterator invalidation with nested user-defined type functions | **Nothing**: *checker* |

### [0.689](https://github.com/luau-lang/luau/releases/tag/0.689), 2025-08-29

8 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a crash that could occur when the `deprecated` attribute is used in a syntactically incorrect way. | **Nothing**: an attribute read by Luau's checker in Studio; an Anvil game is never checked there, and Anvil's own forms carry their own warnings |
| The fuzzer will now add attributes and create table literal expressions. | **Nothing**: *parser* |
| The type of `rawget` is now `<K, V>(tab: {[K]: V}, k: K) -> V?` to reflect the fact that it returns `nil` when the key is not present. | **Nothing**: *library types* |
| Autocomplete will also now suggest hot comments like `--!strict` and `--!optimize` | **Nothing**: *editor* |
| Incremental autocomplete had a bug where it wasn't selecting the correct refinement of the autocomplete subject. This is now fixed. | **Nothing**: *editor* |
| Fix an incorrect refinement that caused autocomplete to fail on statements of the following form: `if #some_local.` | **Nothing**: *editor* |
| Improve the error feedback when a type function is not passed required arguments. (ie no `<>` afterward at all) | **Nothing**: *checker* |
| Improvements to bidirectional table inference | **Nothing**: *checker* |

### [0.690](https://github.com/luau-lang/luau/releases/tag/0.690), 2025-09-05

9 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve the error message for an uninstantiated type alias, as in: | **Nothing**: *checker* |
| Improve refinements of extern types against table types, ensuring the extern part is dropped less often, as in: | **Nothing**: *checker* |
| Resolve an internal complier exception when attempting to use `typeof` inside the generic type default of an alias. Fixes #1462. | **Nothing**: *editor* |
| No longer throw an internal compiler exception for exceptionally large ASTs, though a `CodeTooComplex` error will still be raised. | **Nothing**: *tools* |
| Broadly rework generic pack subtyping to allow code like the following to type check without errors: | **Nothing**: *checker* |
| Report an error when a type pack is provided to a generic alias that can receive a type _and_ a type pack, as in: | **Nothing**: *checker* |
| Fix an instance of generics leaking when returning a function from another function with explicitly defined generics. Fixes #1971. | **Nothing**: *checker* |
| Cache `HasPropConstraint`s such that for every pair of subject type and desired property, we only emit a single constraint and blocked type; this incidentally fixes some bugs around inferring the types of properties o… | **Nothing**: *checker* |
| Table types associated with table literals are now tracked specially to make type checking more permissive, such as in: | **Nothing**: *checker* |

### [0.691](https://github.com/luau-lang/luau/releases/tag/0.691), 2025-09-15

8 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed https://github.com/luau-lang/luau/issues/1983 by adding additional context to permit some expressions otherwise not allowed | **Nothing**: *checker* |
| We now skip issuing CheckedFunctionWarnings on use of unreduced type functions | **Nothing**: *checker* |
| Handle expressions `a == b` and `a ~= b` more efficiently | **Nothing**: *checker* |
| Subtyping now correctly handles generics over unions and intersections in cases such as | **Nothing**: *checker* |
| Rearrange unification cases to avoid free type generalization to never | **Nothing**: *checker* |
| Improve generic bounds mismatch error message | **Nothing**: *checker* |
| Fix Ancestry bug in visitor for incomplete repeat blocks such as | **Nothing**: *checker* |
| Support autocomplete for attributes | **Nothing**: *editor* |

### [0.692](https://github.com/luau-lang/luau/releases/tag/0.692), 2025-09-19

8 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Recursive type lookups use scoped tracking of processed types | **Nothing**: *editor* |
| Subtyping recursion limits apply to type packs as well as types | **Nothing**: *editor* |
| Type checking for intersections of tables and discriminants with read-only properties simplified | **Nothing**: *editor* |
| Fields provided by __index can satisfy subtyping | **Nothing**: *editor* |
| Generic substitution in for ... in loops improved | **Nothing**: *editor* |
| A fragment autocomplete bug in for ... in loops fixed | **Nothing**: *editor* |
| A crash from typeof with an unterminated function definition fixed | **Nothing**: *editor* |
| A flagging issue that may have caused stack overflows in the previous release fixed | **Nothing**: *editor* |

### [0.693](https://github.com/luau-lang/luau/releases/tag/0.693), 2025-09-26

8 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Avoid bidirectional inference always forcing constraints for simple code such as the example below. Fixes #2017. | **Nothing**: *checker* |
| Iterating over an empty pack, such as in the below example, should error but still allow type inference to complete. | **Nothing**: *checker* |
| Implement arity based overload selection: this allows for overloaded functions with generics to more consistently infer reasonable results. For example: | **Nothing**: *checker* |
| Allow the`table` type to be a subtype of generic tables. This means code like the following no longer raises a type error: | **Nothing**: *checker* |
| Descend into intersection types when performing bidirectional inference, this allows us to correctly bidirectionally infer code like: | **Nothing**: *checker* |
| #2008 | **Nothing**: *checker* |
| Fix intersections between table types and extern types to preserve intersections when either type contains an indexer, fixing a regression introduced when trying to refine table and extern types more precisely: | **Nothing**: *checker* |
| Separated recursion limits for different parts of the new solver. No immediate changes, but this creates more tools to tamp down on stack overflows without affecting other subsystems. | **Nothing**: *checker* |

### [0.694](https://github.com/luau-lang/luau/releases/tag/0.694), 2025-10-03

8 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week we have improvements in new type solver inference, performance optimizations for the new type solver as well as fixes for optimization passes in native code generation. | **Nothing**: *summary* |
| Fixed the order of errors returned by `Frontend::getCheckResult` with `accumulateNested` flag | **Nothing**: *checker* |
| Typechecker now uses `userdata` instead of `class` as the extern type name | **Nothing**: *checker* |
| When a string is passed to a function expecting an argument that might be a string singleton, bidirectional type inference will choose the lower bound (string literal) for that argument (Fixes #2010) | **Nothing**: *checker* |
| Fixed incorrect definition of `vector.lerp` (Fixes #2024) | **Nothing**: *library types* |
| Added error suppression in type path traversal. Without it, errors with `*error-type*` were sometimes visible (Fixes #1840) | **Nothing**: *checker* |
| Fixed another case of combinatorial explosion in union type normalization which could have caused a hang | **Nothing**: *checker* |
| Fixed a crash on out-of-bounds access during `for..in` statement typechecking | **Nothing**: *checker* |

### [0.695](https://github.com/luau-lang/luau/releases/tag/0.695), 2025-10-11

1 language and type item; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hey there friends, apologies for the late release this week! Most of the changes amount to essentially spring (really, autumn) cleaning as we prepare for the next stage of release for the New Type Solver! We've cleane… | **Nothing**: *summary* |

### [0.696](https://github.com/luau-lang/luau/releases/tag/0.696), 2025-10-17

8 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hey everyone. In preparation for the next phase of the New Type Solver rollout, we have another round of important bugfixes. We've also got a few improvements to the new require alias machinery and a little optimizati… | **Nothing**: *summary* |
| Fix a case where Luau would erroneously simplify `{} & { p: number \| string }` to `number`. | **Nothing**: *checker* |
| Fix a crash that could occur within generic substitution. TODO: Sora to help word this. | **Nothing**: *checker* |
| Fix a case where Luau would infer a spurious union type as the result of a `setmetatable` call. | **Nothing**: *library types* |
| Fix https://github.com/luau-lang/luau/issues/1803 | **Nothing**: *checker* |
| Improve bidirectional inference of table literals in the case that the expected type has an indexer. | **Nothing**: *checker* |
| Zero-initialize `luarequire_Configuration` function pointers before user initialization | **Nothing**: *modules* |
| Error if ambiguity is detected during alias discovery | **Nothing**: *checker* |

### [0.697](https://github.com/luau-lang/luau/releases/tag/0.697), 2025-10-24

5 language and type items; 0 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Another somewhat small release as we work our way up to the next stage of the new type solver! | **Nothing**: *summary* |
| Implement configuration extraction as per the [Luau-syntax configuration files RFC](https://github.com/luau-lang/rfcs/blob/master/docs/config-luauconfig.md): we now expose a low-level `extractConfig` API and a higher… | **Nothing**: *modules* |
| Implemented native stack guards: on Windows and MacOS spots where we attempt to guard against stack overflows by using a counter now _also_ check whether we are close to hitting the runtime stack limit via OS specific… | **Nothing**: *checker* |
| Fix a performance issue that could occur when trying to reduce type functions for math operations in the new solver, causing the new solver to fail to solve all constraints and take a disproportionate amount of time t… | **Nothing**: *checker* |
| Improve the new solver's non-strict checking performance when checking exceptionally large function calls and function definitions. | **Nothing**: *checker* |

### [0.698](https://github.com/luau-lang/luau/releases/tag/0.698), 2025-10-30

13 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Integrate support for `.config.luau` files into `Luau.Require` as part of the [Luau-syntax configuration files RFC](https://rfcs.luau.org/config-luauconfig.html). | **Nothing**: *modules* |
| `is_config_present` has been replaced with `get_config_status`. | **Nothing**: *modules* |
| `get_luau_config_timeout` has been added to configure extraction timeouts at runtime. | **Nothing**: *modules* |
| Enable support for `.config.luau` files in `luau` and `luau-analyze`. | **Nothing**: *modules* |
| Merge the `Luau.RequireNavigator` static library into `Luau.Require`. | **Nothing**: *modules* |
| Add fuel-based limits for normalization: normalization will now take a set number of steps (the "fuel") and stop when we hit a certain number of steps ("run out of fuel"). This is in lieu of trying to check static lim… | **Nothing**: *checker* |
| Fix a case where refining a variable with the type `any` would cause it to become `unknown` instead due to normalization not preserving `any` in the top type position. | **Nothing**: *checker* |
| Improve the wording of type errors in the new non-strict mode. | **Nothing**: *checker* |
| Fix #1910. | **Nothing**: *checker* |
| Fix #2065. | **Nothing**: *checker* |
| Fix #1483. | **Nothing**: *checker* |
| Fix #2018. | **Nothing**: *checker* |
| Add type checking support to the [Luau demo](https://luau.org/demo)! | **Nothing**: *checker* |

### [0.699](https://github.com/luau-lang/luau/releases/tag/0.699), 2025-11-07

5 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed `table.clone` in the old solver to ensure intersections of tables were being entirely cloned: prior only the _first_ table in the intersection would be copied: | **Nothing**: *library types* |
| Fixed `table.clone` in the old solver to be more permissive and treat a variadic return as having _at least_ one element. This works around some unfortunate behavior in the old solver version of nonstrict mode, see: | **Nothing**: *library types* |
| Fixed a bug in the new solver where error suppression was not kicking in for indexing, as in: | **Nothing**: *checker* |
| Fix the `getmetatable` type function in the new solver to accept `*error-type*` and `table` as valid type inputs. | **Nothing**: *library types* |
| Changed how error reporting for invalid `for ... in` loops works: for now this may result in slightly worse error messages (see the example below), but should mean error suppression is more consistent going forward: | **Nothing**: *checker* |

### [0.700](https://github.com/luau-lang/luau/releases/tag/0.700), 2025-11-14

14 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `table.isfrozen` and `table.clear` use `{}` instead of generic table type to make it work with union of table types. | **Nothing**: *library types* |
| Relax typing definitions for `types.newtable` to make it easier to specify read-only table properties | **Nothing**: *library types* |
| Do not drop explicit generic type packs. Hopefully fixes #2075 | **Nothing**: *checker* |
| Added protection against stack overflows to more spots in `Unifier2` | **Nothing**: *checker* |
| Improved bidirectionally inferring lambdas. When performing inference on a lambda, check _right_ before we attempt to emplace a free type whether there's a generic. | **Nothing**: *checker* |
| Reworked overload resolution interface. `OverloadResolver::resolveOverload` was introduced to abstract and unify existing resolving machinery. | **Nothing**: *checker* |
| `instantiation2` selects more useful bounds. | **Nothing**: *checker* |
| If we have positive or negative polarity, blindly use the upper/lower bounds respectively. | **Nothing**: *checker* |
| Otherwise, attempt to find a reasonable bound by first avoiding picking `never` or `unknown`, then doing a subtype test to try to pick a tight bound. | **Nothing**: *checker* |
| Added protection against stack overflows to the non-strict type checker | **Nothing**: *checker* |
| Luau-syntax configuration extraction can now be timed out during analysis. See `CLI/src/Analyze.cpp` for an example. | **Nothing**: *modules* |
| Support chained aliases with built-in cycle detection: https://github.com/luau-lang/rfcs/pull/145. | **Nothing**: *modules* |
| Resolve https://github.com/JohnnyMorganz/luau-lsp/issues/1246. | **Nothing**: *editor* |
| Do not recommend generic types for anonymous functions being passed as arguments | **Nothing**: *editor* |

### [0.701](https://github.com/luau-lang/luau/releases/tag/0.701), 2025-11-21

6 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hello everyone! This week we have type inference improvements for refinements and user-defined type functions as well as new optimizations in Native Code Generation. Merged earlier, but now available in the release ar… | **Nothing**: *summary* |
| Fixed a bug that incorrectly allowed chained aliases to depend on aliases defined in deeper directories | **Nothing**: *modules* |
| Added an optional `to_alias_fallback` C API to natively support host-injected aliases | **Nothing**: *modules* |
| Recursion counters have been added to the non-strict mode typechecker to prevent crashes | **Nothing**: *checker* |
| Irreducible user-defined type functions are now marked as solved, improving consistency of type inference results | **Nothing**: *checker* |
| Refinements against `unknown` type now work more consistently, resulting in more accurate inference | **Nothing**: *checker* |

### [0.702](https://github.com/luau-lang/luau/releases/tag/0.702), 2025-12-02

9 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Suggest singleton string keys from indexers | **Nothing**: *editor* |
| Reduce stack utilization of the parser | **Nothing**: *parser* |
| User-defined type functions don't need separate irreducible errors when they error. | **Nothing**: *checker* |
| Fix a performance problem that could occur when selecting an overload for a function call. | **Nothing**: *checker* |
| Fix a hang that could occur in function generalization. | **Nothing**: *checker* |
| Delete EqSat. It was a very promising experiment but it didn't work out. | **Nothing**: *checker* |
| Properly treat negation types as being contravariant in their operands. (ie if `A <: B`, then `~B <: ~A`) | **Nothing**: *checker* |
| Add a new C++ utility function `Frontend::parseType`. This function allocates a `TypeId` from a string that contains a valid Luau type annotation. | **Nothing**: *tools* |
| Correctly infer the type of a property lookup on a table which contains an indexer which is a union of string singletons. (eg `{["foo"\|"bar"]: number}`) | **Nothing**: *checker* |

### [0.703](https://github.com/luau-lang/luau/releases/tag/0.703), 2025-12-12

13 language and type items; 12 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a bug in type checking functions where oversaturation (passing too many arguments to a function) was sometimes missed, for example: | **Nothing**: *checker* |
| Type mismatch error wording has been improved: instead of talking about "X could not be converted into Y," we talk about "expecting X" but "getting Y." | **Nothing**: *checker* |
| Builtin type functions now use improved logic for overload resolution. | **Nothing**: *checker* |
| Type annotations on for-in loops are now respected, for example: | **Nothing**: *checker* |
| Function statements for table members now have their types checked, for example the following used to not error: | **Nothing**: *checker* |
| Nil-able lambdas can now participate in bidirectional inference, for example: | **Nothing**: *checker* |
| Internal compiler errors when operating on exceptionally large types should be less common, thanks to some non-recursive implementations of common visitors. | **Nothing**: *checker* |
| Fix a crash that could occur when deserializing user defined type functions, one such example being: | **Nothing**: *checker* |
| Fix instantiation picking unhelpful (and sometimes plain incorrect) bounds. Fixes https://github.com/luau-lang/luau/issues/2125. Fixes https://github.com/luau-lang/luau/issues/2118. | **Nothing**: *checker* |
| Fix a class of constraint solving incomplete errors that could occur when referencing globals inside lambdas. | **Nothing**: *editor* |
| `types.unionof` and `types.intersectionof` will now attempt to simplify their arguments, avoiding producing nested intersections and unions, as well as removing identity types like `never` and `unknown`. | **Nothing**: *checker* |
| The `setmetatable` type function now waits for its arguments before resolving, fixing a class of constraint ordering bugs. Fixes https://github.com/luau-lang/luau/issues/2106: | **Nothing**: *library types* |
| Added a `to_alias_override` callback: this allows embedders to provide an alias that _cannot_ be overridden by users. | **Nothing**: *editor* |

### [0.704](https://github.com/luau-lang/luau/releases/tag/0.704), 2026-01-09

10 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hello everyone and a happy New Year! The first sync of 2026 is already here with improvements to new type solver and native code generation. | **Nothing**: *summary* |
| Explicit type instantiation is now ready for production use (Fixes #2114, Fixes #2144, Fixes #2113, and Fixes #2119) | **Nothing**: this is pain 10's own form, `f<<T>>()`; Anvil learns a generic call's types from its values (compiler/README.md) and plans `first[int](...)` for the rest |
| When subtyping extern types and tables, we now check indexers as well as properties, which fixes a soundness bug where tables without properties but clearly incompatible indexers were considered super types of extern… | **Nothing**: *checker* |
| Using bound generics as type annotations on nested functions or lambdas now no longer leak into the quantified generics of said lambda / inner function: | **Nothing**: *checker* |
| Lambda bidirectional inference is now slightly less sensitive to generics; prior _any_ generic in the lambda type would prevent "pushing in" the type, but now this is restricted to potentially unbound generics that ar… | **Nothing**: *checker* |
| Generic polarity inference has been reworked to be significantly faster, especially for large mutually recursive type aliases | **Nothing**: *modules* |
| Generic type packs now more consistently infer the correct type for function calls, most importantly for `pcall` and its siblings. (Fixes #2109. Fixes #2143) | **Nothing**: *library types* |
| Bidirectional inference of constants (especially booleans) should be more consistent, such as in: | **Nothing**: *checker* |
| The mechanism for generating "Recursive type being used with different parameters" has been reworked. This should mean less false positives, and we will now consistently highlight the erroneous type alias instance, bu… | **Nothing**: *checker* |
| Fixed a crash when indexing write-only properties | **Nothing**: *editor* |

### [0.705](https://github.com/luau-lang/luau/releases/tag/0.705), 2026-01-16

10 language and type items; 13 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hello Luaunauts, we're continuing into the second release of the year at a brisk pace! We've got a number of improvements for both native code generation and the new type solver, as well as some other assorted changes… | **Nothing**: *summary* |
| Refinements against a union of tables would sometimes erroneously refine to a narrower type than intended. The root cause here was a bug in the logic that determines how to "simplify" types (for example knowing that… | **Nothing**: *checker* |
| Adds an option in `ToString.cpp` to disable the use of synthetic names, which can be used to improve the quality of hover type. | **Nothing**: *editor* |
| Fixes a bug where `table.freeze` would incorrectly error on arguments of `any` type (fixes #2181) | **Nothing**: *library types* |
| Subtyping mistakenly did not allow for us to covariantly check tables with missing properties against table types that gave those properties optional types. This release should fix these issues, including fixes #2164. | **Nothing**: *checker* |
| Type functions have a global environment that defines all of the type aliases present in the environment around the type function definition, and the API of type functions also allows you to mutate types, specifically… | **Nothing**: *modules* |
| Bidirectional inference for lambdas on extern types with generic parameters should work more consistently. | **Nothing**: *checker* |
| #2166 fixes a bug with `findBindingAtPosition` that should enable LSP tools to better support finding references for local functions and their parameters. | **Nothing**: *editor* |
| This release also includes a broad-strokes improvement to error suppression handling. The New Type Solver should now be more consistent about not reporting (or re-reporting) errors involving `any` or `*error-type*` or… | **Nothing**: *checker* |
| This release removes the experimental `DebugLuauStringSingletonBasedOnQuotes` flag that trialed basing singleton type inference solely on the usage of different quote styles. We do not think we will be proceeding with… | **Nothing now**: *type form* |

### [0.706](https://github.com/luau-lang/luau/releases/tag/0.706), 2026-01-23

3 language and type items; 15 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Rename the class tag to extern in type functions | **Nothing**: *checker* |
| Fix https://github.com/luau-lang/luau/issues/2204 | **Nothing**: *checker* |
| Rework type unification in terms of subtyping. This uses the new solver's understanding of subtyping to drive unification for some internal callsites. This is a broad change that should result in more consistent infer… | **Nothing**: *checker* |

### [0.707](https://github.com/luau-lang/luau/releases/tag/0.707), 2026-01-30

1 language and type item; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| For users of `Luau.Require`'s `RequireNavigator`: `getRequirerIdentifier` and `reset` have been merged into a single `resetToRequirer` API. This reflects existing usage, where the identifier returned by… | **Nothing**: *modules* |

### [0.708](https://github.com/luau-lang/luau/releases/tag/0.708), 2026-02-06

5 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Defining aliases that share a name with the built in types is now disallowed; this was the case in the old solver but never made its way to the new solver. | **Nothing**: *modules* |
| Incremental work toward removing `FFlagLuauSolverV2` from the Analysis codebase. | **Nothing**: *editor* |
| Fix a bug that caused nested tables to be parsed as `AstTypeReference`. | **Nothing**: *tools* |
| Fix a bug related to visiting `AstExprInstantiate` nodes. | **Nothing**: *tools* |
| Recursive functions defined on tables and as globals will now more consistently infer, such as in: | **Nothing**: *checker* |

### [0.709](https://github.com/luau-lang/luau/releases/tag/0.709), 2026-02-20

4 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed some instances of "unreduced table types" like { x: number } \| { x: number }, especially for data-like arrays (extremely large tables that have the same element of a given type). | **Nothing**: *checker* |
| Fixed a bug where user defined type function could crash if passed too many arguments. | **Nothing**: *checker* |
| Enables autocomplete to use type information for function arguments to suggest results when those types are variadic. For example: will now suggest "Val1" | **Nothing**: *editor* |
| Partially annotated local statements with type packs on the right-hand-side (see example) are now correctly inferred. Prior, we mishandled this case in a way that caused subsequent assignments to assume the first elem… | **Nothing**: *editor* |

### [0.710](https://github.com/luau-lang/luau/releases/tag/0.710), 2026-02-27

4 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Hello! Another week with updates to type analysis and fixes in compiler and native code generation. | **Nothing**: *summary* |
| Table types are treated as shape types when normalizing against an extern type. This allows intersections against extern types to provide information on additional properties not declared in an extern type, but presen… | **Nothing**: *editor* |
| Fixed another crash which could happen when auto-complete visits a table with write-only properties | **Nothing**: *checker* |
| During path resolution, we now reset to the requirer's context _before_ `to_alias_override` is called, enabling embedders to implement context-sensitive alias overrides | **Nothing**: *editor* |

### [0.711](https://github.com/luau-lang/luau/releases/tag/0.711), 2026-03-06

5 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Adds the `const` keyword for defining constant bindings that are statically forbidden to be reassigned to. This implements [luau-lang/rfcs#166](https://github.com/luau-lang/rfcs/pull/166). | **Nothing**: `const` compiles to the same bytecode as a local nothing reassigns (luau.md), and Anvil already writes a constant's value where it is read (`-O1`) |
| Fixes a class of bugs where Luau would not retain reasonable upper or lower bounds on free types, resulting in types snapping to `never` or `unknown` despite having bounds. | **Nothing**: *checker* |
| Disables the type error from `string.format` when called with a dynamically-determined format string (i.e. a non-literal string argument with the type `string`) in response to user feedback about it being too noisy. | **Nothing**: *checker* |
| Resolves an ICE that could occur when type checking curried generic functions. Fixes #2061! | **Nothing**: *checker* |
| Fixes false positive type errors from doing equality or inequality against `nil` when indexing from a table | **Nothing**: *checker* |

### [0.712](https://github.com/luau-lang/luau/releases/tag/0.712), 2026-03-13

3 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix https://github.com/luau-lang/luau/issues/1986 | **Nothing**: *checker* |
| Fix https://github.com/luau-lang/luau/issues/1890 | **Nothing**: *checker* |
| Minor bugfixes and improvements | **Nothing**: *checker* |

### [0.713](https://github.com/luau-lang/luau/releases/tag/0.713), 2026-03-20

4 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `InsertionOrderedMap` has been moved from the `Analysis` library to `Common`. | **Nothing**: *checker* |
| Subtyping has been rewritten to avoid extra allocations: there should be no behavioral change from this effort, only somewhat lower memory pressure. | **Nothing**: *checker* |
| Fixed a bug where analyzing comparing a value that is too complex to type check against `nil` may cause the type checker to crash. | **Nothing**: *checker* |
| `pcall` now handles functions that return no values, for example: | **Nothing**: *library types* |

### [0.714](https://github.com/luau-lang/luau/releases/tag/0.714), 2026-03-27

2 language and type items; 8 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Remove an incorrect assertion triggered when we fail to bind a generic pack. | **Nothing**: *library types* |
| Various miscellaneous fixes for bugs found by the fuzzer. | **Nothing**: *checker* |

### [0.715](https://github.com/luau-lang/luau/releases/tag/0.715), 2026-04-03

5 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| The Luau team has been cooking for this week's release! 🍳 We have implemented an initial version of the [64-bit Integer Type](https://rfcs.luau.org/type-long-integer.html)! Please keep in mind that although the RFC ha… | **Adds pain 7, in the end**: the 64-bit integer type was built here and withdrawn in 0.747 (RFC PR 269); Anvil's `int` is a float its checker keeps whole (decisions.md, 2026-12-14) |
| Fix crash reported in #2305. | **Nothing**: *checker* |
| Reword type-function error messages. | **Nothing**: *checker* |
| Fix various crashes found by fuzzer and in unit tests. | **Nothing**: *checker* |
| Rework how we track generalizable free types. | **Nothing**: *checker* |

### [0.716](https://github.com/luau-lang/luau/releases/tag/0.716), 2026-04-10

5 language and type items; 8 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `Luau/OverloadResolution.h` has been renamed to `Luau/OverloadResolver.h` (to match the struct name) | **Nothing**: *checker* |
| Added syntax highlighting for the `const` keyword! | **Nothing**: an editor colour for `const` |
| Fixed an internal compiler error that could occur when type checking erroneous uses of `const`, for example: | **Nothing**: a checker crash on wrong uses of `const`, which Anvil never writes |
| Fixed a bug that could result in function calls failing to type check due to ungeneralized free types: | **Nothing**: *checker* |
| Fixed a bug where `type(x) == "vector"` always refined `x` to `never`: | **Nothing**: *checker* |

### [0.717](https://github.com/luau-lang/luau/releases/tag/0.717), 2026-04-20

0 language and type items; 8 runtime items, in luau-runtime.md.

### [0.718](https://github.com/luau-lang/luau/releases/tag/0.718), 2026-04-24

2 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improved type alias resolution | **Nothing**: *checker* |
| Fix for constraints resolution of MetatableTypes in LValue position [afriesen@roblox.com](mailto:afriesen@roblox.com) [irezvov@roblox.com](mailto:irezvov@roblox.com) [tschollenberger@roblox.com](mailto:tschollenberger… | **Nothing**: *checker* |

### [0.719](https://github.com/luau-lang/luau/releases/tag/0.719), 2026-05-01

2 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixed an issue where `any` when used as part of a table type was not correctly suppressing errors. Closes #2341 | **Nothing**: *checker* |
| Fixed one of the frequent cases for internal analysis errors related to cyclic types | **Nothing**: *checker* |

### [0.720](https://github.com/luau-lang/luau/releases/tag/0.720), 2026-05-08

6 language and type items; 1 runtime item, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Howdy there, folks! We've got another Luau release this week, mainly focused on some pain points with type analysis! **Note**: For folks who are using definition files for providing type definitions for the runtime en… | **Nothing**: *summary* |
| The `const` keyword now correctly appears in autocomplete suggestions from Luau. | **Nothing**: autocomplete for `const` |
| Fixes false positive `OptionalValueAccess` errors when iterating over a table with an optional indexer type. The VM's generalized iteration already guarantees non-nil values in the loop body, and the type checker now… | **Nothing**: *checker* |
| Improves bidirectional type inference for unions of tables and functions. Table literals that clearly match one branch of a union are no longer falsely rejected: | **Nothing**: *checker* |
| Fixes a crash that could occur when `typeof` is used inside the type arguments of an instantiated method call: | **Nothing**: *editor* |
| Fixes missing autocomplete suggestions for string singleton types when the expected type is an intersection containing a string singleton (e.g. `"Foo" & "Foo"` or `keyof<typeof(tbl)> & T`). | **Nothing**: *editor* |

### [0.721](https://github.com/luau-lang/luau/releases/tag/0.721), 2026-05-15

7 language and type items; 8 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Add support for read-only indexers using the syntax `{read T}` or `{read [K]: V}`. Read-only indexers are really useful for functions that accept an array, but don't modify it because calls to such a function can be t… | **Nothing now**: *type form* |
| Fix a unification bug that would result in incorrect inference in cases like `'a <: T \| nil` where `'a` is a free type and `T` is an instantiated generic. This would result in incorrect inferences in cases like the fo… | **Nothing**: *checker* |
| First steps toward implementing classes. See [the RFC](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-classes.md) for details. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| Ensure that inferred arguments to functions are instantiated. This fixes a class of bugs that could cause type inference to hang and consume lots of memory. | **Nothing**: *checker* |
| Improve the error that's reported when two table types are only incompatible because of a read/write restriction. This fixes cases where we would report nonsense errors like "number is not a subtype of number." | **Nothing**: *checker* |
| We had an issue where passing a function type through a type function would cause type inference to discard the data about the parameters' names even if the type was returned verbatim. This is now fixed. | **Nothing**: *checker* |
| You can now pass `--solver=new` or `--solver=old` to `luau-analyze` tool to select the solver you'd like to use. It defaults to the new solver. | **Nothing**: *tools* |

### [0.722](https://github.com/luau-lang/luau/releases/tag/0.722), 2026-05-22

1 language and type item; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Added concrete syntax tree support for expression groups and type groups | **Nothing**: *tools* |

### [0.723](https://github.com/luau-lang/luau/releases/tag/0.723), 2026-05-29

2 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Implement export semantics as described in https://github.com/luau-lang/rfcs/pull/179. | **Nothing**: an Anvil game is one module per side and exports nothing; export by value was rolled back on Roblox and is a Studio beta (DevForum t/4988432) |
| Use sentinel `Position`s in the CST rather than `std::optional` to reduce memory pressure. | **Nothing**: *tools* |

### [0.724](https://github.com/luau-lang/luau/releases/tag/0.724), 2026-06-05

2 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Introduce `ConstraintGraph`, an abstraction over the set of constraints, types, and type packs in use during type inference and their dependencies. | **Nothing**: *checker* |
| Various bug fixes to user defined type functions. | **Nothing**: *checker* |

### [0.725](https://github.com/luau-lang/luau/releases/tag/0.725), 2026-06-12

5 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fixes an error where Luau script analysis would sometimes incorrectly infer that `Library.table.unpack` returns `...unknown` | **Nothing**: *library types* |
| Writing a recursive generic type alias with the wrong number of generics now reports one more specific error rather than two. | **Nothing**: *checker* |
| Fixed a crash that could happen when normalizing an exceptionally large negated type. | **Nothing**: *checker* |
| Improved performance in constraint solving when reducing large nested type functions. | **Nothing**: *checker* |
| Fixed a crash that could happen when combining `export` and `class`. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |

### [0.726](https://github.com/luau-lang/luau/releases/tag/0.726), 2026-06-19

7 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Reasonings for subtyping failures with unions are now somewhat abbreviated. In practice this means messages that used to be multiple lines explaining why each element in the union did not relate to the other type are… | **Nothing**: *checker* |
| Fix an error caused by improperly rebinding an erroneous type participating in a cyclic alias. Specifically: no longer triggers an assertion. | **Nothing**: *checker* |
| Requirers of a module will now see an error type instead of an erroneous type function, which will reduce the amount of cascading errors displayed. | **Nothing**: *modules* |
| Fixes a bug where nilable generic functions would erroneously claim there is a generic bounds mismatch. Fixes #2393 | **Nothing**: *checker* |
| Reduce stack usage in Luau's parser | **Nothing**: *parser* |
| Adds support for attribute lists and parametrized attributes to the CST | **Nothing**: *tools* |
| OSS Contribution: Fixes how the CFG dumps refinement instructions | **Nothing**: *checker* |

### [0.727](https://github.com/luau-lang/luau/releases/tag/0.727), 2026-06-26

6 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Variadic type annotations are now "pushed" into arguments | **Nothing**: *checker* |
| Disallow `extern class` declaration syntax | **Nothing**: definition-file syntax for embedders; Anvil types Roblox from the API dump |
| When subtype testing a type like nil &lt;: T?, don't bind the generic. | **Nothing**: *checker* |
| Disable bidirectional function inference of return types if the function is ambiguous | **Nothing**: *checker* |
| Makes Luau::Set pick the null tombstone by default when the key is a pointer type | **Nothing**: *checker* |
| Make DenseHashMap/Set optionally default initializable when the key is a pointer type [afriesen@roblox.com](mailto:afriesen@roblox.com) [hgoldstein@roblox.com](mailto:hgoldstein@roblox.com) [irezvov@roblox.com](mailto… | **Nothing**: *checker* |

### [0.728](https://github.com/luau-lang/luau/releases/tag/0.728), 2026-07-02

1 language and type item; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improved inference around table literal function arguments | **Nothing**: *checker* |

### [0.729](https://github.com/luau-lang/luau/releases/tag/0.729), 2026-07-10

4 language and type items; 2 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Introduced `DenseHash2`; this is based on [LLVM's recent improvements to their _own_ dense hash table implementation, detailed in this blog post](https://maskray.me/blog/2026-06-07-recent-llvm-hash-table-improvements)… | **Nothing**: *modules* |
| Fixed inference of higher order generic functions when, themselves, used with generic functions: | **Nothing**: *checker* |
| Fixed a class of internal compiler errors that could occur when nesting type-state-ing functions: | **Nothing**: *checker* |
| Indexing into refinements against `any` should now preserve the any-ness of the original value: | **Nothing**: *checker* |

### [0.730](https://github.com/luau-lang/luau/releases/tag/0.730), 2026-07-17

4 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Internal refactoring in service of supporting cyclic module dependencies. | **Nothing**: *checker* |
| Skip error-ish types when computing properties for autocomplete. | **Nothing**: *editor* |
| Fix a regression that would cause us erroneously infer `{unknown}` for array-tables. | **Nothing**: *checker* |
| Fix a bug where loops could "cancel out" refinements that happened earlier in the block. | **Nothing**: *checker* |

### [0.731](https://github.com/luau-lang/luau/releases/tag/0.731), 2026-07-24

4 language and type items; 13 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| `@self` as specified in https://github.com/luau-lang/rfcs/pull/215 is now implemented :tada: | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| Changed `Frontend` so that when the source of a module is missing, we clear _all_ information about the dead source module. | **Nothing**: *checker* |
| Fixed a bug around order dependent intersections of table types: | **Nothing**: *checker* |
| Fixed one case where we would claim a table type and an extern type had an empty intersection: | **Nothing**: *checker* |

### [0.732](https://github.com/luau-lang/luau/releases/tag/0.732), 2026-07-31

5 language and type items; 8 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Added the ability to parse config files from bytecode rather than source! | **Nothing**: *modules* |
| More optimizations for the `export` keyword | **Nothing**: export, which an Anvil game does not use |
| More internal refactoring and development to support cyclic module dependencies for exported modules | **Nothing**: cyclic modules, which an Anvil game does not have |
| Zero-argument type functions no longer break when exported, resolving https://github.com/luau-lang/luau/issues/2554 | **Nothing**: *checker* |
| Enable type function evaluation in fragment autocomplete, so: | **Nothing**: *editor* |

### [0.733](https://github.com/luau-lang/luau/releases/tag/0.733), 2026-08-07

6 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve autocomplete for instantiated generic functions. | **Nothing**: *editor* |
| Improve normalization to retain more information about extern types, closes https://github.com/luau-lang/luau/issues/2632. | **Nothing**: *checker* |
| Delay resolution of some generalization constraints to improve consistency of cyclic module inference. | **Nothing**: *checker* |
| Fix an assert triggered when trying to relate an extern type with a table with read-write properties. | **Nothing**: *library types* |
| Fix an issue where internal types were escaping when a type alias had unused arguments (resolves #2321). | **Nothing**: *checker* |
| Skip unifying intersections which share members. | **Nothing**: *checker* |

### [0.734](https://github.com/luau-lang/luau/releases/tag/0.734), 2026-08-14

5 language and type items; 4 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improvements to quality of error messages, resolving https://github.com/luau-lang/luau/pull/2611 and https://github.com/luau-lang/luau/pull/2612 | **Nothing**: *checker* |
| Fixes an issue where the new solver would not infer generalized iteration: | **Nothing**: *checker* |
| Fixes a refinement bug that could cause us to report any as the result of indexing into a refined table that contained a blocked type: | **Nothing**: *checker* |
| Wrap only function return types in `AstTypeGroup` for unions and intersections, so `(string) -> ((string) & (number) -> (number))` is improved to `(string) -> (string) & (number) -> (number)` | **Nothing**: *tools* |
| Fixes a bug in the New Type Solver that reports an incorrect error on the wrong argument for function calls | **Nothing**: *checker* |

### [0.735](https://github.com/luau-lang/luau/releases/tag/0.735), 2026-08-21

5 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Autocomplete can now swap `.` property accesses for `:`. | **Nothing**: *editor* |
| The typechecker now considers the annotation type of exported values | **Nothing**: export, which an Anvil game does not use |
| Relabel inferred generics during stringification (you should see T, U, V, W ..., instead of a, b, c used as your generic variable). | **Nothing**: *tools* |
| Add a configurable heap limit to the type function runtime. | **Nothing**: *checker* |
| Fixes a bug in compound assignment type checking | **Nothing**: *checker* |

### [0.736](https://github.com/luau-lang/luau/releases/tag/0.736), 2026-08-28

7 language and type items; 6 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| better generalization of types for lambdas defined in table literals | **Nothing**: *checker* |
| less ICE on generics | **Nothing**: *checker* |
| check whether table indexer values are coincident when simplifying tables | **Nothing**: *checker* |
| fix infinite recursion into degenerate intersection type in autocomplete | **Nothing**: *editor* |
| modules without return make their way in cyclic groups | **Nothing**: *checker* |
| better error messages for cyclic requires | **Nothing**: *modules* |
| fix use-after-free when a self-requiring module is checked before its dependents | **Nothing**: *checker* |

### [0.737](https://github.com/luau-lang/luau/releases/tag/0.737), 2026-09-04

10 language and type items; 7 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| This week we have a release with important fixes to the compiler as well as a bunch of typechecking improvements and a new experimental feature for Luau enthusiasts to try out. | **Nothing**: *summary* |
| Fixed type arguments not being typechecked in explicit instantiation (Fixes #2491) | **Nothing**: *checker* |
| Table indexers no longer allow their generics to leak into unsealed tables passed as arguments. | **Nothing**: *checker* |
| Fixed two source of frequent internal errors, including one related to the recursion limit during type generalization | **Nothing**: *checker* |
| Require cycle length limit has been removed | **Nothing**: an Anvil game requires nothing at run time; eases pain 25 for Luau writers once cyclic requires leave beta |
| `keyof` now produces unions in lexicographic order, making them consistent across platforms | **Nothing**: *checker* |
| Ongoing work on [Classes RFC](https://github.com/luau-lang/rfcs/pull/242) prototype: | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| Constructors are now integrated into the type system (required flags: DebugLuauUserDefinedClasses=true,DebugLuauUserDefinedClassesRuntime=true) | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| Work has started on the [if local](https://github.com/luau-lang/rfcs/pull/238) prototype: | **Nothing**: `if local` and `while local` compile to the same bytecode as `local x = e if x then` (luau.md); Anvil already writes the long form, so the output gains nothing. Eases pain 1 a little for Luau writers |
| `if local` statements have been implemented (required flags: DebugLuauIfLocalSyntax=true,DebugLuauIfLocalAnalysis=true) | **Nothing**: `if local` and `while local` compile to the same bytecode as `local x = e if x then` (luau.md); Anvil already writes the long form, so the output gains nothing. Eases pain 1 a little for Luau writers |

### [0.738](https://github.com/luau-lang/luau/releases/tag/0.738), 2026-09-11

8 language and type items; 10 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve type generalization by ensuring that free types are associated with the enclosing function scope, not just the block scope. | **Nothing**: *checker* |
| Prototype code for an upcoming experiment: Requiring top-level functions to be annotated | **Nothing**: an experiment in Luau's checker for `--!strict` files; Anvil's output is not `--!strict` |
| Improve inference of read-only table indexers. Fixes https://github.com/luau-lang/luau/issues/2669 | **Nothing**: *checker* |
| Expose integer types to UDTFs https://github.com/luau-lang/luau/pull/2618 | **Nothing now**: *type form* |
| The logic to replace generics by `unknown` was overly aggressive. This simplification is only valid when the generic occurs exactly once in negative position. This is now fixed. | **Nothing**: *checker* |
| Retain type function state when cloning type function instances. Fixes https://github.com/luau-lang/luau/issues/2707 and https://github.com/luau-lang/luau/issues/2273 | **Nothing**: *checker* |
| The linter now properly reports deprecation warnings for deprecated APIs that occur within intersection and union types. | **Nothing**: *lint* |
| Special handling for bidirectional inference of table literals that are passed to `setmetatable`. eg | **Nothing**: *checker* |

### [0.739](https://github.com/luau-lang/luau/releases/tag/0.739), 2026-09-18

5 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Experimental support for `if local` expressions: This is behind an experimental flag and is may likely change in the future, so for now treat it as unstable. | **Nothing**: `if local` and `while local` compile to the same bytecode as `local x = e if x then` (luau.md); Anvil already writes the long form, so the output gains nothing. Eases pain 1 a little for Luau writers |
| Improve the error that's produced when attempting to index from a type refined to `table`. Fixes https://github.com/luau-lang/luau/issues/2712 | **Nothing**: *checker* |
| Typecheck generics within function bodies more strictly. | **Nothing**: *checker* |
| Fix an autocomplete bug which prevented suggestions being surfaced correctly. | **Nothing**: *editor* |
| Introduce a golden test framework for testing of Luau itself. See `tests/golden/analysis/README.md` for details. | **Nothing**: *checker* |

### [0.740](https://github.com/luau-lang/luau/releases/tag/0.740), 2026-09-25

5 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Introducing an experimental feature to make tables "exact" by default. See https://github.com/luau-lang/rfcs/pull/11 for full details, but the gist is to differentiate between tables that may have extraneous fields an… | **Nothing now**: *type form* |
| `if local` is still experimental but is moving closer to a full release. | **Nothing**: `if local` and `while local` compile to the same bytecode as `local x = e if x then` (luau.md); Anvil already writes the long form, so the output gains nothing. Eases pain 1 a little for Luau writers |
| Removed `Luau::Set`, now entirely subsumed by the new `DenseHashSet` implementation. | **Nothing**: *checker* |
| Fixed an internal error that could occur when processing exceptionally large types ("Internal recursion counter limit exceeded in ReferenceCountInitializer"). | **Nothing**: *checker* |
| Fixed a bug in function normalization that meant we'd use argument types as return types: | **Nothing**: *checker* |

### [0.741](https://github.com/luau-lang/luau/releases/tag/0.741), 2026-10-02

2 language and type items; 8 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Fix a bug that was preventing jump-to-definition functionality from working on function return annotations. | **Nothing**: *editor* |
| Resolve a crash that could occur when using type assertions within a `typeof` call inside a type alias. | **Nothing**: *editor* |

### [0.742](https://github.com/luau-lang/luau/releases/tag/0.742), 2026-10-09

7 language and type items; 15 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Stop sharing internal error reporters between threads to avoid data races. Fixes #3020. | **Nothing**: *checker* |
| Implement MLStruct-style unifier rewrite rules. Fixes #3001, #3002. | **Nothing**: *checker* |
| Cache the absence of type functions for all types involved in `InstanceCollector`. | **Nothing**: *checker* |
| Improve scope handling for strict mode type checker. Fixes #2991. | **Nothing**: *checker* |
| Implement autocomplete for function statements. | **Nothing**: *editor* |
| Fix bug in fragment autocomplete and union discriminant recommendation. | **Nothing**: *editor* |
| More end-to-end golden tests. | **Nothing**: *checker* |

### [0.743](https://github.com/luau-lang/luau/releases/tag/0.743), 2026-10-16

1 language and type item; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Clearer error messages when a read-only or write-only table is passed to a parameter that expects a read-write property. | **Nothing**: *checker* |

### [0.744](https://github.com/luau-lang/luau/releases/tag/0.744), 2026-10-23

3 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Width subtyping should not inject `nil` as a type for a stand-in property. Fixes #2625, #2644. | **Nothing**: *checker* |
| Fix type pack handling in call tail argument position in nonstrict | **Nothing**: *checker* |
| Added runtime support for private class fields | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |

### [0.745](https://github.com/luau-lang/luau/releases/tag/0.745), 2026-10-30

4 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Added support for `while local`/`while const` loops, allowing a single binding to be declared and scoped to the loop condition and body. (note: this is behind an experimental flag) For example: | **Nothing**: `if local` and `while local` compile to the same bytecode as `local x = e if x then` (luau.md); Anvil already writes the long form, so the output gains nothing. Eases pain 1 a little for Luau writers |
| Implemented normalization of negated intersection types. | **Nothing**: *checker* |
| Fixed class method context not being reset in the parser when entering type functions. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| Fixed an analysis blow-up on moderately large table-like literals. | **Nothing**: *checker* |

### [0.746](https://github.com/luau-lang/luau/releases/tag/0.746), 2026-11-06

8 language and type items; 5 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| A new release for Luau is ready and brings in the `while local` statement form support and a tag guided runtime native recompilation, among other smaller fixes and improvements! `while local` allows you to create a bi… | **Nothing**: *summary* |
| Fixed a case of equality constraint producing unnecessary type cycles | **Nothing**: *checker* |
| Added auto-complete suggestions for `local` and `const` after `if`, `elseif` and `while` | **Nothing**: autocomplete for `if local` |
| Globals that are read and never assigned no longer leak a blocked type | **Nothing**: *checker* |
| Globals used inside type functions no longer have effect on type inference outside them and report a typechecking error | **Nothing**: *editor* |
| Ongoing work on [Classes RFC](https://github.com/luau-lang/rfcs/pull/242) prototype: | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| Fixed a crash when class was extending a different class with the same name, it now correctly refers to the outer class instead of the one being defined | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| An error is now reported when a class inherits a constructor instead of defining its own (required flags: DebugLuauUserDefinedClasses=true,DebugLuauUserDefinedClassesRuntime=true) | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |

### [0.747](https://github.com/luau-lang/luau/releases/tag/0.747), 2026-11-13

6 language and type items; 15 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Avoid stack overflow in degenerate unions and intersection types | **Nothing**: *checker* |
| Fix a bug where analysis would permit iteration over non-iterable types in certain circumstances: | **Nothing**: *checker* |
| Fix an ICE in certain scenarios involving global function definitions within type functions | **Nothing**: *checker* |
| Fix an issue where error suppression was too eager to fire. eg | **Nothing**: *checker* |
| Report an error if a class's base constructor isn't called before a read or write to `self` in its constructor | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| Add support for nested and `local` classes | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |

### [0.748](https://github.com/luau-lang/luau/releases/tag/0.748), 2026-11-20

3 language and type items; 3 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| We've refactored how embedded builtin definitions work for the type solver: instead of writing a bunch of declaration strings, instead we have some nice little builder methods. Apologies to anyone who has outstanding… | **Nothing**: *library types* |
| `LuauDecomposeIntersectionOfFreeType` has been reverted. Fixes #3083 and #3117, but re-opens #3001 and #3002. | **Nothing**: *checker* |
| Fix a class of issues where referencing expression globals in type functions would be permitted, despite type functions having isolated and sandboxed environments. | **Nothing**: *checker* |

### [0.749](https://github.com/luau-lang/luau/releases/tag/0.749), 2026-12-04

11 language and type items; 9 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Classes now report `MissingConstructor` if a class has private fields but no constructor. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| `UnknownProp`: This is reported if we index an error suppressing type with an unknown private field inside a method. | **Nothing**: *editor* |
| `NonMethodContext`: An object or class was indexed with a private field outside a method of the relevant class. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| `NotAClass`: A value that isn't an object or class was indexed with a private field inside a class method. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| `UnknownPropOnClass`, `UnknownPropOnInstance`: An unknown private field was indexed. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| `AssignIndexConstraint` now handles union types. | **Nothing**: *checker* |
| Generic bounds now capture `any` instead of falling back to `unknown \| *error-type*`. | **Nothing**: *checker* |
| Fixed a type error when inferring `setmetatable(Y, Z)` when `Y` has an unowned blocked type. | **Nothing**: *library types* |
| A parenthesized type group inside type arguments (`useState<<(A \| B)?>>`) now spans its parentheses in the AST, so tools that reprint Luau source no longer corrupt it. | **Nothing**: *editor* |
| Added autocomplete support for the `types` library. | **Nothing**: *editor* |
| Fixed a stack overflow when iterating over a self-referential metatable type. | **Nothing**: *checker* |

### [0.750](https://github.com/luau-lang/luau/releases/tag/0.750), 2026-12-11

8 language and type items; 8 runtime items, in luau-runtime.md.

| Item | For Anvil |
|---|---|
| Improve correctness of how subtyping collects bounds for generics. | **Nothing**: *checker* |
| Prevent normalization from creating empty or 1-element unions. | **Nothing**: *checker* |
| Saturate type alias arguments to better detect infinite types. | **Nothing**: *checker* |
| Improve type inference of `select` to produce an empty pack in certain cases (addresses #3147). | **Nothing**: *library types* |
| Fix a bug where we were infinitely expanding a type alias involving type packs. | **Nothing**: *checker* |
| Introduces an `OrderedDenseHashMap` for use in normalization. | **Nothing**: *checker* |
| Ensure that subtyping is exited more consistently when it hits a limit. | **Nothing**: *checker* |
| Classes: Allow a child class nested in its parent to access private fields of the parent. | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |

## RFC files

Every RFC file ever merged, in the order it was added. A removed file links nowhere: its row says when it went.

| RFC | Added | Now | For Anvil |
|---|---|---|---|
| [behavior-eq-metamethod](https://github.com/luau-lang/rfcs/blob/master/docs/behavior-eq-metamethod.md) | 2021-05-03 | accepted | **Nothing**: Anvil sets no `__eq` metamethod |
| [change-global-version](https://github.com/luau-lang/rfcs/blob/master/docs/change-global-version.md) | 2021-05-03 | accepted | **Nothing**: Anvil never reads `_VERSION`; Roblox prints `Luau` (checked 2026-12-14) |
| [function-debug-info](https://github.com/luau-lang/rfcs/blob/master/docs/function-debug-info.md) | 2021-05-03 | accepted | **Nothing new**: Anvil's stops name their Anvil lines through `debug.info` (game 10) |
| [function-string-pack-unpack](https://github.com/luau-lang/rfcs/blob/master/docs/function-string-pack-unpack.md) | 2021-05-03 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [function-table-clear](https://github.com/luau-lang/rfcs/blob/master/docs/function-table-clear.md) | 2021-05-03 | accepted | **Nothing new**: Anvil's output calls `table.clear` |
| [function-table-create-find](https://github.com/luau-lang/rfcs/blob/master/docs/function-table-create-find.md) | 2021-05-03 | accepted | **Nothing new**: Anvil's output calls `table.find` |
| [syntax-array-like-table-types](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-array-like-table-types.md) | 2021-05-03 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [syntax-compound-assignment](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-compound-assignment.md) | 2021-05-03 | accepted | **Nothing new**: Anvil's output writes `+=` |
| [syntax-continue-statement](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-continue-statement.md) | 2021-05-03 | accepted | **Nothing new**: Anvil's output writes `continue`; it stays a word Anvil can name things with (luau-soft-words) |
| [syntax-number-literals](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-number-literals.md) | 2021-05-03 | accepted | **Nothing**: Anvil writes every number in decimal (luau.rs `number`) |
| [syntax-type-ascription](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-type-ascription.md) | 2021-05-03 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [syntax-typed-variadics](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-typed-variadics.md) | 2021-05-03 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| `change-assert-return` | 2021-05-04 | removed 2021-05-04 | **Nothing**: withdrawn the day it was added (2021-05-04) |
| [function-table-freeze](https://github.com/luau-lang/rfcs/blob/master/docs/function-table-freeze.md) | 2021-05-04 | accepted | **Nothing new**: Anvil's output calls `table.freeze` |
| [syntax-if-expression](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-if-expression.md) | 2021-05-04 | accepted | **Nothing new**: Anvil's output writes `if c then a else b` |
| [generic-functions](https://github.com/luau-lang/rfcs/blob/master/docs/generic-functions.md) | 2021-05-12 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [syntax-named-function-type-args](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-named-function-type-args.md) | 2021-05-13 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| `syntax-method-call-on-string-literals` | 2021-05-17 | removed 2021-11-12 | **Nothing**: withdrawn on 2021-11-12 (luau PR 145) |
| [syntax-singleton-types](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-singleton-types.md) | 2021-05-28 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [sealed-table-subtyping](https://github.com/luau-lang/rfcs/blob/master/docs/sealed-table-subtyping.md) | 2021-05-31 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| `syntax-nil-forgiving-operator` | 2021-06-23 | removed 2022-03-24 | **Nothing**: Luau declined postfix `!` on 2022-03-24 (luau PR 420); Anvil has its own `!` (game 9) |
| [deprecate-getfenv-setfenv](https://github.com/luau-lang/rfcs/blob/master/docs/deprecate-getfenv-setfenv.md) | 2021-06-24 | accepted | **Nothing**: Anvil writes neither |
| [syntax-default-type-alias-type-parameters](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-default-type-alias-type-parameters.md) | 2021-08-20 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| `syntax-type-ascription-2` | 2021-09-14 | removed 2023-10-30 | **Nothing**: an earlier name of `syntax-type-ascription-bidi.md` |
| [syntax-type-ascription-bidi](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-type-ascription-bidi.md) | 2021-09-14 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [recursive-type-restriction](https://github.com/luau-lang/rfcs/blob/master/docs/recursive-type-restriction.md) | 2021-09-27 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [unsealed-table-assign-optional-property](https://github.com/luau-lang/rfcs/blob/master/docs/unsealed-table-assign-optional-property.md) | 2021-10-05 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [config-luaurc](https://github.com/luau-lang/rfcs/blob/master/docs/config-luaurc.md) | 2021-10-07 | accepted | **Nothing now**: Anvil writes no `.luaurc`; step 10 (packages) may meet one in a package |
| [property-readonly](https://github.com/luau-lang/rfcs/blob/master/docs/property-readonly.md) | 2021-10-11 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [property-writeonly](https://github.com/luau-lang/rfcs/blob/master/docs/property-writeonly.md) | 2021-10-27 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [syntax-type-alias-type-packs](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-type-alias-type-packs.md) | 2021-10-27 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [function-bit32-countlz-countrz](https://github.com/luau-lang/rfcs/blob/master/docs/function-bit32-countlz-countrz.md) | 2021-11-09 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [function-coroutine-close](https://github.com/luau-lang/rfcs/blob/master/docs/function-coroutine-close.md) | 2021-11-17 | accepted | **Nothing new**: Anvil's `until owner` cancels threads with `task.cancel`, Roblox's form of it |
| [syntax-string-interpolation](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-string-interpolation.md) | 2021-11-22 | accepted | **Nothing new**: Anvil's output writes interpolated strings |
| `syntax-safe-navigation-operator` | 2021-12-20 | removed 2022-06-09 | **Nothing**: Luau declined `?.` on 2022-06-09 (luau PR 501); Anvil has its own `?.` (game 9) |
| [unsealed-table-literals](https://github.com/luau-lang/rfcs/blob/master/docs/unsealed-table-literals.md) | 2022-01-06 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [unsealed-table-subtyping-strips-optional-properties](https://github.com/luau-lang/rfcs/blob/master/docs/unsealed-table-subtyping-strips-optional-properties.md) | 2022-01-06 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [generalized-iteration](https://github.com/luau-lang/rfcs/blob/master/docs/generalized-iteration.md) | 2022-02-14 | accepted | **Nothing here**: Anvil writes `ipairs` and numeric loops; which loop form is fastest is in luau-runtime.md |
| [function-table-clone](https://github.com/luau-lang/rfcs/blob/master/docs/function-table-clone.md) | 2022-02-28 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [lower-bounds-calculation](https://github.com/luau-lang/rfcs/blob/master/docs/lower-bounds-calculation.md) | 2022-03-29 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| `none-and-unknown-types` | 2022-06-22 | removed 2023-10-30 | **Nothing**: an earlier name of `never-and-unknown-types.md` |
| [never-and-unknown-types](https://github.com/luau-lang/rfcs/blob/master/docs/never-and-unknown-types.md) | 2022-06-22 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [len-metamethod-rawlen](https://github.com/luau-lang/rfcs/blob/master/docs/len-metamethod-rawlen.md) | 2022-06-28 | accepted | **Nothing**: Anvil sets no `__len` |
| [disallow-proposals-leading-to-ambiguity-in-grammar](https://github.com/luau-lang/rfcs/blob/master/docs/disallow-proposals-leading-to-ambiguity-in-grammar.md) | 2022-07-28 | accepted | **Nothing**: a rule for Luau's own type syntax |
| [generic-function-subtyping](https://github.com/luau-lang/rfcs/blob/master/docs/generic-function-subtyping.md) | 2022-09-19 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [deprecate-table-getn-foreach](https://github.com/luau-lang/rfcs/blob/master/docs/deprecate-table-getn-foreach.md) | 2023-02-14 | accepted | **Nothing**: Anvil writes none of them |
| [type-error-suppression](https://github.com/luau-lang/rfcs/blob/master/docs/type-error-suppression.md) | 2023-03-13 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [syntax-floor-division-operator](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-floor-division-operator.md) | 2023-03-21 | accepted | **Nothing new**: Anvil's output writes `//` |
| [local-type-inference](https://github.com/luau-lang/rfcs/blob/master/docs/local-type-inference.md) | 2023-08-23 | accepted | **Nothing**: the design of the new type solver, which Studio runs since 2025-11-20; its reach on Anvil's output is covered at the top |
| [new-nonstrict](https://github.com/luau-lang/rfcs/blob/master/docs/new-nonstrict.md) | 2023-10-09 | accepted | **Start now**: this is the mode Studio runs on a script with no `--!` line, which is how it reads Anvil's output: one false type error and 73 lint warnings today (the Start-now task at the top) |
| [function-bit32-byteswap](https://github.com/luau-lang/rfcs/blob/master/docs/function-bit32-byteswap.md) | 2023-10-16 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [type-byte-buffer](https://github.com/luau-lang/rfcs/blob/master/docs/type-byte-buffer.md) | 2023-10-19 | accepted | **Nothing here**: buffers are pain 13's tool; whether Anvil packs remotes or saves into them is networking and speed work, not language |
| [index](https://github.com/luau-lang/rfcs/blob/master/docs/index.md) | 2023-10-30 | the list | **Nothing**: the list of RFCs, not an RFC |
| [behavior-stricter-utf8-library](https://github.com/luau-lang/rfcs/blob/master/docs/behavior-stricter-utf8-library.md) | 2023-11-08 | accepted | **Nothing**: Anvil's runtime uses `utf8.len` to check that a remote's or a save's text is valid UTF-8; the stricter check only turns away more bad text |
| [new-require-by-string-semantics](https://github.com/luau-lang/rfcs/blob/master/docs/new-require-by-string-semantics.md) | 2023-11-16 | accepted | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| [require-by-string-aliases](https://github.com/luau-lang/rfcs/blob/master/docs/require-by-string-aliases.md) | 2023-11-30 | accepted | **Nothing now**: aliases are live on Roblox since 2026-12-07 (DevForum t/5022154); Anvil's planned `use "@game/..."` for a Luau module (language.md) is where step 10 meets them |
| [syntax-property-access-modifiers](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-property-access-modifiers.md) | 2024-01-12 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [keyof-type-operator](https://github.com/luau-lang/rfcs/blob/master/docs/keyof-type-operator.md) | 2024-01-16 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| `shared-self-types` | 2024-01-23 | removed 2026-10-13 | **Nothing**: withdrawn on 2026-10-13 (PR 193) |
| [syntax-leading-bar-and-ampersand](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-leading-bar-and-ampersand.md) | 2024-03-11 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [type-ascription-by-inhabitance](https://github.com/luau-lang/rfcs/blob/master/docs/type-ascription-by-inhabitance.md) | 2024-03-18 | accepted | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [syntax-attributes-functions](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-attributes-functions.md) | 2024-04-11 | accepted | **Nothing here**: attributes exist so `@native` can mark one function; whether Anvil writes `@native` per function is speed, in luau-runtime.md |
| `syntax-key-destructuring` | 2024-05-20 | removed 2024-06-14 | **Nothing**: withdrawn on 2024-06-14; Anvil plans its own `let (x, y) = pair` (language.md) |
| [syntax-attributes-functions-parameters](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-attributes-functions-parameters.md) | 2024-05-30 | accepted | **Nothing**: parameters for attributes, which Anvil writes none of today |
| [luau-mascot](https://github.com/luau-lang/rfcs/blob/master/docs/luau-mascot.md) | 2024-06-04 | accepted | **Nothing**: news about Luau, not a change |
| [syntax-attribute-functions-native](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-attribute-functions-native.md) | 2024-06-10 | accepted | **Nothing here**: speed, in luau-runtime.md |
| [index-type-operator](https://github.com/luau-lang/rfcs/blob/master/docs/index-type-operator.md) | 2024-06-10 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [rawget-type-operator](https://github.com/luau-lang/rfcs/blob/master/docs/rawget-type-operator.md) | 2024-06-20 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [reserve-dollar-sign](https://github.com/luau-lang/rfcs/blob/master/docs/reserve-dollar-sign.md) | 2024-06-25 | accepted | **Nothing**: `$` will never be Luau, and Anvil's own syntax never reaches Luau's |
| [syntax-attribute-functions-deprecated](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-attribute-functions-deprecated.md) | 2024-08-06 | accepted | **Nothing**: an attribute Luau's checker reads in Studio; Anvil's forms carry their own warnings |
| [function-inlining](https://github.com/luau-lang/rfcs/blob/master/docs/function-inlining.md) | 2024-08-06 | accepted | **Nothing**: Luau takes no inline hints; Anvil inlines itself where it pays (luau-runtime.md) |
| [user-defined-type-functions](https://github.com/luau-lang/rfcs/blob/master/docs/user-defined-type-functions.md) | 2024-08-28 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [vector-library](https://github.com/luau-lang/rfcs/blob/master/docs/vector-library.md) | 2024-09-11 | accepted | **Nothing new**: Anvil's output calls `vector.create` and the vector library |
| [amended-require-resolution](https://github.com/luau-lang/rfcs/blob/master/docs/amended-require-resolution.md) | 2024-09-25 | accepted | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| [function-math-map](https://github.com/luau-lang/rfcs/blob/master/docs/function-math-map.md) | 2024-10-16 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [support-for-thread-and-buffer-types-in-user-defined-type-functions](https://github.com/luau-lang/rfcs/blob/master/docs/support-for-thread-and-buffer-types-in-user-defined-type-functions.md) | 2024-12-03 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [vector-library-vector2-constructor](https://github.com/luau-lang/rfcs/blob/master/docs/vector-library-vector2-constructor.md) | 2024-12-09 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [function-buffer-bits](https://github.com/luau-lang/rfcs/blob/master/docs/function-buffer-bits.md) | 2024-12-13 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [function-math-lerp](https://github.com/luau-lang/rfcs/blob/master/docs/function-math-lerp.md) | 2025-01-07 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [support-for-generic-function-types-in-user-defined-type-functions](https://github.com/luau-lang/rfcs/blob/master/docs/support-for-generic-function-types-in-user-defined-type-functions.md) | 2025-01-08 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [metatable-type-functions](https://github.com/luau-lang/rfcs/blob/master/docs/metatable-type-functions.md) | 2025-02-04 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [explicit-type-parameter-instantiation](https://github.com/luau-lang/rfcs/blob/master/docs/explicit-type-parameter-instantiation.md) | 2025-02-21 | accepted | **Nothing**: this is pain 10's own form, `f<<T>>()`; Anvil learns a generic call's types from its values and plans `first[int](...)` for the rest |
| [negation-types](https://github.com/luau-lang/rfcs/blob/master/docs/negation-types.md) | 2025-02-24 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [relax-recursive-type-restriction](https://github.com/luau-lang/rfcs/blob/master/docs/relax-recursive-type-restriction.md) | 2025-03-05 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [method-type-issubtypeof](https://github.com/luau-lang/rfcs/blob/master/docs/method-type-issubtypeof.md) | 2025-04-02 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [abstract-module-paths-and-init-dot-luau](https://github.com/luau-lang/rfcs/blob/master/docs/abstract-module-paths-and-init-dot-luau.md) | 2025-04-08 | accepted | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| [types-library-optional](https://github.com/luau-lang/rfcs/blob/master/docs/types-library-optional.md) | 2025-04-25 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [function-vector-lerp](https://github.com/luau-lang/rfcs/blob/master/docs/function-vector-lerp.md) | 2025-08-14 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [udtf-is-extern](https://github.com/luau-lang/rfcs/blob/master/docs/udtf-is-extern.md) | 2025-08-21 | accepted | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| [config-luauconfig](https://github.com/luau-lang/rfcs/blob/master/docs/config-luauconfig.md) | 2025-10-22 | accepted | **Nothing now**: Roblox's `.config` ModuleScript holds require aliases (t/5022154); step 10 may write one for a game's packages |
| [math-isnan-isfinite-isinf](https://github.com/luau-lang/rfcs/blob/master/docs/math-isnan-isfinite-isinf.md) | 2025-11-03 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| [math-constants](https://github.com/luau-lang/rfcs/blob/master/docs/math-constants.md) | 2026-02-11 | accepted | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| `type-long-integer` | 2026-02-12 | removed 2026-11-20 | **Adds pain 7, in the end**: the 64-bit integer type was accepted, built behind flags and withdrawn on 2026-11-20; Anvil's `int` is a float its checker keeps whole |
| [const-keyword](https://github.com/luau-lang/rfcs/blob/master/docs/const-keyword.md) | 2026-02-24 | accepted | **Nothing**: `const` compiles to the same bytecode as a local nothing reassigns (luau.md), and Anvil already writes a constant's value where it is read (`-O1`). Parses on Roblox (checked 2026-12-14) |
| [export-keyword](https://github.com/luau-lang/rfcs/blob/master/docs/export-keyword.md) | 2026-04-27 | accepted | **Nothing**: an Anvil game is one module per side and exports nothing; export by value is a Studio beta (t/4988432) |
| [syntax-classes](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-classes.md) | 2026-04-27 | accepted | **Nothing yet**: classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [support-for-cyclic-requires](https://github.com/luau-lang/rfcs/blob/master/docs/support-for-cyclic-requires.md) | 2026-06-02 | accepted | **Nothing**: an Anvil game requires nothing at run time; eases pain 25 for Luau writers once it leaves beta (t/4988432) |
| [function-coroutine-finally](https://github.com/luau-lang/rfcs/blob/master/docs/function-coroutine-finally.md) | 2026-10-16 | accepted | **Opens: Start now, "Thread cleanup"**: live on Roblox: checked 2026-12-14, its callback runs when `task.cancel` ends a thread and when a thread errors. Anvil's `until owner` cancels threads, and a cancelled thread's own cleanup could now run |
| [do-not-implement-jsx](https://github.com/luau-lang/rfcs/blob/master/docs/do-not-implement-jsx.md) | 2026-11-25 | accepted | **Nothing**: keeps pain 40 Anvil's to answer: Luau won't grow a screen syntax |
| [syntax-conditional-bindings](https://github.com/luau-lang/rfcs/blob/master/docs/syntax-conditional-bindings.md) | 2026-12-04 | accepted | **Nothing**: `if local` and `while local` compile to the same bytecode as `local x = e if x then` (luau.md); Anvil already writes the long form. Live on Roblox (checked 2026-12-14). Eases pain 1 a little for Luau writers |

## RFC pull requests, luau-lang/rfcs

| PR | Title | State, date | For Anvil |
|---|---|---|---|
| [1](https://github.com/luau-lang/rfcs/pull/1) | Stricter utf8 library validation | merged, 2023-11-08 | **Merged**: as `behavior-stricter-utf8-library.md`; see its RFC line |
| [2](https://github.com/luau-lang/rfcs/pull/2) | Loosening the recursive type restriction | closed, 2025-03-26 | **Nothing**: closed without merging |
| [3](https://github.com/luau-lang/rfcs/pull/3) | Add RFC for syntax for property access | closed, 2023-12-07 | **Nothing**: closed without merging |
| [4](https://github.com/luau-lang/rfcs/pull/4) | Add RFC on API evolution | closed, 2025-12-09 | **Nothing**: closed; about the RFC process |
| [5](https://github.com/luau-lang/rfcs/pull/5) | Add RFC for shared self | merged, 2024-01-23 | **Merged**: as `shared-self-types.md`; see its RFC line |
| [6](https://github.com/luau-lang/rfcs/pull/6) | RFC: New Require By String Semantics | merged, 2023-11-16 | **Merged**: as `new-require-by-string-semantics.md`; see its RFC line |
| [7](https://github.com/luau-lang/rfcs/pull/7) | RFC: Require by string with aliases | merged, 2023-11-30 | **Merged**: as `require-by-string-aliases.md`; see its RFC line |
| [8](https://github.com/luau-lang/rfcs/pull/8) | Add stale workflow for PRs | merged, 2023-11-08 | **Nothing**: the RFC process |
| [9](https://github.com/luau-lang/rfcs/pull/9) | Fix signature of buffer.tostring in the buffer RFC | merged, 2023-11-08 | **Merged**: an edit to `type-byte-buffer.md`; see its RFC line |
| [10](https://github.com/luau-lang/rfcs/pull/10) | Attributes for functions | merged, 2024-04-11 | **Merged**: as `syntax-attributes-functions.md`; see its RFC line |
| [11](https://github.com/luau-lang/rfcs/pull/11) | RFC: Exact Table Types | closed, 2026-10-28 | **Nothing**: closed without merging on 2026-10-28; luau-coming.md listed its state as unreadable (corrected) |
| [12](https://github.com/luau-lang/rfcs/pull/12) | Add RFC for buffer varint encoding | closed, 2025-05-27 | **Nothing**: closed without merging |
| [13](https://github.com/luau-lang/rfcs/pull/13) | create `github:luau-lang/awesome` repository | closed, 2023-12-15 | **Nothing**: closed; about the RFC process |
| [14](https://github.com/luau-lang/rfcs/pull/14) | Updates to require by string RFCs | merged, 2023-12-12 | **Merged**: an edit to `new-require-by-string-semantics.md`, `require-by-string-aliases.md`; see its RFC line |
| [15](https://github.com/luau-lang/rfcs/pull/15) | RFC: Syntax for read- and write- access to properties | merged, 2024-01-13 | **Merged**: as `syntax-property-access-modifiers.md`; see its RFC line |
| [16](https://github.com/luau-lang/rfcs/pull/16) | RFC: `keyof` and `rawkeyof` type operators | merged, 2024-01-16 | **Merged**: as `keyof-type-operator.md`; see its RFC line |
| [17](https://github.com/luau-lang/rfcs/pull/17) | Status update on bit32.byteswap and buffer | merged, 2023-12-15 | **Merged**: an edit to `function-bit32-byteswap.md`, `type-byte-buffer.md`; see its RFC line |
| [18](https://github.com/luau-lang/rfcs/pull/18) | RFC: buffer.readbits/writebits | merged, 2024-12-14 | **Merged**: as `function-buffer-bits.md`; see its RFC line |
| [19](https://github.com/luau-lang/rfcs/pull/19) | RFC: Polymorphic Table Types | closed, 2024-01-11 | **Nothing**: closed without merging |
| [20](https://github.com/luau-lang/rfcs/pull/20) | RFC: Format Specification for String Interpolation | closed, 2025-05-27 | **Nothing**: closed without merging |
| [21](https://github.com/luau-lang/rfcs/pull/21) | RFC: Trailing commas in calls, function defs, and function type defs | closed, 2024-07-18 | **Nothing**: closed without merging |
| [22](https://github.com/luau-lang/rfcs/pull/22) | Update new-require-by-string-semantics.md | merged, 2024-06-18 | **Merged**: an edit to `new-require-by-string-semantics.md`; see its RFC line |
| [23](https://github.com/luau-lang/rfcs/pull/23) | RFC: If statement initializers | closed, 2025-12-10 | **Nothing**: closed; `if local` was accepted as conditional bindings (PR 238) |
| [24](https://github.com/luau-lang/rfcs/pull/24) | Key destructuring (`local {.a, .b} = t`) | merged, 2024-05-21 | **Merged**: as `syntax-key-destructuring.md`; see its RFC line |
| [25](https://github.com/luau-lang/rfcs/pull/25) | Allow leading `\|` and `&` in types | merged, 2024-03-11 | **Merged**: as `syntax-leading-bar-and-ampersand.md`; see its RFC line |
| [26](https://github.com/luau-lang/rfcs/pull/26) | Shorthand field initialization syntax | closed, 2024-07-22 | **Nothing**: closed without merging |
| [27](https://github.com/luau-lang/rfcs/pull/27) | Improved type checking rules of cast operator | merged, 2024-03-19 | **Merged**: as `type-ascription-by-inhabitance.md`; see its RFC line |
| [28](https://github.com/luau-lang/rfcs/pull/28) | RFC: `buffer.random` for cryptographically secure randomness | closed, 2024-04-18 | **Nothing**: closed without merging |
| [29](https://github.com/luau-lang/rfcs/pull/29) | RFC: Negation types | merged, 2025-02-24 | **Merged**: as `negation-types.md`; see its RFC line |
| [30](https://github.com/luau-lang/rfcs/pull/30) | RFC: Function Attribute Parameters | merged, 2024-05-30 | **Merged**: as `syntax-attributes-functions-parameters.md`; see its RFC line |
| [31](https://github.com/luau-lang/rfcs/pull/31) | RFC: Native Attribute for Functions | merged, 2024-06-10 | **Merged**: as `syntax-attribute-functions-native.md`; see its RFC line |
| [32](https://github.com/luau-lang/rfcs/pull/32) | RFC: 24-bit integer support for buffers | closed, 2024-04-18 | **Nothing**: closed without merging |
| [33](https://github.com/luau-lang/rfcs/pull/33) | Update attributes for functions RFC with more reasons against comments | merged, 2024-05-08 | **Merged**: an edit to `syntax-attributes-functions.md`; see its RFC line |
| [34](https://github.com/luau-lang/rfcs/pull/34) | RFC: Vector library | merged, 2024-09-11 | **Merged**: as `vector-library.md`; see its RFC line |
| [35](https://github.com/luau-lang/rfcs/pull/35) | RFC: Lambda Function Syntax | closed, 2024-05-31 | **Nothing**: closed without merging |
| [36](https://github.com/luau-lang/rfcs/pull/36) | RFC: `table.pretty`, changing print to pretty print tables | closed, 2024-06-18 | **Nothing**: closed without merging |
| [37](https://github.com/luau-lang/rfcs/pull/37) | RFC: An official mascot for Luau | merged, 2024-06-04 | **Merged**: as `luau-mascot.md`; see its RFC line |
| [38](https://github.com/luau-lang/rfcs/pull/38) | RFC: `index` Type Operator | merged, 2024-06-10 | **Merged**: as `index-type-operator.md`; see its RFC line |
| [39](https://github.com/luau-lang/rfcs/pull/39) | RFC: `rawget` Type Operator | merged, 2024-06-20 | **Merged**: as `rawget-type-operator.md`; see its RFC line |
| [40](https://github.com/luau-lang/rfcs/pull/40) | Update codeblocks' language to use luau | merged, 2024-06-10 | **Merged**: an edit to `behavior-eq-metamethod.md`, `disallow-proposals-leading-to-ambiguity-in-grammar.md`, `function-bit32-byteswap.md`, `function-bit32-countlz-countrz.md`, `function-debug-info.md`,… |
| [41](https://github.com/luau-lang/rfcs/pull/41) | RFC: Stable Sort | open, 2024-06-10 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [42](https://github.com/luau-lang/rfcs/pull/42) | RFC: Export Keyword for Values | closed, 2026-04-29 | **Nothing**: closed; export by value was accepted as `export-keyword.md` |
| [43](https://github.com/luau-lang/rfcs/pull/43) | Renamed all instances of type operators to type functions | merged, 2024-06-20 | **Merged**: an edit to `index-type-operator.md`, `keyof-type-operator.md`, `rawget-type-operator.md`; see its RFC line |
| [44](https://github.com/luau-lang/rfcs/pull/44) | RFC: Reserve the dollar sign token to be forever unused | merged, 2024-06-25 | **Merged**: as `reserve-dollar-sign.md`; see its RFC line |
| [45](https://github.com/luau-lang/rfcs/pull/45) | RFC: User Defined Type Functions | merged, 2024-08-28 | **Merged**: as `user-defined-type-functions.md`; see its RFC line |
| [46](https://github.com/luau-lang/rfcs/pull/46) | Add `Implemented` status for the "Attributes (for Functions)" RFC | merged, 2024-07-22 | **Merged**: an edit to `syntax-attributes-functions.md`; see its RFC line |
| [47](https://github.com/luau-lang/rfcs/pull/47) | Add Implemented status for the "Native Attribute for Functions" RFC | merged, 2024-07-22 | **Merged**: an edit to `syntax-attribute-functions-native.md`; see its RFC line |
| [48](https://github.com/luau-lang/rfcs/pull/48) | RFC: Deprecated Attribute for Functions | merged, 2024-08-06 | **Merged**: as `syntax-attribute-functions-deprecated.md`; see its RFC line |
| [49](https://github.com/luau-lang/rfcs/pull/49) | RFC: No Support for Function Inlining | merged, 2024-08-06 | **Merged**: as `function-inlining.md`; see its RFC line |
| [50](https://github.com/luau-lang/rfcs/pull/50) | RFC: Constraints on generic parameters | open, 2024-07-23 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [51](https://github.com/luau-lang/rfcs/pull/51) | Draft and Discussion to figure out custom namecall self type definition | closed, 2025-12-09 | **Nothing**: closed without merging |
| [52](https://github.com/luau-lang/rfcs/pull/52) | RFC: Tau constant | closed, 2024-08-19 | **Nothing**: closed without merging |
| [53](https://github.com/luau-lang/rfcs/pull/53) | RFC: `or return` syntax | closed, 2026-10-27 | **Nothing**: closed; Anvil ends early on `nil` with `??` and `try` (game 9) |
| [54](https://github.com/luau-lang/rfcs/pull/54) | Add `lerp` to the standard `math` library | closed, 2024-12-16 | **Nothing**: closed without merging |
| [55](https://github.com/luau-lang/rfcs/pull/55) | Add `math.map` to the standard library | merged, 2024-10-16 | **Merged**: as `function-math-map.md`; see its RFC line |
| [56](https://github.com/luau-lang/rfcs/pull/56) | RFC: Amended Require Syntax and Resolution Semantics | merged, 2024-09-25 | **Merged**: as `amended-require-resolution.md`; see its RFC line |
| [57](https://github.com/luau-lang/rfcs/pull/57) | Adjust signature for properties method in user-defined type functions RFC. | merged, 2024-09-23 | **Merged**: an edit to `user-defined-type-functions.md`; see its RFC line |
| [58](https://github.com/luau-lang/rfcs/pull/58) | RFC: Type Metamethod Support | closed, 2024-10-04 | **Nothing**: closed without merging |
| [59](https://github.com/luau-lang/rfcs/pull/59) | Fix table formatting in user-defined-type-functions.md | merged, 2024-10-10 | **Merged**: an edit to `user-defined-type-functions.md`; see its RFC line |
| [60](https://github.com/luau-lang/rfcs/pull/60) | RFC: Named Function Expressions | closed, 2024-11-07 | **Nothing**: closed without merging |
| [61](https://github.com/luau-lang/rfcs/pull/61) | Move mascot.png to fix website. | merged, 2024-10-21 | **Merged**: an edit to `luau-mascot.md`; see its RFC line |
| [62](https://github.com/luau-lang/rfcs/pull/62) | Add 'Status: Implemented' to require-by-string RFCs | merged, 2025-01-24 | **Merged**: an edit to `amended-require-resolution.md`, `new-require-by-string-semantics.md`, `require-by-string-aliases.md`; see its RFC line |
| [63](https://github.com/luau-lang/rfcs/pull/63) | RFC: switch for statements | closed, 2025-02-15 | **Nothing**: closed; Anvil has `match` (pain 4) |
| [64](https://github.com/luau-lang/rfcs/pull/64) | RFC: buffer swap byte range | closed, 2024-11-04 | **Nothing**: closed without merging |
| [65](https://github.com/luau-lang/rfcs/pull/65) | Update syntax-leading-bar-and-ampersand.md | merged, 2025-05-27 | **Merged**: an edit to `syntax-leading-bar-and-ampersand.md`; see its RFC line |
| [66](https://github.com/luau-lang/rfcs/pull/66) | RFC: buffer swap variable byte range | closed, 2024-11-28 | **Nothing**: closed without merging |
| [67](https://github.com/luau-lang/rfcs/pull/67) | Named function type returns | closed, 2025-01-24 | **Nothing**: closed without merging |
| [68](https://github.com/luau-lang/rfcs/pull/68) | Update old require-by-string RFCs with information about amendments | merged, 2025-01-24 | **Merged**: an edit to `new-require-by-string-semantics.md`, `require-by-string-aliases.md`; see its RFC line |
| [69](https://github.com/luau-lang/rfcs/pull/69) | RFC: Metatable type functions | merged, 2025-02-04 | **Merged**: as `metatable-type-functions.md`; see its RFC line |
| [70](https://github.com/luau-lang/rfcs/pull/70) | RFC: Unique syntax for metatable types | closed, 2025-09-06 | **Nothing**: closed without merging |
| [71](https://github.com/luau-lang/rfcs/pull/71) | RFC: Allow `xpcall` error handlers to yield | closed, 2024-12-12 | **Nothing**: closed without merging |
| [72](https://github.com/luau-lang/rfcs/pull/72) | RFC: Result type function | closed, 2025-03-26 | **Nothing**: closed without merging |
| [73](https://github.com/luau-lang/rfcs/pull/73) | Allow `table.clone` to copy tables with locked metatables | closed, 2024-11-18 | **Nothing**: closed without merging |
| [74](https://github.com/luau-lang/rfcs/pull/74) | Add RFC for 2-component vector constructor | merged, 2024-12-09 | **Merged**: as `vector-library-vector2-constructor.md`; see its RFC line |
| [75](https://github.com/luau-lang/rfcs/pull/75) | Add RFC for shorter vector constructor | closed, 2025-03-26 | **Nothing**: closed without merging |
| [76](https://github.com/luau-lang/rfcs/pull/76) | amended require resolution for `init` files | closed, 2025-01-24 | **Nothing**: closed without merging |
| [77](https://github.com/luau-lang/rfcs/pull/77) | RFC: Support for thread and buffer Types in User-Defined Type Functions | merged, 2024-12-03 | **Merged**: as `support-for-thread-and-buffer-types-in-user-defined-type-functions.md`; see its RFC line |
| [78](https://github.com/luau-lang/rfcs/pull/78) | RFC: Amended Require Syntax | closed, 2024-11-23 | **Nothing**: closed without merging |
| [79](https://github.com/luau-lang/rfcs/pull/79) | RFC: Do not allow amendments to require by string that break compatibility | closed, 2025-01-25 | **Nothing**: closed without merging |
| [80](https://github.com/luau-lang/rfcs/pull/80) | RFC: Absolute Require Syntax | closed, 2025-01-24 | **Nothing**: closed without merging |
| [81](https://github.com/luau-lang/rfcs/pull/81) | RFC: Do not change init.luau or relative require semantics | closed, 2024-11-23 | **Nothing**: closed without merging |
| [82](https://github.com/luau-lang/rfcs/pull/82) | RFC: Support Generics in Metamethods | open, 2024-11-26 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [83](https://github.com/luau-lang/rfcs/pull/83) | RFC: Add a `@mustuse` function attribute | open, 2024-11-29 | **Nothing now**: open; an attribute or lint for code people write in Studio |
| [84](https://github.com/luau-lang/rfcs/pull/84) | RFC: Do Not Release Unfinished Features | closed, 2024-12-01 | **Nothing**: closed; about the RFC process |
| [85](https://github.com/luau-lang/rfcs/pull/85) | RFC: Support for Generic Types and Packs in User-Defined Type Functions | merged, 2025-01-08 | **Merged**: as `support-for-generic-function-types-in-user-defined-type-functions.md`; see its RFC line |
| [86](https://github.com/luau-lang/rfcs/pull/86) | RFC: Add function math.lerp | merged, 2025-01-07 | **Merged**: as `function-math-lerp.md`; see its RFC line |
| [87](https://github.com/luau-lang/rfcs/pull/87) | RFC: Generic Constraints | closed, 2026-03-18 | **Nothing**: closed without merging |
| [88](https://github.com/luau-lang/rfcs/pull/88) | Allow table.clone to copy tables with locked metatables | closed, 2026-09-19 | **Nothing**: closed without merging |
| [89](https://github.com/luau-lang/rfcs/pull/89) | RFC: Add a global `eprint` function for printing to `stderr` | closed, 2025-01-29 | **Nothing**: closed without merging |
| [90](https://github.com/luau-lang/rfcs/pull/90) | RFC: Explicit type parameter instantiation | merged, 2025-02-21 | **Merged**: as `explicit-type-parameter-instantiation.md`; see its RFC line |
| [91](https://github.com/luau-lang/rfcs/pull/91) | RFC: Function default arguments | open, 2025-01-14 | **Nothing now**: open; Anvil plans defaults on a named `fn` (language.md) |
| [92](https://github.com/luau-lang/rfcs/pull/92) | Relax the recursive type restriction. | merged, 2025-03-05 | **Merged**: as `relax-recursive-type-restriction.md`; see its RFC line |
| [93](https://github.com/luau-lang/rfcs/pull/93) | Fix `table.newtype` argument | merged, 2025-01-24 | **Merged**: an edit to `user-defined-type-functions.md`; see its RFC line |
| [94](https://github.com/luau-lang/rfcs/pull/94) | Multiple indexing | closed, 2025-01-28 | **Nothing**: closed without merging |
| [95](https://github.com/luau-lang/rfcs/pull/95) | Structure matching syntax | open, 2025-01-29 | **Nothing now**: open; structure matching, which Anvil's `match` already does (pain 4); a new keyword would be caught by luau-soft-words |
| [96](https://github.com/luau-lang/rfcs/pull/96) | Update read-only and write-only syntax | merged, 2025-01-29 | **Merged**: an edit to `property-readonly.md`, `property-writeonly.md`; see its RFC line |
| [97](https://github.com/luau-lang/rfcs/pull/97) | Scoped Module Imports | open, 2025-02-01 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [98](https://github.com/luau-lang/rfcs/pull/98) | Implicitly resolve exported type of same name as the module | closed, 2026-10-26 | **Nothing**: closed without merging |
| [99](https://github.com/luau-lang/rfcs/pull/99) | RFC: Glob imports | closed, 2026-12-10 | **Nothing**: closed on 2026-12-10; an Anvil game requires nothing |
| [100](https://github.com/luau-lang/rfcs/pull/100) | Pattern and match expression syntax | open, 2025-02-21 | **Nothing now**: open; `match`, which Anvil already has (pain 4); a new keyword would be caught by luau-soft-words |
| [101](https://github.com/luau-lang/rfcs/pull/101) | type:issubtypeof | merged, 2025-04-02 | **Merged**: as `method-type-issubtypeof.md`; see its RFC line |
| [102](https://github.com/luau-lang/rfcs/pull/102) | Update implementation status of various RFCs | merged, 2025-02-21 | **Merged**: an edit to `function-buffer-bits.md`, `function-math-lerp.md`, `function-math-map.md`, `index-type-operator.md`, `keyof-type-operator.md`, `rawget-type-operator.md`; see its RFC line |
| [103](https://github.com/luau-lang/rfcs/pull/103) | Import syntax | open, 2025-02-21 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [104](https://github.com/luau-lang/rfcs/pull/104) | RFC: math.fma | closed, 2025-02-24 | **Nothing**: closed without merging |
| [105](https://github.com/luau-lang/rfcs/pull/105) | Correct `:readparent()` and `:writeparent()` for `:parent()` within the user defined type functions RFC | closed, 2025-02-26 | **Nothing**: closed without merging |
| [106](https://github.com/luau-lang/rfcs/pull/106) | Add eager inference annotation for polymorphic types | open, 2025-03-07 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [107](https://github.com/luau-lang/rfcs/pull/107) | Frozen table syntax | closed, 2025-03-10 | **Nothing**: closed without merging |
| [108](https://github.com/luau-lang/rfcs/pull/108) | Precision parameter in math.round | closed, 2025-03-10 | **Nothing**: closed without merging |
| [109](https://github.com/luau-lang/rfcs/pull/109) | Adjust the meaning of relative `require()` calls within `init.luau` | merged, 2025-04-08 | **Merged**: as `abstract-module-paths-and-init-dot-luau.md`; see its RFC line |
| [110](https://github.com/luau-lang/rfcs/pull/110) | RFC: `if` and `while` statement initializers (`if local` and `while local` statements) | closed, 2026-12-07 | **Nothing**: closed on 2026-12-07; conditional bindings (PR 238) took its place |
| [111](https://github.com/luau-lang/rfcs/pull/111) | Propose SYNTAX; Walrus-Operator | closed, 2025-04-21 | **Nothing**: closed without merging |
| [112](https://github.com/luau-lang/rfcs/pull/112) | Propose: Syntax-types-number-literals.md | open, 2025-04-04 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [113](https://github.com/luau-lang/rfcs/pull/113) | Implicitly convert strings in type userdata methods that accept a `key` arg and allow strings as keys in the `props` table of `types.newtable` | open, 2025-04-07 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [114](https://github.com/luau-lang/rfcs/pull/114) | types.optional | merged, 2025-04-25 | **Merged**: as `types-library-optional.md`; see its RFC line |
| [115](https://github.com/luau-lang/rfcs/pull/115) | RFC: Support for Type Packs in User-Defined Type Functions | closed, 2025-04-12 | **Nothing**: closed without merging |
| [116](https://github.com/luau-lang/rfcs/pull/116) | RFC: Support for Type Packs in User-Defined Type Functions | open, 2025-04-12 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [117](https://github.com/luau-lang/rfcs/pull/117) | RFC: Support Variadic User-Defined Type Functions | open, 2025-04-12 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [118](https://github.com/luau-lang/rfcs/pull/118) | RFC: Declaration syntax | open, 2025-04-21 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [119](https://github.com/luau-lang/rfcs/pull/119) | Unordered `table.remove()` | closed, 2025-04-23 | **Nothing**: closed without merging |
| [120](https://github.com/luau-lang/rfcs/pull/120) | Revise `types.optional` to not duplicate unions. | merged, 2025-04-25 | **Merged**: an edit to `types-library-optional.md`; see its RFC line |
| [121](https://github.com/luau-lang/rfcs/pull/121) | RFC: Definition files specified in luaurc | open, 2025-04-27 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [122](https://github.com/luau-lang/rfcs/pull/122) | RFC: 'noinfer' Type Operator | open, 2025-05-06 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [123](https://github.com/luau-lang/rfcs/pull/123) | RFC: Nominal typing | open, 2025-05-27 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [124](https://github.com/luau-lang/rfcs/pull/124) | RFC: Type Guards | open, 2025-05-28 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [125](https://github.com/luau-lang/rfcs/pull/125) | RFC: Support Luau-syntax configuration files | merged, 2025-10-22 | **Merged**: as `config-luauconfig.md`; see its RFC line |
| [126](https://github.com/luau-lang/rfcs/pull/126) | RFC: `RedundantCast` lint rule | open, 2025-06-17 | **Nothing now**: open; an attribute or lint for code people write in Studio |
| [127](https://github.com/luau-lang/rfcs/pull/127) | RFC: Indexing syntax when using long strings | open, 2025-06-29 | **Nothing now**: open; new Luau syntax for people writing Luau; if it lands as a full keyword, the luau-soft-words case catches a clash with Anvil's names |
| [128](https://github.com/luau-lang/rfcs/pull/128) | noinline attribute | open, 2025-07-06 | **Nothing now**: open; an attribute or lint for code people write in Studio |
| [129](https://github.com/luau-lang/rfcs/pull/129) | RFC: type externname - Method to get an `ExternType`'s name | open, 2025-07-14 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [130](https://github.com/luau-lang/rfcs/pull/130) | RFC: Table Destructuring Syntax | closed, 2025-07-30 | **Nothing**: closed; Anvil plans `let (x, y) = pair` (language.md) |
| [131](https://github.com/luau-lang/rfcs/pull/131) | RFC: Rename tag "class" to "extern" for ExternType | merged, 2025-08-21 | **Merged**: as `udtf-is-extern.md`; see its RFC line |
| [132](https://github.com/luau-lang/rfcs/pull/132) | RFC: Add vector.lerp function | merged, 2025-08-14 | **Merged**: as `function-vector-lerp.md`; see its RFC line |
| [133](https://github.com/luau-lang/rfcs/pull/133) | RFC: Octal integer literals | open, 2025-08-04 | **Nothing**: open; Anvil writes every number in decimal |
| [134](https://github.com/luau-lang/rfcs/pull/134) | RFC: Table Dictionary Length | closed, 2025-09-29 | **Nothing**: closed without merging |
| [135](https://github.com/luau-lang/rfcs/pull/135) | RFC: Function Calls with Named Arguments | closed, 2025-09-14 | **Nothing**: closed; Anvil has named arguments (`Shape(class: 1)`) |
| [136](https://github.com/luau-lang/rfcs/pull/136) | Documentation Comments | closed, 2025-09-19 | **Nothing**: closed without merging |
| [137](https://github.com/luau-lang/rfcs/pull/137) | RFC: Function Parameter Names in User-Defined Type Functions | open, 2025-08-28 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [138](https://github.com/luau-lang/rfcs/pull/138) | Add a note about explicit type instantiation and metatables | merged, 2025-11-21 | **Merged**: an edit to `explicit-type-parameter-instantiation.md`; see its RFC line |
| [139](https://github.com/luau-lang/rfcs/pull/139) | [replaced] RFC: `coroutine.noyield()` function | closed, 2025-09-10 | **Nothing**: closed without merging |
| [140](https://github.com/luau-lang/rfcs/pull/140) | RFC: function `coroutine.noyield(fn, ...)` | closed, 2026-09-19 | **Nothing**: closed without merging |
| [141](https://github.com/luau-lang/rfcs/pull/141) | RFC: NoInline Attribute for Functions | closed, 2025-09-19 | **Nothing**: closed without merging |
| [142](https://github.com/luau-lang/rfcs/pull/142) | Create string-build-function.md | closed, 2025-09-22 | **Nothing**: closed without merging |
| [143](https://github.com/luau-lang/rfcs/pull/143) | RFC: Single-quoted strings as singletons. | closed, 2026-01-08 | **Nothing**: closed without merging |
| [144](https://github.com/luau-lang/rfcs/pull/144) | RFC: Add `math.isnan`, `math.isinf` and `math.isfinite` to Math Library | merged, 2025-11-03 | **Merged**: as `math-isnan-isfinite-isinf.md`; see its RFC line |
| [145](https://github.com/luau-lang/rfcs/pull/145) | Amendment: Allow require aliases to reference other aliases | merged, 2025-10-30 | **Merged**: an edit to `require-by-string-aliases.md`: aliases may name other aliases |
| [146](https://github.com/luau-lang/rfcs/pull/146) | RFC: Empty Statement Syntax | open, 2025-10-29 | **Nothing now**: open; Anvil writes no empty statements |
| [147](https://github.com/luau-lang/rfcs/pull/147) | Allow attributes to be used on types, variables, fields, and classes | open, 2025-11-04 | **Nothing now**: open; an attribute or lint for code people write in Studio |
| [148](https://github.com/luau-lang/rfcs/pull/148) | [Fix] Allow `types.newtable` read/write property parameters to be optional | merged, 2025-11-06 | **Merged**: an edit to `user-defined-type-functions.md`; see its RFC line |
| [149](https://github.com/luau-lang/rfcs/pull/149) | RFC: Table Pre-Allocation Improvements | open, 2025-11-13 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [150](https://github.com/luau-lang/rfcs/pull/150) | RFC: Multiline string interpolation | open, 2025-11-20 | **Nothing now**: open; Anvil writes every interpolated string on one line |
| [151](https://github.com/luau-lang/rfcs/pull/151) | RFC: Use local initializers as the upper bound | open, 2025-11-20 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [152](https://github.com/luau-lang/rfcs/pull/152) | RFC: math.truncate | closed, 2026-03-05 | **Nothing**: closed without merging |
| [153](https://github.com/luau-lang/rfcs/pull/153) | RFC: 64-bit Integer Type | merged, 2026-02-12 | **Merged**: as `type-long-integer.md`, withdrawn on 2026-11-20 by PR 269: adds pain 7, in the end |
| [154](https://github.com/luau-lang/rfcs/pull/154) | Implement sorting in index.md | closed, 2026-03-05 | **Nothing**: closed; about the RFC process |
| [155](https://github.com/luau-lang/rfcs/pull/155) | RFC: Extend buffer with a metatable | open, 2025-12-04 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [156](https://github.com/luau-lang/rfcs/pull/156) | Update Implementation Status of several RFCs | merged, 2025-12-05 | **Merged**: an edit to `abstract-module-paths-and-init-dot-luau.md`, `config-luauconfig.md`, `explicit-type-parameter-instantiation.md`, `function-vector-lerp.md`, `luau-mascot.md`, `math-isnan-isfinite-isinf.md`; see its RFC line |
| [157](https://github.com/luau-lang/rfcs/pull/157) | RFC: Table Sealing and Unsealing lightweight control | closed, 2025-12-09 | **Nothing**: closed without merging |
| [158](https://github.com/luau-lang/rfcs/pull/158) | RFC: @widenable attribute - Extendable tables for function-returned tables with an unique reference | closed, 2025-12-13 | **Nothing**: closed without merging |
| [159](https://github.com/luau-lang/rfcs/pull/159) | Add native JSX syntax support | closed, 2026-10-27 | **Nothing**: closed; Luau then said no to JSX (PR 276), which keeps pain 40 Anvil's |
| [160](https://github.com/luau-lang/rfcs/pull/160) | Align tonumber with current Luau number syntax | closed, 2026-02-27 | **Nothing**: closed without merging |
| [161](https://github.com/luau-lang/rfcs/pull/161) | fix index-type-operator RFC to align with runtime behavior | open, 2025-12-26 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [162](https://github.com/luau-lang/rfcs/pull/162) | [RFC] add `newindex` and `rawset` type functions | closed, 2025-12-27 | **Nothing**: closed without merging |
| [163](https://github.com/luau-lang/rfcs/pull/163) | [RFC] `buffer.slice` | closed, 2026-01-03 | **Nothing**: closed without merging |
| [164](https://github.com/luau-lang/rfcs/pull/164) | [RFC] `buffer.freeze` | closed, 2026-01-03 | **Nothing**: closed without merging |
| [165](https://github.com/luau-lang/rfcs/pull/165) | [RFC] Amend Global Type Functions to Accomodate Read & Write Keys | open, 2025-12-27 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [166](https://github.com/luau-lang/rfcs/pull/166) | Const Keyword for Local Declarations | merged, 2026-02-24 | **Merged**: as `const-keyword.md`; `const` compiles to the same bytecode as a local nothing reassigns (luau.md), and Anvil already writes a constant's value where it is read (`-O1`). Parses on Roblox (checked 2026-12-14) |
| [167](https://github.com/luau-lang/rfcs/pull/167) | Syntax editions | closed, 2026-09-19 | **Nothing**: closed; editions would have let Luau add keywords without breaking code |
| [168](https://github.com/luau-lang/rfcs/pull/168) | RFC: Precise lint silencing | open, 2026-01-23 | **Nothing now**: open; finer than the `--!nolint` the Start-now task puts on Anvil's output |
| [169](https://github.com/luau-lang/rfcs/pull/169) | RFC: Math constants | merged, 2026-02-11 | **Merged**: as `math-constants.md`; see its RFC line |
| [170](https://github.com/luau-lang/rfcs/pull/170) | RFC: Interpolated string function calls | open, 2026-01-29 | **Nothing now**: open; new Luau syntax for people writing Luau; if it lands as a full keyword, the luau-soft-words case catches a clash with Anvil's names |
| [171](https://github.com/luau-lang/rfcs/pull/171) | Add optional chaining to Luau | closed, 2026-03-05 | **Nothing**: closed on 2026-03-05; Luau declined `?.` again, and Anvil has its own (game 9) |
| [172](https://github.com/luau-lang/rfcs/pull/172) | RFC: Distinct Types | closed, 2026-02-09 | **Nothing**: closed without merging |
| [173](https://github.com/luau-lang/rfcs/pull/173) | RFC: Unique types | open, 2026-02-09 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [174](https://github.com/luau-lang/rfcs/pull/174) | Amend 64-bit Integer RFC | closed, 2026-02-13 | **Adds pain 7, in the end**: the 64-bit integer type was accepted, built behind flags and withdrawn on 2026-11-20; Anvil's `int` is a float its checker keeps whole |
| [175](https://github.com/luau-lang/rfcs/pull/175) | RFC: Basic and Unambiguous Integer Operators | closed, 2026-02-13 | **Adds pain 7, in the end**: the 64-bit integer type was accepted, built behind flags and withdrawn on 2026-11-20; Anvil's `int` is a float its checker keeps whole |
| [176](https://github.com/luau-lang/rfcs/pull/176) | Extend design/drawbacks/alternatives in integer type proposal | merged, 2026-02-16 | **Merged**: an edit to `type-long-integer.md`, withdrawn later |
| [177](https://github.com/luau-lang/rfcs/pull/177) | Type only imports for Luau | open, 2026-02-17 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [178](https://github.com/luau-lang/rfcs/pull/178) | Built-in Object Validation with Type Functions | closed, 2026-02-23 | **Nothing**: closed without merging |
| [179](https://github.com/luau-lang/rfcs/pull/179) | Mutable before return Export-by-Value Semantics | merged, 2026-04-27 | **Merged**: an edit to `export-keyword.md` |
| [180](https://github.com/luau-lang/rfcs/pull/180) | RFC: Add vector.sqrmagnitude function | closed, 2026-12-06 | **Nothing**: closed on 2026-12-06 (luau-coming.md listed it open; corrected) |
| [181](https://github.com/luau-lang/rfcs/pull/181) | Type Functions Parameter Names Rfc | closed, 2026-03-10 | **Nothing**: closed without merging |
| [182](https://github.com/luau-lang/rfcs/pull/182) | RFC: 64-bit integer type proposal improvements | merged, 2026-03-25 | **Merged**: an edit to `type-long-integer.md` and `math-constants.md` |
| [183](https://github.com/luau-lang/rfcs/pull/183) | RFC: N-Dimensional Vectors | closed, 2026-06-26 | **Nothing**: closed without merging |
| [184](https://github.com/luau-lang/rfcs/pull/184) | Revert "Introduction of 'const' keyword" | closed, 2026-03-30 | **Nothing**: closed; `const` stayed |
| [185](https://github.com/luau-lang/rfcs/pull/185) | RFC: Table Comprehension | closed, 2026-07-22 | **Nothing**: closed without merging |
| [187](https://github.com/luau-lang/rfcs/pull/187) | RFC: function `coroutine.finally(thread, callback)` | merged, 2026-10-16 | **Merged**: as `function-coroutine-finally.md`; see its RFC line |
| [188](https://github.com/luau-lang/rfcs/pull/188) | Signed and Unsigned Integer Subtype Refinements | closed, 2026-04-04 | **Adds pain 7, in the end**: the 64-bit integer type was accepted, built behind flags and withdrawn on 2026-11-20; Anvil's `int` is a float its checker keeps whole |
| [189](https://github.com/luau-lang/rfcs/pull/189) | Signed and Unsigned Integer Subtype Refinements | closed, 2026-07-17 | **Adds pain 7, in the end**: the 64-bit integer type was accepted, built behind flags and withdrawn on 2026-11-20; Anvil's `int` is a float its checker keeps whole |
| [190](https://github.com/luau-lang/rfcs/pull/190) | RFC: Allow negation types on non-testables | open, 2026-04-06 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [191](https://github.com/luau-lang/rfcs/pull/191) | Classes!! | merged, 2026-04-27 | **Merged**: as `syntax-classes.md`; see its RFC line |
| [192](https://github.com/luau-lang/rfcs/pull/192) | const new bindings for loops and function parameters | open, 2026-04-06 | **Nothing now**: open; `const` compiles to the same bytecode as a local nothing reassigns (luau.md), and Anvil already writes a constant's value where it is read (`-O1`). Parses on Roblox (checked 2026-12-14) |
| [193](https://github.com/luau-lang/rfcs/pull/193) | We will not be implementing shared self types. | merged, 2026-10-13 | **Merged**: withdraws `shared-self-types.md` |
| [194](https://github.com/luau-lang/rfcs/pull/194) | [CLOSED] | closed, 2026-04-10 | **Nothing**: closed; about the RFC process |
| [195](https://github.com/luau-lang/rfcs/pull/195) | RFC: Struct-buffer sugar | closed, 2026-10-26 | **Nothing**: closed; packing into buffers is pain 13, which Anvil answers in its own networking work |
| [196](https://github.com/luau-lang/rfcs/pull/196) | Parameter names in types.newfunction | open, 2026-04-12 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [197](https://github.com/luau-lang/rfcs/pull/197) | Add RFC: match expression syntax | open, 2026-04-17 | **Nothing now**: open; `match`, which Anvil already has (pain 4); a new keyword would be caught by luau-soft-words |
| [198](https://github.com/luau-lang/rfcs/pull/198) | Add `buffer.readvectorf32x2/3/4` and `buffer.writevectorf32x2/3/4` methods | open, 2026-04-30 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [199](https://github.com/luau-lang/rfcs/pull/199) | Add `globaldefinitions` to `.config.luau` for Luau embedders | open, 2026-05-05 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [200](https://github.com/luau-lang/rfcs/pull/200) | nominal interface inheritance | closed, 2026-05-08 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [201](https://github.com/luau-lang/rfcs/pull/201) | RFC: Dedicated INC/DEC VM opcodes for optimized local mutation | closed, 2026-05-08 | **Nothing**: closed; increment opcodes would be speed, in luau-runtime.md |
| [202](https://github.com/luau-lang/rfcs/pull/202) | Add 24-bit Integer Buffer Accessors (u24 / i24) | closed, 2026-05-11 | **Nothing**: closed without merging |
| [203](https://github.com/luau-lang/rfcs/pull/203) | Integral number singletons | open, 2026-05-09 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [204](https://github.com/luau-lang/rfcs/pull/204) | Scout RFC: `is` keyword. | open, 2026-05-11 | **Nothing now**: open; Anvil already has `is` and can't name anything `is`, so no clash |
| [205](https://github.com/luau-lang/rfcs/pull/205) | RFC: Support cyclic requires. | merged, 2026-06-02 | **Merged**: as `support-for-cyclic-requires.md`; see its RFC line |
| [206](https://github.com/luau-lang/rfcs/pull/206) | RFC: Name support for all Type Pack annotations | open, 2026-05-11 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [207](https://github.com/luau-lang/rfcs/pull/207) | Generic Subtyping Constraints | closed, 2026-05-26 | **Nothing**: closed without merging |
| [208](https://github.com/luau-lang/rfcs/pull/208) | Format Specification for String Interpolation | open, 2026-05-24 | **Nothing now**: open; new Luau syntax for people writing Luau; if it lands as a full keyword, the luau-soft-words case catches a clash with Anvil's names |
| [209](https://github.com/luau-lang/rfcs/pull/209) | Implementation inheritance for classes | closed, 2026-08-13 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [210](https://github.com/luau-lang/rfcs/pull/210) | Class Constructors | closed, 2026-08-13 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [211](https://github.com/luau-lang/rfcs/pull/211) | Type Pack Aliases | open, 2026-06-17 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [212](https://github.com/luau-lang/rfcs/pull/212) | Allow `.config.luau` to require other `.config.luau`s | open, 2026-06-21 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [213](https://github.com/luau-lang/rfcs/pull/213) | RFC: Vector constructor syntax | closed, 2026-07-08 | **Nothing**: closed without merging |
| [214](https://github.com/luau-lang/rfcs/pull/214) | Granular Imports | open, 2026-06-25 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [215](https://github.com/luau-lang/rfcs/pull/215) | Reserve `@self` require alias to prevent user-defined overrides | merged, 2026-07-17 | **Merged**: an edit to `abstract-module-paths-and-init-dot-luau.md`: `@self` is reserved |
| [216](https://github.com/luau-lang/rfcs/pull/216) | Alternative Class Syntax & Semantics | open, 2026-07-05 | **Nothing yet**: open; classes run only behind debug flags; if they ship they ease pain 5 for Luau writers |
| [217](https://github.com/luau-lang/rfcs/pull/217) | Interpolated String Singleton Types | open, 2026-07-06 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [218](https://github.com/luau-lang/rfcs/pull/218) | type syntax subtype matching (draft) | open, 2026-07-06 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [219](https://github.com/luau-lang/rfcs/pull/219) | Add labeled break and continue statements | open, 2026-07-07 | **Nothing now**: open; labelled `break` and `continue` (luau PR 115 tried in 2021); a new keyword would be caught by luau-soft-words |
| [220](https://github.com/luau-lang/rfcs/pull/220) | Create syntax-nullish-coalescing-assignment.md | open, 2026-07-08 | **Nothing now**: open; Anvil has `??` already |
| [221](https://github.com/luau-lang/rfcs/pull/221) | Add RFC for default parameters and named arguments | closed, 2026-07-09 | **Nothing**: closed without merging |
| [222](https://github.com/luau-lang/rfcs/pull/222) | RFC: Buffer and string slice syntax | open, 2026-07-10 | **Nothing now**: open; new Luau syntax for people writing Luau; if it lands as a full keyword, the luau-soft-words case catches a clash with Anvil's names |
| [223](https://github.com/luau-lang/rfcs/pull/223) | Local Table Destructuring | open, 2026-07-11 | **Nothing now**: open; Anvil plans `let (x, y) = pair` (language.md) |
| [224](https://github.com/luau-lang/rfcs/pull/224) | built-in type aliases for truthy & falsy | open, 2026-07-12 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [225](https://github.com/luau-lang/rfcs/pull/225) | Document new math.sum function design | open, 2026-07-12 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [226](https://github.com/luau-lang/rfcs/pull/226) | new function math.avg | open, 2026-07-12 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [227](https://github.com/luau-lang/rfcs/pull/227) | Source string offsets for buffer functions | open, 2026-07-13 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [228](https://github.com/luau-lang/rfcs/pull/228) | Error handling support for user-defined type functions | merged, 2026-08-03 | **Merged**: an edit to `user-defined-type-functions.md`; see its RFC line |
| [229](https://github.com/luau-lang/rfcs/pull/229) | Classes | closed, 2026-08-13 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [230](https://github.com/luau-lang/rfcs/pull/230) | Class inheritance | closed, 2026-08-13 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [231](https://github.com/luau-lang/rfcs/pull/231) | Implementation statuses | merged, 2026-09-19 | **Merged**: an edit to `const-keyword.md`, `math-constants.md`, `method-type-issubtypeof.md`, `udtf-is-extern.md`; see its RFC line |
| [232](https://github.com/luau-lang/rfcs/pull/232) | Enums | open, 2026-07-18 | **Nothing now**: open; Anvil already has enums with data (pain 4); a full `enum` keyword would be caught by luau-soft-words |
| [233](https://github.com/luau-lang/rfcs/pull/233) | RFC: buffer.pack*/buffer.unpack* | open, 2026-07-18 | **Nothing now**: open; batched buffer reads ease pain 13 for Luau writers; speed in luau-runtime.md if it lands |
| [234](https://github.com/luau-lang/rfcs/pull/234) | buffer.compare | open, 2026-07-24 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [235](https://github.com/luau-lang/rfcs/pull/235) | Amend Proposed Classes | closed, 2026-08-17 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [236](https://github.com/luau-lang/rfcs/pull/236) | table.swapremove | open, 2026-07-29 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [237](https://github.com/luau-lang/rfcs/pull/237) | Update cyclic requires RFC | open, 2026-08-03 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [238](https://github.com/luau-lang/rfcs/pull/238) | Conditional bindings (`if local` and `while local`) | merged, 2026-12-04 | **Merged**: as `syntax-conditional-bindings.md`; see its RFC line |
| [239](https://github.com/luau-lang/rfcs/pull/239) | `@nolint` syntax attribute | open, 2026-08-09 | **Nothing now**: open; finer than the `--!nolint` the Start-now task puts on Anvil's output |
| [240](https://github.com/luau-lang/rfcs/pull/240) | RFC: Class Constructor Modifier | closed, 2026-09-08 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [241](https://github.com/luau-lang/rfcs/pull/241) | RFC for private class fields | closed, 2026-08-19 | **Nothing**: closed; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [242](https://github.com/luau-lang/rfcs/pull/242) | Classes mega-RFC | open, 2026-08-13 | **Nothing yet**: open; classes run only behind debug flags; if they ship they ease pain 5 for Luau writers |
| [243](https://github.com/luau-lang/rfcs/pull/243) | [meta] Add a `Prior Art` section to the RFC template | merged, 2026-08-31 | **Nothing**: the RFC process |
| [244](https://github.com/luau-lang/rfcs/pull/244) | Tweak __eq rule in the face of inheritance | merged, 2026-08-17 | **Merged**: an edit to the classes RFC; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [245](https://github.com/luau-lang/rfcs/pull/245) | Typed Positional Table Properties | closed, 2026-08-26 | **Nothing**: closed without merging |
| [246](https://github.com/luau-lang/rfcs/pull/246) | Forbid overriding comparison metamethods | merged, 2026-08-21 | **Merged**: an edit to the classes RFC; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [247](https://github.com/luau-lang/rfcs/pull/247) | Private class fields | merged, 2026-09-04 | **Merged**: an edit to the classes RFC; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [248](https://github.com/luau-lang/rfcs/pull/248) | Expose Built-in Type Functions to User-Defined Type Functions | open, 2026-08-23 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [249](https://github.com/luau-lang/rfcs/pull/249) | table.discard & linter improvements for table.remove | open, 2026-08-23 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [250](https://github.com/luau-lang/rfcs/pull/250) | Stack library | closed, 2026-09-13 | **Nothing**: closed without merging |
| [251](https://github.com/luau-lang/rfcs/pull/251) | Add support for generic functions to transfer singletons directly | closed, 2026-10-08 | **Nothing**: closed without merging |
| [252](https://github.com/luau-lang/rfcs/pull/252) | Move back to call syntax for class constructors | merged, 2026-09-28 | **Merged**: an edit to the classes RFC; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [253](https://github.com/luau-lang/rfcs/pull/253) | Vector library axis constants | open, 2026-09-10 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [254](https://github.com/luau-lang/rfcs/pull/254) | RFC: `vector.project` | open, 2026-09-10 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [255](https://github.com/luau-lang/rfcs/pull/255) | Propose match syntax | open, 2026-09-15 | **Nothing now**: open; `match`, which Anvil already has (pain 4); a new keyword would be caught by luau-soft-words |
| [256](https://github.com/luau-lang/rfcs/pull/256) | Control-flow analysis for never-returning functions | open, 2026-09-18 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [257](https://github.com/luau-lang/rfcs/pull/257) | Require top-level annotations in strict mode | closed, 2026-10-09 | **Nothing**: closed without merging |
| [258](https://github.com/luau-lang/rfcs/pull/258) | Import Syntax | open, 2026-09-25 | **Nothing now**: open; `import`, checked as a plain name in luau-soft-words; an Anvil game requires nothing |
| [259](https://github.com/luau-lang/rfcs/pull/259) | Classes: remove hoisting, adopt function-like semantics | merged, 2026-10-23 | **Merged**: an edit to the classes RFC; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [260](https://github.com/luau-lang/rfcs/pull/260) | Destructuring Syntax | open, 2026-09-25 | **Nothing now**: open; Anvil plans `let (x, y) = pair` (language.md) |
| [261](https://github.com/luau-lang/rfcs/pull/261) | Forbid conflicting table indexers and named properties. | closed, 2026-10-09 | **Nothing**: closed without merging |
| [262](https://github.com/luau-lang/rfcs/pull/262) | unfreeze cloned table types | open, 2026-10-14 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [263](https://github.com/luau-lang/rfcs/pull/263) | Update README with some useful rfc design principles. | merged, 2026-10-15 | **Nothing**: the RFC process |
| [264](https://github.com/luau-lang/rfcs/pull/264) | RFC: Decimal type | open, 2026-10-18 | **Nothing now**: open; a base-10 number type would ease pain 7 for money; Anvil's `int` already keeps whole numbers exact |
| [265](https://github.com/luau-lang/rfcs/pull/265) | Machine generated module hierarchy configuration | closed, 2026-10-30 | **Nothing**: closed without merging |
| [266](https://github.com/luau-lang/rfcs/pull/266) | Explicit and inferred generic constraints for functions | open, 2026-10-22 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [267](https://github.com/luau-lang/rfcs/pull/267) | Add to inheritance alternatives | merged, 2026-12-01 | **Merged**: an edit to the classes RFC; classes run only behind debug flags, not on Roblox; if they ship they ease pain 5 for Luau writers, and their fixed layout may make Anvil's structs faster (luau-runtime.md weighs speed) |
| [268](https://github.com/luau-lang/rfcs/pull/268) | Support mounting modules via configuration | closed, 2026-10-30 | **Nothing**: closed without merging |
| [269](https://github.com/luau-lang/rfcs/pull/269) | RFC: We will not be adding a 64-bit Integer Type | merged, 2026-11-20 | **Merged**: withdraws the 64-bit integer type: adds pain 7, in the end |
| [270](https://github.com/luau-lang/rfcs/pull/270) | RFC: Resolve extern types by name in type functions | open, 2026-10-30 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [271](https://github.com/luau-lang/rfcs/pull/271) | Add documentation for Luau labels and goto statements | open, 2026-11-02 | **Nothing now**: open; `goto` is checked as a plain name in luau-soft-words |
| [272](https://github.com/luau-lang/rfcs/pull/272) | Propose default parameter initialization syntax | closed, 2026-11-04 | **Nothing**: closed without merging |
| [273](https://github.com/luau-lang/rfcs/pull/273) | Add missing parenthesis | open, 2026-11-04 | **Nothing**: open; a typo fix in the 2021 `_VERSION` RFC (luau-coming.md read it as a proposal; corrected) |
| [274](https://github.com/luau-lang/rfcs/pull/274) | Implement `table.shuffle()` function to the `table` library. | open, 2026-11-04 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [275](https://github.com/luau-lang/rfcs/pull/275) | try catch | open, 2026-11-05 | **Nothing now**: open; `try` and `catch` are checked as plain names in luau-soft-words |
| [276](https://github.com/luau-lang/rfcs/pull/276) | Do Not Implement JSX | merged, 2026-11-25 | **Merged**: as `do-not-implement-jsx.md`: keeps pain 40 Anvil's |
| [277](https://github.com/luau-lang/rfcs/pull/277) | Make Function Declarations Const by Default | open, 2026-11-09 | **Nothing now**: open; Anvil never assigns to a function statement's name again (checked over every case and example), so const functions wouldn't break its output |
| [278](https://github.com/luau-lang/rfcs/pull/278) | rawtostring | open, 2026-11-11 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [279](https://github.com/luau-lang/rfcs/pull/279) | Runtime user-defined tags (metafield __utype) | closed, 2026-11-29 | **Nothing**: closed without merging |
| [280](https://github.com/luau-lang/rfcs/pull/280) | Luau Table file format | closed, 2026-11-23 | **Nothing**: closed without merging |
| [281](https://github.com/luau-lang/rfcs/pull/281) | Mounts v2 | closed, 2026-11-23 | **Nothing**: closed without merging |
| [282](https://github.com/luau-lang/rfcs/pull/282) | Export blocks | open, 2026-11-13 | **Nothing now**: open; an Anvil game is one module per side and requires nothing; step 10 (packages) reads whatever lands |
| [283](https://github.com/luau-lang/rfcs/pull/283) | Short statement blocks | closed, 2026-11-14 | **Nothing**: closed without merging |
| [284](https://github.com/luau-lang/rfcs/pull/284) | Amend User-Defined Type Functions to include all primitive types as properties on the types library | open, 2026-11-15 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [285](https://github.com/luau-lang/rfcs/pull/285) | Comparison Chaining | open, 2026-11-17 | **Nothing now**: open; chained `<` today compares a boolean with a number and fails, and Anvil never writes one |
| [286](https://github.com/luau-lang/rfcs/pull/286) | Support for buffer type states | open, 2026-11-21 | **Nothing now**: open; a form of Luau's type language, which Anvil's output doesn't use; step 10 reads it in packages if it lands |
| [287](https://github.com/luau-lang/rfcs/pull/287) | Add table.isempty() to the standard library | open, 2026-11-22 | **Nothing now**: open; a library function; if it lands, luau-runtime.md judges whether Anvil's output should call it |
| [288](https://github.com/luau-lang/rfcs/pull/288) | Update RFC process to be more structured | merged, 2026-12-04 | **Nothing**: the RFC process |
| [289](https://github.com/luau-lang/rfcs/pull/289) | Grouped Variable Assignment | open, 2026-12-05 | **Nothing now**: open; new Luau syntax for people writing Luau; if it lands as a full keyword, the luau-soft-words case catches a clash with Anvil's names |
| [290](https://github.com/luau-lang/rfcs/pull/290) | @override | open, 2026-12-07 | **Nothing yet**: open; classes run only behind debug flags; if they ship they ease pain 5 for Luau writers |
| [291](https://github.com/luau-lang/rfcs/pull/291) | [meta] Add Github Action workflow for automatically labeling RFCs as `(1) Proposal` | merged, 2026-12-07 | **Nothing**: the RFC process |
| [292](https://github.com/luau-lang/rfcs/pull/292) | Add RFC for import syntax | closed, 2026-12-09 | **Nothing**: closed on 2026-12-09 (luau-coming.md listed it open; corrected); `import` is checked as a plain name in luau-soft-words |
| [293](https://github.com/luau-lang/rfcs/pull/293) | Unify and improve class library's API | open, 2026-12-09 | **Nothing yet**: open; classes run only behind debug flags; if they ship they ease pain 5 for Luau writers |

PR 186 has a branch in the repository (`syntax-type-export-barrel`, last commit 2026-03-31) but is not in GitHub's list, so it is not counted above.

## RFC pull requests, luau-lang/luau, before the RFC repository

| PR | Title | State, date | For Anvil |
|---|---|---|---|
| [1037](https://github.com/luau-lang/luau/pull/1037) | RFC for new non-strict mode | merged, 2023-10-09 | **Merged**: as `new-nonstrict.md`: Start now (its RFC line) |
| [1013](https://github.com/luau-lang/luau/pull/1013) | RFC: Import syntax | closed, 2023-10-30 | **Nothing**: import syntax, closed when RFCs moved to luau-lang/rfcs |
| [1007](https://github.com/luau-lang/luau/pull/1007) | RFC for local type inference | merged, 2023-08-23 | **Merged**: as `local-type-inference.md` (its RFC line) |
| [1001](https://github.com/luau-lang/luau/pull/1001) | RFC: Type Namespaces | closed, 2023-10-30 | **Nothing**: type namespaces, closed |
| [998](https://github.com/luau-lang/luau/pull/998) | RFC: Implement read-only environment | closed, 2023-10-29 | **Nothing**: a read-only environment, closed |
| [994](https://github.com/luau-lang/luau/pull/994) | RFC: Change math.clamp(nan, a, b) | closed, 2023-10-30 | **Nothing**: `math.clamp` with NaN, closed |
| [969](https://github.com/luau-lang/luau/pull/969) | RFC: Require by String | closed, 2023-10-30 | **Nothing**: require by string, closed here and accepted later in luau-lang/rfcs (PR 6) |
| [869](https://github.com/luau-lang/luau/pull/869) | RFC: User-defined type predicates | closed, 2023-10-30 | **Nothing**: user-defined type predicates, closed |
| [863](https://github.com/luau-lang/luau/pull/863) | RFC for shared self types | closed, 2023-10-30 | **Nothing**: shared self types, moved to luau-lang/rfcs (PR 5) |
| [835](https://github.com/luau-lang/luau/pull/835) | Add RFC for type error suppression | merged, 2023-03-14 | **Merged**: as `type-error-suppression.md` |
| [832](https://github.com/luau-lang/luau/pull/832) | RFC: Floor division operator | merged, 2023-03-20 | **Merged**: as `syntax-floor-division-operator.md` |
| [824](https://github.com/luau-lang/luau/pull/824) | RFC: Attributes | closed, 2023-10-30 | **Nothing**: attributes, closed here and accepted later in luau-lang/rfcs (PR 10) |
| [807](https://github.com/luau-lang/luau/pull/807) | RFC - Annotations | closed, 2023-10-30 | **Nothing**: annotations, closed |
| [799](https://github.com/luau-lang/luau/pull/799) | RFC: Support table as argument to newproxy | closed, 2023-10-30 | **Nothing**: a table argument to `newproxy`, closed; Roblox has no `newproxy` with arguments that Anvil uses |
| [790](https://github.com/luau-lang/luau/pull/790) | RFC: Conditional Types | closed, 2023-10-30 | **Nothing**: conditional types, closed |
| [760](https://github.com/luau-lang/luau/pull/760) | RFC: Generalized String Iteration | closed, 2023-10-30 | **Nothing**: iterating over strings, closed |
| [739](https://github.com/luau-lang/luau/pull/739) | RFC: Built in buffer type and library | merged, 2023-10-19 | **Merged**: as `type-byte-buffer.md` |
| [715](https://github.com/luau-lang/luau/pull/715) | RFC: Deprecate table.getn/foreach/foreachi | merged, 2023-02-14 | **Merged**: as `deprecate-table-getn-foreach.md` |
| [648](https://github.com/luau-lang/luau/pull/648) | RFC: Prohibit interpolated strings in calls without parentheses | merged, 2022-08-25 | **Merged**: an edit to `syntax-string-interpolation.md`: no calls without parentheses; Anvil always writes them |
| [642](https://github.com/luau-lang/luau/pull/642) | RFC: Explicit escape sequences in string interpolation | merged, 2022-08-23 | **Merged**: an edit to 'syntax-string-interpolation.md': escapes; Anvil escapes '{' and '' ' '' in the text it writes |
| [641](https://github.com/luau-lang/luau/pull/641) | RFC: Expanded Subtyping for Generic Function Types | merged, 2022-09-19 | **Merged**: as `generic-function-subtyping.md` |
| [629](https://github.com/luau-lang/luau/pull/629) | Create table-destructuring.md | closed, 2023-10-30 | **Nothing**: table destructuring, closed |
| [624](https://github.com/luau-lang/luau/pull/624) | RFC: Exact Table Types | closed, 2023-10-30 | **Nothing**: exact table types, moved to luau-lang/rfcs (PR 11, closed 2026-10-28) |
| [615](https://github.com/luau-lang/luau/pull/615) | RFC: Update rules on string interpolation | merged, 2022-07-28 | **Merged**: an edit to `syntax-string-interpolation.md` |
| [589](https://github.com/luau-lang/luau/pull/589) | RFC: Disallow `name T` and `name(T)` in type annotations | merged, 2022-07-28 | **Merged**: as `disallow-proposals-leading-to-ambiguity-in-grammar.md` |
| [536](https://github.com/luau-lang/luau/pull/536) | RFC: Support `__len` metamethod for tables and `rawlen` function | merged, 2022-06-28 | **Merged**: as `len-metamethod-rawlen.md` |
| [501](https://github.com/luau-lang/luau/pull/501) | RFC: Do not implement safe navigation operator | merged, 2022-06-09 | **Merged**: withdraws `syntax-safe-navigation-operator.md`: Luau won't have `?.`; Anvil has its own (game 9) |
| [478](https://github.com/luau-lang/luau/pull/478) | RFC: Type states. | closed, 2023-10-30 | **Nothing**: type states, closed |
| [436](https://github.com/luau-lang/luau/pull/436) | RFC for shape types | closed, 2023-10-30 | **Nothing**: shape types, closed |
| [434](https://github.com/luau-lang/luau/pull/434) | Add RFC for never and unknown types | merged, 2022-06-22 | **Merged**: as `never-and-unknown-types.md` |
| [433](https://github.com/luau-lang/luau/pull/433) | Add RFC for Luau function and table types | closed, 2023-10-30 | **Nothing**: function and table types, closed |
| [432](https://github.com/luau-lang/luau/pull/432) | Draft RFC on function overload resolution | closed, 2023-10-30 | **Nothing**: function overload resolution, closed |
| [420](https://github.com/luau-lang/luau/pull/420) | RFC: Do not implement non-nil postfix `!` operator. | merged, 2022-03-24 | **Merged**: withdraws `syntax-nil-forgiving-operator.md`: Luau won't have postfix `!`; Anvil has its own (game 9) |
| [416](https://github.com/luau-lang/luau/pull/416) | RFC: type normalization | closed, 2023-10-30 | **Nothing**: type normalization, closed (built later inside the checker) |
| [401](https://github.com/luau-lang/luau/pull/401) | RFC: Syntax to write the type of metatable for tables. | closed, 2023-10-30 | **Nothing**: a syntax for metatable types, closed |
| [388](https://github.com/luau-lang/luau/pull/388) | RFC: Lower Bounds Calculation | merged, 2022-03-29 | **Merged**: as `lower-bounds-calculation.md` |
| [362](https://github.com/luau-lang/luau/pull/362) | RFC: table.clone | merged, 2022-02-28 | **Merged**: as `function-table-clone.md` |
| [337](https://github.com/luau-lang/luau/pull/337) | RFC: Libraries | closed, 2023-06-30 | **Nothing**: libraries, closed |
| [335](https://github.com/luau-lang/luau/pull/335) | RFC: Generalized iteration | merged, 2022-02-14 | **Merged**: as `generalized-iteration.md` |
| [294](https://github.com/luau-lang/luau/pull/294) | API evolution RFC | closed, 2023-10-30 | **Nothing**: API evolution, moved to luau-lang/rfcs (PR 4, closed) |
| [284](https://github.com/luau-lang/luau/pull/284) | RFC: Syntax for read- and write- access to properties | closed, 2023-10-30 | **Nothing**: property access syntax, accepted later in luau-lang/rfcs (PR 15) |
| [276](https://github.com/luau-lang/luau/pull/276) | RFC: Fix an unsoundness issue around stripping optional properties | merged, 2022-01-06 | **Merged**: as `unsealed-table-subtyping-strips-optional-properties.md` |
| [238](https://github.com/luau-lang/luau/pull/238) | RFC: Amend 'Default type alias type parameters' for type pack parameters | merged, 2021-12-08 | **Merged**: an edit to `syntax-default-type-alias-type-parameters.md` |
| [207](https://github.com/luau-lang/luau/pull/207) | RFC: Clarified parsing properties of tables in the presence of singleton types | merged, 2021-11-16 | **Merged**: an edit to `syntax-singleton-types.md` |
| [205](https://github.com/luau-lang/luau/pull/205) | RFC: Records | closed, 2023-10-30 | **Nothing**: records, closed |
| [198](https://github.com/luau-lang/luau/pull/198) | RFC: Constant variables | closed, 2021-11-22 | **Nothing**: constant variables, closed in 2021; `const` was accepted in 2026 (`const-keyword.md`) |
| [165](https://github.com/luau-lang/luau/pull/165) | RFC: String interpolation | merged, 2021-11-22 | **Merged**: as `syntax-string-interpolation.md` |
| [145](https://github.com/luau-lang/luau/pull/145) | RFC: Do not allow method call on string literals (without parentheses) | merged, 2021-11-12 | **Merged**: withdraws `syntax-method-call-on-string-literals.md` |
| [142](https://github.com/luau-lang/luau/pull/142) | RFC: Safe navigation operator | merged, 2021-12-20 | **Merged**: as `syntax-safe-navigation-operator.md`, withdrawn by PR 501 |
| [115](https://github.com/luau-lang/luau/pull/115) | RFC: Labeled break and continue syntax | closed, 2021-11-09 | **Nothing**: labelled `break` and `continue`, closed (proposed again in luau-lang/rfcs PR 219) |
| [109](https://github.com/luau-lang/luau/pull/109) | RFC: Boolean comparison semantics & __ne / __ge / __gt | closed, 2021-11-09 | **Nothing**: `__ne`, `__ge` and `__gt`, closed; Anvil sets no comparison metamethods |
| [89](https://github.com/luau-lang/luau/pull/89) | RFC: bit32.countlz/countrz | merged, 2021-11-09 | **Merged**: as `function-bit32-countlz-countrz.md` |
| [88](https://github.com/luau-lang/luau/pull/88) | RFC: coroutine.close | merged, 2021-11-17 | **Merged**: as `function-coroutine-close.md` |
| [86](https://github.com/luau-lang/luau/pull/86) | RFC: Loosening the recursive type restriction | closed, 2023-10-30 | **Nothing**: loosening the recursive type restriction, moved to luau-lang/rfcs (PR 2; done by PR 92) |
| [83](https://github.com/luau-lang/luau/pull/83) | RFC: Type alias type packs | merged, 2021-10-27 | **Merged**: as `syntax-type-alias-type-packs.md` |
| [82](https://github.com/luau-lang/luau/pull/82) | RFC: Change indexing on string object to error for unknown keys | closed, 2021-09-29 | **Nothing**: erroring on unknown string keys, closed |
| [79](https://github.com/luau-lang/luau/pull/79) | RFC: Write-only properties | merged, 2021-10-27 | **Merged**: as `property-writeonly.md` |
| [77](https://github.com/luau-lang/luau/pull/77) | RFC: Read-only properties | merged, 2021-10-11 | **Merged**: as `property-readonly.md` |
| [73](https://github.com/luau-lang/luau/pull/73) | RFC: Unsealed table assignment creates an optional property | merged, 2021-10-06 | **Merged**: as `unsealed-table-assign-optional-property.md` |
| [72](https://github.com/luau-lang/luau/pull/72) | RFC for separate getter and setter types for properties | closed, 2021-09-22 | **Nothing**: separate getter and setter types, closed |
| [68](https://github.com/luau-lang/luau/pull/68) | RFC: Recursive type restriction | merged, 2021-09-27 | **Merged**: as `recursive-type-restriction.md` |
| [67](https://github.com/luau-lang/luau/pull/67) | RFC: Unsealed table assignment creates an indexer | closed, 2021-09-21 | **Nothing**: unsealed assignment creating an indexer, closed |
| [61](https://github.com/luau-lang/luau/pull/61) | RFC: Default type alias type parameters | merged, 2021-08-20 | **Merged**: as `syntax-default-type-alias-type-parameters.md` |
| [56](https://github.com/luau-lang/luau/pull/56) | RFC: Update type assertions to permit conversion between any two related types | merged, 2021-09-14 | **Merged**: as `syntax-type-ascription-2.md`, later `syntax-type-ascription-bidi.md` |
| [51](https://github.com/luau-lang/luau/pull/51) | RFC: Deprecate getfenv/setfenv | merged, 2021-06-25 | **Merged**: as `deprecate-getfenv-setfenv.md` |
| [49](https://github.com/luau-lang/luau/pull/49) | RFC: Lambda function expressions | closed, 2021-06-14 | **Nothing**: lambda expressions, closed; Anvil has `\|x\| x * 2` planned (language.md) |
| [48](https://github.com/luau-lang/luau/pull/48) | RFC: nil-forgiving operator | merged, 2021-06-23 | **Merged**: as `syntax-nil-forgiving-operator.md`, withdrawn by PR 420 |
| [47](https://github.com/luau-lang/luau/pull/47) | RFC: Configure analysis via .luaurc | merged, 2021-10-08 | **Merged**: as `config-luaurc.md` |
| [38](https://github.com/luau-lang/luau/pull/38) | RFC: Sealed table subtyping | merged, 2021-05-31 | **Merged**: as `sealed-table-subtyping.md` |
| [37](https://github.com/luau-lang/luau/pull/37) | RFC: Singleton types | merged, 2021-05-28 | **Merged**: as `syntax-singleton-types.md` |
| [36](https://github.com/luau-lang/luau/pull/36) | RFC: Named Function Type Arguments | merged, 2021-05-13 | **Merged**: as `syntax-named-function-type-args.md` |
| [34](https://github.com/luau-lang/luau/pull/34) | RFC: Allow method call on string literals | merged, 2021-05-17 | **Merged**: as `syntax-method-call-on-string-literals.md`, withdrawn by PR 145 |
| [33](https://github.com/luau-lang/luau/pull/33) | Generic Functions RFC | merged, 2021-05-12 | **Merged**: as `generic-functions.md` |
| [29](https://github.com/luau-lang/luau/pull/29) | Establish an RFC process | merged, 2021-05-04 | **Nothing**: sets up the RFC process |

## luau.org/news

### [Recap: November 2019](https://luau.org/news/2019-11-11-luau-recap-november-2019), 2019-11-11

| Section | For Anvil |
|---|---|
| Debugger beta | **Runtime**: its own line is in luau-runtime.md |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Lua library extensions | **Nothing new**: `table.create`, `table.find`, `table.unpack` and `table.move`; Anvil's output calls `table.find` and `table.unpack`; speed in luau-runtime.md |
| Lua syntax extensions | **Nothing**: string escapes and binary and `_` number forms; Anvil writes numbers in decimal and escapes its own strings |
| Error messages | **Nothing**: Luau's error text; Anvil's stops name their Anvil lines (game 10) |
| Correctness fixes | **Nothing**: fixes; the upvalue limit of 200 is pain 9, which Anvil's writer keeps under (it moves extra top-level names into `anvil_top`) |
| Script analysis | **Nothing alone**: the lint framework; its shadowing and unused-local warnings, off then, are on now and fire on Anvil's output (at the top) |
| Future plans | **Nothing**: news about Luau, not a change |

### [Luau Type Checking Beta](https://luau.org/news/2020-01-16-luau-type-checking-beta), 2020-01-16

| Section | For Anvil |
|---|---|
| Beta Test | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Overview | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Two Modes | **Start now**: strict and nonstrict; nonstrict is the mode Studio runs on Anvil's output (at the top) |
| Nonstrict Mode | **Start now**: nonstrict mode, the mode Studio runs on Anvil's output (at the top) |
| Strict Mode | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| New syntax | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Type syntax | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Primitive types | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| any | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Tables | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Functions | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Unions | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Options | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Type Inference | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Future Plans | **Nothing**: news about Luau, not a change |

### [Recap: February 2020](https://luau.org/news/2020-02-25-luau-recap-february-2020), 2020-02-25

| Section | For Anvil |
|---|---|
| Debugger (beta) | **Runtime**: its own line is in luau-runtime.md |
| Language | **Nothing new**: `continue`, which Anvil's output writes |
| Performance | **Runtime**: its own line is in luau-runtime.md |
| Diagnostics | **Nothing**: better analysis messages in Studio |
| LoadLibrary removal | **Nothing**: Anvil never calls `LoadLibrary` |

### [Recap: May 2020](https://luau.org/news/2020-05-18-luau-recap-may-2020), 2020-05-18

| Section | For Anvil |
|---|---|
| New function type annotation syntax | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Number of locals in each function is now limited to 200 | **Nothing new**: 200 locals a function is pain 9, which Anvil's writer keeps under (`anvil_top`, luau.rs) |
| Require handling improvements in type checker + export type | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| Improve type checker robustness | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Better types for Lua and Roblox builtin APIs | **Nothing**: the types Luau's checker gives the libraries; Anvil types Roblox from the API dump |
| Removal of __gc from the VM | **Runtime**: its own line is in luau-runtime.md |
| Memory and performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Library changes | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |

### [Recap: June 2020](https://luau.org/news/2020-06-20-luau-recap-june-2020), 2020-06-20

| Section | For Anvil |
|---|---|
| We have a website! | **Nothing**: news about Luau, not a change |
| Compound assignments | **Nothing new**: compound assignment, which Anvil's output writes |
| Nicer error messages | **Nothing**: Luau's error text; Anvil's stops name their Anvil lines (game 10) |
| Type checker improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Linter improvements | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| os. enhancements | **Nothing**: Anvil calls no `os.` function |
| Performance optimizations | **Runtime**: its own line is in luau-runtime.md |
| Memory optimizations | **Runtime**: its own line is in luau-runtime.md |

### [Recap: August 2020](https://luau.org/news/2020-08-11-luau-recap-august-2020), 2020-08-11

| Section | For Anvil |
|---|---|
| Type annotations are safe to use in production! | **Nothing new**: type annotations run in live games since then; Anvil's runtime helpers carry them |
| Format string analysis | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| Improvements to string. library | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| Assorted fixes | **Runtime**: its own line is in luau-runtime.md |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |

### [Recap: October 2020](https://luau.org/news/2020-10-30-luau-recap-october-2020), 2020-10-30

| Section | For Anvil |
|---|---|
| Types are very close | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Type syntax changes | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Library changes | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Miscellaneous fixes | **Runtime**: its own line is in luau-runtime.md |

### [Luau Type Checking Release](https://luau.org/news/2020-11-19-luau-type-checking-release), 2020-11-19

| Section | For Anvil |
|---|---|
| What is type checking? | **Nothing**: news about Luau, not a change |
| How do I use type checking? | **Start now**: the three modes: `--!nocheck` turns Studio's checking off for one script, the Start-now fix for Anvil's output |
| What are type annotations and how do I use them? | **Nothing**: news about Luau, not a change |
| What happens when I get a type error? | **Nothing**: type errors never stop code from running, so Anvil's games run whatever Studio shows |
| Do I have to re-learn Lua now?!? | **Nothing**: news about Luau, not a change |
| Is there a performance difference? | **Runtime**: its own line is in luau-runtime.md |
| What is next for types? | **Nothing**: news about Luau, not a change |

### [Recap: February 2021](https://luau.org/news/2021-03-01-luau-recap-february-2021), 2021-03-01

| Section | For Anvil |
|---|---|
| Infallible parser | **Nothing**: Luau's parser keeps going on half-typed code, for Studio; Anvil's output is whole |
| Type assertions | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Debugger improvements | **Runtime**: its own line is in luau-runtime.md |
| Library changes | **Nothing new**: `table.clear`, which Anvil's output calls |
| Coming soon… | **Nothing**: news about Luau, not a change |

### [Recap: March 2021](https://luau.org/news/2021-03-29-luau-recap-march-2021), 2021-03-29

| Section | For Anvil |
|---|---|
| Typed variadics | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Generic functions | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Debugger improvements | **Runtime**: its own line is in luau-runtime.md |
| Library changes | **Nothing new**: `debug.info`, which Anvil uses to name the Anvil line of a stop (game 10) |
| New logo | **Nothing**: news about Luau, not a change |
| Coming soon… | **Nothing**: news about Luau, not a change |

### [Recap: April 2021](https://luau.org/news/2021-04-30-luau-recap-april-2021), 2021-04-30

| Section | For Anvil |
|---|---|
| Editor features | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Generic functions | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Debugger improvements | **Runtime**: its own line is in luau-runtime.md |
| Behavior changes | **Nothing**: `__eq` is always called, and Anvil sets no `__eq` |
| Coming soon… | **Nothing**: news about Luau, not a change |

### [Recap: May 2021](https://luau.org/news/2021-05-31-luau-recap-may-2021), 2021-05-31

| Section | For Anvil |
|---|---|
| Named function type arguments | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Editor features | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Behavior changes | **Nothing**: Luau's error text |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |

### [Recap: June 2021](https://luau.org/news/2021-06-30-luau-recap-june-2021), 2021-06-30

| Section | For Anvil |
|---|---|
| Constraint Resolver | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Editor features | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Behavior changes | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |

### [Recap: July 2021](https://luau.org/news/2021-07-30-luau-recap-july-2021), 2021-07-30

| Section | For Anvil |
|---|---|
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Linter improvements | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| Editor features | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Behavior changes | **Runtime**: its own line is in luau-runtime.md |

### [Recap: August 2021](https://luau.org/news/2021-08-31-luau-recap-august-2021), 2021-08-31

| Section | For Anvil |
|---|---|
| Editor features | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Linter improvements | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Other improvements | **Runtime**: its own line is in luau-runtime.md |

### [Recap: September 2021](https://luau.org/news/2021-09-30-luau-recap-september-2021), 2021-09-30

| Section | For Anvil |
|---|---|
| Generic functions | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Bidirectional typechecking | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Editor features | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Other improvements | **Runtime**: its own line is in luau-runtime.md |

### [Recap: October 2021](https://luau.org/news/2021-10-31-luau-recap-october-2021), 2021-10-31

| Section | For Anvil |
|---|---|
| if-then-else expression | **Nothing new**: `if c then a else b`, which Anvil's output writes |
| Library improvements | **Nothing new**: `table.freeze`, which Anvil's output calls |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |

### [Luau Goes Open-Source](https://luau.org/news/2021-11-03-luau-goes-open-source), 2021-11-03

One piece, no sections. **Nothing new**: Luau's source is MIT, which is how Anvil's tests build and run Luau off Roblox (tools/build-luau.sh).

### [Recap: November 2021](https://luau.org/news/2021-11-29-luau-recap-november-2021), 2021-11-29

| Section | For Anvil |
|---|---|
| Type packs in type aliases | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Luau is open-source! | **Nothing**: news about Luau, not a change |
| Library improvements | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| Type checking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Bug fixes | **Runtime**: its own line is in luau-runtime.md |

### [Recap: January 2022](https://luau.org/news/2022-01-27-luau-recap-january-2022), 2022-01-27

| Section | For Anvil |
|---|---|
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Improvements to type assertions | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Linter improvements | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| Error reporting improvements | **Nothing**: Luau's error text; Anvil's stops name their Anvil lines (game 10) |
| New APIs | **Nothing**: Luau's error text |
| REPL improvements | **Nothing**: Luau's library API for tools; Anvil embeds none of it |
| Thanks | **Nothing**: news about Luau, not a change |

### [Recap: February 2022](https://luau.org/news/2022-02-28-luau-recap-february-2022), 2022-02-28

| Section | For Anvil |
|---|---|
| Default type alias type parameters | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Linter improvements | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Thanks | **Nothing**: news about Luau, not a change |

### [Recap: March 2022](https://luau.org/news/2022-03-31-luau-recap-march-2022), 2022-03-31

| Section | For Anvil |
|---|---|
| Singleton types | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Width subtyping | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| API improvements | **Nothing**: Luau's library API for tools; Anvil embeds none of it |
| Debugger improvements | **Runtime**: its own line is in luau-runtime.md |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |

### [Recap: April 2022](https://luau.org/news/2022-05-02-luau-recap-april-2022), 2022-05-02

One piece, no sections. **Nothing**: small checker fixes and speed work; the release items have their own lines.

### [Recap: May 2022](https://luau.org/news/2022-06-01-luau-recap-may-2022), 2022-06-01

| Section | For Anvil |
|---|---|
| Generalized iteration | **Nothing here**: Anvil writes `ipairs` and numeric loops; which loop is fastest is in luau-runtime.md |
| Typechecking improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Linter improvements | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| Performance improvements | **Runtime**: its own line is in luau-runtime.md |
| Function inlining and loop unrolling | **Runtime**: its own line is in luau-runtime.md |

### [Recap: June 2022](https://luau.org/news/2022-07-07-luau-recap-june-2022), 2022-07-07

| Section | For Anvil |
|---|---|
| Lower bounds calculation | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Known bug | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| All table literals now result in unsealed tables | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Other fixes | **Runtime**: its own line is in luau-runtime.md |
| Thanks! | **Nothing**: news about Luau, not a change |

### [Recap: July & August 2022](https://luau.org/news/2022-08-29-luau-recap-august-2022), 2022-08-29

| Section | For Anvil |
|---|---|
| Tables now support __len metamethod | **Nothing**: Anvil sets no `__len` |
| never and unknown types | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Argument names in type packs when instantiating a type | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| New IntegerParsing lint | **Nothing**: Anvil writes numbers in decimal, so the lint never fires on its output |
| New ComparisonPrecedence lint | **Nothing alone**: one of Studio's lints; Anvil's output trips five kinds today, all switched off by the Start-now task at the top |
| Function calls returning singleton types incorrectly widened | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| string can be a subtype of a table with a shape similar to string | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Other analysis improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Other runtime improvements | **Runtime**: its own line is in luau-runtime.md |
| Thanks | **Nothing**: news about Luau, not a change |

### [Semantic Subtyping in Luau](https://luau.org/news/2022-10-31-luau-semantic-subtyping), 2022-10-31

| Section | For Anvil |
|---|---|
| Minimizing false positives | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Subtyping as a source of false positives | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Syntactic subtyping | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Semantic subtyping | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Semantic subtyping is hard | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Type normalization | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Pragmatic semantic subtyping | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Negation types | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Prototyping and verification | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Next steps | **Nothing**: news about Luau, not a change |
| Acknowledgments | **Nothing**: news about Luau, not a change |
| Further reading | **Nothing**: news about Luau, not a change |

### [Recap: September & October 2022](https://luau.org/news/2022-11-01-luau-recap-september-october-2022), 2022-11-01

| Section | For Anvil |
|---|---|
| Semantic subtyping | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Other analysis improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Other runtime and debugger improvements | **Runtime**: its own line is in luau-runtime.md |
| Thanks | **Nothing**: news about Luau, not a change |

### [Luau origins and evolution](https://luau.org/news/2022-11-04-luau-origins-and-evolution), 2022-11-04

| Section | For Anvil |
|---|---|
| Early beginnings | **Nothing**: news about Luau, not a change |
| Power of simplicity | **Nothing**: news about Luau, not a change |
| Respectful evolution | **Nothing**: news about Luau, not a change |
| Importance of co-design | **Nothing**: news about Luau, not a change |
| Efficient execution | **Nothing**: news about Luau, not a change |
| Future | **Nothing**: news about Luau, not a change |
| Footnotes | **Nothing**: news about Luau, not a change |

### [Recap: November 2022](https://luau.org/news/2022-11-30-luau-recap-november-2022), 2022-11-30

| Section | For Anvil |
|---|---|
| Analysis improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Error message improvements | **Nothing**: Luau's error text; Anvil's stops name their Anvil lines (game 10) |

### [String Interpolation](https://luau.org/news/2023-02-02-luau-string-interpolation), 2023-02-02

One piece, no sections. **Nothing new**: interpolated strings, which Anvil's output writes.

### [Recap: March 2023](https://luau.org/news/2023-03-31-luau-recap-march-2023), 2023-03-31

| Section | For Anvil |
|---|---|
| Improved type refinements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Marking table.getn/foreach/foreachi as deprecated | **Nothing**: Anvil writes none of them |
| Autocomplete improvements | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Runtime improvements | **Runtime**: its own line is in luau-runtime.md |
| Analysis improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Thanks | **Nothing**: news about Luau, not a change |

### [Recap: July 2023](https://luau.org/news/2023-07-28-luau-recap-july-2023), 2023-07-28

| Section | For Anvil |
|---|---|
| Analysis improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Runtime improvements | **Runtime**: its own line is in luau-runtime.md |
| Autocomplete improvements | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Debugger improvements | **Runtime**: its own line is in luau-runtime.md |
| Thanks | **Nothing**: news about Luau, not a change |

### [Recap: October 2023](https://luau.org/news/2023-11-01-luau-recap-october-2023), 2023-11-01

| Section | For Anvil |
|---|---|
| Floor Division | **Nothing new**: `//`, which Anvil's output writes |
| Native Codegen Preview | **Runtime**: its own line is in luau-runtime.md |
| Analysis Improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Autocomplete Improvements | **Nothing**: Luau's editor support in Studio; Anvil's editor support is its own language server (step 9) |
| Runtime Improvements | **Runtime**: its own line is in luau-runtime.md |
| luau-lang on GitHub | **Nothing**: news about Luau, not a change |

### [Recap: July 2024](https://luau.org/news/2024-07-23-luau-recap-july-2024), 2024-07-23

| Section | For Anvil |
|---|---|
| Official Luau mascot | **Nothing**: news about Luau, not a change |
| Native Code Generation | **Runtime**: its own line is in luau-runtime.md |
| Native function attribute | **Runtime**: its own line is in luau-runtime.md |
| Type information for runtime optimizations | **Runtime**: its own line is in luau-runtime.md |
| Runtime changes | **Runtime**: its own line is in luau-runtime.md |
| Stricter utf8 library validation | **Nothing**: Anvil's runtime uses `utf8.len` to check that a remote's or a save's text is valid UTF-8; the stricter check only turns away more bad text |
| Imprecise integer number warning | **Nothing**: Anvil writes whole numbers exactly, digit for digit, so the warning never fires on its output |
| Leading \| and & in types | **Nothing now**: a form of Luau's type language; Anvil writes its game code without types, and step 10 must read it in a package's types |
| Analysis Improvements | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| Runtime Improvements | **Runtime**: its own line is in luau-runtime.md |
| Luau as a supported language on GitHub | **Nothing**: news about Luau, not a change |

### [Luau Recap for 2025: Runtime](https://luau.org/news/2025-12-19-luau-recap-runtime-2025), 2025-12-19

| Section | For Anvil |
|---|---|
| New libraries and functions | **Nothing here**: a library function; whether Anvil's output should call it, and how fast it is, is in luau-runtime.md |
| Require by string | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| Runtime changes and improvements | **Runtime**: its own line is in luau-runtime.md |
| Changes in the compiler | **Runtime**: its own line is in luau-runtime.md |
| Changes in Native Code Generation | **Runtime**: its own line is in luau-runtime.md |
| Community | **Nothing**: news about Luau, not a change |

## DevForum

| Post | Date | Where found | For Anvil |
|---|---|---|---|
| [Luau Recap: November 2019](https://devforum.roblox.com/t/386376) | 2019-11-12 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2019-11-11; each of its sections has a line under luau.org/news |
| [Luau Type Checking Beta!](https://devforum.roblox.com/t/435382) | 2020-01-16 | Announcements, other titles | **Nothing**: the type checking beta: Studio's type checker and Luau's type syntax; Anvil writes game code without types, and how Studio reads its output is covered at the top |
| [Luau in Studio beta!](https://devforum.roblox.com/t/456529) | 2020-02-12 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: February 2020](https://devforum.roblox.com/t/467634) | 2020-02-25 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2020-02-25; each of its sections has a line under luau.org/news |
| [Luau Recap: March 2020](https://devforum.roblox.com/t/507012) | 2020-04-02 | Announcements | **Runtime**: not on luau.org; it covers `pcall` and `xpcall` rewritten and a new debugger backend, which are luau-runtime.md's |
| [Luau Recap: May 2020](https://devforum.roblox.com/t/581996) | 2020-05-18 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2020-05-18; each of its sections has a line under luau.org/news |
| [Luau Recap: June 2020](https://devforum.roblox.com/t/632346) | 2020-06-18 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2020-06-20; each of its sections has a line under luau.org/news |
| [Luau Recap: October 2020](https://devforum.roblox.com/t/847620) | 2020-10-31 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2020-10-30; each of its sections has a line under luau.org/news |
| [Luau Type Checking Release](https://devforum.roblox.com/t/878947) | 2020-11-19 | Announcements | **Start now**: type checking's release: Studio checks every script, nonstrict by default; this is how it reads Anvil's output (at the top) |
| [Parallel Luau Developer Preview](https://devforum.roblox.com/t/925304) | 2020-12-15 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: February 2021](https://devforum.roblox.com/t/1082795) | 2021-03-03 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-03-01; each of its sections has a line under luau.org/news |
| [Luau Recap: March 2021](https://devforum.roblox.com/t/1141387) | 2021-03-31 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-03-29; each of its sections has a line under luau.org/news |
| [Script Editor - Better Analysis and Luau-Powered Upgrades](https://devforum.roblox.com/t/1167811) | 2021-04-14 | Announcements | **Nothing**: Studio's script editor gains Luau-powered analysis; Anvil's editor support is its own (step 9) |
| [Native Luau Vector3 Beta](https://devforum.roblox.com/t/1180548) | 2021-04-21 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: April 2021](https://devforum.roblox.com/t/1205599) | 2021-05-05 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-04-30; each of its sections has a line under luau.org/news |
| [Developer Console: Update for Luau Memory Use Tracking](https://devforum.roblox.com/t/1224560) | 2021-05-13 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: May 2021](https://devforum.roblox.com/t/1268364) | 2021-06-02 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-05-31; each of its sections has a line under luau.org/news |
| [Luau Recap: June 2021](https://devforum.roblox.com/t/1335414) | 2021-07-07 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-06-30; each of its sections has a line under luau.org/news |
| [Luau Recap: July 2021](https://devforum.roblox.com/t/1382101) | 2021-07-30 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-07-30; each of its sections has a line under luau.org/news |
| [Script Editor: Luau-Powered Autocomplete & Language Features Beta](https://devforum.roblox.com/t/1406701) | 2021-08-11 | Announcements | **Nothing**: Studio's autocomplete; Anvil's editor support is its own language server (step 9) |
| [Luau Recap: August 2021](https://devforum.roblox.com/t/1449339) | 2021-09-01 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-08-31; each of its sections has a line under luau.org/news |
| [Luau Recap: September 2021](https://devforum.roblox.com/t/1489259) | 2021-09-30 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-09-30; each of its sections has a line under luau.org/news |
| [Luau Recap: October 2021](https://devforum.roblox.com/t/1531825) | 2021-11-01 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-10-31; each of its sections has a line under luau.org/news |
| [Luau Goes Open Source!](https://devforum.roblox.com/t/1534471) | 2021-11-03 | Announcements | **Nothing new**: Luau's source is MIT, which is how Anvil's tests build and run Luau off Roblox |
| [Luau Recap: November 2021](https://devforum.roblox.com/t/1574544) | 2021-12-02 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2021-11-29; each of its sections has a line under luau.org/news |
| [Luau-Powered Autocomplete & Language Features: Documentation + Full Release!](https://devforum.roblox.com/t/1575627) | 2021-12-03 | Announcements | **Nothing**: Studio's autocomplete; Anvil's editor support is its own language server (step 9) |
| [Luau Recap: January 2022](https://devforum.roblox.com/t/1652661) | 2022-02-01 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-01-27; each of its sections has a line under luau.org/news |
| [Luau Recap: February 2022](https://devforum.roblox.com/t/1688536) | 2022-03-03 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-02-28; each of its sections has a line under luau.org/news |
| [Luau Recap: March 2022](https://devforum.roblox.com/t/1738645) | 2022-03-31 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-03-31; each of its sections has a line under luau.org/news |
| [Luau Recap: April 2022](https://devforum.roblox.com/t/1779524) | 2022-05-03 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-05-02; each of its sections has a line under luau.org/news |
| [Luau Recap: May 2022](https://devforum.roblox.com/t/1818869) | 2022-06-01 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-06-01; each of its sections has a line under luau.org/news |
| [Full Release of Parallel Luau V1](https://devforum.roblox.com/t/1836187) | 2022-06-16 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: June 2022](https://devforum.roblox.com/t/1873828) | 2022-07-11 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-07-07; each of its sections has a line under luau.org/news |
| [Improving Binary and Hexadecimal Integer Literal Parsing Rules in Luau](https://devforum.roblox.com/t/1929005) | 2022-08-19 | Announcements | **Nothing**: stricter hexadecimal and binary literals; Anvil writes numbers in decimal |
| [Luau Recap: July & August 2022](https://devforum.roblox.com/t/1966965) | 2022-08-31 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-08-29; each of its sections has a line under luau.org/news |
| [Luau Recap: September & October 2022](https://devforum.roblox.com/t/2040086) | 2022-11-01 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-11-01; each of its sections has a line under luau.org/news |
| [Luau Recap: November 2022](https://devforum.roblox.com/t/2069408) | 2022-12-02 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2022-11-30; each of its sections has a line under luau.org/news |
| [String interpolation available for Studio](https://devforum.roblox.com/t/2127058) | 2023-01-04 | Announcements, other titles | **Nothing new**: string interpolation, which Anvil's output writes; live everywhere since 2023-01-09 |
| [Luau Recap: March 2023](https://devforum.roblox.com/t/2272319) | 2023-04-03 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2023-03-31; each of its sections has a line under luau.org/news |
| [Parallel Luau [Version 2 Release]](https://devforum.roblox.com/t/2399970) | 2023-05-31 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: July 2023](https://devforum.roblox.com/t/2499854) | 2023-08-01 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2023-07-28; each of its sections has a line under luau.org/news |
| [Luau Native Code Generation Preview [Studio Beta]](https://devforum.roblox.com/t/2572587) | 2023-08-31 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: October 2023](https://devforum.roblox.com/t/2685332) | 2023-11-03 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2023-11-01; each of its sections has a line under luau.org/news |
| [Luau Libraries available for use](https://devforum.roblox.com/t/2692468) | 2023-11-08 | Announcements | **A rival moved**: Roblox opened jest-roblox, react-lua and other libraries; the library comparison in research/ reads them where they answer a pain, and the Studio and tooling sweep has its line |
| [Empower Luau creation: Public Luau Dataset initiative needs your help](https://devforum.roblox.com/t/2711493) | 2023-11-21 | Announcements | **Nothing**: news about Luau, not a change |
| [Introducing Luau buffer type [Beta]](https://devforum.roblox.com/t/2724894) | 2023-11-30 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Introducing the Luau VM memory exploration tools](https://devforum.roblox.com/t/2808362) | 2024-01-25 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Native Code Generation Preview Update](https://devforum.roblox.com/t/2961746) | 2024-05-08 | Announcements | **Runtime**: its own line is in luau-runtime.md |
| [Luau Recap: July 2024](https://devforum.roblox.com/t/3082271) | 2024-07-22 | Announcements | **Same as luau.org**: the recap posted on luau.org on 2024-07-23; each of its sections has a line under luau.org/news |
| [New Type Solver [Beta]](https://devforum.roblox.com/t/3155804) | 2024-09-12 | Announcements, other titles | **Nothing**: how Luau's type checker works; Anvil checks its own types, and Studio's look at Anvil's output is covered once, at the top |
| [[Beta] Open Cloud Engine API for Executing Luau](https://devforum.roblox.com/t/3172185) | 2024-09-25 | Announcements | **Nothing new**: the Open Cloud Luau execution API, which `tools/roblox-run.py` already uses; the Studio and tooling sweep has its line |
| [[Plugin Update] Script RunContext: Enable Parallel Luau & “Plugin” Global Autocomplete](https://devforum.roblox.com/t/3401339) | 2025-01-21 | Announcements | **Nothing**: a plugin's RunContext; the Studio and tooling sweep has its line |
| [Introducing Require-by-String](https://devforum.roblox.com/t/3405078) | 2025-01-22 | Announcements, other titles | **Nothing now**: an Anvil game is one module per side and requires nothing at run time; step 10 (packages) can place packages and reach them by string path |
| [[General Release] Luau’s New Type Solver](https://devforum.roblox.com/t/4084991) | 2025-11-20 | Announcements | **Start now**: the new solver runs in Studio for everyone, nonstrict on a script with no `--!` line; on Anvil's output it reports one false type error (at the top) |
| [[Studio Beta] AvatarAbilities Library for a Luau-Based Character Controller](https://devforum.roblox.com/t/4403904) | 2026-02-18 | Announcements | **Nothing**: a Luau character controller library; the Roblox engine sweep has its line |
| [Evolving Luau OSS: Community Contributions & More!](https://devforum.roblox.com/t/4566806) | 2026-04-09 | Announcements | **A rival moved**: Roblox's Luau libraries take community changes and publish to Wally, and its CLI for running Luau on Open Cloud is open source; the Roblox engine sweep has its line |
| [[Beta] Studio Debugger Luau API](https://devforum.roblox.com/t/4691312) | 2026-06-18 | Announcements | **Nothing**: a debugger API for Studio plugins; the Studio and tooling sweep has its line |
| [[Full Release] Conditional Bindings: if local and while local](https://devforum.roblox.com/t/4918297) | 2026-10-06 | Announcements, other titles | **Nothing**: `if local` and `while local` compile to the same bytecode as `local x = e if x then` (luau.md); Anvil already writes the long form. Live on Roblox (checked 2026-12-14). Eases pain 1 a little for Luau writers |
| [[Studio Beta] Introducing State Machines and Luau Expressions for Animation Graphs](https://devforum.roblox.com/t/4921939) | 2026-10-08 | Announcements | **Nothing**: animation graphs; the Roblox engine sweep has its line |
| [About the Luau Category](https://devforum.roblox.com/t/4987118) | 2026-11-11 | Luau category | **Nothing**: news about Luau, not a change |
| [[Studio Beta] Luau Modularity: export Values and Cyclic Requires](https://devforum.roblox.com/t/4988432) | 2026-11-12 | Luau category | **Nothing**: export by value and cyclic requires in Studio beta; an Anvil game is one module per side, and cyclic requires ease pain 25 for Luau writers once out of beta |
| [[Full Release] State Machines and Luau Expressions in Animation Graphs](https://devforum.roblox.com/t/4997058) | 2026-11-19 | Announcements | **Nothing**: animation graphs; the Roblox engine sweep has its line |
| [Require-by-String Aliases Now Available](https://devforum.roblox.com/t/5022154) | 2026-12-07 | Luau category | **Nothing now**: require aliases from a `.config` ModuleScript; Anvil's planned `use "@game/..."` (language.md) is where step 10 meets them |
