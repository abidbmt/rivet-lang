-- Pain 55, what Roblox itself gives a live server, asked of a real one: structured logging
-- (LogService:Info, Warn, Error, Log and Output with a `{key}` template and a context table,
-- LogService:GetLogger and Logger), what MessageOut and GetLogHistory hand a script, the memory a
-- script can read (Stats, gcinfo, debug.setmemorycategory), and the cost of each, in µs, against
-- print and warn by hand. Run as a Luau execution task by research/bench/live-roblox.sh; off
-- Roblox it runs on the stand-in, which has none of these, and says so.

local LogService = game:GetService("LogService")
local Stats = game:GetService("Stats")

-- What it finds is printed at the end, together: a task's log keeps only its last few thousand
-- lines, and the costs below write 6,000.
local found = {}
local function say(...)
	local parts = table.pack(...)
	for i = 1, parts.n do
		parts[i] = tostring(parts[i])
	end
	table.insert(found, table.concat(parts, " | ", 1, parts.n))
end

local function show(v, depth)
	depth = depth or 0
	if typeof(v) ~= "table" then
		return typeof(v) == "string" and string.format("%q", v) or tostring(v)
	end
	if depth > 2 then
		return "{...}"
	end
	local keys = {}
	for k in v do
		table.insert(keys, k)
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	local out = {}
	for _, k in keys do
		table.insert(out, `{k} = {show(v[k], depth + 1)}`)
	end
	return "{" .. table.concat(out, ", ") .. "}"
end

local item, coins, price = "sword", 5, 9

-- What a script hears and keeps of each kind of line.
local heard = {}
local connection = LogService.MessageOut:Connect(function(message, kind, context)
	table.insert(heard, { message = message, kind = kind, context = context })
end)

local function last_history()
	local history = LogService:GetLogHistory()
	return history[#history], #history
end

local function ask(label, f)
	table.clear(heard)
	local ok, err = pcall(f)
	task.wait()
	local h = heard[#heard]
	local entry = last_history()
	say(
		"line",
		label,
		ok and "goes on" or `stops: {show(err)}`,
		h and `MessageOut: {show(h.message)}, {h.kind}, context {show(h.context)}` or "MessageOut: nothing",
		entry and `history: {show(entry)}` or "history: nothing"
	)
end

local has_structured = LogService.Info ~= nil
say("structured logging", has_structured and "yes" or "no")
if has_structured then
	ask("print by hand", function()
		print(`probe-a could not buy {item}: {coins} coins, needs {price}`)
	end)
	ask("LogService:Info", function()
		LogService:Info("probe-b could not buy {item}: {coins} coins, needs {price}", { item = item, coins = coins, price = price })
	end)
	ask("LogService:Warn", function()
		LogService:Warn("probe-c could not buy {item}: {coins} coins, needs {price}", { item = item, coins = coins, price = price })
	end)
	ask("LogService:Output", function()
		LogService:Output("probe-d could not buy {item}", { item = item })
	end)
	ask("LogService:Log, MessageWarning", function()
		LogService:Log(Enum.MessageType.MessageWarning, "probe-e could not buy {item}", { item = item })
	end)
	ask("LogService:Error, in pcall", function()
		LogService:Error("probe-f could not buy {item}", { item = item })
	end)
	ask("a key the context lacks", function()
		LogService:Info("probe-g could not buy {item} for {who}", { item = item })
	end)
	ask("an Instance, a table and a function as values", function()
		LogService:Info("probe-h {part} {list} {f}", { part = workspace, list = { 1, 2 }, f = print })
	end)
	ask("keys that are not names", function()
		LogService:Info("probe-l {player.Name} has {coins + 1} and {gems[2]}", { ["player.Name"] = "Ana", ["coins + 1"] = 6, ["gems[2]"] = "ruby" })
	end)
	ask("Info without a context", function()
		LogService:Info("probe-i could not buy {item}")
	end)
	local shop = LogService:GetLogger("Shop")
	local buy = shop:GetLogger("Buy")
	say("logger", shop.Name, shop.FullPath, buy.Name, buy.FullPath)
	local below = {}
	local below_connection = shop.MessageOut:Connect(function(message)
		table.insert(below, message)
	end)
	ask("Logger Shop.Buy, Warn", function()
		buy:Warn("probe-j could not buy {item}: {coins} coins, needs {price}", { item = item, coins = coins, price = price })
	end)
	say("the Shop logger heard its child's line", #below > 0 and show(below[#below]) or "no")
	below_connection:Disconnect()
	local okName, errName = pcall(function()
		return LogService:GetLogger("Shop.Buy")
	end)
	say("a logger named with a dot", okName and "made" or `refused: {errName}`)

	-- How much history a script can read back.
	for i = 1, 600 do
		LogService:Info("probe-k {i}", { i = i })
	end
	task.wait()
	local history = LogService:GetLogHistory()
	say("history after 600 more lines", #history, history[1] and show(history[1].message) or "")
end
connection:Disconnect()

-- Memory a script can read.
local function try(label, f)
	local ok, v = pcall(f)
	say("memory", label, ok and show(v) or `refused: {v}`)
end
try("Stats.MemoryTrackingEnabled", function()
	return Stats.MemoryTrackingEnabled
end)
try("Stats:GetTotalMemoryUsageMb()", function()
	return math.round(Stats:GetTotalMemoryUsageMb())
end)
try("Stats:GetMemoryUsageMbForTag(LuaHeap)", function()
	return string.format("%.2f", Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap))
end)
try("Stats:GetMemoryUsageMbForTag(Script)", function()
	return string.format("%.2f", Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Script))
end)
try("Stats.InstanceCount", function()
	return Stats.InstanceCount
end)
try("gcinfo() KB", function()
	return gcinfo()
end)
try("Stats:GetMemoryCategoryNames(), how many and the first 12", function()
	local names = Stats:GetMemoryCategoryNames()
	local some = {}
	for i = 1, math.min(12, #names) do
		some[i] = names[i]
	end
	return `{#names}: {table.concat(some, ", ")}`
end)
try("Stats:GetMemoryUsageMbAllCategories(), its shape", function()
	local all = Stats:GetMemoryUsageMbAllCategories()
	local n, sample = 0, nil
	for k, v in all do
		n += 1
		sample = sample or `{show(k)} = {show(v)}`
	end
	return `{typeof(all)}, {n} entries, e.g. {sample}`
end)
try("debug.setmemorycategory", function()
	local before = debug.setmemorycategory("rivet probe")
	local again = debug.setmemorycategory("rivet probe 2")
	debug.resetmemorycategory()
	return `allowed; the category before was {show(before)}, then {show(again)}`
end)

-- Costs, µs a call: the middle of 5 runs of N calls each. Lines go to the log as on a live
-- server.
local N = 200
local function time(label, f)
	local runs = {}
	for r = 1, 5 do
		local t = os.clock()
		for i = 1, N do
			f(i)
		end
		runs[r] = (os.clock() - t) / N * 1e6
	end
	table.sort(runs)
	say("cost", label, string.format("%.2f us", runs[3]))
end

time("nothing", function() end)
time("print by hand, a line with 3 values", function(i)
	print(`probe-t could not buy {item}: {coins} coins, needs {price} {i}`)
end)
time("warn by hand, the same", function(i)
	warn(`probe-t could not buy {item}: {coins} coins, needs {price} {i}`)
end)
if has_structured then
	time("LogService:Info, template and 4 values", function(i)
		LogService:Info("probe-t could not buy {item}: {coins} coins, needs {price} {i}", { item = item, coins = coins, price = price, i = i })
	end)
	time("LogService:Warn, the same", function(i)
		LogService:Warn("probe-t could not buy {item}: {coins} coins, needs {price} {i}", { item = item, coins = coins, price = price, i = i })
	end)
	local logger = LogService:GetLogger("Shop"):GetLogger("Buy")
	time("Logger Shop.Buy :Warn, the same", function(i)
		logger:Warn("probe-t could not buy {item}: {coins} coins, needs {price} {i}", { item = item, coins = coins, price = price, i = i })
	end)
	time("pcall(LogService.Warn, ...), as Rivet's stops write", function(i)
		pcall(LogService.Warn, LogService, "probe-t could not buy {item}: {coins} coins, needs {price} {i}", { item = item, coins = coins, price = price, i = i })
	end)
	time("LogService:Output, the same", function(i)
		LogService:Output("probe-t could not buy {item}: {coins} coins, needs {price} {i}", { item = item, coins = coins, price = price, i = i })
	end)
	time("LogService:Info, a plain string", function(i)
		LogService:Info(`probe-t could not buy {item}: {coins} coins, needs {price} {i}`)
	end)
end
time("Stats:GetTotalMemoryUsageMb()", function()
	Stats:GetTotalMemoryUsageMb()
end)
time("Stats:GetMemoryUsageMbForTag(LuaHeap)", function()
	Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap)
end)
time("gcinfo()", function()
	gcinfo()
end)
time("debug.setmemorycategory and resetmemorycategory", function()
	debug.setmemorycategory("rivet probe")
	debug.resetmemorycategory()
end)
time("debug.profilebegin and profileend", function()
	debug.profilebegin("rivet probe")
	debug.profileend()
end)

for _, line in found do
	print(line)
end
