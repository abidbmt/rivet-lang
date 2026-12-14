# Port: Chickynoid's movement step

[Chickynoid](https://github.com/easy-games/chickynoid) at `8c3b643526` (MIT, Copyright (c) 2021 MrChickenRocket, [original/LICENSE](original/LICENSE)) is a server-authoritative character with client prediction: one fixed step that the server and the client both run, and that the client runs again from a saved state when the server disagrees. [original/](original/) holds `Simulation.lua` and `MathUtils.lua`, unchanged.

**Result, 2026-12-14.** [simulation.rivet](simulation.rivet), 392 lines of code against the original's 567, prints the original's 92 lines at every level, off Roblox and on real Roblox, and the original prints them on real Roblox too.

| File | What it is |
|---|---|
| [world.luau](world.luau), [world.rivet](world.rivet) | What the rest of Chickynoid gives the step, for each side: a small sweep against boxes (the real one is 914 lines, with terrain), and a CharacterData that keeps what the step writes |
| [play.luau](play.luau), [main.rivet](main.rivet) | The drive: one character for 900 steps of 1/60 s, through a floor, a step it climbs, a wall it slides along, a platform it jumps onto, a push, then seeded random input; at step 460 the client's replay, 30 steps again from the state saved at 430 |
| [stand-in.luau](stand-in.luau) | Vector3 and Vector2 as Luau's vector and RunService a server's, for the port off Roblox |
| [expected.out](expected.out) | What the original prints on real Roblox |

`python3 ports/run.py chickynoid` runs both on real Roblox. `cargo test` runs the port off Roblox.

## Where Rivet hurt

- **A struct couldn't be copied.** The replay saves the state and the constants, and reads them back; `State` and `Constants` each had a `copy()` of 12 and 14 lines that named every field, where the original calls `DeltaTable:DeepCopy`. Fixed after: every struct has `copy()`.
- **A function can't be kept in a table and called by name.** The original registers its move states, `RegisterMoveState("Walking", self.MovetypeWalking, …)`, and calls the current one; the port has the one state the original registers and `if self.state.move_state == 0 { self.move_walking(cmd) }`. An `enum` of states with a `match` is the Rivet way once there are more.
- **A tuple couldn't be taken apart into `var`s.** The port wrote `let (walk_pos, moved_vel, hit_something) = …` and then `var walk_vel = moved_vel`. Fixed after: `var (walk_pos, walk_vel, hit_something) = …`.

## Where it helped

- **What a step gives is written down.** `do_step_up` gives `(number, Vector3, Vector3)?`, where the original gives a table with `stepUp`, `pos` and `vel` or `nil`, and `if let (step_up, pos, vel) = self.do_step_up(…)` takes it apart; the compiler writes it as Luau's several values, with no table.
- **`Crashland` is an enum** where the original compares `Enums.Crashland` numbers, and the `match` on it has to name every case.

Not timed in this Rivet.
