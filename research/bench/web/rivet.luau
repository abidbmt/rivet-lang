-- Rivet: web.rivet at -O1, by hand in Rivet, since Rivet has no form for a web request.
return function(Packages, web)
	local program = require(Packages.Game["rivet-program"])
	return {
		get = program.coins_at,
		check = program.coins_in,
	}
end
