--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from synced.av at -O1. Edit the Anvil file, not this one.
local anvil_thread, anvil_ring, anvil_stamp, anvil_said

do
	local map, files, shift = "1 0 549 18 551 19 553 20 556 22 557 23 561 26 562 27 563 28 565 29 567 30 569 31 573 26 581 34 582 35 583 36 584 37 589 34 597 42 598 43 600 44 604 42 612 47 613 48 615 49 619 47 626 0", {"synced.av", 0}, debug.info(1, "l") - 8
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
		local first = table.create(3, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(3, false)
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

				local rows, row, now = {}, anvil_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 3))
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

local function anvil_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not anvil_same(v, b[k]) then
			return false
		end
	end

	for k in b do
		if a[k] == nil then
			return false
		end
	end

	return true
end

local anvil_syncs = {}
local anvil_sync_due = {}
local anvil_sync_going = false

local function anvil_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = anvil_sync_copy(x)
	end

	return out
end

local function anvil_sync_send()
	anvil_sync_going = false

	for s in anvil_sync_due do
		local v = s.get()

		if not anvil_same(v, s.sent) then
			s.sent = anvil_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(anvil_sync_due)
end

local function anvil_synced(i: number)
	local s = anvil_syncs[i]

	if s == nil then
		return
	end

	anvil_sync_due[s] = true

	if not anvil_sync_going then
		anvil_sync_going = true
		task.defer(anvil_sync_send)
	end
end

local function anvil_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = anvil_sync_copy(get()) }
	local first = anvil_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not anvil_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
end

local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Done = table.freeze({"Done"})
local anvil_remotes = Instance.new("Folder")
anvil_remotes.Name = "AnvilRemotes"
local remote_start = Instance.new("RemoteEvent")
remote_start.Name = "start"
remote_start.Parent = anvil_remotes
local remote_go = Instance.new("RemoteEvent")
remote_go.Name = "go"
remote_go.Parent = anvil_remotes
local remote_again = Instance.new("RemoteEvent")
remote_again.Name = "again"
remote_again.Parent = anvil_remotes
local remote_finish = Instance.new("RemoteEvent")
remote_finish.Name = "finish"
remote_finish.Parent = anvil_remotes
local remote_synced_race = Instance.new("RemoteEvent")
remote_synced_race.Name = "synced_race"
remote_synced_race.Parent = anvil_remotes
local remote_synced_rows = Instance.new("RemoteEvent")
remote_synced_rows.Name = "synced_rows"
remote_synced_rows.Parent = anvil_remotes
local remote_synced_wind = Instance.new("RemoteEvent")
remote_synced_wind.Name = "synced_wind"
remote_synced_wind.Parent = anvil_remotes
anvil_remotes.Parent = game:GetService("ReplicatedStorage")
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

	function anvil_pack.synced_race(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, if c1 == "Waiting" then 0 elseif c1 == "Racing" then 1 else 2)
		at += 1

		if c1 == "Racing" then
			at = int(at, a1.stage[2])
		end

		at = int(at, a1.left)

		if at + 1 > room then
			grow(at + 1)
		end

		if a1.leader == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.leader)
		end

		return taken(at)
	end

	@native function anvil_pack.synced_rows(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.laps)
		end

		return taken(at)
	end
end

local race: {any} = {stage = Stage_Waiting, left = 30, leader = nil}
anvil_syncs[1] = anvil_sync(function() return race end, function(v) remote_synced_race:FireAllClients(anvil_pack.synced_race(v)) end, function(p, v) remote_synced_race:FireClient(p, anvil_pack.synced_race(v)) end)
local rows: {any} = {}
anvil_syncs[2] = anvil_sync(function() return rows end, function(v) remote_synced_rows:FireAllClients(anvil_pack.synced_rows(v)) end, function(p, v) remote_synced_rows:FireClient(p, anvil_pack.synced_rows(v)) end)
local wind: number = 4.5
anvil_syncs[3] = anvil_sync(function() return wind end, function(v) remote_synced_wind:FireAllClients(v) end, function(p, v) remote_synced_wind:FireClient(p, v) end)

@native local function lap(row: {any})
	row.laps += 1
	anvil_synced(2)
end

local function start(player)
	race.stage = {"Racing", 1}
	race.left = 29
	anvil_synced(1)
	race.leader = player.Name
	anvil_synced(1)
	table.insert(rows, {name = player.Name, laps = 0})
	anvil_synced(2)
	wind = 6.5
	anvil_synced(3)
end

remote_start.OnServerEvent:Connect(anvil_thread("remote `start`", function(player)
	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 1
	start(player)
end, true, nil, 1))

anvil_said[1] = {"start", false}

@native local function go(player)
	for _, row: {any} in rows do
		if row.name == player.Name then
			lap(row)
		end
	end
end

remote_go.OnServerEvent:Connect(anvil_thread("remote `go`", function(player)
	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 2
	go(player)
end, true, nil, 2))

anvil_said[2] = {"go", false}

local function again(player)
	race.left = race.left
	anvil_synced(1)
	wind = 6.5
	anvil_synced(3)
end

remote_again.OnServerEvent:Connect(anvil_thread("remote `again`", function(player)
	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 3
	again(player)
end, true, nil, 3))

anvil_said[3] = {"again", false}

local function finish(player)
	race = {stage = Stage_Done, left = 0, leader = race.leader}
	anvil_synced(1)
	table.clear(rows)
	anvil_synced(2)
end

remote_finish.OnServerEvent:Connect(anvil_thread("remote `finish`", function(player)
	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 4
	finish(player)
end, true, nil, 4))

anvil_said[4] = {"finish", false}
return nil
