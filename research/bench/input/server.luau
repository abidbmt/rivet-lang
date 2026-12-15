local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Swing = Instance.new("RemoteEvent")
Swing.Name = "Swing"
Swing.Parent = ReplicatedStorage

local Jar = Instance.new("RemoteEvent")
Jar.Name = "Jar"
Jar.Parent = ReplicatedStorage

local calls: { [Player]: { at: number, n: number } } = {}

local function allowed(player: Player): boolean
	local now = os.clock()
	local c = calls[player]
	if c == nil or now - c.at >= 1 then
		c = { at = now, n = 0 }
		calls[player] = c
	end
	c.n += 1
	return c.n <= 60
end

Players.PlayerRemoving:Connect(function(player)
	calls[player] = nil
end)

local swings, jars = 0, 0

Swing.OnServerEvent:Connect(function(player)
	if allowed(player) then
		swings += 1
	end
end)

Jar.OnServerEvent:Connect(function(player)
	if allowed(player) then
		jars += 1
	end
end)

return { swings = function() return swings end, jars = function() return jars end } -- bench
