-- projectile-cast 2.0.1 (@rbxts/projectile-cast, ISC; roblox-ts, called from Luau), "based off of
-- @rbxts/projectile". Its README lists options its code doesn't take (Acceleration, Bounce,
-- Penetration, Duration, MaxRange); its code takes `new Projectile(origin, velocity, { gravity,
-- maxDistance, minimumVelocity, raycastParams, onTouch })`, as written here, with onTouch giving
-- true to end the shot and `onRemove` when it ends; a shot under 50 studs a second ends. It is for
-- a client: it steps on RenderStepped (Heartbeat here, frames.luau).
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local Projectile = TS.import(Packages, ReplicatedStorage.node_modules["@rbxts"]["projectile-cast"].out).default
	local params = {}
	return {
		fire = function(from, speed, gravity, shooter, landed)
			if not params[shooter] then
				local p = RaycastParams.new()
				p.FilterType = Enum.RaycastFilterType.Exclude
				p.FilterDescendantsInstances = { shooter }
				params[shooter] = p
			end
			local met = false
			local shot = Projectile.new(from, speed, {
				gravity = Vector3.new(0, -gravity, 0),
				maxDistance = 300,
				raycastParams = params[shooter],
				onTouch = function(_, result)
					met = true
					landed(result.Instance, result.Position, world.body_of(result.Instance))
					return true
				end,
			})
			shot.onRemove:Connect(function()
				if not met then
					landed(nil, nil, nil)
				end
			end)
		end,
	}
end
