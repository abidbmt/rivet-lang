--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tap = rivet_remotes:WaitForChild("tap")
local remote_pick = rivet_remotes:WaitForChild("pick")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_paint = rivet_remotes:WaitForChild("paint")
local remote_say = rivet_remotes:WaitForChild("say")
local message = Instance.new("TextLabel")
message.Size = UDim2.new(0, 640, 0, 36)
message.Position = UDim2.new(0.5, -320, 1, -96)
message.BackgroundTransparency = 0.4
message.TextScaled = true
message.Text = "Loading your garden"
local help = Instance.new("TextLabel")
help.Size = UDim2.new(0, 640, 0, 24)
help.Position = UDim2.new(0.5, -320, 1, -56)
help.BackgroundTransparency = 0.6
help.TextScaled = true
help.Text = "Click your plot to plant or harvest. 1, 2, 3 pick a seed. B buys one. C paints your plot."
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
		local screen = Instance.new("ScreenGui")
		screen.Name = "Garden"
		screen.ResetOnSpawn = false
		screen.Parent = gui
		message.Parent = screen
		help.Parent = screen
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(function(input, typing)
			if typing then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				remote_tap:FireServer(mouse.Hit.Position)
			elseif input.KeyCode == Enum.KeyCode.One then
				remote_pick:FireServer("Carrot")
			elseif input.KeyCode == Enum.KeyCode.Two then
				remote_pick:FireServer("Pumpkin")
			elseif input.KeyCode == Enum.KeyCode.Three then
				remote_pick:FireServer("Sunflower")
			elseif input.KeyCode == Enum.KeyCode.B then
				remote_buy:FireServer()
			elseif input.KeyCode == Enum.KeyCode.C then
				remote_paint:FireServer()
			end
		end)
	end
	_1()
end
return nil
