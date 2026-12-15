local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Swing = ReplicatedStorage:WaitForChild("Swing") :: RemoteEvent
local Jar = ReplicatedStorage:WaitForChild("Jar") :: RemoteEvent

local KEYS = {
	Swing = { Keyboard = Enum.UserInputType.MouseButton1, Gamepad = Enum.KeyCode.ButtonR2 },
	Jar = { Keyboard = Enum.KeyCode.Q, Gamepad = Enum.KeyCode.ButtonY },
	Scores = { Keyboard = Enum.KeyCode.B, Gamepad = Enum.KeyCode.ButtonX },
}

local showing = false

local function handle(name: string, state: Enum.UserInputState): Enum.ContextActionResult
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if name == "Swing" then
		Swing:FireServer()
	elseif name == "Jar" then
		Jar:FireServer()
	elseif name == "Scores" then
		showing = not showing
	end
	return Enum.ContextActionResult.Sink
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

local labels: { [string]: TextLabel } = {}

for name, keys in KEYS do
	ContextActionService:BindAction(name, handle, true, keys.Keyboard, keys.Gamepad)
	ContextActionService:SetTitle(name, name)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 30)
	label.BackgroundTransparency = 1
	label.Parent = hints
	labels[name] = label
end

local function show()
	local preferred = UserInputService.PreferredInput
	hints.Visible = preferred ~= Enum.PreferredInput.Touch
	for name, keys in KEYS do
		local key = if preferred == Enum.PreferredInput.Gamepad then keys.Gamepad else keys.Keyboard
		labels[name].Text = key.Name
	end
end

show()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)

return { showing = function() return showing end, hint = function() return labels.Swing.Text end } -- bench
