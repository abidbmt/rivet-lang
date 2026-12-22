# What Anvil is missing as a product

The pains (research/pains) ask what hurts in Luau. This asks the other question: what every language and its tools ship that Anvil doesn't, and which of those Roblox developers need most. Measured as the pains were, never guessed. Read 2026-12-15, on main at PR 117.

## The answer

**Checked again 2026-12-15, on main at PR 205, after plan steps 15 to 21 were built:** of the 33 product items, 31 are built, one has a written reason why not (P23, roblox-ts packages from npm, PR 165), and one is part built: P27, products are made through Open Cloud (PR 141), but game passes and badges are not, since no game sells or gives one yet and the Open Cloud key can't reach passes. All 16 language features are built. [ranking.md](ranking.md) has each with the pull request that built it. What follows is the first reading, at PR 117.

Anvil answers the pains, but around the language it ships less than any of ten reference toolchains. The owner had to ask for `anvil setup`, `anvil new` and `anvil update`; every toolchain read ships all three. [ranking.md](ranking.md) has the full order. These come first:

**Getting, starting and shipping a game**, out of 33 items:

| Rank | Item | Anvil today |
|---|---|---|
| 1 | Studio plugins written in Anvil | missing; 74 of the 1,046 collected projects are plugins |
| 2 | Anvil on macOS and Linux | Windows only; 695 likes on Studio-on-Mac topics |
| 3 | What is built in Studio saved back to the project | missing; 9 projects built to do it |
| 4 | `anvil new` with several starting points (the owner asked) | one game |
| 5 | Doc comments shown on hover, and `anvil doc` | missing |
| 6 | Open Studio on the game and play it from `anvil` | missing |
| 7 | Images and sounds uploaded from files, their ids written into code | missing |
| 8 | A guide that teaches Anvil from the start | running in "Write Anvil's documentation" |
| 9 | Editors beyond VS Code, and Anvil coloured on GitHub | missing |
| 10 | Quick fixes, signature help, inlay hints, an outline | part |

The owner's three come first in the plan whatever their rank: `anvil update` is being built, `anvil setup` is built but Anvil itself still comes as a zip downloaded by hand, and `anvil new` writes one game.

**The language**, out of 16 features, 2 of them built:

| Rank | Feature | Anvil today |
|---|---|---|
| 1 | Type aliases | planned; 14.5 per 1,000 lines of Roblox code, in 84% of projects |
| 2 | Print or interpolate any value: a list, a map, a struct | `print` takes a number, a string or a bool |
| 3 | `find`, `contains`, `map`, `filter`, `pop` on a list | part; our games write 19 find loops by hand |
| 4 | Bounds on generic types, `T: Priced` | planned |
| 5 | `assert` | missing; 4.9 per 1,000 lines of Roblox code |
| 6 | Methods on enums | planned; our games write 77 free functions that take an enum and match on it |
| 7 | Break or continue an outer loop by its label | missing |

Found on the way, and cheap: language.md lists four forms as Planned that the compiler already runs (`"""` strings, `|x: int| x * 2`, `|text: string| -> string { ... }`, `let j: fn(int) -> bool = ...`). Luau's library is typed too strictly: `table.find(list, x)` is refused ("takes 3 values, and is given 2"), as is `table.remove(list)`, and `string.split` gives `any`.

## What was counted

**33 product items** in eight areas: get and keep Anvil, start a game, learn Anvil, the editor, run and test, move to Anvil, packages and projects, ship and run live. Each is in [items.py](items.py) with what Anvil has of it today, checked on the repository and the compiler.

**16 language features** in [language.py](language.py): the forms the eight languages below have that Anvil lacks or only plans, from their references. Anvil's column is a short program for each, run through `anvil run` on main; the error it gave is quoted.

**Ten reference toolchains** for the product: Rust (rustup, cargo, rustc, rust-analyzer), Go, Gleam, Zig, TypeScript (tsc, tsserver, npm), Deno, Dart, roblox-ts, what Roblox and the Luau team ship (Studio, luau, luau-analyze, Lute), and the community kit Anvil replaces (Rojo, Wally, pesde, Rokit, Aftman, Lune, Selene, StyLua, luau-lsp, Moonwave, Tarmac, Asphalt, Mantle). **Eight languages** for the language: Rust, Go, Gleam, Zig, TypeScript, Swift, Kotlin and Luau. Each was read from its own docs; [sources.md](sources.md) has every page, version and date.

## How each number is made

Each measure gives every item a place, as a fraction: 1 is first, 0 is last, and items that tie share the mean of their places. An item's score is the mean of its places; the order is by score. This is how research/pains/rank.py scores a pain. Items Anvil has built are listed but not ranked.

**Product items, three measures:**

- **Standard:** the share of the reference toolchains that ship it, a full ✓ 1 and a part ½. An item only Roblox has (plugins, assets, saved data) is asked of the three Roblox columns alone.
- **Built:** how many of the 1,046 collected projects (research/pains/kinds.tsv) were made to do it. [match.py](match.py) finds candidates by a pattern over each project's name and README, and each was read by hand; [verdicts.py](verdicts.py) lists the ones kept. Studio plugins are counted from kinds.tsv's plugin column.
- **Asked:** the likes on DevForum top topics (research/pains/new/devforum.tsv, 3,395 topics in four categories) that ask for it. match.py finds candidates by title, and each was read; verdicts.py lists the ones kept.

**Language features, three measures:**

- **Standard:** the share of the eight languages that have it.
- **Roblox:** the Luau that does the same job in the collected code, per 1,000 lines, from research/forms (716 projects, 2,680,613 lines): `table.find` and `table.remove` for list functions, `assert()`, `type` declarations, `...`, `table.move`, `string.split`. Where no Luau form does the job (Luau has no enums, labels or bounds) the measure is left out.
- **Ours:** the places our games and ports do by hand what the feature would do. [own.py](own.py) finds them in examples/ and ports/ (19,593 lines; tests/cases are left out, since they test forms on purpose), and each was read: 19 find loops, 77 functions that take an enum and match on it, 6 long types written twice, 5 generic functions handed a function where a bound would do, 2 sub-lists copied item by item, 1 struct taken apart field by field.

The owner's own asks are flagged in ranking.md and put first in the plan, whatever their rank.

## Precision

ranking.md lists, per item, how many topics and projects each pattern matched and how many were kept. Over all items, 188 DevForum topics matched and 106 were kept; 245 projects matched (plugins aside) and 86 were kept. Eight were kept though their own pattern missed them, found while reading another item's matches: DevForum topics 4777606 (P19), 684187 (P26) and 4828843 (P27), and the projects instar, ember, luumen, rodeo and argon's CLI.

Each language cell was read on the page sources.md names. Where a page was cut short before the answer, a second page of the same docs was read.

## Limits

- **Projects are judged by their name and 160 characters of README.** GitHub access in this environment reaches only this repository, so no project was cloned again; a project that does an item without saying so early in its README is missed. This makes "built" low for everyone, not unfair to one item.
- **Bug fixes were matched and dropped.** match.py also matched the 5,623 fixes no pain matched (out/fixes.tsv). Read, they were fixes inside the tools that do the job, such as an installer's own bug, not developers missing it, so they measure nothing here.
- **DevForum is the top topics by likes, by title only.** Items no Roblox tool offers, such as error codes or `--version`, are never asked for there; "asked" is 0 for them, and "standard" carries them.
- **A feature with one measure is placed by it alone,** as a pain with no code detector is. Printing any value has only "standard", since no Luau form tells printing a table from printing a number.
- **roblox-ts packages from npm** (P23) is not counted for "built": the 33 `@rbxts` typings packages in the collection are typings for Luau code, which Anvil already reads.

## Running it

```sh
python3 -I research/product/match.py   # out/devforum.tsv, out/projects.tsv, out/fixes.tsv
python3 -I research/product/own.py     # out/own.tsv
python3 -I research/product/rank.py    # ranking.md, out/ranking.json
```
