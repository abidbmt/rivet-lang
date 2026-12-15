-- nextcast 0.1.1-debug (@rbxts/nextcast, MIT; roblox-ts, called from Luau), FastCast written
-- again in roblox-ts, as its example gun: a `Caster`, a behavior for each kind of shot
-- (RaycastParams leaving out the shooter, Acceleration, MaxDistance 300), `Fire`, `RayHit`,
-- the shot's own landing kept in its `UserData`. Its `CastTerminating` fires with no cast, so a
-- shot that ends without meeting anything can't say so.
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local NextCast = TS.import(Packages, ReplicatedStorage.node_modules["@rbxts"].nextcast.out)
	local caster = NextCast.Caster.new()
	caster.RayHit:Connect(function(cast, result)
		cast.UserData.landed(result.Instance, result.Position, world.body_of(result.Instance))
	end)
	local behaviors = {}
	local casts = {}
	return {
		fire = function(from, speed, gravity, shooter, landed)
			local key = `{gravity}`
			local behavior = behaviors[shooter] and behaviors[shooter][key]
			if not behavior then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { shooter }
				behavior = caster:newBehavior()
				behavior.RaycastParams = params
				behavior.Acceleration = Vector3.new(0, -gravity, 0)
				behavior.MaxDistance = 300
				behaviors[shooter] = behaviors[shooter] or {}
				behaviors[shooter][key] = behavior
			end
			local cast = caster:Fire(from, speed.Unit, speed, behavior)
			cast.UserData.landed = landed
			table.insert(casts, cast)
		end,
		ends = function()
			for _, cast in casts do
				pcall(cast.Terminate, cast)
			end
			table.clear(casts)
		end,
	}
end
