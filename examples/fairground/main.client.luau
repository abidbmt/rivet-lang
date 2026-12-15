--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread

do
	local map, files, shift = "1 0 1400 944 1409 68 1410 69 1412 71 1413 72 1416 75 1417 76 1420 79 1421 80 1424 83 1425 84 1428 87 1429 88 1432 91 1433 92 1436 95 1437 96 1440 99 1442 101 1443 102 1444 101 1445 103 1446 101 1447 104 1448 101 1449 105 1450 101 1451 106 1452 101 1453 107 1454 101 1455 108 1456 101 1457 109 1458 101 1459 110 1460 101 1461 111 1462 101 1463 112 1464 101 1465 113 1466 101 1467 114 1468 101 1469 115 1470 101 1471 116 1472 101 1473 117 1474 101 1475 118 1476 101 1477 119 1478 101 1479 120 1480 101 1481 121 1482 101 1483 122 1484 101 1485 123 1486 101 1487 124 1488 101 1489 125 1490 101 1491 126 1492 101 1493 127 1494 101 1495 128 1496 101 1497 129 1498 101 1499 130 1500 101 1501 131 1502 101 1503 132 1504 101 1505 133 1506 101 1507 134 1508 101 1509 135 1510 101 1511 136 1512 101 1513 137 1514 101 1515 138 1516 101 1517 139 1518 101 1519 140 1520 101 1521 141 1522 101 1523 142 1524 101 1525 143 1526 101 1527 144 1528 101 1529 145 1530 101 1531 146 1532 101 1533 147 1534 101 1535 99 1537 152 1538 153 1540 155 1541 157 1542 155 1543 164 1544 155 1545 179 1546 155 1547 186 1548 155 1549 195 1550 155 1551 204 1552 155 1553 211 1554 155 1555 218 1556 155 1557 227 1558 155 1559 236 1560 155 1561 245 1562 155 1563 254 1564 155 1565 265 1566 155 1567 274 1568 155 1569 283 1570 155 1571 294 1572 155 1573 301 1574 155 1575 312 1576 155 1577 320 1578 155 1579 153 1581 325 1582 326 1584 328 1585 330 1586 328 1587 339 1588 328 1589 352 1590 328 1591 363 1592 328 1593 370 1594 328 1595 379 1596 328 1597 392 1598 328 1599 399 1600 328 1601 406 1602 328 1603 413 1604 328 1605 420 1606 328 1607 426 1608 328 1609 326 1611 431 1612 432 1613 433 1614 432 1615 434 1616 432 1617 431 1619 439 1620 440 1621 441 1622 440 1623 442 1624 440 1625 443 1626 440 1627 444 1628 440 1629 439 1631 450 1632 451 1633 452 1634 451 1635 453 1636 451 1637 454 1638 451 1639 450 1641 558 1642 559 1643 560 1644 559 1645 561 1646 559 1647 562 1648 559 1649 564 1652 565 1653 564 1654 566 1655 564 1656 567 1657 564 1658 568 1659 564 1661 571 1662 564 1663 573 1664 564 1665 575 1668 576 1669 575 1670 577 1671 575 1673 580 1674 575 1675 583 1678 584 1679 583 1680 585 1681 583 1682 586 1683 583 1684 587 1685 583 1686 588 1687 583 1689 591 1690 583 1691 593 1692 583 1693 595 1696 596 1697 595 1698 597 1699 595 1701 600 1702 595 1703 602 1704 595 1705 603 1706 595 1707 604 1708 595 1709 605 1710 595 1711 606 1712 595 1713 608 1716 609 1717 608 1718 610 1719 608 1721 613 1722 608 1723 615 1724 608 1725 617 1728 618 1729 617 1730 619 1731 617 1733 622 1734 617 1735 624 1736 617 1737 625 1738 617 1739 558 1741 650 1742 651 1743 652 1745 654 1746 655 1749 658 1750 659 1751 660 1753 662 1754 663 1755 664 1756 665 1759 668 1760 665 1762 674 1763 675 1764 676 1767 679 1768 680 1770 681 1771 682 1772 683 1773 682 1775 719 1776 720 1777 721 1780 724 1781 721 1783 737 1784 738 1785 739 1787 740 1788 739 1790 763 1791 764 1792 763 1794 768 1795 769 1796 768 1798 781 1799 788 1800 789 1801 788 1802 790 1803 788 1804 791 1805 788 1806 792 1807 788 1808 781 1811 797 1812 798 1813 797 1814 799 1815 797 1816 800 1817 797 1818 801 1819 797 1820 781 1822 823 1823 824 1824 826 1825 824 1827 869 1828 870 1829 869 1831 874 1832 875 1833 874 1835 878 1836 879 1837 878 1839 882 1840 883 1841 882 1843 929 1844 932 1845 933 1846 934 1847 935 1848 936 1849 937 1850 938 1851 939 1852 961 1860 964 1871 966 1872 967 1873 966 1875 980 1876 981 1878 983 1879 984 1881 985 1882 986 1884 988 1885 989 1886 990 1892 983 1893 1021 1894 1372 1896 1376 1897 1377 1898 1378 1899 1377 1901 1382 1902 1383 1903 1382 1905 1386 1906 1387 1907 1386 1909 1390 1910 1391 1913 1392 1914 1393 1915 1394 1916 1395 1917 1396 1918 1397 1919 1391 1920 1390 1922 1401 1923 1402 1924 1403 1925 1402 1927 1406 1928 1407 1929 1408 1930 1409 1931 1408 1933 1439 1948 1451 1962 1414 1963 1415 1967 1416 1969 1417 1970 1418 1971 1419 1972 1420 1973 1421 1974 1422 1975 1423 1976 1416 1979 1426 1981 1427 1982 1428 1983 1429 1984 1430 1985 1431 1986 1432 1987 1426 1990 1435 1995 1436 1997 1437 1998 1438 1999 1439 2013 1440 2014 1441 2015 1442 2016 1443 2017 1436 2023 1415 2025 1448 2027 1449 2028 1450 2029 1451 2043 1452 2044 1453 2045 1454 2046 1455 2047 1456 2048 1448 2051 1460 2053 1461 2054 1462 2060 1464 2065 1465 2069 1466 2074 1467 2075 1468 2076 1469 2077 1470 2078 1471 2079 1472 2080 1473 2082 1474 2083 1475 2090 1465 2091 1478 2095 1479 2101 1480 2106 1481 2107 1482 2108 1483 2109 1484 2110 1485 2111 1486 2112 1487 2114 1488 2115 1489 2122 1478 2123 1492 2124 1493 2125 1494 2126 1495 2127 1496 2128 1497 2130 1498 2131 1499 2137 1500 2145 1501 2151 1502 2153 1504 2157 1505 2161 1508 2172 1509 2180 1511 2182 1512 2183 1513 2184 1514 2185 1515 2186 1516 2187 1517 2188 1518 2189 1511 2193 1508 2196 1492 2197 1523 2198 1524 2199 1525 2200 1526 2201 1527 2202 1528 2204 1529 2205 1530 2211 1531 2219 1532 2225 1533 2227 1535 2231 1536 2238 1523 2241 1464 2247 0", {"rivet/language.rivet", 0, "rivet/text.rivet", 627, "rules.rivet", 770, "look.rivet", 926, "purse.rivet", 939, "rivet/note.rivet", 979, "fair.rivet", 993, "screen.rivet", 1364, "main.rivet", 1540}, debug.info(1, "l") - 10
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

local function rivet_made(row: { any }, instance: Instance)
	if row[3] == false then
		row[3] = instance
	elseif row[4] == false then
		row[4] = { instance }
	else
		table.insert(row[4], instance)
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string | { string }, size: number, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local fields = if type(copy) == "table" then copy else nil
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
		for i = size + 1, #r do
			r[i]()
		end

		local made = r[3]

		if made then
			drop(made, gone)
		end

		local more = r[4]

		if more then
			for _, child in more do
				drop(child, gone)
			end
		end
	end

	-- Whether a row was made for an item the same as this one.
	local function same(r, item: any): boolean
		if fields == nil then
			return rivet_same(r[1], item)
		end

		for j, field in fields do
			if r[4 + j] ~= item[field] then
				return false
			end
		end

		return true
	end

	local function all()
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
			local where = if place == nil then false else place
			local r = old[at]

			if r ~= nil and not taken[at] and r[2] == where and same(r, item) then
				taken[at] = true
			else
				r = nil

				for i, o in old do
					if not taken[i] and o[2] == where and same(o, item) then
						taken[i] = true
						r = o
						break
					end
				end

				if r == nil then
					r = table.create(size, false)

					if fields ~= nil then
						for j, field in fields do
							r[4 + j] = item[field]
						end
					else
						r[1] = if flat then table.clone(item) else rivet_copy(item, 0)
					end

					r[2] = where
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
				end
			end

			new[at] = r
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

	local run = all

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
	end

	rivet_join(sets, run)
	all()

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
