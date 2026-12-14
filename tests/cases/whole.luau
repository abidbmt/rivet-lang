--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from whole.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function share(pot: number, people: number)
	return pot // (if people == 0 then rivet_nonzero(0, "//") else people)
end

local function left(pot: number, people: number)
	return pot % (if people == 0 then rivet_nonzero(0, "%") else people)
end

local coins: number = 100
coins //= 3
print(coins)
local most: number = math.max(coins, 40)
local least: number = math.min(coins, 40, 50)
local gap: number = math.abs(least - most)
local kept: number = math.clamp(coins, 0, 20)
local _1 = math.round(7.5)
if _1 * 0 ~= 0 then rivet_whole("math.round") end
local near: number = _1
print(most + least + gap + kept + near)
print(share(10, 3) + left(10, 3))
local _2 = math.floor(7.5) + math.ceil(0.25)
if _2 * 0 ~= 0 then rivet_whole("math.floor or math.ceil") end
print(_2)
print(share(10, 0))
return nil
