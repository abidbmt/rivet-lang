# Game 1: Coin field

Players walk around and touch coins, and a leaderboard counts them. A taken coin comes back somewhere else after a few seconds.

## beside: A coin that pays once, then comes back
rivet: main.rivet "on coin.entered"

`on coin.entered` runs when a player's body comes into the coin, so no part is walked up to a model and a player. The collector can be missing, gone once the player leaves; Rivet will not let the code read it before it handles the `nil`, and `?? return` does. A coin pays once: it destroys itself, and its handler goes with it, so no flag is tested on every touch.

```luau
local taken = false

coin.Touched:Connect(function(hit)
	if taken then
		return
	end

	local character = hit.Parent

	if character == nil or not character:IsA("Model") then
		return
	end

	local player = Players:GetPlayerFromCharacter(character)

	if player == nil then
		return
	end

	local counter = counters[player]

	if counter == nil then
		return
	end

	taken = true
	counter.Value += kind.value
	coin:Destroy()

	task.delay(COME_BACK, placeCoin)
end)
```

## slip: A typo in an enum item
main.rivet: `Material: .Neon,` → `Material: .Neom,`

In Luau, `Enum.Material.Neom` stops the script when the first coin is made, in the middle of a play test.

## slip: A collector who might not be there
main.rivet: `let collector = Collector.of(player) ?? return` → `let collector = Collector.of(player)`

In Luau, a player who left as they touched a coin has no counter, and `counter.Value` stops the script.

## slip: A typo in a field
main.rivet: `collector.coins += kind.value` → `collector.coins += kind.valeu`

In Luau, `kind.valeu` is `nil`, and the script stops the first time a player touches a coin.
