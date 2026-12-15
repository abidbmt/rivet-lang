--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from defer-threads.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_pending = setmetatable({}, { __mode = "k" })

local function rivet_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = rivet_pending[co]

	if list == nil then
		rivet_pending[co] = { f }
	else
		table.insert(list, f)
	end

	return f
end

local function rivet_done(f: () -> ())
	local list = rivet_pending[coroutine.running()]

	while true do
		local g = table.remove(list)
		g()

		if g == f then
			return
		end
	end
end

local rivet_thread, rivet_unwind

do
	local map, files, shift = "1 0 344 1 346 3 347 4 348 3 350 7 351 8 355 10 356 11 357 12 360 15 361 16 365 19 366 20 370 22 371 23 372 24 375 27 379 30 380 31 381 32 384 35 385 36 389 39 390 40 391 41 394 44 395 45 396 46 397 47 398 48 402 51 405 54 407 56 408 57 412 59 413 60 414 61 417 64 418 65 421 68 422 69 426 72 427 73 428 74 431 77 432 78 435 81 436 82 440 85 441 86 445 88 446 89 447 90 450 93 451 94 454 97 458 100 459 101 462 104 463 105 464 106 469 0", {"defer-threads.rivet", 0}, debug.info(1, "l") - 40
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

	-- What a thread left to clean up when it stopped or `until` ended it:
	-- each `defer` it reached, last first. Their stops, as text, or nil.
	function rivet_unwind(thread: thread): string?
		local list = rivet_pending[thread]

		if list == nil then
			return nil
		end

		rivet_pending[thread] = nil
		local failed

		for i = #list, 1, -1 do
			local ok, message = xpcall(list[i], trace)

			if not ok then
				failed = if failed then `{failed}\n{message}` else message
			end
		end

		return failed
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
				local failed = rivet_unwind(coroutine.running())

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

local rivet_started = 0

local function rivet_end(thread: thread)
	local status = coroutine.status(thread)

	if status == "suspended" then
		task.cancel(thread)
		local failed = rivet_unwind(thread)

		if failed then
			task.spawn(error, `{failed}\n  in a \`defer\`, run as \`until\` ended its thread`, 0)
		end
	elseif status ~= "dead" then
		task.defer(rivet_end, thread)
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

			local ending = {}

			for thread, n in bag.threads do
				table.insert(ending, { n, thread })
			end

			table.sort(ending, function(a, b)
				return a[1] > b[1]
			end)

			for _, t in ending do
				rivet_end(t[2])
			end
		end)
	end

	if type(item) == "thread" then
		rivet_started += 1
		bag.threads[item] = rivet_started
	else
		table.insert(bag.connections, item)
	end

	return item
end

local scores: {any} = {3, 5}

local function score_of(place: number)
	return scores[place] or rivet_past_end(scores, place)
end

local function guard(arena, name: string)
	local bubble = Instance.new("Part")
	bubble.Name = name
	bubble.Parent = workspace

	local _1 = rivet_defer(function()
		bubble:Destroy()
		rivet_logs:Output("{name}'s bubble is gone", { name = name })
	end)

	task.wait(5)
	rivet_logs:Output("{name} kept the bubble the whole time", { name = name })
	rivet_done(_1)
end

local function play()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at defer-threads.rivet:22", function()
		local _2 = rivet_defer(function()
			print("the clock stops")
		end)

		guard(arena, "Ava")
		rivet_done(_2)
	end)), arena))

	rivet_until(task.delay(1, rivet_thread("`after` at defer-threads.rivet:30", function()
		local _3 = rivet_defer(function()
			print("the timer cleans up")
		end)

		print("a second in")
		task.wait(10)
		rivet_done(_3)
	end)), arena)

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at defer-threads.rivet:39", function()
		local _4 = rivet_defer(function()
			print("the gate shuts")
		end)

		task.wait(1.5)
		arena:Destroy()
		print("the gate still runs until it waits")
		task.wait(1)
		print("never: the arena is gone")
		rivet_done(_4)
	end)), arena))

	print("the match is on")
end

play()

task.spawn(rivet_thread("`spawn` at defer-threads.rivet:56", function()
	local flag = Instance.new("Part")
	flag.Name = "Flag"
	flag.Parent = workspace

	local _5 = rivet_defer(function()
		flag:Destroy()
		print("the flag is gone")
	end)

	local _6 = rivet_defer(function()
		print("cleaning up, last first")
	end)

	task.wait(2)
	print(score_of(3))
	rivet_done(_5)
end))

task.spawn(rivet_thread("`spawn` at defer-threads.rivet:72", function()
	local _7 = rivet_defer(function()
		print("this one runs too")
	end)

	local _8 = rivet_defer(function()
		print(score_of(4))
	end)

	task.wait(3)
	error("the round broke")
	rivet_done(_7)
end))

task.spawn(rivet_thread("`spawn` at defer-threads.rivet:85", function()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at defer-threads.rivet:88", function()
		local _9 = rivet_defer(function()
			print("the wave's cleanup runs on")
		end)

		local _10 = rivet_defer(function()
			print(score_of(5))
		end)

		task.wait(10)
		rivet_done(_9)
	end)), arena))

	task.wait(4)
	arena:Destroy()
end))

task.spawn(rivet_thread("`spawn` at defer-threads.rivet:104", function()
	task.wait(6)
	local _11 = Instance.new("Folder")
	_11.Name = "Lobby"
	guard(_11, "Bo")
end))

return nil
