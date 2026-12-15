# Game 3: Arena

Fight with a sword, a fireball and a heal. Training dummies walk to the nearest player and hit them; every defeat counts on the leaderboard.

## beside: A cast the server limits and checks
rivet: main.rivet "@limit(per_second: 6)"

`@limit` drops a player's seventh call in a second. The `Ability` a client sends must be one of the three, and the `match` handles each.

```luau
local ABILITIES = { Sword = true, Fireball = true, Heal = true }
local calls: { [Player]: { at: number, count: number } } = {}

castRemote.OnServerEvent:Connect(function(player, ability, at)
	-- At most 6 calls a second for each player.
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

	if type(ability) ~= "string" or not ABILITIES[ability] then
		return
	end

	if typeof(at) ~= "Vector3" or at ~= at then
		return
	end

	local fighter = fighters[player]

	if fighter == nil then
		return
	end

	local body = bodyOf(player)

	if body == nil then
		return
	end

	if now < (fighter.ready[ability] or 0) then
		return
	end

	fighter.ready[ability] = now + cooldown(ability)
	cooledRemote:FireClient(player, ability, cooldown(ability))

	if ability == "Sword" then
		swing(player, body)
	elseif ability == "Fireball" then
		throw(player, body, at)
	elseif ability == "Heal" then
		heal(body)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	calls[player] = nil
end)
```

## beside: The cooldown bar, on each player's screen
rivet: main.rivet "client fn waiting"

`client` puts a function, a value or a remote on each player's side. The server calls `cooled(player, ability, seconds)` and the client's remote runs there.

```luau
-- In a LocalScript, beside the server's Script.
local readyAt: { [string]: number } = {}

cooledRemote.OnClientEvent:Connect(function(ability: string, seconds: number)
	readyAt[ability] = os.clock() + seconds
end)

local function waiting(ability: string, now: number): string
	local left = (readyAt[ability] or 0) - now
	return if left <= 0 then `{ability} ready` else `{ability} {math.ceil(left)}`
end
```

## slip: A remote to a client that names no player
main.rivet: `cooled(player, ability, ability.cooldown())` → `cooled(ability, ability.cooldown())`

In Luau, `FireClient(ability, ...)` stops with "FireClient: player argument must be a Player object" the first time anyone casts.

## slip: The client's screen used on the server
main.rivet: `    flash(body.root.Position, Color3.fromRGB(80, 230, 120), size: 6)` → `    ready_at.clear()`

In Luau, the server's script has no `ready_at`: it is a global that reads `nil`, and the heal stops there.

## slip: A player where a body is wanted
main.rivet: `        Heal => heal(body)` → `        Heal => heal(player)`

In Luau, `player.humanoid` is `nil`, and a heal stops the cast with "attempt to index nil".
