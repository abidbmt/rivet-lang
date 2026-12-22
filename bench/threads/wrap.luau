--!optimize 2
-- What a thread's stop report and a `defer` cost per handler run.
-- A handler runs N times, each run on a thread of its own made and run at
-- once, as Roblox runs an event's handlers: `task.spawn` on Roblox (a
-- BindableEvent's handlers would wait for the next resumption point where
-- signals are deferred, as in new places), a coroutine off Roblox. Middle of
-- nine rounds, the forms taking turns, in µs a run.
--
--   luau bench/threads/wrap.luau                       # interpreted
--   luau --codegen bench/threads/wrap.luau             # native
--   python3 tools/roblox-run.py bench/threads/wrap.luau
--
--   bare     the handler alone
--   xpcall   Anvil's wrapper today: `xpcall` with a handler that reads the stack
--   finally  `coroutine.finally` on the running thread, with a callback made
--            for it, as a report through `coroutine.finally` would need
--   defer    the bare handler with one `defer`: pushed, then run at its end
local N = 20000
local ROUNDS = 9
local roblox = typeof ~= nil and game ~= nil

local sum = 0
local function work(n: number)
	sum += n
end
local function trace(m: any): string
	return tostring(m)
end

local pending = setmetatable({}, { __mode = "k" })
local function anvil_defer(f: () -> ())
	local co = coroutine.running()
	local stack = pending[co]
	if stack == nil then
		pending[co] = { f }
	else
		table.insert(stack, f)
	end
end
local function anvil_done(f: () -> ())
	local stack = pending[coroutine.running()]
	while true do
		local g = table.remove(stack)
		g()
		if g == f then
			return
		end
	end
end

local forms = {
	bare = function(n)
		work(n)
	end,
	xpcall = function(...)
		local ok, message = xpcall(work, trace, ...)
		if not ok then
			error(message, 0)
		end
	end,
	finally = function(...)
		local co = coroutine.running()
		coroutine.finally(co, function(status, message)
			if status == "error" then
				local _ = debug.info(co, 1, "l")
			end
		end)
		work(...)
	end,
	defer = function(n)
		local d = function()
			sum -= 1
		end
		anvil_defer(d)
		work(n)
		anvil_done(d)
	end,
}
local order = { "bare", "xpcall", "finally", "defer" }

local function round(f): number
	local t
	if roblox then
		t = os.clock()
		for n = 1, N do
			task.spawn(f, n)
		end
		t = os.clock() - t
	else
		t = os.clock()
		for n = 1, N do
			coroutine.resume(coroutine.create(f), n)
		end
		t = os.clock() - t
	end
	return t / N * 1e6
end

local times = {}
for _, name in order do
	times[name] = {}
end
for r = 1, ROUNDS do
	for k = 0, #order - 1 do
		local name = order[(r + k - 1) % #order + 1]
		table.insert(times[name], round(forms[name]))
	end
end
print(if roblox then `on Roblox {version()}, {N} runs a round` else `off Roblox, {N} runs a round`)
for _, name in order do
	table.sort(times[name])
	print(string.format("%-8s %6.3f µs a run", name, times[name][(ROUNDS + 1) // 2]))
end
