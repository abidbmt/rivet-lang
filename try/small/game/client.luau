return function(rivet_s) local rivet_require = rivet_s.rivet_require local game, Instance, workspace, task, os, typeof, type, print, warn, debug, tick, time, Vector3, Vector2, CFrame, Color3, BrickColor, UDim, UDim2, Enum, NumberRange, NumberSequence, NumberSequenceKeypoint, ColorSequence, ColorSequenceKeypoint, TweenInfo, PhysicalProperties, Rect, User, DateTime, InstanceHandle, Random, require, Ray, RaycastParams, OverlapParams, Region3, Region3int16, Vector3int16, Vector2int16, Axes, Faces, Font, Content, SharedTable, CatalogSearchParams, Path2DControlPoint, FloatCurveKey, RotationCurveKey, ValueCurveKey, getfenv, setfenv, settings, UserSettings, stats, wait, delay, spawn, elapsedTime, version, PathWaypoint, DockWidgetPluginGuiInfo, SecurityCapabilities, PluginDrag, CellId, AdReward, printidentity, PluginManager, ypcall, ElapsedTime, Stats, Version, Wait, Delay, Spawn, Game, Workspace, utf8, _G, shared, pcall, xpcall, getmetatable, coroutine, math = rivet_s.game, rivet_s.Instance, rivet_s.workspace, rivet_s.task, rivet_s.os, rivet_s.typeof, rivet_s.type, rivet_s.print, rivet_s.warn, rivet_s.debug, rivet_s.tick, rivet_s.time, rivet_s.Vector3, rivet_s.Vector2, rivet_s.CFrame, rivet_s.Color3, rivet_s.BrickColor, rivet_s.UDim, rivet_s.UDim2, rivet_s.Enum, rivet_s.NumberRange, rivet_s.NumberSequence, rivet_s.NumberSequenceKeypoint, rivet_s.ColorSequence, rivet_s.ColorSequenceKeypoint, rivet_s.TweenInfo, rivet_s.PhysicalProperties, rivet_s.Rect, rivet_s.User, rivet_s.DateTime, rivet_s.InstanceHandle, rivet_s.Random, rivet_s.require, rivet_s.Ray, rivet_s.RaycastParams, rivet_s.OverlapParams, rivet_s.Region3, rivet_s.Region3int16, rivet_s.Vector3int16, rivet_s.Vector2int16, rivet_s.Axes, rivet_s.Faces, rivet_s.Font, rivet_s.Content, rivet_s.SharedTable, rivet_s.CatalogSearchParams, rivet_s.Path2DControlPoint, rivet_s.FloatCurveKey, rivet_s.RotationCurveKey, rivet_s.ValueCurveKey, rivet_s.getfenv, rivet_s.setfenv, rivet_s.settings, rivet_s.UserSettings, rivet_s.stats, rivet_s.wait, rivet_s.delay, rivet_s.spawn, rivet_s.elapsedTime, rivet_s.version, rivet_s.PathWaypoint, rivet_s.DockWidgetPluginGuiInfo, rivet_s.SecurityCapabilities, rivet_s.PluginDrag, rivet_s.CellId, rivet_s.AdReward, rivet_s.printidentity, rivet_s.PluginManager, rivet_s.ypcall, rivet_s.ElapsedTime, rivet_s.Stats, rivet_s.Version, rivet_s.Wait, rivet_s.Delay, rivet_s.Spawn, rivet_s.Game, rivet_s.Workspace, rivet_s.utf8, rivet_s._G, rivet_s.shared, rivet_s.pcall, rivet_s.xpcall, rivet_s.getmetatable, rivet_s.coroutine, rivet_s.math return (function() --!nocheck
--!nolint
--!optimize 1
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i + 0} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1076 11 1077 12 1078 13 1081 16 1082 17 1083 18 1085 20 1086 21 1087 22 1088 23 1093 75 1094 76 1096 84 1097 85 1103 86 1104 85 1106 94 1107 95 1108 94 1110 204 1111 212 1112 213 1113 212 1114 214 1115 212 1116 215 1117 212 1118 216 1119 212 1120 204 1123 222 1124 223 1125 222 1126 224 1127 222 1128 225 1129 222 1130 226 1131 222 1132 204 1134 341 1135 353 1136 341 1139 357 1143 362 1144 363 1145 364 1148 367 1149 368 1150 367 1152 373 1153 374 1154 375 1157 378 1158 379 1159 380 1160 381 1162 383 1163 384 1166 387 1167 384 1169 391 1170 392 1171 393 1172 394 1173 393 1175 397 1176 407 1182 408 1183 407 1185 413 1186 414 1187 415 1188 416 1189 417 1190 418 1192 420 1193 421 1194 422 1197 423 1198 424 1201 427 1202 428 1204 430 1205 431 1206 432 1211 437 1216 438 1217 439 1221 443 1222 444 1223 443 1224 446 1225 443 1226 439 1228 467 1229 468 1230 469 1231 470 1232 471 1233 472 1234 473 1236 475 1237 476 1247 479 1248 480 1255 481 1260 482 1267 484 1268 485 1271 488 1272 489 1273 490 1276 493 1277 494 1280 495 1283 496 1285 498 1288 499 1289 500 1290 501 1291 502 1292 503 1293 504 1294 505 1297 508 1298 505 1300 516 1301 519 1303 521 1304 522 1307 527 1308 528 1309 529 1311 531 1312 532 1315 536 1316 537 1317 538 1319 540 1320 541 1326 542 1327 543 1328 544 1333 546 1334 547 1339 548 1340 547 1341 549 1342 547 1343 550 1344 547 1349 554 1350 555 1353 558 1355 560 1356 561 1360 565 1361 561 1363 569 1364 570 1365 571 1367 573 1368 574 1371 577 1372 578 1373 579 1375 581 1376 582 1377 583 1378 584 1382 588 1383 584 1385 598 1387 601 1388 602 1390 604 1391 605 1394 608 1395 610 1398 611 1399 612 1402 615 1405 618 1406 619 1407 618 1409 623 1410 624 1416 625 1417 624 1419 629 1420 630 1421 631 1422 630 1424 635 1425 636 1427 638 1428 639 1431 640 1435 644 1436 640 1438 648 1439 649 1441 651 1442 652 1445 655 1446 652 1448 658 1449 659 1450 658 1452 663 1453 664 1460 663 1462 667 1463 668 1464 667 1466 681 1467 682 1468 683 1470 685 1471 686 1472 687 1474 689 1475 690 1478 693 1480 695 1481 696 1483 698 1484 699 1486 701 1490 705 1491 706 1494 709 1500 710 1501 709 1503 713 1504 714 1505 718 1506 719 1507 720 1508 723 1509 725 1514 727 1515 728 1516 729 1517 731 1520 738 1521 731 1523 742 1524 743 1525 744 1528 747 1529 748 1533 752 1534 753 1535 752 1537 757 1538 758 1539 762 1540 763 1541 764 1542 765 1543 766 1544 767 1545 769 1549 770 1550 771 1552 772 1557 771 1559 769 1560 775 1564 776 1565 775 1567 780 1568 781 1569 782 1571 784 1572 785 1575 788 1576 789 1577 790 1579 793 1583 794 1584 795 1588 799 1590 801 1591 802 1594 805 1595 802 1597 812 1598 829 1599 812 1602 834 1603 835 1604 836 1606 837 1609 859 1611 860 1613 863 1615 865 1618 866 1623 867 1625 868 1626 869 1627 870 1628 871 1629 872 1630 875 1631 876 1632 879 1633 882 1634 883 1635 886 1636 888 1637 891 1638 894 1639 897 1641 900 1642 901 1651 900 1653 904 1654 905 1655 906 1657 907 1658 908 1661 911 1664 912 1666 913 1671 917 1675 918 1676 919 1677 920 1678 921 1679 922 1680 921 1682 925 1683 926 1684 928 1687 929 1690 932 1693 933 1694 934 1695 933 1697 938 1698 939 1699 940 1700 939 1702 945 1703 946 1706 951 1707 952 1710 956 1711 957 1713 960 1714 961 1718 965 1719 966 1723 970 1724 971 1725 970 1727 975 1728 976 1729 975 1731 980 1732 981 1733 982 1737 988 1738 989 1739 990 1743 996 1745 998 1746 999 1747 998 1749 1003 1751 1006 1752 1007 1755 1006 1757 1010 1758 1011 1759 1012 1760 1015 1763 1019 1764 1020 1766 1022 1767 1023 1773 1025 1774 1026 1778 1030 1779 1026 1781 1036 1782 1037 1783 1038 1784 1039 1785 1040 1786 1041 1788 1043 1789 1044 1793 1045 1796 1046 1799 1049 1801 1051 1802 1052 1803 1053 1806 1056 1807 1057 1811 1061 1812 1057 1814 1065 1816 1069 1817 1070 1818 1071 1819 1072 1820 1074 1823 1075 1825 1077 1826 1078 1827 1079 1831 1083 1837 1084 1844 1086 1847 1087 1848 1088 1852 1092 1853 1093 1854 1094 1855 1095 1858 1098 1859 1099 1865 1101 1866 1102 1867 1103 1870 1106 1872 1108 1873 1109 1874 1110 1875 1111 1876 1112 1877 1113 1878 1114 1879 1115 1883 1119 1885 1123 1886 1124 1889 1127 1890 1128 1891 1127 1893 1131 1894 1132 1895 1131 1897 1135 1898 1136 1901 1137 1905 1141 1906 1142 1907 1143 1908 1144 1909 1145 1910 1147 1913 1148 1915 1150 1916 1151 1919 1154 1921 1156 1922 1157 1925 1160 1926 1161 1928 1163 1929 1164 1933 1168 1934 1169 1936 1171 1937 1172 1940 1175 1941 1176 1943 1179 1944 1180 1946 1182 1950 1188 1951 1190 1971 1191 1972 1192 1975 1197 1976 1198 1977 1199 1978 1200 1979 1201 1980 1203 1984 1204 1985 1205 1988 1208 1991 1209 1992 1210 1993 1211 1998 1217 1999 1218 2002 1219 2004 1221 2007 1222 2010 1225 2011 1226 2012 1227 2016 1231 2019 1232 2023 1238 2024 1239 2025 1240 2026 1241 2027 1242 2028 1243 2029 1245 2032 1246 2033 1247 2034 1248 2037 1251 2038 1252 2039 1251 2041 1258 2042 1259 2045 1260 2057 1262 2058 1263 2060 1265 2064 1266 2065 1267 2068 1270 2069 1271 2070 1272 2071 1273 2072 1274 2074 1276 2075 1277 2078 1278 2085 1279 2088 1282 2092 1286 2096 1291 2097 1292 2098 1293 2100 1294 2104 1296 2109 1297 2112 1298 2114 1299 2118 1298 2125 1302 2126 1303 2127 1304 2133 1306 2136 1307 2137 1308 2143 1315 2144 1316 2147 1318 2148 1319 2151 1322 2153 1324 2154 1325 2157 1328 2158 1329 2160 1328 2162 1332 2163 1333 2164 1334 2165 1335 2167 1338 2168 1339 2170 1341 2171 1342 2174 1343 2181 1345 2182 1346 2187 1351 2188 1352 2200 1353 2202 1354 2203 1355 2204 1357 2207 1358 2210 1362 2211 1363 2220 1364 2223 1367 2224 1368 2225 1369 2226 1370 2228 1372 2229 1373 2232 1376 2233 1377 2234 1379 2235 1380 2237 1383 2238 1384 2239 1385 2240 1386 2241 1387 2242 1388 2244 1389 2245 1391 2248 1392 2249 1393 2252 1396 2253 1397 2254 1398 2255 1399 2256 1400 2257 1401 2260 1404 2261 1405 2262 1404 2264 1409 2265 1410 2266 1411 2267 1410 2269 1414 2270 1415 2271 1416 2275 1418 2276 1419 2277 1420 2280 1423 2281 1424 2284 1427 2285 1424 2287 1431 2288 1432 2290 1434 2291 1435 2292 1436 2295 1439 2298 1442 2301 1443 2302 1444 2304 1446 2305 1447 2306 1448 2311 1454 2312 1455 2313 1454 2315 1458 2316 1459 2317 1458 2319 1463 2320 1464 2321 1465 2324 1468 2325 1465 2327 1471 2328 1472 2329 1471 2331 1475 2332 1476 2339 1477 2341 1479 2342 1480 2343 1481 2345 1482 2348 1485 2351 1486 2354 1489 2355 1490 2356 1491 2359 1494 2360 1495 2361 1496 2364 1499 2366 1502 2367 1503 2368 1504 2371 1507 2374 1508 2385 1513 2386 1514 2389 1515 2392 1518 2393 1515 2395 1521 2396 1522 2397 1523 2399 1525 2400 1526 2401 1527 2407 1528 2410 1533 2411 1534 2414 1535 2417 1538 2418 1539 2421 1542 2422 1543 2424 1545 2425 1546 2426 1547 2427 1548 2430 1552 2436 1553 2437 1554 2439 1556 2440 1557 2443 1560 2444 1561 2445 1562 2447 1564 2448 1565 2451 1568 2454 1572 2457 1573 2458 1574 2459 1575 2460 1576 2461 1577 2462 1578 2463 1577 2465 1581 2467 1582 2471 1583 2473 1584 2474 1585 2476 1587 2477 1588 2480 1591 2481 1592 2482 1593 2483 1594 2484 1595 2485 1596 2487 1598 2488 1599 2491 1602 2492 1603 2495 1606 2496 1607 2497 1611 2498 1612 2499 1613 2501 1615 2502 1616 2511 1618 2524 1619 2527 1622 2528 1623 2530 1625 2531 1626 2532 1627 2534 1629 2537 1632 2539 1633 2540 1634 2543 1637 2544 1638 2547 1641 2548 1642 2549 1641 2551 1632 2575 1645 2576 1647 2579 1648 2580 1649 2583 1652 2584 1653 2586 1655 2587 1656 2588 1657 2589 1658 2590 1659 2591 1660 2594 1663 2595 1664 2598 1667 2599 1668 2602 1671 2628 1674 2629 1675 2632 1674 2638 1681 2639 1682 2640 1681 2642 1722 2644 1723 2645 1724 2651 1725 2653 1727 2657 1728 2670 1727 2671 1731 2676 1732 2682 1734 2683 1735 2686 1738 2687 1739 2690 1742 2691 1743 2694 1746 2695 1747 2697 1748 2698 1749 2701 1752 2702 1753 2710 0", {"rivet/prelude.rivet", 0, "watched.rivet", 26, "rivet/laws.rivet", 34, "rivet/sound.rivet", 126, "main.rivet", 1683}, debug.info(1, "l") - 16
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
			local s, l, name, f = debug.info(level, "slnf")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at

				-- Luau wrote a small function into the one that calls it when
				-- the line comes before the function named.
				local how = if l < debug.info(f, "l") then "called in" else "in"
				table.insert(out, if name ~= "" then `  at {at}, {how} {name}` else `  at {at}`)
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

		-- What Roblox itself refuses comes without a place.
		if first and not string.find(text, "^%S+:%d+: ") then
			text = `{first}: {text}`
		end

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

	-- When each was last told of, and how long it had run. Told of again half a minute later, or at once
	-- when it runs twice as long: one of 5 ms would hide one of 80.
	local slow, longest = {}, {}
	local begin, finish = debug.profilebegin, debug.profileend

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

				if took > 0.004 and (t - (slow[started] or -1000) >= 30 or took > 2 * longest[started]) then
					slow[started], longest[started] = t, took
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i + 0} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local function rivet_taken(word: string, ...): never
	error(`\`{word}\`'s function took items out of the list that \`{word}\` goes over`, 2)
end

local function rivet_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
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

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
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

local function rivet_show_each(set: RivetSet, item: any?, field: any?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: any?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: any?, ...: RivetSet)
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

	-- What it made goes, with what the blocks inside it made since.
	local function clear(made: { Instance }, inner: { any })
		for _, stop in inner do
			stop()
		end

		table.clear(inner)

		for _, child in made do
			child:Destroy()
		end

		table.clear(made)
	end

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = rivet_scope
		rivet_scope = inner
		local ok, err = pcall(body)
		rivet_scope = outer

		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end

		if not ok then
			error(err, 0)
		end
	end

	local function show()
		clear(made, inner)
		run()
	end

	local function stop()
		rivet_leave(sets, show)
		clear(made, inner)
	end

	rivet_join(sets, show)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, owner)
end

local rivet_shows = {
	rivet_set(), -- wanted
	rivet_set(), -- held_back
}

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

local rivet_touch_place: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding, context: InputContext)
	local place = rivet_touch_place

	if place == nil then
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

		-- At the right, above Roblox's jump button: three high, the first
		-- nearest the thumb, then the next column to the left.
		place = Instance.new("Frame")
		place.Name = "Buttons"
		place.AnchorPoint = Vector2.new(1, 1)
		place.Position = UDim2.new(1, -16, 0.6, 0)
		place.Size = UDim2.new(0.6, 0, 0.6, 0)
		place.SizeConstraint = Enum.SizeConstraint.RelativeYY
		place.BackgroundTransparency = 1
		local most = Instance.new("UISizeConstraint")
		most.MaxSize = Vector2.new(230, 230)
		most.Parent = place
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.new(0.31, 0, 0.31, 0)
		grid.CellPadding = UDim2.new(0.035, 0, 0.035, 0)
		grid.FillDirection = Enum.FillDirection.Vertical
		grid.FillDirectionMaxCells = 3
		grid.StartCorner = Enum.StartCorner.BottomRight
		grid.VerticalAlignment = Enum.VerticalAlignment.Bottom
		grid.HorizontalAlignment = Enum.HorizontalAlignment.Right
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = place
		place.Parent = screen
		screen.Parent = gui
		rivet_touch_place = place
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = #place:GetChildren()
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Visible = context.Enabled
	button.Parent = place

	binding.UIButton = button

	-- A game's keys turned off take their buttons along.
	context:GetPropertyChangedSignal("Enabled"):Connect(function()
		button.Visible = context.Enabled
	end)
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
			task.spawn(rivet_touch_button, a[4], binding, context)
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

local input_Keys, input_Keys_actions = rivet_input("Keys", {
	{ "jump", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, nil },
	{ "back", "Bool", { { KeyCode = Enum.KeyCode.S }, { KeyCode = Enum.KeyCode.ButtonB } }, nil },
	{ "write", "Bool", { { KeyCode = Enum.KeyCode.T }, { KeyCode = Enum.KeyCode.ButtonY } }, nil },
})

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil and item.of ~= nil then
		-- A model that has only begun to reach a player would be copied in
		-- part. A server that runs one task never counts as loaded.
		if game:GetService("RunService"):IsClient() and not game:IsLoaded() then
			game.Loaded:Wait()
		end

		local all = game:GetService("ReplicatedStorage"):WaitForChild("Rivet")
		t = all:WaitForChild(item.of):WaitForChild(item.name)
		item.template = t
	elseif t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local asset_Sounds = {
	jump = { name = "jump", class = "Sound", id = "rbxasset://sounds/action_jump.mp3", props = {} },
	hum = { name = "hum", class = "Sound", id = "rbxassetid://100000001", props = {} },
}

local ear_place, hear_one, start, volume_of, gives_of, left_of

local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:16", function()
		local start_: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start_ + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start_) // seconds + 1)
		end
	end)), life))
end

local usual: {any} = {9.81, 1}
local held = nil

local function laws()
	local of = held

	if of == nil then
		return usual
	end

	return of()
end

local function pace()
	return math.clamp(laws()[2], 0.001, 4)
end

local function Says_weight(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 30
	elseif self == 2 then
		return 70
	else
		return 200
	end
end

local function Says_yields(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 0.6
	elseif self == 2 then
		return 0
	else
		return 0
	end
end

local function game_RivetCue_rings(self: {any})
	return self[2] and self[1][6] == 0
end

local function game_RivetCue_weight(self: {any})
	local self_heard: {any} = self[1]
	return Says_weight(self_heard[6]) + 20 * math.log10(math.max(self_heard[4], 0.0001))
end

local function after_metres(far: number, near: number, carries: number, falls: number)
	if far >= carries then
		return 0
	end

	local left: number = math.clamp((carries - far) / (carries * 0.30000000000000004), 0, 1)
	return 10 ^ (-falls / 20 * math.log(math.max(far / near, 1), 2)) * left
end

local function crack_from(ear: vector, gun: vector, way: vector, flies: number, bullet: number)
	if bullet <= 340.3 then
		return nil
	end

	local to: vector = (ear - gun) / 3.571428571428571
	local along: number = vector.dot(to, way)
	local passes_: number = vector.magnitude(to - way * along)
	local far: number = along - passes_ / math.sqrt((bullet / 340.3) ^ 2 - 1)

	if far <= 0 or far > flies then
		return nil
	end

	return gun + way * (far * 3.571428571428571), passes_
end

local function layers(far: number)
	local near: number = math.clamp((40 - far) / 18, 0, 1)
	local distant: number = math.clamp((far - 130) / 90, 0, 1)
	return math.sqrt(near), math.sqrt((1 - near) * (1 - distant)), math.sqrt(distant)
end

local function game_RivetSlot_weight(self: {any}, now: number)
	local cue: {any} = self[1]

	if cue == nil then
		return -math.huge
	end

	return game_RivetCue_weight(cue) - math.max(now - self[2] - 0.15, 0) * 25
end

local function slot_for(slots: {any}, most: number, cue: {any}, now: number)
	local playing: number = 0
	local least: number = math.huge
	local gives: number = 1
	local soonest: number = math.huge
	local free: number? = nil

	for i: number, slot: {any} in slots do
		if slot[4] or now >= slot[3] then
			local slot_ends: number = slot[3]

			if slot_ends < soonest then
				soonest = slot_ends
				free = i
			end
		else
			playing += 1
			local weight: number = game_RivetSlot_weight(slot, now)

			if weight < least then
				least = weight
				gives = i
			end
		end
	end

	local _1: number? = free

	if _1 ~= nil then
		local free: number? = _1

		if playing < most then
			return free, nil
		end
	end

	if least < game_RivetCue_weight(cue) then
		return free or gives, gives
	else
		return nil
	end
end

local FRONT_MIDDLE: {any} = {-4.48, 0, 2095, 3.13, 7697, 1.925, -14}
local FRONT_NEAR: {any} = {-2.49, 0, 2252, 4.62, 7827, 2.461, -12.29}
local FRONT_FAR: {any} = {-6.29, 0.000305, 3829, -3.56, 7713, 2.387, -14}
local SIDE_NEAR: {any} = {-3.97, 0, 6372, 6.62, 747, 0.6, 4.92}
local SIDE_FAR: {any} = {-8.28, 0.000707, 4709, -12.84, 508, 0.6, 3.73}
local BACK_NEAR: {any} = {-2.52, 0, 11982, 5.36, 7737, 1.407, -14}
local BACK_FAR: {any} = {-6.5, 0.000269, 3918, -7.37, 1064, 2.223, -2.62}

local function wire(from, to, out: string, into: string)
	do
		local _2 = Instance.new("Wire")
		_2.SourceInstance = from
		_2.TargetInstance = to
		_2.SourceName = out
		_2.TargetName = into
		_2.Parent = to
	end
end

local function lay(way: {any}, from, pins: {any}, head, ear: string)
	local echo = Instance.new("AudioEcho")
	echo.DryLevel = -80
	echo.WetLevel = way[1]
	echo.Feedback = 0
	echo.RampTime = 0
	echo.DelayTime = 0.001 + way[2]
	echo.Parent = head
	local shelf = Instance.new("AudioFilter")
	shelf.FilterType = Enum.AudioFilterType.HighShelf
	shelf.Frequency = way[3]
	shelf.Gain = way[4]
	shelf.Parent = head
	local peak = Instance.new("AudioFilter")
	peak.FilterType = Enum.AudioFilterType.Peak
	peak.Frequency = way[5]
	peak.Q = way[6]
	peak.Gain = way[7]
	peak.Parent = head

	for _, pin: string in pins do
		wire(from, echo, pin, "Input")
	end

	wire(echo, shelf, "Output", "Input")
	wire(shelf, peak, "Output", "Input")
	wire(peak, head, "Output", ear)
end

local function head_of(listener)
	local head = Instance.new("AudioChannelMixer")
	head.Layout = Enum.AudioChannelLayout.Stereo
	head.Parent = SoundService
	local around = Instance.new("AudioChannelSplitter")
	around.Layout = Enum.AudioChannelLayout.Surround_7_1_4
	around.Parent = SoundService
	wire(listener, around, "Output", "Input")

	for _, near_far in {{"Left", "Right"}, {"Right", "Left"}} do
		local near: string = near_far[1]
		local far: string = near_far[2]
		lay(FRONT_MIDDLE, around, {"Center"}, head, near)
		lay(FRONT_NEAR, around, {near, "Top" .. near}, head, near)
		lay(FRONT_FAR, around, {near, "Top" .. near}, head, far)
		lay(SIDE_NEAR, around, {"Surround" .. near}, head, near)
		lay(SIDE_FAR, around, {"Surround" .. near}, head, far)
		lay(BACK_NEAR, around, {"Back" .. near, "TopBack" .. near}, head, near)
		lay(BACK_FAR, around, {"Back" .. near, "TopBack" .. near}, head, far)
	end

	return head
end

local shut: number = 0
local solid: RaycastParams = RaycastParams.new()

do
	solid.RespectCanCollide = true
end

local function walls_on(from: vector, to: vector)
	local way: vector = to - from
	local far: number = vector.magnitude(way)

	if far <= 1.0714285714285714 then
		return 0
	end

	local to: vector = to - way / far * 1.0714285714285714
	local at: vector = from
	local walls: number = 0

	for _ = 1, 8 do
		local hit: RaycastResult = workspace:Raycast(at, to - at, solid)

		if hit == nil then
			break
		end

		local part = hit.Instance
		local size: vector = part.Size
		local size_X: number = size.X
		local size_Y: number = size.Y
		local size_Z: number = size.Z
		local big: boolean = math.max(size_X, size_Y, size_Z) > 5.714285714285714 and size_X + size_Y + size_Z - math.max(size_X, size_Y, size_Z) - math.min(size_X, size_Y, size_Z) > 5.714285714285714

		if part.Anchored and big then
			local _3 = walls
			local _4
			local _5 = hit.Material

			if _5 == Enum.Material.Wood or _5 == Enum.Material.WoodPlanks or _5 == Enum.Material.Glass or _5 == Enum.Material.Plaster or _5 == Enum.Material.Fabric then
				_4 = 0.6
			elseif _5 == Enum.Material.LeafyGrass then
				_4 = 0
			else
				_4 = 1
			end

			walls = _3 + _4
		end

		if walls >= 2 then
			return 2
		end

		at = hit.Position + way / far * 0.05

		if vector.magnitude(at - from) >= far - 1.0714285714285714 then
			break
		end
	end

	return walls
end

local function walls_between(ear: vector, from: vector)
	local walls: number = walls_on(ear, from)
	local way: vector = from - ear

	if walls == 0 or vector.magnitude(way) <= 7.142857142857142 then
		return walls
	end

	local beside: vector = vector.cross(way, Vector3.yAxis)
	local side: vector = if vector.magnitude(beside) > 0 then vector.normalize(beside) else Vector3.xAxis
	local clear: number = 0

	for _, off: vector in {Vector3.yAxis, side, -side} do
		for _, end_: vector in {ear, from} do
			local by: vector = end_ + off * 7.142857142857142
			clear = clear + (if walls_on(ear, by) == 0 and walls_on(by, from) == 0 then 1 else 0)
		end
	end

	return walls + (math.min(0.3, walls) - walls) * clear / 6
end

local behind: {any} = {}

local function walls_to(from: vector, by: number, now: number)
	local walls: number = walls_between(ear_place(), from)

	if by == 0 then
		return walls
	end

	local eased: number = walls
	local last: {any}? = behind[by]

	if last ~= nil then
		if vector.magnitude(last[2] - from) < 10.714285714285714 then
			eased = walls + (last[1] - walls) * math.exp(-(now - last[3]) / 0.4)
		end
	elseif rivet_map_len(behind) > 200 then
		table.clear(behind)
	end

	behind[by] = {eased, from, now}
	return eased
end

local function still_part(from: vector, way: vector)
	local hit: RaycastResult = workspace:Raycast(from, way, solid)

	if hit == nil then
		return nil
	end

	return if hit.Instance.Anchored then hit.Distance / 3.571428571428571 else nil
end

local function way_round(i: number)
	local turn: number = i * math.pi / 4 + 0.2
	return Vector3.new(math.sin(turn), 0, math.cos(turn))
end

local function looks_round(at: vector)
	local walls: {any} = {}

	for i = 0, 7 do
		local far: number? = still_part(at, way_round(i) * 50)

		if far ~= nil then
			walls[i] = far
		end
	end

	return walls
end

local function walls_of(walls: {any})
	local far: number = 0

	for i = 0, 7 do
		far = far + (walls[i] or 14)
	end

	return rivet_map_len(walls) / 8, far / 8
end

local function walls_round(at: vector)
	return walls_of(looks_round(at))
end

local function over_ground(at: vector)
	local it_: RaycastResult? = workspace:Raycast(at, Vector3.new(0, -6.428571428571428, 0), solid)

	if it_ ~= nil then
		return it_.Distance
	else
		return nil
	end
end

local function under_roof(at: vector)
	return still_part(at, Vector3.new(0, 32.14285714285714, 0)) ~= nil
end

local function edge_of_roof(at: vector, roofed: boolean, walls: {any})
	local least: number = 2
	local found: vector? = nil

	for i = 0, 7 do
		local way: vector = way_round(i)
		local beyond: number = math.min(least, (walls[i] or 14) - 0.2)

		if beyond < 0.1 or under_roof(at + way * (beyond * 3.571428571428571)) == roofed then
			continue
		end

		local before: number = 0

		for _ = 1, 4 do
			local half: number = (before + beyond) / 2

			if under_roof(at + way * (half * 3.571428571428571)) == roofed then
				before = half
			else
				beyond = half
			end
		end

		least = beyond
		found = way
	end

	local way: vector = found

	if way == nil then
		return nil
	end

	return way, least
end

local function what_is_round(at: vector)
	local roofed: boolean = under_roof(at)
	local from: vector = if roofed then at else at + Vector3.new(0, 6.428571428571428 - (over_ground(at) or 6.428571428571428), 0)
	local walls: {any} = looks_round(from)
	local closed: number, far: number = walls_of(walls)
	local edge = if closed == 0 then nil else rivet_tuple(2, edge_of_roof(from, roofed, walls))
	local way_off = edge

	if way_off ~= nil then
		local way: vector = way_off[1]
		local off: number = way_off[2]
		local there: number, far_there: number = walls_round(from + way * ((off + 1) * 3.571428571428571))
		local here: number, far_here: number = walls_round(from + way * ((off - 1) * 3.571428571428571))
		local deep: number = off / 2 / 2
		return if roofed then {0.5 + deep, here, far_here, there} else {0.5 - deep, there, far_there, here}
	end

	return {if roofed then 1 else 0, closed, far, closed}
end

local function room_round(at: vector)
	if shut >= 1 then
		return 0.55, 1
	end

	local round: {any} = what_is_round(at)
	local round_inside: number = round[1]
	return round[2] * round_inside, 14 + (round[3] - 14) * round_inside
end

local function walled(closed: number)
	return math.clamp(2 * closed - 0.5, 0, 1)
end

local function ring_shares(inside: number, room: number, yard: number)
	local indoors: number = inside * walled(room)
	local walls: number = math.clamp(4 * yard - 2, 0, 1)
	local more: number = if walls > 0.5 then 1 else 0
	local between: number = walls + (more - walls) * math.min(12 * indoors * (1 - indoors), 1)
	local parts: {any} = {indoors, (1 - indoors) * between, (1 - indoors) * (1 - between)}
	local least: number = math.min(parts[1] or rivet_past_end(parts, 1), parts[2] or rivet_past_end(parts, 2), parts[3] or rivet_past_end(parts, 3))
	local skipped: boolean = false
	local _6 = parts
	local _7 = table.create(#_6)

	for _8, part: number in _6 do
		local out: boolean = part < 0.1 ^ 2 or part == least and not skipped
		skipped = skipped or part == least

		if out then
			_7[_8] = 0
		else
			_7[_8] = part
		end
	end

	parts = _7
	local parts_item: number = parts[1] or rivet_past_end(parts, 1)
	local parts_item_: number = parts[2] or rivet_past_end(parts, 2)
	local parts_item__: number = parts[3] or rivet_past_end(parts, 3)
	local all: number = parts_item + parts_item_ + parts_item__
	return math.sqrt(parts_item / all), math.sqrt(parts_item_ / all), math.sqrt(parts_item__ / all)
end

local function fits(recording: {any}, at: vector)
	local inside: {any}? = recording[15]
	local between: {any}? = recording[14]

	if inside == nil and between == nil then
		return {{recording, 1}}
	end

	local round: {any} = what_is_round(at)
	local room: number, yard: number, field: number = ring_shares(round[1], round[2], round[4])
	local powers: {any} = {}

	for _, one_share in {{inside or recording, room}, {between or recording, yard}, {recording, field}} do
		local one: {any} = one_share[1]
		local share: number = one_share[2]

		if share > 0 then
			powers[one] = (powers[one] or 0) + share ^ 2
		end
	end

	local rings: {any} = {}

	for one: {any}, power: number in powers do
		table.insert(rings, {one, math.sqrt(power)})
	end

	return rings
end

local function game_RivetVoice_is_quiet(self: {any}, now: number)
	return now >= self[1][3] and now >= self[10]
end

local function game_RivetVoice_leave(self: {any}, at: number, fades: number)
	self[5] = at
	self[6] = fades
	local self_slot: {any} = self[1]
	self_slot[4] = true
	self_slot[3] = math.min(self_slot[3], at + fades)
end

local ear = Instance.new("AudioListener")
ear.AudioInteractionGroup = "Rivet"
local ear_at = Instance.new("Attachment")
ear_at.Name = "RivetEar"
local sound_out = Instance.new("AudioFader")
sound_out.Name = "RivetSound"
local room = Instance.new("AudioFader")
room.Name = "RivetRoom"
room.Volume = 1
local ring = Instance.new("AudioReverb")
ring.DryLevel = -80
ring.WetLevel = -20
ring.DecayTime = 1.5
ring.HighCutFrequency = 3000
local own = Instance.new("AudioFader")
own.Name = "RivetOwn"
local placed: {any} = {}
local in_head: {any} = {}
local waiting: {any} = {}
local going: {any} = {}
local loading: {any} = {}
local played: {any} = {}
local luck: Random = Random.new()
local hushed_at: number = -math.huge
local gives_way: number = 0
local gave_way_at: number = -math.huge
local speaks_until: number = -math.huge
local dry_until: number = -math.huge
local warned_at: number = -math.huge
local carried: number = 1
local heard: {any} = {}

local function heard_now()
	local _9 = table.create(#going)

	for _10, it: {any} in going do
		local it_kept: {any} = it[1]
		local it_kept_recording: {any} = it_kept[1]
		_9[_10] = {it_kept_recording, it[2][2].Volume, it_kept_recording[4] * it_kept[4]}
	end

	return _9
end

local function voice(from_a_place: boolean)
	if not from_a_place then
		local player = Instance.new("AudioPlayer")
		player.Parent = SoundService
		wire(player, own, "Output", "Input")
		return {{nil, -math.huge, -math.huge, false}, player, nil, nil, nil, 0.25, 0, true, nil, -math.huge}
	end

	local place = Instance.new("Attachment")
	place.Name = "RivetSound"
	place.Parent = workspace.Terrain
	local player = Instance.new("AudioPlayer")
	player.Parent = place
	local wall = Instance.new("AudioFilter")
	wall.FilterType = Enum.AudioFilterType.HighShelf
	wall.Frequency = 1800
	wall.Gain = 0
	wall.Parent = place
	local emitter = Instance.new("AudioEmitter")
	emitter.AcousticSimulationEnabled = false
	emitter.AudioInteractionGroup = "Rivet"
	emitter.Parent = place
	emitter:SetDistanceAttenuation({[0] = 1, [10000] = 1})
	wire(player, wall, "Output", "Input")
	wire(wall, emitter, "Output", "Input")
	wire(wall, room, "Output", "Input")
	return {{nil, -math.huge, -math.huge, false}, player, wall, place, nil, 0.25, 0, true, nil, -math.huge}
end

local function load(file)
	local id = file.SoundId
	local found = loading[id]

	if found ~= nil then
		return found
	end

	local made = Instance.new("AudioPlayer")
	made.Asset = id
	made.Parent = SoundService
	loading[id] = made
	return made
end

local function lend(file)
	played[file.SoundId] = true
	return load(file)
end

local function sounds_carry(share: number)
	carried = math.clamp(share, 0, 1)
end

local function shut_in(walls: number)
	shut = math.max(walls, 0)
end

local wanted: {any} = {}
local held_back: boolean = false

local function set_loud(kind: number, share: number)
	wanted[kind] = math.max(share, 0)
	rivet_show(rivet_shows[1])
end

local function hold_sounds(on_hold: boolean)
	held_back = on_hold
	rivet_show(rivet_shows[2])
end

local function wanted_of(kind: number)
	return if held_back then 0 else wanted[kind] or 1
end

local function pace_of(kind: number)
	return if kind == 2 then 1 else math.max(pace(), 0.05)
end

local function load_sounds(recordings: {any})
	for _, recording: {any} in recordings do
		lend(recording[1])
	end
end

local function load_files(files: {any})
	for _, file in files do
		load(file)
	end
end

local clock_ahead: number = -math.huge

local function mixer_time()
	return os.clock() + clock_ahead
end

local frame: number = 0.016666666666666666

local function left_out()
	local _11 = math.ceil(frame / 0.0213) + 0
	if _11 * 0 ~= 0 then rivet_whole("math.ceil") end
	return 0.003 + 0.0213 * _11
end

local function set_clock(dt: number)
	frame = frame + (math.min(dt, 0.1) - frame) * 0.2
	local ahead: number = SoundService:GetMixerTime() - os.clock()
	clock_ahead = if clock_ahead - ahead > 0.1 then ahead else math.max(clock_ahead - 0.0002 * dt, ahead)
end

local function quiet_by_file(voices: {any}, now: number)
	local counts: {any} = {}

	for _, voice_: {any} in voices do
		local file: string = voice_[9]

		if file == nil then
			continue
		end

		if now >= voice_[1][3] and now >= voice_[10] then
			counts[file] = (counts[file] or 0) + 1
		end
	end

	return counts
end

local function free_voice(voices: {any}, file: string, now: number)
	local fading: number? = nil
	local soonest: number = math.huge
	local other: number? = nil
	local most: number = -1
	local counts: {any} = quiet_by_file(voices, now)

	for i: number, voice_: {any} in voices do
		local voice_slot: {any} = voice_[1]
		local voice_slot_ends: number = voice_slot[3]

		if now >= voice_slot_ends and now >= voice_[10] then
			local voice_file: string? = voice_[9]

			if voice_file == file then
				return i
			end

			local spare: number = if voice_file ~= nil then counts[voice_file] or 0 else math.huge

			if spare > most then
				most = spare
				other = i
			end
		elseif voice_slot[4] and voice_[9] == file and voice_slot_ends < math.min(soonest, now + voice_[6] / 2) then
			soonest = voice_slot_ends
			fading = i
		end
	end

	return fading or other
end

local warming: {any}? = nil

local function warm_up(voices: {any}, now: number)
	local counts: {any} = quiet_by_file(voices, now)
	local needs: string? = nil
	local fewest: number = math.huge
	local played: {any} = played

	for file: string, loaded in loading do
		local count: number = counts[file] or 0

		if count < fewest and loaded.IsReady and played[file] == true then
			needs = file
			fewest = count
		end
	end

	local file: string = needs

	if file == nil then
		return
	end

	local _12 = free_voice(voices, "", now)

	if _12 == nil then
		return
	end

	local voice_: {any} = voices[_12] or rivet_past_end(voices, _12)
	local had: string? = voice_[9]

	if had ~= nil then
		if fewest >= 3 or (counts[had] or 0) < fewest + 2 then
			return
		end
	end

	voice_[9] = nil
	voice_[10] = math.huge
	voice_[2].Asset = file
	warming = voice_
end

local function go_on_warming(now: number)
	local voice_: {any} = warming

	if voice_ == nil then
		return
	end

	if voice_[1][1] ~= nil then
		warming = nil
		return
	end

	local player = voice_[2]

	if player.IsReady then
		player.Volume = 0
		voice_[7] = 0
		player.PlaybackRegion = NumberRange.new(0, 0.1)
		player:Play(nil)
		voice_[9] = player.Asset
		voice_[10] = now + 0.2
		warming = nil
	end
end

local ears = nil

local function hear_from(place)
	ears = place
end

function ear_place()
	return ear_at.WorldPosition
end

local function shut_from(recording: {any})
	return if recording[16] then 0 else shut
end

local function hear(recording: {any}, at: vector?, late: number, loud: number, says: number, by: number, place, cuts: boolean, speed: number)
	for _, one_share_ in fits(recording, at or ear_place()) do
		local one: {any} = one_share_[1]
		local share: number = one_share_[2]
		hear_one(one, at, late, loud * share, says, by, place, cuts, speed)
	end
end

function hear_one(recording: {any}, at: vector?, late: number, loud: number, says: number, by: number, place, cuts: boolean, speed: number)
	lend(recording[1])
	local says: number = says
	local share: number = loud * recording[3]
	local walls: number = 0
	local from: vector? = at

	if from ~= nil then
		local far: number = vector.magnitude(from - ear_place()) / 3.571428571428571

		if recording[11] > far and Says_weight(says) < Says_weight(2) then
			says = 2
		end

		share = share * after_metres(far, recording[6], recording[7] * carried, recording[8])

		if share < 0.003 then
			return
		end

		walls = walls_to(from, by, mixer_time()) + (if recording[16] then 0 else shut)
		share *= 10 ^ (-3 * walls / 20)

		if Says_weight(says) >= Says_weight(2) then
			warned_at = mixer_time()
		end
	end

	local given: {any} = {recording, at, late, share, walls, says, by, false, false, false}
	table.insert(heard, given)

	if #heard > 100 then
		rivet_list_remove(heard, 1)
	end

	local now: number = mixer_time()
	local next: {any} = {{given, cuts, place, speed, 1}, (now + late / pace())}

	if late == 0 and load(recording[1]).IsReady then
		start(next, now)
	else
		table.insert(waiting, next)
	end
end

local function play(recording: {any}, at: vector?, follow, loud: number, speed: number, by: number)
	local from: vector?

	if at ~= nil then
		from = at
	else
		local place = follow

		if place ~= nil then
			local _13 = place()

			if _13 == nil then
				return
			end

			from = _13
		else
			from = nil
		end
	end

	local late: number = if from == nil then 0 else vector.magnitude(from - ear_place()) / 3.571428571428571 / 340.3
	hear(recording, from, late, loud, recording[9], by, follow, false, speed)
end

local function play_shot(gun: {any}, at: vector, way: vector, flies: number, by: number)
	local ear: vector = ear_place()
	local far: number = vector.magnitude(at - ear) / 3.571428571428571
	local late: number = far / 340.3
	local says: number = 1
	local gun_bullet: number = gun[6]
	local from: vector?, passes_: number? = crack_from(ear, at, vector.normalize(way), flies, gun_bullet)

	if from ~= nil then
		if passes_ < 4 then
			says = 3
		end

		local crack: {any}? = gun[5]

		if crack ~= nil then
			if passes_ < 40 then
				local there: number = vector.magnitude(from - at) / 3.571428571428571 / gun_bullet + vector.magnitude(ear - from) / 3.571428571428571 / 340.3
				hear(crack, from, there, (2 / math.max(passes_, 2)) ^ 0.75, says, by, nil, false, 1)
			end
		end
	end

	local near: number, mid: number, distant: number = layers(far)
	local gun_near: {any} = gun[1]
	local gun_mid: {any}? = gun[2]
	local parts: {any} = {{gun_near, near}, {gun_mid or gun_near, mid}, {gun[3] or (gun_mid or gun_near), distant}}
	local shares: {any} = {}

	for _, recording_share in parts do
		local recording: {any} = recording_share[1]
		local share: number = recording_share[2]
		shares[recording] = math.max(shares[recording] or 0, share)
	end

	for recording: {any}, share: number in table.clone(shares) do
		if share > 0.05 then
			hear(recording, at, late, share, says, by, nil, true, 1)
		end
	end

	local rings: {any}? = gun[4]

	if rings ~= nil then
		hear(rings, at, late, 1, 0, by, nil, true, 1)
	end
end

local function keep(recording: {any}, place, loud: number, speed: number)
	local kept: {any} = {recording, place, loud, speed, false}
	local voice_: {any} = voice(place ~= nil)
	voice_[2].Asset = recording[1].SoundId
	voice_[2].Looping = true
	voice_[2].Volume = 0
	local recording_takes: {any} = recording[2]

	if #recording_takes > 0 then
		local from: number, to: number = recording_takes[1][1], recording_takes[1][2]
		voice_[2].PlaybackRegion = NumberRange.new(from, to)
		voice_[2].LoopRegion = NumberRange.new(from, to)
	end

	table.insert(going, {kept, voice_, 0, nil, -math.huge, false})
	return kept
end

local function say_aloud(words: string, voice_: number, place, loud: number, speed: number)
	local mouth = Instance.new("Attachment")
	mouth.Name = "RivetMouth"
	mouth.Parent = workspace.Terrain
	local speech = Instance.new("AudioTextToSpeech")
	speech.Text = words
	speech.VoiceId = `{voice_}`
	speech.Speed = speed

	local function _14()
		speech.Volume = loud * wanted_of(1)
	end

	rivet_follow(speech, _14, rivet_shows[1], rivet_shows[2])
	speech.Parent = mouth

	if place == nil then
		wire(speech, own, "Output", "Input")
	else
		local emitter = Instance.new("AudioEmitter")
		emitter.AcousticSimulationEnabled = false
		emitter.AudioInteractionGroup = "Rivet"
		emitter.Parent = mouth
		emitter:SetDistanceAttenuation({[0] = 1, [10000] = 1})
		wire(speech, emitter, "Output", "Input")
	end

	task.spawn(rivet_thread("`spawn` at rivet/sound.rivet:1144", function()
		if speech:LoadAsync() == Enum.AssetFetchStatus.Success then
			speech:Play()
			local ends: number = mixer_time() + speech.TimeLength / speed
			speaks_until = math.max(speaks_until, ends)

			while mixer_time() < ends do
				local place = place

				if place ~= nil then
					local _15 = place()

					if _15 == nil then
						break
					end

					mouth.WorldPosition = _15
					speech.Volume = loud * wanted_of(1) * after_metres(vector.magnitude(mouth.WorldPosition - ear_place()) / 3.571428571428571, 4, 120, 3.6)
				end

				task.wait()
			end
		end

		mouth:Destroy()
	end))
end

local function stop(recording: {any}, by: number)
	local now: number = mixer_time()
	local kinds: {any} = {recording, recording[14] or recording, recording[15] or recording}

	local function is_it(it: {any})
		return it[7] == by and table.find(kinds, it[1]) ~= nil
	end

	do
		local _16 = 0

		for _17 = 1, #waiting do
			local next = waiting[_17]
			local next_cue: {any} = next[1]
			local next_cue_heard: {any} = next_cue[1]
			local ends: boolean = is_it(next_cue_heard)
			next_cue_heard[10] = next_cue_heard[10] or ends

			if not ends then
				_16 += 1
				waiting[_16] = next
			end
		end

		for _17 = #waiting, _16 + 1, -1 do
			waiting[_17] = nil
		end
	end

	for _, voices: {any} in {placed, in_head} do
		for _, voice_: {any} in voices do
			local cue: {any} = voice_[1][1]

			if cue == nil then
				continue
			end

			local cue_heard: {any} = cue[1]

			if is_it(cue_heard) and voice_[5] == nil then
				cue_heard[10] = true
				game_RivetVoice_leave(voice_, now, 0.15)
			end
		end
	end
end

local function take_of(recording: {any}, long: number)
	local recording_takes_: {any} = recording[2]
	local count: number = #recording_takes_

	if count == 0 then
		return 0, long
	end

	local number: number = luck:NextInteger(1, count)

	if number == recording[17] then
		number = number % count + 1
	end

	recording[17] = number
	local _18 = recording_takes_[number] or rivet_past_end(recording_takes_, number)
	return _18[1], _18[2]
end

function start(next: {any}, now: number)
	local cue: {any} = next[1]
	local given: {any} = cue[1]
	local given_at: vector? = given[2]
	local voices: {any} = if given_at == nil then in_head else placed
	local told: number = now + 0.085 + frame
	local begins: number = math.max(next[2], told)

	if cue[2] then
		local given_by: number = given[7]

		for _, voice_: {any} in voices do
			local voice_slot_: {any} = voice_[1]
			local old: {any} = voice_slot_[1]

			if old == nil then
				continue
			end

			if old[1][7] == given_by and old[2] and voice_[5] == nil and voice_slot_[2] < begins - 0.01 then
				game_RivetVoice_leave(voice_, begins, if game_RivetCue_rings(old) then 0.25 else 0.12)
			end
		end
	end

	local most: number = if given_at == nil then 16 else 24
	local _19 = table.create(#voices)

	for _20, voice_: {any} in voices do
		_19[_20] = voice_[1]
	end

	local slot: number, gives: number? = slot_for(_19, most, cue, now)

	if slot == nil then
		return
	end

	local given_recording: {any} = given[1]
	local file = given_recording[1].SoundId
	local i: number = free_voice(voices, file, now) or slot
	given[8] = true
	local gives: number? = gives

	if gives ~= nil then
		game_RivetVoice_leave(voices[gives] or rivet_past_end(voices, gives), begins, 0.25)
	end

	if given[6] == 3 and given_recording[13] then
		local _21 = 0

		for _, voice_: {any} in voices do
			if now < voice_[1][3] then
				_21 += 1
			end
		end

		local busy: number = math.min(_21 / most, 1)
		cue[5] = math.max(math.min(1 + 1.8 * busy, 0.9 / given[4]), 1)
	end

	local recording: {any} = given_recording
	local voice_: {any} = voices[i] or rivet_past_end(voices, i)
	local player = voice_[2]
	player:Stop(nil)

	if player.Asset ~= file then
		player.Asset = file
	end

	voice_[9] = file
	voice_[10] = -math.huge
	local from: number, to: number = take_of(recording, load(recording[1]).TimeLength)
	local recording_differs: number = recording[5]
	local speed: number = recording[4] * cue[4] * pace_of(recording[10]) * (1 + luck:NextNumber(-recording_differs, recording_differs))
	local spare: number = math.max(next[2] - told, 0.0213)
	local early: number = math.min(math.min(left_out() + spare, 0.095) * speed, from)
	player.PlaybackRegion = NumberRange.new(from - early, to)
	player.PlaybackSpeed = speed
	player.TimePosition = from - early
	local voice_volume: number = volume_of(cue, now)
	voice_[7] = voice_volume
	player.Volume = voice_volume
	local at: vector? = given[2]

	if at ~= nil then
		(voice_[4] or error("`voice.place` is nil")).WorldPosition = at
		;(voice_[3] or error("`voice.wall` is nil")).Gain = -11 * given[5]
	end

	local first: number = early / speed - left_out()
	local starts: number = math.max(next[2], told + first)
	player:Play(starts - first)
	voice_[5] = nil
	voice_[8] = false
	voice_[1] = {cue, starts, starts + (to - from) / speed, false}
end

local function hushes(given: {any}, now: number)
	return given[2] ~= nil and Says_yields(given[6]) > 0 and now < hushed_at + 0.1
end

local function comes_back(share: number, since: number, now: number)
	local left: number = math.exp(-math.max(now - since, 0) / 0.3)
	return if left < 0.02 then 1 else share ^ left
end

function volume_of(cue: {any}, now: number)
	local given: {any} = cue[1]
	local given_recording_: {any} = given[1]
	local given_says: number = given[6]
	local gives: number = gives_of(given_recording_, given_says, now)

	if given[2] ~= nil then
		local hush_: number = 8 * math.exp(-math.max(now - hushed_at - 0.1, 0) / 0.12)
		gives = math.max(gives, hush_ * Says_yields(given_says))
	end

	if game_RivetCue_rings(cue) then
		gives *= 0.5
	end

	return given[4] * wanted_of(given_recording_[10]) * cue[5] * left_of(gives)
end

local function make_way(given: {any}, due: number, ends: number)
	local recording: {any} = given[1]

	if given[6] == 3 then
		if recording[13] and due >= hushed_at + 0.5 then
			hushed_at = due
		end

		dry_until = math.max(dry_until, math.min(ends, due + 0.6))
	end

	local recording_hushes: number = recording[12]

	if recording_hushes > 0 then
		local less: number = 20 * math.log10(math.max(given[4] / recording[3], 0.0001))
		local now: number = math.clamp(recording_hushes + less, 0, 10)

		if now >= gives_way * math.exp(-math.max(due - gave_way_at, 0) / 0.12) then
			gives_way = now
			gave_way_at = due
		end
	end
end

local function still_gives(now: number)
	return gives_way * math.exp(-math.max(now - gave_way_at, 0) / 0.12)
end

local function gives_to_words(now: number)
	return 8 * math.exp(-math.max(now - speaks_until, 0) / 0.3)
end

function gives_of(recording: {any}, says: number, now: number)
	if recording[12] > 0 then
		return 0
	end

	return math.max(gives_way * math.exp(-math.max(now - gave_way_at, 0) / 0.12) * Says_yields(says), 8 * math.exp(-math.max(now - speaks_until, 0) / 0.3))
end

function left_of(gives: number)
	return if gives < 0.2 then 1 else 10 ^ (-gives / 20)
end

local function go_on(voice_: {any}, now: number)
	local voice_slot__: {any} = voice_[1]
	local cue: {any} = voice_slot__[1]

	if cue == nil then
		return
	end

	local left: number = 1

	if not voice_[8] and now >= voice_slot__[2] - 0.015 then
		voice_[8] = true
		local cue_heard_: {any} = cue[1]
		cue_heard_[9] = hushes(cue_heard_, now)
		make_way(cue_heard_, voice_slot__[2], voice_slot__[3])
	end

	local from: number? = voice_[5]

	if from ~= nil then
		left = 1 - math.clamp((now - from) / voice_[6], 0, 1)
	end

	if left == 0 or now >= voice_slot__[3] then
		if left == 0 then
			voice_[2]:Stop(nil)
		end

		voice_[5] = nil
		voice_[1] = {nil, -math.huge, -math.huge, false}
		return
	end

	local volume: number = volume_of(cue, now) * left

	if volume ~= voice_[7] then
		voice_[7] = volume
		voice_[2].Volume = volume
	end

	local place = cue[3]

	if place ~= nil then
		local _22 = voice_[4] or error("`voice.place` is nil")
		local _23 = place()

		if _23 == nil then
			return
		end

		_22.WorldPosition = _23
	end
end

local function hush(voice_: {any})
	local voice_player = voice_[2]

	if voice_player.Volume > 0 then
		voice_player.Volume = 0
	end

	return true
end

local function go_on_kept(it: {any}, now: number)
	local kept: {any} = it[1]
	local voice_: {any} = it[2]

	if kept[5] then
		voice_[2]:Destroy()
		local it__ = voice_[4]

		if it__ ~= nil then
			it__:Destroy()
		end

		return false
	end

	if not it[6] then
		local voice_player_ = voice_[2]

		if not voice_player_.IsReady then
			return true
		end

		voice_player_:Play(nil)
		it[6] = true
	end

	local recording: {any} = kept[1]
	local place = kept[2]

	if place == nil then
		voice_[2].PlaybackSpeed = recording[4] * kept[4] * pace_of(recording[10])
		voice_[2].Volume = recording[3] * kept[3] * wanted_of(recording[10]) * left_of(gives_of(recording, recording[9], now)) * 10 ^ (-3 * (if recording[16] then 0 else shut) / 20)
		return true
	end

	local at: vector = place()

	if at == nil then
		return hush(voice_)
	end

	local far: number = vector.magnitude(at - ear_place()) / 3.571428571428571
	local loud: number = recording[3] * kept[3] * wanted_of(recording[10]) * after_metres(far, recording[6], recording[7] * carried, recording[8])

	if loud <= 0 then
		return hush(voice_)
	end

	if now > it[5] then
		it[5] = now + luck:NextNumber(0.8, 1.2)
		local walls: number = walls_between(ear_place(), at)

		if it[4] == nil then
			it[3] = walls
		end

		it[4] = walls
	end

	local it_walls_: number = it[3]
	local it_walls: number = it_walls_ + ((it[4] or 0) - it_walls_) * 0.1
	it[3] = it_walls
	local walls: number = it_walls + (if recording[16] then 0 else shut)
	;(voice_[3] or error("`voice.wall` is nil")).Gain = -11 * walls
	;(voice_[4] or error("`voice.place` is nil")).WorldPosition = at
	voice_[2].PlaybackSpeed = recording[4] * kept[4] * pace_of(recording[10])
	voice_[2].Volume = loud * left_of(gives_of(recording, recording[9], now)) * 10 ^ (-3 * walls / 20)
	return true
end

do
	local function _24()
		local out = Instance.new("AudioLimiter")
		out.MaxLevel = -1
		out.Release = 0.1
		out.Parent = SoundService
		local speakers = Instance.new("AudioDeviceOutput")
		speakers.Parent = SoundService
		ear_at.Parent = workspace.Terrain
		ear.Parent = ear_at

		for _, made in {sound_out, room, ring, own} do
			made.Parent = SoundService
		end

		wire(head_of(ear), sound_out, "Output", "Input")
		wire(room, ring, "Output", "Input")
		wire(ring, sound_out, "Output", "Input")
		wire(own, sound_out, "Output", "Input")
		wire(sound_out, out, "Output", "Input")
		wire(out, speakers, "Output", "Input")

		for _ = 1, 48 do
			table.insert(placed, voice(true))
		end

		for _ = 1, 28 do
			table.insert(in_head, voice(false))
		end

		set_clock(0)
		local heads_turn: boolean = false
		local there = {0, 14}
		local closed: number, far: number = there[1], there[2]
		local rung: number = 1

		RunService.PreRender:Connect(rivet_thread("`on` at rivet/sound.rivet:1489", function(dt: number)
			local head: CFrame?
			local place = ears

			if place ~= nil then
				head = place()
			else
				head = nil
			end

			local place: CFrame? = head

			if place == nil then
				local it___ = workspace.CurrentCamera

				if it___ ~= nil then
					place = it___.CFrame
				else
					place = nil
				end
			end

			if place ~= nil then
				ear_at.WorldCFrame = place
			end

			set_clock(dt)
			local now: number = mixer_time()

			if warming == nil then
				heads_turn = not heads_turn
				warm_up(if heads_turn then in_head else placed, now)
			else
				go_on_warming(now)
			end

			do
				local function _25(next: {any})
					if next[2] > now + 0.13 + 2 * frame then
						return true
					end

					if not load(next[1][1][1][1]).IsReady then
						return next[2] > now - 1
					end

					start(next, now)
					return false
				end

				local _26 = 0
				local _28 = #waiting

				for _27 = 1, _28 do
					local _29 = waiting[_27]
					local _30 = _25(_29)
					if #waiting < _28 then rivet_taken("retain") end

					if _30 then
						_26 += 1
						waiting[_26] = _29
					end
				end

				for _27 = _28 + 1, #waiting do
					_26 += 1
					waiting[_26] = waiting[_27]
				end

				for _27 = #waiting, _26 + 1, -1 do
					waiting[_27] = nil
				end
			end

			local rings: number = comes_back(0.15, dry_until, now)
			local _31: number = rings - rung

			if -0.005 > _31 or _31 > 0.005 then
				rung = rings
				room.Volume = rings
			end

			local closed_there: number, far_there: number = there[1], there[2]
			local nearer: number = 1 - math.exp(-dt / 0.3)

			if math.abs(closed_there - closed) + math.abs(far_there - far) > 0.02 then
				closed += (closed_there - closed) * nearer
				far += (far_there - far) * nearer
				ring.WetLevel = -20 * (1 - closed)
				ring.DecayTime = 1.5 + (0.25 + 0.08 * far - 1.5) * math.min(2 * closed, 1)
				ring.HighCutFrequency = 3000 + 4500 * closed
			end

			for _, voice_: {any} in placed do
				go_on(voice_, now)
			end

			for _, voice_: {any} in in_head do
				go_on(voice_, now)
			end

			do
				local _32 = 0
				local _34 = #going

				for _33 = 1, _34 do
					local it = going[_33]
					local _35 = go_on_kept(it, now)
					if #going < _34 then rivet_taken("retain") end

					if _35 then
						_32 += 1
						going[_32] = it
					end
				end

				for _33 = _34 + 1, #going do
					_32 += 1
					going[_32] = going[_33]
				end

				for _33 = #going, _32 + 1, -1 do
					going[_33] = nil
				end
			end
		end, true))

		local _36 = rivet_thread("`every` at rivet/sound.rivet:1548", function()
			there = {room_round(ear_place())}
		end, true)

		every(0.25, _36, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
	end

	_24()
end

local function since_warned()
	return math.max(mixer_time() - math.max(warned_at, speaks_until), 0)
end

do
	local function _37()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "main.rivet:41")

		if gui == nil then
			return
		end

		local jumps: number = 0
		local jumps_shows = rivet_set()
		local screen = Instance.new("ScreenGui")
		screen.Name = "Small"

		do
			do
				local _38 = Instance.new("TextLabel")

				local function _39()
					_38.Text = `jumps: {jumps}`
				end

				rivet_follow(_38, _39, jumps_shows)
				_38.Size = UDim2.fromOffset(200, 40)
				_38.Parent = screen
			end
		end

		screen.Parent = gui
		local box = Instance.new("TextBox")
		box.Text = ""
		box.Position = UDim2.fromOffset(0, 60)
		box.Size = UDim2.fromOffset(200, 40)
		box.Parent = screen
		local press = Instance.new("TextButton")
		press.Text = "press"
		press.Position = UDim2.fromOffset(300, 100)
		press.Size = UDim2.fromOffset(100, 40)
		press.Parent = screen

		press.Activated:Connect(rivet_thread("`on` at main.rivet:51", function()
			print("pressed")
		end, true))

		input_Keys_actions.write.Pressed:Connect(rivet_thread("`on` at main.rivet:55", function()
			box:CaptureFocus()
		end, true))

		box.FocusLost:Connect(rivet_thread("`on` at main.rivet:59", function(entered: boolean, _)
			rivet_logs:Output("wrote {box.Text}, {entered}", { ["box.Text"] = box.Text, entered = tostring(entered) })
		end, true))

		input_Keys_actions.jump.Pressed:Connect(rivet_thread("`on` at main.rivet:63", function()
			jumps += 1
			rivet_show(jumps_shows)
			play({rivet_template(asset_Sounds.hum), {{1, 2}}, 1, 1, 0.05, 2.5, 60, 3.6, 0, 0, 0, 0, true, nil, nil, false, 0}, Vector3.new(-15, 5, -20), nil, 1, 1, 0)
			play({rivet_template(asset_Sounds.hum), {{2, 3}}, 1, 1, 0.05, 2.5, 60, 3.6, 0, 0, 0, 0, true, nil, nil, false, 0}, nil, nil, 1, 1, 0)
		end, true))

		input_Keys_actions.back.Pressed:Connect(rivet_thread("`on` at main.rivet:69", function()
			jumps -= 1
			rivet_show(jumps_shows)
		end, true))
	end

	_37()
end

return nil

-- The structs written as arrays, each with its fields in the order of their places:
-- Laws: gravity, pace
-- Recording: file, takes, loud, speed, differs, near, carries, falls, says, kind, warns, hushes, hush_others, between_walls, in_room, aboard, took
-- Gunshot: near, mid, far, rings, crack, bullet
-- HeardSound: recording, at, late, loud, walls, says, by, played, hushed, stopped
-- HeardNow: recording, loud, speed
-- SteadySound: recording, place, loud, speed, ended
-- RivetCue: heard, cuts, place, speed, lift
-- RivetSlot: cue, starts, ends, leaving
-- RivetEarWay: gain, late, shelf, lift, peak, narrow, push
-- RivetBehind: walls, at, since
-- RivetRound: inside, room, room_far, yard
-- RivetVoice: slot, player, wall, place, cut_at, fades, volume, begun, file, rests
-- RivetWaiting: cue, due
-- RivetSteady: kept, voice, walls, seen, looks, begun

end)() end
