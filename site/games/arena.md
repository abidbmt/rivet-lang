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
