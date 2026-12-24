# Large game: Tailwind

The vehicle simulation of plan.md's step 22, flight first. Its study and feature list, written before
any Rivet, are [research/large-games/vehicle-simulation.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/large-games/vehicle-simulation.md).

Three islands in a warm sea, each with an airport: Gull Bay (GUL, 2,400 m of runway), Pine Ridge
(PNR, 1,900 m, up a hill) and Coral Key (CRK, 1,400 m). Open the menu (M), pick an aircraft and
an airport, and you sit in it on the apron. Three aircraft fly by their own numbers: a trainer you
own from the start, an airliner (2,500) and a jet (6,000). Fly jobs between the airports for pay,
graded by how you land: the sink rate, how near the centre line, where on the runway, and the
bounces. Fly the ring course round Gull Bay against the clock. The wind turns and gusts every four
minutes, and the runway in use turns with it. Crash, and the repairs come out of your money.
Money, hours, landings, the best grade, jobs, the aircraft you own and your best lap are saved.

About 3,400 lines of Rivet, in seventeen files:

| File | What it holds |
|---|---|
| [units.rivet](units.rivet) | Knots, feet and feet a minute as types of their own, studs and metres, the air's density by height |
| [airframes.rivet](airframes.rivet) | The three aircraft: mass, wing, lift and drag, engines, control power, gear, limits |
| [flight.rivet](flight.rivet) | The flight model: lift, drag, ground effect, thrust and fuel, moments, wheels on springs, at 240 steps a second |
| [envelope.rivet](envelope.rivet) | Each aircraft flown off Roblox against its numbers (take-off run, climb, stall, top speed, roll rate, landing, wrecks), fifteen tests and a bench |
| [airports.rivet](airports.rivet) | The airports, their runways and spots, the runway in use |
| [weather.rivet](weather.rivet) | The wind and its gusts, synced to every client, and the time of day |
| [look.rivet](look.rivet) | Colours |
| [map.rivet](map.rivet) | The sea, the islands, the runways with their marks and lights, aprons, towers, hangars |
| [craft.rivet](craft.rivet) | The `Craft` tag and the aircraft's parts, and the wreck |
| [watch.rivet](watch.rivet) | What the server checks on every aircraft, the phases of a flight, landings judged and graded |
| [jobs.rivet](jobs.rivet) | Jobs offered at each airport, and what they pay |
| [pilot.rivet](pilot.rivet) | The saved `Logbook`, and the `Pilot` each player is while here |
| [flights.rivet](flights.rivet) | The remotes (fly, park, crashed, jobs, buy), the server's watch, and five tests on Roblox |
| [rings.rivet](rings.rivet) | The ring course and its lap times |
| [cockpit.rivet](cockpit.rivet) | The controls, the flight model on the pilot's client, the cameras |
| [screen.rivet](screen.rivet) | The instruments, the menu, the job and landing panels |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/tailwind            # 36 off Roblox; the six that seat a pilot run on Roblox
cargo run -- test ../examples/tailwind --roblox   # and those six on real Roblox: a flight, a purchase, a crash, a cheat, a paid job, every aircraft parked
cargo run -- bench ../examples/tailwind           # a tenth of a second of the trainer's flight
cargo run -- place ../examples/tailwind           # build/place.rbxl: open it in Studio and press Play
```

Keys: W and S pitch, A and D roll, Q and E the rudder, R and F the throttle, comma and full
stop the trim, V flaps, G gear, B brakes, P the parking brake, C the camera, M the menu. A gamepad's
sticks and triggers do the same. Saving needs a published place with Studio access to API services
on.

## How it flies

The pilot's client owns its aircraft and steps the flight model 240 times a second, in fixed steps,
each frame. The server never runs the model. It samples every aircraft each frame and checks it
against what that aircraft can do: a part that moves further or faster than the aircraft could, by
more than a small allowance, puts the aircraft back where it was last seen. The server follows each
flight through its phases, judges each landing from what it saw, and pays. Roblox's own aerodynamics
and Server Authority were left out, and why is in the study (difficulties 4 and 5).

## Measured

On this container, 2026-12-15, with the release compiler, for 3,418 lines:

| What | Time |
|---|---|
| `rivet check` | 0.06 s |
| `rivet build` | 0.25 s |
| `rivet place` | 0.24 s |
| Editor: open to errors | 47 ms |
| Editor: errors after an edit | 35 ms (worst 58 ms) |
| Editor: completion | 25 ms (worst 38 ms) |
| Editor: hover, go to definition | under 1 ms |

The editor's times are `rivet lsp` on flights.rivet, ten edits each, median. A full server's step
and the bytes each player gets are stage 2's, with the replication the study plans.

## The pains it removes (plan.md)

46. **The server can't trust where a player is.** The pilot's client moves its aircraft, so the server
    checks each one against its own airframe's limits, and the check is a plain function, tested off
    Roblox:

```rivet
if observe(sortie.watch, frame, sample, wind) {
    put_back(player, pilot)
    continue
}
```

60. **State machines are written by hand.** A flight's phases say which phase each may move to, and
    inside a `match` arm a move the enum doesn't list is an error before the game runs:

```rivet
pub enum Phase {
    Parked -> Parked | Taxiing | Wrecked
    Taxiing(from: Vector3) -> Taxiing | Parked | Flying | Wrecked
    Flying(since: number, took_off: Vector3, sink: number) -> Flying | Landing | Wrecked
    Landing(down: Sample, sink: number, bounces: int) -> Landing | Taxiing | Flying | Wrecked
    Wrecked
}
```

```rivet
Flying(since, took_off, sink) => {
    if aloft {
        watch.phase = .Flying(since, took_off, sink: sinking)
    } else {
        watch.phase = .Landing(down: sample, sink: math.max(sink, sinking), bounces: 0)
    }
}
```

```luau
-- Luau: any phase goes, from any phase.
watch.phase = { kind = "Parked" }
```

66. **Units are bare numbers.** The model works in metres a second; a pilot reads knots, feet and feet
    a minute, and one can't pass for another:

```rivet
pub type Knots: number
pub type Feet: number
pub type FeetPerMinute: number

pub fn knots(mps: number) -> Knots {
    (mps * KNOTS_PER_MPS) as Knots
}
```

41. **Input fitted to each device by hand.** One struct binds keys and a gamepad's sticks and
    triggers, as numbers:

```rivet
pub client input struct Stick {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    stick: Vector2

    @keys((.F, .R), (.ButtonL2, .ButtonR2), touch: nil)
    power: number
}
```

    A phone has no stick yet: an input struct can't put a `Vector2` on the screen (`touch: nil`).

45. **What belongs to one life is reset by hand.** A `Sortie` is one aircraft's life, held by the
    `Pilot` each player is while here, and gone with the player:

```rivet
player struct Pilot {
    sortie: Sortie?
    job: Job?
    landing: Landing?
}
```

16. **Rate limits written again in every game.** Each remote says how often it may be called:

```rivet
@limit(per_second: 1)
pub server remote fn park(player: Player) {
```

28. **Testing means opening Studio.** Each aircraft is flown off Roblox against its numbers, and a
    whole flight from Gull Bay to Pine Ridge is flown on Roblox in a test.

4. **No enums with data.** A step of a flight says what happened, and `match` handles each:

```rivet
match follow(sortie.watch, sample) {
    Nothing => {}
    TookOff(from) => {
        let (at, far) = nearest(from)
        sortie.took_off_from = if far < 3000 { at } else { 0 }
    }
    Landed(down, sink, bounces) => landed(player, pilot, sortie, down, sink, bounces)
    Stopped(_) => {}
}
```

## What it found

- **71. A fixed-rate step is counted by hand.** The model keeps its own clock and divides it:

```rivet
flight.clock = math.min(flight.clock + dt, STEP * 24)

while flight.clock >= STEP {
    flight.clock -= STEP
    step(flight, controls, wind, ground)
}
```

- **72. Keys are all or nothing**, so each control is ramped by hand:

```rivet
controls.pitch = toward(controls.pitch, -stick.Y, dt * 3)
controls.roll = toward(controls.roll, stick.X, dt * 4)
```

- The server's watch reads `os.clock()`, not `time()`: in an Open Cloud Luau task `time()` did not
  move while a test flew, so every metre looked like a jump. All six tests with players pass on
  Roblox 0.751, among them a whole paid job from Gull Bay to Pine Ridge.
- A seat welded to a pilot pulls the aircraft to the pilot when the pilot's body is the heavier
  root, so the aircraft sank into the ground and the flight model called it a crash. The pilot is
  moved to the seat first, and the aircraft's root has the highest `RootPriority`.
- **A screen made by a helper doesn't follow what it is given.** `label("PWR {power_text(readout)}", ...)`
  set its text once: a property follows what it reads itself, not a value passed in. The owner
  saw every instrument stuck at 0. Each changing text now reads `readout` where it is shown:

```rivet
TextLabel(
    Text: status_text(),
    Position: UDim2(0, 0, 0, 0),
    Size: UDim2(1, 0, 1, 0),
    BackgroundTransparency: 1,
    TextColor3: INK,
    TextScaled: true,
    Font: .RobotoMono,
)
```

  Nothing warned. Under "Start now" in the state file for the compiler.
- An Instance kept in a tag's field did not work in tests: the stand-in server had no
  `InstanceHandle`, and a test player is a table. Both are fixed beside this game.
