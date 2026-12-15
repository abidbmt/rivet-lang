# Game 19: Fireflies

A meadow at night, and fireflies drifting over it in three colours. Swing your net to catch one, worth double in a jar of its colour, and catch the most in 90 seconds. Every control is written once and works with a keyboard and mouse, a gamepad and a phone's touch buttons; the hints show each device's own key, and the screen grows on a TV and shrinks on a phone.

## beside: The controls, for every device
rivet: round.rivet "pub input struct Net"

One declaration. Rivet makes Roblox's input actions from it on each client, a touch button for each, and the remote that sends each press to the server, which checks it. By hand, the same takes the actions and their bindings on the client, the touch buttons, the remote and the server's checks:

```luau
-- Client: Controls.client.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local remote = ReplicatedStorage:WaitForChild("NetInput")
local context = Instance.new("InputContext")
context.Name = "Net"

local touchGui = Instance.new("ScreenGui")
touchGui.Name = "TouchButtons"
touchGui.ResetOnSpawn = false
touchGui.Enabled = UserInputService.PreferredInput == Enum.PreferredInput.Touch

UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	touchGui.Enabled = UserInputService.PreferredInput == Enum.PreferredInput.Touch
end)

touchGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function action(index: number, name: string, keys: { Enum.KeyCode }, text: string, y: number)
	local a = Instance.new("InputAction")
	a.Name = name
	a.Type = Enum.InputActionType.Bool

	for _, key in keys do
		local b = Instance.new("InputBinding")
		b.KeyCode = key
		b.Parent = a
	end

	local button = Instance.new("TextButton")
	button.Text = text
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(1, -16, y, 0)
	button.Size = UDim2.new(0.12, 0, 0.12, 0)
	button.SizeConstraint = Enum.SizeConstraint.RelativeYY
	button.Parent = touchGui

	local touch = Instance.new("InputBinding")
	touch.UIButton = button
	touch.Parent = a

	a.StateChanged:Connect(function(on)
		remote:FireServer(index, on == true)
	end)

	a.Parent = context
	return a
end

action(1, "swing", { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 }, "Swing", 0.6)
action(2, "jar", { Enum.KeyCode.Q, Enum.KeyCode.ButtonY }, "Jar", 0.45)
context.Parent = ReplicatedStorage
```

```luau
-- Server: Controls.server.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local remote = Instance.new("RemoteEvent")
remote.Name = "NetInput"
remote.Parent = ReplicatedStorage

local Controls = {
	swingPressed = Instance.new("BindableEvent"),
	jarPressed = Instance.new("BindableEvent"),
}

local held: { [Player]: { boolean } } = {}
local calls: { [Player]: { count: number, since: number } } = {}

remote.OnServerEvent:Connect(function(player, index, on)
	if type(index) ~= "number" or (index ~= 1 and index ~= 2) or type(on) ~= "boolean" then
		return
	end

	local c = calls[player]
	local now = os.clock()

	if c == nil or now - c.since >= 1 then
		c = { count = 0, since = now }
		calls[player] = c
	end

	c.count += 1

	if c.count > 60 then
		return
	end

	local mine = held[player] or { false, false }
	held[player] = mine

	if mine[index] == on then
		return
	end

	mine[index] = on

	if on then
		(if index == 1 then Controls.swingPressed else Controls.jarPressed):Fire(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	held[player] = nil
	calls[player] = nil
end)

return Controls
```

## beside: A screen that fits the device
rivet: screen.rivet "client fn scale"

The scale follows the display: Rivet sets it again when Roblox's `ViewportDisplaySize` changes, as it does when a `var` changes. By hand, each property that reads it needs its own signal:

```luau
local GuiService = game:GetService("GuiService")

local function scale(): number
	local size = GuiService.ViewportDisplaySize

	if size == Enum.DisplaySize.Small then
		return 0.8
	elseif size == Enum.DisplaySize.Large then
		return 1.6
	end

	return 1
end

local uiScale = Instance.new("UIScale")
uiScale.Scale = scale()
uiScale.Parent = screenGui

GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(function()
	uiScale.Scale = scale()
end)
```

## beside: A test that presses with every device
rivet: round.rivet "a swing catches the nearest firefly"

The test runs off Roblox on Rivet's stand-in server: `press` sets each action bound to that key as Roblox would, and sends it as the player's client does, through the server's checks. By hand, input runs only with a player at the keys, so it is tested by playing, once per device.

```luau
-- By hand: no test. In Studio, Test > Start with the Device Emulator, once with a mouse,
-- once with a gamepad plugged in, once as a phone, and a firefly placed by hand each time.
```

## slip: A control with no gamepad button
round.rivet: `    @keys(.Q, .ButtonY, touch: "Jar")` → `    @keys(.Q, touch: "Jar")`

In Luau, the jar is missing on a gamepad and on a console, and nothing says so until a player there tries.

## slip: A test that presses a key the server doesn't hear
round.rivet: `    press(bo, .ButtonY)` → `    press(bo, .ButtonX)`

In Luau, a test standing in for input names a key with nothing bound to it, does nothing, and fails on what it expected, or passes by chance.

## slip: A stick read as a button
round.rivet: `    swing: bool` → `    swing: Vector2`

In Luau, a Direction2D action bound to a single key or trigger never moves, and the net never swings.
