2026-12-15  docs/reference/builtins.md, every built-in name, written by the compiler
  before:  -- Rivet's functions, libraries and data types: found by hover, one at a time
  after:   docs/reference/builtins.md: Rivet's functions (print, warn, error, assert, expect, time, int.parse,
           number.parse), game, workspace and script, lists, maps and sets, the 11 libraries and 45 data
           types, as `rivet doc` shows each; `cargo test` fails when the page and the compiler differ
  why:     plan step 17 asks for a page of every built-in and Roblox API from the compiler. Roblox's 970 classes and 670 enums would make a page nobody reads and the site slow, so they stay with `rivet doc` and hover; the names a game uses without making them fit one page.
  undo:    easy: `reference` in compiler/src/doc.rs, docs/reference/builtins.md
