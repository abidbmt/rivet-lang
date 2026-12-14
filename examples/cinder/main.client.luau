--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1140 310 1150 6 1151 8 1152 9 1153 10 1154 11 1155 12 1156 13 1158 232 1159 233 1160 232 1162 247 1163 248 1166 249 1169 252 1170 253 1173 256 1175 258 1176 259 1179 262 1180 259 1182 318 1183 319 1185 321 1186 322 1188 323 1189 324 1191 326 1192 327 1193 328 1199 321 1200 380 1211 383 1212 384 1216 385 1217 384 1218 386 1219 384 1220 387 1221 384 1223 388 1224 384 1226 389 1227 384 1228 383 1230 794 1231 795 1247 794 1249 798 1250 799 1251 798 1253 802 1254 803 1255 804 1256 805 1260 809 1261 805 1263 812 1264 813 1265 814 1266 815 1270 819 1271 815 1273 822 1274 823 1275 822 1277 834 1278 835 1279 836 1282 839 1283 840 1286 843 1287 840 1289 846 1290 847 1291 846 1293 850 1295 851 1296 852 1302 854 1307 855 1310 856 1315 857 1316 858 1317 859 1318 860 1319 861 1320 862 1321 863 1322 864 1323 855 1326 867 1327 868 1328 869 1329 870 1330 871 1332 872 1333 873 1339 875 1342 876 1347 877 1348 878 1349 879 1351 880 1356 881 1357 882 1358 875 1361 885 1364 886 1369 887 1370 888 1371 889 1372 890 1373 891 1374 885 1378 867 1379 895 1381 896 1387 897 1392 898 1393 899 1395 900 1400 901 1401 902 1402 903 1403 904 1405 905 1406 906 1413 895 1415 909 1416 910 1419 913 1420 914 1422 915 1427 916 1428 917 1429 918 1430 919 1431 920 1432 921 1434 922 1435 923 1442 913 1444 926 1445 927 1448 930 1450 931 1455 932 1456 933 1457 934 1458 935 1460 936 1461 937 1467 938 1473 940 1475 941 1476 942 1477 943 1478 944 1479 945 1480 946 1481 940 1484 949 1487 950 1489 951 1490 952 1491 953 1492 954 1493 955 1494 950 1503 930 1505 960 1507 961 1508 962 1509 963 1510 964 1511 965 1512 966 1513 967 1514 960 1517 970 1519 971 1525 972 1530 973 1531 974 1532 975 1533 976 1534 977 1535 978 1537 979 1538 980 1545 970 1548 854 1550 984 1551 985 1552 986 1560 0", {"look.rivet", 0, "courtyard.rivet", 13, "rules.rivet", 159, "keeper.rivet", 306, "round.rivet", 356, "screen.rivet", 788, "main.rivet", 989}, debug.info(1, "l") - 15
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
	rivet_set(), -- round
	rivet_set(), -- Keeper.coins
	rivet_set(), -- Keeper.wins
	rivet_set(), -- Round.flaring
	rivet_set(), -- Round.holder
	rivet_set(), -- Round.out
	rivet_set(), -- Round.playing
	rivet_set(), -- Round.ready
	rivet_set(), -- Round.seconds
	rivet_set(), -- Round.stage
	rivet_set(), -- the items of every [string]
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

local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Starting = table.freeze({"Starting"})
local Stage_Burning = table.freeze({"Burning"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_ready = rivet_remotes:WaitForChild("ready")
local remote_pass = rivet_remotes:WaitForChild("pass")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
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

	local cases_Stage = {Waiting = 0, Starting = 1, Burning = 2, Flared = 3, Won = 4}
	local names_Stage = {"Waiting", "Starting", "Burning", "Flared", "Won"}

	@native function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local c2 = names_Stage[buffer.readu8(b, at) + 1]
			at += 1
			local v1

			if c2 == "Waiting" then
				v1 = Stage_Waiting
			elseif c2 == "Starting" then
				v1 = Stage_Starting
			elseif c2 == "Burning" then
				v1 = Stage_Burning
			elseif c2 == "Flared" then
				local n4
				n4, at = readuint(b, at, len)
				local v3 = buffer.readstring(b, at, n4)
				at += n4
				v1 = {"Flared", v3}
			else
				local n6
				n6, at = readuint(b, at, len)
				local v5 = buffer.readstring(b, at, n6)
				at += n6
				v1 = {"Won", v5}
			end

			local v7
			v7, at = readint(b, at, len)
			local v8
			local t9 = buffer.readu8(b, at)
			at += 1

			if t9 == 1 then
				local n11
				n11, at = readuint(b, at, len)
				local v10 = buffer.readstring(b, at, n11)
				at += n11
				v8 = v10
			end

			local v12 = buffer.readu8(b, at) == 1
			at += 1
			local n14
			n14, at = readuint(b, at, len)
			local v13 = table.create(n14)

			for i15 = 1, n14 do
				local n17
				n17, at = readuint(b, at, len)
				local v16 = buffer.readstring(b, at, n17)
				at += n17
				v13[i15] = v16
			end

			local n19
			n19, at = readuint(b, at, len)
			local v18 = table.create(n19)

			for i20 = 1, n19 do
				local n22
				n22, at = readuint(b, at, len)
				local v21 = buffer.readstring(b, at, n22)
				at += n22
				v18[i20] = v21
			end

			local n24
			n24, at = readuint(b, at, len)
			local v23 = table.create(n24)

			for i25 = 1, n24 do
				local n27
				n27, at = readuint(b, at, len)
				local v26 = buffer.readstring(b, at, n27)
				at += n27
				v23[i25] = v26
			end

			a1 = {stage = v1, seconds = v7, holder = v8, flaring = v12, playing = v13, out = v18, ready = v23}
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

local Keeper = rivet_mine("Keeper", function()
	return {coins = 0, wins = 0, rounds = 0, flares = 0, singed = 0}
end, {
	{"coins", "int", nil},
	{"wins", "int", nil},
	{"rounds", "int", nil},
	{"flares", "int", nil},
	{"singed", "int", nil},
}, rivet_shows[3], rivet_shows[4])

local EMBER: Color3 = Color3.fromRGB(255, 120, 40)
local PANEL: Color3 = Color3.fromRGB(26, 22, 24)
local LIGHT: Color3 = Color3.fromRGB(246, 236, 222)
local GOLD: Color3 = Color3.fromRGB(250, 205, 100)
local RED: Color3 = Color3.fromRGB(255, 96, 70)
local GREEN: Color3 = Color3.fromRGB(90, 170, 100)
local DIM: Color3 = Color3.fromRGB(150, 140, 132)

local function title(wins: number)
	return if wins >= 20 then "Phoenix" else if wins >= 8 then "Firewalker" else if wins >= 3 then "Torchbearer" else if wins >= 1 then "Kindler" else "Spark"
end

@native local function names_of(names_: {any})
	local names_len: number = #names_

	if names_len == 0 then
		return "nobody"
	end

	if names_len == 1 then
		return names_[1] or rivet_past_end(names_, 1)
	end

	local text: string = names_[1] or rivet_past_end(names_, 1)

	for i = 2, names_len - 1 do
		text = `{text}, {names_[i] or rivet_past_end(names_, i)}`
	end

	return `{text} and {names_[names_len] or rivet_past_end(names_, names_len)}`
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at keeper.rivet:20", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local round: {any} = {stage = Stage_Waiting, seconds = 0, holder = nil, flaring = false, playing = {}, out = {}, ready = {}}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[2])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local function headline()
	local _1 = round.stage
	local _2 = _1[1]

	if _2 == "Waiting" then
		return "Press Play to join the next round"
	elseif _2 == "Starting" then
		return `The next round starts in {round.seconds}`
	elseif _2 == "Burning" then
		return if round.flaring then "The cinder flares!" else `{round.holder or "Nobody"} holds the cinder`
	elseif _2 == "Flared" then
		local singed = _1[2]
		return `{singed} is singed!`
	else
		local by = _1[2]
		return `{by} is the last one standing!`
	end
end

@native local function me()
	local _4
	local it______ = Players.LocalPlayer

	if it______ ~= nil then
		_4 = it______.DisplayName
	else
		_4 = nil
	end

	local _3 = _4

	if _3 == nil then
		_3 = ""
	end

	return _3
end

local function holding()
	return round.stage == Stage_Burning and round.holder == me()
end

@native local function playing()
	for _, name: string in round.playing do
		if name == me() then
			return true
		end
	end

	return false
end

@native local function waiting()
	for _, name: string in round.ready do
		if name == me() then
			return true
		end
	end

	return false
end

local function banner_color()
	return if round.flaring then RED else if holding() then EMBER else if round.stage == Stage_Burning then GOLD else LIGHT
end

local function under_banner()
	if holding() then
		return `Pass it! Press E or the button, with someone within {12} studs`
	end

	if round.stage == Stage_Waiting or round.stage == Stage_Starting then
		return `Ready: {names_of(round.ready)}`
	end

	return `Standing: {names_of(round.playing)}`
end

local function play_text()
	return if waiting() then "Not ready" else "Play"
end

do
	local function _5()
		local me_ = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me_, "PlayerGui", "PlayerGui", "screen.rivet:64")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Cinder"
		screengui.ResetOnSpawn = false

		do
			do
				local _6 = Instance.new("TextLabel")

				local function _7()
					return `{Keeper.record.coins} coins    {Keeper.record.wins} wins    {title(Keeper.record.wins)}`
				end

				rivet_follow(_6, "Text", _7, rivet_shows[3], rivet_shows[4])
				_6.Position = UDim2.new(0, 16, 0, 16)
				_6.Size = UDim2.new(0, 380, 0, 30)
				_6.BackgroundTransparency = 1
				_6.TextColor3 = GOLD
				_6.TextStrokeTransparency = 0.4
				_6.TextScaled = true
				_6.TextXAlignment = Enum.TextXAlignment.Left
				_6.Font = Enum.Font.BuilderSansBold
				_6.Parent = screengui
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0.5, -240, 0, 12)
			frame.Size = UDim2.new(0, 480, 0, 96)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.2

			do
				do
					local _8 = Instance.new("UICorner")
					_8.CornerRadius = UDim.new(0, 10)
					_8.Parent = frame
				end

				do
					local _9 = Instance.new("TextLabel")

					local function _10()
						return headline()
					end

					rivet_follow(_9, "Text", _10, rivet_shows[2], rivet_shows[5], rivet_shows[6], rivet_shows[10], rivet_shows[11])
					_9.Position = UDim2.new(0, 12, 0, 8)
					_9.Size = UDim2.new(1, -24, 0, 46)
					_9.BackgroundTransparency = 1

					local function _11()
						return banner_color()
					end

					rivet_follow(_9, "TextColor3", _11, rivet_shows[2], rivet_shows[5], rivet_shows[6], rivet_shows[11])
					_9.TextScaled = true
					_9.Font = Enum.Font.Fantasy
					_9.Parent = frame
				end

				do
					local _12 = Instance.new("TextLabel")

					local function _13()
						return under_banner()
					end

					rivet_follow(_12, "Text", _13, rivet_shows[2], rivet_shows[6], rivet_shows[8], rivet_shows[9], rivet_shows[11], rivet_shows[12])
					_12.Position = UDim2.new(0, 12, 0, 60)
					_12.Size = UDim2.new(1, -24, 0, 24)
					_12.BackgroundTransparency = 1
					_12.TextColor3 = DIM
					_12.TextScaled = true
					_12.Parent = frame
				end
			end

			frame.Parent = screengui
			local play = Instance.new("TextButton")

			local function _14()
				return play_text()
			end

			rivet_follow(play, "Text", _14, rivet_shows[2], rivet_shows[9], rivet_shows[12])

			local function _15()
				return not playing()
			end

			rivet_follow(play, "Visible", _15, rivet_shows[2], rivet_shows[8], rivet_shows[12])
			play.Position = UDim2.new(0.5, -80, 0, 118)
			play.Size = UDim2.new(0, 160, 0, 44)

			local function _16()
				return if waiting() then PANEL else GREEN
			end

			rivet_follow(play, "BackgroundColor3", _16, rivet_shows[2], rivet_shows[9], rivet_shows[12])
			play.BackgroundTransparency = 0.1
			play.TextColor3 = LIGHT
			play.TextScaled = true
			play.Font = Enum.Font.BuilderSansBold

			do
				do
					local _17 = Instance.new("UICorner")
					_17.CornerRadius = UDim.new(0, 8)
					_17.Parent = play
				end
			end

			play.Parent = screengui

			play.Activated:Connect(rivet_thread("`on` at screen.rivet:121", function()
				remote_ready:FireServer()
			end, true))

			local hand_on = Instance.new("TextButton")
			hand_on.Text = "Pass (E)"

			local function _18()
				return holding()
			end

			rivet_follow(hand_on, "Visible", _18, rivet_shows[2], rivet_shows[6], rivet_shows[11])
			hand_on.Position = UDim2.new(0.5, -80, 0, 118)
			hand_on.Size = UDim2.new(0, 160, 0, 44)
			hand_on.BackgroundColor3 = EMBER
			hand_on.TextColor3 = PANEL
			hand_on.TextScaled = true
			hand_on.Font = Enum.Font.BuilderSansBold

			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 8)
					_19.Parent = hand_on
				end
			end

			hand_on.Parent = screengui

			hand_on.Activated:Connect(rivet_thread("`on` at screen.rivet:138", function()
				remote_pass:FireServer()
			end, true))

			local frame_ = Instance.new("Frame")

			local function _20()
				return #round.out > 0
			end

			rivet_follow(frame_, "Visible", _20, rivet_shows[2], rivet_shows[7], rivet_shows[12])
			frame_.Position = UDim2.new(1, -236, 0, 16)
			frame_.Size = UDim2.new(0, 220, 0, 180)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.35

			do
				do
					local _21 = Instance.new("UICorner")
					_21.CornerRadius = UDim.new(0, 8)
					_21.Parent = frame_
				end

				do
					local _22 = Instance.new("UIListLayout")
					_22.Padding = UDim.new(0, 2)
					_22.Parent = frame_
				end

				do
					local _23 = Instance.new("TextLabel")
					_23.Text = "Singed this round"
					_23.Size = UDim2.new(1, 0, 0, 24)
					_23.BackgroundTransparency = 1
					_23.TextColor3 = RED
					_23.TextScaled = true
					_23.Font = Enum.Font.Fantasy
					_23.Parent = frame_
				end

				@native local function _24()
					for _, name: string in round.out do
						rivet_row(name, function()
							do
								local _25 = Instance.new("TextLabel")
								_25.Text = name
								_25.Size = UDim2.new(1, -12, 0, 20)
								_25.BackgroundTransparency = 1
								_25.TextColor3 = LIGHT
								_25.TextScaled = true
								_25.Parent = frame_
							end
						end)
					end
				end

				rivet_rows(frame_, _24, rivet_shows[2], rivet_shows[7])
			end

			frame_.Parent = screengui

			do
				local _26 = Instance.new("TextLabel")
				_26.Text = "Hold the cinder when it flares and you're out. Pass it to whoever is nearest. Last one standing wins."
				_26.Position = UDim2.new(0.5, -320, 1, -34)
				_26.Size = UDim2.new(0, 640, 0, 20)
				_26.BackgroundTransparency = 1
				_26.TextColor3 = LIGHT
				_26.TextStrokeTransparency = 0.6
				_26.TextScaled = true
				_26.Parent = screengui
			end

			local textlabel = Instance.new("TextLabel")

			local function _27()
				return note
			end

			rivet_follow(textlabel, "Text", _27, rivet_shows[1])

			local function _28()
				return note ~= ""
			end

			rivet_follow(textlabel, "Visible", _28, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -240, 0, 172)
			textlabel.Size = UDim2.new(0, 480, 0, 36)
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

		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:196", function(input, typing: boolean)
			if not typing and input.KeyCode == Enum.KeyCode.E and holding() then
				remote_pass:FireServer()
			end
		end, true))
	end

	_5()
end

return nil
