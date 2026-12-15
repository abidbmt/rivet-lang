local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Axis = require(ReplicatedStorage.Packages.Axis)

local Swing = ReplicatedStorage:WaitForChild("Swing") :: RemoteEvent
local Jar = ReplicatedStorage:WaitForChild("Jar") :: RemoteEvent

local KEYS = {
	swing = { keyboard = Enum.UserInputType.MouseButton1, gamepad = Enum.KeyCode.ButtonR2, touch = "Swing" },
	jar = { keyboard = Enum.KeyCode.Q, gamepad = Enum.KeyCode.ButtonY, touch = "Jar" },
	scores = { keyboard = Enum.KeyCode.B, gamepad = Enum.KeyCode.ButtonX, touch = "Scores" },
}

local inputs = {}
for name, keys in KEYS do
	inputs[name] = Axis.input({ keys.keyboard, keys.gamepad })
end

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

	local release: (() -> ())? = nil
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and not release then
			release = inputs[name]:hold(1)
		end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and release then
			release()
			release = nil
		end
	end)
end

local function show()
	local device = Axis.device()
	hints.Visible = device ~= "Touch"
	buttons.Visible = device == "Touch"
	for name, keys in KEYS do
		labels[name].Text = if device == "Gamepad" then keys.gamepad.Name else keys.keyboard.Name
	end
end

show()
UserInputService.LastInputTypeChanged:Connect(show)

local showing = false

RunService.PreRender:Connect(function()
	Axis.update(inputs)
	if inputs.swing:pressed() then
		Swing:FireServer()
	end
	if inputs.jar:pressed() then
		Jar:FireServer()
	end
	if inputs.scores:pressed() then
		showing = not showing
	end
end)

return { showing = function() return showing end, hint = function() return labels.swing.Text end } -- bench
