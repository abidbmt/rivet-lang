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
	local map, files, shift = "1 0 966 18 967 19 968 24 969 25 972 34 973 35 974 34 975 38 976 39 977 40 978 39 979 41 980 39 981 42 982 39 983 43 984 39 985 44 986 39 987 45 988 39 989 46 990 39 991 38 992 51 993 52 994 53 995 52 996 54 997 52 998 55 999 52 1000 56 1001 52 1002 57 1003 52 1004 58 1005 52 1006 59 1007 52 1008 51 1009 64 1010 65 1012 66 1013 65 1014 67 1015 65 1016 68 1017 65 1018 69 1019 65 1020 70 1021 65 1022 71 1023 65 1024 72 1025 65 1026 74 1027 65 1028 78 1029 79 1030 80 1031 79 1032 81 1033 79 1034 82 1035 79 1036 83 1037 79 1038 84 1039 79 1040 85 1041 79 1042 86 1043 79 1044 78 1045 91 1046 92 1047 93 1052 97 1053 98 1054 99 1055 98 1056 100 1057 98 1058 101 1059 98 1060 102 1061 98 1062 103 1063 98 1064 104 1065 98 1066 105 1067 98 1068 97 1069 110 1070 111 1073 110 1074 115 1075 116 1076 115 1077 125 1078 126 1079 127 1081 129 1082 127 1083 133 1084 134 1087 135 1088 134 1089 139 1090 140 1091 139 1092 144 1093 145 1094 144 1095 148 1096 149 1097 148 1098 153 1099 154 1100 155 1101 156 1103 158 1104 156 1105 161 1106 162 1107 161 1108 174 1109 175 1110 176 1111 177 1113 179 1114 180 1115 181 1116 182 1117 183 1120 186 1122 187 1124 189 1125 187 1126 193 1127 194 1128 195 1129 196 1130 197 1131 198 1132 199 1133 200 1136 203 1137 200 1138 206 1139 207 1140 208 1141 209 1143 211 1144 209 1145 214 1146 215 1147 216 1148 217 1149 218 1152 221 1153 218 1154 325 1155 327 1159 328 1160 329 1161 330 1163 332 1164 333 1165 334 1166 335 1168 337 1171 338 1173 339 1175 326 1182 342 1183 343 1186 344 1195 345 1205 343 1207 350 1208 351 1209 352 1210 353 1211 354 1212 355 1213 356 1214 357 1215 358 1216 359 1217 361 1218 362 1219 363 1220 362 1221 364 1222 362 1223 365 1224 362 1225 366 1226 362 1227 367 1228 362 1229 368 1230 362 1231 369 1232 362 1233 361 1234 374 1235 375 1236 374 1237 386 1238 387 1239 388 1240 389 1241 391 1242 392 1243 391 1244 396 1245 397 1246 398 1250 400 1255 401 1259 405 1260 406 1261 407 1262 408 1266 409 1267 410 1269 411 1270 412 1272 414 1273 415 1274 416 1278 417 1281 418 1285 423 1286 425 1290 426 1300 427 1301 428 1302 429 1304 431 1305 432 1306 433 1308 435 1312 436 1313 437 1316 438 1318 439 1319 440 1322 424 1329 443 1330 444 1332 447 1333 448 1334 449 1335 450 1336 451 1337 452 1340 455 1341 456 1342 457 1343 458 1347 472 1348 475 1349 477 1353 478 1355 479 1356 480 1358 482 1368 483 1369 484 1370 485 1372 487 1373 488 1374 489 1376 491 1377 492 1378 493 1380 495 1381 496 1382 497 1383 498 1384 499 1385 500 1386 501 1387 502 1388 503 1389 504 1390 505 1391 506 1392 507 1393 509 1394 510 1395 511 1396 512 1397 513 1398 514 1399 515 1400 516 1401 517 1402 518 1403 519 1406 476 1416 523 1417 524 1421 525 1422 526 1424 529 1425 530 1426 531 1427 532 1428 533 1430 535 1434 536 1435 537 1437 538 1441 539 1444 540 1445 541 1446 542 1449 544 1450 545 1452 548 1453 549 1454 550 1455 551 1456 552 1457 553 1458 554 1459 555 1460 556 1461 557 1462 558 1463 559 1464 560 1465 562 1466 563 1469 567 1470 568 1472 574 1473 575 1474 576 1477 577 1488 578 1498 579 1508 580 1519 576 1520 582 1521 583 1522 584 1524 586 1525 587 1527 590 1528 591 1537 592 1538 593 1539 594 1540 595 1541 596 1542 597 1543 598 1544 599 1545 600 1546 602 1547 603 1555 592 1557 608 1558 609 1568 610 1578 611 1587 612 1596 613 1603 614 1607 615 1617 616 1619 617 1624 614 1626 613 1628 623 1629 624 1630 625 1634 626 1635 627 1636 628 1637 629 1641 630 1642 631 1643 632 1644 624 1645 623 1646 637 1647 638 1655 639 1660 640 1673 641 1684 639 1686 638 1688 791 1689 792 1690 0", {"rules.rivet", 0, "angler.rivet", 298, "look.rivet", 347, "market.rivet", 382, "fishing.rivet", 461, "harbor.rivet", 569, "screen.rivet", 644, "main.rivet", 787}, debug.info(1, "l") - 12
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
