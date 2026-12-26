# The last minutes again

`use rivet.witness` keeps what everybody in a `rivet.act` arena did, for the last five minutes, and plays any stretch of it again on a player's screen: as the server had it, or as one player's screen showed it. A game shows a death again with it, or a goal, or what a bug looked like.

One line keeps it. The game names none of what its things hold: a field added later is kept too.

```luau
-- The Luau it replaces starts like this, and a field added to the soldier is forgotten here.
local samples = {}

RunService.Heartbeat:Connect(function()
    for _, soldier in soldiers do
        local list = samples[soldier.id]
        table.insert(list, { at = soldier.at, yaw = soldier.yaw, crouch = soldier.crouch })
    end
end)
```

## A whole game

```rivet
use rivet.act.{host, screen_of, Nothing, Rules, Thing, RATE}
use rivet.witness.{scene_of, witness_of, ScenePiece}

pub struct Near {
    at: CFrame = CFrame(0, 3, 0)
}

pub struct Hands {
    way: Vector3 = Vector3.zero
}

pub enum Sound {
    Fell(of: int, by: int)
}

type Runner = Thing[Near, Nothing, Nothing, Hands]

let rules: Rules[Near, Nothing, Nothing, Hands, Sound] = Rules(
    near: Near(),
    own: Nothing(),
    kept: Nothing(),
    hands: Hands(),
    step: |runner, _| {
        runner.near.at += runner.hands.way / RATE
    },
    place: |runner| runner.near.at,
)

client let screen = screen_of(rules, Players.LocalPlayer!, |_| {})

-- What of the last minutes is on this player's machine.
client let scene = scene_of(rules)

client remote fn show_again(piece: ScenePiece[Near, Sound]) {
    scene.hear(piece)
}

let arena = host(rules)

-- The one line that keeps the last five minutes.
let witness = witness_of(arena, |player, piece| show_again(player, piece))

-- The last five seconds again, for a player who fell.
fn again(player: Player) {
    let ids = arena.at.all.map(|runner| runner.id)
    let now = arena.at.tick
    let _ = witness.play(player, ids, now - 5 * RATE, now)
}

client var time = 0.0

-- In every frame while it plays: at half speed, as runner 1 had it on their screen.
client fn draw_again(dt: number) {
    scene.read()

    if not scene.ready(scene.till) or not scene.is_read() {
        return
    }

    time = math.clamp(time + dt * RATE / 2, scene.from, scene.till)

    let view = scene.eyes(1, time)

    for runner in scene.things(view) {
        if let place = scene.place(runner, view) {
            print("{runner.id} stood at {place.Position}")
        }
    }
}

arena.run()

on Players.entered |player, stay| {
    let runner = arena.add(player)

    on stay.ended {
        arena.remove(runner)
    }
}

client {
    screen.run()
}
```

The farm shows a death with both pairs of eyes, the bullet's line and the reason: [again.rivet](../examples/farm/again.rivet).

## On the server

`witness_of(arena, show)` gives a `Witness`. `show` sends a piece to a player through the game's own remote, reliably.

| `witness_of` also takes | |
|---|---|
| `also: \|thing\| [...]` | numbers of what only its player or the server knows, such as how far the sight is up: `scene.also(id, tick)` gives them back |
| `minutes: 5` | how long it goes back |
| `most: 64000000` | the bytes it may take. Past them the oldest second goes first |
| `pace: 40000` | bytes a second to each player who watches |

| | |
|---|---|
| `witness.play(player, ids, from, till)` | sends what these things did from one step to another, and gives the scene's number. A new scene takes the place of the player's old one |
| `hides: \|id, tick\| ...` | given to `play`, it leaves a thing out of a second of it: whom that player may not see |
| `witness.stop(player)` | nothing more of it is sent |
| `witness.cut(from, till)` | the same pieces at once |
| `witness.cutting(from, till)`, then `witness.cut_next(parcel)` | the same, one piece at a time until `nil`, for work spread over frames: [`rivet.here`](here.rivet) prints them |
| `witness.first()`, `last()` | the steps that can be shown |

What isn't sent can't be found on a player's machine. A game that tells a player only of who is near (`reach`) hides the others with `hides`, and one where a place is worth knowing ends the scene at the death.

## On the client

`scene_of(rules)` gives a `Scene`, with the arena's own `Rules`. `scene.hear(piece)` takes what comes.

| | |
|---|---|
| `scene.number`, `from`, `till` | which scene it is, and its first and last step |
| `scene.ready(tick)` | whether that step is here already |
| `scene.read()` | unpacks a little of what came. Call it in each frame until `scene.is_read()`, or all of it is unpacked in the first frame that is shown, which then takes several times as long |
| `scene.eyes(id, tick)` | a `SceneView`: what that player's screen showed at a step of theirs, the others as late as they were there |
| `scene.had(tick)` | a `SceneView`: what the server had at that step |
| `scene.things(view)`, `thing(id, view)` | the things in a view, as the game's own drawing takes them. `near` lies between two steps |
| `scene.place(thing, view)` | where one stood, by the rules' `place` |
| `scene.also(id, tick)` | the numbers of `also` |
| `scene.heard(from, till)` | the events after one step, up to another, each with its `tick`, `of` whom, and `what` |

A view's `tick` is that player's own step, and `shown` the step of the server at which the others were drawn. Where the two differ, a shot at somebody who had already reached cover looks right on one screen and wrong on the other: draw both.

## What it costs

With 200 fighters on a real server: 0.28 ms of each step in the middle, 15 MB for five minutes, and 56 KB for a player to watch five seconds of 40 of them. Each thing is looked at in one step of four, and in a step in which it tells an event. Between two looks somebody who turns while running is two centimetres off at the most. A number is kept to a 4096th.

A value struct is kept whole, once for each different one, so `==` still knows it. One that is new at every step costs more than the same numbers in a plain struct.
