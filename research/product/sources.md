# Sources

Every page the ✓, ½ and · cells in [items.py](items.py) and [language.py](language.py) were read from, all on 2026-12-15. A version is the one the page names.

## Toolchains

| Toolchain | Page | Version | What it gave |
|---|---|---|---|
| Rust: cargo | https://doc.rust-lang.org/cargo/commands/cargo.html | Rust 1.100.1 | 36 subcommands: `new`, `init`, `add`, `remove`, `update`, `install`, `publish`, `yank`, `search`, `info`, `doc`, `bench`, `fix`, `--version` |
| Rust: rustup | https://rust-lang.github.io/rustup/basics.html | | `rustup update`, `rustup self update`, auto self-update |
| Rust: rustup | https://rust-lang.github.io/rustup/overrides.html | | `rust-toolchain.toml` names a project's toolchain |
| Rust: rustc | https://doc.rust-lang.org/rustc/command-line-arguments.html | | `--explain`: every error has a code and a longer explanation |
| Rust: rust-analyzer | https://rust-analyzer.github.io/book/features.html | | hover, completion, inlay hints, assists and quick fixes, rename, references, file structure, workspace symbols, run and debug lenses |
| Go | https://pkg.go.dev/cmd/go | go1.27.5 | `build`, `doc`, `env`, `fix`, `fmt`, `get`, `install`, `mod`, `run`, `test` (benchmarks, coverage, examples), `version`, `vet` |
| Go | https://go.dev/doc/toolchain | | `GOTOOLCHAIN=auto` fetches the Go a module names, since 1.21 |
| Go: gopls | https://go.dev/gopls/features/ | | hover, completion, signature help, inlay hints, code actions, rename, references, symbols, call hierarchy, formatting, semantic tokens |
| Gleam | https://gleam.run/documentation/command-line-reference/ | | `add`, `build`, `check`, `deps outdated/update`, `docs build/publish`, `export`, `fix`, `format`, `lsp`, `new --template`, `publish`, `run`, `shell`, `test`, `update` |
| Gleam | https://gleam.run/documentation/gleam-toml-reference/ | | `gleam = ">= 1.15.0"`, the compiler version a project needs |
| Zig | https://ziglang.org/documentation/master/ | 0.17 | doc comments, doc tests, `zig test`, `zig doc`; no REPL |
| Zig | https://mankier.com/1/zig | 0.12 | `fetch`, `init`, `fmt`, `translate-c`, `env` |
| TypeScript | https://www.typescriptlang.org/docs/handbook/compiler-options.html | | `--init`, `--watch`, `--noEmit`, `--declaration`, `--sourceMap`, `--allowJs`, `--checkJs`, `--build`, `--version` |
| Deno | https://docs.deno.com/runtime/reference/cli/ | updated 2026-06-16 | `repl`, `add`, `outdated`, `bench`, `check`, `compile`, `coverage`, `doc`, `fmt`, `init`, `lint`, `lsp`, `publish`, `test`, `upgrade` |
| Deno | https://docs.deno.com/runtime/reference/cli/repl/ | | the REPL |
| Dart | https://dart.dev/tools/dart-tool | Dart 3.14, 2026-12-08 | `analyze`, `compile`, `create`, `devtools`, `doc`, `fix`, `format`, `info`, `pub`, `run`, `test` |
| Dart | https://dart.dev/tools/diagnostics | | every diagnostic has a name and a page |
| Dart | https://dart.dev/tools/pub/pubspec | | `environment: sdk:`, the SDK a package needs; workspaces |
| roblox-ts | https://roblox-ts.com/docs/quick-start | | `npm init roblox-ts`, templates, `npm run watch` |
| roblox-ts | https://roblox-ts.com/docs/setup-guide | | Rojo with it; Git, ESLint, Prettier and VS Code set up by the template |
| Luau | https://luau.org/getting-started | | `luau` runs code, `luau-analyze` checks and lints it |
| Luau: Lute | https://lute.luau.org/ | | a runtime with a test runner, linter and type checker |
| pesde | https://docs.pesde.dev/reference/cli/ | | `init`, `add`, `remove`, `install`, `update`, `outdated`, `publish`, `yank`, `self-install`, `self-upgrade` |
| Studio | https://create.roblox.com/docs/studio/debugging | | breakpoints, logpoints, stepping, watch, call stack |
| Studio | https://create.roblox.com/docs/studio/command-line-interface | | `--task EditPlace`, `EditFile`, `RunScript` |
| Studio | platform/roblox.md:45 (this repository) | | Script Sync, full release 2026-06-17, two-way for scripts and folders |
| Studio | platform/sweep/studio-open-cloud-tooling.md:2906 (this repository) | release 721 | Live Script reload while a playtest runs; the Studio MCP server and Assistant |

The community kit's column (Rojo, Wally, Rokit, Lune, Selene, StyLua, luau-lsp, Moonwave, Tarmac, Asphalt, Mantle) is from research/tooling.md and research/editors-packages-runtimes.md, which read each tool's own docs on 2026-12-14.

## Languages

| Language | Page | Version | What it gave |
|---|---|---|---|
| Rust | https://doc.rust-lang.org/std/primitive.slice.html | 1.100.1 | `sort`, `sort_by`, `sort_by_key`, `contains`, `first`, `last`, `iter`, `&x[a..b]` |
| Rust | https://doc.rust-lang.org/std/ops/index.html | 1.100.1 | operators overloaded through traits such as `Add` |
| Rust | https://doc.rust-lang.org/std/fmt/index.html | 1.100.1 | `{:?}` and `#[derive(Debug)]` print any struct |
| Rust | https://doc.rust-lang.org/std/hash/trait.Hash.html | 1.100.1 | `#[derive(PartialEq, Eq, Hash)]`, which HashMap relies on |
| Rust | https://doc.rust-lang.org/std/macro.assert.html | 1.100.1 | `assert!`, `debug_assert!` |
| Rust | https://doc.rust-lang.org/reference/expressions/loop-expr.html | | loop labels with `break` and `continue` |
| Rust | https://doc.rust-lang.org/reference/patterns.html | | struct patterns in `let`, `match` and parameters |
| Rust | https://doc.rust-lang.org/reference/items/type-aliases.html | | `type` |
| Rust | https://doc.rust-lang.org/reference/items/functions.html | | `...` only for C functions; bounds with `where` |
| Rust | https://doc.rust-lang.org/reference/items/implementations.html | | inherent `impl` for any nominal type, enums included; traits |
| Rust | https://doc.rust-lang.org/reference/tokens.html | | string literals may span lines |
| Go | https://go.dev/ref/spec | go1.27, 2026-05-26 | interfaces, methods on named types, `iota`, aliases, raw strings over lines, no operator overloading, `...T`, labels, no struct destructuring, no `assert`, constraints, struct map keys, slices |
| Go | https://pkg.go.dev/slices | go1.27.5 | `Sort`, `SortFunc`, `Contains`, `Index`, `IndexFunc`; no `Map` or `Filter` |
| Go | https://pkg.go.dev/fmt | go1.27.5 | `%v` and `%+v` print structs, slices and maps |
| Gleam | https://tour.gleam.run/everything/ | | `echo` prints any value; no type classes; no methods; aliases; strings over lines; no overloading; no loops; record patterns; `assert`; structural equality |
| Gleam | https://gleam-stdlib.hexdocs.pm/gleam/list.html | stdlib 1.3.2 | `sort`, `map`, `filter`, `find`, `contains`, `last`, `take`, `drop`; no slice |
| Zig | https://ziglang.org/documentation/master/ | 0.17 | `{any}` printing; no interfaces; functions in enums; `const T = ...`; `\\` strings; no operator overloading; labelled loops; tuple destructuring; `std.debug.assert`; `comptime` generics with no constraint syntax; `a[start..end]` |
| Zig | https://ziggit.dev/t/how-does-context-and-lessthanfn-work-in-standard-library-sort-functions/8973 | | `std.mem.sort(T, items, context, lessThan)` |
| TypeScript | https://www.typescriptlang.org/docs/handbook/2/objects.html | | interfaces, type aliases, destructuring, rest parameters |
| TypeScript | https://www.typescriptlang.org/docs/handbook/2/generics.html | | `T extends Lengthwise` |
| TypeScript | https://www.typescriptlang.org/docs/handbook/enums.html | | enums are constants; nothing on methods |
| TypeScript (JavaScript) | https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Array | 2026-11-23 | `sort`, `toSorted`, `map`, `filter`, `find`, `includes`, `pop`, `slice` |
| TypeScript (JavaScript) | https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Statements/label | 2026-09-04 | labels with `break` and `continue` |
| TypeScript (JavaScript) | https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals | 2026-11-02 | template literals over lines |
| TypeScript (JavaScript) | https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Map | 2026-10-26 | object keys compared by identity |
| TypeScript (JavaScript) | https://developer.mozilla.org/en-US/docs/Web/API/console/log_static | 2025-07-04 | `console.log` prints any values |
| Swift | https://docs.swift.org/swift-book/data/documentation/the-swift-programming-language/guidedtour.json | | `sorted`, `map`, `contains`, `print` of an array, methods in enums, `"""`, patterns, protocols, `where T: Equatable` |
| Swift | the same book's thebasics.json | | `typealias`, `assert`, `precondition` |
| Swift | the same book's controlflow.json | | labeled statements with `break` and `continue` |
| Swift | the same book's advancedoperators.json | | your own implementations of the standard operators |
| Swift | the same book's functions.json | | variadic parameters, `Double...` |
| Swift | the same book's collectiontypes.json | | `removeLast`, custom `Hashable` types as keys, `list[4...6]` |
| Kotlin | https://kotlinlang.org/docs/collection-operations.html | 2026-11-03 | `sorted`, `sort`, `filter` |
| Kotlin | https://kotlinlang.org/docs/list-operations.html | 2026-11-03 | `subList`, `indexOf`, `indexOfFirst`, `sortBy`, `sortWith`, `removeAt` |
| Kotlin | https://kotlinlang.org/docs/data-classes.html | 2026-12-14 | `equals`, `hashCode` (map keys), `toString`, `componentN` |
| Kotlin | https://kotlinlang.org/docs/operator-overloading.html | 2026-08-12 | operators on your own types |
| Kotlin | https://kotlinlang.org/docs/returns.html | 2026-09-29 | `break@loop`, `continue@loop` |
| Kotlin | https://kotlinlang.org/docs/enum-classes.html | 2026-09-08 | functions in enum classes; enums implement interfaces |
| Kotlin | https://kotlinlang.org/docs/functions.html | 2026-11-24 | `vararg` |
| Kotlin | https://kotlinlang.org/docs/type-aliases.html | 2026-07-28 | type aliases |
| Kotlin | https://kotlinlang.org/docs/strings.html | 2026-11-17 | `"""` strings |
| Kotlin | https://kotlinlang.org/docs/generics.html | 2026-09-29 | upper bounds and `where` |
| Kotlin | https://kotlinlang.org/docs/exceptions.html | 2026-08-12 | `require()`, `check()` |
| Luau | https://luau.org/library | | `table.sort(t, f?)`, `table.find(t, v, init?)`, `table.remove(t, i?)`, `string.split` gives `{string}`, `tostring`, `print`, `assert`; no map or filter |
| Luau | https://luau.org/syntax | | `continue`; type aliases; `\z` and backtick strings over lines; metamethods such as `__add` |
| Luau | https://luau.org/grammar | | `...`; no labels or `goto`; generic type lists with no bounds |

Where a cell rests on more than one page, each is listed. A ½ for Luau's multi-line strings is because the pages read show `\z` and backtick escapes, not a long string; a ½ for printing is because the library page says `print` writes its values and `tostring` calls `__tostring`, but nothing about a plain table's contents.
