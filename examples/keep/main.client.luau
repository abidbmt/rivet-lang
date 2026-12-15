--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1276 108 1286 0 1288 132 1298 1 1299 2 1300 3 1301 5 1302 6 1303 7 1304 8 1305 9 1307 12 1308 13 1309 12 1311 41 1312 42 1314 44 1315 45 1317 46 1318 47 1320 49 1321 50 1322 51 1328 44 1330 59 1331 65 1332 66 1333 65 1334 67 1335 65 1336 68 1337 65 1338 59 1341 74 1344 75 1345 74 1346 76 1347 74 1348 77 1349 74 1351 80 1352 81 1355 84 1356 81 1358 59 1359 88 1360 59 1362 92 1363 93 1364 92 1366 96 1367 97 1368 96 1370 104 1371 105 1372 104 1374 121 1375 122 1376 121 1378 232 1389 233 1400 369 1402 371 1403 372 1406 374 1407 375 1412 371 1413 489 1424 490 1435 612 1436 613 1437 614 1438 615 1441 616 1444 619 1447 621 1448 619 1450 630 1451 631 1452 632 1455 631 1457 647 1459 649 1460 650 1463 651 1464 650 1465 652 1466 650 1467 653 1468 650 1469 654 1470 650 1471 655 1472 650 1473 656 1474 650 1475 649 1477 660 1478 661 1479 660 1481 664 1482 665 1483 664 1485 669 1486 670 1491 671 1497 673 1500 674 1505 675 1506 676 1507 677 1508 678 1509 679 1510 680 1511 681 1512 673 1515 684 1518 685 1523 686 1524 687 1525 688 1526 689 1527 690 1528 691 1529 684 1532 694 1534 695 1539 696 1540 697 1542 698 1547 699 1548 700 1549 701 1551 702 1552 703 1559 694 1561 706 1562 707 1568 670 1569 707 1571 713 1572 714 1574 715 1579 716 1581 717 1586 718 1588 719 1597 720 1598 714 1599 713 1601 735 1603 736 1604 737 1610 739 1615 741 1616 742 1617 743 1618 744 1619 745 1621 746 1622 747 1628 749 1630 750 1643 751 1644 752 1645 753 1646 754 1647 755 1648 756 1649 749 1652 759 1653 760 1654 761 1655 762 1657 763 1658 764 1664 766 1666 767 1672 768 1682 769 1683 770 1690 766 1693 759 1696 741 1698 776 1701 777 1706 778 1707 779 1708 780 1709 781 1710 782 1711 783 1712 784 1713 785 1714 776 1717 789 1718 790 1719 791 1720 792 1721 793 1722 794 1723 795 1724 796 1726 797 1727 798 1734 789 1735 801 1737 802 1746 803 1747 804 1749 805 1758 806 1759 807 1760 808 1762 809 1763 810 1770 801 1772 813 1775 814 1781 815 1786 816 1787 817 1788 818 1789 819 1790 820 1791 821 1792 813 1795 825 1797 826 1806 827 1807 828 1808 829 1809 830 1810 831 1811 832 1813 833 1814 834 1821 825 1823 837 1824 838 1828 841 1830 842 1835 843 1836 844 1837 845 1839 846 1840 847 1846 849 1848 850 1853 841 1854 855 1856 856 1861 857 1862 858 1863 859 1864 860 1866 861 1867 862 1873 863 1881 864 1888 866 1890 867 1903 855 1906 739 1907 872 1913 874 1914 875 1917 878 1918 879 1921 882 1922 883 1930 0", {"look.rivet", 0, "rivet/note.rivet", 40, "hero.rivet", 54, "monsters.rivet", 139, "powers.rivet", 328, "rivet/round.rivet", 437, "round.rivet", 454, "rivet/time.rivet", 609, "screen.rivet", 638, "main.rivet", 885}, debug.info(1, "l") - 9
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

local rivet_clock: number? = nil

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

local rivet_row: (any, (any, any) -> ()) -> () = nil :: any

local function rivet_made(row: any, instance: Instance)
	if row.made == nil then
		row.made = instance
	elseif row.more == nil then
		row.more = { instance }
	else
		table.insert(row.more, instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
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
		for i = 1, #r do
			r[i]()
		end

		if r.made ~= nil then
			drop(r.made, gone)
		end

		if r.more ~= nil then
			for _, child in r.more do
				drop(child, gone)
			end
		end
	end

	local function run(item: any?, field: string?)
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		local function row(item: any, make: (any, any) -> ())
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

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0) }
			local outer = rivet_scope
			rivet_scope = r
			make(item, r)
			rivet_scope = outer

			if known ~= nil then
				for _, child in owner:GetChildren() do
					if not known[child] then
						known[child] = true
						rivet_made(r, child)
					end
				end
			end

			table.insert(new, r)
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

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	run()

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
	rivet_set(), -- note
	rivet_set(), -- heart
	rivet_set(), -- left
	rivet_set(), -- nova_ready
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- shop_open
	rivet_set(), -- Hero.best_wave
	rivet_set(), -- Hero.coins
	rivet_set(), -- Hero.levels
	rivet_set(), -- Hero.wins
	rivet_set(), -- Round.ends
	rivet_set(), -- Round.stage
	rivet_set(), -- Round.wave
	rivet_set(), -- Line.rank
	rivet_set(), -- the items of every [Line]
	rivet_set(), -- the entries of every [Power: int]
	rivet_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_show, rivet_shows[18]) rivet_clock = nil if not ok then error(message, 0) end end)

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
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_nova_cooled = rivet_remotes:WaitForChild("nova_cooled")
local remote_bolt = rivet_remotes:WaitForChild("bolt")
local remote_nova = rivet_remotes:WaitForChild("nova")
local remote_synced_heart = rivet_remotes:WaitForChild("synced_heart")
local remote_synced_left = rivet_remotes:WaitForChild("synced_left")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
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

	function rivet_pack.buy(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_unpack.synced_heart(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_left(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_round(b, x)
		local at = 0
		local a1

		do
			local v1 = buffer.readu8(b, at)
			local v2 = buffer.readu8(b, at + 1)
			local v3 = buffer.readf64(b, at + 2)
			a1 = {stage = v1, wave = v2, ends = v3}
		end

		return a1
	end

	@native function rivet_unpack.synced_board(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local n6
				n6, at = readuint(b, at, len)
				local v5 = buffer.readstring(b, at, n6)
				at += n6
				local v7
				v7, at = readint(b, at, len)
				local v8
				v8, at = readint(b, at, len)
				v3 = {rank = v4, name = v5, kills = v7, coins = v8}
			end

			a1[i2] = v3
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

local input_Spells, input_Spells_actions = rivet_input("Spells", {
	{ "bolt", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Bolt" },
	{ "nova", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Nova" },
	{ "shop", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonY } }, "Shop" },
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

local Hero = rivet_mine("Hero", function()
	return {coins = 0, levels = {}, wins = 0, best_wave = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {"Bolt", "Nova", "Haste"}}, map = "int"}, nil},
	{"wins", "int", nil},
	{"best_wave", "int", nil},
	{"kills", "int", nil},
}, rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[17])

local bolt_damage, nova_radius, bolt_wait

local function rivet_show_Power(value: number)
	if value == 0 then
		return "Bolt"
	elseif value == 1 then
		return "Nova"
	else
		return "Haste"
	end
end

local GOLD: Color3 = Color3.fromRGB(240, 196, 80)
local EMBER: Color3 = Color3.fromRGB(255, 110, 50)
local FROST: Color3 = Color3.fromRGB(120, 200, 255)
local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local GREEN: Color3 = Color3.fromRGB(70, 170, 100)
local GREY: Color3 = Color3.fromRGB(92, 92, 100)
local RED: Color3 = Color3.fromRGB(200, 60, 60)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 228)

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local note: string = ""
local notes: number = 0

@native local function tell(text: string)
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

local function Power_says(self: number, level_: number)
	if self == 0 then
		return `{bolt_damage(level_)} damage a click`
	elseif self == 1 then
		return `{nova_radius(level_)} studs around you, Q`
	else
		return `bolt every {bolt_wait(level_)} s`
	end
end

@native local function Power_price(self: number, level_: number)
	local p: number

	if self == 0 then
		p = 20
	elseif self == 1 then
		p = 30
	else
		p = 25
	end

	for _ = 3, level_ do
		p = p * 3 // 2
	end

	return p
end

local function Power_all()
	return {0, 1, 2}
end

function bolt_damage(level_: number)
	return 6 + level_ * 4
end

function nova_radius(level_: number)
	return 10 + level_ * 2
end

function bolt_wait(level_: number)
	return math.max(0.15, 0.6 - level_ * 0.05)
end

@native local function level(hero: {any}, power: number)
	return hero.levels[power] or 1
end

local heart: number = 400

local function synced_heart(value: number)
	heart = value
	rivet_show(rivet_shows[2])
end

remote_synced_heart.OnClientEvent:Connect(rivet_thread("remote `synced_heart`", function(...)
	synced_heart(rivet_unpack.synced_heart(...))
end, true))

local left: number = 0

local function synced_left(value: number)
	left = value
	rivet_show(rivet_shows[3])
end

remote_synced_left.OnClientEvent:Connect(rivet_thread("remote `synced_left`", function(...)
	synced_left(rivet_unpack.synced_left(...))
end, true))

local nova_ready: boolean = true

local function nova_cooled(seconds: number)
	nova_ready = false
	rivet_show(rivet_shows[4])

	task.delay(seconds, rivet_thread("`after` at powers.rivet:46", function()
		nova_ready = true
		rivet_show(rivet_shows[4])
	end, true))
end

remote_nova_cooled.OnClientEvent:Connect(rivet_thread("remote `nova_cooled`", nova_cooled, true))
local round: {any} = {stage = 0, wave = 0, ends = (rivet_clock or workspace:GetServerTimeNow())}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[5])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[6])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _1 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _1 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _1
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local _2 = math.floor(math.max(seconds, 0) + 1e-6)
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	local whole: number = _2
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _3 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_3 / scale, places)
end

local shop_open: boolean = false

local function round_text()
	local _4 = round.stage

	if _4 == 0 then
		return "Waiting for players"
	elseif _4 == 1 then
		return `The round starts in {clock_to(round.ends, 0)}`
	elseif _4 == 2 then
		return `Wave {round.wave} of {10}: {left} monsters`
	elseif _4 == 3 then
		return `Wave {round.wave + 1} comes in {clock_to(round.ends, 0)}`
	elseif _4 == 4 then
		return "The heart held!"
	else
		return `The heart fell on wave {round.wave}`
	end
end

local function pay_color(cost: number)
	return if Hero.record.coins >= cost then GREEN else GREY
end

local function next_price(power: number)
	return Power_price(power, level(Hero.record, power) + 1)
end

local function shop_row(power: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 64)
	frame.BackgroundColor3 = PANEL

	do
		do
			local _5 = Instance.new("UICorner")
			_5.CornerRadius = UDim.new(0, 8)
			_5.Parent = frame
		end

		do
			local _6 = Instance.new("TextLabel")

			local function _7()
				_6.Text = `{rivet_show_Power(power)}  {level(Hero.record, power)}`
			end

			rivet_follow(_6, _7, rivet_shows[10], rivet_shows[17])
			_6.Position = UDim2.new(0, 12, 0, 6)
			_6.Size = UDim2.new(1, -128, 0, 30)
			_6.BackgroundTransparency = 1
			_6.TextColor3 = LIGHT
			_6.TextScaled = true
			_6.TextXAlignment = Enum.TextXAlignment.Left
			_6.Font = Enum.Font.BuilderSansBold
			_6.Parent = frame
		end

		do
			local _8 = Instance.new("TextLabel")

			local function _9()
				_8.Text = Power_says(power, level(Hero.record, power))
			end

			rivet_follow(_8, _9, rivet_shows[10], rivet_shows[17])
			_8.Position = UDim2.new(0, 12, 0, 36)
			_8.Size = UDim2.new(1, -128, 0, 20)
			_8.BackgroundTransparency = 1
			_8.TextColor3 = GOLD
			_8.TextScaled = true
			_8.TextXAlignment = Enum.TextXAlignment.Left
			_8.Parent = frame
		end

		local raise = Instance.new("TextButton")

		local function _10()
			raise.Text = short(next_price(power))
		end

		rivet_follow(raise, _10, rivet_shows[10], rivet_shows[17])
		raise.Position = UDim2.new(1, -104, 0.5, -20)
		raise.Size = UDim2.new(0, 92, 0, 40)

		local function _11()
			raise.BackgroundColor3 = pay_color(next_price(power))
		end

		rivet_follow(raise, _11, rivet_shows[9], rivet_shows[10], rivet_shows[17])
		raise.TextColor3 = LIGHT
		raise.TextScaled = true
		raise.Font = Enum.Font.BuilderSansBold

		do
			do
				local _12 = Instance.new("UICorner")
				_12.CornerRadius = UDim.new(0, 6)
				_12.Parent = raise
			end
		end

		raise.Parent = frame

		raise.Activated:Connect(rivet_thread("`on` at screen.rivet:68", function()
			local _13 = buffer.create(1)
			buffer.writeu8(_13, 0, power)
			remote_buy:FireServer(_13)
		end, true))
	end

	return frame
end

local function board_row(line: {any})
	local _14 = Instance.new("TextLabel")

	local function _15()
		_14.Text = `{line.rank}.  {line.name}    {line.kills} kills    +{line.coins}`
	end

	rivet_follow(_14, _15, rivet_shows[15])
	_14.Size = UDim2.new(1, 0, 0, 34)

	local function _16()
		_14.LayoutOrder = line.rank
	end

	rivet_follow(_14, _16, rivet_shows[15])
	_14.BackgroundTransparency = 1

	local function _17()
		if line.rank == 1 then
			_14.TextColor3 = GOLD
		else
			_14.TextColor3 = LIGHT
		end
	end

	rivet_follow(_14, _17, rivet_shows[15])
	_14.TextScaled = true
	return _14
end

do
	local function _18()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:99")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Keep"
		screengui.ResetOnSpawn = false

		do
			local frame_ = Instance.new("Frame")
			frame_.Position = UDim2.new(0.5, -220, 0, 12)
			frame_.Size = UDim2.new(0, 440, 0, 76)
			frame_.BackgroundColor3 = PANEL
			frame_.BackgroundTransparency = 0.1

			do
				do
					local _19 = Instance.new("UICorner")
					_19.CornerRadius = UDim.new(0, 10)
					_19.Parent = frame_
				end

				do
					local _20 = Instance.new("TextLabel")
					local _21

					local function _22()
						local _23
						_23 = round_text()

						if _23 ~= _21 then
							_21 = _23
							_20.Text = _23
						end
					end

					rivet_follow(_20, _22, rivet_shows[3], rivet_shows[5], rivet_shows[12], rivet_shows[13], rivet_shows[14], rivet_shows[18])
					_20.Position = UDim2.new(0, 12, 0, 6)
					_20.Size = UDim2.new(1, -24, 0, 34)
					_20.BackgroundTransparency = 1
					_20.TextColor3 = LIGHT
					_20.TextScaled = true
					_20.Font = Enum.Font.BuilderSansBold
					_20.Parent = frame_
				end

				local frame__ = Instance.new("Frame")
				frame__.Position = UDim2.new(0, 12, 1, -26)
				frame__.Size = UDim2.new(1, -24, 0, 14)
				frame__.BackgroundColor3 = GREY

				do
					do
						local _24 = Instance.new("UICorner")
						_24.CornerRadius = UDim.new(0, 7)
						_24.Parent = frame__
					end

					local frame___ = Instance.new("Frame")

					local function _25()
						frame___.Size = UDim2.new(heart / 400, 0, 1, 0)
					end

					rivet_follow(frame___, _25, rivet_shows[2])

					local function _26()
						if heart * 4 > 400 then
							frame___.BackgroundColor3 = FROST
						else
							frame___.BackgroundColor3 = RED
						end
					end

					rivet_follow(frame___, _26, rivet_shows[2])

					do
						do
							local _27 = Instance.new("UICorner")
							_27.CornerRadius = UDim.new(0, 7)
							_27.Parent = frame___
						end
					end

					frame___.Parent = frame__
				end

				frame__.Parent = frame_
			end

			frame_.Parent = screengui

			do
				local _28 = Instance.new("TextLabel")

				local function _29()
					_28.Text = `{short(Hero.record.coins)} coins    best wave {Hero.record.best_wave}`
				end

				rivet_follow(_28, _29, rivet_shows[8], rivet_shows[9])
				_28.Position = UDim2.new(0, 16, 0, 16)
				_28.Size = UDim2.new(0, 300, 0, 32)
				_28.BackgroundTransparency = 1
				_28.TextColor3 = GOLD
				_28.TextStrokeTransparency = 0.4
				_28.TextScaled = true
				_28.TextXAlignment = Enum.TextXAlignment.Left
				_28.Font = Enum.Font.BuilderSansBold
				_28.Parent = screengui
			end

			local textlabel = Instance.new("TextLabel")
			textlabel.Text = "Click: bolt"
			textlabel.Position = UDim2.new(0.5, -230, 1, -84)
			textlabel.Size = UDim2.new(0, 220, 0, 56)
			textlabel.BackgroundColor3 = FROST
			textlabel.TextColor3 = PANEL
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _30 = Instance.new("UICorner")
					_30.CornerRadius = UDim.new(0, 10)
					_30.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")

			local function _31()
				if nova_ready then
					textlabel_.Text = "Q: nova"
				else
					textlabel_.Text = "Q: nova, charging"
				end
			end

			rivet_follow(textlabel_, _31, rivet_shows[4])
			textlabel_.Position = UDim2.new(0.5, 10, 1, -84)
			textlabel_.Size = UDim2.new(0, 220, 0, 56)

			local function _32()
				if nova_ready then
					textlabel_.BackgroundColor3 = EMBER
				else
					textlabel_.BackgroundColor3 = GREY
				end
			end

			rivet_follow(textlabel_, _32, rivet_shows[4])
			textlabel_.TextColor3 = PANEL
			textlabel_.TextScaled = true
			textlabel_.Font = Enum.Font.BuilderSansBold

			do
				do
					local _33 = Instance.new("UICorner")
					_33.CornerRadius = UDim.new(0, 10)
					_33.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui

			do
				local _34 = Instance.new("TextLabel")

				local function _35()
					_34.Text = note
				end

				rivet_follow(_34, _35, rivet_shows[1])

				local function _36()
					_34.Visible = note ~= ""
				end

				rivet_follow(_34, _36, rivet_shows[1])
				_34.Position = UDim2.new(0.5, -260, 1, -132)
				_34.Size = UDim2.new(0, 520, 0, 36)
				_34.BackgroundColor3 = PANEL
				_34.BackgroundTransparency = 0.2
				_34.TextColor3 = LIGHT
				_34.TextScaled = true
				_34.Parent = screengui
			end

			local shop_button = Instance.new("TextButton")

			local function _37()
				if shop_open then
					shop_button.Text = "Close (B)"
				else
					shop_button.Text = "Shop (B)"
				end
			end

			rivet_follow(shop_button, _37, rivet_shows[7])
			shop_button.Position = UDim2.new(1, -152, 0, 16)
			shop_button.Size = UDim2.new(0, 136, 0, 40)
			shop_button.BackgroundColor3 = GOLD
			shop_button.TextColor3 = PANEL
			shop_button.TextScaled = true
			shop_button.Font = Enum.Font.BuilderSansBold

			do
				do
					local _38 = Instance.new("UICorner")
					_38.CornerRadius = UDim.new(0, 8)
					_38.Parent = shop_button
				end
			end

			shop_button.Parent = screengui

			shop_button.Activated:Connect(rivet_thread("`on` at screen.rivet:199", function()
				shop_open = not shop_open
				rivet_show(rivet_shows[7])
			end, true))

			local frame____ = Instance.new("Frame")

			local function _39()
				frame____.Visible = shop_open
			end

			rivet_follow(frame____, _39, rivet_shows[7])
			frame____.Position = UDim2.new(1, -336, 0, 68)
			frame____.Size = UDim2.new(0, 320, 0, 220)
			frame____.BackgroundTransparency = 1

			do
				do
					local _40 = Instance.new("UIListLayout")
					_40.Padding = UDim.new(0, 8)
					_40.Parent = frame____
				end

				do
					for _, power: number in Power_all() do
						shop_row(power).Parent = frame____
					end
				end
			end

			frame____.Parent = screengui
			local frame_____ = Instance.new("Frame")

			local function _41()
				frame_____.Visible = #board > 0
			end

			rivet_follow(frame_____, _41, rivet_shows[6], rivet_shows[16])
			frame_____.Position = UDim2.new(0.5, -200, 0.5, -150)
			frame_____.Size = UDim2.new(0, 400, 0, 300)
			frame_____.BackgroundColor3 = PANEL
			frame_____.BackgroundTransparency = 0.1

			do
				do
					local _42 = Instance.new("UICorner")
					_42.CornerRadius = UDim.new(0, 10)
					_42.Parent = frame_____
				end

				do
					local _43 = Instance.new("UIPadding")
					_43.PaddingTop = UDim.new(0, 12)
					_43.PaddingLeft = UDim.new(0, 12)
					_43.PaddingRight = UDim.new(0, 12)
					_43.Parent = frame_____
				end

				do
					local _44 = Instance.new("UIListLayout")
					_44.Padding = UDim.new(0, 6)
					_44.SortOrder = Enum.SortOrder.LayoutOrder
					_44.Parent = frame_____
				end

				@native local function _45()
					local function _46(line: {any}, _47)
						local _48 = board_row(line)
						_48.Parent = frame_____
						rivet_made(_47, _48)
					end

					for _, line: {any} in board do
						rivet_row(line, _46)
					end
				end

				rivet_rows(frame_____, _45, true, "flat", rivet_shows[6])
			end

			frame_____.Parent = screengui
		end

		screengui.Parent = gui
		local mouse = me:GetMouse()

		if mouse == nil then
			return
		end

		input_Spells_actions.bolt.Pressed:Connect(rivet_thread("`on` at screen.rivet:236", function()
			remote_bolt:FireServer(mouse.Hit.Position)
		end, true))

		input_Spells_actions.nova.Pressed:Connect(rivet_thread("`on` at screen.rivet:240", function()
			remote_nova:FireServer()
		end, true))

		input_Spells_actions.shop.Pressed:Connect(rivet_thread("`on` at screen.rivet:244", function()
			shop_open = not shop_open
			rivet_show(rivet_shows[7])
		end, true))
	end

	_18()
end

return {
	["look"] = {
		short = short,
	},
	["hero"] = {
		bolt_damage = bolt_damage,
		nova_radius = nova_radius,
		bolt_wait = bolt_wait,
		level = level,
		Power = {
			Bolt = 0,
			Nova = 1,
			Haste = 2,
			says = Power_says,
			price = Power_price,
			all = Power_all,
		},
	},
	["monsters"] = {
		Kind = {
			Grunt = 0,
			Runner = 1,
			Brute = 2,
			Boss = 3,
		},
	},
	["round"] = {
		Stage = {
			Waiting = 0,
			Starting = 1,
			Fighting = 2,
			Resting = 3,
			Won = 4,
			Lost = 5,
		},
	},
}
