-- By hand, the usual way, as the collection's games write it: a string field the game sets, each
-- event checking where the guard is with an `if`. A set anywhere else is checked by nothing, and
-- there is nothing to call on entering or leaving a state but the code after the set.
return function(_on, _Packages)
	return {
		make = function(typo)
			return { state = "Patrol", typo = typo == true }
		end,
		hear = function(g)
			if g.state == "Patrol" then
				g.state = if g.typo then "Lisen" else "Listen"
			end
		end,
		see = function(g)
			if g.state ~= "Chase" then
				g.state = "Chase"
			end
		end,
		lose = function(g)
			if g.state == "Chase" or g.state == "Listen" then
				g.state = "Search"
			end
		end,
		give_up = function(g)
			if g.state == "Chase" or g.state == "Search" then
				g.state = "Patrol"
			end
		end,
		go = function(g, to)
			g.state = to
		end,
		name = function(g)
			return g.state
		end,
	}
end
