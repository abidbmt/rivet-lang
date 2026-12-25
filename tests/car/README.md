# The tests of `rivet.car`

The library is [framework/car.rivet](../../framework/car.rivet), its page [the guide](../../docs/guides/cars.md). `cargo test --test car` runs each folder but `world/` and `beside/`, which it only checks: wedges, unions, meshes, terrain and physics are on real servers alone.

| | |
|---|---|
| `alone/` | Five cars by their figures: standing on a slope, speed, braking, bends, a kerb, a thin post, walls, a car into another, a wheel gone |
| `engine/` | Three engines against their papers (a Daimler, an army truck, a Golf GTI), by itself and by hand, and hot, holed, without a cylinder, on a flat tyre. In `race.rivet` a made-up racing car, from the engine to four wheels that spin by themselves |
| `world/` | Roblox's real world: a wedge, a union's gate, a mesh, a pipe, a boulder, seams, terrain, crates, a hinged door, a gate, a person; and what a step costs |
| `pair/` | A driver 100 and 200 ms away, who presses four keys a fifth of a second late: how often the server puts their car right, and by how much. On a real server also among crates and doors. On main alone (`RIVET_LONG=1`) |
| `beside/` | Our car beside Roblox's own, on springs and hinges, in one place with the same keys: what 1, 10 and 40 cost the server and a driver's screen |
| `game/` | The guide's game with its messages packed as on Roblox: what goes over the wire beside 0, 9 and 39 other cars |

```sh
rivet test tests/car/alone --verbose
rivet test tests/car/game --verbose --ping 100 --loss 2
rivet test tests/car/world --roblox --verbose     # 20 s
rivet test tests/car/pair --roblox --verbose      # 90 s
rivet test tests/car/beside --roblox --verbose    # 60 s
```
