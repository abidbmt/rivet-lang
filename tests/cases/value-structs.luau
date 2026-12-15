--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from value-structs.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local rivet_quote

do
	local escapes = {["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t", ['"'] = '\\"', ["\\"] = "\\\\", ["{"] = "\\{"}

	function rivet_quote(text: string): string
		local escaped = string.gsub(text, '[%c"\\{]', function(c: string): string
			return escapes[c] or string.format("\\%03d", string.byte(c))
		end)

		return `"{escaped}"`
	end
end

local rivet_value_none = {}
local rivet_value_weak = {__mode = "v"}

local rivet_value_up = setmetatable({}, {__mode = "k"})

local function rivet_value_key(v: any): any
	if v == nil then
		return rivet_value_none
	end

	local kind = type(v)

	if kind == "number" and v ~= v then
		return string.pack("<d", v)
	elseif kind == "vector" and v ~= v then
		return string.pack("<ddd", v.X, v.Y, v.Z)
	end

	return v
end

local function rivet_value_find(pool: any, made: any, ...: any): any
	local n = select("#", ...)

	local row = pool

	for i = 1, n do
		local key = rivet_value_key((select(i, ...)))

		local found = row[key]

		if found == nil then
			found = if i == n then made else setmetatable({}, rivet_value_weak)

			row[key] = found

			if row ~= pool then
				rivet_value_up[found] = row
			end
		end

		row = found
	end

	return row
end

local rivet_pool_Cell = setmetatable({}, rivet_value_weak)

local function rivet_make_Cell(v1: any, v2: any): any
	local row = rivet_pool_Cell[v1]
	local made = row and row[v2]

	if made == nil then
		made = rivet_value_find(rivet_pool_Cell, {x = v1, y = v2}, v1, v2)
	end

	return made
end

local rivet_pool_Spot = setmetatable({}, rivet_value_weak)

local function rivet_make_Spot(v1: any, v2: any, v3: any, v4: any, v5: any, v6: any): any
	local row = rivet_pool_Spot[v1]
	row = row and row[v2]
	row = row and row[v3]
	row = row and row[if v4 == nil then rivet_value_none else v4]
	row = row and row[v5]
	local made = row and row[v6]

	if made == nil then
		made = rivet_value_find(rivet_pool_Spot, {cell = v1, side = v2, name = v3, note = v4, open = v5, height = v6}, v1, v2, v3, v4, v5, v6)
	end

	return made
end

local rivet_pool_Label = setmetatable({}, rivet_value_weak)

local function rivet_make_Label(v1: any): any
	local made = rivet_pool_Label[v1]

	if made == nil then
		made = rivet_value_find(rivet_pool_Label, {text = v1}, v1)
	end

	return made
end

local rivet_pool_Pair = setmetatable({}, rivet_value_weak)

local function rivet_make_Pair(v1: any, v2: any): any
	local row = rivet_pool_Pair[v1]
	local made = row and row[v2]

	if made == nil then
		made = rivet_value_find(rivet_pool_Pair, {left = v1, right = v2}, v1, v2)
	end

	return made
end

local Cell_5_5 = rivet_make_Cell(5, 5)
local Cell_3_0 = rivet_make_Cell(3, 0)
local rivet_show_Cell, rivet_show_Side, rivet_show_string

local function rivet_show_Spot(value: {any})
	return `Spot(cell: {rivet_show_Cell(value.cell)}, side: {rivet_show_Side(value.side)}, name: {rivet_quote(value.name)}, note: {rivet_show_string(value.note)}, open: {value.open}, height: {value.height})`
end

function rivet_show_Cell(value: {any})
	return `Cell(x: {value.x}, y: {value.y})`
end

function rivet_show_Side(value: number)
	if value == 0 then
		return "Red"
	else
		return "Blue"
	end
end

function rivet_show_string(value: string?)
	return if value ~= nil then rivet_quote(value) else "nil"
end

@native local function rivet_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, rivet_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function Cell_right(self: {any})
	return rivet_make_Cell(self.x + 1, self.y)
end

local a: {any} = rivet_make_Cell(1, 2)
local b: {any} = rivet_make_Cell(1, 2)
print(a == b)
print(a ~= rivet_make_Cell(2, 1))
print(Cell_right(a) == rivet_make_Cell(2, 2))
print(rivet_make_Cell(0, -0) == rivet_make_Cell(0, 0))
local owners: {any} = {}
owners[a] = "Ana"
owners[rivet_make_Cell(3, 3)] = "Bo"
owners[rivet_make_Cell(1, 2)] = "Cy"
print(owners[b] or "nobody")
print(owners[rivet_make_Cell(9, 9)] or "nobody")
print(rivet_map_len(owners))
local seen: {any} = {[a] = true, [b] = true, [rivet_make_Cell(0, 0)] = true}
print(rivet_map_len(seen))
print(seen[rivet_make_Cell(0, 0)] ~= nil)
local path: {any} = {a, rivet_make_Cell(5, 5)}
print(table.find(path, rivet_make_Cell(5, 5)) ~= nil)
local _2
local _3 = nil

for _, c: {any} in path do
	if c == Cell_5_5 then
		_3 = c
		break
	end
end

local it: {any}? = _3

if it ~= nil then
	_2 = it.x
else
	_2 = nil
end

local _1 = _2

if _1 == nil then
	_1 = 0
end

print(_1)
local s1: {any} = rivet_make_Spot(a, 0, "spot", nil, true, 0)
local _4 = rivet_make_Cell(1, 2)
local s2: {any} = rivet_make_Spot(_4, 0, "spot", nil, true, 0)
print(s1 == s2)
print(s1 == rivet_make_Spot(a, 1, "spot", nil, true, 0))
print(s1 == rivet_make_Spot(a, 0, "spot", "x", true, 0))
print(s1 == rivet_make_Spot(a, 0, "spot", nil, false, 0))
print(s1 == rivet_make_Spot(a, 0, "spot", nil, true, 0.5))
print(rivet_make_Spot(a, 0, "spot", "", true, 0) == rivet_make_Spot(a, 0, "spot", nil, true, 0))
print(rivet_show_Spot(s1))

local function same(one, other)
	return one == other
end

print(same(rivet_make_Cell(4, 4), rivet_make_Cell(4, 4)))

local function Label_name(self: {any})
	return "<" .. self.text .. ">"
end

local function names(items: {any}, T_name)
	local _5 = table.create(#items)

	for _6, item in items do
		_5[_6] = T_name(item)
	end

	return _5
end

print(rivet_show_list_string(names({rivet_make_Label("a"), rivet_make_Label("b")}, Label_name)))
print(rivet_make_Pair("ab", "c") == rivet_make_Pair("a", "bc"))
print(rivet_make_Pair("ab", "c") == rivet_make_Pair("ab", "c"))
local at: {any} = rivet_make_Cell(0, 0)
local steps: number = 0

while at ~= Cell_3_0 do
	at = Cell_right(at)
	steps += 1
end

print(steps)
return nil
