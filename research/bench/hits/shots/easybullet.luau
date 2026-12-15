-- EasyBullet 0.3.3 (ZachCurtis/EasyBullet, MIT), as its example: one EasyBullet (a singleton:
-- the first settings hold), `FireBullet(barrel, velocity, settings)` on the server, the shooter in
-- `FilterList`, `BulletHit` with the shot's `BulletData`. It drops by workspace.Gravity or not at
-- all (`Gravity`), has no reach, and steps on Heartbeat: a shot that meets nothing flies until it
-- falls under workspace.FallenPartsDestroyHeight, or, with no drop, for ever.
return function(world, Packages)
	local EasyBullet = require(Packages.EasyBullet)
	local easyBullet = EasyBullet.new({ RenderBullet = false })
	easyBullet.BulletHit:Connect(function(_, result, data)
		data.landed(result.Instance, result.Position, world.body_of(result.Instance))
	end)
	return {
		fire = function(from, speed, gravity, shooter, landed)
			easyBullet:FireBullet(from, speed, {
				Gravity = gravity > 0,
				RenderBullet = false,
				FilterList = { shooter },
				FilterType = Enum.RaycastFilterType.Exclude,
				BulletData = { landed = landed },
			})
		end,
	}
end
