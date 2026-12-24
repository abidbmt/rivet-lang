# Areas and hits

<!-- guide 170
job: lava, a hill to hold, a ray or a swing that hits a player
luau: `Touched` and `GetPlayerFromCharacter`, ZonePlus, `RaycastParams` by hand
-->

Lava that burns while you stand in it, a hill you hold, a pebble that hits the first player in its way. In Luau, that is `Touched` and `TouchEnded`, which fire many times a step and miss players who stand still, `GetPlayerFromCharacter` on every part that bumps, a table of who is in, and `RaycastParams` filled by hand; or ZonePlus or QuickZone. In Rivet, a part says who is in it, and `rivet.hits` finds what a ray or a swing meets.

## Who is in a part

`on part.entered |player, stay|` runs once when a player comes into the part, and not again until they leave. `stay` is a `Lifetime` that ends when they step out, die, leave the game, or when the part goes:

```rivet
tag struct Lava: Part {
    burn: number = 40
}

on Lava.added |lava| {
    on lava.entered |player, stay| {
        let body = player.Character ?? return

        on RunService.Heartbeat until stay |dt| {
            body.Humanoid.TakeDamage(lava.burn * dt)
        }
    }
}
```

```luau,beside
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function inside(part: BasePart, root: BasePart): boolean
	local offset = part.CFrame:PointToObjectSpace(root.Position)
	local half = part.Size / 2 + Vector3.new(1, 3, 1)
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end

-- Touched fires many times a step, and TouchEnded as a walking leg lifts,
-- so each frame asks who stands in it.
local function burn(lava: BasePart, dt: number)
	local damage = lava:GetAttribute("burn")

	if type(damage) ~= "number" then
		damage = 40
	end

	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 and inside(lava, root) then
			humanoid:TakeDamage(damage * dt)
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	for _, lava in CollectionService:GetTagged("Lava") do
		if lava:IsA("BasePart") then
			burn(lava, dt)
		end
	end
end)
```

A player is in a part while their body overlaps the part's box. The body is a box as wide and deep as their root part, from half a stud under their feet up to their head, so standing on a part counts. Only a living character counts. Rivet works this out each frame from where the bodies and the parts are, not from `Touched`, so an anchored part, a part moved by code, or one that is `CanCollide: false` counts the same.

A body can go through a thin part between two frames: a player falling at 120 studs a second moves 2 studs a frame. Rivet follows the way each body went since the last frame, so a fall through a finish line, a dash or a car still comes in, and goes out in the same frame: `entered` runs and its `stay` ends at once. A body put somewhere by code, by `PivotTo` or a spawn, moves without the speed to get there, so a teleport comes into nothing on the way.

A part is its box: a ball or a cylinder counts as the box around it. A part outside the Workspace holds nobody.

A handler that names a value the event doesn't give is an error. In Luau, `part` is `nil`, and the handler stops at its first use:

```rivet,fails
tag struct Lava: Part {
    burn: number = 40
}

on Lava.added |lava| {
    on lava.entered |player, stay, part| {
        print("{player.Name} is in {part.Name}")
    }
}
```

```text
main.rivet:6:36: error[values]: the block of `entered` is given 2 values
  6 |     on lava.entered |player, stay, part| {
    |                                    ^^^^
main.rivet:7:37: error[no-name]: no name `part` here
  7 |         print("{player.Name} is in {part.Name}")
    |                                     ^^^^
   help: `Part` is a type: a value of it is named first, as a function's value `part: Part` or with `let part = ...`
```

## Who is in it now

`part.players()` is the list of who is in it now, worked out at each call:

```rivet
let crown = Part(
    Size: Vector3(14, 6, 14),
    Position: Vector3(0, 3, 0),
    Anchored: true,
    CanCollide: false,
    CanQuery: false,
    Parent: workspace,
)

fn holder() -> Player? {
    let inside = crown.players()

    if inside.len() == 1 {
        inside[1]
    } else {
        nil
    }
}
```

```luau,beside
local crown = Instance.new("Part")
crown.Size = Vector3.new(14, 6, 14)
crown.Position = Vector3.new(0, 3, 0)
crown.Anchored = true
crown.CanCollide = false
crown.CanQuery = false
crown.Parent = workspace

local function holder(): Player?
	local found: Player? = nil

	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 and inside(crown, root) then
			if found then
				return nil -- two in it
			end

			found = player
		end
	end

	return found
end
```

A part that only marks an area says `CanCollide: false`, so players walk through it, and `CanQuery: false`, so rays pass through it.

## Pays once

A coin that pays once destroys itself, which ends its handler:

```rivet
fn drop_coin(at: Vector3) {
    let coin = Part(
        Shape: .Ball,
        Size: Vector3(2, 2, 2),
        Position: at,
        Anchored: true,
        CanCollide: false,
        Parent: workspace,
    )

    on coin.entered |player| {
        coin.Destroy()
        print("{player.Name} took a coin")
    }
}
```

```luau,beside
local function dropCoin(at: Vector3)
	local coin = Instance.new("Part")
	coin.Shape = Enum.PartType.Ball
	coin.Size = Vector3.new(2, 2, 2)
	coin.Position = at
	coin.Anchored = true
	coin.CanCollide = false
	coin.Parent = workspace

	local taken = false -- several parts of a body touch it in the same step

	coin.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)

		if taken or player == nil then
			return
		end

		taken = true
		coin:Destroy()
		print(`{player.Name} took a coin`)
	end)
end
```

## Rays and swings

`rivet.hits`, part of Rivet's framework, has three:

- `ray(from, to, except: [body])` gives the first part a ray meets, as a `Hit`: the `part`, the point `at`, the face's `normal`, and the `player` whose body it is, or `nil`. It skips each Instance in `except` and all inside it. As on Roblox, a ray passes through a part it starts inside or exactly on the face of, and misses one whose face it ends on; but a point found with a turned part's `CFrame` can be a hair outside its face, so to find what is under a part, put the part in `except`.
- `player_of(part)` is the player whose character holds a part, however deep.
- `players_near(at, reach, except: [player])` is every living player whose root is within `reach` studs of `at`, nearest first.

```rivet
use rivet.hits.{ray, players_near}

fn sling(player: Player) {
    let body = player.Character ?? return
    let root = body.HumanoidRootPart
    let hit = ray(root.Position, root.Position + root.CFrame.LookVector * 90, except: [body]) ?? return

    if let other = hit.player {
        print("{player.Name} hit {other.Name}")
    }
}

fn shove(player: Player) {
    let root = player.Character?.HumanoidRootPart ?? return

    for other in players_near(root.Position + root.CFrame.LookVector * 3, 3.5, except: [player]) {
        print("{player.Name} shoves {other.Name}")
    }
}
```

```luau,beside
local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function sling(player: Player)
	local root = rootOf(player)

	if root == nil then
		return
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character :: Instance }
	local hit = workspace:Raycast(root.Position, root.CFrame.LookVector * 90, params)

	if hit == nil then
		return
	end

	-- An accessory's Handle is deeper: walk up to a character
	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	local other = model and Players:GetPlayerFromCharacter(model)

	if other then
		print(`{player.Name} hit {other.Name}`)
	end
end

local function shove(player: Player)
	local root = rootOf(player)

	if root == nil then
		return
	end

	local at = root.Position + root.CFrame.LookVector * 3
	local near: { { player: Player, studs: number } } = {}

	for _, other in Players:GetPlayers() do
		local there = rootOf(other)
		local character = other.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if other ~= player and there and humanoid and humanoid.Health > 0 then
			local studs = (there.Position - at).Magnitude

			if studs <= 3.5 then
				table.insert(near, { player = other, studs = studs })
			end
		end
	end

	table.sort(near, function(a, b)
		return a.studs < b.studs
	end)

	for _, each in near do
		print(`{player.Name} shoves {each.player.Name}`)
	end
end
```

`workspace.Raycast` is there too, for what `ray` doesn't do. It gives a `RaycastResult?`, and a `RaycastParams`' fields are set as an Instance's are.

A ray may meet nothing, so its hit is optional:

```rivet,fails
use rivet.hits.{ray}

fn sling(from: Vector3, to: Vector3) {
    let hit = ray(from, to)
    print(hit.part.Name)
}
```

```text
main.rivet:5:11: error[maybe-nil]: `hit` may be nil (Hit?), so it has no `part`
  5 |     print(hit.part.Name)
    |           ^^^
   help: handle the nil where `hit` is made: `let hit = ray(from, to) ?? return`
```

## Testing it

None of this needs Roblox's physics, so a test moves players and checks, off Roblox and on a real server alike:

```rivet
test("lava burns while you stand in it") {
    Lava.add(Part(
        Size: Vector3(10, 1, 10),
        Position: Vector3(0, 0.5, 40),
        Anchored: true,
        Parent: workspace,
    ))

    let ana = await join("Ana", at: Vector3(0, 3, 40))
    await task.wait(0.5)
    expect(ana.Character!.Humanoid.Health < 100)
}

test("the crown holds whoever stands in it") {
    let bo = await join("Bo", at: Vector3(0, 3, 0))
    await task.wait(0.1)
    expect(holder() == bo)
}
```

[Testing](testing.md) has more on tests with players.
