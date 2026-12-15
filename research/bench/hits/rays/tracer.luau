-- tracer 0.1.0 (@rbxts/tracer, Deepsn/rbxts-tracer, MIT; roblox-ts, called from Luau), as its
-- README: `Tracer.ray(from, to)`, `ignoreObject(shooter)`, `run()`, which gives a result even when
-- nothing is met (`hit` nil, `position` the ray's end).
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local Tracer = TS.import(Packages, ReplicatedStorage.node_modules["@rbxts"].tracer.out).Tracer
	return {
		ray = function(from, to, shooter)
			local result = Tracer.ray(from, to):ignoreObject(shooter):run()
			if result.hit then
				return result.hit, result.position
			end
			return nil
		end,
	}
end
