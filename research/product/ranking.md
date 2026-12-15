# What Rivet is missing, ranked

Written by `rank.py`. How each number is made is in [README.md](README.md). Each measure gives a place from 1 (first) to 0 (last); the score is the mean of the places. Items Rivet has built, and those with a written reason why not ("not"), are listed but are not gaps.

## The product: getting, learning, writing, running and shipping Rivet

"Standard" is the share of the ten reference toolchains that ship the item (✓ ships it, ½ part, · not, — not Roblox's). "Built" counts the collected Roblox projects made to do it, out of 1,046. "Asked" is the likes on the DevForum top topics that ask for it, out of 3,395 topics.

| Rank | Item | Rivet today | Standard | Built | Asked (topics) | Score | rust | go | gleam | zig | ts | deno | dart | rbxts | luau | kit |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | P27. Products, passes and badges declared in code, made through Open Cloud | part | 0.50 | 3 | 7 (1) | 1.00 | — | — | — | — | — | — | — | · | ½ | ✓ |
| built | P1. Install Rivet in one step **The owner asked.** | built | 0.90 | 4 | 0 (0) | — | ✓ | ✓ | ½ | ½ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| built | P2. Update Rivet in one command **The owner asked.** | built | 0.60 | 0 | 0 (0) | — | ✓ | ✓ | · | · | ½ | ✓ | · | ½ | ✓ | ✓ |
| built | P3. A game names the Rivet version it needs, and gets it | built | 0.75 | 2 | 0 (0) | — | ✓ | ✓ | ✓ | ½ | ✓ | · | ✓ | ✓ | · | ✓ |
| built | P4. `rivet --version`, numbered releases and release notes | built | 1.00 | 0 | 0 (0) | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| built | P5. Rivet on macOS and Linux | built | 1.00 | 2 | 695 (8) | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| built | P6. `rivet new` with several starting points **The owner asked.** | built | 0.90 | 3 | 328 (5) | — | ✓ | ½ | ✓ | ✓ | ½ | ✓ | ✓ | ✓ | ✓ | ✓ |
| built | P7. Build Studio plugins in Rivet | built | 1.00 | 74 | 32 (1) | — | — | — | — | — | — | — | — | ✓ | ✓ | ✓ |
| built | P8. A guide that teaches Rivet from the start | built | 0.90 | 1 | 496 (8) | — | ✓ | ✓ | ✓ | ½ | ✓ | ✓ | ✓ | ✓ | ✓ | ½ |
| built | P9. A reference of every built-in and of Roblox's API as Rivet sees it | built | 1.00 | 2 | 0 (0) | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| built | P10. Doc comments shown in the editor, and `rivet doc` | built | 0.85 | 3 | 388 (3) | — | ✓ | ✓ | ✓ | ✓ | ½ | ✓ | ✓ | ½ | ½ | ✓ |
| built | P11. Error codes, and `rivet explain` | built | 0.50 | 0 | 0 (0) | — | ✓ | · | · | · | ½ | ½ | ✓ | ½ | ½ | ✓ |
| built | P12. Coding agents know Rivet: docs written for them, and Rivet's tools as theirs | built | 0.15 | 10 | 301 (28) | — | · | · | · | · | · | · | · | · | ✓ | ½ |
| built | P13. Quick fixes, signature help, inlay hints and an outline | built | 0.80 | 4 | 8 (3) | — | ✓ | ✓ | ½ | · | ✓ | ✓ | ✓ | ✓ | ½ | ✓ |
| built | P14. Editors beyond VS Code, and Rivet coloured on GitHub | built | 0.95 | 5 | 0 (0) | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ½ | ✓ |
| built | P15. Breakpoints and values in Rivet's own lines | built | 0.50 | 1 | 3 (1) | — | ½ | ½ | · | ½ | ½ | ✓ | ✓ | · | ✓ | · |
| built | P16. Studio's output in the editor, each line a link to its Rivet line | built | 0.50 | 1 | 0 (0) | — | — | — | — | — | — | — | — | · | ✓ | ½ |
| built | P17. A REPL: type Rivet, see what it gives | built | 0.35 | 2 | 442 (13) | — | · | · | ½ | · | ½ | ✓ | · | · | ✓ | ½ |
| built | P18. `rivet bench`: benchmarks written like tests | built | 0.30 | 2 | 0 (0) | — | ✓ | ✓ | · | · | · | ✓ | · | · | · | · |
| built | P19. Open Studio on the game and play it from `rivet` or the editor | built | 0.70 | 4 | 372 (4) | — | ✓ | ✓ | ✓ | ✓ | · | ✓ | ✓ | · | ½ | ½ |
| built | P20. Code changed while a playtest runs | built | 0.25 | 2 | 123 (2) | — | · | · | · | · | · | ½ | ½ | · | ✓ | ½ |
| built | P21. Convert Luau to Rivet | built | 0.20 | 11 | 18 (1) | — | · | · | · | ✓ | ½ | ½ | · | · | · | · |
| built | P22. Rivet and Luau in one game, both ways | built | 0.89 | 0 | 0 (0) | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ½ | — | ½ |
| not | P23. roblox-ts packages from npm | not | 0.30 | — | 0 (0) | — | · | · | · | · | ✓ | ✓ | · | ✓ | · | · |
| built | P24. Update packages, and list the out-of-date ones | built | 0.80 | 0 | 0 (0) | — | ✓ | ✓ | ✓ | · | ✓ | ✓ | ✓ | ✓ | · | ✓ |
| built | P25. Publish a Rivet package for others to add | built | 0.80 | 2 | 0 (0) | — | ✓ | ½ | ✓ | · | ✓ | ✓ | ✓ | ✓ | ½ | ✓ |
| built | P26. Several places of one game in one project, sharing code | built | 0.60 | 2 | 325 (10) | — | ✓ | ✓ | · | ½ | ✓ | ½ | ✓ | · | ½ | ½ |
| built | P28. Images, sounds and meshes uploaded from files, their ids written into code | built | 0.50 | 5 | 396 (10) | — | — | — | — | — | — | — | — | · | ½ | ✓ |
| built | P29. CI from `rivet new`: a workflow that installs Rivet, checks and tests | built | 0.30 | 1 | 0 (0) | — | · | · | ✓ | · | · | ✓ | · | · | ½ | ½ |
| built | P30. Read and change a player's saved data from the command line | built | 0.33 | 2 | 115 (2) | — | — | — | — | — | — | — | — | · | ½ | ½ |
| built | P31. `rivet fix`: code rewritten when a form of Rivet changes | built | 0.35 | 0 | 0 (0) | — | ✓ | ✓ | ½ | · | · | · | ✓ | · | · | · |
| built | P32. What is built in Studio saved back to the project | built | 0.83 | 9 | 278 (6) | — | — | — | — | — | — | — | — | ½ | ✓ | ✓ |
| built | P33. See a screen without playing: stories | built | 0.17 | 3 | 0 (0) | — | — | — | — | — | — | — | — | · | · | ½ |

## The language

"Standard" is the share of eight languages that have the feature. "Roblox" is the Luau that does its job in the collected code, per 1,000 lines, over 716 projects and 2,680,613 lines, with the share of projects that use it. "Ours" counts the places our games and ports do it by hand (25,070 lines). — is a measure that does not apply. A feature Rivet has built is listed last, unranked.

| Rank | Feature | Rivet today | Standard | Roblox per 1,000 lines (projects) | Ours | Score | rust | go | gleam | zig | ts | swift | kotlin | luau |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| built | L1. Sort a list | built | 1.00 | 0.49 (34%) | 0 | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| built | L2. Find, contains, map, filter and pop on a list | built | 0.75 | 1.28 (54%) | 4 | — | ✓ | ½ | ✓ | · | ✓ | ✓ | ✓ | ½ |
| built | L3. Print and interpolate any value: a list, a map, a struct | built | 0.94 | — | — | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ½ |
| built | L4. Traits: one behaviour named across types | built | 0.62 | — | 0 | — | ✓ | ✓ | · | · | ✓ | ✓ | ✓ | · |
| built | L5. Methods on enums | built | 0.56 | — | 17 | — | ✓ | ½ | · | ✓ | · | ✓ | ✓ | · |
| built | L6. Type aliases | built | 1.00 | 14.50 (84%) | 4 | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| built | L7. Multi-line strings | built | 0.94 | — | 0 | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ½ |
| built | L8. Operators on your own structs | built | 0.50 | — | 0 | — | ✓ | · | · | · | · | ✓ | ✓ | ✓ |
| built | L9. Functions that take any number of values | built | 0.69 | 4.49 (69%) | 0 | — | · | ✓ | · | ½ | ✓ | ✓ | ✓ | ✓ |
| built | L10. Break or continue an outer loop by its label | built | 0.86 | — | 0 | — | ✓ | ✓ | — | ✓ | ✓ | ✓ | ✓ | · |
| built | L11. Take a struct apart into names | built | 0.62 | — | 1 | — | ✓ | · | ✓ | ½ | ✓ | ½ | ✓ | · |
| built | L12. `assert` | built | 0.75 | 4.85 (55%) | 0 | — | ✓ | · | ✓ | ✓ | · | ✓ | ✓ | ✓ |
| built | L13. Bounds on generic types: `T: Priced` | built | 0.69 | — | 4 | — | ✓ | ✓ | · | ½ | ✓ | ✓ | ✓ | · |
| built | L14. Structs equal by value, and as map keys | built | 0.75 | — | 0 | — | ✓ | ✓ | ✓ | ½ | · | ✓ | ✓ | ½ |
| built | L15. A sub-list by range: `list[2..4]` | built | 0.81 | 0.19 (17%) | 2 | — | ✓ | ✓ | · | ✓ | ✓ | ✓ | ✓ | ½ |
| built | L16. Luau's library typed as Luau types it | built | — | 0.24 (19%) | 0 | — | — | — | — | — | — | — | — | — |

## What Rivet has of each

- **P27. Products, passes and badges declared in code, made through Open Cloud**: part: products named and priced in code, made through Open Cloud (PR 141); game passes and badges not, since no game sells or gives one and the key can't reach passes ("Scope not authorized.")
- **P1. Install Rivet in one step**: built: one line, `install.sh` or `install.ps1`, puts rivet, luau and the VS Code extension in (PR 123); checked from a fresh home on Linux with VS Code 1.151.0, and on every merge on Windows, macOS and Linux
- **P2. Update Rivet in one command**: built: `rivet update` (PR 115) moved 0.2.200 to 0.2.204, 2026-12-15
- **P3. A game names the Rivet version it needs, and gets it**: built: `rivet = "0.2.204"` in rivet.toml, which `rivet new` writes; an older Rivet says "this game needs Rivet 0.3.0 or newer ... run `rivet update`" (PR 123)
- **P4. `rivet --version`, numbered releases and release notes**: built: every merge to main is a release, 0.2.<run>, with notes from its pull requests; `rivet --version` names it and its commit (PR 115, 123, 151)
- **P5. Rivet on macOS and Linux**: built: rivet-windows.zip, rivet-macos.zip and rivet-linux.zip, each tested on its system on every merge (PR 123, 151)
- **P6. `rivet new` with several starting points**: built: `rivet new <folder> <start>`, with pad, obby, round and lobby (PR 128)
- **P7. Build Studio plugins in Rivet**: built: a folder whose rivet.toml has `[plugin]` builds a Studio plugin (PR 127)
- **P8. A guide that teaches Rivet from the start**: built: docs/, from getting started and the tour to guides, the reference and coming from Luau, every sample checked by `cargo test` (PR 122)
- **P9. A reference of every built-in and of Roblox's API as Rivet sees it**: built: docs/reference/builtins.md, written by the compiler; `rivet doc <game> Part.Touched` gives Roblox's API as Rivet types it (PR 131)
- **P10. Doc comments shown in the editor, and `rivet doc`**: built: the comment above a name shows on hover and in `rivet doc` (PR 131)
- **P11. Error codes, and `rivet explain`**: built: every error has a code, and `rivet explain <code>` prints its page (PR 131)
- **P12. Coding agents know Rivet: docs written for them, and Rivet's tools as theirs**: built: docs/agents.md, the loop and the `rivet` commands as an agent's tools; an agent given only it wrote a game `rivet check` passes (PR 131)
- **P13. Quick fixes, signature help, inlay hints and an outline**: built: quick fixes from each error's own fix, signature help, type hints, the outline (PR 125)
- **P14. Editors beyond VS Code, and Rivet coloured on GitHub**: built: Neovim, which `rivet setup` puts in; .rivet coloured as Luau on GitHub (PR 125)
- **P15. Breakpoints and values in Rivet's own lines**: built: `rivet debug`, breakpoints and values on Rivet lines in a game's tests (PR 137)
- **P16. Studio's output in the editor, each line a link to its Rivet line**: built: `rivet play` brings a playtest's output back to the terminal in Rivet's lines (PR 137); `rivet errors` and `rivet logs` do it for a live game (PR 49, 213)
- **P17. A REPL: type Rivet, see what it gives**: built: `rivet repl`, on the stand-in server (PR 130)
- **P18. `rivet bench`: benchmarks written like tests**: built: `bench` blocks in a game, timed by `rivet bench` (PR 124)
- **P19. Open Studio on the game and play it from `rivet` or the editor**: built: `rivet play` opens Studio on the game and starts a playtest (PR 137); not yet tried on the owner's Studio
- **P20. Code changed while a playtest runs**: built: a playtest restarts with each build, players kept (PR 145)
- **P21. Convert Luau to Rivet**: built: `rivet convert` (PR 140); simple-game converts and plays as before
- **P22. Rivet and Luau in one game, both ways**: built: a typed Luau module beside each Rivet file, which Luau requires (PR 161)
- **P23. roblox-ts packages from npm**: not: npm's roblox-ts packages are not read, with the reason in decisions/ (PR 165)
- **P24. Update packages, and list the out-of-date ones**: built: `rivet outdated`, with `--update` and `--latest` (PR 165)
- **P25. Publish a Rivet package for others to add**: built: `rivet publish <package>` to a Rivet registry, `rivet add rivet:scope/name` (PR 149)
- **P26. Several places of one game in one project, sharing code**: built: a game of several places sharing code; the lobby starting point is one (PR 128)
- **P28. Images, sounds and meshes uploaded from files, their ids written into code**: built: `@file` in an asset struct, uploaded by `rivet assets`, ids in assets.lock (PR 143)
- **P29. CI from `rivet new`: a workflow that installs Rivet, checks and tests**: built: `rivet new` writes a workflow that installs Rivet, checks and tests (PR 128); run step by step by tools/check.sh, not yet on GitHub in a game's own repository
- **P30. Read and change a player's saved data from the command line**: built: `rivet data <game> <place> <store> <player>` reads and changes a save (PR 143)
- **P31. `rivet fix`: code rewritten when a form of Rivet changes**: built: `rivet fix` rewrites each old form from the fix its error carries (PR 166)
- **P32. What is built in Studio saved back to the project**: built: place/ holds what is built in Studio, written back while `rivet dev` runs (PR 143)
- **P33. See a screen without playing: stories**: built: `story` blocks, and `rivet story` (PR 145)

- **L1. Sort a list**: built: `list.sort(|a, b| a > b)`, stable (PR 114, 2026-12-15); before it, three games sorted by hand
- **L2. Find, contains, map, filter and pop on a list**: built: `find`, `contains`, `filter`, `map` and `pop` (PR 129); the games find with them (decisions/2026-12-15-0501). Four loops stay: two in the games walk a tag struct (`for tree in Tree`), which is no list, and two in the Vesteria port keep the shape of its original
- **L3. Print and interpolate any value: a list, a map, a struct**: built: `print` and `"{x}"` take any value, a list, a map or a struct (PR 129)
- **L4. Traits: one behaviour named across types**: built: `trait Priced`, `struct Ware: Priced` (PR 135)
- **L5. Methods on enums**: built: methods on enums, `ore.worth()` (PR 148); 67 of the 80 functions became methods (decisions/2026-12-15-0500). The 17 left live in the file that draws or places the case, a look file's colours or a market's parts, since a method is written inside its enum and Rivet has no `impl` from another file yet (plan step 23)
- **L6. Type aliases**: built: `type Row = [string: int]` (PR 129), and a type of its own, `type Coins: int` (PR 214)
- **L7. Multi-line strings**: built: `"""` strings, in language.md since PR 171
- **L8. Operators on your own structs**: built: `fn +(self, other: Money)` (PR 171)
- **L9. Functions that take any number of values**: built: `prices: int...` (PR 163)
- **L10. Break or continue an outer loop by its label**: built: `break rows` and `continue rows` (PR 152)
- **L11. Take a struct apart into names**: built: `let Tile(x, y: row) = tile` (PR 169)
- **L12. `assert`**: built: `assert` (PR 129)
- **L13. Bounds on generic types: `T: Priced`**: built: `fn cheapest[T: Priced]` (PR 135). The four generic functions still handed a function are handed a different one at each call (`total(items, |o| chance(zone, o))`), which no bound names
- **L14. Structs equal by value, and as map keys**: built: `value struct`, equal by value and a map key by value (PR 159)
- **L15. A sub-list by range: `list[2..4]`**: built: `list[a..b]` (PR 156)
- **L16. Luau's library typed as Luau types it**: built: `table.find`, `table.remove` and `string.split` take and give what Luau's own types say (PR 171)

## Precision

What each pattern matched and what was kept after reading it (verdicts.py). The projects for P7 are every project kinds.py marks as a Studio plugin, so nothing was matched by a pattern; P23 is not counted (README.md, "Limits").

| Item | DevForum topics matched | Kept | Projects matched | Kept |
|---|---|---|---|---|
| P1. Install Rivet in one step | 1 | 0 | 7 | 4 |
| P2. Update Rivet in one command | 0 | 0 | 0 | 0 |
| P3. A game names the Rivet version it needs, and gets it | 0 | 0 | 1 | 2 |
| P4. `rivet --version`, numbered releases and release notes | 0 | 0 | 0 | 0 |
| P5. Rivet on macOS and Linux | 14 | 8 | 6 | 2 |
| P6. `rivet new` with several starting points | 8 | 5 | 3 | 3 |
| P7. Build Studio plugins in Rivet | 9 | 1 | — | all plugins |
| P8. A guide that teaches Rivet from the start | 8 | 8 | 3 | 1 |
| P9. A reference of every built-in and of Roblox's API as Rivet sees it | 0 | 0 | 39 | 2 |
| P10. Doc comments shown in the editor, and `rivet doc` | 3 | 3 | 5 | 3 |
| P11. Error codes, and `rivet explain` | 0 | 0 | 0 | 0 |
| P12. Coding agents know Rivet: docs written for them, and Rivet's tools as theirs | 41 | 28 | 13 | 10 |
| P13. Quick fixes, signature help, inlay hints and an outline | 11 | 3 | 8 | 4 |
| P14. Editors beyond VS Code, and Rivet coloured on GitHub | 4 | 0 | 10 | 5 |
| P15. Breakpoints and values in Rivet's own lines | 1 | 1 | 1 | 1 |
| P16. Studio's output in the editor, each line a link to its Rivet line | 2 | 0 | 1 | 1 |
| P17. A REPL: type Rivet, see what it gives | 14 | 13 | 7 | 2 |
| P18. `rivet bench`: benchmarks written like tests | 1 | 0 | 5 | 2 |
| P19. Open Studio on the game and play it from `rivet` or the editor | 12 | 4 | 5 | 4 |
| P20. Code changed while a playtest runs | 2 | 2 | 2 | 2 |
| P21. Convert Luau to Rivet | 1 | 1 | 29 | 11 |
| P22. Rivet and Luau in one game, both ways | 0 | 0 | 33 | 0 |
| P23. roblox-ts packages from npm | 0 | 0 | — | — |
| P24. Update packages, and list the out-of-date ones | 0 | 0 | 0 | 0 |
| P25. Publish a Rivet package for others to add | 0 | 0 | 11 | 2 |
| P26. Several places of one game in one project, sharing code | 12 | 10 | 6 | 2 |
| P27. Products, passes and badges declared in code, made through Open Cloud | 2 | 1 | 24 | 3 |
| P28. Images, sounds and meshes uploaded from files, their ids written into code | 20 | 10 | 5 | 5 |
| P29. CI from `rivet new`: a workflow that installs Rivet, checks and tests | 0 | 0 | 1 | 1 |
| P30. Read and change a player's saved data from the command line | 2 | 2 | 4 | 2 |
| P31. `rivet fix`: code rewritten when a form of Rivet changes | 0 | 0 | 1 | 0 |
| P32. What is built in Studio saved back to the project | 20 | 6 | 10 | 9 |
| P33. See a screen without playing: stories | 0 | 0 | 5 | 3 |

## Our own code, before

Where our games do by hand what a missing feature does.

L2. Find, contains, map, filter and pop on a list: `examples/fireflies/round.rivet:44`

```rivet
fn row_of(player: Player) -> Row? {
    for row in board {
        if row.name == player.Name {
            return row
        }
    }

    nil
}
```

L3. Print and interpolate any value: a list, a map, a struct: `None`

```rivet
print("{spot.X}, {spot.Y}, {spot.Z}")
```

L5. Methods on enums: `examples/quarry/rules.rivet:34`

```rivet
pub fn worth(ore: Ore) -> int {
    match ore {
        Stone => 1
        Copper => 3
        Iron => 7
        Silver => 15
        Gold => 32
        Crystal => 80
    }
}
```
