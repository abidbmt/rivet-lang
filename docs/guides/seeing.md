# What a hill hides

A battlefield 5,000 studs long, a hundred players, forty tanks. If the server tells every player where every tank is, a cheat draws them all through the hills, and most of what is sent is about things nobody can see. This guide tells each player only of what they can see.

`rivet.skyline` keeps the ground as a grid of heights and answers one question: does a hill, or a wood, stand between an eye and a thing?

## 1. The ground

Give it two corners and a function that says how high the ground is. If a rule of yours makes the ground, that rule is the function:

```rivet
use rivet.skyline.{Skyline}

fn height(x: number, z: number) -> number {
    math.noise(x / 900, z / 900, 7) * 160
}

let skyline = Skyline.of(Vector3(-3000, 0, -3000), Vector3(3000, 0, 3000), height)
```

If the ground was made in Studio, a ray from above finds it:

```rivet
fn ground_at(x: number, z: number) -> number {
    let only_ground = RaycastParams()
    only_ground.FilterType = .Include
    only_ground.FilterDescendantsInstances = [workspace.Terrain!]
    only_ground.IgnoreWater = true
    workspace.Raycast(Vector3(x, 2000, z), Vector3(0, -4000, 0), only_ground)?.Position.Y ?? -2000
}
```

It is asked once for each 28 studs, when the server starts. A small map with small hills wants a finer grid, `cell: 14`.

Woods hide too. `wood` says how high the trees stand at a place, 0 for none, and `into` how far one sees into a wood, 90 studs when you don't say:

```rivet
let wooded = Skyline.of(
    Vector3(-3000, 0, -3000),
    Vector3(3000, 0, 3000),
    height,
    wood: |x, z| if math.noise(x / 300, z / 300, 2.5) > 0.3 { 36 } else { 0 },
)
```

## 2. The question

`sees` takes the eye, the place where a thing stands, and how tall and wide it is, in studs:

```rivet
let eye = Vector3(-900, height(-900, 0) + 5, 0)
let tank = Vector3(1200, height(1200, 0), 300)

if skyline.sees(eye, tank, tall: 9, wide: 18) {
    print("there is a tank")
}
```

It says yes as soon as any of the thing shows over the ground. After the ground was dug up, or a wood is gone, `skyline.changed(from, to)` reads the heights between two corners again.

## 3. Many who ask all the time

`knows` is the same question for a server that asks it four times a second for each player and each thing. It takes a number for the player and one for the thing, and remembers what hid the thing last, so most answers cost next to nothing.

It is kinder than `sees`, too. A thing about to come out from behind a hill is known up to half a second before, so it doesn't pop up late. And one that goes behind a post is known for about a second more, so it doesn't flicker.

With [`rivet.act`](at-once.md) one line of the rules does it. This is a whole game with a tank for each player:

```rivet,new
use rivet.act.{Nothing, Packet, Rules, Step, Thing, host, screen_of}
use rivet.skyline.{Skyline}

struct Tank {
    at: Vector3 = Vector3.zero
}

struct Pedals {
    way: Vector3 = Vector3.zero
}

type Machine = Thing[Tank, Nothing, Nothing, Pedals]
type Now = Step[Tank, Nothing, Nothing, Pedals, Nothing]

-- One long ridge, 60 studs high, runs north through the middle.
fn height(x: number, _: number) -> number {
    math.max(60 - math.abs(x) / 2, 0)
}

fn step(tank: Machine, _: Now) {
    let at = tank.near.at + tank.hands.way / 60
    tank.near.at = Vector3(at.X, height(at.X, at.Z), at.Z)
}

fn rules(sees: (fn(Player, Vector3, Machine) -> bool)? = nil) -> Rules[Tank, Nothing, Nothing, Pedals, Nothing] {
    Rules(
        near: Tank(),
        own: Nothing(),
        kept: Nothing(),
        hands: Pedals(),
        step: step,
        place: |tank| CFrame(tank.near.at),
        kind: |_| .Vehicle,
        sees: sees,
    )
}

let skyline = Skyline.of(Vector3(-3000, 0, -3000), Vector3(3000, 0, 3000), height)

-- From the hatch of the player's own tank.
fn sees(player: Player, from: Vector3, tank: Machine) -> bool {
    skyline.knows(player.UserId, from + Vector3(0, 8, 0), tank.id, tank.near.at, tall: 9, wide: 18)
}

client let screen = screen_of(rules(), Players.LocalPlayer!, |_| {})

client remote fn show(packet: Packet[Tank, Nothing, Nothing]) {
    screen.hear(packet)
}

let tanks = host(rules(sees: sees), |player, packet| show(player, packet))
tanks.run()

client {
    screen.run()
}
```

The server asks `sees` for each player and each thing four times a second, with the place of the player's own thing. Where it says no, that player's machine is told nothing of the thing: `screen.things()` doesn't have it, and no cheat finds it there. Who sits in a vehicle comes and goes with it. A player always knows their own things.

What a player should know anyway is yours to say, before the hill is asked: `their_side(player, tank) or skyline.knows(...)`.

A test shows it, with a tank on each side of the ridge:

```rivet
client remote fn count() {
    print("Ana's machine knows of {screen.things().len()}")
}

test("the ridge hides the other tank until one of them drives up") {
    let ana = await join("Ana")
    let hers = tanks.add(ana)
    hers.near.at = Vector3(-400, 0, 0)
    let other = tanks.add()
    other.near.at = Vector3(400, 0, 0)

    await task.wait(2)
    count(ana)

    other.hands.way = Vector3(-100, 0, 0)
    await task.wait(4)
    count(ana)
    await task.wait(0.5)
}
```

```text
$ rivet test ridge --verbose
ok    the ridge hides the other tank until one of them drives up
      it printed:
      Ana: Ana's machine knows of 1
      Ana: Ana's machine knows of 2
      sent: 1039 bytes a second to each of 1 players, most 1039, in 33.9 calls a second, over 6.7 s; not weighed: 1 Instance
      sent most: act_beat 519, show 505, act_beat! 12, count 2
      Ana's side: 20 Instances, 227 calls heard, 383 sent, 0 lost
1 test: 1 passed, 0 failed
```

## What it costs, and what it saves

| Measured | |
|---|---|
| 100 players and 40 vehicles in one battle, 5,400 studs across | 0.8 ms of each step |
| The same, spread over 25,000 studs of hills and woods | 1.1 ms |
| The heights of 28,000 by 28,000 studs, a million of them | 1 s, when the server starts |
| [The road](../../examples/road), 11 vehicles with their crews on 5,400 studs: what one player is sent | 15 KB a second, 65 without it |

The first three are from a real server on 24 December 2026, the last off Roblox on the same day.

## How far a machine draws

Being told of a tank isn't seeing it. Roblox draws less far on a weak machine. Measured in Studio, in a window, on 24 December 2026, with squares that all look equally large:

| Graphics level | 1 | 4 to 10 | 21 |
|---|---|---|---|
| Parts, meshes, beams, adornments | 450 studs | 1,300 | 45,000 |
| Terrain | 600 | 1,300 | 7,000, the farthest tried |

Those are the farthest squares still drawn. The squares stood at 450, 600, 900, 1,300 and 1,800 studs, and on to 45,000, so a true limit lies between one and the next. A real phone was not measured. Test a large map at level 1 before you decide how far a gun reaches. Test it in a window: Studio without one draws as at level 21, whatever level is set.

## What it doesn't know

- **Walls, houses, bridges and caves.** It knows one height at each place. Inside a town, ask a ray as well.
- **Fog and dark.** [`rivet.sky`](sky.md) knows those: `shows(eye, at) and skyline.knows(...)`.
- **What gives a thing away otherwise.** An engine's sound, a shell or a mark on the map tells where a tank is. Send those on purpose, or not at all.
