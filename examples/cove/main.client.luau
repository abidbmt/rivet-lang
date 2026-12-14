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
	local map, files, shift = "1 0 915 368 924 17 925 18 926 17 928 21 929 22 930 23 931 22 932 24 933 22 934 25 935 22 936 26 937 22 938 27 939 22 940 21 942 31 943 32 944 33 945 32 946 34 947 32 948 35 949 32 950 36 951 32 952 37 953 32 954 31 956 68 957 69 958 70 959 69 960 71 961 69 962 72 963 69 964 73 965 69 966 68 968 77 969 78 970 79 971 78 972 80 973 78 974 81 975 78 976 82 977 78 978 77 980 97 981 98 982 97 984 171 985 172 986 173 987 174 988 175 990 177 991 178 992 179 993 178 994 180 995 178 996 181 997 178 998 182 999 178 1000 183 1001 178 1002 177 1004 375 1005 376 1007 378 1008 379 1010 380 1011 381 1013 383 1014 384 1015 385 1021 378 1023 610 1024 611 1030 612 1031 613 1032 615 1033 616 1034 617 1035 618 1037 620 1038 621 1051 615 1053 624 1054 625 1055 626 1056 627 1060 610 1064 743 1066 745 1067 746 1071 745 1075 750 1076 751 1089 752 1090 751 1092 755 1093 756 1094 757 1095 758 1096 759 1097 760 1100 763 1103 764 1104 765 1105 766 1106 767 1107 768 1109 770 1110 771 1114 775 1119 798 1120 799 1121 801 1122 799 1124 808 1125 809 1126 810 1127 811 1129 812 1135 813 1141 814 1142 815 1149 809 1150 815 1152 819 1153 820 1155 822 1157 823 1162 824 1163 825 1164 826 1165 827 1166 828 1167 829 1168 830 1169 822 1170 820 1172 834 1174 835 1175 836 1181 838 1186 839 1189 840 1194 841 1195 842 1196 843 1197 844 1198 845 1199 846 1200 847 1201 848 1202 839 1205 851 1208 852 1213 853 1214 854 1215 855 1216 856 1217 857 1218 858 1219 859 1220 851 1223 862 1225 863 1230 864 1231 865 1233 866 1238 867 1239 868 1240 869 1242 870 1243 871 1250 862 1252 874 1253 875 1256 878 1257 879 1258 880 1259 881 1261 882 1262 883 1264 884 1269 878 1270 888 1271 889 1272 890 1273 891 1275 892 1276 893 1278 894 1283 888 1285 898 1287 899 1288 900 1289 901 1290 902 1291 903 1292 904 1293 905 1294 898 1297 908 1299 909 1305 910 1310 911 1311 912 1312 913 1313 914 1314 915 1315 916 1317 917 1318 918 1325 908 1328 838 1334 0", {"rules.rivet", 0, "look.rivet", 161, "beach.rivet", 185, "comber.rivet", 364, "treasure.rivet", 431, "detector.rivet", 652, "screen.rivet", 792, "main.rivet", 921}, debug.info(1, "l") - 14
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
