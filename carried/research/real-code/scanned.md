# Every project scanned, with its counts

Made by `scan/analyze.py` on 2026-12-13, 96 repositories: 61 from the registries and the web, 35 from the Roblox OSS Community Discord (marked D), from a clone of each repository at the commit named. Lines are Luau lines that are not blank or comments, outside `.git` and `node_modules`; "tests" is the part of them in a path with `spec`, `test` or `bench`. Each feature column counts the **files** that use it at least once: `--!strict`, `--!native` or `@native`, `buffer.`, remotes (`RemoteEvent`, `FireServer`, `OnServerEvent` and the like), DataStores, a step (`Heartbeat`, `RenderStepped`, `PreSimulation` and the like), parallel Luau (`ConnectParallel`, `task.desynchronize`, `SharedTable`, `Actor`), `setmetatable`, and a generic function or type (`<T>`). A count is a pointer, not a measure of quality.

| Repository | Commit | License | First commit | Last commit | Commits | Authors | Files | Lines | Tests | strict | native | buffer | remotes | data | step | parallel | metatable | generic |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [Quenty/NevermoreEngine](https://github.com/Quenty/NevermoreEngine) | `3e652188c5` | MIT | 2014-08-26 | 2026-12-11 | 6173 | 69 | 1826 | 218,244 | 71,798 | 1406 | 9 | 14 | 47 | 54 | 70 | 0 | 564 | 126 |
| [ericplane/Scribe](https://github.com/ericplane/Scribe) (D) | `e9c81f2383` | MIT | 2026-07-15 | 2026-12-05 | 116 | 6 | 496 | 118,145 | 81,033 | 88 | 0 | 56 | 13 | 74 | 22 | 0 | 45 | 11 |
| [DiscordLuau/discord-luau](https://github.com/DiscordLuau/discord-luau) | `081bc20246` | MIT | 2023-07-17 | 2026-11-10 | 1839 | 16 | 614 | 90,325 | 21,329 | 0 | 0 | 102 | 0 | 0 | 18 | 0 | 254 | 30 |
| [daily3014/rbx-cryptography](https://github.com/daily3014/rbx-cryptography) | `d13fd62426` | MIT | 2025-06-06 | 2026-12-11 | 345 | 5 | 118 | 86,226 | 69,016 | 118 | 65 | 70 | 0 | 0 | 0 | 0 | 2 | 1 |
| [jsdotlua/react-lua](https://github.com/jsdotlua/react-lua) | `df4b4072e3` | MIT | 2020-08-31 | 2024-12-04 | 453 | 11 | 335 | 82,756 | 44,760 | 158 | 0 | 0 | 0 | 0 | 0 | 0 | 35 | 99 |
| [aidan-epperly/citrate](https://github.com/aidan-epperly/citrate) (D) | `8f2d3678bd` | MPL-2.0 | 2026-10-22 | 2026-10-29 | 101 | 1 | 175 | 76,988 | 15,329 | 175 | 87 | 98 | 0 | 0 | 12 | 0 | 17 | 13 |
| [berezaa/vesteria](https://github.com/berezaa/vesteria) | `d99de18cff` | Apache-2.0 | 2020-07-14 | 2020-10-28 | 179 | 7 | 419 | 61,008 | 718 | 0 | 0 | 0 | 69 | 5 | 38 | 0 | 46 | 0 |
| [jsdotlua/jest-lua](https://github.com/jsdotlua/jest-lua) | `a5d089ab06` | MIT | 2017-10-31 | 2024-12-23 | 470 | 5 | 470 | 59,861 | 35,518 | 27 | 0 | 1 | 1 | 0 | 5 | 1 | 73 | 121 |
| [AntonyPerez0/anomaly-grove](https://github.com/AntonyPerez0/anomaly-grove) | `e3d2f39404` | none found | 2026-10-25 | 2026-10-25 | 1 | 1 | 143 | 41,479 | 2,875 | 140 | 0 | 0 | 54 | 4 | 8 | 1 | 0 | 2 |
| [Kampfkarren/zombie-strike](https://github.com/Kampfkarren/zombie-strike) | `9a3497e49a` | MPL-2.0 | 2019-09-01 | 2020-07-22 | 665 | 2 | 500 | 37,121 | 393 | 0 | 0 | 0 | 130 | 3 | 76 | 0 | 27 | 0 |
| [Ukendio/jecs](https://github.com/Ukendio/jecs) | `6a5ef656fb` | MIT | 2024-04-23 | 2026-12-04 | 865 | 55 | 220 | 36,324 | 5,691 | 29 | 30 | 3 | 4 | 0 | 14 | 2 | 16 | 70 |
| [XopoIII/KeepBlox](https://github.com/XopoIII/KeepBlox) | `edd3eae79a` | MIT | 2026-09-29 | 2026-12-05 | 206 | 3 | 250 | 32,112 | 23,695 | 245 | 4 | 15 | 0 | 91 | 3 | 0 | 10 | 10 |
| [JaxxonJargonGames/TreasureIsland](https://github.com/JaxxonJargonGames/TreasureIsland) | `620b403fe2` | none found | 2022-01-21 | 2022-02-12 | 60 | 2 | 335 | 27,479 | 4,214 | 12 | 0 | 0 | 22 | 1 | 17 | 0 | 52 | 0 |
| [CelnakRBLX/SmartBone-2](https://github.com/CelnakRBLX/SmartBone-2) (D) | `99f91fa640` | MIT | 2023-08-21 | 2026-06-15 | 190 | 8 | 139 | 23,260 | 392 | 0 | 16 | 0 | 0 | 0 | 8 | 10 | 54 | 0 |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | `5437776752` | MIT | 2021-10-07 | 2026-11-20 | 546 | 37 | 71 | 22,367 | 2,831 | 17 | 8 | 3 | 11 | 0 | 10 | 1 | 31 | 13 |
| [yoelthewhale/brickblast-roblox](https://github.com/yoelthewhale/brickblast-roblox) | `74efd4d1e5` | none found | 2026-07-29 | 2026-08-24 | 211 | 3 | 52 | 21,903 | 2,876 | 2 | 0 | 0 | 7 | 6 | 0 | 0 | 12 | 0 |
| [berezaa/minershaven](https://github.com/berezaa/minershaven) | `d5c8b41ca8` | Apache-2.0 | 2019-09-14 | 2019-09-17 | 63 | 3 | 143 | 21,611 | 14 | 0 | 0 | 0 | 65 | 16 | 11 | 0 | 4 | 0 |
| [grilme99/Flow](https://github.com/grilme99/Flow) (D) | `973ac39fe5` | MIT | 2023-08-26 | 2023-09-15 | 26 | 2 | 51 | 21,036 | 13,257 | 48 | 0 | 0 | 0 | 0 | 0 | 0 | 13 | 10 |
| [LDGerrits/QuickZone](https://github.com/LDGerrits/QuickZone) (D) | `0430cb3ca6` | MIT | 2026-02-07 | 2026-12-06 | 318 | 6 | 52 | 20,410 | 13,135 | 41 | 8 | 2 | 0 | 0 | 6 | 0 | 9 | 5 |
| [Elentium/VoidSentryUltimate](https://github.com/Elentium/VoidSentryUltimate) | `5307ff16aa` | Apache-2.0 | 2026-08-21 | 2026-10-29 | 9 | 1 | 46 | 20,057 | 1,722 | 0 | 39 | 36 | 0 | 0 | 0 | 0 | 0 | 32 |
| [boatbomber/CullThrottle](https://github.com/boatbomber/CullThrottle) (D) | `65398ff991` | MPL-2.0 | 2024-07-27 | 2026-07-16 | 119 | 1 | 47 | 19,000 | 12,201 | 20 | 14 | 1 | 0 | 0 | 2 | 0 | 15 | 3 |
| [shmeatley/muster](https://github.com/shmeatley/muster) (D) | `57cfb8d443` | MIT | 2026-08-13 | 2026-10-16 | 14 | 2 | 62 | 17,201 | 8,694 | 44 | 0 | 0 | 0 | 3 | 4 | 0 | 21 | 6 |
| [Vel136/Vetra](https://github.com/Vel136/Vetra) (D) | `76a5ede47d` | MIT | 2026-08-22 | 2026-08-22 | 10 | 1 | 105 | 17,135 | 0 | 84 | 88 | 15 | 4 | 0 | 6 | 9 | 35 | 1 |
| [TheGreatSageEqualToHeaven/Unicode-rbx](https://github.com/TheGreatSageEqualToHeaven/Unicode-rbx) (D) | `619cfaf632` | MIT | 2025-06-22 | 2025-06-22 | 6 | 1 | 1 | 16,460 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| [PepeElToro41/replecs](https://github.com/PepeElToro41/replecs) | `ef458702d6` | MIT | 2025-07-20 | 2026-10-24 | 247 | 16 | 68 | 14,437 | 5,624 | 3 | 6 | 9 | 0 | 0 | 1 | 0 | 8 | 17 |
| [SirMallard/Iris](https://github.com/SirMallard/Iris) | `1043909bcc` | MIT | 2022-09-11 | 2026-10-19 | 525 | 30 | 31 | 11,772 | 70 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 3 | 7 |
| [alicesaidhi/jabby](https://github.com/alicesaidhi/jabby) | `e7f5df6f56` | MIT | 2024-08-18 | 2026-01-23 | 172 | 4 | 107 | 11,770 | 1,139 | 2 | 0 | 6 | 1 | 0 | 11 | 4 | 4 | 35 |
| [geartt01/bonk-blocks](https://github.com/geartt01/bonk-blocks) | `3145f2533d` | none found | 2026-10-29 | 2026-10-29 | 1 | 1 | 61 | 11,686 | 432 | 0 | 0 | 0 | 28 | 1 | 11 | 0 | 8 | 1 |
| [MaximumADHD/Super-Nostalgia-Zone](https://github.com/MaximumADHD/Super-Nostalgia-Zone) | `bd97c5742d` | MPL-2.0 | 2019-11-04 | 2025-07-22 | 46 | 4 | 100 | 10,215 | 0 | 0 | 0 | 0 | 10 | 1 | 25 | 0 | 5 | 0 |
| [rce-incorporated/Fiu](https://github.com/rce-incorporated/Fiu) (D) | `fa1983d39f` | MIT | 2022-09-14 | 2026-10-15 | 225 | 16 | 101 | 9,608 | 8,279 | 0 | 0 | 3 | 0 | 0 | 0 | 0 | 10 | 0 |
| [dphfox/Fusion](https://github.com/dphfox/Fusion) | `2790f7b627` | MIT | 2021-06-20 | 2026-02-02 | 933 | 54 | 114 | 9,604 | 5,758 | 98 | 0 | 0 | 0 | 0 | 1 | 0 | 26 | 22 |
| [welcomestohell/towerkit](https://github.com/welcomestohell/towerkit) (D) | `ec3b4d5daa` | none found | 2026-04-05 | 2026-07-03 | 52 | 1 | 164 | 9,491 | 59 | 6 | 6 | 6 | 4 | 0 | 15 | 0 | 20 | 22 |
| [PepeElToro41/dataforge](https://github.com/PepeElToro41/dataforge) (D) | `c3f13f70ba` | MIT | 2026-08-26 | 2026-10-25 | 20 | 3 | 35 | 9,453 | 5,048 | 19 | 0 | 0 | 0 | 1 | 0 | 0 | 8 | 12 |
| [thekingofspace/Pigeon](https://github.com/thekingofspace/Pigeon) (D) | `3b00f314d4` | MIT | 2026-07-28 | 2026-11-26 | 15 | 2 | 26 | 8,627 | 5,441 | 9 | 0 | 3 | 5 | 0 | 12 | 0 | 8 | 3 |
| [1axen/blink](https://github.com/1axen/blink) | `86b04ef501` | MIT | 2023-12-24 | 2026-09-19 | 489 | 18 | 52 | 8,205 | 1,793 | 12 | 7 | 8 | 9 | 0 | 3 | 0 | 7 | 3 |
| [easy-games/chickynoid](https://github.com/easy-games/chickynoid) | `8c3b643526` | MIT | 2022-01-15 | 2024-01-03 | 399 | 17 | 51 | 8,098 | 0 | 0 | 16 | 7 | 4 | 0 | 6 | 1 | 10 | 0 |
| [welcomestohell/wth-poc](https://github.com/welcomestohell/wth-poc) (D) | `58ad4779ea` | other:Copyright (C) 2025 Team Fireworks  This software is provided | 2025-04-05 | 2025-12-16 | 195 | 1 | 128 | 8,089 | 0 | 75 | 6 | 6 | 6 | 0 | 10 | 0 | 9 | 14 |
| [iDemandSky/Canopy](https://github.com/iDemandSky/Canopy) | `b5564c8e5e` | MIT | 2026-12-05 | 2026-12-11 | 95 | 2 | 37 | 7,849 | 4,262 | 13 | 0 | 2 | 0 | 0 | 1 | 0 | 8 | 3 |
| [howmanysmall/Janitor](https://github.com/howmanysmall/Janitor) | `47acf39d7b` | MIT | 2021-02-04 | 2025-10-18 | 191 | 10 | 38 | 7,700 | 5,555 | 31 | 15 | 0 | 0 | 0 | 3 | 0 | 24 | 23 |
| [matter-ecs/matter](https://github.com/matter-ecs/matter) | `f31981ba5d` | MIT | 2021-11-08 | 2024-11-24 | 372 | 35 | 68 | 6,723 | 2,216 | 0 | 7 | 1 | 4 | 0 | 4 | 0 | 7 | 0 |
| [0a-r4/linalu](https://github.com/0a-r4/linalu) | `c16c2b7b68` | MIT | 2026-12-10 | 2026-12-11 | 9 | 2 | 13 | 6,548 | 1,294 | 13 | 10 | 11 | 0 | 0 | 0 | 0 | 2 | 0 |
| [centau/ecr](https://github.com/centau/ecr) (D) | `b5be8a939a` | MIT | 2022-11-17 | 2026-09-03 | 237 | 5 | 6 | 5,877 | 3,918 | 2 | 0 | 3 | 0 | 0 | 0 | 0 | 2 | 5 |
| [evaera/Cmdr](https://github.com/evaera/Cmdr) | `ba4f0ffed0` | MIT | 2018-05-15 | 2026-10-10 | 668 | 58 | 86 | 5,775 | 0 | 0 | 0 | 0 | 3 | 4 | 1 | 0 | 7 | 0 |
| [littensy/charm](https://github.com/littensy/charm) | `af4eb5262d` | MIT | 2024-02-25 | 2026-09-30 | 135 | 8 | 58 | 5,525 | 3,635 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 5 | 15 |
| [centau/vide](https://github.com/centau/vide) | `62d6750b2e` | MIT | 2023-08-08 | 2026-10-25 | 218 | 20 | 35 | 5,390 | 3,678 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 6 | 24 |
| [MaximumADHD/Roblox-Luau-GB](https://github.com/MaximumADHD/Roblox-Luau-GB) (D) | `0e71d2b8fc` | BSD | 2015-12-01 | 2025-12-30 | 323 | 8 | 32 | 4,938 | 0 | 0 | 25 | 1 | 0 | 0 | 1 | 0 | 9 | 0 |
| [isoopod/Pack](https://github.com/isoopod/Pack) | `94cfdf3400` | MIT | 2025-01-06 | 2026-11-25 | 304 | 3 | 99 | 4,905 | 1,617 | 0 | 63 | 28 | 0 | 0 | 0 | 1 | 6 | 7 |
| [csqrl/sift](https://github.com/csqrl/sift) | `3f2a0f4359` | MIT | 2022-04-23 | 2025-03-12 | 41 | 8 | 194 | 4,718 | 2,084 | 98 | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 82 |
| [1ForeverHD/TopbarPlus](https://github.com/1ForeverHD/TopbarPlus) | `664958f0c7` | MPL-2.0 | 2021-01-02 | 2026-11-14 | 470 | 31 | 21 | 4,712 | 0 | 2 | 0 | 0 | 0 | 0 | 4 | 0 | 4 | 1 |
| [TheNexusAvenger/Nexus-VR-Character-Model](https://github.com/TheNexusAvenger/Nexus-VR-Character-Model) | `c6e3ad0a22` | MIT | 2020-12-05 | 2025-06-05 | 314 | 4 | 41 | 4,686 | 520 | 38 | 0 | 2 | 3 | 0 | 7 | 0 | 25 | 0 |
| [YetAnotherClown/planck](https://github.com/YetAnotherClown/planck) (D) | `c0c61804f7` | MIT | 2024-11-26 | 2026-09-24 | 110 | 9 | 35 | 4,571 | 1,094 | 0 | 0 | 0 | 0 | 0 | 3 | 0 | 9 | 12 |
| [GameAnalytics/GA-SDK-ROBLOX](https://github.com/GameAnalytics/GA-SDK-ROBLOX) (D) | `ecf9557a17` | MIT | 2018-11-23 | 2026-10-07 | 225 | 30 | 25 | 4,400 | 0 | 0 | 0 | 0 | 4 | 1 | 0 | 0 | 3 | 0 |
| [boatbomber/Highlighter](https://github.com/boatbomber/Highlighter) | `e054723c1c` | MIT | 2021-10-04 | 2026-07-29 | 78 | 15 | 16 | 4,298 | 1,838 | 10 | 2 | 2 | 0 | 0 | 0 | 1 | 1 | 1 |
| [alicesaidhi/skilift](https://github.com/alicesaidhi/skilift) (D) | `d8068c68b6` | MIT | 2025-01-22 | 2026-03-02 | 122 | 5 | 39 | 4,297 | 1,449 | 0 | 2 | 4 | 2 | 8 | 2 | 0 | 2 | 13 |
| [buildthomas/MockDataStoreService](https://github.com/buildthomas/MockDataStoreService) | `c428562d72` | Apache-2.0 | 2018-06-28 | 2023-03-18 | 190 | 8 | 18 | 4,183 | 2,512 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 2 | 0 |
| [imezx/Warp](https://github.com/imezx/Warp) | `fb28e9a3b6` | MIT | 2024-01-05 | 2026-10-10 | 171 | 8 | 14 | 4,158 | 1,030 | 7 | 2 | 4 | 5 | 0 | 2 | 0 | 1 | 2 |
| [Crazyblox/Penumbra](https://github.com/Crazyblox/Penumbra) (D) | `f730e0de55` | none found | 2025-12-08 | 2026-02-12 | 185 | 2 | 102 | 3,975 | 21 | 61 | 62 | 34 | 0 | 0 | 0 | 2 | 2 | 1 |
| [cameronpcampbell/genesis](https://github.com/cameronpcampbell/genesis) (D) | `fa91a90b6e` | MIT | 2026-05-10 | 2026-05-12 | 25 | 1 | 17 | 3,446 | 169 | 15 | 11 | 0 | 0 | 0 | 2 | 0 | 0 | 4 |
| [00826/cc](https://github.com/00826/cc) (D) | `d0ff95953a` | MIT | 2025-12-20 | 2026-11-11 | 37 | 1 | 10 | 3,181 | 0 | 8 | 4 | 1 | 1 | 0 | 4 | 0 | 0 | 0 |
| [Data-Oriented-House/Squash](https://github.com/Data-Oriented-House/Squash) | `6ce4f1e67f` | MIT | 2023-05-21 | 2026-01-03 | 381 | 11 | 4 | 3,176 | 758 | 1 | 1 | 2 | 0 | 0 | 0 | 0 | 1 | 1 |
| [kohltastrophe/HyperLogLog](https://github.com/kohltastrophe/HyperLogLog) (D) | `cfb0474b88` | MIT | 2025-11-13 | 2026-12-08 | 22 | 2 | 8 | 3,097 | 1,399 | 4 | 2 | 5 | 0 | 0 | 0 | 0 | 1 | 0 |
| [osgl-rbx/osgl](https://github.com/osgl-rbx/osgl) (D) | `b06e0d34b5` | CC | 2024-07-09 | 2025-07-21 | 237 | 11 | 63 | 3,071 | 702 | 0 | 15 | 23 | 0 | 0 | 0 | 0 | 0 | 18 |
| [ryancundiff/chief](https://github.com/ryancundiff/chief) | `9b686782f0` | MIT | 2026-07-07 | 2026-11-30 | 16 | 2 | 28 | 3,027 | 983 | 28 | 0 | 0 | 1 | 0 | 4 | 1 | 4 | 1 |
| [frrazer/roblox-game-boilerplate](https://github.com/frrazer/roblox-game-boilerplate) | `d389bbd44a` | Unlicense | 2026-09-24 | 2026-10-08 | 4 | 1 | 30 | 2,967 | 0 | 25 | 0 | 2 | 1 | 0 | 2 | 0 | 4 | 1 |
| [evaera/roblox-lua-promise](https://github.com/evaera/roblox-lua-promise) | `031d429c82` | MIT | 2018-01-25 | 2023-10-15 | 211 | 13 | 3 | 2,883 | 1,432 | 0 | 0 | 0 | 1 | 0 | 1 | 0 | 2 | 0 |
| [Roblox/testez](https://github.com/Roblox/testez) | `26a5247631` | Apache-2.0 | 2017-10-31 | 2023-01-30 | 213 | 25 | 57 | 2,771 | 2,156 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 0 |
| [0x5eal/luau-unzip](https://github.com/0x5eal/luau-unzip) (D) | `5ed3cf9b0a` | MIT | 2024-12-28 | 2026-06-06 | 216 | 3 | 31 | 2,702 | 665 | 0 | 0 | 15 | 0 | 0 | 0 | 0 | 5 | 3 |
| [nezuo/lapis](https://github.com/nezuo/lapis) (D) | `57a8a66ba7` | MIT | 2021-06-18 | 2026-12-11 | 204 | 6 | 23 | 2,698 | 1,510 | 1 | 0 | 0 | 0 | 7 | 3 | 0 | 8 | 2 |
| [littensy/remo](https://github.com/littensy/remo) (D) | `da8fe74698` | MIT | 2023-07-03 | 2025-12-01 | 90 | 7 | 35 | 2,483 | 1,302 | 0 | 0 | 0 | 13 | 0 | 3 | 0 | 4 | 6 |
| [osyrisrblx/t](https://github.com/osyrisrblx/t) | `1dbfccc182` | MIT | 2018-06-25 | 2025-03-11 | 302 | 19 | 4 | 2,397 | 543 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 |
| [omarcoaraujo/scrim](https://github.com/omarcoaraujo/scrim) | `0f9b50dc57` | MIT | 2026-09-30 | 2026-10-30 | 66 | 1 | 50 | 2,222 | 1,014 | 0 | 0 | 0 | 1 | 0 | 2 | 0 | 0 | 1 |
| [Layfate/Rewind](https://github.com/Layfate/Rewind) | `c8554643fe` | MIT | 2026-11-29 | 2026-11-29 | 2 | 1 | 23 | 2,082 | 792 | 15 | 0 | 3 | 4 | 0 | 3 | 0 | 5 | 5 |
| [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | `45c9847cbc` | Apache-2.0 | 2024-10-09 | 2025-07-31 | 32 | 4 | 2 | 2,029 | 498 | 0 | 0 | 0 | 0 | 2 | 1 | 0 | 1 | 1 |
| [1Axen/Secure-Cast](https://github.com/1Axen/Secure-Cast) (D) | `fe3c585d58` | MIT | 2023-08-26 | 2024-10-21 | 57 | 7 | 16 | 1,889 | 106 | 13 | 3 | 0 | 4 | 0 | 6 | 4 | 1 | 1 |
| [nezuo/spark](https://github.com/nezuo/spark) (D) | `6d54423458` | MIT | 2022-01-14 | 2025-06-24 | 74 | 2 | 25 | 1,765 | 410 | 0 | 0 | 0 | 2 | 0 | 3 | 0 | 8 | 1 |
| [Layfate/Strata](https://github.com/Layfate/Strata) | `1a9faed729` | MIT | 2026-11-29 | 2026-11-29 | 2 | 1 | 14 | 1,697 | 616 | 9 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 3 |
| [EgoMoose/character-animate](https://github.com/EgoMoose/character-animate) | `bc2ba3a43e` | MIT | 2023-04-23 | 2024-01-29 | 23 | 1 | 7 | 1,440 | 38 | 5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| [boatbomber/HashLib](https://github.com/boatbomber/HashLib) | `3c6564eed1` | MIT | 2021-10-31 | 2022-04-12 | 6 | 2 | 3 | 1,411 | 35 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| [LDGerrits/Bootstrapper](https://github.com/LDGerrits/Bootstrapper) (D) | `ccc0cb870e` | MIT | 2026-03-26 | 2026-11-21 | 70 | 3 | 8 | 1,352 | 768 | 1 | 0 | 0 | 0 | 0 | 3 | 0 | 3 | 0 |
| [Dekkonot/crossroads-rojo](https://github.com/Dekkonot/crossroads-rojo) | `fb6e6bbbbb` | none found | 2023-12-21 | 2026-06-01 | 32 | 2 | 32 | 1,338 | 0 | 0 | 0 | 0 | 2 | 0 | 5 | 0 | 0 | 0 |
| [cipharius/msgpack-luau](https://github.com/cipharius/msgpack-luau) | `40f67fc0f6` | MIT | 2021-10-26 | 2025-07-17 | 77 | 4 | 8 | 1,224 | 506 | 1 | 1 | 2 | 1 | 0 | 1 | 0 | 1 | 0 |
| [elainable/mrow](https://github.com/elainable/mrow) | `bfd5965a3e` | MIT | 2026-11-14 | 2026-12-02 | 55 | 2 | 35 | 1,162 | 89 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 3 |
| [thegamerbay/simple-roblox-game](https://github.com/thegamerbay/simple-roblox-game) | `4956ffbc30` | MIT | 2026-03-11 | 2026-03-13 | 56 | 2 | 21 | 1,125 | 471 | 13 | 0 | 0 | 3 | 2 | 1 | 0 | 0 | 0 |
| [jackdotink/drop](https://github.com/jackdotink/drop) (D) | `51a4394fe4` | none found | 2025-12-27 | 2026-04-03 | 34 | 4 | 12 | 1,054 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 8 |
| [movloat/SentinelNet](https://github.com/movloat/SentinelNet) | `a500cdd467` | MIT | 2026-12-11 | 2026-12-11 | 6 | 1 | 7 | 980 | 0 | 0 | 3 | 3 | 4 | 0 | 0 | 0 | 0 | 0 |
| [ewd3v/luau_scheduler](https://github.com/ewd3v/luau_scheduler) | `8d13b12702` | MIT | 2026-07-07 | 2026-09-27 | 44 | 2 | 9 | 947 | 342 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 0 |
| [metamethods/typed](https://github.com/metamethods/typed) (D) | `d2814cba66` | MIT | 2026-07-11 | 2026-11-17 | 156 | 3 | 32 | 861 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 20 |
| [ffrostfall/ByteNet](https://github.com/ffrostfall/ByteNet) | `fbdb156b6d` | MIT | 2023-12-06 | 2025-08-01 | 78 | 9 | 30 | 795 | 0 | 0 | 27 | 24 | 2 | 0 | 2 | 0 | 1 | 5 |
| [Sleitnick/Knit](https://github.com/Sleitnick/Knit) | `bb1ecf3dea` | MIT | 2020-07-06 | 2024-07-31 | 525 | 36 | 6 | 794 | 74 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| [rojo-rbx/desert-bus-2077](https://github.com/rojo-rbx/desert-bus-2077) | `4d432f1d03` | MIT | 2020-03-06 | 2021-06-07 | 27 | 2 | 19 | 751 | 8 | 0 | 0 | 0 | 2 | 0 | 2 | 0 | 4 | 0 |
| [froststarinteractive/hermes](https://github.com/froststarinteractive/hermes) (D) | `4245e0908b` | MIT | 2025-06-17 | 2025-09-18 | 37 | 4 | 8 | 657 | 0 | 2 | 0 | 0 | 1 | 0 | 2 | 0 | 3 | 2 |
| [geartt01/astral-hatchery](https://github.com/geartt01/astral-hatchery) | `ca86a12a34` | none found | 2026-10-29 | 2026-10-29 | 2 | 1 | 11 | 541 | 0 | 11 | 0 | 0 | 4 | 1 | 1 | 0 | 0 | 1 |
| [atdasu/rojo](https://github.com/atdasu/rojo) | `60fa17fedc` | MIT | 2026-10-07 | 2026-10-07 | 4 | 1 | 19 | 482 | 153 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 1 |
| [omarcoaraujo/decimal](https://github.com/omarcoaraujo/decimal) | `b7dee3d518` | MIT | 2026-10-27 | 2026-11-07 | 9 | 1 | 2 | 390 | 259 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| [littensy/slither](https://github.com/littensy/slither) (D) | `56545f14df` | MIT | 2023-07-08 | 2025-12-01 | 267 | 7 | 2 | 54 | 7 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| [Paragon-Studios/Blackout](https://github.com/Paragon-Studios/Blackout) (D) | `78fe879180` | none found | 2022-11-12 | 2023-05-07 | 197 | 7 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

## The most depended-on packages on Wally

How many other Wally packages, from another scope, list each one as a dependency in their newest version: the index at 2026-12-13, 6,378 packages. A sign of how established a package is; it counts packages, not games, which the registry cannot see.

| Package | Depended on by | License |
|---|---|---|
| `sleitnick/signal` | 413 | MIT |
| `evaera/promise` | 393 | MIT |
| `sleitnick/trove` | 180 | MIT |
| `elttob/fusion` | 126 | MIT |
| `howmanysmall/janitor` | 124 | MIT |
| `osyrisrblx/t` | 108 | MIT |
| `jsdotlua/luau-polyfill` | 105 | MIT |
| `jsdotlua/react` | 102 | MIT |
| `roblox/testez` | 66 | Apache2 |
| `csqrl/sift` | 58 | MIT |
| `jsdotlua/react-roblox` | 52 | MIT |
| `lm-loleris/profilestore` | 51 | none given |
| `sleitnick/knit` | 50 | MIT |
| `roblox/roact` | 48 | Apache-2.0 |
| `stravant/goodsignal` | 45 | MIT |
| `sleitnick/table-util` | 43 | MIT |
| `centau/vide` | 42 | MIT |
| `sleitnick/comm` | 35 | MIT |
| `data-oriented-house/lemonsignal` | 34 | none given |
| `howmanysmall/typed-promise` | 29 | MIT |
| `lucasmzreal/fastsignal` | 29 | MIT |
| `leifstout/networker` | 28 | MIT |
| `corecii/greentea` | 27 | none given |
| `lukadev-0/typed-promise` | 27 | MIT |
| `sleitnick/symbol` | 27 | MIT |
| `ukendio/jecs` | 26 | MIT |
| `1foreverhd/topbarplus` | 24 | MPL-2.0 |
| `jsdotlua/luau-regexp` | 24 | MIT |
| `jsdotlua/promise` | 23 | MIT |
| `littensy/charm` | 22 | none given |
| `quenty/maid` | 22 | MIT |
| `roblox/rodux` | 20 | Apache-2.0 |
| `red-blox/future` | 19 | none given |
| `red-blox/signal` | 19 | none given |
| `sleitnick/component` | 19 | MIT |
| `sleitnick/timer` | 19 | MIT |
| `sleitnick/loader` | 17 | MIT |
| `quenty/signal` | 16 | MIT |
| `jsdotlua/chalk-lua` | 15 | MIT |
| `evaera/cmdr` | 14 | MIT |
