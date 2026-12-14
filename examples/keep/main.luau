--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 906 1 907 2 908 3 909 4 910 5 911 6 912 7 913 8 914 9 915 12 916 13 917 12 918 23 919 24 920 25 921 26 922 27 923 28 924 29 925 30 926 31 927 32 928 33 929 34 930 36 931 37 934 49 935 50 936 49 937 53 938 54 939 55 940 54 941 56 942 54 943 57 944 54 945 53 946 61 947 62 948 63 949 62 950 64 951 62 952 65 953 62 954 61 955 69 956 70 957 69 958 73 959 74 960 73 961 77 962 78 963 77 964 81 965 82 966 81 967 86 968 87 970 88 971 87 972 89 973 87 974 90 975 87 976 92 977 93 979 95 980 93 981 106 982 107 983 106 984 124 985 126 989 127 990 128 991 129 993 130 994 131 996 133 998 134 1000 135 1002 125 1012 138 1013 139 1016 140 1025 141 1035 139 1037 154 1038 155 1039 156 1040 155 1041 157 1042 155 1043 158 1044 155 1045 159 1046 155 1047 154 1048 164 1049 165 1050 166 1051 165 1052 167 1053 165 1054 168 1055 165 1056 169 1057 165 1058 164 1059 173 1060 174 1061 175 1062 174 1063 176 1064 174 1065 177 1066 174 1067 178 1068 174 1069 173 1070 182 1071 183 1072 184 1073 183 1074 185 1075 183 1076 186 1077 183 1078 187 1079 183 1080 182 1081 191 1082 192 1083 193 1084 192 1085 194 1086 192 1087 195 1088 192 1089 196 1090 192 1091 191 1092 200 1093 201 1094 202 1095 201 1096 203 1097 201 1098 204 1099 201 1100 205 1101 201 1102 200 1103 209 1104 210 1105 211 1106 210 1107 212 1108 210 1109 213 1110 210 1111 214 1112 210 1113 209 1114 220 1115 242 1116 243 1117 244 1118 246 1119 247 1120 248 1121 249 1122 250 1123 251 1124 252 1125 253 1126 254 1127 255 1128 256 1129 258 1130 259 1143 249 1144 261 1146 264 1147 265 1149 266 1151 268 1152 269 1153 270 1155 272 1156 273 1160 274 1161 275 1163 276 1165 277 1167 278 1168 279 1170 281 1173 285 1174 286 1175 287 1177 289 1179 293 1180 294 1181 295 1182 296 1183 297 1185 299 1187 300 1188 301 1189 302 1190 303 1193 305 1194 306 1196 307 1197 308 1202 312 1203 313 1204 314 1207 317 1221 333 1222 335 1223 336 1225 339 1226 340 1228 341 1230 343 1231 344 1232 345 1233 344 1234 348 1235 349 1239 350 1246 351 1247 352 1249 354 1250 352 1251 358 1252 359 1253 360 1254 361 1255 362 1256 363 1257 364 1258 365 1259 366 1260 367 1261 368 1262 370 1263 371 1266 385 1267 387 1271 388 1275 389 1276 390 1277 391 1278 392 1280 394 1281 395 1282 396 1283 397 1284 398 1285 399 1286 400 1289 403 1293 404 1294 405 1296 406 1298 408 1299 409 1300 410 1302 386 1312 414 1313 416 1317 417 1321 418 1322 419 1323 420 1324 421 1326 423 1327 424 1328 425 1329 426 1330 427 1331 428 1332 429 1336 415 1343 478 1344 479 1345 480 1346 482 1347 483 1348 482 1349 486 1350 487 1351 486 1352 491 1353 492 1354 493 1355 494 1357 496 1358 497 1359 498 1362 501 1363 502 1364 503 1367 506 1368 507 1370 509 1371 507 1372 512 1373 513 1374 514 1375 515 1377 517 1379 521 1380 522 1381 523 1382 524 1383 525 1385 527 1387 528 1388 529 1389 530 1390 531 1394 532 1397 533 1400 536 1401 537 1403 539 1404 537 1405 542 1406 543 1407 544 1408 545 1412 546 1413 547 1417 549 1418 550 1421 551 1423 552 1425 554 1428 557 1430 560 1431 561 1433 562 1434 563 1435 564 1436 565 1437 566 1438 567 1439 568 1440 569 1441 570 1442 571 1445 574 1446 575 1448 577 1449 578 1451 580 1452 581 1453 582 1456 585 1457 586 1458 587 1459 588 1461 591 1462 592 1463 593 1464 594 1465 595 1466 596 1468 598 1469 599 1470 600 1473 605 1474 607 1475 608 1476 609 1477 610 1478 611 1479 612 1480 613 1484 618 1485 619 1487 838 1488 839 1489 838 1490 843 1492 844 1493 845 1494 846 1495 847 1496 848 1497 849 1498 850 1499 843 1500 852 1501 853 1502 854 1503 855 1504 856 1505 857 1509 858 1510 859 1514 860 1515 862 1516 863 1526 864 1531 865 1533 866 1537 867 1538 868 1539 869 1540 870 1541 871 1542 872 1543 865 1546 864 1548 852 1549 876 1551 877 1552 878 1553 879 1554 880 1555 881 1556 882 1557 883 1558 876 1559 885 1561 886 1562 887 1563 888 1564 889 1565 885 1566 891 1567 892 1568 893 1569 894 1571 895 1572 896 1573 897 1574 898 1575 899 1576 900 1577 901 1578 894 1581 906 1582 907 1584 0", {"look.rivet", 0, "hero.rivet", 39, "monsters.rivet", 143, "powers.rivet", 318, "round.rivet", 432, "screen.rivet", 620, "main.rivet", 833}, debug.info(1, "l") - 12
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
		return tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(started: string, f: (...any) -> ...any, timed: boolean?): (...any) -> ()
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
	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] then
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
	rivet_set(), -- heart
	false,
	false,
	false,
	false,
	rivet_set(), -- Hero.best_wave
	false,
	false,
	rivet_set(), -- Hero.wins
}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_nova_cooled = Instance.new("RemoteEvent")
remote_nova_cooled.Name = "nova_cooled"
remote_nova_cooled.Parent = rivet_remotes
local remote_bolt = Instance.new("RemoteEvent")
remote_bolt.Name = "bolt"
remote_bolt.Parent = rivet_remotes
local remote_nova = Instance.new("RemoteEvent")
remote_nova.Name = "nova"
remote_nova.Parent = rivet_remotes
local remote_show_round = Instance.new("RemoteEvent")
remote_show_round.Name = "show_round"
remote_show_round.Parent = rivet_remotes
local remote_show_board = Instance.new("RemoteEvent")
remote_show_board.Name = "show_board"
remote_show_board.Parent = rivet_remotes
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
local remote_buy_limit = rivet_limit(6)
local remote_bolt_limit = rivet_limit(10)
local remote_nova_limit = rivet_limit(2)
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
local Hero = rivet_saved("Hero", function()
	return {coins = 0, levels = {}, best_wave = 0, wins = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {Bolt = true, Nova = true, Haste = true}}, map = "int"}, nil},
	{"best_wave", "int", nil},
	{"wins", "int", nil},
	{"kills", "int", nil},
}, rivet_dirty)
local bolt_damage, nova_radius, bolt_wait
local GOLD = Color3.fromRGB(240, 196, 80)
local EMBER = Color3.fromRGB(255, 110, 50)
local FROST = Color3.fromRGB(120, 200, 255)
local STONE = Color3.fromRGB(78, 74, 84)
local PANEL = Color3.fromRGB(28, 26, 34)
local GREEN = Color3.fromRGB(70, 170, 100)
local GREY = Color3.fromRGB(92, 92, 100)
local RED = Color3.fromRGB(200, 60, 60)
local LIGHT = Color3.fromRGB(240, 236, 228)
local function short(n)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local function flash(at, color_, size_)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size_, size_, size_)
	part.CFrame = CFrame.new(at)
	part.Color = color_
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace
	task.delay(0.2, rivet_thread("`after` at look.rivet:36", function()
		part:Destroy()
	end, true))
end
local function powers()
	return {"Bolt", "Nova", "Haste"}
end
local function power_name(power)
	if power == "Bolt" then
		return "Bolt"
	elseif power == "Nova" then
		return "Nova"
	else
		return "Haste"
	end
end
local function power_says(power, level_)
	if power == "Bolt" then
		return `{bolt_damage(level_)} damage a click`
	elseif power == "Nova" then
		return `{nova_radius(level_)} studs around you, Q`
	else
		return `bolt every {bolt_wait(level_)} s`
	end
end
function bolt_damage(level_)
	return 6 + level_ * 4
end
function nova_radius(level_)
	return 10 + level_ * 2
end
local function nova_damage(level_)
	return 15 + level_ * 5
end
function bolt_wait(level_)
	return math.max(0.15, 0.6 - level_ * 0.05)
end
local function price(power, level_)
	local p
	if power == "Bolt" then
		p = 20
	elseif power == "Nova" then
		p = 30
	else
		p = 25
	end
	for _ = 3, level_ do
		p = p * 3 // 2
	end
	return p
end
local function level(hero, power)
	return hero.levels[power] or 1
end
local function buy(player, power)
	local hero = Hero.saves[player]
	if hero == nil then
		return
	end
	local now = level(hero, power)
	local cost = price(power, now + 1)
	local hero_coins = hero.coins
	if hero_coins < cost then
		remote_tell:FireClient(player, `{power_name(power)} {now + 1}: {short(cost)} coins, and you have {short(hero_coins)}`)
		return
	end
	hero.coins -= cost
	rivet_dirty(Hero, hero)
	hero.levels[power] = now + 1
	rivet_dirty(Hero, hero)
	remote_tell:FireClient(player, `{power_name(power)} {now + 1}: {power_says(power, now + 1)}`)
end
remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player, power)
	if not remote_buy_limit(player) then
		return
	end
	if not (power == "Bolt" or power == "Nova" or power == "Haste") then
		return
	end
	rivet_heard(player, "buy", "e", power)
	buy(player, power)
end, true))
Hero.loaded:Connect(rivet_thread("`on` at hero.rivet:99", function(player, hero)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _1 = Instance.new("IntValue")
			_1.Name = "Wins"
			local function _2()
				return hero.wins
			end
			rivet_follow(_1, "Value", _2, rivet_shows[10])
			_1.Parent = folder
		end
		do
			local _3 = Instance.new("IntValue")
			_3.Name = "Best wave"
			local function _4()
				return hero.best_wave
			end
			rivet_follow(_3, "Value", _4, rivet_shows[7])
			_3.Parent = folder
		end
	end
	folder.Parent = player
end, true))
local function kind_name(kind)
	if kind == "Grunt" then
		return "Grunt"
	elseif kind == "Runner" then
		return "Runner"
	elseif kind == "Brute" then
		return "Brute"
	else
		return "Boss"
	end
end
local function speed(kind)
	if kind == "Grunt" then
		return 7
	elseif kind == "Runner" then
		return 13
	elseif kind == "Brute" then
		return 4.5
	else
		return 3
	end
end
local function toughness(kind)
	if kind == "Grunt" then
		return 30
	elseif kind == "Runner" then
		return 18
	elseif kind == "Brute" then
		return 120
	else
		return 900
	end
end
local function reward(kind)
	if kind == "Grunt" then
		return 3
	elseif kind == "Runner" then
		return 4
	elseif kind == "Brute" then
		return 10
	else
		return 60
	end
end
local function bite(kind)
	if kind == "Grunt" then
		return 4
	elseif kind == "Runner" then
		return 3
	elseif kind == "Brute" then
		return 12
	else
		return 40
	end
end
local function size(kind)
	if kind == "Grunt" then
		return Vector3.new(3, 4, 3)
	elseif kind == "Runner" then
		return Vector3.new(2, 3, 2)
	elseif kind == "Brute" then
		return Vector3.new(5, 6, 5)
	else
		return Vector3.new(9, 11, 9)
	end
end
local function color(kind)
	if kind == "Grunt" then
		return Color3.fromRGB(110, 160, 70)
	elseif kind == "Runner" then
		return Color3.fromRGB(220, 200, 60)
	elseif kind == "Brute" then
		return Color3.fromRGB(150, 70, 60)
	else
		return Color3.fromRGB(110, 40, 140)
	end
end
local GATES = {Vector3.new(0, 0, -76), Vector3.new(76, 0, 0), Vector3.new(0, 0, 76), Vector3.new(-76, 0, 0)}
local monsters = {}
local heart = 400
local scores = {}
local function spawn_monster(kind, gate)
	local tall = size(kind).Y
	local at = (GATES[gate] or rivet_past_end(GATES, gate)) + Vector3.new(math.random(-8, 8), tall / 2, math.random(-8, 8))
	local part = Instance.new("Part")
	part.Name = kind_name(kind)
	part.Size = size(kind)
	part.CFrame = CFrame.new(at)
	part.Color = color(kind)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Eye"
			_5.Shape = Enum.PartType.Ball
			_5.Size = Vector3.new(1, 1, 1)
			_5.Color = EMBER
			_5.Material = Enum.Material.Neon
			_5.Anchored = true
			_5.CanCollide = false
			_5.CFrame = CFrame.new(at + Vector3.new(0, tall / 4, -size(kind).Z / 2))
			_5.Parent = part
		end
	end
	part.Parent = workspace
	table.insert(monsters, {kind = kind, part = part, position = at, health = toughness(kind), next_bite = 0})
end
local function hurt(monster, damage, by)
	local monster_health = monster.health
	if monster_health <= 0 then
		return
	end
	monster.health = monster_health - damage
	if monster.health > 0 then
		return
	end
	flash(monster.position, EMBER, size(monster.kind).Y)
	local hero = Hero.saves[by]
	if hero == nil then
		return
	end
	local coins = reward(monster.kind)
	hero.coins += coins
	rivet_dirty(Hero, hero)
	hero.kills += 1
	rivet_dirty(Hero, hero)
	local score = scores[by]
	if score ~= nil then
		score.kills += 1
		score.coins += coins
	else
		scores[by] = {kills = 1, coins = coins}
	end
end
local function clear_monsters()
	for _, monster in monsters do
		monster.part:Destroy()
	end
	table.clear(monsters)
end
RunService.Heartbeat:Connect(rivet_thread("`on` at monsters.rivet:150", function(dt)
	local now = os.clock()
	for _, monster in monsters do
		if monster.health <= 0 then
			continue
		end
		local monster_position = monster.position
		local flat = Vector3.new(-monster_position.X, 0, -monster_position.Z)
		local away = vector.magnitude(flat)
		if away > 8 then
			monster.position = monster_position + vector.normalize(flat) * math.min(speed(monster.kind) * dt, away - 8)
			local monster_position_ = monster.position
			monster.part.CFrame = CFrame.lookAt(monster_position_, monster_position_ + flat)
		elseif now >= monster.next_bite and heart > 0 then
			monster.next_bite = now + 1
			heart = heart - bite(monster.kind)
			rivet_show(rivet_shows[2])
			if heart < 0 then
				heart = 0
				rivet_show(rivet_shows[2])
			end
		end
	end
	for _, monster in monsters do
		if monster.health <= 0 then
			monster.part:Destroy()
		end
	end
	do
		local _6 = 0
		for _7 = 1, #monsters do
			local monster = monsters[_7]
			if monster.health > 0 then
				_6 += 1
				monsters[_6] = monster
			end
		end
		for _7 = #monsters, _6 + 1, -1 do
			monsters[_7] = nil
		end
	end
end, true))
local ready = {}
Players.PlayerRemoving:Connect(rivet_thread("`on` at powers.rivet:17", function(player)
	ready[player] = nil
end, true))
local function ready_of(player)
	local r = ready[player]
	if r ~= nil then
		return r
	end
	local r = {bolt = 0, nova = 0}
	ready[player] = r
	return r
end
local function root_of(player)
	local character = player.Character
	if character == nil then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid ~= nil and not humanoid:IsA("Humanoid") then
		humanoid = nil
	end
	if humanoid == nil then
		return nil
	end
	if humanoid.Health <= 0 then
		return nil
	end
	return humanoid.RootPart
end
local function beam(from, to)
	local middle = (from + to) / 2
	local part = Instance.new("Part")
	part.Size = Vector3.new(0.3, 0.3, vector.magnitude(to - from))
	part.CFrame = CFrame.lookAt(middle, to)
	part.Color = FROST
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace
	task.delay(0.12, rivet_thread("`after` at powers.rivet:52", function()
		part:Destroy()
	end, true))
end
local function bolt(player, at)
	local hero = Hero.saves[player]
	if hero == nil then
		return
	end
	local root = root_of(player)
	if root == nil then
		return
	end
	local r = ready_of(player)
	local now = os.clock()
	if now < r.bolt then
		return
	end
	local target = nil
	local nearest = 7
	for _, monster in monsters do
		local d = vector.magnitude(monster.position - at)
		if monster.health > 0 and d < nearest then
			target = monster
			nearest = d
		end
	end
	local monster = target
	if monster == nil then
		return
	end
	local hand = root.Position + Vector3.new(0, 1.5, 0)
	local monster_position__ = monster.position
	if vector.magnitude(monster_position__ - hand) > 90 then
		return
	end
	r.bolt = now + bolt_wait(level(hero, "Haste"))
	beam(hand, monster_position__)
	hurt(monster, bolt_damage(level(hero, "Bolt")), player)
end
remote_bolt.OnServerEvent:Connect(rivet_thread("remote `bolt`", function(player, at)
	if not remote_bolt_limit(player) then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end
	rivet_heard(player, "bolt", "v", at)
	bolt(player, at)
end, true))
local function nova(player)
	local hero = Hero.saves[player]
	if hero == nil then
		return
	end
	local root = root_of(player)
	if root == nil then
		return
	end
	local r = ready_of(player)
	local now = os.clock()
	if now < r.nova then
		return
	end
	r.nova = now + 6
	remote_nova_cooled:FireClient(player, 6)
	local radius = nova_radius(level(hero, "Nova"))
	flash(root.Position, EMBER, radius * 2)
	for _, monster in monsters do
		if vector.magnitude(monster.position - root.Position) <= radius then
			hurt(monster, nova_damage(level(hero, "Nova")), player)
		end
	end
end
remote_nova.OnServerEvent:Connect(rivet_thread("remote `nova`", function(player)
	if not remote_nova_limit(player) then
		return
	end
	rivet_heard(player, "nova", "")
	nova(player)
end, true))
local stage = "Waiting"
local wave = 0
local seconds = 0
local function now_view()
	return {stage = stage, wave = wave, heart = heart, left = #monsters, seconds = seconds}
end
local function same(a, b)
	return a.stage == b.stage and a.wave == b.wave and a.heart == b.heart and a.left == b.left and a.seconds == b.seconds
end
local function wave_kinds(wave)
	local kinds = {}
	for _ = 1, 4 + wave * 2 do
		table.insert(kinds, "Grunt")
	end
	if wave >= 3 then
		for _ = 1, wave do
			table.insert(kinds, "Runner")
		end
	end
	if wave >= 5 then
		for _ = 1, wave // 2 do
			table.insert(kinds, "Brute")
		end
	end
	if wave % 5 == 0 then
		table.insert(kinds, "Boss")
	end
	return kinds
end
local function count_down(from)
	for s = 1, from do
		seconds = from + 1 - s
		task.wait(1)
	end
	seconds = 0
end
local function lines()
	local all = {}
	for _, player in Players:GetPlayers() do
		local score = scores[player] or {kills = 0, coins = 0}
		table.insert(all, {rank = 0, name = player.DisplayName, kills = score.kills, coins = score.coins})
	end
	local all_len = #all
	for i = 2, all_len do
		local j = i
		while j > 1 and (all[j - 1] or rivet_past_end(all, j - 1)).kills < (all[j] or rivet_past_end(all, j)).kills do
			local held = all[j] or rivet_past_end(all, j)
			local _8 = j
			local _9 = all[j - 1] or rivet_past_end(all, j - 1)
			if all[_8] == nil then rivet_past_end(all, _8) end
			all[_8] = _9
			local _10 = j - 1
			if all[_10] == nil then rivet_past_end(all, _10) end
			all[_10] = held
			j -= 1
		end
	end
	for i = 1, all_len do
		(all[i] or rivet_past_end(all, i)).rank = i
	end
	return all
end
local function finish(won)
	stage = if won then "Won" else "Lost"
	for _, player in Players:GetPlayers() do
		local hero = Hero.saves[player]
		if hero == nil then
			continue
		end
		if wave > hero.best_wave then
			hero.best_wave = wave
			rivet_show(rivet_shows[7])
			rivet_dirty(Hero, hero)
		end
		if won then
			hero.wins += 1
			rivet_show(rivet_shows[10])
			rivet_dirty(Hero, hero)
			hero.coins += 50
			rivet_dirty(Hero, hero)
			remote_tell:FireClient(player, `The heart held! +{50} coins`)
		else
			remote_tell:FireClient(player, `The heart fell on wave {wave}`)
		end
	end
	remote_show_board:FireAllClients(lines())
end
local function play_round()
	heart = 400
	rivet_show(rivet_shows[2])
	scores = {}
	for w = 1, 10 do
		wave = w
		stage = "Fighting"
		local kinds = wave_kinds(w)
		for i = 1, #kinds do
			spawn_monster(kinds[i] or rivet_past_end(kinds, i), (i - 1) % 4 + 1)
			task.wait(if w < 5 then 0.6 else 0.35)
			if heart <= 0 then
				break
			end
		end
		while #monsters > 0 and heart > 0 do
			task.wait(0.25)
		end
		if heart <= 0 then
			break
		end
		if w < 10 then
			stage = "Resting"
			count_down(8)
		end
	end
	finish(heart > 0)
	clear_monsters()
	task.wait(10)
	remote_show_board:FireAllClients({})
end
local function run_rounds()
	while true do
		stage = "Waiting"
		wave = 0
		while #Players:GetPlayers() == 0 do
			task.wait(1)
		end
		stage = "Starting"
		count_down(15)
		play_round()
	end
end
local sent = {stage = "Waiting", wave = 0, heart = 0, left = 0, seconds = 0}
task.spawn(rivet_thread("`spawn` at round.rivet:175", function()
	while true do
		task.wait(0.25)
		local round = now_view()
		if not same(round, sent) then
			sent = round
			remote_show_round:FireAllClients(round)
		end
	end
end))
Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:186", function(player)
	remote_show_round:FireClient(player, now_view())
end, true))
local function heart_color(health)
	return FROST:Lerp(RED, 1 - health / 400)
end
do
	local _11 = Instance.new("Part")
	_11.Name = "Yard"
	_11.Size = Vector3.new(180, 2, 180)
	_11.CFrame = CFrame.new(Vector3.new(0, -1, 0))
	_11.Color = STONE
	_11.Material = Enum.Material.Cobblestone
	_11.Anchored = true
	_11.Parent = workspace
end
local part_ = Instance.new("Part")
part_.Name = "Heart"
part_.Shape = Enum.PartType.Ball
part_.Size = Vector3.new(8, 8, 8)
part_.CFrame = CFrame.new(Vector3.new(0, 6, 0))
local function _12()
	return heart_color(heart)
end
rivet_follow(part_, "Color", _12, rivet_shows[2])
part_.Material = Enum.Material.Neon
local function _13()
	return if heart > 0 then 0.1 else 0.8
end
rivet_follow(part_, "Transparency", _13, rivet_shows[2])
part_.Anchored = true
do
	do
		local _14 = Instance.new("PointLight")
		local function _15()
			return heart_color(heart)
		end
		rivet_follow(_14, "Color", _15, rivet_shows[2])
		_14.Range = 30
		_14.Brightness = 2
		_14.Parent = part_
	end
	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 220, 0, 50)
	billboardgui.StudsOffset = Vector3.new(0, 7, 0)
	billboardgui.AlwaysOnTop = true
	do
		do
			local _16 = Instance.new("TextLabel")
			local function _17()
				return `{short(heart)} / {400}`
			end
			rivet_follow(_16, "Text", _17, rivet_shows[2])
			_16.Size = UDim2.new(1, 0, 1, 0)
			_16.BackgroundTransparency = 1
			_16.TextColor3 = GOLD
			_16.TextStrokeTransparency = 0
			_16.TextScaled = true
			_16.Font = Enum.Font.BuilderSansBold
			_16.Parent = billboardgui
		end
	end
	billboardgui.Parent = part_
end
part_.Parent = workspace
do
	local _18 = Instance.new("Part")
	_18.Name = "Plinth"
	_18.Size = Vector3.new(12, 2, 12)
	_18.CFrame = CFrame.new(Vector3.new(0, 1, 0))
	_18.Color = STONE
	_18.Material = Enum.Material.Marble
	_18.Anchored = true
	_18.Parent = workspace
end
do
	local _19 = Instance.new("SpawnLocation")
	_19.Size = Vector3.new(8, 1, 8)
	_19.CFrame = CFrame.new(Vector3.new(0, 0.5, 24))
	_19.Anchored = true
	_19.Parent = workspace
end
for _, gate in GATES do
	local side = if gate.X == 0 then Vector3.new(1, 0, 0) else Vector3.new(0, 0, 1)
	for _, pillar in {gate + side * 12, gate - side * 12} do
		do
			local _20 = Instance.new("Part")
			_20.Name = "Gate"
			_20.Size = Vector3.new(4, 16, 4)
			_20.CFrame = CFrame.new(pillar + Vector3.new(0, 8, 0))
			_20.Color = Color3.fromRGB(50, 46, 56)
			_20.Material = Enum.Material.Slate
			_20.Anchored = true
			_20.Parent = workspace
		end
	end
end
task.spawn(rivet_thread("`spawn` at main.rivet:73", function()
	run_rounds()
end))
rivet_saved_start({Hero})
return nil
