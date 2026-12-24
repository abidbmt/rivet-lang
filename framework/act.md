# Acting at once, every part

`use rivet.act` runs a player's own actions at once on their machine and also on the server, which decides. When the server disagrees, everything goes back together and the steps since run again. No sound comes twice.

Use it for what a player leads: a fighter, a car, a dash. It doesn't move characters: how Roblox walks them stays, and a car's step does its own moving.

New to it? [The guide](../docs/guides/at-once.md) makes one dash, a piece at a time. This page has every part.

## The parts

A game writes the values and one `step`, and the library runs it on both sides:

| Part | What it is |
|---|---|
| `Thing[Near, Own, Kept, Hands]` | what a step changes, such as a runner: what others see of it, what only its player knows, what only the server knows, and what its player presses. `Nothing` where a game has none |
| `step(thing, at)` | the game's rule. `at` is the moment it runs at: its time, the other things, and which side it is on |
| `Rules` | what a new thing starts with, and the step. Both sides are made from the same one |
| `host(rules, show)` | the server's side, called `arena` below, and `runners` in the game |
| `screen_of(rules, player, play)` | a client's side, called `screen` below. `play` is given each sound or other event once |
| `Packet` | what the server sends a screen, through the game's own remote `show`. Pass it on as it is |

## A whole game

Runners dash into each other. A dash shows at once. The bump counts where the dasher saw it, and stuns.

```rivet
use rivet.act.{host, screen_of, Packet, Press, Rules, Since, Step, Thing}

let DASH = 0.25
let STUN = 0.8
let STILL = 0.05
let TOUCH = 5

pub enum Doing {
    Ready
    Dash(bumped: [int])
    Stunned
}

-- What every player near is told.
pub struct Near {
    doing: Doing = .Ready
    since: Since = Since()
    lives: int = 3
}

-- What its own player is told too.
pub struct Own {
    dashes: int = 3
    filling: Since = Since()
}

-- What the server keeps to itself.
pub struct Kept {
    healed_at: number = -100
}

pub struct Hands {
    dash: Press = Press(keep: 0.3)
    brake: bool = false
}

pub enum Sound {
    Swish(of: int)
    Bump(of: int)
}

pub type Runner = Thing[Near, Own, Kept, Hands]
type Now = Step[Near, Own, Kept, Hands, Sound]

fn go(runner: Runner, to: Doing) {
    runner.near.doing = to
    runner.near.since.start()
}

fn step(runner: Runner, at: Now) {
    fill(runner)

    if runner.near.since.frozen() {
        return
    }

    match runner.near.doing {
        Ready => {
            if runner.own().dashes > 0 and not runner.hands.brake and runner.hands.dash.take() {
                runner.own().dashes -= 1
                go(runner, .Dash([]))
                at.tell(.Swish(runner.id))
            }
        }
        Dash(bumped) => {
            bump(runner, at, bumped)

            if runner.near.since.age() >= DASH {
                go(runner, .Ready)
            }
        }
        Stunned => {
            if runner.near.since.age() >= STUN {
                go(runner, .Ready)
            }
        }
    }
}

-- A dash comes back every two seconds, up to three.
fn fill(runner: Runner) {
    let own = runner.own()

    if own.dashes >= 3 {
        own.filling.start()
    } else if own.filling.beat(2) {
        own.dashes += 1
    }
}

-- Each runner once a dash, where the dasher saw them.
fn bump(runner: Runner, at: Now, bumped: [int]) {
    let here = at.place(runner) ?? return

    for other in at.things() {
        let there = at.place(other) ?? continue

        if other.id == runner.id or bumped.contains(other.id) or (there.Position - here.Position).Magnitude > TOUCH {
            continue
        }

        if at.seen(other).near.doing == .Stunned {
            continue
        }

        bumped.push(other.id)
        at.tell(.Bump(other.id))
        runner.near.since.freeze(STILL)

        if at.server {
            other.near.lives = math.max(other.near.lives - 1, 0)
            other.near.since.freeze(STILL)
            go(other, .Stunned)
        }
    }
}

fn place(runner: Runner) -> CFrame? {
    runner.player?.Character?.HumanoidRootPart?.CFrame
}

fn rules() -> Rules[Near, Own, Kept, Hands, Sound] {
    Rules(
        near: Near(),
        own: Own(),
        kept: Kept(),
        hands: Hands(),
        step: step,
        place: place,
        reach: 200,
    )
}

pub client let screen = screen_of(rules(), Players.LocalPlayer!, |sound| {
    match sound {
        Swish(of) => print("swish {of}")
        Bump(of) => print("bump {of}")
    }
})

client remote fn show(packet: Packet, near: [Near], own: [Own], heard: [Sound]) {
    screen.hear(packet, near, own, heard)
}

pub let runners = host(rules(), |player, packet, near, own, heard| show(player, packet, near, own, heard))

runners.run()

on Players.entered |player, stay| {
    let runner = runners.add(player)

    on stay.ended {
        runners.remove(runner)
    }
}

@limit(per_second: 2)
pub server remote fn heal(player: Player) {
    for runner in runners.of(player) {
        if runner.near.lives < 3 and runners.now() - runner.kept().healed_at >= 10 {
            runner.kept().healed_at = runners.now()
            runner.near.lives += 1
        }
    }
}

client input struct Keys {
    @keys(.Q, .ButtonX, touch: "Dash")
    dash: bool

    @keys(.LeftShift, .ButtonL2, touch: "Brake")
    brake: bool

    @keys(.H, .ButtonY, touch: "Heal")
    heal: bool
}

fn pace(runner: Runner) -> number {
    match runner.near.doing {
        Ready => 16
        Dash(_) => 70
        Stunned => 0
    }
}

client {
    screen.run()

    on Keys.dash.Pressed {
        screen.hands.dash.press()
    }

    on Keys.brake.StateChanged |held| {
        screen.hands.brake = held
    }

    on Keys.heal.Pressed {
        heal()
    }

    on RunService.PreRender {
        for runner in screen.things() {
            let body = runner.player?.Character ?? continue
            let since = runner.near.since.age()
            body.Humanoid.HipHeight = if runner.near.doing == .Stunned { 2 - math.min(since * 5, 1) } else { 2 }
        }

        if let runner = screen.own() {
            if let body = runner.player?.Character {
                body.Humanoid.WalkSpeed = pace(runner)
            }
        }
    }
}
```

## Things

A **thing** is what a step changes. `arena.add(player)` makes one, led by that player's hands; `arena.add()` one the server leads, by setting its `hands`. Each has an `id`, the same on every side, and `player`.

| Part | Who knows it | Read elsewhere |
|---|---|---|
| `thing.near` | every player within `reach`, and the server | the thing isn't there |
| `thing.own()` | its own player and the server | stops with an error |
| `thing.kept()` | the server | stops with an error |

Put in them plain values: numbers, strings, bools, Vector3s, CFrames, Color3s, structs, enums, lists and maps. Name another thing by its `id`, never by the thing itself or its Player. Change them in place, or put in new ones. The library sends what changed. What a step changes in `near` and `own()` arrives together.

What must go back together is one thing. Two cars that crash into each other are one thing with two bodies in its `near`.

## The step

`step(thing, at)` runs 60 times a second for each thing: on the server for all, and on a player's machine for their own. It is the same function on both.

- **It keeps what it changes in its own thing.** Anything else isn't put back when the server disagrees. A `var` of the file is refused by the compiler, since it lives on one side and the step runs on both.
- **In Studio, `careful` finds the rest.** Each step on a player's machine runs twice from the same start, and stops with an error naming the field that came out different: `math.random()` does that. It can't see three things, so look for them yourself: something kept outside that never changes the thing or its events, such as a count; the machine's clock; and another thing's `near` read straight where `at.seen(other)` was meant.
- **What it does to others goes under `if at.server`.** On a player's machine, a step that changes another's thing stops with an error in `careful`.
- **It may guess at what the server will decide for its own thing,** such as that a parry staggers it. A wrong guess is put back. What only the server can know goes under `if at.server`.
- **No chance, clock or Instance in it.** Use `at.now()` for the time.
- `at.things()`, `at.thing(id)`: the things this side knows, the oldest first on every side.
- `at.seen(other)`: a copy of another thing as the player's screen showed it when they acted. Judge a hit by it: its `near` and the age of each `Since` are theirs. Change `other`, not the copy. The server's `other` may have died since: test that too, under `at.server`.
- `at.place(thing)`: where it stood on that screen, or where the step's own thing stands now. `nil` where `rules.place` gave none.
- `at.tell(event)`: everybody near hears it once: this player at once, the others from the server. The function given to `screen_of` plays it. The two sides' tellings are one event when they are within half a second and hold the same, places within 4 studs and numbers with a fraction within a tenth.

## Since

A state is a value and a `Since`: set the value and call `start()` together, as `go` does above. A new `Since()` starts by itself in the step it is put in a thing, or in the next step when a remote puts it there.

| Call | Gives |
|---|---|
| `since.age()` | seconds run, in the frame drawn too |
| `since.phase(0.2, 0.1, 0.3)` | which stretch it is in, 1 to 4 here, and whether this is that stretch's first step |
| `since.beat(0.5)` | whether a beat falls on this step, the first after 0.5 s |
| `since.freeze(0.06)` | stands still from the next step on, for so long. The longest wins, and a `start()` during it counts from its end. On a `Since()` that a remote made just now it stops with an error: `start()` the old one instead |
| `since.frozen()` | whether it stands still in this step |

Times are whole steps: 0.2 s is 12. A step that begins with `if near.since.frozen() { return }` leaves presses waiting until it ends.

## Hands

What a player presses and holds: a struct of `Press`es, bools, numbers and Vector3s. The client sets `screen.hands`, at any time, or in `screen.read = |tick| { ... }`, which runs before each step.

- `press()` on the client, `take()` in the step: one press is taken once, and one never taken is gone after `keep` seconds. `waits()` looks without taking.
- When hands come late, the server repeats the last ones for 0.1 s, then takes none held. A press isn't lost with a message, unless it is older than `keep` by the time it comes. A press with no thing of the player's to do it is none.
- Numbers come as the client sent them. Clamp them in the step.

## The server, outside a step

Remotes, blows from traps, rounds: read and change any thing straight, at any time. The screens of all, its own player's too, get it.

| Call | Does |
|---|---|
| `arena.of(player)` | the player's things |
| `arena.at.things()`, `arena.at.thing(id)` | all of them, or one, `nil` when it is gone |
| `arena.now()` | the time in seconds, of the last step, for cooldowns |
| `arena.tell(thing, event)` | everybody near the thing hears it |
| `arena.before = \|tick\| { ... }` | runs before each step |
| `arena.remove(thing)` | it is gone on every screen |

A client asks for such a change through a `server remote` of the game's own, and sees it when the server has made it.

## Drawing

`screen.things()` holds every thing this player knows, `screen.own()` theirs. Read them each frame and set the pose from the state and its `age()`. Don't start an animation once and leave it: after going back the state may be another. Others are shown a little in the past, evenly. `at.place` of another is where `rules.place` said they stood on this screen, so draw them where Roblox has them. `screen.view` is the step they are shown at, sent with the player's hands: it is what `at.seen` goes by on the server.

## What changes at every step

A car changes at each step. Give `host` a third function, an `@latest` remote, so a lost message costs nothing:

```rivet
@latest
client remote fn show_newest(packet: Packet, near: [Near], own: [Own]) {
    screen.hear_newest(packet, near, own)
}
```

Say in `rules.close` when a guess was near enough, `|mine, told| -> bool`, or each rounding sends it back. When it still goes back, `screen.moved = |thing, before| { ... }` gives its `near` as it was, to ease the drawn car over.

## Rules

`near`, `own`, `kept`, `hands` are what each thing starts with; `Nothing()` where there is none. `step` is the step. `place` gives where a thing stands on this side now. `reach` is how many studs away a thing is told, 0 for everywhere, which is what it is when a game doesn't say. `name` tells two hosts of one game apart: two that run need two names. `careful` is on in Studio and off elsewhere, `rivet test` included; `careful: true` turns it on there.

The functions `show` and `screen_of`'s last need the game's own types, so each game writes them as above.

## Testing

`rivet test` runs each player's own client. Test with `--ping 150 --loss 2` too, and expect `screen.backs` to have grown where a test is about going back: with none, it shows nothing. Both sides in one test never share a table, as on Roblox.

## Limits

- Each player has one screen for each host, and a step runs only for their own things. A pet that a player leads is theirs too: `arena.add(player)` twice.
- A thing remembers 1 second for `seen`. Someone further behind than that is judged by what they saw 1 second ago. The player's own machine says how far behind it is, and may not say less than before: a cheat can play as somebody a second behind, no more.
- An error in one thing's step doesn't stop the others'. That thing stands still until its step runs through again.
- When the server or a player's machine stands still for half a second or more, that player's hands count again within about a second.
- It needs no Server Authority, and doesn't use it.
