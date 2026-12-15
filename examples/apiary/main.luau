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
	local map, files, shift = "1 0 916 268 920 0 997 17 998 18 1001 19 1002 18 1003 20 1004 18 1005 21 1006 18 1007 22 1008 18 1009 17 1011 26 1012 27 1016 28 1017 27 1019 29 1020 27 1021 30 1022 27 1023 26 1025 34 1026 35 1030 36 1031 35 1033 37 1034 35 1035 38 1036 35 1037 34 1039 43 1040 44 1044 45 1045 44 1047 46 1048 44 1049 47 1050 44 1051 43 1053 52 1054 53 1055 54 1058 57 1059 54 1061 61 1062 62 1063 61 1065 86 1066 87 1067 88 1068 89 1069 90 1070 91 1071 92 1072 93 1073 94 1074 103 1076 106 1077 107 1078 108 1079 109 1080 110 1081 111 1082 112 1083 113 1084 114 1086 115 1087 116 1089 117 1090 118 1091 119 1092 120 1093 121 1094 122 1095 116 1099 126 1100 127 1101 126 1103 131 1104 132 1105 133 1107 134 1110 137 1111 138 1112 139 1115 143 1116 144 1117 145 1119 147 1120 148 1121 149 1123 151 1124 152 1125 153 1129 157 1130 153 1132 161 1133 162 1139 163 1140 165 1144 166 1146 167 1147 168 1148 169 1149 170 1150 171 1151 172 1152 166 1155 175 1157 176 1158 177 1159 178 1160 179 1161 180 1162 181 1163 182 1164 175 1167 185 1169 186 1170 187 1171 188 1172 189 1173 190 1174 191 1175 192 1176 185 1180 165 1182 196 1183 197 1184 198 1185 199 1186 200 1187 201 1190 204 1191 201 1193 235 1196 237 1197 238 1198 239 1199 240 1203 244 1204 240 1206 247 1207 248 1209 249 1212 252 1213 253 1234 265 1237 272 1238 273 1244 274 1245 275 1247 277 1250 278 1253 281 1254 282 1256 283 1258 284 1260 286 1261 287 1274 289 1275 290 1279 294 1280 295 1283 338 1284 339 1290 340 1296 341 1297 342 1298 344 1301 345 1302 346 1304 347 1305 348 1308 351 1314 352 1317 354 1318 355 1321 358 1322 359 1324 360 1327 387 1328 388 1329 389 1332 392 1334 394 1335 395 1336 396 1341 402 1342 403 1343 404 1347 427 1348 428 1350 430 1351 431 1354 434 1355 435 1361 436 1362 437 1364 438 1368 442 1369 443 1375 444 1377 445 1380 454 1381 455 1387 456 1388 457 1389 458 1390 459 1392 460 1395 462 1396 463 1401 465 1402 466 1405 469 1406 470 1408 472 1409 473 1413 477 1416 479 1417 480 1418 481 1422 486 1423 487 1424 488 1428 493 1429 494 1430 495 1432 497 1433 498 1440 506 1441 507 1444 685 1445 0", {"rules.rivet", 0, "look.rivet", 85, "world.rivet", 94, "events.rivet", 205, "board.rivet", 222, "hive.rivet", 254, "bees.rivet", 323, "meadow.rivet", 381, "rivet/note.rivet", 406, "purse.rivet", 420, "quests.rivet", 446, "screen.rivet", 542, "main.rivet", 682}, debug.info(1, "l") - 15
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
local remote_input_Bee_gather = Instance.new("RemoteEvent")
remote_input_Bee_gather.Name = "input Bee.gather"
remote_input_Bee_gather.Parent = rivet_remotes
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

local input_Bee = rivet_heard({
	{ "gather", "Bool", "presses", remote_input_Bee_gather },
})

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
