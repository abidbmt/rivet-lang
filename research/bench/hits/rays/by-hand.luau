-- By hand: `workspace:Raycast` with a RaycastParams leaving out the shooter, made once for them.
return function(world, Packages)
	local params = {}
	return {
		ray = function(from, to, shooter)
			if not params[shooter] then
				local p = RaycastParams.new()
				p.FilterType = Enum.RaycastFilterType.Exclude
				p.FilterDescendantsInstances = { shooter }
				params[shooter] = p
			end
			local result = workspace:Raycast(from, to - from, params[shooter])
			if result then
				return result.Instance, result.Position
			end
			return nil
		end,
	}
end
