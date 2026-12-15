-- zycore 2.8.1 (@rbxts/zycore, zyrakia/zycore, MIT; roblox-ts, called from Luau): a `RayParams`
-- built once for each shooter (`filter(shooter)`, `setToBlacklist()`, `get()`), and
-- `Raycasts.fire(from, to - from, params)`, Workspace:Raycast with them.
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local raycast = ReplicatedStorage.node_modules["@rbxts"].zycore.out.raycast
	local RayParams = TS.import(Packages, raycast.RayParams).RayParams
	local Raycasts = TS.import(Packages, raycast.Raycasts).Raycasts
	local params = {}
	return {
		ray = function(from, to, shooter)
			local p = params[shooter]
			if not p then
				p = RayParams.new():filter(shooter):setToBlacklist():get()
				params[shooter] = p
			end
			local result = Raycasts.fire(from, to - from, p)
			if result then
				return result.Instance, result.Position
			end
			return nil
		end,
	}
end
