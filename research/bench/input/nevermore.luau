local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local require = require(ReplicatedStorage.Packages.Nevermore.maid.Shared.loader).load(ReplicatedStorage.Packages.Nevermore.maid.Shared) -- bench

local InputKeyMap = require("InputKeyMap")
local InputKeyMapList = require("InputKeyMapList")
local InputModeTypes = require("InputModeTypes")
local InputTypeUtils = require("InputTypeUtils")
local Maid = require("Maid")
local Rx = require("Rx")

local Swing = ReplicatedStorage:WaitForChild("Swing") :: RemoteEvent
local Jar = ReplicatedStorage:WaitForChild("Jar") :: RemoteEvent

local function keys(name: string, keyboard: any, gamepad: Enum.KeyCode)
	return InputKeyMapList.new(name, {
		InputKeyMap.new(InputModeTypes.KeyboardAndMouse, { keyboard }),
		InputKeyMap.new(InputModeTypes.Gamepads, { gamepad }),
		InputKeyMap.new(InputModeTypes.Touch, { InputTypeUtils.createRobloxTouchButton() }),
	}, { bindingName = name, rebindable = false })
end

local KEYS = {
	Swing = keys("Swing", Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2),
	Jar = keys("Jar", Enum.KeyCode.Q, Enum.KeyCode.ButtonY),
	Scores = keys("Scores", Enum.KeyCode.B, Enum.KeyCode.ButtonX),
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

local maid = Maid.new()

for name, list in KEYS do
	maid:GiveTask(Rx.combineLatest({
		isRobloxTouchButton = list:ObserveIsRobloxTouchButton(),
		inputEnumsList = list:ObserveInputEnumsList(),
	}):Subscribe(function(state)
		ContextActionService:BindActionAtPriority(
			name,
			handle,
			state.isRobloxTouchButton,
			Enum.ContextActionPriority.High.Value,
			unpack(state.inputEnumsList)
		)
		ContextActionService:SetTitle(name, name)
	end))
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

for name in KEYS do
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 30)
	label.BackgroundTransparency = 1
	label.Parent = hints
	labels[name] = label
end

local function show()
	local preferred = UserInputService.PreferredInput
	local mode = if preferred == Enum.PreferredInput.Gamepad then InputModeTypes.Gamepads else InputModeTypes.KeyboardAndMouse
	hints.Visible = preferred ~= Enum.PreferredInput.Touch
	for name, list in KEYS do
		local key = list:GetInputTypesList(mode)[1]
		labels[name].Text = if typeof(key) == "EnumItem" then key.Name else ""
	end
end

show()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)

return { showing = function() return showing end, hint = function() return labels.Swing.Text end } -- bench
