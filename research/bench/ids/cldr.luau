-- cldr's TimeSpan (wo-der/cldr, MIT, src/Support/DateTime/TimeSpan.lua), .NET's TimeSpan in Lua:
-- whole milliseconds, made with `TimeSpan.FromSeconds(2)`, read as `d.TotalMilliseconds`, with
-- `+`, `-`, `*`, `/` and `<`. `TimeSpan.new(n)` with one number is milliseconds, with three it is
-- hours, minutes and seconds.
return function(Packages)
	local TimeSpan = require(Packages.cldr.TimeSpan)
	return {
		time = {
			make = function(seconds: number)
				return TimeSpan.FromSeconds(seconds)
			end,
			add = function(a, b)
				return a + b
			end,
			less = function(a, b): boolean
				return a < b
			end,
			ms = function(d): number
				return d.TotalMilliseconds
			end,
			seconds = function(d): number
				return d.TotalSeconds
			end,
		},
		extra = {
			{ "TimeSpan.new(5), in seconds", function()
				return TimeSpan.new(5).TotalSeconds
			end },
			{ "TimeSpan.new(0, 0, 5), in seconds", function()
				return TimeSpan.new(0, 0, 5).TotalSeconds
			end },
		},
	}
end
