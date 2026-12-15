--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1540 101 1550 0 1551 1 1552 2 1553 3 1554 4 1555 5 1556 6 1557 7 1558 8 1559 9 1561 12 1562 13 1563 12 1565 23 1566 24 1567 25 1568 26 1569 27 1570 28 1571 29 1572 30 1573 31 1574 32 1575 33 1576 34 1578 37 1579 38 1583 50 1584 51 1585 50 1587 54 1588 55 1589 56 1590 55 1591 57 1592 55 1593 58 1594 55 1595 54 1597 62 1598 63 1599 64 1600 63 1601 65 1602 63 1603 66 1604 63 1605 62 1607 70 1608 71 1609 70 1611 74 1612 75 1613 74 1615 78 1616 79 1617 78 1619 82 1620 83 1621 82 1623 87 1624 88 1627 89 1628 88 1629 90 1630 88 1631 91 1632 88 1634 94 1635 95 1638 98 1639 95 1641 109 1642 110 1643 109 1645 128 1667 130 1673 131 1674 132 1675 134 1678 135 1679 136 1682 139 1684 140 1686 141 1689 129 1692 144 1693 145 1697 146 1709 147 1722 145 1725 160 1726 161 1727 162 1728 161 1729 163 1730 161 1731 164 1732 161 1733 165 1734 161 1735 160 1737 170 1738 171 1739 172 1740 171 1741 173 1742 171 1743 174 1744 171 1745 175 1746 171 1747 170 1749 179 1750 180 1751 181 1752 180 1753 182 1754 180 1755 183 1756 180 1757 184 1758 180 1759 179 1761 188 1762 189 1763 190 1764 189 1765 191 1766 189 1767 192 1768 189 1769 193 1770 189 1771 188 1773 197 1774 198 1775 199 1776 198 1777 200 1778 198 1779 201 1780 198 1781 202 1782 198 1783 197 1785 206 1786 207 1787 208 1788 207 1789 209 1790 207 1791 210 1792 207 1793 211 1794 207 1795 206 1797 215 1798 216 1799 217 1800 216 1801 218 1802 216 1803 219 1804 216 1805 220 1806 216 1807 215 1809 227 1810 250 1811 251 1812 252 1814 254 1815 255 1816 256 1817 258 1818 259 1819 260 1820 261 1821 262 1822 263 1823 264 1824 265 1826 267 1827 268 1829 269 1830 270 1831 271 1832 272 1833 273 1834 274 1835 275 1836 276 1837 268 1841 258 1842 280 1845 283 1846 284 1849 285 1852 288 1855 290 1856 291 1859 294 1860 295 1866 296 1867 297 1869 298 1871 300 1874 301 1875 302 1877 304 1881 308 1882 309 1883 310 1886 313 1889 317 1890 318 1892 320 1893 321 1894 322 1897 325 1899 326 1901 328 1902 329 1904 330 1906 332 1907 333 1910 335 1911 336 1917 341 1918 342 1919 343 1923 347 1941 363 1943 365 1944 366 1947 369 1948 370 1951 371 1954 374 1955 375 1956 376 1957 375 1959 380 1960 381 1966 382 1967 381 1969 386 1970 387 1971 389 1972 390 1973 391 1974 392 1975 393 1976 394 1977 395 1978 396 1979 397 1981 400 1982 401 1986 416 1987 418 1993 419 1999 420 2000 421 2002 423 2003 424 2006 427 2007 428 2009 430 2010 431 2012 433 2013 434 2014 435 2018 439 2024 440 2025 442 2028 443 2031 446 2032 447 2033 448 2036 417 2052 452 2053 454 2059 455 2065 456 2066 457 2068 459 2069 460 2072 463 2073 464 2074 465 2075 466 2077 468 2078 469 2079 470 2084 453 2095 520 2096 521 2097 522 2099 524 2100 525 2101 524 2103 528 2104 529 2105 528 2107 533 2108 534 2110 536 2111 537 2114 540 2115 541 2116 542 2120 546 2121 547 2122 548 2126 552 2127 553 2130 556 2131 553 2133 559 2134 560 2135 561 2136 562 2139 565 2142 569 2143 570 2145 572 2146 573 2147 574 2150 577 2153 578 2155 580 2156 581 2157 582 2161 583 2164 584 2168 588 2169 589 2172 592 2173 589 2175 595 2176 596 2178 598 2179 599 2185 601 2186 602 2191 605 2192 606 2195 607 2197 608 2199 610 2203 614 2206 617 2207 618 2209 619 2211 621 2212 622 2213 623 2214 624 2216 626 2217 627 2218 628 2220 630 2221 631 2225 635 2226 636 2229 639 2230 640 2233 643 2234 644 2235 645 2239 649 2240 650 2241 651 2242 652 2245 655 2246 656 2247 657 2248 658 2250 660 2251 661 2254 664 2255 665 2256 666 2260 671 2262 673 2263 674 2264 675 2265 676 2267 678 2268 679 2269 680 2274 685 2275 686 2278 930 2279 931 2280 930 2282 935 2284 936 2285 937 2286 938 2287 939 2288 940 2289 941 2290 942 2291 935 2293 945 2294 946 2295 947 2296 948 2297 949 2299 950 2304 951 2306 952 2315 953 2317 955 2318 956 2331 958 2337 959 2340 960 2345 961 2346 962 2347 963 2348 964 2349 965 2350 966 2351 959 2355 958 2358 945 2360 971 2362 972 2363 973 2364 974 2365 975 2366 976 2367 977 2368 978 2369 971 2371 981 2373 982 2374 983 2375 984 2376 985 2377 981 2379 988 2380 989 2382 991 2383 992 2385 993 2386 994 2387 995 2388 996 2389 997 2390 998 2391 999 2392 992 2396 1004 2397 1005 2400 0", {"look.rivet", 0, "hero.rivet", 40, "monsters.rivet", 149, "powers.rivet", 348, "round.rivet", 473, "screen.rivet", 687, "main.rivet", 925}, debug.info(1, "l") - 15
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

local rivet_shows = {
	false,
	rivet_set(), -- heart
	false,
	false,
	false,
	false,
	rivet_set(), -- Hero.best_wave
	false,
	false,
	rivet_set(), -- Hero.wins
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
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_nova_cooled = Instance.new("RemoteEvent")
remote_nova_cooled.Name = "nova_cooled"
remote_nova_cooled.Parent = rivet_remotes
local remote_bolt = Instance.new("RemoteEvent")
remote_bolt.Name = "bolt"
remote_bolt.Parent = rivet_remotes
local remote_nova = Instance.new("RemoteEvent")
remote_nova.Name = "nova"
remote_nova.Parent = rivet_remotes
local remote_show_round = Instance.new("UnreliableRemoteEvent")
remote_show_round.Name = "show_round"
remote_show_round.Parent = rivet_remotes
local remote_show_round_sure = Instance.new("RemoteEvent")
remote_show_round_sure.Name = "show_round!"
remote_show_round_sure.Parent = rivet_remotes
local remote_show_board = Instance.new("RemoteEvent")
remote_show_board.Name = "show_board"
remote_show_board.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_latest(fast: any, sure: any)
	local count, everyone, waiting, known = 0, nil, {}, {}

	local function fire(remote: any, player: any, b: buffer, x: any)
		if player and x then
			remote:FireClient(player, b, x)
		elseif player then
			remote:FireClient(player, b)
		elseif x then
			remote:FireAllClients(b, x)
		else
			remote:FireAllClients(b)
		end
	end

	local Players = game:GetService("Players")

	Players.PlayerAdded:Connect(function(player)
		if everyone ~= nil then
			known[player] = true
			fire(sure, player, everyone[1], everyone[2])
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		waiting[player] = nil
		known[player] = nil
	end)

	return function(player: any, b: buffer, x: any)
		count = (count + 1) % 65536
		buffer.writeu16(b, 0, count)
		local key = player or true
		local call = { b, x }

		if not player then
			everyone = call
		end

		-- An unreliable message holds at most 997 bytes; each value beside
		-- the buffer is counted as 16.
		if buffer.len(b) + (if x then 16 * #x else 0) > 997 or (player and not known[player]) then
			if player then
				known[player] = true
			end

			waiting[key] = nil
			fire(sure, player, b, x)
			return
		end

		fire(fast, player, b, x)

		if waiting[key] == nil then
			task.delay(2, function()
				local c = waiting[key]
				waiting[key] = nil

				if c ~= nil then
					fire(sure, player, c[1], c[2])
				end
			end)
		end

		waiting[key] = call
	end
end

local remote_show_round_latest = rivet_latest(remote_show_round, remote_show_round_sure)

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

local remote_buy_limit = rivet_limit(6)
local remote_bolt_limit = rivet_limit(10)
local remote_nova_limit = rivet_limit(2)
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

	function rivet_unpack.buy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 2 then
			return false
		end

		return true, a1
	end

	function rivet_pack.show_round(a1)
		local at = 2
		buffer.writeu8(out, at, a1.stage)
		buffer.writeu8(out, at + 1, a1.wave)
		at += 2
		at = int(at, a1.heart)
		at = int(at, a1.left)
		at = int(at, a1.seconds)
		return taken(at)
	end

	@native function rivet_pack.show_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.rank)
			at = str(at, v3.name)

			if at + 32 > room then
				grow(at + 32)
			end

			at = int(at, v3.kills)
			at = int(at, v3.coins)
		end

		return taken(at)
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

local rivet_sending = false
local rivet_changed = {}

-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function rivet_send()
	rivet_sending = false

	for saved in rivet_changed do
		local all = saved.changed_all
		saved.changed_all = false

		for player, record in saved.saves do
			if all or saved.changed[record] then
				local last = saved.sent[record]
				local first = last == nil

				if first then
					last = {}
					saved.sent[record] = last
				end

				local out, any = {}, first

				for _, field in saved.fields do
					local name = field[1]
					local v = record[name]

					if v == nil then
						if last[name] ~= nil then
							last[name] = nil
							out["-nil"] = out["-nil"] or {}
							table.insert(out["-nil"], name)
							any = true
						end
					else
						local fits, value = rivet_encode(field[2], v)

						if fits and (first or not rivet_same(last[name], value)) then
							out[name] = value
							last[name] = value
							any = true
						end
					end
				end

				if any then
					saved.remote:FireClient(player, out)
				end
			end
		end

		table.clear(saved.changed)
	end

	table.clear(rivet_changed)
end

local function rivet_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end

	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end

	rivet_changed[saved] = true

	if not rivet_sending then
		rivet_sending = true
		task.defer(rivet_send)
	end
end

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any)
	local handlers = {}

	return {
		name = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		changed = {},
		sent = setmetatable({}, { __mode = "k" }),
		changed_all = false,
		saves = {},
		sessions = {},
		handlers = handlers,
		loaded = {
			Connect = function(_, f)
				table.insert(handlers, f)

				return {
					Disconnect = function()
						local i = table.find(handlers, f)

						if i ~= nil then
							table.remove(handlers, i)
						end
					end,
				}
			end,
		},
	}
end

local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?)
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	local HttpService = game:GetService("HttpService")

	-- A join waits this long for another server to let go of a player's
	-- save, then takes it; a lock no save has touched for STALE is taken at
	-- once. Each save is written every EVERY seconds, which keeps its lock.
	local WAIT, STALE, EVERY = 30, 180, 60

	-- Codes that no retry can mend: a bad request, Studio without API access,
	-- a server shutting down, bad metadata.
	local final = {
		[101] = true, [102] = true, [103] = true, [104] = true, [105] = true, [106] = true,
		[107] = true, [401] = true, [402] = true, [403] = true, [509] = true, [511] = true,
		[512] = true, [513] = true,
	}

	-- Four tries, about 1, 2 and 4 seconds apart, each with up to a second
	-- more at random so servers don't retry together.
	local function attempt(f)
		local err

		for try = 1, 4 do
			local ok, result = pcall(f)

			if ok then
				return true, result
			end

			err = result
			local text = tostring(err)
			local code = tonumber(string.match(text, "^(%d%d%d):"))

			if (code ~= nil and final[code]) or string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end

			if try < 4 then
				task.wait(2 ^ (try - 1) + math.random())
			end
		end

		return false, err
	end

	-- A struct a client reads as `.mine` has a RemoteEvent, by its name.
	local folder = nil

	for _, saved in kinds do
		if saved.mirror then
			if folder == nil then
				folder = Instance.new("Folder")
				folder.Name = "RivetSaved"
			end

			local remote = Instance.new("RemoteEvent")
			remote.Name = saved.name
			remote.Parent = folder
			saved.remote = remote
		end
	end

	if folder ~= nil then
		folder.Parent = game:GetService("ReplicatedStorage")
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = DataStoreService:GetDataStore(saved.name)
			stores[saved] = s
		end

		return s
	end

	-- One write, with the lock checked inside the same UpdateAsync: if
	-- another server has taken the save, nothing is written and this server
	-- stops saving it. Keys the struct doesn't know are kept, so an older
	-- server never erases what a newer one added.
	local function write(saved, player, session)
		local record = session.record
		local last = session.final
		local lost, left_out = false, 0

		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function(data, info)
				local meta = if info then info:GetMetadata() else {}

				if meta.rivet_lock ~= session.lock then
					lost = true
					return nil
				end

				lost, left_out = false, 0
				local out = if type(data) == "table" then data else {}

				for _, field in saved.fields do
					local v = record[field[1]]

					if v == nil then
						out[field[1]] = nil
					else
						local fits, value = rivet_encode(field[2], v)

						if fits then
							out[field[1]] = value
						else
							left_out += 1
						end
					end

					if field[4] ~= nil then
						out[field[4]] = nil
					end
				end

				-- The purchases given, newest last, so none is given twice.
				out.rivet_receipts = if #session.bought > 0 then table.clone(session.bought) else nil

				if last then
					meta.rivet_lock = nil
				end

				return out, { player.UserId }, meta
			end)
		end)

		session.ok = ok and not lost

		if lost then
			session.live = false
			warn(`{saved.name} for {player.Name} was taken by another server, so this one stops saving it`)
		elseif not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		else
			if last then
				session.live = false
			end

			if left_out > 0 then
				warn(`{saved.name} for {player.Name}: a value was NaN, infinite or not UTF-8, so its field keeps what was saved before`)
			end
		end
	end

	-- Saves of one player's record run one at a time, in order; a save asked
	-- for while one runs is one more write after it, of the latest record.
	local busy = 0

	local function save(saved, player, session, last)
		if not session.live then
			return
		end

		if last then
			session.final = true
		end

		if session.busy then
			session.again = true
			return
		end

		session.busy = true
		busy += 1

		repeat
			session.again = false
			write(saved, player, session)
		until not session.again or not session.live

		session.busy = false
		busy -= 1
	end

	-- A save written now, after any already running, with what the record
	-- holds now: whether it was written.
	local function save_now(saved, player, session)
		session.ok = false
		save(saved, player, session, false)

		while session.busy do
			task.wait()
		end

		return session.ok and session.live
	end

	local function load(saved, player)
		local key = "player_" .. player.UserId
		local lock = HttpService:GenerateGUID(false)
		local started = os.clock()
		local ok, err, blocked, taken, raw

		while true do
			ok, err = attempt(function()
				store(saved):UpdateAsync(key, function(data, info)
					local meta = if info then info:GetMetadata() else {}
					local held = meta.rivet_lock
					blocked, taken = false, false

					if held ~= nil and held ~= lock then
						if DateTime.now().UnixTimestampMillis - info.UpdatedTime < STALE * 1000
							and os.clock() - started < WAIT

						then
							blocked = true
							return nil
						end

						taken = true
					end

					raw = data
					meta.rivet_lock = lock
					return (if data == nil then {} else data), { player.UserId }, meta
				end)
			end)

			if not ok or not blocked or player.Parent == nil then
				break
			end

			task.wait(3)
		end

		ok = ok and not blocked

		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end

		local record = saved.fresh()

		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {},
		}

		if ok then
			if type(raw) == "table" and type(raw.rivet_receipts) == "table" then
				for _, id in raw.rivet_receipts do
					if type(id) == "string" and not session.receipts[id] then
						session.receipts[id] = true
						table.insert(session.bought, id)
					end
				end
			end

			if type(raw) == "table" then
				for _, field in saved.fields do
					local v = raw[field[1]]

					if v == nil and field[4] ~= nil then
						v = raw[field[4]]
					end

					if v ~= nil then
						local fits, value = rivet_decode(field[2], v)

						if fits then
							record[field[1]] = value
						end
					end
				end
			end
		elseif player.Parent ~= nil then
			warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
		end

		if player.Parent == nil then
			-- Left while it loaded: let go of the lock.
			save(saved, player, session, true)
			return
		end

		saved.saves[player] = record
		saved.sessions[player] = session

		if saved.mirror then
			saved.mirror(saved, record)
		end

		for _, f in saved.handlers do
			task.spawn(f, player, record)
		end

		-- Each player's first save comes at a random time in the period, so
		-- servers that start together don't all write together.
		task.wait(math.random() * EVERY)

		while session.live and not session.final do
			save(saved, player, session, false)
			task.wait(EVERY)
		end
	end

	local function join(player)
		for _, saved in kinds do
			task.spawn(load, saved, player)
		end
	end

	Players.PlayerAdded:Connect(join)

	-- A purchase of a product: given once, in the player's save, which is
	-- written before Roblox hears it was given. If anything fails, Roblox
	-- is told it is not given yet, and asks again later, on this server or
	-- the next one the player joins.
	if products ~= nil then
		local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

		game:GetService("MarketplaceService").ProcessReceipt = function(info)
			local product = products[info.ProductId]

			if product == nil then
				warn(`a purchase of product {info.ProductId}, which this game doesn't sell, waits`)
				return NOT_YET
			end

			local saved, give = product[1], product[3]
			local player = Players:GetPlayerByUserId(info.PlayerId)

			-- Bought outside the game, it comes as they join: wait for their save.
			local started = os.clock()

			while player ~= nil and player.Parent ~= nil and saved.sessions[player] == nil and os.clock() - started < 60 do
				task.wait(0.5)
			end

			local session = if player ~= nil then saved.sessions[player] else nil

			if session == nil or not session.live then
				return NOT_YET
			end

			local id = tostring(info.PurchaseId)

			if not session.receipts[id] then
				local given, err = pcall(give, player, saved.saves[player])

				if not given then
					task.spawn(error, err, 0)
					return NOT_YET
				end

				session.receipts[id] = true
				table.insert(session.bought, id)

				if #session.bought > 100 then
					session.receipts[table.remove(session.bought, 1)] = nil
				end
			end

			if save_now(saved, player, session) then
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end

			return NOT_YET
		end
	end

	for _, player in Players:GetPlayers() do
		join(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local session = saved.sessions[player]
			saved.saves[player] = nil
			saved.sessions[player] = nil

			if session ~= nil then
				task.spawn(save, saved, player, session, true)
			end
		end
	end)

	-- Roblox says this server will restart, for an update or for its own
	-- maintenance, usually some minutes ahead: every save is written at
	-- once, and keeps its lock, since the players are still here.
	game.ServerRestartScheduled:Connect(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, false)
			end
		end
	end)

	game:BindToClose(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, true)
			end
		end

		local started = os.clock()

		while busy > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end

local Hero = rivet_saved("Hero", function()
	return {coins = 0, levels = {}, best_wave = 0, wins = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {"Bolt", "Nova", "Haste"}}, map = "int"}, nil},
	{"best_wave", "int", nil},
	{"wins", "int", nil},
	{"kills", "int", nil},
}, rivet_dirty)

local bolt_damage, nova_radius, bolt_wait
local GOLD: Color3 = Color3.fromRGB(240, 196, 80)
local EMBER: Color3 = Color3.fromRGB(255, 110, 50)
local FROST: Color3 = Color3.fromRGB(120, 200, 255)
local STONE: Color3 = Color3.fromRGB(78, 74, 84)
local PANEL: Color3 = Color3.fromRGB(28, 26, 34)
local GREEN: Color3 = Color3.fromRGB(70, 170, 100)
local GREY: Color3 = Color3.fromRGB(92, 92, 100)
local RED: Color3 = Color3.fromRGB(200, 60, 60)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 228)

local function short(n: number)
	return if n >= 1000000 then `{n // 100000 / 10}M` else if n >= 10000 then `{n // 100 / 10}K` else `{n}`
end

local function flash(at: vector, color_: Color3, size_: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size_, size_, size_)
	part.CFrame = CFrame.new(at)
	part.Color = color_
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.2, rivet_thread("`after` at look.rivet:37", function()
		part:Destroy()
	end, true))
end

local function powers()
	return {0, 1, 2}
end

local function power_name(power: number)
	if power == 0 then
		return "Bolt"
	elseif power == 1 then
		return "Nova"
	else
		return "Haste"
	end
end

local function power_says(power: number, level_: number)
	if power == 0 then
		return `{bolt_damage(level_)} damage a click`
	elseif power == 1 then
		return `{nova_radius(level_)} studs around you, Q`
	else
		return `bolt every {bolt_wait(level_)} s`
	end
end

function bolt_damage(level_: number)
	return 6 + level_ * 4
end

function nova_radius(level_: number)
	return 10 + level_ * 2
end

@native local function nova_damage(level_: number)
	return 15 + level_ * 5
end

function bolt_wait(level_: number)
	return math.max(0.15, 0.6 - level_ * 0.05)
end

@native local function price(power: number, level_: number)
	local p: number

	if power == 0 then
		p = 20
	elseif power == 1 then
		p = 30
	else
		p = 25
	end

	for _ = 3, level_ do
		p = p * 3 // 2
	end

	return p
end

@native local function level(hero: {any}, power: number)
	return hero.levels[power] or 1
end

local function buy(player, rivet_b)
	if not remote_buy_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local power = buffer.readu8(rivet_b, rivet_at)

	if power > 2 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local now: number = level(hero, power)
	local cost: number = price(power, now + 1)
	local hero_coins: number = hero.coins

	if hero_coins < cost then
		remote_tell:FireClient(player, `{power_name(power)} {now + 1}: {short(cost)} coins, and you have {short(hero_coins)}`)
		return
	end

	hero.coins -= cost
	rivet_dirty(Hero, hero)
	hero.levels[power] = now + 1
	rivet_dirty(Hero, hero)
	remote_tell:FireClient(player, `{power_name(power)} {now + 1}: {power_says(power, now + 1)}`)
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", buy, true, nil, 1))
rivet_said[1] = {"buy", rivet_unpack.buy, {"Bolt", "Nova", "Haste"}}

Hero.loaded:Connect(rivet_thread("`on` at hero.rivet:104", function(player, hero: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _1 = Instance.new("IntValue")
			_1.Name = "Wins"

			local function _2()
				_1.Value = hero.wins
			end

			rivet_follow(_1, _2, rivet_shows[10])
			_1.Parent = folder
		end

		do
			local _3 = Instance.new("IntValue")
			_3.Name = "Best wave"

			local function _4()
				_3.Value = hero.best_wave
			end

			rivet_follow(_3, _4, rivet_shows[7])
			_3.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local function kind_name(kind: number)
	if kind == 0 then
		return "Grunt"
	elseif kind == 1 then
		return "Runner"
	elseif kind == 2 then
		return "Brute"
	else
		return "Boss"
	end
end

local function speed(kind: number)
	if kind == 0 then
		return 7
	elseif kind == 1 then
		return 13
	elseif kind == 2 then
		return 4.5
	else
		return 3
	end
end

local function toughness(kind: number)
	if kind == 0 then
		return 30
	elseif kind == 1 then
		return 18
	elseif kind == 2 then
		return 120
	else
		return 900
	end
end

local function reward(kind: number)
	if kind == 0 then
		return 3
	elseif kind == 1 then
		return 4
	elseif kind == 2 then
		return 10
	else
		return 60
	end
end

local function bite(kind: number)
	if kind == 0 then
		return 4
	elseif kind == 1 then
		return 3
	elseif kind == 2 then
		return 12
	else
		return 40
	end
end

local function size(kind: number)
	if kind == 0 then
		return Vector3.new(3, 4, 3)
	elseif kind == 1 then
		return Vector3.new(2, 3, 2)
	elseif kind == 2 then
		return Vector3.new(5, 6, 5)
	else
		return Vector3.new(9, 11, 9)
	end
end

local function color(kind: number)
	if kind == 0 then
		return Color3.fromRGB(110, 160, 70)
	elseif kind == 1 then
		return Color3.fromRGB(220, 200, 60)
	elseif kind == 2 then
		return Color3.fromRGB(150, 70, 60)
	else
		return Color3.fromRGB(110, 40, 140)
	end
end

local GATES: {any} = {Vector3.new(0, 0, -76), Vector3.new(76, 0, 0), Vector3.new(0, 0, 76), Vector3.new(-76, 0, 0)}
local monsters: {any} = {}
local heart: number = 400
local scores: {any} = {}

@native local function spawn_monster(kind: number, gate: number)
	local tall: number = size(kind).Y
	local at: vector = (GATES[gate] or rivet_past_end(GATES, gate)) + Vector3.new(math.random(-8, 8), tall / 2, math.random(-8, 8))
	local part = Instance.new("Part")
	part.Name = kind_name(kind)
	part.Size = size(kind)
	part.CFrame = CFrame.new(at)
	part.Color = color(kind)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false

	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Eye"
			_5.Shape = Enum.PartType.Ball
			_5.Size = Vector3.new(1, 1, 1)
			_5.Color = EMBER
			_5.Material = Enum.Material.Neon
			_5.Anchored = true
			_5.CanCollide = false
			_5.CFrame = CFrame.new(at + Vector3.new(0, tall / 4, -size(kind).Z / 2))
			_5.Parent = part
		end
	end

	part.Parent = workspace
	table.insert(monsters, {kind = kind, part = part, position = at, health = toughness(kind), next_bite = 0})
end

@native local function hurt(monster: {any}, damage: number, by)
	local monster_health: number = monster.health

	if monster_health <= 0 then
		return
	end

	local monster_health_: number = monster_health - damage
	monster.health = monster_health_

	if monster_health_ > 0 then
		return
	end

	flash(monster.position, EMBER, size(monster.kind).Y)
	local hero: {any} = Hero.saves[by]

	if hero == nil then
		return
	end

	local coins: number = reward(monster.kind)
	hero.coins += coins
	rivet_dirty(Hero, hero)
	hero.kills += 1
	rivet_dirty(Hero, hero)
	local score: {any}? = scores[by]

	if score ~= nil then
		score.kills += 1
		score.coins += coins
	else
		scores[by] = {kills = 1, coins = coins}
	end
end

@native local function clear_monsters()
	for _, monster: {any} in monsters do
		monster.part:Destroy()
	end

	table.clear(monsters)
end

RunService.Heartbeat:Connect(rivet_thread("`on` at monsters.rivet:168", @native function(dt: number)
	local now: number = os.clock()

	for _, monster: {any} in monsters do
		if monster.health <= 0 then
			continue
		end

		local monster_position: vector = monster.position
		local flat: vector = Vector3.new(-monster_position.X, 0, -monster_position.Z)
		local away: number = vector.magnitude(flat)

		if away > 8 then
			local monster_position_: vector = monster_position + vector.normalize(flat) * math.min(speed(monster.kind) * dt, away - 8)
			monster.position = monster_position_
			monster.part.CFrame = CFrame.lookAt(monster_position_, monster_position_ + flat)
		elseif now >= monster.next_bite and heart > 0 then
			monster.next_bite = now + 1
			heart = heart - bite(monster.kind)
			rivet_show(rivet_shows[2])

			if heart < 0 then
				heart = 0
				rivet_show(rivet_shows[2])
			end
		end
	end

	for _, monster: {any} in monsters do
		if monster.health <= 0 then
			monster.part:Destroy()
		end
	end

	do
		local _6 = 0

		for _7 = 1, #monsters do
			local monster = monsters[_7]

			if monster.health > 0 then
				_6 += 1
				monsters[_6] = monster
			end
		end

		for _7 = #monsters, _6 + 1, -1 do
			monsters[_7] = nil
		end
	end
end, true))

local ready: {any} = {}

Players.PlayerRemoving:Connect(rivet_thread("`on` at powers.rivet:17", function(player)
	ready[player] = nil
end, true))

local function ready_of(player)
	local r: {any}? = ready[player]

	if r ~= nil then
		return r
	end

	local r: {any} = {bolt = 0, nova = 0}
	ready[player] = r
	return r
end

local function root_of(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return nil
	end

	return if rivet_child_sure(body, "Humanoid").Health > 0 then rivet_child_sure(body, "HumanoidRootPart") else nil
end

local function beam(from: vector, to: vector)
	local middle: vector = (from + to) / 2
	local part = Instance.new("Part")
	part.Size = Vector3.new(0.3, 0.3, vector.magnitude(to - from))
	part.CFrame = CFrame.lookAt(middle, to)
	part.Color = FROST
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.12, rivet_thread("`after` at powers.rivet:52", function()
		part:Destroy()
	end, true))
end

@native local function bolt(player, at: vector)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local root = root_of(player)

	if root == nil then
		return
	end

	local r: {any} = ready_of(player)
	local now: number = os.clock()

	if now < r.bolt then
		return
	end

	local target: {any}? = nil
	local nearest: number = 7

	for _, monster: {any} in monsters do
		local d: number = vector.magnitude(monster.position - at)

		if monster.health > 0 and d < nearest then
			target = monster
			nearest = d
		end
	end

	local monster: {any} = target

	if monster == nil then
		return
	end

	local hand: vector = root.Position + Vector3.new(0, 1.5, 0)
	local monster_position__: vector = monster.position

	if vector.magnitude(monster_position__ - hand) > 90 then
		return
	end

	r.bolt = now + bolt_wait(level(hero, 2))
	beam(hand, monster_position__)
	hurt(monster, bolt_damage(level(hero, 0)), player)
end

remote_bolt.OnServerEvent:Connect(rivet_thread("remote `bolt`", function(player, at)
	if not remote_bolt_limit(player) then
		return
	end

	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, at
	bolt(player, at)
end, true, nil, 2))

rivet_said[2] = {"bolt", false, "v"}

@native local function nova(player)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local root = root_of(player)

	if root == nil then
		return
	end

	local r: {any} = ready_of(player)
	local now: number = os.clock()

	if now < r.nova then
		return
	end

	r.nova = now + 6
	remote_nova_cooled:FireClient(player, 6)
	local radius: number = nova_radius(level(hero, 1))
	flash(root.Position, EMBER, radius * 2)

	for _, monster: {any} in monsters do
		if vector.magnitude(monster.position - root.Position) <= radius then
			hurt(monster, nova_damage(level(hero, 1)), player)
		end
	end
end

remote_nova.OnServerEvent:Connect(rivet_thread("remote `nova`", function(player)
	if not remote_nova_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 3
	nova(player)
end, true, nil, 3))

rivet_said[3] = {"nova", false}
local stage: number = 0
local wave: number = 0
local seconds: number = 0

local function now_view()
	return {stage = stage, wave = wave, heart = heart, left = #monsters, seconds = seconds}
end

local function same(a: {any}, b: {any})
	return a.stage == b.stage and a.wave == b.wave and a.heart == b.heart and a.left == b.left and a.seconds == b.seconds
end

@native local function wave_kinds(wave: number)
	local kinds: {any} = {}

	for _ = 1, 4 + wave * 2 do
		table.insert(kinds, 0)
	end

	if wave >= 3 then
		for _ = 1, wave do
			table.insert(kinds, 1)
		end
	end

	if wave >= 5 then
		for _ = 1, wave // 2 do
			table.insert(kinds, 2)
		end
	end

	if wave % 5 == 0 then
		table.insert(kinds, 3)
	end

	return kinds
end

@native local function count_down(from: number)
	for s = 1, from do
		seconds = from + 1 - s
		task.wait(1)
	end

	seconds = 0
end

@native local function lines()
	local all: {any} = {}

	for _, player in Players:GetPlayers() do
		local score: {any} = scores[player] or {kills = 0, coins = 0}
		table.insert(all, {rank = 0, name = player.DisplayName, kills = score.kills, coins = score.coins})
	end

	local all_len: number = #all

	for i = 2, all_len do
		local j: number = i

		while j > 1 and (all[j - 1] or rivet_past_end(all, j - 1)).kills < (all[j] or rivet_past_end(all, j)).kills do
			local held: {any} = all[j] or rivet_past_end(all, j)
			local _8 = j
			local _9 = all[j - 1] or rivet_past_end(all, j - 1)
			if all[_8] == nil then rivet_past_end(all, _8) end
			all[_8] = _9
			local _10 = j - 1
			if all[_10] == nil then rivet_past_end(all, _10) end
			all[_10] = held
			j -= 1
		end
	end

	for i = 1, all_len do
		all[i].rank = i
	end

	return all
end

@native local function finish(won: boolean)
	stage = if won then 4 else 5

	for _, player in Players:GetPlayers() do
		local hero: {any} = Hero.saves[player]

		if hero == nil then
			continue
		end

		if wave > hero.best_wave then
			hero.best_wave = wave
			rivet_show(rivet_shows[7])
			rivet_dirty(Hero, hero)
		end

		if won then
			hero.wins += 1
			rivet_show(rivet_shows[10])
			rivet_dirty(Hero, hero)
			hero.coins += 50
			rivet_dirty(Hero, hero)
			remote_tell:FireClient(player, `The heart held! +{50} coins`)
		else
			remote_tell:FireClient(player, `The heart fell on wave {wave}`)
		end
	end

	remote_show_board:FireAllClients(rivet_pack.show_board(lines()))
end

@native local function play_round()
	heart = 400
	rivet_show(rivet_shows[2])
	scores = {}

	for w = 1, 10 do
		wave = w
		stage = 2
		local kinds: {any} = wave_kinds(w)

		for i = 1, #kinds do
			spawn_monster(kinds[i] or rivet_past_end(kinds, i), (i - 1) % 4 + 1)
			task.wait(if w < 5 then 0.6 else 0.35)

			if heart <= 0 then
				break
			end
		end

		while #monsters > 0 and heart > 0 do
			task.wait(0.25)
		end

		if heart <= 0 then
			break
		end

		if w < 10 then
			stage = 3
			count_down(8)
		end
	end

	finish(heart > 0)
	clear_monsters()
	task.wait(10)
	remote_show_board:FireAllClients(rivet_pack.show_board({}))
end

@native local function run_rounds()
	while true do
		stage = 0
		wave = 0

		while #Players:GetPlayers() == 0 do
			task.wait(1)
		end

		stage = 1
		count_down(15)
		play_round()
	end
end

local sent: {any} = {stage = 0, wave = 0, heart = 0, left = 0, seconds = 0}

task.spawn(rivet_thread("`spawn` at round.rivet:200", @native function()
	while true do
		task.wait(0.25)
		local round: {any} = now_view()

		if not same(round, sent) then
			sent = round
			remote_show_round_latest(false, rivet_pack.show_round(round))
		end
	end
end))

Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:212", function(player)
	remote_show_round_latest(player, rivet_pack.show_round(now_view()))
end, true))

local function heart_color(health: number)
	return FROST:Lerp(RED, 1 - health / 400)
end

do
	local _11 = Instance.new("Part")
	_11.Name = "Yard"
	_11.Size = Vector3.new(180, 2, 180)
	_11.CFrame = CFrame.new(Vector3.new(0, -1, 0))
	_11.Color = STONE
	_11.Material = Enum.Material.Cobblestone
	_11.Anchored = true
	_11.Parent = workspace
end

local part_ = Instance.new("Part")
part_.Name = "Heart"
part_.Shape = Enum.PartType.Ball
part_.Size = Vector3.new(8, 8, 8)
part_.CFrame = CFrame.new(Vector3.new(0, 6, 0))

local function _12()
	part_.Color = heart_color(heart)
end

rivet_follow(part_, _12, rivet_shows[2])
part_.Material = Enum.Material.Neon

local function _13()
	if heart > 0 then
		part_.Transparency = 0.1
	else
		part_.Transparency = 0.8
	end
end

rivet_follow(part_, _13, rivet_shows[2])
part_.Anchored = true

do
	do
		local _14 = Instance.new("PointLight")

		local function _15()
			_14.Color = heart_color(heart)
		end

		rivet_follow(_14, _15, rivet_shows[2])
		_14.Range = 30
		_14.Brightness = 2
		_14.Parent = part_
	end

	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 220, 0, 50)
	billboardgui.StudsOffset = Vector3.new(0, 7, 0)
	billboardgui.AlwaysOnTop = true

	do
		do
			local _16 = Instance.new("TextLabel")

			local function _17()
				_16.Text = `{short(heart)} / {400}`
			end

			rivet_follow(_16, _17, rivet_shows[2])
			_16.Size = UDim2.new(1, 0, 1, 0)
			_16.BackgroundTransparency = 1
			_16.TextColor3 = GOLD
			_16.TextStrokeTransparency = 0
			_16.TextScaled = true
			_16.Font = Enum.Font.BuilderSansBold
			_16.Parent = billboardgui
		end
	end

	billboardgui.Parent = part_
end

part_.Parent = workspace

do
	local _18 = Instance.new("Part")
	_18.Name = "Plinth"
	_18.Size = Vector3.new(12, 2, 12)
	_18.CFrame = CFrame.new(Vector3.new(0, 1, 0))
	_18.Color = STONE
	_18.Material = Enum.Material.Marble
	_18.Anchored = true
	_18.Parent = workspace
end

do
	local _19 = Instance.new("SpawnLocation")
	_19.Size = Vector3.new(8, 1, 8)
	_19.CFrame = CFrame.new(Vector3.new(0, 0.5, 24))
	_19.Anchored = true
	_19.Parent = workspace
end

for _, gate: vector in GATES do
	local side: vector = if gate.X == 0 then Vector3.new(1, 0, 0) else Vector3.new(0, 0, 1)

	for _, pillar: vector in {gate + side * 12, gate - side * 12} do
		do
			local _20 = Instance.new("Part")
			_20.Name = "Gate"
			_20.Size = Vector3.new(4, 16, 4)
			_20.CFrame = CFrame.new(pillar + Vector3.new(0, 8, 0))
			_20.Color = Color3.fromRGB(50, 46, 56)
			_20.Material = Enum.Material.Slate
			_20.Anchored = true
			_20.Parent = workspace
		end
	end
end

task.spawn(rivet_thread("`spawn` at main.rivet:79", function()
	run_rounds()
end))

rivet_saved_start({Hero})
return nil
