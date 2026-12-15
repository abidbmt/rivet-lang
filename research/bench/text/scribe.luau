-- Scribe 2.9.0 (ericplane, MIT): `Scribe.Short(n)` writes a balance as `1.50M`, two decimals,
-- rounded to the nearest. Scribe whole saves player data through ProfileStore; this runs the
-- module Scribe.Short hands the number to, Internal/Big, as Scribe.Short calls it.
return function(Packages)
	local Big = require(Packages.Scribe.Big)
	return {
		short = function(n: number): string
			return Big.toShort(Big.from(n) :: any, nil)
		end,
	}
end
