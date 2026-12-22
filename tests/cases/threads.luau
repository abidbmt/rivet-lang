--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from threads.av at -O1. Edit the Anvil file, not this one.
local Players = game:GetService("Players")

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

local anvil_thread, anvil_ring, anvil_stamp, anvil_said, anvil_unwind

do
	local map, files, shift = "1 0 792 1 794 3 795 4 796 3 798 7 799 8 804 10 805 11 808 14 809 15 813 18 817 20 818 21 823 23 824 24 825 25 828 28 829 29 830 30 833 33 834 34 838 37 839 38 842 41 843 42 846 45 847 46 850 49 870 50 871 51 874 54 878 49 881 57 900 58 902 60 903 61 906 64 909 57 912 75 913 76 916 79 917 80 918 81 922 0", {"threads.av", 0}, debug.info(1, "l") - 42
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

	-- The last calls the server heard, for a stop to name. `anvil_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `anvil_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	anvil_said, anvil_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
			row = row[1]
		end

		row[1] = first
		anvil_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		anvil_stamp = os.clock() * 1000 // 1 * 4096
	end)

	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = anvil_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1

		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))

			if read[1] and read[2] then
				values, first = read, 3
			end
		end

		local out = {}

		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end

		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local failed = anvil_unwind(coroutine.running())

				if failed then
					text ..= `\nthen, cleaning up: {failed}`
				end

				local rows, row, now = {}, anvil_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end

					row = row[1]
				end

				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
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

local function anvil_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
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

local anvil_remotes = Instance.new("Folder")
anvil_remotes.Name = "AnvilRemotes"
local remote_wave = Instance.new("RemoteEvent")
remote_wave.Name = "wave"
remote_wave.Parent = anvil_remotes
local remote_crunch = Instance.new("RemoteEvent")
remote_crunch.Name = "crunch"
remote_crunch.Parent = anvil_remotes
local remote_input_Hands_clap = Instance.new("RemoteEvent")
remote_input_Hands_clap.Name = "input Hands.clap"
remote_input_Hands_clap.Parent = anvil_remotes
local remote_input_Hands_tilt = Instance.new("RemoteEvent")
remote_input_Hands_tilt.Name = "input Hands.tilt"
remote_input_Hands_tilt.Parent = anvil_remotes
anvil_remotes.Parent = game:GetService("ReplicatedStorage")
local anvil_readuint, anvil_readint
local anvil_pack, anvil_unpack = {}, {}

do
	local out, room = buffer.create(256), 256

	@native local function grow(need: number)
		while room < need do
			room *= 2
		end

		local bigger = buffer.create(room)
		buffer.copy(bigger, 0, out)
		out = bigger
	end

	local function taken(at: number): buffer
		local b = buffer.create(at)
		buffer.copy(b, 0, out, 0, at)
		return b
	end

	-- A count: 7 bits a byte, low first, the high bit on all but the last.
	@native local function uint(b: buffer, at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(b, at, n % 128 + 128)
			n //= 128
			at += 1
		end

		buffer.writeu8(b, at, n)
		return at + 1
	end

	-- The bytes a count takes.
	@native local function uintsize(n: number): number
		local size = 1

		while n >= 128 do
			n //= 128
			size += 1
		end

		return size
	end

	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	@native local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(out, at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(out, at, -n - n - 1)
		end

		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end

	@native local function str(at: number, s: string): number
		local n = #s

		if at + n + 8 > room then
			grow(at + n + 8)
		end

		at = uint(out, at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end

	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	@native local function readuint(b: buffer, at: number, len: number): (number?, number)
		local n, scale = 0, 1

		for i = at, math.min(at + 7, len - 1) do
			local c = buffer.readu8(b, i)

			if c < 128 then
				return n + c * scale, i + 1
			end

			n += (c - 128) * scale
			scale *= 128
		end

		return nil, at
	end

	@native local function readint(b: buffer, at: number, len: number): (number?, number)
		if at < len then
			local c = buffer.readu8(b, at)

			if c < 128 then
				return if c % 2 == 0 then c // 2 else -(c + 1) // 2, at + 1
			end
		end

		local z, after = readuint(b, at, len)

		if z ~= nil then
			return if z % 2 == 0 then z // 2 else -(z + 1) // 2, after
		end

		if at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
			local n = buffer.readf64(b, at + 8)

			if n // 1 == n and n * 0 == 0 then
				return n, at + 16
			end
		end

		return nil, at
	end

	anvil_readuint, anvil_readint = readuint, readint

	function anvil_unpack.wave(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function anvil_unpack.crunch(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end
end

local function anvil_heard(actions: { any })
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = anvil_ring
		anvil_ring, r[2], r[3], r[4] = r[1], player, anvil_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh()
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" then
				if v then
					noted(player, pressed)
					s.Pressed.fire(player)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Hands = anvil_heard({
	{ "clap", "Bool", "presses", remote_input_Hands_clap, nil, 3 },
	{ "tilt", "Direction1D", "changes", remote_input_Hands_tilt },
})

anvil_said[3] = {"Hands.clap.Pressed", false}
anvil_said[4] = {"Hands.tilt.StateChanged", false, "v"}
local scores: {any} = {3, 5}

local function score_of(place: number)
	return scores[place] or anvil_past_end(scores, place)
end

task.spawn(anvil_thread("`spawn` at threads.av:7", function()
	local flag = Instance.new("Part")
	flag.Name = "Flag"
	flag.Anchored = true
	flag.Parent = workspace

	local _1 = anvil_defer(function()
		flag:Destroy()
	end)

	task.wait(1)
	print(score_of(3))
	anvil_done(_1)
end))

local arena = Instance.new("Folder")
arena.Name = "Arena"
arena.Parent = workspace

task.spawn(anvil_until(coroutine.create(anvil_thread("`spawn` at threads.av:20", function()
	local bubble = Instance.new("Part")
	bubble.Name = "Bubble"
	bubble.Anchored = true
	bubble.Parent = workspace

	local _2 = anvil_defer(function()
		bubble:Destroy()
		print("the bubble is gone")
	end)

	local _3 = anvil_defer(function()
		print("the cleanup starts")
		print(score_of(5))
	end)

	task.wait(30)
	print("never: the arena goes first")
	anvil_done(_2)
end)), arena))

task.delay(1.5, anvil_thread("`after` at threads.av:37", function()
	arena:Destroy()
end, true))

task.delay(2, anvil_thread("`after` at threads.av:41", function()
	error("the timer stopped")
end, true))

Players.PlayerAdded:Connect(anvil_thread("`on` at threads.av:45", function(player)
	print(player.Name)
end, true))

local function wave(player, anvil_b)
	if type(anvil_b) ~= "buffer" then
		return
	end

	local anvil_len, anvil_at = buffer.len(anvil_b), 0
	local times
	times, anvil_at = anvil_readint(anvil_b, anvil_at, anvil_len)

	if times == nil then
		return
	end

	if anvil_at ~= anvil_len then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 1, anvil_b

	local _4 = anvil_defer(function()
		anvil_logs:Output("{player.Name} put a hand down", { ["player.Name"] = player.Name })
	end)

	anvil_logs:Output("{player.Name} waves {10 // times}", { ["player.Name"] = player.Name, ["10 // times"] = 10 // (if times == 0 then anvil_nonzero(0, "//") else times) })
	anvil_done(_4)
end

remote_wave.OnServerEvent:Connect(anvil_thread("remote `wave`", wave, true, nil, 1))
anvil_said[1] = {"wave", anvil_unpack.wave, "v"}

@native local function crunch(player, anvil_b)
	if type(anvil_b) ~= "buffer" then
		return
	end

	local anvil_len, anvil_at = buffer.len(anvil_b), 0
	local count
	count, anvil_at = anvil_readint(anvil_b, anvil_at, anvil_len)

	if count == nil then
		return
	end

	if anvil_at ~= anvil_len then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 2, anvil_b
	local sum: number = 0

	for i = 1, count do
		sum += i % 7
	end

	anvil_logs:Output("{player.Name} crunched {sum}", { ["player.Name"] = player.Name, sum = sum })
end

remote_crunch.OnServerEvent:Connect(anvil_thread("remote `crunch`", crunch, true, nil, 2))
anvil_said[2] = {"crunch", anvil_unpack.crunch, "v"}

input_Hands.clap.Pressed:Connect(anvil_thread("`on` at threads.av:75", function(player)
	anvil_logs:Output("{player.Name} claps {score_of(4)}", { ["player.Name"] = player.Name, ["score_of(4)"] = score_of(4) })
end, true, nil, 3))

input_Hands.tilt.StateChanged:Connect(anvil_thread("`on` at threads.av:79", function(player, tilt: number)
	if tilt > 0.5 then
		error(player.Name .. " tipped over")
	end
end, true, nil, 4))

return nil
