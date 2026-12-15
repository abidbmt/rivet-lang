# Game 23: Summit

King of the hill. Stand alone in the glowing crown on top to score a point a second; two or more in it and nobody scores. Lava burns while you stand in it, springs throw you up, a pool heals you, and you shove or sling a pebble at whoever is in your way. Nothing uses `Touched`: every area asks Rivet who is in it, and the sling asks `rivet.hits` what its ray met.

## beside: Lava that burns while you stand in it
rivet: hill.rivet "on Lava.added |lava| {" to "on Spring.added"

`entered` runs once when a player's body comes in, and `stay` ends when they step out, die or leave. By hand, `Touched` fires for every part of a body many times a step, so a table remembers who is in, and `TouchEnded` fires as a walking leg lifts, so a loop checks each frame who is still there:

```luau
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function inside(part: BasePart, root: BasePart): boolean
	local offset = part.CFrame:PointToObjectSpace(root.Position)
	local half = part.Size / 2 + Vector3.new(1, 3, 1)
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end

local function watchLava(lava: BasePart)
	local burning: { [Player]: RBXScriptConnection } = {}

	lava.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)

		if not player or burning[player] then
			return
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")

		if not humanoid or not root then
			return
		end

		Tell:FireClient(player, "Lava! Get out")

		burning[player] = RunService.Heartbeat:Connect(function(dt)
			if not root.Parent or humanoid.Health <= 0 or not inside(lava, root) then
				burning[player]:Disconnect()
				burning[player] = nil
				return
			end

			humanoid:TakeDamage(lava:GetAttribute("burn") * dt)
		end)
	end)

	lava.Destroying:Connect(function()
		for _, connection in burning do
			connection:Disconnect()
		end
	end)
end

for _, lava in CollectionService:GetTagged("Lava") do
	watchLava(lava)
end

CollectionService:GetInstanceAddedSignal("Lava"):Connect(watchLava)
```

## beside: A pebble that hits the first player in its way
rivet: moves.rivet "on Moves.sling.Pressed" to "test("

`ray` skips the thrower's body and names the player whose body it met. By hand, the parameters are filled each time and the hit part walked up to a player:

```luau
local Players = game:GetService("Players")

local lastSling: { [Player]: number } = {}

Sling.OnServerEvent:Connect(function(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")

	if not root then
		return
	end

	local now = workspace:GetServerTimeNow()

	if lastSling[player] and now < lastSling[player] then
		return
	end

	lastSling[player] = now + SLING_EVERY
	local from = root.Position + Vector3.new(0, 0.5, 0)
	local to = from + root.CFrame.LookVector * SLING_RANGE

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(from, to - from, params)
	trail(from, if result then result.Position else to)

	if not result then
		return
	end

	local model = result.Instance:FindFirstAncestorOfClass("Model")
	local other = model and Players:GetPlayerFromCharacter(model)

	if other then
		knock(other, from, SLING_PUSH)
		Tell:FireClient(other, `{player.Name}'s pebble hit you`)
	end
end)
```

## beside: Who holds the crown
rivet: round.rivet "pub fn score" to "fn colour_of"

`crown.players()` is who is in the crown now. By hand, every player's body is tested against the crown's box each second:

```luau
local Players = game:GetService("Players")

local function score(crown: BasePart)
	local names = {}

	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if root and humanoid and humanoid.Health > 0 and inside(crown, root) then
			table.insert(names, player.Name)
		end
	end

	summit = summitOf(names)
	SummitChanged:FireAllClients(summit)
	crown.Color = colourOf(summit)

	if #names == 1 then
		for _, row in board do
			if row.name == names[1] then
				row.points += 1
				BoardChanged:FireAllClients(board)
			end
		end
	end
end
```

## slip: A handler that expects the part too
hill.rivet: `on lava.entered |player, stay| {` → `on lava.entered |player, stay, part| {`

In Luau, `part` is `nil`, and the handler stops at its first use, on a server, with nobody watching.

## slip: A pebble that may have hit nobody
moves.rivet: `if let other = hit?.player {` → `if let other = hit.player {`

In Luau, a pebble that meets nothing stops the script with "attempt to index nil with 'player'".
