-- OctoTree 0.3.1 (Sleitnick/rbxts-octree, MIT): a node for each player's root, moved each frame
-- (`ChangeNodePosition`), `SearchRadius` from the point.
return function(world, Packages)
	local OctoTree = require(Packages.OctoTree)
	local octree = OctoTree.new()
	local nodes = {}
	return {
		step = function()
			for _, player in world.players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					if nodes[player] then
						octree:ChangeNodePosition(nodes[player], root.Position)
					else
						nodes[player] = octree:CreateNode(root.Position, player)
					end
				end
			end
		end,
		near = function(at, reach, except)
			local found = {}
			for _, node in octree:SearchRadius(at, reach) do
				if node.Object ~= except then
					table.insert(found, node.Object)
				end
			end
			return found
		end,
	}
end
