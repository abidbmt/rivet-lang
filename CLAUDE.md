# How Rivet is built

Rivet is a language made for Roblox games that compiles to Luau. It is private, and nothing in it is stable until the owner says it goes public. Read [plan.md](plan.md) (the plan, the sheet every choice is judged on, the 40 pains) and [lessons.md](lessons.md) before your first change.

## The method

1. **One goal at a time: the next game the owner can play.** All work moves toward it, following plan.md's steps in order. A game is a few hundred lines of Rivet, built into a place the owner opens in Studio. It names the pains it removes, by number.
2. **Claude makes the choices.** Judge each one on the sheet (plan.md, "The sheet"), as a whole, on the same game code. Write it as one entry in [decisions.md](decisions.md), with the code before and after. No branches per option, pages, pick notes, reviews or look-backs. Ask the owner no design questions.
3. **Two ways only when truly unsure,** and both fit in an afternoon. The same thread tries both on the same code and writes one line on the result.
4. **[language.md](language.md) holds every form of Rivet as short code.** Any change to how Rivet code looks changes it in the same pull request, and rewrites the games and tests with it. Nothing changes Rivet's look without showing up there.
5. **Every game is checked on real Roblox** through Open Cloud, besides the tests off Roblox. Speed is measured once per game (the 50,000-enemy step against careful hand-written Luau), not per choice.
6. **Work never waits for the owner.** Threads run side by side whenever their files don't overlap. Each ends with a pull request that the thread merges itself once the tests pass.
7. **Every thread that merges updates the state file**, `/mnt/project-files/rivet/state.md`: Rivet's forms, recent decisions with dates, and what is running. Read it again just before writing, since other threads write it too. When plan.md changes, copy it to `/mnt/project-files/rivet/plan.md`.
8. **The owner hears** when a game is done, and at most one short note a day otherwise: what they can play, code changes they would notice (before and after), anything to overrule, and any step running longer than expected. Questions only when Claude cannot go on without them, in chat, with code.
9. **When the owner pushes back, change it.** If the choice really was better, show why once, with both versions of the same code, then do what they say.
10. **Facts come from sources, never memory or reputation.** Luau and Roblox facts come from [platform/](platform/README.md) or the live source, with version and date. Speed claims come from our own benchmarks. A library that answers a pain is read beside every rival in the collection, never one per pain.

A new rule has to earn its place here.

## Where things are

| Path | What it holds |
|---|---|
| [plan.md](plan.md) | The plan, the sheet and the pains. Only the owner changes the sheet. |
| [language.md](language.md) | Every form of Rivet. |
| [docs/](docs/README.md) | Rivet's documentation: getting started, the tour from a first script to a whole game, guides for each job, the reference, coming from Luau, and every error explained. Every sample is checked by `cargo test` (`compiler/tests/docs.rs`): it compiles, gives no warning, and what it prints is what the page says. `RIVET_DOCS=tour cargo test --test docs` checks some pages. A change to a form or a message changes the pages that show it. |
| [docs/style.md](docs/style.md) | Writing Rivet well: for each job a game does, the form to write and the Luau habit it replaces. |
| [decisions.md](decisions.md) | Every choice, one entry each, newest last. |
| [syntax-map/](syntax-map/README.md) | The three syntax families over the same game code, and why B, braces, was picked. |
| [compiler/](compiler/README.md) | The compiler and the `rivet` command. Its README lays out the stages. |
| [framework/](framework/README.md) | Rivet's own framework, written in Rivet and built into the compiler: `use rivet.note.{tell}`, `use rivet.round.{count_down}`. |
| `tests/cases/` | Case tests: `x.rivet` beside `x.out` and `x.luau`, or `x.err`; `x.tests` holds what its `test`s report, `x.coverage` what `--coverage` adds, `x.warn` its warnings. A Roblox program has `x.luau` alone, or an `x.out` too when it runs on `tests/stand-in.luau` (a clock, `task`, Instances to destroy). A folder with `main.rivet` is a game of several files; `kits` uses a package of each kind, and `rivet test tests/cases/kits --roblox` runs them on a real server. `tests/packages/` holds Rivet packages the cases add. |
| `tests/roblox/` | Checks on real Roblox that need players or two servers, `oops/`, the game that stops on purpose for `rivet errors`, and `stops/`, whose remote stops twice with different calls, for the Error Report; `python3 tests/roblox/sync.py` runs Rivet's Studio plugin on a real server with what `rivet dev` sends; `python3 tests/roblox/data.py` reads back with `rivet data` the save game 5 wrote, and changes it; `python3 tests/roblox/run.py saving` (or `garden`, `screens`, `workshop`, `keep`, `beacons`, `lanterns`, `harbor`, `quarry`, `starfall`, `hedge`, `threads`, `limit`, `restart`, `wire`, `sends`, `regatta`, `latest`, `synced`, `gavel`, `fireflies`, `timber`, `tidy`, `assets`); `--server-authority` runs one on a saved version with Server Authority on. |
| `examples/` | Programs that build into places. `examples/hello` is the walking skeleton; `examples/coin-field` is game 1; `examples/wave-defense` is game 2; `examples/arena` is game 3; `examples/lobby` is game 4; `examples/garden` is game 5; `examples/workshop` is game 6; `examples/keep` is game 7, in seven files; `examples/beacons` is game 8, with tests written in Rivet, grown into the whole game (plan step 7) with a Robux purchase; `examples/lanterns` is game 9, with Results and `rivet fmt`; `examples/harbor` is game 10, with whole ints, generic functions and stops that name their Rivet lines; `examples/quarry` is game 11, with tag structs, remote calls named in stops and slow threads reported; `examples/starfall` is game 12, with entity structs; `examples/hedge` is game 13, with a package added by `rivet add`; `examples/orchard` is game 14, with tests on real Roblox that play players; `examples/regatta` is game 15, with structs, lists and enums with values a client sends. `examples/cove` is game 16, with Roblox's own children typed (`player.Character`, `Backpack`, `PlayerGui`) and `await` for what an Instance holds. `examples/gavel` is game 17, an auction whose lot, sales and board are `synced var`s. `examples/cinder` is game 18, a hot-cinder round whose tests play two and three players off Roblox, on the stand-in server. `examples/fireflies` is game 19, whose controls are an `input struct`: one declaration for a keyboard and mouse, a gamepad and touch, made into Roblox's input actions. `examples/timber` is game 20, whose animations and sounds are `asset struct`s, named once by id and played by name, and whose woodcutters walk heavily under a log through `Heavy.animate(body) until carrying`. `examples/apiary` is game 21, whose meadow, hive, quests and purse talk only through the game's own events, `event fn`s heard with `on`. `examples/clocktower` is game 22, whose round, climbs, winds and saved gift are `Moment`s on the clock every side shares, shown by `rivet.time` on screens that follow the clock. `examples/tidy` is a Studio plugin written in Rivet: `[plugin]` in its `rivet.toml`, built into a model `rivet dev` puts in Studio's plugins folder. |
| `tests/standin/` | `probe.luau`, the same questions for Rivet's stand-in server (`compiler/src/standin/`, where `rivet test` runs tests that reach Roblox) and a real one; `probe.roblox`, Roblox's answers, which `cargo test` holds the stand-in to; `check.py` asks Roblox again. |
| [ports/](ports/README.md) | Real Roblox code by others, written again in Rivet: decimal, SHA-256, Chickynoid's step, jecs, simple-game's server and Vesteria's damage manager. Each prints what its original prints, in `cargo test` (`compiler/tests/ports.rs`); `python3 ports/run.py chickynoid` runs both on real Roblox. |
| `editors/vscode/` | The VS Code extension: it starts `rivet lsp`, the language server in `compiler/src/editor/`. `xvfb-run -a npm test` there runs VS Code itself on a copy of `compiler/tests/editor/game`. `editors/nvim/` is the same server in Neovim, which `rivet setup` installs; `editors/nvim/test/run.sh` runs Neovim headless on the same game. |
| [site/](site/README.md) | The owner's pages: the playground (Rivet to Luau in the browser) and each game's page, Rivet beside Luau and its slips, from `site/games/<game>.md`; and language.md mirrored into a doc they comment on. A new game adds its `site/games/` page; a change to language.md is mirrored. |
| `bench/` | The speed checks: `bench/wave-step` is the 50,000-enemy step against the hand-written bar; [bench/targets](bench/targets/README.md) is the target for each kind of work (plan step 11), with every library in the collection that does it; `bench/mote-step` is 50,000 entities coming and going; [bench/wire](bench/wire/README.md) weighs game 7's round and board as remotes send them. |
| `tools/` | `build-luau.sh` (Luau for the tests), `roblox-run.py` (a run on real Roblox, for some seconds, or of a Luau file), `roblox-template.py` (the test place as the owner saved it, the template of every place they get), `roblox-archive-run.py` (a game built into an archive, run by Roblox from a saved version of the test place, which it then saves back), `roblox-api.py` (Roblox's API for the compiler, [compiler/roblox/](compiler/roblox/README.md)), `platform-age.py` (the log's age, at session start). |
| [platform/](platform/README.md) | What Luau, Roblox and the community's tools are today, the daily watch's log, and its steps ([watch.md](platform/watch.md)). |
| [carried/](carried/README.md) | What came from the old repository: evidence and tools, not decisions. |

## Day to day

```sh
eval "$(sh tools/build-luau.sh)"     # Luau for the tests, once a session
cd compiler
cargo fmt && cargo clippy --all-targets -- -D warnings
cargo test                            # every case, at -O0 and at -O1, and every program's tests
cargo run -- test ../examples/beacons # a program's tests, off Roblox; --coverage lists the lines none ran
cargo run -- bench ../examples/hedge  # time its benches, interpreted and native; `rivet test` runs each once
cargo run -- test ../examples/orchard            # those that reach Roblox too, on Rivet's stand-in server off Roblox
cargo run -- test ../examples/orchard --roblox   # and those on a fresh server of the test place each, where both must agree
cargo run -- standin ../tests/standin/probe.luau # Luau on the stand-in server; python3 ../tests/standin/check.py asks Roblox the same
cargo run -- profile ../examples/wave-defense export.json   # a Script Profiler export from Studio, in Rivet's names
cargo run -- fmt ../examples/beacons  # the one layout; every Rivet file is in it, and cargo test checks
cargo run -- check ../examples/beacons   # errors, or else warnings; a game gives none, and cargo test checks
cargo run -- dev ../examples/beacons  # build and test on every save; Rivet's Studio plugin puts each build in the open place
cargo run -- lsp                      # the language server an editor starts; editors/vscode is the extension
cargo run -- add ../examples/hedge daemon6109/astar-pathfinding as astar   # a Wally package, or a Rivet one from a folder or git; `remove` takes it out
cargo run -- place ../examples/hello  # place.rbxl and rivet.rbxm, written by Rivet itself
python3 ../tools/roblox-template.py ~/.cache/rivet/template   # the owner's test place, as saved: template.rbxl, or .rbx once Roblox sends archives
cargo run -- place ../examples/hello --template ~/.cache/rivet/template   # the place the owner gets; --archive makes it build/place.rbx
python3 ../tools/roblox-run.py ../examples/hello   # run it on real Roblox
cargo run -- publish ../tests/roblox/oops 126266032320624   # save a version of the check place; --live publishes it
cargo run -- errors ../tests/roblox/oops   # its live errors, in Rivet lines
cargo run -- data ../examples/garden 126266032320624 Garden 9101   # a player's save; `coins = 12` after it changes it
cargo run -- assets ../tests/roblox/assets 126266032320624   # upload what its asset structs name with @file; ids in assets.lock
```

- **The hard limits are tests where they can be.** Every case runs at every optimization level and must print the same (hard limit 1).
- **Expected files** change only on purpose: `RIVET_ACCEPT=1 cargo test`, then read the diff.
- **Real Roblox** needs the Open Cloud key, which the cloud environment adds to every request to apis.roblox.com (a network secret; `$ROBLOX_API_KEY` works too), and the test place in `tools/roblox-test-place.json`. A run puts Rivet's scripts into the test place as it is, for that run only: nothing is uploaded or saved, and the owner's settings there stay.
- **`rivet publish` and `rivet errors`** are checked on "Rivet publish check" (place 126266032320624, in the test game), never on the owner's test place. They send requests through the system's `curl`.
- **A place for the owner** is built into the template, so their settings stay. Download it fresh before each game.
- **Stand-ins**, when a community tool does a job Rivet doesn't yet, say STAND-IN and never shape Rivet: nobody writes their files by hand. None is left: Rivet writes its own place files since step 8.
- **Rivet is written as [docs/style.md](docs/style.md) says,** in games, ports, tests and docs: when Rivet has a form for a job, that form, not the Luau way written in Rivet. A new form adds its line there.
- **Game files hold game code.** Notes go in decisions.md or a folder's README, not at the top of a game.
- **Only licensed code is ported or copied.** Code without a license is only counted.
- **Write plainly:** the answer first, short sentences, code instead of description.
- **Code shown to the owner is laid out as `rivet fmt` lays out Rivet,** in reports, pull requests, state.md and docs alike: a blank line between parts, one idea per line (an Instance with many properties takes one a line), and the code before and after in separate blocks. The Luau Rivet writes is spaced the same way.

## Pull requests

Work on your thread's branch. Open a pull request, and merge it yourself once `cargo test` passes and the `tests` check is green. A pull request that changes how Rivet looks says so first, with the code before and after. After merging, update the state file.
