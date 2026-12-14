--!strict
local Prices = {}

Prices.PRICES = { Sword = 50, Bow = 30 } :: { [string]: number }

function Prices.canAfford(coins: number, item: string): boolean
	local price = Prices.PRICES[item]
	return price ~= nil and coins >= price
end

return Prices
