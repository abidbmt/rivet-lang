-- Bolt (unityjaeger/Bolt, MIT), a collision library: a dynamic AABB tree with a box the root's
-- size for each player, moved each frame (`move`), `query_shape` with a ball of the reach at the
-- point, which gives the ids whose boxes meet the ball's box; each then checked by distance.
return function(world, Packages)
	local Bolt = require(Packages.Bolt)
	local tree = Bolt.aabb_tree.new({ aabb_padding = 1 })
	local ids, players = {}, {}
	return {
		step = function()
			for _, player in world.players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local id = ids[player]
					if id then
						tree:move(id, root.CFrame)
					else
						id = #players + 1
						ids[player] = id
						players[id] = player
						tree:insert(id, root.CFrame, Bolt.create_box(root.Size))
					end
				end
			end
		end,
		near = function(at, reach, except)
			local found = {}
			for _, id in tree:query_shape(CFrame.new(at), Bolt.create_sphere(reach)) do
				local player = players[id]
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if player ~= except and root and (root.Position - at).Magnitude <= reach then
					table.insert(found, player)
				end
			end
			return found
		end,
	}
end
