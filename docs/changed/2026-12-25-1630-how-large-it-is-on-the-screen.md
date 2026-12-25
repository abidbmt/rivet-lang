# How large something is on the screen

`rivet.eye` says how many pixels a metre over there is, and whether a place can be on the screen. What nobody can tell needn't be worked out: on the road, far trucks turn their wheels in every second to eighth frame, forty of them take a third less work, and no part is more than a fifth of a pixel off. `eye_now` was in `rivet.figures` before, which brings the whole soldier into the game with it. [Do it less often](../guides/speed.md#do-it-less-often)

```rivet,before
struct Truck {
    body: Model
    at: CFrame
    sinks: number = 0
}

client fn sinks(at: CFrame) -> number {
    workspace.Raycast(at.Position, Vector3(0, -8, 0))?.Distance ?? 0
}

client fn draw(trucks: [Truck]) {
    for truck in trucks {
        truck.sinks = sinks(truck.at)
        truck.body.PivotTo(truck.at - Vector3(0, truck.sinks, 0))
    }
}
```

```rivet,new
use rivet.eye.{eye_now}

struct Truck {
    body: Model
    at: CFrame
    sinks: number = 0
}

client fn sinks(at: CFrame) -> number {
    workspace.Raycast(at.Position, Vector3(0, -8, 0))?.Distance ?? 0
}

client var frames = 0

client fn draw(trucks: [Truck]) {
    let eye = eye_now()
    frames += 1

    for truck in trucks {
        -- It goes up and down by centimetres. Under 15 pixels a metre, every eighth frame is enough.
        if eye.size(truck.at.Position) > 15 or frames % 8 == 0 {
            truck.sinks = sinks(truck.at)
        }

        truck.body.PivotTo(truck.at - Vector3(0, truck.sinks, 0))
    }
}
```
