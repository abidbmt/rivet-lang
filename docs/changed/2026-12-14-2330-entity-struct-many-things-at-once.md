# `entity struct`: many things at once

A thousand stars as a thousand tables is slow. An entity's fields are kept together, and a loop over them is fast. [Many things at once](../guides/entities.md)

```rivet,before
struct Star {
    height: number
}

let stars: [Star] = []
stars.push(Star(height: 100))
```

```rivet,new
entity struct Star {
    height: number
}

Star.add(height: 100)

on RunService.Heartbeat |dt| {
    for star in Star {
        star.height -= dt * 40

        if star.height < 0 {
            Star.remove(star)
        }
    }
}
```
