local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Swing = ReplicatedStorage:WaitForChild("Swing") :: RemoteEvent
local Jar = ReplicatedStorage:WaitForChild("Jar") :: RemoteEvent

type Device = "Keyboard" | "Gamepad" | "Touch"

local KEYS = {
	swing = { Keyboard = Enum.UserInputType.MouseButton1, Gamepad = Enum.KeyCode.ButtonR2, Touch = "Swing" },
	jar = { Keyboard = Enum.KeyCode.Q, Gamepad = Enum.KeyCode.ButtonY, Touch = "Jar" },
	scores = { Keyboard = Enum.KeyCode.B, Gamepad = Enum.KeyCode.ButtonX, Touch = "Scores" },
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

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	for name, keys in KEYS do
		if input.KeyCode == keys.Gamepad or input.KeyCode == keys.Keyboard or input.UserInputType == keys.Keyboard then
			act(name)
		end
	end
end)

local function device(): Device
	local preferred = UserInputService.PreferredInput
	if preferred == Enum.PreferredInput.Touch then
		return "Touch"
	elseif preferred == Enum.PreferredInput.Gamepad then
		return "Gamepad"
	end
	return "Keyboard"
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
	button.Text = keys.Touch
	button.Size = UDim2.new(0, 90, 0, 90)
	button.Parent = buttons
	button.Activated:Connect(function()
		act(name)
	end)
end

local function show()
	local now = device()
	hints.Visible = now ~= "Touch"
	buttons.Visible = now == "Touch"
	for name, keys in KEYS do
		local key = keys[now]
		labels[name].Text = if typeof(key) == "EnumItem" then key.Name else ""
	end
end

show()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)

return { showing = function() return showing end, hint = function() return labels.swing.Text end } -- bench
