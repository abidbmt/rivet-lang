--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from wire.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 854 18 855 19 858 18 869 22 870 23 873 22 884 26 885 28 888 27 897 46 898 47 899 46 901 50 902 51 905 50 916 60 917 61 920 0", {"wire.rivet", 0}, debug.info(1, "l") - 9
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

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_every = Instance.new("RemoteEvent")
remote_every.Name = "every"
remote_every.Parent = rivet_remotes
local remote_aim = Instance.new("RemoteEvent")
remote_aim.Name = "aim"
remote_aim.Parent = rivet_remotes
local remote_long = Instance.new("RemoteEvent")
remote_long.Name = "long"
remote_long.Parent = rivet_remotes
local remote_show = Instance.new("RemoteEvent")
remote_show.Name = "show"
remote_show.Parent = rivet_remotes
local remote_cells = Instance.new("RemoteEvent")
remote_cells.Name = "cells"
remote_cells.Parent = rivet_remotes
local remote_shown_cells = Instance.new("RemoteEvent")
remote_shown_cells.Name = "shown_cells"
remote_shown_cells.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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

	local names_Kind = {"Small", "Big"}

	function rivet_unpack.every(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if type(x) ~= "table" then
			return false
		end

		local len, at = buffer.len(b), 0
		local xn = 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at + 8 > len then
			return false
		end

		local a2 = buffer.readf64(b, at)

		if a2 * 0 ~= 0 then
			return false
		end

		at += 8
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 800 or at + n1 > len then
			return false
		end

		local a3 = buffer.readstring(b, at, n1)
		at += n1

		if (utf8.len(a3) or 201) > 200 then
			return false
		end

		if at + 1 > len then
			return false
		end

		local c2 = buffer.readu8(b, at)

		if c2 > 1 then
			return false
		end

		local a4 = c2 == 1

		if at + 2 > len then
			return false
		end

		local a5 = names_Kind[buffer.readu8(b, at + 1) + 1]

		if a5 == nil then
			return false
		end

		if at + 14 > len then
			return false
		end

		local a6 = vector.create(buffer.readf32(b, at + 2), buffer.readf32(b, at + 6), buffer.readf32(b, at + 10))

		if (a6.X + a6.Y + a6.Z) * 0 ~= 0 then
			return false
		end

		if at + 22 > len then
			return false
		end

		local a7 = Vector2.new(buffer.readf32(b, at + 14), buffer.readf32(b, at + 18))

		if (a7.X + a7.Y) * 0 ~= 0 then
			return false
		end

		if at + 34 > len then
			return false
		end

		local a8 = Color3.new(buffer.readf32(b, at + 22), buffer.readf32(b, at + 26), buffer.readf32(b, at + 30))

		if (a8.R + a8.G + a8.B) * 0 ~= 0 then
			return false
		end

		if at + 82 > len then
			return false
		end

		local c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14 = buffer.readf32(b, at + 34), buffer.readf32(b, at + 38), buffer.readf32(b, at + 42), buffer.readf32(b, at + 46), buffer.readf32(b, at + 50), buffer.readf32(b, at + 54), buffer.readf32(b, at + 58), buffer.readf32(b, at + 62), buffer.readf32(b, at + 66), buffer.readf32(b, at + 70), buffer.readf32(b, at + 74), buffer.readf32(b, at + 78)

		if (c3 + c4 + c5 + c6 + c7 + c8 + c9 + c10 + c11 + c12 + c13 + c14) * 0 ~= 0 then
			return false
		end

		local a9 = CFrame.new(c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14)
		xn += 1
		local a10 = x[xn]

		if not (typeof(a10) == "EnumItem" and a10.EnumType == Enum.Material) then
			return false
		end

		xn += 1
		local a11 = x[xn]

		if not (typeof(a11) == "Instance" and a11:IsA("Part")) then
			return false
		end

		xn += 1
		local a12 = x[xn]

		if not (typeof(a12) == "Instance" and a12:IsA("Part") and a12:HasTag("Spot")) then
			return false
		end

		xn += 1
		local a13 = x[xn]

		if not (typeof(a13) == "UDim2") then
			return false
		end

		if at + 83 > len then
			return false
		end

		local a14
		local t15 = buffer.readu8(b, at + 82)
		at += 83

		if t15 == 1 then
			local v16
			v16, at = readint(b, at, len)

			if v16 == nil then
				return false
			end

			a14 = v16
		elseif t15 ~= 0 then
			return false
		end

		if at + 1 > len then
			return false
		end

		local a15
		local t17 = buffer.readu8(b, at)
		at += 1

		if t17 == 1 then
			if at + 1 > len then
				return false
			end

			local v18 = names_Kind[buffer.readu8(b, at) + 1]

			if v18 == nil then
				return false
			end

			a15 = v18
			at += 1
		elseif t17 ~= 0 then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15
	end

	function rivet_unpack.aim(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 14 then
			return false
		end

		local at = 0
		local a1 = names_Kind[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))

		if (a2.X + a2.Y + a2.Z) * 0 ~= 0 then
			return false
		end

		local c1 = buffer.readu8(b, at + 13)

		if c1 > 1 then
			return false
		end

		local a3 = c1 == 1
		return true, a1, a2, a3
	end

	@native function rivet_pack.show(a1, a2, a3, a4, a5, a6, a7)
		local at = 0
		local x, xn = {}, 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 29 > room then
				grow(at + 29)
			end

			local c5 = v3.kind
			buffer.writeu8(out, at, if c5 == "Small" then 0 else 1)
			at += 1
			at = int(at, v3.score)
			local p6 = v3.at
			buffer.writef32(out, at, p6.X)
			buffer.writef32(out, at + 4, p6.Y)
			buffer.writef32(out, at + 8, p6.Z)
			at += 12

			if at + 1 > room then
				grow(at + 1)
			end

			if v3.note == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, v3.note)
			end
		end

		local m7, n8 = a2, 0

		for _ in m7 do
			n8 += 1
		end

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n8)

		for k9, v10 in m7 do
			at = str(at, k9)

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v10)
		end

		local m11, n12 = a3, 0

		for _ in m11 do
			n12 += 1
		end

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n12)

		for k13, v14 in m11 do
			if at + 9 > room then
				grow(at + 9)
			end

			buffer.writeu8(out, at, if k13 == "Small" then 0 else 1)
			buffer.writef64(out, at + 1, v14)
			at += 9
		end

		at = str(at, a4.name)

		if at + 29 > room then
			grow(at + 29)
		end

		local c15 = a4.kind
		buffer.writeu8(out, at, if c15 == "Small" then 0 else 1)
		at += 1
		at = int(at, a4.score)
		local p16 = a4.at
		buffer.writef32(out, at, p16.X)
		buffer.writef32(out, at + 4, p16.Y)
		buffer.writef32(out, at + 8, p16.Z)
		at += 12

		if at + 1 > room then
			grow(at + 1)
		end

		if a4.note == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a4.note)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		if a5 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a5.name)

			if at + 29 > room then
				grow(at + 29)
			end

			local c17 = a5.kind
			buffer.writeu8(out, at, if c17 == "Small" then 0 else 1)
			at += 1
			at = int(at, a5.score)
			local p18 = a5.at
			buffer.writef32(out, at, p18.X)
			buffer.writef32(out, at + 4, p18.Y)
			buffer.writef32(out, at + 8, p18.Z)
			at += 12

			if at + 1 > room then
				grow(at + 1)
			end

			if a5.note == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a5.note)
			end
		end

		local l19 = a6
		local n22 = #l19

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n22)

		for i20 = 1, n22 do
			local v21 = l19[i20]
			local l23 = v21
			local n26 = #l23

			if at + 8 + n26 * 16 > room then
				grow(at + 8 + n26 * 16)
			end

			at = uint(out, at, n26)

			for i24 = 1, n26 do
				local v25 = l23[i24]
				at = int(at, v25)
			end
		end

		local l27 = a7
		local n30 = #l27

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n30)

		for i28 = 1, n30 do
			local v29 = l27[i28]
			xn += 1
			x[xn] = v29
		end

		return taken(at), x
	end

	@native function rivet_unpack.cells(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 200 or n1 * 27 > len - at then
			return false
		end

		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4 = buffer.readu8(b, at)
				local v5 = buffer.readi8(b, at + 1)
				local v6 = buffer.readu16(b, at + 2)
				local v7 = buffer.readi16(b, at + 4)
				local v8 = buffer.readu32(b, at + 6)
				local v9 = buffer.readi32(b, at + 10)
				local v10 = vector.create(buffer.readf32(b, at + 14), buffer.readf32(b, at + 18), buffer.readf32(b, at + 22))

				if (v10.X + v10.Y + v10.Z) * 0 ~= 0 then
					return false
				end

				local v11 = names_Kind[buffer.readu8(b, at + 26) + 1]

				if v11 == nil then
					return false
				end

				v3 = {a = v4, b = v5, c = v6, d = v7, e = v8, f = v9, at = v10, kind = v11}
			end

			a1[i2] = v3
			at += 27
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	@native function rivet_pack.shown_cells(a1, a2)
		local at = 0
		at = int(at, a1)
		local l1 = a2
		local n4 = #l1

		if at + 8 + n4 * 27 > room then
			grow(at + 8 + n4 * 27)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			buffer.writeu8(out, at, v3.a)
			buffer.writei8(out, at + 1, v3.b)
			buffer.writeu16(out, at + 2, v3.c)
			buffer.writei16(out, at + 4, v3.d)
			buffer.writeu32(out, at + 6, v3.e)
			buffer.writei32(out, at + 10, v3.f)
			local p5 = v3.at
			buffer.writef32(out, at + 14, p5.X)
			buffer.writef32(out, at + 18, p5.Y)
			buffer.writef32(out, at + 22, p5.Z)
			local c6 = v3.kind
			buffer.writeu8(out, at + 26, if c6 == "Small" then 0 else 1)
			at += 27
		end

		return taken(at)
	end
end

local function every(player, i: number, n: number, s: string, b: boolean, k: string, v: vector, v2: Vector2, c: Color3, f: CFrame, m, part, spot, u: UDim2, maybe: number?, none: string?)
	print(`every {i}`)
end

remote_every.OnServerEvent:Connect(rivet_thread("remote `every`", function(player, ...)
	local rivet_ok, i, n, s, b, k, v, v2, c, f, m, part, spot, u, maybe, none = rivet_unpack.every(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "every", "vvsvevvvvviivve", i, n, s, b, k, v, v2, c, f, m, part, spot, u, maybe, none)
	every(player, i, n, s, b, k, v, v2, c, f, m, part, spot, u, maybe, none)
end, true))

local function aim(player, k: string, at: vector, held: boolean)
	print(`aim {at.X}`)
end

remote_aim.OnServerEvent:Connect(rivet_thread("remote `aim`", function(player, ...)
	local rivet_ok, k, at, held = rivet_unpack.aim(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "aim", "evv", k, at, held)
	aim(player, k, at, held)
end, true))

local function long(player, text: string)
	print(`long {string.len(text)}`)
end

remote_long.OnServerEvent:Connect(rivet_thread("remote `long`", function(player, text)
	if not (type(text) == "string" and #text <= 4000 and (utf8.len(text) or 1001) <= 1000) then
		return
	end

	rivet_heard(player, "long", "s", text)
	long(player, text)
end, true))

local function cell(k: number)
	return {a = k % 256, b = k % 256 - 128, c = k % 65536, d = k % 65536 - 32768, e = k % 4294967296, f = k % 4294967296 - 2147483648, at = Vector3.new(k, 1, 2), kind = "Big"}
end

local function cells(player, list: {any})
	print(`cells {#list}`)
end

remote_cells.OnServerEvent:Connect(rivet_thread("remote `cells`", function(player, ...)
	local rivet_ok, list = rivet_unpack.cells(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "cells", "v", list)
	cells(player, list)
end, true))

Players.PlayerAdded:Connect(rivet_thread("`on` at wire.rivet:60", function(player)
	remote_shown_cells:FireClient(player, rivet_pack.shown_cells(1, {cell(7), cell(-9)}))
end, true))

return nil
