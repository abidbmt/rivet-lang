--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from answers.av at -O1. Edit the Anvil file, not this one.
local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local anvil_thread, anvil_ring, anvil_stamp, anvil_said

do
	local map, files, shift = "1 0 509 12 511 14 512 15 513 16 516 19 517 20 518 21 521 24 523 26 524 27 527 30 528 27 530 14 547 33 548 34 549 35 550 34 552 33 564 38 565 40 566 38 568 39 592 43 593 44 594 45 597 48 598 45 600 43 617 51 618 52 619 53 620 52 622 51 638 0", {"answers.av", 0}, debug.info(1, "l") - 12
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
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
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
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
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

local Opening_Rewarded = table.freeze({"Rewarded"})
local anvil_remotes = Instance.new("Folder")
anvil_remotes.Name = "AnvilRemotes"
local remote_open_chest = Instance.new("RemoteEvent")
remote_open_chest.Name = "open_chest"
remote_open_chest.Parent = anvil_remotes
local remote_offers = Instance.new("RemoteEvent")
remote_offers.Name = "offers"
remote_offers.Parent = anvil_remotes
local remote_ping = Instance.new("RemoteEvent")
remote_ping.Name = "ping"
remote_ping.Parent = anvil_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = anvil_remotes
local remote_later = Instance.new("RemoteEvent")
remote_later.Name = "later"
remote_later.Parent = anvil_remotes
local remote_heard = Instance.new("RemoteEvent")
remote_heard.Name = "heard"
remote_heard.Parent = anvil_remotes
local anvil_reply = Instance.new("RemoteEvent")
anvil_reply.Name = "anvil reply"
anvil_reply.Parent = anvil_remotes
anvil_remotes.Parent = game:GetService("ReplicatedStorage")

local function anvil_answer(player: Player, n: number, ok: boolean?, value: any?)
	if player.Parent ~= nil then
		anvil_reply:FireClient(player, n, ok, value)
	end
end

local function anvil_unanswered(player: Player, n: any)
	if type(n) == "number" then
		anvil_answer(player, n, false)
	end
end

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

local remote_ping_limit = anvil_limit(1)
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

	function anvil_unpack.ping(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function anvil_pack.heard(a1, a2)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Rewarded" then 0 elseif c1 == "Wait" then 1 else 2)
		at += 1

		if c1 == "Wait" then
			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, a1[2])
		elseif c1 == "Refused" then
			at = str(at, a1[2])
		end

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a2)
		return taken(at)
	end
end

local opened: number = 0

local function open_chest(player, name: string)
	if name == "locked" then
		return {"Refused", "locked"}
	end

	if name == "broken" then
		local parts: {any} = {}
		print(parts[3] or anvil_past_end(parts, 3))
	end

	opened += 1

	if opened > 1 then
		return {"Wait", 5}
	end

	return Opening_Rewarded
end

remote_open_chest.OnServerEvent:Connect(anvil_thread("remote `open_chest`", function(player, anvil_n, name)
	if type(anvil_n) ~= "number" then
		return
	end

	if not (type(name) == "string" and #name <= 800 and (utf8.len(name) or 201) <= 200) then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 1, name
	anvil_answer(player, anvil_n, true, open_chest(player, name))
end, true, anvil_unanswered, 1))

anvil_said[1] = {"open_chest", false, "s"}

local function offers(player)
	remote_heard:FireClient(player, anvil_pack.heard({"Wait", 3}, 2))
	return {{item = "Sword", price = 10}, {item = "Shield", price = 7}}
end

remote_offers.OnServerEvent:Connect(anvil_thread("remote `offers`", function(player, anvil_n)
	if type(anvil_n) ~= "number" then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 2
	anvil_answer(player, anvil_n, true, offers(player))
end, true, anvil_unanswered, 2))

anvil_said[2] = {"offers", false}

local function ping(player, count: number)
	return count + 1
end

remote_ping.OnServerEvent:Connect(anvil_thread("remote `ping`", function(player, anvil_n, anvil_b)
	if type(anvil_n) ~= "number" then
		return
	end

	if not remote_ping_limit(player) then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_ok, count = anvil_unpack.ping(anvil_b)

	if not anvil_ok then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 3, anvil_b
	anvil_answer(player, anvil_n, true, ping(player, count))
end, true, anvil_unanswered, 3))

anvil_said[3] = {"ping", anvil_unpack.ping, "v"}

local function buy(player, item: string)
	if item == "Speed" then
		return true, "Success!"
	end

	return false, "Need 20 coins!"
end

remote_buy.OnServerEvent:Connect(anvil_thread("remote `buy`", function(player, anvil_n, item)
	if type(anvil_n) ~= "number" then
		return
	end

	if not (type(item) == "string" and #item <= 800 and (utf8.len(item) or 201) <= 200) then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 4, item
	anvil_answer(player, anvil_n, true, {buy(player, item)})
end, true, anvil_unanswered, 4))

anvil_said[4] = {"buy", false, "s"}

local function later(player, seconds: number)
	task.wait(seconds)
	return if seconds > 1 then nil else "waited"
end

remote_later.OnServerEvent:Connect(anvil_thread("remote `later`", function(player, anvil_n, seconds)
	if type(anvil_n) ~= "number" then
		return
	end

	if not (type(seconds) == "number" and seconds * 0 == 0) then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 5, seconds
	anvil_answer(player, anvil_n, true, later(player, seconds))
end, nil, anvil_unanswered, 5))

anvil_said[5] = {"later", false, "v"}
return nil
