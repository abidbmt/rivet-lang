-- Rivet: moves.rivet's `Axe.of(axe).swish.Play()`, as the compiler writes it at -O1.
return function(ctx)
	local rivet = require(ctx.Packages.Game.rivet)

	return function()
		rivet.swish(ctx.axe)
	end
end
