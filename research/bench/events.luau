-- Pain 59: every signal library in the collection, on the events between parts of game 21
-- (Apiary), beside the same by hand and Rivet's `event fn`. Each version is a file in events/,
-- written as its README writes it; it hands this file the library's own calls:
--   make()          a new event
--   on(e, f)        f hears e; gives what `off` takes
--   off(e, c)       f no longer hears e
--   fire(e, ...)    calls every handler
--   wait(e)         waits for the next fire and gives its values (nil: the library has none)
--   once(e, f)      f hears the next fire only (nil: none)
-- Rivet's version gives the jobs and the questions whole, in Rivet (events.rivet), since its
-- handlers are `on` blocks, not functions handed in.
--
-- Three jobs, timed, each the middle of ROUNDS rounds, the versions in turn:
--   a fire       `gathered(bee, flower, nectar)` heard by three handlers (the hive, a quest, the
--                board), 100,000 times
--   a watch      a quest hears one fire, then stops: a fourth handler connected, one fire, ended,
--                10,000 times, the three still listening
--   a wait       a thread waits for the next fire and takes its nectar, 10,000 times
-- A job ends when every handler has run: an event whose handlers Roblox defers runs them before
-- the time is taken. Then the questions: the order, a stop, a handler that waits, handlers that
-- start and end during a fire, the values, once, a wait's values, ending twice, and whether the
-- handlers ran before the fire returned.
-- Built and run by research/bench/events.sh, every version in one Luau execution task.
local ONLY = __only
local ROUNDS = 5
local FIRES, WATCHES, WAITS = 100000, 10000, 10000
local clock = os.clock

local names = {
	"by hand, a list",
	"by hand, a BindableEvent",
	"Rivet event fn",
	"GoodSignal",
	"sleitnick/signal",
	"LemonSignal",
	"LimeSignal",
	"LuauSignal",
	"LastTalon's signal",
	"Javelin",
	"AcidSignal",
	"Wire",
	"object-event",
	"Nevermore Signal",
	"red-blox Signal",
	"SignalPlus",
	"TrueSignal",
	"stratiz Signal",
	"@rbxts/signal",
	"@rbxts/goodsignal",
	"rbx-better-signal",
	"hidden-signal",
	"lightsignal",
	"Beacon",
	"BetterSignal",
	"Ping",
	"SignalsTooling",
	"Emitter",
	"EventEmitter",
	"signal-plus",
}
local files = {
	["by hand, a list"] = "by-hand",
	["by hand, a BindableEvent"] = "bindable",
	["Rivet event fn"] = "rivet",
	["GoodSignal"] = "goodsignal",
	["sleitnick/signal"] = "sleitnick",
	["LemonSignal"] = "lemonsignal",
	["LimeSignal"] = "limesignal",
	["LuauSignal"] = "luausignal",
	["LastTalon's signal"] = "lasttalon",
	["Javelin"] = "javelin",
	["AcidSignal"] = "acidsignal",
	["Wire"] = "wire",
	["object-event"] = "object-event",
	["Nevermore Signal"] = "nevermore",
	["red-blox Signal"] = "redblox",
	["SignalPlus"] = "signalplus",
	["TrueSignal"] = "truesignal",
	["stratiz Signal"] = "stratiz",
	["@rbxts/signal"] = "rbxts-signal",
	["@rbxts/goodsignal"] = "rbxts-goodsignal",
	["rbx-better-signal"] = "rbx-better-signal",
	["hidden-signal"] = "hidden-signal",
	["lightsignal"] = "lightsignal",
	["Beacon"] = "beacon",
	["BetterSignal"] = "bettersignal",
	["Ping"] = "ping",
	["SignalsTooling"] = "signals-tooling",
	["Emitter"] = "emitter",
	["EventEmitter"] = "eventemitter",
	["signal-plus"] = "signal-plus",
}
local running = {}
for _, name in names do
	if ONLY == nil or table.find(string.split(ONLY, ","), name) then
		table.insert(running, name)
	end
end

-- What compiled roblox-ts finds in ReplicatedStorage, where roblox-ts puts it.
for _, folder in { "rbxts_include", "node_modules" } do
	Packages[folder].Parent = game:GetService("ReplicatedStorage")
end

local LogService = game:GetService("LogService")
local log: { { string } }? = nil
if LogService.MessageOut then -- off Roblox, the stand-in has no output to hear
	LogService.MessageOut:Connect(function(message, kind)
		if log then
			table.insert(log, { message, kind.Name })
		end
	end)
end

-- Lets what Roblox deferred run: this thread queues itself behind it, three times over for work
-- that defers more, all within the same frame. Off Roblox, the stand-in's own.
local flush = __flush or function()
	for _ = 1, 3 do
		task.defer(coroutine.running())
		coroutine.yield()
	end
end

-- How fast this machine runs Luau: a fixed loop, the middle of 21 (events.sh sorts tasks by it).
local loop
do
	local times = {}
	for round = 1, 21 do
		local t0 = clock()
		local list = table.create(2000)
		for i = 1, 2000 do
			list[i] = i * 2
		end
		local sum = 0
		for i = 1, 2000 do
			sum += list[i]
		end
		times[round] = clock() - t0
	end
	table.sort(times)
	loop = times[11] * 1e6
end
print(string.format("server | all | a fixed loop | %.2f us", loop))
-- A script can't read Workspace.SignalBehavior ("not a valid member"): a BindableEvent's handler, run at once or
-- later, says which it is.
do
	local ran = false
	local b = Instance.new("BindableEvent")
	b.Event:Connect(function()
		ran = true
	end)
	b:Fire()
	print(`probe | all | a BindableEvent's handler runs | {if ran then "at once (Immediate)" else "later (Deferred)"}`)
	b:Destroy()
end

local bee = Instance.new("Model")
bee.Name = "Ana"
local flower = Instance.new("Part")
flower.Name = "Clover"

local versions = {}
local failed = {}
for _, name in running do
	local ok, v = pcall(function()
		local made = require(Packages.Game[files[name]])(Packages)
		made.name = name
		return made
	end)
	if ok then
		versions[name] = v
	else
		failed[name] = true
		print(`events | {name} | failed to load: {tostring(v)}`)
	end
end

-- The handlers every library gets, and what they count.
local state = { total = 0, big = 0, last = nil :: any, heard = 0, got = 0, woke = 0 }
local function reset()
	state.total, state.big, state.last, state.heard, state.got, state.woke = 0, 0, nil, 0, 0, 0
end
local function hive(_, _, nectar)
	state.total += nectar
end
local function quest(_, _, nectar)
	if nectar > 3 then
		state.big += 1
	end
end
local function board(who)
	state.last = who
end
local function watcher(_, _, nectar)
	state.heard += nectar
end

-- The jobs, from a library's calls. Each returns its time in seconds.
local function jobs_of(v)
	local j = {}
	j.reset = reset
	function j.fired()
		return `total {state.total}, quests {state.big}, last {if state.last then state.last.Name else "nobody"}`
	end
	function j.watched()
		return `the watch {state.heard}`
	end
	function j.waited()
		return `the waits {state.got}`
	end
	function j.woke()
		return state.woke
	end
	function j.listen()
		local e = v.make()
		return e, { v.on(e, hive), v.on(e, quest), v.on(e, board) }
	end
	function j.unlisten(e, cs)
		for _, c in cs do
			v.off(e, c)
		end
	end
	function j.fire(e, n)
		local fire = v.fire
		local t0 = clock()
		for i = 1, n do
			fire(e, bee, flower, i % 7)
		end
		flush()
		return clock() - t0
	end
	function j.watch(e, n)
		local on, off, fire = v.on, v.off, v.fire
		local t0 = clock()
		for i = 1, n do
			local c = on(e, watcher)
			fire(e, bee, flower, i % 7)
			off(e, c)
		end
		flush()
		return clock() - t0
	end
	if v.wait then
		local wait = v.wait
		local function waiter(e)
			local _, _, nectar = wait(e)
			state.woke += 1
			if type(nectar) == "number" then
				state.got += nectar
			end
		end
		function j.wait(e, n)
			local fire = v.fire
			local t0 = clock()
			for i = 1, n do
				task.spawn(waiter, e)
				fire(e, bee, flower, i % 7)
			end
			flush()
			return clock() - t0
		end
	end
	return j
end

-- The answers each version gives, from a library's calls; Rivet's come from events.rivet.
local function ask(v)
	local a = {}
	local function seen_list()
		local seen = {}
		return seen, function(label)
			return function()
				table.insert(seen, label)
			end
		end
	end
	function a.order()
		local e = v.make()
		local seen, mark = seen_list()
		local cs = { v.on(e, mark("1")), v.on(e, mark("2")), v.on(e, mark("3")) }
		v.fire(e, bee, flower, 1)
		flush()
		for _, c in cs do
			v.off(e, c)
		end
		return table.concat(seen, " ")
	end
	function a.stop()
		local e = v.make()
		local seen, mark = seen_list()
		local cs = {
			v.on(e, function()
				error("no nectar")
			end),
			v.on(e, mark("2")),
			v.on(e, mark("3")),
		}
		local ok = pcall(v.fire, e, bee, flower, 1)
		flush()
		for _, c in cs do
			v.off(e, c)
		end
		return table.concat(seen, " "), ok
	end
	function a.waits()
		local e = v.make()
		local seen, mark = seen_list()
		local cs = {
			v.on(e, function()
				task.wait(0.05)
				table.insert(seen, "1")
			end),
			v.on(e, mark("2")),
		}
		local t0 = clock()
		v.fire(e, bee, flower, 1)
		local took = clock() - t0
		local at_return = table.concat(seen, " ")
		task.wait(0.15)
		for _, c in cs do
			v.off(e, c)
		end
		return took, at_return, table.concat(seen, " ")
	end
	function a.joined()
		local e = v.make()
		local heard, late = 0, nil
		local first
		first = v.on(e, function()
			if late == nil then
				late = v.on(e, function()
					heard += 1
				end)
			end
		end)
		v.fire(e, bee, flower, 1)
		flush()
		local in_that = heard
		v.off(e, first)
		if late then
			v.off(e, late)
		end
		return in_that > 0
	end
	function a.left()
		local e = v.make()
		local ran = false
		local third
		local cs = {
			v.on(e, function()
				v.off(e, third)
			end),
			v.on(e, function() end),
		}
		third = v.on(e, function()
			ran = true
		end)
		v.fire(e, bee, flower, 1)
		flush()
		for _, c in cs do
			v.off(e, c)
		end
		return ran
	end
	function a.values()
		local e = v.make()
		local sent = setmetatable({}, { __index = function() return "kept" end })
		local got, count, third
		local c = v.on(e, function(...)
			got, count, third = (...), select("#", ...), select(3, ...)
		end)
		v.fire(e, sent, nil, 3)
		flush()
		v.off(e, c)
		if got == nil then
			return nil
		end
		return rawequal(got, sent), getmetatable(got) ~= nil, count, third
	end
	if v.once then
		function a.once()
			local e = v.make()
			local heard = 0
			v.once(e, function()
				heard += 1
			end)
			v.fire(e, bee, flower, 1)
			flush()
			v.fire(e, bee, flower, 1)
			flush()
			return heard
		end
	end
	local wait_for = v.wait or v.ask_wait
	if wait_for then
		function a.waited()
			local e = v.make()
			local sent = {}
			local got, count
			task.spawn(function()
				local results = table.pack(wait_for(e))
				got, count = results[1], results.n
			end)
			v.fire(e, sent, nil, 3)
			flush()
			task.wait(0.1)
			if got == nil then
				return nil
			end
			return rawequal(got, sent), count
		end
	end
	function a.twice()
		local e = v.make()
		local c = v.on(e, function() end)
		v.off(e, c)
		local ok, message = pcall(v.off, e, c)
		return if ok then "nothing" else tostring(message)
	end
	function a.before()
		local e = v.make()
		local ran = false
		local c = v.on(e, function()
			ran = true
		end)
		v.fire(e, bee, flower, 1)
		local before = ran
		flush()
		v.off(e, c)
		return before
	end
	return a
end

local function yes(b: boolean)
	return if b then "yes" else "no"
end
local function cut(text: string, n: number)
	text = string.gsub(text, "\n", " / ")
	return if #text > n then string.sub(text, 1, n) .. "..." else text
end

local function probe(name: string, what: string, answer: any)
	print(`probe | {name} | {what} | {answer}`)
end

-- The questions, asked of each version once.
for _, name in running do
	local v = versions[name]
	if not v then
		continue
	end
	local a = v.ask or ask(v)
	local ok, err = pcall(function()
		probe(name, "the order handlers 1, 2, 3 ran in", a.order())
		log = {}
		local others, went_on = a.stop()
		task.wait(0.1)
		local said, count = nil, 0
		for _, line in log :: { { string } } do
			if string.find(line[1], "no nectar", 1, true) then
				count += 1
				said = said or `{line[2]}: {line[1]}`
			end
		end
		log = nil
		probe(name, "the first handler stops: the others ran", if others == "" then "none" else others)
		probe(name, "the first handler stops: the fire", if went_on then "returned" else "stopped with it")
		probe(name, "the first handler stops: the output", if said then `{count} line(s) name it; the first, {cut(said, 150)}` else "nothing")
		local took, at_return, after = a.waits()
		probe(name, "the first handler waits 0.05 s: the fire returned", if took < 0.01 then "at once" else string.format("after %.2f s", took))
		probe(name, "the first handler waits 0.05 s: what had run when it returned", if at_return == "" then "nothing" else at_return)
		probe(name, "the first handler waits 0.05 s: what ran in all", after)
		probe(name, "a handler connected during a fire heard that fire", yes(a.joined()))
		probe(name, "a handler ended during a fire, before its turn, ran", yes(a.left()))
		local same, meta, count3, third = a.values()
		if same == nil then
			probe(name, "fire(t, nil, 3): the handler got", "nothing")
		elseif meta == "typed" then
			probe(name, "fire(t, nil, 3): the handler got", `the same table: {yes(same)}; values typed`)
		else
			probe(name, "fire(t, nil, 3): the handler got", `the same table: {yes(same)}; its metatable: {if meta then "kept" else "lost"}; {count3} values, the third {tostring(third)}`)
		end
		probe(name, "once, then two fires: heard", if a.once then tostring(a.once()) else "no once")
		if a.waited then
			local wsame, wcount = a.waited()
			probe(name, "wait, then fire(t, nil, 3): it gave", if wsame == nil then "nothing" elseif wcount == "typed" then `the same table: {yes(wsame)}; values typed` else `the same table: {yes(wsame)}; {wcount} values`)
		else
			probe(name, "wait, then fire(t, nil, 3): it gave", "no wait")
		end
		probe(name, "a handler ended twice", a.twice())
		probe(name, "the handlers ran before the fire returned", yes(a.before()))
	end)
	if not ok then
		print(`events | {name} | a question failed: {cut(tostring(err), 200)}`)
	end
	task.wait()
end

-- The jobs, timed: ROUNDS rounds, the versions in turn.
local times = {}
local heard = {}
local wait_failed = {}
for _, name in running do
	times[name] = { fire = {}, watch = {}, wait = {} }
end
for _ = 1, ROUNDS do
	for _, name in running do
		local v = versions[name]
		if not v or failed[name] then
			continue
		end
		local ok, err = pcall(function()
			local j = v.jobs or jobs_of(v)
			j.reset()
			local e, cs = j.listen(bee, flower)
			table.insert(times[name].fire, j.fire(e, FIRES))
			local fired = j.fired()
			table.insert(times[name].watch, j.watch(e, WATCHES))
			local watched = j.watched()
			local waited = if wait_failed[name] then "the waits failed" else "no wait"
			if j.wait and not wait_failed[name] then
				local went, took = pcall(j.wait, e, WAITS)
				if not went then
					wait_failed[name] = true
					print(`events | {name} | the waits failed: {cut(tostring(took), 200)}`)
					heard[name] = `{fired}; {watched}; the waits failed`
					j.unlisten(e, cs)
					return
				end
				table.insert(times[name].wait, took)
				-- A library whose waits wake on a later frame: how many frames, up to 2 s.
				local later = ""
				if j.woke and j.woke() < WAITS then
					local woke, frames, t0 = j.woke(), 0, clock()
					while j.woke() < WAITS and clock() - t0 < 2 do
						task.wait()
						frames += 1
					end
					later = ` ({woke} woke in the frame, {j.woke()} after {frames} more)`
				end
				waited = j.waited() .. later
			end
			j.unlisten(e, cs)
			heard[name] = `{fired}; {watched}; {waited}`
		end)
		if not ok then
			failed[name] = true
			print(`events | {name} | failed: {cut(tostring(err), 200)}`)
		end
		task.wait()
	end
end

local function middle(list)
	table.sort(list)
	return list[(#list + 1) // 2]
end
for _, name in running do
	if failed[name] or not versions[name] then
		continue
	end
	print(string.format("time | %s | a fire, three handlers | %.4f us", name, middle(times[name].fire) / FIRES * 1e6))
	print(string.format("time | %s | a watch: connect, fire, end | %.4f us", name, middle(times[name].watch) / WATCHES * 1e6))
	if #times[name].wait > 0 then
		print(string.format("time | %s | a wait and its fire | %.4f us", name, middle(times[name].wait) / WAITS * 1e6))
	end
	probe(name, "what the handlers counted", heard[name])
end
