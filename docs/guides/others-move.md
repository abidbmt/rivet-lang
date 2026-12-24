# What others move, on your screen

A player's machine hears of the others a few times a second, late, and not always. Drawn as the messages come, they stutter. So `rivet.act` draws them between the messages, and all a game says is what each thing is: `.Person`, `.Vehicle`, `.Together` or `.Rider`.

This guide makes a small game of it: everyone walks with their own feet and has a car. **W A S D** walks and drives, **E** gets in and out. Play it with a friend, or with two players in Studio's test server.

## What a thing has

```rivet
use rivet.act.{host, screen_of, Nothing, Packet, Press, Rules, Step, Thing, ThingKind}

let WALK = 16    -- studs a second
let REACH = 12   -- how near a car must be to get in
let SEAT = CFrame(0, 1.5, 0)

struct Near {
    what: ThingKind = .Person
    at: CFrame = CFrame(0, 3, 0)

    -- A car's: how fast it goes, and whether somebody drives it.
    speed: number = 0
    driven: bool = false
}

struct Hands {
    ahead: number = 0
    side: number = 0
    seat: Press = Press()
}

type Mover = Thing[Near, Nothing, Nothing, Hands]
type Now = Step[Near, Nothing, Nothing, Hands, Nothing]
```

## The step

It runs 60 times a second for each thing, on its own player's machine at once and on the server, which decides:

```rivet
fn walk(walker: Mover) {
    let way = Vector3(walker.hands.side, 0, -walker.hands.ahead)

    if way.Magnitude > 0.1 {
        let to = walker.near.at.Position + way.Unit * (WALK / 60)
        walker.near.at = CFrame.lookAt(to, to + way)
    }
}

-- From its `near` and its hands alone: that is all the others' machines have of a car.
fn drive(car: Mover) {
    let near = car.near

    if near.driven {
        near.speed += car.hands.ahead
    }

    near.speed *= 0.985

    if math.abs(near.speed) > 0.05 {
        let turn = if near.driven { -car.hands.side * near.speed / 2500 } else { 0 }
        near.at *= CFrame.Angles(0, turn, 0) * CFrame(0, 0, -near.speed / 60)
    } else {
        near.speed = 0
    }
}

fn step(mover: Mover, at: Now) {
    if mover.near.what == .Vehicle {
        drive(mover)
        return
    }

    let car = at.things().find(|other| other.near.what == .Vehicle and other.player == mover.player) ?? return
    let near = mover.near

    if near.what == .Person {
        walk(mover)

        if mover.hands.seat.take() and (car.near.at.Position - near.at.Position).Magnitude < REACH {
            near.what = .Rider(car.id)
            near.at = SEAT
            car.near.driven = true
        }
    } else if mover.hands.seat.take() {
        near.what = .Person
        near.at = car.near.at * CFrame(-5, 0, 0)
        car.near.driven = false
    }
}
```

Getting in changes two numbers. On every screen the walker eases over into the seat, and from then on moves with the car.

## What each thing is

A `kind` says what a thing is, and `place` where it is. For a rider, that is where it sits in the car:

```rivet
let rules = Rules(
    near: Near(),
    own: Nothing(),
    kept: Nothing(),
    hands: Hands(),
    step: step,
    place: |mover| mover.near.at,
    kind: |mover| mover.near.what,
)
```

| `kind` | Where the others see it |
|---|---|
| `.Person` | Where it was a moment ago, about 190 ms on a rough connection, on a smooth curve |
| `.Vehicle` | Where the server has it now: their machines run its step on from the last word of it |
| `.Together` | Beside their own car, at the same moment: for cars that touch, every machine runs all of them ([more](../../framework/act.md#drawing)) |
| `.Rider(car.id)` | In the car, wherever that is drawn |

## The two sides

The server gives everyone a walker and a car. The remotes are the ones from [Acting at once](at-once.md), and `show_newest` is the one for what moves: `@latest`, so a lost message holds nothing up.

```rivet
Players.CharacterAutoLoads = false

client let screen = screen_of(rules, Players.LocalPlayer!, |_| {})

client remote fn show(packet: Packet[Near, Nothing, Nothing]) {
    screen.hear(packet)
}

@latest
client remote fn show_newest(packet: Packet[Near, Nothing, Nothing]) {
    screen.hear_newest(packet)
}

let movers = host(
    rules,
    |player, packet| show(player, packet),
    |player, packet| show_newest(player, packet),
)

movers.run()
var spot = 0

on Players.entered |player, stay| {
    spot += 1
    let walker = movers.add(player)
    let car = movers.add(player)
    walker.near.at = CFrame(spot * 12, 3, 8)
    car.near.what = .Vehicle
    car.near.at = CFrame(spot * 12, 2, 0)

    on stay.ended {
        movers.remove(walker)
        movers.remove(car)
    }
}
```

On a player's machine, `screen.place` says where to draw each thing in this frame, their own and the others' alike:

```rivet
client input struct Keys {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    go: Vector2

    @keys(.E, .ButtonY, touch: "Car")
    seat: bool
}

client let bodies: [int: Part] = [:]

client fn body_of(mover: Mover) -> Part {
    if let body = bodies[mover.id] {
        return body
    }

    let car = mover.near.what == .Vehicle

    let body = Part(
        Size: if car { Vector3(6, 2, 11) } else { Vector3(2, 5, 1) },
        Color: Color3.fromHSV(mover.id * 0.31 % 1, 0.6, 0.9),
        Anchored: true,
        CanCollide: false,
        Parent: workspace,
    )

    bodies[mover.id] = body
    body
}

client {
    screen.run()

    on Keys.seat.Pressed {
        screen.hands.seat.press()
    }

    screen.read = |_| {
        let go = Keys.go.GetState()
        screen.hands.ahead = go.Y
        screen.hands.side = go.X
    }

    screen.drawn = |_| {
        for mover in screen.things() {
            if let at = screen.place(mover) {
                body_of(mover).CFrame = at
            }
        }

        for (id, body) in bodies {
            if screen.at.thing(id) == nil {
                body.Destroy()
                bodies.remove(id)
            }
        }

        if let at = screen.place(screen.own() ?? return) {
            let camera = workspace.CurrentCamera ?? return
            camera.CameraType = .Scriptable
            camera.CFrame = CFrame.lookAt(at.Position + Vector3(0, 40, 45), at.Position)
        }
    }
}
```

## What nobody writes

- **A lost or late message:** a walker goes on for a tenth of a second, a car for a third, and then slows and stands. When the word comes, it eases over to where it should be.
- **Coming near, going away, being put somewhere else:** no slide across the map. A thing that is put elsewhere is there in the next frame.
- **A fair hit:** `at.place(other)` on the server says where the shooter's screen drew the other one, the car at its moment and the walker at theirs.
- **Another driver:** `movers.lead(car, ben)` on the server gives Ben the wheel, at any speed. The car goes on without a jump on every screen, and all inside keep their seats.
- **Your own thing:** steps come 60 times a second and a screen may draw 144 frames, so yours is drawn between two steps as well.

[Drawing](../../framework/act.md#drawing) in the reference has each number, and the one to turn in a shooter. A car on Roblox's own physics is none of this: Roblox draws it, and its kind is `.Character`.

## Test it with a slow connection

```rivet
client remote fn hold(ahead: number, side: number, seat: bool) {
    screen.read = |_| {
        screen.hands.ahead = ahead
        screen.hands.side = side
    }

    if seat {
        screen.hands.seat.press()
    }
}

client var ben_off = -1.0

-- How far Ana's screen draws Ben from the seat of his car.
client remote fn look() {
    let ben = screen.things().find(|mover| mover.player != screen.me and mover.near.what != .Vehicle) ?? return
    let car = screen.things().find(|mover| mover.player == ben.player and mover.near.what == .Vehicle) ?? return
    ben_off = ((screen.place(car)! * SEAT).Position - screen.place(ben)!.Position).Magnitude
    print("Ana sees Ben {if ben_off < 0.01 { "in his seat" } else { "beside it" }}")
}

test("Ben drives off, and Ana sees him in his seat") {
    let ana = await join("Ana")
    let ben = await join("Ben")
    await task.wait(2)
    hold(ben, 1, 0.3, true)
    await task.wait(3)
    let walker = movers.of(ben)[1]
    let car = movers.of(ben)[2]
    expect(walker.near.at == SEAT)
    expect(car.near.speed > 30)
    look(ana)
    await task.wait(1)
}
```

```text
$ rivet test cars --ping 150 --loss 2
ok    Ben drives off, and Ana sees him in his seat
1 test: 1 passed, 0 failed
```
