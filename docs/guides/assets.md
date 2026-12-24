# Animations, sounds and images

<!-- guide 140
job: named once by id, played by name
luau: `"rbxassetid://..."` strings, LoadAnimation by hand
-->

In Luau, an animation or a sound is a number in a string, `"rbxassetid://522635514"`, copied wherever it is used, then loaded onto each character's Animator by hand. In Rivet, an `asset struct` names each once, by its id, and the game plays it by name.

```rivet
asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation

    @id(9120972444, volume: 0.6, range: 60)
    swish: Sound

    @id("rbxasset://sounds/swordslash.wav")
    slash: Sound
}
```

```luau,beside
-- ReplicatedStorage/Assets.luau
local Axe = {}

local chop = Instance.new("Animation")
chop.AnimationId = "rbxassetid://522635514"
Axe.chop = chop

local swish = Instance.new("Sound")
swish.Name = "swish"
swish.SoundId = "rbxassetid://9120972444"
swish.Volume = 0.6
swish.RollOffMaxDistance = 60
Axe.swish = swish

local slash = Instance.new("Sound")
slash.Name = "slash"
slash.SoundId = "rbxasset://sounds/swordslash.wav"
Axe.slash = slash
```

An id is a number, or a `"rbxasset://..."` path for one of Roblox's own files. Options go after it:

| Asset | Options |
|---|---|
| `Animation` | `priority:` (`.Core`, `.Idle`, `.Movement`, `.Action` to `.Action4`), `looped:` |
| `Sound` | `volume:` (0 to 10), `looped:`, `speed:` (0.01 to 20), `range:` (how far away it is heard, in studs) |

A field without `@id`, an id written `"rbxassetid://..."`, or an option out of range is a compile error.

## Sounds and images from the game's files

A sound or an image the game has as a file is named by `@file`, its path in the game's folder, and `rivet assets` uploads it. An `Image` is the image's id, for a `Decal`'s `Texture` or an `ImageLabel`'s `Image`:

```rivet,warns
asset struct Bell {
    @file("sounds/chime.wav", volume: 0.8)
    chime: Sound

    @file("images/coin.png")
    coin: Image
}

let sign = Decal(Texture: Bell.coin, Parent: workspace)
Bell.of(sign).chime.Play()
```

```text
main.rivet:2:5: warning: `sounds/chime.wav` isn't on Roblox yet, so `chime` plays nothing
  2 |     @file("sounds/chime.wav", volume: 0.8)
    |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   help: `rivet assets <game> <place id>` uploads it and writes its id in assets.lock; `rivet publish` does too
main.rivet:5:5: warning: `images/coin.png` isn't on Roblox yet, so `coin` shows nothing
  5 |     @file("images/coin.png")
    |     ^^^^^^^^^^^^^^^^^^^^^^^^
   help: `rivet assets <game> <place id>` uploads it and writes its id in assets.lock; `rivet publish` does too
```

`rivet assets my-game <place id>` uploads each file that isn't on Roblox yet, or changed since, as the owner of the place's game, and keeps its id in `assets.lock`, beside `rivet.toml`. The next build writes the ids in, and the warnings go. `rivet publish` uploads first, by itself. Keep `assets.lock` in version control, so nobody uploads the same file twice.

```text
$ rivet assets my-game 126266032320624
uploaded sounds/chime.wav: 75946704103621
uploaded images/coin.png: 86471768414552
```

Until then, `rivet dev` and `rivet play` show each file in Studio anyway: they copy it into Studio's content folder and their build, which goes only to Studio, plays or shows it from there, `rbxasset://rivet/my-game/images/coin.png`. The warning stays, since the file is still not on Roblox. A place built to publish, with `rivet place` or `rivet publish`, never holds such a path; it works only on the computer that made it.

```text
in Studio before it is uploaded: rbxasset://rivet/my-game/sounds/chime.wav
in Studio before it is uploaded: rbxasset://rivet/my-game/images/coin.png
built my-game in 41 ms: main changed
```

A sound is a `.mp3`, `.ogg`, `.wav` or `.flac` file, up to 7 minutes; an image a `.png`, `.jpg`, `.bmp` or `.tga`. Roblox reviews a new sound before it plays, which takes a few minutes. An animation is made in Studio's Animation Editor, so it keeps `@id`. A mesh is imported with Studio's 3D Importer and kept in [`place/`](../reference/project.md#place).

## Each id, checked on Roblox

An id can be gone from Roblox, or be another kind than its field: an animation's id given to a sound plays nothing, and so does a decal's id given to an image, since a decal holds its image under another id. `rivet test --roblox` asks Roblox about every id the game's asset structs name, `@id`s and the ids in `assets.lock`, on the tests' server, and adds one line to the report:

```text
FAIL  4 asset ids, each one Roblox has, of its field's kind, on Roblox
      `Look.coin` is asset 29202694692, which Roblox doesn't have
      `Axe.swish` is asset 522635514, an Animation, but `swish` is a Sound
```

An id written by hand where an image shows, `ImageLabel(Image: "rbxassetid://...")` or `decal.Texture = "rbxassetid://..."`, warns, as a written `SoundId` or `AnimationId` does: name it in an asset struct and show it by name.

An id is its number. Written as the string Luau takes, it is an error whose help gives the number:

```rivet,fails
asset struct Forest {
    @id("rbxassetid://9120811299", volume: 0.9)
    fall: Sound
}
```

```text
main.rivet:2:9: error[asset]: an asset id is written as its number
  2 |     @id("rbxassetid://9120811299", volume: 0.9)
    |         ^^^^^^^^^^^^^^^^^^^^^^^^^
   help: `@id(9120811299)`
```

## Playing them

`Axe.of(body).chop` is the animation loaded on a character or rig, an `AnimationTrack`: loaded the first time it is read, and the same track after. It finds the rig's `Animator`, and on the server makes one if there is none.

A sound is put inside an Instance, once, so it plays from there and goes when it goes: `Axe.of(tree).swish` is a `Sound` in `tree`.

A sound played again while it still plays is heard twice. A swish every 0.3 seconds, each 0.65 seconds long, leaves two playing: the second is a copy of the swish as it is now, with any speed the game set, put beside it and gone when it ends. `Axe.of(body).swish` is still the first. `Stop()` stops it and ends its copies. A looped sound starts over, as on Roblox, since two loops would never end.

```rivet
fn swing(body: Character) {
    Axe.of(body).chop.Play()
    Axe.of(body).swish.Play()
}

client {
    Axe.of(SoundService).slash.Play()
}
```

```luau,beside
local SoundService = game:GetService("SoundService")

local tracks: { [Model]: { [Animation]: AnimationTrack } } = setmetatable({}, { __mode = "k" }) :: any

local function trackOf(body: Model, animation: Animation, priority: Enum.AnimationPriority): AnimationTrack?
	local humanoid = body:FindFirstChildOfClass("Humanoid")

	if humanoid == nil then
		return nil
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")

	if animator == nil then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local loaded = tracks[body] or {}
	tracks[body] = loaded

	if loaded[animation] == nil then -- once a body: each load is a new track
		local track = (animator :: Animator):LoadAnimation(animation)
		track.Priority = priority
		loaded[animation] = track
	end

	return loaded[animation]
end

local function soundIn(x: Instance, sound: Sound): Sound
	local copy = x:FindFirstChild(sound.Name)

	if copy == nil then
		copy = sound:Clone()
		copy.Parent = x
	end

	return copy :: Sound
end

local function swing(body: Model)
	local track = trackOf(body, Axe.chop, Enum.AnimationPriority.Action)

	if track then
		track:Play()
	end

	soundIn(body, Axe.swish):Play() -- played again while it plays, it starts over
end

-- In a LocalScript
soundIn(SoundService, Axe.slash):Play()
```

`Axe.chop` is the `Animation` or `Sound` itself, made once and never loaded, for where Roblox wants the asset, not a track.

A misspelt name is an error. In Luau, `Assets.Swihs` is `nil`, and the swing stops when it lands:

```rivet,fails
asset struct Axe {
    @id(9120972444, volume: 0.6)
    swish: Sound
}

fn swing(body: Character) {
    Axe.of(body).swihs.Play()
}
```

```text
main.rivet:7:18: error[asset]: `Axe` has no asset `swihs`
  7 |     Axe.of(body).swihs.Play()
    |                  ^^^^^
   help: did you mean `swish`?
```

## A character's walk, run and idle

A character moves with Roblox's own `Animate` script, which plays the animations it holds. An asset struct that says it is `Moves` holds a character's moves, each an animation named as `Animate` names it (`idle`, `walk`, `run`, `jump`, `fall`, `climb`, `swim`, `swim_idle`, `sit`), and gives them to a character:

```rivet
asset struct Heavy: Moves {
    @id(616168032)
    walk: Animation

    @id(616163682)
    run: Animation

    @id(616158929)
    idle: Animation
}

fn carry(body: Character, log: Part) {
    Heavy.animate(body) until log
    body.Humanoid.WalkSpeed = 9
}
```

```luau,beside
local HEAVY: { [string]: { name: string, id: number } } = {
	walk = { name = "WalkAnim", id = 616168032 },
	run = { name = "RunAnim", id = 616163682 },
	idle = { name = "Animation1", id = 616158929 },
}

local function carry(body: Model, log: Part)
	local animate = body:FindFirstChild("Animate")
	local humanoid = body:FindFirstChildOfClass("Humanoid")

	if animate == nil or humanoid == nil then
		return
	end

	local old: { [string]: { Instance } } = {}

	for move, heavy in HEAVY do
		local value = animate:FindFirstChild(move)

		if value then
			old[move] = value:GetChildren()

			for _, animation in old[move] do
				animation.Parent = nil
			end

			local animation = Instance.new("Animation")
			animation.Name = heavy.name
			animation.AnimationId = `rbxassetid://{heavy.id}`
			animation.Parent = value
		end
	end

	humanoid.WalkSpeed = 9

	log.Destroying:Once(function() -- and the character's own moves back
		for move, animations in old do
			local value = animate:FindFirstChild(move)

			if value then
				value:ClearAllChildren()

				for _, animation in animations do
					animation.Parent = value
				end
			end
		end
	end)
end
```

`Heavy.animate(body) until log` swaps them into the character's `Animate`, and puts its own back when `log` is destroyed, or when a [`Lifetime`](lifetimes.md) given to `until` ends. Without `until`, they last as long as the character. Several at once take turns: the newest wins each move, and the next shows when it ends. `Heavy.animates(body)` asks whether they are given now. Both run on the server, since every player sees a character's moves.

## Where it is in the reference

[language.md, Assets](../../language.md#assets).
