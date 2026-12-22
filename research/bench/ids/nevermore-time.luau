-- Nevermore's time package (Quenty, MIT, @quenty/time 2.13.0): a duration is a number of seconds
-- "to match Roblox's os.time, task.wait and friends", a table of units or an ISO 8601 string;
-- TimeDurationUtils names a unit by a string, `toSeconds(5, "minutes")`, `toMilliseconds(d)`.
return function(Packages)
	local TimeDurationUtils = require(Packages.Nevermore.TimeDurationUtils)
	return {
		time = {
			make = function(seconds: number)
				return seconds
			end,
			add = function(a, b)
				return TimeDurationUtils.add(a, b)
			end,
			less = function(a, b): boolean
				return a < b
			end,
			ms = function(d): number
				return TimeDurationUtils.toMilliseconds(d)
			end,
			seconds = function(d): number
				return TimeDurationUtils.toSeconds(d)
			end,
		},
		extra = {
			{ "toSeconds(250, \"ms\")", function()
				return TimeDurationUtils.toSeconds(250, "ms")
			end },
			{ "toSeconds(5, \"minuts\"), a unit misspelt", function()
				return TimeDurationUtils.toSeconds(5, "minuts" :: any)
			end },
			{ "toSeconds({ minutes = 1, seconds = 30 })", function()
				return TimeDurationUtils.toSeconds({ minutes = 1, seconds = 30 })
			end },
			{ "toSeconds(\"PT1M30S\")", function()
				return TimeDurationUtils.toSeconds("PT1M30S")
			end },
		},
	}
end
