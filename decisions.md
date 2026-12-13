# Decisions

Every choice about Rivet, one entry each, newest last. Claude makes them; the owner overrules any of them at any time. Each says what changed, with the code before and after, why in one line, and how hard it is to undo.

```
2026-12-13  The compiler is written in Rust, with no dependencies
  before:  no compiler
  after:   compiler/: `cargo build` gives the `rivet` command; Rust 1.100.1 in rust-toolchain.toml
  why:     fast, no collector pauses, builds in seconds, and compiles to WebAssembly for game 2's playground.
  undo:    hard after game 1

2026-12-13  Stand-in forms carry the walking skeleton until the syntax map
  before:  no forms
  after:   let coins = 40
           print(coins + 2)
  why:     the pipe needs one program before the map picks forms; these are the fewest that reach every stage.
  undo:    by design, at the syntax map

2026-12-13  A project is a folder with main.rivet, which runs on the server
  before:  nothing
  after:   examples/hello/main.rivet  →  examples/hello/build/place.rbxl
  why:     the least that builds a place; game 1 adds the client and modules.
  undo:    easy

2026-12-13  The program is a ModuleScript, and a Script starts it
  before:  nothing
  after:   ServerScriptService.Rivet.main   ModuleScript, the Luau, ends `return nil`
           ServerScriptService.Rivet.start  Script: require(script.Parent.main)
  why:     Open Cloud tasks start no scripts, so they require the module; Studio and live servers start it through the Script.
  undo:    easy

2026-12-13  Rojo 7.7.1 stands in for building the place
  before:  nothing
  after:   rivet place examples/hello  →  build/standin-rojo.project.json, then rojo build
  why:     Rivet writes no place files yet; 7.7.1 is the first Rojo that saves Content properties (carried/platform/log.md, 2026-11-04).
  undo:    easy: replace compiler/src/standin/rojo.rs

2026-12-13  Two optimization levels, and every case runs at both
  before:  nothing
  after:   rivet run main.rivet -O0    rivet run main.rivet    (-O1, the default)
  why:     hard limit 1 is checked on every case, not trusted: both levels must print the same.
  undo:    easy

2026-12-13  The line map is a JSON file beside each module
  before:  nothing
  after:   build/luau/main.luau.map   {"version":1,"source":"main.rivet","lines":[0,3,0]}
  why:     errors name the Rivet line without the Luau keeping the Rivet's layout, on Roblox and off it.
  undo:    easy

2026-12-13  Real Roblox runs use a saved place version and a Luau execution task
  before:  nothing
  after:   python3 tools/roblox-run.py examples/hello
  why:     saved, not published, so players never meet a test build; the task runs in exactly the version uploaded.
  undo:    easy
```
