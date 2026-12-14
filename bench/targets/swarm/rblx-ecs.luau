-- rblx-ecs (@rbxts/rblx-ecs 1.3.2, MIT), as its README's systems are written: it has no query, so
-- the game keeps its list of entities and a system reads each one's components with
-- `Component.get`, changing a value in place with `mutablyChange`. Its storage is the module's own,
-- so each run destroys the last run's entities first. A frozen mob has the Frozen tag.
--!mount rbxts_include=npm/roblox-ts/package/include
--!mount node_modules/@rbxts/rblx-ecs=npm/rblx-ecs/package
--!mount node_modules/@rbxts/rblx-object-utils=npm/rblx-object-utils/package
local TS = require(Packages.rbxts_include.RuntimeLib)
local ECS = TS.import(Packages, Packages.node_modules["@rbxts"]["rblx-ecs"].out).RblxECS
local Component, Entity, Tag = ECS.Component, ECS.Entity, ECS.Tag

local Position, Velocity, Health, Burning = Component.createStrictComponent(), Component.createStrictComponent(), Component.createStrictComponent(), Component.createStrictComponent()
local Frozen = Tag.createStrictTag()
local all = {}
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = Entity.createEntity()
	Component.add(e, Position, { value = Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500) })
	Component.add(e, Velocity, { value = Vector3.new(k % 7 - 3, 0, k % 5 - 2) })
	Component.add(e, Health, { value = 20 + k % 80 })
	if k % 4 == 0 then
		Component.add(e, Burning, { ends = now + k % 10 / 10 + 0.5 })
	end
	if k % 8 == 3 then
		Tag.add(e, Frozen)
	end
	table.insert(all, e)
end

local function step(now: number, dt: number)
	for _, e in all do
		if Tag.has(e, Frozen) then
			continue
		end
		local velocity = Component.get(e, Velocity)
		Component.mutablyChange(e, Position, function(position)
			local p = position.value + velocity.value * dt
			position.value = p
			if math.abs(p.X) > EDGE then
				local v = velocity.value
				Component.mutablyChange(e, Velocity, function(vel)
					vel.value = Vector3.new(-v.X, 0, v.Z)
					return true
				end)
			end
			return true
		end)
	end
	local dead = 0
	local kept = 0
	for i, e in all do
		local burning = Component.get(e, Burning)
		local alive = true
		if burning then
			local h = Component.get(e, Health).value - 1
			Component.mutablyChange(e, Health, function(health)
				health.value = h
				return true
			end)
			if h <= 0 then
				alive = false
			elseif now >= burning.ends then
				Component.remove(e, Burning)
			end
		end
		if alive then
			kept += 1
			all[kept] = e
		else
			dead += 1
			Entity.destroyEntity(e)
		end
	end
	for i = #all, kept + 1, -1 do
		all[i] = nil
	end
	for _ = 1, dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	for _, e in all do
		Entity.destroyEntity(e)
	end
	table.clear(all)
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
for _, e in all do
	local p = Component.get(e, Position).value
	count += 1
	total += Component.get(e, Health).value
	if Component.get(e, Burning) then
		burnt += 1
	end
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end
report("rblx-ecs", times, count, spawned, total, burnt, spot)
