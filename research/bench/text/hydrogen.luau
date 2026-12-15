-- Hydrogen (TeamHydrogen, MIT), its FunctionLib: `FunctionLib:ToSuffixString(n, places)` writes
-- `45.600M`; its places are optional.
return function(Packages)
	local FunctionLib = require(Packages.Hydrogen.FunctionLib)
	return {
		short = function(n: number): string
			return FunctionLib:ToSuffixString(n)
		end,
	}
end
