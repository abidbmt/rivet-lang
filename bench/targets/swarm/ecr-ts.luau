-- ecr-ts (@rbxts/ecr 0.9.0-ts.0, ReturnedTrue/ecr-ts, MIT), a fork of ecr for roblox-ts: its fastest way, as ecr.luau here, groups, which keep the components they own
-- aligned so their values are walked as plain lists (docs/tut/groups.md, "Perfect SoA"). A frozen
-- mob has no Velocity, so it is outside the moving group; a burning one has Burning.
--!mount ecr=npm/ecr/package/src/ecr.luau
local ecr = require(Packages.ecr).default

local Position, Velocity, Health, Burning = ecr.component(), ecr.component(), ecr.component(), ecr.component()
local registry
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local id = registry:create()
	registry:set(id, Position, Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500))
	if k % 8 ~= 3 then
		registry:set(id, Velocity, Vector3.new(k % 7 - 3, 0, k % 5 - 2))
	end
	registry:set(id, Health, 20 + k % 80)
	if k % 4 == 0 then
		registry:set(id, Burning, now + k % 10 / 10 + 0.5)
	end
end

local function step(now: number, dt: number)
	local n = #registry:group(Position, Velocity)
	local positions, velocities = registry:storage(Position).values, registry:storage(Velocity).values
	for i = 1, n do
		local p = positions[i] + velocities[i] * dt
		positions[i] = p
		if math.abs(p.X) > EDGE then
			local v = velocities[i]
			velocities[i] = Vector3.new(-v.X, 0, v.Z)
		end
	end
	n = #registry:group(Health, Burning)
	local pool = registry:storage(Health)
	local healths, ends, entities = pool.values, registry:storage(Burning).values, pool.entities
	local ended, dead = {}, {}
	for i = 1, n do
		local h = healths[i] - 1
		healths[i] = h
		if h <= 0 then
			table.insert(dead, buffer.readu32(entities, (i - 1) * 4))
		elseif now >= ends[i] then
			table.insert(ended, buffer.readu32(entities, (i - 1) * 4))
		end
	end
	for _, id in ended do
		registry:remove(id, Burning)
	end
	for _, id in dead do
		registry:destroy(id)
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	registry = ecr.registry()
	registry:group(Position, Velocity)
	registry:group(Health, Burning)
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
for _, p, h in registry:view(Position, Health) do
	count += 1
	total += h
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end
for _ in registry:view(Burning) do
	burnt += 1
end
report("ecr-ts", times, count, spawned, total, burnt, spot)
