-- By hand, as most of the collection writes it: a duration is a number of seconds, a length a
-- number of studs, an angle a number of degrees made radians with math.rad, an id a number. The
-- name says the unit, `roundSeconds`, `delayMs`, and nothing else does.
return function(Packages)
	local METRES_PER_STUD = 0.28 -- Roblox's physics/units.md: a stud is 28 cm
	return {
		time = {
			make = function(seconds: number): number
				return seconds
			end,
			add = function(a: number, b: number): number
				return a + b
			end,
			less = function(a: number, b: number): boolean
				return a < b
			end,
			ms = function(d: number): number
				return d * 1000
			end,
			seconds = function(d: number): number
				return d
			end,
		},
		length = {
			studs = function(n: number): number
				return n
			end,
			metres = function(studs: number): number
				return studs * METRES_PER_STUD
			end,
			mph = function(studsPerSecond: number): number
				return studsPerSecond * METRES_PER_STUD * 3600 / 1609.344
			end,
			add = function(a: number, b: number): number
				return a + b
			end,
		},
		angle = {
			radians = function(degrees: number): number
				return math.rad(degrees)
			end,
		},
		id = {
			user = function(n: number): number
				return n
			end,
			same = function(a: number, b: number): boolean
				return a == b
			end,
		},
	}
end
