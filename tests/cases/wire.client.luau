--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from wire.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 508 31 509 32 511 31 514 35 516 36 523 37 527 38 528 39 529 40 533 0", {"wire.rivet", 0}, debug.info(1, "l") - 7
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
local rivet_tags = game:GetService("CollectionService")
local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end
	i:AddTag(tag)
	return i
end
local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end
	return nil
end
local function rivet_tagged(tag: string, class: string): { any }
	local out = {}
	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end
	return out
end
local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end
			local seen = setmetatable({}, { __mode = "k" })
			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end
			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)
			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)
			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end
			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_every = rivet_remotes:WaitForChild("every")
local remote_aim = rivet_remotes:WaitForChild("aim")
local remote_long = rivet_remotes:WaitForChild("long")
local remote_show = rivet_remotes:WaitForChild("show")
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
	local cases_Kind = {Small = 0, Big = 1}
	local names_Kind = {"Small", "Big"}
	function rivet_pack.every(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15)
		local at = 0
		local x, xn = {}, 0
		at = int(at, a1)
		buffer.writef64(out, at, a2)
		at += 8
		at = str(at, a3)
		if at + 101 > room then
			grow(at + 101)
		end
		buffer.writeu8(out, at, if a4 then 1 else 0)
		at += 1
		buffer.writeu8(out, at, cases_Kind[a5])
		at += 1
		buffer.writef32(out, at + 0, a6.X)
		buffer.writef32(out, at + 4, a6.Y)
		buffer.writef32(out, at + 8, a6.Z)
		at += 12
		buffer.writef32(out, at + 0, a7.X)
		buffer.writef32(out, at + 4, a7.Y)
		at += 8
		buffer.writef32(out, at + 0, a8.R)
		buffer.writef32(out, at + 4, a8.G)
		buffer.writef32(out, at + 8, a8.B)
		at += 12
		do
			local c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12 = a9:GetComponents()
			buffer.writef32(out, at + 0, c1)
			buffer.writef32(out, at + 4, c2)
			buffer.writef32(out, at + 8, c3)
			buffer.writef32(out, at + 12, c4)
			buffer.writef32(out, at + 16, c5)
			buffer.writef32(out, at + 20, c6)
			buffer.writef32(out, at + 24, c7)
			buffer.writef32(out, at + 28, c8)
			buffer.writef32(out, at + 32, c9)
			buffer.writef32(out, at + 36, c10)
			buffer.writef32(out, at + 40, c11)
			buffer.writef32(out, at + 44, c12)
		end
		at += 48
		xn += 1
		x[xn] = a10
		xn += 1
		x[xn] = a11
		xn += 1
		x[xn] = a12
		xn += 1
		x[xn] = a13
		if a14 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = int(at, a14)
		end
		if a15 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			buffer.writeu8(out, at, cases_Kind[a15])
			at += 1
		end
		return taken(at), x
	end
	function rivet_pack.aim(a1, a2, a3)
		local out, at = buffer.create(14), 0
		buffer.writeu8(out, at, cases_Kind[a1])
		at += 1
		buffer.writef32(out, at + 0, a2.X)
		buffer.writef32(out, at + 4, a2.Y)
		buffer.writef32(out, at + 8, a2.Z)
		at += 12
		buffer.writeu8(out, at, if a3 then 1 else 0)
		at += 1
		return out
	end
	function rivet_unpack.show(b, x)
		local len, at = buffer.len(b), 0
		local xn = 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)
		for i2 = 1, n1 do
			local v3
			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6 = names_Kind[buffer.readu8(b, at) + 1]
				at += 1
				local v7
				v7, at = readint(b, at, len)
				local v8 = Vector3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				at += 12
				local v9
				local t10 = buffer.readu8(b, at)
				at += 1
				if t10 == 1 then
					local n12
					n12, at = readuint(b, at, len)
					local v11 = buffer.readstring(b, at, n12)
					at += n12
					v9 = v11
				end
				v3 = {name = v4, kind = v6, score = v7, at = v8, note = v9}
			end
			a1[i2] = v3
		end
		local n13
		n13, at = readuint(b, at, len)
		local a2 = {}
		for _ = 1, n13 do
			local n16
			n16, at = readuint(b, at, len)
			local k14 = buffer.readstring(b, at, n16)
			at += n16
			local v15
			v15, at = readint(b, at, len)
			a2[k14] = v15
		end
		local n17
		n17, at = readuint(b, at, len)
		local a3 = {}
		for _ = 1, n17 do
			local k18 = names_Kind[buffer.readu8(b, at) + 1]
			at += 1
			local v19 = buffer.readf64(b, at)
			at += 8
			a3[k18] = v19
		end
		local a4
		do
			local n21
			n21, at = readuint(b, at, len)
			local v20 = buffer.readstring(b, at, n21)
			at += n21
			local v22 = names_Kind[buffer.readu8(b, at) + 1]
			at += 1
			local v23
			v23, at = readint(b, at, len)
			local v24 = Vector3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
			at += 12
			local v25
			local t26 = buffer.readu8(b, at)
			at += 1
			if t26 == 1 then
				local n28
				n28, at = readuint(b, at, len)
				local v27 = buffer.readstring(b, at, n28)
				at += n28
				v25 = v27
			end
			a4 = {name = v20, kind = v22, score = v23, at = v24, note = v25}
		end
		local a5
		local t29 = buffer.readu8(b, at)
		at += 1
		if t29 == 1 then
			local v30
			do
				local n32
				n32, at = readuint(b, at, len)
				local v31 = buffer.readstring(b, at, n32)
				at += n32
				local v33 = names_Kind[buffer.readu8(b, at) + 1]
				at += 1
				local v34
				v34, at = readint(b, at, len)
				local v35 = Vector3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				at += 12
				local v36
				local t37 = buffer.readu8(b, at)
				at += 1
				if t37 == 1 then
					local n39
					n39, at = readuint(b, at, len)
					local v38 = buffer.readstring(b, at, n39)
					at += n39
					v36 = v38
				end
				v30 = {name = v31, kind = v33, score = v34, at = v35, note = v36}
			end
			a5 = v30
		end
		local n40
		n40, at = readuint(b, at, len)
		local a6 = table.create(n40)
		for i41 = 1, n40 do
			local n43
			n43, at = readuint(b, at, len)
			local v42 = table.create(n43)
			for i44 = 1, n43 do
				local v45
				v45, at = readint(b, at, len)
				v42[i44] = v45
			end
			a6[i41] = v42
		end
		local n46
		n46, at = readuint(b, at, len)
		local a7 = table.create(n46)
		for i47 = 1, n46 do
			xn += 1
			local v48 = x[xn]
			a7[i47] = v48
		end
		return a1, a2, a3, a4, a5, a6, a7
	end
end
local function show(rows: {any}, counts: {any}, by_kind: {any}, first: {any}, last: {any}?, grid: {any}, parts: {any})
	print(`show {#rows}`)
end
remote_show.OnClientEvent:Connect(rivet_thread("remote `show`", function(...)
	show(rivet_unpack.show(...))
end, true))
do
	local function _1()
		local part = workspace:FindFirstChild("Spot")
		if part ~= nil and not part:IsA("Part") then
			part = nil
		end
		if part == nil then
			return
		end
		local spot = rivet_as_tag(part, "Spot", "Part")
		if spot == nil then
			return
		end
		remote_every:FireServer(rivet_pack.every(1, 0.5, "a", true, "Big", Vector3.new(1, 2, 3), Vector2.new(1, 2), Color3.new(1, 0, 0), CFrame.new(1, 2, 3), Enum.Material.Neon, part, spot, UDim2.new(0, 1, 0, 2), nil, "Small"))
		remote_long:FireServer("hello")
		remote_aim:FireServer(rivet_pack.aim("Small", Vector3.new(1, 2, 3), true))
	end
	_1()
end
return nil
