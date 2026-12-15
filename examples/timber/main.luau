--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1468 707 1472 0 1474 17 1475 18 1476 19 1477 20 1479 23 1480 24 1482 26 1483 27 1486 30 1488 32 1489 33 1493 38 1494 39 1495 40 1498 43 1499 44 1501 46 1502 47 1503 48 1504 49 1509 55 1510 56 1513 57 1514 58 1517 61 1535 63 1536 64 1540 65 1541 66 1546 73 1547 74 1548 75 1551 78 1552 79 1554 81 1555 82 1556 83 1558 85 1562 89 1563 90 1566 93 1567 94 1568 95 1570 97 1575 103 1576 104 1577 105 1580 108 1581 109 1582 110 1584 112 1585 113 1589 117 1590 118 1591 119 1594 122 1596 123 1614 125 1615 126 1616 127 1620 131 1622 133 1623 137 1624 138 1625 139 1627 141 1628 142 1631 145 1632 146 1636 133 1637 152 1638 153 1639 152 1641 181 1642 182 1643 183 1645 186 1646 187 1652 188 1653 189 1654 190 1655 191 1656 192 1657 193 1663 195 1664 196 1668 197 1669 198 1673 202 1676 210 1677 211 1683 212 1689 213 1690 214 1692 216 1693 217 1696 220 1697 221 1698 222 1699 223 1700 224 1701 225 1703 227 1704 228 1705 229 1709 233 1710 234 1711 235 1712 236 1717 241 1718 242 1719 243 1723 247 1724 248 1727 251 1728 248 1730 256 1731 257 1732 258 1738 260 1739 261 1742 264 1743 265 1745 267 1746 268 1752 270 1753 271 1758 277 1759 278 1765 279 1771 281 1772 282 1775 285 1776 286 1777 287 1779 289 1780 290 1784 309 1785 310 1786 311 1788 313 1789 314 1792 317 1793 318 1796 319 1800 323 1801 324 1802 325 1805 328 1810 332 1811 333 1812 334 1815 337 1816 338 1818 340 1819 341 1825 345 1827 366 1828 370 1835 366 1837 441 1838 442 1839 441 1841 446 1842 447 1843 446 1845 451 1846 452 1847 451 1849 456 1850 457 1851 456 1853 473 1854 474 1855 475 1856 476 1857 477 1858 478 1859 479 1860 480 1861 481 1862 482 1863 498 1865 501 1866 502 1867 504 1868 505 1869 506 1870 507 1871 508 1872 509 1873 510 1874 511 1876 513 1877 514 1879 515 1880 516 1881 517 1882 518 1883 519 1884 520 1885 521 1886 522 1887 514 1891 504 1892 526 1893 504 1895 530 1896 531 1897 532 1899 534 1900 535 1901 536 1903 538 1904 539 1905 540 1909 544 1910 540 1912 548 1913 549 1914 550 1916 552 1917 553 1919 555 1920 556 1921 557 1925 561 1926 557 1928 566 1929 567 1930 568 1931 570 1934 571 1937 574 1938 575 1939 576 1945 577 1946 578 1947 579 1953 581 1954 582 1955 583 1956 584 1957 585 1958 586 1961 589 1962 590 1966 595 1967 596 1973 597 1974 599 1978 600 1980 601 1981 602 1982 603 1983 604 1984 605 1985 606 1986 600 1989 609 1991 610 1992 611 1993 612 1994 613 1995 614 1996 615 1997 616 1998 609 2001 619 2002 620 2003 621 2004 622 2005 623 2006 624 2007 625 2009 626 2010 627 2012 628 2013 629 2014 630 2015 631 2016 632 2017 633 2018 634 2019 635 2020 627 2024 619 2027 599 2028 640 2029 599 2031 644 2032 645 2033 646 2036 649 2037 650 2040 653 2041 654 2042 655 2043 656 2044 657 2048 689 2050 690 2052 713 2054 715 2055 716 2066 715 2068 719 2069 720 2075 723 2076 724 2097 727 2098 728 2104 729 2110 730 2116 732 2117 733 2120 736 2121 737 2122 738 2124 740 2125 741 2131 742 2135 748 2136 749 2137 750 2138 751 2139 752 2140 753 2141 754 2142 755 2147 756 2148 757 2149 758 2150 759 2151 760 2152 761 2154 763 2155 764 2158 767 2159 768 2160 769 2161 770 2162 772 2169 773 2172 776 2173 777 2174 778 2175 779 2180 785 2181 786 2183 787 2185 789 2186 790 2187 791 2193 792 2195 793 2196 794 2199 797 2205 798 2206 799 2208 800 2210 801 2211 802 2212 803 2215 806 2216 807 2222 808 2228 809 2234 811 2237 812 2239 814 2245 815 2249 820 2250 821 2252 823 2253 824 2270 825 2274 829 2281 825 2283 834 2284 835 2286 837 2287 838 2288 839 2289 840 2291 841 2295 844 2296 845 2298 846 2300 847 2302 849 2303 850 2317 853 2319 854 2324 859 2325 860 2351 859 2353 863 2354 864 2355 865 2356 866 2357 867 2358 868 2359 869 2360 870 2361 873 2362 864 2364 996 2365 997 2366 996 2368 1006 2369 1007 2370 1008 2371 1009 2374 1010 2377 1013 2380 1010 2382 1018 2383 1019 2384 1020 2387 1019 2389 1024 2390 1025 2391 1024 2393 1187 2394 1188 2396 0", {"rivet/players.rivet", 0, "rivet/lives.rivet", 155, "assets.rivet", 372, "rules.rivet", 427, "look.rivet", 472, "forest.rivet", 482, "round.rivet", 659, "rivet/time.rivet", 994, "screen.rivet", 1026, "main.rivet", 1183}, debug.info(1, "l") - 11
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
		local first = table.create(3, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(3, false)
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 3))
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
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

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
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

local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false

local function rivet_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end

	return out
end

local function rivet_sync_send()
	rivet_sync_going = false

	for s in rivet_sync_due do
		local v = s.get()

		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(rivet_sync_due)
end

local function rivet_synced(i: number)
	local s = rivet_syncs[i]

	if s == nil then
		return
	end

	rivet_sync_due[s] = true

	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end

local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()) }
	local first = rivet_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
end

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

local function rivet_Tree_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Tree_hits(i: Instance): any
	local v = i:GetAttribute("hits")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Log_size(i: Instance): any
	local v = i:GetAttribute("size")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local Stage_Chopping = table.freeze({"Chopping"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_input_Net_chop = Instance.new("RemoteEvent")
remote_input_Net_chop.Name = "input Net.chop"
remote_input_Net_chop.Parent = rivet_remotes
local remote_input_Net_lift = Instance.new("RemoteEvent")
remote_input_Net_lift.Name = "input Net.lift"
remote_input_Net_lift.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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

	function rivet_pack.synced_round(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, if c1 == "Chopping" then 0 else 1)
		at += 1

		if c1 == "Resting" then
			if at + 1 > room then
				grow(at + 1)
			end

			if a1.stage[2] == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a1.stage[2])
			end
		end

		if at + 8 > room then
			grow(at + 8)
		end

		buffer.writef64(out, at, a1.ends)
		at += 8
		return taken(at)
	end

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.score)
			at = int(at, v3.logs)
		end

		return taken(at)
	end
end

local function rivet_heard(actions: { any })
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = rivet_ring
		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh()
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" then
				if v then
					noted(player, pressed)
					s.Pressed.fire(player)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Net = rivet_heard({
	{ "chop", "Bool", "presses", remote_input_Net_chop, nil, 1 },
	{ "lift", "Bool", "presses", remote_input_Net_lift, nil, 2 },
})

rivet_said[1] = {"Net.chop.Pressed", false}
rivet_said[2] = {"Net.lift.Pressed", false}

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local RIVET_MOVES = {
	idle = { "idle", "Animation1" },
	walk = { "walk", "WalkAnim" },
	run = { "run", "RunAnim" },
	jump = { "jump", "JumpAnim" },
	fall = { "fall", "FallAnim" },
	climb = { "climb", "ClimbAnim" },
	swim = { "swim", "Swim" },
	swim_idle = { "swimidle", "SwimIdle" },
	sit = { "sit", "SitAnim" },
}

local rivet_moving = setmetatable({}, { __mode = "k" })

local function rivet_moves_apply(rig: Instance, m: any)
	local animate = rig:FindFirstChild("Animate")

	if animate == nil then
		return
	end

	if m.own == nil then
		m.own, m.shown = {}, {}

		for move, at in RIVET_MOVES do
			local value = animate:FindFirstChild(at[1])

			if value ~= nil then
				local kept = {}

				for _, a in value:GetChildren() do
					if a:IsA("Animation") then
						table.insert(kept, a:Clone())
					end
				end

				m.own[move] = kept
			end
		end
	end

	for move, at in RIVET_MOVES do
		local value = animate:FindFirstChild(at[1])

		if value == nil then
			continue
		end

		local want = nil

		for i = #m.sets, 1, -1 do
			want = m.sets[i].set[move]

			if want ~= nil then
				break
			end
		end

		if m.shown[move] == want then
			continue
		end

		m.shown[move] = want

		for _, a in value:GetChildren() do
			if a:IsA("Animation") then
				a:Destroy()
			end
		end

		if want ~= nil then
			local a = rivet_template(want):Clone()
			a.Name = at[2]
			a.Parent = value
		else
			for _, a in m.own[move] or {} do
				a:Clone().Parent = value
			end
		end
	end
end

local function rivet_animate(set: any, rig: Instance): any
	if rig:IsA("Humanoid") then
		rig = rig.Parent :: Instance
	end

	local m = rivet_moving[rig]

	if m == nil then
		m = { sets = {} }
		rivet_moving[rig] = m

		rig.ChildAdded:Connect(function(c)
			if c.Name == "Animate" then
				m.own = nil
				rivet_moves_apply(rig, m)
			end
		end)
	end

	for i, e in m.sets do
		if e.set == set then
			table.remove(m.sets, i)
			break
		end
	end

	local entry = { set = set }

	function entry.Disconnect()
		local i = table.find(m.sets, entry)

		if i ~= nil then
			table.remove(m.sets, i)
			rivet_moves_apply(rig, m)
		end
	end

	table.insert(m.sets, entry)
	rivet_moves_apply(rig, m)
	return entry
end

local function rivet_animates(set: any, rig: Instance): boolean
	if rig:IsA("Humanoid") then
		rig = rig.Parent :: Instance
	end

	local m = rivet_moving[rig]

	if m == nil then
		return false
	end

	for _, e in m.sets do
		if e.set == set then
			return true
		end
	end

	return false
end

local asset_Axe = {
	chop = { name = "chop", class = "Animation", id = "rbxassetid://522635514", props = { Priority = Enum.AnimationPriority.Action } },
	swish = { name = "swish", class = "Sound", id = "rbxassetid://9120972444", props = { Volume = 0.6, RollOffMaxDistance = 60 } },
}

local asset_Load = {
	hold = { name = "hold", class = "Animation", id = "rbxassetid://507768375", props = { Priority = Enum.AnimationPriority.Action, Looped = true } },
	drop = { name = "drop", class = "Sound", id = "rbxassetid://9120871244", props = { Volume = 0.8, RollOffMaxDistance = 80 } },
}

local asset_Heavy = {
	walk = { name = "walk", class = "Animation", id = "rbxassetid://616168032", props = {} },
	run = { name = "run", class = "Animation", id = "rbxassetid://616163682", props = {} },
	idle = { name = "idle", class = "Animation", id = "rbxassetid://616158929", props = {} },
}

local asset_Wood = {
	thunk = { name = "thunk", class = "Sound", id = "rbxassetid://9120811299", props = { Volume = 0.9, RollOffMaxDistance = 90 } },
	creak = { name = "creak", class = "Sound", id = "rbxassetid://9125407239", props = { Volume = 0.8, RollOffMaxDistance = 120 } },
	crash = { name = "crash", class = "Sound", id = "rbxassetid://9120262423", props = { Volume = 1, RollOffMaxDistance = 160 } },
}

local asset_Mill = {
	saw = { name = "saw", class = "Sound", id = "rbxassetid://9114769979", props = { Volume = 0.7, RollOffMaxDistance = 100 } },
}

local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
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

local Cutter = rivet_per_player(function()
	return {swung = -100, log = nil, carrying = nil}
end, { "swung", "log", "carrying" })

rivet_per_player_start()
local greet, give_life
local players_in: {any} = {}
local players_loading: {any} = {}
local players_heard: boolean = false
local greeters: {any} = {}

@native local function player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		greet(g, player)
	end
end

@native local function player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			player_comes(player)
		end
	end, true)), watch)
end

@native local function player_leaves(player)
	local watch = players_loading[player]

	if watch ~= nil then
		players_loading[player] = nil
		rivet_life_end(watch)
	end

	do
		local _1 = players_in
		local _2 = 0

		for _3 = 1, #_1 do
			local p = _1[_3]

			if p ~= player then
				_2 += 1
				_1[_2] = p
			end
		end

		for _3 = #_1, _2 + 1, -1 do
			_1[_3] = nil
		end
	end

	for _, g: {any} in table.clone(greeters) do
		local g_stays: {any} = g.stays
		local stay = g_stays[player]

		if stay ~= nil then
			g_stays[player] = nil
			rivet_life_end(stay)
		end
	end
end

@native local function hear_players()
	if players_heard then
		return
	end

	players_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_tie(Players.PlayerAdded:Connect(rivet_thread("`on` at rivet/players.rivet:81", function(player)
		if player.Presence == Enum.PlayerPresence.Connected then
			player_comes(player)
		else
			player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			player_loads(player)
		end
	end
end

@native function greet(g: {any}, player)
	if not g.live or g.stays[player] ~= nil then
		return
	end

	local stay = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = g.heard
	g.stays[player] = stay

	task.spawn(rivet_thread("`spawn` at rivet/players.rivet:112", function()
		rivet_run(run, player, stay)
	end))
end

@native local function drop_greeter(g: {any})
	if not g.live then
		return
	end

	g.live = false

	do
		local _4 = greeters
		local _5 = 0

		for _6 = 1, #_4 do
			local x = _4[_6]

			if x ~= g then
				_5 += 1
				_4[_5] = x
			end
		end

		for _6 = #_4, _5 + 1, -1 do
			_4[_6] = nil
		end
	end

	for player, stay in table.clone(g.stays) do
		g.stays[player] = nil
		rivet_life_end(stay)
	end
end

hear_players()

@native local function Players_entered(self, heard, life)
	hear_players()
	local g: {any} = {heard = heard, stays = {}, live = true}
	table.insert(greeters, g)

	for _, player in table.clone(players_in) do
		greet(g, player)
	end

	life:Connect(rivet_thread("`on` at rivet/players.rivet:145", function()
		drop_greeter(g)
	end, true))
end

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

local spawners: {any} = {}
local livings: {any} = {}
local lives_heard: boolean = false

@native local function life_stops(player, l: {any})
	local it = l.watch

	if it ~= nil then
		rivet_life_end(it)
	end

	l.watch = nil
	local life = l.life
	l.life = nil
	l.body = nil
	l.character = nil
	local ended = life

	if ended == nil then
		return
	end

	for _, s: {any} in table.clone(spawners) do
		local s_lives: {any} = s.lives
		local own = s_lives[player]

		if own ~= nil then
			s_lives[player] = nil
			rivet_life_end(own)
		end
	end

	rivet_life_end(ended)
end

@native local function life_begins(player, l: {any}, body)
	local character = rivet_as_kids(body, rivet_kids_Character, false)

	if character == nil then
		return false
	end

	local it_ = l.watch

	if it_ ~= nil then
		rivet_life_end(it_)
	end

	l.watch = nil
	local humanoid = rivet_child_sure(character, "Humanoid")

	if humanoid.Health <= 0 then
		return true
	end

	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	l.body = body
	l.character = character
	l.life = life
	l.watch = watch

	rivet_tie(humanoid:GetPropertyChangedSignal("Health"):Connect(rivet_thread("`on` at rivet/lives.rivet:72", function()
		if humanoid.Health <= 0 and l.life == life then
			life_stops(player, l)
		end
	end, true)), watch)

	if RunService:IsRunning() then
		rivet_tie(humanoid.Died:Connect(rivet_thread("`on` at rivet/lives.rivet:79", function()
			if l.life == life then
				life_stops(player, l)
			end
		end, true)), watch)
	end

	rivet_tie(body.Destroying:Connect(rivet_thread("`on` at rivet/lives.rivet:86", function()
		if l.life == life then
			life_stops(player, l)
		end
	end, true)), watch)

	for _, s: {any} in table.clone(spawners) do
		give_life(s, player)
	end

	return true
end

local function life_starts(player, l: {any}, body)
	life_stops(player, l)
	local b = body

	if b == nil then
		return
	end

	if life_begins(player, l, b) then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	l.watch = watch

	rivet_tie(b.ChildAdded:Connect(rivet_thread("`on` at rivet/lives.rivet:112", function()
		local now = player.Character

		if now ~= nil and not now:IsA("Model") then
			now = nil
		end

		if l.life == nil and now == b then
			life_begins(player, l, b)
		end
	end, true)), watch)
end

@native function give_life(s: {any}, player)
	local l: {any} = livings[player]

	if l == nil then
		return
	end

	local character = l.character

	if character == nil then
		return
	end

	if not s.live or l.life == nil or s.lives[player] ~= nil then
		return
	end

	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = s.heard
	s.lives[player] = life

	task.spawn(rivet_thread("`spawn` at rivet/lives.rivet:134", function()
		rivet_run(run, player, character, life)
	end))
end

local function lives_come(player, stay)
	local l: {any} = {body = nil, character = nil, life = nil, watch = nil}
	livings[player] = l

	rivet_tie(player.CharacterAdded:Connect(rivet_thread("`on` at rivet/lives.rivet:158", function(body)
		life_starts(player, l, body)
	end, true)), stay)

	rivet_tie(player.CharacterRemoving:Connect(rivet_thread("`on` at rivet/lives.rivet:162", function(body)
		local l_body = l.body

		if l_body == nil or l_body == body then
			life_stops(player, l)
		end
	end, true)), stay)

	stay:Connect(rivet_thread("`on` at rivet/lives.rivet:168", function()
		life_stops(player, l)
		livings[player] = nil
	end, true))

	local _7 = player.Character
	if _7 ~= nil and not _7:IsA("Model") then _7 = nil end
	life_starts(player, l, _7)
end

local function hear_lives()
	if lives_heard then
		return
	end

	lives_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	local _8 = rivet_thread("`entered` at rivet/lives.rivet:185", function(player, stay)
		lives_come(player, stay)
	end, true)

	Players_entered(Players, _8, always)
end

hear_lives()

local function Player_life(self)
	local it__: {any}? = livings[self]

	if it__ ~= nil then
		return it__.life
	else
		return nil
	end
end

local function height_of(size: number)
	return 6 + size * 5
end

local function hits_for(size: number)
	return size + 2
end

local function points(size: number)
	return size * size
end

local function ready(last: number, now: number)
	return now - last >= 0.7
end

local MOSS: Color3 = Color3.fromRGB(70, 104, 56)
local BARK: Color3 = Color3.fromRGB(104, 72, 48)
local CUT: Color3 = Color3.fromRGB(196, 160, 112)
local LEAF: Color3 = Color3.fromRGB(46, 112, 58)
local PLANK: Color3 = Color3.fromRGB(150, 110, 70)
local IRON: Color3 = Color3.fromRGB(90, 94, 102)
local PANEL: Color3 = Color3.fromRGB(28, 24, 20)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 228)
local DIM: Color3 = Color3.fromRGB(176, 166, 150)
local GOLD: Color3 = Color3.fromRGB(255, 204, 92)
local MILL_AT: vector = Vector3.new(0, 0, 0)

@native local function plant(at: vector, size: number, forest)
	local high: number = height_of(size)
	local trunk = Instance.new("Part")
	trunk.Name = "Tree"
	trunk.Shape = Enum.PartType.Cylinder
	trunk.Size = Vector3.new(high, 1 + size * 0.6, 1 + size * 0.6)
	trunk.CFrame = CFrame.new(at + Vector3.new(0, high / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	trunk.Color = BARK
	trunk.Material = Enum.Material.Wood
	trunk.Anchored = true

	do
		do
			local _9 = Instance.new("Part")
			_9.Name = "Crown"
			_9.Shape = Enum.PartType.Ball
			_9.Size = Vector3.new(high * 0.7, high * 0.7, high * 0.7)
			_9.Position = at + Vector3.new(0, high, 0)
			_9.Color = LEAF
			_9.Material = Enum.Material.Grass
			_9.Anchored = true
			_9.CanCollide = false
			_9.Parent = trunk
		end
	end

	trunk.Parent = forest
	return rivet_tag(trunk, "Tree", "size", size)
end

@native local function nearest_tree(at: vector, reach: number)
	local best_ = nil
	local studs: number = reach

	for _, tree in rivet_tagged("Tree", "Part") do
		local gap: vector = tree.Position - at
		local away: number = vector.magnitude(Vector3.new(gap.X, 0, gap.Z)) - tree.Size.Y / 2

		if away <= studs then
			best_ = tree
			studs = away
		end
	end

	return best_
end

@native local function nearest_log(at: vector, reach: number)
	local best_ = nil
	local studs: number = reach

	for _, log in rivet_tagged("Log", "Part") do
		local away: number = vector.magnitude(log.Position - at)

		if log.Anchored and away <= studs then
			best_ = log
			studs = away
		end
	end

	return best_
end

local function strike(tree)
	tree:SetAttribute("hits", rivet_Tree_hits(tree) + 1)
	rivet_sound_play(rivet_asset(asset_Wood.thunk, tree))
	local tree_size: number = rivet_Tree_size(tree)

	if rivet_Tree_hits(tree) < hits_for(tree_size) then
		return
	end

	local size: number = tree_size
	local at: vector = tree.Position - Vector3.new(0, tree.Size.X / 2, 0)
	local forest = tree.Parent

	if forest == nil then
		return
	end

	tree:RemoveTag("Tree")
	rivet_sound_play(rivet_asset(asset_Wood.creak, tree))
	local it___ = tree:FindFirstChild("Crown")

	if it___ ~= nil then
		it___:Destroy()
	end

	rivet_until(task.delay(0.8, rivet_thread("`after` at forest.rivet:99", function()
		tree.CFrame = CFrame.new(at + Vector3.new(tree.Size.X / 2 + 1, tree.Size.Y / 2, 0))
		tree.Color = CUT
		tree.Name = "Log"
		rivet_sound_play(rivet_asset(asset_Wood.crash, tree))
		rivet_tag(tree, "Log", "size", size)
	end, true)), tree)

	rivet_until(task.delay(20, rivet_thread("`after` at forest.rivet:107", function()
		plant(at, size, forest)
	end, true)), forest)
end

local function build_forest()
	local it____ = workspace:FindFirstChild("Baseplate")

	if it____ ~= nil then
		it____:Destroy()
	end

	Lighting.ClockTime = 9.5
	local forest = Instance.new("Folder")
	forest.Name = "Forest"

	do
		do
			local _10 = Instance.new("Part")
			_10.Name = "Moss"
			_10.Size = Vector3.new(200, 2, 200)
			_10.CFrame = CFrame.new(0, -1, 0)
			_10.Color = MOSS
			_10.Material = Enum.Material.Grass
			_10.Anchored = true
			_10.Parent = forest
		end

		do
			local _11 = Instance.new("SpawnLocation")
			_11.Name = "Start"
			_11.Size = Vector3.new(8, 1, 8)
			_11.CFrame = CFrame.new(0, 0.5, 18)
			_11.Color = PLANK
			_11.Material = Enum.Material.WoodPlanks
			_11.Anchored = true
			_11.Neutral = true
			_11.Parent = forest
		end

		local part_ = Instance.new("Part")
		part_.Name = "Mill"
		part_.Size = Vector3.new(14, 1, 10)
		part_.Position = MILL_AT + Vector3.new(0, 0.5, 0)
		part_.Color = PLANK
		part_.Material = Enum.Material.WoodPlanks
		part_.Anchored = true

		do
			do
				local _12 = Instance.new("Part")
				_12.Name = "Blade"
				_12.Shape = Enum.PartType.Cylinder
				_12.Size = Vector3.new(0.4, 6, 6)
				_12.Position = MILL_AT + Vector3.new(0, 3, 0)
				_12.Color = IRON
				_12.Material = Enum.Material.Metal
				_12.Anchored = true
				_12.CanCollide = false
				_12.Parent = part_
			end
		end

		part_.Parent = forest
	end

	forest.Parent = workspace
	return forest
end

@native local function grow(forest)
	for _, log in rivet_tagged("Log", "Part") do
		log:Destroy()
	end

	for _, tree in rivet_tagged("Tree", "Part") do
		tree:Destroy()
	end

	for i = 0, 17 do
		local turn: number = math.rad(i * 20 + 7)
		local size: number = 1 + i % 3
		local far: number = 28 + size * 14
		plant(Vector3.new(math.cos(turn) * far, 0, math.sin(turn) * far), size, forest)
	end
end

local round: {any} = {stage = Stage_Chopping, ends = workspace:GetServerTimeNow()}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)
local mill = nil

local function row_of(player)
	local _13 = board
	local _14 = nil

	for _, row: {any} in _13 do
		if row.name == player.Name then
			_14 = row
			break
		end
	end

	return _14
end

local _15 = rivet_thread("`entered` at round.rivet:60", function(player)
	table.insert(board, {name = player.Name, score = 0, logs = 0})
	rivet_synced(2)
end, true)

Players_entered(Players, _15, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:64", @native function(player)
	do
		local _16 = board
		local _17 = 0

		for _18 = 1, #_16 do
			local row = _16[_18]

			if row.name ~= player.Name then
				_17 += 1
				_16[_17] = row
			end
		end

		for _18 = #_16, _17 + 1, -1 do
			_16[_18] = nil
		end
	end

	rivet_synced(2)
end, true))

input_Net.chop.Pressed:Connect(rivet_thread("`on` at round.rivet:68", function(player)
	local cutter: {any} = Cutter.of[player]

	if cutter == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	local life = Player_life(player)

	if life == nil then
		return
	end

	if round.stage ~= Stage_Chopping or cutter.carrying ~= nil or not ready(cutter.swung, os.clock()) then
		return
	end

	cutter.swung = os.clock()
	rivet_asset(asset_Axe.chop, body):Play()
	rivet_sound_play(rivet_asset(asset_Axe.swish, body))

	rivet_tie(task.delay(0.25, rivet_thread("`after` at round.rivet:81", function()
		local tree = nearest_tree(rivet_child_sure(body, "HumanoidRootPart").Position, 8)

		if tree == nil then
			return
		end

		strike(tree)
	end, true)), life)
end, true, nil, 1))

local function lift(cutter: {any}, body, life, log)
	local root = rivet_child_sure(body, "HumanoidRootPart")
	log.Anchored = false
	log.CanCollide = false
	log.Massless = true
	log.CFrame = root.CFrame * CFrame.new(0, 1.2, -1.5) * CFrame.Angles(0, math.rad(90), 0)
	local carrying = rivet_life(life)
	local weldconstraint = Instance.new("WeldConstraint")
	weldconstraint.Part0 = root
	weldconstraint.Part1 = log
	weldconstraint.Parent = log
	rivet_tie({ Disconnect = function() weldconstraint:Destroy() end }, carrying)
	cutter.log = log
	cutter.carrying = carrying
	local hold = rivet_asset(asset_Load.hold, body)
	hold:Play()
	rivet_tie(rivet_animate(asset_Heavy, body), carrying)
	rivet_child_sure(body, "Humanoid").WalkSpeed = 9

	rivet_tie(log.Destroying:Connect(rivet_thread("`on` at round.rivet:104", function()
		rivet_life_end(carrying)
	end, true)), carrying)

	carrying:Connect(rivet_thread("`on` at round.rivet:108", function()
		hold:Stop()
		cutter.log = nil
		cutter.carrying = nil
		local humanoid = body:FindFirstChild("Humanoid")

		if humanoid ~= nil and not humanoid:IsA("Humanoid") then
			humanoid = nil
		end

		if humanoid ~= nil then
			humanoid.WalkSpeed = 16
		end

		if log.Parent ~= nil then
			log.Anchored = true
			log.CanCollide = true
			log.CFrame = CFrame.new(log.Position.X, log.Size.Y / 2, log.Position.Z)
		end
	end, true))
end

local function put_down(player, cutter: {any}, body, log)
	local body_HumanoidRootPart = rivet_child_sure(body, "HumanoidRootPart")
	local at: vector = body_HumanoidRootPart.Position
	local away: number = vector.magnitude(Vector3.new(at.X - MILL_AT.X, 0, at.Z - MILL_AT.Z))

	if away > 12 or round.stage ~= Stage_Chopping then
		local spot: CFrame = body_HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
		local it_____ = cutter.carrying

		if it_____ ~= nil then
			rivet_life_end(it_____)
		end

		local spot_Position: vector = spot.Position
		log.CFrame = CFrame.new(spot_Position.X, log.Size.Y / 2, spot_Position.Z) * CFrame.Angles(0, math.rad(90), 0)
		rivet_sound_play(rivet_asset(asset_Load.drop, log))
		return
	end

	local row: {any} = row_of(player)

	if row == nil then
		return
	end

	local got: number = points(rivet_Log_size(log))
	row.score += got
	rivet_synced(2)
	row.logs += 1
	rivet_synced(2)
	rivet_sound_play(rivet_asset(asset_Mill.saw, mill or log))
	log:Destroy()
	remote_tell:FireClient(player, if got == 1 then "Sawn: 1 point" else `Sawn: {got} points`)
end

input_Net.lift.Pressed:Connect(rivet_thread("`on` at round.rivet:147", function(player)
	local cutter: {any} = Cutter.of[player]

	if cutter == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	local life = Player_life(player)

	if life == nil then
		return
	end

	local log = cutter.log

	if log ~= nil then
		put_down(player, cutter, body, log)
	elseif round.stage == Stage_Chopping then
		local log = nearest_log(rivet_child_sure(body, "HumanoidRootPart").Position, 8)

		if log == nil then
			return
		end

		lift(cutter, body, life, log)
	end
end, true, nil, 2))

@native local function best()
	local top: {any}? = nil

	for _, row: {any} in board do
		local _19 = row.score
		local _21
		local it______: {any}? = top

		if it______ ~= nil then
			_21 = it______.score
		else
			_21 = nil
		end

		local _20 = _21

		if _20 == nil then
			_20 = 0
		end

		if _19 > _20 then
			top = row
		end
	end

	local it_______: {any}? = top

	if it_______ ~= nil then
		return it_______.name
	else
		return nil
	end
end

local function rounds(forest)
	mill = forest:FindFirstChild("Mill")

	task.spawn(rivet_thread("`spawn` at round.rivet:178", @native function()
		while true do
			for _, row: {any} in board do
				row.score = 0
				rivet_synced(2)
				row.logs = 0
				rivet_synced(2)
			end

			grow(forest)
			round.stage = Stage_Chopping
			rivet_synced(1)
			round.ends = workspace:GetServerTimeNow() + 120
			rivet_synced(1)
			task.wait(120)

			for _, player in Players_playing(Players) do
				local it_________
				local it________: {any}? = Cutter.of[player]

				if it________ ~= nil then
					it_________ = it________.carrying
				else
					it_________ = nil
				end

				if it_________ ~= nil then
					rivet_life_end(it_________)
				end
			end

			round.stage = {"Resting", best()}
			rivet_synced(1)
			task.wait(8)
		end
	end))
end

local function score_of(name: string)
	local _23
	local _24 = board
	local _25 = nil

	for _, row: {any} in _24 do
		if row.name == name then
			_25 = row
			break
		end
	end

	local it__________: {any}? = _25

	if it__________ ~= nil then
		_23 = it__________.score
	else
		_23 = nil
	end

	local _22 = _23

	if _22 == nil then
		_22 = -1
	end

	return _22
end

local function a_log(at: vector, size: number)
	local part = Instance.new("Part")
	part.Name = "Log"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(12, 2, 2)
	part.Position = at
	part.Anchored = true
	part.Parent = workspace
	return rivet_tag(part, "Log", "size", size)
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _26 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _26 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _26
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _27 = math.floor(math.max(seconds, 0) + 1e-6)
	if _27 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_27)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _28 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _28 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_28 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local forest = build_forest()
rounds(forest)

return {
	["assets"] = {},
	["rules"] = {
		height_of = height_of,
		hits_for = hits_for,
		points = points,
		ready = ready,
	},
	["forest"] = {
		plant = plant,
		nearest_tree = nearest_tree,
		nearest_log = nearest_log,
		strike = strike,
		build_forest = build_forest,
		grow = grow,
	},
	["round"] = {
		rounds = rounds,
	},
}
