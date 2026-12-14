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
	local map, files, shift = "1 0 1016 2 1024 8 1025 9 1027 11 1028 12 1030 13 1031 14 1033 16 1034 17 1035 18 1041 11 1042 29 1043 30 1044 31 1045 32 1046 38 1048 41 1049 42 1050 41 1052 80 1053 81 1054 82 1055 81 1056 83 1057 81 1058 84 1059 81 1060 80 1062 88 1063 89 1064 90 1065 89 1066 91 1067 89 1068 92 1069 89 1070 88 1072 96 1073 97 1074 98 1075 97 1076 99 1077 97 1078 100 1079 97 1080 96 1082 105 1083 106 1084 107 1085 106 1086 108 1087 106 1088 109 1089 106 1090 105 1092 113 1093 114 1097 115 1098 114 1100 116 1101 114 1102 117 1103 114 1104 118 1105 114 1106 113 1108 122 1109 123 1113 124 1114 123 1116 125 1117 123 1118 126 1119 123 1120 127 1121 123 1122 122 1124 131 1125 132 1127 134 1128 135 1131 138 1132 135 1134 172 1135 173 1136 175 1139 176 1143 177 1146 178 1151 183 1152 178 1154 196 1155 197 1156 198 1157 197 1158 199 1159 197 1160 200 1161 197 1162 201 1163 197 1164 196 1166 206 1167 207 1169 209 1170 210 1173 213 1174 210 1176 464 1178 466 1179 467 1183 466 1187 699 1188 700 1189 701 1191 703 1192 704 1197 705 1198 704 1200 706 1201 704 1203 707 1204 704 1205 703 1207 711 1208 712 1213 713 1214 712 1216 714 1217 712 1219 715 1220 712 1221 711 1223 719 1224 720 1226 722 1227 723 1230 726 1231 727 1234 730 1235 727 1237 733 1238 734 1239 735 1242 736 1243 735 1245 739 1246 740 1247 741 1249 742 1252 745 1256 748 1257 749 1258 750 1259 751 1260 752 1261 753 1262 754 1263 755 1264 756 1266 757 1267 758 1274 749 1275 758 1277 762 1278 763 1280 765 1281 766 1284 768 1285 769 1290 773 1291 769 1293 776 1294 777 1296 779 1297 780 1300 783 1301 780 1303 786 1304 787 1305 788 1308 791 1309 788 1311 794 1313 795 1314 796 1320 798 1325 799 1328 800 1333 801 1334 802 1335 803 1336 804 1337 805 1338 806 1339 807 1340 808 1341 799 1344 811 1347 812 1352 813 1353 814 1354 815 1355 816 1356 817 1357 818 1358 819 1359 811 1362 822 1363 823 1364 824 1365 825 1366 826 1368 827 1369 828 1375 830 1377 831 1378 832 1379 833 1380 834 1381 835 1382 836 1383 837 1384 838 1385 830 1388 841 1391 842 1396 843 1397 844 1398 845 1399 846 1400 847 1401 848 1402 841 1405 851 1408 852 1413 853 1414 854 1415 855 1416 856 1417 857 1418 858 1419 851 1422 861 1423 862 1424 863 1425 864 1426 865 1427 866 1428 867 1429 868 1430 869 1431 870 1432 871 1437 873 1438 874 1441 875 1444 878 1447 880 1448 881 1452 884 1455 886 1456 887 1460 890 1461 891 1462 892 1463 893 1464 894 1465 895 1466 896 1467 897 1468 898 1470 899 1471 900 1478 890 1479 903 1480 904 1481 905 1482 906 1483 907 1484 908 1485 909 1486 910 1488 911 1489 912 1496 903 1498 915 1499 916 1503 822 1504 920 1506 921 1512 922 1517 923 1518 924 1519 925 1520 926 1521 927 1522 928 1524 929 1525 930 1532 920 1535 798 1541 0", {"captain.rivet", 0, "look.rivet", 28, "rules.rivet", 49, "water.rivet", 254, "race.rivet", 452, "screen.rivet", 693, "main.rivet", 933}, debug.info(1, "l") - 14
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

local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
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

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- stage
	rivet_set(), -- hull
	rivet_set(), -- fittings
	rivet_set(), -- Captain.coins
	rivet_set(), -- Captain.races
	rivet_set(), -- Captain.wins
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

local Fitting_Lantern = table.freeze({"Lantern"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_show_stage = rivet_remotes:WaitForChild("show_stage")
local remote_launch = rivet_remotes:WaitForChild("launch")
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

	local names_Stage = {"Entries", "Racing", "Finished"}
	local names_Hull = {"Raft", "Sloop", "Clipper"}
	local names_Fitting = {"Sail", "Oars", "Flag", "Lantern"}

	function rivet_unpack.show_stage(b, x)
		local len, at = buffer.len(b), 0
		local c1 = names_Stage[buffer.readu8(b, at) + 1]
		at += 1
		local a1

		if c1 == "Entries" then
			local v2
			v2, at = readint(b, at, len)
			local v3
			v3, at = readint(b, at, len)
			local v4
			v4, at = readint(b, at, len)
			a1 = {"Entries", v2, v3, v4}
		elseif c1 == "Racing" then
			local v5
			v5, at = readint(b, at, len)
			local v6
			v6, at = readint(b, at, len)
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

		local c1 = a1.hull
		buffer.writeu8(out, at, if c1 == "Raft" then 0 elseif c1 == "Sloop" then 1 else 2)
		at += 1
		local l2 = a1.fittings
		local n5 = #l2

		if at + 8 + n5 * 17 > room then
			grow(at + 8 + n5 * 17)
		end

		at = uint(out, at, n5)

		for i3 = 1, n5 do
			local v4 = l2[i3]
			local c6 = v4[1]
			buffer.writeu8(out, at, if c6 == "Sail" then 0 elseif c6 == "Oars" then 1 elseif c6 == "Flag" then 2 else 3)
			at += 1

			if c6 == "Sail" then
				at = int(at, v4[2])
			elseif c6 == "Oars" then
				at = int(at, v4[2])
			elseif c6 == "Flag" then
				local p7 = v4[2]
				buffer.writef32(out, at, p7.R)
				buffer.writef32(out, at + 4, p7.G)
				buffer.writef32(out, at + 8, p7.B)
				at += 12
			end
		end

		return taken(at)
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

local Captain = rivet_mine("Captain", function()
	return {coins = 60, races = 0, wins = 0}
end, {
	{"coins", "int", nil},
	{"races", "int", nil},
	{"wins", "int", nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7])

local note: string = ""
local notes: number = 0

@native local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(5, rivet_thread("`after` at captain.rivet:16", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local PANEL: Color3 = Color3.fromRGB(24, 34, 48)
local LIGHT: Color3 = Color3.fromRGB(236, 240, 244)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 118, 128)
local PICKED: Color3 = Color3.fromRGB(90, 170, 120)

local function flag_colors()
	return {Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 120, 220), Color3.fromRGB(240, 200, 60), Color3.fromRGB(60, 180, 90), Color3.fromRGB(150, 70, 200)}
end

local function hull_name(hull: string)
	if hull == "Raft" then
		return "Raft"
	elseif hull == "Sloop" then
		return "Sloop"
	else
		return "Clipper"
	end
end

local function slots(hull: string)
	if hull == "Raft" then
		return 3
	elseif hull == "Sloop" then
		return 5
	else
		return 7
	end
end

local function hull_cost(hull: string)
	if hull == "Raft" then
		return 0
	elseif hull == "Sloop" then
		return 20
	else
		return 60
	end
end

local function hull_speed(hull: string)
	if hull == "Raft" then
		return 2
	elseif hull == "Sloop" then
		return 3
	else
		return 4
	end
end

@native local function fitting_name(fitting: {any})
	local _1 = fitting[1]

	if _1 == "Sail" then
		local height = fitting[2]
		return `Sail {height}`
	elseif _1 == "Oars" then
		local pairs = fitting[2]
		return `Oars {pairs}`
	elseif _1 == "Flag" then
		return "Flag"
	else
		return "Lantern"
	end
end

@native local function fitting_cost(fitting: {any})
	local _2 = fitting[1]

	if _2 == "Sail" then
		local height = fitting[2]
		return 8 * height
	elseif _2 == "Oars" then
		local pairs = fitting[2]
		return 12 * pairs
	elseif _2 == "Flag" then
		return 3
	else
		return 5
	end
end

@native local function cost(design: {any})
	local sum: number = hull_cost(design.hull)

	for _, fitting: {any} in design.fittings do
		sum = sum + fitting_cost(fitting)
	end

	return sum
end

@native local function speed(design: {any}, wind: number)
	local push: number = hull_speed(design.hull)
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

@native local function without_last(list: {any})
	local kept: {any} = {}

	for i = 1, #list - 1 do
		table.insert(kept, list[i] or rivet_past_end(list, i))
	end

	return kept
end

local stage: {any} = {"Entries", 1, 25, 0}

local function show_stage(now: {any})
	stage = now
	rivet_show(rivet_shows[2])
end

remote_show_stage.OnClientEvent:Connect(rivet_thread("remote `show_stage`", function(...)
	show_stage(rivet_unpack.show_stage(...))
end, true))

local hull: string = "Sloop"
local fittings: {any} = {}
local flag_at: number = 1

local function wind_now()
	local _4 = stage
	local _5 = _4[1]

	if _5 == "Entries" then
		local wind = _4[2]
		return wind
	elseif _5 == "Racing" then
		local wind = _4[2]
		return wind
	else
		local wind = _4[3]
		return wind
	end
end

local function stage_text()
	local _6 = stage
	local _7 = _6[1]

	if _7 == "Entries" then
		local wind, closes_in, boats = _6[2], _6[3], _6[4]
		return `{wind_name(wind)}. The dock takes boats for {closes_in} s more: {boats} in`
	elseif _7 == "Racing" then
		local wind, seconds, finished, boats = _6[2], _6[3], _6[4], _6[5]
		return `{wind_name(wind)}. Racing, {seconds} s: {finished} of {boats} home`
	else
		local winner_ = _6[2]
		return if winner_ ~= nil then `{winner_} wins!` else "Nobody finished"
	end
end

@native local function design_text()
	local parts: string = ""

	for _, fitting: {any} in fittings do
		parts = if parts == "" then fitting_name(fitting) else `{parts}, {fitting_name(fitting)}`
	end

	if parts == "" then
		parts = "bare"
	end

	return `{hull_name(hull)}: {parts}`
end

local function sums_text()
	local design: {any} = {name = nil, hull = hull, fittings = fittings}
	local _8 = math.round(speed(design, wind_now()) * 10)
	if _8 * 0 ~= 0 then rivet_whole("math.round") end
	local knots: number = _8 / 10
	return `{#fittings} of {slots(hull)} slots    {cost(design)} coins    {knots} studs a second in this wind`
end

local function add(fitting: {any})
	if #fittings >= slots(hull) then
		note = `A {hull_name(hull)} holds {slots(hull)} fittings`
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
			local _9 = Instance.new("UICorner")
			_9.CornerRadius = UDim.new(0, 6)
			_9.Parent = textbutton
		end
	end

	return textbutton
end

local function hull_chip(kind: string, column: number)
	local button = chip(`{hull_name(kind)} {hull_cost(kind)}`, column, 92, if hull == kind then PICKED else GREY)

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:72", @native function()
		hull = kind
		rivet_show(rivet_shows[3])

		while #fittings > slots(kind) do
			fittings = without_last(fittings)
			rivet_show(rivet_shows[4])
		end
	end, true))

	return button
end

local function fitting_chip(fitting: {any}, column: number, row: number)
	local button = chip(fitting_name(fitting), column, row, GREY)

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:86", function()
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
	local function _10()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:103")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Regatta"
		screengui.ResetOnSpawn = false

		do
			do
				local _11 = Instance.new("TextLabel")

				local function _12()
					return `{Captain.record.coins} coins    {Captain.record.wins} wins in {Captain.record.races} races`
				end

				rivet_follow(_11, "Text", _12, rivet_shows[5], rivet_shows[6], rivet_shows[7])
				_11.Position = UDim2.new(0, 16, 0, 16)
				_11.Size = UDim2.new(0, 420, 0, 30)
				_11.BackgroundTransparency = 1
				_11.TextColor3 = GOLD
				_11.TextStrokeTransparency = 0.4
				_11.TextScaled = true
				_11.TextXAlignment = Enum.TextXAlignment.Left
				_11.Font = Enum.Font.BuilderSansBold
				_11.Parent = screengui
			end

			do
				local _13 = Instance.new("TextLabel")

				local function _14()
					return stage_text()
				end

				rivet_follow(_13, "Text", _14, rivet_shows[2])
				_13.Position = UDim2.new(0, 16, 0, 48)
				_13.Size = UDim2.new(0, 520, 0, 24)
				_13.BackgroundTransparency = 1
				_13.TextColor3 = LIGHT
				_13.TextStrokeTransparency = 0.5
				_13.TextScaled = true
				_13.TextXAlignment = Enum.TextXAlignment.Left
				_13.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 16, 1, -330)
			frame.Size = UDim2.new(0, 360, 0, 314)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.1

			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 10)
					_15.Parent = frame
				end

				do
					local _16 = Instance.new("TextLabel")
					_16.Text = "Draw your boat"
					_16.Position = UDim2.new(0, 12, 0, 8)
					_16.Size = UDim2.new(1, -24, 0, 26)
					_16.BackgroundTransparency = 1
					_16.TextColor3 = GOLD
					_16.TextScaled = true
					_16.TextXAlignment = Enum.TextXAlignment.Left
					_16.Font = Enum.Font.BuilderSansBold
					_16.Parent = frame
				end

				do
					local _17 = Instance.new("TextLabel")

					local function _18()
						return design_text()
					end

					rivet_follow(_17, "Text", _18, rivet_shows[3], rivet_shows[4])
					_17.Position = UDim2.new(0, 12, 0, 38)
					_17.Size = UDim2.new(1, -24, 0, 22)
					_17.BackgroundTransparency = 1
					_17.TextColor3 = LIGHT
					_17.TextScaled = true
					_17.TextXAlignment = Enum.TextXAlignment.Left
					_17.Parent = frame
				end

				do
					local _19 = Instance.new("TextLabel")

					local function _20()
						return sums_text()
					end

					rivet_follow(_19, "Text", _20, rivet_shows[2], rivet_shows[3], rivet_shows[4])
					_19.Position = UDim2.new(0, 12, 0, 62)
					_19.Size = UDim2.new(1, -24, 0, 18)
					_19.BackgroundTransparency = 1
					_19.TextColor3 = LIGHT
					_19.TextScaled = true
					_19.TextXAlignment = Enum.TextXAlignment.Left
					_19.Parent = frame
				end

				hull_chip("Raft", 0).Parent = frame
				hull_chip("Sloop", 1).Parent = frame
				hull_chip("Clipper", 2).Parent = frame
				fitting_chip({"Sail", 1}, 0, 132).Parent = frame
				fitting_chip({"Sail", 2}, 1, 132).Parent = frame
				fitting_chip({"Sail", 3}, 2, 132).Parent = frame
				fitting_chip(Fitting_Lantern, 3, 132).Parent = frame
				fitting_chip({"Oars", 1}, 0, 170).Parent = frame
				fitting_chip({"Oars", 2}, 1, 170).Parent = frame
				fitting_chip({"Oars", 3}, 2, 170).Parent = frame
				local _21 = flag_colors()
				local _22 = flag_at
				local flag = chip("Flag", 3, 170, _21[_22] or rivet_past_end(_21, _22))
				flag.Parent = frame

				flag.Activated:Connect(rivet_thread("`on` at screen.rivet:180", function()
					local _23 = flag_colors()
					local _24 = flag_at
					add({"Flag", _23[_24] or rivet_past_end(_23, _24)})
					flag_at = flag_at % rivet_nonzero(#flag_colors(), "%") + 1
				end, true))

				local undo = chip("Undo", 0, 208, GREY)
				undo.Parent = frame

				undo.Activated:Connect(rivet_thread("`on` at screen.rivet:187", function()
					fittings = without_last(fittings)
					rivet_show(rivet_shows[4])
				end, true))

				local clear = chip("Clear", 1, 208, GREY)
				clear.Parent = frame

				clear.Activated:Connect(rivet_thread("`on` at screen.rivet:193", function()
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
						local _25 = Instance.new("UICorner")
						_25.CornerRadius = UDim.new(0, 6)
						_25.Parent = name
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
						local _26 = Instance.new("UICorner")
						_26.CornerRadius = UDim.new(0, 8)
						_26.Parent = go
					end
				end

				go.Parent = frame

				go.Activated:Connect(rivet_thread("`on` at screen.rivet:222", function()
					remote_launch:FireServer(rivet_pack.launch({name = named(name.Text), hull = hull, fittings = fittings}))
				end, true))
			end

			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _27()
				return note
			end

			rivet_follow(textlabel, "Text", _27, rivet_shows[1])

			local function _28()
				return note ~= ""
			end

			rivet_follow(textlabel, "Visible", _28, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -120)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _29 = Instance.new("UICorner")
					_29.CornerRadius = UDim.new(0, 8)
					_29.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_10()
end

return nil
