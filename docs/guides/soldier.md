# A soldier with a rifle

<!-- guide 80
job: they walk, climb, lean, aim, fire and fall, at once for their player, and the server decides who was hit
luau: a controller, a gun framework and a lag compensator, made to fit
-->

They walk, run, crouch, lean, climb over a wall, aim, fire, reload and fall. Their own player sees all of it at once, and the server decides who was hit. In Luau that is some thousand lines, written once for each side, before the first shot feels right.

Rivet has these parts ready. This guide puts them together on a flat field, from an empty folder, in about 15 minutes. It assumes [Acting at once](at-once.md): a step, `near`, `own` and `hands`.

| Part | What it does | What it asks of you |
|---|---|---|
| `rivet.walk` | a body: walk, run, crouch, lie down, crawl, lean, climb, fall | a ground, and what the hands want |
| `rivet.rifle` | arms and a rifle: sway, aim, trigger, kick, magazines | the same, and a body |
| `rivet.bullet` | a bullet that slows and falls, and whom it meets | the boxes of a body |
| `rivet.boxes` | a ground made of boxes, for all three | your boxes |
| `rivet.gaze` | where the player looks | your keys |
| `rivet.others` | the others, drawn as people | how each stands, and a model |

Each stands alone. A game with swords takes `rivet.walk` and leaves the rest.

## The field

What players walk on, climb over and hide behind is one list of boxes. The same list makes the parts they see.

```rivet
-- field.rivet
use rivet.boxes.{Boxes}

-- What the field is made of. In metres: what is built here is what players walk on, and what stops a bullet.

pub enum Stuff {
    Grass
    Wall
    Leaves

    fn color(self) -> Color3 {
        match self {
            Grass => Color3.fromRGB(104, 122, 82)
            Wall => Color3.fromRGB(168, 160, 146)
            Leaves => Color3.fromRGB(74, 96, 58)
        }
    }
}

pub let METRE = 1 / 0.28        -- studs

pub type Field = Boxes[Stuff]

-- By its middle, the ground under it, and its size: a wall to lean on, one to climb over, and a bush.
fn made() -> Field {
    let field: Field = Boxes(ground: .Grass, stops: |stuff| stuff != .Leaves)
    field.box(6, 0, -12, wide: 4, high: 2.4, deep: 0.3, stuff: .Wall)
    field.box(-5, 0, -10, wide: 6, high: 0.9, deep: 0.4, stuff: .Wall)
    field.box(0, 0, -20, wide: 3, high: 1.5, deep: 2, stuff: .Leaves)
    field
}

-- Each side builds its own, from the same list.
pub let field = made()

client fn part(at: CFrame, size: Vector3, stuff: Stuff) {
    Part(Anchored: true, CFrame: at, Size: size, Color: stuff.color(), Parent: workspace)
}

client {
    part(CFrame(0, -0.5, 0), Vector3(600, 1, 600), .Grass)

    for box in field.boxes {
        part(CFrame(box.at) * CFrame.Angles(0, box.turn, 0), box.size, box.stuff)
    }
}
```

`stops` says which stuff stops a body and a bullet. Leaves only hide.

A bullet goes through a wall of boards. `wood` says how many metres of wood a box holds from one side to the other: `Boxes(ground: .Grass, stops: |stuff| stuff != .Leaves, wood: |box| if box.stuff == .Boards { 0.04 } else { 0 })`. It comes out slower and goes on, `field.sees` still says no, and `field.shields(from, to)` says whether anything keeps bullets out.

## What a soldier is

The parts give you plain structs. You hold them in your own, beside your own states:

```rivet
-- soldier.rivet
use rivet.act.{Since, Step, Thing}
use rivet.bullet.{Limb, Round}
use rivet.rifle.{Arms, Handling, Rifle, RifleHands}
use rivet.walk.{Limits, WalkHands, Walker}
use field.{METRE}

-- What a soldier is in this game.

-- How they walk, aim and shoot. Every number is the game's: `Handling(walking: Walking(run_speed: 6))`.
pub synced var numbers = Handling()

-- The game's own states. The body and the arms have theirs.
pub enum Doing {
    Up
    Fallen
}

pub struct Near {
    body: Walker = Walker()
    arms: Arms = Arms()
    doing: Doing = .Up
    since: Since = Since()
}

pub struct Own {
    @sent(nearest: 0.01)
    tired: number = 0

    rifle: Rifle = Rifle()
}

-- What only the server knows.
pub struct Kept {
    flying: [Round] = []
}

pub struct Hands {
    legs: WalkHands = WalkHands()
    gun: RifleHands = RifleHands()
}

pub enum Sound {
    Shot(by: int, from: Vector3, way: Vector3)
    Struck(at: Vector3)
}

pub enum Place {
    Head
    Body
}

pub type Soldier = Thing[Near, Own, Kept, Hands]
pub type Now = Step[Near, Own, Kept, Hands, Sound]

-- What holds them back: whoever has fallen neither walks nor shoots.
pub fn limits(near: Near, tired: number) -> Limits {
    Limits(tired: tired, may: if near.doing == .Up { .All } else { .Nothing })
}

let HEAD = Vector3(0.2, 0.26, 0.22) * METRE

-- Somebody as boxes: what others see, and what a bullet strikes. The head comes first.
pub fn limbs(near: Near) -> [Limb[Place]] {
    let feet = near.body.feet(numbers.walking)
    let turn = CFrame.Angles(0, near.body.yaw, 0)

    if near.doing == .Fallen {
        return [
            Limb(part: .Head, at: turn * CFrame(0, 0.15 * METRE, -0.9 * METRE) + feet, size: HEAD),
            Limb(part: .Body, at: turn * CFrame(0, 0.15 * METRE, 0) + feet, size: Vector3(0.45, 0.28, 1.5) * METRE),
        ]
    }

    let head = near.body.eye(feet, near.body.lean, numbers.walking)
    let high = (head - feet).Y - 0.13 * METRE

    [
        Limb(part: .Head, at: turn + head, size: HEAD),
        Limb(part: .Body, at: turn + feet + Vector3(0, high / 2, 0), size: Vector3(0.45 * METRE, high, 0.28 * METRE)),
    ]
}

-- Puts somebody on the field, in metres, with a full rifle.
pub fn stand(man: Soldier, at: Vector3) {
    man.near.body.at = at * METRE
    man.own().rifle = Rifle.full(numbers.shooting)
}
```

- **`Near`** is what everybody is told. `Walker` is the body, `Arms` is what the hands do: whether the gun is low for a run or at the eye, and whether a magazine is being changed. For whoever a program plays, `arms.easy = true` says that no enemy is near: they walk upright, the rifle slanting to the left hip, and it is at the eye as fast as ever.
- **`Own`** is what only their player knows: how tired they are, and the rounds in the rifle.
- **`Doing`** is yours. The library knows nothing of falling, sitting or being carried. It asks one thing: how much a soldier can do now. That is `limits`.

## What a bullet does

```rivet
-- hits.rivet
use rivet.bullet.{Limb, flies}
use field.{Field}
use soldier.{Now, Place, Soldier, limbs}

-- Their bullets on by one step, on the server. Each is judged by what its shooter's screen showed.
pub fn fly(field: Field, man: Soldier, at: Now) {
    man.kept().flying.retain(|round| {
        let feet = |other: Soldier| other.near.body.at

        let boxes = |other: Soldier| -> [Limb[Place]]? {
            let seen = at.near(other)
            if seen.doing == .Up { limbs(seen) } else { nil }
        }

        -- Until it meets something, it stays in the list for a second and a half.
        match flies(round, field, at.things(), feet, boxes) ?? return round.flies_on() {
            Body(other, _, there) => {
                other.near.doing = .Fallen
                other.near.since.start()
                at.tell(.Struck(there))
            }
            Wall(struck) => at.tell(.Struck(struck.at))
        }

        false
    })
}
```

`flies` moves one bullet by one step and says what it met. `at.near(other)` is the other soldier as the shooter's screen showed them, so whoever aims at what they see hits it, on a slow connection too.

A hit here is a fall. A game with wounds writes them in the `Body` arm. Behind boards a bullet does less: `round.force` is what they left it, 0 to 1. On the screen, `flies(…, pierces: |board| …)` hears of each wall of boards it goes through, with `board.at` where it went in and `board.out` where it came out, for the marks.

## The step

```rivet
-- arena.rivet
use rivet.act.{Rules, host, screen_of}
use rivet.bullet.{Round, shot}
use rivet.rifle.{handle}
use rivet.walk.{lie, walk}
use field.{field}
use hits.{fly}
use soldier.{Hands, Kept, Near, Now, Own, Soldier, Sound, limits, numbers}

-- One step of a soldier, 60 times a second: on the server, and on their own player's machine.
fn step(man: Soldier, at: Now) {
    let near = man.near
    let own = man.own()
    let limits = limits(near, own.tired)

    if at.server {
        fly(field, man, at)
    }

    match near.doing {
        Up => walk(near.body, field, man.hands.legs, numbers.walking, limits)
        Fallen => lie(near.body, field)
    }

    own.tired = numbers.walking.tired(own.tired, near.body.runs(man.hands.legs, limits))

    if let Fired(from, way) = handle(own.rifle, field, near.body, near.arms, man.hands.legs, man.hands.gun, numbers, limits, man.id, at.tick) {
        at.tell(.Shot(man.id, from, way))

        if at.server {
            let flight = shot(from, way, numbers.shooting.cartridge)
            man.kept().flying.push(Round(of: man.id, number: own.rifle.shots, flight: flight, came: from))
        }
    }
}

let rules = Rules(
    near: Near(),
    own: Own(),
    kept: Kept(),
    hands: Hands(),
    step: step,
    place: |man| CFrame(man.near.body.at),
)

-- What each screen shows of what it hears.
pub client let heard: [fn(Sound)] = []

pub client let screen = screen_of(rules, Players.LocalPlayer!, |sound| {
    for hear in heard {
        hear(sound)
    }
})

pub let arena = host(rules)
```

Four lines do the work: `walk` for the legs, `lie` when they do nothing, `tired`, and `handle` for the rifle. `handle` says what the rifle did, and you say what comes of it: here a sound for everybody, and on the server a bullet.

How fine a body and a rifle are sent stands at their own fields, in `rivet.walk` and `rivet.rifle`. A field of yours says it the same way: `@sent(nearest: 0.01)` before `tired`. What the player's machine worked out is right as long as it is within four such steps of what the server has.

## The keys

```rivet
-- keys.rivet
-- Each key goes to the hand of the same name.
pub client input struct Keys {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    walk: Vector2

    @keys((.Q, .E), (.DPadLeft, .DPadRight), touch: nil)
    lean: number

    @keys(.LeftShift, .ButtonL3, touch: "Run")
    run: bool

    @keys(.C, .ButtonB, touch: "Crouch")
    crouch: bool

    @keys(.Space, .ButtonA, touch: "Climb")
    climb: bool

    @keys(.MouseRightButton, .ButtonL2, touch: "Aim")
    aim: bool

    @keys(.MouseLeftButton, .ButtonR2, touch: "Fire")
    fire: bool

    @keys(.R, .ButtonX, touch: "Reload")
    reload: bool

    @keys(.V, .ButtonY, touch: "Single")
    switch: bool
}
```

Each key goes to the hand of its own name, in `legs` and in `gun`.

## What the player sees

```rivet
-- view.rivet
use rivet.gaze.{Gaze}
use rivet.rifle.{STEEP, gun_at, own_eye}
use rivet.walk.{Settle}
use arena.{heard, screen}
use field.{METRE}
use keys.{Keys}
use soldier.{Soldier, limbs, numbers}

-- What a player sees: through their own eyes, their rifle, and the others.

pub client let gaze = Gaze(low: -STEEP, high: STEEP)

client fn grey(size: Vector3, color: Color3) -> Part {
    Part(Anchored: true, CanCollide: false, CanQuery: false, Size: size, Color: color, Parent: workspace)
}

client let rifle = grey(Vector3(0.05, 0.14, 0.85) * METRE, Color3.fromRGB(52, 54, 58))
client let settle = Settle()
client let bodies: [int: [Part]] = [:]

client fn draw_mine(mine: Soldier, dt: number) {
    let man = screen.now(mine)
    let body = man.near.body
    let hold = man.own().rifle.hold
    let eye = own_eye(body, hold, settle.place(body, dt), gaze.yaw, gaze.pitch, numbers.walking)
    let camera = workspace.CurrentCamera ?? return
    camera.CameraType = .Scriptable
    camera.FieldOfView = math.lerp(70, 50, math.clamp(hold.carry.at.X, 0, 1))
    camera.CFrame = if man.near.doing == .Up { eye } else { gaze.frame() + limbs(man.near)[1].at.Position }
    rifle.CFrame = gun_at(eye, body, man.near.arms, hold, man.own().tired, numbers) * CFrame(0, 0.45, -0.6)
}

client fn draw_other(man: Soldier) {
    let near = screen.near(man)
    let parts = bodies[man.id] ?? limbs(near).map(|limb| grey(limb.size, Color3.fromRGB(128, 126, 118)))
    bodies[man.id] = parts

    for (i, limb) in limbs(near).enumerate() {
        parts[i].CFrame = limb.at
        parts[i].Size = limb.size
    }
}

client fn draw(dt: number) {
    for man in screen.things() {
        if man.player == screen.me {
            draw_mine(man, dt)
        } else {
            draw_other(man)
        }
    }

    for (id, parts) in bodies {
        if screen.at.thing(id) == nil {
            for part in parts {
                part.Destroy()
            }

            bodies.remove(id)
        }
    }
}

client {
    screen.follow(Keys)
    gaze.run(Keys)

    screen.read = |_| {
        let hands = screen.hands
        hands.legs.there = true
        hands.legs.yaw = gaze.yaw
        hands.legs.pitch = gaze.pitch
        hands.gun.trigger = Keys.fire.GetState()
        hands.gun.look = Keys.reload.GetState()
    }

    screen.moved = |man, was| {
        let _ = settle.moved(was.body, man.near.body, numbers.walking)
    }

    heard.push(|sound| {
        match sound {
            Struck(at) => {
                let mark = grey(Vector3.one * 0.2, Color3.fromRGB(240, 220, 160))
                mark.Position = at
                Debris.AddItem(mark, 0.5)
            }
            Shot(_, _, _) => {}
        }
    })

    screen.drawn = |dt| draw(dt)
    screen.run()
}
```

- `screen.now` is the soldier in this very frame, between two steps.
- `own_eye` is where the eye is, and `gun_at` where the gun is. The bullets leave along that same gun.
- `Settle` hides it when the server puts the player right by a few centimetres.
- The keys can't say three things: `there`, that these hands are a player's; where they look; and `trigger`, that the button is still held. Without `there` the body never turns.

## On the field

```rivet
-- main.rivet
use rivet.rifle.{Rifle}
use arena.{arena}
use soldier.{numbers, stand}

-- Who is on the field: each player with a full rifle, and three who only stand there.

for i in 1..3 {
    stand(arena.add(), Vector3(i * 3 - 6, 0, -25 * i))
}

on Players.entered |player, stay| {
    let man = arena.add(player)
    stand(man, Vector3(math.random(-8, 8), 0, 5))

    on stay.ended {
        arena.remove(man)
    }
}

-- Whoever has fallen stands again after five seconds.
arena.before = |_| {
    for man in arena.at.things() {
        if man.near.doing == .Fallen and man.near.since.age() > 5 {
            man.near.doing = .Up
            man.own().rifle = Rifle.full(numbers.shooting)
        }
    }
}

arena.run()
```

Walk with W, A, S and D, run with Shift, lean with Q and E, crouch with C, and climb with Space. The right button aims, the left one fires, R reloads. The three grey ones in the north fall when you hit them.

## Make it feel like your game

Every number is in one place, and [changes while you play](tuning.md). Lengths are metres and times are seconds:

```rivet,piece
pub synced var numbers = Handling(
    walking: Walking(run_speed: 6, crouch_in: 0.25),
    shooting: Shooting(per_minute: 600, kick_hip: 120),
)
```

`Walking` has the legs, `Aiming` how still the gun is, `Shooting` the rounds and the kick, and `Gun` what a gun measures and how long its magazine takes. Another rifle is another `Gun` and another `Shooting`.

Others see a whole body under the eye, and it has to fit there. With `crouch_down: 0.63, crouch_rises: 0.19` in `Walking` it kneels with a straight back; with the default of 0.7 it bends far over.

## Over a wall

Who crouches behind a wall sees stone, and standing up shows half a man. With `over_edge` in `Walking`, a crouched player who aims comes up until the eye is that far over what is ahead, and goes down again when they let go:

```rivet,piece
pub synced var numbers = Handling(walking: Walking(over_edge: 0.13))
```

The barrel lies 7 centimetres under the eye, so with 0.13 the shot clears the edge, also when they look down over it. Nobody rises where the knee is high enough, where not even who stands would see over, or when they lean past the end of the wall. Up there they go down only when a lower place has been enough for `peek_waits` seconds, so nobody bobs past a gate, and who looks so steeply down that no height helps stays up. `near.body.peeks` says that somebody is up like this. A bot does the same with `crouch` and `aim`.

## Lie down and crawl

`hands.legs.prone` lies down for as long as it is true: over the knee and one hand, in a second and a half. Bring a key for it, and tell the hands and the view:

```rivet,piece
client var lies = false

client fn ask() {
    screen.hands.legs.prone = lies
}

client fn look(body: Walker) {
    gaze.yaw = body.held(gaze.yaw, numbers.walking)
}
```

Who lies crawls at `crawl_speed`, and the gun fires only once they lie still. Told to walk as they get up, they take the first step off the knee. Then it rests on the ground: it wavers and kicks less, by `prone` in `Aiming` and `climb_prone` in `Shooting`. They turn the head and the arms at once and the body after it, which is what `held` keeps to. A bullet meets the lying body, as everybody sees it. Nobody lies down where the legs have no room, and nobody gets up under a low roof.

Beside a wall a leg comes in or is drawn up, and is never in the stone. The rifle keeps out of it too: it is moved aside, and close before a wall it lies across. Still, both elbows stand on the ground. For that, the rifle has to be near enough while its owner doesn't aim: `lying_move` in `Gun`, `Vector3(-0.1, 0.1, 0.05)` with that `eye_prone`. With `lie_off`, who lies down before a wall goes back until the gun has that many metres of room. A real rifleman on both elbows has his barrel 29 to 39 centimetres over the ground: `eye_prone: 0.4` gives 33. A shot pushes the gun, the shoulders and the head of who lies back by 2 to 3 centimetres, and they are there again after half a second. Two shots of a rifleman without a rest, in a film of DVIDS, go like that.

Your own hands do it by themselves: the left one goes to the ground, the right one keeps the rifle, and both carry you by turns as you crawl. Lying, the forearms are in the way of a steep look down, so give the look less room:

```rivet,piece
client fn look(body: Walker) {
    gaze.low = math.lerp(-STEEP, math.rad(-10), body.prone)
    gaze.high = math.lerp(STEEP, math.rad(30), body.prone)
}
```

## Add a state of your own

A soldier who drinks from his bottle walks slowly and can't shoot. That is a case, a line in `limits`, and an arm in the step:

```rivet,piece
pub enum Doing {
    Up
    Drinking
    Fallen
}

pub fn limits(near: Near, tired: number) -> Limits {
    match near.doing {
        Up => Limits(tired: tired)
        Drinking => Limits(tired: tired, limp: 1.2, may: .Nothing)
        Fallen => Limits(tired: tired, may: .Nothing)
    }
}
```

In the step, `Up | Drinking => walk(...)`. With `limp` they go no faster than so many metres a second, and neither run nor climb. No file of the library changes.

## A person instead of two boxes

The library draws the others as people too: feet that stay where they are planted, steps up a stair, three ways to hold a rifle, a reload, a fall. A hundred cost about as much as twenty, since whoever is far away shares their steps with others.

It needs to know how somebody is, whatever your own states are called. `Near` says it with `person`:

```rivet,piece
-- soldier.rivet
use rivet.person.{Person, Seen}

pub struct Near: Seen {
    body: Walker = Walker()
    arms: Arms = Arms()
    doing: Doing = .Up
    since: Since = Since()

    fn person(self) -> Person {
        Person(
            body: self.body,
            arms: self.arms,
            posture: match self.doing {
                Up => .Stands
                Fallen => .Lies(-Vector3.zAxis, lives: false)
            },
            since: self.since,
        )
    }
}
```

A posture is one of four: `Stands`, `Lies` with the way the bullet went, `Sits` on a bench, and `Slung` over somebody's shoulders. Whoever lies and lives gets up again by themselves once they stand.

In `view.rivet`, `bodies` and `draw_other` go, and this draws them all:

```rivet,piece
use rivet.eye.{eye_now}
use rivet.others.{Drawing, draw_man, draw_only}
use rivet.person.{stood}
use field.{Field, METRE, field}
use soldier.{Near, Soldier, limbs, numbers}

asset struct Bodies {
    @file("art/soldier.rbxm")
    soldier: Model
}

client fn draw_others(dt: number) {
    let moment = screen.shown

    let now: Drawing[Field, Near] = Drawing(
        ground: field,
        how: numbers,
        dress: |_| Bodies.soldier.Clone(),
        moment: moment,
        nearer: 0,
        dt: dt,
        eye: eye_now(),
    )

    for man in screen.things() {
        if man.player != screen.me {
            draw_man(man, now, || stood(man, numbers, moment, screen.near(man).person()))
        }
    }

    draw_only(numbers, |id| screen.at.thing(id) != nil)
}

client fn draw(dt: number) {
    if let mine = screen.things().find(|man| man.player == screen.me) {
        draw_mine(mine, dt)
    }

    draw_others(dt)
}
```

- `nearer` is the same number as in your `Rules`, which has none here, so 0: how many steps newer the place is than the look.
- With `now.stay = true`, and `draw_only(numbers, there, stay: now.eye)`, whoever fell goes on lying there once they stand elsewhere: ten at most, for a minute and a half, and they go while nobody looks.
- `show_shot` and `show_hit` make a gun jump and throw whoever is hit. Call them where the game hears of it.
- `cut_to(ahead)` is for a cut to another moment, when a replay begins or ends: nothing of a fall or a hit goes on. They keep their models. `draw_only` with nobody in it would throw those away, and to copy them again is a pause that one sees. `hide_man(id)`, in place of `draw_man`, is for one who isn't to be seen for a while.
- A body goes on from its frame before, so the first half second of a new moment is worked out unseen, a few bodies in each frame, while the old one is still on the screen: `Drawing(..., ahead: ahead)`, with an `Ahead()` of your own. All of it at once was a pause of 30 ms on the farm. [Its replay](../../examples/farm/again.rivet) does it in `get_going`. `start_over()` cuts to nothing worked out: everybody stands on new feet.
- A bullet meets what is drawn: `limbs_met` of `rivet.shapes`, instead of `limbs`, gives head, chest and legs of that same body.

The model is one Model with a `RootPart` that holds the bones, and four meshes on them, the finest first. The library puts a Humanoid into it that does nothing: [without one](traps.md#people-on-bones-make-single-frames-long) a fight has longer frames. [The farm's](../../kits/war/art/men/soldier.glb) is one to take, from Microsoft Rocketbox, and [uniforms.rivet](../../kits/war/uniforms.rivet) gives it another cloth. The steps are measured from recordings of people, whose makers want to be named: copy the lines of `soldier.glb` in [the kit's credits.toml](../../kits/war/credits.toml), and of `others.rivet` in [the farm's](../../examples/farm/credits.toml).

## Your own body

Look down, and there you are: `rivet.own_body` draws the player the very body that others see of them, with their own rifle and gloves on it. The farm and the evening do it in their `shown.rivet`.

```rivet,piece
use rivet.own_body.{draw_own, own_body}
use rivet.person.{Stance}

client let me = own_body(Bodies.own.Clone()!)

-- In every frame, once `hand.hold_up` has put the rifle where the eye wants it.
client fn draw_me(near: Near, eye: CFrame, feet: Vector3, dt: number) {
    let stance = Stance(feet: feet, near: near.person(), how: numbers)
    let _ = draw_own(me, stance, field, eye, hand, dt)
}
```

- The model is the same soldier with two meshes: `MeshMine`, without head and hands, and `MeshShell`, a closed head that only the shadow shows ([why](traps.md#your-own-head-is-in-the-way-or-your-shadow-has-none)).
- The gun stays where the hand holds it, for the shots leave there. The arms reach for it, and the chest hangs from the eye.
- `draw_own` lays the hands once more, where the body has them. So call `hand.hold_up` with `worn: true`, which leaves out its own: once a frame is enough.
- Who falls takes the rifle along. `draw_own` gives the pose, and its fifth joint is the head, for a camera that falls too.

## A ground of your own

Hills, or a truck that drives by, are no boxes in a list. `walk` takes any struct that is a `Ground`: it says whether something is in the way, how high the floor is, and where a body comes free. `out_of` does the last for one box that is tilted or moves:

```rivet,piece
struct Afoot: Ground {
    land: Valley
    truck: Truck

    fn floor(self, at: Vector3, round: number, most: number) -> number {
        self.land.height(at.X, at.Z)
    }

    fn blocked(self, at: Vector3, round: number, low: number, high: number) -> bool {
        out_of(self.truck.frame, self.truck.size, at, round, low, high) != Vector3.zero
    }

    fn freed(self, at: Vector3, velocity: Vector3, round: number, low: number, high: number) -> (Vector3, Vector3) {
        (at + out_of(self.truck.frame, self.truck.size, at, round, low, high), velocity)
    }
}
```

For the rifle it says one thing more, as a `Walls`: how much of a straight way is free.

## What is left to you

- **Another body.** `rivet.others` draws soldiers with a rifle. For anybody else, `limbs` is all that a bullet and the screen know of them, so a body of your own starts there.
- **The gun in the hands.** Here it is one grey part. A modelled one goes to the same place, `gun_at`.
- **Its weight.** With `weight: 1` in `Aiming` the gun hangs behind the hands and settles after them. For arms that give with it, pass `Hand.hold_up` the shoulders: `shoulders_at` says where they are.
- **The left hand.** `free_hand` says where it is while it is off the gun: on a wall its owner climbs over, or beside the chest in a run, for a `Gun` with `one_handed: 1`. `laid_on(free, ground, body)` lays it on the ground as it is there, for who gets up.
- **The head.** `camera.CFrame = eye * head_of(hold)` lets it tip over a wall and glance at the magazine. No bullet goes elsewhere by it.
- **Looking closely.** `Focus().view(numbers.sight, arms, hold, closely, dt)` is the camera's `FieldOfView`: wide over the gun, narrower on the sight, and `closer` times as near while a key is held.
- **A scope.** A press of `scope` in the rifle's hands folds it in behind the red dot. `Focus` then narrows the view by `scope`, and `Hand.look_through`, right after `hold_up`, draws the round picture.
- **Programs.** They fill the same `hands` that a player's keys do. For a hundred of them, `handle_plainly` is a cheaper `handle` without the sway that nobody looks through.
