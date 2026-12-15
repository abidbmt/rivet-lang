-- By hand: `workspace:GetPartBoundsInRadius` with OverlapParams that take in the players' bodies
-- (set again each frame, as bodies come and go), each player once whose body has a part within
-- reach of the point.
return function(world, Packages)
	local Players = world.players
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	return {
		step = function()
			local bodies = {}
			for _, player in Players:GetPlayers() do
				if player.Character then
					table.insert(bodies, player.Character)
				end
			end
			params.FilterDescendantsInstances = bodies
		end,
		near = function(at, reach, except)
			local found, seen = {}, {}
			for _, part in workspace:GetPartBoundsInRadius(at, reach, params) do
				local body = world.body_of(part)
				local player = body and world.player_of(body)
				if player and player ~= except and not seen[player] then
					seen[player] = true
					table.insert(found, player)
				end
			end
			return found
		end,
	}
end
