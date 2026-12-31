# Slow motion, and another gravity

<!-- guide 245
job: slow the whole game down, or let it fall as on the moon, on every screen at once
luau: `workspace.Gravity` for what Roblox moves, and a factor by hand in every script that moves anything else
-->

What two rifles differ in belongs to the rifle. How strongly things fall and how fast time runs is the same for everything. So it stands in one place, and a mode of the game or a slider can change it.

```rivet
-- main.rivet
use rivet.laws.{EARTH, Laws, gravity, laws_are, passes}

-- The server changes it, and every screen has it.
synced var laws = Laws()

laws_are(|| laws)

client {
    laws_are(|| laws)
}

let METRE = 1 / 0.28    -- studs

-- A ball that jumps for ever.
let ball = Part(
    Name: "Ball",
    Shape: .Ball,
    Position: Vector3(0, 6 * METRE, 0),
    Size: Vector3.one * METRE,
    Anchored: true,
    Parent: workspace,
)

-- In metres a second, up.
var speed = 0.0

on RunService.Heartbeat |dt| {
    let dt = passes(dt)
    speed -= gravity() * dt
    ball.Position += Vector3(0, speed * dt * METRE, 0)

    if ball.Position.Y < METRE and speed < 0 {
        speed = -speed
    }
}

-- A click takes the ball to the moon and back, and a click with the right button slows everything to a quarter.
let button = ClickDetector(MaxActivationDistance: 200, Parent: ball)

on button.MouseClick {
    laws.gravity = if laws.gravity == EARTH { 1.62 } else { EARTH }
}

on button.RightMouseClick {
    laws.pace = if laws.pace == 1 { 0.25 } else { 1 }
}
```

In Luau there is `workspace.Gravity`, which moves only what Roblox's physics moves. For time there is nothing: each script that moves something itself multiplies its own `dt`, and one that is forgotten goes on at full speed.

```luau
-- ServerScriptService/Ball.server.luau
local speed = 0

RunService.Heartbeat:Connect(function(dt)
	dt *= workspace:GetAttribute("Pace") or 1
	speed -= workspace.Gravity * dt
	ball.Position += Vector3.new(0, speed * dt, 0)
end)
```

## What follows by itself

A game on [`rivet.act`](at-once.md) says it once, for the server and every screen:

```text
let rules = Rules(..., laws: || numbers.world)
```

From then on its steps come as fast as the world goes: walking, firing, bullets, reloading, whatever counts by `Since` and `Until`. The `dt` that `screen.drawn` is given is the world's too. These read the laws themselves:

| Part | What follows |
|---|---|
| `rivet.walk`, `rivet.fall`, `rivet.bullet`, `rivet.car`, `rivet.figure` | how fast a body, somebody who was shot, a bullet and a car fall, and how far a runner leans in |
| `rivet.effect` | particles, flashes of light, marks, and how long the picture shakes |
| `rivet.hands`, `rivet.worn` | the hands on the gun, and how long what lies about stays |
| `rivet.sound` | every sound but music is slower and deeper, as in a film, and one from afar comes later |

## What you write yourself

| You need | Write | Not |
|---|---|---|
| the time since the last frame | `passes(dt)` | `dt`, as `Heartbeat` tells it |
| when something happened | `world_clock()` | `os.clock()` |
| something a moment later | `after(takes(0.4))` | `after(0.4)` |
| a fall that you give a length of time | `falls_in(0.5)` | `0.5`, which was measured on Earth |

The clock on the wall stays right for what is no part of the world: looking round, menus, loading, music, how long a frame took.

## Find what goes by the wrong clock

Let the world stand still, and see what moves all the same. `pace` at 0 does it: a second then takes a quarter of an hour. The farm has it as a test ([stands.rivet](../../examples/farm/stands.rivet)), which looks at every part, light and sign on a player's screen before and after a second.

## What doesn't follow

- **What Roblox moves:** loose parts, characters, `AnimationTrack`, tweens. Roblox has no pace for a whole game. Set `workspace.Gravity` and each track's `AdjustSpeed` beside it.
- **The sky:** its hour, its rain and its flares go by [`rivet.sky`](sky.md), which has a pace of its own.
- **Faster than 1:** particles stay at their usual speed, since Roblox only slows them.
- **Steps and strides** are those of people on Earth. Nobody walks like that on the moon.
