# Studio's Play and a live server: every project in the collection for pain 56

Read on 2026-12-15. Pain 56: "Studio's Play is not a live server, so some bugs show only after publishing." Its DevForum topics ask for testing on real devices ([2882697](https://devforum.roblox.com/t/2882697)), say unit testing is impossible ([1938709](https://devforum.roblox.com/t/1938709)) and ask for bots that play ([3311311](https://devforum.roblox.com/t/3311311)) ([pains/new-pains.md](pains/new-pains.md)). The census lists no project under it, so three sets were read. The projects under pain 28, testing, and pain 29, playing a bug again, were read again ([testing.md](testing.md), [reproducing.md](reproducing.md)). Every project whose code does a job one way in Studio and another on a live server was found: 482 branches in 155 projects. Every project that runs code somewhere closer to a live server than Studio's Play was found too: 10 drive Studio's own tests, 4 add lag to a playtest, 19 run code on a real server through Open Cloud, and 36 run in Studio through run-in-roblox. All 28 save libraries of [saving.md](saving.md) were read for what they do in Studio. Last, a server of the test place was asked what it does for each job.

The answer first:

- **Roblox documents what Studio's Play does differently, job by job, and saving is the dangerous one.** Data stores are off in Studio until a setting allows them. Once on, Studio reads and writes the same stores as live players, and Roblox advises leaving them off for a live game ([data-stores/index.md](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud-services/data-stores/index.md#L17)). Studio fakes purchases without checking that a pass belongs to the game. Analytics events are not sent, secrets are not given to a local playtest, and `SocialService` does not work. Only a disabled badge can be tested. All of these are Roblox's words, cited in the first table.
- **Code in the collection asks "am I in Studio?" 482 times in 155 projects.** Most do it to print or check more (124 times in 66 projects), to save differently (91 in 44) or to tell a plugin from a game (68 in 47). Next come analytics (42 in 9), timing (28), who counts as an admin (23), teleports (8), cross-server (7), purchases (5), web requests (5) and text filtering (3); the small counts are rough. The answer costs 0.050 µs a call on a server, and 0.005 µs once it is kept in a local.
- **9 of the 28 save libraries quietly switch to memory when Studio can't reach data stores, and 13 have no Studio branch at all.** The 9 are ProfileStore and the three built on it (ProfileStore2, `@rbxts/profilestore-with-accesses`, Scribe), ProfileService, EliteDataStoreService, MockDataStoreService and quicksave, which bundles it, and KeepBlox. Each tries a request and looks for "403" in the error. A few do more:
  - Lyra ignores other servers' session locks in Studio "to facilitate testing", so a lock bug can't show there ([Locks.luau#L168-L171](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/Locks.luau#L168-L171)).
  - DataStore2 saves nothing in Studio unless a `BoolValue` asks it to.
  - Only geode keeps Studio's data apart from players' on the real services, under a `studio_` scope. One game, price-point, does the same by hand.
- **Rivet's saving has no Studio branch, so a playtest with data store access takes a live player's save.** It loads and locks the same `player_<id>` key a live server does. Without access, each player gets the warning `Garden for Ana did not load, so it starts fresh and is not saved`, followed by Roblox's 403 message.
- **The server Rivet's `--roblox` tests run on is real, but it runs no physics.** It is a Luau execution task ([bench/studio-probe.out](bench/studio-probe.out)):
  - It says it is not Studio. Its `RunState` is `Stopped`, and `Heartbeat` fires 181 times in 3 s while `Stepped`, `PreSimulation` and `PostSimulation` never fire. A loose ball 19 studs above a floor doesn't move, and `Touched` never fires. A script can't start the simulation: `RunService:Run()` and `StepPhysics` need a plugin.
  - Tweens and raycasts work. So do data stores, memory stores, messaging (a message heard back 69 ms after it was sent), `ReserveServer` and `GetProductInfo`.
  - Text filtering refuses: "The sender must be connected to the current server". The task has 0 players and `MaxPlayers` 1. It is a reserved server: it has a `PrivateServerId`, which only a VIP or reserved server has, and owner 0, which a VIP server never has ([DataModel.yaml#L319-L320](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/DataModel.yaml#L319-L320), [#L385-L386](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/DataModel.yaml#L385-L386)).
- **Rivet's skip note gets this wrong.** For a test that waits on a touch, `rivet test` prints "runs on Roblox, with --roblox: … Roblox fires it on its own". With `--roblox` the same test fails: the ball is still at 1020 ([bench/studio-fall.out](bench/studio-fall.out)). docs/guides/testing.md makes the same promise for touches, deaths and where a loose part falls.
- **10 tools drive Studio's own tests from outside, through `StudioTestService`, and 5 of them start tests with several real clients.** Those 5 are rodeo, Roblox Studio MCP, Nevermore's studio-bridge, claudio and Luu Code. A plugin calls `ExecuteMultiplayerTestAsync(players, args)`, and the game's server reads the args and ends the test. Four tools add lag to a playtest through `NetworkSettings`: scrim around its bot runs, and three agent tools on request. Every one needs Studio open on Windows or macOS. None was timed here.
- **19 projects run code on a real server through Open Cloud.** 14 of them put a new version of the place up first: 12 save one, and jestir and Tripwire publish to the live game by default. flipbook and Rivet send the code beside the task and leave the place as it is. RbxUtil sends one script. Each faces the same server: no physics and no players.
- **Rivet takes three asks.** A test that needs physics says so, on the stand-in and on Roblox. In Studio, saved structs live apart from players' saves, and a missing data store access gives one line, not a warning per player. `rivet play --players 2 --lag 200` gives a playtest with two real clients and lag. That is the one place before publishing where physics, touches and real clients meet.

How it was measured. The 482 branches come from [scripts/studio.py](scripts/studio.py), run over the collection's clones (output in `research/out/studio.tsv`). It finds each `IsStudio()` or `IsRunMode()` call, and each use of a name a file gives its answer, in code that is not a test. It sorts each one by the words around it, three lines before and eight after, into the first kind that matches. Read by hand, a random 15 had one in the wrong kind, but the six smallest kinds had 11 of 27 in a neighbouring one (a badge counted as a purchase, a print as a web request), so their counts are rough. The Studio-driving tools and runners come from [scripts/studio_tools.py](scripts/studio_tools.py) (output in `research/out/studio-tools.tsv`). It counts `StudioTestService` calls, Luau execution task requests, `run-in-roblox` runs and the names of `NetworkSettings`' lag settings. The lag count gives 23 candidates; read by hand, 4 set them and the rest are copies of Roblox's API. The save libraries are the 28 of [saving.md](saving.md), at the commits read there, each searched for `IsStudio`, "403" and API access. Roblox's side is read from creator-docs at [`922ac3d`](https://github.com/Roblox/creator-docs/commit/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b) (2026-12-15). The server's side comes from [bench/studio-probe.luau](bench/studio-probe.luau), run as one Luau execution task on the test place with Roblox 0.751.0.7511587. It writes nothing to a data store or memory store: it reads keys never written, sends a message on a topic of its own and asks for one reserved server code it never uses. It prints the place owner's ids and names only as whether a call worked. Each time is one call, once. The physics test is [bench/studio-fall/main.rivet](bench/studio-fall/main.rivet), run by `rivet test` at main `22fd1fb`, off Roblox and with `--roblox`.

## What Roblox says Studio does differently

| Job | Studio's Play | A live server | Roblox's words |
|---|---|---|---|
| Where code runs | `IsStudio()` true; Play's server `IsRunning()` true | `IsStudio()` false, `IsRunning()` true; a Luau execution task `IsRunning()` false | [RunService.yaml#L56](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/RunService.yaml#L56), [#L101](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/RunService.yaml#L101), [#L128-L135](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/RunService.yaml#L128-L135) |
| Data stores | off until "Enable Studio Access to API Services"; then "the same data stores as the client application" | the game's stores | [data-stores/index.md#L15-L23](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud-services/data-stores/index.md#L15-L23); without access, error 403 `StudioAccessToApisNotAllowed` ([error-codes-and-limits.md#L686-L689](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud-services/data-stores/error-codes-and-limits.md#L686-L689)) |
| Data store limits | Run mode has "a separate set of static limits" | reads and writes 60 + 40 × players a minute | [error-codes-and-limits.md#L552](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud-services/data-stores/error-codes-and-limits.md#L552), [#L483](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud-services/data-stores/error-codes-and-limits.md#L483) |
| Memory stores | isolated from production; quotas by player count, so "very small" with one tester | the game's | [memory-stores/index.md#L414-L416](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud-services/memory-stores/index.md#L414-L416) |
| Teleports | `TeleportAsync` opens the destination as a new test server; `GetPlayerPlaceInstanceAsync` "does not work" | real servers | [teleport.md#L171-L173](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/projects/teleport.md#L171-L173), [TeleportService.yaml#L185-L189](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/TeleportService.yaml#L185-L189) |
| Purchases | mocked; a pass from another game "might appear to succeed" | charged | [MarketplaceService.yaml#L1447-L1449](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/MarketplaceService.yaml#L1447-L1449) |
| Pass free trials | last one hour | as set | [passes.md#L337](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/production/monetization/passes.md#L337) |
| Badges | only a disabled badge can be tested; `IsDisabled` gives true for an enabled one, with a warning | as set | [BadgeService.yaml#L329-L332](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/BadgeService.yaml#L329-L332) |
| Analytics events | not sent | sent from the server | [custom-events.md#L19](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/production/analytics/custom-events.md#L19) |
| Secrets | not given to a local playtest; Studio has its own "Local Secrets" | the game's | [secrets.md#L28-L30](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud-services/secrets.md#L28-L30) |
| `SocialService` | "does not work during playtesting" | works | [SocialService.yaml#L471-L473](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/SocialService.yaml#L471-L473) |
| Web streams | `HttpService:CreateWebStreamClient` works | "available in Studio only" | [HttpService.yaml#L100-L103](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/HttpService.yaml#L100-L103) |

Roblox's pages say nothing of text filtering or messaging in Studio.

## What a real server answers

The Luau execution task Rivet's `--roblox` tests and the 19 runners use, asked once ([bench/studio-probe.out](bench/studio-probe.out)):

| Job | Asked | Answer | Took |
|---|---|---|---|
| where | `IsStudio()`, `IsRunMode()`, `IsClient()`, `IsEdit()`, `IsRunning()` | all false | |
| where | `IsServer()` | true | |
| where | `game.PlaceId`, `game.GameId` | the test place's and game's | |
| where | `game.JobId`, `game.PrivateServerId` | both set; `PrivateServerOwnerId` 0, so a reserved server | |
| where | players | 0, `MaxPlayers` 1 | |
| saving | `GetAsync` of a key never written | `nil` | 57 ms |
| saving | request budget, `GetAsync` / `UpdateAsync` / `SetIncrementSortedAsync` | 579 / 579 / 110 | |
| cross-server | memory store sorted map and hash map, `GetAsync` | `nil`, `nil` | 33 ms each |
| cross-server | `SubscribeAsync`, then `PublishAsync` 5 times a second apart | 5 of 5 heard, the middle 69 ms after sending | 100 ms to subscribe |
| text filtering | `TextService:FilterStringAsync(text, owner)` | raises "The sender must be connected to the current server" | |
| purchases | `GetProductInfo(the test place)` | a table | 50 ms |
| teleports | `ReserveServer(the test place)` | a code of 36 characters | 33 ms |
| http | `HttpEnabled`; `GetSecret` of a name never set | true; raises "Can't find secret with given key" | |
| world | `Heartbeat` / `Stepped` / `PreSimulation` / `PostSimulation` in 3 s | 181 / 0 / 0 / 0 | |
| world | `RunState`, `GetRealPhysicsFPS()` | `Stopped`, 0 | |
| world | a loose ball 19 studs over a floor, 3 s later; `floor.Touched` | fell 0 studs; fired 0 times | |
| world | a 0.5 s tween; a raycast down onto the floor | done; hits the floor | |
| world | `RunService:Run()`, `workspace:StepPhysics` | raise "lacking capability Plugin" | |

So a check on such a server meets the live data stores, memory stores and messaging, a reserved server's ids and the server's Roblox. It never meets physics, touches, a connected player or text filtering.

Rivet's own test of a loose part that falls onto a floor ([bench/studio-fall/main.rivet](bench/studio-fall/main.rivet)):

```text
$ rivet test research/bench/studio-fall
skip  a loose part falls onto the floor and touches it
      runs on Roblox, with --roblox: the stand-in server never fires `Part.Touched`: Roblox fires it on its own, at main.rivet:17
1 test: 0 passed, 0 failed, 1 on Roblox not run

$ rivet test research/bench/studio-fall --roblox
FAIL  a loose part falls onto the floor and touches it, on Roblox
      main.rivet:22: expect(ball.Position.Y < 1010)
        left:  1020
        right: 1010
1 test: 0 passed, 1 failed
```

The run on Roblox took 5.1 s. Rivet's `Part.entered` measures boxes instead of waiting on `Touched`, so tests that move players run alike on both ([decisions/2026-12-15-0451-part-entered-and-part-players.md](../decisions/2026-12-15-0451-part-entered-and-part-players.md)). Only a test written like this one meets the gap.

## Where code branches on Studio

| Kind | Branches | Projects | What they do, by example |
|---|---|---|---|
| debugging | 124 | 66 | warn, draw gizmos, profile or check more in Studio: SmartBone draws its debug view there, or live when a setting allows; Scribe's `DevMode` warns of unknown keys and checks saves against their schema ([Server/init.luau#L63](https://github.com/ericplane/Scribe/blob/e9c81f2383fa7bdfa6dbb1b2c0a747f87f5c5e26/src/Server/init.luau#L63)); Ledger freezes inputs ([Limits.luau#L82-L84](https://github.com/XoifaiI/Ledger/blob/133e33bf416aeab0708684cac9140494afb33e41/src/Roblox/Limits.luau#L82-L84)) |
| saving | 91 | 44 | the save libraries below; GameAnalytics' SDK keeps its store in a table in Studio |
| plugins | 68 | 47 | tell a plugin or the editor from a game |
| other | 78 | 34 | the words around matched no kind |
| analytics | 42 | 9 | GameAnalytics' SDK talks to its sandbox in Studio |
| timing | 28 | 18 | price-point's intermission is 3 s in Studio; Nevermore waits 0.5 s for a translator in Studio and 20 live |
| permissions | 23 | 15 | anyone is a developer in Studio, in gorp and two games |
| teleports | 8 | 7 | Traitor and uQueueService warn and don't teleport |
| cross-server | 7 | 4 | rbx-net uses a mock `MessagingService` in Studio; Traitor and Vesteria skip it |
| purchases | 5 | 5 | Vesteria counts Studio as owning a pass; zombie-strike makes passes free there when a value says so |
| http | 5 | 4 | a webhook library is off in Studio unless told otherwise |
| text filtering | 3 | 2 | Vesteria's chat filters only outside Studio |
| **all** | **482** | **155** | |

Each branch is code that runs in one place and not the other. Debugging branches add to what runs. In saving, teleports, purchases, cross-server, filtering and permissions they replace it, and the path that ships is one Studio never took.

## The save libraries in Studio

| What Studio gets | Libraries |
|---|---|
| Memory, with one line saying so, when a first request fails with 403, "must publish" or no API access; live stores otherwise | ProfileStore ([ProfileStore.luau#L2072-L2110](https://github.com/MadStudioRoblox/ProfileStore/blob/45c9847cbcf1fc260369c50eb335aba7c35aecdd/ProfileStore.luau#L2072-L2110)), ProfileStore2, `@rbxts/profilestore-with-accesses` and Scribe through it, ProfileService ([ProfileService.lua#L2284-L2300](https://github.com/MadStudioRoblox/ProfileService/blob/d736800444eda6bf75b18397f77dfb2c8f31f60f/ProfileService.lua#L2284-L2300)), EliteDataStoreService, MockDataStoreService ([lib/init.lua#L12-L22](https://github.com/buildthomas/MockDataStoreService/blob/c428562d72fa76ac6ff48a2efbc45e40f22c5d8d/lib/init.lua#L12-L22)) and quicksave, which bundles it, and KeepBlox, which can also be told `memory` or `copy` (read live, keep changes in memory) ([Studio.luau#L3-L11](https://github.com/XopoIII/KeepBlox/blob/82309e9c1fe6eaa38a95dda2e49dfc8ebfd35dc0/src/Studio.luau#L3-L11)) |
| Memory unless told otherwise; `scope` keeps the real services under a `studio_` prefix; `auto` picks `scope` with access and memory without | geode ([Studio.luau#L3-L13](https://github.com/qvyra/geode/blob/d7a70addf52c111070e4a03eb6bc170e85fbaf88/src/Quartz/Studio.luau#L3-L13)) |
| Live stores, with other servers' locks ignored; memory if `useMock`, which asserts Studio | Lyra and its roblox-ts copy ([Locks.luau#L168-L171](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/Locks.luau#L168-L171), [Store.luau#L232-L233](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/Store.luau#L232-L233)) |
| Nothing saved, with a warning, unless a `BoolValue` named `SaveInStudio` is true | DataStore2 ([init.lua#L289-L292](https://github.com/osyrisrblx/rbx-datastore2/blob/e22987d74c736820f4b82f33458fdb4d305874e4/src/init.lua#L289-L292)) |
| An error until the place is published and Studio has access | silo ([native.luau#L20-L30](https://github.com/ablacksock/silo/blob/6d7f94f405799ed0fe178ebb55c12dde9328da22/src/backends/roblox/shared/native.luau#L20-L30)) |
| A random id in place of `game.JobId`, which is empty in Studio ([DataModel.yaml#L173](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/DataModel.yaml#L173)) | keyForm ([jobID.luau#L5-L7](https://github.com/ffrostflame/keyForm/blob/8302281e57acff136dde52704f9f7b0352cc15e8/src/provided/jobID.luau#L5-L7)) |
| More checks, the same stores | Ledger |
| No Studio branch: Roblox's 403 reaches the game | Lapis and its fork, DocumentService and its fork, Suphi's DataStore, data-store-bucket, rbx-persist, skilift, dataforge, Mailroom, Praxis's DataStore, spaceship, HeatUp (13) |

Two of these change what is tested, not only where the data lives. Lyra in Studio takes a key another server holds, so a second server stealing a player's save looks fine there. ProfileStore in memory does not wait for saves when Studio stops ([ProfileStore.luau#L2197-L2206](https://github.com/MadStudioRoblox/ProfileStore/blob/45c9847cbcf1fc260369c50eb335aba7c35aecdd/ProfileStore.luau#L2197-L2206)), so a slow shutdown can't be seen in Studio. geode's `scope` is the only one that changes where the data lives and nothing else. price-point, a game, writes the same by hand: `GetDataStore("UserData", if RunService:IsStudio() then "Studio" else "Production")` ([UserDataUtil.lua#L10](https://github.com/Fizzyhex/price-point/blob/bf09aa5fcef4608f1b94cd93cfc71a1f2ec2f6ba/src/Server/Util/UserDataUtil.lua#L10)).

Rivet's saved structs ([compiler/src/runtime.rs](../compiler/src/runtime.rs), `rivet_saved_start`) open `GetDataStore(saved.name)` in Studio as on a live server, and stop retrying on 403 or "publish". With access, a Studio playtest of the game's own place loads `player_<id>` from the store live servers use and holds its lock. A live server that the same player joins meanwhile waits up to 30 seconds, then takes the save over. Without access, each saved struct of each player warns `… did not load, so it starts fresh and is not saved: 403: …`.

## Running closer to a live server

**Studio's own tests, driven from outside.** Roblox 0.751 lets a plugin start Play, Run or a test with several clients (`ExecutePlayModeAsync`, `ExecuteRunModeAsync`, `ExecuteMultiplayerTestAsync`). The game's scripts read the test's arguments (`GetTestArgs`), add players (`AddPlayers`) and end it (`EndTest`). A test with several clients has real replication and physics, on the developer's machine.

| Tool | What it drives | Clients | Lag |
|---|---|---|---|
| rodeo (revvy02 `5a4d447`) | any Studio mode from a command line, at any identity ([mode_driver.luau#L81](https://github.com/revvy02/rodeo/blob/5a4d44768065f4d45800648c7629485d2111cd04/rodeo-plugin/src/library/mode_driver.luau#L81)) | several | no |
| Roblox Studio MCP (Chrrxs `232acbb`) | an agent's playtests, logs, captures from each peer | several | sets a network profile for each client |
| Nevermore's studio-bridge (`3e65218`) | playtests from a command line | several | no |
| claudio (alyssagithub `9ab98f9`, no license) | a chat panel's playtests | several | profiles: great, good, poor, off |
| Luu Code (luumenlabs `e65c79d`) | an agent's playtests and clicks | several | presets of latency |
| luau-run (PRMS-magnet `9e23ba5`) | tests in Run mode | none | no |
| jest-roblox-cli (christopher-buss `40001a4`) | Jest in Run mode, or on Open Cloud | none | no |
| rbxsync (devmarissa `46fa497`) | Play and Run from its sync | one | no |
| Tripwire (aliboIly `a3186ce`) | an agent's playtests with simulated input, or Open Cloud | one | no |
| scrim (omarcoaraujo `0f9b50d`) | specs with bots in a multiplayer Studio session ([reproducing.md](reproducing.md)) | several, by its own launcher | sets delay and jitter both ways around a run ([boot.luau#L21-L24](https://github.com/omarcoaraujo/scrim/blob/0f9b50dc57fa3bbe0110f5d4bcb954c62e23b783/cli/lib/boot.luau#L21-L24)) |

Studio's device emulator and `VirtualUser` are named in the collection, but in 0.751 no plugin may call them: `PlayerEmulatorService` and `StudioDeviceEmulatorService` are RobloxScriptSecurity, `VirtualUser` LocalUserSecurity (`API-Dump.json` of 0.751). Testing on real devices, the first DevForum ask, has no tool in the collection.

**Open Cloud's Luau execution, on a server of a published place.**

| How the code gets there | Projects |
|---|---|
| a new saved version of the place, then a task on it | lest, test-cloud-testez, jest-roblox-cli, Nevermore's job helpers (or published, if asked), Pack, citrate, stilus, @rbxts/jev, luau-lsp's plugin tests, Commander, geode, vela-rbxts |
| a new **published** version, then a task on it | jestir ([uploadPlaceAsync.luau#L40-L44](https://github.com/revvy02/jestir/blob/ccad4c28a214176b4acb7b9481d2870a1c86ae91/src/utility/uploadPlaceAsync.luau#L40-L44)), Tripwire unless told `Saved` |
| the code beside the task, the place unchanged | flipbook, Rivet |
| one script, the place unchanged | RbxUtil |
| a client for the endpoint, for others to build on | rbxcloud, bedrock, roblimp |

A saved version each run fills the place's history. A published one goes to players. Rivet's `rivet test --roblox` sends the build as the task's binary input and saves nothing. It also starts a fresh server for each test, where the others run every test in one task.

**run-in-roblox**, which opens Studio and runs a script in it, is in the toolchains of 36 projects, among them 19 of Bytebit's libraries and Fusion's daily run ([roblox-changes.md](roblox-changes.md)). It is Studio, with Studio's answers.

## How long each takes

| Way | Time to a result | Measured |
|---|---|---|
| asking `IsStudio()` | 0.050 µs a call; 0.005 µs from a local | on a server, 100,000 calls |
| a probe as one Luau execution task | 11 s, 8 of them its own waits | [bench/studio-probe.out](bench/studio-probe.out) |
| one Rivet test on Roblox | 5.1 s | [bench/studio-fall.out](bench/studio-fall.out) |
| a game's checks on Roblox, 7 of 12 tests on fresh servers | 55.5 s | [bench/watch-clients.out](bench/watch-clients.out) |
| Studio's Play, and the 10 tools that drive it | not timed: they need Studio on Windows or macOS | |
| publishing and joining a live server | not timed: it needs a player | |

## What Rivet takes

**1. A test that needs physics says so, off Roblox and on it.** Neither Rivet's stand-in nor a Luau execution task moves a loose part or fires `Touched`. Before, as above: `skip … runs on Roblox, with --roblox`, then `FAIL` on Roblox. After:

```text
$ rivet test research/bench/studio-fall
skip  a loose part falls onto the floor and touches it
      needs physics, at main.rivet:17: neither the stand-in nor a Luau execution task runs it; a playtest or a live server does
1 test: 0 passed, 0 failed, 1 needs physics
```

`--roblox` lists it the same way instead of failing it. Each reason a test skips is checked against a task: touches and loose parts need physics; deaths and the rest are run there once to find out. docs/guides/testing.md and language.md say which.

**2. In Studio, saved structs live apart from players' saves, and no access is one line.** Roblox advises against Studio access for a live game because Studio reaches the same stores. geode and price-point keep Studio under a scope of its own. In Studio, every saved struct opens `GetDataStore(name, "studio")`, so the same code runs on separate data. `rivet data` gains `--studio` to read those. Before, in the Output, with access off:

```text
Garden for Ana did not load, so it starts fresh and is not saved: 403: …
Purse for Ana did not load, so it starts fresh and is not saved: 403: …
```

After:

```text
Studio has no access to data stores (Game Settings, Security), so saves start fresh and are not kept
```

The owner would notice one thing: saves made in Studio before the change are not loaded after it.

**3. `rivet play --players 2 --lag 200`.** Rivet's Studio plugin calls `ExecuteMultiplayerTestAsync(2, …)`, as rodeo, Roblox Studio MCP, studio-bridge, claudio and Luu Code do. With `--lag`, it sets `InboundNetworkMinDelayMs` and `OutboundNetworkMinDelayMs` to half each, as Luu Code does. This is the only place before publishing where physics, touches, two real clients and lag meet. It needs Studio on the owner's machine, so its proof is the owner's first run. It waits until a game needs two players at once.

## What stays

- **Text filtering stays untested off a live server.** A task has no connected player, and the stand-in has no filter. Rivet has no form for filtered text yet; when one comes, its tests can only check that the call is made.
- **Rivet's Roblox checks stay on Luau execution tasks.** Saving a version each run (12 runners) or publishing (2) changes the place, and the binary input already reaches the same server.
- **No mock data store for Studio.** Nine libraries keep Studio's saves in memory with code that live servers never run; Rivet keeps one code path and changes only where the data lives.

## Read, not counted as answers

- Copies of Roblox's API (luau-lsp's types, rbx_dom databases, tree-sitter grammars) name `NetworkSettings`, `StudioTestService` and `VirtualUser` without calling them: 19 of the 23 lag candidates.
- Roblox's creator-docs holds `StudioTestService` samples; it is the source here, not a tool.
- Kampfkarren's zombie-strike calls its default save `MockPlayer`; rbx-faker makes fake names and groups. Neither makes a player.

## Reliability

Read from each repository's history on 2026-12-15 by [scripts/reliability.py](scripts/reliability.py) `--any-language`. Lines and tests are in the language most of the code is in, and Tests counts tests. studio-bridge's row is from [roblox-changes.md](roblox-changes.md), and nevermore-job-helpers' was counted by hand, since the script reads Nevermore whole. The save libraries' rows are in [saving.md](saving.md#reliability).

| Project | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests |
|---|---|---|---|---|---|---|---|---|---|
| [rodeo](https://github.com/revvy02/rodeo) | Luau | 37,127 | 627 | MIT | 2026-12-07 | 435 | 2 | 47 of 526 | yes |
| [robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp) | Luau | 103,370 | 4 | MIT | 2026-12-13 | 214 | 14 | 77 of 201 | yes |
| [studio-bridge](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/tools/studio-bridge) (`tools/studio-bridge`) | TypeScript, Lua | 23,418 | 23,697 lines | MIT | 2026-12-08 | 89 | 3 | 10 of 89 | yes |
| [claudio](https://github.com/alyssagithub/claudio) | Luau | 23,469 | 105 | none | 2026-11-11 | 540 | 3 | 20 of 540 | none |
| [code](https://github.com/luumenlabs/code) (Luu Code) | Luau | 7,808 | 0 | MIT | 2026-08-16 | 68 | 1 | 2 of 68 | yes |
| [luau-run](https://github.com/PRMS-magnet/luau-run) | TypeScript | 83,926 | 4,027 | MIT | 2026-10-25 | 2 | 1 | 0 of 2 | none |
| [jest-roblox-cli](https://github.com/christopher-buss/jest-roblox-cli) | TypeScript | 32,809 | 4,720 | MIT | 2026-12-14 | 768 | 3 | 218 of 766 | yes |
| [rbxsync](https://github.com/devmarissa/rbxsync) | Rust | 15,958 | 178 | its own | 2026-07-25 | 396 | 4 | 73 of 389 | yes |
| [Tripwire](https://github.com/aliboIly/Tripwire) | Rust | 5,980 | 29 | MIT | 2026-08-24 | 53 | 1 | 9 of 53 | yes |
| [scrim](https://github.com/omarcoaraujo/scrim) | Luau | 1,454 | 0 | MIT | 2026-10-30 | 66 | 1 | 5 of 66 | yes |
| [lest](https://github.com/lest-luau/lest) | Rust | 13,820 | 525 | MIT | 2026-10-02 | 40 | 2 | 0 of 39 | yes |
| [test-cloud-testez](https://github.com/white-dragon-core/test-cloud-testez) | Luau | 2,463 | 241 | none; package.json says MIT | 2026-05-13 | 3 | 3 | 8 of 32 | yes |
| [jestir](https://github.com/revvy02/jestir) | Luau | 776 | 0 | none | 2025-11-24 | 0 | 1 | 2 of 28 | yes |
| [nevermore-job-helpers](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/tools/nevermore-job-helpers) (`tools/nevermore-job-helpers`) | TypeScript | 3,197 | 1,935 lines | MIT | 2026-11-25 | 4 | 2 | 0 of 4 | yes |
| [rbxcloud](https://github.com/Sleitnick/rbxcloud) | Rust | 5,792 | 0 | MIT | 2025-03-23 | 0 | 7 | 3 of 202 | yes |
| [bedrock](https://github.com/christopher-buss/bedrock) | TypeScript | 3,206 | 72 | MIT | 2026-12-14 | 717 | 3 | 94 of 767 | yes |
| [roblimp](https://github.com/synpixel/roblimp) | Luau | 893 | 0 | MIT | 2025-09-09 | 0 | 2 | 13 of 93 | none |

claudio and jestir have no license, so they are only read and counted. rodeo, jest-roblox-cli and bedrock are the ones in daily upkeep. jest-roblox-cli does the most of both kinds, in Studio and on Open Cloud, with 4,720 tests.

## So

- **What Studio's Play hides is mostly data and money.** Roblox's own list is saves, limits, teleports, purchases, badges, analytics and secrets, and code in the collection branches on Studio for the same jobs, saving most.
- **The save libraries split three ways.** Nine fall back to memory, one keeps Studio apart on the real services, and thirteen do nothing. Only geode's way keeps one code path and protects players' saves. Rivet keeps one code path but not the protection, so it should take the scope.
- **A real server through Open Cloud is the nearest thing to live that runs headless, and it has no physics.** Rivet already runs every Roblox check there, the way no other runner does: nothing saved, a fresh server each test. It should say plainly what such a server can't check, not promise it.
- **Physics, touches and real clients meet only in Studio's multi-client test or a live server.** Five tools in the collection drive the first. Rivet has `rivet play`, which can drive it when a game needs two players.
