-- Rivet: moves.rivet's `Axe.of(body).chop.Play()`, as the compiler writes it at -O1.
return function(ctx)
	local rivet = require(ctx.Packages.Game.rivet)

	return function()
		rivet.swing(ctx.character)
	end
end
