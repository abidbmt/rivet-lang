# Game 2: Wave defense

Enemies walk a path toward the base, in five waves. Players spend coins on turrets and walls; coins and the best wave are saved between visits.

## beside: A player builds where they aim, the server checks
rivet: main.rivet "fn build"

The server hears the press itself: `on Placing.turret.Pressed |player, aim|` calls `build(player, .Turret, aim.at)`. Rivet makes the RemoteEvent the press comes through, with where the player aimed on a mouse, a gamepad or touch, and drops one whose point is not a finite `Vector3` before a line runs. By hand, the client sends its own remote, and every value is checked:

```luau
local buildRemote = Instance.new("RemoteEvent")
buildRemote.Name = "Build"
buildRemote.Parent = ReplicatedStorage

local KINDS = { Turret = true, Wall = true }

buildRemote.OnServerEvent:Connect(function(player, kind, at)
	-- A client can send anything: check every value by hand.
	if type(kind) ~= "string" or not KINDS[kind] then
		return
	end

	if typeof(at) ~= "Vector3" or at ~= at then
		return
	end

	local progress = profiles[player]

	if progress == nil then
		return
	end

	local data = progress.Data
	local cost = price(kind)

	if data.coins < cost then
		sayRemote:FireClient(player, `A {name(kind)} costs {cost} coins, and you have {data.coins}`)
		return
	end

	local key = keyOf(at)

	if grid[key] ~= nil or at.Magnitude > 120 then
		sayRemote:FireClient(player, "You can't build there")
		return
	end

	local spot = Vector3.new(math.floor(at.X / CELL + 0.5) * CELL, 0, math.floor(at.Z / CELL + 0.5) * CELL)
	local height = if kind == "Turret" then 5 else 3
	local part = Instance.new("Part")
	part.Name = name(kind)
	part.Size = Vector3.new(CELL, height, CELL)
	part.CFrame = CFrame.new(spot + Vector3.new(0, height / 2, 0))
	part.Color = if kind == "Turret" then Color3.fromRGB(60, 120, 230) else Color3.fromRGB(130, 130, 130)
	part.Anchored = true
	part.Parent = workspace
	local building = { kind = kind, owner = player, key = key, center = spot, part = part, health = 40, nextShot = 0 }
	table.insert(buildings, building)
	grid[key] = building
	pay(player, -cost)
end)
```

## beside: An enemy walks, hits or is stunned
rivet: main.rivet "        match enemy.goal {"

`Goal` is an enum whose cases carry their own values: a building only while hitting, an end time only while stunned. The `match` must handle every case.

```luau
for _, enemy in enemies do
	local goal = enemy.goal

	if goal.kind == "Walking" then
		if enemy.next > #PATH then
			baseHealth -= 1
			enemy.health = 0
			continue
		end

		local building = grid[keyOf(enemy.position)]

		if building ~= nil then
			enemy.goal = { kind = "Hitting", building = building, nextSwing = now + SWING }
			continue
		end

		local offset = PATH[enemy.next] - enemy.position

		if offset.Magnitude <= reach then
			enemy.position = PATH[enemy.next]
			enemy.next += 1
		else
			enemy.position += offset.Unit * reach
		end
	elseif goal.kind == "Hitting" then
		if goal.building.health <= 0 then
			enemy.goal = WALKING
		elseif now >= goal.nextSwing then
			goal.building.health -= HIT
			enemy.goal = { kind = "Hitting", building = goal.building, nextSwing = now + SWING }
		end
	elseif goal.kind == "Stunned" then
		if now >= goal.ends then
			enemy.goal = WALKING
		end
	end
end
```

## slip: A case left out of a match
main.rivet: `        Wall => "wall"` → ``

In Luau, a wall's name is `nil`, and the part is named "Part" without a word.

## slip: The wrong kind of value
main.rivet: `build(player, .Turret, aim.at)` → `build(player, .Turret, aim.part)`

In Luau, `build` gets a part, or nothing at the sky, where it expects a Vector3, and the server stops on `at.Magnitude` when a player clicks.

## slip: Server state read on the client
main.rivet: `Text: if note == "" { HINT } else { note },` → `Text: if note == "" { HINT } else { "{note} ({base_health} left)" },`

In Luau, the client's `baseHealth` is a copy of its own that the server never changes, so the screen shows the base at full health while it falls.
