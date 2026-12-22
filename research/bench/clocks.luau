-- Pain 61: every clock and timer library in the collection, on game 22's clocks (Clocktower), beside
-- the same by hand three ways and Anvil. Each version is a file in clocks/ (clocks/ts/ for the
-- roblox-ts ones), written as its README writes it; it hands this file what it has of:
--   after(seconds, f)     f runs once, that many seconds on; gives what cancel takes
--   every(seconds, f)     f runs every that many seconds; gives what cancel takes
--   cancel(handle)        stops one (cancel_after and cancel_every where the two differ)
--   count(seconds, shown) shown(left) for each whole second left, down to 0; gives what cancel takes
--   text(ends)            the round's clock, "2:41", for a round that ends at that server moment
--   now()                 the library's clock
--   cooldown(seconds, f)  a press that runs f, at most once in that many seconds
-- The clocks Roblox has are versions here too, each a now().
--
-- The jobs, each timed or counted on every version that has it:
--   once        200 timers of 0.05 s to 1 s at once, and 200 more cancelled: how late each ran
--   repeat      every 0.25 s for 10 s: how many ran, and how late the 40th was (the drift)
--   count down  5 s, shown each second: what was shown, and how late
--   a stall     every 0.25 s while the server stops 1 s: what ran in the 40 ms after, and in all
--   the cost    a timer started and cancelled, 5,000 times; what 2,000 waiting timers cost a frame
--   text        the clock for 3:00, 2:59.2, 1:00, 0:59.5, 0.4 s, 0, past the end, 1:02:05 and a day
--   clocks      a read; how far from the server's clock; its step; how far it moves in 0.5 s
--   cooldowns   presses at 0 s and 0.5 s and 1.2 s of a 1 s cooldown: which ran
-- and the questions: a stop in a repeat, a cancel inside one, a cancel twice and after it ran, a
-- callback that waits, and once with 0 seconds.
-- Built and run by research/bench/clocks.sh, every version in one Luau execution task.
local ONLY = __only
local clock = os.clock
local RunService = game:GetService("RunService")
local LogService = game:GetService("LogService")
local ROUNDS = 5
local STARTS, WAITING, READS, TEXTS, PRESSES = 5000, 2000, 100000, 20000, 50000

local names = {
	"by hand: task",
	"by hand: Heartbeat",
	"by hand: the usual way",
	"Anvil",
	"sleitnick Timer",
	"sleitnick Timer (no drift)",
	"set-timeout",
	"Bytebit Timer",
	"luau-polyfill",
	"rx",
	"jsnatives",
	"red-blox Clock",
	"zycore",
	"tool_pack Timer",
	"tool_pack CallbackTimer",
	"droblox-core Timer",
	"Nevermore",
	"Aloha Timer",
	"hammer interval",
	"timespan",
	"atlas Time",
	"Scribe Clock",
	"geode Clock",
}
local files = {
	["by hand: task"] = "by-hand-task",
	["by hand: Heartbeat"] = "by-hand-frame",
	["by hand: the usual way"] = "by-hand-loop",
	["Anvil"] = "anvil",
	["sleitnick Timer"] = "sleitnick",
	["sleitnick Timer (no drift)"] = "sleitnick-nodrift",
	["set-timeout"] = "set-timeout",
	["Bytebit Timer"] = "bytebit",
	["luau-polyfill"] = "luau-polyfill",
	["rx"] = "rx",
	["jsnatives"] = "jsnatives",
	["red-blox Clock"] = "redblox",
	["zycore"] = "zycore",
	["tool_pack Timer"] = "tool-pack",
	["tool_pack CallbackTimer"] = "tool-pack-callback",
	["droblox-core Timer"] = "droblox",
	["Nevermore"] = "nevermore",
	["Aloha Timer"] = "aloha",
	["hammer interval"] = "hammer",
	["timespan"] = "timespan",
	["atlas Time"] = "atlas",
	["Scribe Clock"] = "scribe",
	["geode Clock"] = "geode",
}
-- Roblox's own clocks, each a version with a now() alone.
local builtin = {
	{ "os.clock()", os.clock },
	{ "time()", time },
	{ "tick()", tick },
	{ "os.time()", os.time },
	{
		"DateTime.now()",
		function()
			return DateTime.now().UnixTimestampMillis / 1000
		end,
	},
	{
		"workspace:GetServerTimeNow()",
		function()
			return workspace:GetServerTimeNow()
		end,
	},
}

local running = {}
for _, name in names do
	if ONLY == nil or table.find(string.split(ONLY, ","), name) then
		table.insert(running, name)
	end
end

-- What compiled roblox-ts finds in ReplicatedStorage, where roblox-ts puts it.
for _, folder in { "rbxts_include", "node_modules" } do
	if Packages:FindFirstChild(folder) then
		Packages[folder].Parent = game:GetService("ReplicatedStorage")
	end
end

local log: { { string } }? = nil
if LogService.MessageOut then
	LogService.MessageOut:Connect(function(message, kind)
		if log then
			table.insert(log, { message, kind.Name })
		end
	end)
end

local function cut(text: string, n: number)
	text = string.gsub(text, "\n", " / ")
	return if #text > n then string.sub(text, 1, n) .. "..." else text
end
local function probe(name: string, what: string, answer: any)
	print(`probe | {name} | {what} | {answer}`)
end
local function timed(name: string, what: string, us: number)
	print(string.format("time | %s | %s | %.4f us", name, what, us))
end
local began = clock()
local section = "the start"
local function trace(done: string)
	section = `after {done}`
	print(string.format("trace | all | %s | %.1f s", done, clock() - began))
end
local function middle(list)
	table.sort(list)
	return list[(#list + 1) // 2]
end

-- The bench runs on a thread of its own, so a version that hangs stops it at 100 s with what it
-- printed so far, not at Roblox's 120 s with nothing.
local finished = false
task.spawn(function()
	local ok, err = xpcall(function()
		-- How fast this machine runs Luau: a fixed loop, the middle of 21 (clocks.sh sorts tasks by it).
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
			print(string.format("server | all | a fixed loop | %.2f us", times[11] * 1e6))
		end

		-- The order Heartbeat's handlers run in, which the frame cost below needs.
		local fifo
		do
			local seen = {}
			local a = RunService.Heartbeat:Connect(function()
				table.insert(seen, "a")
			end)
			local b = RunService.Heartbeat:Connect(function()
				table.insert(seen, "b")
			end)
			local c = RunService.Heartbeat:Connect(function()
				table.insert(seen, "c")
			end)
			while #seen < 6 do
				task.wait()
			end
			a:Disconnect()
			b:Disconnect()
			c:Disconnect()
			fifo = seen[1] == "a"
			probe("all", "Heartbeat ran handlers connected a, b, c in the order", table.concat(seen, " ", 1, 3))
			local ran = false
			local e = Instance.new("BindableEvent")
			e.Event:Connect(function()
				ran = true
			end)
			e:Fire()
			probe("all", "a BindableEvent's handler runs", if ran then "at once (Immediate)" else "later (Deferred)")
			probe("all", "RunService:IsRunning(); workspace.DistributedGameTime", `{RunService:IsRunning()}; {workspace.DistributedGameTime}`)
			e:Destroy()
		end

		local versions = {}
		for _, name in running do
			local ok, v = xpcall(function()
				return require(Packages.Game[files[name]])(Packages)
		end, debug.traceback)
		if ok then
			versions[name] = v
		else
			print(`clocks | {name} | failed to load: {cut(tostring(v), 300)}`)
		end
	end
	local function having(field: string)
		local list = {}
		for _, name in running do
			if versions[name] and versions[name][field] then
				table.insert(list, name)
			end
		end
		return list
	end
	local function cancel_after(v)
		return v.cancel_after or v.cancel
	end
	local function cancel_every(v)
		return v.cancel_every or v.cancel
	end
	local function noop() end

	-- Runs job(name, version) for each name at once, each on its own thread, and waits for them all
	-- (or `most` seconds).
	local function at_once(list, most: number, job)
		local left = #list
		for _, name in list do
			task.spawn(function()
				local ok, err = pcall(job, name, versions[name])
				if not ok then
					print(`clocks | {name} | failed: {cut(tostring(err), 300)}`)
				end
				left -= 1
			end)
		end
		local t0 = clock()
		while left > 0 and clock() - t0 < most do
			task.wait()
		end
	end

	trace("loaded")
	-- The clocks: Roblox's own and each library's.
	do
		local clocks = {}
		for _, b in builtin do
			table.insert(clocks, b)
		end
		for _, name in having("now") do
			table.insert(clocks, { name, versions[name].now })
		end
		local before = {}
		for _, c in clocks do
			local name, now = c[1], c[2]
			local ok, err = pcall(function()
				local server = workspace:GetServerTimeNow()
				local off = now() - server
				if name == "time()" or name == "os.clock()" then
					probe(name, "its value", string.format("%.3f", now()))
				end
				probe(name, "the clock minus the server's", if math.abs(off) < 10 then string.format("%.3f s", off) else string.format("%.0f s", off))
				local step, last, distinct = math.huge, now(), 1
				for _ = 1, 20000 do
					local v = now()
					if v ~= last then
						step = math.min(step, math.abs(v - last))
						distinct += 1
						last = v
					end
				end
				probe(name, "its smallest step, over 20,000 reads in a row", if step == math.huge then "never moved" elseif step >= 0.5 then string.format("%.0f s", step) else string.format("%.2f us", step * 1e6))
				local times = {}
				for round = 1, ROUNDS do
					local t0 = clock()
					for _ = 1, READS do
						now()
					end
					times[round] = clock() - t0
				end
				timed(name, "a read", middle(times) / READS * 1e6)
				before[name] = { now(), clock() }
			end)
			if not ok then
				print(`clocks | {name} | the clock failed: {cut(tostring(err), 300)}`)
			end
		end
		task.wait(0.5)
		for _, c in clocks do
			local name, now = c[1], c[2]
			if before[name] then
				local moved = now() - before[name][1]
				probe(name, "after a task.wait(0.5), it moved, and os.clock() moved", string.format("%.2f s, %.2f s", moved, clock() - before[name][2]))
			end
		end
	end

	trace("clocks")
	-- The round's clock as text.
	do
		local lefts = { 180, 179.2, 60, 59.5, 0.4, 0, -0.5, 3725, 90061 }
		for _, name in having("text") do
			local v = versions[name]
			local ok, err = pcall(function()
				local shown = {}
				for _, left in lefts do
					local fine, text = pcall(v.text, workspace:GetServerTimeNow() + left)
					table.insert(shown, if fine then `"{text}"` else `stops: {cut(tostring(text), 80)}`)
				end
				probe(name, "the clock 180, 179.2, 60, 59.5, 0.4, 0, -0.5, 3725 and 90061 s before the end", table.concat(shown, ", "))
				local text = v.text
				local base = workspace:GetServerTimeNow() + 160.4
				local times = {}
				for round = 1, ROUNDS do
					local t0 = clock()
					for i = 1, TEXTS do
						text(base + i % 100)
					end
					times[round] = clock() - t0
				end
				timed(name, "the clock as text", middle(times) / TEXTS * 1e6)
				if v.readme then
					probe(name, `its README's example, TimeSpan.fromSeconds(65.5).toString("%\{m}m %\{s}s"), "1m 5s" there`, `"{v.readme()}"`)
				end
			end)
			if not ok then
				print(`clocks | {name} | the text failed: {cut(tostring(err), 300)}`)
			end
		end
	end

	trace("text")
	-- Cooldowns: presses at 0 s, 0.5 s and 1.2 s of a 1 s cooldown, then the cost of a press.
	do
		local list = having("cooldown")
		local answers = {}
		at_once(list, 3, function(name, v)
			local ran = 0
			local press = v.cooldown(1, function()
				ran += 1
			end)
			press()
			local first = ran
			task.wait(0.5)
			press()
			local second = ran
			task.wait(0.7)
			local idle = ran
			press()
			local third = ran
			task.wait(0.2)
			answers[name] = `{if first == 1 then "ran" else `{first} ran`}; at 0.5 s {if second == first then "held" else `{second - first} ran`}; by 1.2 s with no press {idle - second} ran; at 1.2 s {if third > idle then "ran" else "held"}`
		end)
		for _, name in list do
			if answers[name] then
				probe(name, "a 1 s cooldown pressed at 0 s, 0.5 s and 1.2 s: at 0 s", answers[name])
			end
		end
		for _, name in list do
			local ok, err = pcall(function()
				local times = {}
				for round = 1, ROUNDS do
					local press = versions[name].cooldown(1000, noop)
					local t0 = clock()
					for _ = 1, PRESSES do
						press()
					end
					times[round] = clock() - t0
				end
				timed(name, "a press of a cooldown", middle(times) / PRESSES * 1e6)
			end)
			if not ok then
				print(`clocks | {name} | the cooldown failed: {cut(tostring(err), 300)}`)
			end
			task.wait()
		end
	end

	trace("cooldowns")
	-- The questions, every version at once, one question at a time.
	do
		local list = having("every")
		local answers = {}
		local function answer(name, what, text)
			answers[name] = answers[name] or {}
			table.insert(answers[name], { what, text })
		end
		-- A repeat whose callback stops each time.
		log = {}
		local calls = {}
		at_once(list, 2, function(name, v)
			calls[name] = 0
			local h = v.every(0.1, function()
				calls[name] += 1
				error(`clock stop in {name}`)
			end)
			task.wait(0.55)
			pcall(cancel_every(v), h)
		end)
		task.wait(0.1)
		for _, name in list do
			local said, count = nil, 0
			for _, line in log :: { { string } } do
				if string.find(line[1], `clock stop in {name}`, 1, true) then
					count += 1
					said = said or `{line[2]}: {line[1]}`
				end
			end
			answer(name, "every 0.1 s, a callback that stops each time: it ran, in 0.55 s", calls[name])
			answer(name, "every 0.1 s, a callback that stops each time: the output", if said then `{count} line(s) name it; the first, {cut(said, 150)}` else "nothing")
		end
		log = nil
		-- A repeat cancelled inside its own callback.
		at_once(list, 2, function(name, v)
			local ran, said = 0, "nothing"
			local h
			h = v.every(0.1, function()
				ran += 1
				if ran == 1 then
					local ok, err = pcall(cancel_every(v), h)
					if not ok then
						said = `stops: {cut(tostring(err), 120)}`
					end
				end
			end)
			task.wait(0.45)
			pcall(cancel_every(v), h)
			answer(name, "every 0.1 s, cancelled in its first callback: it ran, in 0.45 s", ran)
			answer(name, "every 0.1 s, cancelled in its first callback: the cancel", said)
		end)
		-- A callback that waits longer than the repeat.
		at_once(list, 2, function(name, v)
			local starts, now, most = 0, 0, 0
			local h = v.every(0.1, function()
				starts += 1
				now += 1
				most = math.max(most, now)
				task.wait(0.3)
				now -= 1
			end)
			task.wait(1.05)
			pcall(cancel_every(v), h)
			answer(name, "every 0.1 s, a callback that waits 0.3 s: in 1.05 s", `{starts} started, at most {most} at once`)
		end)
		-- Cancel twice; cancel after it ran.
		at_once(having("every"), 1, function(name, v)
			local h = v.every(10, noop)
			local ok, err = pcall(cancel_every(v), h)
			if ok then
				ok, err = pcall(cancel_every(v), h)
			else
				err = `the first cancel {err}`
			end
			answer(name, "a repeat cancelled twice", if ok then "nothing" else `stops: {cut(tostring(err), 120)}`)
		end)
		local once = having("after")
		at_once(once, 1, function(name, v)
			local h = v.after(10, noop)
			local ok, err = pcall(cancel_after(v), h)
			if ok then
				ok, err = pcall(cancel_after(v), h)
			else
				err = `the first cancel {err}`
			end
			answer(name, "once, cancelled twice", if ok then "nothing" else `stops: {cut(tostring(err), 120)}`)
		end)
		at_once(once, 1, function(name, v)
			local ran = false
			local h = v.after(0.05, function()
				ran = true
			end)
			task.wait(0.3)
			local ok, err = pcall(cancel_after(v), h)
			answer(name, "once, cancelled after it ran", if not ran then "it never ran" elseif ok then "nothing" else `stops: {cut(tostring(err), 120)}`)
		end)
		-- Once with 0 seconds.
		at_once(once, 1, function(name, v)
			local frames, at = 0, nil
			local c = RunService.Heartbeat:Connect(function()
				frames += 1
			end)
			local ok, err = pcall(v.after, 0, function()
				at = frames
			end)
			local now = at
			task.wait(0.3)
			c:Disconnect()
			answer(name, "once with 0 seconds ran", if not ok then `stops: {cut(tostring(err), 120)}` elseif now ~= nil then "before the call returned" elseif at == nil then "never, in 0.3 s" else `after {at} Heartbeat(s)`)
		end)
		for _, name in running do
			for _, a in answers[name] or {} do
				probe(name, a[1], a[2])
			end
		end
	end

	trace("questions")
	-- Once: 200 timers of 0.05 s to 1 s, and 200 more cancelled at once.
	do
		local list = having("after")
		local late, fired, wrong = {}, {}, {}
		at_once(list, 3, function(name, v)
			late[name], fired[name], wrong[name] = {}, 0, 0
			for i = 1, 200 do
				local seconds = 0.05 + (i - 1) * 0.95 / 199
				local due = clock() + seconds
				v.after(seconds, function()
					fired[name] += 1
					table.insert(late[name], clock() - due)
				end)
			end
			local cancel = cancel_after(v)
			for i = 1, 200 do
				cancel(v.after(0.05 + (i - 1) * 0.95 / 199, function()
					wrong[name] += 1
				end))
			end
			task.wait(1.4)
		end)
		for _, name in list do
			if late[name] then
				probe(name, "once, 200 timers of 0.05 s to 1 s: ran", `{fired[name]}; of 200 cancelled, {wrong[name]} ran`)
				if #late[name] > 0 then
					local l = late[name]
					table.sort(l)
					timed(name, "once: late, the least", l[1] * 1e6)
					timed(name, "once: late, the middle", l[(#l + 1) // 2] * 1e6)
					timed(name, "once: late, the most", l[#l] * 1e6)
				end
			end
		end
	end

	trace("once")
	-- Repeat for 10 s, and a count down from 5, at the same time.
	do
		local list = having("every")
		local counting = having("count")
		local fires, shown = {}, {}
		local both = table.clone(list)
		for _, name in counting do
			if not table.find(both, name) then
				table.insert(both, name)
			end
		end
		at_once(both, 13, function(name, v)
			local threads = {}
			if v.every then
				table.insert(threads, task.spawn(function()
					fires[name] = {}
					local start = clock()
					local h = v.every(0.25, function()
						table.insert(fires[name], clock() - start)
					end)
					task.wait(10.6)
					cancel_every(v)(h)
				end))
			end
			if v.count then
				table.insert(threads, task.spawn(function()
					shown[name] = {}
					local start = clock()
					local h = v.count(5, function(left)
						table.insert(shown[name], { left, clock() - start })
					end)
					task.wait(5.6)
					pcall(cancel_every(v), h)
				end))
			end
			task.wait(10.8)
		end)
		for _, name in list do
			local f = fires[name]
			if f then
				local within = 0
				for _, t in f do
					if t <= 10.1 then
						within += 1
					end
				end
				probe(name, "every 0.25 s: ran, in the first 10.1 s (40 due)", within)
				if f[1] then
					timed(name, "repeat: the 1st, late", (f[1] - 0.25) * 1e6)
				end
				if f[40] then
					timed(name, "repeat: the 40th, late (the drift)", (f[40] - 10) * 1e6)
				end
			end
		end
		for _, name in counting do
			local s = shown[name]
			if s then
				local values, latest, earliest = {}, -math.huge, math.huge
				for _, pair in s do
					table.insert(values, tostring(pair[1]))
					latest = math.max(latest, pair[2] - (5 - pair[1]))
					earliest = math.min(earliest, pair[2] - (5 - pair[1]))
				end
				probe(name, "a count down from 5: shown", table.concat(values, " "))
				if #s > 0 then
					timed(name, "count down: a second shown late, the least", earliest * 1e6)
					timed(name, "count down: a second shown late, the most", latest * 1e6)
				end
			end
		end
	end

	trace("repeat and count down")
	-- A stall: every 0.25 s while the server stops for 1 s.
	do
		local list = having("every")
		local fires, handles = {}, {}
		local start = clock()
		for _, name in list do
			fires[name] = {}
			local ok, h = pcall(versions[name].every, 0.25, function()
				table.insert(fires[name], clock())
			end)
			handles[name] = if ok then h else nil
		end
		task.wait(0.6 - (clock() - start))
		local stalled = clock()
		while clock() - stalled < 1 do
		end
		local ended = clock()
		task.wait(2.4 - (clock() - start))
		for _, name in list do
			if handles[name] then
				pcall(cancel_every(versions[name]), handles[name])
				local burst, total = 0, 0
				for _, t in fires[name] do
					if t >= ended and t <= ended + 0.04 then
						burst += 1
					end
					if t - start <= 2.4 then
						total += 1
					end
				end
				probe(name, "every 0.25 s, the server stopped 1 s at 0.6 s: ran in the 40 ms after; in 2.4 s", `{burst}; {total}`)
			end
		end
	end

	trace("stall")
	-- What waiting timers cost a frame: 2,000 of them, waiting 30 s, between two Heartbeat handlers.
	local function frame_cost(make, cancel)
		local first, samples = nil, {}
		local outer = RunService.Heartbeat:Connect(function()
			if fifo then
				first = clock()
			elseif first then
				table.insert(samples, clock() - first)
				first = nil
			end
		end)
		local handles = {}
		if make then
			for i = 1, WAITING do
				handles[i] = make(30, noop)
			end
		end
		local inner = RunService.Heartbeat:Connect(function()
			if not fifo then
				first = clock()
			elseif first then
				table.insert(samples, clock() - first)
				first = nil
			end
		end)
		while #samples < 16 do
			task.wait()
		end
		outer:Disconnect()
		inner:Disconnect()
		if cancel then
			for _, h in handles do
				pcall(cancel, h)
			end
		end
		table.remove(samples, 1)
		return middle(samples)
	end
	do
		local bare = frame_cost(nil, nil)
		probe("all", "a frame's two handlers with no timers between", string.format("%.2f us", bare * 1e6))
		for _, name in running do
			local v = versions[name]
			if not v then
				continue
			end
			local ok, err = pcall(function()
				if v.after then
					timed(name, "a frame, 2,000 once-timers waiting", (frame_cost(v.after, cancel_after(v)) - bare) * 1e6)
				end
				if v.every then
					timed(name, "a frame, 2,000 repeats waiting", (frame_cost(v.every, cancel_every(v)) - bare) * 1e6)
				end
			end)
			if not ok then
				print(`clocks | {name} | the frame cost failed: {cut(tostring(err), 300)}`)
			end
			task.wait()
		end
	end

	trace("frame cost")
	-- The cost: a timer started and cancelled, 5,000 at a time, ROUNDS rounds, the versions in turn.
	do
		local times = {}
		local handles = table.create(STARTS)
		for _ = 1, ROUNDS do
			for _, name in running do
				local v = versions[name]
				if not v then
					continue
				end
				times[name] = times[name] or { after = {}, every = {} }
				local ok, err = pcall(function()
					for _, kind in { "after", "every" } do
						local make = v[kind]
						if not make then
							continue
						end
						local cancel = if kind == "after" then cancel_after(v) else cancel_every(v)
						local t0 = clock()
						for i = 1, STARTS do
							handles[i] = make(1000, noop)
						end
						for i = 1, STARTS do
							cancel(handles[i])
						end
						table.insert(times[name][kind], clock() - t0)
						task.wait()
					end
				end)
				if not ok then
					print(`clocks | {name} | the cost failed: {cut(tostring(err), 300)}`)
				end
			end
		end
		for _, name in running do
			local t = times[name]
			if t and #t.after > 0 then
				timed(name, "once: start and cancel", middle(t.after) / STARTS * 1e6)
			end
			if t and #t.every > 0 then
				timed(name, "a repeat: start and cancel", middle(t.every) / STARTS * 1e6)
			end
		end
	end
	trace("cost")
	end, debug.traceback)
	if not ok then
		print(`clocks | all | stopped: {cut(tostring(err), 600)}`)
	end
	finished = true
end)
while not finished and clock() - began < 100 do
	task.wait(0.25)
end
if not finished then
	print(`clocks | all | stopped at 100 s, {section}`)
end
