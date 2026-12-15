local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local OmrezKeyBind = require(ReplicatedStorage.Packages.OmrezKeyBind)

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

local KEYS = {
	Swing = { PC = Enum.UserInputType.MouseButton1, Gamepad = Enum.KeyCode.ButtonR2 },
	Jar = { PC = Enum.KeyCode.Q, Gamepad = Enum.KeyCode.ButtonY },
	Scores = { PC = Enum.KeyCode.B, Gamepad = Enum.KeyCode.ButtonX },
}

local actions = {}
local labels: { [string]: TextLabel } = {}

for name, keys in KEYS do
	local button = Instance.new("TextButton")
	button.Text = name
	button.Size = UDim2.new(0, 90, 0, 90)
	button.Parent = buttons

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 30)
	label.BackgroundTransparency = 1
	label.Parent = hints
	labels[name] = label

	actions[name] = {
		PC = { Input = keys.PC },
		Gamepad = { Input = keys.Gamepad },
		Button = { Button = button },
	}
end

OmrezKeyBind.CreateContexts({ Gameplay = actions })

local function show()
	local preferred = UserInputService.PreferredInput
	hints.Visible = preferred ~= Enum.PreferredInput.Touch
	buttons.Visible = preferred == Enum.PreferredInput.Touch
	for name, keys in KEYS do
		labels[name].Text = if preferred == Enum.PreferredInput.Gamepad then keys.Gamepad.Name else keys.PC.Name
	end
end

show()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)

local showing = false

OmrezKeyBind.BindToActionActivated("Swing", function()
	Swing:FireServer()
end)

OmrezKeyBind.BindToActionActivated("Jar", function()
	Jar:FireServer()
end)

OmrezKeyBind.BindToActionActivated("Scores", function()
	showing = not showing
end)

return { showing = function() return showing end, hint = function() return labels.Swing.Text end } -- bench
