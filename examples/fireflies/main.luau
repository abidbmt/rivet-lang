--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1008 7 1009 8 1010 9 1013 12 1014 13 1015 14 1017 16 1018 17 1019 18 1020 19 1025 39 1026 40 1027 41 1028 42 1030 45 1031 46 1033 48 1034 49 1037 52 1039 54 1040 55 1044 60 1045 61 1046 62 1049 65 1050 66 1052 68 1053 69 1054 70 1055 71 1060 77 1061 78 1064 79 1065 80 1068 83 1086 85 1087 86 1091 87 1092 88 1097 95 1098 96 1099 97 1102 100 1103 101 1105 103 1106 104 1107 105 1109 107 1113 111 1114 112 1117 115 1118 116 1119 117 1121 119 1126 125 1127 126 1128 127 1131 130 1132 131 1133 132 1135 134 1136 135 1140 139 1141 140 1142 141 1145 144 1147 145 1165 147 1166 148 1167 149 1171 153 1173 155 1174 159 1175 160 1176 161 1178 163 1179 164 1182 167 1183 168 1187 185 1188 192 1189 193 1190 192 1191 194 1192 192 1193 195 1194 192 1195 185 1198 200 1199 201 1200 200 1201 202 1202 200 1203 203 1204 200 1205 185 1207 209 1208 210 1209 209 1211 222 1212 223 1213 224 1214 225 1215 226 1216 227 1217 228 1218 229 1219 230 1220 231 1222 236 1223 237 1227 238 1229 239 1230 240 1231 241 1232 242 1233 243 1234 244 1235 245 1236 238 1239 248 1241 249 1242 250 1243 251 1244 252 1245 253 1246 254 1247 255 1248 248 1252 237 1253 248 1255 261 1256 262 1262 263 1263 264 1264 265 1265 266 1266 268 1270 269 1272 270 1273 271 1274 272 1275 273 1276 274 1277 275 1278 269 1281 278 1283 279 1284 280 1285 281 1286 282 1287 283 1288 284 1289 285 1290 278 1293 288 1295 289 1296 290 1297 291 1301 294 1303 295 1305 297 1307 298 1308 299 1309 300 1310 301 1311 302 1312 303 1313 304 1314 297 1320 268 1324 313 1325 314 1326 315 1327 314 1328 316 1329 314 1330 317 1331 314 1332 313 1334 328 1336 331 1337 332 1338 333 1339 334 1340 335 1341 336 1342 337 1343 338 1344 339 1345 340 1346 341 1348 343 1349 344 1358 332 1359 347 1362 352 1363 353 1364 354 1366 356 1367 357 1369 359 1370 360 1371 361 1375 365 1376 366 1379 369 1380 370 1381 371 1382 370 1384 375 1385 376 1386 377 1387 378 1389 379 1390 380 1394 384 1395 385 1396 386 1400 387 1401 386 1402 388 1403 386 1404 389 1405 386 1407 392 1408 393 1415 440 1417 441 1420 443 1421 444 1432 443 1434 447 1435 448 1441 451 1442 452 1463 455 1464 456 1465 457 1468 460 1474 461 1494 462 1500 463 1501 464 1503 465 1506 468 1507 469 1513 470 1517 474 1518 475 1520 477 1521 478 1538 479 1542 483 1549 479 1551 487 1552 488 1553 489 1554 490 1555 491 1559 494 1561 495 1563 496 1564 497 1566 498 1571 503 1572 504 1598 503 1600 507 1601 508 1618 507 1620 574 1621 575 1622 574 1624 584 1625 585 1626 586 1627 587 1630 588 1633 591 1636 588 1638 596 1639 597 1640 598 1643 597 1645 602 1646 603 1647 602 1649 776 1650 777 1651 778 1653 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rules.rivet", 177, "look.rivet", 221, "meadow.rivet", 231, "flies.rivet", 308, "rivet/note.rivet", 396, "round.rivet", 410, "rivet/time.rivet", 572, "screen.rivet", 604, "main.rivet", 771}, debug.info(1, "l") - 11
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

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(3, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(3, false)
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
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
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

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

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

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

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
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 3))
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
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

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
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

local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false

local function rivet_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end

	return out
end

local function rivet_sync_send()
	rivet_sync_going = false

	for s in rivet_sync_due do
		local v = s.get()

		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(rivet_sync_due)
end

local function rivet_synced(i: number)
	local s = rivet_syncs[i]

	if s == nil then
		return
	end

	rivet_sync_due[s] = true

	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end

local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()) }
	local first = rivet_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local Stage_Catching = table.freeze({"Catching"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_input_Net_swing = Instance.new("RemoteEvent")
remote_input_Net_swing.Name = "input Net.swing"
remote_input_Net_swing.Parent = rivet_remotes
local remote_input_Net_jar = Instance.new("RemoteEvent")
remote_input_Net_jar.Name = "input Net.jar"
remote_input_Net_jar.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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

	function rivet_pack.synced_round(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, if c1 == "Catching" then 0 else 1)
		at += 1

		if c1 == "Resting" then
			if at + 1 > room then
				grow(at + 1)
			end

			if a1.stage[2] == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a1.stage[2])
			end
		end

		if at + 8 > room then
			grow(at + 8)
		end

		buffer.writef64(out, at, a1.ends)
		at += 8
		return taken(at)
	end

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 17 > room then
				grow(at + 17)
			end

			at = int(at, v3.caught)
			buffer.writeu8(out, at, v3.jar)
			at += 1
		end

		return taken(at)
	end
end

local function rivet_heard(actions: { any })
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = rivet_ring
		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh()
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" then
				if v then
					noted(player, pressed)
					s.Pressed.fire(player)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Net = rivet_heard({
	{ "swing", "Bool", "presses", remote_input_Net_swing, nil, 1 },
	{ "jar", "Bool", "presses", remote_input_Net_jar, nil, 2 },
})

rivet_said[1] = {"Net.swing.Pressed", false}
rivet_said[2] = {"Net.jar.Pressed", false}
local greet

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local players_in: {any} = {}
local players_loading: {any} = {}
local players_heard: boolean = false
local greeters: {any} = {}

@native local function player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		greet(g, player)
	end
end

@native local function player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			player_comes(player)
		end
	end, true)), watch)
end

@native local function player_leaves(player)
	local watch = players_loading[player]

	if watch ~= nil then
		players_loading[player] = nil
		rivet_life_end(watch)
	end

	do
		local _1 = players_in
		local _2 = 0

		for _3 = 1, #_1 do
			local p = _1[_3]

			if p ~= player then
				_2 += 1
				_1[_2] = p
			end
		end

		for _3 = #_1, _2 + 1, -1 do
			_1[_3] = nil
		end
	end

	for _, g: {any} in table.clone(greeters) do
		local g_stays: {any} = g.stays
		local stay = g_stays[player]

		if stay ~= nil then
			g_stays[player] = nil
			rivet_life_end(stay)
		end
	end
end

@native local function hear_players()
	if players_heard then
		return
	end

	players_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_tie(Players.PlayerAdded:Connect(rivet_thread("`on` at rivet/players.rivet:81", function(player)
		if player.Presence == Enum.PlayerPresence.Connected then
			player_comes(player)
		else
			player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			player_loads(player)
		end
	end
end

@native function greet(g: {any}, player)
	if not g.live or g.stays[player] ~= nil then
		return
	end

	local stay = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = g.heard
	g.stays[player] = stay

	task.spawn(rivet_thread("`spawn` at rivet/players.rivet:112", function()
		rivet_run(run, player, stay)
	end))
end

@native local function drop_greeter(g: {any})
	if not g.live then
		return
	end

	g.live = false

	do
		local _4 = greeters
		local _5 = 0

		for _6 = 1, #_4 do
			local x = _4[_6]

			if x ~= g then
				_5 += 1
				_4[_5] = x
			end
		end

		for _6 = #_4, _5 + 1, -1 do
			_4[_6] = nil
		end
	end

	for player, stay in table.clone(g.stays) do
		g.stays[player] = nil
		rivet_life_end(stay)
	end
end

hear_players()

@native local function Players_entered(self, heard, life)
	hear_players()
	local g: {any} = {heard = heard, stays = {}, live = true}
	table.insert(greeters, g)

	for _, player in table.clone(players_in) do
		greet(g, player)
	end

	life:Connect(rivet_thread("`on` at rivet/players.rivet:145", function()
		drop_greeter(g)
	end, true))
end

local function Glow_next_jar(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 2
	else
		return 0
	end
end

local function Glow_name(self: number)
	if self == 0 then
		return "amber"
	elseif self == 1 then
		return "green"
	else
		return "blue"
	end
end

local function points(fly: number, jar_: number)
	return if fly == jar_ then 2 else 1
end

local GRASS: Color3 = Color3.fromRGB(34, 52, 40)
local BARK: Color3 = Color3.fromRGB(58, 44, 36)
local LEAF: Color3 = Color3.fromRGB(28, 64, 44)
local STONE: Color3 = Color3.fromRGB(86, 90, 98)
local AMBER: Color3 = Color3.fromRGB(255, 186, 70)
local GREEN: Color3 = Color3.fromRGB(150, 255, 120)
local BLUE: Color3 = Color3.fromRGB(110, 190, 255)
local PANEL: Color3 = Color3.fromRGB(14, 18, 30)
local LIGHT: Color3 = Color3.fromRGB(236, 238, 246)
local DIM: Color3 = Color3.fromRGB(150, 156, 176)

local function tree(at: vector, high: number)
	local model = Instance.new("Model")
	model.Name = "Tree"

	do
		do
			local _7 = Instance.new("Part")
			_7.Name = "Trunk"
			_7.Shape = Enum.PartType.Cylinder
			_7.Size = Vector3.new(high, 2, 2)
			_7.CFrame = CFrame.new(at + Vector3.new(0, high / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_7.Color = BARK
			_7.Material = Enum.Material.Wood
			_7.Anchored = true
			_7.Parent = model
		end

		do
			local _8 = Instance.new("Part")
			_8.Name = "Crown"
			_8.Shape = Enum.PartType.Ball
			_8.Size = Vector3.new(high, high, high)
			_8.Position = at + Vector3.new(0, high, 0)
			_8.Color = LEAF
			_8.Material = Enum.Material.Grass
			_8.Anchored = true
			_8.Parent = model
		end
	end

	return model
end

local function build_meadow()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 0.5
	Lighting.Brightness = 0.6
	Lighting.Ambient = Color3.fromRGB(40, 46, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(54, 60, 90)
	local folder = Instance.new("Folder")
	folder.Name = "Meadow"

	do
		do
			local _9 = Instance.new("Part")
			_9.Name = "Grass"
			_9.Size = Vector3.new(160, 2, 160)
			_9.CFrame = CFrame.new(0, -1, 0)
			_9.Color = GRASS
			_9.Material = Enum.Material.Grass
			_9.Anchored = true
			_9.Parent = folder
		end

		do
			local _10 = Instance.new("SpawnLocation")
			_10.Name = "Start"
			_10.Size = Vector3.new(8, 1, 8)
			_10.CFrame = CFrame.new(0, 0.5, 0)
			_10.Color = STONE
			_10.Material = Enum.Material.Slate
			_10.Anchored = true
			_10.Neutral = true
			_10.Parent = folder
		end

		do
			for i = 0, 11 do
				local turn: number = math.rad(i * 30)
				local at: vector = Vector3.new(math.cos(turn) * 68, 0, math.sin(turn) * 68)
				tree(at, 14 + i % 3 * 4).Parent = folder
			end
		end

		do
			for i = 0, 4 do
				local turn: number = math.rad(i * 72 + 20)

				do
					local _11 = Instance.new("Part")
					_11.Name = "Stone"
					_11.Shape = Enum.PartType.Ball
					_11.Size = Vector3.new(5, 3, 5)
					_11.Position = Vector3.new(math.cos(turn) * 30, 0.6, math.sin(turn) * 30)
					_11.Color = STONE
					_11.Material = Enum.Material.Slate
					_11.Anchored = true
					_11.Parent = folder
				end
			end
		end
	end

	folder.Parent = workspace
	return folder
end

local function color_of(glow: number)
	if glow == 0 then
		return AMBER
	elseif glow == 1 then
		return GREEN
	else
		return BLUE
	end
end

local flies: {any} = {}

local function let_fly(glow: number, at: vector)
	local part = Instance.new("Part")
	part.Name = "Firefly"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.7, 0.7, 0.7)
	part.Position = at
	part.Color = color_of(glow)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false

	do
		do
			local _12 = Instance.new("PointLight")
			_12.Color = color_of(glow)
			_12.Range = 10
			_12.Brightness = 2
			_12.Parent = part
		end
	end

	part.Parent = workspace
	table.insert(flies, {part = part, glow = glow, home = at, phase = math.random() * 6})
end

@native local function catch_near(at: vector)
	local best_: number = 0
	local studs: number = 9

	for i: number, fly: {any} in flies do
		local away: number = vector.magnitude(fly.part.Position - at)

		if away <= studs then
			best_ = i
			studs = away
		end
	end

	if best_ == 0 then
		return nil
	end

	local fly: {any} = rivet_list_remove(flies, best_)
	fly.part:Destroy()
	return fly.glow
end

local function swarm(meadow)
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at flies.rivet:68", @native function(dt: number)
		for _, fly: {any} in flies do
			local fly_phase: number = fly.phase + dt
			fly.phase = fly_phase
			local t: number = fly_phase
			fly.part.Position = fly.home + Vector3.new(math.sin(t * 0.7) * 3, math.sin(t * 1.3) * 1.2, math.cos(t * 0.5) * 3)
		end
	end, true)), meadow)

	local _13 = rivet_thread("`every` at flies.rivet:76", function()
		if #flies < 30 then
			local glow: number
			local _14 = math.random(1, 3)

			if _14 == 1 then
				glow = 0
			elseif _14 == 2 then
				glow = 1
			else
				glow = 2
			end

			local half: number = 54
			let_fly(glow, Vector3.new(math.random(-54, 54), math.random(3, 7), math.random(-54, 54)))
		end
	end, true)

	every(1, _13, rivet_life(meadow))
end

local round: {any} = {stage = Stage_Catching, ends = workspace:GetServerTimeNow()}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

local function row_of(player)
	local _15 = board
	local _16 = nil

	for _, row: {any} in _15 do
		if row.name == player.Name then
			_16 = row
			break
		end
	end

	return _16
end

local _17 = rivet_thread("`entered` at round.rivet:37", function(player)
	table.insert(board, {name = player.Name, caught = 0, jar = 0})
	rivet_synced(2)
end, true)

Players_entered(Players, _17, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:41", @native function(player)
	do
		local _18 = board
		local _19 = 0

		for _20 = 1, #_18 do
			local row = _18[_20]

			if row.name ~= player.Name then
				_19 += 1
				_18[_19] = row
			end
		end

		for _20 = #_18, _19 + 1, -1 do
			_18[_20] = nil
		end
	end

	rivet_synced(2)
end, true))

input_Net.swing.Pressed:Connect(rivet_thread("`on` at round.rivet:45", function(player)
	if round.stage ~= Stage_Catching then
		return
	end

	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local at: vector
	local it__
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		it__ = rivet_child_sure(it_, "HumanoidRootPart")
	else
		it__ = nil
	end

	if it__ ~= nil then
		at = it__.Position
	else
		at = nil
	end

	if at == nil then
		return
	end

	local glow: number = catch_near(at)

	if glow == nil then
		return
	end

	local got: number = points(glow, row.jar)
	row.caught += got
	rivet_synced(2)
	remote_tell:FireClient(player, if got == 2 then `A {rivet_rich(Glow_name(glow))} one, in its own jar: 2` else `A {rivet_rich(Glow_name(glow))} one: 1`)
end, true, nil, 1))

input_Net.jar.Pressed:Connect(rivet_thread("`on` at round.rivet:58", function(player)
	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	row.jar = Glow_next_jar(row.jar)
	rivet_synced(2)
end, true, nil, 2))

@native local function best()
	local top: {any}? = nil

	for _, row: {any} in board do
		local _21 = row.caught
		local _23
		local it___: {any}? = top

		if it___ ~= nil then
			_23 = it___.caught
		else
			_23 = nil
		end

		local _22 = _23

		if _22 == nil then
			_22 = 0
		end

		if _21 > _22 then
			top = row
		end
	end

	local it____: {any}? = top

	if it____ ~= nil then
		return it____.name
	else
		return nil
	end
end

local function rounds()
	task.spawn(rivet_thread("`spawn` at round.rivet:78", @native function()
		while true do
			for _, row: {any} in board do
				row.caught = 0
				rivet_synced(2)
			end

			round.stage = Stage_Catching
			rivet_synced(1)
			round.ends = workspace:GetServerTimeNow() + 90
			rivet_synced(1)
			task.wait(90)
			round.stage = {"Resting", best()}
			rivet_synced(1)
			task.wait(8)
		end
	end))
end

local function caught_by(name: string)
	local _25
	local _26 = board
	local _27 = nil

	for _, row: {any} in _26 do
		if row.name == name then
			_27 = row
			break
		end
	end

	local it_____: {any}? = _27

	if it_____ ~= nil then
		_25 = it_____.caught
	else
		_25 = nil
	end

	local _24 = _25

	if _24 == nil then
		_24 = -1
	end

	return _24
end

local function jar_of(name: string)
	local _28 = board
	local _29 = nil

	for _, row: {any} in _28 do
		if row.name == name then
			_29 = row
			break
		end
	end

	local it______: {any}? = _29

	if it______ ~= nil then
		return it______.jar
	else
		return nil
	end
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale_: number = 10 ^ places
		local _30 = math.floor(math.max(seconds, 0) * scale_ + 1e-6)
		if _30 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _30
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale_), ticks % scale_)
	end

	local _31 = math.floor(math.max(seconds, 0) + 1e-6)
	if _31 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_31)
end

@native local function clock_to(ends: number, places: number)
	local scale_: number = 10 ^ places
	local _32 = math.ceil((ends - workspace:GetServerTimeNow()) * scale_ - 1e-6)
	if _32 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_32 / scale_, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local meadow = build_meadow()
swarm(meadow)
rounds()

return {
	["rules"] = {
		points = points,
		Glow = {
			Amber = 0,
			Green = 1,
			Blue = 2,
			next_jar = Glow_next_jar,
			name = Glow_name,
		},
	},
	["meadow"] = {
		build_meadow = build_meadow,
	},
	["flies"] = {
		color_of = color_of,
		let_fly = let_fly,
		catch_near = catch_near,
		swarm = swarm,
	},
	["round"] = {
		rounds = rounds,
	},
}
