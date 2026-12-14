--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 1849 755 1864 41 1865 42 1866 41 1868 45 1869 46 1870 45 1872 49 1873 50 1874 51 1875 50 1876 52 1877 50 1878 49 1880 56 1881 57 1882 58 1883 57 1884 59 1885 57 1886 56 1888 63 1889 64 1890 65 1891 64 1892 66 1893 64 1894 67 1895 64 1896 68 1897 64 1898 63 1900 72 1901 73 1902 74 1903 73 1904 75 1905 73 1906 76 1907 73 1908 77 1909 73 1910 72 1912 95 1913 96 1914 97 1915 96 1916 98 1917 96 1918 99 1919 96 1920 100 1921 96 1922 95 1924 104 1925 105 1926 106 1927 105 1928 107 1929 105 1930 108 1931 105 1932 109 1933 105 1934 104 1936 113 1937 114 1938 115 1939 114 1940 116 1941 114 1942 117 1943 114 1944 118 1945 114 1946 113 1948 124 1949 125 1950 126 1951 127 1954 129 1955 130 1960 133 1961 134 1964 133 1966 138 1967 139 1968 140 1971 143 1974 140 1976 147 1977 148 1978 147 1980 152 1981 153 1982 154 1983 155 1984 156 1989 160 1990 161 1991 160 1993 164 1994 165 1995 164 1997 169 1998 170 1999 171 2001 172 2002 173 2003 174 2004 175 2005 174 2007 185 2008 186 2009 185 2011 199 2012 200 2017 204 2018 205 2019 206 2022 209 2023 210 2024 211 2028 215 2029 211 2031 219 2032 220 2033 221 2036 224 2037 225 2040 228 2041 225 2043 232 2044 233 2045 234 2046 233 2047 235 2048 233 2049 236 2050 233 2051 237 2052 233 2053 232 2055 241 2056 242 2057 243 2058 242 2059 244 2060 242 2061 245 2062 242 2063 246 2064 242 2065 241 2067 250 2068 251 2069 252 2070 251 2071 253 2072 251 2073 254 2074 251 2075 255 2076 251 2077 250 2079 260 2080 261 2083 260 2085 264 2086 265 2087 264 2089 269 2090 270 2091 271 2094 274 2095 275 2098 278 2099 275 2101 281 2102 282 2103 281 2105 292 2106 293 2107 292 2109 296 2110 297 2111 298 2112 297 2114 426 2115 427 2116 428 2117 429 2118 430 2119 431 2120 432 2121 433 2122 434 2123 435 2125 437 2126 438 2127 439 2128 438 2129 440 2130 438 2131 437 2133 444 2134 445 2135 444 2137 449 2138 450 2139 451 2140 450 2141 452 2142 450 2143 453 2144 450 2145 454 2146 450 2147 449 2149 458 2150 459 2151 460 2152 459 2153 461 2154 459 2155 462 2156 459 2157 463 2158 459 2159 458 2161 471 2162 493 2164 495 2165 496 2168 499 2169 500 2170 501 2171 502 2172 503 2173 506 2174 507 2175 508 2176 509 2177 510 2179 513 2180 514 2181 515 2182 514 2183 516 2184 514 2185 513 2187 520 2188 521 2189 520 2191 524 2192 525 2193 524 2195 528 2196 529 2198 531 2199 532 2200 533 2204 537 2205 533 2207 540 2208 541 2209 542 2210 543 2214 547 2215 543 2217 550 2218 551 2234 550 2236 554 2237 555 2239 557 2240 558 2241 559 2245 563 2246 559 2248 567 2249 568 2251 570 2253 571 2254 572 2255 573 2256 574 2257 575 2258 576 2260 577 2265 578 2266 579 2267 580 2268 581 2269 570 2271 584 2273 585 2274 586 2276 587 2281 588 2282 584 2285 592 2286 593 2289 594 2294 595 2296 596 2301 597 2302 593 2304 600 2307 603 2308 604 2309 605 2310 606 2311 607 2312 608 2313 609 2314 610 2315 611 2316 612 2317 613 2318 616 2321 619 2322 620 2323 621 2324 622 2325 623 2326 624 2327 625 2328 626 2329 627 2330 630 2333 633 2334 634 2336 635 2337 636 2338 637 2339 638 2340 639 2341 640 2342 641 2343 642 2344 634 2346 645 2348 646 2349 647 2350 648 2351 649 2352 650 2353 651 2354 652 2355 653 2356 654 2357 645 2359 657 2360 658 2361 659 2364 663 2365 664 2367 666 2369 667 2370 668 2371 669 2372 670 2373 671 2374 672 2375 673 2376 666 2378 676 2379 677 2381 678 2382 679 2383 680 2384 681 2385 682 2386 683 2387 684 2388 677 2391 688 2392 689 2393 691 2394 692 2395 693 2396 694 2397 695 2398 696 2399 697 2401 699 2402 700 2406 701 2408 702 2409 703 2410 704 2411 705 2412 706 2413 707 2414 708 2415 709 2416 701 2420 700 2423 691 2425 714 2427 715 2428 716 2429 717 2430 718 2431 719 2432 720 2433 721 2434 714 2437 726 2438 727 2439 728 2442 731 2443 732 2444 733 2445 734 2449 739 2450 740 2456 741 2459 745 2460 746 2461 747 2462 748 2463 749 2467 786 2468 788 2474 789 2475 791 2478 792 2479 793 2480 794 2483 797 2484 799 2487 800 2488 801 2491 804 2493 805 2495 806 2496 807 2499 810 2500 812 2503 813 2504 814 2507 817 2509 818 2511 819 2513 820 2516 787 2531 823 2532 825 2538 826 2540 828 2541 829 2543 830 2544 831 2547 834 2548 836 2551 837 2552 838 2555 841 2557 842 2559 843 2561 844 2564 824 2579 848 2580 850 2586 852 2587 853 2588 854 2591 857 2595 849 2610 861 2611 863 2613 864 2615 865 2618 868 2619 869 2623 870 2635 871 2648 869 2651 886 2652 887 2653 888 2654 889 2656 891 2657 892 2660 893 2663 896 2664 897 2665 898 2666 897 2668 936 2669 937 2675 938 2676 937 2678 942 2680 944 2681 945 2682 946 2685 950 2686 951 2688 953 2689 954 2690 955 2693 958 2699 960 2700 961 2704 965 2705 961 2707 969 2708 970 2721 971 2722 972 2723 973 2724 975 2727 976 2730 979 2731 980 2734 983 2735 985 2738 986 2742 989 2743 990 2745 991 2748 994 2754 995 2755 996 2756 997 2762 998 2765 999 2767 1000 2770 1003 2771 1004 2772 1005 2775 1008 2776 1009 2777 1011 2780 1012 2783 1015 2786 1018 2787 1019 2788 1020 2791 1023 2792 1024 2793 1026 2796 1027 2799 1030 2800 1031 2801 1032 2804 1035 2807 1039 2808 1040 2809 1041 2810 1042 2811 1043 2812 1044 2815 1084 2816 1085 2817 1086 2818 1087 2819 1088 2821 1090 2822 1091 2823 1092 2824 1093 2829 1098 2830 1099 2831 1101 2832 1112 2835 1115 2836 1116 2837 1115 2839 1119 2840 1120 2841 1119 2843 1124 2844 1125 2845 1126 2846 1127 2850 1129 2851 1130 2852 1131 2853 1132 2855 1134 2856 1135 2861 1140 2862 1141 2863 1142 2865 1144 2866 1145 2871 1150 2872 1151 2873 1152 2875 1154 2876 1155 2881 1160 2882 1161 2883 1162 2886 1165 2906 1166 2908 1168 2909 1169 2914 1174 2915 1175 2916 1176 2918 1178 2919 1179 2922 1182 2925 1191 2926 1192 2927 1193 2928 1194 2932 1196 2933 1197 2934 1198 2935 1199 2938 1202 2939 1203 2943 1207 2944 1208 2945 1209 2946 1210 2949 1213 2950 1214 2954 1218 2955 1219 2956 1220 2957 1221 2960 1224 2961 1225 2965 1229 2966 1230 2967 1231 2970 1234 2990 1236 2991 1237 2992 1238 2993 1239 2996 1242 2998 1244 2999 1245 3000 1246 3003 1249 3008 1255 3009 1256 3010 1257 3011 1258 3014 1259 3015 1260 3017 1262 3018 1263 3020 1265 3024 1269 3041 1271 3042 1272 3043 1273 3046 1276 3047 1277 3048 1278 3052 1282 3053 1283 3054 1282 3056 1286 3057 1287 3058 1288 3061 1291 3063 1293 3064 1294 3065 1295 3069 1389 3070 1390 3072 1392 3073 1393 3076 1396 3077 1397 3080 1398 3083 1401 3084 1402 3085 1403 3086 1402 3088 1406 3089 1407 3092 1451 3093 1453 3094 1454 3097 1457 3103 1458 3109 1459 3122 1460 3123 1461 3129 1462 3130 1463 3131 1464 3133 1466 3134 1467 3137 1470 3139 1472 3140 1473 3143 1476 3145 1477 3146 1478 3148 1480 3149 1481 3150 1482 3153 1485 3158 1486 3162 1452 3175 1499 3176 1501 3177 1502 3180 1505 3186 1506 3192 1507 3205 1508 3207 1510 3208 1511 3211 1514 3212 1515 3214 1517 3215 1518 3218 1521 3219 1522 3221 1524 3222 1525 3224 1526 3226 1527 3228 1528 3232 1500 3241 1532 3242 1533 3243 1534 3244 1535 3247 1539 3248 1540 3249 1542 3250 1543 3251 1544 3252 1545 3253 1546 3254 1547 3255 1548 3256 1549 3257 1550 3258 1551 3259 1552 3260 1553 3262 1556 3269 1558 3270 1559 3274 1564 3275 1565 3276 1566 3277 1567 3280 1570 3286 1572 3287 1573 3288 1574 3292 1578 3295 1582 3296 1583 3297 1584 3298 1586 3299 1587 3300 1588 3301 1589 3302 1590 3303 1591 3304 1592 3306 1594 3307 1595 3309 1596 3310 1597 3311 1598 3312 1599 3313 1600 3314 1601 3315 1602 3316 1603 3317 1595 3321 1586 3322 1607 3324 1609 3325 1610 3327 1612 3328 1613 3329 1614 3330 1615 3336 1616 3337 1617 3340 1620 3344 1625 3345 1626 3346 1627 3348 1629 3349 1630 3350 1631 3353 1634 3373 1635 3375 1637 3376 1638 3377 1639 3381 1643 3382 1639 3384 1646 3385 1647 3386 1648 3390 1728 3391 1729 3393 1731 3394 1732 3395 1733 3398 1741 3399 1743 3400 1744 3403 1747 3404 1748 3407 1742 3422 1751 3423 1753 3424 1754 3427 1757 3428 1758 3431 1752 3440 1761 3441 1763 3442 1764 3445 1767 3446 1768 3449 1762 3462 1771 3463 1772 3464 1773 3466 1775 3467 1776 3469 1778 3470 1779 3471 1780 3475 1784 3476 1780 3478 1787 3479 1788 3481 1790 3482 1791 3483 1792 3487 1796 3488 1792 3490 1799 3491 1800 3492 1799 3494 1812 3495 1813 3496 1812 3498 1818 3499 1819 3501 1821 3502 1822 3508 1823 3509 1825 3512 1835 3513 1825 3515 1838 3516 1839 3517 1840 3519 1842 3520 1843 3522 1845 3523 1846 3524 1847 3528 1851 3529 1847 3531 1855 3532 1856 3534 1858 3535 1859 3536 1860 3537 1861 3538 1862 3539 1863 3540 1864 3544 1868 3545 1869 3546 1870 3547 1871 3548 1872 3549 1873 3551 1875 3552 1876 3558 1877 3564 1878 3565 1879 3568 1881 3569 1882 3573 1884 3577 1887 3578 1895 3582 1899 3583 1900 3584 1901 3585 1902 3586 1903 3587 1904 3588 1905 3589 1906 3590 1907 3591 1908 3592 1909 3596 1911 3597 1912 3600 1915 3601 1916 3602 1917 3603 1918 3608 1921 3609 1922 3610 1923 3611 1924 3612 1925 3613 1926 3614 1927 3615 1928 3616 1929 3619 1932 3620 1933 3621 1934 3622 1935 3624 1937 3625 1938 3628 1941 3629 1942 3631 1944 3632 1945 3633 1946 3635 1948 3636 1949 3639 1952 3641 1954 3642 1955 3646 1959 3647 1960 3652 1967 3654 1969 3655 1970 3656 1971 3657 1972 3659 1974 3660 1975 3661 1976 3664 1979 3665 1980 3666 1981 3671 1986 3672 1987 3673 1988 3676 2757 3678 2759 3679 2760 3682 0", {"rules.rivet", 0, "look.rivet", 423, "arena.rivet", 465, "fighter.rivet", 751, "combat.rivet", 873, "shots.rivet", 1045, "weapons.rivet", 1375, "round.rivet", 1650, "shop.rivet", 1989, "screen.rivet", 2197, "main.rivet", 2753}, debug.info(1, "l") - 12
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

	-- The last remote calls the server heard, for a stop to name: who sent
	-- what, in order. `how` says how to write each value: an Instance by its
	-- place, an enum's case, a string in quotes.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })

	function rivet_heard(player: Player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end

	local function said(v: any, how: string): string
		if v == nil then
			return "nil"
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "e" then
			return `.{v}`
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	local function call_text(call: { any }): string
		local values = {}

		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end

		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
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
		stopped: ((...any) -> ())?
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
				local this = hearing[coroutine.running()]

				if this ~= nil and string.sub(started, 1, 6) == "remote" then
					text ..= `, sent by {call_text(this)}`
				end

				if at > 0 then
					text ..= "\n  the last calls the server heard, oldest first:"
					local now = os.clock()

					for k = 1, 12 do
						local call = heard[(at + k - 1) % 12 + 1]

						if call ~= nil then
							text ..= `\n    {call_text(call)}, {string.format("%.1f", now - call[1])} s before`
						end
					end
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

local rivet_shows = {
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- Fighter.kills
	false,
	rivet_set(), -- Fighter.wins
	false,
	false,
	rivet_set(), -- Beacon.hp
	rivet_set(), -- Relay.side
	rivet_set(), -- Relay.hp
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

rivet_watch_tag("Beacon", "BasePart", "hp", rivet_shows[23])
rivet_watch_tag("Relay", "BasePart", "side", rivet_shows[24])
rivet_watch_tag("Relay", "BasePart", "hp", rivet_shows[25])

local function rivet_Beacon_side(i: Instance): any
	local v = i:GetAttribute("side")

	if v == "Red" or v == "Blue" then
		return v
	end

	return "Red"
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

	if v == "Red" or v == "Blue" then
		return v
	end

	return "Red"
end

local function rivet_Relay_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 300
end

local function rivet_Turret_side(i: Instance): any
	local v = i:GetAttribute("side")

	if v == "Red" or v == "Blue" then
		return v
	end

	return "Red"
end

local function rivet_Turret_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 80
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_buy_weapon = Instance.new("RemoteEvent")
remote_buy_weapon.Name = "buy_weapon"
remote_buy_weapon.Parent = rivet_remotes
local remote_buy_ability = Instance.new("RemoteEvent")
remote_buy_ability.Name = "buy_ability"
remote_buy_ability.Parent = rivet_remotes
local remote_hold = Instance.new("RemoteEvent")
remote_hold.Name = "hold"
remote_hold.Parent = rivet_remotes
local remote_fell = Instance.new("RemoteEvent")
remote_fell.Name = "fell"
remote_fell.Parent = rivet_remotes
local remote_shots_flew = Instance.new("RemoteEvent")
remote_shots_flew.Name = "shots_flew"
remote_shots_flew.Parent = rivet_remotes
local remote_shots_landed = Instance.new("RemoteEvent")
remote_shots_landed.Name = "shots_landed"
remote_shots_landed.Parent = rivet_remotes
local remote_fired = Instance.new("RemoteEvent")
remote_fired.Name = "fired"
remote_fired.Parent = rivet_remotes
local remote_ability_used = Instance.new("RemoteEvent")
remote_ability_used.Name = "ability_used"
remote_ability_used.Parent = rivet_remotes
local remote_ring = Instance.new("RemoteEvent")
remote_ring.Name = "ring"
remote_ring.Parent = rivet_remotes
local remote_fire = Instance.new("RemoteEvent")
remote_fire.Name = "fire"
remote_fire.Parent = rivet_remotes
local remote_use_ability = Instance.new("RemoteEvent")
remote_use_ability.Name = "use_ability"
remote_use_ability.Parent = rivet_remotes
local remote_show_round = Instance.new("RemoteEvent")
remote_show_round.Name = "show_round"
remote_show_round.Parent = rivet_remotes
local remote_show_side = Instance.new("RemoteEvent")
remote_show_side.Name = "show_side"
remote_show_side.Parent = rivet_remotes
local remote_show_lobby = Instance.new("RemoteEvent")
remote_show_lobby.Name = "show_lobby"
remote_show_lobby.Parent = rivet_remotes
local remote_show_board = Instance.new("RemoteEvent")
remote_show_board.Name = "show_board"
remote_show_board.Parent = rivet_remotes
local remote_show_results = Instance.new("RemoteEvent")
remote_show_results.Name = "show_results"
remote_show_results.Parent = rivet_remotes
local remote_show_pick = Instance.new("RemoteEvent")
remote_show_pick.Name = "show_pick"
remote_show_pick.Parent = rivet_remotes
local remote_pick = Instance.new("RemoteEvent")
remote_pick.Name = "pick"
remote_pick.Parent = rivet_remotes
local remote_pick_any = Instance.new("RemoteEvent")
remote_pick_any.Name = "pick_any"
remote_pick_any.Parent = rivet_remotes
local remote_set_ready = Instance.new("RemoteEvent")
remote_set_ready.Name = "set_ready"
remote_set_ready.Parent = rivet_remotes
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

local remote_buy_weapon_limit = rivet_limit(4)
local remote_buy_ability_limit = rivet_limit(4)
local remote_hold_limit = rivet_limit(6)
local remote_fire_limit = rivet_limit(12)
local remote_use_ability_limit = rivet_limit(4)
local remote_pick_limit = rivet_limit(4)
local remote_pick_any_limit = rivet_limit(4)
local remote_set_ready_limit = rivet_limit(4)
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

	local names_Weapon = {"Blaster", "Scatter", "Lance", "Mortar"}
	local names_Ability = {"Dash", "Shield", "Mend", "Turret"}
	local names_Side = {"Red", "Blue"}
	local names_Stage = {"Waiting", "Starting", "Fighting", "Over"}

	function rivet_unpack.buy_weapon(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = names_Weapon[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		return true, a1
	end

	function rivet_unpack.buy_ability(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = names_Ability[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		return true, a1
	end

	function rivet_unpack.hold(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = names_Weapon[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		return true, a1
	end

	function rivet_pack.fell(a1)
		local at = 0
		at = str(at, a1.by)
		at = str(at, a1.who)
		at = str(at, a1.with)

		if at + 1 > room then
			grow(at + 1)
		end

		local c1 = a1.side
		buffer.writeu8(out, at, if c1 == "Red" then 0 else 1)
		at += 1
		return taken(at)
	end

	@native function rivet_pack.shots_flew(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 42 > room then
			grow(at + 8 + n4 * 42)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3.id)
			local c5 = v3.weapon
			buffer.writeu8(out, at, if c5 == "Blaster" then 0 elseif c5 == "Scatter" then 1 elseif c5 == "Lance" then 2 else 3)
			local c6 = v3.side
			buffer.writeu8(out, at + 1, if c6 == "Red" then 0 else 1)
			local p7 = v3.at
			buffer.writef32(out, at + 2, p7.X)
			buffer.writef32(out, at + 6, p7.Y)
			buffer.writef32(out, at + 10, p7.Z)
			local p8 = v3.speed
			buffer.writef32(out, at + 14, p8.X)
			buffer.writef32(out, at + 18, p8.Y)
			buffer.writef32(out, at + 22, p8.Z)
			at += 26
		end

		return taken(at)
	end

	@native function rivet_pack.shots_landed(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 37 > room then
			grow(at + 8 + n4 * 37)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3.id)
			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			buffer.writef64(out, at + 12, v3.blast)
			local c6 = v3.side
			buffer.writeu8(out, at + 20, if c6 == "Red" then 0 else 1)
			at += 21
		end

		return taken(at)
	end

	function rivet_pack.show_round(a1)
		local at = 0
		local c1 = a1.stage
		buffer.writeu8(out, at, if c1 == "Waiting" then 0 elseif c1 == "Starting" then 1 elseif c1 == "Fighting" then 2 else 3)
		at += 1
		at = int(at, a1.seconds)
		at = int(at, a1.red_kills)
		at = int(at, a1.blue_kills)
		at = int(at, a1.red_players)
		at = int(at, a1.blue_players)
		at = int(at, a1.ready)
		at = int(at, a1.waiting)
		return taken(at)
	end

	function rivet_pack.show_side(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, if a1 == "Red" then 0 else 1)
		return out
	end

	@native function rivet_pack.show_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 65 > room then
				grow(at + 65)
			end

			local c5 = v3.side
			buffer.writeu8(out, at, if c5 == "Red" then 0 else 1)
			at += 1
			at = int(at, v3.kills)
			at = int(at, v3.deaths)
			at = int(at, v3.hurt)
			at = int(at, v3.broke)
		end

		return taken(at)
	end

	@native function rivet_pack.show_results(a1)
		local at = 0

		if a1.winner == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			local c1 = a1.winner
			buffer.writeu8(out, at + 1, if c1 == "Red" then 0 else 1)
			at += 2
		end

		at = str(at, a1.best)
		local l2 = a1.rows
		local n5 = #l2

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n5)

		for i3 = 1, n5 do
			local v4 = l2[i3]
			at = str(at, v4.name)

			if at + 65 > room then
				grow(at + 65)
			end

			local c6 = v4.side
			buffer.writeu8(out, at, if c6 == "Red" then 0 else 1)
			at += 1
			at = int(at, v4.kills)
			at = int(at, v4.deaths)
			at = int(at, v4.hurt)
			at = int(at, v4.broke)
		end

		return taken(at)
	end

	function rivet_pack.show_pick(a1, a2)
		local at = 0

		if a1 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			buffer.writeu8(out, at + 1, if a1 == "Red" then 0 else 1)
			at += 2
		end

		buffer.writeu8(out, at, if a2 then 1 else 0)
		at += 1
		return taken(at)
	end

	function rivet_unpack.pick(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = names_Side[buffer.readu8(b, at) + 1]

		if a1 == nil then
			return false
		end

		return true, a1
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
		return type(raw) == "string" and shape.cases[raw] == true, raw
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
			local key = if shape.key == "int" then tonumber(k) else k
			local key_fits = rivet_decode(shape.key, key)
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
		return true, v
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

			out[tostring(k)] = value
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

local Fighter = rivet_saved("Fighter", function()
	return {coins = 0, wins = 0, losses = 0, kills = 0, deaths = 0, guns = {["Blaster"] = 1}, powers = {["Dash"] = true}, weapon = "Blaster", ability = "Dash", packs = 0}
end, {
	{"coins", "int", nil},
	{"wins", "int", nil},
	{"losses", "int", nil},
	{"kills", "int", nil},
	{"deaths", "int", nil},
	{"guns", {key = {cases = {Blaster = true, Scatter = true, Lance = true, Mortar = true}}, map = "int"}, nil},
	{"powers", {key = {cases = {Dash = true, Shield = true, Mend = true, Turret = true}}, map = "bool"}, nil},
	{"weapon", {cases = {Blaster = true, Scatter = true, Lance = true, Mortar = true}}, nil},
	{"ability", {cases = {Dash = true, Shield = true, Mend = true, Turret = true}}, nil},
	{"packs", "int", nil},
}, rivet_dirty)

local function weapons()
	return {"Blaster", "Scatter", "Lance", "Mortar"}
end

local function abilities()
	return {"Dash", "Shield", "Mend", "Turret"}
end

@native local function other(side: string)
	if side == "Red" then
		return "Blue"
	else
		return "Red"
	end
end

@native local function side_name(side: string)
	if side == "Red" then
		return "Red"
	else
		return "Blue"
	end
end

@native local function weapon_name(weapon: string)
	if weapon == "Blaster" then
		return "Blaster"
	elseif weapon == "Scatter" then
		return "Scatter"
	elseif weapon == "Lance" then
		return "Lance"
	else
		return "Mortar"
	end
end

local function ability_name(ability: string)
	if ability == "Dash" then
		return "Dash"
	elseif ability == "Shield" then
		return "Shield"
	elseif ability == "Mend" then
		return "Mend"
	else
		return "Turret"
	end
end

@native local function gun(weapon: string)
	if weapon == "Blaster" then
		return {damage = 14, speed = 110, reach = 180, wait = 0.35, pellets = 1, spread = 0, splash = 0, drops = false, pierces = false, walls = 1}
	elseif weapon == "Scatter" then
		return {damage = 8, speed = 140, reach = 70, wait = 0.9, pellets = 6, spread = 4, splash = 0, drops = false, pierces = false, walls = 1}
	elseif weapon == "Lance" then
		return {damage = 40, speed = 420, reach = 320, wait = 1.4, pierces = true, pellets = 1, spread = 0, splash = 0, drops = false, walls = 1}
	else
		return {damage = 50, speed = 75, reach = 260, wait = 2.2, splash = 12, drops = true, walls = 1.5, pellets = 1, spread = 0, pierces = false}
	end
end

local function weapon_says(weapon: string)
	if weapon == "Blaster" then
		return "Steady orbs. Good at any range."
	elseif weapon == "Scatter" then
		return "Six pellets at once. Deadly up close."
	elseif weapon == "Lance" then
		return "A fast bolt through everyone in its way."
	else
		return "A shell that lands where you aim. Breaks beacons."
	end
end

local function ability_says(ability: string)
	if ability == "Dash" then
		return "A quick jump the way you face."
	elseif ability == "Shield" then
		return "A bubble that stops enemy shots for 4 s."
	elseif ability == "Mend" then
		return "Heals you and your side near you."
	else
		return "A turret that fires at enemies for 12 s."
	end
end

local function damage(weapon: string, level: number, flown: number)
	local g: {any} = gun(weapon)
	local full: number = g.damage * (1 + (level - 1) * 0.12)
	local g_reach: number = g.reach
	local near: number = g_reach / 3

	if g.drops or flown <= near then
		local _1 = math.round(full)
		if _1 * 0 ~= 0 then rivet_whole("math.round") end
		return _1
	end

	local past: number = math.min(1, (flown - near) / (g_reach - near))
	local _2 = math.round(full * (1 - past / 2))
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	return _2
end

@native local function blast(full: number, d: number, radius: number)
	if d > radius then
		return 0
	end

	local _3 = math.round(full * (1 - d / radius / 2))
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	return _3
end

local function beacon_damage(damage_: number, relays: number)
	return if relays > 0 then damage_ // 2 else damage_
end

@native local function pellet(aim: vector, i: number, pellets: number, spread: number)
	local turn: number = math.rad((i - (pellets + 1) / 2) * spread)
	local c: number = math.cos(turn)
	local s: number = math.sin(turn)
	local aim_X: number = aim.X
	local aim_Z: number = aim.Z
	return Vector3.new(aim_X * c - aim_Z * s, aim.Y, aim_X * s + aim_Z * c)
end

@native local function fly(at: vector, speed: vector, dt: number)
	return at + speed * dt
end

@native local function fall(speed: vector, dt: number, drops: boolean)
	return if drops then speed - Vector3.new(0, 60 * dt, 0) else speed
end

local function lob(from: vector, to: vector, across: number, reach: number)
	local flat: vector = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local flat_Magnitude: number = vector.magnitude(flat)
	local far: number = math.clamp(flat_Magnitude, 4, reach * 0.6)
	local way: vector = if flat_Magnitude > 0.01 then vector.normalize(flat) else Vector3.new(1, 0, 0)
	local t: number = far / across
	local up: number = 60 * t / 2 + (to.Y - from.Y) / t
	return way * across + Vector3.new(0, up, 0)
end

local function covers()
	return {{at = Vector3.new(-24, 3, -40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(24, 3, -40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(-24, 3, 40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(24, 3, 40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(0, 4, 0), size = Vector3.new(6, 8, 24)}, {at = Vector3.new(-60, 3, 0), size = Vector3.new(14, 6, 4)}, {at = Vector3.new(60, 3, 0), size = Vector3.new(14, 6, 4)}, {at = Vector3.new(-80, 5, -55), size = Vector3.new(12, 10, 12)}, {at = Vector3.new(80, 5, 55), size = Vector3.new(12, 10, 12)}}
end

@native local function inside(at: vector, box: {any})
	local box_at: vector = box.at
	local box_size: vector = box.size
	return math.abs(at.X - box_at.X) <= box_size.X / 2 and math.abs(at.Y - box_at.Y) <= box_size.Y / 2 and math.abs(at.Z - box_at.Z) <= box_size.Z / 2
end

@native local function blocked(at: vector, boxes: {any})
	if at.Y < 0 then
		return true
	end

	for _, box: {any} in boxes do
		if inside(at, box) then
			return true
		end
	end

	return false
end

@native local function pick_side(wants: string?, red: number, blue: number)
	if wants == "Red" and red <= blue then
		return "Red"
	end

	if wants == "Blue" and blue <= red then
		return "Blue"
	end

	return if blue < red then "Blue" else "Red"
end

local function cooldown(ability: string)
	if ability == "Dash" then
		return 4
	elseif ability == "Shield" then
		return 14
	elseif ability == "Mend" then
		return 12
	else
		return 20
	end
end

local function weapon_price(weapon: string)
	if weapon == "Blaster" then
		return 0
	elseif weapon == "Scatter" then
		return 60
	elseif weapon == "Lance" then
		return 120
	else
		return 200
	end
end

local function ability_price(ability: string)
	if ability == "Dash" then
		return 0
	elseif ability == "Shield" then
		return 80
	elseif ability == "Mend" then
		return 80
	else
		return 150
	end
end

local function upgrade_price(level: number)
	local _4 = math.round(30 * 2 ^ (level - 2))
	if _4 * 0 ~= 0 then rivet_whole("math.round") end
	return _4
end

local function over(red: number, blue: number, seconds_left: number)
	return red <= 0 or blue <= 0 or seconds_left <= 0
end

local function winner(red: number, blue: number, red_kills: number, blue_kills: number)
	if red ~= blue then
		return if red > blue then "Red" else "Blue"
	end

	if red_kills ~= blue_kills then
		return if red_kills > blue_kills then "Red" else "Blue"
	end

	return nil
end

@native local function reward(won: boolean, draw: boolean)
	return if won then 40 else if draw then 20 else 10
end

@native local function score(kills_: number, deaths: number, hurt_: number, broke: number)
	return kills_ * 100 + hurt_ + broke - deaths * 25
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
local SLATE: Color3 = Color3.fromRGB(70, 74, 86)
local ROBUX: Color3 = Color3.fromRGB(0, 176, 111)

@native local function side_color(side: string)
	if side == "Red" then
		return RED
	else
		return BLUE
	end
end

local function maybe_color(side: string?)
	return if side ~= nil then side_color(side) else GREY
end

@native local function shot_size(weapon: string)
	if weapon == "Blaster" then
		return 1.6
	elseif weapon == "Scatter" then
		return 0.8
	elseif weapon == "Lance" then
		return 1
	else
		return 2.4
	end
end

local function ability_color(ability: string)
	if ability == "Dash" then
		return GOLD
	elseif ability == "Shield" then
		return Color3.fromRGB(120, 200, 255)
	elseif ability == "Mend" then
		return GREEN
	else
		return Color3.fromRGB(200, 150, 255)
	end
end

local LOBBY: vector = Vector3.new(0, 160, 0)
local sides: {any} = {}

Players.PlayerRemoving:Connect(rivet_thread("`on` at arena.rivet:30", function(player)
	sides[player] = nil
end, true))

local red_team = Instance.new("Team")
red_team.Name = "Red"
red_team.TeamColor = BrickColor.Red()
red_team.AutoAssignable = false
red_team.Parent = Teams
local blue_team = Instance.new("Team")
blue_team.Name = "Blue"
blue_team.TeamColor = BrickColor.Blue()
blue_team.AutoAssignable = false
blue_team.Parent = Teams

@native local function team_of(side: string)
	if side == "Red" then
		return red_team
	else
		return blue_team
	end
end

local function base_x(side: string)
	return if side == "Red" then -130 else 130
end

@native local function spawn_at(side: string)
	return Vector3.new(base_x(side) * 0.88, 4, 0)
end

@native local function count(side: string)
	local n: number = 0

	for _, player in Players:GetPlayers() do
		if sides[player] == side then
			n += 1
		end
	end

	return n
end

@native local function beacon_of(side: string)
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == side then
			return beacon_
		end
	end

	return nil
end

local function beacon_hp(side: string)
	local _6
	local it = beacon_of(side)

	if it ~= nil then
		_6 = rivet_Beacon_hp(it)
	else
		_6 = nil
	end

	local _5 = _6

	if _5 == nil then
		_5 = 0
	end

	return _5
end

@native local function relays_up(side: string)
	local n: number = 0

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == side and rivet_Relay_hp(relay_) > 0 then
			n += 1
		end
	end

	return n
end

rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:102", function(beacon_)
	local color: Color3 = side_color(rivet_Beacon_side(beacon_))

	do
		local _7 = Instance.new("Part")
		_7.Name = "Core"
		_7.Shape = Enum.PartType.Ball
		_7.Size = beacon_.Size * 0.7
		_7.CFrame = beacon_.CFrame
		_7.Color = color
		_7.Material = Enum.Material.Neon

		local function _8()
			return if rivet_Beacon_hp(beacon_) > 0 then 0 else 1
		end

		rivet_follow(_7, "Transparency", _8, rivet_shows[23])
		_7.Anchored = true
		_7.CanCollide = false
		_7.CanQuery = false
		_7.Parent = beacon_
	end

	do
		local _9 = Instance.new("PointLight")
		_9.Color = color
		_9.Range = 32

		local function _10()
			return if rivet_Beacon_hp(beacon_) > 0 then 3 else 0
		end

		rivet_follow(_9, "Brightness", _10, rivet_shows[23])
		_9.Parent = beacon_
	end
end, true))

rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:127", function(relay_)
	do
		local _11 = Instance.new("PointLight")

		local function _12()
			return side_color(rivet_Relay_side(relay_))
		end

		rivet_follow(_11, "Color", _12, rivet_shows[24])
		_11.Range = 16

		local function _13()
			return if rivet_Relay_hp(relay_) > 0 then 2 else 0
		end

		rivet_follow(_11, "Brightness", _13, rivet_shows[25])
		_11.Parent = relay_
	end

	relay_.Transparency = 0.1
end, true))

local function beacon(side: string)
	local part = Instance.new("Part")
	part.Name = `{side_name(side)}Beacon`
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(11, 11, 11)
	part.CFrame = CFrame.new(Vector3.new(base_x(side) * 1.07, 8, 0))
	part.Color = side_color(side)
	part.Material = Enum.Material.Glass
	part.Transparency = 0.5
	part.Anchored = true
	part.Parent = workspace
	rivet_tag(part, "Beacon", "side", side, "hp", 1000)
end

local function relay(side: string, z: number)
	local part = Instance.new("Part")
	part.Name = `{side_name(side)}Relay`
	part.Size = Vector3.new(3, 9, 3)
	part.CFrame = CFrame.new(Vector3.new(base_x(side) * 0.8, 4.5, z))
	part.Color = side_color(side)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.Parent = workspace
	rivet_tag(part, "Relay", "side", side, "hp", 300)
end

local function base(side: string)
	do
		local _14 = Instance.new("Part")
		_14.Name = "Base"
		_14.Size = Vector3.new(50, 1, 90)
		_14.CFrame = CFrame.new(Vector3.new(base_x(side) * 0.96, 0.6, 0))
		_14.Color = side_color(side)
		_14.Material = Enum.Material.Glass
		_14.Transparency = 0.4
		_14.Anchored = true
		_14.Parent = workspace
	end

	do
		local _15 = Instance.new("SpawnLocation")
		_15.Name = `{side_name(side)}Spawn`
		_15.Size = Vector3.new(10, 1, 10)
		_15.CFrame = CFrame.new(spawn_at(side) - Vector3.new(0, 3, 0))
		_15.TeamColor = team_of(side).TeamColor
		_15.Neutral = false
		_15.AllowTeamChangeOnTouch = false
		_15.Duration = 3
		_15.Anchored = true
		_15.Parent = workspace
	end

	beacon(side)
	relay(side, -36)
	relay(side, 36)
end

@native local function build_arena()
	Players.RespawnTime = 5

	do
		local _16 = Instance.new("Part")
		_16.Name = "Field"
		_16.Size = Vector3.new(320, 2, 170)
		_16.CFrame = CFrame.new(Vector3.new(0, -1, 0))
		_16.Color = Color3.fromRGB(64, 92, 70)
		_16.Material = Enum.Material.Grass
		_16.Anchored = true
		_16.Parent = workspace
	end

	for _, box: {any} in covers() do
		do
			local _17 = Instance.new("Part")
			_17.Name = "Cover"
			_17.Size = box.size
			_17.CFrame = CFrame.new(box.at)
			_17.Color = SLATE
			_17.Material = Enum.Material.Concrete
			_17.Anchored = true
			_17.Parent = workspace
		end
	end

	base("Red")
	base("Blue")
	local part_ = Instance.new("Part")
	part_.Name = "Lobby"
	part_.Size = Vector3.new(60, 2, 60)
	part_.CFrame = CFrame.new(LOBBY - Vector3.new(0, 1, 0))
	part_.Color = SLATE
	part_.Material = Enum.Material.Marble
	part_.Anchored = true

	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Top

		do
			do
				local _18 = Instance.new("TextLabel")
				_18.Text = "BEACONS"
				_18.Size = UDim2.new(1, 0, 0.3, 0)
				_18.Position = UDim2.new(0, 0, 0.35, 0)
				_18.BackgroundTransparency = 1
				_18.TextColor3 = GOLD
				_18.TextTransparency = 0.6
				_18.TextScaled = true
				_18.Font = Enum.Font.BuilderSansBold
				_18.Parent = surfacegui
			end
		end

		surfacegui.Parent = part_
	end

	part_.Parent = workspace

	do
		local _19 = Instance.new("SpawnLocation")
		_19.Name = "LobbySpawn"
		_19.Size = Vector3.new(12, 1, 12)
		_19.CFrame = CFrame.new(LOBBY + Vector3.new(0, 0.5, 0))
		_19.Color = LIGHT
		_19.Neutral = true
		_19.Anchored = true
		_19.Parent = workspace
	end
end

@native local function mend_field()
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		beacon_:SetAttribute("hp", 1000)
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		relay_:SetAttribute("hp", 300)
		relay_.Transparency = 0.1
		relay_.CanCollide = true
	end
end

@native local function send_to(player, at: vector)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return
	end

	character:PivotTo(CFrame.new(at))
end

@native local function back_to_lobby()
	for _, player in Players:GetPlayers() do
		sides[player] = nil
		player.Team = nil
		send_to(player, LOBBY + Vector3.new(math.random(-12, 12), 4, math.random(-12, 12)))
	end
end

local function buy_weapon(player, weapon: string)
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local name: string = weapon_name(weapon)
	local level: number? = fighter.guns[weapon]

	if level ~= nil then
		if level >= 5 then
			remote_tell:FireClient(player, `Your {name} is at its best`)
			return
		end

		local cost: number = upgrade_price(level + 1)
		local fighter_coins: number = fighter.coins

		if fighter_coins < cost then
			remote_tell:FireClient(player, `{name} {level + 1}: {cost} coins, and you have {fighter_coins}`)
			return
		end

		fighter.coins -= cost
		rivet_dirty(Fighter, fighter)
		fighter.guns[weapon] = level + 1
		rivet_dirty(Fighter, fighter)
		remote_tell:FireClient(player, `{name} {level + 1}: every shot hits harder`)
		return
	end

	local cost: number = weapon_price(weapon)
	local fighter_coins_: number = fighter.coins

	if fighter_coins_ < cost then
		remote_tell:FireClient(player, `The {name}: {cost} coins, and you have {fighter_coins_}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.guns[weapon] = 1
	rivet_dirty(Fighter, fighter)
	fighter.weapon = weapon
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `The {name} is yours, and in your hands`)
end

remote_buy_weapon.OnServerEvent:Connect(rivet_thread("remote `buy_weapon`", function(player, ...)
	if not remote_buy_weapon_limit(player) then
		return
	end

	local rivet_ok, weapon = rivet_unpack.buy_weapon(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "buy_weapon", "e", weapon)
	buy_weapon(player, weapon)
end, true))

local function buy_ability(player, ability: string)
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local name: string = ability_name(ability)

	if fighter.powers[ability] == true then
		fighter.ability = ability
		rivet_dirty(Fighter, fighter)
		remote_tell:FireClient(player, `{name} is ready on Q`)
		return
	end

	local cost: number = ability_price(ability)
	local fighter_coins__: number = fighter.coins

	if fighter_coins__ < cost then
		remote_tell:FireClient(player, `{name}: {cost} coins, and you have {fighter_coins__}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.powers[ability] = true
	rivet_dirty(Fighter, fighter)
	fighter.ability = ability
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `{name} is yours, ready on Q`)
end

remote_buy_ability.OnServerEvent:Connect(rivet_thread("remote `buy_ability`", function(player, ...)
	if not remote_buy_ability_limit(player) then
		return
	end

	local rivet_ok, ability = rivet_unpack.buy_ability(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "buy_ability", "e", ability)
	buy_ability(player, ability)
end, true))

local function hold(player, weapon: string)
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	if fighter.guns[weapon] == nil then
		remote_tell:FireClient(player, `Buy the {weapon_name(weapon)} in the shop (B) first`)
		return
	end

	fighter.weapon = weapon
	rivet_dirty(Fighter, fighter)
end

remote_hold.OnServerEvent:Connect(rivet_thread("remote `hold`", function(player, ...)
	if not remote_hold_limit(player) then
		return
	end

	local rivet_ok, weapon = rivet_unpack.hold(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "hold", "e", weapon)
	hold(player, weapon)
end, true))

local function coin_pack(player, fighter: {any})
	fighter.coins += 250
	rivet_dirty(Fighter, fighter)
	fighter.packs += 1
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `Thank you! +{250} coins`)
end

Fighter.loaded:Connect(rivet_thread("`on` at fighter.rivet:117", function(player, fighter: {any})
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	do
		do
			local _20 = Instance.new("IntValue")
			_20.Name = "Wins"

			local function _21()
				return fighter.wins
			end

			rivet_follow(_20, "Value", _21, rivet_shows[20])
			_20.Parent = folder
		end

		do
			local _22 = Instance.new("IntValue")
			_22.Name = "Kills"

			local function _23()
				return fighter.kills
			end

			rivet_follow(_22, "Value", _23, rivet_shows[18])
			_22.Parent = folder
		end
	end

	folder.Parent = player
end, true))

local tallies: {any} = {}
local red_kills: number = 0
local blue_kills: number = 0
local board_changed: boolean = false

@native local function tally_of(player)
	local t: {any}? = tallies[player]

	if t ~= nil then
		return t
	end

	local t: {any} = {kills = 0, deaths = 0, hurt = 0, broke = 0}
	tallies[player] = t
	return t
end

@native local function body_of(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return nil
	end

	return if rivet_child_sure(body, "Humanoid").Health > 0 then body else nil
end

local shields: {any} = {}

Players.PlayerRemoving:Connect(rivet_thread("`on` at combat.rivet:71", function(player)
	tallies[player] = nil
	shields[player] = nil
end, true))

@native local function shielded(at: vector, side: string)
	local now: number = os.clock()

	for _, player in Players:GetPlayers() do
		if sides[player] ~= other(side) or (shields[player] or 0) < now then
			continue
		end

		local body = body_of(player)

		if body == nil then
			continue
		end

		if vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at) < 8 then
			return true
		end
	end

	return false
end

@native local function hurt(player, damage_: number, by, with_: string, side: string)
	local humanoid
	local it_ = body_of(player)

	if it_ ~= nil then
		humanoid = rivet_child_sure(it_, "Humanoid")
	else
		humanoid = nil
	end

	if humanoid == nil then
		return
	end

	local fell_now: boolean = humanoid.Health - damage_ <= 0
	humanoid:TakeDamage(damage_)
	board_changed = true
	local taker = by

	if taker ~= nil then
		tally_of(taker).hurt += damage_
	end

	if not fell_now then
		return
	end

	tally_of(player).deaths += 1
	local lost: {any}? = Fighter.saves[player]

	if lost ~= nil then
		lost.deaths += 1
		rivet_dirty(Fighter, lost)
	end

	if side == "Red" then
		red_kills += 1
	else
		blue_kills += 1
	end

	local taker = by

	if taker == nil then
		return
	end

	tally_of(taker).kills += 1
	remote_fell:FireAllClients(rivet_pack.fell({by = taker.DisplayName, who = player.DisplayName, with = with_, side = side}))
	local fighter: {any} = Fighter.saves[taker]

	if fighter == nil then
		return
	end

	fighter.kills += 1
	rivet_show(rivet_shows[18])
	rivet_dirty(Fighter, fighter)
	fighter.coins += 5
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(taker, `You took down {player.DisplayName}: +{5} coins`)
end

@native local function hit_beacon(beacon_, damage_: number, by)
	if rivet_Beacon_hp(beacon_) <= 0 then
		return
	end

	local taken: number = math.min(rivet_Beacon_hp(beacon_), beacon_damage(damage_, relays_up(rivet_Beacon_side(beacon_))))
	beacon_:SetAttribute("hp", rivet_Beacon_hp(beacon_) - taken)
	local taker = by

	if taker ~= nil then
		tally_of(taker).broke += taken
	end

	board_changed = true
end

@native local function hit_relay(relay_, damage_: number, by)
	if rivet_Relay_hp(relay_) <= 0 then
		return
	end

	local taken: number = math.min(rivet_Relay_hp(relay_), damage_)
	relay_:SetAttribute("hp", rivet_Relay_hp(relay_) - taken)
	local taker = by

	if taker ~= nil then
		tally_of(taker).broke += taken
	end

	if rivet_Relay_hp(relay_) <= 0 then
		relay_.Transparency = 0.85
		relay_.CanCollide = false
	end

	board_changed = true
end

local function fresh_tallies()
	table.clear(tallies)
	table.clear(shields)
	red_kills = 0
	blue_kills = 0
	board_changed = true
end

local shots: {any} = {}
local COVER: {any} = covers()
local next_id: number = 0
local flew: {any} = {}
local landed: {any} = {}

Players.PlayerRemoving:Connect(rivet_thread("`on` at shots.rivet:45", @native function(player)
	for _, shot: {any} in shots do
		if shot.by == player then
			shot.by = nil
		end
	end
end, true))

@native local function launch(weapon: string, side: string, by, level: number, at: vector, speed: vector, turret: boolean)
	next_id += 1
	table.insert(shots, {id = next_id, weapon = weapon, side = side, by = by, level = level, at = at, speed = speed, turret = turret, flown = 0, last = nil, done = false})
	table.insert(flew, {id = next_id, weapon = weapon, side = side, at = at, speed = speed})
end

@native local function power(shot: {any})
	return if shot.turret then 9 else damage(shot.weapon, shot.level, shot.flown)
end

@native local function with(shot: {any})
	return if shot.turret then "Turret" else weapon_name(shot.weapon)
end

@native local function burst(shot: {any}, radius: number)
	local enemy: string = other(shot.side)
	local full: number = power(shot)
	local _24 = math.round(full * gun(shot.weapon).walls)
	if _24 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _24

	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == enemy then
			local d: number = math.max(0, vector.magnitude(beacon_.Position - shot.at) - beacon_.Size.X / 2)
			local hit: number = blast(walls, d, radius)

			if hit > 0 then
				hit_beacon(beacon_, hit, shot.by)
			end
		end
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == enemy then
			local hit: number = blast(walls, vector.magnitude(relay_.Position - shot.at), radius)

			if hit > 0 then
				hit_relay(relay_, hit, shot.by)
			end
		end
	end

	for _, turret in rivet_tagged("Turret", "BasePart") do
		if rivet_Turret_side(turret) == enemy then
			local hit: number = blast(walls, vector.magnitude(turret.Position - shot.at), radius)

			if hit > 0 then
				turret:SetAttribute("hp", rivet_Turret_hp(turret) - hit)
			end
		end
	end

	for _, player in Players:GetPlayers() do
		if sides[player] ~= enemy then
			continue
		end

		local at: vector
		local it___
		local it__ = body_of(player)

		if it__ ~= nil then
			it___ = rivet_child_sure(it__, "HumanoidRootPart")
		else
			it___ = nil
		end

		if it___ ~= nil then
			at = it___.Position
		else
			at = nil
		end

		if at == nil then
			continue
		end

		local hit: number = blast(full, vector.magnitude(at - shot.at), radius)

		if hit > 0 then
			hurt(player, hit, shot.by, with(shot), shot.side)
		end
	end
end

@native local function land(shot: {any})
	shot.done = true
	local radius: number = gun(shot.weapon).splash

	if radius > 0 and not shot.turret then
		burst(shot, radius)
	end

	table.insert(landed, {id = shot.id, at = shot.at, blast = if shot.turret then 0 else radius, side = shot.side})
end

@native local function strike(shot: {any})
	local g: {any} = gun(shot.weapon)
	local enemy: string = other(shot.side)
	local _25 = math.round(power(shot) * g.walls)
	if _25 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _25

	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == enemy and vector.magnitude(beacon_.Position - shot.at) < beacon_.Size.X / 2 + 1 then
			if g.splash == 0 then
				hit_beacon(beacon_, walls, shot.by)
			end

			land(shot)
			return
		end
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == enemy and rivet_Relay_hp(relay_) > 0 and vector.magnitude(relay_.Position - shot.at) < 4 then
			if g.splash == 0 then
				hit_relay(relay_, walls, shot.by)
			end

			land(shot)
			return
		end
	end

	for _, turret in rivet_tagged("Turret", "BasePart") do
		if rivet_Turret_side(turret) == enemy and vector.magnitude(turret.Position - shot.at) < 3 then
			if g.splash == 0 then
				turret:SetAttribute("hp", rivet_Turret_hp(turret) - walls)
			end

			land(shot)
			return
		end
	end

	for _, player in Players:GetPlayers() do
		if sides[player] ~= enemy or shot.last == player then
			continue
		end

		local at: vector
		local it_____
		local it____ = body_of(player)

		if it____ ~= nil then
			it_____ = rivet_child_sure(it____, "HumanoidRootPart")
		else
			it_____ = nil
		end

		if it_____ ~= nil then
			at = it_____.Position
		else
			at = nil
		end

		if at == nil then
			continue
		end

		if vector.magnitude(at - shot.at) < 3.5 then
			if g.splash > 0 then
				land(shot)
				return
			end

			hurt(player, power(shot), shot.by, with(shot), shot.side)

			if not g.pierces then
				land(shot)
				return
			end

			shot.last = player
		end
	end
end

@native local function step_shots(dt: number)
	for _, shot: {any} in shots do
		local g: {any} = gun(shot.weapon)
		local shot_speed: vector = shot.speed
		local shot_at: vector = fly(shot.at, shot_speed, dt)
		shot.at = shot_at
		shot.flown += vector.magnitude(shot_speed) * dt
		shot.speed = fall(shot_speed, dt, g.drops)

		if shielded(shot_at, shot.side) or blocked(shot.at, COVER) or shot.flown > g.reach then
			land(shot)
		else
			strike(shot)
		end
	end

	do
		local _26 = 0

		for _27 = 1, #shots do
			local shot = shots[_27]

			if not shot.done then
				_26 += 1
				shots[_26] = shot
			end
		end

		for _27 = #shots, _26 + 1, -1 do
			shots[_27] = nil
		end
	end

	if #flew > 0 then
		remote_shots_flew:FireAllClients(rivet_pack.shots_flew(flew))
		flew = {}
	end

	if #landed > 0 then
		remote_shots_landed:FireAllClients(rivet_pack.shots_landed(landed))
		landed = {}
	end
end

function rivet_top.shots_flying()
	return #shots
end

@native function rivet_top.clear_shots()
	for _, shot: {any} in shots do
		table.insert(landed, {id = shot.id, at = shot.at, blast = 0, side = shot.side})
	end

	table.clear(shots)

	if #landed > 0 then
		remote_shots_landed:FireAllClients(rivet_pack.shots_landed(landed))
		landed = {}
	end
end

local ready: {any} = {}
local fighting: boolean = false

Players.PlayerRemoving:Connect(rivet_thread("`on` at weapons.rivet:17", function(player)
	ready[player] = nil
end, true))

local function ready_of(player)
	local r: {any}? = ready[player]

	if r ~= nil then
		return r
	end

	local r: {any} = {fire = 0, ability = 0}
	ready[player] = r
	return r
end

function rivet_top.fresh_cooldowns()
	table.clear(ready)
end

@native local function fire(player, at: vector)
	if not fighting then
		return
	end

	local side: string = sides[player]

	if side == nil then
		return
	end

	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local root
	local it______ = body_of(player)

	if it______ ~= nil then
		root = rivet_child_sure(it______, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local weapon: string = fighter.weapon
	local level: number = fighter.guns[weapon]

	if level == nil then
		return
	end

	local g: {any} = gun(weapon)
	local r: {any} = ready_of(player)
	local now: number = os.clock()

	if now < r.fire then
		return
	end

	local hand: vector = root.Position + Vector3.new(0, 1.5, 0)

	if vector.magnitude(at - hand) < 1 then
		return
	end

	local g_wait: number = g.wait
	r.fire = now + g_wait
	remote_fired:FireClient(player, g_wait)
	local aim: vector = vector.normalize(at - hand)

	if g.drops then
		launch(weapon, side, player, level, hand + aim * 2, lob(hand, at, g.speed, g.reach), false)
		return
	end

	local g_pellets: number = g.pellets
	local g_spread: number = g.spread
	local g_speed: number = g.speed

	for i = 1, g_pellets do
		launch(weapon, side, player, level, hand + aim * 3, pellet(aim, i, g_pellets, g_spread) * g_speed, false)
	end
end

remote_fire.OnServerEvent:Connect(rivet_thread("remote `fire`", function(player, at)
	if not remote_fire_limit(player) then
		return
	end

	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end

	rivet_heard(player, "fire", "v", at)
	fire(player, at)
end, true))

local function use_ability(player)
	if not fighting then
		return
	end

	local side: string = sides[player]

	if side == nil then
		return
	end

	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local root
	local it_______ = body_of(player)

	if it_______ ~= nil then
		root = rivet_child_sure(it_______, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local ability: string = fighter.ability

	if fighter.powers[ability] ~= true then
		return
	end

	local r: {any} = ready_of(player)
	local now: number = os.clock()

	if now < r.ability then
		return
	end

	r.ability = now + cooldown(ability)
	remote_ability_used:FireClient(player, cooldown(ability))

	if ability == "Dash" then
		rivet_top.dash(root)
	elseif ability == "Shield" then
		rivet_top.shield(player, root, side)
	elseif ability == "Mend" then
		rivet_top.mend(root, side)
	else
		rivet_top.set_turret(player, root, side)
	end
end

remote_use_ability.OnServerEvent:Connect(rivet_thread("remote `use_ability`", function(player)
	if not remote_use_ability_limit(player) then
		return
	end

	rivet_heard(player, "use_ability", "")
	use_ability(player)
end, true))

function rivet_top.dash(root)
	local look: vector = root.CFrame.LookVector
	local way: vector = vector.normalize(Vector3.new(look.X, 0, look.Z))
	root.CFrame = root.CFrame + way * 22
end

function rivet_top.shield(player, root, side: string)
	shields[player] = os.clock() + 4
	local bubble = Instance.new("Part")
	bubble.Name = "Shield"
	bubble.Shape = Enum.PartType.Ball
	bubble.Size = Vector3.new(16, 16, 16)
	bubble.CFrame = root.CFrame
	bubble.Color = ability_color("Shield")
	bubble.Material = Enum.Material.ForceField
	bubble.Transparency = 0.3
	bubble.CanCollide = false
	bubble.CanQuery = false
	bubble.Massless = true
	bubble.Parent = workspace

	do
		local _28 = Instance.new("WeldConstraint")
		_28.Part0 = root
		_28.Part1 = bubble
		_28.Parent = bubble
	end

	task.delay(4, rivet_thread("`after` at weapons.rivet:183", function()
		bubble:Destroy()
	end, true))
end

@native function rivet_top.mend(root, side: string)
	for _, player in Players:GetPlayers() do
		if sides[player] ~= side then
			continue
		end

		local body = body_of(player)

		if body == nil then
			continue
		end

		if vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - root.Position) <= 18 then
			local humanoid = rivet_child_sure(body, "Humanoid")
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 35)
		end
	end

	remote_ring:FireAllClients(root.Position, ability_color("Mend"), 36)
end

function rivet_top.set_turret(player, root, side: string)
	local look: vector = root.CFrame.LookVector
	local at: vector = root.Position + vector.normalize(Vector3.new(look.X, 0, look.Z)) * 5
	local part = Instance.new("Part")
	part.Name = "Turret"
	part.Size = Vector3.new(2.5, 4, 2.5)
	part.CFrame = CFrame.new(Vector3.new(at.X, 2, at.Z))
	part.Color = side_color(side)
	part.Material = Enum.Material.Metal
	part.Anchored = true

	do
		do
			local _29 = Instance.new("Part")
			_29.Name = "Eye"
			_29.Shape = Enum.PartType.Ball
			_29.Size = Vector3.new(1.6, 1.6, 1.6)
			_29.CFrame = CFrame.new(Vector3.new(at.X, 4.4, at.Z))
			_29.Color = ability_color("Turret")
			_29.Material = Enum.Material.Neon
			_29.Anchored = true
			_29.CanCollide = false
			_29.Parent = part
		end
	end

	part.Parent = workspace
	local turret = rivet_tag(part, "Turret", "side", side, "hp", 80)

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at weapons.rivet:234", @native function()
		local ends: number = os.clock() + 12

		while os.clock() < ends and rivet_Turret_hp(turret) > 0 and fighting do
			task.wait(0.6)
			local eye: vector = turret.Position + Vector3.new(0, 2.4, 0)
			local target: vector = rivet_top.nearest(eye, other(side))

			if target == nil then
				continue
			end

			local aim: vector = vector.normalize(target - eye)
			launch("Blaster", side, player, 1, eye + aim * 2, aim * gun("Blaster").speed, true)
		end

		part:Destroy()
	end)), part))
end

@native function rivet_top.nearest(from: vector, enemy: string)
	local best: vector? = nil
	local near: number = 70

	for _, player in Players:GetPlayers() do
		if sides[player] ~= enemy then
			continue
		end

		local at: vector
		local it_________
		local it________ = body_of(player)

		if it________ ~= nil then
			it_________ = rivet_child_sure(it________, "HumanoidRootPart")
		else
			it_________ = nil
		end

		if it_________ ~= nil then
			at = it_________.Position
		else
			at = nil
		end

		if at == nil then
			continue
		end

		local d: number = vector.magnitude(at - from)

		if d < near then
			near = d
			best = at
		end
	end

	return best
end

@native function rivet_top.clear_turrets()
	for _, turret in rivet_tagged("Turret", "BasePart") do
		turret:Destroy()
	end
end

local picks: {any} = {}
local ready_: {any} = {}

Players.PlayerRemoving:Connect(rivet_thread("`on` at round.rivet:81", function(player)
	picks[player] = nil
	ready_[player] = nil
end, true))

local function pick(player, side: string)
	if fighting then
		return
	end

	picks[player] = side
	remote_show_pick:FireClient(player, rivet_pack.show_pick(side, ready_[player] == true))
end

remote_pick.OnServerEvent:Connect(rivet_thread("remote `pick`", function(player, ...)
	if not remote_pick_limit(player) then
		return
	end

	local rivet_ok, side = rivet_unpack.pick(...)

	if not rivet_ok then
		return
	end

	rivet_heard(player, "pick", "e", side)
	pick(player, side)
end, true))

local function pick_any(player)
	if fighting then
		return
	end

	picks[player] = nil
	remote_show_pick:FireClient(player, rivet_pack.show_pick(nil, ready_[player] == true))
end

remote_pick_any.OnServerEvent:Connect(rivet_thread("remote `pick_any`", function(player)
	if not remote_pick_any_limit(player) then
		return
	end

	rivet_heard(player, "pick_any", "")
	pick_any(player)
end, true))

local function set_ready(player, ok: boolean)
	if fighting then
		return
	end

	ready_[player] = ok
	remote_show_pick:FireClient(player, rivet_pack.show_pick(picks[player], ok))
end

remote_set_ready.OnServerEvent:Connect(rivet_thread("remote `set_ready`", function(player, ok)
	if not remote_set_ready_limit(player) then
		return
	end

	if not (type(ok) == "boolean") then
		return
	end

	rivet_heard(player, "set_ready", "v", ok)
	set_ready(player, ok)
end, true))

rivet_top.stage = "Waiting"
local seconds: number = 0
local won: string? = nil

@native local function picked_count(side: string)
	local n: number = 0

	for _, player in Players:GetPlayers() do
		if picks[player] == side then
			n += 1
		end
	end

	return n
end

@native local function ready_count()
	local n: number = 0

	for _, player in Players:GetPlayers() do
		if ready_[player] == true then
			n += 1
		end
	end

	return n
end

local function now_view()
	return {stage = rivet_top.stage, seconds = seconds, red_kills = red_kills, blue_kills = blue_kills, red_players = if fighting then count("Red") else picked_count("Red"), blue_players = if fighting then count("Blue") else picked_count("Blue"), ready = ready_count(), waiting = #Players:GetPlayers()}
end

function rivet_top.same(a: {any}, b: {any})
	return a.stage == b.stage and a.seconds == b.seconds and a.red_kills == b.red_kills and a.blue_kills == b.blue_kills and a.red_players == b.red_players and a.blue_players == b.blue_players and a.ready == b.ready and a.waiting == b.waiting
end

@native local function rows()
	local out: {any} = {}

	for _, player in Players:GetPlayers() do
		local side: string = sides[player]

		if side == nil then
			continue
		end

		local t: {any} = tallies[player] or {kills = 0, deaths = 0, hurt = 0, broke = 0}
		table.insert(out, {name = player.DisplayName, side = side, kills = t.kills, deaths = t.deaths, hurt = t.hurt, broke = t.broke})
	end

	return out
end

@native function rivet_top.best_of(list: {any})
	local best: string = ""
	local high: number = -1000000

	for _, row: {any} in list do
		local s: number = score(row.kills, row.deaths, row.hurt, row.broke)

		if s > high then
			high = s
			best = row.name
		end
	end

	return best
end

@native function rivet_top.split_sides()
	table.clear(sides)

	for _, player in Players:GetPlayers() do
		local side: string = pick_side(picks[player], count("Red"), count("Blue"))
		sides[player] = side
		player.Team = team_of(side)
		tally_of(player)
		remote_show_side:FireClient(player, rivet_pack.show_side(side))
		send_to(player, spawn_at(side) + Vector3.new(math.random(-6, 6), 0, math.random(-10, 10)))
	end
end

@native function rivet_top.finish()
	rivet_top.stage = "Over"
	fighting = false
	won = winner(beacon_hp("Red"), beacon_hp("Blue"), red_kills, blue_kills)
	local list: {any} = rows()
	remote_show_results:FireAllClients(rivet_pack.show_results({winner = won, best = rivet_top.best_of(list), rows = list}))

	for _, player in Players:GetPlayers() do
		local side: string = sides[player]

		if side == nil then
			continue
		end

		local fighter: {any} = Fighter.saves[player]

		if fighter == nil then
			continue
		end

		local coins: number = reward(won == side, won == nil)
		fighter.coins += coins
		rivet_dirty(Fighter, fighter)

		if won == side then
			fighter.wins += 1
			rivet_show(rivet_shows[20])
			rivet_dirty(Fighter, fighter)
		elseif won ~= nil then
			fighter.losses += 1
			rivet_dirty(Fighter, fighter)
		end

		local result: string = if won == nil then "A draw" else if won == side then "Your beacon held. You win!" else `{side_name(side)} lost this one`
		remote_tell:FireClient(player, `{result} +{coins} coins`)
	end
end

@native function rivet_top.play_match()
	won = nil
	mend_field()
	fresh_tallies()
	rivet_top.fresh_cooldowns()
	rivet_top.split_sides()
	rivet_top.stage = "Fighting"
	fighting = true
	seconds = 240
	local left: number = 240
	local fight = Instance.new("Folder")
	fight.Name = "Fight"
	fight.Parent = workspace

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:261", @native function(dt: number)
		step_shots(dt)
	end, true)), fight)

	while not over(beacon_hp("Red"), beacon_hp("Blue"), seconds) do
		local dt: number = task.wait(0.1)
		left -= dt
		local _30 = math.ceil(math.max(0, left))
		if _30 * 0 ~= 0 then rivet_whole("math.ceil") end
		seconds = math.round(_30)
	end

	rivet_top.finish()
	fight:Destroy()
	rivet_top.clear_shots()
	rivet_top.clear_turrets()
	task.wait(10)
	back_to_lobby()
	table.clear(picks)
	table.clear(ready_)
	remote_show_lobby:FireAllClients()
end

@native function rivet_top.run_matches()
	while true do
		rivet_top.stage = "Waiting"
		seconds = 0

		while #Players:GetPlayers() == 0 do
			task.wait(1)
		end

		rivet_top.stage = "Starting"
		seconds = 20

		while seconds > 0 do
			task.wait(1)
			local all: number = #Players:GetPlayers()

			if all == 0 then
				break
			end

			seconds -= 1

			if ready_count() == all then
				seconds = math.min(seconds, 3)
			end
		end

		if #Players:GetPlayers() > 0 then
			rivet_top.play_match()
		end
	end
end

rivet_top.sent = {stage = "Waiting", seconds = 0, red_kills = 0, blue_kills = 0, red_players = 0, blue_players = 0, ready = 0, waiting = 0}

task.spawn(rivet_thread("`spawn` at round.rivet:319", @native function()
	while true do
		task.wait(0.25)
		local round: {any} = now_view()

		if not rivet_top.same(round, rivet_top.sent) then
			rivet_top.sent = round
			remote_show_round:FireAllClients(rivet_pack.show_round(round))
		end

		if board_changed then
			board_changed = false
			remote_show_board:FireAllClients(rivet_pack.show_board(rows()))
		end
	end
end))

Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:336", function(player)
	remote_show_round:FireClient(player, rivet_pack.show_round(now_view()))
	remote_show_board:FireClient(player, rivet_pack.show_board(rows()))
end, true))

build_arena()

task.spawn(rivet_thread("`spawn` at main.rivet:6", function()
	rivet_top.run_matches()
end))

rivet_saved_start({Fighter}, { [3485522871] = { Fighter, "coin_pack", rivet_thread("product `coin_pack`", coin_pack, true) } })
return nil
