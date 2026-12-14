--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shop = require(ReplicatedStorage.Shared.Shop)

local buy = ReplicatedStorage:WaitForChild("Buy") :: RemoteEvent

if Shop.canAfford(40, "Bow") then
	buy:FireServer("Bow")
end
