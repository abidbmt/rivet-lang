-- Each function needs another of Roblox's globals.
local Players = game:GetService("Players")
local Parts = require(script.Parts)

local tools = {}

function tools.later(seconds: number, run: () -> ())
	task.delay(seconds, run)
end

function tools.clock(): number
	return os.clock()
end

function tools.half(of: Vector3): Vector3
	return Vector3.new(of.X / 2, of.Y / 2, of.Z / 2)
end

function tools.label(text: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Text = text
	label.Size = UDim2.fromOffset(200, 50)
	label.TextColor3 = Color3.new(1, 1, 1)
	label.BackgroundColor3 = Color3.new(0, 0, 0)
	return label
end

function tools.sum(): number
	return Parts.sum
end

function tools.me(): string
	local player = Players.LocalPlayer
	return if player == nil then "the server" else player.Name
end

return tools
