--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from methods.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function Coin_worth(self: {any}, times: number)
	return if self.taken then 0 else self.value * times
end

local function Coin_take(self: {any})
	self.taken = true
end

local function Coin_take_if(self: {any}, least: number)
	if Coin_worth(self, 1) < least then
		return false
	end

	Coin_take(self)
	return true
end

local function Coin_gold()
	return {value = 10, taken = false}
end

local function Door_open(self: {any})
	self.opened(self.name)
end

local coin: {any} = {value = 5, taken = false}
print(Coin_worth(coin, 2))
Coin_take(coin)
print(Coin_worth(coin, 2))
local coins: {any} = {{value = 1, taken = false}, {value = 4, taken = false}, Coin_gold()}
local kept: number = 0

for _, c: {any} in coins do
	if Coin_take_if(c, 3) then
		kept = kept + c.value
	end
end

print(kept)
print(`{(coins[1] or rivet_past_end(coins, 1)).taken} {(coins[2] or rivet_past_end(coins, 2)).taken} {(coins[3] or rivet_past_end(coins, 3)).taken}`)

local function _1(n: string)
	print(`{n} opened`)
end

local door: {any} = {name = "front", opened = _1}
Door_open(door)
door.opened("back")
return nil
