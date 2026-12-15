--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from in-place.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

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

local rivet_show_Ore, rivet_show_list_string_number

@native local function rivet_show_list_Ore_int(value: {any})
	local parts: {any} = {}

	for item: number, held: number in value do
		table.insert(parts, `{rivet_show_Ore(item)}: {held}`)
	end

	local function _1(a: string, b: string)
		return a < b
	end

	rivet_sort(parts, _1)
	return if rivet_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

@native function rivet_show_Ore(value: number)
	if value == 0 then
		return "Iron"
	else
		return "Gold"
	end
end

local function rivet_show_Miner(value: {any})
	return "Miner(name: " .. rivet_quote(value.name) .. ", weights: " .. rivet_show_list_string_number(value.weights) .. ")"
end

@native function rivet_show_list_string_number(value: {any})
	local parts: {any} = {}

	for item: string, held: number in value do
		table.insert(parts, `{rivet_quote(item)}: {held}`)
	end

	local function _2(a: string, b: string)
		return a < b
	end

	rivet_sort(parts, _2)
	return if rivet_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_show_list_string_int(value: {any})
	local parts: {any} = {}

	for item: string, held: number in value do
		table.insert(parts, `{rivet_quote(item)}: {held}`)
	end

	local function _3(a: string, b: string)
		return a < b
	end

	rivet_sort(parts, _3)
	return if rivet_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_show_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_show_list_number(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_show_list_int_(value: {any})
	local parts: {any} = {}

	for _, item: {any} in value do
		table.insert(parts, rivet_show_list_int(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local bag: {any} = {}
bag[0] = (bag[0] or 0) + 1
bag[0] = (bag[0] or 0) + 1
bag[1] = (bag[1] or 0) - 3
print(rivet_show_list_Ore_int(bag))
local miner: {any} = {name = "Ana", weights = {}}
miner.weights["iron"] = (miner.weights["iron"] or 0) + 2.5
print(rivet_show_Miner(miner))
local asked: number = 0

local function next_key()
	asked += 1
	return `k{asked}`
end

local tally: {any} = {}
local _4 = next_key()
tally[_4] = (tally[_4] or 0) + 1
local _5 = next_key()
tally[_5] = (tally[_5] or 0) + 10
print(rivet_show_list_string_int(tally))
print(asked)

local function reset_and_give(n: number)
	tally["k1"] = 100
	return n
end

tally["k1"] = (tally["k1"] or 0) + reset_and_give(5)
print(tally["k1"] or 0)
local nums: {any} = {10, 20, 30, 40, 50, 60}
if nums[1] == nil then rivet_past_end(nums, 1) end
nums[1] += 5
if nums[2] == nil then rivet_past_end(nums, 2) end
nums[2] -= 5
if nums[3] == nil then rivet_past_end(nums, 3) end
nums[3] *= 2
if nums[4] == nil then rivet_past_end(nums, 4) end
nums[4] //= 3
if nums[5] == nil then rivet_past_end(nums, 5) end
nums[5] %= 7
print(rivet_show_list_int(nums))
local parts: {any} = {1, 2, 3}
if parts[1] == nil then rivet_past_end(parts, 1) end
parts[1] /= 4
if parts[2] == nil then rivet_past_end(parts, 2) end
parts[2] ^= 3
print(rivet_show_list_number(parts))

for i = 1, #nums do
	nums[i] += i
end

print(rivet_show_list_int(nums))
local at: number = 1

local function move_on()
	at += 1
	return 100
end

local _6 = at
local _7 = (nums[_6] or rivet_past_end(nums, _6)) + move_on()
if nums[_6] == nil then rivet_past_end(nums, _6) end
nums[_6] = _7
print(rivet_show_list_int(nums))
print(at)
local grid: {any} = {{1, 2}, {3, 4}}
local _8 = grid[2] or rivet_past_end(grid, 2)
if _8[1] == nil then rivet_past_end(_8, 1) end
_8[1] += 5
local _9 = grid[1] or rivet_past_end(grid, 1)
if _9[2] == nil then rivet_past_end(_9, 2) end
_9[2] *= 10
print(rivet_show_list_int_(grid))

local function Coins_add(self: {any}, other: {any})
	return {count = self.count + other.count}
end

local purses: {any} = {{count = 1}, {count = 2}}
local picks: number = 0

local function pick()
	picks += 1
	return 2
end

local _10 = pick()
local _11 = Coins_add(purses[_10] or rivet_past_end(purses, _10), {count = 10})
if purses[_10] == nil then rivet_past_end(purses, _10) end
purses[_10] = _11
print(purses[2].count)
print(picks)
local short: {any} = {1, 2}
if short[3] == nil then rivet_past_end(short, 3) end
short[3] += 1
return nil
