--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1828 239 1838 0 1840 3 1841 18 1842 19 1843 18 1844 20 1845 18 1846 21 1847 18 1848 22 1849 18 1850 23 1851 18 1852 24 1853 18 1854 25 1855 18 1856 26 1857 18 1858 27 1859 18 1860 28 1861 18 1862 29 1863 18 1864 30 1865 18 1866 3 1869 36 1870 37 1871 36 1872 38 1873 36 1874 39 1875 36 1876 40 1877 36 1878 41 1879 36 1880 42 1881 36 1882 43 1883 36 1884 44 1885 36 1886 45 1887 36 1888 46 1889 36 1890 47 1891 36 1892 48 1893 36 1894 3 1897 53 1898 3 1900 69 1901 70 1902 71 1903 70 1905 75 1906 76 1909 77 1910 76 1911 78 1912 76 1913 79 1914 76 1915 75 1917 84 1918 85 1920 87 1921 88 1923 90 1924 91 1928 95 1929 91 1931 99 1932 100 1933 99 1935 104 1936 105 1937 104 1939 110 1940 111 1941 110 1943 114 1944 115 1946 117 1947 118 1950 121 1951 118 1953 124 1954 125 1955 124 1957 177 1958 178 1959 179 1960 180 1961 181 1962 182 1963 183 1964 184 1965 185 1966 186 1968 188 1969 189 1972 190 1973 189 1974 191 1975 189 1976 192 1977 189 1978 188 1980 196 1981 197 1982 198 1983 197 1984 199 1985 197 1986 200 1987 197 1988 196 1990 205 1991 206 1992 207 1998 206 1999 208 2005 206 2006 209 2013 206 2014 210 2020 206 2021 211 2026 206 2027 212 2033 206 2034 213 2040 206 2041 214 2047 206 2048 215 2053 206 2054 216 2060 206 2061 217 2066 206 2067 218 2073 206 2074 205 2076 239 2077 249 2078 239 2090 240 2102 247 2115 254 2116 255 2122 257 2123 258 2124 259 2127 262 2130 263 2134 264 2136 265 2138 266 2139 267 2140 268 2141 269 2142 268 2144 273 2145 274 2146 275 2149 276 2156 280 2157 281 2158 282 2160 284 2161 285 2162 286 2163 287 2166 290 2169 294 2170 295 2171 296 2175 337 2177 338 2179 339 2181 341 2182 343 2183 344 2185 347 2186 348 2188 349 2191 351 2192 352 2197 357 2198 358 2199 359 2202 362 2203 363 2206 366 2208 368 2209 369 2212 372 2213 373 2214 372 2216 376 2240 378 2241 379 2244 382 2250 384 2253 385 2256 386 2260 377 2263 391 2264 392 2265 393 2268 396 2272 397 2273 398 2276 401 2280 405 2281 406 2287 407 2288 406 2290 410 2291 411 2293 413 2294 414 2295 415 2298 418 2304 419 2305 421 2308 422 2311 425 2315 432 2319 435 2320 436 2323 439 2324 440 2327 444 2328 445 2329 446 2332 449 2334 451 2335 452 2337 453 2340 454 2341 455 2344 452 2346 459 2349 460 2352 462 2356 465 2359 467 2360 468 2364 471 2367 474 2368 475 2370 476 2371 477 2374 481 2375 482 2376 483 2377 484 2378 485 2379 486 2380 488 2385 489 2387 490 2388 491 2389 492 2390 493 2391 494 2392 495 2393 496 2394 489 2398 488 2399 500 2401 502 2402 503 2405 506 2406 503 2408 510 2409 511 2411 513 2412 514 2413 515 2414 516 2417 519 2418 520 2422 525 2423 526 2424 527 2425 528 2426 529 2428 530 2431 533 2432 534 2433 535 2435 537 2436 538 2437 539 2440 542 2441 543 2442 544 2443 545 2448 637 2449 638 2455 639 2456 640 2457 641 2458 642 2459 644 2463 645 2465 646 2466 647 2467 648 2468 649 2469 650 2470 651 2471 645 2474 654 2476 655 2477 656 2478 657 2479 658 2480 659 2481 660 2482 654 2485 663 2487 664 2488 665 2489 666 2490 667 2491 668 2492 669 2493 663 2496 672 2498 673 2499 674 2500 675 2501 676 2502 677 2503 678 2504 672 2507 681 2509 682 2510 683 2511 684 2512 685 2513 686 2514 687 2515 681 2518 690 2520 691 2521 692 2522 693 2523 694 2524 695 2525 696 2526 690 2529 699 2531 700 2532 701 2533 702 2534 703 2535 704 2536 705 2537 699 2540 708 2544 709 2545 710 2546 711 2547 712 2548 713 2549 714 2550 708 2553 717 2555 718 2556 719 2557 720 2558 721 2559 722 2560 723 2561 717 2564 726 2566 727 2567 728 2568 729 2569 730 2570 731 2571 732 2572 726 2575 735 2577 736 2578 737 2579 738 2580 739 2581 740 2582 741 2583 742 2584 735 2587 745 2588 746 2589 747 2590 748 2591 749 2592 750 2593 751 2595 752 2596 753 2607 745 2609 756 2611 757 2612 758 2613 759 2614 760 2615 761 2616 762 2617 756 2621 644 2623 766 2624 767 2625 768 2626 769 2629 772 2633 776 2634 777 2635 778 2636 779 2637 780 2638 781 2639 782 2640 783 2642 785 2643 786 2652 777 2655 790 2656 791 2657 792 2658 793 2659 794 2660 795 2661 796 2662 797 2663 798 2664 799 2665 802 2666 790 2668 805 2669 806 2673 807 2675 808 2676 809 2677 810 2678 811 2679 812 2680 813 2681 807 2684 816 2686 817 2687 818 2688 819 2689 820 2690 821 2691 822 2692 816 2695 825 2697 826 2698 827 2699 828 2700 829 2701 830 2702 831 2703 825 2707 806 2710 1077 2711 1078 2712 0", {"rules.rivet", 0, "look.rivet", 174, "rivet/note.rivet", 220, "collector.rivet", 234, "rivet/round.rivet", 279, "auction.rivet", 298, "hall.rivet", 631, "screen.rivet", 834, "main.rivet", 1073}, debug.info(1, "l") - 11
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

local function rivet_every(seconds: number, turn: () -> (), ...): () -> ()
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`, 2)
	end

	return function()
		local start, n = os.clock(), 1

		while true do
			task.wait(start + n * seconds - os.clock())
			local ok, message = pcall(turn)

			if not ok then
				task.spawn(error, message, 0)
			end

			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end
end

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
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

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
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
		buffer.writeu8(out, at, a1.curio)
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
			buffer.writeu8(out, at, v3.curio)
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

local Collector = rivet_saved("Collector", function()
	return {coins = 200, owned = {}, bought = 0, paid = 0}
end, {
	{"coins", "int", nil},
	{"owned", {key = {cases = {"Teacup", "Pocketwatch", "Snowglobe", "Compass", "MusicBox", "Telescope", "Hourglass", "Globe", "Lantern", "Astrolabe", "Crown", "DragonEgg"}}, map = "int"}, nil},
	{"bought", "int", nil},
	{"paid", "int", nil},
}, rivet_dirty)

Collector.remote = rivet_mirror_remote("Collector")
local chair

local function Curio_name(self: number)
	if self == 0 then
		return "Porcelain teacup"
	elseif self == 1 then
		return "Brass pocketwatch"
	elseif self == 2 then
		return "Snowglobe"
	elseif self == 3 then
		return "Ship's compass"
	elseif self == 4 then
		return "Music box"
	elseif self == 5 then
		return "Telescope"
	elseif self == 6 then
		return "Hourglass"
	elseif self == 7 then
		return "Old globe"
	elseif self == 8 then
		return "Storm lantern"
	elseif self == 9 then
		return "Astrolabe"
	elseif self == 10 then
		return "Jewelled crown"
	else
		return "Dragon egg"
	end
end

@native local function Curio_worth(self: number)
	if self == 0 then
		return 40
	elseif self == 1 then
		return 60
	elseif self == 2 then
		return 80
	elseif self == 3 then
		return 90
	elseif self == 4 then
		return 140
	elseif self == 5 then
		return 180
	elseif self == 6 then
		return 220
	elseif self == 7 then
		return 260
	elseif self == 8 then
		return 320
	elseif self == 9 then
		return 500
	elseif self == 10 then
		return 700
	else
		return 1000
	end
end

local function Curio_all()
	return {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}
end

local function rarity(curio: number)
	local w: number = Curio_worth(curio)
	return if w >= 500 then 2 else if w >= 140 then 1 else 0
end

@native local function weight(curio: number)
	local _1 = rarity(curio)

	if _1 == 0 then
		return 14
	elseif _1 == 1 then
		return 7
	else
		return 3
	end
end

@native local function pick(roll: number)
	local left: number = roll

	for _, curio: number in Curio_all() do
		left = left - weight(curio)

		if left <= 0 then
			return curio
		end
	end

	return 11
end

local function opening(curio: number)
	return Curio_worth(curio) // 40 * 10
end

local function next_bid(bid_: number, curio: number, raise: number)
	return math.max(bid_, opening(curio) - 10) + raise
end

local function marrow_bids(bid_: number, leads: boolean, limit: number, curio: number, seconds: number, roll: number)
	return not leads and next_bid(bid_, curio, 10) <= limit and (roll <= 45 or seconds <= 3)
end

@native local function collection_worth(owned: {any})
	local total: number = 0

	for curio: number, count: number in owned do
		total = total + Curio_worth(curio) * count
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

local function rarity_color(curio: number)
	local _2 = rarity(curio)

	if _2 == 0 then
		return LIGHT
	elseif _2 == 1 then
		return Color3.fromRGB(110, 170, 255)
	else
		return Color3.fromRGB(255, 150, 60)
	end
end

local function rarity_name(r: number)
	if r == 0 then
		return "Common"
	elseif r == 1 then
		return "Rare"
	else
		return "Legendary"
	end
end

local function curio_part(curio: number)
	if curio == 0 then
		local _3 = Instance.new("Part")
		_3.Shape = Enum.PartType.Cylinder
		_3.Size = Vector3.new(1.2, 1.6, 1.6)
		_3.Color = Color3.fromRGB(245, 245, 250)
		_3.Material = Enum.Material.SmoothPlastic
		return _3
	elseif curio == 1 then
		local _4 = Instance.new("Part")
		_4.Shape = Enum.PartType.Cylinder
		_4.Size = Vector3.new(0.4, 2, 2)
		_4.Color = BRASS
		_4.Material = Enum.Material.Metal
		return _4
	elseif curio == 2 then
		local _5 = Instance.new("Part")
		_5.Shape = Enum.PartType.Ball
		_5.Size = Vector3.new(2.2, 2.2, 2.2)
		_5.Color = Color3.fromRGB(200, 230, 255)
		_5.Material = Enum.Material.Glass
		_5.Transparency = 0.3
		return _5
	elseif curio == 3 then
		local _6 = Instance.new("Part")
		_6.Shape = Enum.PartType.Cylinder
		_6.Size = Vector3.new(0.6, 2.4, 2.4)
		_6.Color = Color3.fromRGB(150, 110, 60)
		_6.Material = Enum.Material.Wood
		return _6
	elseif curio == 4 then
		local _7 = Instance.new("Part")
		_7.Size = Vector3.new(2.6, 1.6, 1.8)
		_7.Color = Color3.fromRGB(150, 60, 70)
		_7.Material = Enum.Material.Wood
		return _7
	elseif curio == 5 then
		local _8 = Instance.new("Part")
		_8.Shape = Enum.PartType.Cylinder
		_8.Size = Vector3.new(4, 0.9, 0.9)
		_8.Color = BRASS
		_8.Material = Enum.Material.Metal
		return _8
	elseif curio == 6 then
		local _9 = Instance.new("Part")
		_9.Size = Vector3.new(1.4, 2.8, 1.4)
		_9.Color = Color3.fromRGB(230, 200, 130)
		_9.Material = Enum.Material.Glass
		_9.Transparency = 0.2
		return _9
	elseif curio == 7 then
		local _10 = Instance.new("Part")
		_10.Shape = Enum.PartType.Ball
		_10.Size = Vector3.new(2.6, 2.6, 2.6)
		_10.Color = Color3.fromRGB(70, 120, 190)
		_10.Material = Enum.Material.SmoothPlastic
		return _10
	elseif curio == 8 then
		local _11 = Instance.new("Part")
		_11.Size = Vector3.new(1.4, 2.4, 1.4)
		_11.Color = Color3.fromRGB(255, 200, 90)
		_11.Material = Enum.Material.Neon
		return _11
	elseif curio == 9 then
		local _12 = Instance.new("Part")
		_12.Shape = Enum.PartType.Cylinder
		_12.Size = Vector3.new(0.5, 3, 3)
		_12.Color = GOLD
		_12.Material = Enum.Material.Foil
		return _12
	elseif curio == 10 then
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

local function Collector_worth(self: {any})
	return collection_worth(self.owned)
end

Collector.loaded:Connect(rivet_thread("`on` at collector.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _15 = Instance.new("Folder")
		_15.Name = "leaderstats"
		_15.Parent = rivet_player
		rivet_board = _15
	end

	do
		local _16 = Instance.new("IntValue")
		_16.Name = "Coins"

		local function _17()
			_16.Value = rivet_it.coins
		end

		rivet_follow(_16, _17, rivet_shows[5])
		_16.Parent = rivet_board
	end

	do
		local _18 = Instance.new("IntValue")
		_18.Name = "Worth"

		local function _19()
			_18.Value = Collector_worth(rivet_it)
		end

		rivet_follow(_18, _19, rivet_shows[6], rivet_shows[13])
		_18.Parent = rivet_board
	end
end, true))

local function pay(player, curio: number, price: number)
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
	local gain: number = Curio_worth(curio) - price
	local deal: string = if gain > 0 then `{gain} under its worth` else if gain < 0 then `{-gain} over its worth` else "at its worth"
	remote_tell:FireClient(player, `The {Curio_name(curio)} is yours for {price}, {deal}`)
	return true
end

task.spawn(rivet_every(10, rivet_thread("`every` at collector.rivet:39", @native function()
	for _, player in rivet_playing() do
		local collector: {any}? = Collector.saves[player]

		if collector ~= nil then
			collector.coins += 10
			rivet_show(rivet_shows[5])
			rivet_dirty(Collector, collector)
		end
	end
end, true)))

@native local function count_down(seconds: number, shown)
	local ends: number = os.clock() + seconds
	local left: number = seconds

	while left > 0 do
		shown(left)
		task.wait(ends - (left - 1) - os.clock())
		left -= 1
	end

	shown(0)
end

@native local function wait_for_players(count: number)
	while #rivet_playing() < count do
		task.wait(1)
	end
end

local lot: {any} = {number = 0, curio = 0, stage = Stage_Waiting, bid = 0, leader = nil, seconds = 0}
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

local function bid(player, rivet_b)
	if not remote_bid_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local raise
	raise, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if raise == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b

	if raise ~= 10 and raise ~= 50 and raise ~= 100 then
		return
	end

	local collector: {any} = Collector.saves[player]

	if collector == nil then
		return
	end

	local _20 = take_bid(player.DisplayName, collector.coins, raise)

	if type(_20) ~= "table" then
		leading = player
	else
		local why = _20[2]
		remote_tell:FireClient(player, why)
	end
end

remote_bid.OnServerEvent:Connect(rivet_thread("remote `bid`", bid, true, nil, 1))
rivet_said[1] = {"bid", rivet_unpack.bid, "v"}

@native local function tick()
	if lot.stage ~= Stage_Open then
		return
	end

	local lot_bid: number = lot.bid
	local lot_curio: number = lot.curio

	if marrow_bids(lot_bid, lot.leader == "Old Marrow", marrow_limit, lot_curio, lot.seconds, math.random(1, 100)) then
		place("Old Marrow", next_bid(lot_bid, lot_curio, 10))
		leading = nil
	end

	lot.seconds -= 1
	rivet_synced(1)
end

local function ranked(rows: {any})
	local function _21(a: {any}, b: {any})
		return a.worth > b.worth
	end

	rivet_sort(rows, _21)
	rivet_synced(3)
	return rows
end

@native local function refresh_board(gone)
	local rows: {any} = {}

	for _, player in rivet_playing() do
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

Collector.loaded:Connect(rivet_thread("`on` at auction.rivet:137", function()
	refresh_board(nil)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at auction.rivet:141", function(player)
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

local function open_lot(curio: number)
	lot = {number = lot.number + 1, curio = curio, stage = Stage_Open, seconds = 15, bid = 0, leader = nil}
	rivet_synced(1)
	leading = nil
	marrow_limit = Curio_worth(curio) * math.random(55, 115) // 100
end

local function show_curio(curio: number, hall)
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
			local _22 = Instance.new("TextLabel")
			_22.Text = Curio_name(curio)
			_22.Size = UDim2.new(1, 0, 1, 0)
			_22.BackgroundTransparency = 1
			_22.TextColor3 = rarity_color(curio)
			_22.TextStrokeTransparency = 0.3
			_22.TextScaled = true
			_22.Font = Enum.Font.Fantasy
			_22.Parent = billboardgui
		end
	end

	billboardgui.Parent = shown
	shown.Parent = hall

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at auction.rivet:204", @native function(dt: number)
		shown.CFrame *= CFrame.Angles(0, dt * 0.8, 0)
	end, true)), shown)

	return shown
end

local function strike(gavel)
	local up: CFrame = gavel.CFrame

	task.spawn(rivet_thread("`spawn` at auction.rivet:215", @native function()
		for step = 1, 4 do
			gavel.CFrame = up * CFrame.Angles(0, 0, math.rad(-step * 12))
			task.wait(0.03)
		end

		task.wait(0.15)
		gavel.CFrame = up
	end))
end

local function run_auction(hall, gavel)
	task.spawn(rivet_thread("`spawn` at auction.rivet:228", @native function()
		while true do
			if #rivet_playing() == 0 then
				lot.stage = Stage_Waiting
				rivet_synced(1)
				wait_for_players(1)
			end

			local curio: number = pick(math.random(1, 100))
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
			local _23 = Instance.new("Part")
			_23.Name = "Floor"
			_23.Size = Vector3.new(90, 2, 90)
			_23.CFrame = CFrame.new(0, -1, 0)
			_23.Color = FLOOR
			_23.Material = Enum.Material.WoodPlanks
			_23.Anchored = true
			_23.Parent = hall
		end

		do
			local _24 = Instance.new("Part")
			_24.Name = "Back"
			_24.Size = Vector3.new(90, 30, 2)
			_24.CFrame = CFrame.new(0, 15, -45)
			_24.Color = WALL
			_24.Material = Enum.Material.Plaster
			_24.Anchored = true
			_24.Parent = hall
		end

		do
			local _25 = Instance.new("Part")
			_25.Name = "Front"
			_25.Size = Vector3.new(90, 30, 2)
			_25.CFrame = CFrame.new(0, 15, 45)
			_25.Color = WALL
			_25.Material = Enum.Material.Plaster
			_25.Anchored = true
			_25.Parent = hall
		end

		do
			local _26 = Instance.new("Part")
			_26.Name = "Left"
			_26.Size = Vector3.new(2, 30, 90)
			_26.CFrame = CFrame.new(-45, 15, 0)
			_26.Color = WALL
			_26.Material = Enum.Material.Plaster
			_26.Anchored = true
			_26.Parent = hall
		end

		do
			local _27 = Instance.new("Part")
			_27.Name = "Right"
			_27.Size = Vector3.new(2, 30, 90)
			_27.CFrame = CFrame.new(45, 15, 0)
			_27.Color = WALL
			_27.Material = Enum.Material.Plaster
			_27.Anchored = true
			_27.Parent = hall
		end

		do
			local _28 = Instance.new("Part")
			_28.Name = "Stage"
			_28.Size = Vector3.new(40, 2, 16)
			_28.CFrame = CFrame.new(0, 1, -34)
			_28.Color = OAK
			_28.Material = Enum.Material.WoodPlanks
			_28.Anchored = true
			_28.Parent = hall
		end

		do
			local _29 = Instance.new("Part")
			_29.Name = "Curtain"
			_29.Size = Vector3.new(40, 26, 1)
			_29.CFrame = CFrame.new(0, 15, -43.5)
			_29.Color = VELVET
			_29.Material = Enum.Material.Fabric
			_29.Anchored = true
			_29.Parent = hall
		end

		local PLINTH_Y: number = PLINTH.Y

		do
			local _30 = Instance.new("Part")
			_30.Name = "Plinth"
			_30.Size = Vector3.new(4, PLINTH_Y - 2, 4)
			_30.CFrame = CFrame.new(PLINTH.X, (PLINTH_Y + 2) / 2, PLINTH.Z)
			_30.Color = VELVET
			_30.Material = Enum.Material.Fabric
			_30.Anchored = true
			_30.Parent = hall
		end

		do
			local _31 = Instance.new("Part")
			_31.Name = "Rim"
			_31.Size = Vector3.new(4.6, 0.3, 4.6)
			_31.CFrame = CFrame.new(PLINTH - Vector3.new(0, 0.15, 0))
			_31.Color = BRASS
			_31.Material = Enum.Material.Metal
			_31.Anchored = true
			_31.Parent = hall
		end

		do
			local _32 = Instance.new("Part")
			_32.Name = "Lectern"
			_32.Size = Vector3.new(4, 4, 2.5)
			_32.CFrame = CFrame.new(10, 4, -32)
			_32.Color = OAK
			_32.Material = Enum.Material.Wood
			_32.Anchored = true
			_32.Parent = hall
		end

		do
			local _33 = Instance.new("Part")
			_33.Name = "Block"
			_33.Shape = Enum.PartType.Cylinder
			_33.Size = Vector3.new(0.4, 1.6, 1.6)
			_33.CFrame = CFrame.new(10, 6.2, -32) * CFrame.Angles(0, 0, math.rad(90))
			_33.Color = FLOOR
			_33.Material = Enum.Material.Wood
			_33.Anchored = true
			_33.Parent = hall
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
				local _34 = Instance.new("SpotLight")
				_34.Color = GOLD
				_34.Brightness = 6
				_34.Range = 30
				_34.Angle = 40
				_34.Face = Enum.NormalId.Bottom
				_34.Parent = part
			end
		end

		part.Parent = hall

		do
			local _35 = Instance.new("SpawnLocation")
			_35.Size = Vector3.new(8, 1, 8)
			_35.CFrame = CFrame.new(0, 0.5, 30)
			_35.Color = OAK
			_35.Material = Enum.Material.WoodPlanks
			_35.Anchored = true
			_35.Neutral = true
			_35.Parent = hall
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
				local _36 = Instance.new("PointLight")
				_36.Color = GOLD
				_36.Brightness = 2
				_36.Range = 40
				_36.Parent = part_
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
			local _37 = Instance.new("Part")
			_37.Name = "Seat"
			_37.Size = Vector3.new(3, 0.6, 3)
			_37.CFrame = CFrame.new(at + Vector3.new(0, 1.6, 0))
			_37.Color = VELVET
			_37.Material = Enum.Material.Fabric
			_37.Anchored = true
			_37.Parent = model
		end

		do
			local _38 = Instance.new("Part")
			_38.Name = "Back"
			_38.Size = Vector3.new(3, 3, 0.5)
			_38.CFrame = CFrame.new(at + Vector3.new(0, 3.2, 1.3))
			_38.Color = VELVET
			_38.Material = Enum.Material.Fabric
			_38.Anchored = true
			_38.Parent = model
		end

		do
			local _39 = Instance.new("Part")
			_39.Name = "Legs"
			_39.Size = Vector3.new(2.6, 1.3, 2.6)
			_39.CFrame = CFrame.new(at + Vector3.new(0, 0.65, 0))
			_39.Color = OAK
			_39.Material = Enum.Material.Wood
			_39.Anchored = true
			_39.Parent = model
		end
	end

	model.Parent = hall
end

local hall, gavel = build_hall()
run_auction(hall, gavel)
rivet_saved_start({Collector})

return {
	["rules"] = {
		rarity = rarity,
		pick = pick,
		opening = opening,
		next_bid = next_bid,
		marrow_bids = marrow_bids,
		collection_worth = collection_worth,
		title = title,
		Curio = {
			Teacup = 0,
			Pocketwatch = 1,
			Snowglobe = 2,
			Compass = 3,
			MusicBox = 4,
			Telescope = 5,
			Hourglass = 6,
			Globe = 7,
			Lantern = 8,
			Astrolabe = 9,
			Crown = 10,
			DragonEgg = 11,
			name = Curio_name,
			worth = Curio_worth,
			all = Curio_all,
		},
		Rarity = {
			Common = 0,
			Rare = 1,
			Legendary = 2,
		},
	},
	["look"] = {
		rarity_color = rarity_color,
		rarity_name = rarity_name,
		curio_part = curio_part,
	},
	["collector"] = {
		pay = pay,
	},
	["auction"] = {
		take_bid = take_bid,
		ranked = ranked,
		hammer = hammer,
		run_auction = run_auction,
	},
	["hall"] = {
		build_hall = build_hall,
	},
}
