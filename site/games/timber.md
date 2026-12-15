# Game 20: Timber

A clearing in the woods with a mill in the middle. Swing your axe at a tree until it falls, lift the log onto your shoulder and walk it to the mill, slowly and heavily, to have it sawn. A tall tree takes more swings and walks further, and is worth nine times a small one. Two minutes a round. Every animation and sound is named once by its id, and plays by name.

## beside: Every animation and sound, named once
rivet: assets.rivet "pub asset struct Axe" to "pub asset struct Heavy"

Ids are numbers, checked when the game builds, with each sound's volume and range beside it. By hand, each id is a string somewhere in the code, each `Animation` and `Sound` is made by hand, and a typo plays nothing:

```luau
-- Assets.luau
local Assets = {}

Assets.Chop = Instance.new("Animation")
Assets.Chop.AnimationId = "rbxassetid://522635514"

Assets.Hold = Instance.new("Animation")
Assets.Hold.AnimationId = "rbxassetid://507768375"

Assets.Swish = Instance.new("Sound")
Assets.Swish.SoundId = "rbxassetid://9120972444"
Assets.Swish.Volume = 0.6
Assets.Swish.RollOffMaxDistance = 60

Assets.Drop = Instance.new("Sound")
Assets.Drop.SoundId = "rbxassetid://9120871244"
Assets.Drop.Volume = 0.8
Assets.Drop.RollOffMaxDistance = 80

return Assets
```

## beside: A swing: an animation from the body, sounds from the body and the tree
rivet: round.rivet "on Net.chop.Pressed"

`Axe.of(body).chop` loads the chop on that body's Animator the first time and gives the same track after, and a sound is put inside what it plays from, once, so it goes when that goes. By hand, the Animator is found or made, each track is cached by hand so a swing doesn't load a new one, and each sound is cloned in and cleaned up:

```luau
local tracks = setmetatable({}, { __mode = "k" })

local function trackOf(body: Model, animation: Animation, priority: Enum.AnimationPriority): AnimationTrack
	local humanoid = body:FindFirstChildOfClass("Humanoid")
	local animator = humanoid:FindFirstChildOfClass("Animator")

	if animator == nil then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	tracks[body] = tracks[body] or {}
	local track = tracks[body][animation]

	if track == nil then
		track = animator:LoadAnimation(animation)
		track.Priority = priority
		tracks[body][animation] = track
	end

	return track
end

local function soundIn(x: Instance, sound: Sound): Sound
	local copy = x:FindFirstChild(sound.Name)

	if copy == nil then
		copy = sound:Clone()
		copy.Parent = x
	end

	return copy
end

trackOf(body, Assets.Chop, Enum.AnimationPriority.Action):Play()
soundIn(body, Assets.Swish):Play()
```

## beside: A heavy walk, while the log is on the shoulder
rivet: round.rivet "fn lift"

`Heavy.animate(body) until carrying` swaps the walk, run and idle in the character's own Animate script, and puts the character's own back when the log is sawn, put down or gone. Roblox's Animate is not forked, so its fixes still come. By hand, each value is changed, the old one remembered, and put back on every way the carrying can end:

```luau
local function giveHeavyMoves(body: Model): () -> ()
	local animate = body:FindFirstChild("Animate")
	local old = {}

	for _, move in { { "walk", "WalkAnim", "616168032" }, { "run", "RunAnim", "616163682" }, { "idle", "Animation1", "616158929" } } do
		local value = animate:FindFirstChild(move[1])
		old[move[1]] = {}

		for _, a in value:GetChildren() do
			table.insert(old[move[1]], a)
			a.Parent = nil
		end

		local heavy = Instance.new("Animation")
		heavy.Name = move[2]
		heavy.AnimationId = "rbxassetid://" .. move[3]
		heavy.Parent = value
	end

	return function()
		for name, animations in old do
			local value = animate:FindFirstChild(name)
			value:ClearAllChildren()

			for _, a in animations do
				a.Parent = value
			end
		end
	end
end
```

## beside: A test that lifts, walks and saws
rivet: round.rivet "a log on the shoulder is held"

The test runs off Roblox on Rivet's stand-in server, which loads animations and plays sounds as Roblox does: what it reads is what a player would see and hear. By hand, animations and sounds are checked by playing.

```luau
-- By hand: no test. In Studio, Play, chop a tree, lift the log, and watch the walk.
```

## slip: An id written as a string
assets.rivet: `    @id(9120811299, volume: 0.9, range: 90)` → `    @id("rbxassetid://9120811299", volume: 0.9, range: 90)`

In Luau, every id is a string like this one, and one with a letter missing loads nothing, with a warning in the output once the sound is played.

## slip: A misspelt sound
forest.rivet: `    Wood.of(tree).thunk.Play()` → `    Wood.of(tree).thunck.Play()`

In Luau, `Assets.Thunck` is nil, and the swing stops with "attempt to index nil" when it lands.

## slip: A walk given on a client
round.rivet: `    Forest.of(SoundService).ding.Play()` → `    Heavy.animate(Players.LocalPlayer!.Character!)`

In Luau, a client that changes its own Animate script walks heavily on its own screen alone; every other player sees it walk as before.
