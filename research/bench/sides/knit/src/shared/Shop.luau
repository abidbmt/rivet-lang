--!strict
local Shop = {}

Shop.PRICES = { Sword = 50, Bow = 30 } :: { [string]: number }

function Shop.canAfford(coins: number, item: string): boolean
	local price = Shop.PRICES[item]
	return price ~= nil and coins >= price
end

return Shop
