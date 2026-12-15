# Game 1: Coin field

Players walk around and touch coins, and a leaderboard counts them. A taken coin comes back somewhere else after a few seconds.

## beside: A coin that pays once, then comes back
rivet: main.rivet "on coin.Touched"

Three things can be missing when a part touches a coin: a model, a player, the player's collector, gone once they leave. Rivet will not let the code read one before it handles the `nil`; `?? return` does. A coin pays once: its handler ends with `untaken`, so no flag is tested on every touch.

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

## slip: A player who might not be there
main.rivet: `let player = Players.GetPlayerFromCharacter(character) ?? return` → `let player = Players.GetPlayerFromCharacter(character)`

In Luau, a part that is no one's character gives `nil`, and `counters[nil]` reads nothing without a word.

## slip: A typo in a field
main.rivet: `collector.coins += kind.value` → `collector.coins += kind.valeu`

In Luau, `kind.valeu` is `nil`, and the script stops the first time a player touches a coin.
