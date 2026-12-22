-- Anvil: moves.av's `Axe.of(axe).swish.Play()`, as the compiler writes it at -O1.
return function(ctx)
	local anvil = require(ctx.Packages.Game.anvil)

	return function()
		anvil.swish(ctx.axe)
	end
end
