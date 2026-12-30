# Sounds from a place

<!-- guide 150
job: a shot, a step or an engine a player can point at with eyes shut, and which of forty sounds play
luau: a `Sound` cloned into a part, `RollOffMode`, a pool and a delay by hand
-->

A shot from behind the barn, steps in the grass to your left, twelve guns at once. `rivet.sound` plays each from where it is, so that a player with headphones can point at it with eyes shut. A game says what was recorded and how much it says; one line plays it.

[Animations, sounds and images](assets.md) names the files. A click of a menu, or a sound nobody has to find, needs no more than that.

```rivet
use rivet.sound.{Recording, play}

asset struct Recorded {
    @id(9120972444)
    steps: Sound

    @id(9120811299)
    lid: Sound
}

client let STEP = Recording(
    file: Recorded.steps,
    takes: [(0.25, 0.51), (1.2, 1.46), (2.1, 2.38)],
    loud: 0.5,
    carries: 40,
    warns: 10,
)

client let LID = Recording(file: Recorded.lid)

client fn stepped(body: BasePart) {
    play(STEP, follow: || body.Position)
}

client fn opened(chest: Vector3) {
    play(LID, chest)
}
```

```luau,beside
local SHEET = "rbxassetid://9120972444"
local STEPS = { { 0.25, 0.51 }, { 1.2, 1.46 }, { 2.1, 2.38 } }
local METRE = 1 / 0.28
local last = 0

local function stepped(body: BasePart)
	local take = math.random(1, #STEPS)

	if take == last then
		take = take % #STEPS + 1
	end

	last = take

	local sound = Instance.new("Sound")
	sound.SoundId = SHEET
	sound.PlaybackRegionsEnabled = true
	sound.PlaybackRegion = NumberRange.new(STEPS[take][1], STEPS[take][2])
	sound.PlaybackSpeed = 0.95 + math.random() * 0.1
	sound.Volume = 0.5
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMaxDistance = 40 * METRE
	sound.Parent = body

	-- As late as sound takes to come. A wall, a room, and which of forty sounds matter are still to write.
	local camera = workspace.CurrentCamera :: Camera
	local late = (camera.CFrame.Position - body.Position).Magnitude / METRE / 340

	task.delay(late, function()
		sound:Play()
	end)

	task.delay(late + 1, function()
		sound:Destroy()
	end)
end
```

`play` on the player's machine, `client` code. With a place, a sound is heard from there; with `follow`, it goes with a body as that is drawn; with neither, it is in the player's own head: their own steps, their own bolt.

## What a recording says

| Field | What it is | Unless said |
|---|---|---|
| `file` | the `Sound` of an `asset struct` | |
| `takes` | from and to, in seconds of the file; one plays, never the same twice running | all of the file |
| `loud`, `speed`, `differs` | how loud, how fast (slower is deeper), and by how much each differs from the last | 1, 1, 0.05 |
| `near`, `carries` | metres: as loud as it gets within the first, gone at the second | 2.5, 60 |
| `falls` | decibels it loses each time the distance doubles | 3.6 |
| `says` | how much it matters: `.Little`, `.Some`, `.Much` or `.Danger` | `.Little` |
| `warns` | metres: nearer than this it says `.Much`, as a step behind you does | 0 |
| `hushes` | by how many decibels all else gives way to it for a moment, as to a shot: at most 10 | 0 |
| `hush_others` | as a `.Danger`: the others hush for it, and it is louder the more of them there are | `true` |
| `between_walls`, `in_room` | the recording that plays instead between walls under the sky, and in a room; at a door two of them play, each in part | |

A stud is 0.28 metres, as Roblox counts. A place is in studs, as everywhere in Roblox.

`play(STEP, at, loud: 0.5, speed: 1.2)` changes one sound. `load_sounds([STEP, LID])` loads the files before they are needed; one that isn't loaded is late the first time.

## A shot

A bullet is faster than sound. Whoever it passes hears its crack first, from the air beside them, and then the gun, from where it is. `play_shot` works out both:

```rivet
use rivet.sound.{Gunshot, play_shot}

asset struct Guns {
    @id(9117399569)
    sheet: Sound
}

client let RIFLE = Gunshot(
    near: Recording(file: Guns.sheet, takes: [(0.2, 0.5), (0.7, 1)], near: 12, carries: 900),
    mid: Recording(file: Guns.sheet, takes: [(1.2, 2.1)], near: 12, carries: 900),
    crack: Recording(file: Guns.sheet, takes: [(2.3, 2.4)]),
)

client remote fn shot(number: int, muzzle: Vector3, way: Vector3) {
    play_shot(RIFLE, muzzle, way, by: number)
}
```

`near` is the gun beside you, `mid` at some 50 metres, `far` at some 300, and `rings` what rings after it. Only `near` is needed; the others make a far gun sound far, which a quiet near one doesn't. `flies: 80` says how many metres the bullet went before something stopped it. `by` is whose gun it is, by any number of the game's own: the ring of its last shot fades under its next, so a burst stays clear.

`falls` is for each part of a shot too: with `falls: 5` on `near`, `mid` and `far` and `falls: 2` on `rings`, more of a far shot is its echo.

A bullet that passes within 4 metres of the player is `.Danger`: it always plays, the others hush for a moment, and the more of them there are, the louder it is. [Who gives way](#who-gives-way) says how far and how often.

At the ear the crack is by far the louder of the two: 20 decibels at its peak where the gun is 50 metres off, 31 where it is 100, as [measured beside a rifle's line of fire](https://eprints.soton.ac.uk/390601). A click of a few milliseconds is lost under the gun however high its peak, so record or build one with what the ground and walls give back of it, a tenth of a second and more. `play_shot` makes it quieter by how far off the bullet passes, to 6 decibels less at 5 metres and 13 at 15. With `near: 400, carries: 44` it also fades out before the 40 metres at which it ends.

That is right for what comes now and then. A growl before each enemy's blow comes every second in a crowd: give it `hush_others: false`. It still always plays, and nothing gives way to it.

## The player's own shot

It is the loudest thing they hear, and speakers can go no louder. So all else gives way to it: with `hushes: 10` a far step, the wind and the engine are 10 decibels quieter as it begins, and are back within a third of a second. The farther off a shot is, the less gives way to it.

What rings after a shot is the place's, not the gun's. A tail names the recording for each:

```rivet
asset struct Tails {
    @id(9117399570)
    sheet: Sound
}

client let YARD = Recording(file: Tails.sheet, takes: [(3, 4.4)], hushes: 1)
client let ROOM = Recording(file: Tails.sheet, takes: [(5, 6.2)], hushes: 1)

client let TAIL = Recording(
    file: Tails.sheet,
    takes: [(0, 2.3)],
    hushes: 1,
    between_walls: YARD,
    in_room: ROOM,
)

client fn fired() {
    play(TAIL)
}
```

Within 2 metres of an opening both ring, the room and what is before it, and each step changes their shares a little. No shot rings twice over: they are at most two, and together as strong as one. A single long wall in a field makes no yard.

A sound that `hushes`, even by 1, gives way to no other, so the shot doesn't take its own tail away.

## An engine

`keep` plays a sound that goes on until its `end`, round and round:

```rivet
use rivet.sound.{SteadySound, keep}

asset struct Tractor {
    @id(9118173739)
    engine: Sound
}

client let ENGINE = Recording(file: Tractor.engine, near: 4, carries: 250)

client fn started(hull: BasePart) -> SteadySound {
    keep(ENGINE, || hull.Position)
}

client fn turned(engine: SteadySound, revs: number) {
    engine.set(loud: 0.3 + revs / 5000, speed: revs / 1500)
}
```

Without a place, `keep(WIND)` is all round the player, in both ears as it was recorded: wind, rain, a far town.

## A motor

One recording played faster and slower sounds like a toy: a real motor changes its voice with its speed, and with the gas. `rivet.motor` fades a few recordings into each other, each held at its own turns a minute, on the gas (`pulls`) and off it (`coasts`):

```rivet
use rivet.motor.{Held, Motor, MotorSound, run_motor}

asset struct Truck {
    @id(9118173739)
    motor: Sound
}

client fn held(from: number, to: number, turns: number) -> Held {
    Held(recording: Recording(file: Truck.motor, takes: [(from, to)], near: 6, carries: 400), turns: turns)
}

client let MOTOR = Motor(
    pulls: [held(0.5, 4.5, 900), held(5, 9, 1400), held(9.5, 13.5, 2100)],
    coasts: [held(14, 18, 900), held(18.5, 22.5, 1700)],
)

client fn motor_started(hull: BasePart) -> MotorSound {
    run_motor(MOTOR, || hull.Position)
}

client fn motor_turned(motor: MotorSound, revs: number, gas: number) {
    motor.set(revs, gas, loud: 0.5 + revs / 6000)
}
```

`set` goes in each frame: how fast it turns, how hard it pulls from 0 to 1, and how loud all of it is. Between two gears the load is 0, and that is what makes a gear change heard. `misses` and `knocks`, a recording each, are for a motor that is hit: `motor.set(revs, gas, misses: 0.6)`.

Each recording has to be cut so that it goes round without a seam, and holds one speed from its start to its end. Neighbours lie less than twice apart.

## Shut in

In a tank with its hatches shut the country is far away and the engine is not. `shut_in(2)` says that two walls of stone are round the player's own head, and `aboard: true` marks what is in there with them:

```rivet
use rivet.sound.{shut_in}

client let BREECH = Recording(file: Recorded.lid, aboard: true)

client fn hatch_moved(open: number) {
    shut_in(2 * (1 - open))
}
```

## Words

`say_aloud` says words in one of Roblox's own voices, from a mouth. All else gives way until they are said:

```rivet
use rivet.sound.{say_aloud}

client let BRITON = 1

client fn orders(leader: Model, words: string) {
    say_aloud(words, voice: BRITON, place: || leader.PrimaryPart?.Position)
}
```

Without a `place` it is a voice in the player's own head, as over a radio. [Roblox's list](https://create.roblox.com/docs/audio/objects#list-of-artificial-voices) has the voices' numbers. Roblox makes the words on its servers, at most 300 characters at once and some six times a minute for each player on the server, and what comes too often is not said at all. So words that matter are on the screen too.

## A camera behind the player

The ears are at the camera. When that hangs three metres behind a player's back, whoever comes up behind them is heard ahead. `hear_from` puts the ears at their head:

```rivet
use rivet.sound.{hear_from}

client fn head() -> CFrame? {
    let there = Players.LocalPlayer?.Character?.FindFirstChild("Head") as? BasePart ?? return nil
    let camera = workspace.CurrentCamera ?? return nil
    camera.CFrame.Rotation + there.Position
}

client {
    hear_from(head)
}
```

## A sound that breaks off

`stop` ends what plays of one recording for one `by`: a growl, when its owner is struck.

```rivet
use rivet.sound.{stop}

client let GROWL = Recording(file: Recorded.lid, says: .Danger)

client fn growled(wolf: int, body: BasePart) {
    play(GROWL, follow: || body.Position, by: wolf)
}

client fn struck(wolf: int) {
    stop(GROWL, wolf)
}
```

## What Rivet does with it

- **As late as it is far.** Sound goes 340 metres a second: a gun at 200 metres is heard 0.6 seconds after its flash.
- **From its first moment.** Roblox leaves out the first 24 milliseconds of a sound, and more the longer a frame takes, 67 at 15 frames a second: the blow of a shot, or most of a click. So `rivet.sound` lets up to 95 milliseconds before the take go first. Leave a tenth of a second of silence before each take in its file, the first one too.
- **Two ears on a head.** Roblox's own sound leaves the far ear silent from 45 degrees on, and sounds the same ahead and behind. `rivet.sound` puts seven speakers round a measured head, so each ear gets a sound as late and as dull as a real one. Recorded on real Roblox, a computed listener with a person's limits pointed within 15 degrees at 35 of 40 shots and 15 of 20 people walking; with Roblox's own sound, at 8 and 1.
- **Walls.** What is behind one is duller, and stays where it is. A wall is an anchored part that collides and is larger than a person; a hedge of `LeafyGrass` is none. Sound bends round an edge, so whoever steps behind a corner gets duller little by little. For that, give their sounds the same `by`.
- **Rooms.** A closed room rings, by its size, and through a door the ring changes little by little. What one can walk through is neither its wall nor its roof. While a sound of `.Danger` begins, the room rings little, so that the ear finds where it comes from.
- **What matters plays.** At most 24 sounds from a place play at once, and 16 in the player's own head. A new one takes the place of the one that says least, which fades in a quarter of a second: an echo that stops at once is heard to stop. `says` counts first, and then how loud it is.

`sounds_carry(0.3)` lets every sound go only so much of its way, as in heavy rain: [the sky](sky.md) says how much.

`sound_out` is the fader all of it comes out of. A volume of one kind is `set_loud(.Voice, 0.5)`: a recording is an `.Effect` until its `kind` is `.Voice` or `.Music`. [Settings](settings.md) gives both to the player. Music that follows the game is [a guide of its own](music.md).

## Who gives way

One sound may turn others down only so far, or in a fight nothing else is heard:

| | |
|---|---|
| who turns others down | a `.Danger`, such as a bullet that passes the player, and what `hushes` |
| how far | a `.Danger` by 8 decibels; no sound by more than 10, which is half as loud to an ear; two at once don't add up |
| who gives way | what says `.Little` gives way in full, `.Some` by 0.6 of it, `.Much` not at all, nor does what `hushes` itself |
| how long | from the moment it is heard, a tenth of a second, and two thirds of the way back 0.12 seconds later |
| how often | for a `.Danger`, every half second at most: the next bullet plays as loud as ever, and turns nothing down |
| how loud | a `.Danger` is up to 2.8 times itself among many sounds, but never over 0.9: past 1 the limiter at the end would turn everything down for it |

Before, a `.Danger` turned the rest down to a quarter for 0.2 seconds, each time, and it took a second to come back. In 17 seconds under fire, 23 of 100 sounds then began at under half their loudness, now 3 of 100. While the player shot too, it was 56 of 100, now 15. That was counted by these rules from what a player's game had asked for. What it cost: a computed listener told left from right for 90 of 100 shots at the player, where it was 97.

What other games do: [Battlefield](https://www.ea.com/frostbite/news/how-hdr-audio-makes-battlefield-bad-company-go-boom) lets the loudest sound decide which quiet ones play at all. [Wwise](https://www.gamedeveloper.com/audio/hdr-audio-in-wwise-best-practices-so-far-) lets only the first 3 to 6 decibels of a loud sound turn others down, never its tail, so that nothing pumps. [Overwatch](https://pcgamer.com/how-overwatch-uses-sound-to-pinpoint-threats-you-cant-see) sorts by who threatens you, and dims the rest. None of them says by how many decibels: these numbers were tried here.

## In a test

`heard` holds the last hundred sounds this player was given: the recording, from where, how `late`, how `loud`, through how much `walls`, what it `says`, whether it `played` or was left out, whether it was `hushed`, and whether the game `stopped` it.

On the stand-in server, a sound from a place casts a ray for what stands between, as on Roblox. The ray can't say where a loose part (`Anchored: false`) that collides is, so while one is in the world, that player's side stops at the first such sound and the test says `part`. Give what is carried, falls away or is welded on `CanCollide: false`, and the sound passes it. Or ask what was heard before the part comes loose.

`heard_now()` gives those that go on at this moment, as `keep` began them or a motor plays them: the recording, how `loud` it reaches the ears, 0 for silent, and at which `speed`.
