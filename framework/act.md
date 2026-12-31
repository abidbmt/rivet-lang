# Acting at once, every part

`use rivet.act` runs a player's own actions at once on their machine and also on the server, which decides. When the server disagrees, everything goes back together and the steps since run again. No sound comes twice.

Use it for what a player leads: a fighter, a car, a dash. It doesn't move Roblox's characters: how Roblox walks them stays. What a step moves itself, a soldier or a car, it draws smoothly on every other screen ([Drawing](#drawing)).

New to it? [The guide](../docs/guides/at-once.md) makes one dash, a piece at a time. This page has every part.

## The parts

A game writes the values and one `step`, and the library runs it on both sides:

| Part | What it is |
|---|---|
| `Thing[Near, Own, Kept, Hands]` | what a step changes, such as a runner: what others see of it, what only its player knows, what only the server knows, and what its player presses. `Nothing` where a game has none |
| `step(thing, at)` | the game's rule. `at` is the moment it runs at: its time, the other things, and which side it is on |
| `Rules` | what a new thing starts with, and the step. Both sides are made from the same one |
| `host(rules)` | the server's side, called `arena` below, and `runners` in the game |
| `screen_of(rules, player, play)` | a client's side, called `screen` below. `play` is given each sound or other event once |

The two sides talk by themselves: a game writes no remote for it ([What is sent](#what-is-sent)).

## A whole game

Runners dash into each other. A dash shows at once. The bump counts where the dasher saw it, and stuns.

```rivet
use rivet.act.{host, screen_of, Press, Rules, Since, Step, Thing}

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

        if at.seen(other).near.doing is .Stunned {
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

let rules = Rules(
    near: Near(),
    own: Own(),
    kept: Kept(),
    hands: Hands(),
    step: step,
    place: place,
    reach: 200,
)

pub client let screen = screen_of(rules, Players.LocalPlayer!, |sound| {
    match sound {
        Swish(of) => print("swish {of}")
        Bump(of) => print("bump {of}")
    }
})

pub let runners = host(rules)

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
    screen.follow(Keys)
    screen.run()

    on Keys.heal.Pressed {
        heal()
    }

    screen.drawn = |_| {
        for runner in screen.things() {
            let body = runner.player?.Character ?? continue
            let since = runner.near.since.age()
            body.Humanoid.HipHeight = if runner.near.doing is .Stunned { 2 - math.min(since * 5, 1) } else { 2 }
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

Another player can take a thing over: `arena.lead(car, ben)`, or `arena.lead(car)` for nobody. It goes on from where it is, at its speed, with the same `id`, `near` and `own()`, and whoever sits in it stays there. From then on Ben's hands lead it, and his machine answers them at once. A key he pressed before is no press in it. No screen shows a jump: each eases over, in a second or two, from the moment at which it drew the car to the one at which it draws it now. Call it on the server, outside or inside a step; when two want the wheel in one step, the last call counts, so ask first whether `car.player` is nil.

What must go back together is one thing. Two cars that crash into each other are one thing with two bodies in its `near`.

## The step

`step(thing, at)` runs 60 times a second for each thing: on the server for all, and on a player's machine for their own. It is the same function on both.

- **It keeps what it changes in its own thing.** Anything else isn't put back when the server disagrees, so the compiler refuses it, in the step and in each function it calls. It refuses a clock, `math.random()` and an Instance too, which say something else when the step runs again: `at.now()`, `Random(at.tick)` and `at.place(thing)` say the same. A `let`, what a ray meets and a player's `UserId` may be read.
- **In Studio, `careful` finds what the compiler can't look into:** a function value from elsewhere, a trait's method, a Luau package. Each step on a player's machine runs twice from the same start, and stops with an error naming the field that came out different. Nothing finds another thing's `near` read straight where `at.seen(other)` was meant.
- **What it does to others goes under `if at.server`.** What stands there is in no client's code, so it names the server's own lists and functions, `shots.push(shot)`, with nothing handed in. On a player's machine, a step that changes another's thing stops with an error in `careful`. The player's own things may change one another, since all of them go back together: a walker sets the wheel of the car they lead. Set a value there, don't count one up, which `careful` doesn't see.
- **It may guess at what the server will decide for its own thing,** such as that a parry staggers it. A wrong guess is put back. What only the server can know goes under `if at.server`.
- **No chance, clock or Instance in it.** Use `at.now()` for the time.
- `at.things()`, `at.thing(id)`: the things this side knows, the oldest first on every side.
- `at.seen(other)`: a copy of another thing as the player's screen showed it when they acted, by the steps that screen was told of. Judge a hit by it: its `near` and the age of each `Since` are theirs. Change `other`, not the copy. The server's `other` may have died since: test that too, under `at.server`.
- `at.place(thing)`: where it stood on that screen, to a part of a step, or where the step's own thing stands now. `nil` where `rules.place` gave none. Aim at this, not at a place read from `at.seen(other).near`, which is of a whole step.
- `at.near(thing)`: its `near` as that screen drew it, a copy between two steps: how far it crouched and leaned when the shot met it.
- `at.tell(event)`: everybody near hears it once: this player at once, the others from the server. The function given to `screen_of` plays it. The two sides' tellings are one event when they are within half a second and hold the same, places within 4 studs and numbers with a fraction within a tenth. Where each of a quick row must be heard, such as shots, put their count in the event. An error in that function is reported, and stops nothing else.
- **What a screen told and the server never did:** a blow that didn't count after all, some 1 in 100 at a ping of 100 ms with lost messages. `screen.undone = |event| { ... }` is called with it once, at most three steps after the server's word is here. A sound is over by then. Take back what stays: a mark, a flash, a number. When the server does it after all, only later, it is heard again.

## A blow from outside

What one player's step does to another player is in that one's past: their own screen has run on since. They are put back, and what they did meanwhile is undone. A shove or a stagger they shouldn't miss a step of goes in a `Later` in their `own`, for the first step they still hear of in time, `at.reach(them)`. Both sides take it out at that step:

```rivet
use rivet.act.{Later}

pub struct Pain {
    staggers: Later[number] = Later()
}

type Boxer = Thing[Near, Pain, Kept, Hands]
type Ring = Step[Near, Pain, Kept, Hands, Sound]

-- The one who hits, on the server.
fn hit(foe: Boxer, at: Ring) {
    if at.server {
        foe.own().staggers.add(0.4, at.reach(foe))
    }
}

-- In the step of the one who is hit, on both sides.
fn feel(boxer: Boxer, at: Ring) {
    for seconds in boxer.own().staggers.take(at.tick) {
        print("{boxer.id} staggers for {seconds} s")
    }
}
```

It comes as much later as their connection needs: 0.19 s at a ping of 100 ms, at most half a second, and at once for what no player leads. From a trap, outside a step, it is `arena.at.reach(them)`. What must not wait, such as a death, is set straight away.

## Since

A state is a value and a `Since`: set the value and call `start()` together, as `go` does above. A new `Since()` starts by itself in the step it is put in a thing, or in the next step when a remote puts it there. Nobody tells it the time: it counts wherever a thing holds it, in a list, a case or a struct in a struct, on the server and on every screen.

| Call | Gives |
|---|---|
| `since.age()` | seconds run, in the frame drawn too |
| `since.start()` | from now on |
| `since.start(ago: 2)` | as if it had run for 2 seconds already, also where the server is younger than that. A stretch or a beat it jumps over doesn't come |
| `since.age_at(at.view)` | its age at another moment, in steps of the server |
| `since.phase(0.2, 0.1, 0.3)` | which stretch it is in, 1 to 4 here, and whether this is that stretch's first step |
| `since.beat(0.5)` | whether a beat falls on this step, the first after 0.5 s |
| `since.freeze(0.06)` | stands still from the next step on, for so long. The longest wins, and a `start()` during it counts from its end |
| `since.frozen()` | whether it stands still in this step |

Times are whole steps: 0.2 s is 12. A step that begins with `if near.since.frozen() { return }` leaves presses waiting until it ends.

What somebody is at takes twice as long from now on, and goes on from where it is:

```rivet
fn slow(boxer: Boxer) {
    let since = boxer.near.since
    since.start(ago: since.age() * 2)
}
```

What it counts with is its own: no game reads or sets it.

A game that draws or strikes a thing at a moment of its own asks the thing: `thing.near_at(moment)` is a copy of what was told of it by then, and each `Since` in it is as old as it was at that moment. In `thing.track.nears`, the words themselves, a `Since` has no age, and asking for it stops with an error.

```rivet
-- Whether they had just begun it, a tenth of a second before what the screen shows.
fn began(boxer: Boxer, shown: number) -> bool {
    boxer.near_at(shown - 6).since.age() < 0.3
}
```

## Until

How long something goes on from now, such as how long a bot keeps its head down, is an `Until`. A new one is over.

```rivet
use rivet.act.{Until}

struct Nerve {
    ducks: Until = Until()
}

let luck = Random()

fn keeps_down(nerve: Nerve, shot_at: bool) -> bool {
    if shot_at and nerve.ducks.over() {
        nerve.ducks.lasts(2 * luck.NextNumber(0.6, 1.4))
    }

    nerve.ducks.runs()
}
```

| Call | Gives |
|---|---|
| `until.lasts(0.5)` | from now on, for half a second |
| `until.runs()`, `until.over()` | whether it still goes on, or no longer |
| `until.left()` | seconds until it is over, and below 0 how long it has been |

It counts whole steps, and it needn't stand in a thing: a bot's own struct, a list and a file's `let` hold one as well, and it counts the steps this side runs. In a thing's `near` it is right on every screen, as a `Since` is. A `freeze` doesn't stop it.

## What a file keeps of each thing

`beside` holds something of its own for each thing: how a shooter's arms shake, or the body a screen draws. It is made when it is first asked for, and goes with the thing.

```rivet
use rivet.act.{beside}

struct Strain {
    hard: number = 0
}

let strains = beside(runners.at, |_| Strain())

fn tire(runner: Runner) {
    strains.of(runner).hard += 1
}
```

On a screen, `gone` clears away what was drawn. A thing is gone there when it left the game, or when this side no longer hears of it:

```rivet
client let marks = beside(
    screen.at,
    |runner| Part(Name: "Mark {runner.id}", Anchored: true, Parent: workspace),
    gone: |mark| mark.Destroy(),
)
```

`strains.all` is the map of what it holds now, by the things' ids. What a step changes doesn't belong here, since it isn't put back: that stays in the thing.

## Hands

What a player presses and holds: a struct of `Press`es, bools, numbers, Vector2s and Vector3s, or of structs of these, one deep. All but a `Press` and a struct may be `nil`, for what the player hasn't chosen, `gear: int? = nil`: that costs a byte a step. Anything else is an error where it is written.

- `screen.follow(Keys)`, once: each hand goes as the key of its own name in a `client input struct`. A `Press` is pressed; a bool is the button, a number the two keys, a Vector2 the stick. A key without a hand is the game's own, such as `heal` above.
- `Keys.Enabled = false` lets go of them all, for a menu or a death, and presses are none until `turn_on(Keys)` of `rivet.steer`, which gives back what steers and is still held. The key that closes the menu goes in an `input struct` of its own.
- The rest, where the player looks for instance, the client sets in `screen.hands`, at any time, or in `screen.read = |tick| { ... }`, which runs before each step, after the keys. What `read` sets counts.

- Where the player looks, with a camera of the game's own, is a `Gaze`: the mouse and the right stick turn it in the same frame, slower through a sight, and not while the keys are off. `gaze.frame()` is for the camera, `gaze.yaw` and `gaze.pitch` for the hands:

```rivet
use rivet.gaze.{Gaze}

-- Degrees for each point of the mouse, and how far down and up it goes, in radians.
client let gaze = Gaze(mouse: 0.25, low: -1.2, high: 0.7)

client {
    gaze.run(Keys)
}
```

- `press()` on the client, `take()` in the step: one press is taken once, and one never taken is gone after `keep` seconds. `waits()` looks without taking.
- A press is answered in the very next frame, also between two steps: the step due next runs at once, and the frames after wait for it, so nothing runs more often. Sounds and cases are there in that frame, and places go on evenly.
- When hands come late, the server repeats the last ones for 0.1 s, then takes none held. A press isn't lost with a message, unless it is older than `keep` by the time it comes. A press with no thing of the player's to do it is none.
- Numbers come as the client sent them, but one that is none (`0 / 0`) or has no end is 0. Clamp them in the step.

## The server, outside a step

Remotes, blows from traps, rounds: read and change any thing straight, at any time. The screens of all, its own player's too, get it.

| Call | Does |
|---|---|
| `arena.of(player)` | the player's things, the one they have led longest first |
| `arena.lead(thing, player)` | another player leads it from now on, or with none the server does |
| `arena.at.things()`, `arena.at.thing(id)` | all of them, or one, `nil` when it is gone |
| `arena.now()` | the time in seconds, of the last step, for cooldowns |
| `arena.tell(thing, event)` | everybody near the thing hears it |
| `arena.before = \|tick\| { ... }` | runs before each step |
| `arena.rests = true` | no step runs, here or on any screen, until it is false again: a pause |
| `arena.speed` | how fast the game goes: 1, or less while the server can't keep up. |
| `arena.remove(thing)` | it is gone on every screen |

A client asks for such a change through a `server remote` of the game's own, and sees it when the server has made it.

## Drawing

[What others move, on your screen](../docs/guides/others-move.md) makes a small game of this: walk, drive, get in and out.

Draw in `screen.drawn = |dt| { ... }`, which runs once a frame after the library has done its part. `dt` is always more than 0, so a speed is `way / dt`: Roblox gives frames in which no time passed too, and those are left out. (In a `PreRender` handler of your own you may draw a frame late: Roblox may run it first.)

`screen.things()` holds every thing this player knows, `screen.own()` theirs. Set the pose from the state and its `age()`. Don't start an animation once and leave it: after going back the state may be another.

**Others are shown a moment in the past, evenly** (a vehicle isn't, below)**:** who is there, what they do, their events and their places all belong to one moment, `screen.shown`, a step of the server with its part. It is as far back as this player's connection needs and no further: about 70 ms more than a message takes on a rough one. It goes with the player's hands, and `at.seen` and `at.place` on the server go by it. A cheat's machine can claim another moment: a second old at most, or `Rules(oldest: 18)` steps, and what it claims goes on by 0.75 to 3 steps at each step. So a step that looks at the last three steps of a blow has missed none of it.

**What a step moves itself,** say so and say where it is:

```rivet
use rivet.act.{Nothing, ThingKind}

pub struct Post {
    at: CFrame = CFrame()

    -- 0 stands, 1 is down on one knee.
    crouch: number = 0
}

let guard_rules: Rules[Post, Nothing, Nothing, Nothing, Nothing] = Rules(
    near: Post(),
    own: Nothing(),
    kept: Nothing(),
    hands: Nothing(),
    step: |guard, at| {
        guard.near.at = CFrame(math.sin(at.now()) * 20, 3, 0)
        guard.near.crouch = math.abs(math.sin(at.now() / 4))
    },
    place: |guard| guard.near.at,
    kind: |_| .Person,
)
```

and draw each thing where `screen.place` has it:

```rivet
client let guards = screen_of(guard_rules, Players.LocalPlayer!, |_| {})
client let bodies: [int: Model] = [:]

client {
    guards.drawn = |_| {
        for guard in guards.things() {
            let at = guards.place(guard) ?? continue
            bodies[guard.id]?.PivotTo(at)
        }
    }
}
```

| `kind` | What it is | How others see it |
|---|---|---|
| `.Character` | Roblox moves it. What a thing is when a game doesn't say | Where Roblox has it |
| `.Person` | A person, a creature or a thrown thing that its step moves | A moment in the past, on a curve that keeps its speed, sharp where the speed breaks |
| `.Vehicle` | A car, a ship, a plane that its step moves | Where the server has it now: each screen runs its step on from the newest word |
| `.Together` | What touches others of its kind, or is hunted at close range: cars in a race, jets in a dogfight | At the player's own moment, beside their own car: every screen runs all of them, touches too |
| `.Rider(id)` | Whatever another thing carries: who sits in the car, a held lamp | In the space of the thing with that id, wherever that is drawn |

**A vehicle too small to tell** runs no step of its own on that screen, which would cost the most of all: it goes on from its last speed, evenly, and takes in what is new ten times a second. Too small is where a stud is less than 2 pixels, further than about 385 studs on a screen 1,080 pixels high. It goes by the size on the screen and not by how far it is, so a car in a sight is where its step has it, from the first frame. 200 vehicles over a map of 2,000 studs cost 0.7 to 1 ms a frame on a Roblox server's processor. Each that isn't small costs its own step there and about 9 µs.

- Draw the body by `screen.place(car)`. A small car's `near` is the newest word of it, as old as a message takes.
- In a player's step ask `at.place(car)` first for how far it is. `at.near(car)` makes it run its own step for the next second.

**The player's own thing** is drawn at their own step, evenly between two of them, at any frame rate. Put right by the server, it eases over.

**A car and who sits in it.** A vehicle's step reads its `near` and its hands, and nothing else: that is all another player's screen has of it. A rider's `place` is where it is in the car:

```rivet
pub struct Moving {
    what: ThingKind = .Person
    at: CFrame = CFrame()
    speed: number = 0
}

pub struct Pedals {
    throttle: number = 0
    steer: number = 0
}

pub type Mover = Thing[Moving, Nothing, Nothing, Pedals]

fn move(mover: Mover, _: Step[Moving, Nothing, Nothing, Pedals, Nothing]) {
    let near = mover.near
    let hands = mover.hands

    match near.what {
        Vehicle => {
            near.speed = (near.speed + hands.throttle) * 0.99
            near.at *= CFrame.Angles(0, -hands.steer * near.speed / 4000, 0) * CFrame(0, 0, -near.speed / 60)
        }
        Person => near.at += Vector3(hands.steer, 0, -hands.throttle) * (16 / 60)
        _ => {}
    }
}

fn movers() -> Rules[Moving, Nothing, Nothing, Pedals, Nothing] {
    Rules(
        near: Moving(),
        own: Nothing(),
        kept: Nothing(),
        hands: Pedals(),
        step: move,
        place: |mover| mover.near.at,
        kind: |mover| mover.near.what,
        name: "movers",
    )
}

-- Into the seat.
fn sit(who: Mover, car: Mover) {
    who.near.what = .Rider(car.id)
    who.near.at = CFrame(0, 1.5, 0)
}
```

A vehicle is drawn some tenths of a second later than people are, so the server knows two moments of each screen, `at.view` and `at.present`. `at.seen` and `at.place` take the one of the thing they are asked for, and a rider's place is their seat in the car as that screen drew it.

**Things that touch.** Two cars side by side at 700 km/h can't each be drawn where the server last had them: they would touch on no screen. So every screen runs all `.Together` things itself, at its own player's step, from the hands the server tells ahead, and runs them again when the server says otherwise. The step is the game's own, with one rule: read the others through `at.near` and `at.place`, which give each as it was after the step before. Then it doesn't matter which of them steps first, and both sides work out the same push:

```rivet
pub struct Racing {
    @sent(nearest: 1 / 128)
    at: Vector3 = Vector3.zero

    @sent(nearest: 1 / 16)
    speed: Vector3 = Vector3.zero
}

type Racer = Thing[Racing, Nothing, Nothing, Pedals]
type Track = Step[Racing, Nothing, Nothing, Pedals, Nothing]

let WIDE = 6.5

fn race(car: Racer, at: Track) {
    let near = car.near
    let here = near.at
    var push = Vector3(car.hands.steer * 160 - near.speed.X * 4, 0, car.hands.throttle * 190 - near.speed.Z * 0.27)

    for other in at.things() {
        if other.id != car.id {
            let there = at.near(other)
            let off = here - there.at
            let deep = WIDE - off.Magnitude

            -- A spring, and a damper: what one gets, the other gets the other way.
            if deep > 0 {
                push += off.Unit * math.max(420 * deep - 9 * (near.speed - there.speed).Dot(off.Unit), 0)
            }
        }
    }

    near.speed += push / 60
    near.at += near.speed / 60
}

fn racing() -> Rules[Racing, Nothing, Nothing, Pedals, Nothing] {
    Rules(
        near: Racing(),
        own: Nothing(),
        kept: Nothing(),
        hands: Pedals(),
        step: race,
        place: |car| CFrame.new(car.near.at),
        kind: |_| .Together,
        name: "racing",
    )
}
```

| At 700 km/h, 20 ms of jitter and 2% lost | 100 ms | 200 ms |
|---|---|---|
| The other car in place at the first touch, within half its width | 228 of 228 | 225 of 226 |
| How far off it was then: half of the touches, and the worst | 0.04 and 0.9 studs | 0.15 and 4.0 |
| The largest jump of another car in 999 of 1,000 frames | 0.21 studs | 0.39 |

- It costs each player's machine: eight cars take 0.6 ms a frame on a Roblox server's processor, since each word that corrects one runs all of them again. For cars that people stand beside and shoot at, `.Vehicle` is cheaper.
- Give it wheels, a stick, that take time to turn. A car that can go from full left to full right in one step is wrong on the others' screens until they hear of it.
- An event in the step, a crash, sounds at once on every screen, and once.
- Its step reads its `near`, its hands and the others of its kind. What it does to a person goes under `if at.server`.

**People nearer to now.** `Rules(nearer: 6)` draws them so many steps later than what was told of them, and guesses the rest. Shots are judged less far back, and somebody who turns is drawn wrong until the word of it comes:

| `nearer` | Behind the server, at 100 ms, 20 ms of jitter and 2% lost | Off a strafing player's true way: half of the time, and 95 of 100 |
|---|---|---|
| 0 | 188 ms | 0.00 and 0.02 studs |
| 3 | 138 ms | 0.04 and 0.6 studs |
| 6 | 88 ms | 0.6 and 2 studs |

What happens then, with nothing to write:

| When | Then |
|---|---|
| It comes near | It is there from the moment it was first told of, already moving |
| It goes away or is removed | It goes once the screen shows that moment, a vehicle at once. A rider comes and goes with what carries it |
| `place` gives `nil` | It isn't drawn, and `screen.place` gives `nil`. It comes back without a way between |
| What carries it is gone | It isn't drawn until it says it is elsewhere, so let the server get everybody out first |
| It is put somewhere else | It is there in the next frame, and never between. A step of over 2 studs, unlike the one before and after, is one |
| A message is late or lost | It goes on at its speed, and eases over in a tenth of a second when it was wrong |
| Nothing comes for longer | After 0.1 s it slows and stands, a vehicle after 0.35 s. More than 12 studs wrong afterwards, it is put right at once; a fast vehicle, more than a quarter of a second's way |
| A machine or the server stands still | What moved on without it eases over; nobody jumps back |
| Somebody gets in or out | They ease over from where they were drawn |
| It dies, shoots, or stops | The state, the event and the place come in one frame |

What moves is told 30 times a second, and a lost message holds nothing up.

**A body** needs more than a place: how far somebody crouches, leans and has walked in this very frame. `screen.near(thing)` gives a copy of its `near` between two steps, for your own thing, for others and for cars, and `at.near(thing)` gives the server the same one for the shot:

```rivet
-- From the feet to the eyes, in studs.
client fn eyes_of(guard: Thing[Post, Nothing, Nothing, Nothing]) -> number {
    5 - 2 * guards.near(guard).crouch
}
```

**Your own thing, at this very moment.** A step comes 60 times a second and a frame up to 240 times, so what a step left stands still for some frames. `screen.now(thing)` is a copy of the thing in this frame, on its way from the last step to the one to come: its `near`, and its `own()` where this side knows it. A camera in a soldier's head goes by it, and by `place`:

```rivet
-- Through the guard's own eyes.
client fn look_out(mine: Thing[Post, Nothing, Nothing, Nothing]) {
    let now = guards.now(mine)
    let at = guards.place(mine) ?? return
    let camera = workspace.CurrentCamera ?? return
    camera.CameraType = .Scriptable
    camera.CFrame = at * CFrame(0, 5 - 2 * now.near.crouch, 0)
}
```

For that the library runs the game's step ahead on a copy, whose events nobody hears, so no shot and no climb starts twice. When the server puts the player's own thing right, `place` goes there little by little, and `now` is there at once: draw at `place`.

Numbers, `Vector3`s and `CFrame`s in it are on their way from one step to the next, and an angle that passes a whole turn goes the short way. A whole number, a text, a case and a value struct stay until the step that changed them. Where it stands is `screen.place`, which is smoother. With `nearer`, a body is so many steps older than its place: only the place is guessed.

Two things are yours to watch:

- **`place` is worked out from what `near` holds and the step changes.** A place that comes from a `since.age()` moves on without anybody being told, so the others see it stand.
- **How fine `near` is told.** A walker with a `CFrame` in it takes 2 KB a second to each player near enough, and with a word at the field less than half of that: [What is sent](#what-is-sent).

## What is sent

Each player is told only what changed since the last step that their machine says it holds, thing by thing and field by field. A whole thing goes when it is new to them, or when nothing came through for two seconds. A game writes no remote, and packs nothing.

A field says how fine it is told, with [`@sent`](../language.md#server-and-client):

```rivet
pub struct Walker {
    @sent(nearest: 1 / 256)
    at: Vector3 = Vector3.zero

    @sent(nearest: 0.0004)
    yaw: number = 0

    -- What nobody else needs: their own machine works it out.
    @sent(never)
    sway: Vector3 = Vector3.zero
}
```

- **Without a word nothing is lost,** and a number takes 8 bytes each time it changed.
- **The word also says when a guess was near enough.** The server rounds what it tells, so a player's own screen goes back when a number is more than four steps off, here a 64th of a stud. What the rounding took away stays as their machine had it.
- **What is `@sent(never)`** stays as their machine had it too, and never sends it back. On the others' screens it has its default.
- When it still goes back, `screen.moved = |thing, before| { ... }` gives its `near` as it was, to ease the drawn car over.

| 100 ms and 2% lost, to each player | By hand, whole | Now |
|---|---|---|
| [The farm](../examples/farm/soldier.rivet), eight players and twelve bots | 26.4 KB a second | 7.3 KB |
| [The crypt](../examples/crypt/fighter.rivet), three and what comes for them | 16.2 | 5.4 |
| [The evening](../examples/evening/soldier.rivet), three players among their squads | 9.9 | 2.3 |
| [The road](../examples/road/things.rivet), three in one car on the way | 20.3 | 9.5 |

`rivet test --verbose` says what each player gets.

A player whose machine still loads is sent nothing. Once their side listens it says so, and is told the world as it is then.

A test that puts a network of its own between the two sides sets `arena.show` and `arena.newest`, the message that is never lost and the one that may be, and gives them to `screen.hear` and `screen.hear_newest`; `screen.send` goes the other way, to `arena.hear`.

## Rules

`near`, `own`, `kept`, `hands` are what each thing starts with; `Nothing()` where there is none. `step` is the step. `place` gives where a thing stands on this side now, `kind` what it is, `nearer` how much later people are drawn than they are known ([Drawing](#drawing)), and `oldest` how many steps ago at most a screen may have shown what its player is judged by, a second when a game doesn't say. `waits` is for how many steps a player's things stand and wait on the server when their line stops, 18 when a game doesn't say; what must never stand still, such as a jet, says 0 ([Limits](#limits)). `reach` is how many studs away a thing is told, 0 for everywhere, which is what it is when a game doesn't say. `sees` keeps back what a player can't see: `|player, from, thing| -> bool`, asked on the server four times a second, and at once of a thing that is new, with the place of the player's own thing; [what a hill hides](../docs/guides/seeing.md) has an answer ready. A thing that isn't told isn't on that player's machine at all, and who sits in it goes with it. `name` tells two hosts of one game apart: two that run need two names. `laws`, `|| numbers.world`, holds the world's gravity and how fast its time runs, for slow motion on every side at once ([the guide](../docs/guides/laws.md)). `careful` is on in Studio and in `rivet test`, and off in a game.

`rules` is a `let` of both sides, each with its own copy. A game whose sides differ, such as a step that shoots at one map on the server and at another on the client, writes a function that gives a `Rules`, and calls it on each.

## Testing

`rivet test` runs each player's own client. Test with `--ping 150 --loss 2` too, and expect `screen.backs` to have grown where a test is about going back: with none, it shows nothing. Play it with `--ping 40 --pause 300` as well, where the line stops now and then: a test that counts exact steps fails there with nothing wrong, and `--verbose` says how often it stopped. Both sides in one test never share a table, as on Roblox.

## Limits

- Each player has one screen for each host, and a step runs only for their own things, and for others' vehicles. A pet that a player leads is theirs too: `arena.add(player)` twice. `screen.own()` is the one they have led longest: their person, not the car they took over.
- A thing remembers 1 second for `seen`. Someone further behind than that is judged by what they saw 1 second ago. The player's own machine says how far behind it is, so a cheat can play as somebody a second behind, who still hits what has long been behind a wall. In a game with guns say how much of that you allow: `Rules(oldest: 18)` is three tenths of a second, for everything that a step asks of others. Take the farthest player to be fair to, there and back, in steps, and add 6: 18 is for 200 ms ([Cheaters](../docs/guides/cheating.md)).
- An error in one thing's step, `place`, `kind` or `sees` stops nothing else, neither the other things nor anybody's screen. That thing stands still until it runs through again, and a warning says once which thing it is.
- When a player's machine stands still, as while a place loads, its things do in the next frame what they missed, a second of it at most, and what the player does from then on counts at once. A press made while it stood is lost if that took longer than 0.3 seconds. When the server stands still, as while somebody joins, it does the steps that it missed as soon as it goes on, eight in a frame and a second of them at most, by the hands that came meanwhile. So nobody loses a step or is put back, and shots count again at once: with stops of a third of a second every five seconds, 234 of 263 shots hit at 120 ms, and before 29 December 2026 it was 201. A server whose steps take more than 5 ms would only fall further behind. It leaves out what is more than eight steps, and there shots count again within about a second.
- When the server has more to do than it can, and that for longer than half a second, the game goes slower, and evenly, on every screen too. It does only as many steps in a frame as it needs for nine tenths of the speed that it could reach. On a real server a step of 31 ms gave 32 frames a second with a step in each; before 31 December 2026 it was 4 frames a second with eight steps in each, and in our test stand 4 presses of 30 came to something, where now all do. `arena.speed` says how fast it goes, 1 being as fast as it should. That it goes slower at all means that a step is too dear: [speed.md](../docs/guides/speed.md).
- When a player's line stops for a moment, as a home's Wi-Fi does, their things wait on the server for the hands that it held up, 0.3 seconds at most. When those are here, their things do the steps that waited as they did them on their player's screen, three steps in one, so nobody is put back. On the farm at 40 ms, with 200 shots spread evenly over a minute and a stop once in ten seconds, 194 count that hit on the shooter's screen where a stop takes 0.3 seconds, and 188 with `waits: 0`; with stops of 0.6 seconds 183, of a second 173. That a stop spoils nothing after it does the most: before 28 December 2026 it was 133. The waiting is for what is done in the stop itself. What it doesn't do, and what it costs:
    - A shot fired in the stop itself, at somebody who keeps changing direction, mostly misses: nothing comes in either, so the screen shows the others where they would be if they had gone on. 52 of 144 of those count, and 12 did when nothing waited. Where only what the player sends is held up, all of them do.
    - The others see who waits stand for the moment, and then hurry three times as fast. So they have up to 0.3 seconds less to answer a blow that a swing tells of: in the crypt 26 steps after stops of 0.2 seconds and 20 after 0.3, where 33 were meant. `at.reach(foe)` counts that in.
    - Nobody is hit by what is longer ago than `oldest`. So with `oldest: 18` a player at 40 ms is waited for 0.13 seconds and one at 100 ms 0.07. What comes later than that is done late: a press if it isn't older than its `keep`, by where they look by then.
    - Who was late for a second in all isn't waited for any more, and gets a tenth of a step back with each step.
    - A vehicle, what every screen runs, and all of a player who leads one of these wait for nobody: the others see it roll on. The same is true of a game that says `Rules(waits: 0)`, as [Tailwind](../examples/flight/plane.rivet) does: a jet that stands in the air for a quarter of a second is worse than a shot that misses.
    - What is taken from somebody who waits, such as a ball, goes on from where everybody saw it stand. The steps that it waited are lost to it.
    - In a step that waited, `at.tick` is that step, and `at.newest()` the one that everybody else is at. Note by the second when a thing happened that others ask for, such as a death that is played again. A `Since` or `Until` in a thing goes by the step that is done: in a step that waited, those of its own player's things show that one, and those of all others the newest. So a blow on somebody who waits begins for everybody when it was struck.
- Where a game says how old a shot may be (`oldest`), a screen's clock and its picture stay close enough for that, and some of what comes late is guessed or waited for. Two things still make most shots miss with `oldest: 18`: a way there and back of 250 ms, and messages that come very unevenly, by up to 100 ms on a way of 100 ms, or by up to 60 on one of 150.
- It needs no Server Authority, and doesn't use it.
