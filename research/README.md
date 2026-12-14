# Research

Notes on rival answers to plan.md's 40 pains. Each says which pains a project answers and how, with every claim linked to its source at the version read. None of it is a decision about Rivet.

| File | What | Read at |
|---|---|---|
| [alloy.md](alloy.md) | Alloy, a language for Roblox that compiles to Luau | 0.2.1, 2026-12-13 |
| [flamework.md](flamework.md) | Flamework, a roblox-ts framework, and Alloy beside it | 1.3.2, 2026-12-13 |
| [census.md](census.md) | Every project in the collection sorted by the pain it answers (census.tsv, by hand), with lines, tests, licenses, upkeep and bug fixes from `scripts/census.py` | each at the commit cloned, 2026-12-14 |
| [cleanup-and-waits.md](cleanup-and-waits.md) | Every library in the collection that answers pains 17, 18 and 19: cleanup bags, Promises and Futures, waits for Instances; with speed on Roblox and reliability | each at the commit scanned, 2026-12-14 |
| [saving.md](saving.md) | Every data store library in the collection, and Roblox's guide, on pains 21 to 23: session locks, retries, shapes, values; with the requests each spends in one player's session, and reliability | each at the commit scanned, 2026-12-14 |
| [tooling.md](tooling.md) | Every tool in the collection on pains 35, 30 and 33: 59 build, sync, test, kit, format, deploy and editor tools; place builds and formatting timed on the same files, with what each made checked, and reliability | each at the commit read, 2026-12-14 |
| [editors-packages-runtimes.md](editors-packages-runtimes.md) | Every tool in the collection on pains 31, 32 and 34: 11 runtimes, 3 language servers and 5 editor plugins, 2 grammars, 6 package managers; runtimes timed on Luau's benchmark programs, every Rivet game run in r-engine, place files read and written back, language servers, grammars and installs measured, and reliability | each at the commit read, 2026-12-14 |
| [types-and-checks.md](types-and-checks.md) | Every library in the collection on pains 1, 2, 3, 10 and 11: 15 runtime type checkers on the same remote payload with nine wrong copies, and 9 helpers for missing values, timed on Roblox; Luau's two solvers compared on 2,240 files; type-level libraries on both solvers; and reliability | each at the commit or npm version read, 2026-12-14 |
| [testing.md](testing.md) | Every project in the collection on pain 28: 14 test frameworks on the same six tests, off Roblox and on it, with Jest Roblox on Lute, runtest on Lune and `rivet test`; the stand-ins for data stores checked against Roblox's documented limits on Roblox; coverage, hot reloading, story viewers and the rest read | each at the commit or version named, 2026-12-14 |
| [screens.md](screens.md) | Every library in the collection on pain 40: 46 UI, state and builder libraries timed on the same three jobs on Roblox, with reliability, and the other 162 projects under the pain with why each was not run | each at the commit or npm version read, 2026-12-14 |
| [packing.md](packing.md) | Every library in the collection on pain 13: 53 IDL compilers, networking and schema libraries, bit buffers and the rest, by design; 13 serializers timed beside two by hand, packing game 7's round and board on Roblox, the round and board weighed as Roblox sends them, and reliability | each at the commit or npm version read, 2026-12-14 |
| [remotes.md](remotes.md) | Every project in the collection on pains 11, 12 and 16 but the type checkers: 18 rate limiters on the same calls, off Roblox and timed on Roblox; how each of 104 projects names a remote, what a wrong name does, what it checks of what a client sends; anti-exploit tools; reliability | each at the commit or npm version read, 2026-12-14 |
| [frameworks.md](frameworks.md) | Every project in the collection on pains 24 and 25: 30 frameworks that start a game's modules, each started as its README starts one, on the same modules and five traces (order, a failing init, a waiting init, a cycle, 200 modules timed), off Roblox and on Roblox, beside the same traces in Rivet; the other 17 read; reliability | each at the commit or npm version read, 2026-12-14 |
| [cases-errors-threads-classes.md](cases-errors-threads-classes.md) | Every library in the collection on pains 4, 8, 20 and 5: 6 case and pattern libraries, 7 Result libraries, 7 loggers, 7 thread starters and Promises, 3 class libraries; each on the same job as its rivals, off Roblox and timed on Roblox, beside the job by hand and in Rivet, with what each checker says of the same mistakes; reliability | each at the commit or npm version read, 2026-12-14 |
| [fast-code.md](fast-code.md) | Every project in the collection on pains 36, 38 and 39: the swarm's 13 ECS libraries from bench/targets with lines of game code; 7 schedulers and 8 hook libraries on 20 systems a frame, with a system that stops; 8 pools on tables and on Parts; 5 profilers on 20 measured systems; all timed on Roblox beside the same by hand and in Rivet; the 8 parallel libraries and the rest read, with why; reliability | each at the commit or npm version read, 2026-12-14 |
| [tables.md](tables.md) | Every library in the collection on pain 6: 29 list, queue, heap, set and immutable-state libraries, each on the same job as its rivals (a scoreboard, a queue, a heap, a set, 1,000 changes to a state), timed on Roblox beside the job by hand and in Rivet; what each does with a hole; the other 5 read; reliability | each at the commit or npm version read, 2026-12-14 |
| [reproducing.md](reproducing.md) | Every project in the collection on pain 29: DebugRandom timed on Roblox and its saved states checked after each kind of draw; input-capturer, which does not load as published, run off Roblox with its serializer swapped, and its replay; scrim read beside `rivet test --roblox`; Rivet's ring of the last calls a server heard; reliability | each at the commit or npm version read, 2026-12-14 |
| [attributes-and-tags.md](attributes-and-tags.md) | Every project in the collection on pain 26: 14 attribute libraries reading the same 1,000 parts, 15 binders binding 1,000 parts by a tag, 5 children checkers on 1,000 models, all timed on Roblox beside the same by hand and in Rivet, with probes for a wrong value, a misspelt name and where a tag binds; the other 2 read; reliability | each at the commit or npm version read, 2026-12-14 |
| [renaming.md](renaming.md) | Every tool in the collection on pain 27: 3 language servers with luau-lsp as the bar, Alloy, TypeScript as roblox-ts code is edited, RePath and Luix, on the same game in Luau, Alloy, roblox-ts and Rivet: a field, a function and a saved field renamed, a module moved, each checked after; Loom and luau-lsp-roblox read; reliability | each at the commit or version read, 2026-12-14 |
| [server-and-client.md](server-and-client.md) | Every tool in the collection on pains 14 and 15: one shop in Luau by hand, rogen, Knit, roblox-ts, Flamework, ProviderService, Alloy and Rivet, with four wrong-side mistakes in each and what each check says; a real server's `Players.LocalPlayer`; where shared code goes and what it costs; Loom and 27 frameworks read; reliability | each at the commit or npm version read, 2026-12-14 |
| [real-code.md](real-code.md) | Rivet's syntax on six files from six collected projects (research way 5): what read better, what had no form, and what Rivet's checker said | each at the commit counted, 2026-12-14 |

The older Alloy notes, read at 0.1.9 and sorted by Rivet area, are in [carried/research/alloy.md](../carried/research/alloy.md).

[bench/](bench/README.md) times the libraries of each note on the same work, on real Roblox and off it. `scripts/reliability.py` prints a reliability table for any projects in the census, or for one folder of a larger repository; `--any-language` counts a tool in the language it is written in.

[pains/](pains/README.md) ranks plan.md's 40 pains by how much code each takes and how many bug fixes each caused in the 1,046 collected projects, per kind of project (2026-12-14). Its counting scripts and their output are beside it.

[forms/](forms/README.md) counts the forms real code is written in, in the same projects, per 1,000 lines of each kind of project, beside Rivet's spelling of each (research way 3, 2026-12-14).

## Checking the links

```sh
research/scripts/fetch.sh /tmp/rival-src
research/scripts/check_links.py --src /tmp/rival-src research/alloy.md research/flamework.md
```

`fetch.sh` clones each source at the tag or commit the notes read, and builds nothing. `check_links.py` checks that every linked file exists at its ref and every linked line is in it; `--show` prints the first line each link lands on. `alloy_book.py` pulls Alloy's book out of `table.rs` and compares two versions of it.
