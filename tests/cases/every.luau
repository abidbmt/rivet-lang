--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from every.av at -O1. Edit the Anvil file, not this one.
local anvil_thread

do
	local map, files, shift = "1 0 432 7 433 8 434 9 437 12 438 13 439 14 441 16 442 17 443 18 444 19 449 24 450 26 454 28 455 29 456 30 458 32 459 33 465 37 466 38 467 39 468 40 474 44 475 45 476 46 477 47 478 48 479 49 480 50 481 51 484 0", {"anvil/prelude.av", 0, "every.av", 22}, debug.info(1, "l") - 8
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

local function anvil_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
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

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(anvil_tie(coroutine.create(anvil_thread("`spawn` at anvil/prelude.av:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			anvil_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local turns: number = 0
local arena = Instance.new("Folder")
arena.Name = "Arena"
arena.Parent = workspace

local _1 = anvil_thread("`every` at every.av:6", function()
	turns += 1
	anvil_logs:Output("turn {turns} at {os.clock()}", { turns = turns, ["os.clock()"] = os.clock() })

	if turns == 2 then
		error("the second turn stops")
	end
end, true)

every(0.25, _1, anvil_life(arena))

local function hold(life)
	local _2 = anvil_thread("`every` at every.av:16", function()
		anvil_logs:Output("a turn that waits, at {os.clock()}", { ["os.clock()"] = os.clock() })
		task.wait(0.25)
	end)

	every(0.1, _2, life)
end

task.spawn(anvil_thread("`spawn` at every.av:22", function()
	local life = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)
	hold(life)
	task.wait(0.5)
	anvil_life_end(life)
	task.wait(0.6)
	arena:Destroy()
	anvil_logs:Output("{turns} turns", { turns = turns })
end))

return nil
