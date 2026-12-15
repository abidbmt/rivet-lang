--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 945 116 955 0 956 1 957 2 958 3 959 5 960 6 961 7 962 8 963 9 965 12 966 13 967 12 969 41 970 42 972 44 973 45 975 46 976 47 978 49 979 50 980 51 986 44 988 65 989 66 990 65 992 69 993 70 994 71 995 70 996 72 997 70 998 73 999 70 1000 69 1002 77 1003 78 1004 79 1005 78 1006 80 1007 78 1008 81 1009 78 1010 77 1012 85 1013 86 1014 85 1016 89 1017 90 1018 89 1020 97 1021 98 1022 97 1024 102 1025 103 1028 104 1029 103 1030 105 1031 103 1032 106 1033 103 1035 109 1036 110 1039 113 1040 110 1042 129 1043 130 1044 129 1046 249 1057 250 1068 386 1070 388 1071 389 1074 391 1075 392 1080 388 1081 506 1092 507 1103 632 1105 634 1106 635 1109 636 1110 635 1111 637 1112 635 1113 638 1114 635 1115 639 1116 635 1117 640 1118 635 1119 641 1120 635 1121 634 1123 645 1124 646 1125 645 1127 649 1128 650 1129 649 1131 654 1132 655 1137 656 1143 658 1146 659 1151 660 1152 661 1153 662 1154 663 1155 664 1156 665 1157 666 1158 658 1161 669 1164 670 1169 671 1170 672 1171 673 1172 674 1173 675 1174 676 1175 669 1178 679 1180 680 1185 681 1186 682 1188 683 1193 684 1194 685 1195 686 1197 687 1198 688 1205 679 1207 691 1208 692 1214 655 1215 692 1217 698 1218 699 1220 700 1225 701 1227 702 1232 703 1234 704 1243 705 1244 699 1245 698 1247 709 1249 710 1255 711 1261 713 1266 715 1267 716 1268 717 1269 718 1270 719 1272 720 1273 721 1279 723 1282 724 1287 725 1288 726 1289 727 1290 728 1291 729 1292 730 1293 723 1296 733 1297 734 1298 735 1299 736 1301 737 1302 738 1308 740 1310 741 1316 742 1326 743 1327 744 1334 740 1337 733 1340 715 1342 750 1345 751 1350 752 1351 753 1352 754 1353 755 1354 756 1355 757 1356 758 1357 759 1358 750 1361 763 1362 764 1363 765 1364 766 1365 767 1366 768 1367 769 1368 770 1370 771 1371 772 1378 763 1379 775 1381 776 1390 777 1391 778 1393 779 1402 780 1403 781 1404 782 1406 783 1407 784 1414 775 1416 787 1419 788 1425 789 1430 790 1431 791 1432 792 1433 793 1434 794 1435 795 1436 787 1439 799 1441 800 1450 801 1451 802 1452 803 1453 804 1454 805 1455 806 1457 807 1458 808 1465 799 1467 811 1468 812 1472 815 1474 816 1479 817 1480 818 1481 819 1483 820 1484 821 1490 823 1492 824 1497 815 1498 829 1500 830 1505 831 1506 832 1507 833 1508 834 1510 835 1511 836 1517 837 1525 838 1532 840 1534 841 1541 829 1544 713 1545 846 1551 848 1552 849 1555 852 1556 853 1557 854 1560 857 1561 858 1563 860 1572 0", {"look.rivet", 0, "rivet/note.rivet", 40, "hero.rivet", 54, "monsters.rivet", 147, "powers.rivet", 345, "rivet/round.rivet", 454, "round.rivet", 471, "screen.rivet", 624, "main.rivet", 863}, debug.info(1, "l") - 10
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
	rivet_set(), -- note
	rivet_set(), -- heart
	rivet_set(), -- left
	rivet_set(), -- nova_ready
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- shop_open
	rivet_set(), -- Hero.best_wave
	rivet_set(), -- Hero.coins
	rivet_set(), -- Hero.levels
	rivet_set(), -- Hero.wins
	rivet_set(), -- Round.seconds
	rivet_set(), -- Round.stage
	rivet_set(), -- Round.wave
	rivet_set(), -- Line.rank
	rivet_set(), -- the items of every [Line]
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
local remote_synced_heart = rivet_remotes:WaitForChild("synced_heart")
local remote_synced_left = rivet_remotes:WaitForChild("synced_left")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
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

	function rivet_pack.buy(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_unpack.synced_heart(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_left(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1 = buffer.readu8(b, at)
			local v2 = buffer.readu8(b, at + 1)
			at += 2
			local v3
			v3, at = readint(b, at, len)
			a1 = {stage = v1, wave = v2, seconds = v3}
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

local Hero = rivet_mine("Hero", function()
	return {coins = 0, levels = {}, wins = 0, best_wave = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {"Bolt", "Nova", "Haste"}}, map = "int"}, nil},
	{"wins", "int", nil},
	{"best_wave", "int", nil},
	{"kills", "int", nil},
}, rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[17])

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

local note: string = ""
local notes: number = 0

@native local function tell(text: string)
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

local function powers()
	return {0, 1, 2}
end

local function power_name(power: number)
	if power == 0 then
		return "Bolt"
	elseif power == 1 then
		return "Nova"
	else
		return "Haste"
	end
end

local function power_says(power: number, level_: number)
	if power == 0 then
		return `{bolt_damage(level_)} damage a click`
	elseif power == 1 then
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

@native local function price(power: number, level_: number)
	local p: number

	if power == 0 then
		p = 20
	elseif power == 1 then
		p = 30
	else
		p = 25
	end

	for _ = 3, level_ do
		p = p * 3 // 2
	end

	return p
end

@native local function level(hero: {any}, power: number)
	return hero.levels[power] or 1
end

local heart: number = 400

local function synced_heart(value: number)
	heart = value
	rivet_show(rivet_shows[2])
end

remote_synced_heart.OnClientEvent:Connect(rivet_thread("remote `synced_heart`", function(...)
	synced_heart(rivet_unpack.synced_heart(...))
end, true))

local left: number = 0

local function synced_left(value: number)
	left = value
	rivet_show(rivet_shows[3])
end

remote_synced_left.OnClientEvent:Connect(rivet_thread("remote `synced_left`", function(...)
	synced_left(rivet_unpack.synced_left(...))
end, true))

local nova_ready: boolean = true

local function nova_cooled(seconds: number)
	nova_ready = false
	rivet_show(rivet_shows[4])

	task.delay(seconds, rivet_thread("`after` at powers.rivet:46", function()
		nova_ready = true
		rivet_show(rivet_shows[4])
	end, true))
end

remote_nova_cooled.OnClientEvent:Connect(rivet_thread("remote `nova_cooled`", nova_cooled, true))
local round: {any} = {stage = 0, wave = 0, seconds = 0}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[5])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[6])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local shop_open: boolean = false

local function round_text()
	local _1 = round.stage

	if _1 == 0 then
		return "Waiting for players"
	elseif _1 == 1 then
		return `The round starts in {round.seconds}`
	elseif _1 == 2 then
		return `Wave {round.wave} of {10}: {left} monsters`
	elseif _1 == 3 then
		return `Wave {round.wave + 1} comes in {round.seconds}`
	elseif _1 == 4 then
		return "The heart held!"
	else
		return `The heart fell on wave {round.wave}`
	end
end

local function pay_color(cost: number)
	return if Hero.record.coins >= cost then GREEN else GREY
end

local function next_price(power: number)
	return price(power, level(Hero.record, power) + 1)
end

local function shop_row(power: number)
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
				_3.Text = `{power_name(power)}  {level(Hero.record, power)}`
			end

			rivet_follow(_3, _4, rivet_shows[10], rivet_shows[17])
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
				_5.Text = power_says(power, level(Hero.record, power))
			end

			rivet_follow(_5, _6, rivet_shows[10], rivet_shows[17])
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
			raise.Text = short(next_price(power))
		end

		rivet_follow(raise, _7, rivet_shows[10], rivet_shows[17])
		raise.Position = UDim2.new(1, -104, 0.5, -20)
		raise.Size = UDim2.new(0, 92, 0, 40)

		local function _8()
			raise.BackgroundColor3 = pay_color(next_price(power))
		end

		rivet_follow(raise, _8, rivet_shows[9], rivet_shows[10], rivet_shows[17])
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

		raise.Activated:Connect(rivet_thread("`on` at screen.rivet:67", function()
			local _10 = buffer.create(1)
			buffer.writeu8(_10, 0, power)
			remote_buy:FireServer(_10)
		end, true))
	end

	return frame
end

local function board_row(line: {any})
	local _11 = Instance.new("TextLabel")

	local function _12()
		_11.Text = `{line.rank}.  {line.name}    {line.kills} kills    +{line.coins}`
	end

	rivet_follow(_11, _12, rivet_shows[15])
	_11.Size = UDim2.new(1, 0, 0, 34)

	local function _13()
		_11.LayoutOrder = line.rank
	end

	rivet_follow(_11, _13, rivet_shows[15])
	_11.BackgroundTransparency = 1

	local function _14()
		if line.rank == 1 then
			_11.TextColor3 = GOLD
		else
			_11.TextColor3 = LIGHT
		end
	end

	rivet_follow(_11, _14, rivet_shows[15])
	_11.TextScaled = true
	return _11
end

do
	local function _15()
		local player = Players.LocalPlayer

		if player == nil then
			return
		end

		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "screen.rivet:87")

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
					local _16 = Instance.new("UICorner")
					_16.CornerRadius = UDim.new(0, 10)
					_16.Parent = frame_
				end

				do
					local _17 = Instance.new("TextLabel")

					local function _18()
						_17.Text = round_text()
					end

					rivet_follow(_17, _18, rivet_shows[3], rivet_shows[5], rivet_shows[12], rivet_shows[13], rivet_shows[14])
					_17.Position = UDim2.new(0, 12, 0, 6)
					_17.Size = UDim2.new(1, -24, 0, 34)
					_17.BackgroundTransparency = 1
					_17.TextColor3 = LIGHT
					_17.TextScaled = true
					_17.Font = Enum.Font.BuilderSansBold
					_17.Parent = frame_
				end

				local frame__ = Instance.new("Frame")
				frame__.Position = UDim2.new(0, 12, 1, -26)
				frame__.Size = UDim2.new(1, -24, 0, 14)
				frame__.BackgroundColor3 = GREY

				do
					do
						local _19 = Instance.new("UICorner")
						_19.CornerRadius = UDim.new(0, 7)
						_19.Parent = frame__
					end

					local frame___ = Instance.new("Frame")

					local function _20()
						frame___.Size = UDim2.new(heart / 400, 0, 1, 0)
					end

					rivet_follow(frame___, _20, rivet_shows[2])

					local function _21()
						if heart * 4 > 400 then
							frame___.BackgroundColor3 = FROST
						else
							frame___.BackgroundColor3 = RED
						end
					end

					rivet_follow(frame___, _21, rivet_shows[2])

					do
						do
							local _22 = Instance.new("UICorner")
							_22.CornerRadius = UDim.new(0, 7)
							_22.Parent = frame___
						end
					end

					frame___.Parent = frame__
				end

				frame__.Parent = frame_
			end

			frame_.Parent = screengui

			do
				local _23 = Instance.new("TextLabel")

				local function _24()
					_23.Text = `{short(Hero.record.coins)} coins    best wave {Hero.record.best_wave}`
				end

				rivet_follow(_23, _24, rivet_shows[8], rivet_shows[9])
				_23.Position = UDim2.new(0, 16, 0, 16)
				_23.Size = UDim2.new(0, 300, 0, 32)
				_23.BackgroundTransparency = 1
				_23.TextColor3 = GOLD
				_23.TextStrokeTransparency = 0.4
				_23.TextScaled = true
				_23.TextXAlignment = Enum.TextXAlignment.Left
				_23.Font = Enum.Font.BuilderSansBold
				_23.Parent = screengui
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
					local _25 = Instance.new("UICorner")
					_25.CornerRadius = UDim.new(0, 10)
					_25.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")

			local function _26()
				if nova_ready then
					textlabel_.Text = "Q: nova"
				else
					textlabel_.Text = "Q: nova, charging"
				end
			end

			rivet_follow(textlabel_, _26, rivet_shows[4])
			textlabel_.Position = UDim2.new(0.5, 10, 1, -84)
			textlabel_.Size = UDim2.new(0, 220, 0, 56)

			local function _27()
				if nova_ready then
					textlabel_.BackgroundColor3 = EMBER
				else
					textlabel_.BackgroundColor3 = GREY
				end
			end

			rivet_follow(textlabel_, _27, rivet_shows[4])
			textlabel_.TextColor3 = PANEL
			textlabel_.TextScaled = true
			textlabel_.Font = Enum.Font.BuilderSansBold

			do
				do
					local _28 = Instance.new("UICorner")
					_28.CornerRadius = UDim.new(0, 10)
					_28.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui

			do
				local _29 = Instance.new("TextLabel")

				local function _30()
					_29.Text = note
				end

				rivet_follow(_29, _30, rivet_shows[1])

				local function _31()
					_29.Visible = note ~= ""
				end

				rivet_follow(_29, _31, rivet_shows[1])
				_29.Position = UDim2.new(0.5, -260, 1, -132)
				_29.Size = UDim2.new(0, 520, 0, 36)
				_29.BackgroundColor3 = PANEL
				_29.BackgroundTransparency = 0.2
				_29.TextColor3 = LIGHT
				_29.TextScaled = true
				_29.Parent = screengui
			end

			local shop_button = Instance.new("TextButton")

			local function _32()
				if shop_open then
					shop_button.Text = "Close (B)"
				else
					shop_button.Text = "Shop (B)"
				end
			end

			rivet_follow(shop_button, _32, rivet_shows[7])
			shop_button.Position = UDim2.new(1, -152, 0, 16)
			shop_button.Size = UDim2.new(0, 136, 0, 40)
			shop_button.BackgroundColor3 = GOLD
			shop_button.TextColor3 = PANEL
			shop_button.TextScaled = true
			shop_button.Font = Enum.Font.BuilderSansBold

			do
				do
					local _33 = Instance.new("UICorner")
					_33.CornerRadius = UDim.new(0, 8)
					_33.Parent = shop_button
				end
			end

			shop_button.Parent = screengui

			shop_button.Activated:Connect(rivet_thread("`on` at screen.rivet:187", function()
				shop_open = not shop_open
				rivet_show(rivet_shows[7])
			end, true))

			local frame____ = Instance.new("Frame")

			local function _34()
				frame____.Visible = shop_open
			end

			rivet_follow(frame____, _34, rivet_shows[7])
			frame____.Position = UDim2.new(1, -336, 0, 68)
			frame____.Size = UDim2.new(0, 320, 0, 220)
			frame____.BackgroundTransparency = 1

			do
				do
					local _35 = Instance.new("UIListLayout")
					_35.Padding = UDim.new(0, 8)
					_35.Parent = frame____
				end

				do
					for _, power: number in powers() do
						shop_row(power).Parent = frame____
					end
				end
			end

			frame____.Parent = screengui
			local frame_____ = Instance.new("Frame")

			local function _36()
				frame_____.Visible = #board > 0
			end

			rivet_follow(frame_____, _36, rivet_shows[6], rivet_shows[16])
			frame_____.Position = UDim2.new(0.5, -200, 0.5, -150)
			frame_____.Size = UDim2.new(0, 400, 0, 300)
			frame_____.BackgroundColor3 = PANEL
			frame_____.BackgroundTransparency = 0.1

			do
				do
					local _37 = Instance.new("UICorner")
					_37.CornerRadius = UDim.new(0, 10)
					_37.Parent = frame_____
				end

				do
					local _38 = Instance.new("UIPadding")
					_38.PaddingTop = UDim.new(0, 12)
					_38.PaddingLeft = UDim.new(0, 12)
					_38.PaddingRight = UDim.new(0, 12)
					_38.Parent = frame_____
				end

				do
					local _39 = Instance.new("UIListLayout")
					_39.Padding = UDim.new(0, 6)
					_39.SortOrder = Enum.SortOrder.LayoutOrder
					_39.Parent = frame_____
				end

				@native local function _40()
					for _, line: {any} in board do
						board_row(line).Parent = frame_____
					end
				end

				rivet_remake(frame_____, _40, rivet_shows[6])
			end

			frame_____.Parent = screengui
		end

		screengui.Parent = gui
		local mouse = player:GetMouse()

		if mouse == nil then
			return
		end

		mouse.Button1Down:Connect(rivet_thread("`on` at screen.rivet:224", function()
			remote_bolt:FireServer(mouse.Hit.Position)
		end, true))

		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:228", function(input, typing: boolean)
			if typing then
				return
			end

			if input.KeyCode == Enum.KeyCode.Q then
				remote_nova:FireServer()
			elseif input.KeyCode == Enum.KeyCode.B then
				shop_open = not shop_open
				rivet_show(rivet_shows[7])
			end
		end, true))
	end

	_15()
end

return nil
