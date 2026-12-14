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
	local map, files, shift = "1 0 186 1 187 3 188 4 189 3 190 7 191 8 194 9 195 10 196 11 198 13 199 14 202 17 203 18 206 19 207 20 208 21 210 23 213 25 214 26 215 27 217 29 218 30 221 32 222 33 223 34 225 36 226 37 227 38 228 39 229 40 232 42 234 45 235 47 236 48 239 49 240 50 241 51 243 53 244 54 246 56 247 57 250 60 251 61 252 62 254 64 255 65 257 67 258 68 261 71 262 72 265 73 266 74 267 75 269 77 270 78 272 80 275 82 276 83 278 86 279 87 280 88 284 0", {"defer-threads.rivet", 0}, debug.info(1, "l") - 31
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
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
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
