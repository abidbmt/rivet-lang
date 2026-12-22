--!stand-in frames.luau
-- Pain 47, rays: every library in the collection that casts a ray for a game (a gun that hits at
-- once, game 23's pebble, a line of sight), beside the same by hand and Anvil. Each version is a
-- file in hits/rays/; it hands this file
--   ray(from, to, shooter)   the first part met from `from` to `to`, and where, the shooter's body
--                            left out; nothing when nothing is met
-- Bodies are Roblox's R15 characters.
--
-- The checks, each from the shooter's root half a stud up, toward +Z, 90 studs:
--   body       a body 50 ahead
--   wall       a wall 20 ahead, the body behind it
--   area       an area bodies walk into (CanCollide false, CanQuery true) 15 ahead
--   passing    the same area, CanQuery false
--   nothing    nothing ahead
-- and the cost of one ray, 2,000 of each: one that meets a body 50 ahead, one that meets nothing.
-- `__only` names the versions to check, or is "cost" for the cost of every version in one task, or
-- "cost:" and names for theirs.
-- Built and run by research/bench/hits.sh rays.
local ONLY = __only
local world = require(Packages.Game.world)
local Y = world.Y

local names = {
	"by hand: Raycast",
	"Anvil",
	"tracer",
	"Nevermore Raycaster",
	"zycore",
	"zycore: rapidFire",
}
local files = {
	["by hand: Raycast"] = "by-hand",
	["Anvil"] = "anvil",
	["tracer"] = "tracer",
	["Nevermore Raycaster"] = "nevermore",
	["zycore"] = "zycore",
	["zycore: rapidFire"] = "zycore-rapid",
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

local versions = {}
local anvil_ok, anvil_err = pcall(require, Packages.Anvil)
if not anvil_ok then
	world.probe("Anvil", "the program loads", `no: {anvil_err}`)
end
for _, name in running do
	local ok, version = xpcall(function()
		return require(Packages.Game.rays[files[name]])(world, Packages)
	end, debug.traceback)
	if ok then
		versions[name] = version
	else
		world.probe(name, "loads", `no: {string.gsub(tostring(version), "\n", " / ")}`)
	end
end

-- One lane for all: a ray reads the world and changes nothing.
local base = Vector3.new(0, Y, 0)
local shooter = world.body(base)
shooter.Name = "Shooter"
world.stand(shooter, base, Vector3.new(0, 0, 1))
local from = (shooter:FindFirstChild("HumanoidRootPart") :: BasePart).Position + Vector3.new(0, 0.5, 0)
local to = from + Vector3.new(0, 0, 90)
local body = world.body(base + Vector3.new(0, 0, 50))
body.Name = "Target"
world.stand(body, base + Vector3.new(0, 0, 50), Vector3.new(0, 0, -1))

local function met(name: string, version, what: string)
	local ok, part, at = pcall(version.ray, from, to, shooter)
	if not ok then
		world.probe(name, what, `stops: {part}`)
		return
	end
	local answer = "nothing"
	if part then
		local owner = world.body_of(part)
		answer = `{if owner then `{owner.Name}'s {part.Name}` else part.Name}, {string.format("%.2f", at.Z - from.Z)} studs out`
	end
	world.probe(name, what, answer)
end

local function checks(name: string, version)
	met(name, version, "a body 50 out: met")
	local wall = world.solid(CFrame.new(base.X, Y + 5, 20), Vector3.new(12, 12, 1), "Wall")
	met(name, version, "a wall 20 out, the body behind it: met")
	wall:Destroy()
	local area = world.area(CFrame.new(base.X, Y + 5, 15), Vector3.new(12, 10, 4), "Area")
	met(name, version, "an area bodies walk into (CanQuery true), 15 out: met")
	area:Destroy()
	local passing = world.area(CFrame.new(base.X, Y + 5, 15), Vector3.new(12, 10, 4), "Passing", true)
	met(name, version, "the same area, CanQuery false: met")
	passing:Destroy()
	body.Parent = nil
	met(name, version, "nothing ahead: met")
	body.Parent = workspace
end

local N = 2000
local function costs(name: string, version)
	local times = {}
	for _ = 1, N do
		local t = os.clock()
		version.ray(from, to, shooter)
		table.insert(times, (os.clock() - t) * 1e6)
	end
	world.timed(name, "a ray that meets a body 50 out", world.median(times))
	body.Parent = nil
	table.clear(times)
	for _ = 1, N do
		local t = os.clock()
		version.ray(from, to, shooter)
		table.insert(times, (os.clock() - t) * 1e6)
	end
	world.timed(name, "a ray that meets nothing", world.median(times))
	body.Parent = workspace
end

local function loop()
	local t = os.clock()
	local x = 0
	for i = 1, 2e6 do
		x += i % 7
	end
	return (os.clock() - t) * 1e6, x
end

print(string.format("server | all | a fixed loop | %.2f us", (loop())))
for _, name in running do
	local version = versions[name]
	if version then
		local ok, err = xpcall(function()
			if cost then
				costs(name, version)
			else
				checks(name, version)
			end
		end, debug.traceback)
		if not ok then
			world.probe(name, "stops", (string.gsub(tostring(err), "\n", " / ")))
		end
	end
end
