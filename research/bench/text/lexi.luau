-- lexi 0.1.0 (daimond113, MIT), as its README: the lines in the game's own language,
-- `lexicon("en-us", { ... })`, each line with values a function, `lexicon.ready({ count = n })`,
-- which asks the player's Roblox translator (FormatByKey) and its own table after; the other
-- languages come from Roblox's cloud translations, which a published game has, a Luau execution
-- task none. It makes a LocalizationTable, so it runs on Roblox only.
return function(Packages)
	if __standin then
		return nil
	end
	local lexi = require(Packages.lexi)
	local lexicon = lexi.lexicon("en-us", {
		hatch = '<b>{who}</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in {odds:num}',
		ready = "{count:int} eggs ready",
	})
	return {
		rich = function(who: string, odds: number): string
			return lexicon.hatch({ who = who, odds = odds })
		end,
		say = function(_locale: string, n: number): string
			return lexicon.ready({ count = n })
		end,
		lost = function(_locale: string): string
			return (lexicon :: any).hatch_ready({ count = 3 })
		end,
		bare = function(_locale: string): string
			return (lexicon.ready :: any)()
		end,
	}
end
