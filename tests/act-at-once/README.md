# The tests of `rivet.act`

The library is [framework/act.rivet](../../framework/act.rivet), its page [act.md](../../framework/act.md). `cargo test --test act_at_once` runs each folder, and [act-attack/](../act-attack/README.md), which tries to break it; the car runs on main alone (`RIVET_LONG=1`).

| | |
|---|---|
| `fight/` | The sword fight of the overhaul's trial with both of its changes: 26 behaviours, and what 200 fighters cost |
| `car/` | The car of the car trial, driven, crashed and shoved at 100 ms |
| `dash/` | The game on the library's page, word for word |
| `edges/` | The library alone: lost and late messages, machines that stand still, what is told to whom, hostile bytes |
| `hands/` | What a player's hands hold, on its way to the server: each kind, what may be `nil` through lost messages, and what it costs |
| `since/` | A `Since` in every place a thing can hold one: as old on every side, on a server just started as after a week |
| `kept/` | `Until`, in a thing and in none, and `beside`: as long on every side, and gone with its thing |
| `stops/` | Steps and a sound that are wrong on purpose: each test here must fail |
| `wire.rivet` | In each folder the same: a network inside one program, for a real server, where no player's client runs |

```sh
rivet test tests/act-at-once/fight --ping 150 --loss 2
python3 tests/act-at-once/on_roblox.py               # the 26 behaviours on a real server, 5 runs; --perfect, --cost
python3 tests/act-at-once/mistakes.py                # 34 mistakes in the fight, 3 minutes: numbers run some
python3 tests/act-at-once/library_mistakes.py        # 112 faults in the library, 10 minutes: numbers run some
```
