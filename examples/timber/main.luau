--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1075 69 1076 70 1077 69 1079 74 1080 75 1081 74 1083 79 1084 80 1085 79 1087 84 1088 85 1089 84 1091 89 1092 90 1093 91 1094 92 1095 91 1097 114 1098 115 1099 116 1100 117 1101 118 1102 119 1103 120 1104 121 1105 122 1106 123 1107 139 1109 142 1110 143 1111 145 1112 146 1113 147 1114 148 1115 149 1116 150 1117 151 1118 152 1120 153 1121 154 1123 155 1124 156 1125 157 1126 158 1127 159 1128 160 1129 161 1130 162 1131 154 1135 166 1136 167 1137 166 1139 171 1140 172 1141 173 1143 175 1144 176 1145 177 1147 179 1148 180 1149 181 1153 185 1154 181 1156 189 1157 190 1158 191 1160 193 1161 194 1163 196 1164 197 1165 198 1169 202 1170 198 1172 207 1173 208 1174 209 1175 211 1178 212 1181 215 1182 216 1183 217 1189 218 1190 219 1191 220 1197 222 1198 223 1199 224 1200 225 1201 226 1202 227 1205 230 1206 231 1210 236 1211 237 1217 238 1218 240 1222 241 1224 242 1225 243 1226 244 1227 245 1228 246 1229 247 1230 241 1233 250 1235 251 1236 252 1237 253 1238 254 1239 255 1240 256 1241 257 1242 250 1245 260 1246 261 1247 262 1248 263 1249 264 1250 265 1251 266 1253 267 1254 268 1256 269 1257 270 1258 271 1259 272 1260 273 1261 274 1262 275 1263 276 1264 268 1268 260 1271 240 1272 281 1273 240 1275 285 1276 286 1277 287 1280 290 1281 291 1284 294 1285 295 1286 296 1287 297 1288 298 1292 330 1294 331 1296 354 1297 355 1299 357 1300 358 1301 359 1302 360 1306 364 1307 360 1309 367 1310 368 1312 369 1315 372 1316 373 1335 374 1348 375 1351 378 1352 379 1358 380 1364 382 1365 383 1368 386 1369 387 1370 388 1372 390 1373 391 1379 392 1383 398 1384 399 1385 400 1386 401 1387 402 1388 403 1389 404 1393 405 1394 406 1395 407 1396 408 1397 409 1398 410 1399 411 1401 413 1402 414 1405 417 1406 418 1407 419 1408 420 1409 421 1410 423 1417 424 1420 427 1421 428 1422 429 1423 430 1428 436 1429 437 1431 438 1433 440 1434 441 1435 442 1441 443 1443 444 1444 445 1447 448 1453 449 1454 450 1456 451 1458 452 1459 453 1460 454 1463 457 1464 458 1470 459 1476 461 1479 462 1481 464 1487 465 1491 470 1492 471 1494 473 1495 474 1498 475 1502 479 1509 475 1511 484 1512 485 1514 487 1515 488 1516 489 1517 490 1519 491 1523 494 1524 495 1526 496 1529 498 1530 499 1531 500 1535 503 1536 504 1543 507 1545 508 1548 510 1549 511 1550 512 1557 518 1558 519 1559 520 1560 521 1564 525 1565 521 1567 528 1568 529 1569 530 1570 531 1571 532 1572 533 1573 534 1574 535 1575 538 1576 529 1578 802 1579 803 1580 0", {"assets.rivet", 0, "rules.rivet", 55, "look.rivet", 113, "forest.rivet", 123, "round.rivet", 300, "screen.rivet", 635, "main.rivet", 798}, debug.info(1, "l") - 10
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

local function rivet_Tree_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Tree_hits(i: Instance): any
	local v = i:GetAttribute("hits")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Log_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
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
local Stage_Chopping = table.freeze({"Chopping"})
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
local remote_input_Net = Instance.new("RemoteEvent")
remote_input_Net.Name = "input Net"
remote_input_Net.Parent = rivet_remotes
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
		buffer.writeu8(out, at, if c1 == "Chopping" then 0 else 1)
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

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a1.seconds)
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

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.score)
			at = int(at, v3.logs)
		end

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

local input_Net = rivet_heard(remote_input_Net, {"chop", "lift"}, {"Bool", "Bool"})

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
		end

		held[item] = v
	end

	return v
end

local RIVET_MOVES = {
	idle = { "idle", "Animation1" },
	walk = { "walk", "WalkAnim" },
	run = { "run", "RunAnim" },
	jump = { "jump", "JumpAnim" },
	fall = { "fall", "FallAnim" },
	climb = { "climb", "ClimbAnim" },
	swim = { "swim", "Swim" },
	swim_idle = { "swimidle", "SwimIdle" },
	sit = { "sit", "SitAnim" },
}

local rivet_moving = setmetatable({}, { __mode = "k" })

local function rivet_moves_apply(rig: Instance, m: any)
	local animate = rig:FindFirstChild("Animate")

	if animate == nil then
		return
	end

	if m.own == nil then
		m.own, m.shown = {}, {}

		for move, at in RIVET_MOVES do
			local value = animate:FindFirstChild(at[1])

			if value ~= nil then
				local kept = {}

				for _, a in value:GetChildren() do
					if a:IsA("Animation") then
						table.insert(kept, a:Clone())
					end
				end

				m.own[move] = kept
			end
		end
	end

	for move, at in RIVET_MOVES do
		local value = animate:FindFirstChild(at[1])

		if value == nil then
			continue
		end

		local want = nil

		for i = #m.sets, 1, -1 do
			want = m.sets[i].set[move]

			if want ~= nil then
				break
			end
		end

		if m.shown[move] == want then
			continue
		end

		m.shown[move] = want

		for _, a in value:GetChildren() do
			if a:IsA("Animation") then
				a:Destroy()
			end
		end

		if want ~= nil then
			local a = rivet_template(want):Clone()
			a.Name = at[2]
			a.Parent = value
		else
			for _, a in m.own[move] or {} do
				a:Clone().Parent = value
			end
		end
	end
end

local function rivet_animate(set: any, rig: Instance): any
	if rig:IsA("Humanoid") then
		rig = rig.Parent :: Instance
	end

	local m = rivet_moving[rig]

	if m == nil then
		m = { sets = {} }
		rivet_moving[rig] = m

		rig.ChildAdded:Connect(function(c)
			if c.Name == "Animate" then
				m.own = nil
				rivet_moves_apply(rig, m)
			end
		end)
	end

	for i, e in m.sets do
		if e.set == set then
			table.remove(m.sets, i)
			break
		end
	end

	local entry = { set = set }

	function entry.Disconnect()
		local i = table.find(m.sets, entry)

		if i ~= nil then
			table.remove(m.sets, i)
			rivet_moves_apply(rig, m)
		end
	end

	table.insert(m.sets, entry)
	rivet_moves_apply(rig, m)
	return entry
end

local function rivet_animates(set: any, rig: Instance): boolean
	if rig:IsA("Humanoid") then
		rig = rig.Parent :: Instance
	end

	local m = rivet_moving[rig]

	if m == nil then
		return false
	end

	for _, e in m.sets do
		if e.set == set then
			return true
		end
	end

	return false
end

local asset_Axe = {
	chop = { name = "chop", class = "Animation", id = "rbxassetid://522635514", props = { Priority = Enum.AnimationPriority.Action } },
	swish = { name = "swish", class = "Sound", id = "rbxassetid://9120972444", props = { Volume = 0.6, RollOffMaxDistance = 60 } },
}

local asset_Load = {
	hold = { name = "hold", class = "Animation", id = "rbxassetid://507768375", props = { Priority = Enum.AnimationPriority.Action, Looped = true } },
	drop = { name = "drop", class = "Sound", id = "rbxassetid://9120871244", props = { Volume = 0.8, RollOffMaxDistance = 80 } },
}

local asset_Heavy = {
	walk = { name = "walk", class = "Animation", id = "rbxassetid://616168032", props = {} },
	run = { name = "run", class = "Animation", id = "rbxassetid://616163682", props = {} },
	idle = { name = "idle", class = "Animation", id = "rbxassetid://616158929", props = {} },
}

local asset_Wood = {
	thunk = { name = "thunk", class = "Sound", id = "rbxassetid://9120811299", props = { Volume = 0.9, RollOffMaxDistance = 90 } },
	creak = { name = "creak", class = "Sound", id = "rbxassetid://9125407239", props = { Volume = 0.8, RollOffMaxDistance = 120 } },
	crash = { name = "crash", class = "Sound", id = "rbxassetid://9120262423", props = { Volume = 1, RollOffMaxDistance = 160 } },
}

local asset_Mill = {
	saw = { name = "saw", class = "Sound", id = "rbxassetid://9114769979", props = { Volume = 0.7, RollOffMaxDistance = 100 } },
}

local function height_of(size: number)
	return 6 + size * 5
end

local function hits_for(size: number)
	return size + 2
end

local function points(size: number)
	return size * size
end

local function ready(last: number, now: number)
	return now - last >= 0.7
end

local function clock(seconds: number)
	local rest: number = seconds % 60
	local pad: string = if rest < 10 then "0" else ""
	return `{seconds // 60}:{pad}{rest}`
end

local MOSS: Color3 = Color3.fromRGB(70, 104, 56)
local BARK: Color3 = Color3.fromRGB(104, 72, 48)
local CUT: Color3 = Color3.fromRGB(196, 160, 112)
local LEAF: Color3 = Color3.fromRGB(46, 112, 58)
local PLANK: Color3 = Color3.fromRGB(150, 110, 70)
local IRON: Color3 = Color3.fromRGB(90, 94, 102)
local PANEL: Color3 = Color3.fromRGB(28, 24, 20)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 228)
local DIM: Color3 = Color3.fromRGB(176, 166, 150)
local GOLD: Color3 = Color3.fromRGB(255, 204, 92)
local MILL_AT: vector = Vector3.new(0, 0, 0)

@native local function plant(at: vector, size: number, forest)
	local high: number = height_of(size)
	local trunk = Instance.new("Part")
	trunk.Name = "Tree"
	trunk.Shape = Enum.PartType.Cylinder
	trunk.Size = Vector3.new(high, 1 + size * 0.6, 1 + size * 0.6)
	trunk.CFrame = CFrame.new(at + Vector3.new(0, high / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	trunk.Color = BARK
	trunk.Material = Enum.Material.Wood
	trunk.Anchored = true

	do
		do
			local _1 = Instance.new("Part")
			_1.Name = "Crown"
			_1.Shape = Enum.PartType.Ball
			_1.Size = Vector3.new(high * 0.7, high * 0.7, high * 0.7)
			_1.Position = at + Vector3.new(0, high, 0)
			_1.Color = LEAF
			_1.Material = Enum.Material.Grass
			_1.Anchored = true
			_1.CanCollide = false
			_1.Parent = trunk
		end
	end

	trunk.Parent = forest
	return rivet_tag(trunk, "Tree", "size", size)
end

@native local function nearest_tree(at: vector, reach: number)
	local best_ = nil
	local studs: number = reach

	for _, tree in rivet_tagged("Tree", "Part") do
		local gap: vector = tree.Position - at
		local away: number = vector.magnitude(Vector3.new(gap.X, 0, gap.Z)) - tree.Size.Y / 2

		if away <= studs then
			best_ = tree
			studs = away
		end
	end

	return best_
end

@native local function nearest_log(at: vector, reach: number)
	local best_ = nil
	local studs: number = reach

	for _, log in rivet_tagged("Log", "Part") do
		local away: number = vector.magnitude(log.Position - at)

		if log.Anchored and away <= studs then
			best_ = log
			studs = away
		end
	end

	return best_
end

local function strike(tree)
	tree:SetAttribute("hits", rivet_Tree_hits(tree) + 1)
	rivet_asset(asset_Wood.thunk, tree):Play()
	local tree_size: number = rivet_Tree_size(tree)

	if rivet_Tree_hits(tree) < hits_for(tree_size) then
		return
	end

	local size: number = tree_size
	local at: vector = tree.Position - Vector3.new(0, tree.Size.X / 2, 0)
	local forest = tree.Parent

	if forest == nil then
		return
	end

	tree:RemoveTag("Tree")
	rivet_asset(asset_Wood.creak, tree):Play()
	local it = tree:FindFirstChild("Crown")

	if it ~= nil then
		it:Destroy()
	end

	rivet_until(task.delay(0.8, rivet_thread("`after` at forest.rivet:99", function()
		tree.CFrame = CFrame.new(at + Vector3.new(tree.Size.X / 2 + 1, tree.Size.Y / 2, 0))
		tree.Color = CUT
		tree.Name = "Log"
		rivet_asset(asset_Wood.crash, tree):Play()
		rivet_tag(tree, "Log", "size", size)
	end, true)), tree)

	rivet_until(task.delay(20, rivet_thread("`after` at forest.rivet:107", function()
		plant(at, size, forest)
	end, true)), forest)
end

local function build_forest()
	local it_ = workspace:FindFirstChild("Baseplate")

	if it_ ~= nil then
		it_:Destroy()
	end

	Lighting.ClockTime = 9.5
	local forest = Instance.new("Folder")
	forest.Name = "Forest"

	do
		do
			local _2 = Instance.new("Part")
			_2.Name = "Moss"
			_2.Size = Vector3.new(200, 2, 200)
			_2.CFrame = CFrame.new(0, -1, 0)
			_2.Color = MOSS
			_2.Material = Enum.Material.Grass
			_2.Anchored = true
			_2.Parent = forest
		end

		do
			local _3 = Instance.new("SpawnLocation")
			_3.Name = "Start"
			_3.Size = Vector3.new(8, 1, 8)
			_3.CFrame = CFrame.new(0, 0.5, 18)
			_3.Color = PLANK
			_3.Material = Enum.Material.WoodPlanks
			_3.Anchored = true
			_3.Neutral = true
			_3.Parent = forest
		end

		local part_ = Instance.new("Part")
		part_.Name = "Mill"
		part_.Size = Vector3.new(14, 1, 10)
		part_.Position = MILL_AT + Vector3.new(0, 0.5, 0)
		part_.Color = PLANK
		part_.Material = Enum.Material.WoodPlanks
		part_.Anchored = true

		do
			do
				local _4 = Instance.new("Part")
				_4.Name = "Blade"
				_4.Shape = Enum.PartType.Cylinder
				_4.Size = Vector3.new(0.4, 6, 6)
				_4.Position = MILL_AT + Vector3.new(0, 3, 0)
				_4.Color = IRON
				_4.Material = Enum.Material.Metal
				_4.Anchored = true
				_4.CanCollide = false
				_4.Parent = part_
			end
		end

		part_.Parent = forest
	end

	forest.Parent = workspace
	return forest
end

@native local function grow(forest)
	for _, log in rivet_tagged("Log", "Part") do
		log:Destroy()
	end

	for _, tree in rivet_tagged("Tree", "Part") do
		tree:Destroy()
	end

	for i = 0, 17 do
		local turn: number = math.rad(i * 20 + 7)
		local size: number = 1 + i % 3
		local far: number = 28 + size * 14
		plant(Vector3.new(math.cos(turn) * far, 0, math.sin(turn) * far), size, forest)
	end
end

local round: {any} = {stage = Stage_Chopping, seconds = 120}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)
local cutters: {any} = {}
local mill = nil

@native local function row_of(player)
	for _, row: {any} in board do
		if row.name == player.Name then
			return row
		end
	end

	return nil
end

Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:67", function(player)
	table.insert(board, {name = player.Name, score = 0, logs = 0})
	rivet_synced(2)
	cutters[player] = {swung = -100, log = nil, carrying = nil}
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:72", @native function(player)
	do
		local _5 = board
		local _6 = 0

		for _7 = 1, #_5 do
			local row = _5[_7]

			if row.name ~= player.Name then
				_6 += 1
				_5[_6] = row
			end
		end

		for _7 = #_5, _6 + 1, -1 do
			_5[_7] = nil
		end
	end

	rivet_synced(2)
	local it___
	local it__: {any}? = cutters[player]

	if it__ ~= nil then
		it___ = it__.carrying
	else
		it___ = nil
	end

	if it___ ~= nil then
		rivet_life_end(it___)
	end

	cutters[player] = nil
end, true))

input_Net.chop.Pressed:Connect(rivet_thread("`on` at round.rivet:78", function(player)
	local cutter: {any} = cutters[player]

	if cutter == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	if round.stage ~= Stage_Chopping or cutter.carrying ~= nil or not ready(cutter.swung, os.clock()) then
		return
	end

	cutter.swung = os.clock()
	rivet_asset(asset_Axe.chop, body):Play()
	rivet_asset(asset_Axe.swish, body):Play()

	rivet_until(task.delay(0.25, rivet_thread("`after` at round.rivet:90", function()
		local tree = nearest_tree(rivet_child_sure(body, "HumanoidRootPart").Position, 8)

		if tree == nil then
			return
		end

		strike(tree)
	end, true)), body)
end, true))

local function lift(player, cutter: {any}, body, log)
	local root = rivet_child_sure(body, "HumanoidRootPart")
	log.Anchored = false
	log.CanCollide = false
	log.Massless = true
	log.CFrame = root.CFrame * CFrame.new(0, 1.2, -1.5) * CFrame.Angles(0, math.rad(90), 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = log
	weld.Parent = log
	local carrying = rivet_life(body)
	cutter.log = log
	cutter.carrying = carrying
	local hold = rivet_asset(asset_Load.hold, body)
	hold:Play()
	rivet_tie(rivet_animate(asset_Heavy, body), carrying)
	rivet_child_sure(body, "Humanoid").WalkSpeed = 9

	rivet_tie(log.Destroying:Connect(rivet_thread("`on` at round.rivet:113", function()
		rivet_life_end(carrying)
	end, true)), carrying)

	carrying:Connect(rivet_thread("`on` at round.rivet:117", function()
		weld:Destroy()
		hold:Stop()
		cutter.log = nil
		cutter.carrying = nil
		local humanoid = body:FindFirstChild("Humanoid")

		if humanoid ~= nil and not humanoid:IsA("Humanoid") then
			humanoid = nil
		end

		if humanoid ~= nil then
			humanoid.WalkSpeed = 16
		end

		if log.Parent ~= nil then
			log.Anchored = true
			log.CanCollide = true
			log.CFrame = CFrame.new(log.Position.X, log.Size.Y / 2, log.Position.Z)
		end
	end, true))
end

local function put_down(player, cutter: {any}, body, log)
	local body_HumanoidRootPart = rivet_child_sure(body, "HumanoidRootPart")
	local at: vector = body_HumanoidRootPart.Position
	local away: number = vector.magnitude(Vector3.new(at.X - MILL_AT.X, 0, at.Z - MILL_AT.Z))

	if away > 12 or round.stage ~= Stage_Chopping then
		local spot: CFrame = body_HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
		local it____ = cutter.carrying

		if it____ ~= nil then
			rivet_life_end(it____)
		end

		local spot_Position: vector = spot.Position
		log.CFrame = CFrame.new(spot_Position.X, log.Size.Y / 2, spot_Position.Z) * CFrame.Angles(0, math.rad(90), 0)
		rivet_asset(asset_Load.drop, log):Play()
		return
	end

	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local got: number = points(rivet_Log_size(log))
	row.score += got
	rivet_synced(2)
	row.logs += 1
	rivet_synced(2)
	rivet_asset(asset_Mill.saw, mill or log):Play()
	log:Destroy()
	remote_tell:FireClient(player, if got == 1 then "Sawn: 1 point" else `Sawn: {got} points`)
end

input_Net.lift.Pressed:Connect(rivet_thread("`on` at round.rivet:157", function(player)
	local cutter: {any} = cutters[player]

	if cutter == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	local log = cutter.log

	if log ~= nil then
		put_down(player, cutter, body, log)
	elseif round.stage == Stage_Chopping then
		local log = nearest_log(rivet_child_sure(body, "HumanoidRootPart").Position, 8)

		if log == nil then
			return
		end

		lift(player, cutter, body, log)
	end
end, true))

@native local function best()
	local top: {any}? = nil

	for _, row: {any} in board do
		local row_score: number = row.score

		if row_score > 0 and (top == nil or row_score > (top or error("`top` is nil")).score) then
			top = row
		end
	end

	local it_____: {any}? = top

	if it_____ ~= nil then
		return it_____.name
	else
		return nil
	end
end

local function rounds(forest)
	mill = forest:FindFirstChild("Mill")

	task.spawn(rivet_thread("`spawn` at round.rivet:187", @native function()
		while true do
			for _, row: {any} in board do
				row.score = 0
				rivet_synced(2)
				row.logs = 0
				rivet_synced(2)
			end

			grow(forest)
			round.stage = Stage_Chopping
			rivet_synced(1)
			round.seconds = 120
			rivet_synced(1)

			while round.seconds > 0 do
				task.wait(1)
				round.seconds -= 1
				rivet_synced(1)
			end

			for _, cutter: {any} in table.clone(cutters) do
				local it______ = cutter.carrying

				if it______ ~= nil then
					rivet_life_end(it______)
				end
			end

			round.stage = {"Resting", best()}
			rivet_synced(1)
			round.seconds = 8
			rivet_synced(1)

			while round.seconds > 0 do
				task.wait(1)
				round.seconds -= 1
				rivet_synced(1)
			end
		end
	end))
end

@native local function score_of(name: string)
	for _, row: {any} in board do
		if row.name == name then
			return row.score
		end
	end

	return -1
end

local function a_log(at: vector, size: number)
	local part = Instance.new("Part")
	part.Name = "Log"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(12, 2, 2)
	part.Position = at
	part.Anchored = true
	part.Parent = workspace
	return rivet_tag(part, "Log", "size", size)
end

local forest = build_forest()
rounds(forest)
return nil
