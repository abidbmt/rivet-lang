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
	local map, files, shift = "1 0 1647 2 1655 0 1657 2 1667 3 1679 8 1692 11 1693 12 1694 13 1695 14 1696 15 1697 16 1698 17 1699 18 1700 19 1701 20 1703 23 1704 24 1705 23 1707 34 1708 40 1709 41 1710 40 1711 42 1712 40 1713 43 1714 40 1715 34 1718 48 1719 49 1720 48 1721 50 1722 48 1723 51 1724 48 1725 34 1728 56 1729 57 1730 56 1731 58 1732 56 1733 59 1734 56 1735 34 1738 65 1739 66 1740 65 1741 67 1742 65 1743 68 1744 65 1745 34 1747 74 1748 81 1752 82 1753 81 1755 83 1756 81 1757 84 1758 81 1759 85 1760 81 1761 74 1764 90 1768 91 1769 90 1771 92 1772 90 1773 93 1774 90 1775 94 1776 90 1777 74 1779 113 1780 114 1782 116 1783 117 1786 120 1787 117 1789 124 1790 125 1794 126 1797 129 1798 130 1801 131 1803 132 1808 137 1811 138 1812 139 1816 143 1818 145 1819 146 1822 149 1823 146 1825 154 1826 155 1827 157 1830 158 1834 159 1837 160 1842 165 1843 160 1845 169 1846 170 1847 171 1848 170 1849 172 1850 170 1851 173 1852 170 1853 174 1854 170 1855 169 1857 178 1858 179 1859 180 1860 179 1861 181 1862 179 1863 182 1864 179 1865 183 1866 179 1867 178 1869 188 1870 189 1872 191 1873 192 1876 195 1877 192 1879 198 1880 199 1881 198 1883 258 1884 259 1885 258 1887 263 1888 264 1889 263 1891 267 1892 268 1893 270 1897 271 1899 272 1900 273 1901 274 1902 275 1903 276 1904 277 1905 278 1906 271 1909 281 1911 282 1912 283 1913 284 1914 285 1915 286 1916 287 1917 281 1920 290 1922 291 1923 292 1924 293 1925 294 1926 295 1927 296 1928 290 1931 299 1933 300 1934 301 1935 302 1936 303 1937 304 1938 305 1939 299 1943 270 1945 309 1946 310 1947 311 1948 312 1951 315 1953 316 1954 317 1955 318 1956 319 1957 320 1958 321 1959 322 1960 323 1961 315 1964 327 1965 328 1967 329 1968 330 1969 331 1970 332 1971 333 1972 334 1973 335 1974 328 1977 339 1978 340 1979 341 1980 340 1981 342 1982 340 1983 343 1984 340 1985 339 1987 348 1988 349 1989 350 1991 352 1992 353 1993 354 1994 355 1995 356 1996 357 1997 358 1998 359 2000 361 2001 362 2007 363 2009 364 2010 365 2011 366 2012 367 2013 368 2014 369 2015 370 2016 363 2020 362 2023 352 2024 375 2025 378 2027 379 2029 381 2030 382 2031 383 2033 384 2034 385 2037 388 2038 389 2039 388 2041 392 2042 393 2043 394 2044 395 2045 396 2046 397 2047 398 2048 399 2049 400 2050 401 2051 394 2052 393 2054 405 2058 407 2059 408 2060 410 2061 417 2065 420 2066 421 2067 423 2068 430 2072 439 2073 440 2075 443 2076 444 2078 445 2088 478 2089 479 2090 480 2091 481 2093 485 2215 487 2221 489 2222 490 2223 491 2226 494 2239 495 2240 496 2243 499 2244 500 2245 501 2248 504 2253 506 2256 507 2257 508 2258 509 2259 511 2260 519 2263 521 2267 486 2270 525 2271 526 2272 527 2278 528 2281 529 2284 531 2285 532 2290 535 2293 538 2294 539 2295 540 2296 539 2297 541 2298 539 2299 542 2300 539 2301 543 2302 539 2303 538 2305 548 2306 549 2307 550 2310 553 2311 554 2312 555 2315 558 2317 559 2319 561 2320 562 2321 563 2322 564 2327 569 2328 570 2345 569 2347 574 2348 575 2349 576 2350 577 2351 578 2353 580 2354 581 2355 587 2358 590 2359 591 2362 594 2363 595 2364 596 2366 598 2367 599 2368 600 2371 603 2372 610 2373 611 2376 614 2378 616 2379 617 2380 618 2384 622 2385 623 2387 625 2388 626 2391 629 2396 636 2397 637 2398 636 2400 927 2401 928 2402 0", {"captain.rivet", 0, "look.rivet", 10, "rules.rivet", 31, "rivet/note.rivet", 236, "water.rivet", 250, "race.rivet", 448, "screen.rivet", 682, "main.rivet", 923}, debug.info(1, "l") - 15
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

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local handlers = {}

	return {
		name = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		touched = touched,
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

local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?, play: any?)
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
	-- In a test, `crash(after_writes: n)` stops this server just after its
	-- next n writes: each thread that asked for a request before then never
	-- hears back, nothing more is written, and the locks stay. Players who
	-- join again come to what is in effect a new server.
	local crash = { epoch = 0, writes = nil, sessions = setmetatable({}, { __mode = "k" }) }

	local function hang()
		while true do
			task.wait(3600)
		end
	end

	local function attempt(f, at: number)
		if at ~= crash.epoch then
			hang()
		end

		local err

		for try = 1, 4 do
			local ok, result = pcall(f)

			if at ~= crash.epoch then
				hang()
			end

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

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = DataStoreService:GetDataStore("RivetTrades")
		end

		return trades
	end

	local function wrote(_: number) end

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

				-- A trade not yet marked in RivetTrades is written as if it
				-- hadn't happened; once marked, with what it changed as it
				-- was before, which a load reads unless the trade is done.
				local trade = session.trade
				local hide = trade ~= nil and not trade.marked

				for _, field in saved.fields do
					local v = record[field[1]]

					if hide and trade.changed[field[1]] then
						out[field[1]] = trade.before[field[1]]
					elseif v == nil then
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

				out.rivet_trade = if trade ~= nil and trade.marked
					then { id = trade.id, before = trade.before, cleared = trade.cleared }
					else nil

				if last then
					meta.rivet_lock = nil
				end

				return out, { player.UserId }, meta
			end)
		end, session.epoch)

		if ok and not lost then
			wrote(session.epoch)
		end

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
			-- A trade under way ends first, so the last save holds its end.
			while session.trade ~= nil and session.live do
				task.wait()
			end

			if not session.live then
				return
			end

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
		local at = crash.epoch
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
			end, at)

			if ok and not blocked then
				wrote(at)
			end

			if not ok or not blocked or player.Parent == nil then
				break
			end

			task.wait(3)
		end

		ok = ok and not blocked

		-- A save that holds a trade: done, or still pending and undone now,
		-- so the server that started it can't finish it after this one read.
		local held = if ok and type(raw) == "table" then raw.rivet_trade else nil

		if type(held) == "table" and type(held.id) == "string" then
			local status, changed = nil, false

			ok, err = attempt(function()
				trade_store():UpdateAsync(held.id, function(old)
					status, changed = old, false

					if old == "pending" then
						status, changed = "undone", true
						return "undone"
					end

					return nil
				end)
			end, at)

			if ok and changed then
				wrote(at)
			end

			if ok and status == "undone" then
				if type(held.before) == "table" then
					for name, v in held.before do
						raw[name] = v
					end
				end

				if type(held.cleared) == "table" then
					for _, name in held.cleared do
						raw[name] = nil
					end
				end
			end
		end

		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end

		local record = saved.fresh()

		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {}, trade = nil, epoch = at,
		}

		crash.sessions[session] = true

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

Captain.loaded:Connect(rivet_thread("`on` at captain.rivet:2", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _1 = Instance.new("Folder")
		_1.Name = "leaderstats"
		_1.Parent = rivet_player
		rivet_board = _1
	end

	do
		local _2 = Instance.new("IntValue")
		_2.Name = "Coins"

		local function _3()
			_2.Value = rivet_it.coins
		end

		rivet_follow(_2, _3, rivet_shows[5])
		_2.Parent = rivet_board
	end

	do
		local _4 = Instance.new("IntValue")
		_4.Name = "Wins"

		local function _5()
			_4.Value = rivet_it.wins
		end

		rivet_follow(_4, _5, rivet_shows[7])
		_4.Parent = rivet_board
	end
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

local function Hull_name(self: number)
	if self == 0 then
		return "Raft"
	elseif self == 1 then
		return "Sloop"
	else
		return "Clipper"
	end
end

local function Hull_slots(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 5
	else
		return 7
	end
end

local function Hull_cost(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 20
	else
		return 60
	end
end

local function Hull_speed(self: number)
	if self == 0 then
		return 2
	elseif self == 1 then
		return 3
	else
		return 4
	end
end

@native local function Fitting_name(self: {any})
	local _6 = self[1]

	if _6 == "Sail" then
		local height = self[2]
		return `Sail {height}`
	elseif _6 == "Oars" then
		local pairs = self[2]
		return `Oars {pairs}`
	elseif _6 == "Flag" then
		return "Flag"
	else
		return "Lantern"
	end
end

@native local function Fitting_cost(self: {any})
	local _7 = self[1]

	if _7 == "Sail" then
		local height = self[2]
		return 8 * height
	elseif _7 == "Oars" then
		local pairs = self[2]
		return 12 * pairs
	elseif _7 == "Flag" then
		return 3
	else
		return 5
	end
end

@native local function cost(design: {any})
	local sum: number = Hull_cost(design.hull)

	for _, fitting: {any} in design.fittings do
		sum = sum + Fitting_cost(fitting)
	end

	return sum
end

@native local function check(design: {any}, coins: number)
	local design_fittings: {any} = design.fittings
	local design_hull: number = design.hull

	if #design_fittings > Hull_slots(design_hull) then
		return {rivet_err, `A {Hull_name(design_hull)} holds {Hull_slots(design_hull)} fittings`}
	end

	for _, fitting: {any} in design_fittings do
		local _8 = fitting[1]

		if _8 == "Sail" and (fitting[2] < 1 or fitting[2] > 3) then
			return {rivet_err, `A sail is 1 to {3} high`}
		elseif _8 == "Oars" and (fitting[2] < 1 or fitting[2] > 3) then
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
	local push: number = Hull_speed(design.hull)
	local design_fittings_: {any} = design.fittings

	for _, fitting: {any} in design_fittings_ do
		local _9 = fitting[1]

		if _9 == "Sail" then
			local height = fitting[2]
			push += 1.5 * height * wind
		elseif _9 == "Oars" then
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
	local folder = Instance.new("Folder")
	folder.Name = "Lake"

	do
		do
			local _10 = Instance.new("Part")
			_10.Name = "Water"
			_10.Size = Vector3.new(140, 1, 340)
			_10.CFrame = CFrame.new(0, 0.5, 0)
			_10.Color = WATER
			_10.Material = Enum.Material.SmoothPlastic
			_10.Transparency = 0.15
			_10.Anchored = true
			_10.Parent = folder
		end

		do
			local _11 = Instance.new("Part")
			_11.Name = "Shore"
			_11.Size = Vector3.new(160, 1, 40)
			_11.CFrame = CFrame.new(0, 0.6, -154)
			_11.Color = SAND
			_11.Material = Enum.Material.Sand
			_11.Anchored = true
			_11.Parent = folder
		end

		do
			local _12 = Instance.new("Part")
			_12.Name = "Dock"
			_12.Size = Vector3.new(94, 1, 8)
			_12.CFrame = CFrame.new(0, 1.2, -129)
			_12.Color = PLANK
			_12.Material = Enum.Material.WoodPlanks
			_12.Anchored = true
			_12.Parent = folder
		end

		do
			local _13 = Instance.new("SpawnLocation")
			_13.Size = Vector3.new(10, 1, 6)
			_13.CFrame = CFrame.new(0, 1, -142)
			_13.Anchored = true
			_13.Neutral = true
			_13.Transparency = 1
			_13.CanCollide = false
			_13.Parent = folder
		end
	end

	folder.Parent = workspace

	for lane = 0, 8 do
		local x: number = lane_x(lane) + 5.5
		buoy(Vector3.new(x, 1, -110))
		buoy(Vector3.new(x, 1, 120))
	end

	do
		local _14 = Instance.new("Part")
		_14.Name = "Finish"
		_14.Size = Vector3.new(88, 0.2, 1)
		_14.CFrame = CFrame.new(0, 1.1, 120)
		_14.Color = GOLD
		_14.Material = Enum.Material.Neon
		_14.Anchored = true
		_14.CanCollide = false
		_14.Parent = workspace
	end
end

@native function buoy(at: vector)
	do
		local _15 = Instance.new("Part")
		_15.Name = "Buoy"
		_15.Shape = Enum.PartType.Ball
		_15.Size = Vector3.new(1.6, 1.6, 1.6)
		_15.CFrame = CFrame.new(at)
		_15.Color = BUOY
		_15.Anchored = true
		_15.Parent = workspace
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
				local _16 = Instance.new("TextLabel")
				_16.Text = name
				_16.Size = UDim2.new(1, 0, 1, 0)
				_16.BackgroundTransparency = 1
				_16.TextColor3 = CANVAS
				_16.TextStrokeTransparency = 0.3
				_16.TextScaled = true
				_16.Font = Enum.Font.BuilderSansBold
				_16.Parent = billboardgui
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
		local _17 = Instance.new("Part")
		_17.Name = name
		_17.Size = size
		_17.CFrame = at * offset
		_17.Color = color
		_17.Anchored = true
		_17.CanCollide = false
		_17.Parent = boat_
		return _17
	end

	local _18 = fitting[1]

	if _18 == "Sail" then
		local height = fitting[2]
		local tall: number = 3 + 2.5 * height
		part("Mast", Vector3.new(0.3, tall, 0.3), CFrame.new(0, tall / 2, 0), PLANK)
		local sail = part("Sail", Vector3.new(4, tall - 1.5, 0.15), CFrame.new(0, tall / 2 + 0.5, -0.3), CANVAS)
		sail.Material = Enum.Material.Fabric
	elseif _18 == "Oars" then
		local pairs = fitting[2]

		for i = 1, pairs do
			local z: number = (i - (pairs + 1) / 2) * 0.9
			part("Oar", Vector3.new(7, 0.2, 0.3), CFrame.new(0, 0.2, z) * CFrame.Angles(0, 0, 0.25), PLANK)
			part("Oar", Vector3.new(7, 0.2, 0.3), CFrame.new(0, 0.2, z) * CFrame.Angles(0, 0, -0.25), PLANK)
		end
	elseif _18 == "Flag" then
		local color = fitting[2]
		part("Pole", Vector3.new(0.2, 4, 0.2), CFrame.new(0, 2, 0), PLANK)
		part("Flag", Vector3.new(0.1, 1.2, 1.8), CFrame.new(0, 3.4, -0.9), color)
	else
		local lamp = part("Lantern", Vector3.new(0.8, 1, 0.8), CFrame.new(0, 0.5, 0), GOLD)
		lamp.Material = Enum.Material.Neon

		do
			local _19 = Instance.new("PointLight")
			_19.Color = GOLD
			_19.Range = 14
			_19.Brightness = 2
			_19.Parent = lamp
		end
	end
end

local entries: {any} = {}
local wind: number = 1
local open: boolean = true
local finished: number = 0

local function launch(player, rivet_b)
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

	local _20 = entries
	local _21 = nil

	for _, entry: {any} in _20 do
		if entry.player == player then
			_21 = entry
			break
		end
	end

	local entry: {any}? = _21

	if entry ~= nil then
		remote_tell:FireClient(player, `{entry.name} is already at the dock`)
		return
	end

	if #entries >= 8 then
		remote_tell:FireClient(player, "The dock is full: launch for the next race")
		return
	end

	local captain_coins: number = captain.coins
	local _22 = check(design, captain_coins)

	if type(_22) ~= "table" then
		local price = _22
		captain.coins = captain_coins - price
		rivet_show(rivet_shows[5])
		rivet_dirty(Captain, captain)
		local lane: number = #entries + 1
		local name: string = design.name or `{player.Name}'s {Hull_name(design.hull)}`
		local boat_ = build_boat(design, name, lane)
		table.insert(entries, {player = player, boat = boat_, name = name, lane = lane, speed = speed(design, wind), gust = 1, along = 0, place = 0})
		remote_tell:FireClient(player, `{name} waits in lane {lane}, for {price} coins`)
	else
		local why = _22[2]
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

RunService.Heartbeat:Connect(rivet_thread("`on` at race.rivet:100", @native function(dt: number)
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

local function winner()
	local _23 = entries
	local _24 = nil

	for _, entry: {any} in _23 do
		if entry.place == 1 then
			_24 = entry
			break
		end
	end

	local it: {any}? = _24

	if it ~= nil then
		return it.name
	else
		return nil
	end
end

local function run_races()
	task.spawn(rivet_thread("`spawn` at race.rivet:127", @native function()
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
