# The speed targets

plan.md, step 11: for each kind of work, the fastest code in the collected projects, timed by us,
becomes the target, written in hand-written Luau that does exactly what the Rivet version does.
Step 12 is Rivet ahead of every target.

Each kind is a job, a folder here: Rivet's version (`main.rivet`), the target (`target.luau`) and
every library in the collection that does the job, each as the library's own documentation writes
it. Every form prints what the world holds after, and the run says when two differ, so they all do
the same work. The target is code by hand; in every job it is faster than every library.

| Kind | Job | Target, by hand | Fastest library | Rivet |
|---|---|---|---|---|
| Entities | [swarm](swarm/): 50,000 mobs move, burn, die and respawn, 60 steps | 1.63 ms a step (0.354 native) | jecs 2.08 (ecr 0.563 native) | 14.2 (11.8 native) |
| Networking | [snapshot](snapshot/): 100 entities to a client 200 times; 2,000 casts back, checked | 20.8 µs a snapshot (4.75 native), 1,612 bytes | Satset 45.4 (22.6 native), 1,620 bytes | 7.8 (4.4 native), 7,011 bytes |
| Screens | [research/screens.md](../../research/screens.md): a shop of 50 rows, one label, one price | on Roblox: 1,573 µs, 2.44, 2.63 | builders level on the shop; Vide 3.3 µs a label, katalyst 5.5 a price | 1,724, 2.56, 74.3 |
| Number crunching | [towers](towers/): 200 towers find the nearest of 50,000 moving mobs | 8.45 ms a step (3.98 native) | HashGrid 20.1 (10.7 native) | 9.15 (5.80 native) |

Off Roblox, Luau 0.750, the middle of nine runs taken in turns, interpreted (`-O2`) and native
(`--codegen -O2`), from each job's `off.out`. On Roblox, below. Screens were timed by the screens
thread (PR 33), whose code by hand is the target; its numbers are on Roblox.

Rivet is behind on three of the four (step 12's work, in the state file): the swarm, where `retain`
copies every column every step and the optional `burning` leaves holes; the price of a list row on a
screen; and the towers, a little. Rivet's snapshot is cheaper in Luau because it sends tables and
lets Roblox pack them, which no form here is timed with; it sends 4.3 times the bytes, and on Roblox,
where the copy is Roblox's own, it is the slowest form by far (below).

## Running

```sh
eval "$(sh tools/build-luau.sh)"                 # Luau 0.750
sh research/pains/clone.sh /tmp/rc/repos         # the collection (once)
sh bench/targets/fetch-npm.sh                    # the npm packages forms mount, checked by sha256
(cd compiler && cargo build --release)           # Rivet's form is compiled at -O1
python3 bench/targets/run.py swarm               # off Roblox, nine runs each, in turns
python3 bench/targets/run.py swarm --roblox 3 rivet target jecs   # and on Roblox, three each
```

[run.py](run.py)'s docstring says how a form is built: the library mounted from its clone at the
census's commit, the job's prelude before it, and a stand-in for Roblox off it
([stand-in.luau](stand-in.luau): Vector3 is Luau's vector, and a few names libraries touch as they
load). Blink, Zap and NetRay write code from a schema; `snapshot/blink/generate.sh`,
`snapshot/zap/generate.sh` and `snapshot/netray/generate.sh` write it again, and the forms mount
what they wrote.

## Entities: swarm

50,000 mobs, seven runs of 60 steps. A mob moves unless frozen and turns back past an edge; a
burning mob loses 1 health a step until its fire ends; the dead are removed and as many spawn. The
target keeps mobs in four groups by what they are, one list per field, as jecs keeps an archetype,
so moving walks only what moves and burning only what burns. `by-hand-in-order` is the plain way by
hand, one list per field kept in order.

| Form | interpreted | native |
|---|---|---|
| target | 1.63 | 0.354 |
| jecs | 2.08 | 0.609 |
| pepecs | 2.14 | 0.688 |
| ecr-ts | 2.19 | 0.576 |
| ecr | 2.27 | 0.563 |
| by-hand-in-order | 3.17 | 1.61 |
| b226 | 12.4 | 7.19 |
| rivet | 14.2 | 11.8 |
| djecs | 17.0 | 10.4 |
| ecs-lite | 42.3 | 25.2 |
| rblx-ecs | 51.8 | 31.4 |
| alloyecs | 72.1 | 50.5 |
| matter-ukendio | 138 | 121 |
| matter | 143 | 116 |

ms a step, from [off.out](swarm/off.out); b226 down to matter from three runs
([slow.out](swarm/slow.out)), since each run takes minutes. Anatta and Stitch need Roblox as they load, and on Roblox both ran past the 120 seconds a
Luau execution task may take: over 285 ms a step.

Read and not run: PludECS (its query gives one component's values without their entities, so a
system cannot write back), Jade (`World:query()` is `todo()`), petra (objects, not an ECS); toucan,
covenant, flamecs, easy_jecs and jecs-world (wrappers that query through jecs, timed above). The rest
of pain 36's list is not an ECS: hammer, planck, rubine, replecs, duplecs, feces, jecs-utils,
CullThrottle, weave, paralib, PLua.

## Networking: snapshot

The server sends a client 100 entities (an id, a position, health and a state) after each of 200
steps, seven times; the client adds up what it got. The client casts 2,000 spells (a spell and a
position) back; the server checks each as Rivet's checks do (a spell it knows, a finite position)
and adds up what it took. Before timing, each form is sent eight cheating casts (no value, a number,
an empty buffer, a buffer one byte long, a spell past the last, NaN, infinity) and must take none.

A Luau execution task has no players, so [remote-stand-in.luau](snapshot/remote-stand-in.luau)
stands in for remotes on Roblox too: `FireClient` runs the client's handlers at once. Off Roblox the
handlers get the very values sent; on Roblox they go through a BindableFunction, so Roblox copies
them as it does between scripts. Roblox's own packing and sending is in no number. Bytes are
weighed as Roblox sends them, by RemotePacketSizeCounter's model (ported, MIT).

| Form | µs a snapshot | native | µs a cast | bytes a snapshot |
|---|---|---|---|---|
| rivet (tables) | 7.76 | 4.38 | 0.309 | 7,011 |
| target | 20.8 | 4.75 | 0.378 | 1,612 |
| satset | 45.4 | 22.6 | 1.04 | 1,620 |
| blink | 50.2 | 38.6 | 0.916 | 1,617 |
| voidsentry-ultimate | 54.2 | 36.0 | 0.806 | 1,614 |
| pact | 60.0 | 41.2 | 0.741 | 1,614 |
| netray | 60.6 | 32.1 | 1.17 | 1,614 |
| zap | 77.1 | 55.8 | 0.939 | 1,617 |
| sera | 79.6 | 57.6 | 0.891 | 1,612 |
| bytenet-fixed | 83.4 | 60.4 | 1.26 | 1,615 |
| bytenet | 84.2 | 60.9 | 1.29 | 1,615 |
| bufferizer | 86.5 | 64.3 | 3.13 | 1,612 |
| bytenet-max | 87.4 | 63.9 | 1.41 | 1,615 |
| lux | 94.3 | 94.1 | 0.871 | 1,613 |
| scrivener | 99.6 | 69.6 | 1.36 | 1,613 |
| warp | 101 | 60.1 | 1.19 | 1,613 |
| sendbufs | 102 | 103 | 1.61 | 1,614 |
| pancakes | 133 | 77.0 | 2.80 | 1,713 |
| netweave | 137 | 74.4 | 1.80 | 1,614 |
| bitbuffer | 139 | 44.6 | 1.41 | 1,531 |
| pack | 139 | 89.0 | 1.82 | 1,614 |
| squash | 172 | 103 | 1.60 | 1,613 |
| lync | 176 | 108 | 1.88 | 1,614 |
| zucchini | 179 | 125 | 2.40 | 1,613 |
| msgpack | 458 | 191 | 3.82 | 2,537 |
| luau-struct | 823 | 684 | 6.19 | 1,621 |
| yetanothernet | 872 | 704 | 4.27 | 7,412 |

From [off.out](snapshot/off.out). Every form holds the same after, but luau-struct, which reads
every byte as signed and so gets ids wrong. Checks: netweave makes Rivet's checks itself; the others
check nothing a client sends, or only a buffer's length, so each form adds Rivet's checks by hand
after reading. Bitbuffer, satset and luau-struct read NaN and infinity back as finite numbers, so
those cheats are left out of their lists. VoidSentry, VoidSentry2 and BufferUtil need Roblox as they
load, and run only there.

Read and not run: Buffit (red-blox/Util; every write fails, since `Write` calls `Alloc` without its
cursor), KalaYo's BitBuffer (reads a float 0 back as an error: its table of powers stops at 2^-64),
StructU (a struct in a buffer of its own behind a proxy, for memory, not a list to send), ser and
Praxis's SerDes (values as strings or JSON, for saving), ByteWorks (archived for Scrivener, timed),
lattice (Instance properties, for saving), BitField and rbx-bitfield (one number of flags),
DeepDelta, DeltaCompress-ts and Mirror (they send what changed in a table since the last send;
every entity changes in every snapshot here), zlib and lzw (string compression; Roblox already packs
a buffer of 100 bytes or more with zstd), Buffering and BufferLayout (npm; one flat record to one
buffer, with no lists), rbx-bitbuffer, rbxts-bitbuffer, rbxts-squash, @rbxts/sera and
charm-payload-converter (TypeScript types or converters for libraries timed here), and serio,
flamework-binary-serializer, tether and ByteBuf (TypeScript, built by a roblox-ts transformer).
Libraries that send tables as Roblox does (pain 12: rbx-net, Red, BridgeNet2, Knit's and the rest)
add their own wrapping to the form Rivet's version already has; what they cost is Roblox's send.

## Number crunching: towers

200 towers stand still and 50,000 mobs move, five runs of 20 steps. Each step every tower finds the
nearest mob within 30 studs, the lowest id among equals; the run adds up how many found one and
whose ids they found. The target and Rivet's version keep, once, for each cell of a grid as wide as
the range, the towers whose range reaches it, the grid one list of cells; each step is one pass over
the mobs that moves each and tries it against its cell's towers. The grid as a table keyed by cell
cost the target 6.8 ms native against 4.0 as a list, in a check of three runs, so both use the list.
The libraries keep the mobs in their index instead, moved each step, and ask from each tower.

| Form | interpreted | native |
|---|---|---|
| target | 8.45 | 3.98 |
| rivet | 9.15 | 5.80 |
| hashgrid | 20.1 | 10.7 |
| nevermore-octree | 44.9 | 27.3 |

ms a step, from [off.out](towers/off.out). QuickZone and OctoTree need Roblox as they load (CFrame,
Vector3's Magnitude); on Roblox QuickZone, with each tower's range a ball zone and each mob asking
for the zones at its point, took 70 ms a step, and OctoTree ran past the task's 120 seconds.

Read and not run: QuickBounds and SimplerZone (zones of parts, watched on a frame budget through
Roblox's own queries), Zone+ (physics), CullThrottle (what the camera sees).

## On Roblox

Roblox 0.750, Luau execution tasks on the test place, three each, `--!optimize 2`; Rivet and the
target again with `--!native`, which makes no difference in a task (bench/wave-step says so too).
Only the fastest libraries off Roblox, and those that run only there, are run on Roblox: it is the
same Luau, and a library many times slower off Roblox is not faster on it.

ON-ROBLOX
