--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1226 335 1230 0 1232 69 1233 70 1234 69 1236 74 1237 75 1238 74 1240 79 1241 80 1242 79 1244 84 1245 85 1246 84 1248 101 1249 102 1250 103 1251 104 1252 105 1253 106 1254 107 1255 108 1256 109 1257 110 1258 126 1260 129 1261 130 1262 132 1263 133 1264 134 1265 135 1266 136 1267 137 1268 138 1269 139 1271 141 1272 142 1274 143 1275 144 1276 145 1277 146 1278 147 1279 148 1280 149 1281 150 1282 142 1286 132 1287 154 1288 132 1290 158 1291 159 1292 160 1294 162 1295 163 1296 164 1298 166 1299 167 1300 168 1304 172 1305 168 1307 176 1308 177 1309 178 1311 180 1312 181 1314 183 1315 184 1316 185 1320 189 1321 185 1323 194 1324 195 1325 196 1326 198 1329 199 1332 202 1333 203 1334 204 1340 205 1341 206 1342 207 1348 209 1349 210 1350 211 1351 212 1352 213 1353 214 1356 217 1357 218 1361 223 1362 224 1368 225 1369 227 1373 228 1375 229 1376 230 1377 231 1378 232 1379 233 1380 234 1381 228 1384 237 1386 238 1387 239 1388 240 1389 241 1390 242 1391 243 1392 244 1393 237 1396 247 1397 248 1398 249 1399 250 1400 251 1401 252 1402 253 1404 254 1405 255 1407 256 1408 257 1409 258 1410 259 1411 260 1412 261 1413 262 1414 263 1415 255 1419 247 1422 227 1423 268 1424 227 1426 272 1427 273 1428 274 1431 277 1432 278 1435 281 1436 282 1437 283 1438 284 1439 285 1443 317 1445 318 1447 341 1449 343 1450 344 1461 343 1463 347 1464 348 1468 351 1469 352 1488 353 1502 356 1503 357 1509 358 1515 360 1516 361 1519 364 1520 365 1521 366 1523 368 1524 369 1530 370 1534 376 1535 377 1536 378 1537 379 1538 380 1539 381 1540 382 1544 383 1545 384 1546 385 1547 386 1548 387 1549 388 1550 389 1552 391 1553 392 1556 395 1557 396 1558 397 1559 398 1560 399 1561 401 1568 402 1571 405 1572 406 1573 407 1574 408 1579 414 1580 415 1582 416 1584 418 1585 419 1586 420 1592 421 1594 422 1595 423 1598 426 1604 427 1605 428 1607 429 1609 430 1610 431 1611 432 1614 435 1615 436 1621 437 1627 439 1630 440 1632 442 1638 443 1642 448 1643 449 1645 451 1646 452 1663 453 1667 457 1674 453 1676 462 1677 463 1679 465 1680 466 1681 467 1682 468 1684 469 1688 472 1689 473 1691 474 1693 475 1695 477 1696 478 1710 481 1712 482 1717 487 1718 488 1744 487 1746 491 1747 492 1748 493 1749 494 1750 495 1751 496 1752 497 1753 498 1754 501 1755 492 1757 602 1758 603 1759 604 1760 605 1763 606 1766 609 1769 611 1770 609 1772 620 1773 621 1774 622 1777 621 1779 626 1780 627 1781 626 1783 789 1784 790 1786 0", {"assets.rivet", 0, "rules.rivet", 55, "look.rivet", 100, "forest.rivet", 110, "round.rivet", 287, "rivet/time.rivet", 599, "screen.rivet", 628, "main.rivet", 785}, debug.info(1, "l") - 10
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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
local remote_input_Net_chop = Instance.new("RemoteEvent")
remote_input_Net_chop.Name = "input Net.chop"
remote_input_Net_chop.Parent = rivet_remotes
local remote_input_Net_lift = Instance.new("RemoteEvent")
remote_input_Net_lift.Name = "input Net.lift"
remote_input_Net_lift.Parent = rivet_remotes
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

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.score)
			at = int(at, v3.logs)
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
	{ "chop", "Bool", "presses", remote_input_Net_chop },
	{ "lift", "Bool", "presses", remote_input_Net_lift },
})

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
local rivet_voices = setmetatable({}, { __mode = "k" })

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
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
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

local Cutter = rivet_per_player(function()
	return {swung = -100, log = nil, carrying = nil}
end, { "swung", "log", "carrying" })

rivet_per_player_start()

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
	rivet_sound_play(rivet_asset(asset_Wood.thunk, tree))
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
	rivet_sound_play(rivet_asset(asset_Wood.creak, tree))
	local it = tree:FindFirstChild("Crown")

	if it ~= nil then
		it:Destroy()
	end

	rivet_until(task.delay(0.8, rivet_thread("`after` at forest.rivet:99", function()
		tree.CFrame = CFrame.new(at + Vector3.new(tree.Size.X / 2 + 1, tree.Size.Y / 2, 0))
		tree.Color = CUT
		tree.Name = "Log"
		rivet_sound_play(rivet_asset(asset_Wood.crash, tree))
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

local round: {any} = {stage = Stage_Chopping, ends = workspace:GetServerTimeNow()}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)
local mill = nil

local function row_of(player)
	local _5 = board
	local _6 = nil

	for _, row: {any} in _5 do
		if row.name == player.Name then
			_6 = row
			break
		end
	end

	return _6
end

Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:60", function(player)
	table.insert(board, {name = player.Name, score = 0, logs = 0})
	rivet_synced(2)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:64", @native function(player)
	do
		local _7 = board
		local _8 = 0

		for _9 = 1, #_7 do
			local row = _7[_9]

			if row.name ~= player.Name then
				_8 += 1
				_7[_8] = row
			end
		end

		for _9 = #_7, _8 + 1, -1 do
			_7[_9] = nil
		end
	end

	rivet_synced(2)
	local it___
	local it__: {any}? = Cutter.of[player]

	if it__ ~= nil then
		it___ = it__.carrying
	else
		it___ = nil
	end

	if it___ ~= nil then
		rivet_life_end(it___)
	end
end, true))

input_Net.chop.Pressed:Connect(rivet_thread("`on` at round.rivet:69", function(player)
	local cutter: {any} = Cutter.of[player]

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
	rivet_sound_play(rivet_asset(asset_Axe.swish, body))

	rivet_until(task.delay(0.25, rivet_thread("`after` at round.rivet:81", function()
		local tree = nearest_tree(rivet_child_sure(body, "HumanoidRootPart").Position, 8)

		if tree == nil then
			return
		end

		strike(tree)
	end, true)), body)
end, true))

local function lift(cutter: {any}, body, log)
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

	rivet_tie(log.Destroying:Connect(rivet_thread("`on` at round.rivet:104", function()
		rivet_life_end(carrying)
	end, true)), carrying)

	carrying:Connect(rivet_thread("`on` at round.rivet:108", function()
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
		rivet_sound_play(rivet_asset(asset_Load.drop, log))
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
	rivet_sound_play(rivet_asset(asset_Mill.saw, mill or log))
	log:Destroy()
	remote_tell:FireClient(player, if got == 1 then "Sawn: 1 point" else `Sawn: {got} points`)
end

input_Net.lift.Pressed:Connect(rivet_thread("`on` at round.rivet:148", function(player)
	local cutter: {any} = Cutter.of[player]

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

		lift(cutter, body, log)
	end
end, true))

@native local function best()
	local top: {any}? = nil

	for _, row: {any} in board do
		local _10 = row.score
		local _12
		local it_____: {any}? = top

		if it_____ ~= nil then
			_12 = it_____.score
		else
			_12 = nil
		end

		local _11 = _12

		if _11 == nil then
			_11 = 0
		end

		if _10 > _11 then
			top = row
		end
	end

	local it______: {any}? = top

	if it______ ~= nil then
		return it______.name
	else
		return nil
	end
end

local function rounds(forest)
	mill = forest:FindFirstChild("Mill")

	task.spawn(rivet_thread("`spawn` at round.rivet:178", @native function()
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
			round.ends = workspace:GetServerTimeNow() + 120
			rivet_synced(1)
			task.wait(120)

			for _, player in Players:GetPlayers() do
				local it________
				local it_______: {any}? = Cutter.of[player]

				if it_______ ~= nil then
					it________ = it_______.carrying
				else
					it________ = nil
				end

				if it________ ~= nil then
					rivet_life_end(it________)
				end
			end

			round.stage = {"Resting", best()}
			rivet_synced(1)
			task.wait(8)
		end
	end))
end

local function score_of(name: string)
	local _14
	local _15 = board
	local _16 = nil

	for _, row: {any} in _15 do
		if row.name == name then
			_16 = row
			break
		end
	end

	local it_________: {any}? = _16

	if it_________ ~= nil then
		_14 = it_________.score
	else
		_14 = nil
	end

	local _13 = _14

	if _13 == nil then
		_13 = -1
	end

	return _13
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

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _17 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _17 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _17
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local _18 = math.floor(math.max(seconds, 0) + 1e-6)
	if _18 * 0 ~= 0 then rivet_whole("math.floor") end
	local whole: number = _18
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _19 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _19 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_19 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local forest = build_forest()
rounds(forest)

return {
	["assets"] = {},
	["rules"] = {
		height_of = height_of,
		hits_for = hits_for,
		points = points,
		ready = ready,
	},
	["forest"] = {
		plant = plant,
		nearest_tree = nearest_tree,
		nearest_log = nearest_log,
		strike = strike,
		build_forest = build_forest,
		grow = grow,
	},
	["round"] = {
		rounds = rounds,
	},
}
