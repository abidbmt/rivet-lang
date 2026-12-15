--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1368 1097 1378 0 1380 68 1381 69 1383 71 1384 72 1387 75 1388 76 1391 79 1392 80 1395 83 1396 84 1399 87 1400 88 1403 91 1404 92 1407 95 1408 96 1411 99 1413 101 1414 102 1415 101 1416 103 1417 101 1418 104 1419 101 1420 105 1421 101 1422 106 1423 101 1424 107 1425 101 1426 108 1427 101 1428 109 1429 101 1430 110 1431 101 1432 111 1433 101 1434 112 1435 101 1436 113 1437 101 1438 114 1439 101 1440 115 1441 101 1442 116 1443 101 1444 117 1445 101 1446 118 1447 101 1448 119 1449 101 1450 120 1451 101 1452 121 1453 101 1454 122 1455 101 1456 123 1457 101 1458 124 1459 101 1460 125 1461 101 1462 126 1463 101 1464 127 1465 101 1466 128 1467 101 1468 129 1469 101 1470 130 1471 101 1472 131 1473 101 1474 132 1475 101 1476 133 1477 101 1478 134 1479 101 1480 135 1481 101 1482 136 1483 101 1484 137 1485 101 1486 138 1487 101 1488 139 1489 101 1490 140 1491 101 1492 141 1493 101 1494 142 1495 101 1496 143 1497 101 1498 144 1499 101 1500 145 1501 101 1502 146 1503 101 1504 147 1505 101 1506 99 1508 152 1509 153 1511 155 1512 157 1513 155 1514 164 1515 155 1516 179 1517 155 1518 186 1519 155 1520 195 1521 155 1522 204 1523 155 1524 211 1525 155 1526 218 1527 155 1528 227 1529 155 1530 236 1531 155 1532 245 1533 155 1534 254 1535 155 1536 265 1537 155 1538 274 1539 155 1540 283 1541 155 1542 294 1543 155 1544 301 1545 155 1546 312 1547 155 1548 320 1549 155 1550 153 1552 325 1553 326 1555 328 1556 330 1557 328 1558 339 1559 328 1560 352 1561 328 1562 363 1563 328 1564 370 1565 328 1566 379 1567 328 1568 392 1569 328 1570 399 1571 328 1572 406 1573 328 1574 413 1575 328 1576 420 1577 328 1578 426 1579 328 1580 326 1582 431 1583 432 1584 433 1585 432 1586 434 1587 432 1588 431 1590 439 1591 440 1592 441 1593 440 1594 442 1595 440 1596 443 1597 440 1598 444 1599 440 1600 439 1602 450 1603 451 1604 452 1605 451 1606 453 1607 451 1608 454 1609 451 1610 450 1612 459 1613 460 1614 461 1615 460 1616 462 1617 460 1618 463 1619 460 1620 464 1621 460 1622 465 1623 460 1624 466 1625 460 1626 467 1627 460 1628 468 1629 460 1630 469 1631 460 1632 470 1633 460 1634 471 1635 460 1636 472 1637 460 1638 473 1639 460 1640 474 1641 460 1642 475 1643 460 1644 476 1645 460 1646 477 1647 460 1648 478 1649 460 1650 479 1651 460 1652 480 1653 460 1654 481 1655 460 1656 482 1657 460 1658 483 1659 460 1660 484 1661 460 1662 485 1663 460 1664 486 1665 460 1666 487 1667 460 1668 488 1669 460 1670 489 1671 460 1672 490 1673 460 1674 491 1675 460 1676 492 1677 460 1678 493 1679 460 1680 494 1681 460 1682 495 1683 460 1684 496 1685 460 1686 459 1688 501 1689 502 1690 503 1691 502 1692 504 1693 502 1694 505 1695 502 1696 506 1697 502 1698 507 1699 502 1700 501 1702 512 1703 513 1704 514 1705 513 1706 515 1707 513 1708 516 1709 513 1710 517 1711 513 1712 518 1713 513 1714 519 1715 513 1716 520 1717 513 1718 521 1719 513 1720 522 1721 513 1722 523 1723 513 1724 524 1725 513 1726 525 1727 513 1728 526 1729 513 1730 527 1731 513 1732 528 1733 513 1734 529 1735 513 1736 530 1737 513 1738 531 1739 513 1740 532 1741 513 1742 533 1743 513 1744 534 1745 513 1746 535 1747 513 1748 536 1749 513 1750 537 1751 513 1752 538 1753 513 1754 539 1755 513 1756 540 1757 513 1758 541 1759 513 1760 542 1761 513 1762 543 1763 513 1764 544 1765 513 1766 545 1767 513 1768 546 1769 513 1770 547 1771 513 1772 548 1773 513 1774 549 1775 513 1776 550 1777 513 1778 551 1779 513 1780 512 1782 558 1783 559 1784 560 1785 559 1786 561 1787 559 1788 562 1789 559 1790 564 1793 565 1794 564 1795 566 1796 564 1797 567 1798 564 1799 568 1800 564 1802 571 1803 564 1804 573 1805 564 1806 575 1809 576 1810 575 1811 577 1812 575 1814 580 1815 575 1816 583 1819 584 1820 583 1821 585 1822 583 1823 586 1824 583 1825 587 1826 583 1827 588 1828 583 1830 591 1831 583 1832 593 1833 583 1834 595 1837 596 1838 595 1839 597 1840 595 1842 600 1843 595 1844 602 1845 595 1846 603 1847 595 1848 604 1849 595 1850 605 1851 595 1852 606 1853 595 1854 608 1857 609 1858 608 1859 610 1860 608 1862 613 1863 608 1864 615 1865 608 1866 617 1869 618 1870 617 1871 619 1872 617 1874 622 1875 617 1876 624 1877 617 1878 625 1879 617 1880 558 1882 632 1883 633 1884 634 1885 633 1886 635 1887 633 1888 636 1889 633 1890 637 1891 633 1892 638 1893 633 1894 639 1895 633 1896 640 1897 633 1898 641 1899 633 1900 642 1901 633 1902 643 1903 633 1904 644 1905 633 1906 632 1908 650 1909 651 1910 652 1912 654 1913 655 1916 658 1917 659 1918 660 1920 662 1921 663 1922 664 1923 665 1926 668 1927 665 1929 674 1930 675 1931 676 1934 679 1935 680 1937 681 1938 682 1939 683 1940 682 1942 689 1943 690 1944 691 1947 694 1950 695 1951 696 1953 698 1954 699 1957 702 1958 703 1959 704 1960 705 1962 707 1963 708 1966 711 1967 712 1968 711 1970 719 1971 720 1972 721 1975 724 1976 721 1978 737 1979 738 1980 739 1982 740 1983 739 1985 745 1986 746 1989 747 1992 750 1993 751 1996 754 1997 755 2000 758 2001 755 2003 763 2004 764 2005 763 2007 768 2008 769 2009 768 2011 800 2012 809 2013 810 2014 809 2015 811 2016 809 2017 812 2018 809 2019 813 2020 809 2021 814 2022 809 2023 800 2026 820 2027 821 2028 820 2029 822 2030 820 2031 823 2032 820 2033 824 2034 820 2035 825 2036 820 2037 800 2040 831 2041 800 2043 843 2044 844 2046 846 2047 847 2066 848 2068 850 2069 851 2072 854 2075 857 2076 854 2078 870 2079 871 2081 873 2082 874 2085 877 2088 874 2090 881 2091 882 2092 881 2094 886 2095 887 2098 886 2100 891 2101 892 2104 891 2106 896 2107 897 2109 899 2110 900 2113 903 2114 900 2116 928 2117 930 2118 931 2119 932 2120 933 2122 935 2123 936 2124 937 2125 936 2126 938 2127 936 2128 939 2129 936 2130 940 2131 936 2132 941 2133 936 2134 935 2136 950 2149 951 2150 950 2151 952 2152 950 2154 953 2155 950 2157 954 2158 950 2160 955 2161 950 2163 956 2164 950 2166 957 2167 950 2169 958 2170 950 2172 959 2173 950 2175 960 2176 950 2178 961 2179 950 2181 962 2182 950 2183 963 2184 950 2185 964 2186 950 2187 965 2188 950 2189 966 2190 950 2192 967 2193 950 2196 971 2206 972 2207 971 2208 973 2209 971 2210 974 2211 971 2214 978 2215 979 2216 980 2217 979 2218 981 2219 979 2220 982 2221 979 2222 983 2223 979 2224 984 2225 979 2226 978 2228 989 2229 990 2230 991 2231 990 2232 992 2233 990 2234 993 2235 990 2236 994 2237 990 2238 995 2239 990 2240 989 2242 999 2243 1000 2262 999 2264 1013 2269 1014 2270 1013 2271 1015 2272 1013 2274 1016 2275 1013 2277 1017 2278 1013 2280 1018 2281 1013 2283 1019 2284 1013 2286 1020 2287 1013 2289 1021 2290 1013 2292 1022 2293 1013 2295 1023 2296 1013 2298 1024 2299 1013 2301 1025 2302 1013 2303 1026 2304 1013 2305 1027 2306 1013 2307 1028 2308 1013 2309 1029 2310 1013 2312 1030 2313 1013 2316 1033 2318 1034 2319 1033 2320 1035 2321 1033 2322 1036 2323 1033 2326 1040 2327 1041 2328 1042 2329 1041 2330 1043 2331 1041 2332 1044 2333 1041 2334 1045 2335 1041 2336 1046 2337 1041 2338 1040 2340 1051 2341 1052 2342 1053 2343 1052 2344 1054 2345 1052 2346 1055 2347 1052 2348 1056 2349 1052 2350 1057 2351 1052 2352 1051 2354 1061 2355 1062 2374 1061 2376 1114 2387 1115 2398 1143 2399 1144 2401 1146 2402 1147 2404 1148 2405 1149 2407 1151 2408 1152 2409 1153 2415 1146 2417 1511 2418 1512 2419 1511 2421 1515 2422 1516 2426 1517 2432 1518 2433 1519 2434 1520 2435 1521 2436 1522 2437 1516 2438 1515 2440 1526 2441 1527 2442 1528 2443 1529 2444 1530 2445 1531 2446 1532 2448 1533 2449 1534 2455 1535 2463 1536 2470 1527 2471 1536 2473 1540 2474 1541 2475 1542 2476 1541 2478 1545 2479 1546 2480 1547 2481 1546 2483 1550 2484 1551 2485 1552 2486 1551 2488 1555 2489 1556 2490 1557 2491 1556 2493 1560 2495 1561 2496 1562 2502 1564 2507 1565 2511 1566 2516 1567 2517 1568 2518 1569 2519 1570 2520 1571 2521 1572 2522 1573 2524 1574 2525 1575 2532 1565 2534 1578 2539 1579 2544 1580 2545 1581 2546 1582 2547 1583 2548 1584 2549 1585 2550 1586 2551 1578 2554 1589 2558 1590 2564 1591 2569 1592 2570 1593 2571 1594 2572 1595 2573 1596 2574 1597 2575 1598 2577 1599 2578 1600 2585 1589 2586 1603 2589 1604 2595 1606 2599 1607 2607 1610 2612 1612 2623 1613 2631 1615 2636 1616 2641 1617 2642 1618 2643 1619 2644 1620 2645 1621 2646 1622 2647 1615 2651 1612 2654 1603 2655 1627 2658 1628 2664 1630 2668 1631 2679 1627 2680 1635 2683 1636 2689 1638 2693 1639 2704 1635 2707 1564 2709 1645 2710 1646 2716 1647 2721 1648 2726 1649 2727 1650 2728 1651 2729 1652 2730 1653 2731 1647 2735 1646 2742 0", {"rivet/language.rivet", 0, "rivet/text.rivet", 627, "rivet/random.rivet", 770, "rules.rivet", 795, "look.rivet", 922, "say.rivet", 943, "spanish.rivet", 1007, "rivet/prelude.rivet", 1069, "flock.rivet", 1091, "rivet/note.rivet", 1142, "meadow.rivet", 1156, "screen.rivet", 1502, "main.rivet", 1657}, debug.info(1, "l") - 10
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

-- The sets a value given to a function follows: those of where it is read,
-- then each list its parameters were given, none when a call gave none.
local function rivet_given(own: { RivetSet }, ...: { RivetSet }?): { RivetSet }
	local out = own

	for i = 1, select("#", ...) do
		local sets = select(i, ...)

		if sets ~= nil then
			if out == own then
				out = table.clone(own)
			end

			table.move(sets, 1, #sets, #out + 1, out)
		end
	end

	return out
end

-- A property that reads what a function was given: it follows the sets its
-- call gave, and is set once when the value given follows nothing.
local function rivet_follow_given(instance: Instance, show: () -> (), sets: { RivetSet }?)
	if sets == nil or #sets == 0 then
		show()
	else
		rivet_follow(instance, show, table.unpack(sets))
	end
end

local rivet_shows = {
	rivet_set(), -- feed
	rivet_set(), -- board
	rivet_set(), -- note
	rivet_set(), -- Flock.basket
	rivet_set(), -- Flock.birds
	rivet_set(), -- Flock.coins
	rivet_set(), -- Flock.eggs
	rivet_set(), -- Flock.warmth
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

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[11]) end)
rivet_watch_tag("Board", "Part", "says", rivet_shows[10])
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
}, rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[9])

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

local function label(text: string, colour: Color3, high: number, text_get, text_sets)
	local _27 = Instance.new("TextLabel")
	_27.AutoLocalize = false
	_27.RichText = true

	local function _28()
		local text: string = if text_get then text_get() else text
		_27.Text = text
	end

	rivet_follow_given(_27, _28, text_sets)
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
			local _29 = Instance.new("UICorner")
			_29.CornerRadius = UDim.new(0, 10)
			_29.Parent = frame
		end

		do
			local _30 = Instance.new("UIPadding")
			_30.PaddingTop = UDim.new(0, 8)
			_30.PaddingLeft = UDim.new(0, 12)
			_30.PaddingRight = UDim.new(0, 12)
			_30.Parent = frame
		end

		do
			local _31 = Instance.new("UIListLayout")
			_31.Padding = UDim.new(0, 4)
			_31.Parent = frame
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
	local function _32()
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

			local function _33()
				textlabel.Text = Say_text(coins_line(), language_here())
			end

			rivet_follow(textlabel, _33, rivet_shows[5], rivet_shows[6], rivet_shows[9])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 10)
			textlabel.Size = UDim2.new(0, 360, 0, 40)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = GOLD
			textlabel.TextScaled = true

			do
				do
					local _34 = Instance.new("UICorner")
					_34.CornerRadius = UDim.new(0, 8)
					_34.Parent = textlabel
				end
			end

			textlabel.Parent = screengui

			do
				local _35 = Instance.new("TextLabel")
				_35.AutoLocalize = false
				_35.RichText = true

				local function _36()
					_35.Text = Say_text(basket_line(), language_here())
				end

				rivet_follow(_35, _36, rivet_shows[4], rivet_shows[7], rivet_shows[9])
				_35.AnchorPoint = Vector2.new(0.5, 0)
				_35.Position = UDim2.new(0.5, 0, 0, 56)
				_35.Size = UDim2.new(0, 260, 0, 26)
				_35.BackgroundTransparency = 1
				_35.TextColor3 = LIGHT
				_35.TextStrokeTransparency = 0.4
				_35.TextScaled = true
				_35.Parent = screengui
			end

			local textlabel_ = Instance.new("TextLabel")
			textlabel_.AutoLocalize = false
			textlabel_.RichText = true

			local function _37()
				textlabel_.Text = note
			end

			rivet_follow(textlabel_, _37, rivet_shows[3])

			local function _38()
				textlabel_.Visible = note ~= ""
			end

			rivet_follow(textlabel_, _38, rivet_shows[3])
			textlabel_.AnchorPoint = Vector2.new(0.5, 0)
			textlabel_.Position = UDim2.new(0.5, 0, 0, 90)
			textlabel_.Size = UDim2.new(0, 440, 0, 30)
			textlabel_.BackgroundColor3 = PANEL
			textlabel_.BackgroundTransparency = 0.3
			textlabel_.TextColor3 = LIGHT
			textlabel_.TextScaled = true

			do
				do
					local _39 = Instance.new("UICorner")
					_39.CornerRadius = UDim.new(0, 8)
					_39.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui
			local frame_ = panel(UDim2.new(0, 16, 1, -16), Vector2.new(0, 1), UDim2.new(0, 300, 0, 196))

			do
				local function _40()
					return Say_text(Say_YourFlock, language_here())
				end

				label(_40(), DIM, 22, _40, { rivet_shows[9] }).Parent = frame_

				do
					local LIGHT: Color3 = LIGHT

					for bird: number = 0, 4 do
						local function _41()
							return Say_text(bird_line(bird), language_here())
						end

						label(_41(), LIGHT, 22, _41, { rivet_shows[5], rivet_shows[8], rivet_shows[9] }).Parent = frame_
					end
				end

				local function _42()
					return Say_text(prices_line(), language_here())
				end

				label(_42(), GOLD, 22, _42, { rivet_shows[4], rivet_shows[8], rivet_shows[9] }).Parent = frame_
				local frame__ = Instance.new("Frame")

				local function _43()
					frame__.Visible = not by_touch()
				end

				rivet_follow(frame__, _43, rivet_shows[11])
				frame__.Size = UDim2.new(1, 0, 0, 22)
				frame__.BackgroundTransparency = 1

				do
					do
						local _44 = Instance.new("InputActionLabel")
						_44.InputAction = input_Hands_actions.work
						_44.Size = UDim2.new(0, 22, 0, 22)
						_44.TextColor3 = LIGHT
						_44.Parent = frame__
					end

					do
						local _45 = Instance.new("TextLabel")
						_45.AutoLocalize = false
						_45.RichText = true

						local function _46()
							_45.Text = Say_text(Say_HowTo, language_here())
						end

						rivet_follow(_45, _46, rivet_shows[9])
						_45.Position = UDim2.new(0, 28, 0, 0)
						_45.Size = UDim2.new(1, -28, 1, 0)
						_45.BackgroundTransparency = 1
						_45.TextColor3 = DIM
						_45.TextScaled = true
						_45.TextXAlignment = Enum.TextXAlignment.Left
						_45.Parent = frame__
					end
				end

				frame__.Parent = frame_
			end

			frame_.Parent = screengui
			local frame___ = panel(UDim2.new(1, -16, 0, 10), Vector2.new(1, 0), UDim2.new(0, 300, 0, 160))

			do
				local function _47()
					return Say_text(Say_RareHatches, language_here())
				end

				label(_47(), DIM, 22, _47, { rivet_shows[9] }).Parent = frame___

				@native local function _48()
					local LIGHT: Color3 = LIGHT

					for _, line: {any} in feed do
						local function _49()
							return Say_text(line, language_here())
						end

						label(_49(), LIGHT, 22, _49, { rivet_shows[9] }).Parent = frame___
					end
				end

				rivet_remake(frame___, _48, rivet_shows[1])
			end

			frame___.Parent = screengui
			local frame____ = panel(UDim2.new(1, -16, 0, 180), Vector2.new(1, 0), UDim2.new(0, 300, 0, 150))

			do
				local function _50()
					return Say_text(Say_Richest, language_here())
				end

				label(_50(), DIM, 22, _50, { rivet_shows[9] }).Parent = frame____

				@native local function _51()
					local GOLD: Color3 = GOLD

					for place: number, row: {any} in board do
						local function _52()
							return Say_text({"Place", place, row.name, row.coins}, language_here())
						end

						label(_52(), GOLD, 22, _52, { rivet_shows[9] }).Parent = frame____
					end
				end

				rivet_remake(frame____, _51, rivet_shows[2])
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
					local _53 = Instance.new("TextLabel")
					_53.AutoLocalize = false
					_53.RichText = true

					local function _54()
						_53.Text = Sign_text(rivet_Board_says(board), language_here())
					end

					rivet_follow(_53, _54, rivet_shows[10])
					_53.Size = UDim2.new(1, 0, 1, 0)
					_53.BackgroundTransparency = 1
					_53.TextColor3 = SHELL
					_53.TextScaled = true
					_53.Font = Enum.Font.BuilderSansBold
					_53.Parent = surfacegui
				end
			end

			surfacegui.Parent = gui
		end, true))
	end

	_32()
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
