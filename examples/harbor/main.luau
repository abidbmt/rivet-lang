--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_ring, rivet_stamp, rivet_said
do
	local map, files, shift = "1 0 1000 302 1010 0 1011 18 1012 19 1013 24 1014 25 1017 34 1018 35 1019 34 1020 38 1021 39 1022 40 1023 39 1024 41 1025 39 1026 42 1027 39 1028 43 1029 39 1030 44 1031 39 1032 45 1033 39 1034 46 1035 39 1036 38 1037 51 1038 52 1039 53 1040 52 1041 54 1042 52 1043 55 1044 52 1045 56 1046 52 1047 57 1048 52 1049 58 1050 52 1051 59 1052 52 1053 51 1054 64 1055 65 1057 66 1058 65 1059 67 1060 65 1061 68 1062 65 1063 69 1064 65 1065 70 1066 65 1067 71 1068 65 1069 72 1070 65 1071 74 1072 65 1073 78 1074 79 1075 80 1076 79 1077 81 1078 79 1079 82 1080 79 1081 83 1082 79 1083 84 1084 79 1085 85 1086 79 1087 86 1088 79 1089 78 1090 91 1091 92 1092 93 1097 97 1098 98 1099 99 1100 98 1101 100 1102 98 1103 101 1104 98 1105 102 1106 98 1107 103 1108 98 1109 104 1110 98 1111 105 1112 98 1113 97 1114 110 1115 111 1118 110 1119 115 1120 116 1121 115 1122 125 1123 126 1124 127 1126 129 1127 127 1128 133 1129 134 1132 135 1133 134 1134 139 1135 140 1136 139 1137 144 1138 145 1139 144 1140 148 1141 149 1142 148 1143 153 1144 154 1145 155 1146 156 1148 158 1149 156 1150 161 1151 162 1152 161 1153 174 1154 175 1155 176 1156 177 1158 179 1159 180 1160 181 1161 182 1162 183 1165 186 1167 187 1169 189 1170 187 1171 193 1172 194 1173 195 1174 196 1175 197 1176 198 1177 199 1178 200 1181 203 1182 200 1183 206 1184 207 1185 208 1186 209 1188 211 1189 209 1190 214 1191 215 1192 216 1193 217 1194 218 1197 221 1198 218 1199 325 1200 327 1204 328 1205 329 1206 330 1208 332 1209 333 1210 334 1211 335 1213 337 1216 338 1218 339 1220 326 1229 342 1230 343 1233 344 1242 345 1252 343 1254 350 1255 351 1256 352 1257 353 1258 354 1259 355 1260 356 1261 357 1262 358 1263 359 1264 361 1265 362 1266 363 1267 362 1268 364 1269 362 1270 365 1271 362 1272 366 1273 362 1274 367 1275 362 1276 368 1277 362 1278 369 1279 362 1280 361 1281 374 1282 375 1283 374 1284 386 1285 387 1286 388 1287 389 1288 391 1289 392 1290 391 1291 396 1292 397 1293 398 1297 400 1302 401 1306 405 1307 406 1308 407 1309 408 1313 409 1314 410 1316 411 1317 412 1319 414 1320 415 1321 416 1325 417 1328 418 1332 423 1333 425 1337 426 1347 427 1348 428 1349 429 1351 431 1352 432 1353 433 1355 435 1359 436 1360 437 1363 438 1365 439 1366 440 1369 424 1378 443 1379 444 1381 447 1382 448 1383 449 1384 450 1385 451 1386 452 1389 455 1390 456 1391 457 1392 458 1396 472 1397 475 1398 477 1402 478 1404 479 1405 480 1407 482 1417 483 1418 484 1419 485 1421 487 1422 488 1423 489 1425 491 1426 492 1427 493 1429 495 1430 496 1431 497 1432 498 1433 499 1434 500 1435 501 1436 502 1437 503 1438 504 1439 505 1440 506 1441 507 1442 509 1443 510 1444 511 1445 512 1446 513 1447 514 1448 515 1449 516 1450 517 1451 518 1452 519 1455 476 1467 523 1468 524 1472 525 1473 526 1475 529 1476 530 1477 531 1478 532 1479 533 1481 535 1485 536 1486 537 1488 538 1492 539 1495 540 1496 541 1497 542 1500 544 1501 545 1503 548 1504 549 1505 550 1506 551 1507 552 1508 553 1509 554 1510 555 1511 556 1512 557 1513 558 1514 559 1515 560 1516 562 1517 563 1520 567 1521 568 1523 574 1524 575 1525 576 1528 577 1539 578 1549 579 1559 580 1570 576 1571 582 1572 583 1573 584 1575 586 1576 587 1578 590 1579 591 1588 592 1589 593 1590 594 1591 595 1592 596 1593 597 1594 598 1595 599 1596 600 1597 602 1598 603 1606 592 1608 608 1609 609 1619 610 1629 611 1638 612 1647 613 1654 614 1658 615 1668 616 1670 617 1675 614 1677 613 1679 623 1680 624 1681 625 1685 626 1686 627 1687 628 1688 629 1692 630 1693 631 1694 632 1695 624 1696 623 1697 637 1698 638 1706 639 1711 640 1724 641 1735 639 1737 638 1739 791 1740 792 1741 0", {"rules.rivet", 0, "angler.rivet", 298, "look.rivet", 347, "market.rivet", 382, "fishing.rivet", 461, "harbor.rivet", 569, "screen.rivet", 644, "main.rivet", 787}, debug.info(1, "l") - 12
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
	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`).
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096
	do
		local first = table.create(4, false)
		local row = first
		for _ = 2, 12 do
			row[1] = table.create(4, false)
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
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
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
				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end
				local rows, row, now = {}, rivet_ring, os.clock()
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
local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end
	return n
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
	rivet_set(), -- wants
	rivet_set(), -- wanted
	rivet_set(), -- chest
	false,
	false,
	false,
	false,
	rivet_set(), -- Angler.coins
	rivet_set(), -- Angler.landed
	false,
	false,
	false,
	rivet_set(), -- the entries of every [Fish: int]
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
local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)
	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end
	return c
end
local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_buy_rod = Instance.new("RemoteEvent")
remote_buy_rod.Name = "buy_rod"
remote_buy_rod.Parent = rivet_remotes
local remote_sell = Instance.new("RemoteEvent")
remote_sell.Name = "sell"
remote_sell.Parent = rivet_remotes
local remote_cast = Instance.new("RemoteEvent")
remote_cast.Name = "cast"
remote_cast.Parent = rivet_remotes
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
local remote_buy_rod_limit = rivet_limit(2)
local remote_sell_limit = rivet_limit(2)
local remote_cast_limit = rivet_limit(4)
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
local rivet_shape_Catch = {}
rivet_shape_Catch.fields = {
	{"fish", {cases = {"Sardine", "Mackerel", "Cod", "Salmon", "Tuna", "Swordfish", "Moonfish"}}, nil},
	{"weight", "number", nil},
}
local Angler = rivet_saved("Angler", function()
	return {coins = 0, rod = 1, bucket = {}, caught = {}, landed = 0, record = nil}
end, {
	{"coins", "int", nil},
	{"rod", "int", nil},
	{"bucket", {list = rivet_shape_Catch}, nil},
	{"caught", {key = {cases = {"Sardine", "Mackerel", "Cod", "Salmon", "Tuna", "Swordfish", "Moonfish"}}, map = "int"}, nil},
	{"landed", "int", nil},
	{"record", {maybe = rivet_shape_Catch}, nil},
}, rivet_dirty)
local end_line, reel, splash, post, stall, price_row, chest_box
local STALL: vector = Vector3.new(-34, 0, 14)
local CHEST: vector = Vector3.new(7, 3, -16)
local function in_water(at: vector)
	local at_Z: number = at.Z
	return at_Z < -12 and at_Z > -170 and math.abs(at.X) < 118 and at.Y < 3
end
local function fishes()
	return {0, 1, 2, 3, 4, 5, 6}
end
local function fish_name(fish: number)
	if fish == 0 then
		return "Sardine"
	elseif fish == 1 then
		return "Mackerel"
	elseif fish == 2 then
		return "Cod"
	elseif fish == 3 then
		return "Salmon"
	elseif fish == 4 then
		return "Tuna"
	elseif fish == 5 then
		return "Swordfish"
	else
		return "Moonfish"
	end
end
local function rarity(fish: number)
	if fish == 0 then
		return 0
	elseif fish == 1 then
		return 1
	elseif fish == 2 then
		return 2
	elseif fish == 3 then
		return 3
	elseif fish == 4 then
		return 4
	elseif fish == 5 then
		return 5
	else
		return 6
	end
end
local function chance(fish: number, rod: number)
	local base: number
	if fish == 0 then
		base = 40
	elseif fish == 1 then
		base = 30
	elseif fish == 2 then
		base = 18
	elseif fish == 3 then
		base = 8
	elseif fish == 4 then
		base = 3
	elseif fish == 5 then
		base = 1
	else
		base = 0.2
	end
	return base * (1 + (rod - 1) * rarity(fish) / 4)
end
local function weight_range(fish: number)
	if fish == 0 then
		return Vector3.new(0.1, 0.3, 0)
	elseif fish == 1 then
		return Vector3.new(0.4, 1.2, 0)
	elseif fish == 2 then
		return Vector3.new(2, 8, 0)
	elseif fish == 3 then
		return Vector3.new(3, 12, 0)
	elseif fish == 4 then
		return Vector3.new(20, 80, 0)
	elseif fish == 5 then
		return Vector3.new(50, 200, 0)
	else
		return Vector3.new(1, 3, 0)
	end
end
local function weigh(fish: number, roll: number)
	local range: vector = weight_range(fish)
	local range_X: number = range.X
	local _1 = math.round((range_X + (range.Y - range_X) * roll) * 10)
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return math.max(0.1, _1 / 10)
end
local function per_kg(fish: number)
	if fish == 0 then
		return 20
	elseif fish == 1 then
		return 12
	elseif fish == 2 then
		return 5
	elseif fish == 3 then
		return 6
	elseif fish == 4 then
		return 3
	elseif fish == 5 then
		return 2
	else
		return 400
	end
end
local function worth(c: {any}, want_: number)
	local _2 = math.round(c.weight * per_kg(c.fish) * want_ / 100)
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	return math.max(1, _2)
end
local function tax(sale: number)
	return sale * 10 // 100
end
local function share(chest: number, people: number)
	if people == 0 then
		return {each = 0, left = chest}
	end
	return {each = chest // (if people == 0 then rivet_nonzero(0, "//") else people), left = chest % (if people == 0 then rivet_nonzero(0, "%") else people)}
end
@native local function drift(want_: number, roll: number)
	local _3 = want_ + (100 - want_) // 4 + math.round((roll - 0.5) * 30)
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	local pushed: number = _3
	return math.clamp(pushed, 60, 180)
end
local function bite_wait(rod: number, roll: number)
	return (2 + roll * 5) * (1 - (rod - 1) * 0.12)
end
local function bite_window(rod: number)
	return 1.2 + rod * 0.25
end
local function bucket_size(rod: number)
	return 6 + rod * 2
end
@native local function rod_price(rod: number)
	local p: number = 60
	for _ = 3, rod do
		p = p * 5 // 2
	end
	return p
end
local function title(caught: number)
	return if caught >= 200 then "Harbor master" else if caught >= 60 then "Skipper" else if caught >= 15 then "Angler" else "Deckhand"
end
@native local function pick(items: {any}, chance_, roll: number)
	local all: number = 0
	for _, item in items do
		all = all + chance_(item)
	end
	local left: number = roll * all
	for _, item in items do
		left = left - chance_(item)
		if left < 0 then
			return item
		end
	end
	local items_len: number = #items
	if items_len == 0 then
		return nil
	end
	return items[items_len] or rivet_past_end(items, items_len)
end
@native local function best(items: {any}, score)
	local top = nil
	local high: number = 0
	for _, item in items do
		local s: number = score(item)
		if top == nil or s > high then
			top = item
			high = s
		end
	end
	return top
end
@native local function total(items: {any}, value)
	local sum: number = 0
	for _, item in items do
		sum = sum + value(item)
	end
	return sum
end
@native local function count(items: {any}, keep)
	local n: number = 0
	for _, item in items do
		if keep(item) then
			n += 1
		end
	end
	return n
end
local function buy_rod(player)
	local angler: {any} = Angler.saves[player]
	if angler == nil then
		return
	end
	if angler.rod >= 5 then
		remote_tell:FireClient(player, "Your rod is the best on the coast")
		return
	end
	local price: number = rod_price(angler.rod + 1)
	if angler.coins < price then
		remote_tell:FireClient(player, `The next rod costs {price} coins`)
		return
	end
	angler.coins -= price
	rivet_show(rivet_shows[9])
	rivet_dirty(Angler, angler)
	angler.rod += 1
	rivet_dirty(Angler, angler)
	remote_tell:FireClient(player, "A new rod: fish bite sooner, hold longer, and rarer ones find you")
end
remote_buy_rod.OnServerEvent:Connect(rivet_thread("remote `buy_rod`", function(player)
	if not remote_buy_rod_limit(player) then
		return
	end
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	buy_rod(player)
end, true, nil, 1))
rivet_said[1] = {"buy_rod", false}
Angler.loaded:Connect(rivet_thread("`on` at angler.rivet:44", function(player, angler: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _4 = Instance.new("IntValue")
			_4.Name = "Coins"
			local function _5()
				return angler.coins
			end
			rivet_follow(_4, "Value", _5, rivet_shows[9])
			_4.Parent = folder
		end
		do
			local _6 = Instance.new("IntValue")
			_6.Name = "Fish"
			local function _7()
				return angler.landed
			end
			rivet_follow(_6, "Value", _7, rivet_shows[10])
			_6.Parent = folder
		end
	end
	folder.Parent = player
end, true))
local PANEL: Color3 = Color3.fromRGB(22, 30, 42)
local LIGHT: Color3 = Color3.fromRGB(238, 234, 222)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(96, 100, 112)
local SEA: Color3 = Color3.fromRGB(36, 92, 128)
local SAND: Color3 = Color3.fromRGB(214, 190, 140)
local WOOD: Color3 = Color3.fromRGB(110, 80, 54)
local AWNING: Color3 = Color3.fromRGB(196, 72, 60)
local FLOAT: Color3 = Color3.fromRGB(240, 240, 240)
local BITE: Color3 = Color3.fromRGB(255, 70, 50)
local function fish_color(fish: number)
	if fish == 0 then
		return Color3.fromRGB(170, 190, 210)
	elseif fish == 1 then
		return Color3.fromRGB(80, 150, 140)
	elseif fish == 2 then
		return Color3.fromRGB(170, 150, 110)
	elseif fish == 3 then
		return Color3.fromRGB(240, 130, 110)
	elseif fish == 4 then
		return Color3.fromRGB(70, 90, 150)
	elseif fish == 5 then
		return Color3.fromRGB(120, 120, 200)
	else
		return Color3.fromRGB(250, 240, 160)
	end
end
local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local wants: {any} = {}
local wanted: number = 2
local chest: number = 0
local last_cast: {any} = {}
@native local function want(fish: number)
	return wants[fish] or 100
end
@native local function move_market()
	for _, fish: number in fishes() do
		wants[fish] = drift(want(fish), math.random())
		rivet_show(rivet_shows[14], rivet_shows[2])
		rivet_dirty(Angler)
	end
	local function _8(f: number)
		return if f == wanted then 0 else 1
	end
	wanted = pick(fishes(), _8, math.random()) or 2
	rivet_show(rivet_shows[3])
	wants[wanted] = 180
	rivet_show(rivet_shows[14], rivet_shows[2])
	rivet_dirty(Angler)
end
@native local function share_chest()
	local now: number = os.clock()
	local anglers: {any} = Players:GetPlayers()
	local function _9(p)
		return now - (last_cast[p] or -1000) < 90
	end
	local fishing: number = count(anglers, _9)
	local parts: {any} = share(chest, fishing)
	chest = parts.left
	rivet_show(rivet_shows[4])
	if parts.each == 0 then
		return
	end
	for _, player in anglers do
		if now - (last_cast[player] or -1000) < 90 then
			local angler: {any} = Angler.saves[player]
			if angler == nil then
				continue
			end
			angler.coins += parts.each
			rivet_show(rivet_shows[9])
			rivet_dirty(Angler, angler)
			remote_tell:FireClient(player, `The harbor chest shares out: +{parts.each} coins`)
		end
	end
end
local function sell(player)
	local angler: {any} = Angler.saves[player]
	if angler == nil then
		return
	end
	local root
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)
	if it_ ~= nil then
		root = rivet_child_sure(it_, "HumanoidRootPart")
	else
		root = nil
	end
	if root == nil then
		return
	end
	if vector.magnitude(root.Position - STALL) > 20 then
		remote_tell:FireClient(player, "Walk to the market stall on the beach to sell")
		return
	end
	if #angler.bucket == 0 then
		remote_tell:FireClient(player, "Your bucket is empty")
		return
	end
	local function _10(c: {any})
		return worth(c, want(c.fish))
	end
	local sale: number = total(angler.bucket, _10)
	local cut: number = tax(sale)
	angler.coins += sale - cut
	rivet_show(rivet_shows[9])
	rivet_dirty(Angler, angler)
	chest += cut
	rivet_show(rivet_shows[4])
	remote_tell:FireClient(player, `Sold {#angler.bucket} fish for {sale - cut} coins, and {cut} to the harbor chest`)
	table.clear(angler.bucket)
	rivet_dirty(Angler, angler)
end
remote_sell.OnServerEvent:Connect(rivet_thread("remote `sell`", function(player)
	if not remote_sell_limit(player) then
		return
	end
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	sell(player)
end, true, nil, 2))
rivet_said[2] = {"sell", false}
Players.PlayerRemoving:Connect(rivet_thread("`on` at market.rivet:61", function(player)
	last_cast[player] = nil
end, true))
local function open_market()
	move_market()
	task.spawn(rivet_thread("`spawn` at market.rivet:67", @native function()
		while true do
			task.wait(30)
			move_market()
		end
	end))
	task.spawn(rivet_thread("`spawn` at market.rivet:73", @native function()
		while true do
			task.wait(90)
			share_chest()
		end
	end))
end
local lines: {any} = {}
local function cast(player, at: vector)
	local angler: {any} = Angler.saves[player]
	if angler == nil then
		return
	end
	local line: {any}? = lines[player]
	if line ~= nil then
		reel(player, angler, line)
		return
	end
	local root
	local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)
	if it__ ~= nil then
		root = rivet_child_sure(it__, "HumanoidRootPart")
	else
		root = nil
	end
	if root == nil then
		return
	end
	if not in_water(at) then
		remote_tell:FireClient(player, "Click the sea to cast")
		return
	end
	if vector.magnitude(at - root.Position) > 70 then
		remote_tell:FireClient(player, "That is too far to cast: walk out along the pier")
		return
	end
	if #angler.bucket >= bucket_size(angler.rod) then
		remote_tell:FireClient(player, "Your bucket is full: sell at the market stall")
		return
	end
	last_cast[player] = os.clock()
	local spot: vector = Vector3.new(at.X, 0.7, at.Z)
	local float = Instance.new("Part")
	float.Name = "Float"
	float.Shape = Enum.PartType.Ball
	float.Size = Vector3.new(0.9, 0.9, 0.9)
	float.CFrame = CFrame.new(spot)
	float.Color = FLOAT
	float.Material = Enum.Material.SmoothPlastic
	float.Anchored = true
	float.CanCollide = false
	float.CanQuery = false
	float.Parent = workspace
	local line: {any} = {float = float, biting = false}
	lines[player] = line
	local rod: number = angler.rod
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at fishing.rivet:51", function()
		task.wait(bite_wait(rod, math.random()))
		line.biting = true
		float.Color = BITE
		float.CFrame = CFrame.new(spot - Vector3.new(0, 0.35, 0))
		task.wait(bite_window(rod))
		remote_tell:FireClient(player, "It got away. Click as soon as the float dips")
		end_line(player)
	end)), float))
end
remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", function(player, at)
	if not remote_cast_limit(player) then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, at
	cast(player, at)
end, true, nil, 3))
rivet_said[3] = {"cast", false, "v"}
function end_line(player)
	local line: {any} = lines[player]
	if line == nil then
		return
	end
	lines[player] = nil
	line.float:Destroy()
end
function reel(player, angler: {any}, line: {any})
	end_line(player)
	if not line.biting then
		remote_tell:FireClient(player, "Too soon: wait for the float to dip")
		return
	end
	local function _11(f: number)
		return chance(f, angler.rod)
	end
	local fish: number = pick(fishes(), _11, math.random()) or 0
	local caught: {any} = {fish = fish, weight = weigh(fish, math.random())}
	table.insert(angler.bucket, caught)
	rivet_dirty(Angler, angler)
	local angler_caught: {any} = angler.caught
	angler_caught[fish] = (angler_caught[fish] or 0) + 1
	rivet_show(rivet_shows[14])
	rivet_dirty(Angler, angler)
	angler.landed += 1
	rivet_show(rivet_shows[10])
	rivet_dirty(Angler, angler)
	local record_: {any}? = angler.record
	if record_ == nil or worth(caught, 100) > worth(record_ or caught, 100) then
		angler.record = caught
		rivet_dirty(Angler, angler)
	end
	remote_tell:FireClient(player, `A {caught.weight} kg {fish_name(fish)}!`)
	splash(line.float.Position, fish)
end
function splash(at: vector, fish: number)
	local drop = Instance.new("Part")
	drop.Name = "Splash"
	drop.Shape = Enum.PartType.Ball
	drop.Size = Vector3.new(2.4, 2.4, 2.4)
	drop.CFrame = CFrame.new(at + Vector3.new(0, 0.6, 0))
	drop.Color = fish_color(fish)
	drop.Material = Enum.Material.Neon
	drop.Transparency = 0.35
	drop.Anchored = true
	drop.CanCollide = false
	drop.CanQuery = false
	drop.Parent = workspace
	task.delay(0.6, rivet_thread("`after` at fishing.rivet:101", function()
		drop:Destroy()
	end, true))
end
Players.PlayerRemoving:Connect(rivet_thread("`on` at fishing.rivet:106", function(player)
	end_line(player)
end, true))
@native local function build_harbor()
	Lighting.ClockTime = 17.6
	local harbor = Instance.new("Folder")
	harbor.Name = "Harbor"
	do
		do
			local _12 = Instance.new("Part")
			_12.Name = "Sea"
			_12.Size = Vector3.new(240, 1, 160)
			_12.CFrame = CFrame.new(0, 0, -92)
			_12.Color = SEA
			_12.Material = Enum.Material.Glass
			_12.Transparency = 0.2
			_12.Anchored = true
			_12.Parent = harbor
		end
		do
			local _13 = Instance.new("Part")
			_13.Name = "Beach"
			_13.Size = Vector3.new(240, 0.8, 90)
			_13.CFrame = CFrame.new(0, 0.4, 33)
			_13.Color = SAND
			_13.Material = Enum.Material.Sand
			_13.Anchored = true
			_13.Parent = harbor
		end
		do
			local _14 = Instance.new("Part")
			_14.Name = "Pier"
			_14.Size = Vector3.new(10, 1, 74)
			_14.CFrame = CFrame.new(0, 2.5, -45)
			_14.Color = WOOD
			_14.Material = Enum.Material.WoodPlanks
			_14.Anchored = true
			_14.Parent = harbor
		end
		do
			local _15 = Instance.new("Part")
			_15.Name = "Steps"
			_15.Size = Vector3.new(10, 1, 8)
			_15.CFrame = CFrame.new(0, 1.5, -5)
			_15.Color = WOOD
			_15.Material = Enum.Material.WoodPlanks
			_15.Anchored = true
			_15.Parent = harbor
		end
	end
	harbor.Parent = workspace
	for i = 0, 7 do
		post(Vector3.new(-5.5, 0, -12 - i * 10), harbor)
		post(Vector3.new(5.5, 0, -12 - i * 10), harbor)
	end
	stall(harbor)
	chest_box(harbor)
end
@native function post(at: vector, harbor)
	do
		local _16 = Instance.new("Part")
		_16.Name = "Post"
		_16.Size = Vector3.new(1, 7, 1)
		_16.CFrame = CFrame.new(at + Vector3.new(0, 2, 0))
		_16.Color = WOOD
		_16.Anchored = true
		_16.Parent = harbor
	end
	local part = Instance.new("Part")
	part.Name = "Lamp"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1, 1, 1)
	part.CFrame = CFrame.new(at + Vector3.new(0, 6, 0))
	part.Color = GOLD
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	do
		do
			local _17 = Instance.new("PointLight")
			_17.Color = GOLD
			_17.Range = 12
			_17.Brightness = 1
			_17.Parent = part
		end
	end
	part.Parent = harbor
end
function stall(harbor)
	do
		local _18 = Instance.new("Part")
		_18.Name = "Counter"
		_18.Size = Vector3.new(14, 3.5, 4)
		_18.CFrame = CFrame.new(STALL + Vector3.new(0, 2.5, 0))
		_18.Color = WOOD
		_18.Material = Enum.Material.WoodPlanks
		_18.Anchored = true
		_18.Parent = harbor
	end
	do
		local _19 = Instance.new("Part")
		_19.Name = "Awning"
		_19.Size = Vector3.new(16, 0.6, 8)
		_19.CFrame = CFrame.new(STALL + Vector3.new(0, 9, 1))
		_19.Color = AWNING
		_19.Material = Enum.Material.Fabric
		_19.Anchored = true
		_19.Parent = harbor
	end
	do
		local _20 = Instance.new("Part")
		_20.Name = "Pole"
		_20.Size = Vector3.new(0.6, 8, 0.6)
		_20.CFrame = CFrame.new(STALL + Vector3.new(-7, 5, 4))
		_20.Color = WOOD
		_20.Anchored = true
		_20.Parent = harbor
	end
	do
		local _21 = Instance.new("Part")
		_21.Name = "Pole"
		_21.Size = Vector3.new(0.6, 8, 0.6)
		_21.CFrame = CFrame.new(STALL + Vector3.new(7, 5, 4))
		_21.Color = WOOD
		_21.Anchored = true
		_21.Parent = harbor
	end
	local part_ = Instance.new("Part")
	part_.Name = "Board"
	part_.Size = Vector3.new(12, 8, 0.4)
	part_.CFrame = CFrame.new(STALL + Vector3.new(0, 9, -3))
	part_.Color = PANEL
	part_.Anchored = true
	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Back
		surfacegui.CanvasSize = Vector2.new(480, 320)
		do
			do
				local _22 = Instance.new("TextLabel")
				_22.Text = "Market: coins a kilogram"
				_22.Size = UDim2.new(1, 0, 0, 40)
				_22.BackgroundTransparency = 1
				_22.TextColor3 = GOLD
				_22.TextScaled = true
				_22.Font = Enum.Font.BuilderSansBold
				_22.Parent = surfacegui
			end
			do
				for i = 1, #fishes() do
					local _23 = fishes()
					price_row(_23[i] or rivet_past_end(_23, i), i).Parent = surfacegui
				end
			end
		end
		surfacegui.Parent = part_
	end
	part_.Parent = harbor
end
function price_row(fish: number, i: number)
	local _24 = Instance.new("TextLabel")
	local function _25()
		return `{fish_name(fish)}   {per_kg(fish) * (wants[fish] or 100) // 100}{if fish == wanted then "   wanted!" else ""}`
	end
	rivet_follow(_24, "Text", _25, rivet_shows[2], rivet_shows[3], rivet_shows[14])
	_24.Position = UDim2.new(0, 16, 0, 4 + i * 38)
	_24.Size = UDim2.new(1, -32, 0, 34)
	_24.BackgroundTransparency = 1
	local function _26()
		return if fish == wanted then GOLD else fish_color(fish)
	end
	rivet_follow(_24, "TextColor3", _26, rivet_shows[3])
	_24.TextScaled = true
	_24.TextXAlignment = Enum.TextXAlignment.Left
	_24.Font = Enum.Font.BuilderSans
	return _24
end
function chest_box(harbor)
	local part__ = Instance.new("Part")
	part__.Name = "Chest"
	part__.Size = Vector3.new(3, 2, 2)
	part__.CFrame = CFrame.new(CHEST)
	part__.Color = Color3.fromRGB(150, 100, 50)
	part__.Material = Enum.Material.Wood
	part__.Anchored = true
	do
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 220, 0, 50)
		billboardgui.StudsOffset = Vector3.new(0, 3, 0)
		billboardgui.MaxDistance = 120
		do
			do
				local _27 = Instance.new("TextLabel")
				local function _28()
					return `Harbor chest: {chest} coins`
				end
				rivet_follow(_27, "Text", _28, rivet_shows[4])
				_27.Size = UDim2.new(1, 0, 0.6, 0)
				_27.BackgroundTransparency = 1
				_27.TextColor3 = GOLD
				_27.TextScaled = true
				_27.Font = Enum.Font.BuilderSansBold
				_27.Parent = billboardgui
			end
			do
				local _29 = Instance.new("TextLabel")
				_29.Text = `shared every {90} s among anglers`
				_29.Position = UDim2.new(0, 0, 0.6, 0)
				_29.Size = UDim2.new(1, 0, 0.4, 0)
				_29.BackgroundTransparency = 1
				_29.TextColor3 = LIGHT
				_29.TextScaled = true
				_29.Parent = billboardgui
			end
		end
		billboardgui.Parent = part__
	end
	part__.Parent = harbor
end
build_harbor()
open_market()
rivet_saved_start({Angler})
return nil
