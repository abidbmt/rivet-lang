--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from sends.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 428 42 429 43 431 42 434 46 435 47 436 48 438 0", {"sends.rivet", 0}, debug.info(1, "l") - 7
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
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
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
				error(text, 0)
			end
		end
	end
end
local Fitting_Lantern = table.freeze({"Lantern"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_launch = rivet_remotes:WaitForChild("launch")
local remote_mark = rivet_remotes:WaitForChild("mark")
local remote_shown = rivet_remotes:WaitForChild("shown")
local rivet_pack, rivet_unpack = {}, {}
do
	local out, room = buffer.create(256), 256
	local function grow(need: number)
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
	local function uint(at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(out, at, n % 128 + 128)
			n //= 128
			at += 1
		end
		buffer.writeu8(out, at, n)
		return at + 1
	end
	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(at, -n - n - 1)
		end
		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end
	local function str(at: number, s: string): number
		local n = #s
		if at + n + 8 > room then
			grow(at + n + 8)
		end
		at = uint(at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end
	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	local function readuint(b: buffer, at: number, len: number): (number?, number)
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
	local function readint(b: buffer, at: number, len: number): (number?, number)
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
	local cases_Hull = {Raft = 0, Sloop = 1}
	local names_Hull = {"Raft", "Sloop"}
	local cases_Fitting = {Sail = 0, Flag = 1, Lantern = 2}
	local names_Fitting = {"Sail", "Flag", "Lantern"}
	function rivet_pack.launch(a1)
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
		buffer.writeu8(out, at, cases_Hull[a1.hull])
		at += 1
		local l1 = a1.fittings
		if at + 8 > room then
			grow(at + 8)
		end
		at = uint(at, #l1)
		for i2 = 1, #l1 do
			local v3 = l1[i2]
			local c4 = v3[1]
			if at + 1 > room then
				grow(at + 1)
			end
			buffer.writeu8(out, at, cases_Fitting[c4])
			at += 1
			if c4 == "Sail" then
				if at + 16 > room then
					grow(at + 16)
				end
				at = int(at, v3[2])
			elseif c4 == "Flag" then
				if at + 12 > room then
					grow(at + 12)
				end
				buffer.writef32(out, at + 0, v3[2].R)
				buffer.writef32(out, at + 4, v3[2].G)
				buffer.writef32(out, at + 8, v3[2].B)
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
	function rivet_pack.mark(a1, a2, a3)
		local at = 0
		local x, xn = {}, 0
		local l1 = a1
		at = uint(at, #l1)
		for i2 = 1, #l1 do
			local v3 = l1[i2]
			if at + 13 > room then
				grow(at + 13)
			end
			buffer.writef32(out, at + 0, v3.at.X)
			buffer.writef32(out, at + 4, v3.at.Y)
			buffer.writef32(out, at + 8, v3.at.Z)
			at += 12
			if v3.part == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				xn += 1
				x[xn] = v3.part
			end
		end
		local m4, n5 = a2, 0
		for _ in m4 do
			n5 += 1
		end
		if at + 8 > room then
			grow(at + 8)
		end
		at = uint(at, n5)
		for k6, v7 in m4 do
			at = str(at, k6)
			if at + 16 > room then
				grow(at + 16)
			end
			at = int(at, v7)
		end
		if at + 1 > room then
			grow(at + 1)
		end
		if a3 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			local c8 = a3[1]
			if at + 1 > room then
				grow(at + 1)
			end
			buffer.writeu8(out, at, cases_Fitting[c8])
			at += 1
			if c8 == "Sail" then
				if at + 16 > room then
					grow(at + 16)
				end
				at = int(at, a3[2])
			elseif c8 == "Flag" then
				if at + 12 > room then
					grow(at + 12)
				end
				buffer.writef32(out, at + 0, a3[2].R)
				buffer.writef32(out, at + 4, a3[2].G)
				buffer.writef32(out, at + 8, a3[2].B)
				at += 12
				if at + 1 > room then
					grow(at + 1)
				end
				if a3[3] == nil then
					buffer.writeu8(out, at, 0)
					at += 1
				else
					buffer.writeu8(out, at, 1)
					at += 1
					at = str(at, a3[3])
				end
			end
		end
		return taken(at), x
	end
	function rivet_unpack.shown(b, x)
		local len, at = buffer.len(b), 0
		local a1
		do
			local v1
			local t2 = buffer.readu8(b, at)
			at += 1
			if t2 == 1 then
				local n4
				n4, at = readuint(b, at, len)
				local v3 = buffer.readstring(b, at, n4)
				at += n4
				v1 = v3
			end
			local v5 = names_Hull[buffer.readu8(b, at) + 1]
			at += 1
			local n7
			n7, at = readuint(b, at, len)
			local v6 = table.create(n7)
			for i8 = 1, n7 do
				local c10 = names_Fitting[buffer.readu8(b, at) + 1]
				at += 1
				local v9
				if c10 == "Sail" then
					local v11
					v11, at = readint(b, at, len)
					v9 = {"Sail", v11}
				elseif c10 == "Flag" then
					local v12 = Color3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
					at += 12
					local v13
					local t14 = buffer.readu8(b, at)
					at += 1
					if t14 == 1 then
						local n16
						n16, at = readuint(b, at, len)
						local v15 = buffer.readstring(b, at, n16)
						at += n16
						v13 = v15
					end
					v9 = {"Flag", v12, v13}
				else
					v9 = Fitting_Lantern
				end
				v6[i8] = v9
			end
			a1 = {name = v1, hull = v5, fittings = v6}
		end
		return a1
	end
end
local function shown(design: {any})
	print(`shown {design.hull == "Sloop"}`)
end
remote_shown.OnClientEvent:Connect(rivet_thread("remote `shown`", function(...)
	shown(rivet_unpack.shown(...))
end, true))
do
	remote_launch:FireServer(rivet_pack.launch({name = "Gull", hull = "Sloop", fittings = {{"Sail", 2}, {"Flag", Color3.new(1, 0, 0), nil}, Fitting_Lantern}}))
	remote_mark:FireServer(rivet_pack.mark({{at = Vector3.new(1, 2, 3), part = nil}}, {["a"] = 1}, Fitting_Lantern))
end
return nil
