--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from lifetime-ties.av at -O1. Edit the Anvil file, not this one.
local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local anvil_thread, anvil_trace

do
	local map, files, shift = "1 0 527 6 528 7 530 9 531 10 532 11 536 15 539 18 540 19 541 20 542 24 543 25 545 27 546 28 549 31 550 32 553 35 555 37 556 38 559 41 561 44 562 45 565 48 567 50 568 51 570 53 571 54 574 57 577 60 578 61 579 62 580 63 581 64 582 66 584 68 585 69 588 72 589 73 590 74 591 75 592 76 593 77 594 80 596 82 597 83 598 84 599 85 603 89 604 90 607 93 608 94 609 0", {"lifetime-ties.av", 0}, debug.info(1, "l") - 12
	local source = debug.info(1, "s")
	local starts, lines

	-- The Anvil place, as `file:line`, of one of this module's Luau lines.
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
		return string.find(at, "^anvil[/.]") ~= nil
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

	anvil_trace = trace

	-- On Roblox, a stop's first line (its Anvil place and message) is the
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

	function anvil_thread(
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

local anvil_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		anvil_logs = service
	end
end)

if anvil_logs == nil then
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

	anvil_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local anvil_tied = 0
local anvil_lives = {}
anvil_lives.__index = anvil_lives
local anvil_weak = { __mode = "k" }

local function anvil_untie(item: any)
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

local function anvil_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		anvil_untie(item)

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
			anvil_tied += 1
			items[a] = anvil_tied
			life.a = false
		end

		if b then
			anvil_tied += 1
			items[b] = anvil_tied
			life.b = false
		end
	end

	anvil_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, anvil_weak)
			life.threads = threads
		end

		threads[item] = anvil_tied
	else
		items[item] = anvil_tied
	end

	return item
end

local function anvil_loose(life: any, item: any)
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

local function anvil_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function anvil_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == anvil_lives then
			anvil_loose(up, life)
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
				anvil_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				anvil_untie(a)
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

	table.sort(ending, anvil_last_first)

	for _, e in ending do
		anvil_untie(e[2])
	end
end

anvil_lives.Disconnect = anvil_life_end

function anvil_lives.Connect(life: any, f: () -> ()): any
	anvil_tie(f, life)

	return {
		Disconnect = function()
			anvil_loose(life, f)
		end,
	}
end

local function anvil_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == anvil_lives then
		life.up = within
		anvil_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			anvil_life_end(life)
		end)
	end

	return life
end

local anvil_events = {}
anvil_events.__index = anvil_events

local function anvil_event(): any
	return setmetatable({ list = {}, dead = 0 }, anvil_events)
end

local function anvil_fire(event: any, ...: any)
	local list = event.list

	for i = 1, #list do
		local node = list[i]
		local f = node.f

		if f then
			local ok, message = xpcall(f, anvil_trace, ...)

			if not ok then
				task.spawn(anvil_thread(node.started, error), message, 0)
			end
		end
	end
end

local function anvil_hearing_off(node: any)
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

local function anvil_event_on(event: any, started: string, f: any, life: any?): any
	local list = event.list
	local node = { f = f, started = started, event = event, Disconnect = anvil_hearing_off }
	list[#list + 1] = node

	-- `until life`: the runtime of `Lifetime`s comes first in the module.
	if life ~= nil then
		if not life.items and not life.a then
			life.a = node
		else
			anvil_tie(node, life)
		end
	end

	return node
end

anvil_events.Connect = anvil_event_on

function anvil_events.ConnectThread(event: any, f: any): any
	return anvil_event_on(event, "", function(...)
		task.spawn(f, ...)
	end)
end

local function anvil_wait_event(event: any): ...any
	local thread = coroutine.running()
	local node

	node = anvil_event_on(event, "`await`", function(...)
		node:Disconnect()

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

local rang = anvil_event()

@native local function ended_blocks(count: number)
	local life = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)

	for i = 1, count do
		life:Connect(anvil_thread("`on` at lifetime-ties.av:10", function()
			anvil_logs:Output("{count} tied: block {i} runs", { count = count, i = i })
		end, true))
	end

	anvil_life_end(life)
end

ended_blocks(1)
ended_blocks(2)
ended_blocks(3)
local outer = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)
local inner = anvil_life(outer)

inner:Connect(anvil_thread("`on` at lifetime-ties.av:27", function()
	print("inner over")
end, true))

outer:Connect(anvil_thread("`on` at lifetime-ties.av:31", function()
	print("outer: tied second, runs last")
end, true))

anvil_life_end(inner)

outer:Connect(anvil_thread("`on` at lifetime-ties.av:37", function()
	print("outer: tied third, runs first")
end, true))

anvil_life_end(outer)

anvil_event_on(rang, "`on` at lifetime-ties.av:44", function(n: number)
	anvil_logs:Output("{n}: always", { n = n })
end)

local lives: {any} = {}

for i = 1, 6 do
	local life = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)

	anvil_event_on(rang, "`on` at lifetime-ties.av:53", function(n: number)
		anvil_logs:Output("{n}: handler {i}", { n = n, i = i })
	end, life)

	table.insert(lives, life)
end

anvil_fire(rang, 1)
anvil_life_end(lives[2] or anvil_past_end(lives, 2))
anvil_life_end(lives[5] or anvil_past_end(lives, 5))
anvil_life_end(lives[1] or anvil_past_end(lives, 1))
anvil_fire(rang, 2)
local late = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)

anvil_event_on(rang, "`on` at lifetime-ties.av:68", function(n: number)
	anvil_logs:Output("{n}: late", { n = n })
end, late)

anvil_life_end(lives[3] or anvil_past_end(lives, 3))
anvil_life_end(lives[4] or anvil_past_end(lives, 4))
anvil_fire(rang, 3)
anvil_life_end(lives[6] or anvil_past_end(lives, 6))
anvil_life_end(late)
anvil_fire(rang, 4)
local skipped = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)

anvil_event_on(rang, "`on` at lifetime-ties.av:82", function(n: number)
	if n == 5 then
		anvil_life_end(skipped)
		print("5: ended the next one")
	end
end)

anvil_event_on(rang, "`on` at lifetime-ties.av:89", function(n: number)
	anvil_logs:Output("{n}: never at 5", { n = n })
end, skipped)

anvil_fire(rang, 5)
anvil_fire(rang, 6)
return nil
