# The 50,000-enemy step

Game 2's speed check (plan.md, hard limits 2 and 3). [main.rivet](main.rivet) is
[examples/wave-defense](../../examples/wave-defense/main.rivet)'s `step` and `fire`, unchanged but
for the parts, players and coins, on 50,000 enemies: an eighth hitting a wall, an eighth stunned,
an eighth dead, the rest walking the path's five legs, with 20 turrets and 7 walls. It times 60 steps
seven times and prints the middle timing and what the world holds after.

- [bar.luau](bar.luau) is the bar: the same step written by hand for speed, with one list per field,
  as carried/bench/wave-step found fastest.
- [bar-tables.luau](bar-tables.luau) is the bar with one table per enemy, as Rivet keeps them. It
  splits the gap into where the fields live and how the code is written.
- [stand-in.luau](stand-in.luau) makes `Vector3.new` Luau's `vector.create` off Roblox. On Roblox a
  Vector3 is that vector type.

Every form prints the same world after its steps, so they do the same work.

## Results, 2026-12-14

Off Roblox, Luau 0.750 ([bench.out](bench.out), middle of five runs, `sh bench.sh`):

| | Interpreted, -O2 | Native, --codegen -O2 |
|---|---|---|
| Rivet | 5.62 ms | 2.08 ms |
| bar with a table per enemy | 4.39 ms | 1.74 ms |
| bar | 3.78 ms | 1.21 ms |
| Rivet ÷ bar | 1.49 | 1.72 |

On Roblox 0.750 ([roblox.out](roblox.out), middle of three tasks each): Rivet 6.50 ms, bar with a
table per enemy 5.52 ms, bar 3.42 ms. One task's timing moves by up to 40% from the next, and
`--!native` made no difference inside a Luau execution task.

**Hard limit 3 holds:** a step takes a third of a 60 Hz frame at most, interpreted, on Roblox.
**Hard limit 2 does not yet:** Rivet is 1.5 to 1.7 times slower than the bar. Of that, about a
third is code and two thirds where the fields live:

- **Code (Rivet against the table-per-enemy bar, 1.2 to 1.3).** An enum case with data is a new
  table, `{"Hitting", building, 3}`, made on every swing and read through `goal[1]`; the bar keeps
  the case and its data in the enemy's own fields. `PATH[enemy.next]` is read twice, each time with
  its past-end check, which the line above already makes needless. `enemy.position` is read three
  times.
- **Where the fields live (the two bars, 1.2 to 1.4).** One list per field beats a table per enemy.

Two fixes went in with this check: `.Magnitude` and `.Unit` of a Vector3 are written
`vector.magnitude` and `vector.normalize` (same results on Roblox for every value tried, two to three
times faster), and functions are written `local function` where nothing above names them, so Luau
inlines them (that alone took Rivet from 6.5 to 5.6 ms interpreted, 2.7 to 2.1 native). Closing the rest is compiler work of its
own: enum data kept in the struct's fields, reads shared within a step, and lists of structs kept
one list per field.
