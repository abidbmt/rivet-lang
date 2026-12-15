-- What a server of the test place says about animations, sounds and tweens (pain 48,
-- research/moves.md). Run on Roblox: python3 tools/roblox-run.py research/bench/moves-probe.luau
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local LogService = game:GetService("LogService")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local AnimationClipProvider = game:GetService("AnimationClipProvider")

local function ask(question: string, f: () -> any)
	local ok, answer = pcall(f)
	print(`probe | {question} | {if ok then tostring(answer) else "error: " .. tostring(answer)}`)
end

local said = {}
LogService.MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageWarning or kind == Enum.MessageType.MessageError then
		table.insert(said, message)
	end
end)

local function frames(n: number)
	for _ = 1, n do
		RunService.Heartbeat:Wait()
	end
end

ask("Roblox", function()
	return version()
end)

local body = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
body.Parent = workspace
body:PivotTo(CFrame.new(0, 10, 0))
local humanoid = body:FindFirstChildOfClass("Humanoid") :: Humanoid
local root = body:FindFirstChild("HumanoidRootPart") :: BasePart
root.Anchored = true

ask("a character's Animator", function()
	local animator = humanoid:FindFirstChildOfClass("Animator")
	return if animator then animator:GetFullName() else "none"
end)
ask("a character's Animate", function()
	local animate = body:FindFirstChild("Animate")
	return if animate then `{animate.ClassName}, Enabled {(animate :: any).Enabled}, RunContext {(animate :: any).RunContext}` else "none"
end)

local animator = humanoid:FindFirstChildOfClass("Animator") :: Animator
local chop = Instance.new("Animation")
chop.AnimationId = "rbxassetid://522635514"

local track: AnimationTrack
ask("Animator:LoadAnimation(Roblox's toolslash, 522635514)", function()
	track = animator:LoadAnimation(chop)
	return `Length {track.Length}, Priority {track.Priority}, Looped {track.Looped}`
end)
ask("the track, after a second", function()
	task.wait(1)
	return `Length {track.Length}, Priority {track.Priority}, Looped {track.Looped}`
end)

local shoulder = body:FindFirstChild("RightShoulder", true)
ask("the right shoulder joint", function()
	return if shoulder then shoulder.ClassName else "none"
end)
ask("Play, then 20 frames", function()
	local before = (shoulder :: any).Transform
	track:Play(0)
	frames(20)
	return `IsPlaying {track.IsPlaying}, TimePosition {math.floor(track.TimePosition * 100) / 100}, shoulder Transform moved {((shoulder :: any).Transform.Position - before.Position).Magnitude > 1e-4 or not (shoulder :: any).Transform.Rotation:FuzzyEq(before.Rotation)}`
end)
ask("Play again while playing", function()
	frames(10)
	local at = track.TimePosition
	track:Play(0)
	frames(1)
	return `TimePosition {math.floor(at * 100) / 100} before, {math.floor(track.TimePosition * 100) / 100} a frame after`
end)
ask("Stop(0), then a frame", function()
	track:Stop(0)
	frames(1)
	return `IsPlaying {track.IsPlaying}, playing tracks {#animator:GetPlayingAnimationTracks()}`
end)
local floor = Instance.new("Part")
floor.Anchored = true
floor.Size = Vector3.new(64, 1, 64)
floor.CFrame = CFrame.new(0, -0.5, 0)
floor.Parent = workspace

local function stepped(rig: Model, animator: Animator, joint: Instance): string
	local t = animator:LoadAnimation(chop)
	while t.Length == 0 do
		task.wait()
	end
	local before = (joint :: any).Transform
	t:Play(0)
	frames(20)
	local moved = not (joint :: any).Transform:FuzzyEq(before)
	local at = t.TimePosition
	t:Stop(0)
	return `TimePosition {math.floor(at * 100) / 100} after 20 frames, joint moved {moved}`
end

ask("a loose character standing on a floor", function()
	root.Anchored = false
	body:PivotTo(CFrame.new(0, 3, 0))
	frames(30)
	return stepped(body, animator, shoulder :: Instance)
end)
ask("a rig of Motor6Ds with an AnimationController", function()
	local rig = Instance.new("Model")
	rig.Name = "Rig"
	local torso = Instance.new("Part")
	torso.Name = "HumanoidRootPart"
	torso.Size = Vector3.new(2, 2, 1)
	torso.CFrame = CFrame.new(10, 3, 0)
	torso.Parent = rig
	local arm = Instance.new("Part")
	arm.Name = "RightUpperArm"
	arm.Size = Vector3.new(1, 2, 1)
	arm.Parent = rig
	local motor = Instance.new("Motor6D")
	motor.Name = "RightShoulder"
	motor.Part0 = torso
	motor.Part1 = arm
	motor.C0 = CFrame.new(1.5, 0.5, 0)
	motor.Parent = torso
	rig.PrimaryPart = torso
	local controller = Instance.new("AnimationController")
	controller.Parent = rig
	local rigAnimator = Instance.new("Animator")
	rigAnimator.Parent = controller
	rig.Parent = workspace
	frames(5)
	return stepped(rig, rigAnimator, motor)
end)
ask("RunService:IsRunning, IsServer, IsClient, IsStudio", function()
	return `{RunService:IsRunning()}, {RunService:IsServer()}, {RunService:IsClient()}, {RunService:IsStudio()}`
end)
ask("Animator:StepAnimations on a server", function()
	local t = animator:LoadAnimation(chop)
	t:Play(0)
	animator:StepAnimations(0.1)
	local at = t.TimePosition
	t:Stop(0)
	return `TimePosition {math.floor(at * 100) / 100} after StepAnimations(0.1)`
end)

ask("LoadAnimation of the same Animation twice", function()
	local a = animator:LoadAnimation(chop)
	local b = animator:LoadAnimation(chop)
	return `the same track: {a == b}`
end)
ask("70 tracks loaded and played, none stopped", function()
	table.clear(said)
	local tracks = {}
	for i = 1, 70 do
		local t = animator:LoadAnimation(chop)
		t:Play(0)
		tracks[i] = t
	end
	frames(2)
	local playing = 0
	for _, t in tracks do
		if t.IsPlaying then
			playing += 1
		end
	end
	for _, t in tracks do
		t:Stop(0)
		t:Destroy()
	end
	return `{playing} of 70 say IsPlaying; said {#said}: {said[1] or ""}`
end)

ask("KeyframeSequenceProvider:RegisterKeyframeSequence, made in code", function()
	local sequence = Instance.new("KeyframeSequence")
	for i, t in { 0, 0.5 } do
		local keyframe = Instance.new("Keyframe")
		keyframe.Time = t
		local rootPose = Instance.new("Pose")
		rootPose.Name = "HumanoidRootPart"
		rootPose.Parent = keyframe
		local lower = Instance.new("Pose")
		lower.Name = "LowerTorso"
		lower.Parent = rootPose
		local upper = Instance.new("Pose")
		upper.Name = "UpperTorso"
		upper.Parent = lower
		local arm = Instance.new("Pose")
		arm.Name = "RightUpperArm"
		arm.CFrame = CFrame.Angles(if i == 1 then 0 else math.pi / 2, 0, 0)
		arm.Parent = upper
		keyframe.Parent = sequence
	end
	local id = KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local t = animator:LoadAnimation(animation)
	t:Play(0)
	frames(20)
	local length = t.Length
	t:Stop(0)
	return `{id}, Length {length}`
end)
ask("AnimationClipProvider:GetAnimationClipAsync(522635514)", function()
	local clip = AnimationClipProvider:GetAnimationClipAsync("rbxassetid://522635514")
	return `{clip.ClassName}, {#clip:GetChildren()} children`
end)

local block = Instance.new("Part")
block.Anchored = true
block.Parent = workspace

local function soundIn(id: string): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Parent = block
	return sound
end

ask("a Sound of Roblox's own file, rbxasset://sounds/swordslash.wav", function()
	local sound = soundIn("rbxasset://sounds/swordslash.wav")
	task.wait(1)
	return `IsLoaded {sound.IsLoaded}, TimeLength {sound.TimeLength}`
end)
ask("a Sound by asset id, 9120972444", function()
	local sound = soundIn("rbxassetid://9120972444")
	task.wait(1)
	return `IsLoaded {sound.IsLoaded}, TimeLength {math.floor(sound.TimeLength * 100) / 100}`
end)
ask("Sound:Play on a server, then 0.3 s", function()
	local sound = soundIn("rbxassetid://9120972444")
	if not sound.IsLoaded then
		sound.Loaded:Wait()
	end
	local played = false
	sound.Played:Connect(function()
		played = true
	end)
	sound:Play()
	task.wait(0.3)
	return `IsPlaying {sound.IsPlaying}, TimePosition {math.floor(sound.TimePosition * 100) / 100}, Played fired {played}`
end)
ask("Sound:Play again while playing", function()
	local sound = soundIn("rbxassetid://9120972444")
	if not sound.IsLoaded then
		sound.Loaded:Wait()
	end
	sound:Play()
	task.wait(0.5)
	local at = sound.TimePosition
	sound:Play()
	frames(1)
	return `TimePosition {math.floor(at * 100) / 100} before, {math.floor(sound.TimePosition * 100) / 100} a frame after`
end)
ask("Sound.Ended on a server", function()
	local sound = soundIn("rbxasset://sounds/swordslash.wav")
	if not sound.IsLoaded then
		sound.Loaded:Wait()
	end
	local ended = false
	sound.Ended:Connect(function()
		ended = true
	end)
	sound:Play()
	task.wait(sound.TimeLength + 0.5)
	return `fired {ended}, after {math.floor(sound.TimeLength * 100) / 100} s`
end)
ask("SoundService:PlayLocalSound on a server", function()
	local sound = soundIn("rbxasset://sounds/swordslash.wav")
	SoundService:PlayLocalSound(sound)
	return "no error"
end)
ask("a Sound with PlayOnRemove, destroyed", function()
	local sound = soundIn("rbxasset://sounds/swordslash.wav")
	sound.PlayOnRemove = true
	sound:Destroy()
	return "no error"
end)
ask("an AudioPlayer on a server", function()
	local player = Instance.new("AudioPlayer")
	player.Asset = "rbxassetid://9120972444"
	player.Parent = block
	task.wait(1)
	player:Play()
	task.wait(0.3)
	return `IsReady {(player :: any).IsReady}, IsPlaying {player.IsPlaying}, TimePosition {math.floor(player.TimePosition * 100) / 100}, TimeLength {math.floor(player.TimeLength * 100) / 100}`
end)

ask("TweenService on a server: a door turned 90 degrees in 0.5 s", function()
	local door = Instance.new("Part")
	door.Anchored = true
	door.CFrame = CFrame.new(0, 5, 0)
	door.Parent = workspace
	local goal = door.CFrame * CFrame.Angles(0, math.pi / 2, 0)
	local tween = TweenService:Create(door, TweenInfo.new(0.5), { CFrame = goal })
	local started = os.clock()
	tween:Play()
	tween.Completed:Wait()
	return `Completed after {math.floor((os.clock() - started) * 100) / 100} s, at the goal {door.CFrame:FuzzyEq(goal)}, PlaybackState {tween.PlaybackState}`
end)
ask("a tween's Luau cost per frame", function()
	local doors = {}
	for i = 1, 100 do
		local door = Instance.new("Part")
		door.Anchored = true
		door.CFrame = CFrame.new(i * 4, 5, 0)
		door.Parent = workspace
		doors[i] = door
	end
	local tweens = {}
	for i, door in doors do
		tweens[i] = TweenService:Create(door, TweenInfo.new(1), { CFrame = door.CFrame * CFrame.Angles(0, math.pi / 2, 0) })
	end
	local started = os.clock()
	for _, tween in tweens do
		tween:Play()
	end
	return `100 Play calls, {math.floor((os.clock() - started) * 1e6)} us`
end)

frames(5)
print(`probe | warnings and errors said | {#said}`)
