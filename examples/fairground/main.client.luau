--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1378 1521 1387 645 1388 646 1390 648 1391 649 1394 652 1395 653 1398 656 1399 657 1402 660 1403 661 1406 664 1407 665 1410 668 1411 669 1414 672 1415 673 1418 676 1420 678 1421 679 1422 678 1423 680 1424 678 1425 681 1426 678 1427 682 1428 678 1429 683 1430 678 1431 684 1432 678 1433 685 1434 678 1435 686 1436 678 1437 687 1438 678 1439 688 1440 678 1441 689 1442 678 1443 690 1444 678 1445 691 1446 678 1447 692 1448 678 1449 693 1450 678 1451 694 1452 678 1453 695 1454 678 1455 696 1456 678 1457 697 1458 678 1459 698 1460 678 1461 699 1462 678 1463 700 1464 678 1465 701 1466 678 1467 702 1468 678 1469 703 1470 678 1471 704 1472 678 1473 705 1474 678 1475 706 1476 678 1477 707 1478 678 1479 708 1480 678 1481 709 1482 678 1483 710 1484 678 1485 711 1486 678 1487 712 1488 678 1489 713 1490 678 1491 714 1492 678 1493 715 1494 678 1495 716 1496 678 1497 717 1498 678 1499 718 1500 678 1501 719 1502 678 1503 720 1504 678 1505 721 1506 678 1507 722 1508 678 1509 723 1510 678 1511 724 1512 678 1513 676 1515 729 1516 730 1518 732 1519 734 1520 732 1521 741 1522 732 1523 756 1524 732 1525 763 1526 732 1527 772 1528 732 1529 781 1530 732 1531 788 1532 732 1533 795 1534 732 1535 804 1536 732 1537 813 1538 732 1539 822 1540 732 1541 831 1542 732 1543 842 1544 732 1545 851 1546 732 1547 860 1548 732 1549 871 1550 732 1551 878 1552 732 1553 889 1554 732 1555 897 1556 732 1557 730 1559 902 1560 903 1562 905 1563 907 1564 905 1565 916 1566 905 1567 929 1568 905 1569 940 1570 905 1571 947 1572 905 1573 956 1574 905 1575 969 1576 905 1577 976 1578 905 1579 983 1580 905 1581 990 1582 905 1583 997 1584 905 1585 1003 1586 905 1587 903 1589 1008 1590 1009 1591 1010 1592 1009 1593 1011 1594 1009 1595 1008 1597 1016 1598 1017 1599 1018 1600 1017 1601 1019 1602 1017 1603 1020 1604 1017 1605 1021 1606 1017 1607 1016 1609 1027 1610 1028 1611 1029 1612 1028 1613 1030 1614 1028 1615 1031 1616 1028 1617 1027 1619 1135 1620 1136 1621 1137 1622 1136 1623 1138 1624 1136 1625 1139 1626 1136 1627 1141 1630 1142 1631 1141 1632 1143 1633 1141 1634 1144 1635 1141 1636 1145 1637 1141 1639 1148 1640 1141 1641 1150 1642 1141 1643 1152 1646 1153 1647 1152 1648 1154 1649 1152 1651 1157 1652 1152 1653 1160 1656 1161 1657 1160 1658 1162 1659 1160 1660 1163 1661 1160 1662 1164 1663 1160 1664 1165 1665 1160 1667 1168 1668 1160 1669 1170 1670 1160 1671 1172 1674 1173 1675 1172 1676 1174 1677 1172 1679 1177 1680 1172 1681 1179 1682 1172 1683 1180 1684 1172 1685 1181 1686 1172 1687 1182 1688 1172 1689 1183 1690 1172 1691 1185 1694 1186 1695 1185 1696 1187 1697 1185 1699 1190 1700 1185 1701 1192 1702 1185 1703 1194 1706 1195 1707 1194 1708 1196 1709 1194 1711 1199 1712 1194 1713 1201 1714 1194 1715 1202 1716 1194 1717 1135 1719 1227 1720 1228 1721 1229 1723 1231 1724 1232 1727 1235 1728 1236 1729 1237 1731 1239 1732 1240 1733 1241 1734 1242 1737 1245 1738 1242 1740 1251 1741 1252 1742 1253 1745 1256 1746 1257 1748 1258 1749 1259 1750 1260 1751 1259 1753 1296 1754 1297 1755 1298 1758 1301 1759 1298 1761 1314 1762 1315 1763 1316 1765 1317 1766 1316 1768 1340 1769 1341 1770 1340 1772 1345 1773 1346 1774 1345 1776 1358 1777 1365 1778 1366 1779 1365 1780 1367 1781 1365 1782 1368 1783 1365 1784 1369 1785 1365 1786 1358 1789 1374 1790 1375 1791 1374 1792 1376 1793 1374 1794 1377 1795 1374 1796 1378 1797 1374 1798 1358 1800 1400 1801 1401 1802 1403 1803 1401 1805 1446 1806 1447 1807 1446 1809 1451 1810 1452 1811 1451 1813 1455 1814 1456 1815 1455 1817 1459 1818 1460 1819 1459 1821 1506 1822 1509 1823 1510 1824 1511 1825 1512 1826 1513 1827 1514 1828 1515 1829 1516 1830 1538 1838 1541 1849 1543 1850 1544 1851 1543 1853 1557 1854 1558 1856 1560 1857 1561 1859 1562 1860 1563 1862 1565 1863 1566 1864 1567 1870 1560 1871 1598 1872 1949 1874 1953 1875 1954 1876 1955 1877 1954 1879 1959 1880 1960 1881 1959 1883 1963 1884 1964 1885 1963 1887 1967 1888 1968 1891 1969 1892 1970 1893 1971 1894 1972 1895 1973 1896 1974 1897 1968 1898 1967 1900 1978 1901 1979 1902 1980 1903 1979 1905 1983 1906 1984 1907 1985 1908 1986 1909 1985 1911 2016 1926 2028 1940 1991 1941 1992 1945 1993 1947 1994 1948 1995 1949 1996 1950 1997 1951 1998 1952 1999 1953 2000 1954 1993 1957 2003 1959 2004 1960 2005 1961 2006 1962 2007 1963 2008 1964 2009 1965 2003 1968 2012 1973 2013 1975 2014 1976 2015 1977 2016 1991 2017 1992 2018 1993 2019 1994 2020 1995 2013 2001 1992 2003 2025 2005 2026 2006 2027 2007 2028 2021 2029 2022 2030 2023 2031 2024 2032 2025 2033 2026 2025 2029 2037 2031 2038 2032 2039 2038 2041 2043 2042 2047 2043 2052 2044 2053 2045 2054 2046 2055 2047 2056 2048 2057 2049 2058 2050 2060 2051 2061 2052 2068 2042 2069 2055 2073 2056 2079 2057 2084 2058 2085 2059 2086 2060 2087 2061 2088 2062 2089 2063 2090 2064 2092 2065 2093 2066 2100 2055 2101 2069 2102 2070 2103 2071 2104 2072 2105 2073 2106 2074 2108 2075 2109 2076 2115 2077 2123 2078 2129 2079 2131 2081 2135 2082 2139 2085 2150 2086 2158 2088 2160 2089 2161 2090 2162 2091 2163 2092 2164 2093 2165 2094 2166 2095 2167 2088 2171 2085 2174 2069 2175 2100 2176 2101 2177 2102 2178 2103 2179 2104 2180 2105 2182 2106 2183 2107 2189 2108 2197 2109 2203 2110 2205 2112 2209 2113 2216 2100 2219 2041 2225 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/parts.rivet", 177, "rivet/language.rivet", 577, "rivet/text.rivet", 1204, "rules.rivet", 1347, "look.rivet", 1503, "purse.rivet", 1516, "rivet/note.rivet", 1556, "fair.rivet", 1570, "screen.rivet", 1941, "main.rivet", 2117}, debug.info(1, "l") - 10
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

local rivet_ticks = { { {}, {}, {}, {} }, { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- opened
	rivet_set(), -- board
	rivet_set(), -- note
	rivet_set(), -- Purse.coins
	rivet_set(), -- Purse.tickets
	rivet_set(), -- Purse.won
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- the clock
}

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[7]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[8]) rivet_clock = nil if not ok then error(message, 0) end end)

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

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_synced_opened = rivet_remotes:WaitForChild("synced_opened")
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
				v3 = {name = v4, won = v6}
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

local Purse = rivet_mine("Purse", function()
	return {won = 0, coins = 12, tickets = 0, prizes = {}}
end, {
	{"won", "int", nil},
	{"coins", "int", nil},
	{"tickets", "int", nil},
	{"prizes", {key = {cases = {"Balloon", "Pennant", "Plush", "Crown"}}, set = true}, nil},
}, rivet_shows[4], rivet_shows[5], rivet_shows[6])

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

local function count(n: number, one: string, many: string?, language: number)
	if plural_of(n, language) == 1 then
		return grouped(n, 0, language) .. " " .. one
	end

	return grouped(n, 0, language) .. " " .. (many or one .. "s")
end

local function ordinal(n: number, language: number)
	local number: string = grouped(n, 0, language)
	local _2 = rivet_tuple(2, ordinal_parts(ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _2[1], _2[2]
	return before .. number .. after
end

local function language_of(player)
	return language_of_locale(player.LocaleId) or 13
end

local function language_here()
	return language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
end

local function Prize_name(self: number)
	if self == 0 then
		return "a balloon"
	elseif self == 1 then
		return "a pennant"
	elseif self == 2 then
		return "a plush bear"
	else
		return "the paper crown"
	end
end

@native local function Prize_price(self: number)
	if self == 0 then
		return 10
	elseif self == 1 then
		return 25
	elseif self == 2 then
		return 60
	else
		return 150
	end
end

@native local function needle(seconds: number)
	local swept: number = 150 * seconds % 360
	return if swept <= 180 then swept else 360 - swept
end

@native local function radians(turn: number)
	return math.rad(turn)
end

@native local function gondola_turn(n: number, seconds: number)
	return 9 * seconds + 45 * (n - 1)
end

local function coins_text(coins: number)
	return count(coins, "coin", nil, 13)
end

local function tickets_text(tickets: number)
	return count(tickets, "ticket", nil, 13)
end

local RED: Color3 = Color3.fromRGB(214, 58, 52)
local BRASS: Color3 = Color3.fromRGB(214, 170, 60)
local STEEL: Color3 = Color3.fromRGB(150, 156, 166)
local SKY: Color3 = Color3.fromRGB(110, 170, 230)
local PANEL: Color3 = Color3.fromRGB(34, 26, 40)
local LIGHT: Color3 = Color3.fromRGB(248, 242, 232)
local DIM: Color3 = Color3.fromRGB(170, 160, 176)
local GOLD: Color3 = Color3.fromRGB(255, 208, 80)
local TICKET: Color3 = Color3.fromRGB(255, 120, 150)
local opened: number = (rivet_clock or workspace:GetServerTimeNow())

local function synced_opened(value: number)
	opened = value
	rivet_show(rivet_shows[1])
end

remote_synced_opened.OnClientEvent:Connect(rivet_thread("remote `synced_opened`", synced_opened, true))
local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[2])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

@native local function since_opened()
	return (rivet_clock or workspace:GetServerTimeNow()) - opened
end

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
local DIAL_AT: vector = STRIKER_AT + Vector3.new(0, 9, -9)
local HUB: vector = Vector3.new(0, 30, -60)

@native local function gondola_at(n: number, seconds: number)
	local turn: number = radians(gondola_turn(n, seconds))
	return CFrame.new(HUB + Vector3.new(math.cos(turn) * 22, math.sin(turn) * 22, 0))
end

@native local function needle_at(seconds: number)
	return CFrame.new(DIAL_AT + Vector3.new(0, 0, 0.4)) * CFrame.Angles(0, 0, radians(needle(seconds) - 90)) * CFrame.new(0, 1.6, 0)
end

local function by_touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function label(text: string, colour: Color3, high: number)
	local _3 = Instance.new("TextLabel")
	_3.AutoLocalize = false
	_3.RichText = true
	_3.Text = text
	_3.Size = UDim2.new(1, 0, 0, high)
	_3.BackgroundTransparency = 1
	_3.TextColor3 = colour
	_3.TextScaled = true
	_3.TextXAlignment = Enum.TextXAlignment.Left
	return _3
end

local function purse_text()
	local purse: {any} = Purse.record
	return `<font color="{rivet_hex(GOLD)}"><b>{rivet_rich(coins_text(purse.coins))}</b></font>   <font color="{rivet_hex(TICKET)}"><b>{rivet_rich(tickets_text(purse.tickets))}</b></font>`
end

local function prize_text(prize: number)
	local has: boolean = Purse.record.prizes[prize] ~= nil
	local mark: string = if has then "won" else tickets_text(Prize_price(prize))
	return `{rivet_rich(Prize_name(prize))} <font color="{rivet_hex(DIM)}">{rivet_rich(mark)}</font>`
end

table.insert(rivet_tick_runs, @native function()
	local _4 = rivet_ticks[1]
	local _5, _6, _8 = _4[1], _4[2], _4[4]

	for _7 = #_5, 1, -1 do
		local _9: number = _8[_7]
		local _10 = gondola_at(_9, since_opened())

		if _10 ~= _6[_7] then
			_6[_7] = _10
			_5[_7].CFrame = _10
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _11 = rivet_ticks[2]
	local _12, _13 = _11[1], _11[2]

	for _14 = #_12, 1, -1 do
		local _15 = needle_at(since_opened())

		if _15 ~= _13[_14] then
			_13[_14] = _15
			_12[_14].CFrame = _15
		end
	end
end)

do
	local model = Instance.new("Model")
	model.Name = "Wheel"

	do
		do
			local _16 = Instance.new("Part")
			_16.Name = "Hub"
			_16.Shape = Enum.PartType.Cylinder
			_16.Size = Vector3.new(2, 6, 6)
			_16.CFrame = CFrame.new(HUB) * CFrame.Angles(0, math.rad(90), 0)
			_16.Color = STEEL
			_16.Material = Enum.Material.Metal
			_16.Anchored = true
			_16.Parent = model
		end

		do
			local _17 = Instance.new("Part")
			_17.Name = "Leg"
			_17.Size = Vector3.new(2, 30, 2)
			_17.CFrame = CFrame.new(HUB + Vector3.new(0, -15, -2))
			_17.Color = STEEL
			_17.Material = Enum.Material.Metal
			_17.Anchored = true
			_17.Parent = model
		end

		do
			local RED: Color3 = RED
			local SKY: Color3 = SKY

			for n = 1, 8 do
				do
					local _18 = Instance.new("Part")
					_18.Name = `Gondola {n}`
					_18.Size = Vector3.new(4, 3, 4)
					local _19 = rivet_tick(rivet_ticks[1], _18, nil, n)

					local function _20()
						local _21
						_21 = gondola_at(n, since_opened())
						local _22 = _19[1]

						if _22 ~= nil and _21 ~= rivet_ticks[1][2][_22] then
							rivet_ticks[1][2][_22] = _21
							_18.CFrame = _21
						end
					end

					rivet_follow(_18, _20, rivet_shows[1])
					_18.Color = if n % 2 == 0 then RED else SKY
					_18.Material = Enum.Material.SmoothPlastic
					_18.Anchored = true
					_18.CanCollide = false
					_18.Parent = model
				end
			end
		end
	end

	model.Parent = workspace

	do
		local _23 = Instance.new("Part")
		_23.Name = "Needle"
		_23.Size = Vector3.new(0.4, 3.2, 0.2)
		local _24 = rivet_tick(rivet_ticks[2], _23, nil)

		local function _25()
			local _26
			_26 = needle_at(since_opened())
			local _27 = _24[1]

			if _27 ~= nil and _26 ~= rivet_ticks[2][2][_27] then
				rivet_ticks[2][2][_27] = _26
				_23.CFrame = _26
			end
		end

		rivet_follow(_23, _25, rivet_shows[1])
		_23.Color = RED
		_23.Material = Enum.Material.SmoothPlastic
		_23.Anchored = true
		_23.CanCollide = false
		_23.Parent = workspace
	end
end

do
	local function _28()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:98")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Fairground"
		screengui.ResetOnSpawn = false

		do
			local textlabel = Instance.new("TextLabel")
			textlabel.AutoLocalize = false
			textlabel.RichText = true

			local function _29()
				textlabel.Text = purse_text()
			end

			rivet_follow(textlabel, _29, rivet_shows[4], rivet_shows[5])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 10)
			textlabel.Size = UDim2.new(0, 380, 0, 40)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.3
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true

			do
				do
					local _30 = Instance.new("UICorner")
					_30.CornerRadius = UDim.new(0, 8)
					_30.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local textlabel_ = Instance.new("TextLabel")
			textlabel_.AutoLocalize = false
			textlabel_.RichText = true

			local function _31()
				textlabel_.Text = note
			end

			rivet_follow(textlabel_, _31, rivet_shows[3])

			local function _32()
				textlabel_.Visible = note ~= ""
			end

			rivet_follow(textlabel_, _32, rivet_shows[3])
			textlabel_.AnchorPoint = Vector2.new(0.5, 0)
			textlabel_.Position = UDim2.new(0.5, 0, 0, 58)
			textlabel_.Size = UDim2.new(0, 460, 0, 30)
			textlabel_.BackgroundColor3 = PANEL
			textlabel_.BackgroundTransparency = 0.3
			textlabel_.TextColor3 = LIGHT
			textlabel_.TextScaled = true

			do
				do
					local _33 = Instance.new("UICorner")
					_33.CornerRadius = UDim.new(0, 8)
					_33.Parent = textlabel_
				end
			end

			textlabel_.Parent = screengui
			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0, 1)
			frame.Position = UDim2.new(0, 16, 1, -16)
			frame.Size = UDim2.new(0, 300, 0, 170)
			frame.BackgroundColor3 = PANEL
			frame.BackgroundTransparency = 0.35

			do
				do
					local _34 = Instance.new("UICorner")
					_34.CornerRadius = UDim.new(0, 10)
					_34.Parent = frame
				end

				do
					local _35 = Instance.new("UIPadding")
					_35.PaddingTop = UDim.new(0, 8)
					_35.PaddingLeft = UDim.new(0, 12)
					_35.PaddingRight = UDim.new(0, 12)
					_35.Parent = frame
				end

				do
					local _36 = Instance.new("UIListLayout")
					_36.Padding = UDim.new(0, 4)
					_36.Parent = frame
				end

				label("Prizes", DIM, 22).Parent = frame

				do
					local LIGHT: Color3 = LIGHT

					for prize: number = 0, 3 do
						label(prize_text(prize), LIGHT, 22).Parent = frame
					end
				end

				local frame_ = Instance.new("Frame")

				local function _37()
					frame_.Visible = not by_touch()
				end

				rivet_follow(frame_, _37, rivet_shows[7])
				frame_.Size = UDim2.new(1, 0, 0, 22)
				frame_.BackgroundTransparency = 1

				do
					do
						local _38 = Instance.new("InputActionLabel")
						_38.InputAction = input_Hands_actions.work
						_38.Size = UDim2.new(0, 22, 0, 22)
						_38.TextColor3 = LIGHT
						_38.Parent = frame_
					end

					do
						local _39 = Instance.new("TextLabel")
						_39.Text = "Swing, buy or choose where you stand"
						_39.Position = UDim2.new(0, 28, 0, 0)
						_39.Size = UDim2.new(1, -28, 1, 0)
						_39.BackgroundTransparency = 1
						_39.TextColor3 = DIM
						_39.TextScaled = true
						_39.TextXAlignment = Enum.TextXAlignment.Left
						_39.Parent = frame_
					end
				end

				frame_.Parent = frame
			end

			frame.Parent = screengui
			local frame__ = Instance.new("Frame")
			frame__.AnchorPoint = Vector2.new(1, 0)
			frame__.Position = UDim2.new(1, -16, 0, 10)
			frame__.Size = UDim2.new(0, 280, 0, 150)
			frame__.BackgroundColor3 = PANEL
			frame__.BackgroundTransparency = 0.35

			do
				do
					local _40 = Instance.new("UICorner")
					_40.CornerRadius = UDim.new(0, 10)
					_40.Parent = frame__
				end

				do
					local _41 = Instance.new("UIPadding")
					_41.PaddingTop = UDim.new(0, 8)
					_41.PaddingLeft = UDim.new(0, 12)
					_41.PaddingRight = UDim.new(0, 12)
					_41.Parent = frame__
				end

				do
					local _42 = Instance.new("UIListLayout")
					_42.Padding = UDim.new(0, 4)
					_42.Parent = frame__
				end

				label("Best at the striker", DIM, 22).Parent = frame__

				@native local function _43()
					local BRASS: Color3 = BRASS

					for place: number, row: {any} in board do
						label(`{rivet_rich(ordinal(place, 13))} <b>{rivet_rich(row.name)}</b> {rivet_rich(tickets_text(row.won))}`, BRASS, 22).Parent = frame__
					end
				end

				rivet_remake(frame__, _43, rivet_shows[2])
			end

			frame__.Parent = screengui
		end

		screengui.Parent = gui
	end

	_28()
end

return {
	["rules"] = {
		needle = needle,
		radians = radians,
		gondola_turn = gondola_turn,
		coins_text = coins_text,
		tickets_text = tickets_text,
		Prize = {
			Balloon = 0,
			Pennant = 1,
			Plush = 2,
			Crown = 3,
			name = Prize_name,
			price = Prize_price,
		},
	},
	["purse"] = {
		since_opened = since_opened,
	},
	["fair"] = {},
	["screen"] = {
		gondola_at = gondola_at,
		needle_at = needle_at,
	},
}
