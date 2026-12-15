--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_trace

do
	local map, files, shift = "1 0 895 268 899 0 976 17 977 18 980 19 981 18 982 20 983 18 984 21 985 18 986 22 987 18 988 17 990 26 991 27 995 28 996 27 998 29 999 27 1000 30 1001 27 1002 26 1004 34 1005 35 1009 36 1010 35 1012 37 1013 35 1014 38 1015 35 1016 34 1018 43 1019 44 1023 45 1024 44 1026 46 1027 44 1028 47 1029 44 1030 43 1032 52 1033 53 1034 54 1037 57 1038 54 1040 61 1041 62 1042 61 1044 86 1045 87 1046 88 1047 89 1048 90 1049 91 1050 92 1051 93 1052 94 1053 103 1055 106 1056 107 1057 108 1058 109 1059 110 1060 111 1061 112 1062 113 1063 114 1065 116 1066 117 1068 118 1069 119 1070 120 1071 121 1072 122 1073 123 1074 117 1078 107 1079 127 1080 107 1082 131 1083 132 1084 133 1086 134 1089 137 1090 138 1091 139 1094 143 1095 144 1096 145 1098 147 1099 148 1100 149 1102 151 1103 152 1104 153 1108 157 1109 153 1111 161 1112 162 1118 163 1119 165 1123 166 1125 167 1126 168 1127 169 1128 170 1129 171 1130 172 1131 166 1134 175 1136 176 1137 177 1138 178 1139 179 1140 180 1141 181 1142 182 1143 175 1146 185 1148 186 1149 187 1150 188 1151 189 1152 190 1153 191 1154 192 1155 185 1159 165 1161 196 1162 197 1163 198 1164 199 1165 200 1166 201 1169 204 1170 201 1172 235 1175 237 1176 238 1177 239 1178 240 1182 244 1183 240 1185 247 1186 248 1188 249 1191 252 1192 253 1213 265 1216 272 1217 273 1223 274 1224 275 1226 277 1229 278 1232 281 1233 282 1235 283 1237 284 1239 286 1240 287 1253 289 1254 290 1258 294 1259 295 1262 338 1263 339 1269 340 1275 341 1276 342 1277 344 1280 345 1281 346 1283 347 1284 348 1287 351 1293 352 1296 354 1297 355 1300 358 1301 359 1303 360 1306 387 1307 388 1308 389 1311 392 1313 394 1314 395 1315 396 1320 402 1321 403 1322 404 1326 427 1327 428 1329 430 1330 431 1333 434 1334 435 1340 436 1341 437 1343 438 1347 442 1348 443 1354 444 1356 445 1359 454 1360 455 1366 456 1367 457 1368 458 1369 459 1371 460 1374 462 1375 463 1380 465 1381 466 1384 469 1385 470 1387 472 1388 473 1392 477 1395 479 1396 480 1397 481 1401 486 1402 487 1403 488 1407 493 1408 494 1409 495 1411 497 1412 498 1419 506 1420 507 1423 685 1424 0", {"rules.rivet", 0, "look.rivet", 85, "world.rivet", 94, "events.rivet", 205, "board.rivet", 222, "hive.rivet", 254, "bees.rivet", 323, "meadow.rivet", 381, "rivet/note.rivet", 406, "purse.rivet", 420, "quests.rivet", 446, "screen.rivet", 542, "main.rivet", 682}, debug.info(1, "l") - 15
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

	rivet_trace = trace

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

local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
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
	if not life.live then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	rivet_tied += 1

	if type(item) == "thread" then
		life.threads[item] = rivet_tied
	else
		life.items[item] = rivet_tied
	end

	return item
end

local function rivet_life_end(life: any)
	if not life.live then
		return
	end

	life.live = false

	if life.watch ~= nil then
		life.watch:Disconnect()
	end

	if life.within ~= nil then
		life.within.items[life] = nil
	end

	local ending = {}

	for item, n in life.items do
		table.insert(ending, { n, item })
	end

	for thread, n in life.threads do
		table.insert(ending, { n, thread })
	end

	table.sort(ending, function(a, b)
		return a[1] > b[1]
	end)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			life.items[f] = nil
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ live = true, items = {}, threads = setmetatable({}, { __mode = "k" }) }, rivet_lives)

	if getmetatable(within) == rivet_lives then
		life.within = within
		rivet_tie(life, within)
	elseif within ~= nil then
		life.watch = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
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

local function rivet_Flower_nectar(i: Instance): any
	local v = i:GetAttribute("nectar")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 3
end

local function rivet_Flower_most(i: Instance): any
	local v = i:GetAttribute("most")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 3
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
local Quest_Jar = table.freeze({"Jar"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_synced_hive = Instance.new("RemoteEvent")
remote_synced_hive.Name = "synced_hive"
remote_synced_hive.Parent = rivet_remotes
local remote_input_Bee = Instance.new("RemoteEvent")
remote_input_Bee.Name = "input Bee"
remote_input_Bee.Parent = rivet_remotes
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

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.coins)
			at = int(at, v3.pouch)
			at = str(at, v3.quest)

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.done)
			at = int(at, v3.goal)
		end

		return taken(at)
	end

	function rivet_pack.synced_hive(a1)
		local at = 0
		at = int(at, a1.nectar)
		at = int(at, a1.jars)
		return taken(at)
	end
end

local function rivet_heard(remote: RemoteEvent, names: { string }, kinds: { string })
	local heard = { states = {}, remote = remote, kinds = kinds }

	local signals = {}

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

	for i, n in names do
		signals[i] = { Pressed = event(), Released = event(), StateChanged = event() }
		heard[n] = signals[i]
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	local function fresh()
		local t = {}

		for i, n in names do
			t[n] = rest[kinds[i]]
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	remote.OnServerEvent:Connect(function(player, i, v)
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1

		if c[2] > 60 then
			return
		end

		local kind = type(i) == "number" and kinds[i]

		if not kind then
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

		local n = names[i]

		if state[n] == v then
			return
		end

		state[n] = v

		local s = signals[i]

		if kind == "Bool" then
			if v then
				s.Pressed.fire(player)
			else
				s.Released.fire(player)
			end
		end

		s.StateChanged.fire(player, v)
	end)

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Bee = rivet_heard(remote_input_Bee, {"gather"}, {"Bool"})
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string })
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Share = rivet_per_player(function()
	return {nectar = 0}
end, { "nectar" })

rivet_per_player_start()
local rivet_events = {}
rivet_events.__index = rivet_events
local rivet_hearing = {}
rivet_hearing.__index = rivet_hearing

local function rivet_event(): any
	return setmetatable({ list = {} }, rivet_events)
end

local function rivet_fire(event: any, ...: any)
	local list = event.list

	for i = 1, #list do
		local node = list[i]
		local f = node.f

		if f then
			local ok, message = xpcall(f, rivet_trace, ...)

			if not ok then
				task.spawn(rivet_thread(node.started, error), message, 0)
			end
		end
	end
end

local function rivet_event_on(event: any, started: string, f: any): any
	local list = table.clone(event.list)
	local node = setmetatable({ f = f, started = started, event = event }, rivet_hearing)
	table.insert(list, node)
	event.list = list
	return node
end

-- Ends a handler: a call going over the list now skips it.
function rivet_hearing.Disconnect(node: any)
	if not node.f then
		return
	end

	node.f = false
	local event = node.event
	local list = table.clone(event.list)
	table.remove(list, table.find(list, node))
	event.list = list
end

rivet_events.Connect = rivet_event_on

function rivet_events.ConnectThread(event: any, f: any): any
	return rivet_event_on(event, "", function(...)
		task.spawn(f, ...)
	end)
end

local function rivet_wait_event(event: any): ...any
	local thread = coroutine.running()
	local node

	node = rivet_event_on(event, "`await`", function(...)
		node:Disconnect()

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

local joined = rivet_event()
local gathered = rivet_event()
local brought = rivet_event()
local honey_made = rivet_event()
local quest_done = rivet_event()

local function quest_at(n: number)
	local _1 = n % 4

	if _1 == 0 then
		return {"Gather", 6}
	elseif _1 == 1 then
		return {"Bring", 12}
	elseif _1 == 2 then
		return Quest_Jar
	else
		return {"Gather", 18}
	end
end

local function reward(quest: {any})
	local _2 = quest[1]

	if _2 == "Gather" then
		local count = quest[2]
		return count * 2
	elseif _2 == "Bring" then
		local count = quest[2]
		return count * 3
	else
		return 25
	end
end

local function describe(quest: {any})
	local _3 = quest[1]

	if _3 == "Gather" then
		local count = quest[2]
		return `Gather {count} nectar`
	elseif _3 == "Bring" then
		local count = quest[2]
		return `Bring {count} nectar to the hive`
	else
		return "Help make a jar of honey"
	end
end

local function goal(quest: {any})
	local _4 = quest[1]

	if _4 == "Gather" then
		local count = quest[2]
		return count
	elseif _4 == "Bring" then
		local count = quest[2]
		return count
	else
		return 1
	end
end

local function share(mine_: number, all: number, jars: number)
	if all == 0 then
		return 0
	end

	return mine_ * 30 * jars // all
end

local function take(held: number, nectar: number)
	return math.max(0, math.min(nectar, 6 - held))
end

local GRASS: Color3 = Color3.fromRGB(96, 150, 70)
local STEM: Color3 = Color3.fromRGB(60, 120, 50)
local WAX: Color3 = Color3.fromRGB(232, 176, 52)
local WILTED: Color3 = Color3.fromRGB(128, 104, 74)
local PETALS: {any} = {Color3.fromRGB(240, 96, 140), Color3.fromRGB(250, 220, 90), Color3.fromRGB(170, 120, 240), Color3.fromRGB(250, 250, 250)}
local PANEL: Color3 = Color3.fromRGB(40, 30, 14)
local LIGHT: Color3 = Color3.fromRGB(252, 244, 226)
local DIM: Color3 = Color3.fromRGB(196, 176, 140)
local HONEY: Color3 = Color3.fromRGB(255, 190, 40)
local HIVE_AT: vector = Vector3.new(0, 0, 0)

@native local function plant(at: vector, most: number, colour: Color3, meadow)
	local bloom_ = Instance.new("Part")
	bloom_.Name = "Flower"
	bloom_.Shape = Enum.PartType.Ball
	bloom_.Size = Vector3.new(1.4 + most * 0.4, 1.4 + most * 0.4, 1.4 + most * 0.4)
	bloom_.Position = at + Vector3.new(0, 3, 0)
	bloom_.Color = colour
	bloom_.Material = Enum.Material.SmoothPlastic
	bloom_.Anchored = true

	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Stem"
			_5.Size = Vector3.new(0.3, 3, 0.3)
			_5.Position = at + Vector3.new(0, 1.5, 0)
			_5.Color = STEM
			_5.Anchored = true
			_5.CanCollide = false
			_5.Parent = bloom_
		end
	end

	bloom_.Parent = meadow
	return rivet_tag(bloom_, "Flower", "nectar", most, "most", most)
end

@native local function bloom(flower)
	flower:SetAttribute("nectar", rivet_Flower_most(flower))
	local _6 = 1 + rivet_Flower_most(flower) % rivet_nonzero(#PETALS, "%")
	flower.Color = PETALS[_6] or rivet_past_end(PETALS, _6)
	flower.Transparency = 0
end

local function wilt(flower)
	flower.Color = WILTED
	flower.Transparency = 0.3
end

@native local function nearest_flower(at: vector, reach: number)
	local best = nil
	local studs: number = reach

	for _, flower in rivet_tagged("Flower", "Part") do
		local gap: vector = flower.Position - at
		local away: number = vector.magnitude(Vector3.new(gap.X, 0, gap.Z))

		if rivet_Flower_nectar(flower) > 0 and away <= studs then
			best = flower
			studs = away
		end
	end

	return best
end

@native local function build_meadow()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 13
	local meadow = Instance.new("Folder")
	meadow.Name = "Meadow"

	do
		do
			local _7 = Instance.new("Part")
			_7.Name = "Grass"
			_7.Size = Vector3.new(220, 2, 220)
			_7.CFrame = CFrame.new(0, -1, 0)
			_7.Color = GRASS
			_7.Material = Enum.Material.Grass
			_7.Anchored = true
			_7.Parent = meadow
		end

		do
			local _8 = Instance.new("SpawnLocation")
			_8.Name = "Start"
			_8.Size = Vector3.new(8, 1, 8)
			_8.CFrame = CFrame.new(0, 0.5, 16)
			_8.Color = WAX
			_8.Material = Enum.Material.SmoothPlastic
			_8.Anchored = true
			_8.Neutral = true
			_8.Parent = meadow
		end

		do
			local _9 = Instance.new("Part")
			_9.Name = "Hive"
			_9.Shape = Enum.PartType.Cylinder
			_9.Size = Vector3.new(8, 9, 9)
			_9.CFrame = CFrame.new(HIVE_AT + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_9.Color = WAX
			_9.Material = Enum.Material.SmoothPlastic
			_9.Anchored = true
			_9.Parent = meadow
		end
	end

	meadow.Parent = workspace

	for i = 0, 23 do
		local turn: number = math.rad(i * 15 + 4)
		local most: number = 1 + i % 3
		local far: number = 26 + i % 4 * 11
		local flower = plant(Vector3.new(math.cos(turn) * far, 0, math.sin(turn) * far), most, PETALS[1], meadow)
		bloom(flower)
	end

	return meadow
end

local board: {any} = {}
rivet_syncs[1] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

@native local function row_of(player)
	for _, row: {any} in board do
		if row.name == player.Name then
			return row
		end
	end

	return nil
end

Players.PlayerAdded:Connect(rivet_thread("`on` at board.rivet:25", function(player)
	table.insert(board, {name = player.Name, coins = 0, pouch = 0, quest = "", done = 0, goal = 0})
	rivet_synced(1)
	rivet_fire(joined, player)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at board.rivet:30", @native function(player)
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

	rivet_synced(1)
end, true))

local hive: {any} = {nectar = 0, jars = 0}
rivet_syncs[2] = rivet_sync(function() return hive end, function(v) remote_synced_hive:FireAllClients(rivet_pack.synced_hive(v)) end, function(p, v) remote_synced_hive:FireClient(p, rivet_pack.synced_hive(v)) end)

brought:Connect("`on` at hive.rivet:18", @native function(player, nectar: number)
	local share_: {any} = Share.of[player]

	if share_ == nil then
		return
	end

	share_.nectar += nectar
	hive.nectar += nectar
	rivet_synced(2)
	local hive_nectar: number = hive.nectar

	if hive_nectar < 30 then
		return
	end

	local jars: number = hive_nectar // 30
	hive.nectar = hive_nectar % 30
	rivet_synced(2)
	hive.jars += jars
	rivet_synced(2)
	local paid: {any} = {}

	for _, bee in Players:GetPlayers() do
		local given: number
		local it_: {any}? = Share.of[bee]

		if it_ ~= nil then
			given = it_.nectar
		else
			given = nil
		end

		if given == nil then
			given = 0
		end

		if given > 0 then
			paid[bee] = given
		end
	end

	rivet_reset(Share)
	rivet_fire(honey_made, jars, paid)
end)

input_Bee.gather.Pressed:Connect(rivet_thread("`on` at bees.rivet:15", function(player)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	local at: vector = rivet_child_sure(body, "HumanoidRootPart").Position
	local gap: vector = at - HIVE_AT
	local row_pouch: number = row.pouch

	if row_pouch > 0 and vector.magnitude(Vector3.new(gap.X, 0, gap.Z)) <= 12 then
		local nectar: number = row_pouch
		row.pouch = 0
		rivet_synced(1)
		rivet_fire(brought, player, nectar)
		return
	end

	local flower = nearest_flower(at, 8)

	if flower == nil then
		return
	end

	local flower_nectar: number = rivet_Flower_nectar(flower)
	local sip: number = take(row.pouch, flower_nectar)

	if sip == 0 then
		return
	end

	flower:SetAttribute("nectar", flower_nectar - sip)
	row.pouch += sip
	rivet_synced(1)
	rivet_fire(gathered, player, flower, sip)
end, true))

gathered:Connect("`on` at meadow.rivet:6", function(_, flower)
	if rivet_Flower_nectar(flower) > 0 then
		return
	end

	wilt(flower)

	rivet_until(task.delay(20, rivet_thread("`after` at meadow.rivet:13", function()
		if rivet_Flower_nectar(flower) == 0 then
			bloom(flower)
		end
	end, true)), flower)
end)

honey_made:Connect("`on` at meadow.rivet:21", @native function()
	for _, flower in rivet_tagged("Flower", "Part") do
		bloom(flower)
	end
end)

honey_made:Connect("`on` at purse.rivet:7", @native function(jars: number, shares: {any})
	local all: number = 0

	for _, nectar: number in shares do
		all += nectar
	end

	for player, nectar: number in table.clone(shares) do
		local row: {any} = row_of(player)

		if row == nil then
			continue
		end

		local coins: number = share(nectar, all, jars)
		row.coins += coins
		rivet_synced(1)
		remote_tell:FireClient(player, `Honey! +{coins} coins`)
	end
end)

quest_done:Connect("`on` at purse.rivet:22", function(player, quest: {any})
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	row.coins += reward(quest)
	rivet_synced(1)
	remote_tell:FireClient(player, `{describe(quest)}: +{reward(quest)} coins`)
end)

local function ask(player, n: number)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local quest: {any} = quest_at(n)
	local life = rivet_life(player)
	row.quest = describe(quest)
	row.done = 0
	rivet_synced(1)
	row.goal = goal(quest)
	rivet_synced(1)

	local function count(by: number)
		local row_goal: number = row.goal
		local row_done: number = math.min(row_goal, row.done + by)
		row.done = row_done
		rivet_synced(1)

		if row_done < row_goal then
			return
		end

		rivet_life_end(life)
		rivet_fire(quest_done, player, quest)

		rivet_until(task.delay(2, rivet_thread("`after` at quests.rivet:26", function()
			ask(player, n + 1)
		end, true)), player)
	end

	local _13 = quest[1]

	if _13 == "Gather" then
		rivet_tie(gathered:Connect("`on` at quests.rivet:33", function(who, _, nectar: number)
			if who == player then
				count(nectar)
			end
		end), life)
	elseif _13 == "Bring" then
		rivet_tie(brought:Connect("`on` at quests.rivet:40", function(who, nectar: number)
			if who == player then
				count(nectar)
			end
		end), life)
	else
		task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at quests.rivet:47", @native function()
			while true do
				local _, shares: {any} = rivet_wait_event(honey_made)

				if shares[player] ~= nil then
					count(1)
				end
			end
		end)), life))
	end
end

joined:Connect("`on` at quests.rivet:60", function(player)
	ask(player, 0)
end)

build_meadow()
return nil
