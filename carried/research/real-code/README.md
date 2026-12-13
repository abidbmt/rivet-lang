# Real code to port

Rivet is tested only on its own stage games. This list names real open-source Roblox projects, games and more, to port pieces of, so that where the language hurts shows on code other people wrote. Read 2026-12-13. Asked by the owner on 2026-12-13 (idea 21, in the project chat): "with #21 we need to watch out which games we pick because if we only pick old games for example or too small games or too non advanced games and etc. we wouldnt test broadly enough. I think a good idea would be to scan the Roblox OSS Community discord and package managers (wally/pesde/ember) for new/modern/established and more projects (not just games)".

Nothing here is a decision about Rivet (rule 2). A port is evidence: what a piece of real Luau asks of the language, and how the Rivet compares in lines, checks and speed.

## Where the projects came from

| Source | What was read | Count |
|---|---|---|
| Wally | Its whole index, cloned from [UpliftGames/wally-index](https://github.com/UpliftGames/wally-index); the newest version of each package, its license and its dependencies | 6,378 packages |
| pesde | Its registry's search, every page (`registry.pesde.dev/v1/search`) | 642 packages, 342 published in 2026 |
| Ember | Its registry's search (`api.emberpm.dev/v1/search`), with downloads | 36 packages, 2,590 downloads in all |
| Forest, Crater, lpm | Three more registries Ember reads. Forest's announcement says it mirrors Wally's packages ([devforum t/4766024](https://devforum.roblox.com/t/forest-package-manager-the-modern-package-platform-for-roblox/4766024)); none has a public search this scan could read | Not counted |
| Games | The registries hold few games, so open-source games were searched on the web and in a list of example games another project keeps ([AntB08/Roblox](https://github.com/AntB08/Roblox), `scripts/fetch_sources.sh`) | 15 games and templates cloned |
| Roblox OSS Community Discord | Read in the owner's signed-in browser on 2026-12-13: every post of its `projects` forum, and the newest messages of `showcase` (from 2026-10-19, mostly videos) and `open-source` (from 2026-11-27, mostly talk) | 830 forum posts, read twice (below); 597 of them link 538 repositories, and every one that could be cloned was counted |

From these, 96 repositories were cloned and counted (61 from the registries and the web, 35 from the Discord): their license, first and last commit, authors, lines, tests, and which files use strict types, native code, buffers, remotes, DataStores, a step, parallel Luau, metatables and generics. Every count is in [scanned.md](scanned.md), with the 40 packages most depended on in Wally. The scripts are in [scan/](scan/): `collect.py` reads the three registries, `rank.py` counts who depends on what, `analyze.py` counts a folder of clones.

**The Discord, read a second time.** The first reading keyed each forum post by the first line of its card, which for a tagged post is the tag ("Luau", "DataStore"), so posts with the same tag hid each other: it saw 575 of the 830 posts and missed Blink's post, Zap, Alloy, Lyra, Chrono and Rogen among others. The owner noticed. The second reading took each post's title, saw all 830, and took every repository they link: 538, of which 50 were already counted, 458 more were cloned and counted, and 30 could not be cloned (deleted, renamed or private). Their counts, with each repository's license and main language, are in [scanned-discord.md](scanned-discord.md); `scan/analyze.py` now also counts lines in other languages, and `scan/discord-table.py` writes that table.

## The picks: 34 projects, one piece each

Picked to spread over five sides at once: **kind** (game, game feature, framework, library, tool), **age** (established and still worked on; older but still widely used; new in 2025 or 2026), **size** (a few hundred lines to a 218,000-line monorepo), **how advanced** (from plain game scripts to native-code buffer work and rollback netcode) and **the area of the language it presses on** ([../../sketch/areas.md](../../sketch/areas.md)). Each piece is a few hundred to about 1,500 lines, the size of a stage's game.

"Established" means a commit in 2025 or 2026 and either two years of history or wide use; "older" means its last commit is before 2025; "new" means its first commit is in 2025 or 2026. Lines are the whole repository's, from [scanned.md](scanned.md).

### Games and game features

| Project | License | Age | Lines | What it is | Piece to port | Why it is here | Areas |
|---|---|---|---|---|---|---|---|
| [Vesteria](https://github.com/berezaa/vesteria) | Apache-2.0 | Older (2020) | 61,008 | A fantasy MMORPG that ran on Roblox, released by its studio after it closed | `src/ServerScriptService/contents/manager_damage.lua`, how a hit becomes damage | The largest real game found with a license that allows a port; damage is what stage 2's round does, written by a studio | 16, 19, 22 |
| [Miner's Haven](https://github.com/berezaa/minershaven) | Apache-2.0 | Older (2019) | 21,611 | A tycoon game | `src/ReplicatedStorage/PlacementModule.lua`, placing items on a grid | The tycoon is one of Roblox's most common genres; placement is grid math and saved layouts | 3, 8, 20 |
| [Zombie Strike](https://github.com/Kampfkarren/zombie-strike) | MPL-2.0 | Older (2020) | 37,121, and 6,223 of TypeScript | A co-op shooter with Rodux and Roact | `src/mission/ServerScriptService/Zombies/Zombie.lua`, an enemy's brain | Enemies that chase and attack on a step, beside stage 1's wave; a ported file stays MPL-2.0 | 22, 19, 21 |
| [Traitor!](https://github.com/Skekdog/Traitor) | MPL-2.0 | Established (2024 to 2026) | 39,308 | A full round-based game of hidden roles, after the party game Trouble in Terrorist Town, with six game modes; live on Roblox, opened by its one author in 2026, 4,038 commits; from the Discord | `Source/Server/RoundHandler.luau`, how a round starts, hands out roles and ends, with the victory check in `Source/Shared/GameDefinition/Gamemodes/Traitor.luau` | The largest modern game found with a license: players, rounds, roles, items and saved data in one codebase still worked on; a ported file stays MPL-2.0 | 16, 19, 20, 22 |
| [Simple Roblox Game](https://github.com/thegamerbay/simple-roblox-game) | MIT | New (2026) | 1,125 | A small live game built as a clean starting point, with unit tests and CI | Its server: `CoinManager.lua`, `GameLogic.lua`, `GlobalLeaderboard.server.lua` | A small, modern game written the way a careful scripter writes one today | 16, 19, 20, 23 |
| [Welcome To Hell, proof of concept](https://github.com/welcomestohell/wth-poc) | zlib | New (2025) | 8,089, and 3,644 of TypeScript | The engine of a tower game made by Team Fireworks, kept open as an archive after they moved on; from the Discord. It now also lives at [wthrblx/archive](https://github.com/wthrblx/archive), the same commit `58ad4779` | `kit/std/activation.luau`, how a tower's parts switch on, and `src/game/server/net.luau`, the Luau Blink writes for it; ported 2026-12-13, [tests/ports/wth-activation/](../../tests/ports/wth-activation/README.md) | The one modern licensed game found, strict types in most files; its networking file is Luau a compiler wrote, a second kind of bar beside hand-written Luau | 16, 19, 22 |
| [Chickynoid](https://github.com/easy-games/chickynoid) | MIT | Older (2024) | 8,098 | A server-authoritative character with client prediction and rollback | `Shared/Simulation/Simulation.lua` with its math helpers, one movement step | The most advanced game networking found: the same step runs on client and server, and the client replays it when they disagree | 19, 22, 3 |
| [Chrono](https://github.com/Parihsz/Chrono) | MIT | New (2025 to 2026) | 7,938 | Drop-in replication of where characters and parts are, sent faster than Roblox's own and smoothed between snapshots, 14 authors; from the Discord | `src/Shared/Snapshots.luau` with `InterpolationMath.luau` and `ClockUnwrap.luau`, keeping snapshots and finding a position between two of them | What every fast multiplayer game fights: time, clocks and in-between positions on every frame, in buffers and native code; it already uses Luau's new `const` | 19, 22, 3 |
| [Central](https://github.com/vbaumel1337/central) | MIT | New (2026) | 11,392 | Hit detection on the server that rewinds each player's hitboxes to the moment that player saw, behind one bounding-box tree; from the Discord | `HistoricalHitboxes.luau`'s `UpdateFrame` and `queryCast`, with the tree's query in `lib/bolt/aabb_tree.luau` | Fair hits against cheating clients, and the heaviest geometry found: boxes, sweeps and a tree walked many times a frame, strict in 33 of 38 files | 22, 3, 8 |
| [Nexus VR Character Model](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model) | MIT | Established (2020 to 2025) | 4,686 | Full-body VR characters | `src/Character/FootPlanter.luau`, where feet land each frame | CFrame and vector math every frame, all of it strict types | 3, 17 |
| [character-animate](https://github.com/EgoMoose/character-animate) | MIT | Older (2024) | 1,440 | A replacement for the Animate script Roblox puts in every character | `src/AnimateR15.lua` | The plainest everyday game code: events, states, animation tracks | 16, 17 |
| [SmartBone 2](https://github.com/CelnakRBLX/SmartBone-2) | MIT | Established (2023 to 2026) | 23,260, with a copy of Iris and a build copy inside | Bones that swing and collide, for hair, tails and cloth, run on parallel Luau; from the Discord | `src/Components/Bone.luau` and the solver it calls | Physics on a step across actors: the only pick that leans on parallel Luau | 22, 14, 3 |
| [Canopy](https://github.com/iDemandSky/Canopy) | MIT | New (December 2026) | 7,849 | A hierarchical state machine for game logic: nested and timed states | `src/Machine/Core.luau` | Brand new, and 82 of its 95 commits name an AI co-author: the sheet's speed target names AI-written Luau as one of its bars | 10, 6 |

### Frameworks and how a game is put together

| Project | License | Age | Lines | What it is | Piece to port | Why it is here | Areas |
|---|---|---|---|---|---|---|---|
| [Knit](https://github.com/Sleitnick/Knit) | MIT | Older (2024) | 794 | Services on the server and controllers on the client, joined by remotes | The whole of it: `KnitServer.luau` and `KnitClient.luau` | 50 Wally packages depend on it; a common way games were laid out | 13, 16, 19 |
| [Nevermore](https://github.com/Quenty/NevermoreEngine) | MIT | Established (2014 to 2026) | 218,244 | A monorepo of hundreds of packages, 69 authors, 1,406 strict files | One package with what it needs, a service and its binder | The one large codebase found: stage 4's question of many files, modules and compile time | 13, 15, stage 4 |
| [jecs](https://github.com/Ukendio/jecs) | MIT | Established (2024 to 2026) | 36,324 | An ECS for Luau built for speed, with archetype tables, 55 authors | The archetype table and query walk in `src/jecs.luau`; ported 2026-12-13, [tests/ports/jecs/](../../tests/ports/jecs/README.md) | Thousands of entities on a step, limit 3's own case, in the form careful Luau takes today | 22, 8, 7 |

### Libraries

| Project | License | Age | Lines | What it is | Piece to port | Why it is here | Areas |
|---|---|---|---|---|---|---|---|
| [Signal and Trove](https://github.com/Sleitnick/RbxUtil) | MIT | Established (2021 to 2026) | 22,367 for the whole set | Events and cleanup | `modules/signal` and `modules/trove` | The two most depended-on packages on Wally, by 413 and 180 packages | 6, 15, 12 |
| [Promise](https://github.com/evaera/roblox-lua-promise) | MIT | Older (2023) | 2,883 | Promises with cancelling | `Promise.new`, `andThen` and cancelling in `lib/init.lua` | 393 packages depend on it; the common answer to waiting today | 14, 9 |
| [t](https://github.com/osyrisrblx/t) | MIT | Established (2018 to 2025) | 2,397 | Checks a value's type while the game runs | `t.interface`, `t.strictInterface` and the primitives in `lib/init.lua` | What games write by hand at a remote's door, which Rivet's types would do | 18, 19, 10 |
| [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | Apache-2.0 | Established (2024 to 2025) | 2,029 | Player data with session locks | The session lock and the auto-save loop in `ProfileStore.luau` | The standard way games save today; retries, `pcall` and timing | 20, 9, 14 |
| [Lyra](https://github.com/paradoxum-games/lyra) | MIT | Established (2024 to 2026) | 11,076, of it 5,714 tests | Player data with sessions, migrations and transactions across several players' data at once, 8 authors; from the Discord | `src/Transactions.luau` with `Store:tx` in `src/Store.luau` and `src/JsonPatch.luau` | A trade between two players must save both or neither: the newest answer to saving, and the hardest failure to get right | 20, 9, 14 |
| [Fusion](https://github.com/dphfox/Fusion) | MIT | Established (2021 to 2026) | 9,604 | Reactive interfaces, 54 authors | The state graph (`State/`) and `Animation/Spring.luau` | The interface library most depended on in Wally (126 packages); generic types and cleanup | 21, 7, 15 |
| [Vide](https://github.com/centau/vide) | MIT | Established (2023 to 2026) | 5,390 | Reactive interfaces, written as functions | `src/graph.luau` and `src/create.luau` | Beside Fusion, the newer functional style many modern games use | 21, 6 |
| [Iris](https://github.com/SirMallard/Iris) | MIT | Established (2022 to 2026) | 11,772 | Immediate-mode interfaces, after Dear ImGui | The frame cycle in `lib/Internal.lua` with one widget | A third way to write interfaces, redrawn every frame | 21, 6 |
| [Cmdr](https://github.com/evaera/Cmdr) | MIT | Established (2018 to 2026) | 5,775 | Typed admin commands, 58 authors | `Shared/Argument.luau` and `Shared/Command.luau`, parsing and checking | Text parsing and a type registry, sent between client and server | 16, 19, 10 |
| [ByteNet](https://github.com/ffrostfall/ByteNet) | MIT | Established (2023 to 2025) | 795 | Packets written into buffers | The whole of it | Buffer networking with native code, the way fast games send today | 19, 3 |
| [rbx-cryptography](https://github.com/daily3014/rbx-cryptography) | MIT | New (2025 to 2026) | 86,226, of it 69,016 tests | Hashes and ciphers, tuned for speed | SHA-256 in `src/Hashing/SHA2` | Whole-number and bit arithmetic in hot loops, native code: Rivet's `int` against careful Luau | 3, 8 |
| [QuickZone](https://github.com/LDGerrits/QuickZone) | MIT | New (2026) | 20,410, of it 13,135 tests | Zones that know who is inside, built to run a million at 60 frames a second, 6 authors; from the Discord | The zone query in `src/Core/` with `src/API/Zone.luau` | Spatial queries on every frame, one of the commonest hot loops in games | 22, 8, 3 |
| [GameAnalytics SDK](https://github.com/GameAnalytics/GA-SDK-ROBLOX) | MIT | Established (2018 to 2026) | 4,400 | A company's analytics kit for Roblox games, 30 authors; named in the Discord's `open-source` channel | The event queue in `GameAnalytics/Events.lua` with `Validation.lua` | Production code a business ships into many games: queues, retries, checking what a game hands it | 16, 9, 20 |
| [decimal](https://github.com/omarcoaraujo/decimal) | MIT | New (October 2026) | 390 | Exact money in whole cents | The whole of it; ported 2026-12-13, [tests/ports/decimal/](../../tests/ports/decimal/README.md) | Small, and nothing but whole numbers that must not round | 3 |

### Tools

| Project | License | Age | Lines | What it is | Piece to port | Why it is here | Areas |
|---|---|---|---|---|---|---|---|
| [Blink](https://github.com/1axen/blink) | MIT | Established (2023 to 2026) | 8,205 | A compiler, written in Luau, from a schema to networking code | The lexer and parser in `src/Parser.luau` | A compiler is not a game: strings, trees and matching on kinds | 10, 8, 19 |
| [Fiu](https://github.com/rce-incorporated/Fiu) | MIT | Established (2022 to 2026) | 9,608 | Luau's bytecode run by a Luau program, 16 authors; from the Discord | The decode and dispatch loop in `Source.lua` | An interpreter's loop: a branch on every opcode, whole numbers taken apart bit by bit, the hottest code a program has | 10, 3, 8 |
| [Alloy](https://github.com/alloy-luau/alloy) | MIT | New (2026) | 241,441 of Rust; 61,539 of Luau and Alloy, mostly tests | A language for Roblox that compiles to Luau, written in Rust: Rivet's second point of comparison ([../alloy.md](../alloy.md)); from the Discord | Two of its test programs, `crates/alloy/tests/cases/05_enums_match.aly` and `a1_semantics.aly`, written in Rivet, with the Luau each compiler writes side by side; and its typed remotes, `crates/alloy/std/alloy/std/remote.luau` | The same program in the nearest other language, and the Luau both write: where Rivet reads worse, checks less or runs slower shows line by line | 5, 10, 19 |
| [TestEZ](https://github.com/Roblox/testez) | Apache-2.0 | Older (2023) | 2,771 | Roblox's test framework | `TestPlan.lua` and `Expectation.lua` | 66 packages depend on it; testing is its own area | 23, 9 |

### How the picks spread

- **Kind:** 6 games, 7 game features, 3 frameworks, 14 libraries, 4 tools (one of them a language).
- **Age:** 17 established and still worked on, 8 older but still in wide use, 9 new in 2025 or 2026.
- **Size of the whole project:** 5 under 2,000 lines, 15 from 2,000 to 10,000, 14 above 10,000.
- **Advanced:** native code in files of 12 (jecs, ByteNet, rbx-cryptography, Chickynoid, RbxUtil, Nevermore, Welcome To Hell, QuickZone, SmartBone 2, Traitor, Chrono, Central), buffers in 13, parallel Luau in 2 (SmartBone 2, jecs), rollback netcode in 1, lag compensation in 2 (Chrono, Central), transactions across players in 1 (Lyra), an interpreter's loop in 1, Luau written by a compiler in 2 (Welcome To Hell, Alloy), strict types in most files of 7 (rbx-cryptography, Fusion, Nexus VR, Nevermore, Welcome To Hell, QuickZone, Central).
- **Areas pressed on:** every area from 6 to 23 by at least one pick, except 11 (sharing's cases); areas 3 to 5 by every port; 24 (tooling) by none directly.

## What the scan showed

- **Modern open-source games mostly carry no license.** Anomaly Grove (41,479 lines, all strict, live on Roblox), BrickBlast (21,903), Bonk Blocks (11,686), Astral Hatchery, Crossroads in Rojo and Treasure Island have no license file or license section, and the Discord's Tower Kit says "All rights reserved", so they cannot be ported; without a license, nothing may be copied or changed. The licensed games are mostly older: Vesteria (2020), Miner's Haven (2019), Zombie Strike (2020). The Discord gave the one modern licensed game, Welcome To Hell's proof of concept (2025, zlib).
- **The Discord's forum is mostly tools and libraries.** Of its 830 posts, the large share are editors, sync tools, package managers, networking, data and interface libraries, and questions; games are few, and most game posts share a video, not code. Of the 458 repositories counted in the second reading, 349 are mostly Luau and 109 mostly another language (51 Rust, 24 TypeScript, 11 C++, 7 JavaScript, 5 Go and others); 312 are MIT, 29 Apache-2.0, 23 MPL-2.0, 4 zlib, 23 GPL and 60 have no license file.
- **Three licensed games came from the second reading**: Traitor! (2024 to 2026, MPL-2.0, picked), Imperium (a board game by the same author, MPL-2.0, in reserve) and Price Point (GPL-3.0, set aside).
- **About 41% of Wally's packages name no license** (2,589 of 6,378); 4,003 name MIT.
- **AI-written Luau is now common in new projects.** Of the 61 cloned, 10 have commits that name an AI co-author, or an `AGENTS.md` or `CLAUDE.md`; in KeepBlox it is 115 commits, in BrickBlast 44, in Canopy 82 of 95. One pick, Canopy, stands for it.
- **Most of the newest packages are days or weeks old with one author** (Rewind, Strata and SentinelNet were each one or two commits on the day they were read). They are kept in reserve, not picked, until they have a history.

## In reserve

Each has a license that allows a port. A port thread may take one in place of a pick that turns out to need an area not built.

| Project | License | Why it waits |
|---|---|---|
| [Matter](https://github.com/matter-ecs/matter) | MIT | An older ECS with hooks; jecs covers the case |
| [Charm](https://github.com/littensy/charm) | MIT | Atom state; Fusion and Vide cover state |
| [Janitor](https://github.com/howmanysmall/Janitor) | MIT | Cleanup, as Trove |
| [Squash](https://github.com/Data-Oriented-House/Squash), [Pack](https://github.com/isoopod/Pack), [VoidSentryUltimate](https://github.com/Elentium/VoidSentryUltimate), [msgpack-luau](https://github.com/cipharius/msgpack-luau) | MIT, MIT, Apache-2.0, MIT | Serializing into buffers, as ByteNet |
| [Warp](https://github.com/imezx/Warp), [replecs](https://github.com/PepeElToro41/replecs), [Rewind](https://github.com/Layfate/Rewind), [SentinelNet](https://github.com/movloat/SentinelNet) | MIT | Networking; replecs replicates jecs, Rewind (one commit) does lag compensation |
| [react-lua](https://github.com/jsdotlua/react-lua), [jest-lua](https://github.com/jsdotlua/jest-lua) | MIT | JavaScript translated line by line: large, but written in JavaScript's habits |
| [Highlighter](https://github.com/boatbomber/Highlighter), [mrow](https://github.com/elainable/mrow) | MIT | Lexing and parser combinators, as Blink |
| [HashLib](https://github.com/boatbomber/HashLib), [linalu](https://github.com/0a-r4/linalu) | MIT | Hashing as rbx-cryptography; linalu is a native linear algebra library two days old |
| [MockDataStoreService](https://github.com/buildthomas/MockDataStoreService), [KeepBlox](https://github.com/XopoIII/KeepBlox), [Strata](https://github.com/Layfate/Strata) | Apache-2.0, MIT, MIT | Saving, as ProfileStore; KeepBlox is mostly AI-written |
| [TopbarPlus](https://github.com/1ForeverHD/TopbarPlus) | MPL-2.0 | An interface widget many games use |
| [jabby](https://github.com/alicesaidhi/jabby) | MIT | A debugger for jecs, with Vide and parallel Luau |
| [chief](https://github.com/ryancundiff/chief) | MIT | A strictly typed framework, Ember's most downloaded package (680) |
| [luau_scheduler](https://github.com/ewd3v/luau_scheduler), [scrim](https://github.com/omarcoaraujo/scrim) | MIT | A dependency-sorted scheduler; tests driven by bots |
| [discord-luau](https://github.com/DiscordLuau/discord-luau) | MIT | Large (90,325 lines), but runs on Lune, not in a Roblox game |
| [Super Nostalgia Zone](https://github.com/MaximumADHD/Super-Nostalgia-Zone), [Desert Bus 2077](https://github.com/rojo-rbx/desert-bus-2077), [a Rojo template](https://github.com/atdasu/rojo), [a boilerplate](https://github.com/frrazer/roblox-game-boilerplate) | MPL-2.0, MIT, MIT, Unlicense | Games and templates; the picks cover their kinds |
| From the Discord: [Luau Gameboy emulator](https://github.com/MaximumADHD/Roblox-Luau-GB), [planck](https://github.com/YetAnotherClown/planck), [ECR](https://github.com/centau/ecr), [Lapis](https://github.com/nezuo/lapis), [Scribe](https://github.com/ericplane/Scribe), [DataForge](https://github.com/PepeElToro41/dataforge), [Skilift](https://github.com/alicesaidhi/skilift), [Remo](https://github.com/littensy/remo), [Pigeon](https://github.com/thekingofspace/Pigeon), [Secure Cast](https://github.com/1Axen/Secure-Cast), [cc](https://github.com/00826/cc), [Vetra](https://github.com/Vel136/Vetra), [Muster](https://github.com/shmeatley/muster), [Flow](https://github.com/grilme99/Flow), [luau-unzip](https://github.com/0x5eal/luau-unzip), [Spark](https://github.com/nezuo/spark), [HyperLogLog](https://github.com/kohltastrophe/HyperLogLog), [typed](https://github.com/metamethods/typed), [Genesis](https://github.com/cameronpcampbell/genesis), [Bootstrapper](https://github.com/LDGerrits/Bootstrapper), [Hermes](https://github.com/froststarinteractive/hermes) | BSD for the emulator, MIT for the rest | Each repeats a kind a pick covers: an interpreter (Fiu), an ECS (jecs), saving (ProfileStore), networking (ByteNet), a character (Chickynoid), checking values (t). Cross-server matchmaking (Muster) and an emulator are the nearest to new kinds |
| From the Discord: [CullThrottle](https://github.com/boatbomber/CullThrottle), [citrate](https://github.com/aidan-epperly/citrate) | MPL-2.0 | Effects for tens of thousands of objects; a numerical library written entirely with an AI co-author (101 of 101 commits) |
| From the Discord's second reading: [Imperium](https://github.com/Skekdog/Imperium) | MPL-2.0 | A board game after Monopoly, live on Roblox, 12,788 lines; turns, trades and money. Its author calls the code poor, which is itself what much real code is like; Traitor, by the same author, covers the kind |
| From the Discord's second reading: [Zap](https://github.com/red-blox/zap) | MIT | Like Blink, a compiler from a schema to networking Luau, but written in Rust, so there is no Luau of its own to port. The Luau it writes could be set beside Blink's for the same schema, a second bar of Luau a compiler wrote |
| From the Discord's second reading: [Lync](https://github.com/Axp3cter/Lync), [satset](https://github.com/bookek/satset), [Pact](https://github.com/encodedlux/pact), [Mirror](https://github.com/Synvasive/Mirror) | MIT | Buffer networking, as ByteNet; Lync (50,983 lines, 684 commits) and satset (56,375) are the largest |
| From the Discord's second reading: [Ledger](https://github.com/XoifaiI/Ledger), [DocumentService](https://github.com/anthony0br/DocumentService), [silo](https://github.com/ablacksock/silo), [ProfileStore2](https://github.com/Distracted-Games/ProfileStore2) | MIT, MIT, MIT, Apache-2.0 | Saving, as ProfileStore and Lyra; Ledger never overwrites, it only appends |
| From the Discord's second reading: [signals](https://github.com/roblox/signals) | MIT | Reactive state written by Roblox itself (2026); Fusion and Vide cover the kind |
| From the Discord's second reading: [Lute](https://github.com/luau-lang/lute), [Zune](https://github.com/Scythe-Technology/zune), [seal](https://github.com/seal-runtime/seal) | MIT | Luau's own runtime outside Roblox (64 authors) and two others; their standard libraries are large Luau, but none runs in a game |
| From the Discord's second reading: [Kinemium Engine](https://github.com/Qquaded/Kinemium-Engine) | MIT | The most Luau found in one repository (262,522 lines): a game engine sandbox that copies Roblox's; Nevermore covers a large codebase |
| From the Discord's second reading: [Bolt](https://github.com/unityjaeger/Bolt), [JPSPlus](https://github.com/imezx/JPSPlus), [Atlas](https://github.com/shmeatley/atlas) | MIT | Collision (Central carries a copy of Bolt), grid pathfinding, and terrain made by rules; pathfinding is the nearest to a new kind |
| From the Discord: [Slither](https://github.com/littensy/slither) | MIT | A slither.io-style game, but written in TypeScript for roblox-ts (10,140 lines, 54 of Luau) |

**Set aside:** every game with no license (above); from the Discord, Tower Kit ("All rights reserved"), Blackout (no license, TypeScript), Drop (no license), Penumbra (a license per file, mixed) and OSGL (a license of its own with conditions on commercial use); Roblox's own PlayerModule, packaged on Wally by UpliftGames, which carries no open-source license; Alloy's packages on Ember, which are Alloy, not Luau (Alloy itself is now a pick, for its own test programs). From the Discord's second reading: [Rogen](https://github.com/LDGerrits/rogen) (MIT), a tool that lays out a Roblox project by folders, written in TypeScript; its Luau is test places, so there is nothing of it to port. Price Point (a game), Azul, Gradien, photobooth-plugin and Meteor are GPL, which would make the port GPL too. Claudio, eryx, DataScope, lattice, Plums, miu and 54 more name no license file ([scanned-discord.md](scanned-discord.md)).

## How a port runs

One port is one thread, at medium effort, on its own branch.

1. Copy the piece unchanged into `tests/ports/<project>/original/`, with the project's license file and a line naming its repository and commit (the commits are in [scanned.md](scanned.md)). An Apache-2.0 piece keeps its notice; an MPL-2.0 piece stays MPL-2.0 in its ported form too.
2. Write it in Rivet as main builds the language today. Where it meets an area not built yet, the line is written in a stand-in, marked beside it (CLAUDE.md, "How the work moves", point 1).
3. Drive both with the same inputs and check the same output at every level.
4. Time both. The original is idiomatic Luau, the first bar of limit 2's speed target; where the Rivet is slower, careful hand Luau is written to see whether the gap is the language's.
5. Write the list of where Rivet hurt: each line refused, each stand-in, each place the Rivet reads worse or longer, each place it is slower, each with the two versions of the line side by side. Each item goes into the queue by its sorting test.
6. The port becomes a test with its expected output (rule 6).

## Ports so far

| Project | Where | Same output | Share, interpreted and native | Where Rivet hurt |
|---|---|---|---|---|
| jecs, the archetype table and query walk | [../../tests/ports/jecs/](../../tests/ports/jecs/README.md) | At every level | Read against its own hand form, 96% (its README, "Speed") | 9 places, sorted into the queue on 2026-12-13 |
| Simple Roblox Game, the server | [../../tests/ports/simple-game/](../../tests/ports/simple-game/README.md) | At every level, 181 lines | 100.2% and 109.1% | 13 places, sorted into the queue on 2026-12-13 |
| decimal, the whole of it | [../../tests/ports/decimal/](../../tests/ports/decimal/README.md) | At every level, 94 of 102 lines; the 8 others are the band from 2^52 to 2^53 and one overflow's words | 155% and 173% on the ledger, 106% and 114% on texts (the original's time over the port's) | 9 places, sorted into the queue on 2026-12-13 |
| Chickynoid, the movement step | [../../tests/ports/chickynoid/](../../tests/ports/chickynoid/README.md) | At every level of Luau's and Rivet's, 28 runs | 104.8% and 115.6%, original over Rivet: level, and the Rivet ahead natively | 12 kinds of line, sorted into the queue on 2026-12-13 |
| Welcome To Hell, activation, and its networking as a bar | [../../tests/ports/wth-activation/](../../tests/ports/wth-activation/README.md) | At every level of Luau's and Rivet's, 96 lines | 112.1% and 121.4%, original over Rivet: level, the port likely ahead; Blink's server takes 132% and 145% of the same messages in Rivet, which send 2.3 times the bytes | 15 kinds of place, sorted into the queue on 2026-12-13 |


## Ports done

- Vesteria's damage manager, 2026-12-13: [../../tests/ports/vesteria-damage/](../../tests/ports/vesteria-damage/README.md).
