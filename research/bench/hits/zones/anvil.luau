-- Anvil (hits.av, at -O1): `on part.entered until life |player, stay|`, `stay.ended` for the
-- leave. Anvil's zones are for players, so the bodies are the bench's test players' characters.
return function(world, Packages)
	local program = require(Packages.Anvil)
	return {
		watch = function(part, bodies, came, went)
			local life = program.watch(part, function(player)
				came(player.Character)
			end, function(player)
				went(player.Character)
			end)
			return function()
				program.stop(life)
			end
		end,
	}
end
