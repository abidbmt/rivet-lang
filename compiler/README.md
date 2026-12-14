# The compiler's layout

Rivet source goes in; Luau, a line map and a place file come out. Written in Rust with no dependencies (decisions.md, 2026-12-13). Each stage reads only what the one before it gives, so a stage can be rewritten without touching the others.

```
main.rivet
  │  syntax/      text → syntax tree           grammar/rivet.y is its formal statement
  ▼
syntax tree
  │  check.rs     names resolved, types found   every mistake is a compile error
  ▼
typed program     typed.rs        waits.rs: every call that can wait says `await`
                                  follow.rs: what each property follows, and where it changes
  │  optimize.rs  typed program → typed program, same behaviour   share.rs, effects.rs
  ▼
typed program
  │  storage.rs   where each value lives: one list per field, enum values in fields
  ▼
typed program + storage
  │  luau.rs      Luau text, laid out for speed
  ▼  linemap.rs   for each Luau line, its Rivet line
build/            project.rs: the build folder; standin/rojo.rs: its place and model files
```

## The stages

**Files** (`project.rs` `load`, `source.rs`). A project's `.rivet` files are read as one text, in the order they run: each file after the files it `use`s, depth first, alphabetically where nothing says, `main.rivet` last. A `SourceFile` keeps where each file starts, so an error names its file and line, and the line map counts lines through all of them and lists where each file starts. The checker gives each file its own top-level names (`check.rs` Modules): it switches them as it reaches each file's lines; `use file.{names}` brings in a file's `pub` types, then functions, then, where the `use` line is, values. Structs, enums and remotes are named once in the game; functions and values may repeat between files, and the Luau writer renames the later one. The rest of the compiler sees one program, so nothing is `require`d at run time.

**Syntax tree** (`syntax/`). The lexer reads bytes once into tokens, and decides where a line ends a statement (`lexer.rs` has the rule). The parser is recursive descent over precedence levels and stops at the first error. It reads every form in language.md, built and planned; the checker then turns away the planned ones by name. `print.rs` writes a tree back as Rivet text, with parentheses only where they are needed. Only this folder knows how Rivet text looks.

**The grammar** (`grammar/rivet.y`). The formal statement of how Rivet is read, for bison 3.8. Bison builds it with no conflict, so it has no ambiguity. `tests/syntax.rs` builds bison's recognizer and runs it beside the parser on every case, example, syntax map file, language.md sample and generated nesting program, and on every token list one change away from those (235,300 in all): the two must accept the same ones and stop at the same token on the rest. The same test prints every form inside every other and reads it back to the same tree.

**Typed program** (`check.rs` into `typed.rs`). Every name resolved to the thing it means, and every expression given its type. A typo in a name, a string added to a number, a call with the wrong values, a value that may be `nil` used as if it can't: each is a compile error naming the Rivet line and column, with a hint where one helps. Errors are collected, so one run shows them all. The optimizer and the writer read only this, never the syntax tree. Types are interned in `types.rs`, one id each, so comparing two is comparing two numbers. Checking runs both ways: a value is checked against the type it must have, which is how `.Neon`, `[:]` and `nil` find theirs.

**Roblox's API** (`roblox.rs`, `roblox/api.txt`). Every class, property, method, event, enum, data type and library a game script can use, with its types, read once from a text file built into the compiler. [roblox/README.md](roblox/README.md) says where it comes from, how to write it again for a new Roblox release, and how Roblox's types become Rivet's: which values may be `nil`.

**Optimizer** (`optimize.rs`). Typed program in, typed program out. Levels: `-O0` writes the Rivet as it is, `-O1` is the default. Today `-O1` folds constant arithmetic and joins of constant strings, puts a constant `let`'s value where its name is read, drops `let`s nothing reads whose value has no effects, and shares reads (`share.rs`): a field, a list's length or a list's place read again while nothing between could change it is read once into a local, a read a loop cannot change is read once before the loop, and a top-level name a function's loop reads is copied into a local of the same name before it. What code can change comes from `effects.rs`: for each function, the fields it sets, the lists it resizes or writes, the maps it changes and the functions it calls, to a fixed point; a Roblox call adds what every handler that can run inside it changes (handlers on step, input, touch, join and remote events run only between steps), and a call that yields (`yields` in api.txt) adds what every handler changes. Hard limit 1 binds every pass: the same results, the same order of effects, the same mistakes caught. So a fold that would give NaN or an infinity is left for run time, a list's place, which can fail, is shared only where it is read first, and every test runs at every level and must print the same.

**Storage** (`storage.rs`). At `-O1`, where values live in the Luau. An enum with values held in a struct's field is kept in the struct's own fields: `goal` holds the case's name and `goal_1`, `goal_2` its values, `false` where the case has fewer; a saved struct, and every struct a saved field holds, keeps the table. A top-level list of structs whose items never leave it (used only in `for`, `push` of a new struct, `retain`, `clear` and `len()`) is a table of columns, one per field: `enemies.health[i]`. Its loops read the columns they use into locals first, `retain` moves every column, and its length is the length of a field that is never `nil`. `-O0` keeps everything as the Rivet says: one table per struct, one table per case.

**Luau writer** (`luau.rs`). Writes Luau for speed, not to look like the Rivet: an optimization may move, merge or drop lines. Rivet's values that take statements in Luau (an `if` with lines of its own, `?? return`, an Instance made with its properties) become statements, and any value written earlier in the same line goes into a local first, so values are still worked out in the order written (`tests/cases/order.rivet`). Where Luau has a shorter form that gives the same result in the same order, it is used: `x += v`, `a or b`, `if c then a else b`. Services are fetched once at the top. Each module starts with `--!optimize 2`, and a function nothing above it names is a `local function`, so Luau inlines it. A Vector3's `Magnitude` and `Unit` are Luau's `vector.magnitude` and `vector.normalize`. An enum with no values is a string; one with values is a table, `{"Hitting", building, 3}`, and a case without values is one frozen table for the file; kept in a struct's fields (Storage), it is written there in one line, `enemy.goal, enemy.goal_1, enemy.goal_2 = "Hitting", building, 3`, and made a table only where the whole value is needed. A `match` is an `if` chain on the case, reading only the values an arm uses, in place when the case lives in fields and no guard can change them. Luau keeps 200 locals live at most: when a module's top level would declare more than 180, it is written again with the least-read top-level `let`s, `var`s and functions in one table, `rivet_top` (`Spill`). The program is written twice, once for each side (`write_side`): the server's module holds the top level, and the client's holds `client` lines; remotes become RemoteEvents, and a server remote checks every value's type before its body runs. Code Rivet adds, such as the saved data runtime and the past-end check, is in `runtime.rs`. A Rivet name that is a Luau keyword, or a Luau global the written code needs, is renamed (`end` becomes `end_`). Numbers are written so they read back to the same bits.

**Line map** (`linemap.rs`). For each Luau line, the Rivet line it came from, written beside each module as `<module>.luau.map`. Errors from Luau's command line and from Roblox name the Rivet line through it, so the Luau never has to keep the Rivet's layout (hard limit 1). `rivet run` and `tools/roblox-run.py` translate with it.

**Tests** (`tests.rs`). A `test("name") { ... }` is a function the game never calls: both sides' modules leave it out. `tests::reach` walks each test's body, through every function it calls and the value of every top-level name it reads, and turns away anything only Roblox has (a service, `workspace`, a new Instance or a property of one, a remote, a player's saved struct, Roblox's enums, a call outside Luau's own libraries such as `task.wait`), at the test's line with the path to it. `luau::write_tests` writes a module of the tests and only what they reach, with a stand-in for `Vector3.new` and `rivet_expect` (`runtime::TESTS`) and a runner at the end (`runtime::TEST_RUNNER`): given no value it lists the tests' names; given a number it runs that test in a `pcall` and prints how it went. `tests::run` starts one Luau for the list and one for each test, so every test begins from the program as declared, and turns Luau's lines into Rivet's through the line map. `expect(a == b)` on values a failure can show is checked as `Builtin::ExpectCmp`, which keeps the two sides out of the optimizer's folding, so the report is the same at every level.

**Build folder and place** (`project.rs`, `standin/`). A project is a folder with `main.rivet`. `rivet build` writes `build/`: the server's Luau as a ModuleScript, its line map, a Script that requires it when the place runs, and the stand-in's config; when any of the program runs on the client, also the client's Luau and a LocalScript that requires it, in `StarterPlayer.StarterPlayerScripts.Rivet`. `rivet place` then has Rojo 7.7.1 make `build/place.rbxl`, a whole place with a baseplate to open offline, and `build/rivet.rbxm`, the folder `Rivet` alone. In a place both scripts sit in `ServerScriptService.Rivet`. The program is a ModuleScript so that anything can start it by requiring it: the Script in a live server or Studio, and the Open Cloud task, in which scripts do not start on their own. A run on real Roblox (`tools/roblox-run.py`) sends `rivet.rbxm` inside the task, which puts it into the test place as it is, so every setting the owner made there stays: Rivet owns only its folder.

With `--template <place.rbxl>`, the place is that file as it is, the owner's test place as saved (`tools/roblox-template.py`), with Rivet's two folders put in and any earlier ones replaced.

**Stand-ins** (`standin/`). Rojo builds the place until Rivet writes place files itself; Lune 0.11.2 (`standin/lune.rs`) puts Rivet's folders into a template. The compiler decides the build folder and writes Rojo's config from it; nobody writes Rojo files, and replacing Rojo changes nothing in a game's source.

## Laid out for speed

- **The Luau it writes.** An optimizer stage sits between checking and writing from day one, so every later speed idea has a place to go. One list per field, enum values in fields and shared reads are in; checks proven never to fire and no closures in hot loops are next. The writer never has to keep the Rivet's layout, because the line map carries the lines.
- **The compiler itself.** Trees and the typed program keep their nodes in one array each and point by index, not one allocation per node. Spans are two `u32` byte offsets; lines and columns are worked out only when a message is printed. No dependencies, so it builds in seconds and can compile to WebAssembly for the playground (plan.md, game 2).

## Commands

```sh
eval "$(sh tools/build-luau.sh)"                         # Luau 0.750 for the tests, in ~/.cache
cd compiler && cargo test                                 # every case, at every level
cargo run -- test ../examples/beacons                    # a program's tests, off Roblox
cargo run -- run ../examples/hello/main.rivet             # run off Roblox, on Luau
cargo run -- luau ../examples/hello/main.rivet -O0        # the Luau it writes
cargo run -- place ../examples/hello                      # build/place.rbxl and rivet.rbxm, through Rojo
cargo run -- tree ../syntax-map/b-braces/coin-field.rivet # the syntax tree
cargo run -- tokens ../examples/hello/main.rivet          # tokens, as the grammar names them
python3 ../tools/roblox-run.py ../examples/hello          # run it on real Roblox
```

Rojo: `cargo install rojo --version 7.7.1 --locked`. Bison, for the grammar test: `apt-get install bison` (3.8).

## Tests

`tests/cases/*.rivet` and `examples/*/main.rivet` are compiled at every level. Beside each, `.err` holds the compile errors it must give, or `.out` what it must print when run on Luau (with Rivet line numbers) and `.luau` the Luau written at `-O1`. A program that uses Roblox cannot run off Roblox, so it has no `.out`: its Luau must pass `luau-compile` at every level, and it runs on real Roblox through `tools/roblox-run.py`. `RIVET_ACCEPT=1 cargo test` rewrites the expected files from what the compiler does now; read the diff before committing it. Small tests of single parts are in `compiler/tests/units.rs`. How text is read, the grammar and the printer are tested in `compiler/tests/syntax.rs`.

**Saved data** (`luau.rs` `saved`, `runtime.rs` `SAVED`). The checker allows a saved field only types a data store can keep, at any depth (`unsavable`). The writer gives each saved struct, and each struct a saved field holds, its shape: one line a field with its name, its kind (`"int"`, `"Vector3"`, `{cases = ...}`, `{list = ...}`, `{key = ..., map = ...}`, `{maybe = ...}`, or another struct's shape), a function for its default, and its `@was` name. The runtime's `rivet_decode` and `rivet_encode` turn values to JSON and back by the shape. A join locks the save in the key's metadata in the same UpdateAsync that reads it; every save checks the lock in its own UpdateAsync. `tests/roblox/run.py saving` checks it with two servers in one task.

**Waits** (`waits.rs`). After checking: which functions can wait, to a fixed point, and every call that can wait must be under `await`, and every `await` over one. A call can wait when it is a Roblox method or library function marked `yields`, or a Rivet function whose own lines wait; a handler, timer or `spawn` block is a thread of its own. Then `await` is taken off: the passes after see the call alone. `until owner` on a handler, timer or `spawn` block is written `rivet_until(item, owner)` (`runtime.rs`), which ends it on the owner's `Destroying`.

**Screens** (`check.rs` `with_children`, `follow.rs`, `runtime.rs` `FOLLOW`, `MIRROR`, `MINE`). The checker turns an Instance's block into its children: each made, parented to the Instance, then the Instance's own `Parent` set last; a `for`, `if` or `match` among them becomes a `Remake` around a closure. `follow.rs` runs after `waits.rs`: for each function, what it reads and changes that a property can follow, to a fixed point (a `var` by name, through a chain of fields and items; what `.mine` holds by type; a function's own names never reach its callers). A property whose value reads something some code changes becomes a `Follow` closure; a `Remake` gets the sets its head reads; after every change to a followed key a `Show` names its set, and after every change on the server to a saved struct a client mirrors, a `Dirty` marks it to send. The runtime keeps each set as an ordered list of closures, so they run in the order they were made; a closure leaves its set when its Instance is destroyed. A `for x in list` whose rows read nothing that changes besides `x` (a following property and a handler update themselves) is a keyed `Remake`: `rivet_rows` keeps a row while a copy of its item is the same as the new item, table by table (`ROWS`). The server sends a `.mine` struct's fields only when their saved form differs from what that player was last sent (`MIRROR`). `tests/roblox/run.py screens` and `workshop` check them on real Roblox.

## What comes next

Plan step 6 is done with game 7. Left over from game 7: `use shop` alone with `shop.price` after it (planned), and a value every client sees without a remote written for it, such as the round's state, which game 7 sends four times a second by hand. Left over from game 5: a saved field whose type changes (`@was(gold, |old: number| old // 1)`, planned), an enum whose cases hold values in a save, and a save at a moment the game chooses, such as a purchase. Left over from game 2's speed check: the past-end check on `PATH[enemy.next]`, which the bar leaves out and a range proof could remove, and a `match` arm reads all its values at the top, where the bar reads one only in the branch that needs it.
