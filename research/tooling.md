# Tooling: every tool in the collection for pains 35, 30 and 33

Read on 2026-12-14. Pain 35: "No official command to build a place file from source, run its tests or check it in CI." Pain 30: "Tooling is a kit you put together yourself, each piece set up by hand: Rojo, Wally or pesde, Selene, StyLua and luau-lsp." Pain 33: "No official sync tool that fits. Studio Script Sync only covers scripts and folders, not the rest of a place, so most projects use Rojo." The census ([census.md](census.md)) puts 59 projects under these three pains. All 59 are here, each at the commit the census read, beside Rojo 7.7.1, the tool they are all measured against. Packages, editors and runtimes (pains 34, 32 and 31) come next, in their own note.

The answer first:

- **Building a place is fast in all three tools that do it from the command line,** and the time is not what tells them apart. Rojo 7.7.1, Argon 2.0.29 and Fuse 0.2.0 each build Nevermore's 1,717 files (266,874 lines) into one place in 120 to 190 ms. Argon's place is Rojo's, Instance for Instance.
- **Fuse makes other scripts than Rojo.** A `x.server.luau` becomes a `Script` with `RunContext` `Server`, and a `x.client.luau` a `Script` with `RunContext` `Client`, where Rojo makes a `Script` (`Legacy`) and a `LocalScript`. Such a script also runs in ReplicatedStorage, which Roblox advises against. Fuse also leaves out every `.lua` file without a word.
- **larvae formats the most code, fastest, and safely:** 252,031 lines in 190 ms, 4.6 to 21 times faster than the others, with no file broken, none compiling to other bytecode, and nothing changed by a second run. Where formatting would lose a comment, it leaves the file alone and says so.
- **StyLua breaks Luau it is not told is Luau.** By default it reads every Lua version at once, so `table.create<<number>>(10)` became `table.create << number >> 10`, a syntax error. Told `--syntax luau`, it broke nothing, but 10 files change again on a second run.
- **instar moves lines.** In 47 files it sorted the import lines at the top by kind (services, then `require`s, then fields read off them), so they run in another order. It is on by default and not a bug.
- **Sync tools all need Studio open,** so none was run here. They differ on which side is the truth, the files or Studio, and on how much of a place they carry: scripts only, or every property.
- **Running tests from the command line, two tools use Open Cloud, and both upload a new version of the place first.** Our `tools/roblox-run.py` runs the scripts in the place as it is and saves nothing.

How speed was measured. [bench/tools.py](bench/tools.py) runs each tool on the same files, nine times for a build and five for formatting, and prints the median ([bench/tools.out](bench/tools.out)). Every tool is the author's own Linux release at the version named ([bench/fetch-tools.sh](bench/fetch-tools.sh)), except instar, whose release needs glibc 2.43 (this machine has 2.39), built from its clone at `45bc679`. Each runs with no network (`unshare -n`). The machine is a shared cloud machine with 4 cores. Times move by up to a third between sessions: an earlier session, with a build running beside it, gave Rojo 231 ms, Argon 214 ms and Fuse 166 ms. So read the build times as "all under a fifth of a second". Fuse was the fastest in both.

How each output was checked. Every place is read back with Lune ([bench/tools-dump.luau](bench/tools-dump.luau)) and printed as one line per Instance: its path, its class, a `Script`'s `RunContext`, and a hash of each script's source. Two places with the same lines hold the same thing. Every formatted file is compiled again with `luau-compile` 0.750 and its bytecode compared with the bytecode before (without line numbers, and without the types the compiler guesses for registers). If the bytecode differs but holds the same constants and the same instructions in another order, the file counts as "lines moved".

## Building a place (pain 35)

The same files built by each tool: Nevermore's Luau as one folder in ReplicatedStorage. Fuse reads only `.luau` files, so every `.lua` is renamed `.luau` first.

| Tool | Time | Place | Instances | Same as Rojo's |
|---|---|---|---|---|
| Rojo 7.7.1 | 170 ms | 2,497,532 bytes | 3,208 | — |
| Argon 2.0.29 | 190 ms | 2,514,377 bytes | 3,208 | yes, every line |
| Fuse 0.2.0 | 120 ms | 2,499,118 bytes | 3,208 | no: 135 scripts differ in class |

Nevermore as published, with its own `default.project.json`, built into a model (its root is a `Folder`, so Argon refuses to make a place of it):

| Tool | Time | Instances | Same as Rojo's |
|---|---|---|---|
| Rojo 7.7.1 | 302 ms | 2,456 | — |
| Argon 2.0.29 | 227 ms | 2,459 | no: Argon adds 3 READMEs as text values |

Fuse reads its own `fuse.json`, not Rojo's project files, so it has no run on the published tree.

What each does, at its source:

- Fuse: `x.server.luau` is `("Script", Some(1))` and `x.client.luau` is `("Script", Some(2))`, a `RunContext` ([project.rs#L354-L364](https://github.com/LithHash/Fuse/blob/316f97d9d8970932651e6d9e17f8662f26ea5f6b/src/project.rs#L354-L364)). A source file is one whose extension is `luau` ([project.rs#L347](https://github.com/LithHash/Fuse/blob/316f97d9d8970932651e6d9e17f8662f26ea5f6b/src/project.rs#L347)). Roblox: a `Script` with the default `Legacy` context "only runs if it is in a server container"; set to `Server` "it can now also run in `Class.ReplicatedStorage`, but we don't recommend it"; set to `Client` it runs in ReplicatedStorage and the starter containers, where "the original script **and** the copy run" ([locations.md#L22-L25](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/scripting/locations.md#L22-L25)).
- Argon: `*.md` files become `RichStringValue`s ([constants.rs#L110](https://github.com/argon-rbx/argon/blob/3dbed6de89abc66b5b86adb4b9cb0979657f2fb4/src/constants.rs#L110)), which is where the 3 extra Instances come from. Run from any folder not named `bin`, Argon copies itself into `~/.argon/bin`, adds that folder to `PATH` in the shell's startup file and offers to delete the download ([installer.rs#L25-L52](https://github.com/argon-rbx/argon/blob/3dbed6de89abc66b5b86adb4b9cb0979657f2fb4/src/installer.rs#L25-L52)). Here, with no terminal to answer, it deleted the download. `fetch-tools.sh` keeps it in a `bin` folder for that reason.

The other tools that build or arrange a place, not run:

| Tool | What it does | Why not run |
|---|---|---|
| rogen (LDGerrits `779ec49`) | a Rojo superset: Rojo's project files plus generated code, run through Rojo | it runs Rojo, timed above |
| vake (murdealtax `93e43a6`) | "an unopinionated build system written in Rust to build and sync projects to Roblox Studio", from a `vakefile` | it builds only into Studio, through its plugin; no place file |
| rmake (ffrostfall `1869c87`) | "Streamlined fully managed Rojo": a place declared in Luau (`rmake.declare_place`), written out as a Rojo project | it runs Rojo |
| rojo-tools (josephh310 `277f921`) | Lune scripts around Rojo: build and publish to your own place, serve, sync back | it runs Rojo, and publishes |

## Syncing with Studio (pain 33)

Roblox's own answer is Studio Script Sync, released 2026-06-17: two-way sync of `Script`, `LocalScript`, `ModuleScript` and `Folder` only ([platform/roblox.md](../platform/roblox.md), "Studio Script Sync"). Every tool below needs Studio open with its plugin, and Studio does not run on Linux, so none was run.

| Tool | Which side is the truth | What it carries | Shape |
|---|---|---|---|
| Rojo 7.7.1 (baseline) | the files | scripts, models, JSON and text files, properties in project files | CLI and plugin; `rojo build` makes a place |
| Argon (argon-rbx `3dbed6d`), with its plugin argon-roblox (`30fd38d`) | both: two-way, with Instances and their properties synced back | everything Rojo carries, and Instances from Studio | CLI, plugin, VS Code; builds places and models |
| azul (Ransomwave `cbab6da`) | "Studio as the source of truth. The local filesystem mirrors what's in Studio" | scripts both ways; `azul pack` serializes Instance properties | Node daemon and plugin; `azul build` pushes files into Studio |
| rbxsync (devmarissa `46fa497`) | both | "all instance properties using `.rbxjson` format with explicit type annotations" | Rust CLI, plugin, MCP server |
| Yeet (conception-world `f29ace6`) | both, with "a three-pane conflict resolver" and three-way merges | scripts and Instances, in a Rojo-compatible layout | Rust daemon on loopback, plugin, VS Code |
| verde (jerr3n `c452c56`) | both; "the ability to sync an entire source tree" | the whole tree | Go executable, plugin, VS Code |
| SilkDiff (Jianbe-03 `dedfe52`) | the files, sent as diffs | scripts | Python CLI and plugin: export, push, pull |
| Switchy (spomge `10d88a5`) | Studio | scripts; play and stop keys from any editor | Zig, Windows only |
| RoGit (Wharkk `cf3f024`) | GitHub, through its REST API from inside Studio | scripts and supported Instances | a Studio plugin; deprecated for a coming CLI |
| rogit (Proscled `f6c799e`) | branches of whole places: "maps, models, UI, meshes and terrain" | the place, not scripts | Rust, Windows and macOS |
| nexus-sync (v-champion `ceec834`) | — | Studio's output into VS Code, with links to the synced files | VS Code extension |
| Rojo-Manager (lClayk `50f15d6`), rojohub (qflen `d01ed42`) | — | they run Rojo servers for many projects, each on its own port | tray app with an MCP server; desktop app |

## Running tests from the command line (pain 35)

| Tool | Where the tests run | How the code gets there | Tests in |
|---|---|---|---|
| `tools/roblox-run.py` (ours) | Roblox, one Luau execution task on the test place | the task's script carries the code; nothing uploaded or saved | Rivet's `test`s, and any Luau |
| Roblox's `rocale-cli` | Roblox, Open Cloud Luau Execution | uploads a Rojo project, then runs a script in it ([platform/roblox.md](../platform/roblox.md), "Running Luau in the cloud") | any Luau |
| jest-roblox-cli (christopher-buss `40001a4`) | "three backends: a hidden Studio it starts itself, Open Cloud, or a Studio you have open" ([README.md#L27-L28](https://github.com/christopher-buss/jest-roblox-cli/blob/40001a4b21df5067e88ad368919569a54c95b9de/README.md#L27-L28)); with coverage | on Open Cloud, uploads the place as a new version ([cloud-uploads.ts#L23](https://github.com/christopher-buss/jest-roblox-cli/blob/40001a4b21df5067e88ad368919569a54c95b9de/packages/roblox-runner/src/cloud-uploads.ts#L23)) | Jest, roblox-ts and Luau |
| test-cloud-testez (white-dragon-core `182b40d`) | Open Cloud, "~8-15 秒" (seconds) a run | publishes the place as a `Saved` version first ([test-in-roblox-cloud.js#L280](https://github.com/white-dragon-core/test-cloud-testez/blob/182b40d4ee2cd7e3bfa938902dc464ce10e81284/scripts/test-in-roblox-cloud.js#L280)) | TestEZ, bundled |
| luau-run (PRMS-magnet `9e23ba5`) | "only supports Lute, and Roblox Studio, locally" ([README.md#L9](https://github.com/PRMS-magnet/luau-run/blob/9e23ba528842198b3d884fefc81f01d97cdaa538/README.md#L9)) | Studio hidden, "nothing installed into it" | Jest, and plain scripts |
| jestir (revvy02 `ccad4c2`) | "your current Studio session, via Roblox Cloud execution, or by opening a new place file" ([README.md#L3](https://github.com/revvy02/jestir/blob/ccad4c28a214176b4acb7b9481d2870a1c86ae91/README.md#L3)) | through rodeo | jest-lua |
| rodeo (revvy02 `5a4d447`) | "a CLI for Roblox Studio, with access to the full Studio runtime", or without Studio on ree, an emulated engine ([README.md#L10](https://github.com/revvy02/rodeo/blob/5a4d44768065f4d45800648c7629485d2111cd04/README.md#L10), [#L17](https://github.com/revvy02/rodeo/blob/5a4d44768065f4d45800648c7629485d2111cd04/README.md#L17)) | a running Studio and its plugin | any Luau |

None was run here. The Studio routes need Studio. The two Open Cloud routes write a new version of the place on each run, which on the test place would replace what the owner saved there.

## Formatting (pain 30)

Corpus F: up to 2,500 lines from each of 148 licensed games and libraries in the collection, 2,253 files, 252,031 lines ([bench/tools-corpus.py](bench/tools-corpus.py)). 13 of the files do not compile with Luau 0.750 as they are; they count only where a tool changed them. Each tool runs with its defaults, told the files are Luau where it asks.

| Tool | Time | Changed | Would not format (of which valid Luau) | Broken | Other bytecode | Changed by a second run |
|---|---|---|---|---|---|---|
| larvae 0.11.0 | 190 ms | 1,514 | 32 (20) | 0 | 0 | 0 |
| breathers 0.6.7, `-l luau` | 869 ms | 1,400 | 4 (0) | 0 | 0 | 0 |
| instar 0.2.8 | 1,893 ms | 1,276 | 5 (1) | 0 | 47, all lines moved | 2 |
| StyLua 2.7.0, `--syntax luau` | 4,082 ms | 807 | 12 (2) | 0 | 0 | 10 |

Without being told, an earlier run: StyLua broke 1 file and would not format 52 (41 valid Luau); breathers would not format 243 (238 valid Luau), because it reads a `.lua` file as Lua 5.x.

What each does, at its source:

- larvae: "formatting would drop the comment {text:?}, so the file was left alone" ([fmt/mod.rs#L194](https://github.com/larvae-luau/larvae/blob/f0b2e41a92d9d50c304016d3393e3fb90a220c8f/crates/larvae/src/fmt/mod.rs#L194)). That is 20 of its 32 refusals. The other 12 don't parse, among them `.d.luau` declaration files, which are not Luau programs.
- StyLua: the default syntax is `All`, "Parse all syntax versions at the same time" ([lib.rs#L24-L29](https://github.com/JohnnyMorganz/StyLua/blob/5b8e3eb3b415b312bab9d185a05b7deffc859c9f/src/lib.rs#L24-L29)), so Lua 5.3's `<<` wins over Luau's `f<<T>>()`. That form has been live on Roblox since release 702, 2025-12-09 ([platform/luau.md](../platform/luau.md), line 40). The project whose file broke, VoidSentryUltimate, sets `syntax = "luau"` in its own `stylua.toml`. Told Luau, StyLua still would not read an attribute with arguments (`@[deprecated {use = "..."}]`) or a `\z` in a template string. Of the 10 files that change again, the first run lays out something one way and the second another: a long function type in 5, a long call or expression in 2, a `,` or `;` the first run left alone on a line in 2, and comments inside `typeof(...)` in TopbarPlus's `Types.lua`.
- breathers: "adds blank lines around control flow, blocks, and multiline statements", and nothing else; it picks the language by extension, `"lua" => Some(Self::Lua)` ([language.rs#L31](https://github.com/0hirume/breathers/blob/9be36b90fe92af9ef522b1e386956d8bfff44bc2/src/languages/language.rs#L31)).
- instar: imports compare by kind first and only then by the chosen order, and the default order is `Preserve` ([imports.rs#L251-L266](https://github.com/instar-luau/instar/blob/45bc679e14117db78d3a829702d833bc78ce1ca7/crates/core/src/format/imports.rs#L251-L266), [format.rs#L135-L142](https://github.com/instar-luau/instar/blob/45bc679e14117db78d3a829702d833bc78ce1ca7/crates/core/src/settings/format.rs#L135-L142)). So even "preserve" puts services before `require`s and both before fields. In OnyxUI's `Badge.luau`:

```lua
-- before
local Themer = require(OnyxUI.Themer)

local Children = Fusion.Children

local Frame = require(script.Parent.Frame)
local IconText = require(script.Parent.IconText)

-- after instar
local Themer = require(OnyxUI.Themer)

local Frame = require(script.Parent.Frame)
local IconText = require(script.Parent.IconText)

local Children = Fusion.Children
```

A `require` runs its module the first time, so moving one above or below other lines can change what happens; here it changes nothing a game would see. Its one refusal of valid Luau is "internal error: Formatter changed comment attachment", its own guard. The 2 files that change again are react-lua's test matchers.

The other two under formatting and lints, not run: lints (coconut-crew `9b7c3a2`), "a set of sensible lute-based lints for Luau", and biome-plugin-roblox-ts (StephenSHorton `820f589`), roblox-ts's ESLint rules ported to Biome, for TypeScript. Lints come with types and checks (pains 1, 2, 3, 10, 11), timed against Selene and luau-lsp on planted mistakes.

## Kits: one command for the whole set (pain 30)

| Tool | What it sets up | Built on |
|---|---|---|
| rblx_dev (Ranoobaba `3ce0588`) | "Rojo, Wally, Selene, StyLua, git, CI/CD, and working game code" in one command | the existing tools |
| luumen (stackfox-labs `ee02a2e`) | "a unified CLI for Luau development": `luu create --template rojo-wally`, `luu add rojo` | Wally, Rojo, Selene, StyLua, Lune, Lute; Go |
| crater (TheExeDEV `59680b8`) | "A project manager for Luau and Roblox": packages from a registry kept in a GitHub repository, pinned tools, `crater dev` runs Rojo, `crater audit` checks packages | C# on .NET 10 |
| rose (teamfireworks `c91c40d`) | a monorepo toolchain: workspace members, alias requires, "sourcemap-based change watching" | Luau |
| aya (coconut-crew `6f5fc6f`) | a design for workspaces, packages and targets, with `build.luau` as "equivalent of build.rs" | Luau, early |
| Pyjamas (Crazyblox `1a297b2`) | "A lightweight project spec" so a Luau project builds on any platform | a spec |
| Phoenix-CLI (PhoenixEntertainment `5287270`) | deploys games as code, made because mantle "is no longer maintained" | Luau |
| rokit (rojo-rbx `c8f2799`) | "Next-generation toolchain manager": installs the tools a project lists, each at its version, and reads Foreman's and Aftman's lists | Rust |
| atdasu/rojo (`60fa17f`), roblox-game-boilerplate (frrazer `d389bbd`) | templates: a game laid out for Rojo, Rokit, Wally and Lune | templates |

None was run: the point of each is setup, not speed, and the tools they set up are timed here or in the next note. rblx_dev, luumen, rokit and the two templates set up the same separate tools, each with its own config file; crater brings its own package registry and still runs Rojo.

## Deploying, assets and Open Cloud (pain 35, "check it in CI")

| Tool | What it does |
|---|---|
| bedrock (christopher-buss `22e075d`) | infrastructure as code for Roblox: an experience's places, products and settings described in TypeScript and applied |
| rbxcloud (Sleitnick `251d8c4`) | a Rust CLI and library over the Open Cloud APIs |
| cirrus (memorycode `0287d43`) | a Lune library over Open Cloud |
| rbxsync (dev-bap `5e900ee`) | syncs products and passes from a config to Roblox, with a lockfile and a generated Luau module |
| RbxProducts (keeptheluck `e69a04c`) | game passes and developer products from a JSON file |
| asphalt (jackTabsCode `fb5a0ae`), tungsten (pwnwrkz `f60861d`, GPL), assetman (Ransomwave `63c2290`), rebar (savruun `91efb2c`) | upload images, sounds and models and give code their ids; tungsten also packs spritesheets and normalizes audio |

None was run: each writes to the owner's experience or uploads assets.

## Studio for coding agents

Tripwire (aliboIly `a3186ce`, an MCP server over Studio and Open Cloud, with "tests-as-code headlessly in the real engine"), robloxstudio-mcp (Chrrxs `232acbb`) and puppetblox (lewisakura `d390550`, "inspired by Puppeteer") drive Studio from outside. They need Studio; not run.

## Editors and helpers

rojo-schema (0hirume `6f4bcd1`): JSON Schema for Rojo's project files. RBX-Fileview (Barocena `54de3a8`): "Human-readable, diff-friendly dumper for Roblox place and model files", the job `tools-dump.luau` does here with Lune. rbx_rojo_obj.nvim (iWECHAMPIONSi `0c43f62`): makes Roblox objects in a Rojo project from Neovim. verde (dvitash `e84ac6f`): Studio's explorer and properties inside VS Code. rojo-runner (teckhoff `1eea46e`): Rojo run settings for JetBrains IDEs. darklua (seaofvoices `83a3a9d`): rewrites Luau by rules, for example requires by path into Roblox requires, and bundles. wax (latte-soft `9101ac5`): bundles a project into one script, run as Roblox models would be. rbxtsc-rs (michaelmitchell-bit `c43a4f5`): roblox-ts's compiler rewritten in Rust. None makes a place or runs tests; not run.

## Reliability

Lines are code in the tool's main language, without blank lines, comments and vendored folders. Tests are test functions in Rust, Go and C#, and `it(`, `test(` and `bench(` calls under test folders elsewhere, in any language. A snapshot suite counts once however many files it covers: StyLua checks 428 Luau files against 429 snapshots, instar 262 files, breathers 101, larvae 76. Printed by `python3 research/scripts/reliability.py --any-language /tmp/rc/repos` with the projects in this order.

| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|---|
| [argon-rbx/argon](https://github.com/argon-rbx/argon) | Rust | 11,683 | 102 | Apache-2.0 | 2026-05-18 | 21 | 10 | 46 of 676 | yes |  |  |
| [LithHash/Fuse](https://github.com/LithHash/Fuse) | Rust | 1,702 | 14 | MPL-2.0 | 2026-06-13 | 8 | 1 | 1 of 7 | no |  |  |
| [LDGerrits/rogen](https://github.com/LDGerrits/rogen) | TypeScript | 57,565 | 5,497 | MIT | 2026-12-14 | 3,095 | 4 | 275 of 2451 | yes |  |  |
| [murdealtax/vake](https://github.com/murdealtax/vake) | Rust | 1,132 | 0 | MIT | 2025-06-19 | 0 | 1 | 0 of 31 | none |  |  |
| [ffrostfall/rmake](https://github.com/ffrostfall/rmake) | Luau | 1,279 | 0 | MIT | 2025-10-13 | 0 | 2 | 4 of 26 | yes |  |  |
| [josephh310/rojo-tools](https://github.com/josephh310/rojo-tools) | Luau | 350 | 0 | MIT | 2026-04-14 | 22 | 1 | 0 of 22 | none |  |  |
| [Ransomwave/azul](https://github.com/Ransomwave/azul) | TypeScript | 6,894 | 81 | GPL | 2026-11-04 | 461 | 12 | 148 of 462 | no |  |  |
| [devmarissa/rbxsync](https://github.com/devmarissa/rbxsync) | Rust | 15,958 | 178 | Its own | 2026-07-25 | 396 | 4 | 73 of 389 | yes |  |  |
| [conception-world/Yeet](https://github.com/conception-world/Yeet) | Rust | 12,750 | 265 | None | 2026-09-17 | 98 | 2 | 31 of 88 | yes |  |  |
| [jerr3n/verde](https://github.com/jerr3n/verde) | Go | 5,986 | 298 | MPL-2.0 | 2026-11-09 | 25 | 1 | 0 of 23 | none |  |  |
| [Jianbe-03/SilkDiff](https://github.com/Jianbe-03/SilkDiff) | Python | 7,490 | 0 | None | 2026-08-28 | 32 | 2 | 7 of 32 | yes |  |  |
| [spomge/Switchy](https://github.com/spomge/Switchy) | Zig | 398 | 0 | None | 2025-10-16 | 0 | 4 | 0 of 14 | none |  |  |
| [Wharkk/RoGit](https://github.com/Wharkk/RoGit) | Luau | 6,314 | 0 | MIT | 2026-11-25 | 26 | 1 | 0 of 26 | none | deprecated |  |
| [Proscled/rogit](https://github.com/Proscled/rogit) | Rust | 5,437 | 54 | MPL-2.0 | 2026-11-02 | 35 | 1 | 2 of 35 | yes |  |  |
| [argon-rbx/argon-roblox](https://github.com/argon-rbx/argon-roblox) | Luau | 7,617 | 0 | Apache-2.0 | 2026-05-21 | 14 | 6 | 44 of 167 | no |  |  |
| [v-champion/nexus-sync](https://github.com/v-champion/nexus-sync) | Luau | 1,187 | 1 | MIT | 2025-05-23 | 0 | 3 | 3 of 37 | none |  |  |
| [lClayk/Rojo-Manager](https://github.com/lClayk/Rojo-Manager) | Rust | 27,079 | 139 | GPL | 2026-12-07 | 65 | 1 | 5 of 63 | yes |  |  |
| [qflen/rojohub](https://github.com/qflen/rojohub) | Rust | 5,413 | 75 | MIT | 2026-10-29 | 3 | 1 | 0 of 3 | yes |  |  |
| [christopher-buss/jest-roblox-cli](https://github.com/christopher-buss/jest-roblox-cli) | TypeScript | 32,809 | 4,720 | MIT | 2026-12-14 | 768 | 3 | 218 of 766 | yes |  |  |
| [white-dragon-core/test-cloud-testez](https://github.com/white-dragon-core/test-cloud-testez) | Luau | 2,463 | 241 | None; package.json says MIT | 2026-05-13 | 3 | 3 | 8 of 32 | yes |  | 196 |
| [PRMS-magnet/luau-run](https://github.com/PRMS-magnet/luau-run) | TypeScript | 83,926 | 4,027 | MIT | 2026-10-25 | 2 | 1 | 0 of 2 | none |  |  |
| [revvy02/jestir](https://github.com/revvy02/jestir) | Luau | 776 | 0 | None | 2025-11-24 | 0 | 1 | 2 of 28 | yes |  |  |
| [revvy02/rodeo](https://github.com/revvy02/rodeo) | Luau | 37,127 | 627 | MIT | 2026-12-07 | 435 | 2 | 47 of 526 | yes |  |  |
| [Ranoobaba/rblx_dev](https://github.com/Ranoobaba/rblx_dev) | Luau | 1,663 | 17 | MIT | 2026-04-10 | 17 | 2 | 3 of 16 | yes |  |  |
| [stackfox-labs/luumen](https://github.com/stackfox-labs/luumen) | Go | 8,019 | 125 | MIT | 2026-04-24 | 31 | 3 | 3 of 30 | yes |  |  |
| [TheExeDEV/crater](https://github.com/TheExeDEV/crater) | C# | 20,317 | 151 | MIT | 2026-11-26 | 148 | 1 | 0 of 148 | yes | deprecated |  |
| [teamfireworks/rose](https://github.com/teamfireworks/rose) | Luau | 3,583 | 0 | MIT | 2026-06-29 | 27 | 2 | 4 of 27 | yes |  |  |
| [coconut-crew/aya](https://github.com/coconut-crew/aya) | Luau | 5,028 | 0 | MIT | 2026-12-12 | 83 | 4 | 9 of 81 | yes |  |  |
| [Crazyblox/Pyjamas](https://github.com/Crazyblox/Pyjamas) | Luau | 792 | 0 | MPL-2.0 | 2026-02-17 | 33 | 3 | 0 of 41 | none |  |  |
| [PhoenixEntertainment/Phoenix-CLI](https://github.com/PhoenixEntertainment/Phoenix-CLI) | Luau | 1,046 | 0 | None | 2026-10-26 | 31 | 1 | 2 of 27 | no | no longer maintained |  |
| [rojo-rbx/rokit](https://github.com/rojo-rbx/rokit) | Rust | 6,055 | 55 | MIT | 2026-09-27 | 2 | 22 | 5 of 390 | yes |  |  |
| [atdasu/rojo](https://github.com/atdasu/rojo) | Luau | 361 | 0 | MIT | 2026-10-07 | 4 | 1 | 0 of 4 | yes |  |  |
| [frrazer/roblox-game-boilerplate](https://github.com/frrazer/roblox-game-boilerplate) | Luau | 2,967 | 0 | Unlicense | 2026-10-08 | 4 | 1 | 0 of 4 | none |  |  |
| [JohnnyMorganz/StyLua](https://github.com/JohnnyMorganz/StyLua) | Rust | 13,529 | 236 | MPL-2.0 | 2026-12-13 | 92 | 66 | 133 of 945 | yes |  |  |
| [larvae-luau/larvae](https://github.com/larvae-luau/larvae) | Rust | 43,325 | 1,717 | MIT | 2026-12-08 | 241 | 5 | 6 of 235 | yes |  |  |
| [0hirume/breathers](https://github.com/0hirume/breathers) | Rust | 4,034 | 0 | None; Cargo.toml says MIT | 2026-11-24 | 107 | 2 | 8 of 107 | yes |  |  |
| [instar-luau/instar](https://github.com/instar-luau/instar) | Rust | 30,231 | 11 | MIT | 2026-12-08 | 478 | 3 | 15 of 478 | no |  |  |
| [coconut-crew/lints](https://github.com/coconut-crew/lints) | Luau | 3,602 | 0 | MIT | 2026-11-03 | 29 | 1 | 2 of 29 | yes |  |  |
| [StephenSHorton/biome-plugin-roblox-ts](https://github.com/StephenSHorton/biome-plugin-roblox-ts) | none | 0 | 1 | MIT | 2026-08-14 | 19 | 3 | 8 of 50 | no |  | 61 |
| [christopher-buss/bedrock](https://github.com/christopher-buss/bedrock) | TypeScript | 3,206 | 72 | MIT | 2026-12-14 | 717 | 3 | 94 of 767 | yes |  |  |
| [Sleitnick/rbxcloud](https://github.com/Sleitnick/rbxcloud) | Rust | 5,792 | 0 | MIT | 2025-03-23 | 0 | 7 | 3 of 202 | yes |  |  |
| [memorycode/cirrus](https://github.com/memorycode/cirrus) | Luau | 393 | 0 | Apache-2.0 | 2026-05-19 | 1 | 2 | 0 of 10 | none |  |  |
| [dev-bap/rbxsync](https://github.com/dev-bap/rbxsync) | Rust | 3,558 | 79 | MIT | 2026-11-28 | 23 | 2 | 0 of 23 | yes |  |  |
| [keeptheluck/RbxProducts](https://github.com/keeptheluck/RbxProducts) | JavaScript | 656 | 0 | None; package.json says MIT | 2025-12-17 | 6 | 2 | 2 of 5 | none |  |  |
| [jackTabsCode/asphalt](https://github.com/jackTabsCode/asphalt) | Rust | 1,908 | 17 | MIT | 2026-07-13 | 34 | 18 | 2 of 363 | yes |  |  |
| [pwnwrkz/tungsten](https://github.com/pwnwrkz/tungsten) | Rust | 8,706 | 119 | GPL | 2026-10-25 | 204 | 5 | 2 of 187 | yes |  |  |
| [Ransomwave/assetman](https://github.com/Ransomwave/assetman) | TypeScript | 1,870 | 31 | MIT | 2026-12-14 | 18 | 1 | 2 of 13 | none |  |  |
| [savruun/rebar-rbx](https://github.com/savruun/rebar-rbx) | Rust | 5,337 | 64 | MIT | 2026-12-07 | 14 | 1 | 0 of 14 | yes |  |  |
| [aliboIly/Tripwire](https://github.com/aliboIly/Tripwire) | Rust | 5,980 | 29 | MIT | 2026-08-24 | 53 | 1 | 9 of 53 | yes |  |  |
| [Chrrxs/robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp) | Luau | 103,370 | 4 | MIT | 2026-12-13 | 214 | 14 | 77 of 201 | yes |  |  |
| [lewisakura/puppetblox](https://github.com/lewisakura/puppetblox) | TypeScript | 581 | 0 | MPL-2.0 | 2026-11-29 | 9 | 1 | 2 of 9 | none |  |  |
| [0hirume/rojo-schema](https://github.com/0hirume/rojo-schema) | Rust | 4,788 | 5 | None; Cargo.toml says MIT OR Apache-2.0 | 2026-10-28 | 72 | 3 | 9 of 72 | yes |  |  |
| [Barocena/RBX-Fileview](https://github.com/Barocena/RBX-Fileview) | TypeScript | 2,302 | 17 | None | 2026-07-02 | 34 | 1 | 7 of 34 | no |  |  |
| [iWECHAMPIONSi/rbx_rojo_obj.nvim](https://github.com/iWECHAMPIONSi/rbx_rojo_obj.nvim) | Luau | 5,192 | 0 | MIT | 2026-11-05 | 75 | 2 | 18 of 72 | none |  |  |
| [dvitash/verde](https://github.com/dvitash/verde) | JavaScript | 6,854 | 0 | None | 2026-07-10 | 158 | 5 | 36 of 145 | no |  |  |
| [teckhoff/rojo-runner](https://github.com/teckhoff/rojo-runner) | none | 0 | 0 | MIT | 2026-08-06 | 10 | 2 | 0 of 9 | none |  |  |
| [seaofvoices/darklua](https://github.com/seaofvoices/darklua) | Rust | 43,349 | 675 | MIT | 2026-07-13 | 14 | 10 | 11 of 197 | yes |  |  |
| [latte-soft/wax](https://github.com/latte-soft/wax) | Luau | 8,075 | 0 | MIT | 2025-10-17 | 0 | 2 | 16 of 135 | none |  |  |
| [michaelmitchell-bit/rbxtsc-rs](https://github.com/michaelmitchell-bit/rbxtsc-rs) | Rust | 26,328 | 18 | MIT | 2026-11-29 | 5 | 2 | 0 of 5 | yes |  |  |

Two notices are false matches: crater's README speaks of packages' "deprecated versions", and Phoenix-CLI's says mantle is "no longer maintained". RoGit's is real: it is to be archived for a CLI.

## So

- **`rivet place` keeps Rojo's tree.** It built through the Rojo stand-in when this was read, and Argon agrees with Rojo line for line on 3,208 Instances. Since PR 40 `rivet` writes the place itself, in the same tree: the server's scripts in `ServerScriptService.Rivet`, the client's in `StarterPlayer.StarterPlayerScripts.Rivet`. Fuse's `RunContext` scripts would run in places a Rojo-built game's scripts don't; Rivet should not copy that.
- **Build time is not a reason to own the build.** All three tools take under a fifth of a second for 266,874 lines. The reason is pain 35 itself: one command, from source, with no tool to install.
- **`rivet fmt` should meet larvae's bar:** refuse rather than drop a comment, never move a line, and give the same result on a second run. The check used here (same bytecode before and after) would also fit `rivet fmt`: the Luau built from a Rivet file before and after formatting should be the same.
- **`rivet test` on Roblox keeps running in the place as it is.** The two Open Cloud test runners upload a new version of the place on every run; ours saves nothing, and the owner's test place stays as they left it.
- **Sync is plan step 8's, and Script Sync is enough for it.** Every sync tool above needs Studio and a plugin, and they disagree on which side is the truth. Rivet writes only `Script`, `LocalScript`, `ModuleScript` and `Folder`, which are exactly the four classes Studio Script Sync carries ([platform/roblox.md](../platform/roblox.md)). Since PR 40, `rivet dev` rebuilds on each save into `build/studio/`, which Script Sync mirrors into Studio, with no plugin of Rivet's own ([compiler/README.md](../compiler/README.md), "`rivet dev`").
