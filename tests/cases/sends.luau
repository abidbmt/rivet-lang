--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from sends.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 773 23 774 24 777 26 778 27 782 28 785 29 787 30 792 23 803 35 804 37 806 39 807 40 811 36 826 0", {"sends.rivet", 0}, debug.info(1, "l") - 8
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

	local names_Hull = {"Raft", "Sloop"}
	local names_Fitting = {"Sail", "Flag", "Lantern"}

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

			local v5 = names_Hull[buffer.readu8(b, at) + 1]

			if v5 == nil then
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

				local c10 = names_Fitting[buffer.readu8(b, at) + 1]

				if c10 == nil then
					return false
				end

				at += 1
				local v9

				if c10 == "Sail" then
					local v11
					v11, at = readint(b, at, len)

					if v11 == nil then
						return false
					end

					v9 = {"Sail", v11}
				elseif c10 == "Flag" then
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

			local c14 = names_Fitting[buffer.readu8(b, at) + 1]

			if c14 == nil then
				return false
			end

			at += 1
			local v13

			if c14 == "Sail" then
				local v15
				v15, at = readint(b, at, len)

				if v15 == nil then
					return false
				end

				v13 = {"Sail", v15}
			elseif c14 == "Flag" then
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

		local c1 = a1.hull
		buffer.writeu8(out, at, if c1 == "Raft" then 0 else 1)
		at += 1
		local l2 = a1.fittings
		local n5 = #l2

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n5)

		for i3 = 1, n5 do
			local v4 = l2[i3]
			local c6 = v4[1]

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, if c6 == "Sail" then 0 elseif c6 == "Flag" then 1 else 2)
			at += 1

			if c6 == "Sail" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v4[2])
			elseif c6 == "Flag" then
				if at + 12 > room then
					grow(at + 12)
				end

				local p7 = v4[2]
				buffer.writef32(out, at, p7.R)
				buffer.writef32(out, at + 4, p7.G)
				buffer.writef32(out, at + 8, p7.B)
				at += 12

				if at + 1 > room then
					grow(at + 1)
				end

				if v4[3] == nil then
					buffer.writeu8(out, at, 0)
					at += 1
				else
					buffer.writeu8(out, at, 1)
					at += 1
					at = str(at, v4[3])
				end
			end
		end

		return taken(at)
	end
end

@native local function launch(player, design: {any})
	local design_fittings: {any} = design.fittings
	print(`launch {#design_fittings}`)

	for _, f: {any} in design_fittings do
		local _1 = f[1]

		if _1 == "Sail" then
			local height = f[2]
			print(`sail {height}`)
		elseif _1 == "Flag" then
			local color, label = f[2], f[3]
			print(`flag {color.R} {label or "none"}`)
		else
			print("lantern")
		end
	end
end

remote_launch.OnServerEvent:Connect(rivet_thread("remote `launch`", function(player, ...)
	local rivet_ok, design = rivet_unpack.launch(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "launch", "v", design)
	launch(player, design)
end, true))

local function mark(player, marks: {any}, tags: {any}, first: {any}?)
	print(`marks {#marks}`)

	if first == Fitting_Lantern then
		print("lantern first")
	end
end

remote_mark.OnServerEvent:Connect(rivet_thread("remote `mark`", function(player, ...)
	if not remote_mark_limit(player) then
		return
	end

	local rivet_ok, marks, tags, first = rivet_unpack.mark(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "mark", "vvc", marks, tags, first)
	mark(player, marks, tags, first)
end, true))

return nil
