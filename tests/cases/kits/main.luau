--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local numbers = require(script.Parent.Packages.numbers)
local events = require(script.Parent.Packages.events)

local function share(total: number, parts: number)
	return numbers.roundDown(total / parts, 0.5)
end

local function counter()
	return events.new()
end

local heard: {any} = {}
return nil
