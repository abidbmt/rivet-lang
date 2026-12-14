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
	local map, files, shift = "1 0 939 368 948 17 949 18 950 17 952 21 953 22 954 23 955 22 956 24 957 22 958 25 959 22 960 26 961 22 962 27 963 22 964 21 966 31 967 32 968 33 969 32 970 34 971 32 972 35 973 32 974 36 975 32 976 37 977 32 978 31 980 68 981 69 982 70 983 69 984 71 985 69 986 72 987 69 988 73 989 69 990 68 992 77 993 78 994 79 995 78 996 80 997 78 998 81 999 78 1000 82 1001 78 1002 77 1004 97 1005 98 1006 97 1008 171 1009 172 1010 173 1011 174 1012 175 1014 177 1015 178 1016 179 1017 178 1018 180 1019 178 1020 181 1021 178 1022 182 1023 178 1024 183 1025 178 1026 177 1028 375 1029 376 1031 378 1032 379 1034 380 1035 381 1037 383 1038 384 1039 385 1045 378 1047 610 1048 611 1054 612 1055 613 1056 615 1057 616 1058 617 1059 618 1061 620 1062 621 1075 615 1077 624 1078 625 1079 626 1080 627 1084 610 1088 743 1090 745 1091 746 1095 745 1099 750 1100 751 1113 752 1114 751 1116 755 1117 756 1118 757 1119 758 1120 759 1121 760 1124 763 1127 764 1128 765 1129 766 1130 767 1131 768 1133 770 1134 771 1138 775 1143 798 1144 799 1145 801 1146 799 1148 808 1149 809 1150 810 1151 811 1153 812 1159 813 1165 814 1166 815 1173 809 1174 815 1176 819 1177 820 1179 822 1181 823 1186 824 1187 825 1188 826 1189 827 1190 828 1191 829 1192 830 1193 822 1194 820 1196 834 1198 835 1199 836 1205 838 1210 839 1213 840 1218 841 1219 842 1220 843 1221 844 1222 845 1223 846 1224 847 1225 848 1226 839 1229 851 1232 852 1237 853 1238 854 1239 855 1240 856 1241 857 1242 858 1243 859 1244 851 1247 862 1249 863 1254 864 1255 865 1257 866 1262 867 1263 868 1264 869 1266 870 1267 871 1274 862 1276 874 1277 875 1280 878 1281 879 1282 880 1283 881 1285 882 1286 883 1288 884 1293 878 1294 888 1295 889 1296 890 1297 891 1299 892 1300 893 1302 894 1307 888 1309 898 1311 899 1312 900 1313 901 1314 902 1315 903 1316 904 1317 905 1318 898 1321 908 1323 909 1329 910 1334 911 1335 912 1336 913 1337 914 1338 915 1339 916 1341 917 1342 918 1349 908 1352 838 1358 0", {"rules.rivet", 0, "look.rivet", 161, "beach.rivet", 185, "comber.rivet", 364, "treasure.rivet", 431, "detector.rivet", 652, "screen.rivet", 792, "main.rivet", 921}, debug.info(1, "l") - 14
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
local rivet_kids_Detector__Handle = {"BasePart", "Lamp", "PointLight", "Beep", "Sound"}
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

	local cases_Find = {BottleCap = 0, OldCoin = 1, SilverRing = 2, Doubloon = 3, Crown = 4}
	local names_Find = {"BottleCap", "OldCoin", "SilverRing", "Doubloon", "Crown"}

	function rivet_unpack.unearthed(b, x)
		local at = 0
		local xn = 0
		xn += 1
		local a1 = x[xn]
		local a2 = names_Find[buffer.readu8(b, at) + 1]
		return a1, a2
	end

	function rivet_unpack.beep(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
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

local Comber = rivet_mine("Comber", function()
	return {coins = 0, found = 0, level = 1, finds = {}}
end, {
	{"coins", "int", nil},
	{"found", "int", nil},
	{"level", "int", nil},
	{"finds", {key = {cases = {BottleCap = true, OldCoin = true, SilverRing = true, Doubloon = true, Crown = true}}, map = "int"}, nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7])

local function finds()
	return {"BottleCap", "OldCoin", "SilverRing", "Doubloon", "Crown"}
end

local function find_name(find: string)
	if find == "BottleCap" then
		return "Bottle cap"
	elseif find == "OldCoin" then
		return "Old coin"
	elseif find == "SilverRing" then
		return "Silver ring"
	elseif find == "Doubloon" then
		return "Gold doubloon"
	else
		return "Pirate crown"
	end
end

local function worth(find: string)
	if find == "BottleCap" then
		return 1
	elseif find == "OldCoin" then
		return 5
	elseif find == "SilverRing" then
		return 15
	elseif find == "Doubloon" then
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

local function find_color(find: string)
	if find == "BottleCap" then
		return Color3.fromRGB(200, 60, 60)
	elseif find == "OldCoin" then
		return Color3.fromRGB(170, 120, 70)
	elseif find == "SilverRing" then
		return Color3.fromRGB(210, 220, 230)
	elseif find == "Doubloon" then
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

	task.delay(4, rivet_thread("`after` at comber.rivet:19", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

@native local function unearthed(chest, find: string)
	local whole = rivet_wait_kids(chest, nil, rivet_kids_Chest, "treasure.rivet:180")

	if whole == nil then
		return
	end

	local hinge: CFrame = rivet_child_sure(whole, "Base").CFrame * CFrame.new(0, 0.8, 1)
	rivet_child_sure(rivet_child_sure(whole, "Base"), "Glow").Brightness = 3
	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 160, 0, 40)
	billboardgui.StudsOffset = Vector3.new(0, 4, 0)
	billboardgui.AlwaysOnTop = true

	do
		do
			local _1 = Instance.new("TextLabel")
			_1.Text = `+{worth(find)}`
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
		rivet_child_sure(whole, "Prize").CFrame = rivet_child_sure(whole, "Prize").CFrame * CFrame.new(0, 0.12, 0)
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
	local character
	local it___ = Players.LocalPlayer

	if it___ ~= nil then
		character = rivet_as_kids(it___.Character, rivet_kids_Character, false)
	else
		character = nil
	end

	if character == nil then
		return nil
	end

	return rivet_as_kids(character:FindFirstChild("Detector"), rivet_kids_Detector)
end

do
	task.spawn(rivet_thread("`spawn` at detector.rivet:104", @native function()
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
				rivet_child_sure(rivet_child_sure(detector, "Handle"), "Beep").PlaybackSpeed = 0.9 + rate * 0.05
				rivet_child_sure(rivet_child_sure(detector, "Handle"), "Beep"):Play()

				task.delay(0.07, rivet_thread("`after` at detector.rivet:118", function()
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
		return if i <= rate then FAR:Lerp(NEAR, i / 8) else PANEL
	end

	rivet_follow(frame, "BackgroundColor3", _2, rivet_shows[2])

	local function _3()
		return if i <= rate then 0 else 0.5
	end

	rivet_follow(frame, "BackgroundTransparency", _3, rivet_shows[2])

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
	local _5 = finds()
	local find: string = _5[index] or rivet_past_end(_5, index)
	local _6 = Instance.new("TextLabel")

	local function _7()
		return `{find_name(find)}  {Comber.record.finds[find] or 0}`
	end

	rivet_follow(_6, "Text", _7, rivet_shows[4], rivet_shows[7])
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
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:44")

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
					return `{Comber.record.coins} coins    {Comber.record.found} found`
				end

				rivet_follow(_9, "Text", _10, rivet_shows[3], rivet_shows[5])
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
					return `{title(Comber.record.found)}    detector {Comber.record.level}, hears {range(Comber.record.level)} studs`
				end

				rivet_follow(_11, "Text", _12, rivet_shows[5], rivet_shows[6])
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
				return shop_text()
			end

			rivet_follow(shop, "Text", _13, rivet_shows[6])
			shop.Position = UDim2.new(0, 16, 0, 80)
			shop.Size = UDim2.new(0, 240, 0, 34)

			local function _14()
				return if Comber.record.level < 4 and Comber.record.coins >= price(Comber.record.level + 1) then Color3.fromRGB(70, 150, 80) else PANEL
			end

			rivet_follow(shop, "BackgroundColor3", _14, rivet_shows[3], rivet_shows[6])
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

			shop.Activated:Connect(rivet_thread("`on` at screen.rivet:82", function()
				remote_upgrade:FireServer()
			end, true))

			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0, 16, 0, 126)
			frame_.Size = UDim2.new(0, 200, 0, 110)
			frame_.BackgroundTransparency = 1

			do
				do
					for i = 1, #finds() do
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
				return note
			end

			rivet_follow(textlabel, "Text", _17, rivet_shows[1])

			local function _18()
				return note ~= ""
			end

			rivet_follow(textlabel, "Visible", _18, rivet_shows[1])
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

return nil
