-- Anvil: web.av at -O1, by hand in Anvil, since Anvil has no form for a web request.
return function(Packages, web)
	local program = require(Packages.Game["anvil-program"])
	return {
		get = program.coins_at,
		check = program.coins_in,
	}
end
