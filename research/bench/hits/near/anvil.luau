-- Anvil (hits.av, at -O1): `players_near(at, reach, except: [player])`, a loop over the
-- players, each living one whose root is within reach, nearest first.
return function(world, Packages)
	local program = require(Packages.Anvil)
	return {
		near = function(at, reach, except)
			return program.near(at, reach, except)
		end,
	}
end
