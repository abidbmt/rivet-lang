--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1070 61 1081 0 1083 12 1084 13 1085 14 1086 13 1087 15 1088 13 1089 16 1090 13 1091 12 1093 21 1094 22 1095 23 1096 22 1097 24 1098 22 1099 25 1100 22 1101 21 1103 29 1104 30 1105 31 1106 30 1107 32 1108 30 1109 33 1110 30 1111 29 1113 37 1114 38 1115 39 1116 38 1117 40 1118 38 1119 41 1120 38 1121 37 1123 45 1124 46 1125 47 1126 46 1127 48 1128 46 1129 49 1130 46 1131 45 1133 71 1135 72 1136 73 1137 74 1138 75 1139 76 1140 77 1141 78 1142 71 1144 81 1146 82 1147 83 1148 84 1149 85 1150 81 1152 88 1153 89 1154 90 1155 89 1157 100 1158 101 1160 103 1161 104 1162 103 1164 109 1165 110 1171 111 1172 112 1173 113 1174 114 1175 115 1178 118 1179 119 1180 120 1181 121 1182 122 1183 123 1184 124 1185 125 1186 128 1187 129 1190 133 1191 134 1193 135 1194 136 1195 137 1198 141 1199 143 1205 144 1211 145 1212 147 1215 148 1216 149 1219 152 1225 154 1228 155 1230 157 1231 158 1232 159 1235 162 1236 163 1237 164 1241 168 1242 169 1245 171 1246 172 1247 173 1250 176 1251 177 1252 178 1253 179 1254 180 1257 142 1270 183 1271 184 1274 186 1275 187 1276 188 1279 191 1297 192 1304 193 1305 194 1306 195 1307 196 1309 199 1310 200 1314 203 1320 204 1330 205 1331 206 1334 209 1335 210 1341 211 1342 212 1345 209 1356 215 1357 217 1363 218 1365 220 1368 221 1369 222 1372 225 1373 226 1376 227 1379 216 1388 230 1389 232 1395 233 1401 234 1403 235 1406 231 1415 239 1416 240 1417 241 1419 243 1420 244 1426 245 1432 247 1433 248 1439 275 1440 276 1441 277 1442 278 1445 281 1447 282 1464 283 1465 285 1466 286 1467 287 1468 288 1469 289 1470 290 1471 291 1472 292 1473 295 1474 296 1476 298 1477 299 1480 302 1484 303 1491 305 1494 306 1497 309 1500 312 1501 313 1507 314 1508 315 1509 316 1512 0", {"main.rivet", 0}, debug.info(1, "l") - 14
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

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

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tap = Instance.new("RemoteEvent")
remote_tap.Name = "tap"
remote_tap.Parent = rivet_remotes
local remote_pick = Instance.new("RemoteEvent")
remote_pick.Name = "pick"
remote_pick.Parent = rivet_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_paint = Instance.new("RemoteEvent")
remote_paint.Name = "paint"
remote_paint.Parent = rivet_remotes
local remote_say = Instance.new("RemoteEvent")
remote_say.Name = "say"
remote_say.Parent = rivet_remotes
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

local remote_tap_limit = rivet_limit(8)
local remote_buy_limit = rivet_limit(4)
local remote_paint_limit = rivet_limit(2)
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

	local names_Seed = {"Carrot", "Pumpkin", "Sunflower"}

	function rivet_unpack.pick(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = names_Seed[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		return true, a1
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

local rivet_shape_Plant = {}

rivet_shape_Plant.fields = {
	{"seed", {cases = {Carrot = true, Pumpkin = true, Sunflower = true}}, nil},
	{"spot", "Vector3", nil},
	{"planted", "int", nil},
}

local Garden = rivet_saved("Garden", function()
	return {coins = 10, seeds = {["Carrot"] = 5}, chosen = "Carrot", plants = {}, harvested = 0, color = Color3.fromRGB(110, 75, 45)}
end, {
	{"coins", "int", nil},
	{"seeds", {key = {cases = {Carrot = true, Pumpkin = true, Sunflower = true}}, map = "int"}, nil},
	{"chosen", {cases = {Carrot = true, Pumpkin = true, Sunflower = true}}, nil},
	{"plants", {list = rivet_shape_Plant}, nil},
	{"harvested", "int", nil},
	{"color", "Color3", nil},
}, false)

local harvest

local function seed_name(seed: string)
	if seed == "Carrot" then
		return "Carrot"
	elseif seed == "Pumpkin" then
		return "Pumpkin"
	else
		return "Sunflower"
	end
end

local function grow_time(seed: string)
	if seed == "Carrot" then
		return 20
	elseif seed == "Pumpkin" then
		return 60
	else
		return 180
	end
end

local function price(seed: string)
	if seed == "Carrot" then
		return 2
	elseif seed == "Pumpkin" then
		return 8
	else
		return 20
	end
end

local function worth(seed: string)
	if seed == "Carrot" then
		return 5
	elseif seed == "Pumpkin" then
		return 25
	else
		return 70
	end
end

local function ripe_color(seed: string)
	if seed == "Carrot" then
		return Color3.fromRGB(240, 130, 30)
	elseif seed == "Pumpkin" then
		return Color3.fromRGB(230, 100, 20)
	else
		return Color3.fromRGB(250, 210, 40)
	end
end

do
	local _1 = Instance.new("Part")
	_1.Name = "Meadow"
	_1.Size = Vector3.new(260, 2, 260)
	_1.CFrame = CFrame.new(Vector3.new(0, -1, 0))
	_1.Color = Color3.fromRGB(100, 160, 80)
	_1.Material = Enum.Material.Grass
	_1.Anchored = true
	_1.Parent = workspace
end

do
	local _2 = Instance.new("SpawnLocation")
	_2.Size = Vector3.new(10, 1, 10)
	_2.CFrame = CFrame.new(Vector3.new(0, 0.5, 0))
	_2.Anchored = true
	_2.Parent = workspace
end

local function slot_center(slot: number)
	local angle: number = (slot - 1) * math.pi * 2 / 6
	return Vector3.new(math.cos(angle) * 70, 0, math.sin(angle) * 70)
end

local plots: {any} = {}
local free: {any} = {1, 2, 3, 4, 5, 6}

local function ripeness(plant: {any})
	return math.clamp((os.time() - plant.planted) / grow_time(plant.seed), 0, 1)
end

local function draw(plot: {any}, plant: {any})
	local part = plot.shown[plant]

	if part == nil then
		return
	end

	local r: number = ripeness(plant)
	local size: number = 0.6 + r * 2.4
	part.Size = Vector3.new(size, size, size)
	part.Position = plot.center + plant.spot + Vector3.new(0, size / 2 + 0.5, 0)
	part.Color = if r >= 1 then ripe_color(plant.seed) else Color3.fromRGB(80, 170, 60)
end

local function show_plant(plot: {any}, plant: {any})
	local part = Instance.new("Part")
	part.Name = seed_name(plant.seed)
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = plot.ground
	plot.shown[plant] = part
	draw(plot, plant)
end

local function tell(player, garden: {any})
	local garden_seeds: {any} = garden.seeds
	local carrots: number = garden_seeds["Carrot"] or 0
	local pumpkins: number = garden_seeds["Pumpkin"] or 0
	local sunflowers: number = garden_seeds["Sunflower"] or 0
	remote_say:FireClient(player, `{garden.coins} coins. Seeds: {carrots} carrot, {pumpkins} pumpkin, {sunflowers} sunflower. Planting: {seed_name(garden.chosen)}`)
end

@native local function tap(player, at: vector)
	local garden: {any} = Garden.saves[player]

	if garden == nil then
		return
	end

	local plot: {any} = plots[player]

	if plot == nil then
		return
	end

	local offset: vector = at - plot.center
	local offset_X: number = offset.X

	if math.abs(offset_X) > 17 or math.abs(offset.Z) > 17 or math.abs(offset.Y) > 6 then
		remote_say:FireClient(player, "Click on your own plot")
		return
	end

	local _3 = math.round(offset_X)
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	local _4 = _3
	local _5 = math.round(offset.Z)
	if _5 * 0 ~= 0 then rivet_whole("math.round") end
	local spot: vector = Vector3.new(_4, 0, _5)
	local garden_plants: {any} = garden.plants

	for _, plant: {any} in garden_plants do
		local gap: number = vector.magnitude(plant.spot - spot)

		if gap < 2.5 then
			harvest(player, garden, plot, plant)
			return
		end

		if gap < 3 then
			remote_say:FireClient(player, "Too close to another plant")
			return
		end
	end

	local seed: string = garden.chosen
	local garden_seeds_: {any} = garden.seeds
	local have: number = garden_seeds_[seed] or 0

	if have == 0 then
		remote_say:FireClient(player, `No {seed_name(seed)} seeds: press B to buy one for {price(seed)} coins`)
		return
	end

	garden_seeds_[seed] = have - 1
	local plant: {any} = {seed = seed, spot = spot, planted = os.time()}
	table.insert(garden_plants, plant)
	show_plant(plot, plant)
	tell(player, garden)
end

remote_tap.OnServerEvent:Connect(rivet_thread("remote `tap`", function(player, at)
	if not remote_tap_limit(player) then
		return
	end

	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end

	rivet_heard(player, "tap", "v", at)
	tap(player, at)
end, true))

@native function harvest(player, garden: {any}, plot: {any}, plant: {any})
	local plant_seed: string = plant.seed
	local left: number = grow_time(plant_seed) - (os.time() - plant.planted)

	if left > 0 then
		remote_say:FireClient(player, `This {seed_name(plant_seed)} is ripe in {left} s`)
		return
	end

	do
		local _6 = garden.plants
		local _7 = 0

		for _8 = 1, #_6 do
			local p = _6[_8]

			if p ~= plant then
				_7 += 1
				_6[_7] = p
			end
		end

		for _8 = #_6, _7 + 1, -1 do
			_6[_8] = nil
		end
	end

	local plot_shown: {any} = plot.shown
	local part = plot_shown[plant]

	if part == nil then
		return
	end

	part:Destroy()
	plot_shown[plant] = nil
	garden.coins += worth(plant_seed)
	garden.harvested += 1

	if math.random(1, 3) == 1 then
		local garden_seeds__: {any} = garden.seeds
		garden_seeds__[plant_seed] = (garden_seeds__[plant_seed] or 0) + 1
	end

	local stats = player:FindFirstChild("leaderstats")

	if stats == nil then
		return
	end

	local counter = stats:FindFirstChild("Harvested")

	if counter ~= nil and not counter:IsA("IntValue") then
		counter = nil
	end

	if counter == nil then
		return
	end

	counter.Value = garden.harvested
	tell(player, garden)
end

local function pick(player, seed: string)
	local garden: {any} = Garden.saves[player]

	if garden == nil then
		return
	end

	garden.chosen = seed
	tell(player, garden)
end

remote_pick.OnServerEvent:Connect(rivet_thread("remote `pick`", function(player, ...)
	local rivet_ok, seed = rivet_unpack.pick(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "pick", "e", seed)
	pick(player, seed)
end, true))

local function buy(player)
	local garden: {any} = Garden.saves[player]

	if garden == nil then
		return
	end

	local garden_chosen: string = garden.chosen
	local cost: number = price(garden_chosen)
	local garden_coins: number = garden.coins

	if garden_coins < cost then
		remote_say:FireClient(player, `A {seed_name(garden_chosen)} seed costs {cost} coins, and you have {garden_coins}`)
		return
	end

	garden.coins -= cost
	local garden_seeds___: {any} = garden.seeds
	local garden_chosen_: string = garden.chosen
	garden_seeds___[garden_chosen_] = (garden_seeds___[garden_chosen_] or 0) + 1
	tell(player, garden)
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player)
	if not remote_buy_limit(player) then
		return
	end

	rivet_heard(player, "buy", "")
	buy(player)
end, true))

local function paint(player)
	local garden: {any} = Garden.saves[player]

	if garden == nil then
		return
	end

	local plot: {any} = plots[player]

	if plot == nil then
		return
	end

	local garden_color: Color3 = Color3.fromHSV(math.random(), 0.45, 0.6)
	garden.color = garden_color
	plot.ground.Color = garden_color
end

remote_paint.OnServerEvent:Connect(rivet_thread("remote `paint`", function(player)
	if not remote_paint_limit(player) then
		return
	end

	rivet_heard(player, "paint", "")
	paint(player)
end, true))

task.spawn(rivet_thread("`spawn` at main.rivet:239", @native function()
	while true do
		task.wait(1)

		for _, player in Players:GetPlayers() do
			local garden: {any} = Garden.saves[player]

			if garden == nil then
				continue
			end

			local plot: {any} = plots[player]

			if plot == nil then
				continue
			end

			for _, plant: {any} in garden.plants do
				draw(plot, plant)
			end
		end
	end
end))

Garden.loaded:Connect(rivet_thread("`on` at main.rivet:275", @native function(player, garden: {any})
	if #free == 0 then
		remote_say:FireClient(player, "Every plot is taken: your garden waits for you")
		return
	end

	local slot: number = free[1] or rivet_past_end(free, 1)

	do
		local _9 = 0

		for _10 = 1, #free do
			local s = free[_10]

			if s ~= slot then
				_9 += 1
				free[_9] = s
			end
		end

		for _10 = #free, _9 + 1, -1 do
			free[_10] = nil
		end
	end

	local center: vector = slot_center(slot)
	local ground = Instance.new("Part")
	ground.Name = `{player.Name}'s garden`
	ground.Size = Vector3.new(36, 1, 36)
	ground.CFrame = CFrame.new(center)
	ground.Color = garden.color
	ground.Material = Enum.Material.Ground
	ground.Anchored = true
	ground.Parent = workspace
	local plot: {any} = {slot = slot, center = center, ground = ground, shown = {}}
	plots[player] = plot

	for _, plant: {any} in garden.plants do
		show_plant(plot, plant)
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player

	do
		local _11 = Instance.new("IntValue")
		_11.Name = "Harvested"
		_11.Value = garden.harvested
		_11.Parent = stats
	end

	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character ~= nil then
		character:PivotTo(CFrame.new(center + Vector3.new(0, 4, 21)))
	end

	tell(player, garden)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:312", function(player)
	local plot: {any} = plots[player]

	if plot == nil then
		return
	end

	plot.ground:Destroy()
	plots[player] = nil
	table.insert(free, plot.slot)
end, true))

rivet_saved_start({Garden})
return nil
