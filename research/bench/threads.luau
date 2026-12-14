-- Pain 20: every library in the collection that starts a thread, on one job: a thread is started
-- that stops two calls deep, `print(middle(2))` where `deep` errors "out of ammo", as Rivet's
-- threads.rivet does. On Roblox, what the game is told is printed: what reached ScriptContext.Error
-- (what an error reporter such as sentry-roblox reads) and every warning, and whether it names the
-- line that stopped, the calls on the way, and the line that started the thread. For a library
-- that hands back a value to wait on, what the waiter gets. Then the cost of starting a thread that
-- ends at once. Rivet's is what threads.rivet compiles to at -O1, mounted as RivetThreads. Built
-- and run by research/bench/threads.sh.

_G.UTIL_TARGET = "roblox" -- util.luau picks its task library by this, or by typeof(script)

local function deep(n)
	if n > 2 then
		error("out of ammo")
	end
	return n + 1
end

local function middle(n)
	return deep(n + 1) + 1
end

local function job()
	print(middle(2))
end

local DEEP_LINE = debug.info(deep, "l") + 2

-- Each library: { fail() -> (line of the start, a waiter or nil), start(n) }. A waiter is a
-- function that waits on what the library handed back and returns what it got.
local libraries = {}
local function add(name, build)
	table.insert(libraries, { name, build })
end

add("task.spawn", function()
	return function()
		local line = debug.info(1, "l") + 1
		task.spawn(job)
		return line
	end, function(n)
		local f = function() end
		for _ = 1, n do
			task.spawn(f)
		end
	end
end)

add("task.defer", function()
	return function()
		local line = debug.info(1, "l") + 1
		task.defer(job)
		return line
	end, function(n)
		local f = function() end
		for _ = 1, n do
			task.defer(f)
		end
		__flush()
	end
end)

add("coroutine.wrap", function()
	return function()
		local line = debug.info(1, "l") + 1
		local ok, err = pcall(coroutine.wrap(job))
		return line, function()
			return `the caller's pcall: {ok}, {err}`
		end
	end, function(n)
		local f = function() end
		for _ = 1, n do
			coroutine.wrap(f)()
		end
	end
end)

add("Rivet's spawn", function()
	local rivet = require(Packages.RivetThreads)
	return function()
		rivet.start_failing()
		return "threads.rivet"
	end, rivet.start_many
end)

add("FastSpawn (thread-utilities)", function()
	local FastSpawn = require(Packages.ThreadUtilities.FastSpawn)
	return function()
		local line = debug.info(1, "l") + 1
		FastSpawn(job)
		return line
	end, function(n)
		local f = function() end
		for _ = 1, n do
			FastSpawn(f)
		end
	end
end)

add("FastDefer (thread-utilities)", function()
	local FastDefer = require(Packages.ThreadUtilities.FastDefer)
	return function()
		local line = debug.info(1, "l") + 1
		FastDefer(job)
		return line
	end, function(n)
		local f = function() end
		for _ = 1, n do
			FastDefer(f)
		end
		__flush()
	end
end)

add("Spawn (red-blox Util)", function()
	local Spawn = require(Packages.RedSpawn)
	return function()
		local line = debug.info(1, "l") + 1
		Spawn(job)
		return line
	end, function(n)
		local f = function() end
		for _ = 1, n do
			Spawn(f)
		end
	end
end)

add("threadpool (util.luau)", function()
	local threadpool = require(Packages.UtilLuau.threadpool.lib)
	return function()
		local line = debug.info(1, "l") + 1
		threadpool.spawn(job)
		return line
	end, function(n)
		local f = function() end
		for _ = 1, n do
			threadpool.spawn(f)
		end
	end
end)

add("Future.spawn (util.luau)", function()
	local Future = require(Packages.UtilLuau.future.lib)
	return function()
		local line = debug.info(1, "l") + 1
		local future = Future.spawn(job)
		return line, function()
			return future:await()
		end
	end, function(n)
		local f = function() end
		for _ = 1, n do
			Future.spawn(f)
		end
	end
end)

add("Future (red-blox Util)", function()
	local Future = require(Packages.RedFuture)
	return function()
		local line = debug.info(1, "l") + 1
		local future = Future.new(job)
		return line, function()
			return future:Await()
		end
	end, function(n)
		local f = function() end
		for _ = 1, n do
			Future.new(f)
		end
	end
end)

add("Promise (evaera)", function()
	local Promise = require(Packages.Promise)
	return function()
		local line = debug.info(1, "l") + 1
		local promise = Promise.try(job)
		return line, function()
			local ok, err = promise:await()
			return `await: {ok}, {err}`
		end
	end, function(n)
		local f = function() end
		for _ = 1, n do
			Promise.try(f)
		end
	end
end)

add("Promise (red-blox Util)", function()
	local Promise = require(Packages.RedPromise)
	return function()
		local line = debug.info(1, "l") + 1
		local promise = Promise.new(function(resolve)
			resolve(middle(2))
		end)
		return line, function()
			local ok, done, value = pcall(promise.Await, promise)
			return `Await: {ok}, {done}, {value}`
		end
	end, function(n)
		local f = function(resolve)
			resolve()
		end
		for _ = 1, n do
			Promise.new(f)
		end
	end
end)

local built = {}
for _, lib in libraries do
	local ok, fail, start = pcall(lib[2])
	if not ok then
		print(`builds | {lib[1]} | no | {string.sub(tostring(fail), 1, 200)}`)
		continue
	end
	table.insert(built, { name = lib[1], fail = fail, start = start })
end

local function oneLine(text)
	text = string.gsub(text, "\n", " / ")
	text = string.gsub(text, "0x%x+", "0x...")
	return text
end

if not __standin then
	-- On Roblox: what the game is told.
	local ScriptContext = game:GetService("ScriptContext")
	local LogService = game:GetService("LogService")
	local told = {}
	ScriptContext.Error:Connect(function(message, trace)
		table.insert(told, { kind = "error", text = `{message}\n{trace}` })
	end)
	LogService.MessageOut:Connect(function(message, kind)
		if kind == Enum.MessageType.MessageWarning then
			table.insert(told, { kind = "warning", text = message })
		end
	end)
	for _, lib in built do
		table.clear(told)
		local ok, line, waiter = pcall(lib.fail)
		if not ok then
			print(`a stop in a thread | {lib.name} | the start itself stopped: {oneLine(tostring(line))}`)
			continue
		end
		-- What the game is told comes within a few frames; the waiter waits after it, at most a second.
		task.wait(0.3)
		local got = "nothing, after a second"
		if waiter then
			local waited = false
			task.spawn(function()
				local results = table.pack(pcall(waiter))
				got = oneLine(table.concat(table.pack(tostring(results[1]), tostring(results[2]), tostring(results[3])), ", "))
				waited = true
			end)
			local t = os.clock()
			while not waited and os.clock() - t < 1 do
				task.wait()
			end
		end
		local all = {}
		for _, t in told do
			table.insert(all, `{t.kind}: {t.text}`)
		end
		local text = table.concat(all, "\n")
		local start = if type(line) == "number"
			then (string.find(text, `:{line}[^%d]`) or string.find(text, `Line {line}[^%d]`)) ~= nil
			else string.find(text, "in the `spawn` at threads.rivet:") ~= nil
		local stop = string.find(text, `:{DEEP_LINE}:`) ~= nil or string.find(text, "threads.rivet:5") ~= nil
		local frames = 0
		for _ in string.gmatch(text, "\n%s*Script '[^']*', Line %d+") do
			frames += 1
		end
		for _ in string.gmatch(text, "\n[^\n]*, line %d+ %- [^\n]*") do
			frames += 1
		end
		for _ in string.gmatch(text, "\n  at [^\n]*") do
			frames += 1
		end
		print(`a stop in a thread | {lib.name} | told: {#told} ({if #told == 0 then "nothing" else table.concat((function()
			local kinds = {}
			for _, t in told do
				table.insert(kinds, t.kind)
			end
			return kinds
		end)(), ", ")}); the line that stopped: {if stop then "yes" else "no"}; where it started: {if start then "yes" else "no"}; frames: {frames}`)
		print(`what it said | {lib.name} | {string.sub(oneLine(text), 1, 400)}`)
		if waiter then
			print(`the waiter | {lib.name} | {string.sub(got, 1, 200)}`)
		end
	end
end

local n = 10000
local candidates = {}
for _, lib in built do
	table.insert(candidates, { lib.name, lib.start })
end
__bench("start a thread that ends at once", n, 9, candidates)
