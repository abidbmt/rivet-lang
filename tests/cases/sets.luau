--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from sets.av at -O1. Edit the Anvil file, not this one.
local function anvil_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local function anvil_set_of(list: { any }): { [any]: true }
	local set = {}

	for _, v in list do
		set[v] = true
	end

	return set
end

local a: {any} = {name = "a", after = {}}
local b: {any} = {name = "b", after = {}}
b.after[a] = true
b.after[a] = true
print(anvil_map_len(b.after))
print(b.after[a] ~= nil)
print(a.after[b] ~= nil)
local seen: {any} = {["x"] = true, ["y"] = true}
seen["z"] = true
seen["x"] = nil
print(seen["x"] ~= nil)
print(anvil_map_len(seen))
local total: number = 0

for name: string, _ in seen do
	total = total + string.len(name)
end

print(total)
local words: {any} = {"a", "b", "a", "c"}
local unique: {any} = anvil_set_of(words)
print(anvil_map_len(unique))

for w: string, _ in table.clone(unique) do
	if w == "a" then
		unique[w] = nil
		unique["d"] = true
	end
end

print(unique["a"] ~= nil)
print(unique["d"] ~= nil)
table.clear(unique)
print(anvil_map_len(unique))
return nil
