# State every client sees: every library in the collection

Read 2026-12-14 for game 17 and `synced var` (pain 40, with 12 and 14). The 34 projects `remotes.md` lists under "State replication", plus Charm's `charm-sync` and Reflex's broadcaster, which `screens.md` timed as stores but not as replication. Each read at the commit `remotes.md` names, or the npm version; copies of another are counted with it. What each sends, when, to whom, and what a player who joins gets, from its server code. Not timed: see "Speed" at the end.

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
| @rbxts/replion | `Replion.new{Channel, Data, ReplicateTo}`, `:Set(path, v)` | path sets, flushed by `task.defer` | a player, all, or a list |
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

Not timed here. Rivet's sends are counted on real Roblox (`tests/roblox/run.py synced`): 5 changes in one remote send once, a change to the same value sends nothing. Timing these libraries' sends on Roblox beside `synced var` is filed under "Start now" for the library comparison thread.
