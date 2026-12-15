--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from sends.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 882 23 1018 24 1021 26 1022 27 1026 28 1029 29 1031 30 1036 23 1039 35 1224 37 1226 39 1227 40 1231 36 1233 0", {"sends.rivet", 0}, debug.info(1, "l") - 8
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

local Fitting_Lantern = table.freeze({"Lantern"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_launch = Instance.new("RemoteEvent")
remote_launch.Name = "launch"
remote_launch.Parent = rivet_remotes
local remote_mark = Instance.new("RemoteEvent")
remote_mark.Name = "mark"
remote_mark.Parent = rivet_remotes
local remote_shown = Instance.new("RemoteEvent")
remote_shown.Name = "shown"
remote_shown.Parent = rivet_remotes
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

local remote_mark_limit = rivet_limit(2)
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

	@native function rivet_unpack.launch(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1

		do
			if at + 1 > len then
				return false
			end

			local v1
			local t2 = buffer.readu8(b, at)
			at += 1

			if t2 == 1 then
				local n4
				n4, at = readuint(b, at, len)

				if n4 == nil or n4 > 800 or at + n4 > len then
					return false
				end

				local v3 = buffer.readstring(b, at, n4)
				at += n4

				if (utf8.len(v3) or 201) > 200 then
					return false
				end

				v1 = v3
			elseif t2 ~= 0 then
				return false
			end

			if at + 1 > len then
				return false
			end

			local v5 = buffer.readu8(b, at)

			if v5 > 1 then
				return false
			end

			at += 1
			local n7
			n7, at = readuint(b, at, len)

			if n7 == nil or n7 > 200 or n7 > len - at then
				return false
			end

			local v6 = table.create(n7)

			for i8 = 1, n7 do
				if at + 1 > len then
					return false
				end

				local c10 = buffer.readu8(b, at)

				if c10 > 2 then
					return false
				end

				at += 1
				local v9

				if c10 == 0 then
					local v11
					v11, at = readint(b, at, len)

					if v11 == nil then
						return false
					end

					v9 = {"Sail", v11}
				elseif c10 == 1 then
					if at + 12 > len then
						return false
					end

					local v12 = Color3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))

					if (v12.R + v12.G + v12.B) * 0 ~= 0 then
						return false
					end

					if at + 13 > len then
						return false
					end

					local v13
					local t14 = buffer.readu8(b, at + 12)
					at += 13

					if t14 == 1 then
						local n16
						n16, at = readuint(b, at, len)

						if n16 == nil or n16 > 800 or at + n16 > len then
							return false
						end

						local v15 = buffer.readstring(b, at, n16)
						at += n16

						if (utf8.len(v15) or 201) > 200 then
							return false
						end

						v13 = v15
					elseif t14 ~= 0 then
						return false
					end

					v9 = {"Flag", v12, v13}
				else
					v9 = Fitting_Lantern
				end

				v6[i8] = v9
			end

			a1 = {name = v1, hull = v5, fittings = v6}
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	@native function rivet_unpack.mark(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if type(x) ~= "table" then
			return false
		end

		local len, at = buffer.len(b), 0
		local xn = 0
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 500 or n1 > len - at then
			return false
		end

		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				if at + 12 > len then
					return false
				end

				local v4 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))

				if (v4.X + v4.Y + v4.Z) * 0 ~= 0 then
					return false
				end

				if at + 13 > len then
					return false
				end

				local v5
				local t6 = buffer.readu8(b, at + 12)
				at += 13

				if t6 == 1 then
					xn += 1
					local v7 = x[xn]

					if not (typeof(v7) == "Instance" and v7:IsA("Part")) then
						return false
					end

					v5 = v7
				elseif t6 ~= 0 then
					return false
				end

				v3 = {at = v4, part = v5}
			end

			a1[i2] = v3
		end

		local n8
		n8, at = readuint(b, at, len)

		if n8 == nil or n8 > 200 or n8 > len - at then
			return false
		end

		local a2 = {}

		for _ = 1, n8 do
			local n11
			n11, at = readuint(b, at, len)

			if n11 == nil or n11 > 800 or at + n11 > len then
				return false
			end

			local k9 = buffer.readstring(b, at, n11)
			at += n11

			if (utf8.len(k9) or 201) > 200 then
				return false
			end

			local v10
			v10, at = readint(b, at, len)

			if v10 == nil then
				return false
			end

			a2[k9] = v10
		end

		if at + 1 > len then
			return false
		end

		local a3
		local t12 = buffer.readu8(b, at)
		at += 1

		if t12 == 1 then
			if at + 1 > len then
				return false
			end

			local c14 = buffer.readu8(b, at)

			if c14 > 2 then
				return false
			end

			at += 1
			local v13

			if c14 == 0 then
				local v15
				v15, at = readint(b, at, len)

				if v15 == nil then
					return false
				end

				v13 = {"Sail", v15}
			elseif c14 == 1 then
				if at + 12 > len then
					return false
				end

				local v16 = Color3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))

				if (v16.R + v16.G + v16.B) * 0 ~= 0 then
					return false
				end

				if at + 13 > len then
					return false
				end

				local v17
				local t18 = buffer.readu8(b, at + 12)
				at += 13

				if t18 == 1 then
					local n20
					n20, at = readuint(b, at, len)

					if n20 == nil or n20 > 800 or at + n20 > len then
						return false
					end

					local v19 = buffer.readstring(b, at, n20)
					at += n20

					if (utf8.len(v19) or 201) > 200 then
						return false
					end

					v17 = v19
				elseif t18 ~= 0 then
					return false
				end

				v13 = {"Flag", v16, v17}
			else
				v13 = Fitting_Lantern
			end

			a3 = v13
		elseif t12 ~= 0 then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2, a3
	end

	@native function rivet_pack.shown(a1)
		local at = 0

		if a1.name == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.name)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, a1.hull)
		at += 1
		local l1 = a1.fittings
		local n4 = #l1

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			local c5 = v3[1]

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, if c5 == "Sail" then 0 elseif c5 == "Flag" then 1 else 2)
			at += 1

			if c5 == "Sail" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
			elseif c5 == "Flag" then
				if at + 12 > room then
					grow(at + 12)
				end

				local p6 = v3[2]
				buffer.writef32(out, at, p6.R)
				buffer.writef32(out, at + 4, p6.G)
				buffer.writef32(out, at + 8, p6.B)
				at += 12

				if at + 1 > room then
					grow(at + 1)
				end

				if v3[3] == nil then
					buffer.writeu8(out, at, 0)
					at += 1
				else
					buffer.writeu8(out, at, 1)
					at += 1
					at = str(at, v3[3])
				end
			end
		end

		return taken(at)
	end
end

@native local function launch(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local design

	do
		if rivet_at + 1 > rivet_len then
			return
		end

		local rivet_v1
		local rivet_t2 = buffer.readu8(rivet_b, rivet_at)
		rivet_at += 1

		if rivet_t2 == 1 then
			local rivet_n4
			rivet_n4, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

			if rivet_n4 == nil or rivet_n4 > 800 or rivet_at + rivet_n4 > rivet_len then
				return
			end

			local rivet_v3 = buffer.readstring(rivet_b, rivet_at, rivet_n4)
			rivet_at += rivet_n4

			if (utf8.len(rivet_v3) or 201) > 200 then
				return
			end

			rivet_v1 = rivet_v3
		elseif rivet_t2 ~= 0 then
			return false
		end

		if rivet_at + 1 > rivet_len then
			return
		end

		local rivet_v5 = buffer.readu8(rivet_b, rivet_at)

		if rivet_v5 > 1 then
			return
		end

		rivet_at += 1
		local rivet_n7
		rivet_n7, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

		if rivet_n7 == nil or rivet_n7 > 200 or rivet_n7 > rivet_len - rivet_at then
			return
		end

		local rivet_v6 = table.create(rivet_n7)

		for rivet_i8 = 1, rivet_n7 do
			if rivet_at + 1 > rivet_len then
				return
			end

			local rivet_c10 = buffer.readu8(rivet_b, rivet_at)

			if rivet_c10 > 2 then
				return
			end

			rivet_at += 1
			local rivet_v9

			if rivet_c10 == 0 then
				local rivet_v11
				rivet_v11, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

				if rivet_v11 == nil then
					return
				end

				rivet_v9 = {"Sail", rivet_v11}
			elseif rivet_c10 == 1 then
				if rivet_at + 12 > rivet_len then
					return
				end

				local rivet_v12 = Color3.new(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))

				if (rivet_v12.R + rivet_v12.G + rivet_v12.B) * 0 ~= 0 then
					return
				end

				if rivet_at + 13 > rivet_len then
					return
				end

				local rivet_v13
				local rivet_t14 = buffer.readu8(rivet_b, rivet_at + 12)
				rivet_at += 13

				if rivet_t14 == 1 then
					local rivet_n16
					rivet_n16, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

					if rivet_n16 == nil or rivet_n16 > 800 or rivet_at + rivet_n16 > rivet_len then
						return
					end

					local rivet_v15 = buffer.readstring(rivet_b, rivet_at, rivet_n16)
					rivet_at += rivet_n16

					if (utf8.len(rivet_v15) or 201) > 200 then
						return
					end

					rivet_v13 = rivet_v15
				elseif rivet_t14 ~= 0 then
					return false
				end

				rivet_v9 = {"Flag", rivet_v12, rivet_v13}
			else
				rivet_v9 = Fitting_Lantern
			end

			rivet_v6[rivet_i8] = rivet_v9
		end

		design = {name = rivet_v1, hull = rivet_v5, fittings = rivet_v6}
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local design_fittings: {any} = design.fittings
	rivet_logs:Output("launch {design.fittings.len()}", { ["design.fittings.len()"] = #design_fittings })

	for _, f: {any} in design_fittings do
		local _1 = f[1]

		if _1 == "Sail" then
			local height = f[2]
			rivet_logs:Output("sail {height}", { height = height })
		elseif _1 == "Flag" then
			local color, label = f[2], f[3]
			rivet_logs:Output("flag {color.R} {label ?? \"none\"}", { ["color.R"] = color.R, ["label ?? \"none\""] = label or "none" })
		else
			print("lantern")
		end
	end
end

remote_launch.OnServerEvent:Connect(rivet_thread("remote `launch`", launch, true, nil, 1))
rivet_said[1] = {"launch", rivet_unpack.launch, "v"}

local function mark(player, rivet_b, rivet_x)
	if not remote_mark_limit(player) then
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
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 500 or rivet_n1 > rivet_len - rivet_at then
		return
	end

	local marks = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		local rivet_v3

		do
			if rivet_at + 12 > rivet_len then
				return
			end

			local rivet_v4 = vector.create(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))

			if (rivet_v4.X + rivet_v4.Y + rivet_v4.Z) * 0 ~= 0 then
				return
			end

			if rivet_at + 13 > rivet_len then
				return
			end

			local rivet_v5
			local rivet_t6 = buffer.readu8(rivet_b, rivet_at + 12)
			rivet_at += 13

			if rivet_t6 == 1 then
				rivet_xn += 1
				local rivet_v7 = rivet_x[rivet_xn]

				if not (typeof(rivet_v7) == "Instance" and rivet_v7:IsA("Part")) then
					return
				end

				rivet_v5 = rivet_v7
			elseif rivet_t6 ~= 0 then
				return false
			end

			rivet_v3 = {at = rivet_v4, part = rivet_v5}
		end

		marks[rivet_i2] = rivet_v3
	end

	local rivet_n8
	rivet_n8, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n8 == nil or rivet_n8 > 200 or rivet_n8 > rivet_len - rivet_at then
		return
	end

	local tags = {}

	for _ = 1, rivet_n8 do
		local rivet_n11
		rivet_n11, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

		if rivet_n11 == nil or rivet_n11 > 800 or rivet_at + rivet_n11 > rivet_len then
			return
		end

		local rivet_k9 = buffer.readstring(rivet_b, rivet_at, rivet_n11)
		rivet_at += rivet_n11

		if (utf8.len(rivet_k9) or 201) > 200 then
			return
		end

		local rivet_v10
		rivet_v10, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

		if rivet_v10 == nil then
			return
		end

		tags[rivet_k9] = rivet_v10
	end

	if rivet_at + 1 > rivet_len then
		return
	end

	local first
	local rivet_t12 = buffer.readu8(rivet_b, rivet_at)
	rivet_at += 1

	if rivet_t12 == 1 then
		if rivet_at + 1 > rivet_len then
			return
		end

		local rivet_c14 = buffer.readu8(rivet_b, rivet_at)

		if rivet_c14 > 2 then
			return
		end

		rivet_at += 1
		local rivet_v13

		if rivet_c14 == 0 then
			local rivet_v15
			rivet_v15, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

			if rivet_v15 == nil then
				return
			end

			rivet_v13 = {"Sail", rivet_v15}
		elseif rivet_c14 == 1 then
			if rivet_at + 12 > rivet_len then
				return
			end

			local rivet_v16 = Color3.new(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))

			if (rivet_v16.R + rivet_v16.G + rivet_v16.B) * 0 ~= 0 then
				return
			end

			if rivet_at + 13 > rivet_len then
				return
			end

			local rivet_v17
			local rivet_t18 = buffer.readu8(rivet_b, rivet_at + 12)
			rivet_at += 13

			if rivet_t18 == 1 then
				local rivet_n20
				rivet_n20, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

				if rivet_n20 == nil or rivet_n20 > 800 or rivet_at + rivet_n20 > rivet_len then
					return
				end

				local rivet_v19 = buffer.readstring(rivet_b, rivet_at, rivet_n20)
				rivet_at += rivet_n20

				if (utf8.len(rivet_v19) or 201) > 200 then
					return
				end

				rivet_v17 = rivet_v19
			elseif rivet_t18 ~= 0 then
				return false
			end

			rivet_v13 = {"Flag", rivet_v16, rivet_v17}
		else
			rivet_v13 = Fitting_Lantern
		end

		first = rivet_v13
	elseif rivet_t12 ~= 0 then
		return false
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5] = rivet_r[1], player, rivet_stamp + 2, rivet_b, rivet_x
	rivet_logs:Output("marks {marks.len()}", { ["marks.len()"] = #marks })

	if first == Fitting_Lantern then
		print("lantern first")
	end
end

remote_mark.OnServerEvent:Connect(rivet_thread("remote `mark`", mark, true, nil, 2))
rivet_said[2] = {"mark", rivet_unpack.mark, "v", "v", "c"}
return nil
