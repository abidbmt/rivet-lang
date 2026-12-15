--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 994 8 995 15 996 16 997 15 998 17 999 15 1000 18 1001 15 1002 8 1005 23 1006 24 1007 23 1008 25 1009 23 1010 26 1011 23 1012 8 1014 32 1015 33 1016 32 1018 45 1019 46 1020 47 1021 48 1022 49 1023 50 1024 51 1025 52 1026 53 1027 54 1029 59 1030 60 1034 61 1036 62 1037 63 1038 64 1039 65 1040 66 1041 67 1042 68 1043 61 1046 71 1048 72 1049 73 1050 74 1051 75 1052 76 1053 77 1054 78 1055 71 1059 60 1060 71 1062 84 1063 85 1069 86 1070 87 1071 88 1072 89 1073 91 1077 92 1079 93 1080 94 1081 95 1082 96 1083 97 1084 98 1085 92 1088 101 1090 102 1091 103 1092 104 1093 105 1094 106 1095 107 1096 108 1097 101 1100 111 1102 112 1103 113 1104 114 1108 117 1110 118 1112 120 1114 121 1115 122 1116 123 1117 124 1118 125 1119 126 1120 127 1121 120 1127 91 1131 136 1132 137 1133 138 1134 137 1135 139 1136 137 1137 140 1138 137 1139 136 1141 151 1143 154 1144 155 1145 156 1146 157 1147 158 1148 159 1149 160 1150 161 1151 162 1152 163 1153 164 1155 166 1156 167 1165 155 1166 170 1169 175 1170 176 1171 177 1173 179 1174 180 1176 182 1177 183 1178 184 1182 188 1183 189 1186 192 1187 193 1188 194 1189 193 1191 198 1192 199 1193 200 1194 201 1196 202 1197 203 1201 207 1202 208 1203 209 1207 210 1208 209 1209 211 1210 209 1211 212 1212 209 1214 215 1215 216 1220 263 1222 264 1225 266 1226 267 1237 266 1239 270 1240 271 1244 274 1245 275 1266 278 1267 279 1268 280 1271 283 1277 284 1297 285 1303 286 1304 287 1306 288 1309 291 1310 292 1316 293 1320 297 1321 298 1323 300 1324 301 1341 302 1345 306 1352 302 1354 310 1355 311 1356 312 1357 313 1358 314 1362 317 1364 318 1366 319 1367 320 1369 321 1374 326 1375 327 1401 326 1403 330 1404 331 1421 330 1423 397 1424 398 1425 397 1427 407 1428 408 1429 409 1430 410 1433 411 1436 414 1439 411 1441 419 1442 420 1443 421 1446 420 1448 425 1449 426 1450 425 1452 599 1453 600 1454 601 1456 0", {"rules.rivet", 0, "look.rivet", 44, "meadow.rivet", 54, "flies.rivet", 131, "rivet/note.rivet", 219, "round.rivet", 233, "rivet/time.rivet", 395, "screen.rivet", 427, "main.rivet", 594}, debug.info(1, "l") - 11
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
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local function rivet_every(seconds: number, turn: () -> (), ...): () -> ()
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`, 2)
	end

	return function()
		local start, n = os.clock(), 1

		while true do
			task.wait(start + n * seconds - os.clock())
			local ok, message = pcall(turn)

			if not ok then
				task.spawn(error, message, 0)
			end

			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local rivet_owned = setmetatable({}, { __mode = "k" })

local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag

		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil

			for _, connection in bag.connections do
				connection:Disconnect()
			end

			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end

	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end

	return item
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

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}
local rivet_in_heard = {}

local function rivet_in_run(h: any, player: Player)
	if h.live and h.stays[player] == nil then
		local stay = rivet_life()
		h.stays[player] = stay
		task.spawn(h.f, player, stay)
	end
end

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)

	for _, h in table.clone(rivet_in_heard) do
		rivet_in_run(h, player)
	end
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end

	for _, h in table.clone(rivet_in_heard) do
		local stay = h.stays[player]

		if stay ~= nil then
			h.stays[player] = nil
			rivet_life_end(stay)
		end
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
end

local function rivet_game_entered(): any
	return {
		Connect = function(_, f)
			local h = { f = f, stays = {}, live = true }
			table.insert(rivet_in_heard, h)

			for _, player in table.clone(rivet_in_list) do
				rivet_in_run(h, player)
			end

			return {
				Disconnect = function()
					if not h.live then
						return
					end

					h.live = false
					local i = table.find(rivet_in_heard, h)

					if i ~= nil then
						table.remove(rivet_in_heard, i)
					end

					for player, stay in h.stays do
						h.stays[player] = nil
						rivet_life_end(stay)
					end
				end,
			}
		end,
	}
end

local function rivet_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not rivet_same(v, b[k]) then
			return false
		end
	end

	for k in b do
		if a[k] == nil then
			return false
		end
	end

	return true
end

local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false

local function rivet_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end

	return out
end

local function rivet_sync_send()
	rivet_sync_going = false

	for s in rivet_sync_due do
		local v = s.get()

		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(rivet_sync_due)
end

local function rivet_synced(i: number)
	local s = rivet_syncs[i]

	if s == nil then
		return
	end

	rivet_sync_due[s] = true

	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end

local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()) }
	local first = rivet_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local Stage_Catching = table.freeze({"Catching"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_input_Net_swing = Instance.new("RemoteEvent")
remote_input_Net_swing.Name = "input Net.swing"
remote_input_Net_swing.Parent = rivet_remotes
local remote_input_Net_jar = Instance.new("RemoteEvent")
remote_input_Net_jar.Name = "input Net.jar"
remote_input_Net_jar.Parent = rivet_remotes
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

	function rivet_pack.synced_round(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, if c1 == "Catching" then 0 else 1)
		at += 1

		if c1 == "Resting" then
			if at + 1 > room then
				grow(at + 1)
			end

			if a1.stage[2] == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a1.stage[2])
			end
		end

		if at + 8 > room then
			grow(at + 8)
		end

		buffer.writef64(out, at, a1.ends)
		at += 8
		return taken(at)
	end

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 17 > room then
				grow(at + 17)
			end

			at = int(at, v3.caught)
			buffer.writeu8(out, at, v3.jar)
			at += 1
		end

		return taken(at)
	end
end

local function rivet_heard(actions: { any })
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	local function allowed(player): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60
	end

	for _, a in actions do
		local n, kind, hears, remote = a[1], a[2], a[3], a[4]

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player) then
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player) then
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh()
				heard.states[player] = state
			end

			if state[n] == v then
				return
			end

			state[n] = v

			if kind == "Bool" then
				if v then
					s.Pressed.fire(player)
				else
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Net = rivet_heard({
	{ "swing", "Bool", "presses", remote_input_Net_swing },
	{ "jar", "Bool", "presses", remote_input_Net_jar },
})

local function Glow_next_jar(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 2
	else
		return 0
	end
end

local function Glow_name(self: number)
	if self == 0 then
		return "amber"
	elseif self == 1 then
		return "green"
	else
		return "blue"
	end
end

local function points(fly: number, jar_: number)
	return if fly == jar_ then 2 else 1
end

local GRASS: Color3 = Color3.fromRGB(34, 52, 40)
local BARK: Color3 = Color3.fromRGB(58, 44, 36)
local LEAF: Color3 = Color3.fromRGB(28, 64, 44)
local STONE: Color3 = Color3.fromRGB(86, 90, 98)
local AMBER: Color3 = Color3.fromRGB(255, 186, 70)
local GREEN: Color3 = Color3.fromRGB(150, 255, 120)
local BLUE: Color3 = Color3.fromRGB(110, 190, 255)
local PANEL: Color3 = Color3.fromRGB(14, 18, 30)
local LIGHT: Color3 = Color3.fromRGB(236, 238, 246)
local DIM: Color3 = Color3.fromRGB(150, 156, 176)

local function tree(at: vector, high: number)
	local model = Instance.new("Model")
	model.Name = "Tree"

	do
		do
			local _1 = Instance.new("Part")
			_1.Name = "Trunk"
			_1.Shape = Enum.PartType.Cylinder
			_1.Size = Vector3.new(high, 2, 2)
			_1.CFrame = CFrame.new(at + Vector3.new(0, high / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_1.Color = BARK
			_1.Material = Enum.Material.Wood
			_1.Anchored = true
			_1.Parent = model
		end

		do
			local _2 = Instance.new("Part")
			_2.Name = "Crown"
			_2.Shape = Enum.PartType.Ball
			_2.Size = Vector3.new(high, high, high)
			_2.Position = at + Vector3.new(0, high, 0)
			_2.Color = LEAF
			_2.Material = Enum.Material.Grass
			_2.Anchored = true
			_2.Parent = model
		end
	end

	return model
end

local function build_meadow()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 0.5
	Lighting.Brightness = 0.6
	Lighting.Ambient = Color3.fromRGB(40, 46, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(54, 60, 90)
	local folder = Instance.new("Folder")
	folder.Name = "Meadow"

	do
		do
			local _3 = Instance.new("Part")
			_3.Name = "Grass"
			_3.Size = Vector3.new(160, 2, 160)
			_3.CFrame = CFrame.new(0, -1, 0)
			_3.Color = GRASS
			_3.Material = Enum.Material.Grass
			_3.Anchored = true
			_3.Parent = folder
		end

		do
			local _4 = Instance.new("SpawnLocation")
			_4.Name = "Start"
			_4.Size = Vector3.new(8, 1, 8)
			_4.CFrame = CFrame.new(0, 0.5, 0)
			_4.Color = STONE
			_4.Material = Enum.Material.Slate
			_4.Anchored = true
			_4.Neutral = true
			_4.Parent = folder
		end

		do
			for i = 0, 11 do
				local turn: number = math.rad(i * 30)
				local at: vector = Vector3.new(math.cos(turn) * 68, 0, math.sin(turn) * 68)
				tree(at, 14 + i % 3 * 4).Parent = folder
			end
		end

		do
			for i = 0, 4 do
				local turn: number = math.rad(i * 72 + 20)

				do
					local _5 = Instance.new("Part")
					_5.Name = "Stone"
					_5.Shape = Enum.PartType.Ball
					_5.Size = Vector3.new(5, 3, 5)
					_5.Position = Vector3.new(math.cos(turn) * 30, 0.6, math.sin(turn) * 30)
					_5.Color = STONE
					_5.Material = Enum.Material.Slate
					_5.Anchored = true
					_5.Parent = folder
				end
			end
		end
	end

	folder.Parent = workspace
	return folder
end

local function color_of(glow: number)
	if glow == 0 then
		return AMBER
	elseif glow == 1 then
		return GREEN
	else
		return BLUE
	end
end

local flies: {any} = {}

local function let_fly(glow: number, at: vector)
	local part = Instance.new("Part")
	part.Name = "Firefly"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.7, 0.7, 0.7)
	part.Position = at
	part.Color = color_of(glow)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false

	do
		do
			local _6 = Instance.new("PointLight")
			_6.Color = color_of(glow)
			_6.Range = 10
			_6.Brightness = 2
			_6.Parent = part
		end
	end

	part.Parent = workspace
	table.insert(flies, {part = part, glow = glow, home = at, phase = math.random() * 6})
end

@native local function catch_near(at: vector)
	local best_: number = 0
	local studs: number = 9

	for i: number, fly: {any} in flies do
		local away: number = vector.magnitude(fly.part.Position - at)

		if away <= studs then
			best_ = i
			studs = away
		end
	end

	if best_ == 0 then
		return nil
	end

	local fly: {any} = rivet_list_remove(flies, best_)
	fly.part:Destroy()
	return fly.glow
end

local function swarm(meadow)
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at flies.rivet:68", @native function(dt: number)
		for _, fly: {any} in flies do
			local fly_phase: number = fly.phase + dt
			fly.phase = fly_phase
			local t: number = fly_phase
			fly.part.Position = fly.home + Vector3.new(math.sin(t * 0.7) * 3, math.sin(t * 1.3) * 1.2, math.cos(t * 0.5) * 3)
		end
	end, true)), meadow)

	task.spawn(rivet_until(coroutine.create(rivet_every(1, rivet_thread("`every` at flies.rivet:76", function()
		if #flies < 30 then
			local glow: number
			local _7 = math.random(1, 3)

			if _7 == 1 then
				glow = 0
			elseif _7 == 2 then
				glow = 1
			else
				glow = 2
			end

			local half: number = 54
			let_fly(glow, Vector3.new(math.random(-54, 54), math.random(3, 7), math.random(-54, 54)))
		end
	end, true))), meadow))
end

local round: {any} = {stage = Stage_Catching, ends = workspace:GetServerTimeNow()}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

local function row_of(player)
	local _8 = board
	local _9 = nil

	for _, row: {any} in _8 do
		if row.name == player.Name then
			_9 = row
			break
		end
	end

	return _9
end

rivet_game_entered():Connect(rivet_thread("`on` at round.rivet:37", function(player)
	table.insert(board, {name = player.Name, caught = 0, jar = 0})
	rivet_synced(2)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:41", @native function(player)
	do
		local _10 = board
		local _11 = 0

		for _12 = 1, #_10 do
			local row = _10[_12]

			if row.name ~= player.Name then
				_11 += 1
				_10[_11] = row
			end
		end

		for _12 = #_10, _11 + 1, -1 do
			_10[_12] = nil
		end
	end

	rivet_synced(2)
end, true))

input_Net.swing.Pressed:Connect(rivet_thread("`on` at round.rivet:45", function(player)
	if round.stage ~= Stage_Catching then
		return
	end

	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local at: vector
	local it__
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		it__ = rivet_child_sure(it_, "HumanoidRootPart")
	else
		it__ = nil
	end

	if it__ ~= nil then
		at = it__.Position
	else
		at = nil
	end

	if at == nil then
		return
	end

	local glow: number = catch_near(at)

	if glow == nil then
		return
	end

	local got: number = points(glow, row.jar)
	row.caught += got
	rivet_synced(2)
	remote_tell:FireClient(player, if got == 2 then "A " .. Glow_name(glow) .. " one, in its own jar: 2" else "A " .. Glow_name(glow) .. " one: 1")
end, true))

input_Net.jar.Pressed:Connect(rivet_thread("`on` at round.rivet:58", function(player)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	row.jar = Glow_next_jar(row.jar)
	rivet_synced(2)
end, true))

@native local function best()
	local top: {any}? = nil

	for _, row: {any} in board do
		local _13 = row.caught
		local _15
		local it___: {any}? = top

		if it___ ~= nil then
			_15 = it___.caught
		else
			_15 = nil
		end

		local _14 = _15

		if _14 == nil then
			_14 = 0
		end

		if _13 > _14 then
			top = row
		end
	end

	local it____: {any}? = top

	if it____ ~= nil then
		return it____.name
	else
		return nil
	end
end

local function rounds()
	task.spawn(rivet_thread("`spawn` at round.rivet:78", @native function()
		while true do
			for _, row: {any} in board do
				row.caught = 0
				rivet_synced(2)
			end

			round.stage = Stage_Catching
			rivet_synced(1)
			round.ends = workspace:GetServerTimeNow() + 90
			rivet_synced(1)
			task.wait(90)
			round.stage = {"Resting", best()}
			rivet_synced(1)
			task.wait(8)
		end
	end))
end

local function caught_by(name: string)
	local _17
	local _18 = board
	local _19 = nil

	for _, row: {any} in _18 do
		if row.name == name then
			_19 = row
			break
		end
	end

	local it_____: {any}? = _19

	if it_____ ~= nil then
		_17 = it_____.caught
	else
		_17 = nil
	end

	local _16 = _17

	if _16 == nil then
		_16 = -1
	end

	return _16
end

local function jar_of(name: string)
	local _20 = board
	local _21 = nil

	for _, row: {any} in _20 do
		if row.name == name then
			_21 = row
			break
		end
	end

	local it______: {any}? = _21

	if it______ ~= nil then
		return it______.jar
	else
		return nil
	end
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale_: number = 10 ^ places
		local _22 = math.floor(math.max(seconds, 0) * scale_ + 1e-6)
		if _22 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _22
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale_), ticks % scale_)
	end

	local _23 = math.floor(math.max(seconds, 0) + 1e-6)
	if _23 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_23)
end

@native local function clock_to(ends: number, places: number)
	local scale_: number = 10 ^ places
	local _24 = math.ceil((ends - workspace:GetServerTimeNow()) * scale_ - 1e-6)
	if _24 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_24 / scale_, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local meadow = build_meadow()
swarm(meadow)
rounds()

return {
	["rules"] = {
		points = points,
		Glow = {
			Amber = 0,
			Green = 1,
			Blue = 2,
			next_jar = Glow_next_jar,
			name = Glow_name,
		},
	},
	["meadow"] = {
		build_meadow = build_meadow,
	},
	["flies"] = {
		color_of = color_of,
		let_fly = let_fly,
		catch_near = catch_near,
		swarm = swarm,
	},
	["round"] = {
		rounds = rounds,
	},
}
