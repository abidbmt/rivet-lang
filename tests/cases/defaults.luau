--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from defaults.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function spread(count: number, radius: number, label: string)
	return `{label} {count} {radius}`
end

local function bag(items: {any})
	table.insert(items, 1)
	return items
end

local function Coin_paid(self: {any}, bonus: number, times: number)
	return (self.worth + bonus) * times
end

local function Coin_make(worth: number)
	return {worth = worth}
end

local function first(items: {any}, fallback)
	if #items == 0 then
		return fallback
	end

	return items[1] or rivet_past_end(items, 1)
end

print(spread(8, 10, "ring"))
print(spread(8, 20, "ring"))
print(spread(8, 20, "ring"))
print(spread(8, 10, "star"))
print(spread(3, 1, "dot"))
print(#bag({}))
print(#bag({}))
local coin: {any} = {worth = 3}
print(Coin_paid(coin, 0, 1))
print(Coin_paid(coin, 2, 1))
print(Coin_paid(coin, 0, 4))
print(Coin_paid(coin, 1, 2))
print(Coin_make(5).worth)
print(Coin_make(9).worth)
print(first({4, 5}, 0))
print(first({}, "none"))
return nil
