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
	local map, files, shift = "1 0 1444 705 1458 41 1459 42 1460 41 1461 45 1462 46 1463 45 1464 49 1465 50 1466 51 1467 50 1468 52 1469 50 1470 49 1471 56 1472 57 1473 58 1474 57 1475 59 1476 57 1477 56 1478 63 1479 64 1480 65 1481 64 1482 66 1483 64 1484 67 1485 64 1486 68 1487 64 1488 63 1489 72 1490 73 1491 74 1492 73 1493 75 1494 73 1495 76 1496 73 1497 77 1498 73 1499 72 1500 95 1501 96 1502 97 1503 96 1504 98 1505 96 1506 99 1507 96 1508 100 1509 96 1510 95 1511 104 1512 105 1513 106 1514 105 1515 107 1516 105 1517 108 1518 105 1519 109 1520 105 1521 104 1522 113 1523 114 1524 115 1525 114 1526 116 1527 114 1528 117 1529 114 1530 118 1531 114 1532 113 1533 124 1534 125 1535 126 1536 127 1538 128 1539 129 1543 131 1544 132 1547 131 1548 136 1549 137 1550 138 1552 140 1555 138 1556 144 1557 145 1558 144 1559 149 1560 150 1561 151 1562 152 1563 153 1567 157 1568 158 1569 157 1570 161 1571 162 1572 161 1573 166 1574 167 1575 168 1577 169 1578 170 1579 171 1580 172 1581 171 1582 182 1583 183 1584 182 1585 196 1586 197 1590 201 1591 202 1592 203 1594 205 1595 206 1596 207 1599 210 1600 207 1601 214 1602 215 1603 216 1605 218 1606 219 1608 221 1609 219 1610 225 1611 226 1612 227 1613 226 1614 228 1615 226 1616 229 1617 226 1618 230 1619 226 1620 225 1621 234 1622 235 1623 236 1624 235 1625 237 1626 235 1627 238 1628 235 1629 239 1630 235 1631 234 1632 243 1633 244 1634 245 1635 244 1636 246 1637 244 1638 247 1639 244 1640 248 1641 244 1642 243 1643 253 1644 254 1647 253 1648 257 1649 258 1650 257 1651 262 1652 263 1653 264 1655 266 1656 267 1658 269 1659 267 1660 272 1661 273 1662 272 1663 283 1664 284 1665 283 1666 287 1667 288 1668 289 1669 288 1670 415 1671 416 1672 417 1673 418 1674 419 1675 420 1676 421 1677 422 1678 423 1679 424 1680 426 1681 427 1682 428 1683 427 1684 429 1685 427 1686 426 1687 433 1688 434 1689 433 1690 438 1691 439 1692 440 1693 439 1694 441 1695 439 1696 442 1697 439 1698 443 1699 439 1700 438 1701 447 1702 448 1703 449 1704 448 1705 450 1706 448 1707 451 1708 448 1709 452 1710 448 1711 447 1712 460 1713 482 1714 484 1715 485 1717 488 1722 489 1727 491 1728 492 1729 493 1730 492 1731 494 1732 492 1733 491 1734 498 1735 499 1736 498 1737 502 1738 503 1739 502 1740 506 1741 507 1742 508 1743 509 1744 510 1747 513 1748 510 1749 516 1750 517 1751 518 1752 519 1755 522 1756 519 1757 525 1758 526 1770 525 1771 529 1772 530 1773 531 1774 532 1775 533 1778 536 1779 533 1780 540 1781 541 1782 542 1784 543 1785 544 1786 545 1787 546 1788 547 1789 548 1790 549 1794 550 1795 551 1796 552 1797 553 1798 542 1799 555 1810 558 1811 559 1824 560 1826 563 1827 564 1828 565 1829 566 1830 567 1831 568 1832 569 1833 570 1834 571 1835 572 1836 573 1837 575 1839 578 1840 579 1841 580 1842 581 1843 582 1844 583 1845 584 1846 585 1847 586 1848 588 1850 591 1851 592 1853 593 1854 594 1855 595 1856 596 1857 597 1858 598 1859 599 1860 600 1861 592 1862 602 1864 603 1865 604 1866 605 1867 606 1868 607 1869 608 1870 609 1871 610 1872 611 1873 602 1874 613 1875 614 1876 615 1878 619 1879 620 1880 621 1882 622 1883 623 1884 624 1885 625 1886 626 1887 627 1888 628 1889 621 1890 630 1891 631 1893 632 1894 633 1895 634 1896 635 1897 636 1898 637 1899 638 1900 631 1902 641 1903 642 1904 643 1905 644 1906 645 1907 646 1908 647 1909 648 1910 649 1911 651 1912 652 1915 653 1917 654 1918 655 1919 656 1920 657 1921 658 1922 659 1923 660 1924 661 1925 653 1928 652 1930 643 1931 665 1933 666 1934 667 1935 668 1936 669 1937 670 1938 671 1939 672 1940 665 1942 677 1943 678 1944 679 1946 681 1947 682 1948 683 1949 684 1952 689 1953 690 1957 691 1959 695 1960 696 1961 697 1962 698 1963 699 1966 735 1967 737 1971 738 1972 739 1974 740 1975 741 1976 742 1978 744 1979 745 1981 746 1982 747 1984 749 1986 750 1988 751 1989 752 1991 754 1992 755 1994 756 1995 757 1997 759 1999 760 2001 761 2003 762 2005 736 2016 765 2017 767 2021 768 2022 769 2023 770 2025 771 2026 772 2028 774 2029 775 2031 776 2032 777 2034 779 2036 780 2038 781 2040 782 2042 766 2053 786 2054 788 2058 789 2059 790 2060 791 2062 793 2065 787 2076 797 2077 799 2079 800 2081 801 2083 804 2084 805 2087 806 2096 807 2106 805 2108 822 2109 823 2110 824 2111 825 2112 827 2113 828 2115 829 2117 831 2118 832 2119 833 2120 832 2121 867 2122 868 2126 869 2127 868 2128 873 2129 875 2130 876 2131 877 2133 881 2134 882 2135 883 2136 884 2137 885 2139 887 2143 888 2144 889 2147 892 2148 889 2149 896 2150 897 2160 898 2161 899 2162 900 2163 901 2165 902 2167 904 2168 905 2170 907 2171 908 2173 909 2176 911 2177 912 2179 913 2181 915 2185 916 2186 917 2187 918 2191 919 2194 920 2196 921 2198 924 2199 925 2200 926 2202 928 2203 929 2204 930 2206 931 2208 933 2210 936 2211 937 2212 938 2214 940 2215 941 2216 942 2218 943 2220 945 2221 946 2222 947 2224 949 2226 953 2227 954 2228 955 2229 956 2230 957 2231 958 2233 998 2234 999 2235 1000 2236 1001 2237 1002 2238 1004 2239 1005 2240 1006 2241 1007 2245 1012 2246 1013 2247 1014 2248 1015 2250 1018 2251 1019 2252 1018 2253 1022 2254 1023 2255 1022 2256 1027 2257 1028 2258 1029 2259 1030 2262 1031 2263 1032 2264 1033 2265 1034 2266 1035 2267 1036 2271 1040 2272 1041 2273 1042 2274 1043 2275 1044 2279 1048 2280 1049 2281 1050 2282 1051 2283 1052 2287 1056 2288 1057 2289 1058 2291 1060 2307 1061 2308 1062 2309 1063 2313 1068 2314 1069 2315 1070 2316 1071 2317 1072 2319 1074 2321 1078 2322 1079 2323 1080 2324 1081 2327 1082 2328 1083 2329 1084 2330 1085 2332 1087 2333 1088 2336 1091 2337 1092 2338 1093 2339 1094 2341 1096 2342 1097 2345 1100 2346 1101 2347 1102 2348 1103 2350 1105 2351 1106 2354 1109 2355 1110 2356 1111 2358 1113 2374 1114 2375 1115 2376 1116 2377 1117 2379 1119 2380 1120 2381 1121 2382 1122 2384 1124 2388 1130 2389 1131 2390 1132 2391 1133 2394 1134 2395 1135 2396 1136 2397 1137 2399 1139 2402 1142 2415 1143 2416 1144 2417 1145 2419 1147 2420 1148 2421 1149 2424 1153 2425 1154 2426 1153 2427 1157 2428 1158 2429 1159 2431 1161 2432 1162 2433 1163 2434 1164 2437 1254 2438 1255 2439 1257 2440 1258 2442 1261 2443 1262 2445 1263 2447 1265 2448 1266 2449 1267 2450 1266 2451 1270 2452 1271 2454 1312 2455 1314 2456 1315 2458 1317 2462 1318 2466 1319 2476 1320 2477 1321 2481 1322 2482 1323 2483 1324 2484 1325 2485 1326 2487 1328 2488 1329 2489 1330 2491 1332 2493 1333 2494 1334 2495 1335 2496 1336 2497 1337 2499 1339 2503 1340 2506 1313 2516 1345 2517 1347 2518 1348 2520 1350 2524 1351 2528 1352 2538 1353 2539 1354 2540 1355 2542 1357 2543 1358 2544 1359 2545 1360 2547 1362 2548 1363 2549 1364 2550 1365 2552 1366 2554 1367 2556 1368 2559 1346 2566 1372 2567 1373 2568 1374 2569 1375 2571 1379 2572 1380 2573 1381 2574 1382 2575 1383 2576 1384 2577 1385 2578 1386 2579 1387 2580 1388 2581 1389 2582 1390 2583 1391 2584 1392 2585 1394 2591 1395 2592 1396 2595 1401 2596 1402 2597 1403 2598 1404 2600 1406 2604 1407 2605 1408 2606 1409 2609 1412 2611 1416 2612 1417 2613 1418 2614 1419 2615 1420 2616 1421 2617 1422 2618 1423 2619 1424 2620 1425 2621 1427 2622 1428 2624 1429 2625 1430 2626 1431 2627 1432 2628 1433 2629 1434 2630 1435 2631 1436 2632 1428 2635 1419 2636 1439 2637 1440 2638 1441 2639 1442 2640 1443 2641 1444 2642 1445 2646 1446 2647 1447 2649 1449 2652 1454 2653 1455 2654 1456 2655 1457 2656 1458 2657 1459 2659 1461 2675 1462 2676 1463 2677 1464 2678 1465 2681 1468 2682 1465 2683 1471 2684 1472 2685 1473 2688 1553 2689 1554 2690 1556 2691 1557 2692 1558 2694 1566 2695 1568 2696 1569 2698 1571 2699 1572 2701 1567 2712 1575 2713 1577 2714 1578 2716 1580 2717 1581 2719 1576 2726 1584 2727 1586 2728 1587 2730 1589 2731 1590 2733 1585 2743 1593 2744 1594 2745 1595 2746 1597 2747 1598 2748 1599 2749 1600 2750 1601 2753 1604 2754 1601 2755 1607 2756 1608 2757 1609 2758 1610 2759 1611 2762 1614 2763 1611 2764 1617 2765 1618 2766 1617 2767 1630 2768 1631 2769 1630 2770 1636 2771 1637 2772 1638 2773 1639 2777 1640 2778 1641 2780 1643 2781 1641 2782 1646 2783 1647 2784 1648 2785 1649 2786 1650 2787 1651 2788 1652 2789 1653 2792 1656 2793 1653 2794 1660 2795 1661 2796 1662 2797 1663 2798 1664 2799 1665 2800 1666 2801 1667 2802 1668 2805 1672 2806 1673 2807 1674 2808 1675 2809 1676 2810 1677 2811 1678 2812 1679 2816 1680 2820 1681 2821 1682 2823 1683 2824 1684 2828 1686 2831 1688 2832 1695 2835 1699 2836 1700 2837 1701 2838 1702 2839 1703 2840 1704 2841 1705 2842 1706 2843 1707 2844 1708 2845 1709 2848 1710 2849 1711 2851 1713 2852 1714 2853 1715 2854 1716 2858 1718 2859 1719 2860 1720 2861 1721 2862 1722 2863 1723 2864 1724 2865 1725 2866 1726 2868 1729 2869 1730 2870 1731 2871 1732 2872 1733 2873 1734 2875 1736 2876 1737 2877 1738 2878 1739 2879 1740 2880 1741 2881 1742 2883 1744 2884 1745 2885 1746 2888 1749 2889 1750 2893 1757 2894 1759 2895 1760 2896 1761 2897 1762 2898 1763 2899 1764 2900 1765 2902 1767 2903 1768 2904 1769 2908 1774 2909 1775 2910 1776 2912 2434 2913 2436 2914 2437 2916 0", {"rules.rivet", 0, "look.rivet", 412, "arena.rivet", 454, "fighter.rivet", 701, "combat.rivet", 809, "shots.rivet", 959, "weapons.rivet", 1240, "round.rivet", 1475, "shop.rivet", 1777, "screen.rivet", 1951, "main.rivet", 2430}, debug.info(1, "l") - 11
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
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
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
	rivet_until({
		Disconnect = function()
			rivet_leave(sets, show)
		end,
	}, instance)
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
	run()
	rivet_join(sets, show)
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
rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:86", function(beacon_)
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
rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:104", function(relay_)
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
Fighter.loaded:Connect(rivet_thread("`on` at fighter.rivet:103", function(player, fighter: {any})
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
Players.PlayerRemoving:Connect(rivet_thread("`on` at combat.rivet:66", function(player)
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
	task.delay(4, rivet_thread("`after` at weapons.rivet:155", function()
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
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at weapons.rivet:200", @native function()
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
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:235", @native function(dt: number)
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
task.spawn(rivet_thread("`spawn` at round.rivet:284", @native function()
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
Players.PlayerAdded:Connect(rivet_thread("`on` at round.rivet:299", function(player)
	remote_show_round:FireClient(player, rivet_pack.show_round(now_view()))
	remote_show_board:FireClient(player, rivet_pack.show_board(rows()))
end, true))
build_arena()
task.spawn(rivet_thread("`spawn` at main.rivet:6", function()
	rivet_top.run_matches()
end))
rivet_saved_start({Fighter}, { [3485522871] = { Fighter, "coin_pack", rivet_thread("product `coin_pack`", coin_pack, true) } })
return nil
