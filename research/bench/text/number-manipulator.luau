-- number-manipulator 1.1.5 (alihsaas, ISC in package.json, no license file), as its README:
-- `formatNum(n)` puts in commas; `NumAbbr.new()` makes an abbreviator, whose
-- `:abbreviate(n)` gives `1K`, with no decimals unless `:setDecimalPlace(n)` asks for them.
return function(Packages)
	local M = require(Packages["number-manipulator"])
	local abbreviator = M.NumAbbr.new()
	return {
		grouped = M.formatNum,
		short = function(n: number): string
			return abbreviator:abbreviate(n)
		end,
	}
end
