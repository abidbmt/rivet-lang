--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local astar = require(script.Parent.Packages.astar)
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 926 248 932 0 933 13 934 14 935 13 936 17 937 18 938 17 939 21 940 22 948 21 949 26 950 27 951 26 952 31 953 32 954 33 955 34 957 36 958 37 959 38 960 39 963 40 964 41 965 42 966 43 969 44 972 45 975 48 977 49 978 50 980 52 981 53 983 54 988 55 991 56 992 57 993 58 994 59 996 61 1001 64 1002 65 1003 66 1008 69 1009 66 1010 73 1011 74 1012 75 1013 76 1014 77 1015 78 1016 79 1017 80 1018 81 1021 84 1022 85 1027 90 1028 85 1029 94 1030 95 1031 94 1032 98 1033 99 1039 98 1040 103 1041 104 1042 105 1043 106 1044 107 1048 108 1054 111 1055 108 1056 116 1057 117 1058 118 1062 119 1063 120 1069 121 1071 122 1072 123 1075 124 1077 125 1079 127 1083 131 1085 133 1086 131 1087 137 1088 138 1089 137 1090 141 1091 142 1092 141 1093 153 1094 154 1095 155 1096 156 1098 158 1099 159 1102 160 1103 161 1104 162 1105 163 1106 164 1109 165 1110 166 1111 167 1119 168 1122 169 1126 173 1127 169 1128 236 1129 237 1130 238 1131 239 1132 240 1133 241 1134 242 1135 243 1136 244 1137 267 1138 268 1142 269 1143 270 1144 271 1146 273 1148 274 1149 275 1151 277 1152 275 1153 280 1154 281 1158 282 1160 283 1162 285 1164 286 1167 287 1168 288 1170 289 1172 290 1175 294 1176 295 1178 296 1181 297 1191 296 1193 305 1194 308 1195 309 1196 310 1197 311 1200 312 1210 313 1219 311 1220 315 1221 316 1222 317 1223 318 1224 319 1225 320 1229 324 1230 325 1231 326 1233 328 1234 326 1235 331 1236 332 1238 333 1239 334 1240 335 1241 336 1242 337 1243 338 1244 339 1245 332 1247 344 1248 345 1249 346 1260 347 1261 348 1262 349 1263 350 1264 351 1265 352 1266 353 1267 354 1268 355 1269 356 1270 358 1271 359 1279 347 1280 361 1281 362 1291 363 1294 368 1295 369 1296 370 1297 371 1298 372 1299 373 1300 374 1301 375 1302 376 1303 377 1304 379 1305 380 1313 369 1314 382 1315 383 1325 384 1326 385 1328 387 1329 388 1330 389 1331 390 1332 391 1336 405 1337 406 1338 407 1340 408 1341 409 1342 410 1343 411 1347 412 1348 413 1349 414 1350 415 1351 417 1352 418 1359 419 1364 420 1376 419 1378 408 1379 423 1380 424 1381 425 1382 426 1383 427 1384 428 1386 430 1387 431 1388 432 1389 433 1390 434 1391 435 1393 437 1398 443 1399 444 1409 445 1410 446 1414 450 1415 451 1416 452 1417 453 1418 454 1422 455 1426 456 1427 457 1428 458 1429 459 1432 462 1433 459 1434 465 1435 466 1436 467 1440 468 1444 469 1445 470 1447 471 1448 472 1450 473 1454 534 1455 535 1456 0", {"rules.rivet", 0, "look.rivet", 235, "keeper.rivet", 244, "garden.rivet", 299, "gardener.rivet", 394, "screen.rivet", 476, "main.rivet", 529}, debug.info(1, "l") - 13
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
	false,
	rivet_set(), -- Keeper.banked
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
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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
local Keeper = rivet_saved("Keeper", function()
	return {banked = 0, jar = 0}
end, {
	{"banked", "int", nil},
	{"jar", "int", nil},
}, rivet_dirty)
local hedge, fountain, firefly, hunted, catch_near
@native local function index(x: number, y: number)
	return (y - 1) * 13 + x
end
@native local function inside(x: number, y: number)
	return x >= 1 and x <= 13 and y >= 1 and y <= 13
end
@native local function is_open(open: {any}, x: number, y: number)
	local _1 = inside(x, y)
	if _1 then
		local _2 = index(x, y)
		local _3 = open[_2]
		if _3 == nil then rivet_past_end(open, _2) end
		_1 = _3
	end
	return _1
end
@native local function next(seed: number)
	return seed * 16807 % 2147483647
end
@native local function carve(seed: number)
	local open: {any} = {}
	for _ = 1, 169 do
		table.insert(open, false)
	end
	local roll: number = seed % 2147483646 + 1
	local stack: {any} = {{x = 7, y = 7}}
	local depth: number = 1
	local _4 = index(7, 7)
	if open[_4] == nil then rivet_past_end(open, _4) end
	open[_4] = true
	while depth > 0 do
		local at: {any} = stack[depth] or rivet_past_end(stack, depth)
		local ways: {any} = {}
		local at_x: number = at.x
		local at_y: number = at.y
		for _, way: {any} in {{x = 2, y = 0}, {x = -2, y = 0}, {x = 0, y = 2}, {x = 0, y = -2}} do
			local way_x: number = way.x
			local way_y: number = way.y
			if inside(at_x + way_x, at_y + way_y) and not is_open(open, at_x + way_x, at_y + way_y) then
				table.insert(ways, way)
			end
		end
		local ways_len: number = #ways
		if ways_len == 0 then
			depth -= 1
			continue
		end
		roll = next(roll)
		local _5 = roll % (if ways_len == 0 then rivet_nonzero(0, "%") else ways_len) + 1
		local way: {any} = ways[_5] or rivet_past_end(ways, _5)
		local way_x_: number = way.x
		local way_y_: number = way.y
		local _6 = index(at_x + way_x_ // 2, at_y + way_y_ // 2)
		if open[_6] == nil then rivet_past_end(open, _6) end
		open[_6] = true
		local _7 = index(at_x + way_x_, at_y + way_y_)
		if open[_7] == nil then rivet_past_end(open, _7) end
		open[_7] = true
		depth += 1
		local room: {any} = {x = at_x + way_x_, y = at_y + way_y_}
		if depth > #stack then
			table.insert(stack, room)
		else
			local _8 = depth
			if stack[_8] == nil then rivet_past_end(stack, _8) end
			stack[_8] = room
		end
	end
	for x = 6, 8 do
		for y = 6, 8 do
			local _9 = index(x, y)
			if open[_9] == nil then rivet_past_end(open, _9) end
			open[_9] = true
		end
	end
	return open
end
@native local function dead_ends(open: {any})
	local ends: {any} = {}
	for y = 1, 13 do
		for x = 1, 13 do
			if x % 2 == 1 and y % 2 == 1 and is_open(open, x, y) and math.abs(x - 7) + math.abs(y - 7) > 4 then
				local ways: number = 0
				for _, way: {any} in {{x = 1, y = 0}, {x = -1, y = 0}, {x = 0, y = 1}, {x = 0, y = -1}} do
					if is_open(open, x + way.x, y + way.y) then
						ways += 1
					end
				end
				if ways == 1 then
					table.insert(ends, {x = x, y = y})
				end
			end
		end
	end
	return ends
end
@native local function spot_of(cell: {any}, height: number)
	return Vector3.new((cell.x - 7) * 8, height, (cell.y - 7) * 8)
end
local function cell_of(at: vector)
	local _10 = math.round(at.X / 8) + 7
	if _10 * 0 ~= 0 then rivet_whole("math.round") end
	local _11 = _10
	local _12 = math.round(at.Z / 8) + 7
	if _12 * 0 ~= 0 then rivet_whole("math.round") end
	return {x = _11, y = _12}
end
@native local function grid_of(open: {any})
	local grid: {any} = astar.Grid({["width"] = 13, ["height"] = 13, ["blockProbability"] = 0})
	for y = 1, 13 do
		for x = 1, 13 do
			local node: {any} = grid:getNode(x, y)
			if node == nil then
				continue
			end
			local _13 = index(x, y)
			local _14 = open[_13]
			if _14 == nil then rivet_past_end(open, _13) end
			node.walkable = _14
		end
	end
	return grid
end
@native local function route(grid: {any}, open: {any}, from: {any}, to: {any})
	local cells: {any} = {}
	local path: {any} = astar.AStar({["grid"] = grid}):findPath(from.x, from.y, to.x, to.y)
	if path == nil then
		return cells
	end
	for _, node: {any} in path do
		local _15 = math.round(node.x)
		if _15 * 0 ~= 0 then rivet_whole("math.round") end
		local _16 = _15
		local _17 = math.round(node.y)
		if _17 * 0 ~= 0 then rivet_whole("math.round") end
		local cell: {any} = {x = _16, y = _17}
		local cells_len: number = #cells
		if cells_len > 0 then
			local last: {any} = cells[cells_len] or rivet_past_end(cells, cells_len)
			local last_x: number = last.x
			local cell_x: number = cell.x
			if last_x ~= cell_x and last.y ~= cell.y then
				local last_y: number = last.y
				if is_open(open, cell_x, last_y) then
					table.insert(cells, {x = cell_x, y = last_y})
				else
					table.insert(cells, {x = last_x, y = cell.y})
				end
			end
		end
		table.insert(cells, cell)
	end
	return cells
end
local function room_in_jar(carried: number)
	return math.max(0, 5 - carried)
end
local function title(banked: number)
	return if banked >= 200 then "Lamplighter" else if banked >= 60 then "Night Warden" else if banked >= 15 then "Moth Friend" else "Wanderer"
end
@native local function reached(open: {any})
	local seen: {any} = {}
	for _ = 1, 169 do
		table.insert(seen, false)
	end
	local todo: {any} = {{x = 7, y = 7}}
	local _18 = index(7, 7)
	if seen[_18] == nil then rivet_past_end(seen, _18) end
	seen[_18] = true
	local at: number = 1
	while at <= #todo do
		local cell: {any} = todo[at] or rivet_past_end(todo, at)
		at += 1
		local cell_x_: number = cell.x
		local cell_y: number = cell.y
		for _, way: {any} in {{x = 1, y = 0}, {x = -1, y = 0}, {x = 0, y = 1}, {x = 0, y = -1}} do
			local x: number = cell_x_ + way.x
			local y: number = cell_y + way.y
			local _19 = is_open(open, x, y)
			if _19 then
				local _20 = index(x, y)
				local _21 = seen[_20]
				if _21 == nil then rivet_past_end(seen, _20) end
				_19 = not _21
			end
			if _19 then
				local _22 = index(x, y)
				if seen[_22] == nil then rivet_past_end(seen, _22) end
				seen[_22] = true
				table.insert(todo, {x = x, y = y})
			end
		end
	end
	return #todo
end
local HEDGE: Color3 = Color3.fromRGB(46, 84, 50)
local LAWN: Color3 = Color3.fromRGB(70, 104, 62)
local STONE: Color3 = Color3.fromRGB(150, 146, 156)
local WATER: Color3 = Color3.fromRGB(90, 150, 200)
local FIREFLY: Color3 = Color3.fromRGB(220, 255, 120)
local LANTERN: Color3 = Color3.fromRGB(255, 120, 70)
local PANEL: Color3 = Color3.fromRGB(24, 28, 34)
local LIGHT: Color3 = Color3.fromRGB(232, 236, 226)
local GOLD: Color3 = Color3.fromRGB(246, 210, 110)
local function catch_firefly(player)
	local keeper: {any} = Keeper.saves[player]
	if keeper == nil then
		return false
	end
	if keeper.jar >= 5 then
		remote_tell:FireClient(player, "Your jar is full: bring it to the fountain")
		return false
	end
	keeper.jar += 1
	rivet_dirty(Keeper, keeper)
	if keeper.jar == 1 then
		remote_tell:FireClient(player, "The gardener has seen your light")
	end
	return true
end
local function bank(player)
	local keeper: {any} = Keeper.saves[player]
	if keeper == nil then
		return
	end
	local keeper_jar: number = keeper.jar
	if keeper_jar == 0 then
		return
	end
	local keeper_banked: number = keeper.banked
	local was: string = title(keeper_banked)
	keeper.banked = keeper_banked + keeper_jar
	rivet_show(rivet_shows[3])
	rivet_dirty(Keeper, keeper)
	remote_tell:FireClient(player, `{keeper.jar} fireflies set free at the fountain`)
	keeper.jar = 0
	rivet_dirty(Keeper, keeper)
	local keeper_banked_: number = keeper.banked
	if title(keeper_banked_) ~= was then
		remote_tell:FireClient(player, `You are now a {title(keeper_banked_)}`)
	end
end
Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:50", function(player, keeper: {any})
	keeper.jar = 0
	rivet_dirty(Keeper, keeper)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _23 = Instance.new("IntValue")
			_23.Name = "Fireflies"
			local function _24()
				return keeper.banked
			end
			rivet_follow(_23, "Value", _24, rivet_shows[3])
			_23.Parent = folder
		end
	end
	folder.Parent = player
end, true))
local GATE: {any} = {x = 7, y = 16}
@native local function build_garden(open: {any})
	Lighting.ClockTime = 18.4
	Lighting.Brightness = 1.2
	local garden = Instance.new("Folder")
	garden.Name = "Garden"
	do
		do
			local _25 = Instance.new("Part")
			_25.Name = "Lawn"
			_25.Size = Vector3.new(150, 1, 170)
			_25.CFrame = CFrame.new(0, -0.5, 10)
			_25.Color = LAWN
			_25.Material = Enum.Material.Grass
			_25.Anchored = true
			_25.Parent = garden
		end
		do
			local _26 = Instance.new("SpawnLocation")
			_26.Size = Vector3.new(8, 1, 8)
			_26.CFrame = CFrame.new(spot_of(GATE, 0.5))
			_26.Anchored = true
			_26.Neutral = true
			_26.Parent = garden
		end
	end
	garden.Parent = workspace
	for y = 0, 14 do
		for x = 0, 14 do
			local ring: boolean = x == 0 or y == 0 or x == 14 or y == 14
			local gate: boolean = x == 7 and y == 14
			if ring and not gate or not ring and not is_open(open, x, y) then
				hedge({x = x, y = y}, garden)
			end
		end
	end
	fountain(garden)
	for _, cell: {any} in dead_ends(open) do
		firefly(cell, garden)
	end
	return garden
end
@native function hedge(cell: {any}, garden)
	do
		local _27 = Instance.new("Part")
		_27.Name = "Hedge"
		_27.Size = Vector3.new(8, 9, 8)
		_27.CFrame = CFrame.new(spot_of(cell, 4.5))
		_27.Color = HEDGE
		_27.Material = Enum.Material.LeafyGrass
		_27.Anchored = true
		_27.Parent = garden
	end
end
function fountain(garden)
	local at: vector = spot_of({x = 7, y = 7}, 0)
	do
		local _28 = Instance.new("Part")
		_28.Name = "Basin"
		_28.Shape = Enum.PartType.Cylinder
		_28.Size = Vector3.new(1.6, 14, 14)
		_28.CFrame = CFrame.new(at + Vector3.new(0, 0.8, 0)) * CFrame.Angles(0, 0, math.rad(90))
		_28.Color = STONE
		_28.Material = Enum.Material.Marble
		_28.Anchored = true
		_28.Parent = garden
	end
	local water = Instance.new("Part")
	water.Name = "Fountain"
	water.Shape = Enum.PartType.Cylinder
	water.Size = Vector3.new(0.4, 12, 12)
	water.CFrame = CFrame.new(at + Vector3.new(0, 1.7, 0)) * CFrame.Angles(0, 0, math.rad(90))
	water.Color = WATER
	water.Material = Enum.Material.Glass
	water.Transparency = 0.3
	water.Anchored = true
	water.CanCollide = false
	do
		do
			local _29 = Instance.new("PointLight")
			_29.Color = WATER
			_29.Range = 16
			_29.Brightness = 1
			_29.Parent = water
		end
	end
	water.Parent = garden
	water.Touched:Connect(rivet_thread("`on` at garden.rivet:62", function(hit)
		local _31 = hit.Parent
		if _31 ~= nil and not _31:IsA("Model") then _31 = nil end
		local _30 = _31
		if _30 == nil then
			return
		end
		local player = Players:GetPlayerFromCharacter(_30)
		if player == nil then
			return
		end
		bank(player)
	end, true))
end
@native function firefly(cell: {any}, garden)
	local fly = Instance.new("Part")
	fly.Name = "Firefly"
	fly.Shape = Enum.PartType.Ball
	fly.Size = Vector3.new(1.4, 1.4, 1.4)
	fly.CFrame = CFrame.new(spot_of(cell, 3))
	fly.Color = FIREFLY
	fly.Material = Enum.Material.Neon
	fly.Anchored = true
	fly.CanCollide = false
	do
		do
			local _32 = Instance.new("PointLight")
			_32.Color = FIREFLY
			_32.Range = 12
			_32.Brightness = 2
			_32.Parent = fly
		end
	end
	fly.Parent = garden
	fly.Touched:Connect(rivet_thread("`on` at garden.rivet:83", function(hit)
		local _34 = hit.Parent
		if _34 ~= nil and not _34:IsA("Model") then _34 = nil end
		local _33 = _34
		if _33 == nil then
			return
		end
		local player = Players:GetPlayerFromCharacter(_33)
		if player == nil then
			return
		end
		if not catch_firefly(player) then
			return
		end
		fly.Transparency = 1
		fly.CanTouch = false
		task.delay(15, rivet_thread("`after` at garden.rivet:90", function()
			fly.Transparency = 0
			fly.CanTouch = true
		end, true))
	end, true))
end
local function start_gardener(open: {any}, garden)
	local grid: {any} = grid_of(open)
	local at: {any} = {x = 7, y = 8}
	local at_shows = rivet_set()
	local body = Instance.new("Part")
	body.Name = "Gardener"
	body.Size = Vector3.new(3, 7, 3)
	local function _35()
		return CFrame.new(spot_of(at, 3.5))
	end
	rivet_follow(body, "CFrame", _35, at_shows)
	body.Color = PANEL
	body.Material = Enum.Material.Fabric
	body.Anchored = true
	body.CanCollide = false
	do
		do
			local _36 = Instance.new("PointLight")
			_36.Color = LANTERN
			_36.Range = 20
			_36.Brightness = 3
			_36.Parent = body
		end
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 160, 0, 30)
		billboardgui.StudsOffset = Vector3.new(0, 5, 0)
		billboardgui.MaxDistance = 60
		do
			do
				local _37 = Instance.new("TextLabel")
				_37.Text = "The Gardener"
				_37.Size = UDim2.new(1, 0, 1, 0)
				_37.BackgroundTransparency = 1
				_37.TextColor3 = LANTERN
				_37.TextStrokeTransparency = 0.3
				_37.TextScaled = true
				_37.Font = Enum.Font.BuilderSansBold
				_37.Parent = billboardgui
			end
		end
		billboardgui.Parent = body
	end
	body.Parent = garden
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at gardener.rivet:29", @native function()
		while true do
			local way: {any} = route(grid, open, at, hunted(open, body.Position) or {x = 7, y = 8})
			if #way < 2 then
				task.wait(0.55)
				continue
			end
			local from: vector = spot_of(at, 3.5)
			local to: vector = spot_of(way[2] or rivet_past_end(way, 2), 3.5)
			for i = 1, 5 do
				body.CFrame = CFrame.lookAt(from:Lerp(to, i / 5), to + (to - from))
				task.wait(0.11000000000000001)
				catch_near(body.Position)
			end
			at = way[2] or rivet_past_end(way, 2)
			rivet_show(at_shows)
		end
	end)), garden))
end
@native local function cell_of_player(player, open: {any})
	local root
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)
	if it ~= nil then
		root = rivet_child_sure(it, "HumanoidRootPart")
	else
		root = nil
	end
	if root == nil then
		return nil
	end
	local cell: {any} = cell_of(root.Position)
	local cell_x__: number = cell.x
	local cell_y_: number = cell.y
	return if inside(cell_x__, cell_y_) and is_open(open, cell_x__, cell_y_) then cell else nil
end
@native function hunted(open: {any}, from: vector)
	local best: {any}? = nil
	local near: number = 0
	for _, player in Players:GetPlayers() do
		local keeper: {any} = Keeper.saves[player]
		if keeper == nil then
			continue
		end
		local cell: {any} = cell_of_player(player, open)
		if cell == nil then
			continue
		end
		local far: number = vector.magnitude(spot_of(cell, from.Y) - from)
		if keeper.jar > 0 and (best == nil or far < near) then
			best = cell
			near = far
		end
	end
	return best
end
@native function catch_near(at: vector)
	for _, player in Players:GetPlayers() do
		local keeper: {any} = Keeper.saves[player]
		if keeper == nil then
			continue
		end
		local character = rivet_as_kids(player.Character, rivet_kids_Character, false)
		if character == nil then
			continue
		end
		local root = rivet_child_sure(character, "HumanoidRootPart")
		local keeper_jar_: number = keeper.jar
		if keeper_jar_ > 0 and vector.magnitude(root.Position - at) < 5 then
			remote_tell:FireClient(player, `The gardener caught you: your {keeper_jar_} fireflies flew off`)
			keeper.jar = 0
			rivet_dirty(Keeper, keeper)
			character:PivotTo(CFrame.new(spot_of(GATE, 4)))
		end
	end
end
local open: {any} = carve(os.time())
start_gardener(open, build_garden(open))
rivet_saved_start({Keeper})
return nil
