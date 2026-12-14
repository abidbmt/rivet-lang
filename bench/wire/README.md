# Game 7's remotes, packed

`python3 bench/wire/run.py` builds [examples/keep](../../examples/keep/main.rivet) and runs
[game7.luau](game7.luau) on real Roblox with the packing and reading the compiler wrote for it:
the round as it is sent four times a second, the board of eight at a round's end, and a client's
buy. Each is weighed as a plain table, as Rivet sent it before 2026-12-14, and as the buffer it
packs into, by the model of RemotePacketSizeCounter from
[bench/targets/snapshot](../targets/snapshot/remote-stand-in.luau) (9 bytes a call, 5 more from a
client). `--off` runs it on Luau's own runtime instead.

## Results, 2026-12-14, on Roblox ([roblox.out](roblox.out))

| Remote | As a table | Packed | Packing | Reading |
|---|---|---|---|---|
| `show_round`, the round, `@latest` | 92 bytes | 19 bytes | 0.35 µs | 0.46 µs |
| `show_board`, eight lines | 505 bytes | 89 bytes | 2.12 µs | 3.42 µs |
| `buy`, from a client | 21 bytes | 17 bytes | 0.11 µs | 0.08 µs, checked |

The round is `@latest`, so its first two bytes number the call (decisions.md, 2026-12-14); it was
17 bytes before. A run earlier the same day timed the board at 1.74 and 2.87 µs with the same
code: Roblox's servers vary by a fifth, so compare times only within one run.

A remote of only numbers, strings, bools, vectors, colors, CFrames, Instances or Roblox's own
enums is not packed: Roblox sends those as tightly (a lone `Vector3` is 27 bytes a call either
way, 28 in a buffer).
