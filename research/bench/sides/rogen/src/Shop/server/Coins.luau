--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Prices = require(ReplicatedStorage.Shared.Shop.Prices)
local Sale = require(script.Parent.Sale)

local Coins = {}

local coins: { [Player]: number } = {}

function Coins.add(player: Player, amount: number)
	coins[player] = (coins[player] or 100) + amount
end

function Coins.buy(player: Player, item: string)
	local have = coins[player] or 100
	if Prices.canAfford(have, item) then
		coins[player] = have - Prices.PRICES[item] * Sale.factor
	end
end

return Coins
