--!strict
-- Canopy: the guard's mistakes, written as its README writes a machine, its names typed by setup.
-- The library is copied beside this file by states.sh.
local Canopy = require("./Canopy")

type Context = {}
type Event = "hear" | "see" | "lose" | "give_up"
type Name = "Patrol" | "Listen" | "Chase" | "Search"

local S = Canopy.setup<<Context, Event, Name, nil, nil>>({
	events = { "hear", "see", "lose", "give_up" },
})
local tree = S.tree({
	initial = "Patrol",
	states = {
		Patrol = S.state({ on = { hear = "Lisen", see = "Chase" } }), -- a misspelt state
		Listen = S.state({}),
		Chase = S.state({ on = { hear = "Listen" } }), -- a move the guard may not make, listed
		Search = S.state({}),
	},
})
local machine = S.new(tree, {}, { at = os.clock() })
machine:send("heer") -- a misspelt event
machine:goTo("Lisen") -- a misspelt state, moved to straight
return machine
