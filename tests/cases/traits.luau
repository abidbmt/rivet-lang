--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from traits.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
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

local Coin_shout, Shown_show, Shown_shout

@native local function rivet_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, rivet_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function Coin_rank(self: {any})
	return self.worth
end

local function Coin_beats(self: {any}, other: {any})
	return self.worth > other.worth
end

local function Coin_show(self: {any})
	return Shown_show(self, Coin_rank, Coin_show, Coin_shout)
end

function Coin_shout(self: {any}, times: number)
	Shown_shout(self, times, Coin_rank, Coin_show, Coin_shout)
end

local function Box_rank(self: {any})
	return #self.held
end

local function Box_beats(self: {any}, other: {any})
	return #self.held > #other.held
end

function Shown_show(self, Self_rank, Self_show, Self_shout)
	return `rank {Self_rank(self)}`
end

@native function Shown_shout(self, times: number, Self_rank, Self_show, Self_shout)
	for _ = 1, times do
		print(Self_show(self) .. "!")
	end
end

local function Priced_label(self, Self_price, Self_label)
	return `{Self_price(self)} coins`
end

@native local function Item_price(self: {any})
	return self.cost
end

local function Item_label(self: {any})
	return Priced_label(self, Item_price, Item_label)
end

@native local function Bundle_price(self: {any})
	local sum: number = 0

	for _, item: {any} in self.items do
		sum = sum + Item_price(item)
	end

	return sum * 9 // 10
end

local function Bundle_label(self: {any})
	return `a bundle for {Bundle_price(self)}`
end

@native local function best(items: {any}, T_rank, T_beats)
	local top = nil

	for _, item in items do
		local t = top

		if t ~= nil then
			if T_beats(item, t) then
				top = item
			end
		else
			top = item
		end
	end

	return top
end

local function both(item, T_rank, T_beats, T_rank, T_show, T_shout)
	return `{T_rank(item)} {T_show(item)}`
end

local function outer(items: {any}, U_rank, U_beats)
	local _2
	local it = best(items, U_rank, U_beats)

	if it ~= nil then
		_2 = U_rank(it)
	else
		_2 = nil
	end

	local _1 = _2

	if _1 == nil then
		_1 = 0
	end

	return _1
end

@native local function cheapest(items: {any}, T_price, T_label)
	local low = nil

	for _, item in items do
		local _3 = T_price(item)
		local _5
		local it_ = low

		if it_ ~= nil then
			_5 = T_price(it_)
		else
			_5 = nil
		end

		local _4 = _5

		if _4 == nil then
			_4 = math.huge
		end

		if _3 < _4 then
			low = item
		end
	end

	return low
end

local function labels(items: {any}, T_price, T_label)
	local _6 = table.create(#items)

	for _7, item in items do
		_6[_7] = T_label(item)
	end

	return _6
end

local coins: {any} = {{worth = 3}, {worth = 9}, {worth = 4}}
local _9
local it__: {any}? = best(coins, Coin_rank, Coin_beats)

if it__ ~= nil then
	_9 = it__.worth
else
	_9 = nil
end

local _8 = _9

if _8 == nil then
	_8 = 0
end

print(_8)
print(outer(coins, Coin_rank, Coin_beats))
print(both(coins[1] or rivet_past_end(coins, 1), Coin_rank, Coin_beats, Coin_rank, Coin_show, Coin_shout))
Coin_shout(coins[2] or rivet_past_end(coins, 2), 2)
local boxes: {any} = {{held = {1, 2}}, {held = {1, 2, 3}}}
print(outer(boxes, Box_rank, Box_beats))
local stock: {any} = {{name = "sword", cost = 30}, {name = "bow", cost = 20}}
local _11
local it___: {any}? = cheapest(stock, Item_price, Item_label)

if it___ ~= nil then
	_11 = it___.name
else
	_11 = nil
end

local _10 = _11

if _10 == nil then
	_10 = "none"
end

print(_10)
print(rivet_show_list_string(labels(stock, Item_price, Item_label)))
local bundles: {any} = {{items = stock}, {items = {stock[1] or rivet_past_end(stock, 1)}}}
local _13
local it____: {any}? = cheapest(bundles, Bundle_price, Bundle_label)

if it____ ~= nil then
	_13 = Bundle_price(it____)
else
	_13 = nil
end

local _12 = _13

if _12 == nil then
	_12 = 0
end

print(_12)
print(rivet_show_list_string(labels(bundles, Bundle_price, Bundle_label)))
print(Item_label(stock[1] or rivet_past_end(stock, 1)))
return nil
