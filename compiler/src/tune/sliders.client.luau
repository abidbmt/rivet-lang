-- Written by `rivet place --sliders`: the panel with the game's sliders on
-- the player's screen. I opens it, and Y goes back and forth between the
-- numbers the game came with and those turned here. In Studio alone.

if not game:GetService("RunService"):IsStudio() then
	return
end

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local OPEN = Enum.KeyCode.I
local COMPARE = Enum.KeyCode.Y

local Panel = require(script.Parent:WaitForChild("Rivet sliders panel")) :: any

-- The list of numbers, each as `rivet dev`'s panel has it (tune.rs).
local first = HttpService:JSONDecode(RIVET_SAID)

local gui = Instance.new("ScreenGui")
gui.Name = "RivetSliders"
-- Under the line with U's word (framework/here.rivet), over the game's own.
gui.DisplayOrder = 999
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local line = Instance.new("TextLabel")
line.Name = "Line"
-- Over what games keep in the corner: bars, a line about the network.
line.AnchorPoint = Vector2.new(0, 1)
line.Position = UDim2.new(0, 12, 1, -64)
line.Size = UDim2.fromOffset(420, 18)
line.BackgroundTransparency = 1
line.TextSize = 13
line.TextColor3 = Color3.new(1, 1, 1)
line.TextTransparency = 0.3
line.TextStrokeTransparency = 0.6
line.TextXAlignment = Enum.TextXAlignment.Left
line.Parent = gui

-- A button that is seen and `Modal` frees a mouse the game holds, and the
-- panel takes the clicks on it.
local side = Instance.new("TextButton")
side.Name = "Panel"
side.AnchorPoint = Vector2.new(1, 0.5)
side.Position = UDim2.new(1, -12, 0.5, 0)
side.Text = ""
side.AutoButtonColor = false
side.BorderSizePixel = 0
side.Modal = true
side.Visible = false
side.Parent = gui

local event: RemoteEvent
local playing, turned = "ours", false

local function write_line()
	line.Text = "I: sliders" .. if turned then `   Y: {playing}` else ""
end

local show = Panel.draw(side, {
	ask = function(path: string, body: any)
		event:FireServer(path, body)
	end,
	mouse = function(): number
		return UserInputService:GetMouseLocation().X
	end,
	key = function(): string
		return COMPARE.Name
	end,
	-- As high as the few need; all of them take the screen's height.
	few = function(count: number?)
		side.Size = if count
			then UDim2.fromOffset(400, 100 + count * Panel.FEW)
			else UDim2.new(0, 440, 1, -80)
	end,
	note = "What you turn is written to Studio's log, for us.",
})
write_line()
show(first)
gui.Parent = (game:GetService("Players").LocalPlayer :: any):WaitForChild("PlayerGui")

event = ReplicatedStorage:WaitForChild("RivetSliders") :: RemoteEvent
event.OnClientEvent:Connect(function(text: string)
	local said = HttpService:JSONDecode(text)
	local before = playing
	playing, turned = said.playing, turned or said.other ~= nil
	write_line()
	show(said)

	-- With the panel closed, the switch is said for a moment.
	if before ~= playing then
		line.TextTransparency, line.TextSize = 0, 20
		task.delay(1.5, function()
			line.TextTransparency, line.TextSize = 0.3, 13
		end)
	end
end)
event:FireServer("hello")

UserInputService.InputBegan:Connect(function(input)
	if UserInputService:GetFocusedTextBox() ~= nil then
		return
	elseif input.KeyCode == OPEN then
		side.Visible = not side.Visible
	elseif input.KeyCode == COMPARE and turned then
		event:FireServer("/compare")
	end
end)
