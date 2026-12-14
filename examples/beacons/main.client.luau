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
	local map, files, shift = "1 0 1055 41 1056 42 1057 41 1058 45 1059 46 1060 45 1061 56 1062 57 1063 58 1064 57 1065 59 1066 57 1067 56 1068 63 1069 64 1070 65 1071 64 1072 66 1073 64 1074 67 1075 64 1076 68 1077 64 1078 63 1079 72 1080 73 1081 74 1082 73 1083 75 1084 73 1085 76 1086 73 1087 77 1088 73 1089 72 1090 95 1091 96 1092 97 1093 96 1094 98 1095 96 1096 99 1097 96 1098 100 1099 96 1100 95 1101 104 1102 105 1103 106 1104 105 1105 107 1106 105 1107 108 1108 105 1109 109 1110 105 1111 104 1112 113 1113 114 1114 115 1115 114 1116 116 1117 114 1118 117 1119 114 1120 118 1121 114 1122 113 1123 157 1124 158 1125 157 1126 161 1127 162 1128 161 1129 234 1130 235 1131 236 1132 235 1133 237 1134 235 1135 238 1136 235 1137 239 1138 235 1139 234 1140 243 1141 244 1142 245 1143 244 1144 246 1145 244 1146 247 1147 244 1148 248 1149 244 1150 243 1151 253 1152 254 1155 253 1156 287 1157 288 1158 289 1159 288 1160 415 1161 416 1162 417 1163 418 1164 419 1165 420 1166 421 1167 422 1168 424 1169 426 1170 427 1171 428 1172 427 1173 429 1174 427 1175 426 1176 433 1177 434 1178 433 1179 438 1180 439 1181 440 1182 439 1183 441 1184 439 1185 442 1186 439 1187 443 1188 439 1189 438 1190 447 1191 448 1192 449 1193 448 1194 450 1195 448 1196 451 1197 448 1198 452 1199 448 1200 447 1201 516 1202 517 1203 518 1204 519 1207 522 1208 519 1209 525 1210 526 1222 525 1223 529 1224 530 1225 531 1226 532 1227 533 1230 536 1231 533 1232 720 1233 721 1234 723 1235 724 1237 725 1238 726 1239 727 1240 728 1241 729 1246 723 1247 850 1248 852 1249 853 1251 854 1253 855 1254 856 1255 857 1257 859 1260 861 1261 862 1278 852 1281 1181 1282 1182 1283 1184 1287 1185 1295 1186 1296 1187 1297 1188 1298 1189 1299 1190 1300 1191 1301 1192 1302 1193 1303 1194 1304 1195 1305 1196 1306 1197 1307 1199 1309 1200 1312 1184 1313 1204 1317 1205 1324 1206 1326 1207 1327 1208 1329 1210 1331 1211 1333 1213 1336 1216 1350 1204 1351 1220 1352 1221 1353 1222 1354 1223 1355 1224 1356 1225 1357 1226 1358 1227 1359 1228 1360 1229 1361 1230 1362 1231 1363 1233 1364 1234 1367 1238 1368 1239 1369 1240 1370 1241 1374 1242 1376 1243 1380 1281 1381 1282 1382 1284 1383 1285 1385 1286 1386 1287 1390 1284 1391 1291 1392 1292 1394 1293 1395 1294 1399 1291 1400 1299 1401 1300 1402 1301 1403 1302 1404 1303 1405 1304 1406 1305 1407 1306 1408 1307 1409 1308 1410 1309 1411 1310 1412 1312 1413 1313 1416 1299 1417 1529 1418 1530 1419 1531 1420 1532 1421 1533 1422 1534 1423 1536 1424 1537 1427 1536 1430 1540 1431 1541 1434 1540 1437 1544 1438 1545 1440 1546 1442 1547 1445 1544 1446 1550 1447 1551 1450 1550 1453 1554 1454 1555 1457 1554 1460 1567 1461 1568 1463 1569 1466 1567 1469 1788 1470 1790 1471 1791 1472 1790 1473 1795 1474 1796 1478 1797 1479 1796 1480 1800 1481 1801 1485 1802 1486 1801 1487 1805 1488 1806 1496 1807 1501 1808 1503 1809 1515 1810 1516 1811 1517 1812 1518 1813 1519 1814 1520 1815 1521 1816 1522 1808 1524 1818 1526 1819 1527 1820 1528 1821 1529 1822 1530 1823 1531 1824 1532 1825 1533 1818 1535 1827 1536 1828 1540 1829 1544 1830 1545 1831 1546 1832 1547 1833 1548 1834 1549 1835 1550 1836 1556 1827 1557 1838 1558 1839 1560 1841 1561 1842 1565 1843 1566 1844 1567 1845 1571 1846 1572 1847 1573 1848 1574 1849 1575 1850 1581 1841 1582 1852 1583 1853 1586 1806 1587 1853 1588 1858 1589 1859 1590 1860 1598 1861 1603 1862 1605 1863 1606 1864 1607 1865 1608 1866 1609 1867 1610 1868 1611 1869 1612 1870 1613 1862 1615 1872 1617 1873 1618 1874 1619 1875 1620 1876 1621 1877 1622 1878 1623 1879 1624 1872 1626 1881 1627 1882 1631 1883 1632 1884 1633 1885 1637 1886 1638 1887 1639 1888 1640 1889 1641 1890 1647 1881 1648 1892 1649 1893 1652 1860 1653 1893 1654 1898 1656 1899 1657 1900 1664 1901 1668 1902 1669 1903 1673 1904 1674 1905 1675 1906 1676 1907 1677 1908 1678 1909 1679 1910 1680 1911 1686 1902 1687 1913 1688 1914 1691 1916 1692 1917 1696 1918 1697 1919 1698 1920 1699 1921 1700 1922 1701 1923 1706 1924 1714 1925 1720 1926 1722 1927 1726 1928 1727 1929 1728 1930 1729 1931 1730 1932 1731 1933 1732 1926 1734 1935 1736 1936 1740 1938 1742 1939 1746 1941 1747 1942 1748 1943 1749 1944 1750 1945 1751 1946 1752 1947 1753 1948 1754 1949 1755 1950 1761 1941 1762 1952 1763 1953 1766 1916 1768 1901 1772 1967 1773 1968 1774 1969 1775 1971 1776 1972 1778 1973 1779 1972 1780 1974 1781 1972 1782 1975 1783 1972 1784 1976 1790 1972 1791 1971 1792 1980 1793 1981 1795 1982 1796 1981 1797 1984 1798 1981 1799 1980 1800 1988 1801 1989 1802 1988 1803 1992 1804 1993 1805 1994 1806 1993 1807 1998 1808 1999 1813 2000 1817 2001 1822 2002 1829 2003 1835 2002 1837 2000 1838 2006 1840 2007 1844 2008 1845 2009 1846 2010 1847 2011 1848 2012 1849 2006 1852 1999 1853 2006 1854 2017 1855 2018 1856 2019 1857 2020 1858 2019 1859 2023 1860 2024 1861 2025 1862 2026 1863 2027 1864 2028 1866 2030 1868 2032 1869 2030 1870 2035 1871 2036 1872 2035 1873 2039 1874 2040 1876 2041 1877 2040 1878 2042 1879 2040 1880 2043 1881 2040 1882 2039 1883 2047 1884 2048 1885 2049 1886 2050 1887 2051 1888 2052 1889 2053 1890 2054 1891 2055 1892 2056 1893 2048 1894 2047 1895 2060 1896 2061 1897 2062 1898 2063 1899 2064 1902 2067 1903 2064 1904 2070 1905 2071 1906 2072 1907 2073 1908 2074 1909 2075 1910 2076 1911 2077 1912 2078 1913 2071 1914 2070 1915 2083 1916 2084 1921 2085 1927 2086 1928 2087 1931 2088 1937 2084 1938 2088 1939 2093 1940 2094 1945 2095 1951 2096 1952 2097 1955 2098 1961 2094 1962 2098 1963 2103 1964 2104 1967 2107 1969 2108 1970 2109 1977 2110 1981 2112 1987 2113 1992 2114 1994 2115 1998 2116 1999 2117 2000 2118 2001 2119 2005 2120 2006 2121 2007 2114 2009 2123 2010 2124 2012 2112 2013 2128 2014 2129 2018 2130 2019 2131 2020 2132 2024 2133 2025 2134 2026 2135 2027 2136 2028 2137 2034 2128 2035 2141 2037 2142 2041 2143 2042 2144 2043 2145 2044 2146 2045 2147 2046 2148 2047 2149 2048 2150 2049 2141 2051 2154 2056 2155 2062 2156 2065 2157 2067 2158 2068 2159 2069 2160 2070 2161 2071 2162 2072 2163 2073 2157 2080 2154 2081 2169 2090 2170 2095 2171 2105 2172 2111 2171 2112 2174 2114 2175 2120 2176 2121 2177 2122 2178 2123 2179 2124 2180 2125 2174 2128 2169 2129 2185 2138 2186 2139 2187 2143 2188 2144 2189 2148 2190 2149 2191 2150 2192 2151 2193 2152 2194 2158 2186 2159 2196 2160 2197 2164 2198 2165 2199 2166 2200 2170 2201 2171 2202 2172 2203 2173 2204 2174 2205 2180 2196 2181 2207 2183 2208 2187 2209 2188 2210 2189 2211 2190 2212 2191 2213 2192 2214 2193 2207 2196 2185 2197 2218 2199 2219 2203 2220 2207 2221 2208 2222 2209 2223 2210 2224 2211 2225 2212 2226 2213 2218 2215 2230 2216 2231 2220 2232 2221 2233 2222 2234 2223 2235 2224 2236 2225 2237 2230 2238 2232 2239 2233 2240 2234 2241 2235 2242 2236 2243 2237 2244 2238 2245 2239 2238 2241 2247 2242 2248 2246 2249 2247 2250 2248 2251 2252 2252 2253 2253 2254 2254 2255 2255 2256 2256 2261 2257 2268 2247 2269 2259 2270 2260 2272 2262 2273 2263 2274 2264 2275 2265 2276 2266 2280 2267 2281 2268 2282 2269 2283 2270 2284 2271 2289 2272 2296 2262 2297 2274 2298 2275 2300 2277 2301 2278 2305 2279 2306 2280 2307 2281 2311 2282 2312 2283 2313 2284 2314 2285 2315 2286 2320 2287 2327 2277 2328 2289 2329 2290 2331 2292 2332 2293 2336 2294 2337 2295 2338 2296 2342 2297 2343 2298 2344 2299 2345 2300 2346 2301 2352 2292 2353 2303 2354 2304 2356 2306 2358 2307 2362 2308 2363 2309 2364 2310 2365 2311 2366 2312 2367 2306 2370 2230 2371 2317 2372 2318 2376 2319 2377 2320 2378 2321 2379 2322 2380 2323 2381 2324 2386 2325 2388 2326 2397 2327 2398 2328 2399 2329 2400 2330 2404 2331 2405 2332 2406 2325 2408 2334 2410 2335 2414 2336 2415 2337 2416 2338 2417 2339 2418 2340 2419 2334 2421 2342 2426 2343 2427 2344 2429 2342 2431 2317 2432 2349 2433 2350 2437 2351 2438 2352 2439 2353 2440 2354 2441 2355 2442 2356 2447 2357 2449 2358 2450 2359 2451 2360 2452 2361 2453 2362 2454 2363 2455 2357 2457 2365 2458 2366 2460 2349 2462 2110 2463 2371 2464 2372 2469 2373 2471 2374 2475 2375 2476 2376 2477 2377 2478 2378 2479 2379 2480 2380 2481 2373 2484 2372 2486 2384 2487 2385 2492 2386 2494 2387 2498 2388 2499 2389 2500 2390 2504 2391 2505 2392 2506 2393 2507 2386 2510 2385 2512 2399 2513 2400 2520 2401 2522 2402 2524 2403 2525 2404 2529 2408 2533 2409 2534 2410 2535 2411 2538 2414 2539 2415 2540 2416 2542 2418 2543 2419 2544 2420 2546 2422 2549 2424 2552 2426 2554 2428 2556 2430 2558 2432 2564 0", {"rules.rivet", 0, "look.rivet", 412, "arena.rivet", 454, "fighter.rivet", 701, "combat.rivet", 809, "shots.rivet", 965, "weapons.rivet", 1246, "round.rivet", 1481, "shop.rivet", 1783, "screen.rivet", 1957, "main.rivet", 2435}, debug.info(1, "l") - 13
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
	function rivet_thread(started: string, f: (...any) -> ...any, timed: boolean?): (...any) -> ()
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
local rivet_readuint, rivet_readint, rivet_names_Side, rivet_names_Weapon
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
	local names_Weapon = {"Blaster", "Scatter", "Lance", "Mortar"}
	local names_Ability = {"Dash", "Shield", "Mend", "Turret"}
	local names_Side = {"Red", "Blue"}
	local names_Stage = {"Waiting", "Starting", "Fighting", "Over"}
	rivet_readuint, rivet_readint, rivet_names_Side, rivet_names_Weapon = readuint, readint, names_Side, names_Weapon
	function rivet_pack.buy_weapon(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, if a1 == "Blaster" then 0 elseif a1 == "Scatter" then 1 elseif a1 == "Lance" then 2 else 3)
		return out
	end
	function rivet_pack.buy_ability(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, if a1 == "Dash" then 0 elseif a1 == "Shield" then 1 elseif a1 == "Mend" then 2 else 3)
		return out
	end
	function rivet_pack.hold(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, if a1 == "Blaster" then 0 elseif a1 == "Scatter" then 1 elseif a1 == "Lance" then 2 else 3)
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
			a1 = {by = v1, who = v3, with = v5, side = v7}
		end
		return a1
	end
	@native function rivet_unpack.shots_flew(b, x)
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
				local v6 = names_Side[buffer.readu8(b, at + 1) + 1]
				local v7 = vector.create(buffer.readf32(b, at + 2), buffer.readf32(b, at + 6), buffer.readf32(b, at + 10))
				local v8 = vector.create(buffer.readf32(b, at + 14), buffer.readf32(b, at + 18), buffer.readf32(b, at + 22))
				v3 = {id = v4, weapon = v5, side = v6, at = v7, speed = v8}
			end
			a1[i2] = v3
			at += 26
		end
		return a1
	end
	@native function rivet_unpack.shots_landed(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)
		for i2 = 1, n1 do
			local v3
			do
				local v4
				v4, at = readint(b, at, len)
				local v5 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				local v6 = buffer.readf64(b, at + 12)
				local v7 = names_Side[buffer.readu8(b, at + 20) + 1]
				v3 = {id = v4, at = v5, blast = v6, side = v7}
			end
			a1[i2] = v3
			at += 21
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
		return a1
	end
	@native function rivet_unpack.show_board(b, x)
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
	@native function rivet_unpack.show_results(b, x)
		local len, at = buffer.len(b), 0
		local a1
		do
			local v1
			local t2 = buffer.readu8(b, at)
			at += 1
			if t2 == 1 then
				local v3 = names_Side[buffer.readu8(b, at) + 1]
				v1 = v3
				at += 1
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
			a1 = v2
			at += 1
		end
		local a2 = buffer.readu8(b, at) == 1
		return a1, a2
	end
	function rivet_pack.pick(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, if a1 == "Red" then 0 else 1)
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
@native local function shots_flew(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
	for _ = 1, rivet_n do
		local f_id_
		f_id_, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
		local f_weapon = rivet_names_Weapon[buffer.readu8(rivet_b, rivet_at) + 1]
		local f_side = rivet_names_Side[buffer.readu8(rivet_b, rivet_at + 1) + 1]
		local f_at = vector.create(buffer.readf32(rivet_b, rivet_at + 2), buffer.readf32(rivet_b, rivet_at + 6), buffer.readf32(rivet_b, rivet_at + 10))
		local f_speed = vector.create(buffer.readf32(rivet_b, rivet_at + 14), buffer.readf32(rivet_b, rivet_at + 18), buffer.readf32(rivet_b, rivet_at + 22))
		rivet_at += 26
		local part = Instance.new("Part")
		part.Name = "Shot"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1, 1, 1) * shot_size(f_weapon)
		part.CFrame = CFrame.new(f_at)
		part.Color = side_color(f_side)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CastShadow = false
		part.Parent = workspace
		local f_id: number = f_id_
		drawn[f_id] = {part = part, speed = f_speed, drops = gun(f_weapon).drops}
		table.insert(ids, f_id)
	end
end
remote_shots_flew.OnClientEvent:Connect(rivet_thread("remote `shots_flew`", shots_flew, true))
@native local function shots_landed(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
	for _ = 1, rivet_n do
		local l_id
		l_id, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
		local l_at = vector.create(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))
		local l_blast_ = buffer.readf64(rivet_b, rivet_at + 12)
		local l_side = rivet_names_Side[buffer.readu8(rivet_b, rivet_at + 20) + 1]
		rivet_at += 21
		local d: {any}? = drawn[l_id]
		if d ~= nil then
			d.part:Destroy()
			drawn[l_id] = nil
		end
		local l_blast: number = l_blast_
		if l_blast > 0 then
			flash(l_at, side_color(l_side), l_blast * 2)
		else
			flash(l_at, GOLD, 2.5)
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
remote_shots_landed.OnClientEvent:Connect(rivet_thread("remote `shots_landed`", shots_landed, true))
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
