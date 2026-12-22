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
	local map, files, shift = "1 0 1684 1533 1691 1541 1699 0 1701 68 1702 69 1704 71 1705 72 1708 75 1709 76 1712 79 1713 80 1716 83 1717 84 1720 87 1721 88 1724 91 1725 92 1728 95 1729 96 1732 99 1734 101 1735 102 1736 101 1737 103 1738 101 1739 104 1740 101 1741 105 1742 101 1743 106 1744 101 1745 107 1746 101 1747 108 1748 101 1749 109 1750 101 1751 110 1752 101 1753 111 1754 101 1755 112 1756 101 1757 113 1758 101 1759 114 1760 101 1761 115 1762 101 1763 116 1764 101 1765 117 1766 101 1767 118 1768 101 1769 119 1770 101 1771 120 1772 101 1773 121 1774 101 1775 122 1776 101 1777 123 1778 101 1779 124 1780 101 1781 125 1782 101 1783 126 1784 101 1785 127 1786 101 1787 128 1788 101 1789 129 1790 101 1791 130 1792 101 1793 131 1794 101 1795 132 1796 101 1797 133 1798 101 1799 134 1800 101 1801 135 1802 101 1803 136 1804 101 1805 137 1806 101 1807 138 1808 101 1809 139 1810 101 1811 140 1812 101 1813 141 1814 101 1815 142 1816 101 1817 143 1818 101 1819 144 1820 101 1821 145 1822 101 1823 146 1824 101 1825 147 1826 101 1827 99 1829 152 1830 153 1832 155 1833 157 1834 155 1835 164 1836 155 1837 179 1838 155 1839 186 1840 155 1841 195 1842 155 1843 204 1844 155 1845 211 1846 155 1847 218 1848 155 1849 227 1850 155 1851 236 1852 155 1853 245 1854 155 1855 254 1856 155 1857 265 1858 155 1859 274 1860 155 1861 283 1862 155 1863 294 1864 155 1865 301 1866 155 1867 312 1868 155 1869 320 1870 155 1871 153 1873 431 1874 432 1875 433 1876 432 1877 434 1878 432 1879 431 1881 439 1882 440 1883 441 1884 440 1885 442 1886 440 1887 443 1888 440 1889 444 1890 440 1891 439 1893 450 1894 451 1895 452 1896 451 1897 453 1898 451 1899 454 1900 451 1901 450 1903 650 1904 651 1905 652 1907 654 1908 655 1911 658 1912 659 1913 660 1915 662 1916 663 1917 664 1918 665 1921 668 1922 665 1924 674 1925 675 1926 676 1929 679 1930 680 1932 681 1933 682 1934 683 1935 682 1937 719 1938 720 1939 721 1942 724 1943 721 1945 763 1946 764 1947 763 1949 768 1950 769 1951 768 1953 774 1954 790 1955 791 1956 790 1957 792 1958 790 1959 793 1960 790 1961 794 1962 790 1963 795 1964 790 1965 796 1966 790 1967 797 1968 790 1969 798 1970 790 1971 774 1974 814 1975 815 1976 814 1977 816 1978 814 1979 817 1980 814 1981 818 1982 814 1983 819 1984 814 1985 820 1986 814 1987 821 1988 814 1989 774 1992 830 1993 774 1996 880 1997 881 1998 880 1999 882 2000 880 2001 883 2002 880 2003 774 2005 1075 2006 1076 2012 1077 2015 1079 2016 1080 2019 1083 2020 1084 2021 1083 2023 1088 2024 1089 2025 1090 2027 1091 2029 1092 2032 1094 2033 1095 2036 1098 2037 1095 2039 1182 2040 1183 2042 1185 2043 1186 2046 1189 2047 1186 2049 1192 2050 1193 2051 1192 2053 1282 2054 1283 2055 1284 2056 1285 2057 1286 2058 1287 2059 1288 2060 1289 2061 1290 2062 1291 2063 1292 2064 1293 2065 1294 2067 1297 2068 1298 2069 1299 2071 1300 2078 1301 2084 1302 2085 1303 2086 1304 2087 1305 2088 1306 2089 1307 2090 1308 2091 1298 2092 1297 2094 1312 2095 1313 2096 1314 2097 1315 2098 1314 2100 1319 2101 1320 2109 1321 2110 1322 2111 1323 2113 1325 2114 1327 2115 1328 2116 1329 2117 1330 2119 1333 2120 1334 2121 1335 2123 1338 2124 1339 2125 1340 2126 1341 2128 1344 2129 1345 2130 1346 2132 1349 2133 1350 2134 1351 2135 1352 2136 1353 2137 1354 2139 1357 2144 1358 2151 1359 2158 1362 2161 1366 2162 1362 2164 1438 2166 1442 2167 1443 2168 1444 2174 1446 2178 1455 2179 1456 2181 1458 2185 1459 2192 1460 2195 1461 2199 1465 2201 1458 2205 1468 2206 1458 2208 1559 2209 1560 2210 1561 2212 1563 2213 1564 2216 1567 2218 1569 2219 1570 2223 1559 2227 1575 2228 1576 2230 1579 2231 1580 2232 1581 2234 1583 2238 1579 2242 1692 2243 1693 2245 1695 2246 1696 2248 1697 2249 1698 2251 1700 2252 1701 2253 1702 2259 1695 2260 2556 2271 3261 2282 3352 2284 3354 2285 3355 2290 3356 2293 3355 2295 3357 2296 3355 2298 3358 2299 3355 2300 3354 2302 3362 2303 3363 2305 3365 2306 3366 2309 3369 2312 3366 2314 3373 2315 3374 2316 3375 2317 3376 2318 3377 2319 3378 2320 3379 2321 3380 2322 3381 2323 3382 2324 3383 2325 3384 2326 3385 2327 3374 2328 3373 2330 3390 2331 3391 2337 3392 2338 3391 2340 3395 2341 3396 2342 3397 2349 3398 2354 3458 2368 3406 2370 3407 2376 3408 2382 3409 2388 3411 2390 3413 2391 3414 2394 3417 2397 3418 2398 3419 2399 3420 2400 3421 2401 3423 2402 3424 2403 3425 2404 3426 2405 3427 2406 3428 2407 3429 2408 3430 2409 3431 2410 3432 2412 3434 2413 3435 2419 3436 2424 3437 2430 3439 2433 3440 2438 3441 2439 3442 2441 3443 2450 3444 2451 3445 2452 3439 2455 3448 2458 3449 2463 3450 2464 3451 2465 3452 2466 3453 2467 3454 2468 3448 2471 3457 2473 3458 2487 3459 2488 3460 2489 3461 2490 3462 2491 3457 2494 3465 2497 3466 2502 3467 2503 3468 2504 3469 2505 3470 2506 3465 2509 3473 2514 3474 2519 3475 2520 3476 2521 3477 2522 3478 2524 3479 2529 3473 2533 3436 2536 3435 2539 3423 2540 3486 2541 3487 2542 3488 2543 3489 2544 3490 2545 3491 2546 3492 2547 3493 2548 3494 2549 3495 2550 3496 2551 3499 2562 3500 2564 3501 2565 3502 2566 3503 2567 3504 2568 3500 2571 3507 2573 3508 2574 3509 2575 3510 2576 3511 2577 3512 2578 3513 2580 3514 2585 3507 2589 3499 2590 3518 2591 3519 2593 3521 2594 3522 2595 3523 2596 3525 2597 3527 2600 3528 2603 3531 2604 3532 2605 3533 2606 3534 2607 3535 2608 3536 2609 3538 2610 3539 2611 3540 2612 3541 2613 3542 2614 3543 2615 3544 2616 3545 2617 3546 2618 3547 2620 3549 2621 3550 2622 3551 2625 3554 2626 3555 2627 3556 2631 3560 2633 3562 2634 3563 2636 3565 2637 3566 2640 3570 2641 3571 2644 3572 2645 3573 2646 3574 2649 3577 2652 3580 2654 3581 2655 3582 2656 3583 2657 3584 2658 3586 2661 3587 2663 3589 2668 3590 2669 3591 2670 3592 2671 3593 2675 3597 2683 0", {"rivet/language.rivet", 0, "rivet/text.rivet", 627, "rules.rivet", 770, "look.rivet", 1278, "rivet/hits.rivet", 1428, "body.rivet", 1489, "rivet/note.rivet", 1691, "rivet/prelude.rivet", 1705, "items.rivet", 1727, "hall.rivet", 2348, "sounds.rivet", 2478, "foes.rivet", 2504, "guns.rivet", 2984, "rivet/round.rivet", 3226, "waves.rivet", 3245, "hands.rivet", 3341, "melee.rivet", 3599, "main.rivet", 3710}, debug.info(1, "l") - 13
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
	rivet_set(), -- Item.kind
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
game:GetService("VRService"):GetPropertyChangedSignal("VREnabled"):Connect(function() rivet_show(rivet_shows[11]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[12]) rivet_clock = nil if not ok then error(message, 0) end end)
rivet_watch_tag("Item", "Model", "kind", rivet_shows[9])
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

local function piece(model, name: string, size: vector, at: CFrame, color: Color3, material, size_get, size_sets, at_get, at_sets)
	local _2 = Instance.new("Part")
	_2.Name = name

	local function _3()
		local size: vector = if size_get then size_get() else size
		_2.Size = size
	end

	rivet_follow_given(_2, _3, size_sets)

	local function _4()
		local at: CFrame = if at_get then at_get() else at
		_2.CFrame = at
	end

	rivet_follow_given(_2, _4, at_sets)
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

@native local function item_model(kind: number, kind_get, kind_sets)
	local model = Instance.new("Model")

	local function _5()
		local kind: number = if kind_get then kind_get() else kind
		model.Name = Kind_name(kind)
	end

	rivet_follow_given(model, _5, kind_sets)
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
		local function tall_get()
			local kind: number = if kind_get then kind_get() else kind
			return if kind == 6 then 0.9 else 0.65
		end

		local function _6()
			local tall: number = tall_get()
			return Vector3.new(0.24, tall, 0.32)
		end

		piece(model, "Body", _6(), CFrame.new(0, 0, 0), IRON, Enum.Material.Metal, _6, kind_sets)

		local function _7()
			local tall: number = tall_get()
			return CFrame.new(0, tall / 2, 0)
		end

		piece(model, "Rounds", Vector3.new(0.16, 0.08, 0.24), _7(), BRASS, Enum.Material.Metal, nil, nil, _7, kind_sets)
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
	local _8 = stage
	local _9 = _8[1]

	if _9 == "Break" then
		local wave, ends = _8[2], _8[3]
		local _10 = math.ceil(ends - (rivet_clock or workspace:GetServerTimeNow()))
		if _10 * 0 ~= 0 then rivet_whole("math.ceil") end
		return `Wave {wave} in {math.max(_10, 0)} s`
	elseif _9 == "Fight" then
		local wave = _8[2]
		return `Wave {wave}: {standing} left`
	else
		local wave = _8[2]
		return `Fell at wave {wave}`
	end
end

local function health_text()
	local fighter: {any} = Fighter.record

	if fighter.down then
		return "Down: back next wave"
	end

	local _11 = math.ceil(fighter.health)
	if _11 * 0 ~= 0 then rivet_whole("math.ceil") end
	return `{_11} health`
end

local function hand_part_(name: string, color: Color3, see_through: number, parent)
	local _12 = Instance.new("Part")
	_12.Name = name
	_12.Size = Vector3.new(0.45, 0.35, 0.7)
	_12.Color = color
	_12.Material = Enum.Material.SmoothPlastic
	_12.Transparency = see_through
	_12.Anchored = true
	_12.CanCollide = false
	_12.CanQuery = false
	_12.CanTouch = false
	_12.CastShadow = false
	_12.Parent = parent
	return _12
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
	local _13 = rivet_ticks[1]
	local _14, _15 = _13[1], _13[2]

	for _16 = #_14, 1, -1 do
		local _17 = stage_text()

		if _17 ~= _15[_16] then
			_15[_16] = _17
			_14[_16].Text = _17
		end
	end
end)

do
	local function _18()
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
						local _19 = Instance.new("UIListLayout")
						_19.Padding = UDim.new(0, 4)
						_19.Parent = frame_
					end

					do
						local _20 = Instance.new("TextLabel")

						local function _21()
							_20.Text = health_text()
						end

						rivet_follow(_20, _21, rivet_shows[5], rivet_shows[6])
						_20.Size = UDim2.new(1, 0, 0, 52)
						_20.BackgroundTransparency = 1

						local function _22()
							if Fighter.record.health > 40 then
								_20.TextColor3 = GOOD
							else
								_20.TextColor3 = HURT
							end
						end

						rivet_follow(_20, _22, rivet_shows[6])
						_20.TextScaled = true
						_20.Font = Enum.Font.BuilderSansBold
						_20.Parent = frame_
					end

					do
						local _23 = Instance.new("TextLabel")

						local function _24()
							_23.Text = ammo
						end

						rivet_follow(_23, _24, rivet_shows[4])
						_23.Size = UDim2.new(1, 0, 0, 52)
						_23.BackgroundTransparency = 1
						_23.TextColor3 = EMBER
						_23.TextScaled = true
						_23.Font = Enum.Font.BuilderSansBold
						_23.Parent = frame_
					end

					do
						local _25 = Instance.new("TextLabel")
						local _26 = rivet_tick(rivet_ticks[1], _25, nil)

						local function _27()
							local _28
							_28 = stage_text()
							local _29 = _26[1]

							if _29 ~= nil and _28 ~= rivet_ticks[1][2][_29] then
								rivet_ticks[1][2][_29] = _28
								_25.Text = _28
							end
						end

						rivet_follow(_25, _27, rivet_shows[2], rivet_shows[3])
						_25.Size = UDim2.new(1, 0, 0, 44)
						_25.BackgroundTransparency = 1
						_25.TextColor3 = LIGHT
						_25.TextScaled = true
						_25.Parent = frame_
					end

					do
						local _30 = Instance.new("TextLabel")

						local function _31()
							_30.Text = coins_text(Smith.record.coins)
						end

						rivet_follow(_30, _31, rivet_shows[8])
						_30.Size = UDim2.new(1, 0, 0, 36)
						_30.BackgroundTransparency = 1
						_30.TextColor3 = BRASS
						_30.TextScaled = true
						_30.Parent = frame_
					end

					do
						local _32 = Instance.new("TextLabel")
						_32.AutoLocalize = false
						_32.RichText = true

						local function _33()
							_32.Text = note
						end

						rivet_follow(_32, _33, rivet_shows[1])
						_32.Size = UDim2.new(1, 0, 0, 36)
						_32.BackgroundTransparency = 1
						_32.TextColor3 = LIGHT
						_32.TextScaled = true

						local function _34()
							_32.Visible = note ~= ""
						end

						rivet_follow(_32, _34, rivet_shows[1])
						_32.Parent = frame_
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

		local function _35()
			screengui.Enabled = not VRService.VREnabled
		end

		rivet_follow(screengui, _35, rivet_shows[11])

		do
			do
				local _36 = Instance.new("Frame")
				_36.Size = UDim2.new(0, 6, 0, 6)
				_36.Position = UDim2.new(0.5, -3, 0.5, -3)
				_36.BackgroundColor3 = LIGHT
				_36.BorderSizePixel = 0
				_36.Parent = screengui
			end

			do
				local _37 = Instance.new("TextLabel")
				_37.Text = "E grab or put away · Q left hand · click fire · R reload"
				_37.Size = UDim2.new(0.6, 0, 0, 24)
				_37.Position = UDim2.new(0.2, 0, 1, -32)
				_37.BackgroundTransparency = 1
				_37.TextColor3 = LIGHT
				_37.TextScaled = true

				local function _38()
					_37.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
				end

				rivet_follow(_37, _38, rivet_shows[10])
				_37.Parent = screengui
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
					local function _39()
						return rivet_Item_kind(item)
					end

					local copy = item_model(_39(), _39, { rivet_shows[9] })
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

	_18()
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
