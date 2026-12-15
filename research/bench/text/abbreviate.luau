-- abbreviate 3.0.5 (OverHash, MPL-2.0), as its README: `new()` makes an abbreviator, with its own
-- settings; `:numberToString(n)` gives `1.23m`, two decimals by default, rounded down;
-- `:commify(n)` puts in commas.
return function(Packages)
	local Abbreviator = require(Packages.abbreviate)
	local abbreviator = Abbreviator.new()
	return {
		grouped = function(n: number): string
			return abbreviator:commify(n)
		end,
		short = function(n: number): string
			return abbreviator:numberToString(n)
		end,
	}
end
