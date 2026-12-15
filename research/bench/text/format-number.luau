-- FormatNumber 3.0.9b3 (Blockzez's, typed for roblox-ts by MonzterDev as @rbxts/format-number,
-- Apache-2.0), as its README: `FormatStandard(n)` writes a number with its separators;
-- `FormatCompact(n)` abbreviates, "truncated to integers but keeping 2 significant digits".
return function(Packages)
	local FormatNumber = require(Packages.node_modules["@rbxts"]["format-number"])
	return {
		grouped = FormatNumber.FormatStandard,
		short = FormatNumber.FormatCompact,
	}
end
