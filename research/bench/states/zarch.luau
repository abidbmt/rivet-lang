-- zarch 0.1.4 (zarchify, MIT), a rewrite of Arch, as Arch's docs: create_machine({ initial,
-- states = { X = { events = { event = "Target" }, on_entry, on_exit } } }, context); start();
-- send("event"). It answers whether a state is active, not which one is.
local NAMES = { "Patrol", "Listen", "Chase", "Search" }

return function(on, Packages)
	local zarch = require(Packages.zarch)
	local function config(typo)
		local function step(name, events)
			return {
				on_entry = function()
					on.enter(name)
				end,
				on_exit = function()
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
	local shared = config(false)
	return {
		make = function(typo)
			local machine = zarch.create_machine(if typo then config(true) else shared, {})
			machine:start()
			return machine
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
		name = function(m)
			for _, name in NAMES do
				if m:get_active_state(name) then
					return name
				end
			end
			return "none"
		end,
	}
end
