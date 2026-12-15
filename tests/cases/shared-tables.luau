--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from shared-tables.rivet at -O1. Edit the Rivet file, not this one.
local MOVES: {any} = {{name = "slash", damage = 22}, {name = "thrust", damage = 18}}
local HEAVY: {any} = {name = "overhead", damage = 45}

local function told(move: {any})
	return `{move.name} for {move.damage}`
end

for _, move: {any} in MOVES do
	print(told(move))
end

print(told(HEAVY))
return nil
