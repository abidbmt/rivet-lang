--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1575 108 1585 349 1591 0 1593 132 1603 1 1604 2 1605 3 1606 5 1607 6 1608 7 1609 8 1610 9 1612 12 1613 13 1614 12 1616 41 1617 42 1619 44 1620 45 1622 46 1623 47 1625 49 1626 50 1627 51 1633 44 1635 59 1636 65 1637 66 1638 65 1639 67 1640 65 1641 68 1642 65 1643 59 1646 74 1649 75 1650 74 1651 76 1652 74 1653 77 1654 74 1656 80 1657 81 1660 84 1661 81 1663 59 1664 88 1665 59 1667 92 1668 93 1669 92 1671 96 1672 97 1673 96 1675 104 1676 105 1677 104 1679 121 1680 122 1681 121 1683 232 1694 233 1705 490 1716 491 1727 612 1728 613 1729 612 1731 622 1732 623 1733 624 1734 625 1737 626 1740 629 1743 626 1745 634 1746 635 1747 636 1750 635 1752 651 1754 653 1755 654 1756 653 1758 657 1759 658 1762 659 1763 658 1764 660 1765 658 1766 661 1767 658 1768 662 1769 658 1770 663 1771 658 1772 664 1773 658 1774 657 1776 668 1777 669 1778 668 1780 672 1781 673 1782 672 1784 677 1785 678 1789 679 1795 681 1798 682 1803 683 1804 684 1805 685 1806 686 1807 687 1808 688 1809 689 1810 681 1813 692 1816 693 1821 694 1822 695 1823 696 1824 697 1825 698 1826 699 1827 692 1830 702 1832 703 1837 704 1838 705 1840 706 1845 707 1846 708 1847 709 1849 710 1850 711 1857 702 1859 714 1860 715 1865 678 1866 715 1868 721 1869 722 1871 723 1876 724 1878 725 1883 726 1885 727 1894 728 1895 722 1896 721 1898 752 1912 804 1926 807 1940 737 1942 738 1943 739 1949 741 1952 743 1953 744 1954 745 1955 746 1956 747 1958 748 1959 749 1965 751 1967 752 1981 753 1982 754 1983 755 1984 756 1985 757 1986 758 1987 751 1990 761 1991 762 1992 763 1993 764 1995 765 1996 766 2002 768 2004 769 2010 770 2020 771 2021 772 2028 768 2031 761 2034 743 2036 778 2039 779 2044 780 2045 781 2046 782 2047 783 2048 784 2049 785 2050 786 2051 787 2052 778 2055 791 2056 792 2057 793 2058 794 2059 795 2060 796 2061 797 2062 798 2064 799 2065 800 2072 791 2073 803 2074 804 2094 805 2095 806 2096 807 2116 808 2117 809 2118 810 2120 811 2121 812 2128 803 2130 815 2135 816 2141 817 2146 818 2147 819 2148 820 2149 821 2150 822 2151 823 2152 815 2155 827 2157 828 2166 829 2167 830 2168 831 2169 832 2170 833 2171 834 2173 835 2174 836 2181 827 2183 839 2184 840 2188 843 2190 844 2195 845 2196 846 2197 847 2199 848 2200 849 2206 851 2208 852 2213 843 2214 857 2216 858 2221 859 2222 860 2223 861 2224 862 2226 863 2227 864 2233 865 2241 866 2248 868 2250 869 2263 857 2264 741 2266 874 2267 875 2275 0", {"look.rivet", 0, "rivet/note.rivet", 40, "hero.rivet", 54, "monsters.rivet", 139, "powers.rivet", 328, "rivet/round.rivet", 436, "round.rivet", 455, "rivet/time.rivet", 610, "screen.rivet", 642, "main.rivet", 877}, debug.info(1, "l") - 9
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

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0), place = place }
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

local rivet_ticks = { { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- heart
	rivet_set(), -- left
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- shop_open
	rivet_set(), -- Hero.best_wave
	rivet_set(), -- Hero.coins
	rivet_set(), -- Hero.levels
	rivet_set(), -- Hero.wins
	rivet_set(), -- Ready.nova_ready
	rivet_set(), -- Round.ends
	rivet_set(), -- Round.stage
	rivet_set(), -- Round.wave
	rivet_set(), -- Line.rank
	rivet_set(), -- the items of every [Line]
	rivet_set(), -- the entries of every [Power: int]
	rivet_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[18]) rivet_clock = nil if not ok then error(message, 0) end end)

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
local remote_synced_heart = rivet_remotes:WaitForChild("synced_heart")
local remote_synced_left = rivet_remotes:WaitForChild("synced_left")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_input_Spells_bolt = rivet_remotes:WaitForChild("input Spells.bolt")
local remote_input_Spells_nova = rivet_remotes:WaitForChild("input Spells.nova")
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

local input_Spells, input_Spells_actions = rivet_input("Spells", {
	{ "bolt", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, nil },
	{ "nova", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Nova", "presses", remote_input_Spells_nova },
})

local input_Spells_aims = rivet_aims(input_Spells, input_Spells_actions, {
	{ "bolt", nil, "presses", remote_input_Spells_bolt },
})

local input_Menu, input_Menu_actions = rivet_input("Menu", {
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
}, rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[17])

local Ready = rivet_mine("Ready", function()
	return {nova_ready = (rivet_clock or workspace:GetServerTimeNow())}
end, {
	{"nova_ready", "number", nil},
}, rivet_shows[11])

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

local function level(hero: {any}, power: number)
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

local round: {any} = {stage = 0, wave = 0, ends = (rivet_clock or workspace:GetServerTimeNow())}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[4])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[5])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _1 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _1 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _1
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _2 = math.floor(math.max(seconds, 0) + 1e-6)
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_2)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _3 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _3 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_3 / scale, places)
end

local shop_open: boolean = false

@native local function nova_charged()
	return (rivet_clock or workspace:GetServerTimeNow()) >= Ready.record.nova_ready
end

@native local function round_text()
	local _4 = round.stage

	if _4 == 0 then
		return "Waiting for players"
	elseif _4 == 1 then
		return "The round starts in " .. clock_to(round.ends, 0)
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
		local _5 = Instance.new("UICorner")
		_5.CornerRadius = UDim.new(0, 8)
		_5.Parent = frame
	end

	do
		local _6 = Instance.new("TextLabel")

		local function _7()
			_6.Text = `{rivet_show_Power(power)}  {level(Hero.record, power)}`
		end

		rivet_follow(_6, _7, rivet_shows[9], rivet_shows[17])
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

		rivet_follow(_8, _9, rivet_shows[9], rivet_shows[17])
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

	rivet_follow(raise, _10, rivet_shows[9], rivet_shows[17])
	raise.Position = UDim2.new(1, -104, 0.5, -20)
	raise.Size = UDim2.new(0, 92, 0, 40)

	local function _11()
		raise.BackgroundColor3 = pay_color(next_price(power))
	end

	rivet_follow(raise, _11, rivet_shows[8], rivet_shows[9], rivet_shows[17])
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

	raise.Activated:Connect(rivet_thread("`on` at screen.rivet:72", function()
		local _13 = buffer.create(1)
		buffer.writeu8(_13, 0, power)
		remote_buy:FireServer(_13)
	end, true))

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

table.insert(rivet_tick_runs, @native function()
	local _18 = rivet_ticks[1]
	local _19, _20 = _18[1], _18[2]

	for _21 = #_19, 1, -1 do
		local _22 = round_text()

		if _22 ~= _20[_21] then
			_20[_21] = _22
			_19[_21].Text = _22
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _23 = rivet_ticks[2]
	local _24, _25 = _23[1], _23[2]

	for _26 = #_24, 1, -1 do
		local _27 = if nova_charged() then "Q: nova" else "Q: nova, charging"

		if _27 ~= _25[_26] then
			_25[_26] = _27
			_24[_26].Text = _27
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _28 = rivet_ticks[3]
	local _29, _30 = _28[1], _28[2]

	for _31 = #_29, 1, -1 do
		local _32 = if nova_charged() then EMBER else GREY

		if _32 ~= _30[_31] then
			_30[_31] = _32
			_29[_31].BackgroundColor3 = _32
		end
	end
end)

do
	local function _33()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:97")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Keep"
		screengui.ResetOnSpawn = false
		local frame_ = Instance.new("Frame")
		frame_.Position = UDim2.new(0.5, -220, 0, 12)
		frame_.Size = UDim2.new(0, 440, 0, 76)
		frame_.BackgroundColor3 = PANEL
		frame_.BackgroundTransparency = 0.1

		do
			do
				local _34 = Instance.new("UICorner")
				_34.CornerRadius = UDim.new(0, 10)
				_34.Parent = frame_
			end

			do
				local _35 = Instance.new("TextLabel")
				local _36 = rivet_tick(rivet_ticks[1], _35, nil)

				local function _37()
					local _38
					_38 = round_text()
					local _39 = _36[1]

					if _39 ~= nil and _38 ~= rivet_ticks[1][2][_39] then
						rivet_ticks[1][2][_39] = _38
						_35.Text = _38
					end
				end

				rivet_follow(_35, _37, rivet_shows[3], rivet_shows[4], rivet_shows[12], rivet_shows[13], rivet_shows[14])
				_35.Position = UDim2.new(0, 12, 0, 6)
				_35.Size = UDim2.new(1, -24, 0, 34)
				_35.BackgroundTransparency = 1
				_35.TextColor3 = LIGHT
				_35.TextScaled = true
				_35.Font = Enum.Font.BuilderSansBold
				_35.Parent = frame_
			end

			local frame__ = Instance.new("Frame")
			frame__.Position = UDim2.new(0, 12, 1, -26)
			frame__.Size = UDim2.new(1, -24, 0, 14)
			frame__.BackgroundColor3 = GREY

			do
				do
					local _40 = Instance.new("UICorner")
					_40.CornerRadius = UDim.new(0, 7)
					_40.Parent = frame__
				end

				local frame___ = Instance.new("Frame")

				local function _41()
					frame___.Size = UDim2.new(heart / 400, 0, 1, 0)
				end

				rivet_follow(frame___, _41, rivet_shows[2])

				local function _42()
					if heart * 4 > 400 then
						frame___.BackgroundColor3 = FROST
					else
						frame___.BackgroundColor3 = RED
					end
				end

				rivet_follow(frame___, _42, rivet_shows[2])

				do
					do
						local _43 = Instance.new("UICorner")
						_43.CornerRadius = UDim.new(0, 7)
						_43.Parent = frame___
					end
				end

				frame___.Parent = frame__
			end

			frame__.Parent = frame_
		end

		frame_.Parent = screengui

		do
			local _44 = Instance.new("TextLabel")

			local function _45()
				_44.Text = `{short(Hero.record.coins)} coins    best wave {Hero.record.best_wave}`
			end

			rivet_follow(_44, _45, rivet_shows[7], rivet_shows[8])
			_44.Position = UDim2.new(0, 16, 0, 16)
			_44.Size = UDim2.new(0, 300, 0, 32)
			_44.BackgroundTransparency = 1
			_44.TextColor3 = GOLD
			_44.TextStrokeTransparency = 0.4
			_44.TextScaled = true
			_44.TextXAlignment = Enum.TextXAlignment.Left
			_44.Font = Enum.Font.BuilderSansBold
			_44.Parent = screengui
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
				local _46 = Instance.new("UICorner")
				_46.CornerRadius = UDim.new(0, 10)
				_46.Parent = textlabel
			end
		end

		textlabel.Parent = screengui
		local textlabel_ = Instance.new("TextLabel")
		local _47 = rivet_tick(rivet_ticks[2], textlabel_, nil)

		local function _48()
			local _49

			if nova_charged() then
				_49 = "Q: nova"
			else
				_49 = "Q: nova, charging"
			end

			local _50 = _47[1]

			if _50 ~= nil and _49 ~= rivet_ticks[2][2][_50] then
				rivet_ticks[2][2][_50] = _49
				textlabel_.Text = _49
			end
		end

		rivet_follow(textlabel_, _48, rivet_shows[11])
		textlabel_.Position = UDim2.new(0.5, 10, 1, -84)
		textlabel_.Size = UDim2.new(0, 220, 0, 56)
		local _51 = rivet_tick(rivet_ticks[3], textlabel_, nil)

		local function _52()
			local _53

			if nova_charged() then
				_53 = EMBER
			else
				_53 = GREY
			end

			local _54 = _51[1]

			if _54 ~= nil and _53 ~= rivet_ticks[3][2][_54] then
				rivet_ticks[3][2][_54] = _53
				textlabel_.BackgroundColor3 = _53
			end
		end

		rivet_follow(textlabel_, _52, rivet_shows[11])
		textlabel_.TextColor3 = PANEL
		textlabel_.TextScaled = true
		textlabel_.Font = Enum.Font.BuilderSansBold

		do
			do
				local _55 = Instance.new("UICorner")
				_55.CornerRadius = UDim.new(0, 10)
				_55.Parent = textlabel_
			end
		end

		textlabel_.Parent = screengui

		do
			local _56 = Instance.new("TextLabel")
			_56.AutoLocalize = false
			_56.RichText = true

			local function _57()
				_56.Text = note
			end

			rivet_follow(_56, _57, rivet_shows[1])

			local function _58()
				_56.Visible = note ~= ""
			end

			rivet_follow(_56, _58, rivet_shows[1])
			_56.Position = UDim2.new(0.5, -260, 1, -132)
			_56.Size = UDim2.new(0, 520, 0, 36)
			_56.BackgroundColor3 = PANEL
			_56.BackgroundTransparency = 0.2
			_56.TextColor3 = LIGHT
			_56.TextScaled = true
			_56.Parent = screengui
		end

		local shop_button = Instance.new("TextButton")

		local function _59()
			if shop_open then
				shop_button.Text = "Close (B)"
			else
				shop_button.Text = "Shop (B)"
			end
		end

		rivet_follow(shop_button, _59, rivet_shows[6])
		shop_button.Position = UDim2.new(1, -152, 0, 16)
		shop_button.Size = UDim2.new(0, 136, 0, 40)
		shop_button.BackgroundColor3 = GOLD
		shop_button.TextColor3 = PANEL
		shop_button.TextScaled = true
		shop_button.Font = Enum.Font.BuilderSansBold

		do
			do
				local _60 = Instance.new("UICorner")
				_60.CornerRadius = UDim.new(0, 8)
				_60.Parent = shop_button
			end
		end

		shop_button.Parent = screengui

		shop_button.Activated:Connect(rivet_thread("`on` at screen.rivet:197", function()
			shop_open = not shop_open
			rivet_show(rivet_shows[6])
		end, true))

		local frame____ = Instance.new("Frame")

		local function _61()
			frame____.Visible = shop_open
		end

		rivet_follow(frame____, _61, rivet_shows[6])
		frame____.Position = UDim2.new(1, -336, 0, 68)
		frame____.Size = UDim2.new(0, 320, 0, 220)
		frame____.BackgroundTransparency = 1

		do
			do
				local _62 = Instance.new("UIListLayout")
				_62.Padding = UDim.new(0, 8)
				_62.Parent = frame____
			end

			do
				for _, power: number in Power_all() do
					shop_row(power).Parent = frame____
				end
			end
		end

		frame____.Parent = screengui
		local frame_____ = Instance.new("Frame")

		local function _63()
			frame_____.Visible = #board > 0
		end

		rivet_follow(frame_____, _63, rivet_shows[5], rivet_shows[16])
		frame_____.Position = UDim2.new(0.5, -200, 0.5, -150)
		frame_____.Size = UDim2.new(0, 400, 0, 300)
		frame_____.BackgroundColor3 = PANEL
		frame_____.BackgroundTransparency = 0.1

		do
			do
				local _64 = Instance.new("UICorner")
				_64.CornerRadius = UDim.new(0, 10)
				_64.Parent = frame_____
			end

			do
				local _65 = Instance.new("UIPadding")
				_65.PaddingTop = UDim.new(0, 12)
				_65.PaddingLeft = UDim.new(0, 12)
				_65.PaddingRight = UDim.new(0, 12)
				_65.Parent = frame_____
			end

			do
				local _66 = Instance.new("UIListLayout")
				_66.Padding = UDim.new(0, 6)
				_66.SortOrder = Enum.SortOrder.LayoutOrder
				_66.Parent = frame_____
			end

			@native local function _67()
				local function _68(line: {any}, _69)
					local _70 = board_row(line)
					_70.Parent = frame_____
					rivet_made(_69, _70)
				end

				for _, line: {any} in board do
					rivet_row(line, _68)
				end
			end

			rivet_rows(frame_____, _67, true, "flat", rivet_shows[5])
		end

		frame_____.Parent = screengui
		screengui.Parent = gui

		input_Menu_actions.shop.Pressed:Connect(rivet_thread("`on` at screen.rivet:232", function()
			shop_open = not shop_open
			rivet_show(rivet_shows[6])
		end, true))
	end

	_33()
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
