--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from enum-cases.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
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

local rivet_show_Ore

@native local function rivet_show_list_Ore(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, rivet_show_Ore(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native function rivet_show_Ore(value: number)
	if value == 0 then
		return "Stone"
	elseif value == 1 then
		return "Copper"
	elseif value == 2 then
		return "Iron"
	else
		return "Crystal"
	end
end

@native local function rivet_show_Side(value: number)
	if value == 0 then
		return "Red"
	else
		return "Blue"
	end
end

local function rivet_show_Ore_(value: number?)
	return if value ~= nil then rivet_show_Ore(value) else "nil"
end

@native local function rivet_show_list_Side(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, rivet_show_Side(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, rivet_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function Ore_worth(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 3
	elseif self == 2 then
		return 7
	else
		return 80
	end
end

local function Ore_rare()
	return {3, 2}
end

@native local function total(ores: {any})
	local sum: number = 0

	for _, ore: number in ores do
		sum = sum + Ore_worth(ore)
	end

	return sum
end

print(rivet_show_list_Ore({0, 1, 2, 3}))
print(4)
print(total({0, 1, 2, 3}))
print(rivet_show_list_Ore(Ore_rare()))

for ore: number = 0, 3 do
	print(`{rivet_show_Ore(ore)} is worth {Ore_worth(ore)}`)
end

for i: number = 1, 2 do
	local side: number = i - 1
	print(`{i}: {rivet_show_Side(side)}`)
end

for i = 1, 4 do
	print(i)
end

for _ = 0, 1 do
	print("a side")
end

local richest: {any} = {0, 1, 2, 3}

local function _1(a: number, b: number)
	return Ore_worth(a) > Ore_worth(b)
end

rivet_sort(richest, _1)
table.insert(richest, 0)
print(rivet_show_list_Ore(richest))
print(rivet_show_list_Ore({0, 1, 2, 3}))
local _2 = {0, 1, 2, 3}
local _3 = nil

for _, o: number in _2 do
	if Ore_worth(o) > 5 then
		_3 = o
		break
	end
end

print(rivet_show_Ore_(_3))
local both: {any} = {0, 1}
print(rivet_show_list_Side(both))

local function shown(side: number)
	return rivet_show_Side(side)
end

local _4 = {0, 1}
local _5 = table.create(#_4)

for _6, _7 in _4 do
	_5[_6] = shown(_7)
end

print(rivet_show_list_string(_5))
return nil
