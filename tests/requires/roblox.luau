-- uses.luau on real Roblox: Luau requires the game's files by their typed
-- modules, which require `main` by string. Prints what uses.out says.
--
--   cargo run -- place ../tests/requires/game
--   ANVIL_TASK_INPUT=tests/requires/game/build/anvil.rbxm python3 tools/roblox-run.py tests/requires/roblox.luau
local ServerScriptService = game:GetService("ServerScriptService")
local SerializationService = game:GetService("SerializationService")

local earlier = ServerScriptService:FindFirstChild("Anvil")
if earlier then
	earlier:Destroy()
end
for _, instance in SerializationService:DeserializeInstancesAsync(({ ... })[1].BinaryInput) do
	instance.Parent = ServerScriptService
end

local shop = require(ServerScriptService.Anvil.shop)
local money = require(ServerScriptService.Anvil.shared.money)

local bag = shop.Bag.full()
print(shop.buy(bag, { "Shield", 20 }))
print(shop.buy(bag, { "Sword" }))

local coins, items = shop.counts(bag)
print(coins, items)

local rarity = shop.rarity({ "Shield", 20 })
print(rarity == shop.Rarity.Rare, shop.rarity({ "Sword" }) == shop.Rarity.Common)

local small = {
	coins = 3,
	items = {},
}
print(shop.Bag.spend(small, 5), shop.buy(small, { "Shield", 200 }))

local last = shop.last(bag)
print(if last then last[1] else "none", shop.last(small))
print(money.short(12345))
print(require(ServerScriptService.Anvil.main) == require(ServerScriptService.Anvil.main))
return "finished"
