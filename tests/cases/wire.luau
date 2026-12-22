--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from wire.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1375 7 1376 8 1377 9 1380 12 1381 13 1382 14 1384 16 1385 17 1386 18 1387 19 1392 40 1578 41 1581 40 1584 44 1615 45 1618 44 1621 48 1622 50 1625 49 1637 68 1638 69 1639 68 1641 72 1690 73 1693 72 1696 99 1697 100 1698 99 1700 118 1838 119 1839 120 1843 118 1846 130 1847 131 1848 132 1851 0", {"rivet/prelude.rivet", 0, "wire.rivet", 22}, debug.info(1, "l") - 9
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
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

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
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
local remote_steps = Instance.new("RemoteEvent")
remote_steps.Name = "steps"
remote_steps.Parent = rivet_remotes
local remote_shown_steps = Instance.new("RemoteEvent")
remote_shown_steps.Name = "shown_steps"
remote_shown_steps.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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

		local a5 = buffer.readu8(b, at + 1)

		if a5 > 1 then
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

			local v18 = buffer.readu8(b, at)

			if v18 > 1 then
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
		local a1 = buffer.readu8(b, at)

		if a1 > 1 then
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

			buffer.writeu8(out, at, v3.kind)
			at += 1
			at = int(at, v3.score)
			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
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

		local m10, n11 = a3, 0

		for _ in m10 do
			n11 += 1
		end

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n11)

		for k12, v13 in m10 do
			if at + 9 > room then
				grow(at + 9)
			end

			buffer.writeu8(out, at, k12)
			buffer.writef64(out, at + 1, v13)
			at += 9
		end

		at = str(at, a4.name)

		if at + 29 > room then
			grow(at + 29)
		end

		buffer.writeu8(out, at, a4.kind)
		at += 1
		at = int(at, a4.score)
		local p14 = a4.at
		buffer.writef32(out, at, p14.X)
		buffer.writef32(out, at + 4, p14.Y)
		buffer.writef32(out, at + 8, p14.Z)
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

			buffer.writeu8(out, at, a5.kind)
			at += 1
			at = int(at, a5.score)
			local p15 = a5.at
			buffer.writef32(out, at, p15.X)
			buffer.writef32(out, at + 4, p15.Y)
			buffer.writef32(out, at + 8, p15.Z)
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

		local l16 = a6
		local n19 = #l16

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n19)

		for i17 = 1, n19 do
			local v18 = l16[i17]
			local l20 = v18
			local n23 = #l20

			if at + 8 + n23 * 16 > room then
				grow(at + 8 + n23 * 16)
			end

			at = uint(out, at, n23)

			for i21 = 1, n23 do
				local v22 = l20[i21]
				at = int(at, v22)
			end
		end

		local l24 = a7
		local n27 = #l24

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n27)

		for i25 = 1, n27 do
			local v26 = l24[i25]
			xn += 1
			x[xn] = v26
		end

		return taken(at), x
	end

	@native function rivet_unpack.cells(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local n1 = len // 27

		if len % 27 ~= 0 or n1 > 200 then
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

				local v11 = buffer.readu8(b, at + 26)

				if v11 > 1 then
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
			buffer.writeu8(out, at + 26, v3.kind)
			at += 27
		end

		return taken(at)
	end

	@native function rivet_unpack.steps(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)

		if n1 == nil or n1 > 200 or n1 > len - at then
			return false
		end

		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				if at + 3 > len then
					return false
				end

				local w6 = buffer.readu16(b, at) + buffer.readu8(b, at + 2) * 65536

				if w6 >= 4194304 then
					return false
				end

				local v4 = w6 % 2048
				local v5 = w6 // 2048

				if at + 15 > len then
					return false
				end

				local v7 = vector.create(buffer.readf32(b, at + 3), buffer.readf32(b, at + 7), buffer.readf32(b, at + 11))

				if (v7.X + v7.Y + v7.Z) * 0 ~= 0 then
					return false
				end

				if at + 17 > len then
					return false
				end

				local w13 = buffer.readu16(b, at + 15)

				if w13 >= 51712 then
					return false
				end

				local v8 = w13 % 16
				local v9 = w13 // 16 % 2 == 1
				local v10 = w13 // 32 % 2
				local v11 = w13 // 64 % 101 - 50
				local v12 = w13 // 6464
				at += 17
				local n15
				n15, at = readuint(b, at, len)

				if n15 == nil or n15 > 800 or at + n15 > len then
					return false
				end

				local v14 = buffer.readstring(b, at, n15)
				at += n15

				if (utf8.len(v14) or 201) > 200 then
					return false
				end

				if at + 6 > len then
					return false
				end

				local w19 = buffer.readu32(b, at) + buffer.readu16(b, at + 4) * 4294967296

				if w19 >= 280000000000000 then
					return false
				end

				local v16 = w19 % 1000000
				local v17 = w19 // 1000000 % 1000000
				local v18 = w19 // 1000000000000

				if at + 7 > len then
					return false
				end

				local v20
				local t21 = buffer.readu8(b, at + 6)
				at += 7

				if t21 == 1 then
					local n23
					n23, at = readuint(b, at, len)

					if n23 == nil or n23 > 800 or at + n23 > len then
						return false
					end

					local v22 = buffer.readstring(b, at, n23)
					at += n23

					if (utf8.len(v22) or 201) > 200 then
						return false
					end

					v20 = v22
				elseif t21 ~= 0 then
					return false
				end

				if at + 1 > len then
					return false
				end

				local v24 = buffer.readu8(b, at)

				if v24 < 1 or v24 > 20 then
					return false
				end

				v3 = {x = v4, z = v5, at = v7, face = v8, ready = v9, kind = v10, hp = v11, act = v12, name = v14, far = v16, near = v17, shade = v18, note = v20, level = v24}
			end

			a1[i2] = v3
			at += 1
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	@native function rivet_pack.shown_steps(a1, a2)
		local at = 0
		at = int(at, a1)
		local l1 = a2
		local n4 = #l1

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]

			if at + 17 > room then
				grow(at + 17)
			end

			local p5 = v3.x + v3.z * 2048
			buffer.writeu16(out, at, p5 % 65536)
			buffer.writeu8(out, at + 2, p5 // 65536)
			local p6 = v3.at
			buffer.writef32(out, at + 3, p6.X)
			buffer.writef32(out, at + 7, p6.Y)
			buffer.writef32(out, at + 11, p6.Z)
			buffer.writeu16(out, at + 15, v3.face + (if v3.ready then 16 else 0) + v3.kind * 32 + (v3.hp + 50) * 64 + v3.act * 6464)
			at += 17
			at = str(at, v3.name)

			if at + 6 > room then
				grow(at + 6)
			end

			local p7 = v3.far + v3.near * 1000000 + v3.shade * 1000000000000
			buffer.writeu32(out, at, p7 % 4294967296)
			buffer.writeu16(out, at + 4, p7 // 4294967296)
			at += 6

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

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, v3.level)
			at += 1
		end

		return taken(at)
	end
end

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local function every_(player, rivet_b, rivet_x)
	if type(rivet_b) ~= "buffer" then
		return
	end

	if type(rivet_x) ~= "table" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_xn = 0
	local i
	i, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if i == nil then
		return
	end

	if rivet_at + 8 > rivet_len then
		return
	end

	local n = buffer.readf64(rivet_b, rivet_at)

	if n * 0 ~= 0 then
		return
	end

	rivet_at += 8
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 800 or rivet_at + rivet_n1 > rivet_len then
		return
	end

	local s = buffer.readstring(rivet_b, rivet_at, rivet_n1)
	rivet_at += rivet_n1

	if (utf8.len(s) or 201) > 200 then
		return
	end

	if rivet_at + 1 > rivet_len then
		return
	end

	local rivet_c2 = buffer.readu8(rivet_b, rivet_at)

	if rivet_c2 > 1 then
		return
	end

	local b = rivet_c2 == 1

	if rivet_at + 2 > rivet_len then
		return
	end

	local k = buffer.readu8(rivet_b, rivet_at + 1)

	if k > 1 then
		return
	end

	if rivet_at + 14 > rivet_len then
		return
	end

	local v = vector.create(buffer.readf32(rivet_b, rivet_at + 2), buffer.readf32(rivet_b, rivet_at + 6), buffer.readf32(rivet_b, rivet_at + 10))

	if (v.X + v.Y + v.Z) * 0 ~= 0 then
		return
	end

	if rivet_at + 22 > rivet_len then
		return
	end

	local v2 = Vector2.new(buffer.readf32(rivet_b, rivet_at + 14), buffer.readf32(rivet_b, rivet_at + 18))

	if (v2.X + v2.Y) * 0 ~= 0 then
		return
	end

	if rivet_at + 34 > rivet_len then
		return
	end

	local c = Color3.new(buffer.readf32(rivet_b, rivet_at + 22), buffer.readf32(rivet_b, rivet_at + 26), buffer.readf32(rivet_b, rivet_at + 30))

	if (c.R + c.G + c.B) * 0 ~= 0 then
		return
	end

	if rivet_at + 82 > rivet_len then
		return
	end

	local rivet_c3, rivet_c4, rivet_c5, rivet_c6, rivet_c7, rivet_c8, rivet_c9, rivet_c10, rivet_c11, rivet_c12, rivet_c13, rivet_c14 = buffer.readf32(rivet_b, rivet_at + 34), buffer.readf32(rivet_b, rivet_at + 38), buffer.readf32(rivet_b, rivet_at + 42), buffer.readf32(rivet_b, rivet_at + 46), buffer.readf32(rivet_b, rivet_at + 50), buffer.readf32(rivet_b, rivet_at + 54), buffer.readf32(rivet_b, rivet_at + 58), buffer.readf32(rivet_b, rivet_at + 62), buffer.readf32(rivet_b, rivet_at + 66), buffer.readf32(rivet_b, rivet_at + 70), buffer.readf32(rivet_b, rivet_at + 74), buffer.readf32(rivet_b, rivet_at + 78)

	if (rivet_c3 + rivet_c4 + rivet_c5 + rivet_c6 + rivet_c7 + rivet_c8 + rivet_c9 + rivet_c10 + rivet_c11 + rivet_c12 + rivet_c13 + rivet_c14) * 0 ~= 0 then
		return
	end

	local f = CFrame.new(rivet_c3, rivet_c4, rivet_c5, rivet_c6, rivet_c7, rivet_c8, rivet_c9, rivet_c10, rivet_c11, rivet_c12, rivet_c13, rivet_c14)
	rivet_xn += 1
	local m = rivet_x[rivet_xn]

	if not (typeof(m) == "EnumItem" and m.EnumType == Enum.Material) then
		return
	end

	rivet_xn += 1
	local part = rivet_x[rivet_xn]

	if not (typeof(part) == "Instance" and part:IsA("Part")) then
		return
	end

	rivet_xn += 1
	local spot = rivet_x[rivet_xn]

	if not (typeof(spot) == "Instance" and spot:IsA("Part") and spot:HasTag("Spot")) then
		return
	end

	rivet_xn += 1
	local u = rivet_x[rivet_xn]

	if not (typeof(u) == "UDim2") then
		return
	end

	if rivet_at + 83 > rivet_len then
		return
	end

	local maybe
	local rivet_t15 = buffer.readu8(rivet_b, rivet_at + 82)
	rivet_at += 83

	if rivet_t15 == 1 then
		local rivet_v16
		rivet_v16, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

		if rivet_v16 == nil then
			return
		end

		maybe = rivet_v16
	elseif rivet_t15 ~= 0 then
		return false
	end

	if rivet_at + 1 > rivet_len then
		return
	end

	local none
	local rivet_t17 = buffer.readu8(rivet_b, rivet_at)
	rivet_at += 1

	if rivet_t17 == 1 then
		if rivet_at + 1 > rivet_len then
			return
		end

		local rivet_v18 = buffer.readu8(rivet_b, rivet_at)

		if rivet_v18 > 1 then
			return
		end

		none = rivet_v18
		rivet_at += 1
	elseif rivet_t17 ~= 0 then
		return false
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5] = rivet_r[1], player, rivet_stamp + 1, rivet_b, rivet_x
	rivet_logs:Output("every {i}", { i = i })
end

remote_every.OnServerEvent:Connect(rivet_thread("remote `every`", every_, true, nil, 1))
rivet_said[1] = {"every", rivet_unpack.every, "v", "v", "s", "v", {"Small", "Big"}, "v", "v", "v", "v", "v", "i", "i", "v", "v", {"Small", "Big"}}

local function aim(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 14 then
		return
	end

	local rivet_at = 0
	local k = buffer.readu8(rivet_b, rivet_at)

	if k > 1 then
		return
	end

	local at_X, at_Y, at_Z = buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9)

	if (at_X + at_Y + at_Z) * 0 ~= 0 then
		return
	end

	local rivet_c1 = buffer.readu8(rivet_b, rivet_at + 13)

	if rivet_c1 > 1 then
		return
	end

	local held = rivet_c1 == 1
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	rivet_logs:Output("aim {at.X}", { ["at.X"] = at_X })
end

remote_aim.OnServerEvent:Connect(rivet_thread("remote `aim`", aim, true, nil, 2))
rivet_said[2] = {"aim", rivet_unpack.aim, {"Small", "Big"}, "v", "v"}

local function long(player, text: string)
	rivet_logs:Output("long {string.len(text)}", { ["string.len(text)"] = string.len(text) })
end

remote_long.OnServerEvent:Connect(rivet_thread("remote `long`", function(player, text)
	if not (type(text) == "string" and #text <= 4000 and (utf8.len(text) or 1001) <= 1000) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, text
	long(player, text)
end, true, nil, 3))

rivet_said[3] = {"long", false, "s"}

local function cell(k: number)
	return {a = k % 256, b = k % 256 - 128, c = k % 65536, d = k % 65536 - 32768, e = k % 4294967296, f = k % 4294967296 - 2147483648, at = Vector3.new(k, 1, 2), kind = 1}
end

local function cells(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n1 = rivet_len // 27

	if rivet_len % 27 ~= 0 or rivet_n1 > 200 then
		return
	end

	local list = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		local rivet_v3

		do
			local rivet_v4 = buffer.readu8(rivet_b, rivet_at)
			local rivet_v5 = buffer.readi8(rivet_b, rivet_at + 1)
			local rivet_v6 = buffer.readu16(rivet_b, rivet_at + 2)
			local rivet_v7 = buffer.readi16(rivet_b, rivet_at + 4)
			local rivet_v8 = buffer.readu32(rivet_b, rivet_at + 6)
			local rivet_v9 = buffer.readi32(rivet_b, rivet_at + 10)
			local rivet_v10 = vector.create(buffer.readf32(rivet_b, rivet_at + 14), buffer.readf32(rivet_b, rivet_at + 18), buffer.readf32(rivet_b, rivet_at + 22))

			if (rivet_v10.X + rivet_v10.Y + rivet_v10.Z) * 0 ~= 0 then
				return
			end

			local rivet_v11 = buffer.readu8(rivet_b, rivet_at + 26)

			if rivet_v11 > 1 then
				return
			end

			rivet_v3 = {a = rivet_v4, b = rivet_v5, c = rivet_v6, d = rivet_v7, e = rivet_v8, f = rivet_v9, at = rivet_v10, kind = rivet_v11}
		end

		list[rivet_i2] = rivet_v3
		rivet_at += 27
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 4, rivet_b
	rivet_logs:Output("cells {list.len()}", { ["list.len()"] = #list })
end

remote_cells.OnServerEvent:Connect(rivet_thread("remote `cells`", cells, true, nil, 4))
rivet_said[4] = {"cells", rivet_unpack.cells, "v"}

local function step(k: number)
	return {x = k % 2048, z = k * 7 % 2048, at = Vector3.new(k, 0, 1), face = k % 16, ready = k % 2 == 0, kind = if k % 3 == 0 then 1 else 0, hp = math.clamp(k, -50, 50), act = k % 8, name = `s{k}`, far = k % 1000000, near = k * 3 % 1000000, shade = k % 280, note = nil, level = math.clamp(k, 1, 20)}
end

@native local function steps(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	if rivet_n1 == nil or rivet_n1 > 200 or rivet_n1 > rivet_len - rivet_at then
		return
	end

	local list = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		local rivet_v3

		do
			if rivet_at + 3 > rivet_len then
				return
			end

			local rivet_w6 = buffer.readu16(rivet_b, rivet_at) + buffer.readu8(rivet_b, rivet_at + 2) * 65536

			if rivet_w6 >= 4194304 then
				return
			end

			local rivet_v4 = rivet_w6 % 2048
			local rivet_v5 = rivet_w6 // 2048

			if rivet_at + 15 > rivet_len then
				return
			end

			local rivet_v7 = vector.create(buffer.readf32(rivet_b, rivet_at + 3), buffer.readf32(rivet_b, rivet_at + 7), buffer.readf32(rivet_b, rivet_at + 11))

			if (rivet_v7.X + rivet_v7.Y + rivet_v7.Z) * 0 ~= 0 then
				return
			end

			if rivet_at + 17 > rivet_len then
				return
			end

			local rivet_w13 = buffer.readu16(rivet_b, rivet_at + 15)

			if rivet_w13 >= 51712 then
				return
			end

			local rivet_v8 = rivet_w13 % 16
			local rivet_v9 = rivet_w13 // 16 % 2 == 1
			local rivet_v10 = rivet_w13 // 32 % 2
			local rivet_v11 = rivet_w13 // 64 % 101 - 50
			local rivet_v12 = rivet_w13 // 6464
			rivet_at += 17
			local rivet_n15
			rivet_n15, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

			if rivet_n15 == nil or rivet_n15 > 800 or rivet_at + rivet_n15 > rivet_len then
				return
			end

			local rivet_v14 = buffer.readstring(rivet_b, rivet_at, rivet_n15)
			rivet_at += rivet_n15

			if (utf8.len(rivet_v14) or 201) > 200 then
				return
			end

			if rivet_at + 6 > rivet_len then
				return
			end

			local rivet_w19 = buffer.readu32(rivet_b, rivet_at) + buffer.readu16(rivet_b, rivet_at + 4) * 4294967296

			if rivet_w19 >= 280000000000000 then
				return
			end

			local rivet_v16 = rivet_w19 % 1000000
			local rivet_v17 = rivet_w19 // 1000000 % 1000000
			local rivet_v18 = rivet_w19 // 1000000000000

			if rivet_at + 7 > rivet_len then
				return
			end

			local rivet_v20
			local rivet_t21 = buffer.readu8(rivet_b, rivet_at + 6)
			rivet_at += 7

			if rivet_t21 == 1 then
				local rivet_n23
				rivet_n23, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

				if rivet_n23 == nil or rivet_n23 > 800 or rivet_at + rivet_n23 > rivet_len then
					return
				end

				local rivet_v22 = buffer.readstring(rivet_b, rivet_at, rivet_n23)
				rivet_at += rivet_n23

				if (utf8.len(rivet_v22) or 201) > 200 then
					return
				end

				rivet_v20 = rivet_v22
			elseif rivet_t21 ~= 0 then
				return false
			end

			if rivet_at + 1 > rivet_len then
				return
			end

			local rivet_v24 = buffer.readu8(rivet_b, rivet_at)

			if rivet_v24 < 1 or rivet_v24 > 20 then
				return
			end

			rivet_v3 = {x = rivet_v4, z = rivet_v5, at = rivet_v7, face = rivet_v8, ready = rivet_v9, kind = rivet_v10, hp = rivet_v11, act = rivet_v12, name = rivet_v14, far = rivet_v16, near = rivet_v17, shade = rivet_v18, note = rivet_v20, level = rivet_v24}
		end

		list[rivet_i2] = rivet_v3
		rivet_at += 1
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 5, rivet_b

	for _, s: {any} in list do
		rivet_logs:Output("steps {s.name} {s.z} {s.at.X} {s.face} {s.near} {s.note ?? \"-\"}", { ["s.name"] = s.name, ["s.z"] = s.z, ["s.at.X"] = s.at.X, ["s.face"] = s.face, ["s.near"] = s.near, ["s.note ?? \"-\""] = s.note or "-" })
	end
end

remote_steps.OnServerEvent:Connect(rivet_thread("remote `steps`", steps, true, nil, 5))
rivet_said[5] = {"steps", rivet_unpack.steps, "v"}

Players.PlayerAdded:Connect(rivet_thread("`on` at wire.rivet:108", function(player)
	remote_shown_cells:FireClient(player, rivet_pack.shown_cells(1, {cell(7), cell(-9)}))
	remote_shown_steps:FireClient(player, rivet_pack.shown_steps(1, {step(7), step(-9), step(123456789)}))
end, true))

return nil
