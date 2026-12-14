--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 838 18 839 19 840 24 841 25 844 34 845 35 846 34 847 38 848 39 849 40 850 39 851 41 852 39 853 42 854 39 855 43 856 39 857 44 858 39 859 45 860 39 861 46 862 39 863 38 864 51 865 52 866 53 867 52 868 54 869 52 870 55 871 52 872 56 873 52 874 57 875 52 876 58 877 52 878 59 879 52 880 51 881 64 882 65 884 66 885 65 886 67 887 65 888 68 889 65 890 69 891 65 892 70 893 65 894 71 895 65 896 72 897 65 898 74 899 65 900 78 901 79 902 80 903 79 904 81 905 79 906 82 907 79 908 83 909 79 910 84 911 79 912 85 913 79 914 86 915 79 916 78 917 91 918 92 919 93 924 97 925 98 926 99 927 98 928 100 929 98 930 101 931 98 932 102 933 98 934 103 935 98 936 104 937 98 938 105 939 98 940 97 941 110 942 111 945 110 946 115 947 116 948 115 949 125 950 126 951 127 953 129 954 127 955 133 956 134 959 135 960 134 961 139 962 140 963 139 964 144 965 145 966 144 967 148 968 149 969 148 970 153 971 154 972 155 973 156 975 158 976 156 977 161 978 162 979 161 980 174 981 175 982 176 983 177 985 179 986 180 987 181 988 182 989 183 992 186 994 187 996 189 997 187 998 193 999 194 1000 195 1001 196 1002 197 1003 198 1004 199 1005 200 1008 203 1009 200 1010 206 1011 207 1012 208 1013 209 1015 211 1016 209 1017 214 1018 215 1019 216 1020 217 1021 218 1024 221 1025 218 1026 325 1027 327 1031 328 1032 329 1033 330 1035 332 1036 333 1037 334 1038 335 1040 337 1043 338 1045 339 1047 326 1054 342 1055 343 1058 344 1067 345 1077 343 1079 350 1080 351 1081 352 1082 353 1083 354 1084 355 1085 356 1086 357 1087 358 1088 359 1089 361 1090 362 1091 363 1092 362 1093 364 1094 362 1095 365 1096 362 1097 366 1098 362 1099 367 1100 362 1101 368 1102 362 1103 369 1104 362 1105 361 1106 374 1107 375 1108 374 1109 386 1110 387 1111 388 1112 389 1113 391 1114 392 1115 391 1116 396 1117 397 1118 398 1122 400 1127 401 1131 405 1132 406 1133 407 1134 408 1138 409 1139 410 1141 411 1142 412 1144 414 1145 415 1146 416 1150 417 1153 418 1157 423 1158 425 1162 426 1175 427 1176 428 1177 429 1179 431 1180 432 1181 433 1183 435 1187 436 1188 437 1191 438 1193 439 1194 440 1197 424 1204 443 1205 444 1207 447 1208 448 1209 449 1210 450 1211 451 1212 452 1215 455 1216 456 1217 457 1218 458 1222 472 1223 475 1224 477 1228 478 1230 479 1231 480 1233 482 1246 483 1247 484 1248 485 1250 487 1251 488 1252 489 1254 491 1255 492 1256 493 1258 495 1259 496 1260 497 1261 498 1262 499 1263 500 1264 501 1265 502 1266 503 1267 504 1268 505 1269 506 1270 507 1271 509 1272 510 1273 511 1274 512 1275 513 1276 514 1277 515 1278 516 1279 517 1280 518 1281 519 1284 476 1294 523 1295 524 1299 525 1300 526 1302 529 1303 530 1304 531 1305 532 1306 533 1308 535 1312 536 1313 537 1315 538 1319 539 1322 540 1323 541 1324 542 1327 544 1328 545 1330 548 1331 549 1332 550 1333 551 1334 552 1335 553 1336 554 1337 555 1338 556 1339 557 1340 558 1341 559 1342 560 1343 562 1344 563 1347 567 1348 568 1350 574 1351 575 1352 576 1355 577 1366 578 1376 579 1386 580 1397 576 1398 582 1399 583 1400 584 1402 586 1403 587 1405 590 1406 591 1415 592 1416 593 1417 594 1418 595 1419 596 1420 597 1421 598 1422 599 1423 600 1424 602 1425 603 1433 592 1435 608 1436 609 1446 610 1456 611 1465 612 1474 613 1481 614 1485 615 1495 616 1497 617 1502 614 1504 613 1506 623 1507 624 1508 625 1512 626 1513 627 1514 628 1515 629 1519 630 1520 631 1521 632 1522 624 1523 623 1524 637 1525 638 1533 639 1538 640 1551 641 1562 639 1564 638 1566 791 1567 792 1568 0", {"rules.rivet", 0, "angler.rivet", 298, "look.rivet", 347, "market.rivet", 382, "fishing.rivet", 461, "harbor.rivet", 569, "screen.rivet", 644, "main.rivet", 787}, debug.info(1, "l") - 10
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
local STALL = Vector3.new(-34, 0, 14)
local CHEST = Vector3.new(7, 3, -16)
local function in_water(at)
	local at_Z = at.Z
	return at_Z < -12 and at_Z > -170 and math.abs(at.X) < 118 and at.Y < 3
end
local function fishes()
	return {"Sardine", "Mackerel", "Cod", "Salmon", "Tuna", "Swordfish", "Moonfish"}
end
local function fish_name(fish)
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
local function rarity(fish)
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
local function chance(fish, rod)
	local base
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
local function weight_range(fish)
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
local function weigh(fish, roll)
	local range = weight_range(fish)
	local range_X = range.X
	local _1 = math.round((range_X + (range.Y - range_X) * roll) * 10)
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return math.max(0.1, _1 / 10)
end
local function per_kg(fish)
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
local function worth(c, want_)
	local _2 = math.round(c.weight * per_kg(c.fish) * want_ / 100)
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	return math.max(1, _2)
end
local function tax(sale)
	return sale * 10 // 100
end
local function share(chest, people)
	if people == 0 then
		return {each = 0, left = chest}
	end
	return {each = chest // (if people == 0 then rivet_nonzero(0, "//") else people), left = chest % (if people == 0 then rivet_nonzero(0, "%") else people)}
end
local function drift(want_, roll)
	local _3 = want_ + (100 - want_) // 4 + math.round((roll - 0.5) * 30)
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	local pushed = _3
	return math.clamp(pushed, 60, 180)
end
local function bite_wait(rod, roll)
	return (2 + roll * 5) * (1 - (rod - 1) * 0.12)
end
local function bite_window(rod)
	return 1.2 + rod * 0.25
end
local function bucket_size(rod)
	return 6 + rod * 2
end
local function rod_price(rod)
	local p = 60
	for _ = 3, rod do
		p = p * 5 // 2
	end
	return p
end
local function title(caught)
	return if caught >= 200 then "Harbor master" else if caught >= 60 then "Skipper" else if caught >= 15 then "Angler" else "Deckhand"
end
local function pick(items, chance_, roll)
	local all = 0
	for _, item in items do
		all = all + chance_(item)
	end
	local left = roll * all
	for _, item in items do
		left = left - chance_(item)
		if left < 0 then
			return item
		end
	end
	local items_len = #items
	if items_len == 0 then
		return nil
	end
	return items[items_len] or rivet_past_end(items, items_len)
end
local function best(items, score)
	local top = nil
	local high = 0
	for _, item in items do
		local s = score(item)
		if top == nil or s > high then
			top = item
			high = s
		end
	end
	return top
end
local function total(items, value)
	local sum = 0
	for _, item in items do
		sum = sum + value(item)
	end
	return sum
end
local function count(items, keep)
	local n = 0
	for _, item in items do
		if keep(item) then
			n += 1
		end
	end
	return n
end
local function buy_rod(player)
	local angler = Angler.saves[player]
	if angler == nil then
		return
	end
	if angler.rod >= 5 then
		remote_tell:FireClient(player, "Your rod is the best on the coast")
		return
	end
	local price = rod_price(angler.rod + 1)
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
Angler.loaded:Connect(rivet_thread("`on` at angler.rivet:44", function(player, angler)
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
local PANEL = Color3.fromRGB(22, 30, 42)
local LIGHT = Color3.fromRGB(238, 234, 222)
local GOLD = Color3.fromRGB(246, 196, 84)
local GREY = Color3.fromRGB(96, 100, 112)
local SEA = Color3.fromRGB(36, 92, 128)
local SAND = Color3.fromRGB(214, 190, 140)
local WOOD = Color3.fromRGB(110, 80, 54)
local AWNING = Color3.fromRGB(196, 72, 60)
local FLOAT = Color3.fromRGB(240, 240, 240)
local BITE = Color3.fromRGB(255, 70, 50)
local function fish_color(fish)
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
local function short(n)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local wants = {}
local wanted = "Cod"
local chest = 0
local last_cast = {}
local function want(fish)
	return wants[fish] or 100
end
local function move_market()
	for _, fish in fishes() do
		wants[fish] = drift(want(fish), math.random())
		rivet_show(rivet_shows[14], rivet_shows[2])
		rivet_dirty(Angler)
	end
	local function _8(f)
		return if f == wanted then 0 else 1
	end
	wanted = pick(fishes(), _8, math.random()) or "Cod"
	rivet_show(rivet_shows[3])
	wants[wanted] = 180
	rivet_show(rivet_shows[14], rivet_shows[2])
	rivet_dirty(Angler)
end
local function share_chest()
	local now = os.clock()
	local anglers = Players:GetPlayers()
	local function _9(p)
		return now - (last_cast[p] or -1000) < 90
	end
	local fishing = count(anglers, _9)
	local parts = share(chest, fishing)
	chest = parts.left
	rivet_show(rivet_shows[4])
	if parts.each == 0 then
		return
	end
	for _, player in anglers do
		if now - (last_cast[player] or -1000) < 90 then
			local angler = Angler.saves[player]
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
	local angler = Angler.saves[player]
	if angler == nil then
		return
	end
	local root
	local it_ = player.Character
	if it_ ~= nil then
		root = it_:FindFirstChild("HumanoidRootPart")
	else
		root = nil
	end
	if root ~= nil and not root:IsA("BasePart") then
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
	local function _10(c)
		return worth(c, want(c.fish))
	end
	local sale = total(angler.bucket, _10)
	local cut = tax(sale)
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
	task.spawn(rivet_thread("`spawn` at market.rivet:67", function()
		while true do
			task.wait(30)
			move_market()
		end
	end, true))
	task.spawn(rivet_thread("`spawn` at market.rivet:73", function()
		while true do
			task.wait(90)
			share_chest()
		end
	end, true))
end
local lines = {}
local function cast(player, at)
	local angler = Angler.saves[player]
	if angler == nil then
		return
	end
	local line = lines[player]
	if line ~= nil then
		reel(player, angler, line)
		return
	end
	local root
	local it__ = player.Character
	if it__ ~= nil then
		root = it__:FindFirstChild("HumanoidRootPart")
	else
		root = nil
	end
	if root ~= nil and not root:IsA("BasePart") then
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
	local spot = Vector3.new(at.X, 0.7, at.Z)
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
	local line = {float = float, biting = false}
	lines[player] = line
	local rod = angler.rod
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at fishing.rivet:51", function()
		task.wait(bite_wait(rod, math.random()))
		line.biting = true
		float.Color = BITE
		float.CFrame = CFrame.new(spot - Vector3.new(0, 0.35, 0))
		task.wait(bite_window(rod))
		remote_tell:FireClient(player, "It got away. Click as soon as the float dips")
		end_line(player)
	end, true)), float))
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
	local line = lines[player]
	if line == nil then
		return
	end
	lines[player] = nil
	line.float:Destroy()
end
function reel(player, angler, line)
	end_line(player)
	if not line.biting then
		remote_tell:FireClient(player, "Too soon: wait for the float to dip")
		return
	end
	local function _11(f)
		return chance(f, angler.rod)
	end
	local fish = pick(fishes(), _11, math.random()) or "Sardine"
	local caught = {fish = fish, weight = weigh(fish, math.random())}
	table.insert(angler.bucket, caught)
	rivet_dirty(Angler, angler)
	local angler_caught = angler.caught
	angler_caught[fish] = (angler_caught[fish] or 0) + 1
	rivet_show(rivet_shows[14])
	rivet_dirty(Angler, angler)
	angler.landed += 1
	rivet_show(rivet_shows[10])
	rivet_dirty(Angler, angler)
	local record_ = angler.record
	if record_ == nil or worth(caught, 100) > worth(record_ or caught, 100) then
		angler.record = caught
		rivet_dirty(Angler, angler)
	end
	remote_tell:FireClient(player, `A {caught.weight} kg {fish_name(fish)}!`)
	splash(line.float.Position, fish)
end
function splash(at, fish)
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
local function build_harbor()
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
function post(at, harbor)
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
function price_row(fish, i)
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
