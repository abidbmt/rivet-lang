--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from shuffle.av at -O1. Edit the Anvil file, not this one.
@native local function anvil_show_list_int(value: {any})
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
