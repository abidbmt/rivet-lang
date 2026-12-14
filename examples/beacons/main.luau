--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 828 16 829 17 830 18 831 17 832 19 833 17 834 16 835 23 836 24 837 25 838 24 839 26 840 24 841 23 842 31 843 32 844 31 845 36 846 37 847 38 848 39 850 41 851 42 854 41 855 46 856 47 857 46 858 51 859 52 860 53 861 54 863 56 864 54 865 60 866 61 867 60 868 64 869 65 870 64 871 69 872 70 873 71 875 73 876 74 878 76 879 74 880 79 881 80 882 79 883 147 884 148 885 149 886 150 887 151 888 152 889 153 890 154 891 156 892 157 893 158 894 157 895 159 896 157 897 156 898 164 899 165 900 166 901 167 902 168 903 169 904 170 905 171 906 172 907 173 908 174 909 175 910 177 911 178 914 185 915 188 916 189 917 190 918 191 919 194 920 196 921 197 922 198 923 197 924 199 925 197 926 196 927 203 928 204 929 205 930 204 931 206 932 204 933 203 934 210 935 211 936 212 937 211 938 213 939 211 940 210 941 217 942 218 943 219 946 220 950 224 951 225 952 226 953 225 954 227 955 225 956 224 957 231 958 232 959 233 960 234 961 235 964 238 965 235 966 241 967 242 969 245 974 246 979 248 980 249 981 250 982 249 983 251 984 249 985 248 986 255 987 256 988 257 989 258 990 259 991 260 992 261 993 262 994 263 995 264 999 265 1000 267 1001 268 1011 269 1016 270 1018 271 1022 272 1023 273 1024 274 1025 275 1026 276 1027 277 1028 270 1031 269 1033 257 1035 283 1036 284 1037 285 1039 286 1040 287 1041 288 1042 289 1043 290 1044 291 1045 292 1046 293 1047 285 1048 295 1050 296 1051 297 1052 298 1053 299 1054 300 1055 301 1056 302 1057 303 1058 295 1059 305 1061 309 1062 310 1064 311 1065 312 1066 313 1067 314 1068 315 1069 316 1070 317 1071 310 1072 319 1073 320 1074 321 1075 322 1077 323 1078 324 1079 325 1080 326 1081 327 1082 328 1083 329 1084 322 1086 332 1087 333 1088 334 1090 335 1091 336 1092 337 1093 338 1094 339 1095 340 1096 341 1097 334 1098 343 1100 344 1101 345 1102 346 1103 347 1104 348 1105 349 1106 343 1108 354 1109 355 1113 356 1115 360 1116 361 1118 362 1120 363 1121 364 1122 365 1123 366 1124 367 1125 368 1126 369 1129 374 1130 375 1131 376 1134 381 1135 382 1136 383 1137 384 1140 411 1141 412 1142 411 1143 416 1144 418 1148 419 1149 420 1150 421 1151 422 1153 424 1154 425 1156 426 1157 427 1159 429 1161 430 1163 431 1165 417 1172 434 1173 435 1176 436 1185 437 1195 435 1197 462 1198 470 1199 472 1200 473 1202 476 1203 477 1205 478 1207 480 1208 481 1209 482 1210 481 1211 485 1212 486 1216 487 1223 488 1224 489 1226 491 1227 489 1228 494 1229 495 1233 496 1234 495 1235 500 1236 502 1240 503 1244 504 1248 505 1249 506 1250 507 1251 508 1253 510 1254 511 1255 512 1257 514 1258 515 1259 516 1260 517 1261 519 1262 520 1263 521 1264 522 1265 523 1266 524 1267 525 1268 526 1269 527 1270 528 1271 517 1273 501 1283 548 1284 550 1285 551 1287 553 1291 554 1292 555 1293 556 1294 557 1296 559 1297 560 1298 561 1299 562 1300 563 1302 549 1309 567 1310 568 1314 569 1315 570 1316 571 1317 572 1319 574 1320 575 1322 576 1324 578 1328 579 1331 580 1333 581 1335 584 1336 585 1337 586 1338 587 1339 588 1340 589 1342 591 1343 592 1344 593 1346 595 1350 596 1351 597 1352 598 1355 601 1356 598 1357 604 1358 605 1359 606 1360 607 1361 608 1362 609 1363 610 1364 611 1366 613 1368 615 1369 616 1372 619 1386 622 1387 623 1388 624 1390 626 1392 629 1393 630 1394 629 1395 669 1396 670 1397 671 1398 673 1399 674 1400 673 1401 685 1402 686 1403 685 1404 690 1405 691 1406 692 1407 693 1408 694 1412 695 1416 696 1417 697 1419 698 1420 699 1424 701 1425 708 1428 712 1429 713 1430 714 1431 715 1432 716 1434 718 1435 719 1436 720 1437 721 1440 722 1441 723 1443 725 1444 726 1445 727 1446 728 1450 730 1451 731 1452 732 1453 733 1454 734 1455 735 1456 736 1458 739 1459 740 1460 741 1461 742 1462 743 1463 744 1465 746 1466 747 1467 748 1468 749 1470 751 1473 756 1474 758 1475 759 1476 760 1477 761 1478 762 1479 763 1480 764 1484 769 1485 770 1487 1004 1488 1006 1489 1007 1491 0", {"rules.rivet", 0, "look.rivet", 144, "arena.rivet", 180, "fighter.rivet", 386, "orbs.rivet", 439, "round.rivet", 631, "screen.rivet", 771, "main.rivet", 1000}, debug.info(1, "l") - 8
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
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms at once; a frame has 16.7`)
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
	rivet_set(), -- red_beacon
	rivet_set(), -- blue_beacon
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- Fighter.kills
	false,
	rivet_set(), -- Fighter.wins
}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_fire = Instance.new("RemoteEvent")
remote_fire.Name = "fire"
remote_fire.Parent = rivet_remotes
local remote_dash_cooled = Instance.new("RemoteEvent")
remote_dash_cooled.Name = "dash_cooled"
remote_dash_cooled.Parent = rivet_remotes
local remote_dash = Instance.new("RemoteEvent")
remote_dash.Name = "dash"
remote_dash.Parent = rivet_remotes
local remote_show_round = Instance.new("RemoteEvent")
remote_show_round.Name = "show_round"
remote_show_round.Parent = rivet_remotes
local remote_show_side = Instance.new("RemoteEvent")
remote_show_side.Name = "show_side"
remote_show_side.Parent = rivet_remotes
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
local remote_buy_limit = rivet_limit(4)
local remote_fire_limit = rivet_limit(8)
local remote_dash_limit = rivet_limit(2)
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
local Fighter = rivet_saved("Fighter", function()
	return {coins = 0, level = 1, wins = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"level", "int", nil},
	{"wins", "int", nil},
	{"kills", "int", nil},
}, rivet_dirty)
local function other(side)
	if side == "Red" then
		return "Blue"
	else
		return "Red"
	end
end
local function side_name(side)
	if side == "Red" then
		return "Red"
	else
		return "Blue"
	end
end
local function pick_side(red, blue)
	return if blue < red then "Blue" else "Red"
end
local function orb_damage(level, flown)
	local full = 10 + level * 3
	if flown <= 40 then
		return full
	end
	local past = math.min(1, (flown - 40) / 120)
	local _1 = math.floor(full * (1 - past / 2) + 0.5)
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	return _1
end
local function fire_wait(level)
	return math.max(0.2, 0.55 - level * 0.05)
end
local function price(level)
	local p = 30
	for _ = 3, level do
		p = p * 3 // 2
	end
	return p
end
local function fly(at, dir, dt)
	return at + dir * 90 * dt
end
local function over(red, blue, seconds_left)
	return red <= 0 or blue <= 0 or seconds_left <= 0
end
local function winner(red, blue, red_kills, blue_kills)
	if red ~= blue then
		return if red > blue then "Red" else "Blue"
	end
	if red_kills ~= blue_kills then
		return if red_kills > blue_kills then "Red" else "Blue"
	end
	return nil
end
local function reward(won, draw)
	return if won then 40 else if draw then 20 else 10
end
local RED = Color3.fromRGB(220, 64, 64)
local BLUE = Color3.fromRGB(64, 128, 235)
local GOLD = Color3.fromRGB(240, 196, 80)
local PANEL = Color3.fromRGB(26, 28, 36)
local GREY = Color3.fromRGB(92, 94, 104)
local GREEN = Color3.fromRGB(70, 170, 100)
local LIGHT = Color3.fromRGB(238, 238, 232)
local SLATE = Color3.fromRGB(70, 74, 86)
local function side_color(side)
	if side == "Red" then
		return RED
	else
		return BLUE
	end
end
local function flash(at, color, size)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace
	task.delay(0.2, rivet_thread("`after` at look.rivet:33", function()
		part:Destroy()
	end, true))
end
local LOBBY = Vector3.new(0, 120, 0)
local red_beacon = 600
local blue_beacon = 600
local red_kills = 0
local blue_kills = 0
local sides = {}
local function beacon_at(side)
	if side == "Red" then
		return Vector3.new(-104, 7, 0)
	else
		return Vector3.new(104, 7, 0)
	end
end
local function spawn_at(side)
	if side == "Red" then
		return Vector3.new(-86, 4, 0)
	else
		return Vector3.new(86, 4, 0)
	end
end
local function beacon_of(side)
	if side == "Red" then
		return red_beacon
	else
		return blue_beacon
	end
end
local function hit_beacon(side, damage)
	if side == "Red" then
		red_beacon = if red_beacon > damage then red_beacon - damage else 0
		rivet_show(rivet_shows[1])
	else
		blue_beacon = if blue_beacon > damage then blue_beacon - damage else 0
		rivet_show(rivet_shows[2])
	end
end
local function kills_of(side)
	if side == "Red" then
		return red_kills
	else
		return blue_kills
	end
end
local function count(side)
	local n = 0
	for _, player in Players:GetPlayers() do
		if sides[player] == side then
			n += 1
		end
	end
	return n
end
Players.PlayerRemoving:Connect(rivet_thread("`on` at arena.rivet:61", function(player)
	sides[player] = nil
end, true))
local red_team = Instance.new("Team")
red_team.Name = "Red"
red_team.TeamColor = BrickColor.Red()
red_team.AutoAssignable = false
red_team.Parent = Teams
local blue_team = Instance.new("Team")
blue_team.Name = "Blue"
blue_team.TeamColor = BrickColor.Blue()
blue_team.AutoAssignable = false
blue_team.Parent = Teams
local function team_of(side)
	if side == "Red" then
		return red_team
	else
		return blue_team
	end
end
local function beacon(side)
	local color = side_color(side)
	local part_ = Instance.new("Part")
	part_.Name = `{side_name(side)}Beacon`
	part_.Shape = Enum.PartType.Ball
	part_.Size = Vector3.new(9, 9, 9)
	part_.CFrame = CFrame.new(beacon_at(side))
	part_.Color = color
	part_.Material = Enum.Material.Neon
	local function _2()
		return if beacon_of(side) > 0 then 0.05 else 0.85
	end
	rivet_follow(part_, "Transparency", _2, rivet_shows[1], rivet_shows[2])
	part_.Anchored = true
	do
		do
			local _3 = Instance.new("PointLight")
			_3.Color = color
			_3.Range = 28
			local function _4()
				return if beacon_of(side) > 0 then 3 else 0
			end
			rivet_follow(_3, "Brightness", _4, rivet_shows[1], rivet_shows[2])
			_3.Parent = part_
		end
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 200, 0, 44)
		billboardgui.StudsOffset = Vector3.new(0, 8, 0)
		billboardgui.AlwaysOnTop = true
		do
			do
				local _5 = Instance.new("TextLabel")
				local function _6()
					return `{beacon_of(side)} / {600}`
				end
				rivet_follow(_5, "Text", _6, rivet_shows[1], rivet_shows[2])
				_5.Size = UDim2.new(1, 0, 1, 0)
				_5.BackgroundTransparency = 1
				_5.TextColor3 = GOLD
				_5.TextStrokeTransparency = 0
				_5.TextScaled = true
				_5.Font = Enum.Font.BuilderSansBold
				_5.Parent = billboardgui
			end
		end
		billboardgui.Parent = part_
	end
	part_.Parent = workspace
end
local function base(side)
	local x = if side == "Red" then -96 else 96
	do
		local _7 = Instance.new("Part")
		_7.Name = "Base"
		_7.Size = Vector3.new(36, 1, 44)
		_7.CFrame = CFrame.new(Vector3.new(x, 0.6, 0))
		_7.Color = side_color(side)
		_7.Material = Enum.Material.Glass
		_7.Transparency = 0.4
		_7.Anchored = true
		_7.Parent = workspace
	end
	do
		local _8 = Instance.new("SpawnLocation")
		_8.Name = `{side_name(side)}Spawn`
		_8.Size = Vector3.new(8, 1, 8)
		_8.CFrame = CFrame.new(spawn_at(side) - Vector3.new(0, 3, 0))
		_8.TeamColor = team_of(side).TeamColor
		_8.Neutral = false
		_8.AllowTeamChangeOnTouch = false
		_8.Anchored = true
		_8.Parent = workspace
	end
	beacon(side)
end
local function build_arena()
	do
		local _9 = Instance.new("Part")
		_9.Name = "Field"
		_9.Size = Vector3.new(240, 2, 120)
		_9.CFrame = CFrame.new(Vector3.new(0, -1, 0))
		_9.Color = Color3.fromRGB(64, 92, 70)
		_9.Material = Enum.Material.Grass
		_9.Anchored = true
		_9.Parent = workspace
	end
	for i = 1, 5 do
		local z = (i - 3) * 22
		local x = if i % 2 == 0 then 18 else -18
		do
			local _10 = Instance.new("Part")
			_10.Name = "Cover"
			_10.Size = Vector3.new(4, 6, 14)
			_10.CFrame = CFrame.new(Vector3.new(x, 3, z))
			_10.Color = SLATE
			_10.Material = Enum.Material.Concrete
			_10.Anchored = true
			_10.Parent = workspace
		end
	end
	base("Red")
	base("Blue")
	do
		local _11 = Instance.new("Part")
		_11.Name = "Lobby"
		_11.Size = Vector3.new(44, 2, 44)
		_11.CFrame = CFrame.new(LOBBY - Vector3.new(0, 1, 0))
		_11.Color = SLATE
		_11.Material = Enum.Material.Marble
		_11.Anchored = true
		_11.Parent = workspace
	end
	do
		local _12 = Instance.new("SpawnLocation")
		_12.Name = "LobbySpawn"
		_12.Size = Vector3.new(10, 1, 10)
		_12.CFrame = CFrame.new(LOBBY + Vector3.new(0, 0.5, 0))
		_12.Neutral = true
		_12.Anchored = true
		_12.Parent = workspace
	end
end
local function send_to(player, at)
	local character = player.Character
	if character == nil then
		return
	end
	character:PivotTo(CFrame.new(at))
end
local function split_sides()
	red_beacon = 600
	rivet_show(rivet_shows[1])
	blue_beacon = 600
	rivet_show(rivet_shows[2])
	red_kills = 0
	blue_kills = 0
	for _, player in Players:GetPlayers() do
		local side = pick_side(count("Red"), count("Blue"))
		sides[player] = side
		player.Team = team_of(side)
		send_to(player, spawn_at(side) + Vector3.new(math.random(-6, 6), 0, math.random(-8, 8)))
	end
end
local function stand_down()
	for _, player in Players:GetPlayers() do
		sides[player] = nil
	end
end
local function back_to_lobby()
	for _, player in Players:GetPlayers() do
		player.Team = nil
		send_to(player, LOBBY + Vector3.new(math.random(-10, 10), 4, math.random(-10, 10)))
	end
end
local function blaster_says(level)
	return `{orb_damage(level, 0)} damage, a shot every {fire_wait(level)} s`
end
local function buy(player)
	local fighter = Fighter.saves[player]
	if fighter == nil then
		return
	end
	local next = fighter.level + 1
	if next > 8 then
		remote_tell:FireClient(player, "Your blaster is at its best")
		return
	end
	local cost = price(next)
	local fighter_coins = fighter.coins
	if fighter_coins < cost then
		remote_tell:FireClient(player, `Blaster {next}: {cost} coins, and you have {fighter_coins}`)
		return
	end
	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.level = next
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `Blaster {next}: {blaster_says(next)}`)
end
remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player)
	if not remote_buy_limit(player) then
		return
	end
	rivet_heard(player, "buy", "")
	buy(player)
end, true))
Fighter.loaded:Connect(rivet_thread("`on` at fighter.rivet:48", function(player, fighter)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _13 = Instance.new("IntValue")
			_13.Name = "Wins"
			local function _14()
				return fighter.wins
			end
			rivet_follow(_13, "Value", _14, rivet_shows[11])
			_13.Parent = folder
		end
		do
			local _15 = Instance.new("IntValue")
			_15.Name = "Kills"
			local function _16()
				return fighter.kills
			end
			rivet_follow(_15, "Value", _16, rivet_shows[9])
			_15.Parent = folder
		end
	end
	folder.Parent = player
end, true))
local orbs = {}
local ready = {}
Players.PlayerRemoving:Connect(rivet_thread("`on` at orbs.rivet:33", function(player)
	ready[player] = nil
end, true))
local function ready_of(player)
	local r = ready[player]
	if r ~= nil then
		return r
	end
	local r = {fire = 0, dash = 0}
	ready[player] = r
	return r
end
local function humanoid_of(player)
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
	return humanoid
end
local function root_of(player)
	local humanoid = humanoid_of(player)
	if humanoid == nil then
		return nil
	end
	return humanoid.RootPart
end
local function fire(player, at)
	local side = sides[player]
	if side == nil then
		return
	end
	local fighter = Fighter.saves[player]
	if fighter == nil then
		return
	end
	local root = root_of(player)
	if root == nil then
		return
	end
	local r = ready_of(player)
	local now = os.clock()
	if now < r.fire then
		return
	end
	local hand = root.Position + Vector3.new(0, 1.5, 0)
	if vector.magnitude(at - hand) < 1 then
		return
	end
	r.fire = now + fire_wait(fighter.level)
	local dir = vector.normalize(at - hand)
	local start = hand + dir * 3
	local _17 = Instance.new("Part")
	_17.Name = "Orb"
	_17.Shape = Enum.PartType.Ball
	_17.Size = Vector3.new(1.6, 1.6, 1.6)
	_17.CFrame = CFrame.new(start)
	_17.Color = side_color(side)
	_17.Material = Enum.Material.Neon
	_17.Anchored = true
	_17.CanCollide = false
	_17.CanQuery = false
	_17.Parent = workspace
	table.insert(orbs, {part = _17, at = start, dir = dir, side = side, level = fighter.level, by = player, flown = 0, done = false})
end
remote_fire.OnServerEvent:Connect(rivet_thread("remote `fire`", function(player, at)
	if not remote_fire_limit(player) then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end
	rivet_heard(player, "fire", "v", at)
	fire(player, at)
end, true))
local function dash(player)
	if sides[player] == nil then
		return
	end
	local root = root_of(player)
	if root == nil then
		return
	end
	local r = ready_of(player)
	local now = os.clock()
	if now < r.dash then
		return
	end
	r.dash = now + 3
	remote_dash_cooled:FireClient(player, 3)
	local look = root.CFrame.LookVector
	local way = vector.normalize(Vector3.new(look.X, 0, look.Z))
	root.CFrame = root.CFrame + way * 22
end
remote_dash.OnServerEvent:Connect(rivet_thread("remote `dash`", function(player)
	if not remote_dash_limit(player) then
		return
	end
	rivet_heard(player, "dash", "")
	dash(player)
end, true))
local function hurt(player, damage, by, side)
	local humanoid = humanoid_of(player)
	if humanoid == nil then
		return
	end
	local fell = humanoid.Health - damage <= 0
	humanoid:TakeDamage(damage)
	if not fell then
		return
	end
	if side == "Red" then
		red_kills += 1
	else
		blue_kills += 1
	end
	local fighter = Fighter.saves[by]
	if fighter == nil then
		return
	end
	fighter.kills += 1
	rivet_show(rivet_shows[9])
	rivet_dirty(Fighter, fighter)
	fighter.coins += 5
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(by, `You took down {player.DisplayName}: +{5} coins`)
end
local function hits(orb)
	local enemy = other(orb.side)
	local damage = orb_damage(orb.level, orb.flown)
	if vector.magnitude(beacon_at(enemy) - orb.at) < 6 then
		hit_beacon(enemy, damage)
		return true
	end
	for _, player in Players:GetPlayers() do
		if sides[player] ~= enemy then
			continue
		end
		local root = root_of(player)
		if root == nil then
			continue
		end
		if vector.magnitude(root.Position - orb.at) < 3.5 then
			hurt(player, damage, orb.by, orb.side)
			return true
		end
	end
	return false
end
local function step_orbs(dt)
	for _, orb in orbs do
		orb.at = fly(orb.at, orb.dir, dt)
		orb.flown += 90 * dt
		orb.part.Position = orb.at
		if hits(orb) then
			flash(orb.at, side_color(orb.side), 4)
			orb.done = true
		elseif orb.flown > 160 or orb.at.Y < -2 then
			orb.done = true
		end
		if orb.done then
			orb.part:Destroy()
		end
	end
	do
		local _18 = 0
		for _19 = 1, #orbs do
			local orb = orbs[_19]
			if not orb.done then
				_18 += 1
				orbs[_18] = orb
			end
		end
		for _19 = #orbs, _18 + 1, -1 do
			orbs[_19] = nil
		end
	end
end
local function clear_orbs()
	for _, orb in orbs do
		orb.part:Destroy()
	end
	table.clear(orbs)
end
local function orbs_flying()
	return #orbs
end
local stage = "Waiting"
local seconds = 0
local won = nil
local function now_view()
	return {stage = stage, seconds = seconds, red = red_beacon, blue = blue_beacon, red_kills = red_kills, blue_kills = blue_kills, winner = won}
end
local function same(a, b)
	return a.stage == b.stage and a.seconds == b.seconds and a.red == b.red and a.blue == b.blue and a.red_kills == b.red_kills and a.blue_kills == b.blue_kills and a.winner == b.winner
end
local function finish()
	stage = "Over"
	won = winner(red_beacon, blue_beacon, red_kills, blue_kills)
	for _, player in Players:GetPlayers() do
		local side = sides[player]
		if side == nil then
			continue
		end
		local fighter = Fighter.saves[player]
		if fighter == nil then
			continue
		end
		local coins = reward(won == side, won == nil)
		fighter.coins += coins
		rivet_dirty(Fighter, fighter)
		if won == side then
			fighter.wins += 1
			rivet_show(rivet_shows[11])
			rivet_dirty(Fighter, fighter)
		end
		local result = if won == nil then "A draw" else if won == side then "Your beacon held. You win!" else `{side_name(side)} lost this one`
		remote_tell:FireClient(player, `{result} +{coins} coins`)
	end
end
local function play_round()
	won = nil
	split_sides()
	for _, player in Players:GetPlayers() do
		remote_show_side:FireClient(player, sides[player])
	end
	stage = "Fighting"
	seconds = 150
	local left = 150
	local fight = Instance.new("Folder")
	fight.Name = "Fight"
	fight.Parent = workspace
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:91", function(dt)
		step_orbs(dt)
	end, true)), fight)
	while not over(red_beacon, blue_beacon, seconds) do
		local dt = task.wait(0.1)
		left -= dt
		local _20 = math.floor(math.max(0, left) + 0.99)
		if _20 * 0 ~= 0 then rivet_whole("math.floor") end
		seconds = _20
	end
	finish()
	stand_down()
	fight:Destroy()
	clear_orbs()
	task.wait(8)
	back_to_lobby()
	remote_show_side:FireAllClients(nil)
end
local function run_rounds()
	while true do
		stage = "Waiting"
		seconds = 0
		while #Players:GetPlayers() == 0 do
			task.wait(1)
		end
		stage = "Starting"
		for s = 1, 10 do
			seconds = 11 - s
			task.wait(1)
		end
		play_round()
	end
end
local sent = {stage = "Waiting", seconds = 0, red = 0, blue = 0, red_kills = 0, blue_kills = 0, winner = nil}
task.spawn(rivet_thread("`spawn` at round.rivet:127", function()
	while true do
		task.wait(0.25)
		local round = now_view()
		if not same(round, sent) then
			sent = round
			remote_show_round:FireAllClients(round)
		end
	end
end, true))
Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:138", function(player)
	remote_show_round:FireClient(player, now_view())
end, true))
build_arena()
task.spawn(rivet_thread("`spawn` at main.rivet:6", function()
	run_rounds()
end, true))
rivet_saved_start({Fighter})
return nil
