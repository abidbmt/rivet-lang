-- Arch 0.3.8 (bohraz, MIT), as its docs: Arch.createMachine({ id, initial, states = { X = {
-- OnEntry, OnExit, events = { event = "Target" } } } }); machine:Start(); machine:Send("event").
-- Each machine copies its definition and runs a thread of its own that takes the events in turn.
return function(on, Packages)
	local Arch = require(Packages.Arch)
	local function definition(typo)
		local function step(name, events)
			return {
				OnEntry = function()
					on.enter(name)
				end,
				OnExit = function()
					on.exit(name)
				end,
				events = events,
			}
		end
		return {
			id = "guard",
			initial = "Patrol",
			states = {
				Patrol = step("Patrol", { hear = if typo then "Lisen" else "Listen", see = "Chase" }),
				Listen = step("Listen", { see = "Chase", lose = "Search" }),
				Chase = step("Chase", { lose = "Search", give_up = "Patrol" }),
				Search = step("Search", { see = "Chase", give_up = "Patrol" }),
			},
		}
	end
	local shared = definition(false)
	return {
		make = function(typo)
			local machine = Arch.createMachine(if typo then definition(true) else shared)
			machine:Start()
			return machine
		end,
		hear = function(m)
			m:Send("hear")
		end,
		see = function(m)
			m:Send("see")
		end,
		lose = function(m)
			m:Send("lose")
		end,
		give_up = function(m)
			m:Send("give_up")
		end,
		send = function(m, event)
			m:Send(event)
		end,
		name = function(m)
			local now = m.value[1]
			return if now then now.id else "none"
		end,
		stop = function(m)
			m:Stop()
		end,
	}
end
