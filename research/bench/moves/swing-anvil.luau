-- Anvil: moves.av's `Axe.of(body).chop.Play()`, as the compiler writes it at -O1.
return function(ctx)
	local anvil = require(ctx.Packages.Game.anvil)

	return function()
		anvil.swing(ctx.character)
	end
end
