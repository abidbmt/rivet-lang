-- By hand, as most of the collection writes a line with a player's name in it: the name joined
-- in as it is, with nothing escaped.
return function(Packages)
	local commas = require(Packages.Game.commas)
	return {
		rich = function(who: string, odds: number): string
			return "<b>" .. who .. "</b> hatched <font color=\"#FFD700\">a Phoenix</font>, 1 in " .. commas(odds)
		end,
	}
end
