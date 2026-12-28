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
-- Over U's word, which lies over the bars games keep in the corner.
line.AnchorPoint = Vector2.new(0, 1)
line.Position = UDim2.new(0, 12, 1, -112)
line.AutomaticSize = Enum.AutomaticSize.XY
line.BackgroundColor3 = Color3.new(0, 0, 0)
line.BackgroundTransparency = 0.55
line.Font = Enum.Font.BuilderSansBold
line.TextSize = 15
line.TextColor3 = Color3.new(1, 1, 1)
line.TextTransparency = 0.1
line.TextStrokeTransparency = 0.7
line.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 4)
corner.Parent = line

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.PaddingTop = UDim.new(0, 4)
padding.PaddingBottom = UDim.new(0, 4)
padding.Parent = line

-- A button that is seen and `Modal` frees a mouse the game holds, and the
-- panel takes the clicks on it.
local side = Instance.new("TextButton")
side.Name = "Panel"
-- High up, under Roblox's own buttons: what one watches stands lower.
side.AnchorPoint = Vector2.new(1, 0)
side.Position = UDim2.new(1, -12, 0, 64)
side.Size = UDim2.new(0, 440, 1, -76)
side.Text = ""
side.AutoButtonColor = false
side.BorderSizePixel = 0
side.Modal = true
side.Visible = false
side.Parent = gui
Panel.free(side)

local most = Instance.new("UISizeConstraint")
most.Parent = side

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
	-- As high as the few need, and never higher than the screen: the buttons
	-- stand at its foot. All of them take the screen's height.
	few = function(count: number?)
		most.MaxSize = Vector2.new(440, if count then 134 + count * Panel.FEW else math.huge)
	end,
	note = "Lasts until you stop. Claude gets only what you send.",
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
			line.TextTransparency, line.TextSize = 0.1, 15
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
