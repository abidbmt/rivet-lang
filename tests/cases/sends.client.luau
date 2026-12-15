--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from sends.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_thread

do
	local map, files, shift = "1 0 595 44 596 45 599 44 603 48 604 49 605 50 608 0", {"sends.rivet", 0}, debug.info(1, "l") - 8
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
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_launch = rivet_remotes:WaitForChild("launch")
local remote_mark = rivet_remotes:WaitForChild("mark")
local remote_shown = rivet_remotes:WaitForChild("shown")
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

	@native function rivet_pack.launch(a1)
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

	@native function rivet_pack.mark(a1, a2, a3)
		local at = 0
		local x, xn = {}, 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 13 > room then
			grow(at + 8 + n4 * 13)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			at += 12

			if v3.part == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				xn += 1
				x[xn] = v3.part
				at += 1
			end
		end

		local m6, n7 = a2, 0

		for _ in m6 do
			n7 += 1
		end

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n7)

		for k8, v9 in m6 do
			at = str(at, k8)

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v9)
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
			local c10 = a3[1]

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, if c10 == "Sail" then 0 elseif c10 == "Flag" then 1 else 2)
			at += 1

			if c10 == "Sail" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, a3[2])
			elseif c10 == "Flag" then
				if at + 12 > room then
					grow(at + 12)
				end

				local p11 = a3[2]
				buffer.writef32(out, at, p11.R)
				buffer.writef32(out, at + 4, p11.G)
				buffer.writef32(out, at + 8, p11.B)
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

	@native function rivet_unpack.shown(b, x)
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

			local v5 = buffer.readu8(b, at)
			at += 1
			local n7
			n7, at = readuint(b, at, len)
			local v6 = table.create(n7)

			for i8 = 1, n7 do
				local c10 = buffer.readu8(b, at)
				at += 1
				local v9

				if c10 == 0 then
					local v11
					v11, at = readint(b, at, len)
					v9 = {"Sail", v11}
				elseif c10 == 1 then
					local v12 = Color3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
					local v13
					local t14 = buffer.readu8(b, at + 12)
					at += 13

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
	rivet_logs:Output("shown {design.hull == .Sloop}", { ["design.hull == .Sloop"] = tostring(design.hull == 1) })
end

remote_shown.OnClientEvent:Connect(rivet_thread("remote `shown`", function(...)
	shown(rivet_unpack.shown(...))
end, true))

do
	remote_launch:FireServer(rivet_pack.launch({name = "Gull", hull = 1, fittings = {{"Sail", 2}, {"Flag", Color3.new(1, 0, 0), nil}, Fitting_Lantern}}))
	remote_mark:FireServer(rivet_pack.mark({{at = Vector3.new(1, 2, 3), part = nil}}, {["a"] = 1}, Fitting_Lantern))
end

return nil
