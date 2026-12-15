-- Markua 1.0.0 (anexpia, MIT), as its usage guide: no tags until the game registers them, each a
-- function from the text inside it to what replaces it; `Markua.ProcessText(text)` writes the
-- result, leaving a tag it has no function for as it is. Here one tag, `gold`, for the bird's
-- colour. It has no numbers: the line's is grouped the collection's way (commas.luau).
return function(Packages)
	local Markua = require(Packages.Markua)
	local commas = require(Packages.Game.commas)
	Markua.RegisterTag("gold", false, function(_formatter, _attr, inner, processInner)
		return `<font color="#FFD700">{processInner(inner)}</font>`
	end)
	return {
		rich = function(who: string, odds: number): string
			return Markua.ProcessText(`<b>{who}</b> hatched <gold>a Phoenix</gold>, 1 in {commas(odds)}`)
		end,
	}
end
