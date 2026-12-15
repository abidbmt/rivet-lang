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
	local map, files, shift = "1 0 573 29 575 32 576 33 579 32 581 37 582 38 585 37 587 64 588 76 589 77 591 81 592 82 598 83 604 85 605 86 608 89 614 90 620 92 621 93 622 94 623 95 624 96 625 97 627 98 628 99 635 101 639 102 646 103 654 101 657 107 658 108 659 109 660 110 666 111 668 113 669 114 670 115 671 116 676 121 677 116 679 127 680 132 684 133 685 132 687 134 688 132 689 127 691 188 692 189 693 188 695 193 696 194 702 195 703 196 704 198 707 199 710 202 711 203 712 204 714 205 716 207 717 208 725 211 728 212 731 215 734 216 735 217 739 221 742 222 745 225 746 222 748 229 749 230 750 231 751 232 754 235 760 237 761 238 770 247 771 248 772 247 774 252 775 253 781 254 787 255 793 256 799 258 800 256 802 262 803 263 826 262 828 267 829 268 832 269 836 274 837 275 838 276 842 281 843 282 844 283 845 284 850 289 851 290 861 291 867 292 868 293 871 297 872 298 875 302 876 303 879 307 880 308 886 309 887 310 890 314 891 315 892 316 895 320 896 321 899 325 900 326 907 327 917 329 927 330 928 331 931 334 934 338 935 339 947 340 960 341 961 342 964 346 965 347 977 348 990 350 992 362 995 366 996 367 997 368 998 369 1010 371 1012 373 1013 374 1014 375 1015 376 1018 379 1019 381 1021 392 1026 393 1027 394 1028 395 1029 396 1033 400 1034 401 1035 402 1038 406 1039 407 1051 408 1069 409 1071 410 1078 414 1079 415 1080 416 1081 417 1082 418 1099 419 1105 420 1106 421 1107 422 1110 426 1111 427 1112 428 1113 429 1116 434 1117 435 1129 436 1135 438 1143 439 1144 440 1145 441 1146 438 1149 444 1150 445 1151 446 1153 448 1154 449 1155 450 1165 451 1166 452 1167 453 1173 461 1174 462 1176 464 1177 465 1178 466 1181 469 1182 470 1183 471 1186 474 1187 475 1189 477 1190 478 1191 479 1194 482 1195 483 1196 484 1197 485 1198 486 1199 487 1201 489 1202 490 1208 492 1216 493 1217 494 1218 495 1219 492 1222 498 1224 500 1225 501 1227 502 1231 506 1232 507 1237 514 1238 515 1244 516 1246 518 1247 519 1249 521 1250 522 1252 524 1253 525 1256 528 1262 529 1266 530 1267 531 1268 532 1269 533 1270 534 1271 535 1277 537 1278 538 1284 545 1285 546 1291 548 1293 556 1294 557 1295 558 1307 560 1308 561 1310 563 1311 564 1317 565 1327 572 1328 573 1329 574 1331 576 1332 577 1334 579 1335 580 1338 583 1339 584 1349 585 1355 586 1356 587 1357 588 1358 589 1359 590 1360 591 1361 592 1375 599 1376 600 1383 601 1389 603 1390 604 1392 606 1393 607 1395 609 1396 610 1399 613 1400 614 1403 617 1404 618 1414 619 1417 622 1426 629 1427 630 1433 632 1435 639 1436 640 1438 642 1439 643 1440 644 1441 645 1444 648 1446 650 1447 651 1448 652 1451 655 1452 657 1453 658 1459 660 1460 661 1466 663 1467 664 1468 665 1471 668 1473 670 1474 671 1476 672 1483 673 1505 674 1512 675 1534 673 1535 671 1538 679 1544 681 1545 682 1548 685 1551 688 1556 695 1557 696 1564 697 1576 699 1578 706 1579 707 1581 709 1582 710 1583 711 1584 712 1587 715 1588 716 1589 718 1591 720 1592 721 1593 722 1596 725 1597 727 1598 728 1604 729 1611 730 1613 732 1614 733 1615 734 1618 737 1624 738 1630 740 1631 741 1634 744 1635 745 1636 746 1638 747 1639 749 1642 750 1644 752 1651 755 1654 758 1655 759 1660 766 1661 767 1667 769 1669 776 1670 777 1680 779 1681 780 1683 782 1684 783 1685 784 1688 785 1689 786 1702 788 1705 789 1708 792 1718 794 1719 795 1720 796 1723 799 1725 800 1731 801 1737 803 1738 804 1740 805 1743 806 1744 807 1746 805 1749 811 1753 815 1759 823 1760 824 1767 825 1779 826 1781 828 1782 829 1783 830 1790 831 1795 836 1796 837 1798 839 1799 840 1801 842 1802 843 1805 846 1811 848 1812 849 1815 852 1816 853 1826 854 1827 855 1828 856 1829 857 1835 858 1836 859 1837 860 1839 862 1840 863 1842 865 1843 866 1846 869 1847 870 1849 871 1851 873 1858 882 1859 883 1865 884 1871 885 1873 887 1874 888 1876 890 1877 891 1878 892 1882 896 1883 897 1884 898 1886 900 1887 901 1888 902 1897 904 1898 905 1899 906 1902 909 1909 910 1910 911 1911 912 1918 916 1921 919 1927 920 1933 921 1934 922 1943 923 1944 924 1945 925 1946 926 1947 927 1953 928 1954 929 1959 946 1960 947 1967 948 1973 950 1975 959 1976 960 1982 961 1983 962 1984 963 1985 964 1986 965 1988 967 1989 968 1995 970 2003 971 2004 972 2005 970 2008 975 2009 976 2015 977 2016 978 2020 979 2024 983 2025 984 2026 985 2028 987 2029 988 2030 989 2033 992 2034 993 2042 997 2043 998 2044 999 2056 1001 2057 1002 2059 1004 2060 1005 2063 1008 2064 1009 2067 1012 2073 1013 2087 1014 2100 1015 2113 1016 2115 1018 2116 1019 2117 1020 2120 1023 2121 1024 2122 1025 2128 1033 2129 1034 2136 1035 2142 1037 2143 1038 2144 1039 2156 1041 2157 1042 2159 1044 2160 1045 2163 1048 2164 1049 2165 1050 2168 1053 2174 1054 2194 1055 2207 1056 2208 1057 2209 1058 2210 1059 2212 1061 2213 1062 2214 1063 2216 1065 2217 1066 2218 1067 2219 1068 2220 1069 2222 1070 2223 1071 2226 1074 2227 1075 2230 1078 2236 1079 2237 1080 2238 1081 2240 1083 2241 1084 2247 1086 2248 1087 2254 1088 2258 1089 2262 1093 2263 1094 2270 1103 2271 1104 2274 1105 2277 1108 2280 1110 2281 1111 2282 1112 2286 1116 2288 1123 2289 1124 2295 1126 2296 1127 2299 1130 2305 1131 2309 1142 2310 1143 2323 1145 2324 1146 2334 1148 2335 1156 2336 1157 2346 1158 2347 1159 2351 1199 2353 1696 2354 1697 2355 1706 2358 1707 2360 1708 2362 1709 2364 1710 2366 1711 2368 1712 2370 1713 2372 1714 2374 1715 2376 1716 2378 1717 2380 1718 2382 1719 2384 1720 2386 1721 2389 1724 2390 1721 2392 1728 2393 1729 2394 1730 2397 1733 2403 1734 2409 1736 2410 1737 2413 1740 2419 1742 2420 1743 2428 1745 2429 1746 2432 1749 2433 1750 2439 1757 2440 1750 2442 1762 2443 1763 2453 1764 2468 1765 2475 1766 2481 1768 2482 1769 2485 1772 2486 1773 2489 1776 2490 1777 2491 1778 2492 1779 2495 1784 2496 1785 2498 1787 2499 1788 2505 1789 2520 1791 2536 1792 2539 1795 2540 1796 2546 1797 2552 1798 2562 1799 2564 1801 2565 1802 2568 1805 2570 1807 2571 1808 2572 1809 2575 1812 2592 1814 2593 1815 2594 1816 2595 1817 2597 1819 2599 1821 2600 1822 2608 1827 2610 1837 2611 1838 2612 1839 2614 1841 2615 1842 2616 1843 2617 1844 2618 1845 2619 1846 2623 1850 2626 1846 2628 1854 2629 1855 2630 1854 2632 1875 2633 1876 2639 1878 2640 1879 2641 1880 2647 1881 2652 0", {"world.rivet", 0, "ore.rivet", 64, "mine.rivet", 122, "odd_mines.rivet", 241, "mines.rivet", 1161, "money.rivet", 1826, "main.rivet", 1871}, debug.info(1, "l") - 46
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

local function rivet_every(seconds: number, turn: () -> (), ...): () -> ()
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`, 2)
	end

	return function()
		local start, n = os.clock(), 1

		while true do
			task.wait(start + n * seconds - os.clock())
			local ok, message = pcall(turn)

			if not ok then
				task.spawn(error, message, 0)
			end

			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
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

			task.spawn(rivet_until(coroutine.create(rivet_every(seconds, rivet_thread("`every` at mines.rivet:588", function()
				drop(mine, item, parts)
			end))), item))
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

	local _63
	local it_________________________________________ = button.Parent

	if it_________________________________________ ~= nil then
		_63 = it_________________________________________.Parent
	else
		_63 = nil
	end

	local item, _64, _65 = rivet_is_Item(_63)

	if item == nil then
		return
	end

	local item_Model = _65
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

	local _66
	local it__________________________________________ = rivet_child(player, "ActiveTycoon", "ObjectValue")

	if it__________________________________________ ~= nil then
		_66 = it__________________________________________.Value
	else
		_66 = nil
	end

	local base = rivet_as_kids(_66, rivet_kids_Tycoon)

	if base == nil then
		return
	end

	local _68
	local it___________________________________________ = rivet_child(base, "Producing", "BoolValue")

	if it___________________________________________ ~= nil then
		_68 = it___________________________________________.Value
	else
		_68 = nil
	end

	local _67 = _68

	if _67 == nil then
		_67 = false
	end

	if not _67 then
		return
	end

	for _, child in base:GetChildren() do
		local item, _69, _70 = rivet_is_Item(child)

		if item == nil then
			continue
		end

		local parts = rivet_as_kids(_70, rivet_kids_Dropper, false)

		if parts == nil then
			continue
		end

		local _71
		local it____________________________________________: {any}? = mines[item.Name]

		if it____________________________________________ ~= nil then
			_71 = it____________________________________________.when
		else
			_71 = nil
		end

		local called: boolean = _71 == When_Called
		local odd: boolean = item.Name == "Dragonglass Mine" or item.Name == "Remote Octagnium Mine"

		if not (called or odd) or busy[item] ~= nil then
			continue
		end

		busy[item] = true

		task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at mines.rivet:646", function()
			local _72 = rivet_defer(function()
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

			rivet_done(_72)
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

	local _73 = math.floor(size)
	if _73 * 0 ~= 0 then rivet_whole("math.floor") end
	return `{sign}{_73}`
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
