# A gearbox has an engine of its own

The engine was three numbers, so it had nothing to feel: no weight, no idle, no heat. Now it is an `Engine` with the curve off its own page, and what a game adds to it is there to feel: a turbo, water and oil, a fluid coupling. `.Straight` is as it was. [An engine to feel](../guides/cars.md#an-engine-to-feel)

```rivet,before
let motor = Motor.Geared(Gearbox(pull: 245, power: 71000, fast: 3600, gears: [70, 39, 22, 13, 8]))
```

```rivet,new
use rivet.car.{Gearbox, Motor}
use rivet.engine.{Engine}

let motor = Motor.Geared(Gearbox(
    engine: Engine(curve: [(800, 214), (1600, 245), (2600, 231), (3600, 188)]),
    gears: [70, 39, 22, 13, 8],
))
```
