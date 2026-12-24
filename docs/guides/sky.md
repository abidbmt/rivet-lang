# Hour, light and weather

Dusk falls while the truck drives out, fog lies on the field until nine, a storm covers your steps. Every screen shows the same sky at the same moment, and the rules ask the same sky who can see whom.

`rivet.sky` keeps it on the server as one value. `rivet.daylight` draws it.

```rivet
use rivet.daylight.{show_sky}
use rivet.sky.{FOG, GREY, STORM, sky}

sky.rises = 5
sky.sets = 20
sky.go(hour: 18.5, pace: 4)
sky.turn(FOG, over: 0)

client {
    show_sky(soaks: [workspace])
}
```

That is all of it: half past six in the evening, in fog, and four hours of the sky go by in each real one. The server sends one message when it changes something. Between two changes nothing is sent, and who joins late has the same sky as the others.

## 1. The hour

`sky.go(hour: 23)` jumps to an hour, and `sky.go(pace: 24)` makes a day last an hour. A pace of 0 stands still, which is how a sky begins, at noon.

| Field | What it is | Unless said |
|---|---|---|
| `rises`, `sets` | the hours of the sun | 6, 18 |
| `latitude` | how low the sun stays: at 23.5 it stands overhead at noon, at 52 as in the north of Europe | 45 |
| `moon` | 0 for none, 1 for a full one | 0.6 |

## 2. The weather

`CLEAR`, `GREY`, `MIST`, `FOG`, `RAIN` and `STORM` are there. `turn` goes to one from what the sky is like now, in so many seconds:

```rivet
after(600) {
    sky.turn(STORM, over: 300)
}
```

The clouds come first and the rain after them, and the ground dries slowly once it is over. A weather of your own is a value too:

```rivet
use rivet.sky.{Weather}

let SANDSTORM = Weather(cloud: 0.8, sees: 60, wind: Vector3(16, 0, 4))

fn sandstorm() {
    sky.turn(SANDSTORM, over: 45)
}
```

`cloud` goes from 0 to 1. `sees` is how many metres one sees in it by day. `rain` is millimetres an hour: 2 is light, 8 is much, 25 is a cloudburst. `wind` is metres a second, and which way it blows.

`sky.air()` is all of it at this moment: `hour`, `sun` in degrees above the horizon, `cloud`, `rain`, `wind` with its gusts, and `wet`, the ground, from 0 to 1.

## 3. Who sees whom

`shows(eye, at)` says on the server whether somebody can be made out at a place, in this fog and this light. In studs, as all places are.

```rivet
use rivet.sky.{contrast, shows}

fn guard_sees(guard: Vector3, thief: Vector3) -> bool {
    shows(guard, thief)
}

-- How sure a program is after one look: less, the less the air leaves of what it looks at.
fn notices(guard: Vector3, thief: Vector3) -> number {
    0.8 * contrast(guard, thief)
}
```

The picture fades by the same rule. Where `shows` says no, a thing has the colour of the fog on the screen, so nobody can tell it from the air behind it. That holds at the lowest graphics level too: turning the graphics down doesn't show anyone more.

It holds by night as well. Under stars one makes out a person at some 30 metres, under a full moon at 120, and the dark takes what is farther.

A cheat can take the fog off a screen. So tell a player only of whom they can see. With [`rivet.act`](at-once.md) that is one line of the rules, before [the hill is asked](seeing.md):

```rivet
use rivet.act.{Nothing, Thing}
use rivet.skyline.{Skyline}

struct Scout {
    at: Vector3 = Vector3.zero
}

let hills = Skyline.of(Vector3(-2000, 0, -2000), Vector3(2000, 0, 2000), |x, z| math.noise(x / 700, z / 700, 3) * 90)

-- This is the `sees` of the game's `Rules`.
fn sees(player: Player, from: Vector3, other: Thing[Scout, Nothing, Nothing, Nothing]) -> bool {
    shows(from, other.near.at) and hills.knows(player.UserId, from + Vector3(0, 5, 0), other.id, other.near.at)
}
```

Whoever isn't told of somebody doesn't hear them through `rivet.act` either. A shot from the fog has to be told on purpose, with a remote of its own.

## 4. Who hears whom

Rain and wind cover sounds. `carries` says how far one goes now that goes so far in still air:

```rivet
use rivet.sky.{carries}

fn guard_hears(guard: Vector3, step: Vector3) -> bool {
    (step - guard).Magnitude < carries(140)
}
```

For what players hear, tell [`rivet.sound`](sounds.md) the same, and a step in a storm is gone after a third of its way:

```rivet
use rivet.sound.{sounds_carry}

client {
    every(0.5) {
        sounds_carry(sky.air().hush())
    }
}
```

## 5. A shot in the dark

What fog and dark hide, a player's machine is best not told at all: someone who turns the fog off then finds nothing behind it. In a game on [`rivet.act`](../../framework/act.md) that is the `sees` of its rules, which [Who sees whom](seeing.md) shows in full, with one more thing asked in it: `shows(from, man.near.body.at)`.

A shot is still heard and its flash seen from far off, so the game sends those by a remote of its own, and `flash_far(from)` of `rivet.daylight` draws the flash where the fog on the screen would swallow it. [The first evening](../../examples/evening/README.md) does both.

## 6. A flare

```rivet
fn attack_begins(over: Vector3) {
    sky.flare(over + Vector3(0, 250, 0))
}
```

It sinks under its parachute for 40 seconds and goes with the wind. For whoever stands within 250 metres of it, it is no longer dark: the picture shows them more, and `shows` says so. `lasts` and `reach` change that.

## 7. What it looks like

The light the place was made with is how it looks at noon under a clear sky. From there `show_sky` works out the sun, the shadows, the air, the clouds, the wind in the grass, the rain and the wet ground. The place's `Sky` and `Atmosphere` go: a painted sky has one hour, and an atmosphere turns black at night. Fog takes their place, in the colour of the hour.

- **Rain stops at a roof.** It falls as far as the first thing below it, so none falls indoors. `ignores` names what it falls through.
- **Ground gets wet** and darker when it lies under the open sky. `soaks` names where to look: the map, not the players.
- **A weak machine shows fewer drops.** Its player sees neither farther nor less far through fog and dark than the others.

## 8. In a test

A test sets the hour and the weather and asks:

```rivet
test("nobody is seen across the field in the morning fog") {
    sky.go(hour: 7)
    sky.turn(FOG, over: 0)
    await task.wait(0.2)

    expect(guard_sees(Vector3(0, 5, 0), Vector3(150, 5, 0)))
    expect(not guard_sees(Vector3(0, 5, 0), Vector3(500, 5, 0)))
}
```

`shows`, `contrast` and `carries` are worked out ten times a second, so a test waits a moment after a change.

## What it doesn't do

- **Lamps.** A person beside a lamp at night is seen no farther than one in the dark. Only a flare lifts the dark.
- **Fog in one valley.** The air is the same everywhere.
- **The sound of rain.** Play one of your own with [`keep`](sounds.md), as loud as `sky.air().rain` says.
