--!stand-in frames.luau
-- Pain 47, hits: every melee hitbox library in the collection, on game 23's shove and a sword's
-- swing, beside the same by hand and Anvil. Each version is a file in hits/swings/, written as its
-- README writes it; it hands this file
--   swing(blade, swinger, hit)   hit(body) for each body the swing hits; gives { start, stop }
-- The blade is a 0.4 x 0.4 x 4 part in a Model in the swinger, with five DmgPoint attachments a
-- stud apart along it. A swing sweeps it through the half circle in front of the swinger, its
-- middle 3 studs out (from 1 to 5 studs), at the root's height. Versions that hit once when a
-- swing starts (Anvil's `players_near`, a box by hand) ask at the start. Bodies are Roblox's R15
-- characters moved by code, each a test player for Anvil.
--
-- The checks, one swinger and seven bodies:
--   slow       a swing of 12 frames (0.2 s): the five in front, 3.25 studs out at -60, -30, 0, 30
--              and 60 degrees, hit; the one 3 studs behind and the one 8 studs ahead not
--   fast       the same in 3 frames
--   again      two swings, one after the other: the one ahead is hit in each
--   moved      a body steps into the blade's path after the swing starts
-- and the cost: 24 bodies in a ring 3.25 studs around the swinger, a swing of 12 frames, its
-- frames and its start and stop.
-- `__only` names the versions to check, or is "cost" for the cost of every version in one task, or
-- "cost:" and names for theirs.
-- Built and run by research/bench/hits.sh swings.
local ONLY = __only
local world = require(Packages.Game.world)
local Y = world.Y

local names = {
	"by hand: a box in front",
	"Anvil",
	"RaycastHitbox",
	"ShapecastHitbox",
	"ClientCast",
	"Lunox",
}
local files = {
	["by hand: a box in front"] = "by-hand-box",
	["Anvil"] = "anvil",
	["RaycastHitbox"] = "raycasthitbox",
	["ShapecastHitbox"] = "shapecasthitbox",
	["ClientCast"] = "clientcast",
	["Lunox"] = "lunox",
}

local cost = ONLY ~= nil and string.sub(ONLY, 1, 4) == "cost"
local asked = if ONLY == nil or ONLY == "cost" then nil else string.split(if cost then string.sub(ONLY, 6) else ONLY, ",")
local running = {}
for _, name in names do
	if asked == nil or table.find(asked, name) then
		table.insert(running, name)
	end
end

local began = os.clock()
local section = "the start"
local function trace(done: string)
	section = `after {done}`
	print(string.format("trace | all | %s | %.1f s", done, os.clock() - began))
end

local versions = {}
__bench_players = world.players
local anvil_ok, anvil_err = pcall(require, Packages.Anvil)
__bench_players = nil
if not anvil_ok then
	world.probe("Anvil", "the program loads", `no: {anvil_err}`)
end
for _, name in running do
	local ok, version = xpcall(function()
		return require(Packages.Game.swings[files[name]])(world, Packages)
	end, debug.traceback)
	if ok then
		versions[name] = version
	else
		world.probe(name, "loads", `no: {string.gsub(tostring(version), "\n", " / ")}`)
	end
end
trace("loading")

-- Each version swings from its own spot, so no library sees another's bodies.
-- Bodies stand 3.25 studs out: a torso is a stud deep, so the blade's points 3 and 4 studs out
-- pass through it, not along its faces.
local OUT = 3.25
local function at(k: number): Vector3
	return Vector3.new(k * 60, Y, 0)
end

local function sword(swinger: Model): BasePart
	local model = Instance.new("Model")
	model.Name = "Sword"
	local blade = Instance.new("Part")
	blade.Name = "Blade"
	blade.Anchored = true
	blade.CanCollide = false
	blade.CanQuery = false
	blade.Size = Vector3.new(0.4, 0.4, 4)
	for z = -2, 2 do
		local point = Instance.new("Attachment")
		point.Name = "DmgPoint"
		point.Position = Vector3.new(0, 0, z)
		point.Parent = blade
	end
	blade.Parent = model
	model.PrimaryPart = blade
	model.Parent = swinger
	return blade
end

-- The blade at angle `a` (0 straight ahead, the swinger facing +Z), its middle 3 studs out.
local function hold(blade: BasePart, root: BasePart, a: number)
	local out = Vector3.new(math.sin(a), 0, math.cos(a))
	local middle = root.Position + out * 3
	blade.CFrame = CFrame.lookAt(middle, middle + out)
end

local function face(body: Model, toward: Vector3)
	local root = body:FindFirstChild("HumanoidRootPart") :: BasePart
	local feet = root.Position - Vector3.new(0, world.lift(body), 0)
	local flat = Vector3.new(toward.X, feet.Y, toward.Z)
	world.stand(body, feet, if (flat - feet).Magnitude > 0.01 then (flat - feet).Unit else nil)
end

-- The swing: `frames` frames from +90 to -90 degrees.
local function sweep(blade: BasePart, root: BasePart, frames: number, i: number)
	local a = math.pi / 2 - math.pi * (i - 1) / (frames - 1)
	hold(blade, root, a)
end

local function checks(name: string, version, k: number)
	local base = at(k)
	local swinger = world.body(base)
	world.stand(swinger, base, Vector3.new(0, 0, 1))
	world.player(swinger)
	local root = swinger:FindFirstChild("HumanoidRootPart") :: BasePart
	local blade = sword(swinger)
	hold(blade, root, math.pi / 2)
	local front = {}
	for _, degrees in { -60, -30, 0, 30, 60 } do
		local a = math.rad(degrees)
		local body = world.body(base + Vector3.new(math.sin(a), 0, math.cos(a)) * OUT)
		world.player(body)
		face(body, root.Position)
		table.insert(front, body)
	end
	local behind = world.body(base + Vector3.new(0, 0, -3))
	world.player(behind)
	face(behind, root.Position)
	local far = world.body(base + Vector3.new(0, 0, 8))
	world.player(far)
	face(far, root.Position)

	local hits = {}
	local function count(body)
		hits[body] = (hits[body] or 0) + 1
	end
	local ok, swing = pcall(version.swing, blade, swinger, count)
	if not ok then
		world.probe(name, "makes a hitbox", `stops: {swing}`)
		return
	end
	local function report(what: string)
		local n, most = 0, 0
		for _, body in front do
			if hits[body] then
				n += 1
			end
		end
		for _, c in hits do
			most = math.max(most, c)
		end
		world.probe(name, `{what}: of the five in front, hit`, n)
		world.probe(name, `{what}: behind, ahead out of reach, the swinger, hit`, `{hits[behind] or 0}, {hits[far] or 0}, {hits[swinger] or 0}`)
		world.probe(name, `{what}: the most hits on one body`, most)
	end
	local function swing_once(frames: number)
		local started = pcall(swing.start)
		if not started then
			return false
		end
		world.run(frames, function(i)
			sweep(blade, root, frames, i)
		end)
		world.run(2, function() end)
		pcall(swing.stop)
		hold(blade, root, math.pi / 2)
		world.run(2, function() end)
		return true
	end

	-- slow
	local ok1, err1 = pcall(swing_once, 12)
	if not ok1 then
		world.probe(name, "slow", `stops: {err1}`)
	end
	report("a swing of 12 frames")

	-- fast
	hits = {}
	pcall(swing_once, 3)
	report("a swing of 3 frames")

	-- again: two swings, the one straight ahead hit in each
	hits = {}
	pcall(swing_once, 12)
	pcall(swing_once, 12)
	world.probe(name, "two swings: hits on the one ahead", hits[front[3]] or 0)

	-- moved: one steps into the blade's path from out of reach, as it passes
	hits = {}
	local late = world.body(base + Vector3.new(-3.5, 0, 6))
	world.player(late)
	face(late, root.Position)
	pcall(swing.start)
	world.run(12, function(i)
		sweep(blade, root, 12, i)
		if i == 8 then
			world.stand(late, base + Vector3.new(math.sin(math.rad(-60)), 0, math.cos(math.rad(-60))) * OUT)
		end
	end)
	world.run(2, function() end)
	pcall(swing.stop)
	world.probe(name, "one that steps into the swing's path as it comes, hit", if hits[late] then "yes" else "no")
end

local FRAMES = 12
local function costs(name: string, version, k: number)
	local base = at(k)
	local swinger = world.body(base)
	world.stand(swinger, base, Vector3.new(0, 0, 1))
	world.player(swinger)
	local root = swinger:FindFirstChild("HumanoidRootPart") :: BasePart
	local blade = sword(swinger)
	hold(blade, root, math.pi / 2)
	for d = 0, 345, 15 do
		local a = math.rad(d)
		local body = world.body(base + Vector3.new(math.sin(a), 0, math.cos(a)) * OUT)
		world.player(body)
		face(body, root.Position)
	end
	local hits = 0
	local ok, swing = pcall(version.swing, blade, swinger, function()
		hits += 1
	end)
	if not ok then
		world.probe(name, "cost", `stops: {swing}`)
		return
	end
	local frames, starts, stops = {}, {}, {}
	for round = 1, 5 do
		local base_frames = world.frames(FRAMES, function(i)
			sweep(blade, root, FRAMES, i)
		end)
		local t = os.clock()
		swing.start()
		table.insert(starts, (os.clock() - t) * 1e6)
		local on = world.frames(FRAMES, function(i)
			sweep(blade, root, FRAMES, i)
		end)
		t = os.clock()
		swing.stop()
		table.insert(stops, (os.clock() - t) * 1e6)
		for i = 1, FRAMES do
			table.insert(frames, on[i] - world.median(base_frames))
		end
	end
	world.timed(name, "a swing's frame, 24 bodies around: middle", world.median(frames))
	world.timed(name, "a swing's frame, 24 bodies around: mean", world.mean(frames))
	world.timed(name, "a swing's start", world.median(starts))
	world.timed(name, "a swing's stop", world.median(stops))
	world.probe(name, "cost: hits in 5 swings", hits)
end

local function loop()
	local t = os.clock()
	local x = 0
	for i = 1, 2e6 do
		x += i % 7
	end
	return (os.clock() - t) * 1e6, x
end

local main = coroutine.running()
local finished = false
local function finish()
	if not finished then
		finished = true
		if coroutine.status(main) == "suspended" then
			task.spawn(main)
		end
	end
end
task.spawn(function()
	print(string.format("server | all | a fixed loop | %.2f us", (loop())))
	for k, name in running do
		local version = versions[name]
		if version then
			local ok, err = xpcall(function()
				if cost then
					costs(name, version, k)
				else
					checks(name, version, k)
				end
			end, debug.traceback)
			if not ok then
				world.probe(name, "stops", (string.gsub(tostring(err), "\n", " / ")))
			end
			trace(name)
		end
	end
	finish()
end)
task.delay(100, function()
	if not finished then
		print(`hits | all | stopped at 100 s, {section}`)
		finish()
	end
end)
if not finished then
	coroutine.yield()
end
