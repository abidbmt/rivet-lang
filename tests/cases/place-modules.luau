-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
require("@game/ServerScriptService/Rounds")
require("@game/ReplicatedStorage/Logging")

local shop = rivet_luau_module(require("@game/ServerScriptService/Modules/ShopManager"), "@game/ServerScriptService/Modules/ShopManager", "init", "applyUpgrades", "price")
require("@game/ServerScriptService/Rounds")
require("@game/ReplicatedStorage/Logging")
shop.init()
print(shop.VERSION)
local cost: number = shop.price("speed") or 0

Players.PlayerAdded:Connect(rivet_thread("`on` at place-modules.rivet:15", function(player)
	player.CharacterAdded:Connect(rivet_thread("`on` at place-modules.rivet:16", function(character)
		shop.applyUpgrades(player, character)
	end, true))
end, true))
