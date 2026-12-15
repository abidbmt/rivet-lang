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
	local map, files, shift = "1 0 1026 382 1035 3 1036 11 1037 12 1038 11 1039 13 1040 11 1041 14 1042 11 1043 15 1044 11 1045 16 1046 11 1047 3 1050 21 1051 22 1052 21 1053 23 1054 21 1055 24 1056 21 1057 25 1058 21 1059 26 1060 21 1061 3 1064 42 1065 3 1067 67 1068 68 1069 69 1070 68 1071 70 1072 68 1073 71 1074 68 1075 72 1076 68 1077 67 1079 76 1080 77 1081 78 1082 77 1083 79 1084 77 1085 80 1086 77 1087 81 1088 77 1089 76 1091 96 1092 97 1093 96 1095 170 1096 171 1097 172 1098 173 1099 174 1101 176 1102 177 1103 178 1104 177 1105 179 1106 177 1107 180 1108 177 1109 181 1110 177 1111 182 1112 177 1113 176 1115 364 1116 365 1118 367 1119 368 1121 369 1122 370 1124 372 1125 373 1126 374 1132 367 1134 609 1135 610 1141 611 1143 612 1144 614 1145 615 1146 616 1147 617 1149 619 1150 620 1152 621 1153 622 1154 623 1155 624 1156 625 1157 626 1158 627 1159 620 1163 614 1165 631 1166 632 1167 633 1169 634 1173 609 1177 748 1179 750 1180 751 1184 750 1188 755 1189 756 1195 757 1196 756 1198 760 1199 761 1200 762 1201 763 1202 764 1203 765 1206 768 1209 769 1210 770 1211 771 1212 772 1213 773 1214 774 1216 776 1217 777 1221 781 1226 805 1227 806 1228 808 1229 806 1231 815 1232 816 1233 817 1234 818 1236 819 1246 820 1256 821 1257 822 1264 816 1265 822 1267 826 1268 827 1270 829 1272 830 1277 831 1278 832 1279 833 1280 834 1281 835 1282 836 1283 837 1284 829 1285 827 1287 841 1289 842 1290 843 1296 845 1301 846 1304 847 1309 848 1310 849 1311 850 1312 851 1313 852 1314 853 1315 854 1316 855 1317 846 1320 858 1323 859 1328 860 1329 861 1330 862 1331 863 1332 864 1333 865 1334 866 1335 858 1338 869 1340 870 1345 871 1346 872 1348 873 1357 874 1358 875 1359 876 1361 877 1362 878 1369 869 1371 881 1372 882 1375 885 1376 886 1377 887 1378 888 1380 889 1381 890 1383 891 1388 885 1389 895 1390 896 1391 897 1392 898 1394 899 1395 900 1397 901 1402 895 1404 905 1406 906 1407 907 1408 908 1409 909 1410 910 1411 911 1412 912 1413 905 1416 915 1418 916 1424 917 1429 918 1430 919 1431 920 1432 921 1433 922 1434 923 1436 924 1437 925 1444 915 1447 845 1453 0", {"rules.rivet", 0, "look.rivet", 160, "beach.rivet", 184, "rivet/note.rivet", 363, "comber.rivet", 377, "treasure.rivet", 433, "detector.rivet", 659, "screen.rivet", 798, "main.rivet", 928}, debug.info(1, "l") - 14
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
	rivet_set(), -- rate
	rivet_set(), -- Comber.coins
	rivet_set(), -- Comber.finds
	rivet_set(), -- Comber.found
	rivet_set(), -- Comber.level
	rivet_set(), -- the entries of every [Find: int]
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Chest__Base = {"BasePart", "Glow", "PointLight"}
local rivet_kids_Chest = {"Model", "Base", rivet_kids_Chest__Base, "Lid", "BasePart", "Prize", "BasePart"}
local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Detector__Handle = {"BasePart", "Lamp", "PointLight"}
local rivet_kids_Detector = {"Tool", "Handle", rivet_kids_Detector__Handle}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_upgrade = rivet_remotes:WaitForChild("upgrade")
local remote_unearthed = rivet_remotes:WaitForChild("unearthed")
local remote_beep = rivet_remotes:WaitForChild("beep")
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

	function rivet_unpack.unearthed(b, x)
		local at = 0
		local xn = 0
		xn += 1
		local a1 = x[xn]
		local a2 = buffer.readu8(b, at)
		return a1, a2
	end

	function rivet_unpack.beep(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end
end

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Detecting = {
	beep = { name = "beep", class = "Sound", id = "rbxasset://sounds/electronicpingshort.wav", props = { Volume = 0.35 } },
}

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

local Comber = rivet_mine("Comber", function()
	return {coins = 0, found = 0, level = 1, finds = {}}
end, {
	{"coins", "int", nil},
	{"found", "int", nil},
	{"level", "int", nil},
	{"finds", {key = {cases = {"BottleCap", "OldCoin", "SilverRing", "Doubloon", "Crown"}}, map = "int"}, nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])

local function Find_name(self: number)
	if self == 0 then
		return "Bottle cap"
	elseif self == 1 then
		return "Old coin"
	elseif self == 2 then
		return "Silver ring"
	elseif self == 3 then
		return "Gold doubloon"
	else
		return "Pirate crown"
	end
end

local function Find_worth(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 5
	elseif self == 2 then
		return 15
	elseif self == 3 then
		return 40
	else
		return 120
	end
end

local function Find_all()
	return {0, 1, 2, 3, 4}
end

@native local function range(level: number)
	if level == 1 then
		return 22
	elseif level == 2 then
		return 32
	elseif level == 3 then
		return 44
	else
		return 60
	end
end

@native local function price(level: number)
	if level == 2 then
		return 60
	elseif level == 3 then
		return 200
	elseif level == 4 then
		return 600
	else
		return 0
	end
end

local function title(found: number)
	return if found >= 200 then "Pirate's bane" else if found >= 60 then "Treasure hunter" else if found >= 15 then "Shell seeker" else "Beachcomber"
end

local PANEL: Color3 = Color3.fromRGB(30, 34, 40)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 224)
local GOLD: Color3 = Color3.fromRGB(250, 210, 100)
local FAR: Color3 = Color3.fromRGB(120, 200, 255)
local NEAR: Color3 = Color3.fromRGB(255, 90, 60)

local function find_color(find: number)
	if find == 0 then
		return Color3.fromRGB(200, 60, 60)
	elseif find == 1 then
		return Color3.fromRGB(170, 120, 70)
	elseif find == 2 then
		return Color3.fromRGB(210, 220, 230)
	elseif find == 3 then
		return GOLD
	else
		return Color3.fromRGB(255, 120, 230)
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

@native local function unearthed(chest, find: number)
	local whole = rivet_wait_kids(chest, nil, rivet_kids_Chest, "treasure.rivet:177")

	if whole == nil then
		return
	end

	local whole_Base = rivet_child_sure(whole, "Base")
	local hinge: CFrame = whole_Base.CFrame * CFrame.new(0, 0.8, 1)
	rivet_child_sure(whole_Base, "Glow").Brightness = 3
	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 160, 0, 40)
	billboardgui.StudsOffset = Vector3.new(0, 4, 0)
	billboardgui.AlwaysOnTop = true

	do
		do
			local _1 = Instance.new("TextLabel")
			_1.Text = `+{Find_worth(find)}`
			_1.Size = UDim2.new(1, 0, 1, 0)
			_1.BackgroundTransparency = 1
			_1.TextColor3 = find_color(find)
			_1.TextStrokeTransparency = 0.3
			_1.TextScaled = true
			_1.Font = Enum.Font.BuilderSansBold
			_1.Parent = billboardgui
		end
	end

	billboardgui.Parent = rivet_child_sure(whole, "Prize")

	for step = 1, 12 do
		rivet_child_sure(whole, "Lid").CFrame = hinge * CFrame.Angles(math.rad(step * 9), 0, 0) * CFrame.new(0, 0.3, -1)
		local whole_Prize = rivet_child_sure(whole, "Prize")
		whole_Prize.CFrame *= CFrame.new(0, 0.12, 0)
		task.wait(0.03)
	end
end

remote_unearthed.OnClientEvent:Connect(rivet_thread("remote `unearthed`", function(...)
	unearthed(rivet_unpack.unearthed(...))
end))

local rate: number = 0

local function beep(now: number)
	rate = now
	rivet_show(rivet_shows[2])
end

remote_beep.OnClientEvent:Connect(rivet_thread("remote `beep`", function(...)
	beep(rivet_unpack.beep(...))
end, true))

local function held()
	local character = rivet_as_kids((Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Character, rivet_kids_Character, false)

	if character == nil then
		return nil
	end

	return rivet_as_kids(character:FindFirstChild("Detector"), rivet_kids_Detector)
end

do
	task.spawn(rivet_thread("`spawn` at detector.rivet:102", @native function()
		while true do
			if rate == 0 then
				task.wait(0.1)
				continue
			end

			local detector = held()

			if detector ~= nil then
				local lamp = rivet_child_sure(rivet_child_sure(detector, "Handle"), "Lamp")
				lamp.Color = FAR:Lerp(NEAR, rate / 8)
				lamp.Brightness = 5
				local beep_ = rivet_asset(asset_Detecting.beep, rivet_child_sure(detector, "Handle"))
				beep_.PlaybackSpeed = 0.9 + rate * 0.05
				rivet_sound_play(beep_)

				task.delay(0.07, rivet_thread("`after` at detector.rivet:117", function()
					lamp.Brightness = 0
				end, true))
			end

			task.wait(1 / rate)
		end
	end))
end

local function shop_text()
	local level: number = Comber.record.level
	return if level >= 4 then "Best detector" else `Detector {level + 1}: {price(level + 1)} coins`
end

local function bar(i: number)
	local frame = Instance.new("Frame")
	frame.Position = UDim2.new(0, (i - 1) * 26, 0, 0)
	frame.Size = UDim2.new(0, 22, 0, 30)

	local function _2()
		if i <= rate then
			frame.BackgroundColor3 = FAR:Lerp(NEAR, i / 8)
		else
			frame.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(frame, _2, rivet_shows[2])

	local function _3()
		if i <= rate then
			frame.BackgroundTransparency = 0
		else
			frame.BackgroundTransparency = 0.5
		end
	end

	rivet_follow(frame, _3, rivet_shows[2])

	do
		do
			local _4 = Instance.new("UICorner")
			_4.CornerRadius = UDim.new(0, 4)
			_4.Parent = frame
		end
	end

	return frame
end

local function journal_row(index: number)
	local _5 = Find_all()
	local find: number = _5[index] or rivet_past_end(_5, index)
	local _6 = Instance.new("TextLabel")

	local function _7()
		_6.Text = `{Find_name(find)}  {Comber.record.finds[find] or 0}`
	end

	rivet_follow(_6, _7, rivet_shows[4], rivet_shows[7])
	_6.Position = UDim2.new(0, 0, 0, (index - 1) * 22)
	_6.Size = UDim2.new(1, 0, 0, 20)
	_6.BackgroundTransparency = 1
	_6.TextColor3 = find_color(find)
	_6.TextStrokeTransparency = 0.5
	_6.TextScaled = true
	_6.TextXAlignment = Enum.TextXAlignment.Left
	return _6
end

do
	local function _8()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:45")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Cove"
		screengui.ResetOnSpawn = false

		do
			do
				local _9 = Instance.new("TextLabel")

				local function _10()
					_9.Text = `{Comber.record.coins} coins    {Comber.record.found} found`
				end

				rivet_follow(_9, _10, rivet_shows[3], rivet_shows[5])
				_9.Position = UDim2.new(0, 16, 0, 16)
				_9.Size = UDim2.new(0, 320, 0, 32)
				_9.BackgroundTransparency = 1
				_9.TextColor3 = GOLD
				_9.TextStrokeTransparency = 0.4
				_9.TextScaled = true
				_9.TextXAlignment = Enum.TextXAlignment.Left
				_9.Font = Enum.Font.BuilderSansBold
				_9.Parent = screengui
			end

			do
				local _11 = Instance.new("TextLabel")

				local function _12()
					_11.Text = `{title(Comber.record.found)}    detector {Comber.record.level}, hears {range(Comber.record.level)} studs`
				end

				rivet_follow(_11, _12, rivet_shows[5], rivet_shows[6])
				_11.Position = UDim2.new(0, 16, 0, 50)
				_11.Size = UDim2.new(0, 420, 0, 22)
				_11.BackgroundTransparency = 1
				_11.TextColor3 = LIGHT
				_11.TextStrokeTransparency = 0.5
				_11.TextScaled = true
				_11.TextXAlignment = Enum.TextXAlignment.Left
				_11.Parent = screengui
			end

			local shop = Instance.new("TextButton")

			local function _13()
				shop.Text = shop_text()
			end

			rivet_follow(shop, _13, rivet_shows[6])
			shop.Position = UDim2.new(0, 16, 0, 80)
			shop.Size = UDim2.new(0, 240, 0, 34)

			local function _14()
				if Comber.record.level < 4 and Comber.record.coins >= price(Comber.record.level + 1) then
					shop.BackgroundColor3 = Color3.fromRGB(70, 150, 80)
				else
					shop.BackgroundColor3 = PANEL
				end
			end

			rivet_follow(shop, _14, rivet_shows[3], rivet_shows[6])
			shop.BackgroundTransparency = 0.15
			shop.TextColor3 = LIGHT
			shop.TextScaled = true

			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 8)
					_15.Parent = shop
				end
			end

			shop.Parent = screengui

			shop.Activated:Connect(rivet_thread("`on` at screen.rivet:83", function()
				remote_upgrade:FireServer()
			end, true))

			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0, 16, 0, 126)
			frame_.Size = UDim2.new(0, 200, 0, 110)
			frame_.BackgroundTransparency = 1

			do
				do
					for i = 1, #Find_all() do
						journal_row(i).Parent = frame_
					end
				end
			end

			frame_.Parent = screengui
			local frame__ = Instance.new("Frame")
			frame__.Position = UDim2.new(0.5, -104, 1, -150)
			frame__.Size = UDim2.new(0, 208, 0, 30)
			frame__.BackgroundTransparency = 1

			do
				do
					for i = 1, 8 do
						bar(i).Parent = frame__
					end
				end
			end

			frame__.Parent = screengui

			do
				local _16 = Instance.new("TextLabel")
				_16.Text = "Hold the detector (1) and walk: it beeps faster near treasure. Click to dig."
				_16.Position = UDim2.new(0.5, -300, 1, -112)
				_16.Size = UDim2.new(0, 600, 0, 20)
				_16.BackgroundTransparency = 1
				_16.TextColor3 = LIGHT
				_16.TextStrokeTransparency = 0.6
				_16.TextScaled = true
				_16.Parent = screengui
			end

			local textlabel = Instance.new("TextLabel")

			local function _17()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _17, rivet_shows[1])

			local function _18()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _18, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -240, 1, -200)
			textlabel.Size = UDim2.new(0, 480, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 8)
					_19.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui
	end

	_8()
end

return {
	["rules"] = {
		range = range,
		price = price,
		title = title,
		Find = {
			BottleCap = 0,
			OldCoin = 1,
			SilverRing = 2,
			Doubloon = 3,
			Crown = 4,
			name = Find_name,
			worth = Find_worth,
			all = Find_all,
		},
	},
	["look"] = {
		find_color = find_color,
	},
	["beach"] = {},
	["comber"] = {},
	["treasure"] = {},
	["detector"] = {},
}
