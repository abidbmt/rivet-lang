-- red-blox/clock 1.0.0 (red-blox Util, MIT): Clock(interval, callback) gives the function that
-- stops it. A repeat only, on Heartbeat; more than ten intervals behind, it drops the rest.
return function(Packages)
	local Clock = require(Packages.RedBloxClock)
	return {
		every = function(seconds, f)
			return Clock(seconds, f)
		end,
		cancel = function(stop)
			stop()
		end,
	}
end
