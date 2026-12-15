--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1429 755 1444 0 1446 41 1447 42 1448 41 1450 45 1451 46 1452 45 1454 56 1455 57 1456 58 1457 57 1458 59 1459 57 1460 56 1462 63 1463 64 1464 65 1465 64 1466 66 1467 64 1468 67 1469 64 1470 68 1471 64 1472 63 1474 72 1475 73 1476 74 1477 73 1478 75 1479 73 1480 76 1481 73 1482 77 1483 73 1484 72 1486 95 1487 96 1488 97 1489 96 1490 98 1491 96 1492 99 1493 96 1494 100 1495 96 1496 95 1498 104 1499 105 1500 106 1501 105 1502 107 1503 105 1504 108 1505 105 1506 109 1507 105 1508 104 1510 113 1511 114 1512 115 1513 114 1514 116 1515 114 1516 117 1517 114 1518 118 1519 114 1520 113 1522 160 1523 161 1524 160 1526 164 1527 165 1528 164 1530 241 1531 242 1532 243 1533 242 1534 244 1535 242 1536 245 1537 242 1538 246 1539 242 1540 241 1542 250 1543 251 1544 252 1545 251 1546 253 1547 251 1548 254 1549 251 1550 255 1551 251 1552 250 1554 260 1555 261 1558 260 1560 296 1561 297 1562 298 1563 297 1565 426 1566 427 1567 428 1568 429 1569 430 1570 431 1571 432 1572 433 1573 435 1575 437 1576 438 1577 439 1578 438 1579 440 1580 438 1581 437 1583 444 1584 445 1585 444 1587 449 1588 450 1589 451 1590 450 1591 452 1592 450 1593 453 1594 450 1595 454 1596 450 1597 449 1599 458 1600 459 1601 460 1602 459 1603 461 1604 459 1605 462 1606 459 1607 463 1608 459 1609 458 1611 540 1612 541 1613 542 1614 543 1618 547 1619 543 1621 550 1622 551 1638 550 1640 554 1641 555 1643 557 1644 558 1645 559 1649 563 1650 559 1652 770 1653 771 1655 773 1656 774 1658 775 1659 776 1661 778 1662 779 1663 780 1669 773 1670 915 1672 917 1673 918 1675 920 1678 921 1680 923 1681 924 1684 927 1688 930 1689 931 1711 917 1715 1306 1716 1307 1718 1309 1723 1310 1731 1311 1732 1312 1733 1313 1734 1314 1735 1315 1736 1316 1737 1317 1738 1318 1739 1319 1740 1320 1741 1321 1742 1322 1743 1325 1745 1326 1749 1309 1751 1330 1756 1331 1763 1332 1766 1333 1767 1334 1770 1337 1773 1338 1775 1340 1779 1344 1797 1330 1799 1348 1800 1349 1801 1350 1802 1351 1803 1352 1804 1353 1805 1354 1806 1355 1807 1356 1808 1357 1809 1358 1810 1359 1812 1362 1813 1363 1817 1367 1818 1368 1819 1369 1820 1370 1826 1371 1828 1372 1833 1411 1834 1412 1836 1414 1837 1415 1840 1417 1841 1418 1846 1414 1848 1422 1849 1423 1852 1425 1853 1426 1858 1422 1860 1431 1861 1432 1862 1433 1863 1434 1864 1435 1865 1436 1866 1437 1867 1438 1868 1439 1869 1440 1870 1441 1871 1442 1873 1445 1874 1446 1878 1431 1879 1698 1880 1699 1881 1700 1882 1701 1883 1702 1884 1703 1886 1705 1887 1706 1891 1705 1895 1709 1896 1710 1900 1709 1904 1713 1905 1714 1906 1715 1907 1716 1911 1713 1913 1719 1914 1720 1918 1719 1922 1723 1923 1724 1927 1723 1931 1736 1932 1737 1933 1738 1937 1736 1941 1994 1943 1996 1944 1997 1945 1996 1947 2001 1948 2002 1954 2003 1955 2002 1957 2006 1958 2007 1964 2008 1965 2007 1967 2011 1968 2012 1969 2013 1970 2014 1972 2015 1978 2016 1979 2017 1985 2019 1988 2020 2003 2021 2004 2022 2005 2023 2006 2024 2007 2025 2008 2026 2009 2027 2010 2019 2013 2030 2015 2031 2016 2032 2017 2033 2018 2034 2019 2035 2020 2036 2021 2037 2022 2030 2025 2040 2027 2041 2033 2042 2038 2043 2039 2044 2040 2045 2041 2046 2042 2047 2044 2048 2045 2049 2052 2040 2054 2052 2055 2053 2060 2056 2062 2057 2067 2058 2068 2059 2070 2060 2075 2061 2076 2062 2077 2063 2079 2064 2080 2065 2087 2056 2089 2068 2090 2069 2096 2012 2097 2069 2099 2074 2100 2075 2101 2077 2102 2078 2103 2079 2105 2080 2111 2081 2112 2082 2118 2084 2120 2085 2121 2086 2122 2087 2123 2088 2124 2089 2125 2090 2126 2091 2127 2092 2128 2084 2131 2095 2133 2096 2134 2097 2135 2098 2136 2099 2137 2100 2138 2101 2139 2102 2140 2095 2143 2105 2145 2106 2150 2107 2151 2108 2153 2109 2158 2110 2159 2111 2160 2112 2162 2113 2163 2114 2170 2105 2172 2117 2173 2118 2179 2077 2180 2118 2182 2123 2184 2124 2185 2125 2191 2127 2196 2128 2198 2129 2203 2130 2204 2131 2205 2132 2206 2133 2207 2134 2208 2135 2210 2136 2211 2137 2218 2128 2220 2140 2221 2141 2225 2144 2227 2145 2232 2146 2233 2147 2234 2148 2235 2149 2237 2150 2238 2151 2244 2153 2246 2154 2247 2155 2248 2156 2249 2157 2250 2153 2253 2160 2260 2162 2263 2163 2268 2164 2269 2165 2270 2166 2271 2167 2272 2168 2273 2169 2274 2162 2277 2172 2279 2173 2284 2176 2286 2177 2291 2180 2292 2181 2293 2182 2294 2183 2295 2184 2296 2185 2297 2186 2298 2187 2300 2188 2301 2189 2308 2180 2310 2192 2311 2193 2315 2144 2318 2127 2324 2207 2325 2208 2326 2209 2328 2211 2329 2212 2332 2213 2333 2212 2334 2214 2335 2212 2336 2215 2337 2212 2338 2216 2345 2212 2346 2211 2348 2220 2349 2221 2352 2222 2353 2221 2354 2224 2355 2221 2356 2220 2358 2228 2359 2229 2360 2228 2362 2232 2363 2233 2364 2234 2365 2233 2367 2238 2368 2239 2374 2240 2379 2241 2385 2243 2387 2244 2392 2245 2394 2246 2395 2247 2402 2243 2405 2240 2407 2251 2410 2252 2415 2253 2416 2254 2417 2255 2418 2256 2419 2257 2420 2251 2424 2239 2425 2251 2427 2262 2428 2263 2429 2264 2430 2265 2431 2264 2433 2268 2434 2269 2435 2270 2437 2272 2438 2273 2439 2274 2442 2277 2445 2280 2446 2277 2448 2283 2449 2284 2450 2283 2452 2287 2453 2288 2456 2289 2457 2288 2458 2290 2459 2288 2460 2291 2461 2288 2462 2287 2464 2295 2465 2296 2466 2297 2467 2298 2468 2299 2469 2300 2470 2301 2471 2302 2472 2303 2473 2304 2474 2296 2475 2295 2477 2308 2478 2309 2480 2311 2481 2312 2482 2313 2486 2317 2487 2313 2489 2320 2490 2321 2491 2322 2492 2323 2493 2324 2494 2325 2495 2326 2496 2327 2497 2328 2498 2321 2499 2320 2501 2333 2502 2334 2508 2335 2515 2336 2517 2338 2520 2339 2528 2334 2529 2339 2531 2344 2532 2345 2538 2346 2545 2347 2547 2349 2550 2350 2558 2345 2559 2350 2561 2355 2562 2356 2566 2359 2568 2360 2569 2361 2575 2363 2580 2365 2581 2366 2582 2367 2583 2368 2584 2369 2586 2370 2587 2371 2593 2373 2596 2374 2601 2375 2602 2376 2603 2377 2605 2378 2610 2379 2611 2380 2612 2373 2615 2383 2616 2384 2619 2365 2620 2388 2622 2389 2627 2390 2628 2391 2630 2392 2635 2393 2636 2394 2637 2395 2639 2396 2640 2397 2647 2388 2649 2401 2652 2402 2657 2403 2658 2404 2659 2405 2660 2406 2661 2407 2662 2408 2663 2409 2664 2410 2665 2401 2668 2414 2669 2415 2670 2416 2671 2417 2673 2418 2674 2419 2681 2421 2684 2422 2686 2423 2687 2424 2688 2425 2689 2426 2690 2427 2691 2428 2692 2422 2701 2414 2702 2434 2704 2435 2709 2436 2710 2437 2711 2438 2713 2439 2714 2440 2720 2442 2722 2443 2728 2444 2734 2445 2735 2446 2742 2442 2744 2449 2747 2450 2754 2451 2755 2452 2756 2453 2757 2454 2758 2455 2759 2449 2763 2434 2764 2460 2766 2461 2771 2462 2772 2463 2773 2464 2775 2465 2776 2466 2778 2467 2783 2468 2785 2469 2790 2470 2791 2471 2792 2472 2794 2473 2795 2474 2802 2466 2803 2477 2805 2478 2810 2479 2811 2480 2813 2481 2818 2482 2819 2483 2820 2484 2822 2485 2823 2486 2830 2477 2832 2489 2835 2490 2840 2491 2841 2492 2842 2493 2843 2494 2844 2495 2845 2496 2846 2489 2850 2460 2852 2500 2855 2501 2861 2502 2866 2503 2867 2504 2868 2505 2869 2506 2870 2507 2871 2508 2872 2500 2875 2512 2877 2513 2882 2514 2883 2515 2884 2516 2885 2517 2887 2518 2888 2519 2894 2521 2896 2522 2897 2523 2898 2524 2899 2525 2900 2526 2901 2527 2902 2528 2903 2521 2906 2531 2908 2532 2913 2533 2914 2534 2916 2535 2921 2536 2922 2537 2923 2538 2925 2539 2926 2540 2932 2541 2940 2531 2942 2544 2943 2545 2948 2548 2949 2549 2950 2550 2951 2551 2953 2552 2958 2553 2959 2554 2960 2555 2962 2556 2963 2557 2969 2558 2977 2548 2979 2561 2980 2562 2983 2565 2985 2566 2990 2567 2991 2568 2993 2569 2998 2570 2999 2571 3000 2572 3002 2573 3003 2574 3009 2575 3017 2565 3019 2578 3020 2579 3025 2582 3027 2583 3032 2584 3033 2585 3035 2586 3040 2587 3041 2588 3042 2589 3044 2590 3045 2591 3052 2582 3054 2594 3055 2595 3058 2598 3061 2599 3066 2600 3067 2601 3068 2602 3069 2603 3070 2604 3071 2598 3075 2512 3076 2609 3078 2610 3083 2611 3084 2612 3085 2613 3086 2614 3088 2615 3089 2616 3095 2618 3098 2619 3109 2620 3110 2621 3111 2622 3113 2623 3118 2624 3119 2625 3120 2618 3123 2628 3126 2629 3131 2630 3132 2631 3133 2632 3134 2633 3135 2634 3136 2628 3139 2637 3140 2638 3141 2639 3142 2640 3144 2641 3145 2642 3146 2643 3149 2637 3152 2609 3153 2648 3155 2649 3160 2650 3161 2651 3162 2652 3163 2653 3165 2654 3166 2655 3172 2657 3174 2658 3175 2659 3176 2660 3177 2661 3178 2662 3179 2663 3180 2657 3183 2666 3184 2667 3187 2648 3190 2363 3192 2672 3193 2673 3194 2674 3195 2675 3196 2676 3198 2678 3199 2679 3202 2680 3208 2681 3209 2682 3210 2683 3211 2684 3212 2685 3213 2686 3214 2679 3218 2673 3221 2691 3222 2692 3223 2693 3224 2694 3225 2695 3227 2697 3228 2698 3231 2699 3237 2700 3238 2701 3240 2702 3245 2703 3246 2704 3247 2705 3248 2698 3252 2692 3255 2711 3256 2712 3262 2713 3263 2714 3265 2715 3268 2717 3269 2718 3274 2722 3280 2724 3281 2725 3282 2726 3286 2730 3287 2731 3288 2732 3291 2735 3293 2737 3294 2738 3296 2740 3299 2742 3302 2744 3306 2746 3310 2748 3314 2750 3324 0", {"rules.rivet", 0, "look.rivet", 423, "arena.rivet", 465, "fighter.rivet", 751, "combat.rivet", 873, "shots.rivet", 1045, "weapons.rivet", 1375, "round.rivet", 1650, "shop.rivet", 1989, "screen.rivet", 2197, "main.rivet", 2753}, debug.info(1, "l") - 16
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

local rivet_row: (any, () -> ()) -> () = nil :: any

local function rivet_rows(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local rows = {}

	local function clear(r)
		for _, stop in r.inner do
			stop()
		end

		for _, child in r.made do
			child:Destroy()
		end
	end

	local function run()
		local old, new, taken, known = rows, {}, {}, {}

		for _, child in owner:GetChildren() do
			known[child] = true
		end

		local function row(item: any, make: () -> ())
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

			r = { item = rivet_copy(item, 0), made = {}, inner = {} }
			local outer = rivet_scope
			rivet_scope = r.inner
			local ok, err = pcall(make)
			rivet_scope = outer

			if not ok then
				error(err, 0)
			end

			for _, child in owner:GetChildren() do
				if not known[child] then
					known[child] = true
					table.insert(r.made, child)
				end
			end

			table.insert(new, r)
		end

		local outer = rivet_row
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row = outer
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

	local function stop()
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, owner)
end

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- feed
	rivet_set(), -- fire_ready
	rivet_set(), -- ability_ready
	rivet_set(), -- view
	rivet_set(), -- mine
	rivet_set(), -- board
	rivet_set(), -- results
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
	rivet_set(), -- the entries of every [Weapon: int]
	rivet_set(), -- Beacon.side
	rivet_set(), -- Beacon.hp
	rivet_set(), -- Relay.side
	rivet_set(), -- Relay.hp
	rivet_set(), -- every Beacon
	rivet_set(), -- every Relay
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

rivet_watch_tag("Beacon", "BasePart", "side", rivet_shows[22])
rivet_watch_tag("Beacon", "BasePart", "hp", rivet_shows[23])
rivet_watch_tag("Relay", "BasePart", "side", rivet_shows[24])
rivet_watch_tag("Relay", "BasePart", "hp", rivet_shows[25])
rivet_watch_tag("Beacon", "BasePart", nil, rivet_shows[26])
rivet_watch_tag("Relay", "BasePart", nil, rivet_shows[27])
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
local remote_show_round = rivet_remotes:WaitForChild("show_round")
local remote_show_side = rivet_remotes:WaitForChild("show_side")
local remote_show_lobby = rivet_remotes:WaitForChild("show_lobby")
local remote_show_board = rivet_remotes:WaitForChild("show_board")
local remote_show_results = rivet_remotes:WaitForChild("show_results")
local remote_show_pick = rivet_remotes:WaitForChild("show_pick")
local remote_pick = rivet_remotes:WaitForChild("pick")
local remote_pick_any = rivet_remotes:WaitForChild("pick_any")
local remote_set_ready = rivet_remotes:WaitForChild("set_ready")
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

	function rivet_unpack.show_round(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1 = buffer.readu8(b, at)
			at += 1
			local v2
			v2, at = readint(b, at, len)
			local v3
			v3, at = readint(b, at, len)
			local v4
			v4, at = readint(b, at, len)
			local v5
			v5, at = readint(b, at, len)
			local v6
			v6, at = readint(b, at, len)
			local v7
			v7, at = readint(b, at, len)
			local v8
			v8, at = readint(b, at, len)
			a1 = {stage = v1, seconds = v2, red_kills = v3, blue_kills = v4, red_players = v5, blue_players = v6, ready = v7, waiting = v8}
		end

		return a1
	end

	function rivet_unpack.show_side(b, x)
		local at = 0
		local a1 = buffer.readu8(b, at)
		return a1
	end

	@native function rivet_unpack.show_board(b, x)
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

	@native function rivet_unpack.show_results(b, x)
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

		rivet_show(table.unpack(shows))
	end)

	return mine
end

local Fighter = rivet_mine("Fighter", function()
	return {coins = 0, wins = 0, losses = 0, kills = 0, deaths = 0, guns = {[0] = 1}, powers = {[0] = true}, weapon = 0, ability = 0, packs = 0}
end, {
	{"coins", "int", nil},
	{"wins", "int", nil},
	{"losses", "int", nil},
	{"kills", "int", nil},
	{"deaths", "int", nil},
	{"guns", {key = {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, map = "int"}, nil},
	{"powers", {key = {cases = {"Dash", "Shield", "Mend", "Turret"}}, map = "bool"}, nil},
	{"weapon", {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, nil},
	{"ability", {cases = {"Dash", "Shield", "Mend", "Turret"}}, nil},
	{"packs", "int", nil},
}, rivet_shows[15], rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[21])

local flash

local function weapons()
	return {0, 1, 2, 3}
end

local function abilities()
	return {0, 1, 2, 3}
end

@native local function side_name(side: number)
	if side == 0 then
		return "Red"
	else
		return "Blue"
	end
end

@native local function weapon_name(weapon: number)
	if weapon == 0 then
		return "Blaster"
	elseif weapon == 1 then
		return "Scatter"
	elseif weapon == 2 then
		return "Lance"
	else
		return "Mortar"
	end
end

local function ability_name(ability: number)
	if ability == 0 then
		return "Dash"
	elseif ability == 1 then
		return "Shield"
	elseif ability == 2 then
		return "Mend"
	else
		return "Turret"
	end
end

@native local function gun(weapon: number)
	if weapon == 0 then
		return {damage = 14, speed = 110, reach = 180, wait = 0.35, pellets = 1, spread = 0, splash = 0, drops = false, pierces = false, walls = 1}
	elseif weapon == 1 then
		return {damage = 8, speed = 140, reach = 70, wait = 0.9, pellets = 6, spread = 4, splash = 0, drops = false, pierces = false, walls = 1}
	elseif weapon == 2 then
		return {damage = 40, speed = 420, reach = 320, wait = 1.4, pierces = true, pellets = 1, spread = 0, splash = 0, drops = false, walls = 1}
	else
		return {damage = 50, speed = 75, reach = 260, wait = 2.2, splash = 12, drops = true, walls = 1.5, pellets = 1, spread = 0, pierces = false}
	end
end

local function weapon_says(weapon: number)
	if weapon == 0 then
		return "Steady orbs. Good at any range."
	elseif weapon == 1 then
		return "Six pellets at once. Deadly up close."
	elseif weapon == 2 then
		return "A fast bolt through everyone in its way."
	else
		return "A shell that lands where you aim. Breaks beacons."
	end
end

local function ability_says(ability: number)
	if ability == 0 then
		return "A quick jump the way you face."
	elseif ability == 1 then
		return "A bubble that stops enemy shots for 4 s."
	elseif ability == 2 then
		return "Heals you and your side near you."
	else
		return "A turret that fires at enemies for 12 s."
	end
end

@native local function fly(at: vector, speed: vector, dt: number)
	return at + speed * dt
end

@native local function fall(speed: vector, dt: number, drops: boolean)
	return if drops then speed - Vector3.new(0, 60 * dt, 0) else speed
end

local function weapon_price(weapon: number)
	if weapon == 0 then
		return 0
	elseif weapon == 1 then
		return 60
	elseif weapon == 2 then
		return 120
	else
		return 200
	end
end

local function ability_price(ability: number)
	if ability == 0 then
		return 0
	elseif ability == 1 then
		return 80
	elseif ability == 2 then
		return 80
	else
		return 150
	end
end

local function upgrade_price(level: number)
	local _1 = math.round(30 * 2 ^ (level - 2))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end

local function clock(seconds: number)
	local s: number = seconds % 60
	return `{seconds // 60}:{if s < 10 then "0" else ""}{s}`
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
	local it = beacon_of(side)

	if it ~= nil then
		_3 = rivet_Beacon_hp(it)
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

	task.delay(4, rivet_thread("`after` at fighter.rivet:27", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local feed: {any} = {}

@native local function fell(line: {any})
	table.insert(feed, {fell = line, ends = os.clock() + 8})
	rivet_show(rivet_shows[2])
	local feed_len: number = #feed

	if feed_len > 5 then
		local last: {any} = {}

		for i = feed_len - 4, feed_len do
			table.insert(last, feed[i] or rivet_past_end(feed, i))
		end

		feed = last
		rivet_show(rivet_shows[2])
	end

	task.delay(8.1, rivet_thread("`after` at combat.rivet:57", @native function()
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

		rivet_show(rivet_shows[2])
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
		drawn[f_id] = {part = part, speed = f_speed, drops = gun(f_weapon).drops}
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

	task.delay(0.2, rivet_thread("`after` at shots.rivet:317", function()
		part:Destroy()
	end, true))
end

do
	RunService.RenderStepped:Connect(rivet_thread("`on` at shots.rivet:323", @native function(dt: number)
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
	rivet_show(rivet_shows[3])

	task.delay(seconds, rivet_thread("`after` at weapons.rivet:42", function()
		fire_ready = true
		rivet_show(rivet_shows[3])
	end, true))
end

remote_fired.OnClientEvent:Connect(rivet_thread("remote `fired`", fired, true))

local function ability_used(seconds: number)
	ability_ready = false
	rivet_show(rivet_shows[4])

	task.delay(seconds, rivet_thread("`after` at weapons.rivet:50", function()
		ability_ready = true
		rivet_show(rivet_shows[4])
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

	task.delay(0.4, rivet_thread("`after` at weapons.rivet:70", function()
		part:Destroy()
	end, true))
end

remote_ring.OnClientEvent:Connect(rivet_thread("remote `ring`", ring, true))
local view: {any} = {stage = 0, seconds = 0, red_kills = 0, blue_kills = 0, red_players = 0, blue_players = 0, ready = 0, waiting = 0}
local mine: number? = nil
local board: {any} = {}
local results: {any} = {winner = nil, best = "", rows = {}}
local picked: number? = nil
local is_ready: boolean = false

local function show_round(round: {any})
	view = round
	rivet_show(rivet_shows[5])
end

remote_show_round.OnClientEvent:Connect(rivet_thread("remote `show_round`", function(...)
	show_round(rivet_unpack.show_round(...))
end, true))

@native local function show_side(side: number)
	mine = side
	rivet_show(rivet_shows[6])
end

remote_show_side.OnClientEvent:Connect(rivet_thread("remote `show_side`", function(...)
	show_side(rivet_unpack.show_side(...))
end, true))

local function show_lobby()
	mine = nil
	picked = nil
	is_ready = false
	rivet_show(rivet_shows[6], rivet_shows[9], rivet_shows[10])
end

remote_show_lobby.OnClientEvent:Connect(rivet_thread("remote `show_lobby`", show_lobby, true))

local function show_board(rows_: {any})
	board = rows_
	rivet_show(rivet_shows[7])
end

remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", function(...)
	show_board(rivet_unpack.show_board(...))
end, true))

local function show_results(end_: {any})
	results = end_
	rivet_show(rivet_shows[8])
end

remote_show_results.OnClientEvent:Connect(rivet_thread("remote `show_results`", function(...)
	show_results(rivet_unpack.show_results(...))
end, true))

local function show_pick(side: number?, ok: boolean)
	picked = side
	is_ready = ok
	rivet_show(rivet_shows[9], rivet_shows[10])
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
		return `{weapon_price(weapon)}`
	end

	return if level >= 5 then "Best" else `Level {level + 1}: {upgrade_price(level + 1)}`
end

local function weapon_cost(weapon: number)
	local level: number = Fighter.record.guns[weapon]

	if level == nil then
		return weapon_price(weapon)
	end

	return if level >= 5 then 1000000 else upgrade_price(level + 1)
end

local function weapon_row(weapon: number, order: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 58)
	frame.LayoutOrder = order

	local function _9()
		return if Fighter.record.weapon == weapon then DARK else PANEL
	end

	rivet_follow(frame, "BackgroundColor3", _9, rivet_shows[19])

	do
		do
			local _10 = Instance.new("UICorner")
			_10.CornerRadius = UDim.new(0, 8)
			_10.Parent = frame
		end

		do
			local _11 = Instance.new("TextLabel")

			local function _12()
				local _13 = weapon_name(weapon)
				local _14
				local level: number? = Fighter.record.guns[weapon]

				if level ~= nil then
					_14 = `  level {level}`
				else
					_14 = ""
				end

				return `{order}  {_13}{_14}`
			end

			rivet_follow(_11, "Text", _12, rivet_shows[17], rivet_shows[21])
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
			_15.Text = weapon_says(weapon)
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
			return if Fighter.record.weapon == weapon then "In hand" else "Hold"
		end

		rivet_follow(take, "Text", _16, rivet_shows[19])

		local function _17()
			return Fighter.record.guns[weapon] ~= nil
		end

		rivet_follow(take, "Visible", _17, rivet_shows[17], rivet_shows[21])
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
			return weapon_button(weapon)
		end

		rivet_follow(buy, "Text", _20, rivet_shows[17], rivet_shows[21])
		buy.Position = UDim2.new(1, -148, 0.5, -20)
		buy.Size = UDim2.new(0, 140, 0, 40)

		local function _21()
			return pay_color(weapon_cost(weapon))
		end

		rivet_follow(buy, "BackgroundColor3", _21, rivet_shows[16], rivet_shows[17], rivet_shows[21])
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
		return if Fighter.record.ability == ability then DARK else PANEL
	end

	rivet_follow(frame_, "BackgroundColor3", _24, rivet_shows[15])

	do
		do
			local _25 = Instance.new("UICorner")
			_25.CornerRadius = UDim.new(0, 8)
			_25.Parent = frame_
		end

		do
			local _26 = Instance.new("TextLabel")
			_26.Text = ability_name(ability)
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
			_27.Text = ability_says(ability)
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
			return if Fighter.record.ability == ability then "On Q" else if owned then "Use on Q" else `{ability_price(ability)}`
		end

		rivet_follow(take, "Text", _28, rivet_shows[15])
		take.Position = UDim2.new(1, -148, 0.5, -20)
		take.Size = UDim2.new(0, 140, 0, 40)

		local function _29()
			return if owned then GREY else pay_color(ability_price(ability))
		end

		rivet_follow(take, "BackgroundColor3", _29, rivet_shows[16])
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
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "shop.rivet:136")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Shop"
		screengui.ResetOnSpawn = false

		do
			local toggle = Instance.new("TextButton")

			local function _33()
				return if shop_open then "Close (B)" else "Shop (B)"
			end

			rivet_follow(toggle, "Text", _33, rivet_shows[11])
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
				rivet_show(rivet_shows[11])
			end, true))

			local frame__ = Instance.new("Frame")

			local function _35()
				return shop_open
			end

			rivet_follow(frame__, "Visible", _35, rivet_shows[11])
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
						return `Shop: {Fighter.record.coins} coins`
					end

					rivet_follow(_39, "Text", _40, rivet_shows[16])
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
						local _41 = weapons()
						weapon_row(_41[i] or rivet_past_end(_41, i), i).Parent = frame__
					end
				end

				do
					for i = 1, 4 do
						local _42 = abilities()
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
					game:GetService("MarketplaceService"):PromptProductPurchase(game:GetService("Players").LocalPlayer, 3485522871)
				end, true))
			end

			frame__.Parent = screengui
		end

		screengui.Parent = gui
	end

	_32()
end

local health: number = 100
local max_health: number = 100
local board_open: boolean = false

local function round_text()
	local _44 = view.stage

	if _44 == 0 then
		return "Waiting for players"
	elseif _44 == 1 then
		return `The match starts in {view.seconds}`
	elseif _44 == 2 then
		return clock(view.seconds)
	else
		local side: number? = results.winner

		if side ~= nil then
			return `{side_name(side)} wins!`
		else
			return "A draw"
		end
	end
end

local function side_text()
	local side: number? = mine

	if side ~= nil then
		return `You are {side_name(side)}: break the other beacon`
	else
		return "In the lobby"
	end
end

local function kills(side: number)
	return if side == 0 then view.red_kills else view.blue_kills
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
				local _45 = Instance.new("UICorner")
				_45.CornerRadius = UDim.new(0, 7)
				_45.Parent = frame____
			end

			local frame_____ = Instance.new("Frame")

			local function _46()
				return UDim2.new(beacon_hp(side) / 1000, 0, 1, 0)
			end

			rivet_follow(frame_____, "Size", _46, rivet_shows[22], rivet_shows[23], rivet_shows[26])
			frame_____.BackgroundColor3 = side_color(side)

			do
				do
					local _47 = Instance.new("UICorner")
					_47.CornerRadius = UDim.new(0, 7)
					_47.Parent = frame_____
				end
			end

			frame_____.Parent = frame____
		end

		frame____.Parent = frame___

		do
			local _48 = Instance.new("TextLabel")

			local function _49()
				return `{side_name(side)} {beacon_hp(side)}   {relay_marks(side)}   {kills(side)} kills`
			end

			rivet_follow(_48, "Text", _49, rivet_shows[5], rivet_shows[22], rivet_shows[23], rivet_shows[24], rivet_shows[25], rivet_shows[26], rivet_shows[27])
			_48.Position = UDim2.new(0, 0, 0, 17)
			_48.Size = UDim2.new(1, 0, 0, 16)
			_48.BackgroundTransparency = 1
			_48.TextColor3 = LIGHT
			_48.TextScaled = true
			_48.Parent = frame___
		end
	end

	return frame___
end

local function weapon_text()
	local weapon: number = Fighter.record.weapon
	local level: number = Fighter.record.guns[weapon] or 1
	return `{weapon_name(weapon)} {level}: click`
end

@native local function owned_text()
	local text: string = ""
	local key: number = 1

	for _, weapon: number in weapons() do
		if Fighter.record.guns[weapon] ~= nil then
			text = text .. `{key} {weapon_name(weapon)}   `
		end

		key += 1
	end

	return text
end

local function pick_color(side: number?)
	return if picked == side then maybe_color(side) else DARK
end

local function lobby_text()
	local _50 = view.stage

	if _50 == 1 then
		return `Starts in {view.seconds}   {view.ready} of {view.waiting} ready`
	elseif _50 == 0 then
		return "Waiting for players"
	else
		return "A match is on: you join the next one"
	end
end

local function row_label(row: {any}, order: number)
	local _51 = Instance.new("TextLabel")
	_51.Text = `{row.name}    {row.kills} / {row.deaths}    {row.hurt} hurt    {row.broke} broken`
	_51.Size = UDim2.new(1, 0, 0, 26)
	_51.LayoutOrder = order
	_51.BackgroundColor3 = side_color(row.side)
	_51.BackgroundTransparency = 0.6
	_51.TextColor3 = LIGHT
	_51.TextScaled = true
	_51.TextXAlignment = Enum.TextXAlignment.Left
	return _51
end

@native local function rows_of(list: {any}, side: number)
	local out: {any} = {}

	for _, row: {any} in list do
		if row.side == side then
			table.insert(out, row)
		end
	end

	return out
end

local function side_title(side: number)
	local _52 = Instance.new("TextLabel")
	_52.Text = side_name(side)
	_52.Size = UDim2.new(1, 0, 0, 28)
	_52.LayoutOrder = 0
	_52.BackgroundTransparency = 1
	_52.TextColor3 = side_color(side)
	_52.TextScaled = true
	_52.Font = Enum.Font.BuilderSansBold
	return _52
end

local function result_list(side: number, x: number)
	local frame______ = Instance.new("Frame")
	frame______.Position = UDim2.new(x, 8, 0, 44)
	frame______.Size = UDim2.new(0.5, -16, 1, -52)
	frame______.BackgroundTransparency = 1

	do
		do
			local _53 = Instance.new("UIListLayout")
			_53.Padding = UDim.new(0, 4)
			_53.SortOrder = Enum.SortOrder.LayoutOrder
			_53.Parent = frame______
		end

		side_title(side).Parent = frame______

		@native local function _54()
			for _, row: {any} in rows_of(results.rows, side) do
				rivet_row(row, function()
					row_label(row, 1).Parent = frame______
				end)
			end
		end

		rivet_rows(frame______, _54, rivet_shows[8])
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
			local _55 = Instance.new("UIListLayout")
			_55.Padding = UDim.new(0, 4)
			_55.SortOrder = Enum.SortOrder.LayoutOrder
			_55.Parent = frame_______
		end

		side_title(side).Parent = frame_______

		@native local function _56()
			for _, row: {any} in rows_of(board, side) do
				rivet_row(row, function()
					row_label(row, 1).Parent = frame_______
				end)
			end
		end

		rivet_rows(frame_______, _56, rivet_shows[7])
	end

	return frame_______
end

local function feed_text(line: {any})
	local line_fell: {any} = line.fell
	return `{line_fell.by}  [{line_fell.with}]  {line_fell.who}`
end

do
	local function _57()
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "screen.rivet:164")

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
					local _58 = Instance.new("UICorner")
					_58.CornerRadius = UDim.new(0, 10)
					_58.Parent = frame________
				end

				do
					local _59 = Instance.new("TextLabel")

					local function _60()
						return round_text()
					end

					rivet_follow(_59, "Text", _60, rivet_shows[5], rivet_shows[8])
					_59.Position = UDim2.new(0, 12, 0, 6)
					_59.Size = UDim2.new(1, -24, 0, 34)
					_59.BackgroundTransparency = 1

					local function _61()
						return if view.stage == 3 then maybe_color(results.winner) else LIGHT
					end

					rivet_follow(_59, "TextColor3", _61, rivet_shows[5], rivet_shows[8])
					_59.TextScaled = true
					_59.Font = Enum.Font.BuilderSansBold
					_59.Parent = frame________
				end

				beacon_bar(0, 0).Parent = frame________
				beacon_bar(1, 0.5).Parent = frame________
			end

			frame________.Parent = screengui_
			local textlabel = Instance.new("TextLabel")

			local function _62()
				return side_text()
			end

			rivet_follow(textlabel, "Text", _62, rivet_shows[6])
			textlabel.Position = UDim2.new(0.5, -200, 0, 108)
			textlabel.Size = UDim2.new(0, 400, 0, 28)

			local function _63()
				return maybe_color(mine)
			end

			rivet_follow(textlabel, "BackgroundColor3", _63, rivet_shows[6])
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _64 = Instance.new("UICorner")
					_64.CornerRadius = UDim.new(0, 8)
					_64.Parent = textlabel
				end
			end

			textlabel.Parent = screengui_

			do
				local _65 = Instance.new("TextLabel")

				local function _66()
					return `{Fighter.record.coins} coins    {Fighter.record.wins} wins`
				end

				rivet_follow(_65, "Text", _66, rivet_shows[16], rivet_shows[20])
				_65.Position = UDim2.new(0, 16, 0, 16)
				_65.Size = UDim2.new(0, 300, 0, 32)
				_65.BackgroundTransparency = 1
				_65.TextColor3 = GOLD
				_65.TextStrokeTransparency = 0.4
				_65.TextScaled = true
				_65.TextXAlignment = Enum.TextXAlignment.Left
				_65.Font = Enum.Font.BuilderSansBold
				_65.Parent = screengui_
			end

			local frame_________ = Instance.new("Frame")
			frame_________.Position = UDim2.new(1, -336, 0, 70)
			frame_________.Size = UDim2.new(0, 320, 0, 160)
			frame_________.BackgroundTransparency = 1

			do
				do
					local _67 = Instance.new("UIListLayout")
					_67.Padding = UDim.new(0, 4)
					_67.SortOrder = Enum.SortOrder.LayoutOrder
					_67.Parent = frame_________
				end

				@native local function _68()
					for _, line: {any} in feed do
						rivet_row(line, function()
							do
								local _69 = Instance.new("TextLabel")
								_69.Text = feed_text(line)
								_69.Size = UDim2.new(1, 0, 0, 26)
								_69.BackgroundColor3 = side_color(line.fell.side)
								_69.BackgroundTransparency = 0.35
								_69.TextColor3 = LIGHT
								_69.TextScaled = true
								_69.Parent = frame_________
							end
						end)
					end
				end

				rivet_rows(frame_________, _68, rivet_shows[2])
			end

			frame_________.Parent = screengui_
			local frame__________ = Instance.new("Frame")

			local function _70()
				return mine ~= nil
			end

			rivet_follow(frame__________, "Visible", _70, rivet_shows[6])
			frame__________.Position = UDim2.new(0, 16, 1, -60)
			frame__________.Size = UDim2.new(0, 260, 0, 40)
			frame__________.BackgroundColor3 = PANEL

			do
				do
					local _71 = Instance.new("UICorner")
					_71.CornerRadius = UDim.new(0, 8)
					_71.Parent = frame__________
				end

				local frame___________ = Instance.new("Frame")

				local function _72()
					return UDim2.new(math.max(0, health / max_health), 0, 1, 0)
				end

				rivet_follow(frame___________, "Size", _72, rivet_shows[12], rivet_shows[13])

				local function _73()
					return if health > max_health / 3 then GREEN else RED
				end

				rivet_follow(frame___________, "BackgroundColor3", _73, rivet_shows[12], rivet_shows[13])

				do
					do
						local _74 = Instance.new("UICorner")
						_74.CornerRadius = UDim.new(0, 8)
						_74.Parent = frame___________
					end
				end

				frame___________.Parent = frame__________

				do
					local _75 = Instance.new("TextLabel")

					local function _76()
						local _77 = math.ceil(health)
						if _77 * 0 ~= 0 then rivet_whole("math.ceil") end
						return `{_77}`
					end

					rivet_follow(_75, "Text", _76, rivet_shows[12])
					_75.Size = UDim2.new(1, 0, 1, 0)
					_75.BackgroundTransparency = 1
					_75.TextColor3 = LIGHT
					_75.TextScaled = true
					_75.Font = Enum.Font.BuilderSansBold
					_75.Parent = frame__________
				end
			end

			frame__________.Parent = screengui_
			local frame____________ = Instance.new("Frame")

			local function _78()
				return mine ~= nil
			end

			rivet_follow(frame____________, "Visible", _78, rivet_shows[6])
			frame____________.Position = UDim2.new(0.5, -240, 1, -96)
			frame____________.Size = UDim2.new(0, 480, 0, 84)
			frame____________.BackgroundTransparency = 1

			do
				local textlabel_ = Instance.new("TextLabel")

				local function _79()
					return weapon_text()
				end

				rivet_follow(textlabel_, "Text", _79, rivet_shows[17], rivet_shows[19], rivet_shows[21])
				textlabel_.Size = UDim2.new(0.5, -6, 0, 52)

				local function _80()
					return if fire_ready then maybe_color(mine) else GREY
				end

				rivet_follow(textlabel_, "BackgroundColor3", _80, rivet_shows[3], rivet_shows[6])
				textlabel_.TextColor3 = LIGHT
				textlabel_.TextScaled = true
				textlabel_.Font = Enum.Font.BuilderSansBold

				do
					do
						local _81 = Instance.new("UICorner")
						_81.CornerRadius = UDim.new(0, 10)
						_81.Parent = textlabel_
					end
				end

				textlabel_.Parent = frame____________
				local textlabel__ = Instance.new("TextLabel")

				local function _82()
					return if ability_ready then `Q: {ability_name(Fighter.record.ability)}` else `Q: {ability_name(Fighter.record.ability)}, charging`
				end

				rivet_follow(textlabel__, "Text", _82, rivet_shows[4], rivet_shows[15])
				textlabel__.Position = UDim2.new(0.5, 6, 0, 0)
				textlabel__.Size = UDim2.new(0.5, -6, 0, 52)

				local function _83()
					return if ability_ready then ability_color(Fighter.record.ability) else GREY
				end

				rivet_follow(textlabel__, "BackgroundColor3", _83, rivet_shows[4], rivet_shows[15])
				textlabel__.TextColor3 = PANEL
				textlabel__.TextScaled = true
				textlabel__.Font = Enum.Font.BuilderSansBold

				do
					do
						local _84 = Instance.new("UICorner")
						_84.CornerRadius = UDim.new(0, 10)
						_84.Parent = textlabel__
					end
				end

				textlabel__.Parent = frame____________

				do
					local _85 = Instance.new("TextLabel")

					local function _86()
						return owned_text()
					end

					rivet_follow(_85, "Text", _86, rivet_shows[17], rivet_shows[21])
					_85.Position = UDim2.new(0, 0, 0, 58)
					_85.Size = UDim2.new(1, 0, 0, 22)
					_85.BackgroundTransparency = 1
					_85.TextColor3 = LIGHT
					_85.TextStrokeTransparency = 0.5
					_85.TextScaled = true
					_85.Parent = frame____________
				end
			end

			frame____________.Parent = screengui_

			do
				local _87 = Instance.new("TextLabel")

				local function _88()
					return note
				end

				rivet_follow(_87, "Text", _88, rivet_shows[1])

				local function _89()
					return note ~= ""
				end

				rivet_follow(_87, "Visible", _89, rivet_shows[1])
				_87.Position = UDim2.new(0.5, -260, 1, -148)
				_87.Size = UDim2.new(0, 520, 0, 36)
				_87.BackgroundColor3 = PANEL
				_87.BackgroundTransparency = 0.2
				_87.TextColor3 = LIGHT
				_87.TextScaled = true
				_87.Parent = screengui_
			end

			local frame_____________ = Instance.new("Frame")

			local function _90()
				return mine == nil and view.stage ~= 3
			end

			rivet_follow(frame_____________, "Visible", _90, rivet_shows[5], rivet_shows[6])
			frame_____________.Position = UDim2.new(0.5, -230, 0.5, -90)
			frame_____________.Size = UDim2.new(0, 460, 0, 200)
			frame_____________.BackgroundColor3 = PANEL
			frame_____________.BackgroundTransparency = 0.1

			do
				do
					local _91 = Instance.new("UICorner")
					_91.CornerRadius = UDim.new(0, 12)
					_91.Parent = frame_____________
				end

				do
					local _92 = Instance.new("TextLabel")
					_92.Text = "Pick a side"
					_92.Position = UDim2.new(0, 12, 0, 8)
					_92.Size = UDim2.new(1, -24, 0, 30)
					_92.BackgroundTransparency = 1
					_92.TextColor3 = LIGHT
					_92.TextScaled = true
					_92.Font = Enum.Font.BuilderSansBold
					_92.Parent = frame_____________
				end

				local red = Instance.new("TextButton")

				local function _93()
					return `Red  {view.red_players}`
				end

				rivet_follow(red, "Text", _93, rivet_shows[5])
				red.Position = UDim2.new(0, 12, 0, 46)
				red.Size = UDim2.new(0.33, -16, 0, 48)

				local function _94()
					return pick_color(0)
				end

				rivet_follow(red, "BackgroundColor3", _94, rivet_shows[9])
				red.TextColor3 = LIGHT
				red.TextScaled = true
				red.Font = Enum.Font.BuilderSansBold

				do
					do
						local _95 = Instance.new("UICorner")
						_95.CornerRadius = UDim.new(0, 8)
						_95.Parent = red
					end

					do
						local _96 = Instance.new("UIStroke")
						_96.Color = RED
						_96.Thickness = 2
						_96.Parent = red
					end
				end

				red.Parent = frame_____________

				red.Activated:Connect(rivet_thread("`on` at screen.rivet:347", function()
					local _97 = buffer.create(1)
					buffer.writeu8(_97, 0, 0)
					remote_pick:FireServer(_97)
				end, true))

				local any = Instance.new("TextButton")
				any.Text = "Any"
				any.Position = UDim2.new(0.33, 4, 0, 46)
				any.Size = UDim2.new(0.34, -8, 0, 48)

				local function _98()
					return pick_color(nil)
				end

				rivet_follow(any, "BackgroundColor3", _98, rivet_shows[9])
				any.TextColor3 = LIGHT
				any.TextScaled = true
				any.Font = Enum.Font.BuilderSansBold

				do
					do
						local _99 = Instance.new("UICorner")
						_99.CornerRadius = UDim.new(0, 8)
						_99.Parent = any
					end

					do
						local _100 = Instance.new("UIStroke")
						_100.Color = GREY
						_100.Thickness = 2
						_100.Parent = any
					end
				end

				any.Parent = frame_____________

				any.Activated:Connect(rivet_thread("`on` at screen.rivet:364", function()
					remote_pick_any:FireServer()
				end, true))

				local blue = Instance.new("TextButton")

				local function _101()
					return `Blue  {view.blue_players}`
				end

				rivet_follow(blue, "Text", _101, rivet_shows[5])
				blue.Position = UDim2.new(0.67, 4, 0, 46)
				blue.Size = UDim2.new(0.33, -16, 0, 48)

				local function _102()
					return pick_color(1)
				end

				rivet_follow(blue, "BackgroundColor3", _102, rivet_shows[9])
				blue.TextColor3 = LIGHT
				blue.TextScaled = true
				blue.Font = Enum.Font.BuilderSansBold

				do
					do
						local _103 = Instance.new("UICorner")
						_103.CornerRadius = UDim.new(0, 8)
						_103.Parent = blue
					end

					do
						local _104 = Instance.new("UIStroke")
						_104.Color = BLUE
						_104.Thickness = 2
						_104.Parent = blue
					end
				end

				blue.Parent = frame_____________

				blue.Activated:Connect(rivet_thread("`on` at screen.rivet:381", function()
					local _105 = buffer.create(1)
					buffer.writeu8(_105, 0, 1)
					remote_pick:FireServer(_105)
				end, true))

				local ready_button = Instance.new("TextButton")

				local function _106()
					return if is_ready then "Ready!" else "Ready?"
				end

				rivet_follow(ready_button, "Text", _106, rivet_shows[10])
				ready_button.Position = UDim2.new(0, 12, 0, 104)
				ready_button.Size = UDim2.new(1, -24, 0, 44)

				local function _107()
					return if is_ready then GREEN else GREY
				end

				rivet_follow(ready_button, "BackgroundColor3", _107, rivet_shows[10])
				ready_button.TextColor3 = LIGHT
				ready_button.TextScaled = true
				ready_button.Font = Enum.Font.BuilderSansBold

				do
					do
						local _108 = Instance.new("UICorner")
						_108.CornerRadius = UDim.new(0, 8)
						_108.Parent = ready_button
					end
				end

				ready_button.Parent = frame_____________

				ready_button.Activated:Connect(rivet_thread("`on` at screen.rivet:397", function()
					remote_set_ready:FireServer(not is_ready)
				end, true))

				do
					local _109 = Instance.new("TextLabel")

					local function _110()
						return lobby_text()
					end

					rivet_follow(_109, "Text", _110, rivet_shows[5])
					_109.Position = UDim2.new(0, 12, 0, 156)
					_109.Size = UDim2.new(1, -24, 0, 30)
					_109.BackgroundTransparency = 1
					_109.TextColor3 = GOLD
					_109.TextScaled = true
					_109.Parent = frame_____________
				end
			end

			frame_____________.Parent = screengui_
			local frame______________ = Instance.new("Frame")

			local function _111()
				return view.stage == 3
			end

			rivet_follow(frame______________, "Visible", _111, rivet_shows[5])
			frame______________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame______________.Size = UDim2.new(0, 600, 0, 340)
			frame______________.BackgroundColor3 = PANEL
			frame______________.BackgroundTransparency = 0.05

			do
				do
					local _112 = Instance.new("UICorner")
					_112.CornerRadius = UDim.new(0, 12)
					_112.Parent = frame______________
				end

				do
					local _113 = Instance.new("TextLabel")

					local function _114()
						local side: number? = results.winner

						if side ~= nil then
							return `{side_name(side)} wins`
						else
							return "A draw"
						end
					end

					rivet_follow(_113, "Text", _114, rivet_shows[8])
					_113.Position = UDim2.new(0, 12, 0, 8)
					_113.Size = UDim2.new(1, -24, 0, 36)
					_113.BackgroundTransparency = 1

					local function _115()
						return maybe_color(results.winner)
					end

					rivet_follow(_113, "TextColor3", _115, rivet_shows[8])
					_113.TextScaled = true
					_113.Font = Enum.Font.BuilderSansBold
					_113.Parent = frame______________
				end

				do
					local _116 = Instance.new("TextLabel")

					local function _117()
						return `Best player: {results.best}`
					end

					rivet_follow(_116, "Text", _117, rivet_shows[8])
					_116.Position = UDim2.new(0, 12, 0, 46)
					_116.Size = UDim2.new(1, -24, 0, 24)
					_116.BackgroundTransparency = 1
					_116.TextColor3 = GOLD
					_116.TextScaled = true
					_116.Parent = frame______________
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

			local function _118()
				return board_open and view.stage ~= 3
			end

			rivet_follow(frame________________, "Visible", _118, rivet_shows[5], rivet_shows[14])
			frame________________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame________________.Size = UDim2.new(0, 600, 0, 340)
			frame________________.BackgroundColor3 = PANEL
			frame________________.BackgroundTransparency = 0.1

			do
				do
					local _119 = Instance.new("UICorner")
					_119.CornerRadius = UDim.new(0, 12)
					_119.Parent = frame________________
				end

				do
					local _120 = Instance.new("TextLabel")
					_120.Text = "Takedowns / falls, damage to players, damage to beacons and relays"
					_120.Position = UDim2.new(0, 12, 0, 8)
					_120.Size = UDim2.new(1, -24, 0, 24)
					_120.BackgroundTransparency = 1
					_120.TextColor3 = LIGHT
					_120.TextScaled = true
					_120.Parent = frame________________
				end

				board_list(0, 0).Parent = frame________________
				board_list(1, 0.5).Parent = frame________________
			end

			frame________________.Parent = screengui_
		end

		screengui_.Parent = gui

		rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:475", function(beacon_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 200, 0, 44)
			billboardgui.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui.AlwaysOnTop = true

			do
				do
					local _121 = Instance.new("TextLabel")

					local function _122()
						local beacon_hp_: number = rivet_Beacon_hp(beacon_)
						return if beacon_hp_ > 0 then `{beacon_hp_} / {1000}` else "broken"
					end

					rivet_follow(_121, "Text", _122, rivet_shows[23])
					_121.Size = UDim2.new(1, 0, 1, 0)
					_121.BackgroundTransparency = 1
					_121.TextColor3 = GOLD
					_121.TextStrokeTransparency = 0
					_121.TextScaled = true
					_121.Font = Enum.Font.BuilderSansBold
					_121.Parent = billboardgui
				end
			end

			billboardgui.Parent = beacon_
		end, true))

		rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:494", function(relay_)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 120, 0, 28)
			billboardgui_.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui_.MaxDistance = 150

			do
				do
					local _123 = Instance.new("TextLabel")

					local function _124()
						local relay_hp: number = rivet_Relay_hp(relay_)
						return if relay_hp > 0 then `relay {relay_hp}` else "relay down"
					end

					rivet_follow(_123, "Text", _124, rivet_shows[25])
					_123.Size = UDim2.new(1, 0, 1, 0)
					_123.BackgroundTransparency = 1

					local function _125()
						return if rivet_Relay_hp(relay_) > 0 then side_color(rivet_Relay_side(relay_)) else GREY
					end

					rivet_follow(_123, "TextColor3", _125, rivet_shows[24], rivet_shows[25])
					_123.TextStrokeTransparency = 0.2
					_123.TextScaled = true
					_123.Font = Enum.Font.BuilderSansBold
					_123.Parent = billboardgui_
				end
			end

			billboardgui_.Parent = relay_
		end, true))

		player.CharacterAdded:Connect(rivet_thread("`on` at screen.rivet:514", function(body)
			local character = rivet_wait_kids(body, nil, rivet_kids_Character, "screen.rivet:515")

			if character == nil then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			health = humanoid.Health
			rivet_show(rivet_shows[12])
			max_health = humanoid.MaxHealth
			rivet_show(rivet_shows[13])

			humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:520", function(now: number)
				health = now
				rivet_show(rivet_shows[12])
			end, true))
		end))

		local mouse = player:GetMouse()

		if mouse == nil then
			return
		end

		mouse.Button1Down:Connect(rivet_thread("`on` at screen.rivet:527", function()
			if mine ~= nil and not shop_open then
				remote_fire:FireServer(mouse.Hit.Position)
			end
		end, true))

		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:533", function(input, typing: boolean)
			if typing then
				return
			end

			local key = input.KeyCode

			if key == Enum.KeyCode.Q or key == Enum.KeyCode.E then
				remote_use_ability:FireServer()
			elseif key == Enum.KeyCode.B then
				shop_open = not shop_open
				rivet_show(rivet_shows[11])
			elseif key == Enum.KeyCode.Tab then
				board_open = not board_open
				rivet_show(rivet_shows[14])
			elseif key == Enum.KeyCode.One then
				local _126 = buffer.create(1)
				buffer.writeu8(_126, 0, 0)
				remote_hold:FireServer(_126)
			elseif key == Enum.KeyCode.Two then
				local _127 = buffer.create(1)
				buffer.writeu8(_127, 0, 1)
				remote_hold:FireServer(_127)
			elseif key == Enum.KeyCode.Three then
				local _128 = buffer.create(1)
				buffer.writeu8(_128, 0, 2)
				remote_hold:FireServer(_128)
			elseif key == Enum.KeyCode.Four then
				local _129 = buffer.create(1)
				buffer.writeu8(_129, 0, 3)
				remote_hold:FireServer(_129)
			end
		end, true))
	end

	_57()
end

return nil
