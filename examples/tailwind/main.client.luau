--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1601 2056 1613 2085 1622 0 1624 591 1625 592 1626 591 1628 599 1629 600 1630 599 1632 603 1633 604 1634 603 1636 607 1637 608 1638 607 1640 611 1641 612 1642 611 1644 616 1645 617 1646 618 1647 619 1648 618 1650 637 1651 643 1652 644 1653 643 1654 645 1655 643 1656 646 1657 643 1658 637 1661 652 1662 653 1663 652 1664 654 1665 652 1666 655 1667 652 1668 637 1671 669 1672 670 1673 669 1674 671 1675 669 1676 672 1677 669 1678 637 1680 689 1681 747 1682 689 1685 752 1687 753 1688 754 1689 755 1690 754 1692 689 1693 759 1697 763 1698 764 1699 763 1701 820 1702 821 1703 820 1705 875 1706 876 1707 875 1709 933 1710 943 1711 944 1712 943 1714 933 1715 959 1716 933 1719 964 1720 965 1723 966 1724 967 1725 966 1727 1001 1728 1002 1729 1001 1731 1010 1732 1011 1733 1010 1735 1015 1736 1016 1737 1017 1739 1019 1740 1020 1741 1021 1745 1025 1746 1021 1748 1119 1749 1120 1750 1119 1752 1124 1753 1125 1754 1126 1757 1129 1758 1130 1760 1132 1761 1133 1762 1134 1765 1137 1768 1150 1769 1151 1770 1152 1771 1154 1774 1155 1776 1157 1780 1162 1781 1163 1782 1164 1786 1165 1787 1166 1788 1167 1789 1169 1790 1170 1791 1169 1793 1174 1794 1175 1795 1174 1797 1179 1798 1180 1799 1179 1801 1184 1802 1185 1803 1184 1805 1188 1806 1189 1807 1188 1809 1192 1810 1193 1811 1194 1812 1195 1813 1196 1814 1197 1815 1198 1817 1200 1819 1201 1821 1202 1822 1203 1824 1205 1825 1206 1826 1207 1827 1208 1828 1209 1829 1210 1830 1211 1831 1212 1832 1213 1833 1214 1834 1217 1836 1218 1837 1220 1838 1221 1839 1222 1840 1223 1841 1224 1842 1225 1843 1227 1845 1229 1846 1230 1847 1231 1848 1232 1850 1233 1851 1234 1854 1238 1855 1239 1856 1240 1860 1242 1861 1243 1863 1245 1865 1247 1866 1248 1870 1252 1871 1253 1872 1254 1873 1257 1874 1258 1875 1259 1876 1260 1879 1261 1880 1262 1881 1263 1882 1265 1883 1268 1884 1269 1885 1271 1887 1277 1888 1278 1889 1279 1890 1280 1891 1281 1893 1283 1895 1284 1898 1286 1899 1287 1901 1289 1902 1290 1904 1292 1907 1295 1910 1297 1911 1298 1915 1304 1916 1305 1917 1306 1918 1307 1919 1308 1921 1310 1922 1311 1923 1312 1926 1315 1927 1316 1928 1317 1929 1318 1931 1321 1932 1322 1933 1323 1935 1324 1941 1325 1945 1327 1946 1328 1949 1331 1950 1332 1951 1333 1954 1336 1955 1337 1956 1338 1958 1339 1959 1340 1961 1342 1962 1343 1965 1346 1966 1347 1967 1348 1968 1349 1969 1350 1970 1351 1971 1352 1972 1353 1973 1354 1974 1355 1975 1357 1976 1361 1977 1362 1980 1365 1981 1366 1985 1373 1986 1374 1987 1373 1989 1379 1990 1380 1991 1381 1994 1384 1995 1385 1997 1387 1998 1388 1999 1390 2003 1391 2004 1392 2008 1396 2009 1397 2010 1399 2013 1400 2018 1415 2019 1417 2020 1418 2021 1419 2022 1420 2023 1421 2024 1422 2025 1423 2026 1424 2028 1603 2029 1604 2033 1634 2034 1635 2035 1636 2036 1637 2038 1639 2039 1640 2045 1641 2046 1640 2049 1637 2051 1644 2052 1645 2054 1647 2055 1648 2057 1649 2058 1650 2060 1652 2061 1653 2062 1654 2068 1647 2070 2056 2071 2072 2074 2056 2076 2112 2087 2115 2088 2116 2089 2117 2090 2119 2092 2125 2093 2119 2095 2129 2096 2130 2097 2131 2100 2130 2102 2190 2103 2191 2104 2190 2106 2625 2107 2631 2108 2632 2109 2631 2110 2633 2111 2631 2112 2634 2113 2631 2114 2625 2116 2677 2117 2678 2118 2679 2119 2680 2120 2682 2122 2684 2123 2685 2126 2684 2128 2689 2129 2690 2131 2692 2132 2693 2135 2696 2136 2697 2137 2696 2139 2700 2140 2701 2141 2702 2142 2703 2143 2704 2144 2705 2146 2706 2147 2707 2148 2708 2149 2709 2150 2710 2151 2712 2152 2710 2154 2723 2155 2724 2156 2725 2157 2726 2158 2727 2159 2728 2161 2730 2167 2757 2168 2758 2169 2757 2171 2763 2172 2764 2173 2765 2174 2766 2175 2767 2176 2768 2179 2771 2180 2772 2183 2775 2184 2776 2185 2778 2188 2779 2191 2783 2192 2784 2198 2788 2199 2789 2200 2790 2201 2791 2202 2793 2206 2794 2207 2793 2208 2795 2209 2793 2210 2796 2211 2793 2213 2799 2214 2800 2216 2802 2217 2803 2221 2808 2222 2809 2223 2810 2224 2811 2230 2812 2231 2813 2237 2814 2238 2816 2239 2817 2240 2818 2241 2819 2242 2820 2243 2821 2245 2822 2247 2824 2248 2825 2249 2826 2252 2829 2253 2830 2254 2831 2255 2833 2258 2834 2259 2835 2262 2836 2265 2839 2266 2840 2267 2841 2268 2842 2269 2843 2288 2846 2289 2847 2292 2850 2293 2851 2295 2852 2299 2856 2301 2857 2303 2859 2304 2860 2305 2861 2308 2864 2314 2865 2317 2868 2318 2869 2322 2872 2323 2873 2326 2876 2327 2877 2330 2880 2331 2881 2338 3576 2339 3577 2340 3576 2342 3586 2343 3587 2344 3588 2345 3589 2348 3590 2351 3593 2354 3590 2356 3598 2357 3599 2358 3600 2361 3599 2363 3604 2364 3605 2365 3604 2367 3616 2368 3617 2369 3616 2371 3826 2372 3827 2374 3829 2375 3830 2378 3833 2379 3834 2382 3837 2383 3838 2386 3841 2387 3842 2390 3845 2391 3846 2394 3849 2395 3850 2398 3853 2399 3854 2402 3857 2404 3859 2405 3860 2406 3859 2407 3861 2408 3859 2409 3862 2410 3859 2411 3863 2412 3859 2413 3864 2414 3859 2415 3865 2416 3859 2417 3866 2418 3859 2419 3867 2420 3859 2421 3868 2422 3859 2423 3869 2424 3859 2425 3870 2426 3859 2427 3871 2428 3859 2429 3872 2430 3859 2431 3873 2432 3859 2433 3874 2434 3859 2435 3875 2436 3859 2437 3876 2438 3859 2439 3877 2440 3859 2441 3878 2442 3859 2443 3879 2444 3859 2445 3880 2446 3859 2447 3881 2448 3859 2449 3882 2450 3859 2451 3883 2452 3859 2453 3884 2454 3859 2455 3885 2456 3859 2457 3886 2458 3859 2459 3887 2460 3859 2461 3888 2462 3859 2463 3889 2464 3859 2465 3890 2466 3859 2467 3891 2468 3859 2469 3892 2470 3859 2471 3893 2472 3859 2473 3894 2474 3859 2475 3895 2476 3859 2477 3896 2478 3859 2479 3897 2480 3859 2481 3898 2482 3859 2483 3899 2484 3859 2485 3900 2486 3859 2487 3901 2488 3859 2489 3902 2490 3859 2491 3903 2492 3859 2493 3904 2494 3859 2495 3905 2496 3859 2497 3857 2499 4189 2500 4190 2501 4191 2502 4190 2503 4192 2504 4190 2505 4189 2507 4197 2508 4198 2509 4199 2510 4198 2511 4200 2512 4198 2513 4201 2514 4198 2515 4202 2516 4198 2517 4197 2519 4208 2520 4209 2521 4210 2522 4209 2523 4211 2524 4209 2525 4212 2526 4209 2527 4208 2529 4408 2530 4409 2531 4410 2533 4412 2534 4413 2537 4416 2538 4417 2539 4418 2541 4420 2542 4421 2543 4422 2544 4423 2547 4426 2548 4423 2550 4432 2551 4433 2552 4434 2555 4437 2556 4438 2558 4439 2559 4440 2560 4441 2561 4440 2563 4521 2564 4522 2565 4521 2567 4526 2568 4527 2569 4526 2571 4548 2572 4549 2574 4551 2575 4552 2576 4553 2577 4554 2578 4555 2579 4556 2580 4557 2581 4558 2582 4559 2583 4552 2584 4551 2586 4563 2587 4564 2594 4565 2600 4566 2610 4564 2611 4566 2613 4570 2614 4571 2617 4572 2618 4571 2620 4575 2621 4576 2622 4575 2624 4579 2625 4580 2628 4581 2629 4580 2631 4584 2632 4585 2633 4586 2636 4587 2638 4589 2639 4590 2642 4593 2645 4595 2646 4593 2648 4605 2649 4606 2650 4607 2651 4608 2652 4609 2653 4610 2654 4611 2656 4612 2657 4613 2663 4615 2664 4616 2666 4617 2671 4618 2673 4619 2678 4620 2679 4621 2681 4622 2682 4623 2684 4624 2685 4625 2686 4626 2687 4627 2688 4628 2689 4623 2692 4631 2702 4615 2704 4634 2714 4635 2725 4606 2726 4635 2728 4639 2729 4640 2730 4641 2731 4642 2732 4643 2733 4644 2734 4645 2735 4646 2736 4640 2737 4639 2739 4651 2740 4652 2742 4654 2743 4655 2746 4658 2747 4659 2750 4662 2751 4663 2754 4666 2755 4667 2758 4670 2759 4671 2762 4674 2763 4671 2765 4677 2766 4678 2767 4679 2768 4680 2777 4679 2779 4683 2780 4684 2791 4685 2792 4687 2795 4688 2797 4690 2800 4691 2807 4692 2808 4693 2809 4694 2811 4695 2820 4696 2821 4697 2822 4690 2825 4700 2828 4701 2838 4702 2839 4703 2840 4704 2841 4705 2842 4706 2843 4707 2844 4700 2848 4687 2849 4711 2852 4712 2854 4714 2857 4715 2864 4716 2865 4717 2866 4718 2867 4719 2868 4720 2869 4721 2870 4714 2873 4724 2876 4725 2881 4726 2882 4727 2883 4728 2885 4729 2894 4730 2895 4731 2896 4724 2900 4711 2901 4735 2904 4736 2907 4737 2912 4738 2913 4739 2914 4740 2915 4741 2916 4742 2917 4743 2918 4736 2922 4735 2923 4747 2926 4748 2929 4749 2934 4750 2935 4751 2936 4752 2937 4753 2938 4754 2939 4755 2940 4748 2944 4747 2945 4759 2948 4760 2951 4761 2956 4762 2957 4763 2958 4764 2960 4765 2969 4766 2970 4767 2971 4760 2975 4759 2976 4771 2977 4772 2978 4773 2979 4774 2980 4775 2982 4776 2983 4777 2989 4779 2991 4780 3004 4771 3007 4684 3008 4771 3010 4786 3011 4787 3017 4788 3020 4789 3021 4788 3023 4792 3024 4793 3025 4795 3026 4793 3028 4804 3029 4805 3035 4806 3036 4807 3046 4806 3048 4810 3049 4811 3050 4810 3052 4818 3053 4819 3054 4820 3055 4819 3057 4823 3058 4824 3059 4823 3061 4827 3062 4828 3063 4830 3068 4831 3075 4833 3078 4834 3083 4835 3084 4836 3085 4837 3087 4838 3096 4839 3097 4840 3098 4833 3101 4843 3103 4844 3105 4845 3112 4846 3119 4845 3121 4849 3122 4850 3123 4851 3129 4855 3136 4856 3143 4855 3145 4859 3146 4860 3156 4830 3157 4860 3159 4866 3160 4867 3163 4869 3165 4870 3170 4871 3171 4872 3172 4873 3173 4874 3175 4875 3176 4876 3183 4879 3184 4880 3185 4881 3186 4882 3192 4887 3193 4882 3195 4890 3196 4891 3199 4892 3205 4894 3207 4896 3210 4897 3215 4898 3216 4899 3217 4900 3218 4901 3219 4902 3220 4903 3221 4896 3224 4906 3227 4907 3235 4908 3236 4909 3237 4910 3238 4911 3239 4912 3240 4913 3241 4906 3244 4916 3246 4917 3250 4920 3252 4921 3256 4922 3263 4924 3269 4925 3275 4926 3282 4928 3283 4929 3284 4930 3289 4934 3290 4935 3291 4936 3295 4939 3296 4940 3299 4921 3301 4944 3303 4945 3314 4891 3315 4945 3317 4967 3331 4977 3345 4951 3347 4952 3348 4953 3354 4955 3355 4956 3356 4957 3360 4960 3366 4961 3367 4963 3370 4964 3376 4966 3378 4967 3392 4968 3393 4969 3394 4970 3395 4971 3396 4972 3397 4973 3398 4966 3401 4976 3403 4977 3417 4978 3418 4979 3419 4980 3420 4981 3421 4982 3422 4983 3423 4976 3426 4986 3429 4987 3434 4988 3435 4989 3436 4990 3437 4991 3438 4992 3439 4993 3440 4986 3444 4963 3446 4997 3451 4998 3457 4999 3462 5000 3463 5001 3464 5002 3465 5003 3466 5004 3467 5005 3468 5006 3469 4997 3472 5009 3475 5010 3480 5011 3481 5012 3482 5013 3483 5014 3484 5015 3485 5016 3486 5009 3489 5019 3500 5020 3503 5019 3506 4960 3512 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/parts.rivet", 177, "units.rivet", 577, "airframes.rivet", 633, "airports.rivet", 929, "flight.rivet", 1051, "look.rivet", 1403, "craft.rivet", 1424, "rivet/note.rivet", 1643, "jobs.rivet", 1657, "watch.rivet", 1735, "pilot.rivet", 2050, "weather.rivet", 2102, "flights.rivet", 2173, "cockpit.rivet", 2583, "envelope.rivet", 2902, "map.rivet", 3225, "rivet/time.rivet", 3574, "rings.rivet", 3606, "rivet/language.rivet", 3758, "rivet/text.rivet", 4385, "screen.rivet", 4528, "main.rivet", 5023}, debug.info(1, "l") - 17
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

local function rivet_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end

	return { ... }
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

local rivet_ticks = { { {}, {}, {} }, { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- weather
	rivet_set(), -- flying
	rivet_set(), -- readout
	false,
	false,
	false,
	rivet_set(), -- menu_open
	rivet_set(), -- board
	rivet_set(), -- Job.due
	rivet_set(), -- Job.load
	rivet_set(), -- Job.pay
	rivet_set(), -- Job.to
	rivet_set(), -- Landing.airport
	rivet_set(), -- Landing.down
	rivet_set(), -- Landing.grade
	rivet_set(), -- Landing.off_centre
	rivet_set(), -- Landing.on_runway
	rivet_set(), -- Landing.runway
	rivet_set(), -- Landing.sink
	rivet_set(), -- Logbook.best_grade
	rivet_set(), -- Logbook.flown
	rivet_set(), -- Logbook.jobs
	rivet_set(), -- Logbook.landings
	rivet_set(), -- Logbook.money
	rivet_set(), -- Logbook.owned
	rivet_set(), -- Pilot.job
	rivet_set(), -- Pilot.landing
	rivet_set(), -- Pilot.ring_next
	rivet_set(), -- Pilot.ring_started
	rivet_set(), -- the entries of every Set[Plane]
	rivet_set(), -- UserInputService.PreferredInput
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

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[32]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[33]) rivet_clock = nil if not ok then error(message, 0) end end)
local rivet_names_Plane = {"Trainer", "Airliner", "Jet"}

local function rivet_Craft_plane(i: Instance): any
	local v = i:GetAttribute("plane")
	local c = if type(v) == "string" then table.find(rivet_names_Plane, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Craft_pilot(i: Instance): any
	local v = i:GetAttribute("pilot")

	if typeof(v) == "InstanceHandle" then
		v = v:Get()

		if v ~= nil and v.Parent ~= nil and v:IsA("Player") then
			return v
		end
	end

	return nil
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

local rivet_kids_Shell__Body = {"Part", "Hold", "VectorForce"}
local rivet_kids_Shell = {"Model", "Body", rivet_kids_Shell__Body, "Seat", "Seat"}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_fly = rivet_remotes:WaitForChild("fly")
local remote_park = rivet_remotes:WaitForChild("park")
local remote_crashed = rivet_remotes:WaitForChild("crashed")
local remote_jobs_here = rivet_remotes:WaitForChild("jobs_here")
local remote_take_job = rivet_remotes:WaitForChild("take_job")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_start_rings = rivet_remotes:WaitForChild("start_rings")
local remote_synced_weather = rivet_remotes:WaitForChild("synced_weather")
local rivet_reply = rivet_remotes:WaitForChild("rivet reply")
local rivet_ask

do
	local waiting, count = {}, 0

	rivet_reply.OnClientEvent:Connect(function(n: number, ok: boolean?, value: any?)
		local thread = waiting[n]
		waiting[n] = nil

		if thread ~= nil and coroutine.status(thread) == "suspended" then
			task.spawn(thread, ok, value)
		end
	end)

	function rivet_ask(remote: RemoteEvent, name: string, ...: any): any
		count += 1
		local n = count
		waiting[n] = coroutine.running()
		remote:FireServer(n, ...)
		local ok, value = coroutine.yield()

		if ok == true then
			return value
		elseif ok == false then
			error(`the server stopped in the remote \`{name}\``, 2)
		end

		error(`the server dropped this call to \`{name}\`: a value it would not take, or a call past its limit`, 2)
	end
end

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

	function rivet_pack.fly(a1, a2)
		local at = 0
		at = int(at, a1)
		buffer.writeu8(out, at, a2)
		at += 1
		return taken(at)
	end

	function rivet_pack.crashed(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.take_job(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.buy(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_unpack.synced_weather(b, x)
		local at = 0
		local a1

		do
			local v1 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
			local v2 = buffer.readf64(b, at + 12)
			local v3 = buffer.readf64(b, at + 20)
			a1 = {wind = v1, gusts = v2, seed = v3}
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

local input_Stick, input_Stick_actions = rivet_input("Stick", {
	{ "stick", "Direction2D", { { Up = Enum.KeyCode.W, Left = Enum.KeyCode.A, Down = Enum.KeyCode.S, Right = Enum.KeyCode.D }, { KeyCode = Enum.KeyCode.Thumbstick1 } }, nil },
	{ "rudder", "Direction1D", { { Down = Enum.KeyCode.Q, Up = Enum.KeyCode.E }, { Down = Enum.KeyCode.ButtonL1, Up = Enum.KeyCode.ButtonR1 } }, nil },
	{ "power", "Direction1D", { { Down = Enum.KeyCode.F, Up = Enum.KeyCode.R }, { Down = Enum.KeyCode.ButtonL2, Up = Enum.KeyCode.ButtonR2 } }, nil },
	{ "trim", "Direction1D", { { Down = Enum.KeyCode.Comma, Up = Enum.KeyCode.Period }, { Down = Enum.KeyCode.DPadDown, Up = Enum.KeyCode.DPadUp } }, nil },
	{ "flaps", "Bool", { { KeyCode = Enum.KeyCode.V }, { KeyCode = Enum.KeyCode.ButtonX } }, "Flaps" },
	{ "gear", "Bool", { { KeyCode = Enum.KeyCode.G }, { KeyCode = Enum.KeyCode.ButtonY } }, "Gear" },
	{ "brakes", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonB } }, "Brakes" },
	{ "parking", "Bool", { { KeyCode = Enum.KeyCode.P }, { KeyCode = Enum.KeyCode.DPadLeft } }, "Park" },
	{ "camera", "Bool", { { KeyCode = Enum.KeyCode.C }, { KeyCode = Enum.KeyCode.ButtonR3 } }, "Camera" },
})

local input_Menu, input_Menu_actions = rivet_input("Menu", {
	{ "open", "Bool", { { KeyCode = Enum.KeyCode.M }, { KeyCode = Enum.KeyCode.ButtonStart } }, "Menu" },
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

local rivet_shape_Job = {}
local rivet_shape_Landing = {}

local function _1()
	return (rivet_clock or workspace:GetServerTimeNow())
end

rivet_shape_Job.fields = {
	{"from", "int", nil},
	{"to", "int", nil},
	{"load", "int", nil},
	{"pay", "int", nil},
	{"plane", {cases = {"Trainer", "Airliner", "Jet"}}, nil},
	{"due", "number", _1},
}

rivet_shape_Landing.fields = {
	{"airport", "string", nil},
	{"runway", "string", nil},
	{"grade", "string", nil},
	{"sink", "number", nil},
	{"off_centre", "number", nil},
	{"down", "number", nil},
	{"bounces", "int", nil},
	{"on_runway", "bool", nil},
}

local Logbook = rivet_mine("Logbook", function()
	return {money = 300, flown = 0, landings = 0, best_grade = "-", jobs = 0, owned = {[0] = true}, best_rings = 0}
end, {
	{"money", "int", nil},
	{"flown", "number", nil},
	{"landings", "int", nil},
	{"best_grade", "string", nil},
	{"jobs", "int", nil},
	{"owned", {key = {cases = {"Trainer", "Airliner", "Jet"}}, set = true}, nil},
	{"best_rings", "number", nil},
}, rivet_shows[21], rivet_shows[22], rivet_shows[23], rivet_shows[24], rivet_shows[25], rivet_shows[26], rivet_shows[31])

local Pilot = rivet_mine("Pilot", function()
	return {job = nil, landing = nil, ring_next = 0, ring_started = (rivet_clock or workspace:GetServerTimeNow())}
end, {
	{"job", {maybe = rivet_shape_Job}, nil},
	{"landing", {maybe = rivet_shape_Landing}, nil},
	{"ring_next", "int", nil},
	{"ring_started", "number", nil},
}, rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13], rivet_shows[14], rivet_shows[15], rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[27], rivet_shows[28], rivet_shows[29], rivet_shows[30])

local trainer, airliner, jet, feel_height, step, wheels, check_hard_points

@native local function knots(mps: number)
	return mps * 1.943844
end

local function feet(metres_: number)
	return metres_ * 3.28084
end

local function feet_per_minute(mps: number)
	return mps * 3.28084 * 60
end

@native local function studs(metres_: number)
	return metres_ / 0.5
end

@native local function metres(studs_: number)
	return studs_ * 0.5
end

local function density(height: number)
	local h: number = math.clamp(height, -500, 11000)
	local temperature: number = 288.15 - 0.0065 * h
	return 1.225 * (temperature / 288.15) ^ 4.2559
end

local function Plane_title(self: number)
	if self == 0 then
		return "Trainer"
	elseif self == 1 then
		return "Airliner"
	else
		return "Jet"
	end
end

local function Plane_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 2500
	else
		return 6000
	end
end

@native local function Plane_frame(self: number)
	if self == 0 then
		return trainer()
	elseif self == 1 then
		return airliner()
	else
		return jet()
	end
end

local function Airframe_mass(self: {any}, fuel: number)
	return self.empty + fuel
end

local function Airframe_spring(self: {any})
	local self_legs: {any} = self.legs
	local share: number = Airframe_mass(self, self.fuel) / #self_legs
	local travel: number = (self_legs[1] or rivet_past_end(self_legs, 1)).travel
	local stiff: number = share * 9.81 / (travel * self.sag)
	return stiff, 1.5 * math.sqrt(stiff * share)
end

local function Airframe_aspect(self: {any})
	local self_span: number = self.span
	return self_span * self_span / self.wing
end

function trainer()
	return {plane = 0, empty = 920, fuel = 80, wing = 16.2, span = 11, chord = 1.5, inertia = Vector3.new(1825, 2667, 1285), lift_zero = 0.3, lift_slope = 4.6, stall_angle = 0.26, flap_lift = 0.7, oswald = 0.6, drag_zero = 0.032, flap_drag = 0.05, gear_drag = 0, thrust = 2300, propeller = true, prop_speed = 90, burn = 0.06, spool = 1.5, wash = 14, pitch_zero = 0.04, pitch_stability = 0.9, pitch_damping = 12, elevator = 0.3, trim_power = 0.06, roll_damping = 0.47, aileron = 0.05, dihedral = 0.09, yaw_stability = 0.065, yaw_damping = 0.1, rudder = 0.025, side_force = 0.31, steering = 0.4, legs = {{at = Vector3.new(0, -1.5, -1.6), travel = 0.25, steers = true, brakes = false}, {at = Vector3.new(-1.2, -1.5, 0.3), travel = 0.25, steers = false, brakes = true}, {at = Vector3.new(1.2, -1.5, 0.3), travel = 0.25, steers = false, brakes = true}}, hard_points = {Vector3.new(0, -0.2, -3.6), Vector3.new(0, 0.2, 4.6), Vector3.new(-5.4, 0.5, 0.2), Vector3.new(5.4, 0.5, 0.2), Vector3.new(0, 1.4, 0)}, limit_speed = 84, limit_load = 4.4, limit_sink = 3.6, rotate = 55, approach = 65, cruise = 110, afterburner = 1, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

function airliner()
	return {plane = 1, empty = 52000, fuel = 13000, wing = 122.6, span = 34, chord = 4.2, inertia = Vector3.new(4600000, 6300000, 2000000), lift_zero = 0.25, lift_slope = 5.5, stall_angle = 0.24, flap_lift = 1.2, oswald = 0.8, drag_zero = 0.022, flap_drag = 0.06, gear_drag = 0.015, thrust = 230000, propeller = false, burn = 2.2, spool = 5, pitch_zero = 0.03, pitch_stability = 1.1, pitch_damping = 20, elevator = 0.3, trim_power = 0.06, roll_damping = 0.5, aileron = 0.04, dihedral = 0.1, yaw_stability = 0.1, yaw_damping = 0.15, rudder = 0.03, side_force = 0.6, steering = 0.35, legs = {{at = Vector3.new(0, -3.6, -12.5), travel = 0.45, steers = true, brakes = false}, {at = Vector3.new(-3.8, -3.6, 1.2), travel = 0.45, steers = false, brakes = true}, {at = Vector3.new(3.8, -3.6, 1.2), travel = 0.45, steers = false, brakes = true}}, hard_points = {Vector3.new(0, -1.6, -18.5), Vector3.new(0, -0.5, 18), Vector3.new(-17, 0.8, 3), Vector3.new(17, 0.8, 3), Vector3.new(0, 6, 16)}, limit_speed = 180, limit_load = 2.5, limit_sink = 3, rotate = 140, approach = 140, cruise = 300, prop_speed = 0, afterburner = 1, wash = 0, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

function jet()
	return {plane = 2, empty = 9000, fuel = 3000, wing = 27.9, span = 9.45, chord = 3.45, inertia = Vector3.new(75674, 85552, 12875), lift_zero = 0.05, lift_slope = 4, stall_angle = 0.35, flap_lift = 0.3, oswald = 0.8, drag_zero = 0.021, flap_drag = 0.03, gear_drag = 0.012, thrust = 76000, propeller = false, afterburner = 1.65, burn = 2.5, spool = 3, pitch_zero = 0.01, pitch_stability = 0.6, pitch_damping = 6, elevator = 0.2, trim_power = 0.04, roll_damping = 0.3, aileron = 0.025, dihedral = 0.05, yaw_stability = 0.08, yaw_damping = 0.12, rudder = 0.02, side_force = 0.5, steering = 0.3, legs = {{at = Vector3.new(0, -2, -4.5), travel = 0.3, steers = true, brakes = false}, {at = Vector3.new(-1.2, -2, 0.6), travel = 0.3, steers = false, brakes = true}, {at = Vector3.new(1.2, -2, 0.6), travel = 0.3, steers = false, brakes = true}}, hard_points = {Vector3.new(0, 0, -8.5), Vector3.new(0, -0.6, 6.8), Vector3.new(-4.7, 0, 2), Vector3.new(4.7, 0, 2), Vector3.new(0, 3.2, 5.5)}, limit_speed = 400, limit_load = 9, limit_sink = 3.5, rotate = 150, approach = 160, cruise = 450, prop_speed = 0, wash = 0, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

@native local function Airport_along(self: {any}, way: number)
	local r: number = math.rad(self.heading)
	return Vector3.new(math.sin(r), 0, -math.cos(r)) * way
end

local function Airport_threshold(self: {any}, way: number)
	return self.centre - Airport_along(self, way) * studs(self.length / 2 - 30)
end

@native local function Airport_number(self: {any}, way: number)
	local facing: number = (self.heading + (if way == 1 then 0 else 180)) % 360
	local _2 = math.round(facing / 10)
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	local n: number = _2
	local shown: number = if n == 0 then 36 else n
	return if shown < 10 then `0{shown}` else `{shown}`
end

@native local function airports()
	return {{name = "Gull Bay", code = "GUL", centre = Vector3.new(0, 12, 0), heading = 90, length = 2400, width = 45}, {name = "Pine Ridge", code = "PNR", centre = Vector3.new(11000, 40, -7000), heading = 10, length = 1900, width = 45}, {name = "Coral Key", code = "CRK", centre = Vector3.new(-10000, 8, -9000), heading = 220, length = 1400, width = 45}}
end

local function runway_in_use(airport: {any}, wind: vector)
	return if vector.dot(Airport_along(airport, 1), wind) <= 0 then 1 else -1
end

@native local function nearest(at: vector)
	local all: {any} = airports()
	local best: number = 1

	for i: number, airport: {any} in all do
		if vector.magnitude(airport.centre - at) < vector.magnitude((all[best] or rivet_past_end(all, best)).centre - at) then
			best = i
		end
	end

	return best, metres(vector.magnitude((all[best] or rivet_past_end(all, best)).centre - at))
end

@native local function parked(frame: {any}, at: CFrame)
	return {frame = frame, at = at, fuel = frame.fuel, speed = Vector3.new(0, 0, 0), spin = Vector3.new(0, 0, 0), running = true, thrust = 0, gear = 1, flaps = 0, clock = 0, alpha = 0, airspeed = 0, load = 1, height = 1000, wheels = 0, stalling = false, overspeed = false, afterburner = false, touchdown = nil, wreck = nil}
end

@native local function fly(flight: {any}, controls: {any}, wind: vector, ground_, dt: number)
	if flight.wreck ~= nil then
		return
	end

	flight.clock = math.min(flight.clock + dt, 0.1)
	feel_height(flight, ground_)

	while flight.clock >= 0.004166666666666667 do
		flight.clock -= 0.004166666666666667
		step(flight, controls, wind, ground_)
	end

	check_hard_points(flight, ground_)
end

function feel_height(flight: {any}, ground_)
	local from: vector = flight.at.Position
	local reach: number = studs(300)
	local touch: {any}? = ground_(from, Vector3.new(0, -reach, 0))

	if touch ~= nil then
		flight.height = (from.Y - touch.at.Y) * 0.5
	else
		flight.height = 300
	end
end

local function lift_of(frame: {any}, alpha: number, flaps: number)
	local stall: number = frame.stall_angle - flaps * 0.03
	local frame_lift_zero: number = frame.lift_zero
	local frame_lift_slope: number = frame.lift_slope
	local frame_flap_lift: number = frame.flap_lift
	local straight: number = frame_lift_zero + frame_lift_slope * alpha + frame_flap_lift * flaps
	local plate: number = 1.1 * math.sin(2 * alpha)
	local past: number = math.clamp((math.abs(alpha) - stall) / 0.12, 0, 1)
	local top: number = frame_lift_zero + frame_lift_slope * stall * math.sign(alpha) + frame_flap_lift * flaps
	local before: number = if math.abs(alpha) > stall then top else straight
	return math.lerp(before, plate, past), past
end

@native local function to_world(cf: CFrame, v: vector)
	return cf.RightVector * v.X + cf.UpVector * v.Y - cf.LookVector * v.Z
end

@native local function to_body(cf: CFrame, v: vector)
	return Vector3.new(vector.dot(v, cf.RightVector), vector.dot(v, cf.UpVector), -vector.dot(v, cf.LookVector))
end

@native local function point_of(cf: CFrame, metres_: vector)
	return cf.Position + to_world(cf, metres_ / 0.5)
end

local function toward(value: number, goal: number, most: number)
	return if value < goal then math.min(value + most, goal) else math.max(value - most, goal)
end

@native function step(flight: {any}, controls: {any}, wind: vector, ground_)
	local frame: {any} = flight.frame
	local cf: CFrame = flight.at
	local right: vector = cf.RightVector
	local up: vector = cf.UpVector
	local ahead: vector = cf.LookVector
	local flight_fuel: number = flight.fuel
	local mass: number = Airframe_mass(frame, flight_fuel)
	local flight_gear: number = toward(flight.gear, if controls.gear_down then 1 else 0, 0.004166666666666667 / frame.gear_time)
	flight.gear = flight_gear
	local flight_flaps: number = toward(flight.flaps, math.clamp(controls.flaps, 0, 1), 0.004166666666666667 / frame.flap_time)
	flight.flaps = flight_flaps
	local wanted: number = if flight.running and flight_fuel > 0 then math.clamp(controls.throttle, 0, 1) else 0
	local flight_thrust: number = toward(flight.thrust, wanted, 0.004166666666666667 / frame.spool)
	flight.thrust = flight_thrust
	local rho: number = density(cf.Position.Y * 0.5)
	local air: vector = flight.speed - wind
	local v: number = vector.magnitude(air)
	local along: number = vector.dot(air, ahead)
	local across: number = vector.dot(air, right)
	local alpha: number = if v > 1 then math.atan2(-vector.dot(air, up), along) else 0
	local beta: number = if v > 1 then math.asin(math.clamp(across / v, -1, 1)) else 0
	local q: number = 0.5 * rho * v * v
	flight.alpha = alpha
	flight.airspeed = v
	local frame_span: number = frame.span
	local low: number = 16 * flight.height / frame_span
	local ground_effect: number = low * low / (1 + low * low)
	local lift: number, past: number = lift_of(frame, alpha, flight_flaps)
	flight.stalling = past > 0.25 and v > 5
	local induced: number = lift * lift / (math.pi * Airframe_aspect(frame) * frame.oswald) * (0.4 + 0.6 * ground_effect)
	local sideways: number = math.sin(alpha) ^ 2 * past
	local compress: number = math.clamp((v / 340 - 0.85) / 0.2, 0, 1) * 0.04
	local drag: number = frame.drag_zero + frame.flap_drag * flight_flaps + frame.gear_drag * flight_gear + induced + sideways + compress
	local force: vector = Vector3.new(0, -9.81 * mass, 0)

	if v > 1 then
		local wind_dir: vector = air / v
		local lift_dir: vector = vector.normalize(vector.cross(right, wind_dir))
		local frame_wing: number = frame.wing
		force = force + lift_dir * (q * frame_wing * lift)
		force = force - wind_dir * (q * frame_wing * drag)
		force = force - right * (q * frame_wing * frame.side_force * beta)
	end

	local thin: number = rho / 1.225
	local push: number = frame.thrust * flight_thrust * thin ^ 0.75
	local frame_afterburner: number = frame.afterburner
	local flight_afterburner: boolean = frame_afterburner > 1 and flight_thrust > 0.95
	flight.afterburner = flight_afterburner

	if frame.propeller then
		push = push * math.max(0.1, 1 - (along / frame.prop_speed) ^ 2)
	else
		push = push * (1 - 0.3 * math.clamp(along / 340, 0, 1))

		if flight_afterburner then
			push *= frame_afterburner
		end
	end

	force = force + ahead * push
	local burning: number = if flight_afterburner then frame.burn * 2.5 else frame.burn * flight_thrust
	flight.fuel = math.max(0, flight_fuel - (0.08 * frame.burn + burning) * 0.004166666666666667)
	local wash: number = frame.wash * flight_thrust
	local q_tail: number = q + 0.5 * rho * wash * wash
	local slow: number = math.max(v, 5)
	local flight_spin: vector = flight.spin
	local frame_chord: number = frame.chord
	local pitch_rate: number = flight_spin.X * frame_chord / (2 * slow)
	local yaw_rate: number = flight_spin.Y * frame_span / (2 * slow)
	local roll_rate: number = flight_spin.Z * frame_span / (2 * slow)
	local stable_alpha: number = math.clamp(alpha, -0.5, 0.5)
	local pitch: number = q * (frame.pitch_zero + frame.trim_power * controls.trim - frame.pitch_stability * stable_alpha - frame.pitch_damping * pitch_rate) + q_tail * frame.elevator * controls.pitch
	local yaw: number = q * (-frame.yaw_stability * beta - frame.yaw_damping * yaw_rate) - q_tail * frame.rudder * controls.yaw
	local roll: number = q * (frame.dihedral * beta - frame.roll_damping * roll_rate - frame.aileron * controls.roll * (1 - 0.6 * past))
	local frame_wing_: number = frame.wing
	local torque: vector = Vector3.new(pitch * frame_wing_ * frame_chord, yaw * frame_wing_ * frame_span, roll * frame_wing_ * frame_span)
	local aero_up: number = vector.dot(force, up) + 9.81 * mass * up.Y
	local wheel_force: vector, wheel_torque: vector = wheels(flight, controls, ground_)
	force += wheel_force
	torque += wheel_torque
	local flight_load: number = aero_up / (mass * 9.81)
	flight.load = flight_load
	local flight_speed: vector = flight.speed + force / mass * 0.004166666666666667
	flight.speed = flight_speed
	local frame_inertia: vector = frame.inertia
	local flight_spin_: vector = flight.spin + Vector3.new(torque.X / frame_inertia.X, torque.Y / frame_inertia.Y, torque.Z / frame_inertia.Z) * 0.004166666666666667
	flight.spin = flight_spin_
	local turn: number = vector.magnitude(flight_spin_) * 0.004166666666666667
	local moved: vector = flight_speed * 0.008333333333333333

	if turn > 1e-9 then
		flight.at = cf * CFrame.fromAxisAngle(vector.normalize(flight_spin_), turn) + moved
	else
		flight.at = cf + moved
	end

	local frame_limit_speed: number = frame.limit_speed
	flight.overspeed = v > frame_limit_speed

	if v > frame_limit_speed * 1.2 or math.abs(flight_load) > frame.limit_load * 1.5 then
		flight.wreck = 3
	end
end

@native function wheels(flight: {any}, controls: {any}, ground_)
	local force: vector = Vector3.new(0, 0, 0)
	local torque: vector = Vector3.new(0, 0, 0)
	local frame: {any} = flight.frame
	local touching: number = 0

	if flight.gear < 0.99 or flight.height > 30 then
		flight.wheels = 0
		return force, torque
	end

	local cf: CFrame = flight.at
	local up: vector = cf.UpVector
	local spin: vector = to_world(cf, flight.spin)
	local stiff: number, damp: number = Airframe_spring(frame)

	for _, leg: {any} in frame.legs do
		local bottom: vector = point_of(cf, leg.at)
		local leg_travel: number = leg.travel
		local from: vector = bottom + up * studs(leg_travel + 0.5)
		local touch: {any} = ground_(from, up * -studs(leg_travel + 0.5))

		if touch == nil then
			continue
		end

		local leg_travel_: number = leg.travel
		local touch_at: vector = touch.at
		local squeezed: number = leg_travel_ + 0.5 - vector.magnitude(from - touch_at) * 0.5

		if squeezed <= 0 then
			continue
		end

		if touch.water then
			flight.wreck = 1
			continue
		end

		touching += 1
		local arm: vector = (touch_at - cf.Position) * 0.5
		local flight_speed_: vector = flight.speed
		local moving: vector = flight_speed_ + vector.cross(spin, arm)
		local n: vector = touch.normal
		local closing: number = -vector.dot(moving, n)

		if closing > frame.limit_sink then
			flight.wreck = 2
		end

		local hold: number = math.max(0, stiff * math.min(squeezed, leg_travel_) + damp * closing)
		local bottomed: number = math.max(0, squeezed - leg_travel_) * stiff * 20
		local normal: number = hold + bottomed
		local steer_: number = if leg.steers then controls.yaw * frame.steering / (1 + vector.magnitude(flight_speed_) / 15) else 0
		local pointing: vector = to_world(cf, Vector3.new(math.sin(steer_), 0, -math.cos(steer_)))
		local rolling_dir: vector = vector.normalize(pointing - n * vector.dot(pointing, n))
		local side_dir: vector = vector.cross(rolling_dir, n)
		local roll_speed: number = vector.dot(moving, rolling_dir)
		local side_speed: number = vector.dot(moving, side_dir)
		local braking: number = if leg.brakes then frame.braking * math.clamp(controls.brakes, 0, 1) else 0
		local push: vector = n * normal - rolling_dir * ((frame.rolling + braking) * normal * math.clamp(roll_speed / 0.3, -1, 1)) - side_dir * (frame.grip * normal * math.clamp(side_speed / 0.3, -1, 1))
		force += push
		torque = torque + to_body(cf, vector.cross(arm, push))
	end

	if touching > 0 and flight.wheels == 0 and flight.touchdown == nil then
		local flight_speed__: vector = flight.speed
		flight.touchdown = {sink = -flight_speed__.Y, speed = vector.magnitude(Vector3.new(flight_speed__.X, 0, flight_speed__.Z)), at = cf.Position}
	end

	flight.wheels = touching
	return force, torque
end

@native function check_hard_points(flight: {any}, ground_)
	if flight.height > 40 or flight.wreck ~= nil then
		return
	end

	local cf: CFrame = flight.at
	local gear_up: boolean = flight.gear < 0.99

	for _, point: vector in flight.frame.hard_points do
		local tip: vector = point_of(cf, point)
		local cf_Position: vector = cf.Position
		local touch: {any}? = ground_(cf_Position, tip - cf_Position)

		if touch ~= nil then
			flight.wreck = if touch.water then 1 else 0
			return
		end
	end

	if gear_up then
		local belly: vector = point_of(cf, (flight.frame.legs[2] or rivet_past_end(flight.frame.legs, 2)).at)
		local cf_Position_: vector = cf.Position

		if ground_(cf_Position_, belly - cf_Position_) ~= nil then
			flight.wreck = 0
		end
	end
end

local GATE: Color3 = Color3.fromRGB(255, 120, 40)
local PANEL: Color3 = Color3.fromRGB(16, 22, 30)
local INK: Color3 = Color3.fromRGB(230, 236, 240)
local DIM: Color3 = Color3.fromRGB(140, 150, 160)
local GOOD: Color3 = Color3.fromRGB(110, 220, 130)
local WARN: Color3 = Color3.fromRGB(255, 180, 60)
local ALARM: Color3 = Color3.fromRGB(255, 80, 70)
local SKY: Color3 = Color3.fromRGB(70, 140, 210)
local EARTH: Color3 = Color3.fromRGB(140, 100, 60)

local function hold_up(shell)
	local shell_Body = rivet_child_sure(shell, "Body")
	rivet_child_sure(shell_Body, "Hold").Force = Vector3.new(0, shell_Body.AssemblyMass * workspace.Gravity, 0)
end

local function probe_of(world)
	local look: RaycastParams = RaycastParams.new()
	look.FilterType = Enum.RaycastFilterType.Include
	look.FilterDescendantsInstances = {world}

	local function _3(from: vector, toward__: vector)
		local hit: RaycastResult = workspace:Raycast(from, toward__, look)

		if hit == nil then
			return nil
		end

		return {at = hit.Position, normal = hit.Normal, water = hit.Instance.Name == "Sea"}
	end

	return _3
end

local note: string = ""
local notes: number = 0

local function tell(text: string)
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

local function Logbook_hours(self: {any})
	local _4 = math.round(self.flown / 360)
	if _4 * 0 ~= 0 then rivet_whole("math.round") end
	return _4 / 10
end

local weather: {any} = {wind = Vector3.new(-5, 0, 1), gusts = 1.5, seed = 0.5}

local function synced_weather(value: {any})
	weather = value
	rivet_show(rivet_shows[2])
end

remote_synced_weather.OnClientEvent:Connect(rivet_thread("remote `synced_weather`", function(...)
	synced_weather(rivet_unpack.synced_weather(...))
end, true))

@native local function wind_at(air: {any}, at: vector, now: number)
	local height: number = math.max(metres(at.Y), 0)
	local grows: number = 1 + math.min(height, 1500) / 1500
	local air_seed: number = air.seed
	local gust: vector = Vector3.new(math.noise(now * 0.35, air_seed, 0.5), math.noise(now * 0.5, air_seed, 3.5) * 0.3, math.noise(now * 0.35, air_seed, 7.5))
	return air.wind * grows + gust * air.gusts * 2
end

local function wind_from(air: {any})
	local from: vector = -air.wind
	local _5 = math.round(math.deg(math.atan2(from.X, -from.Z)) + 360) % 360
	if _5 * 0 ~= 0 then rivet_whole("math.round") end
	return _5
end

local function repair_cost(plane: number)
	return 100 + Plane_price(plane) // 10
end

local function View_next(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 2
	else
		return 0
	end
end

local flying: boolean = false
local readout: {any} = {plane = "", airspeed = 0, altitude = 0, above_ground = 0, climb = 0, heading = 0, pitch = 0, bank = 0, power = 0, afterburner = false, flaps = 0, gear = 1, fuel = 1, load = 1, alpha = 0, trim = 0, braking = false, parking = true, stalling = false, overspeed = false, sinking_fast = false, gear_warning = false, approach = {airport = "", code = "", runway = "", bearing = 0, distance = 0, above_path = 0, lined_up = false}}
local view: number = 0
local parking: boolean = true
local controls: {any} = {throttle = 0, pitch = 0, roll = 0, yaw = 0, flaps = 0, gear_down = true, brakes = 0, trim = 0}

local function heading_of(direction: vector)
	local _6 = math.round(math.deg(math.atan2(direction.X, -direction.Z)) + 360) % 360
	if _6 * 0 ~= 0 then rivet_whole("math.round") end
	return _6
end

local function destination(at: vector, job_to: number)
	local all: {any} = airports()

	if job_to > 0 then
		return all[job_to] or rivet_past_end(all, job_to)
	end

	local near: number, _ = nearest(at)
	return all[near] or rivet_past_end(all, near)
end

local function approach_to(airport: {any}, at: vector, facing: vector, wind: vector)
	local way: number = runway_in_use(airport, wind)
	local threshold: vector = Airport_threshold(airport, way)
	local to: vector = threshold - at
	local flat_: vector = Vector3.new(to.X, 0, to.Z)
	local flat_Magnitude: number = vector.magnitude(flat_)
	local distance: number = metres(flat_Magnitude)
	local along: vector = Airport_along(airport, way)
	local behind: boolean = flat_Magnitude > 1 and vector.dot(vector.normalize(flat_), along) > 0.9
	local pointing: vector = Vector3.new(facing.X, 0, facing.Z)
	local lined_up: boolean = behind and vector.magnitude(pointing) > 0.1 and vector.dot(vector.normalize(pointing), along) > 0.85 and distance < 12000
	local path: number = distance * math.tan(math.rad(3))
	return {airport = airport.name, code = airport.code, runway = Airport_number(airport, way), bearing = heading_of(flat_), distance = distance, above_path = feet(metres(at.Y - threshold.Y) - path), lined_up = lined_up}
end

local function read(flight: {any}, job_to: number, wind: vector)
	local cf: CFrame = flight.at
	local look: vector = cf.LookVector
	local frame: {any} = flight.frame
	local climb: number = feet_per_minute(flight.speed.Y)
	local flight_height: number = flight.height
	local low: boolean = flight_height < 150
	local cf_Position__: vector = cf.Position
	local flight_thrust_: number = flight.thrust
	local flight_gear_: number = flight.gear
	return {plane = Plane_title(frame.plane), airspeed = knots(flight.airspeed), altitude = feet(metres(cf_Position__.Y)), above_ground = feet(flight_height), climb = climb, heading = heading_of(look), pitch = math.deg(math.asin(math.clamp(look.Y, -1, 1))), bank = math.deg(math.atan2(-cf.RightVector.Y, cf.UpVector.Y)), power = flight_thrust_, afterburner = flight.afterburner, flaps = flight.flaps, gear = flight_gear_, fuel = flight.fuel / frame.fuel, load = flight.load, alpha = math.deg(flight.alpha), trim = controls.trim, braking = controls.brakes > 0, parking = parking, stalling = flight.stalling, overspeed = flight.overspeed, sinking_fast = low and climb < -1500 and flight.wheels == 0, gear_warning = low and flight_gear_ < 1 and flight_thrust_ < 0.3 and flight.wheels == 0, approach = approach_to(destination(cf_Position__, job_to), cf_Position__, look, wind)}
end

local function toward_(value: number, goal: number, most: number)
	return if value < goal then math.min(value + most, goal) else math.max(value - most, goal)
end

local function steer(flight: {any}, dt: number)
	local stick: Vector2 = input_Stick_actions.stick:GetState()
	controls.pitch = toward_(controls.pitch, -stick.Y, dt * 3)
	controls.roll = toward_(controls.roll, stick.X, dt * 4)
	controls.yaw = toward_(controls.yaw, input_Stick_actions.rudder:GetState(), dt * 3)
	local controls_throttle: number = math.clamp(controls.throttle + input_Stick_actions.power:GetState() * dt * 0.5, 0, 1)
	controls.throttle = controls_throttle

	if parking and controls_throttle > 0.33 then
		parking = false
	end

	controls.trim = math.clamp(controls.trim + input_Stick_actions.trim:GetState() * dt * 0.4, -1, 1)
	controls.brakes = if parking or input_Stick_actions.brakes:GetState() then 1 else 0
	local flight_wheels: number = flight.wheels

	if flight_wheels > 0 then
		controls.gear_down = true
	end

	if parking and flight_wheels == 3 and vector.magnitude(flight.speed) < 0.5 then
		local flight_frame: {any} = flight.frame
		local flight_frame_fuel: number = flight_frame.fuel
		flight.fuel = math.min(flight_frame_fuel, flight.fuel + flight_frame_fuel * 0.05 * dt)
	end
end

local function camera_for(flight: {any}, shell, camera, dt: number)
	local frame: {any} = flight.frame
	local size: number = studs(frame.span)
	local at: CFrame = rivet_child_sure(shell, "Body").CFrame
	local goal: CFrame
	local _7 = view

	if _7 == 0 then
		goal = at * CFrame.new(0, size * 0.22 + 4, size * 0.9 + 16)
	elseif _7 == 2 then
		goal = at * CFrame.new(0, size * 0.5 + 10, size * 2.4 + 40)
	else
		goal = rivet_child_sure(shell, "Seat").CFrame * CFrame.new(0, 4.4, 0)
	end

	if view == 1 then
		camera.CFrame = goal
	else
		local looking: CFrame = CFrame.lookAt(goal.Position, at.Position + at.LookVector * size * 0.5, at.UpVector)
		camera.CFrame = camera.CFrame:Lerp(looking, 1 - math.exp(-dt * 8))
	end
end

local function take(craft, shell)
	local frame: {any} = Plane_frame(rivet_Craft_plane(craft))
	local flight: {any} = parked(frame, rivet_child_sure(shell, "Body").CFrame)
	local world = workspace:FindFirstChild("World")

	if world == nil then
		return
	end

	local probe = probe_of(world)
	local camera = workspace.CurrentCamera

	if camera == nil then
		return
	end

	local reported: boolean = false
	controls.throttle = 0
	controls.flaps = 0
	controls.gear_down = true
	controls.trim = 0
	parking = true
	flying = true
	rivet_show(rivet_shows[3])
	camera.CameraType = Enum.CameraType.Scriptable

	rivet_until(RunService.PreSimulation:Connect(rivet_thread("`on` at cockpit.rivet:241", @native function(dt: number)
		if rivet_child_sure(shell, "Body").Anchored or reported then
			return
		end

		local wind: vector = wind_at(weather, flight.at.Position, time())
		steer(flight, dt)
		fly(flight, controls, wind, probe, dt)
		local wreck: number? = flight.wreck

		if wreck ~= nil then
			reported = true
			local _8 = buffer.create(1)
			buffer.writeu8(_8, 0, wreck)
			remote_crashed:FireServer(_8)
			return
		end

		rivet_child_sure(shell, "Body").CFrame = flight.at
		rivet_child_sure(shell, "Body").AssemblyLinearVelocity = flight.speed / 0.5
		rivet_child_sure(shell, "Body").AssemblyAngularVelocity = to_world(flight.at, flight.spin)
		hold_up(shell)
		local _10
		local it_: {any}? = Pilot.record.job

		if it_ ~= nil then
			_10 = it_.to
		else
			_10 = nil
		end

		local _9 = _10

		if _9 == nil then
			_9 = 0
		end

		readout = read(flight, _9, weather.wind)
		rivet_show(rivet_shows[4])
	end, true)), craft)

	rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at cockpit.rivet:263", @native function(dt: number)
		camera_for(flight, shell, camera, dt)
	end, true)), craft)

	craft.Destroying:Connect(rivet_thread("`on` at cockpit.rivet:267", function()
		flying = false
		rivet_show(rivet_shows[3])
		camera.CameraType = Enum.CameraType.Custom
	end, true))
end

do
	local function _11()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")

		rivet_tag_signal("Craft", "Model", true):Connect(rivet_thread("`on` at cockpit.rivet:276", function(craft)
			if rivet_Craft_pilot(craft) ~= me then
				return
			end

			local shell = rivet_wait_kids(craft, nil, rivet_kids_Shell, "cockpit.rivet:281")

			if shell == nil then
				return
			end

			take(craft, shell)
		end))

		input_Stick_actions.flaps.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:285", function()
			local controls_flaps: number = controls.flaps
			controls.flaps = if controls_flaps < 0.25 then 0.5 else if controls_flaps < 0.75 then 1 else 0
		end, true))

		input_Stick_actions.gear.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:289", function()
			controls.gear_down = not controls.gear_down
		end, true))

		input_Stick_actions.parking.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:293", function()
			parking = not parking
		end, true))

		input_Stick_actions.camera.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:297", function()
			view = View_next(view)
		end, true))
	end

	_11()
end

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _12 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _12 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _12
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _13 = math.floor(math.max(seconds, 0) + 1e-6)
	if _13 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_13)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _14 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _14 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_14 / scale, places)
end

@native local function clock_since(start: number, places: number)
	return clock((rivet_clock or workspace:GetServerTimeNow()) - start, places)
end

@native local function gates()
	return {Vector3.new(3200, 140, 0), Vector3.new(4400, 200, 1600), Vector3.new(3000, 170, 2800), Vector3.new(1200, 140, 2600), Vector3.new(-800, 200, 2700), Vector3.new(-2800, 240, 1800), Vector3.new(-3800, 180, 0), Vector3.new(-2800, 140, -1800), Vector3.new(-800, 110, -1900), Vector3.new(1200, 90, -1800), Vector3.new(3000, 70, -600)}
end

local function language_of_locale(locale: string)
	local id: string = string.lower(locale)

	if id == "zh-cn" or string.sub(id, 1, 6) == "zh-cn-" then
		return 7
	end

	if id == "zh-hans" or string.sub(id, 1, 8) == "zh-hans-" then
		return 7
	end

	if id == "zh-sg" or string.sub(id, 1, 6) == "zh-sg-" then
		return 7
	end

	if id == "zh-tw" or string.sub(id, 1, 6) == "zh-tw-" then
		return 8
	end

	if id == "zh-hant" or string.sub(id, 1, 8) == "zh-hant-" then
		return 8
	end

	if id == "zh-hk" or string.sub(id, 1, 6) == "zh-hk-" then
		return 8
	end

	if id == "zh-mo" or string.sub(id, 1, 6) == "zh-mo-" then
		return 8
	end

	local head: string = string.match(id, "^%a+") or ""

	if head == "sq" then
		return 0
	elseif head == "ar" then
		return 1
	elseif head == "bn" then
		return 2
	elseif head == "nb" or head == "no" then
		return 3
	elseif head == "bs" then
		return 4
	elseif head == "bg" then
		return 5
	elseif head == "my" then
		return 6
	elseif head == "zh" then
		return 7
	elseif head == "hr" then
		return 9
	elseif head == "cs" then
		return 10
	elseif head == "da" then
		return 11
	elseif head == "nl" then
		return 12
	elseif head == "en" then
		return 13
	elseif head == "et" then
		return 14
	elseif head == "fil" or head == "tl" then
		return 15
	elseif head == "fi" then
		return 16
	elseif head == "fr" then
		return 17
	elseif head == "ka" then
		return 18
	elseif head == "de" then
		return 19
	elseif head == "el" then
		return 20
	elseif head == "hi" then
		return 21
	elseif head == "hu" then
		return 22
	elseif head == "id" then
		return 23
	elseif head == "it" then
		return 24
	elseif head == "ja" then
		return 25
	elseif head == "kk" then
		return 26
	elseif head == "km" then
		return 27
	elseif head == "ko" then
		return 28
	elseif head == "lv" then
		return 29
	elseif head == "lt" then
		return 30
	elseif head == "ms" then
		return 31
	elseif head == "pl" then
		return 32
	elseif head == "pt" then
		return 33
	elseif head == "ro" then
		return 34
	elseif head == "ru" then
		return 35
	elseif head == "sr" then
		return 36
	elseif head == "si" then
		return 37
	elseif head == "sk" then
		return 38
	elseif head == "sl" then
		return 39
	elseif head == "es" then
		return 40
	elseif head == "sv" then
		return 41
	elseif head == "th" then
		return 42
	elseif head == "tr" then
		return 43
	elseif head == "uk" then
		return 44
	elseif head == "vi" then
		return 45
	else
		return nil
	end
end

local function decimal_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return "."
	else
		return ","
	end
end

local function group_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return ","
	elseif language == 4 or language == 9 or language == 11 or language == 12 or language == 19 or language == 20 or language == 23 or language == 24 or language == 33 or language == 34 or language == 36 or language == 39 or language == 40 or language == 43 or language == 45 then
		return "."
	elseif language == 17 then
		return utf8.char(8239)
	else
		return utf8.char(160)
	end
end

local function grouping(language: number)
	if language == 0 or language == 5 or language == 14 or language == 18 or language == 22 or language == 24 or language == 29 or language == 32 or language == 39 or language == 40 then
		return 3, 3, 5
	elseif language == 2 or language == 21 then
		return 3, 2, 4
	else
		return 3, 3, 4
	end
end

@native local function commas(digits: string, language: number)
	local first: number, rest: number, least: number = grouping(language)
	local size: number = string.len(digits)

	if size < least then
		return digits
	end

	local sign: string = group_sign(language)
	local text: string = string.sub(digits, size - first + 1)
	local at: number = size - first

	while at > 0 do
		local from: number = math.max(at - rest + 1, 1)
		text = string.sub(digits, from, at) .. sign .. text
		at = from - 1
	end

	return text
end

local function grouped(n: number, places: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local text: string = string.format(`%.{places}f`, math.abs(n))
	local _15 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _15[1], _15[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else decimal_sign(language) .. string.sub(part, 2)
	return sign .. commas(whole, language) .. fraction
end

local function language_of(player)
	return language_of_locale(player.LocaleId) or 13
end

function rivet_top.language_here()
	return language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
end

local menu_open: boolean = true
local board_: {any} = {}

local function label(text: string, at: UDim2, size: UDim2, color: Color3)
	local _16 = Instance.new("TextLabel")
	_16.Text = text
	_16.Position = at
	_16.Size = size
	_16.BackgroundTransparency = 1
	_16.TextColor3 = color
	_16.TextScaled = true
	_16.Font = Enum.Font.RobotoMono
	return _16
end

local function panel(at: UDim2, size: UDim2)
	local frame_ = Instance.new("Frame")
	frame_.Position = at
	frame_.Size = size
	frame_.BackgroundColor3 = PANEL
	frame_.BackgroundTransparency = 0.25

	do
		do
			local _17 = Instance.new("UICorner")
			_17.CornerRadius = UDim.new(0, 8)
			_17.Parent = frame_
		end

		do
			local _18 = Instance.new("UIPadding")
			_18.PaddingLeft = UDim.new(0, 8)
			_18.PaddingRight = UDim.new(0, 8)
			_18.PaddingTop = UDim.new(0, 6)
			_18.PaddingBottom = UDim.new(0, 6)
			_18.Parent = frame_
		end
	end

	return frame_
end

local function signed(n: number)
	local _19 = math.round(n)
	if _19 * 0 ~= 0 then rivet_whole("math.round") end
	local whole: number = _19
	return if whole > 0 then `+{whole}` else `{whole}`
end

local function gear_text(gear: number)
	return if gear >= 0.99 then "DOWN" else if gear <= 0.01 then "UP" else "MOVING"
end

local function power_text(r: {any})
	local _20 = math.round(r.power * 100)
	if _20 * 0 ~= 0 then rivet_whole("math.round") end
	local percent: number = _20
	return if r.afterburner then `{percent}% AB` else `{percent}%`
end

local function path_text(r: {any})
	local a: {any} = r.approach
	local _21 = math.round(a.distance / 100)
	if _21 * 0 ~= 0 then rivet_whole("math.round") end
	local km: number = _21 / 10
	local to: string = `{a.code} RWY {a.runway}  {a.bearing}°  {km} km`

	if not a.lined_up then
		return to
	end

	local _22 = math.round(a.above_path / 10) * 10
	if _22 * 0 ~= 0 then rivet_whole("math.round") end
	local off: number = _22
	return if math.abs(off) < 60 then to .. "  ON PATH" else if off > 0 then `{to}  {off} ft HIGH` else `{to}  {-off} ft LOW`
end

local function horizon()
	local frame__ = Instance.new("Frame")
	frame__.AnchorPoint = Vector2.new(0.5, 0.5)
	frame__.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame__.Size = UDim2.new(0, 220, 0, 220)
	frame__.BackgroundTransparency = 1
	frame__.ClipsDescendants = true

	do
		do
			local _23 = Instance.new("UICorner")
			_23.CornerRadius = UDim.new(0.5, 0)
			_23.Parent = frame__
		end

		local frame___ = Instance.new("Frame")
		frame___.AnchorPoint = Vector2.new(0.5, 0.5)

		local function _24()
			frame___.Position = UDim2.new(0.5, 0, 0.5, math.clamp(readout.pitch, -40, 40) * 4)
		end

		rivet_follow(frame___, _24, rivet_shows[4])
		frame___.Size = UDim2.new(0, 700, 0, 700)

		local function _25()
			frame___.Rotation = -readout.bank
		end

		rivet_follow(frame___, _25, rivet_shows[4])
		frame___.BackgroundColor3 = SKY
		frame___.BackgroundTransparency = 0.55

		do
			do
				local _26 = Instance.new("Frame")
				_26.Position = UDim2.new(0, 0, 0.5, 0)
				_26.Size = UDim2.new(1, 0, 0.5, 0)
				_26.BackgroundColor3 = EARTH
				_26.BackgroundTransparency = 0.1
				_26.BorderSizePixel = 0
				_26.Parent = frame___
			end

			do
				local _27 = Instance.new("Frame")
				_27.Position = UDim2.new(0, 0, 0.5, -1)
				_27.Size = UDim2.new(1, 0, 0, 2)
				_27.BackgroundColor3 = INK
				_27.BorderSizePixel = 0
				_27.Parent = frame___
			end
		end

		frame___.Parent = frame__

		do
			local _28 = Instance.new("Frame")
			_28.AnchorPoint = Vector2.new(0.5, 0.5)
			_28.Position = UDim2.new(0.5, 0, 0.5, 0)
			_28.Size = UDim2.new(0, 90, 0, 4)
			_28.BackgroundColor3 = WARN
			_28.BorderSizePixel = 0
			_28.Parent = frame__
		end

		do
			local _29 = Instance.new("Frame")
			_29.AnchorPoint = Vector2.new(0.5, 0.5)
			_29.Position = UDim2.new(0.5, 0, 0.5, 0)
			_29.Size = UDim2.new(0, 8, 0, 8)
			_29.BackgroundColor3 = WARN
			_29.BorderSizePixel = 0
			_29.Parent = frame__
		end
	end

	return frame__
end

local function warning(text: string)
	local _30 = Instance.new("TextLabel")
	_30.Text = text
	_30.Size = UDim2.new(1, 0, 0, 30)
	_30.BackgroundColor3 = ALARM
	_30.TextColor3 = INK
	_30.TextScaled = true
	_30.Font = Enum.Font.GothamBlack
	return _30
end

local function warnings()
	local out: {any} = {}

	if readout.stalling then
		table.insert(out, "STALL")
	end

	if readout.overspeed then
		table.insert(out, "OVERSPEED")
	end

	if readout.sinking_fast then
		table.insert(out, "PULL UP")
	end

	if readout.gear_warning then
		table.insert(out, "GEAR")
	end

	if readout.fuel < 0.15 then
		table.insert(out, "FUEL")
	end

	return out
end

local function status_text()
	local r: {any} = readout
	local brake: string = if r.parking then "  PARK" else if r.braking then "  BRAKE" else ""
	local _31 = r.plane
	local _32 = power_text(r)
	local _33 = math.round(r.flaps * 100)
	if _33 * 0 ~= 0 then rivet_whole("math.round") end
	local _34 = _33
	local _35 = gear_text(r.gear)
	local _36 = math.round(r.fuel * 100)
	if _36 * 0 ~= 0 then rivet_whole("math.round") end
	return `{_31}  PWR {_32}  FLAPS {_34}%  GEAR {_35}  FUEL {_36}%  TRIM {signed(r.trim * 100)}{brake}`
end

local function instruments()
	local frame____ = Instance.new("Frame")
	frame____.Size = UDim2.new(1, 0, 1, 0)
	frame____.BackgroundTransparency = 1

	local function _37()
		frame____.Visible = flying
	end

	rivet_follow(frame____, _37, rivet_shows[3])

	do
		horizon().Parent = frame____
		local frame_____ = panel(UDim2.new(0.5, -360, 0.5, -70), UDim2.new(0, 130, 0, 140))

		do
			label("SPD kt", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0.2, 0), DIM).Parent = frame_____

			do
				local _38 = Instance.new("TextLabel")

				local function _39()
					local _40 = math.round(readout.airspeed)
					if _40 * 0 ~= 0 then rivet_whole("math.round") end
					_38.Text = `{_40}`
				end

				rivet_follow(_38, _39, rivet_shows[4])
				_38.Position = UDim2.new(0, 0, 0.2, 0)
				_38.Size = UDim2.new(1, 0, 0.45, 0)
				_38.BackgroundTransparency = 1

				local function _41()
					if readout.overspeed or readout.stalling then
						_38.TextColor3 = ALARM
					else
						_38.TextColor3 = INK
					end
				end

				rivet_follow(_38, _41, rivet_shows[4])
				_38.TextScaled = true
				_38.Font = Enum.Font.RobotoMono
				_38.Parent = frame_____
			end

			do
				local _42 = Instance.new("TextLabel")

				local function _43()
					local _44 = math.round(readout.alpha)
					if _44 * 0 ~= 0 then rivet_whole("math.round") end
					local _45 = _44
					local _46 = math.round(readout.load * 10)
					if _46 * 0 ~= 0 then rivet_whole("math.round") end
					_42.Text = `AOA {_45}°  {_46 / 10} g`
				end

				rivet_follow(_42, _43, rivet_shows[4])
				_42.Position = UDim2.new(0, 0, 0.7, 0)
				_42.Size = UDim2.new(1, 0, 0.25, 0)
				_42.BackgroundTransparency = 1
				_42.TextColor3 = DIM
				_42.TextScaled = true
				_42.Font = Enum.Font.RobotoMono
				_42.Parent = frame_____
			end
		end

		frame_____.Parent = frame____
		local frame______ = panel(UDim2.new(0.5, 230, 0.5, -70), UDim2.new(0, 150, 0, 140))

		do
			label("ALT ft", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0.2, 0), DIM).Parent = frame______

			do
				local _47 = Instance.new("TextLabel")

				local function _48()
					local _49 = math.round(readout.altitude)
					if _49 * 0 ~= 0 then rivet_whole("math.round") end
					_47.Text = grouped(_49, 0, 13)
				end

				rivet_follow(_47, _48, rivet_shows[4])
				_47.Position = UDim2.new(0, 0, 0.2, 0)
				_47.Size = UDim2.new(1, 0, 0.45, 0)
				_47.BackgroundTransparency = 1
				_47.TextColor3 = INK
				_47.TextScaled = true
				_47.Font = Enum.Font.RobotoMono
				_47.Parent = frame______
			end

			do
				local _50 = Instance.new("TextLabel")

				local function _51()
					_50.Text = "VS " .. signed(readout.climb)
				end

				rivet_follow(_50, _51, rivet_shows[4])
				_50.Position = UDim2.new(0, 0, 0.7, 0)
				_50.Size = UDim2.new(1, 0, 0.25, 0)
				_50.BackgroundTransparency = 1

				local function _52()
					if readout.sinking_fast then
						_50.TextColor3 = ALARM
					else
						_50.TextColor3 = DIM
					end
				end

				rivet_follow(_50, _52, rivet_shows[4])
				_50.TextScaled = true
				_50.Font = Enum.Font.RobotoMono
				_50.Parent = frame______
			end
		end

		frame______.Parent = frame____
		local frame_______ = panel(UDim2.new(0.5, -70, 0, 12), UDim2.new(0, 140, 0, 46))

		do
			do
				local _53 = Instance.new("TextLabel")

				local function _54()
					_53.Text = `HDG {readout.heading}°`
				end

				rivet_follow(_53, _54, rivet_shows[4])
				_53.Position = UDim2.new(0, 0, 0, 0)
				_53.Size = UDim2.new(1, 0, 1, 0)
				_53.BackgroundTransparency = 1
				_53.TextColor3 = INK
				_53.TextScaled = true
				_53.Font = Enum.Font.RobotoMono
				_53.Parent = frame_______
			end
		end

		frame_______.Parent = frame____
		local frame________ = panel(UDim2.new(0.5, -380, 1, -96), UDim2.new(0, 760, 0, 40))

		do
			do
				local _55 = Instance.new("TextLabel")

				local function _56()
					_55.Text = status_text()
				end

				rivet_follow(_55, _56, rivet_shows[4])
				_55.Position = UDim2.new(0, 0, 0, 0)
				_55.Size = UDim2.new(1, 0, 1, 0)
				_55.BackgroundTransparency = 1
				_55.TextColor3 = INK
				_55.TextScaled = true
				_55.Font = Enum.Font.RobotoMono
				_55.Parent = frame________
			end
		end

		frame________.Parent = frame____
		local frame_________ = panel(UDim2.new(0.5, -300, 1, -146), UDim2.new(0, 600, 0, 40))

		do
			do
				local _57 = Instance.new("TextLabel")

				local function _58()
					_57.Text = path_text(readout)
				end

				rivet_follow(_57, _58, rivet_shows[4])
				_57.Position = UDim2.new(0, 0, 0, 0)
				_57.Size = UDim2.new(1, 0, 1, 0)
				_57.BackgroundTransparency = 1

				local function _59()
					if readout.approach.lined_up then
						_57.TextColor3 = GOOD
					else
						_57.TextColor3 = INK
					end
				end

				rivet_follow(_57, _59, rivet_shows[4])
				_57.TextScaled = true
				_57.Font = Enum.Font.RobotoMono
				_57.Parent = frame_________
			end
		end

		frame_________.Parent = frame____
		local frame__________ = Instance.new("Frame")
		frame__________.AnchorPoint = Vector2.new(0.5, 0)
		frame__________.Position = UDim2.new(0.5, 0, 0, 90)
		frame__________.Size = UDim2.new(0, 220, 0, 200)
		frame__________.BackgroundTransparency = 1

		do
			do
				local _60 = Instance.new("UIListLayout")
				_60.Padding = UDim.new(0, 4)
				_60.Parent = frame__________
			end

			@native local function _61()
				local function _62(text: string, _63)
					local _64 = warning(text)
					_64.Parent = frame__________
					rivet_made(_63, _64)
				end

				for _, text: string in warnings() do
					rivet_row(text, _62)
				end
			end

			rivet_rows(frame__________, _61, true, "deep", rivet_shows[4])
		end

		frame__________.Parent = frame____
	end

	return frame____
end

@native local function job_text()
	local job: {any} = Pilot.record.job

	if job == nil then
		return ""
	end

	local _65 = airports()
	local _66 = job.to
	local to: {any} = _65[_66] or rivet_past_end(_65, _66)
	return `{job.load} aboard to {to.name} ({to.code}) for {job.pay}, {clock_to(job.due, 0)} left`
end

@native local function ring_text()
	local next_: number = Pilot.record.ring_next
	return if next_ == 0 then "" else if next_ == 1 then "Ring course: fly through gate 1 east of Gull Bay" else `Ring course: gate {next_} of {#gates()}, {clock_since(Pilot.record.ring_started, 1)}`
end

local function landing_text()
	local l: {any} = Pilot.record.landing

	if l == nil then
		return ""
	end

	local where: string = if l.on_runway then "runway " .. l.runway .. " at " .. l.airport else "off the runway at " .. l.airport
	local _67 = l.grade
	local _68 = math.round(l.sink)
	if _68 * 0 ~= 0 then rivet_whole("math.round") end
	local _69 = _68
	local _70 = math.round(math.abs(l.off_centre))
	if _70 * 0 ~= 0 then rivet_whole("math.round") end
	local _71 = _70
	local _72 = math.round(l.down)
	if _72 * 0 ~= 0 then rivet_whole("math.round") end
	return `Last landing, {where}: {_67}. {_69} ft/min, {_71} m off centre, {_72} m in`
end

local function hint_text()
	return if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then "Left stick fly  LB/RB rudder  LT/RT power  X flaps  Y gear  B brakes  D-pad trim/park  R3 camera  Start menu" else "W/S pitch  A/D roll  Q/E rudder  R/F power  V flaps  G gear  B brakes  P parking brake  ,/. trim  C camera  M menu"
end

local function book_text()
	local book: {any} = Logbook.record
	return `Money {grouped(book.money, 0, 13)}   Hours {Logbook_hours(book)}   Landings {book.landings}   Best {book.best_grade}   Jobs {book.jobs}`
end

local function plane_text(plane: number)
	return if Logbook.record.owned[plane] ~= nil then Plane_title(plane) else Plane_title(plane) .. ": " .. grouped(Plane_price(plane), 0, 13)
end

local function plane_row(plane: number)
	local all: {any} = airports()
	local frame___________ = Instance.new("Frame")
	frame___________.Size = UDim2.new(1, 0, 0, 40)
	frame___________.BackgroundTransparency = 1

	do
		do
			local _73 = Instance.new("UIListLayout")
			_73.FillDirection = Enum.FillDirection.Horizontal
			_73.Padding = UDim.new(0, 6)
			_73.Parent = frame___________
		end

		do
			local _74 = Instance.new("TextLabel")

			local function _75()
				_74.Text = plane_text(plane)
			end

			rivet_follow(_74, _75, rivet_shows[26], rivet_shows[31])
			_74.Position = UDim2.new(0, 0, 0, 0)
			_74.Size = UDim2.new(0, 150, 1, 0)
			_74.BackgroundTransparency = 1

			local function _76()
				if Logbook.record.owned[plane] ~= nil then
					_74.TextColor3 = INK
				else
					_74.TextColor3 = DIM
				end
			end

			rivet_follow(_74, _76, rivet_shows[26], rivet_shows[31])
			_74.TextScaled = true
			_74.Font = Enum.Font.RobotoMono
			_74.Parent = frame___________
		end

		local function _77()
			if Logbook.record.owned[plane] ~= nil then
				do
					for i: number, airport: {any} in all do
						local go = Instance.new("TextButton")
						go.Text = "Fly from " .. airport.code
						go.Size = UDim2.new(0, 130, 1, 0)
						go.BackgroundColor3 = GOOD
						go.TextScaled = true

						do
							do
								local _78 = Instance.new("UICorner")
								_78.CornerRadius = UDim.new(0, 6)
								_78.Parent = go
							end
						end

						go.Parent = frame___________

						go.Activated:Connect(rivet_thread("`on` at screen.rivet:321", function()
							remote_fly:FireServer(rivet_pack.fly(i, plane))
							menu_open = false
							rivet_show(rivet_shows[8])
						end, true))
					end
				end
			else
				local get = Instance.new("TextButton")
				get.Text = "Buy"
				get.Size = UDim2.new(0, 130, 1, 0)
				get.BackgroundColor3 = WARN
				get.TextScaled = true

				do
					do
						local _79 = Instance.new("UICorner")
						_79.CornerRadius = UDim.new(0, 6)
						_79.Parent = get
					end
				end

				get.Parent = frame___________

				get.Activated:Connect(rivet_thread("`on` at screen.rivet:331", function()
					local _80 = buffer.create(1)
					buffer.writeu8(_80, 0, plane)
					remote_buy:FireServer(_80)
				end, true))
			end
		end

		rivet_remake(frame___________, _77, rivet_shows[26], rivet_shows[31])
	end

	return frame___________
end

local function job_row(job: {any})
	local _81 = airports()
	local _82 = job.to
	local to: {any} = _81[_82] or rivet_past_end(_81, _82)
	local take_ = Instance.new("TextButton")

	local function _83()
		take_.Text = `{job.load} aboard to {to.name}: {grouped(job.pay, 0, 13)}`
	end

	rivet_follow(take_, _83, rivet_shows[11], rivet_shows[12])
	take_.Size = UDim2.new(1, 0, 0, 34)
	take_.BackgroundColor3 = SKY
	take_.TextColor3 = INK
	take_.TextScaled = true

	do
		do
			local _84 = Instance.new("UICorner")
			_84.CornerRadius = UDim.new(0, 6)
			_84.Parent = take_
		end
	end

	take_.Activated:Connect(rivet_thread("`on` at screen.rivet:351", function()
		task.spawn(rivet_thread("`spawn` at screen.rivet:352", function()
			if rivet_ask(remote_take_job, "take_job", rivet_pack.take_job(job.to)) then
				menu_open = false
				rivet_show(rivet_shows[8])
			end
		end))
	end, true))

	return take_
end

function rivet_top.menu()
	local frame____________ = panel(UDim2.new(0.5, -330, 0.5, -230), UDim2.new(0, 660, 0, 460))

	do
		do
			local _85 = Instance.new("UIListLayout")
			_85.Padding = UDim.new(0, 6)
			_85.Parent = frame____________
		end

		label("Tailwind", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 40), INK).Parent = frame____________

		do
			local _86 = Instance.new("TextLabel")

			local function _87()
				_86.Text = book_text()
			end

			rivet_follow(_86, _87, rivet_shows[21], rivet_shows[22], rivet_shows[23], rivet_shows[24], rivet_shows[25])
			_86.Position = UDim2.new(0, 0, 0, 0)
			_86.Size = UDim2.new(1, 0, 0, 26)
			_86.BackgroundTransparency = 1
			_86.TextColor3 = DIM
			_86.TextScaled = true
			_86.Font = Enum.Font.RobotoMono
			_86.Parent = frame____________
		end

		do
			local _88 = Instance.new("TextLabel")

			local function _89()
				local _90 = wind_from(weather)
				local _91 = math.round(knots(vector.magnitude(weather.wind)))
				if _91 * 0 ~= 0 then rivet_whole("math.round") end
				_88.Text = `Wind from {_90}° at {_91} kt. A crash costs its repairs: {repair_cost(0)} for the trainer.`
			end

			rivet_follow(_88, _89, rivet_shows[2])
			_88.Position = UDim2.new(0, 0, 0, 0)
			_88.Size = UDim2.new(1, 0, 0, 22)
			_88.BackgroundTransparency = 1
			_88.TextColor3 = DIM
			_88.TextScaled = true
			_88.Font = Enum.Font.RobotoMono
			_88.Parent = frame____________
		end

		do
			for plane: number = 0, 2 do
				plane_row(plane).Parent = frame____________
			end
		end

		local function _92()
			if flying then
				local frame_____________ = Instance.new("Frame")
				frame_____________.Size = UDim2.new(1, 0, 0, 40)
				frame_____________.BackgroundTransparency = 1

				do
					local _93 = Instance.new("UIListLayout")
					_93.FillDirection = Enum.FillDirection.Horizontal
					_93.Padding = UDim.new(0, 6)
					_93.Parent = frame_____________
				end

				local jobs = Instance.new("TextButton")
				jobs.Text = "Jobs here"
				jobs.Size = UDim2.new(0, 150, 1, 0)
				jobs.BackgroundColor3 = SKY
				jobs.TextScaled = true
				jobs.Parent = frame_____________
				local rings = Instance.new("TextButton")
				rings.Text = "Ring course"
				rings.Size = UDim2.new(0, 150, 1, 0)
				rings.BackgroundColor3 = GATE
				rings.TextScaled = true
				rings.Parent = frame_____________
				local out = Instance.new("TextButton")
				out.Text = "Climb out"
				out.Size = UDim2.new(0, 150, 1, 0)
				out.BackgroundColor3 = DIM
				out.TextScaled = true
				out.Parent = frame_____________

				jobs.Activated:Connect(rivet_thread("`on` at screen.rivet:400", function()
					task.spawn(rivet_thread("`spawn` at screen.rivet:401", function()
						board_ = rivet_ask(remote_jobs_here, "jobs_here")
						rivet_show(rivet_shows[9])
					end))
				end, true))

				rings.Activated:Connect(rivet_thread("`on` at screen.rivet:406", function()
					remote_start_rings:FireServer()
					menu_open = false
					rivet_show(rivet_shows[8])
				end, true))

				out.Activated:Connect(rivet_thread("`on` at screen.rivet:411", function()
					remote_park:FireServer()
				end, true))

				frame_____________.Parent = frame____________

				@native local function _94()
					for _, job: {any} in board_ do
						job_row(job).Parent = frame____________
					end
				end

				rivet_remake(frame____________, _94, rivet_shows[9])
			end
		end

		rivet_remake(frame____________, _92, rivet_shows[3])
	end

	return frame____________
end

table.insert(rivet_tick_runs, @native function()
	local _95 = rivet_ticks[1]
	local _96, _97 = _95[1], _95[2]

	for _98 = #_96, 1, -1 do
		local _99 = job_text()

		if _99 ~= _97[_98] then
			_97[_98] = _99
			_96[_98].Text = _99
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _100 = rivet_ticks[2]
	local _101, _102 = _100[1], _100[2]

	for _103 = #_101, 1, -1 do
		local _104 = ring_text()

		if _104 ~= _102[_103] then
			_102[_103] = _104
			_101[_103].Text = _104
		end
	end
end)

do
	local function _105()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:425")

		if gui == nil then
			return
		end

		input_Menu_actions.open.Pressed:Connect(rivet_thread("`on` at screen.rivet:427", function()
			menu_open = not menu_open
			board_ = {}
			rivet_show_sets(nil, nil, rivet_shows[8], rivet_shows[9])
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Cockpit"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = true

		do
			instruments().Parent = screengui
			local frame______________ = panel(UDim2.new(0, 12, 0, 12), UDim2.new(0, 520, 0, 92))

			do
				do
					local _106 = Instance.new("UIListLayout")
					_106.Padding = UDim.new(0, 2)
					_106.Parent = frame______________
				end

				do
					local _107 = Instance.new("TextLabel")
					local _108 = rivet_tick(rivet_ticks[1], _107, nil)

					local function _109()
						local _110
						_110 = job_text()
						local _111 = _108[1]

						if _111 ~= nil and _110 ~= rivet_ticks[1][2][_111] then
							rivet_ticks[1][2][_111] = _110
							_107.Text = _110
						end
					end

					rivet_follow(_107, _109, rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13], rivet_shows[27])
					_107.Position = UDim2.new(0, 0, 0, 0)
					_107.Size = UDim2.new(1, 0, 0, 26)
					_107.BackgroundTransparency = 1
					_107.TextColor3 = GOOD
					_107.TextScaled = true
					_107.Font = Enum.Font.RobotoMono
					_107.Parent = frame______________
				end

				do
					local _112 = Instance.new("TextLabel")
					local _113 = rivet_tick(rivet_ticks[2], _112, nil)

					local function _114()
						local _115
						_115 = ring_text()
						local _116 = _113[1]

						if _116 ~= nil and _115 ~= rivet_ticks[2][2][_116] then
							rivet_ticks[2][2][_116] = _115
							_112.Text = _115
						end
					end

					rivet_follow(_112, _114, rivet_shows[29], rivet_shows[30])
					_112.Position = UDim2.new(0, 0, 0, 0)
					_112.Size = UDim2.new(1, 0, 0, 26)
					_112.BackgroundTransparency = 1
					_112.TextColor3 = GATE
					_112.TextScaled = true
					_112.Font = Enum.Font.RobotoMono
					_112.Parent = frame______________
				end

				do
					local _117 = Instance.new("TextLabel")

					local function _118()
						_117.Text = landing_text()
					end

					rivet_follow(_117, _118, rivet_shows[14], rivet_shows[15], rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[28])
					_117.Position = UDim2.new(0, 0, 0, 0)
					_117.Size = UDim2.new(1, 0, 0, 26)
					_117.BackgroundTransparency = 1
					_117.TextColor3 = INK
					_117.TextScaled = true
					_117.Font = Enum.Font.RobotoMono
					_117.Parent = frame______________
				end
			end

			frame______________.Parent = screengui

			do
				local _119 = Instance.new("TextLabel")
				_119.AutoLocalize = false
				_119.RichText = true

				local function _120()
					_119.Text = note
				end

				rivet_follow(_119, _120, rivet_shows[1])

				local function _121()
					_119.Visible = note ~= ""
				end

				rivet_follow(_119, _121, rivet_shows[1])
				_119.Position = UDim2.new(0.5, -300, 0, 64)
				_119.Size = UDim2.new(0, 600, 0, 26)
				_119.BackgroundTransparency = 1
				_119.TextColor3 = WARN
				_119.TextStrokeTransparency = 0.5
				_119.TextScaled = true
				_119.Font = Enum.Font.GothamBold
				_119.Parent = screengui
			end

			do
				local _122 = Instance.new("TextLabel")

				local function _123()
					_122.Text = hint_text()
				end

				rivet_follow(_122, _123, rivet_shows[32])
				_122.Position = UDim2.new(0, 12, 1, -34)
				_122.Size = UDim2.new(1, -24, 0, 22)
				_122.BackgroundTransparency = 1
				_122.TextColor3 = DIM
				_122.TextScaled = true
				_122.Font = Enum.Font.RobotoMono
				_122.Parent = screengui
			end

			local frame_______________ = Instance.new("Frame")
			frame_______________.Size = UDim2.new(1, 0, 1, 0)
			frame_______________.BackgroundTransparency = 1

			local function _124()
				frame_______________.Visible = menu_open or not flying
			end

			rivet_follow(frame_______________, _124, rivet_shows[3], rivet_shows[8])

			do
				rivet_top.menu().Parent = frame_______________
			end

			frame_______________.Parent = screengui
		end

		screengui.Parent = gui
	end

	_105()
end

return {
	["units"] = {
		knots = knots,
		feet = feet,
		feet_per_minute = feet_per_minute,
		studs = studs,
		metres = metres,
		density = density,
	},
	["airframes"] = {
		Airframe = {
			mass = Airframe_mass,
			spring = Airframe_spring,
			aspect = Airframe_aspect,
		},
		Plane = {
			Trainer = 0,
			Airliner = 1,
			Jet = 2,
			title = Plane_title,
			price = Plane_price,
			frame = Plane_frame,
		},
	},
	["airports"] = {
		airports = airports,
		runway_in_use = runway_in_use,
		nearest = nearest,
		Airport = {
			along = Airport_along,
			threshold = Airport_threshold,
			number = Airport_number,
		},
	},
	["flight"] = {
		parked = parked,
		fly = fly,
		lift_of = lift_of,
		to_world = to_world,
		to_body = to_body,
		point_of = point_of,
		Wreck = {
			Ground = 0,
			Water = 1,
			Gear = 2,
			Overstress = 3,
		},
	},
	["craft"] = {
		hold_up = hold_up,
		probe_of = probe_of,
	},
	["jobs"] = {},
	["watch"] = {},
	["pilot"] = {},
	["weather"] = {
		wind_at = wind_at,
		wind_from = wind_from,
	},
	["flights"] = {
		repair_cost = repair_cost,
	},
	["cockpit"] = {
		approach_to = approach_to,
		View = {
			Chase = 0,
			Cockpit = 1,
			Wide = 2,
			next = View_next,
		},
	},
	["map"] = {},
	["rings"] = {
		gates = gates,
	},
}
