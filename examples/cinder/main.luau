--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1544 161 1554 0 1555 1 1556 2 1557 3 1558 4 1559 5 1560 6 1561 7 1562 8 1563 9 1564 10 1565 11 1566 12 1567 13 1568 16 1570 21 1571 22 1577 23 1578 24 1579 25 1580 26 1581 28 1585 29 1587 30 1588 31 1589 32 1590 33 1591 34 1592 35 1593 29 1596 38 1598 39 1599 40 1600 41 1601 42 1602 43 1603 44 1604 45 1605 38 1608 48 1610 49 1611 50 1612 51 1613 52 1614 53 1615 54 1616 55 1617 48 1620 58 1622 59 1623 60 1624 61 1625 62 1626 63 1627 64 1628 58 1631 67 1632 68 1633 69 1634 70 1635 71 1636 72 1637 73 1638 74 1639 75 1641 76 1642 77 1651 67 1653 80 1655 81 1656 82 1657 83 1658 84 1659 85 1660 86 1661 80 1665 28 1667 90 1668 91 1669 92 1671 94 1673 95 1674 96 1675 97 1676 98 1677 99 1678 100 1679 101 1680 94 1683 105 1684 106 1685 107 1687 109 1689 110 1690 111 1691 112 1692 113 1693 114 1694 115 1695 116 1696 109 1698 119 1699 120 1700 121 1701 122 1702 123 1703 124 1704 125 1706 127 1707 128 1716 119 1718 131 1720 132 1721 133 1722 134 1723 135 1724 136 1725 137 1726 138 1727 131 1730 142 1731 143 1732 144 1733 145 1734 146 1735 147 1736 148 1737 149 1738 150 1739 151 1741 153 1742 154 1750 155 1760 142 1761 158 1762 142 1764 184 1765 185 1769 186 1781 187 1794 185 1797 192 1798 193 1804 194 1810 196 1817 197 1820 200 1827 201 1831 231 1832 232 1833 233 1835 235 1836 236 1837 237 1838 238 1841 241 1842 242 1846 246 1849 247 1850 248 1854 252 1857 253 1858 254 1862 258 1874 259 1878 258 1880 262 1881 263 1885 264 1886 263 1887 265 1888 263 1890 266 1891 263 1893 267 1894 263 1895 262 1897 272 1898 273 1899 272 1901 276 1902 277 1903 276 1905 291 1906 292 1909 293 1912 296 1913 297 1916 300 1918 302 1919 303 1922 306 1923 303 1925 374 1928 377 1929 378 1933 379 1934 378 1935 380 1936 378 1937 381 1938 378 1940 382 1941 378 1943 383 1944 378 1945 377 1947 387 1948 388 1949 389 1950 390 1951 391 1952 392 1954 394 1955 395 1956 396 1957 397 1961 401 1962 397 1964 404 1965 405 1967 407 1968 408 1972 411 1973 408 1975 414 1976 415 1990 414 1992 419 1993 420 1994 421 1995 422 1996 423 1998 424 2000 425 2004 429 2005 430 2006 431 2008 433 2009 434 2010 435 2014 439 2015 440 2017 441 2019 442 2022 444 2023 445 2026 446 2031 450 2036 454 2037 455 2038 456 2041 459 2042 460 2043 461 2045 462 2048 464 2049 465 2050 466 2052 468 2053 469 2056 472 2057 473 2059 474 2062 477 2066 480 2070 485 2071 487 2072 488 2073 489 2076 492 2077 493 2095 494 2097 495 2100 498 2101 499 2103 500 2106 486 2118 504 2119 505 2120 506 2122 508 2123 509 2124 510 2127 513 2142 514 2145 517 2146 514 2148 520 2149 521 2150 522 2151 523 2155 527 2156 523 2158 531 2159 533 2160 534 2161 535 2164 538 2175 540 2179 542 2185 543 2186 544 2187 545 2189 546 2191 548 2195 532 2207 553 2208 554 2210 555 2212 556 2214 557 2215 559 2218 560 2221 561 2224 562 2227 565 2228 566 2230 568 2231 569 2233 570 2235 571 2241 576 2242 577 2243 578 2244 579 2247 581 2248 582 2249 583 2251 585 2252 586 2255 589 2259 592 2263 597 2264 598 2270 599 2272 600 2290 601 2292 602 2294 603 2296 604 2298 606 2301 607 2305 610 2307 612 2308 613 2311 614 2314 615 2316 616 2320 620 2321 621 2322 622 2325 625 2328 627 2329 628 2332 629 2341 635 2342 636 2360 637 2363 639 2364 640 2367 643 2369 644 2387 645 2390 647 2391 648 2392 649 2395 652 2396 653 2398 654 2401 657 2402 658 2407 659 2409 660 2414 663 2415 664 2430 668 2431 669 2434 673 2435 674 2436 675 2437 676 2438 677 2441 679 2442 680 2446 684 2455 685 2459 987 2460 988 2461 0", {"look.rivet", 0, "courtyard.rivet", 13, "keeper.rivet", 159, "rules.rivet", 203, "round.rivet", 350, "screen.rivet", 782, "main.rivet", 983}, debug.info(1, "l") - 16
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
	rivet_set(), -- Keeper.coins
	rivet_set(), -- Keeper.wins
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
local Pass_Nobody = table.freeze({"Nobody"})
local Stage_Waiting = table.freeze({"Waiting"})
local Stage_Burning = table.freeze({"Burning"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_ready = Instance.new("RemoteEvent")
remote_ready.Name = "ready"
remote_ready.Parent = rivet_remotes
local remote_pass = Instance.new("RemoteEvent")
remote_pass.Name = "pass"
remote_pass.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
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

local remote_ready_limit = rivet_limit(4)
local remote_pass_limit = rivet_limit(4)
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

	local cases_Stage = {Waiting = 0, Starting = 1, Burning = 2, Flared = 3, Won = 4}

	@native function rivet_pack.synced_round(a1)
		local at = 0
		local c1 = a1.stage[1]
		buffer.writeu8(out, at, cases_Stage[c1])
		at += 1

		if c1 == "Flared" then
			at = str(at, a1.stage[2])
		elseif c1 == "Won" then
			at = str(at, a1.stage[2])
		end

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a1.seconds)

		if at + 1 > room then
			grow(at + 1)
		end

		if a1.holder == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			at = str(at, a1.holder)
		end

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, if a1.flaring then 1 else 0)
		at += 1
		local l2 = a1.playing
		local n5 = #l2

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n5)

		for i3 = 1, n5 do
			local v4 = l2[i3]
			at = str(at, v4)
		end

		local l6 = a1.out
		local n9 = #l6

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n9)

		for i7 = 1, n9 do
			local v8 = l6[i7]
			at = str(at, v8)
		end

		local l10 = a1.ready
		local n13 = #l10

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n13)

		for i11 = 1, n13 do
			local v12 = l10[i11]
			at = str(at, v12)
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

local Keeper = rivet_saved("Keeper", function()
	return {coins = 0, wins = 0, rounds = 0, flares = 0, singed = 0}
end, {
	{"coins", "int", nil},
	{"wins", "int", nil},
	{"rounds", "int", nil},
	{"flares", "int", nil},
	{"singed", "int", nil},
}, rivet_dirty)

local pause
local GRASS: Color3 = Color3.fromRGB(70, 92, 58)
local FLAG: Color3 = Color3.fromRGB(150, 144, 134)
local STONE: Color3 = Color3.fromRGB(120, 116, 110)
local IRON: Color3 = Color3.fromRGB(52, 50, 52)
local OAK: Color3 = Color3.fromRGB(108, 74, 50)
local EMBER: Color3 = Color3.fromRGB(255, 120, 40)
local FLAME: Color3 = Color3.fromRGB(255, 170, 70)
local PANEL: Color3 = Color3.fromRGB(26, 22, 24)
local LIGHT: Color3 = Color3.fromRGB(246, 236, 222)
local GOLD: Color3 = Color3.fromRGB(250, 205, 100)
local RED: Color3 = Color3.fromRGB(255, 96, 70)
local GREEN: Color3 = Color3.fromRGB(90, 170, 100)
local DIM: Color3 = Color3.fromRGB(150, 140, 132)
local BRAZIER: vector = Vector3.new(0, 4.5, 0)

@native local function build_courtyard()
	local it = workspace:FindFirstChild("Baseplate")

	if it ~= nil then
		it:Destroy()
	end

	Lighting.ClockTime = 18.6
	Lighting.Brightness = 1.4
	Lighting.Ambient = Color3.fromRGB(80, 66, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 92, 96)
	local yard = Instance.new("Folder")
	yard.Name = "Courtyard"

	do
		do
			local _1 = Instance.new("Part")
			_1.Name = "Grass"
			_1.Size = Vector3.new(140, 2, 140)
			_1.CFrame = CFrame.new(0, -1, 0)
			_1.Color = GRASS
			_1.Material = Enum.Material.Grass
			_1.Anchored = true
			_1.Parent = yard
		end

		do
			local _2 = Instance.new("Part")
			_2.Name = "Flags"
			_2.Shape = Enum.PartType.Cylinder
			_2.Size = Vector3.new(0.4, 60, 60)
			_2.CFrame = CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90))
			_2.Color = FLAG
			_2.Material = Enum.Material.Slate
			_2.Anchored = true
			_2.Parent = yard
		end

		do
			local _3 = Instance.new("Part")
			_3.Name = "Bowl"
			_3.Shape = Enum.PartType.Cylinder
			_3.Size = Vector3.new(1.2, 4, 4)
			_3.CFrame = CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 0, math.rad(90))
			_3.Color = IRON
			_3.Material = Enum.Material.Metal
			_3.Anchored = true
			_3.Parent = yard
		end

		do
			local _4 = Instance.new("Part")
			_4.Name = "Stand"
			_4.Size = Vector3.new(0.8, 2.6, 0.8)
			_4.CFrame = CFrame.new(0, 1.5, 0)
			_4.Color = IRON
			_4.Material = Enum.Material.Metal
			_4.Anchored = true
			_4.Parent = yard
		end

		local part = Instance.new("Part")
		part.Name = "Coals"
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(0.4, 3.2, 3.2)
		part.CFrame = CFrame.new(0, 3.9, 0) * CFrame.Angles(0, 0, math.rad(90))
		part.Color = EMBER
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false

		do
			do
				local _5 = Instance.new("PointLight")
				_5.Color = FLAME
				_5.Brightness = 3
				_5.Range = 22
				_5.Parent = part
			end
		end

		part.Parent = yard

		do
			local _6 = Instance.new("SpawnLocation")
			_6.Size = Vector3.new(8, 1, 8)
			_6.CFrame = CFrame.new(0, 0.5, 40)
			_6.Color = OAK
			_6.Material = Enum.Material.WoodPlanks
			_6.Anchored = true
			_6.Neutral = true
			_6.Parent = yard
		end
	end

	yard.Parent = workspace

	for i = 0, 11 do
		local angle: number = math.rad(i * 30)
		local at: vector = Vector3.new(math.cos(angle) * 26, 0, math.sin(angle) * 26)

		do
			local _7 = Instance.new("Part")
			_7.Name = "Stone"
			_7.Size = Vector3.new(2.4, 7 + i % 3, 1.6)
			_7.CFrame = CFrame.new(at + Vector3.new(0, 3.5, 0)) * CFrame.Angles(0, -angle, 0)
			_7.Color = STONE
			_7.Material = Enum.Material.Rock
			_7.Anchored = true
			_7.Parent = yard
		end
	end

	for i = 0, 3 do
		local angle: number = math.rad(45 + i * 90)
		local at: vector = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 34

		do
			local _8 = Instance.new("Part")
			_8.Name = "Post"
			_8.Size = Vector3.new(0.6, 9, 0.6)
			_8.CFrame = CFrame.new(at + Vector3.new(0, 4.5, 0))
			_8.Color = IRON
			_8.Material = Enum.Material.Metal
			_8.Anchored = true
			_8.Parent = yard
		end

		local part_ = Instance.new("Part")
		part_.Name = "Lamp"
		part_.Size = Vector3.new(1.4, 1.4, 1.4)
		part_.CFrame = CFrame.new(at + Vector3.new(0, 9.6, 0))
		part_.Color = FLAME
		part_.Material = Enum.Material.Neon
		part_.Anchored = true

		do
			do
				local _9 = Instance.new("PointLight")
				_9.Color = FLAME
				_9.Brightness = 2
				_9.Range = 30
				_9.Parent = part_
			end
		end

		part_.Parent = yard

		do
			local _10 = Instance.new("Part")
			_10.Name = "Bench"
			_10.Size = Vector3.new(6, 1, 2)
			_10.CFrame = CFrame.new(at * 0.86 + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, -angle + math.rad(90), 0)
			_10.Color = OAK
			_10.Material = Enum.Material.Wood
			_10.Anchored = true
			_10.Parent = yard
		end
	end

	local cinder = Instance.new("Part")
	cinder.Name = "Cinder"
	cinder.Shape = Enum.PartType.Ball
	cinder.Size = Vector3.new(1.4, 1.4, 1.4)
	cinder.CFrame = CFrame.new(BRAZIER)
	cinder.Color = EMBER
	cinder.Material = Enum.Material.Neon
	cinder.Anchored = true
	cinder.CanCollide = false
	cinder.CanQuery = false

	do
		do
			local _11 = Instance.new("PointLight")
			_11.Color = EMBER
			_11.Brightness = 4
			_11.Range = 14
			_11.Parent = cinder
		end

		do
			local _12 = Instance.new("Fire")
			_12.Heat = 6
			_12.Size = 3
			_12.Color = EMBER
			_12.SecondaryColor = FLAME
			_12.Parent = cinder
		end
	end

	cinder.Parent = yard
	return yard, cinder
end

Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:25", function(player, keeper: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _13 = Instance.new("IntValue")
			_13.Name = "Wins"

			local function _14()
				_13.Value = keeper.wins
			end

			rivet_follow(_13, _14, rivet_shows[4])
			_13.Parent = folder
		end

		do
			local _15 = Instance.new("IntValue")
			_15.Name = "Coins"

			local function _16()
				_15.Value = keeper.coins
			end

			rivet_follow(_15, _16, rivet_shows[3])
			_15.Parent = folder
		end
	end

	folder.Parent = player
end, true))

@native local function show(player)
	local keeper: {any} = Keeper.saves[player]

	if keeper == nil then
		return
	end

	local stats = player:FindFirstChild("leaderstats")

	if stats == nil then
		return
	end

	local wins = stats:FindFirstChild("Wins")

	if wins ~= nil and not wins:IsA("IntValue") then
		wins = nil
	end

	if wins ~= nil then
		wins.Value = keeper.wins
	end

	local coins = stats:FindFirstChild("Coins")

	if coins ~= nil and not coins:IsA("IntValue") then
		coins = nil
	end

	if coins ~= nil then
		coins.Value = keeper.coins
	end
end

@native local function pass_to(near: {any}, gave: string?)
	local best: {any}? = nil
	local back: {any}? = nil

	for _, n: {any} in near do
		if n.name == gave then
			back = n
			continue
		end

		if best == nil or n.studs < (best or error("`best` is nil")).studs then
			best = n
		end
	end

	local b: {any}? = best

	if b ~= nil then
		if b.studs <= 12 then
			return {"To", b.name}
		end
	end

	local g: {any}? = back

	if g ~= nil then
		if g.studs <= 12 then
			return {"OnlyBack", g.name}
		end
	end

	local nearest: {any} = best

	if nearest == nil then
		local _17 = back

		if _17 == nil then
			return Pass_Nobody
		end

		nearest = _17
	end

	local _18 = nearest.name
	local _19 = math.round(nearest.studs)
	if _19 * 0 ~= 0 then rivet_whole("math.round") end
	return {"TooFar", _18, _19}
end

local function pass_text(pass_: {any})
	local _20 = pass_[1]

	if _20 == "To" then
		local name = pass_[2]
		return `To {name}`
	elseif _20 == "Nobody" then
		return "Nobody else is in the ring"
	elseif _20 == "TooFar" then
		local name, studs = pass_[2], pass_[3]
		return `Nobody within {12} studs: {name} is {studs} away`
	else
		local name = pass_[2]
		return `Only {name} is in reach, and {name} just handed it to you`
	end
end

@native local function fuse_for(roll: number)
	return 8 + roll % 7
end

local function title(wins: number)
	return if wins >= 20 then "Phoenix" else if wins >= 8 then "Firewalker" else if wins >= 3 then "Torchbearer" else if wins >= 1 then "Kindler" else "Spark"
end

@native local function names_of(names_: {any})
	local names_len: number = #names_

	if names_len == 0 then
		return "nobody"
	end

	if names_len == 1 then
		return names_[1]
	end

	local text: string = names_[1]

	for i = 2, names_len - 1 do
		text = `{text}, {names_[i]}`
	end

	return `{text} and {names_[names_len]}`
end

local round: {any} = {stage = Stage_Waiting, seconds = 0, holder = nil, flaring = false, playing = {}, out = {}, ready = {}}
rivet_syncs[1] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)

local function headline()
	local _21 = round.stage
	local _22 = _21[1]

	if _22 == "Waiting" then
		return "Press Play to join the next round"
	elseif _22 == "Starting" then
		return `The next round starts in {round.seconds}`
	elseif _22 == "Burning" then
		return if round.flaring then "The cinder flares!" else `{round.holder or "Nobody"} holds the cinder`
	elseif _22 == "Flared" then
		local singed = _21[2]
		return `{singed} is singed!`
	else
		local by = _21[2]
		return `{by} is the last one standing!`
	end
end

local players: {any} = {}
local ready_players: {any} = {}
local holder = nil
local gave = nil
local fuse: number = 0
local waits: number = 0

@native local function has(list: {any}, player)
	for _, p in list do
		if p == player then
			return true
		end
	end

	return false
end

@native local function names(list: {any})
	local out: {any} = {}

	for _, p in list do
		table.insert(out, p.DisplayName)
		rivet_synced(1)
	end

	return out
end

@native local function root_of(player)
	local it__
	local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_ ~= nil then
		it__ = rivet_child_sure(it_, "HumanoidRootPart")
	else
		it__ = nil
	end

	if it__ ~= nil then
		return it__.Position
	else
		return nil
	end
end

local function light(player, seconds: number)
	holder = player
	gave = nil
	fuse = seconds
	round.holder = player.DisplayName
	rivet_synced(1)
	round.flaring = false
	rivet_synced(1)
	round.stage = Stage_Burning
	rivet_synced(1)
end

@native local function begin(list: {any})
	local waiting_: {any} = ready_players
	ready_players = {}

	for _, p in waiting_ do
		if not has(list, p) then
			table.insert(ready_players, p)
		end
	end

	players = list
	round.playing = names(players)
	rivet_synced(1)
	round.out = {}
	rivet_synced(1)
	round.ready = names(ready_players)
	rivet_synced(1)

	for _, p in players do
		local keeper: {any}? = Keeper.saves[p]

		if keeper ~= nil then
			keeper.rounds += 1
			rivet_dirty(Keeper, keeper)
		end
	end

	local _23 = players
	local _24 = math.random(1, #players)
	light(_23[_24] or rivet_past_end(_23, _24), math.random(8, 14))
end

local function maybe_start()
	if round.stage ~= Stage_Waiting or #ready_players < 2 then
		return
	end

	waits += 1
	local this_wait: number = waits
	round.stage = Stage_Starting
	rivet_synced(1)
	round.seconds = 5
	rivet_synced(1)

	task.spawn(rivet_thread("`spawn` at round.rivet:114", @native function()
		while round.seconds > 0 do
			task.wait(1)

			if waits ~= this_wait then
				return
			end

			if #ready_players < 2 then
				round.stage = Stage_Waiting
				rivet_synced(1)
				return
			end

			round.seconds -= 1
			rivet_synced(1)
		end

		begin(ready_players)
	end))
end

@native local function ready(player)
	if has(players, player) then
		remote_tell:FireClient(player, "You're in this round")
		return
	end

	if has(ready_players, player) then
		do
			local _25 = ready_players
			local _26 = 0

			for _27 = 1, #_25 do
				local p = _25[_27]

				if p ~= player then
					_26 += 1
					_25[_26] = p
				end
			end

			for _27 = #_25, _26 + 1, -1 do
				_25[_27] = nil
			end
		end

		round.ready = names(ready_players)
		rivet_synced(1)
		return
	end

	table.insert(ready_players, player)
	round.ready = names(ready_players)
	rivet_synced(1)
	maybe_start()
end

remote_ready.OnServerEvent:Connect(rivet_thread("remote `ready`", function(player)
	if not remote_ready_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	ready(player)
end, true, nil, 1))

rivet_said[1] = {"ready", false}

@native local function others(player)
	local from: vector? = root_of(player)
	local near: {any} = {}

	for _, p in players do
		if p == player then
			continue
		end

		local studs: number
		local a: vector? = from

		if a ~= nil then
			local b: vector? = root_of(p)

			if b ~= nil then
				studs = vector.magnitude(b - a)
			else
				studs = 1000000
			end
		else
			studs = 1000000
		end

		table.insert(near, {name = p.DisplayName, studs = studs})
	end

	return near
end

@native local function player_named(name: string)
	for _, p in players do
		if p.DisplayName == name then
			return p
		end
	end

	return nil
end

local function pass(player)
	if round.stage ~= Stage_Burning or holder ~= player then
		remote_tell:FireClient(player, "Only the one holding the cinder can pass it")
		return
	end

	local _28 = others(player)
	local _29
	local it___ = gave

	if it___ ~= nil then
		_29 = it___.DisplayName
	else
		_29 = nil
	end

	local to: {any} = pass_to(_28, _29)
	local _30 = to[1]

	if _30 == "To" then
		local name = to[2]
		local next = player_named(name)

		if next == nil then
			return
		end

		holder = next
		gave = player
		round.holder = name
		rivet_synced(1)
		remote_tell:FireClient(next, `{player.DisplayName} passed you the cinder!`)
	else
		remote_tell:FireClient(player, pass_text(to))
	end
end

remote_pass.OnServerEvent:Connect(rivet_thread("remote `pass`", function(player)
	if not remote_pass_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	pass(player)
end, true, nil, 2))

rivet_said[2] = {"pass", false}

local function win(player)
	round.stage = {"Won", player.DisplayName}
	rivet_synced(1)
	round.holder = nil
	rivet_synced(1)
	round.flaring = false
	rivet_synced(1)
	holder = nil
	local keeper: {any}? = Keeper.saves[player]

	if keeper ~= nil then
		keeper.coins += 30
		rivet_show(rivet_shows[3])
		rivet_dirty(Keeper, keeper)
		keeper.wins += 1
		rivet_show(rivet_shows[4])
		rivet_dirty(Keeper, keeper)
		show(player)
	end

	remote_tell:FireAllClients(headline())
	players = {}

	local function _31()
		round.stage = Stage_Waiting
		rivet_synced(1)
		round.playing = {}
		rivet_synced(1)
		maybe_start()
	end

	pause(6, _31)
end

function pause(seconds: number, then_)
	waits += 1
	local this_wait: number = waits
	round.seconds = seconds
	rivet_synced(1)

	task.spawn(rivet_thread("`spawn` at round.rivet:231", @native function()
		while round.seconds > 0 do
			task.wait(1)

			if waits ~= this_wait then
				return
			end

			round.seconds -= 1
			rivet_synced(1)
		end

		then_()
	end))
end

@native local function flare()
	local singed = holder

	if singed == nil then
		return
	end

	holder = nil

	do
		local _32 = players
		local _33 = 0

		for _34 = 1, #_32 do
			local p = _32[_34]

			if p ~= singed then
				_33 += 1
				_32[_33] = p
			end
		end

		for _34 = #_32, _33 + 1, -1 do
			_32[_34] = nil
		end
	end

	round.playing = names(players)
	rivet_synced(1)
	table.insert(round.out, singed.DisplayName)
	rivet_synced(1)
	round.holder = nil
	rivet_synced(1)
	round.flaring = false
	rivet_synced(1)
	local keeper: {any}? = Keeper.saves[singed]

	if keeper ~= nil then
		keeper.singed += 1
		rivet_dirty(Keeper, keeper)
	end

	remote_tell:FireClient(singed, "The cinder flared in your hands!")

	for _, p in players do
		local keeper: {any}? = Keeper.saves[p]

		if keeper ~= nil then
			keeper.coins += 5
			rivet_show(rivet_shows[3])
			rivet_dirty(Keeper, keeper)
			keeper.flares += 1
			rivet_dirty(Keeper, keeper)
			show(p)
		end
	end

	if #players == 1 then
		win(players[1])
		return
	end

	round.stage = {"Flared", singed.DisplayName}
	rivet_synced(1)

	local function _35()
		local players_len: number = #players

		if players_len >= 2 then
			local _36 = players
			local _37 = math.random(1, players_len)
			light(_36[_37] or rivet_past_end(_36, _37), math.random(8, 14))
		end
	end

	pause(3, _35)
end

@native local function leaving(player)
	do
		local _38 = ready_players
		local _39 = 0

		for _40 = 1, #_38 do
			local p = _38[_40]

			if p ~= player then
				_39 += 1
				_38[_39] = p
			end
		end

		for _40 = #_38, _39 + 1, -1 do
			_38[_40] = nil
		end
	end

	round.ready = names(ready_players)
	rivet_synced(1)

	if not has(players, player) then
		return
	end

	local near: {any} = others(player)

	do
		local _41 = players
		local _42 = 0

		for _43 = 1, #_41 do
			local p = _41[_43]

			if p ~= player then
				_42 += 1
				_41[_42] = p
			end
		end

		for _43 = #_41, _42 + 1, -1 do
			_41[_43] = nil
		end
	end

	round.playing = names(players)
	rivet_synced(1)

	if #players == 1 then
		win(players[1])
		return
	end

	if #players == 0 then
		round.stage = Stage_Waiting
		rivet_synced(1)
		return
	end

	if holder == player then
		local _44 = pass_to(near, nil)
		local _45 = _44[1]

		if _45 == "To" then
			local name = _44[2]
			holder = player_named(name)
		else
			local _46 = players
			local _47 = math.random(1, #players)
			holder = _46[_47] or rivet_past_end(_46, _47)
		end

		gave = nil
		local _48 = round
		local _49
		local it____ = holder

		if it____ ~= nil then
			_49 = it____.DisplayName
		else
			_49 = nil
		end

		_48.holder = _49
		rivet_synced(1)
	end
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:318", function(player)
	leaving(player)
end, true))

local function burn(cinder)
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:324", @native function(dt: number)
		if round.stage == Stage_Burning then
			fuse -= dt
			round.flaring = fuse <= 3
			rivet_synced(1)

			if fuse <= 0 then
				flare()
			end
		end

		local over: vector?
		local h = holder

		if h ~= nil then
			over = root_of(h)
		else
			over = nil
		end

		cinder.Position = if over ~= nil then over + Vector3.new(0, 4, 0) else BRAZIER
	end, true)), cinder)
end

local _, cinder = build_courtyard()
burn(cinder)
rivet_saved_start({Keeper})
return nil
