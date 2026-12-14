# Port: jecs's archetype table and query walk

[jecs](https://github.com/Ukendio/jecs) at `6a5ef656fb` (MIT, [original/LICENSE](original/LICENSE)) is an entity component system for Roblox built on archetypes: entities with the same components share a table, a column per component. [original/jecs.luau](original/jecs.luau) is the whole library, unchanged. The port is the piece a game's step uses: entities, adding a component (the archetype graph's edges and moving a row), setting and getting, and a query over one or two components, with `without`.

**Result, 2026-12-14.** [jecs.rivet](jecs.rivet), 252 lines of code, prints what jecs prints at every level. Interpreted it is level with jecs; natively jecs is 1.25 times as fast.

| File | What it is |
|---|---|
| [drive.luau](drive.luau), [main.rivet](main.rivet) | The drive: 300 entities, every one with a position, every second a velocity, every third health; 4 steps move what has a velocity and wear down the health of what has none; each walk is hashed in the order it runs |
| [expected.out](expected.out) | What jecs prints |
| [stand-in.luau](stand-in.luau) | Vector3 as Luau's vector, for the port off Roblox |

## Speed

Measured once by hand, Luau 0.750, with 50,000 entities and 20 steps (`N` and `STEPS` set before each drive), five runs each: interpreted (-O2), jecs 88 to 124 ms and the port 97 to 114 ms; natively, jecs about 62 ms and the port about 77.

## Where Rivet hurt

- **A query can't be walked with `for`.** jecs's query is an iterator, `for e, p, v in world:query(Position, Velocity)`. Rivet has no way for a type to be walked, so the port's query has `next()`, giving `(int, A, B)?`, and the drive walks it with `while let (e, p, v) = moving.next()`. `while let` and `if let (a, b)` were built here for it.
- **A column of any type can't be kept.** jecs keeps every component's column in one table of `any`. Rivet has no `any`, so `Component[T]` holds its own columns, and the archetype moves a row through a function each component made when it was created (`move_row`, a closure over its columns).
- **A field's default can't read a `let`.** `max_id: int = HI_COMPONENT_ID` is refused; the port writes 256.
- **The optimizer reads before a loop that may not run.** A query's `self.a.columns` read is moved above the `while`, so it is read even when there is no archetype to walk.
