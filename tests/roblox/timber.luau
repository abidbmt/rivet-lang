-- Game 20, Timber, on real Roblox: Ava is a real R15 character, as Roblox
-- makes one, with its Animator and its Animate script. Her axe's chop loads
-- on her Animator and plays, its sounds inside her body and the tree, each
-- loaded from Roblox's library. With a log on her shoulder, her walk, run and
-- idle are the heavy ones, in her own Animate script, and her own come back
-- when the log is sawn, put down or gone.
-- tests/roblox/run.py builds and runs it.
local real = game

{{SERVERS}}

local CollectionService = real:GetService("CollectionService")

local function tidy()
	for _, d in workspace:GetChildren() do
		if d.Name == "Forest" or d.Name == "Ava" or d.Name == "Log" then
			d:Destroy()
		end
	end
end
tidy()

local function program(game, Instance, expose)
{{PROGRAM}}
end

local A = server()
-- An Animation goes to a real Animator's LoadAnimation, so it is made real,
-- not behind the stand-in's table.
local made = {
	new = function(class)
		if class == "Animation" or class == "Sound" then
			return RealInstance.new(class)
		end
		return A.Instance.new(class)
	end,
}
program(A.game, made, function() end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
local function wait_for(cond, limit)
	local started = os.clock()
	while not cond() and os.clock() - started < limit do
		task.wait(0.05)
	end
	return cond()
end

check("the forest grows", wait_for(function() return #CollectionService:GetTagged("Tree") == 18 end, 3))

-- Ava, as Roblox makes a character, standing on the moss.
local Players = real:GetService("Players")
local body = Players:CreateHumanoidModelFromDescription(RealInstance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
body.Name = "Ava"
local root = body.HumanoidRootPart
local humanoid = body.Humanoid
root.Anchored = true
body.Parent = workspace
local ava = A.player(9901, "Ava")
ava.Character = body
A.join(ava)
local animate = body:FindFirstChild("Animate")
check("her body has Roblox's Animate script, with its walk", animate ~= nil and animate.walk.WalkAnim.AnimationId ~= "")
local own = {
	walk = animate.walk.WalkAnim.AnimationId,
	run = animate.run.RunAnim.AnimationId,
	idle1 = animate.idle.Animation1.AnimationId,
	idle2 = animate.idle.Animation2.AnimationId,
}
local function stand(at)
	root.CFrame = CFrame.new(at + Vector3.new(0, 3, 0))
end
-- A press of an action the server hears pressed and no more, as her client
-- sends it: one call with nothing in it.
local function press(action)
	A.fire_raw("input Net." .. action, ava)
	task.wait(0.05)
end
local function playing(id)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	for _, t in (animator and animator:GetPlayingAnimationTracks() or {}) do
		if string.find(t.Animation.AnimationId, id, 1, true) then
			return t
		end
	end
	return nil
end
local function loaded(sound)
	return sound ~= nil and wait_for(function() return sound.IsLoaded end, 5) and sound.TimeLength > 0
end

-- A small tree, and Ava beside it.
local tree
for _, t in CollectionService:GetTagged("Tree") do
	if t:GetAttribute("size") == nil or t:GetAttribute("size") == 1 then
		tree = t
		break
	end
end
local foot = tree.Position - Vector3.new(0, tree.Size.X / 2, 0)
stand(foot + Vector3.new(3, 0, 0))
press("chop")
local chop = playing("522635514")
check("a swing plays the chop on her Animator", chop ~= nil and chop.Priority == Enum.AnimationPriority.Action)
check("which Roblox loads", chop ~= nil and wait_for(function() return chop.Length > 0 end, 5))
local swish = body:FindFirstChild("swish")
check("and a swish inside her body, from Roblox's library", swish ~= nil and swish:IsA("Sound") and loaded(swish))
check("as loud and as far as written", swish ~= nil and math.abs(swish.Volume - 0.6) < 1e-6 and swish.RollOffMaxDistance == 60)
task.wait(0.4)
check("the axe bites", tree:GetAttribute("hits") == 1)
local thunk = tree:FindFirstChild("thunk")
check("with a thunk inside the tree", thunk ~= nil and loaded(thunk))
local before = #humanoid.Animator:GetPlayingAnimationTracks()
task.wait(0.8)
press("chop")
-- No sound ends on a Luau execution task's server, so the first swish still
-- plays: the second is a copy beside it, as when swings come faster than a
-- swish lasts.
local swishes = {}
for _, s in body:GetChildren() do
	if s.Name == "swish" and s:IsA("Sound") and s.IsPlaying then
		table.insert(swishes, s)
	end
end
check("a second swish plays beside the first, both heard", #swishes == 2 and swishes[1] ~= swishes[2])
check("the copy loads from Roblox's library, as loud and as far", swishes[2] ~= nil and loaded(swishes[2]) and loaded(swishes[1]) and math.abs(swishes[2].Volume - 0.6) < 1e-6 and swishes[2].RollOffMaxDistance == 60)
task.wait(0.8)
press("chop")
task.wait(0.4)
check("each swing plays the same track again, loaded once", #humanoid.Animator:GetPlayingAnimationTracks() <= before + 1 and playing("522635514") == chop)
check("three swings fell it", not CollectionService:HasTag(tree, "Tree"))
check("it creaks", loaded(tree:FindFirstChild("creak")))
check("and lies as a log", wait_for(function() return CollectionService:HasTag(tree, "Log") end, 2))
check("with a crash", loaded(tree:FindFirstChild("crash")))

-- The log on her shoulder.
stand(tree.Position - Vector3.new(0, 1, 2))
press("lift")
check("she lifts it", wait_for(function() return tree:FindFirstChildOfClass("WeldConstraint") ~= nil end, 1) and not tree.Anchored)
local hold = playing("507768375")
check("held, looped, as an action", hold ~= nil and hold.Looped and hold.Priority == Enum.AnimationPriority.Action)
check("which Roblox loads too", hold ~= nil and wait_for(function() return hold.Length > 0 end, 5))
check("her walk is the heavy walk", animate.walk.WalkAnim.AnimationId == "rbxassetid://616168032")
check("her run and idle too", animate.run.RunAnim.AnimationId == "rbxassetid://616163682" and animate.idle.Animation1.AnimationId == "rbxassetid://616158929" and animate.idle:FindFirstChild("Animation2") == nil)
check("her other moves are her own", animate.jump.JumpAnim.AnimationId ~= "" and not string.find(animate.jump.JumpAnim.AnimationId, "6161", 1, true))
check("she walks slower", humanoid.WalkSpeed == 9)

-- At the mill it is sawn, and counts.
stand(Vector3.new(2, 0, 0))
press("lift")
check("at the mill the log is sawn", wait_for(function() return tree.Parent == nil end, 1))
local mill = workspace.Forest.Mill
check("with the saw's sound, in the mill", loaded(mill:FindFirstChild("saw")) and mill.saw.Playing)
check("and counts", wait_for(function() local b = A.last("synced_board", false) return b ~= nil and b[1].score == 1 end, 2))
check("the hold stops", not hold.IsPlaying)
check("her own walk, run and idle come back", animate.walk.WalkAnim.AnimationId == own.walk and animate.run.RunAnim.AnimationId == own.run)
check("both idles", animate.idle.Animation1.AnimationId == own.idle1 and animate.idle.Animation2.AnimationId == own.idle2)
check("and her speed", humanoid.WalkSpeed == 16)

-- A log put down in the woods.
local log = RealInstance.new("Part")
log.Name = "Log"
log.Size = Vector3.new(12, 2, 2)
log.Anchored = true
log.Position = Vector3.new(150, 1, 150)
log.Parent = workspace
CollectionService:AddTag(log, "Log")
stand(Vector3.new(150, 0, 152))
press("lift")
check("she lifts another", wait_for(function() return animate.walk.WalkAnim.AnimationId == "rbxassetid://616168032" end, 1))
stand(Vector3.new(160, 0, 170))
press("lift")
check("away from the mill she puts it down, where she stands", wait_for(function() return log.Anchored end, 1) and (log.Position - Vector3.new(160, 1, 167)).Magnitude < 1)
check("with a thud", loaded(log:FindFirstChild("drop")))
check("and walks as herself again", animate.walk.WalkAnim.AnimationId == own.walk and humanoid.WalkSpeed == 16)

-- Lifted again, and then her body goes, as when she dies or leaves: the log
-- is put down where it is.
press("lift")
check("she lifts it again", wait_for(function() return not log.Anchored end, 1))
body:Destroy()
check("when her body goes, the log lies where it was", wait_for(function() return log.Anchored end, 1) and log:FindFirstChildOfClass("WeldConstraint") == nil)

A.leave(ava)
tidy()
print(if failed == 0 then "all passed" else `{failed} failed`)
