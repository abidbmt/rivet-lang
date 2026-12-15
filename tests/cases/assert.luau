--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from assert.rivet at -O1. Edit the Rivet file, not this one.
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
