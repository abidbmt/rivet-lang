# A hammer hits a stone

<!-- guide 180
job: what a hit looks, sounds and feels like, said once and shown in one frame
luau: `ParticleEmitter`, `PointLight`, `Sound` and a camera shake, each started and cleaned up by hand
-->

A stone that takes five blows, first as a counter that works, then as something you want to do again. In Luau, each hit is a `ParticleEmitter`, a light, a sound, a tween and a camera shake, each started and cleaned up by hand, often a few frames apart. In Rivet, a hit is said once, as an `Effect`, and `show` lets all of it happen in one frame.

## It works, and nobody would do it twice

```rivet
client input struct Keys {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Strike")
    strike: bool
}

client let stone = Part(
    Size: Vector3(5, 4, 5),
    Position: Vector3(0, 2, -14),
    Anchored: true,
    Material: .Slate,
    Parent: workspace,
)

client var left = 5

client {
    on Keys.strike.Pressed {
        left -= 1

        if left == 0 {
            stone.Destroy()
        }
    }
}
```

This is all on the player's own screen. In a game with others, the server counts the blows: see [Acting at once](at-once.md).

## The same rule, with everything a blow needs

```rivet,new
use rivet.effect.{Effect, Flare, Scar, flinch, shaken, show, smoke, sparks}
use rivet.spring.{Curve}

client input struct Keys {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Strike")
    strike: bool
}

asset struct Blow {
    @id("rbxasset://sounds/collide.wav")
    knock: Sound
}

client let stone = Part(
    Size: Vector3(5, 4, 5),
    Position: Vector3(0, 2, -14),
    Anchored: true,
    Material: .Slate,
    Parent: workspace,
)

client let hammer = Part(Size: Vector3(0.8, 0.8, 4), Anchored: true, CanCollide: false, Parent: workspace)
client var left = 5

-- What a blow on stone is.
let GREY = Color3.fromRGB(150, 146, 138)

client let KNOCK = Effect(
    bursts: [smoke(3, 0.8, GREY), sparks(12)],
    flare: Flare(lasts: 0.06),
    sound: |_| Blow.of(stone).knock.Play(),
    shake: 0.4,
)

client let BREAK = Effect(
    matters: .Much,
    bursts: [smoke(8, 1.6, GREY, count: 20), sparks(40, 40)],
    flare: Flare(bright: 6, reach: 24, lasts: 0.15),
    shake: 1.5,
)

-- The hammer's angle: up slowly, down in a twentieth of a second, a moment in the stone, and back.
client let SWING = Curve(keys: [(0, 0), (0.16, 60), (0.21, -25), (0.28, -25), (0.5, 0)])
let LANDS = 0.21
let STONE = 1

client var began = -10.0
client var lands = false

client fn land(at: Vector3) {
    left -= 1
    show(if left > 0 { KNOCK } else { BREAK }, at, Vector3.zAxis, who: STONE)

    if left == 0 {
        stone.Destroy()
    }
}

client {
    on Keys.strike.Pressed {
        if os.clock() - began > SWING.lasts() and left > 0 {
            began = os.clock()
            lands = true
        }
    }

    on RunService.PreRender {
        let age = os.clock() - began
        let camera = workspace.CurrentCamera!
        let eye = CFrame(0, 5, 0)
        hammer.CFrame = eye * CFrame(1, -1, -6) * CFrame.Angles(math.rad(SWING.at(age)), 0, 0) * CFrame(0, 0, -2)

        if lands and age >= LANDS {
            lands = false
            land(Vector3(1, 3, -11.5))
        }

        -- It gives a little, and comes back.
        stone.CFrame = CFrame(0, 2, -14 - 0.25 * flinch(STONE))
        camera.CameraType = .Scriptable
        camera.CFrame = eye * shaken()
    }
}
```

What each part does, in the order that helps most:

1. **The swing.** `SWING` goes up slowly, so the eye knows a blow is coming, and down fast. The hammer rests in the stone for 70 ms before it comes back. Without that rest it seems to go through.
2. **The same frame.** `land` runs in the frame that draws the hammer on the stone. A sound a tenth of a second later belongs to something else.
3. **The stone answers.** `who: STONE` starts its `flinch`: 1 in the frame of the hit, and gone after a fifth of a second. Here the stone gives a quarter of a stud. In a fight it is the jolt of a body, or a flash of white.
4. **Dust, sparks, a light.** `smoke`, `sparks` and `fire` are ready bursts. `Burst(...)` has every number, and `Burst(like: emitter)` takes one made in Studio.
5. **The picture shakes,** after all the rest, and only a little. `shake: 1` turns it by about two degrees.
6. **The last blow is more than the others.** If each blow were like `BREAK`, the end would be nothing.

## Aim with the eye, not with the camera

`shaken()` turns the picture, never what a bullet goes by. Keep the eye in a name of its own, as `eye` here, and aim with that.

A player who has set Roblox to less motion gets no shake: `shaken()` reads `GuiService.ReducedMotionEnabled`. Through a sight, where the picture is narrow, it shakes by the same share of the picture.

## A mark that stays

```rivet
client let SCRATCH = Effect(
    matters: .Little,
    bursts: [smoke(1.5, 0.5, GREY, count: 4)],
    scar: Scar(picture: "rbxasset://textures/particles/smoke_main.dds", size: 0.6, lasts: 30),
)
```

A `Scar` is a picture on what was hit, or with `like:` a part made in Studio. `show`'s third value is the way out of the surface, which a ray gives as its `Normal`. Each is turned another way than the last. With `turned: false` they all stand upright, for what lies along a grain, as a hole in boards.

Make it as large as it has to be seen. A bullet's real hole is a dark dot of a few pixels across a room, and nobody finds it on a dark wall. A pale torn rim, 10 cm wide, is found at once.

## In a dark room

Roblox lights dust and smoke [in a room as in the open field](traps.md#dust-and-splinters-shine-in-a-dark-barn). Say how much light your rooms get, once for the whole game, and everything that `show` lets fly there is as dark as its wall. What is `bright`, sparks and fire, stays as it is:

```rivet,piece
client {
    -- A quarter under a roof.
    light_at = |at| if walls.free(at, at + Vector3.yAxis * 40) < 1 { 0.25 } else { 1 }
}
```

`walls` are the game's own [boxes](soldier.md). The farm asks for the sun too: `light_in` in [its kit](../../kits/war/chipped.rivet).

## When a blade meets a body

- **Both stand still, for about a tenth of a second.** When only the blade stops, the struck one leans away from a sword that isn't moving yet. Hold their pose, then let the whole body go: `throw` in [the crypt's bodies](../../examples/crypt/bodies.rivet) does it.
- **Something flies along the cut,** from the skin on the side the blow came from. Out of the middle of a broad body nobody sees it.
- **Little dust, many splinters.** Nine puffs of smoke hid a whole skeleton; four thin ones don't. Puffs that are left lying on the floor look as if they float.

## When there is too much

Sixty rifles start more than a thousand bursts a second. Each effect says how much it matters, and what matters least goes first:

| `matters:` | For | May use |
|---|---|---|
| `.Little` | dust, a shell case, somebody else's miss | half of the room |
| `.Some` | what an effect is when it doesn't say | three quarters |
| `.Much` | a hit, a parry, your own | nearly all |
| `.Warning` | what the player must answer: a grenade, a blow about to come | always shown whole |

The room is `budget`: particles alive, lights lit, marks that stay, and effects begun in one frame. What is far or behind the player counts for less. A phone has less room than a PC, so it is the phone that leaves things out. The sound is always played, since the ear has an order of its own.

## What has to be seen from afar

A puff of dust 200 studs away is a few pixels. When the player has to see it, such as where their shot struck, say from where on it looks no smaller:

```rivet
client let STRUCK = Effect(
    bursts: [smoke(6, 1.6, GREY)],
    no_smaller: 100,
)
```

At 200 studs its particles are now twice as large. A light alone is not seen by day, so give a hit that counts a `fire` or a dark `smoke`: a cloud shows by being darker or lighter than what is behind it.

## Only what happened, and once

With [`rivet.act`](../../framework/act.md) a player's own blow shows at once, before the server has judged it. Now and then the server never lets it happen: they were struck down a moment earlier. `Moments` keeps what was shown for each event, and takes it back:

```rivet,piece
client let moments: Moments[Noise] = Moments()

pub client let screen = screen_of(rules, Players.LocalPlayer!, |noise| {
    moments.show(noise, || show_noise(noise))
})

client {
    screen.undone = |noise| moments.take_back(noise)
}
```

Its light, its mark, its particles, its shake and the flinch go in that frame.

## More is not better

Look at a fight with your effects and without them, and ask each time what happened: who was hit, from where, and by how much. If the answer isn't clearer with them, take some out.

## Where to go next

- [Acting at once](at-once.md), for a blow that others see and the server judges.
- [Change a number while you play](tuning.md): how long the hammer rests is found by trying.
- [Areas and hits](areas.md), for the ray or the swing that finds the stone.
