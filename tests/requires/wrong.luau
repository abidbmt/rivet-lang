--!strict
local shop = require("./shop")
local money = require("./shared/money")

local bag: shop.Bag = {
	coins = "forty",
	items = {},
}
print(shop.buy(bag))
local name: string = shop.price({ "Sword" })
print(name)
print(shop.Bag.spend(bag, "five"))
print(money.long(5))
