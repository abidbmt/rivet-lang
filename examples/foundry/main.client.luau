--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local HapticService = game:GetService("HapticService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local rivet_thread

do
	local map, files, shift = "1 0 1622 1710 1629 1718 1637 0 1639 245 1640 246 1642 248 1643 249 1646 252 1647 253 1650 256 1651 257 1654 260 1655 261 1658 264 1659 265 1662 268 1663 269 1666 272 1667 273 1670 276 1672 278 1673 279 1674 278 1675 280 1676 278 1677 281 1678 278 1679 282 1680 278 1681 283 1682 278 1683 284 1684 278 1685 285 1686 278 1687 286 1688 278 1689 287 1690 278 1691 288 1692 278 1693 289 1694 278 1695 290 1696 278 1697 291 1698 278 1699 292 1700 278 1701 293 1702 278 1703 294 1704 278 1705 295 1706 278 1707 296 1708 278 1709 297 1710 278 1711 298 1712 278 1713 299 1714 278 1715 300 1716 278 1717 301 1718 278 1719 302 1720 278 1721 303 1722 278 1723 304 1724 278 1725 305 1726 278 1727 306 1728 278 1729 307 1730 278 1731 308 1732 278 1733 309 1734 278 1735 310 1736 278 1737 311 1738 278 1739 312 1740 278 1741 313 1742 278 1743 314 1744 278 1745 315 1746 278 1747 316 1748 278 1749 317 1750 278 1751 318 1752 278 1753 319 1754 278 1755 320 1756 278 1757 321 1758 278 1759 322 1760 278 1761 323 1762 278 1763 324 1764 278 1765 276 1767 329 1768 330 1770 332 1771 334 1772 332 1773 341 1774 332 1775 356 1776 332 1777 363 1778 332 1779 372 1780 332 1781 381 1782 332 1783 388 1784 332 1785 395 1786 332 1787 404 1788 332 1789 413 1790 332 1791 422 1792 332 1793 431 1794 332 1795 442 1796 332 1797 451 1798 332 1799 460 1800 332 1801 471 1802 332 1803 478 1804 332 1805 489 1806 332 1807 497 1808 332 1809 330 1811 608 1812 609 1813 610 1814 609 1815 611 1816 609 1817 608 1819 616 1820 617 1821 618 1822 617 1823 619 1824 617 1825 620 1826 617 1827 621 1828 617 1829 616 1831 627 1832 628 1833 629 1834 628 1835 630 1836 628 1837 631 1838 628 1839 627 1841 827 1842 828 1843 829 1845 831 1846 832 1849 835 1850 836 1851 837 1853 839 1854 840 1855 841 1856 842 1859 845 1860 842 1862 851 1863 852 1864 853 1867 856 1868 857 1870 858 1871 859 1872 860 1873 859 1875 896 1876 897 1877 898 1880 901 1881 898 1883 940 1884 941 1885 940 1887 945 1888 946 1889 945 1891 951 1892 967 1893 968 1894 967 1895 969 1896 967 1897 970 1898 967 1899 971 1900 967 1901 972 1902 967 1903 973 1904 967 1905 974 1906 967 1907 975 1908 967 1909 951 1912 991 1913 992 1914 991 1915 993 1916 991 1917 994 1918 991 1919 995 1920 991 1921 996 1922 991 1923 997 1924 991 1925 998 1926 991 1927 951 1930 1007 1931 951 1934 1057 1935 1058 1936 1057 1937 1059 1938 1057 1939 1060 1940 1057 1941 951 1943 1252 1944 1253 1950 1254 1953 1256 1954 1257 1957 1260 1958 1261 1959 1260 1961 1265 1962 1266 1963 1267 1965 1268 1967 1269 1970 1271 1971 1272 1974 1275 1975 1272 1977 1359 1978 1360 1980 1362 1981 1363 1984 1366 1985 1363 1987 1369 1988 1370 1989 1369 1991 1459 1992 1460 1993 1461 1994 1462 1995 1463 1996 1464 1997 1465 1998 1466 1999 1467 2000 1468 2001 1469 2002 1470 2003 1471 2005 1474 2006 1475 2007 1476 2008 1477 2009 1478 2010 1479 2011 1480 2012 1481 2013 1482 2014 1483 2015 1484 2016 1485 2017 1475 2018 1474 2020 1489 2021 1490 2022 1491 2023 1492 2024 1491 2026 1496 2027 1497 2029 1498 2030 1499 2031 1500 2033 1502 2034 1504 2035 1505 2036 1506 2037 1507 2039 1510 2040 1511 2041 1512 2043 1515 2044 1516 2045 1517 2046 1518 2048 1521 2049 1522 2050 1523 2052 1526 2053 1527 2054 1528 2055 1529 2056 1530 2057 1531 2059 1534 2060 1535 2061 1536 2063 1539 2066 1543 2067 1539 2069 1615 2071 1619 2072 1620 2073 1621 2079 1623 2083 1632 2084 1633 2086 1635 2090 1636 2097 1637 2100 1638 2104 1642 2106 1635 2110 1645 2111 1635 2113 1736 2114 1737 2115 1738 2117 1740 2118 1741 2121 1744 2123 1746 2124 1747 2128 1736 2132 1752 2133 1753 2135 1756 2136 1757 2137 1758 2139 1760 2143 1756 2147 1869 2148 1870 2150 1872 2151 1873 2153 1874 2154 1875 2156 1877 2157 1878 2158 1879 2164 1872 2165 2711 2176 3416 2187 3507 2189 3509 2190 3510 2195 3511 2198 3510 2200 3512 2201 3510 2203 3513 2204 3510 2205 3509 2207 3517 2208 3518 2210 3520 2211 3521 2214 3524 2217 3521 2219 3528 2220 3529 2221 3530 2222 3531 2223 3532 2224 3533 2225 3534 2226 3535 2227 3536 2228 3537 2229 3538 2230 3539 2231 3540 2232 3529 2233 3528 2235 3545 2236 3546 2242 3547 2243 3546 2245 3550 2246 3551 2247 3552 2254 3553 2259 3613 2273 3561 2275 3562 2281 3563 2287 3564 2293 3566 2295 3568 2296 3569 2299 3572 2302 3573 2303 3574 2304 3575 2305 3576 2306 3578 2307 3579 2308 3580 2309 3581 2310 3582 2311 3583 2312 3584 2313 3585 2314 3586 2315 3587 2317 3589 2318 3590 2324 3591 2329 3592 2335 3594 2338 3595 2343 3596 2344 3597 2346 3598 2355 3599 2356 3600 2357 3594 2360 3603 2363 3604 2368 3605 2369 3606 2370 3607 2371 3608 2372 3609 2373 3603 2376 3612 2378 3613 2392 3614 2393 3615 2394 3616 2395 3617 2396 3612 2399 3620 2402 3621 2407 3622 2408 3623 2409 3624 2410 3625 2411 3620 2414 3628 2419 3629 2424 3630 2425 3631 2426 3632 2427 3633 2429 3634 2434 3628 2438 3591 2441 3590 2444 3578 2445 3641 2446 3642 2447 3643 2448 3644 2449 3645 2450 3646 2451 3647 2452 3648 2453 3649 2454 3650 2455 3651 2456 3654 2467 3655 2469 3656 2470 3657 2471 3658 2472 3659 2473 3655 2476 3662 2478 3663 2479 3664 2480 3665 2481 3666 2482 3667 2483 3668 2485 3669 2490 3662 2494 3654 2495 3673 2496 3674 2498 3676 2499 3677 2500 3678 2501 3680 2502 3682 2505 3683 2508 3686 2509 3687 2510 3688 2511 3689 2512 3690 2513 3691 2514 3693 2515 3694 2516 3695 2517 3696 2518 3697 2519 3698 2520 3699 2521 3700 2522 3701 2523 3702 2525 3704 2526 3705 2527 3706 2530 3709 2531 3710 2532 3711 2536 3715 2538 3717 2539 3718 2541 3720 2542 3721 2545 3725 2546 3726 2549 3727 2550 3728 2551 3729 2554 3732 2557 3735 2559 3736 2560 3737 2561 3738 2562 3739 2563 3741 2566 3742 2568 3744 2569 3745 2570 3746 2571 3747 2572 3748 2576 3752 2584 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/language.rivet", 177, "rivet/text.rivet", 804, "rules.rivet", 947, "look.rivet", 1455, "rivet/hits.rivet", 1605, "body.rivet", 1666, "rivet/note.rivet", 1868, "items.rivet", 1882, "hall.rivet", 2503, "sounds.rivet", 2633, "foes.rivet", 2659, "guns.rivet", 3139, "rivet/round.rivet", 3381, "waves.rivet", 3400, "hands.rivet", 3496, "melee.rivet", 3754, "main.rivet", 3865}, debug.info(1, "l") - 13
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

local rivet_ticks = { { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- standing
	rivet_set(), -- stage
	rivet_set(), -- ammo
	rivet_set(), -- Fighter.down
	rivet_set(), -- Fighter.health
	rivet_set(), -- Smith.best_wave
	rivet_set(), -- Smith.coins
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- VRService.VREnabled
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

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[9]) end)
game:GetService("VRService"):GetPropertyChangedSignal("VREnabled"):Connect(function() rivet_show(rivet_shows[10]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[11]) rivet_clock = nil if not ok then error(message, 0) end end)
local rivet_names_Kind = {"Sword", "Axe", "Mace", "Pistol", "Rifle", "PistolMag", "RifleMag", "Scrap"}
local rivet_names_Hand = {"Left", "Right"}
local rivet_names_Place = {"Loose", "Held", "Stowed", "Flying"}

local function rivet_HandPart_owner_id(i: Instance): any
	local v = i:GetAttribute("owner_id")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Item_kind(i: Instance): any
	local v = i:GetAttribute("kind")
	local c = if type(v) == "string" then table.find(rivet_names_Kind, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 7
end

local function rivet_Item_place(i: Instance): any
	local v = i:GetAttribute("place")
	local c = if type(v) == "string" then table.find(rivet_names_Place, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Item_holder_id(i: Instance): any
	local v = i:GetAttribute("holder_id")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Item_hand(i: Instance): any
	local v = i:GetAttribute("hand")
	local c = if type(v) == "string" then table.find(rivet_names_Hand, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 1
end

local function rivet_Item_both(i: Instance): any
	local v = i:GetAttribute("both")

	if type(v) == "boolean" then
		return v
	end

	return false
end

local function rivet_Item_rounds(i: Instance): any
	local v = i:GetAttribute("rounds")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Item_loaded(i: Instance): any
	local v = i:GetAttribute("loaded")

	if type(v) == "boolean" then
		return v
	end

	return false
end

local function rivet_Item_chambered(i: Instance): any
	local v = i:GetAttribute("chambered")

	if type(v) == "boolean" then
		return v
	end

	return false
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

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_wears_headset = rivet_remotes:WaitForChild("wears_headset")
local remote_buzz = rivet_remotes:WaitForChild("buzz")
local remote_recoil = rivet_remotes:WaitForChild("recoil")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_synced_standing = rivet_remotes:WaitForChild("synced_standing")
local remote_synced_stage = rivet_remotes:WaitForChild("synced_stage")
local remote_input_Body_grip_left = rivet_remotes:WaitForChild("input Body.grip_left")
local remote_input_Body_grip_right = rivet_remotes:WaitForChild("input Body.grip_right")
local remote_input_Body_trigger_left = rivet_remotes:WaitForChild("input Body.trigger_left")
local remote_input_Body_trigger_right = rivet_remotes:WaitForChild("input Body.trigger_right")
local remote_input_Body_eject_left = rivet_remotes:WaitForChild("input Body.eject_left")
local remote_input_Body_eject_right = rivet_remotes:WaitForChild("input Body.eject_right")
local remote_input_Body_reload = rivet_remotes:WaitForChild("input Body.reload")
local remote_input_Body_poses = rivet_remotes:WaitForChild("input Body poses")
local remote_input_Body_poses_stream = rivet_remotes:WaitForChild("input Body poses~")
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

	function rivet_unpack.buzz(b, x)
		local at = 0
		local a1 = buffer.readu8(b, at)
		local a2 = buffer.readf64(b, at + 1)
		return a1, a2
	end

	function rivet_unpack.recoil(b, x)
		local at = 0
		local a1 = buffer.readu8(b, at)
		return a1
	end

	function rivet_unpack.synced_standing(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_stage(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			local v2
			v2, at = readint(b, at, len)
			local v3 = buffer.readf64(b, at)
			a1 = {"Break", v2, v3}
			at += 8
		elseif c1 == 1 then
			local v4
			v4, at = readint(b, at, len)
			a1 = {"Fight", v4}
		else
			local v5
			v5, at = readint(b, at, len)
			local v6 = buffer.readf64(b, at)
			a1 = {"Lost", v5, v6}
			at += 8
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

-- A headset's controllers report as a gamepad, so while one is worn an
-- action with a `vr:` button has that bound in place of its gamepad's.
local rivet_vr = game:GetService("VRService")

local function rivet_pad(keys): boolean
	for _, v in keys do
		if typeof(v) == "EnumItem" and ((v.Value >= 1000 and v.Value <= 1025) or (v.Value >= 1051 and v.Value <= 1056)) then
			return true
		end
	end

	return false
end

local function rivet_input(name: string, actions: { any }, before: (() -> ())?)
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	-- Where the server hears a head or hand, it goes before each press.
	local function fire(remote, ...)
		if before ~= nil then
			before()
		end

		remote:FireServer(...)
	end

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]
		action.Type = Enum.InputActionType[a[2]]

		local pad, vr = {}, {}

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action

			if a[7] ~= nil and rivet_pad(keys) then
				table.insert(pad, binding)
			end
		end

		-- `vr: nil` is `false`: no button while a headset is worn.
		if a[7] ~= nil then
			if a[7] then
				local binding = Instance.new("InputBinding")

				binding.Name = "VR"

				for k, v in a[7] do
					binding[k] = v
				end

				table.insert(vr, binding)
			end

			local function worn()
				for _, b in pad do
					b.Parent = if rivet_vr.VREnabled then nil else action
				end

				for _, b in vr do
					b.Parent = if rivet_vr.VREnabled then action else nil
				end
			end

			worn()
			rivet_vr:GetPropertyChangedSignal("VREnabled"):Connect(worn)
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
					fire(remote)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					fire(remote)
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					fire(remote, v == true)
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

local rivet_pose_vr = game:GetService("VRService")

local rivet_pose_input = game:GetService("UserInputService")

local function rivet_pose(track: Enum.UserCFrame): CFrame
	local camera = workspace.CurrentCamera

	if rivet_pose_vr.VREnabled and rivet_pose_vr:GetUserCFrameEnabled(track) then
		local o = rivet_pose_vr:GetUserCFrame(track)
		return camera.CFrame * (o.Rotation + o.Position * camera.HeadScale)
	end

	local view = camera.CFrame

	if track == Enum.UserCFrame.Head then
		return view
	elseif track == Enum.UserCFrame.LeftHand then
		return view * CFrame.new(-0.9, -1, -1.6)
	end

	local ray

	if rivet_pose_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_pose_input:GetMouseLocation()
		ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	else
		local size = camera.ViewportSize
		ray = camera:ViewportPointToRay(size.X / 2, size.Y / 2)
	end

	local at = ray.Origin + ray.Direction * 2.2 - view.UpVector * 0.5
	return CFrame.lookAt(at, ray.Origin + ray.Direction * 200)
end

local function rivet_moved(a: CFrame, b: CFrame?): boolean
	return b == nil
		or (a.Position - b.Position).Magnitude > 0.01
		or a.LookVector:Dot(b.LookVector) < 0.99995
		or a.UpVector:Dot(b.UpVector) < 0.99995
end

local function rivet_poses(defs: { any }, sure: RemoteEvent?, stream: UnreliableRemoteEvent?)
	local out = {}

	local heard = {}

	for _, d in defs do
		local track = Enum.UserCFrame[d[2]]
		local pose = {}
		local list = {}

		local watching = false

		function pose.GetState(_)
			return rivet_pose(track)
		end

		local changed = {}

		function changed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })

			if not watching then
				watching = true

				local was = nil

				game:GetService("RunService").RenderStepped:Connect(function()
					local now = rivet_pose(track)

					if not rivet_moved(now, was) then
						return
					end

					was = now

					for _, h in table.clone(list) do
						if h[1].Connected then
							task.spawn(h[2], now)
						end
					end
				end)
			end

			return c
		end

		pose.StateChanged = changed

		out[d[1]] = pose

		if d[3] then
			table.insert(heard, track)
		end
	end

	if sure == nil or stream == nil or #heard == 0 then
		return out, nil
	end

	local n, sent, last = 0, {}, -1

	local function now()
		local v = table.create(#heard)

		for i, track in heard do
			v[i] = rivet_pose(track)
		end

		return v
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		local clock = os.clock()

		if clock - last < 0.05 then
			return
		end

		local v = now()

		local moved = false

		for i, cf in v do
			if rivet_moved(cf, sent[i]) then
				moved = true
				break
			end
		end

		if moved then
			last = clock
			n += 1
			sent = v
			stream:FireServer(n, table.unpack(v))
		end
	end)

	return out, function()
		n += 1
		sent = now()
		sure:FireServer(n, table.unpack(sent))
	end
end

local input_Body_poses, input_Body_before = rivet_poses({
	{ "head", "Head", true },
	{ "left", "LeftHand", true },
	{ "right", "RightHand", true },
}, remote_input_Body_poses, remote_input_Body_poses_stream)

local input_Body, input_Body_actions = rivet_input("Body", {
	{ "grip_left", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Left hand", "changes", remote_input_Body_grip_left },
	{ "grip_right", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonR1 } }, "Grab", "changes", remote_input_Body_grip_right },
	{ "trigger_left", "Bool", { { KeyCode = Enum.KeyCode.F }, { KeyCode = Enum.KeyCode.ButtonL2 } }, nil, "presses", remote_input_Body_trigger_left },
	{ "trigger_right", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Fire", "presses", remote_input_Body_trigger_right },
	{ "eject_left", "Bool", { { KeyCode = Enum.KeyCode.H }, { KeyCode = Enum.KeyCode.DPadLeft } }, nil, "presses", remote_input_Body_eject_left, { KeyCode = Enum.KeyCode.ButtonY } },
	{ "eject_right", "Bool", { { KeyCode = Enum.KeyCode.G }, { KeyCode = Enum.KeyCode.DPadRight } }, nil, "presses", remote_input_Body_eject_right, { KeyCode = Enum.KeyCode.ButtonB } },
	{ "reload", "Bool", { { KeyCode = Enum.KeyCode.R }, { KeyCode = Enum.KeyCode.ButtonX } }, "Reload", "presses", remote_input_Body_reload, false },
}, input_Body_before)

for k, v in input_Body_poses do input_Body_actions[k] = v end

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

local Fighter = rivet_mine("Fighter", function()
	return {health = 100, down = false}
end, {
	{"health", "number", nil},
	{"down", "bool", nil},
}, rivet_shows[5], rivet_shows[6])

local Smith = rivet_mine("Smith", function()
	return {coins = 0, best_wave = 0, owned = {[0] = true, [3] = true}}
end, {
	{"coins", "int", nil},
	{"best_wave", "int", nil},
	{"owned", {key = {cases = {"Sword", "Axe", "Mace", "Pistol", "Rifle", "PistolMag", "RifleMag", "Scrap"}}, set = true}, nil},
}, rivet_shows[7], rivet_shows[8])

local player_of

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

local function language_of(player)
	return language_of_locale(player.LocaleId) or 13
end

local function language_here()
	return language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
end

@native local function Kind_name(self: number)
	if self == 0 then
		return "Sword"
	elseif self == 1 then
		return "Axe"
	elseif self == 2 then
		return "Mace"
	elseif self == 3 then
		return "Pistol"
	elseif self == 4 then
		return "Rifle"
	elseif self == 5 then
		return "Pistol magazine"
	elseif self == 6 then
		return "Rifle magazine"
	else
		return "Scrap"
	end
end

local function Kind_weight(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 1.6
	elseif self == 2 then
		return 2.4
	elseif self == 3 then
		return 0.6
	elseif self == 4 then
		return 2
	elseif self == 5 or self == 6 then
		return 0.2
	else
		return 1.5
	end
end

@native local function Kind_is_gun(self: number)
	return self == 3 or self == 4
end

local function Kind_support(self: number)
	if self == 0 or self == 1 or self == 2 then
		return Vector3.new(0, 0, 0.55)
	elseif self == 4 then
		return Vector3.new(0, -0.25, -1.7)
	else
		return nil
	end
end

local function two_hands(kind: number, main: CFrame, other: vector)
	local support: vector = Kind_support(kind)

	if support == nil then
		return main
	end

	local main_Position: vector = main.Position
	local toward: vector = other - main_Position

	if vector.magnitude(toward) < 0.05 then
		return main
	end

	local along: vector = if support.Z < 0 then vector.normalize(toward) else -vector.normalize(toward)
	return CFrame.lookAt(main_Position, main_Position + along, main.UpVector)
end

local function follow(was: CFrame, to: CFrame, weight: number, dt: number)
	local t: number = math.clamp(1 - math.exp(-dt * 30 / weight), 0, 1)
	local was_Position: vector = was.Position
	local at: vector = was_Position + (to.Position - was_Position) * t
	local was_LookVector: vector = was.LookVector
	local look: vector = was_LookVector + (to.LookVector - was_LookVector) * t
	local was_UpVector: vector = was.UpVector
	local up: vector = was_UpVector + (to.UpVector - was_UpVector) * t

	if vector.magnitude(look) < 0.01 then
		return to
	end

	return CFrame.lookAt(at, at + look, up)
end

local function ammo_text(chambered: boolean, rounds: number, loaded: boolean)
	local chamber_: string = if chambered then "+1" else ""

	if not loaded then
		return "no magazine" .. chamber_
	end

	return `{rounds}{chamber_}`
end

@native local function coins_text(coins: number)
	return count(coins, "coin", nil, 13)
end

local IRON: Color3 = Color3.fromRGB(78, 76, 80)
local RUST: Color3 = Color3.fromRGB(132, 72, 44)
local STEEL: Color3 = Color3.fromRGB(176, 182, 190)
local BRASS: Color3 = Color3.fromRGB(196, 150, 64)
local EMBER: Color3 = Color3.fromRGB(255, 120, 40)
local WOOD: Color3 = Color3.fromRGB(110, 74, 44)
local LEATHER: Color3 = Color3.fromRGB(70, 44, 30)
local SKIN: Color3 = Color3.fromRGB(226, 186, 150)
local GHOST: Color3 = Color3.fromRGB(150, 210, 255)
local PANEL: Color3 = Color3.fromRGB(18, 20, 24)
local LIGHT: Color3 = Color3.fromRGB(236, 232, 224)
local HURT: Color3 = Color3.fromRGB(230, 70, 60)
local GOOD: Color3 = Color3.fromRGB(120, 220, 120)

local function piece(model, name: string, size: vector, at: CFrame, color: Color3, material)
	local _2 = Instance.new("Part")
	_2.Name = name
	_2.Size = size
	_2.CFrame = at
	_2.Color = color
	_2.Material = material
	_2.Anchored = true
	_2.CanCollide = false
	_2.CanTouch = false
	_2.CanQuery = false
	_2.Parent = model
	return _2
end

local function ball(model, name: string, size: number, at: vector, color: Color3, material)
	local part = piece(model, name, Vector3.new(size, size, size), CFrame.new(at), color, material)
	part.Shape = Enum.PartType.Ball
	return part
end

@native local function item_model(kind: number)
	local model = Instance.new("Model")
	model.Name = Kind_name(kind)
	local grip_ = piece(model, "Grip", Vector3.new(0.3, 0.3, 0.3), CFrame.new(0, 0, 0), LEATHER, Enum.Material.Fabric)
	grip_.Transparency = 1
	model.PrimaryPart = grip_

	if kind == 0 then
		piece(model, "Handle", Vector3.new(0.28, 0.28, 0.9), CFrame.new(0, 0, 0.05), LEATHER, Enum.Material.Fabric)
		piece(model, "Guard", Vector3.new(1.2, 0.2, 0.25), CFrame.new(0, 0, -0.45), BRASS, Enum.Material.Metal)
		piece(model, "Blade", Vector3.new(0.12, 0.45, 3.4), CFrame.new(0, 0, -2.15), STEEL, Enum.Material.Metal)
		ball(model, "Pommel", 0.35, Vector3.new(0, 0, 0.6), BRASS, Enum.Material.Metal)
	elseif kind == 1 then
		piece(model, "Handle", Vector3.new(0.25, 0.25, 3.3), CFrame.new(0, 0, -1.1), WOOD, Enum.Material.Wood)
		piece(model, "Head", Vector3.new(0.2, 1.3, 0.9), CFrame.new(0, 0.45, -2.6), STEEL, Enum.Material.Metal)
		piece(model, "Back", Vector3.new(0.3, 0.4, 0.5), CFrame.new(0, -0.25, -2.6), IRON, Enum.Material.Metal)
	elseif kind == 2 then
		piece(model, "Handle", Vector3.new(0.26, 0.26, 2.6), CFrame.new(0, 0, -0.8), WOOD, Enum.Material.Wood)
		ball(model, "Head", 1.15, Vector3.new(0, 0, -2.7), IRON, Enum.Material.Metal)
		piece(model, "Spikes", Vector3.new(1.5, 0.3, 0.3), CFrame.new(0, 0, -2.7), STEEL, Enum.Material.Metal)
		piece(model, "Spikes2", Vector3.new(0.3, 1.5, 0.3), CFrame.new(0, 0, -2.7), STEEL, Enum.Material.Metal)
	elseif kind == 3 then
		piece(model, "Handle", Vector3.new(0.28, 0.75, 0.38), CFrame.new(0, -0.2, 0.05) * CFrame.Angles(math.rad(-12), 0, 0), IRON, Enum.Material.Metal)
		piece(model, "Slide", Vector3.new(0.3, 0.32, 1.3), CFrame.new(0, 0.3, -0.35), STEEL, Enum.Material.Metal)
		piece(model, "Sight", Vector3.new(0.08, 0.1, 0.08), CFrame.new(0, 0.5, -0.9), EMBER, Enum.Material.Neon)
	elseif kind == 4 then
		piece(model, "Stock", Vector3.new(0.3, 0.6, 1.1), CFrame.new(0, -0.05, 0.75), WOOD, Enum.Material.Wood)
		piece(model, "Handle", Vector3.new(0.26, 0.6, 0.3), CFrame.new(0, -0.3, 0.05), IRON, Enum.Material.Metal)
		piece(model, "Body", Vector3.new(0.32, 0.45, 2), CFrame.new(0, 0.15, -0.8), IRON, Enum.Material.Metal)
		piece(model, "Barrel", Vector3.new(0.14, 0.14, 1.4), CFrame.new(0, 0.2, -2.3), STEEL, Enum.Material.Metal)
		piece(model, "Foregrip", Vector3.new(0.26, 0.5, 0.4), CFrame.new(0, -0.25, -1.7), WOOD, Enum.Material.Wood)
		piece(model, "Sight", Vector3.new(0.08, 0.12, 0.08), CFrame.new(0, 0.46, -2.8), EMBER, Enum.Material.Neon)
	elseif kind == 5 or kind == 6 then
		local tall: number = if kind == 6 then 0.9 else 0.65
		piece(model, "Body", Vector3.new(0.24, tall, 0.32), CFrame.new(0, 0, 0), IRON, Enum.Material.Metal)
		piece(model, "Rounds", Vector3.new(0.16, 0.08, 0.24), CFrame.new(0, tall / 2, 0), BRASS, Enum.Material.Metal)
	else
		piece(model, "Plate", Vector3.new(1.2, 0.8, 1.6), CFrame.new(0, 0, 0), RUST, Enum.Material.CorrodedMetal)
	end

	return model
end

local params: RaycastParams = RaycastParams.new()

local function ray(from: vector, to: vector, except: {any})
	params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, params)

	if found == nil then
		return nil
	end

	local found_Instance = found.Instance
	return {part = found_Instance, at = found.Position, normal = found.Normal, player = player_of(found_Instance)}
end

@native function player_of(part)
	local at = part.Parent

	while true do
		local here = at

		if here ~= nil then
			local body = here

			if not body:IsA("Model") then
				body = nil
			end

			if body ~= nil then
				local player = Players:GetPlayerFromCharacter(body)

				if player ~= nil then
					return player
				end
			end

			at = here.Parent
		else
			break
		end
	end

	return nil
end

@native local function buzz(hand: number, strength: number)
	local motor = if hand == 0 then Enum.VibrationMotor.LeftHand else Enum.VibrationMotor.RightHand
	local pad = if VRService.VREnabled then motor else Enum.VibrationMotor.Large

	if not HapticService:IsMotorSupported(Enum.UserInputType.Gamepad1, pad) then
		return
	end

	HapticService:SetMotor(Enum.UserInputType.Gamepad1, pad, strength)

	task.delay(0.08, rivet_thread("`after` at body.rivet:80", function()
		HapticService:SetMotor(Enum.UserInputType.Gamepad1, pad, 0)
	end, true))
end

remote_buzz.OnClientEvent:Connect(rivet_thread("remote `buzz`", function(...)
	buzz(rivet_unpack.buzz(...))
end, true))

local kick_left: number = 0
local kick_right: number = 0

local function recoil(hand: number)
	if hand == 0 then
		kick_left = 1
	else
		kick_right = 1
	end
end

remote_recoil.OnClientEvent:Connect(rivet_thread("remote `recoil`", function(...)
	recoil(rivet_unpack.recoil(...))
end, true))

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
local standing: number = 0

local function synced_standing(value: number)
	standing = value
	rivet_show(rivet_shows[2])
end

remote_synced_standing.OnClientEvent:Connect(rivet_thread("remote `synced_standing`", function(...)
	synced_standing(rivet_unpack.synced_standing(...))
end, true))

local stage: {any} = {"Break", 1, (rivet_clock or workspace:GetServerTimeNow())}

local function synced_stage(value: {any})
	stage = value
	rivet_show(rivet_shows[3])
end

remote_synced_stage.OnClientEvent:Connect(rivet_thread("remote `synced_stage`", function(...)
	synced_stage(rivet_unpack.synced_stage(...))
end, true))

local ammo: string = ""

@native local function stage_text()
	local _3 = stage
	local _4 = _3[1]

	if _4 == "Break" then
		local wave, ends = _3[2], _3[3]
		local _5 = math.ceil(ends - (rivet_clock or workspace:GetServerTimeNow()))
		if _5 * 0 ~= 0 then rivet_whole("math.ceil") end
		return `Wave {wave} in {math.max(_5, 0)} s`
	elseif _4 == "Fight" then
		local wave = _3[2]
		return `Wave {wave}: {standing} left`
	else
		local wave = _3[2]
		return `Fell at wave {wave}`
	end
end

local function health_text()
	local fighter: {any} = Fighter.record

	if fighter.down then
		return "Down: back next wave"
	end

	local _6 = math.ceil(fighter.health)
	if _6 * 0 ~= 0 then rivet_whole("math.ceil") end
	return `{_6} health`
end

local function hand_part_(name: string, color: Color3, see_through: number, parent)
	local _7 = Instance.new("Part")
	_7.Name = name
	_7.Size = Vector3.new(0.45, 0.35, 0.7)
	_7.Color = color
	_7.Material = Enum.Material.SmoothPlastic
	_7.Transparency = see_through
	_7.Anchored = true
	_7.CanCollide = false
	_7.CanQuery = false
	_7.CanTouch = false
	_7.CastShadow = false
	_7.Parent = parent
	return _7
end

local function stopped(head: vector, hand: CFrame, skip: {any})
	local hit: {any} = ray(head, hand.Position, skip)

	if hit == nil then
		return hand
	end

	return hand.Rotation + (hit.at - vector.normalize(hand.Position - head) * 0.15)
end

@native local function hide(model, hidden: boolean)
	for _, piece_ in model:GetDescendants() do
		local part = piece_

		if not part:IsA("BasePart") then
			part = nil
		end

		if part ~= nil then
			part.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
end

table.insert(rivet_tick_runs, @native function()
	local _8 = rivet_ticks[1]
	local _9, _10 = _8[1], _8[2]

	for _11 = #_9, 1, -1 do
		local _12 = stage_text()

		if _12 ~= _10[_11] then
			_10[_11] = _12
			_9[_11].Text = _12
		end
	end
end)

do
	local function _13()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local camera = workspace.CurrentCamera

		if camera == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "hands.rivet:68")

		if gui == nil then
			return
		end

		remote_wears_headset:FireServer(VRService.VREnabled)

		VRService:GetPropertyChangedSignal("VREnabled"):Connect(rivet_thread("`on` at hands.rivet:72", function()
			remote_wears_headset:FireServer(VRService.VREnabled)
		end, true))

		local mine = Instance.new("Folder")
		mine.Name = "My hands"
		mine.Parent = camera
		local left = hand_part_("Left", SKIN, 0, mine)
		local right = hand_part_("Right", SKIN, 0, mine)
		local left_ghost = hand_part_("Left ghost", GHOST, 1, mine)
		local right_ghost = hand_part_("Right ghost", GHOST, 1, mine)
		local watch = Instance.new("Part")
		watch.Name = "Watch"
		watch.Size = Vector3.new(0.8, 0.6, 0.05)
		watch.Color = PANEL
		watch.Material = Enum.Material.SmoothPlastic
		watch.Anchored = true
		watch.CanCollide = false
		watch.CanQuery = false
		watch.CanTouch = false
		watch.CastShadow = false

		do
			local surfacegui_ = Instance.new("SurfaceGui")
			surfacegui_.Face = Enum.NormalId.Back
			surfacegui_.CanvasSize = Vector2.new(320, 240)
			surfacegui_.LightInfluence = 0

			do
				local frame_ = Instance.new("Frame")
				frame_.Size = UDim2.new(1, 0, 1, 0)
				frame_.BackgroundColor3 = PANEL

				do
					do
						local _14 = Instance.new("UIListLayout")
						_14.Padding = UDim.new(0, 4)
						_14.Parent = frame_
					end

					do
						local _15 = Instance.new("TextLabel")

						local function _16()
							_15.Text = health_text()
						end

						rivet_follow(_15, _16, rivet_shows[5], rivet_shows[6])
						_15.Size = UDim2.new(1, 0, 0, 52)
						_15.BackgroundTransparency = 1

						local function _17()
							if Fighter.record.health > 40 then
								_15.TextColor3 = GOOD
							else
								_15.TextColor3 = HURT
							end
						end

						rivet_follow(_15, _17, rivet_shows[6])
						_15.TextScaled = true
						_15.Font = Enum.Font.BuilderSansBold
						_15.Parent = frame_
					end

					do
						local _18 = Instance.new("TextLabel")

						local function _19()
							_18.Text = ammo
						end

						rivet_follow(_18, _19, rivet_shows[4])
						_18.Size = UDim2.new(1, 0, 0, 52)
						_18.BackgroundTransparency = 1
						_18.TextColor3 = EMBER
						_18.TextScaled = true
						_18.Font = Enum.Font.BuilderSansBold
						_18.Parent = frame_
					end

					do
						local _20 = Instance.new("TextLabel")
						local _21 = rivet_tick(rivet_ticks[1], _20, nil)

						local function _22()
							local _23
							_23 = stage_text()
							local _24 = _21[1]

							if _24 ~= nil and _23 ~= rivet_ticks[1][2][_24] then
								rivet_ticks[1][2][_24] = _23
								_20.Text = _23
							end
						end

						rivet_follow(_20, _22, rivet_shows[2], rivet_shows[3])
						_20.Size = UDim2.new(1, 0, 0, 44)
						_20.BackgroundTransparency = 1
						_20.TextColor3 = LIGHT
						_20.TextScaled = true
						_20.Parent = frame_
					end

					do
						local _25 = Instance.new("TextLabel")

						local function _26()
							_25.Text = coins_text(Smith.record.coins)
						end

						rivet_follow(_25, _26, rivet_shows[8])
						_25.Size = UDim2.new(1, 0, 0, 36)
						_25.BackgroundTransparency = 1
						_25.TextColor3 = BRASS
						_25.TextScaled = true
						_25.Parent = frame_
					end

					do
						local _27 = Instance.new("TextLabel")
						_27.AutoLocalize = false
						_27.RichText = true

						local function _28()
							_27.Text = note
						end

						rivet_follow(_27, _28, rivet_shows[1])
						_27.Size = UDim2.new(1, 0, 0, 36)
						_27.BackgroundTransparency = 1
						_27.TextColor3 = LIGHT
						_27.TextScaled = true

						local function _29()
							_27.Visible = note ~= ""
						end

						rivet_follow(_27, _29, rivet_shows[1])
						_27.Parent = frame_
					end
				end

				frame_.Parent = surfacegui_
			end

			surfacegui_.Parent = watch
		end

		watch.Parent = mine
		local recenter = Instance.new("Part")
		recenter.Name = "Recenter"
		recenter.Shape = Enum.PartType.Cylinder
		recenter.Size = Vector3.new(0.12, 0.2, 0.2)
		recenter.Color = BRASS
		recenter.Material = Enum.Material.Metal
		recenter.Anchored = true
		recenter.CanCollide = false
		recenter.CanQuery = false
		recenter.CanTouch = false
		recenter.Parent = mine
		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Aim"
		screengui.ResetOnSpawn = false

		local function _30()
			screengui.Enabled = not VRService.VREnabled
		end

		rivet_follow(screengui, _30, rivet_shows[10])

		do
			do
				local _31 = Instance.new("Frame")
				_31.Size = UDim2.new(0, 6, 0, 6)
				_31.Position = UDim2.new(0.5, -3, 0.5, -3)
				_31.BackgroundColor3 = LIGHT
				_31.BorderSizePixel = 0
				_31.Parent = screengui
			end

			do
				local _32 = Instance.new("TextLabel")
				_32.Text = "E grab or put away · Q left hand · click fire · R reload"
				_32.Size = UDim2.new(0.6, 0, 0, 24)
				_32.Position = UDim2.new(0.2, 0, 1, -32)
				_32.BackgroundTransparency = 1
				_32.TextColor3 = LIGHT
				_32.TextScaled = true

				local function _33()
					_32.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
				end

				rivet_follow(_32, _33, rivet_shows[9])
				_32.Parent = screengui
			end
		end

		screengui.Parent = gui
		local copies: {any} = {}
		local recentered: number = 0

		RunService.RenderStepped:Connect(rivet_thread("`on` at hands.rivet:180", @native function(dt: number)
			kick_left = math.max(kick_left - dt * 6, 0)
			kick_right = math.max(kick_right - dt * 6, 0)
			local skip: {any} = {mine}
			local body = rivet_as_kids(me.Character, rivet_kids_Character, false)

			if body ~= nil then
				table.insert(skip, body)
			end

			local head: vector = input_Body_actions.head:GetState().Position
			local left_at: CFrame = input_Body_actions.left:GetState()
			local right_at: CFrame = input_Body_actions.right:GetState()
			local left_shown: CFrame = stopped(head, left_at, skip)
			local right_shown: CFrame = stopped(head, right_at, skip)
			local alive: boolean = not Fighter.record.down
			left.CFrame = left_shown
			right.CFrame = right_shown
			left.Transparency = if alive then 0 else 1
			right.Transparency = if alive then 0 else 1
			left_ghost.CFrame = left_at
			right_ghost.CFrame = right_at
			left_ghost.Transparency = if alive and vector.magnitude(left_at.Position - left_shown.Position) > 0.25 then 0.7 else 1
			right_ghost.Transparency = if alive and vector.magnitude(right_at.Position - right_shown.Position) > 0.25 then 0.7 else 1
			watch.CFrame = left_shown * CFrame.new(0, 0.3, 0.2)
			recenter.CFrame = left_shown * CFrame.new(0.48, 0.3, 0.2)

			if VRService.VREnabled and vector.magnitude(right_shown.Position - recenter.Position) < 0.3 and os.clock() > recentered then
				recentered = os.clock() + 2
				VRService:RecenterUserHeadCFrame()
			end

			for _, part in rivet_tagged("HandPart", "Part") do
				if rivet_HandPart_owner_id(part) == me.UserId then
					part.LocalTransparencyModifier = 1
				end
			end

			local gun_text: string = ""

			for _, item in rivet_tagged("Item", "Model") do
				local held__: boolean = rivet_Item_place(item) == 1 and rivet_Item_holder_id(item) == me.UserId

				if held__ and Kind_is_gun(rivet_Item_kind(item)) then
					gun_text = ammo_text(rivet_Item_chambered(item), rivet_Item_rounds(item), rivet_Item_loaded(item))
				end

				if not held__ or rivet_Item_kind(item) == 7 then
					local copy = copies[item]

					if copy ~= nil then
						copy:Destroy()
						copies[item] = nil
						hide(item, false)
					end

					continue
				end

				local item_hand: number = rivet_Item_hand(item)
				local main: CFrame = if item_hand == 0 then left_shown else right_shown
				local other: CFrame = if item_hand == 0 then right_shown else left_shown
				local kick: number = if item_hand == 0 then kick_left else kick_right
				local grip_: CFrame = if rivet_Item_both(item) then two_hands(rivet_Item_kind(item), main, other.Position) else main
				local to: CFrame = grip_ * CFrame.Angles(kick * 0.35, 0, 0) * CFrame.new(0, 0, kick * 0.2)
				local copy = copies[item]

				if copy ~= nil then
					copy:PivotTo(follow(copy:GetPivot(), to, Kind_weight(rivet_Item_kind(item)), dt))
				else
					local copy = item_model(rivet_Item_kind(item))
					copy:PivotTo(to)
					copy.Parent = mine
					copies[item] = copy
					hide(item, true)
				end
			end

			ammo = gun_text
			rivet_show(rivet_shows[4])
		end, true))
	end

	_13()
end

return {
	["rules"] = {
		two_hands = two_hands,
		follow = follow,
		ammo_text = ammo_text,
		coins_text = coins_text,
		Kind = {
			Sword = 0,
			Axe = 1,
			Mace = 2,
			Pistol = 3,
			Rifle = 4,
			PistolMag = 5,
			RifleMag = 6,
			Scrap = 7,
			name = Kind_name,
			weight = Kind_weight,
			is_gun = Kind_is_gun,
			support = Kind_support,
		},
		Hand = {
			Left = 0,
			Right = 1,
		},
		Slot = {
			LeftHip = 0,
			RightHip = 1,
			Back = 2,
		},
		Foe = {
			Brawler = 0,
			Bearer = 1,
			Gunner = 2,
		},
	},
	["look"] = {
		item_model = item_model,
	},
	["body"] = {},
	["items"] = {
		Place = {
			Loose = 0,
			Held = 1,
			Stowed = 2,
			Flying = 3,
		},
	},
	["hall"] = {},
	["sounds"] = {},
	["foes"] = {},
	["guns"] = {},
	["waves"] = {},
}
