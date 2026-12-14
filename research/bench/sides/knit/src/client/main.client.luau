--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)
local Shop = require(ReplicatedStorage.Shared.Shop)

Knit.Start()
	:andThen(function()
		local ShopService = Knit.GetService("ShopService")
		if Shop.canAfford(40, "Bow") then
			ShopService:Buy("Bow")
		end
	end)
	:catch(warn)
