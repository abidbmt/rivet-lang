local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Spark = require(ReplicatedStorage.Packages.Spark)

local Actions = Spark.Actions
local InputState = Spark.InputState

local Swing = ReplicatedStorage:WaitForChild("Swing") :: RemoteEvent
local Jar = ReplicatedStorage:WaitForChild("Jar") :: RemoteEvent

local inputState = InputState.new()

local actions = (Actions.new({ "swing", "jar", "scores" }) :: any) :: Spark.Actions<"swing" | "jar" | "scores">
actions:setRebuildBindings(function(bindings)
	bindings:bind("swing", Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
	bindings:bind("jar", Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
	bindings:bind("scores", Enum.KeyCode.B, Enum.KeyCode.ButtonX)
end)

RunService:BindToRenderStep("Spark", Enum.RenderPriority.Input.Value, function()
	actions:update(inputState)
	inputState:clear()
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

for _, action in { "swing", "jar", "scores" } do
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 30)
	label.BackgroundTransparency = 1
	label.Parent = hints
	labels[action] = label

	local button = Instance.new("TextButton")
	button.Text = string.upper(string.sub(action, 1, 1)) .. string.sub(action, 2)
	button.Size = UDim2.new(0, 90, 0, 90)
	button.Parent = buttons

	local hold = nil

	button.InputBegan:Connect(function(inputObject)
		if inputObject.UserInputState ~= Enum.UserInputState.Begin then
			return
		end

		if hold == nil then
			local connection = RunService.PreRender:Connect(function()
				actions:press(action)
			end)

			hold = {
				connection = connection,
				inputObject = inputObject,
			}
		end
	end)

	button.InputEnded:Connect(function(inputObject)
		if hold ~= nil and hold.inputObject == inputObject then
			hold.connection:Disconnect()
			hold = nil
		end
	end)
end

local function show()
	local preferred = UserInputService.PreferredInput
	hints.Visible = preferred ~= Enum.PreferredInput.Touch
	buttons.Visible = preferred == Enum.PreferredInput.Touch
	local devices = if preferred == Enum.PreferredInput.Gamepad then { "Gamepad" } else { "Keyboard", "Mouse" }
	for action, label in labels do
		local inputs = actions:getInputsByDevices(action, devices)
		label.Text = if inputs[1] then inputs[1].Name else ""
	end
end

show()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)

local showing = false

actions:justPressedSignal("swing"):connect(function()
	Swing:FireServer()
end)

actions:justPressedSignal("jar"):connect(function()
	Jar:FireServer()
end)

actions:justPressedSignal("scores"):connect(function()
	showing = not showing
end)

return { showing = function() return showing end, hint = function() return labels.swing.Text end } -- bench
