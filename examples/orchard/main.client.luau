--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1494 150 1504 3 1505 9 1508 10 1509 9 1510 11 1511 9 1512 12 1513 9 1515 15 1516 9 1518 3 1519 20 1520 21 1521 20 1522 22 1523 20 1524 23 1525 20 1526 3 1529 38 1530 39 1531 38 1532 40 1533 38 1534 41 1535 38 1536 3 1539 46 1540 3 1542 56 1543 57 1544 56 1546 60 1547 61 1549 63 1550 64 1553 67 1554 64 1556 71 1557 72 1559 74 1560 75 1563 78 1564 75 1566 103 1567 104 1568 103 1570 164 1571 165 1572 166 1573 167 1574 174 1576 176 1577 177 1578 178 1579 177 1580 179 1581 177 1582 180 1583 177 1584 176 1586 296 1587 297 1589 299 1590 300 1592 301 1593 302 1595 304 1596 305 1597 306 1603 299 1605 475 1606 476 1607 477 1609 479 1610 480 1616 481 1618 483 1619 484 1620 485 1624 489 1629 490 1630 489 1632 509 1634 511 1635 512 1639 511 1641 673 1642 674 1643 675 1645 677 1646 678 1649 681 1651 683 1652 684 1653 685 1657 689 1658 690 1659 689 1661 694 1662 695 1663 694 1665 699 1666 700 1679 701 1680 702 1681 701 1683 705 1684 706 1686 707 1692 708 1697 709 1698 710 1699 711 1700 712 1701 713 1702 714 1703 715 1705 716 1706 717 1713 720 1714 721 1716 723 1717 724 1720 727 1723 728 1725 730 1730 734 1731 730 1733 742 1735 743 1736 744 1742 746 1747 747 1750 748 1755 749 1756 750 1757 751 1758 752 1759 753 1760 754 1761 755 1762 756 1763 747 1766 759 1769 760 1774 761 1775 762 1776 763 1777 764 1778 765 1779 766 1780 767 1781 759 1784 770 1786 771 1787 772 1788 773 1789 774 1790 775 1791 776 1792 777 1793 778 1794 770 1797 781 1798 782 1799 783 1800 785 1802 786 1807 787 1808 788 1809 789 1810 790 1812 791 1813 792 1819 794 1822 795 1827 796 1828 797 1829 798 1830 799 1831 800 1832 794 1835 803 1836 804 1837 805 1838 806 1839 807 1840 808 1841 809 1842 810 1844 811 1845 812 1852 803 1854 815 1855 816 1858 819 1859 820 1860 821 1861 822 1862 823 1863 824 1864 825 1865 826 1867 827 1868 828 1875 819 1877 831 1878 832 1882 785 1883 836 1885 837 1891 838 1896 839 1897 840 1898 841 1899 842 1900 843 1901 844 1903 845 1904 846 1911 836 1914 746 1916 851 1917 852 1918 853 1919 854 1920 855 1922 857 1923 858 1926 859 1936 860 1945 861 1946 862 1947 863 1948 864 1949 865 1950 858 1954 852 1957 870 1958 871 1959 872 1960 873 1961 874 1963 876 1964 877 1966 878 1967 879 1968 880 1969 881 1970 882 1971 883 1972 884 1973 877 1977 871 1980 889 1981 890 1987 892 1990 893 1992 894 1995 895 1997 893 2004 0", {"rules.rivet", 0, "grower.rivet", 146, "look.rivet", 161, "orchard.rivet", 182, "rivet/note.rivet", 295, "picking.rivet", 309, "rivet/hits.rivet", 430, "trading.rivet", 491, "screen.rivet", 663, "main.rivet", 898}, debug.info(1, "l") - 9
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
local rivet_names_Fruit = {"Apple", "Pear", "Plum"}

local function rivet_Tree_fruit(i: Instance): any
	local v = i:GetAttribute("fruit")
	local c = if type(v) == "string" then table.find(rivet_names_Fruit, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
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

	function rivet_pack.offer(a1, a2, a3, a4)
		local at = 0
		local x, xn = {}, 0
		xn += 1
		x[xn] = a1
		buffer.writeu8(out, at, a2)
		at += 1
		at = int(at, a3)
		at = int(at, a4)
		return taken(at), x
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

local rivet_aim_input = game:GetService("UserInputService")
local rivet_aim_taps = {}

local rivet_aim_dotted = false

local function rivet_aim_through(ray: Ray)
	local params = RaycastParams.new()
	local player = game:GetService("Players").LocalPlayer

	local character = player and player.Character

	if character ~= nil then
		params.FilterDescendantsInstances = { character }
	end

	local found = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)

	if found ~= nil then
		return { at = found.Position, part = found.Instance }
	end

	return { at = ray.Origin + ray.Direction * 1000, part = nil }
end

local function rivet_aim_now()
	local camera = workspace.CurrentCamera

	if rivet_aim_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_aim_input:GetMouseLocation()
		return rivet_aim_through(camera:ViewportPointToRay(mouse.X, mouse.Y))
	end

	local size = camera.ViewportSize
	return rivet_aim_through(camera:ViewportPointToRay(size.X / 2, size.Y / 2))
end

local function rivet_aim_dot()
	if rivet_aim_dotted then
		return
	end

	rivet_aim_dotted = true
	local player = game:GetService("Players").LocalPlayer

	local gui = player and player:WaitForChild("PlayerGui", math.huge)

	if gui == nil then
		return
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "Rivet aim"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true

	screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad

	rivet_aim_input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad
	end)

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1.5
	edge.Color = Color3.new(0, 0, 0)
	edge.Parent = dot
	dot.Parent = screen
	screen.Parent = gui
end

local function rivet_aims(context: InputContext, actions: { [string]: InputAction }, defs: { any })
	local out = {}
	local aims = {}

	local picked = nil

	local function shade()
		for _, a in aims do
			if a.button ~= nil then
				a.button.BackgroundTransparency = if a == (picked or aims[1]) then 0.1 else 0.45
			end
		end
	end

	for _, d in defs do
		local action = actions[d[1]]
		local text, hears, remote = d[2], d[3], d[4]
		local list = {}

		local pressed = {}

		function pressed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		out[d[1]] = pressed
		local tap = Instance.new("InputBinding")
		tap.Name = "Tap"
		tap.Type = Enum.InputBindingType.Scriptable
		tap.Parent = action
		local aim = { action = action, tap = tap }

		table.insert(aims, aim)

		action.Pressed:Connect(function()
			local t = rivet_aim_taps[action]
			rivet_aim_taps[action] = nil

			local where = if t ~= nil and os.clock() - t[2] < 0.5 then t[1] else rivet_aim_now()

			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], where)
				end
			end
		end)

		if remote ~= nil then
			if hears == "presses" then
				pressed:Connect(function(where)
					remote:FireServer(where.at, where.part)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			else
				pressed:Connect(function(where)
					remote:FireServer(true, where.at, where.part)
				end)

				action.Released:Connect(function()
					remote:FireServer(false)
				end)
			end
		end

		if text ~= nil then
			task.spawn(function()
				local holder = {}
				rivet_touch_button(text, holder)

				aim.button = holder.UIButton

				if aim.button ~= nil then
					aim.button.Activated:Connect(function()
						picked = aim
						shade()
					end)

					shade()
				end
			end)
		end
	end

	rivet_aim_input.TouchTapInWorld:Connect(function(position: Vector2, processed: boolean)
		local aim = picked or aims[1]

		if processed or aim == nil or not context.Enabled or not aim.action.Enabled then
			return
		end

		local camera = workspace.CurrentCamera
		rivet_aim_taps[aim.action] = { rivet_aim_through(camera:ScreenPointToRay(position.X, position.Y)), os.clock() }
		aim.tap:Fire(true)
		aim.tap:Fire(false)
	end)

	task.spawn(rivet_aim_dot)
	return out
end

local input_Hands, input_Hands_actions = rivet_input("Hands", {
	{ "reach", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, nil },
})

local input_Hands_aims = rivet_aims(input_Hands, input_Hands_actions, {
	{ "reach", nil },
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

local Grower = rivet_mine("Grower", function()
	return {coins = 0, basket = {}, picked = 0, pies = 0, trades = 0}
end, {
	{"coins", "int", nil},
	{"basket", {key = {cases = {"Apple", "Pear", "Plum"}}, map = "int"}, nil},
	{"picked", "int", nil},
	{"pies", "int", nil},
	{"trades", "int", nil},
}, rivet_shows[3], rivet_shows[4], rivet_shows[5], rivet_shows[6])

@native local function Fruit_name(self: number, count: number)
	local one: string

	if self == 0 then
		one = "Apple"
	elseif self == 1 then
		one = "Pear"
	else
		one = "Plum"
	end

	return if count == 1 then "1 " .. one else `{count} {one}s`
end

@native local function Fruit_price(self: number)
	if self == 0 then
		return 2
	elseif self == 1 then
		return 3
	else
		return 5
	end
end

@native local function Fruit_needs(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 2
	else
		return 1
	end
end

local function Fruit_all()
	return {0, 1, 2}
end

@native local function held(basket: {any}, fruit: number)
	return basket[fruit] or 0
end

@native local function basket_count(basket: {any})
	local n: number = 0

	for _, fruit: number in Fruit_all() do
		n = n + held(basket, fruit)
	end

	return n
end

@native local function pies_in(basket: {any})
	local pies: number = 24

	for _, fruit: number in Fruit_all() do
		pies = math.min(pies, held(basket, fruit) // Fruit_needs(fruit))
	end

	return pies
end

local function title(pies: number)
	return if pies >= 50 then "Orchard keeper" else if pies >= 20 then "Master baker" else if pies >= 5 then "Baker" else if pies >= 1 then "Picker" else "Newcomer"
end

local PANEL: Color3 = Color3.fromRGB(34, 30, 26)
local LIGHT: Color3 = Color3.fromRGB(240, 232, 214)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 106, 100)
local OFFER: Color3 = Color3.fromRGB(120, 200, 140)

local function fruit_color(fruit: number)
	if fruit == 0 then
		return Color3.fromRGB(220, 50, 50)
	elseif fruit == 1 then
		return Color3.fromRGB(200, 210, 80)
	else
		return Color3.fromRGB(120, 60, 160)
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

@native local function players_near(at: vector, reach: number, except: {any})
	local near_: {any} = {}
	local away: {any} = {}

	for _, player in rivet_playing() do
		local body, _1, _2 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_2.Position - at)

		if distance <= reach and _1.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near_, player)
			away[player] = distance
		end
	end

	local function _3(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near_, _3)
	return near_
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

	for _, fruit: number in Fruit_all() do
		if held(basket, fruit) > 0 then
			parts = if parts == "" then Fruit_name(fruit, held(basket, fruit)) else parts .. ", " .. Fruit_name(fruit, held(basket, fruit))
		end
	end

	local pies: number = pies_in(basket)
	return if pies > 0 then `Basket {count}/{24}: {parts}, enough for {pies} pies` else `Basket {count}/{24}: {parts}`
end

local function asking(fruit: number)
	return held(Grower.record.basket, fruit) * (Fruit_price(fruit) + 1)
end

local function nearest(me)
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

	local near_: {any} = players_near(mine.Position, 60, {me})
	return if #near_ > 0 then near_[1] else nil
end

local function offer_button(me, fruit: number, slot: number)
	local button = Instance.new("TextButton")

	local function _4()
		button.Text = `Offer {Fruit_name(fruit, held(Grower.record.basket, fruit))} for {asking(fruit)}`
	end

	rivet_follow(button, _4, rivet_shows[3], rivet_shows[6])

	local function _5()
		button.Visible = held(Grower.record.basket, fruit) > 0
	end

	rivet_follow(button, _5, rivet_shows[3], rivet_shows[6])
	button.Position = UDim2.new(0, 16, 1, -60 - slot * 44)
	button.Size = UDim2.new(0, 260, 0, 38)
	button.BackgroundColor3 = fruit_color(fruit)
	button.TextColor3 = LIGHT
	button.TextStrokeTransparency = 0.4
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _6 = Instance.new("UICorner")
			_6.CornerRadius = UDim.new(0, 8)
			_6.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:57", function()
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
	local function _7()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:81")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Orchard"
		screengui.ResetOnSpawn = false

		do
			do
				local _8 = Instance.new("TextLabel")

				local function _9()
					_8.Text = `{Grower.record.coins} coins    {title(Grower.record.pies)}    {Grower.record.pies} pies baked`
				end

				rivet_follow(_8, _9, rivet_shows[4], rivet_shows[5])
				_8.Position = UDim2.new(0, 16, 0, 16)
				_8.Size = UDim2.new(0, 460, 0, 32)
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
					_10.Text = basket_text()
				end

				rivet_follow(_10, _11, rivet_shows[3], rivet_shows[6])
				_10.Position = UDim2.new(0, 16, 0, 50)
				_10.Size = UDim2.new(0, 520, 0, 24)
				_10.BackgroundTransparency = 1
				_10.TextColor3 = LIGHT
				_10.TextStrokeTransparency = 0.6
				_10.TextScaled = true
				_10.TextXAlignment = Enum.TextXAlignment.Left
				_10.Parent = screengui
			end

			do
				local _12 = Instance.new("TextLabel")
				_12.Text = `Click a ripe tree to pick it and the stall to sell. A pie is 3 apples, 2 pears and a plum: {40} coins`
				_12.Position = UDim2.new(0, 16, 0, 76)
				_12.Size = UDim2.new(0, 620, 0, 20)
				_12.BackgroundTransparency = 1
				_12.TextColor3 = LIGHT
				_12.TextStrokeTransparency = 0.6
				_12.TextScaled = true
				_12.TextXAlignment = Enum.TextXAlignment.Left
				_12.Parent = screengui
			end

			offer_button(me, 2, 0).Parent = screengui
			offer_button(me, 1, 1).Parent = screengui
			offer_button(me, 0, 2).Parent = screengui
			local frame = Instance.new("Frame")

			local function _13()
				frame.Visible = offered ~= ""
			end

			rivet_follow(frame, _13, rivet_shows[2])
			frame.Position = UDim2.new(0.5, -220, 1, -150)
			frame.Size = UDim2.new(0, 440, 0, 96)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.15

			do
				do
					local _14 = Instance.new("UICorner")
					_14.CornerRadius = UDim.new(0, 10)
					_14.Parent = frame
				end

				do
					local _15 = Instance.new("TextLabel")

					local function _16()
						_15.Text = offered
					end

					rivet_follow(_15, _16, rivet_shows[2])
					_15.Position = UDim2.new(0, 12, 0, 8)
					_15.Size = UDim2.new(1, -24, 0, 36)
					_15.BackgroundTransparency = 1
					_15.TextColor3 = LIGHT
					_15.TextScaled = true
					_15.Parent = frame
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
						local _17 = Instance.new("UICorner")
						_17.CornerRadius = UDim.new(0, 8)
						_17.Parent = yes
					end
				end

				yes.Parent = frame

				yes.Activated:Connect(rivet_thread("`on` at screen.rivet:152", function()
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
						local _18 = Instance.new("UICorner")
						_18.CornerRadius = UDim.new(0, 8)
						_18.Parent = no
					end
				end

				no.Parent = frame

				no.Activated:Connect(rivet_thread("`on` at screen.rivet:168", function()
					remote_decline:FireServer()
				end, true))
			end

			frame.Parent = screengui
			local textlabel = Instance.new("TextLabel")

			local function _19()
				textlabel.Text = note
			end

			rivet_follow(textlabel, _19, rivet_shows[1])

			local function _20()
				textlabel.Visible = note ~= ""
			end

			rivet_follow(textlabel, _20, rivet_shows[1])
			textlabel.Position = UDim2.new(0.5, -260, 1, -200)
			textlabel.Size = UDim2.new(0, 520, 0, 36)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.2
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _21 = Instance.new("UICorner")
					_21.CornerRadius = UDim.new(0, 8)
					_21.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
		end

		screengui.Parent = gui

		rivet_tag_signal("Tree", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:188", function(tree_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 140, 0, 28)
			billboardgui.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui.MaxDistance = 80

			do
				do
					local _22 = Instance.new("TextLabel")

					local function _23()
						if rivet_Tree_ripe(tree_) then
							_22.Text = Fruit_name(rivet_Tree_fruit(tree_), 1) .. "s, ripe"
						else
							_22.Text = "growing"
						end
					end

					rivet_follow(_22, _23, rivet_shows[7], rivet_shows[8])

					local function _24()
						if rivet_Tree_ripe(tree_) then
							_22.TextColor3 = fruit_color(rivet_Tree_fruit(tree_))
						else
							_22.TextColor3 = GREY
						end
					end

					rivet_follow(_22, _24, rivet_shows[7], rivet_shows[8])
					_22.Size = UDim2.new(1, 0, 1, 0)
					_22.BackgroundTransparency = 1
					_22.TextStrokeTransparency = 0.3
					_22.TextScaled = true
					_22.Font = Enum.Font.BuilderSansBold
					_22.Parent = billboardgui
				end
			end

			billboardgui.Parent = tree_
		end, true))

		rivet_tag_signal("Stall", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:207", function(stall)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 300, 0, 32)
			billboardgui_.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui_.MaxDistance = 140

			do
				do
					local _25 = Instance.new("TextLabel")
					_25.Text = `Pies {40}   Apples {Fruit_price(0)}   Pears {Fruit_price(1)}   Plums {Fruit_price(2)}`
					_25.TextColor3 = GOLD
					_25.Size = UDim2.new(1, 0, 1, 0)
					_25.BackgroundTransparency = 1
					_25.TextStrokeTransparency = 0.3
					_25.TextScaled = true
					_25.Font = Enum.Font.BuilderSansBold
					_25.Parent = billboardgui_
				end
			end

			billboardgui_.Parent = stall
		end, true))

		input_Hands_aims.reach:Connect(rivet_thread("`on` at screen.rivet:226", function(aim: {any})
			local target = aim.part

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

	_7()
end

return {
	["rules"] = {
		held = held,
		basket_count = basket_count,
		pies_in = pies_in,
		title = title,
		Fruit = {
			Apple = 0,
			Pear = 1,
			Plum = 2,
			name = Fruit_name,
			price = Fruit_price,
			needs = Fruit_needs,
			all = Fruit_all,
		},
	},
	["look"] = {
		fruit_color = fruit_color,
	},
	["orchard"] = {},
	["picking"] = {},
}
