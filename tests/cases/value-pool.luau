--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from value-pool.av at -O1. Edit the Anvil file, not this one.
local anvil_value_none = {}
local anvil_value_weak = {__mode = "v"}

local anvil_value_up = setmetatable({}, {__mode = "k"})

local function anvil_value_key(v: any): any
	if v == nil then
		return anvil_value_none
	end

	local kind = type(v)

	if kind == "number" and v ~= v then
		return string.pack("<d", v)
	elseif kind == "vector" and v ~= v then
		return string.pack("<ddd", v.X, v.Y, v.Z)
	end

	return v
end

local function anvil_value_find(pool: any, made: any, ...: any): any
	local n = select("#", ...)

	local row = pool

	for i = 1, n do
		local key = anvil_value_key((select(i, ...)))

		local found = row[key]

		if found == nil then
			found = if i == n then made else setmetatable({}, anvil_value_weak)

			row[key] = found

			if row ~= pool then
				anvil_value_up[found] = row
			end
		end

		row = found
	end

	return row
end

local anvil_pool_Cell = setmetatable({}, anvil_value_weak)

@native local function anvil_make_Cell(v1: any, v2: any): any
	local row = anvil_pool_Cell[v1]
	local made = row and row[v2]

	if made == nil then
		made = anvil_value_find(anvil_pool_Cell, {x = v1, y = v2}, v1, v2)
	end

	return made
end

local anvil_pool_Mark = setmetatable({}, anvil_value_weak)

@native local function anvil_make_Mark(v1: any, v2: any, v3: any): any
	local row = anvil_pool_Mark[v1]
	row = row and row[if v2 == nil then anvil_value_none else v2]
	local made = row and row[v3]

	if made == nil then
		made = anvil_value_find(anvil_pool_Mark, {at = v1, note = v2, size = v3}, v1, v2, v3)
	end

	return made
end

local kept: {any} = {}
local marks: {any} = {}

for i = 1, 200000 do
	local cell: {any} = anvil_make_Cell(i % 1000, i // 1000)

	if i % 997 == 0 then
		table.insert(kept, cell)
		marks[anvil_make_Mark(cell, nil, i / 2)] = i
	end
end

local same: number = 0
local found: number = 0

for _, cell: {any} in kept do
	local cell_x: number = cell.x
	local cell_y: number = cell.y

	if cell == anvil_make_Cell(cell_x, cell_y) then
		same += 1
	end

	local i: number = cell_y * 1000 + cell_x

	if marks[anvil_make_Mark(anvil_make_Cell(cell_x, cell_y), nil, i / 2)] == i then
		found += 1
	end
end

print(`{#kept} {same} {found}`)
local none: number = 0 / 0
local odd: {any} = anvil_make_Mark(anvil_make_Cell(1, 1), nil, none)
print(odd == anvil_make_Mark(anvil_make_Cell(1, 1), nil, none))
print(odd == anvil_make_Mark(anvil_make_Cell(1, 1), "", none))
print(anvil_make_Mark(anvil_make_Cell(1, 1), "", 0) == anvil_make_Mark(anvil_make_Cell(1, 1), "", -0))
print(anvil_make_Mark(anvil_make_Cell(1, 1), nil, 2) ~= anvil_make_Mark(anvil_make_Cell(1, 2), nil, 2))
return nil
