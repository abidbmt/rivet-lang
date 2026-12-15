-- flashcast 3.0.3 (synpixel/flashcast, MIT), "a fine-grained alternative to FastCast", as its
-- usage page: one flashcast, a behavior with `beforeStep` stopping a shot past its reach (300
-- studs) and `afterStep` the page's gravity, `spawnBullet` with RaycastParams leaving out the
-- shooter. It meets nothing itself: each step sets `bullet.touched`, so an `afterStep` stops the
-- shot there. The page's gravity, kept as it is, turns a shot's direction and keeps its speed;
-- with no drop it is left out, since it takes the unit of a zero vector. It steps on
-- PostSimulation (frames.luau), each shot moving in a straight line by its speed times dt.
return function(world, Packages)
	local Flashcast = require(Packages.flashcast)
	local flashcast = Flashcast.new()
	local behaviors = {}
	local function behavior_for(gravity: number)
		local key = `{gravity}`
		if behaviors[key] then
			return behaviors[key]
		end
		local GRAVITY = Vector3.new(0, -gravity, 0)
		local behavior = Flashcast.createBehavior()
			:beforeStep(function(bullet)
				if bullet.distanceTraveled > 300 then
					bullet:stop()
					bullet.data.landed(nil, bullet.position, nil)
				end
			end)
			:afterStep(function(bullet, dt)
				local touched = bullet.touched
				if touched then
					bullet:stop()
					bullet.data.landed(touched.Instance, touched.Position, world.body_of(touched.Instance))
					return
				end
				if gravity > 0 then
					local parallelComponent = bullet.direction:Dot(GRAVITY.Unit) * GRAVITY.Unit
					local perpendicularComponent = bullet.direction - parallelComponent
					local newDirection = perpendicularComponent + (parallelComponent + GRAVITY * dt)
					bullet.direction = newDirection.Unit * bullet.direction.Magnitude
				end
			end)
		behaviors[key] = behavior
		return behavior
	end
	local params = {}
	return {
		fire = function(from, speed, gravity, shooter, landed)
			if not params[shooter] then
				local p = RaycastParams.new()
				p.FilterType = Enum.RaycastFilterType.Exclude
				p.FilterDescendantsInstances = { shooter }
				params[shooter] = p
			end
			local bullet = flashcast:spawnBullet(behavior_for(gravity), from, speed, params[shooter])
			bullet.data.landed = landed
		end,
		ends = function()
			flashcast:clear()
		end,
	}
end
