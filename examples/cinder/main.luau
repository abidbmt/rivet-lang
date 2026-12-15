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
	local map, files, shift = "1 0 1648 161 1658 0 1659 1 1660 2 1661 3 1662 4 1663 5 1664 6 1665 7 1666 8 1667 9 1668 10 1669 11 1670 12 1671 13 1672 16 1674 21 1675 22 1681 23 1682 24 1683 25 1684 26 1685 28 1689 29 1691 30 1692 31 1693 32 1694 33 1695 34 1696 35 1697 29 1700 38 1702 39 1703 40 1704 41 1705 42 1706 43 1707 44 1708 45 1709 38 1712 48 1714 49 1715 50 1716 51 1717 52 1718 53 1719 54 1720 55 1721 48 1724 58 1726 59 1727 60 1728 61 1729 62 1730 63 1731 64 1732 58 1735 67 1736 68 1737 69 1738 70 1739 71 1740 72 1741 73 1742 74 1743 75 1745 76 1746 77 1755 67 1757 80 1759 81 1760 82 1761 83 1762 84 1763 85 1764 86 1765 80 1769 28 1771 90 1772 91 1773 92 1775 94 1777 95 1778 96 1779 97 1780 98 1781 99 1782 100 1783 101 1784 94 1787 105 1788 106 1789 107 1791 109 1793 110 1794 111 1795 112 1796 113 1797 114 1798 115 1799 116 1800 109 1802 119 1803 120 1804 121 1805 122 1806 123 1807 124 1808 125 1810 127 1811 128 1820 119 1822 131 1824 132 1825 133 1826 134 1827 135 1828 136 1829 137 1830 138 1831 131 1834 142 1835 143 1836 144 1837 145 1838 146 1839 147 1840 148 1841 149 1842 150 1843 151 1845 153 1846 154 1854 155 1864 142 1865 158 1866 142 1868 161 1878 162 1890 165 1903 199 1904 200 1905 201 1907 203 1908 204 1909 205 1910 206 1913 209 1930 210 1934 214 1937 215 1938 216 1942 220 1945 221 1946 222 1950 226 1962 227 1966 226 1968 230 1969 231 1973 232 1974 231 1975 233 1976 231 1978 234 1979 231 1981 235 1982 231 1983 230 1985 240 1986 241 1987 240 1989 244 1990 245 1991 244 1993 259 1994 260 1997 261 2000 264 2001 265 2004 268 2006 270 2007 271 2010 274 2011 271 2013 357 2016 360 2017 361 2021 362 2022 361 2023 363 2024 361 2025 364 2026 361 2028 365 2029 361 2031 366 2032 361 2033 360 2035 370 2036 371 2037 372 2038 373 2039 374 2040 375 2042 377 2043 378 2044 379 2045 380 2049 384 2050 380 2052 387 2053 388 2055 390 2056 391 2060 394 2061 391 2063 397 2064 398 2078 397 2080 402 2081 403 2082 404 2083 405 2084 406 2086 407 2088 408 2092 412 2093 413 2094 414 2096 416 2097 417 2098 418 2102 422 2103 423 2105 424 2107 425 2110 427 2111 428 2114 429 2119 433 2124 437 2125 438 2126 439 2129 442 2130 443 2131 444 2133 445 2136 447 2137 448 2138 449 2140 451 2141 452 2144 455 2145 456 2147 457 2150 460 2154 463 2158 468 2159 470 2160 471 2161 472 2164 475 2165 476 2183 477 2185 478 2188 481 2189 482 2191 483 2194 469 2206 487 2207 488 2208 489 2210 491 2211 492 2212 493 2215 496 2230 497 2233 500 2234 497 2236 503 2237 504 2238 505 2239 506 2243 510 2244 506 2246 514 2247 516 2248 517 2249 518 2252 521 2263 523 2267 525 2273 526 2274 527 2275 528 2277 529 2279 531 2283 515 2295 536 2296 537 2298 538 2300 539 2302 540 2303 542 2306 543 2309 544 2314 547 2315 548 2317 550 2318 551 2320 552 2322 553 2328 558 2329 559 2330 560 2331 561 2334 563 2335 564 2336 565 2338 567 2339 568 2342 571 2346 574 2350 579 2351 580 2357 581 2359 582 2377 583 2379 584 2381 585 2383 586 2385 588 2388 589 2392 592 2394 594 2395 595 2398 596 2401 597 2406 601 2407 602 2408 603 2411 606 2414 608 2415 609 2418 610 2427 616 2428 617 2446 618 2449 620 2450 621 2453 624 2455 625 2473 626 2476 628 2477 629 2478 630 2481 633 2482 634 2484 635 2487 638 2488 639 2493 640 2495 641 2500 644 2501 645 2516 649 2517 650 2520 654 2521 655 2522 656 2523 657 2524 658 2527 660 2528 661 2532 665 2541 666 2545 974 2546 975 2547 0", {"look.rivet", 0, "courtyard.rivet", 13, "keeper.rivet", 159, "rules.rivet", 171, "rivet/note.rivet", 318, "round.rivet", 332, "screen.rivet", 763, "main.rivet", 970}, debug.info(1, "l") - 16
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

local Keeper = rivet_saved("Keeper", function()
	return {wins = 0, coins = 0, rounds = 0, flares = 0, singed = 0}
end, {
	{"wins", "int", nil},
	{"coins", "int", nil},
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

Keeper.loaded:Connect(rivet_thread("`on` at keeper.rivet:2", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _13 = Instance.new("Folder")
		_13.Name = "leaderstats"
		_13.Parent = rivet_player
		rivet_board = _13
	end

	do
		local _14 = Instance.new("IntValue")
		_14.Name = "Wins"

		local function _15()
			_14.Value = rivet_it.wins
		end

		rivet_follow(_14, _15, rivet_shows[4])
		_14.Parent = rivet_board
	end

	do
		local _16 = Instance.new("IntValue")
		_16.Name = "Coins"

		local function _17()
			_16.Value = rivet_it.coins
		end

		rivet_follow(_16, _17, rivet_shows[3])
		_16.Parent = rivet_board
	end
end, true))

@native local function pass_to(near: {any}, gave: string?)
	local best: {any}? = nil
	local back: {any}? = nil

	for _, n: {any} in near do
		if n.name == gave then
			back = n
			continue
		end

		local _18 = n.studs
		local _20
		local it_: {any}? = best

		if it_ ~= nil then
			_20 = it_.studs
		else
			_20 = nil
		end

		local _19 = _20

		if _19 == nil then
			_19 = math.huge
		end

		if _18 < _19 then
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
		local _21 = back

		if _21 == nil then
			return Pass_Nobody
		end

		nearest = _21
	end

	local _22 = nearest.name
	local _23 = math.round(nearest.studs)
	if _23 * 0 ~= 0 then rivet_whole("math.round") end
	return {"TooFar", _22, _23}
end

local function pass_text(pass_: {any})
	local _24 = pass_[1]

	if _24 == "To" then
		local name = pass_[2]
		return `To {name}`
	elseif _24 == "Nobody" then
		return "Nobody else is in the ring"
	elseif _24 == "TooFar" then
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
	local _25 = round.stage
	local _26 = _25[1]

	if _26 == "Waiting" then
		return "Press Play to join the next round"
	elseif _26 == "Starting" then
		return `The next round starts in {round.seconds}`
	elseif _26 == "Burning" then
		return if round.flaring then "The cinder flares!" else `{round.holder or "Nobody"} holds the cinder`
	elseif _26 == "Flared" then
		local singed = _25[2]
		return `{singed} is singed!`
	else
		local by = _25[2]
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
	local it___
	local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it__ ~= nil then
		it___ = rivet_child_sure(it__, "HumanoidRootPart")
	else
		it___ = nil
	end

	if it___ ~= nil then
		return it___.Position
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

	local _27 = players
	local _28 = math.random(1, #players)
	light(_27[_28] or rivet_past_end(_27, _28), math.random(8, 14))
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

	task.spawn(rivet_thread("`spawn` at round.rivet:115", @native function()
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
			local _29 = ready_players
			local _30 = 0

			for _31 = 1, #_29 do
				local p = _29[_31]

				if p ~= player then
					_30 += 1
					_29[_30] = p
				end
			end

			for _31 = #_29, _30 + 1, -1 do
				_29[_31] = nil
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

	local _32 = others(player)
	local _33
	local it____ = gave

	if it____ ~= nil then
		_33 = it____.DisplayName
	else
		_33 = nil
	end

	local to: {any} = pass_to(_32, _33)
	local _34 = to[1]

	if _34 == "To" then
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
	end

	remote_tell:FireAllClients(headline())
	players = {}

	local function _35()
		round.stage = Stage_Waiting
		rivet_synced(1)
		round.playing = {}
		rivet_synced(1)
		maybe_start()
	end

	pause(6, _35)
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
		local _36 = players
		local _37 = 0

		for _38 = 1, #_36 do
			local p = _36[_38]

			if p ~= singed then
				_37 += 1
				_36[_37] = p
			end
		end

		for _38 = #_36, _37 + 1, -1 do
			_36[_38] = nil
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
		end
	end

	if #players == 1 then
		win(players[1])
		return
	end

	round.stage = {"Flared", singed.DisplayName}
	rivet_synced(1)

	local function _39()
		local players_len: number = #players

		if players_len >= 2 then
			local _40 = players
			local _41 = math.random(1, players_len)
			light(_40[_41] or rivet_past_end(_40, _41), math.random(8, 14))
		end
	end

	pause(3, _39)
end

@native local function leaving(player)
	do
		local _42 = ready_players
		local _43 = 0

		for _44 = 1, #_42 do
			local p = _42[_44]

			if p ~= player then
				_43 += 1
				_42[_43] = p
			end
		end

		for _44 = #_42, _43 + 1, -1 do
			_42[_44] = nil
		end
	end

	round.ready = names(ready_players)
	rivet_synced(1)

	if not has(players, player) then
		return
	end

	local near: {any} = others(player)

	do
		local _45 = players
		local _46 = 0

		for _47 = 1, #_45 do
			local p = _45[_47]

			if p ~= player then
				_46 += 1
				_45[_46] = p
			end
		end

		for _47 = #_45, _46 + 1, -1 do
			_45[_47] = nil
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
		local _48 = pass_to(near, nil)
		local _49 = _48[1]

		if _49 == "To" then
			local name = _48[2]
			holder = player_named(name)
		else
			local _50 = players
			local _51 = math.random(1, #players)
			holder = _50[_51] or rivet_past_end(_50, _51)
		end

		gave = nil
		local _52 = round
		local _53
		local it_____ = holder

		if it_____ ~= nil then
			_53 = it_____.DisplayName
		else
			_53 = nil
		end

		_52.holder = _53
		rivet_synced(1)
	end
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:317", function(player)
	leaving(player)
end, true))

local function burn(cinder)
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:323", @native function(dt: number)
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
