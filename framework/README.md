# Rivet's own framework

What every game wrote again, written once in Rivet (plan step 13). A game reads a file here as it reads its own: `use rivet.note.{tell}` reads `note.rivet`, and only the files a game uses go into its Luau. The compiler holds them (`compiler/src/framework.rs`), so a game needs nothing installed.

Each file's first lines are what `rivet doc rivet.melee` shows of it, for somebody who has only the command. They say what it is for and where its guide is, then its smallest whole use, four spaces in, then `Change first:` with the numbers a game sets first. What else there is to know of it comes after. `cargo test --test doc` compiles each sample. One that needs another part's lines says so: "It goes on from the lines at the top of `rivet.melee`". A file only the framework reads says "A game doesn't read it itself." and has none. `python3 tools/lists.py framework` prints them all. No list of them is kept here: a new file says its own, so two pull requests that each add one never meet. <!-- list -->

What the compiler can check or make faster went into the language instead: `player struct`, `@leaderboard`, `list.sort`, `synced var` and `Moment` (language.md). Why each piece sits where it does is in decisions.md, 2026-12-15.

A file here is plain Rivet, laid out by `rivet fmt` and checked by `cargo test` like a game's. A `pub`, tag, `player` or `saved` struct here is named `Rivet…`, `RivetTrack`, since a game names each of those once and may write its own `Track`. Any other is its file's own. Changing one changes every game that uses it: run `cargo test` and the games' Roblox checks that use it.
