--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local ServerStorage = game:GetService("ServerStorage")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 622 12 639 13 640 14 641 16 643 18 697 20 698 21 702 19 705 25 768 26 769 27 773 25 775 0", {"main.rivet", 0}, debug.info(1, "l") - 9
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

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(5, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(5, false)
			row = row[1]
		end

		row[1] = first
		rivet_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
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
		local remote = rivet_said[n]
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 5))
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

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_kids_why(x: Instance, kind: any, path: string): string?
	local function a(class: string): string
		local an = string.find(class, "^[AEIO]") ~= nil or string.find(class, "^Un[^i]") ~= nil
		return if an then `an {class}` else `a {class}`
	end

	local class = if type(kind) == "string" then kind else kind[1]

	if not x:IsA(class) then
		return `\`{path}\` is {a(x.ClassName)}, not {a(class)} ({x:GetFullName()})`
	end

	if type(kind) == "string" then
		return nil
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `\`{path}.{kind[i]}\` is missing from {x:GetFullName()}`
		end

		local why = rivet_kids_why(c, kind[i + 1], `{path}.{kind[i]}`)

		if why ~= nil then
			return why
		end
	end

	return nil
end

local function rivet_as_kids_sure(x: Instance?, kids: { any }, what: string, name: string, class: boolean?, ...): Instance
	local found = rivet_as_kids(x, kids, class)

	if found ~= nil then
		return found
	end

	local why = if x == nil then nil else rivet_kids_why(x, kids, name)

	if why == nil then
		error(`\`{what}\` is nil`, 2)
	end

	error(`\`{what}\` is nil: {why}`, 2)
end

local rivet_kids_Arena__Floor = {"Part", "Start", "Attachment"}
local rivet_kids_Arena = {"Model", "Floor", rivet_kids_Arena__Floor, "Goal", "Part", "Title", "StringValue"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_struck = Instance.new("RemoteEvent")
remote_struck.Name = "struck"
remote_struck.Parent = rivet_remotes
local remote_shot = Instance.new("RemoteEvent")
remote_shot.Name = "shot"
remote_shot.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return function(player)
		local now = os.clock()
		local bucket = buckets[player]

		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end

		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now

		if calls < 1 then
			bucket[1] = calls
			return false
		end

		bucket[1] = calls - 1
		return true
	end
end

local remote_struck_limit = rivet_limit(10)
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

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

	rivet_readuint, rivet_readint = readuint, readint

	@native function rivet_unpack.struck(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if type(x) ~= "table" then
			return false
		end

		local len, at = buffer.len(b), 0
		local xn = 0

		if at + 12 > len then
			return false
		end

		local a1 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))

		if (a1.X + a1.Y + a1.Z) * 0 ~= 0 then
			return false
		end

		at += 12
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 5 then
			return false
		end

		local a2 = table.create(n1)

		for i2 = 1, n1 do
			xn += 1
			local v3 = x[xn]

			if not (typeof(v3) == "Instance" and v3:IsA("BasePart")) then
				return false
			end

			a2[i2] = v3
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end

	@native function rivet_unpack.shot(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if type(x) ~= "table" then
			return false
		end

		local len, at = buffer.len(b), 0
		local xn = 0

		if at + 12 > len then
			return false
		end

		local a1 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))

		if (a1.X + a1.Y + a1.Z) * 0 ~= 0 then
			return false
		end

		at += 12
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 200 then
			return false
		end

		local a2 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				xn += 1
				local v4 = x[xn]

				if not (typeof(v4) == "Instance" and v4:IsA("BasePart")) then
					return false
				end

				xn += 1
				local v5 = x[xn]

				if not (typeof(v5) == "Instance" and v5:IsA("Part")) then
					return false
				end

				v3 = {target = v4, at = v5}
			end

			a2[i2] = v3
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end
end

local _1
local it_
local it = ServerStorage:FindFirstChild("Maps")

if it ~= nil then
	it_ = it:FindFirstChild("Arena")
else
	it_ = nil
end

if it_ ~= nil then
	_1 = it_:Clone()
else
	_1 = nil
end

local arena = rivet_as_kids_sure(_1, rivet_kids_Arena, "ServerStorage.FindFirstChild(\"Maps\")?.FindFirstChild(\"Arena\")?.Clone() as? Arena", "Arena")
arena.Parent = workspace
arena:PivotTo(CFrame.new(0, 10, 0))
local hit: number = 0

local function struck(player, rivet_b, rivet_x)
	if not remote_struck_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if type(rivet_x) ~= "table" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_xn = 0

	if rivet_at + 12 > rivet_len then
		return
	end

	local from = vector.create(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))

	if (from.X + from.Y + from.Z) * 0 ~= 0 then
		return
	end

	rivet_at += 12
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 5 then
		return
	end

	local parts = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		rivet_xn += 1
		local rivet_v3 = rivet_x[rivet_xn]

		if not (typeof(rivet_v3) == "Instance" and rivet_v3:IsA("BasePart")) then
			return
		end

		parts[rivet_i2] = rivet_v3
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5] = rivet_r[1], player, rivet_stamp + 1, rivet_b, rivet_x

	if vector.magnitude(from) < 100 then
		hit += #parts
	end
end

remote_struck.OnServerEvent:Connect(rivet_thread("remote `struck`", struck, true, nil, 1))
rivet_said[1] = {"struck", rivet_unpack.struck, "v", "v"}

local function shot(player, rivet_b, rivet_x)
	if type(rivet_b) ~= "buffer" then
		return
	end

	if type(rivet_x) ~= "table" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_xn = 0

	if rivet_at + 12 > rivet_len then
		return
	end

	local from = vector.create(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))

	if (from.X + from.Y + from.Z) * 0 ~= 0 then
		return
	end

	rivet_at += 12
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 200 then
		return
	end

	local shots = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		local rivet_v3

		do
			rivet_xn += 1
			local rivet_v4 = rivet_x[rivet_xn]

			if not (typeof(rivet_v4) == "Instance" and rivet_v4:IsA("BasePart")) then
				return
			end

			rivet_xn += 1
			local rivet_v5 = rivet_x[rivet_xn]

			if not (typeof(rivet_v5) == "Instance" and rivet_v5:IsA("Part")) then
				return
			end

			rivet_v3 = {target = rivet_v4, at = rivet_v5}
		end

		shots[rivet_i2] = rivet_v3
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5] = rivet_r[1], player, rivet_stamp + 2, rivet_b, rivet_x

	if vector.magnitude(from) < 100 then
		hit += #shots
	end
end

remote_shot.OnServerEvent:Connect(rivet_thread("remote `shot`", shot, true, nil, 2))
rivet_said[2] = {"shot", rivet_unpack.shot, "v", "v"}
return nil
