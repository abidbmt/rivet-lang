-- QuickZone 1.6.0-beta.1 (LDGerrits/QuickZone, MIT): a Zone from the part, a Group of the bodies,
-- an Observer of both with `onEnter` and `onExit`, at its defaults (30 checks a second, a frame
-- budget of 1 ms, each body as one point, its pivot). It steps on PostSimulation (frames.luau).
return function(world, Packages)
	local QuickZone = require(Packages.QuickZone)
	return {
		watch = function(part, bodies, came, went)
			local zone = QuickZone.Zone.fromPart(part)
			local group = QuickZone.Group.new({ entities = bodies })
			local observer = QuickZone.Observer.new({ groups = { group }, zones = { zone } })
			observer:onEnter(function(body)
				came(body)
			end)
			observer:onExit(function(body)
				went(body)
			end)
			return function()
				observer:setEnabled(false)
				zone:destroy()
				group:destroy()
			end
		end,
	}
end
