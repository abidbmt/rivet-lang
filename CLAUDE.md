# How Rivet is built

Rivet is a language made for Roblox games that compiles to Luau. It is private, and nothing in it is stable until the owner says it goes public. Read [plan.md](plan.md) (the goal, the sheet every choice is judged on, the order) and [lessons.md](lessons.md) before your first change.

## The method

1. **The goal is games the owner would call excellent.** All work moves toward it, in plan.md's order. One game is worked on until it is excellent, and only the owner calls a game done.
2. **Claude makes the choices and tells the owner what changes.** Judge each one on the sheet (plan.md, "The sheet"), as a whole, on the same game code. What changes how the owner's game code looks, or how a game feels, they see early: code before and after, or something to play, with the reason in one line. Their feedback can change it at any time. No branches per option, pick notes, reviews or look-backs.
3. **A choice is written down only when there were really two ways and later work must follow the one taken:** a file of its own in [decisions/](decisions/README.md), with the code before and after and the reason in at most three lines. When it is replaced, the old text goes. Try both ways only when truly unsure, on the same code, in an afternoon.
4. **[language.md](language.md) holds every form of Rivet as short code.** Any change to how Rivet code looks changes it in the same pull request, adds a file to [docs/changed/](docs/changed/README.md) with the code before and after, keeps the old form as an error whose fix writes the new one (`Diagnostic::old_form`), and rewrites the games and tests with `rivet fix`. Nothing changes Rivet's look without showing up there.
5. **Every game is checked on real Roblox** through Open Cloud, besides the tests off Roblox. Speed is measured once per game (the 50,000-enemy step against careful hand-written Luau, and for a large game played by many, a full server's step and the bytes each player gets), not per choice.
6. **Work never waits for the owner,** except for a step that can't be undone. Threads run side by side whenever their files don't overlap, and only one at a time changes the language or the compiler's core. Each ends with a pull request that the thread merges itself with `python3 tools/land.py <number>`, once its checks pass. The checks run on main right after; when they fail, the thread fixes forward at once.
7. **Every thread whose work lands keeps the state file true**, `/mnt/project-files/rivet/state.md`: change the lines your work made wrong, and add no history, which git keeps. It stays under 300 lines, and its code compiles. Read it again just before writing, since other threads write it too. When plan.md changes, copy it to `/mnt/project-files/rivet/plan.md`.
8. **The owner hears** when there is something worth playing, and at most one short note a day otherwise: what they can play, code changes they would notice (before and after), anything to overrule, and any step running longer than expected. Questions only when Claude cannot go on without them, in chat, with code; a document when there is much to read.
9. **When the owner pushes back, change it.** If the choice really was better, show why once, with both versions of the same code, then do what they say.
10. **Facts come from sources, never memory or reputation.** Luau and Roblox facts come from [platform/](platform/README.md) or the live source, with version and date. Speed claims come from our own benchmarks. A library that answers a pain is read beside every rival in the collection, never one per pain.

A new rule has to earn its place here.

## Where things are

Each folder's own `CLAUDE.md` or `README.md` says what is in it and how to work there.

| Path | What it holds |
|---|---|
| [games.md](games.md) | The games Rivet is for: the owner's list, and what each needs. |
| [plan.md](plan.md) | The goal, the sheet, the order. Only the owner changes the sheet. |
| [pains.md](pains.md) | Luau's pains, which Rivet has to answer. |
| [language.md](language.md) | Every form of Rivet. |
| [docs/](docs/README.md) | Rivet's documentation, every sample checked. A change to a form or a message changes the pages that show it, in the same pull request. |
| [docs/style.md](docs/style.md) | Writing Rivet well: for each job a game does, the form to write and the Luau habit it replaces. |
| [decisions/](decisions/README.md) | The choices later work follows, a file each, named by when it was written: `decisions/2026-12-15-0421-one-file-per-decision.md`. [decisions.md](decisions.md) holds those to 2026-12-15 and takes no more. |
| [compiler/](compiler/README.md) | The compiler, the `rivet` command and the language server. [compiler/CLAUDE.md](compiler/CLAUDE.md) holds every command. |
| [framework/](framework/README.md) | Rivet's own framework, written in Rivet and built into the compiler: `use rivet.note.{tell}`, `use rivet.round.{count_down}`. |
| [tests/](tests/CLAUDE.md), [ports/](ports/README.md) | The case tests, the checks on real Roblox, and real Luau written again in Rivet. |
| [examples/](examples/CLAUDE.md) | The games, and programs that build into places. |
| `kits/` | Shapes, pictures and materials that several games wear, each a package: `rivet add examples/road ../../kits/valley as valley_kit`. |
| [editors/](editors/CLAUDE.md), `starters/` | VS Code's and Neovim's extensions, and what `rivet new` starts a game from. |
| [site/](site/README.md) | The owner's pages. A new large game adds its `site/games/` page, and a small one shows by itself; a change to language.md is mirrored. |
| [bench/](bench/CLAUDE.md), [tools/](tools/CLAUDE.md) | The speed checks, and the scripts. |
| [platform/](platform/README.md) | What Luau, Roblox and the community's tools are today, the daily watch's log, and its steps ([watch.md](platform/watch.md)). |

Older evidence, the collection's studies among it, is in [the repository as it was before the overhaul](https://github.com/abidbmt/rivet-lang/tree/afc07e2e24).

## Day to day

```sh
eval "$(sh tools/build-luau.sh)"      # Luau for the tests, once a session
cd compiler
cargo fmt && cargo clippy --all-targets -- -D warnings
cargo test                            # RIVET_CASES=name runs some cases; RIVET_ACCEPT=1 writes the expected files again
cargo run -- test ../examples/beacons # a game's tests; --roblox runs them on a real server
python3 ../tools/luau-diff.py beacons # what this checkout does to a program's Luau, against main
python3 ../tools/land.py 217          # merge pull request 217 once its checks pass
```

- **The hard limits are tests where they can be.** Every case runs at every optimization level and must print the same (hard limit 1).
- **Expected files** change only on purpose: `RIVET_ACCEPT=1 cargo test`, then read the diff. After a merge that conflicts in them they are written again, not merged.
- **Real Roblox** needs the Open Cloud key, which the cloud environment adds to every request to apis.roblox.com (a network secret; `$ROBLOX_API_KEY` works too), and the test place in `tools/roblox-test-place.json`. A run puts Rivet's scripts into the test place as it is, for that run only: nothing is uploaded or saved, and the owner's settings there stay.
- **`rivet publish` and `rivet errors`** are checked on "Rivet publish check" (place 126266032320624, in the test game), never on the owner's test place. They send requests through the system's `curl`.
- **A place for the owner** is built into the template, so their settings stay. Download it fresh before each game.
- **Stand-ins**, when a community tool does a job Rivet doesn't yet, say STAND-IN and never shape Rivet: nobody writes their files by hand. None is left: Rivet writes its own place files.
- **Rivet is written as [docs/style.md](docs/style.md) says,** in games, ports, tests and docs: when Rivet has a form for a job, that form, not the Luau way written in Rivet. A new form adds its line there.
- **A trap of Roblox is told once, for every game:** who finds one adds it to [docs/guides/traps.md](docs/guides/traps.md) in the same pull request, with a check that `tools/traps.py` can ask, or makes the build say it.
- **Game files hold game code.** Notes go in decisions/ or a folder's README, not at the top of a game.
- **Only licensed code is ported or copied.** Code without a license is only counted.
- **Write plainly:** the answer first, short sentences, code instead of description.
- **Code shown to the owner is laid out as `rivet fmt` lays out Rivet,** in reports, pull requests, state.md and docs alike: a blank line between parts, one idea per line (an Instance with many properties takes one a line), and the code before and after in separate blocks. The Luau Rivet writes is spaced the same way.

## Pull requests

Work on your thread's branch, with the tests your change touches passing. Push, open a pull request, subscribe to it, and merge it yourself: `python3 tools/land.py <number>` waits for its checks, under three minutes, and merges. A pull request that changes how Rivet looks says so first, with the code before and after. After it lands, update the state file.

**Main is checked at its newest merge,** and at the first of each ten minutes. `land.py` waits for main's own checks on your merge, or says that a newer one's speak for it. When they fail for you, see to it at once, also when another's merge did it: main is red for every thread until then. Fix forward with a pull request merged the same way.

**The owner's page is published by the thread whose merge changed it.** After a merge that touches docs/, language.md, site/ or a small game, run `python3 site/page.py publish` and make the calls it prints ([site/README.md](site/README.md)).

**A conflict with main is yours to settle:** `git fetch origin main && git merge origin/main`. Never merge an expected file by hand (`.out`, `.err`, `.warn`, `.tests`, a case's `.luau`): take either side, run `RIVET_ACCEPT=1 cargo test`, and read the diff. A branch behind main without a conflict needs nothing: its checks run merged with main.

**The Luau Rivet writes is not kept in git:** never add a game's `main.luau` or `site/pages.json`.

**What runs when:** `tests` on every pull request and merge; on main alone each game's tests whole and at each level of the compiler (a pull request plays an untouched game's for five seconds each), while a pull request of games or pages skips the parts that never read it (`tools/needed.sh`); `grammar` when the grammar or the parser changes, and once a day; `release`, on Windows, macOS and Linux, once a day when main changed; `broken` breaks one game on purpose each night and lists what its tests missed.

**GitHub Actions is free only while the repository is public.** If it is ever private again, make every workflow run by hand only (`on: workflow_dispatch`) in the same hour: as a private repository it used 90% of a month's minutes in a day, macOS counting ten times. Then `tools/check.sh` is the check, and `tools/release-build.sh` builds the zips for all three systems in a container.

**Write so others don't conflict with you:** a decision is a new file in decisions/, a change of form a new file in [docs/changed/](docs/changed/README.md). A guide, a file of framework/ and a folder of tests/ each say their own line at their top, and `python3 tools/lists.py docs/changed` (or `docs/guides`, `framework`, `tests`) prints the lists made from them: never add a line to a README for one. A list that is still kept by hand gains its line in order, not always at the end; never rewrite a line you don't need to change.
