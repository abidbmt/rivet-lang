-- Rivet (states.rivet, as the compiler writes it at -O1): `enum Watch` with where each case goes,
-- the events as `match`es on `guard.watch`, and `listen`, `chase`, `search` and `patrol`, moves
-- Rivet checks as they run because it can't know the case they leave. A misspelt case doesn't
-- compile, so it never runs.
return function(_on, Packages)
	local r = require(Packages.Game["rivet-program"])
	local straight = { Listen = r.listen, Chase = r.chase, Search = r.search, Patrol = r.patrol }
	local function unwritten()
		error("not run: Rivet doesn't compile it (rivet check, below)", 2)
	end
	return {
		make = function(typo)
			if typo then
				unwritten()
			end
			return r.make()
		end,
		hear = r.hear,
		see = r.see,
		lose = r.lose,
		give_up = r.give_up,
		go = function(g, to)
			local move = straight[to]
			if not move then
				unwritten()
			end
			move(g)
		end,
		name = r.name,
	}
end
