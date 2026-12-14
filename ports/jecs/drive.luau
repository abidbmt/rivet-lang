-- The original's side of the jecs port: jecs as its authors wrote it (original/jecs.luau), driven through its own API.
-- tests/ports/jecs/query.rivet does the same work with the piece ported, and must print the same (expected.out).
-- N entities: every one has a position, every second a velocity, every third health. Each step moves what has
-- a velocity and wears down the health of what has none; each walk is hashed in the order it runs.
local jecs = require("./original/jecs")

local N = N or 300
local STEPS = STEPS or 4
local DT = 0.5

local world = jecs.world()
local Position = world:component()
local Velocity = world:component()
local Health = world:component()

for i = 1, N do
	local e = world:entity()
	world:set(e, Position, vector.create(i, 0, 0))
	if i % 2 == 0 then
		world:set(e, Velocity, vector.create(0, i % 7, 1))
	end
	if i % 3 == 0 then
		world:set(e, Health, 100 + i % 5)
	end
end

for _ = 1, STEPS do
	for e, p, v in world:query(Position, Velocity) do
		world:set(e, Position, p + v * DT)
	end
	for e, h in world:query(Health):without(Velocity) do
		world:set(e, Health, h - 1)
	end
end

local count, sum, digest = 0, 0, 0
for _, p in world:query(Position) do
	local x = p.x + p.y * 7 + p.z * 13
	count += 1
	sum += x
	digest = (digest * 31 + x) % 1000003
end
print("positions", count, sum)
print("their walk", digest)
count, sum, digest = 0, 0, 0
for _, h in world:query(Health) do
	count += 1
	sum += h
	digest = (digest * 31 + h) % 1000003
end
print("health", count, sum)
print("its walk", digest)
