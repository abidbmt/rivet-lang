--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1337 1652 1347 0 1349 645 1350 646 1352 648 1353 649 1356 652 1357 653 1360 656 1361 657 1364 660 1365 661 1368 664 1369 665 1372 668 1373 669 1376 672 1377 673 1380 676 1382 678 1383 679 1384 678 1385 680 1386 678 1387 681 1388 678 1389 682 1390 678 1391 683 1392 678 1393 684 1394 678 1395 685 1396 678 1397 686 1398 678 1399 687 1400 678 1401 688 1402 678 1403 689 1404 678 1405 690 1406 678 1407 691 1408 678 1409 692 1410 678 1411 693 1412 678 1413 694 1414 678 1415 695 1416 678 1417 696 1418 678 1419 697 1420 678 1421 698 1422 678 1423 699 1424 678 1425 700 1426 678 1427 701 1428 678 1429 702 1430 678 1431 703 1432 678 1433 704 1434 678 1435 705 1436 678 1437 706 1438 678 1439 707 1440 678 1441 708 1442 678 1443 709 1444 678 1445 710 1446 678 1447 711 1448 678 1449 712 1450 678 1451 713 1452 678 1453 714 1454 678 1455 715 1456 678 1457 716 1458 678 1459 717 1460 678 1461 718 1462 678 1463 719 1464 678 1465 720 1466 678 1467 721 1468 678 1469 722 1470 678 1471 723 1472 678 1473 724 1474 678 1475 676 1477 729 1478 730 1480 732 1481 734 1482 732 1483 741 1484 732 1485 756 1486 732 1487 763 1488 732 1489 772 1490 732 1491 781 1492 732 1493 788 1494 732 1495 795 1496 732 1497 804 1498 732 1499 813 1500 732 1501 822 1502 732 1503 831 1504 732 1505 842 1506 732 1507 851 1508 732 1509 860 1510 732 1511 871 1512 732 1513 878 1514 732 1515 889 1516 732 1517 897 1518 732 1519 730 1521 902 1522 903 1524 905 1525 907 1526 905 1527 916 1528 905 1529 929 1530 905 1531 940 1532 905 1533 947 1534 905 1535 956 1536 905 1537 969 1538 905 1539 976 1540 905 1541 983 1542 905 1543 990 1544 905 1545 997 1546 905 1547 1003 1548 905 1549 903 1551 1008 1552 1009 1553 1010 1554 1009 1555 1011 1556 1009 1557 1008 1559 1016 1560 1017 1561 1018 1562 1017 1563 1019 1564 1017 1565 1020 1566 1017 1567 1021 1568 1017 1569 1016 1571 1027 1572 1028 1573 1029 1574 1028 1575 1030 1576 1028 1577 1031 1578 1028 1579 1027 1581 1036 1582 1037 1583 1038 1584 1037 1585 1039 1586 1037 1587 1040 1588 1037 1589 1041 1590 1037 1591 1042 1592 1037 1593 1043 1594 1037 1595 1044 1596 1037 1597 1045 1598 1037 1599 1046 1600 1037 1601 1047 1602 1037 1603 1048 1604 1037 1605 1049 1606 1037 1607 1050 1608 1037 1609 1051 1610 1037 1611 1052 1612 1037 1613 1053 1614 1037 1615 1054 1616 1037 1617 1055 1618 1037 1619 1056 1620 1037 1621 1057 1622 1037 1623 1058 1624 1037 1625 1059 1626 1037 1627 1060 1628 1037 1629 1061 1630 1037 1631 1062 1632 1037 1633 1063 1634 1037 1635 1064 1636 1037 1637 1065 1638 1037 1639 1066 1640 1037 1641 1067 1642 1037 1643 1068 1644 1037 1645 1069 1646 1037 1647 1070 1648 1037 1649 1071 1650 1037 1651 1072 1652 1037 1653 1073 1654 1037 1655 1036 1657 1078 1658 1079 1659 1080 1660 1079 1661 1081 1662 1079 1663 1082 1664 1079 1665 1083 1666 1079 1667 1084 1668 1079 1669 1078 1671 1089 1672 1090 1673 1091 1674 1090 1675 1092 1676 1090 1677 1093 1678 1090 1679 1094 1680 1090 1681 1095 1682 1090 1683 1096 1684 1090 1685 1097 1686 1090 1687 1098 1688 1090 1689 1099 1690 1090 1691 1100 1692 1090 1693 1101 1694 1090 1695 1102 1696 1090 1697 1103 1698 1090 1699 1104 1700 1090 1701 1105 1702 1090 1703 1106 1704 1090 1705 1107 1706 1090 1707 1108 1708 1090 1709 1109 1710 1090 1711 1110 1712 1090 1713 1111 1714 1090 1715 1112 1716 1090 1717 1113 1718 1090 1719 1114 1720 1090 1721 1115 1722 1090 1723 1116 1724 1090 1725 1117 1726 1090 1727 1118 1728 1090 1729 1119 1730 1090 1731 1120 1732 1090 1733 1121 1734 1090 1735 1122 1736 1090 1737 1123 1738 1090 1739 1124 1740 1090 1741 1125 1742 1090 1743 1126 1744 1090 1745 1127 1746 1090 1747 1128 1748 1090 1749 1089 1751 1135 1752 1136 1753 1137 1754 1136 1755 1138 1756 1136 1757 1139 1758 1136 1759 1141 1762 1142 1763 1141 1764 1143 1765 1141 1766 1144 1767 1141 1768 1145 1769 1141 1771 1148 1772 1141 1773 1150 1774 1141 1775 1152 1778 1153 1779 1152 1780 1154 1781 1152 1783 1157 1784 1152 1785 1160 1788 1161 1789 1160 1790 1162 1791 1160 1792 1163 1793 1160 1794 1164 1795 1160 1796 1165 1797 1160 1799 1168 1800 1160 1801 1170 1802 1160 1803 1172 1806 1173 1807 1172 1808 1174 1809 1172 1811 1177 1812 1172 1813 1179 1814 1172 1815 1180 1816 1172 1817 1181 1818 1172 1819 1182 1820 1172 1821 1183 1822 1172 1823 1185 1826 1186 1827 1185 1828 1187 1829 1185 1831 1190 1832 1185 1833 1192 1834 1185 1835 1194 1838 1195 1839 1194 1840 1196 1841 1194 1843 1199 1844 1194 1845 1201 1846 1194 1847 1202 1848 1194 1849 1135 1851 1209 1852 1210 1853 1211 1854 1210 1855 1212 1856 1210 1857 1213 1858 1210 1859 1214 1860 1210 1861 1215 1862 1210 1863 1216 1864 1210 1865 1217 1866 1210 1867 1218 1868 1210 1869 1219 1870 1210 1871 1220 1872 1210 1873 1221 1874 1210 1875 1209 1877 1227 1878 1228 1879 1229 1881 1231 1882 1232 1885 1235 1886 1236 1887 1237 1889 1239 1890 1240 1891 1241 1892 1242 1895 1245 1896 1242 1898 1251 1899 1252 1900 1253 1903 1256 1904 1257 1906 1258 1907 1259 1908 1260 1909 1259 1911 1266 1912 1267 1913 1268 1916 1271 1919 1272 1920 1273 1922 1275 1923 1276 1926 1279 1927 1280 1928 1281 1929 1282 1931 1284 1932 1285 1935 1288 1936 1289 1937 1288 1939 1296 1940 1297 1941 1298 1944 1301 1945 1298 1947 1314 1948 1315 1949 1316 1951 1317 1952 1316 1954 1322 1955 1323 1958 1324 1961 1327 1962 1328 1965 1331 1966 1332 1969 1335 1970 1332 1972 1340 1973 1341 1974 1340 1976 1345 1977 1346 1978 1345 1980 1377 1981 1386 1982 1387 1983 1386 1984 1388 1985 1386 1986 1389 1987 1386 1988 1390 1989 1386 1990 1391 1991 1386 1992 1377 1995 1397 1996 1398 1997 1397 1998 1399 1999 1397 2000 1400 2001 1397 2002 1401 2003 1397 2004 1402 2005 1397 2006 1377 2009 1408 2010 1377 2012 1420 2013 1421 2015 1423 2016 1424 2035 1425 2037 1427 2038 1428 2041 1431 2044 1434 2045 1431 2047 1447 2048 1448 2050 1450 2051 1451 2054 1454 2057 1451 2059 1458 2060 1459 2061 1458 2063 1463 2064 1464 2067 1463 2069 1468 2070 1469 2073 1468 2075 1473 2076 1474 2078 1476 2079 1477 2082 1480 2083 1477 2085 1505 2086 1507 2087 1508 2088 1509 2089 1510 2091 1512 2092 1513 2093 1514 2094 1513 2095 1515 2096 1513 2097 1516 2098 1513 2099 1517 2100 1513 2101 1518 2102 1513 2103 1512 2105 1527 2118 1528 2119 1527 2120 1529 2121 1527 2123 1530 2124 1527 2126 1531 2127 1527 2129 1532 2130 1527 2132 1533 2133 1527 2135 1534 2136 1527 2138 1535 2139 1527 2141 1536 2142 1527 2144 1537 2145 1527 2147 1538 2148 1527 2150 1539 2151 1527 2152 1540 2153 1527 2154 1541 2155 1527 2156 1542 2157 1527 2158 1543 2159 1527 2161 1544 2162 1527 2165 1548 2175 1549 2176 1548 2177 1550 2178 1548 2179 1551 2180 1548 2183 1555 2184 1556 2185 1557 2186 1556 2187 1558 2188 1556 2189 1559 2190 1556 2191 1560 2192 1556 2193 1561 2194 1556 2195 1555 2197 1566 2198 1567 2199 1568 2200 1567 2201 1569 2202 1567 2203 1570 2204 1567 2205 1571 2206 1567 2207 1572 2208 1567 2209 1566 2211 1576 2212 1577 2231 1576 2233 1590 2238 1591 2239 1590 2240 1592 2241 1590 2243 1593 2244 1590 2246 1594 2247 1590 2249 1595 2250 1590 2252 1596 2253 1590 2255 1597 2256 1590 2258 1598 2259 1590 2261 1599 2262 1590 2264 1600 2265 1590 2267 1601 2268 1590 2270 1602 2271 1590 2272 1603 2273 1590 2274 1604 2275 1590 2276 1605 2277 1590 2278 1606 2279 1590 2281 1607 2282 1590 2285 1610 2287 1611 2288 1610 2289 1612 2290 1610 2291 1613 2292 1610 2295 1617 2296 1618 2297 1619 2298 1618 2299 1620 2300 1618 2301 1621 2302 1618 2303 1622 2304 1618 2305 1623 2306 1618 2307 1617 2309 1628 2310 1629 2311 1630 2312 1629 2313 1631 2314 1629 2315 1632 2316 1629 2317 1633 2318 1629 2319 1634 2320 1629 2321 1628 2323 1638 2324 1639 2343 1638 2345 1669 2356 1670 2367 1698 2368 1699 2370 1701 2371 1702 2373 1703 2374 1704 2376 1706 2377 1707 2378 1708 2384 1701 2386 2066 2387 2067 2388 2066 2390 2070 2391 2071 2394 2072 2395 2073 2396 2074 2397 2075 2398 2076 2399 2077 2400 2071 2401 2070 2403 2081 2404 2082 2405 2083 2406 2084 2407 2085 2408 2086 2409 2087 2411 2088 2412 2089 2418 2090 2426 2091 2433 2082 2434 2091 2436 2095 2437 2096 2438 2097 2439 2096 2441 2100 2442 2101 2443 2102 2444 2101 2446 2105 2447 2106 2448 2107 2449 2106 2451 2110 2452 2111 2453 2112 2454 2111 2456 2115 2458 2116 2459 2117 2465 2119 2470 2120 2474 2121 2479 2122 2480 2123 2481 2124 2482 2125 2483 2126 2484 2127 2485 2128 2487 2129 2488 2130 2495 2120 2497 2133 2502 2134 2507 2135 2508 2136 2509 2137 2510 2138 2511 2139 2512 2140 2513 2141 2514 2133 2517 2144 2521 2145 2527 2146 2532 2147 2533 2148 2534 2149 2535 2150 2536 2151 2537 2152 2538 2153 2540 2154 2541 2155 2548 2144 2549 2158 2552 2159 2554 2161 2558 2162 2562 2165 2563 2167 2574 2168 2582 2170 2587 2171 2592 2172 2593 2173 2594 2174 2595 2175 2596 2176 2597 2177 2598 2170 2602 2167 2605 2158 2606 2182 2609 2183 2611 2185 2615 2186 2622 2182 2623 2190 2626 2191 2628 2193 2632 2194 2639 2190 2642 2119 2644 2200 2645 2201 2651 2202 2656 2203 2661 2204 2662 2205 2663 2206 2664 2207 2665 2208 2666 2202 2670 2201 2677 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/parts.rivet", 177, "rivet/language.rivet", 577, "rivet/text.rivet", 1204, "rivet/random.rivet", 1347, "rules.rivet", 1372, "look.rivet", 1499, "say.rivet", 1520, "spanish.rivet", 1584, "flock.rivet", 1646, "rivet/note.rivet", 1697, "meadow.rivet", 1711, "screen.rivet", 2057, "main.rivet", 2212}, debug.info(1, "l") - 10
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

local function rivet_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function rivet_hex(colour: Color3): string
	return string.format("#%02x%02x%02x", math.floor(colour.R * 255 + 0.5), math.floor(colour.G * 255 + 0.5), math.floor(colour.B * 255 + 0.5))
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
	rivet_set(), -- feed
	rivet_set(), -- board
	rivet_set(), -- note
	rivet_set(), -- Flock.basket
	rivet_set(), -- Flock.birds
	rivet_set(), -- Flock.coins
	rivet_set(), -- Flock.eggs
	rivet_set(), -- the entries of every [Bird: int]
	rivet_set(), -- Board.says
	rivet_set(), -- UserInputService.PreferredInput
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

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[10]) end)
rivet_watch_tag("Board", "Part", "says", rivet_shows[9])
local rivet_names_Sign = {"Incubator", "Baskets", "Hearth"}

local function rivet_Board_says(i: Instance): any
	local v = i:GetAttribute("says")
	local c = if type(v) == "string" then table.find(rivet_names_Sign, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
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

local Say_YourFlock = table.freeze({"YourFlock"})
local Say_HowTo = table.freeze({"HowTo"})
local Say_RareHatches = table.freeze({"RareHatches"})
local Say_Richest = table.freeze({"Richest"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_synced_feed = rivet_remotes:WaitForChild("synced_feed")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")
local remote_input_Hands_work = rivet_remotes:WaitForChild("input Hands.work")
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

	local cases_Say = {Full = 0, Empty = 1, Hatched = 2, RareHatch = 3, BasketCosts = 4, BiggerBasket = 5, WarmthCosts = 6, Warmer = 7, Coins = 8, Basket = 9, Odds = 10, Prices = 11, YourFlock = 12, HowTo = 13, RareHatches = 14, Richest = 15, Place = 16}

	@native function rivet_unpack.synced_feed(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local c4 = buffer.readu8(b, at)
			at += 1
			local v3

			if c4 == 0 then
				local v5
				v5, at = readint(b, at, len)
				v3 = {"Full", v5}
			elseif c4 == 1 then
				v3 = {"Empty"}
			elseif c4 == 2 then
				local n7
				n7, at = readuint(b, at, len)
				local v6 = {}

				for _ = 1, n7 do
					local k8 = buffer.readu8(b, at)
					at += 1
					local v9
					v9, at = readint(b, at, len)
					v6[k8] = v9
				end

				v3 = {"Hatched", v6}
			elseif c4 == 3 then
				local n11
				n11, at = readuint(b, at, len)
				local v10 = buffer.readstring(b, at, n11)
				at += n11
				local v12 = buffer.readu8(b, at)
				at += 1
				local v13
				v13, at = readint(b, at, len)
				v3 = {"RareHatch", v10, v12, v13}
			elseif c4 == 4 then
				local v14
				v14, at = readint(b, at, len)
				v3 = {"BasketCosts", v14}
			elseif c4 == 5 then
				local v15
				v15, at = readint(b, at, len)
				v3 = {"BiggerBasket", v15}
			elseif c4 == 6 then
				local v16
				v16, at = readint(b, at, len)
				v3 = {"WarmthCosts", v16}
			elseif c4 == 7 then
				local v17
				v17, at = readint(b, at, len)
				v3 = {"Warmer", v17}
			elseif c4 == 8 then
				local v18
				v18, at = readint(b, at, len)
				local v19
				v19, at = readint(b, at, len)
				v3 = {"Coins", v18, v19}
			elseif c4 == 9 then
				local v20
				v20, at = readint(b, at, len)
				local v21
				v21, at = readint(b, at, len)
				v3 = {"Basket", v20, v21}
			elseif c4 == 10 then
				local v22 = buffer.readu8(b, at)
				at += 1
				local v23
				v23, at = readint(b, at, len)
				local v24
				v24, at = readint(b, at, len)
				v3 = {"Odds", v22, v23, v24}
			elseif c4 == 11 then
				local v25
				v25, at = readint(b, at, len)
				local v26
				v26, at = readint(b, at, len)
				v3 = {"Prices", v25, v26}
			elseif c4 == 12 then
				v3 = Say_YourFlock
			elseif c4 == 13 then
				v3 = Say_HowTo
			elseif c4 == 14 then
				v3 = Say_RareHatches
			elseif c4 == 15 then
				v3 = Say_Richest
			else
				local v27
				v27, at = readint(b, at, len)
				local n29
				n29, at = readuint(b, at, len)
				local v28 = buffer.readstring(b, at, n29)
				at += n29
				local v30
				v30, at = readint(b, at, len)
				v3 = {"Place", v27, v28, v30}
			end

			a1[i2] = v3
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
				local v6
				v6, at = readint(b, at, len)
				v3 = {name = v4, coins = v6}
			end

			a1[i2] = v3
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

local input_Hands, input_Hands_actions = rivet_input("Hands", {
	{ "work", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Use", "presses", remote_input_Hands_work },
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

local Flock = rivet_mine("Flock", function()
	return {coins = 0, eggs = 0, birds = {}, basket = 0, warmth = 0}
end, {
	{"coins", "int", nil},
	{"eggs", "int", nil},
	{"birds", {key = {cases = {"Sparrow", "Goose", "Owl", "Peacock", "Phoenix"}}, map = "int"}, nil},
	{"basket", "int", nil},
	{"warmth", "int", nil},
}, rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8])

local Say_text_in_English, Sign_text_in_English, counted, one, hatched, Say_text_in_Spanish, Sign_text_in_Spanish, counted_, one_, hatched_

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

local function plural_of(n: number, language: number)
	local i: number = math.abs(n)

	if language == 0 or language == 3 or language == 5 or language == 11 or language == 18 or language == 20 or language == 22 or language == 26 or language == 43 then
		return if i == 1 then 1 else 5
	elseif language == 1 then
		return if i == 0 then 0 else if i == 1 then 1 else if i == 2 then 2 else if i % 100 >= 3 and i % 100 <= 10 then 3 else if i % 100 >= 11 and i % 100 <= 99 then 4 else 5
	elseif language == 2 or language == 21 then
		return if i == 0 or i == 1 then 1 else 5
	elseif language == 4 or language == 9 or language == 36 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else 5
	elseif language == 10 or language == 38 then
		return if i == 1 then 1 else if i >= 2 and i <= 4 then 3 else 5
	elseif language == 12 or language == 13 or language == 14 or language == 16 or language == 19 or language == 41 then
		return if i == 1 then 1 else 5
	elseif language == 15 then
		return if i == 1 or i == 2 or i == 3 or i % 10 ~= 4 and i % 10 ~= 6 and i % 10 ~= 9 then 1 else 5
	elseif language == 17 then
		return if i == 0 or i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 24 then
		return if i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 29 then
		return if i % 10 == 0 or i % 100 >= 11 and i % 100 <= 19 then 0 else if i % 10 == 1 and i % 100 ~= 11 then 1 else 5
	elseif language == 30 then
		return if i % 10 == 1 and not (i % 100 >= 11 and i % 100 <= 19) then 1 else if i % 10 >= 2 and i % 10 <= 9 and not (i % 100 >= 11 and i % 100 <= 19) then 3 else 5
	elseif language == 32 then
		return if i == 1 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else if i ~= 1 and i % 10 >= 0 and i % 10 <= 1 or i % 10 >= 5 and i % 10 <= 9 or i % 100 >= 12 and i % 100 <= 14 then 4 else 5
	elseif language == 33 then
		return if i >= 0 and i <= 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 34 then
		return if i == 1 then 1 else if i == 0 or i ~= 1 and i % 100 >= 1 and i % 100 <= 19 then 3 else 5
	elseif language == 35 or language == 44 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else if i % 10 == 0 or i % 10 >= 5 and i % 10 <= 9 or i % 100 >= 11 and i % 100 <= 14 then 4 else 5
	elseif language == 37 then
		return if i == 0 or i == 1 then 1 else 5
	elseif language == 39 then
		return if i % 100 == 1 then 1 else if i % 100 == 2 then 2 else if i % 100 >= 3 and i % 100 <= 4 then 3 else 5
	elseif language == 40 then
		return if i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	else
		return 5
	end
end

local function ordinal_plural_of(n: number, language: number)
	local i: number = math.abs(n)

	if language == 0 then
		return if i == 1 then 1 else if i % 10 == 4 and i % 100 ~= 14 then 4 else 5
	elseif language == 2 then
		return if i == 1 or i == 5 or i == 7 or i == 8 or i == 9 or i == 10 then 1 else if i == 2 or i == 3 then 2 else if i == 4 then 3 else if i == 6 then 4 else 5
	elseif language == 13 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 == 2 and i % 100 ~= 12 then 2 else if i % 10 == 3 and i % 100 ~= 13 then 3 else 5
	elseif language == 15 or language == 17 or language == 31 or language == 34 or language == 45 then
		return if i == 1 then 1 else 5
	elseif language == 18 then
		return if i == 1 then 1 else if i == 0 or (i % 100 >= 2 and i % 100 <= 20 or i % 100 == 40 or i % 100 == 60 or i % 100 == 80) then 4 else 5
	elseif language == 21 then
		return if i == 1 then 1 else if i == 2 or i == 3 then 2 else if i == 4 then 3 else if i == 6 then 4 else 5
	elseif language == 22 then
		return if i == 1 or i == 5 then 1 else 5
	elseif language == 24 then
		return if i == 11 or i == 8 or i == 80 or i == 800 then 4 else 5
	elseif language == 26 then
		return if i % 10 == 6 or i % 10 == 9 or i % 10 == 0 and i ~= 0 then 4 else 5
	elseif language == 41 then
		return if (i % 10 == 1 or i % 10 == 2) and i % 100 ~= 11 and i % 100 ~= 12 then 1 else 5
	elseif language == 44 then
		return if i % 10 == 3 and i % 100 ~= 13 then 3 else 5
	else
		return 5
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

local function list_two(language: number)
	if language == 0 then
		return " dhe "
	elseif language == 1 then
		return " و"
	elseif language == 2 then
		return " এবং "
	elseif language == 3 or language == 11 then
		return " og "
	elseif language == 5 or language == 35 or language == 36 then
		return " и "
	elseif language == 6 then
		return "နှင့် "
	elseif language == 7 or language == 8 then
		return "和"
	elseif language == 10 or language == 38 then
		return " a" .. utf8.char(160)
	elseif language == 12 then
		return " en "
	elseif language == 13 then
		return " and "
	elseif language == 14 or language == 16 then
		return " ja "
	elseif language == 15 then
		return " at "
	elseif language == 17 then
		return " et "
	elseif language == 18 then
		return " და "
	elseif language == 19 then
		return " und "
	elseif language == 20 then
		return " και "
	elseif language == 21 then
		return " और "
	elseif language == 22 then
		return " és "
	elseif language == 23 or language == 31 then
		return " dan "
	elseif language == 24 or language == 33 then
		return " e "
	elseif language == 25 then
		return "、"
	elseif language == 26 then
		return " және "
	elseif language == 27 then
		return " និង" .. utf8.char(8203)
	elseif language == 28 then
		return " 및 "
	elseif language == 29 then
		return " un "
	elseif language == 30 then
		return " ir "
	elseif language == 34 then
		return " și "
	elseif language == 37 then
		return " සහ "
	elseif language == 39 then
		return " in "
	elseif language == 40 then
		return " y "
	elseif language == 41 then
		return " och "
	elseif language == 42 then
		return "และ"
	elseif language == 43 then
		return " ve "
	elseif language == 44 then
		return " і "
	elseif language == 45 then
		return " và "
	else
		return " i "
	end
end

local function list_more(language: number)
	if language == 1 then
		return " و"
	elseif language == 6 then
		return " - "
	elseif language == 7 or language == 8 or language == 25 then
		return "、"
	elseif language == 42 then
		return " "
	else
		return ", "
	end
end

local function list_last(language: number)
	if language == 0 then
		return " dhe "
	elseif language == 1 then
		return " و"
	elseif language == 2 then
		return " এবং "
	elseif language == 3 or language == 11 then
		return " og "
	elseif language == 5 or language == 35 or language == 36 then
		return " и "
	elseif language == 6 then
		return "နှင့် "
	elseif language == 7 or language == 8 then
		return "和"
	elseif language == 10 then
		return " a" .. utf8.char(160)
	elseif language == 12 then
		return " en "
	elseif language == 13 then
		return " and "
	elseif language == 14 or language == 16 then
		return " ja "
	elseif language == 15 then
		return ", at "
	elseif language == 17 then
		return " et "
	elseif language == 18 then
		return " და "
	elseif language == 19 then
		return " und "
	elseif language == 20 then
		return " και "
	elseif language == 21 then
		return ", और "
	elseif language == 22 then
		return " és "
	elseif language == 23 then
		return ", dan "
	elseif language == 24 or language == 33 then
		return " e "
	elseif language == 25 then
		return "、"
	elseif language == 26 then
		return ", "
	elseif language == 27 then
		return " និង "
	elseif language == 28 then
		return " 및 "
	elseif language == 29 then
		return " un "
	elseif language == 30 then
		return " ir "
	elseif language == 31 then
		return " dan "
	elseif language == 34 then
		return " și "
	elseif language == 37 then
		return ", සහ "
	elseif language == 38 then
		return " a "
	elseif language == 39 then
		return " in "
	elseif language == 40 then
		return " y "
	elseif language == 41 then
		return " och "
	elseif language == 42 then
		return " และ"
	elseif language == 43 then
		return " ve "
	elseif language == 44 then
		return " і "
	elseif language == 45 then
		return " và "
	else
		return " i "
	end
end

local function ordinal_parts(place: number, language: number)
	if language == 1 or language == 20 or language == 35 then
		return "", ""
	elseif language == 7 or language == 8 or language == 25 then
		return "第", ""
	elseif language == 12 then
		return "", "e"
	elseif language == 13 then
		local after: string

		if place == 1 then
			after = "st"
		elseif place == 2 then
			after = "nd"
		elseif place == 3 then
			after = "rd"
		else
			after = "th"
		end

		return "", after
	elseif language == 15 then
		return "ika", ""
	elseif language == 17 then
		local after: string

		if place == 1 then
			after = "er"
		else
			after = "e"
		end

		return "", after
	elseif language == 21 then
		local after: string

		if place == 1 then
			after = "ला"
		elseif place == 2 then
			after = "रा"
		elseif place == 3 then
			after = "था"
		elseif place == 4 then
			after = "ठा"
		else
			after = "वाँ"
		end

		return "", after
	elseif language == 23 then
		return "ke-", ""
	elseif language == 26 then
		local after: string

		if place == 4 then
			after = "-шы"
		else
			after = "-ші"
		end

		return "", after
	elseif language == 27 then
		return "ទី", ""
	elseif language == 28 then
		return "", "번째"
	elseif language == 33 then
		return "", "º"
	elseif language == 34 then
		return "", "a"
	elseif language == 40 then
		return "", ".º"
	elseif language == 41 then
		local after: string

		if place == 1 then
			after = ":a"
		else
			after = ":e"
		end

		return "", after
	elseif language == 42 then
		return "ที่" .. utf8.char(160), ""
	elseif language == 44 then
		local after: string

		if place == 3 then
			after = "-ій"
		else
			after = "-ий"
		end

		return "", after
	elseif language == 45 then
		return "thứ ", ""
	else
		return nil
	end
end

local function suffix(step: number)
	if step == 1 then
		return "K"
	elseif step == 2 then
		return "M"
	elseif step == 3 then
		return "B"
	elseif step == 4 then
		return "T"
	elseif step == 5 then
		return "Qd"
	elseif step == 6 then
		return "Qn"
	elseif step == 7 then
		return "Sx"
	elseif step == 8 then
		return "Sp"
	elseif step == 9 then
		return "Oc"
	elseif step == 10 then
		return "No"
	else
		return "Dc"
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
	local _1 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _1[1], _1[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else decimal_sign(language) .. string.sub(part, 2)
	return sign .. commas(whole, language) .. fraction
end

@native local function short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _2 = math.floor(math.abs(n))
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _2)
	local sign: string = if n <= -1 then "-" else ""
	local size: number = string.len(digits)

	if size <= 3 then
		return sign .. digits
	end

	local step: number = math.min((size - 1) // 3, 11)
	local head: number = size - step * 3
	local shown: string = string.sub(digits, 1, math.max(head, 3))
	local after: string = string.sub(shown, head + 1)

	while string.sub(after, -1) == "0" do
		after = string.sub(after, 1, -2)
	end

	local point: string = if after == "" then "" else decimal_sign(language) .. after
	return sign .. string.sub(shown, 1, head) .. point .. suffix(step)
end

local function count(n: number, one__: string, many: string?, language: number)
	if plural_of(n, language) == 1 then
		return grouped(n, 0, language) .. " " .. one__
	end

	return grouped(n, 0, language) .. " " .. (many or one__ .. "s")
end

local function ordinal(n: number, language: number)
	local number: string = grouped(n, 0, language)
	local _3 = rivet_tuple(2, ordinal_parts(ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _3[1], _3[2]
	return before .. number .. after
end

local function listed(names: {any}, language: number)
	local names_len: number = #names

	if names_len == 0 then
		return ""
	end

	if names_len == 1 then
		return names[1]
	end

	if names_len == 2 then
		return names[1] .. list_two(language) .. names[2]
	end

	return table.concat(rivet_sub_list(names, 1, names_len - 1), list_more(language)) .. list_last(language) .. names[names_len]
end

local function language_of(player)
	return language_of_locale(player.LocaleId) or 13
end

local function language_here()
	return language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
end

@native local function Bird_coins(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 8
	elseif self == 2 then
		return 60
	elseif self == 3 then
		return 900
	else
		return 25000
	end
end

local function Bird_base_chance(self: number)
	if self == 0 then
		return 7000
	elseif self == 1 then
		return 2300
	elseif self == 2 then
		return 600
	elseif self == 3 then
		return 90
	else
		return 10
	end
end

@native local function Bird_rare(self: number)
	return self == 2 or self == 3 or self == 4
end

@native local function chance(bird: number, warmth: number)
	local lift: number = 1.5 ^ warmth

	if bird == 0 then
		local _4 = {0, 1, 2, 3, 4}
		local _5 = {}
		local _6 = 0

		for _, b: number in _4 do
			if b ~= 0 then
				_6 += 1
				_5[_6] = b
			end
		end

		local _7 = _5
		local _8 = table.create(#_7)

		for _9, b: number in _7 do
			_8[_9] = chance(b, warmth)
		end

		local rarer: {any} = _8
		local taken: number = 0

		for _, c: number in rarer do
			taken += c
		end

		return math.max(10000 - taken, 1000)
	end

	return if Bird_rare(bird) then Bird_base_chance(bird) * lift else Bird_base_chance(bird)
end

@native local function odds(bird: number, warmth: number)
	local all: number = 0

	for b: number = 0, 4 do
		all = all + chance(b, warmth)
	end

	local _10 = math.round(all / chance(bird, warmth))
	if _10 * 0 ~= 0 then rivet_whole("math.round") end
	return _10
end

local function basket_holds(size: number)
	return 3 + size * 2
end

local function basket_price(size: number)
	local _11 = math.round(50 * 6 ^ size)
	if _11 * 0 ~= 0 then rivet_whole("math.round") end
	return _11
end

local function warmth_price(warmth: number)
	local _12 = math.round(200 * 8 ^ warmth)
	if _12 * 0 ~= 0 then rivet_whole("math.round") end
	return _12
end

@native local function income(birds: {any})
	local coins: number = 0

	for bird: number, n: number in birds do
		coins = coins + Bird_coins(bird) * n
	end

	return coins
end

local SHELL: Color3 = Color3.fromRGB(250, 244, 228)
local PANEL: Color3 = Color3.fromRGB(28, 32, 30)
local LIGHT: Color3 = Color3.fromRGB(246, 242, 230)
local DIM: Color3 = Color3.fromRGB(160, 164, 150)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)

local function bird_colour(bird: number)
	if bird == 0 then
		return Color3.fromRGB(176, 136, 96)
	elseif bird == 1 then
		return Color3.fromRGB(236, 236, 236)
	elseif bird == 2 then
		return Color3.fromRGB(150, 110, 200)
	elseif bird == 3 then
		return Color3.fromRGB(40, 170, 190)
	else
		return Color3.fromRGB(255, 96, 40)
	end
end

local function Say_text(self: {any}, language: number)
	if language == 40 then
		return Say_text_in_Spanish(self)
	else
		return Say_text_in_English(self)
	end
end

function Say_text_in_English(self: {any})
	local _13 = self[1]

	if _13 == "Full" then
		local holds = self[2]
		return `Your basket holds {rivet_rich(count(holds, "egg", nil, 13))}: hatch them at the incubator`
	elseif _13 == "Empty" then
		return "Your basket is empty: pick up eggs on the meadow"
	elseif _13 == "Hatched" then
		local got = self[2]
		return `You hatched {rivet_rich(listed(hatched(got), 13))}`
	elseif _13 == "RareHatch" then
		local who, bird, odds_ = self[2], self[3], self[4]
		return `<b>{rivet_rich(who)}</b> hatched <font color="{rivet_hex(bird_colour(bird))}">{rivet_rich(one(bird))}</font>, 1 in {rivet_rich(grouped(odds_, 0, 13))}`
	elseif _13 == "BasketCosts" then
		local price = self[2]
		return `A bigger basket costs <b>{rivet_rich(short(price, 13))}</b> coins`
	elseif _13 == "BiggerBasket" then
		local holds = self[2]
		return `Your basket holds <b>{rivet_rich(count(holds, "egg", nil, 13))}</b> now`
	elseif _13 == "WarmthCosts" then
		local price = self[2]
		return `More warmth costs <b>{rivet_rich(short(price, 13))}</b> coins`
	elseif _13 == "Warmer" then
		local warmth = self[2]
		return `The incubator is warmer: warmth <b>{warmth}</b>`
	elseif _13 == "Coins" then
		local coins, income_ = self[2], self[3]
		return `<b>{rivet_rich(short(coins, 13))}</b> coins <font color="{rivet_hex(DIM)}">+{rivet_rich(grouped(income_, 0, 13))} a second</font>`
	elseif _13 == "Basket" then
		local eggs, holds = self[2], self[3]
		return `Basket: {rivet_rich(count(eggs, "egg", nil, 13))} of {holds}`
	elseif _13 == "Odds" then
		local bird, held, odds_ = self[2], self[3], self[4]
		return `<font color="{rivet_hex(bird_colour(bird))}"><b>{rivet_rich(counted(bird, held))}</b></font> <font color="{rivet_hex(DIM)}">1 in {rivet_rich(grouped(odds_, 0, 13))}</font>`
	elseif _13 == "Prices" then
		local basket, warmth = self[2], self[3]
		return `Basket <b>{rivet_rich(short(basket, 13))}</b>, warmth <b>{rivet_rich(short(warmth, 13))}</b>`
	elseif _13 == "YourFlock" then
		return "Your flock"
	elseif _13 == "HowTo" then
		return "Hatch, or buy, where you stand"
	elseif _13 == "RareHatches" then
		return "Rare hatches"
	elseif _13 == "Richest" then
		return "Richest flocks"
	else
		local place, name, coins = self[2], self[3], self[4]
		return `{rivet_rich(ordinal(place, 13))} <b>{rivet_rich(name)}</b> {rivet_rich(short(coins, 13))}`
	end
end

local function Sign_text(self: number, language: number)
	if language == 40 then
		return Sign_text_in_Spanish(self)
	else
		return Sign_text_in_English(self)
	end
end

function Sign_text_in_English(self: number)
	if self == 0 then
		return "<b>Incubator</b>"
	elseif self == 1 then
		return "<b>Baskets</b><br/>each holds two more"
	else
		return "<b>Hearth</b><br/>rare birds hatch more"
	end
end

function counted(bird: number, n: number)
	if bird == 0 then
		return count(n, "Sparrow", nil, 13)
	elseif bird == 1 then
		return count(n, "Goose", "Geese", 13)
	elseif bird == 2 then
		return count(n, "Owl", nil, 13)
	elseif bird == 3 then
		return count(n, "Peacock", nil, 13)
	else
		return count(n, "Phoenix", "Phoenixes", 13)
	end
end

function one(bird: number)
	if bird == 0 then
		return "a Sparrow"
	elseif bird == 1 then
		return "a Goose"
	elseif bird == 2 then
		return "an Owl"
	elseif bird == 3 then
		return "a Peacock"
	else
		return "a Phoenix"
	end
end

function hatched(got: {any})
	local _14 = {0, 1, 2, 3, 4}
	local _15 = {}
	local _16 = 0

	for _, b: number in _14 do
		if (got[b] or 0) > 0 then
			_16 += 1
			_15[_16] = b
		end
	end

	local _17 = _15
	local _18 = table.create(#_17)

	for _19, b: number in _17 do
		_18[_19] = counted(b, got[b] or 0)
	end

	return _18
end

function Say_text_in_Spanish(self: {any})
	local _20 = self[1]

	if _20 == "Full" then
		local holds = self[2]
		return `Tu cesta lleva {rivet_rich(count(holds, "huevo", "huevos", 40))}: incúbalos en la incubadora`
	elseif _20 == "Empty" then
		return "Tu cesta está vacía: recoge huevos en el prado"
	elseif _20 == "Hatched" then
		local got = self[2]
		return `Incubaste {rivet_rich(listed(hatched_(got), 40))}`
	elseif _20 == "RareHatch" then
		local who, bird, odds_ = self[2], self[3], self[4]
		return `<b>{rivet_rich(who)}</b> incubó <font color="{rivet_hex(bird_colour(bird))}">{rivet_rich(one_(bird))}</font>, 1 de cada {rivet_rich(grouped(odds_, 0, 40))}`
	elseif _20 == "BasketCosts" then
		local price = self[2]
		return `Una cesta más grande cuesta <b>{rivet_rich(short(price, 40))}</b> monedas`
	elseif _20 == "BiggerBasket" then
		local holds = self[2]
		return `Tu cesta lleva <b>{rivet_rich(count(holds, "huevo", "huevos", 40))}</b> ahora`
	elseif _20 == "WarmthCosts" then
		local price = self[2]
		return `Más calor cuesta <b>{rivet_rich(short(price, 40))}</b> monedas`
	elseif _20 == "Warmer" then
		local warmth = self[2]
		return `La incubadora está más caliente: calor <b>{warmth}</b>`
	elseif _20 == "Coins" then
		local coins, income_ = self[2], self[3]
		return `<b>{rivet_rich(short(coins, 40))}</b> monedas <font color="{rivet_hex(DIM)}">+{rivet_rich(grouped(income_, 0, 40))} por segundo</font>`
	elseif _20 == "Basket" then
		local eggs, holds = self[2], self[3]
		return `Cesta: {rivet_rich(count(eggs, "huevo", "huevos", 40))} de {holds}`
	elseif _20 == "Odds" then
		local bird, held, odds_ = self[2], self[3], self[4]
		return `<font color="{rivet_hex(bird_colour(bird))}"><b>{rivet_rich(counted_(bird, held))}</b></font> <font color="{rivet_hex(DIM)}">1 de cada {rivet_rich(grouped(odds_, 0, 40))}</font>`
	elseif _20 == "Prices" then
		local basket, warmth = self[2], self[3]
		return `Cesta <b>{rivet_rich(short(basket, 40))}</b>, calor <b>{rivet_rich(short(warmth, 40))}</b>`
	elseif _20 == "YourFlock" then
		return "Tu bandada"
	elseif _20 == "HowTo" then
		return "Incuba o compra donde estés"
	elseif _20 == "RareHatches" then
		return "Nacimientos raros"
	elseif _20 == "Richest" then
		return "Bandadas más ricas"
	else
		local place, name, coins = self[2], self[3], self[4]
		return `{rivet_rich(ordinal(place, 40))} <b>{rivet_rich(name)}</b> {rivet_rich(short(coins, 40))}`
	end
end

function Sign_text_in_Spanish(self: number)
	if self == 0 then
		return "<b>Incubadora</b>"
	elseif self == 1 then
		return "<b>Cestas</b><br/>cada una lleva dos más"
	else
		return "<b>Hogar</b><br/>los pájaros raros nacen más"
	end
end

function counted_(bird: number, n: number)
	if bird == 0 then
		return count(n, "Gorrión", "Gorriones", 40)
	elseif bird == 1 then
		return count(n, "Ganso", "Gansos", 40)
	elseif bird == 2 then
		return count(n, "Búho", "Búhos", 40)
	elseif bird == 3 then
		return count(n, "Pavo real", "Pavos reales", 40)
	else
		return count(n, "Fénix", "Fénix", 40)
	end
end

function one_(bird: number)
	if bird == 0 then
		return "un Gorrión"
	elseif bird == 1 then
		return "un Ganso"
	elseif bird == 2 then
		return "un Búho"
	elseif bird == 3 then
		return "un Pavo real"
	else
		return "un Fénix"
	end
end

function hatched_(got: {any})
	local _21 = {0, 1, 2, 3, 4}
	local _22 = {}
	local _23 = 0

	for _, b: number in _21 do
		if (got[b] or 0) > 0 then
			_23 += 1
			_22[_23] = b
		end
	end

	local _24 = _22
	local _25 = table.create(#_24)

	for _26, b: number in _24 do
		_25[_26] = counted_(b, got[b] or 0)
	end

	return _25
end

local feed: {any} = {}

local function synced_feed(value: {any})
	feed = value
	rivet_show(rivet_shows[1])
end

remote_synced_feed.OnClientEvent:Connect(rivet_thread("remote `synced_feed`", function(...)
	synced_feed(rivet_unpack.synced_feed(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[2])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

local note: string = ""
local notes: number = 0

local function tell(text: string)
	note = text
	rivet_show(rivet_shows[3])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[3])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number)
	local _27 = Instance.new("TextLabel")
	_27.AutoLocalize = false
	_27.RichText = true
	_27.Text = text
	_27.Size = UDim2.new(1, 0, 0, high)
	_27.BackgroundTransparency = 1
	_27.TextColor3 = colour
	_27.TextScaled = true
	_27.TextXAlignment = Enum.TextXAlignment.Left
	return _27
end

local function panel(at: UDim2, anchor: Vector2, size: UDim2)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = anchor
	frame.Position = at
	frame.Size = size
	frame.BackgroundColor3 = PANEL
	frame.BackgroundTransparency = 0.35

	do
		do
			local _28 = Instance.new("UICorner")
			_28.CornerRadius = UDim.new(0, 10)
			_28.Parent = frame
		end

		do
			local _29 = Instance.new("UIPadding")
			_29.PaddingTop = UDim.new(0, 8)
			_29.PaddingLeft = UDim.new(0, 12)
			_29.PaddingRight = UDim.new(0, 12)
			_29.Parent = frame
		end

		do
			local _30 = Instance.new("UIListLayout")
			_30.Padding = UDim.new(0, 4)
			_30.Parent = frame
		end
	end

	return frame
end

local function coins_line()
	local flock: {any} = Flock.record
	return {"Coins", flock.coins, income(flock.birds)}
end

local function basket_line()
	local flock: {any} = Flock.record
	return {"Basket", flock.eggs, basket_holds(flock.basket)}
end

local function bird_line(bird: number)
	local flock: {any} = Flock.record
	return {"Odds", bird, flock.birds[bird] or 0, odds(bird, flock.warmth)}
end

local function prices_line()
	local flock: {any} = Flock.record
	return {"Prices", basket_price(flock.basket), warmth_price(flock.warmth)}
end

do
	local function _31()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:60")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Hatchery"
		screengui.ResetOnSpawn = false

		do
			local textlabel = Instance.new("TextLabel")
			textlabel.AutoLocalize = false
			textlabel.RichText = true

			local function _32()
				textlabel.Text = Say_text(coins_line(), language_here())
			end

			rivet_follow(textlabel, _32, rivet_shows[5], rivet_shows[6], rivet_shows[8])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 10)
			textlabel.Size = UDim2.new(0, 360, 0, 40)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = GOLD
			textlabel.TextScaled = true

			do
				do
					local _33 = Instance.new("UICorner")
					_33.CornerRadius = UDim.new(0, 8)
					_33.Parent = textlabel
				end
			end

			textlabel.Parent = screengui

			do
				local _34 = Instance.new("TextLabel")
				_34.AutoLocalize = false
				_34.RichText = true

				local function _35()
					_34.Text = Say_text(basket_line(), language_here())
				end

				rivet_follow(_34, _35, rivet_shows[4], rivet_shows[7], rivet_shows[8])
				_34.AnchorPoint = Vector2.new(0.5, 0)
				_34.Position = UDim2.new(0.5, 0, 0, 56)
				_34.Size = UDim2.new(0, 260, 0, 26)
				_34.BackgroundTransparency = 1
				_34.TextColor3 = LIGHT
				_34.TextStrokeTransparency = 0.4
				_34.TextScaled = true
				_34.Parent = screengui
			end

			local textlabel_ = Instance.new("TextLabel")
			textlabel_.AutoLocalize = false
			textlabel_.RichText = true

			local function _36()
				textlabel_.Text = note
			end

			rivet_follow(textlabel_, _36, rivet_shows[3])

			local function _37()
				textlabel_.Visible = note ~= ""
			end

			rivet_follow(textlabel_, _37, rivet_shows[3])
			textlabel_.AnchorPoint = Vector2.new(0.5, 0)
			textlabel_.Position = UDim2.new(0.5, 0, 0, 90)
			textlabel_.Size = UDim2.new(0, 440, 0, 30)
			textlabel_.BackgroundColor3 = PANEL
			textlabel_.BackgroundTransparency = 0.3
			textlabel_.TextColor3 = LIGHT
			textlabel_.TextScaled = true

			do
				do
					local _38 = Instance.new("UICorner")
					_38.CornerRadius = UDim.new(0, 8)
					_38.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui
			local frame_ = panel(UDim2.new(0, 16, 1, -16), Vector2.new(0, 1), UDim2.new(0, 300, 0, 196))

			do
				label(Say_text(Say_YourFlock, language_here()), DIM, 22).Parent = frame_

				do
					local LIGHT: Color3 = LIGHT

					for bird: number = 0, 4 do
						label(Say_text(bird_line(bird), language_here()), LIGHT, 22).Parent = frame_
					end
				end

				label(Say_text(prices_line(), language_here()), GOLD, 22).Parent = frame_
				local frame__ = Instance.new("Frame")

				local function _39()
					frame__.Visible = not by_touch()
				end

				rivet_follow(frame__, _39, rivet_shows[10])
				frame__.Size = UDim2.new(1, 0, 0, 22)
				frame__.BackgroundTransparency = 1

				do
					do
						local _40 = Instance.new("InputActionLabel")
						_40.InputAction = input_Hands_actions.work
						_40.Size = UDim2.new(0, 22, 0, 22)
						_40.TextColor3 = LIGHT
						_40.Parent = frame__
					end

					do
						local _41 = Instance.new("TextLabel")
						_41.AutoLocalize = false
						_41.RichText = true

						local function _42()
							_41.Text = Say_text(Say_HowTo, language_here())
						end

						rivet_follow(_41, _42, rivet_shows[8])
						_41.Position = UDim2.new(0, 28, 0, 0)
						_41.Size = UDim2.new(1, -28, 1, 0)
						_41.BackgroundTransparency = 1
						_41.TextColor3 = DIM
						_41.TextScaled = true
						_41.TextXAlignment = Enum.TextXAlignment.Left
						_41.Parent = frame__
					end
				end

				frame__.Parent = frame_
			end

			frame_.Parent = screengui
			local frame___ = panel(UDim2.new(1, -16, 0, 10), Vector2.new(1, 0), UDim2.new(0, 300, 0, 160))

			do
				label(Say_text(Say_RareHatches, language_here()), DIM, 22).Parent = frame___

				@native local function _43()
					local LIGHT: Color3 = LIGHT

					for _, line: {any} in feed do
						label(Say_text(line, language_here()), LIGHT, 22).Parent = frame___
					end
				end

				rivet_remake(frame___, _43, rivet_shows[1])
			end

			frame___.Parent = screengui
			local frame____ = panel(UDim2.new(1, -16, 0, 180), Vector2.new(1, 0), UDim2.new(0, 300, 0, 150))

			do
				label(Say_text(Say_Richest, language_here()), DIM, 22).Parent = frame____

				@native local function _44()
					local GOLD: Color3 = GOLD

					for place: number, row: {any} in board do
						label(Say_text({"Place", place, row.name, row.coins}, language_here()), GOLD, 22).Parent = frame____
					end
				end

				rivet_remake(frame____, _44, rivet_shows[2])
			end

			frame____.Parent = screengui
		end

		screengui.Parent = gui

		rivet_tag_signal("Board", "Part", true):Connect(rivet_thread("`on` at screen.rivet:143", function(board)
			local surfacegui = Instance.new("SurfaceGui")
			surfacegui.Adornee = board
			surfacegui.Face = Enum.NormalId.Back
			surfacegui.ResetOnSpawn = false

			do
				do
					local _45 = Instance.new("TextLabel")
					_45.AutoLocalize = false
					_45.RichText = true

					local function _46()
						_45.Text = Sign_text(rivet_Board_says(board), language_here())
					end

					rivet_follow(_45, _46, rivet_shows[9])
					_45.Size = UDim2.new(1, 0, 1, 0)
					_45.BackgroundTransparency = 1
					_45.TextColor3 = SHELL
					_45.TextScaled = true
					_45.Font = Enum.Font.BuilderSansBold
					_45.Parent = surfacegui
				end
			end

			surfacegui.Parent = gui
		end, true))
	end

	_31()
end

return {
	["rules"] = {
		chance = chance,
		odds = odds,
		basket_holds = basket_holds,
		basket_price = basket_price,
		warmth_price = warmth_price,
		income = income,
		Bird = {
			Sparrow = 0,
			Goose = 1,
			Owl = 2,
			Peacock = 3,
			Phoenix = 4,
			coins = Bird_coins,
			base_chance = Bird_base_chance,
			rare = Bird_rare,
		},
	},
	["look"] = {
		bird_colour = bird_colour,
	},
	["say"] = {
		Say = {
			text = Say_text,
			text_in_English = Say_text_in_English,
			text_in_Spanish = Say_text_in_Spanish,
		},
		Sign = {
			Incubator = 0,
			Baskets = 1,
			Hearth = 2,
			text = Sign_text,
			text_in_English = Sign_text_in_English,
			text_in_Spanish = Sign_text_in_Spanish,
		},
	},
	["flock"] = {},
	["meadow"] = {},
}
