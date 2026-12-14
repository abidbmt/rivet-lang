--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1100 101 1110 0 1111 1 1112 2 1113 3 1114 5 1115 6 1116 7 1117 8 1118 9 1120 12 1121 13 1122 12 1124 50 1125 51 1126 50 1128 54 1129 55 1130 56 1131 55 1132 57 1133 55 1134 58 1135 55 1136 54 1138 62 1139 63 1140 64 1141 63 1142 65 1143 63 1144 66 1145 63 1146 62 1148 70 1149 71 1150 70 1152 74 1153 75 1154 74 1156 82 1157 83 1158 82 1160 87 1161 88 1164 89 1165 88 1166 90 1167 88 1168 91 1169 88 1171 94 1172 95 1175 98 1176 95 1178 109 1179 110 1180 109 1182 113 1183 114 1185 116 1186 117 1188 118 1189 119 1191 121 1192 122 1193 123 1199 116 1200 405 1202 407 1203 408 1206 410 1207 411 1212 407 1213 508 1214 509 1216 511 1217 513 1221 512 1228 516 1229 517 1233 516 1237 694 1239 696 1240 697 1243 698 1244 697 1245 699 1246 697 1247 700 1248 697 1249 701 1250 697 1251 702 1252 697 1253 703 1254 697 1255 696 1257 707 1258 708 1259 707 1261 711 1262 712 1263 711 1265 716 1266 717 1271 718 1277 720 1280 721 1285 722 1286 723 1287 724 1288 725 1289 726 1290 727 1291 728 1292 720 1295 731 1298 732 1303 733 1304 734 1305 735 1306 736 1307 737 1308 738 1309 731 1312 741 1314 742 1319 743 1320 744 1322 745 1327 746 1328 747 1329 748 1331 749 1332 750 1339 741 1341 753 1342 754 1346 717 1347 754 1349 760 1350 761 1352 762 1353 763 1354 764 1355 765 1356 766 1357 767 1358 761 1361 771 1363 772 1369 773 1375 775 1380 777 1381 778 1382 779 1383 780 1384 781 1386 782 1387 783 1393 785 1396 786 1401 787 1402 788 1403 789 1404 790 1405 791 1406 792 1407 785 1410 795 1411 796 1412 797 1413 798 1415 799 1416 800 1422 802 1424 803 1430 804 1436 805 1437 806 1444 802 1447 795 1450 777 1452 812 1455 813 1460 814 1461 815 1462 816 1463 817 1464 818 1465 819 1466 820 1467 821 1468 812 1471 825 1472 826 1473 827 1474 828 1475 829 1476 830 1477 831 1478 832 1480 833 1481 834 1488 825 1489 837 1491 838 1496 839 1497 840 1499 841 1504 842 1505 843 1506 844 1508 845 1509 846 1516 837 1518 849 1521 850 1527 851 1532 852 1533 853 1534 854 1535 855 1536 856 1537 857 1538 849 1541 861 1543 862 1548 863 1549 864 1550 865 1551 866 1552 867 1553 868 1555 869 1556 870 1563 861 1565 873 1566 874 1570 877 1572 878 1577 879 1578 880 1579 881 1581 882 1582 883 1588 885 1590 886 1595 877 1596 891 1598 892 1603 893 1604 894 1605 895 1606 896 1608 897 1609 898 1615 899 1623 900 1630 902 1633 903 1641 891 1644 775 1645 908 1651 910 1652 911 1655 914 1656 915 1657 916 1660 919 1661 920 1663 922 1672 0", {"look.rivet", 0, "hero.rivet", 40, "monsters.rivet", 149, "powers.rivet", 348, "round.rivet", 473, "screen.rivet", 687, "main.rivet", 925}, debug.info(1, "l") - 10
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
	false,
	rivet_set(), -- nova_ready
	rivet_set(), -- view
	rivet_set(), -- board
	rivet_set(), -- shop_open
	rivet_set(), -- Hero.best_wave
	rivet_set(), -- Hero.coins
	rivet_set(), -- Hero.levels
	rivet_set(), -- Hero.wins
	rivet_set(), -- the entries of every [Power: int]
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
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_nova_cooled = rivet_remotes:WaitForChild("nova_cooled")
local remote_bolt = rivet_remotes:WaitForChild("bolt")
local remote_nova = rivet_remotes:WaitForChild("nova")
local remote_show_round = rivet_remotes:WaitForChild("show_round")
local remote_show_round_sure = rivet_remotes:WaitForChild("show_round!")
local remote_show_board = rivet_remotes:WaitForChild("show_board")

local function rivet_newest(f: (buffer, any) -> ())
	local last = nil

	return function(b: buffer, x: any)
		local n = buffer.readu16(b, 0)

		if last ~= nil then
			local ahead = (n - last) % 65536

			if ahead == 0 or ahead >= 32768 then
				return
			end
		end

		last = n
		f(b, x)
	end
end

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

	local names_Power = {"Bolt", "Nova", "Haste"}
	local cases_Stage = {Waiting = 0, Starting = 1, Fighting = 2, Resting = 3, Won = 4, Lost = 5}
	local names_Stage = {"Waiting", "Starting", "Fighting", "Resting", "Won", "Lost"}

	function rivet_pack.buy(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, if a1 == "Bolt" then 0 elseif a1 == "Nova" then 1 else 2)
		return out
	end

	function rivet_unpack.show_round(b, x)
		local len, at = buffer.len(b), 2
		local a1

		do
			local v1 = names_Stage[buffer.readu8(b, at) + 1]
			local v2 = buffer.readu8(b, at + 1)
			at += 2
			local v3
			v3, at = readint(b, at, len)
			local v4
			v4, at = readint(b, at, len)
			local v5
			v5, at = readint(b, at, len)
			a1 = {stage = v1, wave = v2, heart = v3, left = v4, seconds = v5}
		end

		return a1
	end

	@native function rivet_unpack.show_board(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local n6
				n6, at = readuint(b, at, len)
				local v5 = buffer.readstring(b, at, n6)
				at += n6
				local v7
				v7, at = readint(b, at, len)
				local v8
				v8, at = readint(b, at, len)
				v3 = {rank = v4, name = v5, kills = v7, coins = v8}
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

local Hero = rivet_mine("Hero", function()
	return {coins = 0, levels = {}, best_wave = 0, wins = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {Bolt = true, Nova = true, Haste = true}}, map = "int"}, nil},
	{"best_wave", "int", nil},
	{"wins", "int", nil},
	{"kills", "int", nil},
}, rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11])

local bolt_damage, nova_radius, bolt_wait
local GOLD: Color3 = Color3.fromRGB(240, 196, 80)
local EMBER: Color3 = Color3.fromRGB(255, 110, 50)
local FROST: Color3 = Color3.fromRGB(120, 200, 255)
local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local GREEN: Color3 = Color3.fromRGB(70, 170, 100)
local GREY: Color3 = Color3.fromRGB(92, 92, 100)
local RED: Color3 = Color3.fromRGB(200, 60, 60)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 228)

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local function powers()
	return {"Bolt", "Nova", "Haste"}
end

local function power_name(power: string)
	if power == "Bolt" then
		return "Bolt"
	elseif power == "Nova" then
		return "Nova"
	else
		return "Haste"
	end
end

local function power_says(power: string, level_: number)
	if power == "Bolt" then
		return `{bolt_damage(level_)} damage a click`
	elseif power == "Nova" then
		return `{nova_radius(level_)} studs around you, Q`
	else
		return `bolt every {bolt_wait(level_)} s`
	end
end

function bolt_damage(level_: number)
	return 6 + level_ * 4
end

function nova_radius(level_: number)
	return 10 + level_ * 2
end

function bolt_wait(level_: number)
	return math.max(0.15, 0.6 - level_ * 0.05)
end

@native local function price(power: string, level_: number)
	local p: number

	if power == "Bolt" then
		p = 20
	elseif power == "Nova" then
		p = 30
	else
		p = 25
	end

	for _ = 3, level_ do
		p = p * 3 // 2
	end

	return p
end

@native local function level(hero: {any}, power: string)
	return hero.levels[power] or 1
end

local note: string = ""
local notes: number = 0

@native local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at hero.rivet:81", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local nova_ready: boolean = true

local function nova_cooled(seconds: number)
	nova_ready = false
	rivet_show(rivet_shows[3])

	task.delay(seconds, rivet_thread("`after` at powers.rivet:62", function()
		nova_ready = true
		rivet_show(rivet_shows[3])
	end, true))
end

remote_nova_cooled.OnClientEvent:Connect(rivet_thread("remote `nova_cooled`", nova_cooled, true))
local view: {any} = {stage = "Waiting", wave = 0, heart = 0, left = 0, seconds = 0}
local board: {any} = {}

local function show_round(round: {any})
	view = round
	rivet_show(rivet_shows[4])
end

local remote_show_round_heard = rivet_thread("remote `show_round`", rivet_newest(function(...)
	show_round(rivet_unpack.show_round(...))
end), true)

remote_show_round.OnClientEvent:Connect(remote_show_round_heard)
remote_show_round_sure.OnClientEvent:Connect(remote_show_round_heard)

local function show_board(lines_: {any})
	board = lines_
	rivet_show(rivet_shows[5])
end

remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", function(...)
	show_board(rivet_unpack.show_board(...))
end, true))

local shop_open: boolean = false

local function round_text()
	local _1 = view.stage

	if _1 == "Waiting" then
		return "Waiting for players"
	elseif _1 == "Starting" then
		return `The round starts in {view.seconds}`
	elseif _1 == "Fighting" then
		return `Wave {view.wave} of {10}: {view.left} monsters`
	elseif _1 == "Resting" then
		return `Wave {view.wave + 1} comes in {view.seconds}`
	elseif _1 == "Won" then
		return "The heart held!"
	else
		return `The heart fell on wave {view.wave}`
	end
end

local function pay_color(cost: number)
	return if Hero.record.coins >= cost then GREEN else GREY
end

local function next_price(power: string)
	return price(power, level(Hero.record, power) + 1)
end

local function shop_row(power: string)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 64)
	frame.BackgroundColor3 = PANEL

	do
		do
			local _2 = Instance.new("UICorner")
			_2.CornerRadius = UDim.new(0, 8)
			_2.Parent = frame
		end

		do
			local _3 = Instance.new("TextLabel")

			local function _4()
				return `{power_name(power)}  {level(Hero.record, power)}`
			end

			rivet_follow(_3, "Text", _4, rivet_shows[9], rivet_shows[11])
			_3.Position = UDim2.new(0, 12, 0, 6)
			_3.Size = UDim2.new(1, -128, 0, 30)
			_3.BackgroundTransparency = 1
			_3.TextColor3 = LIGHT
			_3.TextScaled = true
			_3.TextXAlignment = Enum.TextXAlignment.Left
			_3.Font = Enum.Font.BuilderSansBold
			_3.Parent = frame
		end

		do
			local _5 = Instance.new("TextLabel")

			local function _6()
				return power_says(power, level(Hero.record, power))
			end

			rivet_follow(_5, "Text", _6, rivet_shows[9], rivet_shows[11])
			_5.Position = UDim2.new(0, 12, 0, 36)
			_5.Size = UDim2.new(1, -128, 0, 20)
			_5.BackgroundTransparency = 1
			_5.TextColor3 = GOLD
			_5.TextScaled = true
			_5.TextXAlignment = Enum.TextXAlignment.Left
			_5.Parent = frame
		end

		local raise = Instance.new("TextButton")

		local function _7()
			return short(next_price(power))
		end

		rivet_follow(raise, "Text", _7, rivet_shows[9], rivet_shows[11])
		raise.Position = UDim2.new(1, -104, 0.5, -20)
		raise.Size = UDim2.new(0, 92, 0, 40)

		local function _8()
			return pay_color(next_price(power))
		end

		rivet_follow(raise, "BackgroundColor3", _8, rivet_shows[8], rivet_shows[9], rivet_shows[11])
		raise.TextColor3 = LIGHT
		raise.TextScaled = true
		raise.Font = Enum.Font.BuilderSansBold

		do
			do
				local _9 = Instance.new("UICorner")
				_9.CornerRadius = UDim.new(0, 6)
				_9.Parent = raise
			end
		end

		raise.Parent = frame

		raise.Activated:Connect(rivet_thread("`on` at screen.rivet:66", function()
			remote_buy:FireServer(rivet_pack.buy(power))
		end, true))
	end

	return frame
end

local function board_row(line: {any})
	local line_rank: number = line.rank
	local _10 = Instance.new("TextLabel")
	_10.Text = `{line_rank}.  {line.name}    {line.kills} kills    +{line.coins}`
	_10.Size = UDim2.new(1, 0, 0, 34)
	_10.LayoutOrder = line_rank
	_10.BackgroundTransparency = 1
	_10.TextColor3 = if line_rank == 1 then GOLD else LIGHT
	_10.TextScaled = true
	return _10
end

do
	local function _11()
		local player = Players.LocalPlayer

		if player == nil then
			return
		end

		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "screen.rivet:86")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Keep"
		screengui.ResetOnSpawn = false

		do
			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0.5, -220, 0, 12)
			frame_.Size = UDim2.new(0, 440, 0, 76)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.1

			do
				do
					local _12 = Instance.new("UICorner")
					_12.CornerRadius = UDim.new(0, 10)
					_12.Parent = frame_
				end

				do
					local _13 = Instance.new("TextLabel")

					local function _14()
						return round_text()
					end

					rivet_follow(_13, "Text", _14, rivet_shows[4])
					_13.Position = UDim2.new(0, 12, 0, 6)
					_13.Size = UDim2.new(1, -24, 0, 34)
					_13.BackgroundTransparency = 1
					_13.TextColor3 = LIGHT
					_13.TextScaled = true
					_13.Font = Enum.Font.BuilderSansBold
					_13.Parent = frame_
				end

				local frame__ = Instance.new("Frame")
				frame__.Position = UDim2.new(0, 12, 1, -26)
				frame__.Size = UDim2.new(1, -24, 0, 14)
				frame__.BackgroundColor3 = GREY

				do
					do
						local _15 = Instance.new("UICorner")
						_15.CornerRadius = UDim.new(0, 7)
						_15.Parent = frame__
					end

					local frame___ = Instance.new("Frame")

					local function _16()
						return UDim2.new(view.heart / 400, 0, 1, 0)
					end

					rivet_follow(frame___, "Size", _16, rivet_shows[4])

					local function _17()
						return if view.heart * 4 > 400 then FROST else RED
					end

					rivet_follow(frame___, "BackgroundColor3", _17, rivet_shows[4])

					do
						do
							local _18 = Instance.new("UICorner")
							_18.CornerRadius = UDim.new(0, 7)
							_18.Parent = frame___
						end
					end

					frame___.Parent = frame__
				end

				frame__.Parent = frame_
			end

			frame_.Parent = screengui

			do
				local _19 = Instance.new("TextLabel")

				local function _20()
					return `{short(Hero.record.coins)} coins    best wave {Hero.record.best_wave}`
				end

				rivet_follow(_19, "Text", _20, rivet_shows[7], rivet_shows[8])
				_19.Position = UDim2.new(0, 16, 0, 16)
				_19.Size = UDim2.new(0, 300, 0, 32)
				_19.BackgroundTransparency = 1
				_19.TextColor3 = GOLD
				_19.TextStrokeTransparency = 0.4
				_19.TextScaled = true
				_19.TextXAlignment = Enum.TextXAlignment.Left
				_19.Font = Enum.Font.BuilderSansBold
				_19.Parent = screengui
			end

			local textlabel = Instance.new("TextLabel")
			textlabel.Text = "Click: bolt"
			textlabel.Position = UDim2.new(0.5, -230, 1, -84)
			textlabel.Size = UDim2.new(0, 220, 0, 56)
			textlabel.BackgroundColor3 = FROST
			textlabel.TextColor3 = PANEL
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _21 = Instance.new("UICorner")
					_21.CornerRadius = UDim.new(0, 10)
					_21.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")

			local function _22()
				return if nova_ready then "Q: nova" else "Q: nova, charging"
			end

			rivet_follow(textlabel_, "Text", _22, rivet_shows[3])
			textlabel_.Position = UDim2.new(0.5, 10, 1, -84)
			textlabel_.Size = UDim2.new(0, 220, 0, 56)

			local function _23()
				return if nova_ready then EMBER else GREY
			end

			rivet_follow(textlabel_, "BackgroundColor3", _23, rivet_shows[3])
			textlabel_.TextColor3 = PANEL
			textlabel_.TextScaled = true
			textlabel_.Font = Enum.Font.BuilderSansBold

			do
				do
					local _24 = Instance.new("UICorner")
					_24.CornerRadius = UDim.new(0, 10)
					_24.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui

			do
				local _25 = Instance.new("TextLabel")

				local function _26()
					return note
				end

				rivet_follow(_25, "Text", _26, rivet_shows[1])

				local function _27()
					return note ~= ""
				end

				rivet_follow(_25, "Visible", _27, rivet_shows[1])
				_25.Position = UDim2.new(0.5, -260, 1, -132)
				_25.Size = UDim2.new(0, 520, 0, 36)
				_25.BackgroundColor3 = PANEL
				_25.BackgroundTransparency = 0.2
				_25.TextColor3 = LIGHT
				_25.TextScaled = true
				_25.Parent = screengui
			end

			local shop_button = Instance.new("TextButton")

			local function _28()
				return if shop_open then "Close (B)" else "Shop (B)"
			end

			rivet_follow(shop_button, "Text", _28, rivet_shows[6])
			shop_button.Position = UDim2.new(1, -152, 0, 16)
			shop_button.Size = UDim2.new(0, 136, 0, 40)
			shop_button.BackgroundColor3 = GOLD
			shop_button.TextColor3 = PANEL
			shop_button.TextScaled = true
			shop_button.Font = Enum.Font.BuilderSansBold

			do
				do
					local _29 = Instance.new("UICorner")
					_29.CornerRadius = UDim.new(0, 8)
					_29.Parent = shop_button
				end
			end

			shop_button.Parent = screengui

			shop_button.Activated:Connect(rivet_thread("`on` at screen.rivet:186", function()
				shop_open = not shop_open
				rivet_show(rivet_shows[6])
			end, true))

			local frame____ = Instance.new("Frame")

			local function _30()
				return shop_open
			end

			rivet_follow(frame____, "Visible", _30, rivet_shows[6])
			frame____.Position = UDim2.new(1, -336, 0, 68)
			frame____.Size = UDim2.new(0, 320, 0, 220)
			frame____.BackgroundTransparency = 1

			do
				do
					local _31 = Instance.new("UIListLayout")
					_31.Padding = UDim.new(0, 8)
					_31.Parent = frame____
				end

				do
					for _, power: string in powers() do
						shop_row(power).Parent = frame____
					end
				end
			end

			frame____.Parent = screengui
			local frame_____ = Instance.new("Frame")

			local function _32()
				return #board > 0
			end

			rivet_follow(frame_____, "Visible", _32, rivet_shows[5])
			frame_____.Position = UDim2.new(0.5, -200, 0.5, -150)
			frame_____.Size = UDim2.new(0, 400, 0, 300)
			frame_____.BackgroundColor3 = PANEL
			frame_____.BackgroundTransparency = 0.1

			do
				do
					local _33 = Instance.new("UICorner")
					_33.CornerRadius = UDim.new(0, 10)
					_33.Parent = frame_____
				end

				do
					local _34 = Instance.new("UIPadding")
					_34.PaddingTop = UDim.new(0, 12)
					_34.PaddingLeft = UDim.new(0, 12)
					_34.PaddingRight = UDim.new(0, 12)
					_34.Parent = frame_____
				end

				do
					local _35 = Instance.new("UIListLayout")
					_35.Padding = UDim.new(0, 6)
					_35.SortOrder = Enum.SortOrder.LayoutOrder
					_35.Parent = frame_____
				end

				@native local function _36()
					for _, line: {any} in board do
						rivet_row(line, function()
							board_row(line).Parent = frame_____
						end)
					end
				end

				rivet_rows(frame_____, _36, rivet_shows[5])
			end

			frame_____.Parent = screengui
		end

		screengui.Parent = gui
		local mouse = player:GetMouse()

		if mouse == nil then
			return
		end

		mouse.Button1Down:Connect(rivet_thread("`on` at screen.rivet:223", function()
			remote_bolt:FireServer(mouse.Hit.Position)
		end, true))

		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:227", function(input, typing: boolean)
			if typing then
				return
			end

			if input.KeyCode == Enum.KeyCode.Q then
				remote_nova:FireServer()
			elseif input.KeyCode == Enum.KeyCode.B then
				shop_open = not shop_open
				rivet_show(rivet_shows[6])
			end
		end, true))
	end

	_11()
end

return nil
