local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Input = require(ReplicatedStorage.Packages.PraxisInput)

local Swing = ReplicatedStorage:WaitForChild("Swing") :: RemoteEvent
local Jar = ReplicatedStorage:WaitForChild("Jar") :: RemoteEvent

local KEYS = {
	swing = { keyboard = Enum.UserInputType.MouseButton1, gamepad = Enum.KeyCode.ButtonR2, touch = "Swing" },
	jar = { keyboard = Enum.KeyCode.Q, gamepad = Enum.KeyCode.ButtonY, touch = "Jar" },
	scores = { keyboard = Enum.KeyCode.B, gamepad = Enum.KeyCode.ButtonX, touch = "Scores" },
}

local showing = false

local function act(name: string)
	if name == "swing" then
		Swing:FireServer()
	elseif name == "jar" then
		Jar:FireServer()
	elseif name == "scores" then
		showing = not showing
	end
end

local mouse = Input.Mouse.new()
local keyboard = Input.Keyboard.new()
local gamepad = Input.Gamepad.new()

mouse.LeftDown:Connect(function(processed)
	if not processed then
		act("swing")
	end
end)

keyboard.KeyDown:Connect(function(key, processed)
	if processed then
		return
	end
	for name, keys in KEYS do
		if keys.keyboard == key then
			act(name)
		end
	end
end)

gamepad.ButtonDown:Connect(function(key, processed)
	if processed then
		return
	end
	for name, keys in KEYS do
		if keys.gamepad == key then
			act(name)
		end
	end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "Controls"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local hints = Instance.new("Frame")
hints.Size = UDim2.new(0, 220, 0, 102)
hints.Position = UDim2.new(0, 16, 1, -118)
hints.BackgroundTransparency = 1
hints.Parent = gui
Instance.new("UIListLayout").Parent = hints

local buttons = Instance.new("Frame")
buttons.Size = UDim2.new(0, 90, 0, 290)
buttons.Position = UDim2.new(1, -106, 1, -306)
buttons.BackgroundTransparency = 1
buttons.Parent = gui
Instance.new("UIListLayout").Parent = buttons

local labels: { [string]: TextLabel } = {}

for name, keys in KEYS do
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 30)
	label.BackgroundTransparency = 1
	label.Parent = hints
	labels[name] = label

	local button = Instance.new("TextButton")
	button.Text = keys.touch
	button.Size = UDim2.new(0, 90, 0, 90)
	button.Parent = buttons
	button.Activated:Connect(function()
		act(name)
	end)
end

Input.PreferredInput.observe(function(preferred)
	hints.Visible = preferred ~= Enum.PreferredInput.Touch
	buttons.Visible = preferred == Enum.PreferredInput.Touch
	for name, keys in KEYS do
		labels[name].Text = if preferred == Enum.PreferredInput.Gamepad then keys.gamepad.Name else keys.keyboard.Name
	end
	return nil
end)

return { showing = function() return showing end, hint = function() return labels.swing.Text end } -- bench
