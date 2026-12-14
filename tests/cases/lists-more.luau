--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from lists-more.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local names: {any} = {"Ana", "Bo", "Cy", "Di"}
local gone: string = rivet_list_remove(names, 2)
print(gone)
print(table.concat(names, ", "))
rivet_list_remove(names, #names)
print(table.concat(names, " and "))
print(#names)
local none: {any} = {}
print(`[{table.concat(none, ", ")}]`)
local ages: {any} = {["Ana"] = 9, ["Bo"] = 12}
print(rivet_map_len(ages))
ages["Cy"] = 3
print(rivet_map_len(ages))
ages["Ana"] = nil
print(rivet_map_len(ages))
table.clear(ages)
print(rivet_map_len(ages))
local total: number = 0
local queue: {any} = {3, 1, 4}

while #queue > 0 do
	total = total + rivet_list_remove(queue, 1)
end

print(total)
print(rivet_list_remove(names, 5))
return nil
