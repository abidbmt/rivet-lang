# One that fails stops nobody else

A game's soldiers think in one loop, and an error in one of them left all those after them standing still. With `each` of `rivet.each`, the one that failed misses their turn, and everybody else goes on. `return` ends one's turn, as `continue` did.

```rivet,before
for guard in guards {
    if guard.asleep {
        continue
    }

    guard.at += guard.way * dt
}
```

```rivet,new
use rivet.each.{each}

struct Guard {
    way: Vector3
    at: Vector3 = Vector3.zero
    asleep: bool = false
}

let guards = [Guard(way: Vector3.xAxis), Guard(way: Vector3.zAxis)]

on RunService.Heartbeat |dt| {
    each(guards, |guard| {
        if guard.asleep {
            return
        }

        guard.at += guard.way * dt
    })
}
```
