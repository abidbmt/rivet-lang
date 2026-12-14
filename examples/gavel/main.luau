--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1544 225 1553 0 1555 31 1556 32 1557 31 1559 35 1560 36 1561 37 1562 36 1563 38 1564 36 1565 39 1566 36 1567 40 1568 36 1569 41 1570 36 1571 42 1572 36 1573 43 1574 36 1575 44 1576 36 1577 45 1578 36 1579 46 1580 36 1581 47 1582 36 1583 48 1584 36 1585 35 1587 53 1588 54 1589 55 1590 54 1591 56 1592 54 1593 57 1594 54 1595 58 1596 54 1597 59 1598 54 1599 60 1600 54 1601 61 1602 54 1603 62 1604 54 1605 63 1606 54 1607 64 1608 54 1609 65 1610 54 1611 66 1612 54 1613 53 1615 70 1616 71 1617 72 1618 71 1620 76 1621 77 1624 78 1625 77 1626 79 1627 77 1628 80 1629 77 1630 76 1632 85 1633 86 1635 88 1636 89 1638 91 1639 92 1643 96 1644 92 1646 100 1647 101 1648 100 1650 105 1651 106 1652 105 1654 111 1655 112 1656 111 1658 115 1659 116 1661 118 1662 119 1665 122 1666 119 1668 125 1669 126 1670 125 1672 178 1673 179 1674 180 1675 181 1676 182 1677 183 1678 184 1679 185 1680 186 1681 187 1683 189 1684 190 1687 191 1688 190 1689 192 1690 190 1691 193 1692 190 1693 189 1695 197 1696 198 1697 199 1698 198 1699 200 1700 198 1701 201 1702 198 1703 197 1705 206 1706 207 1707 208 1713 207 1714 209 1720 207 1721 210 1728 207 1729 211 1735 207 1736 212 1741 207 1742 213 1748 207 1749 214 1755 207 1756 215 1762 207 1763 216 1768 207 1769 217 1775 207 1776 218 1781 207 1782 219 1788 207 1789 206 1791 247 1792 248 1796 249 1808 250 1821 248 1824 255 1825 256 1831 258 1832 259 1833 260 1836 263 1839 264 1843 265 1845 266 1847 267 1848 268 1849 269 1850 270 1851 269 1853 274 1854 275 1855 276 1856 277 1858 279 1859 280 1862 281 1871 323 1873 324 1875 325 1877 327 1878 329 1879 330 1881 333 1882 334 1884 335 1887 337 1888 338 1893 343 1894 344 1895 345 1898 348 1899 349 1902 352 1904 354 1905 355 1908 358 1909 359 1910 358 1912 362 1913 364 1914 365 1917 368 1923 370 1926 371 1929 372 1933 363 1948 377 1949 378 1950 379 1953 382 1957 383 1958 384 1961 387 1965 391 1966 392 1967 393 1969 395 1970 396 1971 397 1976 398 1980 399 1984 403 1985 399 1987 406 1988 407 1990 409 1991 410 1992 411 1995 414 2001 415 2002 417 2005 418 2008 421 2012 428 2016 431 2017 432 2020 435 2021 436 2024 440 2025 441 2026 442 2029 445 2031 447 2032 448 2034 449 2037 450 2038 451 2041 448 2043 455 2046 456 2049 458 2053 461 2056 463 2057 464 2061 467 2064 470 2065 471 2067 472 2068 473 2071 477 2072 478 2073 479 2074 480 2075 481 2076 482 2077 484 2082 485 2084 486 2085 487 2086 488 2087 489 2088 490 2089 491 2090 492 2091 485 2095 484 2096 496 2098 498 2099 499 2102 502 2103 499 2105 506 2106 507 2108 509 2109 510 2110 511 2111 512 2114 515 2115 516 2119 521 2120 522 2121 523 2122 524 2123 525 2125 526 2126 527 2129 530 2130 531 2131 532 2133 534 2134 535 2135 536 2138 539 2139 540 2140 541 2141 542 2146 634 2147 635 2153 636 2154 637 2155 638 2156 639 2157 641 2161 642 2163 643 2164 644 2165 645 2166 646 2167 647 2168 648 2169 642 2172 651 2174 652 2175 653 2176 654 2177 655 2178 656 2179 657 2180 651 2183 660 2185 661 2186 662 2187 663 2188 664 2189 665 2190 666 2191 660 2194 669 2196 670 2197 671 2198 672 2199 673 2200 674 2201 675 2202 669 2205 678 2207 679 2208 680 2209 681 2210 682 2211 683 2212 684 2213 678 2216 687 2218 688 2219 689 2220 690 2221 691 2222 692 2223 693 2224 687 2227 696 2229 697 2230 698 2231 699 2232 700 2233 701 2234 702 2235 696 2238 705 2242 706 2243 707 2244 708 2245 709 2246 710 2247 711 2248 705 2251 714 2253 715 2254 716 2255 717 2256 718 2257 719 2258 720 2259 714 2262 723 2264 724 2265 725 2266 726 2267 727 2268 728 2269 729 2270 723 2273 732 2275 733 2276 734 2277 735 2278 736 2279 737 2280 738 2281 739 2282 732 2285 742 2286 743 2287 744 2288 745 2289 746 2290 747 2291 748 2293 749 2294 750 2305 742 2307 753 2309 754 2310 755 2311 756 2312 757 2313 758 2314 759 2315 753 2319 641 2321 763 2322 764 2323 765 2324 766 2327 769 2331 773 2332 774 2333 775 2334 776 2335 777 2336 778 2337 779 2338 780 2340 782 2341 783 2350 774 2353 787 2354 788 2355 789 2356 790 2357 791 2358 792 2359 793 2360 794 2361 795 2362 796 2363 799 2364 787 2366 802 2367 803 2371 804 2373 805 2374 806 2375 807 2376 808 2377 809 2378 810 2379 804 2382 813 2384 814 2385 815 2386 816 2387 817 2388 818 2389 819 2390 813 2393 822 2395 823 2396 824 2397 825 2398 826 2399 827 2400 828 2401 822 2405 803 2408 1055 2409 1056 2410 1057 2411 0", {"rules.rivet", 0, "look.rivet", 175, "collector.rivet", 221, "auction.rivet", 286, "hall.rivet", 628, "screen.rivet", 831, "main.rivet", 1050}, debug.info(1, "l") - 16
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

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local rivet_err = table.freeze({})

local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err

	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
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
	false,
	false,
	false,
	false,
	rivet_set(), -- Collector.coins
	rivet_set(), -- Collector.owned
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- the entries of every [Curio: int]
}

local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Open = table.freeze({"Open"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_bid = Instance.new("RemoteEvent")
remote_bid.Name = "bid"
remote_bid.Parent = rivet_remotes
local remote_synced_lot = Instance.new("RemoteEvent")
remote_synced_lot.Name = "synced_lot"
remote_synced_lot.Parent = rivet_remotes
local remote_synced_sales = Instance.new("RemoteEvent")
remote_synced_sales.Name = "synced_sales"
remote_synced_sales.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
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

local remote_bid_limit = rivet_limit(4)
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

	local cases_Curio = {Teacup = 0, Pocketwatch = 1, Snowglobe = 2, Compass = 3, MusicBox = 4, Telescope = 5, Hourglass = 6, Globe = 7, Lantern = 8, Astrolabe = 9, Crown = 10, DragonEgg = 11}
	local names_Curio = {"Teacup", "Pocketwatch", "Snowglobe", "Compass", "MusicBox", "Telescope", "Hourglass", "Globe", "Lantern", "Astrolabe", "Crown", "DragonEgg"}
	local names_Stage = {"Waiting", "Open", "Sold", "Unsold"}

	function rivet_unpack.bid(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function rivet_pack.synced_lot(a1)
		local at = 0
		at = int(at, a1.number)
		buffer.writeu8(out, at, cases_Curio[a1.curio])
		at += 1
		local c1 = a1.stage[1]

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, if c1 == "Waiting" then 0 elseif c1 == "Open" then 1 elseif c1 == "Sold" then 2 else 3)
		at += 1

		if c1 == "Sold" then
			at = str(at, a1.stage[2])

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, a1.stage[3])
		end

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a1.bid)

		if at + 1 > room then
			grow(at + 1)
		end

		if a1.leader == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.leader)
		end

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a1.seconds)
		return taken(at)
	end

	@native function rivet_pack.synced_sales(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]

			if at + 17 > room then
				grow(at + 17)
			end

			at = int(at, v3.number)
			buffer.writeu8(out, at, cases_Curio[v3.curio])
			at += 1

			if at + 1 > room then
				grow(at + 1)
			end

			if v3.to == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, v3.to)
			end

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.price)
		end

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

			at = int(at, v3.worth)
			at = int(at, v3.count)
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

local Collector = rivet_saved("Collector", function()
	return {coins = 200, owned = {}, bought = 0, paid = 0}
end, {
	{"coins", "int", nil},
	{"owned", {key = {cases = {Teacup = true, Pocketwatch = true, Snowglobe = true, Compass = true, MusicBox = true, Telescope = true, Hourglass = true, Globe = true, Lantern = true, Astrolabe = true, Crown = true, DragonEgg = true}}, map = "int"}, nil},
	{"bought", "int", nil},
	{"paid", "int", nil},
}, rivet_dirty)

local chair

local function curios()
	return {"Teacup", "Pocketwatch", "Snowglobe", "Compass", "MusicBox", "Telescope", "Hourglass", "Globe", "Lantern", "Astrolabe", "Crown", "DragonEgg"}
end

local function curio_name(curio: string)
	if curio == "Teacup" then
		return "Porcelain teacup"
	elseif curio == "Pocketwatch" then
		return "Brass pocketwatch"
	elseif curio == "Snowglobe" then
		return "Snowglobe"
	elseif curio == "Compass" then
		return "Ship's compass"
	elseif curio == "MusicBox" then
		return "Music box"
	elseif curio == "Telescope" then
		return "Telescope"
	elseif curio == "Hourglass" then
		return "Hourglass"
	elseif curio == "Globe" then
		return "Old globe"
	elseif curio == "Lantern" then
		return "Storm lantern"
	elseif curio == "Astrolabe" then
		return "Astrolabe"
	elseif curio == "Crown" then
		return "Jewelled crown"
	else
		return "Dragon egg"
	end
end

@native local function worth(curio: string)
	if curio == "Teacup" then
		return 40
	elseif curio == "Pocketwatch" then
		return 60
	elseif curio == "Snowglobe" then
		return 80
	elseif curio == "Compass" then
		return 90
	elseif curio == "MusicBox" then
		return 140
	elseif curio == "Telescope" then
		return 180
	elseif curio == "Hourglass" then
		return 220
	elseif curio == "Globe" then
		return 260
	elseif curio == "Lantern" then
		return 320
	elseif curio == "Astrolabe" then
		return 500
	elseif curio == "Crown" then
		return 700
	else
		return 1000
	end
end

local function rarity(curio: string)
	local w: number = worth(curio)
	return if w >= 500 then "Legendary" else if w >= 140 then "Rare" else "Common"
end

@native local function weight(curio: string)
	local _1 = rarity(curio)

	if _1 == "Common" then
		return 14
	elseif _1 == "Rare" then
		return 7
	else
		return 3
	end
end

@native local function pick(roll: number)
	local left: number = roll

	for _, curio: string in curios() do
		left = left - weight(curio)

		if left <= 0 then
			return curio
		end
	end

	return "DragonEgg"
end

local function opening(curio: string)
	return worth(curio) // 40 * 10
end

local function next_bid(bid_: number, curio: string, raise: number)
	return math.max(bid_, opening(curio) - 10) + raise
end

local function marrow_bids(bid_: number, leads: boolean, limit: number, curio: string, seconds: number, roll: number)
	return not leads and next_bid(bid_, curio, 10) <= limit and (roll <= 45 or seconds <= 3)
end

@native local function collection_worth(owned: {any})
	local total: number = 0

	for curio: string, count: number in owned do
		total = total + worth(curio) * count
	end

	return total
end

local function title(total: number)
	return if total >= 5000 then "Curator" else if total >= 1500 then "Connoisseur" else if total >= 300 then "Collector" else "Browser"
end

local FLOOR: Color3 = Color3.fromRGB(110, 70, 48)
local WALL: Color3 = Color3.fromRGB(196, 178, 150)
local VELVET: Color3 = Color3.fromRGB(130, 28, 40)
local OAK: Color3 = Color3.fromRGB(120, 82, 52)
local BRASS: Color3 = Color3.fromRGB(214, 170, 70)
local PANEL: Color3 = Color3.fromRGB(28, 24, 26)
local LIGHT: Color3 = Color3.fromRGB(244, 236, 220)
local GOLD: Color3 = Color3.fromRGB(250, 210, 100)
local GREEN: Color3 = Color3.fromRGB(70, 150, 80)
local DIM: Color3 = Color3.fromRGB(150, 140, 130)

local function rarity_color(curio: string)
	local _2 = rarity(curio)

	if _2 == "Common" then
		return LIGHT
	elseif _2 == "Rare" then
		return Color3.fromRGB(110, 170, 255)
	else
		return Color3.fromRGB(255, 150, 60)
	end
end

local function rarity_name(r: string)
	if r == "Common" then
		return "Common"
	elseif r == "Rare" then
		return "Rare"
	else
		return "Legendary"
	end
end

local function curio_part(curio: string)
	if curio == "Teacup" then
		local _3 = Instance.new("Part")
		_3.Shape = Enum.PartType.Cylinder
		_3.Size = Vector3.new(1.2, 1.6, 1.6)
		_3.Color = Color3.fromRGB(245, 245, 250)
		_3.Material = Enum.Material.SmoothPlastic
		return _3
	elseif curio == "Pocketwatch" then
		local _4 = Instance.new("Part")
		_4.Shape = Enum.PartType.Cylinder
		_4.Size = Vector3.new(0.4, 2, 2)
		_4.Color = BRASS
		_4.Material = Enum.Material.Metal
		return _4
	elseif curio == "Snowglobe" then
		local _5 = Instance.new("Part")
		_5.Shape = Enum.PartType.Ball
		_5.Size = Vector3.new(2.2, 2.2, 2.2)
		_5.Color = Color3.fromRGB(200, 230, 255)
		_5.Material = Enum.Material.Glass
		_5.Transparency = 0.3
		return _5
	elseif curio == "Compass" then
		local _6 = Instance.new("Part")
		_6.Shape = Enum.PartType.Cylinder
		_6.Size = Vector3.new(0.6, 2.4, 2.4)
		_6.Color = Color3.fromRGB(150, 110, 60)
		_6.Material = Enum.Material.Wood
		return _6
	elseif curio == "MusicBox" then
		local _7 = Instance.new("Part")
		_7.Size = Vector3.new(2.6, 1.6, 1.8)
		_7.Color = Color3.fromRGB(150, 60, 70)
		_7.Material = Enum.Material.Wood
		return _7
	elseif curio == "Telescope" then
		local _8 = Instance.new("Part")
		_8.Shape = Enum.PartType.Cylinder
		_8.Size = Vector3.new(4, 0.9, 0.9)
		_8.Color = BRASS
		_8.Material = Enum.Material.Metal
		return _8
	elseif curio == "Hourglass" then
		local _9 = Instance.new("Part")
		_9.Size = Vector3.new(1.4, 2.8, 1.4)
		_9.Color = Color3.fromRGB(230, 200, 130)
		_9.Material = Enum.Material.Glass
		_9.Transparency = 0.2
		return _9
	elseif curio == "Globe" then
		local _10 = Instance.new("Part")
		_10.Shape = Enum.PartType.Ball
		_10.Size = Vector3.new(2.6, 2.6, 2.6)
		_10.Color = Color3.fromRGB(70, 120, 190)
		_10.Material = Enum.Material.SmoothPlastic
		return _10
	elseif curio == "Lantern" then
		local _11 = Instance.new("Part")
		_11.Size = Vector3.new(1.4, 2.4, 1.4)
		_11.Color = Color3.fromRGB(255, 200, 90)
		_11.Material = Enum.Material.Neon
		return _11
	elseif curio == "Astrolabe" then
		local _12 = Instance.new("Part")
		_12.Shape = Enum.PartType.Cylinder
		_12.Size = Vector3.new(0.5, 3, 3)
		_12.Color = GOLD
		_12.Material = Enum.Material.Foil
		return _12
	elseif curio == "Crown" then
		local _13 = Instance.new("Part")
		_13.Size = Vector3.new(2.4, 1.4, 2.4)
		_13.Color = GOLD
		_13.Material = Enum.Material.Foil
		return _13
	else
		local _14 = Instance.new("Part")
		_14.Shape = Enum.PartType.Ball
		_14.Size = Vector3.new(2.4, 3.2, 2.4)
		_14.Color = Color3.fromRGB(120, 230, 140)
		_14.Material = Enum.Material.Neon
		return _14
	end
end

Collector.loaded:Connect(rivet_thread("`on` at collector.rivet:26", function(player, collector: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _15 = Instance.new("IntValue")
			_15.Name = "Coins"

			local function _16()
				return collector.coins
			end

			rivet_follow(_15, "Value", _16, rivet_shows[5])
			_15.Parent = folder
		end

		do
			local _17 = Instance.new("IntValue")
			_17.Name = "Worth"

			local function _18()
				return collection_worth(collector.owned)
			end

			rivet_follow(_17, "Value", _18, rivet_shows[6], rivet_shows[13])
			_17.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local function pay(player, curio: string, price: number)
	local collector: {any} = Collector.saves[player]

	if collector == nil then
		return false
	end

	if collector.coins < price then
		remote_tell:FireClient(player, `You can't pay {price} coins any more`)
		return false
	end

	collector.coins -= price
	rivet_show(rivet_shows[5])
	rivet_dirty(Collector, collector)
	local collector_owned: {any} = collector.owned
	collector_owned[curio] = (collector_owned[curio] or 0) + 1
	rivet_show(rivet_shows[13])
	rivet_dirty(Collector, collector)
	collector.bought += 1
	rivet_dirty(Collector, collector)
	collector.paid += price
	rivet_dirty(Collector, collector)
	local gain: number = worth(curio) - price
	local deal: string = if gain > 0 then `{gain} under its worth` else if gain < 0 then `{-gain} over its worth` else "at its worth"
	remote_tell:FireClient(player, `The {curio_name(curio)} is yours for {price}, {deal}`)
	return true
end

local function pay_allowances()
	task.spawn(rivet_thread("`spawn` at collector.rivet:54", @native function()
		while true do
			task.wait(10)

			for _, player in Players:GetPlayers() do
				local collector: {any}? = Collector.saves[player]

				if collector ~= nil then
					collector.coins += 10
					rivet_show(rivet_shows[5])
					rivet_dirty(Collector, collector)
				end
			end
		end
	end))
end

local lot: {any} = {number = 0, curio = "Teacup", stage = Stage_Waiting, bid = 0, leader = nil, seconds = 0}
rivet_syncs[1] = rivet_sync(function() return lot end, function(v) remote_synced_lot:FireAllClients(rivet_pack.synced_lot(v)) end, function(p, v) remote_synced_lot:FireClient(p, rivet_pack.synced_lot(v)) end)
local sales: {any} = {}
rivet_syncs[2] = rivet_sync(function() return sales end, function(v) remote_synced_sales:FireAllClients(rivet_pack.synced_sales(v)) end, function(p, v) remote_synced_sales:FireClient(p, rivet_pack.synced_sales(v)) end)
local board: {any} = {}
rivet_syncs[3] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)
local PLINTH: vector = Vector3.new(0, 5.5, -24)
local leading = nil
local marrow_limit: number = 0

local function place(name: string, price: number)
	lot.bid = price
	rivet_synced(1)
	lot.leader = name
	rivet_synced(1)

	if lot.seconds < 5 then
		lot.seconds = 5
		rivet_synced(1)
	end
end

@native local function take_bid(name: string, coins: number, raise: number)
	if lot.stage ~= Stage_Open then
		return {rivet_err, "Wait for the next lot"}
	end

	if lot.leader == name then
		return {rivet_err, `You lead already, at {lot.bid}`}
	end

	local price: number = next_bid(lot.bid, lot.curio, raise)

	if price > coins then
		return {rivet_err, `That bid is {price}, and you have {coins} coins`}
	end

	place(name, price)
	return price
end

local function bid(player, raise: number)
	if raise ~= 10 and raise ~= 50 and raise ~= 100 then
		return
	end

	local collector: {any} = Collector.saves[player]

	if collector == nil then
		return
	end

	local _19 = take_bid(player.DisplayName, collector.coins, raise)

	if type(_19) ~= "table" then
		leading = player
	else
		local why = _19[2]
		remote_tell:FireClient(player, why)
	end
end

remote_bid.OnServerEvent:Connect(rivet_thread("remote `bid`", function(player, ...)
	if not remote_bid_limit(player) then
		return
	end

	local rivet_ok, raise = rivet_unpack.bid(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "bid", "v", raise)
	bid(player, raise)
end, true))

@native local function tick()
	if lot.stage ~= Stage_Open then
		return
	end

	local lot_bid: number = lot.bid
	local lot_curio_: string = lot.curio

	if marrow_bids(lot_bid, lot.leader == "Old Marrow", marrow_limit, lot_curio_, lot.seconds, math.random(1, 100)) then
		place("Old Marrow", next_bid(lot_bid, lot_curio_, 10))
		leading = nil
	end

	lot.seconds -= 1
	rivet_synced(1)
end

@native local function ranked(rows: {any})
	for i = 2, #rows do
		local j: number = i

		while j > 1 and (rows[j - 1] or rivet_past_end(rows, j - 1)).worth < (rows[j] or rivet_past_end(rows, j)).worth do
			local held: {any} = rows[j] or rivet_past_end(rows, j)
			local _20 = j
			local _21 = rows[j - 1] or rivet_past_end(rows, j - 1)
			if rows[_20] == nil then rivet_past_end(rows, _20) end
			rows[_20] = _21
			rivet_synced(3)
			local _22 = j - 1
			if rows[_22] == nil then rivet_past_end(rows, _22) end
			rows[_22] = held
			rivet_synced(3)
			j -= 1
		end
	end

	return rows
end

@native local function refresh_board(gone)
	local rows: {any} = {}

	for _, player in Players:GetPlayers() do
		if player == gone then
			continue
		end

		local collector: {any} = Collector.saves[player]

		if collector == nil then
			continue
		end

		local count: number = 0
		local collector_owned_: {any} = collector.owned

		for _, n: number in collector_owned_ do
			count += n
		end

		table.insert(rows, {name = player.DisplayName, worth = collection_worth(collector_owned_), count = count})
		rivet_synced(3)
	end

	board = ranked(rows)
	rivet_synced(3)
end

Collector.loaded:Connect(rivet_thread("`on` at auction.rivet:145", function(player, collector: {any})
	refresh_board(nil)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at auction.rivet:149", function(player)
	refresh_board(player)
end, true))

local function hammer()
	if lot.stage ~= Stage_Open then
		return
	end

	local to: string? = nil

	if lot.leader == "Old Marrow" then
		to = "Old Marrow"
	else
		local who = leading

		if who ~= nil then
			if pay(who, lot.curio, lot.bid) then
				to = who.DisplayName
			end
		end
	end

	local name: string? = to

	if name ~= nil then
		lot.stage = {"Sold", name, lot.bid}
		rivet_synced(1)
	else
		lot.stage = Stage_Unsold
		rivet_synced(1)
	end

	table.insert(sales, {number = lot.number, curio = lot.curio, to = to, price = lot.bid})
	rivet_synced(2)

	if #sales > 6 then
		rivet_list_remove(sales, 1)
		rivet_synced(2)
	end

	refresh_board(nil)
end

local function open_lot(curio: string)
	lot = {number = lot.number + 1, curio = curio, stage = Stage_Open, seconds = 15, bid = 0, leader = nil}
	rivet_synced(1)
	leading = nil
	marrow_limit = worth(curio) * math.random(55, 115) // 100
end

local function show_curio(curio: string, hall)
	local shown = curio_part(curio)
	shown.Name = "Lot"
	shown.Anchored = true
	shown.CanCollide = false
	shown.CFrame = CFrame.new(PLINTH + Vector3.new(0, shown.Size.Y / 2, 0))
	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 240, 0, 40)
	billboardgui.StudsOffset = Vector3.new(0, 3, 0)

	do
		do
			local _23 = Instance.new("TextLabel")
			_23.Text = curio_name(curio)
			_23.Size = UDim2.new(1, 0, 1, 0)
			_23.BackgroundTransparency = 1
			_23.TextColor3 = rarity_color(curio)
			_23.TextStrokeTransparency = 0.3
			_23.TextScaled = true
			_23.Font = Enum.Font.Fantasy
			_23.Parent = billboardgui
		end
	end

	billboardgui.Parent = shown
	shown.Parent = hall

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at auction.rivet:212", @native function(dt: number)
		shown.CFrame *= CFrame.Angles(0, dt * 0.8, 0)
	end, true)), shown)

	return shown
end

local function strike(gavel)
	local up: CFrame = gavel.CFrame

	task.spawn(rivet_thread("`spawn` at auction.rivet:223", @native function()
		for step = 1, 4 do
			gavel.CFrame = up * CFrame.Angles(0, 0, math.rad(-step * 12))
			task.wait(0.03)
		end

		task.wait(0.15)
		gavel.CFrame = up
	end))
end

local function run_auction(hall, gavel)
	task.spawn(rivet_thread("`spawn` at auction.rivet:236", @native function()
		while true do
			if #Players:GetPlayers() == 0 then
				lot.stage = Stage_Waiting
				rivet_synced(1)
				task.wait(1)
				continue
			end

			local curio: string = pick(math.random(1, 100))
			open_lot(curio)
			local shown = show_curio(curio, hall)

			while lot.seconds > 0 and lot.stage == Stage_Open do
				task.wait(1)
				tick()
			end

			hammer()
			strike(gavel)
			task.wait(5)
			shown:Destroy()
		end
	end))
end

@native local function build_hall()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 19
	Lighting.Brightness = 1.2
	Lighting.Ambient = Color3.fromRGB(90, 70, 60)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 90, 80)
	local hall = Instance.new("Folder")
	hall.Name = "Hall"

	do
		do
			local _24 = Instance.new("Part")
			_24.Name = "Floor"
			_24.Size = Vector3.new(90, 2, 90)
			_24.CFrame = CFrame.new(0, -1, 0)
			_24.Color = FLOOR
			_24.Material = Enum.Material.WoodPlanks
			_24.Anchored = true
			_24.Parent = hall
		end

		do
			local _25 = Instance.new("Part")
			_25.Name = "Back"
			_25.Size = Vector3.new(90, 30, 2)
			_25.CFrame = CFrame.new(0, 15, -45)
			_25.Color = WALL
			_25.Material = Enum.Material.Plaster
			_25.Anchored = true
			_25.Parent = hall
		end

		do
			local _26 = Instance.new("Part")
			_26.Name = "Front"
			_26.Size = Vector3.new(90, 30, 2)
			_26.CFrame = CFrame.new(0, 15, 45)
			_26.Color = WALL
			_26.Material = Enum.Material.Plaster
			_26.Anchored = true
			_26.Parent = hall
		end

		do
			local _27 = Instance.new("Part")
			_27.Name = "Left"
			_27.Size = Vector3.new(2, 30, 90)
			_27.CFrame = CFrame.new(-45, 15, 0)
			_27.Color = WALL
			_27.Material = Enum.Material.Plaster
			_27.Anchored = true
			_27.Parent = hall
		end

		do
			local _28 = Instance.new("Part")
			_28.Name = "Right"
			_28.Size = Vector3.new(2, 30, 90)
			_28.CFrame = CFrame.new(45, 15, 0)
			_28.Color = WALL
			_28.Material = Enum.Material.Plaster
			_28.Anchored = true
			_28.Parent = hall
		end

		do
			local _29 = Instance.new("Part")
			_29.Name = "Stage"
			_29.Size = Vector3.new(40, 2, 16)
			_29.CFrame = CFrame.new(0, 1, -34)
			_29.Color = OAK
			_29.Material = Enum.Material.WoodPlanks
			_29.Anchored = true
			_29.Parent = hall
		end

		do
			local _30 = Instance.new("Part")
			_30.Name = "Curtain"
			_30.Size = Vector3.new(40, 26, 1)
			_30.CFrame = CFrame.new(0, 15, -43.5)
			_30.Color = VELVET
			_30.Material = Enum.Material.Fabric
			_30.Anchored = true
			_30.Parent = hall
		end

		local PLINTH_Y: number = PLINTH.Y

		do
			local _31 = Instance.new("Part")
			_31.Name = "Plinth"
			_31.Size = Vector3.new(4, PLINTH_Y - 2, 4)
			_31.CFrame = CFrame.new(PLINTH.X, (PLINTH_Y + 2) / 2, PLINTH.Z)
			_31.Color = VELVET
			_31.Material = Enum.Material.Fabric
			_31.Anchored = true
			_31.Parent = hall
		end

		do
			local _32 = Instance.new("Part")
			_32.Name = "Rim"
			_32.Size = Vector3.new(4.6, 0.3, 4.6)
			_32.CFrame = CFrame.new(PLINTH - Vector3.new(0, 0.15, 0))
			_32.Color = BRASS
			_32.Material = Enum.Material.Metal
			_32.Anchored = true
			_32.Parent = hall
		end

		do
			local _33 = Instance.new("Part")
			_33.Name = "Lectern"
			_33.Size = Vector3.new(4, 4, 2.5)
			_33.CFrame = CFrame.new(10, 4, -32)
			_33.Color = OAK
			_33.Material = Enum.Material.Wood
			_33.Anchored = true
			_33.Parent = hall
		end

		do
			local _34 = Instance.new("Part")
			_34.Name = "Block"
			_34.Shape = Enum.PartType.Cylinder
			_34.Size = Vector3.new(0.4, 1.6, 1.6)
			_34.CFrame = CFrame.new(10, 6.2, -32) * CFrame.Angles(0, 0, math.rad(90))
			_34.Color = FLOOR
			_34.Material = Enum.Material.Wood
			_34.Anchored = true
			_34.Parent = hall
		end

		local part = Instance.new("Part")
		part.Name = "Light"
		part.Size = Vector3.new(1, 1, 1)
		part.CFrame = CFrame.new(0, 20, -24)
		part.Transparency = 1
		part.Anchored = true
		part.CanCollide = false

		do
			do
				local _35 = Instance.new("SpotLight")
				_35.Color = GOLD
				_35.Brightness = 6
				_35.Range = 30
				_35.Angle = 40
				_35.Face = Enum.NormalId.Bottom
				_35.Parent = part
			end
		end

		part.Parent = hall

		do
			local _36 = Instance.new("SpawnLocation")
			_36.Size = Vector3.new(8, 1, 8)
			_36.CFrame = CFrame.new(0, 0.5, 30)
			_36.Color = OAK
			_36.Material = Enum.Material.WoodPlanks
			_36.Anchored = true
			_36.Neutral = true
			_36.Parent = hall
		end
	end

	hall.Parent = workspace

	for row = 0, 3 do
		for seat = 0, 7 do
			if seat == 3 or seat == 4 then
				continue
			end

			chair(Vector3.new(-21 + seat * 6, 0, -8 + row * 7), hall)
		end
	end

	for _, x: number in {-30, 30} do
		local part_ = Instance.new("Part")
		part_.Name = "Lamp"
		part_.Size = Vector3.new(1, 1, 1)
		part_.CFrame = CFrame.new(x, 18, 0)
		part_.Color = GOLD
		part_.Material = Enum.Material.Neon
		part_.Anchored = true

		do
			do
				local _37 = Instance.new("PointLight")
				_37.Color = GOLD
				_37.Brightness = 2
				_37.Range = 40
				_37.Parent = part_
			end
		end

		part_.Parent = hall
	end

	local gavel = Instance.new("Part")
	gavel.Name = "Gavel"
	gavel.Shape = Enum.PartType.Cylinder
	gavel.Size = Vector3.new(1.6, 0.8, 0.8)
	gavel.CFrame = CFrame.new(10, 7.2, -32)
	gavel.Color = OAK
	gavel.Material = Enum.Material.Wood
	gavel.Anchored = true
	gavel.CanCollide = false
	gavel.Parent = hall
	return hall, gavel
end

@native function chair(at: vector, hall)
	local model = Instance.new("Model")
	model.Name = "Chair"

	do
		do
			local _38 = Instance.new("Part")
			_38.Name = "Seat"
			_38.Size = Vector3.new(3, 0.6, 3)
			_38.CFrame = CFrame.new(at + Vector3.new(0, 1.6, 0))
			_38.Color = VELVET
			_38.Material = Enum.Material.Fabric
			_38.Anchored = true
			_38.Parent = model
		end

		do
			local _39 = Instance.new("Part")
			_39.Name = "Back"
			_39.Size = Vector3.new(3, 3, 0.5)
			_39.CFrame = CFrame.new(at + Vector3.new(0, 3.2, 1.3))
			_39.Color = VELVET
			_39.Material = Enum.Material.Fabric
			_39.Anchored = true
			_39.Parent = model
		end

		do
			local _40 = Instance.new("Part")
			_40.Name = "Legs"
			_40.Size = Vector3.new(2.6, 1.3, 2.6)
			_40.CFrame = CFrame.new(at + Vector3.new(0, 0.65, 0))
			_40.Color = OAK
			_40.Material = Enum.Material.Wood
			_40.Anchored = true
			_40.Parent = model
		end
	end

	model.Parent = hall
end

local hall, gavel = build_hall()
run_auction(hall, gavel)
pay_allowances()
rivet_saved_start({Collector})
return nil
