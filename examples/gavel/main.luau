--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2027 432 2037 0 2039 7 2040 8 2041 9 2044 12 2045 13 2046 14 2048 16 2049 17 2050 18 2051 19 2056 39 2057 40 2058 41 2059 42 2061 45 2062 46 2064 48 2065 49 2068 52 2070 54 2071 55 2075 60 2076 61 2077 62 2080 65 2081 66 2083 68 2084 69 2085 70 2086 71 2091 77 2092 78 2095 79 2096 80 2099 83 2117 85 2118 86 2122 87 2123 88 2128 95 2129 96 2130 97 2133 100 2134 101 2136 103 2137 104 2138 105 2140 107 2144 111 2145 112 2148 115 2149 116 2150 117 2152 119 2157 125 2158 126 2159 127 2162 130 2163 131 2164 132 2166 134 2167 135 2171 153 2173 155 2174 174 2175 175 2176 174 2178 180 2179 181 2181 183 2182 184 2185 187 2187 189 2188 190 2190 192 2191 193 2195 197 2198 198 2201 201 2202 198 2204 207 2205 222 2206 223 2207 222 2208 224 2209 222 2210 225 2211 222 2212 226 2213 222 2214 227 2215 222 2216 228 2217 222 2218 229 2219 222 2220 230 2221 222 2222 231 2223 222 2224 232 2225 222 2226 233 2227 222 2228 234 2229 222 2230 207 2233 240 2234 241 2235 240 2236 242 2237 240 2238 243 2239 240 2240 244 2241 240 2242 245 2243 240 2244 246 2245 240 2246 247 2247 240 2248 248 2249 240 2250 249 2251 240 2252 250 2253 240 2254 251 2255 240 2256 252 2257 240 2258 207 2260 269 2261 270 2262 271 2263 270 2265 275 2266 276 2269 277 2270 276 2271 278 2272 276 2273 279 2274 276 2275 275 2277 284 2278 285 2279 284 2281 289 2282 290 2283 289 2285 295 2286 296 2287 295 2289 299 2290 300 2292 302 2293 303 2296 306 2297 303 2299 309 2300 310 2301 309 2303 362 2304 363 2305 364 2306 365 2307 366 2308 367 2309 368 2310 369 2311 370 2312 371 2314 373 2315 374 2318 375 2319 374 2320 376 2321 374 2322 377 2323 374 2324 373 2326 381 2327 382 2328 383 2329 382 2330 384 2331 382 2332 385 2333 382 2334 381 2336 398 2337 399 2338 400 2339 399 2340 401 2341 399 2342 402 2343 399 2344 403 2345 399 2346 404 2347 399 2348 405 2349 399 2350 406 2351 399 2352 407 2353 399 2354 408 2355 399 2356 409 2357 399 2358 410 2359 399 2360 411 2361 399 2362 398 2364 432 2365 442 2366 432 2378 433 2390 440 2403 447 2404 448 2410 450 2411 451 2412 452 2415 455 2418 456 2422 457 2424 458 2426 459 2427 460 2428 461 2429 462 2430 461 2432 466 2433 467 2434 468 2437 469 2446 473 2447 474 2448 475 2450 477 2451 478 2452 479 2453 480 2456 483 2459 487 2460 488 2461 489 2465 531 2467 532 2469 533 2471 535 2472 537 2473 538 2475 541 2476 542 2478 543 2481 545 2482 546 2487 551 2488 552 2489 553 2492 556 2493 557 2496 560 2498 562 2499 563 2502 566 2503 567 2504 566 2506 570 2530 572 2531 573 2534 576 2540 578 2543 579 2546 580 2550 571 2553 585 2554 586 2555 587 2558 590 2562 591 2563 592 2566 595 2570 599 2571 600 2577 601 2578 600 2580 604 2581 605 2583 607 2584 608 2585 609 2588 612 2594 613 2595 615 2598 616 2601 619 2605 626 2609 629 2610 630 2613 633 2614 634 2617 638 2618 639 2619 640 2622 643 2624 645 2625 646 2627 647 2630 648 2631 649 2634 646 2636 653 2639 654 2642 656 2646 659 2649 661 2650 662 2654 665 2657 668 2658 669 2660 670 2661 671 2664 675 2665 676 2666 678 2668 679 2669 680 2670 681 2671 682 2672 683 2673 684 2674 685 2675 686 2676 687 2678 689 2679 690 2684 691 2686 692 2687 693 2688 694 2689 695 2690 696 2691 697 2692 698 2693 691 2697 690 2700 678 2702 703 2703 704 2706 707 2707 704 2709 711 2710 712 2712 714 2713 715 2714 716 2715 717 2718 720 2719 721 2723 726 2724 727 2725 728 2726 729 2727 730 2729 731 2732 734 2733 735 2734 736 2736 738 2737 739 2738 740 2741 743 2742 744 2743 745 2744 746 2749 838 2750 839 2756 840 2757 841 2758 842 2759 843 2760 845 2764 846 2766 847 2767 848 2768 849 2769 850 2770 851 2771 852 2772 846 2775 855 2777 856 2778 857 2779 858 2780 859 2781 860 2782 861 2783 855 2786 864 2788 865 2789 866 2790 867 2791 868 2792 869 2793 870 2794 864 2797 873 2799 874 2800 875 2801 876 2802 877 2803 878 2804 879 2805 873 2808 882 2810 883 2811 884 2812 885 2813 886 2814 887 2815 888 2816 882 2819 891 2821 892 2822 893 2823 894 2824 895 2825 896 2826 897 2827 891 2830 900 2832 901 2833 902 2834 903 2835 904 2836 905 2837 906 2838 900 2841 909 2845 910 2846 911 2847 912 2848 913 2849 914 2850 915 2851 909 2854 918 2856 919 2857 920 2858 921 2859 922 2860 923 2861 924 2862 918 2865 927 2867 928 2868 929 2869 930 2870 931 2871 932 2872 933 2873 927 2876 936 2878 937 2879 938 2880 939 2881 940 2882 941 2883 942 2884 943 2885 936 2888 946 2889 947 2890 948 2891 949 2892 950 2893 951 2894 952 2896 953 2897 954 2908 946 2910 957 2912 958 2913 959 2914 960 2915 961 2916 962 2917 963 2918 957 2922 845 2924 967 2925 968 2926 969 2927 970 2930 973 2934 977 2935 978 2936 979 2937 980 2938 981 2939 982 2940 983 2941 984 2943 986 2944 987 2953 978 2956 991 2957 992 2958 993 2959 994 2960 995 2961 996 2962 997 2963 998 2964 999 2965 1000 2966 1003 2967 991 2969 1006 2970 1007 2974 1008 2976 1009 2977 1010 2978 1011 2979 1012 2980 1013 2981 1014 2982 1008 2985 1017 2987 1018 2988 1019 2989 1020 2990 1021 2991 1022 2992 1023 2993 1017 2996 1026 2998 1027 2999 1028 3000 1029 3001 1030 3002 1031 3003 1032 3004 1026 3008 1007 3011 1278 3012 1279 3013 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/random.rivet", 177, "rules.rivet", 202, "look.rivet", 359, "rivet/note.rivet", 413, "collector.rivet", 427, "rivet/round.rivet", 472, "auction.rivet", 491, "hall.rivet", 832, "screen.rivet", 1035, "main.rivet", 1274}, debug.info(1, "l") - 11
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

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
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

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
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
local greet, chair

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local players_in: {any} = {}
local players_loading: {any} = {}
local players_heard: boolean = false
local greeters: {any} = {}

@native local function player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		greet(g, player)
	end
end

@native local function player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			player_comes(player)
		end
	end, true)), watch)
end

@native local function player_leaves(player)
	local watch = players_loading[player]

	if watch ~= nil then
		players_loading[player] = nil
		rivet_life_end(watch)
	end

	do
		local _1 = players_in
		local _2 = 0

		for _3 = 1, #_1 do
			local p = _1[_3]

			if p ~= player then
				_2 += 1
				_1[_2] = p
			end
		end

		for _3 = #_1, _2 + 1, -1 do
			_1[_3] = nil
		end
	end

	for _, g: {any} in table.clone(greeters) do
		local g_stays: {any} = g.stays
		local stay = g_stays[player]

		if stay ~= nil then
			g_stays[player] = nil
			rivet_life_end(stay)
		end
	end
end

@native local function hear_players()
	if players_heard then
		return
	end

	players_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_tie(Players.PlayerAdded:Connect(rivet_thread("`on` at rivet/players.rivet:81", function(player)
		if player.Presence == Enum.PlayerPresence.Connected then
			player_comes(player)
		else
			player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			player_loads(player)
		end
	end
end

@native function greet(g: {any}, player)
	if not g.live or g.stays[player] ~= nil then
		return
	end

	local stay = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = g.heard
	g.stays[player] = stay

	task.spawn(rivet_thread("`spawn` at rivet/players.rivet:112", function()
		rivet_run(run, player, stay)
	end))
end

hear_players()

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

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

local function rarity(curio: number)
	local w: number = Curio_worth(curio)
	return if w >= 500 then 2 else if w >= 140 then 1 else 0
end

@native local function weight(curio: number)
	local _4 = rarity(curio)

	if _4 == 0 then
		return 14
	elseif _4 == 1 then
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
	local _5 = rarity(curio)

	if _5 == 0 then
		return LIGHT
	elseif _5 == 1 then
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
		local _6 = Instance.new("Folder")
		_6.Name = "leaderstats"
		_6.Parent = rivet_player
		rivet_board = _6
	end

	do
		local _7 = Instance.new("IntValue")
		_7.Name = "Coins"

		local function _8()
			_7.Value = rivet_it.coins
		end

		rivet_follow(_7, _8, rivet_shows[5])
		_7.Parent = rivet_board
	end

	do
		local _9 = Instance.new("IntValue")
		_9.Name = "Worth"

		local function _10()
			_9.Value = Collector_worth(rivet_it)
		end

		rivet_follow(_9, _10, rivet_shows[6], rivet_shows[13])
		_9.Parent = rivet_board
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

local _11 = rivet_thread("`every` at collector.rivet:39", @native function()
	for _, player in Players_playing(Players) do
		local collector: {any}? = Collector.saves[player]

		if collector ~= nil then
			collector.coins += 10
			rivet_show(rivet_shows[5])
			rivet_dirty(Collector, collector)
		end
	end
end, true)

every(10, _11, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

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
	while #Players_playing(Players) < count do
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

	local _12 = take_bid(player.DisplayName, collector.coins, raise)

	if type(_12) ~= "table" then
		leading = player
	else
		local why = _12[2]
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
	local function _13(a: {any}, b: {any})
		return a.worth > b.worth
	end

	rivet_sort(rows, _13)
	rivet_synced(3)
	return rows
end

@native local function refresh_board(gone)
	local rows: {any} = {}

	for _, player in Players_playing(Players) do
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
				local _14 = Instance.new("TextLabel")
				_14.Text = Curio_name(curio)
				_14.Size = UDim2.new(1, 0, 1, 0)
				_14.BackgroundTransparency = 1
				_14.TextColor3 = rarity_color(curio)
				_14.TextStrokeTransparency = 0.3
				_14.TextScaled = true
				_14.Font = Enum.Font.Fantasy
				_14.Parent = billboardgui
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
			if #Players_playing(Players) == 0 then
				lot.stage = Stage_Waiting
				rivet_synced(1)
				wait_for_players(1)
			end

			local curio: number = pick({0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}, weight, math.random()) or 0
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
			local _15 = Instance.new("Part")
			_15.Name = "Floor"
			_15.Size = Vector3.new(90, 2, 90)
			_15.CFrame = CFrame.new(0, -1, 0)
			_15.Color = FLOOR
			_15.Material = Enum.Material.WoodPlanks
			_15.Anchored = true
			_15.Parent = hall
		end

		do
			local _16 = Instance.new("Part")
			_16.Name = "Back"
			_16.Size = Vector3.new(90, 30, 2)
			_16.CFrame = CFrame.new(0, 15, -45)
			_16.Color = WALL
			_16.Material = Enum.Material.Plaster
			_16.Anchored = true
			_16.Parent = hall
		end

		do
			local _17 = Instance.new("Part")
			_17.Name = "Front"
			_17.Size = Vector3.new(90, 30, 2)
			_17.CFrame = CFrame.new(0, 15, 45)
			_17.Color = WALL
			_17.Material = Enum.Material.Plaster
			_17.Anchored = true
			_17.Parent = hall
		end

		do
			local _18 = Instance.new("Part")
			_18.Name = "Left"
			_18.Size = Vector3.new(2, 30, 90)
			_18.CFrame = CFrame.new(-45, 15, 0)
			_18.Color = WALL
			_18.Material = Enum.Material.Plaster
			_18.Anchored = true
			_18.Parent = hall
		end

		do
			local _19 = Instance.new("Part")
			_19.Name = "Right"
			_19.Size = Vector3.new(2, 30, 90)
			_19.CFrame = CFrame.new(45, 15, 0)
			_19.Color = WALL
			_19.Material = Enum.Material.Plaster
			_19.Anchored = true
			_19.Parent = hall
		end

		do
			local _20 = Instance.new("Part")
			_20.Name = "Stage"
			_20.Size = Vector3.new(40, 2, 16)
			_20.CFrame = CFrame.new(0, 1, -34)
			_20.Color = OAK
			_20.Material = Enum.Material.WoodPlanks
			_20.Anchored = true
			_20.Parent = hall
		end

		do
			local _21 = Instance.new("Part")
			_21.Name = "Curtain"
			_21.Size = Vector3.new(40, 26, 1)
			_21.CFrame = CFrame.new(0, 15, -43.5)
			_21.Color = VELVET
			_21.Material = Enum.Material.Fabric
			_21.Anchored = true
			_21.Parent = hall
		end

		local PLINTH_Y: number = PLINTH.Y

		do
			local _22 = Instance.new("Part")
			_22.Name = "Plinth"
			_22.Size = Vector3.new(4, PLINTH_Y - 2, 4)
			_22.CFrame = CFrame.new(PLINTH.X, (PLINTH_Y + 2) / 2, PLINTH.Z)
			_22.Color = VELVET
			_22.Material = Enum.Material.Fabric
			_22.Anchored = true
			_22.Parent = hall
		end

		do
			local _23 = Instance.new("Part")
			_23.Name = "Rim"
			_23.Size = Vector3.new(4.6, 0.3, 4.6)
			_23.CFrame = CFrame.new(PLINTH - Vector3.new(0, 0.15, 0))
			_23.Color = BRASS
			_23.Material = Enum.Material.Metal
			_23.Anchored = true
			_23.Parent = hall
		end

		do
			local _24 = Instance.new("Part")
			_24.Name = "Lectern"
			_24.Size = Vector3.new(4, 4, 2.5)
			_24.CFrame = CFrame.new(10, 4, -32)
			_24.Color = OAK
			_24.Material = Enum.Material.Wood
			_24.Anchored = true
			_24.Parent = hall
		end

		do
			local _25 = Instance.new("Part")
			_25.Name = "Block"
			_25.Shape = Enum.PartType.Cylinder
			_25.Size = Vector3.new(0.4, 1.6, 1.6)
			_25.CFrame = CFrame.new(10, 6.2, -32) * CFrame.Angles(0, 0, math.rad(90))
			_25.Color = FLOOR
			_25.Material = Enum.Material.Wood
			_25.Anchored = true
			_25.Parent = hall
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
				local _26 = Instance.new("SpotLight")
				_26.Color = GOLD
				_26.Brightness = 6
				_26.Range = 30
				_26.Angle = 40
				_26.Face = Enum.NormalId.Bottom
				_26.Parent = part
			end
		end

		part.Parent = hall

		do
			local _27 = Instance.new("SpawnLocation")
			_27.Size = Vector3.new(8, 1, 8)
			_27.CFrame = CFrame.new(0, 0.5, 30)
			_27.Color = OAK
			_27.Material = Enum.Material.WoodPlanks
			_27.Anchored = true
			_27.Neutral = true
			_27.Parent = hall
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
				local _28 = Instance.new("PointLight")
				_28.Color = GOLD
				_28.Brightness = 2
				_28.Range = 40
				_28.Parent = part_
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
			local _29 = Instance.new("Part")
			_29.Name = "Seat"
			_29.Size = Vector3.new(3, 0.6, 3)
			_29.CFrame = CFrame.new(at + Vector3.new(0, 1.6, 0))
			_29.Color = VELVET
			_29.Material = Enum.Material.Fabric
			_29.Anchored = true
			_29.Parent = model
		end

		do
			local _30 = Instance.new("Part")
			_30.Name = "Back"
			_30.Size = Vector3.new(3, 3, 0.5)
			_30.CFrame = CFrame.new(at + Vector3.new(0, 3.2, 1.3))
			_30.Color = VELVET
			_30.Material = Enum.Material.Fabric
			_30.Anchored = true
			_30.Parent = model
		end

		do
			local _31 = Instance.new("Part")
			_31.Name = "Legs"
			_31.Size = Vector3.new(2.6, 1.3, 2.6)
			_31.CFrame = CFrame.new(at + Vector3.new(0, 0.65, 0))
			_31.Color = OAK
			_31.Material = Enum.Material.Wood
			_31.Anchored = true
			_31.Parent = model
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
