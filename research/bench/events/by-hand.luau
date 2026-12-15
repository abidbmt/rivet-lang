-- By hand: the handlers in a list, oldest first, each called in a pcall so that a stop in one ends
-- it alone, its message passed on as Roblox passes a handler's. A change makes a new list, so a
-- fire goes over the list as it was when it began (bench/targets/events/target.luau's way).
return function()
	local function add(e, f)
		local list = table.clone(e.list)
		table.insert(list, f)
		e.list = list
		return f
	end
	local function remove(e, f)
		local i = table.find(e.list, f)
		if i then
			local list = table.clone(e.list)
			table.remove(list, i)
			e.list = list
		end
	end
	local function fire(e, ...)
		local list = e.list
		for i = 1, #list do
			local ok, message = pcall(list[i], ...)
			if not ok then
				task.spawn(error, message, 0)
			end
		end
	end
	return {
		make = function()
			return { list = {} }
		end,
		on = add,
		off = remove,
		fire = fire,
		wait = function(e)
			local thread = coroutine.running()
			local f
			f = add(e, function(...)
				remove(e, f)
				task.spawn(thread, ...)
			end)
			return coroutine.yield()
		end,
		once = function(e, f)
			local g
			g = add(e, function(...)
				remove(e, g)
				f(...)
			end)
			return g
		end,
	}
end
