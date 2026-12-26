# `climbs` of `rivet.camera` is gone

With a wall behind the player it lifted the camera, looked down and saw wider, so that the player stayed in the picture. The one who played called that unstable: the picture tilted without their hand. A game with narrow passages and its camera close behind works out how far back there is room, and says `through: true`. [behind.rivet](../../examples/crypt/behind.rivet) does it for the crypt.

```rivet,before
use rivet.camera.{View}

fn behind(chest: Vector3, way: CFrame) -> View {
    View(from: chest, way: way, aside: 2.7, back: 10, climbs: true)
}
```

```rivet,new
use rivet.camera.{View}

-- `room` is how far back there is room, as the game's own walls say.
fn behind(chest: Vector3, way: CFrame, room: number) -> View {
    View(from: chest, way: way, aside: math.min(room * 0.7, 2.7), back: room, through: true)
}
```
