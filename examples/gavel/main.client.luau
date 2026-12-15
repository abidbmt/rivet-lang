--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1231 277 1240 30 1241 45 1242 46 1243 45 1244 47 1245 45 1246 48 1247 45 1248 49 1249 45 1250 50 1251 45 1252 51 1253 45 1254 52 1255 45 1256 53 1257 45 1258 54 1259 45 1260 55 1261 45 1262 56 1263 45 1264 57 1265 45 1266 30 1269 63 1270 64 1271 63 1272 65 1273 63 1274 66 1275 63 1276 67 1277 63 1278 68 1279 63 1280 69 1281 63 1282 70 1283 63 1284 71 1285 63 1286 72 1287 63 1288 73 1289 63 1290 74 1291 63 1292 75 1293 63 1294 30 1296 92 1297 93 1298 94 1299 93 1301 107 1302 108 1303 107 1305 112 1306 113 1307 112 1309 122 1310 123 1312 125 1313 126 1316 129 1317 126 1319 132 1320 133 1321 132 1323 190 1324 191 1325 192 1326 193 1327 194 1329 196 1330 197 1333 198 1334 197 1335 199 1336 197 1337 200 1338 197 1339 196 1341 204 1342 205 1343 206 1344 205 1345 207 1346 205 1347 208 1348 205 1349 204 1351 237 1352 238 1354 240 1355 241 1357 242 1358 243 1360 245 1361 246 1362 247 1368 240 1369 376 1380 377 1391 378 1402 887 1403 888 1407 889 1408 888 1409 890 1410 888 1412 891 1413 888 1414 892 1415 888 1416 887 1418 896 1419 897 1420 898 1423 901 1429 902 1430 901 1432 905 1433 906 1434 907 1437 910 1440 911 1441 910 1442 912 1443 910 1444 913 1445 910 1446 914 1447 910 1450 918 1451 919 1452 918 1454 922 1455 923 1457 924 1463 925 1468 926 1469 927 1471 928 1480 929 1481 930 1482 931 1483 932 1485 933 1486 934 1493 937 1494 938 1497 941 1498 938 1500 944 1501 945 1504 946 1510 947 1511 946 1513 950 1514 951 1515 952 1516 951 1518 955 1519 956 1520 957 1521 958 1522 959 1523 960 1525 961 1526 962 1532 964 1535 965 1540 966 1541 967 1542 968 1544 969 1553 970 1554 971 1555 964 1558 974 1561 975 1571 976 1572 977 1573 978 1574 979 1575 980 1576 974 1579 983 1582 984 1587 985 1588 986 1589 987 1591 988 1600 989 1601 990 1602 991 1603 983 1606 994 1609 995 1614 996 1615 997 1616 998 1618 999 1627 1000 1628 1001 1629 994 1633 956 1634 994 1636 1006 1638 1007 1639 1008 1645 1010 1650 1011 1653 1012 1658 1013 1659 1014 1660 1015 1661 1016 1662 1017 1663 1018 1664 1019 1665 1020 1666 1011 1669 1023 1670 1025 1671 1026 1672 1027 1673 1029 1674 1030 1675 1031 1676 1032 1677 1033 1679 1034 1680 1035 1686 1036 1692 1038 1694 1039 1695 1040 1696 1041 1697 1042 1698 1043 1699 1044 1700 1038 1703 1047 1705 1048 1708 1049 1713 1050 1714 1051 1715 1052 1717 1053 1726 1054 1727 1055 1728 1048 1741 1029 1742 1060 1743 1061 1744 1062 1745 1063 1747 1064 1748 1065 1754 1067 1756 1068 1759 1069 1764 1070 1765 1071 1766 1072 1767 1073 1768 1074 1769 1075 1770 1076 1771 1068 1784 1060 1786 1081 1788 1082 1789 1083 1790 1084 1791 1085 1792 1086 1793 1087 1794 1088 1795 1081 1798 1091 1802 1092 1808 1093 1813 1094 1814 1095 1815 1096 1816 1097 1817 1098 1818 1099 1820 1100 1821 1101 1828 1091 1831 1010 1837 0", {"rivet/random.rivet", 0, "rules.rivet", 25, "look.rivet", 182, "rivet/note.rivet", 236, "rivet/prelude.rivet", 250, "collector.rivet", 272, "rivet/round.rivet", 317, "auction.rivet", 336, "hall.rivet", 677, "screen.rivet", 880, "main.rivet", 1119}, debug.info(1, "l") - 14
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

local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

local function rivet_made(row: { any }, instance: Instance)
	if row[3] == false then
		row[3] = instance
	elseif row[4] == false then
		row[4] = { instance }
	else
		table.insert(row[4], instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
	local rows = {}

	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent

			if at == nil or at == owner then
				return
			end
		end

		child:Destroy()
	end

	local function clear(r, gone: boolean?)
		for i = size + 1, #r do
			r[i]()
		end

		local made = r[3]

		if made then
			drop(made, gone)
		end

		local more = r[4]

		if more then
			for _, child in more do
				drop(child, gone)
			end
		end
	end

	-- Whether a row was made for an item the same as this one.
	local function same(r, item: any): boolean
		if fields == nil then
			return rivet_same(r[1], item)
		end

		for j, field in fields do
			if r[4 + j] ~= item[field] then
				return false
			end
		end

		return true
	end

	local function all()
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local where = if place == nil then false else place
			local r = old[at]

			if r ~= nil and not taken[at] and r[2] == where and same(r, item) then
				taken[at] = true
			else
				r = nil

				for i, o in old do
					if not taken[i] and o[2] == where and same(o, item) then
						taken[i] = true
						r = o
						break
					end
				end

				if r == nil then
					r = table.create(size, false)

					if fields ~= nil then
						for j, field in fields do
							r[4 + j] = item[field]
						end
					else
						r[1] = if flat then table.clone(item) else rivet_copy(item, 0)
					end

					r[2] = where
					local outer = rivet_scope
					rivet_scope = r
					make(item, r, place)
					rivet_scope = outer

					if known ~= nil then
						for _, child in owner:GetChildren() do
							if not known[child] then
								known[child] = true
								rivet_made(r, child)
							end
						end
					end
				end
			end

			new[at] = r
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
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

	local run = all

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	all()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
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
			local v2 = buffer.readu8(b, at)
			local c4 = buffer.readu8(b, at + 1)
			at += 2
			local v3

			if c4 == 0 then
				v3 = Stage_Waiting
			elseif c4 == 1 then
				v3 = Stage_Open
			elseif c4 == 2 then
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
				local v5 = buffer.readu8(b, at)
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

local Collector = rivet_mine("Collector", function()
	return {coins = 200, owned = {}, bought = 0, paid = 0}
end, {
	{"coins", "int", nil},
	{"owned", {key = {cases = {"Teacup", "Pocketwatch", "Snowglobe", "Compass", "MusicBox", "Telescope", "Hourglass", "Globe", "Lantern", "Astrolabe", "Crown", "DragonEgg"}}, map = "int"}, nil},
	{"bought", "int", nil},
	{"paid", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[13])

local function Curio_name(self: number)
	if self == 0 then
		return "Porcelain teacup"
	elseif self == 1 then
		return "Brass pocketwatch"
	elseif self == 2 then
		return "Snowglobe"
	elseif self == 3 then
		return "Ship's compass"
	elseif self == 4 then
		return "Music box"
	elseif self == 5 then
		return "Telescope"
	elseif self == 6 then
		return "Hourglass"
	elseif self == 7 then
		return "Old globe"
	elseif self == 8 then
		return "Storm lantern"
	elseif self == 9 then
		return "Astrolabe"
	elseif self == 10 then
		return "Jewelled crown"
	else
		return "Dragon egg"
	end
end

@native local function Curio_worth(self: number)
	if self == 0 then
		return 40
	elseif self == 1 then
		return 60
	elseif self == 2 then
		return 80
	elseif self == 3 then
		return 90
	elseif self == 4 then
		return 140
	elseif self == 5 then
		return 180
	elseif self == 6 then
		return 220
	elseif self == 7 then
		return 260
	elseif self == 8 then
		return 320
	elseif self == 9 then
		return 500
	elseif self == 10 then
		return 700
	else
		return 1000
	end
end

local function rarity(curio: number)
	local w: number = Curio_worth(curio)
	return if w >= 500 then 2 else if w >= 140 then 1 else 0
end

local function opening(curio: number)
	return Curio_worth(curio) // 40 * 10
end

local function next_bid(bid_: number, curio: number, raise: number)
	return math.max(bid_, opening(curio) - 10) + raise
end

@native local function collection_worth(owned: {any})
	local total: number = 0

	for curio: number, count: number in owned do
		total = total + Curio_worth(curio) * count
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

local function rarity_color(curio: number)
	local _1 = rarity(curio)

	if _1 == 0 then
		return LIGHT
	elseif _1 == 1 then
		return Color3.fromRGB(110, 170, 255)
	else
		return Color3.fromRGB(255, 150, 60)
	end
end

local function rarity_name(r: number)
	if r == 0 then
		return "Common"
	elseif r == 1 then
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

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local lot: {any} = {number = 0, curio = 0, stage = Stage_Waiting, bid = 0, leader = nil, seconds = 0}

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
		return `Lot {lot.number}: {Curio_name(lot.curio)}`
	elseif _3 == "Sold" then
		local to, price = _2[2], _2[3]
		return `Sold to {to} for {price}!`
	else
		return "No sale: the " .. Curio_name(lot.curio) .. " goes back"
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
	return name == (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).DisplayName
end

local function bid_button(raise: number, x: number)
	local button = Instance.new("TextButton")

	local function _4()
		button.Text = `Bid {next_bid(lot.bid, lot.curio, raise)}`
	end

	rivet_follow(button, _4, rivet_shows[2], rivet_shows[7])

	local function _5()
		button.Visible = lot.stage == Stage_Open
	end

	rivet_follow(button, _5, rivet_shows[2], rivet_shows[10])
	button.Position = UDim2.new(0.5, x, 0, 152)
	button.Size = UDim2.new(0, 120, 0, 40)

	local function _6()
		if Collector.record.coins >= next_bid(lot.bid, lot.curio, raise) and not mine(lot.leader) then
			button.BackgroundColor3 = GREEN
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _6, rivet_shows[2], rivet_shows[5], rivet_shows[7], rivet_shows[8])
	button.BackgroundTransparency = 0.1
	button.TextColor3 = LIGHT
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _7 = Instance.new("UICorner")
			_7.CornerRadius = UDim.new(0, 8)
			_7.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:57", function()
		remote_bid:FireServer(rivet_pack.bid(raise))
	end, true))

	return button
end

local function sale_text(i: number)
	local _8 = sales
	local _9 = #sales + 1 - i
	local sale: {any} = _8[_9] or rivet_past_end(_8, _9)
	local who: string = sale.to

	if who == nil then
		return `Lot {sale.number}: {Curio_name(sale.curio)}, unsold`
	end

	return `Lot {sale.number}: {Curio_name(sale.curio)} to {who} for {sale.price}`
end

local function row_text(i: number)
	local row: {any} = board[i] or rivet_past_end(board, i)
	return `{i}. {row.name}   {row.worth}   ({row.count})`
end

local function lot_panel()
	local frame = Instance.new("Frame")
	frame.Position = UDim2.new(0.5, -230, 0, 12)
	frame.Size = UDim2.new(0, 460, 0, 132)
	frame.BackgroundColor3 = PANEL
	frame.BackgroundTransparency = 0.2

	do
		do
			local _10 = Instance.new("UICorner")
			_10.CornerRadius = UDim.new(0, 10)
			_10.Parent = frame
		end

		do
			local _11 = Instance.new("TextLabel")

			local function _12()
				_11.Text = headline()
			end

			rivet_follow(_11, _12, rivet_shows[2], rivet_shows[10])
			_11.Position = UDim2.new(0, 12, 0, 8)
			_11.Size = UDim2.new(1, -24, 0, 34)
			_11.BackgroundTransparency = 1

			local function _13()
				if lot.stage == Stage_Open then
					_11.TextColor3 = rarity_color(lot.curio)
				else
					_11.TextColor3 = LIGHT
				end
			end

			rivet_follow(_11, _13, rivet_shows[2], rivet_shows[10])
			_11.TextScaled = true
			_11.Font = Enum.Font.Fantasy
			_11.Parent = frame
		end

		do
			local _14 = Instance.new("TextLabel")

			local function _15()
				if lot.stage == Stage_Open then
					local lot_curio_: number = lot.curio
					_14.Text = `{rarity_name(rarity(lot_curio_))}, the catalogue says {Curio_worth(lot_curio_)}`
				else
					_14.Text = ""
				end
			end

			rivet_follow(_14, _15, rivet_shows[2], rivet_shows[10])
			_14.Position = UDim2.new(0, 12, 0, 44)
			_14.Size = UDim2.new(1, -24, 0, 20)
			_14.BackgroundTransparency = 1
			_14.TextColor3 = DIM
			_14.TextScaled = true
			_14.Parent = frame
		end

		do
			local _16 = Instance.new("TextLabel")

			local function _17()
				_16.Text = bid_text()
			end

			rivet_follow(_16, _17, rivet_shows[2], rivet_shows[7], rivet_shows[8], rivet_shows[10])
			_16.Position = UDim2.new(0, 12, 0, 70)
			_16.Size = UDim2.new(0.7, -12, 0, 50)
			_16.BackgroundTransparency = 1

			local function _18()
				if mine(lot.leader) then
					_16.TextColor3 = GREEN
				else
					_16.TextColor3 = GOLD
				end
			end

			rivet_follow(_16, _18, rivet_shows[2], rivet_shows[8])
			_16.TextScaled = true
			_16.TextXAlignment = Enum.TextXAlignment.Left
			_16.Font = Enum.Font.BuilderSansBold
			_16.Parent = frame
		end

		do
			local _19 = Instance.new("TextLabel")

			local function _20()
				_19.Text = clock_text()
			end

			rivet_follow(_19, _20, rivet_shows[2], rivet_shows[9], rivet_shows[10])
			_19.Position = UDim2.new(0.7, 0, 0, 70)
			_19.Size = UDim2.new(0.3, -12, 0, 50)
			_19.BackgroundTransparency = 1

			local function _21()
				if lot.seconds <= 3 then
					_19.TextColor3 = Color3.fromRGB(255, 110, 90)
				else
					_19.TextColor3 = LIGHT
				end
			end

			rivet_follow(_19, _21, rivet_shows[2], rivet_shows[9])
			_19.TextScaled = true
			_19.TextXAlignment = Enum.TextXAlignment.Right
			_19.Parent = frame
		end
	end

	return frame
end

do
	local function _22()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:128")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Gavel"
		screengui.ResetOnSpawn = false

		do
			do
				local _23 = Instance.new("TextLabel")

				local function _24()
					_23.Text = `{Collector.record.coins} coins    worth {collection_worth(Collector.record.owned)}    {title(collection_worth(Collector.record.owned))}`
				end

				rivet_follow(_23, _24, rivet_shows[5], rivet_shows[6], rivet_shows[13])
				_23.Position = UDim2.new(0, 16, 0, 16)
				_23.Size = UDim2.new(0, 420, 0, 30)
				_23.BackgroundTransparency = 1
				_23.TextColor3 = GOLD
				_23.TextStrokeTransparency = 0.4
				_23.TextScaled = true
				_23.TextXAlignment = Enum.TextXAlignment.Left
				_23.Font = Enum.Font.BuilderSansBold
				_23.Parent = screengui
			end

			lot_panel().Parent = screengui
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
					local _25 = Instance.new("UICorner")
					_25.CornerRadius = UDim.new(0, 8)
					_25.Parent = frame_
				end

				do
					local _26 = Instance.new("UIListLayout")
					_26.Padding = UDim.new(0, 2)
					_26.Parent = frame_
				end

				do
					local _27 = Instance.new("TextLabel")
					_27.Text = "Collections"
					_27.Size = UDim2.new(1, 0, 0, 26)
					_27.BackgroundTransparency = 1
					_27.TextColor3 = GOLD
					_27.TextScaled = true
					_27.Font = Enum.Font.Fantasy
					_27.Parent = frame_
				end

				@native local function _28()
					local function _29(i: number, _30)
						do
							local _31 = Instance.new("TextLabel")

							local function _32()
								_31.Text = row_text(i)
							end

							rivet_follow(_31, _32, rivet_shows[4], rivet_shows[11])
							_31.LayoutOrder = i
							_31.Size = UDim2.new(1, -12, 0, 22)
							_31.BackgroundTransparency = 1

							local function _33()
								if mine((board[i] or rivet_past_end(board, i)).name) then
									_31.TextColor3 = GREEN
								else
									_31.TextColor3 = LIGHT
								end
							end

							rivet_follow(_31, _33, rivet_shows[4], rivet_shows[11])
							_31.TextScaled = true
							_31.TextXAlignment = Enum.TextXAlignment.Left
							_31.Parent = frame_
							rivet_made(_30, _31)
						end
					end

					for i = 1, math.min(#board, 8) do
						rivet_row(i, _29)
					end
				end

				rivet_rows(frame_, _28, true, "deep", 4, rivet_shows[4], rivet_shows[11])
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")
			frame__.Position = UDim2.new(0, 16, 1, -190)
			frame__.Size = UDim2.new(0, 380, 0, 150)
			frame__.BackgroundTransparency = 1

			do
				do
					local _34 = Instance.new("UIListLayout")
					_34.Padding = UDim.new(0, 2)
					_34.Parent = frame__
				end

				@native local function _35()
					local function _36(i: number, _37)
						do
							local _38 = Instance.new("TextLabel")

							local function _39()
								_38.Text = sale_text(i)
							end

							rivet_follow(_38, _39, rivet_shows[3], rivet_shows[12])
							_38.LayoutOrder = i
							_38.Size = UDim2.new(1, 0, 0, 22)
							_38.BackgroundTransparency = 1
							_38.TextColor3 = LIGHT
							_38.TextStrokeTransparency = 0.5
							_38.TextScaled = true
							_38.TextXAlignment = Enum.TextXAlignment.Left
							_38.Parent = frame__
							rivet_made(_37, _38)
						end
					end

					for i = 1, #sales do
						rivet_row(i, _36)
					end
				end

				rivet_rows(frame__, _35, true, "deep", 4, rivet_shows[3], rivet_shows[12])
			end

			frame__.Parent = screengui

			do
				local _40 = Instance.new("TextLabel")
				_40.Text = "Bid with the buttons. Old Marrow bids too, up to what a curio is worth to him."
				_40.Position = UDim2.new(0.5, -300, 1, -34)
				_40.Size = UDim2.new(0, 600, 0, 20)
				_40.BackgroundTransparency = 1
				_40.TextColor3 = LIGHT
				_40.TextStrokeTransparency = 0.6
				_40.TextScaled = true
				_40.Parent = screengui
			end

			local textlabel = Instance.new("TextLabel")
			textlabel.AutoLocalize = false
			textlabel.RichText = true

			local function _41()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _41, rivet_shows[1])

			local function _42()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _42, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -240, 0, 204)
			textlabel.Size = UDim2.new(0, 480, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _43 = Instance.new("UICorner")
					_43.CornerRadius = UDim.new(0, 8)
					_43.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_22()
end

return {
	["rules"] = {
		rarity = rarity,
		opening = opening,
		next_bid = next_bid,
		collection_worth = collection_worth,
		title = title,
		Curio = {
			Teacup = 0,
			Pocketwatch = 1,
			Snowglobe = 2,
			Compass = 3,
			MusicBox = 4,
			Telescope = 5,
			Hourglass = 6,
			Globe = 7,
			Lantern = 8,
			Astrolabe = 9,
			Crown = 10,
			DragonEgg = 11,
			name = Curio_name,
			worth = Curio_worth,
		},
		Rarity = {
			Common = 0,
			Rare = 1,
			Legendary = 2,
		},
	},
	["look"] = {
		rarity_color = rarity_color,
		rarity_name = rarity_name,
	},
	["collector"] = {},
	["auction"] = {},
	["hall"] = {},
}
