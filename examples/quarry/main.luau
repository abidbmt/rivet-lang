--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local rivet_thread
do
	local map, files, shift = "1 0 868 18 869 19 870 18 871 22 872 23 873 24 874 23 875 25 876 23 877 26 878 23 879 27 880 23 881 28 882 23 883 29 884 23 885 22 886 34 887 35 888 36 889 35 890 37 891 35 892 38 893 35 894 39 895 35 896 40 897 35 898 41 899 35 900 34 901 46 902 47 903 48 904 47 905 49 906 47 907 50 908 47 909 51 910 47 911 52 912 47 913 53 914 47 915 46 916 58 917 59 918 60 919 59 920 61 921 59 922 62 923 59 924 63 925 59 926 64 927 59 928 58 929 69 930 70 933 69 934 74 935 75 936 74 937 79 938 80 939 81 940 82 941 81 942 83 943 81 944 84 945 81 946 85 947 81 948 80 949 87 950 88 951 87 952 89 953 87 954 90 955 87 956 91 957 87 958 80 959 93 960 94 961 93 962 95 963 93 964 96 965 93 966 80 967 79 968 102 969 103 973 104 974 105 975 106 976 107 979 110 980 107 981 114 982 115 983 116 984 117 986 119 987 117 988 122 989 123 990 124 991 125 993 127 994 125 995 131 996 132 997 131 998 135 999 136 1000 135 1001 149 1002 150 1003 151 1004 152 1006 154 1007 152 1008 196 1009 197 1010 198 1011 199 1012 200 1013 201 1014 202 1015 203 1016 204 1017 205 1018 206 1019 208 1020 209 1021 210 1022 209 1023 211 1024 209 1025 212 1026 209 1027 213 1028 209 1029 214 1030 209 1031 215 1032 209 1033 208 1034 220 1035 221 1036 220 1037 252 1038 253 1039 254 1040 255 1041 256 1043 260 1044 261 1046 265 1047 266 1048 267 1049 268 1050 269 1051 270 1052 271 1055 275 1056 276 1057 277 1058 278 1061 281 1062 278 1063 284 1064 285 1065 286 1066 287 1068 290 1069 291 1070 292 1073 293 1083 294 1093 295 1104 292 1105 298 1106 299 1107 300 1108 301 1109 302 1110 303 1111 304 1113 306 1114 307 1115 308 1116 309 1118 311 1119 312 1121 314 1122 315 1124 317 1125 318 1127 321 1128 322 1139 325 1140 326 1148 327 1150 330 1151 331 1152 332 1153 333 1160 334 1161 335 1163 338 1164 339 1172 340 1174 366 1175 368 1179 369 1181 370 1182 371 1184 373 1185 374 1187 375 1188 376 1190 378 1193 379 1195 380 1197 367 1203 383 1204 384 1207 385 1216 386 1226 384 1228 394 1229 395 1242 396 1243 395 1244 400 1245 402 1249 403 1250 404 1252 406 1253 407 1254 408 1256 410 1257 411 1258 412 1260 414 1263 415 1264 416 1266 418 1267 419 1268 420 1270 422 1272 423 1275 424 1276 425 1278 401 1287 429 1288 431 1292 432 1293 433 1295 435 1296 436 1297 437 1299 439 1301 440 1302 441 1303 442 1305 444 1308 445 1309 446 1310 447 1311 448 1314 430 1323 452 1324 454 1328 455 1329 456 1330 457 1332 459 1334 460 1335 461 1336 462 1338 464 1339 465 1342 466 1344 467 1346 453 1355 611 1356 0", {"rules.rivet", 0, "look.rivet", 193, "quarry.rivet", 228, "miner.rivet", 341, "digging.rivet", 388, "screen.rivet", 477, "main.rivet", 608}, debug.info(1, "l") - 6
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
	function rivet_thread(started: string, f: (...any) -> ...any): (...any) -> ()
		return function(...)
			local ok, message = xpcall(f, trace, ...)
			if not ok then
				error(`{message}\n  in the {started}`, 0)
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
	false,
	false,
	false,
	rivet_set(), -- Miner.coins
	rivet_set(), -- Miner.mined
}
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
local function rivet_Rock_ore(i: Instance): any
	local v = i:GetAttribute("ore")
	if v == "Stone" or v == "Copper" or v == "Iron" or v == "Silver" or v == "Gold" or v == "Crystal" then
		return v
	end
	return "Stone"
end
local function rivet_Rock_hits(i: Instance): any
	local v = i:GetAttribute("hits")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 3
end
local function rivet_Rock_zone(i: Instance): any
	local v = i:GetAttribute("zone")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 1
end
local function rivet_Gate_label(i: Instance): any
	local v = i:GetAttribute("label")
	if type(v) == "string" then
		return v
	end
	return "Gate"
end
local function rivet_Gate_cost(i: Instance): any
	local v = i:GetAttribute("cost")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 300
end
local function rivet_Gate_paid(i: Instance): any
	local v = i:GetAttribute("paid")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 0
end
local function rivet_Gate_zone(i: Instance): any
	local v = i:GetAttribute("zone")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 2
end
local function rivet_Cart_rate(i: Instance): any
	local v = i:GetAttribute("rate")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 100
end
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_buy_pick = Instance.new("RemoteEvent")
remote_buy_pick.Name = "buy_pick"
remote_buy_pick.Parent = rivet_remotes
local remote_strike = Instance.new("RemoteEvent")
remote_strike.Name = "strike"
remote_strike.Parent = rivet_remotes
local remote_pay = Instance.new("RemoteEvent")
remote_pay.Name = "pay"
remote_pay.Parent = rivet_remotes
local remote_sell = Instance.new("RemoteEvent")
remote_sell.Name = "sell"
remote_sell.Parent = rivet_remotes
local remote_opened = Instance.new("RemoteEvent")
remote_opened.Name = "opened"
remote_opened.Parent = rivet_remotes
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
local remote_buy_pick_limit = rivet_limit(2)
local remote_strike_limit = rivet_limit(6)
local remote_pay_limit = rivet_limit(4)
local remote_sell_limit = rivet_limit(2)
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
local Miner = rivet_saved("Miner", function()
	return {coins = 0, pick = 1, bag = {}, mined = 0}
end, {
	{"coins", "int", nil},
	{"pick", "int", nil},
	{"bag", {key = {cases = {Stone = true, Copper = true, Iron = true, Silver = true, Gold = true, Crystal = true}}, map = "int"}, nil},
	{"mined", "int", nil},
}, rivet_dirty)
local total, wall, gate, rock, cart
local function ores()
	return {"Stone", "Copper", "Iron", "Silver", "Gold", "Crystal"}
end
local function ore_name(ore)
	if ore == "Stone" then
		return "Stone"
	elseif ore == "Copper" then
		return "Copper"
	elseif ore == "Iron" then
		return "Iron"
	elseif ore == "Silver" then
		return "Silver"
	elseif ore == "Gold" then
		return "Gold"
	else
		return "Crystal"
	end
end
local function worth(ore)
	if ore == "Stone" then
		return 1
	elseif ore == "Copper" then
		return 3
	elseif ore == "Iron" then
		return 7
	elseif ore == "Silver" then
		return 15
	elseif ore == "Gold" then
		return 32
	else
		return 80
	end
end
local function toughness(ore)
	if ore == "Stone" then
		return 3
	elseif ore == "Copper" then
		return 5
	elseif ore == "Iron" then
		return 8
	elseif ore == "Silver" then
		return 12
	elseif ore == "Gold" then
		return 18
	else
		return 30
	end
end
local function power(pick)
	if pick == 1 then
		return 1
	elseif pick == 2 then
		return 2
	elseif pick == 3 then
		return 3
	elseif pick == 4 then
		return 5
	else
		return 8
	end
end
local function pick_price(pick)
	local _1 = math.round(40 * 3 ^ (pick - 1))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end
local function bag_size(pick)
	return 10 + pick * 10
end
local function chance(zone, ore)
	if zone == 1 then
		if ore == "Stone" then
			return 60
		elseif ore == "Copper" then
			return 30
		elseif ore == "Iron" then
			return 10
		else
			return 0
		end
	elseif zone == 2 then
		if ore == "Iron" then
			return 50
		elseif ore == "Silver" then
			return 35
		elseif ore == "Gold" then
			return 15
		else
			return 0
		end
	else
		if ore == "Gold" then
			return 70
		elseif ore == "Crystal" then
			return 30
		else
			return 0
		end
	end
end
local function grow(zone, roll)
	local function _2(o)
		return chance(zone, o)
	end
	local left = roll * total(ores(), _2)
	for _, ore in ores() do
		left = left - chance(zone, ore)
		if left < 0 then
			return ore
		end
	end
	return "Stone"
end
local function sale(bag, rate)
	local coins = 0
	for _, ore in ores() do
		coins = coins + (bag[ore] or 0) * worth(ore)
	end
	return coins * rate // 100
end
local function bag_count(bag)
	local n = 0
	for _, ore in ores() do
		n = n + (bag[ore] or 0)
	end
	return n
end
local function toll(coins, left)
	return math.max(0, math.min(25, coins, left))
end
local function title(mined)
	return if mined >= 1000 then "Deepwright" else if mined >= 300 then "Delver" else if mined >= 100 then "Prospector" else if mined >= 25 then "Miner" else "Digger"
end
function total(items, score)
	local sum = 0
	for _, item in items do
		sum = sum + score(item)
	end
	return sum
end
local PANEL = Color3.fromRGB(28, 26, 32)
local LIGHT = Color3.fromRGB(236, 230, 220)
local GOLD = Color3.fromRGB(246, 196, 84)
local GREY = Color3.fromRGB(96, 98, 108)
local DUST = Color3.fromRGB(150, 136, 118)
local SLATE = Color3.fromRGB(74, 76, 86)
local DEEP = Color3.fromRGB(52, 40, 70)
local CLIFF = Color3.fromRGB(110, 96, 84)
local IRON_GATE = Color3.fromRGB(120, 70, 50)
local OPEN = Color3.fromRGB(120, 220, 140)
local WOOD = Color3.fromRGB(110, 80, 54)
local function ore_color(ore)
	if ore == "Stone" then
		return Color3.fromRGB(140, 136, 130)
	elseif ore == "Copper" then
		return Color3.fromRGB(200, 110, 60)
	elseif ore == "Iron" then
		return Color3.fromRGB(170, 150, 140)
	elseif ore == "Silver" then
		return Color3.fromRGB(210, 220, 235)
	elseif ore == "Gold" then
		return Color3.fromRGB(250, 200, 60)
	else
		return Color3.fromRGB(150, 110, 255)
	end
end
local function short(n)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end
local function paint(rock_)
	rock_.Color = ore_color(rivet_Rock_ore(rock_))
	rock_.Material = if rivet_Rock_ore(rock_) == "Crystal" then Enum.Material.Neon else if rivet_Rock_ore(rock_) == "Stone" then Enum.Material.Slate else Enum.Material.Pebble
	rock_.Transparency = if rivet_Rock_hits(rock_) > 0 then 0 else 0.8
	rock_.CanCollide = rivet_Rock_hits(rock_) > 0
end
rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at quarry.rivet:32", function(rock_)
	paint(rock_)
end))
local function regrow(rock_)
	paint(rock_)
	rivet_until(task.delay(12, rivet_thread("`after` at quarry.rivet:39", function()
		local ore = grow(rivet_Rock_zone(rock_), math.random())
		rock_:SetAttribute("ore", ore)
		rock_:SetAttribute("hits", toughness(ore))
		paint(rock_)
	end)), rock_)
end
local function open(zone)
	for _, gate_ in rivet_tagged("Gate", "BasePart") do
		if rivet_Gate_zone(gate_) == zone and rivet_Gate_paid(gate_) < rivet_Gate_cost(gate_) then
			return false
		end
	end
	return true
end
local function swing_open(gate_)
	gate_.Color = OPEN
	gate_.Transparency = 0.7
	gate_.CanCollide = false
end
local function build_quarry()
	Lighting.ClockTime = 15.5
	local quarry = Instance.new("Folder")
	quarry.Name = "Quarry"
	do
		do
			local _3 = Instance.new("Part")
			_3.Name = "Pit"
			_3.Size = Vector3.new(88, 1, 70)
			_3.CFrame = CFrame.new(0, 0.5, -15)
			_3.Color = DUST
			_3.Material = Enum.Material.Ground
			_3.Anchored = true
			_3.Parent = quarry
		end
		do
			local _4 = Instance.new("Part")
			_4.Name = "Deep"
			_4.Size = Vector3.new(88, 1, 48)
			_4.CFrame = CFrame.new(0, 0.5, 46)
			_4.Color = SLATE
			_4.Material = Enum.Material.Slate
			_4.Anchored = true
			_4.Parent = quarry
		end
		do
			local _5 = Instance.new("Part")
			_5.Name = "Heart"
			_5.Size = Vector3.new(88, 1, 40)
			_5.CFrame = CFrame.new(0, 0.5, 90)
			_5.Color = DEEP
			_5.Material = Enum.Material.Basalt
			_5.Anchored = true
			_5.Parent = quarry
		end
	end
	quarry.Parent = workspace
	wall(Vector3.new(-44, 0, 67), Vector3.new(4, 24, 90), quarry)
	wall(Vector3.new(44, 0, 67), Vector3.new(4, 24, 90), quarry)
	wall(Vector3.new(0, 0, 112), Vector3.new(92, 24, 4), quarry)
	for _, z in {22, 70} do
		wall(Vector3.new(-25, 0, z), Vector3.new(38, 24, 4), quarry)
		wall(Vector3.new(25, 0, z), Vector3.new(38, 24, 4), quarry)
		wall(Vector3.new(0, 16, z), Vector3.new(12, 8, 4), quarry)
	end
	gate(Vector3.new(0, 6, 22), "Iron Gate", 300, 2, quarry)
	gate(Vector3.new(0, 6, 70), "Crystal Gate", 1500, 3, quarry)
	for i = 0, 13 do
		rock(Vector3.new(-36 + i % 5 * 18, 0, -42 + i // 5 * 22), 1, quarry)
	end
	for i = 0, 7 do
		rock(Vector3.new(-33 + i % 4 * 22, 0, 34 + i // 4 * 22), 2, quarry)
	end
	for i = 0, 4 do
		rock(Vector3.new(-30 + i * 15, 0, 92), 3, quarry)
	end
	cart(Vector3.new(-30, 0, 8), 100, quarry)
	cart(Vector3.new(30, 0, 100), 150, quarry)
end
function wall(at, size, quarry)
	do
		local _6 = Instance.new("Part")
		_6.Name = "Cliff"
		_6.Size = size
		_6.CFrame = CFrame.new(at + Vector3.new(0, size.Y / 2, 0))
		_6.Color = CLIFF
		_6.Material = Enum.Material.Rock
		_6.Anchored = true
		_6.Parent = quarry
	end
end
function gate(at, label, cost, zone, quarry)
	local part = Instance.new("Part")
	part.Name = label
	part.Size = Vector3.new(12, 12, 2)
	part.CFrame = CFrame.new(at)
	part.Color = IRON_GATE
	part.Material = Enum.Material.DiamondPlate
	part.Anchored = true
	part.Parent = quarry
	rivet_tag(part, "Gate", "label", label, "cost", cost, "zone", zone)
end
function rock(at, zone, quarry)
	local spot = at + Vector3.new(math.random(-4, 4), 2, math.random(-4, 4))
	local size = 3.5 + zone * 0.8
	local part = Instance.new("Part")
	part.Name = "Rock"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(spot)
	part.Anchored = true
	part.Parent = quarry
	local ore = grow(zone, math.random())
	rivet_tag(part, "Rock", "ore", ore, "hits", toughness(ore), "zone", zone)
end
function cart(at, rate, quarry)
	local part = Instance.new("Part")
	part.Name = "Cart"
	part.Size = Vector3.new(6, 4, 4)
	part.CFrame = CFrame.new(at + Vector3.new(0, 3, 0))
	part.Color = WOOD
	part.Material = Enum.Material.WoodPlanks
	part.Anchored = true
	part.Parent = quarry
	rivet_tag(part, "Cart", "rate", rate)
end
local function buy_pick(player)
	local miner = Miner.saves[player]
	if miner == nil then
		return
	end
	local miner_pick = miner.pick
	if miner_pick >= 5 then
		remote_tell:FireClient(player, "Your pick is the best in the quarry")
		return
	end
	local price = pick_price(miner_pick)
	local miner_coins = miner.coins
	if miner_coins < price then
		remote_tell:FireClient(player, `The next pick costs {price} coins`)
		return
	end
	miner.coins = miner_coins - price
	rivet_show(rivet_shows[4])
	rivet_dirty(Miner, miner)
	miner.pick += 1
	rivet_dirty(Miner, miner)
	remote_tell:FireClient(player, "A new pick: every strike hits harder, and your bag holds more")
end
remote_buy_pick.OnServerEvent:Connect(rivet_thread("remote `buy_pick`", function(player)
	if not remote_buy_pick_limit(player) then
		return
	end
	buy_pick(player)
end))
Miner.loaded:Connect(rivet_thread("`on` at miner.rivet:42", function(player, miner)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _7 = Instance.new("IntValue")
			_7.Name = "Coins"
			local function _8()
				return miner.coins
			end
			rivet_follow(_7, "Value", _8, rivet_shows[4])
			_7.Parent = folder
		end
		do
			local _9 = Instance.new("IntValue")
			_9.Name = "Ore"
			local function _10()
				return miner.mined
			end
			rivet_follow(_9, "Value", _10, rivet_shows[5])
			_9.Parent = folder
		end
	end
	folder.Parent = player
end))
local function near(player, part)
	local root
	local it = player.Character
	if it ~= nil then
		root = it:FindFirstChild("HumanoidRootPart")
	else
		root = nil
	end
	if root ~= nil and not root:IsA("BasePart") then
		root = nil
	end
	if root == nil then
		return false
	end
	return vector.magnitude(root.Position - part.Position) <= 14 + vector.magnitude(part.Size) / 2
end
local function strike(player, rock_)
	local miner = Miner.saves[player]
	if miner == nil then
		return
	end
	if rivet_Rock_hits(rock_) <= 0 then
		return
	end
	if not near(player, rock_) then
		remote_tell:FireClient(player, "Walk up to the rock to mine it")
		return
	end
	if not open(rivet_Rock_zone(rock_)) then
		remote_tell:FireClient(player, "That rock is past a closed gate")
		return
	end
	local miner_bag = miner.bag
	local miner_pick_ = miner.pick
	if bag_count(miner_bag) >= bag_size(miner_pick_) then
		remote_tell:FireClient(player, "Your bag is full: sell your ore at a cart")
		return
	end
	rock_:SetAttribute("hits", math.max(0, rivet_Rock_hits(rock_) - power(miner_pick_)))
	if rivet_Rock_hits(rock_) > 0 then
		return
	end
	miner_bag[rivet_Rock_ore(rock_)] = (miner_bag[rivet_Rock_ore(rock_)] or 0) + 1
	rivet_dirty(Miner, miner)
	miner.mined += 1
	rivet_show(rivet_shows[5])
	rivet_dirty(Miner, miner)
	remote_tell:FireClient(player, `+1 {ore_name(rivet_Rock_ore(rock_))}`)
	regrow(rock_)
end
remote_strike.OnServerEvent:Connect(rivet_thread("remote `strike`", function(player, rock_)
	if not remote_strike_limit(player) then
		return
	end
	if not (typeof(rock_) == "Instance" and rock_:IsA("BasePart") and rock_:HasTag("Rock")) then
		return
	end
	strike(player, rock_)
end))
local function pay(player, gate_)
	local miner = Miner.saves[player]
	if miner == nil then
		return
	end
	if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then
		return
	end
	if not near(player, gate_) then
		remote_tell:FireClient(player, "Walk up to the gate to pay toward it")
		return
	end
	local miner_coins_ = miner.coins
	local give = toll(miner_coins_, rivet_Gate_cost(gate_) - rivet_Gate_paid(gate_))
	if give == 0 then
		remote_tell:FireClient(player, "You have no coins: sell your ore at a cart")
		return
	end
	miner.coins = miner_coins_ - give
	rivet_show(rivet_shows[4])
	rivet_dirty(Miner, miner)
	gate_:SetAttribute("paid", rivet_Gate_paid(gate_) + give)
	if rivet_Gate_paid(gate_) >= rivet_Gate_cost(gate_) then
		swing_open(gate_)
		remote_opened:FireAllClients(player.Name, rivet_Gate_label(gate_))
	end
end
remote_pay.OnServerEvent:Connect(rivet_thread("remote `pay`", function(player, gate_)
	if not remote_pay_limit(player) then
		return
	end
	if not (typeof(gate_) == "Instance" and gate_:IsA("BasePart") and gate_:HasTag("Gate")) then
		return
	end
	pay(player, gate_)
end))
local function sell(player, cart_)
	local miner = Miner.saves[player]
	if miner == nil then
		return
	end
	if not near(player, cart_) then
		remote_tell:FireClient(player, "Walk up to the cart to sell")
		return
	end
	local miner_bag_ = miner.bag
	local count = bag_count(miner_bag_)
	if count == 0 then
		remote_tell:FireClient(player, "Your bag is empty: click a rock to mine it")
		return
	end
	local coins = sale(miner_bag_, rivet_Cart_rate(cart_))
	miner.coins += coins
	rivet_show(rivet_shows[4])
	rivet_dirty(Miner, miner)
	miner.bag = {}
	rivet_dirty(Miner, miner)
	remote_tell:FireClient(player, `Sold {count} ore for {coins} coins`)
end
remote_sell.OnServerEvent:Connect(rivet_thread("remote `sell`", function(player, cart_)
	if not remote_sell_limit(player) then
		return
	end
	if not (typeof(cart_) == "Instance" and cart_:IsA("BasePart") and cart_:HasTag("Cart")) then
		return
	end
	sell(player, cart_)
end))
build_quarry()
rivet_saved_start({Miner})
return nil
