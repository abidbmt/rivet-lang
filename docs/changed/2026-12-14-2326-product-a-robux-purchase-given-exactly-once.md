# `@product`: a Robux purchase, given exactly once

The receipt handler every game writes by hand, and where a mistake loses a player's money. [Robux purchases](../guides/saving.md#robux-purchases)

```luau,before
MarketplaceService.ProcessReceipt = function(receipt)
	local profile = profiles[Players:GetPlayerByUserId(receipt.PlayerId)]

	if profile == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- given already? give it, save it, and only then:
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
```

```rivet,new
saved struct Fighter {
    coins: int = 0
}

@product("250 coins", robux: 25)
server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += 250
    print("{player.Name} has {fighter.coins}")
}
```
