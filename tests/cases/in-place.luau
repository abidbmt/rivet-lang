-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_text_Ore, rivet_text_list_string_number

@native local function rivet_text_list_Ore_int(value: {any})
	local parts: {any} = {}

	for item: number, held: number in value do
		table.insert(parts, `{rivet_text_Ore(item)}: {held}`)
	end

	local function _1(a: string, b: string)
		return a < b
	end

	rivet_sort(parts, _1)
	return if rivet_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

@native function rivet_text_Ore(value: number)
	if value == 0 then
		return "Iron"
	else
		return "Gold"
	end
end

local function rivet_text_Miner(value: {any})
	return "Miner(name: " .. rivet_quote(value.name) .. ", weights: " .. rivet_text_list_string_number(value.weights) .. ")"
end

@native function rivet_text_list_string_number(value: {any})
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

@native local function rivet_text_list_string_int(value: {any})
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

@native local function rivet_text_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_text_list_number(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_text_list_int_(value: {any})
	local parts: {any} = {}

	for _, item: {any} in value do
		table.insert(parts, rivet_text_list_int(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local bag: {any} = {}
bag[0] = (bag[0] or 0) + 1
bag[0] = (bag[0] or 0) + 1
bag[1] = (bag[1] or 0) - 3
print(rivet_text_list_Ore_int(bag))
local miner: {any} = {name = "Ana", weights = {}}
miner.weights["iron"] = (miner.weights["iron"] or 0) + 2.5
print(rivet_text_Miner(miner))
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
print(rivet_text_list_string_int(tally))
print(asked)

local function reset_and_give(n: number)
	tally["k1"] = 100
	return n
end

local value_: number = reset_and_give(5)
tally["k1"] = (tally["k1"] or 0) + value_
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
print(rivet_text_list_int(nums))
local parts: {any} = {1, 2, 3}
if parts[1] == nil then rivet_past_end(parts, 1) end
parts[1] /= 4
if parts[2] == nil then rivet_past_end(parts, 2) end
parts[2] ^= 3
print(rivet_text_list_number(parts))

for i = 1, #nums do
	nums[i] += i
end

print(rivet_text_list_int(nums))
local at: number = 1

local function move_on()
	at += 1
	return 100
end

local held_: number = at
local value__: number = move_on()
if nums[held_] == nil then rivet_past_end(nums, held_) end
nums[held_] += value__
print(rivet_text_list_int(nums))
print(at)
local grid: {any} = {{1, 2}, {3, 4}}
local _6 = grid[2] or rivet_past_end(grid, 2)
if _6[1] == nil then rivet_past_end(_6, 1) end
_6[1] += 5
local _7 = grid[1] or rivet_past_end(grid, 1)
if _7[2] == nil then rivet_past_end(_7, 2) end
_7[2] *= 10
print(rivet_text_list_int_(grid))

local function Coins_add(self: {any}, other: {any})
	return {count = self.count + other.count}
end

local purses: {any} = {{count = 1}, {count = 2}}
local picks: number = 0

local function pick()
	picks += 1
	return 2
end

local _8 = pick()
purses[_8] = Coins_add(purses[_8], {count = 10})
print(purses[2].count)
print(picks)
local short: {any} = {1, 2}
local value___: number = short[4] or rivet_past_end(short, 4)
if short[3] == nil then rivet_past_end(short, 3) end
short[3] += value___
