--!strict
-- zarch: the guard's mistakes, written as Arch's docs write a machine.
-- The library is copied beside this file by states.sh, its requires written as strings.
local zarch = require("./zarch")

local machine = zarch.create_machine({
	initial = "Patrol",
	states = {
		Patrol = { events = { hear = "Lisen" } }, -- a misspelt state
		Listen = {},
		Chase = { events = { hear = "Listen" } }, -- a move the guard may not make, listed
	},
}, {})
machine:start()
machine:send("heer") -- a misspelt event
return machine
