--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from angles.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function swung(at: number)
	return at * 2 + 0.25
end

local function level(turn: number)
	return turn % 360
end

local spin: number = math.rad(30)
local half: number = math.pi / 2
local wide: number = spin + half
local _1 = math.round(math.deg(wide))
if _1 * 0 ~= 0 then rivet_whole("math.round") end
print(`{_1}`)
local turned: number = spin * 2 + 0.5
local _2 = math.round(math.deg(turned))
if _2 * 0 ~= 0 then rivet_whole("math.round") end
print(`{_2}`)
local aim: number = math.atan2(1, 1)
local _3 = math.round(math.deg(aim))
if _3 * 0 ~= 0 then rivet_whole("math.round") end
print(`{_3}`)
print(`{math.clamp(30, 0, 20)}`)
print(`{level(400)}`)
local _4 = math.round(math.cos(swung(0)) * 100)
if _4 * 0 ~= 0 then rivet_whole("math.round") end
print(`{_4}`)
local plain: number = spin
print(`{plain == math.pi / 6}`)
return nil
