# `entity struct` is a plain struct in a list

A plain struct is fast by the thousand now: 50,000 enemies, each handed to a function, take 2.0 ms a step on Roblox's servers, and took 4.3 as an `entity struct`. In one loop that does it all, 10,000 bullets cost 0.2 ms more a step. So `entity struct`, with its `add`, `remove`, `has` and `len`, is gone. Writing it is an error that shows the plain way, and it is rewritten by hand: only you know the list's name. [Many things at once](../guides/entities.md)

```rivet,before
entity struct Star {
    at: Vector3
    age: number = 0
}

Star.add(at: Vector3(0, 100, 0))

on RunService.Heartbeat |dt| {
    for star in Star {
        star.age += dt

        if star.age > 3 {
            Star.remove(star)
            continue
        }

        star.at -= Vector3(0, 40, 0) * dt
    }
}
```

```rivet,new
struct Star {
    at: Vector3
    age: number = 0
}

let stars: [Star] = []
stars.push(Star(at: Vector3(0, 100, 0)))

on RunService.Heartbeat |dt| {
    stars.retain(|star| {
        star.age += dt
        star.at -= Vector3(0, 40, 0) * dt
        star.age < 3
    })
}
```

Where another thing keeps one, it can't ask `Star.has(star)`: the star gets a `gone: bool = false`, set as it is taken out.

```rivet,before
if Star.has(goal) {
    follow(goal)
}
```

```rivet,piece
if not goal.gone {
    follow(goal)
}
```
