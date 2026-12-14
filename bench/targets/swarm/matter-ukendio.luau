-- Matter 0.8.4 as ukendio left it (ukendio/matter, MIT), as its documentation writes a system (docs/GettingStarted.md):
-- components are immutable, so a change inserts a new one; a query is walked with `for id, ... in`.
-- Only World and component are required, so Matter's debugger and loop, which need Roblox, stay out.
--!mount matter=ukendio_matter/lib
local World = require(Packages.matter.World)
local component = require(Packages.matter.component).newComponent

local Position, Velocity, Health, Burning, Frozen = component("Position"), component("Velocity"), component("Health"), component("Burning"), component("Frozen")
local world
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local id = world:spawn(
		Position({ value = Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500) }),
		Velocity({ value = Vector3.new(k % 7 - 3, 0, k % 5 - 2) }),
		Health({ value = 20 + k % 80 })
	)
	if k % 4 == 0 then
		world:insert(id, Burning({ ends = now + k % 10 / 10 + 0.5 }))
	end
	if k % 8 == 3 then
		world:insert(id, Frozen())
	end
end

local function step(now: number, dt: number)
	for id, position, velocity in world:query(Position, Velocity):without(Frozen) do
		local p = position.value + velocity.value * dt
		if math.abs(p.X) > EDGE then
			local v = velocity.value
			world:insert(id, Position({ value = p }), Velocity({ value = Vector3.new(-v.X, 0, v.Z) }))
		else
			world:insert(id, Position({ value = p }))
		end
	end
	local ended, dead = {}, {}
	for id, health, burning in world:query(Health, Burning) do
		local h = health.value - 1
		world:insert(id, Health({ value = h }))
		if h <= 0 then
			table.insert(dead, id)
		elseif now >= burning.ends then
			table.insert(ended, id)
		end
	end
	for _, id in ended do
		world:remove(id, Burning)
	end
	for _, id in dead do
		world:despawn(id)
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
for _, position, health in world:query(Position, Health) do
	local p = position.value
	count += 1
	total += health.value
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end
for _ in world:query(Burning) do
	burnt += 1
end
report("matter-ukendio", times, count, spawned, total, burnt, spot)
