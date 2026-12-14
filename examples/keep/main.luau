--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1491 101 1501 0 1502 1 1503 2 1504 3 1505 4 1506 5 1507 6 1508 7 1509 8 1510 9 1512 12 1513 13 1514 12 1516 23 1517 24 1518 25 1519 26 1520 27 1521 28 1522 29 1523 30 1524 31 1525 32 1526 33 1527 34 1529 37 1530 38 1534 50 1535 51 1536 50 1538 54 1539 55 1540 56 1541 55 1542 57 1543 55 1544 58 1545 55 1546 54 1548 62 1549 63 1550 64 1551 63 1552 65 1553 63 1554 66 1555 63 1556 62 1558 70 1559 71 1560 70 1562 74 1563 75 1564 74 1566 78 1567 79 1568 78 1570 82 1571 83 1572 82 1574 87 1575 88 1578 89 1579 88 1580 90 1581 88 1582 91 1583 88 1585 94 1586 95 1589 98 1590 95 1592 109 1593 110 1594 109 1596 128 1597 130 1603 131 1604 132 1605 134 1608 135 1609 136 1612 139 1614 140 1616 141 1619 129 1634 144 1635 145 1639 146 1651 147 1664 145 1667 160 1668 161 1669 162 1670 161 1671 163 1672 161 1673 164 1674 161 1675 165 1676 161 1677 160 1679 170 1680 171 1681 172 1682 171 1683 173 1684 171 1685 174 1686 171 1687 175 1688 171 1689 170 1691 179 1692 180 1693 181 1694 180 1695 182 1696 180 1697 183 1698 180 1699 184 1700 180 1701 179 1703 188 1704 189 1705 190 1706 189 1707 191 1708 189 1709 192 1710 189 1711 193 1712 189 1713 188 1715 197 1716 198 1717 199 1718 198 1719 200 1720 198 1721 201 1722 198 1723 202 1724 198 1725 197 1727 206 1728 207 1729 208 1730 207 1731 209 1732 207 1733 210 1734 207 1735 211 1736 207 1737 206 1739 215 1740 216 1741 217 1742 216 1743 218 1744 216 1745 219 1746 216 1747 220 1748 216 1749 215 1751 227 1752 250 1753 251 1754 252 1756 254 1757 255 1758 256 1759 258 1760 259 1761 260 1762 261 1763 262 1764 263 1765 264 1766 265 1768 267 1769 268 1771 269 1772 270 1773 271 1774 272 1775 273 1776 274 1777 275 1778 276 1779 268 1783 258 1784 280 1787 283 1788 284 1791 285 1794 288 1797 290 1798 291 1801 294 1802 295 1808 296 1809 297 1811 298 1813 300 1816 301 1817 302 1819 304 1823 308 1824 309 1825 310 1828 313 1831 317 1832 318 1834 320 1835 321 1836 322 1839 325 1841 326 1843 328 1844 329 1846 330 1848 332 1849 333 1852 335 1853 336 1859 341 1860 342 1861 343 1865 347 1883 363 1885 365 1886 366 1889 369 1890 370 1893 371 1896 374 1897 375 1898 376 1899 375 1901 380 1902 381 1908 382 1909 381 1911 386 1912 387 1913 389 1914 390 1915 391 1916 392 1917 393 1918 394 1919 395 1920 396 1921 397 1923 400 1924 401 1928 416 1929 418 1935 419 1941 420 1942 421 1944 423 1945 424 1948 427 1949 428 1951 430 1952 431 1954 433 1955 434 1956 435 1960 439 1966 440 1967 442 1970 443 1973 446 1974 447 1975 448 1978 417 1991 452 1992 454 1998 455 2004 456 2005 457 2007 459 2008 460 2011 463 2012 464 2013 465 2014 466 2016 468 2017 469 2018 470 2023 453 2032 520 2033 521 2034 522 2036 524 2037 525 2038 524 2040 528 2041 529 2042 528 2044 533 2045 534 2047 536 2048 537 2051 540 2052 541 2053 542 2057 546 2058 547 2059 548 2063 552 2064 553 2067 556 2068 553 2070 559 2071 560 2072 561 2073 562 2076 565 2079 569 2080 570 2082 572 2083 573 2084 574 2087 577 2090 578 2092 580 2093 581 2094 582 2098 583 2101 584 2105 588 2106 589 2109 592 2110 589 2112 595 2113 596 2115 598 2116 599 2122 601 2123 602 2128 605 2129 606 2132 607 2134 608 2136 610 2140 614 2143 617 2144 618 2146 619 2148 621 2149 622 2150 623 2151 624 2153 626 2154 627 2155 628 2157 630 2158 631 2162 635 2163 636 2166 639 2167 640 2170 643 2171 644 2172 645 2176 649 2177 650 2178 651 2179 652 2182 655 2183 656 2184 657 2185 658 2187 660 2188 661 2191 664 2192 665 2193 666 2197 671 2199 673 2200 674 2201 675 2202 676 2204 678 2205 679 2206 680 2211 685 2212 686 2215 930 2216 931 2217 930 2219 935 2221 936 2222 937 2223 938 2224 939 2225 940 2226 941 2227 942 2228 935 2230 945 2231 946 2232 947 2233 948 2234 949 2236 950 2241 951 2243 952 2248 953 2250 955 2251 956 2264 958 2270 959 2273 960 2278 961 2279 962 2280 963 2281 964 2282 965 2283 966 2284 959 2288 958 2291 945 2293 971 2295 972 2296 973 2297 974 2298 975 2299 976 2300 977 2301 978 2302 971 2304 981 2306 982 2307 983 2308 984 2309 985 2310 981 2312 988 2313 989 2315 991 2316 992 2318 993 2319 994 2320 995 2321 996 2322 997 2323 998 2324 999 2325 992 2329 1004 2330 1005 2333 0", {"look.rivet", 0, "hero.rivet", 40, "monsters.rivet", 149, "powers.rivet", 348, "round.rivet", 473, "screen.rivet", 687, "main.rivet", 925}, debug.info(1, "l") - 15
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

	local names_Power = {"Bolt", "Nova", "Haste"}
	local cases_Stage = {Waiting = 0, Starting = 1, Fighting = 2, Resting = 3, Won = 4, Lost = 5}
	local names_Stage = {"Waiting", "Starting", "Fighting", "Resting", "Won", "Lost"}

	function rivet_unpack.buy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = names_Power[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		return true, a1
	end

	function rivet_pack.show_round(a1)
		local at = 2
		buffer.writeu8(out, at, cases_Stage[a1.stage])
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

local Hero = rivet_saved("Hero", function()
	return {coins = 0, levels = {}, best_wave = 0, wins = 0, kills = 0}
end, {
	{"coins", "int", nil},
	{"levels", {key = {cases = {Bolt = true, Nova = true, Haste = true}}, map = "int"}, nil},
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
	return {"Bolt", "Nova", "Haste"}
end

local function power_name(power: string)
	if power == "Bolt" then
		return "Bolt"
	elseif power == "Nova" then
		return "Nova"
	else
		return "Haste"
	end
end

local function power_says(power: string, level_: number)
	if power == "Bolt" then
		return `{bolt_damage(level_)} damage a click`
	elseif power == "Nova" then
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

@native local function price(power: string, level_: number)
	local p: number

	if power == "Bolt" then
		p = 20
	elseif power == "Nova" then
		p = 30
	else
		p = 25
	end

	for _ = 3, level_ do
		p = p * 3 // 2
	end

	return p
end

@native local function level(hero: {any}, power: string)
	return hero.levels[power] or 1
end

local function buy(player, power: string)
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

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player, ...)
	if not remote_buy_limit(player) then
		return
	end

	local rivet_ok, power = rivet_unpack.buy(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "buy", "e", power)
	buy(player, power)
end, true))

Hero.loaded:Connect(rivet_thread("`on` at hero.rivet:104", function(player, hero: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _1 = Instance.new("IntValue")
			_1.Name = "Wins"

			local function _2()
				return hero.wins
			end

			rivet_follow(_1, "Value", _2, rivet_shows[10])
			_1.Parent = folder
		end

		do
			local _3 = Instance.new("IntValue")
			_3.Name = "Best wave"

			local function _4()
				return hero.best_wave
			end

			rivet_follow(_3, "Value", _4, rivet_shows[7])
			_3.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local function kind_name(kind: string)
	if kind == "Grunt" then
		return "Grunt"
	elseif kind == "Runner" then
		return "Runner"
	elseif kind == "Brute" then
		return "Brute"
	else
		return "Boss"
	end
end

local function speed(kind: string)
	if kind == "Grunt" then
		return 7
	elseif kind == "Runner" then
		return 13
	elseif kind == "Brute" then
		return 4.5
	else
		return 3
	end
end

local function toughness(kind: string)
	if kind == "Grunt" then
		return 30
	elseif kind == "Runner" then
		return 18
	elseif kind == "Brute" then
		return 120
	else
		return 900
	end
end

local function reward(kind: string)
	if kind == "Grunt" then
		return 3
	elseif kind == "Runner" then
		return 4
	elseif kind == "Brute" then
		return 10
	else
		return 60
	end
end

local function bite(kind: string)
	if kind == "Grunt" then
		return 4
	elseif kind == "Runner" then
		return 3
	elseif kind == "Brute" then
		return 12
	else
		return 40
	end
end

local function size(kind: string)
	if kind == "Grunt" then
		return Vector3.new(3, 4, 3)
	elseif kind == "Runner" then
		return Vector3.new(2, 3, 2)
	elseif kind == "Brute" then
		return Vector3.new(5, 6, 5)
	else
		return Vector3.new(9, 11, 9)
	end
end

local function color(kind: string)
	if kind == "Grunt" then
		return Color3.fromRGB(110, 160, 70)
	elseif kind == "Runner" then
		return Color3.fromRGB(220, 200, 60)
	elseif kind == "Brute" then
		return Color3.fromRGB(150, 70, 60)
	else
		return Color3.fromRGB(110, 40, 140)
	end
end

local GATES: {any} = {Vector3.new(0, 0, -76), Vector3.new(76, 0, 0), Vector3.new(0, 0, 76), Vector3.new(-76, 0, 0)}
local monsters: {any} = {}
local heart: number = 400
local scores: {any} = {}

@native local function spawn_monster(kind: string, gate: number)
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

	r.bolt = now + bolt_wait(level(hero, "Haste"))
	beam(hand, monster_position__)
	hurt(monster, bolt_damage(level(hero, "Bolt")), player)
end

remote_bolt.OnServerEvent:Connect(rivet_thread("remote `bolt`", function(player, at)
	if not remote_bolt_limit(player) then
		return
	end

	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end

	rivet_heard(player, "bolt", "v", at)
	bolt(player, at)
end, true))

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
	local radius: number = nova_radius(level(hero, "Nova"))
	flash(root.Position, EMBER, radius * 2)

	for _, monster: {any} in monsters do
		if vector.magnitude(monster.position - root.Position) <= radius then
			hurt(monster, nova_damage(level(hero, "Nova")), player)
		end
	end
end

remote_nova.OnServerEvent:Connect(rivet_thread("remote `nova`", function(player)
	if not remote_nova_limit(player) then
		return
	end

	rivet_heard(player, "nova", "")
	nova(player)
end, true))

local stage: string = "Waiting"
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
		table.insert(kinds, "Grunt")
	end

	if wave >= 3 then
		for _ = 1, wave do
			table.insert(kinds, "Runner")
		end
	end

	if wave >= 5 then
		for _ = 1, wave // 2 do
			table.insert(kinds, "Brute")
		end
	end

	if wave % 5 == 0 then
		table.insert(kinds, "Boss")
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
		(all[i] or rivet_past_end(all, i)).rank = i
	end

	return all
end

@native local function finish(won: boolean)
	stage = if won then "Won" else "Lost"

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
		stage = "Fighting"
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
			stage = "Resting"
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
		stage = "Waiting"
		wave = 0

		while #Players:GetPlayers() == 0 do
			task.wait(1)
		end

		stage = "Starting"
		count_down(15)
		play_round()
	end
end

local sent: {any} = {stage = "Waiting", wave = 0, heart = 0, left = 0, seconds = 0}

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
	return heart_color(heart)
end

rivet_follow(part_, "Color", _12, rivet_shows[2])
part_.Material = Enum.Material.Neon

local function _13()
	return if heart > 0 then 0.1 else 0.8
end

rivet_follow(part_, "Transparency", _13, rivet_shows[2])
part_.Anchored = true

do
	do
		local _14 = Instance.new("PointLight")

		local function _15()
			return heart_color(heart)
		end

		rivet_follow(_14, "Color", _15, rivet_shows[2])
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
				return `{short(heart)} / {400}`
			end

			rivet_follow(_16, "Text", _17, rivet_shows[2])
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
