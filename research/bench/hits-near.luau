--!stand-in frames.luau
-- Pain 47, who is near: every library in the collection that finds what is around a point,
-- beside the same by hand two ways and Anvil, on game 23's shove (the players within 3.5 studs of
-- a point 3 studs in front of the one who shoves) and game 8's blast. Each version is a file in
-- hits/near/; it hands this file
--   step()                     once a frame, after the bodies move (an index moves its entries)
--   near(at, reach, except)    the players around `at` within `reach`, not `except`
-- Players are the bench's test players, whose characters are Roblox's R15 bodies.
--
-- The checks, players in a row on +X, the first the one asking:
--   row        players 2, 4, 6, 8 and 12 studs out; within 7 of the first: who, in what order
--   arm        one whose root is 4.2 studs from the point and whose arm is within 3.5
--   dead       one within reach whose Humanoid's Health is 0
--   gone       one within reach whose character was destroyed this frame
-- and the cost, 50 players walking about a 100 x 100 square, 120 frames: each frame every player
-- asks for those within 10 studs of a point 3 in front of them (a shove each, all at once), the
-- frame's work with the index moved; and one ask alone.
-- `__only` names the versions to check, or is "cost" for the cost of every version in one task, or
-- "cost:" and names for theirs.
-- Built and run by research/bench/hits.sh near.
local ONLY = __only
local world = require(Packages.Game.world)
local Y = world.Y

local names = {
	"by hand: a loop over the players",
	"by hand: GetPartBoundsInRadius",
	"Anvil",
	"OctoTree",
	"Nevermore Octree",
	"octree",
	"HashGrid",
	"Bolt",
	"citrate",
}
local files = {
	["by hand: a loop over the players"] = "by-hand-loop",
	["by hand: GetPartBoundsInRadius"] = "by-hand-query",
	["Anvil"] = "anvil",
	["OctoTree"] = "octotree",
	["Nevermore Octree"] = "nevermore-octree",
	["octree"] = "rbxts-octree",
	["HashGrid"] = "hashgrid",
	["Bolt"] = "bolt",
	["citrate"] = "citrate",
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

-- Anvil's program reads the players as it loads; these are the bench's.
__bench_players = world.players
local versions = {}
local anvil_ok, anvil_err = pcall(require, Packages.Anvil)
if not anvil_ok then
	world.probe("Anvil", "the program loads", `no: {anvil_err}`)
end
for _, name in running do
	local ok, version = xpcall(function()
		return require(Packages.Game.near[files[name]])(world, Packages)
	end, debug.traceback)
	if ok then
		versions[name] = version
	else
		world.probe(name, "loads", `no: {string.gsub(tostring(version), "\n", " / ")}`)
	end
end
trace("loading")

local function join(at: Vector3, name: string)
	local body = world.body(at)
	body.Name = name
	world.stand(body, at, Vector3.new(1, 0, 0))
	return world.player(body), body
end

local leave = world.leave

local function names_of(found): string
	local out = {}
	for _, player in found do
		table.insert(out, player.Name)
	end
	return if #out > 0 then table.concat(out, ", ") else "nobody"
end

local function step(version)
	if version.step then
		version.step()
	end
end

local function checks(name: string, version, k: number)
	local base = Vector3.new(k * 100, Y, 0)
	local me = join(base, "Me")
	local row = {}
	for _, d in { 12, 4, 8, 2, 6 } do
		local player = join(base + Vector3.new(d, 0, 0), `At{d}`)
		table.insert(row, player)
	end
	step(version)
	local ok, found = pcall(version.near, base, 7, me)
	world.probe(name, "row at 2, 4, 6, 8, 12; within 7: who, in order", if ok then names_of(found) else `stops: {found}`)

	-- arm: a body turned side-on, its root 4.2 from the point, its arm reaching past 3.5
	local point = base + Vector3.new(0, 0, 30)
	local side, side_body = join(point + Vector3.new(4.2, 0, 0), "SideOn")
	world.stand(side_body, point + Vector3.new(4.2, 0, 0), Vector3.new(0, 0, 1))
	step(version)
	ok, found = pcall(version.near, point, 3.5, me)
	world.probe(name, "root 4.2 out, an arm within 3.5: found", if ok then names_of(found) else `stops: {found}`)
	leave(side)

	-- dead
	local dead, dead_body = join(base + Vector3.new(0, 0, 60), "Dead")
	;(dead_body:FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	step(version)
	ok, found = pcall(version.near, base + Vector3.new(0, 0, 60), 5, me)
	world.probe(name, "Health 0 within reach: found", if ok then names_of(found) else `stops: {found}`)
	leave(dead)

	-- gone: the index moved, then the character destroyed before the ask
	local gone, gone_body = join(base + Vector3.new(0, 0, 90), "Gone")
	step(version)
	gone_body:Destroy()
	gone.Character = nil
	ok, found = pcall(version.near, base + Vector3.new(0, 0, 90), 5, me)
	world.probe(name, "character destroyed since the index moved: found", if ok then names_of(found) else `stops: {found}`)
	leave(gone)

	leave(me)
	for _, player in row do
		leave(player)
	end
end

local FRAMES = 120
local function costs(name: string, version, k: number)
	local base = Vector3.new(k * 200, Y, 1000)
	local players, bodies = {}, {}
	for i = 1, 50 do
		local player, body = join(base + Vector3.new(i, 0, 0), `P{i}`)
		table.insert(players, player)
		table.insert(bodies, body)
	end
	local function wander(n: number)
		for i, body in bodies do
			local t = n / 60 * 0.3 + i
			world.stand(body, base + Vector3.new(math.cos(t * (1 + i % 3)) * 50, 0, math.sin(t * (1 + i % 5)) * 50), nil)
		end
	end
	local found = 0
	-- A frame: the index moved and 50 asks, timed in a Heartbeat handler of their own.
	local times = {}
	local RunService = game:GetService("RunService")
	local n = 0
	local done = false
	local connection
	connection = RunService.Heartbeat:Connect(function()
		n += 1
		wander(n)
		local t = os.clock()
		step(version)
		for i, body in bodies do
			local root = body:FindFirstChild("HumanoidRootPart") :: BasePart
			found += #version.near(root.Position + root.CFrame.LookVector * 3, 10, players[i])
		end
		table.insert(times, (os.clock() - t) * 1e6)
		if #times >= FRAMES then
			connection:Disconnect()
			done = true
		end
	end)
	while not done do
		RunService.Heartbeat:Wait()
	end
	world.timed(name, "a frame: the index moved, 50 asks, 50 players: middle", world.median(times))
	world.timed(name, "a frame: the index moved, 50 asks, 50 players: mean", world.mean(times))
	local one = {}
	for _ = 1, 500 do
		local t = os.clock()
		version.near(base, 10, players[1])
		table.insert(one, (os.clock() - t) * 1e6)
	end
	world.timed(name, "one ask, 50 players", world.median(one))
	world.probe(name, "cost: found in all", found)
	for _, player in players do
		leave(player)
	end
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
