# The case tests

A program each, compiled at every level by `cargo test --test cases`, with what must come of it beside it.

| Beside `x.rivet` | What it holds |
|---|---|
| `x.out` | What it prints. A Roblox program has one too when it runs on [stand-in.luau](../stand-in.luau) |
| `x.err` | The compile errors it must give |
| `x.tests` | What its `test`s report |
| `x.coverage` | What `--coverage` adds |
| `x.story` | What its `story`s show |
| `x.warn` | Its warnings |
| `x.luau` | The program's own part of its Luau, where nothing else checks it or the text is the point |

A folder with `main.rivet` is a game of several files. `kits` uses a package of each kind, and `rivet test tests/cases/kits --roblox` runs them on a real server. The Rivet packages the cases add are in [packages/](../packages/README.md).
