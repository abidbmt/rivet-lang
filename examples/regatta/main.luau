--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1543 2 1551 0 1553 23 1554 24 1558 25 1570 26 1583 24 1586 29 1587 30 1588 31 1589 32 1590 33 1591 34 1592 35 1593 36 1594 37 1595 38 1597 41 1598 42 1599 41 1601 80 1602 81 1603 82 1604 81 1605 83 1606 81 1607 84 1608 81 1609 80 1611 88 1612 89 1613 90 1614 89 1615 91 1616 89 1617 92 1618 89 1619 88 1621 96 1622 97 1623 98 1624 97 1625 99 1626 97 1627 100 1628 97 1629 96 1631 105 1632 106 1633 107 1634 106 1635 108 1636 106 1637 109 1638 106 1639 105 1641 113 1642 114 1646 115 1647 114 1649 116 1650 114 1651 117 1652 114 1653 118 1654 114 1655 113 1657 122 1658 123 1662 124 1663 123 1665 125 1666 123 1667 126 1668 123 1669 127 1670 123 1671 122 1673 131 1674 132 1676 134 1677 135 1680 138 1681 135 1683 142 1684 143 1688 144 1691 147 1692 148 1695 149 1697 150 1702 155 1705 156 1706 157 1710 161 1712 163 1713 164 1716 167 1717 164 1719 172 1720 173 1721 175 1724 176 1728 177 1731 178 1736 183 1737 178 1739 187 1740 188 1741 189 1742 188 1743 190 1744 188 1745 191 1746 188 1747 192 1748 188 1749 187 1751 196 1752 197 1753 198 1754 197 1755 199 1756 197 1757 200 1758 197 1759 201 1760 197 1761 196 1763 206 1764 207 1766 209 1767 210 1770 213 1771 210 1773 216 1774 217 1775 216 1777 262 1778 263 1779 262 1781 267 1782 268 1783 267 1785 271 1786 272 1787 274 1791 275 1793 276 1794 277 1795 278 1796 279 1797 280 1798 281 1799 282 1800 275 1803 285 1805 286 1806 287 1807 288 1808 289 1809 290 1810 291 1811 285 1814 294 1816 295 1817 296 1818 297 1819 298 1820 299 1821 300 1822 294 1825 303 1827 304 1828 305 1829 306 1830 307 1831 308 1832 309 1833 303 1837 274 1839 313 1840 314 1841 315 1842 316 1845 319 1847 320 1848 321 1849 322 1850 323 1851 324 1852 325 1853 326 1854 327 1855 319 1858 331 1859 332 1861 333 1862 334 1863 335 1864 336 1865 337 1866 338 1867 339 1868 332 1871 343 1872 344 1873 345 1874 344 1875 346 1876 344 1877 347 1878 344 1879 343 1881 352 1882 353 1883 354 1885 356 1886 357 1887 358 1888 359 1889 360 1890 361 1891 362 1892 363 1894 365 1895 366 1901 367 1903 368 1904 369 1905 370 1906 371 1907 372 1908 373 1909 374 1910 367 1914 366 1917 356 1918 379 1919 382 1921 383 1923 385 1924 386 1925 387 1927 388 1928 389 1931 392 1932 393 1933 392 1935 396 1936 397 1937 398 1938 399 1939 400 1940 401 1941 402 1942 403 1943 404 1944 405 1945 398 1946 397 1948 409 1952 411 1953 412 1954 414 1955 421 1959 424 1960 425 1961 427 1962 434 1966 443 1967 444 1969 447 1970 448 1972 449 1982 481 1983 482 1984 483 1985 484 1987 488 2109 490 2115 492 2116 493 2117 494 2120 497 2121 498 2122 499 2123 500 2127 504 2128 505 2129 506 2132 509 2137 511 2140 512 2141 513 2142 514 2143 516 2144 524 2147 526 2151 489 2154 530 2155 531 2156 532 2162 533 2165 534 2168 536 2169 537 2174 540 2177 543 2178 544 2179 545 2180 544 2181 546 2182 544 2183 547 2184 544 2185 548 2186 544 2187 543 2189 553 2190 554 2191 555 2194 558 2195 559 2196 560 2199 563 2201 564 2203 566 2204 567 2205 568 2206 569 2211 574 2212 575 2213 576 2214 577 2218 581 2219 577 2221 585 2222 586 2223 587 2224 588 2225 589 2227 591 2228 592 2229 598 2232 601 2233 602 2236 605 2237 606 2238 607 2240 609 2241 610 2242 611 2245 614 2246 621 2247 622 2250 625 2252 627 2253 628 2254 629 2258 633 2259 634 2261 636 2262 637 2265 640 2270 647 2271 648 2272 647 2274 937 2275 938 2276 0", {"captain.rivet", 0, "look.rivet", 28, "rules.rivet", 49, "water.rivet", 254, "race.rivet", 452, "screen.rivet", 693, "main.rivet", 933}, debug.info(1, "l") - 15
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
	false,
	false,
	false,
	rivet_set(), -- Captain.coins
	false,
	rivet_set(), -- Captain.wins
}

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_show_stage = Instance.new("RemoteEvent")
remote_show_stage.Name = "show_stage"
remote_show_stage.Parent = rivet_remotes
local remote_launch = Instance.new("RemoteEvent")
remote_launch.Name = "launch"
remote_launch.Parent = rivet_remotes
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

local remote_launch_limit = rivet_limit(1)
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

	function rivet_pack.show_stage(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Entries" then 0 elseif c1 == "Racing" then 1 else 2)
		at += 1

		if c1 == "Entries" then
			if at + 48 > room then
				grow(at + 48)
			end

			at = int(at, a1[2])
			at = int(at, a1[3])
			at = int(at, a1[4])
		elseif c1 == "Racing" then
			if at + 64 > room then
				grow(at + 64)
			end

			at = int(at, a1[2])
			at = int(at, a1[3])
			at = int(at, a1[4])
			at = int(at, a1[5])
		elseif c1 == "Finished" then
			if at + 1 > room then
				grow(at + 1)
			end

			if a1[2] == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				at += 1
				at = str(at, a1[2])
			end

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, a1[3])
		end

		return taken(at)
	end

	@native function rivet_unpack.launch(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1

		do
			if at + 1 > len then
				return false
			end

			local v1
			local t2 = buffer.readu8(b, at)
			at += 1

			if t2 == 1 then
				local n4
				n4, at = readuint(b, at, len)

				if n4 == nil or n4 > 800 or at + n4 > len then
					return false
				end

				local v3 = buffer.readstring(b, at, n4)
				at += n4

				if (utf8.len(v3) or 201) > 200 then
					return false
				end

				v1 = v3
			elseif t2 ~= 0 then
				return false
			end

			if at + 1 > len then
				return false
			end

			local v5 = buffer.readu8(b, at)

			if v5 > 2 then
				return false
			end

			at += 1
			local n7
			n7, at = readuint(b, at, len)

			if n7 == nil or n7 > 200 or n7 > len - at then
				return false
			end

			local v6 = table.create(n7)

			for i8 = 1, n7 do
				if at + 1 > len then
					return false
				end

				local c10 = buffer.readu8(b, at)

				if c10 > 3 then
					return false
				end

				at += 1
				local v9

				if c10 == 0 then
					local v11
					v11, at = readint(b, at, len)

					if v11 == nil then
						return false
					end

					v9 = {"Sail", v11}
				elseif c10 == 1 then
					local v12
					v12, at = readint(b, at, len)

					if v12 == nil then
						return false
					end

					v9 = {"Oars", v12}
				elseif c10 == 2 then
					if at + 12 > len then
						return false
					end

					local v13 = Color3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))

					if (v13.R + v13.G + v13.B) * 0 ~= 0 then
						return false
					end

					v9 = {"Flag", v13}
					at += 12
				else
					v9 = {"Lantern"}
				end

				v6[i8] = v9
			end

			a1 = {name = v1, hull = v5, fittings = v6}
		end

		if at ~= len then
			return false
		end

		return true, a1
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

local Captain = rivet_saved("Captain", function()
	return {coins = 60, races = 0, wins = 0}
end, {
	{"coins", "int", nil},
	{"races", "int", nil},
	{"wins", "int", nil},
}, rivet_dirty)

local buoy, fit, place_name

Captain.loaded:Connect(rivet_thread("`on` at captain.rivet:23", function(player, captain: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _1 = Instance.new("IntValue")
			_1.Name = "Coins"

			local function _2()
				_1.Value = captain.coins
			end

			rivet_follow(_1, _2, rivet_shows[5])
			_1.Parent = folder
		end

		do
			local _3 = Instance.new("IntValue")
			_3.Name = "Wins"

			local function _4()
				_3.Value = captain.wins
			end

			rivet_follow(_3, _4, rivet_shows[7])
			_3.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local PANEL: Color3 = Color3.fromRGB(24, 34, 48)
local LIGHT: Color3 = Color3.fromRGB(236, 240, 244)
local GOLD: Color3 = Color3.fromRGB(246, 196, 84)
local GREY: Color3 = Color3.fromRGB(110, 118, 128)
local WATER: Color3 = Color3.fromRGB(52, 120, 170)
local SAND: Color3 = Color3.fromRGB(214, 196, 150)
local PLANK: Color3 = Color3.fromRGB(150, 110, 70)
local CANVAS: Color3 = Color3.fromRGB(244, 240, 228)
local BUOY: Color3 = Color3.fromRGB(230, 80, 60)
local PICKED: Color3 = Color3.fromRGB(90, 170, 120)

local function flag_colors()
	return {Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 120, 220), Color3.fromRGB(240, 200, 60), Color3.fromRGB(60, 180, 90), Color3.fromRGB(150, 70, 200)}
end

local function hull_name(hull: number)
	if hull == 0 then
		return "Raft"
	elseif hull == 1 then
		return "Sloop"
	else
		return "Clipper"
	end
end

local function slots(hull: number)
	if hull == 0 then
		return 3
	elseif hull == 1 then
		return 5
	else
		return 7
	end
end

local function hull_cost(hull: number)
	if hull == 0 then
		return 0
	elseif hull == 1 then
		return 20
	else
		return 60
	end
end

local function hull_speed(hull: number)
	if hull == 0 then
		return 2
	elseif hull == 1 then
		return 3
	else
		return 4
	end
end

@native local function fitting_name(fitting: {any})
	local _5 = fitting[1]

	if _5 == "Sail" then
		local height = fitting[2]
		return `Sail {height}`
	elseif _5 == "Oars" then
		local pairs = fitting[2]
		return `Oars {pairs}`
	elseif _5 == "Flag" then
		return "Flag"
	else
		return "Lantern"
	end
end

@native local function fitting_cost(fitting: {any})
	local _6 = fitting[1]

	if _6 == "Sail" then
		local height = fitting[2]
		return 8 * height
	elseif _6 == "Oars" then
		local pairs = fitting[2]
		return 12 * pairs
	elseif _6 == "Flag" then
		return 3
	else
		return 5
	end
end

@native local function cost(design: {any})
	local sum: number = hull_cost(design.hull)

	for _, fitting: {any} in design.fittings do
		sum = sum + fitting_cost(fitting)
	end

	return sum
end

@native local function check(design: {any}, coins: number)
	local design_fittings: {any} = design.fittings
	local design_hull: number = design.hull

	if #design_fittings > slots(design_hull) then
		return {rivet_err, `A {hull_name(design_hull)} holds {slots(design_hull)} fittings`}
	end

	for _, fitting: {any} in design_fittings do
		local _7 = fitting[1]

		if _7 == "Sail" and (fitting[2] < 1 or fitting[2] > 3) then
			return {rivet_err, `A sail is 1 to {3} high`}
		elseif _7 == "Oars" and (fitting[2] < 1 or fitting[2] > 3) then
			return {rivet_err, `A boat rows 1 to {3} pairs of oars`}
		else
		end
	end

	local name: string? = design.name

	if name ~= nil then
		if string.len(name) == 0 or utf8.len(name) > 20 then
			return {rivet_err, `A name is 1 to {20} letters`}
		end
	end

	local price: number = cost(design)

	if price > coins then
		return {rivet_err, `This boat costs {price} coins and you have {coins}`}
	end

	return price
end

@native local function speed(design: {any}, wind: number)
	local push: number = hull_speed(design.hull)
	local design_fittings_: {any} = design.fittings

	for _, fitting: {any} in design_fittings_ do
		local _8 = fitting[1]

		if _8 == "Sail" then
			local height = fitting[2]
			push += 1.5 * height * wind
		elseif _8 == "Oars" then
			local pairs = fitting[2]
			push += 2.5 * pairs
		else
		end
	end

	return push / (1 + 0.1 * #design_fittings_)
end

local function prize(place: number)
	if place == 1 then
		return 60
	elseif place == 2 then
		return 35
	elseif place == 3 then
		return 20
	else
		return 8
	end
end

local function wind_name(wind: number)
	if wind == 0 then
		return "Calm"
	elseif wind == 1 then
		return "Light wind"
	elseif wind == 2 then
		return "Fresh wind"
	else
		return "Gale"
	end
end

@native local function without_last(list: {any})
	local kept: {any} = {}

	for i = 1, #list - 1 do
		table.insert(kept, list[i] or rivet_past_end(list, i))
	end

	return kept
end

local function boat(hull: number, fittings: {any})
	return {name = nil, hull = hull, fittings = fittings}
end

@native local function lane_x(lane: number)
	return (lane - 4.5) * 11
end

local function spot(lane: number, along: number)
	return CFrame.new(lane_x(lane), 1.6, -120 + along)
end

@native local function build_lake()
	Lighting.ClockTime = 17.5
	local folder_ = Instance.new("Folder")
	folder_.Name = "Lake"

	do
		do
			local _9 = Instance.new("Part")
			_9.Name = "Water"
			_9.Size = Vector3.new(140, 1, 340)
			_9.CFrame = CFrame.new(0, 0.5, 0)
			_9.Color = WATER
			_9.Material = Enum.Material.SmoothPlastic
			_9.Transparency = 0.15
			_9.Anchored = true
			_9.Parent = folder_
		end

		do
			local _10 = Instance.new("Part")
			_10.Name = "Shore"
			_10.Size = Vector3.new(160, 1, 40)
			_10.CFrame = CFrame.new(0, 0.6, -154)
			_10.Color = SAND
			_10.Material = Enum.Material.Sand
			_10.Anchored = true
			_10.Parent = folder_
		end

		do
			local _11 = Instance.new("Part")
			_11.Name = "Dock"
			_11.Size = Vector3.new(94, 1, 8)
			_11.CFrame = CFrame.new(0, 1.2, -129)
			_11.Color = PLANK
			_11.Material = Enum.Material.WoodPlanks
			_11.Anchored = true
			_11.Parent = folder_
		end

		do
			local _12 = Instance.new("SpawnLocation")
			_12.Size = Vector3.new(10, 1, 6)
			_12.CFrame = CFrame.new(0, 1, -142)
			_12.Anchored = true
			_12.Neutral = true
			_12.Transparency = 1
			_12.CanCollide = false
			_12.Parent = folder_
		end
	end

	folder_.Parent = workspace

	for lane = 0, 8 do
		local x: number = lane_x(lane) + 5.5
		buoy(Vector3.new(x, 1, -110))
		buoy(Vector3.new(x, 1, 120))
	end

	do
		local _13 = Instance.new("Part")
		_13.Name = "Finish"
		_13.Size = Vector3.new(88, 0.2, 1)
		_13.CFrame = CFrame.new(0, 1.1, 120)
		_13.Color = GOLD
		_13.Material = Enum.Material.Neon
		_13.Anchored = true
		_13.CanCollide = false
		_13.Parent = workspace
	end
end

@native function buoy(at: vector)
	do
		local _14 = Instance.new("Part")
		_14.Name = "Buoy"
		_14.Shape = Enum.PartType.Ball
		_14.Size = Vector3.new(1.6, 1.6, 1.6)
		_14.CFrame = CFrame.new(at)
		_14.Color = BUOY
		_14.Anchored = true
		_14.Parent = workspace
	end
end

local function hull_size(hull: number)
	if hull == 0 then
		return Vector3.new(5, 0.8, 7)
	elseif hull == 1 then
		return Vector3.new(5, 1.4, 10)
	else
		return Vector3.new(6, 1.6, 14)
	end
end

@native local function build_boat(design: {any}, name: string, lane: number)
	local size: vector = hull_size(design.hull)
	local boat_ = Instance.new("Model")
	boat_.Name = name
	local hull = Instance.new("Part")
	hull.Name = "Hull"
	hull.Size = size
	hull.CFrame = spot(lane, 0)
	hull.Color = PLANK
	hull.Material = if design.hull == 0 then Enum.Material.WoodPlanks else Enum.Material.Wood
	hull.Anchored = true
	hull.CanCollide = false

	do
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 200, 0, 30)
		billboardgui.StudsOffset = Vector3.new(0, 9, 0)
		billboardgui.MaxDistance = 200

		do
			do
				local _15 = Instance.new("TextLabel")
				_15.Text = name
				_15.Size = UDim2.new(1, 0, 1, 0)
				_15.BackgroundTransparency = 1
				_15.TextColor3 = CANVAS
				_15.TextStrokeTransparency = 0.3
				_15.TextScaled = true
				_15.Font = Enum.Font.BuilderSansBold
				_15.Parent = billboardgui
			end
		end

		billboardgui.Parent = hull
	end

	hull.Parent = boat_
	boat_.PrimaryPart = hull
	local design_fittings__: {any} = design.fittings
	local count: number = #design_fittings__
	local slot: number = 0

	for _, fitting: {any} in design_fittings__ do
		slot += 1
		local size_Z: number = size.Z
		local z: number = size_Z / 2 - size_Z * slot / (count + 1)
		local at: CFrame = hull.CFrame * CFrame.new(0, size.Y / 2, z)
		fit(boat_, fitting, at)
	end

	boat_.Parent = workspace
	return boat_
end

@native function fit(boat_, fitting: {any}, at: CFrame)
	local function part(name: string, size: vector, offset: CFrame, color: Color3)
		local _16 = Instance.new("Part")
		_16.Name = name
		_16.Size = size
		_16.CFrame = at * offset
		_16.Color = color
		_16.Anchored = true
		_16.CanCollide = false
		_16.Parent = boat_
		return _16
	end

	local _17 = fitting[1]

	if _17 == "Sail" then
		local height = fitting[2]
		local tall: number = 3 + 2.5 * height
		part("Mast", Vector3.new(0.3, tall, 0.3), CFrame.new(0, tall / 2, 0), PLANK)
		local sail = part("Sail", Vector3.new(4, tall - 1.5, 0.15), CFrame.new(0, tall / 2 + 0.5, -0.3), CANVAS)
		sail.Material = Enum.Material.Fabric
	elseif _17 == "Oars" then
		local pairs = fitting[2]

		for i = 1, pairs do
			local z: number = (i - (pairs + 1) / 2) * 0.9
			part("Oar", Vector3.new(7, 0.2, 0.3), CFrame.new(0, 0.2, z) * CFrame.Angles(0, 0, 0.25), PLANK)
			part("Oar", Vector3.new(7, 0.2, 0.3), CFrame.new(0, 0.2, z) * CFrame.Angles(0, 0, -0.25), PLANK)
		end
	elseif _17 == "Flag" then
		local color = fitting[2]
		part("Pole", Vector3.new(0.2, 4, 0.2), CFrame.new(0, 2, 0), PLANK)
		part("Flag", Vector3.new(0.1, 1.2, 1.8), CFrame.new(0, 3.4, -0.9), color)
	else
		local lamp = part("Lantern", Vector3.new(0.8, 1, 0.8), CFrame.new(0, 0.5, 0), GOLD)
		lamp.Material = Enum.Material.Neon

		do
			local _18 = Instance.new("PointLight")
			_18.Color = GOLD
			_18.Range = 14
			_18.Brightness = 2
			_18.Parent = lamp
		end
	end
end

local entries: {any} = {}
local wind: number = 1
local open: boolean = true
local finished: number = 0

@native local function launch(player, rivet_b)
	if not remote_launch_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local design

	do
		if rivet_at + 1 > rivet_len then
			return
		end

		local rivet_v1
		local rivet_t2 = buffer.readu8(rivet_b, rivet_at)
		rivet_at += 1

		if rivet_t2 == 1 then
			local rivet_n4
			rivet_n4, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

			if rivet_n4 == nil or rivet_n4 > 800 or rivet_at + rivet_n4 > rivet_len then
				return
			end

			local rivet_v3 = buffer.readstring(rivet_b, rivet_at, rivet_n4)
			rivet_at += rivet_n4

			if (utf8.len(rivet_v3) or 201) > 200 then
				return
			end

			rivet_v1 = rivet_v3
		elseif rivet_t2 ~= 0 then
			return false
		end

		if rivet_at + 1 > rivet_len then
			return
		end

		local rivet_v5 = buffer.readu8(rivet_b, rivet_at)

		if rivet_v5 > 2 then
			return
		end

		rivet_at += 1
		local rivet_n7
		rivet_n7, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

		if rivet_n7 == nil or rivet_n7 > 200 or rivet_n7 > rivet_len - rivet_at then
			return
		end

		local rivet_v6 = table.create(rivet_n7)

		for rivet_i8 = 1, rivet_n7 do
			if rivet_at + 1 > rivet_len then
				return
			end

			local rivet_c10 = buffer.readu8(rivet_b, rivet_at)

			if rivet_c10 > 3 then
				return
			end

			rivet_at += 1
			local rivet_v9

			if rivet_c10 == 0 then
				local rivet_v11
				rivet_v11, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

				if rivet_v11 == nil then
					return
				end

				rivet_v9 = {"Sail", rivet_v11}
			elseif rivet_c10 == 1 then
				local rivet_v12
				rivet_v12, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

				if rivet_v12 == nil then
					return
				end

				rivet_v9 = {"Oars", rivet_v12}
			elseif rivet_c10 == 2 then
				if rivet_at + 12 > rivet_len then
					return
				end

				local rivet_v13 = Color3.new(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))

				if (rivet_v13.R + rivet_v13.G + rivet_v13.B) * 0 ~= 0 then
					return
				end

				rivet_v9 = {"Flag", rivet_v13}
				rivet_at += 12
			else
				rivet_v9 = {"Lantern"}
			end

			rivet_v6[rivet_i8] = rivet_v9
		end

		design = {name = rivet_v1, hull = rivet_v5, fittings = rivet_v6}
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local captain: {any} = Captain.saves[player]

	if captain == nil then
		return
	end

	if not open then
		remote_tell:FireClient(player, "The race is on: launch for the next one")
		return
	end

	for _, entry: {any} in entries do
		if entry.player == player then
			remote_tell:FireClient(player, `{entry.name} is already at the dock`)
			return
		end
	end

	if #entries >= 8 then
		remote_tell:FireClient(player, "The dock is full: launch for the next race")
		return
	end

	local captain_coins: number = captain.coins
	local _19 = check(design, captain_coins)

	if type(_19) ~= "table" then
		local price = _19
		captain.coins = captain_coins - price
		rivet_show(rivet_shows[5])
		rivet_dirty(Captain, captain)
		local lane: number = #entries + 1
		local name: string = design.name or `{player.Name}'s {hull_name(design.hull)}`
		local boat_ = build_boat(design, name, lane)
		table.insert(entries, {player = player, boat = boat_, name = name, lane = lane, speed = speed(design, wind), gust = 1, along = 0, place = 0})
		remote_tell:FireClient(player, `{name} waits in lane {lane}, for {price} coins`)
	else
		local why = _19[2]
		remote_tell:FireClient(player, why)
	end
end

remote_launch.OnServerEvent:Connect(rivet_thread("remote `launch`", launch, true, nil, 1))
rivet_said[1] = {"launch", rivet_unpack.launch, "v"}

local function arrive(entry: {any})
	local won: number = prize(entry.place)
	local captain: {any} = Captain.saves[entry.player]

	if captain == nil then
		return
	end

	captain.coins += won
	rivet_show(rivet_shows[5])
	rivet_dirty(Captain, captain)
	captain.races += 1
	rivet_dirty(Captain, captain)

	if entry.place == 1 then
		captain.wins += 1
		rivet_show(rivet_shows[7])
		rivet_dirty(Captain, captain)
	end

	remote_tell:FireClient(entry.player, `{entry.name} came in {place_name(entry.place)}: +{won} coins`)
end

function place_name(place: number)
	if place == 1 then
		return "first"
	elseif place == 2 then
		return "second"
	elseif place == 3 then
		return "third"
	else
		return `{place}th`
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at race.rivet:101", @native function(dt: number)
	if open then
		return
	end

	for _, entry: {any} in entries do
		if entry.place > 0 then
			continue
		end

		local entry_along: number = math.min(240, entry.along + entry.speed * entry.gust * dt)
		entry.along = entry_along
		entry.boat:PivotTo(spot(entry.lane, entry_along))

		if entry.along >= 240 then
			finished += 1
			entry.place = finished
			arrive(entry)
		end
	end
end, true))

@native local function winner()
	for _, entry: {any} in entries do
		if entry.place == 1 then
			return entry.name
		end
	end

	return nil
end

local function run_races()
	task.spawn(rivet_thread("`spawn` at race.rivet:134", @native function()
		while true do
			wind = math.random(0, 3)
			open = true

			for left = 0, 24 do
				remote_show_stage:FireAllClients(rivet_pack.show_stage({"Entries", wind, 25 - left, #entries}))
				task.wait(1)
			end

			if #entries == 0 then
				continue
			end

			finished = 0
			open = false
			local seconds: number = 0

			while finished < #entries and seconds < 60 do
				for _, entry: {any} in entries do
					entry.gust = 0.8 + 0.4 * math.random()
				end

				remote_show_stage:FireAllClients(rivet_pack.show_stage({"Racing", wind, seconds, finished, #entries}))
				task.wait(1)
				seconds += 1
			end

			open = true

			for _, entry: {any} in entries do
				if entry.place == 0 then
					remote_tell:FireClient(entry.player, `{entry.name} did not finish in {60} seconds`)
				end
			end

			remote_show_stage:FireAllClients(rivet_pack.show_stage({"Finished", winner(), wind}))
			task.wait(6)

			for _, entry: {any} in entries do
				entry.boat:Destroy()
			end

			table.clear(entries)
		end
	end))
end

local function sloop(fittings: {any})
	return {name = nil, hull = 1, fittings = fittings}
end

build_lake()
run_races()
rivet_saved_start({Captain})
return nil
