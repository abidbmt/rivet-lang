--!stand-in frames.luau
-- Pain 47, areas: every zone library in the collection, on game 23's areas (Summit: the crown,
-- the lava, the springs, the pool), beside the same by hand two ways and Anvil. Each version is a
-- file in hits/zones/, written as its README writes it; it hands this file
--   watch(part, bodies, came, went)   came(body) when a body comes into the part, went(body) when
--                                     it leaves; gives what stops it
-- Bodies are Roblox's R15 characters, moved by code (a Luau execution task runs no physics, so
-- Touched never fires there). Each is a test player too, for Anvil and playerzone, which track
-- players alone.
--
-- The checks, each on a fresh part, one body, frames of 1/60 s:
--   pad        standing on a 12 x 1 x 12 pad for 30 frames, then 30 studs away for 30
--   walk       walking through a 12 x 10 x 12 area at 16 studs a second: where it came and left;
--              and again with the area CanQuery off, so rays pass it
--   dash       through a 2-stud-thick area in one frame (a dash, a fall, a lag spike), the root's
--              speed what physics would give it: 1,200 studs a second
--   put        the same move by code, with no speed, as a teleport moves a body
--   turned     the area turned 45 degrees: a body inside its box but outside the area, then in
--   lift       a 6 x 1 x 6 lift rising 6 studs a second with a body on it, for 1 s
--   gone       a body in the area destroyed
--   dead       a body in the area whose Humanoid's Health goes to 0
-- and the cost, 24 bodies walking about for 120 frames each:
--   one area   one 12 x 10 x 12 area in their midst
--   100 pads   a 10 x 10 grid of 12 x 1 x 12 pads under them, each watched on its own; and what
--              is left a frame once they are stopped
-- `__only` names the versions to check, or is "cost" for the cost of every version in one task, or
-- "cost:" and names for theirs.
-- Built and run by research/bench/hits.sh zones.
local ONLY = __only
local RunService = game:GetService("RunService")
local world = require(Packages.Game.world)
local Y = world.Y

local names = {
	"by hand: the root in the box",
	"by hand: GetPartBoundsInBox",
	"Anvil",
	"ZonePlus",
	"QuickZone",
	"SimplerZone",
	"region",
	"volume3",
	"playerzone",
	"Nevermore PartTouchingCalculator",
	"RotatedRegion3",
	"fast-rotated-region3",
}
local files = {
	["by hand: the root in the box"] = "by-hand-point",
	["by hand: GetPartBoundsInBox"] = "by-hand-query",
	["Anvil"] = "anvil",
	["ZonePlus"] = "zoneplus",
	["QuickZone"] = "quickzone",
	["SimplerZone"] = "simplerzone",
	["region"] = "region",
	["volume3"] = "volume3",
	["playerzone"] = "playerzone",
	["Nevermore PartTouchingCalculator"] = "nevermore",
	["RotatedRegion3"] = "rotated-region3",
	["fast-rotated-region3"] = "fast-rotated-region3",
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
__bench_players = world.players
local anvil_ok, anvil_err = pcall(require, Packages.Anvil)
__bench_players = nil
for _, name in running do
	local ok, version = xpcall(function()
		return require(Packages.Game.zones[files[name]])(world, Packages)
	end, debug.traceback)
	if ok then
		versions[name] = version
	else
		world.probe(name, "loads", `no: {string.gsub(tostring(version), "\n", " / ")}`)
	end
end
if not anvil_ok then
	world.probe("Anvil", "the program loads", `no: {anvil_err}`)
end
trace("loading")

-- The bodies: 24, each a test player too, joining after the libraries load, as players join a
-- server whose scripts have run.
local bodies = {}
for i = 1, 24 do
	local body = world.body(Vector3.new(300 + i * 6, Y, 300))
	world.player(body)
	table.insert(bodies, body)
end
local AWAY = Vector3.new(0, Y, 300)
local function away(body: Model)
	world.stand(body, AWAY + Vector3.new(table.find(bodies, body) * 6, 0, 0))
end
trace("24 bodies")

-- Every check: the body's comings and goings, with the frame each came on.
local function check(name: string, version, what: string, part: BasePart, body: Model, frames: number, step: (number) -> ())
	local events = {}
	local frame = 0
	local ok, stop = pcall(version.watch, part, { body }, function(b)
		if b == body then
			table.insert(events, { "came", frame })
		end
	end, function(b)
		if b == body then
			table.insert(events, { "went", frame })
		end
	end)
	if not ok then
		world.probe(name, what, `stops: {stop}`)
		part:Destroy()
		return nil
	end
	local stepped, err = pcall(world.run, frames, function(i)
		frame = i
		step(i)
	end)
	if not stepped then
		world.probe(name, what, `stops: {err}`)
	end
	-- What the stop itself sends is not counted.
	frame = -1
	pcall(stop)
	part:Destroy()
	return events
end

local function first(events, kind: string, after: number?): number?
	for _, e in events do
		if e[1] == kind and e[2] >= (after or 0) and e[2] >= 0 then
			return e[2]
		end
	end
	return nil
end

local function count(events, kind: string): number
	local n = 0
	for _, e in events do
		if e[1] == kind and e[2] >= 0 then
			n += 1
		end
	end
	return n
end

local function frames_after(at: number?, start: number): string
	if at == nil then
		return "never"
	end
	return `{at - start} frames`
end

local function checks(name: string, version)
	local body = bodies[1]

	-- pad
	away(body)
	local pad = world.area(CFrame.new(0, Y, 0), Vector3.new(12, 1, 12), "Pad")
	local e = check(name, version, "pad", pad, body, 75, function(i)
		if i == 11 then
			world.stand(body, Vector3.new(0, Y + 0.5, 0))
		elseif i == 41 then
			away(body)
		end
	end)
	if e then
		local came = first(e, "came", 11)
		world.probe(name, "pad: standing on it, came", frames_after(came, 11))
		world.probe(name, "pad: 30 studs away, left", frames_after(first(e, "went", 41), 41))
		world.probe(name, "pad: comings, goings", `{count(e, "came")}, {count(e, "went")}`)
	end

	-- walk: x from -20 to 20, a quarter stud a frame; where it came and left
	local walk = world.area(CFrame.new(0, Y + 5, 0), Vector3.new(12, 10, 12), "Walk")
	local xs = {}
	e = check(name, version, "walk", walk, body, 175, function(i)
		local x = -20 + (i - 1) * 0.25
		xs[i] = x
		world.stand(body, Vector3.new(math.min(x, 20), Y, 0), Vector3.new(1, 0, 0))
	end)
	if e then
		local came, went = first(e, "came"), first(e, "went")
		world.probe(name, "walk: came at x, left at x (the area is -6 to 6)", `{if came then string.format("%.2f", xs[came]) else "never"}, {if went then string.format("%.2f", xs[went]) else "never"}`)
		world.probe(name, "walk: comings, goings", `{count(e, "came")}, {count(e, "went")}`)
	end

	-- the same walk through an area that rays pass (CanQuery off)
	local passing = world.area(CFrame.new(0, Y + 5, 0), Vector3.new(12, 10, 12), "Passing", true)
	e = check(name, version, "rays pass", passing, body, 175, function(i)
		world.stand(body, Vector3.new(math.min(-20 + (i - 1) * 0.25, 20), Y, 0), Vector3.new(1, 0, 0))
	end)
	if e then
		world.probe(name, "walk, through an area rays pass (CanQuery off): came", if first(e, "came") then "yes" else "no")
	end

	-- dash: 20 studs in one frame, at the speed that takes it there, as physics would move it
	local root = body:FindFirstChild("HumanoidRootPart") :: BasePart
	local thin = world.area(CFrame.new(0, Y + 5, 0), Vector3.new(2, 10, 12), "Dash")
	world.stand(body, Vector3.new(-10, Y, 0))
	e = check(name, version, "dash", thin, body, 30, function(i)
		if i == 11 then
			root.AssemblyLinearVelocity = Vector3.new(1200, 0, 0)
			world.stand(body, Vector3.new(10, Y, 0))
		elseif i == 12 then
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end)
	root.AssemblyLinearVelocity = Vector3.zero
	if e then
		world.probe(name, "dash: through 2 studs in one frame, came", if first(e, "came") then "yes" else "no")
		world.probe(name, "dash: came, went", `{frames_after(first(e, "came"), 11)}, {frames_after(first(e, "went"), 11)}`)
	end

	-- put: the same 20 studs by code, with no speed, as a teleport moves a body
	local past = world.area(CFrame.new(0, Y + 5, 0), Vector3.new(2, 10, 12), "Put")
	world.stand(body, Vector3.new(-10, Y, 0))
	e = check(name, version, "put", past, body, 30, function(i)
		if i == 11 then
			world.stand(body, Vector3.new(10, Y, 0))
		end
	end)
	if e then
		world.probe(name, "put past it by code, no speed: came", if first(e, "came") then "yes" else "no")
	end

	-- turned: the area's corner pokes out of its box at (5.5, 5.5); (3, 3) is inside
	local turned = world.area(CFrame.new(0, Y + 5, 0) * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(12, 10, 12), "Turned")
	world.stand(body, Vector3.new(5.5, Y, 5.5))
	e = check(name, version, "turned", turned, body, 50, function(i)
		if i == 26 then
			world.stand(body, Vector3.new(3, Y, 3))
		end
	end)
	if e then
		world.probe(name, "turned: outside the area, inside its box, came", if first(e, "came") and first(e, "came") < 26 then "yes" else "no")
		world.probe(name, "turned: inside, came", if first(e, "came", 26) or (first(e, "came") and not first(e, "went")) then "yes" else "no")
	end

	-- lift: rising 0.1 stud a frame, the body on it
	local lift = world.area(CFrame.new(0, Y, 0), Vector3.new(6, 1, 6), "Lift")
	world.stand(body, Vector3.new(0, Y + 0.5, 0))
	e = check(name, version, "lift", lift, body, 70, function(i)
		if i > 10 then
			local h = (i - 10) * 0.1
			lift.CFrame = CFrame.new(0, Y + h, 0)
			world.stand(body, Vector3.new(0, Y + h + 0.5, 0))
		end
	end)
	if e then
		local came = first(e, "came")
		local went = first(e, "went")
		world.probe(name, "lift: on it, came; left while still on it", `{if came then "yes" else "no"}; {if went then `at frame {went}, {string.format("%.1f", (went - 10) * 0.1)} studs up` else "no"}`)
	end

	-- gone
	local gone_body = world.body(Vector3.new(0, Y, 0))
	world.player(gone_body)
	local room = world.area(CFrame.new(0, Y + 5, 0), Vector3.new(12, 10, 12), "Gone")
	e = check(name, version, "gone", room, gone_body, 40, function(i)
		if i == 20 then
			gone_body:Destroy()
		end
	end)
	if e then
		world.probe(name, "gone: in it, came; destroyed, left", `{if first(e, "came") then "yes" else "no"}; {frames_after(first(e, "went", 20), 20)}`)
	end

	-- dead
	local dead_body = world.body(Vector3.new(0, Y, 0))
	world.player(dead_body)
	local room2 = world.area(CFrame.new(0, Y + 5, 0), Vector3.new(12, 10, 12), "Dead")
	e = check(name, version, "dead", room2, dead_body, 40, function(i)
		if i == 20 then
			(dead_body:FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
		end
	end)
	if e then
		world.probe(name, "dead: in it, came; Health 0, left", `{if first(e, "came") then "yes" else "no"}; {frames_after(first(e, "went", 20), 20)}`)
	end
	dead_body:Destroy()
	away(body)
end

-- The cost: 24 bodies walking about a 120 x 120 square, each on its own circle.
local function wander(n: number)
	for k, body in bodies do
		local t = n / 60 * 0.3 + k
		world.stand(body, Vector3.new(math.cos(t * (1 + k % 3)) * 50, Y + 0.5, math.sin(t * (1 + k % 5)) * 50), nil)
	end
end

local FRAMES = 120
local function costs(name: string, version)
	local base = world.frames(FRAMES, wander)
	local area = world.area(CFrame.new(0, Y + 5, 0), Vector3.new(12, 10, 12), "Cost")
	local comings = 0
	local ok, stop = pcall(version.watch, area, bodies, function()
		comings += 1
	end, function() end)
	if not ok then
		world.probe(name, "cost: one area", `stops: {stop}`)
		area:Destroy()
		return
	end
	world.frames(10, wander)
	local one = world.frames(FRAMES, wander)
	pcall(stop)
	area:Destroy()
	world.timed(name, "a frame, one area and 24 bodies: middle", world.median(one) - world.median(base))
	world.timed(name, "a frame, one area and 24 bodies: mean", world.mean(one) - world.mean(base))
	world.probe(name, "one area: comings", comings)

	world.frames(10, wander)
	base = world.frames(FRAMES, wander)
	local pads, stops = {}, {}
	for gx = 0, 9 do
		for gz = 0, 9 do
			local pad = world.area(CFrame.new(-54 + gx * 12, Y, -54 + gz * 12), Vector3.new(11.5, 1, 11.5), "Pad")
			table.insert(pads, pad)
		end
	end
	comings = 0
	local made = os.clock()
	for _, pad in pads do
		local done, s = pcall(version.watch, pad, bodies, function()
			comings += 1
		end, function() end)
		if done then
			table.insert(stops, s)
		end
	end
	world.timed(name, "100 pads watched: setting up", (os.clock() - made) * 1e6)
	world.frames(10, wander)
	local watched = world.frames(FRAMES, wander)
	for _, s in stops do
		pcall(s)
	end
	for _, pad in pads do
		pad:Destroy()
	end
	world.frames(10, wander)
	local after = world.frames(FRAMES, wander)
	world.timed(name, "a frame, 100 pads and 24 bodies: middle", world.median(watched) - world.median(base))
	world.timed(name, "a frame, 100 pads and 24 bodies: mean", world.mean(watched) - world.mean(base))
	world.timed(name, "a frame after the 100 are stopped: mean", world.mean(after) - world.mean(base))
	world.probe(name, "100 pads: comings", comings)
end

-- A fixed loop, for the server's speed (input-merge.py).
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
