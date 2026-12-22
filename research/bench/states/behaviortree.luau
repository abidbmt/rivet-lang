-- BehaviorTree (Scyfren, GPL-3.0; tyridge77's and iniich_n's BehaviorTree5), as its README:
-- Selector, Sequence, Task and "Blackboard Query" nodes in one tree for every guard, each guard a
-- table whose Blackboard the tree reads, run with tree:run(guard). A tree has no states to move
-- between: an event sets the blackboard and runs the tree once.
return function(_on, Packages)
	local BT = require(Packages.BehaviorTree).BehaviorTree
	local SUCCESS = 1
	local function task(doing)
		return BT.Task({
			run = function(g)
				g.doing = doing
				return SUCCESS
			end,
		})
	end
	local function when(key, doing)
		return BT.Sequence({ nodes = { BT["Blackboard Query"]({ board = "Entity", key = key, value = "true" }), task(doing) } })
	end
	local function define(typo)
		return BT.new({
			tree = BT.Selector({
				nodes = {
					when("seen", "Chase"),
					when("searching", "Search"),
					when(if typo then "heerd" else "heard", "Listen"),
					task("Patrol"),
				},
			}),
		})
	end
	local shared = define(false)
	local function run(g)
		g.tree:run(g)
	end
	return {
		make = function(typo)
			local g = { Blackboard = { heard = false, seen = false, searching = false }, doing = "Patrol" }
			g.tree = if typo then define(true) else shared
			run(g)
			return g
		end,
		hear = function(g)
			g.Blackboard.heard = true
			run(g)
		end,
		see = function(g)
			g.Blackboard.seen = true
			run(g)
		end,
		lose = function(g)
			local b = g.Blackboard
			if b.seen or b.heard then
				b.seen = false
				b.heard = false
				b.searching = true
			end
			run(g)
		end,
		give_up = function(g)
			local b = g.Blackboard
			b.seen = false
			b.heard = false
			b.searching = false
			run(g)
		end,
		name = function(g)
			return g.doing
		end,
		frame = function(guards)
			for _, g in guards do
				run(g)
			end
		end,
	}
end
