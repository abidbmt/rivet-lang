--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1717 2 1726 0 1728 118 1738 2 1748 3 1760 8 1773 11 1774 12 1775 13 1776 14 1777 15 1778 16 1779 17 1780 18 1781 19 1782 20 1784 23 1785 24 1786 23 1788 34 1789 40 1790 41 1791 40 1792 42 1793 40 1794 43 1795 40 1796 34 1799 48 1800 49 1801 48 1802 50 1803 48 1804 51 1805 48 1806 34 1809 57 1810 58 1811 57 1812 59 1813 57 1814 60 1815 57 1816 34 1818 66 1819 73 1823 74 1824 73 1826 75 1827 73 1828 76 1829 73 1830 77 1831 73 1832 66 1835 82 1839 83 1840 82 1842 84 1843 82 1844 85 1845 82 1846 86 1847 82 1848 66 1850 105 1851 106 1853 108 1854 109 1857 112 1858 109 1860 116 1861 117 1865 118 1868 121 1869 122 1872 123 1874 124 1879 129 1882 130 1883 131 1887 135 1889 137 1890 138 1893 141 1894 138 1896 146 1897 147 1898 149 1901 150 1905 151 1908 152 1913 157 1914 152 1916 161 1917 162 1918 163 1919 162 1920 164 1921 162 1922 165 1923 162 1924 166 1925 162 1926 161 1928 170 1929 171 1930 172 1931 171 1932 173 1933 171 1934 174 1935 171 1936 175 1937 171 1938 170 1940 179 1941 180 1942 179 1944 233 1945 234 1946 233 1948 238 1949 239 1950 238 1952 242 1953 243 1954 245 1958 246 1960 247 1961 248 1962 249 1963 250 1964 251 1965 252 1966 253 1967 246 1970 256 1972 257 1973 258 1974 259 1975 260 1976 261 1977 262 1978 256 1981 265 1983 266 1984 267 1985 268 1986 269 1987 270 1988 271 1989 265 1992 274 1994 275 1995 276 1996 277 1997 278 1998 279 1999 280 2000 274 2004 245 2006 284 2007 285 2008 286 2009 287 2012 290 2014 291 2015 292 2016 293 2017 294 2018 295 2019 296 2020 297 2021 298 2022 290 2025 302 2026 303 2028 304 2029 305 2030 306 2031 307 2032 308 2033 309 2034 310 2035 303 2038 314 2039 315 2040 316 2041 315 2042 317 2043 315 2044 318 2045 315 2046 314 2048 323 2049 324 2050 326 2052 327 2053 328 2054 329 2055 330 2056 331 2057 332 2058 333 2059 334 2061 335 2062 336 2068 337 2070 338 2071 339 2072 340 2073 341 2074 342 2075 343 2076 344 2077 337 2081 336 2084 327 2085 349 2086 352 2088 354 2090 355 2092 356 2093 357 2097 326 2098 361 2099 326 2101 364 2102 365 2103 366 2104 367 2105 368 2106 369 2107 370 2108 371 2109 372 2110 373 2111 366 2112 365 2114 377 2118 379 2119 380 2120 382 2121 389 2125 392 2126 393 2127 395 2128 402 2132 411 2133 412 2135 415 2136 416 2138 417 2148 433 2150 446 2151 447 2152 448 2153 449 2155 453 2277 455 2283 457 2284 458 2285 459 2288 462 2301 463 2302 464 2305 467 2306 468 2307 469 2310 472 2315 474 2318 475 2319 476 2320 477 2321 479 2322 487 2325 489 2329 454 2332 493 2333 494 2334 495 2340 496 2343 497 2346 499 2347 500 2352 503 2355 506 2356 507 2357 508 2358 507 2359 509 2360 507 2361 510 2362 507 2363 511 2364 507 2365 506 2367 516 2368 517 2369 518 2372 521 2373 522 2374 523 2377 526 2379 527 2381 529 2382 530 2383 531 2384 532 2389 537 2390 538 2407 537 2409 542 2410 543 2411 544 2412 545 2413 546 2414 548 2416 550 2417 551 2419 552 2422 555 2423 556 2426 559 2427 560 2428 561 2430 563 2431 564 2432 565 2435 568 2437 575 2440 578 2442 580 2443 581 2444 582 2448 586 2450 587 2452 589 2453 590 2456 593 2461 600 2462 601 2463 600 2465 648 2466 649 2467 648 2469 658 2470 659 2471 660 2472 661 2475 662 2478 665 2481 662 2483 670 2484 671 2485 672 2488 671 2490 676 2491 677 2492 676 2494 924 2495 925 2496 0", {"captain.rivet", 0, "look.rivet", 10, "rules.rivet", 31, "rivet/note.rivet", 211, "water.rivet", 225, "race.rivet", 420, "rivet/time.rivet", 646, "screen.rivet", 678, "main.rivet", 920}, debug.info(1, "l") - 10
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
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local rivet_rich_escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

local function rivet_rich(text: string): string
	return (string.gsub(text, "[&<>\"']", rivet_rich_escapes))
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
local remote_launch = Instance.new("RemoteEvent")
remote_launch.Name = "launch"
remote_launch.Parent = rivet_remotes
local remote_synced_stage = Instance.new("RemoteEvent")
remote_synced_stage.Name = "synced_stage"
remote_synced_stage.Parent = rivet_remotes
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

	function rivet_pack.synced_stage(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Entries" then 0 elseif c1 == "Racing" then 1 else 2)
		at += 1

		if c1 == "Entries" then
			if at + 40 > room then
				grow(at + 40)
			end

			at = int(at, a1[2])
			buffer.writef64(out, at, a1[3])
			at += 8
			at = int(at, a1[4])
		elseif c1 == "Racing" then
			if at + 56 > room then
				grow(at + 56)
			end

			at = int(at, a1[2])
			buffer.writef64(out, at, a1[3])
			at += 8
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

-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local rivet_mirrors = nil

local function rivet_mirror_remote(name: string): RemoteEvent
	if rivet_mirrors == nil then
		rivet_mirrors = Instance.new("Folder")
		rivet_mirrors.Name = "RivetSaved"
		rivet_mirrors.Parent = game:GetService("ReplicatedStorage")
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = rivet_mirrors
	return remote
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

Captain.remote = rivet_mirror_remote("Captain")
local buoy, fit, place_name

local function rivet_show_Hull(value: number)
	if value == 0 then
		return "Raft"
	elseif value == 1 then
		return "Sloop"
	else
		return "Clipper"
	end
end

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
		return {rivet_err, `A {rivet_show_Hull(design_hull)} holds {Hull_slots(design_hull)} fittings`}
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

@native local function wind_name(wind: number)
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

local function build_boat(design: {any}, name: string, lane: number)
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
	local count: number = #design.fittings

	do
		for slot: number, fitting: {any} in design.fittings do
			local size_Z: number = size.Z
			local z: number = size_Z / 2 - size_Z * slot / (count + 1)
			local at: CFrame = hull.CFrame * CFrame.new(0, size.Y / 2, z)
			fit(boat_, fitting, at)
		end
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

local stage: {any} = {"Entries", 1, workspace:GetServerTimeNow(), 0}
rivet_syncs[1] = rivet_sync(function() return stage end, function(v) remote_synced_stage:FireAllClients(rivet_pack.synced_stage(v)) end, function(p, v) remote_synced_stage:FireClient(p, rivet_pack.synced_stage(v)) end)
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
		remote_tell:FireClient(player, `{rivet_rich(entry.name)} is already at the dock`)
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
		local name: string = design.name or player.Name .. "'s " .. rivet_show_Hull(design.hull)
		local boat_ = build_boat(design, name, lane)
		table.insert(entries, {player = player, boat = boat_, name = name, lane = lane, speed = speed(design, wind), gust = 1, along = 0, place = 0})
		remote_tell:FireClient(player, `{rivet_rich(name)} waits in lane {lane}, for {price} coins`)
	else
		local why = _22[2]
		remote_tell:FireClient(player, rivet_rich(why))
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

	remote_tell:FireClient(entry.player, `{rivet_rich(entry.name)} came in {rivet_rich(place_name(entry.place))}: +{won} coins`)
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

RunService.Heartbeat:Connect(rivet_thread("`on` at race.rivet:96", @native function(dt: number)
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
	task.spawn(rivet_thread("`spawn` at race.rivet:123", @native function()
		while true do
			wind = math.random(0, 3)
			open = true
			local closes: number = workspace:GetServerTimeNow() + 25

			while workspace:GetServerTimeNow() < closes do
				stage = {"Entries", wind, closes, #entries}
				rivet_synced(1)
				task.wait(1)
			end

			if #entries == 0 then
				continue
			end

			finished = 0
			open = false
			local started: number = workspace:GetServerTimeNow()

			while finished < #entries and workspace:GetServerTimeNow() - started < 60 do
				for _, entry: {any} in entries do
					entry.gust = 0.8 + 0.4 * math.random()
				end

				stage = {"Racing", wind, started, finished, #entries}
				rivet_synced(1)
				task.wait(1)
			end

			open = true

			for _, entry: {any} in entries do
				if entry.place == 0 then
					remote_tell:FireClient(entry.player, `{rivet_rich(entry.name)} did not finish in {60} seconds`)
				end
			end

			stage = {"Finished", winner(), wind}
			rivet_synced(1)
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

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _25 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _25 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _25
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _26 = math.floor(math.max(seconds, 0) + 1e-6)
	if _26 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_26)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _27 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _27 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_27 / scale, places)
end

@native local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

build_lake()
run_races()
rivet_saved_start({Captain})

return {
	["look"] = {
		flag_colors = flag_colors,
	},
	["rules"] = {
		cost = cost,
		check = check,
		speed = speed,
		prize = prize,
		wind_name = wind_name,
		Hull = {
			Raft = 0,
			Sloop = 1,
			Clipper = 2,
			slots = Hull_slots,
			cost = Hull_cost,
			speed = Hull_speed,
		},
		Fitting = {
			name = Fitting_name,
			cost = Fitting_cost,
		},
	},
	["water"] = {
		lane_x = lane_x,
		spot = spot,
		build_lake = build_lake,
		build_boat = build_boat,
	},
	["race"] = {
		place_name = place_name,
		run_races = run_races,
	},
}
