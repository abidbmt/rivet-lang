-- projectile 1.3.0 (@rbxts/projectile, osyrisrblx/rbxts-projectile, ISC; roblox-ts, called from
-- Luau), as its README: `Projectile.new({ position, velocity, acceleration, physicsIgnore,
-- maxRange, onTouch })`, onTouch giving true to end the shot. `life` is 2 s unless set; it is set
-- to 10 here so the 300-stud `maxRange` ends a shot. A shot that ends by range or life says
-- nothing. It is for a client: it steps on RenderStepped (Heartbeat here, frames.luau) and casts
-- with the old `FindPartOnRayWithIgnoreList`.
return function(world, Packages)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TS = require(ReplicatedStorage.rbxts_include.RuntimeLib)
	local Projectile = TS.import(Packages, ReplicatedStorage.node_modules["@rbxts"].projectile.out).Projectile
	return {
		fire = function(from, speed, gravity, shooter, landed)
			Projectile.new({
				position = from,
				velocity = speed,
				acceleration = Vector3.new(0, -gravity, 0),
				physicsIgnore = { shooter },
				maxRange = 300,
				life = 10,
				onTouch = function(part, position)
					landed(part, position, world.body_of(part))
					return true
				end,
			})
		end,
	}
end
