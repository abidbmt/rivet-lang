-- Anatta (@rbxts/anatta 0.0.0-a-ts, kennethloeffler/anatta, MIT), as its documentation writes a
-- system: a mapper made once per query, whose `map` gives back each entity's new components
-- (World/Mapper.lua). Frozen mobs are left out with `without`. Changes to which components an
-- entity has wait until the map is done, as Mapper.lua asks. Its code requires the Luau `t` from
-- inside its own package folder, which @rbxts/t (a table holding t) is not: osyrisrblx/t is put there.
-- Its T module makes a default of each of Roblox's types as it loads, so it runs on Roblox only.
--!roblox-only
--!mount rbxts_include=npm/roblox-ts/package/include
--!mount node_modules/@rbxts/anatta=npm/anatta/package
--!mount node_modules/@rbxts/anatta/t=osyrisrblx_t/lib/init.lua
local TS = require(Packages.rbxts_include.RuntimeLib)
local Anatta = TS.import(Packages, Packages.node_modules["@rbxts"].anatta.out)
local T = Anatta.T

local Position = { name = "Position", type = T.Vector3 }
local Velocity = { name = "Velocity", type = T.Vector3 }
local Health = { name = "Health", type = T.number }
local Burning = { name = "Burning", type = T.number }
local Frozen = { name = "Frozen", type = T.boolean }
local registry, moving, burning
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local e = registry:createEntity()
	registry:addComponent(e, Position, Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500))
	registry:addComponent(e, Velocity, Vector3.new(k % 7 - 3, 0, k % 5 - 2))
	registry:addComponent(e, Health, 20 + k % 80)
	if k % 4 == 0 then
		registry:addComponent(e, Burning, now + k % 10 / 10 + 0.5)
	end
	if k % 8 == 3 then
		registry:addComponent(e, Frozen, true)
	end
end

local function step(now: number, dt: number)
	moving:map(function(_, position, velocity)
		local p = position + velocity * dt
		if math.abs(p.X) > EDGE then
			return p, Vector3.new(-velocity.X, 0, velocity.Z)
		end
		return p, velocity
	end)
	local ended, dead = {}, {}
	burning:map(function(e, health, ends)
		local h = health - 1
		if h <= 0 then
			table.insert(dead, e)
		elseif now >= ends then
			table.insert(ended, e)
		end
		return h, ends
	end)
	for _, e in ended do
		registry:removeComponent(e, Burning)
	end
	for _, e in dead do
		registry:destroyEntity(e)
	end
	for _ = 1, #dead do
		spawn(now)
	end
end

local times = {}
for run = 1, RUNS do
	local world = Anatta.createWorld(`swarm {run}`, { Position, Velocity, Health, Burning, Frozen })
	registry = world.registry
	moving = world:getMapper({ withAll = { Position, Velocity }, without = { Frozen } })
	burning = world:getMapper({ withAll = { Health, Burning } })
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
registry:each(function(e)
	if registry:entityHas(e, Position) then
		local p = registry:getComponent(e, Position)
		count += 1
		total += registry:getComponent(e, Health)
		if registry:entityHas(e, Burning) then
			burnt += 1
		end
		spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
	end
end)
report("anatta", times, count, spawned, total, burnt, spot)
