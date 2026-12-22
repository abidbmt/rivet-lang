-- Lute's Duration (luau-lang/lute, MIT, definitions/time.luau): a value of its own, made from a
-- unit by name, `time.duration.seconds(2)` or `.milliseconds(250)`, read back the same way,
-- `d:toMilliseconds()`, with `+`, `-` and `<` between two durations and `*` and `/` by a number.
-- Lute builds it in C++; on Roblox this is rodeo's pure-Luau copy (revvy02/rodeo, MIT,
-- rodeo-adapters/lute/lute/time.luau): whole seconds and nanoseconds, frozen.
return function(Packages)
	local time = require(Packages.RodeoTime)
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
			{ "a negative duration, time.duration.seconds(-1)", function()
				return tostring(time.duration.seconds(-1))
			end },
		},
	}
end
