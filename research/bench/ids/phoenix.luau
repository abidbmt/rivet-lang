-- Lute's Duration as Phoenix writes it (5-erin/Phoenix, MIT, resources/scripts/std/time/time.luau),
-- the standard library of an engine that runs Roblox places: the same names as Lute's, a
-- duration held as a number of seconds.
return function(Packages)
	local time = require(Packages.PhoenixTime)
	return {
		time = {
			make = function(seconds: number)
				return time.duration.seconds(seconds)
			end,
			add = function(a, b)
				return a + b
			end,
			less = function(a, b): boolean
				return a < b
			end,
			ms = function(d): number
				return d:toMilliseconds()
			end,
			seconds = function(d): number
				return d:toSeconds()
			end,
		},
		extra = {
			{ "time.duration.milliseconds(250), in seconds", function()
				return time.duration.milliseconds(250):toSeconds()
			end },
			{ "a negative duration, time.duration.seconds(-1), in seconds", function()
				return time.duration.seconds(-1):toSeconds()
			end },
		},
	}
end
