-- Anvil's `event fn` (events.av, as the compiler writes it at -O1): the handlers are `on` blocks
-- in Anvil, so it hands the bench its jobs and questions whole, each written as the bench writes it
-- for a library, around Anvil's functions.
return function(Packages)
	local anvil = require(Packages.Game["anvil-program"])
	local fire, watch, wait_one = anvil.fire, anvil.watch, anvil.wait_one
	local clock = os.clock
	local flush = __flush or function()
		for _ = 1, 3 do
			task.defer(coroutine.running())
			coroutine.yield()
		end
	end
	local bee, flower
	local jobs = {
		reset = anvil.reset,
		fired = anvil.fired,
		watched = anvil.watched,
		waited = anvil.waited,
	}
	function jobs.listen(b, f)
		bee, flower = b, f
		return nil, anvil.listen()
	end
	function jobs.unlisten(_, life)
		life:Disconnect()
	end
	function jobs.fire(e, n)
		local t0 = clock()
		for i = 1, n do
			fire(e, bee, flower, i % 7)
		end
		flush()
		return clock() - t0
	end
	local function off(_, life)
		life:Disconnect()
	end
	function jobs.watch(e, n)
		local t0 = clock()
		for i = 1, n do
			local c = watch(e, nil)
			fire(e, bee, flower, i % 7)
			off(e, c)
		end
		flush()
		return clock() - t0
	end
	local function waiter(e)
		wait_one(e)
	end
	function jobs.wait(e, n)
		local t0 = clock()
		for i = 1, n do
			task.spawn(waiter, e)
			fire(e, bee, flower, i % 7)
		end
		flush()
		return clock() - t0
	end

	local ask = {}
	local function around(setup)
		local life = setup()
		anvil.ring()
		flush()
		local seen = anvil.seen_now()
		life:Disconnect()
		return seen
	end
	function ask.order()
		return around(anvil.order)
	end
	function ask.stop()
		return around(anvil.stop), true
	end
	function ask.waits()
		local life = anvil.waits()
		local t0 = clock()
		anvil.ring()
		local took = clock() - t0
		local at_return = anvil.seen_now()
		task.wait(0.15)
		life:Disconnect()
		return took, at_return, anvil.seen_now()
	end
	function ask.joined()
		return around(anvil.joined) == "late"
	end
	function ask.left()
		return string.find(around(anvil.left), "3", 1, true) ~= nil
	end
	function ask.values()
		return anvil.values(), "typed"
	end
	function ask.once()
		local life = anvil.once()
		anvil.ring()
		anvil.ring()
		flush()
		local heard = #string.split(anvil.seen_now(), " ")
		life:Disconnect()
		return heard
	end
	function ask.waited()
		return anvil.wait_values(), "typed"
	end
	function ask.twice()
		local life = anvil.order()
		local ok, message = pcall(function()
			life:Disconnect()
			life:Disconnect()
		end)
		return if ok then "nothing" else tostring(message)
	end
	function ask.before()
		return anvil.before()
	end
	return { jobs = jobs, ask = ask }
end
