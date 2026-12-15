-- HashGrid 0.1.0 (unityjaeger/HashGrid, MIT): every player's root set in a grid each frame,
-- `HashGrid.query(at, reach, grid)`.
return function(world, Packages)
	local HashGrid = require(Packages.HashGrid)
	local grid = HashGrid.createGrid(10)
	return {
		step = function()
			for _, player in world.players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					grid:set(player, root.Position)
				end
			end
		end,
		near = function(at, reach, except)
			local found = {}
			for _, player in HashGrid.query(at, reach, grid) do
				if player ~= except then
					table.insert(found, player)
				end
			end
			return found
		end,
	}
end
