# Rivet

A language made for Roblox games that compiles to Luau. Private, and nothing in it is stable until the owner says it goes public.

**To work on it, read [CLAUDE.md](CLAUDE.md) first.** It names the one page for each kind of work and how to find the rest.

| Path | What it holds |
|---|---|
| [games.md](games.md) | The games Rivet is for: the owner's list, and what each needs. |
| [plan.md](plan.md) | The goal, the sheet every choice is judged on, the order. Only the owner changes the sheet. |
| [pains.md](pains.md) | Luau's pains, which Rivet has to answer. |
| [lessons.md](lessons.md) | What went wrong in the two earlier attempts, and facts that cost time. |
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
