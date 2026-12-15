--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from list-fns.rivet at -O1. Edit the Rivet file, not this one.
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

@native local function rivet_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, rivet_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_show_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local board: {any} = {{name = "Ana", caught = 3}, {name = "Bo", caught = 0}, {name = "Cy", caught = 7}}

local function caught_by(name: string)
	local _2
	local _3 = nil

	for _, row: {any} in board do
		if row.name == name then
			_3 = row
			break
		end
	end

	local it: {any}? = _3

	if it ~= nil then
		_2 = it.caught
	else
		_2 = nil
	end

	local _1 = _2

	if _1 == nil then
		_1 = -1
	end

	return _1
end

print(caught_by("Cy"))
print(caught_by("Dee"))
local _4 = table.create(#board)

for _5, row: {any} in board do
	_4[_5] = row.name
end

local names: {any} = _4
print(table.concat(names, ", "))
local _6 = {}
local _7 = 0

for _, row: {any} in board do
	if row.caught > 0 then
		_7 += 1
		_6[_7] = row
	end
end

local busy: {any} = _6
print(#busy)
print(table.find(names, "Bo") ~= nil)
print(table.find(names, "Zed") ~= nil)
local last: string = table.remove(names) or "none"
print(last)
print(rivet_show_list_string(names))
table.remove(names)
print(rivet_show_list_string(names))
local empty: {any} = {}
print(table.remove(empty) or -1)

local function doubled(n: number)
	return n * 2
end

local nums: {any} = {1, 2, 3}
local _8 = table.create(#nums)

for _9, _10 in nums do
	_8[_9] = doubled(_10)
end

print(rivet_show_list_int(_8))

local function check(n: number)
	return n > 1
end

local _11 = {}
local _12 = 0

for _, _13 in nums do
	if check(_13) then
		_12 += 1
		_11[_12] = _13
	end
end

print(rivet_show_list_int(_11))
local _15 = nil

for _, _16 in nums do
	if check(_16) then
		_15 = _16
		break
	end
end

local _14 = _15

if _14 == nil then
	_14 = 0
end

print(_14)

local function _17(n: number)
	local half: number = n / 2
	return `{n}: {half}`
end

local _18 = _17
local _19 = table.create(#nums)

for _20, _21 in nums do
	_19[_20] = _18(_21)
end

local labels: {any} = _19
print(rivet_show_list_string(labels))
local _22 = table.create(#nums)

for _23, n: number in nums do
	_22[_23] = n * 2
end

local _24 = _22
local _25 = {}
local _26 = 0

for _, n: number in _24 do
	if n > 2 then
		_26 += 1
		_25[_26] = n
	end
end

local twice: {any} = _25
print(rivet_show_list_int(twice))
return nil
