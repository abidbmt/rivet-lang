--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from whole-calls.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function cell(x: number)
	return x // 10 + 1
end

local function key(x: number, z: number)
	return cell(x) * 100 + cell(z)
end

local function spots(x: number)
	if x > 100 then
		return 0
	end

	local _1 = cell(x) + cell(x * 2)
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	return _1
end

local _2 = cell(35) * 10 + cell(5)
if _2 * 0 ~= 0 then rivet_whole("math.floor") end
print(_2)
local _3 = key(12, 34)
if _3 * 0 ~= 0 then rivet_whole("math.floor") end
print(_3)
print(spots(15))
print(spots(500))
local _4 = cell(1)
if _4 * 0 ~= 0 then rivet_whole("math.floor") end
local far: number = 1 / 0
local _5 = key(far, 3) + 1
if _5 * 0 ~= 0 then rivet_whole("math.floor") end
print(_5)
return nil
