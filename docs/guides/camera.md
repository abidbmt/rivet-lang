# A camera that never fights the player

<!-- guide 215
job: behind the shoulder, through a sight, in a car, from above: ranked rules, no cut between them, and never in a wall
luau: one long `RenderStepped` function of `if`s, or the PlayerModule forked
-->

Behind the shoulder, through a sight, in a car, above a friend after a death: most games have four or five views. Written by hand they become one long function of `if`s that cuts from one to the next and ends up inside walls. This guide makes three of them in about 10 minutes, each a few lines, with `rivet.camera`.

## 1. The first view

Each view is a rule: a function that says what the player should see now, as a `View`, or `nil` when it wants nothing.

```rivet
use rivet.camera.{View, Views, level}
use rivet.gaze.{Gaze}

client input struct Look {
    @keys(.MouseRightButton, .ButtonL2, touch: "Aim")
    aim: bool
}

client let gaze = Gaze(mouse: 0.25, view: 70)

client fn shoulder(_: number) -> View? {
    let body = Players.LocalPlayer?.Character ?? return nil
    let head = body.HumanoidRootPart.Position + Vector3(0, 2.5, 0)
    View(from: head, way: gaze.frame(), aside: 2.5, back: 11)
}
```

`from` is the head, a place that is never in a wall. The camera stands `aside` studs to the right of it and `back` studs behind. `way` is where the player's hand looks, here from [`rivet.gaze`](../../framework/gaze.rivet).

An eye is the same without `aside` and `back`.

## 2. The next one

Looking through a sight is nearer and narrower, and comes faster:

```rivet
client fn sight(_: number) -> View? {
    if not Look.aim.GetState() {
        return nil
    }

    let body = Players.LocalPlayer?.Character ?? return nil
    let head = body.HumanoidRootPart.Position + Vector3(0, 2.5, 0)
    View(from: head, way: gaze.frame(), aside: 2, back: 5, wide: 45, comes: 0.15)
}
```

And whoever has fallen sees the place from above:

```rivet
client fn dead(_: number) -> View? {
    let body = Players.LocalPlayer?.Character ?? return nil

    if body.Humanoid.Health > 0 {
        return nil
    }

    View(from: body.HumanoidRootPart.Position, way: gaze.frame() * CFrame.Angles(-0.6, 0, 0), back: 16, comes: 0.8)
}
```

## 3. Who wins

One list ranks them. In every frame the first that wants the picture has it:

```rivet
client let views = Views(rules: [("dead", dead), ("sight", sight), ("shoulder", shoulder)])

client {
    gaze.run(Look)

    -- While you build the game: which rule has the picture.
    views.explain()

    on RunService.PreRender |dt| {
        views.draw(dt)
    }
}
```

That is all of it. Nobody pushes a view or takes it away again, so none is ever left behind.

- **From one to the next it glides.** `comes` is about how many seconds that takes. A new view takes over from where the picture is now, also in the middle of another glide.
- **The hand always wins.** What the mouse turns is seen in the same frame, on the way too.
- **It is never in a wall.** It draws in before a wall is in the way, and goes back out slowly. A post that passes between doesn't move it.
- **Too far to glide**, over 40 studs, behind a wall, or into and out of a view with `inside: true`, as a seat in a car, the picture goes dark for a third of a second instead.

`views.explain()` shows, in Studio and never to a player, which rule has the picture, what it asks for and what it gets:

```text
  dead: wants nothing
> sight
  shoulder: not asked

wants: 5.0 back, 2.0 aside, 45.0 degrees
a wall: 3.1 back, 2.0 aside
```

## 4. In a car

What turns the player without their hand goes in `rides`. In a seat the picture turns with the car. From behind, `lags` lets it come after the car, by so much of the way a second:

```rivet
client var car: Model? = nil

client remote fn sit_in(seat: Model?) {
    car = seat
}

client fn from_seat(_: number) -> View? {
    let at = (car ?? return nil).GetPivot()
    View(from: (at * CFrame(-1.5, 2, 0)).Position, way: gaze.frame(), rides: at.Rotation, inside: true)
}

client fn from_behind(_: number) -> View? {
    let at = (car ?? return nil).GetPivot()
    View(from: at.Position + Vector3(0, 5, 0), way: gaze.frame(), rides: level(at), lags: 5, back: 25)
}
```

`level(at)` is the way the car points, without how it leans. With `inside: true` the picture doesn't fly through the car's sides when one gets in or out: it goes dark for a blink.

## 5. From above

`Above` is the view of a game of many units: `pan` moves it, the wheel zooms, and the mouse moves it at the screen's edge.

```rivet
use rivet.camera.{Above, ground_at}

client let above = Above(from: Vector3.zero, to: Vector3(500, 0, 500))

client fn map(dt: number) -> View? {
    above.view(Vector2.zero, dt)
}

client fn under_the_mouse() -> Vector3? {
    ground_at(UserInputService.GetMouseLocation())
}
```

Give `view` what the keys say, as `Pan.move.GetState()`, and call `above.run()` once.

## 6. Only for a moment

A game that plays with Roblox's own camera can borrow the picture. Say `borrows: true`, and Roblox's camera has it again as soon as no rule wants it. Here it shows who caught you, for two seconds:

```rivet
use rivet.camera.{View, Views}

client var catcher: BasePart? = nil

client remote fn caught_by(who: BasePart) {
    catcher = who
    await task.wait(2)
    catcher = nil
}

client fn caught(_: number) -> View? {
    let who = catcher ?? return nil
    View(from: who.Position + Vector3(0, 2, 0), way: CFrame.Angles(0, math.pi, 0) * who.CFrame.Rotation, back: 10)
}

client let views = Views(rules: [("caught", caught)], borrows: true)

client {
    on RunService.PreRender |dt| {
        views.draw(dt)
    }
}
```

## Good to know

- **Where a shot goes is never the camera's to say.** The picture may still be on its way, or shake. Aim along `views.at`, the eye the rule asked for, or better along what your step says.
- **Whose view.** With `of: man.id`, another body is another view, though the rule is the same: after a new start the picture doesn't fly across the map.
- **Your own ground.** Walls are Roblox's parts that collide and aren't seen through; characters never are. `except: [folder]` leaves out more. A game with its own ground gives `free: |from, to| ...`, how much of the way is free, from 0 to 1.
- **A shake** goes on top: `views.draw(dt, shake: shaken())`, with [`rivet.effect`](hits.md).
- **Roblox's camera** is off from the first frame that a rule wants. When no rule wants one, the last picture stays, unless the game [borrows it](#6-only-for-a-moment).
- **What hangs before the camera**, as the haze of [`rivet.daylight`](sky.md) does, hears `camera.GetPropertyChangedSignal("CFrame")`. Put there once in `PreRender`, it stays where the camera looked before a cutscene or a test turned it.
- **Pillars, trees and lamps** turn see-through while they stand between the camera and the player, or right before the camera: give those parts a tag, and name it, `Views(rules: [...], clears: "Pillar")`. One close to the camera goes altogether. `views.sees = [enemy]`, set each frame, does the same for what hides an enemy.
- **With a wall at the shoulder** there is no room beside the head, so the camera looks over it instead.
- **A camera close behind a body in narrow passages** needs its own rule, and `through: true` lets a game bring one. What a player called unstable in the crypt was a camera that also looked down, rose and saw wider whenever a wall came, and one that went into a wall which was then hidden. [behind.rivet](../../examples/crypt/behind.rivet) leaves the hand's look alone and changes only how far behind it is: in before the wall is there, slowly back out, and never into stone. Beside a single wall that leaves no room behind the right shoulder it looks over the left one, and stays there for a while. What it costs: with a wall right behind the player, who stands straight beside them is out of the picture, so [signs.rivet](../../examples/crypt/signs.rivet) marks a blow from there.
- **Bodies in the way.** `in_the_way(at, eye, of)` says how much of a body to see through, from 0 to 1: one right before the camera, or one between it and the player. Set it as each part's `LocalTransparencyModifier`, the player's own body among them:

```rivet
use rivet.camera.{in_the_way}

client fn see_past(body: Model, head: Vector3) {
    let camera = workspace.CurrentCamera ?? return
    let clear = in_the_way(body.GetPivot().Position, camera.CFrame.Position, head)

    for thing in body.GetDescendants() {
        if let part = thing as? BasePart {
            part.LocalTransparencyModifier = clear
        }
    }
}
```
