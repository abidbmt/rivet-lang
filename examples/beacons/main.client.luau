--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1664 802 1679 0 1681 575 1689 825 1701 862 1713 15 1714 22 1715 23 1716 22 1717 24 1718 22 1719 25 1720 22 1721 26 1722 22 1723 15 1726 31 1727 32 1728 31 1729 33 1730 31 1731 34 1732 31 1733 35 1734 31 1735 15 1738 40 1739 41 1740 40 1741 42 1742 40 1743 43 1744 40 1745 44 1746 40 1747 15 1750 49 1751 15 1753 53 1754 60 1755 61 1756 60 1757 62 1758 60 1759 63 1760 60 1761 64 1762 60 1763 53 1766 79 1767 80 1768 79 1769 81 1770 79 1771 82 1772 79 1773 83 1774 79 1775 53 1778 88 1779 53 1781 162 1782 163 1783 162 1785 166 1786 167 1787 166 1789 234 1790 235 1793 234 1795 389 1796 390 1797 391 1798 392 1799 393 1800 394 1801 395 1802 396 1803 398 1805 400 1806 401 1807 402 1808 401 1809 403 1810 401 1811 400 1813 407 1814 408 1815 407 1817 412 1818 413 1819 414 1820 413 1821 415 1822 413 1823 416 1824 413 1825 417 1826 413 1827 412 1829 421 1830 422 1831 423 1832 422 1833 424 1834 422 1835 425 1836 422 1837 426 1838 422 1839 421 1841 510 1842 511 1843 512 1844 513 1848 517 1849 513 1851 520 1852 521 1868 520 1870 524 1871 525 1873 527 1874 528 1875 529 1879 533 1880 529 1882 723 1883 724 1885 726 1886 727 1888 728 1889 729 1891 731 1892 732 1893 733 1899 726 1900 909 1911 910 1922 931 1924 933 1925 934 1927 936 1930 937 1932 939 1933 940 1936 943 1940 946 1941 947 1963 933 1967 1318 1968 1319 1970 1321 1975 1322 1983 1323 1984 1324 1985 1325 1986 1326 1987 1327 1988 1328 1989 1329 1990 1330 1991 1331 1992 1332 1993 1333 1994 1334 1995 1337 1997 1338 2001 1321 2003 1342 2008 1343 2015 1344 2018 1345 2019 1346 2022 1349 2025 1350 2027 1352 2031 1356 2049 1342 2051 1360 2052 1361 2053 1362 2054 1363 2055 1364 2056 1365 2057 1366 2058 1367 2059 1368 2060 1369 2061 1370 2062 1371 2064 1374 2065 1375 2069 1379 2070 1380 2071 1381 2072 1382 2078 1383 2080 1384 2085 1399 2086 1400 2088 1402 2089 1403 2092 1405 2093 1406 2098 1402 2100 1410 2101 1411 2104 1413 2105 1414 2110 1410 2112 1419 2113 1420 2114 1421 2115 1422 2116 1423 2117 1424 2118 1425 2119 1426 2120 1427 2121 1428 2122 1429 2123 1430 2125 1433 2126 1434 2130 1419 2131 1666 2142 1667 2153 1668 2164 1669 2165 1670 2166 1671 2168 1673 2169 1674 2173 1673 2177 1677 2178 1678 2179 1679 2180 1680 2184 1677 2186 1683 2187 1684 2188 1685 2192 1683 2196 1894 2198 1896 2199 1897 2200 1896 2202 1901 2203 1902 2209 1903 2210 1902 2212 1906 2213 1907 2219 1908 2220 1907 2222 1911 2223 1912 2224 1913 2225 1914 2227 1915 2237 1916 2238 1917 2244 1919 2247 1920 2262 1921 2263 1922 2264 1923 2265 1924 2266 1925 2267 1926 2268 1927 2269 1919 2272 1930 2274 1931 2275 1932 2276 1933 2277 1934 2278 1935 2279 1936 2280 1937 2281 1930 2284 1940 2286 1941 2296 1942 2301 1943 2302 1944 2303 1945 2304 1946 2305 1947 2307 1948 2308 1949 2315 1940 2317 1952 2318 1953 2323 1956 2325 1957 2330 1958 2331 1959 2333 1960 2338 1961 2339 1962 2340 1963 2342 1964 2343 1965 2350 1956 2352 1968 2353 1969 2359 1912 2360 1969 2362 1974 2363 1975 2364 1977 2365 1978 2366 1979 2368 1980 2378 1981 2379 1982 2385 1984 2387 1985 2388 1986 2389 1987 2390 1988 2391 1989 2392 1990 2393 1991 2394 1992 2395 1984 2398 1995 2400 1996 2401 1997 2402 1998 2403 1999 2404 2000 2405 2001 2406 2002 2407 1995 2410 2005 2412 2006 2423 2007 2424 2008 2426 2009 2435 2010 2436 2011 2437 2012 2439 2013 2440 2014 2447 2005 2449 2017 2450 2018 2456 1977 2457 2018 2459 2023 2461 2024 2462 2025 2468 2027 2473 2028 2475 2029 2484 2030 2485 2031 2486 2032 2487 2033 2488 2034 2489 2035 2491 2036 2492 2037 2499 2028 2501 2040 2502 2041 2506 2044 2508 2045 2513 2046 2514 2047 2515 2048 2516 2049 2518 2050 2519 2051 2525 2053 2527 2054 2528 2055 2529 2056 2530 2057 2531 2053 2534 2060 2541 2062 2544 2063 2549 2064 2550 2065 2551 2066 2552 2067 2553 2068 2554 2069 2555 2062 2558 2072 2560 2073 2565 2076 2567 2077 2572 2080 2573 2081 2574 2082 2575 2083 2576 2084 2577 2085 2578 2086 2579 2087 2581 2088 2582 2089 2589 2080 2591 2092 2592 2093 2596 2044 2599 2027 2605 2100 2606 2101 2607 2102 2608 2103 2611 2104 2614 2107 2617 2109 2618 2107 2620 2118 2621 2119 2622 2120 2625 2119 2627 2138 2628 2139 2629 2140 2631 2142 2632 2143 2635 2144 2636 2143 2637 2145 2638 2143 2639 2146 2640 2143 2641 2147 2648 2143 2649 2142 2651 2151 2652 2152 2655 2153 2656 2152 2657 2155 2658 2152 2659 2151 2661 2159 2662 2160 2663 2159 2665 2163 2666 2164 2667 2165 2668 2164 2670 2169 2671 2170 2677 2171 2682 2172 2688 2174 2690 2175 2695 2176 2697 2177 2698 2178 2705 2174 2708 2171 2710 2182 2713 2183 2718 2184 2719 2185 2720 2186 2721 2187 2722 2188 2723 2182 2727 2170 2728 2182 2730 2193 2731 2194 2732 2195 2733 2196 2734 2195 2736 2199 2737 2200 2738 2201 2740 2203 2741 2204 2742 2205 2745 2208 2748 2211 2749 2208 2751 2214 2752 2215 2753 2214 2755 2218 2756 2219 2759 2220 2760 2219 2761 2221 2762 2219 2763 2222 2764 2219 2765 2218 2767 2226 2768 2227 2769 2228 2770 2229 2771 2230 2772 2231 2773 2232 2774 2233 2775 2234 2776 2235 2777 2227 2778 2226 2780 2239 2781 2240 2782 2241 2783 2242 2784 2243 2785 2244 2786 2245 2787 2246 2788 2247 2789 2240 2790 2239 2792 2252 2793 2253 2799 2254 2806 2255 2808 2257 2810 2258 2812 2259 2827 2253 2828 2259 2830 2265 2831 2266 2837 2267 2844 2268 2846 2270 2848 2271 2850 2272 2865 2266 2866 2272 2868 2278 2869 2279 2873 2308 2875 2309 2876 2310 2882 2312 2887 2314 2888 2315 2889 2316 2890 2317 2891 2318 2893 2319 2894 2320 2900 2322 2902 2323 2915 2324 2916 2325 2917 2326 2919 2327 2928 2328 2929 2329 2930 2322 2933 2332 2934 2333 2937 2314 2938 2337 2940 2338 2945 2339 2946 2340 2948 2341 2953 2342 2954 2343 2955 2344 2957 2345 2958 2346 2965 2337 2967 2350 2970 2351 2975 2352 2976 2353 2977 2354 2978 2355 2979 2356 2980 2357 2981 2358 2982 2359 2983 2350 2986 2363 2987 2364 2988 2365 2989 2366 2991 2367 2992 2368 2999 2370 3001 2371 3003 2372 3004 2373 3005 2374 3006 2375 3007 2376 3008 2377 3009 2371 3022 2363 3023 2383 3025 2384 3030 2385 3031 2386 3032 2387 3034 2388 3035 2389 3041 2391 3043 2392 3049 2393 3059 2394 3060 2395 3067 2391 3069 2398 3072 2399 3079 2400 3080 2401 3081 2402 3082 2403 3083 2404 3084 2398 3088 2383 3089 2409 3091 2410 3096 2411 3097 2412 3098 2413 3100 2414 3101 2415 3103 2416 3108 2417 3110 2418 3119 2419 3120 2420 3121 2421 3123 2422 3124 2423 3131 2415 3132 2426 3134 2427 3143 2428 3144 2429 3146 2430 3155 2431 3156 2432 3157 2433 3159 2434 3160 2435 3167 2426 3169 2438 3172 2439 3177 2440 3178 2441 3179 2442 3180 2443 3181 2444 3182 2445 3183 2438 3187 2409 3189 2449 3192 2450 3198 2451 3203 2452 3204 2453 3205 2454 3206 2455 3207 2456 3208 2457 3209 2449 3212 2461 3214 2462 3219 2463 3220 2464 3221 2465 3222 2466 3224 2467 3225 2468 3231 2470 3233 2471 3234 2472 3235 2473 3236 2474 3237 2475 3238 2476 3239 2477 3240 2470 3243 2480 3245 2481 3250 2482 3251 2483 3253 2484 3258 2485 3259 2486 3260 2487 3262 2488 3263 2489 3269 2490 3277 2480 3279 2493 3280 2494 3285 2497 3286 2498 3287 2499 3288 2500 3290 2501 3295 2502 3296 2503 3297 2504 3299 2505 3300 2506 3306 2507 3314 2497 3316 2510 3317 2511 3320 2514 3322 2515 3327 2516 3328 2517 3330 2518 3335 2519 3336 2520 3337 2521 3339 2522 3340 2523 3346 2524 3354 2514 3356 2527 3357 2528 3362 2531 3364 2532 3373 2533 3374 2534 3376 2535 3385 2536 3386 2537 3387 2538 3389 2539 3390 2540 3397 2531 3399 2543 3400 2544 3403 2547 3405 2548 3418 2549 3419 2550 3420 2551 3421 2552 3422 2553 3423 2547 3427 2461 3428 2558 3430 2559 3435 2560 3436 2561 3437 2562 3438 2563 3440 2564 3441 2565 3447 2567 3450 2568 3461 2569 3462 2570 3463 2571 3465 2572 3470 2573 3471 2574 3472 2567 3475 2577 3478 2578 3483 2579 3484 2580 3485 2581 3486 2582 3487 2583 3488 2577 3491 2586 3492 2587 3493 2588 3494 2589 3496 2590 3497 2591 3498 2592 3501 2586 3504 2558 3505 2597 3507 2598 3512 2599 3513 2600 3514 2601 3515 2602 3517 2603 3518 2604 3524 2606 3526 2607 3527 2608 3528 2609 3529 2610 3530 2611 3531 2612 3532 2606 3535 2615 3536 2616 3539 2597 3542 2312 3544 2621 3545 2622 3546 2623 3547 2624 3548 2625 3550 2627 3551 2628 3554 2629 3565 2630 3566 2631 3567 2632 3568 2633 3569 2634 3570 2635 3571 2628 3575 2622 3578 2640 3579 2641 3580 2642 3581 2643 3582 2644 3584 2646 3585 2647 3588 2648 3599 2649 3600 2650 3602 2651 3611 2652 3612 2653 3613 2654 3614 2647 3618 2641 3621 2660 3622 2661 3628 2662 3629 2663 3631 2664 3634 2666 3635 2667 3640 2671 3646 2673 3647 2674 3648 2675 3652 2679 3653 2680 3656 2683 3657 2684 3661 2687 3662 2688 3666 2691 3667 2692 3672 2695 3673 2696 3678 2699 3679 2700 3684 2703 3685 2704 3694 0", {"rules.rivet", 0, "look.rivet", 386, "arena.rivet", 428, "rivet/note.rivet", 722, "rivet/hits.rivet", 736, "fighter.rivet", 797, "combat.rivet", 902, "rivet/round.rivet", 1046, "shots.rivet", 1064, "weapons.rivet", 1387, "round.rivet", 1618, "shop.rivet", 1889, "rivet/time.rivet", 2097, "screen.rivet", 2126, "main.rivet", 2706}, debug.info(1, "l") - 15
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

local rivet_clock: number? = nil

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

local function rivet_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end

	return out
end

local rivet_row: (any, (any, any) -> ()) -> () = nil :: any

local function rivet_made(row: any, instance: Instance)
	if row.made == nil then
		row.made = instance
	elseif row.more == nil then
		row.more = { instance }
	else
		table.insert(row.more, instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local rows = {}

	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent

			if at == nil or at == owner then
				return
			end
		end

		child:Destroy()
	end

	local function clear(r, gone: boolean?)
		for i = 1, #r do
			r[i]()
		end

		if r.made ~= nil then
			drop(r.made, gone)
		end

		if r.more ~= nil then
			for _, child in r.more do
				drop(child, gone)
			end
		end
	end

	local function run(item: any?, field: string?)
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		local function row(item: any, make: (any, any) -> ())
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end

			for i, r in old do
				if not taken[i] and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0) }
			local outer = rivet_scope
			rivet_scope = r
			make(item, r)
			rivet_scope = outer

			if known ~= nil then
				for _, child in owner:GetChildren() do
					if not known[child] then
						known[child] = true
						rivet_made(r, child)
					end
				end
			end

			table.insert(new, r)
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
		rows = new

		for i, r in old do
			if not taken[i] then
				clear(r)
			end
		end

		if not ok then
			error(err, 0)
		end
	end

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- red_kills
	rivet_set(), -- blue_kills
	rivet_set(), -- feed
	rivet_set(), -- fire_ready
	rivet_set(), -- ability_ready
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- results
	rivet_set(), -- mine
	rivet_set(), -- picked
	rivet_set(), -- is_ready
	rivet_set(), -- shop_open
	rivet_set(), -- health
	rivet_set(), -- max_health
	rivet_set(), -- board_open
	rivet_set(), -- Fighter.ability
	rivet_set(), -- Fighter.coins
	rivet_set(), -- Fighter.guns
	rivet_set(), -- Fighter.kills
	rivet_set(), -- Fighter.weapon
	rivet_set(), -- Fighter.wins
	rivet_set(), -- Round.blue_players
	rivet_set(), -- Round.ends
	rivet_set(), -- Round.ready
	rivet_set(), -- Round.red_players
	rivet_set(), -- Round.stage
	rivet_set(), -- Round.waiting
	rivet_set(), -- the entries of every [Weapon: int]
	rivet_set(), -- Beacon.side
	rivet_set(), -- Beacon.hp
	rivet_set(), -- Relay.side
	rivet_set(), -- Relay.hp
	rivet_set(), -- every Beacon
	rivet_set(), -- every Relay
	rivet_set(), -- the clock
}

local rivet_tags = game:GetService("CollectionService")

local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function rivet_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end

			local seen = setmetatable({}, { __mode = "k" })

			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end

			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end

			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })

	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end

		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true

			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end

	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)

	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end

game:GetService("RunService").PreRender:Connect(function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_show, rivet_shows[36]) rivet_clock = nil if not ok then error(message, 0) end end)
rivet_watch_tag("Beacon", "BasePart", "side", rivet_shows[30])
rivet_watch_tag("Beacon", "BasePart", "hp", rivet_shows[31])
rivet_watch_tag("Relay", "BasePart", "side", rivet_shows[32])
rivet_watch_tag("Relay", "BasePart", "hp", rivet_shows[33])
rivet_watch_tag("Beacon", "BasePart", nil, rivet_shows[34])
rivet_watch_tag("Relay", "BasePart", nil, rivet_shows[35])
local rivet_names_Side = {"Red", "Blue"}

local function rivet_Beacon_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Beacon_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1000
end

local function rivet_Relay_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Relay_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 300
end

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

local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end

	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end

		local m = rivet_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end

	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)

		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end

		return rivet_as_kids(c, kind)
	end

	local found = look()

	if found ~= nil then
		return found
	end

	local me, done = coroutine.running(), false

	local function finish(v: Instance?)
		if not done then
			done = true

			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end

	local added = x.DescendantAdded:Connect(function()
		local c = look()

		if c ~= nil then
			finish(c)
		end
	end)

	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)

	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_buy_weapon = rivet_remotes:WaitForChild("buy_weapon")
local remote_buy_ability = rivet_remotes:WaitForChild("buy_ability")
local remote_hold = rivet_remotes:WaitForChild("hold")
local remote_fell = rivet_remotes:WaitForChild("fell")
local remote_shots_flew = rivet_remotes:WaitForChild("shots_flew")
local remote_shots_landed = rivet_remotes:WaitForChild("shots_landed")
local remote_fired = rivet_remotes:WaitForChild("fired")
local remote_ability_used = rivet_remotes:WaitForChild("ability_used")
local remote_ring = rivet_remotes:WaitForChild("ring")
local remote_fire = rivet_remotes:WaitForChild("fire")
local remote_use_ability = rivet_remotes:WaitForChild("use_ability")
local remote_show_side = rivet_remotes:WaitForChild("show_side")
local remote_show_lobby = rivet_remotes:WaitForChild("show_lobby")
local remote_show_pick = rivet_remotes:WaitForChild("show_pick")
local remote_pick = rivet_remotes:WaitForChild("pick")
local remote_pick_any = rivet_remotes:WaitForChild("pick_any")
local remote_set_ready = rivet_remotes:WaitForChild("set_ready")
local remote_synced_red_kills = rivet_remotes:WaitForChild("synced_red_kills")
local remote_synced_blue_kills = rivet_remotes:WaitForChild("synced_blue_kills")
local remote_synced_round = rivet_remotes:WaitForChild("synced_round")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_synced_results = rivet_remotes:WaitForChild("synced_results")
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

	function rivet_pack.buy_weapon(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.buy_ability(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.hold(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_unpack.fell(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local n2
			n2, at = readuint(b, at, len)
			local v1 = buffer.readstring(b, at, n2)
			at += n2
			local n4
			n4, at = readuint(b, at, len)
			local v3 = buffer.readstring(b, at, n4)
			at += n4
			local n6
			n6, at = readuint(b, at, len)
			local v5 = buffer.readstring(b, at, n6)
			at += n6
			local v7 = buffer.readu8(b, at)
			a1 = {by = v1, who = v3, with = v5, side = v7}
		end

		return a1
	end

	@native function rivet_unpack.shots_flew(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local v5 = buffer.readu8(b, at)
				local v6 = buffer.readu8(b, at + 1)
				local v7 = vector.create(buffer.readf32(b, at + 2), buffer.readf32(b, at + 6), buffer.readf32(b, at + 10))
				local v8 = vector.create(buffer.readf32(b, at + 14), buffer.readf32(b, at + 18), buffer.readf32(b, at + 22))
				v3 = {id = v4, weapon = v5, side = v6, at = v7, speed = v8}
			end

			a1[i2] = v3
			at += 26
		end

		return a1
	end

	@native function rivet_unpack.shots_landed(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local v5 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				local v6 = buffer.readf64(b, at + 12)
				local v7 = buffer.readu8(b, at + 20)
				v3 = {id = v4, at = v5, blast = v6, side = v7}
			end

			a1[i2] = v3
			at += 21
		end

		return a1
	end

	function rivet_unpack.show_side(b, x)
		local at = 0
		local a1 = buffer.readu8(b, at)
		return a1
	end

	function rivet_unpack.show_pick(b, x)
		local len, at = buffer.len(b), 0
		local a1
		local t1 = buffer.readu8(b, at)
		at += 1

		if t1 == 1 then
			local v2 = buffer.readu8(b, at)
			a1 = v2
			at += 1
		end

		local a2 = buffer.readu8(b, at) == 1
		return a1, a2
	end

	function rivet_pack.pick(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_unpack.synced_red_kills(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_blue_kills(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1 = buffer.readu8(b, at)
			local v2 = buffer.readf64(b, at + 1)
			at += 9
			local v3
			v3, at = readint(b, at, len)
			local v4
			v4, at = readint(b, at, len)
			local v5
			v5, at = readint(b, at, len)
			local v6
			v6, at = readint(b, at, len)
			a1 = {stage = v1, ends = v2, red_players = v3, blue_players = v4, ready = v5, waiting = v6}
		end

		return a1
	end

	@native function rivet_unpack.synced_board(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local n5
				n5, at = readuint(b, at, len)
				local v4 = buffer.readstring(b, at, n5)
				at += n5
				local v6 = buffer.readu8(b, at)
				at += 1
				local v7
				v7, at = readint(b, at, len)
				local v8
				v8, at = readint(b, at, len)
				local v9
				v9, at = readint(b, at, len)
				local v10
				v10, at = readint(b, at, len)
				v3 = {name = v4, side = v6, kills = v7, deaths = v8, hurt = v9, broke = v10}
			end

			a1[i2] = v3
		end

		return a1
	end

	@native function rivet_unpack.synced_results(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1
			local t2 = buffer.readu8(b, at)
			at += 1

			if t2 == 1 then
				local v3 = buffer.readu8(b, at)
				v1 = v3
				at += 1
			end

			local n5
			n5, at = readuint(b, at, len)
			local v4 = buffer.readstring(b, at, n5)
			at += n5
			local n7
			n7, at = readuint(b, at, len)
			local v6 = table.create(n7)

			for i8 = 1, n7 do
				local v9

				do
					local n11
					n11, at = readuint(b, at, len)
					local v10 = buffer.readstring(b, at, n11)
					at += n11
					local v12 = buffer.readu8(b, at)
					at += 1
					local v13
					v13, at = readint(b, at, len)
					local v14
					v14, at = readint(b, at, len)
					local v15
					v15, at = readint(b, at, len)
					local v16
					v16, at = readint(b, at, len)
					v9 = {name = v10, side = v12, kills = v13, deaths = v14, hurt = v15, broke = v16}
				end

				v6[i8] = v9
			end

			a1 = {winner = v1, best = v4, rows = v6}
		end

		return a1
	end
end

local rivet_touch_column: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding)
	local column = rivet_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false

		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- A column at the right, above Roblox's jump button, each button
		-- a seventh of the screen's height across.
		column = Instance.new("Frame")
		column.Name = "Buttons"
		column.AnchorPoint = Vector2.new(1, 1)
		column.Position = UDim2.new(1, -16, 0.6, 0)
		column.Size = UDim2.new(0.15, 0, 0.6, 0)
		column.SizeConstraint = Enum.SizeConstraint.RelativeYY
		column.BackgroundTransparency = 1
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0.03, 0)
		list.Parent = column
		column.Parent = screen
		screen.Parent = gui
		rivet_touch_column = column
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = -#column:GetChildren()
	button.Size = UDim2.new(1, 0, 1, 0)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Parent = column
	binding.UIButton = button
end

local function rivet_input(name: string, actions: { any })
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]

		action.Type = Enum.InputActionType[a[2]]

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action
		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding)
		end

		action.Parent = context
		out[a[1]] = action

		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
					remote:FireServer()
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end

local input_Controls, input_Controls_actions = rivet_input("Controls", {
	{ "fire", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Fire" },
	{ "ability", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Ability" },
	{ "shop", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonY } }, "Shop" },
	{ "board", "Bool", { { KeyCode = Enum.KeyCode.Tab }, { KeyCode = Enum.KeyCode.ButtonSelect } }, "Board" },
	{ "blaster", "Bool", { { KeyCode = Enum.KeyCode.One }, { KeyCode = Enum.KeyCode.DPadUp } }, nil },
	{ "scatter", "Bool", { { KeyCode = Enum.KeyCode.Two }, { KeyCode = Enum.KeyCode.DPadRight } }, nil },
	{ "lance", "Bool", { { KeyCode = Enum.KeyCode.Three }, { KeyCode = Enum.KeyCode.DPadDown } }, nil },
	{ "mortar", "Bool", { { KeyCode = Enum.KeyCode.Four }, { KeyCode = Enum.KeyCode.DPadLeft } }, nil },
})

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

local function rivet_merge(shape: any, old: any, new: any): any
	if type(shape) ~= "table" or shape.cases then
		return new
	elseif shape.maybe then
		if new == nil then
			return nil
		end

		return rivet_merge(shape.maybe, old, new)
	elseif type(old) ~= "table" or type(new) ~= "table" then
		return new
	elseif shape.list then
		local n = #old

		for i, item in new do
			old[i] = rivet_merge(shape.list, old[i], item)
		end

		for i = #new + 1, n do
			old[i] = nil
		end
	elseif shape.map then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end

		for k, item in new do
			old[k] = rivet_merge(shape.map, old[k], item)
		end
	else
		for _, field in shape.fields do
			old[field[1]] = rivet_merge(field[2], old[field[1]], new[field[1]])
		end
	end

	return old
end

local function rivet_mine(name: string, fresh: () -> any, fields: { any }, ...: RivetSet)
	local shows = { ... }
	local mine = { record = fresh() }
	local remote = game:GetService("ReplicatedStorage"):WaitForChild("RivetSaved"):WaitForChild(name)

	remote.OnClientEvent:Connect(function(raw)
		if type(raw) ~= "table" then
			return
		end

		local record = mine.record
		local gone = raw["-nil"]

		for _, field in fields do
			local v = raw[field[1]]

			if v == nil and type(gone) == "table" and type(field[2]) == "table" and field[2].maybe
				and table.find(gone, field[1]) then
				record[field[1]] = nil
			elseif v ~= nil then
				local fits, value = rivet_decode(field[2], v)

				if fits then
					record[field[1]] = rivet_merge(field[2], record[field[1]], value)
				end
			end
		end

		rivet_show_sets(nil, nil, table.unpack(shows))
	end)

	return mine
end

local Fighter = rivet_mine("Fighter", function()
	return {wins = 0, kills = 0, coins = 0, losses = 0, deaths = 0, guns = {[0] = 1}, powers = {[0] = true}, weapon = 0, ability = 0, packs = 0}
end, {
	{"wins", "int", nil},
	{"kills", "int", nil},
	{"coins", "int", nil},
	{"losses", "int", nil},
	{"deaths", "int", nil},
	{"guns", {key = {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, map = "int"}, nil},
	{"powers", {key = {cases = {"Dash", "Shield", "Mend", "Turret"}}, map = "bool"}, nil},
	{"weapon", {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, nil},
	{"ability", {cases = {"Dash", "Shield", "Mend", "Turret"}}, nil},
	{"packs", "int", nil},
}, rivet_shows[17], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[21], rivet_shows[22], rivet_shows[29])

local flash

@native local function rivet_show_Side(value: number)
	if value == 0 then
		return "Red"
	else
		return "Blue"
	end
end

@native local function rivet_show_Weapon(value: number)
	if value == 0 then
		return "Blaster"
	elseif value == 1 then
		return "Scatter"
	elseif value == 2 then
		return "Lance"
	else
		return "Mortar"
	end
end

local function rivet_show_Ability(value: number)
	if value == 0 then
		return "Dash"
	elseif value == 1 then
		return "Shield"
	elseif value == 2 then
		return "Mend"
	else
		return "Turret"
	end
end

@native local function Weapon_gun(self: number)
	if self == 0 then
		return {damage = 14, speed = 110, reach = 180, wait = 0.35, pellets = 1, spread = 0, splash = 0, drops = false, pierces = false, walls = 1}
	elseif self == 1 then
		return {damage = 8, speed = 140, reach = 70, wait = 0.9, pellets = 6, spread = 4, splash = 0, drops = false, pierces = false, walls = 1}
	elseif self == 2 then
		return {damage = 40, speed = 420, reach = 320, wait = 1.4, pierces = true, pellets = 1, spread = 0, splash = 0, drops = false, walls = 1}
	else
		return {damage = 50, speed = 75, reach = 260, wait = 2.2, splash = 12, drops = true, walls = 1.5, pellets = 1, spread = 0, pierces = false}
	end
end

local function Weapon_says(self: number)
	if self == 0 then
		return "Steady orbs. Good at any range."
	elseif self == 1 then
		return "Six pellets at once. Deadly up close."
	elseif self == 2 then
		return "A fast bolt through everyone in its way."
	else
		return "A shell that lands where you aim. Breaks beacons."
	end
end

local function Weapon_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 60
	elseif self == 2 then
		return 120
	else
		return 200
	end
end

local function Weapon_all()
	return {0, 1, 2, 3}
end

local function Ability_says(self: number)
	if self == 0 then
		return "A quick jump the way you face."
	elseif self == 1 then
		return "A bubble that stops enemy shots for 4 s."
	elseif self == 2 then
		return "Heals you and your side near you."
	else
		return "A turret that fires at enemies for 12 s."
	end
end

local function Ability_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 80
	elseif self == 2 then
		return 80
	else
		return 150
	end
end

local function Ability_all()
	return {0, 1, 2, 3}
end

@native local function fly(at: vector, speed: vector, dt: number)
	return at + speed * dt
end

@native local function fall(speed: vector, dt: number, drops: boolean)
	return if drops then speed - Vector3.new(0, 60 * dt, 0) else speed
end

local function upgrade_price(level: number)
	local _1 = math.round(30 * 2 ^ (level - 2))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end

local RED: Color3 = Color3.fromRGB(220, 64, 64)
local BLUE: Color3 = Color3.fromRGB(64, 128, 235)
local GOLD: Color3 = Color3.fromRGB(240, 196, 80)
local PANEL: Color3 = Color3.fromRGB(26, 28, 36)
local DARK: Color3 = Color3.fromRGB(16, 17, 22)
local GREY: Color3 = Color3.fromRGB(92, 94, 104)
local GREEN: Color3 = Color3.fromRGB(70, 170, 100)
local LIGHT: Color3 = Color3.fromRGB(238, 238, 232)
local ROBUX: Color3 = Color3.fromRGB(0, 176, 111)

@native local function side_color(side: number)
	if side == 0 then
		return RED
	else
		return BLUE
	end
end

local function maybe_color(side: number?)
	return if side ~= nil then side_color(side) else GREY
end

@native local function shot_size(weapon: number)
	if weapon == 0 then
		return 1.6
	elseif weapon == 1 then
		return 0.8
	elseif weapon == 2 then
		return 1
	else
		return 2.4
	end
end

local function ability_color(ability: number)
	if ability == 0 then
		return GOLD
	elseif ability == 1 then
		return Color3.fromRGB(120, 200, 255)
	elseif ability == 2 then
		return GREEN
	else
		return Color3.fromRGB(200, 150, 255)
	end
end

@native local function beacon_of(side: number)
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == side then
			return beacon_
		end
	end

	return nil
end

local function beacon_hp(side: number)
	local _3
	local it_ = beacon_of(side)

	if it_ ~= nil then
		_3 = rivet_Beacon_hp(it_)
	else
		_3 = nil
	end

	local _2 = _3

	if _2 == nil then
		_2 = 0
	end

	return _2
end

@native local function relays_up(side: number)
	local n: number = 0

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == side and rivet_Relay_hp(relay_) > 0 then
			n += 1
		end
	end

	return n
end

local note: string = ""
local notes: number = 0

@native local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local red_kills: number = 0

local function synced_red_kills(value: number)
	red_kills = value
	rivet_show(rivet_shows[2])
end

remote_synced_red_kills.OnClientEvent:Connect(rivet_thread("remote `synced_red_kills`", function(...)
	synced_red_kills(rivet_unpack.synced_red_kills(...))
end, true))

local blue_kills: number = 0

local function synced_blue_kills(value: number)
	blue_kills = value
	rivet_show(rivet_shows[3])
end

remote_synced_blue_kills.OnClientEvent:Connect(rivet_thread("remote `synced_blue_kills`", function(...)
	synced_blue_kills(rivet_unpack.synced_blue_kills(...))
end, true))

local feed: {any} = {}

@native local function fell(line: {any})
	table.insert(feed, {fell = line, ends = os.clock() + 8})
	rivet_show(rivet_shows[4])
	local feed_len: number = #feed

	if feed_len > 5 then
		local last: {any} = {}

		for i = feed_len - 4, feed_len do
			table.insert(last, feed[i] or rivet_past_end(feed, i))
		end

		feed = last
		rivet_show(rivet_shows[4])
	end

	task.delay(8.1, rivet_thread("`after` at combat.rivet:44", @native function()
		do
			local _4 = feed
			local _5 = 0

			for _6 = 1, #_4 do
				local l = _4[_6]

				if l.ends > os.clock() then
					_5 += 1
					_4[_5] = l
				end
			end

			for _6 = #_4, _5 + 1, -1 do
				_4[_6] = nil
			end
		end

		rivet_show(rivet_shows[4])
	end, true))
end

remote_fell.OnClientEvent:Connect(rivet_thread("remote `fell`", function(...)
	fell(rivet_unpack.fell(...))
end, true))

local drawn: {any} = {}
local ids: {any} = {}

@native local function shots_flew(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	for _ = 1, rivet_n do
		local f_id_
		f_id_, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
		local f_weapon = buffer.readu8(rivet_b, rivet_at)
		local f_side = buffer.readu8(rivet_b, rivet_at + 1)
		local f_at = vector.create(buffer.readf32(rivet_b, rivet_at + 2), buffer.readf32(rivet_b, rivet_at + 6), buffer.readf32(rivet_b, rivet_at + 10))
		local f_speed = vector.create(buffer.readf32(rivet_b, rivet_at + 14), buffer.readf32(rivet_b, rivet_at + 18), buffer.readf32(rivet_b, rivet_at + 22))
		rivet_at += 26
		local part = Instance.new("Part")
		part.Name = "Shot"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1, 1, 1) * shot_size(f_weapon)
		part.CFrame = CFrame.new(f_at)
		part.Color = side_color(f_side)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CastShadow = false
		part.Parent = workspace
		local f_id: number = f_id_
		drawn[f_id] = {part = part, speed = f_speed, drops = Weapon_gun(f_weapon).drops}
		table.insert(ids, f_id)
	end
end

remote_shots_flew.OnClientEvent:Connect(rivet_thread("remote `shots_flew`", shots_flew, true))

@native local function shots_landed(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)

	for _ = 1, rivet_n do
		local l_id
		l_id, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
		local l_at = vector.create(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))
		local l_blast_ = buffer.readf64(rivet_b, rivet_at + 12)
		local l_side = buffer.readu8(rivet_b, rivet_at + 20)
		rivet_at += 21
		local d: {any}? = drawn[l_id]

		if d ~= nil then
			d.part:Destroy()
			drawn[l_id] = nil
		end

		local l_blast: number = l_blast_

		if l_blast > 0 then
			flash(l_at, side_color(l_side), l_blast * 2)
		else
			flash(l_at, GOLD, 2.5)
		end
	end

	do
		local _7 = 0

		for _8 = 1, #ids do
			local id = ids[_8]

			if drawn[id] ~= nil then
				_7 += 1
				ids[_7] = id
			end
		end

		for _8 = #ids, _7 + 1, -1 do
			ids[_8] = nil
		end
	end
end

remote_shots_landed.OnClientEvent:Connect(rivet_thread("remote `shots_landed`", shots_landed, true))

@native function flash(at: vector, color: Color3, size: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.2, rivet_thread("`after` at shots.rivet:310", function()
		part:Destroy()
	end, true))
end

do
	RunService.RenderStepped:Connect(rivet_thread("`on` at shots.rivet:316", @native function(dt: number)
		for _, id: number in ids do
			local d: {any} = drawn[id]

			if d == nil then
				continue
			end

			local d_part = d.part
			d_part.Position = fly(d_part.Position, d.speed, dt)
			d.speed = fall(d.speed, dt, d.drops)
		end
	end, true))
end

local fire_ready: boolean = true
local ability_ready: boolean = true

local function fired(seconds: number)
	fire_ready = false
	rivet_show(rivet_shows[5])

	task.delay(seconds, rivet_thread("`after` at weapons.rivet:18", function()
		fire_ready = true
		rivet_show(rivet_shows[5])
	end, true))
end

remote_fired.OnClientEvent:Connect(rivet_thread("remote `fired`", fired, true))

local function ability_used(seconds: number)
	ability_ready = false
	rivet_show(rivet_shows[6])

	task.delay(seconds, rivet_thread("`after` at weapons.rivet:26", function()
		ability_ready = true
		rivet_show(rivet_shows[6])
	end, true))
end

remote_ability_used.OnClientEvent:Connect(rivet_thread("remote `ability_used`", ability_used, true))

local function ring(at: vector, color: Color3, size: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.4, size, size)
	part.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90))
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.5
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace

	task.delay(0.4, rivet_thread("`after` at weapons.rivet:46", function()
		part:Destroy()
	end, true))
end

remote_ring.OnClientEvent:Connect(rivet_thread("remote `ring`", ring, true))
local round: {any} = {stage = 0, ends = (rivet_clock or workspace:GetServerTimeNow()), red_players = 0, blue_players = 0, ready = 0, waiting = 0}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[7])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[8])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local results: {any} = {winner = nil, best = "", rows = {}}

local function synced_results(value: {any})
	results = value
	rivet_show(rivet_shows[9])
end

remote_synced_results.OnClientEvent:Connect(rivet_thread("remote `synced_results`", function(...)
	synced_results(rivet_unpack.synced_results(...))
end, true))

local mine: number? = nil
local picked: number? = nil
local is_ready: boolean = false

@native local function show_side(side: number)
	mine = side
	rivet_show(rivet_shows[10])
end

remote_show_side.OnClientEvent:Connect(rivet_thread("remote `show_side`", function(...)
	show_side(rivet_unpack.show_side(...))
end, true))

local function show_lobby()
	mine = nil
	picked = nil
	is_ready = false
	rivet_show_sets(nil, nil, rivet_shows[10], rivet_shows[11], rivet_shows[12])
end

remote_show_lobby.OnClientEvent:Connect(rivet_thread("remote `show_lobby`", show_lobby, true))

local function show_pick(side: number?, ok: boolean)
	picked = side
	is_ready = ok
	rivet_show_sets(nil, nil, rivet_shows[11], rivet_shows[12])
end

remote_show_pick.OnClientEvent:Connect(rivet_thread("remote `show_pick`", function(...)
	show_pick(rivet_unpack.show_pick(...))
end, true))

local shop_open: boolean = false

local function pay_color(cost: number)
	return if Fighter.record.coins >= cost then GREEN else GREY
end

local function weapon_button(weapon: number)
	local level: number = Fighter.record.guns[weapon]

	if level == nil then
		return `{Weapon_price(weapon)}`
	end

	return if level >= 5 then "Best" else `Level {level + 1}: {upgrade_price(level + 1)}`
end

local function weapon_cost(weapon: number)
	local level: number = Fighter.record.guns[weapon]

	if level == nil then
		return Weapon_price(weapon)
	end

	return if level >= 5 then 1000000 else upgrade_price(level + 1)
end

local function weapon_row(weapon: number, order: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 58)
	frame.LayoutOrder = order

	local function _9()
		if Fighter.record.weapon == weapon then
			frame.BackgroundColor3 = DARK
		else
			frame.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(frame, _9, rivet_shows[21])

	do
		do
			local _10 = Instance.new("UICorner")
			_10.CornerRadius = UDim.new(0, 8)
			_10.Parent = frame
		end

		do
			local _11 = Instance.new("TextLabel")

			local function _12()
				local _13 = rivet_show_Weapon(weapon)
				local _14
				local level: number? = Fighter.record.guns[weapon]

				if level ~= nil then
					_14 = `  level {level}`
				else
					_14 = ""
				end

				_11.Text = `{order}  {_13}{_14}`
			end

			rivet_follow(_11, _12, rivet_shows[19], rivet_shows[29])
			_11.Position = UDim2.new(0, 10, 0, 4)
			_11.Size = UDim2.new(1, -250, 0, 28)
			_11.BackgroundTransparency = 1
			_11.TextColor3 = LIGHT
			_11.TextScaled = true
			_11.TextXAlignment = Enum.TextXAlignment.Left
			_11.Font = Enum.Font.BuilderSansBold
			_11.Parent = frame
		end

		do
			local _15 = Instance.new("TextLabel")
			_15.Text = Weapon_says(weapon)
			_15.Position = UDim2.new(0, 10, 0, 32)
			_15.Size = UDim2.new(1, -250, 0, 20)
			_15.BackgroundTransparency = 1
			_15.TextColor3 = GOLD
			_15.TextScaled = true
			_15.TextXAlignment = Enum.TextXAlignment.Left
			_15.Parent = frame
		end

		local take = Instance.new("TextButton")

		local function _16()
			if Fighter.record.weapon == weapon then
				take.Text = "In hand"
			else
				take.Text = "Hold"
			end
		end

		rivet_follow(take, _16, rivet_shows[21])

		local function _17()
			take.Visible = Fighter.record.guns[weapon] ~= nil
		end

		rivet_follow(take, _17, rivet_shows[19], rivet_shows[29])
		take.Position = UDim2.new(1, -236, 0.5, -20)
		take.Size = UDim2.new(0, 80, 0, 40)
		take.BackgroundColor3 = GREY
		take.TextColor3 = LIGHT
		take.TextScaled = true

		do
			do
				local _18 = Instance.new("UICorner")
				_18.CornerRadius = UDim.new(0, 6)
				_18.Parent = take
			end
		end

		take.Parent = frame

		take.Activated:Connect(rivet_thread("`on` at shop.rivet:63", function()
			local _19 = buffer.create(1)
			buffer.writeu8(_19, 0, weapon)
			remote_hold:FireServer(_19)
		end, true))

		local buy = Instance.new("TextButton")

		local function _20()
			buy.Text = weapon_button(weapon)
		end

		rivet_follow(buy, _20, rivet_shows[19], rivet_shows[29])
		buy.Position = UDim2.new(1, -148, 0.5, -20)
		buy.Size = UDim2.new(0, 140, 0, 40)

		local function _21()
			buy.BackgroundColor3 = pay_color(weapon_cost(weapon))
		end

		rivet_follow(buy, _21, rivet_shows[18], rivet_shows[19], rivet_shows[29])
		buy.TextColor3 = LIGHT
		buy.TextScaled = true
		buy.Font = Enum.Font.BuilderSansBold

		do
			do
				local _22 = Instance.new("UICorner")
				_22.CornerRadius = UDim.new(0, 6)
				_22.Parent = buy
			end
		end

		buy.Parent = frame

		buy.Activated:Connect(rivet_thread("`on` at shop.rivet:79", function()
			local _23 = buffer.create(1)
			buffer.writeu8(_23, 0, weapon)
			remote_buy_weapon:FireServer(_23)
		end, true))
	end

	return frame
end

local function ability_row(ability: number, order: number)
	local owned: boolean = Fighter.record.powers[ability] == true
	local frame_ = Instance.new("Frame")
	frame_.Size = UDim2.new(1, 0, 0, 58)
	frame_.LayoutOrder = order

	local function _24()
		if Fighter.record.ability == ability then
			frame_.BackgroundColor3 = DARK
		else
			frame_.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(frame_, _24, rivet_shows[17])

	do
		do
			local _25 = Instance.new("UICorner")
			_25.CornerRadius = UDim.new(0, 8)
			_25.Parent = frame_
		end

		do
			local _26 = Instance.new("TextLabel")
			_26.Text = `{rivet_show_Ability(ability)}`
			_26.Position = UDim2.new(0, 10, 0, 4)
			_26.Size = UDim2.new(1, -170, 0, 28)
			_26.BackgroundTransparency = 1
			_26.TextColor3 = ability_color(ability)
			_26.TextScaled = true
			_26.TextXAlignment = Enum.TextXAlignment.Left
			_26.Font = Enum.Font.BuilderSansBold
			_26.Parent = frame_
		end

		do
			local _27 = Instance.new("TextLabel")
			_27.Text = Ability_says(ability)
			_27.Position = UDim2.new(0, 10, 0, 32)
			_27.Size = UDim2.new(1, -170, 0, 20)
			_27.BackgroundTransparency = 1
			_27.TextColor3 = GOLD
			_27.TextScaled = true
			_27.TextXAlignment = Enum.TextXAlignment.Left
			_27.Parent = frame_
		end

		local take = Instance.new("TextButton")

		local function _28()
			if Fighter.record.ability == ability then
				take.Text = "On Q"
			elseif owned then
				take.Text = "Use on Q"
			else
				take.Text = `{Ability_price(ability)}`
			end
		end

		rivet_follow(take, _28, rivet_shows[17])
		take.Position = UDim2.new(1, -148, 0.5, -20)
		take.Size = UDim2.new(0, 140, 0, 40)

		local function _29()
			if owned then
				take.BackgroundColor3 = GREY
			else
				take.BackgroundColor3 = pay_color(Ability_price(ability))
			end
		end

		rivet_follow(take, _29, rivet_shows[18])
		take.TextColor3 = LIGHT
		take.TextScaled = true
		take.Font = Enum.Font.BuilderSansBold

		do
			do
				local _30 = Instance.new("UICorner")
				_30.CornerRadius = UDim.new(0, 6)
				_30.Parent = take
			end
		end

		take.Parent = frame_

		take.Activated:Connect(rivet_thread("`on` at shop.rivet:128", function()
			local _31 = buffer.create(1)
			buffer.writeu8(_31, 0, ability)
			remote_buy_ability:FireServer(_31)
		end, true))
	end

	return frame_
end

do
	local function _32()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "shop.rivet:136")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Shop"
		screengui.ResetOnSpawn = false

		do
			local toggle = Instance.new("TextButton")

			local function _33()
				if shop_open then
					toggle.Text = "Close (B)"
				else
					toggle.Text = "Shop (B)"
				end
			end

			rivet_follow(toggle, _33, rivet_shows[13])
			toggle.Position = UDim2.new(1, -152, 0, 16)
			toggle.Size = UDim2.new(0, 136, 0, 40)
			toggle.BackgroundColor3 = GOLD
			toggle.TextColor3 = PANEL
			toggle.TextScaled = true
			toggle.Font = Enum.Font.BuilderSansBold

			do
				do
					local _34 = Instance.new("UICorner")
					_34.CornerRadius = UDim.new(0, 8)
					_34.Parent = toggle
				end
			end

			toggle.Parent = screengui

			toggle.Activated:Connect(rivet_thread("`on` at shop.rivet:151", function()
				shop_open = not shop_open
				rivet_show(rivet_shows[13])
			end, true))

			local frame__ = Instance.new("Frame")

			local function _35()
				frame__.Visible = shop_open
			end

			rivet_follow(frame__, _35, rivet_shows[13])
			frame__.Position = UDim2.new(0.5, -320, 0.5, -250)
			frame__.Size = UDim2.new(0, 640, 0, 500)
			frame__.BackgroundColor3 = PANEL
			frame__.BackgroundTransparency = 0.05

			do
				do
					local _36 = Instance.new("UICorner")
					_36.CornerRadius = UDim.new(0, 12)
					_36.Parent = frame__
				end

				do
					local _37 = Instance.new("UIPadding")
					_37.PaddingTop = UDim.new(0, 10)
					_37.PaddingBottom = UDim.new(0, 10)
					_37.PaddingLeft = UDim.new(0, 10)
					_37.PaddingRight = UDim.new(0, 10)
					_37.Parent = frame__
				end

				do
					local _38 = Instance.new("UIListLayout")
					_38.Padding = UDim.new(0, 6)
					_38.SortOrder = Enum.SortOrder.LayoutOrder
					_38.Parent = frame__
				end

				do
					local _39 = Instance.new("TextLabel")

					local function _40()
						_39.Text = `Shop: {Fighter.record.coins} coins`
					end

					rivet_follow(_39, _40, rivet_shows[18])
					_39.Size = UDim2.new(1, 0, 0, 30)
					_39.LayoutOrder = 0
					_39.BackgroundTransparency = 1
					_39.TextColor3 = GOLD
					_39.TextScaled = true
					_39.Font = Enum.Font.BuilderSansBold
					_39.Parent = frame__
				end

				do
					for i = 1, 4 do
						local _41 = Weapon_all()
						weapon_row(_41[i] or rivet_past_end(_41, i), i).Parent = frame__
					end
				end

				do
					for i = 1, 4 do
						local _42 = Ability_all()
						ability_row(_42[i] or rivet_past_end(_42, i), 10 + i).Parent = frame__
					end
				end

				local pack = Instance.new("TextButton")
				pack.Text = `{250} coins for Robux`
				pack.Size = UDim2.new(1, 0, 0, 44)
				pack.LayoutOrder = 20
				pack.BackgroundColor3 = ROBUX
				pack.TextColor3 = LIGHT
				pack.TextScaled = true
				pack.Font = Enum.Font.BuilderSansBold

				do
					do
						local _43 = Instance.new("UICorner")
						_43.CornerRadius = UDim.new(0, 8)
						_43.Parent = pack
					end
				end

				pack.Parent = frame__

				pack.Activated:Connect(rivet_thread("`on` at shop.rivet:203", function()
					game:GetService("MarketplaceService"):PromptProductPurchase(game:GetService("Players").LocalPlayer, 3746135600)
				end, true))
			end

			frame__.Parent = screengui
		end

		screengui.Parent = gui
	end

	_32()
end

local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _44 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _44 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _44
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local _45 = math.floor(math.max(seconds, 0) + 1e-6)
	if _45 * 0 ~= 0 then rivet_whole("math.floor") end
	local whole: number = _45
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _46 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _46 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_46 / scale, places)
end

local health: number = 100
local max_health: number = 100
local board_open: boolean = false

local function round_text()
	local _47 = round.stage

	if _47 == 0 then
		return "Waiting for players"
	elseif _47 == 1 then
		return `The match starts in {clock_to(round.ends, 0)}`
	elseif _47 == 2 then
		return clock_to(round.ends, 0)
	else
		local side: number? = results.winner

		if side ~= nil then
			return `{rivet_show_Side(side)} wins!`
		else
			return "A draw"
		end
	end
end

local function side_text()
	local side: number? = mine

	if side ~= nil then
		return `You are {rivet_show_Side(side)}: break the other beacon`
	else
		return "In the lobby"
	end
end

local function kills(side: number)
	return if side == 0 then red_kills else blue_kills
end

local function relay_marks(side: number)
	local up: number = relays_up(side)
	return if up == 0 then "relays down" else if up == 1 then "1 relay" else `{up} relays`
end

local function beacon_bar(side: number, x: number)
	local frame___ = Instance.new("Frame")
	frame___.Position = UDim2.new(x, 12, 0, 46)
	frame___.Size = UDim2.new(0.5, -24, 0, 34)
	frame___.BackgroundTransparency = 1

	do
		local frame____ = Instance.new("Frame")
		frame____.Size = UDim2.new(1, 0, 0, 14)
		frame____.BackgroundColor3 = GREY

		do
			do
				local _48 = Instance.new("UICorner")
				_48.CornerRadius = UDim.new(0, 7)
				_48.Parent = frame____
			end

			local frame_____ = Instance.new("Frame")

			local function _49()
				frame_____.Size = UDim2.new(beacon_hp(side) / 1000, 0, 1, 0)
			end

			rivet_follow(frame_____, _49, rivet_shows[30], rivet_shows[31], rivet_shows[34])
			frame_____.BackgroundColor3 = side_color(side)

			do
				do
					local _50 = Instance.new("UICorner")
					_50.CornerRadius = UDim.new(0, 7)
					_50.Parent = frame_____
				end
			end

			frame_____.Parent = frame____
		end

		frame____.Parent = frame___

		do
			local _51 = Instance.new("TextLabel")

			local function _52()
				_51.Text = `{rivet_show_Side(side)} {beacon_hp(side)}   {relay_marks(side)}   {kills(side)} kills`
			end

			rivet_follow(_51, _52, rivet_shows[2], rivet_shows[3], rivet_shows[30], rivet_shows[31], rivet_shows[32], rivet_shows[33], rivet_shows[34], rivet_shows[35])
			_51.Position = UDim2.new(0, 0, 0, 17)
			_51.Size = UDim2.new(1, 0, 0, 16)
			_51.BackgroundTransparency = 1
			_51.TextColor3 = LIGHT
			_51.TextScaled = true
			_51.Parent = frame___
		end
	end

	return frame___
end

local function weapon_text()
	local weapon: number = Fighter.record.weapon
	local level: number = Fighter.record.guns[weapon] or 1
	return `{rivet_show_Weapon(weapon)} {level}: click`
end

@native local function owned_text()
	local owned: {any} = {}
	local key: number = 1

	for _, weapon: number in Weapon_all() do
		if Fighter.record.guns[weapon] ~= nil then
			table.insert(owned, `{key} {rivet_show_Weapon(weapon)}`)
		end

		key += 1
	end

	return table.concat(owned, "   ")
end

local function pick_color(side: number?)
	return if picked == side then maybe_color(side) else DARK
end

local function lobby_text()
	local _53 = round.stage

	if _53 == 1 then
		return `Starts in {clock_to(round.ends, 0)}   {round.ready} of {round.waiting} ready`
	elseif _53 == 0 then
		return "Waiting for players"
	else
		return "A match is on: you join the next one"
	end
end

local function row_label(row: {any}, order: number)
	local _54 = Instance.new("TextLabel")
	_54.Text = `{row.name}    {row.kills} / {row.deaths}    {row.hurt} hurt    {row.broke} broken`
	_54.Size = UDim2.new(1, 0, 0, 26)
	_54.LayoutOrder = order
	_54.BackgroundColor3 = side_color(row.side)
	_54.BackgroundTransparency = 0.6
	_54.TextColor3 = LIGHT
	_54.TextScaled = true
	_54.TextXAlignment = Enum.TextXAlignment.Left
	return _54
end

local function side_title(side: number)
	local _55 = Instance.new("TextLabel")
	_55.Text = `{rivet_show_Side(side)}`
	_55.Size = UDim2.new(1, 0, 0, 28)
	_55.LayoutOrder = 0
	_55.BackgroundTransparency = 1
	_55.TextColor3 = side_color(side)
	_55.TextScaled = true
	_55.Font = Enum.Font.BuilderSansBold
	return _55
end

local function result_list(side: number, x: number)
	local frame______ = Instance.new("Frame")
	frame______.Position = UDim2.new(x, 8, 0, 44)
	frame______.Size = UDim2.new(0.5, -16, 1, -52)
	frame______.BackgroundTransparency = 1

	do
		do
			local _56 = Instance.new("UIListLayout")
			_56.Padding = UDim.new(0, 4)
			_56.SortOrder = Enum.SortOrder.LayoutOrder
			_56.Parent = frame______
		end

		side_title(side).Parent = frame______

		@native local function _57()
			local function _58(row: {any}, _59)
				do
					if row.side == side then
						local _60 = row_label(row, 1)
						_60.Parent = frame______
						rivet_made(_59, _60)
					end
				end
			end

			for _, row: {any} in results.rows do
				rivet_row(row, _58)
			end
		end

		rivet_rows(frame______, _57, true, "flat", rivet_shows[9])
	end

	return frame______
end

local function board_list(side: number, x: number)
	local frame_______ = Instance.new("Frame")
	frame_______.Position = UDim2.new(x, 8, 0, 44)
	frame_______.Size = UDim2.new(0.5, -16, 1, -52)
	frame_______.BackgroundTransparency = 1

	do
		do
			local _61 = Instance.new("UIListLayout")
			_61.Padding = UDim.new(0, 4)
			_61.SortOrder = Enum.SortOrder.LayoutOrder
			_61.Parent = frame_______
		end

		side_title(side).Parent = frame_______

		@native local function _62()
			local function _63(row: {any}, _64)
				do
					if row.side == side then
						local _65 = row_label(row, 1)
						_65.Parent = frame_______
						rivet_made(_64, _65)
					end
				end
			end

			for _, row: {any} in board do
				rivet_row(row, _63)
			end
		end

		rivet_rows(frame_______, _62, true, "flat", rivet_shows[8])
	end

	return frame_______
end

local function feed_text(line: {any})
	local line_fell: {any} = line.fell
	return `{line_fell.by}  [{line_fell.with}]  {line_fell.who}`
end

do
	local function _66()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:184")

		if gui == nil then
			return
		end

		local screengui_ = Instance.new("ScreenGui")
		screengui_.Name = "Beacons"
		screengui_.ResetOnSpawn = false

		do
			local frame________ = Instance.new("Frame")
			frame________.Position = UDim2.new(0.5, -260, 0, 12)
			frame________.Size = UDim2.new(0, 520, 0, 88)
			frame________.BackgroundColor3 = PANEL
			frame________.BackgroundTransparency = 0.1

			do
				do
					local _67 = Instance.new("UICorner")
					_67.CornerRadius = UDim.new(0, 10)
					_67.Parent = frame________
				end

				do
					local _68 = Instance.new("TextLabel")
					local _69

					local function _70()
						local _71
						_71 = round_text()

						if _71 ~= _69 then
							_69 = _71
							_68.Text = _71
						end
					end

					rivet_follow(_68, _70, rivet_shows[7], rivet_shows[9], rivet_shows[24], rivet_shows[27], rivet_shows[36])
					_68.Position = UDim2.new(0, 12, 0, 6)
					_68.Size = UDim2.new(1, -24, 0, 34)
					_68.BackgroundTransparency = 1

					local function _72()
						if round.stage == 3 then
							_68.TextColor3 = maybe_color(results.winner)
						else
							_68.TextColor3 = LIGHT
						end
					end

					rivet_follow(_68, _72, rivet_shows[7], rivet_shows[9], rivet_shows[27])
					_68.TextScaled = true
					_68.Font = Enum.Font.BuilderSansBold
					_68.Parent = frame________
				end

				beacon_bar(0, 0).Parent = frame________
				beacon_bar(1, 0.5).Parent = frame________
			end

			frame________.Parent = screengui_
			local textlabel = Instance.new("TextLabel")

			local function _73()
				textlabel.Text = side_text()
			end

			rivet_follow(textlabel, _73, rivet_shows[10])
			textlabel.Position = UDim2.new(0.5, -200, 0, 108)
			textlabel.Size = UDim2.new(0, 400, 0, 28)

			local function _74()
				textlabel.BackgroundColor3 = maybe_color(mine)
			end

			rivet_follow(textlabel, _74, rivet_shows[10])
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _75 = Instance.new("UICorner")
					_75.CornerRadius = UDim.new(0, 8)
					_75.Parent = textlabel
				end
			end

			textlabel.Parent = screengui_

			do
				local _76 = Instance.new("TextLabel")

				local function _77()
					_76.Text = `{Fighter.record.coins} coins    {Fighter.record.wins} wins`
				end

				rivet_follow(_76, _77, rivet_shows[18], rivet_shows[22])
				_76.Position = UDim2.new(0, 16, 0, 16)
				_76.Size = UDim2.new(0, 300, 0, 32)
				_76.BackgroundTransparency = 1
				_76.TextColor3 = GOLD
				_76.TextStrokeTransparency = 0.4
				_76.TextScaled = true
				_76.TextXAlignment = Enum.TextXAlignment.Left
				_76.Font = Enum.Font.BuilderSansBold
				_76.Parent = screengui_
			end

			local frame_________ = Instance.new("Frame")
			frame_________.Position = UDim2.new(1, -336, 0, 70)
			frame_________.Size = UDim2.new(0, 320, 0, 160)
			frame_________.BackgroundTransparency = 1

			do
				do
					local _78 = Instance.new("UIListLayout")
					_78.Padding = UDim.new(0, 4)
					_78.SortOrder = Enum.SortOrder.LayoutOrder
					_78.Parent = frame_________
				end

				@native local function _79()
					local function _80(line: {any}, _81)
						do
							local _82 = Instance.new("TextLabel")
							_82.Text = feed_text(line)
							_82.Size = UDim2.new(1, 0, 0, 26)
							_82.BackgroundColor3 = side_color(line.fell.side)
							_82.BackgroundTransparency = 0.35
							_82.TextColor3 = LIGHT
							_82.TextScaled = true
							_82.Parent = frame_________
							rivet_made(_81, _82)
						end
					end

					for _, line: {any} in feed do
						rivet_row(line, _80)
					end
				end

				rivet_rows(frame_________, _79, true, "deep", rivet_shows[4])
			end

			frame_________.Parent = screengui_
			local frame__________ = Instance.new("Frame")

			local function _83()
				frame__________.Visible = mine ~= nil
			end

			rivet_follow(frame__________, _83, rivet_shows[10])
			frame__________.Position = UDim2.new(0, 16, 1, -60)
			frame__________.Size = UDim2.new(0, 260, 0, 40)
			frame__________.BackgroundColor3 = PANEL

			do
				do
					local _84 = Instance.new("UICorner")
					_84.CornerRadius = UDim.new(0, 8)
					_84.Parent = frame__________
				end

				local frame___________ = Instance.new("Frame")

				local function _85()
					frame___________.Size = UDim2.new(math.max(0, health / max_health), 0, 1, 0)
				end

				rivet_follow(frame___________, _85, rivet_shows[14], rivet_shows[15])

				local function _86()
					if health > max_health / 3 then
						frame___________.BackgroundColor3 = GREEN
					else
						frame___________.BackgroundColor3 = RED
					end
				end

				rivet_follow(frame___________, _86, rivet_shows[14], rivet_shows[15])

				do
					do
						local _87 = Instance.new("UICorner")
						_87.CornerRadius = UDim.new(0, 8)
						_87.Parent = frame___________
					end
				end

				frame___________.Parent = frame__________

				do
					local _88 = Instance.new("TextLabel")

					local function _89()
						local _90 = math.ceil(health)
						if _90 * 0 ~= 0 then rivet_whole("math.ceil") end
						_88.Text = `{_90}`
					end

					rivet_follow(_88, _89, rivet_shows[14])
					_88.Size = UDim2.new(1, 0, 1, 0)
					_88.BackgroundTransparency = 1
					_88.TextColor3 = LIGHT
					_88.TextScaled = true
					_88.Font = Enum.Font.BuilderSansBold
					_88.Parent = frame__________
				end
			end

			frame__________.Parent = screengui_
			local frame____________ = Instance.new("Frame")

			local function _91()
				frame____________.Visible = mine ~= nil
			end

			rivet_follow(frame____________, _91, rivet_shows[10])
			frame____________.Position = UDim2.new(0.5, -240, 1, -96)
			frame____________.Size = UDim2.new(0, 480, 0, 84)
			frame____________.BackgroundTransparency = 1

			do
				local textlabel_ = Instance.new("TextLabel")

				local function _92()
					textlabel_.Text = weapon_text()
				end

				rivet_follow(textlabel_, _92, rivet_shows[19], rivet_shows[21], rivet_shows[29])
				textlabel_.Size = UDim2.new(0.5, -6, 0, 52)

				local function _93()
					if fire_ready then
						textlabel_.BackgroundColor3 = maybe_color(mine)
					else
						textlabel_.BackgroundColor3 = GREY
					end
				end

				rivet_follow(textlabel_, _93, rivet_shows[5], rivet_shows[10])
				textlabel_.TextColor3 = LIGHT
				textlabel_.TextScaled = true
				textlabel_.Font = Enum.Font.BuilderSansBold

				do
					do
						local _94 = Instance.new("UICorner")
						_94.CornerRadius = UDim.new(0, 10)
						_94.Parent = textlabel_
					end
				end

				textlabel_.Parent = frame____________
				local textlabel__ = Instance.new("TextLabel")

				local function _95()
					if ability_ready then
						textlabel__.Text = `Q: {rivet_show_Ability(Fighter.record.ability)}`
					else
						textlabel__.Text = `Q: {rivet_show_Ability(Fighter.record.ability)}, charging`
					end
				end

				rivet_follow(textlabel__, _95, rivet_shows[6], rivet_shows[17])
				textlabel__.Position = UDim2.new(0.5, 6, 0, 0)
				textlabel__.Size = UDim2.new(0.5, -6, 0, 52)

				local function _96()
					if ability_ready then
						textlabel__.BackgroundColor3 = ability_color(Fighter.record.ability)
					else
						textlabel__.BackgroundColor3 = GREY
					end
				end

				rivet_follow(textlabel__, _96, rivet_shows[6], rivet_shows[17])
				textlabel__.TextColor3 = PANEL
				textlabel__.TextScaled = true
				textlabel__.Font = Enum.Font.BuilderSansBold

				do
					do
						local _97 = Instance.new("UICorner")
						_97.CornerRadius = UDim.new(0, 10)
						_97.Parent = textlabel__
					end
				end

				textlabel__.Parent = frame____________

				do
					local _98 = Instance.new("TextLabel")

					local function _99()
						_98.Text = owned_text()
					end

					rivet_follow(_98, _99, rivet_shows[19], rivet_shows[29])
					_98.Position = UDim2.new(0, 0, 0, 58)
					_98.Size = UDim2.new(1, 0, 0, 22)
					_98.BackgroundTransparency = 1
					_98.TextColor3 = LIGHT
					_98.TextStrokeTransparency = 0.5
					_98.TextScaled = true
					_98.Parent = frame____________
				end
			end

			frame____________.Parent = screengui_

			do
				local _100 = Instance.new("TextLabel")

				local function _101()
					_100.Text = note
				end

				rivet_follow(_100, _101, rivet_shows[1])

				local function _102()
					_100.Visible = note ~= ""
				end

				rivet_follow(_100, _102, rivet_shows[1])
				_100.Position = UDim2.new(0.5, -260, 1, -148)
				_100.Size = UDim2.new(0, 520, 0, 36)
				_100.BackgroundColor3 = PANEL
				_100.BackgroundTransparency = 0.2
				_100.TextColor3 = LIGHT
				_100.TextScaled = true
				_100.Parent = screengui_
			end

			local frame_____________ = Instance.new("Frame")

			local function _103()
				frame_____________.Visible = mine == nil and round.stage ~= 3
			end

			rivet_follow(frame_____________, _103, rivet_shows[7], rivet_shows[10], rivet_shows[27])
			frame_____________.Position = UDim2.new(0.5, -230, 0.5, -90)
			frame_____________.Size = UDim2.new(0, 460, 0, 200)
			frame_____________.BackgroundColor3 = PANEL
			frame_____________.BackgroundTransparency = 0.1

			do
				do
					local _104 = Instance.new("UICorner")
					_104.CornerRadius = UDim.new(0, 12)
					_104.Parent = frame_____________
				end

				do
					local _105 = Instance.new("TextLabel")
					_105.Text = "Pick a side"
					_105.Position = UDim2.new(0, 12, 0, 8)
					_105.Size = UDim2.new(1, -24, 0, 30)
					_105.BackgroundTransparency = 1
					_105.TextColor3 = LIGHT
					_105.TextScaled = true
					_105.Font = Enum.Font.BuilderSansBold
					_105.Parent = frame_____________
				end

				local red = Instance.new("TextButton")

				local function _106()
					red.Text = `Red  {round.red_players}`
				end

				rivet_follow(red, _106, rivet_shows[7], rivet_shows[26])
				red.Position = UDim2.new(0, 12, 0, 46)
				red.Size = UDim2.new(0.33, -16, 0, 48)

				local function _107()
					red.BackgroundColor3 = pick_color(0)
				end

				rivet_follow(red, _107, rivet_shows[11])
				red.TextColor3 = LIGHT
				red.TextScaled = true
				red.Font = Enum.Font.BuilderSansBold

				do
					do
						local _108 = Instance.new("UICorner")
						_108.CornerRadius = UDim.new(0, 8)
						_108.Parent = red
					end

					do
						local _109 = Instance.new("UIStroke")
						_109.Color = RED
						_109.Thickness = 2
						_109.Parent = red
					end
				end

				red.Parent = frame_____________

				red.Activated:Connect(rivet_thread("`on` at screen.rivet:367", function()
					local _110 = buffer.create(1)
					buffer.writeu8(_110, 0, 0)
					remote_pick:FireServer(_110)
				end, true))

				local any = Instance.new("TextButton")
				any.Text = "Any"
				any.Position = UDim2.new(0.33, 4, 0, 46)
				any.Size = UDim2.new(0.34, -8, 0, 48)

				local function _111()
					any.BackgroundColor3 = pick_color(nil)
				end

				rivet_follow(any, _111, rivet_shows[11])
				any.TextColor3 = LIGHT
				any.TextScaled = true
				any.Font = Enum.Font.BuilderSansBold

				do
					do
						local _112 = Instance.new("UICorner")
						_112.CornerRadius = UDim.new(0, 8)
						_112.Parent = any
					end

					do
						local _113 = Instance.new("UIStroke")
						_113.Color = GREY
						_113.Thickness = 2
						_113.Parent = any
					end
				end

				any.Parent = frame_____________

				any.Activated:Connect(rivet_thread("`on` at screen.rivet:384", function()
					remote_pick_any:FireServer()
				end, true))

				local blue = Instance.new("TextButton")

				local function _114()
					blue.Text = `Blue  {round.blue_players}`
				end

				rivet_follow(blue, _114, rivet_shows[7], rivet_shows[23])
				blue.Position = UDim2.new(0.67, 4, 0, 46)
				blue.Size = UDim2.new(0.33, -16, 0, 48)

				local function _115()
					blue.BackgroundColor3 = pick_color(1)
				end

				rivet_follow(blue, _115, rivet_shows[11])
				blue.TextColor3 = LIGHT
				blue.TextScaled = true
				blue.Font = Enum.Font.BuilderSansBold

				do
					do
						local _116 = Instance.new("UICorner")
						_116.CornerRadius = UDim.new(0, 8)
						_116.Parent = blue
					end

					do
						local _117 = Instance.new("UIStroke")
						_117.Color = BLUE
						_117.Thickness = 2
						_117.Parent = blue
					end
				end

				blue.Parent = frame_____________

				blue.Activated:Connect(rivet_thread("`on` at screen.rivet:401", function()
					local _118 = buffer.create(1)
					buffer.writeu8(_118, 0, 1)
					remote_pick:FireServer(_118)
				end, true))

				local ready_button = Instance.new("TextButton")

				local function _119()
					if is_ready then
						ready_button.Text = "Ready!"
					else
						ready_button.Text = "Ready?"
					end
				end

				rivet_follow(ready_button, _119, rivet_shows[12])
				ready_button.Position = UDim2.new(0, 12, 0, 104)
				ready_button.Size = UDim2.new(1, -24, 0, 44)

				local function _120()
					if is_ready then
						ready_button.BackgroundColor3 = GREEN
					else
						ready_button.BackgroundColor3 = GREY
					end
				end

				rivet_follow(ready_button, _120, rivet_shows[12])
				ready_button.TextColor3 = LIGHT
				ready_button.TextScaled = true
				ready_button.Font = Enum.Font.BuilderSansBold

				do
					do
						local _121 = Instance.new("UICorner")
						_121.CornerRadius = UDim.new(0, 8)
						_121.Parent = ready_button
					end
				end

				ready_button.Parent = frame_____________

				ready_button.Activated:Connect(rivet_thread("`on` at screen.rivet:417", function()
					remote_set_ready:FireServer(not is_ready)
				end, true))

				do
					local _122 = Instance.new("TextLabel")
					local _123

					local function _124()
						local _125
						_125 = lobby_text()

						if _125 ~= _123 then
							_123 = _125
							_122.Text = _125
						end
					end

					rivet_follow(_122, _124, rivet_shows[7], rivet_shows[24], rivet_shows[25], rivet_shows[27], rivet_shows[28], rivet_shows[36])
					_122.Position = UDim2.new(0, 12, 0, 156)
					_122.Size = UDim2.new(1, -24, 0, 30)
					_122.BackgroundTransparency = 1
					_122.TextColor3 = GOLD
					_122.TextScaled = true
					_122.Parent = frame_____________
				end
			end

			frame_____________.Parent = screengui_
			local frame______________ = Instance.new("Frame")

			local function _126()
				frame______________.Visible = round.stage == 3
			end

			rivet_follow(frame______________, _126, rivet_shows[7], rivet_shows[27])
			frame______________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame______________.Size = UDim2.new(0, 600, 0, 340)
			frame______________.BackgroundColor3 = PANEL
			frame______________.BackgroundTransparency = 0.05

			do
				do
					local _127 = Instance.new("UICorner")
					_127.CornerRadius = UDim.new(0, 12)
					_127.Parent = frame______________
				end

				do
					local _128 = Instance.new("TextLabel")

					local function _129()
						local side: number? = results.winner

						if side ~= nil then
							_128.Text = `{rivet_show_Side(side)} wins`
						else
							_128.Text = "A draw"
						end
					end

					rivet_follow(_128, _129, rivet_shows[9])
					_128.Position = UDim2.new(0, 12, 0, 8)
					_128.Size = UDim2.new(1, -24, 0, 36)
					_128.BackgroundTransparency = 1

					local function _130()
						_128.TextColor3 = maybe_color(results.winner)
					end

					rivet_follow(_128, _130, rivet_shows[9])
					_128.TextScaled = true
					_128.Font = Enum.Font.BuilderSansBold
					_128.Parent = frame______________
				end

				do
					local _131 = Instance.new("TextLabel")

					local function _132()
						_131.Text = `Best player: {results.best}`
					end

					rivet_follow(_131, _132, rivet_shows[9])
					_131.Position = UDim2.new(0, 12, 0, 46)
					_131.Size = UDim2.new(1, -24, 0, 24)
					_131.BackgroundTransparency = 1
					_131.TextColor3 = GOLD
					_131.TextScaled = true
					_131.Parent = frame______________
				end

				local frame_______________ = Instance.new("Frame")
				frame_______________.Position = UDim2.new(0, 0, 0, 40)
				frame_______________.Size = UDim2.new(1, 0, 1, -40)
				frame_______________.BackgroundTransparency = 1

				do
					result_list(0, 0).Parent = frame_______________
					result_list(1, 0.5).Parent = frame_______________
				end

				frame_______________.Parent = frame______________
			end

			frame______________.Parent = screengui_
			local frame________________ = Instance.new("Frame")

			local function _133()
				frame________________.Visible = board_open and round.stage ~= 3
			end

			rivet_follow(frame________________, _133, rivet_shows[7], rivet_shows[16], rivet_shows[27])
			frame________________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame________________.Size = UDim2.new(0, 600, 0, 340)
			frame________________.BackgroundColor3 = PANEL
			frame________________.BackgroundTransparency = 0.1

			do
				do
					local _134 = Instance.new("UICorner")
					_134.CornerRadius = UDim.new(0, 12)
					_134.Parent = frame________________
				end

				do
					local _135 = Instance.new("TextLabel")
					_135.Text = "Takedowns / falls, damage to players, damage to beacons and relays"
					_135.Position = UDim2.new(0, 12, 0, 8)
					_135.Size = UDim2.new(1, -24, 0, 24)
					_135.BackgroundTransparency = 1
					_135.TextColor3 = LIGHT
					_135.TextScaled = true
					_135.Parent = frame________________
				end

				board_list(0, 0).Parent = frame________________
				board_list(1, 0.5).Parent = frame________________
			end

			frame________________.Parent = screengui_
		end

		screengui_.Parent = gui

		rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:495", function(beacon_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 200, 0, 44)
			billboardgui.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui.AlwaysOnTop = true

			do
				do
					local _136 = Instance.new("TextLabel")

					local function _137()
						local beacon_hp_: number = rivet_Beacon_hp(beacon_)

						if beacon_hp_ > 0 then
							_136.Text = `{beacon_hp_} / {1000}`
						else
							_136.Text = "broken"
						end
					end

					rivet_follow(_136, _137, rivet_shows[31])
					_136.Size = UDim2.new(1, 0, 1, 0)
					_136.BackgroundTransparency = 1
					_136.TextColor3 = GOLD
					_136.TextStrokeTransparency = 0
					_136.TextScaled = true
					_136.Font = Enum.Font.BuilderSansBold
					_136.Parent = billboardgui
				end
			end

			billboardgui.Parent = beacon_
		end, true))

		rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:514", function(relay_)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 120, 0, 28)
			billboardgui_.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui_.MaxDistance = 150

			do
				do
					local _138 = Instance.new("TextLabel")

					local function _139()
						local relay_hp: number = rivet_Relay_hp(relay_)

						if relay_hp > 0 then
							_138.Text = `relay {relay_hp}`
						else
							_138.Text = "relay down"
						end
					end

					rivet_follow(_138, _139, rivet_shows[33])
					_138.Size = UDim2.new(1, 0, 1, 0)
					_138.BackgroundTransparency = 1

					local function _140()
						if rivet_Relay_hp(relay_) > 0 then
							_138.TextColor3 = side_color(rivet_Relay_side(relay_))
						else
							_138.TextColor3 = GREY
						end
					end

					rivet_follow(_138, _140, rivet_shows[32], rivet_shows[33])
					_138.TextStrokeTransparency = 0.2
					_138.TextScaled = true
					_138.Font = Enum.Font.BuilderSansBold
					_138.Parent = billboardgui_
				end
			end

			billboardgui_.Parent = relay_
		end, true))

		me.CharacterAdded:Connect(rivet_thread("`on` at screen.rivet:534", function(body)
			local character = rivet_wait_kids(body, nil, rivet_kids_Character, "screen.rivet:535")

			if character == nil then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			health = humanoid.Health
			rivet_show(rivet_shows[14])
			max_health = humanoid.MaxHealth
			rivet_show(rivet_shows[15])

			humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:540", function(now: number)
				health = now
				rivet_show(rivet_shows[14])
			end, true))
		end))

		local mouse = me:GetMouse()

		if mouse == nil then
			return
		end

		input_Controls_actions.fire.Pressed:Connect(rivet_thread("`on` at screen.rivet:547", function()
			if mine ~= nil and not shop_open then
				remote_fire:FireServer(mouse.Hit.Position)
			end
		end, true))

		input_Controls_actions.ability.Pressed:Connect(rivet_thread("`on` at screen.rivet:553", function()
			remote_use_ability:FireServer()
		end, true))

		input_Controls_actions.shop.Pressed:Connect(rivet_thread("`on` at screen.rivet:557", function()
			shop_open = not shop_open
			rivet_show(rivet_shows[13])
		end, true))

		input_Controls_actions.board.Pressed:Connect(rivet_thread("`on` at screen.rivet:561", function()
			board_open = not board_open
			rivet_show(rivet_shows[16])
		end, true))

		input_Controls_actions.blaster.Pressed:Connect(rivet_thread("`on` at screen.rivet:565", function()
			local _141 = buffer.create(1)
			buffer.writeu8(_141, 0, 0)
			remote_hold:FireServer(_141)
		end, true))

		input_Controls_actions.scatter.Pressed:Connect(rivet_thread("`on` at screen.rivet:569", function()
			local _142 = buffer.create(1)
			buffer.writeu8(_142, 0, 1)
			remote_hold:FireServer(_142)
		end, true))

		input_Controls_actions.lance.Pressed:Connect(rivet_thread("`on` at screen.rivet:573", function()
			local _143 = buffer.create(1)
			buffer.writeu8(_143, 0, 2)
			remote_hold:FireServer(_143)
		end, true))

		input_Controls_actions.mortar.Pressed:Connect(rivet_thread("`on` at screen.rivet:577", function()
			local _144 = buffer.create(1)
			buffer.writeu8(_144, 0, 3)
			remote_hold:FireServer(_144)
		end, true))
	end

	_66()
end

return {
	["rules"] = {
		fly = fly,
		fall = fall,
		upgrade_price = upgrade_price,
		Side = {
			Red = 0,
			Blue = 1,
		},
		Weapon = {
			Blaster = 0,
			Scatter = 1,
			Lance = 2,
			Mortar = 3,
			gun = Weapon_gun,
			says = Weapon_says,
			price = Weapon_price,
			all = Weapon_all,
		},
		Ability = {
			Dash = 0,
			Shield = 1,
			Mend = 2,
			Turret = 3,
			says = Ability_says,
			price = Ability_price,
			all = Ability_all,
		},
	},
	["look"] = {
		side_color = side_color,
		maybe_color = maybe_color,
		shot_size = shot_size,
		ability_color = ability_color,
	},
	["arena"] = {
		beacon_of = beacon_of,
		beacon_hp = beacon_hp,
		relays_up = relays_up,
	},
	["combat"] = {},
	["shots"] = {},
	["weapons"] = {},
	["round"] = {
		Stage = {
			Waiting = 0,
			Starting = 1,
			Fighting = 2,
			Over = 3,
		},
	},
}
