--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shop = require(ReplicatedStorage.Shared.Shop)
local Sale = require(script.Parent.Sale)

local Coins = {}

local coins: { [Player]: number } = {}

function Coins.add(player: Player, amount: number)
	coins[player] = (coins[player] or 100) + amount
end

function Coins.buy(player: Player, item: string)
	local have = coins[player] or 100
	if Shop.canAfford(have, item) then
		coins[player] = have - Shop.PRICES[item] * Sale.factor
	end
end

return Coins
