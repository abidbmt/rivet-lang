--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from whole-inf.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function cell(at: number)
	local _1 = math.floor(at / 4 + 0.5) * 1000 + math.round(at)
	if _1 * 0 ~= 0 then rivet_whole("math.floor or math.round") end
	return _1
end

print(cell(10))
local far: number = 1 / 0
print(cell(far))
return nil
