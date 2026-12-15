-- FastCast 13.2.0 (Eti the Spirit's, as @rbxts/fastcast holds it: Mixu78/FastCastTypings, ISC;
-- asmeili/rbxts-fastcast-redux and @rbxts/fast-cast hold the same code), as its example gun: one
-- caster, a behavior for each kind of shot (RaycastParams leaving out the shooter, Acceleration
-- for the drop, MaxDistance 300), `Fire`, `RayHit` and `CastTerminating`, the shot's own landing
-- kept in its `UserData`. It steps each shot on its own Heartbeat connection.
return function(world, Packages)
	local FastCast = require(Packages.FastCast).default
	local caster = FastCast.new()
	caster.RayHit:Connect(function(cast, result)
		local data = cast.UserData
		data.met = true
		data.landed(result.Instance, result.Position, world.body_of(result.Instance))
	end)
	caster.CastTerminating:Connect(function(cast)
		local data = cast.UserData
		if not data.met then
			data.landed(nil, cast:GetPosition(), nil)
		end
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
				behavior = FastCast.newBehavior()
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
