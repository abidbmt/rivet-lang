# Music while you play

<!-- guide 152
job: music that gets fuller as the fight gets hot, changes on the beat, and leaves the steps to be heard
luau: four looped `Sound`s started together, `TweenService` on their volumes, and a clock by hand for the beat
-->

`rivet.music` plays one tune at a time for each player, as full as the game is tense. The game says how tense it is, from 0 to 1, and the music follows on the next bar.

```rivet
use rivet.music.{Layer, Tune, load_music, play_music, set_tense}

asset struct Songs {
    @id(1837879082)
    pads: Sound

    @id(1837879083)
    with_drums: Sound

    @id(1837879084)
    whole: Sound

    @id(1837879085)
    fanfare: Sound
}

client let RACE = Tune(
    layers: [
        Layer(file: Songs.pads),
        Layer(file: Songs.with_drums, from: 0.4),
        Layer(file: Songs.whole, from: 0.7),
    ],
    bpm: 120,
    bars: 16,
    loud: 0.4,
    starts: 0.15,
)

client {
    load_music([RACE])
    play_music(RACE)
}

client fn drives(speed: number) {
    set_tense(speed / 200)
}
```

```luau,beside
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local BAR = 4 * 60 / 120
local LAYERS = {
	{ id = "rbxassetid://1837879082", from = 0 },
	{ id = "rbxassetid://1837879083", from = 0.4 },
	{ id = "rbxassetid://1837879084", from = 0.7 },
}

local tense = 0
local heard = 1
local sounds = {}

for i, layer in LAYERS do
	local sound = Instance.new("Sound")
	sound.SoundId = layer.id
	sound.Looped = true
	sound.Volume = if i == 1 then 0.4 else 0
	sound.Parent = SoundService
	sounds[i] = sound
end

-- One that hasn't loaded begins late, and is out of step from then on.
for _, sound in sounds do
	sound:Play()
end

local bar = 0

-- As exact as a frame. Giving way to steps, another speed and another tune on the beat are still to write.
RunService.PreRender:Connect(function()
	local now = math.floor(sounds[1].TimePosition / BAR)

	if now == bar then
		return
	end

	bar = now

	local wants = 1

	for i, layer in LAYERS do
		if tense >= layer.from then
			wants = i
		end
	end

	if wants ~= heard then
		TweenService:Create(sounds[heard], TweenInfo.new(0.1), { Volume = 0 }):Play()
		TweenService:Create(sounds[wants], TweenInfo.new(0.1), { Volume = 0.4 }):Play()
		heard = wants
	end
end)

local function drives(speed: number)
	tense = math.clamp(speed / 200, 0, 1)
end
```

All of it is `client` code, so every player hears their own.

## The files

A layer is a recording of the whole tune with more in it than the one before: the pads, the pads with the drums, all of it. One is heard at a time. All are equally long, `bars` bars at `bpm` beats a minute.

**Not one instrument a file.** Roblox starts two sounds up to 26 milliseconds apart even when it is told the same moment for both, so a bass and drums from two files stumble.

**Silence in front.** Roblox leaves out the first 24 to 50 milliseconds of every sound. Put 0.15 seconds of silence before the first beat, and say so: `starts: 0.15`. `rivet.music` begins that much earlier, and goes round without it.

**A little after the end.** Let the file go on for a quarter of a second with its beginning, so that going round never meets the end of the file.

## A tune

| Field | What it is | Unless said |
|---|---|---|
| `layers` | the recordings, each `from` how tense it is heard | |
| `bpm`, `beats`, `bars` | beats a minute, beats a bar, and after how many bars it goes round | `beats` 4 |
| `once` | it plays once and ends | no |
| `loud` | how loud | 1 |
| `starts` | seconds of silence in front of the first beat | 0 |
| `gives_way` | it gets quieter while something near has to be heard | yes |
| `swells` | seconds in which it comes in, for one that begins with no beat or after a quiet one | 0 |

## A moment

`play_music` with another tune ends the one that plays. It begins on the next bar, on the next beat with `comes: .OnBeat`, or at once with `comes: .AtOnce`:

```rivet
use rivet.music.{end_music}

client let WON = Tune(
    layers: [Layer(file: Songs.fanfare)],
    bpm: 120,
    bars: 4,
    once: true,
    starts: 0.15,
)

client fn won() {
    play_music(WON, comes: .OnBeat)
}

client fn first_shot() {
    end_music(fades: 1.5)
}
```

A tune that plays `once` and whose file comes more than a second and a half late isn't played at all: its moment is over.

## The last lap

The same tune at another speed goes on in the bar where it was. A semitone up is 1.0595 times as fast, and that is how a last lap sounds:

```rivet
client fn last_lap() {
    play_music(RACE, speed: 1.0595)
}
```

## It gives way

What says `.Much` or `.Danger`, as a step near the player does with [`warns`](sounds.md), or a voice from `say_aloud`, makes the music 12 decibels quieter. It goes in three seconds, stays away until nothing has been near for ten, and takes 16 more to come back, so ten steps turn it down once. A tune that begins beside somebody begins quiet. A game does nothing for it.

**Music that goes and comes with each step is worse than none.** Our farm had it back within two seconds, and its first player wrote "the music often goes quiet and suddenly loud". Two things to look at:

- A moment in which the player has nothing to listen for, as after their own death, says `gives_way: false`.
- So does one in which somebody is near all the time, such as the last seconds of a round, and then its `loud` is as low as a step needs it.

A tune that follows a quiet one is not much louder than it: `swells: 2` lets it come in over two seconds.

Even so, music hides steps, so think first about where to have none. [The farm](../../examples/farm/music.rivet) has music before the first shot, after a fight, at a death and at the end, and none while they shoot. [The race](../../examples/racer/music.rivet) has it all the time.

## What it costs

One `AudioPlayer` a layer, all through one `AudioFader`, and twice as many for the moment in which one tune takes another's place. The volume of `.Music` is the player's own: `slide("Music", sets: |at| set_loud(.Music, at))` in [the settings](settings.md).

## Music a game may use

A song somebody else made needs a license that allows it in a game: CC0 asks for nothing, CC BY for the maker's name. Roblox's own licensed songs may be played by their id, and not downloaded. A line in `credits.toml` says who made a file and what lets the game use it, and a build stops at one without it: [images and sounds](assets.md).

## In a test

`music_now()` says what plays: its `tune`, its `speed`, and which `layer` is heard. It answers also where no sound comes, as in `rivet test`.
