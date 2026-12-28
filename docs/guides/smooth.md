# A smooth picture

<!-- guide 285
job: what a frame goes into, and what to take out of it that nobody sees
luau: everything on a screen written anew in every `PreRender`
-->

At 60 pictures a second a frame has 16.7 ms, for the game's own code, for Roblox and for the graphics card. When one takes longer, the picture stands for a moment. This guide shows what a frame goes into, and how to make it shorter while the game looks, sounds and feels the same. Fewer trees and a shorter view are easy, and everybody sees them. Try them last.

What the server's step costs is in [Speed](speed.md).

## What a frame goes into

Three games, on one PC (Ryzen 5 3600X, RTX 5060, highest graphics level, 25 December 2026):

| | The middle frame | 99 of 100 under |
|---|---|---|
| [The farm](../../examples/farm): 20 riflemen in a fight | 8.1 ms | 14.2 ms |
| [The first evening](../../examples/evening): a valley with 17,800 shapes | 13 to 15 | 18 to 24 |
| [The road](../../examples/road): forty trucks before the player | 23.4 | 38 |

None of them is slow for the reason one would guess:

- **Leaving out things on the farm won nothing.** Hedges, trees, walls or hills, each all gone: 0.1 ms of the graphics card's time. All shadows: 0.5.
- **A map that was folded away took 2.9 ms of every frame** in the evening. It looked at 2,753 boxes to see whether one had moved.
- **The trucks are small on the screen,** and yet each of their wheels felt for the ground beneath it in every frame.

So measure first. Press Ctrl+F6 in Studio or in the game for Roblox's MicroProfiler, and Ctrl+P to hold it. A long bar on the main thread is work for the processor: your own handlers and timers stand in it by their Rivet file and line. When the processor waits instead, it is the graphics card.

Studio draws only so many frames a second, 165 on that PC, and then no frame is shorter than 6.06 ms. What wins something below that is seen in the MicroProfiler, and not in the length of a frame.

Run the same thing twice before you change anything. The farm's middle frame differs by up to 0.6 ms from one run to the next, so a smaller gain proves nothing.

## A count says little

Roblox gives no limit for all. [Its page](https://create.roblox.com/docs/performance-optimization/design) says to find what your weakest device holds, and names 1,000 draw calls and 1,000,000 triangles as an example. Going past that doesn't make a game badly built, and staying under it doesn't make one fast. On the PC above, standing still:

| | Triangles | Draw calls | The middle frame | The card, for all that is solid or has holes |
|---|---|---|---|---|
| The farm, in the barn | 247,000 | 81 | 7.6 ms | 0.7 ms |
| The farm, along the south wall | 989,000 | 271 | 8.5 | 1.3 |
| The evening, on the road | 1,006,000 | 498 | 9.8 | 0.7 |

Four times the triangles make the frame 0.9 ms longer, an eighth. The road has as many as the wall in twice the draw calls, and the graphics card draws it in little more than half the time, probably because grass and leaves fill the screen at the wall and lie over each other. What a weaker card makes of them isn't measured yet.

What a lower graphics level saves depends on the game. The middle of 13 views of the farm and 7 of the evening:

| Graphics level | The farm: the frame | The card | Draw calls | The evening: the frame | The card | Draw calls |
|---|---|---|---|---|---|---|
| 21 | 8.1 ms | 4.3 ms | 268 | 9.0 ms | 3.1 ms | 498 |
| 10 | 7.4 | 2.9 | 270 | 7.6 | 2.6 | 364 |
| 4 | 7.2 | 1.4 | 231 | 7.3 | 1.4 | 316 |
| 1 | 7.1 | 1.4 | 225 | 6.5 | 1.0 | 190 |

On both the card is spared two thirds of its work. The farm's frame gets only 1 ms shorter, because the processor holds it and has nearly the same to do. The evening's gets 2.5 ms shorter: Roblox draws [less far](seeing.md#how-far-a-machine-draws) at a low level, and a wide valley then has fewer things for the processor to hand on. Its player no longer sees the house at the end of the road at level 1. What goes with the shadows is told in [What Roblox doesn't tell you](traps.md).

So a count can say where to look. Whether something has to go, only the frame's time says, on the machine the game is meant for.

## Work out what the eye can tell

A wheel moves up and down by three centimetres in a frame. Before the player that is 20 pixels. Half a kilometre off it is a twentieth of one. `rivet.eye` says how many pixels a metre over there is, through a gun's sight too:

```rivet
use rivet.eye.{Eye, eye_now}

struct Wheel {
    part: BasePart

    -- Where it hangs on its truck, and how far down the ground is from there.
    hangs: Vector3
    sinks: number = 0
}

struct Truck {
    at: CFrame
    wheels: [Wheel]
}

-- In metres, what a wheel goes up or down in a frame, and in pixels, how far off it may be.
let BUMPS = 0.03
let OFF = 0.5

-- In every frame beside the player, and in every eighth far off.
fn frames_between(eye: Eye, at: Vector3) -> int {
    math.clamp(math.floor(OFF / (BUMPS * eye.size(at))), 1, 8)
}

client fn feel_ground(trucks: [Truck], frame: int) {
    let eye = eye_now()

    for (i, truck) in trucks.enumerate() {
        if (frame + i) % frames_between(eye, truck.at.Position) != 0 {
            continue
        }

        for wheel in truck.wheels {
            let from = truck.at * wheel.hangs
            wheel.sinks = workspace.Raycast(from, Vector3(0, -8, 0))?.Distance ?? wheel.sinks
        }
    }
}
```

Only the feeling for the ground waits. The wheel itself still goes along with its truck in every frame, or it would be left behind. `(frame + i)` spreads the trucks, so that they don't all feel in the same frame.

On the road this and the next two steps make the middle frame 19.6 ms instead of 23.4, and 99 of 100 are under 33 instead of 38 (three runs each on that PC, which all say the same). No part of a truck is more than a fifth of a pixel from where it would be.

## Write only what changes

Each value that a script gives an Instance costs something, also when it is there already. For 400 parts, on a real Roblox server (0.751, 25 December 2026):

| | |
|---|---|
| Each part moved by itself | 0.60 ms |
| All moved in one call, `BulkMoveTo` | 0.31 |
| Each put where it stands already | 0.11 |
| `Transparency = 0` on each that has it already | 0.04 |

So leave out what stands, and move the rest together:

```rivet
client let moving: [Instance] = []
client let places: [CFrame] = []

client fn move(part: BasePart, to: CFrame) {
    moving.push(part)
    places.push(to)
}

client fn draw_wheels(trucks: [Truck]) {
    for truck in trucks {
        for wheel in truck.wheels {
            move(wheel.part, truck.at * CFrame(wheel.hangs - Vector3(0, wheel.sinks, 0)))
        }
    }

    workspace.BulkMoveTo(moving, places, .FireCFrameChanged)
    moving.clear()
    places.clear()
}
```

On a screen Rivet does this by itself: a property is set again only when what it reads has changed. But it has to look, once a frame, at whatever a frame's code changes. A list on a screen should therefore hold what the screen shows, and not a whole field of which it picks a few: [Lists and choices](screens.md#lists-and-choices-for-if-and-match-in-the-tree).

## Make a few in each frame

Forty trucks that came into sight at once stopped the road for 163 ms, because all their parts were copied in one frame. Now the near ones are made at once, and of the far ones one in each frame, and the longest frame has 35 ms:

```rivet
-- Pixels for a metre: whoever is larger than that comes at once.
let LARGE = 20

client let drawn: [int: Model] = [:]

client fn make_some(trucks: [int: Vector3], model: Model) {
    let eye = eye_now()
    var made = 0

    for (id, at) in trucks {
        if drawn[id] != nil or (made > 0 and eye.size(at) < LARGE) {
            continue
        }

        made += 1
        let truck = model.Clone()!
        truck.Parent = workspace
        drawn[id] = truck
    }
}
```

What is there from the start is made while it is still dark: [Loading](loading.md).

The same goes for a cut to another moment or another place. A replay on the farm ran its first half second ahead, unseen, for twenty soldiers in the frame in which it began. Now it does so a few soldiers at a time, while the fight is still on the screen, and that frame takes 6 to 12 ms where it took 52 to 66 (off Roblox, 25 December 2026). The key that asks for it is answered as soon as before.

## What can't be won back

Roblox keeps a grid of light round the player, and works it out anew in every frame in which anything moves within some hundred metres. That costs the graphics card 1.6 ms and the frame 0.5. One small part is enough, seen or unseen, with a shadow or without. So a game with people in it pays that, and leaving out one of the things that move wins nothing: only a scene in which everything stands is without it.

## Show that nothing got worse

A shorter frame is half of the proof. The other half is that nobody can tell.

- **What moves:** let a test ask how far a part is from where it should be, in pixels: `(part.Position - right).Magnitude / METRE * eye.size(right)`. The road's [convoy.rivet](../../examples/road/convoy.rivet) does it for every truck in every frame.
- **What stands:** take pictures of the same views before and after, shuffle them, and ask somebody which are which.
- **What is left out while nobody looks:** turn the camera round fast, and look through a sight.

## Where to go next

- [Speed](speed.md): the server's step, the profile and what is sent.
- [Loading](loading.md): the first picture.
- [Others that move](others-move.md): people and cars drawn evenly, however late the messages.
