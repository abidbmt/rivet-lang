# The 50,000-enemy step

Game 2's speed check (plan.md, hard limits 2 and 3). [main.rivet](main.rivet) is
[examples/wave-defense](../../examples/wave-defense/main.rivet)'s `step` and `fire`, unchanged but
for the parts, players and coins, on 50,000 enemies: an eighth hitting a wall, an eighth stunned,
an eighth dead, the rest walking the path's five legs, with 20 turrets and 7 walls. It times 60 steps
seven times and prints the middle timing and what the world holds after.

- [bar.luau](bar.luau) is the bar: the same step written by hand for speed, with one list per field,
  as carried/bench/wave-step found fastest.
- [bar-tables.luau](bar-tables.luau) is the bar with one table per enemy, as Rivet kept them before
  -O1 kept a list of structs by field (-O0 still does). It shows what the layout alone is worth.
- [stand-in.luau](stand-in.luau) makes `Vector3.new` Luau's `vector.create` off Roblox. On Roblox a
  Vector3 is that vector type.

Every form prints the same world after its steps, so they do the same work.

## Results, 2026-12-14, game 12

Game 12's check, after entity structs. The step uses none, and its Luau is byte for byte what game
11's compiler wrote, so its timings stand. Game 12's own speed check is the
[50,000-mote step](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/bench/mote-step/README.md).

## Results, 2026-12-14, game 10

Game 10's check, after whole ints, generic functions and threads that name their Rivet lines. The
step changed in one place: `key_of` and `build` test their `math.floor` sums for an infinity or NaN.
A test after each `math.floor` first cost a third (4.46 ms against the bar's 3.25 interpreted, 1.64
against 1.07 native), since `key_of` was no longer inlined; one test per sum costs about 2%. Off
Roblox ([bench-game10.out](bench-game10.out), middle of nine runs, taking turns): Rivet 3.63 ms
against the bar's 3.42 interpreted, 1.09 against 1.16 native; the bar with a table per enemy 4.00 and
2.08. Twelve more turns of game 9's step, game 10's and the bar: 3.37, 3.43 and 3.27 ms. On Roblox
0.750, taking turns: Rivet 3.47 and 3.46 ms, the bar 3.50 and 3.37. Rivet stays level with the bar on
Roblox and native, and hard limit 3 holds.

## Results, 2026-12-14, game 9

Game 9's check, after Results, `try`, `?.`, `!` and `rivet fmt` (the step uses none of them). The
step's Luau is byte for byte what game 8's compiler wrote. Off Roblox
([bench-game9.out](bench-game9.out), middle of nine runs, taking turns): Rivet 3.20 ms against the
bar's 3.19 interpreted, 1.06 against 1.05 native; the bar with a table per enemy 3.74 and 1.57. On
Roblox 0.750, taking turns: Rivet 3.41 and 3.43 ms, the bar 3.40 and 3.38. Rivet stays level with the
bar, and hard limit 3 holds.

## Results, 2026-12-14, game 8

Game 8's check, after tests written in Rivet (a test is left out of the game's Luau). The step's Luau
is byte for byte what game 7's compiler wrote. Off Roblox ([bench-game8.out](bench-game8.out), middle
of nine runs, taking turns): Rivet 3.40 ms against the bar's 3.42 interpreted, 1.14 against 1.27
native; the bar with a table per enemy 4.22 and 1.69. On Roblox 0.750, taking turns: Rivet 3.49 and
3.62 ms, the bar 3.38 and 3.35. The same Luau measured 4.01 and 3.74 against 3.68 and 3.84 for game 7,
so the gap is the shared machine's noise. Rivet stays level with the bar, and hard limit 3 holds.

## Results, 2026-12-14, game 7

Game 7's check, after files, kept rows and smaller `.mine` sends. The step's Luau is byte for byte
what game 6's compiler wrote. Off Roblox ([bench-game7.out](bench-game7.out), middle of nine runs,
taking turns): Rivet 3.79 ms against the bar's 3.73 interpreted, 1.23 against 1.22 native; the bar with
a table per enemy 4.23 and 1.71. On Roblox 0.750, taking turns: Rivet 4.01 and 3.74 ms, the bar 3.68
and 3.84. Rivet stays level with the bar, and hard limit 3 holds.

## Results, 2026-12-14, game 6

Game 6's check, after the screens work (the step makes no screen, so nothing in it follows or is
made again). Off Roblox ([bench-game6.out](bench-game6.out), middle of nine runs, taking turns):
Rivet 3.25 ms against the bar's 3.20 interpreted, 1.04 against 1.03 native; the bar with a table per
enemy 3.74 and 1.57. On Roblox 0.750: Rivet 4.00 and 4.19 ms, the bar 3.78 and 4.00, taking turns.
Rivet stays level with the bar, and hard limit 3 holds.

## Results, 2026-12-14, game 5

Game 5's check, after the saving work (the step saves nothing). Off Roblox
([bench-game5.out](bench-game5.out), middle of nine runs, taking turns): Rivet 3.23 ms against the
bar's 3.21 interpreted, 1.04 against 1.03 native; the bar with a table per enemy 3.68 and 1.51. On
Roblox 0.750: Rivet 4.22 and 4.34 ms, the bar 4.43 and 4.14. Rivet stays level with the bar, and
hard limit 3 holds.

## Results, 2026-12-14, game 4

Game 4's check, after `await`, `spawn` and `until` went in (the step uses none of them; its `until`
fields are now `ends`). Off Roblox ([bench-game4.out](bench-game4.out), middle of nine runs, taking turns):
Rivet 3.18 ms against the bar's 3.17 interpreted, 1.04 against 1.04 native; the bar with a table per
enemy 3.69 and 1.91. On Roblox 0.750, through `tools/roblox-run.py`: Rivet 4.80, 4.79 and 5.13 ms,
the bar 4.51 and 4.81 (a third task was refused with 429). Rivet stays level with the bar, and hard
limit 3 holds.

## Results, 2026-12-14, after the storage and shared reads work

Off Roblox, Luau 0.750 ([bench.out](bench.out), middle of nine runs, taking turns, `sh bench.sh`):

| | Interpreted, -O2 | Native, --codegen -O2 |
|---|---|---|
| Rivet | 3.88 ms | 1.26 ms |
| bar with a table per enemy | 5.17 ms | 1.83 ms |
| bar | 3.90 ms | 1.25 ms |
| Rivet ÷ bar | 1.00 | 1.01 |

The best of 21 timings in one process, the steadiest number this machine gives, says the same:
Rivet 2.92 to 2.93 ms against the bar's 2.90 to 2.97 interpreted, 0.95 against 0.96 to 0.98 native,
over three sets of turns.

On Roblox 0.750 ([roblox.out](roblox.out), middle of five tasks each): Rivet 5.17 ms, bar 5.29 ms,
bar with a table per enemy 6.81 ms. Tasks still move by up to 40% from one to the next, and
`--!native` still makes no difference.

**Hard limit 3 holds, and Rivet is level with the bar (hard limit 2):** the two differ by less than
the machine's noise, in a third of a 60 Hz frame on Roblox, because Rivet now writes the bar's code: one list per field, the case and its values in the enemy's own fields, every read made
once, the path and grid read into locals before the loop. What is left, in Rivet's step and not the
bar's:

- `PATH[enemy_next] or rivet_past_end(PATH, enemy_next)`: the past-end check. The line above rules
  out the far end; nothing yet proves `next` is at least 1, so the check stays (hard limit 2: checks
  the compiler cannot prove never fire stay).
- A `match` arm reads all its values at its top: the Hitting arm reads `next_swing` even when the
  building is gone.

Taking both out by hand moved nothing past the noise.

## Results, 2026-12-14, game 2 as first merged

| | Interpreted, -O2 | Native, --codegen -O2 |
|---|---|---|
| Rivet | 5.62 ms | 2.08 ms |
| bar with a table per enemy | 4.39 ms | 1.74 ms |
| bar | 3.78 ms | 1.21 ms |
| Rivet ÷ bar | 1.49 | 1.72 |

On Roblox: Rivet 6.50 ms, bar with a table per enemy 5.52 ms, bar 3.42 ms. An enum case with data
was a new table on every change, `PATH[enemy.next]` and `enemy.position` were read more than once,
and one table per enemy is slower than one list per field. Two fixes went in with the check:
`.Magnitude` and `.Unit` of a Vector3 are written `vector.magnitude` and `vector.normalize`, and
functions are written `local function` where nothing above names them, so Luau inlines them (6.5 to
5.6 ms interpreted, 2.7 to 2.1 native).
