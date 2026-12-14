--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)

local ShopService = require(script.Parent.Services.ShopService)

Knit.Start():catch(warn)

Players.PlayerAdded:Connect(function(player: Player)
	ShopService:AddCoins(player, 0)
end)
