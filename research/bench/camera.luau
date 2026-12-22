--!stand-in stand-in-players.luau stand-in-input.luau stand-in-camera.luau
-- Pain 42: the camera libraries in the collection, each beside Roblox's own camera, on one job:
-- a character walks a circle on a floor between walls while the player turns the mouse, and the
-- camera follows over the character's shoulder with the mouse locked (shift lock), the way a
-- third-person game asks for it. Roblox's own PlayerModule runs under every version, as in a game;
-- each version is a file in camera/ that sets its camera up for the job, the way its README does.
-- Built and run by research/bench/camera.sh on Roblox, one library a run.
local ONLY = ... or __only
local FRAMES = 60
local ROUNDS = 41
local Game = Packages.Game

for _, name in { "rbxts_include", "node_modules" } do
	local folder = Packages:FindFirstChild(name)
	if folder then
		anvil_bench.adopt(name, folder)
	end
end
anvil_bench.adopt("Packages", Packages)

-- Each version by its file in camera/. The first job is the shoulder camera; first person and a
-- shake are jobs of their own, each beside Roblox's camera doing the same.
local versions = {
	["nothing"] = "nothing",
	["Roblox's camera"] = "roblox",
	["Roblox's camera, shift lock"] = "roblox-shiftlock",
	["by hand, shift lock on Roblox's camera"] = "by-hand",
	["ShiftUnlocked"] = "shiftunlocked",
	["cmove"] = "cmove",
	["Roblox's camera, first person"] = "roblox-first-person",
	["camera-shaker"] = "camera-shaker",
	["Nevermore camera stack"] = "nevermore",
}
local version = versions[ONLY] or error(`camera.luau: no library {ONLY}`)

-- How fast this machine runs Luau: a fixed loop, the middle of 21 (input-merge.py sorts runs by it).
do
	local times = {}
	for round = 1, 21 do
		local t0 = os.clock()
		local list = table.create(2000)
		for i = 1, 2000 do
			list[i] = i * 2
		end
		local sum = 0
		for i = 1, 2000 do
			sum += list[i]
		end
		times[round] = os.clock() - t0
	end
	table.sort(times)
	print(string.format("server | %s | a fixed loop | %.2f us", ONLY, times[11] * 1e6))
end

local function probe(what: string, answer: any)
	print(`probe | {ONLY} | {what} | {answer}`)
end

-- The place: a floor, and walls the camera must not see through as the character walks past.
local floor = Instance.new("Part")
floor.Name = "Floor"
floor.Anchored = true
floor.Size = Vector3.new(400, 2, 400)
floor.CFrame = CFrame.new(0, -1, 0)
floor.Parent = workspace
for i = 1, 8 do
	local angle = i * math.pi / 4
	local wall = Instance.new("Part")
	wall.Name = "Wall"
	wall.Anchored = true
	wall.Size = Vector3.new(12, 14, 1)
	wall.CFrame = CFrame.new(math.cos(angle) * 30, 7, math.sin(angle) * 30) * CFrame.Angles(0, -angle, 0)
	wall.Parent = workspace
end

-- Where the character stands on frame n: walking a circle of 24 studs, a step a frame. The bench
-- moves it; which way it faces is the camera's to turn, as shift lock does.
local RADIUS = 24
local function spot(n: number): Vector3
	local angle = n / 120
	return Vector3.new(math.cos(angle) * RADIUS, 3, math.sin(angle) * RADIUS)
end

local player, rig = anvil_bench.camera_player("Ada", 1, CFrame.lookAt(spot(0), spot(1)))
local humanoid = rig:FindFirstChildOfClass("Humanoid")
local root = rig:FindFirstChild("HumanoidRootPart")
local camera = workspace.CurrentCamera
probe("the place's StarterPlayer", `CameraMode {player.CameraMode.Name}, EnableMouseLockOption {player.DevEnableMouseLock}, zoom {player.CameraMinZoomDistance} to {player.CameraMaxZoomDistance}`)
probe("a character", `{#rig:GetChildren()} parts and scripts, Animate: {rig:FindFirstChild("Animate") ~= nil}`)
do
	local joints = {}
	for _, part in rig:GetDescendants() do
		if part:IsA("JointInstance") or part:IsA("AnimationConstraint") then
			joints[part.ClassName] = (joints[part.ClassName] or 0) + 1
		end
	end
	local said = {}
	for class, count in joints do
		table.insert(said, `{count} {class}`)
	end
	table.sort(said)
	probe("a character's joints", table.concat(said, ", "))
end

-- Roblox's PlayerModule, started once by the version when its job calls for it.
local player_module = nil
local function start_player_module()
	if player_module == nil then
		player_module = require(Packages.PlayerModule)
	end
	return player_module
end

local ctx = {
	Packages = Packages,
	player = player,
	character = rig,
	humanoid = humanoid,
	camera = camera,
	start_player_module = start_player_module,
	key = anvil_bench.key,
	frame = anvil_bench.frame,
	setting = anvil_bench.setting,
}

local frame_n = 0
local function frame()
	frame_n += 1
	root.CFrame = root.CFrame.Rotation + spot(frame_n)
	anvil_bench.mouse_move(4, 0)
	anvil_bench.frame(1 / 60)
end

-- Roblox's own events are deferred: a camera's CameraType or workspace's CurrentCamera, changed,
-- reaches Roblox's camera only when the script yields, as at the end of a client's frame. So the
-- bench yields after the setup, in the warm-up, and between rounds, outside the timing.
local t0 = os.clock()
local job = require(Game[version])(ctx)
if job ~= false then
	start_player_module()
end
local setup = os.clock() - t0
task.wait()
for n = 1, 120 do
	frame()
	if n % 30 == 0 then
		task.wait()
	end
end

-- What the player sees after the warm-up: the camera's kind, how far it is from the head, where the
-- head is across the view (over the right shoulder puts it left of the middle), and the mouse.
local function seen()
	local camera = workspace.CurrentCamera
	local head = rig:FindFirstChild("Head")
	local across = camera.CFrame:PointToObjectSpace(head.Position)
	return string.format(
		"%s, %.1f studs from the head, the head %.2f studs %s of the middle, mouse %s",
		tostring(camera.CameraType.Name),
		(camera.CFrame.Position - head.Position).Magnitude,
		math.abs(across.X),
		if across.X < 0 then "left" else "right",
		anvil_bench_uis.MouseBehavior.Name
	)
end
probe("the camera", seen())

local times = {}
for round = 1, ROUNDS do
	local t = os.clock()
	for _ = 1, FRAMES do
		frame()
	end
	times[round] = (os.clock() - t) / FRAMES
	task.wait()
end
table.sort(times)
probe("the camera after", seen())
print(string.format("time | %s | a frame | %.2f us", ONLY, times[math.ceil(ROUNDS / 2)] * 1e6))
print(string.format("time | %s | setup, once | %.0f us", ONLY, setup * 1e6))
