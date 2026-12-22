--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from assert.av at -O1. Edit the Anvil file, not this one.
local function heal(hp: number, by: number)
	if not (by >= 0) then
		error(`healing by {by}`)
	end

	if not (hp + by <= 100) then
		error("`hp + by <= 100` is false")
	end

	return hp + by
end

print(heal(10, 5))
print(heal(90, 20))
return nil
