-- pepecs (PepeElToro41/pepecs, MIT), a jecs-like ECS whose world is called with `.`: the same way as
-- jecs.luau here, cached queries walked by archetype with each column read and written directly (its
-- types.luau names query:archetypes and columns_map). A burning mob has Burning; a frozen one the
-- Frozen tag. Changes to which components an entity has wait until the query is done.
--!mount pepecs=PepeElToro41_pepecs/src
local pepecs = require(Packages.pepecs)

local world, Position, Velocity, Health, Burning, Frozen
local moving, burning
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = world.entity()
	world.set(e, Position, Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500))
	world.set(e, Velocity, Vector3.new(k % 7 - 3, 0, k % 5 - 2))
	world.set(e, Health, 20 + k % 80)
	if k % 4 == 0 then
		world.set(e, Burning, now + k % 10 / 10 + 0.5)
	end
	if k % 8 == 3 then
		world.add(e, Frozen)
	end
end

local function step(now: number, dt: number)
	for _, archetype in moving:archetypes() do
		local columns = archetype.columns_map
		local positions, velocities = columns[Position], columns[Velocity]
		for row = 1, #archetype.entities do
			local p = positions[row] + velocities[row] * dt
			positions[row] = p
			if math.abs(p.X) > EDGE then
				local v = velocities[row]
				velocities[row] = Vector3.new(-v.X, 0, v.Z)
			end
		end
	end
	local ended, dead = {}, {}
	for _, archetype in burning:archetypes() do
		local columns = archetype.columns_map
		local healths, ends, entities = columns[Health], columns[Burning], archetype.entities
		for row = 1, #entities do
			local h = healths[row] - 1
			healths[row] = h
			if h <= 0 then
				table.insert(dead, entities[row])
			elseif now >= ends[row] then
				table.insert(ended, entities[row])
			end
		end
	end
	for _, e in ended do
		world.remove(e, Burning)
	end
	for _, e in dead do
		world.delete(e)
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	world = pepecs.world()
	Position, Velocity, Health, Burning = world.component(), world.component(), world.component(), world.component()
	Frozen = world.entity()
	moving = world.query(Position, Velocity):without(Frozen):cached()
	burning = world.query(Health, Burning):cached()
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
for _, p, h in world.query(Position, Health) do
	count += 1
	total += h
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end
for _ in world.query(Burning) do
	burnt += 1
end
report("pepecs", times, count, spawned, total, burnt, spot)
