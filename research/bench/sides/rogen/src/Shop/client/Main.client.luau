--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Prices = require(ReplicatedStorage.Shared.Shop.Prices)

local buy = ReplicatedStorage:WaitForChild("Buy") :: RemoteEvent

if Prices.canAfford(40, "Bow") then
	buy:FireServer("Bow")
end
