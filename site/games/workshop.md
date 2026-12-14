# Game 6: Workshop

Strike the anvil for gears, hire helpers who make gears for you, sharpen the hammer, and climb the board. The screen follows the saved workshop with no line that sets a property after a change.

## beside: A shop row that keeps itself up to date
rivet: main.rivet "client fn shop_row"

An Instance's children go in a block after it. A property that reads something that changes, such as `have(helper)` or `Workshop.mine.gears`, follows it: when the server sends the workshop, the row's count, price and colour change with it. By hand, the row is built in one place and set again in another, after every change.

```luau
local function shopRow(helper: string): Frame
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 64)
	row.BackgroundColor3 = PANEL
	row.LayoutOrder = gives(helper)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = row
	local title = Instance.new("TextLabel")
	title.Position = UDim2.new(0, 12, 0, 6)
	title.Size = UDim2.new(1, -128, 0, 30)
	title.BackgroundTransparency = 1
	title.TextColor3 = LIGHT
	title.TextScaled = true
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Font = Enum.Font.BuilderSansBold
	title.Parent = row
	local rate = Instance.new("TextLabel")
	rate.Text = `+{gives(helper)} gears a second`
	rate.Position = UDim2.new(0, 12, 0, 36)
	rate.Size = UDim2.new(1, -128, 0, 20)
	rate.BackgroundTransparency = 1
	rate.TextColor3 = BRASS
	rate.TextScaled = true
	rate.TextXAlignment = Enum.TextXAlignment.Left
	rate.Parent = row
	local buy = Instance.new("TextButton")
	buy.Position = UDim2.new(1, -104, 0.5, -20)
	buy.Size = UDim2.new(0, 92, 0, 40)
	buy.TextColor3 = LIGHT
	buy.TextScaled = true
	buy.Font = Enum.Font.BuilderSansBold
	buy.Parent = row
	local buyCorner = Instance.new("UICorner")
	buyCorner.CornerRadius = UDim.new(0, 6)
	buyCorner.Parent = buy

	buy.Activated:Connect(function()
		hireRemote:FireServer(helper)
	end)

	-- Set again whenever the server sends the workshop.
	local function update()
		local cost = cost(helper)
		title.Text = `{helperName(helper)}  x{have(helper)}`
		buy.Text = short(cost)
		buy.BackgroundColor3 = if mine.gears >= cost then GREEN else GREY
	end

	update()
	table.insert(updaters, update)
	return row
end

workshopRemote.OnClientEvent:Connect(function(workshop)
	mine = workshop

	for _, update in updaters do
		update()
	end
end)
```

## slip: The client changes what the server saves
main.rivet: `            hire(helper)` → `            Workshop.mine.gears -= cost(helper)`

In Luau, the client's copy changes, the server's doesn't, and the screen shows gears the player doesn't have until the next send.

## slip: A typo in a name
main.rivet: `Text: "+{gives(helper)} gears a second",` → `Text: "+{gives(helpr)} gears a second",`

In Luau, `helpr` is a global that reads `nil`, and the shop stops when it is first drawn.

## slip: A helper's name sent where a helper is wanted
main.rivet: `            hire(helper)` → `            hire(helper_name(helper))`

In Luau, the server gets "Steam engine" where it checks for "Engine", and drops that hire with no word.
