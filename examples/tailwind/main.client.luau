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
	local map, files, shift = "1 0 1308 1455 1320 1484 1329 0 1331 14 1332 15 1333 14 1335 22 1336 23 1337 22 1339 26 1340 27 1341 26 1343 30 1344 31 1345 30 1347 34 1348 35 1349 34 1351 39 1352 40 1353 41 1354 42 1355 41 1357 60 1358 66 1359 67 1360 66 1361 68 1362 66 1363 69 1364 66 1365 60 1368 75 1369 76 1370 75 1371 77 1372 75 1373 78 1374 75 1375 60 1378 92 1379 93 1380 92 1381 94 1382 92 1383 95 1384 92 1385 60 1387 112 1388 170 1389 112 1392 175 1394 176 1395 177 1396 178 1397 177 1399 112 1400 182 1404 186 1405 187 1406 186 1408 243 1409 244 1410 243 1412 298 1413 299 1414 298 1416 356 1417 366 1418 367 1419 366 1421 356 1422 382 1423 356 1426 387 1427 388 1430 389 1431 390 1432 389 1434 424 1435 425 1436 424 1438 433 1439 434 1440 433 1442 438 1443 439 1444 440 1446 442 1447 443 1448 444 1452 448 1453 444 1455 486 1456 488 1457 489 1458 490 1459 491 1460 492 1461 493 1462 494 1463 495 1465 672 1466 673 1470 767 1471 768 1472 767 1474 772 1475 773 1476 774 1479 777 1480 778 1482 780 1483 781 1484 782 1487 785 1490 789 1491 790 1492 791 1493 793 1496 794 1498 796 1502 801 1503 802 1504 803 1508 804 1509 805 1510 806 1511 808 1512 809 1513 808 1515 813 1516 814 1517 813 1519 818 1520 819 1521 818 1523 823 1524 824 1525 823 1527 827 1528 828 1529 827 1531 831 1532 832 1533 833 1534 834 1535 835 1536 836 1537 837 1539 839 1541 840 1543 841 1544 842 1546 844 1547 845 1548 846 1549 847 1550 848 1551 849 1552 850 1553 851 1554 852 1555 853 1556 856 1558 857 1559 859 1560 860 1561 861 1562 862 1563 863 1564 864 1565 866 1567 868 1568 869 1569 870 1570 871 1572 872 1573 873 1576 877 1577 878 1578 879 1582 881 1583 882 1585 884 1587 886 1588 887 1592 891 1593 892 1594 893 1595 896 1596 897 1597 898 1598 899 1601 900 1602 901 1603 902 1604 904 1605 907 1606 908 1607 910 1609 916 1610 917 1611 918 1612 919 1613 920 1615 922 1617 923 1620 925 1621 926 1623 928 1624 929 1626 931 1629 934 1632 936 1633 937 1637 943 1638 944 1639 945 1640 946 1641 947 1643 949 1644 950 1645 951 1648 954 1649 955 1650 956 1651 957 1653 960 1654 961 1655 962 1657 963 1663 964 1667 966 1668 967 1671 970 1672 971 1673 972 1676 975 1677 976 1678 977 1680 978 1681 979 1683 981 1684 982 1687 985 1688 986 1689 987 1690 988 1691 989 1692 990 1693 991 1694 992 1695 993 1696 994 1697 996 1698 1000 1699 1001 1702 1004 1703 1005 1707 1012 1708 1013 1709 1012 1711 1018 1712 1019 1713 1020 1716 1023 1717 1024 1719 1026 1720 1027 1721 1029 1725 1030 1726 1031 1730 1035 1731 1036 1732 1038 1735 1039 1740 1043 1741 1044 1743 1046 1744 1047 1746 1048 1747 1049 1749 1051 1750 1052 1751 1053 1757 1046 1759 1455 1760 1471 1763 1455 1765 1511 1775 1514 1776 1515 1777 1516 1778 1518 1780 1524 1781 1518 1783 1528 1784 1529 1785 1530 1788 1529 1790 1589 1791 1590 1792 1589 1794 1998 1795 2004 1796 2005 1797 2004 1798 2006 1799 2004 1800 2007 1801 2004 1802 1998 1804 2050 1805 2051 1806 2052 1807 2053 1808 2055 1810 2057 1811 2058 1814 2057 1816 2062 1817 2063 1819 2065 1820 2066 1823 2069 1824 2070 1825 2069 1827 2073 1828 2074 1829 2075 1830 2076 1831 2077 1832 2078 1834 2079 1835 2080 1836 2081 1837 2082 1838 2083 1839 2085 1840 2083 1842 2096 1843 2097 1844 2098 1845 2099 1846 2100 1847 2101 1849 2103 1855 2130 1856 2131 1857 2130 1859 2136 1860 2137 1861 2138 1862 2139 1863 2140 1864 2141 1865 2142 1866 2143 1867 2145 1870 2146 1873 2150 1874 2151 1880 2155 1881 2156 1882 2157 1883 2158 1884 2160 1888 2161 1889 2160 1890 2162 1891 2160 1892 2163 1893 2160 1895 2166 1896 2167 1898 2169 1899 2170 1903 2175 1904 2176 1905 2177 1906 2178 1912 2179 1913 2180 1914 2181 1915 2182 1921 2183 1923 2185 1924 2186 1930 2187 1931 2186 1933 2190 1934 2191 1935 2192 1936 2193 1937 2194 1938 2195 1940 2196 1942 2198 1943 2199 1944 2200 1947 2203 1948 2204 1949 2205 1950 2207 1953 2208 1954 2209 1957 2210 1960 2213 1961 2214 1962 2215 1963 2216 1964 2217 1982 2220 1983 2221 1986 2224 1987 2225 1989 2226 1993 2230 1995 2231 1997 2233 1998 2234 1999 2235 2002 2238 2008 2239 2011 2242 2012 2243 2016 2246 2017 2247 2020 2250 2021 2251 2024 2254 2025 2255 2032 2931 2033 2932 2034 2931 2036 2941 2037 2942 2038 2943 2039 2944 2042 2945 2045 2948 2048 2945 2050 2953 2051 2954 2052 2955 2055 2954 2057 2959 2058 2960 2059 2959 2061 2971 2062 2972 2063 2971 2065 3181 2066 3182 2068 3184 2069 3185 2072 3188 2073 3189 2076 3192 2077 3193 2080 3196 2081 3197 2084 3200 2085 3201 2088 3204 2089 3205 2092 3208 2093 3209 2096 3212 2098 3214 2099 3215 2100 3214 2101 3216 2102 3214 2103 3217 2104 3214 2105 3218 2106 3214 2107 3219 2108 3214 2109 3220 2110 3214 2111 3221 2112 3214 2113 3222 2114 3214 2115 3223 2116 3214 2117 3224 2118 3214 2119 3225 2120 3214 2121 3226 2122 3214 2123 3227 2124 3214 2125 3228 2126 3214 2127 3229 2128 3214 2129 3230 2130 3214 2131 3231 2132 3214 2133 3232 2134 3214 2135 3233 2136 3214 2137 3234 2138 3214 2139 3235 2140 3214 2141 3236 2142 3214 2143 3237 2144 3214 2145 3238 2146 3214 2147 3239 2148 3214 2149 3240 2150 3214 2151 3241 2152 3214 2153 3242 2154 3214 2155 3243 2156 3214 2157 3244 2158 3214 2159 3245 2160 3214 2161 3246 2162 3214 2163 3247 2164 3214 2165 3248 2166 3214 2167 3249 2168 3214 2169 3250 2170 3214 2171 3251 2172 3214 2173 3252 2174 3214 2175 3253 2176 3214 2177 3254 2178 3214 2179 3255 2180 3214 2181 3256 2182 3214 2183 3257 2184 3214 2185 3258 2186 3214 2187 3259 2188 3214 2189 3260 2190 3214 2191 3212 2193 3544 2194 3545 2195 3546 2196 3545 2197 3547 2198 3545 2199 3544 2201 3552 2202 3553 2203 3554 2204 3553 2205 3555 2206 3553 2207 3556 2208 3553 2209 3557 2210 3553 2211 3552 2213 3563 2214 3564 2215 3565 2216 3564 2217 3566 2218 3564 2219 3567 2220 3564 2221 3563 2223 3763 2224 3764 2225 3765 2227 3767 2228 3768 2231 3771 2232 3772 2233 3773 2235 3775 2236 3776 2237 3777 2238 3778 2241 3781 2242 3778 2244 3787 2245 3788 2246 3789 2249 3792 2250 3793 2252 3794 2253 3795 2254 3796 2255 3795 2257 3876 2258 3877 2259 3876 2261 3881 2262 3882 2263 3881 2265 3903 2266 3904 2268 3906 2269 3907 2270 3908 2271 3909 2272 3910 2273 3911 2274 3912 2275 3913 2276 3914 2277 3907 2278 3906 2280 3918 2281 3919 2288 3920 2294 3921 2304 3919 2305 3921 2307 3925 2308 3926 2311 3927 2312 3926 2314 3930 2315 3931 2316 3930 2318 3934 2319 3935 2322 3936 2323 3935 2325 3939 2326 3940 2327 3941 2330 3942 2332 3944 2333 3945 2336 3948 2339 3950 2340 3948 2342 3960 2343 3961 2344 3962 2345 3963 2346 3964 2347 3965 2348 3966 2350 3967 2351 3968 2357 3970 2358 3971 2359 3972 2360 3973 2361 3974 2362 3975 2363 3976 2365 3977 2366 3978 2368 3979 2369 3980 2370 3981 2371 3982 2372 3983 2373 3978 2376 3986 2386 3970 2388 3989 2398 3990 2409 3961 2410 3990 2412 3994 2413 3995 2414 3996 2415 3997 2416 3998 2417 3999 2418 4000 2419 4001 2420 4002 2421 4003 2422 4004 2423 3995 2424 3994 2426 4008 2427 4009 2438 4010 2439 4012 2442 4013 2443 4014 2446 4015 2454 4012 2455 4018 2458 4019 2459 4020 2462 4021 2465 4018 2466 4024 2469 4025 2472 4024 2473 4028 2476 4029 2487 4028 2488 4037 2491 4038 2494 4037 2495 4041 2496 4042 2497 4043 2498 4044 2499 4045 2502 4009 2503 4045 2505 4049 2506 4050 2512 4051 2515 4052 2516 4051 2518 4055 2519 4056 2520 4058 2521 4056 2523 4067 2524 4068 2530 4069 2531 4070 2541 4069 2543 4073 2544 4074 2545 4073 2547 4081 2548 4082 2549 4083 2550 4085 2555 4086 2562 4088 2564 4095 2566 4096 2568 4097 2575 4098 2582 4097 2584 4101 2585 4102 2586 4103 2592 4107 2599 4108 2606 4107 2608 4111 2609 4112 2617 4085 2618 4112 2620 4118 2621 4119 2624 4121 2626 4122 2631 4123 2632 4124 2633 4125 2634 4126 2636 4127 2637 4128 2644 4131 2645 4132 2646 4133 2647 4134 2653 4139 2654 4134 2656 4142 2657 4143 2658 4145 2661 4146 2667 4148 2668 4150 2669 4157 2674 4164 2676 4165 2680 4168 2682 4169 2686 4170 2693 4172 2699 4173 2705 4174 2712 4176 2713 4177 2714 4178 2719 4182 2720 4183 2721 4184 2725 4187 2726 4188 2729 4169 2731 4192 2733 4193 2744 4145 2745 4193 2747 4199 2749 4200 2750 4201 2756 4203 2757 4204 2758 4205 2762 4208 2768 4209 2769 4211 2772 4212 2778 4213 2779 4214 2780 4215 2783 4211 2785 4218 2790 4219 2796 4220 2801 4221 2802 4222 2803 4223 2804 4224 2805 4225 2806 4226 2807 4227 2808 4218 2811 4230 2812 4232 2823 4233 2826 4232 2829 4208 2835 0", {"units.rivet", 0, "airframes.rivet", 56, "airports.rivet", 352, "look.rivet", 474, "craft.rivet", 495, "flight.rivet", 699, "rivet/note.rivet", 1042, "jobs.rivet", 1056, "watch.rivet", 1134, "pilot.rivet", 1449, "weather.rivet", 1501, "flights.rivet", 1572, "cockpit.rivet", 1956, "envelope.rivet", 2276, "map.rivet", 2599, "rivet/time.rivet", 2929, "rings.rivet", 2961, "rivet/language.rivet", 3113, "rivet/text.rivet", 3740, "screen.rivet", 3883, "main.rivet", 4236}, debug.info(1, "l") - 16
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
	rivet_set(), -- note
	rivet_set(), -- flying
	false,
	false,
	false,
	rivet_set(), -- menu_open
	rivet_set(), -- board
	rivet_set(), -- Job.load
	rivet_set(), -- Job.pay
	rivet_set(), -- Logbook.flown
	rivet_set(), -- Logbook.landings
	rivet_set(), -- Logbook.money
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
	{ "power", "Direction1D", { { Down = Enum.KeyCode.LeftControl, Up = Enum.KeyCode.LeftShift }, { Down = Enum.KeyCode.ButtonL2, Up = Enum.KeyCode.ButtonR2 } }, nil },
	{ "trim", "Direction1D", { { Down = Enum.KeyCode.Comma, Up = Enum.KeyCode.Period }, { Down = Enum.KeyCode.DPadDown, Up = Enum.KeyCode.DPadUp } }, nil },
	{ "flaps", "Bool", { { KeyCode = Enum.KeyCode.F }, { KeyCode = Enum.KeyCode.ButtonX } }, "Flaps" },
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
	return workspace:GetServerTimeNow()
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
}, rivet_shows[10], rivet_shows[11], rivet_shows[12])

local Pilot = rivet_mine("Pilot", function()
	return {job = nil, landing = nil, ring_next = 0, ring_started = workspace:GetServerTimeNow()}
end, {
	{"job", {maybe = rivet_shape_Job}, nil},
	{"landing", {maybe = rivet_shape_Landing}, nil},
	{"ring_next", "int", nil},
	{"ring_started", "number", nil},
}, rivet_shows[8], rivet_shows[9])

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

local function airports()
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

local function parked(frame: {any}, at: CFrame)
	return {frame = frame, at = at, fuel = frame.fuel, speed = Vector3.new(0, 0, 0), spin = Vector3.new(0, 0, 0), running = true, thrust = 0, gear = 1, flaps = 0, clock = 0, alpha = 0, airspeed = 0, load = 1, height = 1000, wheels = 0, stalling = false, overspeed = false, afterburner = false, touchdown = nil, wreck = nil}
end

@native local function fly(flight: {any}, controls: {any}, wind: vector, ground, dt: number)
	if flight.wreck ~= nil then
		return
	end

	flight.clock = math.min(flight.clock + dt, 0.1)
	feel_height(flight, ground)

	while flight.clock >= 0.004166666666666667 do
		flight.clock -= 0.004166666666666667
		step(flight, controls, wind, ground)
	end

	check_hard_points(flight, ground)
end

function feel_height(flight: {any}, ground)
	local from: vector = flight.at.Position
	local reach: number = studs(300)
	local touch: {any}? = ground(from, Vector3.new(0, -reach, 0))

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

@native function step(flight: {any}, controls: {any}, wind: vector, ground)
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
	local wheel_force: vector, wheel_torque: vector = wheels(flight, controls, ground)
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

@native function wheels(flight: {any}, controls: {any}, ground)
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
		local touch: {any} = ground(from, up * -studs(leg_travel + 0.5))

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

@native function check_hard_points(flight: {any}, ground)
	if flight.height > 40 or flight.wreck ~= nil then
		return
	end

	local cf: CFrame = flight.at
	local gear_up: boolean = flight.gear < 0.99

	for _, point: vector in flight.frame.hard_points do
		local tip: vector = point_of(cf, point)
		local cf_Position: vector = cf.Position
		local touch: {any}? = ground(cf_Position, tip - cf_Position)

		if touch ~= nil then
			flight.wreck = if touch.water then 1 else 0
			return
		end
	end

	if gear_up then
		local belly: vector = point_of(cf, (flight.frame.legs[2] or rivet_past_end(flight.frame.legs, 2)).at)
		local cf_Position_: vector = cf.Position

		if ground(cf_Position_, belly - cf_Position_) ~= nil then
			flight.wreck = 0
		end
	end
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
	local _3 = math.round(self.flown / 360)
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	return _3 / 10
end

local weather: {any} = {wind = Vector3.new(-5, 0, 1), gusts = 1.5, seed = 0.5}

local function synced_weather(value: {any})
	weather = value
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
	local _4 = math.round(math.deg(math.atan2(from.X, -from.Z)) + 360) % 360
	if _4 * 0 ~= 0 then rivet_whole("math.round") end
	return _4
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
	local _5 = math.round(math.deg(math.atan2(direction.X, -direction.Z)) + 360) % 360
	if _5 * 0 ~= 0 then rivet_whole("math.round") end
	return _5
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
	controls.throttle = math.clamp(controls.throttle + input_Stick_actions.power:GetState() * dt * 0.5, 0, 1)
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
	local _6 = view

	if _6 == 0 then
		goal = at * CFrame.new(0, size * 0.22 + 4, size * 0.9 + 16)
	elseif _6 == 2 then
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

	local look: RaycastParams = RaycastParams.new()
	look.FilterType = Enum.RaycastFilterType.Include
	look.FilterDescendantsInstances = {world}
	local camera = workspace.CurrentCamera

	if camera == nil then
		return
	end

	local reported: boolean = false

	local function probe(from: vector, toward__: vector)
		local hit: RaycastResult = workspace:Raycast(from, toward__, look)

		if hit == nil then
			return nil
		end

		return {at = hit.Position, normal = hit.Normal, water = hit.Instance.Name == "Sea"}
	end

	controls.throttle = 0
	controls.flaps = 0
	controls.gear_down = true
	controls.trim = 0
	parking = true
	flying = true
	rivet_show(rivet_shows[2])
	camera.CameraType = Enum.CameraType.Scriptable

	rivet_until(RunService.PreSimulation:Connect(rivet_thread("`on` at cockpit.rivet:242", @native function(dt: number)
		if rivet_child_sure(shell, "Body").Anchored or reported then
			return
		end

		local wind: vector = wind_at(weather, flight.at.Position, time())
		steer(flight, dt)
		fly(flight, controls, wind, probe, dt)
		local wreck: number? = flight.wreck

		if wreck ~= nil then
			reported = true
			local _7 = buffer.create(1)
			buffer.writeu8(_7, 0, wreck)
			remote_crashed:FireServer(_7)
			return
		end

		rivet_child_sure(shell, "Body").CFrame = flight.at
		rivet_child_sure(shell, "Body").AssemblyLinearVelocity = flight.speed / 0.5
		rivet_child_sure(shell, "Body").AssemblyAngularVelocity = to_world(flight.at, flight.spin)
		hold_up(shell)
		local _9
		local it: {any}? = Pilot.record.job

		if it ~= nil then
			_9 = it.to
		else
			_9 = nil
		end

		local _8 = _9

		if _8 == nil then
			_8 = 0
		end

		readout = read(flight, _8, weather.wind)
	end, true)), craft)

	rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at cockpit.rivet:264", @native function(dt: number)
		camera_for(flight, shell, camera, dt)
	end, true)), craft)

	craft.Destroying:Connect(rivet_thread("`on` at cockpit.rivet:268", function()
		flying = false
		rivet_show(rivet_shows[2])
		camera.CameraType = Enum.CameraType.Custom
	end, true))
end

do
	local function _10()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")

		rivet_tag_signal("Craft", "Model", true):Connect(rivet_thread("`on` at cockpit.rivet:277", function(craft)
			if rivet_Craft_pilot(craft) ~= me then
				return
			end

			local shell = rivet_wait_kids(craft, nil, rivet_kids_Shell, "cockpit.rivet:282")

			if shell == nil then
				return
			end

			take(craft, shell)
		end))

		input_Stick_actions.flaps.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:286", function()
			local controls_flaps: number = controls.flaps
			controls.flaps = if controls_flaps < 0.25 then 0.5 else if controls_flaps < 0.75 then 1 else 0
		end, true))

		input_Stick_actions.gear.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:290", function()
			controls.gear_down = not controls.gear_down
		end, true))

		input_Stick_actions.parking.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:294", function()
			parking = not parking
		end, true))

		input_Stick_actions.camera.Pressed:Connect(rivet_thread("`on` at cockpit.rivet:298", function()
			view = View_next(view)
		end, true))
	end

	_10()
end

local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _11 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _11 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _11
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _12 = math.floor(math.max(seconds, 0) + 1e-6)
	if _12 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_12)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _13 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _13 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_13 / scale, places)
end

local function clock_since(start: number, places: number)
	return clock(workspace:GetServerTimeNow() - start, places)
end

local function gates()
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
	local _14 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _14[1], _14[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else decimal_sign(language) .. string.sub(part, 2)
	return sign .. commas(whole, language) .. fraction
end

local function language_of(player)
	return language_of_locale(player.LocaleId) or 13
end

local function language_here()
	return language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
end

local menu_open: boolean = true
local board_: {any} = {}

local function label(text: string, at: UDim2, size: UDim2, color: Color3)
	local _15 = Instance.new("TextLabel")
	_15.Text = text
	_15.Position = at
	_15.Size = size
	_15.BackgroundTransparency = 1
	_15.TextColor3 = color
	_15.TextScaled = true
	_15.Font = Enum.Font.RobotoMono
	return _15
end

local function panel(at: UDim2, size: UDim2)
	local frame_ = Instance.new("Frame")
	frame_.Position = at
	frame_.Size = size
	frame_.BackgroundColor3 = PANEL
	frame_.BackgroundTransparency = 0.25

	do
		do
			local _16 = Instance.new("UICorner")
			_16.CornerRadius = UDim.new(0, 8)
			_16.Parent = frame_
		end

		do
			local _17 = Instance.new("UIPadding")
			_17.PaddingLeft = UDim.new(0, 8)
			_17.PaddingRight = UDim.new(0, 8)
			_17.PaddingTop = UDim.new(0, 6)
			_17.PaddingBottom = UDim.new(0, 6)
			_17.Parent = frame_
		end
	end

	return frame_
end

local function signed(n: number)
	local _18 = math.round(n)
	if _18 * 0 ~= 0 then rivet_whole("math.round") end
	local whole: number = _18
	return if whole > 0 then `+{whole}` else `{whole}`
end

local function gear_text(gear: number)
	return if gear >= 0.99 then "DOWN" else if gear <= 0.01 then "UP" else "MOVING"
end

local function power_text(r: {any})
	local _19 = math.round(r.power * 100)
	if _19 * 0 ~= 0 then rivet_whole("math.round") end
	local percent: number = _19
	return if r.afterburner then `{percent}% AB` else `{percent}%`
end

local function path_text(r: {any})
	local a: {any} = r.approach
	local _20 = math.round(a.distance / 100)
	if _20 * 0 ~= 0 then rivet_whole("math.round") end
	local km: number = _20 / 10
	local to: string = `{a.code} RWY {a.runway}  {a.bearing}°  {km} km`

	if not a.lined_up then
		return to
	end

	local _21 = math.round(a.above_path / 10) * 10
	if _21 * 0 ~= 0 then rivet_whole("math.round") end
	local off: number = _21
	return if math.abs(off) < 60 then to .. "  ON PATH" else if off > 0 then `{to}  {off} ft HIGH` else `{to}  {-off} ft LOW`
end

local function horizon(r: {any})
	local frame__ = Instance.new("Frame")
	frame__.AnchorPoint = Vector2.new(0.5, 0.5)
	frame__.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame__.Size = UDim2.new(0, 220, 0, 220)
	frame__.BackgroundTransparency = 1
	frame__.ClipsDescendants = true

	do
		do
			local _22 = Instance.new("UICorner")
			_22.CornerRadius = UDim.new(0.5, 0)
			_22.Parent = frame__
		end

		local frame___ = Instance.new("Frame")
		frame___.AnchorPoint = Vector2.new(0.5, 0.5)
		frame___.Position = UDim2.new(0.5, 0, 0.5, math.clamp(r.pitch, -40, 40) * 4)
		frame___.Size = UDim2.new(0, 700, 0, 700)
		frame___.Rotation = -r.bank
		frame___.BackgroundColor3 = SKY
		frame___.BackgroundTransparency = 0.55

		do
			do
				local _23 = Instance.new("Frame")
				_23.Position = UDim2.new(0, 0, 0.5, 0)
				_23.Size = UDim2.new(1, 0, 0.5, 0)
				_23.BackgroundColor3 = EARTH
				_23.BackgroundTransparency = 0.1
				_23.BorderSizePixel = 0
				_23.Parent = frame___
			end

			do
				local _24 = Instance.new("Frame")
				_24.Position = UDim2.new(0, 0, 0.5, -1)
				_24.Size = UDim2.new(1, 0, 0, 2)
				_24.BackgroundColor3 = INK
				_24.BorderSizePixel = 0
				_24.Parent = frame___
			end
		end

		frame___.Parent = frame__

		do
			local _25 = Instance.new("Frame")
			_25.AnchorPoint = Vector2.new(0.5, 0.5)
			_25.Position = UDim2.new(0.5, 0, 0.5, 0)
			_25.Size = UDim2.new(0, 90, 0, 4)
			_25.BackgroundColor3 = WARN
			_25.BorderSizePixel = 0
			_25.Parent = frame__
		end

		do
			local _26 = Instance.new("Frame")
			_26.AnchorPoint = Vector2.new(0.5, 0.5)
			_26.Position = UDim2.new(0.5, 0, 0.5, 0)
			_26.Size = UDim2.new(0, 8, 0, 8)
			_26.BackgroundColor3 = WARN
			_26.BorderSizePixel = 0
			_26.Parent = frame__
		end
	end

	return frame__
end

local function warning(text: string, shown: boolean, row: number)
	local _27 = Instance.new("TextLabel")
	_27.Text = text
	_27.Visible = shown
	_27.AnchorPoint = Vector2.new(0.5, 0)
	_27.Position = UDim2.new(0.5, 0, 0, 90 + row * 34)
	_27.Size = UDim2.new(0, 220, 0, 30)
	_27.BackgroundColor3 = ALARM
	_27.TextColor3 = INK
	_27.TextScaled = true
	_27.Font = Enum.Font.GothamBlack
	return _27
end

local function instruments()
	local frame____ = Instance.new("Frame")
	frame____.Size = UDim2.new(1, 0, 1, 0)
	frame____.BackgroundTransparency = 1

	local function _28()
		frame____.Visible = flying
	end

	rivet_follow(frame____, _28, rivet_shows[2])

	do
		horizon(readout).Parent = frame____
		local frame_____ = panel(UDim2.new(0.5, -360, 0.5, -70), UDim2.new(0, 130, 0, 140))

		do
			label("SPD kt", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0.2, 0), DIM).Parent = frame_____
			local _29 = math.round(readout.airspeed)
			if _29 * 0 ~= 0 then rivet_whole("math.round") end
			label(`{_29}`, UDim2.new(0, 0, 0.2, 0), UDim2.new(1, 0, 0.45, 0), if readout.overspeed or readout.stalling then ALARM else INK).Parent = frame_____
			local _30 = math.round(readout.alpha)
			if _30 * 0 ~= 0 then rivet_whole("math.round") end
			local _31 = _30
			local _32 = math.round(readout.load * 10)
			if _32 * 0 ~= 0 then rivet_whole("math.round") end
			label(`AOA {_31}°  {_32 / 10} g`, UDim2.new(0, 0, 0.7, 0), UDim2.new(1, 0, 0.25, 0), DIM).Parent = frame_____
		end

		frame_____.Parent = frame____
		local frame______ = panel(UDim2.new(0.5, 230, 0.5, -70), UDim2.new(0, 150, 0, 140))

		do
			label("ALT ft", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0.2, 0), DIM).Parent = frame______
			local _33 = math.round(readout.altitude)
			if _33 * 0 ~= 0 then rivet_whole("math.round") end
			label(grouped(_33, 0, 13), UDim2.new(0, 0, 0.2, 0), UDim2.new(1, 0, 0.45, 0), INK).Parent = frame______
			label("VS " .. signed(readout.climb), UDim2.new(0, 0, 0.7, 0), UDim2.new(1, 0, 0.25, 0), if readout.sinking_fast then ALARM else DIM).Parent = frame______
		end

		frame______.Parent = frame____
		local frame_______ = panel(UDim2.new(0.5, -70, 0, 12), UDim2.new(0, 140, 0, 46))

		do
			label(`HDG {readout.heading}°`, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), INK).Parent = frame_______
		end

		frame_______.Parent = frame____
		local frame________ = panel(UDim2.new(0.5, -380, 1, -96), UDim2.new(0, 760, 0, 40))

		do
			local _34 = readout.plane
			local _35 = power_text(readout)
			local _36 = math.round(readout.flaps * 100)
			if _36 * 0 ~= 0 then rivet_whole("math.round") end
			local _37 = _36
			local _38 = gear_text(readout.gear)
			local _39 = math.round(readout.fuel * 100)
			if _39 * 0 ~= 0 then rivet_whole("math.round") end
			label(`{_34}  PWR {_35}  FLAPS {_37}%  GEAR {_38}  FUEL {_39}%  TRIM {signed(readout.trim * 100)}{if readout.parking then "  PARK" else if readout.braking then "  BRAKE" else ""}`, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), INK).Parent = frame________
		end

		frame________.Parent = frame____
		local frame_________ = panel(UDim2.new(0.5, -300, 1, -146), UDim2.new(0, 600, 0, 40))

		do
			label(path_text(readout), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), if readout.approach.lined_up then GOOD else INK).Parent = frame_________
		end

		frame_________.Parent = frame____
		warning("STALL", readout.stalling, 0).Parent = frame____
		warning("OVERSPEED", readout.overspeed, 1).Parent = frame____
		warning("PULL UP", readout.sinking_fast, 2).Parent = frame____
		warning("GEAR", readout.gear_warning, 3).Parent = frame____
		warning("FUEL", readout.fuel < 0.15, 4).Parent = frame____
	end

	return frame____
end

local function job_text()
	local job: {any} = Pilot.record.job

	if job == nil then
		return ""
	end

	local _40 = airports()
	local _41 = job.to
	local to: {any} = _40[_41] or rivet_past_end(_40, _41)
	return `{job.load} aboard to {to.name} ({to.code}) for {job.pay}, {clock_to(job.due, 0)} left`
end

local function ring_text()
	local next: number = Pilot.record.ring_next
	return if next == 0 then "" else if next == 1 then "Ring course: fly through gate 1 east of Gull Bay" else `Ring course: gate {next} of {#gates()}, {clock_since(Pilot.record.ring_started, 1)}`
end

local function landing_text()
	local l: {any} = Pilot.record.landing

	if l == nil then
		return ""
	end

	local where: string = if l.on_runway then "runway " .. l.runway .. " at " .. l.airport else "off the runway at " .. l.airport
	local _42 = l.grade
	local _43 = math.round(l.sink)
	if _43 * 0 ~= 0 then rivet_whole("math.round") end
	local _44 = _43
	local _45 = math.round(math.abs(l.off_centre))
	if _45 * 0 ~= 0 then rivet_whole("math.round") end
	local _46 = _45
	local _47 = math.round(l.down)
	if _47 * 0 ~= 0 then rivet_whole("math.round") end
	return `Last landing, {where}: {_42}. {_44} ft/min, {_46} m off centre, {_47} m in`
end

local function hint_text()
	return if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then "Left stick fly  LB/RB rudder  LT/RT power  X flaps  Y gear  B brakes  D-pad trim/park  R3 camera  Start menu" else "W/S pitch  A/D roll  Q/E rudder  Shift/Ctrl power  F flaps  G gear  B brakes  P parking brake  ,/. trim  C camera  M menu"
end

local function plane_row(plane: number)
	local owned: boolean = Logbook.record.owned[plane] ~= nil
	local all: {any} = airports()
	local frame__________ = Instance.new("Frame")
	frame__________.Size = UDim2.new(1, 0, 0, 40)
	frame__________.BackgroundTransparency = 1

	do
		do
			local _48 = Instance.new("UIListLayout")
			_48.FillDirection = Enum.FillDirection.Horizontal
			_48.Padding = UDim.new(0, 6)
			_48.Parent = frame__________
		end

		label(if owned then Plane_title(plane) else Plane_title(plane) .. ": " .. grouped(Plane_price(plane), 0, 13), UDim2.new(0, 0, 0, 0), UDim2.new(0, 150, 1, 0), if owned then INK else DIM).Parent = frame__________

		do
			if owned then
				do
					for i: number, airport: {any} in all do
						local go = Instance.new("TextButton")
						go.Text = "Fly from " .. airport.code
						go.Size = UDim2.new(0, 130, 1, 0)
						go.BackgroundColor3 = GOOD
						go.TextScaled = true

						do
							do
								local _49 = Instance.new("UICorner")
								_49.CornerRadius = UDim.new(0, 6)
								_49.Parent = go
							end
						end

						go.Parent = frame__________

						go.Activated:Connect(rivet_thread("`on` at screen.rivet:218", function()
							remote_fly:FireServer(rivet_pack.fly(i, plane))
							menu_open = false
							rivet_show(rivet_shows[6])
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
						local _50 = Instance.new("UICorner")
						_50.CornerRadius = UDim.new(0, 6)
						_50.Parent = get
					end
				end

				get.Parent = frame__________

				get.Activated:Connect(rivet_thread("`on` at screen.rivet:228", function()
					local _51 = buffer.create(1)
					buffer.writeu8(_51, 0, plane)
					remote_buy:FireServer(_51)
				end, true))
			end
		end
	end

	return frame__________
end

local function job_row(job: {any})
	local _52 = airports()
	local _53 = job.to
	local to: {any} = _52[_53] or rivet_past_end(_52, _53)
	local take_ = Instance.new("TextButton")

	local function _54()
		take_.Text = `{job.load} aboard to {to.name}: {grouped(job.pay, 0, 13)}`
	end

	rivet_follow(take_, _54, rivet_shows[8], rivet_shows[9])
	take_.Size = UDim2.new(1, 0, 0, 34)
	take_.BackgroundColor3 = SKY
	take_.TextColor3 = INK
	take_.TextScaled = true

	do
		do
			local _55 = Instance.new("UICorner")
			_55.CornerRadius = UDim.new(0, 6)
			_55.Parent = take_
		end
	end

	take_.Activated:Connect(rivet_thread("`on` at screen.rivet:248", function()
		task.spawn(rivet_thread("`spawn` at screen.rivet:249", function()
			if rivet_ask(remote_take_job, "take_job", rivet_pack.take_job(job.to)) then
				menu_open = false
				rivet_show(rivet_shows[6])
			end
		end))
	end, true))

	return take_
end

local function menu()
	local book: {any} = Logbook.record
	local frame___________ = panel(UDim2.new(0.5, -330, 0.5, -230), UDim2.new(0, 660, 0, 460))

	do
		do
			local _56 = Instance.new("UIListLayout")
			_56.Padding = UDim.new(0, 6)
			_56.Parent = frame___________
		end

		label("Tailwind", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 40), INK).Parent = frame___________
		label(`Money {grouped(book.money, 0, 13)}   Hours {Logbook_hours(book)}   Landings {book.landings}   Best {book.best_grade}   Jobs {book.jobs}`, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 26), DIM).Parent = frame___________
		local _57 = wind_from(weather)
		local _58 = math.round(knots(vector.magnitude(weather.wind)))
		if _58 * 0 ~= 0 then rivet_whole("math.round") end
		label(`Wind from {_57}° at {_58} kt. A crash costs its repairs: {repair_cost(0)} for the trainer.`, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 22), DIM).Parent = frame___________

		do
			for plane: number = 0, 2 do
				plane_row(plane).Parent = frame___________
			end
		end

		local function _59()
			if flying then
				local frame____________ = Instance.new("Frame")
				frame____________.Size = UDim2.new(1, 0, 0, 40)
				frame____________.BackgroundTransparency = 1

				do
					local _60 = Instance.new("UIListLayout")
					_60.FillDirection = Enum.FillDirection.Horizontal
					_60.Padding = UDim.new(0, 6)
					_60.Parent = frame____________
				end

				local jobs = Instance.new("TextButton")
				jobs.Text = "Jobs here"
				jobs.Size = UDim2.new(0, 150, 1, 0)
				jobs.BackgroundColor3 = SKY
				jobs.TextScaled = true
				jobs.Parent = frame____________
				local rings = Instance.new("TextButton")
				rings.Text = "Ring course"
				rings.Size = UDim2.new(0, 150, 1, 0)
				rings.BackgroundColor3 = GATE
				rings.TextScaled = true
				rings.Parent = frame____________
				local out = Instance.new("TextButton")
				out.Text = "Climb out"
				out.Size = UDim2.new(0, 150, 1, 0)
				out.BackgroundColor3 = DIM
				out.TextScaled = true
				out.Parent = frame____________

				jobs.Activated:Connect(rivet_thread("`on` at screen.rivet:293", function()
					task.spawn(rivet_thread("`spawn` at screen.rivet:294", function()
						board_ = rivet_ask(remote_jobs_here, "jobs_here")
						rivet_show(rivet_shows[7])
					end))
				end, true))

				rings.Activated:Connect(rivet_thread("`on` at screen.rivet:299", function()
					remote_start_rings:FireServer()
					menu_open = false
					rivet_show(rivet_shows[6])
				end, true))

				out.Activated:Connect(rivet_thread("`on` at screen.rivet:304", function()
					remote_park:FireServer()
				end, true))

				frame____________.Parent = frame___________

				@native local function _61()
					for _, job: {any} in board_ do
						job_row(job).Parent = frame___________
					end
				end

				rivet_remake(frame___________, _61, rivet_shows[7])
			end
		end

		rivet_remake(frame___________, _59, rivet_shows[2])
	end

	return frame___________
end

do
	local function _62()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:318")

		if gui == nil then
			return
		end

		input_Menu_actions.open.Pressed:Connect(rivet_thread("`on` at screen.rivet:320", function()
			menu_open = not menu_open
			board_ = {}
			rivet_show_sets(nil, nil, rivet_shows[6], rivet_shows[7])
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Cockpit"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = true

		do
			instruments().Parent = screengui
			local frame_____________ = panel(UDim2.new(0, 12, 0, 12), UDim2.new(0, 520, 0, 92))

			do
				do
					local _63 = Instance.new("UIListLayout")
					_63.Padding = UDim.new(0, 2)
					_63.Parent = frame_____________
				end

				label(job_text(), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 26), GOOD).Parent = frame_____________
				label(ring_text(), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 26), GATE).Parent = frame_____________
				label(landing_text(), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 26), INK).Parent = frame_____________
			end

			frame_____________.Parent = screengui

			do
				local _64 = Instance.new("TextLabel")
				_64.AutoLocalize = false
				_64.RichText = true

				local function _65()
					_64.Text = note
				end

				rivet_follow(_64, _65, rivet_shows[1])

				local function _66()
					_64.Visible = note ~= ""
				end

				rivet_follow(_64, _66, rivet_shows[1])
				_64.Position = UDim2.new(0.5, -300, 0, 64)
				_64.Size = UDim2.new(0, 600, 0, 26)
				_64.BackgroundTransparency = 1
				_64.TextColor3 = WARN
				_64.TextStrokeTransparency = 0.5
				_64.TextScaled = true
				_64.Font = Enum.Font.GothamBold
				_64.Parent = screengui
			end

			label(hint_text(), UDim2.new(0, 12, 1, -34), UDim2.new(1, -24, 0, 22), DIM).Parent = screengui
			local frame______________ = Instance.new("Frame")
			frame______________.Size = UDim2.new(1, 0, 1, 0)
			frame______________.BackgroundTransparency = 1

			local function _67()
				frame______________.Visible = menu_open or not flying
			end

			rivet_follow(frame______________, _67, rivet_shows[2], rivet_shows[6])

			do
				menu().Parent = frame______________
			end

			frame______________.Parent = screengui
		end

		screengui.Parent = gui
	end

	_62()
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
	["craft"] = {
		hold_up = hold_up,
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
