-- What a script gets that waits where it can't, and who gets the answer of a function that waited.
local function inside(name: string, f: () -> ...any)
	local got = "nothing"
	table.sort({ 2, 1 }, function(a, b)
		if got == "nothing" then
			local r = table.pack(pcall(f))
			for n = 1, r.n do
				r[n] = tostring(r[n])
			end
			got = table.concat(r, " ")
		end
		return a < b
	end)
	print(name, got)
end
local quick, slow, none = Instance.new("BindableFunction"), Instance.new("BindableFunction"), Instance.new("BindableFunction")
quick.OnInvoke = function(v) return "quick " .. v end
local steps = {}
slow.OnInvoke = function(v)
	table.insert(steps, "began " .. tostring(coroutine.isyieldable()))
	task.wait()
	table.insert(steps, "went on")
	return "slow " .. v
end
inside("task.wait", function() return task.wait() end)
inside("task.wait of a text", function() return (task :: any).wait("x") end)
inside("wait", function() return wait() end)
inside("wait of a text", function() return (wait :: any)("x") end)
inside("an event", function() return quick.Changed:Wait() end)
inside("a child", function() return workspace:WaitForChild("Nobody", 1) end)
inside("a function that answers at once", function() return quick:Invoke(1) end)
inside("one that waits", function() return slow:Invoke(2) end)
inside("one without a function", function() return none:Invoke(3) end)
inside("yield", function() return coroutine.yield() end)
inside("loading nothing", function() return game:GetService("ContentProvider"):PreloadAsync({}) end)
inside("loading a folder", function() return game:GetService("ContentProvider"):PreloadAsync({ Instance.new("Folder") }) end)
task.wait() task.wait() task.wait()
print("the one that waited", table.concat(steps, ", "))

-- Who gets the answer, by who woke the function.
for _, how in { "resume", "spawn", "defer", "wait", "event", "error by resume", "error by spawn", "close", "cancel" } do
	local f = Instance.new("BindableFunction")
	local log = {}
	local its
	local e = Instance.new("BindableEvent")
	f.OnInvoke = function()
		its = coroutine.running()
		if how == "wait" then
			task.wait()
		elseif how == "event" then
			e.Event:Wait()
		else
			coroutine.yield()
		end
		if string.sub(how, 1, 5) == "error" then
			error("oh", 0)
		end
		return "an answer"
	end
	local who = task.spawn(function()
		local ok, got = pcall(f.Invoke, f)
		table.insert(log, `the caller got {ok} {got}`)
	end)
	task.defer(function() table.insert(log, "deferred before") end)
	if how == "resume" or how == "error by resume" then
		local ok, got = coroutine.resume(its)
		table.insert(log, `resume gave {ok} {got}`)
	elseif how == "spawn" or how == "error by spawn" then
		task.spawn(its)
	elseif how == "defer" then
		task.defer(its)
	elseif how == "event" then
		e:Fire()
	elseif how == "close" then
		coroutine.close(its)
	elseif how == "cancel" then
		task.cancel(its)
	end
	table.insert(log, `now {coroutine.status(who)}`)
	task.defer(function() table.insert(log, "deferred after") end)
	for _ = 1, 3 do
		task.wait()
		table.insert(log, "a frame")
	end
	print(how, table.concat(log, ", "), coroutine.status(who))
end

-- Between which steps of a frame.
local Run = game:GetService("RunService")
for _, how in { "task.wait", "Heartbeat", "a deferred thread" } do
	local f = Instance.new("BindableFunction")
	local log = {}
	f.OnInvoke = function()
		if how == "task.wait" then
			task.wait()
		elseif how == "a deferred thread" then
			local me = coroutine.running()
			task.defer(function()
				task.defer(me)
			end)
			coroutine.yield()
		else
			(Run :: any)[how]:Wait()
		end
		table.insert(log, "ends")
	end
	task.spawn(function()
		f:Invoke()
		table.insert(log, "the caller goes on")
		task.defer(function() table.insert(log, "what the caller deferred") end)
	end)
	local heard = {}
	for _, step in { "Heartbeat" } do
		table.insert(heard, (Run :: any)[step]:Connect(function()
			table.insert(log, step)
			task.defer(function() table.insert(log, "after " .. step) end)
		end))
	end
	task.wait()
	table.insert(log, "a frame")
	task.wait()
	table.insert(log, "a frame")
	task.wait()
	for _, c in heard do
		c:Disconnect()
	end
	print(how, table.concat(log, ", "))
end
