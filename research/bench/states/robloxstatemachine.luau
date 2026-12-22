-- RobloxStateMachine 1.1.7 (prooheckcp, MIT), as its README: State.new("Name") with methods
-- written on it, CanChangeState(target) saying where it may go; StateMachine.new(initial, states);
-- machine:ChangeState("Name"). Each machine copies every state and listens to Heartbeat.
local MOVES = {
	Patrol = { Listen = true, Chase = true },
	Listen = { Search = true, Chase = true },
	Chase = { Search = true, Patrol = true },
	Search = { Chase = true, Patrol = true },
}

return function(on, Packages)
	local RobloxStateMachine = require(Packages.RobloxStateMachine)
	local State = RobloxStateMachine.State
	local states = {}
	for _, name in { "Patrol", "Listen", "Chase", "Search" } do
		local state = State.new(name)
		function state:CanChangeState(target)
			return MOVES[name][target] == true
		end
		function state:OnEnter()
			on.enter(name)
		end
		function state:OnLeave()
			on.exit(name)
		end
		table.insert(states, state)
	end
	return {
		make = function(typo)
			return { machine = RobloxStateMachine.new("Patrol", states), typo = typo == true }
		end,
		hear = function(g)
			g.machine:ChangeState(if g.typo then "Lisen" else "Listen")
		end,
		see = function(g)
			g.machine:ChangeState("Chase")
		end,
		lose = function(g)
			g.machine:ChangeState("Search")
		end,
		give_up = function(g)
			g.machine:ChangeState("Patrol")
		end,
		go = function(g, to)
			g.machine:ChangeState(to)
		end,
		name = function(g)
			return g.machine:GetCurrentState()
		end,
		stop = function(g)
			g.machine:Destroy()
		end,
	}
end
