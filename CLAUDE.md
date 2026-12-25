# How Rivet is built

Rivet is a language made for Roblox games that compiles to Luau. All work moves toward games the owner would call excellent, in the order of [plan.md](plan.md), and only the owner calls a game done. Nothing in Rivet is stable until they say it goes public. Anyone can read this repository, so nothing private goes into it.

**Read this page, the page of your kind of work, and your task. Search for the rest when you need it.** One command prints 30,000 characters at most and cuts off the rest, so read one text at a time.

| Your work | Its page |
|---|---|
| A game: its rules, its feel, its screens, its tests | [examples/CLAUDE.md](examples/CLAUDE.md) |
| What a game looks like | [examples/looks.md](examples/looks.md) |
| What a game sounds like | [examples/sound.md](examples/sound.md) |
| What games share, `rivet.sound` and its like | [framework/CLAUDE.md](framework/CLAUDE.md) |
| The compiler, the `rivet` command, the editor, how Rivet looks | [compiler/CLAUDE.md](compiler/CLAUDE.md) |
| The docs and the owner's page | [docs/CLAUDE.md](docs/CLAUDE.md), [site/README.md](site/README.md) |
| Speed, scripts, GitHub's checks | [bench/CLAUDE.md](bench/CLAUDE.md), [tools/CLAUDE.md](tools/CLAUDE.md) |

## Where the rest is found

| You need | How to find it |
|---|---|
| The form for a job | `grep -n '^## ' docs/style.md`, then its part: `sed -n '/^## Screens/,/^## Text/p' docs/style.md` |
| What a form does exactly | `grep -n 'per_second' language.md`: a sentence on each line, its code below |
| What the framework has | `rivet doc rivet`, a line for each part, then `rivet doc rivet.crowd` |
| A name of Roblox's | `rivet doc Part.Touched` says its type, what may be `nil`, and what waits |
| Why something looks or behaves wrong on Roblox | [What Roblox doesn't tell you](docs/guides/traps.md) |
| What Rivet can't do | [docs/not-yet.md](docs/not-yet.md), each with what to write instead |
| A fact about Luau or Roblox | `grep -rn 'StreamingEnabled' platform/ docs/guides/`, then Roblox's own pages: `https://create.roblox.com/docs/api/search?q=...` |
| What an error means | `rivet explain flow` |
| A command | `grep -n 'coverage' docs/reference/commands.md compiler/commands.md tools/CLAUDE.md` |
| Why something is as it is | `grep -rln 'synced' decisions decisions.md`, then [lessons.md](lessons.md) |
| What a choice is judged on | [plan.md](plan.md), "The sheet" |
| What a folder holds | its `README.md`; the folders are in [README.md](README.md) |
| Who works on it now, and what waits | `grep -n 'crypt' /mnt/project-files/rivet/state.md` |

`rivet` is `compiler/target/release/rivet`, after `cd compiler && cargo build --release`. Its tests need Luau, once in each shell: `eval "$(sh tools/build-luau.sh)"`.

## For every change

- **Claude makes the choices,** and work never waits for the owner, except for a step that can't be undone. A choice is judged as a whole, on the same game code. What changes how the owner's code looks, or how a game feels, they see early: before and after, with the reason in one line. When they push back, change it. If the choice really was better, show why once, with both versions, then do what they say.
- **A choice is written down** only when there were really two ways and later work must follow the one taken: a file in [decisions/](decisions/README.md).
- **Facts come from sources,** never from memory or reputation, with version and date. What comes from outside is a hint until it was tried here. A rule of thumb was made for somebody: ask for whom before you follow it. A limit for phones is no measure of a detailed game. A result says how it was checked, and what wasn't checked is called a guess. Speed claims come from our own benchmarks.
- **A trap of Roblox is told once, for every game:** who finds one adds it to [docs/guides/traps.md](docs/guides/traps.md) in the same pull request, with a check that `tools/traps.py` can ask, or makes the build say it.
- **Only licensed work is used:** code, shapes, sounds, and the numbers and tables in them. Code without a license is only counted.
- **Write plainly:** the answer first, short sentences, code instead of description. Code shown to the owner is laid out as `rivet fmt` does, before and after in separate blocks.
- **One thread at a time holds the compiler's core** and changes the language. The state file names it.
- A new rule has to earn its place here.

## Landing it

1. Work on your thread's branch until the tests your change touches pass. After a failure, run only what failed.
2. Push, open a pull request, subscribe to it, and merge it yourself: `python3 tools/land.py 217` waits for its checks, merges, and waits for main's checks on it. Never skip a check to get green.
3. **When main is red, see to it at once,** also when another's merge did it, and fix forward with a pull request.
4. **A conflict with main is yours:** `git fetch origin main && git merge origin/main`. Never merge an expected file by hand (`.out`, `.err`, `.warn`, `.tests`, a case's `.luau`): take either side, run `RIVET_ACCEPT=1 cargo test`, and read the diff. A branch that is only behind needs nothing.
5. After a merge that touches docs/, language.md, site/ or a small game, run `python3 site/page.py publish` and make the calls it prints.
6. **Keep the state file true,** `/mnt/project-files/rivet/state.md`: change the lines your work made wrong and add no history. Read it again just before you write. It stays under 300 lines, and its code compiles. When plan.md changes, copy it to `/mnt/project-files/rivet/plan.md`.

**Write so that others don't conflict with you.** A decision, a change of form, a guide, a framework file and a folder of tests are each a file of their own that says its own line at its top, so no README's list gains one: `python3 tools/lists.py docs/changed` prints it. Never add a game's `main.luau` or `site/pages.json`.
