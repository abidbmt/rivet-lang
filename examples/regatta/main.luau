--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 1149 22 1150 23 1153 24 1162 25 1172 23 1174 28 1175 29 1176 30 1177 31 1178 32 1179 33 1180 34 1181 35 1182 36 1183 37 1184 40 1185 41 1186 40 1187 79 1188 80 1189 81 1190 80 1191 82 1192 80 1193 83 1194 80 1195 79 1196 87 1197 88 1198 89 1199 88 1200 90 1201 88 1202 91 1203 88 1204 87 1205 95 1206 96 1207 97 1208 96 1209 98 1210 96 1211 99 1212 96 1213 95 1214 104 1215 105 1216 106 1217 105 1218 107 1219 105 1220 108 1221 105 1222 104 1223 112 1224 113 1227 114 1228 113 1230 115 1231 113 1232 116 1233 113 1234 117 1235 113 1236 112 1237 121 1238 122 1241 123 1242 122 1244 124 1245 122 1246 125 1247 122 1248 126 1249 122 1250 121 1251 130 1252 131 1253 132 1254 133 1256 135 1257 133 1258 139 1259 140 1262 141 1264 143 1265 144 1267 145 1269 146 1273 150 1275 151 1276 152 1279 155 1280 156 1281 157 1283 159 1284 157 1285 164 1286 165 1287 166 1289 167 1292 168 1295 169 1299 173 1300 169 1301 177 1302 178 1303 179 1304 178 1305 180 1306 178 1307 181 1308 178 1309 182 1310 178 1311 177 1312 186 1313 187 1314 188 1315 187 1316 189 1317 187 1318 190 1319 187 1320 191 1321 187 1322 186 1323 196 1324 197 1325 198 1326 199 1328 201 1329 199 1330 204 1331 205 1332 204 1333 250 1334 251 1335 250 1336 255 1337 256 1338 255 1339 259 1340 260 1341 261 1344 262 1355 263 1365 264 1375 265 1386 261 1387 267 1388 268 1389 269 1390 270 1392 272 1404 275 1405 276 1416 279 1417 280 1418 281 1419 280 1420 282 1421 280 1422 283 1423 280 1424 279 1425 288 1426 289 1427 290 1429 291 1438 292 1443 293 1455 292 1457 291 1458 296 1459 298 1461 299 1462 300 1463 301 1464 302 1466 303 1467 304 1469 306 1470 307 1471 306 1472 310 1473 311 1474 312 1483 311 1484 314 1487 316 1488 317 1489 318 1490 319 1493 322 1494 323 1495 324 1496 325 1500 329 1501 330 1503 333 1504 334 1505 335 1514 367 1515 368 1516 369 1517 370 1518 374 1519 376 1523 377 1524 378 1525 379 1527 381 1528 382 1529 383 1530 384 1533 387 1534 388 1535 389 1537 391 1541 393 1544 394 1545 395 1546 396 1547 397 1548 398 1551 400 1554 375 1565 404 1566 405 1567 406 1571 407 1574 408 1576 409 1577 410 1581 412 1583 415 1584 416 1585 417 1586 416 1587 418 1588 416 1589 419 1590 416 1591 420 1592 416 1593 415 1594 425 1595 426 1596 427 1598 429 1599 430 1600 431 1602 433 1604 434 1605 435 1606 436 1607 437 1608 438 1612 443 1613 444 1614 445 1615 446 1618 449 1619 446 1620 453 1621 454 1622 455 1623 456 1624 457 1625 458 1626 459 1627 460 1629 462 1630 463 1632 465 1633 466 1634 467 1635 468 1636 469 1637 470 1639 472 1640 473 1641 474 1643 476 1644 477 1645 478 1646 479 1649 482 1650 483 1651 484 1652 485 1654 487 1658 494 1659 495 1660 494 1661 718 1662 719 1663 0", {"captain.rivet", 0, "look.rivet", 27, "rules.rivet", 48, "water.rivet", 242, "race.rivet", 338, "screen.rivet", 538, "main.rivet", 714}, debug.info(1, "l") - 12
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
local rivet_err = table.freeze({})
local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err
	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end
	if err then
		return a[2] == b[2]
	end
	return a == b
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
	local function stop()
		rivet_leave(sets, show)
	end
	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, instance)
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
	rivet_join(sets, show)
	run()
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, owner)
end
local rivet_shows = {
	false,
	false,
	false,
	false,
	rivet_set(), -- Captain.coins
	false,
	rivet_set(), -- Captain.wins
}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_show_stage = Instance.new("RemoteEvent")
remote_show_stage.Name = "show_stage"
remote_show_stage.Parent = rivet_remotes
local remote_launch = Instance.new("RemoteEvent")
remote_launch.Name = "launch"
remote_launch.Parent = rivet_remotes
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
local remote_launch_limit = rivet_limit(1)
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
	local cases_Stage = {Entries = 0, Racing = 1, Finished = 2}
	local names_Stage = {"Entries", "Racing", "Finished"}
	local cases_Hull = {Raft = 0, Sloop = 1, Clipper = 2}
	local names_Hull = {"Raft", "Sloop", "Clipper"}
	local cases_Fitting = {Sail = 0, Oars = 1, Flag = 2, Lantern = 3}
	local names_Fitting = {"Sail", "Oars", "Flag", "Lantern"}
	function rivet_pack.show_stage(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, cases_Stage[c1])
		at += 1
		if c1 == "Entries" then
			if at + 48 > room then
				grow(at + 48)
			end
			at = int(at, a1[2])
			at = int(at, a1[3])
			at = int(at, a1[4])
		elseif c1 == "Racing" then
			if at + 64 > room then
				grow(at + 64)
			end
			at = int(at, a1[2])
			at = int(at, a1[3])
			at = int(at, a1[4])
			at = int(at, a1[5])
		elseif c1 == "Finished" then
			if at + 1 > room then
				grow(at + 1)
			end
			if a1[2] == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a1[2])
			end
			if at + 16 > room then
				grow(at + 16)
			end
			at = int(at, a1[3])
		end
		return taken(at)
	end
	function rivet_unpack.launch(b, x)
		if type(b) ~= "buffer" then
			return false
		end
		local len, at = buffer.len(b), 0
		local a1
		do
			if at + 1 > len then
				return false
			end
			local v1
			local t2 = buffer.readu8(b, at)
			at += 1
			if t2 == 1 then
				local n4
				n4, at = readuint(b, at, len)
				if n4 == nil or n4 > 800 or at + n4 > len then
					return false
				end
				local v3 = buffer.readstring(b, at, n4)
				at += n4
				if (utf8.len(v3) or 201) > 200 then
					return false
				end
				v1 = v3
			elseif t2 ~= 0 then
				return false
			end
			if at + 1 > len then
				return false
			end
			local v5 = names_Hull[buffer.readu8(b, at) + 1]
			at += 1
			if v5 == nil then
				return false
			end
			local n7
			n7, at = readuint(b, at, len)
			if n7 == nil or n7 > 200 or n7 > len - at then
				return false
			end
			local v6 = table.create(n7)
			for i8 = 1, n7 do
				if at + 1 > len then
					return false
				end
				local c10 = names_Fitting[buffer.readu8(b, at) + 1]
				at += 1
				if c10 == nil then
					return false
				end
				local v9
				if c10 == "Sail" then
					local v11
					v11, at = readint(b, at, len)
					if v11 == nil then
						return false
					end
					v9 = {"Sail", v11}
				elseif c10 == "Oars" then
					local v12
					v12, at = readint(b, at, len)
					if v12 == nil then
						return false
					end
					v9 = {"Oars", v12}
				elseif c10 == "Flag" then
					if at + 12 > len then
						return false
					end
					local v13 = Color3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
					at += 12
					if (v13.R + v13.G + v13.B) * 0 ~= 0 then
						return false
					end
					v9 = {"Flag", v13}
				else
					v9 = {"Lantern"}
				end
				v6[i8] = v9
			end
			a1 = {name = v1, hull = v5, fittings = v6}
		end
		if at ~= len then
			return false
		end
		return true, a1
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
		return type(raw) == "string" and shape.cases[raw] == true, raw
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
			local key = if shape.key == "int" then tonumber(k) else k
			local key_fits = rivet_decode(shape.key, key)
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
		return true, v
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
			out[tostring(k)] = value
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
local Captain = rivet_saved("Captain", function()
	return {coins = 60, races = 0, wins = 0}
end, {
	{"coins", "int", nil},
	{"races", "int", nil},
	{"wins", "int", nil},
}, rivet_dirty)
local buoy, fit, place_name
Captain.loaded:Connect(rivet_thread("`on` at captain.rivet:22", function(player, captain: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _1 = Instance.new("IntValue")
			_1.Name = "Coins"
			local function _2()
				return captain.coins
			end
			rivet_follow(_1, "Value", _2, rivet_shows[5])
			_1.Parent = folder
		end
		do
			local _3 = Instance.new("IntValue")
			_3.Name = "Wins"
			local function _4()
				return captain.wins
			end
			rivet_follow(_3, "Value", _4, rivet_shows[7])
			_3.Parent = folder
		end
	end
	folder.Parent = player
end, true))
local PANEL: Color3 = Color3.fromRGB(24, 34, 48)
local LIGHT: Color3 = Color3.fromRGB(236, 240, 244)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 118, 128)
local WATER: Color3 = Color3.fromRGB(52, 120, 170)
local SAND: Color3 = Color3.fromRGB(214, 196, 150)
local PLANK: Color3 = Color3.fromRGB(150, 110, 70)
local CANVAS: Color3 = Color3.fromRGB(244, 240, 228)
local BUOY: Color3 = Color3.fromRGB(230, 80, 60)
local PICKED: Color3 = Color3.fromRGB(90, 170, 120)
local function flag_colors()
	return {Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 120, 220), Color3.fromRGB(240, 200, 60), Color3.fromRGB(60, 180, 90), Color3.fromRGB(150, 70, 200)}
end
local function hull_name(hull: string)
	if hull == "Raft" then
		return "Raft"
	elseif hull == "Sloop" then
		return "Sloop"
	else
		return "Clipper"
	end
end
local function slots(hull: string)
	if hull == "Raft" then
		return 3
	elseif hull == "Sloop" then
		return 5
	else
		return 7
	end
end
local function hull_cost(hull: string)
	if hull == "Raft" then
		return 0
	elseif hull == "Sloop" then
		return 20
	else
		return 60
	end
end
local function hull_speed(hull: string)
	if hull == "Raft" then
		return 2
	elseif hull == "Sloop" then
		return 3
	else
		return 4
	end
end
@native local function fitting_name(fitting: {any})
	local _5 = fitting[1]
	if _5 == "Sail" then
		local height = fitting[2]
		return `Sail {height}`
	elseif _5 == "Oars" then
		local pairs = fitting[2]
		return `Oars {pairs}`
	elseif _5 == "Flag" then
		return "Flag"
	else
		return "Lantern"
	end
end
@native local function fitting_cost(fitting: {any})
	local _6 = fitting[1]
	if _6 == "Sail" then
		local height = fitting[2]
		return 8 * height
	elseif _6 == "Oars" then
		local pairs = fitting[2]
		return 12 * pairs
	elseif _6 == "Flag" then
		return 3
	else
		return 5
	end
end
@native local function cost(design: {any})
	local sum: number = hull_cost(design.hull)
	for _, fitting: {any} in design.fittings do
		sum = sum + fitting_cost(fitting)
	end
	return sum
end
@native local function check(design: {any}, coins: number)
	local design_fittings: {any} = design.fittings
	local design_hull: string = design.hull
	if #design_fittings > slots(design_hull) then
		return {rivet_err, `A {hull_name(design_hull)} holds {slots(design_hull)} fittings`}
	end
	for _, fitting: {any} in design_fittings do
		local _7 = fitting[1]
		if _7 == "Sail" and (fitting[2] < 1 or fitting[2] > 3) then
			return {rivet_err, `A sail is 1 to {3} high`}
		elseif _7 == "Oars" and (fitting[2] < 1 or fitting[2] > 3) then
			return {rivet_err, `A boat rows 1 to {3} pairs of oars`}
		else
		end
	end
	local name: string? = design.name
	if name ~= nil then
		if string.len(name) == 0 or utf8.len(name) > 20 then
			return {rivet_err, `A name is 1 to {20} letters`}
		end
	end
	local price: number = cost(design)
	if price > coins then
		return {rivet_err, `This boat costs {price} coins and you have {coins}`}
	end
	return price
end
@native local function speed(design: {any}, wind: number)
	local push: number = hull_speed(design.hull)
	local design_fittings_: {any} = design.fittings
	for _, fitting: {any} in design_fittings_ do
		local _8 = fitting[1]
		if _8 == "Sail" then
			local height = fitting[2]
			push += 1.5 * height * wind
		elseif _8 == "Oars" then
			local pairs = fitting[2]
			push += 2.5 * pairs
		else
		end
	end
	return push / (1 + 0.1 * #design_fittings_)
end
local function prize(place: number)
	if place == 1 then
		return 60
	elseif place == 2 then
		return 35
	elseif place == 3 then
		return 20
	else
		return 8
	end
end
local function wind_name(wind: number)
	if wind == 0 then
		return "Calm"
	elseif wind == 1 then
		return "Light wind"
	elseif wind == 2 then
		return "Fresh wind"
	else
		return "Gale"
	end
end
@native local function without_last(list: {any})
	local kept: {any} = {}
	for i = 1, #list - 1 do
		table.insert(kept, list[i] or rivet_past_end(list, i))
	end
	return kept
end
local function boat(hull: string, fittings: {any})
	return {name = nil, hull = hull, fittings = fittings}
end
@native local function lane_x(lane: number)
	return (lane - 4.5) * 11
end
local function spot(lane: number, along: number)
	return CFrame.new(lane_x(lane), 1.6, -120 + along)
end
@native local function build_lake()
	Lighting.ClockTime = 17.5
	local folder_ = Instance.new("Folder")
	folder_.Name = "Lake"
	do
		do
			local _9 = Instance.new("Part")
			_9.Name = "Water"
			_9.Size = Vector3.new(140, 1, 340)
			_9.CFrame = CFrame.new(0, 0.5, 0)
			_9.Color = WATER
			_9.Material = Enum.Material.SmoothPlastic
			_9.Transparency = 0.15
			_9.Anchored = true
			_9.Parent = folder_
		end
		do
			local _10 = Instance.new("Part")
			_10.Name = "Shore"
			_10.Size = Vector3.new(160, 1, 40)
			_10.CFrame = CFrame.new(0, 0.6, -154)
			_10.Color = SAND
			_10.Material = Enum.Material.Sand
			_10.Anchored = true
			_10.Parent = folder_
		end
		do
			local _11 = Instance.new("Part")
			_11.Name = "Dock"
			_11.Size = Vector3.new(94, 1, 8)
			_11.CFrame = CFrame.new(0, 1.2, -129)
			_11.Color = PLANK
			_11.Material = Enum.Material.WoodPlanks
			_11.Anchored = true
			_11.Parent = folder_
		end
		do
			local _12 = Instance.new("SpawnLocation")
			_12.Size = Vector3.new(10, 1, 6)
			_12.CFrame = CFrame.new(0, 1, -142)
			_12.Anchored = true
			_12.Neutral = true
			_12.Transparency = 1
			_12.CanCollide = false
			_12.Parent = folder_
		end
	end
	folder_.Parent = workspace
	for lane = 0, 8 do
		local x: number = lane_x(lane) + 5.5
		buoy(Vector3.new(x, 1, -110))
		buoy(Vector3.new(x, 1, 120))
	end
	do
		local _13 = Instance.new("Part")
		_13.Name = "Finish"
		_13.Size = Vector3.new(88, 0.2, 1)
		_13.CFrame = CFrame.new(0, 1.1, 120)
		_13.Color = GOLD
		_13.Material = Enum.Material.Neon
		_13.Anchored = true
		_13.CanCollide = false
		_13.Parent = workspace
	end
end
@native function buoy(at: vector)
	do
		local _14 = Instance.new("Part")
		_14.Name = "Buoy"
		_14.Shape = Enum.PartType.Ball
		_14.Size = Vector3.new(1.6, 1.6, 1.6)
		_14.CFrame = CFrame.new(at)
		_14.Color = BUOY
		_14.Anchored = true
		_14.Parent = workspace
	end
end
local function hull_size(hull: string)
	if hull == "Raft" then
		return Vector3.new(5, 0.8, 7)
	elseif hull == "Sloop" then
		return Vector3.new(5, 1.4, 10)
	else
		return Vector3.new(6, 1.6, 14)
	end
end
@native local function build_boat(design: {any}, name: string, lane: number)
	local size: vector = hull_size(design.hull)
	local boat_ = Instance.new("Model")
	boat_.Name = name
	local hull = Instance.new("Part")
	hull.Name = "Hull"
	hull.Size = size
	hull.CFrame = spot(lane, 0)
	hull.Color = PLANK
	hull.Material = if design.hull == "Raft" then Enum.Material.WoodPlanks else Enum.Material.Wood
	hull.Anchored = true
	hull.CanCollide = false
	do
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 200, 0, 30)
		billboardgui.StudsOffset = Vector3.new(0, 9, 0)
		billboardgui.MaxDistance = 200
		do
			do
				local _15 = Instance.new("TextLabel")
				_15.Text = name
				_15.Size = UDim2.new(1, 0, 1, 0)
				_15.BackgroundTransparency = 1
				_15.TextColor3 = CANVAS
				_15.TextStrokeTransparency = 0.3
				_15.TextScaled = true
				_15.Font = Enum.Font.BuilderSansBold
				_15.Parent = billboardgui
			end
		end
		billboardgui.Parent = hull
	end
	hull.Parent = boat_
	boat_.PrimaryPart = hull
	local design_fittings__: {any} = design.fittings
	local count: number = #design_fittings__
	local slot: number = 0
	for _, fitting: {any} in design_fittings__ do
		slot += 1
		local size_Z: number = size.Z
		local z: number = size_Z / 2 - size_Z * slot / (count + 1)
		local at: CFrame = hull.CFrame * CFrame.new(0, size.Y / 2, z)
		fit(boat_, fitting, at)
	end
	boat_.Parent = workspace
	return boat_
end
@native function fit(boat_, fitting: {any}, at: CFrame)
	local function part(name: string, size: vector, offset: CFrame, color: Color3)
		local _16 = Instance.new("Part")
		_16.Name = name
		_16.Size = size
		_16.CFrame = at * offset
		_16.Color = color
		_16.Anchored = true
		_16.CanCollide = false
		_16.Parent = boat_
		return _16
	end
	local _17 = fitting[1]
	if _17 == "Sail" then
		local height = fitting[2]
		local tall: number = 3 + 2.5 * height
		part("Mast", Vector3.new(0.3, tall, 0.3), CFrame.new(0, tall / 2, 0), PLANK)
		local sail = part("Sail", Vector3.new(4, tall - 1.5, 0.15), CFrame.new(0, tall / 2 + 0.5, -0.3), CANVAS)
		sail.Material = Enum.Material.Fabric
	elseif _17 == "Oars" then
		local pairs = fitting[2]
		for i = 1, pairs do
			local z: number = (i - (pairs + 1) / 2) * 0.9
			part("Oar", Vector3.new(7, 0.2, 0.3), CFrame.new(0, 0.2, z) * CFrame.Angles(0, 0, 0.25), PLANK)
			part("Oar", Vector3.new(7, 0.2, 0.3), CFrame.new(0, 0.2, z) * CFrame.Angles(0, 0, -0.25), PLANK)
		end
	elseif _17 == "Flag" then
		local color = fitting[2]
		part("Pole", Vector3.new(0.2, 4, 0.2), CFrame.new(0, 2, 0), PLANK)
		part("Flag", Vector3.new(0.1, 1.2, 1.8), CFrame.new(0, 3.4, -0.9), color)
	else
		local lamp = part("Lantern", Vector3.new(0.8, 1, 0.8), CFrame.new(0, 0.5, 0), GOLD)
		lamp.Material = Enum.Material.Neon
		do
			local _18 = Instance.new("PointLight")
			_18.Color = GOLD
			_18.Range = 14
			_18.Brightness = 2
			_18.Parent = lamp
		end
	end
end
local entries: {any} = {}
local wind: number = 1
local open: boolean = true
local finished: number = 0
@native local function launch(player, design: {any})
	local captain: {any} = Captain.saves[player]
	if captain == nil then
		return
	end
	if not open then
		remote_tell:FireClient(player, "The race is on: launch for the next one")
		return
	end
	for _, entry: {any} in entries do
		if entry.player == player then
			remote_tell:FireClient(player, `{entry.name} is already at the dock`)
			return
		end
	end
	if #entries >= 8 then
		remote_tell:FireClient(player, "The dock is full: launch for the next race")
		return
	end
	local captain_coins: number = captain.coins
	local _19 = check(design, captain_coins)
	if type(_19) ~= "table" then
		local price = _19
		captain.coins = captain_coins - price
		rivet_show(rivet_shows[5])
		rivet_dirty(Captain, captain)
		local lane: number = #entries + 1
		local name: string = design.name or `{player.Name}'s {hull_name(design.hull)}`
		local boat_ = build_boat(design, name, lane)
		table.insert(entries, {player = player, boat = boat_, name = name, lane = lane, speed = speed(design, wind), gust = 1, along = 0, place = 0})
		remote_tell:FireClient(player, `{name} waits in lane {lane}, for {price} coins`)
	else
		local why = _19[2]
		remote_tell:FireClient(player, why)
	end
end
remote_launch.OnServerEvent:Connect(rivet_thread("remote `launch`", function(player, ...)
	if not remote_launch_limit(player) then
		return
	end
	local rivet_ok, design = rivet_unpack.launch(...)
	if not rivet_ok then
		return
	end
	rivet_heard(player, "launch", "v", design)
	launch(player, design)
end, true))
local function arrive(entry: {any})
	local won: number = prize(entry.place)
	local captain: {any} = Captain.saves[entry.player]
	if captain == nil then
		return
	end
	captain.coins += won
	rivet_show(rivet_shows[5])
	rivet_dirty(Captain, captain)
	captain.races += 1
	rivet_dirty(Captain, captain)
	if entry.place == 1 then
		captain.wins += 1
		rivet_show(rivet_shows[7])
		rivet_dirty(Captain, captain)
	end
	remote_tell:FireClient(entry.player, `{entry.name} came in {place_name(entry.place)}: +{won} coins`)
end
function place_name(place: number)
	if place == 1 then
		return "first"
	elseif place == 2 then
		return "second"
	elseif place == 3 then
		return "third"
	else
		return `{place}th`
	end
end
RunService.Heartbeat:Connect(rivet_thread("`on` at race.rivet:87", @native function(dt: number)
	if open then
		return
	end
	for _, entry: {any} in entries do
		if entry.place > 0 then
			continue
		end
		local entry_along: number = math.min(240, entry.along + entry.speed * entry.gust * dt)
		entry.along = entry_along
		entry.boat:PivotTo(spot(entry.lane, entry_along))
		if entry.along >= 240 then
			finished += 1
			entry.place = finished
			arrive(entry)
		end
	end
end, true))
@native local function winner()
	for _, entry: {any} in entries do
		if entry.place == 1 then
			return entry.name
		end
	end
	return nil
end
local function run_races()
	task.spawn(rivet_thread("`spawn` at race.rivet:116", @native function()
		while true do
			wind = math.random(0, 3)
			open = true
			for left = 0, 24 do
				remote_show_stage:FireAllClients(rivet_pack.show_stage({"Entries", wind, 25 - left, #entries}))
				task.wait(1)
			end
			if #entries == 0 then
				continue
			end
			finished = 0
			open = false
			local seconds: number = 0
			while finished < #entries and seconds < 60 do
				for _, entry: {any} in entries do
					entry.gust = 0.8 + 0.4 * math.random()
				end
				remote_show_stage:FireAllClients(rivet_pack.show_stage({"Racing", wind, seconds, finished, #entries}))
				task.wait(1)
				seconds += 1
			end
			open = true
			for _, entry: {any} in entries do
				if entry.place == 0 then
					remote_tell:FireClient(entry.player, `{entry.name} did not finish in {60} seconds`)
				end
			end
			remote_show_stage:FireAllClients(rivet_pack.show_stage({"Finished", winner(), wind}))
			task.wait(6)
			for _, entry: {any} in entries do
				entry.boat:Destroy()
			end
			table.clear(entries)
		end
	end))
end
local function sloop(fittings: {any})
	return {name = nil, hull = "Sloop", fittings = fittings}
end
build_lake()
run_races()
rivet_saved_start({Captain})
return nil
