--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_build = rivet_remotes:WaitForChild("build")
local remote_say = rivet_remotes:WaitForChild("say")
local message = Instance.new("TextLabel")
message.Size = UDim2.new(0, 480, 0, 36)
message.Position = UDim2.new(0.5, -240, 1, -96)
message.BackgroundTransparency = 0.4
message.TextScaled = true
message.Text = "Click to place a turret (20 coins). Press R for a wall (5 coins)."
local function say(text)
	message.Text = text
end
remote_say.OnClientEvent:Connect(say)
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
		local _2 = Instance.new("ScreenGui")
		_2.Name = "Wave"
		_2.ResetOnSpawn = false
		_2.Parent = gui
		message.Parent = _2
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(function(input, typing)
			if typing then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				remote_build:FireServer("Turret", mouse.Hit.Position)
			elseif input.KeyCode == Enum.KeyCode.R then
				remote_build:FireServer("Wall", mouse.Hit.Position)
			end
		end)
	end
	_1()
end
return nil
