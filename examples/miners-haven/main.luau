--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")
local HttpService = game:GetService("HttpService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_pending = setmetatable({}, { __mode = "k" })

local function rivet_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = rivet_pending[co]

	if list == nil then
		rivet_pending[co] = { f }
	else
		table.insert(list, f)
	end

	return f
end

local function rivet_done(f: () -> ())
	local list = rivet_pending[coroutine.running()]

	while true do
		local g = table.remove(list)
		g()

		if g == f then
			return
		end
	end
end

local rivet_thread, rivet_unwind

do
	local map, files, shift = "1 0 771 29 773 32 774 33 777 32 779 37 780 38 783 37 785 64 786 76 787 77 789 81 790 82 796 83 802 85 803 86 806 89 812 90 818 92 819 93 820 94 821 95 822 96 823 97 825 98 826 99 833 101 837 102 844 103 852 101 855 107 856 108 857 109 858 110 864 111 866 113 867 114 868 115 869 116 874 121 875 116 877 127 878 132 882 133 883 132 885 134 886 132 887 127 889 188 890 189 891 188 893 193 894 194 900 195 901 196 902 198 905 199 908 202 909 203 910 204 912 205 914 207 915 208 923 211 926 212 929 215 932 216 933 217 937 221 940 222 943 225 944 222 946 229 947 230 948 231 949 232 952 235 958 237 959 238 968 247 969 248 970 247 972 252 973 253 979 254 985 255 991 256 997 258 998 256 1000 262 1001 263 1024 262 1026 267 1027 268 1030 269 1034 274 1035 275 1036 276 1040 281 1041 282 1042 283 1043 284 1048 289 1049 290 1059 291 1065 292 1066 293 1069 297 1070 298 1073 302 1074 303 1077 307 1078 308 1084 309 1085 310 1088 314 1089 315 1090 316 1093 320 1094 321 1097 325 1098 326 1105 327 1115 329 1125 330 1126 331 1129 334 1132 338 1133 339 1145 340 1158 341 1159 342 1162 346 1163 347 1175 348 1188 350 1190 362 1193 366 1194 367 1195 368 1196 369 1208 371 1210 373 1211 374 1212 375 1213 376 1216 379 1217 381 1219 392 1224 393 1225 394 1226 395 1227 396 1231 400 1232 401 1233 402 1236 406 1237 407 1249 408 1267 409 1269 410 1276 414 1277 415 1278 416 1279 417 1280 418 1297 419 1303 420 1304 421 1305 422 1308 426 1309 427 1310 428 1311 429 1314 434 1315 435 1327 436 1333 438 1341 439 1342 440 1343 441 1344 438 1347 444 1348 445 1349 446 1351 448 1352 449 1353 450 1363 451 1364 452 1365 453 1371 461 1372 462 1374 464 1375 465 1376 466 1379 469 1380 470 1381 471 1384 474 1385 475 1387 477 1388 478 1389 479 1392 482 1393 483 1394 484 1395 485 1396 486 1397 487 1399 489 1400 490 1406 492 1414 493 1415 494 1416 495 1417 492 1420 498 1422 500 1423 501 1425 502 1429 506 1430 507 1435 514 1436 515 1442 516 1444 518 1445 519 1447 521 1448 522 1450 524 1451 525 1454 528 1460 529 1464 530 1465 531 1466 532 1467 533 1468 534 1469 535 1475 537 1476 538 1482 545 1483 546 1489 548 1491 556 1492 557 1493 558 1505 560 1506 561 1508 563 1509 564 1515 565 1525 572 1526 573 1527 574 1529 576 1530 577 1532 579 1533 580 1536 583 1537 584 1547 585 1553 586 1554 587 1555 588 1556 589 1557 590 1558 591 1559 592 1573 599 1574 600 1581 601 1587 603 1588 604 1590 606 1591 607 1593 609 1594 610 1597 613 1598 614 1601 617 1602 618 1612 619 1615 622 1624 629 1625 630 1631 632 1633 639 1634 640 1636 642 1637 643 1638 644 1639 645 1642 648 1644 650 1645 651 1646 652 1649 655 1650 657 1651 658 1657 660 1658 661 1664 663 1665 664 1666 665 1669 668 1671 670 1672 671 1674 672 1681 673 1703 674 1710 675 1732 673 1733 671 1736 679 1742 681 1743 682 1746 685 1749 688 1754 695 1755 696 1762 697 1774 699 1776 706 1777 707 1779 709 1780 710 1781 711 1782 712 1785 715 1786 716 1787 718 1789 720 1790 721 1791 722 1794 725 1795 727 1796 728 1802 729 1809 730 1811 732 1812 733 1813 734 1816 737 1822 738 1828 740 1829 741 1832 744 1833 745 1834 746 1836 747 1837 749 1840 750 1842 752 1849 755 1852 758 1853 759 1858 766 1859 767 1865 769 1867 776 1868 777 1878 779 1879 780 1881 782 1882 783 1883 784 1886 785 1887 786 1900 788 1903 789 1906 792 1916 794 1917 795 1918 796 1921 799 1923 800 1929 801 1935 803 1936 804 1938 805 1941 806 1942 807 1944 805 1947 811 1951 815 1957 823 1958 824 1965 825 1977 826 1979 828 1980 829 1981 830 1988 831 1993 836 1994 837 1996 839 1997 840 1999 842 2000 843 2003 846 2009 848 2010 849 2013 852 2014 853 2024 854 2025 855 2026 856 2027 857 2033 858 2034 859 2035 860 2037 862 2038 863 2040 865 2041 866 2044 869 2045 870 2047 871 2049 873 2056 882 2057 883 2063 884 2069 885 2071 887 2072 888 2074 890 2075 891 2076 892 2080 896 2081 897 2082 898 2084 900 2085 901 2086 902 2095 904 2096 905 2097 906 2100 909 2107 910 2108 911 2109 912 2116 916 2119 919 2125 920 2131 921 2132 922 2141 923 2142 924 2143 925 2144 926 2145 927 2151 928 2152 929 2157 946 2158 947 2165 948 2171 950 2173 959 2174 960 2180 961 2181 962 2182 963 2183 964 2184 965 2186 967 2187 968 2193 970 2201 971 2202 972 2203 970 2206 975 2207 976 2213 977 2214 978 2218 979 2222 983 2223 984 2224 985 2226 987 2227 988 2228 989 2231 992 2232 993 2240 997 2241 998 2242 999 2254 1001 2255 1002 2257 1004 2258 1005 2261 1008 2262 1009 2265 1012 2271 1013 2285 1014 2298 1015 2311 1016 2313 1018 2314 1019 2315 1020 2318 1023 2319 1024 2320 1025 2326 1033 2327 1034 2334 1035 2340 1037 2341 1038 2342 1039 2354 1041 2355 1042 2357 1044 2358 1045 2361 1048 2362 1049 2363 1050 2366 1053 2372 1054 2392 1055 2405 1056 2406 1057 2407 1058 2408 1059 2410 1061 2411 1062 2412 1063 2414 1065 2415 1066 2416 1067 2417 1068 2418 1069 2420 1070 2421 1071 2424 1074 2425 1075 2428 1078 2434 1079 2435 1080 2436 1081 2438 1083 2439 1084 2445 1086 2446 1087 2452 1088 2456 1089 2460 1093 2461 1094 2468 1103 2469 1104 2472 1105 2475 1108 2478 1110 2479 1111 2480 1112 2484 1116 2486 1123 2487 1124 2493 1126 2494 1127 2497 1130 2503 1131 2507 1142 2508 1143 2521 1145 2522 1146 2532 1148 2533 1156 2534 1157 2544 1158 2545 1159 2549 1168 2550 1169 2551 1170 2554 1173 2555 1174 2556 1175 2558 1177 2559 1178 2560 1179 2561 1180 2566 1221 2568 1718 2569 1719 2570 1728 2573 1729 2575 1730 2577 1731 2579 1732 2581 1733 2583 1734 2585 1735 2587 1736 2589 1737 2591 1738 2593 1739 2595 1740 2597 1741 2599 1742 2601 1743 2604 1746 2605 1743 2607 1750 2608 1751 2609 1752 2612 1755 2618 1756 2624 1758 2625 1759 2628 1762 2634 1764 2635 1765 2643 1767 2644 1768 2647 1771 2648 1772 2656 1779 2657 1772 2659 1784 2660 1785 2670 1786 2685 1787 2692 1788 2698 1790 2699 1791 2702 1794 2703 1795 2706 1798 2707 1799 2708 1800 2709 1801 2712 1806 2713 1807 2715 1809 2716 1810 2722 1811 2737 1813 2753 1814 2756 1817 2757 1818 2763 1819 2769 1820 2779 1821 2781 1823 2782 1824 2785 1827 2787 1829 2788 1830 2789 1831 2792 1834 2809 1836 2810 1837 2811 1838 2812 1839 2814 1841 2816 1843 2817 1844 2825 1849 2827 1859 2828 1860 2829 1861 2831 1863 2832 1864 2833 1865 2834 1866 2835 1867 2836 1868 2840 1872 2843 1868 2845 1876 2846 1877 2847 1876 2849 1897 2850 1898 2856 1900 2857 1901 2858 1902 2864 1903 2869 0", {"world.rivet", 0, "ore.rivet", 64, "mine.rivet", 122, "odd_mines.rivet", 241, "rivet/prelude.rivet", 1161, "mines.rivet", 1183, "money.rivet", 1848, "main.rivet", 1893}, debug.info(1, "l") - 46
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

	-- What a thread left to clean up when it stopped or `until` ended it:
	-- each `defer` it reached, last first. Their stops, as text, or nil.
	function rivet_unwind(thread: thread): string?
		local list = rivet_pending[thread]

		if list == nil then
			return nil
		end

		rivet_pending[thread] = nil
		local failed

		for i = #list, 1, -1 do
			local ok, message = xpcall(list[i], trace)

			if not ok then
				failed = if failed then `{failed}\n{message}` else message
			end
		end

		return failed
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
				local failed = rivet_unwind(coroutine.running())

				if failed then
					text ..= `\nthen, cleaning up: {failed}`
				end

				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local rivet_started = 0

local function rivet_end(thread: thread)
	local status = coroutine.status(thread)

	if status == "suspended" then
		task.cancel(thread)
		local failed = rivet_unwind(thread)

		if failed then
			task.spawn(error, `{failed}\n  in a \`defer\`, run as \`until\` ended its thread`, 0)
		end
	elseif status ~= "dead" then
		task.defer(rivet_end, thread)
	end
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

			local ending = {}

			for thread, n in bag.threads do
				table.insert(ending, { n, thread })
			end

			table.sort(ending, function(a, b)
				return a[1] > b[1]
			end)

			for _, t in ending do
				rivet_end(t[2])
			end
		end)
	end

	if type(item) == "thread" then
		rivet_started += 1
		bag.threads[item] = rivet_started
	else
		table.insert(bag.connections, item)
	end

	return item
end

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		rivet_end(item)
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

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

local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)

	if c ~= nil and c:IsA(class) then
		return c
	end

	return nil
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Storage = {"ServerStorage", "MoneyStorage", "Instance", "Currency", "BindableEvent", "AwardBadge", "BindableFunction", "AwardItem", "BindableFunction"}
local rivet_kids_Remotes = {"ReplicatedStorage", "Click", "RemoteEvent", "RemoteDrop", "RemoteEvent", "Wub", "RemoteEvent", "MOTD", "IntValue"}
local rivet_kids_Tycoon = {"Model", "Base", "Part", "Owner", "StringValue"}
local rivet_kids_Island = {"Workspace", "Tycoons", "Model", "DroppedParts", "Instance"}
local rivet_kids_Ore = {"BasePart", "Cash", "NumberValue"}
local rivet_kids_Dropper__Drop = {"BasePart"}
local rivet_kids_Dropper = {"Model", "Drop", rivet_kids_Dropper__Drop}
local rivet_kids_Miner = {"Player"}
local rivet_kids_Haunted = {"Model", "Ghost", "BasePart", "Ghosts", "Instance"}
local rivet_kids_Item = {"Model", "Hitbox", "BasePart", "Model", "Model"}

local function rivet_is_Tycoon(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Base")

	if c1 == nil or not c1:IsA("Part") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("Owner")

	if c2 == nil or not c2:IsA("StringValue") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local function rivet_is_Item(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Hitbox")

	if c1 == nil or not c1:IsA("BasePart") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("Model")

	if c2 == nil or not c2:IsA("Model") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local When_Clicked = table.freeze({"Clicked"})
local When_Called = table.freeze({"Called"})
local storage = rivet_as_kids(ServerStorage, rivet_kids_Storage, false) or error("`ServerStorage as? Storage` is nil")

local function owner_of(tycoon)
	local _1 = Players:FindFirstChild(rivet_child_sure(tycoon, "Owner").Value)
	if _1 ~= nil and not _1:IsA("Player") then _1 = nil end
	return _1
end

local function purse_of(player)
	local _2 = rivet_child_sure(storage, "MoneyStorage"):FindFirstChild(player.Name)
	if _2 ~= nil and not _2:IsA("NumberValue") then _2 = nil end
	return _2
end

local remotes = rivet_as_kids(ReplicatedStorage, rivet_kids_Remotes, false) or error("`ReplicatedStorage as? Remotes` is nil")
PhysicsService:RegisterCollisionGroup("DroppedOre")
PhysicsService:CollisionGroupSetCollidable("DroppedOre", "DroppedOre", false)

local function new_ore(item, name: string)
	local tycoon = rivet_as_kids(item.Parent, rivet_kids_Tycoon)

	if tycoon == nil then
		return nil
	end

	local producing_ = rivet_child(tycoon, "Producing", "BoolValue")

	if producing_ == nil then
		return nil
	end

	if not producing_.Value then
		return nil
	end

	local island = rivet_as_kids(workspace, rivet_kids_Island, false)

	if island == nil then
		return nil
	end

	local parent = rivet_child_sure(island, "DroppedParts"):FindFirstChild(tycoon.Name)

	if parent == nil then
		return nil
	end

	local part = Instance.new("Part")
	part.Size = Vector3.new(1, 1, 1)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Name = name
	part.CollisionGroup = "DroppedOre"

	do
		do
			local _3 = Instance.new("NumberValue")
			_3.Name = "Cash"
			_3.Value = 1
			_3.Parent = part
		end

		local folder_ = Instance.new("Folder")
		folder_.Name = "OreInfo"

		do
			do
				local _4 = Instance.new("NumberValue")
				_4.Name = "Created"
				_4.Value = os.time()
				_4.Parent = folder_
			end

			do
				local _5 = Instance.new("ObjectValue")
				_5.Name = "Origin"
				_5.Value = item
				_5.Parent = folder_
			end
		end

		folder_.Parent = part
	end

	part:AddTag("DroppedOre")
	part.Parent = parent
	local ore = rivet_as_kids(part, rivet_kids_Ore, false) or error("`part as? Ore` is nil")
	local player = owner_of(tycoon)

	if player == nil then
		return ore
	end

	ore:SetNetworkOwner(player)

	if player:FindFirstChild(`Badge{1612341794}`) == nil then
		ore:GetPropertyChangedSignal("Reflectance"):Connect(rivet_thread("`on` at ore.rivet:50", function()
			if ore.Reflectance >= 0.5 then
				rivet_child_sure(storage, "AwardBadge"):Invoke(player, 1612341794)
			end
		end))
	end

	return ore
end

@native local function Worth_roll(self: {any})
	local _6 = self[1]

	if _6 == "Fixed" then
		local worth = self[2]
		return worth
	else
		local low, high, times = self[2], self[3], self[4]
		return math.random(low, high) * times
	end
end

@native local function brick(name: string)
	return BrickColor.new(name).Color
end

@native local function drop_at(mine: {any}, item, at: CFrame)
	local ore = new_ore(item, item.Name)

	if ore == nil then
		return nil
	end

	rivet_child_sure(ore, "Cash").Value = Worth_roll(mine.worth)
	ore.Material = mine.material
	local color: Color3? = mine.color

	if color ~= nil then
		ore.Color = color
	end

	ore.Reflectance = mine.reflectance
	ore.Transparency = mine.transparency
	local mine_size: number = mine.size
	ore.Size = Vector3.new(mine_size, mine_size, mine_size)
	ore.CFrame = at - Vector3.new(0, mine.below, 0)

	for _, mark: string in mine.marks do
		do
			local _7 = Instance.new("BoolValue")
			_7.Name = mark
			_7.Value = true
			_7.Parent = ore
		end
	end

	local tag: string? = mine.tag

	if tag ~= nil then
		ore:AddTag(tag)
	end

	local lasts: number? = mine.lasts

	if lasts ~= nil then
		task.delay(lasts, rivet_thread("`after` at mine.rivet:94", function()
			ore:Destroy()
		end, true))
	end

	local then_ = mine["then"]

	if then_ ~= nil then
		then_(ore, item)
	end

	return ore
end

@native local function drop(mine: {any}, item, parts)
	for i = 1, mine.count do
		if i > 1 then
			task.wait(mine.apart)
		end

		local _8 = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

		if _8 == nil then
			continue
		end

		if not mine.quiet then
			local it = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it ~= nil then
				it:Play()
			end
		end
	end
end

local function base_of(item)
	return rivet_as_kids(item.Parent, rivet_kids_Tycoon)
end

local function ore_of_base(part, item)
	local ore = rivet_as_kids(part, rivet_kids_Ore, false)

	if ore == nil then
		return nil
	end

	local base = base_of(item)

	if base == nil then
		return nil
	end

	local island = rivet_as_kids(workspace, rivet_kids_Island, false)

	if island == nil then
		return nil
	end

	local folder = rivet_child_sure(island, "DroppedParts"):FindFirstChild(base.Name)

	if folder == nil then
		return nil
	end

	return if ore:IsDescendantOf(folder) then ore else nil
end

@native local function producing(item)
	local _10
	local it__
	local it_ = base_of(item)

	if it_ ~= nil then
		it__ = rivet_child(it_, "Producing", "BoolValue")
	else
		it__ = nil
	end

	if it__ ~= nil then
		_10 = it__.Value
	else
		_10 = nil
	end

	local _9 = _10

	if _9 == nil then
		_9 = false
	end

	return _9
end

@native local function copy_into(source, into)
	local copy = if source ~= nil then source:Clone() else nil

	if copy ~= nil then
		copy.Parent = into
	end
end

@native local function wait_while_there(ore)
	while ore.Parent ~= nil do
		task.wait(1)
	end
end

local function grow_later(ore, _)
	rivet_until(task.delay(30, rivet_thread("`after` at odd_mines.rivet:41", function()
		ore.Size *= 2
		local ore_Cash = rivet_child_sure(ore, "Cash")
		ore_Cash.Value *= 4
	end, true)), ore)
end

local function twin_at_drop2(ore, item)
	local second = rivet_child_sure(item, "Model"):FindFirstChild("Drop2")

	if second ~= nil and not second:IsA("BasePart") then
		second = nil
	end

	if second == nil then
		return
	end

	local twin = ore:Clone()

	if twin == nil then
		return
	end

	twin.CFrame = second.CFrame
	twin.Parent = ore.Parent
end

local function heavy(ore, _)
	ore.CustomPhysicalProperties = PhysicalProperties.new(8, 0.5, 0)
end

local function red_or_green(ore, _)
	ore.Color = brick(if math.random(1, 2) == 1 then "Bright red" else "Bright green")
end

local function from_orbit(ore, item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local off: vector = Vector3.new(math.random(-300, 300) / 50, math.random(50, 70), math.random(-300, 300) / 50)
	ore.CFrame = rivet_child_sure(parts, "Drop").CFrame + off
end

local function spinner(ore, item)
	ore.Size = Vector3.new(1, 0.5, 1)
	copy_into(rivet_child_sure(item, "Model"):FindFirstChild("Mesh"), ore)
end

local function thrown(ore, _)
	ore.AssemblyLinearVelocity = Vector3.new(math.random(-30, 30), math.random(-10, 10), math.random(-30, 30))
end

local function shot_burning(ore, item)
	local item_Model_ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model_, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local _11
	local it____ = item_Model_:FindFirstChild("FlamePart")

	if it____ ~= nil then
		_11 = it____:FindFirstChild("Fire")
	else
		_11 = nil
	end

	copy_into(_11, ore)
	local thump
	local it_____ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

	if it_____ ~= nil then
		thump = it_____:Clone()
	else
		thump = nil
	end

	if thump ~= nil then
		thump.Parent = ore
		thump:Play()
	end

	ore.AssemblyLinearVelocity = rivet_child_sure(parts, "Drop").CFrame.LookVector * math.random(45, 75) + Vector3.new(0, 20, 0)
end

local function by_clovers(ore, item)
	local _12 = base_of(item)

	if _12 == nil then
		return
	end

	local owner = rivet_as_kids(owner_of(_12), rivet_kids_Miner, false)

	if owner == nil then
		return
	end

	local clovers: number
	local it______ = rivet_child(owner, "Clovers", "IntValue")

	if it______ ~= nil then
		clovers = it______.Value
	else
		clovers = nil
	end

	if clovers == nil then
		clovers = 0
	end

	rivet_child_sure(ore, "Cash").Value = 2500 * (clovers * 2 + 1)
	ore.Reflectance = math.min(clovers, 100) / 200
end

local function by_crystals(ore, item)
	local _13 = base_of(item)

	if _13 == nil then
		return
	end

	local owner = rivet_as_kids(owner_of(_13), rivet_kids_Miner, false)

	if owner == nil then
		return
	end

	local crystals: number
	local it_______ = rivet_child(owner, "Crystals", "NumberValue")

	if it_______ ~= nil then
		crystals = it_______.Value
	else
		crystals = nil
	end

	if crystals == nil then
		crystals = 0
	end

	local _14 = if crystals >= 10000 then {10000, 500000000} else if crystals >= 1000 then {1000, 50000000} else if crystals >= 100 then {100, 5000000} else if crystals >= 10 then {50, 1000000} else {1, 500000}
	local low: number, high: number = _14[1], _14[2]
	rivet_child_sure(ore, "Cash").Value = math.random(low, high)
end

@native local function for_the_poor(ore, item)
	local holder = rivet_child_sure(item, "Model"):FindFirstChild("DropperScript")
	copy_into(if holder ~= nil then holder:FindFirstChild("face") else nil, ore)
	local _15 = base_of(item)

	if _15 == nil then
		return
	end

	local owner = owner_of(_15)

	if owner == nil then
		return
	end

	local purse = purse_of(owner)

	if purse == nil then
		warn("Mine could not find owner")
		rivet_child_sure(ore, "Cash").Value = 10000
		return
	end

	local money_: number = (purse or error("`purse` is nil")).Value
	local steps: {any} = {{1000, 50000, 0}, {1000000, 10000, 0}, {100000000, 100000, 0}, {100000000000, 1000000, 0}, {1000000000000000, 10000000, 0}, {100000000000000000, 25000000, 0}, {100000000000000000000, 100000000, 0.1}, {1e27, 250000000, 0.12}}

	for _, below_worth_shine in steps do
		local below: number = below_worth_shine[1]
		local worth: number = below_worth_shine[2]
		local shine: number = below_worth_shine[3]

		if money_ < below then
			rivet_child_sure(ore, "Cash").Value = worth
			ore.Reflectance = shine
			return
		end
	end

	rivet_child_sure(ore, "Cash").Value = 500000000
	ore.Reflectance = 0.2
	copy_into(if holder ~= nil then holder:FindFirstChild("Mesh") else nil, ore)
end

local function by_twitch(ore, item)
	local _16 = base_of(item)

	if _16 == nil then
		return
	end

	local owner = rivet_as_kids(owner_of(_16), rivet_kids_Miner, false)

	if owner == nil then
		return
	end

	local ore_Cash_ = rivet_child_sure(ore, "Cash")
	local _17 = ore_Cash_.Value
	local _19
	local it__________ = rivet_child(owner, "TwitchPoints", "NumberValue")

	if it__________ ~= nil then
		_19 = it__________.Value
	else
		_19 = nil
	end

	local _18 = _19

	if _18 == nil then
		_18 = 0
	end

	ore_Cash_.Value = _17 * (1 + _18 / 7)
	ore.Reflectance = math.random(0, 5) / 100

	do
		local _20 = Instance.new("PointLight")
		_20.Brightness = 0.2
		_20.Parent = ore
	end
end

local function radiant(ore, item)
	local times: number = math.random(1, 10)
	ore.Reflectance = (times - 1) * 0.1
	rivet_child_sure(ore, "Cash").Value = math.random(10, 3000) * 100 * times
	local source
	local it___________ = rivet_child_sure(item, "Model"):FindFirstChild("LightSource")

	if it___________ ~= nil then
		source = it___________:FindFirstChild("PointLight")
	else
		source = nil
	end

	if source ~= nil and not source:IsA("PointLight") then
		source = nil
	end

	if source == nil then
		return
	end

	local light = source:Clone()

	if light == nil then
		return
	end

	light.Range = 12 * times
	light.Brightness = 1.5 * times
	light.Parent = ore
end

local function wub_ore(ore, _)
	ore.Transparency = math.random(1, 5) / 10
	ore.Reflectance = (math.random(1, 20) - 1) / 20
	ore.Size = Vector3.new(1, 1.5, 1)
end

local function wub(item)
	local _21 = base_of(item)

	if _21 == nil then
		return
	end

	local owner = owner_of(_21)

	if owner == nil then
		return
	end

	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local tag = owner:FindFirstChild("Wub")

	if tag ~= nil and not tag:IsA("BoolValue") then
		tag = nil
	end

	if tag == nil then
		local _22 = Instance.new("BoolValue")
		_22.Name = "Wub"
		_22.Value = false
		_22.Parent = owner
		tag = _22
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:203", @native function()
		while true do
			task.wait(math.random(3, 6))

			if not tag.Value then
				tag.Value = true
				local it____________ = rivet_child_sure(parts, "Drop"):FindFirstChild("Wub")

				if it____________ ~= nil and not it____________:IsA("Sound") then
					it____________ = nil
				end

				if it____________ ~= nil then
					it____________:Play()
				end

				rivet_child_sure(remotes, "Wub"):FireClient(owner)
				task.wait(4)
				tag.Value = false
			end
		end
	end)), item))
end

local function present(ore, item)
	local chance: number = math.random(1, 15)

	if chance <= 7 then
		ore.Color = brick("Lime green")
		return
	end

	if chance <= 14 then
		ore.Color = brick("Really red")
		return
	end

	ore.Color = brick("Lily white")
	local folder = ore.Parent

	rivet_until(task.delay(math.random(2, 20), rivet_thread("`after` at odd_mines.rivet:236", function()
		if ore.Parent ~= folder then
			return
		end

		local at: CFrame = ore.CFrame
		ore.Anchored = true
		ore.CanCollide = false
		ore.Size = Vector3.new(3, 3, 3)
		ore.Transparency = 0.4
		ore.CFrame = at

		ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:248", function(hit)
			local gift = rivet_as_kids(hit, rivet_kids_Ore, false)

			if gift == nil then
				return
			end

			local count = gift:FindFirstChild("XMASGIFT")

			if count ~= nil and not count:IsA("IntValue") then
				count = nil
			end

			if count == nil then
				local _23 = Instance.new("IntValue")
				_23.Name = "XMASGIFT"
				_23.Value = 0
				_23.Parent = gift
				count = _23
			end

			count.Value += 1

			if count.Value <= 5 then
				local gift_Cash = rivet_child_sure(gift, "Cash")
				gift_Cash.Value *= 1.07
				gift.Reflectance += 0.03
			end
		end, true))

		task.delay(30, rivet_thread("`after` at odd_mines.rivet:265", function()
			ore:Destroy()
		end, true))
	end, true)), ore)
end

local function scorpium(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local dropped: number = 0

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:277", @native function()
		task.wait(math.random(1, 1000) / 500)

		while true do
			task.wait(if dropped >= 12598 then 0.6 else 1)

			if not producing(item) then
				continue
			end

			local ore = new_ore(item, item.Name)

			if ore == nil then
				continue
			end

			local _24 = rivet_child_sure(ore, "Cash")
			local _25 = math.floor(1000000000 * (dropped ^ 1.2 / 1000))
			if _25 * 0 ~= 0 then rivet_whole("math.floor") end
			_24.Value = _25
			ore.Material = Enum.Material.Neon
			ore.Reflectance = 0.25
			ore.Transparency = 0.7 - dropped / 21600
			ore.Color = brick("Bright orange")
			ore.CFrame = rivet_child_sure(parts, "Drop").CFrame
			local it_____________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it_____________ ~= nil then
				it_____________:Play()
			end

			if dropped <= 12600 then
				dropped += 1
			end
		end
	end)), item))
end

local function superunobtainium(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local mine: {any} = {worth = {"Between", 30000, 4500000, 1}, material = Enum.Material.Foil, color = brick("Hot pink"), reflectance = 1, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:315", @native function()
		task.wait(math.random(1, 1000) / 500)
		local _27 = base_of(item)

		if _27 == nil then
			return
		end

		local _26 = owner_of(_27)

		if _26 == nil then
			return
		end

		while true do
			task.wait(math.random(1, 10) / 5)

			if producing(item) then
				local _28 = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

				if _28 == nil then
					continue
				end

				local it______________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

				if it______________ ~= nil then
					it______________:Play()
				end
			end
		end
	end)), item))
end

local function onyx(item)
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:332", @native function()
		task.wait(math.random(1, 1000) / 500)

		while true do
			task.wait(1)

			if not producing(item) then
				continue
			end

			for _, name: string in {"Drop1", "Drop2"} do
				local at = rivet_child_sure(item, "Model"):FindFirstChild(name)

				if at ~= nil and not at:IsA("BasePart") then
					at = nil
				end

				if at == nil then
					continue
				end

				local ore = new_ore(item, item.Name)

				if ore == nil then
					continue
				end

				local size: number = math.random(60, 200) / 100
				ore.Material = Enum.Material.Foil
				ore.Color = Color3.new(0, 0, 0)
				rivet_child_sure(ore, "Cash").Value = 25000000000000 * size ^ 3
				ore.Size = Vector3.new(size, size, size)
				ore.CFrame = at.CFrame - Vector3.new(0, size, 0)
				local it_______________ = at:FindFirstChild("Thump")

				if it_______________ ~= nil and not it_______________:IsA("Sound") then
					it_______________ = nil
				end

				if it_______________ ~= nil then
					it_______________:Play()
				end
			end
		end
	end)), item))
end

local function at_each_drop(item, mine: {any}, seconds: number, also_at_drop: boolean)
	local item_Model__ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model__, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local drops = item_Model__:FindFirstChild("Drops")

	if drops == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:362", @native function()
		task.wait(math.random(1, 1000) / 500)

		while true do
			task.wait(seconds)

			if not producing(item) then
				continue
			end

			if also_at_drop then
				drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)
			end

			for _, point in drops:GetChildren() do
				local at = point

				if not at:IsA("BasePart") then
					at = nil
				end

				if at == nil then
					continue
				end

				drop_at(mine, item, at.CFrame)
			end

			local it________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it________________ ~= nil then
				it________________:Play()
			end
		end
	end)), item))
end

local function hades_fang(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local mine: {any} = {worth = {"Fixed", 10000000}, material = Enum.Material.Granite, color = brick("White"), size = 1.2, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:398", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		while true do
			if not producing(item) then
				task.wait(1)
				continue
			end

			local dropped = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

			if dropped == nil then
				task.wait(1)
				continue
			end

			local fang = dropped or error("`dropped` is nil")
			fang.CollisionGroup = "Default"
			local it_________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it_________________ ~= nil then
				it_________________:Play()
			end

			fang.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:419", @native function(hit)
				local other = ore_of_base(hit, item)

				if other == nil then
					return
				end

				for _, child in other:GetChildren() do
					if child.Name == "Cash" or child.Name == "Tracker" or child.Name == "OreInfo" then
						continue
					end

					local had = fang:FindFirstChild(child.Name)

					if had == nil then
						child.Parent = fang
					else
						local count = had

						if count ~= nil and not count:IsA("IntValue") then
							count = nil
						end

						if count ~= nil then
							local _29 = count.Value
							local _31
							local it__________________ = child

							if not it__________________:IsA("IntValue") then
								it__________________ = nil
							end

							if it__________________ ~= nil then
								_31 = it__________________.Value
							else
								_31 = nil
							end

							local _30 = _31

							if _30 == nil then
								_30 = 0
							end

							count.Value = _29 + _30
						else
							local count = had

							if count ~= nil and not count:IsA("NumberValue") then
								count = nil
							end

							if count ~= nil then
								local _32 = count.Value
								local _34
								local it___________________ = child

								if not it___________________:IsA("NumberValue") then
									it___________________ = nil
								end

								if it___________________ ~= nil then
									_34 = it___________________.Value
								else
									_34 = nil
								end

								local _33 = _34

								if _33 == nil then
									_33 = 0
								end

								count.Value = _32 + _33
							end
						end
					end
				end

				local fang_Cash = rivet_child_sure(fang, "Cash")
				local _35 = fang_Cash.Value
				local _36 = math.ceil(rivet_child_sure(other, "Cash").Value * 1.2)
				if _36 * 0 ~= 0 then rivet_whole("math.ceil") end
				fang_Cash.Value = _35 + _36

				if other.Reflectance > 0 then
					fang.Reflectance += other.Reflectance
				end

				other:Destroy()
			end, true))

			wait_while_there(fang)
		end
	end)), item))
end

local function autumn_breeze(item)
	local item_Model___ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model___, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local _37 = item_Model___:GetChildren()
	local _38 = {}
	local _39 = 0

	for _, child in _37 do
		if child.Name == "Leaf" then
			_39 += 1
			_38[_39] = child
		end
	end

	local leaves: {any} = _38
	local mine: {any} = {worth = {"Fixed", 0}, material = Enum.Material.Grass, color = brick("Deep orange"), size = 1.3, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:465", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		while #leaves > 0 do
			if not producing(item) then
				task.wait(1)
				continue
			end

			local leaf = rivet_list_remove(leaves, math.random(1, #leaves))
			leaf:Destroy()
			local dropped = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

			if dropped == nil then
				task.wait(1)
				continue
			end

			local ore = dropped or error("`dropped` is nil")
			ore.CollisionGroup = "Default"
			local it____________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it____________________ ~= nil then
				it____________________:Play()
			end

			local _40 = base_of(item)

			if _40 == nil then
				return
			end

			local owner = owner_of(_40)
			local upgraded: boolean = false

			ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:491", function(hit)
				if upgraded then
					return
				end

				local other = ore_of_base(hit, item)

				if other == nil then
					return
				end

				local breeze = other:FindFirstChild("Breeze")

				if breeze ~= nil and not breeze:IsA("IntValue") then
					breeze = nil
				end

				if ((if breeze ~= nil then breeze.Value else nil) or 0) >= 7 then
					return
				end

				upgraded = true
				rivet_child_sure(storage, "Currency"):Fire(owner, other, "+50%", Color3.new(1, 0.7, 0.3), 1, 148746016)
				local other_Cash = rivet_child_sure(other, "Cash")
				other_Cash.Value *= 1.5
				other.Reflectance += 0.1
				local had = breeze

				if had ~= nil then
					had.Value += 1
				else
					do
						local _41 = Instance.new("IntValue")
						_41.Name = "Breeze"
						_41.Parent = other
					end
				end

				ore:Destroy()
			end, true))

			wait_while_there(ore)
			task.wait(2)
		end
	end)), item))
end

@native local function boomite(item)
	local emitter = rivet_child_sure(item, "Model"):FindFirstChild("Emitt")

	if emitter == nil then
		return
	end

	local mine: {any} = {worth = {"Fixed", 5000000}, material = Enum.Material.Granite, color = brick("Deep orange"), below = 0.1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	for i = 1, 4 do
		local at = rivet_child_sure(item, "Model"):FindFirstChild(`Drop{i}`)

		if at ~= nil and not at:IsA("BasePart") then
			at = nil
		end

		if at == nil then
			continue
		end

		task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:538", @native function()
			task.wait(math.random(1, 1000) / 500)

			while true do
				if producing(item) then
					local ore = drop_at(mine, item, at.CFrame)

					if ore ~= nil then
						copy_into(emitter:FindFirstChild("Fire"), ore)
						local boom
						local it______________________ = emitter:FindFirstChild("Explode")

						if it______________________ ~= nil then
							boom = it______________________:Clone()
						else
							boom = nil
						end

						if boom ~= nil and not boom:IsA("Sound") then
							boom = nil
						end

						local sound = boom

						if sound ~= nil then
							sound.Parent = ore
						end

						local it_______________________ = at:FindFirstChild("Thump")

						if it_______________________ ~= nil and not it_______________________:IsA("Sound") then
							it_______________________ = nil
						end

						if it_______________________ ~= nil then
							it_______________________:Play()
						end

						ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:553", function(hit)
							if hit:FindFirstChild("Fuel") == nil then
								return
							end

							hit:Destroy()

							do
								local _42 = Instance.new("Explosion")
								_42.Position = ore.Position
								_42.Parent = workspace
							end

							local it________________________ = boom

							if it________________________ ~= nil then
								it________________________:Play()
							end

							if math.random(2, 9) == 7 then
								ore:Destroy()
							else
								local ore_Cash__ = rivet_child_sure(ore, "Cash")

								if ore_Cash__.Value < 1e25 then
									ore_Cash__.Value *= 10
									ore.Reflectance += 0.3
								end
							end
						end, true))

						wait_while_there(ore)
					end
				end

				task.wait(1)
			end
		end)), item))
	end
end

local function symmetrium(item, rate: number, counts_drops: boolean)
	local item_Model____ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model____, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local _43 = item_Model____:GetChildren()
	local _44 = {}
	local _45 = 0

	for _, child in _43 do
		if child:FindFirstChild("Fire") ~= nil then
			_45 += 1
			_44[_45] = child
		end
	end

	local fires: {any} = _44
	local dropped: number = 0

	@native local function burn(lit: boolean)
		for _, part in fires do
			local fire = part:FindFirstChild("Fire")

			if fire ~= nil and not fire:IsA("Fire") then
				fire = nil
			end

			if fire ~= nil then
				fire.Enabled = lit
			end
		end
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:595", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		while true do
			task.wait()

			if not producing(item) then
				continue
			end

			local ore = new_ore(item, item.Name)

			if ore == nil then
				continue
			end

			if counts_drops and dropped <= 500 then
				dropped += 1
			end

			rivet_child_sure(ore, "Cash").Value = math.random(10000000) * 1000 * (if counts_drops then dropped / 100 + 1 else 1)
			local _46
			local it_________________________ = rivet_child_sure(item, "Model"):FindFirstChild("FirePart")

			if it_________________________ ~= nil then
				_46 = it_________________________:FindFirstChild("Fire")
			else
				_46 = nil
			end

			copy_into(_46, ore)
			ore.Material = Enum.Material.Neon
			ore.Color = brick("Dark blue")
			ore.CFrame = rivet_child_sure(parts, "Drop").CFrame
			local it__________________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it__________________________ ~= nil then
				it__________________________:Play()
			end

			local folder = ore.Parent
			local grown: number = 0
			burn(true)

			while true do
				task.wait(1)

				if ore.Parent ~= folder or folder == nil then
					break
				end

				if grown < 400 then
					local ore_Cash___ = rivet_child_sure(ore, "Cash")
					ore_Cash___.Value *= rate
					grown += 1
				else
					burn(false)
				end
			end
		end
	end)), item))
end

local function symmetryte(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local base = base_of(item)

	if base == nil then
		return
	end

	local ores: {any} = {}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:646", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		for _, other in base:GetChildren() do
			if other.Name == item.Name and other ~= item then
				return
			end
		end

		while true do
			task.wait(1)
			local i: number = 1

			while i <= #ores do
				local ore = ores[i] or rivet_past_end(ores, i)
				local folder
				local it___________________________ = rivet_as_kids(workspace, rivet_kids_Island, false)

				if it___________________________ ~= nil then
					folder = rivet_child_sure(it___________________________, "DroppedParts"):FindFirstChild(base.Name)
				else
					folder = nil
				end

				if ore.Parent == nil or ore.Parent ~= folder then
					rivet_list_remove(ores, i)
					continue
				end

				local count = ore:FindFirstChild("SymCount")

				if count ~= nil and not count:IsA("IntValue") then
					count = nil
				end

				if count ~= nil then
					if count.Value < 400 then
						count.Value += 1
						local ore_Cash____ = rivet_child_sure(ore, "Cash")
						local _47 = math.ceil(ore_Cash____.Value * 1.013)
						if _47 * 0 ~= 0 then rivet_whole("math.ceil") end
						ore_Cash____.Value = _47
					end
				end

				i += 1
			end

			local ore = new_ore(item, item.Name)

			if ore == nil then
				continue
			end

			do
				local _48 = Instance.new("IntValue")
				_48.Name = "SymCount"
				_48.Parent = ore
			end

			rivet_child_sure(ore, "Cash").Value = math.random(10000000) * 5000
			local fire
			local it____________________________ = rivet_child_sure(item, "Model"):FindFirstChild("FirePart")

			if it____________________________ ~= nil then
				fire = it____________________________:FindFirstChild("Fire")
			else
				fire = nil
			end

			copy_into(fire, ore)
			copy_into(fire, ore)
			ore.Material = Enum.Material.Neon
			ore.Color = brick("Dark blue")
			local it_____________________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it_____________________________ ~= nil then
				it_____________________________:Play()
			end

			ore.CFrame = rivet_child_sure(parts, "Drop").CFrame
			table.insert(ores, ore)
		end
	end)), item))
end

local function spook_demon(item)
	local item_Model_____ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model_____, rivet_kids_Haunted, false)

	if parts == nil then
		return
	end

	local drop_ = rivet_as_kids(item_Model_____, rivet_kids_Dropper, false)

	if drop_ == nil then
		return
	end

	local mine: {any} = {worth = {"Fixed", 0}, material = Enum.Material.Neon, color = brick("Alder"), transparency = 0.6, reflectance = 0.04, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	@native local function ghost_at(position: vector)
		local ghost = rivet_child_sure(parts, "Ghost"):Clone()

		if ghost == nil then
			return
		end

		ghost.Parent = rivet_child_sure(parts, "Ghosts")
		ghost.CFrame = CFrame.new(position - Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, math.rad(math.random(0, 359)), 0)
		ghost.CanCollide = false
		ghost.Anchored = true
		local id: string = HttpService:GenerateGUID(false)

		ghost.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:726", function(hit)
			local ore = rivet_as_kids(hit, rivet_kids_Ore, false)

			if ore == nil then
				return
			end

			local count = ore:FindFirstChild("ghostCount")

			if count ~= nil and not count:IsA("IntValue") then
				count = nil
			end

			if count == nil then
				local _49 = Instance.new("IntValue")
				_49.Name = "ghostCount"
				_49.Parent = ore
				count = _49
			end

			if ore:FindFirstChild(id) == nil and count.Value <= 10 then
				do
					local _50 = Instance.new("IntValue")
					_50.Name = id
					_50.Parent = ore
				end

				count.Value += 1
				local ore_Cash_____ = rivet_child_sure(ore, "Cash")
				local _51 = math.floor(ore_Cash_____.Value * 2)
				if _51 * 0 ~= 0 then rivet_whole("math.floor") end
				ore_Cash_____.Value = _51
				ore.Reflectance += 0.01
			end
		end, true))

		rivet_tag(ghost, "Ghost")
		local count: number = 0
		local oldest = nil

		for _, one in rivet_tagged("Ghost", "BasePart") do
			count += 1
			oldest = oldest or one
		end

		if count >= 6 then
			local it______________________________ = oldest

			if it______________________________ ~= nil then
				it______________________________:Destroy()
			end
		end
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:756", @native function()
		task.wait(math.random(1, 1000) / 500)
		local _52 = base_of(item)

		if _52 == nil then
			return
		end

		local owner = rivet_as_kids(owner_of(_52), rivet_kids_Miner, false)

		if owner == nil then
			return
		end

		while true do
			task.wait(1)

			if owner.Parent == nil then
				return
			end

			if not producing(item) then
				continue
			end

			local ore = drop_at(mine, item, rivet_child_sure(drop_, "Drop").CFrame)

			if ore == nil then
				continue
			end

			local owner_Crates = rivet_child(owner, "Crates", "IntValue")
			local inferno: number
			local it________________________________ = if owner_Crates ~= nil then rivet_child(owner_Crates, "Inferno", "IntValue") else nil

			if it________________________________ ~= nil then
				inferno = it________________________________.Value
			else
				inferno = nil
			end

			if inferno == nil then
				inferno = 0
			end

			local pumpkin: number
			local it__________________________________ = if owner_Crates ~= nil then rivet_child(owner_Crates, "Pumpkin", "IntValue") else nil

			if it__________________________________ ~= nil then
				pumpkin = it__________________________________.Value
			else
				pumpkin = nil
			end

			if pumpkin == nil then
				pumpkin = 0
			end

			local rebirths: number
			local it___________________________________ = rivet_child(owner, "Rebirths", "IntValue")

			if it___________________________________ ~= nil then
				rebirths = it___________________________________.Value
			else
				rebirths = nil
			end

			if rebirths == nil then
				rebirths = 0
			end

			rivet_child_sure(ore, "Cash").Value = 100000000 * (inferno + 1) * (pumpkin + 1) * rivet_child_sure(remotes, "MOTD").Value * (rebirths + 1)

			ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:777", function(hit)
				if hit:FindFirstChild("Fuel") == nil then
					return
				end

				hit:Destroy()
				ghost_at(ore.Position)
				ore:Destroy()
			end, true))
		end
	end)), item))
end

local function spook_lord(item)
	local item_Model______ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model______, rivet_kids_Haunted, false)

	if parts == nil then
		return
	end

	local drop_ = rivet_as_kids(item_Model______, rivet_kids_Dropper, false)

	if drop_ == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:796", @native function()
		task.wait(math.random(1, 1000) / 500)
		local _53 = base_of(item)

		if _53 == nil then
			return
		end

		local owner = rivet_as_kids(owner_of(_53), rivet_kids_Miner, false)

		if owner == nil then
			return
		end

		while true do
			task.wait(1)

			if owner.Parent == nil then
				return
			end

			for i = 1, 2 do
				if not producing(item) then
					continue
				end

				local ore = new_ore(item, item.Name)

				if ore == nil then
					continue
				end

				local inferno: number
				local it_____________________________________
				local it____________________________________ = rivet_child(owner, "Crates", "IntValue")

				if it____________________________________ ~= nil then
					it_____________________________________ = rivet_child(it____________________________________, "Inferno", "IntValue")
				else
					it_____________________________________ = nil
				end

				if it_____________________________________ ~= nil then
					inferno = it_____________________________________.Value
				else
					inferno = nil
				end

				if inferno == nil then
					inferno = 0
				end

				local rebirths: number
				local it______________________________________ = rivet_child(owner, "Rebirths", "IntValue")

				if it______________________________________ ~= nil then
					rebirths = it______________________________________.Value
				else
					rebirths = nil
				end

				if rebirths == nil then
					rebirths = 0
				end

				rivet_child_sure(ore, "Cash").Value = 1000000 * (inferno + 1) * rivet_child_sure(remotes, "MOTD").Value * (rebirths + 1)
				ore.Material = Enum.Material.Neon
				ore.Transparency = 0.6
				ore.Reflectance = 0.06

				if i == 1 then
					ore.Color = brick("Alder")
					ore.CFrame = rivet_child_sure(drop_, "Drop").CFrame - Vector3.new(0, 1, 0)
				else
					ore.Color = brick("Bright red")
					ore.CFrame = rivet_child_sure(drop_, "Drop").CFrame + Vector3.new(math.random(-20, 20), math.random(-3, 10), math.random(-20, 20))
					ore.Rotation = Vector3.new(math.random(-180, 180), math.random(-180, 180), math.random(-180, 180))
					local scale: number = math.random(1, 15) / 3
					local ore_Cash______ = rivet_child_sure(ore, "Cash")
					ore_Cash______.Value *= scale
					ore.Size = Vector3.new(scale, scale, scale)
					ore.Transparency = 1 - scale / 10
				end

				if math.random(1, 100) ~= 77 then
					continue
				end

				local ghost = rivet_child_sure(parts, "Ghost"):Clone()

				if ghost == nil then
					continue
				end

				ghost.Parent = rivet_child_sure(parts, "Ghosts")
				ghost.CFrame = rivet_child_sure(parts, "Ghost").CFrame + Vector3.new(math.random(-60, 60), math.random(-12, -5), math.random(-60, 60))
				ghost.Rotation = Vector3.new(math.random(-180, 180), math.random(-180, 180), 0)

				ghost.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:842", function(hit)
					local lifted = rivet_as_kids(hit, rivet_kids_Ore, false)

					if lifted == nil then
						return
					end

					if lifted:FindFirstChild("Ghosted") == nil then
						do
							local _54 = Instance.new("BoolValue")
							_54.Name = "Ghosted"
							_54.Parent = lifted
						end

						local lifted_Cash = rivet_child_sure(lifted, "Cash")
						local _55 = math.floor(lifted_Cash.Value * 3)
						if _55 * 0 ~= 0 then rivet_whole("math.floor") end
						lifted_Cash.Value = _55
						lifted.Reflectance += 0.04
					end
				end, true))

				task.delay(math.random(30, 200), rivet_thread("`after` at odd_mines.rivet:852", function()
					ghost:Destroy()
				end, true))
			end
		end
	end)), item))
end

@native local function dragonglass(item, parts, streak: {any})
	local streak_calls: number = streak.calls

	if streak_calls <= 1000 then
		streak.calls = streak_calls + 1
	end

	local streak_calls_: number = streak.calls
	local now: number = streak_calls_

	task.delay(5, rivet_thread("`after` at odd_mines.rivet:869", function()
		if streak.calls == now then
			streak.calls = 0
		end
	end, true))

	local mine: {any} = {worth = {"Fixed", 4000000000 * streak_calls_}, material = Enum.Material.Granite, color = brick("Alder"), below = 2, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	for i = 1, 3 do
		local ore = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

		if ore == nil then
			continue
		end

		if i ~= 2 then
			ore.Reflectance = 0.2
		end

		local it_______________________________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

		if it_______________________________________ ~= nil then
			it_______________________________________:Play()
		end

		task.wait(0.1)
	end
end

@native local function octagnium(item)
	local _56 = rivet_child_sure(item, "Model"):GetChildren()
	local _57 = {}
	local _58 = 0

	for _, child in _56 do
		if child.Name == "Drop" then
			_58 += 1
			_57[_58] = child
		end
	end

	local drops: {any} = _57

	for i = 1, #drops do
		local at = drops[i] or rivet_past_end(drops, i)

		if not at:IsA("BasePart") then
			at = nil
		end

		if at == nil then
			continue
		end

		local mine: {any} = {worth = {"Fixed", 10000000000 * i * 1000}, material = Enum.Material.Neon, color = brick("Alder"), reflectance = 1.5, below = 2, when = {"Every", 2}, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}
		drop_at(mine, item, at.CFrame)
		local it________________________________________ = at:FindFirstChild("Thump")

		if it________________________________________ ~= nil and not it________________________________________:IsA("Sound") then
			it________________________________________ = nil
		end

		if it________________________________________ ~= nil then
			it________________________________________:Play()
		end

		task.wait()
		task.wait(0.15)
	end
end

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local mines: {any} = {["'Ol Faithful"] = {worth = {"Fixed", 25000000}, material = Enum.Material.CorrodedMetal, below = 1, ["then"] = grow_later, when = {"Every", 2}, start = 2, count = 1, apart = 0, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Clovium Mine"] = {worth = {"Fixed", 2500}, when = {"Every", 1}, material = Enum.Material.Cobblestone, color = brick("Bright green"), below = 1, ["then"] = by_clovers, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Copper Mine"] = {worth = {"Fixed", 20}, when = {"Every", 7}, count = 3, apart = 0.1, material = Enum.Material.Slate, color = brick("Nougat"), below = 1, start = 2, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Crucible Iron Mine"] = {worth = {"Fixed", 2}, when = {"Every", 3}, ["then"] = twin_at_drop2, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Diamond Mine"] = {worth = {"Fixed", 500}, material = Enum.Material.Foil, color = brick("Teal"), size = 0.7, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Emerald Mine"] = {worth = {"Fixed", 4000}, when = {"Every", 2.5}, material = Enum.Material.Foil, color = Color3.new(0, 1, 0.5490196078431373), size = 1.4, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Gargantium Mine"] = {worth = {"Fixed", 1e22}, when = {"Every", 0.3}, start = 0.6, material = Enum.Material.Neon, color = Color3.fromRGB(190, 104, 98), reflectance = -0.2, transparency = 0.3, size = 1.8, tag = "Gargantium", ["then"] = heavy, count = 1, apart = 0, below = 0, marks = {}, lasts = nil, quiet = false, owned = false}, ["Giftium Mine"] = {worth = {"Fixed", 5000}, when = {"Every", 1}, material = Enum.Material.Granite, below = 1, ["then"] = red_or_green, start = 2, count = 1, apart = 0, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Gold Excavator"] = {worth = {"Fixed", 250}, when = When_Clicked, material = Enum.Material.Foil, color = brick("New Yeller"), size = 2, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Incendium Mine"] = {worth = {"Between", 9000000, 90000000, 50000}, when = {"Every", 0.13}, material = Enum.Material.Neon, color = brick("Dark blue"), reflectance = 1, transparency = 0.5, quiet = true, ["then"] = shot_burning, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, owned = false}, ["Iron Excavator"] = {worth = {"Fixed", 20}, when = When_Clicked, size = 2, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Newtonium Excavator"] = {worth = {"Fixed", 45000000000000}, when = When_Clicked, material = Enum.Material.Foil, color = brick("Lime green"), reflectance = 0.4, transparency = 0.2, size = 2, start = 2, count = 1, apart = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Noobite Mine"] = {worth = {"Fixed", 10000}, color = brick("Bright yellow"), below = 1, ["then"] = for_the_poor, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Orbital Antimatter Uplink"] = {worth = {"Fixed", 100000}, color = brick("Royal purple"), transparency = 0.7, ["then"] = from_orbit, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Osmium Excavator"] = {worth = {"Fixed", 40000}, when = When_Clicked, material = Enum.Material.Pebble, color = brick("White"), size = 2, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Plutonium Excavator"] = {worth = {"Fixed", 20000}, when = When_Clicked, material = Enum.Material.Granite, color = brick("Royal purple"), size = 2, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Precursor Mine"] = {worth = {"Between", 1000000, 5000000, 1000}, material = Enum.Material.Neon, color = Color3.fromRGB(226, 155, 64), transparency = 0.2, tag = "Precursor", when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, size = 1, below = 0, marks = {}, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Radium Mine"] = {worth = {"Fixed", 0}, when = {"Every", 4}, count = 5, material = Enum.Material.Foil, color = brick("New Yeller"), transparency = 0.2, below = 1, ["then"] = radiant, owned = true, start = 2, apart = 0, reflectance = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Remote Ambrosia Mine"] = {worth = {"Fixed", 800000000}, when = When_Called, material = Enum.Material.Granite, color = brick("Bright yellow"), size = 1.4, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Diamond Mine"] = {worth = {"Fixed", 1000}, when = When_Called, material = Enum.Material.Foil, color = brick("Teal"), size = 1.2, below = 2, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Iron Mine"] = {worth = {"Fixed", 10}, when = When_Called, size = 1.4, below = 2, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Opal Mine"] = {worth = {"Fixed", 16000}, when = When_Called, material = Enum.Material.CorrodedMetal, color = brick("Alder"), size = 0.8, below = 2, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Osmium Mine"] = {worth = {"Fixed", 25000}, when = When_Called, material = Enum.Material.Pebble, color = brick("Light stone grey"), size = 1.4, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Santa's Workshop"] = {worth = {"Fixed", 550000000}, when = {"Every", 0.6}, material = Enum.Material.Fabric, reflectance = 0.1, below = 1, quiet = true, ["then"] = present, start = 2, count = 1, apart = 0, color = nil, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, owned = false}, ["Spinnerite Mine"] = {worth = {"Fixed", 500}, below = 1, ["then"] = spinner, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Spookmaster-5000"] = {worth = {"Fixed", 950000000}, when = {"Every", 0.3}, color = Color3.new(0, 0, 0), reflectance = 0.1, transparency = 0.99, below = 1, quiet = true, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, size = 1, marks = {}, tag = nil, lasts = nil, owned = false, ["then"] = nil}, ["Twitchite Mine"] = {worth = {"Between", 50000, 3000000, 200}, when = {"Every", 0.7}, material = Enum.Material.Sand, color = brick("Magenta"), below = 1, ["then"] = by_twitch, owned = true, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Unobtanium Mine"] = {worth = {"Fixed", 1}, material = Enum.Material.Foil, color = brick("Hot pink"), reflectance = 0.7, below = 1, ["then"] = by_crystals, owned = true, when = {"Every", 2}, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Wubium Mine"] = {worth = {"Between", 300000, 800000, 1000}, when = {"Every", 0.1}, count = 3, color = brick("Bright purple"), ["then"] = wub_ore, owned = true, start = 2, apart = 0, material = Enum.Material.Plastic, reflectance = 0, transparency = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Yunium Mine"] = {worth = {"Between", 50000, 5000000, 500}, when = {"Every", 1}, material = Enum.Material.Neon, transparency = 0.3, color = brick("New Yeller"), ["then"] = thrown, start = 2, count = 1, apart = 0, reflectance = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Ambrosia Mine"] = {worth = {"Fixed", 495000000}, when = {"Every", 1}, material = Enum.Material.Granite, color = brick("Bright yellow"), size = 0.7, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Atomium Mine"] = {worth = {"Between", 700000, 5000000, 5000}, when = {"Every", 0.3}, material = Enum.Material.Neon, color = brick("Electric blue"), reflectance = 0.12, transparency = 0.3, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Basic Iron Mine"] = {worth = {"Fixed", 2}, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Berezium Mine"] = {worth = {"Between", 3000, 5000, 1}, when = {"Every", 1}, material = Enum.Material.Pebble, color = brick("Bright orange"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Bismuth Mine"] = {worth = {"Fixed", 45000}, when = {"Every", 4}, material = Enum.Material.CorrodedMetal, color = brick("Toothpaste"), size = 0.8, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Breech Loader"] = {worth = {"Between", 9000000, 90000000, 10000}, when = {"Every", 0.2}, material = Enum.Material.Neon, color = brick("Bright blue"), reflectance = 0.11, transparency = 0.2, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Coal Mine"] = {worth = {"Fixed", 0}, when = {"Every", 3}, material = Enum.Material.Slate, color = brick("Black"), below = 1, marks = {"Fuel"}, lasts = 20, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, tag = nil, quiet = false, owned = false, ["then"] = nil}, ["Crystal Mine"] = {worth = {"Fixed", 35}, when = {"Every", 3}, color = brick("Hot pink"), transparency = 0.5, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Cupcakium Mine"] = {worth = {"Fixed", 20000}, when = {"Every", 1}, material = Enum.Material.Sand, color = Color3.fromRGB(255, 152, 220), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Darkmatter Mine"] = {worth = {"Fixed", 14000000}, material = Enum.Material.Foil, color = brick("Royal purple"), transparency = 0.5, size = 0.5, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Diamond Breech Loader"] = {worth = {"Fixed", 1000000000000000}, when = {"Every", 0.2}, material = Enum.Material.Foil, color = brick("Toothpaste"), reflectance = 0.9, transparency = 0, size = 1.5, start = 2, count = 1, apart = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Fire Mine"] = {worth = {"Fixed", 700}, when = {"Every", 4}, material = Enum.Material.Granite, color = Color3.fromRGB(255, 0, 0), reflectance = 0.12, below = 1, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Firecrystal Mine"] = {worth = {"Fixed", 473000}, when = {"Every", 3}, color = brick("Really red"), transparency = 0.5, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Fool's Gold Mine"] = {worth = {"Fixed", 100000}, material = Enum.Material.Foil, color = brick("New Yeller"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Frostarium Mine"] = {worth = {"Between", 1000, 5000, 1}, when = {"Every", 4}, material = Enum.Material.Granite, color = brick("Institutional white"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Gold Mine"] = {worth = {"Fixed", 75}, material = Enum.Material.Foil, color = brick("New Yeller"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Hyper MIne"] = {worth = {"Fixed", 500}, material = Enum.Material.Neon, below = 1, marks = {"Hyper"}, when = {"Every", 2}, start = 2, count = 1, apart = 0, color = nil, reflectance = 0, transparency = 0, size = 1, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Ice Mine"] = {worth = {"Fixed", 500}, when = {"Every", 3}, material = Enum.Material.Marble, color = Color3.fromRGB(0, 255, 255), reflectance = 0.07, transparency = 0.3, below = 1, start = 2, count = 1, apart = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Iron Mine-Chan"] = {worth = {"Fixed", 50000}, when = {"Every", 3}, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Lightning Mine"] = {worth = {"Fixed", 300}, when = {"Every", 1}, material = Enum.Material.Slate, color = Color3.fromRGB(255, 255, 0), reflectance = 0.06, below = 1, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Diamond Drill"] = {worth = {"Fixed", 9500000}, when = {"Every", 0.7}, start = 2, material = Enum.Material.Foil, color = brick("Toothpaste"), reflectance = -0.1, size = 4, below = 1, count = 1, apart = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Diamond Mine"] = {worth = {"Fixed", 750000}, when = {"Every", 10}, start = 6, material = Enum.Material.Foil, color = brick("Toothpaste"), reflectance = -0.07, size = 3, below = 1, count = 1, apart = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Gold Mine"] = {worth = {"Fixed", 20700}, when = {"Every", 12}, start = 6, material = Enum.Material.Foil, color = brick("New Yeller"), size = 3, below = 1, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Iron Mine"] = {worth = {"Fixed", 10000}, when = {"Every", 9}, start = 6, size = 4, below = 1, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Mithril Mine"] = {worth = {"Fixed", 75000}, material = Enum.Material.Marble, color = brick("Deep blue"), size = 0.8, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Newtonium Mine"] = {worth = {"Between", 100000, 5000000, 1000}, when = {"Every", 0.5}, material = Enum.Material.Foil, color = brick("Lime green"), reflectance = 0.12, transparency = 0.2, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Ninja Diamond Mine"] = {worth = {"Fixed", 1000}, material = Enum.Material.Foil, color = brick("Teal"), size = 0.7, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Opal Mine"] = {worth = {"Fixed", 8000}, material = Enum.Material.CorrodedMetal, color = brick("Alder"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Osmium Mine"] = {worth = {"Fixed", 15000}, when = {"Every", 3}, material = Enum.Material.Pebble, color = brick("Light stone grey"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Painite Mine"] = {worth = {"Fixed", 56000}, when = {"Every", 0.8}, material = Enum.Material.Granite, color = brick("Really red"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Platinum Mine"] = {worth = {"Fixed", 200}, material = Enum.Material.Granite, color = brick("Institutional white"), size = 1.2, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Plutonium Mine"] = {worth = {"Fixed", 5500}, material = Enum.Material.Granite, color = brick("Royal purple"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Silver Mine"] = {worth = {"Fixed", 5}, when = {"Every", 0.7}, color = brick("White"), below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Tiny Iron Mine"] = {worth = {"Fixed", 100000}, when = {"Every", 1}, start = 6, size = 12, below = 1, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Uranium Mine"] = {worth = {"Fixed", 3000}, when = {"Every", 3}, material = Enum.Material.Granite, color = brick("Lime green"), size = 1.3, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Yuge Iron Mine"] = {worth = {"Fixed", 1000}, below = 0.2, size = 0.2, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}}

local function start_odd(item)
	local coal: {any} = {worth = {"Fixed", 0}, material = Enum.Material.Slate, color = BrickColor.new("Black").Color, marks = {"Fuel"}, below = 1, lasts = 20, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, tag = nil, quiet = false, owned = false, ["then"] = nil}
	local _59 = item.Name

	if _59 == "Autumn Breeze" then
		autumn_breeze(item)
	elseif _59 == "Boomite Mine" then
		boomite(item)
	elseif _59 == "Hades' Fang" then
		hades_fang(item)
	elseif _59 == "Onyx Mine" then
		onyx(item)
	elseif _59 == "Scorpium Mine" then
		scorpium(item)
	elseif _59 == "SpookDemon-66,666" then
		spook_demon(item)
	elseif _59 == "SpookLord-95,000" then
		spook_lord(item)
	elseif _59 == "Superunobtainium Mine" then
		superunobtainium(item)
	elseif _59 == "Symcorpium Mine" then
		symmetrium(item, 1.0134, true)
	elseif _59 == "Symmetrium Mine" then
		symmetrium(item, 1.013, false)
	elseif _59 == "Symmetryte Mine" then
		symmetryte(item)
	elseif _59 == "Spitfire Iron Mine" then
		at_each_drop(item, {worth = {"Fixed", 2}, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, 2, false)
	elseif _59 == "Spooky Coal Mine" then
		at_each_drop(item, coal, 4, true)
	elseif _59 == "Triple Coal Mine" then
		at_each_drop(item, coal, 3.5, false)
	else
		return false
	end

	return true
end

local function start_mine(item)
	if start_odd(item) then
		return true
	end

	local mine: {any} = mines[item.Name]

	if mine == nil then
		return false
	end

	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return false
	end

	if item.Name == "Wubium Mine" then
		wub(item)
	end

	local _60 = mine.when
	local _61 = _60[1]

	if _61 == "Every" then
		local seconds = _60[2]

		rivet_until(task.delay(math.random() * mine.start, rivet_thread("`after` at mines.rivet:581", function()
			local _62 = rivet_as_kids(item.Parent, rivet_kids_Tycoon)

			if _62 == nil then
				return
			end

			local owner = owner_of(_62)

			if mine.owned and owner == nil then
				return
			end

			local _63 = rivet_thread("`every` at mines.rivet:588", function()
				drop(mine, item, parts)
			end)

			every(seconds, _63, rivet_life(item))
		end, true)), item)
	else
	end

	return true
end

rivet_child_sure(remotes, "Click").OnServerEvent:Connect(rivet_thread("`on` at mines.rivet:601", function(_, target)
	local button = target

	if not (typeof(button) == "Instance" and button:IsA("BasePart")) then
		button = nil
	end

	if button == nil then
		return
	end

	local _64
	local it_________________________________________ = button.Parent

	if it_________________________________________ ~= nil then
		_64 = it_________________________________________.Parent
	else
		_64 = nil
	end

	local item, _65, _66 = rivet_is_Item(_64)

	if item == nil then
		return
	end

	local item_Model = _66
	local parts = rivet_as_kids(item_Model, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local mine: {any} = mines[item.Name]

	if mine == nil then
		return
	end

	if mine.when ~= When_Clicked or button.Parent ~= item_Model or not (rivet_as_kids(item.Parent, rivet_kids_Tycoon) ~= nil) then
		return
	end

	if button.BrickColor ~= BrickColor.new("Lime green") then
		return
	end

	button.BrickColor = BrickColor.new("Really red")
	drop(mine, item, parts)
	task.wait(0.5)
	button.BrickColor = BrickColor.new("Lime green")
end))

local busy: {any} = {}
local streaks: {any} = {}

rivet_child_sure(remotes, "RemoteDrop").OnServerEvent:Connect(rivet_thread("`on` at mines.rivet:626", @native function(who)
	local player = rivet_as_kids(who, rivet_kids_Miner, false)

	if player == nil then
		return
	end

	local _67
	local it__________________________________________ = rivet_child(player, "ActiveTycoon", "ObjectValue")

	if it__________________________________________ ~= nil then
		_67 = it__________________________________________.Value
	else
		_67 = nil
	end

	local base = rivet_as_kids(_67, rivet_kids_Tycoon)

	if base == nil then
		return
	end

	local _69
	local it___________________________________________ = rivet_child(base, "Producing", "BoolValue")

	if it___________________________________________ ~= nil then
		_69 = it___________________________________________.Value
	else
		_69 = nil
	end

	local _68 = _69

	if _68 == nil then
		_68 = false
	end

	if not _68 then
		return
	end

	for _, child in base:GetChildren() do
		local item, _70, _71 = rivet_is_Item(child)

		if item == nil then
			continue
		end

		local parts = rivet_as_kids(_71, rivet_kids_Dropper, false)

		if parts == nil then
			continue
		end

		local _72
		local it____________________________________________: {any}? = mines[item.Name]

		if it____________________________________________ ~= nil then
			_72 = it____________________________________________.when
		else
			_72 = nil
		end

		local called: boolean = _72 == When_Called
		local odd: boolean = item.Name == "Dragonglass Mine" or item.Name == "Remote Octagnium Mine"

		if not (called or odd) or busy[item] ~= nil then
			continue
		end

		busy[item] = true

		task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at mines.rivet:646", function()
			local _73 = rivet_defer(function()
				busy[item] = nil
			end)

			local it______________________________________________
			local it_____________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Light")

			if it_____________________________________________ ~= nil then
				it______________________________________________ = it_____________________________________________:FindFirstChild("Sound")
			else
				it______________________________________________ = nil
			end

			if it______________________________________________ ~= nil and not it______________________________________________:IsA("Sound") then
				it______________________________________________ = nil
			end

			if it______________________________________________ ~= nil then
				it______________________________________________:Play()
			end

			if item.Name == "Dragonglass Mine" then
				local streak: {any} = streaks[item] or {calls = 0}
				streaks[item] = streak
				dragonglass(item, parts, streak)
			elseif item.Name == "Remote Octagnium Mine" then
				octagnium(item)
			else
				drop(mines[item.Name] or error("`mines[item.Name]` is nil"), item, parts)
				task.wait(0.3)
			end

			rivet_done(_73)
		end)), item))
	end
end, true))

local suffixes: {any} = {"k", "M", "B", "T", "qd", "Qn", "sx", "Sp", "O", "N", "de", "Ud", "DD", "tdD", "qdD", "QnD", "sxD", "SpD", "OcD", "NvD", "Vgn", "UVg", "DVg", "TVg", "qtV", "QnV", "SeV", "SPG", "OVG", "NVG", "TGN", "UTG", "DTG", "tsTG", "qtTG", "QnTG", "ssTG", "SpTG", "OcTG", "NoTG", "QdDR", "uQDR", "dQDR", "tQDR", "qdQDR", "QnQDR", "sxQDR", "SpQDR", "OQDDr", "NQDDr", "qQGNT", "uQGNT", "dQGNT", "tQGNT", "qdQGNT", "QnQGNT", "sxQGNT", "SpQGNT", "OQQGNT", "NQQGNT", "SXGNTL"}

@native local function short(amount: number)
	local sign: string = if amount < 0 then "-" else ""
	local size: number = math.abs(amount)

	for i = 1, #suffixes do
		if size < 10 ^ (3 * i) then
			local text: string = `{size / 10 ^ (3 * (i - 1))}`
			local figures: number = if string.sub(text, 4, 4) == "." then 3 else 4
			local suffix: string = if i > 1 then suffixes[i - 1] else ""
			return sign .. string.sub(text, 1, figures) .. suffix
		end
	end

	local _74 = math.floor(size)
	if _74 * 0 ~= 0 then rivet_whole("math.floor") end
	return `{sign}{_74}`
end

local function money(amount: number)
	return if amount < 0 then "(-$" .. short(math.abs(amount)) .. ")" else "$" .. short(amount)
end

task.spawn(rivet_thread("`spawn` at main.rivet:4", @native function()
	local island = rivet_wait_kids(workspace, nil, rivet_kids_Island, "main.rivet:5")

	if island == nil then
		return
	end

	for _, tycoon in rivet_child_sure(island, "Tycoons"):GetChildren() do
		tycoon.ChildAdded:Connect(rivet_thread("`on` at main.rivet:8", function(child)
			local item = rivet_as_kids(child, rivet_kids_Item)

			if item == nil then
				return
			end

			start_mine(item)
		end, true))
	end
end))

return {
	["world"] = {
		owner_of = owner_of,
		purse_of = purse_of,
	},
	["ore"] = {
		new_ore = new_ore,
	},
	["mine"] = {
		brick = brick,
		drop_at = drop_at,
		drop = drop,
		Worth = {
			roll = Worth_roll,
		},
	},
	["odd_mines"] = {
		grow_later = grow_later,
		twin_at_drop2 = twin_at_drop2,
		heavy = heavy,
		red_or_green = red_or_green,
		from_orbit = from_orbit,
		spinner = spinner,
		thrown = thrown,
		shot_burning = shot_burning,
		by_clovers = by_clovers,
		by_crystals = by_crystals,
		for_the_poor = for_the_poor,
		by_twitch = by_twitch,
		radiant = radiant,
		wub_ore = wub_ore,
		wub = wub,
		present = present,
		scorpium = scorpium,
		superunobtainium = superunobtainium,
		onyx = onyx,
		at_each_drop = at_each_drop,
		hades_fang = hades_fang,
		autumn_breeze = autumn_breeze,
		boomite = boomite,
		symmetrium = symmetrium,
		symmetryte = symmetryte,
		spook_demon = spook_demon,
		spook_lord = spook_lord,
		dragonglass = dragonglass,
		octagnium = octagnium,
	},
	["mines"] = {
		start_mine = start_mine,
	},
	["money"] = {
		short = short,
		money = money,
	},
}
