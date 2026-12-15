--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from lifetime-ties.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_trace

do
	local map, files, shift = "1 0 527 6 528 7 530 9 531 10 532 11 536 15 539 18 540 19 541 20 542 24 543 25 545 27 546 28 549 31 550 32 553 35 555 37 556 38 559 41 561 44 562 45 565 48 567 50 568 51 570 53 571 54 574 57 577 60 578 61 579 62 580 63 581 64 582 66 584 68 585 69 588 72 589 73 590 74 591 75 592 76 593 77 594 80 596 82 597 83 598 84 599 85 603 89 604 90 607 93 608 94 609 0", {"lifetime-ties.rivet", 0}, debug.info(1, "l") - 12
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

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	rivet_trace = trace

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

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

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

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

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

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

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
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

local rivet_events = {}
rivet_events.__index = rivet_events

local function rivet_event(): any
	return setmetatable({ list = {}, dead = 0 }, rivet_events)
end

local function rivet_fire(event: any, ...: any)
	local list = event.list

	for i = 1, #list do
		local node = list[i]
		local f = node.f

		if f then
			local ok, message = xpcall(f, rivet_trace, ...)

			if not ok then
				task.spawn(rivet_thread(node.started, error), message, 0)
			end
		end
	end
end

local function rivet_hearing_off(node: any)
	if not node.f then
		return
	end

	node.f = false
	local event = node.event
	local list = event.list
	local dead = event.dead + 1
	local n = #list

	if dead * 2 > n then
		local live = table.create(n)
		local k = 0

		for i = 1, n do
			local x = list[i]

			if x.f then
				k += 1
				live[k] = x
			end
		end

		event.list = live
		event.dead = 0
	else
		event.dead = dead
	end
end

local function rivet_event_on(event: any, started: string, f: any, life: any?): any
	local list = event.list
	local node = { f = f, started = started, event = event, Disconnect = rivet_hearing_off }
	list[#list + 1] = node

	-- `until life`: the runtime of `Lifetime`s comes first in the module.
	if life ~= nil then
		if not life.items and not life.a then
			life.a = node
		else
			rivet_tie(node, life)
		end
	end

	return node
end

rivet_events.Connect = rivet_event_on

function rivet_events.ConnectThread(event: any, f: any): any
	return rivet_event_on(event, "", function(...)
		task.spawn(f, ...)
	end)
end

local function rivet_wait_event(event: any): ...any
	local thread = coroutine.running()
	local node

	node = rivet_event_on(event, "`await`", function(...)
		node:Disconnect()

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

local rang = rivet_event()

@native local function ended_blocks(count: number)
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	for i = 1, count do
		life:Connect(rivet_thread("`on` at lifetime-ties.rivet:10", function()
			rivet_logs:Output("{count} tied: block {i} runs", { count = count, i = i })
		end, true))
	end

	rivet_life_end(life)
end

ended_blocks(1)
ended_blocks(2)
ended_blocks(3)
local outer = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
local inner = rivet_life(outer)

inner:Connect(rivet_thread("`on` at lifetime-ties.rivet:27", function()
	print("inner over")
end, true))

outer:Connect(rivet_thread("`on` at lifetime-ties.rivet:31", function()
	print("outer: tied second, runs last")
end, true))

rivet_life_end(inner)

outer:Connect(rivet_thread("`on` at lifetime-ties.rivet:37", function()
	print("outer: tied third, runs first")
end, true))

rivet_life_end(outer)

rivet_event_on(rang, "`on` at lifetime-ties.rivet:44", function(n: number)
	rivet_logs:Output("{n}: always", { n = n })
end)

local lives: {any} = {}

for i = 1, 6 do
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_event_on(rang, "`on` at lifetime-ties.rivet:53", function(n: number)
		rivet_logs:Output("{n}: handler {i}", { n = n, i = i })
	end, life)

	table.insert(lives, life)
end

rivet_fire(rang, 1)
rivet_life_end(lives[2] or rivet_past_end(lives, 2))
rivet_life_end(lives[5] or rivet_past_end(lives, 5))
rivet_life_end(lives[1] or rivet_past_end(lives, 1))
rivet_fire(rang, 2)
local late = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

rivet_event_on(rang, "`on` at lifetime-ties.rivet:68", function(n: number)
	rivet_logs:Output("{n}: late", { n = n })
end, late)

rivet_life_end(lives[3] or rivet_past_end(lives, 3))
rivet_life_end(lives[4] or rivet_past_end(lives, 4))
rivet_fire(rang, 3)
rivet_life_end(lives[6] or rivet_past_end(lives, 6))
rivet_life_end(late)
rivet_fire(rang, 4)
local skipped = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

rivet_event_on(rang, "`on` at lifetime-ties.rivet:82", function(n: number)
	if n == 5 then
		rivet_life_end(skipped)
		print("5: ended the next one")
	end
end)

rivet_event_on(rang, "`on` at lifetime-ties.rivet:89", function(n: number)
	rivet_logs:Output("{n}: never at 5", { n = n })
end, skipped)

rivet_fire(rang, 5)
rivet_fire(rang, 6)
return nil
