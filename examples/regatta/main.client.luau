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
	local map, files, shift = "1 0 991 2 999 118 1009 11 1010 12 1011 13 1012 14 1013 20 1015 23 1016 24 1017 23 1019 34 1020 40 1021 41 1022 40 1023 42 1024 40 1025 43 1026 40 1027 34 1030 48 1031 49 1032 48 1033 50 1034 48 1035 51 1036 48 1037 34 1040 57 1041 58 1042 57 1043 59 1044 57 1045 60 1046 57 1047 34 1049 66 1050 73 1054 74 1055 73 1057 75 1058 73 1059 76 1060 73 1061 77 1062 73 1063 66 1066 82 1070 83 1071 82 1073 84 1074 82 1075 85 1076 82 1077 86 1078 82 1079 66 1081 105 1082 106 1084 108 1085 109 1088 112 1089 109 1091 146 1092 147 1093 149 1096 150 1100 151 1103 152 1108 157 1109 152 1111 170 1112 171 1113 172 1114 171 1115 173 1116 171 1117 174 1118 171 1119 175 1120 171 1121 170 1123 212 1124 213 1126 215 1127 216 1129 217 1130 218 1132 220 1133 221 1134 222 1140 215 1141 436 1152 652 1153 653 1154 654 1155 655 1158 656 1161 659 1164 661 1165 659 1167 670 1168 671 1169 672 1172 671 1174 676 1175 677 1176 676 1178 686 1179 687 1180 688 1182 690 1183 691 1188 692 1189 691 1191 693 1192 691 1194 694 1195 691 1196 690 1198 698 1199 699 1204 700 1205 699 1207 701 1208 699 1210 702 1211 699 1212 698 1214 706 1215 707 1217 709 1218 710 1221 713 1222 714 1225 717 1226 714 1228 720 1229 721 1230 722 1233 723 1234 722 1236 726 1237 727 1238 728 1240 729 1243 732 1247 735 1248 736 1249 737 1250 738 1251 739 1252 740 1253 741 1254 742 1255 743 1257 744 1258 745 1265 736 1266 745 1268 749 1269 750 1271 752 1272 753 1275 755 1276 756 1281 760 1282 756 1284 763 1285 764 1287 766 1288 767 1291 770 1292 767 1294 773 1295 774 1296 775 1299 778 1300 775 1302 781 1304 782 1305 783 1311 785 1316 786 1319 787 1324 788 1325 789 1326 790 1327 791 1328 792 1329 793 1330 794 1331 795 1332 786 1335 798 1337 799 1350 800 1351 801 1352 802 1353 803 1354 804 1355 805 1356 806 1357 798 1360 809 1361 810 1362 811 1363 812 1364 813 1366 814 1367 815 1373 817 1375 818 1376 819 1377 820 1378 821 1379 822 1380 823 1381 824 1382 825 1383 817 1386 828 1389 829 1394 830 1395 831 1396 832 1397 833 1398 834 1399 835 1400 828 1403 838 1406 839 1411 840 1412 841 1413 842 1414 843 1415 844 1416 845 1417 838 1420 848 1421 849 1422 850 1423 851 1424 852 1425 853 1426 854 1427 855 1428 856 1429 857 1430 858 1435 860 1436 861 1439 862 1442 865 1445 867 1446 868 1450 871 1453 873 1454 874 1458 877 1459 878 1460 879 1461 880 1462 881 1463 882 1464 883 1465 884 1466 885 1468 886 1469 887 1476 877 1477 890 1478 891 1479 892 1480 893 1481 894 1482 895 1483 896 1484 897 1486 898 1487 899 1494 890 1496 902 1497 903 1501 809 1502 907 1504 908 1510 909 1515 910 1516 911 1517 912 1518 913 1519 914 1520 915 1522 916 1523 917 1530 907 1533 785 1539 0", {"captain.rivet", 0, "look.rivet", 10, "rules.rivet", 31, "rivet/note.rivet", 211, "water.rivet", 225, "race.rivet", 423, "rivet/time.rivet", 649, "screen.rivet", 678, "main.rivet", 920}, debug.info(1, "l") - 14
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

game:GetService("RunService").PreRender:Connect(function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_show, rivet_shows[8]) rivet_clock = nil if not ok then error(message, 0) end end)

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

local function wind_name(wind: number)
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

local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _4 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _4 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _4
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local _5 = math.floor(math.max(seconds, 0) + 1e-6)
	if _5 * 0 ~= 0 then rivet_whole("math.floor") end
	local whole: number = _5
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _6 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _6 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_6 / scale, places)
end

local function clock_since(start: number, places: number)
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

local function stage_text()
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
		return if winner_ ~= nil then `{winner_} wins!` else "Nobody finished"
	end
end

@native local function design_text()
	local parts: string = ""

	for _, fitting: {any} in fittings do
		parts = if parts == "" then Fitting_name(fitting) else `{parts}, {Fitting_name(fitting)}`
	end

	if parts == "" then
		parts = "bare"
	end

	return `{rivet_show_Hull(hull)}: {parts}`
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

do
	local function _13()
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
				local _14 = Instance.new("TextLabel")

				local function _15()
					_14.Text = `{Captain.record.coins} coins    {Captain.record.wins} wins in {Captain.record.races} races`
				end

				rivet_follow(_14, _15, rivet_shows[5], rivet_shows[6], rivet_shows[7])
				_14.Position = UDim2.new(0, 16, 0, 16)
				_14.Size = UDim2.new(0, 420, 0, 30)
				_14.BackgroundTransparency = 1
				_14.TextColor3 = GOLD
				_14.TextStrokeTransparency = 0.4
				_14.TextScaled = true
				_14.TextXAlignment = Enum.TextXAlignment.Left
				_14.Font = Enum.Font.BuilderSansBold
				_14.Parent = screengui
			end

			do
				local _16 = Instance.new("TextLabel")
				local _17

				local function _18()
					local _19
					_19 = stage_text()

					if _19 ~= _17 then
						_17 = _19
						_16.Text = _19
					end
				end

				rivet_follow(_16, _18, rivet_shows[2], rivet_shows[8])
				_16.Position = UDim2.new(0, 16, 0, 48)
				_16.Size = UDim2.new(0, 520, 0, 24)
				_16.BackgroundTransparency = 1
				_16.TextColor3 = LIGHT
				_16.TextStrokeTransparency = 0.5
				_16.TextScaled = true
				_16.TextXAlignment = Enum.TextXAlignment.Left
				_16.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 16, 1, -330)
			frame.Size = UDim2.new(0, 360, 0, 314)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.1

			do
				do
					local _20 = Instance.new("UICorner")
					_20.CornerRadius = UDim.new(0, 10)
					_20.Parent = frame
				end

				do
					local _21 = Instance.new("TextLabel")
					_21.Text = "Draw your boat"
					_21.Position = UDim2.new(0, 12, 0, 8)
					_21.Size = UDim2.new(1, -24, 0, 26)
					_21.BackgroundTransparency = 1
					_21.TextColor3 = GOLD
					_21.TextScaled = true
					_21.TextXAlignment = Enum.TextXAlignment.Left
					_21.Font = Enum.Font.BuilderSansBold
					_21.Parent = frame
				end

				do
					local _22 = Instance.new("TextLabel")

					local function _23()
						_22.Text = design_text()
					end

					rivet_follow(_22, _23, rivet_shows[3], rivet_shows[4])
					_22.Position = UDim2.new(0, 12, 0, 38)
					_22.Size = UDim2.new(1, -24, 0, 22)
					_22.BackgroundTransparency = 1
					_22.TextColor3 = LIGHT
					_22.TextScaled = true
					_22.TextXAlignment = Enum.TextXAlignment.Left
					_22.Parent = frame
				end

				do
					local _24 = Instance.new("TextLabel")

					local function _25()
						_24.Text = sums_text()
					end

					rivet_follow(_24, _25, rivet_shows[2], rivet_shows[3], rivet_shows[4])
					_24.Position = UDim2.new(0, 12, 0, 62)
					_24.Size = UDim2.new(1, -24, 0, 18)
					_24.BackgroundTransparency = 1
					_24.TextColor3 = LIGHT
					_24.TextScaled = true
					_24.TextXAlignment = Enum.TextXAlignment.Left
					_24.Parent = frame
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
				local _26 = flag_colors()
				local _27 = flag_at
				local flag = chip("Flag", 3, 170, _26[_27] or rivet_past_end(_26, _27))
				flag.Parent = frame

				flag.Activated:Connect(rivet_thread("`on` at screen.rivet:182", function()
					local _28 = flag_colors()
					local _29 = flag_at
					add({"Flag", _28[_29] or rivet_past_end(_28, _29)})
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
						local _30 = Instance.new("UICorner")
						_30.CornerRadius = UDim.new(0, 6)
						_30.Parent = name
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
						local _31 = Instance.new("UICorner")
						_31.CornerRadius = UDim.new(0, 8)
						_31.Parent = go
					end
				end

				go.Parent = frame

				go.Activated:Connect(rivet_thread("`on` at screen.rivet:224", function()
					remote_launch:FireServer(rivet_pack.launch({name = named(name.Text), hull = hull, fittings = fittings}))
				end, true))
			end

			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _32()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _32, rivet_shows[1])

			local function _33()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _33, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -120)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _34 = Instance.new("UICorner")
					_34.CornerRadius = UDim.new(0, 8)
					_34.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_13()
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
