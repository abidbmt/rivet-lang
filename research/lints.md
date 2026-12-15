# Linters

Read on 2026-12-15, for Rivet's warnings (decisions.md, 2026-12-15). Pain 30: "Tooling is a kit you put together yourself, each piece set up by hand: Rojo, Wally or pesde, Selene, StyLua and luau-lsp." Pain 35: "No official command to build a place file from source, run its tests or check it in CI."

Every linter for Luau in the collection, beside Luau's own and Selene, which every kit sets up: run on the same 18 planted slips, timed on the same 14,827 lines of real code, and read for what each catches that Rivet doesn't warn of. Alloy's linter and biome-plugin-roblox-ts lint other languages, Alloy and TypeScript, so they are read, not run.

- **On the planted slips, larvae catches 15 of 18, Selene and instar 14, lute 11, Luau's analyzer 8, coconut-crew/lints 5.** The slips are the ones Rivet's lints were built for, so Rivet catches all 18 by construction; the table says which rivals agree a slip is worth a word. None of the six catches a line after `error(...)`, and only Selene and lute name a parameter nobody reads, which larvae leaves off on purpose: "A parameter is part of a signature that the caller decides" ([names.rs](https://github.com/larvae-luau/larvae/blob/f0b2e41a92d9d50c304016d3393e3fb90a220c8f/crates/larvae/src/lint/lints/names.rs#L55)).
- **In Studio, Luau's unused-name lints are off.** LocalUnused, FunctionUnused, ImportUnused and LocalShadow are "disabled in Studio" ([LinterConfig.h](https://github.com/luau-lang/luau/blob/d87dca357ec377579c12e68651356f7d08fbedfb/Config/include/Luau/LinterConfig.h#L27-L32)), so the slips Rivet found most in its own games (dead `use`s, unread names, functions nobody calls) are the ones a Studio user never hears of.
- **larvae is the fastest, 24 ms for the ports' originals; Rivet's check is 74 ms for the seven ports.** Rivet's number is seven runs of `rivet check`, each a whole type check and the lints; larvae lints the 23 files in one run. Lute and coconut-crew's rules on it are the slowest, about 0.7 s.
- **Every rival turns a lint off with a comment or a config file; Rivet has neither.** Selene's `-- selene: allow(...)` ([filtering.md](https://github.com/Kampfkarren/selene/blob/37118d0bc7abc21d4842f41bbaa436aa34171907/docs/src/usage/filtering.md)), larvae's and instar's levels per lint, Luau's `--!nolint`. Rivet keeps one way to say "on purpose", a name starting with `_`, which Luau, Selene (`ignore_pattern = "^_"`), larvae, lute and coconut-crew also honour, as their messages say.
- **Most of what the rivals warn of is already a compile error in Rivet,** because Rivet has types, no globals, and forms that can't be written wrong the same way (below).

## The slips

[bench/lints/slips.luau](bench/lints/slips.luau) holds each slip as Luau, one function each, named for Rivet's lint; the same slips in Rivet are [tests/cases/lints/](../tests/cases/lints/main.rivet), [lints-roblox.rivet](../tests/cases/lints-roblox.rivet) and [map-key-errors.rivet](../tests/cases/map-key-errors.rivet), whose warnings and errors are pinned beside them. A tool catches a slip when it reports a line of that function; an unknown global (`game`, `Color3`, which Luau's analyzer and instar don't know without Roblox's definitions) is not counted. Printed by `python3 research/bench/lints/run.py` ([run.out](bench/lints/run.out)).

| Slip | luau-analyze 0.750 | Selene 0.33.0 | larvae 0.11.0 | lute 1.0.1-nightly.20261214 | coconut-crew/lints 9b7c3a2, on lute | instar 0.2.8, 45bc679 | Rivet |
|---|---|---|---|---|---|---|---|
| a required module never used | x | x | x | x | x | x | x |
| a local never read | x | x | x | x | x | x | x |
| a parameter never read |  | x |  | x |  |  | x |
| a local set and never read | x | x | x | x | x | x | x |
| a handler's value never read |  | x |  | x |  |  | x |
| a function never called | x | x | x | x | x | x | x |
| a line after `error(...)` |  |  |  |  |  |  | x |
| an `elseif` testing what a test above did | x | x | x | x |  | x | x |
| a case taken twice (a `match` arm in Rivet) | x | x | x | x |  | x | x |
| both branches the same |  | x | x |  |  | x | x |
| `if true`, `while false` |  |  | x |  | x | x | x |
| an empty `if` or `else` |  | x | x | x |  | x | x |
| `x = x` |  |  | x |  |  | x | x |
| `x = y` then `y = x` |  | x | x | x |  | x | x |
| `for i = 10, 1` |  |  | x |  |  | x | x |
| `string.upper("b")` alone |  | x | x |  |  | x | x |
| `Color3.new(255, 0, 0)` |  | x | x |  |  |  | x |
| a table key given twice | x | x | x | x |  | x | error |
| caught | 8 of 18 | 14 of 18 | 15 of 18 | 11 of 18 | 5 of 18 | 14 of 18 | 18 of 18 |

Selene's Roblox lints need its Roblox library, which it builds from a download its built-in TLS roots refuse through this machine's proxy, so [bench/lints/roblox.yml](bench/lints/roblox.yml) gives it the three names the slips use. instar's Roblox lints need its Roblox environment, which wasn't set up; so its `Color3.new` slip is counted as missed. Luau's analyzer catches `for i = 10, 1`, which Selene's `suspicious_reverse_loop` misses: it looks only for a loop from `#t` down ([suspicious_reverse_loop.rs](https://github.com/Kampfkarren/selene/blob/37118d0bc7abc21d4842f41bbaa436aa34171907/selene-lib/src/lints/suspicious_reverse_loop.rs#L55)). lute has lints named `if_same_then_else` and `suspicious_reverse_loop`, and neither said anything here.

## Speed

The ports' originals (`ports/*/original`), 23 files and 14,827 lines of real Roblox code, linted by each tool in one run from the command line; median of five, on this machine. Rivet checks each of the seven ports, the same programs written in Rivet.

| Tool | ms |
|---|---|
| larvae 0.11.0 | 24 |
| instar 0.2.8 | 69 |
| luau-analyze 0.750 (with type checking) | 298 |
| Selene 0.33.0 | 328 |
| coconut-crew/lints 9b7c3a2, on lute | 715 |
| lute lint 1.0.1-nightly.20261214 | 734 |
| Rivet, `rivet check` on each of the 7 ports, summed (with type checking) | 74 |

Every tool finished on every file. Selene's 265 errors there are names its small Roblox library lacks.

## What the rivals catch that Rivet doesn't warn of

Each rival's full list, at the version read: Luau's 29 ([LinterConfig.h](https://github.com/luau-lang/luau/blob/d87dca357ec377579c12e68651356f7d08fbedfb/Config/include/Luau/LinterConfig.h#L20-L54)), Selene's 32 ([lints/](https://github.com/Kampfkarren/selene/tree/37118d0bc7abc21d4842f41bbaa436aa34171907/selene-lib/src/lints)), larvae's 64 ([lints/mod.rs](https://github.com/larvae-luau/larvae/blob/f0b2e41a92d9d50c304016d3393e3fb90a220c8f/crates/larvae/src/lint/lints/mod.rs#L55-L127)), instar's 36 and Luau's 25 ([catalog.rs](https://github.com/instar-luau/instar/blob/45bc679e14117db78d3a829702d833bc78ce1ca7/crates/core/src/lint/catalog.rs#L3-L65)), lute's 15 (named in its binary's links to lute.luau.org/cli/lint), coconut-crew's 14 ([src/rules](https://github.com/coconut-crew/lints/tree/9b7c3a20eab1d3562b3f816c085f2988b630305c/src/rules)), Alloy's 76 ([lint/mod.rs](https://github.com/alloy-luau/alloy/blob/v0.2.1/crates/alloy/src/lint/mod.rs)), and biome-plugin-roblox-ts's 20 ([rules/](https://github.com/StephenSHorton/biome-plugin-roblox-ts/tree/820f589bf14fd9e47efcf5624c456b4cd275cfc8/rules)). Each kind, and what Rivet does with it, checked on Rivet as it is today:

| Kind | Rivals | In Rivet |
|---|---|---|
| A name not declared, a global written | UnknownGlobal, undefined_variable, BuiltinGlobalWrite, global_usage, GlobalUsedAsLocal | error: "no name `coinz` here"; Rivet has no globals |
| A call with the wrong count of values | mismatched_arg_count, argument_count | error: "`f` takes 1 value, and is given 2" |
| More values than names | UnbalancedAssignment, unbalanced_assignments | error: "this tuple holds 3 values, and the pattern names 2" |
| A pcall's or Result's outcome dropped | ignored_pcall_result, dropped_result, unused_must_use | error: "this gives back a Result, and nothing looks at it" |
| A function declared twice | DuplicateFunction, duplicate_function | error: "`f` is already declared" |
| `a and b or c` as a ternary | MisleadingAndOr, and_or_conditional, and_or_ternary | error: `and` and `or` take bools; Rivet has `if` as a value |
| `not a == b` | ComparisonPrecedence | no slip: Rivet reads it `not (a == b)` |
| `1 < x < 3` |  | error: "comparisons do not chain" |
| `n // 0` | divide_by_zero | error: "an int `//` by 0 has no answer" |
| A local read before it has a value | UninitializedLocal | error: a `var` is declared with its value |
| A function that may give back nothing | ImplicitReturn | error: "`f` gives back int, but its last line gives no value" |
| A deprecated Roblox member | DeprecatedApi, deprecated, deprecated_method, deprecated_call | error: Rivet's API leaves deprecated members out ([compiler/roblox/](../compiler/roblox/README.md)) |
| A table both list and map | mixed_table | no such form: lists and maps are apart |
| Types the checker should catch | UnknownType, type_check_inside_call, explicit_any, implicit_any, noAny | errors: Rivet has no `any` |
| roblox-ts's TypeScript that can't become Luau | biome-plugin-roblox-ts's 20 (noNull, noForIn, noGetSet...) | no such forms |
| Layout | SameLineStatement, MultiLineStatement, multiple_statements, parenthese_conditions | `rivet fmt`, one layout |
| A `require` by a value, a module path banned | non_const_require, restricted_module_paths, raw_require | no such form: `use` names a file |
| A `--!native` that does nothing | RedundantNativeAttribute | Rivet writes `@native` itself |
| A name that hides another | LocalShadow, shadowing, pattern_shadows_local | not taken: no game hides a name, and Rivet's own `if let coins = coins` hides one on purpose |
| `UDim2.new(1, 0)` | roblox_suspicious_udim2_new | not taken: every `UDim2.new` in the games and ports has four numbers |
| `x == true` | bool_comparison | not taken: `ready[player] == true` is how a `bool?` is read |
| A comparison with NaN | compare_nan | not yet: always false, and no game or port writes one |
| Speed habits: concatenation in a loop, a service fetched in a loop, a table cloned by hand | string_concat_in_loop, concat_in_loop, service_in_loop, manual_table_clone, loop_invariant_call | not taken: speed is the compiler's, measured, not advice |
| Opinions: size, nesting, names, docs, `TODO`, `print` | high_cyclomatic_complexity, cognitive_complexity, too_many_lines, deep_nesting, naming_convention, missing_doc, todo_comment, print_debug | not taken: they say nothing is wrong |
| Shape: a collapsible `if`, `else` after `return`, a negated test | collapsible_if, else_after_return, negated_condition | not taken: a matter of taste, which the sheet doesn't judge |
| A local never set again | prefer_const | taken for `var`, as `never_set`: Rivet's `let` and `var` say it |

## Reliability

From the census, the linters in the collection (`python3 research/scripts/reliability.py --any-language`). Luau and Selene aren't in it: Luau is the platform's, read at `d87dca3`, and Selene at `37118d0`. Lute's lines aren't counted, as it wasn't cloned for this note.

| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [luau-lang/lute](https://github.com/luau-lang/lute) |  |  |  | MIT | 2026-12-13 | 573 | 64 | 114 of 1083 | yes |  |
| [larvae-luau/larvae](https://github.com/larvae-luau/larvae) | Rust | 43,325 | 1,717 | MIT | 2026-12-08 | 241 | 5 | 6 of 235 | yes |  |
| [instar-luau/instar](https://github.com/instar-luau/instar) | Rust | 30,231 | 11 | MIT | 2026-12-08 | 478 | 3 | 15 of 478 | no |  |
| [coconut-crew/lints](https://github.com/coconut-crew/lints) | Luau | 3,602 | 0 | MIT | 2026-11-03 | 29 | 1 | 2 of 29 | yes |  |
| [alloy-luau/alloy](https://github.com/alloy-luau/alloy) | Rust | 162,471 | 3,177 | MIT | 2026-12-11 | 977 | 4 | 62 of 962 | yes |  |
| [StephenSHorton/biome-plugin-roblox-ts](https://github.com/StephenSHorton/biome-plugin-roblox-ts) |  |  | 1 | MIT | 2026-08-14 | 19 | 3 | 8 of 50 | no | 61 |

## What this means for Rivet

- **Warnings belong in the checker.** Every rival guesses at what Rivet's checker knows: which names a file's `use` brings and reads, which function a call means across files, what a handler's event gives, which parameter Roblox or a closure's caller fixes. So the lints read the checker's record (decisions.md, 2026-12-15), and are the same in every command, the editor and CI.
- **The slips worth a warning are the ones Rivet can't make an error.** Most of the rivals' lists are type errors and layout, which Rivet already refuses or formats. What is left is code that checks and does nothing: unread names, uncalled functions, lines and arms that never run, repeated tests, and calls whose value is dropped.
- **larvae's help text is the bar:** each warning says what to do, as Rivet's do.
