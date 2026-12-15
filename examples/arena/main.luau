--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local StarterPack = game:GetService("StarterPack")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 829 179 833 0 836 162 846 25 847 26 848 27 849 28 855 30 859 39 860 40 862 42 866 43 873 44 876 45 880 49 882 42 886 52 887 42 889 57 890 58 892 60 893 61 899 63 900 64 904 68 909 69 910 68 912 72 913 73 919 74 920 73 922 82 924 103 925 109 926 110 927 109 928 111 929 109 930 112 931 109 932 103 934 117 935 118 936 119 937 118 938 120 939 118 940 121 941 118 942 122 943 118 944 117 946 127 948 128 949 129 950 130 951 131 952 132 953 133 954 134 955 135 956 127 958 138 959 139 961 141 963 142 964 143 965 144 966 146 967 147 968 148 969 149 970 141 973 153 975 154 976 155 977 156 978 157 979 153 981 161 982 162 987 163 989 164 990 165 991 166 992 167 993 168 994 169 995 163 999 162 1002 174 1003 175 1004 176 1006 179 1016 180 1029 202 1031 204 1032 205 1038 206 1039 207 1041 209 1042 210 1045 213 1046 210 1048 216 1049 217 1051 219 1052 220 1055 221 1059 225 1060 226 1063 227 1067 236 1068 227 1070 239 1071 240 1074 241 1077 244 1079 246 1080 247 1083 250 1089 251 1095 252 1097 253 1100 256 1101 257 1102 258 1103 259 1104 260 1105 261 1106 262 1107 263 1108 264 1109 265 1110 266 1111 267 1113 270 1114 271 1118 276 1119 277 1121 278 1122 279 1123 280 1124 281 1125 282 1126 278 1127 285 1128 286 1129 287 1130 288 1131 289 1132 290 1134 291 1135 292 1143 285 1144 295 1149 296 1150 277 1151 299 1154 302 1155 303 1158 306 1159 307 1160 308 1161 309 1164 312 1166 313 1168 315 1169 316 1172 319 1178 320 1179 321 1180 323 1183 324 1184 325 1186 327 1187 328 1192 334 1193 335 1194 336 1195 337 1198 340 1199 341 1200 342 1202 344 1203 345 1207 349 1225 361 1227 363 1228 364 1230 366 1231 367 1232 368 1235 371 1237 373 1238 374 1242 378 1245 381 1246 382 1247 383 1249 385 1250 386 1253 389 1255 391 1256 392 1257 393 1258 394 1259 395 1260 396 1261 397 1262 398 1263 399 1264 400 1265 401 1266 404 1269 413 1270 414 1272 415 1275 418 1303 420 1309 421 1315 422 1316 424 1319 425 1322 428 1323 429 1328 431 1329 432 1331 433 1333 434 1337 419 1340 438 1341 439 1343 441 1344 442 1346 443 1348 445 1349 446 1352 447 1355 450 1356 451 1357 452 1358 453 1359 454 1363 458 1364 459 1368 463 1386 466 1387 467 1388 468 1389 469 1390 470 1393 0", {"rivet/note.rivet", 0, "rivet/hits.rivet", 14, "main.rivet", 75}, debug.info(1, "l") - 11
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

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`).
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
			row = row[1]
		end

		row[1] = first
		rivet_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
	end)

	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = rivet_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1

		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))

			if read[1] and read[2] then
				values, first = read, 3
			end
		end

		local out = {}

		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end

		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end

					row = row[1]
				end

				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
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

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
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
	false,
	false,
	rivet_set(), -- Fighter.kills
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_cast = Instance.new("RemoteEvent")
remote_cast.Name = "cast"
remote_cast.Parent = rivet_remotes
local remote_cooled = Instance.new("RemoteEvent")
remote_cooled.Name = "cooled"
remote_cooled.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return function(player)
		local now = os.clock()
		local bucket = buckets[player]

		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end

		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now

		if calls < 1 then
			bucket[1] = calls
			return false
		end

		bucket[1] = calls - 1
		return true
	end
end

local remote_cast_limit = rivet_limit(6)
local rivet_readuint, rivet_readint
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

	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.cast(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 13 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 2 then
			return false
		end

		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))

		if (a2.X + a2.Y + a2.Z) * 0 ~= 0 then
			return false
		end

		return true, a1, a2
	end

	function rivet_pack.cooled(a1, a2)
		local out, at = buffer.create(9), 0
		buffer.writeu8(out, at, a1)
		buffer.writef64(out, at + 1, a2)
		return out
	end
end

local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string })
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Fighter = rivet_per_player(function()
	return {kills = 0, ready = {}}
end, { "kills", "ready" })

rivet_per_player_start()
local player_of, distance

local function rivet_show_Ability(value: number)
	if value == 0 then
		return "Sword"
	elseif value == 1 then
		return "Fireball"
	else
		return "Heal"
	end
end

local function ray(from: vector, to: vector, except: {any})
	local params: RaycastParams = RaycastParams.new()
	params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, params)

	if found == nil then
		return nil
	end

	local found_Instance = found.Instance
	return {part = found_Instance, at = found.Position, normal = found.Normal, player = player_of(found_Instance)}
end

@native function player_of(part)
	local at = part.Parent

	while true do
		local here = at

		if here ~= nil then
			local body = here

			if not body:IsA("Model") then
				body = nil
			end

			if body ~= nil then
				local player = Players:GetPlayerFromCharacter(body)

				if player ~= nil then
					return player
				end
			end

			at = here.Parent
		else
			break
		end
	end

	return nil
end

@native local function players_near(at: vector, reach: number, except: {any})
	local near: {any} = {}

	for _, player in Players:GetPlayers() do
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body == nil then
			continue
		end

		if rivet_child_sure(body, "Humanoid").Health > 0 and vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at) <= reach and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
		end
	end

	local function _1(a, b)
		return distance(a, at) < distance(b, at)
	end

	rivet_sort(near, _1)
	return near
end

function distance(player, at: vector)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return math.huge
	end

	return vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at)
end

local DUMMY_SPOTS: {any} = {Vector3.new(24, 1, 0), Vector3.new(-24, 1, 0), Vector3.new(0, 1, 24), Vector3.new(0, 1, -24)}

local function Ability_cooldown(self: number)
	if self == 0 then
		return 0.5
	elseif self == 1 then
		return 1.5
	else
		return 8
	end
end

local function ability_named(name: string)
	if name == "Sword" then
		return 0
	elseif name == "Fireball" then
		return 1
	elseif name == "Heal" then
		return 2
	else
		return nil
	end
end

do
	local _2 = Instance.new("Part")
	_2.Name = "Arena"
	_2.Shape = Enum.PartType.Cylinder
	_2.Size = Vector3.new(1, 120, 120)
	_2.CFrame = CFrame.new(Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	_2.Color = Color3.fromRGB(90, 90, 110)
	_2.Material = Enum.Material.Slate
	_2.Anchored = true
	_2.Parent = workspace
end

for i = 1, 24 do
	local angle: number = i * math.pi / 12

	do
		local _3 = Instance.new("Part")
		_3.Name = "Wall"
		_3.Size = Vector3.new(2, 6, 60 * math.pi / 12 + 1)
		_3.CFrame = CFrame.new(Vector3.new(math.cos(angle) * 60, 4, math.sin(angle) * 60)) * CFrame.Angles(0, -angle, 0)
		_3.Color = Color3.fromRGB(60, 60, 75)
		_3.Material = Enum.Material.Brick
		_3.Anchored = true
		_3.Parent = workspace
	end
end

do
	local _4 = Instance.new("SpawnLocation")
	_4.Size = Vector3.new(8, 1, 8)
	_4.Position = Vector3.new(0, 1.5, 0)
	_4.Anchored = true
	_4.Parent = workspace
end

local function give(ability: number, handle: Color3)
	local tool_ = Instance.new("Tool")
	tool_.Name = rivet_show_Ability(ability)
	tool_.CanBeDropped = false

	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Handle"
			_5.Size = Vector3.new(0.6, 0.6, 2)
			_5.Color = handle
			_5.Material = Enum.Material.Neon
			_5.CanCollide = false
			_5.Massless = true
			_5.Parent = tool_
		end
	end

	tool_.Parent = StarterPack
end

give(0, Color3.fromRGB(220, 220, 240))
give(1, Color3.fromRGB(255, 120, 30))
give(2, Color3.fromRGB(80, 230, 120))

Fighter.added:Connect(rivet_thread("`on` at main.rivet:104", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _6 = Instance.new("Folder")
		_6.Name = "leaderstats"
		_6.Parent = rivet_player
		rivet_board = _6
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Kills"

		local function _8()
			_7.Value = rivet_it.kills
		end

		rivet_follow(_7, _8, rivet_shows[3])
		_7.Parent = rivet_board
	end
end, true))

local dummies: {any} = {}

@native local function body_of(player)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return nil
	end

	local humanoid = rivet_child_sure(character, "Humanoid")
	local root = rivet_child_sure(character, "HumanoidRootPart")

	if humanoid.Health <= 0 then
		return nil
	end

	return {name = player.Name, humanoid = humanoid, root = root, player = player}
end

@native local function bodies()
	local found: {any} = {}

	for _, player in Players:GetPlayers() do
		local body: {any}? = body_of(player)

		if body ~= nil then
			table.insert(found, body)
		end
	end

	for _, dummy: {any} in dummies do
		local dummy_humanoid = dummy.humanoid

		if dummy_humanoid.Health > 0 then
			table.insert(found, {name = "a dummy", humanoid = dummy_humanoid, root = dummy.root, player = nil})
		end
	end

	return found
end

@native local function hurt(body: {any}, amount: number, by)
	local body_humanoid = body.humanoid

	if body_humanoid.Health <= 0 then
		return
	end

	body_humanoid:TakeDamage(amount)

	if body_humanoid.Health > 0 then
		return
	end

	local killer = by

	if killer == nil then
		return
	end

	local fighter: {any} = Fighter.of[killer]

	if fighter == nil then
		return
	end

	fighter.kills += 1
	rivet_show(rivet_shows[3])
	remote_tell:FireAllClients(killer.Name .. " defeated " .. body.name)
end

@native local function flash(at: vector, color: Color3, size: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.15, rivet_thread("`after` at main.rivet:195", function()
		part:Destroy()
	end, true))
end

@native local function spawn_dummy(home: vector)
	local model = Instance.new("Model")
	model.Name = "Dummy"
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.4, 1.4, 1.4)
	head.CFrame = CFrame.new(home + Vector3.new(0, 4.7, 0))
	head.Color = Color3.fromRGB(230, 200, 150)
	head.Parent = model
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 4, 1)
	root.CFrame = CFrame.new(home + Vector3.new(0, 2, 0))
	root.Color = Color3.fromRGB(170, 120, 70)
	root.Anchored = true

	do
		do
			local _9 = Instance.new("WeldConstraint")
			_9.Part0 = root
			_9.Part1 = head
			_9.Parent = root
		end
	end

	root.Parent = model
	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = 60
	humanoid.Health = 60
	humanoid.RequiresNeck = false
	humanoid.Parent = model
	model.PrimaryPart = root
	model.Parent = workspace
	table.insert(dummies, {home = home, model = model, humanoid = humanoid, root = root, next_swing = 0})
end

for _, spot: vector in DUMMY_SPOTS do
	spawn_dummy(spot)
end

@native local function step_dummies(now: number, dt: number)
	for _, dummy: {any} in dummies do
		if dummy.humanoid.Health <= 0 then
			continue
		end

		local dummy_root = dummy.root
		local at: vector = dummy_root.Position
		local near: {any} = players_near(at, 40, {})

		if #near == 0 then
			continue
		end

		local target: {any} = body_of(near[1])

		if target == nil then
			continue
		end

		local offset: vector = target.root.Position - at
		local flat: vector = Vector3.new(offset.X, 0, offset.Z)
		local flat_Magnitude: number = vector.magnitude(flat)

		if flat_Magnitude > 4 then
			local next: vector = at + vector.normalize(flat) * math.min(8 * dt, flat_Magnitude - 4)
			dummy_root.CFrame = CFrame.lookAt(next, next + flat)
		elseif now >= dummy.next_swing then
			dummy.next_swing = now + 1.5
			hurt(target, 5, nil)
		end
	end
end

@native local function clear_dummies()
	for _, dummy: {any} in dummies do
		if dummy.humanoid.Health > 0 then
			continue
		end

		flash(dummy.root.Position, Color3.fromRGB(120, 120, 120), 5)
		dummy.model:Destroy()
		local home: vector = dummy.home

		task.delay(6, rivet_thread("`after` at main.rivet:269", function()
			spawn_dummy(home)
		end, true))
	end

	do
		local _10 = 0

		for _11 = 1, #dummies do
			local dummy = dummies[_11]

			if dummy.humanoid.Health > 0 then
				_10 += 1
				dummies[_10] = dummy
			end
		end

		for _11 = #dummies, _10 + 1, -1 do
			dummies[_11] = nil
		end
	end
end

local fireballs: {any} = {}

@native local function swing(player, body: {any})
	local front: vector = body.root.CFrame.LookVector

	for _, other: {any} in bodies() do
		if other.humanoid == body.humanoid then
			continue
		end

		local offset: vector = other.root.Position - body.root.Position

		if vector.magnitude(offset) <= 8 and vector.dot(vector.normalize(offset), front) > 0.3 then
			hurt(other, 25, player)
		end
	end

	flash(body.root.Position + front * 4, Color3.fromRGB(230, 230, 255), 4)
end

local function throw(player, body: {any}, at: vector)
	local from: vector = body.root.Position + Vector3.new(0, 1, 0)
	local aim: vector = at - from

	if vector.magnitude(aim) < 0.5 then
		return
	end

	local aim_Unit: vector = vector.normalize(aim)
	local start: vector = from + aim_Unit * 3
	local part = Instance.new("Part")
	part.Name = "Fireball"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(1.6, 1.6, 1.6)
	part.CFrame = CFrame.new(start)
	part.Color = Color3.fromRGB(255, 120, 30)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace
	table.insert(fireballs, {part = part, position = start, velocity = aim_Unit * 70, owner = player, ends = os.clock() + 1.5})
end

local function heal(body: {any})
	local body_humanoid_ = body.humanoid
	body_humanoid_.Health = math.min(body_humanoid_.MaxHealth, body_humanoid_.Health + 35)
	flash(body.root.Position, Color3.fromRGB(80, 230, 120), 6)
end

local function cast(player, rivet_b)
	if not remote_cast_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 13 then
		return
	end

	local rivet_at = 0
	local ability = buffer.readu8(rivet_b, rivet_at)

	if ability > 2 then
		return
	end

	local at = vector.create(buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9))

	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	local body: {any} = body_of(player)

	if body == nil then
		return
	end

	local now: number = os.clock()
	local fighter_ready: {any} = fighter.ready

	if now < (fighter_ready[ability] or 0) then
		return
	end

	fighter_ready[ability] = now + Ability_cooldown(ability)
	local _12 = buffer.create(9)
	buffer.writeu8(_12, 0, ability)
	buffer.writef64(_12, 1, Ability_cooldown(ability))
	remote_cooled:FireClient(player, _12)

	if ability == 0 then
		swing(player, body)
	elseif ability == 1 then
		throw(player, body, at)
	else
		heal(body)
	end
end

remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", cast, true, nil, 1))
rivet_said[1] = {"cast", rivet_unpack.cast, {"Sword", "Fireball", "Heal"}, "v"}

@native local function step_fireballs(now: number, dt: number)
	local targets: {any} = bodies()

	for _, ball: {any} in fireballs do
		local ball_position: vector = ball.position + ball.velocity * dt
		ball.position = ball_position
		ball.part.CFrame = CFrame.new(ball_position)

		for _, body: {any} in targets do
			local ball_owner = ball.owner

			if body.player == ball_owner then
				continue
			end

			if vector.magnitude(body.root.Position - ball.position) <= 3 then
				hurt(body, 30, ball_owner)
				flash(ball.position, Color3.fromRGB(255, 160, 40), 7)
				ball.ends = 0
				break
			end
		end

		if now >= ball.ends then
			ball.part:Destroy()
		end
	end

	do
		local _13 = 0

		for _14 = 1, #fireballs do
			local ball = fireballs[_14]

			if now < ball.ends then
				_13 += 1
				fireballs[_13] = ball
			end
		end

		for _14 = #fireballs, _13 + 1, -1 do
			fireballs[_14] = nil
		end
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:391", @native function(dt: number)
	local now: number = os.clock()
	step_dummies(now, dt)
	step_fireballs(now, dt)
	clear_dummies()
end, true))

return nil
