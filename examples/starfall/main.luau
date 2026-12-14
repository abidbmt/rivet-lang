--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 954 6 955 22 956 23 957 22 958 27 959 28 960 29 961 28 962 33 963 34 966 33 967 38 968 39 969 40 970 39 971 44 972 45 973 44 974 48 975 49 976 48 977 53 978 54 979 53 980 58 981 59 982 60 983 61 984 60 985 65 986 66 987 65 988 79 989 80 990 79 991 169 992 170 996 171 1000 174 1001 175 1005 176 1006 177 1007 178 1009 180 1012 181 1015 182 1017 183 1019 187 1020 188 1021 189 1025 190 1027 191 1030 192 1031 193 1033 195 1035 197 1036 195 1037 200 1038 201 1041 202 1050 203 1060 201 1062 206 1063 207 1064 208 1065 209 1066 210 1067 211 1068 212 1069 213 1070 214 1071 215 1072 216 1073 219 1074 220 1075 221 1076 222 1077 223 1078 224 1079 225 1080 226 1081 227 1082 228 1083 229 1084 230 1085 232 1086 233 1094 220 1095 235 1096 236 1099 243 1100 244 1101 245 1102 246 1103 247 1104 248 1107 249 1109 250 1110 251 1111 252 1112 253 1113 254 1114 255 1115 256 1116 249 1118 258 1120 259 1121 260 1122 261 1123 262 1124 263 1125 264 1126 265 1127 258 1129 267 1131 268 1132 269 1133 270 1134 271 1135 272 1136 273 1137 274 1138 267 1140 276 1141 277 1142 278 1143 279 1144 280 1145 281 1146 282 1147 283 1148 284 1149 285 1150 286 1158 276 1160 248 1161 289 1162 290 1163 291 1164 292 1166 294 1167 292 1168 297 1169 298 1171 299 1172 300 1173 301 1174 302 1175 303 1176 304 1177 305 1178 298 1179 307 1180 308 1182 309 1183 310 1184 311 1185 312 1186 313 1187 314 1188 315 1189 316 1190 308 1192 342 1193 343 1194 345 1195 346 1196 347 1197 356 1204 357 1205 358 1207 360 1208 361 1209 363 1210 364 1211 365 1212 366 1213 367 1214 368 1217 371 1218 372 1220 375 1221 376 1222 377 1223 378 1224 379 1225 380 1226 381 1227 382 1228 383 1229 384 1230 385 1231 386 1232 387 1233 389 1235 392 1236 393 1237 395 1238 396 1239 397 1241 398 1243 400 1244 401 1245 402 1246 403 1247 404 1248 405 1249 406 1250 407 1251 408 1252 409 1253 410 1254 412 1255 413 1262 414 1264 415 1265 416 1266 417 1267 418 1268 419 1269 420 1270 414 1273 401 1274 423 1276 427 1277 428 1278 429 1279 430 1280 431 1282 433 1283 434 1284 435 1285 436 1287 437 1292 443 1293 444 1298 445 1299 446 1300 447 1301 448 1303 450 1304 451 1305 452 1306 453 1307 454 1312 458 1313 459 1318 460 1319 461 1320 462 1324 463 1325 464 1327 467 1328 468 1329 469 1330 470 1331 471 1332 472 1333 473 1334 474 1338 478 1339 479 1340 480 1344 481 1345 482 1347 484 1348 485 1349 486 1350 487 1351 488 1353 490 1355 492 1359 493 1360 494 1362 496 1363 497 1364 498 1370 504 1371 505 1372 506 1373 507 1374 508 1387 509 1388 510 1389 511 1390 512 1394 517 1395 518 1398 519 1399 520 1400 521 1401 522 1402 523 1404 525 1405 526 1406 527 1407 528 1408 529 1410 531 1411 532 1414 536 1415 537 1416 536 1417 633 1418 634 1419 0", {"rules.rivet", 0, "gatherer.rivet", 136, "look.rivet", 205, "meadow.rivet", 238, "sky.rivet", 318, "screen.rivet", 564, "main.rivet", 629}, debug.info(1, "l") - 13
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
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end
local function rivet_entity(name: string, keys: { string }): any
	local e: any = { 0, 0, {}, {}, {}, name, keys }
	for _, k in keys do
		e[k] = {}
	end
	return e
end
local function rivet_remove(e: any, h: number)
	local s = h % 16777216
	local ids = e[5]
	if ids[s] ~= h then
		return
	end
	ids[s] = false
	e[2] -= 1
	local free = e[3]
	free[#free + 1] = s
	for _, k in e[7] do
		e[k][s] = nil
	end
end
local function rivet_has(e: any, h: number): boolean
	return e[5][h % 16777216] == h
end
local function rivet_slot(e: any, h: number, ...): number
	local s = h % 16777216
	if e[5][s] == h then
		return s
	end
	error(`this {e[6]} was removed`, 2)
end
local Star = rivet_entity("Star", {"part", "at", "speed", "size"})
local Star_part, Star_at, Star_speed, Star_size = Star.part, Star.at, Star.speed, Star.size
local function rivet_add_Star(v1, v2, v3, v4)
	local free = Star[3]
	local s = #free
	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Star[1] + 1
		Star[1] = s
	end
	Star[2] += 1
	local n = (Star[4][s] or 0) + 1
	Star[4][s] = n
	local h = s + n * 16777216
	Star[5][s] = h
	Star_part[s] = v1
	Star_at[s] = v2
	Star_speed[s] = v3
	Star_size[s] = v4
	return h
end
local Mote = rivet_entity("Mote", {"at", "speed", "age", "resting", "dim", "part"})
local Mote_at, Mote_speed, Mote_age, Mote_resting, Mote_dim, Mote_part = Mote.at, Mote.speed, Mote.age, Mote.resting, Mote.dim, Mote.part
local function rivet_add_Mote(v1, v2, v3, v4, v5, v6)
	local free = Mote[3]
	local s = #free
	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Mote[1] + 1
		Mote[1] = s
	end
	Mote[2] += 1
	local n = (Mote[4][s] or 0) + 1
	Mote[4][s] = n
	local h = s + n * 16777216
	Mote[5][s] = h
	Mote_at[s] = v1
	Mote_speed[s] = v2
	Mote_age[s] = v3
	Mote_resting[s] = v4
	Mote_dim[s] = v5
	Mote_part[s] = v6
	return h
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
	rivet_set(), -- Gatherer.banked
	rivet_set(), -- Gatherer.carried
}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_shaken = Instance.new("RemoteEvent")
remote_shaken.Name = "shaken"
remote_shaken.Parent = rivet_remotes
local remote_shower_now = Instance.new("RemoteEvent")
remote_shower_now.Name = "shower_now"
remote_shower_now.Parent = rivet_remotes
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
local Gatherer = rivet_saved("Gatherer", function()
	return {carried = 0, banked = 0, most = 0}
end, {
	{"carried", "int", nil},
	{"banked", "int", nil},
	{"most", "int", nil},
}, rivet_dirty)
local tree
local WELL_AT: vector = Vector3.new(0, 0.5, -26)
local function in_shower(t: number)
	return t % 100 >= 80
end
local function stars_per_second(t: number)
	local base: number = math.min(0.5 + t / 400, 1.5)
	return if in_shower(t) then base * 4 else base
end
local function motes_of(size: number)
	local _1 = math.round(6 + size * 6)
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end
@native local function burst(i: number, n: number, up: number)
	local turn: number = i / n * math.pi * 2
	return Vector3.new(math.cos(turn) * 16, up, math.sin(turn) * 16)
end
local function bounce(speed: vector)
	return Vector3.new(speed.X * 0.6, -speed.Y * 0.35, speed.Z * 0.6)
end
local function settled(speed: vector)
	return vector.magnitude(speed) < 2
end
local function dropped(carried: number)
	return carried // 3
end
@native local function spot(a: number, b: number)
	local reach: number = math.sqrt(a) * 62
	local turn: number = b * math.pi * 2
	return Vector3.new(math.cos(turn) * reach, 0.5, math.sin(turn) * reach)
end
local function title(banked: number)
	return if banked >= 5000 then "Keeper of the Sky" else if banked >= 1500 then "Star Shepherd" else if banked >= 400 then "Dust Gatherer" else if banked >= 60 then "Night Walker" else "Stargazer"
end
local function short(n: number)
	return if n >= 10000 then `{n // 1000}k` else `{n}`
end
@native local function gather(player)
	local gatherer: {any} = Gatherer.saves[player]
	if gatherer == nil then
		return
	end
	gatherer.carried += 1
	rivet_show(rivet_shows[4])
	rivet_dirty(Gatherer, gatherer)
end
@native local function bank(player)
	local gatherer: {any} = Gatherer.saves[player]
	if gatherer == nil then
		return
	end
	local dust: number = gatherer.carried
	if dust == 0 then
		return
	end
	gatherer.banked += dust
	rivet_show(rivet_shows[3])
	rivet_dirty(Gatherer, gatherer)
	gatherer.carried = 0
	rivet_show(rivet_shows[4])
	rivet_dirty(Gatherer, gatherer)
	gatherer.most = math.max(gatherer.most, dust)
	rivet_dirty(Gatherer, gatherer)
	remote_tell:FireClient(player, `You poured {dust} dust into the well`)
end
@native local function knock(player, from: vector)
	remote_shaken:FireClient(player, from)
	local gatherer: {any} = Gatherer.saves[player]
	if gatherer == nil then
		return 0
	end
	local gatherer_carried: number = gatherer.carried
	local lost: number = dropped(gatherer_carried)
	gatherer.carried = gatherer_carried - lost
	rivet_show(rivet_shows[4])
	rivet_dirty(Gatherer, gatherer)
	if lost > 0 then
		remote_tell:FireClient(player, `A star landed beside you: {lost} dust flew from your hands`)
	else
		remote_tell:FireClient(player, "A star landed beside you!")
	end
	return lost
end
Gatherer.loaded:Connect(rivet_thread("`on` at gatherer.rivet:64", function(player, gatherer: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	do
		do
			local _2 = Instance.new("IntValue")
			_2.Name = "Banked"
			local function _3()
				return gatherer.banked
			end
			rivet_follow(_2, "Value", _3, rivet_shows[3])
			_2.Parent = folder
		end
		do
			local _4 = Instance.new("IntValue")
			_4.Name = "In hand"
			local function _5()
				return gatherer.carried
			end
			rivet_follow(_4, "Value", _5, rivet_shows[4])
			_4.Parent = folder
		end
	end
	folder.Parent = player
end, true))
local NIGHT: Color3 = Color3.fromRGB(70, 84, 130)
local GRASS: Color3 = Color3.fromRGB(38, 70, 52)
local EDGE: Color3 = Color3.fromRGB(28, 50, 40)
local STONE: Color3 = Color3.fromRGB(120, 124, 136)
local BARK: Color3 = Color3.fromRGB(70, 52, 40)
local LEAVES: Color3 = Color3.fromRGB(32, 60, 48)
local STAR: Color3 = Color3.fromRGB(255, 236, 170)
local MOTE: Color3 = Color3.fromRGB(170, 220, 255)
local POOL: Color3 = Color3.fromRGB(120, 180, 255)
local LIGHT: Color3 = Color3.fromRGB(236, 238, 248)
local GOLD: Color3 = Color3.fromRGB(255, 214, 120)
local function flash(at: vector, size: number)
	local part = Instance.new("Part")
	part.Name = "Flash"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = STAR
	part.Material = Enum.Material.Neon
	part.Transparency = 0.3
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	do
		do
			local _6 = Instance.new("PointLight")
			_6.Color = STAR
			_6.Range = 30
			_6.Brightness = 4
			_6.Parent = part
		end
	end
	part.Parent = workspace
	task.delay(0.35, rivet_thread("`after` at look.rivet:30", function()
		part:Destroy()
	end, true))
end
@native local function build_meadow()
	Lighting.ClockTime = 0.5
	Lighting.Brightness = 1
	Lighting.OutdoorAmbient = NIGHT
	Lighting.Ambient = Color3.fromRGB(40, 46, 70)
	local meadow = Instance.new("Folder")
	meadow.Name = "Meadow"
	do
		do
			local _7 = Instance.new("Part")
			_7.Name = "Grass"
			_7.Shape = Enum.PartType.Cylinder
			_7.Size = Vector3.new(1, 132, 132)
			_7.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90))
			_7.Color = GRASS
			_7.Material = Enum.Material.Grass
			_7.Anchored = true
			_7.Parent = meadow
		end
		do
			local _8 = Instance.new("Part")
			_8.Name = "Edge"
			_8.Shape = Enum.PartType.Cylinder
			_8.Size = Vector3.new(0.8, 142, 142)
			_8.CFrame = CFrame.new(0, -0.09999999999999998, 0) * CFrame.Angles(0, 0, math.rad(90))
			_8.Color = EDGE
			_8.Material = Enum.Material.Ground
			_8.Anchored = true
			_8.Parent = meadow
		end
		do
			local _9 = Instance.new("Part")
			_9.Name = "Well"
			_9.Shape = Enum.PartType.Cylinder
			_9.Size = Vector3.new(2.4, 9, 9)
			_9.CFrame = CFrame.new(WELL_AT + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_9.Color = STONE
			_9.Material = Enum.Material.Cobblestone
			_9.Anchored = true
			_9.Parent = meadow
		end
		local part_ = Instance.new("Part")
		part_.Name = "Pool"
		part_.Shape = Enum.PartType.Cylinder
		part_.Size = Vector3.new(0.4, 7, 7)
		part_.CFrame = CFrame.new(WELL_AT + Vector3.new(0, 2.3, 0)) * CFrame.Angles(0, 0, math.rad(90))
		part_.Color = POOL
		part_.Material = Enum.Material.Neon
		part_.Transparency = 0.2
		part_.Anchored = true
		do
			do
				local _10 = Instance.new("PointLight")
				_10.Color = POOL
				_10.Range = 22
				_10.Brightness = 2
				_10.Parent = part_
			end
		end
		part_.Parent = meadow
	end
	meadow.Parent = workspace
	for i = 0, 13 do
		local turn: number = i / 14 * math.pi * 2 + 0.2
		local reach: number = 60 + i % 3 * 3
		tree(Vector3.new(math.cos(turn) * reach, 0.5, math.sin(turn) * reach), 9 + i % 4 * 2, meadow)
	end
	return meadow
end
@native function tree(at: vector, height: number, meadow)
	do
		local _11 = Instance.new("Part")
		_11.Name = "Trunk"
		_11.Size = Vector3.new(1.6, height, 1.6)
		_11.CFrame = CFrame.new(at + Vector3.new(0, height / 2, 0))
		_11.Color = BARK
		_11.Material = Enum.Material.Wood
		_11.Anchored = true
		_11.Parent = meadow
	end
	local crown: number = height * 0.7
	do
		local _12 = Instance.new("Part")
		_12.Name = "Leaves"
		_12.Shape = Enum.PartType.Ball
		_12.Size = Vector3.new(crown, crown, crown)
		_12.CFrame = CFrame.new(at + Vector3.new(0, height, 0))
		_12.Color = LEAVES
		_12.Material = Enum.Material.Grass
		_12.Anchored = true
		_12.Parent = meadow
	end
end
local walkers: {any} = {}
local spots: {any} = {}
local clock: number = 0
local owed: number = 0
local showering: boolean = false
@native local function drift(mote, dt: number, mote_slot)
	if not mote_slot then
		mote_slot = mote % 16777216
		if Mote[5][mote_slot] ~= mote then
			mote_slot = nil
		end
	end
	if Mote_resting[mote_slot or rivet_slot(Mote, mote)] then
		return
	end
	local speed: vector = Mote_speed[mote_slot] - Vector3.new(0, 70 * dt, 0)
	local at: vector = Mote_at[mote_slot] + speed * dt
	if at.Y <= 0.95 then
		at = Vector3.new(at.X, 0.95, at.Z)
		speed = bounce(speed)
		if settled(speed) then
			Mote_resting[mote_slot] = true
			speed = Vector3.new(0, 0, 0)
		end
	end
	Mote_at[mote_slot] = at
	Mote_speed[mote_slot] = speed
end
@native local function throw(at: vector, speed: vector, sky)
	local part = Instance.new("Part")
	part.Name = "Mote"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.9, 0.9, 0.9)
	part.CFrame = CFrame.new(at)
	part.Color = MOTE
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = sky
	rivet_add_Mote(at, speed, 0, false, false, part)
end
local function drop_star(sky)
	local size: number = 1.4 + math.random() * 1.6
	local aim: vector = spot(math.random(), math.random())
	if #walkers > 0 and math.random() < 0.35 then
		local _13 = math.random(1, #spots)
		local near: vector = spots[_13] or rivet_past_end(spots, _13)
		aim = Vector3.new(near.X + math.random(-6, 6), 0.5, near.Z + math.random(-6, 6))
	end
	local from: vector = aim + Vector3.new(math.random(-70, 70), 170, math.random(-70, 70))
	local part = Instance.new("Part")
	part.Name = "Star"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(from)
	part.Color = STAR
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	do
		do
			local _14 = Instance.new("PointLight")
			_14.Color = STAR
			_14.Range = 18
			_14.Brightness = 3
			_14.Parent = part
		end
		do
			local _15 = Instance.new("ParticleEmitter")
			_15.Color = ColorSequence.new(STAR)
			_15.LightEmission = 1
			_15.Rate = 60
			_15.Lifetime = NumberRange.new(0.4, 0.8)
			_15.Speed = NumberRange.new(0)
			_15.Size = NumberSequence.new(size * 0.8, 0)
			_15.Parent = part
		end
	end
	part.Parent = sky
	rivet_add_Star(part, from, vector.normalize(aim - from) * 85, size)
end
@native local function land(at: vector, size: number, sky)
	flash(at, size * 3)
	local n: number = motes_of(size)
	for i = 1, n do
		throw(at + Vector3.new(0, 1, 0), burst(i, n, 16 + math.random() * 12), sky)
	end
	for i = 1, #walkers do
		if vector.magnitude((spots[i] or rivet_past_end(spots, i)) - at) < 9 then
			local lost: number = knock(walkers[i] or rivet_past_end(walkers, i), at)
			local spots: {any} = spots
			for j = 1, lost do
				throw(spots[i] or rivet_past_end(spots, i), burst(j, lost, 22), sky)
			end
		end
	end
end
@native local function step_stars(dt: number, sky)
	do
		local _16, Star_part_, Star_at_, Star_speed_, Star_size_ = Star[5], Star.part, Star.at, Star.speed, Star.size
		for _17 = 1, Star[1] do
			local star = _16[_17]
			if star then
				Star_at_[_17] += Star_speed_[_17] * dt
				if Star_at_[_17].Y > 0.5 then
					Star_part_[_17].Position = Star_at_[_17]
					continue
				end
				local at: vector = Vector3.new(Star_at_[_17].X, 0.5, Star_at_[_17].Z)
				local size: number = Star_size_[_17]
				Star_part_[_17]:Destroy()
				rivet_remove(Star, star)
				land(at, size, sky)
			end
		end
	end
end
@native local function step_motes(dt: number)
	do
		local _18, Mote_at_, Mote_speed_, Mote_age_, Mote_resting_, Mote_dim_, Mote_part_ = Mote[5], Mote.at, Mote.speed, Mote.age, Mote.resting, Mote.dim, Mote.part
		for _19 = 1, Mote[1] do
			local mote = _18[_19]
			if mote then
				Mote_age_[_19] += dt
				if Mote_age_[_19] > 30 then
					local it__ = Mote_part_[_19]
					if it__ ~= nil then
						it__:Destroy()
					end
					rivet_remove(Mote, mote)
					continue
				end
				local best: number = 0
				local near: number = 11
				if Mote_age_[_19] > 0.6 then
					for i = 1, #spots do
						local d: number = vector.magnitude((spots[i] or rivet_past_end(spots, i)) - Mote_at_[_19])
						if d < near then
							near = d
							best = i
						end
					end
				end
				if best > 0 and near < 2.6 then
					gather(walkers[best] or rivet_past_end(walkers, best))
					local it___ = Mote_part[rivet_slot(Mote, mote)]
					if it___ ~= nil then
						it___:Destroy()
					end
					rivet_remove(Mote, mote)
					continue
				end
				local moving: boolean = best > 0 or not Mote_resting_[_19]
				if best > 0 then
					Mote_speed_[_19] = vector.normalize((spots[best] or rivet_past_end(spots, best)) - Mote_at_[_19]) * 38
					Mote_at_[_19] += Mote_speed_[_19] * dt
					Mote_resting_[_19] = false
				else
					drift(mote, dt, _19)
				end
				local part = Mote_part_[_19]
				if part == nil then
					continue
				end
				if moving then
					part.Position = Mote_at_[_19]
				end
				if not Mote_dim_[_19] and Mote_age_[_19] > 22 then
					Mote_dim_[_19] = true
					part.Transparency = 0.6
				end
			end
		end
	end
end
@native local function find_walkers()
	table.clear(walkers)
	table.clear(spots)
	for _, player in Players:GetPlayers() do
		local root
		local it____ = player.Character
		if it____ ~= nil then
			root = it____:FindFirstChild("HumanoidRootPart")
		else
			root = nil
		end
		if root ~= nil and not root:IsA("BasePart") then
			root = nil
		end
		if root == nil then
			continue
		end
		table.insert(walkers, player)
		table.insert(spots, root.Position - Vector3.new(0, 1.5, 0))
		if vector.magnitude(root.Position - WELL_AT) < 8 then
			bank(player)
		end
	end
end
local function run_sky()
	local sky = Instance.new("Folder")
	sky.Name = "Sky"
	sky.Parent = workspace
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at sky.rivet:201", @native function(dt: number)
		clock += dt
		if in_shower(clock) ~= showering then
			showering = in_shower(clock)
			remote_shower_now:FireAllClients(showering)
		end
		find_walkers()
		owed = owed + stars_per_second(clock) * dt
		while owed >= 1 do
			owed -= 1
			drop_star(sky)
		end
		step_stars(dt, sky)
		step_motes(dt)
	end, true)), sky)
end
local function motes_lying()
	return Mote[2]
end
build_meadow()
run_sky()
rivet_saved_start({Gatherer})
return nil
