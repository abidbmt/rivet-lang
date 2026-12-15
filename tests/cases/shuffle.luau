--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from shuffle.rivet at -O1. Edit the Rivet file, not this one.
@native local function rivet_show_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function deal(seed: number)
	local deck: {any} = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
	local dice: Random = Random.new(seed)
	dice:Shuffle(deck)
	return deck
end

return nil
