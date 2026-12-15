-- Nevermore (Quenty, MIT), its three text modules that run on their own: RichTextUtils, whose
-- sanitizeRichText escapes a player's text; NumberLocalizationUtils, "from Roblox's player
-- scripts in handling the leaderboard", whose localize puts in a locale's separators and
-- abbreviate gives `2.5k`; and NumberLocalizationOrdinalUtils. Its lines in each language,
-- JSONTranslator, ask Roblox's translator (FormatByKey) through a ServiceBag: read, not run.
return function(Packages)
	local RichTextUtils = require(Packages.Nevermore.RichTextUtils)
	local Numbers = require(Packages.Nevermore.NumberLocalizationUtils)
	local Ordinals = require(Packages.Nevermore.NumberLocalizationOrdinalUtils)
	return {
		rich = function(who: string, odds: number): string
			local name = RichTextUtils.sanitizeRichText(who)
			return `<b>{name}</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in {Numbers.localize(odds, "en-us")}`
		end,
		grouped = function(n: number): string
			return Numbers.localize(n, "en-us")
		end,
		short = function(n: number): string
			return Numbers.abbreviate(n, "en-us")
		end,
		ordinal = function(n: number): string
			return Ordinals.localize(n, "en-us")
		end,
	}
end
