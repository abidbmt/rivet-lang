# Every project in the collection that answers a pain

Written by `research/scripts/census.py` on 2026-12-14. Each of the 1,046 cloned repositories and 353 npm packages with no repository (research/pains/README.md, "What was counted") was read for what it is for, from its README, its manifest and, where those said too little, its code. A project is listed under a pain when answering that pain is what it is for, or one of the things it is for: a cleanup bag answers pain 18, a library that only uses one does not. The sorting is in [census.tsv](census.tsv), by hand; 762 projects answer at least one pain. The comparisons of design, speed and reliability are in the notes named in [README.md](README.md).

Columns: **lines** of code and of tests (Luau and TypeScript, tests in paths with `spec`, `test` or `bench`); **last** commit; **year**, commits in the year before 2026-12-14; **authors**; **fixes**, bug-fix commits of all commits (research/pains, "How each number is made"); **CI**, whether a GitHub workflow runs tests (yes), runs only other checks (no), or there is none (—); **notice**, the README or npm saying it is archived, deprecated or unmaintained; **npm**, downloads a month on 2026-12-13. An npm package with no repository has its newest version and publish date instead.


## 35. No official build, test or CI command

22 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [white-dragon-core/test-cloud-testez](https://github.com/white-dragon-core/test-cloud-testez) | tool | 565 | 2,653 | None; package.json says MIT | 2026-05-13 | 3 | 3 | 8 of 32 | yes |  | 196 | Roblox Cloud TestEZ 测试工具 在 Roblox Cloud 环境中运行 TestEZ 测试的轻量级工具 内置 TestEZ，无需外部依赖。 🎯 核心特性 ✅ 内置 TestEZ 无需 Wally 或 … |
| [christopher-buss/bedrock](https://github.com/christopher-buss/bedrock) | tool | 53,463 | 154,123 | MIT | 2026-12-14 | 717 | 3 | 94 of 767 | yes |  |  | Bedrock Bedrock is an Infrastructure as Code (IaC) tool for Roblox. You describe your experience in a config f… |
| [christopher-buss/jest-roblox-cli](https://github.com/christopher-buss/jest-roblox-cli) | tool | 46,423 | 119,699 | MIT | 2026-12-14 | 768 | 3 | 218 of 766 | yes |  |  | jest roblox cli @isentinel/jest roblox is a package used to run roblox ts and Luau tests inside Roblox and get… |
| [Chrrxs/robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp) | tool | 38,207 | 30,193 | MIT | 2026-12-13 | 214 | 14 | 77 of 201 | yes |  |  | Roblox Studio MCP Connect your coding agent directly to Roblox Studio. It can edit places, run Luau in live se… |
| [revvy02/rodeo](https://github.com/revvy02/rodeo) | tool | 33,599 | 6,495 | MIT | 2026-12-07 | 435 | 2 | 47 of 526 | yes |  |  | rodeo rodeo is a CLI for Roblox Studio, with access to the full Studio runtime plus a standard library for the… |
| [latte-soft/wax](https://github.com/latte-soft/wax) | library | 8,010 | 120 | MIT | 2025-10-17 | 0 | 2 | 16 of 135 | — |  |  | [stars]: https://github.com/latte soft/wax/stargazers [license]: https://github.com/latte soft/wax/blob/master… |
| [coconut-crew/aya](https://github.com/coconut-crew/aya) | tool | 4,915 | 2,004 | MIT | 2026-12-12 | 83 | 4 | 9 of 81 | yes |  |  | aya package design build.luau equivalent of build.rs Workspace the thing u actually work in / edit code in, th… |
| [aliboIly/Tripwire](https://github.com/aliboIly/Tripwire) | tool | 1,820 | 206 | MIT | 2026-08-24 | 53 | 1 | 9 of 53 | yes |  |  | Tripwire made by alibolly An MCP server that gives an AI coding agent real control of Roblox Studio and Roblox… |
| [Ranoobaba/rblx_dev](https://github.com/Ranoobaba/rblx_dev) | tool | 1,663 | 16 | MIT | 2026-04-10 | 17 | 2 | 3 of 16 | yes |  |  | rblx dev Professional Roblox development in one command. Stop configuring Rojo, Wally, Selene, StyLua, and Git… |
| [ffrostfall/rmake](https://github.com/ffrostfall/rmake) | tool | 821 | 0 | MIT | 2025-10-13 | 0 | 2 | 4 of 26 | yes |  |  | rmake Streamlined fully managed Rojo Example: |
| [revvy02/jestir](https://github.com/revvy02/jestir) | tool | 772 | 0 | None | 2025-11-24 | 0 | 1 | 2 of 28 | yes |  |  | jest rodeo CLI companion for jest luau. Run your tests in your current Studio session, via Roblox Cloud execut… |
| [PRMS-magnet/luau-run](https://github.com/PRMS-magnet/luau-run) | tool | 593 | 702 | MIT | 2026-10-25 | 2 | 1 | 0 of 2 | — |  |  | Luau Run Luau and Roblox test runner Started: 2026 07 25 Last major update: 2026 10 15 Last updated: 2026 10 2… |
| [lewisakura/puppetblox](https://github.com/lewisakura/puppetblox) | tool | 378 | 0 | MPL-2.0 | 2026-11-29 | 9 | 1 | 2 of 9 | — |  |  | Puppetblox A JavaScript library inspired by Puppeteer that provides a high level API for controlling Roblox St… |
| [memorycode/cirrus](https://github.com/memorycode/cirrus) | tool | 371 | 22 | Apache-2.0 | 2026-05-19 | 1 | 2 | 0 of 10 | — |  |  | Cirrus Cirrus is a Luau (Lune) library for interacting with Roblox's Open Cloud. [!WARNING] The API is unstabl… |
| [josephh310/rojo-tools](https://github.com/josephh310/rojo-tools) | tool | 332 | 0 | MIT | 2026-04-14 | 22 | 1 | 0 of 22 | — |  |  | rojo tools A collection of Lune scripts for managing Roblox places with Rojo. These scripts automate common wo… |
| [stackfox-labs/luumen](https://github.com/stackfox-labs/luumen) | tool | 14 | 0 | MIT | 2026-04-24 | 31 | 3 | 3 of 30 | yes |  |  | Luumen Luumen is a unified CLI for Luau development. It provides one command surface for common project workfl… |
| [dev-bap/rbxsync](https://github.com/dev-bap/rbxsync) | tool | 0 | 0 | MIT | 2026-11-28 | 23 | 2 | 0 of 23 | yes |  |  | rbxsync Declaratively manage Roblox game passes, badges, and developer products from a single TOML config file… |
| [keeptheluck/RbxProducts](https://github.com/keeptheluck/RbxProducts) | tool | 0 | 0 | None; package.json says MIT | 2025-12-17 | 6 | 2 | 2 of 5 | — |  |  | 🔱 RBXProducts RBXProducts is a high performance CLI tool for Roblox developers to manage Gamepasses and Develo… |
| [michaelmitchell-bit/rbxtsc-rs](https://github.com/michaelmitchell-bit/rbxtsc-rs) | tool | 0 | 1,157 | MIT | 2026-11-29 | 5 | 2 | 0 of 5 | yes |  |  | rbxtsc rs Inspired by tsc rs. Motivations I noticed my agents would make a change, build 30 seconds later see … |
| [murdealtax/vake](https://github.com/murdealtax/vake) | tool | 0 | 0 | MIT | 2025-06-19 | 0 | 1 | 0 of 31 | — |  |  | Vake is an unopinionated build system written in Rust to build and sync projects to Roblox Studio. It allows y… |
| [seaofvoices/darklua](https://github.com/seaofvoices/darklua) | tool | 0 | 591 | MIT | 2026-07-13 | 14 | 10 | 11 of 197 | yes |  |  | darklua Transform Lua 5.1 and Roblox Luau code using configurable rules. Documentation Visit https://darklua.c… |
| [Sleitnick/rbxcloud](https://github.com/Sleitnick/rbxcloud) | tool | 0 | 0 | MIT | 2025-03-23 | 0 | 7 | 3 of 202 | yes |  |  | Roblox Open Cloud CLI &emsp; The rbxcloud CLI lets developers easily communicate with the Roblox Open Cloud AP… |

## 1. Unexpected nil

10 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Dionysusnu/rbxts-rust-classes](https://github.com/Dionysusnu/rbxts-rust-classes) | library | 1,607 | 668 | MPL-2.0 | 2024-09-19 | 0 | 3 | 42 of 232 | yes |  | 633 | @rbxts/rust classes Typescript implementations of Rust's std types Currently includes: Option\ Result\ Vec\ It… |
| [Bytebit-Org/roblox-StrictMap](https://github.com/Bytebit-Org/roblox-StrictMap) | library | 83 | 286 | MIT | 2022-04-05 | 0 | 1 | 1 of 10 | yes |  | 79 | Strict Map Strict Map is a simple class that looks like a regular map but that throws if indexed by a missing … |
| [Bytebit-Org/roblox-Must](https://github.com/Bytebit-Org/roblox-Must) | library | 7 | 12 | MIT | 2022-04-05 | 0 | 1 | 1 of 12 | yes |  | 76 | Must Must is just a simple function that errors out if the argument is nil / undefined. Installation roblox ts… |
| [Axzurey/oxalate](https://github.com/Axzurey/oxalate) | library | 429 | 0 | None; package.json says ISC | 2025-04-25 | 0 | 1 | 0 of 4 | — |  | 61 | A roblox ts library to streamline working with data |
| [@rbxts/libopen-maybe](https://www.npmjs.com/package/@rbxts/libopen-maybe) | library |  |  |  | 2025-03-03 (1.0.0) |  |  |  |  |  | 45 | LibOpen's Maybe |
| [noahwillcrow/roblox-ts_default-map](https://github.com/noahwillcrow/roblox-ts_default-map) | library | 44 | 164 | MIT | 2026-01-24 | 3 | 1 | 0 of 3 | — |  | 31 | @rbxts/default map A roblox ts Map wrapper that automatically creates default values for missing keys. Feature… |
| [@rbxts/fp-source](https://www.npmjs.com/package/@rbxts/fp-source) | library |  |  |  | 2026-09-07 (0.1.0) |  |  |  |  |  | 29 | Practical, lightweight functional programming primitives for roblox-ts. |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [lukadev-0/util.luau](https://github.com/lukadev-0/util.luau) | library | 1,244 | 1,372 | MIT | 2025-09-03 | 0 | 3 | 9 of 90 | yes |  |  | util.luau A collection of useful utilities for Luau. util.luau is a collection of type safe utilities for Luau… |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |

## 30. Tooling is a kit put together by hand

21 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [StephenSHorton/biome-plugin-roblox-ts](https://github.com/StephenSHorton/biome-plugin-roblox-ts) | tool | 0 | 452 | MIT | 2026-08-14 | 19 | 3 | 8 of 50 | no |  | 61 | @rbxts/biome plugin roblox ts A port of eslint plugin roblox ts to Biome for roblox ts projects. Rules are wri… |
| [teamfireworks/rose](https://github.com/teamfireworks/rose) | tool | 3,346 | 0 | MIT | 2026-06-29 | 27 | 2 | 4 of 27 | yes |  |  | Rose is a next generation Roblox monorepository toolchain handling: Workspace members and dependencies Alias t… |
| [coconut-crew/lints](https://github.com/coconut-crew/lints) | tool | 3,203 | 0 | MIT | 2026-11-03 | 29 | 1 | 2 of 29 | yes |  |  | Lints a set of sensible lute based lints for Luau, Roblox, and specific tooling. These are not currently publi… |
| [frrazer/roblox-game-boilerplate](https://github.com/frrazer/roblox-game-boilerplate) | game | 2,977 | 0 | Unlicense | 2026-10-08 | 4 | 1 | 0 of 4 | — |  |  | Frazer's Game Boilerplate I made this boilerplate/template because I'm tired of people not using AI correctly … |
| [Ranoobaba/rblx_dev](https://github.com/Ranoobaba/rblx_dev) | tool | 1,663 | 16 | MIT | 2026-04-10 | 17 | 2 | 3 of 16 | yes |  |  | rblx dev Professional Roblox development in one command. Stop configuring Rojo, Wally, Selene, StyLua, and Git… |
| [PhoenixEntertainment/Phoenix-CLI](https://github.com/PhoenixEntertainment/Phoenix-CLI) | tool | 1,033 | 227 | None | 2026-10-26 | 31 | 1 | 2 of 27 | no | no longer maintained |  | Phoenix CLI CLI tool to make the development of system packages and games easier 🐉 HERE BE DRAGONS 🐉 This tool… |
| [ffrostfall/rmake](https://github.com/ffrostfall/rmake) | tool | 821 | 0 | MIT | 2025-10-13 | 0 | 2 | 4 of 26 | yes |  |  | rmake Streamlined fully managed Rojo Example: |
| [Crazyblox/Pyjamas](https://github.com/Crazyblox/Pyjamas) | tool | 468 | 0 | MPL-2.0 | 2026-02-17 | 33 | 3 | 0 of 41 | — |  |  | A lightweight project spec that enables Luau projects to be created in a platform agnostic manner. By reducing… |
| [atdasu/rojo](https://github.com/atdasu/rojo) | game | 329 | 153 | MIT | 2026-10-07 | 4 | 1 | 0 of 4 | yes |  |  | StarterGame A Roblox game template built with Luau, Rojo, Rokit, Wally and Lune. There is no Node.js or compil… |
| [Ransomwave/assetman](https://github.com/Ransomwave/assetman) | tool | 315 | 0 | MIT | 2026-12-14 | 18 | 1 | 2 of 13 | — |  |  | assetman To the rescue of your local assets! Assetman is a command line asset manager for Roblox inspired by A… |
| [TheExeDEV/crater](https://github.com/TheExeDEV/crater) | tool | 22 | 0 | MIT | 2026-11-26 | 148 | 1 | 0 of 148 | yes | deprecated |  | crater If you can support author: Place A project manager for Luau and Roblox, written in C on .NET 10. One cr… |
| [stackfox-labs/luumen](https://github.com/stackfox-labs/luumen) | tool | 14 | 0 | MIT | 2026-04-24 | 31 | 3 | 3 of 30 | yes |  |  | Luumen Luumen is a unified CLI for Luau development. It provides one command surface for common project workfl… |
| [0hirume/breathers](https://github.com/0hirume/breathers) | tool | 0 | 155 | None; Cargo.toml says MIT | 2026-11-24 | 107 | 2 | 8 of 107 | yes |  |  | breathers breathers adds blank lines around control flow, blocks, and multiline statements. Example Before: Af… |
| [instar-luau/instar](https://github.com/instar-luau/instar) | tool | 0 | 1,427 | MIT | 2026-12-08 | 478 | 3 | 15 of 478 | no |  |  | Instar Type checking, formatting, linting, and a language server for Luau , with Roblox support. Why Instar? O… |
| [jackTabsCode/asphalt](https://github.com/jackTabsCode/asphalt) | tool | 0 | 0 | MIT | 2026-07-13 | 34 | 18 | 2 of 363 | yes |  |  | Asphalt Asphalt is a command line tool used to upload assets to Roblox and easily reference them in code. It's… |
| [JohnnyMorganz/StyLua](https://github.com/JohnnyMorganz/StyLua) | tool | 0 | 7,033 | MPL-2.0 | 2026-12-13 | 92 | 66 | 133 of 945 | yes |  |  | StyLua A deterministic code formatter for Lua 5.1, 5.2, 5.3, 5.4, LuaJIT, Luau and CfxLua/FiveM Lua, built usi… |
| [larvae-luau/larvae](https://github.com/larvae-luau/larvae) | tool | 0 | 6,120 | MIT | 2026-12-08 | 241 | 5 | 6 of 235 | yes |  |  | larvae Format, lint, and ship Luau. One parallel Rust binary. Requires that cannot break, style that cannot dr… |
| [pwnwrkz/tungsten](https://github.com/pwnwrkz/tungsten) | tool | 0 | 32 | GPL | 2026-10-25 | 204 | 5 | 2 of 187 | yes |  |  | Another command line tool to handle Roblox assets similar to Tarmac and Asphalt. Designed originally for image… |
| [rojo-rbx/rokit](https://github.com/rojo-rbx/rokit) | tool | 0 | 0 | MIT | 2026-09-27 | 2 | 22 | 5 of 390 | yes |  |  | 🚀 Rokit Next generation toolchain manager for Roblox projects. Features ⚡ Tools download and install really fa… |
| [savruun/rebar-rbx](https://github.com/savruun/rebar-rbx) | tool | 0 | 0 | MIT | 2026-12-07 | 14 | 1 | 0 of 14 | yes |  |  | rebar Asset management made seamless. Rebar is a CLI tool made for Roblox developers which aims to succeed asp… |
| [seaofvoices/darklua](https://github.com/seaofvoices/darklua) | tool | 0 | 591 | MIT | 2026-07-13 | 14 | 10 | 11 of 197 | yes |  |  | darklua Transform Lua 5.1 and Roblox Luau code using configurable rules. Documentation Visit https://darklua.c… |

## 40. Interface code by hand; the screen kept in step by hand

208 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [littensy/rbxts-react](https://github.com/littensy/rbxts-react) | library | 70 | 0 | MIT | 2026-10-10 | 4 | 8 | 5 of 74 | — |  | 54,183 | @rbxts/react TypeScript type definitions for React Lua. npm package → TypeScript type definitions for React Lu… |
| [Validark/Roblox-TS-Libraries](https://github.com/Validark/Roblox-TS-Libraries) | library | 3,770 | 0 | ISC | 2022-09-12 | 0 | 8 | 5 of 131 | — |  | 22,327 | Roblox TS Libraries A collection of libraries hosted on npm written by yours truly, Validark, for use with rob… |
| [littensy/ripple](https://github.com/littensy/ripple) | library | 1,797 | 2,427 | MIT | 2026-03-19 | 12 | 9 | 11 of 76 | yes |  | 17,653 | 🎨 Ripple Ripple is a simple, lightweight, and easy to use Roblox library for creating simple transitions and a… |
| [@rbxts/ui-labs](https://www.npmjs.com/package/@rbxts/ui-labs) | library |  |  |  | 2025-10-31 (2.4.2) |  |  |  |  |  | 11,222 | Utilities for UI-Labs, a storybook-like plugin for roblox |
| [OverHash/Roblox-TS-Libraries](https://github.com/OverHash/Roblox-TS-Libraries) | library | 12,947 | 294 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2026-01-04 | 10 | 13 | 10 of 150 | — | archived | 10,753 | OverHash's roblox ts libraries These are libraries I have developed and maintain for the roblox ts ecosystem. … |
| [littensy/vide](https://github.com/littensy/vide) | library | 1,632 | 2,350 | MIT | 2026-02-22 | 26 | 14 | 8 of 244 | yes |  | 10,268 | Vide is a reactive Luau UI library inspired by Solid. Fully Luau typecheckable Declarative and concise syntax.… |
| [littensy/pretty-react-hooks](https://github.com/littensy/pretty-react-hooks) | library | 868 | 1,437 | MIT | 2026-11-26 | 4 | 8 | 17 of 127 | no |  | 8,812 | 🌺 pretty react hooks An opinionated collection of useful hooks and utilites for React in roblox ts. If you fin… |
| [littensy/reflex](https://github.com/littensy/reflex) | library | 842 | 2,136 | MIT | 2025-12-20 | 1 | 5 | 35 of 200 | yes |  | 4,650 | Reflex &nbsp; ♻️ Reflex Reflex is a simple state container inspired by Rodux and Silo, designed to be an all i… |
| [littensy/react-reflex](https://github.com/littensy/react-reflex) | library | 107 | 0 | MIT | 2025-05-13 | 0 | 3 | 6 of 25 | no |  | 4,051 | React Reflex An all in one state container. npm package → Reflex is a simple state container inspired by Rodux… |
| [cool-organization/rbx-iris](https://github.com/cool-organization/rbx-iris) | library | 7,078 | 0 | None; package.json says ISC | 2025-01-06 | 0 | 4 | 0 of 16 | — |  | 3,966 | rbx iris RobloxTS definitions for Iris. |
| [@rbxts/pebble](https://www.npmjs.com/package/@rbxts/pebble) | library |  |  |  | 2025-03-06 (0.1.2) |  |  |  |  |  | 3,324 |  |
| [Shadercloud/rbxts-react-clean-ui](https://github.com/Shadercloud/rbxts-react-clean-ui) | library | 28,191 | 28,026 | ISC | 2026-12-03 | 168 | 3 | 34 of 164 | no |  | 3,280 | React Clean UI An easy to use, theme aware React component library for building polished Roblox interfaces wit… |
| [Reselim/Flipper](https://github.com/Reselim/Flipper) | library | 285 | 203 | MIT | 2021-11-25 | 0 | 10 | 10 of 95 | no |  | 2,821 | Flipper is an animation library for Roblox based around Motors and Goals. Installation Rojo 0.6.x+ Add this re… |
| [@rbxts/roact](https://www.npmjs.com/package/@rbxts/roact) | library |  |  |  | 2024-09-12 (3.0.1) |  |  |  |  |  | 2,416 | TypeScript support for Roact |
| [@rbxts/shared-internal](https://www.npmjs.com/package/@rbxts/shared-internal) | library |  |  |  | 2025-03-30 (0.2.1) |  |  |  |  | deprecated on npm | 2,196 |  |
| [@rbxts/react-internal](https://www.npmjs.com/package/@rbxts/react-internal) | library |  |  |  | 2025-03-30 (0.2.2) |  |  |  |  | deprecated on npm | 2,192 | React is a library for creating user interfaces. |
| [@rbxts/roact-compat-internal](https://www.npmjs.com/package/@rbxts/roact-compat-internal) | library |  |  |  | 2025-03-30 (0.3.1) |  |  |  |  | deprecated on npm | 2,182 | This package serves as a compatibility bridge between `react` and legacy [`Roact`](https://github.com/Roblox/r… |
| [@rbxts/scheduler-internal](https://www.npmjs.com/package/@rbxts/scheduler-internal) | library |  |  |  | 2025-03-30 (0.2.1) |  |  |  |  | deprecated on npm | 2,160 | This is a package for cooperative scheduling in a Lua environment. It is currently used internally by React, b… |
| [@rbxts/react-reconciler-internal](https://www.npmjs.com/package/@rbxts/react-reconciler-internal) | library |  |  |  | 2025-03-30 (0.2.1) |  |  |  |  | deprecated on npm | 2,135 | **NOTE:** This README is copied directly from React upstream. |
| [astra-void/vela-rbxts](https://github.com/astra-void/vela-rbxts) | library | 20,778 | 14,750 | MIT | 2026-11-04 | 660 | 5 | 87 of 652 | yes |  | 1,228 | vela rbxts vela rbxts is a Tailwind style className integration layer for roblox ts. This monorepo contains th… |
| [@rbxts/app-forge](https://www.npmjs.com/package/@rbxts/app-forge) | library |  |  |  | 2026-02-10 (0.7.2) |  |  |  |  |  | 1,002 | An App Manager for Vide |
| [bjlarouche/uiblox-rbxts](https://github.com/bjlarouche/uiblox-rbxts) | library | 20,480 | 0 | MIT | 2026-10-10 | 576 | 1 | 5 of 552 | yes |  | 658 | uiblox rbxts This package is a work in progress. UI library and theming for roblox ts projects. Overview uiblo… |
| [Dionysusnu/Fusion](https://github.com/Dionysusnu/Fusion) | library | 2,313 | 2,529 | MIT | 2024-06-26 | 0 | 25 | 61 of 574 | yes |  | 642 | Fusion is a modern reactive UI library, built specifically for Roblox and Luau. Build your UI with a declarati… |
| [wad4444/topbarplus-types](https://github.com/wad4444/topbarplus-types) | library | 3 | 0 | MIT | 2025-07-09 | 0 | 4 | 4 of 14 | — |  | 546 | @roblox ts/topbar plus This ia a Typescript port of ForeverHD's Topbar+ module. |
| [littensy/pretty-roact-hooks](https://github.com/littensy/pretty-roact-hooks) | library | 0 | 0 | MIT | 2026-11-26 | 4 | 8 | 0 of 127 | no |  | 519 | 🌺 pretty react hooks An opinionated collection of useful hooks and utilites for React in roblox ts. If you fin… |
| [bjlarouche/storyblox](https://github.com/bjlarouche/storyblox) | tool | 34,092 | 0 | MIT | 2026-10-10 | 677 | 1 | 4 of 584 | yes |  | 517 | storyblox This package is a work in progress. UI component explorer for roblox ts developers Overview Storyblo… |
| [wad4444/topbar-components](https://github.com/wad4444/topbar-components) | library | 745 | 0 | MIT | 2025-11-30 | 0 | 2 | 36 of 71 | no |  | 501 | ⚙ @rbxts/topbar components Topbar Components is a react component package that mimics topbar plus for Roblox T… |
| [PepeElToro41/pretty-vide-utils](https://github.com/PepeElToro41/pretty-vide-utils) | library | 488 | 698 | MIT | 2025-03-27 | 0 | 1 | 1 of 6 | — |  | 434 | Useful collection of utilities for @rbxts/vide This package tries to re implement some of the hooks of @rbxts/… |
| [littensy/rbxts-roact-hooked](https://github.com/littensy/rbxts-roact-hooked) | library | 470 | 657 | MIT | 2023-10-23 | 0 | 3 | 10 of 125 | — |  | 403 | @rbxts/roact hooked Roact hooks based on Kampfkarren's hooks & React Hooks Install Usage with hook detection V… |
| [@rbxts/rodux](https://www.npmjs.com/package/@rbxts/rodux) | library |  |  |  | 2022-04-06 (3.0.0-ts.3) |  |  |  |  |  | 388 | Rodux for Roblox TypeScript |
| [howmanysmall/react-tree](https://github.com/howmanysmall/react-tree) | library | 376 | 0 | MIT | 2024-03-01 | 0 | 2 | 1 of 4 | — |  | 373 |  |
| [@rbxts/rowind-mini](https://www.npmjs.com/package/@rbxts/rowind-mini) | library |  |  |  | 2023-05-18 (1.6.1) |  |  |  |  |  | 344 | *This is a fork of RowindCSS, it was separated from the original repo as it uses a completely separate code st… |
| [@rbxts/spr](https://www.npmjs.com/package/@rbxts/spr) | library |  |  |  | 2023-10-11 (2.1.1) |  |  |  |  |  | 323 | Springs are powerful approach for describing fluid, physically-based animation.<br/> **spr** is a high-perform… |
| [littensy/roact-hooked-plus](https://github.com/littensy/roact-hooked-plus) | library | 892 | 0 | None; package.json says ISC | 2023-06-19 | 0 | 3 | 7 of 66 | — |  | 321 | @rbxts/roact hooked plus Useful hooks for @rbxts/roact hooked inspired by mantine.dev See @rbxts/pretty roact … |
| [@rbxts/shared-classes-reflex](https://www.npmjs.com/package/@rbxts/shared-classes-reflex) | library |  |  |  | 2024-07-15 (2.1.5) |  |  |  |  |  | 314 |  |
| [zyrakia/altmake](https://github.com/zyrakia/altmake) | library | 44 | 54 | MIT | 2024-06-07 | 0 | 4 | 0 of 17 | — |  | 300 | Altmake An alternative to @rbxts/make which removes children rebuilding to try to get a bit of a Typescript sp… |
| [@rbxts/topbarplus](https://www.npmjs.com/package/@rbxts/topbarplus) | library |  |  |  | 2025-09-20 (1.0.9) |  |  |  |  |  | 295 | Roblox-TS typings for the TopbarPlus module. |
| [Ukendio/Plasma](https://github.com/Ukendio/Plasma) | library | 1,594 | 36 | MIT | 2024-04-27 | 0 | 10 | 12 of 173 | yes |  | 290 | Plasma [![CI status][ci badge]][ci] [![Docs status][docs badge]][docs] Plasma is a declarative, immediate mode… |
| [HylianBasement/rbx-roact-hooks](https://github.com/HylianBasement/rbx-roact-hooks) | library | 298 | 0 | MPL-2.0 | 2024-01-23 | 0 | 5 | 6 of 65 | — | deprecated | 272 | Roact Hooks TS THIS REPOSITORY HAS BEEN DEPRECATED IN FAVOR OF REACT LUA A typescript port of the Roact Hooks … |
| [roblox-ts/rbx-roact-rodux](https://github.com/roblox-ts/rbx-roact-rodux) | library | 229 | 0 | None; package.json says ISC | 2022-11-21 | 0 | 6 | 11 of 57 | — |  | 260 | @rbxts/roact rodux A typescript port of Roact Rodux , the Rodux extension for Roact. &nbsp; Installation You c… |
| [Bytebit-Org/roblox-RoactStudioComponents](https://github.com/Bytebit-Org/roblox-RoactStudioComponents) | library | 1,376 | 0 | MIT | 2021-07-13 | 0 | 2 | 7 of 48 | — |  | 257 | roblox RoactStudioComponents Meant for being used for plugin development. |
| [KyleHercegg/big-ui](https://github.com/KyleHercegg/big-ui) | library | 3,240 | 0 | MIT | 2026-04-20 | 9 | 1 | 1 of 9 | — |  | 255 | @rbxts/big ui A Material UI inspired component library for Roblox TS built on top of Fusion 3.0. Ships 23 them… |
| [flowers3176/uzi](https://github.com/flowers3176/uzi) | library | 2,089 | 0 | MIT | 2025-01-27 | 0 | 2 | 12 of 59 | — |  | 247 | UZI Current Components Frame (Supports Gradient and Border) Border Corner (Has normal Behavior) Group (Ty litt… |
| [@rbxts/reflex-class](https://www.npmjs.com/package/@rbxts/reflex-class) | library |  |  |  | 2024-12-06 (1.3.3) |  |  |  |  |  | 238 |  |
| [@rbxts/zenui-core](https://www.npmjs.com/package/@rbxts/zenui-core) | library |  |  |  | 2023-08-10 (0.8.1) |  |  |  |  |  | 231 | Core user interface code for the Zenerith Engine - open sourced for other games using TypeScript to use. |
| [@rbxts/longuint-ui](https://www.npmjs.com/package/@rbxts/longuint-ui) | library |  |  |  | 2024-08-03 (0.3.7) |  |  |  |  |  | 226 | A lightweight ui component library. |
| [Asmeili/rbxts-roact-flipper](https://github.com/Asmeili/rbxts-roact-flipper) | library | 98 | 0 | None; package.json says MIT | 2022-09-24 | 0 | 3 | 1 of 8 | — |  | 218 | roact flipper TS A typescript port of roact flipper : Hooks and utility functions to join Roact and Flipper. &… |
| [KyleHercegg/fusion-3.0](https://github.com/KyleHercegg/fusion-3.0) | library | 1,957 | 0 | None; package.json says MIT | 2026-04-19 | 2 | 1 | 0 of 2 | — |  | 214 | @rbxts/fusion 3.0 TypeScript bindings for Fusion 3.0 — a modern reactive UI library for Roblox by Elttob. The … |
| [@rbxts/flamework-react-utils](https://www.npmjs.com/package/@rbxts/flamework-react-utils) | library |  |  |  | 2025-07-26 (1.0.8) |  |  |  |  |  | 208 |  |
| [@rbxts/rbx-react-spring](https://www.npmjs.com/package/@rbxts/rbx-react-spring) | library |  |  |  | 2024-02-25 (1.2.4-ignore.6) |  |  |  |  |  | 188 |  |
| [Neohertz/crate](https://github.com/Neohertz/crate) | library | 207 | 0 | ISC | 2024-12-11 | 0 | 4 | 12 of 37 | no |  | 185 | Crate A simple to use, scalable state container built for the roblox ts ecosystem [![Downloads][downloads shie… |
| [idkncc/better-react-components](https://github.com/idkncc/better-react-components) | library | 870 | 214 | None; package.json says MIT | 2025-03-04 | 0 | 3 | 22 of 91 | no |  | 183 | Better React Components Roblox's ui elements, with builtin modifiers Also see introduction Example better reac… |
| [SatiXXGG/EIS](https://github.com/SatiXXGG/EIS) | library | 627 | 0 | None; package.json says ISC | 2024-12-14 | 0 | 1 | 9 of 52 | — |  | 171 | Roblox UI Manager 🎮✨ Welcome to Roblox UI Manager ! 🎉 This project is a user interface (UI) manager for Roblox… |
| [@rbxts/depot](https://www.npmjs.com/package/@rbxts/depot) | library |  |  |  | 2023-04-14 (1.8.1) |  |  |  |  |  | 171 | Depot - A powerful and flexible state management library for modern applications. |
| [littensy/roact-rodux-hooked](https://github.com/littensy/roact-rodux-hooked) | library | 144 | 152 | MIT | 2022-11-26 | 0 | 1 | 3 of 30 | — |  | 170 | @rbxts/roact rodux hooked Useful hooks for Rodux with roact hooked ⚙️ This library only exists for use with ro… |
| [Rimuy/hook-bag](https://github.com/Rimuy/hook-bag) | library | 1,918 | 0 | MPL-2.0 | 2022-07-18 | 0 | 3 | 4 of 47 | — |  | 169 | Roact Hooks Bag Collection of custom hooks for Roact. View docs |
| [@rbxts/loners-pretty-react-hooks](https://www.npmjs.com/package/@rbxts/loners-pretty-react-hooks) | library |  |  |  | 2025-11-23 (0.2.9) |  |  |  |  |  | 157 | Useful hooks for @rbxts/react |
| [chriscerie/roact-spring](https://github.com/chriscerie/roact-spring) | library | 2,240 | 479 | MIT | 2024-01-13 | 0 | 11 | 29 of 102 | yes |  | 154 | roact spring A modern spring physics based animation library for Roact inspired by react spring Why roact spri… |
| [Reselim/roact-router](https://github.com/Reselim/roact-router) | library | 383 | 249 | MIT | 2022-07-27 | 0 | 10 | 8 of 78 | — |  | 144 | Documentation (TODO) Installation Roact Router searches for a Roact module with the same parent as it. If it d… |
| [Firere/motion](https://github.com/Firere/motion) | library | 192 | 0 | None; package.json says ISC | 2024-09-01 | 0 | 2 | 27 of 92 | — |  | 140 | @rbxts/react motion A port of @rbxts/motion to React. Introduction The motion object Transitions The initial p… |
| [Rimuy/roselect](https://github.com/Rimuy/roselect) | library | 127 | 0 | MIT | 2023-10-17 | 0 | 3 | 3 of 14 | — |  | 139 | roselect Composable data selectors, ported from JS's reselect . Usability Selectors can compute derived data, … |
| [littensy/roact-reflex](https://github.com/littensy/roact-reflex) | library | 89 | 58 | MIT | 2024-02-15 | 0 | 2 | 3 of 19 | no |  | 129 | Reflex for Roact &nbsp; ♻️ Reflex Reflex is a simple state container inspired by Rodux and Silo, designed to b… |
| [jackTabsCode/ultimate-list](https://github.com/jackTabsCode/ultimate-list) | library | 2,214 | 0 | MPL-2.0 | 2025-11-29 | 0 | 2 | 9 of 50 | no |  | 127 | UltimateList A library to declaratively create virtualized lists in Roblox React. Read the documentation here … |
| [@rbxts/react-lifetime-component](https://www.npmjs.com/package/@rbxts/react-lifetime-component) | library |  |  |  | 2024-12-11 (1.1.1) |  |  |  |  |  | 125 | A React util that allows you to delay the component's unmounting to your liking. |
| [@rbxts/loners-pretty-vide-utils](https://www.npmjs.com/package/@rbxts/loners-pretty-vide-utils) | library |  |  |  | 2026-03-09 (0.1.8) |  |  |  |  |  | 121 | Useful utilities for @rbxts/vide |
| [@rbxts/fusion-0.3-temp](https://www.npmjs.com/package/@rbxts/fusion-0.3-temp) | library |  |  |  | 2024-12-17 (0.7.2) |  |  |  |  |  | 117 | Typescript Fusion 0.3 |
| [yayashn/RowindCSS](https://github.com/yayashn/RowindCSS) | library | 1,306 | 0 | None; package.json says MIT | 2023-02-12 | 0 | 2 | 0 of 35 | — |  | 114 | RowindCSS TailwindCSS classes for Roact & Roblox ts. Getting Started Install using: or Install Tailwind config… |
| [quamatic/aether](https://github.com/quamatic/aether) | library | 3,509 | 0 | MIT | 2024-11-23 | 0 | 2 | 15 of 63 | no |  | 113 | Aether Aether is a port of floating ui for Roblox. It is a library used for positioning "floating" elements an… |
| [@rbxts/horseman](https://www.npmjs.com/package/@rbxts/horseman) | library |  |  |  | 2023-11-15 (1.1.7) |  |  |  |  |  | 110 | [![ECL-2.0 License](https://img.shields.io/npm/l/@rbxts/horseman?label=License)](https://choosealicense.com/li… |
| [littensy/rodux-effects](https://github.com/littensy/rodux-effects) | library | 216 | 0 | MIT | 2022-11-17 | 0 | 2 | 7 of 23 | — |  | 103 | ✨ rodux effects An experimental side effect library for Rodux. It allows running side effects when a selector … |
| [Bytebit-Org/roblox-ValueHolders](https://github.com/Bytebit-Org/roblox-ValueHolders) | library | 131 | 396 | MIT | 2022-04-05 | 0 | 1 | 2 of 20 | yes |  | 102 | Value Holders Value Holders is a module for passing any values around by sharing a pointer, as well as allowin… |
| [Rudy-Dev/StudioComponents](https://github.com/Rudy-Dev/StudioComponents) | library | 3,330 | 0 | MIT | 2023-03-12 | 0 | 6 | 6 of 66 | — |  | 98 | Help and documentation can be found at: https://sircfenner.github.io/StudioComponents/ |
| [MelonBytes-Studio/charmed-components](https://github.com/MelonBytes-Studio/charmed-components) | library | 304 | 146 | MIT | 2025-05-19 | 0 | 2 | 3 of 21 | — |  | 98 | 💫 Charmed Components Library created to empower flamework components with sweet charm! ⭐️ Credits SUMER (sumer… |
| [Whimco-Studio/Quirk](https://github.com/Whimco-Studio/Quirk) | library | 287 | 0 | MIT | 2025-12-07 | 0 | 2 | 0 of 9 | — |  | 98 | @rbxts/quirk ui A modern, component based UI library for Roblox TS with reusable components and utilities. Fea… |
| [@rbxts/corepackages-react](https://www.npmjs.com/package/@rbxts/corepackages-react) | library |  |  |  | 2025-04-03 (0.1.10) |  |  |  |  | deprecated on npm | 98 | Type declarations for Roblox's licensed CorePackage of 'React' |
| [@rbxts/make-jsx](https://www.npmjs.com/package/@rbxts/make-jsx) | library |  |  |  | 2024-10-15 (0.3.1) |  |  |  |  |  | 98 | JSX version of Make |
| [@rbxts/observer-charm](https://www.npmjs.com/package/@rbxts/observer-charm) | library |  |  |  | 2024-08-21 (0.1.9) |  |  |  |  |  | 96 |  |
| [murmanox/rodux-tools](https://github.com/murmanox/rodux-tools) | library | 46 | 136 | MIT | 2023-04-05 | 0 | 2 | 1 of 17 | — |  | 88 | createSlice createSlice is a helper function to simplify Rodux reducer creation. &nbsp; Installation This pack… |
| [@rbxts/corepackages-reactreconciler](https://www.npmjs.com/package/@rbxts/corepackages-reactreconciler) | library |  |  |  | 2025-04-03 (0.1.8) |  |  |  |  | deprecated on npm | 88 | Type declarations for Roblox's licensed CorePackage of 'ReactReconciler' |
| [HylianBasement/roact-wm](https://github.com/HylianBasement/roact-wm) | library | 399 | 0 | MIT | 2021-09-29 | 0 | 2 | 4 of 13 | — |  | 87 | Roact Window Manager Experimental simple window management library for Roact. Component Controller Demo This d… |
| [@rbxts/rbx-gui-library](https://www.npmjs.com/package/@rbxts/rbx-gui-library) | library |  |  |  | 2024-09-26 (0.3.0) |  |  |  |  |  | 87 | TypeScript definitions for Rbx Gui, a library EgoMoose created to help developers with a few common UI compone… |
| [@rbxts/react-gates](https://www.npmjs.com/package/@rbxts/react-gates) | library |  |  |  | 2025-12-26 (0.0.5) |  |  |  |  |  | 86 | fancy way to use react portals! |
| [RsMan-Dev/rbxts-solid](https://github.com/RsMan-Dev/rbxts-solid) | library | 1,158 | 0 | MIT | 2025-05-12 | 0 | 2 | 3 of 24 | — |  | 84 | @rbxts/solid A powerful reactive library for Roblox TypeScript projects, inspired by SolidJS. This library pro… |
| [@rbxts/extended-rblx-hooks](https://www.npmjs.com/package/@rbxts/extended-rblx-hooks) | library |  |  |  | 2025-10-25 (1.0.1-build.1) |  |  |  |  |  | 84 |  |
| [MelonBytes-Studio/sweet-charm](https://github.com/MelonBytes-Studio/sweet-charm) | library | 391 | 475 | MIT | 2025-05-19 | 0 | 1 | 0 of 18 | — |  | 83 | 🌸 Sweet Charm Library for charm that allows to create atom classes and sync them using repositories ⚙️ Credits… |
| [@rbxts/rodux-remastered](https://www.npmjs.com/package/@rbxts/rodux-remastered) | library |  |  |  | 2023-05-13 (1.2.1) |  |  |  |  |  | 81 | A 1:1 replica of Redux. |
| [@rbxts/rsml](https://www.npmjs.com/package/@rbxts/rsml) | library |  |  |  | 2025-04-03 (1.0.10) |  |  |  |  |  | 80 | A language for Roblox's styling system. |
| [yayashn/zustand](https://github.com/yayashn/zustand) | library | 259 | 0 | None; package.json says MIT | 2024-02-12 | 0 | 3 | 0 of 8 | — |  | 79 | Port of Zustand for roblox ts. Only tested for usage with @rbxts/react ts, vanilla stores have not tested and … |
| [@rbxts/react-spring](https://www.npmjs.com/package/@rbxts/react-spring) | library |  |  |  | 2025-10-19 (2.0.0-ts.1) |  |  |  |  |  | 79 | A modern spring-physics based animation library for React Luau inspired by react-spring |
| [PepeElToro41/charm](https://github.com/PepeElToro41/charm) | library | 788 | 1,119 | MIT | 2025-06-21 | 0 | 9 | 24 of 133 | no |  | 78 | Charm Atomic state management for Roblox. npm package → Charm is an atomic and immutable state management libr… |
| [yayashn/motion](https://github.com/yayashn/motion) | library | 156 | 0 | None; package.json says ISC | 2023-04-08 | 0 | 1 | 0 of 6 | — |  | 78 | @rbxts/motion Introduction Simply animate UI from point A to B with motion, a simple yet powerful animation li… |
| [@rbxts/reflex-class-react](https://www.npmjs.com/package/@rbxts/reflex-class-react) | library |  |  |  | 2024-03-01 (1.0.4) |  |  |  |  |  | 77 |  |
| [@rbxts/rokux](https://www.npmjs.com/package/@rbxts/rokux) | library |  |  |  | 2024-09-09 (0.0.5) |  |  |  |  |  | 77 | (Inspired by Rodux) This is a small package which manages states. The reason why I am creating my own state ma… |
| [@rbxts/chroma](https://www.npmjs.com/package/@rbxts/chroma) | library |  |  |  | 2025-06-06 (1.0.4) |  |  |  |  |  | 76 | A lightweight theming system for creating context-aware UI themes in Roblox with [@rbxts/vide](https://github.… |
| [@rbxts/void](https://www.npmjs.com/package/@rbxts/void) | library |  |  |  | 2024-01-31 (0.1.4) |  |  |  |  |  | 75 | **Plasma** is a declarative, immediate mode UI widget library for _[Roblox]_. |
| [zweird-958/ui-motion](https://github.com/zweird-958/ui-motion) | library | 195 | 0 | None; package.json says ISC | 2024-06-13 | 0 | 1 | 2 of 15 | — |  | 71 | ✨ UI Motion ✨ A simple package to create animations for your UI elements in Roblox. Installation Usage Button … |
| [tech0tron/BasicState](https://github.com/tech0tron/BasicState) | library | 205 | 175 | None; package.json says ISC | 2022-05-30 | 0 | 4 | 0 of 10 | — |  | 69 | [repo]: https://github.com/csqrl/BasicState [contribs]: https://github.com/csqrl/BasicState/graphs/contributor… |
| [@rbxts/flamework-shared-components-react](https://www.npmjs.com/package/@rbxts/flamework-shared-components-react) | library |  |  |  | 2024-03-01 (1.1.4) |  |  |  |  | deprecated on npm | 68 |  |
| [@rbxts/react-roblox-studio-plugin](https://www.npmjs.com/package/@rbxts/react-roblox-studio-plugin) | library |  |  |  | 2025-10-03 (5.0.0) |  |  |  |  |  | 67 | Typings for [`@seaofvoices/react-roblox-studio-plugin`](https://github.com/seaofvoices/react-roblox-studio-plu… |
| [@rbxts/roduxutils](https://www.npmjs.com/package/@rbxts/roduxutils) | library |  |  |  | 2023-08-16 (1.1.0) |  |  |  |  |  | 67 | Typings for SolarHorizon's Rodux-Utils module. https://solarhorizon.github.io/rodux-utils/api/RoduxUtils |
| [@rbxts/amulet](https://www.npmjs.com/package/@rbxts/amulet) | library |  |  |  | 2024-09-14 (0.3.0) |  |  |  |  |  | 66 | Atomic state management for Roblox |
| [@rbxts/rodux-toolkit](https://www.npmjs.com/package/@rbxts/rodux-toolkit) | library |  |  |  | 2023-05-13 (4.0.0) |  |  |  |  |  | 66 | Heavily inspired Redux-Toolkit project for @rbxts/rodux-remastered |
| [CapedBojji/EgooE](https://github.com/CapedBojji/EgooE) | library | 3,866 | 17 | None; package.json says MIT | 2026-05-17 | 62 | 3 | 19 of 56 | no |  | 65 | iris plasma (improved garbanzo) An immediate mode UI framework for Roblox with Iris visual style and a Plasma … |
| [SUMER9999dev/React-Tooltips](https://github.com/SUMER9999dev/React-Tooltips) | library | 381 | 0 | MIT | 2024-07-12 | 0 | 2 | 7 of 26 | — |  | 64 | 🏷 React Tooltips This library is created to display different hints when hovering over elements, created speci… |
| [Velover/tutorial-ui-highlight-rbx-package](https://github.com/Velover/tutorial-ui-highlight-rbx-package) | library | 328 | 0 | None; package.json says MIT | 2025-10-23 | 0 | 2 | 3 of 10 | — |  | 63 | @rbxts/tutorial ui highlight A React based tutorial UI highlighting system for Roblox TypeScript projects. Cre… |
| [@rbxts/corepackages-reactroblox](https://www.npmjs.com/package/@rbxts/corepackages-reactroblox) | library |  |  |  | 2025-04-03 (0.1.4) |  |  |  |  | deprecated on npm | 63 | Type declarations for Roblox's licensed CorePackage of 'ReactRoblox' |
| [RsMan-Dev/rbxts-signals](https://github.com/RsMan-Dev/rbxts-signals) | library | 911 | 0 | MIT | 2025-05-03 | 0 | 3 | 3 of 17 | — |  | 61 | @rbxts/signals A powerful reactive system for Roblox TypeScript projects, inspired by S.js, SolidJS, Preact Si… |
| [@rbxts/hotfusion](https://www.npmjs.com/package/@rbxts/hotfusion) | library |  |  |  | 2024-07-21 (0.3.0-hotfusion.1) |  |  |  |  |  | 61 | Fork of Fusion with improvements used by Team Fireworks |
| [greenbobux/yaruil](https://github.com/greenbobux/yaruil) | library | 408 | 0 | MIT | 2022-06-10 | 0 | 1 | 3 of 8 | — |  | 59 | Yaruil Yet Another Roblox UI Library Yaruil is fairly simple, it's similar to reactjs and solidjs. If you want… |
| [AlexeyLegasov63/Chance](https://github.com/AlexeyLegasov63/Chance) | library | 708 | 0 | MIT | 2026-11-06 | 19 | 1 | 2 of 17 | — |  | 58 | Chance (Charm + Instance Chance) Chance is a combination of Charm + Instance : a declarative approach to Insta… |
| [jackTabsCode/roact-spritesheet](https://github.com/jackTabsCode/roact-spritesheet) | library | 42 | 0 | MIT | 2023-04-18 | 0 | 1 | 2 of 4 | — |  | 55 | Roact Spritesheet This is a handy spritesheet component for Roact. It can easily be used with Evaera's Radial … |
| [Loner1536/Pebble](https://github.com/Loner1536/Pebble) | library | 0 | 13 | MIT | 2026-03-06 | 2 | 2 | 0 of 2 | yes |  | 55 | @loner1536/pebble This is a fork of @rbxts/pebble . Why this fork exists 0.1.2 Fixed issue with ui labs 0.1.3 … |
| [andrewtdiz/Weave](https://github.com/andrewtdiz/Weave) | library | 2,661 | 0 | MIT | 2025-03-20 | 0 | 29 | 2 of 591 | — |  | 54 | Weave is a modern state libarary, built specifically for Roblox and Luau. Plug in live data with simple, flexi… |
| [@rbxts/objecat](https://www.npmjs.com/package/@rbxts/objecat) | library |  |  |  | 2023-07-07 (1.1.1) |  |  |  |  |  | 52 | Yet Another Way To Create Instances |
| [howmanysmall/react-hooks](https://github.com/howmanysmall/react-hooks) | library | 1,572 | 82 | MIT | 2025-11-08 | 0 | 2 | 0 of 10 | — |  | 51 | ReactHooks A collection of at least 32 hooks for use with Roblox's port of React. |
| [Neohertz/neomake](https://github.com/Neohertz/neomake) | library | 54 | 0 | MIT | 2024-08-19 | 0 | 1 | 2 of 3 | — |  | 51 | Neomake My personal alternative to @rbxts/make. Caveats This module does not have event support. If that is so… |
| [@rbxts/rblxstate](https://www.npmjs.com/package/@rbxts/rblxstate) | library |  |  |  | 2024-12-11 (1.0.2) |  |  |  |  |  | 48 | A Roblox state management library designed with maximum simplicity in mind! |
| [@rbxts/modded-charm](https://www.npmjs.com/package/@rbxts/modded-charm) | library |  |  |  | 2024-07-19 (1.0.2) |  |  |  |  | deprecated on npm | 47 |  |
| [howmanysmall/use-sync-external-store](https://github.com/howmanysmall/use-sync-external-store) | library | 96 | 0 | MIT | 2024-03-27 | 0 | 2 | 0 of 3 | — |  | 46 | useSyncExternalStore Port of the useSyncExternalStore hook for React. |
| [Fireboltofdeath/rotypeuibolt](https://github.com/Fireboltofdeath/rotypeuibolt) | library | 483 | 0 | None; package.json says MIT | 2024-05-22 | 0 | 1 | 1 of 6 | — |  | 42 | @rbxts/rotypeuibolt This is a next generation, super modern and highly declarative user interface library. It … |
| [@rbxts/react-debug-tools-internal](https://www.npmjs.com/package/@rbxts/react-debug-tools-internal) | library |  |  |  | 2025-03-30 (0.2.1) |  |  |  |  | deprecated on npm | 42 | This is an experimental package for debugging React renderers. |
| [@rbxts/rodux-tk](https://www.npmjs.com/package/@rbxts/rodux-tk) | library |  |  |  | 2023-05-07 (1.0.1) |  |  |  |  |  | 42 | Redux Toolkit made for Roblox-TS. Get access to createSlice, and reducers wrapped in Immut. |
| [cool-organization/rbx-hooks](https://github.com/cool-organization/rbx-hooks) | library | 535 | 0 | MIT | 2023-07-30 | 0 | 1 | 0 of 4 | — |  | 40 | rbx hooks A bunch of React hooks for Roact17. |
| [brandon-kong/rbxts-react-tooltip](https://github.com/brandon-kong/rbxts-react-tooltip) | library | 193 | 0 | MIT | 2024-08-30 | 0 | 2 | 2 of 20 | no |  | 39 | @rbxts/tooltip |
| [Sleitnick/rbxts-silo](https://github.com/Sleitnick/rbxts-silo) | library | 163 | 0 | MIT | 2022-11-02 | 0 | 2 | 0 of 8 | — |  | 39 | Silo State management based on Redux slices. Usage Create a Silo Creating a new silo is easy. Define the state… |
| [HowManySmall/context-stack](https://github.com/HowManySmall/context-stack) | library | 12 | 0 | MIT | 2024-10-09 | 0 | 2 | 0 of 3 | — |  | 38 | context stack ContextStack component for React. |
| [@rbxts/prism](https://www.npmjs.com/package/@rbxts/prism) | library |  |  |  | 2025-06-09 (1.0.0) |  |  |  |  |  | 38 | Create custom data-driven user interfaces with @rbxts/vide |
| [@rbxts/roact-dnd](https://www.npmjs.com/package/@rbxts/roact-dnd) | library |  |  |  | 2022-04-06 (0.0.6) |  |  |  |  |  | 38 | <div align="center"> <img src="https://assets.vorlias.com/i1/roact-dnd.png"/> </div> <div align="center"> <h1>… |
| [@rbxts/roblox-spr](https://www.npmjs.com/package/@rbxts/roblox-spr) | library |  |  |  | 2025-12-29 (1.0.2) |  |  |  |  |  | 38 | Springs are powerful approach for describing fluid, physically-based animation.<br/> **spr** is a high-perform… |
| [@rbxts/transformer-fusion-types](https://www.npmjs.com/package/@rbxts/transformer-fusion-types) | library |  |  |  | 2022-04-06 (0.3.1) |  |  |  |  |  | 38 |  |
| [cool-organization/rbx-react-error-boundary](https://github.com/cool-organization/rbx-react-error-boundary) | library | 260 | 0 | None; package.json says MIT | 2023-08-04 | 0 | 1 | 0 of 2 | — |  | 37 |  |
| [Finchasaurus/Catppuccin-Roact](https://github.com/Finchasaurus/Catppuccin-Roact) | library | 49 | 0 | None; package.json says MIT | 2023-10-04 | 0 | 1 | 0 of 4 | — |  | 37 | Catppuccin Roact Roact hooks and context to use with the catppuccin theme. Usage/Examples |
| [@rbxts/cascade](https://www.npmjs.com/package/@rbxts/cascade) | library |  |  |  | 2024-04-02 (0.0.2) |  |  |  |  |  | 36 | Simple lightweight state library for Roblox-TS |
| [R-unic/action-journal](https://github.com/R-unic/action-journal) | library | 258 | 370 | None; package.json says ISC | 2026-05-06 | 52 | 1 | 7 of 51 | yes |  | 35 | @rbxts/action journal A powerful state management library for Roblox with undo/redo capabilities, action recor… |
| [howmanysmall/rodux-hooks](https://github.com/howmanysmall/rodux-hooks) | library | 544 | 0 | MIT | 2022-06-09 | 0 | 2 | 0 of 4 | — |  | 34 | rodux hooks Port of littensy's roact rodux hooked for kampf's RoactHooks library. |
| [@rbxts/prism-kit](https://www.npmjs.com/package/@rbxts/prism-kit) | library |  |  |  | 2025-06-09 (1.0.0) |  |  |  |  |  | 33 | UI kit for prism |
| [TrippTrapp84/rbxts-iris-plugin](https://github.com/TrippTrapp84/rbxts-iris-plugin) | library | 6,630 | 0 | MIT | 2023-12-14 | 0 | 3 | 0 of 9 | — |  | 31 | rbx iris RobloxTS definitions for Iris. |
| [harihar-nautiyal/rbxts-react-router](https://github.com/harihar-nautiyal/rbxts-react-router) | library | 247 | 0 | None; package.json says MIT | 2025-03-08 | 0 | 2 | 2 of 13 | — |  | 30 | big package coming soon. |
| [MarcL01/RewindCSS](https://github.com/MarcL01/RewindCSS) | library | 1,568 | 0 | None; package.json says MIT | 2025-07-13 | 0 | 3 | 6 of 37 | — |  | 29 | RewindCSS TailwindCSS classes for Roblox react & Roblox ts. Getting Started Install using: or Install Tailwind… |
| [@rbxts/observer](https://www.npmjs.com/package/@rbxts/observer) | library |  |  |  | 2023-02-12 (0.1.4) |  |  |  |  |  | 29 | An implementation of observers in roblox-ts based on Android's LiveData |
| [Shadercloud/rbxts-react-pie-chart](https://github.com/Shadercloud/rbxts-react-pie-chart) | library | 193 | 0 | None; package.json says ISC | 2026-07-13 | 8 | 3 | 2 of 8 | yes |  | 28 | @rbxts/react pie chart Quadrant based pie chart component for @rbxts/react. Installation npm install @rbxts/re… |
| [cool-organization/rbx-generic-screen-gui-provider](https://github.com/cool-organization/rbx-generic-screen-gui-provider) | library | 79 | 0 | MIT | 2023-08-09 | 0 | 1 | 0 of 2 | — |  | 27 | rbx generic screen gui provider Type definitions for Quenty's GenericScreenGuiProvider module. |
| [@rbxts/ezui-core](https://www.npmjs.com/package/@rbxts/ezui-core) | library |  |  |  | 2023-10-13 (0.1.0-beta) |  |  |  |  |  | 27 |  |
| [jheinem1/better-binding](https://github.com/jheinem1/better-binding) | library | 61 | 0 | MIT | 2022-05-11 | 0 | 1 | 0 of 2 | — |  | 26 | Better Binding A better binding for Roact! Instead of returning an annoying tuple with a separate function to … |
| [AcurrzDev/next-roblox](https://github.com/AcurrzDev/next-roblox) | library | 42 | 0 | None; package.json says MIT | 2025-03-22 | 0 | 1 | 2 of 3 | — |  | 23 |  |
| [@rbxts/rovo](https://www.npmjs.com/package/@rbxts/rovo) | library |  |  |  | 2026-05-08 (0.1.0) |  |  |  |  |  | 23 | A type-safe, declarative UI library for Roblox. |
| [@rbxts/plugin-components](https://www.npmjs.com/package/@rbxts/plugin-components) | library |  |  |  | 2026-01-08 (0.1.0) |  |  |  |  |  | 22 | React plugin components for Roblox |
| [@rbxts/tooltip](https://www.npmjs.com/package/@rbxts/tooltip) | library |  |  |  | 2024-08-29 (0.0.1) |  |  |  |  |  | 22 |  |
| [howmanysmall/use-next-context](https://github.com/howmanysmall/use-next-context) | library | 94 | 0 | MIT | 2024-03-27 | 0 | 2 | 0 of 8 | — |  | 21 | React Next Context ☘️ Ported from abouolia/use next context. Go give it a star! Next Context is a performance … |
| [@rbxts/ui](https://www.npmjs.com/package/@rbxts/ui) | library |  |  |  | 2025-07-05 (0.1.0) |  |  |  |  |  | 19 |  |
| [kaan650/vide-foundation](https://github.com/kaan650/vide-foundation) | library | 74,486 | 0 | MIT | 2026-12-13 | 54 | 1 | 5 of 54 | — |  |  | VideFoundation Roblox's Foundation design system for Vide, ported from React Foundation 1.129. Install For rob… |
| [nightcycle/synthetic](https://github.com/nightcycle/synthetic) | library | 62,584 | 67 | Apache-2.0 | 2024-08-01 | 0 | 5 | 62 of 376 | yes |  |  | Synthetic Synthetic Fusion created Material This UI library is powered by a Fusion framework variant, and has … |
| [jsdotlua/react-lua](https://github.com/jsdotlua/react-lua) | library | 36,659 | 43,855 | MIT | 2024-12-04 | 0 | 11 | 58 of 432 | yes |  |  | React Lua A comprehensive, but not exhaustive, translation of upstream ReactJS 17.x into Lua. About the Projec… |
| [TenebrisNoctua/FusionFoundation](https://github.com/TenebrisNoctua/FusionFoundation) | library | 33,748 | 0 | MIT | 2026-10-13 | 32 | 1 | 6 of 31 | — |  |  | Fusion Foundation This is a repository which contains a port of the Foundation UI library made with React Luau… |
| [kotdes/pantheon](https://github.com/kotdes/pantheon) | library | 29,799 | 0 | MIT | 2026-10-22 | 109 | 4 | 12 of 108 | no |  |  | Pantheon Version 0.1.0 [!IMPORTANT] Pantheon is under active development and is subject to groundbreaking chan… |
| [kotdes/clover](https://github.com/kotdes/clover) | library | 17,535 | 0 | MIT | 2026-12-10 | 20 | 2 | 1 of 19 | — |  |  | As project matures, Clover will soon be transferred to a new organisation hosting Clover and relevant works. W… |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [PepeElToro41/ui-labs](https://github.com/PepeElToro41/ui-labs) | tool | 14,776 | 120 | GPL | 2026-08-13 | 24 | 15 | 45 of 197 | no |  |  | UI Labs UI Labs is a Storybook like plugin for roblox that allows you to visualize stories in real time withou… |
| [flipbook-labs/flipbook](https://github.com/flipbook-labs/flipbook) | tool | 13,178 | 4,760 | MIT | 2026-12-04 | 157 | 11 | 60 of 404 | yes |  |  | Flipbook Flipbook is a storybook plugin for Roblox Studio. It renders each piece of your UI on its own, in a s… |
| [LinusKat/ImPlot](https://github.com/LinusKat/ImPlot) | library | 10,640 | 0 | MIT | 2026-02-05 | 22 | 3 | 10 of 18 | — |  |  | ImPlot for Iris This is a graphing widget addon based off ImPlot, using the open source project Iris. Iris is … |
| [Michael-48/Iris](https://github.com/Michael-48/Iris) | library | 9,629 | 70 | MIT | 2026-04-18 | 13 | 27 | 119 of 436 | no |  |  | Iris Iris is an Immediate mode GUI Library for Roblox, Based on Dear ImGui. It solves the same problems as Dea… |
| [VirtualButFake/fusion-components](https://github.com/VirtualButFake/fusion-components) | library | 9,597 | 0 | MIT | 2024-09-02 | 0 | 2 | 8 of 37 | no |  |  | FusionComponents 31 beautiful modern components for Fusion 0.2. Features Built with Tailwind colors and ThemeF… |
| [grilme99/Flow](https://github.com/grilme99/Flow) | library | 7,532 | 13,090 | MIT | 2023-09-15 | 0 | 2 | 2 of 23 | no |  |  | 🌊 Flow A Flexbox layouting engine for Lua About Flow aims to be a high performance Flexbox layout engine that … |
| [ImAvafe/OnyxUI](https://github.com/ImAvafe/OnyxUI) | library | 5,522 | 70 | MIT | 2026-02-09 | 15 | 4 | 60 of 445 | yes |  |  | Quick, customizable components for Fusion Quality components 🧩 Build quality UI faster with dozens of hand cra… |
| [kaan650/vide-topbar](https://github.com/kaan650/vide-topbar) | library | 4,761 | 0 | MIT | 2026-12-13 | 16 | 1 | 1 of 16 | — |  |  | VideTopbar Topbar icons for Vide, drawn like Roblox's own topbar with VideFoundation. Icons with Builder Icons… |
| [1ForeverHD/TopbarPlus](https://github.com/1ForeverHD/TopbarPlus) | library | 4,193 | 0 | MPL-2.0 | 2026-11-14 | 73 | 31 | 56 of 348 | no |  |  | TopbarPlus Create topbar icons with ease. Enhance the appearance and behavior of these icons with features suc… |
| [MiaGobble/Seam](https://github.com/MiaGobble/Seam) | library | 4,116 | 2,683 | MIT | 2026-10-14 | 262 | 7 | 73 of 458 | yes |  |  | Seam Seam is a reactive state and animation library, useful in many contexts including UI and game mechanics. … |
| [ratplier/jello](https://github.com/ratplier/jello) | library | 3,912 | 0 | MIT | 2026-09-04 | 1 | 2 | 22 of 104 | — |  |  | jello immediate mode visualization library inspired by iris and imgui [!NOTE] jello is being worked on interna… |
| [EgoMoose/rbx-react-studio-properties](https://github.com/EgoMoose/rbx-react-studio-properties) | library | 3,894 | 0 | MIT | 2026-11-04 | 62 | 1 | 5 of 57 | yes |  |  | [react studio properties/releases]: https://github.com/EgoMoose/rbx react studio properties/releases [react st… |
| [dphfox/Fusion](https://github.com/dphfox/Fusion) | library | 3,759 | 4,469 | MIT | 2026-02-01 | 3 | 54 | 40 of 825 | yes |  |  | Futuristic Luau for every universe. Fusion is a portable Luau companion library for simpler, more descriptive … |
| [TenebrisNoctua/PluginEssentials](https://github.com/TenebrisNoctua/PluginEssentials) | library | 3,570 | 0 | MIT | 2026-09-01 | 1 | 6 | 16 of 144 | no | archived |  | PluginEssentials (For Fusion 0.3) A migrated version of PluginEssentials (by @mvyasu) to Fusion 0.3. The usage… |
| [revvy02/miu](https://github.com/revvy02/miu) | library | 3,421 | 523 | None | 2026-12-05 | 70 | 1 | 3 of 68 | — |  |  | miu miu is a retained state library. The primary use case is for elegant immediate mode ui. You can write ui c… |
| [NightLapse-Studios/Pumpkin](https://github.com/NightLapse-Studios/Pumpkin) | library | 3,026 | 49 | Apache-2.0 | 2025-06-07 | 0 | 3 | 4 of 40 | — |  |  | Pumpkin is a UI library that wraps Roact and Flipper to achieve better expressiveness and ease of writing comp… |
| [teamfireworks/ink](https://github.com/teamfireworks/ink) | library | 2,797 | 1,648 | MIT | 2026-11-15 | 52 | 1 | 4 of 52 | yes |  |  | Roblox UI beyond the instance tree Documentation → Ink is an immediate mode UI library for Roblox. Build compo… |
| [cameronpcampbell/ignite](https://github.com/cameronpcampbell/ignite) | library | 2,706 | 53 | MIT | 2024-09-19 | 0 | 1 | 0 of 9 | — |  |  | Ignite Ignite is a UI library for developing Roblox plugins. It includes 10+ goregeous high dpi compatible com… |
| [7kayoh/Lydie](https://github.com/7kayoh/Lydie) | library | 2,564 | 250 | MIT | 2026-08-13 | 1 | 2 | 1 of 24 | — |  |  | Lydie (previously FrappéUI) Version 1.0 [!IMPORTANT] We're working on Estuary UI, a new UI components library … |
| [ImAvafe/tilly](https://github.com/ImAvafe/tilly) | library | 2,322 | 1,432 | MIT | 2026-11-30 | 34 | 2 | 1 of 33 | yes |  |  | Tilly Tailwind for Roblox Tilly is a port of Tailwind's functionality and syntax to Roblox stylesheets. Minimi… |
| [TylerAtStarboard/Stream](https://github.com/TylerAtStarboard/Stream) | library | 2,161 | 0 | MIT | 2026-06-05 | 28 | 1 | 0 of 28 | — |  |  | Stream A reactive state library for Roblox Documentation & Examples · Rbxm & Example Place What is Stream? Str… |
| [chocolate-bar2410/cinnamon-3D-UI](https://github.com/chocolate-bar2410/cinnamon-3D-UI) | library | 2,088 | 0 | MIT | 2026-03-06 | 95 | 1 | 9 of 90 | — |  |  | Cinnamon 3D UI Cinnamon is a 3D UI framework for more expansive and powerful UI code This framework aims to gi… |
| [ffrostfall/fluid](https://github.com/ffrostfall/fluid) | library | 2,018 | 1,829 | MIT | 2026-09-23 | 52 | 12 | 36 of 197 | yes |  |  | fluid Overview Declarative UI library aimed to support modern UI New solver focus No defaults (Causes friction… |
| [centau/vide](https://github.com/centau/vide) | library | 1,706 | 3,629 | MIT | 2026-10-26 | 26 | 20 | 41 of 212 | yes |  |  | Vide is a reactive Luau UI library inspired by Solid. Fully Luau typecheckable Declarative and concise syntax.… |
| [ImAvafe/Moonlets](https://github.com/ImAvafe/Moonlets) | library | 1,601 | 137 | MIT | 2026-01-26 | 1 | 3 | 14 of 71 | no |  |  | Unopinionated utility modules for Roblox and Luau. Modules 🧩 Module Install Description Learn Wrapper Wally Bi… |
| [roblox/signals](https://github.com/roblox/signals) | library | 1,575 | 2,669 | MIT | 2026-12-09 | 37 | 8 | 4 of 37 | yes |  |  | signals Scalable and minimal reactive programming framework for Luau. Overview Signals provides fine grained r… |
| [maneetoo/luau-signals](https://github.com/maneetoo/luau-signals) | library | 1,567 | 1,356 | MIT | 2026-11-15 | 29 | 1 | 3 of 28 | yes |  |  | luau signals Luau Port of alien signals 👾 the lightest signal library About luau signals is a faithful Luau po… |
| [littensy/charm](https://github.com/littensy/charm) | library | 1,536 | 3,607 | MIT | 2026-09-30 | 12 | 8 | 5 of 135 | yes |  |  | Charm Fine grained reactivity for Roblox npm package → Charm is a reactive state management library designed f… |
| [post-ill/stilus](https://github.com/post-ill/stilus) | library | 1,453 | 857 | MIT | 2026-12-12 | 1 | 1 | 0 of 1 | yes |  |  | stilus stilus is a small declarative library for styling Roblox UI components. Visit the full documentation fo… |
| [sylrdev/vitre](https://github.com/sylrdev/vitre) | library | 1,445 | 21 | MIT | 2026-11-15 | 141 | 1 | 19 of 141 | no |  |  | Vitre Documentation What's Vitre? Vitre is a developer focused reactive UI library. It is based on centau's wo… |
| [Venignuss/gamestate](https://github.com/Venignuss/gamestate) | library | 1,445 | 0 | MIT | 2026-09-26 | 19 | 2 | 5 of 19 | — |  |  | GameState A single source of truth for your game's state, shared between server and client, with built in repl… |
| [SirMallard/Iris](https://github.com/SirMallard/Iris) | library | 1,261 | 0 | MIT | 2026-10-19 | 24 | 30 | 1 of 443 | no |  |  | Iris Iris is an Immediate mode GUI Library for Roblox, Based on Dear ImGui. It solves the same problems as Dea… |
| [ImAvafe/sculpt](https://github.com/ImAvafe/sculpt) | library | 1,029 | 0 | MIT | 2026-10-15 | 26 | 1 | 2 of 26 | — |  |  | Sculpt 🖌️ Portable UI toolkit for Roblox You're familiar with the reactivity layer, usually provided by Fusion… |
| [vinum-team/Vinum](https://github.com/vinum-team/Vinum) | library | 874 | 591 | MIT | 2024-03-18 | 0 | 3 | 21 of 228 | — |  |  | What is Vinum? Vinum is a declarative library that focuses on making state management both truly reactive and … |
| [Elentium/ReactiveTable](https://github.com/Elentium/ReactiveTable) | library | 742 | 1,995 | Apache-2.0 | 2026-03-21 | 11 | 1 | 2 of 11 | — |  |  | ReactiveTable V0.1.1 DX oriented observable table implementation for Luau ReactiveTable wraps normal Luau tabl… |
| [kotdes/iona](https://github.com/kotdes/iona) | library | 687 | 151 | MIT | 2026-08-14 | 18 | 1 | 2 of 66 | — |  |  | Iona Declarative UI modifiers for Fusion, creating UI just like how you do with SwiftUI (and more) About Iona … |
| [piquu/Rotai](https://github.com/piquu/Rotai) | library | 667 | 0 | MIT | 2023-10-24 | 0 | 2 | 4 of 33 | — |  |  | Rotai A Jotai like state management library for Roact, Roact Hooks and React Lua [!WARNING] This library is wi… |
| [lettuce-magician/Stir](https://github.com/lettuce-magician/Stir) | library | 604 | 0 | MIT | 2024-05-16 | 0 | 1 | 3 of 12 | — |  |  | Stir A collection of Fusion States and Utilities that improve the developer experience. View docs → Code Snipp… |
| [miukyo/katalyst](https://github.com/miukyo/katalyst) | library | 495 | 0 | MIT | 2025-10-06 | 0 | 1 | 0 of 7 | — |  |  | 🔥Katalyst – A simple & small but powerful ui framework Yo! I cooked up something called Katalyst a simple & sm… |
| [teamfireworks/liquid](https://github.com/teamfireworks/liquid) | library | 341 | 0 | MIT | 2026-11-02 | 11 | 2 | 3 of 10 | — |  |  | ( ) ( )( )( )( )( )( \ )( )( )( )( )( )( )( )( ) ) ( )( )( /\\( )( )( / An assortment of useful hooks and util… |
| [lettuce-magician/Min](https://github.com/lettuce-magician/Min) | library | 317 | 0 | MIT | 2024-06-01 | 0 | 1 | 3 of 9 | — |  |  | Min "React Lua is bloatware, Fusion is too complicated, I want something simpler !" an idiot Min is a Reactive… |
| [AlroviOfficial/rbx-tsx](https://github.com/AlroviOfficial/rbx-tsx) | tool | 303 | 0 | MIT | 2026-09-08 | 78 | 3 | 24 of 75 | no |  |  | rbx tsx TSX/TypeScript → Luau compiler targeting react lua for Roblox. Write React components in TypeScript/TS… |
| [TumbleWede/Val](https://github.com/TumbleWede/Val) | library | 297 | 392 | MIT | 2026-01-17 | 11 | 2 | 4 of 31 | no |  |  | About Val is a simple, lightweight state management library for Roblox & Luau. Inspired by reactive programmin… |
| [Loner1536/Forge](https://github.com/Loner1536/Forge) | library | 256 | 0 | MIT | 2026-07-21 | 34 | 1 | 8 of 34 | yes |  |  | Forge A window manager for Vide — rules for what may be open, when. Forge owns no rendering, no popups, no not… |
| [Faizdzn/ropinia](https://github.com/Faizdzn/ropinia) | library | 179 | 121 | MIT | 2026-09-02 | 52 | 2 | 0 of 50 | yes |  |  | RoPinia A Pinia state management library ported into Roblox, bringing the simplicity and developer experience … |
| [cameronpcampbell/stem](https://github.com/cameronpcampbell/stem) | library | 67 | 0 | None | 2025-02-18 | 0 | 1 | 0 of 3 | — |  |  | This project has now been moved here: https://github.com/rbx stem/stem Stem A Headless component system (with … |
| [AlroviOfficial/rbx-css](https://github.com/AlroviOfficial/rbx-css) | tool | 0 | 0 | MIT | 2026-09-08 | 20 | 1 | 7 of 20 | — |  |  | rbx css CSS to Roblox StyleSheet compiler. Write standard CSS, get Luau modules or .rbxmx model files that cre… |
| [ericplane/Luix](https://github.com/ericplane/Luix) | tool | 0 | 0 | MIT | 2026-10-17 | 27 | 3 | 2 of 25 | — |  |  | Luix All in one Roblox UI authoring helper for VS Code. Luix understands the call shapes of every popular Robl… |
| [larvae-luau/luaux-worm](https://github.com/larvae-luau/luaux-worm) | tool | 0 | 0 | MIT | 2026-10-21 | 37 | 2 | 1 of 37 | yes |  |  | luaux worm A larvae worm that gives .luaux files a compiler, a formatter, and a linter. [luaux][luaux] is JSX … |
| [luau-xml/luaux](https://github.com/luau-xml/luaux) | tool | 0 | 0 | None; Cargo.toml says MIT | 2026-08-26 | 16 | 1 | 1 of 15 | yes |  |  | LuauX JSX Syntax in Luau A compiler that turns .luaux — Luau with JSX syntax — into plain .luau , targeting Re… |
| [zayddd666/ShellUI](https://github.com/zayddd666/ShellUI) | library | 0 | 0 | MIT | 2026-06-22 | 72 | 2 | 10 of 71 | no |  |  | ShellUI A UI Framework in roblox The first version of ShellUI Frame Support Button Support Text Support Aspect… |

## 3. Types optional and unchecked at run time

23 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [@rbxts/valibot](https://www.npmjs.com/package/@rbxts/valibot) | library |  |  |  | 2024-10-27 (0.1.0) |  |  |  |  |  | 178 | A Runtime Typechecker for Roblox |
| [@rbxts/class-validator](https://www.npmjs.com/package/@rbxts/class-validator) | library |  |  |  | 2026-08-22 (1.0.1) |  |  |  |  |  | 91 | In-depth validation library using classes and decorators |
| [tomotdev/roblox-schema](https://github.com/tomotdev/roblox-schema) | library | 839 | 8 | MIT | 2026-11-08 | 7 | 1 | 0 of 7 | — |  | 87 | @rbxts/roblox schema Runtime schema validation for roblox ts, inspired by Zod. 📦 Installation At this moment t… |
| [@rbxts/database](https://www.npmjs.com/package/@rbxts/database) | library |  |  |  | 2026-10-29 (1.0.2) |  |  |  |  |  | 82 | A simple strictly runtime typed database SDK for Roblox data-stores. |
| [roblox-ts-reflection/runtime](https://github.com/roblox-ts-reflection/runtime) | library | 646 | 0 | MIT | 2025-01-02 | 0 | 3 | 1 of 23 | — |  | 58 | 🔮 Roblox TS reflection (runtime part) Library that allows you to work with types in runtime! This package is a… |
| [@rbxts/table-authenticator](https://www.npmjs.com/package/@rbxts/table-authenticator) | library |  |  |  | 2023-08-21 (1.0.2) |  |  |  |  |  | 57 | Simple type checker for tables. |
| [@rbxts/libopen-ty](https://www.npmjs.com/package/@rbxts/libopen-ty) | library |  |  |  | 2025-03-04 (1.0.1) |  |  |  |  |  | 56 | LibOpen's ty |
| [roblox-ts-reflection/reflection](https://github.com/roblox-ts-reflection/reflection) | tool | 5 | 0 | MIT | 2025-01-01 | 0 | 3 | 0 of 8 | — |  | 51 | 🔮 Roblox TS reflection Library that allows you to work with types in runtime! [!WARNING] This library is in be… |
| [@rbxts/attributes-validate](https://www.npmjs.com/package/@rbxts/attributes-validate) | library |  |  |  | 2022-04-06 (1.3.0) |  |  |  |  |  | 48 | Package for validating instance attributes |
| [@rbxts/ty](https://www.npmjs.com/package/@rbxts/ty) | library |  |  |  | 2026-02-09 (1.0.1) |  |  |  |  |  | 36 | Type validation with detailed errors |
| [team-fireworks/tf](https://github.com/team-fireworks/tf) | library | 997 | 0 | MIT | 2025-05-08 | 0 | 1 | 0 of 1 | — |  | 32 | tf Extended version of Studio Elttob's ty Installation Pick your poison: |
| [@rbxts/z](https://www.npmjs.com/package/@rbxts/z) | library |  |  |  | 2024-08-21 (0.0.1) |  |  |  |  |  | 28 | A Runtime Typechecker for Roblox |
| [@rbxts/rotype](https://www.npmjs.com/package/@rbxts/rotype) | library |  |  |  | 2025-08-11 (0.0.5) |  |  |  |  |  | 27 | Advanced runtime type checking library |
| [@rbxts/reflector](https://www.npmjs.com/package/@rbxts/reflector) | library |  |  |  | 2023-07-13 (1.0.0) |  |  |  |  |  | 26 | Reflector: Metadata Reflection API for Roblox-TS |
| [KashTheKing/library](https://github.com/KashTheKing/library) | library | 18,969 | 3,243 | MIT | 2026-11-14 | 100 | 2 | 1 of 97 | — |  |  | KashTheKing's Library Reusable Roblox building blocks, plugins, packages, and guides. Grab what you need! Docu… |
| [wthrblx/boba](https://github.com/wthrblx/boba) | library | 1,364 | 0 | zlib | 2025-12-22 | 17 | 1 | 3 of 17 | — |  |  | Boba is a general purpose runtime typechecking library for Luau. Zero gt.build or :: any with proper Luau type… |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [osyrisrblx/t](https://github.com/osyrisrblx/t) | library | 1,150 | 543 | MIT | 2025-03-11 | 0 | 19 | 31 of 249 | yes |  |  | t A Runtime Type Checker for Roblox &nbsp; t is a module which allows you to create type definitions to check … |
| [metamethods/typed](https://github.com/metamethods/typed) | library | 861 | 0 | MIT | 2026-11-17 | 156 | 3 | 21 of 154 | yes |  |  | [!CAUTION] library is still under development; use at your own risk typed luau runtime type validation library… |
| [metatablesnow/Issa](https://github.com/metatablesnow/Issa) | library | 512 | 0 | MIT | 2026-04-13 | 21 | 1 | 2 of 21 | — |  |  | A runtime type validator with pretty errors and real types Github · Wally Page · Pesde Page [!IMPORTANT] Issa … |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |
| [PossiblePanda/RegistryFactory](https://github.com/PossiblePanda/RegistryFactory) | library | 257 | 0 | MIT | 2026-02-15 | 17 | 3 | 3 of 15 | — |  |  | What is RegistryFactory? RegistryFactory is a fully type safe registry module for Roblox Luau that makes it ea… |
| [MiaGobble/Typer](https://github.com/MiaGobble/Typer) | library | 127 | 0 | MIT | 2026-01-18 | 13 | 2 | 0 of 12 | — |  |  | Typer Strict typechecking in runtime for Roblox. What is Typer for? Typer is best suited for anything that nee… |

## 24. require paths and load order by hand; frameworks

51 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | framework | 872 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | — |  | 11,762 | Flamework Flamework is an extensible game framework. It requires typescript and offers many useful features an… |
| [FireTS/rbxts-transformer-flamework](https://github.com/FireTS/rbxts-transformer-flamework) | tool | 0 | 0 | MIT | 2025-09-03 | 0 | 4 | 42 of 183 | — |  | 7,929 |  |
| [rbxts-flamework/components](https://github.com/rbxts-flamework/components) | framework | 812 | 0 | MIT | 2025-09-03 | 0 | 2 | 10 of 82 | — |  | 5,358 |  |
| [cmumme/matter-bootstrap](https://github.com/cmumme/matter-bootstrap) | framework | 316 | 0 | None; package.json says MIT | 2025-11-20 | 0 | 1 | 1 of 9 | — |  | 311 | under rework, see v2 rework branch! @rbxts/matter bootstrap A simple class that handles everything needed to b… |
| [@rbxts/tina](https://www.npmjs.com/package/@rbxts/tina) | library |  |  |  | 2023-05-17 (0.4.0) |  |  |  |  |  | 300 | <p align="center"> |
| [Sleitnick/rbxts-proton](https://github.com/Sleitnick/rbxts-proton) | framework | 649 | 0 | MIT | 2022-11-28 | 0 | 5 | 5 of 58 | no |  | 266 | Proton Proton is an easy to use framework for Roblox game development. Like the proton of an atom, Proton aims… |
| [OverlineJunior/toucan](https://github.com/OverlineJunior/toucan) | framework | 1,736 | 3,085 | MIT | 2026-11-06 | 369 | 2 | 79 of 432 | no |  | 242 | Toucan Toucan is an opinionated Entity Component System framework for Roblox TS inspired by Rust's Bevy, favor… |
| [osyrisrblx/rbxts-knit](https://github.com/osyrisrblx/rbxts-knit) | framework | 2,022 | 0 | None; package.json says MIT | 2021-08-19 | 0 | 5 | 6 of 70 | — |  | 189 | @rbxts/knit A roblox ts package for Sleitnick's Knit framework. Differences from the Luau version of Knit 1. I… |
| [@rbxts/flamecs](https://www.npmjs.com/package/@rbxts/flamecs) | library |  |  |  | 2025-02-15 (0.1.0-rc.11) |  |  |  |  |  | 153 | Flamework + ECS = Flamecs 🔥 |
| [TheNickmaster21/crochet](https://github.com/TheNickmaster21/crochet) | framework | 638 | 0 | MIT | 2023-07-02 | 0 | 1 | 4 of 40 | — |  | 145 | Crochet Crochet is a framework for Roblox games using roblox ts. Installing In your roblox ts project, run: Ex… |
| [Mark-Marks/sapphire](https://github.com/Mark-Marks/sapphire) | framework | 2,333 | 125 | MIT | 2025-06-20 | 0 | 2 | 16 of 63 | yes | archived | 98 | ARCHIVED Sapphire has been archived due to being unmaintained and serving practically no purpose in my eyes.\ … |
| [cmumme/rbxts-loader](https://github.com/cmumme/rbxts-loader) | framework | 37 | 0 | None; package.json says MIT | 2023-08-05 | 0 | 1 | 5 of 17 | — |  | 93 | @rbxts/loader A simple module loader for Roblox TS. |
| [TrizaCorporation/TGFramework-ts](https://github.com/TrizaCorporation/TGFramework-ts) | framework | 476 | 0 | MIT | 2023-03-21 | 0 | 1 | 6 of 35 | no |  | 85 | TGFramework ts |
| [@rbxts/ohmyprvd](https://www.npmjs.com/package/@rbxts/ohmyprvd) | library |  |  |  | 2024-08-04 (0.2.0-dev.5) |  |  |  |  |  | 69 | Oh My Prvd is a delightful framework for Roblox games. |
| [canary-development/CanaryEngine](https://github.com/canary-development/CanaryEngine) | framework | 190 | 110 | MIT | 2025-03-12 | 0 | 15 | 174 of 564 | no |  | 51 | lumin/framework A feather light framework for Luau games. Prerequisites In order to use lumin/framework you mu… |
| [lumin-org/framework](https://github.com/lumin-org/framework) | framework | 0 | 0 | MIT | 2025-03-12 | 0 | 15 | 0 of 564 | no |  | 50 | lumin/framework A feather light framework for Luau games. Prerequisites In order to use lumin/framework you mu… |
| [@rbxts/prvdmwrong](https://www.npmjs.com/package/@rbxts/prvdmwrong) | library |  |  |  | 2024-08-24 (0.2.0-dev.8) |  |  |  |  | deprecated on npm | 43 | The swaggest Roblox game framework in town. |
| [@rbxts/knit-rbxts](https://www.npmjs.com/package/@rbxts/knit-rbxts) | library |  |  |  | 2025-05-19 (1.7.4) |  |  |  |  |  | 41 |  |
| [@rbxts/prvdmwrong-lifecycles](https://www.npmjs.com/package/@rbxts/prvdmwrong-lifecycles) | library |  |  |  | 2024-08-09 (0.2.0-dev.8) |  |  |  |  |  | 39 | Implements a "small" amount of lifecycle events for providers. We'll admit. We've gotten a bit too lifecycle h… |
| [MelonBytes-Studio/flamework-di-toolkit](https://github.com/MelonBytes-Studio/flamework-di-toolkit) | framework | 102 | 110 | MIT | 2025-05-18 | 0 | 2 | 0 of 6 | — |  | 36 | 💉 flamework dependency injection toolkit Library that buffs flamework dependency injection system ✒️ Credits S… |
| [@rbxts/ohmyprvd-lifecycles](https://www.npmjs.com/package/@rbxts/ohmyprvd-lifecycles) | library |  |  |  | 2024-08-03 (0.2.0-dev.2) |  |  |  |  |  | 35 | Implements a "small" amount of lifecycle events for providers. |
| [@rbxts/hero-framework](https://www.npmjs.com/package/@rbxts/hero-framework) | library |  |  |  | 2024-05-19 (1.0.0) |  |  |  |  |  | 34 | Generated by [Rojo](https://github.com/rojo-rbx/rojo) 7.4.1. |
| [@rbxts/providerservice](https://www.npmjs.com/package/@rbxts/providerservice) | library |  |  |  | 2025-12-09 (1.0.0) |  |  |  |  |  | 27 | A lightweight roblox-ts framework offering Service creation and client-server separation and usage |
| [Quenty/NevermoreEngine](https://github.com/Quenty/NevermoreEngine) | framework | 119,422 | 68,761 | MIT | 2026-12-11 | 1,465 | 69 | 1186 of 5666 | yes |  |  | Nevermore ModuleScript loader with reusable and easy unified server client modules for faster game development… |
| [fabideveloper/Loren-Framework](https://github.com/fabideveloper/Loren-Framework) | framework | 16,037 | 47,801 | MIT | 2026-09-29 | 57 | 2 | 7 of 48 | no |  |  | Docs · Getting started · Upgrading from 1.5.1 · npm Loren Loren is a framework for Roblox games written in Lua… |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [nxtlvlrbx/cyclone](https://github.com/nxtlvlrbx/cyclone) | framework | 10,134 | 0 | MIT | 2025-02-02 | 0 | 2 | 12 of 91 | — |  |  | An implementation of the Order framework for Roblox, coupled with commonly used modules and utilities. Created… |
| [featherfall-org/quill](https://github.com/featherfall-org/quill) | framework | 4,209 | 0 | MIT | 2026-08-03 | 43 | 6 | 17 of 53 | no |  |  | Quill The best all in one lightweight Roblox game framework. <img alt "Pesde" src "https://img.shields.io/badg… |
| [prvdmwrong/prvdmwrong](https://github.com/prvdmwrong/prvdmwrong) | framework | 3,807 | 195 | MPL-2.0 | 2025-12-29 | 14 | 8 | 78 of 628 | — |  |  | 💥 Luau's Unstoppable Force [!WARNING] Prvd 'M Wrong is unfinished. Do not use Prvd 'M Wrong for production. Lu… |
| [teamfireworks/rose](https://github.com/teamfireworks/rose) | tool | 3,346 | 0 | MIT | 2026-06-29 | 27 | 2 | 4 of 27 | yes |  |  | Rose is a next generation Roblox monorepository toolchain handling: Workspace members and dependencies Alias t… |
| [YetAnotherClown/planck](https://github.com/YetAnotherClown/planck) | framework | 3,329 | 1,096 | MIT | 2026-09-24 | 22 | 9 | 21 of 105 | — |  |  | Planck, an ECS Scheduler An Agnostic Scheduler, inspired by Bevy Schedules and Flecs Pipelines and Phases. Ins… |
| [ImAvafe/Moonlets](https://github.com/ImAvafe/Moonlets) | library | 1,601 | 137 | MIT | 2026-01-26 | 1 | 3 | 14 of 71 | no |  |  | Unopinionated utility modules for Roblox and Luau. Modules 🧩 Module Install Description Learn Wrapper Wally Bi… |
| [ryancundiff/chief](https://github.com/ryancundiff/chief) | framework | 1,594 | 984 | MIT | 2026-11-30 | 16 | 2 | 2 of 16 | yes |  |  | Chief A strictly and fully typed, tested Luau module framework for Roblox, inspired by Sleitnick's Knit and by… |
| [AlexeyLegasov63/leafframeworkrbx](https://github.com/AlexeyLegasov63/leafframeworkrbx) | framework | 1,441 | 0 | MIT | 2026-10-13 | 24 | 1 | 11 of 45 | — |  |  | 🍃 Leaf A lightweight, strongly typed lifecycle framework for Roblox. Leaf is a Roblox framework built around S… |
| [teamhydrogen/hydrogen](https://github.com/teamhydrogen/hydrogen) | framework | 1,437 | 40 | MIT | 2026-08-03 | 31 | 2 | 27 of 69 | yes |  |  | Hydrogen Batteries Included Game Framework. Wally Pesde LPM Roblox games get complex. More systems, more code,… |
| [ratplier/artwork](https://github.com/ratplier/artwork) | framework | 1,034 | 0 | MIT | 2025-07-05 | 0 | 2 | 20 of 81 | no |  |  | artwork the framework for everything roblox made with love by @ratplier api and syntax inspired by flamework a… |
| [Distracted-Games/ModuleLoader](https://github.com/Distracted-Games/ModuleLoader) | framework | 791 | 0 | MIT | 2026-09-16 | 10 | 2 | 1 of 7 | — |  |  | ModuleLoader A robust, two pass, Promise driven bootstrapper for modern Roblox experiences. If you've ever had… |
| [r-iva9/Allure](https://github.com/r-iva9/Allure) | tool | 755 | 0 | MIT | 2026-04-19 | 57 | 4 | 2 of 75 | no |  |  | Fully Typesafe DI IoC Node & Worker Framework for Luau. The loader core of the Allure Ecosystem. Inspired by ‎… |
| [froststarinteractive/hermes](https://github.com/froststarinteractive/hermes) | library | 493 | 0 | MIT | 2025-09-18 | 0 | 4 | 1 of 34 | no |  |  | https://hermes.luau.page |
| [LDGerrits/Bootstrapper](https://github.com/LDGerrits/Bootstrapper) | framework | 424 | 768 | MIT | 2026-11-21 | 70 | 3 | 5 of 63 | yes |  |  | Bootstrapper A lightweight, agnostic module loader and scheduler for Roblox. Eliminate load order bugs and rac… |
| [NOTDEV14/Order](https://github.com/NOTDEV14/Order) | framework | 404 | 0 | MIT | 2026-01-19 | 2 | 2 | 3 of 9 | — |  |  |  |
| [Sleitnick/Knit](https://github.com/Sleitnick/Knit) | framework | 387 | 74 | MIT | 2024-07-31 | 0 | 36 | 34 of 413 | no | no longer maintained |  | :warning: No Longer Maintained :warning: Knit has been archived and will no longer receive updates. Please rea… |
| [ewd3v/luau_scheduler](https://github.com/ewd3v/luau_scheduler) | framework | 376 | 342 | MIT | 2026-09-27 | 44 | 2 | 7 of 41 | yes |  |  | Scheduler A hierarchical, dependency sorted scheduler for Luau Documentation |
| [isophes/deknit](https://github.com/isophes/deknit) | framework | 361 | 71 | MIT | 2024-08-12 | 0 | 37 | 7 of 437 | yes | no longer maintained |  | :warning: Knit is no longer maintained. :warning: Knit has been archived and will no longer receive updates. I… |
| [intervinn/wirebox](https://github.com/intervinn/wirebox) | framework | 319 | 94 | MIT | 2026-01-10 | 6 | 1 | 0 of 12 | — |  |  | Wirebox The Luau Dependency Injection container based on constructors. Features Designed to work with typical … |
| [Levnth/Modula](https://github.com/Levnth/Modula) | framework | 94 | 0 | MIT | 2025-10-12 | 0 | 1 | 0 of 11 | — |  |  | Modula Modula is a strictly typed, lightweight, and Promise driven module loader for Roblox. It automatically … |
| [isophes/Nuclear](https://github.com/isophes/Nuclear) | framework | 39 | 0 | MIT | 2024-04-24 | 0 | 2 | 0 of 23 | no |  |  | Nuclear The only module loader you need. What is Nuclear It's a simple bootstrapper. You just run a line of co… |
| [lumin-dev/LuminFramework](https://github.com/lumin-dev/LuminFramework) | framework | 0 | 0 | MIT | 2025-03-12 | 0 | 15 | 0 of 564 | no |  |  | lumin/framework A feather light framework for Luau games. Prerequisites In order to use lumin/framework you mu… |
| [NotKisoMomo/ArTex](https://github.com/NotKisoMomo/ArTex) | framework | 0 | 0 | MIT | 2026-05-13 | 12 | 1 | 0 of 12 | — |  |  | ArTex ArTex is a full stack game framework for Roblox. Define your services, managers, and controllers once Ar… |
| [SackBart/RePath-Roblox](https://github.com/SackBart/RePath-Roblox) | tool | 0 | 0 | BSD | 2026-04-19 | 26 | 3 | 2 of 22 | — |  |  | RePath RePath is an Extension that watches your Explorer. When you move a ModuleScript to a new location, RePa… |
| [Wharkk/titanium](https://github.com/Wharkk/titanium) | framework | 0 | 0 | MIT | 2026-02-11 | 26 | 1 | 0 of 26 | — |  |  | ⚡ Titanium Framework Production ready Roblox framework with built in data architecture, client replication, an… |

## 4. No real enums or cases with data

7 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [roblox-aurora/rbx-variant](https://github.com/roblox-aurora/rbx-variant) | library | 296 | 0 | MPL-2.0 | 2022-12-30 | 0 | 2 | 1 of 13 | — |  | 183 | Variant ( for Roblox ) This is a roblox typescript variant (heh, pun) of Variant . See the Variant documentati… |
| [R-unic/flamework-meta-utility](https://github.com/R-unic/flamework-meta-utility) | library | 68 | 0 | None; package.json says ISC | 2025-06-23 | 0 | 2 | 1 of 14 | — |  | 150 | @rbxts/flamework meta utils Metadata utility and utility macros for Flamework Macros enumKey&lt; E, V&gt; () R… |
| [@rbxts/better-variant](https://www.npmjs.com/package/@rbxts/better-variant) | library |  |  |  | 2024-06-30 (0.0.9) |  |  |  |  |  | 111 | Upstream of the variant library for Roblox. |
| [howmanysmall/enumerator](https://github.com/howmanysmall/enumerator) | library | 709 | 185 | MIT | 2021-11-03 | 0 | 3 | 7 of 52 | no |  | 84 | enumerator enumerations in pure Luau, following an api almost identical to enumerate. |
| [@rbxts/rbxts-pattern](https://www.npmjs.com/package/@rbxts/rbxts-pattern) | library |  |  |  | 2022-04-06 (1.0.2) |  |  |  |  |  | 58 | <h1 align="center">ts-pattern</h1> |
| [@rbxts/ts-pattern](https://www.npmjs.com/package/@rbxts/ts-pattern) | library |  |  |  | 2024-10-14 (0.0.1) |  |  |  |  |  | 44 | ts-pattern adaption for roblox-ts |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |

## 33. No official sync tool that fits

22 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [LDGerrits/rogen](https://github.com/LDGerrits/rogen) | tool | 54,478 | 93,385 | MIT | 2026-12-14 | 3,095 | 4 | 275 of 2451 | yes |  |  | Rogen A Rojo superset that keeps each feature's server and client code in one folder. Rogen generates the Rojo… |
| [conception-world/Yeet](https://github.com/conception-world/Yeet) | tool | 10,460 | 0 | None | 2026-09-17 | 98 | 2 | 31 of 88 | yes |  |  | Yeet Bidirectional sync between Roblox Studio and IDEs (VS Code / Antigravity), with a three pane conflict res… |
| [devmarissa/rbxsync](https://github.com/devmarissa/rbxsync) | tool | 8,815 | 2,699 | Its own | 2026-07-25 | 396 | 4 | 73 of 389 | yes |  |  | RbxSync Bidirectional sync between Roblox Studio and filesystem. Full property preservation, git integration, … |
| [argon-rbx/argon-roblox](https://github.com/argon-rbx/argon-roblox) | tool | 7,612 | 0 | Apache-2.0 | 2026-05-21 | 14 | 6 | 44 of 167 | no |  |  | Full featured tool for Roblox development Argon Roblox Argon Roblox Studio plugin allows two way sync of code … |
| [Wharkk/RoGit](https://github.com/Wharkk/RoGit) | tool | 6,314 | 0 | MIT | 2026-11-25 | 26 | 1 | 0 of 26 | — | deprecated |  | ⚠️ Deprecation notice: This plugin will be deprecated and archived in favor of RoGit CLI , which is currently … |
| [iWECHAMPIONSi/rbx_rojo_obj.nvim](https://github.com/iWECHAMPIONSi/rbx_rojo_obj.nvim) | tool | 5,193 | 0 | MIT | 2026-11-05 | 75 | 2 | 18 of 72 | — |  |  | rbx rojo obj A keyboard first Neovim browser for creating Roblox objects and scripts in Rojo projects, editing… |
| [Ransomwave/azul](https://github.com/Ransomwave/azul) | tool | 4,975 | 0 | GPL | 2026-11-04 | 461 | 12 | 148 of 462 | no |  |  | Azul Azul is a two way synchronization tool between Roblox Studio and your local filesystem with full Luau LSP… |
| [jerr3n/verde](https://github.com/jerr3n/verde) | tool | 3,396 | 2,542 | MPL-2.0 | 2026-11-09 | 25 | 1 | 0 of 23 | — |  |  |  |
| [Proscled/rogit](https://github.com/Proscled/rogit) | tool | 3,276 | 0 | MPL-2.0 | 2026-11-02 | 35 | 1 | 2 of 35 | yes |  |  | RoGit Branches for your Roblox places: maps, models, UI, meshes and terrain. Make a branch, build in it, see w… |
| [dvitash/verde](https://github.com/dvitash/verde) | tool | 3,261 | 0 | None | 2026-07-10 | 158 | 5 | 36 of 145 | no |  |  | Verde A Roblox Studio + Properties Emulator VS Code extension. Verde allows to view your entire datamodel from… |
| [Jianbe-03/SilkDiff](https://github.com/Jianbe-03/SilkDiff) | tool | 2,976 | 0 | None | 2026-08-28 | 32 | 2 | 7 of 32 | yes |  |  | 🧵 SilkDiff Sync your Roblox game with local files using diffs. SilkDiff lets you export your entire Roblox gam… |
| [qflen/rojohub](https://github.com/qflen/rojohub) | tool | 1,845 | 249 | MIT | 2026-10-29 | 3 | 1 | 0 of 3 | yes |  |  | RojoHub One local hub for many Rojo projects and many Roblox Studio windows. One binary for macOS, Windows and… |
| [Barocena/RBX-Fileview](https://github.com/Barocena/RBX-Fileview) | tool | 1,745 | 257 | None | 2026-07-02 | 34 | 1 | 7 of 34 | no |  |  | RBX Fileview Human readable, diff friendly dumper for Roblox place and model files. Installation GitHub Releas… |
| [v-champion/nexus-sync](https://github.com/v-champion/nexus-sync) | tool | 1,190 | 0 | MIT | 2025-05-23 | 0 | 3 | 3 of 37 | — |  |  | Roblox Nexus Sync Displays Roblox Studio output to an output channel in Visual Studio Code, with added Rojo/Ar… |
| [lClayk/Rojo-Manager](https://github.com/lClayk/Rojo-Manager) | tool | 872 | 375 | GPL | 2026-12-07 | 65 | 1 | 5 of 63 | yes |  |  | Rojo Manager A tray app for Windows and macOS that runs the Rojo servers for all your Roblox projects, with an… |
| [josephh310/rojo-tools](https://github.com/josephh310/rojo-tools) | tool | 332 | 0 | MIT | 2026-04-14 | 22 | 1 | 0 of 22 | — |  |  | rojo tools A collection of Lune scripts for managing Roblox places with Rojo. These scripts automate common wo… |
| [argon-rbx/argon](https://github.com/argon-rbx/argon) | tool | 14 | 0 | Apache-2.0 | 2026-05-18 | 21 | 10 | 46 of 676 | yes |  |  | Full featured tool for Roblox development Argon Argon is a powerful CLI that improves Roblox development exper… |
| [0hirume/rojo-schema](https://github.com/0hirume/rojo-schema) | tool | 0 | 0 | None; Cargo.toml says MIT OR Apache-2.0 | 2026-10-28 | 72 | 3 | 9 of 72 | yes |  |  | rojo schema JSON Schema completion, documentation, and validation for Rojo project and JSON model files. Usage… |
| [LithHash/Fuse](https://github.com/LithHash/Fuse) | tool | 0 | 0 | MPL-2.0 | 2026-06-13 | 8 | 1 | 1 of 7 | no |  |  | Fuse Fuse turns a Roblox .rbxl / .rbxm into a folder tree, then builds it back again. Use it to: decompile pla… |
| [murdealtax/vake](https://github.com/murdealtax/vake) | tool | 0 | 0 | MIT | 2025-06-19 | 0 | 1 | 0 of 31 | — |  |  | Vake is an unopinionated build system written in Rust to build and sync projects to Roblox Studio. It allows y… |
| [spomge/Switchy](https://github.com/spomge/Switchy) | tool | 0 | 0 | None | 2025-10-16 | 0 | 4 | 0 of 14 | — |  |  | Switchy Switchy is the fastest way to work in Roblox Studio and Any Code Editor . Switchy emulates native Robl… |
| [teckhoff/rojo-runner](https://github.com/teckhoff/rojo-runner) | tool | 0 | 0 | MIT | 2026-08-06 | 10 | 2 | 0 of 9 | — |  |  | Rojo Runner Rojo project support and automatic run configuration management for Roblox projects in JetBrains I… |

## 8. Errors are plain text

16 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [roblox-aurora/rbx-log](https://github.com/roblox-aurora/rbx-log) | library | 802 | 0 | MIT | 2026-10-28 | 2 | 2 | 13 of 45 | — |  | 7,808 | Not associated with BLAMMO ; ) Structured logging library for Roblox, akin to (and inspired by) serilog. It us… |
| [Dionysusnu/rbxts-rust-classes](https://github.com/Dionysusnu/rbxts-rust-classes) | library | 1,607 | 668 | MPL-2.0 | 2024-09-19 | 0 | 3 | 42 of 232 | yes |  | 633 | @rbxts/rust classes Typescript implementations of Rust's std types Currently includes: Option\ Result\ Vec\ It… |
| [howmanysmall/rbxts-sleitnick-log](https://github.com/howmanysmall/rbxts-sleitnick-log) | library | 634 | 0 | MIT | 2024-03-21 | 0 | 2 | 2 of 13 | — |  | 121 | rbxts sleitnick log Types for Sleitnick's Log library There are a few differences from the original library: T… |
| [Axzurey/oxalate](https://github.com/Axzurey/oxalate) | library | 429 | 0 | None; package.json says ISC | 2025-04-25 | 0 | 1 | 0 of 4 | — |  | 61 | A roblox ts library to streamline working with data |
| [R-unic/rbx-ez-log](https://github.com/R-unic/rbx-ez-log) | library | 56 | 0 | None; package.json says ISC | 2026-01-13 | 1 | 1 | 1 of 5 | — |  | 52 | @rbxts/ez log A very flexible and modifiable, yet simple logger class |
| [Eisverygoodletter/rbxts-result](https://github.com/Eisverygoodletter/rbxts-result) | library | 64 | 0 | None; package.json says ISC | 2023-07-04 | 0 | 1 | 2 of 9 | — |  | 46 | @rbxts/result An implementation of Rust like Result s for roblox ts . This package makes writing functions tha… |
| [mutex-lock/sentry-roblox](https://github.com/mutex-lock/sentry-roblox) | library | 853 | 0 | BSD | 2025-07-08 | 0 | 6 | 18 of 130 | no |  | 41 | View Docs Sentry is a developer first error tracking and performance monitoring platform that helps developers… |
| [daymxn/rlog](https://github.com/daymxn/rlog) | library | 958 | 553 | Apache-2.0 | 2024-09-03 | 0 | 1 | 1 of 7 | no |  | 38 | Context based server side logging solution for ROBLOX projects. Demo Installation Install rLog with your prefe… |
| [@rbxts/logger](https://www.npmjs.com/package/@rbxts/logger) | library |  |  |  | 2025-11-25 (1.0.2) |  |  |  |  |  | 38 | A lightweight and flexible logger utility for Roblox projects. Supports message templates for clean, readable … |
| [cool-organization/rbx-react-error-boundary](https://github.com/cool-organization/rbx-react-error-boundary) | library | 260 | 0 | None; package.json says MIT | 2023-08-04 | 0 | 1 | 0 of 2 | — |  | 37 |  |
| [@rbxts/peek](https://www.npmjs.com/package/@rbxts/peek) | library |  |  |  | 2025-09-15 (1.0.3) |  |  |  |  |  | 36 | A simple logging library for Roblox |
| [@rbxts/try](https://www.npmjs.com/package/@rbxts/try) | library |  |  |  | 2024-09-10 (0.0.1) |  |  |  |  |  | 32 | No yield and no error callback wrapper |
| [@rbxts/fp-source](https://www.npmjs.com/package/@rbxts/fp-source) | library |  |  |  | 2026-09-07 (0.1.0) |  |  |  |  |  | 29 | Practical, lightweight functional programming primitives for roblox-ts. |
| [lukadev-0/util.luau](https://github.com/lukadev-0/util.luau) | library | 1,244 | 1,372 | MIT | 2025-09-03 | 0 | 3 | 9 of 90 | yes |  |  | util.luau A collection of useful utilities for Luau. util.luau is a collection of type safe utilities for Luau… |
| [Crecentez/Roblox-Logger-Module](https://github.com/Crecentez/Roblox-Logger-Module) | library | 343 | 0 | MIT | 2026-06-20 | 8 | 1 | 1 of 8 | — |  |  | Logger.luau A strict typed logging utility for Roblox projects. Provides categorized logging, per logger filte… |
| [yoheiyayoi/Resulty](https://github.com/yoheiyayoi/Resulty) | library | 197 | 0 | MIT | 2025-11-30 | 0 | 2 | 0 of 7 | — |  |  | Resulty Rust style Result type for Luau. No more pcall spaghetti. [!WARNING] This library is still in beta, so… |

## 34. No official package manager

5 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [coconut-crew/aya](https://github.com/coconut-crew/aya) | tool | 4,915 | 2,004 | MIT | 2026-12-12 | 83 | 4 | 9 of 81 | yes |  |  | aya package design build.luau equivalent of build.rs Workspace the thing u actually work in / edit code in, th… |
| [teamfireworks/rose](https://github.com/teamfireworks/rose) | tool | 3,346 | 0 | MIT | 2026-06-29 | 27 | 2 | 4 of 27 | yes |  |  | Rose is a next generation Roblox monorepository toolchain handling: Workspace members and dependencies Alias t… |
| [TheExeDEV/crater](https://github.com/TheExeDEV/crater) | tool | 22 | 0 | MIT | 2026-11-26 | 148 | 1 | 0 of 148 | yes | deprecated |  | crater If you can support author: Place A project manager for Luau and Roblox, written in C on .NET 10. One cr… |
| [ember-luau/ember](https://github.com/ember-luau/ember) | tool | 10 | 48 | MIT | 2026-12-04 | 164 | 4 | 5 of 164 | yes |  |  | ember A package manager built for Luau. The command is embr . Browse packages · Docs · Policies The CLI for em… |
| [daimond113/pesde](https://github.com/daimond113/pesde) | tool | 0 | 0 | MIT | 2026-11-24 | 145 | 17 | 10 of 703 | yes |  |  | pesde is a package manager for the Luau programming language, designed to prevent runtime lock in. Installatio… |

## 2. Typo reads nil or makes a global

1 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Bytebit-Org/roblox-StrictMap](https://github.com/Bytebit-Org/roblox-StrictMap) | library | 83 | 286 | MIT | 2022-04-05 | 0 | 1 | 1 of 10 | yes |  | 79 | Strict Map Strict Map is a simple class that looks like a regular map but that throws if indexed by a missing … |

## 28. Testing means opening Studio

47 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [littensy/rbxts-jest](https://github.com/littensy/rbxts-jest) | tool | 6 | 1 | MIT | 2026-10-02 | 15 | 3 | 2 of 32 | — |  | 54,395 | @rbxts/jest TypeScript type definitions for Jest Lua. npm package → TypeScript type definitions for Jest Lua a… |
| [@rbxts/ui-labs](https://www.npmjs.com/package/@rbxts/ui-labs) | library |  |  |  | 2025-10-31 (2.4.2) |  |  |  |  |  | 11,222 | Utilities for UI-Labs, a storybook-like plugin for roblox |
| [roblox-ts/testez](https://github.com/roblox-ts/testez) | tool | 196 | 0 | Apache-2.0 | 2022-05-27 | 0 | 29 | 0 of 212 | yes |  | 4,571 | TestEZ BDD style Roblox Lua testing framework &nbsp; TestEZ can run within Roblox itself, as well as inside Le… |
| [@rbxts/rewire](https://www.npmjs.com/package/@rbxts/rewire) | library |  |  |  | 2022-06-28 (0.3.0) |  |  |  |  |  | 2,876 | Roblox Typescript bindings for Rewire |
| [@rbxts/lapis-mockdatastore](https://www.npmjs.com/package/@rbxts/lapis-mockdatastore) | library |  |  |  | 2024-11-03 (0.3.7) |  |  |  |  |  | 2,759 | ## Warning This is not a fully featured mock DataStoreService. It's intended to test [Lapis](https://github.co… |
| [brandondkong/lunit](https://github.com/brandondkong/lunit) | tool | 3,151 | 1,645 | MIT | 2026-11-27 | 112 | 3 | 17 of 156 | yes |  | 2,566 | @rbxts/lunit A TypeScript testing framework for Roblox and Lune. Write tests once, run them in Studio against … |
| [R-unic/runit](https://github.com/R-unic/runit) | tool | 319 | 224 | MIT | 2026-05-14 | 11 | 2 | 18 of 76 | — |  | 1,265 | Runit pronounced "R Unit" A unit testing library for Roblox heavily inspired by xUnit from C [!CAUTION] Depend… |
| [bjlarouche/storyblox](https://github.com/bjlarouche/storyblox) | tool | 34,092 | 0 | MIT | 2026-10-10 | 677 | 1 | 4 of 584 | yes |  | 517 | storyblox This package is a work in progress. UI component explorer for roblox ts developers Overview Storyblo… |
| [christopher-buss/rbxts-jest-extended](https://github.com/christopher-buss/rbxts-jest-extended) | tool | 2,780 | 4,554 | MIT | 2026-06-27 | 155 | 1 | 17 of 153 | yes |  | 416 | @rbxts/jest extended Additional Jest matchers for roblox ts. Port of jest extended. Installation Setup Or add … |
| [christopher-buss/rbxts-jest-utils](https://github.com/christopher-buss/rbxts-jest-utils) | tool | 47 | 4 | MIT | 2026-03-19 | 12 | 1 | 2 of 12 | no |  | 397 | @rbxts/jest utils A collection of utilities for testing roblox ts code with Jest. Installation Peer dependency… |
| [Bytebit-Org/fitumi](https://github.com/Bytebit-Org/fitumi) | tool | 248 | 580 | MIT | 2021-11-02 | 0 | 2 | 2 of 63 | yes |  | 342 | Fake It 'Till You Make It Fake It 'Till You Make It, or fitumi, is a Lua faking library intended for helping t… |
| [white-dragon-core/test-cloud-testez](https://github.com/white-dragon-core/test-cloud-testez) | tool | 565 | 2,653 | None; package.json says MIT | 2026-05-13 | 3 | 3 | 8 of 32 | yes |  | 196 | Roblox Cloud TestEZ 测试工具 在 Roblox Cloud 环境中运行 TestEZ 测试的轻量级工具 内置 TestEZ，无需外部依赖。 🎯 核心特性 ✅ 内置 TestEZ 无需 Wally 或 … |
| [daymxn/rbxts-expect](https://github.com/daymxn/rbxts-expect) | tool | 2,895 | 2,317 | Apache-2.0 | 2024-11-29 | 0 | 2 | 11 of 82 | yes |  | 155 | Test agnostic assertion library for ROBLOX. Demo Installation Install expect with your preferred package manag… |
| [Unreal-Works/roblox-coverage](https://github.com/Unreal-Works/roblox-coverage) | tool | 5,796 | 1,517 | MIT | 2026-01-06 | 61 | 1 | 9 of 61 | yes |  | 127 | Roblox Coverage Code coverage instrumentation for Roblox Luau modules. This library injects lightweight probes… |
| [@rbxts/hmr](https://www.npmjs.com/package/@rbxts/hmr) | library |  |  |  | 2024-12-03 (0.1.3) |  |  |  |  |  | 118 | This package hot-reloads modules in roblox studio with an isolated environment and avoids module caching. |
| [@rbxts/hot-reloader](https://www.npmjs.com/package/@rbxts/hot-reloader) | library |  |  |  | 2024-11-13 (0.5.0) |  |  |  |  |  | 95 | Modules hot reload solution for Roblox. |
| [VernandoGames/MockDataStoreService](https://github.com/VernandoGames/MockDataStoreService) | tool | 0 | 0 | None; package.json says MIT | 2021-10-06 | 0 | 2 | 0 of 27 | no |  | 88 | Typings for Buildthomas's MockDataStoreService |
| [Shadercloud/rbxts-react-screenshot-plugin](https://github.com/Shadercloud/rbxts-react-screenshot-plugin) | tool | 1,830 | 1,645 | MIT | 2026-09-01 | 11 | 1 | 1 of 11 | — |  | 80 | Roblox HTTP UI Screenshot Capture a roblox ts React component as a PNG, straight from its .tsx source, through… |
| [easy-games/mock-memory-store-service](https://github.com/easy-games/mock-memory-store-service) | tool | 261 | 107 | MIT | 2022-02-02 | 0 | 3 | 4 of 22 | yes |  | 78 | MockMemoryStoreService Emulation of Roblox's MemoryStoreService for offline development and testing This is a … |
| [@rbxts/tester](https://www.npmjs.com/package/@rbxts/tester) | library |  |  |  | 2026-05-29 (0.1.0) |  |  |  |  |  | 63 | Minimal jest-like test framework for roblox-ts |
| [thecogumeta/rbx-specium](https://github.com/thecogumeta/rbx-specium) | tool | 385 | 340 | None; package.json says ISC | 2026-04-07 | 20 | 1 | 3 of 20 | no |  | 61 | Specium A simple and flexible testing framework for Roblox View docs Why Specium? Testing in Roblox usually me… |
| [@rbxts/rbxts-jest](https://www.npmjs.com/package/@rbxts/rbxts-jest) | library |  |  |  | 2025-11-25 (0.0.2) |  |  |  |  |  | 54 | rbxts-jest is a testing library for Roblox-TS |
| [@rbxts/mockdatastore](https://www.npmjs.com/package/@rbxts/mockdatastore) | library |  |  |  | 2025-06-27 (0.0.2) |  |  |  |  |  | 47 |  |
| [littensy/midori](https://github.com/littensy/midori) | tool | 441 | 0 | MIT | 2024-12-04 | 0 | 3 | 3 of 27 | — |  | 39 | Midori A testing library for Roblox. |
| [R-unic/rcov](https://github.com/R-unic/rcov) | tool | 24 | 0 | None; package.json says ISC | 2025-03-16 | 0 | 1 | 0 of 3 | — |  | 36 |  |
| [@rbxts/assert_eq](https://www.npmjs.com/package/@rbxts/assert_eq) | library |  |  |  | 2022-04-06 (1.0.0) |  |  |  |  |  | 30 |  |
| [AmaarEbrahim/porcupine](https://github.com/AmaarEbrahim/porcupine) | tool | 119 | 0 | None; package.json says MIT | 2024-08-15 | 0 | 1 | 0 of 2 | — |  | 24 | Overview Simple Roblox BDD testing framework inspired by TestEZ. Written in TypeScript. |
| [roblaudio/zest](https://github.com/roblaudio/zest) | tool | 494 | 0 | MPL-2.0 | 2025-07-15 | 0 | 1 | 0 of 1 | — |  | 20 | Zest Zest is a general testing library for roblox ts inspired by tiniest. Installation Example A real spec fro… |
| [Anime-Vanguards/roblox-engine-emulator](https://github.com/Anime-Vanguards/roblox-engine-emulator) | tool | 145,992 | 1,641 | GPL | 2026-12-14 | 1,894 | 11 | 7 of 1851 | yes |  |  | r engine — Emulated Roblox Engine in Rust r engine runs Roblox Luau code outside Roblox Studio and the Roblox … |
| [christopher-buss/jest-roblox-cli](https://github.com/christopher-buss/jest-roblox-cli) | tool | 46,423 | 119,699 | MIT | 2026-12-14 | 768 | 3 | 218 of 766 | yes |  |  | jest roblox cli @isentinel/jest roblox is a package used to run roblox ts and Luau tests inside Roblox and get… |
| [Anime-Vanguards/roblox-ui-renderer](https://github.com/Anime-Vanguards/roblox-ui-renderer) | tool | 35,236 | 525 | GPL | 2026-12-14 | 675 | 5 | 2 of 643 | yes |  |  | r interface — Offline Renderer for Roblox UI r interface runs Roblox UI code in an emulated engine outside Rob… |
| [revvy02/rodeo](https://github.com/revvy02/rodeo) | tool | 33,599 | 6,495 | MIT | 2026-12-07 | 435 | 2 | 47 of 526 | yes |  |  | rodeo rodeo is a CLI for Roblox Studio, with access to the full Studio runtime plus a standard library for the… |
| [PRMS-magnet/jest-portable](https://github.com/PRMS-magnet/jest-portable) | tool | 31,841 | 1,193 | MIT | 2026-10-25 | 1 | 1 | 0 of 1 | — |  |  | Jest Portable Jest Roblox for Lute Started: 2026 07 27 Last major update: 2026 10 15 Last updated: 2026 10 25 … |
| [Scythe-Technology/luau-roblox](https://github.com/Scythe-Technology/luau-roblox) | tool | 26,404 | 449 | MIT | 2026-11-17 | 14 | 1 | 14 of 76 | — | deprecated |  | luau roblox A luau library to manipulate Roblox instances from place/model files. Usage Setup the library, ide… |
| [jsdotlua/jest-lua](https://github.com/jsdotlua/jest-lua) | tool | 23,213 | 33,300 | MIT | 2024-12-23 | 0 | 5 | 63 of 440 | yes |  |  | Jest Lua Delightful Lua Testing. Jest Lua can currently only run inside of Roblox. Help is wanted to get it ru… |
| [PepeElToro41/ui-labs](https://github.com/PepeElToro41/ui-labs) | tool | 14,776 | 120 | GPL | 2026-08-13 | 24 | 15 | 45 of 197 | no |  |  | UI Labs UI Labs is a Storybook like plugin for roblox that allows you to visualize stories in real time withou… |
| [flipbook-labs/flipbook](https://github.com/flipbook-labs/flipbook) | tool | 13,178 | 4,760 | MIT | 2026-12-04 | 157 | 11 | 60 of 404 | yes |  |  | Flipbook Flipbook is a storybook plugin for Roblox Studio. It renders each piece of your UI on its own, in a s… |
| [buildthomas/MockDataStoreService](https://github.com/buildthomas/MockDataStoreService) | tool | 1,615 | 2,509 | Apache-2.0 | 2023-03-18 | 0 | 8 | 36 of 172 | no |  |  | MockDataStoreService Emulation of Roblox's DataStoreService for seamless offline development & testing &nbsp; … |
| [itsfrank/frktest](https://github.com/itsfrank/frktest) | tool | 1,358 | 258 | MIT | 2025-09-07 | 0 | 2 | 6 of 88 | — |  |  | frktest A basic unit test framework for standalone Luau. I developed this mostly for myself at a time where th… |
| [omarcoaraujo/scrim](https://github.com/omarcoaraujo/scrim) | tool | 1,340 | 879 | MIT | 2026-10-30 | 66 | 1 | 5 of 66 | yes |  |  | Integration testing for Roblox games, driven by bots. Features Specs run inside a real multiplayer Studio sess… |
| [hardlyardi/runtest](https://github.com/hardlyardi/runtest) | tool | 970 | 595 | MIT | 2025-07-03 | 0 | 1 | 0 of 17 | — |  |  | Runtest Runtest is a testing framework designed for easily constructing robust testing environments in lune. e… |
| [lest-luau/lest](https://github.com/lest-luau/lest) | tool | 933 | 1,588 | MIT | 2026-10-02 | 40 | 2 | 0 of 39 | yes |  |  | Lest Test, lest your code break. Delightful Luau testing — everywhere Luau runs. Lest is a testing toolchain f… |
| [revvy02/jestir](https://github.com/revvy02/jestir) | tool | 772 | 0 | None | 2025-11-24 | 0 | 1 | 2 of 28 | yes |  |  | jest rodeo CLI companion for jest luau. Run your tests in your current Studio session, via Roblox Cloud execut… |
| [PRMS-magnet/luau-run](https://github.com/PRMS-magnet/luau-run) | tool | 593 | 702 | MIT | 2026-10-25 | 2 | 1 | 0 of 2 | — |  |  | Luau Run Luau and Roblox test runner Started: 2026 07 25 Last major update: 2026 10 15 Last updated: 2026 10 2… |
| [Roblox/testez](https://github.com/Roblox/testez) | tool | 554 | 2,017 | Apache-2.0 | 2023-01-30 | 0 | 25 | 12 of 185 | yes |  |  | TestEZ BDD style Roblox Lua testing framework &nbsp; TestEZ can run within Roblox itself, as well as inside Le… |
| [synpixel/rbx-faker](https://github.com/synpixel/rbx-faker) | library | 394 | 0 | MIT | 2023-09-13 | 0 | 2 | 3 of 32 | — |  |  | Faker A library that generates Roblox data such as group icons and display names, inspired by faker js. View d… |
| [sayhisam1/Rewire](https://github.com/sayhisam1/Rewire) | tool | 94 | 0 | MIT | 2022-06-28 | 0 | 3 | 2 of 21 | — |  |  | Rewire is a Roblox library that makes adding HotReload functionality easy. What's Hot Reloading? Hot Reloading… |

## 32. No official language server

10 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [lopi-py/luau-lsp.nvim](https://github.com/lopi-py/luau-lsp.nvim) | tool | 1,336 | 293 | MIT | 2026-08-17 | 15 | 4 | 72 of 200 | yes |  |  | luau lsp.nvim A luau lsp extension to improve your experience in Neovim. https://github.com/lopi py/luau lsp.n… |
| [KinderBarrel/AutocompletePlus](https://github.com/KinderBarrel/AutocompletePlus) | tool | 822 | 0 | GPL | 2025-12-26 | 1 | 1 | 0 of 15 | — |  |  | AutoComplete+ Luau Roblox studio plugin designed to vastly improve the speed of scripting by allowing instant … |
| [TheExeDEV/lunaut](https://github.com/TheExeDEV/lunaut) | tool | 660 | 421 | MIT | 2026-12-12 | 84 | 2 | 4 of 84 | yes |  |  | lunaut If you can support author: Place A language server for Luau and Roblox, written in C++ on top of the of… |
| [0hirume/luau-lsp-roblox](https://github.com/0hirume/luau-lsp-roblox) | tool | 0 | 0 | MIT | 2026-10-01 | 30 | 1 | 0 of 30 | yes |  |  | luau lsp roblox luau lsp roblox publishes an editor neutral luau lsp command. The public executable is a Rust … |
| [0hirume/tree-sitter-luau](https://github.com/0hirume/tree-sitter-luau) | tool | 0 | 123 | MIT | 2026-12-13 | 93 | 2 | 16 of 93 | yes |  |  | tree sitter luau Tree sitter grammar for Luau. MIT |
| [4teapo/zed-luau](https://github.com/4teapo/zed-luau) | tool | 0 | 0 | MIT | 2026-05-27 | 26 | 4 | 0 of 89 | — |  |  | zed luau A Zed extension that adds support for the Luau scripting language. Installation To install zed luau, … |
| [ericplane/Luix](https://github.com/ericplane/Luix) | tool | 0 | 0 | MIT | 2026-10-17 | 27 | 3 | 2 of 25 | — |  |  | Luix All in one Roblox UI authoring helper for VS Code. Luix understands the call shapes of every popular Robl… |
| [filiptibell/roblox-ui](https://github.com/filiptibell/roblox-ui) | tool | 0 | 0 | MPL-2.0 | 2026-10-21 | 19 | 1 | 26 of 261 | yes |  |  | Roblox UI A frontend for Roblox projects in external editors. Provides an Explorer view, instance searching, a… |
| [instar-luau/instar](https://github.com/instar-luau/instar) | tool | 0 | 1,427 | MIT | 2026-12-08 | 478 | 3 | 15 of 478 | no |  |  | Instar Type checking, formatting, linting, and a language server for Luau , with Roblox support. Why Instar? O… |
| [teckhoff/rojo-runner](https://github.com/teckhoff/rojo-runner) | tool | 0 | 0 | MIT | 2026-08-06 | 10 | 2 | 0 of 9 | — |  |  | Rojo Runner Rojo project support and automatic run configuration management for Roblox projects in JetBrains I… |

## 7. One number type

7 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [evilbocchi/serikanum](https://github.com/evilbocchi/serikanum) | library | 687 | 10,390 | MIT | 2026-08-24 | 18 | 2 | 6 of 62 | yes |  | 305 | SerikaNum Onoe Serika's go to big number library for small and large scale incremental games! SerikaNum is the… |
| [@rbxts/infinitum](https://www.npmjs.com/package/@rbxts/infinitum) | library |  |  |  | 2025-08-30 (3.8.1) |  |  |  |  |  | 263 | A BigNum implementation |
| [alihsaas/number-manipulator](https://github.com/alihsaas/number-manipulator) | library | 90 | 0 | None; package.json says ISC | 2025-08-25 | 0 | 2 | 3 of 10 | — |  | 147 | @rbxts/number manipulator Installation: Example Usage |
| [OminousVibes/bint](https://github.com/OminousVibes/bint) | library | 1,524 | 3,683 | MIT | 2026-03-06 | 32 | 1 | 6 of 32 | yes |  | 74 | bint Arbitrary precision signed integer library for Luau. bint stores integers as little endian base 2^24 limb… |
| [evilbocchi/alyanum](https://github.com/evilbocchi/alyanum) | library | 2,322 | 4,984 | MIT | 2026-08-24 | 64 | 5 | 21 of 107 | yes |  | 41 | AlyaNum AlyaNum is the ultimate big number library for Roblox incremental games, perfect for both small and la… |
| [R-unic/rbx-number-size](https://github.com/R-unic/rbx-number-size) | library | 47 | 0 | None; package.json says ISC | 2024-12-03 | 0 | 1 | 0 of 2 | — |  | 36 | @rbxts/number size Utility functions for checking the sizes of numbers |
| [omarcoaraujo/decimal](https://github.com/omarcoaraujo/decimal) | library | 131 | 259 | MIT | 2026-11-07 | 9 | 1 | 0 of 9 | yes |  |  | decimal Luau has no decimal type, so amounts are integer cents and exchange rates are integers with a fixed sc… |

## 10. Generic code is awkward

4 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [roblox-ts-reflection/reflection](https://github.com/roblox-ts-reflection/reflection) | tool | 5 | 0 | MIT | 2025-01-01 | 0 | 3 | 0 of 8 | — |  | 51 | 🔮 Roblox TS reflection Library that allows you to work with types in runtime! [!WARNING] This library is in be… |
| [@rbxts/brand](https://www.npmjs.com/package/@rbxts/brand) | library |  |  |  | 2024-07-29 (0.0.3) |  |  |  |  |  | 45 | Source was taken from: https://github.com/kourge/ts-brand for the purpose of it working with roblox TypeScript… |
| [Coffilhg/ClassNameTypePairs](https://github.com/Coffilhg/ClassNameTypePairs) | library | 7,673 | 0 | Unlicense | 2026-09-18 | 8 | 1 | 0 of 8 | — |  |  | ClassNameTypePairs Useful for adding Types to Functions & Type Functions, inspired by Vide! ( exact inspiratio… |
| [typeforge-luau/typeforge](https://github.com/typeforge-luau/typeforge) | library | 1,584 | 929 | MIT | 2026-07-18 | 32 | 4 | 26 of 144 | yes |  |  | Typeforge A Type Function utility library for Luau. docs: http://typeforge.luau.page/ wally: https://wally.run… |

## 19. WaitForChild waits forever; FindFirstChild chains

13 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Validark/Roblox-TS-Libraries](https://github.com/Validark/Roblox-TS-Libraries) | library | 3,770 | 0 | ISC | 2022-09-12 | 0 | 8 | 5 of 131 | — |  | 22,327 | Roblox TS Libraries A collection of libraries hosted on npm written by yours truly, Validark, for use with rob… |
| [Sleitnick/RbxObservers](https://github.com/Sleitnick/RbxObservers) | library | 449 | 0 | MIT | 2026-08-11 | 11 | 4 | 5 of 55 | no |  | 724 | RbxObservers A collection of observer utility functions. Installation Wally Add sleitnick/observers to depende… |
| [Sleitnick/rbxts-wait-for](https://github.com/Sleitnick/rbxts-wait-for) | library | 146 | 0 | MIT | 2022-06-20 | 0 | 1 | 3 of 12 | — |  | 509 | WaitFor A simple and safe wait to await the existence of instances. Roblox's instance tree is ever changing du… |
| [@rbxts/atomic-binding](https://www.npmjs.com/package/@rbxts/atomic-binding) | library |  |  |  | 2024-09-14 (0.8.1) |  |  |  |  |  | 304 | Types for AtomicBinding module |
| [@rbxts/roblox-wait-for](https://www.npmjs.com/package/@rbxts/roblox-wait-for) | library |  |  |  | 2026-02-03 (1.0.33) |  |  |  |  |  | 238 |  |
| [@rbxts/character-promise](https://www.npmjs.com/package/@rbxts/character-promise) | library |  |  |  | 2022-04-06 (1.0.2) |  |  |  |  |  | 101 | Based on @rbxts/promise-character, with a different API. Also uses @rbxts/validate-tree as a cached dependency… |
| [Velover/player-tracker](https://github.com/Velover/player-tracker) | library | 227 | 0 | MIT | 2025-09-27 | 0 | 2 | 4 of 28 | — |  | 93 | package npm Players Tracker Tracker of player's character. Handle getting humanoid / root part / character / a… |
| [csqrl/find-up](https://github.com/csqrl/find-up) | library | 241 | 126 | MIT | 2022-10-03 | 0 | 1 | 1 of 22 | yes |  | 41 | [latest release]: https://github.com/csqrl/find up/releases/latest [library url]: https://www.roblox.com/libra… |
| [Fireboltofdeath/flamework-instance-parser](https://github.com/Fireboltofdeath/flamework-instance-parser) | library | 282 | 0 | None; package.json says ISC | 2025-04-22 | 0 | 1 | 0 of 3 | — |  | 35 | flamework instance parser This is a small library that allows you to convert instances into a specified struct… |
| [Sleitnick/rbxts-streamable](https://github.com/Sleitnick/rbxts-streamable) | library | 137 | 0 | MIT | 2022-06-27 | 0 | 1 | 1 of 10 | — |  | 31 | Streamable A common problem in streamed Roblox experiences is dealing with the existence of instances on the c… |
| [@rbxts/path-parser](https://www.npmjs.com/package/@rbxts/path-parser) | library |  |  |  | 2025-09-24 (1.0.2) |  |  |  |  |  | 20 | parses string paths and returns their respective roblox instances |
| [Quenty/NevermoreEngine](https://github.com/Quenty/NevermoreEngine) | framework | 119,422 | 68,761 | MIT | 2026-12-11 | 1,465 | 69 | 1186 of 5666 | yes |  |  | Nevermore ModuleScript loader with reusable and easy unified server client modules for faster game development… |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |

## 31. No good runtime off Roblox

15 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [brandondkong/lunit](https://github.com/brandondkong/lunit) | tool | 3,151 | 1,645 | MIT | 2026-11-27 | 112 | 3 | 17 of 156 | yes |  | 2,566 | @rbxts/lunit A TypeScript testing framework for Roblox and Lune. Write tests once, run them in Studio against … |
| [Anime-Vanguards/roblox-engine-emulator](https://github.com/Anime-Vanguards/roblox-engine-emulator) | tool | 145,992 | 1,641 | GPL | 2026-12-14 | 1,894 | 11 | 7 of 1851 | yes |  |  | r engine — Emulated Roblox Engine in Rust r engine runs Roblox Luau code outside Roblox Studio and the Roblox … |
| [Bottersnike/eryx](https://github.com/Bottersnike/eryx) | tool | 61,625 | 18,138 | None | 2026-11-29 | 117 | 1 | 11 of 117 | yes |  |  | Eryx Eryx is a standalone Luau runtime with a broad standard library. It provides native libraries for network… |
| [PRMS-magnet/jest-portable](https://github.com/PRMS-magnet/jest-portable) | tool | 31,841 | 1,193 | MIT | 2026-10-25 | 1 | 1 | 0 of 1 | — |  |  | Jest Portable Jest Roblox for Lute Started: 2026 07 27 Last major update: 2026 10 15 Last updated: 2026 10 25 … |
| [Scythe-Technology/luau-roblox](https://github.com/Scythe-Technology/luau-roblox) | tool | 26,404 | 449 | MIT | 2026-11-17 | 14 | 1 | 14 of 76 | — | deprecated |  | luau roblox A luau library to manipulate Roblox instances from place/model files. Usage Setup the library, ide… |
| [luau-lang/lute](https://github.com/luau-lang/lute) | tool | 19,908 | 27,784 | MIT | 2026-12-13 | 573 | 64 | 114 of 1083 | yes |  |  | Lute Lute is a standalone runtime for general purpose programming in Luau. It is designed to make it easy to w… |
| [seal-runtime/seal](https://github.com/seal-runtime/seal) | tool | 18,080 | 7,654 | MIT | 2026-11-28 | 290 | 8 | 168 of 579 | yes |  |  | seal , make shell scripts readable the cutest scripting runtime Usage Programming API Reference seal is a cros… |
| [Scythe-Technology/zune](https://github.com/Scythe-Technology/zune) | tool | 15,104 | 19,538 | MIT | 2026-12-14 | 44 | 3 | 53 of 381 | yes |  |  | A Luau runtime, similar to Lune , Node , or Bun . Features Comprehensive API : Includes fully featured APIs fo… |
| [Gargafield/adore](https://github.com/Gargafield/adore) | tool | 1,602 | 26 | MIT | 2026-09-03 | 7 | 1 | 1 of 33 | — |  |  | Adore Simple runtime extension of lute with raylib! |
| [vara-runtime/vara](https://github.com/vara-runtime/vara) | tool | 1,211 | 348 | Its own | 2026-12-12 | 717 | 1 | 15 of 714 | yes |  |  | Vara Vara is a standalone runtime for app development in luau. It is designed so Luau developers have access t… |
| [lodinukal/cart](https://github.com/lodinukal/cart) | tool | 735 | 56 | MIT | 2025-03-03 | 0 | 2 | 4 of 49 | no |  |  | CART a cross application run time for luau TODO: [ ] @cart/net implementation [x] fetch [ ] websocket [ ] serv… |
| [filiptibell/lune](https://github.com/filiptibell/lune) | tool | 584 | 5,265 | MPL-2.0 | 2026-11-30 | 74 | 42 | 92 of 1150 | yes |  |  | Lune A standalone Luau runtime. Write and run programs, similar to runtimes for other languages such as Node, … |
| [MingauRM/fobos-framework](https://github.com/MingauRM/fobos-framework) | tool | 73 | 34 | zlib | 2026-11-17 | 16 | 1 | 0 of 16 | — |  |  | Mel game framework A Game Framework highly inspired by LÖVE2D , Roblox and Lune . Using Luau as it's scripting… |
| [thekingofspace/LehuaLang](https://github.com/thekingofspace/LehuaLang) | tool | 27 | 0 | Apache-2.0 | 2026-07-16 | 35 | 1 | 4 of 33 | no |  |  | Lehua I am not the best writer so I will say Claude was used to write the docs and this readme. I feel it is i… |
| [mingaurm/mel-framework](https://github.com/mingaurm/mel-framework) | tool | 0 | 0 | zlib | 2026-11-17 | 16 | 1 | 0 of 16 | — |  |  | Mel game framework A Game Framework highly inspired by LÖVE2D , Roblox and Lune . Using Luau as it's scripting… |

## 18. Connections, threads and parts leak

33 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [osyrisrblx/rbxts-maid](https://github.com/osyrisrblx/rbxts-maid) | library | 102 | 0 | MIT | 2023-05-09 | 0 | 4 | 1 of 12 | — |  | 11,718 | rbxts maid Quenty's Maid class with types! |
| [OverHash/Roblox-TS-Libraries](https://github.com/OverHash/Roblox-TS-Libraries) | library | 12,947 | 294 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2026-01-04 | 10 | 13 | 10 of 150 | — | archived | 10,753 | OverHash's roblox ts libraries These are libraries I have developed and maintain for the roblox ts ecosystem. … |
| [@rbxts/dumpster](https://www.npmjs.com/package/@rbxts/dumpster) | library |  |  |  | 2022-04-06 (1.0.8) |  |  |  |  |  | 1,760 | Written by [Fraktality](https://www.github.com/Fraktality) ( [Source](https://gist.github.com/Fraktality/f0ab4… |
| [Sleitnick/rbxts-trove](https://github.com/Sleitnick/rbxts-trove) | library | 153 | 0 | MIT | 2022-07-24 | 0 | 1 | 0 of 8 | — |  | 1,348 | Trove A Maid like pattern for tracking and cleaning up objects. API Constructor Trove.Trackable The following … |
| [Sleitnick/RbxObservers](https://github.com/Sleitnick/RbxObservers) | library | 449 | 0 | MIT | 2026-08-11 | 11 | 4 | 5 of 55 | no |  | 724 | RbxObservers A collection of observer utility functions. Installation Wally Add sleitnick/observers to depende… |
| [@rbxts/destroyable](https://www.npmjs.com/package/@rbxts/destroyable) | library |  |  |  | 2026-05-25 (1.0.11) |  |  |  |  |  | 675 | A class with a janitor and a destroy() method |
| [@rbxts/trash](https://www.npmjs.com/package/@rbxts/trash) | library |  |  |  | 2026-05-25 (1.0.10) |  |  |  |  |  | 671 | just another janitor clone |
| [@rbxts/better-janitor](https://www.npmjs.com/package/@rbxts/better-janitor) | library |  |  |  | 2024-09-14 (0.4.0) |  |  |  |  |  | 218 | A stack-based Janitor implementation for Roblox platform. |
| [osyrisrblx/rbxts-bin](https://github.com/osyrisrblx/rbxts-bin) | library | 47 | 0 | MIT | 2024-11-08 | 0 | 4 | 1 of 34 | — |  | 194 | @rbxts/bin A super simple alternative to Maid. Bin.Item Bin.add Adds the item into the Bin, will return the it… |
| [@rbxts/roblox-observers](https://www.npmjs.com/package/@rbxts/roblox-observers) | library |  |  |  | 2026-02-09 (1.0.13) |  |  |  |  |  | 93 | Observers to help simplify some specific event handling. |
| [berry-blossom/bin](https://github.com/berry-blossom/bin) | library | 178 | 0 | MIT | 2025-03-02 | 0 | 1 | 1 of 7 | — |  | 49 | Berry (get it?) Awesome Bin Portable & light cleanup utility for Roblox. Install Luau Copy It! roblox ts npm i… |
| [@rbxts/better-maid](https://www.npmjs.com/package/@rbxts/better-maid) | library |  |  |  | 2025-07-05 (1.1.0) |  |  |  |  |  | 46 | Essentially @rbxts/janitor but improved (and renamed to Maid due to perference as its shorter). Look at the in… |
| [rbxts-libraries/rbxts-debris](https://github.com/rbxts-libraries/rbxts-debris) | library | 0 | 0 | MIT | 2023-07-13 | 0 | 1 | 2 of 11 | — |  | 44 | Debris Debris is a highly personalized and lightweight application, served as an alternative to Roblox's tradi… |
| [rbxts-libraries/rbxts-cleanser](https://github.com/rbxts-libraries/rbxts-cleanser) | library | 1 | 0 | MIT | 2023-07-13 | 0 | 1 | 5 of 28 | — |  | 41 | Cleanser Cleanser is a highly personalized, all in one, and lightweight implementation served for garbage coll… |
| [@rbxts/libopen-docleanup](https://www.npmjs.com/package/@rbxts/libopen-docleanup) | library |  |  |  | 2025-04-03 (1.0.1) |  |  |  |  |  | 37 | LibOpen's doCleanup |
| [@rbxts/rbx-gc-tracker](https://www.npmjs.com/package/@rbxts/rbx-gc-tracker) | library |  |  |  | 2023-07-25 (1.0.0) |  |  |  |  |  | 35 | GC tracker for Luau that provides more predictable (compared to `__gc`...) destructor invocation for dead obje… |
| [howmanysmall/janitor-utilities](https://github.com/howmanysmall/janitor-utilities) | library | 1,475 | 0 | MIT | 2024-09-21 | 0 | 2 | 4 of 7 | no |  | 31 | janitor utilities Generated by Rojo 7.4.4. Getting Started To build this library, use: For more help, check ou… |
| [@rbxts/stagemanager](https://www.npmjs.com/package/@rbxts/stagemanager) | library |  |  |  | 2026-01-13 (0.1.1) |  |  |  |  |  | 31 | Allocate isolated stages with lifecycle management |
| [@rbxts/sleitnick-trove](https://www.npmjs.com/package/@rbxts/sleitnick-trove) | library |  |  |  | 2026-02-03 (1.0.0) |  |  |  |  |  | 25 |  |
| [AcurrzDev/rbxts-redblox-ts](https://github.com/AcurrzDev/rbxts-redblox-ts) | library | 105 | 0 | None; package.json says ISC | 2025-02-17 | 0 | 1 | 2 of 9 | — |  | 23 |  |
| [@rbxts/libopen-finally](https://www.npmjs.com/package/@rbxts/libopen-finally) | library |  |  |  | 2025-03-03 (1.0.0) |  |  |  |  |  | 22 | LibOpen's Finally |
| [@rbxts/libopen-finallytask](https://www.npmjs.com/package/@rbxts/libopen-finallytask) | library |  |  |  | 2025-03-03 (1.0.0) |  |  |  |  |  | 22 | LibOpen's FinallyTask |
| [Quenty/NevermoreEngine](https://github.com/Quenty/NevermoreEngine) | framework | 119,422 | 68,761 | MIT | 2026-12-11 | 1,465 | 69 | 1186 of 5666 | yes |  |  | Nevermore ModuleScript loader with reusable and easy unified server client modules for faster game development… |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [synttx/oss](https://github.com/synttx/oss) | library | 4,818 | 957 | None | 2026-08-26 | 30 | 1 | 3 of 30 | — |  |  | synttx/oss 🌌 Welcome to the synttx/oss monorepo! This is my storefront for high performance, data oriented, an… |
| [gaymeowing/luauberries](https://github.com/gaymeowing/luauberries) | library | 4,404 | 503 | MIT | 2026-02-02 | 7 | 7 | 111 of 789 | yes |  |  | luauberries A collection of libraries for luau, lune, and roblox [!NOTE] Newsolver versions of libraries with … |
| [dphfox/Fusion](https://github.com/dphfox/Fusion) | library | 3,759 | 4,469 | MIT | 2026-02-01 | 3 | 54 | 40 of 825 | yes |  |  | Futuristic Luau for every universe. Fusion is a portable Luau companion library for simpler, more descriptive … |
| [ImAvafe/Moonlets](https://github.com/ImAvafe/Moonlets) | library | 1,601 | 137 | MIT | 2026-01-26 | 1 | 3 | 14 of 71 | no |  |  | Unopinionated utility modules for Roblox and Luau. Modules 🧩 Module Install Description Learn Wrapper Wally Bi… |
| [howmanysmall/Janitor](https://github.com/howmanysmall/Janitor) | library | 1,267 | 2,967 | MIT | 2025-10-18 | 0 | 10 | 15 of 166 | — |  |  | Janitor Janitor library. This branch is for the thread safe version of Janitor that does not use a global stat… |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [sap0bombado/create-utils](https://github.com/sap0bombado/create-utils) | library | 387 | 0 | MIT | 2026-08-10 | 26 | 1 | 5 of 26 | no |  |  | create utils Collection of lightweight Luau utility libraries for Roblox. Install Add individual libraries to … |
| [MarioChao/scoped-collection](https://github.com/MarioChao/scoped-collection) | library | 145 | 60 | MIT | 2026-11-17 | 3 | 1 | 0 of 3 | — |  |  | Scoped Collection CollectionService wrapper for managing tagged instances under certain ancestor roots. About … |
| [athar-adv/ItemGroup](https://github.com/athar-adv/ItemGroup) | library | 76 | 0 | MIT | 2025-12-15 | 3 | 1 | 0 of 8 | — |  |  | ItemGroup Completely type safe object oriented cleanup module for Roblox |

## 20. An error in a spawned thread is lost

6 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [HowManySmall/thread-utilities](https://github.com/HowManySmall/thread-utilities) | library | 234 | 0 | MIT | 2025-04-01 | 0 | 2 | 0 of 13 | — |  | 1,972 | thread utilities Utilities related to threads. |
| [mutex-lock/sentry-roblox](https://github.com/mutex-lock/sentry-roblox) | library | 853 | 0 | BSD | 2025-07-08 | 0 | 6 | 18 of 130 | no |  | 41 | View Docs Sentry is a developer first error tracking and performance monitoring platform that helps developers… |
| [daymxn/rlog](https://github.com/daymxn/rlog) | library | 958 | 553 | Apache-2.0 | 2024-09-03 | 0 | 1 | 1 of 7 | no |  | 38 | Context based server side logging solution for ROBLOX projects. Demo Installation Install rLog with your prefe… |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [lukadev-0/util.luau](https://github.com/lukadev-0/util.luau) | library | 1,244 | 1,372 | MIT | 2025-09-03 | 0 | 3 | 9 of 90 | yes |  |  | util.luau A collection of useful utilities for Luau. util.luau is a collection of type safe utilities for Luau… |
| [evaera/roblox-lua-promise](https://github.com/evaera/roblox-lua-promise) | library | 867 | 1,429 | MIT | 2023-10-15 | 0 | 13 | 22 of 188 | — |  |  | Roblox Lua Promise An implementation of Promise similar to Promise/A+. View docs Why you should use Promises T… |

## 5. Objects are metatable boilerplate

4 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [luau-ecs/petra](https://github.com/luau-ecs/petra) | library | 6,853 | 1,129 | MIT | 2026-09-04 | 23 | 1 | 0 of 22 | yes |  |  | petra petra aspires to bring rust like oop to luau installation petra is one file available at src/init.luau .… |
| [TenebrisNoctua/ClassPP](https://github.com/TenebrisNoctua/ClassPP) | library | 1,081 | 0 | MIT | 2026-06-02 | 30 | 2 | 3 of 108 | no |  |  | Overload Your Classes. Tired of the traditional class system on Luau? Tired of learning complex systems, and w… |
| [Podushka-Hrenov/ClasseV2](https://github.com/Podushka-Hrenov/ClasseV2) | library | 219 | 0 | MIT | 2026-04-19 | 16 | 1 | 0 of 16 | — |  |  | ClasseV2 (Alpha) ClasseV2 is an improved version of Classe that is under development. It will be distinguished… |
| [Green-Screen/SecureClasses](https://github.com/Green-Screen/SecureClasses) | library | 207 | 58 | None | 2026-06-25 | 37 | 1 | 1 of 34 | — |  |  | SecureClasses Current Version Released Version : : : : The most recent version on the Main branch The most up … |

## 13. Packing data into buffers by hand

53 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [HylianBasement/rbx-bitbuffer](https://github.com/HylianBasement/rbx-bitbuffer) | library | 613 | 0 | MIT | 2022-05-24 | 0 | 2 | 0 of 4 | — |  | 2,133 | BitBuffer Typings for rstk's BitBuffer module. Installation Usage |
| [Hawakiki/netweave-ts](https://github.com/Hawakiki/netweave-ts) | library | 18,167 | 31,843 | MIT | 2026-12-05 | 72 | 1 | 1 of 65 | — |  | 1,163 | English 한국어 netweave ts netweave는 Luau 로 쓴 Roblox 네트워킹 라이브러리다. 채널은 한 번 선언하고, 그 선언에 페이로드, 보내는 빈도, 보낼 수 있는 사람을 적… |
| [R-unic/serio](https://github.com/R-unic/serio) | library | 1,873 | 1,628 | None; package.json says ISC | 2026-09-18 | 55 | 2 | 28 of 146 | yes |  | 1,061 | Serio Binary (buffer) serialization library for Roblox built on Flamework. Heavily inspired by @rbxts/flamewor… |
| [Fireboltofdeath/flamework-binary-serializer](https://github.com/Fireboltofdeath/flamework-binary-serializer) | library | 964 | 0 | None; package.json says ISC | 2025-10-04 | 0 | 2 | 6 of 48 | — |  | 920 | flamework binary serializer This is a small and simple library that allows you to specify a small and optimize… |
| [R-unic/tether](https://github.com/R-unic/tether) | library | 1,216 | 587 | None; package.json says ISC | 2026-05-12 | 30 | 4 | 30 of 161 | yes |  | 869 | Tether A message based networking solution for Roblox with automatic binary serialization and type validation.… |
| [YetAnotherClown/YetAnotherNet](https://github.com/YetAnotherClown/YetAnotherNet) | library | 2,344 | 591 | MIT | 2026-03-27 | 2 | 6 | 41 of 205 | yes | deprecated | 186 | [!CAUTION] YetAnotherNet is now deprecated , it is not recommended for use in new projects. I suggest using Bl… |
| [HylianBasement/rbxts-squash](https://github.com/HylianBasement/rbxts-squash) | library | 2,016 | 0 | MIT | 2025-06-22 | 0 | 2 | 0 of 31 | — |  | 171 | Squash Typings for squash, a Roblox Ser/Des library. The examples have been simplified to only show what's nec… |
| [@rbxts/charm-payload-converter](https://www.npmjs.com/package/@rbxts/charm-payload-converter) | library |  |  |  | 2025-07-25 (1.1.0) |  |  |  |  |  | 123 | Converts @rbxts/charm's SyncPayload in such a way, that makes it serializeable for flamework-binary-serializer… |
| [@rbxts/buffering](https://www.npmjs.com/package/@rbxts/buffering) | library |  |  |  | 2025-08-30 (1.3.4) |  |  |  |  |  | 112 | ## Create a scheme |
| [tacheometry/rbxts-bitbuffer](https://github.com/tacheometry/rbxts-bitbuffer) | library | 2,278 | 3,974 | MIT | 2022-06-28 | 0 | 5 | 5 of 100 | yes |  | 100 | BitBuffer TS typings for Dekkonot's BitBuffer implementation. BitBuffer repository BitBuffer documentation Thi… |
| [@rbxts/zlib](https://www.npmjs.com/package/@rbxts/zlib) | library |  |  |  | 2024-06-23 (1.0.1) |  |  |  |  |  | 97 | Zlib is a library is used for compressing strings. Mainly used for optimizing datastores. Outclasses [squash](… |
| [wo-der/bytenet-fixed](https://github.com/wo-der/bytenet-fixed) | library | 1,123 | 0 | MIT | 2025-03-05 | 0 | 1 | 1 of 17 | — |  | 92 | ByteNet Simple, buffer based networking. GitHub Documentation ByteNet is an networking library which takes you… |
| [alihsaas/ser](https://github.com/alihsaas/ser) | library | 753 | 64 | None; package.json says MIT | 2021-05-25 | 0 | 2 | 0 of 20 | — |  | 78 |  |
| [@rbxts/bufferlayout](https://www.npmjs.com/package/@rbxts/bufferlayout) | library |  |  |  | 2024-01-28 (1.0.0) |  |  |  |  |  | 53 | A simple and efficient way to manage buffers. |
| [NormalDuck/delta-compress-ts](https://github.com/NormalDuck/delta-compress-ts) | library | 785 | 443 | MIT | 2025-07-31 | 0 | 7 | 1 of 14 | — |  | 52 | DeltaCompress DeltaCompress is a Roblox library to efficiently replicate tables. It calculates the difference … |
| [@rbxts/rbx-bitfield](https://www.npmjs.com/package/@rbxts/rbx-bitfield) | library |  |  |  | 2023-07-24 (1.0.1) |  |  |  |  |  | 47 |  |
| [@rbxts/lzw](https://www.npmjs.com/package/@rbxts/lzw) | library |  |  |  | 2023-11-13 (1.0.0) |  |  |  |  |  | 33 | Typings for Lua LZW Compression. https://devforum.roblox.com/t/lua-lzw-compression/22028 |
| [@rbxts/sera](https://www.npmjs.com/package/@rbxts/sera) | library |  |  |  | 2026-08-01 (1.0.0) |  |  |  |  |  | 30 | TypeScript typings for Sera, a low-level schematized serialization library by @loleris |
| [DarkOnGithub/ByteBuf](https://github.com/DarkOnGithub/ByteBuf) | library | 708 | 24 | None; package.json says ISC | 2025-08-16 | 0 | 1 | 0 of 1 | — |  | 22 | ByteBuf A high performance, schema based binary serialization library for Roblox TypeScript (roblox ts). ByteB… |
| [AstaWasTaken/NetRay-Compile](https://github.com/AstaWasTaken/NetRay-Compile) | tool | 19,520 | 2,789 | MIT | 2026-12-09 | 37 | 2 | 2 of 35 | yes |  |  | NetRay Compiler v0.2.1 [BETA] Compile IDL schemas into typed Roblox Luau networking modules through the Studio… |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [Axp3cter/Lync](https://github.com/Axp3cter/Lync) | library | 13,060 | 21,507 | MIT | 2026-10-01 | 684 | 3 | 1 of 683 | yes |  |  | Lync Typed buffer networking for Roblox: packets, queries, and replicated sets. Declare your schema once, in a… |
| [Elentium/VoidSentryUltimate](https://github.com/Elentium/VoidSentryUltimate) | library | 11,105 | 1,661 | Apache-2.0 | 2026-10-29 | 9 | 1 | 0 of 9 | — |  |  | VoidSentryUltimate VoidSentryUltimate is a schema driven buffer serializer for Roblox Luau, optimized for maxi… |
| [DarkGamerRoblox/Pancakes](https://github.com/DarkGamerRoblox/Pancakes) | library | 8,957 | 0 | MIT | 2026-09-28 | 15 | 2 | 0 of 15 | — |  |  | Pancakes High performance binary serialization for Roblox Luau. Pancakes serializes supported Luau values and … |
| [ArvidSilverlock/bitbuffer](https://github.com/ArvidSilverlock/bitbuffer) | library | 6,672 | 452 | MIT | 2024-06-12 | 0 | 3 | 23 of 323 | — |  |  | bitbuffer Bit level manipulation of buffers 😎 1:1 recreation of the buffer api for the bit level, includes all… |
| [1axen/blink](https://github.com/1axen/blink) | tool | 6,441 | 1,790 | MIT | 2026-09-19 | 13 | 18 | 94 of 470 | yes |  |  | An IDL compiler written in Luau for ROBLOX buffer networking Performance Blink aims to generate the most perfo… |
| [hugodzibetti/lattice](https://github.com/hugodzibetti/lattice) | library | 5,189 | 4,770 | None; pesde.toml says MIT | 2026-07-10 | 135 | 2 | 15 of 102 | — |  |  | Lattice Blazing fast, size efficient, backward compatible serializer for Roblox Instance property values to a … |
| [coconut-crew/lux](https://github.com/coconut-crew/lux) | library | 4,064 | 0 | MIT | 2026-11-02 | 4 | 1 | 0 of 4 | yes |  |  | Lux Lux is a work in progress runtime agnostic ser/des, networking, and code generation tool for Luau. Feature… |
| [Elentium/VoidSentry2](https://github.com/Elentium/VoidSentry2) | library | 3,842 | 3,305 | Apache-2.0 | 2026-08-26 | 17 | 1 | 1 of 17 | — |  |  | VoidSentry 2 High Performance SerDes library for roblox DOCUMENTATION: https://elentium.github.io/VoidSentry2 … |
| [bookek/satset](https://github.com/bookek/satset) | library | 3,384 | 39,080 | MIT | 2026-11-16 | 195 | 6 | 17 of 164 | yes |  |  | Sat·Set sat·set /sat sèt/ adjective (slang) : Indonesian slang for doing something quickly. "Sat set, sampai."… |
| [imezx/Warp](https://github.com/imezx/Warp) | library | 3,129 | 1,032 | MIT | 2026-10-10 | 107 | 8 | 35 of 161 | no |  |  | Warp A rapidly fast & powerful networking library. Why Warp ⚡ Performance Warp is rapidly fast with much less … |
| [encodedlux/pact](https://github.com/encodedlux/pact) | library | 3,008 | 379 | MIT | 2026-11-25 | 13 | 1 | 5 of 13 | no |  |  | Pact Pact is a modern & declarative buffer networking library for Roblox, offering a high performance, strictl… |
| [isoopod/Pack](https://github.com/isoopod/Pack) | library | 2,940 | 1,614 | MIT | 2026-11-25 | 26 | 3 | 74 of 301 | yes |  |  | Pack Documentation Schematized buffer serialization library for Roblox. Pack enables the definition of complex… |
| [Data-Oriented-House/Squash](https://github.com/Data-Oriented-House/Squash) | library | 2,393 | 758 | MIT | 2026-01-03 | 3 | 11 | 24 of 320 | — |  |  | About A simple but comprehensive SerDes (Serialization Deserialization) library for Roblox, aimed at minimizin… |
| [Elitriare/ByteNet-Max](https://github.com/Elitriare/ByteNet-Max) | library | 1,862 | 0 | MIT | 2026-06-18 | 16 | 11 | 12 of 68 | no |  |  | ByteNet Max Typed, buffer based networking for Roblox—with packets for events and queries for request/response… |
| [Synvasive/Mirror](https://github.com/Synvasive/Mirror) | library | 1,826 | 0 | MIT | 2026-10-13 | 6 | 1 | 0 of 6 | — |  |  | Mirror Lightweight table replication for Roblox. Mirror keeps a server table in sync with the clients that sho… |
| [Elentium/VoidSentry](https://github.com/Elentium/VoidSentry) | library | 1,596 | 688 | Apache-2.0 | 2026-06-11 | 5 | 1 | 0 of 5 | — | discontinued |  | VoidSentry [DISCONTINUED] FOR NEWER PROJECTS, CONSIDER USING THE SUCCESSOR: https://github.com/Elentium/VoidSe… |
| [wobotomite/sendbufs](https://github.com/wobotomite/sendbufs) | library | 1,547 | 0 | MIT | 2026-09-23 | 46 | 2 | 7 of 45 | — |  |  | Intro: sendbufs is a networking library with buffer compression and type validation via schemas. Getting Start… |
| [unityjaeger/Scrivener](https://github.com/unityjaeger/Scrivener) | library | 1,405 | 0 | MIT | 2026-04-11 | 5 | 2 | 6 of 65 | no |  |  | Scrivener Docs |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [unityjaeger/ByteWorks](https://github.com/unityjaeger/ByteWorks) | library | 947 | 149 | None | 2026-09-24 | 1 | 2 | 12 of 50 | — | archived |  | This project has been archived due to the existence of https://github.com/unityjaeger/Scrivener |
| [SolarScuffle-Bot/DeepDelta](https://github.com/SolarScuffle-Bot/DeepDelta) | library | 831 | 0 | MIT | 2026-01-30 | 5 | 2 | 2 of 18 | — |  |  | A Luau library that serializes nested table diffs into buffers. Similar to DeltaCompress, but supporting neste… |
| [ffrostfall/ByteNet](https://github.com/ffrostfall/ByteNet) | library | 785 | 0 | MIT | 2025-08-01 | 0 | 9 | 15 of 76 | — |  |  | ByteNet Simple, buffer based networking. GitHub Documentation ByteNet is an networking library which takes you… |
| [cipharius/msgpack-luau](https://github.com/cipharius/msgpack-luau) | library | 702 | 506 | MIT | 2025-07-17 | 0 | 4 | 8 of 75 | — |  |  | [latest release]: https://github.com/cipharius/msgpack luau/releases/latest [shield wally release]: https://im… |
| [Mark-Marks/zucchini](https://github.com/Mark-Marks/zucchini) | library | 552 | 859 | MIT | 2025-06-21 | 0 | 2 | 1 of 9 | yes |  |  | <img alt "Pesde" src "https://img.shields.io/badge/dynamic/toml?url https%3A%2F%2Fraw.githubusercontent.com%2F… |
| [MadStudioRoblox/Sera](https://github.com/MadStudioRoblox/Sera) | library | 541 | 58 | Apache-2.0 | 2025-03-25 | 0 | 3 | 0 of 23 | — |  |  | Sera This is a Low level schematized serialization library for Roblox for handling limited size dictionaries w… |
| [bajsucks/bufferizer](https://github.com/bajsucks/bufferizer) | library | 520 | 301 | MIT | 2026-10-12 | 26 | 2 | 3 of 26 | yes |  |  | Bufferizer Light, zero dependency Luau SerDes library for homogeneous arrays. Install Forest forest i bajsucks… |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |
| [KalaYoScripting/BitBuffer](https://github.com/KalaYoScripting/BitBuffer) | library | 416 | 0 | None | 2025-06-24 | 0 | 1 | 2 of 13 | — |  |  | Roblox BitBuffer Lightweight buffer meant for manipulating bits on Roblox with the possibilities of reading/wr… |
| [TenebrisNoctua/StructU](https://github.com/TenebrisNoctua/StructU) | library | 310 | 0 | MIT | 2026-02-18 | 5 | 1 | 0 of 5 | — |  |  | StructU This is a simple low level struct system that I have created in Luau. It can be used to store informat… |
| [AsynchronousAI/luau-struct](https://github.com/AsynchronousAI/luau-struct) | library | 173 | 0 | None | 2024-04-21 | 0 | 1 | 0 of 3 | — |  |  | luau struct A super fast and lightweight struct implementation in luau using buffers. "b" a signed char. "B" a… |
| [red-blox/zap](https://github.com/red-blox/zap) | tool | 92 | 124 | MIT | 2026-06-23 | 7 | 25 | 13 of 321 | yes |  |  | Zap Zap is a blazingly fast networking solution for Roblox. Features Zap packs data into buffers with no overh… |
| [TumbleWede/BitField](https://github.com/TumbleWede/BitField) | library | 69 | 0 | MIT | 2025-11-24 | 0 | 1 | 0 of 4 | — |  |  | BitField A simple bit32 library to support bit fields. Why BitField? Here is how boolean flags would be repres… |

## 21. Data stores need retries, budgets and session locks

50 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [OverHash/Roblox-TS-Libraries](https://github.com/OverHash/Roblox-TS-Libraries) | library | 12,947 | 294 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2026-01-04 | 10 | 13 | 10 of 150 | — | archived | 10,753 | OverHash's roblox ts libraries These are libraries I have developed and maintain for the roblox ts ecosystem. … |
| [Quamatic/rbxts-profile-store](https://github.com/Quamatic/rbxts-profile-store) | library | 1,468 | 0 | Apache-2.0 | 2024-11-23 | 0 | 2 | 0 of 6 | — |  | 5,434 | @rbxts/profile store Installation: npm i @rbxts/profile store Documentation See MadStudioRoblox/ProfileStore |
| [sasial-dev/lapis](https://github.com/sasial-dev/lapis) | library | 428 | 843 | MIT | 2025-02-07 | 0 | 9 | 4 of 179 | — |  | 3,698 | Lapis A Roblox DataStore abstraction that offers: Session Locking Documents can only be accessed from one serv… |
| [@rbxts/lapis-mockdatastore](https://www.npmjs.com/package/@rbxts/lapis-mockdatastore) | library |  |  |  | 2024-11-03 (0.3.7) |  |  |  |  |  | 2,759 | ## Warning This is not a fully featured mock DataStoreService. It's intended to test [Lapis](https://github.co… |
| [qvyra/geode](https://github.com/qvyra/geode) | library | 16,531 | 17,859 | MIT | 2026-11-25 | 302 | 2 | 36 of 302 | yes |  | 1,068 | Portfolio page · Benchmarks · Docs · Loupe, the Studio plugin A data framework for Roblox. Geode puts DataStor… |
| [6ixfalls/rbxts-lyra](https://github.com/6ixfalls/rbxts-lyra) | library | 3,817 | 5,694 | MIT | 2026-05-11 | 9 | 10 | 108 of 563 | no | not maintained | 894 | Lyra Safe and simple player data management for Roblox Documentation » The @rbxts/lyra module is not maintaine… |
| [Bytebit-Org/roblox-PlayerStatistics](https://github.com/Bytebit-Org/roblox-PlayerStatistics) | library | 423 | 631 | MIT | 2022-03-21 | 0 | 1 | 0 of 28 | yes |  | 148 | Player Statistics Player Statistics is a package for Roblox game developers with built in persistence that can… |
| [@rbxts/rbx-profileservice-plus](https://www.npmjs.com/package/@rbxts/rbx-profileservice-plus) | library |  |  |  | 2025-09-15 (4.0.2) |  |  |  |  |  | 128 | A version of ProfileService with a few added features. |
| [osyrisrblx/rbx-datastore2](https://github.com/osyrisrblx/rbx-datastore2) | library | 1,524 | 0 | None; package.json says ISC | 2021-06-23 | 0 | 4 | 2 of 28 | — |  | 103 | rbx datastore2 a roblox ts package of Kampfkarren's Datastore2 Known issues SaveAsync does not exist. There is… |
| [synpixel/rbx-persist](https://github.com/synpixel/rbx-persist) | library | 731 | 0 | None; package.json says ISC | 2023-07-25 | 0 | 2 | 12 of 16 | — |  | 91 | Persist Simple data store library Documentation |
| [VernandoGames/MockDataStoreService](https://github.com/VernandoGames/MockDataStoreService) | tool | 0 | 0 | None; package.json says MIT | 2021-10-06 | 0 | 2 | 0 of 27 | no |  | 88 | Typings for Buildthomas's MockDataStoreService |
| [@rbxts/database](https://www.npmjs.com/package/@rbxts/database) | library |  |  |  | 2026-10-29 (1.0.2) |  |  |  |  |  | 82 | A simple strictly runtime typed database SDK for Roblox data-stores. |
| [Milo123459/rbxts-greenwich](https://github.com/Milo123459/rbxts-greenwich) | library | 141 | 0 | MIT | 2022-01-14 | 0 | 1 | 5 of 16 | — |  | 81 | rbxts greenwich Bindings from GreenwichDB to be compatible with roblox ts See GreenwichDB for more information… |
| [AhdLibya/suphi-datastore](https://github.com/AhdLibya/suphi-datastore) | library | 1,108 | 0 | ISC | 2023-06-24 | 0 | 1 | 2 of 4 | — |  | 72 | SuphisDataStoreModule Before I start, this is not mine but Suphi 3388 module, I got permission to put this up … |
| [@rbxts/datastore-promises](https://www.npmjs.com/package/@rbxts/datastore-promises) | library |  |  |  | 2023-10-01 (0.1.4) |  |  |  |  |  | 70 | Promisifed DataStore API |
| [artzified/Muon](https://github.com/artzified/Muon) | library | 308 | 0 | MIT | 2025-01-12 | 0 | 1 | 3 of 23 | — |  | 65 | Muon ⚛️ Muon Muon is a simple memory store library implementation designed with ease of use in mind. It featur… |
| [christopher-buss/document-service](https://github.com/christopher-buss/document-service) | library | 1,752 | 2,347 | MIT | 2025-03-02 | 0 | 9 | 8 of 362 | no |  | 49 | DocumentService A powerful, schematised Roblox datastore library DocumentService is a strictly typed Luau libr… |
| [@rbxts/rblxdatastore](https://www.npmjs.com/package/@rbxts/rblxdatastore) | library |  |  |  | 2025-12-04 (0.1.1-beta.2) |  |  |  |  |  | 48 | A robust, strictly-typed Roblox DataStore library written in TypeScript (via [Roblox-TS](https://roblox-ts.com… |
| [@rbxts/mockdatastore](https://www.npmjs.com/package/@rbxts/mockdatastore) | library |  |  |  | 2025-06-27 (0.0.2) |  |  |  |  |  | 47 |  |
| [@rbxts/slotted-data-manager](https://www.npmjs.com/package/@rbxts/slotted-data-manager) | library |  |  |  | 2022-04-06 (1.0.1) |  |  |  |  |  | 47 | A data manager that has full autocomplete for retrieving data |
| [@rbxts/profilestore-with-accesses](https://www.npmjs.com/package/@rbxts/profilestore-with-accesses) | library |  |  |  | 2025-12-31 (1.0.4) |  |  |  |  | deprecated on npm | 42 | roblox-ts bindings for profilestore with an added signal for accesses to the data table |
| [wireofparadise/spaceship](https://github.com/wireofparadise/spaceship) | library | 178 | 0 | MIT | 2026-05-09 | 60 | 1 | 5 of 55 | no |  | 39 | spaceship A type safe data store system for Roblox that simplifies loading, saving, and migrating data through… |
| [boatbomber/HeatUp](https://github.com/boatbomber/HeatUp) | library | 99 | 0 | MIT | 2022-12-21 | 0 | 2 | 1 of 9 | — |  | 31 | HeatUp Why cool down when you can heat up? A Roblox Datastore wrapper that avoids the cooldown limit. Roblox i… |
| [XoifaiI/Ledger](https://github.com/XoifaiI/Ledger) | library | 41,351 | 112 | MIT | 2026-11-10 | 155 | 1 | 14 of 150 | — |  |  | Ledger What is this? A datastore library for Roblox with no session locks. You never write state. You write do… |
| [ericplane/Scribe](https://github.com/ericplane/Scribe) | library | 34,424 | 82,322 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes |  |  | Scribe Persistent, fully typed, automatically replicated player data for Roblox Luau and roblox ts, built on P… |
| [pyseph/DataScope](https://github.com/pyseph/DataScope) | library | 18,149 | 0 | None; wally.toml says GPL-3.0 | 2026-07-21 | 25 | 3 | 3 of 23 | — |  |  | DataScope Install from Creator Store A Modern DataStore Editor for Roblox Studio Features Core Features Visual… |
| [XopoIII/KeepBlox](https://github.com/XopoIII/KeepBlox) | library | 8,497 | 21,899 | MIT | 2026-12-14 | 209 | 3 | 6 of 143 | yes |  |  | KeepBlox Player data for Roblox that loses nothing, fails loudly, and never stalls a frame with its own work. … |
| [Distracted-Games/ProfileStore2](https://github.com/Distracted-Games/ProfileStore2) | library | 3,461 | 455 | Apache-2.0 | 2026-11-06 | 19 | 2 | 8 of 28 | — |  |  | ProfileStore2 A robust, modular, and fully asynchronous DataStore library featuring session locking, designed … |
| [ablacksock/silo](https://github.com/ablacksock/silo) | library | 3,289 | 1,097 | MIT | 2026-11-30 | 33 | 2 | 1 of 33 | yes |  |  | silo install via wally: quickstart for persistent data on roblox, use silo.roblox.datastore("player data") as … |
| [Elentium/EliteDataStoreService-REWORK-](https://github.com/Elentium/EliteDataStoreService-REWORK-) | library | 3,259 | 1,157 | Apache-2.0 | 2026-08-06 | 18 | 1 | 3 of 18 | — |  |  | EliteDataStoreService A typed, server side middleware layer for Roblox DataStoreService — request scheduling, … |
| [PepeElToro41/dataforge](https://github.com/PepeElToro41/dataforge) | library | 2,968 | 4,853 | MIT | 2026-10-25 | 20 | 3 | 4 of 19 | no |  |  | DataForge |
| [alicesaidhi/skilift](https://github.com/alicesaidhi/skilift) | library | 2,944 | 1,087 | MIT | 2026-03-02 | 3 | 5 | 21 of 118 | yes | no longer maintained |  | [!CAUTION] Skilift is no longer maintained, and further usage of skilift is no longer recommended. Skilift for… |
| [MadStudioRoblox/ProfileService](https://github.com/MadStudioRoblox/ProfileService) | library | 2,351 | 0 | Apache-2.0 | 2024-10-13 | 0 | 3 | 12 of 144 | no | no longer supported |  | Madwork ProfileService FOR NEW PROJECTS USE ProfileStore (Click here) (This project is no longer supported it'… |
| [anthony0br/DocumentService](https://github.com/anthony0br/DocumentService) | library | 2,004 | 2,259 | MIT | 2026-09-07 | 23 | 13 | 79 of 374 | no |  |  | DocumentService A powerful, schematised Roblox datastore library DocumentService is a strictly typed Luau libr… |
| [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | library | 1,899 | 0 | Apache-2.0 | 2025-07-31 | 0 | 4 | 1 of 29 | no |  |  | MAD STUDIO ProfileStore ProfileStore is a Roblox DataStore wrapper that streamlines auto saving, session locki… |
| [buildthomas/MockDataStoreService](https://github.com/buildthomas/MockDataStoreService) | tool | 1,615 | 2,509 | Apache-2.0 | 2023-03-18 | 0 | 8 | 36 of 172 | no |  |  | MockDataStoreService Emulation of Roblox's DataStoreService for seamless offline development & testing &nbsp; … |
| [ImAvafe/Moonlets](https://github.com/ImAvafe/Moonlets) | library | 1,601 | 137 | MIT | 2026-01-26 | 1 | 3 | 14 of 71 | no |  |  | Unopinionated utility modules for Roblox and Luau. Modules 🧩 Module Install Description Learn Wrapper Wally Bi… |
| [paradoxum-games/lyra](https://github.com/paradoxum-games/lyra) | library | 1,506 | 0 | MIT | 2026-03-25 | 5 | 8 | 0 of 541 | no |  |  | Lyra Safe and simple player data management for Roblox Documentation » Lyra makes it easy to safely and robust… |
| [nezuo/lapis](https://github.com/nezuo/lapis) | library | 1,057 | 1,510 | MIT | 2026-12-11 | 6 | 6 | 11 of 157 | — |  |  | Warning I no longer use or maintain Lapis. Lapis A Roblox DataStore abstraction that offers: Session Locking D… |
| [jackdotink/drop](https://github.com/jackdotink/drop) | library | 1,054 | 0 | none found | 2026-04-03 | 34 | 4 | 7 of 33 | no |  |  | Drop A datastore library. Quick start Drop has two main types: schemas and stores. Let's make both. Let's view… |
| [Grunionnn/DataService](https://github.com/Grunionnn/DataService) | library | 1,009 | 0 | None; wally.toml says MIT | 2026-07-15 | 2 | 1 | 0 of 2 | — |  |  | DataService DataService is a type safe Roblox data store wrapper with automatic client replication, nested val… |
| [Matthew1177/Mailroom](https://github.com/Matthew1177/Mailroom) | library | 828 | 0 | MPL-2.0 | 2024-12-17 | 0 | 1 | 10 of 36 | — |  |  | Mailroom Mailroom is a DataStore wrapper. |
| [ffrostflame/keyForm](https://github.com/ffrostflame/keyForm) | library | 690 | 31 | MIT | 2024-07-25 | 0 | 2 | 4 of 24 | — |  |  | keyForm A datastore library for Roblox Features Session locking Error handling Immutable data Strictly typed i… |
| [lukadev-0/rbx-persist](https://github.com/lukadev-0/rbx-persist) | library | 493 | 0 | None; wally.toml says MIT | 2023-07-08 | 0 | 1 | 1 of 5 | — |  |  | Persist Simple data store library Documentation |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |
| [synpixel/data-store-bucket](https://github.com/synpixel/data-store-bucket) | library | 138 | 0 | MIT | 2024-04-25 | 0 | 2 | 1 of 12 | — |  |  | DataStoreBucket DataStore library for bucketing data Example |
| [ilk-123/Vistage](https://github.com/ilk-123/Vistage) | library | 0 | 0 | MIT | 2026-10-25 | 3 | 1 | 0 of 3 | — |  |  | Vistage Vistage is a standalone framework for Roblox that simplifies working with player data. Documentation i… |
| [NotKisoMomo/Keep](https://github.com/NotKisoMomo/Keep) | library | 0 | 0 | None | 2026-05-10 | 10 | 1 | 0 of 10 | — |  |  | Keep Better Data Store Keep is a straightforward, opinionated wrapper for ProfileStore. It provides a clean AP… |
| [this-fifo/DataStoria](https://github.com/this-fifo/DataStoria) | tool | 0 | 0 | Apache-2.0 | 2026-03-19 | 17 | 1 | 0 of 17 | — |  |  | Browse, edit, and debug Roblox Data Stores from VS Code. DataStoria is a VS Code extension that connects to th… |
| [Wharkk/titanium](https://github.com/Wharkk/titanium) | framework | 0 | 0 | MIT | 2026-02-11 | 26 | 1 | 0 of 26 | — |  |  | ⚡ Titanium Framework Production ready Roblox framework with built in data architecture, client replication, an… |

## 17. A call waits and the world changes

19 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Validark/Roblox-TS-Libraries](https://github.com/Validark/Roblox-TS-Libraries) | library | 3,770 | 0 | ISC | 2022-09-12 | 0 | 8 | 5 of 131 | — |  | 22,327 | Roblox TS Libraries A collection of libraries hosted on npm written by yours truly, Validark, for use with rob… |
| [@rbxts/promise-forward](https://www.npmjs.com/package/@rbxts/promise-forward) | library |  |  |  | 2023-07-22 (1.0.5) |  |  |  |  |  | 2,229 | A module that re-exports the Promise module for other packages |
| [HowManySmall/thread-utilities](https://github.com/HowManySmall/thread-utilities) | library | 234 | 0 | MIT | 2025-04-01 | 0 | 2 | 0 of 13 | — |  | 1,972 | thread utilities Utilities related to threads. |
| [lisachandra/rbxts-rx](https://github.com/lisachandra/rbxts-rx) | library | 7,987 | 55,306 | MIT | 2025-05-13 | 0 | 1 | 2 of 22 | no |  | 102 |  |
| [@rbxts/character-promise](https://www.npmjs.com/package/@rbxts/character-promise) | library |  |  |  | 2022-04-06 (1.0.2) |  |  |  |  |  | 101 | Based on @rbxts/promise-character, with a different API. Also uses @rbxts/validate-tree as a cached dependency… |
| [@rbxts/promisify](https://www.npmjs.com/package/@rbxts/promisify) | library |  |  |  | 2022-04-06 (0.2.2) |  |  |  |  | deprecated on npm | 79 | Converts yielding methods into Promise methods. Has built-in exports for all yielding methods in the roblox ap… |
| [@rbxts/light-promise](https://www.npmjs.com/package/@rbxts/light-promise) | library |  |  |  | 2024-08-08 (0.3.1) |  |  |  |  |  | 77 | Lightweight Promise implementation in Luau. |
| [@rbxts/datastore-promises](https://www.npmjs.com/package/@rbxts/datastore-promises) | library |  |  |  | 2023-10-01 (0.1.4) |  |  |  |  |  | 70 | Promisifed DataStore API |
| [@rbxts/libopen-dontyield](https://www.npmjs.com/package/@rbxts/libopen-dontyield) | library |  |  |  | 2025-04-03 (1.0.1) |  |  |  |  |  | 35 | LibOpen's DontYield |
| [@rbxts/try](https://www.npmjs.com/package/@rbxts/try) | library |  |  |  | 2024-09-10 (0.0.1) |  |  |  |  |  | 32 | No yield and no error callback wrapper |
| [@rbxts/task-queue](https://www.npmjs.com/package/@rbxts/task-queue) | library |  |  |  | 2022-05-09 (1.0.0) |  |  |  |  |  | 26 | Queue of cancellable tasks that is shifted and resumed whenever a task finishes |
| [AcurrzDev/rbxts-redblox-ts](https://github.com/AcurrzDev/rbxts-redblox-ts) | library | 105 | 0 | None; package.json says ISC | 2025-02-17 | 0 | 1 | 2 of 9 | — |  | 23 |  |
| [synttx/oss](https://github.com/synttx/oss) | library | 4,818 | 957 | None | 2026-08-26 | 30 | 1 | 3 of 30 | — |  |  | synttx/oss 🌌 Welcome to the synttx/oss monorepo! This is my storefront for high performance, data oriented, an… |
| [gaymeowing/luauberries](https://github.com/gaymeowing/luauberries) | library | 4,404 | 503 | MIT | 2026-02-02 | 7 | 7 | 111 of 789 | yes |  |  | luauberries A collection of libraries for luau, lune, and roblox [!NOTE] Newsolver versions of libraries with … |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [lukadev-0/util.luau](https://github.com/lukadev-0/util.luau) | library | 1,244 | 1,372 | MIT | 2025-09-03 | 0 | 3 | 9 of 90 | yes |  |  | util.luau A collection of useful utilities for Luau. util.luau is a collection of type safe utilities for Luau… |
| [evaera/roblox-lua-promise](https://github.com/evaera/roblox-lua-promise) | library | 867 | 1,429 | MIT | 2023-10-15 | 0 | 13 | 22 of 188 | — |  |  | Roblox Lua Promise An implementation of Promise similar to Promise/A+. View docs Why you should use Promises T… |
| [lukadev-0/rbx-typed-promise](https://github.com/lukadev-0/rbx-typed-promise) | library | 100 | 0 | MIT | 2023-06-18 | 0 | 1 | 2 of 7 | — |  |  | RbxTypedPromise This package wraps around roblox lua promise and adds types. Installation You can install this… |
| [Distracted-Games/LeanPromise](https://github.com/Distracted-Games/LeanPromise) | library | 93 | 501 | MIT | 2026-10-31 | 15 | 2 | 5 of 15 | — |  |  | LeanPromise A modern, robust, and strictly typed Promise implementation for Luau. This library is a complete, … |

## 36. Fast code means awkward rewrites

49 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [NormalDuck/jecs-addons](https://github.com/NormalDuck/jecs-addons) | library | 442 | 0 | None; package.json says MIT | 2025-10-11 | 0 | 5 | 8 of 22 | — |  | 1,659 |  |
| [@rbxts/jecs-relations](https://www.npmjs.com/package/@rbxts/jecs-relations) | library |  |  |  | 2026-12-07 (0.2.1) |  |  |  |  |  | 865 |  |
| [ukendio/matter](https://github.com/ukendio/matter) | framework | 2,016 | 721 | MIT | 2024-10-04 | 0 | 43 | 9 of 610 | yes |  | 448 | Matter is a modern ECS library for [Roblox] . [roblox]: https://www.roblox.com/ Installation Matter can be ins… |
| [@rbxts/pretty-matter-hooks](https://www.npmjs.com/package/@rbxts/pretty-matter-hooks) | library |  |  |  | 2024-10-02 (0.12.3) |  |  |  |  |  | 442 | A set of hooks to be used in pair with Matter ECS. |
| [cuberootmctoasted/covenant](https://github.com/cuberootmctoasted/covenant) | library | 2,619 | 0 | None; package.json says ISC | 2026-02-16 | 1 | 2 | 5 of 24 | — |  | 397 |  |
| [cmumme/matter-bootstrap](https://github.com/cmumme/matter-bootstrap) | framework | 316 | 0 | None; package.json says MIT | 2025-11-20 | 0 | 1 | 1 of 9 | — |  | 311 | under rework, see v2 rework branch! @rbxts/matter bootstrap A simple class that handles everything needed to b… |
| [@rbxts/easy_jecs](https://www.npmjs.com/package/@rbxts/easy_jecs) | library |  |  |  | 2026-03-07 (2.2.12) |  |  |  |  | deprecated on npm | 257 |  |
| [@rbxts/matter-sync](https://www.npmjs.com/package/@rbxts/matter-sync) | library |  |  |  | 2024-09-14 (0.4.0) |  |  |  |  |  | 250 | Server-client sync library for Matter ECS |
| [OverlineJunior/toucan](https://github.com/OverlineJunior/toucan) | framework | 1,736 | 3,085 | MIT | 2026-11-06 | 369 | 2 | 79 of 432 | no |  | 242 | Toucan Toucan is an opinionated Entity Component System framework for Roblox TS inspired by Rust's Bevy, favor… |
| [@rbxts/topo-runtime](https://www.npmjs.com/package/@rbxts/topo-runtime) | library |  |  |  | 2024-12-16 (0.8.0) |  |  |  |  |  | 190 | Topologically-aware runtime for Roblox |
| [@rbxts/topo-hooks](https://www.npmjs.com/package/@rbxts/topo-hooks) | library |  |  |  | 2024-11-16 (0.5.1) |  |  |  |  |  | 154 | Hooks for topo-runtime |
| [@rbxts/flamecs](https://www.npmjs.com/package/@rbxts/flamecs) | library |  |  |  | 2025-02-15 (0.1.0-rc.11) |  |  |  |  |  | 153 | Flamework + ECS = Flamecs 🔥 |
| [@rbxts/stitch](https://www.npmjs.com/package/@rbxts/stitch) | library |  |  |  | 2022-04-06 (1.0.5) |  |  |  |  |  | 132 | <h1 align="center">@rbxts/stitch</h1> |
| [ReturnedTrue/ecr-ts](https://github.com/ReturnedTrue/ecr-ts) | library | 1,769 | 0 | MIT | 2025-05-21 | 0 | 1 | 2 of 19 | — |  | 117 | Fork of ecr for Roblox ts. Differences to Luau version TS has no length operator, instead use .size() . Queues… |
| [ReturnedTrue/luau-thread](https://github.com/ReturnedTrue/luau-thread) | library | 88 | 0 | MIT | 2023-07-12 | 0 | 2 | 0 of 30 | — |  | 93 | Thread Fork of luau thread for Roblox ts The module must first export a function: Then, to get our module, we … |
| [NormalDuck/feces-ts](https://github.com/NormalDuck/feces-ts) | library | 708 | 0 | MIT | 2025-05-14 | 0 | 3 | 13 of 69 | — |  | 77 | Fast Entity Component Export System A generalized replication system for jecs that allows for easy and fast re… |
| [@rbxts/rblx-ecs](https://www.npmjs.com/package/@rbxts/rblx-ecs) | library |  |  |  | 2025-12-18 (1.3.2) |  |  |  |  |  | 63 |  |
| [lasttalon/matter-hooks-types](https://github.com/lasttalon/matter-hooks-types) | library | 340 | 0 | MIT | 2024-06-27 | 0 | 1 | 2 of 10 | no |  | 54 | Matter Hooks [![CI status][ci badge]][ci] [![Docs status][docs badge]][docs] [![NPM package version][npm badge… |
| [Deepsn/rbxts-coro](https://github.com/Deepsn/rbxts-coro) | library | 113 | 54 | Unlicense | 2024-10-29 | 0 | 1 | 5 of 30 | no |  | 54 | Coro Coro wraps the complexity that comes with developing using Roblox's Actors and allows you to run your mod… |
| [@rbxts/jade](https://www.npmjs.com/package/@rbxts/jade) | library |  |  |  | 2022-04-06 (0.0.1-beta.2) |  |  |  |  |  | 54 | Attempt at porting [Hecs](https://github.com/Ralith/hecs) made by Ralith to Roblox. Semantically identical API… |
| [@rbxts/jecs-hooks](https://www.npmjs.com/package/@rbxts/jecs-hooks) | library |  |  |  | 2024-10-13 (0.0.2) |  |  |  |  |  | 53 | Hooks for Jecs ECS |
| [plasma-node/CullThrottle-TS](https://github.com/plasma-node/CullThrottle-TS) | library | 1,863 | 0 | MPL-2.0 | 2024-12-07 | 0 | 1 | 0 of 39 | — |  | 49 | CullThrottle Manage effects for tens of thousands of objects, performantly. Please consider supporting my work… |
| [@rbxts/jecs-topo-runtime](https://www.npmjs.com/package/@rbxts/jecs-topo-runtime) | library |  |  |  | 2024-10-13 (0.0.3) |  |  |  |  |  | 48 | A Runtime for Jecs |
| [@rbxts/jecs-braces](https://www.npmjs.com/package/@rbxts/jecs-braces) | library |  |  |  | 2026-06-25 (1.0.2) |  |  |  |  |  | 41 |  |
| [@rbxts/luau-thread-fixed](https://www.npmjs.com/package/@rbxts/luau-thread-fixed) | library |  |  |  | 2025-03-01 (1.0.1) |  |  |  |  |  | 39 | Fork of [luau-thread](https://github.com/decimalcubed/luau-thread) for Roblox-ts |
| [danemalloy/ecs-lite](https://github.com/danemalloy/ecs-lite) | framework | 617 | 0 | MIT | 2025-08-01 | 0 | 1 | 4 of 18 | — |  | 37 |  |
| [@rbxts/roblox-parallel-worker](https://www.npmjs.com/package/@rbxts/roblox-parallel-worker) | library |  |  |  | 2022-08-12 (0.0.1-ts.1) |  |  |  |  |  | 31 | A ModuleScript library designed to abstract away Roblox's Actor model for parallel execution in favor of a sim… |
| [@rbxts/parallelworker](https://www.npmjs.com/package/@rbxts/parallelworker) | library |  |  |  | 2022-08-12 (0.0.1-ts.1) |  |  |  |  |  | 30 | A ModuleScript library designed to abstract away Roblox's Actor model for parallel execution in favor of a sim… |
| [@rbxts/anatta](https://www.npmjs.com/package/@rbxts/anatta) | library |  |  |  | 2022-05-05 (0.0.0-a-ts) |  |  |  |  |  | 27 |  |
| [@rbxts/jecs-world](https://www.npmjs.com/package/@rbxts/jecs-world) | library |  |  |  | 2025-04-06 (1.0.0) |  |  |  |  |  | 27 |  |
| [@rbxts/djecs](https://www.npmjs.com/package/@rbxts/djecs) | library |  |  |  | 2024-06-20 (0.1.0) |  |  |  |  |  | 25 | Stupidly fast Entity Component System |
| [Ukendio/jecs](https://github.com/Ukendio/jecs) | framework | 29,899 | 5,269 | MIT | 2026-12-04 | 75 | 55 | 106 of 818 | yes |  |  | Just a stupidly fast Entity Component System Entity Relationships as first class citizens Iterate 800,000 enti… |
| [PepeElToro41/pepecs](https://github.com/PepeElToro41/pepecs) | framework | 7,968 | 11,132 | MIT | 2026-10-09 | 38 | 2 | 9 of 37 | — |  |  |  |
| [PepeElToro41/replecs](https://github.com/PepeElToro41/replecs) | library | 7,376 | 5,630 | MIT | 2026-10-24 | 64 | 16 | 43 of 216 | yes |  |  | Replecs ⚡ Replecs is a feature rich, fast, flexible, powerful, and runtime/library agnostic replication librar… |
| [demi-dog/duplecs](https://github.com/demi-dog/duplecs) | library | 7,154 | 21,870 | MIT | 2026-10-02 | 49 | 3 | 0 of 49 | yes |  |  | duplecs Generalized per world replication for jecs. duplecs listens for changes in the server's jecs world, de… |
| [boatbomber/CullThrottle](https://github.com/boatbomber/CullThrottle) | library | 5,602 | 11,903 | MPL-2.0 | 2026-07-16 | 69 | 1 | 21 of 119 | — |  |  | CullThrottle Manage effects for tens of thousands of objects, performantly. CullThrottle is a client side Robl… |
| [matter-ecs/matter](https://github.com/matter-ecs/matter) | framework | 4,197 | 1,835 | MIT | 2024-11-24 | 0 | 35 | 50 of 345 | yes |  |  | Matter is a modern ECS library for [Roblox] . [roblox]: https://www.roblox.com/ Installation Matter can be ins… |
| [hardlyardi/b226](https://github.com/hardlyardi/b226) | framework | 3,461 | 2,912 | MIT | 2026-04-30 | 4 | 2 | 2 of 25 | yes | no longer maintained |  | ⚠️ B2 is no longer maintained! ⚠️ I recommend using OP Xenon Gandalf Zebra instead once it is released! It is … |
| [YetAnotherClown/planck](https://github.com/YetAnotherClown/planck) | framework | 3,329 | 1,096 | MIT | 2026-09-24 | 22 | 9 | 21 of 105 | — |  |  | Planck, an ECS Scheduler An Agnostic Scheduler, inspired by Bevy Schedules and Flecs Pipelines and Phases. Ins… |
| [PepeElToro41/jecs-utils](https://github.com/PepeElToro41/jecs-utils) | library | 2,102 | 0 | MIT | 2026-08-05 | 24 | 7 | 12 of 56 | — |  |  |  |
| [centau/ecr](https://github.com/centau/ecr) | framework | 1,960 | 3,891 | MIT | 2026-09-03 | 6 | 5 | 25 of 235 | yes |  |  | ⚠️ This library is in early stages of development with breaking changes being made often. ECR is a Luau ECS li… |
| [Mark-Marks/hammer](https://github.com/Mark-Marks/hammer) | library | 801 | 407 | MIT | 2026-08-03 | 5 | 3 | 21 of 58 | yes |  |  | <img alt "Pesde" src "https://img.shields.io/badge/dynamic/toml?url https%3A%2F%2Fraw.githubusercontent.com%2F… |
| [LithHash/AlloyECS](https://github.com/LithHash/AlloyECS) | framework | 622 | 452 | MIT | 2026-06-18 | 27 | 1 | 4 of 25 | — |  |  | AlloyECS An opinionated, lightweight, ECS for Luau. Installation OR You can also grab the latest code from her… |
| [neond00m/feces](https://github.com/neond00m/feces) | library | 583 | 3,496 | MIT | 2026-02-04 | 4 | 2 | 1 of 77 | — |  |  | Fast Entity Component Export System By Killer Games A generalized replication system for jecs that allows for … |
| [Mark-Marks/rubine](https://github.com/Mark-Marks/rubine) | framework | 497 | 0 | MIT | 2026-08-25 | 7 | 4 | 29 of 74 | no |  |  | An ergonomic, runtime agnostic scheduler for Jecs <img alt "Pesde" src "https://img.shields.io/badge/pesde YOU… |
| [artzified/weave](https://github.com/artzified/weave) | framework | 421 | 267 | MIT | 2026-04-16 | 110 | 2 | 19 of 111 | no |  |  | weave All the cores, none of the stress. Weave is a parallel execution framework for Roblox. It manages actor … |
| [bajsucks/paralib](https://github.com/bajsucks/paralib) | library | 277 | 0 | MIT | 2026-10-08 | 6 | 1 | 3 of 6 | — |  |  | paralib Simplest parallelization library. Installation add paralib bajsucks/paralib@ to your wally.toml to ins… |
| [rodrick160/PLua](https://github.com/rodrick160/PLua) | library | 251 | 0 | MPL-2.0 | 2024-02-23 | 0 | 2 | 4 of 25 | — |  |  | PLua PLua is a Roblox multithreading library created with the intent to provide a simple, effective, and effic… |
| [CenturionCodes/PludECS](https://github.com/CenturionCodes/PludECS) | framework | 94 | 0 | MIT | 2025-10-19 | 0 | 1 | 0 of 11 | — |  |  | PludECS Consistent and Fast ECS designed for Roblox |

## 6. One table type; #t lies

34 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [OverHash/Roblox-TS-Libraries](https://github.com/OverHash/Roblox-TS-Libraries) | library | 12,947 | 294 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2026-01-04 | 10 | 13 | 10 of 150 | — | archived | 10,753 | OverHash's roblox ts libraries These are libraries I have developed and maintain for the roblox ts ecosystem. … |
| [littensy/remap](https://github.com/littensy/remap) | library | 97 | 0 | MIT | 2024-06-13 | 0 | 4 | 2 of 12 | — |  | 1,033 | 🧊 Remap A module for transforming read only maps in Roblox TypeScript. Intended for using ReadonlyMap in a sta… |
| [Dionysusnu/rbxts-rust-classes](https://github.com/Dionysusnu/rbxts-rust-classes) | library | 1,607 | 668 | MPL-2.0 | 2024-09-19 | 0 | 3 | 42 of 232 | yes |  | 633 | @rbxts/rust classes Typescript implementations of Rust's std types Currently includes: Option\ Result\ Vec\ It… |
| [Scyfren/immut](https://github.com/Scyfren/immut) | library | 191 | 349 | MIT | 2023-06-15 | 0 | 5 | 7 of 79 | no |  | 478 | Immut A draft based immutable data library based on Immer View the docs TypeScript Usage |
| [howmanysmall/data-structures](https://github.com/howmanysmall/data-structures) | library | 1,304 | 155 | MIT | 2024-04-01 | 0 | 2 | 0 of 5 | — |  | 389 | Data Structures Questions Where's Queue? Just use an array. Where's Stack? Just use an array. Where's LinkedLi… |
| [@rbxts/phantom](https://www.npmjs.com/package/@rbxts/phantom) | library |  |  |  | 2024-10-21 (0.7.0) |  |  |  |  |  | 217 | Data manipulation library for Roblox |
| [Bytebit-Org/roblox-StacksAndQueues](https://github.com/Bytebit-Org/roblox-StacksAndQueues) | library | 60 | 206 | MIT | 2022-04-05 | 0 | 1 | 1 of 18 | yes |  | 136 | Stacks and Queues Stacks and Queues is a simple set of implementations of stack and queue data structures. Ins… |
| [Bytebit-Org/roblox-ReverseArray](https://github.com/Bytebit-Org/roblox-ReverseArray) | library | 9 | 25 | MIT | 2022-04-05 | 0 | 1 | 2 of 14 | yes |  | 136 | Reverse Array Reverse Array is a simple function that just reverses any array given to it. Installation roblox… |
| [tacheometry/rbxts-llama](https://github.com/tacheometry/rbxts-llama) | library | 2,073 | 0 | None; package.json says MIT | 2022-04-14 | 0 | 1 | 0 of 9 | — |  | 121 | 📚 Llama 🦙 Lua Library for Immutable Data TS typings for freddylist's "Llama" library. Some useful links: Llama… |
| [Bytebit-Org/roblox-LinkedLists](https://github.com/Bytebit-Org/roblox-LinkedLists) | library | 1,317 | 1,729 | MIT | 2022-04-05 | 0 | 1 | 15 of 76 | yes |  | 110 | Linked Lists Linked Lists is a module that provides basic linked list data structures. Installation roblox ts … |
| [@rbxts/better-immut](https://www.npmjs.com/package/@rbxts/better-immut) | library |  |  |  | 2024-09-15 (0.3.0) |  |  |  |  |  | 97 | Immutable data library |
| [Xuleos/DataStructures](https://github.com/Xuleos/DataStructures) | library | 1,334 | 0 | MIT | 2022-05-26 | 0 | 2 | 0 of 20 | — |  | 89 | Typings for HowManySmall's library of luau datastructure implementations https://github.com/howmanysmall/DataS… |
| [@rbxts/priorityqueue](https://www.npmjs.com/package/@rbxts/priorityqueue) | library |  |  |  | 2025-01-28 (3.1.0) |  |  |  |  |  | 84 | A simple priority queue implementation |
| [@rbxts/deepcopy](https://www.npmjs.com/package/@rbxts/deepcopy) | library |  |  |  | 2023-09-22 (0.1.3) |  |  |  |  |  | 82 | DeepCopy utility function. |
| [R-unic/rbx-lazy-iterator](https://github.com/R-unic/rbx-lazy-iterator) | library | 518 | 379 | None; package.json says ISC | 2025-05-31 | 0 | 1 | 2 of 11 | yes |  | 72 | LazyIterator Combines multiple array operations into an iterator and only applies operations when the iterator… |
| [glomdom/minheap](https://github.com/glomdom/minheap) | library | 65 | 0 | BSD | 2025-04-08 | 0 | 1 | 3 of 12 | — |  | 55 | minheap Simple and performant minheap implementation for Roblox. Usage |
| [FireTS/rbxts-priority-map](https://github.com/FireTS/rbxts-priority-map) | library | 128 | 0 | Apache-2.0 | 2021-04-10 | 0 | 1 | 1 of 7 | — |  | 53 | @rbxts/priority map @rbxts/priority map is a map that allows multiple values for a key, while only exposing a … |
| [@rbxts/array-utils](https://www.npmjs.com/package/@rbxts/array-utils) | library |  |  |  | 2025-03-19 (1.0.2) |  |  |  |  |  | 47 | Extra utility methods for roblox-ts arrays |
| [quamatic/fenwick-tree](https://github.com/quamatic/fenwick-tree) | library | 94 | 85 | MIT | 2024-12-18 | 0 | 2 | 0 of 8 | — |  | 46 | Fenwick Tree A 1 based Fenwick Tree implementation for Roblox, for efficient computation of dynamic prefix sum… |
| [@rbxts/tableutil2](https://www.npmjs.com/package/@rbxts/tableutil2) | library |  |  |  | 2023-09-22 (1.0.2) |  |  |  |  |  | 44 | ## Changes |
| [@rbxts/lua-table-utils](https://www.npmjs.com/package/@rbxts/lua-table-utils) | library |  |  |  | 2022-04-06 (1.2.0) |  |  |  |  |  | 38 | A helper package for Lua tables, adding certain abstraction layers to repetitive patterns. |
| [R-unic/better-queue](https://github.com/R-unic/better-queue) | library | 30 | 61 | None; package.json says ISC | 2025-04-14 | 0 | 1 | 3 of 10 | yes |  | 35 | @rbxts/better queue Simple O(1) queue implementation for Roblox Example |
| [noahwillcrow/roblox-ts_distinct-array](https://github.com/noahwillcrow/roblox-ts_distinct-array) | library | 271 | 487 | MIT | 2026-01-28 | 7 | 1 | 0 of 7 | — |  | 29 | DistinctArray A TypeScript/roblox ts array that enforces uniqueness of elements. Each value can only appear on… |
| [@rbxts/libopen-sortingby](https://www.npmjs.com/package/@rbxts/libopen-sortingby) | library |  |  |  | 2025-03-03 (1.0.0) |  |  |  |  |  | 23 | LibOpen's sortingBy |
| [shrjrd/rbxts-graph-data-structure](https://github.com/shrjrd/rbxts-graph-data-structure) | library | 735 | 750 | MIT | 2026-02-22 | 1 | 18 | 25 of 236 | — |  | 22 | graph data structure A graph data structure with topological sort. This library provides a minimalist implemen… |
| [noahwillcrow/roblox-ts_heap](https://github.com/noahwillcrow/roblox-ts_heap) | library | 71 | 222 | MIT | 2026-01-24 | 1 | 1 | 0 of 1 | — |  | 21 | @rbxts/heap A TypeScript/roblox ts binary heap (priority queue) implementation with support for both min heap … |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [PRMS-magnet/collections](https://github.com/PRMS-magnet/collections) | library | 2,646 | 5,763 | MIT | 2026-10-25 | 33 | 1 | 10 of 33 | yes |  |  | Collections Data structures for Luau Started: 2026 06 30 Last major update: 2026 07 02 Last updated: 2026 10 2… |
| [csqrl/sift](https://github.com/csqrl/sift) | library | 1,464 | 2,078 | MIT | 2025-03-12 | 0 | 8 | 2 of 40 | yes |  |  | [freddylist/llama]: https://github.com/freddylist/llama [osyrisrblx/t]: https://github.com/osyrisrblx/t [uplif… |
| [duckarmor/Freeze](https://github.com/duckarmor/Freeze) | library | 1,369 | 1,425 | MIT | 2023-05-27 | 0 | 2 | 2 of 28 | — |  |  | Installation With Wally Freeze Freeze is an immutable data structure library for Roblox Luau. Be sure to read … |
| [chriscerie/iter](https://github.com/chriscerie/iter) | library | 419 | 437 | MIT | 2023-09-20 | 0 | 1 | 1 of 19 | no |  |  | iter A composable immutable table library for Lua based on Rust's iterators. Why iter Composable Chaining oper… |
| [R-unic/array](https://github.com/R-unic/array) | library | 270 | 0 | MIT | 2023-10-23 | 0 | 2 | 11 of 32 | — |  |  | Array Array class for Roblox, featuring many familiar methods from JavaScript and more. Finding a pet by ID Ge… |
| [ffrostflame/TableKit](https://github.com/ffrostflame/TableKit) | library | 158 | 98 | MIT | 2024-03-13 | 0 | 4 | 2 of 17 | — |  |  | TableKit TableKit is a kit of functions to help manipulate & utilize tables more effectively. It contains vari… |
| [LastTalon/linked-list](https://github.com/LastTalon/linked-list) | library | 132 | 367 | MIT | 2023-08-11 | 0 | 1 | 3 of 14 | yes |  |  | Linked List This is a [Luau] linked list implementation for Roblox . [luau]: https://luau lang.org/ Installati… |

## 29. Multiplayer bugs are hard to reproduce

3 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [R-unic/input-capturer](https://github.com/R-unic/input-capturer) | library | 84 | 0 | None; package.json says ISC | 2026-03-01 | 3 | 1 | 0 of 7 | — |  | 45 | @rbxts/input capturer A module to record and then playback user inputs Example |
| [Tim7775/DebugRandom](https://github.com/Tim7775/DebugRandom) | library | 172 | 259 | MIT | 2025-05-10 | 0 | 1 | 2 of 40 | no |  | 36 | DebugRandom A wrapper around Roblox's Random class that enables users to serialize and set the state of the Ra… |
| [omarcoaraujo/scrim](https://github.com/omarcoaraujo/scrim) | tool | 1,340 | 879 | MIT | 2026-10-30 | 66 | 1 | 5 of 66 | yes |  |  | Integration testing for Roblox games, driven by bots. Features Specs run inside a real multiplayer Studio sess… |

## 26. Attributes, names and tags are untyped strings

29 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | framework | 872 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | — |  | 11,762 | Flamework Flamework is an extensible game framework. It requires typescript and offers many useful features an… |
| [rbxts-flamework/components](https://github.com/rbxts-flamework/components) | framework | 812 | 0 | MIT | 2025-09-03 | 0 | 2 | 10 of 82 | — |  | 5,358 |  |
| [Sleitnick/RbxObservers](https://github.com/Sleitnick/RbxObservers) | library | 449 | 0 | MIT | 2026-08-11 | 11 | 4 | 5 of 55 | no |  | 724 | RbxObservers A collection of observer utility functions. Installation Wally Add sleitnick/observers to depende… |
| [Tesmi-Develop/shared-component-flamework](https://github.com/Tesmi-Develop/shared-component-flamework) | library | 1,020 | 156 | MIT | 2025-12-03 | 0 | 2 | 18 of 71 | — |  | 593 | 🔥 shared components flamework A powerful library for creating synchronized server client components in Roblox.… |
| [zyrakia/zycore](https://github.com/zyrakia/zycore) | library | 2,976 | 1,037 | MIT | 2022-06-16 | 0 | 3 | 73 of 324 | — |  | 420 | Big Disclaimer Time I made this package with my project/future project needs in mind. This means that I will g… |
| [memothelemo/rbxts-binder](https://github.com/memothelemo/rbxts-binder) | library | 323 | 77 | None; package.json says MIT | 2022-08-07 | 0 | 6 | 8 of 48 | yes |  | 148 | @rbxts/binder Typings for Quenty's Binder (a Nevermore module) Installation NPM : npm i @rbxts/binder Yarn : y… |
| [@rbxts/fabric](https://www.npmjs.com/package/@rbxts/fabric) | library |  |  |  | 2022-04-06 (1.1.11) |  |  |  |  |  | 100 | roblox-ts typings for evaera's Fabric. |
| [cmumme/rbxts-component](https://github.com/cmumme/rbxts-component) | library | 79 | 4 | None; package.json says MIT | 2023-06-20 | 0 | 1 | 0 of 8 | — |  | 98 | @rbxts/component A simple tag based component library for Roblox TS. |
| [@rbxts/roblox-observers](https://www.npmjs.com/package/@rbxts/roblox-observers) | library |  |  |  | 2026-02-09 (1.0.13) |  |  |  |  |  | 93 | Observers to help simplify some specific event handling. |
| [@rbxts/query](https://www.npmjs.com/package/@rbxts/query) | library |  |  |  | 2023-10-25 (1.1.2) |  |  |  |  | deprecated on npm | 83 | A JQuery-like system for roblox-ts. |
| [shysolocup/rbxts-rquery](https://github.com/shysolocup/rbxts-rquery) | library | 138 | 11 | MIT | 2025-11-24 | 0 | 1 | 2 of 50 | no |  | 53 | ⚠️ PLEASE NOTE: this package is currently in active development and is far from finished ⚠️ A small feature ri… |
| [@rbxts/attributes-validate](https://www.npmjs.com/package/@rbxts/attributes-validate) | library |  |  |  | 2022-04-06 (1.3.0) |  |  |  |  |  | 48 | Package for validating instance attributes |
| [jackTabsCode/attribute-util](https://github.com/jackTabsCode/attribute-util) | library | 25 | 0 | MIT | 2023-04-17 | 0 | 1 | 0 of 4 | — |  | 45 | Attribute Util Makes dealing with attributes on Roblox instances a bit easier in Typescript. Installation Use … |
| [Fireboltofdeath/flamework-instance-parser](https://github.com/Fireboltofdeath/flamework-instance-parser) | library | 282 | 0 | None; package.json says ISC | 2025-04-22 | 0 | 1 | 0 of 3 | — |  | 35 | flamework instance parser This is a small library that allows you to convert instances into a specified struct… |
| [hero-ku/attributes](https://github.com/hero-ku/attributes) | library | 24 | 0 | MIT | 2021-09-24 | 0 | 1 | 1 of 2 | — |  | 34 | Attributes Attributes is a Roblox Typescript package for using type safe attributes. npm install @rbxts/attrib… |
| [zyrakia/rbxts-conf](https://github.com/zyrakia/rbxts-conf) | library | 152 | 0 | MIT | 2024-06-07 | 0 | 1 | 2 of 10 | — |  | 30 | Conf Conf is a simple module to get and set variables from a Roblox Configuration instance. Why Conf? Conf com… |
| [backslashkeys/strict-instances](https://github.com/backslashkeys/strict-instances) | library | 175 | 0 | None; package.json says ISC | 2022-10-05 | 0 | 1 | 0 of 3 | — |  | 29 | @rbxts/strict instances A library for handling instances used between the server and client on Roblox. Feature… |
| [cmumme/rbxts-attribute](https://github.com/cmumme/rbxts-attribute) | library | 32 | 0 | None; package.json says MIT | 2022-11-15 | 0 | 1 | 0 of 2 | — |  | 28 | @rbxts/attribute A small attribute manager for Roblox TS. |
| [AcurrzDev/rbxts-redblox-ts](https://github.com/AcurrzDev/rbxts-redblox-ts) | library | 105 | 0 | None; package.json says ISC | 2025-02-17 | 0 | 1 | 2 of 9 | — |  | 23 |  |
| [@rbxts/config](https://www.npmjs.com/package/@rbxts/config) | library |  |  |  | 2022-04-06 (0.0.1) |  |  |  |  |  | 23 | Config is a simple configuration maker for RobloxTS. Setting a variable on a config creates a value instance f… |
| [Quenty/NevermoreEngine](https://github.com/Quenty/NevermoreEngine) | framework | 119,422 | 68,761 | MIT | 2026-12-11 | 1,465 | 69 | 1186 of 5666 | yes |  |  | Nevermore ModuleScript loader with reusable and easy unified server client modules for faster game development… |
| [KashTheKing/library](https://github.com/KashTheKing/library) | library | 18,969 | 3,243 | MIT | 2026-11-14 | 100 | 2 | 1 of 97 | — |  |  | KashTheKing's Library Reusable Roblox building blocks, plugins, packages, and guides. Grab what you need! Docu… |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [ImAvafe/Moonlets](https://github.com/ImAvafe/Moonlets) | library | 1,601 | 137 | MIT | 2026-01-26 | 1 | 3 | 14 of 71 | no |  |  | Unopinionated utility modules for Roblox and Luau. Modules 🧩 Module Install Description Learn Wrapper Wally Bi… |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [notpoiu/QueryBuilder](https://github.com/notpoiu/QueryBuilder) | library | 1,107 | 645 | MIT | 2026-06-30 | 4 | 1 | 6 of 39 | no |  |  | QueryBuilder A verbose query builder for QueryDescendants . Devforum Post: QueryBuilder Wally Package: QueryBu… |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |
| [MarioChao/scoped-collection](https://github.com/MarioChao/scoped-collection) | library | 145 | 60 | MIT | 2026-11-17 | 3 | 1 | 0 of 3 | — |  |  | Scoped Collection CollectionService wrapper for managing tagged instances under certain ancestor roots. About … |
| [areshaistg/component](https://github.com/areshaistg/component) | library | 103 | 0 | MIT | 2024-01-22 | 0 | 1 | 0 of 12 | — |  |  | Component Roblox Component Module that integrates CollectionService Tags and Attributes together. WIth typesaf… |

## 27. Renaming in a big codebase is risky

1 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [SackBart/RePath-Roblox](https://github.com/SackBart/RePath-Roblox) | tool | 0 | 0 | BSD | 2026-04-19 | 26 | 3 | 2 of 22 | — |  |  | RePath RePath is an Extension that watches your Explorer. When you move a ModuleScript to a new location, RePa… |

## 39. Slow code is invisible until profiled

17 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [@rbxts/jabby](https://www.npmjs.com/package/@rbxts/jabby) | library |  |  |  | 2026-02-28 (0.5.1) |  |  |  |  |  | 5,362 | jabby is a debugger for [jecs](https://github.com/ukendio/jecs) based off [gorp](https://github.com/aloroid/go… |
| [@rbxts/toucan-debugger](https://www.npmjs.com/package/@rbxts/toucan-debugger) | library |  |  |  | 2026-11-13 (1.1.0) |  |  |  |  |  | 362 | A visual debugger plugin for [Toucan](https://github.com/OverlineJunior/toucan). |
| [ReturnedTrue/gorp-ts](https://github.com/ReturnedTrue/gorp-ts) | library | 6,225 | 0 | MIT | 2025-05-21 | 0 | 2 | 2 of 10 | — |  | 107 | gorp ts Fork of gorp for Roblox ts. Notice It is preferred that you use jabby / ebba for new work. Differences… |
| [@rbxts/rofraps](https://www.npmjs.com/package/@rbxts/rofraps) | library |  |  |  | 2023-02-28 (1.2.7) |  |  |  |  |  | 103 | RoFraps is used to measure some performance related things. Ported to Roblox-TS, originally made by HowManySma… |
| [ReturnedTrue/gorp-ecr-ts](https://github.com/ReturnedTrue/gorp-ecr-ts) | library | 436 | 0 | MIT | 2024-07-10 | 0 | 2 | 1 of 4 | — |  | 55 |  |
| [@rbxts/ebba](https://www.npmjs.com/package/@rbxts/ebba) | library |  |  |  | 2025-07-22 (0.2.5) |  |  |  |  |  | 41 | jabby is a debugger for [jecs](https://github.com/ukendio/jecs) based off [gorp](https://github.com/aloroid/go… |
| [alicesaidhi/jabby](https://github.com/alicesaidhi/jabby) | tool | 10,281 | 920 | MIT | 2026-01-23 | 1 | 4 | 23 of 157 | no |  |  | jabby jabby is a debugger for jecs based off gorp It's still in the early stages of development and is very ex… |
| [AsynchronousAI/scriptbench](https://github.com/AsynchronousAI/scriptbench) | tool | 7,702 | 396 | MIT | 2026-08-02 | 17 | 4 | 18 of 137 | — |  |  | Scriptbench Open source benchmarking plugin for Roblox, built using roblox ts & React. Licensed under MIT Lice… |
| [mattydou/heatmap-optimizer-plugin](https://github.com/mattydou/heatmap-optimizer-plugin) | tool | 7,078 | 0 | None | 2026-09-09 | 2 | 1 | 0 of 2 | — |  |  | Visual Map Profiler Studio plugin for spotting heavy regions in large maps. Scans Workspace into 3D cubes, cou… |
| [XoifaiI/rbx-bench](https://github.com/XoifaiI/rbx-bench) | tool | 5,994 | 1,132 | MIT | 2026-11-29 | 12 | 1 | 2 of 11 | — |  |  | rbx bench rbx bench is a benchmark plugin for Roblox Studio. It times functions against each other, shows how … |
| [Pyseph/PacketProfiler](https://github.com/Pyseph/PacketProfiler) | tool | 4,587 | 360 | MIT | 2026-09-09 | 6 | 4 | 8 of 87 | no |  |  | PacketProfiler Extensible replication profiler for Roblox &nbsp; Introduction Packet Profiler shows the volume… |
| [KYRORBLX/Lori](https://github.com/KYRORBLX/Lori) | library | 2,883 | 0 | MIT | 2026-07-01 | 23 | 2 | 0 of 23 | — |  |  | Tiny Roblox debug UI for traces, live rows, timings, casts, and graphs. Install · How It Works · Using It · Gr… |
| [JustChooseAndrew/tracy-luau](https://github.com/JustChooseAndrew/tracy-luau) | tool | 2,107 | 218 | MIT | 2026-11-26 | 20 | 1 | 0 of 20 | yes |  |  | Tracy Luau is a profiler for Roblox, built on Tracy. Instrument your code with zones, and every Studio playtes… |
| [Rupiahkuat/FPS-Doctor](https://github.com/Rupiahkuat/FPS-Doctor) | tool | 965 | 0 | MIT | 2026-11-25 | 4 | 1 | 0 of 4 | — |  |  | 🩺 FPS Doctor Smart Collision & Performance Auditor for Roblox Studio. FPS Doctor is a lightweight, single file… |
| [JakeyWasTaken/CeiveImOverlay](https://github.com/JakeyWasTaken/CeiveImOverlay) | library | 456 | 46 | MIT | 2025-12-24 | 2 | 2 | 0 of 14 | — |  |  | Intro CeiveImOverlay is a quick and easy way of creating a debug overlay for miscellaneous information. No nee… |
| [PysephWasntAvailable/RemotePacketSizeCounter](https://github.com/PysephWasntAvailable/RemotePacketSizeCounter) | library | 236 | 0 | MIT | 2026-08-30 | 1 | 4 | 0 of 33 | — |  |  | RemotePacketSizeCounter Calculates the size of remote packet data in bytes, given the packet data. Used in htt… |
| [TylerAtStarboard/RuntimeGameExplorer](https://github.com/TylerAtStarboard/RuntimeGameExplorer) | tool | 0 | 0 | None | 2026-06-07 | 13 | 1 | 0 of 13 | — |  |  | Runtime Game Explorer I made a runtime explorer for devs a couple years back to help debug live games. It lets… |

## 14. Server and client code mix

3 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | framework | 872 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | — |  | 11,762 | Flamework Flamework is an extensible game framework. It requires typescript and offers many useful features an… |
| [@rbxts/providerservice](https://www.npmjs.com/package/@rbxts/providerservice) | library |  |  |  | 2025-12-09 (1.0.0) |  |  |  |  |  | 27 | A lightweight roblox-ts framework offering Service creation and client-server separation and usage |
| [LDGerrits/rogen](https://github.com/LDGerrits/rogen) | tool | 54,478 | 93,385 | MIT | 2026-12-14 | 3,095 | 4 | 275 of 2451 | yes |  |  | Rogen A Rojo superset that keeps each feature's server and client code in one folder. Rogen generates the Rojo… |

## 12. Remote names are strings

95 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | framework | 872 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | — |  | 11,762 | Flamework Flamework is an extensible game framework. It requires typescript and offers many useful features an… |
| [rbxts-flamework/networking](https://github.com/rbxts-flamework/networking) | framework | 894 | 0 | MIT | 2025-09-03 | 0 | 2 | 5 of 68 | — |  | 8,130 |  |
| [roblox-aurora/rbx-net](https://github.com/roblox-aurora/rbx-net) | library | 2,379 | 0 | MIT | 2025-01-30 | 0 | 12 | 22 of 165 | no |  | 1,375 | RbxNet Advanced multi language networking framework for Roblox. RbxNet is a definition based networking framew… |
| [Hawakiki/netweave-ts](https://github.com/Hawakiki/netweave-ts) | library | 18,167 | 31,843 | MIT | 2026-12-05 | 72 | 1 | 1 of 65 | — |  | 1,163 | English 한국어 netweave ts netweave는 Luau 로 쓴 Roblox 네트워킹 라이브러리다. 채널은 한 번 선언하고, 그 선언에 페이로드, 보내는 빈도, 보낼 수 있는 사람을 적… |
| [R-unic/tether](https://github.com/R-unic/tether) | library | 1,216 | 587 | None; package.json says ISC | 2026-05-12 | 30 | 4 | 30 of 161 | yes |  | 869 | Tether A message based networking solution for Roblox with automatic binary serialization and type validation.… |
| [Tesmi-Develop/shared-component-flamework](https://github.com/Tesmi-Develop/shared-component-flamework) | library | 1,020 | 156 | MIT | 2025-12-03 | 0 | 2 | 18 of 71 | — |  | 593 | 🔥 shared components flamework A powerful library for creating synchronized server client components in Roblox.… |
| [cuberootmctoasted/covenant](https://github.com/cuberootmctoasted/covenant) | library | 2,619 | 0 | None; package.json says ISC | 2026-02-16 | 1 | 2 | 5 of 24 | — |  | 397 |  |
| [@rbxts/shared-classes-reflex](https://www.npmjs.com/package/@rbxts/shared-classes-reflex) | library |  |  |  | 2024-07-15 (2.1.5) |  |  |  |  |  | 314 |  |
| [@rbxts/matter-sync](https://www.npmjs.com/package/@rbxts/matter-sync) | library |  |  |  | 2024-09-14 (0.4.0) |  |  |  |  |  | 250 | Server-client sync library for Matter ECS |
| [monotter/netts](https://github.com/monotter/netts) | library | 213 | 0 | Apache-2.0 | 2022-08-01 | 0 | 3 | 12 of 34 | — |  | 244 | NetTS You can use with both RobloxTS and Plain LuaU installation and importing RobloxTS Import Roblox LuaU Eve… |
| [YetAnotherClown/YetAnotherNet](https://github.com/YetAnotherClown/YetAnotherNet) | library | 2,344 | 591 | MIT | 2026-03-27 | 2 | 6 | 41 of 205 | yes | deprecated | 186 | [!CAUTION] YetAnotherNet is now deprecated , it is not recommended for use in new projects. I suggest using Bl… |
| [@rbxts/wired](https://www.npmjs.com/package/@rbxts/wired) | library |  |  |  | 2025-01-17 (0.2.4) |  |  |  |  |  | 185 | Lightweight Remote Wrapper for Roblox |
| [Rimuy/netbuilder](https://github.com/Rimuy/netbuilder) | library | 1,802 | 0 | MIT | 2022-06-13 | 0 | 2 | 5 of 68 | — |  | 175 | NetBuilder Abstract and declarative networking library for Roblox. NetBuilder is a Roblox networking library, … |
| [@rbxts/replion](https://www.npmjs.com/package/@rbxts/replion) | library |  |  |  | 2026-02-18 (1.0.21) |  |  |  |  |  | 156 | Install with [wally](https://wally.run/):\ `Replion = "shouxtech/replion@1.0.21"` |
| [evilbocchi/fletchette](https://github.com/evilbocchi/fletchette) | library | 1,756 | 876 | MIT | 2026-02-17 | 1 | 2 | 4 of 63 | no |  | 153 | Fletchette A type safe networking library for roblox ts that simplifies client server communication. Features … |
| [surfdev7/atlas](https://github.com/surfdev7/atlas) | library | 470 | 0 | MIT | 2022-01-09 | 0 | 2 | 7 of 43 | — |  | 139 | Atlas is a rbxts library designed to help eliminate the repetitive aspects of Roblox Development. Docs Documen… |
| [@rbxts/fast-replica](https://www.npmjs.com/package/@rbxts/fast-replica) | library |  |  |  | 2022-04-06 (3.0.2) |  |  |  |  |  | 137 | A simple and intuitive package for sharing data from server to client. |
| [Bytebit-Org/roblox-ServerNetworkedValues](https://github.com/Bytebit-Org/roblox-ServerNetworkedValues) | library | 736 | 0 | MIT | 2022-03-20 | 0 | 2 | 5 of 38 | yes |  | 127 | roblox ServerNetworkedValues A Roblox TS library for networking values from the server to the client Installat… |
| [@rbxts/cachefy](https://www.npmjs.com/package/@rbxts/cachefy) | library |  |  |  | 2025-07-30 (1.2.4) |  |  |  |  |  | 114 | Cachefy is a tool that provides an advanced cache that auto-cleanups every-time you want and also replicates i… |
| [SawcyD/wispr](https://github.com/SawcyD/wispr) | library | 1,336 | 0 | ISC | 2026-01-06 | 8 | 2 | 0 of 7 | — |  | 111 | Wispr Server authoritative state replication system for Roblox TypeScript Wispr provides a simple, safe, and e… |
| [littensy/flamework-gateways-mod](https://github.com/littensy/flamework-gateways-mod) | library | 672 | 89 | None; package.json says ISC | 2021-12-16 | 0 | 2 | 2 of 36 | — |  | 109 | 🌉flamework gateways mod🌉 A Flamework networking mod ✨ Featuring 🌉 Gateways Handle remote events and functions … |
| [OphidieDev/Replica](https://github.com/OphidieDev/Replica) | library | 1,398 | 0 | Apache-2.0 | 2026-03-04 | 13 | 4 | 0 of 24 | no |  | 94 | replica (loleris replica ) Roblox server to client state replication solution which lets the developer subscri… |
| [wo-der/bytenet-fixed](https://github.com/wo-der/bytenet-fixed) | library | 1,123 | 0 | MIT | 2025-03-05 | 0 | 1 | 1 of 17 | — |  | 92 | ByteNet Simple, buffer based networking. GitHub Documentation ByteNet is an networking library which takes you… |
| [Bytebit-Org/roblox-NetworkedSignals](https://github.com/Bytebit-Org/roblox-NetworkedSignals) | library | 396 | 0 | MIT | 2021-11-05 | 0 | 3 | 4 of 67 | yes |  | 92 | Networked Signals A TypeScript wrapper for RemoteEvent s that provides a type safe interface for networked sig… |
| [Tesmi-Devlop/shared-class](https://github.com/Tesmi-Devlop/shared-class) | library | 433 | 0 | MIT | 2024-01-18 | 0 | 1 | 3 of 15 | — |  | 90 | 🖥 SharedClass A package that utilizes decorators to sync a class between server and client. |
| [xethlyx/dispatcher](https://github.com/xethlyx/dispatcher) | library | 201 | 0 | ISC | 2021-07-17 | 0 | 1 | 1 of 11 | — |  | 90 | Dispatcher A multi purpose dispatcher for easy cross boundary and internal communication. This is, from an ext… |
| [tacheometry/SimpleSignals](https://github.com/tacheometry/SimpleSignals) | library | 207 | 0 | MIT | 2021-05-29 | 0 | 3 | 2 of 56 | — | no longer being updated | 87 | Note: this repository is no longer being updated. Please consider other, more feature rich alternatives such a… |
| [6ixfalls/rbxts-mad-replica](https://github.com/6ixfalls/rbxts-mad-replica) | library | 1,746 | 0 | Apache-2.0 | 2025-08-09 | 0 | 5 | 9 of 38 | no |  | 84 | Replica Typings roblox ts typings for Replica made by MadStudio. Scrapped together hackily, but it works. Wait… |
| [MelonBytes-Studio/sweet-charm](https://github.com/MelonBytes-Studio/sweet-charm) | library | 391 | 475 | MIT | 2025-05-19 | 0 | 1 | 0 of 18 | — |  | 83 | 🌸 Sweet Charm Library for charm that allows to create atom classes and sync them using repositories ⚙️ Credits… |
| [Mixu78/replicaservice-typings](https://github.com/Mixu78/replicaservice-typings) | library | 2,096 | 0 | Apache-2.0 | 2022-11-07 | 0 | 4 | 0 of 26 | — |  | 79 | ReplicaService Typings roblox ts typings for ReplicaService made by MadStudio. Table of Contents TypeScript Ex… |
| [RsMan-Dev/rbxts-bridge](https://github.com/RsMan-Dev/rbxts-bridge) | library | 336 | 0 | MIT | 2025-05-11 | 0 | 1 | 3 of 13 | — |  | 78 | @rbxts/bridge A TypeScript library for Roblox that provides a simple and type safe way to communicate between … |
| [NormalDuck/feces-ts](https://github.com/NormalDuck/feces-ts) | library | 708 | 0 | MIT | 2025-05-14 | 0 | 3 | 13 of 69 | — |  | 77 | Fast Entity Component Export System A generalized replication system for jecs that allows for easy and fast re… |
| [@rbxts/abstractify](https://www.npmjs.com/package/@rbxts/abstractify) | library |  |  |  | 2022-04-06 (1.1.5) |  |  |  |  |  | 76 | Roblox networking similar to many event based systems found in TypeScript and JavaScript. Slightly based off o… |
| [@rbxts/rblxsync](https://www.npmjs.com/package/@rbxts/rblxsync) | library |  |  |  | 2024-11-25 (1.1.2) |  |  |  |  |  | 75 | An extended seperate package for RblxState designed for syncing server-side states to the client from the serv… |
| [@rbxts/link](https://www.npmjs.com/package/@rbxts/link) | library |  |  |  | 2024-06-16 (1.2.3) |  |  |  |  |  | 74 | Extremely simple networking library that allows you to create shared modules for remotes that are the same bet… |
| [rbxts-libraries/rbxts-mutable-fast-replica](https://github.com/rbxts-libraries/rbxts-mutable-fast-replica) | library | 341 | 0 | MIT | 2026-06-09 | 11 | 2 | 3 of 21 | — |  | 73 | (Mutable) Fast Replica This is a fork of @rbxts/fast replica that removes the reliance of the DeepReadonly typ… |
| [headjoe3/rbxts-replica](https://github.com/headjoe3/rbxts-replica) | library | 1,640 | 0 | MIT | 2020-04-16 | 0 | 2 | 0 of 15 | — |  | 70 | rbxts replica Roblox TS Typings for Replica installation npm install save @rbxts/replica |
| [@rbxts/encryptednet](https://www.npmjs.com/package/@rbxts/encryptednet) | library |  |  |  | 2023-05-14 (4.0.1) |  |  |  |  |  | 70 | Typings for the EncryptedNet Library. |
| [@rbxts/flamework-shared-components-react](https://www.npmjs.com/package/@rbxts/flamework-shared-components-react) | library |  |  |  | 2024-03-01 (1.1.4) |  |  |  |  | deprecated on npm | 68 |  |
| [@rbxts/reply](https://www.npmjs.com/package/@rbxts/reply) | library |  |  |  | 2024-09-09 (0.0.4) |  |  |  |  |  | 62 | Advanced lightweight rokux-like store replicator. |
| [monotter/storets](https://github.com/monotter/storets) | library | 480 | 0 | Apache-2.0 | 2023-05-19 | 0 | 1 | 4 of 12 | — |  | 57 |  |
| [murmanox/ts-remote](https://github.com/murmanox/ts-remote) | library | 134 | 0 | None; package.json says MIT | 2021-07-11 | 0 | 2 | 0 of 15 | — |  | 57 | ts remote Babby's first package. A very simple TS wrapper for Remote Events and Remote Functions. Basically a … |
| [TrizaCorporation/TNet-ts](https://github.com/TrizaCorporation/TNet-ts) | library | 239 | 0 | MIT | 2023-02-05 | 0 | 1 | 2 of 13 | — |  | 54 | TNet ts |
| [synpixel/Red](https://github.com/synpixel/Red) | library | 795 | 229 | MIT | 2023-07-15 | 0 | 4 | 15 of 59 | — |  | 53 | @rbxts/red roblox ts wrapper around Red. Example Server Client |
| [NormalDuck/delta-compress-ts](https://github.com/NormalDuck/delta-compress-ts) | library | 785 | 443 | MIT | 2025-07-31 | 0 | 7 | 1 of 14 | — |  | 52 | DeltaCompress DeltaCompress is a Roblox library to efficiently replicate tables. It calculates the difference … |
| [raphtalia/Postman](https://github.com/raphtalia/Postman) | library | 249 | 0 | MIT | 2022-07-24 | 0 | 1 | 0 of 5 | no |  | 48 | Postman |
| [Mixu78/net-eventemitter](https://github.com/Mixu78/net-eventemitter) | library | 287 | 95 | None; package.json says ISC | 2021-03-16 | 0 | 1 | 0 of 4 | — |  | 37 | @rbxts/net eventemitter @rbxts/eventemitter but with 100% more RemoteEvents Installation Usage First make an o… |
| [karikera/rbx-remoteevent](https://github.com/karikera/rbx-remoteevent) | library | 77 | 0 | None; package.json says ISC | 2019-06-05 | 0 | 1 | 0 of 3 | — |  | 33 | Definations TO Implements! Reference createServerRemoteEvents Function Parameter args:{client:FunctionObjects,… |
| [@rbxts/aegis](https://www.npmjs.com/package/@rbxts/aegis) | library |  |  |  | 2026-04-29 (1.0.1) |  |  |  |  |  | 33 | Encrypted and authenticated networking library |
| [@rbxts/omeganet](https://www.npmjs.com/package/@rbxts/omeganet) | library |  |  |  | 2026-04-21 (1.0.1) |  |  |  |  |  | 32 | Reactive signals and networking for Roblox-TS (middleware, remotes, observables) |
| [@rbxts/rbxts-link](https://www.npmjs.com/package/@rbxts/rbxts-link) | library |  |  |  | 2026-03-07 (2.0.0) |  |  |  |  | deprecated on npm | 32 |  |
| [backslashkeys/strict-instances](https://github.com/backslashkeys/strict-instances) | library | 175 | 0 | None; package.json says ISC | 2022-10-05 | 0 | 1 | 0 of 3 | — |  | 29 | @rbxts/strict instances A library for handling instances used between the server and client on Roblox. Feature… |
| [KyleHercegg/replica](https://github.com/KyleHercegg/replica) | library | 1,280 | 0 | None; package.json says MIT | 2026-04-20 | 2 | 1 | 0 of 2 | — |  | 25 |  |
| [Mixu78/net-functions](https://github.com/Mixu78/net-functions) | library | 124 | 57 | None; package.json says ISC | 2021-01-25 | 0 | 1 | 0 of 3 | — |  | 25 | @rbxts/net functions Installation Usage First make two objects with and pairs, for example Then create a serve… |
| [ericplane/Scribe](https://github.com/ericplane/Scribe) | library | 34,424 | 82,322 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes |  |  | Scribe Persistent, fully typed, automatically replicated player data for Roblox Luau and roblox ts, built on P… |
| [AstaWasTaken/NetRay-Compile](https://github.com/AstaWasTaken/NetRay-Compile) | tool | 19,520 | 2,789 | MIT | 2026-12-09 | 37 | 2 | 2 of 35 | yes |  |  | NetRay Compiler v0.2.1 [BETA] Compile IDL schemas into typed Roblox Luau networking modules through the Studio… |
| [KashTheKing/library](https://github.com/KashTheKing/library) | library | 18,969 | 3,243 | MIT | 2026-11-14 | 100 | 2 | 1 of 97 | — |  |  | KashTheKing's Library Reusable Roblox building blocks, plugins, packages, and guides. Grab what you need! Docu… |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [Axp3cter/Lync](https://github.com/Axp3cter/Lync) | library | 13,060 | 21,507 | MIT | 2026-10-01 | 684 | 3 | 1 of 683 | yes |  |  | Lync Typed buffer networking for Roblox: packets, queries, and replicated sets. Declare your schema once, in a… |
| [PepeElToro41/replecs](https://github.com/PepeElToro41/replecs) | library | 7,376 | 5,630 | MIT | 2026-10-24 | 64 | 16 | 43 of 216 | yes |  |  | Replecs ⚡ Replecs is a feature rich, fast, flexible, powerful, and runtime/library agnostic replication librar… |
| [demi-dog/duplecs](https://github.com/demi-dog/duplecs) | library | 7,154 | 21,870 | MIT | 2026-10-02 | 49 | 3 | 0 of 49 | yes |  |  | duplecs Generalized per world replication for jecs. duplecs listens for changes in the server's jecs world, de… |
| [1axen/blink](https://github.com/1axen/blink) | tool | 6,441 | 1,790 | MIT | 2026-09-19 | 13 | 18 | 94 of 470 | yes |  |  | An IDL compiler written in Luau for ROBLOX buffer networking Performance Blink aims to generate the most perfo… |
| [wrello/Plums](https://github.com/wrello/Plums) | library | 4,129 | 0 | None | 2026-11-20 | 187 | 3 | 0 of 179 | — | no longer being maintained |  | Plums API: wrello.github.io/Plums/ ⚠️Currently in beta. Not recommended for use in production.⚠️ Why Plums Exi… |
| [coconut-crew/lux](https://github.com/coconut-crew/lux) | library | 4,064 | 0 | MIT | 2026-11-02 | 4 | 1 | 0 of 4 | yes |  |  | Lux Lux is a work in progress runtime agnostic ser/des, networking, and code generation tool for Luau. Feature… |
| [charliekendle/networking](https://github.com/charliekendle/networking) | library | 3,929 | 1,625 | MIT | 2026-07-22 | 10 | 1 | 0 of 10 | yes |  |  | Networking Production grade, type safe networking for Roblox. Channels, middleware, validation, security, and … |
| [Stratiz/DataStream](https://github.com/Stratiz/DataStream) | library | 3,808 | 4,797 | MIT | 2026-12-06 | 18 | 1 | 17 of 49 | — |  |  | DataStream Real time server to client state for Roblox. A stream is a DataState state the server writes and ch… |
| [thekingofspace/Pigeon](https://github.com/thekingofspace/Pigeon) | library | 3,193 | 5,442 | MIT | 2026-11-26 | 15 | 2 | 1 of 14 | — |  |  | Pigeon Networking for Roblox that stays small as your game grows. Documentation &nbsp;·&nbsp; Getting Started … |
| [imezx/Warp](https://github.com/imezx/Warp) | library | 3,129 | 1,032 | MIT | 2026-10-10 | 107 | 8 | 35 of 161 | no |  |  | Warp A rapidly fast & powerful networking library. Why Warp ⚡ Performance Warp is rapidly fast with much less … |
| [encodedlux/pact](https://github.com/encodedlux/pact) | library | 3,008 | 379 | MIT | 2026-11-25 | 13 | 1 | 5 of 13 | no |  |  | Pact Pact is a modern & declarative buffer networking library for Roblox, offering a high performance, strictl… |
| [Brawldude2/RemoteTable-Light](https://github.com/Brawldude2/RemoteTable-Light) | library | 2,259 | 0 | GPL | 2026-07-29 | 12 | 2 | 7 of 12 | — |  |  |  |
| [anexpia/syncee](https://github.com/anexpia/syncee) | library | 2,091 | 0 | MIT | 2026-08-05 | 23 | 1 | 4 of 23 | — |  |  | Syncee A lightweight, flexible, optionally schema driven one way data replication library for Roblox that give… |
| [Elitriare/ByteNet-Max](https://github.com/Elitriare/ByteNet-Max) | library | 1,862 | 0 | MIT | 2026-06-18 | 16 | 11 | 12 of 68 | no |  |  | ByteNet Max Typed, buffer based networking for Roblox—with packets for events and queries for request/response… |
| [Synvasive/Mirror](https://github.com/Synvasive/Mirror) | library | 1,826 | 0 | MIT | 2026-10-13 | 6 | 1 | 0 of 6 | — |  |  | Mirror Lightweight table replication for Roblox. Mirror keeps a server table in sync with the clients that sho… |
| [wobotomite/sendbufs](https://github.com/wobotomite/sendbufs) | library | 1,547 | 0 | MIT | 2026-09-23 | 46 | 2 | 7 of 45 | — |  |  | Intro: sendbufs is a networking library with buffer compression and type validation via schemas. Getting Start… |
| [astroguh01-arch/Vector](https://github.com/astroguh01-arch/Vector) | library | 1,463 | 0 | MIT | 2026-11-14 | 66 | 1 | 19 of 60 | — |  |  | Vector ⚡ High Performance, Kinematically Synchronized State Engine for Roblox Vector is an event driven, hardw… |
| [Venignuss/gamestate](https://github.com/Venignuss/gamestate) | library | 1,445 | 0 | MIT | 2026-09-26 | 19 | 2 | 5 of 19 | — |  |  | GameState A single source of truth for your game's state, shared between server and client, with built in repl… |
| [TheRealKr3ative/Schema](https://github.com/TheRealKr3ative/Schema) | library | 1,379 | 0 | MIT | 2026-05-23 | 130 | 1 | 1 of 129 | — |  |  | Schema Roblox Networking Library A type safe networking library for Roblox. Clean API for defining channels, v… |
| [athar-adv/ReplicatedRegistry2](https://github.com/athar-adv/ReplicatedRegistry2) | library | 1,361 | 0 | MIT | 2026-07-22 | 14 | 2 | 6 of 49 | — |  |  | ReplicatedRegistry2 Successor to the ReplicatedRegistry library, created to make client server data syncing ea… |
| [littensy/remo](https://github.com/littensy/remo) | library | 1,337 | 1,283 | MIT | 2025-12-01 | 0 | 7 | 11 of 89 | yes |  |  | ⚡️ Remo Remo is a simple and type safe remote library for Roblox. It's easy to set up events and asynchronous … |
| [Madonox/Commons](https://github.com/Madonox/Commons) | library | 1,301 | 50 | None | 2025-07-22 | 0 | 1 | 4 of 28 | — |  |  | Commons is depreciated as of now. I'm remaking Netty from the ground up, with better performance and serializa… |
| [MadStudioRoblox/Replica](https://github.com/MadStudioRoblox/Replica) | library | 1,280 | 0 | Apache-2.0 | 2025-08-07 | 0 | 2 | 3 of 11 | no |  |  | MAD STUDIO Replica Replica is a Roblox server to client state replication solution which lets the developer su… |
| [revvy02/Tenet](https://github.com/revvy02/Tenet) | library | 1,105 | 2,858 | MIT | 2023-06-23 | 0 | 3 | 6 of 31 | — |  |  | Tenet Tenet Roblox networking library View docs Install using Package Manager Tenet can be installed as a pack… |
| [ffrostflame/BridgeNet](https://github.com/ffrostflame/BridgeNet) | library | 1,058 | 436 | MIT | 2022-10-30 | 0 | 11 | 20 of 130 | — |  |  | BridgeNet Insanely optimized networking library for Roblox, with roblox ts support. Documentation Latest relea… |
| [Grunionnn/DataService](https://github.com/Grunionnn/DataService) | library | 1,009 | 0 | None; wally.toml says MIT | 2026-07-15 | 2 | 1 | 0 of 2 | — |  |  | DataService DataService is a type safe Roblox data store wrapper with automatic client replication, nested val… |
| [movloat/SentinelNet](https://github.com/movloat/SentinelNet) | library | 982 | 0 | MIT | 2026-12-11 | 6 | 1 | 1 of 5 | — |  |  | SentinelNet A lightweight, high performance Network WAF and Gateway for Roblox. SentinelNet sits between Roblo… |
| [SolarScuffle-Bot/DeepDelta](https://github.com/SolarScuffle-Bot/DeepDelta) | library | 831 | 0 | MIT | 2026-01-30 | 5 | 2 | 2 of 18 | — |  |  | A Luau library that serializes nested table diffs into buffers. Similar to DeltaCompress, but supporting neste… |
| [ffrostfall/ByteNet](https://github.com/ffrostfall/ByteNet) | library | 785 | 0 | MIT | 2025-08-01 | 0 | 9 | 15 of 76 | — |  |  | ByteNet Simple, buffer based networking. GitHub Documentation ByteNet is an networking library which takes you… |
| [ffrostflame/BridgeNet2](https://github.com/ffrostflame/BridgeNet2) | library | 766 | 428 | MIT | 2025-02-19 | 0 | 11 | 12 of 113 | — |  |  | I strongly recommend you use ByteNet over BridgeNet2: https://github.com/ffrostflame/ByteNet BridgeNet2 v1.0.0… |
| [neond00m/feces](https://github.com/neond00m/feces) | library | 583 | 3,496 | MIT | 2026-02-04 | 4 | 2 | 1 of 77 | — |  |  | Fast Entity Component Export System By Killer Games A generalized replication system for jecs that allows for … |
| [GamingGuy84/Flux](https://github.com/GamingGuy84/Flux) | library | 564 | 0 | MIT | 2026-08-03 | 13 | 1 | 2 of 13 | — |  |  | Flux is a lightweight Luau state layer for Roblox built on top of Replica. It gives you a schema aware, proxy … |
| [froststarinteractive/hermes](https://github.com/froststarinteractive/hermes) | library | 493 | 0 | MIT | 2025-09-18 | 0 | 4 | 1 of 34 | no |  |  | https://hermes.luau.page |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |
| [Sleitnick/Knit](https://github.com/Sleitnick/Knit) | framework | 387 | 74 | MIT | 2024-07-31 | 0 | 36 | 34 of 413 | no | no longer maintained |  | :warning: No Longer Maintained :warning: Knit has been archived and will no longer receive updates. Please rea… |
| [Distracted-Games/Remotes](https://github.com/Distracted-Games/Remotes) | library | 359 | 0 | MIT | 2026-11-07 | 12 | 2 | 0 of 9 | — |  |  | Network The Network library provides a type safe, high level interface for RemoteEvents and RemoteFunctions in… |
| [red-blox/zap](https://github.com/red-blox/zap) | tool | 92 | 124 | MIT | 2026-06-23 | 7 | 25 | 13 of 321 | yes |  |  | Zap Zap is a blazingly fast networking solution for Roblox. Features Zap packs data into buffers with no overh… |

## 16. Rate limits and anti-exploit checks again in every game

16 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [roblox-aurora/rbx-net](https://github.com/roblox-aurora/rbx-net) | library | 2,379 | 0 | MIT | 2025-01-30 | 0 | 12 | 22 of 165 | no |  | 1,375 | RbxNet Advanced multi language networking framework for Roblox. RbxNet is a definition based networking framew… |
| [Hawakiki/netweave-ts](https://github.com/Hawakiki/netweave-ts) | library | 18,167 | 31,843 | MIT | 2026-12-05 | 72 | 1 | 1 of 65 | — |  | 1,163 | English 한국어 netweave ts netweave는 Luau 로 쓴 Roblox 네트워킹 라이브러리다. 채널은 한 번 선언하고, 그 선언에 페이로드, 보내는 빈도, 보낼 수 있는 사람을 적… |
| [@rbxts/encryptednet](https://www.npmjs.com/package/@rbxts/encryptednet) | library |  |  |  | 2023-05-14 (4.0.1) |  |  |  |  |  | 70 | Typings for the EncryptedNet Library. |
| [@rbxts/aegis](https://www.npmjs.com/package/@rbxts/aegis) | library |  |  |  | 2026-04-29 (1.0.1) |  |  |  |  |  | 33 | Encrypted and authenticated networking library |
| [AcurrzDev/rbxts-redblox-ts](https://github.com/AcurrzDev/rbxts-redblox-ts) | library | 105 | 0 | None; package.json says ISC | 2025-02-17 | 0 | 1 | 2 of 9 | — |  | 23 |  |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | library | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  | RbxUtil Module Dependency Description BufferUtil BufferUtil "sleitnick/buffer util@0.3.2" Buffer utilities Com… |
| [4x8Matrix/dev-suite](https://github.com/4x8Matrix/dev-suite) | tool | 10,272 | 0 | MIT | 2025-02-18 | 0 | 4 | 14 of 58 | — |  |  | Dev Suite 👋 Dev Suite is a collection of tools and resources that enables developers to pentest and validate t… |
| [charliekendle/networking](https://github.com/charliekendle/networking) | library | 3,929 | 1,625 | MIT | 2026-07-22 | 10 | 1 | 0 of 10 | yes |  |  | Networking Production grade, type safe networking for Roblox. Channels, middleware, validation, security, and … |
| [1Axen/Secure-Cast](https://github.com/1Axen/Secure-Cast) | library | 1,637 | 109 | MIT | 2024-10-21 | 0 | 7 | 13 of 53 | — | archived |  | ⚠️ Archived ⚠️ SecureCast has been archived and will no longer be maintained. I do not have the time or energy… |
| [quixaq/meteor](https://github.com/quixaq/meteor) | library | 1,273 | 0 | GPL | 2026-04-10 | 23 | 1 | 9 of 23 | — |  |  | meteor Generated by Rojo 7.6.1. Getting Started To build the place from scratch, use: Next, open meteor.rbxlx … |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [movloat/SentinelNet](https://github.com/movloat/SentinelNet) | library | 982 | 0 | MIT | 2026-12-11 | 6 | 1 | 1 of 5 | — |  |  | SentinelNet A lightweight, high performance Network WAF and Gateway for Roblox. SentinelNet sits between Roblo… |
| [NATACHIYENSE/BubbleCAPTCHA](https://github.com/NATACHIYENSE/BubbleCAPTCHA) | library | 503 | 0 | GPL | 2024-06-29 | 0 | 1 | 0 of 16 | — |  |  | BubbleCAPTCHA A framework for a procedurally generated image recognition test on Roblox. Main thread: https://… |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |
| [sap0bombado/create-utils](https://github.com/sap0bombado/create-utils) | library | 387 | 0 | MIT | 2026-08-10 | 26 | 1 | 5 of 26 | no |  |  | create utils Collection of lightweight Luau utility libraries for Roblox. Install Add individual libraries to … |
| [waltuov/bloxguard](https://github.com/waltuov/bloxguard) | tool | 136 | 0 | Apache-2.0 | 2026-10-20 | 6 | 1 | 0 of 6 | yes |  |  | bloxguard Check your Roblox game for backdoors. Free models and old places sometimes hide a backdoor: a script… |

## 38. Many small tables mean collector pauses

9 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [synergence/part-cache](https://github.com/synergence/part-cache) | library | 175 | 0 | None; package.json says Unlicense | 2021-08-12 | 0 | 1 | 1 of 4 | — |  | 188 |  |
| [R-unic/flamework-instance-pooling](https://github.com/R-unic/flamework-instance-pooling) | library | 125 | 0 | None; package.json says ISC | 2024-12-09 | 0 | 1 | 6 of 16 | — |  | 139 | @rbxts/flamework instance pooling Classes to pool Roblox instances, UIPool and PartPool included. Pooled insta… |
| [Velover/allocator-package-rbxts](https://github.com/Velover/allocator-package-rbxts) | library | 247 | 0 | None; package.json says MIT | 2025-12-07 | 0 | 1 | 1 of 23 | — |  | 135 | @rbxts/allocator Roblox TS object pooling system with configurable allocation strategies for efficient object … |
| [KrissStyle/rbxts-object-pool](https://github.com/KrissStyle/rbxts-object-pool) | library | 127 | 0 | MIT | 2023-11-28 | 0 | 2 | 0 of 12 | — |  | 34 | Object Pool Object Pool is a module that uses a set of initialized object kept ready to use, rather than alloc… |
| [@rbxts/instance-cache](https://www.npmjs.com/package/@rbxts/instance-cache) | library |  |  |  | 2024-07-28 (0.1.0-ts.0) |  |  |  |  | deprecated on npm | 24 | Easily cache any instance to improve memory and performance. |
| [thecogumeta/goodpool](https://github.com/thecogumeta/goodpool) | library | 103 | 246 | None; package.json says ISC | 2026-03-22 | 1 | 1 | 0 of 1 | no |  | 23 | GoodPool A simple, flexible, and lightweight object pooling module for Roblox that works with any type of obje… |
| [@rbxts/objectcache](https://www.npmjs.com/package/@rbxts/objectcache) | library |  |  |  | 2026-03-28 (1.0.0) |  |  |  |  |  | 23 | Unofficial roblox-ts port of ObjectCache (high-performance part cache using BulkMoveTo) |
| [sap0bombado/create-utils](https://github.com/sap0bombado/create-utils) | library | 387 | 0 | MIT | 2026-08-10 | 26 | 1 | 5 of 26 | no |  |  | create utils Collection of lightweight Luau utility libraries for Roblox. Install Add individual libraries to … |
| [Pyseph/ObjectCache](https://github.com/Pyseph/ObjectCache) | library | 134 | 0 | MIT | 2025-03-19 | 0 | 5 | 2 of 24 | — |  |  | ObjectCache A robust, blazing fast part cache for Roblox Introduction ObjectCache is a modern implementation o… |

## 11. Remote handlers check what the client sends by hand

38 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | framework | 872 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | — |  | 11,762 | Flamework Flamework is an extensible game framework. It requires typescript and offers many useful features an… |
| [rbxts-flamework/networking](https://github.com/rbxts-flamework/networking) | framework | 894 | 0 | MIT | 2025-09-03 | 0 | 2 | 5 of 68 | — |  | 8,130 |  |
| [roblox-aurora/rbx-net](https://github.com/roblox-aurora/rbx-net) | library | 2,379 | 0 | MIT | 2025-01-30 | 0 | 12 | 22 of 165 | no |  | 1,375 | RbxNet Advanced multi language networking framework for Roblox. RbxNet is a definition based networking framew… |
| [Hawakiki/netweave-ts](https://github.com/Hawakiki/netweave-ts) | library | 18,167 | 31,843 | MIT | 2026-12-05 | 72 | 1 | 1 of 65 | — |  | 1,163 | English 한국어 netweave ts netweave는 Luau 로 쓴 Roblox 네트워킹 라이브러리다. 채널은 한 번 선언하고, 그 선언에 페이로드, 보내는 빈도, 보낼 수 있는 사람을 적… |
| [R-unic/serio](https://github.com/R-unic/serio) | library | 1,873 | 1,628 | None; package.json says ISC | 2026-09-18 | 55 | 2 | 28 of 146 | yes |  | 1,061 | Serio Binary (buffer) serialization library for Roblox built on Flamework. Heavily inspired by @rbxts/flamewor… |
| [R-unic/tether](https://github.com/R-unic/tether) | library | 1,216 | 587 | None; package.json says ISC | 2026-05-12 | 30 | 4 | 30 of 161 | yes |  | 869 | Tether A message based networking solution for Roblox with automatic binary serialization and type validation.… |
| [@rbxts/valibot](https://www.npmjs.com/package/@rbxts/valibot) | library |  |  |  | 2024-10-27 (0.1.0) |  |  |  |  |  | 178 | A Runtime Typechecker for Roblox |
| [Rimuy/netbuilder](https://github.com/Rimuy/netbuilder) | library | 1,802 | 0 | MIT | 2022-06-13 | 0 | 2 | 5 of 68 | — |  | 175 | NetBuilder Abstract and declarative networking library for Roblox. NetBuilder is a Roblox networking library, … |
| [littensy/flamework-gateways-mod](https://github.com/littensy/flamework-gateways-mod) | library | 672 | 89 | None; package.json says ISC | 2021-12-16 | 0 | 2 | 2 of 36 | — |  | 109 | 🌉flamework gateways mod🌉 A Flamework networking mod ✨ Featuring 🌉 Gateways Handle remote events and functions … |
| [wo-der/bytenet-fixed](https://github.com/wo-der/bytenet-fixed) | library | 1,123 | 0 | MIT | 2025-03-05 | 0 | 1 | 1 of 17 | — |  | 92 | ByteNet Simple, buffer based networking. GitHub Documentation ByteNet is an networking library which takes you… |
| [@rbxts/class-validator](https://www.npmjs.com/package/@rbxts/class-validator) | library |  |  |  | 2026-08-22 (1.0.1) |  |  |  |  |  | 91 | In-depth validation library using classes and decorators |
| [tomotdev/roblox-schema](https://github.com/tomotdev/roblox-schema) | library | 839 | 8 | MIT | 2026-11-08 | 7 | 1 | 0 of 7 | — |  | 87 | @rbxts/roblox schema Runtime schema validation for roblox ts, inspired by Zod. 📦 Installation At this moment t… |
| [zyrakia/chain](https://github.com/zyrakia/chain) | library | 84 | 0 | MIT | 2024-06-07 | 0 | 3 | 3 of 10 | — |  | 65 | Chain A super simple chain of command pattern implementation. This is often used in HTTP request validation, w… |
| [@rbxts/table-authenticator](https://www.npmjs.com/package/@rbxts/table-authenticator) | library |  |  |  | 2023-08-21 (1.0.2) |  |  |  |  |  | 57 | Simple type checker for tables. |
| [@rbxts/libopen-ty](https://www.npmjs.com/package/@rbxts/libopen-ty) | library |  |  |  | 2025-03-04 (1.0.1) |  |  |  |  |  | 56 | LibOpen's ty |
| [@rbxts/ty](https://www.npmjs.com/package/@rbxts/ty) | library |  |  |  | 2026-02-09 (1.0.1) |  |  |  |  |  | 36 | Type validation with detailed errors |
| [team-fireworks/tf](https://github.com/team-fireworks/tf) | library | 997 | 0 | MIT | 2025-05-08 | 0 | 1 | 0 of 1 | — |  | 32 | tf Extended version of Studio Elttob's ty Installation Pick your poison: |
| [@rbxts/z](https://www.npmjs.com/package/@rbxts/z) | library |  |  |  | 2024-08-21 (0.0.1) |  |  |  |  |  | 28 | A Runtime Typechecker for Roblox |
| [@rbxts/rotype](https://www.npmjs.com/package/@rbxts/rotype) | library |  |  |  | 2025-08-11 (0.0.5) |  |  |  |  |  | 27 | Advanced runtime type checking library |
| [AstaWasTaken/NetRay-Compile](https://github.com/AstaWasTaken/NetRay-Compile) | tool | 19,520 | 2,789 | MIT | 2026-12-09 | 37 | 2 | 2 of 35 | yes |  |  | NetRay Compiler v0.2.1 [BETA] Compile IDL schemas into typed Roblox Luau networking modules through the Studio… |
| [Axp3cter/Lync](https://github.com/Axp3cter/Lync) | library | 13,060 | 21,507 | MIT | 2026-10-01 | 684 | 3 | 1 of 683 | yes |  |  | Lync Typed buffer networking for Roblox: packets, queries, and replicated sets. Declare your schema once, in a… |
| [1axen/blink](https://github.com/1axen/blink) | tool | 6,441 | 1,790 | MIT | 2026-09-19 | 13 | 18 | 94 of 470 | yes |  |  | An IDL compiler written in Luau for ROBLOX buffer networking Performance Blink aims to generate the most perfo… |
| [coconut-crew/lux](https://github.com/coconut-crew/lux) | library | 4,064 | 0 | MIT | 2026-11-02 | 4 | 1 | 0 of 4 | yes |  |  | Lux Lux is a work in progress runtime agnostic ser/des, networking, and code generation tool for Luau. Feature… |
| [charliekendle/networking](https://github.com/charliekendle/networking) | library | 3,929 | 1,625 | MIT | 2026-07-22 | 10 | 1 | 0 of 10 | yes |  |  | Networking Production grade, type safe networking for Roblox. Channels, middleware, validation, security, and … |
| [encodedlux/pact](https://github.com/encodedlux/pact) | library | 3,008 | 379 | MIT | 2026-11-25 | 13 | 1 | 5 of 13 | no |  |  | Pact Pact is a modern & declarative buffer networking library for Roblox, offering a high performance, strictl… |
| [Elitriare/ByteNet-Max](https://github.com/Elitriare/ByteNet-Max) | library | 1,862 | 0 | MIT | 2026-06-18 | 16 | 11 | 12 of 68 | no |  |  | ByteNet Max Typed, buffer based networking for Roblox—with packets for events and queries for request/response… |
| [wobotomite/sendbufs](https://github.com/wobotomite/sendbufs) | library | 1,547 | 0 | MIT | 2026-09-23 | 46 | 2 | 7 of 45 | — |  |  | Intro: sendbufs is a networking library with buffer compression and type validation via schemas. Getting Start… |
| [TheRealKr3ative/Schema](https://github.com/TheRealKr3ative/Schema) | library | 1,379 | 0 | MIT | 2026-05-23 | 130 | 1 | 1 of 129 | — |  |  | Schema Roblox Networking Library A type safe networking library for Roblox. Clean API for defining channels, v… |
| [wthrblx/boba](https://github.com/wthrblx/boba) | library | 1,364 | 0 | zlib | 2025-12-22 | 17 | 1 | 3 of 17 | — |  |  | Boba is a general purpose runtime typechecking library for Luau. Zero gt.build or :: any with proper Luau type… |
| [red-blox/Util](https://github.com/red-blox/Util) | library | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  | Util This repository contains a collection of smaller utility modules I use in my games and libraries. These a… |
| [osyrisrblx/t](https://github.com/osyrisrblx/t) | library | 1,150 | 543 | MIT | 2025-03-11 | 0 | 19 | 31 of 249 | yes |  |  | t A Runtime Type Checker for Roblox &nbsp; t is a module which allows you to create type definitions to check … |
| [movloat/SentinelNet](https://github.com/movloat/SentinelNet) | library | 982 | 0 | MIT | 2026-12-11 | 6 | 1 | 1 of 5 | — |  |  | SentinelNet A lightweight, high performance Network WAF and Gateway for Roblox. SentinelNet sits between Roblo… |
| [metamethods/typed](https://github.com/metamethods/typed) | library | 861 | 0 | MIT | 2026-11-17 | 156 | 3 | 21 of 154 | yes |  |  | [!CAUTION] library is still under development; use at your own risk typed luau runtime type validation library… |
| [ffrostfall/ByteNet](https://github.com/ffrostfall/ByteNet) | library | 785 | 0 | MIT | 2025-08-01 | 0 | 9 | 15 of 76 | — |  |  | ByteNet Simple, buffer based networking. GitHub Documentation ByteNet is an networking library which takes you… |
| [metatablesnow/Issa](https://github.com/metatablesnow/Issa) | library | 512 | 0 | MIT | 2026-04-13 | 21 | 1 | 2 of 21 | — |  |  | A runtime type validator with pretty errors and real types Github · Wally Page · Pesde Page [!IMPORTANT] Issa … |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | library | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  | Praxis A collection of libraries and utilities made by iGottic (Mia Gobble), compiled into one mega library. E… |
| [MiaGobble/Typer](https://github.com/MiaGobble/Typer) | library | 127 | 0 | MIT | 2026-01-18 | 13 | 2 | 0 of 12 | — |  |  | Typer Strict typechecking in runtime for Roblox. What is Typer for? Typer is best suited for anything that nee… |
| [red-blox/zap](https://github.com/red-blox/zap) | tool | 92 | 124 | MIT | 2026-06-23 | 7 | 25 | 13 of 321 | yes |  |  | Zap Zap is a blazingly fast networking solution for Roblox. Features Zap packs data into buffers with no overh… |

## 22. Changing a save's shape breaks old saves

17 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [sasial-dev/lapis](https://github.com/sasial-dev/lapis) | library | 428 | 843 | MIT | 2025-02-07 | 0 | 9 | 4 of 179 | — |  | 3,698 | Lapis A Roblox DataStore abstraction that offers: Session Locking Documents can only be accessed from one serv… |
| [qvyra/geode](https://github.com/qvyra/geode) | library | 16,531 | 17,859 | MIT | 2026-11-25 | 302 | 2 | 36 of 302 | yes |  | 1,068 | Portfolio page · Benchmarks · Docs · Loupe, the Studio plugin A data framework for Roblox. Geode puts DataStor… |
| [6ixfalls/rbxts-lyra](https://github.com/6ixfalls/rbxts-lyra) | library | 3,817 | 5,694 | MIT | 2026-05-11 | 9 | 10 | 108 of 563 | no | not maintained | 894 | Lyra Safe and simple player data management for Roblox Documentation » The @rbxts/lyra module is not maintaine… |
| [AhdLibya/suphi-datastore](https://github.com/AhdLibya/suphi-datastore) | library | 1,108 | 0 | ISC | 2023-06-24 | 0 | 1 | 2 of 4 | — |  | 72 | SuphisDataStoreModule Before I start, this is not mine but Suphi 3388 module, I got permission to put this up … |
| [christopher-buss/document-service](https://github.com/christopher-buss/document-service) | library | 1,752 | 2,347 | MIT | 2025-03-02 | 0 | 9 | 8 of 362 | no |  | 49 | DocumentService A powerful, schematised Roblox datastore library DocumentService is a strictly typed Luau libr… |
| [wireofparadise/spaceship](https://github.com/wireofparadise/spaceship) | library | 178 | 0 | MIT | 2026-05-09 | 60 | 1 | 5 of 55 | no |  | 39 | spaceship A type safe data store system for Roblox that simplifies loading, saving, and migrating data through… |
| [@rbxts/default](https://www.npmjs.com/package/@rbxts/default) | library |  |  |  | 2026-02-18 (1.0.0) |  |  |  |  |  | 23 | Generate boilerplate default values from just a type |
| [XoifaiI/Ledger](https://github.com/XoifaiI/Ledger) | library | 41,351 | 112 | MIT | 2026-11-10 | 155 | 1 | 14 of 150 | — |  |  | Ledger What is this? A datastore library for Roblox with no session locks. You never write state. You write do… |
| [XopoIII/KeepBlox](https://github.com/XopoIII/KeepBlox) | library | 8,497 | 21,899 | MIT | 2026-12-14 | 209 | 3 | 6 of 143 | yes |  |  | KeepBlox Player data for Roblox that loses nothing, fails loudly, and never stalls a frame with its own work. … |
| [PepeElToro41/dataforge](https://github.com/PepeElToro41/dataforge) | library | 2,968 | 4,853 | MIT | 2026-10-25 | 20 | 3 | 4 of 19 | no |  |  | DataForge |
| [alicesaidhi/skilift](https://github.com/alicesaidhi/skilift) | library | 2,944 | 1,087 | MIT | 2026-03-02 | 3 | 5 | 21 of 118 | yes | no longer maintained |  | [!CAUTION] Skilift is no longer maintained, and further usage of skilift is no longer recommended. Skilift for… |
| [MadStudioRoblox/ProfileService](https://github.com/MadStudioRoblox/ProfileService) | library | 2,351 | 0 | Apache-2.0 | 2024-10-13 | 0 | 3 | 12 of 144 | no | no longer supported |  | Madwork ProfileService FOR NEW PROJECTS USE ProfileStore (Click here) (This project is no longer supported it'… |
| [anthony0br/DocumentService](https://github.com/anthony0br/DocumentService) | library | 2,004 | 2,259 | MIT | 2026-09-07 | 23 | 13 | 79 of 374 | no |  |  | DocumentService A powerful, schematised Roblox datastore library DocumentService is a strictly typed Luau libr… |
| [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | library | 1,899 | 0 | Apache-2.0 | 2025-07-31 | 0 | 4 | 1 of 29 | no |  |  | MAD STUDIO ProfileStore ProfileStore is a Roblox DataStore wrapper that streamlines auto saving, session locki… |
| [paradoxum-games/lyra](https://github.com/paradoxum-games/lyra) | library | 1,506 | 0 | MIT | 2026-03-25 | 5 | 8 | 0 of 541 | no |  |  | Lyra Safe and simple player data management for Roblox Documentation » Lyra makes it easy to safely and robust… |
| [nezuo/lapis](https://github.com/nezuo/lapis) | library | 1,057 | 1,510 | MIT | 2026-12-11 | 6 | 6 | 11 of 157 | — |  |  | Warning I no longer use or maintain Lapis. Lapis A Roblox DataStore abstraction that offers: Session Locking D… |
| [Layfate/Strata](https://github.com/Layfate/Strata) | library | 1,029 | 511 | MIT | 2026-11-29 | 2 | 1 | 0 of 2 | yes |  |  | Strata Typed, versioned schemas for Roblox player data. Declare the shape of your data once . From that one de… |

## 23. Vector3, CFrame and Instances can't be saved

8 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [AhdLibya/suphi-datastore](https://github.com/AhdLibya/suphi-datastore) | library | 1,108 | 0 | ISC | 2023-06-24 | 0 | 1 | 2 of 4 | — |  | 72 | SuphisDataStoreModule Before I start, this is not mine but Suphi 3388 module, I got permission to put this up … |
| [OphidieDev/MInstance](https://github.com/OphidieDev/MInstance) | library | 4,756 | 0 | MIT | 2026-03-22 | 23 | 3 | 6 of 48 | — |  | 43 | MInstance A very fast Instance serializer for Roblox that can serialize 40,000 Instances and compress it into … |
| [DarkGamerRoblox/Pancakes](https://github.com/DarkGamerRoblox/Pancakes) | library | 8,957 | 0 | MIT | 2026-09-28 | 15 | 2 | 0 of 15 | — |  |  | Pancakes High performance binary serialization for Roblox Luau. Pancakes serializes supported Luau values and … |
| [hugodzibetti/lattice](https://github.com/hugodzibetti/lattice) | library | 5,189 | 4,770 | None; pesde.toml says MIT | 2026-07-10 | 135 | 2 | 15 of 102 | — |  |  | Lattice Blazing fast, size efficient, backward compatible serializer for Roblox Instance property values to a … |
| [Data-Oriented-House/Squash](https://github.com/Data-Oriented-House/Squash) | library | 2,393 | 758 | MIT | 2026-01-03 | 3 | 11 | 24 of 320 | — |  |  | About A simple but comprehensive SerDes (Serialization Deserialization) library for Roblox, aimed at minimizin… |
| [anthony0br/DocumentService](https://github.com/anthony0br/DocumentService) | library | 2,004 | 2,259 | MIT | 2026-09-07 | 23 | 13 | 79 of 374 | no |  |  | DocumentService A powerful, schematised Roblox datastore library DocumentService is a strictly typed Luau libr… |
| [cipharius/msgpack-luau](https://github.com/cipharius/msgpack-luau) | library | 702 | 506 | MIT | 2025-07-17 | 0 | 4 | 8 of 75 | — |  |  | [latest release]: https://github.com/cipharius/msgpack luau/releases/latest [shield wally release]: https://im… |
| [regginator/LuaEncode](https://github.com/regginator/LuaEncode) | library | 632 | 345 | MIT | 2026-03-10 | 2 | 7 | 32 of 186 | — |  |  | [latest release]: https://github.com/chadhyatt/LuaEncode/releases/latest [license]: https://github.com/chadhya… |

## 15. Shared code is duplicated

1 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [LDGerrits/rogen](https://github.com/LDGerrits/rogen) | tool | 54,478 | 93,385 | MIT | 2026-12-14 | 3,095 | 4 | 275 of 2451 | yes |  |  | Rogen A Rojo superset that keeps each feature's server and client code in one folder. Rogen generates the Rojo… |

## Languages that compile to Luau

4 projects.

| Project | Kind | Lines | Tests | License | Last | Year | Authors | Fixes | CI | Notice | npm | What it says it is |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [roblox-ts/roblox-ts](https://github.com/roblox-ts/roblox-ts) | tool | 15,861 | 19,170 | MIT | 2026-10-01 | 93 | 47 | 376 of 2530 | yes |  | 28,476 | roblox ts A TypeScript to Luau Compiler for Roblox &nbsp; Introduction roblox ts is an attempt to bridge the a… |
| [alloy-luau/alloy](https://github.com/alloy-luau/alloy) | tool | 6,639 | 5,220 | MIT | 2026-12-11 | 977 | 4 | 62 of 962 | yes |  |  | Alloy A strict superset of Luau that compiles to plain Luau, line for line. Every Luau file is already an Allo… |
| [rbx-loom/loom](https://github.com/rbx-loom/loom) | tool | 522 | 5,127 | Apache-2.0 | 2026-11-09 | 1,338 | 10 | 88 of 1220 | yes |  |  | Loom A domain specific language for Roblox that transpiles to Luau. ⚠️ This project is a work in progress. Not… |
| [athar-adv/lucy-lang](https://github.com/athar-adv/lucy-lang) | tool | 0 | 0 | None | 2026-05-29 | 1 | 1 | 0 of 1 | — |  |  |  |

## No project answers

Pains 9, 25, 37: no project in the collection is for any of them.
