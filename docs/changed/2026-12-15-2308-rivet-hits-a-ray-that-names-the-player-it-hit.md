# `rivet.hits`: a ray that names the player it hit

Every game built the same params, then climbed from the part to the player. [Rays and swings](../guides/areas.md#rays-and-swings)

```luau,before
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { character }
local result = workspace:Raycast(from, to - from, params)
```

```rivet,new
use rivet.hits.{ray}

fn shoot(body: Character, from: Vector3, to: Vector3) {
    let hit = ray(from, to, except: [body]) ?? return

    if let victim = hit.player {
        print("{victim.Name} is hit")
    }
}

on Players.spawned |_, character| {
    shoot(character, Vector3(0, 5, 0), Vector3(0, 5, 50))
}
```
