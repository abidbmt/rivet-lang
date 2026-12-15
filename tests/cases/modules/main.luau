--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local Item_Sword = table.freeze({"Sword"})

local function short(n: number)
	return if n >= 1000 then `{n // 100 / 10}K` else `{n}`
end

local function step()
	return 1
end

local function steps()
	return step() + step()
end

local function Purse_add(self: {any}, other: {any})
	return {coins = self.coins + other.coins, gems = self.gems + other.gems}
end

local function step_()
	return 100
end

local function price(item: {any})
	local _1 = item[1]

	if _1 == "Sword" then
		return 15
	else
		local s = item[2]
		return s * 10
	end
end

local function buy(bag: {any}, item: {any})
	local cost: number = price(item)
	local bag_coins: number = bag.coins

	if bag_coins < cost then
		return short(cost) .. " is too much"
	end

	bag.coins = bag_coins - cost
	table.insert(bag.items, item)
	return `bought for {cost}, {steps() + step_()} steps`
end

local sold: number = 0
print(`shop.rivet runs after money.rivet: START is {40}`)

local function third(bag: {any})
	return bag.items[3] or rivet_past_end(bag.items, 3)
end

local bag: {any} = {coins = 40, items = {}}
print(buy(bag, Item_Sword))
print(buy(bag, {"Shield", 2}))
print(buy(bag, {"Shield", 300}))
print(`{bag.coins} coins, {#bag.items} items, {short(12345)}`)
sold += 2
print(`sold {sold}`)
local purse: {any} = Purse_add({coins = 1, gems = 2}, {coins = 3, gems = 4})
print(`{purse.coins} coins and {purse.gems} gems in the purse`)
print(price(third(bag)))

return {
	["shared/money"] = {
		short = short,
		steps = steps,
		Purse = {
			["+"] = Purse_add,
		},
	},
	["shop"] = {
		price = price,
		buy = buy,
		third = third,
	},
}
