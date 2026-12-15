local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Combo = require(ReplicatedStorage.Packages.Combo)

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

-- The actions are Combo's own file, Actions.luau, which the game edits.
local combo = Combo.new()

for _, name in { "Swing", "Jar", "Scores" } do
	combo:AddSequence({ Name = name, Sequence = { { Input = name } }, Priority = 1 })

	local action = combo._Context:FindFirstChild(name) :: InputAction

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
end

local showing = false

combo:GetSignal("Swing"):Connect(function()
	Swing:FireServer()
end)

combo:GetSignal("Jar"):Connect(function()
	Jar:FireServer()
end)

combo:GetSignal("Scores"):Connect(function()
	showing = not showing
end)

return { showing = function() return showing end } -- bench
