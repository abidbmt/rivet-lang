-- A Luau module with a variable: one count for the server, and one for each
-- player's client, though each requires the same file.
local total = 0

local count = {}

function count.add(by: number): number
	total += by
	return total
end

return count
