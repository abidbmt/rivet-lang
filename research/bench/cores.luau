-- Pain 64: what running on several cores costs on Roblox, as far as a Luau execution task can run
-- it. A task's script is under no Actor and its DataModel is not running, so it can't bind an
-- Actor's messages or desynchronize (the probes say so); what it can time are the pieces every
-- library pays on the calling side: a message sent to an Actor, a result fired back through a
-- BindableEvent, a SharedTable written and read, and the Instances some make for each job.
-- One call of each, the middle of 5 rounds; a payload of n numbers is sent fewer times as n grows.
-- Run by research/bench/cores.sh.
local clock = os.clock
local ROUNDS = 5

local function try(what: string, f: () -> ())
	local ok, err = pcall(f)
	print(`probe | {what} | {if ok then "works" else "stops: " .. tostring(err)}`)
end

local function middle(times: { number }): number
	table.sort(times)
	return times[(#times + 1) // 2]
end

-- `f(i)` once per call, `calls` calls a round; `before()` makes what a round needs, untimed.
local function measure(what: string, calls: number, f: (number, any) -> (), before: (() -> any)?)
	local times = {}
	for round = 1, ROUNDS do
		local made = if before then before() else nil
		local start = clock()
		for i = 1, calls do
			f(i, made)
		end
		times[round] = (clock() - start) / calls * 1e6
		if type(made) == "table" and made.done then
			made.done()
		end
	end
	print(`time | {what} | {string.format("%.3f", middle(times))} us`)
end

local function numbers(n: number): { number }
	local list = table.create(n)
	for i = 1, n do
		list[i] = i * 0.5
	end
	return list
end

local function calls_for(n: number): number
	return math.clamp(200000 // math.max(n, 1), 20, 10000)
end

-- What a task can and can't do with an Actor.
local RunService = game:GetService("RunService")
print(`probe | RunService:IsRunning() | {RunService:IsRunning()}`)
try("task.desynchronize()", function()
	task.desynchronize()
	task.synchronize()
end)
local probe = Instance.new("Actor")
probe.Parent = workspace
try("Actor:BindToMessageParallel", function()
	probe:BindToMessageParallel("go", function() end)
end)
try("Actor:SendMessage", function()
	probe:SendMessage("go", 1)
end)
try("RunService.Heartbeat:ConnectParallel", function()
	RunService.Heartbeat:ConnectParallel(function() end):Disconnect()
end)
try("SharedTable", function()
	local s = SharedTable.new({ 1, 2, 3 })
	assert(SharedTable.size(s) == 3)
end)
probe:Destroy()

-- A fresh Actor each round, so messages that are never read don't pile up.
local function actor()
	local a = Instance.new("Actor")
	a.Parent = workspace
	return { actor = a, done = function()
		a:Destroy()
	end }
end

-- Sending to an Actor: the topic alone, a job's range, and data, which Roblox copies.
measure("SendMessage, the topic alone", 10000, function(_, made)
	made.actor:SendMessage("job")
end, actor)
measure("SendMessage, a range: 5 numbers", 10000, function(i, made)
	made.actor:SendMessage("job", i, 10000, 1250, true, 7)
end, actor)
for _, n in { 100, 1000, 10000 } do
	local list = numbers(n)
	measure(`SendMessage, a table of {n} numbers`, calls_for(n), function(_, made)
		made.actor:SendMessage("job", list)
	end, actor)
end
do
	local shared = SharedTable.new(numbers(10000))
	measure("SendMessage, a SharedTable of 10000 numbers", 10000, function(_, made)
		made.actor:SendMessage("job", shared)
	end, actor)
	local bytes = buffer.create(80000)
	measure("SendMessage, a buffer of 10000 numbers (80000 bytes)", calls_for(10000), function(_, made)
		made.actor:SendMessage("job", bytes)
	end, actor)
end

-- A result fired back through a BindableEvent with a listener, as most libraries return one.
local function event()
	local e = Instance.new("BindableEvent")
	e.Event:Connect(function() end)
	return { event = e, done = function()
		e:Destroy()
	end }
end
measure("BindableEvent:Fire, a number", 10000, function(i, made)
	made.event:Fire(i)
end, event)
for _, n in { 100, 1000, 10000 } do
	local list = numbers(n)
	measure(`BindableEvent:Fire, a table of {n} numbers`, calls_for(n), function(_, made)
		made.event:Fire(list)
	end, event)
end

-- What some libraries make or change for each job.
local folder = Instance.new("Folder")
folder.Parent = workspace
measure("a BindableEvent made, parented and destroyed", 2000, function()
	local e = Instance.new("BindableEvent")
	e.Parent = folder
	e:Destroy()
end)
measure("Actor:SetAttribute", 10000, function(i, made)
	made.actor:SetAttribute("id", i)
end, actor)

-- A SharedTable beside a plain table: 10000 numbers written, read, counted up and copied out.
local N = 10000
local function each(what: string, plain: (number) -> (), shared: (number) -> ())
	measure(`{what}, a table`, N, plain)
	measure(`{what}, a SharedTable`, N, shared)
end
do
	local t, s = table.create(N), SharedTable.new()
	each("write a number", function(i)
		t[i] = i
	end, function(i)
		s[i] = i
	end)
	local sum = 0
	each("read a number", function(i)
		sum += t[i]
	end, function(i)
		sum += s[i]
	end)
	each("count up", function(i)
		t[1] += 1
	end, function(i)
		SharedTable.increment(s, 1, 1)
	end)
	local full = SharedTable.new(numbers(N))
	measure("a SharedTable of 10000 numbers copied into a table", 20, function()
		local out = {}
		for k, v in full do
			out[k] = v
		end
	end)
	local list = numbers(N)
	measure("SharedTable.new from a table of 10000 numbers", 20, function()
		SharedTable.new(list)
	end)
	measure("SharedTable.clone of 10000 numbers", 200, function()
		SharedTable.clone(full)
	end)
end

-- The same numbers packed into a buffer, sent as bytes, and read back.
do
	local list = numbers(N)
	local bytes = buffer.create(N * 8)
	measure("10000 numbers written into a buffer", 200, function()
		for i = 1, N do
			buffer.writef64(bytes, (i - 1) * 8, list[i])
		end
	end)
	measure("10000 numbers read from a buffer", 200, function()
		local out = table.create(N)
		for i = 1, N do
			out[i] = buffer.readf64(bytes, (i - 1) * 8)
		end
	end)
end

-- The job itself, for scale: 10000 numbers squared into a table.
do
	local list = numbers(N)
	measure("the job: 10000 numbers squared, serial", 200, function()
		local out = table.create(N)
		for i = 1, N do
			out[i] = list[i] * list[i]
		end
	end)
end
folder:Destroy()
