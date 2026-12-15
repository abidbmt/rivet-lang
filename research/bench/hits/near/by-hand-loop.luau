-- By hand: a loop over the players, each living one whose root is within reach, nearest first.
return function(world, Packages)
	local Players = world.players
	return {
		near = function(at, reach, except)
			local found = {}
			for _, player in Players:GetPlayers() do
				local body = player.Character
				local root = body and body:FindFirstChild("HumanoidRootPart")
				local humanoid = body and body:FindFirstChildOfClass("Humanoid")
				if root and humanoid and humanoid.Health > 0 and player ~= except and (root.Position - at).Magnitude <= reach then
					table.insert(found, player)
				end
			end
			table.sort(found, function(a, b)
				return (a.Character.HumanoidRootPart.Position - at).Magnitude < (b.Character.HumanoidRootPart.Position - at).Magnitude
			end)
			return found
		end,
	}
end
