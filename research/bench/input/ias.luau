local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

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

local context = Instance.new("InputContext")
context.Name = "Fireflies"
context.Parent = gui

local function action(name: string, keyboard: Enum.KeyCode, gamepad: Enum.KeyCode): InputAction
	local action = Instance.new("InputAction")
	action.Name = name

	for _, key in { keyboard, gamepad } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end

	local button = Instance.new("TextButton")
	button.Text = name
	button.Size = UDim2.new(0, 90, 0, 90)
	button.Parent = buttons
	local touch = Instance.new("InputBinding")
	touch.UIButton = button
	touch.Parent = action

	local label = Instance.new("InputActionLabel")
	label.InputAction = action
	label.Size = UDim2.new(0, 30, 0, 30)
	label.Parent = hints

	action.Parent = context
	return action
end

local swing = action("Swing", Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2)
local jar = action("Jar", Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
local scores = action("Scores", Enum.KeyCode.B, Enum.KeyCode.ButtonX)

local showing = false

swing.Pressed:Connect(function()
	Swing:FireServer()
end)

jar.Pressed:Connect(function()
	Jar:FireServer()
end)

scores.Pressed:Connect(function()
	showing = not showing
end)

return { showing = function() return showing end } -- bench
