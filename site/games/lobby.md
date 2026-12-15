# Game 4: Match lobby

A lobby that runs matches, one after another, on an arena of tiles that fall. Wins are saved between visits and shown on the leaderboard.

## beside: Wins saved between visits
rivet: main.rivet "saved struct Record" to "record.wins += 1"

`saved struct` is the whole of the saving: load with retries, a session lock, saves on a timer and when the player leaves. `@leaderboard` makes the leaderboard's column and keeps it in step with `wins`. The saving itself is Rivet's runtime, written once at the top of the module, so the Luau for these lines is short. The hand-written version uses ProfileStore (MadStudioRoblox/ProfileStore at 45c9847, 2,242 lines), the library most games reach for, with the steps its docs give.

```luau
local ProfileStore = require(ServerScriptService.ProfileStore)

local store = ProfileStore.New("Record", { wins = 0, played = 0 })
local profiles: { [Player]: any } = {}
local counters: { [Player]: IntValue } = {}

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick("Your data could not be loaded. Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your data was loaded on another server. Please rejoin.")
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	profiles[player] = profile
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = profile.Data.wins
	wins.Parent = stats
	counters[player] = wins
end

for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
	counters[player] = nil
	local profile = profiles[player]

	if profile ~= nil then
		profile:EndSession()
	end
end)
```

## beside: A sweeper that knocks whoever it reaches, and stops with its arena
rivet: main.rivet "on RunService.Heartbeat until arena" to "knocked(player"

`until arena` ends the handler when the arena is destroyed, and `on sweeper.entered` ends with the sweeper, which is in the arena. `entered` runs once each time a player's body comes into the sweeper's box, worked out each frame, so a player isn't hit again until they are out of it. By hand, every connection is kept and cut at the end of the match, or it runs on after it, every frame; the box test is written out, and a time per player stops a second hit.

```luau
local connections: { RBXScriptConnection } = {}

-- ... the match's other handlers go in the same list ...
table.insert(connections, RunService.Heartbeat:Connect(function(dt)
	speed += dt * 0.02
	angle += speed * dt
	sweeper.CFrame = CFrame.new(ARENA + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, angle, 0)
	local now = os.clock()

	for _, player in alive do
		if now < (hitAt[player] or 0) then
			continue
		end

		local root = rootOf(player)

		if root == nil then
			continue
		end

		local offset = root.Position - sweeper.Position
		local along = offset:Dot(sweeper.CFrame.RightVector)
		local across = offset:Dot(sweeper.CFrame.LookVector)

		if math.abs(along) < ARM / 2 and math.abs(offset.Y) < 4 and math.abs(across) < 2.5 then
			hitAt[player] = now + 1
			local side = if across > 0 then 1 else -1
			knockedRemote:FireClient(player, sweeper.CFrame.LookVector * side * PUSH + Vector3.new(0, 35, 0))
		end
	end
end))

-- At the end of the match, before the arena goes:
for _, connection in connections do
	connection:Disconnect()
end

table.clear(connections)
arena:Destroy()
```

## slip: A wait that doesn't say so
main.rivet: `        await task.wait(1)` → `        task.wait(1)`

In Luau, nothing marks a call that waits, so code after it can read a world that changed while it waited: a player gone, an arena destroyed.

## slip: A body that might be gone
main.rivet: `    let root = root_of(player) ?? return false` → `    let root = root_of(player)`

In Luau, a player who left or died mid-match makes `root.Position` stop the match loop, and the lobby's clock with it.

## slip: A message to one player, with no player named
main.rivet: `tell.all("Go! Don't fall")` → `tell("Go! Don't fall")`

In Luau, `FireClient` with a string where the player goes stops the match the moment it starts.
