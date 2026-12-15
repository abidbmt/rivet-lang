# State every client sees: every library in the collection

Read 2026-12-14 for game 17 and `synced var` (pain 40, with 12 and 14). The 34 projects `remotes.md` lists under "State replication", plus Charm's `charm-sync` and Reflex's broadcaster, which `screens.md` timed as stores but not as replication. Each read at the commit `remotes.md` names, or the npm version; copies of another are counted with it. What each sends, when, to whom, and what a player who joins gets, from its server code. Six of them are timed on real Roblox beside `synced var` (2026-12-15): see "Speed" at the end.

## What they agree on

- **A player who joins gets a snapshot.** Every one read here that sends to clients itself.
- **Many changes in one moment send once.** Most batch: once a frame on `Heartbeat` (Charm, Reflex, Mirror, gamestate, Praxis, RemoteTable-Light, the ECS ones), or at the end of the moment with `task.defer` (Replion, DataStream). Replica, its copies, ReplicaService and Plums send every set at once, one remote call per change per player.
- **Only what changed goes.** The ones that send state send a path and its new value (Replica, Mirror, DataStream, wispr, Replion, ReplicatedRegistry2) or a diff of the whole (Charm, Scribe, Praxis, gamestate). None sends the whole value again by default.
- **To everyone, or to chosen players.** Replica, Mirror, DataStream and Replion take a list of players; Charm and Reflex a function per player; duplecs and replecs a filter per entity and component.
- **Named by a string.** Every Luau one names its state by a string or token both sides must spell the same; a misspelling waits forever or never fires (`remotes.md`). Only the roblox-ts ones are typed, through a shared interface.
- **Nobody checks what arrives.** The client trusts the server's tables; only Scribe and syncee read them by a schema, to pack them.

## Each one

| Project | What a game writes | What goes, when | To whom; a joiner |
|---|---|---|---|
| MadStudioRoblox/Replica (`9cae236`); copies OphidieDev/Replica, KyleHercegg/replica, 6ixfalls/rbxts-mad-replica (typings) | `Replica.New{Token, Data}`, `replica:Set({"path"}, v)`, `TableInsert`, `Write(fn)` | each call at once: the path and value, one `FireClient` per player | all or `Subscribe(player)`; ready players request the whole data |
| Mixu78/replicaservice-typings (ReplicaService) | as Replica, older: `SetValue`, `ArrayInsert` | each call at once | as Replica |
| wrello/Plums | Replica's shape, with server-side events | each call at once, tables serialized | all or chosen; non-ready clients handled |
| GamingGuy84/Flux | a proxy over Replica, `:Batch(fn)` | Replica's sends; `Batch` groups them | Replica's |
| Synvasive/Mirror | Replica's API, over Blink | changed paths, once a frame, last write wins, buffers, strings interned | all or chosen; a full snapshot on load |
| Stratiz/DataStream | `MakeStream(name, data, {Targets})`, then plain writes `data.Coins += 10` | patches, flushed by `task.defer` | Targets; a snapshot on join |
| @rbxts/replion | `Replion.new{Channel, Data, ReplicateTo}`, `:Set(path, v)` | path sets, flushed by `task.defer`; a set in a list's row is lost on the way (see Speed) | a player, all, or a list |
| littensy/charm (charm-sync) | `server({atoms})`, the game's own remote in `syncer.connect` | a diff of each atom against what was synced, every `interval` on Heartbeat (0: each frame) | per player, the atoms it is given; `hydrate(player)` |
| littensy/reflex (broadcaster) | `createBroadcaster{producers, dispatch}` | the actions dispatched, each `dispatchRate` (each frame); a full hydrate every 60 s | `beforeDispatch(player, action)` filters |
| MelonBytes-Studio/sweet-charm | Charm atoms with a syncer | Charm's | Charm's |
| @rbxts/shared-classes-reflex, Tesmi-Develop/shared-component-flamework, @rbxts/flamework-shared-components-react, Tesmi-Devlop/shared-class | classes and components whose state Reflex or a Flamework decorator syncs | Reflex's or the decorator's dispatches | not traced further |
| Venignuss/gamestate | `GameState.Round.TimeRemaining(120)`: paths that build themselves | changed paths, once a frame on Heartbeat | all; clients may write back, checked |
| SawcyD/wispr | `WisprToken.create("player.stats")`, `patchNode` | a snapshot, then versioned patches, out-of-order ones handled | per token |
| athar-adv/ReplicatedRegistry2 | a registry of keyed tables, `set(path, v)` | changed paths, buffered and sent as one list | per key; clients may request the whole |
| Brawldude2/RemoteTable-Light | tables by token, `Server.Set(t, key, v)` | an event stream, sent each Heartbeat, capped at 8,000 bytes | listeners of a token; a root snapshot on connect |
| anexpia/syncee | tables by name, optionally by schema (Squish) | each `Set` that differs, packed by schema when one is given | not traced |
| ericplane/Scribe | player data by schema, ProfileStore under it | schema-packed diffs, batched | its player |
| Grunionnn/DataService | player data keys | each mutation, as a snapshot then mutations | its player |
| MiaGobble/Praxis (Replicator) | a collection replicated | diffs at its tick rate on Heartbeat | not traced |
| astroguh01-arch/Vector | entity variables by name | quantized deltas in bit buffers, on Heartbeat | all |
| headjoe3/rbxts-replica | replicants in a registry | each change, through the replicant's remote | registry subscribers |
| monotter/storets | value, set and map stores | no network of its own found | - |
| @rbxts/rblxsync, @rbxts/reply, @rbxts/matter-sync | RblxState, Rokux and Matter state | the game sends the payloads on its own remotes | the game's |
| cuberootmctoasted/covenant, demi-dog/duplecs, neond00m/feces, NormalDuck/feces-ts, PepeElToro41/replecs | ECS components marked to replicate | changes each frame; duplecs one packet per client, replecs unreliable under 1 KB | per entity and component filters; a joiner gets all it may see |

## What Rivet takes

`synced var` takes the agreement, and leaves the strings out:

- **Batched to the end of the moment**, as Replion and DataStream do with `task.defer`, not once a frame: the send leaves with the changes that made it, a frame sooner than Heartbeat, and nothing runs when nothing changed. Replica's send-every-set costs one remote call per change per player.
- **The whole value, compared with what was sent.** Rivet packs it by its type into one buffer (PR 64's packing), so the race in tests/cases/synced.rivet, five fields with a case and a name, went in 8 bytes on real Roblox, and its one row in 6. A path patch would be smaller for a long list with one row changed; none of our games has one, so patches wait for a game that does, without a change to how Rivet looks.
- **Everyone.** Every client sees the same value. A value for one player is still a client remote, or `.mine` for saved progress; per-player state waits for a game that needs it.
- **Named by the compiler.** The name is a Rivet name: a misspelling is a compile error, and the remote is made for it.
- **A joiner** gets each synced name at once, unless it still holds the value every client starts with.

## Speed

Timed 2026-12-15, on real Roblox and off it, by [bench/synced.luau](bench/synced.luau) ([synced.sh](bench/synced.sh), [synced.out](bench/synced.out)). Game 17's lot (six fields) and board (eight rows), with eight players in the hall, each on the board. Four moments, as game 17 has them: a new lot opens (the whole lot changes), a second ticks (`seconds`), a bid (`bid` and `leader`), the hammer (`stage`, and the buyer's row). Each library is written as its README writes it, with the fewest sends it allows for each moment. Rivet is [bench/synced.rivet](bench/synced.rivet) at -O1:

```
pub synced var lot = Lot()

pub synced var board: [Row] = []

pub fn bid(name: string, price: int) {
    lot.bid = price
    lot.leader = name
}
```

- **Rivet sends the fewest bytes.** A lot of game 17 (opened, 30 seconds, 5 bids, sold) is 709 bytes to each player. Mirror sends 1,122, DataStream 1,165, Reflex 1,503, Replica 1,767, Replion 1,922 and charm-sync 2,334.
- **A player who joins gets 77 bytes from Rivet,** in two sends, without asking. The others wait for the client to ask (14 to 26 bytes), then send 280 bytes (Mirror) to 607 (DataStream).
- **Rivet's server time is second, after Replica's.** A tick costs 4.0 µs on Roblox. Replica costs 1.5 µs, because it hands Roblox tables to pack, in nine sends a tick. Replion costs 5.0, Reflex 5.1, DataStream 15.8, Mirror 16.2 and charm-sync 16.8. Rivet's hammer costs 11.5 µs: it compares, copies and packs the whole board.
- **Nothing changes, and some still pay.** In a frame with no change, charm-sync costs 3.7 µs and Mirror 3.0, every frame, where the bench alone costs 0.4. Reflex sends the whole state again to every player each minute: 519 bytes each. Rivet, Replica, Replion and DataStream do nothing.
- **Replion loses a change to one row of a list.** Its update for row 4 is `{board = {[4] = row}}`. Roblox turns the key 4 into `"4"` (checked on Roblox, below), and Replion's client then writes `board["4"]`, so row 4 keeps its old worth.

Bytes to each player, by the model of RemotePacketSizeCounter that [bench/wire](../bench/wire/README.md) uses (9 bytes a send, 14 from a client, each value by its kind; a buffer of 100 bytes or more as zstd packs it on Roblox). Sends, then bytes:

| Library | Open | Tick | Bid | Hammer | A lot | A joiner gets | The joiner sends | A minute, no change |
|---|---|---|---|---|---|---|---|---|
| Rivet `synced var` | 1, 17 | 1, 17 | 1, 21 | 2, 77 | 38, **709** | 2, **77** | nothing | nothing |
| Mirror | 1, 46 | 1, 28 | 1, 37 | 1, 51 | 37, 1,122 | 1, 280 | 1, 19 | nothing |
| DataStream | 1, 98 | 1, 26 | 1, 48 | 1, 47 | 37, 1,165 | 1, 607 | 1, 14 | nothing |
| Reflex (broadcaster) | 1, 55 | 1, 38 | 1, 50 | 1, 58 | 37, 1,503 | 1, 519 | 1, 14 | 1, 519 |
| Replica | 1, 104 | 1, 43 | 1, 53 | 2, 108 | 38, 1,767 | 2, 510 | 1, 14 | nothing |
| Replion | 1, 107 | 1, 48 | 1, 56 | 1, 95 | 37, 1,922 | 1, 484 | 1, 26 | nothing |
| charm-sync | 1, 129 | 1, 59 | 1, 67 | 1, 100 | 37, 2,334 | 1, 494 | 1, 14 | nothing |

What goes, for a bid (from synced.out):

```
Rivet        synced_lot(buffer(10))
Mirror       Mirror_BLINK_RELIABLE_REMOTE(buffer(23), {})
DataStream   EventAuction(buffer(7), {110, {"lot", "leader"}, "Cy"})
Reflex       dispatch({{arguments = {"Cy", 110}, name = "bid"}})
Replica      ReplicaSetValues(1, {"lot"}, {bid = 110, leader = "Cy"})
Replion      ReplionNetwork("U", "Auction", {lot = {bid = 110, leader = "Cy"}})
charm-sync   SyncEvent({{data = {lot = {bid = 110, leader = "Cy"}}, type = "patch"}})
```

Rivet sends the whole lot each time, packed by its type: no names, enums as numbers. Mirror and DataStream pack too, and name each path once per player. The rest send Luau tables, field names and all. Reflex sends the action and its arguments, and each client runs the action again.

Server time on Roblox, in µs: in each run the middle of 300 rounds, from the change to the game's last remote call, for nine players; then the median of 10 runs, each a Luau execution task of its own, taking only the runs on the server speed most runs had ([bench/README.md](bench/README.md), "Two server speeds"; every run is in [synced-runs.out](bench/synced-runs.out)). A Luau execution task has no players, so what Roblox does inside a remote call (packing a table, sending) is not in it. Rivet, Mirror and DataStream pack their own bytes, in their time. A task runs no native code ([limits-and-native.md](limits-and-native.md)), so Mirror's `--!native` and Rivet's `@native` packers run as bytecode here.

| Library | Open | Tick | Bid | Hammer | A frame, no change | A lot's moments |
|---|---|---|---|---|---|---|
| Replica | 1.9 | 1.5 | 1.6 | 2.7 | 0.5 | 58 |
| Rivet `synced var` | 4.9 | 4.0 | 4.5 | 11.5 | 0.4 | 160 |
| Replion | 4.6 | 5.0 | 5.4 | 8.5 | 0.5 | 189 |
| Reflex (broadcaster) | 6.2 | 5.1 | 5.7 | 5.8 | 0.7 | 193 |
| charm-sync | 16.5 | 16.8 | 15.8 | 19.0 | 3.7 | 617 |
| DataStream | 19.4 | 15.8 | 19.9 | 32.0 | 0.4 | 626 |
| Mirror | 22.4 | 16.2 | 22.2 | 28.9 | 3.0 | 648 |
| the bench alone | 0.6 | 0.4 | 0.3 | 0.3 | 0.4 | 15 |

A lot's moments are its open, 30 ticks, 5 bids and hammer. Its 30 seconds also hold about 1,760 frames with no change. Beyond the bench's own 0.4 µs a frame, they cost charm-sync 5.8 ms more, which diffs every synced atom against what it last sent each frame ([server.luau#L192](https://github.com/littensy/charm/blob/af4eb5262d640cf89c56217ab7feb403e939cbd2/packages/charm-sync/src/server.luau#L192), [#L349-L355](https://github.com/littensy/charm/blob/af4eb5262d640cf89c56217ab7feb403e939cbd2/packages/charm-sync/src/server.luau#L349-L355)), and Mirror 4.5 ms, whose flush runs each frame while anyone is in the game ([Server.luau#L347-L348](https://github.com/Synvasive/Mirror/blob/b4b4ca0c95948af9e3384bcd90a2cdd9c7263dc6/src/Context/Server.luau#L347-L348), [#L650](https://github.com/Synvasive/Mirror/blob/b4b4ca0c95948af9e3384bcd90a2cdd9c7263dc6/src/Context/Server.luau#L650)). Off Roblox, Replica and Rivet come first in the same order, Reflex before Replion, and Mirror is last.

What a joiner gets:

- **Rivet:** each synced name that differs from its declared value, as the player joins, with no request.
- **Replica:** its request, then every replicated replica's whole data, then a "done" send.
- **Replion:** its request names the channel, as a string; then the whole data.
- **DataStream:** a `RemoteFunction` call; the answer holds the data and the path names it will use ([init.luau#L201](https://github.com/Stratiz/DataStream/blob/af8eddd8ce4b19ff8e12252563438bcba1622525/src/Server/init.luau#L201)).
- **charm-sync:** the game's own "ready" remote, then the whole of every atom at the next frame.
- **Reflex:** the game's "start" remote, then the whole state at once; and again each minute ([createBroadcaster.lua#L55-L59](https://github.com/littensy/reflex/blob/935f3e4ee2e61f1f9abfde58f4176da26b1d623f/src/broadcast/createBroadcaster.lua#L55-L59)).
- **Mirror:** Blink's "ready" event, then one buffer at the next frame, with every key named once.

A row of a list, on Roblox. synced.sh sends tables through a `BindableFunction`, whose [page](https://create.roblox.com/docs/scripting/events/bindable) gives the same rules as a [remote's](https://create.roblox.com/docs/scripting/events/remote) ("avoid nil values for any index", both read 2026-12-15):

```
sent                                  arrived
{board = {[4] = {count, worth}}}      {board = {["4"] = {count, worth}}}
{board = {[1] = "a", [3] = "c"}}      {board = {[1] = "a"}}
{board = {[2] = "b"}}                 {board = {["2"] = "b"}}
```

Replion builds that first table for `set({"board", 4, "worth"}, v)`, and its client applies an update key by key ([npm 1.0.21](https://www.npmjs.com/package/@rbxts/replion), `src/Client.lua`, lines 82 to 99), so the change lands in `board["4"]`. charm-sync sends the same row under the key `"4"` on purpose (`fixArrays`, [config.luau#L24](https://github.com/littensy/charm/blob/af4eb5262d640cf89c56217ab7feb403e939cbd2/packages/charm-sync/src/config.luau#L24)) and turns it back into 4 on the client ([patch.luau#L106](https://github.com/littensy/charm/blob/af4eb5262d640cf89c56217ab7feb403e939cbd2/packages/charm-sync/src/patch.luau#L106)). Replica, Mirror and DataStream send the path as a list, and Reflex the row's number as an argument. Rivet sends the whole list, packed.

How it runs. The players and remotes are a stand-in ([stand-in-players.luau](bench/stand-in-players.luau)): each send is weighed, then dropped, and each client's request is played by the bench. Players, `ReplicatedStorage`, `RunService.Heartbeat` and `task.defer` are the stand-in's, so a moment ends the same way for every library, with no frame passing: deferred work runs, then one Heartbeat. DataStream's two packages from Forest, stratiz/Signal 1.1.1 and stratiz/Cleaner 1.1.0, have no public repository; `fetch-npm.sh` fetches them by their SHA-256.

Reliability, by `scripts/reliability.py`:

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests |
|---|---|---|---|---|---|---|---|---|
| [Replica](https://github.com/MadStudioRoblox/Replica) | 1,280 | 0 | Apache-2.0 | 2025-08-07 | 0 | 2 | 3 of 11 | no |
| [@rbxts/replion](https://www.npmjs.com/package/@rbxts/replion) | 547, npm only | 0 | ISC (package.json) | 2026-02-18 (1.0.21) | | | | |
| [DataStream](https://github.com/Stratiz/DataStream) | 3,808 | 4,797 | MIT | 2026-12-06 | 18 | 1 | 17 of 49 | none |
| [charm-sync](https://github.com/littensy/charm/tree/af4eb5262d640cf89c56217ab7feb403e939cbd2/packages/charm-sync) | 681 | 705 | MIT | 2026-09-30 | 7 | 2 | 5 of 18 | yes |
| [Reflex](https://github.com/littensy/reflex) | 842 | 2,136 | MIT | 2025-12-20 | 1 | 5 | 35 of 200 | yes |
| [Mirror](https://github.com/Synvasive/Mirror) | 1,826 | 0 | MIT | 2026-10-13 | 6 | 1 | 0 of 6 | none |

Rivet's `synced var` is checked on real Roblox by `tests/roblox/run.py synced`.

### So

1. **No change to `synced var`.** No library sends fewer bytes, or gives a joiner less to wait for. Replica's Luau is faster because Roblox packs its tables, in one send per player per change.
2. **Lists stay whole.** Rivet's hammer sends the whole board, 45 bytes of its 77, and costs the most of its moments (11.5 µs). A row patch would cut both for a long list; it waits for a game with one, without a change to how Rivet looks.
3. **Nothing on quiet frames.** Rivet sends at the end of the moment that changed something. charm-sync and Mirror pay every frame, and Reflex every minute.
