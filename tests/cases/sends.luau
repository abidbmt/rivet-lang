--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from sends.av at -O1. Edit the Anvil file, not this one.
local anvil_thread, anvil_ring, anvil_stamp, anvil_said

do
	local map, files, shift = "1 0 882 23 1018 24 1021 26 1022 27 1026 28 1029 29 1031 30 1036 23 1039 35 1224 37 1226 39 1227 40 1231 36 1233 0", {"sends.av", 0}, debug.info(1, "l") - 8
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
		local first = table.create(5, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(5, false)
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

local Fitting_Lantern = table.freeze({"Lantern"})
local anvil_remotes = Instance.new("Folder")
anvil_remotes.Name = "AnvilRemotes"
local remote_launch = Instance.new("RemoteEvent")
remote_launch.Name = "launch"
remote_launch.Parent = anvil_remotes
local remote_mark = Instance.new("RemoteEvent")
remote_mark.Name = "mark"
remote_mark.Parent = anvil_remotes
local remote_shown = Instance.new("RemoteEvent")
remote_shown.Name = "shown"
remote_shown.Parent = anvil_remotes
anvil_remotes.Parent = game:GetService("ReplicatedStorage")

local function anvil_limit(per_second: number): (Player) -> boolean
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

local remote_mark_limit = anvil_limit(2)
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

	@native function anvil_unpack.launch(b, x)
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

	@native function anvil_unpack.mark(b, x)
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

	@native function anvil_pack.shown(a1)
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

@native local function launch(player, anvil_b)
	if type(anvil_b) ~= "buffer" then
		return
	end

	local anvil_len, anvil_at = buffer.len(anvil_b), 0
	local design

	do
		if anvil_at + 1 > anvil_len then
			return
		end

		local anvil_v1
		local anvil_t2 = buffer.readu8(anvil_b, anvil_at)
		anvil_at += 1

		if anvil_t2 == 1 then
			local anvil_n4
			anvil_n4, anvil_at = anvil_readuint(anvil_b, anvil_at, anvil_len)

			if anvil_n4 == nil or anvil_n4 > 800 or anvil_at + anvil_n4 > anvil_len then
				return
			end

			local anvil_v3 = buffer.readstring(anvil_b, anvil_at, anvil_n4)
			anvil_at += anvil_n4

			if (utf8.len(anvil_v3) or 201) > 200 then
				return
			end

			anvil_v1 = anvil_v3
		elseif anvil_t2 ~= 0 then
			return false
		end

		if anvil_at + 1 > anvil_len then
			return
		end

		local anvil_v5 = buffer.readu8(anvil_b, anvil_at)

		if anvil_v5 > 1 then
			return
		end

		anvil_at += 1
		local anvil_n7
		anvil_n7, anvil_at = anvil_readuint(anvil_b, anvil_at, anvil_len)

		if anvil_n7 == nil or anvil_n7 > 200 or anvil_n7 > anvil_len - anvil_at then
			return
		end

		local anvil_v6 = table.create(anvil_n7)

		for anvil_i8 = 1, anvil_n7 do
			if anvil_at + 1 > anvil_len then
				return
			end

			local anvil_c10 = buffer.readu8(anvil_b, anvil_at)

			if anvil_c10 > 2 then
				return
			end

			anvil_at += 1
			local anvil_v9

			if anvil_c10 == 0 then
				local anvil_v11
				anvil_v11, anvil_at = anvil_readint(anvil_b, anvil_at, anvil_len)

				if anvil_v11 == nil then
					return
				end

				anvil_v9 = {"Sail", anvil_v11}
			elseif anvil_c10 == 1 then
				if anvil_at + 12 > anvil_len then
					return
				end

				local anvil_v12 = Color3.new(buffer.readf32(anvil_b, anvil_at), buffer.readf32(anvil_b, anvil_at + 4), buffer.readf32(anvil_b, anvil_at + 8))

				if (anvil_v12.R + anvil_v12.G + anvil_v12.B) * 0 ~= 0 then
					return
				end

				if anvil_at + 13 > anvil_len then
					return
				end

				local anvil_v13
				local anvil_t14 = buffer.readu8(anvil_b, anvil_at + 12)
				anvil_at += 13

				if anvil_t14 == 1 then
					local anvil_n16
					anvil_n16, anvil_at = anvil_readuint(anvil_b, anvil_at, anvil_len)

					if anvil_n16 == nil or anvil_n16 > 800 or anvil_at + anvil_n16 > anvil_len then
						return
					end

					local anvil_v15 = buffer.readstring(anvil_b, anvil_at, anvil_n16)
					anvil_at += anvil_n16

					if (utf8.len(anvil_v15) or 201) > 200 then
						return
					end

					anvil_v13 = anvil_v15
				elseif anvil_t14 ~= 0 then
					return false
				end

				anvil_v9 = {"Flag", anvil_v12, anvil_v13}
			else
				anvil_v9 = Fitting_Lantern
			end

			anvil_v6[anvil_i8] = anvil_v9
		end

		design = {name = anvil_v1, hull = anvil_v5, fittings = anvil_v6}
	end

	if anvil_at ~= anvil_len then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 1, anvil_b
	local design_fittings: {any} = design.fittings
	anvil_logs:Output("launch {design.fittings.len()}", { ["design.fittings.len()"] = #design_fittings })

	for _, f: {any} in design_fittings do
		local _1 = f[1]

		if _1 == "Sail" then
			local height = f[2]
			anvil_logs:Output("sail {height}", { height = height })
		elseif _1 == "Flag" then
			local color, label = f[2], f[3]
			anvil_logs:Output("flag {color.R} {label ?? \"none\"}", { ["color.R"] = color.R, ["label ?? \"none\""] = label or "none" })
		else
			print("lantern")
		end
	end
end

remote_launch.OnServerEvent:Connect(anvil_thread("remote `launch`", launch, true, nil, 1))
anvil_said[1] = {"launch", anvil_unpack.launch, "v"}

local function mark(player, anvil_b, anvil_x)
	if not remote_mark_limit(player) then
		return
	end

	if type(anvil_b) ~= "buffer" then
		return
	end

	if type(anvil_x) ~= "table" then
		return
	end

	local anvil_len, anvil_at = buffer.len(anvil_b), 0
	local anvil_xn = 0
	local anvil_n1
	anvil_n1, anvil_at = anvil_readuint(anvil_b, anvil_at, anvil_len)

	if anvil_n1 == nil or anvil_n1 > 500 or anvil_n1 > anvil_len - anvil_at then
		return
	end

	local marks = table.create(anvil_n1)

	for anvil_i2 = 1, anvil_n1 do
		local anvil_v3

		do
			if anvil_at + 12 > anvil_len then
				return
			end

			local anvil_v4 = vector.create(buffer.readf32(anvil_b, anvil_at), buffer.readf32(anvil_b, anvil_at + 4), buffer.readf32(anvil_b, anvil_at + 8))

			if (anvil_v4.X + anvil_v4.Y + anvil_v4.Z) * 0 ~= 0 then
				return
			end

			if anvil_at + 13 > anvil_len then
				return
			end

			local anvil_v5
			local anvil_t6 = buffer.readu8(anvil_b, anvil_at + 12)
			anvil_at += 13

			if anvil_t6 == 1 then
				anvil_xn += 1
				local anvil_v7 = anvil_x[anvil_xn]

				if not (typeof(anvil_v7) == "Instance" and anvil_v7:IsA("Part")) then
					return
				end

				anvil_v5 = anvil_v7
			elseif anvil_t6 ~= 0 then
				return false
			end

			anvil_v3 = {at = anvil_v4, part = anvil_v5}
		end

		marks[anvil_i2] = anvil_v3
	end

	local anvil_n8
	anvil_n8, anvil_at = anvil_readuint(anvil_b, anvil_at, anvil_len)

	if anvil_n8 == nil or anvil_n8 > 200 or anvil_n8 > anvil_len - anvil_at then
		return
	end

	local tags = {}

	for _ = 1, anvil_n8 do
		local anvil_n11
		anvil_n11, anvil_at = anvil_readuint(anvil_b, anvil_at, anvil_len)

		if anvil_n11 == nil or anvil_n11 > 800 or anvil_at + anvil_n11 > anvil_len then
			return
		end

		local anvil_k9 = buffer.readstring(anvil_b, anvil_at, anvil_n11)
		anvil_at += anvil_n11

		if (utf8.len(anvil_k9) or 201) > 200 then
			return
		end

		local anvil_v10
		anvil_v10, anvil_at = anvil_readint(anvil_b, anvil_at, anvil_len)

		if anvil_v10 == nil then
			return
		end

		tags[anvil_k9] = anvil_v10
	end

	if anvil_at + 1 > anvil_len then
		return
	end

	local first
	local anvil_t12 = buffer.readu8(anvil_b, anvil_at)
	anvil_at += 1

	if anvil_t12 == 1 then
		if anvil_at + 1 > anvil_len then
			return
		end

		local anvil_c14 = buffer.readu8(anvil_b, anvil_at)

		if anvil_c14 > 2 then
			return
		end

		anvil_at += 1
		local anvil_v13

		if anvil_c14 == 0 then
			local anvil_v15
			anvil_v15, anvil_at = anvil_readint(anvil_b, anvil_at, anvil_len)

			if anvil_v15 == nil then
				return
			end

			anvil_v13 = {"Sail", anvil_v15}
		elseif anvil_c14 == 1 then
			if anvil_at + 12 > anvil_len then
				return
			end

			local anvil_v16 = Color3.new(buffer.readf32(anvil_b, anvil_at), buffer.readf32(anvil_b, anvil_at + 4), buffer.readf32(anvil_b, anvil_at + 8))

			if (anvil_v16.R + anvil_v16.G + anvil_v16.B) * 0 ~= 0 then
				return
			end

			if anvil_at + 13 > anvil_len then
				return
			end

			local anvil_v17
			local anvil_t18 = buffer.readu8(anvil_b, anvil_at + 12)
			anvil_at += 13

			if anvil_t18 == 1 then
				local anvil_n20
				anvil_n20, anvil_at = anvil_readuint(anvil_b, anvil_at, anvil_len)

				if anvil_n20 == nil or anvil_n20 > 800 or anvil_at + anvil_n20 > anvil_len then
					return
				end

				local anvil_v19 = buffer.readstring(anvil_b, anvil_at, anvil_n20)
				anvil_at += anvil_n20

				if (utf8.len(anvil_v19) or 201) > 200 then
					return
				end

				anvil_v17 = anvil_v19
			elseif anvil_t18 ~= 0 then
				return false
			end

			anvil_v13 = {"Flag", anvil_v16, anvil_v17}
		else
			anvil_v13 = Fitting_Lantern
		end

		first = anvil_v13
	elseif anvil_t12 ~= 0 then
		return false
	end

	if anvil_at ~= anvil_len then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4], anvil_r[5] = anvil_r[1], player, anvil_stamp + 2, anvil_b, anvil_x
	anvil_logs:Output("marks {marks.len()}", { ["marks.len()"] = #marks })

	if first == Fitting_Lantern then
		print("lantern first")
	end
end

remote_mark.OnServerEvent:Connect(anvil_thread("remote `mark`", mark, true, nil, 2))
anvil_said[2] = {"mark", anvil_unpack.mark, "v", "v", "c"}
return nil
