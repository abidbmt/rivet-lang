--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from same.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local function next_(seed: number)
	return seed * 3 % 7
end

local carried: {any} = {}
local route: {any} = {"spawn", "cave"}
local seen: {any} = {}
local start: {any} = {x = 1, y = 2}
local walked: {any} = route
local lost: {any}? = nil
print(walked == route)
print(next(carried) == nil)
print(next(seen) == nil)
print(next(seen) == nil)
print((if lost ~= nil then #lost else nil) == 0)
local seed: number = 1

for _ = 1, 3 do
	seed = next_(seed)
	carried[`{seed}`] = `gem {seed}`
	seen[`{seed}`] = true
end

print(next(carried) == nil)
print(next(carried) ~= nil)
print(next(carried) ~= nil)
print(next(seen) ~= nil)
print(rivet_map_len(seen) == 3)
print(#route == 2 and route[1] == "spawn" and route[2] == "cave")
print(start.x == 1 and start.y == 2)
return nil
