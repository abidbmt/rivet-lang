--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from for-map.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local ages: {any} = {["Ana"] = 31, ["Bo"] = 4}
local total: number = 0
local names: {any} = {}

for name: string, age: number in ages do
	total += age
	table.insert(names, name)
end

print(total)
print(#names)
local count: number = 0

for _, age: number in ages do
	if age > 10 then
		count += 1
	end
end

print(count)
local scores: {any} = {[1] = 10, [2] = 20, [3] = 30}

for id: number, score: number in table.clone(scores) do
	scores[id + 10] = score * 2
	scores[id] = nil
end

local left: number = 0

for id: number, score: number in scores do
	left += id + score
end

print(left)
print(rivet_map_len(scores))
local listeners: {any} = {[1] = {name = "a", heard = 0}, [2] = {name = "b", heard = 0}}

for _, l: {any} in listeners do
	l.heard += 1
end

local heard: number = 0

for _, l: {any} in listeners do
	heard = heard + l.heard
end

print(heard)
return nil
