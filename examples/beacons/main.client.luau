--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 1949 457 1959 803 1974 0 1976 576 1984 826 1996 863 2008 15 2009 22 2010 23 2011 22 2012 24 2013 22 2014 25 2015 22 2016 26 2017 22 2018 15 2021 31 2022 32 2023 31 2024 33 2025 31 2026 34 2027 31 2028 35 2029 31 2030 15 2033 40 2034 41 2035 40 2036 42 2037 40 2038 43 2039 40 2040 44 2041 40 2042 15 2045 49 2046 15 2048 53 2049 60 2050 61 2051 60 2052 62 2053 60 2054 63 2055 60 2056 64 2057 60 2058 53 2061 79 2062 80 2063 79 2064 81 2065 79 2066 82 2067 79 2068 83 2069 79 2070 53 2073 88 2074 53 2076 162 2077 163 2078 162 2080 166 2081 167 2082 166 2084 234 2085 235 2088 234 2090 389 2091 390 2092 391 2093 392 2094 393 2095 394 2096 395 2097 396 2098 398 2100 400 2101 401 2102 402 2103 401 2104 403 2105 401 2106 400 2108 407 2109 408 2110 407 2112 412 2113 413 2114 414 2115 413 2116 415 2117 413 2118 416 2119 413 2120 417 2121 413 2122 412 2124 421 2125 422 2126 423 2127 422 2128 424 2129 422 2130 425 2131 422 2132 426 2133 422 2134 421 2136 511 2137 512 2138 513 2139 514 2143 518 2144 514 2146 521 2147 522 2163 521 2165 525 2166 526 2168 528 2169 529 2170 530 2174 534 2175 530 2177 724 2178 725 2180 727 2181 728 2183 729 2184 730 2186 732 2187 733 2188 734 2194 727 2195 910 2206 911 2217 932 2219 934 2220 935 2222 937 2225 938 2229 941 2230 942 2252 934 2256 1313 2257 1314 2259 1316 2264 1317 2272 1318 2273 1319 2274 1320 2275 1321 2276 1322 2277 1323 2278 1324 2279 1325 2280 1326 2281 1327 2282 1328 2283 1329 2284 1332 2286 1333 2290 1316 2292 1337 2297 1338 2304 1339 2307 1340 2308 1341 2311 1344 2314 1345 2316 1347 2320 1351 2338 1337 2340 1355 2341 1356 2342 1357 2343 1358 2344 1359 2345 1360 2346 1361 2347 1362 2348 1363 2349 1364 2350 1365 2351 1366 2353 1369 2354 1370 2358 1374 2359 1375 2360 1376 2361 1377 2367 1378 2369 1379 2374 1394 2375 1395 2376 1396 2377 1397 2378 1398 2379 1399 2380 1400 2381 1401 2382 1402 2383 1403 2384 1404 2385 1405 2387 1408 2388 1409 2392 1394 2393 1639 2404 1640 2415 1641 2426 1841 2428 1843 2429 1844 2430 1843 2432 1848 2433 1849 2439 1850 2440 1849 2442 1853 2443 1854 2449 1855 2450 1854 2452 1858 2453 1859 2454 1860 2455 1861 2457 1862 2467 1863 2468 1864 2474 1866 2477 1867 2492 1868 2493 1869 2494 1870 2495 1871 2496 1872 2497 1873 2498 1874 2499 1866 2502 1877 2504 1878 2505 1879 2506 1880 2507 1881 2508 1882 2509 1883 2510 1884 2511 1877 2514 1887 2516 1888 2526 1889 2531 1890 2532 1891 2533 1892 2534 1893 2535 1894 2537 1895 2538 1896 2545 1887 2547 1899 2548 1900 2553 1903 2555 1904 2560 1905 2561 1906 2563 1907 2568 1908 2569 1909 2570 1910 2572 1911 2573 1912 2580 1903 2582 1915 2583 1916 2589 1859 2590 1916 2592 1921 2593 1922 2594 1924 2595 1925 2596 1926 2598 1927 2608 1928 2609 1929 2615 1931 2617 1932 2618 1933 2619 1934 2620 1935 2621 1936 2622 1937 2623 1938 2624 1939 2625 1931 2628 1942 2630 1943 2631 1944 2632 1945 2633 1946 2634 1947 2635 1948 2636 1949 2637 1942 2640 1952 2642 1953 2653 1954 2654 1955 2656 1956 2665 1957 2666 1958 2667 1959 2669 1960 2670 1961 2677 1952 2679 1964 2680 1965 2686 1924 2687 1965 2689 1970 2691 1971 2692 1972 2698 1974 2703 1975 2705 1976 2714 1977 2715 1978 2716 1979 2717 1980 2718 1981 2719 1982 2721 1983 2722 1984 2729 1975 2731 1987 2732 1988 2736 1991 2738 1992 2743 1993 2744 1994 2745 1995 2746 1996 2748 1997 2749 1998 2755 2000 2757 2001 2758 2002 2759 2003 2760 2004 2761 2000 2764 2007 2771 2009 2774 2010 2779 2011 2780 2012 2781 2013 2782 2014 2783 2015 2784 2016 2785 2009 2788 2019 2790 2020 2794 2023 2796 2024 2800 2027 2801 2028 2802 2029 2803 2030 2804 2031 2805 2032 2806 2033 2807 2034 2809 2035 2810 2036 2817 2027 2819 2039 2820 2040 2824 1991 2827 1974 2833 2046 2834 2047 2835 2046 2837 2056 2838 2057 2839 2058 2840 2059 2843 2060 2846 2063 2849 2060 2851 2068 2852 2069 2853 2070 2856 2069 2858 2088 2859 2089 2860 2090 2862 2092 2863 2093 2866 2094 2867 2093 2868 2095 2869 2093 2870 2096 2871 2093 2872 2097 2879 2093 2880 2092 2882 2102 2883 2103 2884 2102 2886 2106 2887 2107 2888 2106 2890 2110 2891 2111 2894 2112 2895 2111 2896 2114 2897 2111 2898 2110 2900 2118 2901 2119 2902 2118 2904 2122 2905 2123 2906 2124 2907 2123 2909 2128 2910 2129 2916 2130 2921 2131 2927 2133 2929 2134 2934 2135 2936 2136 2937 2137 2944 2133 2947 2130 2949 2141 2952 2142 2957 2143 2958 2144 2959 2145 2960 2146 2961 2147 2962 2141 2966 2129 2967 2141 2969 2152 2970 2153 2971 2154 2972 2155 2973 2154 2975 2158 2976 2159 2977 2160 2979 2162 2980 2163 2981 2164 2984 2167 2987 2170 2988 2167 2990 2173 2991 2174 2992 2173 2994 2177 2995 2178 2998 2179 2999 2178 3000 2180 3001 2178 3002 2181 3003 2178 3004 2177 3006 2185 3007 2186 3008 2187 3009 2188 3010 2189 3011 2190 3012 2191 3013 2192 3014 2193 3015 2194 3016 2186 3017 2185 3019 2198 3020 2199 3021 2200 3022 2201 3023 2202 3024 2203 3025 2204 3026 2205 3027 2206 3028 2199 3029 2198 3031 2211 3032 2212 3038 2213 3045 2214 3047 2216 3049 2217 3051 2218 3066 2212 3067 2218 3069 2224 3070 2225 3076 2226 3083 2227 3085 2229 3087 2230 3089 2231 3104 2225 3105 2231 3107 2237 3108 2238 3112 2282 3126 2377 3140 2386 3154 2389 3168 2507 3182 2267 3184 2268 3185 2269 3191 2271 3196 2273 3197 2274 3198 2275 3199 2276 3200 2277 3202 2278 3203 2279 3209 2281 3211 2282 3225 2283 3226 2284 3227 2285 3229 2286 3238 2287 3239 2288 3240 2281 3243 2291 3244 2292 3247 2273 3248 2296 3250 2297 3255 2298 3256 2299 3258 2300 3263 2301 3264 2302 3265 2303 3267 2304 3268 2305 3275 2296 3277 2309 3280 2310 3285 2311 3286 2312 3287 2313 3288 2314 3289 2315 3290 2316 3291 2317 3292 2318 3293 2309 3296 2322 3297 2323 3298 2324 3299 2325 3301 2326 3302 2327 3309 2329 3311 2330 3313 2331 3314 2332 3315 2333 3316 2334 3317 2335 3318 2336 3319 2330 3332 2322 3333 2342 3335 2343 3340 2344 3341 2345 3342 2346 3344 2347 3345 2348 3351 2350 3353 2351 3359 2352 3369 2353 3370 2354 3377 2350 3379 2357 3382 2358 3389 2359 3390 2360 3391 2361 3392 2362 3393 2363 3394 2357 3398 2342 3399 2368 3401 2369 3406 2370 3407 2371 3408 2372 3410 2373 3411 2374 3413 2375 3418 2376 3419 2377 3439 2378 3440 2379 3441 2380 3443 2381 3444 2382 3451 2374 3452 2385 3453 2386 3473 2387 3474 2388 3475 2389 3495 2390 3496 2391 3497 2392 3499 2393 3500 2394 3507 2385 3509 2397 3512 2398 3517 2399 3518 2400 3519 2401 3520 2402 3521 2403 3522 2404 3523 2397 3527 2368 3529 2408 3532 2409 3538 2410 3543 2411 3544 2412 3545 2413 3546 2414 3547 2415 3548 2416 3549 2408 3552 2420 3554 2421 3559 2422 3560 2423 3561 2424 3562 2425 3564 2426 3565 2427 3571 2429 3573 2430 3574 2431 3575 2432 3576 2433 3577 2434 3578 2435 3579 2436 3580 2429 3583 2439 3585 2440 3590 2441 3591 2442 3593 2443 3598 2444 3599 2445 3600 2446 3602 2447 3603 2448 3609 2449 3617 2439 3619 2452 3620 2453 3625 2456 3626 2457 3627 2458 3628 2459 3630 2460 3635 2461 3636 2462 3637 2463 3639 2464 3640 2465 3646 2466 3654 2456 3656 2469 3657 2470 3660 2473 3662 2474 3667 2475 3668 2476 3670 2477 3675 2478 3676 2479 3677 2480 3679 2481 3680 2482 3686 2483 3694 2473 3696 2486 3697 2487 3702 2490 3704 2491 3713 2492 3714 2493 3716 2494 3725 2495 3726 2496 3727 2497 3729 2498 3730 2499 3737 2490 3739 2502 3740 2503 3743 2506 3745 2507 3759 2508 3760 2509 3761 2510 3762 2511 3763 2512 3764 2506 3768 2420 3769 2517 3771 2518 3776 2519 3777 2520 3778 2521 3779 2522 3781 2523 3782 2524 3788 2526 3791 2527 3802 2528 3803 2529 3804 2530 3806 2531 3811 2532 3812 2533 3813 2526 3816 2536 3819 2537 3824 2538 3825 2539 3826 2540 3827 2541 3828 2542 3829 2536 3832 2545 3833 2546 3834 2547 3835 2548 3837 2549 3838 2550 3839 2551 3842 2545 3845 2517 3846 2556 3848 2557 3853 2558 3854 2559 3855 2560 3856 2561 3858 2562 3859 2563 3865 2565 3867 2566 3868 2567 3869 2568 3870 2569 3871 2570 3872 2571 3873 2565 3876 2574 3877 2575 3880 2556 3883 2271 3885 2580 3886 2581 3887 2582 3888 2583 3889 2584 3891 2586 3892 2587 3895 2588 3906 2589 3907 2590 3908 2591 3909 2592 3910 2593 3911 2594 3912 2587 3916 2581 3919 2599 3920 2600 3921 2601 3922 2602 3923 2603 3925 2605 3926 2606 3929 2607 3940 2608 3941 2609 3943 2610 3952 2611 3953 2612 3954 2613 3955 2606 3959 2600 3962 2619 3963 2620 3969 2621 3970 2622 3972 2623 3975 2625 3976 2626 3981 2630 3982 2631 3983 2632 3987 2636 3988 2637 3991 2640 3992 2641 3996 2644 3997 2645 4001 2648 4002 2649 4007 2652 4008 2653 4013 2656 4014 2657 4019 2660 4020 2661 4029 0", {"rules.rivet", 0, "look.rivet", 386, "arena.rivet", 428, "rivet/note.rivet", 723, "rivet/hits.rivet", 737, "fighter.rivet", 798, "combat.rivet", 903, "rivet/round.rivet", 1041, "shots.rivet", 1059, "weapons.rivet", 1382, "round.rivet", 1591, "shop.rivet", 1836, "rivet/time.rivet", 2044, "screen.rivet", 2076, "main.rivet", 2663}, debug.info(1, "l") - 10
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

local function rivet_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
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

local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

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

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0), place = place }
			local outer = rivet_scope
			rivet_scope = r
			make(item, r, place)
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

local rivet_ticking = false
local rivet_tick_gone: { () -> () } = {}

local function rivet_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
	local insts = list[1]
	local n = #insts + 1
	local handle: { number? } = { n }
	insts[n] = instance
	list[2][n] = last
	list[3][n] = handle

	for k = 1, select("#", ...) do
		list[k + 3][n] = (select(k, ...))
	end

	local function stop()
		if rivet_ticking then
			table.insert(rivet_tick_gone, stop)
			return
		end

		local at = handle[1]

		if at ~= nil then
			handle[1] = nil
			local m = #insts

			for _, column in list do
				column[at] = column[m]
				column[m] = nil
			end

			if at ~= m then
				list[3][at][1] = at
			end
		end
	end

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
	return handle
end

local rivet_tick_runs: { () -> () } = {}

local function rivet_tick_end()
	rivet_ticking = false

	if #rivet_tick_gone > 0 then
		local gone = rivet_tick_gone
		rivet_tick_gone = {}

		for _, stop in gone do
			stop()
		end
	end
end

-- A frame that stopped on an error ends its rows first.
@native local function rivet_tick_all(set: RivetSet)
	rivet_tick_end()
	rivet_ticking = true

	for i = 1, #rivet_tick_runs do
		rivet_tick_runs[i]()
	end

	rivet_tick_end()

	if #set.list > 0 then
		rivet_show(set)
	end
end

local rivet_ticks = { { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- red_kills
	rivet_set(), -- blue_kills
	rivet_set(), -- feed
	rivet_set(), -- round
	rivet_set(), -- board
	rivet_set(), -- results
	rivet_set(), -- shop_open
	rivet_set(), -- health
	rivet_set(), -- max_health
	rivet_set(), -- board_open
	rivet_set(), -- Soldier.ability_ready
	rivet_set(), -- Soldier.fire_ready
	rivet_set(), -- Soldier.pick
	rivet_set(), -- Soldier.ready
	rivet_set(), -- Soldier.side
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

game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[36]) rivet_clock = nil if not ok then error(message, 0) end end)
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
local remote_ring = rivet_remotes:WaitForChild("ring")
local remote_fire = rivet_remotes:WaitForChild("fire")
local remote_use_ability = rivet_remotes:WaitForChild("use_ability")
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

local rivet_aim_input = game:GetService("UserInputService")
local rivet_aim_taps = {}

local rivet_aim_dotted = false

local function rivet_aim_through(ray: Ray)
	local params = RaycastParams.new()
	local player = game:GetService("Players").LocalPlayer

	local character = player and player.Character

	if character ~= nil then
		params.FilterDescendantsInstances = { character }
	end

	local found = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)

	if found ~= nil then
		return { at = found.Position, part = found.Instance }
	end

	return { at = ray.Origin + ray.Direction * 1000, part = nil }
end

local function rivet_aim_now()
	local camera = workspace.CurrentCamera

	if rivet_aim_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_aim_input:GetMouseLocation()
		return rivet_aim_through(camera:ViewportPointToRay(mouse.X, mouse.Y))
	end

	local size = camera.ViewportSize
	return rivet_aim_through(camera:ViewportPointToRay(size.X / 2, size.Y / 2))
end

local function rivet_aim_dot()
	if rivet_aim_dotted then
		return
	end

	rivet_aim_dotted = true
	local player = game:GetService("Players").LocalPlayer

	local gui = player and player:WaitForChild("PlayerGui", math.huge)

	if gui == nil then
		return
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "Rivet aim"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true

	screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad

	rivet_aim_input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad
	end)

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1.5
	edge.Color = Color3.new(0, 0, 0)
	edge.Parent = dot
	dot.Parent = screen
	screen.Parent = gui
end

local function rivet_aims(context: InputContext, actions: { [string]: InputAction }, defs: { any })
	local out = {}
	local aims = {}

	local picked = nil

	local function shade()
		for _, a in aims do
			if a.button ~= nil then
				a.button.BackgroundTransparency = if a == (picked or aims[1]) then 0.1 else 0.45
			end
		end
	end

	for _, d in defs do
		local action = actions[d[1]]
		local text, hears, remote = d[2], d[3], d[4]
		local list = {}

		local pressed = {}

		function pressed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		out[d[1]] = pressed
		local tap = Instance.new("InputBinding")
		tap.Name = "Tap"
		tap.Type = Enum.InputBindingType.Scriptable
		tap.Parent = action
		local aim = { action = action, tap = tap }

		table.insert(aims, aim)

		action.Pressed:Connect(function()
			local t = rivet_aim_taps[action]
			rivet_aim_taps[action] = nil

			local where = if t ~= nil and os.clock() - t[2] < 0.5 then t[1] else rivet_aim_now()

			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], where)
				end
			end
		end)

		if remote ~= nil then
			if hears == "presses" then
				pressed:Connect(function(where)
					remote:FireServer(where.at, where.part)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			else
				pressed:Connect(function(where)
					remote:FireServer(true, where.at, where.part)
				end)

				action.Released:Connect(function()
					remote:FireServer(false)
				end)
			end
		end

		if text ~= nil then
			task.spawn(function()
				local holder = {}
				rivet_touch_button(text, holder)

				aim.button = holder.UIButton

				if aim.button ~= nil then
					aim.button.Activated:Connect(function()
						picked = aim
						shade()
					end)

					shade()
				end
			end)
		end
	end

	rivet_aim_input.TouchTapInWorld:Connect(function(position: Vector2, processed: boolean)
		local aim = picked or aims[1]

		if processed or aim == nil or not context.Enabled or not aim.action.Enabled then
			return
		end

		local camera = workspace.CurrentCamera
		rivet_aim_taps[aim.action] = { rivet_aim_through(camera:ScreenPointToRay(position.X, position.Y)), os.clock() }
		aim.tap:Fire(true)
		aim.tap:Fire(false)
	end)

	task.spawn(rivet_aim_dot)
	return out
end

local input_Controls, input_Controls_actions = rivet_input("Controls", {
	{ "fire", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, nil },
	{ "ability", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Ability" },
	{ "shop", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonY } }, "Shop" },
	{ "board", "Bool", { { KeyCode = Enum.KeyCode.Tab }, { KeyCode = Enum.KeyCode.ButtonSelect } }, "Board" },
	{ "blaster", "Bool", { { KeyCode = Enum.KeyCode.One }, { KeyCode = Enum.KeyCode.DPadUp } }, nil },
	{ "scatter", "Bool", { { KeyCode = Enum.KeyCode.Two }, { KeyCode = Enum.KeyCode.DPadRight } }, nil },
	{ "lance", "Bool", { { KeyCode = Enum.KeyCode.Three }, { KeyCode = Enum.KeyCode.DPadDown } }, nil },
	{ "mortar", "Bool", { { KeyCode = Enum.KeyCode.Four }, { KeyCode = Enum.KeyCode.DPadLeft } }, nil },
})

local input_Controls_aims = rivet_aims(input_Controls, input_Controls_actions, {
	{ "fire", nil },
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
	elseif shape.set then
		-- Kept as a map to true. A map to bools an older save kept holds the
		-- keys set to true, and a list holds its items.
		local out = {}

		for k, item in raw do
			local fits, value

			if item == true then
				fits, value = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			elseif item ~= false then
				fits, value = rivet_decode(shape.key, item)
			end

			if fits and value ~= nil then
				out[value] = true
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
	elseif shape.set then
		local out = {}

		for k in v do
			if shape.key == "string" and utf8.len(k) == nil then
				return false, nil
			end

			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = true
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
	elseif shape.map or shape.set then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end

		for k, item in new do
			old[k] = if shape.set then true else rivet_merge(shape.map, old[k], item)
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

local Soldier = rivet_mine("Soldier", function()
	return {pick = nil, ready = false, side = nil, fire_ready = (rivet_clock or workspace:GetServerTimeNow()), ability_ready = (rivet_clock or workspace:GetServerTimeNow())}
end, {
	{"pick", {maybe = {cases = {"Red", "Blue"}}}, nil},
	{"ready", "bool", nil},
	{"side", {maybe = {cases = {"Red", "Blue"}}}, nil},
	{"fire_ready", "number", nil},
	{"ability_ready", "number", nil},
}, rivet_shows[12], rivet_shows[13], rivet_shows[14], rivet_shows[15], rivet_shows[16])

local Fighter = rivet_mine("Fighter", function()
	return {wins = 0, kills = 0, coins = 0, losses = 0, deaths = 0, guns = {[0] = 1}, powers = {[0] = true}, weapon = 0, ability = 0, packs = 0}
end, {
	{"wins", "int", nil},
	{"kills", "int", nil},
	{"coins", "int", nil},
	{"losses", "int", nil},
	{"deaths", "int", nil},
	{"guns", {key = {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, map = "int"}, nil},
	{"powers", {key = {cases = {"Dash", "Shield", "Mend", "Turret"}}, set = true}, nil},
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

@native local function rivet_show_Ability(value: number)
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

@native local function maybe_color(side: number?)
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

@native local function ability_color(ability: number)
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
		feed = rivet_sub_list(feed, feed_len - 4, feed_len)
		rivet_show(rivet_shows[4])
	end

	task.delay(8.1, rivet_thread("`after` at combat.rivet:38", @native function()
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

	task.delay(0.4, rivet_thread("`after` at weapons.rivet:26", function()
		part:Destroy()
	end, true))
end

remote_ring.OnClientEvent:Connect(rivet_thread("remote `ring`", ring, true))
local round: {any} = {stage = 0, ends = (rivet_clock or workspace:GetServerTimeNow()), red_players = 0, blue_players = 0, ready = 0, waiting = 0}

local function synced_round(value: {any})
	round = value
	rivet_show(rivet_shows[5])
end

remote_synced_round.OnClientEvent:Connect(rivet_thread("remote `synced_round`", function(...)
	synced_round(rivet_unpack.synced_round(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[6])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local results: {any} = {winner = nil, best = "", rows = {}}

local function synced_results(value: {any})
	results = value
	rivet_show(rivet_shows[7])
end

remote_synced_results.OnClientEvent:Connect(rivet_thread("remote `synced_results`", function(...)
	synced_results(rivet_unpack.synced_results(...))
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
	local owned: boolean = Fighter.record.powers[ability] ~= nil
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
			_26.Text = rivet_show_Ability(ability)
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

			rivet_follow(toggle, _33, rivet_shows[8])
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
				rivet_show(rivet_shows[8])
			end, true))

			local frame__ = Instance.new("Frame")

			local function _35()
				frame__.Visible = shop_open
			end

			rivet_follow(frame__, _35, rivet_shows[8])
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
					for i: number, weapon: number in Weapon_all() do
						weapon_row(weapon, i).Parent = frame__
					end
				end

				do
					for i: number, ability: number in Ability_all() do
						ability_row(ability, 10 + i).Parent = frame__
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
						local _41 = Instance.new("UICorner")
						_41.CornerRadius = UDim.new(0, 8)
						_41.Parent = pack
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

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _42 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _42 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _42
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _43 = math.floor(math.max(seconds, 0) + 1e-6)
	if _43 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_43)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _44 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _44 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_44 / scale, places)
end

local health: number = 100
local max_health: number = 100
local board_open: boolean = false

@native local function round_text()
	local _45 = round.stage

	if _45 == 0 then
		return "Waiting for players"
	elseif _45 == 1 then
		return "The match starts in " .. clock_to(round.ends, 0)
	elseif _45 == 2 then
		return clock_to(round.ends, 0)
	else
		local side: number? = results.winner

		if side ~= nil then
			return rivet_show_Side(side) .. " wins!"
		else
			return "A draw"
		end
	end
end

@native local function fire_charged()
	return (rivet_clock or workspace:GetServerTimeNow()) >= Soldier.record.fire_ready
end

@native local function ability_charged()
	return (rivet_clock or workspace:GetServerTimeNow()) >= Soldier.record.ability_ready
end

local function side_text()
	local side: number? = Soldier.record.side

	if side ~= nil then
		return "You are " .. rivet_show_Side(side) .. ": break the other beacon"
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
				local _46 = Instance.new("UICorner")
				_46.CornerRadius = UDim.new(0, 7)
				_46.Parent = frame____
			end

			local frame_____ = Instance.new("Frame")

			local function _47()
				frame_____.Size = UDim2.new(beacon_hp(side) / 1000, 0, 1, 0)
			end

			rivet_follow(frame_____, _47, rivet_shows[30], rivet_shows[31], rivet_shows[34])
			frame_____.BackgroundColor3 = side_color(side)

			do
				do
					local _48 = Instance.new("UICorner")
					_48.CornerRadius = UDim.new(0, 7)
					_48.Parent = frame_____
				end
			end

			frame_____.Parent = frame____
		end

		frame____.Parent = frame___

		do
			local _49 = Instance.new("TextLabel")

			local function _50()
				_49.Text = `{rivet_show_Side(side)} {beacon_hp(side)}   {relay_marks(side)}   {kills(side)} kills`
			end

			rivet_follow(_49, _50, rivet_shows[2], rivet_shows[3], rivet_shows[30], rivet_shows[31], rivet_shows[32], rivet_shows[33], rivet_shows[34], rivet_shows[35])
			_49.Position = UDim2.new(0, 0, 0, 17)
			_49.Size = UDim2.new(1, 0, 0, 16)
			_49.BackgroundTransparency = 1
			_49.TextColor3 = LIGHT
			_49.TextScaled = true
			_49.Parent = frame___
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
	return if Soldier.record.pick == side then maybe_color(side) else DARK
end

@native local function lobby_text()
	local _51 = round.stage

	if _51 == 1 then
		return `Starts in {clock_to(round.ends, 0)}   {round.ready} of {round.waiting} ready`
	elseif _51 == 0 then
		return "Waiting for players"
	else
		return "A match is on: you join the next one"
	end
end

local function row_label(row: {any}, order: number)
	local _52 = Instance.new("TextLabel")
	_52.Text = `{row.name}    {row.kills} / {row.deaths}    {row.hurt} hurt    {row.broke} broken`
	_52.Size = UDim2.new(1, 0, 0, 26)
	_52.LayoutOrder = order
	_52.BackgroundColor3 = side_color(row.side)
	_52.BackgroundTransparency = 0.6
	_52.TextColor3 = LIGHT
	_52.TextScaled = true
	_52.TextXAlignment = Enum.TextXAlignment.Left
	return _52
end

local function side_title(side: number)
	local _53 = Instance.new("TextLabel")
	_53.Text = rivet_show_Side(side)
	_53.Size = UDim2.new(1, 0, 0, 28)
	_53.LayoutOrder = 0
	_53.BackgroundTransparency = 1
	_53.TextColor3 = side_color(side)
	_53.TextScaled = true
	_53.Font = Enum.Font.BuilderSansBold
	return _53
end

local function result_list(side: number, x: number)
	local frame______ = Instance.new("Frame")
	frame______.Position = UDim2.new(x, 8, 0, 44)
	frame______.Size = UDim2.new(0.5, -16, 1, -52)
	frame______.BackgroundTransparency = 1

	do
		do
			local _54 = Instance.new("UIListLayout")
			_54.Padding = UDim.new(0, 4)
			_54.SortOrder = Enum.SortOrder.LayoutOrder
			_54.Parent = frame______
		end

		side_title(side).Parent = frame______

		@native local function _55()
			local function _56(row: {any}, _57)
				do
					if row.side == side then
						local _58 = row_label(row, 1)
						_58.Parent = frame______
						rivet_made(_57, _58)
					end
				end
			end

			for _, row: {any} in results.rows do
				rivet_row(row, _56)
			end
		end

		rivet_rows(frame______, _55, true, "flat", rivet_shows[7])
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
			local _59 = Instance.new("UIListLayout")
			_59.Padding = UDim.new(0, 4)
			_59.SortOrder = Enum.SortOrder.LayoutOrder
			_59.Parent = frame_______
		end

		side_title(side).Parent = frame_______

		@native local function _60()
			local function _61(row: {any}, _62)
				do
					if row.side == side then
						local _63 = row_label(row, 1)
						_63.Parent = frame_______
						rivet_made(_62, _63)
					end
				end
			end

			for _, row: {any} in board do
				rivet_row(row, _61)
			end
		end

		rivet_rows(frame_______, _60, true, "flat", rivet_shows[6])
	end

	return frame_______
end

local function feed_text(line: {any})
	local line_fell: {any} = line.fell
	return line_fell.by .. "  [" .. line_fell.with .. "]  " .. line_fell.who
end

table.insert(rivet_tick_runs, @native function()
	local _64 = rivet_ticks[1]
	local _65, _66 = _64[1], _64[2]

	for _67 = #_65, 1, -1 do
		local _68 = round_text()

		if _68 ~= _66[_67] then
			_66[_67] = _68
			_65[_67].Text = _68
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _69 = rivet_ticks[2]
	local _70, _71 = _69[1], _69[2]

	for _72 = #_70, 1, -1 do
		local _73 = if fire_charged() then maybe_color(Soldier.record.side) else GREY

		if _73 ~= _71[_72] then
			_71[_72] = _73
			_70[_72].BackgroundColor3 = _73
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _74 = rivet_ticks[3]
	local _75, _76 = _74[1], _74[2]

	for _77 = #_75, 1, -1 do
		local _78 = if ability_charged() then "Q: " .. rivet_show_Ability(Fighter.record.ability) else "Q: " .. rivet_show_Ability(Fighter.record.ability) .. ", charging"

		if _78 ~= _76[_77] then
			_76[_77] = _78
			_75[_77].Text = _78
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _79 = rivet_ticks[4]
	local _80, _81 = _79[1], _79[2]

	for _82 = #_80, 1, -1 do
		local _83 = if ability_charged() then ability_color(Fighter.record.ability) else GREY

		if _83 ~= _81[_82] then
			_81[_82] = _83
			_80[_82].BackgroundColor3 = _83
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _84 = rivet_ticks[5]
	local _85, _86 = _84[1], _84[2]

	for _87 = #_85, 1, -1 do
		local _88 = lobby_text()

		if _88 ~= _86[_87] then
			_86[_87] = _88
			_85[_87].Text = _88
		end
	end
end)

do
	local function _89()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:193")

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
					local _90 = Instance.new("UICorner")
					_90.CornerRadius = UDim.new(0, 10)
					_90.Parent = frame________
				end

				do
					local _91 = Instance.new("TextLabel")
					local _92 = rivet_tick(rivet_ticks[1], _91, nil)

					local function _93()
						local _94
						_94 = round_text()
						local _95 = _92[1]

						if _95 ~= nil and _94 ~= rivet_ticks[1][2][_95] then
							rivet_ticks[1][2][_95] = _94
							_91.Text = _94
						end
					end

					rivet_follow(_91, _93, rivet_shows[5], rivet_shows[7], rivet_shows[24], rivet_shows[27])
					_91.Position = UDim2.new(0, 12, 0, 6)
					_91.Size = UDim2.new(1, -24, 0, 34)
					_91.BackgroundTransparency = 1

					local function _96()
						if round.stage == 3 then
							_91.TextColor3 = maybe_color(results.winner)
						else
							_91.TextColor3 = LIGHT
						end
					end

					rivet_follow(_91, _96, rivet_shows[5], rivet_shows[7], rivet_shows[27])
					_91.TextScaled = true
					_91.Font = Enum.Font.BuilderSansBold
					_91.Parent = frame________
				end

				beacon_bar(0, 0).Parent = frame________
				beacon_bar(1, 0.5).Parent = frame________
			end

			frame________.Parent = screengui_
			local textlabel = Instance.new("TextLabel")

			local function _97()
				textlabel.Text = side_text()
			end

			rivet_follow(textlabel, _97, rivet_shows[16])
			textlabel.Position = UDim2.new(0.5, -200, 0, 108)
			textlabel.Size = UDim2.new(0, 400, 0, 28)

			local function _98()
				textlabel.BackgroundColor3 = maybe_color(Soldier.record.side)
			end

			rivet_follow(textlabel, _98, rivet_shows[16])
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _99 = Instance.new("UICorner")
					_99.CornerRadius = UDim.new(0, 8)
					_99.Parent = textlabel
				end
			end

			textlabel.Parent = screengui_

			do
				local _100 = Instance.new("TextLabel")

				local function _101()
					_100.Text = `{Fighter.record.coins} coins    {Fighter.record.wins} wins`
				end

				rivet_follow(_100, _101, rivet_shows[18], rivet_shows[22])
				_100.Position = UDim2.new(0, 16, 0, 16)
				_100.Size = UDim2.new(0, 300, 0, 32)
				_100.BackgroundTransparency = 1
				_100.TextColor3 = GOLD
				_100.TextStrokeTransparency = 0.4
				_100.TextScaled = true
				_100.TextXAlignment = Enum.TextXAlignment.Left
				_100.Font = Enum.Font.BuilderSansBold
				_100.Parent = screengui_
			end

			local frame_________ = Instance.new("Frame")
			frame_________.Position = UDim2.new(1, -336, 0, 70)
			frame_________.Size = UDim2.new(0, 320, 0, 160)
			frame_________.BackgroundTransparency = 1

			do
				do
					local _102 = Instance.new("UIListLayout")
					_102.Padding = UDim.new(0, 4)
					_102.SortOrder = Enum.SortOrder.LayoutOrder
					_102.Parent = frame_________
				end

				@native local function _103()
					local function _104(line: {any}, _105)
						do
							local _106 = Instance.new("TextLabel")
							_106.Text = feed_text(line)
							_106.Size = UDim2.new(1, 0, 0, 26)
							_106.BackgroundColor3 = side_color(line.fell.side)
							_106.BackgroundTransparency = 0.35
							_106.TextColor3 = LIGHT
							_106.TextScaled = true
							_106.Parent = frame_________
							rivet_made(_105, _106)
						end
					end

					for _, line: {any} in feed do
						rivet_row(line, _104)
					end
				end

				rivet_rows(frame_________, _103, true, "deep", rivet_shows[4])
			end

			frame_________.Parent = screengui_
			local frame__________ = Instance.new("Frame")

			local function _107()
				frame__________.Visible = Soldier.record.side ~= nil
			end

			rivet_follow(frame__________, _107, rivet_shows[16])
			frame__________.Position = UDim2.new(0, 16, 1, -60)
			frame__________.Size = UDim2.new(0, 260, 0, 40)
			frame__________.BackgroundColor3 = PANEL

			do
				do
					local _108 = Instance.new("UICorner")
					_108.CornerRadius = UDim.new(0, 8)
					_108.Parent = frame__________
				end

				local frame___________ = Instance.new("Frame")

				local function _109()
					frame___________.Size = UDim2.new(math.max(0, health / max_health), 0, 1, 0)
				end

				rivet_follow(frame___________, _109, rivet_shows[9], rivet_shows[10])

				local function _110()
					if health > max_health / 3 then
						frame___________.BackgroundColor3 = GREEN
					else
						frame___________.BackgroundColor3 = RED
					end
				end

				rivet_follow(frame___________, _110, rivet_shows[9], rivet_shows[10])

				do
					do
						local _111 = Instance.new("UICorner")
						_111.CornerRadius = UDim.new(0, 8)
						_111.Parent = frame___________
					end
				end

				frame___________.Parent = frame__________

				do
					local _112 = Instance.new("TextLabel")

					local function _113()
						local _114 = math.ceil(health)
						if _114 * 0 ~= 0 then rivet_whole("math.ceil") end
						_112.Text = `{_114}`
					end

					rivet_follow(_112, _113, rivet_shows[9])
					_112.Size = UDim2.new(1, 0, 1, 0)
					_112.BackgroundTransparency = 1
					_112.TextColor3 = LIGHT
					_112.TextScaled = true
					_112.Font = Enum.Font.BuilderSansBold
					_112.Parent = frame__________
				end
			end

			frame__________.Parent = screengui_
			local frame____________ = Instance.new("Frame")

			local function _115()
				frame____________.Visible = Soldier.record.side ~= nil
			end

			rivet_follow(frame____________, _115, rivet_shows[16])
			frame____________.Position = UDim2.new(0.5, -240, 1, -96)
			frame____________.Size = UDim2.new(0, 480, 0, 84)
			frame____________.BackgroundTransparency = 1

			do
				local textlabel_ = Instance.new("TextLabel")

				local function _116()
					textlabel_.Text = weapon_text()
				end

				rivet_follow(textlabel_, _116, rivet_shows[19], rivet_shows[21], rivet_shows[29])
				textlabel_.Size = UDim2.new(0.5, -6, 0, 52)
				local _117 = rivet_tick(rivet_ticks[2], textlabel_, nil)

				local function _118()
					local _119

					if fire_charged() then
						_119 = maybe_color(Soldier.record.side)
					else
						_119 = GREY
					end

					local _120 = _117[1]

					if _120 ~= nil and _119 ~= rivet_ticks[2][2][_120] then
						rivet_ticks[2][2][_120] = _119
						textlabel_.BackgroundColor3 = _119
					end
				end

				rivet_follow(textlabel_, _118, rivet_shows[13], rivet_shows[16])
				textlabel_.TextColor3 = LIGHT
				textlabel_.TextScaled = true
				textlabel_.Font = Enum.Font.BuilderSansBold

				do
					do
						local _121 = Instance.new("UICorner")
						_121.CornerRadius = UDim.new(0, 10)
						_121.Parent = textlabel_
					end
				end

				textlabel_.Parent = frame____________
				local textlabel__ = Instance.new("TextLabel")
				local _122 = rivet_tick(rivet_ticks[3], textlabel__, nil)

				local function _123()
					local _124

					if ability_charged() then
						_124 = "Q: " .. rivet_show_Ability(Fighter.record.ability)
					else
						_124 = "Q: " .. rivet_show_Ability(Fighter.record.ability) .. ", charging"
					end

					local _125 = _122[1]

					if _125 ~= nil and _124 ~= rivet_ticks[3][2][_125] then
						rivet_ticks[3][2][_125] = _124
						textlabel__.Text = _124
					end
				end

				rivet_follow(textlabel__, _123, rivet_shows[12], rivet_shows[17])
				textlabel__.Position = UDim2.new(0.5, 6, 0, 0)
				textlabel__.Size = UDim2.new(0.5, -6, 0, 52)
				local _126 = rivet_tick(rivet_ticks[4], textlabel__, nil)

				local function _127()
					local _128

					if ability_charged() then
						_128 = ability_color(Fighter.record.ability)
					else
						_128 = GREY
					end

					local _129 = _126[1]

					if _129 ~= nil and _128 ~= rivet_ticks[4][2][_129] then
						rivet_ticks[4][2][_129] = _128
						textlabel__.BackgroundColor3 = _128
					end
				end

				rivet_follow(textlabel__, _127, rivet_shows[12], rivet_shows[17])
				textlabel__.TextColor3 = PANEL
				textlabel__.TextScaled = true
				textlabel__.Font = Enum.Font.BuilderSansBold

				do
					do
						local _130 = Instance.new("UICorner")
						_130.CornerRadius = UDim.new(0, 10)
						_130.Parent = textlabel__
					end
				end

				textlabel__.Parent = frame____________

				do
					local _131 = Instance.new("TextLabel")

					local function _132()
						_131.Text = owned_text()
					end

					rivet_follow(_131, _132, rivet_shows[19], rivet_shows[29])
					_131.Position = UDim2.new(0, 0, 0, 58)
					_131.Size = UDim2.new(1, 0, 0, 22)
					_131.BackgroundTransparency = 1
					_131.TextColor3 = LIGHT
					_131.TextStrokeTransparency = 0.5
					_131.TextScaled = true
					_131.Parent = frame____________
				end
			end

			frame____________.Parent = screengui_

			do
				local _133 = Instance.new("TextLabel")

				local function _134()
					_133.Text = note
				end

				rivet_follow(_133, _134, rivet_shows[1])

				local function _135()
					_133.Visible = note ~= ""
				end

				rivet_follow(_133, _135, rivet_shows[1])
				_133.Position = UDim2.new(0.5, -260, 1, -148)
				_133.Size = UDim2.new(0, 520, 0, 36)
				_133.BackgroundColor3 = PANEL
				_133.BackgroundTransparency = 0.2
				_133.TextColor3 = LIGHT
				_133.TextScaled = true
				_133.Parent = screengui_
			end

			local frame_____________ = Instance.new("Frame")

			local function _136()
				frame_____________.Visible = Soldier.record.side == nil and round.stage ~= 3
			end

			rivet_follow(frame_____________, _136, rivet_shows[5], rivet_shows[16], rivet_shows[27])
			frame_____________.Position = UDim2.new(0.5, -230, 0.5, -90)
			frame_____________.Size = UDim2.new(0, 460, 0, 200)
			frame_____________.BackgroundColor3 = PANEL
			frame_____________.BackgroundTransparency = 0.1

			do
				do
					local _137 = Instance.new("UICorner")
					_137.CornerRadius = UDim.new(0, 12)
					_137.Parent = frame_____________
				end

				do
					local _138 = Instance.new("TextLabel")
					_138.Text = "Pick a side"
					_138.Position = UDim2.new(0, 12, 0, 8)
					_138.Size = UDim2.new(1, -24, 0, 30)
					_138.BackgroundTransparency = 1
					_138.TextColor3 = LIGHT
					_138.TextScaled = true
					_138.Font = Enum.Font.BuilderSansBold
					_138.Parent = frame_____________
				end

				local red = Instance.new("TextButton")

				local function _139()
					red.Text = `Red  {round.red_players}`
				end

				rivet_follow(red, _139, rivet_shows[5], rivet_shows[26])
				red.Position = UDim2.new(0, 12, 0, 46)
				red.Size = UDim2.new(0.33, -16, 0, 48)

				local function _140()
					red.BackgroundColor3 = pick_color(0)
				end

				rivet_follow(red, _140, rivet_shows[14])
				red.TextColor3 = LIGHT
				red.TextScaled = true
				red.Font = Enum.Font.BuilderSansBold

				do
					do
						local _141 = Instance.new("UICorner")
						_141.CornerRadius = UDim.new(0, 8)
						_141.Parent = red
					end

					do
						local _142 = Instance.new("UIStroke")
						_142.Color = RED
						_142.Thickness = 2
						_142.Parent = red
					end
				end

				red.Parent = frame_____________

				red.Activated:Connect(rivet_thread("`on` at screen.rivet:376", function()
					local _143 = buffer.create(1)
					buffer.writeu8(_143, 0, 0)
					remote_pick:FireServer(_143)
				end, true))

				local any = Instance.new("TextButton")
				any.Text = "Any"
				any.Position = UDim2.new(0.33, 4, 0, 46)
				any.Size = UDim2.new(0.34, -8, 0, 48)

				local function _144()
					any.BackgroundColor3 = pick_color(nil)
				end

				rivet_follow(any, _144, rivet_shows[14])
				any.TextColor3 = LIGHT
				any.TextScaled = true
				any.Font = Enum.Font.BuilderSansBold

				do
					do
						local _145 = Instance.new("UICorner")
						_145.CornerRadius = UDim.new(0, 8)
						_145.Parent = any
					end

					do
						local _146 = Instance.new("UIStroke")
						_146.Color = GREY
						_146.Thickness = 2
						_146.Parent = any
					end
				end

				any.Parent = frame_____________

				any.Activated:Connect(rivet_thread("`on` at screen.rivet:393", function()
					remote_pick_any:FireServer()
				end, true))

				local blue = Instance.new("TextButton")

				local function _147()
					blue.Text = `Blue  {round.blue_players}`
				end

				rivet_follow(blue, _147, rivet_shows[5], rivet_shows[23])
				blue.Position = UDim2.new(0.67, 4, 0, 46)
				blue.Size = UDim2.new(0.33, -16, 0, 48)

				local function _148()
					blue.BackgroundColor3 = pick_color(1)
				end

				rivet_follow(blue, _148, rivet_shows[14])
				blue.TextColor3 = LIGHT
				blue.TextScaled = true
				blue.Font = Enum.Font.BuilderSansBold

				do
					do
						local _149 = Instance.new("UICorner")
						_149.CornerRadius = UDim.new(0, 8)
						_149.Parent = blue
					end

					do
						local _150 = Instance.new("UIStroke")
						_150.Color = BLUE
						_150.Thickness = 2
						_150.Parent = blue
					end
				end

				blue.Parent = frame_____________

				blue.Activated:Connect(rivet_thread("`on` at screen.rivet:410", function()
					local _151 = buffer.create(1)
					buffer.writeu8(_151, 0, 1)
					remote_pick:FireServer(_151)
				end, true))

				local ready_button = Instance.new("TextButton")

				local function _152()
					if Soldier.record.ready then
						ready_button.Text = "Ready!"
					else
						ready_button.Text = "Ready?"
					end
				end

				rivet_follow(ready_button, _152, rivet_shows[15])
				ready_button.Position = UDim2.new(0, 12, 0, 104)
				ready_button.Size = UDim2.new(1, -24, 0, 44)

				local function _153()
					if Soldier.record.ready then
						ready_button.BackgroundColor3 = GREEN
					else
						ready_button.BackgroundColor3 = GREY
					end
				end

				rivet_follow(ready_button, _153, rivet_shows[15])
				ready_button.TextColor3 = LIGHT
				ready_button.TextScaled = true
				ready_button.Font = Enum.Font.BuilderSansBold

				do
					do
						local _154 = Instance.new("UICorner")
						_154.CornerRadius = UDim.new(0, 8)
						_154.Parent = ready_button
					end
				end

				ready_button.Parent = frame_____________

				ready_button.Activated:Connect(rivet_thread("`on` at screen.rivet:426", function()
					remote_set_ready:FireServer(not Soldier.record.ready)
				end, true))

				do
					local _155 = Instance.new("TextLabel")
					local _156 = rivet_tick(rivet_ticks[5], _155, nil)

					local function _157()
						local _158
						_158 = lobby_text()
						local _159 = _156[1]

						if _159 ~= nil and _158 ~= rivet_ticks[5][2][_159] then
							rivet_ticks[5][2][_159] = _158
							_155.Text = _158
						end
					end

					rivet_follow(_155, _157, rivet_shows[5], rivet_shows[24], rivet_shows[25], rivet_shows[27], rivet_shows[28])
					_155.Position = UDim2.new(0, 12, 0, 156)
					_155.Size = UDim2.new(1, -24, 0, 30)
					_155.BackgroundTransparency = 1
					_155.TextColor3 = GOLD
					_155.TextScaled = true
					_155.Parent = frame_____________
				end
			end

			frame_____________.Parent = screengui_
			local frame______________ = Instance.new("Frame")

			local function _160()
				frame______________.Visible = round.stage == 3
			end

			rivet_follow(frame______________, _160, rivet_shows[5], rivet_shows[27])
			frame______________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame______________.Size = UDim2.new(0, 600, 0, 340)
			frame______________.BackgroundColor3 = PANEL
			frame______________.BackgroundTransparency = 0.05

			do
				do
					local _161 = Instance.new("UICorner")
					_161.CornerRadius = UDim.new(0, 12)
					_161.Parent = frame______________
				end

				do
					local _162 = Instance.new("TextLabel")

					local function _163()
						local side: number? = results.winner

						if side ~= nil then
							_162.Text = rivet_show_Side(side) .. " wins"
						else
							_162.Text = "A draw"
						end
					end

					rivet_follow(_162, _163, rivet_shows[7])
					_162.Position = UDim2.new(0, 12, 0, 8)
					_162.Size = UDim2.new(1, -24, 0, 36)
					_162.BackgroundTransparency = 1

					local function _164()
						_162.TextColor3 = maybe_color(results.winner)
					end

					rivet_follow(_162, _164, rivet_shows[7])
					_162.TextScaled = true
					_162.Font = Enum.Font.BuilderSansBold
					_162.Parent = frame______________
				end

				do
					local _165 = Instance.new("TextLabel")

					local function _166()
						_165.Text = "Best player: " .. results.best
					end

					rivet_follow(_165, _166, rivet_shows[7])
					_165.Position = UDim2.new(0, 12, 0, 46)
					_165.Size = UDim2.new(1, -24, 0, 24)
					_165.BackgroundTransparency = 1
					_165.TextColor3 = GOLD
					_165.TextScaled = true
					_165.Parent = frame______________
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

			local function _167()
				frame________________.Visible = board_open and round.stage ~= 3
			end

			rivet_follow(frame________________, _167, rivet_shows[5], rivet_shows[11], rivet_shows[27])
			frame________________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame________________.Size = UDim2.new(0, 600, 0, 340)
			frame________________.BackgroundColor3 = PANEL
			frame________________.BackgroundTransparency = 0.1

			do
				do
					local _168 = Instance.new("UICorner")
					_168.CornerRadius = UDim.new(0, 12)
					_168.Parent = frame________________
				end

				do
					local _169 = Instance.new("TextLabel")
					_169.Text = "Takedowns / falls, damage to players, damage to beacons and relays"
					_169.Position = UDim2.new(0, 12, 0, 8)
					_169.Size = UDim2.new(1, -24, 0, 24)
					_169.BackgroundTransparency = 1
					_169.TextColor3 = LIGHT
					_169.TextScaled = true
					_169.Parent = frame________________
				end

				board_list(0, 0).Parent = frame________________
				board_list(1, 0.5).Parent = frame________________
			end

			frame________________.Parent = screengui_
		end

		screengui_.Parent = gui

		rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:504", function(beacon_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 200, 0, 44)
			billboardgui.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui.AlwaysOnTop = true

			do
				do
					local _170 = Instance.new("TextLabel")

					local function _171()
						local beacon_hp_: number = rivet_Beacon_hp(beacon_)

						if beacon_hp_ > 0 then
							_170.Text = `{beacon_hp_} / {1000}`
						else
							_170.Text = "broken"
						end
					end

					rivet_follow(_170, _171, rivet_shows[31])
					_170.Size = UDim2.new(1, 0, 1, 0)
					_170.BackgroundTransparency = 1
					_170.TextColor3 = GOLD
					_170.TextStrokeTransparency = 0
					_170.TextScaled = true
					_170.Font = Enum.Font.BuilderSansBold
					_170.Parent = billboardgui
				end
			end

			billboardgui.Parent = beacon_
		end, true))

		rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:523", function(relay_)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 120, 0, 28)
			billboardgui_.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui_.MaxDistance = 150

			do
				do
					local _172 = Instance.new("TextLabel")

					local function _173()
						local relay_hp: number = rivet_Relay_hp(relay_)

						if relay_hp > 0 then
							_172.Text = `relay {relay_hp}`
						else
							_172.Text = "relay down"
						end
					end

					rivet_follow(_172, _173, rivet_shows[33])
					_172.Size = UDim2.new(1, 0, 1, 0)
					_172.BackgroundTransparency = 1

					local function _174()
						if rivet_Relay_hp(relay_) > 0 then
							_172.TextColor3 = side_color(rivet_Relay_side(relay_))
						else
							_172.TextColor3 = GREY
						end
					end

					rivet_follow(_172, _174, rivet_shows[32], rivet_shows[33])
					_172.TextStrokeTransparency = 0.2
					_172.TextScaled = true
					_172.Font = Enum.Font.BuilderSansBold
					_172.Parent = billboardgui_
				end
			end

			billboardgui_.Parent = relay_
		end, true))

		me.CharacterAdded:Connect(rivet_thread("`on` at screen.rivet:543", function(body)
			local character = rivet_wait_kids(body, nil, rivet_kids_Character, "screen.rivet:544")

			if character == nil then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			health = humanoid.Health
			rivet_show(rivet_shows[9])
			max_health = humanoid.MaxHealth
			rivet_show(rivet_shows[10])

			humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:549", function(now: number)
				health = now
				rivet_show(rivet_shows[9])
			end, true))
		end))

		input_Controls_aims.fire:Connect(rivet_thread("`on` at screen.rivet:554", function(aim: {any})
			if Soldier.record.side ~= nil and not shop_open then
				remote_fire:FireServer(aim.at)
			end
		end, true))

		input_Controls_actions.ability.Pressed:Connect(rivet_thread("`on` at screen.rivet:560", function()
			remote_use_ability:FireServer()
		end, true))

		input_Controls_actions.shop.Pressed:Connect(rivet_thread("`on` at screen.rivet:564", function()
			shop_open = not shop_open
			rivet_show(rivet_shows[8])
		end, true))

		input_Controls_actions.board.Pressed:Connect(rivet_thread("`on` at screen.rivet:568", function()
			board_open = not board_open
			rivet_show(rivet_shows[11])
		end, true))

		input_Controls_actions.blaster.Pressed:Connect(rivet_thread("`on` at screen.rivet:572", function()
			local _175 = buffer.create(1)
			buffer.writeu8(_175, 0, 0)
			remote_hold:FireServer(_175)
		end, true))

		input_Controls_actions.scatter.Pressed:Connect(rivet_thread("`on` at screen.rivet:576", function()
			local _176 = buffer.create(1)
			buffer.writeu8(_176, 0, 1)
			remote_hold:FireServer(_176)
		end, true))

		input_Controls_actions.lance.Pressed:Connect(rivet_thread("`on` at screen.rivet:580", function()
			local _177 = buffer.create(1)
			buffer.writeu8(_177, 0, 2)
			remote_hold:FireServer(_177)
		end, true))

		input_Controls_actions.mortar.Pressed:Connect(rivet_thread("`on` at screen.rivet:584", function()
			local _178 = buffer.create(1)
			buffer.writeu8(_178, 0, 3)
			remote_hold:FireServer(_178)
		end, true))
	end

	_89()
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
