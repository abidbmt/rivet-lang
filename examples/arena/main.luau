--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local StarterPack = game:GetService("StarterPack")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1107 179 1115 0 1118 162 1128 25 1129 26 1130 27 1131 28 1137 30 1141 39 1142 40 1144 42 1148 43 1155 44 1158 45 1162 49 1164 42 1168 52 1169 42 1171 57 1172 58 1174 60 1175 61 1181 63 1182 64 1186 68 1191 69 1192 68 1194 72 1195 73 1201 74 1202 73 1204 82 1206 103 1207 109 1208 110 1209 109 1210 111 1211 109 1212 112 1213 109 1214 103 1216 117 1217 118 1218 119 1219 118 1220 120 1221 118 1222 121 1223 118 1224 122 1225 118 1226 117 1228 127 1230 128 1231 129 1232 130 1233 131 1234 132 1235 133 1236 134 1237 135 1238 127 1240 138 1241 139 1243 141 1245 142 1246 143 1247 144 1248 146 1249 147 1250 148 1251 149 1252 141 1255 153 1257 154 1258 155 1259 156 1260 157 1261 153 1263 161 1264 162 1269 163 1271 164 1272 165 1273 166 1274 167 1275 168 1276 169 1277 163 1281 162 1284 174 1285 175 1286 176 1288 179 1298 180 1311 202 1313 204 1314 205 1320 206 1321 207 1323 209 1324 210 1327 213 1328 210 1330 216 1331 217 1333 219 1334 220 1337 221 1341 225 1342 226 1345 227 1349 236 1350 227 1352 239 1353 240 1356 241 1359 244 1361 246 1362 247 1365 250 1371 251 1377 252 1379 253 1382 256 1383 257 1384 258 1385 259 1386 260 1387 261 1388 262 1389 263 1390 264 1391 265 1392 266 1393 267 1395 270 1396 271 1400 276 1401 277 1403 279 1404 280 1405 281 1406 282 1407 283 1408 284 1409 285 1410 288 1411 289 1412 290 1413 291 1414 292 1415 293 1417 296 1424 297 1429 298 1430 299 1431 300 1434 303 1435 304 1438 307 1439 308 1440 309 1441 310 1444 313 1446 314 1448 316 1449 317 1452 320 1458 321 1459 322 1460 324 1463 325 1464 326 1466 328 1467 329 1472 335 1473 336 1474 337 1475 338 1478 341 1479 342 1480 343 1482 345 1483 346 1487 350 1505 362 1507 364 1508 365 1510 367 1511 368 1512 369 1515 372 1517 374 1518 375 1522 379 1525 382 1526 383 1527 384 1529 386 1530 387 1533 390 1535 392 1536 393 1537 394 1538 395 1539 396 1540 397 1541 398 1542 399 1543 400 1544 401 1545 402 1546 405 1549 414 1550 415 1552 416 1555 419 1583 421 1589 422 1595 423 1596 425 1599 426 1602 429 1605 431 1606 432 1608 433 1610 434 1614 420 1617 438 1618 439 1620 441 1621 442 1623 443 1625 445 1626 446 1629 447 1632 450 1633 451 1634 452 1635 453 1636 454 1640 458 1641 459 1645 463 1663 466 1664 467 1665 468 1666 469 1667 470 1670 0", {"rivet/note.rivet", 0, "rivet/hits.rivet", 14, "main.rivet", 75}, debug.info(1, "l") - 11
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

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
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

local rivet_scope: { any }? = nil

type RivetSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function rivet_show_each(set: RivetSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: string?, ...: RivetSet)
	local ran = {}

	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] and not ran[show] then
				ran[show] = true
				show(item, field)
			end
		end
	end
end

-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end

local function rivet_leave(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1

			if set.dead * 2 > #set.list then
				local list = {}

				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end

				set.list = list
				set.dead = 0
			end

			set.one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						set.one = f
					end
				end
			end
		end
	end
end

local function rivet_follow(instance: Instance, show: () -> (), ...: RivetSet)
	show()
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
	rivet_set(), -- Fighter.kills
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

local remote_cast_limit = rivet_limit(6)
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

	function rivet_unpack.cast(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 13 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 2 then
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

-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local rivet_mirrors = nil

local function rivet_mirror_remote(name: string): RemoteEvent
	if rivet_mirrors == nil then
		rivet_mirrors = Instance.new("Folder")
		rivet_mirrors.Name = "RivetSaved"
		rivet_mirrors.Parent = game:GetService("ReplicatedStorage")
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = rivet_mirrors
	return remote
end

local function rivet_mirror_kind(kind: any, name: string, fields: { any })
	kind.fields = fields
	kind.saves = kind.of
	kind.changed = {}
	kind.sent = setmetatable({}, { __mode = "k" })
	kind.changed_all = false
	kind.remote = rivet_mirror_remote(name)

	kind.added:Connect(function(_, record)
		rivet_dirty(kind, record)
	end)
end

local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string })
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Fighter = rivet_per_player(function()
	return {kills = 0, ready = {}}
end, { "kills", "ready" })

rivet_mirror_kind(Fighter, "Fighter", {
	{"ready", {key = {cases = {"Sword", "Fireball", "Heal"}}, map = "number"}, nil},
})

rivet_per_player_start()
local player_of, distance

@native local function rivet_show_Ability(value: number)
	if value == 0 then
		return "Sword"
	elseif value == 1 then
		return "Fireball"
	else
		return "Heal"
	end
end

local function ray(from: vector, to: vector, except: {any})
	local params: RaycastParams = RaycastParams.new()
	params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, params)

	if found == nil then
		return nil
	end

	local found_Instance = found.Instance
	return {part = found_Instance, at = found.Position, normal = found.Normal, player = player_of(found_Instance)}
end

@native function player_of(part)
	local at = part.Parent

	while true do
		local here = at

		if here ~= nil then
			local body = here

			if not body:IsA("Model") then
				body = nil
			end

			if body ~= nil then
				local player = Players:GetPlayerFromCharacter(body)

				if player ~= nil then
					return player
				end
			end

			at = here.Parent
		else
			break
		end
	end

	return nil
end

@native local function players_near(at: vector, reach: number, except: {any})
	local near: {any} = {}

	for _, player in Players:GetPlayers() do
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body == nil then
			continue
		end

		if rivet_child_sure(body, "Humanoid").Health > 0 and vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at) <= reach and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
		end
	end

	local function _1(a, b)
		return distance(a, at) < distance(b, at)
	end

	rivet_sort(near, _1)
	return near
end

function distance(player, at: vector)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return math.huge
	end

	return vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at)
end

local DUMMY_SPOTS: {any} = {Vector3.new(24, 1, 0), Vector3.new(-24, 1, 0), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24)}

local function Ability_cooldown(self: number)
	if self == 0 then
		return 0.5
	elseif self == 1 then
		return 1.5
	else
		return 8
	end
end

local function ability_named(name: string)
	if name == "Sword" then
		return 0
	elseif name == "Fireball" then
		return 1
	elseif name == "Heal" then
		return 2
	else
		return nil
	end
end

do
	local _2 = Instance.new("Part")
	_2.Name = "Arena"
	_2.Shape = Enum.PartType.Cylinder
	_2.Size = Vector3.new(1, 120, 120)
	_2.CFrame = CFrame.new(Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	_2.Color = Color3.fromRGB(90, 90, 110)
	_2.Material = Enum.Material.Slate
	_2.Anchored = true
	_2.Parent = workspace
end

for i = 1, 24 do
	local angle: number = i * math.pi / 12

	do
		local _3 = Instance.new("Part")
		_3.Name = "Wall"
		_3.Size = Vector3.new(2, 6, 60 * math.pi / 12 + 1)
		_3.CFrame = CFrame.new(Vector3.new(math.cos(angle) * 60, 4, math.sin(angle) * 60)) * CFrame.Angles(0, -angle, 0)
		_3.Color = Color3.fromRGB(60, 60, 75)
		_3.Material = Enum.Material.Brick
		_3.Anchored = true
		_3.Parent = workspace
	end
end

do
	local _4 = Instance.new("SpawnLocation")
	_4.Size = Vector3.new(8, 1, 8)
	_4.Position = Vector3.new(0, 1.5, 0)
	_4.Anchored = true
	_4.Parent = workspace
end

local function give(ability: number, handle: Color3)
	local tool_ = Instance.new("Tool")
	tool_.Name = rivet_show_Ability(ability)
	tool_.CanBeDropped = false

	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Handle"
			_5.Size = Vector3.new(0.6, 0.6, 2)
			_5.Color = handle
			_5.Material = Enum.Material.Neon
			_5.CanCollide = false
			_5.Massless = true
			_5.Parent = tool_
		end
	end

	tool_.Parent = StarterPack
end

give(0, Color3.fromRGB(220, 220, 240))
give(1, Color3.fromRGB(255, 120, 30))
give(2, Color3.fromRGB(80, 230, 120))

Fighter.added:Connect(rivet_thread("`on` at main.rivet:104", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _6 = Instance.new("Folder")
		_6.Name = "leaderstats"
		_6.Parent = rivet_player
		rivet_board = _6
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Kills"

		local function _8()
			_7.Value = rivet_it.kills
		end

		rivet_follow(_7, _8, rivet_shows[2])
		_7.Parent = rivet_board
	end
end, true))

local dummies: {any} = {}

@native local function body_of(player)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return nil
	end

	local humanoid = rivet_child_sure(character, "Humanoid")
	local root = rivet_child_sure(character, "HumanoidRootPart")

	if humanoid.Health <= 0 then
		return nil
	end

	return {name = player.Name, humanoid = humanoid, root = root, player = player}
end

@native local function bodies()
	local found: {any} = {}

	for _, player in Players:GetPlayers() do
		local body: {any}? = body_of(player)

		if body ~= nil then
			table.insert(found, body)
		end
	end

	for _, dummy: {any} in dummies do
		local dummy_humanoid = dummy.humanoid

		if dummy_humanoid.Health > 0 then
			table.insert(found, {name = "a dummy", humanoid = dummy_humanoid, root = dummy.root, player = nil})
		end
	end

	return found
end

@native local function hurt(body: {any}, amount: number, by)
	local body_humanoid = body.humanoid

	if body_humanoid.Health <= 0 then
		return
	end

	body_humanoid:TakeDamage(amount)

	if body_humanoid.Health > 0 then
		return
	end

	local killer = by

	if killer == nil then
		return
	end

	local fighter: {any} = Fighter.of[killer]

	if fighter == nil then
		return
	end

	fighter.kills += 1
	rivet_show(rivet_shows[2])
	remote_tell:FireAllClients(killer.Name .. " defeated " .. body.name)
end

@native local function flash(at: vector, color: Color3, size: number)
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

	task.delay(0.15, rivet_thread("`after` at main.rivet:195", function()
		part:Destroy()
	end, true))
end

@native local function spawn_dummy(home: vector)
	local model = Instance.new("Model")
	model.Name = "Dummy"
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 4, 1)
	root.CFrame = CFrame.new(home + Vector3.new(0, 2, 0))
	root.Color = Color3.fromRGB(170, 120, 70)
	root.Anchored = true
	root.Parent = model
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.4, 1.4, 1.4)
	head.CFrame = CFrame.new(home + Vector3.new(0, 4.7, 0))
	head.Color = Color3.fromRGB(230, 200, 150)
	head.Parent = model

	do
		local _9 = Instance.new("WeldConstraint")
		_9.Part0 = root
		_9.Part1 = head
		_9.Parent = root
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = 60
	humanoid.Health = 60
	humanoid.RequiresNeck = false
	humanoid.Parent = model
	model.PrimaryPart = root
	model.Parent = workspace
	table.insert(dummies, {home = home, model = model, humanoid = humanoid, root = root, next_swing = 0})
end

for _, spot: vector in DUMMY_SPOTS do
	spawn_dummy(spot)
end

@native local function step_dummies(now: number, dt: number)
	for _, dummy: {any} in dummies do
		if dummy.humanoid.Health <= 0 then
			continue
		end

		local dummy_root = dummy.root
		local at: vector = dummy_root.Position
		local near: {any} = players_near(at, 40, {})

		if #near == 0 then
			continue
		end

		local target: {any} = body_of(near[1])

		if target == nil then
			continue
		end

		local offset: vector = target.root.Position - at
		local flat: vector = Vector3.new(offset.X, 0, offset.Z)
		local flat_Magnitude: number = vector.magnitude(flat)

		if flat_Magnitude > 4 then
			local next: vector = at + vector.normalize(flat) * math.min(8 * dt, flat_Magnitude - 4)
			dummy_root.CFrame = CFrame.lookAt(next, next + flat)
		elseif now >= dummy.next_swing then
			dummy.next_swing = now + 1.5
			hurt(target, 5, nil)
		end
	end
end

@native local function clear_dummies()
	for _, dummy: {any} in dummies do
		if dummy.humanoid.Health > 0 then
			continue
		end

		flash(dummy.root.Position, Color3.fromRGB(120, 120, 120), 5)
		dummy.model:Destroy()
		local home: vector = dummy.home

		task.delay(6, rivet_thread("`after` at main.rivet:270", function()
			spawn_dummy(home)
		end, true))
	end

	do
		local _10 = 0

		for _11 = 1, #dummies do
			local dummy = dummies[_11]

			if dummy.humanoid.Health > 0 then
				_10 += 1
				dummies[_10] = dummy
			end
		end

		for _11 = #dummies, _10 + 1, -1 do
			dummies[_11] = nil
		end
	end
end

local fireballs: {any} = {}

@native local function swing(player, body: {any})
	local front: vector = body.root.CFrame.LookVector

	for _, other: {any} in bodies() do
		if other.humanoid == body.humanoid then
			continue
		end

		local offset: vector = other.root.Position - body.root.Position

		if vector.magnitude(offset) <= 8 and vector.dot(vector.normalize(offset), front) > 0.3 then
			hurt(other, 25, player)
		end
	end

	flash(body.root.Position + front * 4, Color3.fromRGB(230, 230, 255), 4)
end

local function throw(player, body: {any}, at: vector)
	local from: vector = body.root.Position + Vector3.new(0, 1, 0)
	local aim: vector = at - from

	if vector.magnitude(aim) < 0.5 then
		return
	end

	local aim_Unit: vector = vector.normalize(aim)
	local start: vector = from + aim_Unit * 3
	local part = Instance.new("Part")
	part.Name = "Fireball"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1.6, 1.6, 1.6)
	part.CFrame = CFrame.new(start)
	part.Color = Color3.fromRGB(255, 120, 30)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace
	table.insert(fireballs, {part = part, position = start, velocity = aim_Unit * 70, owner = player, ends = os.clock() + 1.5})
end

local function heal(body: {any})
	local body_humanoid_ = body.humanoid
	body_humanoid_.Health = math.min(body_humanoid_.MaxHealth, body_humanoid_.Health + 35)
	flash(body.root.Position, Color3.fromRGB(80, 230, 120), 6)
end

local function cast(player, rivet_b)
	if not remote_cast_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 13 then
		return
	end

	local rivet_at = 0
	local ability = buffer.readu8(rivet_b, rivet_at)

	if ability > 2 then
		return
	end

	local at = vector.create(buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9))

	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	local body: {any} = body_of(player)

	if body == nil then
		return
	end

	local now: number = workspace:GetServerTimeNow()
	local fighter_ready: {any} = fighter.ready

	if now < (fighter_ready[ability] or now) then
		return
	end

	fighter_ready[ability] = now + Ability_cooldown(ability)
	rivet_dirty(Fighter, fighter)

	if ability == 0 then
		swing(player, body)
	elseif ability == 1 then
		throw(player, body, at)
	else
		heal(body)
	end
end

remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", cast, true, nil, 1))
rivet_said[1] = {"cast", rivet_unpack.cast, {"Sword", "Fireball", "Heal"}, "v"}

@native local function step_fireballs(now: number, dt: number)
	local targets: {any} = bodies()

	for _, ball: {any} in fireballs do
		local ball_position: vector = ball.position + ball.velocity * dt
		ball.position = ball_position
		ball.part.CFrame = CFrame.new(ball_position)

		for _, body: {any} in targets do
			local ball_owner = ball.owner

			if body.player == ball_owner then
				continue
			end

			if vector.magnitude(body.root.Position - ball.position) <= 3 then
				hurt(body, 30, ball_owner)
				flash(ball.position, Color3.fromRGB(255, 160, 40), 7)
				ball.ends = 0
				break
			end
		end

		if now >= ball.ends then
			ball.part:Destroy()
		end
	end

	do
		local _12 = 0

		for _13 = 1, #fireballs do
			local ball = fireballs[_13]

			if now < ball.ends then
				_12 += 1
				fireballs[_12] = ball
			end
		end

		for _13 = #fireballs, _12 + 1, -1 do
			fireballs[_13] = nil
		end
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:391", @native function(dt: number)
	local now: number = os.clock()
	step_dummies(now, dt)
	step_fireballs(now, dt)
	clear_dummies()
end, true))

return nil
