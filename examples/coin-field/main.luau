--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
do
	local _1 = Instance.new("SpawnLocation")
	_1.Size = Vector3.new(6, 1, 6)
	_1.Position = Vector3.new(0, 0.5, 0)
	_1.Anchored = true
	_1.Parent = workspace
end
local COMMON = {value = 1, size = 2.5, color = Color3.fromRGB(255, 200, 40)}
local RARE = {value = 5, size = 4, color = Color3.fromRGB(230, 40, 40)}
local function kind_for(roll)
	return if roll <= 20 then RARE else COMMON
end
local function random_spot()
	return Vector3.new(math.random(-48, 48), 3, math.random(-48, 48))
end
local counters = {}
local function add_counter(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local _2 = Instance.new("IntValue")
	_2.Name = "Coins"
	_2.Value = 0
	_2.Parent = stats
	counters[player] = _2
end
Players.PlayerAdded:Connect(function(player)
	add_counter(player)
end)
for _, player in Players:GetPlayers() do
	add_counter(player)
end
Players.PlayerRemoving:Connect(function(player)
	counters[player] = nil
end)
local function place_coin()
	local kind = kind_for(math.random(1, 100))
	local kind_size = kind.size
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Shape = Enum.PartType.Cylinder
	coin.Size = Vector3.new(0.4, kind_size, kind_size)
	coin.Color = kind.color
	coin.Material = Enum.Material.Neon
	coin.Anchored = true
	coin.CanCollide = false
	coin.Position = random_spot()
	coin.Parent = workspace
	local taken = false
	coin.Touched:Connect(function(hit)
		if taken then
			return
		end
		local character = hit.Parent
		if character ~= nil and not character:IsA("Model") then
			character = nil
		end
		if character == nil then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if player == nil then
			return
		end
		local counter = counters[player]
		if counter == nil then
			return
		end
		taken = true
		counter.Value += kind.value
		coin.Parent = nil
		task.delay(5, function()
			coin.Position = random_spot()
			coin.Parent = workspace
			taken = false
		end)
	end)
end
for _ = 1, 30 do
	place_coin()
end
return nil
