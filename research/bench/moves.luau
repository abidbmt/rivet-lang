--!stand-in stand-in-players.luau stand-in-input.luau stand-in-camera.luau
-- Pain 48: the animation, sound and tween libraries in the collection, each on the job it does,
-- beside Roblox's own way by hand. Four jobs, each a file in moves/ per version, set up the way its
-- README does it:
--   a swing    a woodcutter's character plays Roblox's R15 tool slash each swing;
--   a swish    the axe plays a sound each swing, faster than the sound lasts;
--   the walk   20 characters walk, their joints worked out each frame;
--   the doors  100 doors swing open together.
-- Built and run by research/bench/moves.sh on Roblox, one version a run.
local ONLY = ... or __only
local ROUNDS = 41
-- The swing and the walk run on Roblox's own game with no stand-in: moves.sh builds them from this
-- file without its first line. Their libraries are a server's, and some ask a real Instance
-- whether it is in `game`, which the stand-in's game, a table, cannot answer. The swish and the
-- doors play a client's frames, through the stand-ins.
local STANDIN = anvil_bench ~= nil
-- The clock for timing is the machine's: os.clock under the stand-ins also counts the seconds the
-- bench lets pass (anvil_bench.pass), so that a library that reads it sees the frames' time go by.
local clock = if STANDIN then anvil_bench_os.clock else os.clock
local real_game = if STANDIN then anvil_bench_game else game
local Game = Packages.Game
local LogService = real_game:GetService("LogService")
local AnimationClipProvider = real_game:GetService("AnimationClipProvider")
local RealPlayers = real_game:GetService("Players")

if STANDIN then
	anvil_bench.adopt("Packages", Packages)
end

local versions = {
	["by hand"] = { "swing", "swing-by-hand" },
	["by hand, loaded each swing"] = { "swing", "swing-load-each" },
	["Anvil asset struct"] = { "swing", "swing-anvil" },
	["SimpleAnimate"] = { "swing", "swing-simpleanimate" },
	["Animations"] = { "swing", "swing-animations" },
	["Nevermore AnimationUtils"] = { "swing", "swing-nevermore" },

	["one Sound, by hand"] = { "swish", "swish-by-hand" },
	["a copy each swing, by hand"] = { "swish", "swish-copy" },
	["Anvil asset struct, a sound"] = { "swish", "swish-anvil" },
	["Nevermore SoundUtils"] = { "swish", "swish-nevermore" },
	["Echo"] = { "swish", "swish-echo" },

	["Roblox's Animator"] = { "walk", "walk-roblox" },
	["crunchyroll"] = { "walk", "walk-crunchyroll" },
	["reel"] = { "walk", "walk-reel" },

	["TweenService"] = { "doors", "doors-tweenservice" },
	["FunctionTween"] = { "doors", "doors-functiontween" },
	["MethodTween"] = { "doors", "doors-methodtween" },
	["BoatTween"] = { "doors", "doors-boattween" },
	["spr"] = { "doors", "doors-spr" },
	["Nevermore Spring"] = { "doors", "doors-nevermore-spring" },
}
local entry = versions[ONLY] or error(`moves.luau: no library {ONLY}`)
local job, version = entry[1], entry[2]

-- How fast this machine runs Luau: a fixed loop, the middle of 21 (input-merge.py sorts runs by it).
do
	local times = {}
	for round = 1, 21 do
		local t0 = clock()
		local list = table.create(2000)
		for i = 1, 2000 do
			list[i] = i * 2
		end
		local sum = 0
		for i = 1, 2000 do
			sum += list[i]
		end
		times[round] = clock() - t0
	end
	table.sort(times)
	print(string.format("server | %s | a fixed loop | %.2f us", ONLY, times[11] * 1e6))
end

local function probe(what: string, answer: any)
	print(`probe | {ONLY} | {what} | {answer}`)
end

local function median(times: { number }): number
	table.sort(times)
	return times[math.ceil(#times / 2)]
end

-- What Roblox says while the version runs: its warnings and errors, counted by their first words.
local said = {}
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageWarning or kind == Enum.MessageType.MessageError then
		local key = string.sub(message, 1, 60)
		said[key] = (said[key] or 0) + 1
	end
end)
local function warnings(): string
	local list = {}
	for key, count in said do
		table.insert(list, `{count} x "{key}"`)
	end
	table.sort(list)
	return if #list == 0 then "none" else table.concat(list, "; ")
end

local CHOP = 522635514 -- Roblox's R15 tool slash, half a second
local SWISH = "rbxassetid://9120972444" -- 0.65 seconds
local WALK = 507777826 -- Roblox's R15 walk

local player, body
if STANDIN then
	player, body = anvil_bench.camera_player("Ada", 1, CFrame.new(0, 3, 0))
	anvil_bench.client_side = false
else
	body = RealPlayers:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	body.Name = "Ada"
	body:PivotTo(CFrame.new(0, 3, 0))
	body.Parent = workspace
end
local humanoid = body:FindFirstChildOfClass("Humanoid")
local animator = humanoid:FindFirstChildOfClass("Animator")
local root = body:FindFirstChild("HumanoidRootPart")
root.Anchored = true

local ctx = {
	Packages = Packages,
	player = player,
	character = body,
	humanoid = humanoid,
	animator = animator,
	CHOP = CHOP,
	SWISH = SWISH,
	WALK = WALK,
	frame = if STANDIN then anvil_bench.frame else nil,
	client = function(on: boolean)
		anvil_bench.client_side = on
	end,
	probe = probe,
	real_folders = function()
		anvil_bench.real_folders = true
	end,
}

local function angle(a: CFrame, b: CFrame): number
	local _, turned = (a:Inverse() * b):ToAxisAngle()
	return math.deg(turned)
end

local function id_of(track: AnimationTrack): string
	return if track.Animation then string.match(track.Animation.AnimationId, "%d+") or "?" else "?"
end

if job == "swing" then
	-- A swing: the version's call. Between swings the Animator steps 0.6 seconds, outside the
	-- timing, so each slash has ended before the next, as with a swing a second; a server of a Luau
	-- execution task steps no animation by itself (moves-probe.out).
	local SWINGS = 20
	local shoulder = body:FindFirstChild("RightShoulder", true)
	local t0 = clock()
	local swing = require(Game[version])(ctx)
	swing()
	local setup = clock() - t0
	local waited = clock()
	local loaded = false
	while clock() - waited < 5 and not loaded do
		for _, track in animator:GetPlayingAnimationTracks() do
			if id_of(track) == tostring(CHOP) and track.Length > 0 then
				loaded = true
			end
		end
		task.wait(0.1)
	end
	probe("the slash loaded", `{loaded}, after {math.floor((clock() - waited) * 10) / 10} s`)
	animator:StepAnimations(0.6)
	for _ = 1, 20 do
		swing()
		animator:StepAnimations(0.6)
	end
	task.wait()
	table.clear(said)

	local times = {}
	for round = 1, ROUNDS do
		local total = 0
		for _ = 1, SWINGS do
			local t = clock()
			swing()
			total += clock() - t
			animator:StepAnimations(0.6)
		end
		times[round] = total / SWINGS
		task.wait()
	end

	-- What a player would see: a swing, 0.2 seconds in.
	local rest = shoulder.Transform
	swing()
	animator:StepAnimations(0.2)
	local playing = {}
	local slash = nil
	for _, track in animator:GetPlayingAnimationTracks() do
		table.insert(playing, id_of(track))
		if id_of(track) == tostring(CHOP) then
			slash = track
		end
	end
	table.sort(playing)
	probe(
		"a swing, 0.2 s in",
		string.format(
			"playing %s; the slash %s; the right arm turned %.0f degrees",
			table.concat(playing, ", "),
			if slash then `at {math.floor(slash.TimePosition * 100) / 100} s, priority {slash.Priority.Name}` else "not playing",
			angle(rest, shoulder.Transform)
		)
	)
	local animations = 0
	local animate = body:FindFirstChild("Animate")
	for _, item in body:GetDescendants() do
		if item:IsA("Animation") and not item:IsDescendantOf(animate) then
			animations += 1
		end
	end
	probe(`what Roblox said in {ROUNDS * SWINGS} swings`, warnings())
	probe("Animations in the character, besides its Animate script's", animations)
	print(string.format("time | %s | a swing | %.2f us", ONLY, median(times) * 1e6))
	print(string.format("time | %s | setup and the first swing | %.0f us", ONLY, setup * 1e6))
elseif job == "swish" then
	-- A swish: the version's call, from the axe. Swings come every 0.3 seconds of frames and the
	-- sound lasts 0.65, so two are heard at once when a version lets them overlap.
	local SWINGS = 20
	local axe = Instance.new("Part")
	axe.Name = "Axe"
	axe.Size = Vector3.new(0.4, 4, 0.4)
	axe.Anchored = true
	axe.CFrame = root.CFrame * CFrame.new(1.5, 0, -1)
	axe.Parent = body
	ctx.axe = axe
	local t0 = clock()
	local swish = require(Game[version])(ctx)
	swish()
	local setup = clock() - t0
	task.wait(1)
	local function between()
		for _ = 1, 18 do
			anvil_bench.pass(1 / 60)
			anvil_bench.frame(1 / 60)
		end
	end
	for _ = 1, 20 do
		swish()
		between()
	end
	task.wait()
	table.clear(said)

	local times = {}
	for round = 1, ROUNDS do
		local total = 0
		for _ = 1, SWINGS do
			local t = clock()
			swish()
			total += clock() - t
			between()
		end
		times[round] = total / SWINGS
		task.wait()
	end

	-- What a player would hear: the sounds playing right after two swings 0.3 s apart, then the
	-- sounds left in the place once they have ended.
	local function count(): (number, number)
		local sounds, playing = 0, 0
		for _, where in { workspace, real_game:GetService("SoundService") } do
			for _, item in where:GetDescendants() do
				if item:IsA("Sound") then
					sounds += 1
					if item.IsPlaying then
						playing += 1
					end
				end
			end
		end
		return sounds, playing
	end
	task.wait(1.5)
	swish()
	between()
	swish()
	local sounds, playing = count()
	probe("two swings 0.3 s apart", `{playing} playing of {sounds} Sounds in the place`)
	task.wait(1.5)
	sounds = count()
	probe(`Sounds in the place 1.5 s later, after {ROUNDS * SWINGS + 62} swings`, sounds)
	probe(`what Roblox said`, warnings())
	print(string.format("time | %s | a swish | %.2f us", ONLY, median(times) * 1e6))
	print(string.format("time | %s | setup and the first swish | %.0f us", ONLY, setup * 1e6))
elseif job == "walk" then
	-- The walk: RIGS characters in a row, each walking with Roblox's R15 walk, a frame of 1/60 s.
	-- A version returns step(dt), which works out every rig's joints and writes them, and pose(i),
	-- rig i's joints as the version has them (each joint's Transform, by the name of its Part1).
	local RIGS = 20
	local FRAMES = 30
	local sequence = AnimationClipProvider:GetAnimationClipAsync(`rbxassetid://{WALK}`)
	probe("Roblox's walk, from AnimationClipProvider", `{sequence.ClassName}, {#sequence:GetChildren()} keyframes`)
	local rigs = {}
	for i = 1, RIGS do
		local rig = RealPlayers:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
		rig.Name = `Walker{i}`
		rig:PivotTo(CFrame.new(i * 5, 3, 20))
		rig:FindFirstChild("HumanoidRootPart").Anchored = true
		rig.Parent = workspace
		rigs[i] = rig
	end
	ctx.rigs = rigs
	ctx.sequence = sequence

	-- Roblox's own pose at time t on a rig of its own, for the version to be held to: the Animator
	-- played the walk, stepped to t.
	local function joints(rig: Model): { [string]: Instance }
		local list = {}
		for _, item in rig:GetDescendants() do
			if item:IsA("AnimationConstraint") or item:IsA("Motor6D") then
				local part1 = if item:IsA("Motor6D") then item.Part1 else (item :: any).Attachment1.Parent
				list[part1.Name] = item
			end
		end
		return list
	end
	ctx.joints = joints

	local t0 = clock()
	local step, pose = require(Game[version])(ctx)
	local setup = clock() - t0
	for _ = 1, 30 do
		step(1 / 60)
	end
	task.wait()
	local times = {}
	for round = 1, ROUNDS do
		local t = clock()
		for _ = 1, FRAMES do
			step(1 / 60)
		end
		times[round] = (clock() - t) / FRAMES
		task.wait()
	end
	local elapsed = (30 + ROUNDS * FRAMES) / 60

	-- Held to Roblox: a rig of Roblox's own walks as long, then each joint is compared.
	local judge = RealPlayers:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	judge.Name = "Judge"
	judge:PivotTo(CFrame.new(0, 3, 40))
	judge:FindFirstChild("HumanoidRootPart").Anchored = true
	judge.Parent = workspace
	local judge_animator = judge:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
	local walk = Instance.new("Animation")
	walk.AnimationId = `rbxassetid://{WALK}`
	local judge_track = judge_animator:LoadAnimation(walk)
	judge_track.Looped = true
	while judge_track.Length == 0 do
		task.wait()
	end
	judge_track:Play(0)
	judge_animator:StepAnimations(0)
	judge_animator:StepAnimations(elapsed)
	local want = joints(judge)
	local got = pose(1)
	local worst, worst_name, compared = 0, "", 0
	for name, joint in want do
		local mine = got[name]
		if mine then
			compared += 1
			local off = angle((joint :: any).Transform, mine)
			if off > worst then
				worst, worst_name = off, name
			end
		end
	end
	probe(
		`rig 1 after {elapsed} s, beside Roblox's Animator`,
		string.format("%d joints compared, the farthest off %.2f degrees (%s); Roblox's walk at %.2f s", compared, worst, worst_name, judge_track.TimePosition)
	)
	probe("what Roblox said", warnings())
	print(string.format("time | %s | a frame, %d characters | %.2f us", ONLY, RIGS, median(times) * 1e6))
	print(string.format("time | %s | setup, once | %.0f us", ONLY, setup * 1e6))
elseif job == "doors" then
	-- The doors: DOORS doors, each turning 90 degrees on its hinge in 1 second, eased out. A
	-- version returns open(doors, goals), which starts them all, and is timed with the frames
	-- that follow (stand-in-input.luau's, 1/60 s each). TweenService runs in Roblox's engine on
	-- the server's own frames, so its frames cost no Luau here: it is checked in real time.
	local DOORS = 100
	local doors, closed, goals = {}, {}, {}
	for i = 1, DOORS do
		local door = Instance.new("Part")
		door.Name = `Door{i}`
		door.Anchored = true
		door.Size = Vector3.new(4, 7, 0.5)
		door.CFrame = CFrame.new(i * 6, 3.5, -20)
		door.Parent = workspace
		doors[i] = door
		closed[i] = door.CFrame
		-- On a hinge at its left edge: around a point 2 studs to its left.
		goals[i] = door.CFrame * CFrame.new(-2, 0, 0) * CFrame.Angles(0, math.rad(90), 0) * CFrame.new(2, 0, 0)
	end
	local t0 = clock()
	local open = require(Game[version])(ctx)
	local setup = clock() - t0
	local function shut()
		for i, door in doors do
			door.CFrame = closed[i]
		end
	end
	local function frames(n: number)
		for _ = 1, n do
			anvil_bench.pass(1 / 60)
			anvil_bench.frame(1 / 60)
		end
	end
	open(doors, goals)
	frames(90)
	task.wait(1.2)
	shut()
	task.wait()

	local starts, times = {}, {}
	for round = 1, ROUNDS do
		local t = clock()
		open(doors, goals)
		starts[round] = clock() - t
		t = clock()
		frames(60)
		times[round] = (clock() - t) / 60
		frames(30)
		task.wait()
		shut()
	end

	-- Where the doors are a second after they start, by frames here and by the clock.
	local function off(): string
		local degrees, studs = 0, 0
		for i, door in doors do
			degrees = math.max(degrees, angle(door.CFrame, goals[i]))
			studs = math.max(studs, (door.Position - goals[i].Position).Magnitude)
		end
		return string.format("%.2f degrees and %.2f studs", degrees, studs)
	end
	task.wait(0.2)
	shut()
	task.wait()
	open(doors, goals)
	frames(60)
	local by_frames = off()
	task.wait(1.1)
	frames(30)
	probe("the doors, the farthest from open", `{by_frames} after 60 frames; {off()} after 1.1 s more`)
	probe("what Roblox said", warnings())
	print(string.format("time | %s | a frame, %d doors | %.2f us", ONLY, DOORS, median(times) * 1e6))
	print(string.format("time | %s | starting %d doors | %.0f us", ONLY, DOORS, median(starts) * 1e6))
	print(string.format("time | %s | setup, once | %.0f us", ONLY, setup * 1e6))
end
