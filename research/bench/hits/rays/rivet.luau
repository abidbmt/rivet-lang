-- Rivet (hits.rivet, at -O1): `ray(from, to, except: [body])`, which makes its RaycastParams on
-- each call.
return function(world, Packages)
	local program = require(Packages.Rivet)
	return {
		ray = function(from, to, shooter)
			local hit = program.shoot(from, to, shooter)
			if hit then
				return hit.part, hit.at
			end
			return nil
		end,
	}
end
