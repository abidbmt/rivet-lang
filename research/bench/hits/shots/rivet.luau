-- Rivet (hits.rivet, at -O1): an `entity struct Shot` stepped on Heartbeat by the exact fall,
-- `ray(from, to, except: [body])` from where it was to where it is; 300 studs at most. Rivet has
-- no form for a shot yet: this is the game's own code, as game 18 (beacons) writes its shots.
return function(world, Packages)
	local program = require(Packages.Rivet)
	return {
		fire = function(from, speed, gravity, shooter, landed)
			program.fire(from, speed, gravity, 300, shooter, function(hit)
				if hit then
					landed(hit.part, hit.at, world.body_of(hit.part))
				else
					landed(nil, nil, nil)
				end
			end)
		end,
	}
end
