--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 838 1 839 2 840 3 841 4 842 5 843 6 844 7 845 8 846 9 847 12 848 13 849 12 850 23 851 24 852 25 853 26 854 27 855 28 856 29 857 30 858 31 859 32 860 33 861 34 862 36 863 37 866 49 867 50 868 49 869 53 870 54 871 55 872 54 873 56 874 54 875 57 876 54 877 53 878 61 879 62 880 63 881 62 882 64 883 62 884 65 885 62 886 61 887 69 888 70 889 69 890 73 891 74 892 73 893 77 894 78 895 77 896 81 897 82 898 81 899 86 900 87 902 88 903 87 904 89 905 87 906 90 907 87 908 92 909 93 911 95 912 93 913 106 914 107 915 106 916 124 917 126 921 127 922 128 923 129 925 130 926 131 928 133 930 134 932 135 934 125 944 138 945 139 948 140 957 141 967 139 969 154 970 155 971 156 972 155 973 157 974 155 975 158 976 155 977 159 978 155 979 154 980 164 981 165 982 166 983 165 984 167 985 165 986 168 987 165 988 169 989 165 990 164 991 173 992 174 993 175 994 174 995 176 996 174 997 177 998 174 999 178 1000 174 1001 173 1002 182 1003 183 1004 184 1005 183 1006 185 1007 183 1008 186 1009 183 1010 187 1011 183 1012 182 1013 191 1014 192 1015 193 1016 192 1017 194 1018 192 1019 195 1020 192 1021 196 1022 192 1023 191 1024 200 1025 201 1026 202 1027 201 1028 203 1029 201 1030 204 1031 201 1032 205 1033 201 1034 200 1035 209 1036 210 1037 211 1038 210 1039 212 1040 210 1041 213 1042 210 1043 214 1044 210 1045 209 1046 220 1047 242 1048 243 1049 244 1050 246 1051 247 1052 248 1053 249 1054 250 1055 251 1056 252 1057 253 1058 254 1059 255 1060 256 1061 258 1062 259 1075 249 1076 261 1078 264 1079 265 1081 266 1083 268 1084 269 1085 270 1087 272 1088 273 1092 274 1093 275 1095 276 1097 277 1099 278 1100 279 1102 281 1105 285 1106 286 1107 287 1109 289 1111 293 1112 294 1113 295 1114 296 1115 297 1117 299 1119 300 1120 301 1121 302 1122 303 1125 305 1126 306 1128 307 1129 308 1134 312 1135 313 1136 314 1139 317 1153 333 1154 335 1155 336 1157 339 1158 340 1160 341 1162 343 1163 344 1164 345 1165 344 1166 348 1167 349 1171 350 1178 351 1179 352 1181 354 1182 352 1183 358 1184 359 1185 360 1186 361 1187 362 1188 363 1189 364 1190 365 1191 366 1192 367 1193 368 1194 370 1195 371 1198 385 1199 387 1203 388 1207 389 1208 390 1209 391 1210 392 1212 394 1213 395 1214 396 1215 397 1216 398 1217 399 1218 400 1221 403 1225 404 1226 405 1228 406 1230 408 1231 409 1232 410 1234 386 1244 414 1245 416 1249 417 1253 418 1254 419 1255 420 1256 421 1258 423 1259 424 1260 425 1261 426 1262 427 1263 428 1264 429 1268 415 1275 478 1276 479 1277 480 1278 482 1279 483 1280 482 1281 486 1282 487 1283 486 1284 491 1285 492 1286 493 1287 494 1289 496 1290 497 1291 498 1294 501 1295 502 1296 503 1299 506 1300 507 1302 509 1303 507 1304 512 1305 513 1306 514 1307 515 1309 517 1311 521 1312 522 1313 523 1314 524 1315 525 1317 527 1319 528 1320 529 1321 530 1322 531 1326 532 1329 533 1332 536 1333 537 1335 539 1336 537 1337 542 1338 543 1339 544 1340 545 1344 546 1345 547 1349 549 1350 550 1353 551 1355 552 1357 554 1360 557 1362 560 1363 561 1365 562 1366 563 1367 564 1368 565 1369 566 1370 567 1371 568 1372 569 1373 570 1374 571 1377 574 1378 575 1380 577 1381 578 1383 580 1384 581 1385 582 1388 585 1389 586 1390 587 1391 588 1393 591 1394 592 1395 593 1396 594 1397 595 1398 596 1400 598 1401 599 1402 600 1405 605 1406 607 1407 608 1408 609 1409 610 1410 611 1411 612 1412 613 1416 618 1417 619 1419 838 1420 839 1421 838 1422 843 1424 844 1425 845 1426 846 1427 847 1428 848 1429 849 1430 850 1431 843 1432 852 1433 853 1434 854 1435 855 1436 856 1437 857 1441 858 1442 859 1446 860 1447 862 1448 863 1458 864 1463 865 1465 866 1469 867 1470 868 1471 869 1472 870 1473 871 1474 872 1475 865 1478 864 1480 852 1481 876 1483 877 1484 878 1485 879 1486 880 1487 881 1488 882 1489 883 1490 876 1491 885 1493 886 1494 887 1495 888 1496 889 1497 885 1498 891 1499 892 1500 893 1501 894 1503 895 1504 896 1505 897 1506 898 1507 899 1508 900 1509 901 1510 894 1513 906 1514 907 1516 0", {"look.rivet", 0, "hero.rivet", 39, "monsters.rivet", 143, "powers.rivet", 318, "round.rivet", 432, "screen.rivet", 620, "main.rivet", 833}, debug.info(1, "l") - 10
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
local function rivet_saved_start(kinds: { any })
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
				if last then
					meta.rivet_lock = nil
				end
				return out, { player.UserId }, meta
			end)
		end)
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
		local session = { lock = lock, record = record, live = ok, busy = false, again = false, final = false }
		if ok then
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
