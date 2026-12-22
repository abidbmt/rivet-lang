--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from defer-threads.av at -O1. Edit the Anvil file, not this one.
local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local anvil_pending = setmetatable({}, { __mode = "k" })

local function anvil_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = anvil_pending[co]

	if list == nil then
		anvil_pending[co] = { f }
	else
		table.insert(list, f)
	end

	return f
end

local function anvil_done(f: () -> ())
	local list = anvil_pending[coroutine.running()]

	while true do
		local g = table.remove(list)
		g()

		if g == f then
			return
		end
	end
end

local anvil_thread, anvil_unwind

do
	local map, files, shift = "1 0 344 1 346 3 347 4 348 3 350 7 351 8 355 10 356 11 357 12 360 15 361 16 365 19 366 20 370 22 371 23 372 24 375 27 379 30 380 31 381 32 384 35 385 36 389 39 390 40 391 41 394 44 395 45 396 46 397 47 398 48 402 51 405 54 407 56 408 57 412 59 413 60 414 61 417 64 418 65 421 68 422 69 426 72 427 73 428 74 431 77 432 78 435 81 436 82 440 85 441 86 445 88 446 89 447 90 450 93 451 94 454 97 458 100 459 101 462 104 463 105 464 106 469 0", {"defer-threads.av", 0}, debug.info(1, "l") - 40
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

	-- What a thread left to clean up when it stopped or `until` ended it:
	-- each `defer` it reached, last first. Their stops, as text, or nil.
	function anvil_unwind(thread: thread): string?
		local list = anvil_pending[thread]

		if list == nil then
			return nil
		end

		anvil_pending[thread] = nil
		local failed

		for i = #list, 1, -1 do
			local ok, message = xpcall(list[i], trace)

			if not ok then
				failed = if failed then `{failed}\n{message}` else message
			end
		end

		return failed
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
				local failed = anvil_unwind(coroutine.running())

				if failed then
					text ..= `\nthen, cleaning up: {failed}`
				end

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

local anvil_started = 0

local function anvil_end(thread: thread)
	local status = coroutine.status(thread)

	if status == "suspended" then
		task.cancel(thread)
		local failed = anvil_unwind(thread)

		if failed then
			task.spawn(error, `{failed}\n  in a \`defer\`, run as \`until\` ended its thread`, 0)
		end
	elseif status ~= "dead" then
		task.defer(anvil_end, thread)
	end
end

local anvil_owned = setmetatable({}, { __mode = "k" })

local function anvil_until<T>(item: T, owner: Instance): T
	local bag = anvil_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		anvil_owned[owner] = bag

		owner.Destroying:Connect(function()
			anvil_owned[owner] = nil

			for _, connection in bag.connections do
				connection:Disconnect()
			end

			local ending = {}

			for thread, n in bag.threads do
				table.insert(ending, { n, thread })
			end

			table.sort(ending, function(a, b)
				return a[1] > b[1]
			end)

			for _, t in ending do
				anvil_end(t[2])
			end
		end)
	end

	if type(item) == "thread" then
		anvil_started += 1
		bag.threads[item] = anvil_started
	else
		table.insert(bag.connections, item)
	end

	return item
end

local scores: {any} = {3, 5}

local function score_of(place: number)
	return scores[place] or anvil_past_end(scores, place)
end

local function guard(arena, name: string)
	local bubble = Instance.new("Part")
	bubble.Name = name
	bubble.Parent = workspace

	local _1 = anvil_defer(function()
		bubble:Destroy()
		anvil_logs:Output("{name}'s bubble is gone", { name = name })
	end)

	task.wait(5)
	anvil_logs:Output("{name} kept the bubble the whole time", { name = name })
	anvil_done(_1)
end

local function play()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace

	task.spawn(anvil_until(coroutine.create(anvil_thread("`spawn` at defer-threads.av:22", function()
		local _2 = anvil_defer(function()
			print("the clock stops")
		end)

		guard(arena, "Ava")
		anvil_done(_2)
	end)), arena))

	anvil_until(task.delay(1, anvil_thread("`after` at defer-threads.av:30", function()
		local _3 = anvil_defer(function()
			print("the timer cleans up")
		end)

		print("a second in")
		task.wait(10)
		anvil_done(_3)
	end)), arena)

	task.spawn(anvil_until(coroutine.create(anvil_thread("`spawn` at defer-threads.av:39", function()
		local _4 = anvil_defer(function()
			print("the gate shuts")
		end)

		task.wait(1.5)
		arena:Destroy()
		print("the gate still runs until it waits")
		task.wait(1)
		print("never: the arena is gone")
		anvil_done(_4)
	end)), arena))

	print("the match is on")
end

play()

task.spawn(anvil_thread("`spawn` at defer-threads.av:56", function()
	local flag = Instance.new("Part")
	flag.Name = "Flag"
	flag.Parent = workspace

	local _5 = anvil_defer(function()
		flag:Destroy()
		print("the flag is gone")
	end)

	local _6 = anvil_defer(function()
		print("cleaning up, last first")
	end)

	task.wait(2)
	print(score_of(3))
	anvil_done(_5)
end))

task.spawn(anvil_thread("`spawn` at defer-threads.av:72", function()
	local _7 = anvil_defer(function()
		print("this one runs too")
	end)

	local _8 = anvil_defer(function()
		print(score_of(4))
	end)

	task.wait(3)
	error("the round broke")
	anvil_done(_7)
end))

task.spawn(anvil_thread("`spawn` at defer-threads.av:85", function()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace

	task.spawn(anvil_until(coroutine.create(anvil_thread("`spawn` at defer-threads.av:88", function()
		local _9 = anvil_defer(function()
			print("the wave's cleanup runs on")
		end)

		local _10 = anvil_defer(function()
			print(score_of(5))
		end)

		task.wait(10)
		anvil_done(_9)
	end)), arena))

	task.wait(4)
	arena:Destroy()
end))

task.spawn(anvil_thread("`spawn` at defer-threads.av:104", function()
	task.wait(6)
	local _11 = Instance.new("Folder")
	_11.Name = "Lobby"
	guard(_11, "Bo")
end))

return nil
