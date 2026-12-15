--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local StarterPack = game:GetService("StarterPack")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 917 179 921 0 924 162 934 24 936 28 937 29 938 30 944 32 948 41 949 42 951 44 955 45 962 46 965 47 969 51 971 44 975 54 976 44 978 59 979 60 980 61 982 63 983 64 989 65 991 67 992 68 993 69 997 73 1002 74 1003 73 1005 82 1007 103 1008 109 1009 110 1010 109 1011 111 1012 109 1013 112 1014 109 1015 103 1017 117 1018 118 1019 119 1020 118 1021 120 1022 118 1023 121 1024 118 1025 122 1026 118 1027 117 1029 127 1031 128 1032 129 1033 130 1034 131 1035 132 1036 133 1037 134 1038 135 1039 127 1041 138 1042 139 1044 141 1046 142 1047 143 1048 144 1049 146 1050 147 1051 148 1052 149 1053 141 1056 153 1058 154 1059 155 1060 156 1061 157 1062 153 1064 161 1065 162 1070 163 1072 164 1073 165 1074 166 1075 167 1076 168 1077 169 1078 163 1082 162 1085 174 1086 175 1087 176 1089 179 1099 180 1112 202 1114 204 1115 205 1121 206 1122 207 1124 209 1125 210 1128 213 1129 210 1131 216 1132 217 1134 219 1135 220 1138 221 1142 225 1143 226 1146 227 1150 236 1151 227 1153 239 1154 240 1157 241 1160 244 1162 246 1163 247 1166 250 1172 251 1178 252 1180 253 1183 256 1184 257 1185 258 1186 259 1187 260 1188 261 1189 262 1190 263 1191 264 1192 265 1193 266 1194 267 1196 270 1197 271 1201 276 1202 277 1204 279 1205 280 1206 281 1207 282 1208 283 1209 284 1210 285 1211 288 1212 289 1213 290 1214 291 1215 292 1216 293 1218 296 1225 297 1230 298 1231 299 1232 300 1235 303 1236 304 1239 307 1240 308 1241 309 1242 310 1245 313 1247 314 1249 316 1250 317 1253 320 1259 321 1260 322 1261 324 1264 325 1265 326 1267 328 1268 329 1273 335 1274 336 1275 337 1276 338 1279 341 1280 342 1281 343 1283 345 1284 346 1288 350 1306 362 1308 364 1309 365 1311 367 1312 368 1313 369 1316 372 1318 374 1319 375 1323 379 1326 382 1327 383 1328 384 1330 386 1331 387 1334 390 1336 392 1337 393 1338 394 1339 395 1340 396 1341 397 1342 398 1343 399 1344 400 1345 401 1346 402 1347 405 1350 414 1351 415 1353 416 1356 419 1384 421 1390 422 1396 423 1397 425 1400 426 1403 429 1404 430 1409 432 1410 433 1412 434 1414 435 1418 420 1421 439 1422 440 1424 442 1425 443 1427 444 1429 446 1430 447 1433 448 1436 451 1437 452 1438 453 1439 454 1440 455 1444 459 1445 460 1449 464 1467 467 1468 468 1469 469 1470 470 1471 471 1474 0", {"rivet/note.rivet", 0, "rivet/hits.rivet", 14, "main.rivet", 75}, debug.info(1, "l") - 11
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
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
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
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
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

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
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

local function rivet_is_Character(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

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
local player_of

local function rivet_show_Ability(value: number)
	if value == 0 then
		return "Sword"
	elseif value == 1 then
		return "Fireball"
	else
		return "Heal"
	end
end

local params: RaycastParams = RaycastParams.new()

local function ray(from: vector, to: vector, except: {any})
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
	local away: {any} = {}

	for _, player in rivet_playing() do
		local body, _1, _2 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_2.Position - at)

		if distance <= reach and _1.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _3(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _3)
	return near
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
	local _4 = Instance.new("Part")
	_4.Name = "Arena"
	_4.Shape = Enum.PartType.Cylinder
	_4.Size = Vector3.new(1, 120, 120)
	_4.CFrame = CFrame.new(Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	_4.Color = Color3.fromRGB(90, 90, 110)
	_4.Material = Enum.Material.Slate
	_4.Anchored = true
	_4.Parent = workspace
end

for i = 1, 24 do
	local angle: number = i * math.pi / 12

	do
		local _5 = Instance.new("Part")
		_5.Name = "Wall"
		_5.Size = Vector3.new(2, 6, 60 * math.pi / 12 + 1)
		_5.CFrame = CFrame.new(Vector3.new(math.cos(angle) * 60, 4, math.sin(angle) * 60)) * CFrame.Angles(0, -angle, 0)
		_5.Color = Color3.fromRGB(60, 60, 75)
		_5.Material = Enum.Material.Brick
		_5.Anchored = true
		_5.Parent = workspace
	end
end

do
	local _6 = Instance.new("SpawnLocation")
	_6.Size = Vector3.new(8, 1, 8)
	_6.Position = Vector3.new(0, 1.5, 0)
	_6.Anchored = true
	_6.Parent = workspace
end

local function give(ability: number, handle: Color3)
	local tool_ = Instance.new("Tool")
	tool_.Name = rivet_show_Ability(ability)
	tool_.CanBeDropped = false

	do
		do
			local _7 = Instance.new("Part")
			_7.Name = "Handle"
			_7.Size = Vector3.new(0.6, 0.6, 2)
			_7.Color = handle
			_7.Material = Enum.Material.Neon
			_7.CanCollide = false
			_7.Massless = true
			_7.Parent = tool_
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
		local _8 = Instance.new("Folder")
		_8.Name = "leaderstats"
		_8.Parent = rivet_player
		rivet_board = _8
	end

	do
		local _9 = Instance.new("IntValue")
		_9.Name = "Kills"

		local function _10()
			_9.Value = rivet_it.kills
		end

		rivet_follow(_9, _10, rivet_shows[3])
		_9.Parent = rivet_board
	end
end, true))

local dummies: {any} = {}

@native local function body_of(player)
	local character, _11, _12 = rivet_is_Character(player.Character, false)

	if character == nil then
		return nil
	end

	local humanoid = _11
	local root = _12

	if humanoid.Health <= 0 then
		return nil
	end

	return {name = player.Name, humanoid = humanoid, root = root, player = player}
end

@native local function bodies()
	local found: {any} = {}

	for _, player in rivet_playing() do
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
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 4, 1)
	root.CFrame = CFrame.new(home + Vector3.new(0, 2, 0))
	root.Color = Color3.fromRGB(170, 120, 70)
	root.Anchored = true
	root.Parent = model
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.4, 1.4, 1.4)
	head.CFrame = CFrame.new(home + Vector3.new(0, 4.7, 0))
	head.Color = Color3.fromRGB(230, 200, 150)
	head.Parent = model

	do
		local _13 = Instance.new("WeldConstraint")
		_13.Part0 = root
		_13.Part1 = head
		_13.Parent = root
	end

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

		task.delay(6, rivet_thread("`after` at main.rivet:270", function()
			spawn_dummy(home)
		end, true))
	end

	do
		local _14 = 0

		for _15 = 1, #dummies do
			local dummy = dummies[_15]

			if dummy.humanoid.Health > 0 then
				_14 += 1
				dummies[_14] = dummy
			end
		end

		for _15 = #dummies, _14 + 1, -1 do
			dummies[_15] = nil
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
	local _16 = buffer.create(9)
	buffer.writeu8(_16, 0, ability)
	buffer.writef64(_16, 1, Ability_cooldown(ability))
	remote_cooled:FireClient(player, _16)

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
		local _17 = 0

		for _18 = 1, #fireballs do
			local ball = fireballs[_18]

			if now < ball.ends then
				_17 += 1
				fireballs[_17] = ball
			end
		end

		for _18 = #fireballs, _17 + 1, -1 do
			fireballs[_18] = nil
		end
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:392", @native function(dt: number)
	local now: number = os.clock()
	step_dummies(now, dt)
	step_fireballs(now, dt)
	clear_dummies()
end, true))

return nil
