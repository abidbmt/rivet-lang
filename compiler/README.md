# The compiler's layout

Rivet source goes in; Luau, a line map and a place file come out. Written in Rust with no dependencies (decisions.md, 2026-12-13). Each stage reads only what the one before it gives, so a stage can be rewritten without touching the others.

```
main.rivet
  │  syntax/      text → syntax tree           STAND-IN until the syntax map
  ▼
syntax tree
  │  check.rs     names resolved, types found   every mistake is a compile error
  ▼
typed program     typed.rs
  │  optimize.rs  typed program → typed program, same behaviour
  ▼
typed program
  │  luau.rs      Luau text, laid out for speed
  ▼  linemap.rs   for each Luau line, its Rivet line
build/            project.rs: the build folder; standin/rojo.rs: its place file
```

## The stages

**Syntax tree** (`syntax/`). The lexer reads bytes once into tokens; the parser is recursive descent and stops at the first error. Only this folder knows how Rivet text looks. It reads the walking skeleton's stand-in forms (language.md) and is rewritten when the syntax map picks the real ones. A formal grammar, checked for ambiguity by a parser tool, comes with the map (plan.md, step 3).

**Typed program** (`check.rs` into `typed.rs`). Every name resolved to the thing it means, and every expression given its type. A typo in a name, a string added to a number, a call with the wrong values: each is a compile error naming the Rivet line and column, with a hint where one helps. Errors are collected, so one run shows them all. The optimizer and the writer read only this, never the syntax tree.

**Optimizer** (`optimize.rs`). Typed program in, typed program out. Levels: `-O0` writes the Rivet as it is, `-O1` is the default. Today `-O1` folds constant arithmetic, puts a constant `let`'s value where its name is read, and drops `let`s nothing reads. Hard limit 1 binds every pass: the same results, the same order of effects, the same mistakes caught. So a fold that would give NaN or an infinity is left for run time, and every test runs at every level and must print the same.

**Luau writer** (`luau.rs`). Writes Luau for speed, not to look like the Rivet: an optimization may move, merge or drop lines. A Rivet name that is a Luau keyword, or a Luau global the written code needs, is renamed (`end` becomes `end_`). Numbers are written so they read back to the same bits.

**Line map** (`linemap.rs`). For each Luau line, the Rivet line it came from, written beside each module as `<module>.luau.map`. Errors from Luau's command line and from Roblox name the Rivet line through it, so the Luau never has to keep the Rivet's layout (hard limit 1). `rivet run` and `tools/roblox-run.py` translate with it.

**Build folder and place** (`project.rs`, `standin/`). A project is a folder with `main.rivet`, which runs on the server. `rivet build` writes `build/`: the Luau as a ModuleScript, its line map, a Script that requires it when the place runs, and the stand-in's config. `rivet place` then has Rojo 7.7.1 make `build/place.rbxl`. In the place both scripts sit in `ServerScriptService.Rivet`. The program is a ModuleScript so that anything can start it by requiring it: the Script in a live server or Studio, and the Open Cloud task, in which scripts do not start on their own.

**Stand-ins** (`standin/`). Rojo builds the place until Rivet writes place files itself. The compiler decides the build folder and writes Rojo's config from it; nobody writes Rojo files, and replacing Rojo changes nothing in a game's source.

## Laid out for speed

- **The Luau it writes.** An optimizer stage sits between checking and writing from day one, so every later speed idea (checks proven never to fire, one list per field, no closures in hot loops) has a place to go. The writer never has to keep the Rivet's layout, because the line map carries the lines.
- **The compiler itself.** Trees and the typed program keep their nodes in one array each and point by index, not one allocation per node. Spans are two `u32` byte offsets; lines and columns are worked out only when a message is printed. No dependencies, so it builds in seconds and can compile to WebAssembly for the playground (plan.md, game 2).

## Commands

```sh
eval "$(sh tools/build-luau.sh)"                         # Luau 0.750 for the tests, in ~/.cache
cd compiler && cargo test                                 # every case, at every level
cargo run -- run ../examples/hello/main.rivet             # run off Roblox, on Luau
cargo run -- luau ../examples/hello/main.rivet -O0        # the Luau it writes
cargo run -- place ../examples/hello                      # build/place.rbxl, through Rojo
python3 ../tools/roblox-run.py ../examples/hello          # run it on real Roblox
```

Rojo: `cargo install rojo --version 7.7.1 --locked`.

## Tests

`tests/cases/*.rivet` and `examples/*/main.rivet` are compiled at every level. Beside each, `.err` holds the compile errors it must give, or `.out` what it must print when run on Luau (with Rivet line numbers) and `.luau` the Luau written at `-O1`. `RIVET_ACCEPT=1 cargo test` rewrites the expected files from what the compiler does now; read the diff before committing it. Small tests of single parts are in `compiler/tests/units.rs`.

## What comes next

While the syntax map runs (plan.md, step 3), the back half grows: functions, tables and Roblox's API in the typed program, more optimizer passes, modules and the build for server and client. Only `syntax/` waits for the map.
