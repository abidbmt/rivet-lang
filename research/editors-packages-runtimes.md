# Runtimes, editors and packages: every tool in the collection for pains 31, 32 and 34

Read on 2026-12-14. Pain 31: "No good official runtime outside Roblox. Lute exists, but it is weak, so running and testing code off Roblox is hard." Pain 32: "No official language server. Editor support comes from the community's luau-lsp." Pain 34: "No official package manager. Packages come through Wally or pesde." The census ([census.md](census.md)) puts 30 projects under these three pains. All 30 are here, beside the tools they are measured against: Luau's own `luau` 0.750 for runtimes, luau-lsp 1.71.0 for editors and Wally 0.3.2 for packages. One more, rojo-runner, is in [tooling.md](tooling.md). Building, syncing and formatting (pains 35, 30 and 33) are there too.

The answer first:

- **r-engine runs every Rivet game off Roblox.** All 12 games in `examples/`, each loaded from the place `rivet place` writes, played 10 seconds, server and client in one process, with no error, in 0.03 to 0.08 s. A stop planted in a game came back with the Rivet lines Rivet's own stop names. Of the runtimes run here, only `r-engine run` gives a script Roblox's `game`, `Instance` and `task`.
- **Plain Luau is as fast as the rest for most code.** Over 11 of Luau's own benchmark programs, `luau --codegen` takes 0.52 of plain `luau`'s time, Zune 0.52, Lune 0.77 and Lute 1.04. seal is fastest, at 0.42.
- **Lune and vara make coroutines 10 to 14 times slower.** On Luau's `sieve`, which resumes coroutines, Lune took 4,231 ms and vara 3,066 ms, against 297 ms for `luau`. Lune puts its own scheduler's `coroutine.resume` and `coroutine.wrap` in place of Luau's.
- **Rivet's own place code keeps a place exactly; luau-roblox does not.** A 61,000-Instance game place, read and written back, came out of `rivet place` with none of its 364,572 values changed, and out of Lune with 113 changed, each a rotation rounded by less than a millionth. Out of luau-roblox, 49,804 changed: 3,189 whole numbers became 0, and fonts, mesh ids, textures and collision groups were reset.
- **The three language servers answer a hover within 6 ms once warm.** They differ in the first answer after opening a project of 49,020 lines: instar 1.7 s, lunaut 2.8 s, luau-lsp 3.9 s. They also differ in how soon a new type error shows: luau-lsp 34 ms, instar 51 ms, lunaut 1,039 ms, because lunaut waits for typing to stop.
- **Both tree-sitter grammars for Luau misread valid code.** On 2,240 files that Luau compiles, 0hirume's grammar misread 2 and 4teapo's (the one Zed uses) 13. That is what colours code in Zed, Neovim and Helix.
- **Two of four real projects need two versions of one package at once,** and only Wally installs them that way. ember refused three of the four, by design: one version of a package per tree. Wally itself could not resolve the third project without its lockfile. pesde could not get past this machine's proxy at all.

How speed was measured. Every tool is the author's own Linux release at the version named, or a build of its clone where no release runs here ([bench/fetch-tools.sh](bench/fetch-tools.sh)). Every tool but the package managers runs with no network (`unshare -n`). The machine is a shared cloud machine with 4 cores, and times move by up to a third between sessions. Each script prints what it ran, and its output is saved beside it in [bench/](bench/README.md).

## Runtimes (pain 31)

Each runtime ran 11 programs from Luau's own benchmark suite, at Luau 0.750 (`bench/tests`): binary-trees, fannkuch-redux, n-body, spectral-norm, scimark, sieve, sha256, base64, life, qsort and chess. Each program does its work 3 times a run; the time is the median of 5 runs, less the time to start ([bench/runtimes.py](bench/runtimes.py), [bench/runtimes.out](bench/runtimes.out)). "Against `luau`" is the geometric mean of each program's time over `luau`'s. Every runtime ran all 11.

| Runtime | Luau in it | Start | Against `luau` | Slowest program, against `luau` | Native code by default |
|---|---|---|---|---|---|
| `luau` 0.750 (the bar) | 0.750 | 5.6 ms | 1.00 | — | no |
| `luau` 0.750 `--codegen` | 0.750 | 4.9 ms | 0.52 | binary-trees, 0.95 | yes |
| seal 0.8.4 | 0.730 | 37.4 ms | 0.42 | binary-trees, 1.27 | yes |
| r-engine 0.28.0, `lune` | 0.750 | 16.9 ms | 0.49 | sieve, 1.29 | yes |
| Zune 0.5.9 | 0.700 | 5.3 ms | 0.52 | sieve, 1.14 | yes |
| Lune 0.11.2 | 0.748 | 34.3 ms | 0.77 | **sieve, 14.25** | yes |
| r-engine 0.28.0, `run` | 0.750 | 58.6 ms | 0.79 | binary-trees, 2.48 | no |
| Lute 1.0.1-nightly.20261214 | 0.750 | 6.5 ms | 1.04 | sieve, 1.35 | no |
| Lehua 0.3.8 | 0.728 | 9.9 ms | 1.07 | sha256, 3.75 | yes |
| vara 0.4.0 | 0.748 | 46.0 ms | 1.51 | **sieve, 10.32** | yes |

Roblox's apps run Luau 0.750 (`0.750.0.7502041`, 2026-12-08, [platform/log.md](../platform/log.md)). Zune's release is 50 Luau versions behind; its source has 0.750, but its build fetches dependencies with Zig, which could not get through this machine's proxy.

Why `sieve` is slow in two of them: Lune replaces `coroutine.resume` and `coroutine.wrap` with its scheduler's ([runtime.rs#L91-L94](https://github.com/filiptibell/lune/blob/1608bcd453faa49090f3fc41a7b0b4121f5fc948/crates/lune/src/rt/runtime.rs#L91-L94)), and vara is built on the same scheduler crate (mlua-luau-scheduler, 0.3.1 in both lockfiles). A Rivet test that runs code through coroutines would pay that on both.

What each is for, at its source:

| Runtime | Made for | Roblox's things |
|---|---|---|
| Lune (filiptibell `1608bcd`) | scripts and tools; "Familiar runtime environment for Roblox developers, with an included 1-to-1 task scheduler port" ([README.md#L38](https://github.com/filiptibell/lune/blob/1608bcd453faa49090f3fc41a7b0b4121f5fc948/README.md#L38)) | a library for place and model files and their Instances ([#L39](https://github.com/filiptibell/lune/blob/1608bcd453faa49090f3fc41a7b0b4121f5fc948/README.md#L39)); "Running full Roblox games outside of Roblox" is a non-goal ([#L44](https://github.com/filiptibell/lune/blob/1608bcd453faa49090f3fc41a7b0b4121f5fc948/README.md#L44)) |
| Lute (luau-lang `6de7175`), Luau's own | "general-purpose programming in Luau"; Roblox works "to make `std` a shared interface across our Luau runtimes" ([README.md#L3-L8](https://github.com/luau-lang/lute/blob/6de71752dd32de3723c054a31c1277edc2b0fbd2/README.md#L3-L8)) | none |
| Zune (Scythe-Technology `1cff612`) | "A Luau runtime, similar to Lune, Node, or Bun"; Zig | none; luau-roblox below is its place-file library |
| seal (seal-runtime `d4cce6a`) | shell scripts: "make shell scripts readable" | none; threads of its own (`@std/thread`) |
| vara (vara-runtime `e8afca9`) | apps: file system, "media processing", desktop notifications | none |
| Lehua (thekingofspace `d29dc9d`) | "run it right away, and build it into one small program that runs on its own" ([README.md#L5-L6](https://github.com/thekingofspace/LehuaLang/blob/d29dc9dca2f39cd742e9272870c8fa2b01c5688c/README.md#L5-L6)) | none |
| r-engine (Anime-Vanguards `5400216`) | "runs Roblox Luau code outside Roblox Studio and the Roblox client" ([README.md#L3](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/README.md#L3)) | Instances, datatypes, signals, a server and its client in one process with remotes between them ([#L37](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/README.md#L37)), data stores in memory ([engine.md#L855](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/docs/engine.md#L855)) |
| eryx (Bottersnike `026642f`) | "making Luau viable for general-purpose programming outside of Roblox"; C++ | none. No license: only counted, not run |
| cart (lodinukal `482d14f`) | "a `cross application run time` for luau"; Zig, a TODO list, no commit in 2026 | not run: needs a Zig 0.14 nightly |
| adore (Gargafield `a143610`) | "runtime extension of lute with raylib": a window and drawing | not run: it opens a window |
| mel-framework (mingaurm `6d96b31`), fobos-framework (MingauRM, the same commit) | "A Game Framework highly inspired by LÖVE2D, Roblox and Lune" | not run: a game window |

Roblox's globals, checked by running `print(typeof(task), typeof(game), typeof(Instance), typeof(Vector3))` in each: `nil` in all eight run that way: `luau`, Lune, Lute, Zune, seal, vara, Lehua and r-engine's `lune` mode. Lune, Lute and Zune have `spawn`, `defer`, `delay` and `wait` in a task library a script requires (`@lune/task`, `@lute/task`, `zune.task`); vara and Lehua have task libraries too. Only `r-engine run` gives a script Roblox's own globals.

### Rivet's games in r-engine

[bench/rivet-in-r-engine.sh](bench/rivet-in-r-engine.sh) builds each game in `examples/` into a place with `rivet place` (from `cab3778`) and runs that place in r-engine: `--snapshot place.rbxl` loads it whole, `--run-context loopback` (a server and one client, which joins at once and does nothing), `--mode play`, 10 seconds of r-engine's own clock, `--place-id 1` so saves go to r-engine's data stores in memory. Nothing reaches Roblox ([bench/rivet-in-r-engine.out](bench/rivet-in-r-engine.out)).

| Game | Errors | Instances copied to the client | Property writes copied to it | Messages to it | Time |
|---|---|---|---|---|---|
| hello | 0 | 279 | 1 | 4 | 0.03 s |
| coin-field | 0 | 313 | 1 | 6 | 0.03 s |
| wave-defense | 0 | 296 | 12 | 17 | 0.05 s |
| arena | 0 | 348 | 605 | 610 | 0.08 s |
| lobby | 0 | 292 | 1 | 15 | 0.04 s |
| garden | 0 | 295 | 1 | 8 | 0.04 s |
| workshop | 0 | 300 | 1 | 18 | 0.05 s |
| keep | 0 | 312 | 1 | 17 | 0.06 s |
| beacons | 0 | 345 | 1 | 18 | 0.06 s |
| lanterns | 0 | 368 | 1 | 6 | 0.04 s |
| harbor | 0 | 364 | 1 | 6 | 0.05 s |
| quarry | 0 | 340 | 1 | 6 | 0.05 s |

`hello` printed its `42` on the server. Then a stop is planted in coin-field: a `spawn` block at its end waits two seconds and calls `error("planted")`. The run reported `1 errors` and Rivet's own stop, `main.rivet:84: planted`, `at main.rivet:84`, ``in the `spawn` at main.rivet:82``. Its status still said `ok`, so a check has to read the error count, not the status. Without `--run-context`, r-engine runs as a client ([cli.md#L152-L154](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/docs/cli.md#L152-L154)), and a Rivet game's server scripts don't run.

r-engine is GPL-3.0 and, its README says, "Nearly all of the code in this repository was written by Anthropic's Claude under maintainer direction" ([README.md#L12](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/README.md#L12)). It checks itself against Roblox with "identical Luau probes ... in `r-engine` and in a real Roblox client" ([verification.md#L7](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/docs/verification.md#L7)).

### Place files off Roblox

Two libraries read and write Roblox's place files from Luau: Lune's `roblox` library and luau-roblox (Scythe-Technology `d645a13`), which runs on Zune. Since PR 40, `rivet` reads and writes places with its own code ([compiler/README.md](../compiler/README.md), "Place files"), so it is measured beside them. [bench/places.sh](bench/places.sh) reads three places from the collection with each and writes them back, the median of 3 runs; for Rivet, `rivet place examples/hello --template <place>` puts hello's folders into the place, and the whole command is timed. Then [bench/places-dump.luau](bench/places-dump.luau) prints every scriptable property of every Instance before and after, and the values that changed are counted ([bench/places.out](bench/places.out)). luau-roblox runs with its upgrade of old properties on (`roblox.manager.applyPatches()`), as its README advises.

| Place | Instances | Values | Lune: read, write | Lune: changed | luau-roblox: read, write | luau-roblox: changed | `rivet place`: the whole command | Rivet: changed |
|---|---|---|---|---|---|---|---|---|
| minershaven.rbxl (berezaa `d5c8b41`, 7.9 MB) | 60,950 | 364,572 | 819 ms, 1,214 ms | 113 | 6,634 ms, 2,892 ms | 49,804 | 1,426 ms | 0 |
| Titanium_Framework_V1.01.rbxl (Wharkk `743f2ab`) | 514 | 35,025 | 24 ms, 24 ms | 0 | 35 ms, 26 ms | 571 | 39 ms | 0 |
| WarpPlayground.rbxl (imezx `fb28e9a`) | 100 | 1,979 | 14 ms, 4 ms | 0 | 7 ms, 5 ms | 104 | 16 ms | 0 |

What changed. Rivet changed nothing: it writes every value back bit for bit, as its README says. Lune's 113 are all rotations within a millionth of a right angle, written as exact right angles. luau-roblox's, in minershaven: 3,189 whole numbers in `IntValue`s became 0 (a badge id, `1604869571`, became `0`); 745 `FontFace`s changed (Arial Bold became Source Sans, for one); 726 `TextureContent`, 317 `Texture` and 299 `MeshId` values became empty; 3,687 collision groups were emptied; 17,055 Instances got new `UniqueId`s. In the two smaller places, `UICorner` radii became 0, and the Workspace's `GravityDirection` became `0, 0, 0` and its `SimulationRate` 0. The whole numbers are lost when luau-roblox reads them: a script given minershaven by luau-roblox gets the badge id and the difficulty below it as one and the same 8-byte buffer, where Lune gives `1604869571` and `3`. Lune is the judge here, so a value that Lune and luau-roblox both read wrongly would not show.

### Tests off Roblox

jest-portable (PRMS-magnet `c4ef63a`) runs Jest Roblox 3.20.0 on Lute, outside Roblox ([README.md#L5-L6](https://github.com/PRMS-magnet/jest-portable/blob/c4ef63aeb81460420caffde91de87a04d05e7e05/README.md#L5-L6)); on macOS and Linux it is "not tested" ([#L20](https://github.com/PRMS-magnet/jest-portable/blob/c4ef63aeb81460420caffde91de87a04d05e7e05/README.md#L20)). lunit (brandondkong `a78f939`) runs the same TypeScript tests "in Studio against a live DataModel **or** outside Roblox under Lune" ([README.md#L3-L5](https://github.com/brandondkong/lunit/blob/a78f939fc4012b1d8beefc6f21cbcef369281fc4/README.md#L3-L5)). Both are test frameworks, and are timed with the others in the note on testing (pain 28).

## Editors (pain 32)

### Language servers

Each server opened the same project, XoifaiI/Ledger at `133e33b` (214 files, 49,020 lines of strict Luau that require each other by path), five times, started fresh each time ([bench/lsp.py](bench/lsp.py), [bench/lsp.out](bench/lsp.out)). First hover: `src/Api/Store.luau` is opened and the first use of a required module hovered at once. Then a warm hover, members (completion after the module and a dot), define (go to the definition), and error: `local probe: number = "text"` typed under the requires, timed until an error names that line.

| Server | First hover | Warm hover | Members | Define | Error shows | Memory |
|---|---|---|---|---|---|---|
| luau-lsp 1.71.0 (the bar) | 3,861 ms | 2 ms | 2 ms | 1 ms | 34 ms | 277 MB |
| instar 0.2.8 | 1,684 ms | 6 ms | 8 ms | 6 ms | 51 ms | 221 MB |
| lunaut (TheExeDEV `12c5c96`) | 2,807 ms | 2 ms | 3 ms | 1 ms | 1,039 ms | 210 MB |

Each gave 30 members, the one asked for among them, and the definition in the module where it is. lunaut's errors wait because "Changes are debounced and changed modules are checked in one queued batch" ([CHANGELOG.md#L320](https://github.com/TheExeDEV/lunaut/blob/12c5c962214fcf6be88540a666dc6d59bf855075/CHANGELOG.md#L320)).

What each is, at its source:

| Server | Built on | Roblox's API | Projects |
|---|---|---|---|
| luau-lsp (JohnnyMorganz, not in the collection) | Luau's own analysis, a submodule ([.gitmodules#L1-L3](https://github.com/JohnnyMorganz/luau-lsp/blob/af698a2473a0c79217164dc9608a607538aa0d62/.gitmodules#L1-L3)) | a definitions file, here `globalTypes.d.luau` from 1.71.0 | a Rojo sourcemap |
| instar (instar-luau `45bc679`) | Luau's own analysis, vendored and reached from Rust: "Native Luau analysis for Instar" ([Cargo.toml#L5](https://github.com/instar-luau/instar/blob/45bc679e14117db78d3a829702d833bc78ce1ca7/crates/bridge/Cargo.toml#L5)); its own formatter and linter | its own | "With Rojo on `PATH`, Instar discovers `*.project.json`, generates sourcemaps, and enables Roblox types automatically" ([README.md#L24](https://github.com/instar-luau/instar/blob/45bc679e14117db78d3a829702d833bc78ce1ca7/README.md#L24)) |
| lunaut (TheExeDEV `12c5c96`) | "the official Luau analysis library", C++ ([README.md#L11](https://github.com/TheExeDEV/lunaut/blob/12c5c962214fcf6be88540a666dc6d59bf855075/README.md#L11)) | "downloaded for the security level you pick" ([#L47](https://github.com/TheExeDEV/lunaut/blob/12c5c962214fcf6be88540a666dc6d59bf855075/README.md#L47)) | "Reads luau-lsp settings (`luau-lsp.*`) as they are" ([#L27](https://github.com/TheExeDEV/lunaut/blob/12c5c962214fcf6be88540a666dc6d59bf855075/README.md#L27)) |
| luau-lsp-roblox (0hirume `f6cc735`) | "a Rust session wrapper; a compatible upstream `luau-lsp` binary is bundled beside it" ([README.md#L3-L5](https://github.com/0hirume/luau-lsp-roblox/blob/f6cc735e0e9a59078f5ce6113db6eebddd81579d/README.md#L3-L5)) | Roblox's definitions and API docs, bundled | as luau-lsp; not timed, since the server inside is luau-lsp |

### Editor plugins

| Plugin | Editor | What it adds |
|---|---|---|
| zed-luau (4teapo `8074b0b`) | Zed | luau-lsp and 4teapo's tree-sitter grammar, pinned at `4f09f79` ([extension.toml#L14-L15](https://github.com/4teapo/zed-luau/blob/8074b0b860301957f131957f0c09fc49071adf13/extension.toml#L14-L15)) |
| luau-lsp.nvim (lopi-py `1c5b2e0`) | Neovim | luau-lsp "1.60.0+" and Rojo "7.3.0+ for default sourcemap generation" ([README.md#L10-L11](https://github.com/lopi-py/luau-lsp.nvim/blob/1c5b2e07bea310af23501c06c07a3f0c1d597169/README.md#L10-L11)) |
| Luix (ericplane `d156ccc`) | VS Code | UI code: it understands "the call shapes of every popular Roblox UI framework" ([README.md#L8](https://github.com/ericplane/Luix/blob/d156ccc0aa0288940de32f5cb145bd4a7cb3a40b/README.md#L8)) |
| roblox-ui (filiptibell `597c1d8`) | VS Code | an Explorer of the Rojo project's Instances, with search |
| AutocompletePlus (KinderBarrel `94dc192`) | Studio | instant completions in Studio's script editor; GPL |

None was run: each needs its editor, and the parts that do the work (luau-lsp, the grammar) are timed here.

### Grammars: what colours code

[bench/grammars.sh](bench/grammars.sh) parses every file of corpus F that Luau 0.750 compiles (2,240 files, from [tooling.md](tooling.md)) with `tree-sitter parse` 0.27.3 ([bench/grammars.out](bench/grammars.out)). A file with an `ERROR` or `MISSING` node is misread.

| Grammar | Misread | Speed |
|---|---|---|
| 0hirume/tree-sitter-luau at `1921857` | 2 | 4,272 bytes/ms |
| 4teapo/tree-sitter-luau at `4f09f79`, the one zed-luau pins | 13 | 7,523 bytes/ms |

0hirume's two are a function type over a type pack inside a type's arguments, as in ecr's `Array<(T...) -> ()>`. 4teapo's: in 12 files a table type with a field named `write` or `read` (`write: (value: T) -> ()`), each one missing a `continue` to the grammar; in 1, the template string `` `--[[` `` read as a comment.

## Packages (pain 34)

[bench/packages.sh](bench/packages.sh) installs the dependencies of four projects in the collection, as each one's `wally.toml` has them, with each manager, from an empty home folder ([bench/packages.out](bench/packages.out)). ember turns the `wally.toml` into its own with `embr migrate`; pesde gets the same packages as Wally dependencies. These are the only tools here that run with the network.

| Project (dependencies) | Wally 0.3.2 | ember (`embr` 1.1.0) | pesde 0.7.6 |
|---|---|---|---|
| flipbook (flipbook-labs `66e7973`, 17) | 124 packages, 9.6 s | refused: Fusion 0.2.0 and Fusion 0.3 | failed before resolving |
| avalog (ImAvafe `3079e21`, 17) | 21 packages, 7.9 s, Squash 2.5.0 and 4.1.0 side by side | refused: Squash `^2.5.0` and `>=4.1.0` | failed before resolving |
| photobooth-plugin (EgoMoose `2bd71ab`, 16) | refused without its lockfile; 33 packages with it | refused: trove `1.5.1` and `=1.5.1` | failed before resolving |
| synthetic (nightcycle `1a0c0d5`, 13) | 30 packages, 8.0 s | resolved; download failed: `invalid peer certificate: UnknownIssuer` | failed before resolving |

What happened, at its source:

- **Two versions of one package.** flipbook uses Fusion 0.2 and its dependency storyteller uses Fusion 0.3, under two names (`Fusion`, `Fusion3`). avalog's own Squash is 2.5 and model-squash's is 4.1. Wally puts both versions in `Packages/_Index` and each package finds its own. ember keeps one version of a package per tree: when a second requirement does not take the version already chosen, it stops with "Dependency conflict in the roblox tree" ([resolver.rs#L583-L615](https://github.com/ember-luau/ember/blob/da1268b693ed8e0c1348546925df398e7418f452/src/registry/resolver.rs#L583-L615)). crater, not run, does the same on purpose: "Every package is installed once per folder" ([README.md#L24](https://github.com/TheExeDEV/crater/blob/59680b8309703bb6761ffef05a00e81ac25a3bed/README.md#L24)).
- **A version that fits both.** photobooth asks for trove `1.5.1`, and its dependency parallel for `=1.5.1`. Version 1.5.1 meets both. Wally chose 1.5.1 and then refused it for parallel: "All possible candidates for package sleitnick/trove@=1.5.1 (Shared) conflicted with other packages that were already installed. These packages were previously selected: ... trove ... 1.5.1". With the project's own `wally.lock` it installed 33 packages. ember refused the same pair.
- **The proxy.** This machine reaches the internet through a proxy with its own certificate, named in `SSL_CERT_FILE`. Wally used it. ember did not, and failed on `api.wally.run` with `invalid peer certificate: UnknownIssuer`. pesde failed before installing anything: "failed to resolve github engine".

What each is, at its source:

| Manager | Registry | Versions of one package | Also |
|---|---|---|---|
| Wally (the baseline) | its index in a GitHub repository | several, side by side, as installed above | Rojo-style `Packages` folders; 0.4.0-alpha.1 is out, 0.3.2 is its newest stable release |
| pesde (daimond113 `1141567`) | its own index, and Wally's | several: a folder per package and version ([link.rs#L56-L62](https://github.com/daimond113/pesde/blob/1141567ecb758a6278ff8efab031a335b0c37653/crates/pesde/src/link.rs#L56-L62), [id.rs#L80-L85](https://github.com/daimond113/pesde/blob/1141567ecb758a6278ff8efab031a335b0c37653/crates/pesde/src/source/id.rs#L80-L85)) | "designed to prevent runtime lock-in" ([README.md#L9-L10](https://github.com/daimond113/pesde/blob/1141567ecb758a6278ff8efab031a335b0c37653/README.md#L9-L10)): a project names its target, here `roblox`. The commit the census read is 0.8.0-beta; 0.7.6 is the release timed |
| ember (ember-luau `da1268b`) | "ember registry (plus wally, pesde, Forest, and LuaRocks indices), publish your own, pin your project's tools, and run its scripts — one manifest, one lockfile, one binary" ([README.md#L23-L24](https://github.com/ember-luau/ember/blob/da1268b693ed8e0c1348546925df398e7418f452/README.md#L23-L24)) | one per tree | `embr migrate` reads `pesde.toml`, `wally.toml`, `forest.json` and Crater's file |
| crater (TheExeDEV `59680b8`) | its own, in a GitHub repository; `crater audit` looks for backdoor patterns | one per folder | C# on .NET 10; not run |
| rose (teamfireworks `c91c40d`) | none: workspace members in one repository | — | alias requires, sourcemap watching; in [tooling.md](tooling.md) |
| aya (coconut-crew `6f5fc6f`) | a design for workspaces, packages and targets | — | early; in [tooling.md](tooling.md) |

## Reliability

Counted as in [tooling.md](tooling.md): `python3 research/scripts/reliability.py --any-language /tmp/rc/repos` with the projects in this order.

| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|---|
| [daimond113/pesde](https://github.com/daimond113/pesde) | Rust | 17,249 | 2 | MIT | 2026-11-24 | 145 | 17 | 10 of 703 | yes |  |  |
| [ember-luau/ember](https://github.com/ember-luau/ember) | Rust | 55,294 | 771 | MIT | 2026-12-04 | 164 | 4 | 5 of 164 | yes |  |  |
| [TheExeDEV/crater](https://github.com/TheExeDEV/crater) | C# | 20,317 | 151 | MIT | 2026-11-26 | 148 | 1 | 0 of 148 | yes | deprecated |  |
| [coconut-crew/aya](https://github.com/coconut-crew/aya) | Luau | 5,028 | 0 | MIT | 2026-12-12 | 83 | 4 | 9 of 81 | yes |  |  |
| [teamfireworks/rose](https://github.com/teamfireworks/rose) | Luau | 3,583 | 0 | MIT | 2026-06-29 | 27 | 2 | 4 of 27 | yes |  |  |
| [instar-luau/instar](https://github.com/instar-luau/instar) | Rust | 30,231 | 11 | MIT | 2026-12-08 | 478 | 3 | 15 of 478 | no |  |  |
| [0hirume/luau-lsp-roblox](https://github.com/0hirume/luau-lsp-roblox) | Rust | 3,602 | 38 | MIT | 2026-10-01 | 30 | 1 | 0 of 30 | yes |  |  |
| [TheExeDEV/lunaut](https://github.com/TheExeDEV/lunaut) | C++ | 19,867 | 0 | MIT | 2026-12-12 | 84 | 2 | 4 of 84 | yes |  |  |
| [4teapo/zed-luau](https://github.com/4teapo/zed-luau) | Rust | 636 | 0 | MIT | 2026-05-27 | 26 | 4 | 0 of 89 | none |  |  |
| [lopi-py/luau-lsp.nvim](https://github.com/lopi-py/luau-lsp.nvim) | Luau | 1,336 | 10 | MIT | 2026-08-17 | 15 | 4 | 72 of 200 | yes |  |  |
| [ericplane/Luix](https://github.com/ericplane/Luix) | TypeScript | 20,451 | 457 | MIT | 2026-10-17 | 27 | 3 | 2 of 25 | none |  |  |
| [filiptibell/roblox-ui](https://github.com/filiptibell/roblox-ui) | Rust | 7,033 | 62 | MPL-2.0 | 2026-10-21 | 19 | 1 | 26 of 261 | yes |  |  |
| [KinderBarrel/AutocompletePlus](https://github.com/KinderBarrel/AutocompletePlus) | Luau | 817 | 0 | GPL | 2025-12-26 | 1 | 1 | 0 of 15 | none |  |  |
| [0hirume/tree-sitter-luau](https://github.com/0hirume/tree-sitter-luau) | C | 55,753 | 0 | MIT | 2026-12-13 | 93 | 2 | 16 of 93 | yes |  |  |
| [filiptibell/lune](https://github.com/filiptibell/lune) | Rust | 19,286 | 84 | MPL-2.0 | 2026-11-30 | 74 | 42 | 92 of 1150 | yes |  |  |
| [luau-lang/lute](https://github.com/luau-lang/lute) | Luau | 19,765 | 0 | MIT | 2026-12-13 | 573 | 64 | 114 of 1083 | yes |  |  |
| [Scythe-Technology/zune](https://github.com/Scythe-Technology/zune) | Zig | 30,055 | 887 | MIT | 2026-12-14 | 44 | 3 | 53 of 381 | yes |  |  |
| [seal-runtime/seal](https://github.com/seal-runtime/seal) | Luau | 22,401 | 0 | MIT | 2026-11-28 | 290 | 8 | 168 of 579 | yes |  |  |
| [vara-runtime/vara](https://github.com/vara-runtime/vara) | Rust | 5,746 | 6 | Its own | 2026-12-12 | 717 | 1 | 15 of 714 | yes |  |  |
| [thekingofspace/LehuaLang](https://github.com/thekingofspace/LehuaLang) | Rust | 18,362 | 48 | Apache-2.0 | 2026-07-16 | 35 | 1 | 4 of 33 | no |  |  |
| [Anime-Vanguards/roblox-engine-emulator](https://github.com/Anime-Vanguards/roblox-engine-emulator) | Rust | 311,242 | 2,861 | GPL | 2026-12-14 | 1,894 | 11 | 7 of 1851 | yes |  |  |
| [Bottersnike/eryx](https://github.com/Bottersnike/eryx) | C++ | 76,097 | 0 | None | 2026-11-29 | 117 | 1 | 11 of 117 | yes |  |  |
| [lodinukal/cart](https://github.com/lodinukal/cart) | Zig | 4,391 | 0 | MIT | 2025-03-03 | 0 | 2 | 4 of 49 | no |  |  |
| [Gargafield/adore](https://github.com/Gargafield/adore) | C++ | 3,794 | 0 | MIT | 2026-09-03 | 7 | 1 | 1 of 33 | none |  |  |
| [MingauRM/fobos-framework](https://github.com/MingauRM/fobos-framework) | C++ | 72,142 | 0 | zlib | 2026-11-17 | 16 | 1 | 0 of 16 | none |  |  |
| [mingaurm/mel-framework](https://github.com/mingaurm/mel-framework) | C++ | 72,142 | 0 | zlib | 2026-11-17 | 16 | 1 | 0 of 16 | none |  |  |
| [Scythe-Technology/luau-roblox](https://github.com/Scythe-Technology/luau-roblox) | Luau | 136,372 | 5 | MIT | 2026-11-17 | 14 | 1 | 14 of 76 | none | deprecated |  |
| [PRMS-magnet/jest-portable](https://github.com/PRMS-magnet/jest-portable) | Luau | 10 | 0 | MIT | 2026-10-25 | 1 | 1 | 0 of 1 | none |  |  |
| [brandondkong/lunit](https://github.com/brandondkong/lunit) | TypeScript | 2,281 | 0 | MIT | 2026-11-27 | 112 | 3 | 17 of 156 | yes |  | 2,566 |

Both notices are false matches: crater's README speaks of packages' "deprecated versions", and luau-roblox's of "converting some deprecated properties". vara's "Its own" is the MIT license, in a `LICENSE.md` saved as UTF-16. jest-portable's 10 lines are its own; Jest Roblox sits in its `packages` folder. fobos-framework and mel-framework are the same code at the same commit.

## So

- **`rivet test` can reach Roblox's things through r-engine.** Today `rivet test` runs plain Luau and refuses what needs Roblox. r-engine ran all 12 games, both sides, in a tenth of a second or less each, and reports each error with its line in Rivet's Luau. It is GPL, so `rivet` would run it as a separate program, never copy its code; and it is checked against Roblox by its authors, not by us, so the check on real Roblox stays the last word (CLAUDE.md, rule 5).
- **Plain tests stay on `luau`.** It is Luau 0.750, the version Roblox runs, starts in 6 ms and has no scheduler of its own in the way. Lune and vara would make coroutine-heavy tests 10 to 14 times slower; Zune's release is 50 versions behind. `--codegen` about halves the time where a test is slow.
- **The owner's place is safe with `rivet place`.** Its own place code (PR 40) kept all 364,572 values of a real game place, where Lune rounded 113 rotations and luau-roblox lost 49,804 values. [bench/places.sh](bench/places.sh) can stay as its check on real places.
- **Rivet's language server has a bar:** a first answer in under 2 to 4 seconds on 49,000 lines, a hover in under 10 ms, and a new error shown in under 100 ms while typing. Waiting for typing to stop, as lunaut does, costs a second.
- **Colours should come from the compiler (plan step 9).** Both grammars misread valid Luau that the compiler reads; a grammar for Rivet written beside the compiler would drift the same way.
- **`rivet` packages must allow two versions of one package (plan step 10).** Two of four real projects need it, so ember's and crater's one version per tree would refuse them. Resolving must also find a version that fits two requirements, which Wally does not always do, and keep a lockfile. And it must use the system's certificates, or it will not work behind a proxy.
