# `climbs` of `rivet.camera` is gone

With a wall behind the player it lifted the camera, looked down and saw wider, so that the player stayed in the picture. The one who played called that unstable: the picture tilted without their hand. A game with narrow passages and its camera close behind works out how far back there is room, and says `through: true`. [behind.rivet](../../examples/crypt/behind.rivet) does it for the crypt.

```rivet,before
View(from: chest, way: way, aside: CAMERA_ASIDE, back: back, climbs: true)
```

```rivet,new
let (from, aside, out) = behind.frame(feet, way, back, dt)
View(from: from, way: way, aside: aside, back: out, through: true)
```
