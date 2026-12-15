# Game 3: Arena

Fight with a sword, a fireball and a heal. Training dummies walk to the nearest player and hit them; every defeat counts on the leaderboard.

## beside: A click the server hears, limits and checks
rivet: main.rivet "input struct Casting" to "cast(player, ability, aim.at)"

The server hears the click itself. `@limit` drops a player's seventh in a second, the point must be a Vector3 and the part a part, and the ability is the tool the server sees in the player's hand.

```luau
local calls: { [Player]: { at: number, count: number } } = {}

-- A LocalScript fires castRemote with the mouse's Hit and Target on each click or R2.
castRemote.OnServerEvent:Connect(function(player, at, part)
	-- At most 6 clicks a second for each player.
	local now = os.clock()
	local window = calls[player]

	if window == nil or now - window.at >= 1 then
		window = { at = now, count = 0 }
		calls[player] = window
	end

	window.count += 1

	if window.count > 6 then
		return
	end

	if typeof(at) ~= "Vector3" or at ~= at then
		return
	end

	if part ~= nil and not (typeof(part) == "Instance" and part:IsA("BasePart")) then
		return
	end

	local character = player.Character

	if character == nil then
		return
	end

	local tool = character:FindFirstChildOfClass("Tool")

	if tool == nil then
		return
	end

	local ability = abilityNamed(tool.Name)

	if ability == nil then
		return
	end

	cast(player, ability, at)
end)

Players.PlayerRemoving:Connect(function(player)
	calls[player] = nil
end)
```

## beside: The cooldown bar, on each player's screen
rivet: main.rivet "client fn waiting"

`Fighter.mine` is this player's own `Fighter` on their client, as the server last sent it. The server sends the fields the client reads each time they change, so no remote is written for it, and the bar follows the clock by itself.

```luau
-- In a LocalScript, beside the server's Script, which fires cooledRemote after each cast.
local readyAt: { [string]: number } = {}

cooledRemote.OnClientEvent:Connect(function(ability: string, seconds: number)
	readyAt[ability] = os.clock() + seconds
end)

local function waiting(ability: string, now: number): string
	local left = (readyAt[ability] or 0) - now
	return if left <= 0 then `{ability} ready` else `{ability} {math.ceil(left)}`
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	bar.Text = `{waiting("Sword", now)}    {waiting("Fireball", now)}    {waiting("Heal", now)}`
end)
```

## slip: One side's clock where both sides read it
main.rivet: `    fighter.ready[ability] = now + ability.cooldown()` → `    fighter.ready[ability] = os.clock() + ability.cooldown()`

In Luau, the server's `os.clock()` reaches the client as a time its own clock never shows, and the bar says each ability is ready while the server still refuses it.

## slip: The client's copy used on the server
main.rivet: `    flash(body.root.Position, Color3.fromRGB(80, 230, 120), size: 6)` → `    print(Fighter.mine.kills)`

In Luau, the server's script has no client's copy: it is a global that reads `nil`, and the heal stops there.

## slip: A player where a body is wanted
main.rivet: `        Heal => heal(body)` → `        Heal => heal(player)`

In Luau, `player.humanoid` is `nil`, and a heal stops the cast with "attempt to index nil".
