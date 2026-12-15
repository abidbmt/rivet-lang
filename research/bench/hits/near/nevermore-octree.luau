-- Nevermore's Octree 11.20.0 (Quenty/NevermoreEngine, MIT): a node for each player's root, moved
-- each frame (`SetPosition`), `RadiusSearch` from the point. Nevermore's loader and its Draw are
-- stood in for as in bench/targets/towers.
return function(world, Packages)
	local Octree = require(Packages.Nevermore.Octree)
	local octree = Octree.new()
	local nodes = {}
	return {
		step = function()
			for _, player in world.players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					if nodes[player] then
						nodes[player]:SetPosition(root.Position)
					else
						nodes[player] = octree:CreateNode(root.Position, player)
					end
				end
			end
		end,
		near = function(at, reach, except)
			local found = {}
			for _, player in (octree:RadiusSearch(at, reach)) do
				if player ~= except then
					table.insert(found, player)
				end
			end
			return found
		end,
	}
end
