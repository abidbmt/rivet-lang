--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from var-tuples.rivet at -O1. Edit the Rivet file, not this one.
local function low_high(items: {any})
	return 1, 9
end

local low: number, high: number = low_high({4, 9, 2})
low += 1
high *= 2
print(`{low} {high}`)

local function f()
	local a: number, b: string = 2, "x"
	a += 3
	b ..= "y"
	print(`{a} {b}`)
end

f()
return nil
