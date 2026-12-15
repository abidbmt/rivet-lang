-- SimplerZone (athar-adv/SimplerZone, MIT), as its kill zone example: a Zone of the part's shape,
-- a TrackGroup of the bodies, a listener with precision "Part" and queryShape "Box" (any part of
-- the body), `observe` and `onExit`. `onEnter` alone never tells of a body already inside when the
-- listener starts; `observe` does. It steps on PostSimulation (frames.luau).
return function(world, Packages)
	local Zone = require(Packages.SimplerZone)
	return {
		watch = function(part, bodies, came, went)
			local zone = Zone.new({ Zone.shapeInstance.fromPart(part) })
			local group = Zone.trackGroup.new()
			group:addItems({ parts = {}, models = bodies, players = {}, attachments = {}, pvinstances = {} })
			local listener = Zone.listener.new({
				groups = { group },
				zones = { zone },
				precision = "Part",
				queryShape = "Box",
			})
			local a = listener:observe(function(item)
				came(item.model)
			end)
			local b = listener:onExit(function(item)
				went(item.model)
			end)
			return function()
				a()
				b()
				listener:unsubscribeAll()
			end
		end,
	}
end
