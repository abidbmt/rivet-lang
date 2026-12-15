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
	local map, files, shift = "1 0 1070 2 1078 118 1088 11 1089 12 1090 13 1091 14 1092 20 1094 23 1095 24 1096 23 1098 34 1099 40 1100 41 1101 40 1102 42 1103 40 1104 43 1105 40 1106 34 1109 48 1110 49 1111 48 1112 50 1113 48 1114 51 1115 48 1116 34 1119 57 1120 58 1121 57 1122 59 1123 57 1124 60 1125 57 1126 34 1128 66 1129 73 1133 74 1134 73 1136 75 1137 73 1138 76 1139 73 1140 77 1141 73 1142 66 1145 82 1149 83 1150 82 1152 84 1153 82 1154 85 1155 82 1156 86 1157 82 1158 66 1160 105 1161 106 1163 108 1164 109 1167 112 1168 109 1170 146 1171 147 1172 149 1175 150 1179 151 1182 152 1187 157 1188 152 1190 170 1191 171 1192 172 1193 171 1194 173 1195 171 1196 174 1197 171 1198 175 1199 171 1200 170 1202 212 1203 213 1205 215 1206 216 1208 217 1209 218 1211 220 1212 221 1213 222 1219 215 1220 436 1231 651 1232 652 1233 651 1235 661 1236 662 1237 663 1238 664 1241 665 1244 668 1247 665 1249 673 1250 674 1251 675 1254 674 1256 679 1257 680 1258 679 1260 689 1261 690 1262 691 1264 693 1265 694 1270 695 1271 694 1273 696 1274 694 1276 697 1277 694 1278 693 1280 701 1281 702 1286 703 1287 702 1289 704 1290 702 1292 705 1293 702 1294 701 1296 709 1297 710 1299 712 1300 713 1303 716 1304 717 1307 720 1308 717 1310 723 1311 724 1312 725 1315 726 1316 725 1318 729 1319 730 1320 731 1322 732 1325 735 1329 738 1330 739 1331 740 1332 741 1333 742 1334 743 1335 744 1336 745 1337 746 1339 747 1340 748 1347 739 1348 748 1350 752 1351 753 1353 755 1354 756 1357 758 1358 759 1363 763 1364 759 1366 766 1367 767 1369 769 1370 770 1373 773 1374 770 1376 776 1377 777 1378 778 1381 781 1382 778 1384 802 1398 784 1400 785 1401 786 1407 788 1412 789 1415 790 1420 791 1421 792 1422 793 1423 794 1424 795 1425 796 1426 797 1427 798 1428 789 1431 801 1433 802 1447 803 1448 804 1449 805 1450 806 1451 807 1452 808 1453 809 1454 801 1457 812 1458 813 1459 814 1460 815 1461 816 1463 817 1464 818 1470 820 1472 821 1473 822 1474 823 1475 824 1476 825 1477 826 1478 827 1479 828 1480 820 1483 831 1486 832 1491 833 1492 834 1493 835 1494 836 1495 837 1496 838 1497 831 1500 841 1503 842 1508 843 1509 844 1510 845 1511 846 1512 847 1513 848 1514 841 1517 851 1518 852 1519 853 1520 854 1521 855 1522 856 1523 857 1524 858 1525 859 1526 860 1527 861 1532 863 1533 864 1536 865 1539 868 1542 870 1543 871 1547 874 1550 876 1551 877 1555 880 1556 881 1557 882 1558 883 1559 884 1560 885 1561 886 1562 887 1563 888 1565 889 1566 890 1573 880 1574 893 1575 894 1576 895 1577 896 1578 897 1579 898 1580 899 1581 900 1583 901 1584 902 1591 893 1593 905 1594 906 1598 812 1599 910 1601 911 1607 912 1612 913 1613 914 1614 915 1615 916 1616 917 1617 918 1619 919 1620 920 1627 910 1630 788 1636 0", {"captain.rivet", 0, "look.rivet", 10, "rules.rivet", 31, "rivet/note.rivet", 211, "water.rivet", 225, "race.rivet", 423, "rivet/time.rivet", 649, "screen.rivet", 681, "main.rivet", 923}, debug.info(1, "l") - 14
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

local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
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

local rivet_clock: number? = nil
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

local rivet_ticking = false
local rivet_tick_gone: { () -> () } = {}

local function rivet_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
	local insts = list[1]
	local n = #insts + 1
	local handle: { number? } = { n }
	insts[n] = instance
	list[2][n] = last
	list[3][n] = handle

	for k = 1, select("#", ...) do
		list[k + 3][n] = (select(k, ...))
	end

	local function stop()
		if rivet_ticking then
			table.insert(rivet_tick_gone, stop)
			return
		end

		local at = handle[1]

		if at ~= nil then
			handle[1] = nil
			local m = #insts

			for _, column in list do
				column[at] = column[m]
				column[m] = nil
			end

			if at ~= m then
				list[3][at][1] = at
			end
		end
	end

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
	return handle
end

local rivet_tick_runs: { () -> () } = {}

local function rivet_tick_end()
	rivet_ticking = false

	if #rivet_tick_gone > 0 then
		local gone = rivet_tick_gone
		rivet_tick_gone = {}

		for _, stop in gone do
			stop()
		end
	end
end

-- A frame that stopped on an error ends its rows first.
@native local function rivet_tick_all(set: RivetSet)
	rivet_tick_end()
	rivet_ticking = true

	for i = 1, #rivet_tick_runs do
		rivet_tick_runs[i]()
	end

	rivet_tick_end()

	if #set.list > 0 then
		rivet_show(set)
	end
end

local rivet_ticks = { { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- stage
	rivet_set(), -- hull
	rivet_set(), -- fittings
	rivet_set(), -- Captain.coins
	rivet_set(), -- Captain.races
	rivet_set(), -- Captain.wins
	rivet_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[8]) rivet_clock = nil if not ok then error(message, 0) end end)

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

local Fitting_Lantern = table.freeze({"Lantern"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_launch = rivet_remotes:WaitForChild("launch")
local remote_synced_stage = rivet_remotes:WaitForChild("synced_stage")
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

	@native function rivet_pack.launch(a1)
		local at = 0

		if a1.name == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.name)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, a1.hull)
		at += 1
		local l1 = a1.fittings
		local n4 = #l1

		if at + 8 + n4 * 17 > room then
			grow(at + 8 + n4 * 17)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			local c5 = v3[1]
			buffer.writeu8(out, at, if c5 == "Sail" then 0 elseif c5 == "Oars" then 1 elseif c5 == "Flag" then 2 else 3)
			at += 1

			if c5 == "Sail" then
				at = int(at, v3[2])
			elseif c5 == "Oars" then
				at = int(at, v3[2])
			elseif c5 == "Flag" then
				local p6 = v3[2]
				buffer.writef32(out, at, p6.R)
				buffer.writef32(out, at + 4, p6.G)
				buffer.writef32(out, at + 8, p6.B)
				at += 12
			end
		end

		return taken(at)
	end

	function rivet_unpack.synced_stage(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			local v2
			v2, at = readint(b, at, len)
			local v3 = buffer.readf64(b, at)
			at += 8
			local v4
			v4, at = readint(b, at, len)
			a1 = {"Entries", v2, v3, v4}
		elseif c1 == 1 then
			local v5
			v5, at = readint(b, at, len)
			local v6 = buffer.readf64(b, at)
			at += 8
			local v7
			v7, at = readint(b, at, len)
			local v8
			v8, at = readint(b, at, len)
			a1 = {"Racing", v5, v6, v7, v8}
		else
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
			a1 = {"Finished", v9, v13}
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

local Captain = rivet_mine("Captain", function()
	return {coins = 60, races = 0, wins = 0}
end, {
	{"coins", "int", nil},
	{"races", "int", nil},
	{"wins", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7])

local function rivet_show_Hull(value: number)
	if value == 0 then
		return "Raft"
	elseif value == 1 then
		return "Sloop"
	else
		return "Clipper"
	end
end

local PANEL: Color3 = Color3.fromRGB(24, 34, 48)
local LIGHT: Color3 = Color3.fromRGB(236, 240, 244)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 118, 128)
local PICKED: Color3 = Color3.fromRGB(90, 170, 120)

local function flag_colors()
	return {Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 120, 220), Color3.fromRGB(240, 200, 60), Color3.fromRGB(60, 180, 90), Color3.fromRGB(150, 70, 200)}
end

local function Hull_slots(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 5
	else
		return 7
	end
end

local function Hull_cost(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 20
	else
		return 60
	end
end

local function Hull_speed(self: number)
	if self == 0 then
		return 2
	elseif self == 1 then
		return 3
	else
		return 4
	end
end

@native local function Fitting_name(self: {any})
	local _1 = self[1]

	if _1 == "Sail" then
		local height = self[2]
		return `Sail {height}`
	elseif _1 == "Oars" then
		local pairs = self[2]
		return `Oars {pairs}`
	elseif _1 == "Flag" then
		return "Flag"
	else
		return "Lantern"
	end
end

@native local function Fitting_cost(self: {any})
	local _2 = self[1]

	if _2 == "Sail" then
		local height = self[2]
		return 8 * height
	elseif _2 == "Oars" then
		local pairs = self[2]
		return 12 * pairs
	elseif _2 == "Flag" then
		return 3
	else
		return 5
	end
end

@native local function cost(design: {any})
	local sum: number = Hull_cost(design.hull)

	for _, fitting: {any} in design.fittings do
		sum = sum + Fitting_cost(fitting)
	end

	return sum
end

@native local function speed(design: {any}, wind: number)
	local push: number = Hull_speed(design.hull)
	local design_fittings_: {any} = design.fittings

	for _, fitting: {any} in design_fittings_ do
		local _3 = fitting[1]

		if _3 == "Sail" then
			local height = fitting[2]
			push += 1.5 * height * wind
		elseif _3 == "Oars" then
			local pairs = fitting[2]
			push += 2.5 * pairs
		else
		end
	end

	return push / (1 + 0.1 * #design_fittings_)
end

@native local function wind_name(wind: number)
	if wind == 0 then
		return "Calm"
	elseif wind == 1 then
		return "Light wind"
	elseif wind == 2 then
		return "Fresh wind"
	else
		return "Gale"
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
local stage: {any} = {"Entries", 1, (rivet_clock or workspace:GetServerTimeNow()), 0}

local function synced_stage(value: {any})
	stage = value
	rivet_show(rivet_shows[2])
end

remote_synced_stage.OnClientEvent:Connect(rivet_thread("remote `synced_stage`", function(...)
	synced_stage(rivet_unpack.synced_stage(...))
end, true))

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _4 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _4 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _4
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _5 = math.floor(math.max(seconds, 0) + 1e-6)
	if _5 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_5)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _6 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _6 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_6 / scale, places)
end

@native local function clock_since(start: number, places: number)
	return clock((rivet_clock or workspace:GetServerTimeNow()) - start, places)
end

local hull: number = 1
local fittings: {any} = {}
local flag_at: number = 1

local function wind_now()
	local _7 = stage
	local _8 = _7[1]

	if _8 == "Entries" then
		local wind = _7[2]
		return wind
	elseif _8 == "Racing" then
		local wind = _7[2]
		return wind
	else
		local wind = _7[3]
		return wind
	end
end

@native local function stage_text()
	local _9 = stage
	local _10 = _9[1]

	if _10 == "Entries" then
		local wind, closes, boats = _9[2], _9[3], _9[4]
		return `{wind_name(wind)}. The dock takes boats for {clock_to(closes, 0)} more: {boats} in`
	elseif _10 == "Racing" then
		local wind, started, finished, boats = _9[2], _9[3], _9[4], _9[5]
		return `{wind_name(wind)}. Racing, {clock_since(started, 0)}: {finished} of {boats} home`
	else
		local winner_ = _9[2]
		return if winner_ ~= nil then winner_ .. " wins!" else "Nobody finished"
	end
end

@native local function design_text()
	local parts: string = ""

	for _, fitting: {any} in fittings do
		parts = if parts == "" then Fitting_name(fitting) else parts .. ", " .. Fitting_name(fitting)
	end

	if parts == "" then
		parts = "bare"
	end

	return rivet_show_Hull(hull) .. ": " .. parts
end

local function sums_text()
	local design: {any} = {name = nil, hull = hull, fittings = fittings}
	local _11 = math.round(speed(design, wind_now()) * 10)
	if _11 * 0 ~= 0 then rivet_whole("math.round") end
	local knots: number = _11 / 10
	return `{#fittings} of {Hull_slots(hull)} slots    {cost(design)} coins    {knots} studs a second in this wind`
end

local function add(fitting: {any})
	if #fittings >= Hull_slots(hull) then
		note = `A {rivet_show_Hull(hull)} holds {Hull_slots(hull)} fittings`
		rivet_show(rivet_shows[1])
		return
	end

	table.insert(fittings, fitting)
	rivet_show(rivet_shows[4])
end

local function chip(text: string, column: number, row: number, color: Color3)
	local textbutton = Instance.new("TextButton")
	textbutton.Text = text
	textbutton.Position = UDim2.new(0, 12 + column * 86, 0, row)
	textbutton.Size = UDim2.new(0, 80, 0, 32)
	textbutton.BackgroundColor3 = color
	textbutton.TextColor3 = LIGHT
	textbutton.TextScaled = true
	textbutton.Font = Enum.Font.BuilderSansBold

	do
		do
			local _12 = Instance.new("UICorner")
			_12.CornerRadius = UDim.new(0, 6)
			_12.Parent = textbutton
		end
	end

	return textbutton
end

local function hull_chip(kind: number, column: number)
	local button = chip(`{rivet_show_Hull(kind)} {Hull_cost(kind)}`, column, 92, if hull == kind then PICKED else GREY)

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:74", function()
		hull = kind
		rivet_show(rivet_shows[3])

		if #fittings > Hull_slots(kind) then
			fittings = rivet_sub_list(fittings, 1, Hull_slots(kind))
			rivet_show(rivet_shows[4])
		end
	end, true))

	return button
end

local function fitting_chip(fitting: {any}, column: number, row: number)
	local button = chip(Fitting_name(fitting), column, row, GREY)

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:88", function()
		add(fitting)
	end, true))

	return button
end

local function named(text: string)
	if text == "" then
		return nil
	end

	return text
end

table.insert(rivet_tick_runs, @native function()
	local _13 = rivet_ticks[1]
	local _14, _15 = _13[1], _13[2]

	for _16 = #_14, 1, -1 do
		local _17 = stage_text()

		if _17 ~= _15[_16] then
			_15[_16] = _17
			_14[_16].Text = _17
		end
	end
end)

do
	local function _18()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:105")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Regatta"
		screengui.ResetOnSpawn = false

		do
			do
				local _19 = Instance.new("TextLabel")

				local function _20()
					_19.Text = `{Captain.record.coins} coins    {Captain.record.wins} wins in {Captain.record.races} races`
				end

				rivet_follow(_19, _20, rivet_shows[5], rivet_shows[6], rivet_shows[7])
				_19.Position = UDim2.new(0, 16, 0, 16)
				_19.Size = UDim2.new(0, 420, 0, 30)
				_19.BackgroundTransparency = 1
				_19.TextColor3 = GOLD
				_19.TextStrokeTransparency = 0.4
				_19.TextScaled = true
				_19.TextXAlignment = Enum.TextXAlignment.Left
				_19.Font = Enum.Font.BuilderSansBold
				_19.Parent = screengui
			end

			do
				local _21 = Instance.new("TextLabel")
				local _22 = rivet_tick(rivet_ticks[1], _21, nil)

				local function _23()
					local _24
					_24 = stage_text()
					local _25 = _22[1]

					if _25 ~= nil and _24 ~= rivet_ticks[1][2][_25] then
						rivet_ticks[1][2][_25] = _24
						_21.Text = _24
					end
				end

				rivet_follow(_21, _23, rivet_shows[2])
				_21.Position = UDim2.new(0, 16, 0, 48)
				_21.Size = UDim2.new(0, 520, 0, 24)
				_21.BackgroundTransparency = 1
				_21.TextColor3 = LIGHT
				_21.TextStrokeTransparency = 0.5
				_21.TextScaled = true
				_21.TextXAlignment = Enum.TextXAlignment.Left
				_21.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 16, 1, -330)
			frame.Size = UDim2.new(0, 360, 0, 314)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.1

			do
				do
					local _26 = Instance.new("UICorner")
					_26.CornerRadius = UDim.new(0, 10)
					_26.Parent = frame
				end

				do
					local _27 = Instance.new("TextLabel")
					_27.Text = "Draw your boat"
					_27.Position = UDim2.new(0, 12, 0, 8)
					_27.Size = UDim2.new(1, -24, 0, 26)
					_27.BackgroundTransparency = 1
					_27.TextColor3 = GOLD
					_27.TextScaled = true
					_27.TextXAlignment = Enum.TextXAlignment.Left
					_27.Font = Enum.Font.BuilderSansBold
					_27.Parent = frame
				end

				do
					local _28 = Instance.new("TextLabel")

					local function _29()
						_28.Text = design_text()
					end

					rivet_follow(_28, _29, rivet_shows[3], rivet_shows[4])
					_28.Position = UDim2.new(0, 12, 0, 38)
					_28.Size = UDim2.new(1, -24, 0, 22)
					_28.BackgroundTransparency = 1
					_28.TextColor3 = LIGHT
					_28.TextScaled = true
					_28.TextXAlignment = Enum.TextXAlignment.Left
					_28.Parent = frame
				end

				do
					local _30 = Instance.new("TextLabel")

					local function _31()
						_30.Text = sums_text()
					end

					rivet_follow(_30, _31, rivet_shows[2], rivet_shows[3], rivet_shows[4])
					_30.Position = UDim2.new(0, 12, 0, 62)
					_30.Size = UDim2.new(1, -24, 0, 18)
					_30.BackgroundTransparency = 1
					_30.TextColor3 = LIGHT
					_30.TextScaled = true
					_30.TextXAlignment = Enum.TextXAlignment.Left
					_30.Parent = frame
				end

				hull_chip(0, 0).Parent = frame
				hull_chip(1, 1).Parent = frame
				hull_chip(2, 2).Parent = frame
				fitting_chip({"Sail", 1}, 0, 132).Parent = frame
				fitting_chip({"Sail", 2}, 1, 132).Parent = frame
				fitting_chip({"Sail", 3}, 2, 132).Parent = frame
				fitting_chip(Fitting_Lantern, 3, 132).Parent = frame
				fitting_chip({"Oars", 1}, 0, 170).Parent = frame
				fitting_chip({"Oars", 2}, 1, 170).Parent = frame
				fitting_chip({"Oars", 3}, 2, 170).Parent = frame
				local _32 = flag_colors()
				local _33 = flag_at
				local flag = chip("Flag", 3, 170, _32[_33] or rivet_past_end(_32, _33))
				flag.Parent = frame

				flag.Activated:Connect(rivet_thread("`on` at screen.rivet:182", function()
					local _34 = flag_colors()
					local _35 = flag_at
					add({"Flag", _34[_35] or rivet_past_end(_34, _35)})
					flag_at = flag_at % rivet_nonzero(#flag_colors(), "%") + 1
				end, true))

				local undo = chip("Undo", 0, 208, GREY)
				undo.Parent = frame

				undo.Activated:Connect(rivet_thread("`on` at screen.rivet:189", function()
					table.remove(fittings)
					rivet_show(rivet_shows[4])
				end, true))

				local clear = chip("Clear", 1, 208, GREY)
				clear.Parent = frame

				clear.Activated:Connect(rivet_thread("`on` at screen.rivet:195", function()
					fittings = {}
					rivet_show(rivet_shows[4])
				end, true))

				local name = Instance.new("TextBox")
				name.PlaceholderText = "Name your boat"
				name.Text = ""
				name.ClearTextOnFocus = false
				name.Position = UDim2.new(0, 184, 0, 208)
				name.Size = UDim2.new(0, 164, 0, 32)
				name.BackgroundColor3 = LIGHT
				name.TextColor3 = PANEL
				name.TextScaled = true

				do
					do
						local _36 = Instance.new("UICorner")
						_36.CornerRadius = UDim.new(0, 6)
						_36.Parent = name
					end
				end

				name.Parent = frame
				local go = Instance.new("TextButton")
				go.Text = "Launch"
				go.Position = UDim2.new(0, 12, 0, 252)
				go.Size = UDim2.new(1, -24, 0, 48)
				go.BackgroundColor3 = GOLD
				go.TextColor3 = PANEL
				go.TextScaled = true
				go.Font = Enum.Font.BuilderSansBold

				do
					do
						local _37 = Instance.new("UICorner")
						_37.CornerRadius = UDim.new(0, 8)
						_37.Parent = go
					end
				end

				go.Parent = frame

				go.Activated:Connect(rivet_thread("`on` at screen.rivet:224", function()
					remote_launch:FireServer(rivet_pack.launch({name = named(name.Text), hull = hull, fittings = fittings}))
				end, true))
			end

			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _38()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _38, rivet_shows[1])

			local function _39()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _39, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -120)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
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

	_18()
end

return {
	["look"] = {
		flag_colors = flag_colors,
	},
	["rules"] = {
		cost = cost,
		speed = speed,
		wind_name = wind_name,
		Hull = {
			Raft = 0,
			Sloop = 1,
			Clipper = 2,
			slots = Hull_slots,
			cost = Hull_cost,
			speed = Hull_speed,
		},
		Fitting = {
			name = Fitting_name,
			cost = Fitting_cost,
		},
	},
	["water"] = {},
	["race"] = {},
}
