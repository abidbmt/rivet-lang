-- formati 1.0.2 (raineyraine, MIT): `f(text)` makes a Format, whose methods add a tag (`:bold()`,
-- `:font({ color = ... })`) and `:stringify()` writes it, as its tests do; its README puts the
-- Format in a string with `{}` instead, which writes it through __tostring (the extra probe). It
-- escapes the text it is given, unless told not to. It has no numbers: the line's is grouped the
-- collection's way (commas.luau).
return function(Packages)
	local formati = require(Packages.formati)
	local f = formati.f
	local commas = require(Packages.Game.commas)
	return {
		rich = function(who: string, odds: number): string
			local name = f(who):bold():stringify()
			local bird = f("a Phoenix"):font({ color = "#FFD700" }):stringify()
			return `{name} hatched {bird}, 1 in {commas(odds)}`
		end,
		extra = {
			{
				"its README's line, `This is {f(\"formatted\"):bold()} text!`",
				function()
					return `This is {f("formatted"):bold()} text!`
				end,
			},
		},
	}
end
