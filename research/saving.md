# Saving: every data store library in the collection that answers pains 21, 22 and 23

Read on 2026-12-14 for game 5, the garden, and widened the same day to every project the census ([census.md](census.md)) puts under these pains, with speed and reliability. Pain 21: "Data stores need retries, budgets and session locks, often through ProfileStore, and a mistake loses progress." Pain 22: "Changing a save's shape breaks old saves unless you migrate them by hand." Pain 23: "`Vector3`, `CFrame` and Instances can't be saved without converting them by hand." Every library in the collection (research/pains/, and the npm packages) whose purpose is saving player data is here, at the commit or version read, beside Roblox's own guide. The choices it led to are in decisions.md, 2026-12-14, "Session locks", "Saved values" and "`@was`".

The answer first:

- **Requests are what a saving library spends,** and they differ by about 90 times on the same session: 2 to 3 for ProfileStore, Mailroom, quicksave or DataStore2, 21 for ProfileService, 178 for KeepBlox and HeatUp. By default Roblox gives a server 60 + 40 × players reads a minute and as many writes, and an `UpdateAsync` is both ([error-codes-and-limits.md](https://github.com/Roblox/creator-docs/blob/f1ece7c/content/en-us/cloud-services/data-stores/error-codes-and-limits.md), "Game server", the same on main on 2026-12-14).
- **Two libraries keep a lock they no longer refresh.** keyForm's lock lapses after 60 s and its autosave never runs; quicksave's lapses 5 minutes after the last write. In both, a second server can then take a player who is still playing.
- **The libraries agree on the lock** (one `UpdateAsync` reads and locks; each save checks the lock is still its own) and differ on where it lives and how long a crashed server's lock holds a player out: 40 s (ProfileStore), 90 s (Lyra, a MemoryStore entry that expires), 300 s (geode), 330 s (Suphi's), 30 min (ProfileService, Lapis, rbx-persist).
- **Four libraries save a `Vector3` or `CFrame`:** geode, silo, Scribe and Praxis's DataStore, each by a codec the game names beside the field. The earlier read said none did; it missed them.
- **None checks a save's shape from the game's own types.** Each has a template or a schema written apart from the type. Most of the newer ones migrate saves by a list of functions, and six refuse data a newer server wrote.

How speed was measured. What a saving library spends is requests, not time: each server has a budget of them a minute, and so does the experience as a whole. So each library is driven through the same session, from its own code, and its requests are counted ([bench/saving.luau](bench/saving.luau), run by [bench/saving.sh](bench/saving.sh)): the player joins, the library loads a key that was never written, the game sets coins to 7, ten minutes pass, the player leaves, two more minutes pass, and the store must then hold coins = 7. This runs off Roblox only, with a stand-in data store, MemoryStore and MessagingService that count each request and take 0.1 s for it ([bench/stand-in-data.luau](bench/stand-in-data.luau)): on Roblox it would write the test place's real data stores. Each library runs in its own Luau process.

## Pain 21: locks, retries, budgets

| Library | Lock kept in | A held lock is | Taken over after | Autosave | Retries |
|---|---|---|---|---|---|
| Roblox's guide, `SessionLockedDataStoreWrapper` (creator-docs `f1ece7c`) | the key's metadata, `LockId`, a GUID | waited on, retried | the lock's expiry, by the key's `UpdatedTime` | 180 s, each player's first save at a random offset | backoff, in order per key |
| ProfileStore (MadStudioRoblox `45c9847`) | the value's `MetaData.ActiveSession` = `{PlaceId, JobId, id}` | asked to let go, then read again every 10 s | 40 s (`SESSION_STEAL`), or at once if untouched 630 s (`ASSUME_DEAD`) | 300 s | per call, with a critical state after 5 errors |
| ProfileService (the same authors, `d736800`) | the value's `MetaTags.ActiveSession` | asked to let go (`ForceLoad`), 8 steps | 30 min untouched (`AssumeDeadSessionLock`) | 30 s, spread over the period | per call; 7 s between calls on one key |
| ProfileStore2 (Distracted-Games `6afbcac`) | the same as ProfileStore, which it refactors around LeanPromise | the same | the same | the same | the same |
| Lapis (nezuo `57a8a66`) | the value's `lockId`, a GUID | an error, "Could not acquire lock" | 30 min (`LOCK_EXPIRE`) by `keyInfo.UpdatedTime` | 5 min, and `BindToClose` | yes, and a throttle queue |
| DocumentService (anthony0br `9984256`) | the value, `isLocked` and `lockTimestamp` (os.time) | an error, unless stolen by hand | 600 s (`SESSION_EXPIRE_TIME`) | 150 s | backoff with a random second |
| keyForm (ffrostflame `8302281`) | the value's `session` = `{locked, lockedBy = JobId, lockTimestamp}` | refused | 60 s by `os.time()` | written, but never runs (below) | budget checked before each write |
| Suphi's DataStore (AhdLibya port, `c9745b3`) | a MemoryStore sorted map, apart from the value | refused, `"Locked"` | the map entry's own expiry, `LockInterval × LockAttempts + 30` s (60 × 5 + 30 by default) | 30 s by default | 3 tries a second apart |
| EliteDataStoreService (Elentium `01666d3`) | a lock per key inside one server only (`KeyLockSystem`) | queued | — | — | a scheduler, a circuit breaker, writes of the same value coalesced |
| DataStore2 (osyrisrblx `e22987d`, the library with its typings) | none: each save is a new key, numbered in an ordered store ("OrderedBackups") | — | — | none: on leave and on close only | Promise chains, no retry |
| data-store-bucket (synpixel `35d6820`) | none: many small values in one key | — | — | — | — |
| `@rbxts/profilestore-with-accesses` 1.0.4 | ProfileStore's, bundled | — | — | — | adds a signal on each read of the data |
| MockDataStoreService (buildthomas `c428562`) | an offline stand-in for tests, with the budgets and throttles | — | — | — | — |
| Lyra (paradoxum-games `e8927a9`) | a MemoryStore hash map, `lyra/locks`, apart from the value | retried for a while, then an error | the entry's own expiry, 90 s, refreshed every 60 s | 300 s, if changed | yes |
| KeepBlox (XopoIII `82309e9`) | ProfileStore's lock in the value (it reads and writes ProfileStore's records), and a MemoryStore entry per server, beaten every 4 s with snapshots of its open profiles | asked to let go | when the owner's beat stops | the beat carries the changes; writes to the key spaced out | yes, and a request queue |
| geode (qvyra `d7a70ad`) | a lease in the value | asked to let go, over MessagingService | 300 s (`leaseTimeout`) | 60 s | yes, a scheduler |
| Scribe (ericplane `e9c81f2`) | ProfileStore's, which it wraps | ProfileStore's | ProfileStore's | ProfileStore's | ProfileStore's |
| rbx-persist (synpixel `c0b9bf8`, a fork of lukadev `35b0964`) | the value's `lockId` | asked to let go | 30 min (`DEAD_LOCK_DURATION`) | 30 s, spread over the period | yes |
| quicksave (evaera's, in OverHash's typings `8a3ce46`) | the value's `lockId` and `lockedAt` | an error | 5 min after the last write (`LOCK_EXPIRE`); nothing refreshes it | none: each `set` writes, at most every 7 s | a retry layer |
| skilift (alicesaidhi `d8068c6`) | none: lockless, with transactions across keys | — | — | 15 s | yes |
| dataforge (PepeElToro41 `c3f13f7`) | both kinds: session-locked profiles, and lockless ones | — | — | 30 s | yes |
| silo (ablacksock `6d7f94f`) | none per session: each write goes through a journal that locks the keys of one transaction | — | — | none: every update writes | yes |
| Mailroom (Matthew1177 `a647534`) | none per session: snapshots, and transactions locked inside one server | — | — | none: every change writes | no |
| Ledger (XoifaiI `133e33b`) | none: changes are named ops a reducer checks on every server | — | — | reads the key again on a timer (every 2 min here) | yes, with a breaker |
| DataStore (Praxis, MiaGobble `2e1d721`) | none: `Load` and `Save` | — | — | by the caller | 5 tries, 1 s apart |
| spaceship (wireofparadise `b9df5f3`) | none: `Select` and `Update` | — | — | by the caller | a set delay |
| HeatUp (boatbomber `f2d83fd`) | none: each value at a new key, its hash; the latest key kept in a MemoryStore sorted map | — | — | the MemoryStore map copied to the data store every 7 to 10 s | no |

`money-laundering-games/promisify-datastore` is in the scan's list but has no repository or npm package left to read.

What each says, at its source:

- Roblox's guide: "it is imperative that no more than one server is able to load a player's data into memory" ([player-data-purchasing.md](https://github.com/Roblox/creator-docs/blob/f1ece7c/content/en-us/cloud-services/data-stores/player-data-purchasing.md), "Session locking"). The lock goes in the key's metadata "inside the same `UpdateAsync()` call" that reads it; a save checks that the lock is still its own, since "another server could still have replaced and removed a lock". Every request goes through `UpdateAsync`, and an abandoned write returns `nil` from the callback. "To maintain the lock on a key, you must regularly access it", which the autosave does. Autosave: "Offset each player's first save by a random duration within the interval." Retries: "Process data store retries in order for each key. An older request that retries after a newer request succeeds can overwrite newer data" ([best-practices.md](https://github.com/Roblox/creator-docs/blob/f1ece7c/content/en-us/cloud-services/data-stores/best-practices.md), "Retry transient failures"), with exponential backoff and jitter, and no retry for "errors caused by invalid requests". A failed write "does not always guarantee that the backend write did not occur" ([error-codes-and-limits.md](https://github.com/Roblox/creator-docs/blob/f1ece7c/content/en-us/cloud-services/data-stores/error-codes-and-limits.md), "Error code reference"). Codes 101 to 107 are bad requests, 403 is Studio without API access, 401 and 402 a server shutting down, 511 to 513 bad metadata or user IDs.
- ProfileStore: `SESSION_STEAL = 40`, `ASSUME_DEAD = 630`, `AUTO_SAVE_PERIOD = 300`, `LOAD_REPEAT_PERIOD = 10` ([ProfileStore.luau#L170](https://github.com/MadStudioRoblox/ProfileStore/blob/45c9847cbcf1fc260369c50eb335aba7c35aecdd/ProfileStore.luau#L170)). `Profile:Reconcile()` fills missing keys from a template ([#L1086](https://github.com/MadStudioRoblox/ProfileStore/blob/45c9847cbcf1fc260369c50eb335aba7c35aecdd/ProfileStore.luau#L1086)). ProfileService before it: "As of writing, os.time() is not completely reliable, so we can only assume session locks are dead after a significant amount of time" ([ProfileService.lua](https://github.com/MadStudioRoblox/ProfileService/blob/d736800444eda6bf75b18397f77dfb2c8f31f60f/ProfileService.lua), `SETTINGS`).
- Lapis: the lock is a GUID in the value ([Collection.luau#L65](https://github.com/nezuo/lapis/blob/57a8a66ba7d80c85ce9458c4d9df461fd4711d51/src/Collection.luau#L65)), expired after `LOCK_EXPIRE = 30 * 60` ([#L10](https://github.com/nezuo/lapis/blob/57a8a66ba7d80c85ce9458c4d9df461fd4711d51/src/Collection.luau#L10)); each save checks `value.lockId ~= self.lockId` ([Document.luau#L157](https://github.com/nezuo/lapis/blob/57a8a66ba7d80c85ce9458c4d9df461fd4711d51/src/Document.luau#L157)). Its README says it is no longer maintained.
- DocumentService: `SESSION_EXPIRE_TIME = 600`, `AUTOSAVE_INTERVAL = 150` ([Document.luau#L10](https://github.com/anthony0br/DocumentService/blob/9984256b7e350c544cd225fd873263ddcd852589/src/Document.luau#L10)); retries wait `initialWait * 2^(i-1) + math.random(0, 1)` ([Retry.luau](https://github.com/anthony0br/DocumentService/blob/9984256b7e350c544cd225fd873263ddcd852589/src/Retry.luau)).
- keyForm: a lock is taken when "Not locked", "Locked, expired", or expired and its own, with `os.time() - lockTimestamp >= 60` ([store/init.luau#L84](https://github.com/ffrostflame/keyForm/blob/8302281e57acff136dde52704f9f7b0352cc15e8/src/store/init.luau#L84)); a write waits for `GetRequestBudgetForRequestType` ([budget.luau](https://github.com/ffrostflame/keyForm/blob/8302281e57acff136dde52704f9f7b0352cc15e8/src/budget.luau)).
- Suphi's: the lock is a MemoryStore entry that expires on its own, `UpdateAsync(..., lockInterval * lockAttempts + 30)` ([init.lua#L458](https://github.com/AhdLibya/suphi-datastore/blob/c9745b34e44955b5b731cb96d74ab7e1443a83be/src/init.lua#L453)), so a crashed server's lock ends without any clock. It costs a MemoryStore request beside each data store request.
- keyForm: the store module steps every store on `PostSimulation`, but the list it steps, `local stores = {}`, is never added to ([store/init.luau#L27](https://github.com/ffrostflame/keyForm/blob/8302281e57acff136dde52704f9f7b0352cc15e8/src/store/init.luau#L27), [#L186](https://github.com/ffrostflame/keyForm/blob/8302281e57acff136dde52704f9f7b0352cc15e8/src/store/init.luau#L186)), so the autosave never runs, and the 60 s lock is never refreshed. The run below agrees: two requests in twelve minutes, the load and the unlock. After a minute any other server can take the player.
- quicksave: `LOCK_EXPIRE = 60 * 5`, `WRITE_MAX_INTERVAL = 7` ([LockSession.lua#L8](https://github.com/OverHash/Roblox-TS-Libraries/blob/8a3ce46001a2f7e1b0390749b5bdd15f509a9d57/quicksave/src/Quicksave/Layers/AccessLayer/LockSession.lua#L8)). Each write sets `lockedAt`; nothing else does, so a player who changes nothing for five minutes can be loaded by a second server.
- Lyra: `LOCK_REFRESH_INTERVAL_SECONDS = 60`, `LOCK_DURATION_SECONDS = 90`, `AUTOSAVE_INTERVAL_SECONDS = 5 * 60` ([Constants.luau#L41](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/Constants.luau#L41)).
- KeepBlox: "Each server keeps one entry, `KB_servers[<JobId>]`, rewritten every `heartbeat`" ([Lease.luau](https://github.com/XopoIII/KeepBlox/blob/82309e9c1fe6eaa38a95dda2e49dfc8ebfd35dc0/src/Lease.luau)), `heartbeat = 4` ([Config.luau#L92](https://github.com/XopoIII/KeepBlox/blob/82309e9c1fe6eaa38a95dda2e49dfc8ebfd35dc0/src/Config.luau#L92)). The beat is per server, not per player, so its cost does not grow with players.
- geode: `autosaveInterval = 60`, `leaseTimeout = 300` ([Sapphire/ProfileStore.luau#L213](https://github.com/qvyra/geode/blob/d7a70addf52c111070e4a03eb6bc170e85fbaf88/src/Sapphire/ProfileStore.luau#L213)).
- skilift: `AUTOSAVE_DELAY = 15` ([session.luau#L12](https://github.com/alicesaidhi/skilift/blob/d8068c68b6be4b3c6302e12dfc59cfea5a8004c7/src/session.luau#L12)). Its README: "Skilift is no longer maintained", and "Session locks are from my experience more practical to work with".
- Ledger, in its README: "A session lock serializes writers. A validating fold makes the invalid state unreachable". It types its stores with Luau's explicit instantiation, `Ledger.New<<PlayerData, PlayerOps>>({...})`.
- HeatUp copies its whole MemoryStore map into the data store every 7 to 10 s, `task.wait(6 + math.random(100,400)/100)` ([init.lua#L121](https://github.com/boatbomber/HeatUp/blob/f2d83fdf724e19cce3111693cc868b44139a47bd/src/init.lua#L121)), so the writes it saves on one key it spends on another.
- DataStore2 saves on leave and on close only: a server that crashes loses the whole session. Each save is two `SetAsync`s, the value at a new key and its number in an ordered store ([OrderedBackups.lua](https://github.com/osyrisrblx/rbx-datastore2/blob/e22987d74c736820f4b82f33458fdb4d305874e4/src/SavingMethods/OrderedBackups.lua)).
- DocumentService's head, `9984256`, no longer parses: `Signal.new<OpenResult<T>>()` is an error in Luau 0.750 and on Roblox, "Expected identifier when parsing expression, got '>'" (checked by a Luau execution task on the test place, 2026-12-14). Explicit type arguments need `<<T>>`. The run below uses `1d3d70d`, the commit before its rewrite began on 2026-09-07.

What the locking libraries agree on: one `UpdateAsync` both reads and locks; every save checks the lock is still its own and gives up if not; the autosave keeps the lock fresh; a lock no one has touched for long is taken over. They differ on where the lock lives (the value, the metadata, a MemoryStore) and how long a waiting server waits (40 s to 30 min, or not at all). Seven libraries take no lock at all: four of them (skilift, Ledger, silo, Mailroom) make each change safe on its own instead, through transactions or ops; three (Praxis's, spaceship, HeatUp) leave it to the game. skilift's author, after building the lockless way, went back to locks.

### Speed

One player, twelve minutes, the same session for every library ([bench/saving.out](bench/saving.out), 2026-12-14). Every library kept the change.

| Library | Requests | Of which | Why | Kept the change |
|---|---:|---|---|---|
| DataStore (Praxis) | 2 | GetAsync 1, SetAsync 1 | load, and the save the driver asks for | yes |
| EliteDataStoreService | 2 | UpdateAsync 2 | load, and the save the driver asks for | yes |
| keyForm | 2 | UpdateAsync 2 | load and unlock; its autosave never runs | yes |
| Mailroom | 2 | GetAsync 1, UpdateAsync 1 | load, and the write of the change | yes |
| quicksave (OverHash) | 2 | UpdateAsync 2 | load, and the write of the change; nothing keeps the lock | yes |
| spaceship | 2 | GetAsync 1, UpdateAsync 1 | load, and the update the driver asks for | yes |
| DataStore2 (osyrisrblx) | 3 | GetSortedAsync 1, SetAsync 2 | load (the ordered store), and one save on leave: two writes | yes |
| ProfileStore | 3 | UpdateAsync 3 | load, an autosave every 300 s, release | yes |
| ProfileStore2 | 3 | UpdateAsync 3 | the same as ProfileStore | yes |
| Scribe | 3 | UpdateAsync 3 | ProfileStore's | yes |
| Lapis | 4 | UpdateAsync 4 | load, an autosave every 300 s, close | yes |
| Lapis (sasial-dev) | 4 | UpdateAsync 4 | the same as Lapis | yes |
| DocumentService | 5 | UpdateAsync 5 | load, an autosave every 150 s, close | yes |
| DocumentService (christopher-buss) | 5 | UpdateAsync 5 | the same as DocumentService | yes |
| silo | 7 | GetAsync 2, UpdateAsync 5 | every update writes, through its journal | yes |
| Ledger | 8 | GetAsync 6, UpdateAsync 2 | reads the key again every 2 min | yes |
| geode | 13 | MemoryStore 1, PublishAsync 1, UpdateAsync 11 | autosave every 60 s; a message to ask other servers to let go | yes |
| Lyra | 13 | GetAsync 1, MemoryStore 11, SetAsync 1 | a lock refresh a minute in MemoryStore, one autosave at 5 min | yes |
| dataforge | 21 | UpdateAsync 21 | autosave every 30 s | yes |
| ProfileService | 21 | UpdateAsync 21 | autosave every 30 s | yes |
| rbx-persist | 22 | UpdateAsync 22 | autosave every 30 s | yes |
| Suphi's DataStore | 33 | GetAsync 1, MemoryStore 12, SetAsync 20 | a save every 30 s, and a MemoryStore lock refresh every minute | yes |
| skilift | 41 | UpdateAsync 41 | autosave every 15 s | yes |
| HeatUp | 178 | GetAsync 2, MemoryStore 89, SetAsync 87 | its MemoryStore map read and copied to the data store every 7 to 10 s | yes |
| KeepBlox | 178 | MemoryStore 175, UpdateAsync 3 | a MemoryStore beat every 4 s, per server | yes |

How to read it. A request every 30 s for each player, as ProfileService, dataforge and rbx-persist make, is 2 of a server's 100 reads and 100 writes a minute with one player, and 2 of 2,060 with fifty: no single server runs short. What adds up is the experience's budget, 300 + 20 × players writes a minute across all its servers: an autosave every 30 s is 2 of each player's 20, one every 300 s is 0.2. The MemoryStore requests of Lyra, Suphi's and KeepBlox come from a budget of their own.

HeatUp is the exception, by its code: its map is one MemoryStore sorted map, which Roblox shares "across servers" ([memory-stores/index.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/memory-stores/index.md)), and every server copies every key in it, its own players' and every other server's, every 7 to 10 s. With 1,000 players in 100 servers that is about 700,000 writes a minute against the experience's 20,300.

Load time is not compared: off Roblox every load is one or two requests, and the stand-in gives each 0.1 s. Lapis, keyForm and DataStore2 take 0.6 s because each waits on its own timer before the first request.

### Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders; bug fixes are commits whose message says fix; npm downloads are the last month's.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | 1,899 | 0 | Apache-2.0 | 2025-07-31 | 0 | 4 | 1 of 29 | no |  |  |
| [MadStudioRoblox/ProfileService](https://github.com/MadStudioRoblox/ProfileService) | 2,351 | 0 | Apache-2.0 | 2024-10-13 | 0 | 3 | 12 of 144 | no | no longer supported |  |
| [Distracted-Games/ProfileStore2](https://github.com/Distracted-Games/ProfileStore2) | 3,461 | 455 | Apache-2.0 | 2026-11-06 | 19 | 2 | 8 of 28 | none |  |  |
| [nezuo/lapis](https://github.com/nezuo/lapis) | 1,057 | 1,510 | MIT | 2026-12-11 | 6 | 6 | 11 of 157 | none |  |  |
| [sasial-dev/lapis](https://github.com/sasial-dev/lapis) | 428 | 843 | MIT | 2025-02-07 | 0 | 9 | 4 of 179 | none |  | 3,698 |
| [anthony0br/DocumentService](https://github.com/anthony0br/DocumentService) | 2,004 | 2,259 | MIT | 2026-09-07 | 23 | 13 | 79 of 374 | no |  |  |
| [christopher-buss/document-service](https://github.com/christopher-buss/document-service) | 1,752 | 2,347 | MIT | 2025-03-02 | 0 | 9 | 8 of 362 | no |  | 49 |
| [ffrostflame/keyForm](https://github.com/ffrostflame/keyForm) | 690 | 31 | MIT | 2024-07-25 | 0 | 2 | 4 of 24 | none |  |  |
| [AhdLibya/suphi-datastore](https://github.com/AhdLibya/suphi-datastore) | 1,108 | 0 | ISC | 2023-06-24 | 0 | 1 | 2 of 4 | none |  | 72 |
| [Elentium/EliteDataStoreService-REWORK-](https://github.com/Elentium/EliteDataStoreService-REWORK-) | 3,259 | 1,157 | Apache-2.0 | 2026-08-06 | 18 | 1 | 3 of 18 | none |  |  |
| [paradoxum-games/lyra](https://github.com/paradoxum-games/lyra) | 1,506 | 0 | MIT | 2026-03-25 | 5 | 8 | 0 of 541 | no |  |  |
| [6ixfalls/rbxts-lyra](https://github.com/6ixfalls/rbxts-lyra) | 3,817 | 5,694 | MIT | 2026-05-11 | 9 | 10 | 108 of 563 | no | not maintained | 894 |
| [ablacksock/silo](https://github.com/ablacksock/silo) | 3,289 | 1,097 | MIT | 2026-11-30 | 33 | 2 | 1 of 33 | yes |  |  |
| [alicesaidhi/skilift](https://github.com/alicesaidhi/skilift) | 2,944 | 1,087 | MIT | 2026-03-02 | 3 | 5 | 21 of 118 | yes | no longer maintained |  |
| [ericplane/Scribe](https://github.com/ericplane/Scribe) | 34,424 | 82,322 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes |  |  |
| [Matthew1177/Mailroom](https://github.com/Matthew1177/Mailroom) | 828 | 0 | MPL-2.0 | 2024-12-17 | 0 | 1 | 10 of 36 | none |  |  |
| [DataStore (Praxis)](https://github.com/MiaGobble/Praxis/tree/2e1d721e01/src/Packages/DataStore) (`src/Packages/DataStore`) | 178 | 0 | MIT | 2026-09-18 | 7 | 3 | 3 of 7 | no |  |  |
| [PepeElToro41/dataforge](https://github.com/PepeElToro41/dataforge) | 2,968 | 4,853 | MIT | 2026-10-25 | 20 | 3 | 4 of 19 | no |  |  |
| [qvyra/geode](https://github.com/qvyra/geode) | 16,531 | 17,859 | MIT | 2026-11-25 | 302 | 2 | 36 of 302 | yes |  | 1,068 |
| [XoifaiI/Ledger](https://github.com/XoifaiI/Ledger) | 41,351 | 112 | MIT | 2026-11-10 | 155 | 1 | 14 of 150 | none |  |  |
| [XopoIII/KeepBlox](https://github.com/XopoIII/KeepBlox) | 8,497 | 21,899 | MIT | 2026-12-14 | 209 | 3 | 6 of 143 | yes |  |  |
| [wireofparadise/spaceship](https://github.com/wireofparadise/spaceship) | 178 | 0 | MIT | 2026-05-09 | 60 | 1 | 5 of 55 | no |  | 39 |
| [Layfate/Strata](https://github.com/Layfate/Strata) | 1,029 | 511 | MIT | 2026-11-29 | 2 | 1 | 0 of 2 | yes |  |  |
| [boatbomber/HeatUp](https://github.com/boatbomber/HeatUp) | 99 | 0 | MIT | 2022-12-21 | 0 | 2 | 1 of 9 | none |  | 31 |
| [synpixel/data-store-bucket](https://github.com/synpixel/data-store-bucket) | 138 | 0 | MIT | 2024-04-25 | 0 | 2 | 1 of 12 | none |  |  |
| [quicksave](https://github.com/OverHash/Roblox-TS-Libraries/tree/8a3ce46001/quicksave) (`quicksave`) | 4,302 | 0 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2021-02-28 | 0 | 1 | 0 of 1 | none | archived | 10,753 |
| [SessionStore (Moonlets)](https://github.com/ImAvafe/Moonlets/tree/a2f46c2cfb/modules/SessionStore) (`modules/SessionStore`) | 58 | 0 | MIT | 2025-01-17 | 0 | 1 | 1 of 4 | no |  |  |
| [artzified/Muon](https://github.com/artzified/Muon) | 308 | 0 | MIT | 2025-01-12 | 0 | 1 | 3 of 23 | none |  | 65 |
| [Bytebit-Org/roblox-PlayerStatistics](https://github.com/Bytebit-Org/roblox-PlayerStatistics) | 423 | 631 | MIT | 2022-03-21 | 0 | 1 | 0 of 28 | yes |  | 148 |
| [Quamatic/rbxts-profile-store](https://github.com/Quamatic/rbxts-profile-store) | 1,468 | 0 | Apache-2.0 | 2024-11-23 | 0 | 2 | 0 of 6 | none |  | 5,434 |
| [Milo123459/rbxts-greenwich](https://github.com/Milo123459/rbxts-greenwich) | 141 | 0 | MIT | 2022-01-14 | 0 | 1 | 5 of 16 | none |  | 81 |
| [osyrisrblx/rbx-datastore2](https://github.com/osyrisrblx/rbx-datastore2) | 1,524 | 0 | None; package.json says ISC | 2021-06-23 | 0 | 4 | 2 of 28 | none |  | 103 |
| [buildthomas/MockDataStoreService](https://github.com/buildthomas/MockDataStoreService) | 1,615 | 2,509 | Apache-2.0 | 2023-03-18 | 0 | 8 | 36 of 172 | no |  |  |
| [VernandoGames/MockDataStoreService](https://github.com/VernandoGames/MockDataStoreService) | 0 | 0 | None; package.json says MIT | 2021-10-06 | 0 | 2 | 0 of 27 | no |  | 88 |
| [Grunionnn/DataService](https://github.com/Grunionnn/DataService) | 1,009 | 0 | None; wally.toml says MIT | 2026-07-15 | 2 | 1 | 0 of 2 | none |  |  |
| [jackdotink/drop](https://github.com/jackdotink/drop) | 1,054 | 0 | none found | 2026-04-03 | 34 | 4 | 7 of 33 | no |  |  |
| [lukadev-0/rbx-persist](https://github.com/lukadev-0/rbx-persist) | 493 | 0 | None; wally.toml says MIT | 2023-07-08 | 0 | 1 | 1 of 5 | none |  |  |
| [synpixel/rbx-persist](https://github.com/synpixel/rbx-persist) | 731 | 0 | None; package.json says ISC | 2023-07-25 | 0 | 2 | 12 of 16 | none |  | 91 |
| [NotKisoMomo/Keep](https://github.com/NotKisoMomo/Keep) | 0 | 0 | None | 2026-05-10 | 10 | 1 | 0 of 10 | none |  |  |
| [ilk-123/Vistage](https://github.com/ilk-123/Vistage) | 0 | 0 | MIT | 2026-10-25 | 3 | 1 | 0 of 3 | none |  |  |
| [Wharkk/titanium](https://github.com/Wharkk/titanium) | 0 | 0 | MIT | 2026-02-11 | 26 | 1 | 0 of 26 | none |  |  |
| [pyseph/DataScope](https://github.com/pyseph/DataScope) | 18,149 | 0 | None; wally.toml says GPL-3.0 | 2026-07-21 | 25 | 3 | 3 of 23 | none |  |  |
| [this-fifo/DataStoria](https://github.com/this-fifo/DataStoria) | 0 | 0 | Apache-2.0 | 2026-03-19 | 17 | 1 | 0 of 17 | none |  |  |
| [@rbxts/database](https://www.npmjs.com/package/@rbxts/database) | npm only | | | 2026-10-29 (1.0.2) | | | | |  | 82 |
| [@rbxts/datastore-promises](https://www.npmjs.com/package/@rbxts/datastore-promises) | npm only | | | 2023-10-01 (0.1.4) | | | | |  | 70 |
| [@rbxts/lapis-mockdatastore](https://www.npmjs.com/package/@rbxts/lapis-mockdatastore) | npm only | | | 2024-11-03 (0.3.7) | | | | |  | 2,759 |
| [@rbxts/mockdatastore](https://www.npmjs.com/package/@rbxts/mockdatastore) | npm only | | | 2025-06-27 (0.0.2) | | | | |  | 47 |
| [@rbxts/profilestore-with-accesses](https://www.npmjs.com/package/@rbxts/profilestore-with-accesses) | npm only | | | 2025-12-31 (1.0.4) | | | | | deprecated on npm | 42 |
| [@rbxts/rblxdatastore](https://www.npmjs.com/package/@rbxts/rblxdatastore) | npm only | | | 2025-12-04 (0.1.1-beta.2) | | | | |  | 48 |
| [@rbxts/rbx-profileservice-plus](https://www.npmjs.com/package/@rbxts/rbx-profileservice-plus) | npm only | | | 2025-09-15 (4.0.2) | | | | |  | 128 |
| [@rbxts/slotted-data-manager](https://www.npmjs.com/package/@rbxts/slotted-data-manager) | npm only | | | 2022-04-06 (1.0.1) | | | | |  | 47 |
| [@rbxts/default](https://www.npmjs.com/package/@rbxts/default) | npm only | | | 2026-02-18 (1.0.0) | | | | |  | 23 |
| [cipharius/msgpack-luau](https://github.com/cipharius/msgpack-luau) | 702 | 506 | MIT | 2025-07-17 | 0 | 4 | 8 of 75 | none |  |  |
| [DarkGamerRoblox/Pancakes](https://github.com/DarkGamerRoblox/Pancakes) | 8,957 | 0 | MIT | 2026-09-28 | 15 | 2 | 0 of 15 | none |  |  |
| [Data-Oriented-House/Squash](https://github.com/Data-Oriented-House/Squash) | 2,393 | 758 | MIT | 2026-01-03 | 3 | 11 | 24 of 320 | none |  |  |
| [hugodzibetti/lattice](https://github.com/hugodzibetti/lattice) | 5,189 | 4,770 | None; pesde.toml says MIT | 2026-07-10 | 135 | 2 | 15 of 102 | none |  |  |
| [OphidieDev/MInstance](https://github.com/OphidieDev/MInstance) | 4,756 | 0 | MIT | 2026-03-22 | 23 | 3 | 6 of 48 | none |  | 43 |
| [regginator/LuaEncode](https://github.com/regginator/LuaEncode) | 632 | 345 | MIT | 2026-03-10 | 2 | 7 | 32 of 186 | none |  |  |

Run in the session above: the first 26 rows but rbxts-lyra (a fork of Lyra with typings, most files unchanged), Strata (schemas and migrations, pain 22) and data-store-bucket (many small values in one key, not a session); and DataStore2 and synpixel's rbx-persist further down. Not run, and why:

- No license at all, so only counted: drop, Keep.
- A license only in the package manifest: DataService (a wrapper around ProfileStore, with networking from a package the repository does not hold), lukadev's rbx-persist (run as synpixel's fork). quicksave and DataStore2 declare theirs the same way and were run, since npm and Wally publish them under it.
- Not a session library: Moonlets' SessionStore (in memory, no data store), Muon (a MemoryStore wrapper), PlayerStatistics (statistics, on a data store the game gives it), `@rbxts/default` (default values), DataScope and DataStoria (editors for a data store's keys).
- Stand-ins for tests: buildthomas's and VernandoGames' MockDataStoreService, `@rbxts/lapis-mockdatastore`, `@rbxts/mockdatastore`.
- TypeScript typings or thin wrappers of a library run above: Quamatic's rbxts-profile-store, greenwich, profilestore-with-accesses, rbx-profileservice-plus, rblxdatastore, database, slotted-data-manager, datastore-promises.
- Nothing to run: Vistage and titanium hold no Luau source at the commit read.
- Serializers, for pain 23: msgpack-luau, Pancakes, Squash, lattice, MInstance, LuaEncode. They turn values into strings or buffers and are timed with the remotes (pains 13 and 16), where the same serializers carry values over the network.

So: ProfileStore costs least of the libraries that lock and keep the lock fresh, with ProfileStore2, Scribe, Lapis and DocumentService close behind. ProfileStore has no tests in its repository; Lapis and DocumentService have more test lines than code. KeepBlox, geode and Scribe run their tests in CI and had 100 to 300 commits in the last year; Ledger had 155, with no CI. Two read as safe and are not: keyForm, whose lock lapses after a minute, and quicksave, after five idle minutes.

## Pain 22: changing a save's shape

| Library | A missing field | A field no longer used | A changed field | An older server meets newer data |
|---|---|---|---|---|
| ProfileStore, ProfileService | `Reconcile()` copies it from the template, on request | kept | by hand | loads it, keeps the unknown keys |
| Lapis | from the default data | kept | `migrations`, a list of functions, one per version | refused, unless every newer migration says `backwardsCompatible` ([Migration.luau](https://github.com/nezuo/lapis/blob/57a8a66ba7d80c85ce9458c4d9df461fd4711d51/src/Migration.luau)) |
| DocumentService | a `check` function the game writes | — | migrations "after Lapis" | refused |
| Suphi's | `Reconcile` from a template ([init.lua#L613](https://github.com/AhdLibya/suphi-datastore/blob/c9745b34e44955b5b731cb96d74ab7e1443a83be/src/init.lua#L612)) | kept | by hand | loads it |
| Roblox's guide | — | — | — | — |
| Lyra | from the template | kept | named steps (`makeAddFieldsStep`, `makeTransformStep`); the save keeps the names applied ([Migrations.luau](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/Migrations.luau)) | no check found |
| silo | from the schema's default, and the value checked against its shape | — | `schema:migration(f)`, numbered by place | an error, "record data uses a newer schema version" ([record.luau#L32](https://github.com/ablacksock/silo/blob/6d7f94f405799ed0fe178ebb55c12dde9328da22/src/storage/record.luau#L32)) |
| Strata | from the schema | — | `migrations[n]` turns version n into n + 1; a gap is an error when the server starts | refused, `NewerVersion` ([Versioned.luau](https://github.com/Layfate/Strata/blob/1a9faed7299326658281cf5b73eba6fdd1fd0367/src/Versioned.luau)) |
| dataforge | from the template | — | a list of migrations, counted in the save | refused: "was written by a newer server" ([errors.luau#L97](https://github.com/PepeElToro41/dataforge/blob/c3f13f70ba712e3e639e7d271d75cfbb56bd97a4/src/errors.luau#L97)) |
| KeepBlox | deep defaults from the template | — | numbered migrations, each `{ up, down }` | refused, `newerSchema` ([Migrate.luau#L108](https://github.com/XopoIII/KeepBlox/blob/82309e9c1fe6eaa38a95dda2e49dfc8ebfd35dc0/src/Migrate.luau#L108)); a new release can go on writing the older form (`writeVersion`, by each `down`), "so the release before reads everything, renames included" |
| geode, Scribe | from the template | kept, even when a newer template wrote it | migrations | loads it and keeps what it does not know |
| spaceship | — | — | a list of functions; the version is kept in the key's metadata ([Collection.luau#L88](https://github.com/wireofparadise/spaceship/blob/b9df5f364cc42dc37c7976b4ae66efefa8857e8e/lib/Collection.luau#L88)) | no check found |
| skilift, quicksave | from the default data | — | a list of functions, counted in the save | no check found |

So no library checks a save's shape against the game's own type: each fills what is missing from a template, and silo and Strata check the value against a schema written beside the type. Nine count their migrations by place in a list, and Lyra names them. Six refuse data a newer server wrote (Lapis, DocumentService, silo, Strata, dataforge, KeepBlox); KeepBlox alone lets a new release go on writing the old form, so a rollback still reads it. None notices a renamed field: the old value is ignored and the new one starts from its default.

## Pain 23: values a data store cannot hold

A data store holds JSON: numbers, strings, booleans, arrays and string-keyed tables. DocumentService's `assertStorable` lists what fails: NaN, mixed or gapped number keys, keys that are not strings or numbers, cycles, userdata ("Vectors" among them), functions, metatables, threads, and strings that are not UTF-8 ([SaveUtil.luau#L40](https://github.com/anthony0br/DocumentService/blob/9984256b7e350c544cd225fd873263ddcd852589/src/SaveUtil.luau#L40)). Suphi's writes numbers, strings, booleans and tables into its own compressed string format, and nothing else ([init.lua#L624](https://github.com/AhdLibya/suphi-datastore/blob/c9745b34e44955b5b731cb96d74ab7e1443a83be/src/init.lua#L622)). Four saving libraries convert Roblox's values; the first read of this note missed them and said none did.

| Library | Converts | Into | How a field says so |
|---|---|---|---|
| geode | `Vector3`, `Vector2`, `CFrame`, `Color3`, `UDim2`, `DateTime`, `BrickColor`, `EnumItem`, and codecs the game adds | numbers in the JSON, by a schema ([Obsidian/Codecs.luau](https://github.com/qvyra/geode/blob/d7a70addf52c111070e4a03eb6bc170e85fbaf88/src/Obsidian/Codecs.luau)) | a schema written beside the template |
| silo | 41 types, from `Axes` to `Vector3int16`, `CFrame`, `Color3`, `NumberSequence`, `TweenInfo` among them ([serdes/datatypes.luau](https://github.com/ablacksock/silo/blob/6d7f94f405799ed0fe178ebb55c12dde9328da22/src/backends/roblox/shared/serdes/datatypes.luau)) | tables of numbers | by the value's type, when it is saved |
| Scribe | 19 types, `Vector3`, `CFrame`, `Color3`, `UDim2`, `NumberSequence`, `Font` among them | a buffer of f32s; its codec says data stores keep a buffer as base64, "about 4/3 of the raw size" ([Internal/Datatypes.luau](https://github.com/ericplane/Scribe/blob/e9c81f2383fa7bdfa6dbb1b2c0a747f87f5c5e26/src/Internal/Datatypes.luau)) | declared fields, `Scribe.Vector3`, `Scribe.CFrame` |
| DataStore (Praxis) | `Vector3`, `Vector2`, `CFrame`, `Color3`, `UDim`, `UDim2`, `Rect`, `NumberRange`, `DateTime` | a buffer, through Praxis's `SerDes` | by the value's type |

None of them saves an Instance. All four need the game to name the type a second time (a schema, a declared field) or decide at run time from the value. Roblox's `SerializationService:SerializeValue` converts to a buffer too, in every script since 2026-12-16, and is not yet compared here ([platform/roblox.md](../platform/roblox.md), "Serialization"). The serializers in the collection that are not saving libraries (msgpack-luau, Pancakes, Squash, lattice, MInstance, LuaEncode) are compared with the remotes, pains 13 and 16.
