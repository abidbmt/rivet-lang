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
| Networking | [snapshot](snapshot/): 100 entities to a client 200 times; 2,000 casts back, checked | 20.8 µs a snapshot (4.60 native), 1,612 bytes | Satset 45.2 (24.7 native), 1,620 bytes | 7.99 (2.90 native), 7,011 bytes |
| Screens | [screens](screens/): a shop of 50 rows built and taken down, one label, one price ([research/screens.md](../../research/screens.md)) | 683 µs a shop, 0.318 a label, 0.357 a price (628, 0.267, 0.291 native) | builders level on the shop; Vide 3.3 µs a label, katalyst 5.5 a price, on Roblox | 861, 0.362, 0.440 (768, 0.319, 0.381 native) |
| Number crunching | [towers](towers/): 200 towers find the nearest of 50,000 moving mobs | 8.45 ms a step (3.98 native) | HashGrid 20.1 (10.7 native) | 9.15 (5.80 native) |
| Events | [events](events/): a game's own event fired to three handlers 100,000 times; a fourth connected, fired once and ended 10,000 times ([off.out](events/off.out), game 21) | 0.165 µs a fire, 0.421 a churn (0.104, 0.327 native) | LuauSignal 0.347, 0.578 (0.319, 0.562 native) | 0.189, 0.638 (0.135, 0.443 native: Rivet writes no `@native` here). A `Lifetime` is one table, its first two ties in its own fields, and a handler joins its event's list in place ([decision](../../decisions/2026-12-15-0740-a-lifetime-holds-its-first-two-ties-in-its-own-fields.md)); was 0.879 a churn. On Roblox (research/bench/events.sh, 10 tasks): a watch 0.75 µs, LuauSignal 0.69, by hand 0.43 (was 2.89) |
| Clocks | [clocks](clocks/): a countdown and 20 climbers' stopwatches on a screen, to tenths, 3,000 frames ([off.out](clocks/off.out), game 22) | 14.0 µs a frame (13.1 native) | none: research/census.tsv files no project in the collection under pain 61 | 13.9 (13.2 native), 0.986x and 0.993x the target run by run: each line's clock properties are one loop a frame ([decision](../../decisions/2026-12-15-0540-clock-properties-are-rows-worked-out-in-one-loop.md)), a row's fields that never change are columns of their own, and `clock` floors once ([decision](../../decisions/2026-12-15-0741-a-clock-row-keeps-the-fields-it-reads-as-columns.md)) |

Off Roblox, Luau 0.750, the middle of nine runs taken in turns, interpreted (`-O2`) and native
(`--codegen -O2`), from each job's `off.out`. Screens were timed first by the screens thread
(PR 33), whose code by hand is the target; since step 12 they are a job here too, timed from
[screens/step12.out](screens/step12.out); the libraries' numbers are research/screens.md's, on
Roblox.

On Roblox, the middle of three Luau execution tasks each:

| Kind | Target, by hand | Fastest library | Rivet |
|---|---|---|---|
| Entities | 1.21 ms a step | jecs 1.56 | 9.95 |
| Networking | 21.4 µs a snapshot, 1.54 a cast | Satset 43.5, 2.53 | 83.6, 2.07; packed 72.6, 2.98 |
| Screens | 1,573 µs, 2.44, 2.63 (PR 33; 3,190, 6.24, 10.5 on 2026-12-15's slower machines) | see research/screens.md | 1,724, 2.56, 74.3 (2,370, 4.35, 7.73 on 2026-12-15, against 2,229, 4.28, 7.54) |
| Number crunching | 7.30 ms a step | HashGrid 17.0 | 7.56 |

Rivet is behind the target in every kind on Roblox, which is step 12's work (in the state file). The
swarm is 8 times slower; in its Luau, `retain` rewrites every column of every mob each step, and the
optional `burning` leaves holes in its column. A price in a list row on a screen is 28 times slower.
The towers are a little slower, and more so native. Rivet's snapshot looks cheap off Roblox only
because it sends tables and lets Roblox pack them, which no form is timed with off Roblox: it sends
4.3 times the bytes, and on Roblox, where Roblox copies the tables, it costs 4 times the target
(83.6 µs against 21.4). Its casts cost more than by hand too (0.84 µs against 0.36 off Roblox): the
server keeps the last calls it heard, for a stop to name, since game 11. Since remotes are packed into buffers (decisions.md, 2026-12-14), Rivet's snapshot is 1,737 bytes (1,207 once Roblox packs them) and 72.6 µs on Roblox against 93.9 before in the same hour, and a cast 2.98 µs against 2.26 ([packed.out](snapshot/packed.out)). Packing the 100 entities takes 24 µs on Roblox and reading them 32, 7 of it making the structs the handler is given.

## Step 12

Rivet ahead of the target, the same machine and the same Luau for both, taken in turns:

| Job | Off Roblox, interpreted | Off Roblox, native | On Roblox |
|---|---|---|---|
| swarm | Rivet 1.107, target 1.216 | Rivet 0.258, target 0.290 | Rivet 1.524, target 1.751 |
| towers | Rivet 5.945, target 6.406 | Rivet 1.949, target 2.868 | Rivet 9.124, target 9.941 |
| snapshot, µs a snapshot | Rivet 13.63, target 14.65 | Rivet 2.86, target 3.19 | Rivet 14.67, target 15.59 |
| snapshot, µs a cast | Rivet 0.251, target 0.258 | Rivet 0.121, target 0.135 | Rivet 1.365, target 1.337 (even) |
| screens, µs a shop | Rivet 861, target 775 | Rivet 768, target 760 | Rivet 2,370, target 2,229 |
| screens, µs a label | Rivet 0.362, target 0.352 | Rivet 0.319, target 0.288 | Rivet 4.35, target 4.28 |
| screens, µs a price | Rivet 0.440, target 0.388 | Rivet 0.381, target 0.312 | Rivet 7.73, target 7.54 (even) |

ms a step, the middle of nine runs off Roblox (a shared cloud machine, 4 cores, 2026-12-14) and of
three Luau execution tasks on Roblox 0.750 ([swarm/step12.out](swarm/step12.out),
[towers/step12.out](towers/step12.out)); the target on Roblox was slower that day than in step 11.
What changed in the Luau, each in decisions.md 2026-12-14: the swarm is written with `entity struct
Mob`, which the compiler keeps in groups by `burning` and `frozen` as the target does, and walks
once per group with those known; columns carry their type for native code; `math.abs(x) > 500` is
two compares. The towers' `cell()` gives its sum back untested and the sum, a list's index, is left
to the index test; `towers[t]` is tested once for `nearest[t]` and `best[t]` too, since the three
only ever grow together. Screens are below them; networking is below too.

Networking ([snapshot/step12.out](snapshot/step12.out), nine runs each, off Roblox and on it) is
ahead off Roblox on both, ahead on Roblox on the snapshot, and even on Roblox on casts. On Roblox each
task runs Rivet and the target seven times each, in turns, so both get the same machine (Roblox has
two speeds), and the report gives Rivet over the target task by task. A snapshot: 13.6 µs against
14.6 interpreted (faster in 8 of 9 runs), 2.86 against 3.19 native (8 of 9), and on Roblox 14.7
against 15.6 (8 of 9 tasks, middle 0.95; with `--!native` 14.4 against 15.3, 5 of 9, middle 0.96).
Rivet is about 5% faster on every fast machine and about even on the slow ones. A cast: 0.251 against
0.258 interpreted (9 of 9), 0.121 against 0.135 native (9 of 9), and on Roblox 1.365 against 1.337
(4 of 9 tasks, middle 1.003; with `--!native` 1.351 against 1.327, 6 of 9, middle 0.985). On Roblox a
cast is mostly Roblox copying the buffer from one script to the other, the same for both: a probe of
the cast's own Luau there gives 157 ns for Rivet's and 156 for the target's, of 1,290.

What changed in the Luau, each in decisions.md 2026-12-14: an enum without values is its case's
number, so the wire carries it as it is; the server keeps the calls it heard in a ring of twelve rows
made once, read only when a stop shows them; a server remote that can neither stop nor run long is
connected as it is, with no thread; the server's `cast` reads its own buffer, three numbers for the
vector, and the client writes the cast into its buffer where the call is; a snapshot's list goes
with no count; and the client's `show` keeps the top-level sums in locals through its loop. Before,
a snapshot was 18.9 µs interpreted against 17.1, and a cast 0.814 against 0.312, 2.6 times.

Screens ([screens/](screens/), 2026-12-15, nine runs each, [step12.out](screens/step12.out)) are
behind, and can be no more than even: in each of the three jobs the target makes only the Roblox
calls the job needs, and Rivet must make the same ones. A label: `coins_text.Text = ...`, against
Rivet's call of the one function that follows `coins`, which sets the same `Text`. A price:
`labels[i].Text = ...`, against the list's lines for `price`, written where the price changes,
which find the item's row and set its label. A shop: the same Instances and properties, against those and
the rows' records (each row one array holding the item's fields and the labels a field sets).
Rivet over the target, the middle of the runs paired run by run:

| Job | interpreted | native | on Roblox | on Roblox, `--!native` |
|---|---|---|---|---|
| shop | 1.098 (was 1.087) | 1.010 (was 1.064) | 1.047 (was 1.129) | 1.045 (was 1.064) |
| label | 1.034 (was 1.062) | 1.152 (was 1.112) | 1.042 (was 1.007) | 1.042 (was 1.023) |
| price | 1.106 (was 1.366) | 1.217 (was 1.533) | 1.018 (was 1.123) | 1.056 (was 1.101) |

"Was" is the run before ([decision](../../decisions/2026-12-15-1750-a-kept-row-is-one-array-and-a-changed-field-reaches-it-through-a-local.md),
[decision](../../decisions/2026-12-15-1838-a-changed-field-sets-its-row-where-it-changes.md)), on
another day's machines; the label's Luau did not change, so its 1.007 to 1.042 is the run. On Roblox a change costs mostly what it reaches that the frame before
left cold: every table between the change and its label counts, a table grown key by key more. So
a row is one array made at its size, the item's fields are kept in it rather than in a copy of the
item, and a change to a field, when one kept list shows the set it changes, finds the item's row
and sets it where it is, with no call. Twelve more tasks against the target and an identical copy
of it (0.98 on a price, 0.97 on a label, 0.90 on a shop: the noise) gave a price 1.024 (1.040 with
the call, main 1.105), a label 1.008 and a shop 1.003: a shop moves by a tenth from task to task,
a price and a label by a few hundredths. Off Roblox the stand-in's
property set is cheap, so Rivet's own calls weigh more than they do on Roblox, where setting a
`Text` to a new value is most of a change. What a price still pays over the target is the row's
array, where the target keeps the label alone.

## Running

```sh
eval "$(sh tools/build-luau.sh)"                 # Luau 0.750
sh research/pains/clone.sh /tmp/rc/repos         # the collection (once)
sh bench/targets/fetch-npm.sh                    # the npm packages forms mount, checked by sha256
(cd compiler && cargo build --release)           # Rivet's form is compiled at -O1
python3 bench/targets/run.py swarm               # off Roblox, nine runs each, in turns
python3 bench/targets/run.py swarm --roblox 3 rivet target jecs   # and on Roblox: three tasks, each form seven times in each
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
| rivet (tables) | 7.99 | 2.90 | 0.841 | 7,011 |
| target | 20.8 | 4.60 | 0.364 | 1,612 |
| satset | 45.2 | 24.7 | 1.02 | 1,620 |
| blink | 52.4 | 43.9 | 0.887 | 1,617 |
| voidsentry-ultimate | 54.0 | 39.5 | 0.865 | 1,614 |
| netray | 59.1 | 32.5 | 1.18 | 1,614 |
| pact | 63.0 | 44.2 | 0.752 | 1,614 |
| zap | 79.0 | 57.7 | 0.913 | 1,617 |
| bytenet-fixed | 83.0 | 63.0 | 1.32 | 1,615 |
| sera | 84.0 | 59.1 | 0.914 | 1,612 |
| bufferizer | 86.3 | 61.7 | 3.26 | 1,612 |
| bytenet | 87.1 | 63.1 | 1.36 | 1,615 |
| bytenet-max | 91.2 | 71.4 | 1.39 | 1,615 |
| lux | 96.8 | 98.7 | 0.866 | 1,613 |
| warp | 98.7 | 62.5 | 1.21 | 1,613 |
| scrivener | 101 | 71.3 | 1.37 | 1,613 |
| sendbufs | 104 | 105 | 1.60 | 1,614 |
| pancakes | 129 | 78.7 | 2.81 | 1,713 |
| bitbuffer | 138 | 45.1 | 1.39 | 1,531 |
| netweave | 141 | 72.2 | 1.90 | 1,614 |
| pack | 146 | 90.5 | 1.83 | 1,614 |
| squash | 174 | 104 | 1.60 | 1,613 |
| zucchini | 181 | 125 | 2.28 | 1,613 |
| lync | 184 | 102 | 1.95 | 1,614 |
| msgpack | 460 | 183 | 3.85 | 2,537 |
| luau-struct | 826 | 708 | 6.25 | 1,621 |
| yetanothernet | 847 | 724 | 4.26 | 7,412 |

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
for the zones at its point, took 68.7 ms a step, and OctoTree ran past the task's 120 seconds
([roblox-octotree.out](towers/roblox-octotree.out)).

Read and not run: QuickBounds and SimplerZone (zones of parts, watched on a frame budget through
Roblox's own queries), Zone+ (physics), CullThrottle (what the camera sees).

## On Roblox

Roblox 0.750, Luau execution tasks on the test place, three each, `--!optimize 2`; Rivet and the
target again with `--!native`, which makes no difference in a task (bench/wave-step says so too).
Only the fastest libraries off Roblox, and those that run only there, are run on Roblox: it is the
same Luau, and a library many times slower off Roblox is not faster on it.

**Entities** ([roblox.out](swarm/roblox.out)), ms a step: target 1.21 (1.26 with `--!native`), jecs
1.56, pepecs 1.64, ecr-ts 1.70, ecr 1.74, by hand in order 2.37, Rivet 9.95 (9.90). Anatta and
Stitch ran past the 120 seconds a task may take.

**Networking** ([roblox.out](snapshot/roblox.out)), µs a snapshot and a cast: target 21.4 and 1.54,
Satset 43.5 and 2.53, Blink 43.9 and 2.45, NetRay 48.0 and 2.39, VoidSentryUltimate 51.1 and 2.18,
Pact 53.2 and 2.23, VoidSentry 112 and 3.43, VoidSentry2 114 and 2.91, BufferUtil 138 and 3.31
([roblox-only.out](snapshot/roblox-only.out), beside the target again: 21.5 and 1.68), Rivet 83.6 and
2.07. Rivet's tables cost the most here,
where Roblox copies them; buffers of 1,612 bytes go out as 1,037 to 1,059 once Roblox packs them.

**Number crunching** ([roblox.out](towers/roblox.out)), ms a step: target 7.30 (7.43 with
`--!native`), Rivet 7.56 (7.94), HashGrid 17.0, Nevermore's Octree 60.6, QuickZone 68.7.
