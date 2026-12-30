# Rivet

A toolkit for making Roblox games: a language that compiles to Luau, the parts that games share, and tools. It will be called Anvil. It is made for its owner, and nothing in it is stable until they say that others may build on it.

**All rights reserved** ([LICENSE](LICENSE)): anybody may read it here, and nobody may use it elsewhere without the owner's word. What others made keeps its own license, which stands beside it.

**To work on it, read [CLAUDE.md](CLAUDE.md) first.** The rest is found [below](#where-the-rest-is-found).

| Path | What it holds |
|---|---|
| [games.md](games.md) | The games Rivet is for: the owner's list, and what each needs. |
| [plan.md](plan.md) | The goal, the stages, and the sheet every choice is judged on. Only the owner changes the sheet. |
| [pains.md](pains.md) | Luau's pains, which Rivet has to answer. |
| [language.md](language.md) | Every form of Rivet, with its exact rules. |
| [docs/](docs/README.md) | Rivet's documentation, every sample checked. |
| [docs/style.md](docs/style.md) | Writing Rivet well: for each job a game does, the form to write and the Luau habit it replaces. |
| [decisions/](decisions/README.md) | The choices later work follows, a file each, named by when it was written. [decisions.md](decisions.md) holds those to 2026-12-15 and takes no more. |
| [compiler/](compiler/README.md) | The compiler, the `rivet` command and the language server. [compiler/commands.md](compiler/commands.md) holds every command. |
| [framework/](framework/README.md) | Rivet's own framework, written in Rivet and built into the compiler: `use rivet.note.{tell}`, `use rivet.round.{count_down}`. |
| [tests/](tests/CLAUDE.md), [ports/](ports/README.md) | The case tests, the checks on real Roblox, and real Luau written again in Rivet. |
| [examples/](examples/README.md) | The games, and programs that build into places. |
| `kits/` | Shapes, pictures and materials that several games wear, each a package: `rivet add examples/road ../../kits/valley as valley_kit`. |
| [editors/](editors/CLAUDE.md), `starters/` | VS Code's and Neovim's extensions, and what `rivet new` starts a game from. |
| [site/](site/README.md) | The owner's pages. |
| [bench/](bench/CLAUDE.md), [tools/](tools/CLAUDE.md) | The speed checks, and the scripts. |
| [platform/](platform/README.md) | What Luau, Roblox and the community's tools are today, the daily watch's log, and its steps ([watch.md](platform/watch.md)). |

Older evidence, the collection's studies among it, is in [the repository as it was before the overhaul](https://github.com/abidbmt/rivet-lang/tree/afc07e2e24).

## Where the rest is found

`rivet` is `compiler/target/release/rivet`, after `cd compiler && cargo build --release`. Its tests need Luau, once in each shell: `eval "$(sh tools/build-luau.sh)"`. A machine that has built nothing yet needs [two things first](tools/CLAUDE.md#a-fresh-machine).

| You need | How to find it |
|---|---|
| How Rivet reads, before your first line of it | [Rivet in one read](docs/in-one-read.md) |
| The form for a job | `grep -n '^## ' docs/style.md`, then its part: `sed -n '/^## Screens/,/^## Text/p' docs/style.md` |
| What a form does exactly | `grep -n 'per_second' language.md`: a sentence on each line, its code below |
| What the framework has | `rivet doc rivet`, a line for each part, then `rivet doc rivet.crowd` |
| A name of Roblox's | `rivet doc Part.Touched` says its type, what may be `nil`, and what waits |
| Why something looks or behaves wrong on Roblox | [What Roblox doesn't tell you](docs/guides/traps.md) |
| What Rivet can't do | [docs/not-yet.md](docs/not-yet.md), each with what to write instead |
| A fact about Luau or Roblox | `grep -rn 'StreamingEnabled' platform/ docs/guides/`, then Roblox's own pages: `https://create.roblox.com/docs/api/search?q=...` |
| What an error means | `rivet explain flow` |
| A command | `grep -n 'coverage' docs/reference/commands.md compiler/commands.md tools/CLAUDE.md` |
| Why something is as it is | `grep -rln 'synced' decisions decisions.md` |
| How fast something is, and what isn't proven | [bench/held.md](bench/held.md), [bench/CLAUDE.md](bench/CLAUDE.md) |
| What a choice is judged on | [plan.md](plan.md), "The sheet" |
| What a folder holds | its `README.md` |
