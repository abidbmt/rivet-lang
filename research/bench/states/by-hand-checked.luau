-- By hand, checked: where each state may go, written once, and one function that every move goes
-- through, which stops on a move not listed and calls the hooks, as @rbxts/path's PathFSM and
-- RobloxStateMachine's CanChangeState do.
local MOVES = {
	Patrol = { Listen = true, Chase = true },
	Listen = { Search = true, Chase = true },
	Chase = { Search = true, Patrol = true },
	Search = { Chase = true, Patrol = true },
}

return function(on, _Packages)
	local function go(g, to)
		local from = g.state
		if not MOVES[from][to] then
			error(`can't go from {from} to {to}`, 2)
		end
		on.exit(from)
		g.state = to
		on.enter(to)
	end
	return {
		make = function(typo)
			on.enter("Patrol")
			return { state = "Patrol", typo = typo == true }
		end,
		hear = function(g)
			if g.state == "Patrol" then
				go(g, if g.typo then "Lisen" else "Listen")
			end
		end,
		see = function(g)
			if g.state ~= "Chase" then
				go(g, "Chase")
			end
		end,
		lose = function(g)
			if g.state == "Chase" or g.state == "Listen" then
				go(g, "Search")
			end
		end,
		give_up = function(g)
			if g.state == "Chase" or g.state == "Search" then
				go(g, "Patrol")
			end
		end,
		go = go,
		name = function(g)
			return g.state
		end,
	}
end
