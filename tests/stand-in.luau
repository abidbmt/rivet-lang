-- A stand-in for the little of Roblox some case tests need off Roblox: a
-- clock, `task` and `os.clock` on it, `Vector3.new`, and Instances with a
-- name, a parent and `Destroying`. A Roblox program that has an `.out`
-- beside it in tests/cases runs on it: the program's Luau is made the
-- function `program`, on the same lines, with this after it, and runs at
-- -O2 until nothing is left to run. Every such case runs on real Roblox too
-- (tests/roblox).
local now = 0
local queue = {}
local order = 0

-- `os.clock()` reads the stand-in's clock, as `task` waits on it.
os = setmetatable({
	clock = function(): number
		return now
	end,
}, { __index = os })

-- Roblox's Vector3 is Luau's own vector.
Vector3 = { new = vector.create }

-- A thread to resume at a time; those due at the same time go in the order
-- they were put in.
local function later(at: number, thread: thread, ...)
	order += 1
	table.insert(queue, { at = at, order = order, thread = thread, values = table.pack(...) })
end

-- A thread that stops prints its error, as Roblox's output does.
local function resume(thread: thread, ...)
	if coroutine.status(thread) ~= "suspended" then
		return
	end
	local ok, message = coroutine.resume(thread, ...)
	if not ok then
		print(`error: {message}`)
	end
end

local function thread_of(f: any): thread
	return if type(f) == "thread" then f else coroutine.create(f)
end

task = {}
function task.spawn(f: any, ...): thread
	local thread = thread_of(f)
	resume(thread, ...)
	return thread
end
function task.defer(f: any, ...): thread
	local thread = thread_of(f)
	later(now, thread, ...)
	return thread
end
function task.delay(seconds: number, f: any, ...): thread
	local thread = thread_of(f)
	later(now + seconds, thread, ...)
	return thread
end
function task.wait(seconds: number?): number
	later(now + (seconds or 0), coroutine.running())
	coroutine.yield()
	return seconds or 0
end
function task.cancel(thread: thread)
	if coroutine.status(thread) == "running" or coroutine.status(thread) == "normal" then
		error("cannot cancel a thread that is running", 2)
	end
	coroutine.close(thread)
end

-- An event: `Connect` gives a connection, and `fire` runs each handler on a
-- thread of its own, at once, as Roblox does with immediate signals.
local function event()
	local handlers = {}
	local e = {}
	function e:Connect(f)
		local c = { Connected = true }
		function c:Disconnect()
			c.Connected = false
		end
		table.insert(handlers, { f = f, c = c })
		return c
	end
	function e.fire(...)
		for _, h in table.clone(handlers) do
			if h.c.Connected then
				task.spawn(h.f, ...)
			end
		end
	end
	return e
end

Instance = {}
function Instance.new(class: string): any
	local i = { ClassName = class, Name = class, Destroying = event() }
	function i:Destroy()
		i.Destroying.fire()
		i.Parent = nil
	end
	function i:IsA(c: string): boolean
		return c == class or c == "Instance"
	end
	return i
end
workspace = Instance.new("Workspace")
-- Roblox's server time moves between two reads, by about a microsecond.
local server_time = 0
function workspace:GetServerTimeNow(): number
	server_time = math.max(server_time + 1e-6, 1797283421 + now)
	return server_time
end
function warn(...)
	print("warning:", ...)
end

task.spawn(program)
while #queue > 0 do
	local first = 1
	for k = 2, #queue do
		local a, b = queue[k], queue[first]
		if a.at < b.at or (a.at == b.at and a.order < b.order) then
			first = k
		end
	end
	local next = table.remove(queue, first)
	now = next.at
	resume(next.thread, table.unpack(next.values, 1, next.values.n))
end
