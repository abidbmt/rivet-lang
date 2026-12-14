--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coins = require(script.Parent.Coins)

local buy = Instance.new("RemoteEvent")
buy.Name = "Buy"
buy.Parent = ReplicatedStorage

buy.OnServerEvent:Connect(function(player: Player, item: unknown)
	if typeof(item) == "string" then
		Coins.buy(player, item)
	end
end)

Players.PlayerAdded:Connect(function(player: Player)
	Coins.add(player, 0)
end)
