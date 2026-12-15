-- Rivet's `event fn` (events.rivet, as the compiler writes it at -O1): the handlers are `on` blocks
-- in Rivet, so it hands the bench its jobs and questions whole, each written as the bench writes it
-- for a library, around Rivet's functions.
return function(Packages)
	local rivet = require(Packages.Game["rivet-program"])
	local fire, watch, wait_one = rivet.fire, rivet.watch, rivet.wait_one
	local clock = os.clock
	local flush = __flush or function()
		for _ = 1, 3 do
			task.defer(coroutine.running())
			coroutine.yield()
		end
	end
	local bee, flower
	local jobs = {
		reset = rivet.reset,
		fired = rivet.fired,
		watched = rivet.watched,
		waited = rivet.waited,
	}
	function jobs.listen(b, f)
		bee, flower = b, f
		return nil, rivet.listen()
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
		rivet.ring()
		flush()
		local seen = rivet.seen_now()
		life:Disconnect()
		return seen
	end
	function ask.order()
		return around(rivet.order)
	end
	function ask.stop()
		return around(rivet.stop), true
	end
	function ask.waits()
		local life = rivet.waits()
		local t0 = clock()
		rivet.ring()
		local took = clock() - t0
		local at_return = rivet.seen_now()
		task.wait(0.15)
		life:Disconnect()
		return took, at_return, rivet.seen_now()
	end
	function ask.joined()
		return around(rivet.joined) == "late"
	end
	function ask.left()
		return string.find(around(rivet.left), "3", 1, true) ~= nil
	end
	function ask.values()
		return rivet.values(), "typed"
	end
	function ask.once()
		local life = rivet.once()
		rivet.ring()
		rivet.ring()
		flush()
		local heard = #string.split(rivet.seen_now(), " ")
		life:Disconnect()
		return heard
	end
	function ask.waited()
		return rivet.wait_values(), "typed"
	end
	function ask.twice()
		local life = rivet.order()
		local ok, message = pcall(function()
			life:Disconnect()
			life:Disconnect()
		end)
		return if ok then "nothing" else tostring(message)
	end
	function ask.before()
		return rivet.before()
	end
	return { jobs = jobs, ask = ask }
end
