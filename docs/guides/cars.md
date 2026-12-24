# A car on a hilly field

<!-- guide 70
job: springs, tyres, gears and tracks, over parts, meshes and terrain: at once for its driver, and the server decides
luau: springs, hinges and a VehicleSeat tuned by hand, and the car given to the player's machine
-->

It has springs, tyres and a motor, climbs a hill, jumps off a ramp, and pushes a crate by its weight. Its driver feels each key at once, and the server decides. In Luau you either tune Roblox's own springs and hinges, and give the car to the player's machine, or write all of this twice.

`rivet.car` has the car ready. This guide puts it on a field, from an empty folder, in about 15 minutes. It assumes [Acting at once](at-once.md): a thing, its `near` and `hands`, and the two sides.

| Part | What it is |
|---|---|
| `Chassis` | what you write of a car: its weight, wheels, springs and motor |
| `CarMotion` | how it goes now. It is the `near` of your thing |
| `Pedals` | what its driver does: `gas`, `steer`, `brake` |
| `Land` | the world it drives on: parts, wedges, meshes and terrain, in the folders you name |
| `drive` | one step of it, the same on both sides |

## The field

It is any folder with parts in it. Here a script makes one. In your game you build it in Studio and give the folder the tag `Ground`:

```rivet
-- field.rivet
-- The field: a floor of grass, hills of Roblox's own terrain, a ramp, a kerb and some crates. In a game of yours it is
-- what you build in Studio, in a folder.

pub let METRE = 1 / 0.28        -- studs

-- What cars drive on, run into and push. Any folder may be one: tag it in Studio.
pub tag struct Ground: Folder {}

let field = Folder(Name: "Field", Parent: workspace)

let put = |size: Vector3, at: CFrame, material: Enum.Material| {
    Part(Anchored: true, Size: size * METRE, CFrame: at.Rotation + at.Position * METRE, Material: material, Color: Color3.fromRGB(106, 127, 63), Parent: field)
}

let _ = put(Vector3(500, 2, 500), CFrame(0, -1, 0), .Grass)
let _ = put(Vector3(6, 0.5, 12), CFrame(8, 0.9, -30) * CFrame.Angles(math.rad(10), 0, 0), .Wood)
let _ = put(Vector3(20, 0.15, 4), CFrame(-20, 0.07, -20), .Concrete)

-- Now and then a crate falls from the sky. Roblox moves it, and a car pushes it by its weight.
every(10) {
    let crate = put(Vector3(1, 1, 1), CFrame(-6, 6, -25), .WoodPlanks)
    crate.CustomPhysicalProperties = PhysicalProperties(0.3, 0.5, 0.1)
    crate.Anchored = false

    after(60) {
        crate.Destroy()
    }
}

if let terrain = workspace.Terrain {
    let chance = Random.new(4)

    for _ in 1..40 {
        let wide = chance.NextNumber(20, 45)
        let there = CFrame.Angles(0, chance.NextNumber(0, 6.28), 0) * Vector3(0, 0, chance.NextNumber(60, 220))
        terrain.FillBall((there - Vector3(0, wide * 0.9, 0)) * METRE, wide * METRE, .Grass)
    }
}

let _ = Ground.add(field)
```

## The car

You write what you would read on a page about a real car. What you leave out is the usual:

```rivet
-- jeep.rivet
use rivet.car.{Axle, Chassis}

-- Kilograms, metres, newtons and watts, as any page on a real car gives them. Places are from the ground under the
-- car's middle: X right, Y up, and ahead is -Z.
pub let JEEP = Chassis(
    weight: 1100,
    hull_at: Vector3(0, 0.75, 0),
    hull: Vector3(1.6, 0.8, 3.4),
    middle: Vector3(0, 0.6, 0),
    axles: [Axle(at: Vector3(0.65, 0.35, -1.05), steers: true), Axle(at: Vector3(0.65, 0.35, 1.05))],
    round: 0.36,
    motor: .Straight(pull: 6000, power: 60000),
)
```

It weighs 1,100 kg, pulls with 6,000 newtons until that takes 60,000 watts, and tops out near 155 km/h. `Axle` is two wheels: you give the right one, and the left one is its mirror.

## The two sides

A car is a thing whose `near` is a `CarMotion` and whose hands are `Pedals`. Its step calls `drive`:

```rivet
-- cars.rivet
use rivet.act.{Nothing, Rules, Step, Thing, host, screen_of}
use rivet.car.{CarMotion, Land, Pedals, drive, seen_as}
use field.{Ground, METRE}
use jeep.{JEEP}

pub type Car = Thing[CarMotion, Nothing, Nothing, Pedals]
type Now = Step[CarMotion, Nothing, Nothing, Pedals, Nothing]

fn step(car: Car, at: Now, land: Land) {
    let others = at.things()
        .filter(|other| other.id != car.id and ((at.place(other) ?? CFrame()).Position - car.near.at.Position).Magnitude < 30)
        .map(|other| seen_as(JEEP, at.near(other), at.tick))

    drive(car.near, JEEP, car.hands, land, others, at.tick)
}

fn rules(land: Land) -> Rules[CarMotion, Nothing, Nothing, Pedals, Nothing] {
    Rules(
        near: CarMotion(),
        own: Nothing(),
        kept: Nothing(),
        hands: Pedals(),
        step: |car, at| step(car, at, land),
        place: |car| car.near.at,
        kind: |_| .Vehicle,
    )
}

client let seen = Land.of([])
pub client let screen = screen_of(rules(seen), Players.LocalPlayer!, |_| {})

client {
    on Ground.added |folder| {
        seen.add(folder)
    }
}

let ground = Land.of([])

on Ground.added |folder| {
    ground.add(folder)
}

pub let cars = host(rules(ground))

cars.run()
Players.CharacterAutoLoads = false
var spot = 0

on Players.entered |player, stay| {
    let car = cars.add(player)
    car.near.at = CFrame(spot * 4 * METRE, 1.5 * METRE, 0)
    spot += 1

    -- Roblox sends a player what is near this part.
    let near = Part(Anchored: true, CanCollide: false, Transparency: 1, Parent: workspace) until stay
    player.ReplicationFocus = near

    every(1) until stay {
        near.CFrame = car.near.at
    }

    on stay.ended {
        cars.remove(car)
    }
}
```

Two cars that meet share the blow by their weights. `at.tick` says which step it is, so both go by the same moment, whichever steps first.

`Land.of([])` knows Roblox's terrain. Each folder tagged `Ground` is added on both sides, on a player's machine once it has come. Players have no character here, so each gets a `ReplicationFocus`: Roblox sends them what is near their car.

`.Vehicle` draws the others where the server has them now. In a race where cars touch at speed, `.Together` puts them at the driver's own moment, for up to about 8 cars ([more](../../framework/act.md#drawing)).

## Drive it

```rivet
use rivet.car.{Chassis}
use cars.{Car, cars, screen}
use field.{METRE}
use jeep.{JEEP}

client input struct Keys {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    go: Vector2

    @keys(.Space, .ButtonA, touch: "Brake")
    brake: bool
}

-- What is drawn of a car: a body, a cabin, and a wheel for each of the chassis's.
struct Look {
    body: Part
    cabin: Part
    wheels: [Part]
}

client fn piece(size: Vector3, color: Color3) -> Part {
    Part(Size: size * METRE, Color: color, Anchored: true, CanCollide: false, Parent: workspace)
}

client fn look_of(car: Car, chassis: Chassis) -> Look {
    let paint = Color3.fromHSV(car.id * 0.31 % 1, 0.6, 0.8)
    let wheels: [Part] = []

    for _ in 1..chassis.axles.len() * 2 {
        let wheel = piece(Vector3(chassis.wide, chassis.round * 2, chassis.round * 2), Color3.fromRGB(30, 30, 32))
        wheel.Shape = .Cylinder
        wheels.push(wheel)
    }

    Look(body: piece(Vector3(1.5, 0.5, 3.4), paint), cabin: piece(Vector3(1.4, 0.55, 1.5), paint), wheels: wheels)
}

client let looks: [int: Look] = [:]

client fn draw(car: Car, look: Look) {
    let at = screen.place(car) ?? return
    look.body.CFrame = at * CFrame(0, 0.1 * METRE, 0)
    look.cabin.CFrame = at * CFrame(0, 0.6 * METRE, 0.3 * METRE)

    for (i, wheel) in look.wheels.enumerate() {
        if let there = car.near.wheel(JEEP, i) {
            wheel.CFrame = at * (there.Rotation + there.Position * METRE)
        }
    }
}

client {
    screen.follow(Keys)

    screen.read = |_| {
        screen.hands.gas = Keys.go.GetState().Y
        screen.hands.steer = Keys.go.GetState().X
    }

    screen.run()

    screen.drawn = |dt| {
        for car in screen.things() {
            if looks[car.id] == nil {
                looks[car.id] = look_of(car, JEEP)
            }

            draw(car, looks[car.id]!)
        }

        let at = screen.place(screen.own() ?? return) ?? return
        let camera = workspace.CurrentCamera ?? return
        let behind = at.Position - Vector3(at.LookVector.X, 0, at.LookVector.Z).Unit * (8 * METRE) + Vector3(0, 3 * METRE, 0)
        camera.CameraType = .Scriptable
        camera.CFrame = camera.CFrame.Lerp(CFrame.lookAt(behind, at.Position), math.min(dt * 8, 1))
    }
}
```

`car.near.wheel(JEEP, i)` says where wheel `i` is, in metres from the middle of the car's weight: how far its spring is in, how far it is turned, and how far round it is. It is `nil` once the wheel is gone.

Run `rivet play`. **W A S D** drives, **Space** brakes.

## Change one thing

All of these are lines in your own files. Nothing else changes:

| You want | You write |
|---|---|
| tyres that hold better | `grip: 1.3` in the chassis |
| softer springs | `sinks: 0.25, travel: 0.4`: how far they give under its own weight, and at most |
| an engine and gears | `motor: .Geared(Gearbox(...))`: [an engine to feel](#an-engine-to-feel) |
| a tank | `turning: .Tracks(fast: 35)`: one side goes faster than the other |
| front wheels that only steer | `Axle(at: ..., steers: true, drives: false)` |
| a wheel shot off | `car.near.lose_wheel(1)` on the server: 1 is the right front one, 2 the left |
| a flat tyre | `car.near.burst_tyre(1)`: it pulls to that side, and holds the car back |
| a gearbox stuck in its gear | `car.near.stuck = true` |
| a damaged engine | `car.near.pull = 0.5` |
| a dead driver | `car.near.steers = false`: nobody holds the wheel, and it rolls out |
| ice, or mud of your own | `Land.of(folders, |material| (0.1, 0.08, 0.01))`: how hard a tyre holds, how hard once it slides, and what it takes to roll |
| a jet, or wind | `drive(..., push: Vector3(0, 0, -4000))`, in newtons |

`runs_over(JEEP, car.near, place)` in the step says how fast the car comes at somebody who stands at `place`, or `nil`. A person doesn't slow a car, so what happens to them is yours to say.

## What stands loose

A part that isn't anchored is Roblox's to move. The car pushes it on the server, by both their weights: at 50 km/h into a crate of 500 kg, this jeep goes on at 18.

The driver's screen shows the crate where it was a moment ago, so at 100 ms it flies off about 0.2 s after the bump. The car itself is right at once, and is put right afterwards by 26 cm at most.

## What it won't do

These need Roblox's own physics, or a step of your own:

- A car whose body bends, or breaks into pieces.
- A trailer, a crane, a chain: two bodies held together.
- Things that ride on the car: a crate on its bed. Draw it as part of the car instead.
- A person who stands on a moving car. Seat them: `.Rider(car.id)`.
- A wheel that spins faster than the ground under it: it slides when it is asked too much, but the engine doesn't race.
- A floor that moves under a parked car. Say `car.near.still = 0` to wake it.

## Test it

```rivet
client remote fn press(gas: number, steer: number) {
    screen.read = |_| {
        screen.hands.gas = gas
        screen.hands.steer = steer
    }
}

test("Ana drives off, and over the kerb") {
    let ana = await join("Ana")
    await task.wait(2)
    press(ana, 1, -0.3)
    await task.wait(4)
    let car = cars.of(ana)[1]
    expect(car.near.speed.Magnitude > 30)
}
```

```text
$ rivet test cars --ping 100 --loss 2
ok    Ana drives off, and over the kerb
1 test: 1 passed, 0 failed
```

## An engine to feel

`.Straight` pulls as an electric car does. A `Gearbox` has an engine of its own in front of it, and holding **W** drives it just as easily. A farm truck takes three lines, off any page about its engine:

```rivet
-- farm_truck.rivet
use rivet.car.{Axle, Chassis, Gearbox}
use rivet.engine.{Engine}

pub let FARM_TRUCK = Chassis(
    weight: 3500,
    hull_at: Vector3(0, 1.1, 0),
    hull: Vector3(2, 1.2, 5.5),
    middle: Vector3(0, 0.9, 0),
    axles: [Axle(at: Vector3(0.8, 0.45, -1.7), steers: true, drives: false), Axle(at: Vector3(0.8, 0.45, 1.5))],
    round: 0.45,

    -- Turns a minute, and the newton metres it pulls with: a few points of its curve, up to its fastest turns.
    motor: .Geared(Gearbox(
        engine: Engine(curve: [(600, 254), (1200, 290), (2000, 276), (2750, 236)]),
        gears: [40, 22, 12, 7],
    )),
)
```

`gears` are the turns of the engine for one of the wheels. That is all it needs to idle, to rise through its turns, to sit back when it pulls and nod at each change, and to hold the car back in a low gear.

Every further line gives it more to live with. What you leave out, it doesn't have:

```rivet
-- engines.rivet
use rivet.car.{Gearbox}
use rivet.engine.{Engine, LivesOn, Turbo}

-- An old armoured car's: it needs water, oil and fuel, and a fluid coupling starts it off without a jerk.
pub let OLD = Gearbox(
    engine: Engine(
        curve: [(800, 214), (1200, 237), (1600, 245), (2600, 231), (3600, 188)],
        lives_on: LivesOn(water: 20, oil: 9, fuel: 110),
    ),
    gears: [70, 39, 22, 13, 8],
    joined: .Fluid(stalls: 1400),
)

-- A small, light one, whose turbo comes late.
pub let QUICK = Gearbox(
    engine: Engine(
        curve: [(1000, 200), (1500, 350), (4600, 350), (6200, 260)],
        idle: 750,
        heft: 0.16,
        cylinders: 4,
        turbo: Turbo(),
    ),
    gears: [12.2, 6.8, 4.8, 3.5, 2.9, 2.4],
    changes: 0.2,
)
```

| You write | What the driver feels |
|---|---|
| `heft: 2.5` | a heavy engine: it gains turns late, and keeps them |
| `idle`, `drags`, `answers` | how fast it turns by itself, how hard it holds the car back, how late it follows the pedal |
| `turbo: Turbo()` | nearly half of its pull comes only once the turbo spins |
| `joined: .Clutch`, `.Fluid(...)`, `.Converter(...)` | a plate, oil that always slips a little, or the automatic of a large truck |
| `lives_on: LivesOn(...)` | long in first uphill it gets hot, wind cools it, and without its water or oil it seizes after some minutes |

**By hand.** `Pedals.gear` is the driver's hand on the lever: `nil` lets the gearbox change by itself, 1 and up are the gears, 0 is none and -1 backwards. Too high a gear at a stand stalls the engine, and the pedal starts it again.

**What damages it.** On the server, in litres a minute and in cylinders:

```rivet
-- hurt.rivet
use rivet.car.{CarMotion}

pub fn hole_the_radiator(near: CarMotion) {
    near.engine.water_leak = 20
}

pub fn lose_a_cylinder(near: CarMotion) {
    near.engine.lost += 1
}
```

`oil_leak` and `fuel_leak` are the same for the others. `water`, `oil` and `fuel` are shares, 1 when full, `heat` is in degrees, and `state` is `.Runs`, `.Stopped`, `.Starts` or `.Seized`.

**What the driver sees.** `rivet.dials` has round dials with a needle, and a lamp. What they show is on every screen, so it is a `var` that follows the car:

```rivet
-- dashboard.rivet
use rivet.car.{Chassis, engine_in}
use rivet.dials.{dial, lamp}
use cars.{screen}

client var speed = 0.0
client var turns = 0.0
client var heat = 0.0
client var warns = false

-- Call it once a frame, from `screen.drawn`.
pub client fn read_dials(chassis: Chassis) {
    let near = (screen.own() ?? return).near
    let engine = engine_in(chassis) ?? return
    speed = near.speed.Magnitude * 0.28 * 3.6
    turns = near.revs
    heat = near.engine.heat
    warns = near.engine.warns(engine)
}

client fn dashboard() -> ScreenGui {
    ScreenGui(Name: "Dashboard") {
        Frame(AnchorPoint: Vector2(0.5, 1), Position: UDim2(0.5, 0, 1, -20), AutomaticSize: .XY, BackgroundTransparency: 1) {
            UIListLayout(FillDirection: .Horizontal, Padding: UDim(0, 10), VerticalAlignment: .Bottom, SortOrder: .LayoutOrder)

            dial("km/h", speed, 0, 100, says: "{math.round(speed)}")
            dial("turns", turns, 0, 4000, red_over: 3600)
            dial("water", heat, 40, 140, red_over: 105)
            lamp(warns)
        }
    }
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return
    dashboard().Parent = gui
}
```

`shakes(chassis, car.near, time)` is how the engine rocks the body at this moment, more at idle and without a cylinder: draw the body at `at * shakes(...)`.

**What one hears.** Every screen has the same numbers of every car, so the sound can go by them: `revs`, `engine.load` from 0 to 1, `gear` and `change`, `engine.misses(engine)` and `engine.knocks(engine, revs)`.

## Four wheels of your own

A racing game steps its own tyres, so that a wheel can spin or lock. `rivet.driveline` takes it from the engine to four such wheels, through a gearbox and up to three differentials:

```rivet
-- racer.rivet
use rivet.driveline.{Driveline, DrivelineNow, Locks, Shafts}
use rivet.engine.{Engine}

-- Made up: with little air against it, a tonne of it does 0 to 300 in 5 s, and 700 km/h.
pub let RACER = Driveline(
    engine: Engine(
        curve: [(3000, 700), (6000, 1300), (9000, 2050), (11500, 2230), (12000, 2050)],
        idle: 2500,
        heft: 0.12,
        answers: 0.04,
        drags: 0.15,
    ),
    gears: [5, 4.1, 3.4, 2.85, 2.45, 2.17],
    changes: 0.05,
    front: 0.4,
    middle: Locks(always: 50, gas: 0.3, coast: 0.2),
    rear_axle: Locks(always: 50, gas: 0.4, coast: 0.3),
)

let shafts = Shafts()

-- One step: how hard each wheel is turned, front right first, in newton metres.
pub fn turned(now: DrivelineNow, gas: number, gear: int?, spins: [number]) -> [number] {
    RACER.step(now, gas, gear, spins, heavy: 1.5, dt: 1 / 60, shafts: shafts)
    shafts.turned
}
```

You give it how fast each wheel turns, in radians a second, and how hard one is to turn, in kg m². `shafts.heavier` is what the engine's own weight adds to that while its clutch is closed: add it to the wheel's in the same step, and the two never swing.

`changes: 0.05` changes gear in 50 ms, with the gas lifted going up and blipped going down. `front` is the share of the front wheels, and `Locks` is how hard a differential holds its two sides together: always, with the pedal down, and off the gas. With a gear of its own in `gear` the driver changes, and with `nil` the gearbox does. Past the last turns of the curve the limiter stutters: `now.cut` is over 0 while it does, and `now.load` is for the sound.

`DrivelineNow` is all that lasts from one step to the next, in plain numbers, so a copy goes on just as the car does.
