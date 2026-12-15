-- geode's real Quartz clock (qvyra/geode, MIT): RealClock.new(), clock:now().
return function(Packages)
	local clock = require(Packages.GeodeQuartz.Real.Clock).new()
	return {
		now = function()
			return clock:now()
		end,
	}
end
