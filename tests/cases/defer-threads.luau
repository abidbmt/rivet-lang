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
local rivet_thread, rivet_heard, rivet_unwind
do
	local map, files, shift = "1 0 248 1 249 3 250 4 251 3 252 7 253 8 256 9 257 10 258 11 260 13 261 14 264 17 265 18 268 19 269 20 270 21 272 23 275 25 276 26 277 27 279 29 280 30 283 32 284 33 285 34 287 36 288 37 289 38 290 39 291 40 294 42 296 45 297 47 298 48 301 49 302 50 303 51 305 53 306 54 308 56 309 57 312 60 313 61 314 62 316 64 317 65 319 67 320 68 323 71 324 72 327 73 328 74 329 75 331 77 332 78 334 80 337 82 338 83 340 86 341 87 342 88 346 0", {"defer-threads.rivet", 0}, debug.info(1, "l") - 31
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
	-- The last remote calls the server heard, for a stop to name: who sent
	-- what, in order. `how` says how to write each value: an Instance by its
	-- place, an enum's case, a string in quotes.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })
	function rivet_heard(player: Player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end
	local function said(v: any, how: string): string
		if v == nil then
			return "nil"
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "e" then
			return `.{v}`
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end
		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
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
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?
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
				local this = hearing[coroutine.running()]
				if this ~= nil and string.sub(started, 1, 6) == "remote" then
					text ..= `, sent by {call_text(this)}`
				end
				local failed = rivet_unwind(coroutine.running())
				if failed then
					text ..= `\nthen, cleaning up: {failed}`
				end
				if at > 0 then
					text ..= "\n  the last calls the server heard, oldest first:"
					local now = os.clock()
					for k = 1, 12 do
						local call = heard[(at + k - 1) % 12 + 1]
						if call ~= nil then
							text ..= `\n    {call_text(call)}, {string.format("%.1f", now - call[1])} s before`
						end
					end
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
		print(`{name}'s bubble is gone`)
	end)
	task.wait(5)
	print(`{name} kept the bubble the whole time`)
	rivet_done(_1)
end
local function play()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at defer-threads.rivet:19", function()
		local _2 = rivet_defer(function()
			print("the clock stops")
		end)
		guard(arena, "Ava")
		rivet_done(_2)
	end)), arena))
	rivet_until(task.delay(1, rivet_thread("`after` at defer-threads.rivet:25", function()
		local _3 = rivet_defer(function()
			print("the timer cleans up")
		end)
		print("a second in")
		task.wait(10)
		rivet_done(_3)
	end)), arena)
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at defer-threads.rivet:32", function()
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
task.spawn(rivet_thread("`spawn` at defer-threads.rivet:47", function()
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
task.spawn(rivet_thread("`spawn` at defer-threads.rivet:60", function()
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
task.spawn(rivet_thread("`spawn` at defer-threads.rivet:71", function()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at defer-threads.rivet:73", function()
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
task.spawn(rivet_thread("`spawn` at defer-threads.rivet:86", function()
	task.wait(6)
	local _11 = Instance.new("Folder")
	_11.Name = "Lobby"
	guard(_11, "Bo")
end))
return nil
