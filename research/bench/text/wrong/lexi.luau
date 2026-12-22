--!strict
-- lexi's typed lines, as its README: the lexicon's type comes from its lines. Three slips: a
-- misspelt line, a line given no values, a line given one of its two; and a tag left open.
local lexi = require("./lexi")

local lexicon = lexi.lexicon("en-us", {
	hatch = "<b>{who} hatched a Phoenix, 1 in {odds:num}",
	ready = "{count:int} eggs ready",
})

local a = lexicon.redy({ count = 3 })
local b = lexicon.ready()
local c = lexicon.hatch({ who = "Ana" })
return { a, b, c }
