# Game 8: Beacons

A round-based team game: Red and Blue each guard a beacon behind two relays, and the side that breaks the other's beacon wins. Its rules have tests written in Rivet, and a coin pack sells for Robux.

## beside: A Robux purchase given exactly once
rivet: fighter.rivet "@product("

`@product` names the developer product and its price: `rivet products` makes it on Roblox and keeps its id in products.lock, where the build reads it. The Luau copies its id from Creator Hub by hand. The runtime does every step of Roblox's guide (create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing): wait for the player's save, skip a purchase id already given, grant, record the id, save, and only then say `PurchaseGranted`. The client calls `coin_pack.buy()` to open Roblox's prompt.

```luau
local MarketplaceService = game:GetService("MarketplaceService")
local COIN_PACK = 3746135600

-- Profiles: the ProfileStore sessions of game 4, with two more helpers written by hand:
-- waitFor (a session, waiting up to some seconds) and saveNow (a save that waits for its answer).

MarketplaceService.ProcessReceipt = function(receipt)
	if receipt.ProductId ~= COIN_PACK then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local player = Players:GetPlayerByUserId(receipt.PlayerId)

	if player == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- A purchase made outside the game can come before the save has loaded.
	local profile = Profiles.waitFor(player, 60)

	if profile == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local data = profile.Data

	if table.find(data.receipts, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	data.coins += PACK_COINS
	data.packs += 1
	table.insert(data.receipts, receipt.PurchaseId)

	if #data.receipts > 100 then
		table.remove(data.receipts, 1)
	end

	-- Granted only once the save went through, or the player could lose it.
	if not Profiles.saveNow(profile) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	tellRemote:FireClient(player, `Thank you! +{PACK_COINS} coins`)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- On the client:
MarketplaceService:PromptProductPurchase(Players.LocalPlayer, COIN_PACK)
```

## beside: A test beside the rule it checks
rivet: rules.rivet "a player joins the side they pick"

A test sits in the same file as the rule, with a sentence for a name, and `rivet test` runs it off Roblox in a second. The game's Luau leaves tests out, so Rivet writes none here. By hand, TestEZ needs a spec file, a runner, and Studio to run it.

```luau
-- ReplicatedStorage/Rules.spec.luau
return function()
	local Rules = require(script.Parent.Rules)

	describe("pickSide", function()
		it("a player joins the side they pick, unless it has more", function()
			expect(Rules.pickSide("Blue", 0, 0)).to.equal("Blue")
			expect(Rules.pickSide("Blue", 1, 1)).to.equal("Blue")
			expect(Rules.pickSide("Blue", 1, 2)).to.equal("Red")
			expect(Rules.pickSide("Red", 2, 2)).to.equal("Red")
			expect(Rules.pickSide("Red", 3, 2)).to.equal("Blue")
		end)
	end)
end

-- ServerScriptService/RunTests.server.luau, run in Studio
local TestEZ = require(ReplicatedStorage.DevPackages.TestEZ)
TestEZ.TestBootstrap:run({ ReplicatedStorage })
```

## slip: A side compared with a string
rules.rivet: `    expect(pick_side(.Blue, 0, 0) == .Blue)` → `    expect(pick_side(.Blue, 0, 0) == "Blue")`

In Luau, if sides are tables or numbers, the test fails with nothing pointing at the comparison; if they are strings, a typo such as `"blue"` fails the same way.

## slip: A purchase with nowhere to record it
fighter.rivet: `pub server remote fn coin_pack(player: Player, fighter: Fighter) {` → `pub server remote fn coin_pack(player: Player) {`

In Luau, a grant that isn't saved with its purchase id is given again when Roblox retries the receipt, or lost when the server stops.

## slip: A wait between the grant and the save
fighter.rivet: `    fighter.packs += 1` → `    await task.wait(1)`

In Luau, a player who leaves during the wait can be charged with nothing saved.
