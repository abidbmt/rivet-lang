--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1013 390 1022 402 1028 30 1029 38 1030 39 1031 38 1032 40 1033 38 1034 41 1035 38 1036 42 1037 38 1038 43 1039 38 1040 30 1043 48 1044 49 1045 48 1046 50 1047 48 1048 51 1049 48 1050 52 1051 48 1052 53 1053 48 1054 30 1056 75 1057 76 1058 77 1059 76 1060 78 1061 76 1062 79 1063 76 1064 80 1065 76 1066 75 1068 84 1069 85 1070 86 1071 85 1072 87 1073 85 1074 88 1075 85 1076 89 1077 85 1078 84 1080 104 1081 105 1082 104 1084 178 1085 179 1086 180 1087 181 1088 182 1090 184 1091 185 1092 186 1093 185 1094 187 1095 185 1096 188 1097 185 1098 189 1099 185 1100 190 1101 185 1102 184 1104 372 1105 373 1107 375 1108 376 1110 377 1111 378 1113 380 1114 381 1115 382 1121 375 1123 618 1124 619 1130 620 1132 621 1133 623 1134 624 1135 625 1136 626 1138 628 1139 629 1141 630 1142 631 1143 632 1144 633 1145 634 1146 635 1147 636 1148 629 1152 623 1154 640 1155 641 1156 642 1158 643 1162 618 1166 749 1167 750 1173 751 1174 750 1176 754 1177 755 1178 756 1179 757 1181 759 1182 760 1183 761 1186 764 1189 765 1190 766 1191 767 1192 768 1193 769 1194 770 1196 772 1197 773 1201 777 1206 800 1207 801 1208 803 1209 801 1211 810 1212 811 1213 812 1214 813 1216 814 1226 815 1236 816 1237 817 1244 811 1245 817 1247 821 1248 822 1250 823 1255 824 1256 825 1257 826 1258 827 1259 828 1260 829 1261 830 1262 822 1263 821 1265 834 1267 835 1268 836 1274 838 1278 839 1281 840 1286 841 1287 842 1288 843 1289 844 1290 845 1291 846 1292 847 1293 848 1294 839 1297 851 1300 852 1305 853 1306 854 1307 855 1308 856 1309 857 1310 858 1311 859 1312 851 1315 862 1317 863 1322 864 1323 865 1325 866 1334 867 1335 868 1336 869 1338 870 1339 871 1346 862 1348 874 1349 875 1352 878 1353 879 1354 880 1355 881 1357 882 1358 883 1361 884 1366 878 1367 888 1368 889 1369 890 1370 891 1372 892 1373 893 1375 894 1380 888 1382 898 1384 899 1385 900 1386 901 1387 902 1388 903 1389 904 1390 905 1391 898 1394 908 1397 909 1403 910 1408 911 1409 912 1410 913 1411 914 1412 915 1413 916 1415 917 1416 918 1423 908 1424 838 1430 0", {"rivet/random.rivet", 0, "rules.rivet", 25, "look.rivet", 168, "beach.rivet", 192, "rivet/note.rivet", 371, "comber.rivet", 385, "treasure.rivet", 441, "detector.rivet", 668, "screen.rivet", 794, "main.rivet", 921}, debug.info(1, "l") - 9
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
	rivet_set(), -- Comber.coins
	rivet_set(), -- Comber.finds
	rivet_set(), -- Comber.found
	rivet_set(), -- Comber.level
	rivet_set(), -- Digger.heard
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
}, rivet_shows[2], rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[7])

local Digger = rivet_mine("Digger", function()
	return {heard = 0}
end, {
	{"heard", "int", nil},
}, rivet_shows[6])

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
	local whole = rivet_wait_kids(chest, nil, rivet_kids_Chest, "treasure.rivet:178")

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

local function held()
	local character = rivet_as_kids((Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Character, rivet_kids_Character, false)

	if character == nil then
		return nil
	end

	return rivet_as_kids(character:FindFirstChild("Detector"), rivet_kids_Detector)
end

do
	task.spawn(rivet_thread("`spawn` at detector.rivet:87", @native function()
		while true do
			local rate: number = Digger.record.heard

			if rate == 0 then
				task.wait(0.1)
				continue
			end

			local detector = held()

			if detector ~= nil then
				local lamp = rivet_child_sure(rivet_child_sure(detector, "Handle"), "Lamp")
				lamp.Color = FAR:Lerp(NEAR, rate / 8)
				lamp.Brightness = 5
				local beep = rivet_asset(asset_Detecting.beep, rivet_child_sure(detector, "Handle"))
				beep.PlaybackSpeed = 0.9 + rate * 0.05
				rivet_sound_play(beep)

				task.delay(0.07, rivet_thread("`after` at detector.rivet:104", function()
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
		if i <= Digger.record.heard then
			frame.BackgroundColor3 = FAR:Lerp(NEAR, i / 8)
		else
			frame.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(frame, _2, rivet_shows[6])

	local function _3()
		if i <= Digger.record.heard then
			frame.BackgroundTransparency = 0
		else
			frame.BackgroundTransparency = 0.5
		end
	end

	rivet_follow(frame, _3, rivet_shows[6])

	do
		do
			local _4 = Instance.new("UICorner")
			_4.CornerRadius = UDim.new(0, 4)
			_4.Parent = frame
		end
	end

	return frame
end

local function journal_row(find: number, index: number)
	local _5 = Instance.new("TextLabel")

	local function _6()
		_5.Text = `{Find_name(find)}  {Comber.record.finds[find] or 0}`
	end

	rivet_follow(_5, _6, rivet_shows[3], rivet_shows[7])
	_5.Position = UDim2.new(0, 0, 0, (index - 1) * 22)
	_5.Size = UDim2.new(1, 0, 0, 20)
	_5.BackgroundTransparency = 1
	_5.TextColor3 = find_color(find)
	_5.TextStrokeTransparency = 0.5
	_5.TextScaled = true
	_5.TextXAlignment = Enum.TextXAlignment.Left
	return _5
end

do
	local function _7()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:42")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Cove"
		screengui.ResetOnSpawn = false

		do
			local _8 = Instance.new("TextLabel")

			local function _9()
				_8.Text = `{Comber.record.coins} coins    {Comber.record.found} found`
			end

			rivet_follow(_8, _9, rivet_shows[2], rivet_shows[4])
			_8.Position = UDim2.new(0, 16, 0, 16)
			_8.Size = UDim2.new(0, 320, 0, 32)
			_8.BackgroundTransparency = 1
			_8.TextColor3 = GOLD
			_8.TextStrokeTransparency = 0.4
			_8.TextScaled = true
			_8.TextXAlignment = Enum.TextXAlignment.Left
			_8.Font = Enum.Font.BuilderSansBold
			_8.Parent = screengui
		end

		do
			local _10 = Instance.new("TextLabel")

			local function _11()
				_10.Text = `{title(Comber.record.found)}    detector {Comber.record.level}, hears {range(Comber.record.level)} studs`
			end

			rivet_follow(_10, _11, rivet_shows[4], rivet_shows[5])
			_10.Position = UDim2.new(0, 16, 0, 50)
			_10.Size = UDim2.new(0, 420, 0, 22)
			_10.BackgroundTransparency = 1
			_10.TextColor3 = LIGHT
			_10.TextStrokeTransparency = 0.5
			_10.TextScaled = true
			_10.TextXAlignment = Enum.TextXAlignment.Left
			_10.Parent = screengui
		end

		local shop = Instance.new("TextButton")

		local function _12()
			shop.Text = shop_text()
		end

		rivet_follow(shop, _12, rivet_shows[5])
		shop.Position = UDim2.new(0, 16, 0, 80)
		shop.Size = UDim2.new(0, 240, 0, 34)

		local function _13()
			if Comber.record.level < 4 and Comber.record.coins >= price(Comber.record.level + 1) then
				shop.BackgroundColor3 = Color3.fromRGB(70, 150, 80)
			else
				shop.BackgroundColor3 = PANEL
			end
		end

		rivet_follow(shop, _13, rivet_shows[2], rivet_shows[5])
		shop.BackgroundTransparency = 0.15
		shop.TextColor3 = LIGHT
		shop.TextScaled = true

		do
			do
				local _14 = Instance.new("UICorner")
				_14.CornerRadius = UDim.new(0, 8)
				_14.Parent = shop
			end
		end

		shop.Parent = screengui

		shop.Activated:Connect(rivet_thread("`on` at screen.rivet:80", function()
			remote_upgrade:FireServer()
		end, true))

		local frame_ = Instance.new("Frame")
		frame_.Position = UDim2.new(0, 16, 0, 126)
		frame_.Size = UDim2.new(0, 200, 0, 110)
		frame_.BackgroundTransparency = 1

		do
			do
				for i: number = 1, 5 do
					local find: number = i - 1
					journal_row(find, i).Parent = frame_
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
			local _15 = Instance.new("TextLabel")
			_15.Text = "Hold the detector (1) and walk: it beeps faster near treasure. Click to dig."
			_15.Position = UDim2.new(0.5, -300, 1, -112)
			_15.Size = UDim2.new(0, 600, 0, 20)
			_15.BackgroundTransparency = 1
			_15.TextColor3 = LIGHT
			_15.TextStrokeTransparency = 0.6
			_15.TextScaled = true
			_15.Parent = screengui
		end

		local textlabel = Instance.new("TextLabel")
		textlabel.RichText = true

		local function _16()
			textlabel.Text = note
		end

		rivet_follow(textlabel, _16, rivet_shows[1])

		local function _17()
			textlabel.Visible = note ~= ""
		end

		rivet_follow(textlabel, _17, rivet_shows[1])
		textlabel.Position = UDim2.new(0.5, -240, 1, -200)
		textlabel.Size = UDim2.new(0, 480, 0, 36)
		textlabel.BackgroundColor3 = PANEL
		textlabel.BackgroundTransparency = 0.2
		textlabel.TextColor3 = LIGHT
		textlabel.TextScaled = true

		do
			do
				local _18 = Instance.new("UICorner")
				_18.CornerRadius = UDim.new(0, 8)
				_18.Parent = textlabel
			end
		end

		textlabel.Parent = screengui
		screengui.Parent = gui
	end

	_7()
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
		},
	},
	["look"] = {
		find_color = find_color,
	},
	["beach"] = {},
	["comber"] = {},
	["treasure"] = {},
}
