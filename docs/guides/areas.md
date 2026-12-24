# Areas and hits

Lava that burns while you stand in it, a hill you hold, a pebble that hits the first player in its way. In Luau, that is `Touched` and `TouchEnded`, which fire many times a step and miss players who stand still, `GetPlayerFromCharacter` on every part that bumps, a table of who is in, and `RaycastParams` filled by hand; or ZonePlus or QuickZone. In Rivet, a part says who is in it, and `rivet.hits` finds what a ray or a swing meets.

## Who is in a part

`on part.entered |player, stay|` runs once when a player comes into the part, and not again until they leave. `stay` is a `Lifetime` that ends when they step out, die, leave the game, or when the part goes:

```rivet
tag struct Lava: Part {
    burn: number = 40
}

on Lava.added |lava| {
    on lava.entered |player, stay| {
        let body = player.Character ?? return

        on RunService.Heartbeat until stay |dt| {
            body.Humanoid.TakeDamage(lava.burn * dt)
        }
    }
}
```

A player is in a part while their body overlaps the part's box. The body is a box as wide and deep as their root part, from half a stud under their feet up to their head, so standing on a part counts. Only a living character counts. Rivet works this out each frame from where the bodies and the parts are, not from `Touched`, so an anchored part, a part moved by code, or one that is `CanCollide: false` counts the same.

A body can go through a thin part between two frames: a player falling at 120 studs a second moves 2 studs a frame. Rivet follows the way each body went since the last frame, so a fall through a finish line, a dash or a car still comes in, and goes out in the same frame: `entered` runs and its `stay` ends at once. A body put somewhere by code, by `PivotTo` or a spawn, moves without the speed to get there, so a teleport comes into nothing on the way.

A part is its box: a ball or a cylinder counts as the box around it. A part outside the Workspace holds nobody.

## Who is in it now

`part.players()` is the list of who is in it now, worked out at each call:

```rivet
let crown = Part(
    Size: Vector3(14, 6, 14),
    Position: Vector3(0, 3, 0),
    Anchored: true,
    CanCollide: false,
    CanQuery: false,
    Parent: workspace,
)

fn holder() -> Player? {
    let inside = crown.players()

    if inside.len() == 1 {
        inside[1]
    } else {
        nil
    }
}
```

A part that only marks an area says `CanCollide: false`, so players walk through it, and `CanQuery: false`, so rays pass through it.

## Pays once

A coin that pays once destroys itself, which ends its handler:

```rivet
fn drop_coin(at: Vector3) {
    let coin = Part(
        Shape: .Ball,
        Size: Vector3(2, 2, 2),
        Position: at,
        Anchored: true,
        CanCollide: false,
        Parent: workspace,
    )

    on coin.entered |player| {
        coin.Destroy()
        print("{player.Name} took a coin")
    }
}
```

## Rays and swings

`rivet.hits`, part of Rivet's framework, has three:

- `ray(from, to, except: [body])` gives the first part a ray meets, as a `Hit`: the `part`, the point `at`, the face's `normal`, and the `player` whose body it is, or `nil`. It skips each Instance in `except` and all inside it. As on Roblox, a ray passes through a part it starts inside or exactly on the face of, and misses one whose face it ends on; but a point found with a turned part's `CFrame` can be a hair outside its face, so to find what is under a part, put the part in `except`.
- `player_of(part)` is the player whose character holds a part, however deep.
- `players_near(at, reach, except: [player])` is every living player whose root is within `reach` studs of `at`, nearest first.

```rivet
use rivet.hits.{ray, players_near}

fn sling(player: Player) {
    let body = player.Character ?? return
    let root = body.HumanoidRootPart
    let hit = ray(root.Position, root.Position + root.CFrame.LookVector * 90, except: [body]) ?? return

    if let other = hit.player {
        print("{player.Name} hit {other.Name}")
    }
}

fn shove(player: Player) {
    let root = player.Character?.HumanoidRootPart ?? return

    for other in players_near(root.Position + root.CFrame.LookVector * 3, 3.5, except: [player]) {
        print("{player.Name} shoves {other.Name}")
    }
}
```

`workspace.Raycast` is there too, for what `ray` doesn't do. It gives a `RaycastResult?`, and a `RaycastParams`' fields are set as an Instance's are.

## Testing it

None of this needs Roblox's physics, so a test moves players and checks, off Roblox and on a real server alike:

```rivet
test("lava burns while you stand in it") {
    Lava.add(Part(
        Size: Vector3(10, 1, 10),
        Position: Vector3(0, 0.5, 40),
        Anchored: true,
        Parent: workspace,
    ))

    let ana = await join("Ana", at: Vector3(0, 3, 40))
    await task.wait(0.5)
    expect(ana.Character!.Humanoid.Health < 100)
}

test("the crown holds whoever stands in it") {
    let bo = await join("Bo", at: Vector3(0, 3, 0))
    await task.wait(0.1)
    expect(holder() == bo)
}
```

[Testing](testing.md) has more on tests with players.
