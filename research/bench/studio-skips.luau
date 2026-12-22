--!strict
-- Which of the events the stand-in server never fires does a Luau execution
-- task fire? Each is a reason `anvil test` skips a test; one a task never
-- fires needs physics, a playtest or a live server. Run as one task on the
-- test place: python3 tools/roblox-run.py research/bench/studio-skips.luau

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local function row(what: string, answer: string)
	print(`{what}\t{answer}`)
end

local function count(signal: RBXScriptSignal): () -> number
	local n = 0
	signal:Connect(function()
		n += 1
	end)
	return function()
		return n
	end
end

-- A body as Roblox builds an R6 one: a root and a head, welded, with a
-- Humanoid; `anchored` anchors the root.
local function body(name: string, x: number, anchored: boolean): (Model, Humanoid, BasePart)
	local model = Instance.new("Model")
	model.Name = name
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Position = Vector3.new(x, 1003, 0)
	root.Anchored = anchored
	root.Parent = model
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(2, 1, 1)
	head.Position = Vector3.new(x, 1004.5, 0)
	head.Parent = model
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = head
	weld.Parent = root
	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = model
	model.PrimaryPart = root
	model.Parent = workspace
	return model, humanoid, root
end

row("RunService.RunState", tostring(RunService.RunState))

local floor = Instance.new("Part")
floor.Anchored = true
floor.Size = Vector3.new(200, 1, 200)
floor.Position = Vector3.new(0, 1000, 0)
floor.Parent = workspace

-- Deaths.
local _, set, _ = body("Set", 0, false)
local set_died = count(set.Died)
local set_health = count(set.HealthChanged)
local set_state = count(set.StateChanged)
local _, hurt, _ = body("Hurt", 10, false)
local hurt_died = count(hurt.Died)
local _, pinned, _ = body("Pinned", 20, true)
local pinned_died = count(pinned.Died)
local _, walker, walker_root = body("Walker", 30, false)
local walked = count(walker.MoveToFinished)
local running = count(walker.Running)
local _, jumper, _ = body("Jumper", 40, false)
local jumper_state = count(jumper.StateChanged)
local jumping = count(jumper.Jumping)

task.wait(0.5)
set.Health = 0
hurt:TakeDamage(1000)
pinned.Health = 0
walker:MoveTo(Vector3.new(60, 1001, 0))
jumper:ChangeState(Enum.HumanoidStateType.Jumping)
jumper.Jump = true

-- Touches between parts moved by code.
local a = Instance.new("Part")
a.Anchored = true
a.Size = Vector3.new(4, 4, 4)
a.Position = Vector3.new(80, 1010, 0)
a.Parent = workspace
local b = Instance.new("Part")
b.Size = Vector3.new(4, 4, 4)
b.Position = Vector3.new(90, 1010, 0)
b.Anchored = true
b.Parent = workspace
local a_touched = count(a.Touched)
local a_ended = count(a.TouchEnded)
b.CFrame = a.CFrame
task.wait(0.2)
b.Position = Vector3.new(90, 1010, 0)

-- An explosion.
local target = Instance.new("Part")
target.Size = Vector3.new(2, 2, 2)
target.Position = Vector3.new(120, 1002, 0)
target.Parent = workspace
local blast = Instance.new("Explosion")
blast.Position = target.Position
local blast_hits = count(blast.Hit)
blast.Parent = workspace

-- A seat.
local seat = Instance.new("Seat")
seat.Anchored = true
seat.Position = Vector3.new(140, 1001, 0)
seat.Parent = workspace
local _, sitter, _ = body("Sitter", 140, false)
local seated = count(sitter.Seated)
seat:Sit(sitter)

-- Sounds.
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://10128760939"
sound.Parent = floor
local played = count(sound.Played)
local ended = count(sound.Ended)
local loaded = sound.IsLoaded or sound.Loaded:Wait() ~= nil
sound:Play()

-- Animations.
local animator = Instance.new("Animator")
animator.Parent = jumper
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://507770239"
local track = animator:LoadAnimation(animation)
local stopped = count(track.Stopped)
local track_ended = count(track.Ended)
local looped = count(track.DidLoop)
track.Looped = true
track:Play()
task.delay(1, function()
	track:Stop()
end)

-- A tween.
local tween = TweenService:Create(floor, TweenInfo.new(0.5), { Transparency = 0.5 })
local completed = count(tween.Completed)
tween:Play()

task.wait(10)

row("Humanoid.Health = 0, an unanchored root: Died", tostring(set_died()))
row("Humanoid.Health = 0: HealthChanged", tostring(set_health()))
row("Humanoid.Health = 0: StateChanged", tostring(set_state()))
row("Humanoid.Health = 0: GetState()", tostring(set:GetState()))
row("Humanoid:TakeDamage(1000), an unanchored root: Died", tostring(hurt_died()))
row("Humanoid.Health = 0, an anchored root: Died", tostring(pinned_died()))
row("Humanoid:MoveTo, 10 s later: MoveToFinished", tostring(walked()))
row("Humanoid:MoveTo, 10 s later: root moved, studs", string.format("%.1f", walker_root.Position.X - 30))
row("Humanoid:MoveTo: Running", tostring(running()))
row("Humanoid:ChangeState(Jumping): StateChanged", tostring(jumper_state()))
row("Humanoid:ChangeState(Jumping): Jumping", tostring(jumping()))
row("two anchored parts moved into each other by code: Touched", tostring(a_touched()))
row("the same, moved apart: TouchEnded", tostring(a_ended()))
row("Explosion.Hit", tostring(blast_hits()))
row("Seat:Sit: Humanoid.Seated", tostring(seated()))
row("Seat:Sit: Seat.Occupant set", tostring(seat.Occupant ~= nil))
row("Sound loaded", tostring(loaded))
row("Sound:Play: Played", tostring(played()))
row("Sound:Play, 10 s later: Ended", tostring(ended()))
row("Sound:Play, 10 s later: TimePosition", string.format("%.2f", sound.TimePosition))
row("AnimationTrack, looped, 1 s then Stop: DidLoop", tostring(looped()))
row("AnimationTrack:Stop: Stopped", tostring(stopped()))
row("AnimationTrack:Stop: Ended", tostring(track_ended()))
row("Tween of 0.5 s: Completed", tostring(completed()))
