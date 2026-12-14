-- AlloyECS (LithHash/AlloyECS, MIT), as its README writes it: views walked with `forEach`, values
-- written back with `assign`, frozen mobs left out with `exclude`. Changes to which components an
-- entity has wait until the walk is done.
--!mount AlloyECS=LithHash_AlloyECS/src
local AlloyECS = require(Packages.AlloyECS)

local world, Position, Velocity, Health, Burning, Frozen
local moving, burning
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = world:entity()
	world:assign(e, Position, Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500))
	world:assign(e, Velocity, Vector3.new(k % 7 - 3, 0, k % 5 - 2))
	world:assign(e, Health, 20 + k % 80)
	if k % 4 == 0 then
		world:assign(e, Burning, now + k % 10 / 10 + 0.5)
	end
	if k % 8 == 3 then
		world:attach(e, Frozen)
	end
end

local function step(now: number, dt: number)
	moving:forEach(function(e, position, velocity)
		local p = position + velocity * dt
		world:assign(e, Position, p)
		if math.abs(p.X) > EDGE then
			world:assign(e, Velocity, Vector3.new(-velocity.X, 0, velocity.Z))
		end
	end)
	local ended, dead = {}, {}
	burning:forEach(function(e, health, ends)
		local h = health - 1
		world:assign(e, Health, h)
		if h <= 0 then
			table.insert(dead, e)
		elseif now >= ends then
			table.insert(ended, e)
		end
	end)
	for _, e in ended do
		world:remove(e, Burning)
	end
	for _, e in dead do
		world:destroy(e)
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	world = AlloyECS.world()
	Position, Velocity, Health, Burning, Frozen = world:component(), world:component(), world:component(), world:component(), world:tag()
	moving = world:view(Position, Velocity):exclude(Frozen)
	burning = world:view(Health, Burning)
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
world:view(Position, Health):forEach(function(_, p, h)
	count += 1
	total += h
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end)
world:view(Burning):forEach(function()
	burnt += 1
end)
report("alloyecs", times, count, spawned, total, burnt, spot)
