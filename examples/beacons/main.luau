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
	local map, files, shift = "1 0 1435 41 1436 42 1437 41 1438 45 1439 46 1440 45 1441 49 1442 50 1443 51 1444 50 1445 52 1446 50 1447 49 1448 56 1449 57 1450 58 1451 57 1452 59 1453 57 1454 56 1455 63 1456 64 1457 65 1458 64 1459 66 1460 64 1461 67 1462 64 1463 68 1464 64 1465 63 1466 72 1467 73 1468 74 1469 73 1470 75 1471 73 1472 76 1473 73 1474 77 1475 73 1476 72 1477 95 1478 96 1479 97 1480 96 1481 98 1482 96 1483 99 1484 96 1485 100 1486 96 1487 95 1488 104 1489 105 1490 106 1491 105 1492 107 1493 105 1494 108 1495 105 1496 109 1497 105 1498 104 1499 113 1500 114 1501 115 1502 114 1503 116 1504 114 1505 117 1506 114 1507 118 1508 114 1509 113 1510 124 1511 125 1512 126 1513 127 1515 128 1516 129 1520 131 1521 132 1524 131 1525 136 1526 137 1527 138 1529 140 1532 138 1533 144 1534 145 1535 144 1536 149 1537 150 1538 151 1539 152 1540 153 1544 157 1545 158 1546 157 1547 161 1548 162 1549 161 1550 166 1551 167 1552 168 1554 169 1555 170 1556 171 1557 172 1558 171 1559 182 1560 183 1561 182 1562 196 1563 197 1567 201 1568 202 1569 203 1571 205 1572 206 1573 207 1576 210 1577 207 1578 214 1579 215 1580 216 1582 218 1583 219 1585 221 1586 219 1587 225 1588 226 1589 227 1590 226 1591 228 1592 226 1593 229 1594 226 1595 230 1596 226 1597 225 1598 234 1599 235 1600 236 1601 235 1602 237 1603 235 1604 238 1605 235 1606 239 1607 235 1608 234 1609 243 1610 244 1611 245 1612 244 1613 246 1614 244 1615 247 1616 244 1617 248 1618 244 1619 243 1620 253 1621 254 1624 253 1625 257 1626 258 1627 257 1628 262 1629 263 1630 264 1632 266 1633 267 1635 269 1636 267 1637 272 1638 273 1639 272 1640 283 1641 284 1642 283 1643 287 1644 288 1645 289 1646 288 1647 415 1648 416 1649 417 1650 418 1651 419 1652 420 1653 421 1654 422 1655 423 1656 424 1657 426 1658 427 1659 428 1660 427 1661 429 1662 427 1663 426 1664 433 1665 434 1666 433 1667 438 1668 439 1669 440 1670 439 1671 441 1672 439 1673 442 1674 439 1675 443 1676 439 1677 438 1678 447 1679 448 1680 449 1681 448 1682 450 1683 448 1684 451 1685 448 1686 452 1687 448 1688 447 1689 460 1690 482 1691 484 1692 485 1694 488 1699 489 1704 491 1705 492 1706 493 1707 492 1708 494 1709 492 1710 491 1711 498 1712 499 1713 498 1714 502 1715 503 1716 502 1717 506 1718 507 1719 508 1720 509 1721 510 1724 513 1725 510 1726 516 1727 517 1728 518 1729 519 1732 522 1733 519 1734 525 1735 526 1747 525 1748 529 1749 530 1750 531 1751 532 1752 533 1755 536 1756 533 1757 540 1758 541 1759 542 1761 543 1762 544 1763 545 1764 546 1765 547 1766 548 1767 549 1771 550 1772 551 1773 552 1774 553 1775 542 1776 555 1787 558 1788 559 1801 560 1803 563 1804 564 1805 565 1806 566 1807 567 1808 568 1809 569 1810 570 1811 571 1812 572 1813 573 1814 575 1816 578 1817 579 1818 580 1819 581 1820 582 1821 583 1822 584 1823 585 1824 586 1825 588 1827 591 1828 592 1830 593 1831 594 1832 595 1833 596 1834 597 1835 598 1836 599 1837 600 1838 592 1839 602 1841 603 1842 604 1843 605 1844 606 1845 607 1846 608 1847 609 1848 610 1849 611 1850 602 1851 613 1852 614 1853 615 1855 619 1856 620 1857 621 1859 622 1860 623 1861 624 1862 625 1863 626 1864 627 1865 628 1866 621 1867 630 1868 631 1870 632 1871 633 1872 634 1873 635 1874 636 1875 637 1876 638 1877 631 1879 641 1880 642 1881 643 1882 644 1883 645 1884 646 1885 647 1886 648 1887 649 1888 651 1889 652 1892 653 1894 654 1895 655 1896 656 1897 657 1898 658 1899 659 1900 660 1901 661 1902 653 1905 652 1907 643 1908 665 1910 666 1911 667 1912 668 1913 669 1914 670 1915 671 1916 672 1917 665 1919 677 1920 678 1921 679 1923 681 1924 682 1925 683 1926 684 1929 689 1930 690 1934 691 1936 695 1937 696 1938 697 1939 698 1940 699 1943 735 1944 737 1948 738 1949 739 1951 740 1952 741 1953 742 1955 744 1956 745 1958 746 1959 747 1961 749 1963 750 1965 751 1966 752 1968 754 1969 755 1971 756 1972 757 1974 759 1976 760 1978 761 1980 762 1982 736 1993 765 1994 767 1998 768 1999 769 2000 770 2002 771 2003 772 2005 774 2006 775 2008 776 2009 777 2011 779 2013 780 2015 781 2017 782 2019 766 2030 786 2031 788 2035 789 2036 790 2037 791 2039 793 2042 787 2053 797 2054 799 2056 800 2058 801 2060 804 2061 805 2064 806 2073 807 2083 805 2085 822 2086 823 2087 824 2088 825 2089 827 2090 828 2092 829 2094 831 2095 832 2096 833 2097 832 2098 867 2099 868 2103 869 2104 868 2105 873 2106 875 2107 876 2108 877 2110 881 2111 882 2112 883 2113 884 2114 885 2116 887 2120 888 2121 889 2124 892 2125 889 2126 896 2127 897 2137 898 2138 899 2139 900 2140 901 2142 902 2144 904 2145 905 2147 907 2148 908 2150 909 2153 911 2154 912 2156 913 2158 915 2162 916 2163 917 2164 918 2168 919 2171 920 2173 921 2175 924 2176 925 2177 926 2179 928 2180 929 2181 930 2183 931 2185 933 2187 936 2188 937 2189 938 2191 940 2192 941 2193 942 2195 943 2197 945 2198 946 2199 947 2201 949 2203 953 2204 954 2205 955 2206 956 2207 957 2208 958 2210 998 2211 999 2212 1000 2213 1001 2214 1002 2215 1004 2216 1005 2217 1006 2218 1007 2222 1012 2223 1013 2224 1014 2225 1015 2227 1018 2228 1019 2229 1018 2230 1022 2231 1023 2232 1022 2233 1027 2234 1028 2235 1029 2236 1030 2239 1031 2240 1032 2241 1033 2242 1034 2243 1035 2244 1036 2248 1040 2249 1041 2250 1042 2251 1043 2252 1044 2256 1048 2257 1049 2258 1050 2259 1051 2260 1052 2264 1056 2265 1057 2266 1058 2268 1060 2284 1061 2285 1062 2286 1063 2290 1068 2291 1069 2292 1070 2293 1071 2294 1072 2296 1074 2298 1078 2299 1079 2300 1080 2301 1081 2304 1082 2305 1083 2306 1084 2307 1085 2309 1087 2310 1088 2313 1091 2314 1092 2315 1093 2316 1094 2318 1096 2319 1097 2322 1100 2323 1101 2324 1102 2325 1103 2327 1105 2328 1106 2331 1109 2332 1110 2333 1111 2335 1113 2351 1114 2352 1115 2353 1116 2354 1117 2356 1119 2357 1120 2358 1121 2359 1122 2361 1124 2365 1130 2366 1131 2367 1132 2368 1133 2371 1134 2372 1135 2373 1136 2374 1137 2376 1139 2379 1142 2392 1143 2393 1144 2394 1145 2396 1147 2397 1148 2398 1149 2401 1153 2402 1154 2403 1153 2404 1157 2405 1158 2406 1159 2408 1161 2409 1162 2410 1163 2411 1164 2414 1254 2415 1255 2416 1257 2417 1258 2419 1261 2420 1262 2422 1263 2424 1265 2425 1266 2426 1267 2427 1266 2428 1270 2429 1271 2431 1312 2432 1314 2433 1315 2435 1317 2439 1318 2443 1319 2453 1320 2454 1321 2458 1322 2459 1323 2460 1324 2461 1325 2462 1326 2464 1328 2465 1329 2466 1330 2468 1332 2470 1333 2471 1334 2472 1335 2473 1336 2474 1337 2476 1339 2480 1340 2483 1313 2493 1345 2494 1347 2495 1348 2497 1350 2501 1351 2505 1352 2515 1353 2516 1354 2517 1355 2519 1357 2520 1358 2521 1359 2522 1360 2524 1362 2525 1363 2526 1364 2527 1365 2529 1366 2531 1367 2533 1368 2536 1346 2543 1372 2544 1373 2545 1374 2546 1375 2548 1379 2549 1380 2550 1381 2551 1382 2552 1383 2553 1384 2554 1385 2555 1386 2556 1387 2557 1388 2558 1389 2559 1390 2560 1391 2561 1392 2562 1394 2568 1395 2569 1396 2572 1401 2573 1402 2574 1403 2575 1404 2577 1406 2581 1407 2582 1408 2583 1409 2586 1412 2588 1416 2589 1417 2590 1418 2591 1419 2592 1420 2593 1421 2594 1422 2595 1423 2596 1424 2597 1425 2598 1427 2599 1428 2601 1429 2602 1430 2603 1431 2604 1432 2605 1433 2606 1434 2607 1435 2608 1436 2609 1428 2612 1419 2613 1439 2614 1440 2615 1441 2616 1442 2617 1443 2618 1444 2619 1445 2623 1446 2624 1447 2626 1449 2629 1454 2630 1455 2631 1456 2632 1457 2633 1458 2634 1459 2636 1461 2652 1462 2653 1463 2654 1464 2655 1465 2658 1468 2659 1465 2660 1471 2661 1472 2662 1473 2665 1553 2666 1554 2667 1556 2668 1557 2669 1558 2671 1566 2672 1568 2673 1569 2675 1571 2676 1572 2678 1567 2689 1575 2690 1577 2691 1578 2693 1580 2694 1581 2696 1576 2703 1584 2704 1586 2705 1587 2707 1589 2708 1590 2710 1585 2720 1593 2721 1594 2722 1595 2723 1597 2724 1598 2725 1599 2726 1600 2727 1601 2730 1604 2731 1601 2732 1607 2733 1608 2734 1609 2735 1610 2736 1611 2739 1614 2740 1611 2741 1617 2742 1618 2743 1617 2744 1630 2745 1631 2746 1630 2747 1636 2748 1637 2749 1638 2750 1639 2754 1640 2755 1641 2757 1643 2758 1641 2759 1646 2760 1647 2761 1648 2762 1649 2763 1650 2764 1651 2765 1652 2766 1653 2769 1656 2770 1653 2771 1660 2772 1661 2773 1662 2774 1663 2775 1664 2776 1665 2777 1666 2778 1667 2779 1668 2782 1672 2783 1673 2784 1674 2785 1675 2786 1676 2787 1677 2788 1678 2789 1679 2793 1680 2797 1681 2798 1682 2800 1683 2801 1684 2805 1686 2808 1688 2809 1695 2812 1699 2813 1700 2814 1701 2815 1702 2816 1703 2817 1704 2818 1705 2819 1706 2820 1707 2821 1708 2822 1709 2825 1710 2826 1711 2828 1713 2829 1714 2830 1715 2831 1716 2835 1718 2836 1719 2837 1720 2838 1721 2839 1722 2840 1723 2841 1724 2842 1725 2843 1726 2845 1729 2846 1730 2847 1731 2848 1732 2849 1733 2850 1734 2852 1736 2853 1737 2854 1738 2855 1739 2856 1740 2857 1741 2858 1742 2860 1744 2861 1745 2862 1746 2865 1749 2866 1750 2870 1757 2871 1759 2872 1760 2873 1761 2874 1762 2875 1763 2876 1764 2877 1765 2879 1767 2880 1768 2881 1769 2885 1774 2886 1775 2887 1776 2889 2434 2890 2436 2891 2437 2893 0", {"rules.rivet", 0, "look.rivet", 412, "arena.rivet", 454, "fighter.rivet", 701, "combat.rivet", 809, "shots.rivet", 959, "weapons.rivet", 1240, "round.rivet", 1475, "shop.rivet", 1777, "screen.rivet", 1951, "main.rivet", 2430}, debug.info(1, "l") - 11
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
	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] then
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
	local function grow(need: number)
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
	local function uint(at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(out, at, n % 128 + 128)
			n //= 128
			at += 1
		end
		buffer.writeu8(out, at, n)
		return at + 1
	end
	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(at, -n - n - 1)
		end
		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end
	local function str(at: number, s: string): number
		local n = #s
		if at + n + 8 > room then
			grow(at + n + 8)
		end
		at = uint(at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end
	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	local function readuint(b: buffer, at: number, len: number): (number?, number)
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
	local function readint(b: buffer, at: number, len: number): (number?, number)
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
	local cases_Weapon = {Blaster = 0, Scatter = 1, Lance = 2, Mortar = 3}
	local names_Weapon = {"Blaster", "Scatter", "Lance", "Mortar"}
	local cases_Ability = {Dash = 0, Shield = 1, Mend = 2, Turret = 3}
	local names_Ability = {"Dash", "Shield", "Mend", "Turret"}
	local cases_Side = {Red = 0, Blue = 1}
	local names_Side = {"Red", "Blue"}
	local cases_Stage = {Waiting = 0, Starting = 1, Fighting = 2, Over = 3}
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
		at += 1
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
		at += 1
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
		at += 1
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
		buffer.writeu8(out, at, cases_Side[a1.side])
		at += 1
		return taken(at)
	end
	function rivet_pack.shots_flew(a1)
		local at = 0
		local l1 = a1
		at = uint(at, #l1)
		for i2 = 1, #l1 do
			local v3 = l1[i2]
			if at + 42 > room then
				grow(at + 42)
			end
			at = int(at, v3.id)
			buffer.writeu8(out, at, cases_Weapon[v3.weapon])
			at += 1
			buffer.writeu8(out, at, cases_Side[v3.side])
			at += 1
			buffer.writef32(out, at + 0, v3.at.X)
			buffer.writef32(out, at + 4, v3.at.Y)
			buffer.writef32(out, at + 8, v3.at.Z)
			at += 12
			buffer.writef32(out, at + 0, v3.speed.X)
			buffer.writef32(out, at + 4, v3.speed.Y)
			buffer.writef32(out, at + 8, v3.speed.Z)
			at += 12
		end
		return taken(at)
	end
	function rivet_pack.shots_landed(a1)
		local at = 0
		local l1 = a1
		at = uint(at, #l1)
		for i2 = 1, #l1 do
			local v3 = l1[i2]
			if at + 37 > room then
				grow(at + 37)
			end
			at = int(at, v3.id)
			buffer.writef32(out, at + 0, v3.at.X)
			buffer.writef32(out, at + 4, v3.at.Y)
			buffer.writef32(out, at + 8, v3.at.Z)
			at += 12
			buffer.writef64(out, at, v3.blast)
			at += 8
			buffer.writeu8(out, at, cases_Side[v3.side])
			at += 1
		end
		return taken(at)
	end
	function rivet_pack.show_round(a1)
		local at = 0
		buffer.writeu8(out, at, cases_Stage[a1.stage])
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
		buffer.writeu8(out, at, cases_Side[a1])
		at += 1
		return out
	end
	function rivet_pack.show_board(a1)
		local at = 0
		local l1 = a1
		at = uint(at, #l1)
		for i2 = 1, #l1 do
			local v3 = l1[i2]
			at = str(at, v3.name)
			if at + 65 > room then
				grow(at + 65)
			end
			buffer.writeu8(out, at, cases_Side[v3.side])
			at += 1
			at = int(at, v3.kills)
			at = int(at, v3.deaths)
			at = int(at, v3.hurt)
			at = int(at, v3.broke)
		end
		return taken(at)
	end
	function rivet_pack.show_results(a1)
		local at = 0
		if a1.winner == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			at += 1
			buffer.writeu8(out, at, cases_Side[a1.winner])
			at += 1
		end
		at = str(at, a1.best)
		local l1 = a1.rows
		if at + 8 > room then
			grow(at + 8)
		end
		at = uint(at, #l1)
		for i2 = 1, #l1 do
			local v3 = l1[i2]
			at = str(at, v3.name)
			if at + 65 > room then
				grow(at + 65)
			end
			buffer.writeu8(out, at, cases_Side[v3.side])
			at += 1
			at = int(at, v3.kills)
			at = int(at, v3.deaths)
			at = int(at, v3.hurt)
			at = int(at, v3.broke)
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
			at += 1
			buffer.writeu8(out, at, cases_Side[a1])
			at += 1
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
		at += 1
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
