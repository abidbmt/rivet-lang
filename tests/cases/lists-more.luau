--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from lists-more.av at -O1. Edit the Anvil file, not this one.
local function anvil_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local function anvil_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local names: {any} = {"Ana", "Bo", "Cy", "Di"}
local gone: string = anvil_list_remove(names, 2)
print(gone)
print(table.concat(names, ", "))
table.remove(names)
print(table.concat(names, " and "))
print(#names)
local none: {any} = {}
print("[" .. table.concat(none, ", ") .. "]")
local ages: {any} = {["Ana"] = 9, ["Bo"] = 12}
print(anvil_map_len(ages))
ages["Cy"] = 3
print(anvil_map_len(ages))
ages["Ana"] = nil
print(anvil_map_len(ages))
table.clear(ages)
print(anvil_map_len(ages))
local total: number = 0
local queue: {any} = {3, 1, 4}

while #queue > 0 do
	total = total + anvil_list_remove(queue, 1)
end

print(total)
print(anvil_list_remove(names, 5))
return nil
