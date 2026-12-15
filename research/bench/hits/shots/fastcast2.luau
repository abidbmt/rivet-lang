-- FastCast2 1.0.0 (Mawin CK's, as @rbxts/fast-cast-2 holds it, MIT and MPL-2.0; Luau), FastCast
-- grown with parallel casters; here its serial one, as its README starts it: `FastCast.new()`, the
-- events set as functions before `Init`, a behavior for each kind of shot (RaycastParams leaving
-- out the shooter, Acceleration, MaxDistance 300), `RaycastFire`. `RaycastFire` gives nothing
-- back, and a behavior's UserData is one table every shot of it shares, so each shot's landing is
-- put in its `UserData` by `CastFire`, which runs inside `RaycastFire`. It steps on Heartbeat on
-- a server.
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local FastCast = TS.import(Packages, ReplicatedStorage.node_modules["@rbxts"]["fast-cast-2"].out)
	local caster = FastCast.new()
	local pending = nil
	caster.CastFire = function(cast)
		cast.UserData = { landed = pending }
	end
	caster.Hit = function(cast, result)
		local data = cast.UserData
		data.met = true
		data.landed(result.Instance, result.Position, world.body_of(result.Instance))
	end
	caster.CastTerminating = function(cast)
		local data = cast.UserData
		if data and not data.met then
			data.landed(nil, nil, nil)
		end
	end
	caster:Init("BulkMoveTo", false)
	local behaviors = {}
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
			pending = landed
			caster:RaycastFire(from, speed.Unit, speed, behavior)
			pending = nil
		end,
	}
end
