-- b226 (hardlyardi/b226, MIT), as its documentation writes queries (docs/queries.md, docs/faq.md):
-- queries made once and walked with `entities(true)`, cached, and values written back with
-- `ecs.set`. A burning mob has Burning; a frozen one the Frozen tag. Changes to which components an
-- entity has wait until the query is done. `ecs.clear(id, true)` deletes an entity.
--!mount b2=hardlyardi_b226/src
local b2 = require(Packages.b2)

local ecs, Position, Velocity, Health, Burning, Frozen
local moving, burning
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = ecs.entity()
	ecs.set(e, Position, Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500))
	ecs.set(e, Velocity, Vector3.new(k % 7 - 3, 0, k % 5 - 2))
	ecs.set(e, Health, 20 + k % 80)
	if k % 4 == 0 then
		ecs.set(e, Burning, now + k % 10 / 10 + 0.5)
	end
	if k % 8 == 3 then
		ecs.add(e, Frozen)
	end
end

local function step(now: number, dt: number)
	for e, position, velocity in moving:entities(true) do
		local p = position + velocity * dt
		ecs.set(e, Position, p)
		if math.abs(p.X) > EDGE then
			ecs.set(e, Velocity, Vector3.new(-velocity.X, 0, velocity.Z))
		end
	end
	local ended, dead = {}, {}
	for e, health, ends in burning:entities(true) do
		local h = health - 1
		ecs.set(e, Health, h)
		if h <= 0 then
			table.insert(dead, e)
		elseif now >= ends then
			table.insert(ended, e)
		end
	end
	for _, e in ended do
		ecs.remove(e, Burning)
	end
	for _, e in dead do
		ecs.clear(e, true)
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	ecs = b2.ecs(false)
	Position, Velocity, Health, Burning, Frozen = ecs.component(), ecs.component(), ecs.component(), ecs.component(), ecs.component()
	moving = ecs.query(Position, Velocity):without(Frozen)
	burning = ecs.query(Health, Burning)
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
for _, p, h in ecs.query(Position, Health):entities() do
	count += 1
	total += h
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end
for _ in ecs.query(Burning):entities() do
	burnt += 1
end
report("b226", times, count, spawned, total, burnt, spot)
