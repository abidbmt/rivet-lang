--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1036 76 1043 3 1044 12 1046 31 1047 32 1048 33 1049 32 1050 34 1051 32 1052 31 1054 38 1055 39 1056 40 1057 39 1058 41 1059 39 1060 38 1062 81 1063 82 1064 83 1065 84 1066 85 1068 88 1069 89 1070 90 1072 92 1074 93 1075 94 1076 95 1077 96 1078 97 1079 98 1080 99 1081 92 1084 103 1085 104 1086 105 1087 106 1089 107 1090 108 1091 109 1092 112 1093 113 1094 114 1095 115 1096 116 1097 117 1098 120 1099 121 1100 122 1101 123 1102 124 1103 125 1104 126 1106 129 1107 130 1108 131 1112 136 1114 138 1115 139 1118 140 1125 143 1126 144 1129 147 1130 148 1136 149 1138 150 1144 151 1147 155 1148 156 1151 155 1153 159 1177 160 1183 161 1184 163 1187 164 1188 165 1191 168 1193 170 1194 171 1195 172 1198 175 1199 181 1200 183 1201 184 1202 185 1203 186 1204 187 1205 188 1206 189 1207 192 1208 193 1209 194 1210 195 1213 159 1216 199 1217 200 1218 202 1226 203 1229 205 1232 206 1233 207 1234 208 1237 211 1241 212 1242 213 1245 216 1248 218 1249 219 1250 220 1252 222 1256 226 1259 227 1261 229 1262 230 1267 234 1268 235 1275 243 1276 244 1277 245 1278 246 1281 249 1288 250 1291 251 1294 254 1295 255 1297 256 1299 258 1300 259 1303 262 1305 263 1306 264 1307 265 1308 266 1309 267 1310 268 1311 269 1313 272 1314 273 1317 276 1323 281 1324 282 1328 283 1329 284 1334 288 1363 290 1366 291 1367 292 1368 293 1372 297 1390 300 1391 301 1395 302 1400 307 1401 308 1404 310 1405 311 1406 313 1407 314 1408 315 1409 316 1410 317 1411 318 1412 319 1413 320 1414 321 1415 322 1417 325 1430 329 1431 330 1432 331 1438 333 1439 334 1443 338 1444 339 1445 340 1447 342 1451 343 1455 346 1456 347 1459 350 1462 353 1463 354 1468 356 1472 358 1473 359 1474 360 1479 364 1480 365 1482 367 1483 368 1486 371 1487 372 1489 374 1492 377 1496 381 1501 383 1502 384 1503 385 1508 389 1509 390 1510 391 1515 397 1516 398 1517 399 1518 400 1519 401 1520 402 1521 403 1524 0", {"main.rivet", 0}, debug.info(1, "l") - 15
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_build = Instance.new("RemoteEvent")
remote_build.Name = "build"
remote_build.Parent = rivet_remotes
local remote_say = Instance.new("RemoteEvent")
remote_say.Name = "say"
remote_say.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	local out, room = buffer.create(256), 256

	@native local function grow(need: number)
		while room < need do
			room *= 2
		end

		local bigger = buffer.create(room)
		buffer.copy(bigger, 0, out)
		out = bigger
	end

	local function taken(at: number): buffer
		local b = buffer.create(at)
		buffer.copy(b, 0, out, 0, at)
		return b
	end

	-- A count: 7 bits a byte, low first, the high bit on all but the last.
	@native local function uint(b: buffer, at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(b, at, n % 128 + 128)
			n //= 128
			at += 1
		end

		buffer.writeu8(b, at, n)
		return at + 1
	end

	-- The bytes a count takes.
	@native local function uintsize(n: number): number
		local size = 1

		while n >= 128 do
			n //= 128
			size += 1
		end

		return size
	end

	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	@native local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(out, at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(out, at, -n - n - 1)
		end

		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end

	@native local function str(at: number, s: string): number
		local n = #s

		if at + n + 8 > room then
			grow(at + n + 8)
		end

		at = uint(out, at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end

	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	@native local function readuint(b: buffer, at: number, len: number): (number?, number)
		local n, scale = 0, 1

		for i = at, math.min(at + 7, len - 1) do
			local c = buffer.readu8(b, i)

			if c < 128 then
				return n + c * scale, i + 1
			end

			n += (c - 128) * scale
			scale *= 128
		end

		return nil, at
	end

	@native local function readint(b: buffer, at: number, len: number): (number?, number)
		if at < len then
			local c = buffer.readu8(b, at)

			if c < 128 then
				return if c % 2 == 0 then c // 2 else -(c + 1) // 2, at + 1
			end
		end

		local z, after = readuint(b, at, len)

		if z ~= nil then
			return if z % 2 == 0 then z // 2 else -(z + 1) // 2, after
		end

		if at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
			local n = buffer.readf64(b, at + 8)

			if n // 1 == n and n * 0 == 0 then
				return n, at + 16
			end
		end

		return nil, at
	end

	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.build(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 13 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 1 then
			return false
		end

		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))

		if (a2.X + a2.Y + a2.Z) * 0 ~= 0 then
			return false
		end

		return true, a1, a2
	end
end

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

local Progress = rivet_saved("Progress", function()
	return {coins = 40, best_wave = 0}
end, {
	{"coins", "int", nil},
	{"best_wave", "int", nil},
}, false)

local PATH: {any} = {Vector3.new(-48, 1, -40), Vector3.new(-48, 1, 24), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24), Vector3.new(48, 1, -24), Vector3.new(48, 1, 40)}
local WAVES: {any} = {5, 8, 12, 18, 25}

local function price(kind: number)
	if kind == 0 then
		return 20
	else
		return 5
	end
end

local function name(kind: number)
	if kind == 0 then
		return "turret"
	else
		return "wall"
	end
end

local enemies = {part = {}, position = {}, next = {}, health = {}, goal = {}, goal_1 = {}, goal_2 = {}}
local buildings: {any} = {}
local grid: {any} = {}
local base_health: number = 10
local round: {any} = {"Lobby", os.clock() + 15}

for i = 1, #PATH - 1 do
	local a: vector = (PATH[i] or rivet_past_end(PATH, i)) - Vector3.new(0, 0.9, 0)
	local b: vector = (PATH[i + 1] or rivet_past_end(PATH, i + 1)) - Vector3.new(0, 0.9, 0)

	do
		local _1 = Instance.new("Part")
		_1.Name = "Path"
		_1.Size = Vector3.new(6, 0.2, vector.magnitude(b - a) + 6)
		_1.CFrame = CFrame.lookAt((a + b) / 2, b)
		_1.Color = Color3.fromRGB(200, 170, 110)
		_1.Material = Enum.Material.Sand
		_1.Anchored = true
		_1.Parent = workspace
	end
end

local base = Instance.new("Part")
base.Name = "Base"
base.Size = Vector3.new(10, 6, 10)
local _2 = #PATH
base.CFrame = CFrame.new((PATH[_2] or rivet_past_end(PATH, _2)) + Vector3.new(0, 2, 0))
base.Color = Color3.fromRGB(240, 220, 120)
base.Anchored = true
base.Parent = workspace
local sign = Instance.new("BillboardGui")
sign.Size = UDim2.new(0, 360, 0, 60)
sign.StudsOffset = Vector3.new(0, 7, 0)
sign.AlwaysOnTop = true
sign.Adornee = base
sign.Parent = base
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 1, 0)
status.BackgroundTransparency = 1
status.TextScaled = true
status.TextColor3 = Color3.fromRGB(255, 255, 255)
status.TextStrokeTransparency = 0
status.Parent = sign

local function show(text: string)
	if status.Text ~= text then
		status.Text = text
	end
end

local counters: {any} = {}

Progress.loaded:Connect(rivet_thread("`on` at main.rivet:138", function(player, progress: {any})
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local _3 = Instance.new("IntValue")
	_3.Name = "Coins"
	_3.Value = progress.coins
	_3.Parent = stats
	counters[player] = _3
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:143", function(player)
	counters[player] = nil
end, true))

@native local function pay(player, coins: number)
	local progress: {any} = Progress.saves[player]

	if progress == nil then
		return
	end

	local progress_coins: number = progress.coins + coins
	progress.coins = progress_coins
	local counter = counters[player]

	if counter == nil then
		return
	end

	counter.Value = progress_coins
end

@native local function key_of(at: vector)
	local _4 = math.floor(at.X / 4 + 0.5) * 1000 + math.floor(at.Z / 4 + 0.5)
	if _4 * 0 ~= 0 then rivet_whole("math.floor") end
	return _4
end

local function build(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 13 then
		return
	end

	local rivet_at = 0
	local kind = buffer.readu8(rivet_b, rivet_at)

	if kind > 1 then
		return
	end

	local at = vector.create(buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9))

	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local progress: {any} = Progress.saves[player]

	if progress == nil then
		return
	end

	local cost: number = price(kind)
	local progress_coins_: number = progress.coins

	if progress_coins_ < cost then
		remote_say:FireClient(player, `A {name(kind)} costs {cost} coins, and you have {progress_coins_}`)
		return
	end

	local key: number = key_of(at)

	if grid[key] ~= nil or vector.magnitude(at) > 120 then
		remote_say:FireClient(player, "You can't build there")
		return
	end

	local spot: vector = Vector3.new(math.floor(at.X / 4 + 0.5) * 4, 0, math.floor(at.Z / 4 + 0.5) * 4)
	local height: number = if kind == 0 then 5 else 3
	local part = Instance.new("Part")
	part.Name = name(kind)
	part.Size = Vector3.new(4, height, 4)
	part.CFrame = CFrame.new(spot + Vector3.new(0, height / 2, 0))
	part.Color = if kind == 0 then Color3.fromRGB(60, 120, 230) else Color3.fromRGB(130, 130, 130)
	part.Anchored = true
	part.Parent = workspace
	local building: {any} = {kind = kind, owner = player, key = key, center = spot, part = part, health = 40, next_shot = 0}
	table.insert(buildings, building)
	grid[key] = building
	pay(player, -cost)
end

remote_build.OnServerEvent:Connect(rivet_thread("remote `build`", build, true, nil, 1))
rivet_said[1] = {"build", rivet_unpack.build, {"Turret", "Wall"}, "v"}

@native local function step(now: number, dt: number)
	local reach: number = 6 * dt
	local PATH: {any} = PATH
	local PATH_len: number = #PATH
	local grid: {any} = grid

	do
		local enemies_position: {vector}, enemies_next: {number}, enemies_health: {number}, enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.position, enemies.next, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2

		for enemy = 1, #enemies.part do
			local _5 = enemies_goal[enemy]

			if _5 == "Walking" then
				local enemy_next: number = enemies_next[enemy]

				if enemy_next > PATH_len then
					base_health -= 1
					enemies_health[enemy] = 0
					continue
				end

				local enemy_position: vector = enemies_position[enemy]
				local building: {any}? = grid[key_of(enemy_position)]

				if building ~= nil then
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Hitting", building, now + 1
					continue
				end

				local PATH_item: vector = PATH[enemy_next] or rivet_past_end(PATH, enemy_next)
				local offset: vector = PATH_item - enemy_position

				if vector.magnitude(offset) <= reach then
					enemies_position[enemy] = PATH_item
					enemies_next[enemy] = enemy_next + 1
				else
					enemies_position[enemy] = enemy_position + vector.normalize(offset) * reach
				end
			elseif _5 == "Hitting" then
				local building, next_swing = enemies_goal_1[enemy], enemies_goal_2[enemy]
				local building_health: number = building.health

				if building_health <= 0 then
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Walking", false, false
				elseif now >= next_swing then
					building.health = building_health - 10
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Hitting", building, now + 1
				end
			else
				local ends = enemies_goal_1[enemy]

				if now >= ends then
					enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Walking", false, false
				end
			end
		end
	end
end

@native local function fire(now: number)
	for _, turret: {any} in buildings do
		if turret.kind ~= 0 or now < turret.next_shot then
			continue
		end

		local turret_center: vector = turret.center
		local turret_owner = turret.owner

		do
			local enemies_position: {vector}, enemies_health: {number}, enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.position, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2

			for enemy = 1, #enemies.part do
				local enemy_health: number = enemies_health[enemy]

				if enemy_health <= 0 or vector.magnitude(enemies_position[enemy] - turret_center) > 20 then
					continue
				end

				turret.next_shot = now + 0.6
				local enemy_health_: number = enemy_health - 5
				enemies_health[enemy] = enemy_health_
				enemies_goal[enemy], enemies_goal_1[enemy], enemies_goal_2[enemy] = "Stunned", now + 0.3, false

				if enemy_health_ <= 0 then
					pay(turret_owner, 2)
				end

				local enemy_position_: vector = enemies_position[enemy]
				local shot = Instance.new("Part")
				shot.Size = Vector3.new(0.3, 0.3, vector.magnitude(enemy_position_ - turret_center))
				shot.CFrame = CFrame.lookAt((enemy_position_ + turret_center) / 2, enemy_position_)
				shot.Color = Color3.fromRGB(255, 240, 120)
				shot.Material = Enum.Material.Neon
				shot.Anchored = true
				shot.CanCollide = false
				shot.Parent = workspace

				task.delay(0.1, rivet_thread("`after` at main.rivet:272", function()
					shot:Destroy()
				end, true))

				break
			end
		end
	end
end

@native local function clear()
	do
		local enemies_part: {any}, enemies_health: {number} = enemies.part, enemies.health

		for enemy = 1, #enemies_part do
			if enemies_health[enemy] <= 0 then
				enemies_part[enemy]:Destroy()
			end
		end
	end

	do
		local enemies_part: {any}, enemies_position: {vector}, enemies_next: {number}, enemies_health: {number}, enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.part, enemies.position, enemies.next, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2
		local _6 = 0
		local _7 = #enemies_part

		for enemy = 1, _7 do
			if enemies_health[enemy] > 0 then
				_6 += 1
				enemies_part[_6] = enemies_part[enemy]
				enemies_position[_6] = enemies_position[enemy]
				enemies_next[_6] = enemies_next[enemy]
				enemies_health[_6] = enemies_health[enemy]
				enemies_goal[_6] = enemies_goal[enemy]
				enemies_goal_1[_6] = enemies_goal_1[enemy]
				enemies_goal_2[_6] = enemies_goal_2[enemy]
			end
		end

		for _8 = _7, _6 + 1, -1 do
			enemies_part[_8] = nil
			enemies_position[_8] = nil
			enemies_next[_8] = nil
			enemies_health[_8] = nil
			enemies_goal[_8] = nil
			enemies_goal_1[_8] = nil
			enemies_goal_2[_8] = nil
		end
	end

	local grid: {any} = grid

	for _, building: {any} in buildings do
		if building.health <= 0 then
			building.part:Destroy()
			grid[building.key] = nil
		end
	end

	do
		local _9 = 0

		for _10 = 1, #buildings do
			local building = buildings[_10]

			if building.health > 0 then
				_9 += 1
				buildings[_9] = building
			end
		end

		for _10 = #buildings, _9 + 1, -1 do
			buildings[_10] = nil
		end
	end
end

@native local function draw()
	do
		local enemies_part: {any}, enemies_position: {vector} = enemies.part, enemies.position

		for enemy = 1, #enemies_part do
			enemies_part[enemy].CFrame = CFrame.new(enemies_position[enemy])
		end
	end
end

@native local function spawn_wave(wave: number)
	local PATH_item_: vector = PATH[1] or rivet_past_end(PATH, 1)
	local back: vector = vector.normalize(PATH_item_ - (PATH[2] or rivet_past_end(PATH, 2)))

	for i = 1, WAVES[wave] or rivet_past_end(WAVES, wave) do
		local position: vector = PATH_item_ + back * (i * 4)
		local part = Instance.new("Part")
		part.Name = "Enemy"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(2, 2, 2)
		part.Color = Color3.fromRGB(220, 50, 50)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false
		part.CFrame = CFrame.new(position)
		part.Parent = workspace

		do
			local _11 = #enemies.part + 1
			enemies.part[_11] = part
			enemies.position[_11] = position
			enemies.next[_11] = 1
			enemies.health[_11] = 20
			enemies.goal[_11] = "Walking"
			enemies.goal_1[_11] = false
			enemies.goal_2[_11] = false
		end
	end
end

@native local function end_round(now: number, waves_held: number)
	for _, player in Players:GetPlayers() do
		local progress: {any} = Progress.saves[player]

		if progress == nil then
			continue
		end

		if waves_held > progress.best_wave then
			progress.best_wave = waves_held
		end
	end

	local won: boolean = waves_held == #WAVES
	remote_say:FireAllClients(if won then "The base held!" else `The base fell after {waves_held} waves`)
	show(if won then "The base held!" else "The base fell")

	do
		local enemies_health: {number} = enemies.health

		for enemy = 1, #enemies.part do
			enemies_health[enemy] = 0
		end
	end

	for _, building: {any} in buildings do
		building.health = 0
	end

	round = {"Over", now + 10}
end

@native local function step_round(now: number)
	local _12 = round
	local _13 = _12[1]

	if _13 == "Lobby" then
		local starts = _12[2]
		local _14 = math.ceil(starts - now)
		if _14 * 0 ~= 0 then rivet_whole("math.ceil") end
		show(`Wave 1 in {_14}`)

		if now >= starts then
			round = {"Fighting", 1}
			spawn_wave(1)
		end
	elseif _13 == "Fighting" then
		local wave = _12[2]

		if base_health <= 0 then
			end_round(now, wave - 1)
		elseif #enemies.part == 0 then
			for _, player in Players:GetPlayers() do
				pay(player, 10)
			end

			if wave == #WAVES then
				end_round(now, wave)
			else
				round = {"Resting", wave, now + 6}
			end
		else
			show(`Wave {wave} of {#WAVES}, base {base_health}`)
		end
	elseif _13 == "Resting" then
		local wave, ends = _12[2], _12[3]
		local _15 = wave + 1
		local _16 = math.ceil(ends - now)
		if _16 * 0 ~= 0 then rivet_whole("math.ceil") end
		show(`Wave {_15} in {_16}`)

		if now >= ends then
			round = {"Fighting", wave + 1}
			spawn_wave(wave + 1)
		end
	else
		local again = _12[2]

		if now >= again then
			base_health = 10
			round = {"Lobby", now + 15}
		end
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:397", @native function(dt: number)
	local now: number = os.clock()
	step(now, dt)
	fire(now)
	clear()
	draw()
	step_round(now)
end, true))

rivet_saved_start({Progress})
return nil
