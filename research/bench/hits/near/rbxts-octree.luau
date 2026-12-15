-- octree 1.0.1 (@rbxts/octree, MIT), "a TypeScript port of Nevermore's Octree": an older copy of
-- it, the same way: a node for each player's root, moved each frame, `RadiusSearch`.
return function(world, Packages)
	local Octree = require(Packages.RbxtsOctree)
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
