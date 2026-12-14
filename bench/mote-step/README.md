# The 50,000-mote step

Game 12's speed check, for entity structs (pains 36 and 38). [main.rivet](main.rivet) is
[examples/starfall](../../examples/starfall/README.md)'s mote: an `entity struct` of 50,000 motes that
fall, bounce and settle, through a function given each one, as Starfall's `drift` is. Each mote goes
out after five seconds and a new one is thrown, so about 170 come and go each step. It times 300
steps, a frame apart, five times, and prints the middle step, the slowest step of all, and what the
world holds after.

- [bar.luau](bar.luau) is the bar: the same step written by hand for speed, one list per field, a mote
  taken out by moving the last one into its place, and the function given the index. It checks
  nothing: an index kept past a removal reads another mote.
- [bar-tables.luau](bar-tables.luau) is the same with one table per mote, as a careful hand writes it
  without thinking of the collector, and as Rivet kept a list of structs whose items are passed to a
  function.
- [stand-in.luau](stand-in.luau) makes `Vector3.new` Luau's `vector.create` off Roblox, and
  `task.wait()` give back at once.

Every form prints the same world after its steps, so they do the same work.

```sh
sh bench/mote-step/bench.sh > bench/mote-step/bench.out     # off Roblox, nine runs each, taking turns
sh bench/mote-step/roblox.sh > bench/mote-step/roblox.out   # on Roblox, two rounds
```

## Results, 2026-12-14, game 12

Off Roblox ([bench.out](bench.out), Luau 0.750, middle of nine runs, taking turns):

| | step, interpreted | slowest, interpreted | step, native | slowest, native |
|---|---|---|---|---|
| Rivet | 4.50 ms | 11.5 ms | 2.70 ms | 8.4 ms |
| the bar | 4.00 ms | 10.5 ms | 2.68 ms | 8.2 ms |
| a table per mote | 4.60 ms | 17.9 ms | 3.67 ms | 14.8 ms |

On Roblox ([roblox.out](roblox.out), two rounds, each a Luau execution task in the test place):
Rivet 4.34 and 4.37 ms a step, slowest 8.7 and 9.3; the bar 3.91 and 3.90, slowest 6.7 and 8.7; a
table per mote 7.95 and 7.91, slowest 13.6 and 13.1. `--!native` changed nothing there (4.71 for
Rivet); the other native runs failed to start, as Open Cloud turned tasks away.

Rivet is level with the bar native, and 11 to 12% behind it interpreted: the gap is the handle
check, `if not mote_slot` and the `if mote then` of a slot that may be free, which the bar doesn't
make. It is faster than a table per mote everywhere, by 45% on Roblox, and its slowest steps are
about the bar's, where a table per mote's are half again longer: the collector's pauses of pain 38.

The way there, the same step, off Roblox, interpreted, single runs: handles mapped to rows packed
between frames, 10.6 ms (slowest 41.8); a slot per thing, every read through the handle (a prototype by hand), 9.1 to 9.9;
the slot found once per call, 6.8; given by the loop, 4.8; checked once per call, 4.50
([decisions.md](../../decisions.md)).

The 50,000-enemy step ([wave-step](../wave-step/README.md)) uses no entity struct, and its Luau is
byte for byte what game 11's compiler wrote, as is every earlier game's.
