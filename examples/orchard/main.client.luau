--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1039 151 1049 16 1050 17 1051 16 1053 20 1054 21 1057 22 1058 21 1059 23 1060 21 1061 24 1062 21 1064 27 1065 21 1067 31 1068 32 1069 33 1070 32 1071 34 1072 32 1073 35 1074 32 1075 31 1077 49 1078 50 1079 51 1080 50 1081 52 1082 50 1083 53 1084 50 1085 49 1087 57 1088 58 1089 57 1091 61 1092 62 1094 64 1095 65 1098 68 1099 65 1101 72 1102 73 1104 75 1105 76 1108 79 1109 76 1111 104 1112 105 1113 104 1115 159 1116 160 1118 162 1119 163 1121 164 1122 165 1124 167 1125 168 1126 169 1132 162 1133 182 1134 183 1135 184 1136 185 1137 192 1139 194 1140 195 1141 196 1142 195 1143 197 1144 195 1145 198 1146 195 1147 194 1149 450 1151 452 1152 453 1156 452 1158 618 1159 619 1160 620 1162 622 1163 623 1166 626 1168 628 1169 629 1170 630 1174 634 1175 635 1176 634 1178 639 1179 640 1180 639 1182 644 1183 645 1196 646 1197 647 1199 649 1200 650 1201 651 1204 654 1217 655 1219 657 1220 658 1221 659 1225 663 1226 659 1228 666 1229 667 1231 668 1237 669 1242 670 1243 671 1244 672 1245 673 1246 674 1247 675 1248 676 1250 677 1251 678 1258 681 1259 682 1261 684 1262 685 1265 688 1268 689 1270 691 1275 695 1276 691 1278 698 1280 699 1281 700 1287 702 1292 703 1295 704 1300 705 1301 706 1302 707 1303 708 1304 709 1305 710 1306 711 1307 712 1308 703 1311 715 1314 716 1319 717 1320 718 1321 719 1322 720 1323 721 1324 722 1325 723 1326 715 1329 726 1331 727 1332 728 1333 729 1334 730 1335 731 1336 732 1337 733 1338 734 1339 726 1342 737 1343 738 1344 739 1345 741 1347 742 1352 743 1353 744 1354 745 1355 746 1357 747 1358 748 1364 750 1367 751 1372 752 1373 753 1374 754 1375 755 1376 756 1377 750 1380 759 1381 760 1382 761 1383 762 1384 763 1385 764 1386 765 1387 766 1389 767 1390 768 1397 759 1399 771 1400 772 1403 775 1404 776 1405 777 1406 778 1407 779 1408 780 1409 781 1410 782 1412 783 1413 784 1420 775 1422 787 1423 788 1427 741 1428 792 1430 793 1436 794 1441 795 1442 796 1443 797 1444 798 1445 799 1446 800 1448 801 1449 802 1456 792 1459 702 1461 807 1462 808 1463 809 1464 810 1465 811 1467 813 1468 814 1491 808 1494 818 1495 819 1496 820 1497 821 1498 822 1500 824 1501 825 1514 819 1517 829 1523 831 1524 832 1525 833 1528 836 1534 838 1537 839 1539 840 1542 841 1544 839 1551 0", {"rules.rivet", 0, "grower.rivet", 147, "look.rivet", 179, "orchard.rivet", 200, "picking.rivet", 313, "trading.rivet", 433, "screen.rivet", 610, "main.rivet", 844}, debug.info(1, "l") - 10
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

local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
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
	rivet_set(), -- offered
	rivet_set(), -- Grower.basket
	rivet_set(), -- Grower.coins
	rivet_set(), -- Grower.pies
	rivet_set(), -- the entries of every [Fruit: int]
	rivet_set(), -- Tree.fruit
	rivet_set(), -- Tree.ripe
}

local rivet_tags = game:GetService("CollectionService")

local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function rivet_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end

			local seen = setmetatable({}, { __mode = "k" })

			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end

			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end

			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })

	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end

		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true

			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end

	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)

	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end

rivet_watch_tag("Tree", "BasePart", "fruit", rivet_shows[7])
rivet_watch_tag("Tree", "BasePart", "ripe", rivet_shows[8])

local function rivet_Tree_fruit(i: Instance): any
	local v = i:GetAttribute("fruit")

	if v == "Apple" or v == "Pear" or v == "Plum" then
		return v
	end

	return "Apple"
end

local function rivet_Tree_ripe(i: Instance): any
	local v = i:GetAttribute("ripe")

	if type(v) == "boolean" then
		return v
	end

	return true
end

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

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_pick = rivet_remotes:WaitForChild("pick")
local remote_sell = rivet_remotes:WaitForChild("sell")
local remote_show_offer = rivet_remotes:WaitForChild("show_offer")
local remote_offer = rivet_remotes:WaitForChild("offer")
local remote_accept = rivet_remotes:WaitForChild("accept")
local remote_decline = rivet_remotes:WaitForChild("decline")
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

	local names_Fruit = {"Apple", "Pear", "Plum"}

	function rivet_pack.offer(a1, a2, a3, a4)
		local at = 0
		local x, xn = {}, 0
		xn += 1
		x[xn] = a1
		buffer.writeu8(out, at, if a2 == "Apple" then 0 elseif a2 == "Pear" then 1 else 2)
		at += 1
		at = int(at, a3)
		at = int(at, a4)
		return taken(at), x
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

local Grower = rivet_mine("Grower", function()
	return {coins = 0, basket = {}, picked = 0, pies = 0, trades = 0}
end, {
	{"coins", "int", nil},
	{"basket", {key = {cases = {Apple = true, Pear = true, Plum = true}}, map = "int"}, nil},
	{"picked", "int", nil},
	{"pies", "int", nil},
	{"trades", "int", nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6])

local function fruits()
	return {"Apple", "Pear", "Plum"}
end

@native local function fruit_name(fruit: string, count: number)
	local one: string

	if fruit == "Apple" then
		one = "Apple"
	elseif fruit == "Pear" then
		one = "Pear"
	else
		one = "Plum"
	end

	return if count == 1 then `1 {one}` else `{count} {one}s`
end

@native local function price(fruit: string)
	if fruit == "Apple" then
		return 2
	elseif fruit == "Pear" then
		return 3
	else
		return 5
	end
end

@native local function needs(fruit: string)
	if fruit == "Apple" then
		return 3
	elseif fruit == "Pear" then
		return 2
	else
		return 1
	end
end

@native local function held(basket: {any}, fruit: string)
	return basket[fruit] or 0
end

@native local function basket_count(basket: {any})
	local n: number = 0

	for _, fruit: string in fruits() do
		n = n + held(basket, fruit)
	end

	return n
end

@native local function pies_in(basket: {any})
	local pies: number = 24

	for _, fruit: string in fruits() do
		pies = math.min(pies, held(basket, fruit) // rivet_nonzero(needs(fruit), "//"))
	end

	return pies
end

local function title(pies: number)
	return if pies >= 50 then "Orchard keeper" else if pies >= 20 then "Master baker" else if pies >= 5 then "Baker" else if pies >= 1 then "Picker" else "Newcomer"
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at grower.rivet:20", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local PANEL: Color3 = Color3.fromRGB(34, 30, 26)
local LIGHT: Color3 = Color3.fromRGB(240, 232, 214)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 106, 100)
local OFFER: Color3 = Color3.fromRGB(120, 200, 140)

local function fruit_color(fruit: string)
	if fruit == "Apple" then
		return Color3.fromRGB(220, 50, 50)
	elseif fruit == "Pear" then
		return Color3.fromRGB(200, 210, 80)
	else
		return Color3.fromRGB(120, 60, 160)
	end
end

local offered: string = ""

local function show_offer(text: string)
	offered = text
	rivet_show(rivet_shows[2])
end

remote_show_offer.OnClientEvent:Connect(rivet_thread("remote `show_offer`", show_offer, true))

@native local function basket_text()
	local basket: {any} = Grower.record.basket
	local count: number = basket_count(basket)

	if count == 0 then
		return `Basket empty, room for {24}`
	end

	local parts: string = ""

	for _, fruit: string in fruits() do
		if held(basket, fruit) > 0 then
			parts = if parts == "" then fruit_name(fruit, held(basket, fruit)) else `{parts}, {fruit_name(fruit, held(basket, fruit))}`
		end
	end

	local pies: number = pies_in(basket)
	return if pies > 0 then `Basket {count}/{24}: {parts}, enough for {pies} pies` else `Basket {count}/{24}: {parts}`
end

local function asking(fruit: string)
	return held(Grower.record.basket, fruit) * (price(fruit) + 1)
end

@native local function nearest(me)
	local mine
	local it_ = rivet_as_kids(me.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		mine = rivet_child_sure(it_, "HumanoidRootPart")
	else
		mine = nil
	end

	if mine == nil then
		return nil
	end

	local best = nil
	local best_distance: number = 60

	for _, other in Players:GetPlayers() do
		if other == me then
			continue
		end

		local root
		local it__ = rivet_as_kids(other.Character, rivet_kids_Character, false)

		if it__ ~= nil then
			root = rivet_child_sure(it__, "HumanoidRootPart")
		else
			root = nil
		end

		if root == nil then
			continue
		end

		local distance: number = vector.magnitude(root.Position - mine.Position)

		if distance < best_distance then
			best = other
			best_distance = distance
		end
	end

	return best
end

local function offer_button(me, fruit: string, slot: number)
	local button = Instance.new("TextButton")

	local function _1()
		return `Offer {fruit_name(fruit, held(Grower.record.basket, fruit))} for {asking(fruit)}`
	end

	rivet_follow(button, "Text", _1, rivet_shows[3], rivet_shows[6])

	local function _2()
		return held(Grower.record.basket, fruit) > 0
	end

	rivet_follow(button, "Visible", _2, rivet_shows[3], rivet_shows[6])
	button.Position = UDim2.new(0, 16, 1, -60 - slot * 44)
	button.Size = UDim2.new(0, 260, 0, 38)
	button.BackgroundColor3 = fruit_color(fruit)
	button.TextColor3 = LIGHT
	button.TextStrokeTransparency = 0.4
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _3 = Instance.new("UICorner")
			_3.CornerRadius = UDim.new(0, 8)
			_3.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:71", function()
		local count: number = held(Grower.record.basket, fruit)

		if count == 0 then
			return
		end

		local buyer = nearest(me)

		if buyer ~= nil then
			remote_offer:FireServer(rivet_pack.offer(buyer, fruit, count, asking(fruit)))
		else
			note = "Walk up to another player to offer them fruit"
			rivet_show(rivet_shows[1])
		end
	end, true))

	return button
end

do
	local function _4()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:90")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Orchard"
		screengui.ResetOnSpawn = false

		do
			do
				local _5 = Instance.new("TextLabel")

				local function _6()
					return `{Grower.record.coins} coins    {title(Grower.record.pies)}    {Grower.record.pies} pies baked`
				end

				rivet_follow(_5, "Text", _6, rivet_shows[4], rivet_shows[5])
				_5.Position = UDim2.new(0, 16, 0, 16)
				_5.Size = UDim2.new(0, 460, 0, 32)
				_5.BackgroundTransparency = 1
				_5.TextColor3 = GOLD
				_5.TextStrokeTransparency = 0.4
				_5.TextScaled = true
				_5.TextXAlignment = Enum.TextXAlignment.Left
				_5.Font = Enum.Font.BuilderSansBold
				_5.Parent = screengui
			end

			do
				local _7 = Instance.new("TextLabel")

				local function _8()
					return basket_text()
				end

				rivet_follow(_7, "Text", _8, rivet_shows[3], rivet_shows[6])
				_7.Position = UDim2.new(0, 16, 0, 50)
				_7.Size = UDim2.new(0, 520, 0, 24)
				_7.BackgroundTransparency = 1
				_7.TextColor3 = LIGHT
				_7.TextStrokeTransparency = 0.6
				_7.TextScaled = true
				_7.TextXAlignment = Enum.TextXAlignment.Left
				_7.Parent = screengui
			end

			do
				local _9 = Instance.new("TextLabel")
				_9.Text = `Click a ripe tree to pick it and the stall to sell. A pie is 3 apples, 2 pears and a plum: {40} coins`
				_9.Position = UDim2.new(0, 16, 0, 76)
				_9.Size = UDim2.new(0, 620, 0, 20)
				_9.BackgroundTransparency = 1
				_9.TextColor3 = LIGHT
				_9.TextStrokeTransparency = 0.6
				_9.TextScaled = true
				_9.TextXAlignment = Enum.TextXAlignment.Left
				_9.Parent = screengui
			end

			offer_button(me, "Plum", 0).Parent = screengui
			offer_button(me, "Pear", 1).Parent = screengui
			offer_button(me, "Apple", 2).Parent = screengui
			local frame = Instance.new("Frame")

			local function _10()
				return offered ~= ""
			end

			rivet_follow(frame, "Visible", _10, rivet_shows[2])
			frame.Position = UDim2.new(0.5, -220, 1, -150)
			frame.Size = UDim2.new(0, 440, 0, 96)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.15

			do
				do
					local _11 = Instance.new("UICorner")
					_11.CornerRadius = UDim.new(0, 10)
					_11.Parent = frame
				end

				do
					local _12 = Instance.new("TextLabel")

					local function _13()
						return offered
					end

					rivet_follow(_12, "Text", _13, rivet_shows[2])
					_12.Position = UDim2.new(0, 12, 0, 8)
					_12.Size = UDim2.new(1, -24, 0, 36)
					_12.BackgroundTransparency = 1
					_12.TextColor3 = LIGHT
					_12.TextScaled = true
					_12.Parent = frame
				end

				local yes = Instance.new("TextButton")
				yes.Text = "Accept"
				yes.Position = UDim2.new(0, 12, 1, -46)
				yes.Size = UDim2.new(0.5, -18, 0, 38)
				yes.BackgroundColor3 = OFFER
				yes.TextColor3 = PANEL
				yes.TextScaled = true
				yes.Font = Enum.Font.BuilderSansBold

				do
					do
						local _14 = Instance.new("UICorner")
						_14.CornerRadius = UDim.new(0, 8)
						_14.Parent = yes
					end
				end

				yes.Parent = frame

				yes.Activated:Connect(rivet_thread("`on` at screen.rivet:161", function()
					remote_accept:FireServer()
				end, true))

				local no = Instance.new("TextButton")
				no.Text = "Decline"
				no.Position = UDim2.new(0.5, 6, 1, -46)
				no.Size = UDim2.new(0.5, -18, 0, 38)
				no.BackgroundColor3 = GREY
				no.TextColor3 = LIGHT
				no.TextScaled = true
				no.Font = Enum.Font.BuilderSansBold

				do
					do
						local _15 = Instance.new("UICorner")
						_15.CornerRadius = UDim.new(0, 8)
						_15.Parent = no
					end
				end

				no.Parent = frame

				no.Activated:Connect(rivet_thread("`on` at screen.rivet:177", function()
					remote_decline:FireServer()
				end, true))
			end

			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _16()
				return note
			end

			rivet_follow(textlabel, "Text", _16, rivet_shows[1])

			local function _17()
				return note ~= ""
			end

			rivet_follow(textlabel, "Visible", _17, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -200)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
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
		end

		screengui.Parent = gui

		rivet_tag_signal("Tree", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:197", function(tree_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 140, 0, 28)
			billboardgui.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui.MaxDistance = 80

			do
				do
					local _19 = Instance.new("TextLabel")

					local function _20()
						return if rivet_Tree_ripe(tree_) then `{fruit_name(rivet_Tree_fruit(tree_), 1)}s, ripe` else "growing"
					end

					rivet_follow(_19, "Text", _20, rivet_shows[7], rivet_shows[8])

					local function _21()
						return if rivet_Tree_ripe(tree_) then fruit_color(rivet_Tree_fruit(tree_)) else GREY
					end

					rivet_follow(_19, "TextColor3", _21, rivet_shows[7], rivet_shows[8])
					_19.Size = UDim2.new(1, 0, 1, 0)
					_19.BackgroundTransparency = 1
					_19.TextStrokeTransparency = 0.3
					_19.TextScaled = true
					_19.Font = Enum.Font.BuilderSansBold
					_19.Parent = billboardgui
				end
			end

			billboardgui.Parent = tree_
		end, true))

		rivet_tag_signal("Stall", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:208", function(stall)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 300, 0, 32)
			billboardgui_.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui_.MaxDistance = 140

			do
				do
					local _22 = Instance.new("TextLabel")
					_22.Text = `Pies {40}   Apples {price("Apple")}   Pears {price("Pear")}   Plums {price("Plum")}`
					_22.TextColor3 = GOLD
					_22.Size = UDim2.new(1, 0, 1, 0)
					_22.BackgroundTransparency = 1
					_22.TextStrokeTransparency = 0.3
					_22.TextScaled = true
					_22.Font = Enum.Font.BuilderSansBold
					_22.Parent = billboardgui_
				end
			end

			billboardgui_.Parent = stall
		end, true))

		local mouse = me:GetMouse()

		if mouse == nil then
			return
		end

		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:221", function(input, typing: boolean)
			if typing or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end

			local target = mouse.Target

			if target == nil then
				return
			end

			local tree_ = rivet_as_tag(target, "Tree", "BasePart")

			if tree_ ~= nil then
				remote_pick:FireServer(tree_)
			else
				local stall = rivet_as_tag(target, "Stall", "BasePart")

				if stall ~= nil then
					remote_sell:FireServer(stall)
				end
			end
		end, true))
	end

	_4()
end

return nil
