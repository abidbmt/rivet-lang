-- ecs-lite (@rbxts/ecs-lite 2.0.0, MIT), a roblox-ts ECS with no documentation but its types: a
-- component is an object kept by its class, so a step changes the object it is given; queries are
-- walked with `forEachTyped`. It has no way to leave a component out of a query, so a frozen mob
-- has no Velocity. Changes to which components an entity has wait until the walk is done.
--!mount rbxts_include=npm/roblox-ts/package/include
--!mount node_modules/@rbxts/ecs-lite=npm/ecs-lite/package
local TS = require(Packages.rbxts_include.RuntimeLib)
local World = TS.import(Packages, Packages.node_modules["@rbxts"]["ecs-lite"].out).World

local Position, Velocity, Health, Burning = {}, {}, {}, {}
local world
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = world:createEntity()
	world:addComponent(e, Position, { value = Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500) })
	if k % 8 ~= 3 then
		world:addComponent(e, Velocity, { value = Vector3.new(k % 7 - 3, 0, k % 5 - 2) })
	end
	world:addComponent(e, Health, { value = 20 + k % 80 })
	if k % 4 == 0 then
		world:addComponent(e, Burning, { ends = now + k % 10 / 10 + 0.5 })
	end
end

local function step(now: number, dt: number)
	world:query(Position, Velocity):forEachTyped(function(_, position, velocity)
		local p = position.value + velocity.value * dt
		position.value = p
		if math.abs(p.X) > EDGE then
			local v = velocity.value
			velocity.value = Vector3.new(-v.X, 0, v.Z)
		end
	end)
	local ended, dead = {}, {}
	world:query(Health, Burning):forEachTyped(function(e, health, burning)
		local h = health.value - 1
		health.value = h
		if h <= 0 then
			table.insert(dead, e)
		elseif now >= burning.ends then
			table.insert(ended, e)
		end
	end)
	for _, e in ended do
		world:removeComponent(e, Burning)
	end
	for _, e in dead do
		world:destroyEntity(e)
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	world = World.new()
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
world:query(Position, Health):forEachTyped(function(_, position, health)
	local p = position.value
	count += 1
	total += health.value
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end)
burnt = world:query(Burning):count()
report("ecs-lite", times, count, spawned, total, burnt, spot)
