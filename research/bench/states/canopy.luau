-- Canopy 0.3.0 (iDemandSky, MIT), as its README: Canopy.setup({ events }), S.tree({ initial,
-- states = { X = S.state({ on = { event = "Target" } }) } }) made once, S.new(tree, context,
-- { at, hooks }) for each guard; machine:send("event"); machine:process(now) each frame;
-- machine:goTo("Name") moves without an event.
return function(on, Packages)
	local Canopy = require(Packages.Canopy)
	local S = Canopy.setup({ events = { "hear", "see", "lose", "give_up" } })
	local function tree(typo)
		return S.tree({
			initial = "Patrol",
			states = {
				Patrol = S.state({ on = { hear = if typo then "Lisen" else "Listen", see = "Chase" } }),
				Listen = S.state({ on = { see = "Chase", lose = "Search" } }),
				Chase = S.state({ on = { lose = "Search", give_up = "Patrol" } }),
				Search = S.state({ on = { see = "Chase", give_up = "Patrol" } }),
			},
		})
	end
	local shared = tree(false)
	local hooks = {
		onEnter = function(_, name)
			on.enter(name)
		end,
		onExit = function(_, name)
			on.exit(name)
		end,
	}
	return {
		make = function(typo)
			return S.new(if typo then tree(true) else shared, {}, { at = os.clock(), hooks = hooks })
		end,
		hear = function(m)
			m:send("hear")
		end,
		see = function(m)
			m:send("see")
		end,
		lose = function(m)
			m:send("lose")
		end,
		give_up = function(m)
			m:send("give_up")
		end,
		send = function(m, event)
			m:send(event)
		end,
		go = function(m, to)
			m:goTo(to)
		end,
		name = function(m)
			return m:getLeaf()
		end,
		frame = function(guards)
			local now = os.clock()
			for _, m in guards do
				m:process(now)
			end
		end,
		stop = function(m)
			m:stop()
		end,
	}
end
