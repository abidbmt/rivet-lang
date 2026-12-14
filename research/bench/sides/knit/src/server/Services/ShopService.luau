--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)
local Shop = require(ReplicatedStorage.Shared.Shop)
local Sale = require(script.Parent.Parent.Sale)

local ShopService = Knit.CreateService({
	Name = "ShopService",
	Client = {},
})

local coins: { [Player]: number } = {}

function ShopService:AddCoins(player: Player, amount: number)
	coins[player] = (coins[player] or 100) + amount
end

function ShopService.Client:Buy(player: Player, item: string)
	local have = coins[player] or 100
	if Shop.canAfford(have, item) then
		coins[player] = have - Shop.PRICES[item] * Sale.factor
	end
end

return ShopService
