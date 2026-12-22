--!strict
-- The same, with each line cast to its own singleton, as lexi's README says to without the flag
-- it names (Luau 0.750 has no flag of that name).
local lexi = require("./lexi")

local lexicon = lexi.lexicon("en-us", {
	hatch = "<b>{who} hatched a Phoenix, 1 in {odds:num}" :: "<b>{who} hatched a Phoenix, 1 in {odds:num}",
	ready = "{count:int} eggs ready" :: "{count:int} eggs ready",
})

local a = lexicon.redy({ count = 3 })
local b = lexicon.ready()
local c = lexicon.hatch({ who = "Ana" })
return { a, b, c }
