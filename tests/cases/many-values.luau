--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from many-values.rivet at -O1. Edit the Rivet file, not this one.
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

local rivet_pool_Tile = setmetatable({}, rivet_value_weak)

local function rivet_make_Tile(v1: any, v2: any): any
	local row = rivet_pool_Tile[v1]
	local made = row and row[v2]

	if made == nil then
		made = rivet_value_find(rivet_pool_Tile, {x = v1, y = v2}, v1, v2)
	end

	return made
end

@native local function rivet_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, rivet_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function total(prices: {any})
	local sum: number = 0

	for _, p: number in prices do
		sum += p
	end

	return sum
end

local function say(who: string, parts: {any})
	return who .. ": " .. table.concat(parts, " ")
end

@native local function mean(xs: {any})
	local xs_len: number = #xs

	if xs_len == 0 then
		return 0
	end

	local sum: number = 0

	for _, x: number in xs do
		sum += x
	end

	return sum / xs_len
end

local function shout(level: number, words: {any})
	return `{table.concat(words, " ")} x{level}`
end

local function last_of(first, rest: {any})
	return table.remove(rest) or first
end

local function drain(xs: {any})
	local n: number = #xs
	table.clear(xs)
	return n
end

@native local function Bag_add(self: {any}, more: {any})
	local self_items: {any} = self.items

	for _, m: string in more do
		table.insert(self_items, m)
	end
end

local function Coin_worth(self: number, counts: {any})
	local each: number

	if self == 0 then
		each = 1
	else
		each = 10
	end

	return each * total(table.clone(counts))
end

local function tiles(at: {any})
	return #at
end

print(total({}))
print(total({4}))
print(total({1, 2, 3}))
local prices: {any} = {5, 6, 7}
print(total(table.clone(prices)))
print(say("Ana", {"hello", "there"}))
print(say("Bo", {}))
print(mean({1, 2.5}))
print(mean({}))
print(shout(1, {}))
print(shout(2, {"go", "now"}))
print(last_of(1, {}))
print(last_of("a", {"b", "c"}))
local kept: {any} = {1, 2, 3}
print(drain(table.clone(kept)))
print(#kept)
local bag: {any} = {items = {}}
Bag_add(bag, {"rope", "lamp"})
Bag_add(bag, {})
Bag_add(bag, {"map"})
print(rivet_show_list_string(bag.items))
print(Coin_worth(1, {1, 2}))
print(Coin_worth(0, table.clone(prices)))
print(tiles({rivet_make_Tile(1, 2), rivet_make_Tile(1, 2)}))

local function add_all(xs: {any})
	return total(table.clone(xs))
end

print(add_all({2, 2}))
local _1 = {}
local _2 = 0

for _, p: number in prices do
	if p > 5 then
		_2 += 1
		_1[_2] = p
	end
end

print(total(table.clone(_1)))
return nil
