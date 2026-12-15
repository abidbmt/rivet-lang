--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 904 67 914 13 915 14 916 13 918 17 919 18 920 19 921 18 922 20 923 18 924 21 925 18 926 22 927 18 928 17 930 27 931 28 932 29 933 28 934 30 935 28 936 31 937 28 938 32 939 28 940 27 942 36 943 37 944 38 945 37 946 39 947 37 948 40 949 37 950 41 951 37 952 36 954 46 955 47 957 49 958 50 961 53 962 50 964 57 965 58 967 60 968 61 971 64 972 61 974 75 975 76 976 78 979 79 982 82 983 79 985 85 986 86 987 85 989 100 990 101 991 102 992 103 993 104 994 105 995 107 996 108 997 109 998 110 1000 112 1001 113 1005 112 1009 116 1010 117 1012 118 1013 119 1015 121 1016 122 1017 123 1023 116 1025 299 1026 300 1027 299 1029 303 1030 304 1031 303 1033 307 1034 308 1035 307 1037 311 1038 312 1039 311 1041 316 1042 317 1048 318 1054 320 1057 321 1062 322 1063 323 1064 324 1065 325 1066 326 1067 327 1068 328 1069 320 1072 331 1074 332 1075 333 1076 334 1077 335 1078 336 1079 337 1080 338 1081 331 1084 341 1086 342 1091 343 1092 344 1094 345 1099 346 1100 347 1101 348 1103 349 1104 350 1111 341 1113 353 1114 354 1120 317 1121 354 1123 359 1125 360 1131 361 1137 363 1142 365 1143 366 1144 367 1145 368 1146 369 1148 370 1149 371 1155 373 1158 374 1163 375 1164 376 1165 377 1166 378 1167 379 1168 380 1169 373 1172 383 1175 384 1180 385 1181 386 1182 387 1183 388 1184 389 1185 383 1188 392 1189 393 1190 394 1191 395 1193 396 1194 397 1200 399 1202 400 1207 401 1209 402 1210 403 1217 399 1220 392 1223 365 1224 408 1226 409 1231 410 1232 411 1233 412 1234 413 1235 414 1236 415 1238 416 1239 417 1246 408 1248 420 1249 421 1252 424 1255 425 1261 426 1266 427 1267 428 1268 429 1269 430 1270 431 1271 432 1272 424 1275 436 1276 437 1277 438 1278 439 1280 440 1281 441 1282 442 1283 443 1285 444 1290 445 1291 446 1292 447 1294 448 1295 449 1302 441 1304 452 1305 453 1309 456 1310 457 1311 458 1312 459 1314 460 1319 461 1320 462 1321 463 1323 464 1324 465 1331 456 1333 468 1334 469 1338 472 1340 473 1345 474 1346 475 1347 476 1349 477 1350 478 1357 480 1359 481 1363 484 1365 485 1370 486 1371 487 1373 488 1378 489 1379 490 1380 491 1382 492 1383 493 1390 484 1392 496 1393 497 1397 472 1398 501 1400 502 1405 503 1406 504 1407 505 1408 506 1410 507 1411 508 1417 509 1424 511 1426 512 1428 514 1430 515 1431 516 1432 517 1433 518 1434 519 1435 520 1436 514 1443 524 1445 525 1447 526 1448 527 1449 528 1450 529 1451 530 1452 525 1460 501 1463 436 1466 363 1468 538 1469 539 1470 540 1478 0", {"main.rivet", 0}, debug.info(1, "l") - 15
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
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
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
	rivet_set(), -- tab
	rivet_set(), -- board
	rivet_set(), -- note
	false,
	rivet_set(), -- Workshop.gears
	rivet_set(), -- Workshop.hammer
	rivet_set(), -- Workshop.helpers
	rivet_set(), -- Workshop.made
	rivet_set(), -- the entries of every [Helper: int]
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

local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end

	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end

		local m = rivet_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end

	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)

		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end

		return rivet_as_kids(c, kind)
	end

	local found = look()

	if found ~= nil then
		return found
	end

	local me, done = coroutine.running(), false

	local function finish(v: Instance?)
		if not done then
			done = true

			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end

	local added = x.DescendantAdded:Connect(function()
		local c = look()

		if c ~= nil then
			finish(c)
		end
	end)

	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)

	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_show_board = rivet_remotes:WaitForChild("show_board")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_strike = rivet_remotes:WaitForChild("strike")
local remote_hire = rivet_remotes:WaitForChild("hire")
local remote_sharpen = rivet_remotes:WaitForChild("sharpen")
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

	@native function rivet_unpack.show_board(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6
				v6, at = readint(b, at, len)
				v3 = {name = v4, made = v6}
			end

			a1[i2] = v3
		end

		return a1
	end

	function rivet_pack.hire(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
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

local function rivet_merge(shape: any, old: any, new: any): any
	if type(shape) ~= "table" or shape.cases then
		return new
	elseif shape.maybe then
		if new == nil then
			return nil
		end

		return rivet_merge(shape.maybe, old, new)
	elseif type(old) ~= "table" or type(new) ~= "table" then
		return new
	elseif shape.list then
		local n = #old

		for i, item in new do
			old[i] = rivet_merge(shape.list, old[i], item)
		end

		for i = #new + 1, n do
			old[i] = nil
		end
	elseif shape.map then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end

		for k, item in new do
			old[k] = rivet_merge(shape.map, old[k], item)
		end
	else
		for _, field in shape.fields do
			old[field[1]] = rivet_merge(field[2], old[field[1]], new[field[1]])
		end
	end

	return old
end

local function rivet_mine(name: string, fresh: () -> any, fields: { any }, ...: RivetSet)
	local shows = { ... }
	local mine = { record = fresh() }
	local remote = game:GetService("ReplicatedStorage"):WaitForChild("RivetSaved"):WaitForChild(name)

	remote.OnClientEvent:Connect(function(raw)
		if type(raw) ~= "table" then
			return
		end

		local record = mine.record
		local gone = raw["-nil"]

		for _, field in fields do
			local v = raw[field[1]]

			if v == nil and type(gone) == "table" and type(field[2]) == "table" and field[2].maybe
				and table.find(gone, field[1]) then
				record[field[1]] = nil
			elseif v ~= nil then
				local fits, value = rivet_decode(field[2], v)

				if fits then
					record[field[1]] = rivet_merge(field[2], record[field[1]], value)
				end
			end
		end

		rivet_show_sets(nil, nil, table.unpack(shows))
	end)

	return mine
end

local Workshop = rivet_mine("Workshop", function()
	return {gears = 0, made = 0, hammer = 1, helpers = {}, seen = 0}
end, {
	{"gears", "int", nil},
	{"made", "int", nil},
	{"hammer", "int", nil},
	{"helpers", {key = {cases = {"Apprentice", "Waterwheel", "Furnace", "Engine"}}, map = "int"}, nil},
	{"seen", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[9])

local function helpers()
	return {0, 1, 2, 3}
end

local function helper_name(helper: number)
	if helper == 0 then
		return "Apprentice"
	elseif helper == 1 then
		return "Waterwheel"
	elseif helper == 2 then
		return "Furnace"
	else
		return "Steam engine"
	end
end

@native local function gives(helper: number)
	if helper == 0 then
		return 1
	elseif helper == 1 then
		return 6
	elseif helper == 2 then
		return 35
	else
		return 180
	end
end

local function first_price(helper: number)
	if helper == 0 then
		return 15
	elseif helper == 1 then
		return 120
	elseif helper == 2 then
		return 1000
	else
		return 7500
	end
end

@native local function price(helper: number, owned: number)
	local p: number = first_price(helper)

	for _ = 1, owned do
		p = p * 23 // 20
	end

	return p
end

@native local function hammer_price(hammer: number)
	local p: number = 25

	for _ = 2, hammer do
		p *= 3
	end

	return p
end

@native local function rate(workshop: {any})
	local sum: number = 0
	local workshop_helpers: {any} = workshop.helpers

	for _, helper: number in helpers() do
		sum = sum + (workshop_helpers[helper] or 0) * gives(helper)
	end

	return sum
end

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local BRASS: Color3 = Color3.fromRGB(214, 168, 72)
local STONE: Color3 = Color3.fromRGB(70, 74, 82)
local PANEL: Color3 = Color3.fromRGB(34, 30, 28)
local GREEN: Color3 = Color3.fromRGB(70, 160, 90)
local GREY: Color3 = Color3.fromRGB(90, 90, 96)
local LIGHT: Color3 = Color3.fromRGB(245, 236, 220)
local tab: number = 0
local board: {any} = {}
local note: string = ""
local notes: number = 0

local function show_board(entries: {any})
	board = entries
	rivet_show(rivet_shows[2])
end

remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", function(...)
	show_board(rivet_unpack.show_board(...))
end, true))

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[3])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at main.rivet:121", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[3])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

local function have(helper: number)
	return Workshop.record.helpers[helper] or 0
end

local function cost(helper: number)
	return price(helper, have(helper))
end

local function pay_color(cost_: number)
	return if Workshop.record.gears >= cost_ then GREEN else GREY
end

local function tab_color(chosen: boolean)
	return if chosen then BRASS else GREY
end

local function shop_row(helper: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 64)
	frame.BackgroundColor3 = PANEL
	frame.LayoutOrder = gives(helper)

	do
		do
			local _1 = Instance.new("UICorner")
			_1.CornerRadius = UDim.new(0, 8)
			_1.Parent = frame
		end

		do
			local _2 = Instance.new("TextLabel")

			local function _3()
				_2.Text = `{helper_name(helper)}  x{have(helper)}`
			end

			rivet_follow(_2, _3, rivet_shows[7], rivet_shows[9])
			_2.Position = UDim2.new(0, 12, 0, 6)
			_2.Size = UDim2.new(1, -128, 0, 30)
			_2.BackgroundTransparency = 1
			_2.TextColor3 = LIGHT
			_2.TextScaled = true
			_2.TextXAlignment = Enum.TextXAlignment.Left
			_2.Font = Enum.Font.BuilderSansBold
			_2.Parent = frame
		end

		do
			local _4 = Instance.new("TextLabel")
			_4.Text = `+{gives(helper)} gears a second`
			_4.Position = UDim2.new(0, 12, 0, 36)
			_4.Size = UDim2.new(1, -128, 0, 20)
			_4.BackgroundTransparency = 1
			_4.TextColor3 = BRASS
			_4.TextScaled = true
			_4.TextXAlignment = Enum.TextXAlignment.Left
			_4.Parent = frame
		end

		local buy = Instance.new("TextButton")

		local function _5()
			buy.Text = short(cost(helper))
		end

		rivet_follow(buy, _5, rivet_shows[7], rivet_shows[9])
		buy.Position = UDim2.new(1, -104, 0.5, -20)
		buy.Size = UDim2.new(0, 92, 0, 40)

		local function _6()
			buy.BackgroundColor3 = pay_color(cost(helper))
		end

		rivet_follow(buy, _6, rivet_shows[5], rivet_shows[7], rivet_shows[9])
		buy.TextColor3 = LIGHT
		buy.TextScaled = true
		buy.Font = Enum.Font.BuilderSansBold

		do
			do
				local _7 = Instance.new("UICorner")
				_7.CornerRadius = UDim.new(0, 6)
				_7.Parent = buy
			end
		end

		buy.Parent = frame

		buy.Activated:Connect(rivet_thread("`on` at main.rivet:353", function()
			local _8 = buffer.create(1)
			buffer.writeu8(_8, 0, helper)
			remote_hire:FireServer(_8)
		end, true))
	end

	return frame
end

do
	local function _9()
		local player = Players.LocalPlayer

		if player == nil then
			return
		end

		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "main.rivet:361")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Workshop"
		screengui.ResetOnSpawn = false

		do
			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0.5, -180, 0, 12)
			frame_.Size = UDim2.new(0, 360, 0, 104)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.1

			do
				do
					local _10 = Instance.new("UICorner")
					_10.CornerRadius = UDim.new(0, 10)
					_10.Parent = frame_
				end

				do
					local _11 = Instance.new("TextLabel")

					local function _12()
						_11.Text = `{short(Workshop.record.gears)} gears`
					end

					rivet_follow(_11, _12, rivet_shows[5])
					_11.Position = UDim2.new(0, 12, 0, 6)
					_11.Size = UDim2.new(1, -24, 0, 44)
					_11.BackgroundTransparency = 1
					_11.TextColor3 = BRASS
					_11.TextScaled = true
					_11.Font = Enum.Font.BuilderSansBold
					_11.Parent = frame_
				end

				do
					local _13 = Instance.new("TextLabel")

					local function _14()
						_13.Text = `{short(rate(Workshop.record))} a second    hammer {Workshop.record.hammer}`
					end

					rivet_follow(_13, _14, rivet_shows[6], rivet_shows[7], rivet_shows[9])
					_13.Position = UDim2.new(0, 12, 0, 52)
					_13.Size = UDim2.new(1, -24, 0, 24)
					_13.BackgroundTransparency = 1
					_13.TextColor3 = LIGHT
					_13.TextScaled = true
					_13.Parent = frame_
				end

				local frame__ = Instance.new("Frame")
				frame__.Position = UDim2.new(0, 12, 1, -20)
				frame__.Size = UDim2.new(1, -24, 0, 10)
				frame__.BackgroundColor3 = STONE

				do
					do
						local _15 = Instance.new("UICorner")
						_15.CornerRadius = UDim.new(0, 5)
						_15.Parent = frame__
					end

					local frame___ = Instance.new("Frame")

					local function _16()
						frame___.Size = UDim2.new(math.min(Workshop.record.gears / hammer_price(Workshop.record.hammer), 1), 0, 1, 0)
					end

					rivet_follow(frame___, _16, rivet_shows[5], rivet_shows[6])
					frame___.BackgroundColor3 = BRASS

					do
						do
							local _17 = Instance.new("UICorner")
							_17.CornerRadius = UDim.new(0, 5)
							_17.Parent = frame___
						end
					end

					frame___.Parent = frame__
				end

				frame__.Parent = frame_
			end

			frame_.Parent = screengui
			local anvil = Instance.new("TextButton")

			local function _18()
				anvil.Text = `Strike  +{Workshop.record.hammer}`
			end

			rivet_follow(anvil, _18, rivet_shows[6])
			anvil.Position = UDim2.new(0.5, -110, 1, -120)
			anvil.Size = UDim2.new(0, 220, 0, 72)
			anvil.BackgroundColor3 = BRASS
			anvil.TextColor3 = PANEL
			anvil.TextScaled = true
			anvil.Font = Enum.Font.BuilderSansBold

			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 12)
					_19.Parent = anvil
				end
			end

			anvil.Parent = screengui

			anvil.Activated:Connect(rivet_thread("`on` at main.rivet:420", function()
				remote_strike:FireServer()
			end, true))

			do
				local _20 = Instance.new("TextLabel")

				local function _21()
					_20.Text = note
				end

				rivet_follow(_20, _21, rivet_shows[3])

				local function _22()
					_20.Visible = note ~= ""
				end

				rivet_follow(_20, _22, rivet_shows[3])
				_20.Position = UDim2.new(0.5, -260, 1, -168)
				_20.Size = UDim2.new(0, 520, 0, 36)
				_20.BackgroundColor3 = PANEL
				_20.BackgroundTransparency = 0.2
				_20.TextColor3 = LIGHT
				_20.TextScaled = true
				_20.Parent = screengui
			end

			local frame____ = Instance.new("Frame")
			frame____.Position = UDim2.new(1, -336, 0.5, -210)
			frame____.Size = UDim2.new(0, 320, 0, 420)
			frame____.BackgroundTransparency = 1

			do
				local shop_tab = Instance.new("TextButton")
				shop_tab.Text = "Shop"
				shop_tab.Size = UDim2.new(0.5, -4, 0, 36)

				local function _23()
					shop_tab.BackgroundColor3 = tab_color(tab == 0)
				end

				rivet_follow(shop_tab, _23, rivet_shows[1])
				shop_tab.TextColor3 = LIGHT
				shop_tab.TextScaled = true
				shop_tab.Font = Enum.Font.BuilderSansBold

				do
					do
						local _24 = Instance.new("UICorner")
						_24.CornerRadius = UDim.new(0, 8)
						_24.Parent = shop_tab
					end
				end

				shop_tab.Parent = frame____

				shop_tab.Activated:Connect(rivet_thread("`on` at main.rivet:452", function()
					tab = 0
					rivet_show(rivet_shows[1])
				end, true))

				local board_tab = Instance.new("TextButton")
				board_tab.Text = "Board"
				board_tab.Position = UDim2.new(0.5, 4, 0, 0)
				board_tab.Size = UDim2.new(0.5, -4, 0, 36)

				local function _25()
					board_tab.BackgroundColor3 = tab_color(tab == 1)
				end

				rivet_follow(board_tab, _25, rivet_shows[1])
				board_tab.TextColor3 = LIGHT
				board_tab.TextScaled = true
				board_tab.Font = Enum.Font.BuilderSansBold

				do
					do
						local _26 = Instance.new("UICorner")
						_26.CornerRadius = UDim.new(0, 8)
						_26.Parent = board_tab
					end
				end

				board_tab.Parent = frame____

				board_tab.Activated:Connect(rivet_thread("`on` at main.rivet:468", function()
					tab = 1
					rivet_show(rivet_shows[1])
				end, true))

				local frame_____ = Instance.new("Frame")

				local function _27()
					frame_____.Visible = tab == 0
				end

				rivet_follow(frame_____, _27, rivet_shows[1])
				frame_____.Position = UDim2.new(0, 0, 0, 44)
				frame_____.Size = UDim2.new(1, 0, 1, -44)
				frame_____.BackgroundTransparency = 1

				do
					do
						local _28 = Instance.new("UIListLayout")
						_28.Padding = UDim.new(0, 8)
						_28.SortOrder = Enum.SortOrder.LayoutOrder
						_28.Parent = frame_____
					end

					do
						for _, helper: number in helpers() do
							shop_row(helper).Parent = frame_____
						end
					end

					local sharpen_button = Instance.new("TextButton")

					local function _29()
						sharpen_button.Text = `Sharpen the hammer: {short(hammer_price(Workshop.record.hammer))}`
					end

					rivet_follow(sharpen_button, _29, rivet_shows[6])
					sharpen_button.Size = UDim2.new(1, 0, 0, 44)
					sharpen_button.LayoutOrder = 1000

					local function _30()
						sharpen_button.BackgroundColor3 = pay_color(hammer_price(Workshop.record.hammer))
					end

					rivet_follow(sharpen_button, _30, rivet_shows[5], rivet_shows[6])
					sharpen_button.TextColor3 = LIGHT
					sharpen_button.TextScaled = true
					sharpen_button.Font = Enum.Font.BuilderSansBold

					do
						do
							local _31 = Instance.new("UICorner")
							_31.CornerRadius = UDim.new(0, 8)
							_31.Parent = sharpen_button
						end
					end

					sharpen_button.Parent = frame_____

					sharpen_button.Activated:Connect(rivet_thread("`on` at main.rivet:496", function()
						remote_sharpen:FireServer()
					end, true))
				end

				frame_____.Parent = frame____
				local frame______ = Instance.new("Frame")

				local function _32()
					frame______.Visible = tab == 1
				end

				rivet_follow(frame______, _32, rivet_shows[1])
				frame______.Position = UDim2.new(0, 0, 0, 44)
				frame______.Size = UDim2.new(1, 0, 1, -44)
				frame______.BackgroundColor3 = PANEL
				frame______.BackgroundTransparency = 0.1

				do
					do
						local _33 = Instance.new("UICorner")
						_33.CornerRadius = UDim.new(0, 8)
						_33.Parent = frame______
					end

					do
						local _34 = Instance.new("UIListLayout")
						_34.Padding = UDim.new(0, 6)
						_34.SortOrder = Enum.SortOrder.LayoutOrder
						_34.Parent = frame______
					end

					@native local function _35()
						for i = 1, #board do
							local entry: {any} = board[i] or rivet_past_end(board, i)

							do
								local _36 = Instance.new("TextLabel")
								_36.Text = `{i}.  {entry.name}    {short(entry.made)}`
								_36.Size = UDim2.new(1, 0, 0, 36)
								_36.LayoutOrder = i
								_36.BackgroundTransparency = 1
								_36.TextColor3 = if i == 1 then BRASS else LIGHT
								_36.TextScaled = true
								_36.Parent = frame______
							end
						end
					end

					rivet_remake(frame______, _35, rivet_shows[2])

					local function _37()
						if #board == 0 then
							do
								local _38 = Instance.new("TextLabel")
								_38.Text = "Nobody has made a gear yet"
								_38.Size = UDim2.new(1, 0, 0, 36)
								_38.BackgroundTransparency = 1
								_38.TextColor3 = LIGHT
								_38.TextScaled = true
								_38.Parent = frame______
							end
						end
					end

					rivet_remake(frame______, _37, rivet_shows[2])
				end

				frame______.Parent = frame____
			end

			frame____.Parent = screengui
		end

		screengui.Parent = gui

		UserInputService.InputBegan:Connect(rivet_thread("`on` at main.rivet:538", function(input, typing: boolean)
			if not typing and input.KeyCode == Enum.KeyCode.F then
				remote_strike:FireServer()
			end
		end, true))
	end

	_9()
end

return nil
