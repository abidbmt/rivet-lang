# Tag structs: tag signals or Collections

How a tag struct finds its Instances on Roblox, timed two ways on 10,000 parts. [tags.luau](tags.luau)
is one Luau execution task: `python3 tools/roblox-run.py bench/tags/tags.luau`, which writes
[tags.roblox.out](tags.roblox.out).

- **Tag signals** is what Anvil writes (`compiler/src/runtime.rs` `TAGS`, copied in): `for x in Rock` is
  `GetTagged` with an `IsA` test on each, and `on Rock.added` and `Rock.removed` are
  `GetInstanceAddedSignal` and `GetInstanceRemovedSignal`, with those tagged already run first.
- **Collections** is the same on `CollectionService:CreateCollection("BasePart.Rock", game)`: one
  Collection per handler, with `OnAdded` or `OnRemoved` (each takes one function, once), and one per
  tag for loops, kept and read with `ForEach`.

Each job runs nine times per way, the ways taking turns, each run on a tag of its own, and prints the
middle run. A handler's time is from its first run to its last, so the engine's dispatch counts and
the wait for the next frame does not.

| Job | What is timed |
|---|---|
| add | `on Rock.added` connected, then 10,000 parts tagged, until the handler has run for each |
| start | `on Rock.added` connected while 10,000 are tagged, until it has run for each |
| remove | `on Rock.removed` connected, then the tag taken off 10,000, until it has run for each |
| add after a loop | 10,000 parts tagged with no handler, after a `for rock in Rock` ran once |
| loop | `for rock in Rock { n += 1 }` |
| loop + field | `for rock in Rock { sum += rock.hits }`, the field read as Anvil writes it |

## Results, 2026-12-14, Roblox 0.750.0.7502040

In ms, middle of nine; for jobs with a handler, the code's own time plus the handlers'.

| Job | Tag signals | Collections |
|---|---|---|
| add | 17.28 (10.09 + 6.95) | 37.67 (19.47 + 17.72) |
| start | 26.47 (14.60 + 11.99) | 36.81 (22.21 + 13.63) |
| remove | 13.81 (8.20 + 5.64) | 29.79 (14.46 + 15.29) |
| add after a loop | 7.68 | 16.95 |
| loop | 3.34 | 1.40 |
| loop + field | 7.16 | 2.56 |
| a loop right after one part is tagged sees | 1 | 0 |

Collections take twice as long wherever a tag comes or goes, and a loop's Collection alone makes every
`AddTag` twice as slow. A loop is 2.4 to 2.8 times faster: `ForEach` needs no `IsA`, and the field
reads over its list take 1 ms against 4 over `GetTagged`'s (a guess, not measured apart: `ForEach`
goes in the order Instances joined, while `GetTagged`'s order is scrambled). But a Collection takes in a tagged Instance only at the next resumption point, so a loop
right after `Rock.add` misses it. Game 11 run on Collections (`tests/roblox/run.py quarry`, the
runtime swapped by hand) passed 42 of its 44 checks: the labels over rocks, gates and carts were not
there yet when the client's check looked, since `on Rock.added` runs for those tagged already one
resumption point later. So tag structs stay on tag signals: decisions.md, 2026-12-14.
