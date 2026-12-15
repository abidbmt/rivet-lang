local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Inputter = require(ReplicatedStorage.Packages.Inputter)

local Swing = ReplicatedStorage:WaitForChild("Swing") :: RemoteEvent
local Jar = ReplicatedStorage:WaitForChild("Jar") :: RemoteEvent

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
local keys: { [string]: { keyboard: string, gamepad: string } } = {}

local function control(name: string, keyboard: Enum.KeyCode | Enum.UserInputType, gamepad: Enum.KeyCode)
	local button = Instance.new("TextButton")
	button.Text = name
	button.Size = UDim2.new(0, 90, 0, 90)
	button.Parent = buttons

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 30)
	label.BackgroundTransparency = 1
	label.Parent = hints
	labels[name] = label
	keys[name] = { keyboard = keyboard.Name, gamepad = gamepad.Name }

	return Inputter.new(name, {
		Inputter.Trigger.PRESS({ Input = keyboard }),
		Inputter.Trigger.PRESS({ Input = gamepad }),
		Inputter.Trigger.PRESS({ Input = button }),
	})
end

local swing = control("Swing", Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
local jar = control("Jar", Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
local scores = control("Scores", Enum.KeyCode.B, Enum.KeyCode.ButtonX)

local function show()
	local preferred = UserInputService.PreferredInput
	hints.Visible = preferred ~= Enum.PreferredInput.Touch
	buttons.Visible = preferred == Enum.PreferredInput.Touch
	for name, label in labels do
		label.Text = if preferred == Enum.PreferredInput.Gamepad then keys[name].gamepad else keys[name].keyboard
	end
end

show()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)

local showing = false

swing.OnActivated:Connect(function()
	Swing:FireServer()
end)

jar.OnActivated:Connect(function()
	Jar:FireServer()
end)

scores.OnActivated:Connect(function()
	showing = not showing
end)

return { showing = function() return showing end, hint = function() return labels.Swing.Text end } -- bench
