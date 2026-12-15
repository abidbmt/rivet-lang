--!strict
local shop = require("./shop")
local money = require("./shared/money")

local bag: shop.Bag = shop.Bag.full()
print(shop.buy(bag, { "Shield", 20 }))
print(shop.buy(bag, { "Sword" }))

local coins, items = shop.counts(bag)
print(coins, items)

local rarity: shop.Rarity = shop.rarity({ "Shield", 20 })
print(rarity == shop.Rarity.Rare, shop.rarity({ "Sword" }) == shop.Rarity.Common)

local small: shop.Bag = {
	coins = 3,
	items = {},
}
print(shop.Bag.spend(small, 5), shop.buy(small, { "Shield", 200 }))

local last = shop.last(bag)
print(if last then last[1] else "none", shop.last(small))
print(money.short(12345))
print(shop.Bag["+"](bag, small).coins)
