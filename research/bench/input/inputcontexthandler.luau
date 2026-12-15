local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local InputContextHandler = require(ReplicatedStorage.Packages.InputContextHandler)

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

local function show()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	hints.Visible = not touch
	buttons.Visible = touch
end

show()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)

local context = InputContextHandler.new("Fireflies", gui)

local function control(name: string, keyboard: Enum.KeyCode, gamepad: Enum.KeyCode)
	local button = Instance.new("TextButton")
	button.Text = name
	button.Size = UDim2.new(0, 90, 0, 90)
	button.Parent = buttons

	local action = context:CreateAction(name)
		:AddBinding("Keyboard", keyboard)
		:AddBinding("Gamepad", gamepad)
		:AddTouchBinding("Touch", button)

	local label = Instance.new("InputActionLabel")
	label.InputAction = action:GetInstance()
	label.Size = UDim2.new(0, 30, 0, 30)
	label.Parent = hints

	return action
end

local showing = false

control("Swing", Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2):OnPressed(function()
	Swing:FireServer()
end)

control("Jar", Enum.KeyCode.Q, Enum.KeyCode.ButtonY):OnPressed(function()
	Jar:FireServer()
end)

control("Scores", Enum.KeyCode.B, Enum.KeyCode.ButtonX):OnPressed(function()
	showing = not showing
end)

return { showing = function() return showing end } -- bench
