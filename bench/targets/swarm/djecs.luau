-- djecs (@rbxts/djecs 0.1.0, Apache-2.0), an early copy of jecs: queries walked with `for e, ... in`
-- and values written back with `world:set`, as its README does. It has no way to leave a component
-- out of a query, so a frozen mob has no Velocity. Changes to which components an entity has wait
-- until the query is done.
--!mount djecs=npm/djecs/package/lib
local jecs = require(Packages.djecs)

local world, Position, Velocity, Health, Burning
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = world:entity()
	world:set(e, Position, Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500))
	if k % 8 ~= 3 then
		world:set(e, Velocity, Vector3.new(k % 7 - 3, 0, k % 5 - 2))
	end
	world:set(e, Health, 20 + k % 80)
	if k % 4 == 0 then
		world:set(e, Burning, now + k % 10 / 10 + 0.5)
	end
end

local function step(now: number, dt: number)
	for e, position, velocity in world:query(Position, Velocity) do
		local p = position + velocity * dt
		world:set(e, Position, p)
		if math.abs(p.X) > EDGE then
			world:set(e, Velocity, Vector3.new(-velocity.X, 0, velocity.Z))
		end
	end
	local ended, dead = {}, {}
	for e, health, ends in world:query(Health, Burning) do
		local h = health - 1
		world:set(e, Health, h)
		if h <= 0 then
			table.insert(dead, e)
		elseif now >= ends then
			table.insert(ended, e)
		end
	end
	for _, e in ended do
		world:remove(e, Burning)
	end
	for _, e in dead do
		world:delete(e)
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	world = jecs.World.new()
	Position, Velocity, Health, Burning = world:component(), world:component(), world:component(), world:component()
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
for _, p, h in world:query(Position, Health) do
	count += 1
	total += h
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end
for _ in world:query(Burning) do
	burnt += 1
end
report("djecs", times, count, spawned, total, burnt, spot)
