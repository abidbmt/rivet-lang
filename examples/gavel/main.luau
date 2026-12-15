--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 1888 259 1898 0 1900 3 1901 4 1903 6 1904 7 1907 10 1909 12 1910 13 1912 15 1913 16 1917 20 1920 21 1923 24 1924 21 1926 30 1927 45 1928 46 1929 45 1930 47 1931 45 1932 48 1933 45 1934 49 1935 45 1936 50 1937 45 1938 51 1939 45 1940 52 1941 45 1942 53 1943 45 1944 54 1945 45 1946 55 1947 45 1948 56 1949 45 1950 57 1951 45 1952 30 1955 63 1956 64 1957 63 1958 65 1959 63 1960 66 1961 63 1962 67 1963 63 1964 68 1965 63 1966 69 1967 63 1968 70 1969 63 1970 71 1971 63 1972 72 1973 63 1974 73 1975 63 1976 74 1977 63 1978 75 1979 63 1980 30 1983 80 1984 30 1986 96 1987 97 1988 98 1989 97 1991 102 1992 103 1995 104 1996 103 1997 105 1998 103 1999 106 2000 103 2001 102 2003 111 2004 112 2005 111 2007 116 2008 117 2009 116 2011 122 2012 123 2013 122 2015 126 2016 127 2018 129 2019 130 2022 133 2023 130 2025 136 2026 137 2027 136 2029 189 2030 190 2031 191 2032 192 2033 193 2034 194 2035 195 2036 196 2037 197 2038 198 2040 200 2041 201 2044 202 2045 201 2046 203 2047 201 2048 204 2049 201 2050 200 2052 208 2053 209 2054 210 2055 209 2056 211 2057 209 2058 212 2059 209 2060 208 2062 225 2063 226 2064 227 2065 226 2066 228 2067 226 2068 229 2069 226 2070 230 2071 226 2072 231 2073 226 2074 232 2075 226 2076 233 2077 226 2078 234 2079 226 2080 235 2081 226 2082 236 2083 226 2084 237 2085 226 2086 238 2087 226 2088 225 2090 259 2091 269 2092 259 2104 260 2116 267 2129 274 2130 275 2136 277 2137 278 2138 279 2141 282 2144 283 2148 284 2150 285 2152 286 2153 287 2154 288 2155 289 2156 288 2158 293 2159 294 2160 295 2163 296 2170 300 2171 301 2172 302 2174 304 2175 305 2176 306 2177 307 2180 310 2183 314 2184 315 2185 316 2189 358 2191 359 2193 360 2195 362 2196 364 2197 365 2199 368 2200 369 2202 370 2205 372 2206 373 2211 378 2212 379 2213 380 2216 383 2217 384 2220 387 2222 389 2223 390 2226 393 2227 394 2228 393 2230 397 2254 399 2255 400 2258 403 2264 405 2267 406 2270 407 2274 398 2277 412 2278 413 2279 414 2282 417 2286 418 2287 419 2290 422 2294 426 2295 427 2301 428 2302 427 2304 431 2305 432 2307 434 2308 435 2309 436 2312 439 2318 440 2319 442 2322 443 2325 446 2329 453 2333 456 2334 457 2337 460 2338 461 2341 465 2342 466 2343 467 2346 470 2348 472 2349 473 2351 474 2354 475 2355 476 2358 473 2360 480 2363 481 2366 483 2370 486 2373 488 2374 489 2378 492 2381 495 2382 496 2384 497 2385 498 2388 502 2389 503 2390 505 2392 506 2393 507 2394 508 2395 509 2396 510 2397 511 2398 512 2399 513 2400 514 2402 516 2403 517 2408 518 2410 519 2411 520 2412 521 2413 522 2414 523 2415 524 2416 525 2417 518 2421 517 2424 505 2426 530 2427 531 2430 534 2431 531 2433 538 2434 539 2436 541 2437 542 2438 543 2439 544 2442 547 2443 548 2447 553 2448 554 2449 555 2450 556 2451 557 2453 558 2456 561 2457 562 2458 563 2460 565 2461 566 2462 567 2465 570 2466 571 2467 572 2468 573 2473 665 2474 666 2480 667 2481 668 2482 669 2483 670 2484 672 2488 673 2490 674 2491 675 2492 676 2493 677 2494 678 2495 679 2496 673 2499 682 2501 683 2502 684 2503 685 2504 686 2505 687 2506 688 2507 682 2510 691 2512 692 2513 693 2514 694 2515 695 2516 696 2517 697 2518 691 2521 700 2523 701 2524 702 2525 703 2526 704 2527 705 2528 706 2529 700 2532 709 2534 710 2535 711 2536 712 2537 713 2538 714 2539 715 2540 709 2543 718 2545 719 2546 720 2547 721 2548 722 2549 723 2550 724 2551 718 2554 727 2556 728 2557 729 2558 730 2559 731 2560 732 2561 733 2562 727 2565 736 2569 737 2570 738 2571 739 2572 740 2573 741 2574 742 2575 736 2578 745 2580 746 2581 747 2582 748 2583 749 2584 750 2585 751 2586 745 2589 754 2591 755 2592 756 2593 757 2594 758 2595 759 2596 760 2597 754 2600 763 2602 764 2603 765 2604 766 2605 767 2606 768 2607 769 2608 770 2609 763 2612 773 2613 774 2614 775 2615 776 2616 777 2617 778 2618 779 2620 780 2621 781 2632 773 2634 784 2636 785 2637 786 2638 787 2639 788 2640 789 2641 790 2642 784 2646 672 2648 794 2649 795 2650 796 2651 797 2654 800 2658 804 2659 805 2660 806 2661 807 2662 808 2663 809 2664 810 2665 811 2667 813 2668 814 2677 805 2680 818 2681 819 2682 820 2683 821 2684 822 2685 823 2686 824 2687 825 2688 826 2689 827 2690 830 2691 818 2693 833 2694 834 2698 835 2700 836 2701 837 2702 838 2703 839 2704 840 2705 841 2706 835 2709 844 2711 845 2712 846 2713 847 2714 848 2715 849 2716 850 2717 844 2720 853 2722 854 2723 855 2724 856 2725 857 2726 858 2727 859 2728 853 2732 834 2735 1105 2736 1106 2737 0", {"rivet/random.rivet", 0, "rules.rivet", 25, "look.rivet", 186, "rivet/note.rivet", 240, "collector.rivet", 254, "rivet/round.rivet", 299, "auction.rivet", 318, "hall.rivet", 659, "screen.rivet", 862, "main.rivet", 1101}, debug.info(1, "l") - 11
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

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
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
local Stage_Unsold = table.freeze({"Unsold"})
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
		-- Its data store: its name, or the old name `@was` gives.
		store = name,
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

	-- In Studio every store is opened under the scope "studio", so a
	-- playtest never loads, locks or writes a live player's save.
	local studio = game:GetService("RunService"):IsStudio()

	local function open(name: string): DataStore
		if studio then
			return DataStoreService:GetDataStore(name, "studio")
		end

		return DataStoreService:GetDataStore(name)
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = open(saved.store)
			stores[saved] = s
		end

		return s
	end

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = open("RivetTrades")
		end

		return trades
	end

	-- Studio without access to data stores says so once, not for each save
	-- of each player.
	local told = false

	local function not_loaded(saved, player, err)
		local text = tostring(err)

		if studio and (string.find(text, "403", 1, true) or string.find(text, "publish", 1, true)) then
			if not told then
				told = true

				if string.find(text, "publish", 1, true) then
					warn("This place is not published, so it has no data stores: saves start fresh and are not kept")
				else
					warn("Studio has no access to data stores (File, Experience Settings, Security), so saves start fresh and are not kept")
				end
			end

			return
		end

		warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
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
			not_loaded(saved, player, err)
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

@native local function pick(items: {any}, chance, roll: number)
	local all: number = 0

	for _, item in items do
		all = all + chance(item)
	end

	local left: number = roll * all

	for _, item in items do
		left = left - chance(item)

		if left < 0 then
			return item
		end
	end

	local items_len: number = #items

	if items_len == 0 then
		return nil
	end

	return items[items_len]
end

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

local function curio_look(curio: number)
	if curio == 0 then
		return {shape = Enum.PartType.Cylinder, size = Vector3.new(1.2, 1.6, 1.6), color = Color3.fromRGB(245, 245, 250), material = Enum.Material.SmoothPlastic, transparency = 0}
	elseif curio == 1 then
		return {shape = Enum.PartType.Cylinder, size = Vector3.new(0.4, 2, 2), color = BRASS, material = Enum.Material.Metal, transparency = 0}
	elseif curio == 2 then
		return {shape = Enum.PartType.Ball, size = Vector3.new(2.2, 2.2, 2.2), color = Color3.fromRGB(200, 230, 255), material = Enum.Material.Glass, transparency = 0.3}
	elseif curio == 3 then
		return {shape = Enum.PartType.Cylinder, size = Vector3.new(0.6, 2.4, 2.4), color = Color3.fromRGB(150, 110, 60), material = Enum.Material.Wood, transparency = 0}
	elseif curio == 4 then
		return {size = Vector3.new(2.6, 1.6, 1.8), color = Color3.fromRGB(150, 60, 70), material = Enum.Material.Wood, shape = Enum.PartType.Block, transparency = 0}
	elseif curio == 5 then
		return {shape = Enum.PartType.Cylinder, size = Vector3.new(4, 0.9, 0.9), color = BRASS, material = Enum.Material.Metal, transparency = 0}
	elseif curio == 6 then
		return {size = Vector3.new(1.4, 2.8, 1.4), color = Color3.fromRGB(230, 200, 130), material = Enum.Material.Glass, transparency = 0.2, shape = Enum.PartType.Block}
	elseif curio == 7 then
		return {shape = Enum.PartType.Ball, size = Vector3.new(2.6, 2.6, 2.6), color = Color3.fromRGB(70, 120, 190), material = Enum.Material.SmoothPlastic, transparency = 0}
	elseif curio == 8 then
		return {size = Vector3.new(1.4, 2.4, 1.4), color = Color3.fromRGB(255, 200, 90), material = Enum.Material.Neon, shape = Enum.PartType.Block, transparency = 0}
	elseif curio == 9 then
		return {shape = Enum.PartType.Cylinder, size = Vector3.new(0.5, 3, 3), color = GOLD, material = Enum.Material.Foil, transparency = 0}
	elseif curio == 10 then
		return {size = Vector3.new(2.4, 1.4, 2.4), color = GOLD, material = Enum.Material.Foil, shape = Enum.PartType.Block, transparency = 0}
	else
		return {shape = Enum.PartType.Ball, size = Vector3.new(2.4, 3.2, 2.4), color = Color3.fromRGB(120, 230, 140), material = Enum.Material.Neon, transparency = 0}
	end
end

local function Collector_worth(self: {any})
	return collection_worth(self.owned)
end

Collector.loaded:Connect(rivet_thread("`on` at collector.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _3 = Instance.new("Folder")
		_3.Name = "leaderstats"
		_3.Parent = rivet_player
		rivet_board = _3
	end

	do
		local _4 = Instance.new("IntValue")
		_4.Name = "Coins"

		local function _5()
			_4.Value = rivet_it.coins
		end

		rivet_follow(_4, _5, rivet_shows[5])
		_4.Parent = rivet_board
	end

	do
		local _6 = Instance.new("IntValue")
		_6.Name = "Worth"

		local function _7()
			_6.Value = Collector_worth(rivet_it)
		end

		rivet_follow(_6, _7, rivet_shows[6], rivet_shows[13])
		_6.Parent = rivet_board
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
	remote_tell:FireClient(player, `The {rivet_rich(Curio_name(curio))} is yours for {price}, {rivet_rich(deal)}`)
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

	local _8 = take_bid(player.DisplayName, collector.coins, raise)

	if type(_8) ~= "table" then
		leading = player
	else
		local why = _8[2]
		remote_tell:FireClient(player, rivet_rich(why))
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
	local function _9(a: {any}, b: {any})
		return a.worth > b.worth
	end

	rivet_sort(rows, _9)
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

Collector.loaded:Connect(rivet_thread("`on` at auction.rivet:138", function()
	refresh_board(nil)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at auction.rivet:142", function(player)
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
	local look: {any} = curio_look(curio)
	local look_size: vector = look.size
	local shown = Instance.new("Part")
	shown.Name = "Lot"
	shown.Shape = look.shape
	shown.Size = look_size
	shown.CFrame = CFrame.new(PLINTH + Vector3.new(0, look_size.Y / 2, 0))
	shown.Color = look.color
	shown.Material = look.material
	shown.Transparency = look.transparency
	shown.Anchored = true
	shown.CanCollide = false

	do
		local billboardgui = Instance.new("BillboardGui")
		billboardgui.Size = UDim2.new(0, 240, 0, 40)
		billboardgui.StudsOffset = Vector3.new(0, 3, 0)

		do
			do
				local _10 = Instance.new("TextLabel")
				_10.Text = Curio_name(curio)
				_10.Size = UDim2.new(1, 0, 1, 0)
				_10.BackgroundTransparency = 1
				_10.TextColor3 = rarity_color(curio)
				_10.TextStrokeTransparency = 0.3
				_10.TextScaled = true
				_10.Font = Enum.Font.Fantasy
				_10.Parent = billboardgui
			end
		end

		billboardgui.Parent = shown
	end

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
			if #rivet_playing() == 0 then
				lot.stage = Stage_Waiting
				rivet_synced(1)
				wait_for_players(1)
			end

			local curio: number = pick(Curio_all(), weight, math.random()) or 0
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
			local _11 = Instance.new("Part")
			_11.Name = "Floor"
			_11.Size = Vector3.new(90, 2, 90)
			_11.CFrame = CFrame.new(0, -1, 0)
			_11.Color = FLOOR
			_11.Material = Enum.Material.WoodPlanks
			_11.Anchored = true
			_11.Parent = hall
		end

		do
			local _12 = Instance.new("Part")
			_12.Name = "Back"
			_12.Size = Vector3.new(90, 30, 2)
			_12.CFrame = CFrame.new(0, 15, -45)
			_12.Color = WALL
			_12.Material = Enum.Material.Plaster
			_12.Anchored = true
			_12.Parent = hall
		end

		do
			local _13 = Instance.new("Part")
			_13.Name = "Front"
			_13.Size = Vector3.new(90, 30, 2)
			_13.CFrame = CFrame.new(0, 15, 45)
			_13.Color = WALL
			_13.Material = Enum.Material.Plaster
			_13.Anchored = true
			_13.Parent = hall
		end

		do
			local _14 = Instance.new("Part")
			_14.Name = "Left"
			_14.Size = Vector3.new(2, 30, 90)
			_14.CFrame = CFrame.new(-45, 15, 0)
			_14.Color = WALL
			_14.Material = Enum.Material.Plaster
			_14.Anchored = true
			_14.Parent = hall
		end

		do
			local _15 = Instance.new("Part")
			_15.Name = "Right"
			_15.Size = Vector3.new(2, 30, 90)
			_15.CFrame = CFrame.new(45, 15, 0)
			_15.Color = WALL
			_15.Material = Enum.Material.Plaster
			_15.Anchored = true
			_15.Parent = hall
		end

		do
			local _16 = Instance.new("Part")
			_16.Name = "Stage"
			_16.Size = Vector3.new(40, 2, 16)
			_16.CFrame = CFrame.new(0, 1, -34)
			_16.Color = OAK
			_16.Material = Enum.Material.WoodPlanks
			_16.Anchored = true
			_16.Parent = hall
		end

		do
			local _17 = Instance.new("Part")
			_17.Name = "Curtain"
			_17.Size = Vector3.new(40, 26, 1)
			_17.CFrame = CFrame.new(0, 15, -43.5)
			_17.Color = VELVET
			_17.Material = Enum.Material.Fabric
			_17.Anchored = true
			_17.Parent = hall
		end

		local PLINTH_Y: number = PLINTH.Y

		do
			local _18 = Instance.new("Part")
			_18.Name = "Plinth"
			_18.Size = Vector3.new(4, PLINTH_Y - 2, 4)
			_18.CFrame = CFrame.new(PLINTH.X, (PLINTH_Y + 2) / 2, PLINTH.Z)
			_18.Color = VELVET
			_18.Material = Enum.Material.Fabric
			_18.Anchored = true
			_18.Parent = hall
		end

		do
			local _19 = Instance.new("Part")
			_19.Name = "Rim"
			_19.Size = Vector3.new(4.6, 0.3, 4.6)
			_19.CFrame = CFrame.new(PLINTH - Vector3.new(0, 0.15, 0))
			_19.Color = BRASS
			_19.Material = Enum.Material.Metal
			_19.Anchored = true
			_19.Parent = hall
		end

		do
			local _20 = Instance.new("Part")
			_20.Name = "Lectern"
			_20.Size = Vector3.new(4, 4, 2.5)
			_20.CFrame = CFrame.new(10, 4, -32)
			_20.Color = OAK
			_20.Material = Enum.Material.Wood
			_20.Anchored = true
			_20.Parent = hall
		end

		do
			local _21 = Instance.new("Part")
			_21.Name = "Block"
			_21.Shape = Enum.PartType.Cylinder
			_21.Size = Vector3.new(0.4, 1.6, 1.6)
			_21.CFrame = CFrame.new(10, 6.2, -32) * CFrame.Angles(0, 0, math.rad(90))
			_21.Color = FLOOR
			_21.Material = Enum.Material.Wood
			_21.Anchored = true
			_21.Parent = hall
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
				local _22 = Instance.new("SpotLight")
				_22.Color = GOLD
				_22.Brightness = 6
				_22.Range = 30
				_22.Angle = 40
				_22.Face = Enum.NormalId.Bottom
				_22.Parent = part
			end
		end

		part.Parent = hall

		do
			local _23 = Instance.new("SpawnLocation")
			_23.Size = Vector3.new(8, 1, 8)
			_23.CFrame = CFrame.new(0, 0.5, 30)
			_23.Color = OAK
			_23.Material = Enum.Material.WoodPlanks
			_23.Anchored = true
			_23.Neutral = true
			_23.Parent = hall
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
				local _24 = Instance.new("PointLight")
				_24.Color = GOLD
				_24.Brightness = 2
				_24.Range = 40
				_24.Parent = part_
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
			local _25 = Instance.new("Part")
			_25.Name = "Seat"
			_25.Size = Vector3.new(3, 0.6, 3)
			_25.CFrame = CFrame.new(at + Vector3.new(0, 1.6, 0))
			_25.Color = VELVET
			_25.Material = Enum.Material.Fabric
			_25.Anchored = true
			_25.Parent = model
		end

		do
			local _26 = Instance.new("Part")
			_26.Name = "Back"
			_26.Size = Vector3.new(3, 3, 0.5)
			_26.CFrame = CFrame.new(at + Vector3.new(0, 3.2, 1.3))
			_26.Color = VELVET
			_26.Material = Enum.Material.Fabric
			_26.Anchored = true
			_26.Parent = model
		end

		do
			local _27 = Instance.new("Part")
			_27.Name = "Legs"
			_27.Size = Vector3.new(2.6, 1.3, 2.6)
			_27.CFrame = CFrame.new(at + Vector3.new(0, 0.65, 0))
			_27.Color = OAK
			_27.Material = Enum.Material.Wood
			_27.Anchored = true
			_27.Parent = model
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
		weight = weight,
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
		curio_look = curio_look,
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
