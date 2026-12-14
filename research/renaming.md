# Renaming and moving code: every tool in the collection for pain 27

Read on 2026-12-14. Pain 27: "Changing a big codebase is risky: renaming a field means finding every use by hand." The census ([census.md](census.md)) puts one project under pain 27: RePath, a VS Code extension that rewrites `require` paths when a module moves. Its rivals are every tool in the collection that renames or moves code: the language servers instar and lunaut, with luau-lsp 1.71.0 beside them as the bar ([editors-packages-runtimes.md](editors-packages-runtimes.md)); Alloy's server; Luix, a VS Code helper; and roblox-ts, whose users rename through TypeScript's own server. All 8 ran on the same game, written in Luau, Alloy, roblox-ts and Rivet, beside `rivet lsp`. Loom and luau-lsp-roblox were read; [the rest](#the-rest-read-and-not-run) says why. In the ranking pain 27 is 28th of 40: renames are 0.3% of games' bug fixes, and 0.2% of libraries' and roblox-ts projects' ([ranking.md](pains/ranking.md)).

The answer first:

- **A field: Rivet, Alloy and TypeScript rename all 8 uses. The Luau servers miss the tables that build an enemy, and the game stops checking.** Luau's enemy after luau-lsp or instar renames `health` to `hp`:

  ```luau
  export type Enemy = {
  	hp: number,
  	speed: number,
  	model: Model,
  }

  function Enemy.new(model: Model): Enemy
  	return { health = 100, speed = 16, model = model }   -- left as it was
  end
  ```
  ```
  TypeError: Table type '{ health: number, model: Model, speed: number }' not compatible with type 'Enemy' because the former is missing field 'hp'
  ```
  lunaut refuses at the declaration ("nothing to rename here"). From a use it renames 4 of 8, and leaves 5 errors. In Rivet a struct is built by its name, `Enemy(health: 100, ...)`, so the rename finds it.
- **A function: every tool renames every call. Alloy also renames another struct's field with the same name, and the game stops checking.** Alloy's tower after `damage` is renamed `hurt`:

  ```
  export struct Tower
    health: number
    hurt: number                                       -- the tower's own field
    part: BasePart
  end

  export function new_tower(part: BasePart) -> Tower
    return new Tower { health = 500, hurt = 10, part = part }
  end

  export function fire(tower: Tower, target: Enemy)
    if tower.health > 0 then
      hurt(target, tower.damage)                       -- left, so it fails
    end
  end
  ```
  ```
  StructError: `Tower` has no field `damage`; its fields are `health`, `hurt` and `part`
  ```
- **A saved field: only Rivet keeps the saves written before.** It adds `@was(coins)`:

  ```rivet
  pub saved struct Profile {
      @was(coins)
      gold: int = 0
      level: int = 1
  }
  ```
  TypeScript renames all 3 uses and checks clean, but a save written before has `coins` and no `gold`, so `profile.gold += amount` adds to nil. The Luau servers also miss the default table, `saved or { coins = 0, level = 1 }`. Alloy renames both uses and checks clean, but a save without the new key loads the field's default: every player's coins become 0, without a word. Alloy has `@alias("coins")` for this; its rename does not add it.
- **Moving a module: Alloy and TypeScript rewrite every import. Rivet rewrites none, and its build names only the first of 5 broken `use`s.** TypeScript changes 4 imports in 42 ms. Alloy, told after the move, asks "Update 4 import path(s) for the moved file(s)?" and changes 4 in 12 ms. RePath changes 3 of 4 `require`s and misses the tower's `require(script.Parent.Enemy)`. instar refuses: "Cannot generate an unambiguous instance import for the renamed source." luau-lsp and lunaut do nothing: 15 errors. Rivet:

  ```
  debug.rivet:1:5: error: no file `shared/enemy.rivet` in this project
    1 | use shared.enemy.{Enemy, alive, damage}
      |     ^^^^^^^^^^^^
  ```
- **Speed is no issue.** Every rename answers within 24 ms but Alloy's field renames, at 0.5 to 0.6 s. Rivet's take 2 ms.
- **Luix renames locals only.** On the field, the function and the saved field it says "Luix cannot prove this name's local binding. Rename it through the language server." It renamed the loop's `enemy` in `Waves.step`, 4 places.
- **Reliability: RePath has no tests and no commit since April.** Tests on renames and moves: Alloy 48, Loom 33, lunaut 7, Rivet 2, instar none. luau-lsp is not in the collection.

How it was measured. The game is an enemy, a tower, waves, a hud, a debug panel and a saved profile, written four times with the same names: in Luau as a Rojo project, in Alloy, in roblox-ts and in Rivet ([bench/rename/](bench/rename/)). Before any job all four check clean. Five jobs, each on a fresh copy, asked where an editor asks: rename the enemy's `health` to `hp` at its declaration (`field`) and at its use in the hud (`field@use`); rename the module function `damage` to `hurt` (`function`); rename the profile's `coins` to `gold` (`saved`); and move the enemy's module into `units/` (`move`). The tower has its own `health` and its own `damage`, a comment says "health", and the hud sets an attribute named `"health"`: those must stay. Each language server ran with no network, started fresh for each job and each of 3 runs, with only the asked file open; it was asked once its diagnostics for that file were in and it had been quiet for a second. A time is the median of the 3. A move asks `workspace/willRenameFiles` where the server offers it, and where it offers only `workspace/didRenameFiles`, moves the file and then tells it. TypeScript 5.5.3, which the published roblox-ts 3.0.0 pins on npm, was asked through tsserver's own protocol, as VS Code asks it. RePath and Luix are VS Code extensions: they ran through a STAND-IN for the VS Code calls they make, so RePath has no time. After each job the whole project was checked: luau-lsp `analyze` for Luau, `alloy flux` for Alloy, `tsc` for TypeScript, `rivet build` for Rivet. The driver is [bench/rename.py](bench/rename.py); the numbers are in [bench/rename.out](bench/rename.out).

## Renaming a field

The enemy's `health` to `hp`. 8 uses in each language: the declaration, the two places an enemy is built, `damage`, `alive`, the waves' check, the hud and the debug panel (in Luau `enemy["health"]`).

| Tool | ms, at the declaration / at a use | Renamed | Missed | After |
|---|---|---|---|---|
| luau-lsp 1.71.0 | 7 / 6 | 6 of 8 | the two tables that build an enemy | 2 errors |
| instar 0.2.8 | 3 / 3 | 6 of 8 | the same two | 2 errors |
| lunaut at `12c5c96` | refused / 4 | 4 of 8, from the use | the two tables, the type's own `health`, `enemy["health"]` | 5 errors |
| Alloy 0.3.0-rc.2 at `3e4db56` | 623 / 569 | 8 of 8 | none | clean |
| TypeScript 5.5.3 | 24 / 20 | 8 of 8 | none | clean |
| Luix 1.5.5 | refused | | | |
| Rivet | 2 / 2 | 8 of 8 | none | clean |

None renamed the tower's `health`, the comment or the attribute's name.

Why the Luau servers miss the tables. luau-lsp renames a field through Find All References ([Rename.cpp#L68-L76](https://github.com/JohnnyMorganz/luau-lsp/blob/af698a2473a0c79217164dc9608a607538aa0d62/src/operations/Rename.cpp#L68-L76)). A table literal counts only when its type is the same table as the one searched ([References.cpp#L242-L254](https://github.com/JohnnyMorganz/luau-lsp/blob/af698a2473a0c79217164dc9608a607538aa0d62/src/operations/References.cpp#L242-L254)): the same type, or one defined at the same place ([#L22-L30](https://github.com/JohnnyMorganz/luau-lsp/blob/af698a2473a0c79217164dc9608a607538aa0d62/src/operations/References.cpp#L22-L30)). A literal returned as an `Enemy` has a table type of its own. instar renames a property through the Luau analysis it vendors, and misses the same two. lunaut throws "nothing to rename here" when it finds no references ([References.cpp#L405-L408](https://github.com/TheExeDEV/lunaut/blob/12c5c962214fcf6be88540a666dc6d59bf855075/src/Lunaut/Features/References.cpp#L405-L408)), and finds none from a type's field.

## Renaming a function

The module function `damage` to `hurt`. In Luau 4 uses: the declaration and three calls through `Enemy.`. In Alloy, TypeScript and Rivet 7: the declaration, three imports and three calls.

| Tool | ms | Renamed | Also renamed | After |
|---|---|---|---|---|
| luau-lsp 1.71.0 | 6 | 4 of 4 | none | clean |
| instar 0.2.8 | 3 | 4 of 4 | none | clean |
| lunaut at `12c5c96` | 4 | 4 of 4 | none | clean |
| Alloy 0.3.0-rc.2 at `3e4db56` | 1 | 7 of 7 | the tower's field `damage`, in its declaration and in `new Tower { ... }` | 1 error |
| TypeScript 5.5.3 | 14 | 7 of 7 | none | clean |
| Luix 1.5.5 | refused | | | |
| Rivet | 2 | 7 of 7 | none | clean |

Why Alloy renames the field. A name a module exports is renamed by text in each file that imports it: every token that spells it, unless a `.` comes before it or it is a method call ([navigation.rs#L2724-L2727](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/lsp/proxy/navigation.rs#L2724-L2727), [#L3710-L3738](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/lsp/proxy/navigation.rs#L3710-L3738)). The field's declaration and the key in `new Tower { damage = 10 }` have no `.` before them; `tower.damage` does.

## Renaming a saved field

The profile's `coins` to `gold`. The profile is saved to a data store, so every save written before the rename holds `coins`.

| Tool | ms | Renamed | After | A save written before |
|---|---|---|---|---|
| luau-lsp 1.71.0 | 1 | 2 of 3: missed `saved or { coins = 0, level = 1 }` | 1 error | has no `gold` |
| instar 0.2.8 | 3 | 2 of 3, the same | 1 error | has no `gold` |
| lunaut at `12c5c96` | refused | | | |
| Alloy 0.3.0-rc.2 at `3e4db56` | 476 | 2 of 2 | clean | loads `gold` as 0, the default |
| TypeScript 5.5.3 | 11 | 3 of 3 | clean | has no `gold` |
| Luix 1.5.5 | refused | | | |
| Rivet | 2 | 2 of 2, and adds `@was(coins)` | clean | loads its `coins` as `gold` |

Alloy's `from_table` reads a key a save lacks as nil, and the constructor then writes the field's default ([structs.rs#L1986-L1988](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/desugar/structs.rs#L1986-L1988)). `@alias` names another key a save may hold the field under ([#L1957-L1960](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/desugar/structs.rs#L1957-L1960)), and `@rename` keeps the old key; the rename adds neither.

Rivet's rename adds `@was(old)` to a field of a saved struct or a tag struct ([server.rs#L618-L637](../compiler/src/editor/server.rs#L618-L637)). It refuses what would lose data a rename cannot carry ([#L557-L580](../compiler/src/editor/server.rs#L557-L580)); its messages, with names for example:

```
`Profile` names the data store every player's save is in: renamed, every save would be lost
`Rock` is the tag on Instances in the place too: renamed, those tagged in Studio would no longer be found
saves hold `Weapon`'s cases by name: renamed, a save holding this one would load the field's default
`gold` already loads from `@was(coins)`; one rename at a time, once old saves have moved
```

It also refuses a rename after which the program would not check, or would mean something else ([#L638-L680](../compiler/src/editor/server.rs#L638-L680)).

## Moving a module

The enemy's module into `units/`. Luau, Alloy and TypeScript have 4 requires or imports of it; Rivet has 5 `use`s.

| Tool | How | ms | Changed | After |
|---|---|---|---|---|
| luau-lsp 1.71.0 | no file moves | | 0 of 4 | 15 errors |
| instar 0.2.8 | `workspace/willRenameFiles`, refused | | 0 of 4 | not moved |
| lunaut at `12c5c96` | no file moves | | 0 of 4 | 15 errors |
| RePath 0.0.8 | watches files move in VS Code | | 3 of 4: missed `require(script.Parent.Enemy)` | 3 errors |
| Alloy 0.3.0-rc.2 at `3e4db56` | `workspace/didRenameFiles`, then asks | 12 | 4 of 4 | clean |
| TypeScript 5.5.3 | `getEditsForFileRename` | 42 | 4 of 4 | clean |
| Rivet | no file moves | | 0 of 5 | 1 error, the first of 5 |

What each wrote:

```luau
-- RePath
local Enemy = require(Shared.units.Enemy)
local Enemy = require(game:GetService("ReplicatedStorage").Shared.units.Enemy)
local Enemy = require(ReplicatedStorage.Shared.units.Enemy)
local Enemy = require(script.Parent.Enemy)        -- the tower, left
```
```
-- Alloy
import { Enemy, alive, damage } from '@shared/units/enemy'
import { Enemy, damage } from './units/enemy'     -- the tower
```
```ts
// TypeScript
import { Enemy, alive, damage } from "../shared/units/enemy";
import { Enemy, damage } from "./units/enemy";    // the tower
```

RePath rewrites a path that starts at a service: `game:GetService(...)`, or a local that holds one ([extension.ts#L201-L217](https://github.com/SackBart/RePath-Roblox/blob/877eac5bb2d411baf69a6137cc40aa4a8def076d/src/extension.ts#L201-L217)). The tower's `script.Parent` starts at the script. Its README warns too that "The repathing doesn't work on multiple nested variables" ([README.md#L49-L57](https://github.com/SackBart/RePath-Roblox/blob/877eac5bb2d411baf69a6137cc40aa4a8def076d/README.md#L49-L57)). instar's refusal comes when it cannot write one require that names the new place ([files.rs#L514-L520](https://github.com/instar-luau/instar/blob/45bc679e14117db78d3a829702d833bc78ce1ca7/crates/server/src/files.rs#L514-L520)). Alloy fixes imports only after the move and only once the editor answers its question ([documents.rs#L1652-L1654](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/lsp/proxy/documents.rs#L1652-L1654), [#L1733-L1741](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/lsp/proxy/documents.rs#L1733-L1741)).

## The rest, read and not run

| Project | What it does | Why not run |
|---|---|---|
| Loom (rbx-loom `bb72088`), a language that compiles to Luau | Renames through the checker's references, "What may be renamed is narrower than what may be found" ([RenameHandler.cs#L11-L15](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.LanguageServer/RenameHandler.cs#L11-L15)), and refuses the language's own names and packages' ([#L65-L70](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.LanguageServer/RenameHandler.cs#L65-L70)). Rewrites imports before a move, directories too, "so one undo takes both the move and the edits with it" ([WillRenameFilesHandler.cs#L27-L30](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.LanguageServer/WillRenameFilesHandler.cs#L27-L30), [ModuleRenames.cs#L15-L24](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.LanguageServer/ModuleRenames.cs#L15-L24)). 33 tests: 20 for references and renames, 13 for moves. | It builds with .NET 10 ([global.json#L3](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/global.json#L3)), which this machine lacks, and its release page could not be reached from here. |
| luau-lsp-roblox (0hirume `f6cc735`) | A wrapper that "forwards all other LSP messages directly" ([README.md#L16](https://github.com/0hirume/luau-lsp-roblox/blob/f6cc735e0e9a59078f5ce6113db6eebddd81579d/README.md#L16)) to luau-lsp 1.70.1 ([manifest.json#L3](https://github.com/0hirume/luau-lsp-roblox/blob/f6cc735e0e9a59078f5ce6113db6eebddd81579d/upstream/manifest.json#L3)). | A rename is luau-lsp's, timed above. |

roblox-ts's repository has moved to TypeScript 5.9.3 on main ([package.json#L38](https://github.com/roblox-ts/roblox-ts/blob/68648b0c633ef1016009aec7521b528f648ba656/package.json#L38)); the bench used the 5.5.3 that the published 3.0.0 pins.

## Reliability

From `scripts/reliability.py --any-language`, at the commit read. luau-lsp is not in the collection.

| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [SackBart/RePath-Roblox](https://github.com/SackBart/RePath-Roblox) | TypeScript | 552 | 0 | BSD | 2026-04-19 | 26 | 3 | 2 of 22 | none |  |
| [instar-luau/instar](https://github.com/instar-luau/instar) | Rust | 30,231 | 11 | MIT | 2026-12-08 | 478 | 3 | 15 of 478 | no |  |
| [TheExeDEV/lunaut](https://github.com/TheExeDEV/lunaut) | C++ | 19,867 | 0 | MIT | 2026-12-12 | 84 | 2 | 4 of 84 | yes |  |
| [ericplane/Luix](https://github.com/ericplane/Luix) | TypeScript | 20,451 | 457 | MIT | 2026-10-17 | 27 | 3 | 2 of 25 | none |  |
| [0hirume/luau-lsp-roblox](https://github.com/0hirume/luau-lsp-roblox) | Rust | 3,602 | 38 | MIT | 2026-10-01 | 30 | 1 | 0 of 30 | yes |  |
| [alloy-luau/alloy](https://github.com/alloy-luau/alloy) | Rust | 168,046 | 3,337 | MIT | 2026-12-11 | 977 | 4 | 62 of 962 | yes |  |
| [rbx-loom/loom](https://github.com/rbx-loom/loom) | C# | 82,529 | 3,597 | Apache-2.0 | 2026-11-09 | 1,338 | 10 | 88 of 1220 | yes |  |
| [roblox-ts/roblox-ts](https://github.com/roblox-ts/roblox-ts) | TypeScript | 15,919 | 1,141 | MIT | 2026-10-01 | 93 | 47 | 376 of 2530 | yes | 28,476 |

The counter misses lunaut's tests: 250, in Python through its own LSP client, which CI runs; 7 are on renames, one of them a table key renamed across files ([test_references.py#L80-L83](https://github.com/TheExeDEV/lunaut/blob/12c5c962214fcf6be88540a666dc6d59bf855075/tests/cases/test_references.py#L80-L83)). Tests on renames and moves, by their names: Alloy 48, Loom 33, lunaut 7, instar none. Rivet's are two tests in `compiler/tests/lsp.rs`, on the editor's test game: every use with `@was` on a saved field and the refusals, and a tag struct's Studio attributes kept.

## So

1. **Moves: `rivet lsp` answers `workspace/willRenameFiles`, rewriting every `use` of the moved file, and of every file in a moved folder.** Before the move, as TypeScript and Loom do, so one undo takes both; Alloy's question after the move is a step more and a window where nothing checks. The game here wants 5 lines:

   ```rivet
   use shared.enemy.{Enemy, damage}          -- before
   use shared.units.enemy.{Enemy, damage}    -- after
   ```
2. **The build names every broken `use`, not the first.** Today one move gives one error, and the next build the next one.
3. **Keep a rename on meaning, not text.** Alloy's slip, a same-named field of another struct renamed with an imported function, is the case a test should hold: the tower's `damage` beside the enemy's `damage` in the editor's test game.
4. **Keep building a struct by its name.** `Enemy(health: 100)` is why Rivet's field rename finds every place an enemy is made; a bare table, as in Luau, is why two servers miss them.
5. **Keep `@was` on a saved field's rename, and the refusals.** No other tool knows a field is saved. TypeScript and Luau leave nil where a player's coins were, Alloy leaves 0.
