--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 976 302 986 0 987 18 988 19 989 24 990 25 993 34 994 35 995 34 996 38 997 39 998 40 999 39 1000 41 1001 39 1002 42 1003 39 1004 43 1005 39 1006 44 1007 39 1008 45 1009 39 1010 46 1011 39 1012 38 1013 51 1014 52 1015 53 1016 52 1017 54 1018 52 1019 55 1020 52 1021 56 1022 52 1023 57 1024 52 1025 58 1026 52 1027 59 1028 52 1029 51 1030 64 1031 65 1033 66 1034 65 1035 67 1036 65 1037 68 1038 65 1039 69 1040 65 1041 70 1042 65 1043 71 1044 65 1045 72 1046 65 1047 74 1048 65 1049 78 1050 79 1051 80 1052 79 1053 81 1054 79 1055 82 1056 79 1057 83 1058 79 1059 84 1060 79 1061 85 1062 79 1063 86 1064 79 1065 78 1066 91 1067 92 1068 93 1073 97 1074 98 1075 99 1076 98 1077 100 1078 98 1079 101 1080 98 1081 102 1082 98 1083 103 1084 98 1085 104 1086 98 1087 105 1088 98 1089 97 1090 110 1091 111 1094 110 1095 115 1096 116 1097 115 1098 125 1099 126 1100 127 1102 129 1103 127 1104 133 1105 134 1108 135 1109 134 1110 139 1111 140 1112 139 1113 144 1114 145 1115 144 1116 148 1117 149 1118 148 1119 153 1120 154 1121 155 1122 156 1124 158 1125 156 1126 161 1127 162 1128 161 1129 174 1130 175 1131 176 1132 177 1134 179 1135 180 1136 181 1137 182 1138 183 1141 186 1143 187 1145 189 1146 187 1147 193 1148 194 1149 195 1150 196 1151 197 1152 198 1153 199 1154 200 1157 203 1158 200 1159 206 1160 207 1161 208 1162 209 1164 211 1165 209 1166 214 1167 215 1168 216 1169 217 1170 218 1173 221 1174 218 1175 325 1176 327 1180 328 1181 329 1182 330 1184 332 1185 333 1186 334 1187 335 1189 337 1192 338 1194 339 1196 326 1203 342 1204 343 1207 344 1216 345 1226 343 1228 350 1229 351 1230 352 1231 353 1232 354 1233 355 1234 356 1235 357 1236 358 1237 359 1238 361 1239 362 1240 363 1241 362 1242 364 1243 362 1244 365 1245 362 1246 366 1247 362 1248 367 1249 362 1250 368 1251 362 1252 369 1253 362 1254 361 1255 374 1256 375 1257 374 1258 386 1259 387 1260 388 1261 389 1262 391 1263 392 1264 391 1265 396 1266 397 1267 398 1271 400 1276 401 1280 405 1281 406 1282 407 1283 408 1287 409 1288 410 1290 411 1291 412 1293 414 1294 415 1295 416 1299 417 1302 418 1306 423 1307 425 1311 426 1321 427 1322 428 1323 429 1325 431 1326 432 1327 433 1329 435 1333 436 1334 437 1337 438 1339 439 1340 440 1343 424 1350 443 1351 444 1353 447 1354 448 1355 449 1356 450 1357 451 1358 452 1361 455 1362 456 1363 457 1364 458 1368 472 1369 475 1370 477 1374 478 1376 479 1377 480 1379 482 1389 483 1390 484 1391 485 1393 487 1394 488 1395 489 1397 491 1398 492 1399 493 1401 495 1402 496 1403 497 1404 498 1405 499 1406 500 1407 501 1408 502 1409 503 1410 504 1411 505 1412 506 1413 507 1414 509 1415 510 1416 511 1417 512 1418 513 1419 514 1420 515 1421 516 1422 517 1423 518 1424 519 1427 476 1437 523 1438 524 1442 525 1443 526 1445 529 1446 530 1447 531 1448 532 1449 533 1451 535 1455 536 1456 537 1458 538 1462 539 1465 540 1466 541 1467 542 1470 544 1471 545 1473 548 1474 549 1475 550 1476 551 1477 552 1478 553 1479 554 1480 555 1481 556 1482 557 1483 558 1484 559 1485 560 1486 562 1487 563 1490 567 1491 568 1493 574 1494 575 1495 576 1498 577 1509 578 1519 579 1529 580 1540 576 1541 582 1542 583 1543 584 1545 586 1546 587 1548 590 1549 591 1558 592 1559 593 1560 594 1561 595 1562 596 1563 597 1564 598 1565 599 1566 600 1567 602 1568 603 1576 592 1578 608 1579 609 1589 610 1599 611 1608 612 1617 613 1624 614 1628 615 1638 616 1640 617 1645 614 1647 613 1649 623 1650 624 1651 625 1655 626 1656 627 1657 628 1658 629 1662 630 1663 631 1664 632 1665 624 1666 623 1667 637 1668 638 1676 639 1681 640 1694 641 1705 639 1707 638 1709 791 1710 792 1711 0", {"rules.rivet", 0, "angler.rivet", 298, "look.rivet", 347, "market.rivet", 382, "fishing.rivet", 461, "harbor.rivet", 569, "screen.rivet", 644, "main.rivet", 787}, debug.info(1, "l") - 12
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
local rivet_shape_Catch = {}
rivet_shape_Catch.fields = {
	{"fish", {cases = {Sardine = true, Mackerel = true, Cod = true, Salmon = true, Tuna = true, Swordfish = true, Moonfish = true}}, nil},
	{"weight", "number", nil},
}
local Angler = rivet_saved("Angler", function()
	return {coins = 0, rod = 1, bucket = {}, caught = {}, landed = 0, record = nil}
end, {
	{"coins", "int", nil},
	{"rod", "int", nil},
	{"bucket", {list = rivet_shape_Catch}, nil},
	{"caught", {key = {cases = {Sardine = true, Mackerel = true, Cod = true, Salmon = true, Tuna = true, Swordfish = true, Moonfish = true}}, map = "int"}, nil},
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
	return {"Sardine", "Mackerel", "Cod", "Salmon", "Tuna", "Swordfish", "Moonfish"}
end
local function fish_name(fish: string)
	if fish == "Sardine" then
		return "Sardine"
	elseif fish == "Mackerel" then
		return "Mackerel"
	elseif fish == "Cod" then
		return "Cod"
	elseif fish == "Salmon" then
		return "Salmon"
	elseif fish == "Tuna" then
		return "Tuna"
	elseif fish == "Swordfish" then
		return "Swordfish"
	else
		return "Moonfish"
	end
end
local function rarity(fish: string)
	if fish == "Sardine" then
		return 0
	elseif fish == "Mackerel" then
		return 1
	elseif fish == "Cod" then
		return 2
	elseif fish == "Salmon" then
		return 3
	elseif fish == "Tuna" then
		return 4
	elseif fish == "Swordfish" then
		return 5
	else
		return 6
	end
end
local function chance(fish: string, rod: number)
	local base: number
	if fish == "Sardine" then
		base = 40
	elseif fish == "Mackerel" then
		base = 30
	elseif fish == "Cod" then
		base = 18
	elseif fish == "Salmon" then
		base = 8
	elseif fish == "Tuna" then
		base = 3
	elseif fish == "Swordfish" then
		base = 1
	else
		base = 0.2
	end
	return base * (1 + (rod - 1) * rarity(fish) / 4)
end
local function weight_range(fish: string)
	if fish == "Sardine" then
		return Vector3.new(0.1, 0.3, 0)
	elseif fish == "Mackerel" then
		return Vector3.new(0.4, 1.2, 0)
	elseif fish == "Cod" then
		return Vector3.new(2, 8, 0)
	elseif fish == "Salmon" then
		return Vector3.new(3, 12, 0)
	elseif fish == "Tuna" then
		return Vector3.new(20, 80, 0)
	elseif fish == "Swordfish" then
		return Vector3.new(50, 200, 0)
	else
		return Vector3.new(1, 3, 0)
	end
end
local function weigh(fish: string, roll: number)
	local range: vector = weight_range(fish)
	local range_X: number = range.X
	local _1 = math.round((range_X + (range.Y - range_X) * roll) * 10)
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return math.max(0.1, _1 / 10)
end
local function per_kg(fish: string)
	if fish == "Sardine" then
		return 20
	elseif fish == "Mackerel" then
		return 12
	elseif fish == "Cod" then
		return 5
	elseif fish == "Salmon" then
		return 6
	elseif fish == "Tuna" then
		return 3
	elseif fish == "Swordfish" then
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
	rivet_heard(player, "buy_rod", "")
	buy_rod(player)
end, true))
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
local function fish_color(fish: string)
	if fish == "Sardine" then
		return Color3.fromRGB(170, 190, 210)
	elseif fish == "Mackerel" then
		return Color3.fromRGB(80, 150, 140)
	elseif fish == "Cod" then
		return Color3.fromRGB(170, 150, 110)
	elseif fish == "Salmon" then
		return Color3.fromRGB(240, 130, 110)
	elseif fish == "Tuna" then
		return Color3.fromRGB(70, 90, 150)
	elseif fish == "Swordfish" then
		return Color3.fromRGB(120, 120, 200)
	else
		return Color3.fromRGB(250, 240, 160)
	end
end
local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local wants: {any} = {}
local wanted: string = "Cod"
local chest: number = 0
local last_cast: {any} = {}
@native local function want(fish: string)
	return wants[fish] or 100
end
@native local function move_market()
	for _, fish: string in fishes() do
		wants[fish] = drift(want(fish), math.random())
		rivet_show(rivet_shows[14], rivet_shows[2])
		rivet_dirty(Angler)
	end
	local function _8(f: string)
		return if f == wanted then 0 else 1
	end
	wanted = pick(fishes(), _8, math.random()) or "Cod"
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
	rivet_heard(player, "sell", "")
	sell(player)
end, true))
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
	rivet_heard(player, "cast", "v", at)
	cast(player, at)
end, true))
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
	local function _11(f: string)
		return chance(f, angler.rod)
	end
	local fish: string = pick(fishes(), _11, math.random()) or "Sardine"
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
function splash(at: vector, fish: string)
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
function price_row(fish: string, i: number)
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
