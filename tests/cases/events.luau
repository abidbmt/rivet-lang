--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from events.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread

do
	local map, files, shift = "1 0 373 5 375 7 376 8 377 9 380 12 381 13 384 16 385 17 386 18 387 19 391 23 393 25 394 26 396 28 397 29 401 33 402 34 403 35 406 38 407 39 408 40 409 41 411 43 412 44 413 45 414 46 415 47 418 50 419 51 420 52 422 57 423 58 424 59 427 62 430 65 431 66 434 69 435 70 436 71 437 81 439 83 440 84 443 87 444 88 445 89 446 90 449 93 450 0", {"events.rivet", 0}, debug.info(1, "l") - 8
	local source = debug.info(1, "s")
	local starts, lines

	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}

			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end

		local low, high, found = 1, #starts, 0

		while low <= high do
			local mid = (low + high) // 2

			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end

		local line = lines[found]

		if line == nil or line == 0 then
			return nil
		end

		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end

		return nil
	end

	local function trace(message: any): string
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			return if at then `{at}: ` else nil
		end)

		local out = { text }
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at then
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		return table.concat(out, "\n")
	end

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			local ok, message = xpcall(f, trace, ...)

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local rivet_owned = setmetatable({}, { __mode = "k" })

local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag

		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil

			for _, connection in bag.connections do
				connection:Disconnect()
			end

			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end

	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end

	return item
end

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	if not life.live then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	rivet_tied += 1

	if type(item) == "thread" then
		life.threads[item] = rivet_tied
	else
		life.items[item] = rivet_tied
	end

	return item
end

local function rivet_life_end(life: any)
	if not life.live then
		return
	end

	life.live = false

	if life.watch ~= nil then
		life.watch:Disconnect()
	end

	if life.within ~= nil then
		life.within.items[life] = nil
	end

	local ending = {}

	for item, n in life.items do
		table.insert(ending, { n, item })
	end

	for thread, n in life.threads do
		table.insert(ending, { n, thread })
	end

	table.sort(ending, function(a, b)
		return a[1] > b[1]
	end)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			life.items[f] = nil
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ live = true, items = {}, threads = setmetatable({}, { __mode = "k" }) }, rivet_lives)

	if getmetatable(within) == rivet_lives then
		life.within = within
		rivet_tie(life, within)
	elseif within ~= nil then
		life.watch = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

local rivet_events = {}
rivet_events.__index = rivet_events
local rivet_hearing = {}
rivet_hearing.__index = rivet_hearing

local function rivet_event(): any
	return setmetatable({ head = false, tail = false, count = 0 }, rivet_events)
end

local function rivet_fire(event: any, ...: any)
	local node, top = event.head, event.count

	while node do
		local f = node.f

		if f and node.n <= top then
			local ok, message = pcall(f, ...)

			if not ok then
				task.spawn(error, message, 0)
			end
		end

		node = node.next
	end
end

local function rivet_event_on(event: any, f: any): any
	event.count += 1
	local node = setmetatable({ f = f, n = event.count, next = false, prev = event.tail, event = event }, rivet_hearing)

	if event.tail then
		event.tail.next = node
	else
		event.head = node
	end

	event.tail = node
	return node
end

-- Ends a handler: a call going over the chain now skips it, and goes on
-- past it, since it keeps its `next`.
function rivet_hearing.Disconnect(node: any)
	if not node.f then
		return
	end

	node.f = false
	local event, prev, next = node.event, node.prev, node.next

	if prev then
		prev.next = next
	else
		event.head = next
	end

	if next then
		next.prev = prev
	else
		event.tail = prev
	end
end

rivet_events.Connect = rivet_event_on

function rivet_events.ConnectThread(event: any, f: any): any
	return rivet_event_on(event, function(...)
		task.spawn(f, ...)
	end)
end

local function rivet_wait_event(event: any): ...any
	local thread = coroutine.running()
	local node

	node = rivet_event_on(event, function(...)
		node:Disconnect()

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

local scored = rivet_event()
local rang = rivet_event()
local fell = rivet_event()
local brought = rivet_event()
local total: number = 0

scored:Connect(rivet_thread("`on` at events.rivet:7", function(name: string, points: number)
	total += points
	print(`first: {name} +{points}, {total} in all`)
end))

scored:Connect(rivet_thread("`on` at events.rivet:12", function(name: string)
	print(`second: {name}`)
end))

local function listen_once(life)
	rivet_tie(scored:Connect(rivet_thread("`on` at events.rivet:17", function(name: string)
		print(`once: {name}`)
		rivet_life_end(life)
	end)), life)
end

listen_once(rivet_life())

rang:Connect(rivet_thread("`on` at events.rivet:25", function()
	print("rang, and a handler that begins now hears the next ring")

	rivet_until(rang:Connect(rivet_thread("`on` at events.rivet:28", function()
		print("late")
	end)), workspace)
end))

rang:ConnectThread(rivet_thread("`on` at events.rivet:33", function()
	task.wait(1)
	print("a second after the ring")
end))

rivet_fire(scored, "Ana", 3)
rivet_fire(scored, "Bo", 2)
rivet_fire(rang)
print("the ring went on at once")

task.spawn(rivet_thread("`spawn` at events.rivet:43", function()
	local name: string, points: number = rivet_wait_event(scored)
	print(`waited for {name}, {points}`)
	rivet_wait_event(rang)
	print("waited for a ring")
end))

rivet_fire(scored, "Cy", 5)
rivet_fire(rang)
print(total)

fell:Connect(rivet_thread("`on` at events.rivet:57", function(height: number)
	if height > 10 then
		error(`too high: {height}`)
	end

	print(`fell {height}`)
end))

fell:Connect(rivet_thread("`on` at events.rivet:65", function(height: number)
	print(`still heard: {height}`)
end))

rivet_fire(fell, 3)
rivet_fire(fell, 12)
print("the call went on")
local hive: {any} = {nectar = 0}

brought:Connect(rivet_thread("`on` at events.rivet:83", function(amount: number)
	hive.nectar += amount
end))

local function bring()
	local before: number = hive.nectar
	rivet_fire(brought, 5)
	print(`the hive went from {before} to {hive.nectar}`)
end

bring()
return nil
