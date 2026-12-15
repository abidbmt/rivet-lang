# Game 25: Gallery

A night heist. Three guards walk their rounds through a gallery of gems, each with a lantern. Grab a gem and bring it to the fence outside before a guard sees you; sneak and they hear nothing, and see you only close. A guard who hears you stops to listen, then searches where you were; one who sees you runs, and the alarm rings. Each guard is a state machine whose moves Rivet checks: `Patrol -> Listen | Chase`.

## beside: A guard's frame
rivet: guards.rivet "fn step("

Each case says where it may go, so a move the guard can't make is an error before the game runs, in every arm here, and the timer that ends a guard's listening is tied `until guard.watch`, so it ends when the guard moves on. By hand, the state is a string, the moves are a table checked on every change, and each timer carries a count to tell whether its state is still the one it started in:

```luau
local MOVES = {
	Patrol = { Patrol = true, Listen = true, Chase = true },
	Listen = { Search = true, Chase = true },
	Chase = { Search = true, Patrol = true },
	Search = { Chase = true, Patrol = true },
}

local function go(guard, state, data)
	if not MOVES[guard.state][state] then
		error(`guard can't go from {guard.state} to {state}`)
	end
	guard.state = state
	guard.data = data
	guard.changes += 1
end

local function after(guard, seconds, fn)
	local change = guard.changes
	task.delay(seconds, function()
		if guard.changes == change then
			fn()
		end
	end)
end

local function step(guard, dt)
	local speed = (if guard.state == "Chase" then RUN else WALK) * (if alarm.state == "Quiet" then 1 else ALARMED)

	if guard.state == "Patrol" then
		local thief = spotted(guard)
		local heardAt = heard(guard)
		if thief then
			chase(guard, thief)
		elseif heardAt then
			go(guard, "Listen", { at = heardAt })
			after(guard, LISTEN, function()
				search(guard, heardAt)
			end)
		elseif walk(guard, guard.route[guard.data.stop], speed, dt) then
			go(guard, "Patrol", { stop = guard.data.stop % #guard.route + 1 })
		end
	elseif guard.state == "Listen" then
		face(guard, guard.data.at)
		local thief = spotted(guard)
		if thief then
			chase(guard, thief)
		end
	elseif guard.state == "Chase" then
		local thief = guard.data.thief
		local at = sightOf(guard, thief)
		if at then
			guard.seen = workspace:GetServerTimeNow()
			guard.last = at
			walk(guard, at, speed, dt)
			if flat(at - guard.body.Position).Magnitude <= CATCH then
				caught(thief)
				go(guard, "Patrol", { stop = nearestStop(guard.route, guard.body.Position) })
			end
		elseif workspace:GetServerTimeNow() - guard.seen > LOSE then
			search(guard, guard.last)
		else
			walk(guard, guard.last, speed, dt)
		end
	elseif guard.state == "Search" then
		local thief = spotted(guard)
		if thief then
			chase(guard, thief)
		else
			walk(guard, guard.data.at, speed, dt)
		end
	end

	show(guard)
end
```

## beside: A dropped gem goes home, unless someone takes it
rivet: gems.rivet "pub fn drop_from"

A dropped gem lies 12 seconds, then goes back to its stand. Taken and dropped again, it starts its 12 seconds again, since a timer tied `until gem.hold` ends when the gem moves. By hand, each drop counts, and the timer checks the count and the state before it moves the gem:

```luau
local function dropFrom(player: Player)
	for _, gem in gems do
		if gem.hold == "Carried" and gem.by == player then
			local at = gem.part.Position - Vector3.new(0, 3, 0)
			gem.hold = "Dropped"
			gem.by = nil
			gem.at = at
			gem.drops += 1
			gem.part.CFrame = CFrame.new(at)
			tell(player, `You dropped the {gem.kind.name}`)
			tally()

			local drop = gem.drops
			task.delay(DROPPED_FOR, function()
				if gem.drops == drop and gem.hold == "Dropped" then
					gem.hold = "Stand"
					gem.at = nil
					gem.part.CFrame = onStand(gem.kind)
					tally()
				end
			end)
		end
	end
end
```

## slip: A guard who searches without listening first
guards.rivet: `guard.watch = .Patrol(stop: next_stop(stop, guard.route))` → `guard.watch = .Search(at: guard.route[stop])`

In Luau, the string `"Search"` is set and the guard searches; a guard that should never leave a round for a search does, and nobody sees why until a player finds it.

## slip: A sold gem that can never come back
rules.rivet: `Sold -> Stand` → `Sold`

A case with no `->` is an end. In Luau, the table of moves loses a line and the gem comes back anyway, or the check stops the server 25 seconds after the first sale.
