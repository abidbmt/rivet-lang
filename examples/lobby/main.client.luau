--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_status = rivet_remotes:WaitForChild("status")
local remote_shout = rivet_remotes:WaitForChild("shout")
local remote_knocked = rivet_remotes:WaitForChild("knocked")
local status_label = Instance.new("TextLabel")
status_label.Size = UDim2.new(0, 420, 0, 36)
status_label.Position = UDim2.new(0.5, -210, 0, 12)
status_label.BackgroundTransparency = 0.4
status_label.TextScaled = true
status_label.Text = "Joining"
local shout_label = Instance.new("TextLabel")
shout_label.Size = UDim2.new(0, 600, 0, 60)
shout_label.Position = UDim2.new(0.5, -300, 0.3, 0)
shout_label.BackgroundTransparency = 1
shout_label.TextScaled = true
shout_label.TextColor3 = Color3.fromRGB(255, 255, 255)
shout_label.TextStrokeTransparency = 0
shout_label.Text = ""
local function status(text)
	status_label.Text = text
end
remote_status.OnClientEvent:Connect(status)
local function shout(text)
	shout_label.Text = text
	task.delay(3, function()
		if shout_label.Text == text then
			shout_label.Text = ""
		end
	end)
end
remote_shout.OnClientEvent:Connect(shout)
local function knocked(push)
	local player = Players.LocalPlayer
	if player == nil then
		return
	end
	local character = player.Character
	if character == nil then
		return
	end
	local root = character.PrimaryPart
	if root == nil then
		return
	end
	root.AssemblyLinearVelocity = push
end
remote_knocked.OnClientEvent:Connect(knocked)
do
	local function _1()
		local player = Players.LocalPlayer
		if player == nil then
			return
		end
		local gui = player:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
		if gui == nil then
			return
		end
		local screen = Instance.new("ScreenGui")
		screen.Name = "Lobby"
		screen.ResetOnSpawn = false
		screen.Parent = gui
		status_label.Parent = screen
		shout_label.Parent = screen
	end
	_1()
end
return nil
