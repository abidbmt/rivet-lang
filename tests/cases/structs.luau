--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from structs.rivet at -O1. Edit the Rivet file, not this one.
local common: {any} = {name = "common", value = 1, size = 2.5}
local rare: {any} = {value = 5, name = "rare", size = 4}

local function worth(k: {any}, count: number)
	return k.value * count
end

print(common.name)
print(common.size)
print(rare.size)
print(worth(rare, 3) + worth(common, 2))
print(common == common)
print(common == rare)
return nil
