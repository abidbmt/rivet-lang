--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from default-lets.av at -O1. Edit the Anvil file, not this one.
local function spread(count: number)
	return count
end

local w: {any} = {max_id = 256, speed = 32, label = "jecs" .. "!"}
print(`{w.max_id} {w.speed} {w.label} {spread(256)}`)
return nil
