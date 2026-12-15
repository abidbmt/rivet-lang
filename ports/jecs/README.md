# Port: jecs's archetype table and query walk

[jecs](https://github.com/Ukendio/jecs) at `6a5ef656fb` (MIT, [original/LICENSE](original/LICENSE)) is an entity component system for Roblox built on archetypes: entities with the same components share a table, a column per component. [original/jecs.luau](original/jecs.luau) is the whole library, unchanged. The port is the piece a game's step uses: entities, adding a component (the archetype graph's edges and moving a row), setting and getting, and a query over one or two components, with `without`. The drive reads through queries alone, so nothing calls the port's `get`, and `rivet check` says so ([warnings.out](warnings.out)).

**Result, 2026-12-14.** [jecs.rivet](jecs.rivet), 253 lines of code, prints what jecs prints at every level. Interpreted, jecs is 1.1 times as fast; natively, 1.4 times.

| File | What it is |
|---|---|
| [drive.luau](drive.luau), [main.rivet](main.rivet) | The drive: 300 entities, every one with a position, every second a velocity, every third health; 4 steps move what has a velocity and wear down the health of what has none; each walk is hashed in the order it runs |
| [expected.out](expected.out) | What jecs prints |
| [stand-in.luau](stand-in.luau) | Vector3 as Luau's vector, for the port off Roblox |

## Speed

Measured by hand, Luau 0.750, with 50,000 entities and 20 steps (`N` and `STEPS` set before each drive), the steps alone, middle of five runs: interpreted (-O2), jecs 127 ms and the port 140; natively, jecs 78 ms and the port 109. Before the reads moved out of a `while` went under its test (decisions.md, 2026-12-14), the port took 158 and 119.

## Where Rivet hurt

- **A query couldn't be walked with `for`.** jecs's query is an iterator, `for e, p, v in world:query(Position, Velocity)`. The port's query has `next()`, giving `(int, A, B)?`, and the drive walked it with `while let (e, p, v) = moving.next()`; `while let` and `if let (a, b)` were built here for it. Fixed after: `for` walks a struct through its `next`, so the drive writes `for (e, p, v) in query2(world, position, velocity)`.
- **A column of any type can't be kept.** jecs keeps every component's column in one table of `any`. Rivet has no `any`, so `Component[T]` holds its own columns, and the archetype moves a row through a function each component made when it was created (`move_row`, a closure over its columns).
- **A field's default couldn't read a `let`.** The port wrote 256 for `HI_COMPONENT_ID`. Fixed after: a default reads a `let` whose value is written out, `max_id: int = HI_COMPONENT_ID`.
- **The optimizer read before a loop that may not run.** A query's `self.a.columns` read was moved above the `while`, so it was read at every `next()`, even when the loop ran no turn. Fixed after: the reads moved out of a `while` go under an `if` of its test.
