--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 1119 17 1120 18 1121 17 1122 21 1123 22 1124 23 1125 22 1126 24 1127 22 1128 25 1129 22 1130 26 1131 22 1132 27 1133 22 1134 21 1135 31 1136 32 1137 33 1138 32 1139 34 1140 32 1141 35 1142 32 1143 36 1144 32 1145 37 1146 32 1147 31 1148 42 1149 43 1150 44 1151 43 1152 45 1153 43 1154 46 1155 43 1156 47 1157 43 1158 48 1159 43 1160 42 1161 53 1162 54 1163 55 1164 56 1165 57 1166 58 1169 61 1170 58 1171 65 1172 66 1173 67 1174 66 1175 68 1176 66 1177 69 1178 66 1179 70 1180 66 1181 65 1182 74 1183 75 1184 76 1185 75 1186 77 1187 75 1188 78 1189 75 1190 79 1191 75 1192 74 1193 84 1194 85 1195 86 1196 87 1198 89 1201 87 1202 92 1203 93 1204 92 1205 153 1206 154 1207 155 1208 156 1209 157 1210 158 1211 159 1212 160 1213 161 1214 162 1215 163 1216 164 1217 166 1218 167 1219 168 1220 167 1221 169 1222 167 1223 170 1224 167 1225 171 1226 167 1227 172 1228 167 1229 166 1230 177 1231 180 1232 181 1236 182 1237 183 1238 184 1239 185 1242 186 1252 187 1262 188 1272 189 1274 190 1275 191 1276 192 1277 193 1278 194 1279 195 1280 196 1281 197 1282 189 1284 199 1295 185 1296 201 1297 202 1298 203 1300 204 1301 205 1302 206 1303 207 1304 208 1305 209 1306 210 1307 211 1308 203 1310 214 1311 215 1313 217 1314 218 1316 219 1317 220 1318 221 1319 222 1320 223 1321 224 1322 225 1323 226 1324 218 1326 229 1328 232 1329 233 1330 234 1331 235 1333 236 1334 237 1335 238 1336 239 1337 240 1338 241 1339 242 1340 243 1341 235 1342 245 1343 246 1345 247 1346 248 1347 249 1348 250 1349 251 1350 252 1351 253 1352 254 1353 246 1356 260 1357 261 1358 262 1368 263 1378 264 1379 265 1389 267 1396 268 1399 269 1410 268 1412 267 1414 297 1415 298 1418 299 1427 300 1437 298 1439 305 1440 306 1444 307 1445 308 1448 309 1451 310 1454 311 1455 312 1457 313 1460 318 1461 320 1465 321 1466 322 1467 323 1469 325 1470 326 1471 327 1472 328 1474 330 1477 331 1479 332 1481 319 1488 352 1489 353 1490 355 1491 356 1493 359 1494 360 1495 361 1496 362 1497 363 1499 365 1501 368 1502 369 1503 370 1506 374 1507 375 1508 374 1509 379 1510 380 1511 381 1512 382 1514 384 1515 382 1516 388 1517 389 1527 390 1528 391 1529 392 1531 394 1532 395 1533 396 1534 397 1535 398 1536 399 1537 400 1540 403 1542 404 1555 405 1556 406 1557 407 1558 408 1560 410 1562 412 1563 413 1564 414 1565 413 1566 417 1567 418 1569 421 1570 422 1571 423 1572 424 1573 425 1574 426 1575 427 1576 428 1577 429 1578 431 1585 432 1586 433 1587 434 1590 439 1591 440 1594 441 1602 442 1611 441 1612 444 1622 445 1634 440 1635 447 1639 448 1640 449 1641 450 1642 451 1643 452 1644 453 1645 454 1647 456 1648 457 1649 458 1652 512 1653 514 1654 515 1666 516 1668 518 1673 519 1680 520 1688 521 1696 519 1697 523 1698 524 1699 525 1700 526 1701 527 1702 528 1703 529 1704 530 1705 531 1706 523 1707 533 1714 518 1715 535 1716 536 1719 541 1720 542 1721 543 1725 544 1729 545 1730 546 1733 550 1734 551 1736 555 1737 556 1738 557 1739 558 1740 559 1741 560 1745 561 1749 562 1750 567 1751 568 1752 569 1758 738 1759 739 1760 740 1761 0", {"rules.rivet", 0, "look.rivet", 150, "beach.rivet", 174, "comber.rivet", 272, "treasure.rivet", 333, "detector.rivet", 498, "screen.rivet", 622, "main.rivet", 733}, debug.info(1, "l") - 9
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
local rivet_scope: { () -> () }? = nil
type RivetSet = { list: { () -> () }, live: { [() -> ()]: boolean }, dead: number }
local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0 }
end
local function rivet_show(...: RivetSet)
	local n = select("#", ...)
	if n == 1 then
		local set = ...
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] then
				show()
			end
		end
		return
	end
	-- What follows several of the changes runs once.
	local ran = {}
	for i = 1, n do
		local set = select(i, ...)
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] and not ran[show] then
				ran[show] = true
				show()
			end
		end
	end
end
local function rivet_join(sets: { RivetSet }, show: () -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
	end
end
local function rivet_leave(sets: { RivetSet }, show: () -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1
			if set.dead > 16 and set.dead * 2 > #set.list then
				local list = {}
				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end
				set.list = list
				set.dead = 0
			end
		end
	end
end
local function rivet_follow(instance: Instance, property: string, value: () -> any, ...: RivetSet)
	(instance :: any)[property] = value()
	local function show()
		(instance :: any)[property] = value()
	end
	local sets = { ... }
	rivet_join(sets, show)
	rivet_until({
		Disconnect = function()
			rivet_leave(sets, show)
		end,
	}, instance)
end
local function rivet_remake(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local made, inner = {}, {}
	local function run()
		local before = {}
		for _, child in owner:GetChildren() do
			before[child] = true
		end
		local outer = rivet_scope
		rivet_scope = inner
		local ok, err = pcall(body)
		rivet_scope = outer
		if not ok then
			error(err, 0)
		end
		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end
	end
	-- What it made goes, with what the blocks inside it made since.
	local function clear()
		for _, stop in inner do
			stop()
		end
		table.clear(inner)
		for _, child in made do
			child:Destroy()
		end
		table.clear(made)
	end
	local function show()
		clear()
		run()
	end
	local function stop()
		rivet_leave(sets, show)
		clear()
	end
	run()
	rivet_join(sets, show)
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, owner)
end
local rivet_shows = {
	false,
	false,
	rivet_set(), -- Comber.coins
	false,
	rivet_set(), -- Comber.found
}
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
local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end
	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end
	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])
		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end
		local m = rivet_lacks(c, kind[i + 1])
		if m ~= nil then
			return m
		end
	end
	return nil
end
local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end
	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)
		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end
		return rivet_as_kids(c, kind)
	end
	local found = look()
	if found ~= nil then
		return found
	end
	local me, done = coroutine.running(), false
	local function finish(v: Instance?)
		if not done then
			done = true
			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end
	local added = x.DescendantAdded:Connect(function()
		local c = look()
		if c ~= nil then
			finish(c)
		end
	end)
	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)
	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)
	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end
local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)
	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end
	return c
end
local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Chest__Base = {"BasePart", "Glow", "PointLight"}
local rivet_kids_Chest = {"Model", "Base", rivet_kids_Chest__Base, "Lid", "BasePart", "Prize", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_upgrade = Instance.new("RemoteEvent")
remote_upgrade.Name = "upgrade"
remote_upgrade.Parent = rivet_remotes
local remote_unearthed = Instance.new("RemoteEvent")
remote_unearthed.Name = "unearthed"
remote_unearthed.Parent = rivet_remotes
local remote_beep = Instance.new("RemoteEvent")
remote_beep.Name = "beep"
remote_beep.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local function rivet_limit(per_second: number): (Player) -> boolean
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
local remote_upgrade_limit = rivet_limit(2)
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
	function rivet_pack.unearthed(a1, a2)
		local out, at = buffer.create(1), 0
		local x, xn = {}, 0
		xn += 1
		x[xn] = a1
		buffer.writeu8(out, at, a2)
		return out, x
	end
	function rivet_pack.beep(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end
end
-- How a data store keeps each kind of value: JSON, so a Vector3 is three
-- numbers and an enum's case is its name. A value that does not fit its
-- shape gives false.
local function rivet_decode(shape: any, raw: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" then
			return type(raw) == "number" and raw // 1 == raw and raw * 0 == 0, raw
		elseif shape == "number" then
			return type(raw) == "number" and raw * 0 == 0, raw
		elseif shape == "string" then
			return type(raw) == "string" and utf8.len(raw) ~= nil, raw
		elseif shape == "bool" then
			return type(raw) == "boolean", raw
		end
		local count = if shape == "CFrame" then 12 else 3
		if type(raw) ~= "table" or #raw ~= count then
			return false, nil
		end
		for i = 1, count do
			local n = raw[i]
			if type(n) ~= "number" or n * 0 ~= 0 then
				return false, nil
			end
		end
		if shape == "Vector3" then
			return true, Vector3.new(raw[1], raw[2], raw[3])
		elseif shape == "Color3" then
			return true, Color3.new(raw[1], raw[2], raw[3])
		end
		return true, CFrame.new(table.unpack(raw))
	end
	if shape.cases then
		-- A case is kept by its name, and is its place from 0 in Luau.
		local at = if type(raw) == "string" then table.find(shape.cases, raw) else nil
		return at ~= nil, if at then at - 1 else nil
	elseif shape.maybe then
		if raw == nil then
			return true, nil
		end
		return rivet_decode(shape.maybe, raw)
	elseif type(raw) ~= "table" then
		return false, nil
	elseif shape.list then
		-- An item that does not fit is left out.
		local out = {}
		for _, item in ipairs(raw) do
			local fits, value = rivet_decode(shape.list, item)
			if fits and value ~= nil then
				table.insert(out, value)
			end
		end
		return true, out
	elseif shape.map then
		local out = {}
		for k, item in raw do
			local key_fits, key = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			local fits, value = rivet_decode(shape.map, item)
			if key_fits and fits and value ~= nil then
				out[key] = value
			end
		end
		return true, out
	end
	-- A struct: a field that does not fit takes its default, and a struct
	-- missing a field with none does not fit.
	local out = {}
	for _, field in shape.fields do
		local v = raw[field[1]]
		if v == nil and field[4] ~= nil then
			v = raw[field[4]]
		end
		local fits, value = rivet_decode(field[2], v)
		if fits then
			out[field[1]] = value
		elseif field[3] ~= nil then
			out[field[1]] = field[3]()
		else
			return false, nil
		end
	end
	return true, out
end
-- The JSON a data store keeps for a value. A number that is NaN or infinite,
-- or a string that is not UTF-8, gives false: the save leaves it out.
local function rivet_encode(shape: any, v: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" or shape == "number" then
			return v * 0 == 0, v
		elseif shape == "string" then
			return utf8.len(v) ~= nil, v
		elseif shape == "bool" then
			return true, v
		end
		local out = if shape == "Vector3" then { v.X, v.Y, v.Z }
			elseif shape == "Color3" then { v.R, v.G, v.B }
			else { v:GetComponents() }
		for _, n in out do
			if n * 0 ~= 0 then
				return false, nil
			end
		end
		return true, out
	end
	if shape.cases then
		return true, shape.cases[v + 1]
	elseif shape.maybe then
		if v == nil then
			return true, nil
		end
		return rivet_encode(shape.maybe, v)
	elseif shape.list then
		local out = {}
		for _, item in v do
			local fits, value = rivet_encode(shape.list, item)
			if not fits then
				return false, nil
			end
			table.insert(out, value)
		end
		return true, out
	elseif shape.map then
		local out = {}
		for k, item in v do
			local fits, value = rivet_encode(shape.map, item)
			if not fits or (shape.key == "string" and utf8.len(k) == nil) then
				return false, nil
			end
			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = value
		end
		return true, out
	end
	local out = {}
	for _, field in shape.fields do
		local fits, value = rivet_encode(field[2], v[field[1]])
		if not fits then
			return false, nil
		end
		out[field[1]] = value
	end
	return true, out
end
local rivet_sending = false
local rivet_changed = {}
-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function rivet_send()
	rivet_sending = false
	for saved in rivet_changed do
		local all = saved.changed_all
		saved.changed_all = false
		for player, record in saved.saves do
			if all or saved.changed[record] then
				local last = saved.sent[record]
				local first = last == nil
				if first then
					last = {}
					saved.sent[record] = last
				end
				local out, any = {}, first
				for _, field in saved.fields do
					local name = field[1]
					local v = record[name]
					if v == nil then
						if last[name] ~= nil then
							last[name] = nil
							out["-nil"] = out["-nil"] or {}
							table.insert(out["-nil"], name)
							any = true
						end
					else
						local fits, value = rivet_encode(field[2], v)
						if fits and (first or not rivet_same(last[name], value)) then
							out[name] = value
							last[name] = value
							any = true
						end
					end
				end
				if any then
					saved.remote:FireClient(player, out)
				end
			end
		end
		table.clear(saved.changed)
	end
	table.clear(rivet_changed)
end
local function rivet_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end
	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end
	rivet_changed[saved] = true
	if not rivet_sending then
		rivet_sending = true
		task.defer(rivet_send)
	end
end
local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any)
	local handlers = {}
	return {
		name = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		changed = {},
		sent = setmetatable({}, { __mode = "k" }),
		changed_all = false,
		saves = {},
		sessions = {},
		handlers = handlers,
		loaded = {
			Connect = function(_, f)
				table.insert(handlers, f)
				return {
					Disconnect = function()
						local i = table.find(handlers, f)
						if i ~= nil then
							table.remove(handlers, i)
						end
					end,
				}
			end,
		},
	}
end
local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?)
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	local HttpService = game:GetService("HttpService")
	-- A join waits this long for another server to let go of a player's
	-- save, then takes it; a lock no save has touched for STALE is taken at
	-- once. Each save is written every EVERY seconds, which keeps its lock.
	local WAIT, STALE, EVERY = 30, 180, 60
	-- Codes that no retry can mend: a bad request, Studio without API access,
	-- a server shutting down, bad metadata.
	local final = {
		[101] = true, [102] = true, [103] = true, [104] = true, [105] = true, [106] = true,
		[107] = true, [401] = true, [402] = true, [403] = true, [509] = true, [511] = true,
		[512] = true, [513] = true,
	}
	-- Four tries, about 1, 2 and 4 seconds apart, each with up to a second
	-- more at random so servers don't retry together.
	local function attempt(f)
		local err
		for try = 1, 4 do
			local ok, result = pcall(f)
			if ok then
				return true, result
			end
			err = result
			local text = tostring(err)
			local code = tonumber(string.match(text, "^(%d%d%d):"))
			if (code ~= nil and final[code]) or string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end
			if try < 4 then
				task.wait(2 ^ (try - 1) + math.random())
			end
		end
		return false, err
	end
	-- A struct a client reads as `.mine` has a RemoteEvent, by its name.
	local folder = nil
	for _, saved in kinds do
		if saved.mirror then
			if folder == nil then
				folder = Instance.new("Folder")
				folder.Name = "RivetSaved"
			end
			local remote = Instance.new("RemoteEvent")
			remote.Name = saved.name
			remote.Parent = folder
			saved.remote = remote
		end
	end
	if folder ~= nil then
		folder.Parent = game:GetService("ReplicatedStorage")
	end
	local stores = {}
	local function store(saved)
		local s = stores[saved]
		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end
			s = DataStoreService:GetDataStore(saved.name)
			stores[saved] = s
		end
		return s
	end
	-- One write, with the lock checked inside the same UpdateAsync: if
	-- another server has taken the save, nothing is written and this server
	-- stops saving it. Keys the struct doesn't know are kept, so an older
	-- server never erases what a newer one added.
	local function write(saved, player, session)
		local record = session.record
		local last = session.final
		local lost, left_out = false, 0
		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function(data, info)
				local meta = if info then info:GetMetadata() else {}
				if meta.rivet_lock ~= session.lock then
					lost = true
					return nil
				end
				lost, left_out = false, 0
				local out = if type(data) == "table" then data else {}
				for _, field in saved.fields do
					local v = record[field[1]]
					if v == nil then
						out[field[1]] = nil
					else
						local fits, value = rivet_encode(field[2], v)
						if fits then
							out[field[1]] = value
						else
							left_out += 1
						end
					end
					if field[4] ~= nil then
						out[field[4]] = nil
					end
				end
				-- The purchases given, newest last, so none is given twice.
				out.rivet_receipts = if #session.bought > 0 then table.clone(session.bought) else nil
				if last then
					meta.rivet_lock = nil
				end
				return out, { player.UserId }, meta
			end)
		end)
		session.ok = ok and not lost
		if lost then
			session.live = false
			warn(`{saved.name} for {player.Name} was taken by another server, so this one stops saving it`)
		elseif not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		else
			if last then
				session.live = false
			end
			if left_out > 0 then
				warn(`{saved.name} for {player.Name}: a value was NaN, infinite or not UTF-8, so its field keeps what was saved before`)
			end
		end
	end
	-- Saves of one player's record run one at a time, in order; a save asked
	-- for while one runs is one more write after it, of the latest record.
	local busy = 0
	local function save(saved, player, session, last)
		if not session.live then
			return
		end
		if last then
			session.final = true
		end
		if session.busy then
			session.again = true
			return
		end
		session.busy = true
		busy += 1
		repeat
			session.again = false
			write(saved, player, session)
		until not session.again or not session.live
		session.busy = false
		busy -= 1
	end
	-- A save written now, after any already running, with what the record
	-- holds now: whether it was written.
	local function save_now(saved, player, session)
		session.ok = false
		save(saved, player, session, false)
		while session.busy do
			task.wait()
		end
		return session.ok and session.live
	end
	local function load(saved, player)
		local key = "player_" .. player.UserId
		local lock = HttpService:GenerateGUID(false)
		local started = os.clock()
		local ok, err, blocked, taken, raw
		while true do
			ok, err = attempt(function()
				store(saved):UpdateAsync(key, function(data, info)
					local meta = if info then info:GetMetadata() else {}
					local held = meta.rivet_lock
					blocked, taken = false, false
					if held ~= nil and held ~= lock then
						if DateTime.now().UnixTimestampMillis - info.UpdatedTime < STALE * 1000
							and os.clock() - started < WAIT
						then
							blocked = true
							return nil
						end
						taken = true
					end
					raw = data
					meta.rivet_lock = lock
					return (if data == nil then {} else data), { player.UserId }, meta
				end)
			end)
			if not ok or not blocked or player.Parent == nil then
				break
			end
			task.wait(3)
		end
		ok = ok and not blocked
		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end
		local record = saved.fresh()
		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {},
		}
		if ok then
			if type(raw) == "table" and type(raw.rivet_receipts) == "table" then
				for _, id in raw.rivet_receipts do
					if type(id) == "string" and not session.receipts[id] then
						session.receipts[id] = true
						table.insert(session.bought, id)
					end
				end
			end
			if type(raw) == "table" then
				for _, field in saved.fields do
					local v = raw[field[1]]
					if v == nil and field[4] ~= nil then
						v = raw[field[4]]
					end
					if v ~= nil then
						local fits, value = rivet_decode(field[2], v)
						if fits then
							record[field[1]] = value
						end
					end
				end
			end
		elseif player.Parent ~= nil then
			warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
		end
		if player.Parent == nil then
			-- Left while it loaded: let go of the lock.
			save(saved, player, session, true)
			return
		end
		saved.saves[player] = record
		saved.sessions[player] = session
		if saved.mirror then
			saved.mirror(saved, record)
		end
		for _, f in saved.handlers do
			task.spawn(f, player, record)
		end
		-- Each player's first save comes at a random time in the period, so
		-- servers that start together don't all write together.
		task.wait(math.random() * EVERY)
		while session.live and not session.final do
			save(saved, player, session, false)
			task.wait(EVERY)
		end
	end
	local function join(player)
		for _, saved in kinds do
			task.spawn(load, saved, player)
		end
	end
	Players.PlayerAdded:Connect(join)
	-- A purchase of a product: given once, in the player's save, which is
	-- written before Roblox hears it was given. If anything fails, Roblox
	-- is told it is not given yet, and asks again later, on this server or
	-- the next one the player joins.
	if products ~= nil then
		local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet
		game:GetService("MarketplaceService").ProcessReceipt = function(info)
			local product = products[info.ProductId]
			if product == nil then
				warn(`a purchase of product {info.ProductId}, which this game doesn't sell, waits`)
				return NOT_YET
			end
			local saved, give = product[1], product[3]
			local player = Players:GetPlayerByUserId(info.PlayerId)
			-- Bought outside the game, it comes as they join: wait for their save.
			local started = os.clock()
			while player ~= nil and player.Parent ~= nil and saved.sessions[player] == nil and os.clock() - started < 60 do
				task.wait(0.5)
			end
			local session = if player ~= nil then saved.sessions[player] else nil
			if session == nil or not session.live then
				return NOT_YET
			end
			local id = tostring(info.PurchaseId)
			if not session.receipts[id] then
				local given, err = pcall(give, player, saved.saves[player])
				if not given then
					task.spawn(error, err, 0)
					return NOT_YET
				end
				session.receipts[id] = true
				table.insert(session.bought, id)
				if #session.bought > 100 then
					session.receipts[table.remove(session.bought, 1)] = nil
				end
			end
			if save_now(saved, player, session) then
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end
			return NOT_YET
		end
	end
	for _, player in Players:GetPlayers() do
		join(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local session = saved.sessions[player]
			saved.saves[player] = nil
			saved.sessions[player] = nil
			if session ~= nil then
				task.spawn(save, saved, player, session, true)
			end
		end
	end)
	-- Roblox says this server will restart, for an update or for its own
	-- maintenance, usually some minutes ahead: every save is written at
	-- once, and keeps its lock, since the players are still here.
	game.ServerRestartScheduled:Connect(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, false)
			end
		end
	end)
	game:BindToClose(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, true)
			end
		end
		local started = os.clock()
		while busy > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end
local Comber = rivet_saved("Comber", function()
	return {coins = 0, found = 0, level = 1, finds = {}}
end, {
	{"coins", "int", nil},
	{"found", "int", nil},
	{"level", "int", nil},
	{"finds", {key = {cases = {"BottleCap", "OldCoin", "SilverRing", "Doubloon", "Crown"}}, map = "int"}, nil},
}, rivet_dirty)
local palm, stand, puff, raise
local function finds()
	return {0, 1, 2, 3, 4}
end
local function find_name(find: number)
	if find == 0 then
		return "Bottle cap"
	elseif find == 1 then
		return "Old coin"
	elseif find == 2 then
		return "Silver ring"
	elseif find == 3 then
		return "Gold doubloon"
	else
		return "Pirate crown"
	end
end
local function worth(find: number)
	if find == 0 then
		return 1
	elseif find == 1 then
		return 5
	elseif find == 2 then
		return 15
	elseif find == 3 then
		return 40
	else
		return 120
	end
end
@native local function weight(find: number)
	if find == 0 then
		return 40
	elseif find == 1 then
		return 30
	elseif find == 2 then
		return 18
	elseif find == 3 then
		return 9
	else
		return 3
	end
end
@native local function pick(roll: number)
	local left: number = roll
	for _, find: number in finds() do
		left = left - weight(find)
		if left <= 0 then
			return find
		end
	end
	return 0
end
@native local function range(level: number)
	if level == 1 then
		return 22
	elseif level == 2 then
		return 32
	elseif level == 3 then
		return 44
	else
		return 60
	end
end
@native local function price(level: number)
	if level == 2 then
		return 60
	elseif level == 3 then
		return 200
	elseif level == 4 then
		return 600
	else
		return 0
	end
end
@native local function beeps(distance: number, level: number)
	local reach: number = range(level)
	if distance >= reach then
		return 0
	end
	local _1 = 1 + math.floor(7 * (1 - distance / reach))
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	return _1
end
local function title(found: number)
	return if found >= 200 then "Pirate's bane" else if found >= 60 then "Treasure hunter" else if found >= 15 then "Shell seeker" else "Beachcomber"
end
local SAND: Color3 = Color3.fromRGB(232, 210, 160)
local WET: Color3 = Color3.fromRGB(196, 170, 120)
local SEA: Color3 = Color3.fromRGB(60, 150, 190)
local BARK: Color3 = Color3.fromRGB(110, 78, 50)
local LEAF: Color3 = Color3.fromRGB(60, 140, 70)
local WOOD: Color3 = Color3.fromRGB(150, 104, 62)
local BRASS: Color3 = Color3.fromRGB(214, 170, 70)
local PANEL: Color3 = Color3.fromRGB(30, 34, 40)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 224)
local GOLD: Color3 = Color3.fromRGB(250, 210, 100)
local FAR: Color3 = Color3.fromRGB(120, 200, 255)
local NEAR: Color3 = Color3.fromRGB(255, 90, 60)
local function find_color(find: number)
	if find == 0 then
		return Color3.fromRGB(200, 60, 60)
	elseif find == 1 then
		return Color3.fromRGB(170, 120, 70)
	elseif find == 2 then
		return Color3.fromRGB(210, 220, 230)
	elseif find == 3 then
		return GOLD
	else
		return Color3.fromRGB(255, 120, 230)
	end
end
local SPAWN: vector = Vector3.new(0, 0, -40)
@native local function build_beach()
	local it = workspace:FindFirstChild("Baseplate")
	if it ~= nil then
		it:Destroy()
	end
	Lighting.ClockTime = 15.5
	Lighting.Brightness = 2.4
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 140, 130)
	local cove = Instance.new("Folder")
	cove.Name = "Cove"
	do
		do
			local _2 = Instance.new("Part")
			_2.Name = "Sand"
			_2.Size = Vector3.new(440, 4, 150)
			_2.CFrame = CFrame.new(0, -2, -10)
			_2.Color = SAND
			_2.Material = Enum.Material.Sand
			_2.Anchored = true
			_2.Parent = cove
		end
		do
			local _3 = Instance.new("Part")
			_3.Name = "Shore"
			_3.Size = Vector3.new(440, 4, 24)
			_3.CFrame = CFrame.new(0, -2.05, 72)
			_3.Color = WET
			_3.Material = Enum.Material.Sand
			_3.Anchored = true
			_3.Parent = cove
		end
		do
			local _4 = Instance.new("Part")
			_4.Name = "Seabed"
			_4.Size = Vector3.new(440, 4, 220)
			_4.CFrame = CFrame.new(0, -8, 190)
			_4.Color = WET
			_4.Material = Enum.Material.Sand
			_4.Anchored = true
			_4.Parent = cove
		end
		do
			local _5 = Instance.new("Part")
			_5.Name = "Sea"
			_5.Size = Vector3.new(440, 6, 240)
			_5.CFrame = CFrame.new(0, -3.4, 190)
			_5.Color = SEA
			_5.Material = Enum.Material.Glass
			_5.Transparency = 0.35
			_5.Anchored = true
			_5.CanCollide = false
			_5.Parent = cove
		end
		do
			local _6 = Instance.new("SpawnLocation")
			_6.Size = Vector3.new(8, 1, 8)
			_6.CFrame = CFrame.new(SPAWN + Vector3.new(0, 0.5, 0))
			_6.Color = WOOD
			_6.Material = Enum.Material.WoodPlanks
			_6.Anchored = true
			_6.Neutral = true
			_6.Parent = cove
		end
	end
	cove.Parent = workspace
	for i = 0, 8 do
		local x: number = -200 + i * 50 + math.random(-10, 10)
		do
			local _7 = Instance.new("Part")
			_7.Name = "Dune"
			_7.Shape = Enum.PartType.Ball
			_7.Size = Vector3.new(60, 60, 60)
			_7.CFrame = CFrame.new(x, -18, -100 + math.random(-6, 6))
			_7.Color = SAND
			_7.Material = Enum.Material.Sand
			_7.Anchored = true
			_7.Parent = cove
		end
	end
	for i = 0, 9 do
		palm(Vector3.new(-190 + i * 47 + math.random(-8, 8), 0, -78 + math.random(-4, 6)), cove)
	end
	for _ = 1, 7 do
		do
			local _8 = Instance.new("Part")
			_8.Name = "Driftwood"
			_8.Shape = Enum.PartType.Cylinder
			_8.Size = Vector3.new(math.random(6, 12), 1, 1)
			_8.CFrame = CFrame.new(math.random(-180, 180), 0.4, math.random(30, 55)) * CFrame.Angles(0, math.rad(math.random(0, 180)), 0)
			_8.Color = BARK
			_8.Material = Enum.Material.Wood
			_8.Anchored = true
			_8.Parent = cove
		end
	end
	stand(cove)
end
@native function palm(at: vector, cove)
	local lean: number = math.rad(math.random(-12, 12))
	local top: vector = at + Vector3.new(math.sin(lean) * -14, 18, 0)
	do
		local _9 = Instance.new("Part")
		_9.Name = "Trunk"
		_9.Shape = Enum.PartType.Cylinder
		_9.Size = Vector3.new(19, 1.6, 1.6)
		_9.CFrame = CFrame.new(at + Vector3.new(math.sin(lean) * -7, 9, 0)) * CFrame.Angles(0, 0, math.rad(90) + lean)
		_9.Color = BARK
		_9.Material = Enum.Material.Wood
		_9.Anchored = true
		_9.Parent = cove
	end
	for k = 0, 4 do
		do
			local _10 = Instance.new("Part")
			_10.Name = "Frond"
			_10.Size = Vector3.new(1, 0.3, 9)
			_10.CFrame = CFrame.new(top) * CFrame.Angles(0, math.rad(k * 72), 0) * CFrame.new(0, -1, 4) * CFrame.Angles(math.rad(-20), 0, 0)
			_10.Color = LEAF
			_10.Material = Enum.Material.Grass
			_10.Anchored = true
			_10.CanCollide = false
			_10.Parent = cove
		end
	end
end
@native function stand(cove)
	local at: vector = Vector3.new(14, 0, -48)
	do
		local _11 = Instance.new("Part")
		_11.Name = "Counter"
		_11.Size = Vector3.new(10, 3.5, 3)
		_11.CFrame = CFrame.new(at + Vector3.new(0, 1.75, 0))
		_11.Color = WOOD
		_11.Material = Enum.Material.WoodPlanks
		_11.Anchored = true
		_11.Parent = cove
	end
	do
		local _12 = Instance.new("Part")
		_12.Name = "Awning"
		_12.Size = Vector3.new(12, 0.4, 6)
		_12.CFrame = CFrame.new(at + Vector3.new(0, 7.5, -1))
		_12.Color = Color3.fromRGB(220, 80, 70)
		_12.Material = Enum.Material.Fabric
		_12.Anchored = true
		_12.Parent = cove
	end
	for _, x: number in {-5.5, 5.5} do
		do
			local _13 = Instance.new("Part")
			_13.Name = "Post"
			_13.Size = Vector3.new(0.6, 7.5, 0.6)
			_13.CFrame = CFrame.new(at + Vector3.new(x, 3.75, -3.5))
			_13.Color = WOOD
			_13.Anchored = true
			_13.Parent = cove
		end
	end
	local part = Instance.new("Part")
	part.Name = "Sign"
	part.Size = Vector3.new(8, 2, 0.4)
	part.CFrame = CFrame.new(at + Vector3.new(0, 5.6, 1.6))
	part.Color = WOOD
	part.Anchored = true
	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Back
		do
			do
				local _14 = Instance.new("TextLabel")
				_14.Text = "DETECTORS"
				_14.Size = UDim2.new(1, 0, 1, 0)
				_14.BackgroundTransparency = 1
				_14.TextColor3 = LIGHT
				_14.TextScaled = true
				_14.Font = Enum.Font.BuilderSansBold
				_14.Parent = surfacegui
			end
		end
		surfacegui.Parent = part
	end
	part.Parent = cove
end
Comber.loaded:Connect(rivet_thread("`on` at comber.rivet:25", function(player, comber: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _15 = Instance.new("IntValue")
			_15.Name = "Coins"
			local function _16()
				return comber.coins
			end
			rivet_follow(_15, "Value", _16, rivet_shows[3])
			_15.Parent = folder
		end
		do
			local _17 = Instance.new("IntValue")
			_17.Name = "Found"
			local function _18()
				return comber.found
			end
			rivet_follow(_17, "Value", _18, rivet_shows[5])
			_17.Parent = folder
		end
	end
	folder.Parent = player
end, true))
local function keep(player, find: number)
	local comber: {any} = Comber.saves[player]
	if comber == nil then
		return
	end
	local was: string = title(comber.found)
	comber.coins += worth(find)
	rivet_show(rivet_shows[3])
	rivet_dirty(Comber, comber)
	comber.found += 1
	rivet_show(rivet_shows[5])
	rivet_dirty(Comber, comber)
	local comber_finds: {any} = comber.finds
	comber_finds[find] = (comber_finds[find] or 0) + 1
	rivet_dirty(Comber, comber)
	remote_tell:FireClient(player, `{find_name(find)}! +{worth(find)} coins`)
	local comber_found: number = comber.found
	if title(comber_found) ~= was then
		remote_tell:FireClient(player, `You are now a {title(comber_found)}`)
	end
end
local function upgrade(player)
	local comber: {any} = Comber.saves[player]
	if comber == nil then
		return
	end
	if comber.level >= 4 then
		remote_tell:FireClient(player, "That is the best detector on the coast")
		return
	end
	local cost: number = price(comber.level + 1)
	if comber.coins < cost then
		remote_tell:FireClient(player, `The next detector costs {cost} coins`)
		return
	end
	comber.coins -= cost
	rivet_show(rivet_shows[3])
	rivet_dirty(Comber, comber)
	comber.level += 1
	rivet_dirty(Comber, comber)
	remote_tell:FireClient(player, `Detector {comber.level}: it hears treasure further off`)
end
remote_upgrade.OnServerEvent:Connect(rivet_thread("remote `upgrade`", function(player)
	if not remote_upgrade_limit(player) then
		return
	end
	rivet_heard(player, "upgrade", "")
	upgrade(player)
end, true))
local buried: {any} = {}
local last_dig: {any} = {}
local function bury(at: vector, find: number)
	table.insert(buried, {at = at, find = find})
end
@native local function bury_somewhere()
	local x: number = math.random(-190, 190)
	local z: number = math.random(-70, 50)
	if z < -30 and math.abs(x) < 24 then
		x += 50
	end
	bury(Vector3.new(x, 0, z), pick(math.random(1, 100)))
end
@native local function bury_all()
	for _ = 1, 14 do
		bury_somewhere()
	end
end
@native local function flat(a: vector, b: vector)
	return vector.magnitude(Vector3.new(a.X - b.X, 0, a.Z - b.Z))
end
@native local function nearest(at: vector)
	local best: number = 1000
	for _, spot: {any} in buried do
		best = math.min(best, flat(spot.at, at))
	end
	return best
end
@native local function dig(player)
	local root
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)
	if it_ ~= nil then
		root = rivet_child_sure(it_, "HumanoidRootPart")
	else
		root = nil
	end
	if root == nil then
		return nil
	end
	local now: number = os.clock()
	if now - (last_dig[player] or -10) < 0.8 then
		return nil
	end
	last_dig[player] = now
	local here: vector = root.Position
	local hit: {any}? = nil
	for _, spot: {any} in buried do
		if flat(spot.at, here) <= 6 then
			hit = spot
			break
		end
	end
	local spot: {any}? = hit
	if spot ~= nil then
		do
			local _19 = 0
			for _20 = 1, #buried do
				local b = buried[_20]
				if b ~= spot then
					_19 += 1
					buried[_19] = b
				end
			end
			for _20 = #buried, _19 + 1, -1 do
				buried[_20] = nil
			end
		end
		keep(player, spot.find)
		raise(spot.at, spot.find)
		task.delay(10, rivet_thread("`after` at treasure.rivet:74", function()
			bury_somewhere()
		end, true))
		return spot.find
	end
	puff(here)
	remote_tell:FireClient(player, "Only sand here")
	return nil
end
Players.PlayerRemoving:Connect(rivet_thread("`on` at treasure.rivet:84", function(player)
	last_dig[player] = nil
end, true))
function puff(at: vector)
	local dust = Instance.new("Part")
	dust.Name = "Puff"
	dust.Size = Vector3.new(1, 1, 1)
	dust.CFrame = CFrame.new(at.X, 0.2, at.Z)
	dust.Transparency = 1
	dust.Anchored = true
	dust.CanCollide = false
	dust.Parent = workspace
	local burst = Instance.new("ParticleEmitter")
	burst.Color = ColorSequence.new(SAND)
	burst.Rate = 0
	burst.Speed = NumberRange.new(6, 10)
	burst.Lifetime = NumberRange.new(0.4, 0.8)
	burst.SpreadAngle = Vector2.new(60, 60)
	burst.Parent = dust
	burst:Emit(24)
	task.delay(1.5, rivet_thread("`after` at treasure.rivet:100", function()
		dust:Destroy()
	end, true))
end
function raise(at: vector, find: number)
	local model = Instance.new("Model")
	model.Name = "Chest"
	do
		local part_ = Instance.new("Part")
		part_.Name = "Base"
		part_.Size = Vector3.new(3, 1.6, 2)
		part_.Color = WOOD
		part_.Material = Enum.Material.WoodPlanks
		part_.Anchored = true
		part_.CanCollide = false
		do
			do
				local _21 = Instance.new("PointLight")
				_21.Name = "Glow"
				_21.Color = find_color(find)
				_21.Range = 10
				_21.Brightness = 0
				_21.Parent = part_
			end
		end
		part_.Parent = model
		do
			local _22 = Instance.new("Part")
			_22.Name = "Lid"
			_22.Size = Vector3.new(3, 0.6, 2)
			_22.Color = BRASS
			_22.Material = Enum.Material.Metal
			_22.Anchored = true
			_22.CanCollide = false
			_22.Parent = model
		end
		do
			local _23 = Instance.new("Part")
			_23.Name = "Prize"
			_23.Shape = Enum.PartType.Ball
			_23.Size = Vector3.new(0.9, 0.9, 0.9)
			_23.Color = find_color(find)
			_23.Material = Enum.Material.Neon
			_23.Anchored = true
			_23.CanCollide = false
			_23.Parent = model
		end
	end
	model.Parent = workspace
	local chest = rivet_as_kids(model, rivet_kids_Chest, false)
	if chest == nil then
		return
	end
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at treasure.rivet:115", @native function()
		for step = 0, 16 do
			local base: CFrame = CFrame.new(at.X, -1.6 + step * 0.15, at.Z)
			rivet_child_sure(chest, "Base").CFrame = base
			rivet_child_sure(chest, "Lid").CFrame = base * CFrame.new(0, 1.1, 0)
			rivet_child_sure(chest, "Prize").CFrame = base * CFrame.new(0, 0.4, 0)
			task.wait(0.04)
		end
		remote_unearthed:FireAllClients(rivet_pack.unearthed(chest, find))
		task.wait(7)
		chest:Destroy()
	end)), chest))
end
local heard: {any} = {}
local function make_detector(player, pack)
	local _24 = pack:FindFirstChild("Detector") ~= nil
	if not _24 then
		local _25
		local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)
		if it__ ~= nil then
			_25 = it__:FindFirstChild("Detector")
		else
			_25 = nil
		end
		_24 = _25 ~= nil
	end
	if _24 then
		return
	end
	local tool = Instance.new("Tool")
	tool.Name = "Detector"
	tool.ToolTip = "Click to dig"
	tool.CanBeDropped = false
	do
		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.3, 0.3, 4)
		handle.Color = BRASS
		handle.Material = Enum.Material.Metal
		handle.CanCollide = false
		do
			do
				local _26 = Instance.new("PointLight")
				_26.Name = "Lamp"
				_26.Color = FAR
				_26.Range = 6
				_26.Brightness = 0
				_26.Parent = handle
			end
			do
				local _27 = Instance.new("Sound")
				_27.Name = "Beep"
				_27.SoundId = "rbxasset://sounds/electronicpingshort.wav"
				_27.Volume = 0.35
				_27.Parent = handle
			end
		end
		handle.Parent = tool
		local coil = Instance.new("Part")
		coil.Name = "Coil"
		coil.Shape = Enum.PartType.Cylinder
		coil.Size = Vector3.new(0.2, 1.8, 1.8)
		coil.CFrame = CFrame.new(0, -0.3, -2.2) * CFrame.Angles(0, 0, math.rad(90))
		coil.Color = Color3.fromRGB(40, 40, 46)
		coil.Material = Enum.Material.Metal
		coil.CanCollide = false
		coil.Massless = true
		coil.Parent = tool
		do
			local _28 = Instance.new("WeldConstraint")
			_28.Part0 = handle
			_28.Part1 = coil
			_28.Parent = tool
		end
	end
	tool.Parent = pack
	rivet_until(tool.Activated:Connect(rivet_thread("`on` at detector.rivet:37", function()
		local _: number? = dig(player)
	end, true)), tool)
end
Players.PlayerAdded:Connect(rivet_thread("`on` at detector.rivet:43", function(player)
	player.CharacterAdded:Connect(rivet_thread("`on` at detector.rivet:44", function(body)
		local character = rivet_wait_kids(body, nil, rivet_kids_Character, "detector.rivet:45")
		if character == nil then
			return
		end
		local pack = rivet_wait_kids(player, "Backpack", "Backpack", "detector.rivet:46")
		if pack == nil then
			return
		end
		make_detector(player, pack)
		rivet_child_sure(character, "Humanoid").WalkSpeed = 18
	end))
end, true))
Players.PlayerRemoving:Connect(rivet_thread("`on` at detector.rivet:52", function(player)
	heard[player] = nil
end, true))
local function listen()
	task.spawn(rivet_thread("`spawn` at detector.rivet:58", @native function()
		while true do
			task.wait(0.2)
			for _, player in Players:GetPlayers() do
				local comber: {any} = Comber.saves[player]
				if comber == nil then
					continue
				end
				local character = rivet_as_kids(player.Character, rivet_kids_Character, false)
				if character == nil then
					continue
				end
				local now: number = if character:FindFirstChild("Detector") ~= nil then beeps(nearest(rivet_child_sure(character, "HumanoidRootPart").Position), comber.level) else 0
				if now ~= (heard[player] or 0) then
					heard[player] = now
					remote_beep:FireClient(player, rivet_pack.beep(now))
				end
			end
		end
	end))
end
build_beach()
bury_all()
listen()
rivet_saved_start({Comber})
return nil
