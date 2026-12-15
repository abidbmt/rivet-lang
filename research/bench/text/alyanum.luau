-- AlyaNum 1.2.0 (evilbocchi, MIT), a big number library for incremental games: `AlyaNum.toSuffix(n)`
-- writes a number, a plain one or its own, with a suffix.
return function(Packages)
	local AlyaNum = require(Packages.AlyaNum)
	return {
		short = function(n: number): string
			return AlyaNum.toSuffix(n)
		end,
	}
end
