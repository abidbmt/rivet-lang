--!stand-in frames.luau
-- Pain 47, shots: every projectile library in the collection, on a gun's bullet and game 23's
-- pebble, beside the same by hand and Anvil. Each version is a file in hits/shots/, written as its
-- README writes it; it hands this file
--   fire(from, speed, gravity, shooter, landed)   a shot from `from` at `speed` (a Vector3),
--       falling `gravity` studs a second each second, the shooter's body left out, 300 studs at
--       most where the library has a reach; landed(part, at, body) once, when it meets a part,
--       or, with no part, when it ends where the library ends it: `body` the Model with a
--       Humanoid the part is in
-- and, for the cost, ends(): what stops every shot still flying.
-- Bodies are Roblox's R15 characters, moved by code; each version shoots down its own lane.
--
-- The checks, each from the shooter's root, half a stud up (as game 23 throws):
--   slow       100 studs a second, no drop, at a body 40 studs ahead: met, when, where
--   fast       1,000 studs a second (16.7 a frame), no drop, at a body 60 ahead
--   drop       100 studs a second, level, workspace.Gravity, 5 studs over a floor: where it lands
--              beside where it should, 100 * sqrt(2 * 5 / g) studs out
--   wall       a 1-stud wall 20 ahead, a body behind it at 30: met the wall, at 19.5
--   trigger    an area 15 ahead that bodies walk into (CanCollide false, CanQuery true), a body
--              behind it at 30: stopped at the area, or went through
--   nothing    nothing ahead, no drop: when it ended, and how far it went
--   crossing   a body walking across the lane 30 ahead, there when the shot comes
-- and the cost: 10 shots a frame for 2 s at 300 studs a second, with drop, into a backstop 300
-- studs out, so about 600 fly at once: a frame's work, and a fire's.
-- `__only` names the versions to check, or is "cost" for the cost of every version in one task, or
-- "cost:" and names for theirs.
-- Built and run by research/bench/hits.sh shots.
local ONLY = __only
local world = require(Packages.Game.world)
local Y = world.Y
local G = workspace.Gravity

local names = {
	"by hand: a ray each frame",
	"Anvil",
	"FastCast",
	"nextcast",
	"FastCast2",
	"flashcast",
	"Vetra",
	"EasyBullet",
	"projectile",
	"projectile-cast",
}
local files = {
	["by hand: a ray each frame"] = "by-hand",
	["Anvil"] = "anvil",
	["FastCast"] = "fastcast",
	["nextcast"] = "nextcast",
	["FastCast2"] = "fastcast2",
	["flashcast"] = "flashcast",
	["Vetra"] = "vetra",
	["EasyBullet"] = "easybullet",
	["projectile"] = "projectile",
	["projectile-cast"] = "projectile-cast",
}

local cost = ONLY ~= nil and string.sub(ONLY, 1, 4) == "cost"
local asked = if ONLY == nil or ONLY == "cost" then nil else string.split(if cost then string.sub(ONLY, 6) else ONLY, ",")
local running = {}
for _, name in names do
	if asked == nil or table.find(asked, name) then
		table.insert(running, name)
	end
end

-- What compiled roblox-ts finds in ReplicatedStorage, where roblox-ts puts it.
for _, folder in { "rbxts_include", "node_modules" } do
	if Packages:FindFirstChild(folder) then
		Packages[folder].Parent = game:GetService("ReplicatedStorage")
	end
end

local began = os.clock()
local section = "the start"
local function trace(done: string)
	section = `after {done}`
	print(string.format("trace | all | %s | %.1f s", done, os.clock() - began))
end

local versions = {}
local anvil_ok, anvil_err = pcall(require, Packages.Anvil)
if not anvil_ok then
	world.probe("Anvil", "the program loads", `no: {anvil_err}`)
end
for _, name in running do
	local ok, version = xpcall(function()
		return require(Packages.Game.shots[files[name]])(world, Packages)
	end, debug.traceback)
	if ok then
		versions[name] = version
	else
		world.probe(name, "loads", `no: {string.gsub(tostring(version), "\n", " / ")}`)
	end
end
trace("loading")

-- Each version's lane, 60 studs from the next, shooting toward +Z.
local function lane(k: number): Vector3
	return Vector3.new(k * 60, Y, 0)
end

local function root_of(body: Model): BasePart
	return body:FindFirstChild("HumanoidRootPart") :: BasePart
end

-- One shot: what it met and on which frame, or nil once `frames` pass.
local function shoot(version, shooter: Model, speed: Vector3, gravity: number, frames: number, each: ((number) -> ())?)
	local from = root_of(shooter).Position + Vector3.new(0, 0.5, 0)
	local frame = 0
	local got = nil
	local count = 0
	local ok, err = pcall(version.fire, from, speed, gravity, shooter, function(part, at, body)
		count += 1
		if got == nil then
			got = { part = part, body = body, at = at, frame = frame }
		end
	end)
	if not ok then
		return nil, `stops: {err}`
	end
	world.run(frames, function(i)
		frame = i
		if each then
			each(i)
		end
	end)
	return got, count, from
end

local function where(got, from: Vector3): string
	if got == nil then
		return "never"
	end
	local what = if got.body then got.body.Name elseif got.part then got.part.Name else "nothing, ended"
	local z = if got.at then string.format("%.2f", got.at.Z - from.Z) else "?"
	return `{what}, frame {got.frame}, {z} studs out`
end

local function checks(name: string, version, k: number)
	local base = lane(k)
	local shooter = world.body(base)
	shooter.Name = "Shooter"
	world.stand(shooter, base, Vector3.new(0, 0, 1))
	local function target(z: number, label: string): Model
		local body = world.body(base + Vector3.new(0, 0, z))
		body.Name = label
		world.stand(body, base + Vector3.new(0, 0, z), Vector3.new(0, 0, -1))
		return body
	end

	-- slow
	local body = target(40, "Target")
	local got, count, from = shoot(version, shooter, Vector3.new(0, 0, 100), 0, 40)
	if type(count) == "string" then
		world.probe(name, "slow", count)
	else
		world.probe(name, "slow, 100 studs a second at a body 40 out: met", where(got, from))
		world.probe(name, "slow: times it said it landed", count)
	end
	body:Destroy()

	-- fast
	body = target(60, "Target")
	got, count, from = shoot(version, shooter, Vector3.new(0, 0, 1000), 0, 20)
	if type(count) ~= "string" then
		world.probe(name, "fast, 1,000 studs a second at a body 60 out: met", where(got, from))
	end
	body:Destroy()

	-- drop: the floor's top 5 studs under the muzzle
	local muzzle = root_of(shooter).Position + Vector3.new(0, 0.5, 0)
	local floor = world.solid(CFrame.new(base.X, muzzle.Y - 5.5, 100), Vector3.new(20, 1, 200), "Floor")
	got, count, from = shoot(version, shooter, Vector3.new(0, 0, 100), G, 40)
	if type(count) ~= "string" then
		local should = 100 * math.sqrt(2 * 5 / G)
		world.probe(name, `drop, 100 studs a second over a floor 5 down: landed (should: {string.format("%.2f", should)} studs out)`, where(got, from))
	end
	floor:Destroy()

	-- wall
	local wall = world.solid(CFrame.new(base.X, Y + 5, base.Z + 20), Vector3.new(12, 12, 1), "Wall")
	body = target(30, "Target")
	got, count, from = shoot(version, shooter, Vector3.new(0, 0, 100), 0, 40)
	if type(count) ~= "string" then
		world.probe(name, "wall 20 out, a body behind it: met", where(got, from))
	end
	wall:Destroy()

	-- trigger
	local trigger = world.area(CFrame.new(base.X, Y + 5, base.Z + 15), Vector3.new(12, 10, 4), "Trigger")
	got, count, from = shoot(version, shooter, Vector3.new(0, 0, 100), 0, 40)
	if type(count) ~= "string" then
		world.probe(name, "an area bodies walk into, 15 out, a body behind it: met", where(got, from))
	end
	trigger:Destroy()
	body:Destroy()

	-- nothing ahead: 400 frames at 100 studs a second is 667 studs
	got, count, from = shoot(version, shooter, Vector3.new(0, 0, 100), 0, 400)
	if type(count) ~= "string" then
		world.probe(name, "nothing ahead: ended", if got then where(got, from) else "not in 400 frames")
	end

	-- crossing: walking +X at 16 studs a second, on the line 0.3 s after the shot
	local walker = target(30, "Walker")
	local start = base + Vector3.new(-16 * 0.3, 0, 30)
	world.stand(walker, start, Vector3.new(1, 0, 0))
	got, count, from = shoot(version, shooter, Vector3.new(0, 0, 100), 0, 40, function(i)
		world.stand(walker, start + Vector3.new(16 * i / 60, 0, 0), Vector3.new(1, 0, 0))
	end)
	if type(count) ~= "string" then
		world.probe(name, "a body walking across, on the line as the shot comes: met", where(got, from))
	end
	walker:Destroy()
	shooter:Destroy()
end

local FRAMES = 120
local function costs(name: string, version, k: number)
	local base = lane(k)
	local shooter = world.body(base)
	world.stand(shooter, base, Vector3.new(0, 0, 1))
	local backstop = world.solid(CFrame.new(base.X, Y - 100, 300), Vector3.new(60, 400, 2), "Backstop")
	local muzzle = root_of(shooter).Position + Vector3.new(0, 0.5, 0)
	local random = Random.new(k)
	local fired, landed, fires = 0, 0, {}
	local function landed_one()
		landed += 1
	end
	local base_frames = world.frames(FRAMES)
	local frames = world.frames(FRAMES, function(i)
		for _ = 1, 10 do
			local speed = Vector3.new(random:NextNumber(-20, 20), random:NextNumber(-10, 30), 300)
			local t = os.clock()
			version.fire(muzzle, speed, G, shooter, landed_one)
			table.insert(fires, (os.clock() - t) * 1e6)
			fired += 1
		end
	end)
	local steady = {}
	for i = 61, FRAMES do
		table.insert(steady, frames[i] - world.median(base_frames))
	end
	world.timed(name, "a frame with about 600 shots flying: middle", world.median(steady))
	world.timed(name, "a frame with about 600 shots flying: mean", world.mean(steady))
	world.timed(name, "a fire", world.median(fires))
	-- Those still flying land on the backstop within a second.
	world.run(90, function() end)
	world.probe(name, "cost: fired, said landed", `{fired}, {landed}`)
	if version.ends then
		pcall(version.ends)
	end
	backstop:Destroy()
	shooter:Destroy()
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
task.delay(110, function()
	if not finished then
		print(`hits | all | stopped at 110 s, {section}`)
		finish()
	end
end)
if not finished then
	coroutine.yield()
end
