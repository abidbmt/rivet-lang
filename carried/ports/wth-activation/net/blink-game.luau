-- The game's side for net.luau: the same handler as net.rivet's `startTowerRun`, given to Blink's `on`, and its
-- `syncElapsedTime`, Blink's `fireAll`. net.luau is put in a function above this by run.py, as `blinkNet`.
local Workspace = game:GetService("Workspace")
local net = blinkNet()
net.towers.startTowerRun.on(function(player, data)
	print(`  startTowerRun {player.Name} {data.towerType} {data.towerName}`)
	return Workspace:FindFirstChild(data.towerName)
end)
local function syncElapsedTime(elapsed)
	net.towers.syncElapsedTime.fireAll(elapsed)
end
