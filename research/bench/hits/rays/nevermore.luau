-- Nevermore's Raycaster (Quenty/NevermoreEngine, MIT): `Raycaster.new()`, `Ignore(shooter)`,
-- `FindPartOnRay(Ray.new(from, to - from))`, which casts with the old
-- `FindPartOnRayWithIgnoreList`, again past each part its filter skips, five times at most.
return function(world, Packages)
	local Raycaster = require(Packages.NevermoreRaycaster)
	local casters = {}
	return {
		ray = function(from, to, shooter)
			if not casters[shooter] then
				local caster = Raycaster.new()
				caster:Ignore(shooter)
				casters[shooter] = caster
			end
			local data = casters[shooter]:FindPartOnRay(Ray.new(from, to - from))
			if data then
				return data.Part, data.Position
			end
			return nil
		end,
	}
end
