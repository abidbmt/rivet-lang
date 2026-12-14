-- Pain 17: every Promise and Future library in the collection that runs as plain Luau.
--   wait: a pending value is made and one step is hung on it; later an answer resolves it (as a
--         remote reply or a data store answer would) and the step runs.
--   chain: a resolved value goes through three steps, each adding 1 (Promise libraries only;
--          a Future here has no step that returns a new one).
-- "callback" and "thread" are the bars written by hand: a function called back, and a thread
-- that yields until it is resumed with the value.
-- Built and run by research/bench/run.sh promises.

_G.UTIL_TARGET = "roblox" -- util.luau picks its task library by this, or by typeof(script)
local Promise = require(Packages.Promise)
local LeanPromise = require(Packages.LeanPromise)
local LightPromise = require(Packages.LightPromise).LightPromise
local Vow = require(Packages.Vow)
local RedPromise = require(Packages.RedPromise)
local RedFuture = require(Packages.RedFuture)
local UtilFuture = require(Packages.UtilLuau.future.lib)
local NevermorePromise = require(Packages.NevermorePromise)

local sink = 0
local function step(v) sink += v return v + 1 end

-- n waits are made first, then n answers arrive, each resolving one wait by hand; no scheduler
-- is involved, so the same work is timed off Roblox and on Roblox.
local answers = table.create(2000)
local function answer()
	for i, resolve in answers do resolve(1) end
	table.clear(answers)
	__flush() -- what the libraries deferred is part of their cost
end
local wait = {
	{ "callback", function(n)
		for _ = 1, n do table.insert(answers, step) end
		answer()
	end },
	{ "thread", function(n)
		for _ = 1, n do
			task.spawn(function()
				local thread = coroutine.running()
				table.insert(answers, function(v) task.spawn(thread, v) end)
				step(coroutine.yield())
			end)
		end
		answer()
	end },
	{ "Promise (evaera)", function(n)
		for _ = 1, n do Promise.new(function(resolve) table.insert(answers, resolve) end):andThen(step) end
		answer()
	end },
	{ "LeanPromise", function(n)
		for _ = 1, n do LeanPromise.new(function(resolve) table.insert(answers, resolve) end):andThen(step) end
		answer()
	end },
	{ "light-promise", function(n)
		for _ = 1, n do LightPromise.new(function(resolve) table.insert(answers, resolve) end):andThen(step) end
		answer()
	end },
	{ "Promise (red-blox)", function(n)
		for _ = 1, n do RedPromise.new(function(resolve) table.insert(answers, resolve) end):Then(step) end
		answer()
	end },
	{ "Promise (Nevermore)", function(n)
		for _ = 1, n do NevermorePromise.new(function(resolve) table.insert(answers, resolve) end):Then(step) end
		answer()
	end },
	{ "Vow", function(n)
		local ids = table.create(n * 2)
		for _ = 1, n do
			local id = Vow.new(function(id) table.insert(answers, function(v) Vow.resolve(id, v) end) end)
			table.insert(ids, id)
			table.insert(ids, Vow.andThen(id, step))
		end
		answer()
		for _, id in ids do Vow.destroy(id) end
	end },
	{ "Future (red-blox)", function(n)
		for _ = 1, n do
			local f = RedFuture.new(function()
				local thread = coroutine.running()
				table.insert(answers, function(v) task.spawn(thread, v) end)
				return coroutine.yield()
			end)
			f:After(step)
		end
		answer()
	end },
	{ "Future (util.luau)", function(n)
		for _ = 1, n do
			local f, resolve = UtilFuture.pending()
			f:after(step)
			table.insert(answers, resolve)
		end
		answer()
	end },
}
__bench("promises, a wait and one step", 2000, 9, wait)

local chain = {
	{ "by hand", function(n) for _ = 1, n do step(step(step(1))) end; __flush() end },
	{ "Promise (evaera)", function(n) for _ = 1, n do Promise.resolve(1):andThen(step):andThen(step):andThen(step) end; __flush() end },
	{ "LeanPromise", function(n) for _ = 1, n do LeanPromise.resolve(1):andThen(step):andThen(step):andThen(step) end; __flush() end },
	{ "light-promise", function(n) for _ = 1, n do LightPromise.resolve(1):andThen(step):andThen(step):andThen(step) end; __flush() end },
	{ "Promise (red-blox)", function(n) for _ = 1, n do RedPromise.Resolve(1):Then(step):Then(step):Then(step) end; __flush() end },
	{ "Promise (Nevermore)", function(n) for _ = 1, n do NevermorePromise.resolved(1):Then(step):Then(step):Then(step) end; __flush() end },
	{ "Vow", function(n)
		local ids = table.create(n * 4)
		for _ = 1, n do
			local a = Vow.new(function(id) Vow.resolve(id, 1) end)
			local b = Vow.andThen(a, step)
			local c = Vow.andThen(b, step)
			local d = Vow.andThen(c, step)
			table.insert(ids, a); table.insert(ids, b); table.insert(ids, c); table.insert(ids, d)
		end
		__flush()
		for _, id in ids do Vow.destroy(id) end
	end },
}
__bench("promises, three steps on a resolved value", 2000, 9, chain)
print("sink " .. sink)
