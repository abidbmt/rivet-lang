-- Stitch (@rbxts/stitch 1.0.5, sayhisam1/Stitch, MIT), as its README writes a query: components
-- registered by name, entities as tables, `createQuery():all(...):except(...):forEach`. A component
-- is frozen, so a change is `updateComponent` with the new value. Changes to which components an
-- entity has wait until the walk is done. Its error helper makes a BindableEvent as it loads, so it
-- runs on Roblox only.
--!roblox-only
--!mount rbxts_include=npm/roblox-ts/package/include
--!mount node_modules/@rbxts/stitch=npm/stitch/package
local TS = require(Packages.rbxts_include.RuntimeLib)
local World = TS.import(Packages, Packages.node_modules["@rbxts"].stitch.out).World

local world
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = {}
	world:addComponent("Position", e, { value = Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500) })
	world:addComponent("Velocity", e, { value = Vector3.new(k % 7 - 3, 0, k % 5 - 2) })
	world:addComponent("Health", e, { value = 20 + k % 80 })
	if k % 4 == 0 then
		world:addComponent("Burning", e, { ends = now + k % 10 / 10 + 0.5 })
	end
	if k % 8 == 3 then
		world:addComponent("Frozen", e, {})
	end
end

local function step(now: number, dt: number)
	world:createQuery():all("Position", "Velocity"):except("Frozen"):forEach(function(e, position, velocity)
		local p = position.value + velocity.value * dt
		world:updateComponent("Position", e, { value = p })
		if math.abs(p.X) > EDGE then
			local v = velocity.value
			world:updateComponent("Velocity", e, { value = Vector3.new(-v.X, 0, v.Z) })
		end
	end)
	local ended, dead = {}, {}
	world:createQuery():all("Health", "Burning"):forEach(function(e, health, burning)
		local h = health.value - 1
		world:updateComponent("Health", e, { value = h })
		if h <= 0 then
			table.insert(dead, e)
		elseif now >= burning.ends then
			table.insert(ended, e)
		end
	end)
	for _, e in ended do
		world:removeComponent("Burning", e)
	end
	for _, e in dead do
		for _, name in { "Position", "Velocity", "Health", "Burning", "Frozen" } do
			world:removeComponent(name, e)
		end
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for run = 1, RUNS do
	world = World.new(`swarm {run}`)
	for _, name in { "Position", "Velocity", "Health", "Burning", "Frozen" } do
		world:registerComponent({ name = name, defaults = {} })
	end
	spawned = 0
	for _ = 1, COUNT do
		spawn(0)
	end
	local now = 0
	local started = os.clock()
	for _ = 1, STEPS do
		now += 1 / 60
		step(now, 1 / 60)
	end
	table.insert(times, (os.clock() - started) / STEPS)
end

local count, total, burnt, spot = 0, 0, 0, 0
world:createQuery():all("Position", "Health"):forEach(function(e, position, health)
	local p = position.value
	count += 1
	total += health.value
	if world:getComponent("Burning", e) then
		burnt += 1
	end
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end)
report("stitch", times, count, spawned, total, burnt, spot)
