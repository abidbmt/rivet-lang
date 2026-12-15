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
	local map, files, shift = "1 0 1505 778 1520 0 1522 41 1523 42 1524 41 1526 45 1527 46 1528 45 1530 56 1531 57 1532 58 1533 57 1534 59 1535 57 1536 56 1538 63 1539 64 1540 65 1541 64 1542 66 1543 64 1544 67 1545 64 1546 68 1547 64 1548 63 1550 72 1551 73 1552 74 1553 73 1554 75 1555 73 1556 76 1557 73 1558 77 1559 73 1560 72 1562 95 1563 96 1564 97 1565 96 1566 98 1567 96 1568 99 1569 96 1570 100 1571 96 1572 95 1574 104 1575 105 1576 106 1577 105 1578 107 1579 105 1580 108 1581 105 1582 109 1583 105 1584 104 1586 113 1587 114 1588 115 1589 114 1590 116 1591 114 1592 117 1593 114 1594 118 1595 114 1596 113 1598 160 1599 161 1600 160 1602 164 1603 165 1604 164 1606 241 1607 242 1608 243 1609 242 1610 244 1611 242 1612 245 1613 242 1614 246 1615 242 1616 241 1618 250 1619 251 1620 252 1621 251 1622 253 1623 251 1624 254 1625 251 1626 255 1627 251 1628 250 1630 260 1631 261 1634 260 1636 296 1637 297 1638 298 1639 297 1641 426 1642 427 1643 428 1644 429 1645 430 1646 431 1647 432 1648 433 1649 435 1651 437 1652 438 1653 439 1654 438 1655 440 1656 438 1657 437 1659 444 1660 445 1661 444 1663 449 1664 450 1665 451 1666 450 1667 452 1668 450 1669 453 1670 450 1671 454 1672 450 1673 449 1675 458 1676 459 1677 460 1678 459 1679 461 1680 459 1681 462 1682 459 1683 463 1684 459 1685 458 1687 547 1688 548 1689 549 1690 550 1694 554 1695 550 1697 557 1698 558 1714 557 1716 561 1717 562 1719 564 1720 565 1721 566 1725 570 1726 566 1728 760 1729 761 1731 763 1732 764 1734 765 1735 766 1737 768 1738 769 1739 770 1745 763 1746 884 1757 885 1768 906 1770 908 1771 909 1773 911 1776 912 1778 914 1779 915 1782 918 1786 921 1787 922 1809 908 1813 1301 1814 1302 1816 1304 1821 1305 1829 1306 1830 1307 1831 1308 1832 1309 1833 1310 1834 1311 1835 1312 1836 1313 1837 1314 1838 1315 1839 1316 1840 1317 1841 1320 1843 1321 1847 1304 1849 1325 1854 1326 1861 1327 1864 1328 1865 1329 1868 1332 1871 1333 1873 1335 1877 1339 1895 1325 1897 1343 1898 1344 1899 1345 1900 1346 1901 1347 1902 1348 1903 1349 1904 1350 1905 1351 1906 1352 1907 1353 1908 1354 1910 1357 1911 1358 1915 1362 1916 1363 1917 1364 1918 1365 1924 1366 1926 1367 1931 1381 1932 1382 1934 1384 1935 1385 1938 1387 1939 1388 1944 1384 1946 1392 1947 1393 1950 1395 1951 1396 1956 1392 1958 1401 1959 1402 1960 1403 1961 1404 1962 1405 1963 1406 1964 1407 1965 1408 1966 1409 1967 1410 1968 1411 1969 1412 1971 1415 1972 1416 1976 1401 1977 1668 1988 1669 1999 1670 2010 1671 2011 1672 2012 1673 2014 1675 2015 1676 2019 1675 2023 1679 2024 1680 2025 1681 2026 1682 2030 1679 2032 1685 2033 1686 2034 1687 2038 1685 2042 1900 2044 1902 2045 1903 2046 1902 2048 1907 2049 1908 2055 1909 2056 1908 2058 1912 2059 1913 2065 1914 2066 1913 2068 1917 2069 1918 2070 1919 2071 1920 2073 1921 2083 1922 2084 1923 2090 1925 2093 1926 2108 1927 2109 1928 2110 1929 2111 1930 2112 1931 2113 1932 2114 1933 2115 1925 2118 1936 2120 1937 2121 1938 2122 1939 2123 1940 2124 1941 2125 1942 2126 1943 2127 1936 2130 1946 2132 1947 2142 1948 2147 1949 2148 1950 2149 1951 2150 1952 2151 1953 2153 1954 2154 1955 2161 1946 2163 1958 2164 1959 2169 1962 2171 1963 2176 1964 2177 1965 2179 1966 2184 1967 2185 1968 2186 1969 2188 1970 2189 1971 2196 1962 2198 1974 2199 1975 2205 1918 2206 1975 2208 1980 2209 1981 2210 1983 2211 1984 2212 1985 2214 1986 2224 1987 2225 1988 2231 1990 2233 1991 2234 1992 2235 1993 2236 1994 2237 1995 2238 1996 2239 1997 2240 1998 2241 1990 2244 2001 2246 2002 2247 2003 2248 2004 2249 2005 2250 2006 2251 2007 2252 2008 2253 2001 2256 2011 2258 2012 2269 2013 2270 2014 2272 2015 2281 2016 2282 2017 2283 2018 2285 2019 2286 2020 2293 2011 2295 2023 2296 2024 2302 1983 2303 2024 2305 2029 2307 2030 2308 2031 2314 2033 2319 2034 2321 2035 2330 2036 2331 2037 2332 2038 2333 2039 2334 2040 2335 2041 2337 2042 2338 2043 2345 2034 2347 2046 2348 2047 2352 2050 2354 2051 2359 2052 2360 2053 2361 2054 2362 2055 2364 2056 2365 2057 2371 2059 2373 2060 2374 2061 2375 2062 2376 2063 2377 2059 2380 2066 2387 2068 2390 2069 2395 2070 2396 2071 2397 2072 2398 2073 2399 2074 2400 2075 2401 2068 2404 2078 2406 2079 2411 2082 2413 2083 2418 2086 2419 2087 2420 2088 2421 2089 2422 2090 2423 2091 2424 2092 2425 2093 2427 2094 2428 2095 2435 2086 2437 2098 2438 2099 2442 2050 2445 2033 2451 2114 2452 2115 2453 2116 2455 2118 2456 2119 2459 2120 2460 2119 2461 2121 2462 2119 2463 2122 2464 2119 2465 2123 2472 2119 2473 2118 2475 2127 2476 2128 2479 2129 2480 2128 2481 2131 2482 2128 2483 2127 2485 2135 2486 2136 2487 2135 2489 2139 2490 2140 2491 2141 2492 2140 2494 2145 2495 2146 2501 2147 2506 2148 2512 2150 2514 2151 2519 2152 2521 2153 2522 2154 2529 2150 2532 2147 2534 2158 2537 2159 2542 2160 2543 2161 2544 2162 2545 2163 2546 2164 2547 2158 2551 2146 2552 2158 2554 2169 2555 2170 2556 2171 2557 2172 2558 2171 2560 2175 2561 2176 2562 2177 2564 2179 2565 2180 2566 2181 2569 2184 2572 2187 2573 2184 2575 2190 2576 2191 2577 2190 2579 2194 2580 2195 2583 2196 2584 2195 2585 2197 2586 2195 2587 2198 2588 2195 2589 2194 2591 2202 2592 2203 2593 2204 2594 2205 2595 2206 2596 2207 2597 2208 2598 2209 2599 2210 2600 2211 2601 2203 2602 2202 2604 2215 2605 2216 2606 2217 2607 2218 2608 2219 2609 2220 2610 2221 2611 2222 2612 2223 2613 2216 2614 2215 2616 2228 2617 2229 2623 2230 2630 2231 2632 2233 2634 2234 2636 2235 2651 2229 2652 2235 2654 2241 2655 2242 2661 2243 2668 2244 2670 2246 2672 2247 2674 2248 2689 2242 2690 2248 2692 2254 2693 2255 2697 2258 2699 2259 2700 2260 2706 2262 2711 2264 2712 2265 2713 2266 2714 2267 2715 2268 2717 2269 2718 2270 2724 2272 2727 2273 2732 2274 2733 2275 2734 2276 2736 2277 2745 2278 2746 2279 2747 2272 2750 2282 2751 2283 2754 2264 2755 2287 2757 2288 2762 2289 2763 2290 2765 2291 2770 2292 2771 2293 2772 2294 2774 2295 2775 2296 2782 2287 2784 2300 2787 2301 2792 2302 2793 2303 2794 2304 2795 2305 2796 2306 2797 2307 2798 2308 2799 2309 2800 2300 2803 2313 2804 2314 2805 2315 2806 2316 2808 2317 2809 2318 2816 2320 2818 2321 2820 2322 2821 2323 2822 2324 2823 2325 2824 2326 2825 2327 2826 2321 2839 2313 2840 2333 2842 2334 2847 2335 2848 2336 2849 2337 2851 2338 2852 2339 2858 2341 2860 2342 2866 2343 2876 2344 2877 2345 2884 2341 2886 2348 2889 2349 2896 2350 2897 2351 2898 2352 2899 2353 2900 2354 2901 2348 2905 2333 2906 2359 2908 2360 2913 2361 2914 2362 2915 2363 2917 2364 2918 2365 2920 2366 2925 2367 2927 2368 2936 2369 2937 2370 2938 2371 2940 2372 2941 2373 2948 2365 2949 2376 2951 2377 2960 2378 2961 2379 2963 2380 2972 2381 2973 2382 2974 2383 2976 2384 2977 2385 2984 2376 2986 2388 2989 2389 2994 2390 2995 2391 2996 2392 2997 2393 2998 2394 2999 2395 3000 2388 3004 2359 3006 2399 3009 2400 3015 2401 3020 2402 3021 2403 3022 2404 3023 2405 3024 2406 3025 2407 3026 2399 3029 2411 3031 2412 3036 2413 3037 2414 3038 2415 3039 2416 3041 2417 3042 2418 3048 2420 3050 2421 3051 2422 3052 2423 3053 2424 3054 2425 3055 2426 3056 2427 3057 2420 3060 2430 3062 2431 3067 2432 3068 2433 3070 2434 3075 2435 3076 2436 3077 2437 3079 2438 3080 2439 3086 2440 3094 2430 3096 2443 3097 2444 3102 2447 3103 2448 3104 2449 3105 2450 3107 2451 3112 2452 3113 2453 3114 2454 3116 2455 3117 2456 3123 2457 3131 2447 3133 2460 3134 2461 3137 2464 3139 2465 3144 2466 3145 2467 3147 2468 3152 2469 3153 2470 3154 2471 3156 2472 3157 2473 3163 2474 3171 2464 3173 2477 3174 2478 3179 2481 3181 2482 3190 2483 3191 2484 3193 2485 3202 2486 3203 2487 3204 2488 3206 2489 3207 2490 3214 2481 3216 2493 3217 2494 3220 2497 3223 2498 3228 2499 3229 2500 3230 2501 3231 2502 3232 2503 3233 2497 3237 2411 3238 2508 3240 2509 3245 2510 3246 2511 3247 2512 3248 2513 3250 2514 3251 2515 3257 2517 3260 2518 3271 2519 3272 2520 3273 2521 3275 2522 3280 2523 3281 2524 3282 2517 3285 2527 3288 2528 3293 2529 3294 2530 3295 2531 3296 2532 3297 2533 3298 2527 3301 2536 3302 2537 3303 2538 3304 2539 3306 2540 3307 2541 3308 2542 3311 2536 3314 2508 3315 2547 3317 2548 3322 2549 3323 2550 3324 2551 3325 2552 3327 2553 3328 2554 3334 2556 3336 2557 3337 2558 3338 2559 3339 2560 3340 2561 3341 2562 3342 2556 3345 2565 3346 2566 3349 2547 3352 2262 3354 2571 3355 2572 3356 2573 3357 2574 3358 2575 3360 2577 3361 2578 3364 2579 3375 2580 3376 2581 3377 2582 3378 2583 3379 2584 3380 2585 3381 2578 3385 2572 3388 2590 3389 2591 3390 2592 3391 2593 3392 2594 3394 2596 3395 2597 3398 2598 3409 2599 3410 2600 3412 2601 3421 2602 3422 2603 3423 2604 3424 2597 3428 2591 3431 2610 3432 2611 3438 2612 3439 2613 3441 2614 3444 2616 3445 2617 3450 2621 3456 2623 3457 2624 3458 2625 3462 2629 3463 2630 3464 2631 3467 2634 3469 2636 3470 2637 3472 2639 3475 2641 3478 2643 3482 2645 3486 2647 3490 2649 3500 0", {"rules.rivet", 0, "look.rivet", 423, "arena.rivet", 465, "rivet/note.rivet", 759, "fighter.rivet", 773, "combat.rivet", 878, "rivet/round.rivet", 1027, "shots.rivet", 1044, "weapons.rivet", 1370, "round.rivet", 1620, "shop.rivet", 1895, "screen.rivet", 2103, "main.rivet", 2652}, debug.info(1, "l") - 16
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
	rivet_set(), -- Round.ready
	rivet_set(), -- Round.red_players
	rivet_set(), -- Round.seconds
	rivet_set(), -- Round.stage
	rivet_set(), -- Round.waiting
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
			a1 = {stage = v1, seconds = v2, red_players = v3, blue_players = v4, ready = v5, waiting = v6}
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

	task.delay(8.1, rivet_thread("`after` at combat.rivet:43", @native function()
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

	task.delay(0.2, rivet_thread("`after` at shots.rivet:313", function()
		part:Destroy()
	end, true))
end

do
	RunService.RenderStepped:Connect(rivet_thread("`on` at shots.rivet:319", @native function(dt: number)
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

	task.delay(seconds, rivet_thread("`after` at weapons.rivet:17", function()
		fire_ready = true
		rivet_show(rivet_shows[5])
	end, true))
end

remote_fired.OnClientEvent:Connect(rivet_thread("remote `fired`", fired, true))

local function ability_used(seconds: number)
	ability_ready = false
	rivet_show(rivet_shows[6])

	task.delay(seconds, rivet_thread("`after` at weapons.rivet:25", function()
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

	task.delay(0.4, rivet_thread("`after` at weapons.rivet:45", function()
		part:Destroy()
	end, true))
end

remote_ring.OnClientEvent:Connect(rivet_thread("remote `ring`", ring, true))
local round: {any} = {stage = 0, seconds = 0, red_players = 0, blue_players = 0, ready = 0, waiting = 0}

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
				local _13 = weapon_name(weapon)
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
			if Fighter.record.ability == ability then
				take.Text = "On Q"
			elseif owned then
				take.Text = "Use on Q"
			else
				take.Text = `{ability_price(ability)}`
			end
		end

		rivet_follow(take, _28, rivet_shows[17])
		take.Position = UDim2.new(1, -148, 0.5, -20)
		take.Size = UDim2.new(0, 140, 0, 40)

		local function _29()
			if owned then
				take.BackgroundColor3 = GREY
			else
				take.BackgroundColor3 = pay_color(ability_price(ability))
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
	local _44 = round.stage

	if _44 == 0 then
		return "Waiting for players"
	elseif _44 == 1 then
		return `The match starts in {round.seconds}`
	elseif _44 == 2 then
		return clock(round.seconds)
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
				local _45 = Instance.new("UICorner")
				_45.CornerRadius = UDim.new(0, 7)
				_45.Parent = frame____
			end

			local frame_____ = Instance.new("Frame")

			local function _46()
				frame_____.Size = UDim2.new(beacon_hp(side) / 1000, 0, 1, 0)
			end

			rivet_follow(frame_____, _46, rivet_shows[30], rivet_shows[31], rivet_shows[34])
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
				_48.Text = `{side_name(side)} {beacon_hp(side)}   {relay_marks(side)}   {kills(side)} kills`
			end

			rivet_follow(_48, _49, rivet_shows[2], rivet_shows[3], rivet_shows[30], rivet_shows[31], rivet_shows[32], rivet_shows[33], rivet_shows[34], rivet_shows[35])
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
	local _50 = round.stage

	if _50 == 1 then
		return `Starts in {round.seconds}   {round.ready} of {round.waiting} ready`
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
			local function _55(row: {any}, _56)
				do
					if row.side == side then
						local _57 = row_label(row, 1)
						_57.Parent = frame______
						rivet_made(_56, _57)
					end
				end
			end

			for _, row: {any} in results.rows do
				rivet_row(row, _55)
			end
		end

		rivet_rows(frame______, _54, true, "flat", rivet_shows[9])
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
			local _58 = Instance.new("UIListLayout")
			_58.Padding = UDim.new(0, 4)
			_58.SortOrder = Enum.SortOrder.LayoutOrder
			_58.Parent = frame_______
		end

		side_title(side).Parent = frame_______

		@native local function _59()
			local function _60(row: {any}, _61)
				do
					if row.side == side then
						local _62 = row_label(row, 1)
						_62.Parent = frame_______
						rivet_made(_61, _62)
					end
				end
			end

			for _, row: {any} in board do
				rivet_row(row, _60)
			end
		end

		rivet_rows(frame_______, _59, true, "flat", rivet_shows[8])
	end

	return frame_______
end

local function feed_text(line: {any})
	local line_fell: {any} = line.fell
	return `{line_fell.by}  [{line_fell.with}]  {line_fell.who}`
end

do
	local function _63()
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(player, "PlayerGui", "PlayerGui", "screen.rivet:157")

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
					local _64 = Instance.new("UICorner")
					_64.CornerRadius = UDim.new(0, 10)
					_64.Parent = frame________
				end

				do
					local _65 = Instance.new("TextLabel")

					local function _66()
						_65.Text = round_text()
					end

					rivet_follow(_65, _66, rivet_shows[7], rivet_shows[9], rivet_shows[26], rivet_shows[27])
					_65.Position = UDim2.new(0, 12, 0, 6)
					_65.Size = UDim2.new(1, -24, 0, 34)
					_65.BackgroundTransparency = 1

					local function _67()
						if round.stage == 3 then
							_65.TextColor3 = maybe_color(results.winner)
						else
							_65.TextColor3 = LIGHT
						end
					end

					rivet_follow(_65, _67, rivet_shows[7], rivet_shows[9], rivet_shows[27])
					_65.TextScaled = true
					_65.Font = Enum.Font.BuilderSansBold
					_65.Parent = frame________
				end

				beacon_bar(0, 0).Parent = frame________
				beacon_bar(1, 0.5).Parent = frame________
			end

			frame________.Parent = screengui_
			local textlabel = Instance.new("TextLabel")

			local function _68()
				textlabel.Text = side_text()
			end

			rivet_follow(textlabel, _68, rivet_shows[10])
			textlabel.Position = UDim2.new(0.5, -200, 0, 108)
			textlabel.Size = UDim2.new(0, 400, 0, 28)

			local function _69()
				textlabel.BackgroundColor3 = maybe_color(mine)
			end

			rivet_follow(textlabel, _69, rivet_shows[10])
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _70 = Instance.new("UICorner")
					_70.CornerRadius = UDim.new(0, 8)
					_70.Parent = textlabel
				end
			end

			textlabel.Parent = screengui_

			do
				local _71 = Instance.new("TextLabel")

				local function _72()
					_71.Text = `{Fighter.record.coins} coins    {Fighter.record.wins} wins`
				end

				rivet_follow(_71, _72, rivet_shows[18], rivet_shows[22])
				_71.Position = UDim2.new(0, 16, 0, 16)
				_71.Size = UDim2.new(0, 300, 0, 32)
				_71.BackgroundTransparency = 1
				_71.TextColor3 = GOLD
				_71.TextStrokeTransparency = 0.4
				_71.TextScaled = true
				_71.TextXAlignment = Enum.TextXAlignment.Left
				_71.Font = Enum.Font.BuilderSansBold
				_71.Parent = screengui_
			end

			local frame_________ = Instance.new("Frame")
			frame_________.Position = UDim2.new(1, -336, 0, 70)
			frame_________.Size = UDim2.new(0, 320, 0, 160)
			frame_________.BackgroundTransparency = 1

			do
				do
					local _73 = Instance.new("UIListLayout")
					_73.Padding = UDim.new(0, 4)
					_73.SortOrder = Enum.SortOrder.LayoutOrder
					_73.Parent = frame_________
				end

				@native local function _74()
					local function _75(line: {any}, _76)
						do
							local _77 = Instance.new("TextLabel")
							_77.Text = feed_text(line)
							_77.Size = UDim2.new(1, 0, 0, 26)
							_77.BackgroundColor3 = side_color(line.fell.side)
							_77.BackgroundTransparency = 0.35
							_77.TextColor3 = LIGHT
							_77.TextScaled = true
							_77.Parent = frame_________
							rivet_made(_76, _77)
						end
					end

					for _, line: {any} in feed do
						rivet_row(line, _75)
					end
				end

				rivet_rows(frame_________, _74, true, "deep", rivet_shows[4])
			end

			frame_________.Parent = screengui_
			local frame__________ = Instance.new("Frame")

			local function _78()
				frame__________.Visible = mine ~= nil
			end

			rivet_follow(frame__________, _78, rivet_shows[10])
			frame__________.Position = UDim2.new(0, 16, 1, -60)
			frame__________.Size = UDim2.new(0, 260, 0, 40)
			frame__________.BackgroundColor3 = PANEL

			do
				do
					local _79 = Instance.new("UICorner")
					_79.CornerRadius = UDim.new(0, 8)
					_79.Parent = frame__________
				end

				local frame___________ = Instance.new("Frame")

				local function _80()
					frame___________.Size = UDim2.new(math.max(0, health / max_health), 0, 1, 0)
				end

				rivet_follow(frame___________, _80, rivet_shows[14], rivet_shows[15])

				local function _81()
					if health > max_health / 3 then
						frame___________.BackgroundColor3 = GREEN
					else
						frame___________.BackgroundColor3 = RED
					end
				end

				rivet_follow(frame___________, _81, rivet_shows[14], rivet_shows[15])

				do
					do
						local _82 = Instance.new("UICorner")
						_82.CornerRadius = UDim.new(0, 8)
						_82.Parent = frame___________
					end
				end

				frame___________.Parent = frame__________

				do
					local _83 = Instance.new("TextLabel")

					local function _84()
						local _85 = math.ceil(health)
						if _85 * 0 ~= 0 then rivet_whole("math.ceil") end
						_83.Text = `{_85}`
					end

					rivet_follow(_83, _84, rivet_shows[14])
					_83.Size = UDim2.new(1, 0, 1, 0)
					_83.BackgroundTransparency = 1
					_83.TextColor3 = LIGHT
					_83.TextScaled = true
					_83.Font = Enum.Font.BuilderSansBold
					_83.Parent = frame__________
				end
			end

			frame__________.Parent = screengui_
			local frame____________ = Instance.new("Frame")

			local function _86()
				frame____________.Visible = mine ~= nil
			end

			rivet_follow(frame____________, _86, rivet_shows[10])
			frame____________.Position = UDim2.new(0.5, -240, 1, -96)
			frame____________.Size = UDim2.new(0, 480, 0, 84)
			frame____________.BackgroundTransparency = 1

			do
				local textlabel_ = Instance.new("TextLabel")

				local function _87()
					textlabel_.Text = weapon_text()
				end

				rivet_follow(textlabel_, _87, rivet_shows[19], rivet_shows[21], rivet_shows[29])
				textlabel_.Size = UDim2.new(0.5, -6, 0, 52)

				local function _88()
					if fire_ready then
						textlabel_.BackgroundColor3 = maybe_color(mine)
					else
						textlabel_.BackgroundColor3 = GREY
					end
				end

				rivet_follow(textlabel_, _88, rivet_shows[5], rivet_shows[10])
				textlabel_.TextColor3 = LIGHT
				textlabel_.TextScaled = true
				textlabel_.Font = Enum.Font.BuilderSansBold

				do
					do
						local _89 = Instance.new("UICorner")
						_89.CornerRadius = UDim.new(0, 10)
						_89.Parent = textlabel_
					end
				end

				textlabel_.Parent = frame____________
				local textlabel__ = Instance.new("TextLabel")

				local function _90()
					if ability_ready then
						textlabel__.Text = `Q: {ability_name(Fighter.record.ability)}`
					else
						textlabel__.Text = `Q: {ability_name(Fighter.record.ability)}, charging`
					end
				end

				rivet_follow(textlabel__, _90, rivet_shows[6], rivet_shows[17])
				textlabel__.Position = UDim2.new(0.5, 6, 0, 0)
				textlabel__.Size = UDim2.new(0.5, -6, 0, 52)

				local function _91()
					if ability_ready then
						textlabel__.BackgroundColor3 = ability_color(Fighter.record.ability)
					else
						textlabel__.BackgroundColor3 = GREY
					end
				end

				rivet_follow(textlabel__, _91, rivet_shows[6], rivet_shows[17])
				textlabel__.TextColor3 = PANEL
				textlabel__.TextScaled = true
				textlabel__.Font = Enum.Font.BuilderSansBold

				do
					do
						local _92 = Instance.new("UICorner")
						_92.CornerRadius = UDim.new(0, 10)
						_92.Parent = textlabel__
					end
				end

				textlabel__.Parent = frame____________

				do
					local _93 = Instance.new("TextLabel")

					local function _94()
						_93.Text = owned_text()
					end

					rivet_follow(_93, _94, rivet_shows[19], rivet_shows[29])
					_93.Position = UDim2.new(0, 0, 0, 58)
					_93.Size = UDim2.new(1, 0, 0, 22)
					_93.BackgroundTransparency = 1
					_93.TextColor3 = LIGHT
					_93.TextStrokeTransparency = 0.5
					_93.TextScaled = true
					_93.Parent = frame____________
				end
			end

			frame____________.Parent = screengui_

			do
				local _95 = Instance.new("TextLabel")

				local function _96()
					_95.Text = note
				end

				rivet_follow(_95, _96, rivet_shows[1])

				local function _97()
					_95.Visible = note ~= ""
				end

				rivet_follow(_95, _97, rivet_shows[1])
				_95.Position = UDim2.new(0.5, -260, 1, -148)
				_95.Size = UDim2.new(0, 520, 0, 36)
				_95.BackgroundColor3 = PANEL
				_95.BackgroundTransparency = 0.2
				_95.TextColor3 = LIGHT
				_95.TextScaled = true
				_95.Parent = screengui_
			end

			local frame_____________ = Instance.new("Frame")

			local function _98()
				frame_____________.Visible = mine == nil and round.stage ~= 3
			end

			rivet_follow(frame_____________, _98, rivet_shows[7], rivet_shows[10], rivet_shows[27])
			frame_____________.Position = UDim2.new(0.5, -230, 0.5, -90)
			frame_____________.Size = UDim2.new(0, 460, 0, 200)
			frame_____________.BackgroundColor3 = PANEL
			frame_____________.BackgroundTransparency = 0.1

			do
				do
					local _99 = Instance.new("UICorner")
					_99.CornerRadius = UDim.new(0, 12)
					_99.Parent = frame_____________
				end

				do
					local _100 = Instance.new("TextLabel")
					_100.Text = "Pick a side"
					_100.Position = UDim2.new(0, 12, 0, 8)
					_100.Size = UDim2.new(1, -24, 0, 30)
					_100.BackgroundTransparency = 1
					_100.TextColor3 = LIGHT
					_100.TextScaled = true
					_100.Font = Enum.Font.BuilderSansBold
					_100.Parent = frame_____________
				end

				local red = Instance.new("TextButton")

				local function _101()
					red.Text = `Red  {round.red_players}`
				end

				rivet_follow(red, _101, rivet_shows[7], rivet_shows[25])
				red.Position = UDim2.new(0, 12, 0, 46)
				red.Size = UDim2.new(0.33, -16, 0, 48)

				local function _102()
					red.BackgroundColor3 = pick_color(0)
				end

				rivet_follow(red, _102, rivet_shows[11])
				red.TextColor3 = LIGHT
				red.TextScaled = true
				red.Font = Enum.Font.BuilderSansBold

				do
					do
						local _103 = Instance.new("UICorner")
						_103.CornerRadius = UDim.new(0, 8)
						_103.Parent = red
					end

					do
						local _104 = Instance.new("UIStroke")
						_104.Color = RED
						_104.Thickness = 2
						_104.Parent = red
					end
				end

				red.Parent = frame_____________

				red.Activated:Connect(rivet_thread("`on` at screen.rivet:340", function()
					local _105 = buffer.create(1)
					buffer.writeu8(_105, 0, 0)
					remote_pick:FireServer(_105)
				end, true))

				local any = Instance.new("TextButton")
				any.Text = "Any"
				any.Position = UDim2.new(0.33, 4, 0, 46)
				any.Size = UDim2.new(0.34, -8, 0, 48)

				local function _106()
					any.BackgroundColor3 = pick_color(nil)
				end

				rivet_follow(any, _106, rivet_shows[11])
				any.TextColor3 = LIGHT
				any.TextScaled = true
				any.Font = Enum.Font.BuilderSansBold

				do
					do
						local _107 = Instance.new("UICorner")
						_107.CornerRadius = UDim.new(0, 8)
						_107.Parent = any
					end

					do
						local _108 = Instance.new("UIStroke")
						_108.Color = GREY
						_108.Thickness = 2
						_108.Parent = any
					end
				end

				any.Parent = frame_____________

				any.Activated:Connect(rivet_thread("`on` at screen.rivet:357", function()
					remote_pick_any:FireServer()
				end, true))

				local blue = Instance.new("TextButton")

				local function _109()
					blue.Text = `Blue  {round.blue_players}`
				end

				rivet_follow(blue, _109, rivet_shows[7], rivet_shows[23])
				blue.Position = UDim2.new(0.67, 4, 0, 46)
				blue.Size = UDim2.new(0.33, -16, 0, 48)

				local function _110()
					blue.BackgroundColor3 = pick_color(1)
				end

				rivet_follow(blue, _110, rivet_shows[11])
				blue.TextColor3 = LIGHT
				blue.TextScaled = true
				blue.Font = Enum.Font.BuilderSansBold

				do
					do
						local _111 = Instance.new("UICorner")
						_111.CornerRadius = UDim.new(0, 8)
						_111.Parent = blue
					end

					do
						local _112 = Instance.new("UIStroke")
						_112.Color = BLUE
						_112.Thickness = 2
						_112.Parent = blue
					end
				end

				blue.Parent = frame_____________

				blue.Activated:Connect(rivet_thread("`on` at screen.rivet:374", function()
					local _113 = buffer.create(1)
					buffer.writeu8(_113, 0, 1)
					remote_pick:FireServer(_113)
				end, true))

				local ready_button = Instance.new("TextButton")

				local function _114()
					if is_ready then
						ready_button.Text = "Ready!"
					else
						ready_button.Text = "Ready?"
					end
				end

				rivet_follow(ready_button, _114, rivet_shows[12])
				ready_button.Position = UDim2.new(0, 12, 0, 104)
				ready_button.Size = UDim2.new(1, -24, 0, 44)

				local function _115()
					if is_ready then
						ready_button.BackgroundColor3 = GREEN
					else
						ready_button.BackgroundColor3 = GREY
					end
				end

				rivet_follow(ready_button, _115, rivet_shows[12])
				ready_button.TextColor3 = LIGHT
				ready_button.TextScaled = true
				ready_button.Font = Enum.Font.BuilderSansBold

				do
					do
						local _116 = Instance.new("UICorner")
						_116.CornerRadius = UDim.new(0, 8)
						_116.Parent = ready_button
					end
				end

				ready_button.Parent = frame_____________

				ready_button.Activated:Connect(rivet_thread("`on` at screen.rivet:390", function()
					remote_set_ready:FireServer(not is_ready)
				end, true))

				do
					local _117 = Instance.new("TextLabel")

					local function _118()
						_117.Text = lobby_text()
					end

					rivet_follow(_117, _118, rivet_shows[7], rivet_shows[24], rivet_shows[26], rivet_shows[27], rivet_shows[28])
					_117.Position = UDim2.new(0, 12, 0, 156)
					_117.Size = UDim2.new(1, -24, 0, 30)
					_117.BackgroundTransparency = 1
					_117.TextColor3 = GOLD
					_117.TextScaled = true
					_117.Parent = frame_____________
				end
			end

			frame_____________.Parent = screengui_
			local frame______________ = Instance.new("Frame")

			local function _119()
				frame______________.Visible = round.stage == 3
			end

			rivet_follow(frame______________, _119, rivet_shows[7], rivet_shows[27])
			frame______________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame______________.Size = UDim2.new(0, 600, 0, 340)
			frame______________.BackgroundColor3 = PANEL
			frame______________.BackgroundTransparency = 0.05

			do
				do
					local _120 = Instance.new("UICorner")
					_120.CornerRadius = UDim.new(0, 12)
					_120.Parent = frame______________
				end

				do
					local _121 = Instance.new("TextLabel")

					local function _122()
						local side: number? = results.winner

						if side ~= nil then
							_121.Text = `{side_name(side)} wins`
						else
							_121.Text = "A draw"
						end
					end

					rivet_follow(_121, _122, rivet_shows[9])
					_121.Position = UDim2.new(0, 12, 0, 8)
					_121.Size = UDim2.new(1, -24, 0, 36)
					_121.BackgroundTransparency = 1

					local function _123()
						_121.TextColor3 = maybe_color(results.winner)
					end

					rivet_follow(_121, _123, rivet_shows[9])
					_121.TextScaled = true
					_121.Font = Enum.Font.BuilderSansBold
					_121.Parent = frame______________
				end

				do
					local _124 = Instance.new("TextLabel")

					local function _125()
						_124.Text = `Best player: {results.best}`
					end

					rivet_follow(_124, _125, rivet_shows[9])
					_124.Position = UDim2.new(0, 12, 0, 46)
					_124.Size = UDim2.new(1, -24, 0, 24)
					_124.BackgroundTransparency = 1
					_124.TextColor3 = GOLD
					_124.TextScaled = true
					_124.Parent = frame______________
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

			local function _126()
				frame________________.Visible = board_open and round.stage ~= 3
			end

			rivet_follow(frame________________, _126, rivet_shows[7], rivet_shows[16], rivet_shows[27])
			frame________________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame________________.Size = UDim2.new(0, 600, 0, 340)
			frame________________.BackgroundColor3 = PANEL
			frame________________.BackgroundTransparency = 0.1

			do
				do
					local _127 = Instance.new("UICorner")
					_127.CornerRadius = UDim.new(0, 12)
					_127.Parent = frame________________
				end

				do
					local _128 = Instance.new("TextLabel")
					_128.Text = "Takedowns / falls, damage to players, damage to beacons and relays"
					_128.Position = UDim2.new(0, 12, 0, 8)
					_128.Size = UDim2.new(1, -24, 0, 24)
					_128.BackgroundTransparency = 1
					_128.TextColor3 = LIGHT
					_128.TextScaled = true
					_128.Parent = frame________________
				end

				board_list(0, 0).Parent = frame________________
				board_list(1, 0.5).Parent = frame________________
			end

			frame________________.Parent = screengui_
		end

		screengui_.Parent = gui

		rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:468", function(beacon_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 200, 0, 44)
			billboardgui.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui.AlwaysOnTop = true

			do
				do
					local _129 = Instance.new("TextLabel")

					local function _130()
						local beacon_hp_: number = rivet_Beacon_hp(beacon_)

						if beacon_hp_ > 0 then
							_129.Text = `{beacon_hp_} / {1000}`
						else
							_129.Text = "broken"
						end
					end

					rivet_follow(_129, _130, rivet_shows[31])
					_129.Size = UDim2.new(1, 0, 1, 0)
					_129.BackgroundTransparency = 1
					_129.TextColor3 = GOLD
					_129.TextStrokeTransparency = 0
					_129.TextScaled = true
					_129.Font = Enum.Font.BuilderSansBold
					_129.Parent = billboardgui
				end
			end

			billboardgui.Parent = beacon_
		end, true))

		rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:487", function(relay_)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 120, 0, 28)
			billboardgui_.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui_.MaxDistance = 150

			do
				do
					local _131 = Instance.new("TextLabel")

					local function _132()
						local relay_hp: number = rivet_Relay_hp(relay_)

						if relay_hp > 0 then
							_131.Text = `relay {relay_hp}`
						else
							_131.Text = "relay down"
						end
					end

					rivet_follow(_131, _132, rivet_shows[33])
					_131.Size = UDim2.new(1, 0, 1, 0)
					_131.BackgroundTransparency = 1

					local function _133()
						if rivet_Relay_hp(relay_) > 0 then
							_131.TextColor3 = side_color(rivet_Relay_side(relay_))
						else
							_131.TextColor3 = GREY
						end
					end

					rivet_follow(_131, _133, rivet_shows[32], rivet_shows[33])
					_131.TextStrokeTransparency = 0.2
					_131.TextScaled = true
					_131.Font = Enum.Font.BuilderSansBold
					_131.Parent = billboardgui_
				end
			end

			billboardgui_.Parent = relay_
		end, true))

		player.CharacterAdded:Connect(rivet_thread("`on` at screen.rivet:507", function(body)
			local character = rivet_wait_kids(body, nil, rivet_kids_Character, "screen.rivet:508")

			if character == nil then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			health = humanoid.Health
			rivet_show(rivet_shows[14])
			max_health = humanoid.MaxHealth
			rivet_show(rivet_shows[15])

			humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:513", function(now: number)
				health = now
				rivet_show(rivet_shows[14])
			end, true))
		end))

		local mouse = player:GetMouse()

		if mouse == nil then
			return
		end

		mouse.Button1Down:Connect(rivet_thread("`on` at screen.rivet:520", function()
			if mine ~= nil and not shop_open then
				remote_fire:FireServer(mouse.Hit.Position)
			end
		end, true))

		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:526", function(input, typing: boolean)
			if typing then
				return
			end

			local key = input.KeyCode

			if key == Enum.KeyCode.Q or key == Enum.KeyCode.E then
				remote_use_ability:FireServer()
			elseif key == Enum.KeyCode.B then
				shop_open = not shop_open
				rivet_show(rivet_shows[13])
			elseif key == Enum.KeyCode.Tab then
				board_open = not board_open
				rivet_show(rivet_shows[16])
			elseif key == Enum.KeyCode.One then
				local _134 = buffer.create(1)
				buffer.writeu8(_134, 0, 0)
				remote_hold:FireServer(_134)
			elseif key == Enum.KeyCode.Two then
				local _135 = buffer.create(1)
				buffer.writeu8(_135, 0, 1)
				remote_hold:FireServer(_135)
			elseif key == Enum.KeyCode.Three then
				local _136 = buffer.create(1)
				buffer.writeu8(_136, 0, 2)
				remote_hold:FireServer(_136)
			elseif key == Enum.KeyCode.Four then
				local _137 = buffer.create(1)
				buffer.writeu8(_137, 0, 3)
				remote_hold:FireServer(_137)
			end
		end, true))
	end

	_63()
end

return nil
