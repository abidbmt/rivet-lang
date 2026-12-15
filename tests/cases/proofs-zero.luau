--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from proofs-zero.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
end

local function split(coins: number, people: number)
	local left: number = people

	if left == 0 then
		return coins
	end

	left -= 1
	return coins // rivet_nonzero(left, "//")
end

print(split(10, 3))
print(split(10, 1))
return nil
