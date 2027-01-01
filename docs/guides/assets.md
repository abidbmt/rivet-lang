# Models, animations, sounds and images

<!-- guide 140
job: named once by file or id, used by name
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
| Any by its id | `version:`, the version Creator Hub shows for it |

An asset on Roblox can soon change and keep its id: a picture from 19 January 2027 at the earliest, a sound from 17 February, an animation from 31 March. An id without a version then stays at the first one, and `@id(9120972444, version: 3)` plays the third. Until then no asset has a second.

A field without `@id`, an id written `"rbxassetid://..."`, or an option out of range is a compile error.

## Sounds and images from the game's files

A sound or an image the game has as a file is named by `@file`, its path in the game's folder, and `rivet assets` uploads it. In a [Rivet package](packages.md#its-models-pictures-and-sounds) the path is in the package's folder, so two games can share one kit of models. An `Image` is the image's id, for a `Decal`'s `Texture` or an `ImageLabel`'s `Image`:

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

`rivet assets my-game <place id>` uploads each file that isn't on Roblox yet, or changed since, as the owner of the place's game, and keeps its id in `assets.lock`, beside `rivet.toml`. Nothing goes up before [`credits.toml` says whose it is](#whose-it-is-and-what-it-costs). The next build writes the ids in, and the warnings go. `rivet publish` uploads first, by itself. Keep `assets.lock` in version control, so nobody uploads the same file twice.

```text
$ rivet assets my-game 126266032320624
uploaded sounds/chime.wav: 75946704103621
uploaded images/coin.png: 86471768414552
```

Until then, `rivet dev` and `rivet play` show each file in Studio anyway: they copy it into Studio's content folder and their build, which goes only to Studio, plays or shows it from there, `rbxasset://rivet/my-game/images/coin.png`. One that changed since its upload is shown as it is now. The warning stays, since the file is still not on Roblox. A place built to publish, with `rivet place` or `rivet publish`, never holds such a path; it works only on the computer that made it.

```text
in Studio before it is uploaded: rbxasset://rivet/my-game/sounds/chime.wav
in Studio before it is uploaded: rbxasset://rivet/my-game/images/coin.png
built my-game in 41 ms: main changed
```

A sound is a `.mp3`, `.ogg`, `.wav` or `.flac` file, up to 7 minutes; an image a `.png`, `.jpg`, `.bmp` or `.tga`. A map or a model built in Studio can stay in [`place/`](../reference/project.md#place) instead, where Studio changes it.

### Look before it goes up

Roblox judges a picture as it lies in the file, not as the game shows it. A body's skin is laid flat there, and it is a bare body, though the clothes over it cover everything in the game. A web address or a maker's sign in a corner that no player ever sees is a link all the same. Most such pictures lie inside a `.glb`, where nobody meets them by chance. Makers tell of accounts closed for a flat picture of [a body](https://devforum.roblox.com/t/3946538) and even of [a cat](https://devforum.roblox.com/t/4101908).

So `rivet assets` and `rivet publish` send no picture that nobody has looked at, also none inside a model:

```text
nothing is uploaded before somebody has looked at each picture as Roblox does, laid flat:
  images/coin.png
  art/guard.glb: picture 1
`rivet assets my-game --look` lays them out
```

`rivet assets my-game --look` writes each of them into a folder, with a page that shows them all, and sends nothing. Open a large one by itself, dot for dot: an address of 12 dots at its edge is lost in small. At the page's end stands a word, and `rivet assets my-game --seen <word>` writes into `assets.seen` that they were looked at. Keep that file beside `assets.lock`: a picture that didn't change is never asked about again, by whatever name.

What none may show: a bare body or its private parts, a web address or the name of a site, a real firm's sign, hate, drugs, real blood. What clothes hide in the game is painted over in the picture, before the file is made.

Two things are refused without a look: a file that has a web address in its notes, and a song that carries a cover. Save them again without.

### What Roblox says of them

Roblox looks at a file after it took it, for a minute or a few, and no player gets it before it says yes. `rivet assets` waits up to 40 seconds for that. What isn't settled by then is asked again the next time, and until then `assets.lock` calls it `review = "waiting"`:

```text
uploaded images/coin.png: 86471768414552
Roblox still looks at images/coin.png, and no player gets it before it says yes: the next `rivet assets` asks again
```

A file that Roblox refuses counts against the account, and the same file sent again counts again. So a refusal stops everything: `rivet assets` uploads nothing more and `rivet build` builds nothing for players, until another file stands there:

```text
Roblox refused images/coin.png: https://create.roblox.com/dashboard/creations/store/86471768414552/configure
Nothing more goes up while a refused file is in the game, since each one counts against the account: put another file there, and never upload this one again. Roblox says why, and takes an appeal for 30 days, at https://www.roblox.com/report-appeals; after a won one `rivet assets <game> --check` asks again
```

`assets.lock` forgets nothing that went up: what another file took the place of stays in it as `[[before]]`, and so does a file that the game no longer names. So a game and its packages send no refused file a second time, by any name, and a file that comes back gets the id it had. Two games, two places of one game or two branches, each with a lock of its own, don't know of each other's.

Roblox can refuse a file later too, long after it said yes. `rivet assets my-game --check` asks again about every file that the game names, and fails when one is refused:

```text
$ rivet assets my-game --check
Roblox approved all 14 files
```

A file goes up under a name that says nothing, `Image 3fa9c1d2`, since Roblox's filters read names too; `assets.lock` says which file it is. A picture or a sound that changed becomes the next version of its asset where Roblox takes one, and keeps its id. Where it doesn't yet, the file becomes a new asset.

The lock is written before a file is sent. So when the connection breaks, or the computer goes off, no later run sends the file again. Nobody knows then whether Roblox has it, and `rivet assets` says where to look and what to write:

```text
images/coin.png: another run is sending it, or broke off when it was. When no other run is: Roblox may have it all the same, and must not get it twice: look for a name that ends with “3fa9c1d2” on https://create.roblox.com/dashboard/creations. If it is there, write `id = <its number>` into its assets.lock, in place of the line `operation`. If it isn't, take out the `[[asset]]` or `[[before]]` with that line, and nothing else
```

## The pictures of a material

A `MaterialVariant` or a `SurfaceAppearance` names its pictures one by one, and players' Roblox asks for a texture pack that names them together. Studio makes it when a place is opened there, so without Studio [the ground is white](traps.md#the-ground-is-white-for-players-and-right-in-studio) for players. `rivet assets` and `rivet publish` make the pack of each material in the place that has none, and keep its id in `assets.lock`, a package's in the package's:

```text
$ rivet assets my-game 126266032320624
made the texture packs of 31 materials
```

```toml
[[pack]]
id = 78929187038240
of = "material"
alpha = 3
color = 83880542285834
normal = 117797005468358
roughness = 124555455555814
```

Every build writes them into the place. Two materials with the same pictures share a pack, and one with another picture gets a new one. A model saved from Studio brings its own.

## Models, by the names in their file

A model is a file too: an `asset struct` names it, and its parts and points have the names the file gives them. This rifle was made in Blender, whose file has a `Body` with an empty called `Muzzle` in it:

```rivet,piece
asset struct Armory {
    @file("art/carbine.glb")
    gun: Model

    @file("art/carbine.glb")
    reload: Animation
}

fn draw_gun_at(at: CFrame) -> Armory.gun {
    let gun = Armory.gun.Clone()

    gun.PivotTo(at)
    gun.Parent = workspace
    return gun
}

fn fire(gun: Armory.gun) {
    flash(gun.Body.Muzzle.WorldPosition)
}
```

```luau,beside
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The rifle as Studio's 3D Importer made it, put here by hand. The importer
-- leaves out Blender's empties, so the muzzle is typed from the drawing.
local gun = ReplicatedStorage.Assets.Carbine
local MUZZLE = Vector3.new(0, 0.5, -3.5)

local function drawCarbine(at: CFrame): Model
	local copy = gun:Clone()
	copy:PivotTo(at)
	copy.Parent = workspace
	return copy
end

local function fire(gun: Model)
	local body = gun:FindFirstChild("Body") :: BasePart?

	if body then
		flash(body.CFrame * MUZZLE)
	end
end
```

A wrong name is an error, before the game runs. In Luau, the gun fires from its middle, or stops with `nil`:

```text
main.rivet:18:20: error[asset]: `Armory.gun.Body` has no `Muzle` in `art/carbine.glb`
  18 |     flash(gun.Body.Muzle.WorldPosition)
     |                    ^^^^^
    help: did you mean `Muzzle`?
```

- **The file** is a `.glb`, which Blender writes with File, Export, glTF 2.0, or a `.rbxm` saved from Studio. One stud is one unit of the file.
- **Names.** Each object is a part, each empty in it an `Attachment`, each bone a `Bone`, a group a `Model`. Two of the same name side by side, or a name with a dot or a space, such as Blender's `Cube.001`, is reached with `FindFirstChild`.
- **`Armory.gun`** is the model itself, kept in ReplicatedStorage; `Armory.gun.Clone()` is a copy to use. As a type, `Armory.gun` is such a copy, and `Armory.gun.Body` that part of one.
- **`wall: MeshPart`** instead of `Model` is for a file that holds one part, and `kit: Folder` for a folder saved from Studio, with whatever is in it: a model, its sounds, its lights.
- **A shape is drawn as you made it,** also from afar: `RenderFidelity` is Precise, since the thinner copies Roblox makes by itself lose half the leaves of a plant. Its faces are drawn from behind only where the file asks for it (in Blender, a material without Backface Culling). A leaf with a face for each side needs it on, or both are drawn in one place and flicker. `rivet place` and `rivet assets` name a shape that is [inside out](traps.md#you-see-into-a-shape), or too long for Roblox.
- **A shape shown many times** in the file goes up once and is drawn together, however the file holds it.
- **Its look** is the file's: colours, pictures, and how clear or leaf-like a picture is. A material in Blender named as a `MaterialVariant` in the game's `place/`, such as `Bricks`, becomes that one.
- **Before it is uploaded,** the parts are grey boxes of the right size and place, so the game is written and tested without waiting.

## An animation's moments, from its file

The magazine clicks out at 0.33 seconds, says the animator. That number is in the file: in Blender, give the action a custom property, `mag_out`, whose value is the second it comes at, and export with Custom Properties ticked. The code reads it by name:

```rivet,piece
if since >= Armory.reload.moments.mag_out {
    click()
}

on Armory.of(hands).reload.moments.mag_out {
    click()
}
```

```luau,beside
local MAG_OUT = 0.33 -- as the animator said; type it again when the animation changes

if since >= MAG_OUT then
	click()
end

track:GetMarkerReachedSignal("mag_out"):Connect(click) -- misspelt, it is never heard
```

`Armory.reload.length` is how long the animation is, and `for (name, at) in Armory.reload.moments` goes through every moment. A `.glb` that holds several animations gives each field the one of its own name, or the one `animation:` names: `@file("art/carbine.glb", animation: "Reload")`. An animation goes to Roblox only when the game plays it, `Armory.of(hands).reload.Play()`: that needs a skeleton in the file.

## Whose it is, and what it costs

`credits.toml`, beside `rivet.toml`, says of each file who made it, where it is from, what lets the game use it and when it was taken. A folder's name covers all in it:

```toml
[[credit]]
files = ["art/carbine.glb", "sounds/rifle/"]
name = "Carbine"
maker = "Quaternius"
source = "https://quaternius.com"
license = "CC0"
taken = "2026-12-24"
```

The credits a player reads write themselves from it. A game with the [menu of settings](settings.md) has a page "Credits" there, with each maker, what they made and its license. A page of your own takes `use rivet.credits.{thanks}`, a list by maker, or `{credits}`, a `Credit` for each entry with its `name`, `maker`, `source` and `license`. Leave out the source: Roblox forbids showing players [an address of another site](https://about.roblox.com/community-standards). One in a name, a maker or a license is shown as the site's name: `Kenney.nl` as Kenney.

`[limits]` in `rivet.toml` is for a game that has to run on phones: it says what the game may cost one. It is off until you set it, and these numbers are an example. A game that has more isn't a worse one, it may simply show more detail: what counts there is how long a frame takes on the machines it is made for ([A count says little](smooth.md#a-count-says-little)).

```toml
[limits]
model_triangles = 20000
view_triangles = 300000
picture_megabytes = 200
```

`rivet assets my-game`, without a place, says what each file costs, whose it is and where it stands:

```text
$ rivet assets my-game
art/carbine.glb  model  19,184 triangles  42.7 MB  Quaternius, CC0  on Roblox
sounds/shot.ogg  sound                             nobody's yet     not uploaded

pictures: 42.7 MB of a phone's memory, of 200 MB
the fullest view, of the place: 212,480 triangles, of 300,000
  340 `Fern`: 95,200
  12 `Roof`: 61,080
  88 `Fence`: 21,120
```

A view is what a player standing in the place sees at once, a phone's screen wide, looking whichever way holds the most. It counts what is behind walls too, and what `place/` keeps and each model of its own, not what the game makes as it runs.

A build for players, `rivet build`, `rivet place` or `rivet publish`, stops when a file has no credit, or one that forbids the game, such as `CC BY-NC`; when a file changed since its upload, or Roblox refused it; and when a limit is passed. While the game is being made, in `rivet dev`, `check` and `test`, each is a warning. A file that is gone, or was renamed, is an error everywhere:

```text
main.rivet:10:11: error[asset]: there is no file `sounds/chime.wav` in the game's folder
  10 |     @file("sounds/chime.wav", volume: 0.5)
     |           ^^^^^^^^^^^^^^^^^^
    help: the same file is `sounds/bell.wav` now
```

## Each id, checked on Roblox

An id can be gone from Roblox, or be another kind than its field: an animation's id given to a sound plays nothing, and so does a decal's id given to an image, since a decal holds its image under another id. `rivet test --roblox` asks Roblox about every id the game's asset structs name, `@id`s and the ids in `assets.lock`, on the tests' server, and adds one line to the report:

```text
FAIL  4 asset ids, each one Roblox has, of its field's kind, on Roblox
      `Look.coin` is asset 29202694692, which Roblox doesn't have
      `Axe.swish` is asset 522635514, an Animation, but `swish` is a Sound
```

An id written by hand where an image shows, `ImageLabel(Image: "rbxassetid://...")` or `decal.Texture = "rbxassetid://..."`, warns, as a written `SoundId` or `AnimationId` does: name it in an asset struct and show it by name.

An id is its number. Written as the string Luau takes, it is an error whose help gives the number, and the version if it names one:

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
