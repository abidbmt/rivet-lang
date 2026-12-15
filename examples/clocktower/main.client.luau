--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1360 334 1366 708 1374 15 1385 81 1386 82 1387 83 1390 86 1393 87 1394 86 1395 88 1396 86 1397 89 1398 86 1399 90 1400 86 1401 83 1403 95 1404 96 1405 97 1406 96 1408 102 1409 103 1410 104 1411 103 1413 109 1414 110 1415 111 1418 114 1419 116 1420 114 1422 124 1423 125 1424 124 1426 129 1427 130 1428 129 1430 202 1441 437 1442 438 1443 439 1444 441 1445 442 1446 443 1447 444 1448 445 1449 453 1458 568 1459 569 1460 568 1462 578 1463 579 1464 580 1465 581 1468 582 1471 585 1474 582 1476 590 1477 591 1478 592 1481 591 1483 596 1484 597 1485 596 1487 606 1488 607 1489 606 1491 611 1492 612 1496 613 1497 612 1499 614 1500 612 1502 615 1503 612 1504 611 1506 619 1507 620 1512 621 1513 620 1514 622 1515 620 1516 619 1518 643 1533 644 1548 652 1564 666 1579 676 1593 629 1594 630 1598 631 1600 632 1608 636 1610 637 1611 638 1612 639 1613 640 1614 641 1615 642 1616 643 1630 644 1644 636 1649 649 1651 650 1652 651 1653 652 1667 653 1668 654 1669 655 1670 649 1678 630 1680 662 1681 663 1683 664 1685 665 1690 666 1704 667 1705 668 1706 669 1707 670 1708 671 1709 663 1711 674 1716 675 1718 676 1732 677 1733 678 1734 679 1735 680 1736 681 1737 682 1738 675 1742 674 1746 687 1747 688 1749 690 1750 691 1752 692 1753 693 1755 695 1756 696 1757 697 1763 690 1765 793 1766 794 1779 795 1790 794 1792 798 1793 799 1797 800 1798 799 1800 801 1801 799 1803 803 1804 804 1805 803 1806 798 1808 810 1809 811 1818 812 1827 813 1828 812 1830 816 1831 817 1832 819 1833 817 1835 826 1836 827 1842 829 1843 827 1845 837 1846 838 1847 837 1849 841 1850 842 1852 843 1858 844 1859 845 1860 846 1861 847 1862 848 1863 842 1864 841 1866 852 1867 853 1878 854 1886 856 1888 857 1889 858 1890 859 1891 860 1892 861 1893 862 1894 863 1895 856 1899 853 1900 856 1902 874 1916 904 1930 868 1932 869 1933 870 1939 872 1942 873 1943 874 1957 875 1958 876 1959 877 1960 878 1961 879 1962 880 1963 881 1964 882 1966 883 1967 884 1973 885 1981 873 1982 888 1983 889 1984 890 1985 891 1986 892 1987 893 1989 895 1995 896 2003 897 2009 898 2021 899 2026 900 2027 901 2028 903 2029 904 2043 905 2044 906 2045 907 2046 908 2047 909 2049 910 2050 911 2057 903 2059 914 2060 915 2063 888 2064 919 2065 920 2066 921 2067 922 2068 923 2069 924 2071 925 2072 926 2078 927 2086 928 2092 929 2094 931 2096 932 2107 919 2108 936 2112 937 2118 938 2123 939 2124 940 2125 941 2126 942 2127 943 2128 944 2129 945 2131 946 2132 947 2139 936 2140 872 2146 0", {"assets.rivet", 0, "board.rivet", 5, "rules.rivet", 50, "rivet/round.rivet", 171, "round.rivet", 190, "climbers.rivet", 316, "look.rivet", 433, "tower.rivet", 445, "rivet/time.rivet", 566, "clockwork.rivet", 598, "rivet/note.rivet", 686, "keeper.rivet", 700, "screen.rivet", 783, "main.rivet", 950}, debug.info(1, "l") - 10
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

-- The sets a value given to a function follows: those of where it is read,
-- then each list its parameters were given, none when a call gave none.
local function rivet_given(own: { RivetSet }, ...: { RivetSet }?): { RivetSet }
	local out = own

	for i = 1, select("#", ...) do
		local sets = select(i, ...)

		if sets ~= nil then
			if out == own then
				out = table.clone(own)
			end

			table.move(sets, 1, #sets, #out + 1, out)
		end
	end

	return out
end

-- A property that reads what a function was given: it follows the sets its
-- call gave, and is set once when the value given follows nothing.
local function rivet_follow_given(instance: Instance, show: () -> (), sets: { RivetSet }?)
	if sets == nil or #sets == 0 then
		show()
	else
		rivet_follow(instance, show, table.unpack(sets))
	end
end

local rivet_ticking = false
local rivet_tick_gone: { () -> () } = {}

local function rivet_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
	local insts = list[1]
	local n = #insts + 1
	local handle: { number? } = { n }
	insts[n] = instance
	list[2][n] = last
	list[3][n] = handle

	for k = 1, select("#", ...) do
		list[k + 3][n] = (select(k, ...))
	end

	local function stop()
		if rivet_ticking then
			table.insert(rivet_tick_gone, stop)
			return
		end

		local at = handle[1]

		if at ~= nil then
			handle[1] = nil
			local m = #insts

			for _, column in list do
				column[at] = column[m]
				column[m] = nil
			end

			if at ~= m then
				list[3][at][1] = at
			end
		end
	end

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
	return handle
end

local rivet_tick_runs: { () -> () } = {}

local function rivet_tick_end()
	rivet_ticking = false

	if #rivet_tick_gone > 0 then
		local gone = rivet_tick_gone
		rivet_tick_gone = {}

		for _, stop in gone do
			stop()
		end
	end
end

-- A frame that stopped on an error ends its rows first.
@native local function rivet_tick_all(set: RivetSet)
	rivet_tick_end()
	rivet_ticking = true

	for i = 1, #rivet_tick_runs do
		rivet_tick_runs[i]()
	end

	rivet_tick_end()

	if #set.list > 0 then
		rivet_show(set)
	end
end

local rivet_ticks = { { {}, {}, {}, {} }, { {}, {}, {}, {} }, { {}, {}, {}, {}, {} }, { {}, {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- board
	rivet_set(), -- round
	rivet_set(), -- wound_at
	rivet_set(), -- note
	rivet_set(), -- Row.best
	rivet_set(), -- Row.started
	rivet_set(), -- Climber.wind_ready
	rivet_set(), -- Keeper.best
	rivet_set(), -- Keeper.coins
	rivet_set(), -- Keeper.gift
	rivet_set(), -- ClockFace.size
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- the clock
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

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[12]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[13]) rivet_clock = nil if not ok then error(message, 0) end end)
rivet_watch_tag("ClockFace", "Part", "size", rivet_shows[11])

local function rivet_ClockFace_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 16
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

local Step_Stone = table.freeze({"Stone"})
local Round_Waiting = table.freeze({"Waiting"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_open_gift = rivet_remotes:WaitForChild("open_gift")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_wound_at = rivet_remotes:WaitForChild("synced_wound_at")
local remote_input_Tower_ring = rivet_remotes:WaitForChild("input Tower.ring")
local remote_input_Tower_wind = rivet_remotes:WaitForChild("input Tower.wind")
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

	@native function rivet_unpack.synced_board(b, x)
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
				local v6
				local t7 = buffer.readu8(b, at)
				at += 1

				if t7 == 1 then
					local v8 = buffer.readf64(b, at)
					v6 = v8
					at += 8
				end

				local v9
				local t10 = buffer.readu8(b, at)
				at += 1

				if t10 == 1 then
					local v11 = buffer.readf64(b, at)
					v9 = v11
					at += 8
				end

				local v12
				v12, at = readint(b, at, len)
				v3 = {name = v4, started = v6, best = v9, rings = v12}
			end

			a1[i2] = v3
		end

		return a1
	end

	function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			a1 = Round_Waiting
		elseif c1 == 1 then
			local v2 = buffer.readf64(b, at)
			a1 = {"Climbing", v2}
			at += 8
		else
			local v3 = buffer.readf64(b, at)
			local v4
			local t5 = buffer.readu8(b, at + 8)
			at += 9

			if t5 == 1 then
				local n7
				n7, at = readuint(b, at, len)
				local v6 = buffer.readstring(b, at, n7)
				at += n7
				v4 = v6
			end

			local v8 = buffer.readf64(b, at)
			a1 = {"Resting", v3, v4, v8}
			at += 8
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

local input_Tower, input_Tower_actions = rivet_input("Tower", {
	{ "ring", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Ring", "presses", remote_input_Tower_ring },
	{ "wind", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonY } }, "Wind", "presses", remote_input_Tower_wind },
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

local Climber = rivet_mine("Climber", function()
	return {wind_ready = (rivet_clock or workspace:GetServerTimeNow())}
end, {
	{"wind_ready", "number", nil},
}, rivet_shows[7])

local Keeper = rivet_mine("Keeper", function()
	return {coins = 0, best = nil, gift = nil}
end, {
	{"coins", "int", nil},
	{"best", {maybe = "number"}, nil},
	{"gift", {maybe = "number"}, nil},
}, rivet_shows[8], rivet_shows[9], rivet_shows[10])

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[1])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

@native local function step_kind(n: number)
	if n <= 3 then
		return Step_Stone
	end

	local _1 = n % 6

	if _1 == 1 then
		return {"Beat", false}
	elseif _1 == 2 then
		return {"Beat", true}
	elseif _1 == 4 then
		return {"Piston", n / 12}
	else
		return Step_Stone
	end
end

@native local function step_at(n: number)
	local turn: number = math.rad(n * 25)
	return CFrame.new(math.sin(turn) * 18, n * 3.5, math.cos(turn) * 18) * CFrame.Angles(0, turn, 0)
end

@native local function standing(odd: boolean, since_: number)
	local first: boolean = since_ % 4 < 2
	return first ~= odd
end

@native local function step_look(odd: boolean, since_: number)
	if not standing(odd, since_) then
		return 0.85
	end

	local left_: number = 2 - since_ % 2
	return if left_ < 0.5 then 0.6 - left_ else 0
end

@native local function lift(phase: number, since_: number)
	return 3 * math.sin((since_ / 6 + phase) * 2 * math.pi)
end

@native local function sweep(left_: number)
	return math.rad(360 * (1 - math.clamp(left_, 0, 180) / 180))
end

local round: {any} = Round_Waiting

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[2])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local BEAT_ODD: Color3 = Color3.fromRGB(96, 170, 230)
local BEAT_EVEN: Color3 = Color3.fromRGB(240, 128, 96)
local IRON: Color3 = Color3.fromRGB(70, 74, 84)
local FACE: Color3 = Color3.fromRGB(244, 236, 214)
local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)
local wound_at: number = (rivet_clock or workspace:GetServerTimeNow())

local function synced_wound_at(value: number)
	wound_at = value
	rivet_show(rivet_shows[3])
end

remote_synced_wound_at.OnClientEvent:Connect(rivet_thread("remote `synced_wound_at`", synced_wound_at, true))

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _2 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _2 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _2
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _3 = math.floor(math.max(seconds, 0) + 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_3)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _4 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _4 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_4 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock((rivet_clock or workspace:GetServerTimeNow()) - start, places)
end

@native local function since()
	return (rivet_clock or workspace:GetServerTimeNow()) - wound_at
end

@native local function face_text()
	local _5 = round
	local _6 = _5[1]

	if _6 == "Waiting" then
		return "--:--"
	elseif _6 == "Climbing" then
		local ends = _5[2]
		return clock_to(ends, 0)
	else
		local at = _5[2]
		return clock_to(at, 0)
	end
end

@native local function left()
	local _7 = round
	local _8 = _7[1]

	if _8 == "Climbing" then
		local ends = _7[2]
		return ends - (rivet_clock or workspace:GetServerTimeNow())
	else
		return 180
	end
end

table.insert(rivet_tick_runs, @native function()
	local _9 = rivet_ticks[1]
	local _10, _11, _13 = _9[1], _9[2], _9[4]

	for _12 = #_10, 1, -1 do
		local _14: boolean = _13[_12]
		local _15 = step_look(_14, since())

		if _15 ~= _11[_12] then
			_11[_12] = _15
			_10[_12].Transparency = _15
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _16 = rivet_ticks[2]
	local _17, _18, _20 = _16[1], _16[2], _16[4]

	for _19 = #_17, 1, -1 do
		local _21: boolean = _20[_19]
		local _22 = standing(_21, since())

		if _22 ~= _18[_19] then
			_18[_19] = _22
			_17[_19].CanCollide = _22
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _23 = rivet_ticks[3]
	local _24, _25, _27, _28 = _23[1], _23[2], _23[4], _23[5]

	for _26 = #_24, 1, -1 do
		local _29: number = _27[_26]
		local _30: number = _28[_26]
		local _31 = step_at(_29) + Vector3.new(0, lift(_30, since()), 0)

		if _31 ~= _25[_26] then
			_25[_26] = _31
			_24[_26].CFrame = _31
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _32 = rivet_ticks[4]
	local _33, _34, _36 = _32[1], _32[2], _32[4]

	for _35 = #_33, 1, -1 do
		local _37 = _36[_35]
		local _38 = _37.CFrame * CFrame.new(0, 0, -0.7) * CFrame.Angles(0, 0, -sweep(left())) * CFrame.new(0, rivet_ClockFace_size(_37) * 0.2, 0)

		if _38 ~= _34[_35] then
			_34[_35] = _38
			_33[_35].CFrame = _38
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _39 = rivet_ticks[5]
	local _40, _41 = _39[1], _39[2]

	for _42 = #_40, 1, -1 do
		local _43 = face_text()

		if _43 ~= _41[_42] then
			_41[_42] = _43
			_40[_42].Text = _43
		end
	end
end)

do
	local folder = Instance.new("Folder")
	folder.Name = "Clockwork"

	do
		do
			for n = 1, 36 do
				do
					local _44 = step_kind(n)
					local _45 = _44[1]

					if _45 == "Stone" then
					elseif _45 == "Beat" then
						local odd = _44[2]

						do
							local _46 = Instance.new("Part")
							_46.Name = `Beat {n}`
							_46.Size = Vector3.new(7, 1, 6)
							_46.CFrame = step_at(n)
							_46.Color = if odd then BEAT_ODD else BEAT_EVEN
							_46.Material = Enum.Material.Neon
							_46.Anchored = true
							local _47 = rivet_tick(rivet_ticks[1], _46, nil, odd)

							local function _48()
								local _49
								_49 = step_look(odd, since())
								local _50 = _47[1]

								if _50 ~= nil and _49 ~= rivet_ticks[1][2][_50] then
									rivet_ticks[1][2][_50] = _49
									_46.Transparency = _49
								end
							end

							rivet_follow(_46, _48, rivet_shows[3])
							local _51 = rivet_tick(rivet_ticks[2], _46, nil, odd)

							local function _52()
								local _53
								_53 = standing(odd, since())
								local _54 = _51[1]

								if _54 ~= nil and _53 ~= rivet_ticks[2][2][_54] then
									rivet_ticks[2][2][_54] = _53
									_46.CanCollide = _53
								end
							end

							rivet_follow(_46, _52, rivet_shows[3])
							_46.Parent = folder
						end
					else
						local phase = _44[2]

						do
							local _55 = Instance.new("Part")
							_55.Name = `Piston {n}`
							_55.Size = Vector3.new(7, 1, 6)
							local _56 = rivet_tick(rivet_ticks[3], _55, nil, n, phase)

							local function _57()
								local _58
								_58 = step_at(n) + Vector3.new(0, lift(phase, since()), 0)
								local _59 = _56[1]

								if _59 ~= nil and _58 ~= rivet_ticks[3][2][_59] then
									rivet_ticks[3][2][_59] = _58
									_55.CFrame = _58
								end
							end

							rivet_follow(_55, _57, rivet_shows[3])
							_55.Color = IRON
							_55.Material = Enum.Material.DiamondPlate
							_55.Anchored = true
							_55.Parent = folder
						end
					end
				end
			end
		end
	end

	folder.Parent = workspace

	rivet_tag_signal("ClockFace", "Part", true):Connect(rivet_thread("`on` at clockwork.rivet:64", function(face)
		do
			local _60 = Instance.new("Part")
			_60.Name = "Hand"

			local function _61()
				_60.Size = Vector3.new(0.6, rivet_ClockFace_size(face) * 0.4, 0.4)
			end

			rivet_follow(_60, _61, rivet_shows[11])
			local _62 = rivet_tick(rivet_ticks[4], _60, nil, face)

			local function _63()
				local _64
				_64 = face.CFrame * CFrame.new(0, 0, -0.7) * CFrame.Angles(0, 0, -sweep(left())) * CFrame.new(0, rivet_ClockFace_size(face) * 0.2, 0)
				local _65 = _62[1]

				if _65 ~= nil and _64 ~= rivet_ticks[4][2][_65] then
					rivet_ticks[4][2][_65] = _64
					_60.CFrame = _64
				end
			end

			rivet_follow(_60, _63, rivet_shows[2], rivet_shows[11])
			_60.Color = IRON
			_60.Material = Enum.Material.Metal
			_60.Anchored = true
			_60.CanCollide = false
			_60.Parent = face
		end

		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Name = "Time"
		surfacegui.Face = Enum.NormalId.Front

		do
			do
				local _66 = Instance.new("TextLabel")
				local _67 = rivet_tick(rivet_ticks[5], _66, nil)

				local function _68()
					local _69
					_69 = face_text()
					local _70 = _67[1]

					if _70 ~= nil and _69 ~= rivet_ticks[5][2][_70] then
						rivet_ticks[5][2][_70] = _69
						_66.Text = _69
					end
				end

				rivet_follow(_66, _68, rivet_shows[2])
				_66.Position = UDim2.new(0, 0, 0.62, 0)
				_66.Size = UDim2.new(1, 0, 0.3, 0)
				_66.BackgroundTransparency = 1
				_66.TextColor3 = FACE
				_66.TextScaled = true
				_66.Font = Enum.Font.Fantasy
				_66.Parent = surfacegui
			end
		end

		surfacegui.Parent = face
	end, true))
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[4])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[4])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

local function mine()
	local me: string
	local it____ = Players.LocalPlayer

	if it____ ~= nil then
		me = it____.Name
	else
		me = nil
	end

	if me == nil then
		return nil
	end

	local _71 = board
	local _72 = nil

	for _, row: {any} in _71 do
		if row.name == me then
			_72 = row
			break
		end
	end

	return _72
end

@native local function round_text()
	local _73 = round
	local _74 = _73[1]

	if _74 == "Waiting" then
		return "Waiting for a climber"
	elseif _74 == "Climbing" then
		local ends = _73[2]
		return "Ring the bell at the top: " .. clock_to(ends, 0) .. " left"
	else
		local next, winner, took = _73[2], _73[3], _73[4]
		local who: string = if winner ~= nil then winner .. " rang fastest, in " .. clock(took, 2) else "Nobody rang the bell"
		return who .. ". Next climb in " .. clock_to(next, 0)
	end
end

local function climb_text(row: {any})
	local running: string
	local started: number? = row.started

	if started ~= nil then
		running = clock_since(started, 1)
	else
		running = "-"
	end

	local best: string
	local took: number? = row.best

	if took ~= nil then
		best = clock(took, 2)
	else
		best = "-"
	end

	return row.name .. "   " .. running .. "   best " .. best
end

local function wind_text()
	local ready: number = Climber.record.wind_ready
	return if (rivet_clock or workspace:GetServerTimeNow()) < ready then "Wind again in " .. clock_to(ready, 0) else "Wind up: jump higher for three seconds"
end

@native local function gift_text()
	local next: number = Keeper.record.gift

	if next == nil then
		return `Open your gift of {50} coins`
	end

	return if (rivet_clock or workspace:GetServerTimeNow()) < next then "Next gift in " .. clock_to(next, 0) else `Open your gift of {50} coins`
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number, text_get, text_sets)
	local _75 = Instance.new("TextLabel")

	local function _76()
		local text: string = if text_get then text_get() else text
		_75.Text = text
	end

	rivet_follow_given(_75, _76, text_sets)
	_75.Size = UDim2.new(1, 0, 0, high)
	_75.BackgroundTransparency = 1
	_75.TextColor3 = colour
	_75.TextScaled = true
	_75.TextXAlignment = Enum.TextXAlignment.Left
	return _75
end

local function hint(action, text: string)
	local frame = Instance.new("Frame")

	local function _77()
		frame.Visible = not by_touch()
	end

	rivet_follow(frame, _77, rivet_shows[12])
	frame.Size = UDim2.new(1, 0, 0, 22)
	frame.BackgroundTransparency = 1

	do
		do
			local _78 = Instance.new("InputActionLabel")
			_78.InputAction = action
			_78.Size = UDim2.new(0, 22, 0, 22)
			_78.TextColor3 = LIGHT
			_78.Parent = frame
		end

		do
			local _79 = Instance.new("TextLabel")
			_79.Text = text
			_79.Position = UDim2.new(0, 28, 0, 0)
			_79.Size = UDim2.new(1, -28, 1, 0)
			_79.BackgroundTransparency = 1
			_79.TextColor3 = DIM
			_79.TextScaled = true
			_79.TextXAlignment = Enum.TextXAlignment.Left
			_79.Parent = frame
		end
	end

	return frame
end

table.insert(rivet_tick_runs, @native function()
	local _80 = rivet_ticks[6]
	local _81, _82 = _80[1], _80[2]

	for _83 = #_81, 1, -1 do
		local _84 = round_text()

		if _84 ~= _82[_83] then
			_82[_83] = _84
			_81[_83].Text = _84
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _85 = rivet_ticks[7]
	local _86, _87 = _85[1], _85[2]

	for _88 = #_86, 1, -1 do
		local _89 = gift_text()

		if _89 ~= _87[_88] then
			_87[_88] = _89
			_86[_88].Text = _89
		end
	end
end)

do
	local function _90()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:87")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Clocktower"
		screengui.ResetOnSpawn = false
		local textlabel = Instance.new("TextLabel")
		local _91 = rivet_tick(rivet_ticks[6], textlabel, nil)

		local function _92()
			local _93
			_93 = round_text()
			local _94 = _91[1]

			if _94 ~= nil and _93 ~= rivet_ticks[6][2][_94] then
				rivet_ticks[6][2][_94] = _93
				textlabel.Text = _93
			end
		end

		rivet_follow(textlabel, _92, rivet_shows[2])
		textlabel.AnchorPoint = Vector2.new(0.5, 0)
		textlabel.Position = UDim2.new(0.5, 0, 0, 10)
		textlabel.Size = UDim2.new(0, 520, 0, 40)
		textlabel.BackgroundColor3 = PANEL
		textlabel.BackgroundTransparency = 0.25
		textlabel.TextColor3 = LIGHT
		textlabel.TextScaled = true
		textlabel.Font = Enum.Font.BuilderSansBold

		do
			do
				local _95 = Instance.new("UICorner")
				_95.CornerRadius = UDim.new(0, 10)
				_95.Parent = textlabel
			end

			do
				local _96 = Instance.new("UIPadding")
				_96.PaddingLeft = UDim.new(0, 12)
				_96.PaddingRight = UDim.new(0, 12)
				_96.Parent = textlabel
			end
		end

		textlabel.Parent = screengui
		local frame_ = Instance.new("Frame")
		frame_.AnchorPoint = Vector2.new(0, 1)
		frame_.Position = UDim2.new(0, 16, 1, -16)
		frame_.Size = UDim2.new(0, 320, 0, 168)
		frame_.BackgroundColor3 = PANEL
		frame_.BackgroundTransparency = 0.35

		do
			local _97 = Instance.new("UICorner")
			_97.CornerRadius = UDim.new(0, 10)
			_97.Parent = frame_
		end

		do
			local _98 = Instance.new("UIPadding")
			_98.PaddingTop = UDim.new(0, 8)
			_98.PaddingLeft = UDim.new(0, 12)
			_98.PaddingRight = UDim.new(0, 12)
			_98.Parent = frame_
		end

		do
			local _99 = Instance.new("UIListLayout")
			_99.Padding = UDim.new(0, 4)
			_99.Parent = frame_
		end

		local function _100()
			local row: {any}? = mine()

			if row ~= nil then
				return climb_text(row)
			else
				return ""
			end
		end

		label(_100(), GOLD, 30, _100, { rivet_shows[1], rivet_shows[5], rivet_shows[6], rivet_shows[13] }).Parent = frame_

		local function _101()
			return wind_text()
		end

		label(_101(), LIGHT, 22, _101, { rivet_shows[7], rivet_shows[13] }).Parent = frame_
		hint(input_Tower_actions.wind, "Wind up").Parent = frame_
		hint(input_Tower_actions.ring, "Ring the bell, at the top").Parent = frame_
		local gift = Instance.new("TextButton")
		local _102 = rivet_tick(rivet_ticks[7], gift, nil)

		local function _103()
			local _104
			_104 = gift_text()
			local _105 = _102[1]

			if _105 ~= nil and _104 ~= rivet_ticks[7][2][_105] then
				rivet_ticks[7][2][_105] = _104
				gift.Text = _104
			end
		end

		rivet_follow(gift, _103, rivet_shows[10])
		gift.Size = UDim2.new(1, 0, 0, 28)
		gift.BackgroundColor3 = GOLD
		gift.TextColor3 = PANEL
		gift.TextScaled = true
		gift.AutoButtonColor = true

		do
			do
				local _106 = Instance.new("UICorner")
				_106.CornerRadius = UDim.new(0, 8)
				_106.Parent = gift
			end
		end

		gift.Parent = frame_

		gift.Activated:Connect(rivet_thread("`on` at screen.rivet:131", function()
			remote_open_gift:FireServer()
		end, true))

		frame_.Parent = screengui
		local frame__ = Instance.new("Frame")
		frame__.AnchorPoint = Vector2.new(1, 0)
		frame__.Position = UDim2.new(1, -16, 0, 10)
		frame__.Size = UDim2.new(0, 260, 0, 240)
		frame__.BackgroundColor3 = PANEL
		frame__.BackgroundTransparency = 0.35

		do
			do
				local _107 = Instance.new("UICorner")
				_107.CornerRadius = UDim.new(0, 10)
				_107.Parent = frame__
			end

			do
				local _108 = Instance.new("UIPadding")
				_108.PaddingTop = UDim.new(0, 8)
				_108.PaddingLeft = UDim.new(0, 12)
				_108.PaddingRight = UDim.new(0, 12)
				_108.Parent = frame__
			end

			do
				local _109 = Instance.new("UIListLayout")
				_109.Padding = UDim.new(0, 4)
				_109.Parent = frame__
			end

			label("Climbers", DIM, 24).Parent = frame__

			@native local function _110()
				for _, row: {any} in board do
					local function _111()
						return climb_text(row)
					end

					label(_111(), LIGHT, 22, _111, { rivet_shows[5], rivet_shows[6], rivet_shows[13] }).Parent = frame__
				end
			end

			rivet_remake(frame__, _110, rivet_shows[1])
		end

		frame__.Parent = screengui
		local textlabel_ = Instance.new("TextLabel")
		textlabel_.AutoLocalize = false
		textlabel_.RichText = true

		local function _112()
			textlabel_.Text = note
		end

		rivet_follow(textlabel_, _112, rivet_shows[4])

		local function _113()
			textlabel_.Visible = note ~= ""
		end

		rivet_follow(textlabel_, _113, rivet_shows[4])
		textlabel_.AnchorPoint = Vector2.new(0.5, 0)
		textlabel_.Position = UDim2.new(0.5, 0, 0, 58)
		textlabel_.Size = UDim2.new(0, 340, 0, 30)
		textlabel_.BackgroundColor3 = PANEL
		textlabel_.BackgroundTransparency = 0.3
		textlabel_.TextColor3 = GOLD
		textlabel_.TextScaled = true

		do
			do
				local _114 = Instance.new("UICorner")
				_114.CornerRadius = UDim.new(0, 8)
				_114.Parent = textlabel_
			end
		end

		textlabel_.Parent = screengui
		screengui.Parent = gui
	end

	_90()
end

return {
	["assets"] = {},
	["board"] = {},
	["rules"] = {
		step_kind = step_kind,
		step_at = step_at,
		standing = standing,
		step_look = step_look,
		lift = lift,
		sweep = sweep,
	},
	["round"] = {},
	["climbers"] = {},
	["tower"] = {},
}
