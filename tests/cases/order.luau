--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from order.rivet at -O1. Edit the Rivet file, not this one.
local log: string = ""

local function note(s: string)
	log ..= s
	return 1
end

local function pair(a: number, b: number)
	return a * 10 + b
end

local flag: boolean = note("a") == 1
local _1 = note("b")
local _2

if flag then
	note("c")
	_2 = 2
else
	_2 = 0
end

print(pair(_1, _2))
print(log)
local count: number = 0

local function bump()
	count += 1
	return count
end

local _3 = count
local _4

if bump() > 0 then
	bump()
	_4 = count
else
	_4 = 0
end

print(pair(_3, _4))
local m: {any} = {}
local got: number = m["x"] or note("d") + note("e")
print(got)
print(log)
return nil
