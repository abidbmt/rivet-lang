--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1173 225 1182 35 1183 36 1184 37 1185 36 1186 38 1187 36 1188 39 1189 36 1190 40 1191 36 1192 41 1193 36 1194 42 1195 36 1196 43 1197 36 1198 44 1199 36 1200 45 1201 36 1202 46 1203 36 1204 47 1205 36 1206 48 1207 36 1208 35 1210 53 1211 54 1212 55 1213 54 1214 56 1215 54 1216 57 1217 54 1218 58 1219 54 1220 59 1221 54 1222 60 1223 54 1224 61 1225 54 1226 62 1227 54 1228 63 1229 54 1230 64 1231 54 1232 65 1233 54 1234 66 1235 54 1236 53 1238 70 1239 71 1240 72 1241 71 1243 100 1244 101 1245 100 1247 105 1248 106 1249 105 1251 115 1252 116 1254 118 1255 119 1258 122 1259 119 1261 125 1262 126 1263 125 1265 183 1266 184 1267 185 1268 186 1269 187 1271 189 1272 190 1275 191 1276 190 1277 192 1278 190 1279 193 1280 190 1281 189 1283 197 1284 198 1285 199 1286 198 1287 200 1288 198 1289 201 1290 198 1291 197 1293 232 1294 233 1296 235 1297 236 1299 237 1300 238 1302 240 1303 241 1304 242 1310 235 1311 323 1322 324 1333 325 1344 837 1345 838 1349 839 1350 838 1351 840 1352 838 1354 841 1355 838 1356 842 1357 838 1358 837 1360 846 1361 847 1362 848 1365 851 1371 852 1372 851 1374 855 1375 856 1376 857 1379 860 1382 861 1383 860 1384 862 1385 860 1386 863 1387 860 1388 864 1389 860 1392 868 1393 869 1403 868 1405 872 1406 873 1408 874 1414 875 1419 876 1420 877 1422 878 1427 879 1428 880 1429 881 1430 882 1432 883 1433 884 1440 887 1441 888 1444 891 1445 888 1447 894 1448 895 1451 896 1457 897 1458 896 1460 900 1461 901 1462 902 1463 901 1465 905 1467 906 1468 907 1474 909 1479 910 1482 911 1487 912 1488 913 1489 914 1490 915 1491 916 1492 917 1493 918 1494 919 1495 910 1498 922 1499 923 1500 924 1501 925 1502 926 1504 927 1505 928 1511 930 1514 931 1519 932 1520 933 1521 934 1523 935 1528 936 1529 937 1530 930 1533 940 1536 941 1546 942 1547 943 1548 944 1549 945 1550 946 1551 940 1554 949 1557 950 1562 951 1563 952 1564 953 1566 954 1571 955 1572 956 1573 957 1574 949 1577 960 1580 961 1585 962 1586 963 1587 964 1589 965 1594 966 1595 967 1596 960 1600 922 1601 971 1602 972 1603 973 1604 975 1605 976 1606 977 1607 978 1608 979 1610 980 1611 981 1617 982 1623 984 1625 985 1626 986 1627 987 1628 988 1629 989 1630 990 1631 984 1634 993 1637 994 1640 995 1645 996 1646 997 1647 998 1649 999 1654 1000 1655 1001 1656 994 1665 975 1666 1006 1667 1007 1668 1008 1669 1009 1671 1010 1672 1011 1678 1013 1681 1014 1684 1015 1689 1016 1690 1017 1691 1018 1692 1019 1693 1020 1694 1021 1695 1022 1696 1014 1705 1006 1707 1027 1709 1028 1710 1029 1711 1030 1712 1031 1713 1032 1714 1033 1715 1034 1716 1027 1719 1037 1721 1038 1727 1039 1732 1040 1733 1041 1734 1042 1735 1043 1736 1044 1737 1045 1739 1046 1740 1047 1747 1037 1750 909 1756 0", {"rules.rivet", 0, "look.rivet", 175, "collector.rivet", 221, "auction.rivet", 286, "hall.rivet", 628, "screen.rivet", 831, "main.rivet", 1050}, debug.info(1, "l") - 14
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

local function rivet_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end

	return out
end

local rivet_row: (any, () -> ()) -> () = nil :: any

local function rivet_rows(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local rows = {}

	local function clear(r)
		for _, stop in r.inner do
			stop()
		end

		for _, child in r.made do
			child:Destroy()
		end
	end

	local function run()
		local old, new, taken, known = rows, {}, {}, {}

		for _, child in owner:GetChildren() do
			known[child] = true
		end

		local function row(item: any, make: () -> ())
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end

			for i, r in old do
				if not taken[i] and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end

			r = { item = rivet_copy(item, 0), made = {}, inner = {} }
			local outer = rivet_scope
			rivet_scope = r.inner
			local ok, err = pcall(make)
			rivet_scope = outer

			if not ok then
				error(err, 0)
			end

			for _, child in owner:GetChildren() do
				if not known[child] then
					known[child] = true
					table.insert(r.made, child)
				end
			end

			table.insert(new, r)
		end

		local outer = rivet_row
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row = outer
		rows = new

		for i, r in old do
			if not taken[i] then
				clear(r)
			end
		end

		if not ok then
			error(err, 0)
		end
	end

	local function stop()
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, owner)
end

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- lot
	rivet_set(), -- sales
	rivet_set(), -- board
	rivet_set(), -- Collector.coins
	rivet_set(), -- Collector.owned
	rivet_set(), -- Lot.bid
	rivet_set(), -- Lot.leader
	rivet_set(), -- Lot.seconds
	rivet_set(), -- Lot.stage
	rivet_set(), -- the items of every [Row]
	rivet_set(), -- the items of every [Sale]
	rivet_set(), -- the entries of every [Curio: int]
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

local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Open = table.freeze({"Open"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_bid = rivet_remotes:WaitForChild("bid")
local remote_synced_lot = rivet_remotes:WaitForChild("synced_lot")
local remote_synced_sales = rivet_remotes:WaitForChild("synced_sales")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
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

	local cases_Curio = {Teacup = 0, Pocketwatch = 1, Snowglobe = 2, Compass = 3, MusicBox = 4, Telescope = 5, Hourglass = 6, Globe = 7, Lantern = 8, Astrolabe = 9, Crown = 10, DragonEgg = 11}
	local names_Curio = {"Teacup", "Pocketwatch", "Snowglobe", "Compass", "MusicBox", "Telescope", "Hourglass", "Globe", "Lantern", "Astrolabe", "Crown", "DragonEgg"}
	local names_Stage = {"Waiting", "Open", "Sold", "Unsold"}

	function rivet_pack.bid(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_unpack.synced_lot(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1
			v1, at = readint(b, at, len)
			local v2 = names_Curio[buffer.readu8(b, at) + 1]
			local c4 = names_Stage[buffer.readu8(b, at + 1) + 1]
			at += 2
			local v3

			if c4 == "Waiting" then
				v3 = Stage_Waiting
			elseif c4 == "Open" then
				v3 = Stage_Open
			elseif c4 == "Sold" then
				local n6
				n6, at = readuint(b, at, len)
				local v5 = buffer.readstring(b, at, n6)
				at += n6
				local v7
				v7, at = readint(b, at, len)
				v3 = {"Sold", v5, v7}
			else
				v3 = {"Unsold"}
			end

			local v8
			v8, at = readint(b, at, len)
			local v9
			local t10 = buffer.readu8(b, at)
			at += 1

			if t10 == 1 then
				local n12
				n12, at = readuint(b, at, len)
				local v11 = buffer.readstring(b, at, n12)
				at += n12
				v9 = v11
			end

			local v13
			v13, at = readint(b, at, len)
			a1 = {number = v1, curio = v2, stage = v3, bid = v8, leader = v9, seconds = v13}
		end

		return a1
	end

	@native function rivet_unpack.synced_sales(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local v5 = names_Curio[buffer.readu8(b, at) + 1]
				local v6
				local t7 = buffer.readu8(b, at + 1)
				at += 2

				if t7 == 1 then
					local n9
					n9, at = readuint(b, at, len)
					local v8 = buffer.readstring(b, at, n9)
					at += n9
					v6 = v8
				end

				local v10
				v10, at = readint(b, at, len)
				v3 = {number = v4, curio = v5, to = v6, price = v10}
			end

			a1[i2] = v3
		end

		return a1
	end

	@native function rivet_unpack.synced_board(b, x)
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
				local v7
				v7, at = readint(b, at, len)
				v3 = {name = v4, worth = v6, count = v7}
			end

			a1[i2] = v3
		end

		return a1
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

		rivet_show(table.unpack(shows))
	end)

	return mine
end

local Collector = rivet_mine("Collector", function()
	return {coins = 200, owned = {}, bought = 0, paid = 0}
end, {
	{"coins", "int", nil},
	{"owned", {key = {cases = {Teacup = true, Pocketwatch = true, Snowglobe = true, Compass = true, MusicBox = true, Telescope = true, Hourglass = true, Globe = true, Lantern = true, Astrolabe = true, Crown = true, DragonEgg = true}}, map = "int"}, nil},
	{"bought", "int", nil},
	{"paid", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[13])

local function curio_name(curio: string)
	if curio == "Teacup" then
		return "Porcelain teacup"
	elseif curio == "Pocketwatch" then
		return "Brass pocketwatch"
	elseif curio == "Snowglobe" then
		return "Snowglobe"
	elseif curio == "Compass" then
		return "Ship's compass"
	elseif curio == "MusicBox" then
		return "Music box"
	elseif curio == "Telescope" then
		return "Telescope"
	elseif curio == "Hourglass" then
		return "Hourglass"
	elseif curio == "Globe" then
		return "Old globe"
	elseif curio == "Lantern" then
		return "Storm lantern"
	elseif curio == "Astrolabe" then
		return "Astrolabe"
	elseif curio == "Crown" then
		return "Jewelled crown"
	else
		return "Dragon egg"
	end
end

@native local function worth(curio: string)
	if curio == "Teacup" then
		return 40
	elseif curio == "Pocketwatch" then
		return 60
	elseif curio == "Snowglobe" then
		return 80
	elseif curio == "Compass" then
		return 90
	elseif curio == "MusicBox" then
		return 140
	elseif curio == "Telescope" then
		return 180
	elseif curio == "Hourglass" then
		return 220
	elseif curio == "Globe" then
		return 260
	elseif curio == "Lantern" then
		return 320
	elseif curio == "Astrolabe" then
		return 500
	elseif curio == "Crown" then
		return 700
	else
		return 1000
	end
end

local function rarity(curio: string)
	local w: number = worth(curio)
	return if w >= 500 then "Legendary" else if w >= 140 then "Rare" else "Common"
end

local function opening(curio: string)
	return worth(curio) // 40 * 10
end

local function next_bid(bid_: number, curio: string, raise: number)
	return math.max(bid_, opening(curio) - 10) + raise
end

@native local function collection_worth(owned: {any})
	local total: number = 0

	for curio: string, count: number in owned do
		total = total + worth(curio) * count
	end

	return total
end

local function title(total: number)
	return if total >= 5000 then "Curator" else if total >= 1500 then "Connoisseur" else if total >= 300 then "Collector" else "Browser"
end

local PANEL: Color3 = Color3.fromRGB(28, 24, 26)
local LIGHT: Color3 = Color3.fromRGB(244, 236, 220)
local GOLD: Color3 = Color3.fromRGB(250, 210, 100)
local GREEN: Color3 = Color3.fromRGB(70, 150, 80)
local DIM: Color3 = Color3.fromRGB(150, 140, 130)

local function rarity_color(curio: string)
	local _1 = rarity(curio)

	if _1 == "Common" then
		return LIGHT
	elseif _1 == "Rare" then
		return Color3.fromRGB(110, 170, 255)
	else
		return Color3.fromRGB(255, 150, 60)
	end
end

local function rarity_name(r: string)
	if r == "Common" then
		return "Common"
	elseif r == "Rare" then
		return "Rare"
	else
		return "Legendary"
	end
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at collector.rivet:19", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local lot: {any} = {number = 0, curio = "Teacup", stage = Stage_Waiting, bid = 0, leader = nil, seconds = 0}

local function synced_lot(value: {any})
	lot = value
	rivet_show(rivet_shows[2])
end

remote_synced_lot.OnClientEvent:Connect(rivet_thread("remote `synced_lot`", function(...)
	synced_lot(rivet_unpack.synced_lot(...))
end, true))

local sales: {any} = {}

local function synced_sales(value: {any})
	sales = value
	rivet_show(rivet_shows[3])
end

remote_synced_sales.OnClientEvent:Connect(rivet_thread("remote `synced_sales`", function(...)
	synced_sales(rivet_unpack.synced_sales(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[4])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local function headline()
	local _2 = lot.stage
	local _3 = _2[1]

	if _3 == "Waiting" then
		return "Waiting for collectors"
	elseif _3 == "Open" then
		return `Lot {lot.number}: {curio_name(lot.curio)}`
	elseif _3 == "Sold" then
		local to, price = _2[2], _2[3]
		return `Sold to {to} for {price}!`
	else
		return `No sale: the {curio_name(lot.curio)} goes back`
	end
end

local function bid_text()
	if lot.stage ~= Stage_Open then
		return ""
	end

	local leader: string = lot.leader

	if leader == nil then
		return `Opening at {opening(lot.curio)}`
	end

	return `{lot.bid} coins, {leader}`
end

local function clock_text()
	if lot.stage ~= Stage_Open then
		return ""
	end

	local lot_seconds: number = lot.seconds

	if lot_seconds == 3 then
		return "Going once..."
	elseif lot_seconds == 2 then
		return "Going twice..."
	elseif lot_seconds == 1 then
		return "Last call!"
	else
		return `{lot_seconds} s`
	end
end

local function mine(name: string?)
	local _4
	local it_ = Players.LocalPlayer

	if it_ ~= nil then
		_4 = it_.DisplayName
	else
		_4 = nil
	end

	return name == _4
end

local function bid_button(raise: number, x: number)
	local button = Instance.new("TextButton")

	local function _5()
		return `Bid {next_bid(lot.bid, lot.curio, raise)}`
	end

	rivet_follow(button, "Text", _5, rivet_shows[2], rivet_shows[7])

	local function _6()
		return lot.stage == Stage_Open
	end

	rivet_follow(button, "Visible", _6, rivet_shows[2], rivet_shows[10])
	button.Position = UDim2.new(0.5, x, 0, 152)
	button.Size = UDim2.new(0, 120, 0, 40)

	local function _7()
		return if Collector.record.coins >= next_bid(lot.bid, lot.curio, raise) and not mine(lot.leader) then GREEN else PANEL
	end

	rivet_follow(button, "BackgroundColor3", _7, rivet_shows[2], rivet_shows[5], rivet_shows[7], rivet_shows[8])
	button.BackgroundTransparency = 0.1
	button.TextColor3 = LIGHT
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _8 = Instance.new("UICorner")
			_8.CornerRadius = UDim.new(0, 8)
			_8.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:56", function()
		remote_bid:FireServer(rivet_pack.bid(raise))
	end, true))

	return button
end

local function sale_text(i: number)
	local _9 = sales
	local _10 = #sales + 1 - i
	local sale: {any} = _9[_10] or rivet_past_end(_9, _10)
	local who: string = sale.to

	if who == nil then
		return `Lot {sale.number}: {curio_name(sale.curio)}, unsold`
	end

	return `Lot {sale.number}: {curio_name(sale.curio)} to {who} for {sale.price}`
end

local function row_text(i: number)
	local row: {any} = board[i] or rivet_past_end(board, i)
	return `{i}. {row.name}   {row.worth}   ({row.count})`
end

do
	local function _11()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:76")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Gavel"
		screengui.ResetOnSpawn = false

		do
			do
				local _12 = Instance.new("TextLabel")

				local function _13()
					return `{Collector.record.coins} coins    worth {collection_worth(Collector.record.owned)}    {title(collection_worth(Collector.record.owned))}`
				end

				rivet_follow(_12, "Text", _13, rivet_shows[5], rivet_shows[6], rivet_shows[13])
				_12.Position = UDim2.new(0, 16, 0, 16)
				_12.Size = UDim2.new(0, 420, 0, 30)
				_12.BackgroundTransparency = 1
				_12.TextColor3 = GOLD
				_12.TextStrokeTransparency = 0.4
				_12.TextScaled = true
				_12.TextXAlignment = Enum.TextXAlignment.Left
				_12.Font = Enum.Font.BuilderSansBold
				_12.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0.5, -230, 0, 12)
			frame.Size = UDim2.new(0, 460, 0, 132)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.2

			do
				do
					local _14 = Instance.new("UICorner")
					_14.CornerRadius = UDim.new(0, 10)
					_14.Parent = frame
				end

				do
					local _15 = Instance.new("TextLabel")

					local function _16()
						return headline()
					end

					rivet_follow(_15, "Text", _16, rivet_shows[2], rivet_shows[10])
					_15.Position = UDim2.new(0, 12, 0, 8)
					_15.Size = UDim2.new(1, -24, 0, 34)
					_15.BackgroundTransparency = 1

					local function _17()
						return if lot.stage == Stage_Open then rarity_color(lot.curio) else LIGHT
					end

					rivet_follow(_15, "TextColor3", _17, rivet_shows[2], rivet_shows[10])
					_15.TextScaled = true
					_15.Font = Enum.Font.Fantasy
					_15.Parent = frame
				end

				do
					local _18 = Instance.new("TextLabel")

					local function _19()
						if lot.stage == Stage_Open then
							local lot_curio: string = lot.curio
							return `{rarity_name(rarity(lot_curio))}, the catalogue says {worth(lot_curio)}`
						else
							return ""
						end
					end

					rivet_follow(_18, "Text", _19, rivet_shows[2], rivet_shows[10])
					_18.Position = UDim2.new(0, 12, 0, 44)
					_18.Size = UDim2.new(1, -24, 0, 20)
					_18.BackgroundTransparency = 1
					_18.TextColor3 = DIM
					_18.TextScaled = true
					_18.Parent = frame
				end

				do
					local _20 = Instance.new("TextLabel")

					local function _21()
						return bid_text()
					end

					rivet_follow(_20, "Text", _21, rivet_shows[2], rivet_shows[7], rivet_shows[8], rivet_shows[10])
					_20.Position = UDim2.new(0, 12, 0, 70)
					_20.Size = UDim2.new(0.7, -12, 0, 50)
					_20.BackgroundTransparency = 1

					local function _22()
						return if mine(lot.leader) then GREEN else GOLD
					end

					rivet_follow(_20, "TextColor3", _22, rivet_shows[2], rivet_shows[8])
					_20.TextScaled = true
					_20.TextXAlignment = Enum.TextXAlignment.Left
					_20.Font = Enum.Font.BuilderSansBold
					_20.Parent = frame
				end

				do
					local _23 = Instance.new("TextLabel")

					local function _24()
						return clock_text()
					end

					rivet_follow(_23, "Text", _24, rivet_shows[2], rivet_shows[9], rivet_shows[10])
					_23.Position = UDim2.new(0.7, 0, 0, 70)
					_23.Size = UDim2.new(0.3, -12, 0, 50)
					_23.BackgroundTransparency = 1

					local function _25()
						return if lot.seconds <= 3 then Color3.fromRGB(255, 110, 90) else LIGHT
					end

					rivet_follow(_23, "TextColor3", _25, rivet_shows[2], rivet_shows[9])
					_23.TextScaled = true
					_23.TextXAlignment = Enum.TextXAlignment.Right
					_23.Parent = frame
				end
			end

			frame.Parent = screengui
			bid_button(10, -190).Parent = screengui
			bid_button(50, -60).Parent = screengui
			bid_button(100, 70).Parent = screengui
			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(1, -276, 0, 16)
			frame_.Size = UDim2.new(0, 260, 0, 220)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.35

			do
				do
					local _26 = Instance.new("UICorner")
					_26.CornerRadius = UDim.new(0, 8)
					_26.Parent = frame_
				end

				do
					local _27 = Instance.new("UIListLayout")
					_27.Padding = UDim.new(0, 2)
					_27.Parent = frame_
				end

				do
					local _28 = Instance.new("TextLabel")
					_28.Text = "Collections"
					_28.Size = UDim2.new(1, 0, 0, 26)
					_28.BackgroundTransparency = 1
					_28.TextColor3 = GOLD
					_28.TextScaled = true
					_28.Font = Enum.Font.Fantasy
					_28.Parent = frame_
				end

				@native local function _29()
					for i = 1, math.min(#board, 8) do
						rivet_row(i, function()
							do
								local _30 = Instance.new("TextLabel")

								local function _31()
									return row_text(i)
								end

								rivet_follow(_30, "Text", _31, rivet_shows[4], rivet_shows[11])
								_30.LayoutOrder = i
								_30.Size = UDim2.new(1, -12, 0, 22)
								_30.BackgroundTransparency = 1

								local function _32()
									return if mine((board[i] or rivet_past_end(board, i)).name) then GREEN else LIGHT
								end

								rivet_follow(_30, "TextColor3", _32, rivet_shows[4], rivet_shows[11])
								_30.TextScaled = true
								_30.TextXAlignment = Enum.TextXAlignment.Left
								_30.Parent = frame_
							end
						end)
					end
				end

				rivet_rows(frame_, _29, rivet_shows[4], rivet_shows[11])
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")
			frame__.Position = UDim2.new(0, 16, 1, -190)
			frame__.Size = UDim2.new(0, 380, 0, 150)
			frame__.BackgroundTransparency = 1

			do
				do
					local _33 = Instance.new("UIListLayout")
					_33.Padding = UDim.new(0, 2)
					_33.Parent = frame__
				end

				@native local function _34()
					for i = 1, #sales do
						rivet_row(i, function()
							do
								local _35 = Instance.new("TextLabel")

								local function _36()
									return sale_text(i)
								end

								rivet_follow(_35, "Text", _36, rivet_shows[3], rivet_shows[12])
								_35.LayoutOrder = i
								_35.Size = UDim2.new(1, 0, 0, 22)
								_35.BackgroundTransparency = 1
								_35.TextColor3 = LIGHT
								_35.TextStrokeTransparency = 0.5
								_35.TextScaled = true
								_35.TextXAlignment = Enum.TextXAlignment.Left
								_35.Parent = frame__
							end
						end)
					end
				end

				rivet_rows(frame__, _34, rivet_shows[3], rivet_shows[12])
			end

			frame__.Parent = screengui

			do
				local _37 = Instance.new("TextLabel")
				_37.Text = "Bid with the buttons. Old Marrow bids too, up to what a curio is worth to him."
				_37.Position = UDim2.new(0.5, -300, 1, -34)
				_37.Size = UDim2.new(0, 600, 0, 20)
				_37.BackgroundTransparency = 1
				_37.TextColor3 = LIGHT
				_37.TextStrokeTransparency = 0.6
				_37.TextScaled = true
				_37.Parent = screengui
			end

			local textlabel = Instance.new("TextLabel")

			local function _38()
				return note
			end

			rivet_follow(textlabel, "Text", _38, rivet_shows[1])

			local function _39()
				return note ~= ""
			end

			rivet_follow(textlabel, "Visible", _39, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -240, 0, 204)
			textlabel.Size = UDim2.new(0, 480, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _40 = Instance.new("UICorner")
					_40.CornerRadius = UDim.new(0, 8)
					_40.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_11()
end

return nil
