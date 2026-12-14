--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 1069 41 1070 42 1071 41 1072 45 1073 46 1074 45 1075 56 1076 57 1077 58 1078 57 1079 59 1080 57 1081 56 1082 63 1083 64 1084 65 1085 64 1086 66 1087 64 1088 67 1089 64 1090 68 1091 64 1092 63 1093 72 1094 73 1095 74 1096 73 1097 75 1098 73 1099 76 1100 73 1101 77 1102 73 1103 72 1104 95 1105 96 1106 97 1107 96 1108 98 1109 96 1110 99 1111 96 1112 100 1113 96 1114 95 1115 104 1116 105 1117 106 1118 105 1119 107 1120 105 1121 108 1122 105 1123 109 1124 105 1125 104 1126 113 1127 114 1128 115 1129 114 1130 116 1131 114 1132 117 1133 114 1134 118 1135 114 1136 113 1137 157 1138 158 1139 157 1140 161 1141 162 1142 161 1143 234 1144 235 1145 236 1146 235 1147 237 1148 235 1149 238 1150 235 1151 239 1152 235 1153 234 1154 243 1155 244 1156 245 1157 244 1158 246 1159 244 1160 247 1161 244 1162 248 1163 244 1164 243 1165 253 1166 254 1169 253 1170 287 1171 288 1172 289 1173 288 1174 415 1175 416 1176 417 1177 418 1178 419 1179 420 1180 421 1181 422 1182 424 1183 426 1184 427 1185 428 1186 427 1187 429 1188 427 1189 426 1190 433 1191 434 1192 433 1193 438 1194 439 1195 440 1196 439 1197 441 1198 439 1199 442 1200 439 1201 443 1202 439 1203 438 1204 447 1205 448 1206 449 1207 448 1208 450 1209 448 1210 451 1211 448 1212 452 1213 448 1214 447 1215 516 1216 517 1217 518 1218 519 1221 522 1222 519 1223 525 1224 526 1236 525 1237 529 1238 530 1239 531 1240 532 1241 533 1244 536 1245 533 1246 720 1247 721 1248 723 1249 724 1251 725 1252 726 1253 727 1254 728 1255 729 1260 723 1261 850 1262 852 1263 853 1265 854 1267 855 1268 856 1269 857 1271 859 1274 861 1275 862 1292 852 1295 1181 1296 1182 1297 1184 1298 1185 1299 1186 1300 1187 1301 1188 1302 1189 1303 1190 1304 1191 1305 1192 1306 1193 1307 1194 1308 1195 1309 1196 1310 1197 1311 1199 1313 1200 1316 1184 1319 1204 1320 1205 1321 1206 1323 1207 1324 1208 1326 1210 1328 1211 1330 1213 1333 1216 1347 1204 1350 1220 1351 1221 1352 1222 1353 1223 1354 1224 1355 1225 1356 1226 1357 1227 1358 1228 1359 1229 1360 1230 1361 1231 1362 1233 1363 1234 1366 1238 1367 1239 1368 1240 1369 1241 1373 1242 1375 1243 1379 1281 1380 1282 1381 1284 1382 1285 1384 1286 1385 1287 1389 1284 1390 1291 1391 1292 1393 1293 1394 1294 1398 1291 1399 1299 1400 1300 1401 1301 1402 1302 1403 1303 1404 1304 1405 1305 1406 1306 1407 1307 1408 1308 1409 1309 1410 1310 1411 1312 1412 1313 1415 1299 1416 1529 1417 1530 1418 1531 1419 1532 1420 1533 1421 1534 1422 1536 1423 1537 1426 1536 1429 1540 1430 1541 1433 1540 1436 1544 1437 1545 1439 1546 1441 1547 1444 1544 1445 1550 1446 1551 1449 1550 1452 1554 1453 1555 1456 1554 1459 1567 1460 1568 1462 1569 1465 1567 1468 1788 1469 1790 1470 1791 1471 1790 1472 1795 1473 1796 1477 1797 1478 1796 1479 1800 1480 1801 1484 1802 1485 1801 1486 1805 1487 1806 1495 1807 1500 1808 1502 1809 1514 1810 1515 1811 1516 1812 1517 1813 1518 1814 1519 1815 1520 1816 1521 1808 1523 1818 1525 1819 1526 1820 1527 1821 1528 1822 1529 1823 1530 1824 1531 1825 1532 1818 1534 1827 1535 1828 1539 1829 1543 1830 1544 1831 1545 1832 1546 1833 1547 1834 1548 1835 1549 1836 1555 1827 1556 1838 1557 1839 1559 1841 1560 1842 1564 1843 1565 1844 1566 1845 1570 1846 1571 1847 1572 1848 1573 1849 1574 1850 1580 1841 1581 1852 1582 1853 1585 1806 1586 1853 1587 1858 1588 1859 1589 1860 1597 1861 1602 1862 1604 1863 1605 1864 1606 1865 1607 1866 1608 1867 1609 1868 1610 1869 1611 1870 1612 1862 1614 1872 1616 1873 1617 1874 1618 1875 1619 1876 1620 1877 1621 1878 1622 1879 1623 1872 1625 1881 1626 1882 1630 1883 1631 1884 1632 1885 1636 1886 1637 1887 1638 1888 1639 1889 1640 1890 1646 1881 1647 1892 1648 1893 1651 1860 1652 1893 1653 1898 1655 1899 1656 1900 1663 1901 1667 1902 1668 1903 1672 1904 1673 1905 1674 1906 1675 1907 1676 1908 1677 1909 1678 1910 1679 1911 1685 1902 1686 1913 1687 1914 1690 1916 1691 1917 1695 1918 1696 1919 1697 1920 1698 1921 1699 1922 1700 1923 1705 1924 1713 1925 1719 1926 1721 1927 1725 1928 1726 1929 1727 1930 1728 1931 1729 1932 1730 1933 1731 1926 1733 1935 1735 1936 1739 1938 1741 1939 1745 1941 1746 1942 1747 1943 1748 1944 1749 1945 1750 1946 1751 1947 1752 1948 1753 1949 1754 1950 1760 1941 1761 1952 1762 1953 1765 1916 1767 1901 1771 1967 1772 1968 1773 1969 1774 1971 1775 1972 1777 1973 1778 1972 1779 1974 1780 1972 1781 1975 1782 1972 1783 1976 1789 1972 1790 1971 1791 1980 1792 1981 1794 1982 1795 1981 1796 1984 1797 1981 1798 1980 1799 1988 1800 1989 1801 1988 1802 1992 1803 1993 1804 1994 1805 1993 1806 1998 1807 1999 1812 2000 1816 2001 1821 2002 1828 2003 1834 2002 1836 2000 1837 2006 1839 2007 1843 2008 1844 2009 1845 2010 1846 2011 1847 2012 1848 2006 1851 1999 1852 2006 1853 2017 1854 2018 1855 2019 1856 2020 1857 2019 1858 2023 1859 2024 1860 2025 1861 2026 1862 2027 1863 2028 1865 2030 1867 2032 1868 2030 1869 2035 1870 2036 1871 2035 1872 2039 1873 2040 1875 2041 1876 2040 1877 2042 1878 2040 1879 2043 1880 2040 1881 2039 1882 2047 1883 2048 1884 2049 1885 2050 1886 2051 1887 2052 1888 2053 1889 2054 1890 2055 1891 2056 1892 2048 1893 2047 1894 2060 1895 2061 1896 2062 1897 2063 1898 2064 1901 2067 1902 2064 1903 2070 1904 2071 1905 2072 1906 2073 1907 2074 1908 2075 1909 2076 1910 2077 1911 2078 1912 2071 1913 2070 1914 2083 1915 2084 1920 2085 1926 2086 1927 2087 1930 2088 1936 2084 1937 2088 1938 2093 1939 2094 1944 2095 1950 2096 1951 2097 1954 2098 1960 2094 1961 2098 1962 2103 1963 2104 1966 2107 1968 2108 1969 2109 1976 2110 1980 2112 1986 2113 1991 2114 1993 2115 1997 2116 1998 2117 1999 2118 2000 2119 2004 2120 2005 2121 2006 2114 2008 2123 2009 2124 2011 2112 2012 2128 2013 2129 2017 2130 2018 2131 2019 2132 2023 2133 2024 2134 2025 2135 2026 2136 2027 2137 2033 2128 2034 2141 2036 2142 2040 2143 2041 2144 2042 2145 2043 2146 2044 2147 2045 2148 2046 2149 2047 2150 2048 2141 2050 2154 2055 2155 2061 2156 2064 2157 2066 2158 2067 2159 2068 2160 2069 2161 2070 2162 2071 2163 2072 2157 2079 2154 2080 2169 2089 2170 2094 2171 2104 2172 2110 2171 2111 2174 2113 2175 2119 2176 2120 2177 2121 2178 2122 2179 2123 2180 2124 2174 2127 2169 2128 2185 2137 2186 2138 2187 2142 2188 2143 2189 2147 2190 2148 2191 2149 2192 2150 2193 2151 2194 2157 2186 2158 2196 2159 2197 2163 2198 2164 2199 2165 2200 2169 2201 2170 2202 2171 2203 2172 2204 2173 2205 2179 2196 2180 2207 2182 2208 2186 2209 2187 2210 2188 2211 2189 2212 2190 2213 2191 2214 2192 2207 2195 2185 2196 2218 2198 2219 2202 2220 2206 2221 2207 2222 2208 2223 2209 2224 2210 2225 2211 2226 2212 2218 2214 2230 2215 2231 2219 2232 2220 2233 2221 2234 2222 2235 2223 2236 2224 2237 2229 2238 2231 2239 2232 2240 2233 2241 2234 2242 2235 2243 2236 2244 2237 2245 2238 2238 2240 2247 2241 2248 2245 2249 2246 2250 2247 2251 2251 2252 2252 2253 2253 2254 2254 2255 2255 2256 2260 2257 2267 2247 2268 2259 2269 2260 2271 2262 2272 2263 2273 2264 2274 2265 2275 2266 2279 2267 2280 2268 2281 2269 2282 2270 2283 2271 2288 2272 2295 2262 2296 2274 2297 2275 2299 2277 2300 2278 2304 2279 2305 2280 2306 2281 2310 2282 2311 2283 2312 2284 2313 2285 2314 2286 2319 2287 2326 2277 2327 2289 2328 2290 2330 2292 2331 2293 2335 2294 2336 2295 2337 2296 2341 2297 2342 2298 2343 2299 2344 2300 2345 2301 2351 2292 2352 2303 2353 2304 2355 2306 2357 2307 2361 2308 2362 2309 2363 2310 2364 2311 2365 2312 2366 2306 2369 2230 2370 2317 2371 2318 2375 2319 2376 2320 2377 2321 2378 2322 2379 2323 2380 2324 2385 2325 2387 2326 2396 2327 2397 2328 2398 2329 2399 2330 2403 2331 2404 2332 2405 2325 2407 2334 2409 2335 2413 2336 2414 2337 2415 2338 2416 2339 2417 2340 2418 2334 2420 2342 2425 2343 2426 2344 2428 2342 2430 2317 2431 2349 2432 2350 2436 2351 2437 2352 2438 2353 2439 2354 2440 2355 2441 2356 2446 2357 2448 2358 2449 2359 2450 2360 2451 2361 2452 2362 2453 2363 2454 2357 2456 2365 2457 2366 2459 2349 2461 2110 2462 2371 2463 2372 2468 2373 2470 2374 2474 2375 2475 2376 2476 2377 2477 2378 2478 2379 2479 2380 2480 2373 2483 2372 2485 2384 2486 2385 2491 2386 2493 2387 2497 2388 2498 2389 2499 2390 2503 2391 2504 2392 2505 2393 2506 2386 2509 2385 2511 2399 2512 2400 2519 2401 2521 2402 2523 2403 2524 2404 2528 2408 2532 2409 2533 2410 2534 2411 2537 2414 2538 2415 2539 2416 2541 2418 2542 2419 2543 2420 2545 2422 2548 2424 2551 2426 2553 2428 2555 2430 2557 2432 2563 0", {"rules.rivet", 0, "look.rivet", 412, "arena.rivet", 454, "fighter.rivet", 701, "combat.rivet", 809, "shots.rivet", 965, "weapons.rivet", 1246, "round.rivet", 1481, "shop.rivet", 1783, "screen.rivet", 1957, "main.rivet", 2435}, debug.info(1, "l") - 13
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
local rivet_row: (any, () -> ()) -> () = nil :: any
local function rivet_rows(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local rows = {}
	local function clear(r)
		for _, stop in r.inner do
			stop()
		end
		for _, child in r.made do
			child:Destroy()
		end
	end
	local function run()
		local old, new, taken, known = rows, {}, {}, {}
		for _, child in owner:GetChildren() do
			known[child] = true
		end
		local function row(item: any, make: () -> ())
			local at = #new + 1
			local r = old[at]
			if r ~= nil and not taken[at] and rivet_same(r.item, item) then
				taken[at] = true
				table.insert(new, r)
				return
			end
			for i, r in old do
				if not taken[i] and rivet_same(r.item, item) then
					taken[i] = true
					table.insert(new, r)
					return
				end
			end
			r = { item = rivet_copy(item, 0), made = {}, inner = {} }
			local outer = rivet_scope
			rivet_scope = r.inner
			local ok, err = pcall(make)
			rivet_scope = outer
			if not ok then
				error(err, 0)
			end
			for _, child in owner:GetChildren() do
				if not known[child] then
					known[child] = true
					table.insert(r.made, child)
				end
			end
			table.insert(new, r)
		end
		local outer = rivet_row
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row = outer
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
	local function stop()
		rivet_leave(sets, run)
		for _, r in rows do
			clear(r)
		end
		table.clear(rows)
	end
	run()
	rivet_join(sets, run)
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, owner)
end
local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- feed
	rivet_set(), -- fire_ready
	rivet_set(), -- ability_ready
	rivet_set(), -- view
	rivet_set(), -- mine
	rivet_set(), -- board
	rivet_set(), -- results
	rivet_set(), -- picked
	rivet_set(), -- is_ready
	rivet_set(), -- shop_open
	rivet_set(), -- health
	rivet_set(), -- max_health
	rivet_set(), -- board_open
	rivet_set(), -- Fighter.ability
	rivet_set(), -- Fighter.coins
	rivet_set(), -- Fighter.guns
	rivet_set(), -- Fighter.kills
	rivet_set(), -- Fighter.weapon
	rivet_set(), -- Fighter.wins
	rivet_set(), -- the entries of every [Weapon: int]
	rivet_set(), -- Beacon.side
	rivet_set(), -- Beacon.hp
	rivet_set(), -- Relay.side
	rivet_set(), -- Relay.hp
	rivet_set(), -- every Beacon
	rivet_set(), -- every Relay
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
rivet_watch_tag("Beacon", "BasePart", "side", rivet_shows[22])
rivet_watch_tag("Beacon", "BasePart", "hp", rivet_shows[23])
rivet_watch_tag("Relay", "BasePart", "side", rivet_shows[24])
rivet_watch_tag("Relay", "BasePart", "hp", rivet_shows[25])
rivet_watch_tag("Beacon", "BasePart", nil, rivet_shows[26])
rivet_watch_tag("Relay", "BasePart", nil, rivet_shows[27])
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
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_buy_weapon = rivet_remotes:WaitForChild("buy_weapon")
local remote_buy_ability = rivet_remotes:WaitForChild("buy_ability")
local remote_hold = rivet_remotes:WaitForChild("hold")
local remote_fell = rivet_remotes:WaitForChild("fell")
local remote_shots_flew = rivet_remotes:WaitForChild("shots_flew")
local remote_shots_landed = rivet_remotes:WaitForChild("shots_landed")
local remote_fired = rivet_remotes:WaitForChild("fired")
local remote_ability_used = rivet_remotes:WaitForChild("ability_used")
local remote_ring = rivet_remotes:WaitForChild("ring")
local remote_fire = rivet_remotes:WaitForChild("fire")
local remote_use_ability = rivet_remotes:WaitForChild("use_ability")
local remote_show_round = rivet_remotes:WaitForChild("show_round")
local remote_show_side = rivet_remotes:WaitForChild("show_side")
local remote_show_lobby = rivet_remotes:WaitForChild("show_lobby")
local remote_show_board = rivet_remotes:WaitForChild("show_board")
local remote_show_results = rivet_remotes:WaitForChild("show_results")
local remote_show_pick = rivet_remotes:WaitForChild("show_pick")
local remote_pick = rivet_remotes:WaitForChild("pick")
local remote_pick_any = rivet_remotes:WaitForChild("pick_any")
local remote_set_ready = rivet_remotes:WaitForChild("set_ready")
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
	function rivet_pack.buy_weapon(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, cases_Weapon[a1])
		at += 1
		return out
	end
	function rivet_pack.buy_ability(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, cases_Ability[a1])
		at += 1
		return out
	end
	function rivet_pack.hold(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, cases_Weapon[a1])
		at += 1
		return out
	end
	function rivet_unpack.fell(b, x)
		local len, at = buffer.len(b), 0
		local a1
		do
			local n2
			n2, at = readuint(b, at, len)
			local v1 = buffer.readstring(b, at, n2)
			at += n2
			local n4
			n4, at = readuint(b, at, len)
			local v3 = buffer.readstring(b, at, n4)
			at += n4
			local n6
			n6, at = readuint(b, at, len)
			local v5 = buffer.readstring(b, at, n6)
			at += n6
			local v7 = names_Side[buffer.readu8(b, at) + 1]
			at += 1
			a1 = {by = v1, who = v3, with = v5, side = v7}
		end
		return a1
	end
	function rivet_unpack.shots_flew(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)
		for i2 = 1, n1 do
			local v3
			do
				local v4
				v4, at = readint(b, at, len)
				local v5 = names_Weapon[buffer.readu8(b, at) + 1]
				at += 1
				local v6 = names_Side[buffer.readu8(b, at) + 1]
				at += 1
				local v7 = Vector3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				at += 12
				local v8 = Vector3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				at += 12
				v3 = {id = v4, weapon = v5, side = v6, at = v7, speed = v8}
			end
			a1[i2] = v3
		end
		return a1
	end
	function rivet_unpack.shots_landed(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)
		for i2 = 1, n1 do
			local v3
			do
				local v4
				v4, at = readint(b, at, len)
				local v5 = Vector3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				at += 12
				local v6 = buffer.readf64(b, at)
				at += 8
				local v7 = names_Side[buffer.readu8(b, at) + 1]
				at += 1
				v3 = {id = v4, at = v5, blast = v6, side = v7}
			end
			a1[i2] = v3
		end
		return a1
	end
	function rivet_unpack.show_round(b, x)
		local len, at = buffer.len(b), 0
		local a1
		do
			local v1 = names_Stage[buffer.readu8(b, at) + 1]
			at += 1
			local v2
			v2, at = readint(b, at, len)
			local v3
			v3, at = readint(b, at, len)
			local v4
			v4, at = readint(b, at, len)
			local v5
			v5, at = readint(b, at, len)
			local v6
			v6, at = readint(b, at, len)
			local v7
			v7, at = readint(b, at, len)
			local v8
			v8, at = readint(b, at, len)
			a1 = {stage = v1, seconds = v2, red_kills = v3, blue_kills = v4, red_players = v5, blue_players = v6, ready = v7, waiting = v8}
		end
		return a1
	end
	function rivet_unpack.show_side(b, x)
		local at = 0
		local a1 = names_Side[buffer.readu8(b, at) + 1]
		at += 1
		return a1
	end
	function rivet_unpack.show_board(b, x)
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
				local v6 = names_Side[buffer.readu8(b, at) + 1]
				at += 1
				local v7
				v7, at = readint(b, at, len)
				local v8
				v8, at = readint(b, at, len)
				local v9
				v9, at = readint(b, at, len)
				local v10
				v10, at = readint(b, at, len)
				v3 = {name = v4, side = v6, kills = v7, deaths = v8, hurt = v9, broke = v10}
			end
			a1[i2] = v3
		end
		return a1
	end
	function rivet_unpack.show_results(b, x)
		local len, at = buffer.len(b), 0
		local a1
		do
			local v1
			local t2 = buffer.readu8(b, at)
			at += 1
			if t2 == 1 then
				local v3 = names_Side[buffer.readu8(b, at) + 1]
				at += 1
				v1 = v3
			end
			local n5
			n5, at = readuint(b, at, len)
			local v4 = buffer.readstring(b, at, n5)
			at += n5
			local n7
			n7, at = readuint(b, at, len)
			local v6 = table.create(n7)
			for i8 = 1, n7 do
				local v9
				do
					local n11
					n11, at = readuint(b, at, len)
					local v10 = buffer.readstring(b, at, n11)
					at += n11
					local v12 = names_Side[buffer.readu8(b, at) + 1]
					at += 1
					local v13
					v13, at = readint(b, at, len)
					local v14
					v14, at = readint(b, at, len)
					local v15
					v15, at = readint(b, at, len)
					local v16
					v16, at = readint(b, at, len)
					v9 = {name = v10, side = v12, kills = v13, deaths = v14, hurt = v15, broke = v16}
				end
				v6[i8] = v9
			end
			a1 = {winner = v1, best = v4, rows = v6}
		end
		return a1
	end
	function rivet_unpack.show_pick(b, x)
		local len, at = buffer.len(b), 0
		local a1
		local t1 = buffer.readu8(b, at)
		at += 1
		if t1 == 1 then
			local v2 = names_Side[buffer.readu8(b, at) + 1]
			at += 1
			a1 = v2
		end
		local a2 = buffer.readu8(b, at) == 1
		at += 1
		return a1, a2
	end
	function rivet_pack.pick(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, cases_Side[a1])
		at += 1
		return out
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
		rivet_show(table.unpack(shows))
	end)
	return mine
end
local Fighter = rivet_mine("Fighter", function()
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
}, rivet_shows[15], rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[21])
local flash
local function weapons()
	return {"Blaster", "Scatter", "Lance", "Mortar"}
end
local function abilities()
	return {"Dash", "Shield", "Mend", "Turret"}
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
@native local function fly(at: vector, speed: vector, dt: number)
	return at + speed * dt
end
@native local function fall(speed: vector, dt: number, drops: boolean)
	return if drops then speed - Vector3.new(0, 60 * dt, 0) else speed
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
	local _1 = math.round(30 * 2 ^ (level - 2))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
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
@native local function beacon_of(side: string)
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == side then
			return beacon_
		end
	end
	return nil
end
local function beacon_hp(side: string)
	local _3
	local it = beacon_of(side)
	if it ~= nil then
		_3 = rivet_Beacon_hp(it)
	else
		_3 = nil
	end
	local _2 = _3
	if _2 == nil then
		_2 = 0
	end
	return _2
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
local note: string = ""
local notes: number = 0
@native local function tell(text: string)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes
	task.delay(4, rivet_thread("`after` at fighter.rivet:26", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local feed: {any} = {}
@native local function fell(line: {any})
	table.insert(feed, {fell = line, ends = os.clock() + 8})
	rivet_show(rivet_shows[2])
	local feed_len: number = #feed
	if feed_len > 5 then
		local last: {any} = {}
		for i = feed_len - 4, feed_len do
			table.insert(last, feed[i] or rivet_past_end(feed, i))
		end
		feed = last
		rivet_show(rivet_shows[2])
	end
	task.delay(8.1, rivet_thread("`after` at combat.rivet:52", @native function()
		do
			local _4 = feed
			local _5 = 0
			for _6 = 1, #_4 do
				local l = _4[_6]
				if l.ends > os.clock() then
					_5 += 1
					_4[_5] = l
				end
			end
			for _6 = #_4, _5 + 1, -1 do
				_4[_6] = nil
			end
		end
		rivet_show(rivet_shows[2])
	end, true))
end
remote_fell.OnClientEvent:Connect(rivet_thread("remote `fell`", function(...)
	fell(rivet_unpack.fell(...))
end, true))
local drawn: {any} = {}
local ids: {any} = {}
@native local function shots_flew(list: {any})
	for _, f: {any} in list do
		local part = Instance.new("Part")
		part.Name = "Shot"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1, 1, 1) * shot_size(f.weapon)
		part.CFrame = CFrame.new(f.at)
		part.Color = side_color(f.side)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CastShadow = false
		part.Parent = workspace
		local f_id: number = f.id
		drawn[f_id] = {part = part, speed = f.speed, drops = gun(f.weapon).drops}
		table.insert(ids, f_id)
	end
end
remote_shots_flew.OnClientEvent:Connect(rivet_thread("remote `shots_flew`", function(...)
	shots_flew(rivet_unpack.shots_flew(...))
end, true))
@native local function shots_landed(list: {any})
	for _, l: {any} in list do
		local d: {any}? = drawn[l.id]
		if d ~= nil then
			d.part:Destroy()
			drawn[l.id] = nil
		end
		local l_blast: number = l.blast
		if l_blast > 0 then
			flash(l.at, side_color(l.side), l_blast * 2)
		else
			flash(l.at, GOLD, 2.5)
		end
	end
	do
		local _7 = 0
		for _8 = 1, #ids do
			local id = ids[_8]
			if drawn[id] ~= nil then
				_7 += 1
				ids[_7] = id
			end
		end
		for _8 = #ids, _7 + 1, -1 do
			ids[_8] = nil
		end
	end
end
remote_shots_landed.OnClientEvent:Connect(rivet_thread("remote `shots_landed`", function(...)
	shots_landed(rivet_unpack.shots_landed(...))
end, true))
@native function flash(at: vector, color: Color3, size: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at)
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace
	task.delay(0.2, rivet_thread("`after` at shots.rivet:268", function()
		part:Destroy()
	end, true))
end
do
	RunService.RenderStepped:Connect(rivet_thread("`on` at shots.rivet:274", @native function(dt: number)
		for _, id: number in ids do
			local d: {any} = drawn[id]
			if d == nil then
				continue
			end
			local d_part = d.part
			d_part.Position = fly(d_part.Position, d.speed, dt)
			d.speed = fall(d.speed, dt, d.drops)
		end
	end, true))
end
local fire_ready: boolean = true
local ability_ready: boolean = true
local function fired(seconds: number)
	fire_ready = false
	rivet_show(rivet_shows[3])
	task.delay(seconds, rivet_thread("`after` at weapons.rivet:40", function()
		fire_ready = true
		rivet_show(rivet_shows[3])
	end, true))
end
remote_fired.OnClientEvent:Connect(rivet_thread("remote `fired`", fired, true))
local function ability_used(seconds: number)
	ability_ready = false
	rivet_show(rivet_shows[4])
	task.delay(seconds, rivet_thread("`after` at weapons.rivet:47", function()
		ability_ready = true
		rivet_show(rivet_shows[4])
	end, true))
end
remote_ability_used.OnClientEvent:Connect(rivet_thread("remote `ability_used`", ability_used, true))
local function ring(at: vector, color: Color3, size: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.4, size, size)
	part.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90))
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Transparency = 0.5
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = workspace
	task.delay(0.4, rivet_thread("`after` at weapons.rivet:66", function()
		part:Destroy()
	end, true))
end
remote_ring.OnClientEvent:Connect(rivet_thread("remote `ring`", ring, true))
local view: {any} = {stage = "Waiting", seconds = 0, red_kills = 0, blue_kills = 0, red_players = 0, blue_players = 0, ready = 0, waiting = 0}
local mine: string? = nil
local board: {any} = {}
local results: {any} = {winner = nil, best = "", rows = {}}
local picked: string? = nil
local is_ready: boolean = false
local function show_round(round: {any})
	view = round
	rivet_show(rivet_shows[5])
end
remote_show_round.OnClientEvent:Connect(rivet_thread("remote `show_round`", function(...)
	show_round(rivet_unpack.show_round(...))
end, true))
@native local function show_side(side: string)
	mine = side
	rivet_show(rivet_shows[6])
end
remote_show_side.OnClientEvent:Connect(rivet_thread("remote `show_side`", function(...)
	show_side(rivet_unpack.show_side(...))
end, true))
local function show_lobby()
	mine = nil
	rivet_show(rivet_shows[6])
	picked = nil
	rivet_show(rivet_shows[9])
	is_ready = false
	rivet_show(rivet_shows[10])
end
remote_show_lobby.OnClientEvent:Connect(rivet_thread("remote `show_lobby`", show_lobby, true))
local function show_board(rows_: {any})
	board = rows_
	rivet_show(rivet_shows[7])
end
remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", function(...)
	show_board(rivet_unpack.show_board(...))
end, true))
local function show_results(end_: {any})
	results = end_
	rivet_show(rivet_shows[8])
end
remote_show_results.OnClientEvent:Connect(rivet_thread("remote `show_results`", function(...)
	show_results(rivet_unpack.show_results(...))
end, true))
local function show_pick(side: string?, ok: boolean)
	picked = side
	rivet_show(rivet_shows[9])
	is_ready = ok
	rivet_show(rivet_shows[10])
end
remote_show_pick.OnClientEvent:Connect(rivet_thread("remote `show_pick`", function(...)
	show_pick(rivet_unpack.show_pick(...))
end, true))
local shop_open: boolean = false
local function pay_color(cost: number)
	return if Fighter.record.coins >= cost then GREEN else GREY
end
local function weapon_button(weapon: string)
	local level: number = Fighter.record.guns[weapon]
	if level == nil then
		return `{weapon_price(weapon)}`
	end
	return if level >= 5 then "Best" else `Level {level + 1}: {upgrade_price(level + 1)}`
end
local function weapon_cost(weapon: string)
	local level: number = Fighter.record.guns[weapon]
	if level == nil then
		return weapon_price(weapon)
	end
	return if level >= 5 then 1000000 else upgrade_price(level + 1)
end
local function weapon_row(weapon: string, order: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 58)
	frame.LayoutOrder = order
	local function _9()
		return if Fighter.record.weapon == weapon then DARK else PANEL
	end
	rivet_follow(frame, "BackgroundColor3", _9, rivet_shows[19])
	do
		do
			local _10 = Instance.new("UICorner")
			_10.CornerRadius = UDim.new(0, 8)
			_10.Parent = frame
		end
		do
			local _11 = Instance.new("TextLabel")
			local function _12()
				local _13 = weapon_name(weapon)
				local _14
				local level: number? = Fighter.record.guns[weapon]
				if level ~= nil then
					_14 = `  level {level}`
				else
					_14 = ""
				end
				return `{order}  {_13}{_14}`
			end
			rivet_follow(_11, "Text", _12, rivet_shows[17], rivet_shows[21])
			_11.Position = UDim2.new(0, 10, 0, 4)
			_11.Size = UDim2.new(1, -250, 0, 28)
			_11.BackgroundTransparency = 1
			_11.TextColor3 = LIGHT
			_11.TextScaled = true
			_11.TextXAlignment = Enum.TextXAlignment.Left
			_11.Font = Enum.Font.BuilderSansBold
			_11.Parent = frame
		end
		do
			local _15 = Instance.new("TextLabel")
			_15.Text = weapon_says(weapon)
			_15.Position = UDim2.new(0, 10, 0, 32)
			_15.Size = UDim2.new(1, -250, 0, 20)
			_15.BackgroundTransparency = 1
			_15.TextColor3 = GOLD
			_15.TextScaled = true
			_15.TextXAlignment = Enum.TextXAlignment.Left
			_15.Parent = frame
		end
		local take = Instance.new("TextButton")
		local function _16()
			return if Fighter.record.weapon == weapon then "In hand" else "Hold"
		end
		rivet_follow(take, "Text", _16, rivet_shows[19])
		local function _17()
			return Fighter.record.guns[weapon] ~= nil
		end
		rivet_follow(take, "Visible", _17, rivet_shows[17], rivet_shows[21])
		take.Position = UDim2.new(1, -236, 0.5, -20)
		take.Size = UDim2.new(0, 80, 0, 40)
		take.BackgroundColor3 = GREY
		take.TextColor3 = LIGHT
		take.TextScaled = true
		do
			do
				local _18 = Instance.new("UICorner")
				_18.CornerRadius = UDim.new(0, 6)
				_18.Parent = take
			end
		end
		take.Parent = frame
		take.Activated:Connect(rivet_thread("`on` at shop.rivet:55", function()
			remote_hold:FireServer(rivet_pack.hold(weapon))
		end, true))
		local buy = Instance.new("TextButton")
		local function _19()
			return weapon_button(weapon)
		end
		rivet_follow(buy, "Text", _19, rivet_shows[17], rivet_shows[21])
		buy.Position = UDim2.new(1, -148, 0.5, -20)
		buy.Size = UDim2.new(0, 140, 0, 40)
		local function _20()
			return pay_color(weapon_cost(weapon))
		end
		rivet_follow(buy, "BackgroundColor3", _20, rivet_shows[16], rivet_shows[17], rivet_shows[21])
		buy.TextColor3 = LIGHT
		buy.TextScaled = true
		buy.Font = Enum.Font.BuilderSansBold
		do
			do
				local _21 = Instance.new("UICorner")
				_21.CornerRadius = UDim.new(0, 6)
				_21.Parent = buy
			end
		end
		buy.Parent = frame
		buy.Activated:Connect(rivet_thread("`on` at shop.rivet:69", function()
			remote_buy_weapon:FireServer(rivet_pack.buy_weapon(weapon))
		end, true))
	end
	return frame
end
local function ability_row(ability: string, order: number)
	local owned: boolean = Fighter.record.powers[ability] == true
	local frame_ = Instance.new("Frame")
	frame_.Size = UDim2.new(1, 0, 0, 58)
	frame_.LayoutOrder = order
	local function _22()
		return if Fighter.record.ability == ability then DARK else PANEL
	end
	rivet_follow(frame_, "BackgroundColor3", _22, rivet_shows[15])
	do
		do
			local _23 = Instance.new("UICorner")
			_23.CornerRadius = UDim.new(0, 8)
			_23.Parent = frame_
		end
		do
			local _24 = Instance.new("TextLabel")
			_24.Text = ability_name(ability)
			_24.Position = UDim2.new(0, 10, 0, 4)
			_24.Size = UDim2.new(1, -170, 0, 28)
			_24.BackgroundTransparency = 1
			_24.TextColor3 = ability_color(ability)
			_24.TextScaled = true
			_24.TextXAlignment = Enum.TextXAlignment.Left
			_24.Font = Enum.Font.BuilderSansBold
			_24.Parent = frame_
		end
		do
			local _25 = Instance.new("TextLabel")
			_25.Text = ability_says(ability)
			_25.Position = UDim2.new(0, 10, 0, 32)
			_25.Size = UDim2.new(1, -170, 0, 20)
			_25.BackgroundTransparency = 1
			_25.TextColor3 = GOLD
			_25.TextScaled = true
			_25.TextXAlignment = Enum.TextXAlignment.Left
			_25.Parent = frame_
		end
		local take = Instance.new("TextButton")
		local function _26()
			return if Fighter.record.ability == ability then "On Q" else if owned then "Use on Q" else `{ability_price(ability)}`
		end
		rivet_follow(take, "Text", _26, rivet_shows[15])
		take.Position = UDim2.new(1, -148, 0.5, -20)
		take.Size = UDim2.new(0, 140, 0, 40)
		local function _27()
			return if owned then GREY else pay_color(ability_price(ability))
		end
		rivet_follow(take, "BackgroundColor3", _27, rivet_shows[16])
		take.TextColor3 = LIGHT
		take.TextScaled = true
		take.Font = Enum.Font.BuilderSansBold
		do
			do
				local _28 = Instance.new("UICorner")
				_28.CornerRadius = UDim.new(0, 6)
				_28.Parent = take
			end
		end
		take.Parent = frame_
		take.Activated:Connect(rivet_thread("`on` at shop.rivet:109", function()
			remote_buy_ability:FireServer(rivet_pack.buy_ability(ability))
		end, true))
	end
	return frame_
end
do
	local function _29()
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = player:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
		if gui == nil then
			return
		end
		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Shop"
		screengui.ResetOnSpawn = false
		do
			local toggle = Instance.new("TextButton")
			local function _30()
				return if shop_open then "Close (B)" else "Shop (B)"
			end
			rivet_follow(toggle, "Text", _30, rivet_shows[11])
			toggle.Position = UDim2.new(1, -152, 0, 16)
			toggle.Size = UDim2.new(0, 136, 0, 40)
			toggle.BackgroundColor3 = GOLD
			toggle.TextColor3 = PANEL
			toggle.TextScaled = true
			toggle.Font = Enum.Font.BuilderSansBold
			do
				do
					local _31 = Instance.new("UICorner")
					_31.CornerRadius = UDim.new(0, 8)
					_31.Parent = toggle
				end
			end
			toggle.Parent = screengui
			toggle.Activated:Connect(rivet_thread("`on` at shop.rivet:130", function()
				shop_open = not shop_open
				rivet_show(rivet_shows[11])
			end, true))
			local frame__ = Instance.new("Frame")
			local function _32()
				return shop_open
			end
			rivet_follow(frame__, "Visible", _32, rivet_shows[11])
			frame__.Position = UDim2.new(0.5, -320, 0.5, -250)
			frame__.Size = UDim2.new(0, 640, 0, 500)
			frame__.BackgroundColor3 = PANEL
			frame__.BackgroundTransparency = 0.05
			do
				do
					local _33 = Instance.new("UICorner")
					_33.CornerRadius = UDim.new(0, 12)
					_33.Parent = frame__
				end
				do
					local _34 = Instance.new("UIPadding")
					_34.PaddingTop = UDim.new(0, 10)
					_34.PaddingBottom = UDim.new(0, 10)
					_34.PaddingLeft = UDim.new(0, 10)
					_34.PaddingRight = UDim.new(0, 10)
					_34.Parent = frame__
				end
				do
					local _35 = Instance.new("UIListLayout")
					_35.Padding = UDim.new(0, 6)
					_35.SortOrder = Enum.SortOrder.LayoutOrder
					_35.Parent = frame__
				end
				do
					local _36 = Instance.new("TextLabel")
					local function _37()
						return `Shop: {Fighter.record.coins} coins`
					end
					rivet_follow(_36, "Text", _37, rivet_shows[16])
					_36.Size = UDim2.new(1, 0, 0, 30)
					_36.LayoutOrder = 0
					_36.BackgroundTransparency = 1
					_36.TextColor3 = GOLD
					_36.TextScaled = true
					_36.Font = Enum.Font.BuilderSansBold
					_36.Parent = frame__
				end
				do
					for i = 1, 4 do
						local _38 = weapons()
						weapon_row(_38[i] or rivet_past_end(_38, i), i).Parent = frame__
					end
				end
				do
					for i = 1, 4 do
						local _39 = abilities()
						ability_row(_39[i] or rivet_past_end(_39, i), 10 + i).Parent = frame__
					end
				end
				local pack = Instance.new("TextButton")
				pack.Text = `{250} coins for Robux`
				pack.Size = UDim2.new(1, 0, 0, 44)
				pack.LayoutOrder = 20
				pack.BackgroundColor3 = ROBUX
				pack.TextColor3 = LIGHT
				pack.TextScaled = true
				pack.Font = Enum.Font.BuilderSansBold
				do
					do
						local _40 = Instance.new("UICorner")
						_40.CornerRadius = UDim.new(0, 8)
						_40.Parent = pack
					end
				end
				pack.Parent = frame__
				pack.Activated:Connect(rivet_thread("`on` at shop.rivet:169", function()
					game:GetService("MarketplaceService"):PromptProductPurchase(game:GetService("Players").LocalPlayer, 3485522871)
				end, true))
			end
			frame__.Parent = screengui
		end
		screengui.Parent = gui
	end
	_29()
end
local health: number = 100
local max_health: number = 100
local board_open: boolean = false
local function round_text()
	local _41 = view.stage
	if _41 == "Waiting" then
		return "Waiting for players"
	elseif _41 == "Starting" then
		return `The match starts in {view.seconds}`
	elseif _41 == "Fighting" then
		return clock(view.seconds)
	else
		local side: string? = results.winner
		if side ~= nil then
			return `{side_name(side)} wins!`
		else
			return "A draw"
		end
	end
end
local function side_text()
	local side: string? = mine
	if side ~= nil then
		return `You are {side_name(side)}: break the other beacon`
	else
		return "In the lobby"
	end
end
local function kills(side: string)
	return if side == "Red" then view.red_kills else view.blue_kills
end
local function relay_marks(side: string)
	local up: number = relays_up(side)
	return if up == 0 then "relays down" else if up == 1 then "1 relay" else `{up} relays`
end
local function beacon_bar(side: string, x: number)
	local frame___ = Instance.new("Frame")
	frame___.Position = UDim2.new(x, 12, 0, 46)
	frame___.Size = UDim2.new(0.5, -24, 0, 34)
	frame___.BackgroundTransparency = 1
	do
		local frame____ = Instance.new("Frame")
		frame____.Size = UDim2.new(1, 0, 0, 14)
		frame____.BackgroundColor3 = GREY
		do
			do
				local _42 = Instance.new("UICorner")
				_42.CornerRadius = UDim.new(0, 7)
				_42.Parent = frame____
			end
			local frame_____ = Instance.new("Frame")
			local function _43()
				return UDim2.new(beacon_hp(side) / 1000, 0, 1, 0)
			end
			rivet_follow(frame_____, "Size", _43, rivet_shows[22], rivet_shows[23], rivet_shows[26])
			frame_____.BackgroundColor3 = side_color(side)
			do
				do
					local _44 = Instance.new("UICorner")
					_44.CornerRadius = UDim.new(0, 7)
					_44.Parent = frame_____
				end
			end
			frame_____.Parent = frame____
		end
		frame____.Parent = frame___
		do
			local _45 = Instance.new("TextLabel")
			local function _46()
				return `{side_name(side)} {beacon_hp(side)}   {relay_marks(side)}   {kills(side)} kills`
			end
			rivet_follow(_45, "Text", _46, rivet_shows[5], rivet_shows[22], rivet_shows[23], rivet_shows[24], rivet_shows[25], rivet_shows[26], rivet_shows[27])
			_45.Position = UDim2.new(0, 0, 0, 17)
			_45.Size = UDim2.new(1, 0, 0, 16)
			_45.BackgroundTransparency = 1
			_45.TextColor3 = LIGHT
			_45.TextScaled = true
			_45.Parent = frame___
		end
	end
	return frame___
end
local function weapon_text()
	local weapon: string = Fighter.record.weapon
	local level: number = Fighter.record.guns[weapon] or 1
	return `{weapon_name(weapon)} {level}: click`
end
@native local function owned_text()
	local text: string = ""
	local key: number = 1
	for _, weapon: string in weapons() do
		if Fighter.record.guns[weapon] ~= nil then
			text = text .. `{key} {weapon_name(weapon)}   `
		end
		key += 1
	end
	return text
end
local function pick_color(side: string?)
	return if picked == side then maybe_color(side) else DARK
end
local function lobby_text()
	local _47 = view.stage
	if _47 == "Starting" then
		return `Starts in {view.seconds}   {view.ready} of {view.waiting} ready`
	elseif _47 == "Waiting" then
		return "Waiting for players"
	else
		return "A match is on: you join the next one"
	end
end
local function row_label(row: {any}, order: number)
	local _48 = Instance.new("TextLabel")
	_48.Text = `{row.name}    {row.kills} / {row.deaths}    {row.hurt} hurt    {row.broke} broken`
	_48.Size = UDim2.new(1, 0, 0, 26)
	_48.LayoutOrder = order
	_48.BackgroundColor3 = side_color(row.side)
	_48.BackgroundTransparency = 0.6
	_48.TextColor3 = LIGHT
	_48.TextScaled = true
	_48.TextXAlignment = Enum.TextXAlignment.Left
	return _48
end
@native local function rows_of(list: {any}, side: string)
	local out: {any} = {}
	for _, row: {any} in list do
		if row.side == side then
			table.insert(out, row)
		end
	end
	return out
end
local function side_title(side: string)
	local _49 = Instance.new("TextLabel")
	_49.Text = side_name(side)
	_49.Size = UDim2.new(1, 0, 0, 28)
	_49.LayoutOrder = 0
	_49.BackgroundTransparency = 1
	_49.TextColor3 = side_color(side)
	_49.TextScaled = true
	_49.Font = Enum.Font.BuilderSansBold
	return _49
end
local function result_list(side: string, x: number)
	local frame______ = Instance.new("Frame")
	frame______.Position = UDim2.new(x, 8, 0, 44)
	frame______.Size = UDim2.new(0.5, -16, 1, -52)
	frame______.BackgroundTransparency = 1
	do
		do
			local _50 = Instance.new("UIListLayout")
			_50.Padding = UDim.new(0, 4)
			_50.SortOrder = Enum.SortOrder.LayoutOrder
			_50.Parent = frame______
		end
		side_title(side).Parent = frame______
		@native local function _51()
			for _, row: {any} in rows_of(results.rows, side) do
				rivet_row(row, function()
					row_label(row, 1).Parent = frame______
				end)
			end
		end
		rivet_rows(frame______, _51, rivet_shows[8])
	end
	return frame______
end
local function board_list(side: string, x: number)
	local frame_______ = Instance.new("Frame")
	frame_______.Position = UDim2.new(x, 8, 0, 44)
	frame_______.Size = UDim2.new(0.5, -16, 1, -52)
	frame_______.BackgroundTransparency = 1
	do
		do
			local _52 = Instance.new("UIListLayout")
			_52.Padding = UDim.new(0, 4)
			_52.SortOrder = Enum.SortOrder.LayoutOrder
			_52.Parent = frame_______
		end
		side_title(side).Parent = frame_______
		@native local function _53()
			for _, row: {any} in rows_of(board, side) do
				rivet_row(row, function()
					row_label(row, 1).Parent = frame_______
				end)
			end
		end
		rivet_rows(frame_______, _53, rivet_shows[7])
	end
	return frame_______
end
local function feed_text(line: {any})
	local line_fell: {any} = line.fell
	return `{line_fell.by}  [{line_fell.with}]  {line_fell.who}`
end
do
	local function _54()
		local player = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = player:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
		if gui == nil then
			return
		end
		local screengui_ = Instance.new("ScreenGui")
		screengui_.Name = "Beacons"
		screengui_.ResetOnSpawn = false
		do
			local frame________ = Instance.new("Frame")
			frame________.Position = UDim2.new(0.5, -260, 0, 12)
			frame________.Size = UDim2.new(0, 520, 0, 88)
			frame________.BackgroundColor3 = PANEL
			frame________.BackgroundTransparency = 0.1
			do
				do
					local _55 = Instance.new("UICorner")
					_55.CornerRadius = UDim.new(0, 10)
					_55.Parent = frame________
				end
				do
					local _56 = Instance.new("TextLabel")
					local function _57()
						return round_text()
					end
					rivet_follow(_56, "Text", _57, rivet_shows[5], rivet_shows[8])
					_56.Position = UDim2.new(0, 12, 0, 6)
					_56.Size = UDim2.new(1, -24, 0, 34)
					_56.BackgroundTransparency = 1
					local function _58()
						return if view.stage == "Over" then maybe_color(results.winner) else LIGHT
					end
					rivet_follow(_56, "TextColor3", _58, rivet_shows[5], rivet_shows[8])
					_56.TextScaled = true
					_56.Font = Enum.Font.BuilderSansBold
					_56.Parent = frame________
				end
				beacon_bar("Red", 0).Parent = frame________
				beacon_bar("Blue", 0.5).Parent = frame________
			end
			frame________.Parent = screengui_
			local textlabel = Instance.new("TextLabel")
			local function _59()
				return side_text()
			end
			rivet_follow(textlabel, "Text", _59, rivet_shows[6])
			textlabel.Position = UDim2.new(0.5, -200, 0, 108)
			textlabel.Size = UDim2.new(0, 400, 0, 28)
			local function _60()
				return maybe_color(mine)
			end
			rivet_follow(textlabel, "BackgroundColor3", _60, rivet_shows[6])
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold
			do
				do
					local _61 = Instance.new("UICorner")
					_61.CornerRadius = UDim.new(0, 8)
					_61.Parent = textlabel
				end
			end
			textlabel.Parent = screengui_
			do
				local _62 = Instance.new("TextLabel")
				local function _63()
					return `{Fighter.record.coins} coins    {Fighter.record.wins} wins`
				end
				rivet_follow(_62, "Text", _63, rivet_shows[16], rivet_shows[20])
				_62.Position = UDim2.new(0, 16, 0, 16)
				_62.Size = UDim2.new(0, 300, 0, 32)
				_62.BackgroundTransparency = 1
				_62.TextColor3 = GOLD
				_62.TextStrokeTransparency = 0.4
				_62.TextScaled = true
				_62.TextXAlignment = Enum.TextXAlignment.Left
				_62.Font = Enum.Font.BuilderSansBold
				_62.Parent = screengui_
			end
			local frame_________ = Instance.new("Frame")
			frame_________.Position = UDim2.new(1, -336, 0, 70)
			frame_________.Size = UDim2.new(0, 320, 0, 160)
			frame_________.BackgroundTransparency = 1
			do
				do
					local _64 = Instance.new("UIListLayout")
					_64.Padding = UDim.new(0, 4)
					_64.SortOrder = Enum.SortOrder.LayoutOrder
					_64.Parent = frame_________
				end
				@native local function _65()
					for _, line: {any} in feed do
						rivet_row(line, function()
							do
								local _66 = Instance.new("TextLabel")
								_66.Text = feed_text(line)
								_66.Size = UDim2.new(1, 0, 0, 26)
								_66.BackgroundColor3 = side_color(line.fell.side)
								_66.BackgroundTransparency = 0.35
								_66.TextColor3 = LIGHT
								_66.TextScaled = true
								_66.Parent = frame_________
							end
						end)
					end
				end
				rivet_rows(frame_________, _65, rivet_shows[2])
			end
			frame_________.Parent = screengui_
			local frame__________ = Instance.new("Frame")
			local function _67()
				return mine ~= nil
			end
			rivet_follow(frame__________, "Visible", _67, rivet_shows[6])
			frame__________.Position = UDim2.new(0, 16, 1, -60)
			frame__________.Size = UDim2.new(0, 260, 0, 40)
			frame__________.BackgroundColor3 = PANEL
			do
				do
					local _68 = Instance.new("UICorner")
					_68.CornerRadius = UDim.new(0, 8)
					_68.Parent = frame__________
				end
				local frame___________ = Instance.new("Frame")
				local function _69()
					return UDim2.new(math.max(0, health / max_health), 0, 1, 0)
				end
				rivet_follow(frame___________, "Size", _69, rivet_shows[12], rivet_shows[13])
				local function _70()
					return if health > max_health / 3 then GREEN else RED
				end
				rivet_follow(frame___________, "BackgroundColor3", _70, rivet_shows[12], rivet_shows[13])
				do
					do
						local _71 = Instance.new("UICorner")
						_71.CornerRadius = UDim.new(0, 8)
						_71.Parent = frame___________
					end
				end
				frame___________.Parent = frame__________
				do
					local _72 = Instance.new("TextLabel")
					local function _73()
						local _74 = math.ceil(health)
						if _74 * 0 ~= 0 then rivet_whole("math.ceil") end
						return `{_74}`
					end
					rivet_follow(_72, "Text", _73, rivet_shows[12])
					_72.Size = UDim2.new(1, 0, 1, 0)
					_72.BackgroundTransparency = 1
					_72.TextColor3 = LIGHT
					_72.TextScaled = true
					_72.Font = Enum.Font.BuilderSansBold
					_72.Parent = frame__________
				end
			end
			frame__________.Parent = screengui_
			local frame____________ = Instance.new("Frame")
			local function _75()
				return mine ~= nil
			end
			rivet_follow(frame____________, "Visible", _75, rivet_shows[6])
			frame____________.Position = UDim2.new(0.5, -240, 1, -96)
			frame____________.Size = UDim2.new(0, 480, 0, 84)
			frame____________.BackgroundTransparency = 1
			do
				local textlabel_ = Instance.new("TextLabel")
				local function _76()
					return weapon_text()
				end
				rivet_follow(textlabel_, "Text", _76, rivet_shows[17], rivet_shows[19], rivet_shows[21])
				textlabel_.Size = UDim2.new(0.5, -6, 0, 52)
				local function _77()
					return if fire_ready then maybe_color(mine) else GREY
				end
				rivet_follow(textlabel_, "BackgroundColor3", _77, rivet_shows[3], rivet_shows[6])
				textlabel_.TextColor3 = LIGHT
				textlabel_.TextScaled = true
				textlabel_.Font = Enum.Font.BuilderSansBold
				do
					do
						local _78 = Instance.new("UICorner")
						_78.CornerRadius = UDim.new(0, 10)
						_78.Parent = textlabel_
					end
				end
				textlabel_.Parent = frame____________
				local textlabel__ = Instance.new("TextLabel")
				local function _79()
					return if ability_ready then `Q: {ability_name(Fighter.record.ability)}` else `Q: {ability_name(Fighter.record.ability)}, charging`
				end
				rivet_follow(textlabel__, "Text", _79, rivet_shows[4], rivet_shows[15])
				textlabel__.Position = UDim2.new(0.5, 6, 0, 0)
				textlabel__.Size = UDim2.new(0.5, -6, 0, 52)
				local function _80()
					return if ability_ready then ability_color(Fighter.record.ability) else GREY
				end
				rivet_follow(textlabel__, "BackgroundColor3", _80, rivet_shows[4], rivet_shows[15])
				textlabel__.TextColor3 = PANEL
				textlabel__.TextScaled = true
				textlabel__.Font = Enum.Font.BuilderSansBold
				do
					do
						local _81 = Instance.new("UICorner")
						_81.CornerRadius = UDim.new(0, 10)
						_81.Parent = textlabel__
					end
				end
				textlabel__.Parent = frame____________
				do
					local _82 = Instance.new("TextLabel")
					local function _83()
						return owned_text()
					end
					rivet_follow(_82, "Text", _83, rivet_shows[17], rivet_shows[21])
					_82.Position = UDim2.new(0, 0, 0, 58)
					_82.Size = UDim2.new(1, 0, 0, 22)
					_82.BackgroundTransparency = 1
					_82.TextColor3 = LIGHT
					_82.TextStrokeTransparency = 0.5
					_82.TextScaled = true
					_82.Parent = frame____________
				end
			end
			frame____________.Parent = screengui_
			do
				local _84 = Instance.new("TextLabel")
				local function _85()
					return note
				end
				rivet_follow(_84, "Text", _85, rivet_shows[1])
				local function _86()
					return note ~= ""
				end
				rivet_follow(_84, "Visible", _86, rivet_shows[1])
				_84.Position = UDim2.new(0.5, -260, 1, -148)
				_84.Size = UDim2.new(0, 520, 0, 36)
				_84.BackgroundColor3 = PANEL
				_84.BackgroundTransparency = 0.2
				_84.TextColor3 = LIGHT
				_84.TextScaled = true
				_84.Parent = screengui_
			end
			local frame_____________ = Instance.new("Frame")
			local function _87()
				return mine == nil and view.stage ~= "Over"
			end
			rivet_follow(frame_____________, "Visible", _87, rivet_shows[5], rivet_shows[6])
			frame_____________.Position = UDim2.new(0.5, -230, 0.5, -90)
			frame_____________.Size = UDim2.new(0, 460, 0, 200)
			frame_____________.BackgroundColor3 = PANEL
			frame_____________.BackgroundTransparency = 0.1
			do
				do
					local _88 = Instance.new("UICorner")
					_88.CornerRadius = UDim.new(0, 12)
					_88.Parent = frame_____________
				end
				do
					local _89 = Instance.new("TextLabel")
					_89.Text = "Pick a side"
					_89.Position = UDim2.new(0, 12, 0, 8)
					_89.Size = UDim2.new(1, -24, 0, 30)
					_89.BackgroundTransparency = 1
					_89.TextColor3 = LIGHT
					_89.TextScaled = true
					_89.Font = Enum.Font.BuilderSansBold
					_89.Parent = frame_____________
				end
				local red = Instance.new("TextButton")
				local function _90()
					return `Red  {view.red_players}`
				end
				rivet_follow(red, "Text", _90, rivet_shows[5])
				red.Position = UDim2.new(0, 12, 0, 46)
				red.Size = UDim2.new(0.33, -16, 0, 48)
				local function _91()
					return pick_color("Red")
				end
				rivet_follow(red, "BackgroundColor3", _91, rivet_shows[9])
				red.TextColor3 = LIGHT
				red.TextScaled = true
				red.Font = Enum.Font.BuilderSansBold
				do
					do
						local _92 = Instance.new("UICorner")
						_92.CornerRadius = UDim.new(0, 8)
						_92.Parent = red
					end
					do
						local _93 = Instance.new("UIStroke")
						_93.Color = RED
						_93.Thickness = 2
						_93.Parent = red
					end
				end
				red.Parent = frame_____________
				red.Activated:Connect(rivet_thread("`on` at screen.rivet:302", function()
					remote_pick:FireServer(rivet_pack.pick("Red"))
				end, true))
				local any = Instance.new("TextButton")
				any.Text = "Any"
				any.Position = UDim2.new(0.33, 4, 0, 46)
				any.Size = UDim2.new(0.34, -8, 0, 48)
				local function _94()
					return pick_color(nil)
				end
				rivet_follow(any, "BackgroundColor3", _94, rivet_shows[9])
				any.TextColor3 = LIGHT
				any.TextScaled = true
				any.Font = Enum.Font.BuilderSansBold
				do
					do
						local _95 = Instance.new("UICorner")
						_95.CornerRadius = UDim.new(0, 8)
						_95.Parent = any
					end
					do
						local _96 = Instance.new("UIStroke")
						_96.Color = GREY
						_96.Thickness = 2
						_96.Parent = any
					end
				end
				any.Parent = frame_____________
				any.Activated:Connect(rivet_thread("`on` at screen.rivet:317", function()
					remote_pick_any:FireServer()
				end, true))
				local blue = Instance.new("TextButton")
				local function _97()
					return `Blue  {view.blue_players}`
				end
				rivet_follow(blue, "Text", _97, rivet_shows[5])
				blue.Position = UDim2.new(0.67, 4, 0, 46)
				blue.Size = UDim2.new(0.33, -16, 0, 48)
				local function _98()
					return pick_color("Blue")
				end
				rivet_follow(blue, "BackgroundColor3", _98, rivet_shows[9])
				blue.TextColor3 = LIGHT
				blue.TextScaled = true
				blue.Font = Enum.Font.BuilderSansBold
				do
					do
						local _99 = Instance.new("UICorner")
						_99.CornerRadius = UDim.new(0, 8)
						_99.Parent = blue
					end
					do
						local _100 = Instance.new("UIStroke")
						_100.Color = BLUE
						_100.Thickness = 2
						_100.Parent = blue
					end
				end
				blue.Parent = frame_____________
				blue.Activated:Connect(rivet_thread("`on` at screen.rivet:332", function()
					remote_pick:FireServer(rivet_pack.pick("Blue"))
				end, true))
				local ready_button = Instance.new("TextButton")
				local function _101()
					return if is_ready then "Ready!" else "Ready?"
				end
				rivet_follow(ready_button, "Text", _101, rivet_shows[10])
				ready_button.Position = UDim2.new(0, 12, 0, 104)
				ready_button.Size = UDim2.new(1, -24, 0, 44)
				local function _102()
					return if is_ready then GREEN else GREY
				end
				rivet_follow(ready_button, "BackgroundColor3", _102, rivet_shows[10])
				ready_button.TextColor3 = LIGHT
				ready_button.TextScaled = true
				ready_button.Font = Enum.Font.BuilderSansBold
				do
					do
						local _103 = Instance.new("UICorner")
						_103.CornerRadius = UDim.new(0, 8)
						_103.Parent = ready_button
					end
				end
				ready_button.Parent = frame_____________
				ready_button.Activated:Connect(rivet_thread("`on` at screen.rivet:346", function()
					remote_set_ready:FireServer(not is_ready)
				end, true))
				do
					local _104 = Instance.new("TextLabel")
					local function _105()
						return lobby_text()
					end
					rivet_follow(_104, "Text", _105, rivet_shows[5])
					_104.Position = UDim2.new(0, 12, 0, 156)
					_104.Size = UDim2.new(1, -24, 0, 30)
					_104.BackgroundTransparency = 1
					_104.TextColor3 = GOLD
					_104.TextScaled = true
					_104.Parent = frame_____________
				end
			end
			frame_____________.Parent = screengui_
			local frame______________ = Instance.new("Frame")
			local function _106()
				return view.stage == "Over"
			end
			rivet_follow(frame______________, "Visible", _106, rivet_shows[5])
			frame______________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame______________.Size = UDim2.new(0, 600, 0, 340)
			frame______________.BackgroundColor3 = PANEL
			frame______________.BackgroundTransparency = 0.05
			do
				do
					local _107 = Instance.new("UICorner")
					_107.CornerRadius = UDim.new(0, 12)
					_107.Parent = frame______________
				end
				do
					local _108 = Instance.new("TextLabel")
					local function _109()
						local side: string? = results.winner
						if side ~= nil then
							return `{side_name(side)} wins`
						else
							return "A draw"
						end
					end
					rivet_follow(_108, "Text", _109, rivet_shows[8])
					_108.Position = UDim2.new(0, 12, 0, 8)
					_108.Size = UDim2.new(1, -24, 0, 36)
					_108.BackgroundTransparency = 1
					local function _110()
						return maybe_color(results.winner)
					end
					rivet_follow(_108, "TextColor3", _110, rivet_shows[8])
					_108.TextScaled = true
					_108.Font = Enum.Font.BuilderSansBold
					_108.Parent = frame______________
				end
				do
					local _111 = Instance.new("TextLabel")
					local function _112()
						return `Best player: {results.best}`
					end
					rivet_follow(_111, "Text", _112, rivet_shows[8])
					_111.Position = UDim2.new(0, 12, 0, 46)
					_111.Size = UDim2.new(1, -24, 0, 24)
					_111.BackgroundTransparency = 1
					_111.TextColor3 = GOLD
					_111.TextScaled = true
					_111.Parent = frame______________
				end
				local frame_______________ = Instance.new("Frame")
				frame_______________.Position = UDim2.new(0, 0, 0, 40)
				frame_______________.Size = UDim2.new(1, 0, 1, -40)
				frame_______________.BackgroundTransparency = 1
				do
					result_list("Red", 0).Parent = frame_______________
					result_list("Blue", 0.5).Parent = frame_______________
				end
				frame_______________.Parent = frame______________
			end
			frame______________.Parent = screengui_
			local frame________________ = Instance.new("Frame")
			local function _113()
				return board_open and view.stage ~= "Over"
			end
			rivet_follow(frame________________, "Visible", _113, rivet_shows[5], rivet_shows[14])
			frame________________.Position = UDim2.new(0.5, -300, 0.5, -170)
			frame________________.Size = UDim2.new(0, 600, 0, 340)
			frame________________.BackgroundColor3 = PANEL
			frame________________.BackgroundTransparency = 0.1
			do
				do
					local _114 = Instance.new("UICorner")
					_114.CornerRadius = UDim.new(0, 12)
					_114.Parent = frame________________
				end
				do
					local _115 = Instance.new("TextLabel")
					_115.Text = "Takedowns / falls, damage to players, damage to beacons and relays"
					_115.Position = UDim2.new(0, 12, 0, 8)
					_115.Size = UDim2.new(1, -24, 0, 24)
					_115.BackgroundTransparency = 1
					_115.TextColor3 = LIGHT
					_115.TextScaled = true
					_115.Parent = frame________________
				end
				board_list("Red", 0).Parent = frame________________
				board_list("Blue", 0.5).Parent = frame________________
			end
			frame________________.Parent = screengui_
		end
		screengui_.Parent = gui
		rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:414", function(beacon_)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 200, 0, 44)
			billboardgui.StudsOffset = Vector3.new(0, 9, 0)
			billboardgui.AlwaysOnTop = true
			do
				do
					local _116 = Instance.new("TextLabel")
					local function _117()
						return if rivet_Beacon_hp(beacon_) > 0 then `{rivet_Beacon_hp(beacon_)} / {1000}` else "broken"
					end
					rivet_follow(_116, "Text", _117, rivet_shows[23])
					_116.Size = UDim2.new(1, 0, 1, 0)
					_116.BackgroundTransparency = 1
					_116.TextColor3 = GOLD
					_116.TextStrokeTransparency = 0
					_116.TextScaled = true
					_116.Font = Enum.Font.BuilderSansBold
					_116.Parent = billboardgui
				end
			end
			billboardgui.Parent = beacon_
		end, true))
		rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at screen.rivet:427", function(relay_)
			local billboardgui_ = Instance.new("BillboardGui")
			billboardgui_.Size = UDim2.new(0, 120, 0, 28)
			billboardgui_.StudsOffset = Vector3.new(0, 6, 0)
			billboardgui_.MaxDistance = 150
			do
				do
					local _118 = Instance.new("TextLabel")
					local function _119()
						return if rivet_Relay_hp(relay_) > 0 then `relay {rivet_Relay_hp(relay_)}` else "relay down"
					end
					rivet_follow(_118, "Text", _119, rivet_shows[25])
					_118.Size = UDim2.new(1, 0, 1, 0)
					_118.BackgroundTransparency = 1
					local function _120()
						return if rivet_Relay_hp(relay_) > 0 then side_color(rivet_Relay_side(relay_)) else GREY
					end
					rivet_follow(_118, "TextColor3", _120, rivet_shows[24], rivet_shows[25])
					_118.TextStrokeTransparency = 0.2
					_118.TextScaled = true
					_118.Font = Enum.Font.BuilderSansBold
					_118.Parent = billboardgui_
				end
			end
			billboardgui_.Parent = relay_
		end, true))
		player.CharacterAdded:Connect(rivet_thread("`on` at screen.rivet:442", function(body)
			local humanoid = body:WaitForChild("Humanoid", 10)
			if humanoid ~= nil and not humanoid:IsA("Humanoid") then
				humanoid = nil
			end
			if humanoid == nil then
				return
			end
			health = humanoid.Health
			rivet_show(rivet_shows[12])
			max_health = humanoid.MaxHealth
			rivet_show(rivet_shows[13])
			humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:446", function(now: number)
				health = now
				rivet_show(rivet_shows[12])
			end, true))
		end))
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		mouse.Button1Down:Connect(rivet_thread("`on` at screen.rivet:452", function()
			if mine ~= nil and not shop_open then
				remote_fire:FireServer(mouse.Hit.Position)
			end
		end, true))
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:457", function(input, typing: boolean)
			if typing then
				return
			end
			local key = input.KeyCode
			if key == Enum.KeyCode.Q or key == Enum.KeyCode.E then
				remote_use_ability:FireServer()
			elseif key == Enum.KeyCode.B then
				shop_open = not shop_open
				rivet_show(rivet_shows[11])
			elseif key == Enum.KeyCode.Tab then
				board_open = not board_open
				rivet_show(rivet_shows[14])
			elseif key == Enum.KeyCode.One then
				remote_hold:FireServer(rivet_pack.hold("Blaster"))
			elseif key == Enum.KeyCode.Two then
				remote_hold:FireServer(rivet_pack.hold("Scatter"))
			elseif key == Enum.KeyCode.Three then
				remote_hold:FireServer(rivet_pack.hold("Lance"))
			elseif key == Enum.KeyCode.Four then
				remote_hold:FireServer(rivet_pack.hold("Mortar"))
			end
		end, true))
	end
	_54()
end
return nil
