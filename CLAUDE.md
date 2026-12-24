# How Rivet is built

Rivet is a language made for Roblox games that compiles to Luau. It is private, and nothing in it is stable until the owner says it goes public. Read [plan.md](plan.md) (the plan, the sheet every choice is judged on, the 40 pains) and [lessons.md](lessons.md) before your first change.

## The method

1. **One goal at a time: the next game the owner can play.** All work moves toward it, following plan.md's steps in order. A small game is a few hundred lines of Rivet, built into a place the owner opens in Studio. It names the pains it removes, by number. Large games, each the size of a real one and each a different kind of game, grow beside them: a form a small game adds lands in every large game that does its job (plan.md, step 22).
2. **Claude makes the choices.** Judge each one on the sheet (plan.md, "The sheet"), as a whole, on the same game code. Write it as one entry, a file of its own in [decisions/](decisions/README.md), with the code before and after. No branches per option, pages, pick notes, reviews or look-backs. Ask the owner no design questions.
3. **Two ways only when truly unsure,** and both fit in an afternoon. The same thread tries both on the same code and writes one line on the result.
4. **[language.md](language.md) holds every form of Rivet as short code.** Any change to how Rivet code looks changes it in the same pull request, keeps the old form as an error whose fix writes the new one (`Diagnostic::old_form`), and rewrites the games and tests with `rivet fix`. Nothing changes Rivet's look without showing up there.
5. **Every game is checked on real Roblox** through Open Cloud, besides the tests off Roblox. Speed is measured once per game (the 50,000-enemy step against careful hand-written Luau, and for a large game played by many, a full server's step and the bytes each player gets), not per choice.
6. **Work never waits for the owner.** Threads run side by side whenever their files don't overlap. Each ends with a pull request that the thread merges itself, at once, with `python3 tools/land.py <number>`: main merged in, the files the compiler writes written again, merged. The full checks run on main right after; when they fail, the thread fixes forward at once.
7. **Every thread whose work lands updates the state file**, `/mnt/project-files/rivet/state.md`: Rivet's forms, recent decisions with dates, and what is running. Read it again just before writing, since other threads write it too. When plan.md changes, copy it to `/mnt/project-files/rivet/plan.md`.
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
| [decisions/](decisions/README.md) | Every choice, one entry each, a file each, named by when it was written: `decisions/2026-12-15-0421-one-file-per-decision.md`. [decisions.md](decisions.md) holds those to 2026-12-15 and takes no more. |
| [syntax-map/](syntax-map/README.md) | The three syntax families over the same game code, and why B, braces, was picked. |
| [compiler/](compiler/README.md) | The compiler and the `rivet` command. Its README lays out the stages. |
| [framework/](framework/README.md) | Rivet's own framework, written in Rivet and built into the compiler: `use rivet.note.{tell}`, `use rivet.round.{count_down}`. |
| `tests/cases/` | Case tests: `x.rivet` beside `x.out` or `x.err`; `x.tests` holds what its `test`s report, `x.coverage` what `--coverage` adds, `x.story` what its `story`s show, `x.warn` its warnings. `x.luau` holds the program's own part of its Luau, where nothing else checks it or the text is the point. A Roblox program has an `x.out` too when it runs on `tests/stand-in.luau` (a clock, `task`, Instances to destroy). A folder with `main.rivet` is a game of several files; `kits` uses a package of each kind, and `rivet test tests/cases/kits --roblox` runs them on a real server. `tests/packages/` holds Rivet packages the cases add. |
| `tests/roblox/` | Checks on real Roblox that need players or two servers, `oops/`, the game that stops on purpose for `rivet errors`, and `stops/`, whose remote stops twice with different calls, for the Error Report; `python3 tests/roblox/sync.py` runs Rivet's Studio plugin on a real server with what `rivet dev` sends, and `live.py` a playtest it restarts with a new build; `python3 tests/roblox/data.py` reads back with `rivet data` the save game 5 wrote, and changes it; `python3 tests/roblox/run.py <check>` runs one check, and with none names them all; `ids/`, a game with one asset id Roblox doesn't have and one of the wrong kind, which `rivet test tests/roblox/ids --roblox` fails with both; `next/`, a check one switch of the coming Roblox fails, for `rivet test --roblox --next`; `--server-authority` runs one on a saved version with Server Authority on. |
| `examples/` | Programs that build into places. `examples/hello` is the walking skeleton; every other folder is a game, whose README says its number and what it brought. |
| `tests/requires/` | Luau that requires a Rivet game's files through the typed modules Rivet writes beside `main`: `uses.luau`, which `luau-analyze` passes and `luau` runs, printing `uses.out`; `wrong.luau`, whose wrong calls it reports as `wrong.err`; `typed/`, the modules as written; `roblox.luau`, the same on real Roblox. |
| `tests/convert/` | Luau games from the collection, as their repositories hold them, each beside what `rivet convert` writes from it (`x.rivet/`); `x.port` names the port whose stand-in it plays on, printing what the original prints. |
| `tests/fix/` | `game/`, a game in every old form that has a fix and every warning whose fix is sure, and `fixed/`, what `rivet fix` writes from it, which checks; `game.out`, what it prints. A change of form adds its old form to `game/`. |
| `tests/standin/` | `probe.luau`, the same questions for Rivet's stand-in server (`compiler/src/standin/`, where `rivet test` runs tests that reach Roblox) and a real one; `probe.roblox`, Roblox's answers, which `cargo test` holds the stand-in to; `check.py` asks Roblox again. |
| [ports/](ports/README.md) | Real Roblox code by others, written again in Rivet: decimal, SHA-256, Chickynoid's step, jecs, simple-game's server and Vesteria's damage manager. Each prints what its original prints, in `cargo test` (`compiler/tests/ports.rs`); `python3 ports/run.py chickynoid` runs both on real Roblox. |
| `editors/vscode/` | The VS Code extension: it starts `rivet lsp`, the language server in `compiler/src/editor/`. `xvfb-run -a npm test` there runs VS Code itself on a copy of `compiler/tests/editor/game`. `editors/nvim/` is the same server in Neovim, which `rivet setup` installs; `editors/nvim/test/run.sh` runs Neovim headless on the same game. |
| [site/](site/README.md) | The owner's pages: the playground (Rivet to Luau in the browser) and each game's page, Rivet beside Luau and its slips, from `site/games/<game>.md`; and language.md mirrored into a doc they comment on. A new game adds its `site/games/` page; a change to language.md is mirrored. |
| `bench/` | The speed checks: `bench/wave-step` is the 50,000-enemy step against the hand-written bar; [bench/targets](bench/targets/README.md) is the target for each kind of work (plan step 11), with every library in the collection that does it; `bench/mote-step` is 50,000 entities coming and going; [bench/wire](bench/wire/README.md) weighs game 7's round and board as remotes send them. |
| `tools/` | `check.sh` (every check a pull request needs, here, on the branch merged with main), `luau-diff.py` (what a change does to a program's Luau, against main), `release-build.sh` (the zips for Windows, macOS and Linux, built on Linux), `catch-up.py` (main merged into the branch, the files the compiler writes written again), `land.py` (a pull request merged now by its thread, main merged in and the compiler's files written again; or, with `--later`, a queue `.github/workflows/land.yml` lands in batches), `build-luau.sh` (Luau for the tests), `roblox-run.py` (a run on real Roblox, for some seconds, or of a Luau file), `roblox-template.py` (the test place as the owner saved it, the template of every place they get), `roblox-archive-run.py` (a game built into an archive, run by Roblox from a saved version of the test place, which it then saves back), `roblox-api.py` (Roblox's API for the compiler, [compiler/roblox/](compiler/roblox/README.md)), `roblox-watch.py` (the daily watch's run on today's server: `api.txt` moved to its build, every game's checks there), `platform-age.py` (the log's age, at session start), `cldr.py` (`framework/language.rivet` and `compiler/src/text/cldr.rs`, each language's plurals, numbers, lists and ordinals, from CLDR). |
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
python3 ../tools/luau-diff.py beacons # what this checkout does to a game's or a case's Luau, against main; no name lists every one that changes
cargo run -- repl                     # type Rivet, see what it gives, on the stand-in server; :help
cargo run -- story ../tests/cases/story.rivet   # each `story`'s screen, an Instance a line; `rivet test` shows each once
cargo run -- test ../examples/orchard            # those that reach Roblox too, on Rivet's stand-in server off Roblox
cargo run -- test ../examples/orchard --roblox   # and those on a fresh server of the test place each, where both must agree
cargo run -- test ../tests/roblox/next --roblox --next   # on the coming Roblox: each switch left at Default turned on, a failure's switch named
cargo run -- standin ../tests/standin/probe.luau # Luau on the stand-in server; python3 ../tests/standin/check.py asks Roblox the same
cargo run -- profile ../examples/wave-defense export.json   # a Script Profiler export from Studio, in Rivet's names
cargo run -- fmt ../examples/beacons  # the one layout; every Rivet file is in it, and cargo test checks
cargo run -- fix ../examples          # each form Rivet changed, rewritten as Rivet writes it now
cargo run -- check ../examples/beacons   # errors, or else warnings; a game gives none, and cargo test checks
cargo run -- doc ../examples/beacons     # the game's names, each with its doc comment; `doc ../examples/beacons Part.Touched` looks one up
cargo run -- explain flow                # an error code's page, from docs/errors.md
cargo run -- dev ../examples/beacons  # build and test on every save; Rivet's Studio plugin puts each build in the open place
cargo run -- play ../examples/beacons # `rivet dev`, then Studio opened on the place and a playtest; its output here in Rivet lines
cargo run -- lsp                      # the language server an editor starts; editors/vscode is the extension
cargo run -- debug                    # the debugger an editor starts: a program's tests stopped at breakpoints on Rivet lines
cargo run -- add ../examples/hedge daemon6109/astar-pathfinding as astar   # a Wally package, or a Rivet one from a folder, git or a Rivet registry (`rivet:scope/name`, which `rivet publish <package>` fills); `remove` takes it out
cargo run -- outdated ../examples/hedge   # each package behind: locked, what fits, the latest; --update moves to what fits, --latest past it
cargo run -- convert ../tests/convert/simple-game /tmp/simple   # a Luau game into Rivet; what Rivet can't write stays Luau in place/
cargo run -- place ../examples/hello  # place.rbxl and rivet.rbxm, written by Rivet itself
python3 ../tools/roblox-template.py ~/.cache/rivet/template   # the owner's test place, as saved: template.rbxl, or .rbx once Roblox sends archives
cargo run -- place ../examples/hello --template ~/.cache/rivet/template   # the place the owner gets; --archive makes it build/place.rbx
python3 ../tools/roblox-run.py ../examples/hello   # run it on real Roblox
cargo run -- publish ../tests/roblox/oops 126266032320624   # save a version of the check place; --live publishes it
cargo run -- errors ../tests/roblox/oops   # its live errors, in Rivet lines
sh ../tools/check.sh                  # every check a pull request needs, on the branch merged with main
python3 ../tools/land.py 217          # merge pull request 217 now: main merged in, the compiler's files written again; then main's checks
cargo run -- data ../examples/garden 126266032320624 Garden 9101   # a player's save; `coins = 12` after it changes it
cargo run -- assets ../tests/roblox/assets 126266032320624   # upload what its asset structs name with @file; ids in assets.lock
```

- **The hard limits are tests where they can be.** Every case runs at every optimization level and must print the same (hard limit 1).
- **Expected files** change only on purpose: `RIVET_ACCEPT=1 cargo test`, then read the diff. After a merge they are written again, not merged: `tools/catch-up.py` does it, and the lander as it lands.
- **Real Roblox** needs the Open Cloud key, which the cloud environment adds to every request to apis.roblox.com (a network secret; `$ROBLOX_API_KEY` works too), and the test place in `tools/roblox-test-place.json`. A run puts Rivet's scripts into the test place as it is, for that run only: nothing is uploaded or saved, and the owner's settings there stay.
- **`rivet publish` and `rivet errors`** are checked on "Rivet publish check" (place 126266032320624, in the test game), never on the owner's test place. They send requests through the system's `curl`.
- **A place for the owner** is built into the template, so their settings stay. Download it fresh before each game.
- **Stand-ins**, when a community tool does a job Rivet doesn't yet, say STAND-IN and never shape Rivet: nobody writes their files by hand. None is left: Rivet writes its own place files since step 8.
- **Rivet is written as [docs/style.md](docs/style.md) says,** in games, ports, tests and docs: when Rivet has a form for a job, that form, not the Luau way written in Rivet. A new form adds its line there.
- **Game files hold game code.** Notes go in decisions/ or a folder's README, not at the top of a game.
- **Only licensed code is ported or copied.** Code without a license is only counted.
- **Write plainly:** the answer first, short sentences, code instead of description.
- **Code shown to the owner is laid out as `rivet fmt` lays out Rivet,** in reports, pull requests, state.md and docs alike: a blank line between parts, one idea per line (an Instance with many properties takes one a line), and the code before and after in separate blocks. The Luau Rivet writes is spaced the same way.

## Pull requests

A game's Luau and `site/pages.json` are not kept in git (since 2026-12-24): never add them.

Work on your thread's branch, with the tests your change touches passing. Push, open a pull request, subscribe to it, and merge it yourself at once: `python3 tools/land.py <number>`, from the branch. It stops if the pull request's own checks have already failed, merges main in with main's `tools/catch-up.py` (a conflict in a file the compiler writes is settled and every such file written again, which builds every program and runs it at every level), pushes and merges. Nothing waits in line. A pull request that changes how Rivet looks says so first, with the code before and after. After it lands, update the state file.

**Main is checked after each merge.** `land.py` waits for main's own checks on your merge (tests, release). When they fail, fix forward at once with a pull request merged the same way: main is red for every thread until then. That is the trade both labs make: Anthropic tests after merging at 30,000 merges a day, and OpenAI keeps merge gates few because "corrections are cheap, and waiting is expensive".

**Never merge by hand,** with GitHub's button or `gh api .../merge`: `land.py` writes the compiler's files again first, so main never holds an `.out` that its code doesn't write. `python3 tools/land.py <number> --later` puts a pull request in the queue `.github/workflows/land.yml` lands in batches, for a thread that can't wait for the merge.

**GitHub Actions is free only while the repository is public.** The checks (`tests`, and `release` on Windows, macOS and Linux) run on every pull request and merge, and the lander runs there too. If the repository is ever private again, make every workflow run by hand only (`on: workflow_dispatch`) in the same hour: as a private repository it used 90% of a month's minutes in a day, macOS counting ten times. Then `tools/check.sh` is the check before `land.py`, and `tools/release-build.sh` builds the zips for all three systems in a container.

Main moves every few minutes. Don't chase it:

- **A conflict in a file the compiler writes is `land.py`'s.** Never catch up by hand for one: GitHub showing a conflict in an `.out` or `.luau` changes nothing, and the checks test a conflicting branch alone.
- **A conflict in a file a person writes stops `land.py`.** It lists the files: fix each, `git add` it, run `python3 tools/catch-up.py` to finish the merge, push, and `python3 tools/land.py <number>` again.
- **Write so others don't conflict with you:** a decision is a new file in decisions/; a list in a README or table gains its line in order, not always at the end; never rewrite a line you don't need to change.
