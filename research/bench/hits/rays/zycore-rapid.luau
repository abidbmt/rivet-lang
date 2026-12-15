-- zycore 2.8.1's `Raycasts.rapidFire(from, to - from, filter, params)`: it casts again, the part
-- met added to the params' filter, while `filter` says to go on past it; here, past each part
-- that doesn't collide (an area bodies walk into), which a plain ray stops at.
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local raycast = ReplicatedStorage.node_modules["@rbxts"].zycore.out.raycast
	local RayParams = TS.import(Packages, raycast.RayParams).RayParams
	local Raycasts = TS.import(Packages, raycast.Raycasts).Raycasts
	local function passes(hit)
		return not hit.Instance.CanCollide
	end
	return {
		ray = function(from, to, shooter)
			local p = RayParams.new():filter(shooter):setToBlacklist():get()
			local result = Raycasts.rapidFire(from, to - from, passes, p)
			if result then
				return result.Instance, result.Position
			end
			return nil
		end,
	}
end
