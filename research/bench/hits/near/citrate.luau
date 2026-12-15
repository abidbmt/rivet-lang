-- citrate's spatial grid (aidan-epperly/citrate, MPL-2.0), the one its notes name for points that
-- move every frame: the players' roots as points, the grid built again each frame (`rebuild`),
-- `radius(at, reach, out)`, which gives places in the list of points.
return function(world, Packages)
	local spatial = require(Packages.citrate.spatial)
	local grid = nil
	local points, owners, out = {}, {}, {}
	return {
		step = function()
			table.clear(points)
			table.clear(owners)
			for _, player in world.players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					table.insert(points, root.Position)
					table.insert(owners, player)
				end
			end
			if grid then
				grid:rebuild(points)
			else
				grid = spatial.grid(points, 10)
			end
		end,
		near = function(at, reach, except)
			local found = {}
			local _, count = grid:radius(at, reach, out)
			for i = 1, count do
				local player = owners[out[i]]
				if player ~= except then
					table.insert(found, player)
				end
			end
			return found
		end,
	}
end
