--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1282 91 1292 514 1298 2 1299 8 1300 9 1303 10 1304 9 1305 11 1306 9 1307 12 1308 9 1313 16 1314 17 1315 16 1316 18 1317 16 1318 19 1319 16 1320 9 1322 31 1323 32 1324 31 1326 109 1337 146 1338 147 1339 148 1340 149 1342 151 1343 152 1344 153 1345 152 1346 154 1347 152 1348 155 1349 152 1350 151 1352 158 1353 159 1355 161 1356 162 1358 163 1359 164 1361 166 1362 167 1363 168 1369 161 1371 702 1372 703 1373 702 1375 706 1376 707 1379 708 1380 707 1381 710 1382 707 1383 706 1385 715 1386 716 1387 715 1389 719 1390 720 1391 721 1392 722 1393 723 1394 724 1395 725 1396 726 1397 720 1398 719 1400 730 1401 731 1402 732 1403 733 1404 734 1406 735 1407 736 1413 738 1416 739 1421 740 1422 741 1423 742 1424 743 1425 744 1426 745 1427 738 1431 731 1432 738 1434 750 1435 751 1446 752 1454 754 1456 755 1457 756 1458 757 1459 758 1460 759 1461 760 1462 761 1463 754 1467 751 1468 754 1470 766 1472 767 1473 768 1479 770 1484 771 1485 772 1486 773 1487 774 1488 775 1490 776 1491 777 1499 779 1501 780 1506 771 1507 784 1509 785 1514 786 1515 787 1516 788 1517 789 1518 790 1519 791 1520 792 1522 793 1523 794 1530 784 1531 797 1533 798 1539 799 1544 800 1545 801 1546 802 1547 803 1548 804 1549 805 1550 806 1551 807 1553 808 1554 809 1561 797 1562 812 1566 813 1572 814 1577 815 1578 816 1579 817 1580 818 1581 819 1582 820 1583 821 1585 822 1586 823 1593 812 1594 826 1595 827 1596 828 1597 829 1598 830 1599 831 1601 832 1602 833 1608 834 1616 835 1622 836 1623 837 1624 838 1625 839 1626 840 1629 826 1630 843 1631 844 1632 845 1633 846 1634 847 1635 848 1637 849 1638 850 1644 851 1652 852 1658 853 1660 855 1662 856 1675 843 1678 770 1684 0", {"rules.rivet", 0, "hoard.rivet", 87, "look.rivet", 139, "rivet/note.rivet", 157, "rivet/prelude.rivet", 171, "market.rivet", 193, "rivet/hits.rivet", 445, "trading.rivet", 506, "screen.rivet", 694, "main.rivet", 860}, debug.info(1, "l") - 10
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

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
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

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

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

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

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

local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

local function rivet_made(row: { any }, instance: Instance)
	if row[3] == false then
		row[3] = instance
	elseif row[4] == false then
		row[4] = { instance }
	else
		table.insert(row[4], instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
	local rows = {}

	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent

			if at == nil or at == owner then
				return
			end
		end

		child:Destroy()
	end

	local function clear(r, gone: boolean?)
		for i = size + 1, #r do
			r[i]()
		end

		local made = r[3]

		if made then
			drop(made, gone)
		end

		local more = r[4]

		if more then
			for _, child in more do
				drop(child, gone)
			end
		end
	end

	-- Whether a row was made for an item the same as this one.
	local function same(r, item: any): boolean
		if fields == nil then
			return rivet_same(r[1], item)
		end

		for j, field in fields do
			if r[4 + j] ~= item[field] then
				return false
			end
		end

		return true
	end

	local function all()
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local where = if place == nil then false else place
			local r = old[at]

			if r ~= nil and not taken[at] and r[2] == where and same(r, item) then
				taken[at] = true
			else
				r = nil

				for i, o in old do
					if not taken[i] and o[2] == where and same(o, item) then
						taken[i] = true
						r = o
						break
					end
				end

				if r == nil then
					r = table.create(size, false)

					if fields ~= nil then
						for j, field in fields do
							r[4 + j] = item[field]
						end
					else
						r[1] = if flat then table.clone(item) else rivet_copy(item, 0)
					end

					r[2] = where
					local outer = rivet_scope
					rivet_scope = r
					make(item, r, place)
					rivet_scope = outer

					if known ~= nil then
						for _, child in owner:GetChildren() do
							if not known[child] then
								known[child] = true
								rivet_made(r, child)
							end
						end
					end
				end
			end

			new[at] = r
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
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

	local run = all

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	all()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end

local rivet_shows = {
	rivet_set(), -- diggers
	rivet_set(), -- note
	rivet_set(), -- Hoard.coins
	rivet_set(), -- Hoard.gems
	rivet_set(), -- Hoard.necklaces
	rivet_set(), -- Trader.offered
	rivet_set(), -- the entries of every [Gem: int]
	rivet_set(), -- UserInputService.PreferredInput
}

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[8]) end)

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
local remote_synced_diggers = rivet_remotes:WaitForChild("synced_diggers")
local remote_input_Hands_work = rivet_remotes:WaitForChild("input Hands.work")
local remote_input_Hands_swap = rivet_remotes:WaitForChild("input Hands.swap")
local remote_input_Hands_accept = rivet_remotes:WaitForChild("input Hands.accept")
local remote_input_Hands_decline = rivet_remotes:WaitForChild("input Hands.decline")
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

	@native function rivet_unpack.synced_diggers(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6 = buffer.readu8(b, at)
				v3 = {name = v4, gem = v6}
			end

			a1[i2] = v3
			at += 1
		end

		return a1
	end
end

local rivet_touch_column: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding)
	local column = rivet_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false

		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- A column at the right, above Roblox's jump button, each button
		-- a seventh of the screen's height across.
		column = Instance.new("Frame")
		column.Name = "Buttons"
		column.AnchorPoint = Vector2.new(1, 1)
		column.Position = UDim2.new(1, -16, 0.6, 0)
		column.Size = UDim2.new(0.15, 0, 0.6, 0)
		column.SizeConstraint = Enum.SizeConstraint.RelativeYY
		column.BackgroundTransparency = 1
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0.03, 0)
		list.Parent = column
		column.Parent = screen
		screen.Parent = gui
		rivet_touch_column = column
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = -#column:GetChildren()
	button.Size = UDim2.new(1, 0, 1, 0)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Parent = column
	binding.UIButton = button
end

local function rivet_input(name: string, actions: { any })
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]

		action.Type = Enum.InputActionType[a[2]]

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action
		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding)
		end

		action.Parent = context
		out[a[1]] = action

		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
					remote:FireServer()
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end

local input_Hands, input_Hands_actions = rivet_input("Hands", {
	{ "work", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Use", "presses", remote_input_Hands_work },
	{ "swap", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonY } }, "Swap", "presses", remote_input_Hands_swap },
	{ "accept", "Bool", { { KeyCode = Enum.KeyCode.Y }, { KeyCode = Enum.KeyCode.ButtonR1 } }, "Accept", "presses", remote_input_Hands_accept },
	{ "decline", "Bool", { { KeyCode = Enum.KeyCode.N }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Decline", "presses", remote_input_Hands_decline },
})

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

local Hoard = rivet_mine("Hoard", function()
	return {necklaces = 0, coins = 0, gem = nil, gems = {}, swaps = 0}
end, {
	{"necklaces", "int", nil},
	{"coins", "int", nil},
	{"gem", {maybe = {cases = {"Ruby", "Sapphire", "Emerald"}}}, nil},
	{"gems", {key = {cases = {"Ruby", "Sapphire", "Emerald"}}, map = "int"}, nil},
	{"swaps", "int", nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[7])

local Trader = rivet_mine("Trader", function()
	return {offered = ""}
end, {
	{"offered", "string", nil},
}, rivet_shows[6])

@native local function Gem_name(self: number, count: number)
	if count == 1 then
		local _1

		if self == 0 then
			_1 = "a Ruby"
		elseif self == 1 then
			_1 = "a Sapphire"
		else
			_1 = "an Emerald"
		end

		return _1
	end

	if self == 0 then
		return `{count} Rubies`
	elseif self == 1 then
		return `{count} Sapphires`
	else
		return `{count} Emeralds`
	end
end

@native local function held(bag: {any}, gem: number)
	return bag[gem] or 0
end

local diggers: {any} = {}

local function synced_diggers(value: {any})
	diggers = value
	rivet_show(rivet_shows[1])
end

remote_synced_diggers.OnClientEvent:Connect(rivet_thread("remote `synced_diggers`", function(...)
	synced_diggers(rivet_unpack.synced_diggers(...))
end, true))

local PANEL: Color3 = Color3.fromRGB(30, 26, 36)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)

@native local function gem_colour(gem: number)
	if gem == 0 then
		return Color3.fromRGB(224, 40, 70)
	elseif gem == 1 then
		return Color3.fromRGB(50, 96, 230)
	else
		return Color3.fromRGB(40, 190, 110)
	end
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[2])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[2])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

local function digger_text(digger: {any})
	return digger.name .. " digs " .. Gem_name(digger.gem, 2)
end

local function own_text()
	local gem: number? = Hoard.record.gem

	if gem ~= nil then
		return `You dig {Gem_name(gem, 2)}. A necklace takes {2} of each; the merchant takes {3} of yours for one`
	else
		return "Finding you a vein"
	end
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number)
	local _2 = Instance.new("TextLabel")
	_2.Text = text
	_2.Size = UDim2.new(1, 0, 0, high)
	_2.BackgroundTransparency = 1
	_2.TextColor3 = colour
	_2.TextScaled = true
	_2.TextXAlignment = Enum.TextXAlignment.Left
	return _2
end

local function gem_box(gem: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 110, 0, 44)
	frame.BackgroundColor3 = gem_colour(gem)
	frame.BackgroundTransparency = 0.15

	do
		do
			local _3 = Instance.new("UICorner")
			_3.CornerRadius = UDim.new(0, 8)
			_3.Parent = frame
		end

		do
			local _4 = Instance.new("TextLabel")

			local function _5()
				_4.Text = `{held(Hoard.record.gems, gem)}`
			end

			rivet_follow(_4, _5, rivet_shows[4], rivet_shows[7])
			_4.Size = UDim2.new(1, 0, 1, 0)
			_4.BackgroundTransparency = 1
			_4.TextColor3 = LIGHT
			_4.TextStrokeTransparency = 0.4
			_4.TextScaled = true
			_4.Font = Enum.Font.BuilderSansBold
			_4.Parent = frame
		end
	end

	return frame
end

local function hint(action, text: string)
	local frame_ = Instance.new("Frame")

	local function _6()
		frame_.Visible = not by_touch()
	end

	rivet_follow(frame_, _6, rivet_shows[8])
	frame_.Size = UDim2.new(1, 0, 0, 22)
	frame_.BackgroundTransparency = 1

	do
		do
			local _7 = Instance.new("InputActionLabel")
			_7.InputAction = action
			_7.Size = UDim2.new(0, 22, 0, 22)
			_7.TextColor3 = LIGHT
			_7.Parent = frame_
		end

		do
			local _8 = Instance.new("TextLabel")
			_8.Text = text
			_8.Position = UDim2.new(0, 28, 0, 0)
			_8.Size = UDim2.new(1, -28, 1, 0)
			_8.BackgroundTransparency = 1
			_8.TextColor3 = DIM
			_8.TextScaled = true
			_8.TextXAlignment = Enum.TextXAlignment.Left
			_8.Parent = frame_
		end
	end

	return frame_
end

do
	local function _9()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:74")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Bazaar"
		screengui.ResetOnSpawn = false

		do
			local frame__ = Instance.new("Frame")
			frame__.AnchorPoint = Vector2.new(0.5, 0)
			frame__.Position = UDim2.new(0.5, 0, 0, 10)
			frame__.Size = UDim2.new(0, 350, 0, 44)
			frame__.BackgroundTransparency = 1

			do
				do
					local _10 = Instance.new("UIListLayout")
					_10.FillDirection = Enum.FillDirection.Horizontal
					_10.HorizontalAlignment = Enum.HorizontalAlignment.Center
					_10.Padding = UDim.new(0, 10)
					_10.Parent = frame__
				end

				do
					for gem: number = 0, 2 do
						gem_box(gem).Parent = frame__
					end
				end
			end

			frame__.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _11()
				textlabel.Text = `{Hoard.record.necklaces} necklaces, {Hoard.record.coins} coins`
			end

			rivet_follow(textlabel, _11, rivet_shows[3], rivet_shows[5])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 60)
			textlabel.Size = UDim2.new(0, 340, 0, 30)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = GOLD
			textlabel.TextScaled = true

			do
				do
					local _12 = Instance.new("UICorner")
					_12.CornerRadius = UDim.new(0, 8)
					_12.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")

			local function _13()
				textlabel_.Text = Trader.record.offered
			end

			rivet_follow(textlabel_, _13, rivet_shows[6])

			local function _14()
				textlabel_.Visible = Trader.record.offered ~= ""
			end

			rivet_follow(textlabel_, _14, rivet_shows[6])
			textlabel_.AnchorPoint = Vector2.new(0.5, 0)
			textlabel_.Position = UDim2.new(0.5, 0, 0, 96)
			textlabel_.Size = UDim2.new(0, 420, 0, 36)
			textlabel_.BackgroundColor3 = GOLD
			textlabel_.BackgroundTransparency = 0.1
			textlabel_.TextColor3 = PANEL
			textlabel_.TextScaled = true
			textlabel_.Font = Enum.Font.BuilderSansBold

			do
				do
					local _15 = Instance.new("UICorner")
					_15.CornerRadius = UDim.new(0, 8)
					_15.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui
			local textlabel__ = Instance.new("TextLabel")
			textlabel__.AutoLocalize = false
			textlabel__.RichText = true

			local function _16()
				textlabel__.Text = note
			end

			rivet_follow(textlabel__, _16, rivet_shows[2])

			local function _17()
				textlabel__.Visible = note ~= ""
			end

			rivet_follow(textlabel__, _17, rivet_shows[2])
			textlabel__.AnchorPoint = Vector2.new(0.5, 0)
			textlabel__.Position = UDim2.new(0.5, 0, 0, 138)
			textlabel__.Size = UDim2.new(0, 420, 0, 30)
			textlabel__.BackgroundColor3 = PANEL
			textlabel__.BackgroundTransparency = 0.3
			textlabel__.TextColor3 = LIGHT
			textlabel__.TextScaled = true

			do
				do
					local _18 = Instance.new("UICorner")
					_18.CornerRadius = UDim.new(0, 8)
					_18.Parent = textlabel__
				end
			end

			textlabel__.Parent = screengui
			local frame___ = Instance.new("Frame")
			frame___.AnchorPoint = Vector2.new(0, 1)
			frame___.Position = UDim2.new(0, 16, 1, -16)
			frame___.Size = UDim2.new(0, 320, 0, 150)
			frame___.BackgroundColor3 = PANEL
			frame___.BackgroundTransparency = 0.35

			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 10)
					_19.Parent = frame___
				end

				do
					local _20 = Instance.new("UIPadding")
					_20.PaddingTop = UDim.new(0, 8)
					_20.PaddingLeft = UDim.new(0, 12)
					_20.PaddingRight = UDim.new(0, 12)
					_20.Parent = frame___
				end

				do
					local _21 = Instance.new("UIListLayout")
					_21.Padding = UDim.new(0, 4)
					_21.Parent = frame___
				end

				label(own_text(), GOLD, 36).Parent = frame___
				hint(input_Hands_actions.swap, "Offer the nearest player a swap").Parent = frame___
				hint(input_Hands_actions.accept, "Take a swap you're offered").Parent = frame___
				hint(input_Hands_actions.decline, "Turn it down").Parent = frame___
				hint(input_Hands_actions.work, "Make a necklace at the bench, barter at the stall").Parent = frame___
			end

			frame___.Parent = screengui
			local frame____ = Instance.new("Frame")
			frame____.AnchorPoint = Vector2.new(1, 0)
			frame____.Position = UDim2.new(1, -16, 0, 10)
			frame____.Size = UDim2.new(0, 240, 0, 220)
			frame____.BackgroundColor3 = PANEL
			frame____.BackgroundTransparency = 0.35

			do
				do
					local _22 = Instance.new("UICorner")
					_22.CornerRadius = UDim.new(0, 10)
					_22.Parent = frame____
				end

				do
					local _23 = Instance.new("UIPadding")
					_23.PaddingTop = UDim.new(0, 8)
					_23.PaddingLeft = UDim.new(0, 12)
					_23.PaddingRight = UDim.new(0, 12)
					_23.Parent = frame____
				end

				do
					local _24 = Instance.new("UIListLayout")
					_24.Padding = UDim.new(0, 4)
					_24.Parent = frame____
				end

				label("Diggers", DIM, 24).Parent = frame____

				@native local function _25()
					local function _26(digger: {any}, _27)
						local _28 = label(digger_text(digger), gem_colour(digger.gem), 22)
						_28.Parent = frame____
						rivet_made(_27, _28)
					end

					for _, digger: {any} in diggers do
						rivet_row(digger, _26)
					end
				end

				rivet_rows(frame____, _25, true, {"name", "gem"}, 6, rivet_shows[1])
			end

			frame____.Parent = screengui
		end

		screengui.Parent = gui
	end

	_9()
end

return {
	["rules"] = {
		held = held,
		Gem = {
			Ruby = 0,
			Sapphire = 1,
			Emerald = 2,
			name = Gem_name,
		},
	},
	["hoard"] = {},
	["look"] = {
		gem_colour = gem_colour,
	},
	["market"] = {},
}
