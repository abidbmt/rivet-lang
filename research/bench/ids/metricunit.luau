-- Nevermore's MetricUnit (Quenty, MIT, @quenty/metricutils 2.10.0): "a measurement that knows what
-- it measures", an amount in SI units with each dimension's power, checked as it runs. `+`, `-`
-- and `<` need one dimension on both sides; a stud is 0.28 m, from Roblox's physics/units.md.
return function(Packages)
	local MetricUnit = require(Packages.Nevermore.MetricUnit)
	return {
		time = {
			make = function(seconds: number)
				return MetricUnit.seconds(seconds)
			end,
			add = function(a, b)
				return a + b
			end,
			less = function(a, b): boolean
				return a < b
			end,
			ms = function(d): number
				return d:In("millisecond")
			end,
			seconds = function(d): number
				return d:InSeconds()
			end,
		},
		length = {
			studs = function(n: number)
				return MetricUnit.studs(n)
			end,
			metres = function(d): number
				return d:In("meter")
			end,
			mph = function(studsPerSecond: number): number
				return (MetricUnit.studs(studsPerSecond) / MetricUnit.seconds(1)):In("milePerHour")
			end,
			add = function(a, b)
				return a + b
			end,
		},
		angle = {
			radians = function(degrees: number): number
				return MetricUnit.degrees(degrees):In("radian")
			end,
		},
		extra = {
			{ "MetricUnit.seconds(1):In(\"meter\")", function()
				return MetricUnit.seconds(1):In("meter")
			end },
			{ "MetricUnit.seconds(1):In(\"metre\"), a unit it doesn't know", function()
				return MetricUnit.seconds(1):In("metre")
			end },
		},
	}
end
