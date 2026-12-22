--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from main.av at -O1. Edit the Anvil file, not this one.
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
