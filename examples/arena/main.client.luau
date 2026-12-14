--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_cast = rivet_remotes:WaitForChild("cast")
local remote_cooled = rivet_remotes:WaitForChild("cooled")
local remote_told = rivet_remotes:WaitForChild("told")
local function label(ability)
	if ability == "Sword" then
		return "Sword"
	elseif ability == "Fireball" then
		return "Fireball"
	else
		return "Heal"
	end
end
local function ability_named(name)
	if name == "Sword" then
		return "Sword"
	elseif name == "Fireball" then
		return "Fireball"
	elseif name == "Heal" then
		return "Heal"
	else
		return nil
	end
end
local bar = Instance.new("TextLabel")
bar.Size = UDim2.new(0, 480, 0, 32)
bar.Position = UDim2.new(0.5, -240, 1, -140)
bar.BackgroundTransparency = 0.4
bar.TextScaled = true
local feed = Instance.new("TextLabel")
feed.Size = UDim2.new(0, 360, 0, 28)
feed.Position = UDim2.new(0.5, -180, 0, 12)
feed.BackgroundTransparency = 1
feed.TextScaled = true
feed.TextColor3 = Color3.fromRGB(255, 255, 255)
feed.TextStrokeTransparency = 0
feed.Text = "Pick a tool with 1, 2 or 3, then click to use it"
local ready_at = {}
local function cooled(ability, seconds)
	ready_at[ability] = os.clock() + seconds
end
remote_cooled.OnClientEvent:Connect(cooled)
local function told(text)
	feed.Text = text
end
remote_told.OnClientEvent:Connect(told)
local function waiting(ability, now)
	local left = (ready_at[ability] or 0) - now
	return if left <= 0 then `{label(ability)} ready` else `{label(ability)} {math.ceil(left)}`
end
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
		screen.Name = "Arena"
		screen.ResetOnSpawn = false
		screen.Parent = gui
		bar.Parent = screen
		feed.Parent = screen
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		mouse.Button1Down:Connect(function()
			local character = player.Character
			if character == nil then
				return
			end
			local tool = character:FindFirstChildOfClass("Tool")
			if tool ~= nil and not tool:IsA("Tool") then
				tool = nil
			end
			if tool == nil then
				return
			end
			local ability = ability_named(tool.Name)
			if ability == nil then
				return
			end
			remote_cast:FireServer(ability, mouse.Hit.Position)
		end)
		RunService.RenderStepped:Connect(function(dt)
			local now = os.clock()
			bar.Text = `{waiting("Sword", now)}    {waiting("Fireball", now)}    {waiting("Heal", now)}`
		end)
	end
	_1()
end
return nil
