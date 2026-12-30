-- What `task` and `coroutine` do with a thread that is over. The log hears of `defer` with one that an error ended, and of no other.
local function ended(how: string): thread
	local co
	if how == "at its end" then
		co = coroutine.create(function() end)
		coroutine.resume(co)
	elseif how == "by an error" then
		co = coroutine.create(function() error("oh", 0) end)
		coroutine.resume(co)
	elseif how == "closed as it began" then
		co = coroutine.create(function() end)
		coroutine.close(co)
	elseif how == "closed as it waited" then
		co = coroutine.create(function() coroutine.yield() end)
		coroutine.resume(co)
		coroutine.close(co)
	elseif how == "cancelled" then
		co = task.spawn(function() task.wait(9) end)
		task.cancel(co)
	end
	return co :: any
end
for _, how in { "at its end", "by an error", "closed as it began", "closed as it waited", "cancelled" } do
	for _, by in { "spawn", "defer", "delay", "cancel", "resume", "close" } do
		local co = ended(how)
		local said = table.pack(pcall(function(): ...any
			if by == "resume" then return coroutine.resume(co, 1)
			elseif by == "close" then return coroutine.close(co)
			elseif by == "delay" then return task.delay(0, co, 1)
			end
			return (task :: any)[by](co)
		end))
		task.wait()
		task.wait()
		for i = 1, said.n do said[i] = if said[i] == co then "itself" else tostring(said[i]) end
		print(how, by, table.concat(said, " | "), coroutine.status(co))
	end
end
