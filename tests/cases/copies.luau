--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from copies.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local a: {any} = {pos = 5, jump = 0, goal = "Walking", goal_1 = false, goal_2 = false, tags = {}}
a.goal, a.goal_1, a.goal_2 = "Hitting", 1, 4
local b: {any} = table.clone(a)
b.jump = 3
b.pos = 9
table.insert(b.tags, "shared")
print(`{a.jump} {b.jump} {a.pos} {b.pos} {#a.tags}`)
local _1 = b.goal

if _1 == "Walking" then
	print("walking")
else
	local at, power = b.goal_1, b.goal_2
	print(`{at} {power}`)
end

local xs: {any} = {1, 2, 3}
local ys: {any} = table.clone(xs)
table.insert(ys, 4)
print(`{#xs} {#ys}`)
local m: {any} = {["a"] = 1}
local n: {any} = table.clone(m)
n["b"] = 2
print(`{rivet_map_len(m)} {rivet_map_len(n)}`)
local s: {any} = {[1] = true, [2] = true}
local t: {any} = table.clone(s)
t[3] = true
print(`{rivet_map_len(s)} {rivet_map_len(t)}`)
return nil
