# Game 16: Cove

A beach at low tide. Sweep a metal detector over the sand, dig where it beeps loudest, and a chest rises with what was buried. Roblox's own children are typed, and a client waits for what a model holds with one `await`.

## beside: A chest a client waits for, whole
rivet: treasure.rivet "client remote fn unearthed"

`type Chest = Model { Base: BasePart { Glow: PointLight } ... }` declares what a chest holds. `await chest as? Chest` waits until every child is there, with the right class, and then `whole.Base.Glow` reads with no string and no `nil` check. By hand, each child is a `WaitForChild` with a timeout and a class check.

```luau
unearthedRemote.OnClientEvent:Connect(function(chest: Instance?, find: string)
	if chest == nil or not chest:IsA("Model") then
		return
	end

	-- The model can arrive before its parts: wait for each, but not forever.
	local base = chest:WaitForChild("Base", 5)
	local lid = chest:WaitForChild("Lid", 5)
	local prize = chest:WaitForChild("Prize", 5)

	if not (base and base:IsA("BasePart") and lid and lid:IsA("BasePart") and prize and prize:IsA("BasePart")) then
		return
	end

	local glow = base:WaitForChild("Glow", 5)

	if not (glow and glow:IsA("PointLight")) then
		return
	end

	local hinge = base.CFrame * CFrame.new(0, 0.8, 1)
	glow.Brightness = 3
	local sign = Instance.new("BillboardGui")
	sign.Size = UDim2.new(0, 160, 0, 40)
	sign.StudsOffset = Vector3.new(0, 4, 0)
	sign.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Text = `+{worth(find)}`
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = findColor(find)
	label.TextStrokeTransparency = 0.3
	label.TextScaled = true
	label.Font = Enum.Font.BuilderSansBold
	label.Parent = sign
	sign.Parent = prize

	for step = 1, 12 do
		lid.CFrame = hinge * CFrame.Angles(math.rad(step * 9), 0, 0) * CFrame.new(0, 0.3, -1)
		prize.CFrame = prize.CFrame * CFrame.new(0, 0.12, 0)
		task.wait(0.03)
	end
end)
```

## slip: A child's name misspelt
treasure.rivet: `    whole.Base.Glow.Brightness = 3` → `    whole.Base.Light.Brightness = 3`

In Luau, `Base.Light` stops the client's handler with "Light is not a valid member of Part", only when a chest is dug up.

## slip: A child that may be missing
treasure.rivet: `    Lid: BasePart` → `    Lid: BasePart?`

In Luau, nothing tells the code a child might not be there until a player sees the error.

## slip: A backpack read as always there
detector.rivet: `        let pack = await player.Backpack ?? return` → `        let pack = player.Backpack`

In Luau, `player.Backpack` is a child that comes after the player does, and reading it too early stops the script.
