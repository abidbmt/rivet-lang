--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from tuples.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_err = table.freeze({})

local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err

	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
end

local Found_Nowhere = table.freeze({"Nowhere"})

@native local function min_max(list: {any})
	local list_item: number = list[1] or rivet_past_end(list, 1)
	local low: number = list_item
	local high: number = list_item

	for _, n: number in list do
		if n < low then
			low = n
		end

		if n > high then
			high = n
		end
	end

	return low, high
end

local function spread(list: {any})
	local low: number, high: number = min_max(list)

	if low == high then
		return low, high, 0
	end

	return low, high, high - low
end

local function first_two(list: {any})
	return min_max(list)
end

local low: number, high: number = min_max({4, 9, 2, 7})
print(`{low} {high}`)
local _, _, gap: number = spread({4, 9, 2, 7})
print(gap)
local pair = {1, "one"}
local n: number, word: string = pair[1], pair[2]
print(`{n} {word}`)
local held = {first_two({3, 1})}
local a: number, b: number = held[1], held[2]
print(a + b)
local named = {1, nil}
local x: number, label: string? = named[1], named[2]
print(`{x} {label or "none"}`)
local scores: {any} = {{"Ana", 3}, {"Bo", 5}}
local total: number = 0

for _, name_score in scores do
	local name: string = name_score[1]
	local score: number = name_score[2]
	total += score
	print(name)
end

print(total)
local nested = {{1, 2}, 3}
local x_r = nested
local p: number, q: number = x_r[1][1], x_r[1][2]
local r: number = x_r[2]
print(p + q + r)

@native local function find(grid: {any}, v: number)
	for y = 1, #grid do
		local grid_item: {any} = grid[y] or rivet_past_end(grid, y)

		for x = 1, #grid_item do
			if (grid_item[x] or rivet_past_end(grid_item, x)) == v then
				return {"At", {x, y}}
			end
		end
	end

	return Found_Nowhere
end

local _1 = find({{1, 2}, {3, 4}}, 3)
local _2 = _1[1]

if _2 == "At" then
	local x_y = _1[2]
	local x: number = x_y[1]
	local y: number = x_y[2]
	print(`at {x} {y}`)
else
	print("nowhere")
end

local function parse(s: string)
	if s == "" then
		return {rivet_err, "empty"}
	end

	return {s, string.len(s)}
end

local _3 = parse("abc")

if not (type(_3) == "table" and _3[1] == rivet_err) then
	local text_size = _3
	local text: string = text_size[1]
	local size: number = text_size[2]
	print(`{text} {size}`)
else
	local e = _3[2]
	print(e)
end

return nil
