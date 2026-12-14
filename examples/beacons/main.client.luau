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
	local map, files, shift = "1 0 752 41 753 42 754 41 755 45 756 46 757 45 758 56 759 57 760 58 761 57 762 59 763 57 764 56 765 63 766 64 767 65 768 64 769 66 770 64 771 67 772 64 773 68 774 64 775 63 776 72 777 73 778 74 779 73 780 75 781 73 782 76 783 73 784 77 785 73 786 72 787 95 788 96 789 97 790 96 791 98 792 96 793 99 794 96 795 100 796 96 797 95 798 104 799 105 800 106 801 105 802 107 803 105 804 108 805 105 806 109 807 105 808 104 809 113 810 114 811 115 812 114 813 116 814 114 815 117 816 114 817 118 818 114 819 113 820 157 821 158 822 157 823 161 824 162 825 161 826 234 827 235 828 236 829 235 830 237 831 235 832 238 833 235 834 239 835 235 836 234 837 243 838 244 839 245 840 244 841 246 842 244 843 247 844 244 845 248 846 244 847 243 848 253 849 254 852 253 853 287 854 288 855 289 856 288 857 415 858 416 859 417 860 418 861 419 862 420 863 421 864 422 865 424 866 426 867 427 868 428 869 427 870 429 871 427 872 426 873 433 874 434 875 433 876 438 877 439 878 440 879 439 880 441 881 439 882 442 883 439 884 443 885 439 886 438 887 447 888 448 889 449 890 448 891 450 892 448 893 451 894 448 895 452 896 448 897 447 898 516 899 517 900 518 901 519 904 522 905 519 906 525 907 526 919 525 920 529 921 530 922 531 923 532 924 533 927 536 928 533 929 720 930 721 931 723 932 724 934 725 935 726 936 727 937 728 938 729 943 723 944 850 945 852 946 853 948 854 950 855 951 856 952 857 954 859 957 861 958 862 975 852 976 1183 977 1184 978 1186 979 1187 980 1188 981 1189 982 1190 983 1191 984 1192 985 1193 986 1194 987 1195 988 1196 989 1197 990 1198 991 1199 992 1201 994 1202 997 1186 998 1206 999 1207 1000 1208 1002 1209 1003 1210 1005 1212 1007 1213 1009 1215 1012 1218 1026 1206 1027 1222 1028 1223 1029 1224 1030 1225 1031 1226 1032 1227 1033 1228 1034 1229 1035 1230 1036 1231 1037 1232 1038 1233 1039 1235 1040 1236 1043 1240 1044 1241 1045 1242 1046 1243 1050 1244 1052 1245 1056 1283 1057 1284 1058 1286 1059 1287 1061 1288 1062 1289 1066 1286 1067 1293 1068 1294 1070 1295 1071 1296 1075 1293 1076 1301 1077 1302 1078 1303 1079 1304 1080 1305 1081 1306 1082 1307 1083 1308 1084 1309 1085 1310 1086 1311 1087 1312 1088 1314 1089 1315 1092 1301 1093 1531 1094 1532 1095 1533 1096 1534 1097 1535 1098 1536 1099 1538 1100 1539 1103 1538 1104 1542 1105 1543 1108 1542 1109 1546 1110 1547 1112 1548 1114 1549 1117 1546 1118 1552 1119 1553 1122 1552 1123 1556 1124 1557 1127 1556 1128 1569 1129 1570 1131 1571 1134 1569 1135 1790 1136 1792 1137 1793 1138 1792 1139 1797 1140 1798 1144 1799 1145 1798 1146 1802 1147 1803 1151 1804 1152 1803 1153 1807 1154 1808 1162 1809 1167 1810 1169 1811 1181 1812 1182 1813 1183 1814 1184 1815 1185 1816 1186 1817 1187 1818 1188 1810 1190 1820 1192 1821 1193 1822 1194 1823 1195 1824 1196 1825 1197 1826 1198 1827 1199 1820 1201 1829 1202 1830 1206 1831 1210 1832 1211 1833 1212 1834 1213 1835 1214 1836 1215 1837 1216 1838 1222 1829 1223 1840 1224 1841 1226 1843 1227 1844 1231 1845 1232 1846 1233 1847 1237 1848 1238 1849 1239 1850 1240 1851 1241 1852 1247 1843 1248 1854 1249 1855 1252 1808 1253 1855 1254 1860 1255 1861 1256 1862 1264 1863 1269 1864 1271 1865 1272 1866 1273 1867 1274 1868 1275 1869 1276 1870 1277 1871 1278 1872 1279 1864 1281 1874 1283 1875 1284 1876 1285 1877 1286 1878 1287 1879 1288 1880 1289 1881 1290 1874 1292 1883 1293 1884 1297 1885 1298 1886 1299 1887 1303 1888 1304 1889 1305 1890 1306 1891 1307 1892 1313 1883 1314 1894 1315 1895 1318 1862 1319 1895 1320 1900 1322 1901 1323 1902 1330 1903 1334 1904 1335 1905 1339 1906 1340 1907 1341 1908 1342 1909 1343 1910 1344 1911 1345 1912 1346 1913 1352 1904 1353 1915 1354 1916 1357 1918 1358 1919 1362 1920 1363 1921 1364 1922 1365 1923 1366 1924 1367 1925 1372 1926 1380 1927 1386 1928 1388 1929 1392 1930 1393 1931 1394 1932 1395 1933 1396 1934 1397 1935 1398 1928 1400 1937 1402 1938 1406 1940 1408 1941 1412 1943 1413 1944 1414 1945 1415 1946 1416 1947 1417 1948 1418 1949 1419 1950 1420 1951 1421 1952 1427 1943 1428 1954 1429 1955 1432 1918 1434 1903 1438 1969 1439 1970 1440 1971 1441 1973 1442 1974 1444 1975 1445 1974 1446 1976 1447 1974 1448 1977 1449 1974 1450 1978 1456 1974 1457 1973 1458 1982 1459 1983 1461 1984 1462 1983 1463 1986 1464 1983 1465 1982 1466 1990 1467 1991 1468 1990 1469 1994 1470 1995 1471 1996 1472 1995 1473 2000 1474 2001 1479 2002 1483 2003 1488 2004 1495 2005 1501 2004 1503 2002 1504 2008 1506 2009 1510 2010 1511 2011 1512 2012 1513 2013 1514 2014 1515 2008 1518 2001 1519 2008 1520 2019 1521 2020 1522 2021 1523 2022 1524 2021 1525 2025 1526 2026 1527 2027 1528 2028 1529 2029 1530 2030 1532 2032 1534 2034 1535 2032 1536 2037 1537 2038 1538 2037 1539 2041 1540 2042 1542 2043 1543 2042 1544 2044 1545 2042 1546 2045 1547 2042 1548 2041 1549 2049 1550 2050 1551 2051 1552 2052 1553 2053 1554 2054 1555 2055 1556 2056 1557 2057 1558 2058 1559 2050 1560 2049 1561 2062 1562 2063 1563 2064 1564 2065 1565 2066 1568 2069 1569 2066 1570 2072 1571 2073 1572 2074 1573 2075 1574 2076 1575 2077 1576 2078 1577 2079 1578 2080 1579 2073 1580 2072 1581 2085 1582 2086 1587 2087 1593 2088 1594 2089 1597 2090 1603 2086 1604 2090 1605 2095 1606 2096 1611 2097 1617 2098 1618 2099 1621 2100 1627 2096 1628 2100 1629 2105 1630 2106 1633 2109 1635 2110 1636 2111 1643 2112 1647 2114 1653 2115 1658 2116 1660 2117 1664 2118 1665 2119 1666 2120 1667 2121 1671 2122 1672 2123 1673 2116 1675 2125 1676 2126 1678 2114 1679 2130 1680 2131 1684 2132 1685 2133 1686 2134 1690 2135 1691 2136 1692 2137 1693 2138 1694 2139 1700 2130 1701 2143 1703 2144 1707 2145 1708 2146 1709 2147 1710 2148 1711 2149 1712 2150 1713 2151 1714 2152 1715 2143 1717 2156 1722 2157 1728 2158 1731 2159 1733 2160 1734 2161 1735 2162 1736 2163 1737 2164 1738 2165 1739 2159 1746 2156 1747 2171 1756 2172 1761 2173 1771 2174 1777 2173 1778 2176 1780 2177 1786 2178 1787 2179 1788 2180 1789 2181 1790 2182 1791 2176 1794 2171 1795 2187 1804 2188 1805 2189 1809 2190 1810 2191 1814 2192 1815 2193 1816 2194 1817 2195 1818 2196 1824 2188 1825 2198 1826 2199 1830 2200 1831 2201 1832 2202 1836 2203 1837 2204 1838 2205 1839 2206 1840 2207 1846 2198 1847 2209 1849 2210 1853 2211 1854 2212 1855 2213 1856 2214 1857 2215 1858 2216 1859 2209 1862 2187 1863 2220 1865 2221 1869 2222 1873 2223 1874 2224 1875 2225 1876 2226 1877 2227 1878 2228 1879 2220 1881 2232 1882 2233 1886 2234 1887 2235 1888 2236 1889 2237 1890 2238 1891 2239 1896 2240 1898 2241 1899 2242 1900 2243 1901 2244 1902 2245 1903 2246 1904 2247 1905 2240 1907 2249 1908 2250 1912 2251 1913 2252 1914 2253 1918 2254 1919 2255 1920 2256 1921 2257 1922 2258 1927 2259 1934 2249 1935 2261 1936 2262 1938 2264 1939 2265 1940 2266 1941 2267 1942 2268 1946 2269 1947 2270 1948 2271 1949 2272 1950 2273 1955 2274 1962 2264 1963 2276 1964 2277 1966 2279 1967 2280 1971 2281 1972 2282 1973 2283 1977 2284 1978 2285 1979 2286 1980 2287 1981 2288 1986 2289 1993 2279 1994 2291 1995 2292 1997 2294 1998 2295 2002 2296 2003 2297 2004 2298 2008 2299 2009 2300 2010 2301 2011 2302 2012 2303 2018 2294 2019 2305 2020 2306 2022 2308 2024 2309 2028 2310 2029 2311 2030 2312 2031 2313 2032 2314 2033 2308 2036 2232 2037 2319 2038 2320 2042 2321 2043 2322 2044 2323 2045 2324 2046 2325 2047 2326 2052 2327 2054 2328 2063 2329 2064 2330 2065 2331 2066 2332 2070 2333 2071 2334 2072 2327 2074 2336 2076 2337 2080 2338 2081 2339 2082 2340 2083 2341 2084 2342 2085 2336 2087 2344 2092 2345 2093 2346 2095 2344 2097 2319 2098 2351 2099 2352 2103 2353 2104 2354 2105 2355 2106 2356 2107 2357 2108 2358 2113 2359 2115 2360 2116 2361 2117 2362 2118 2363 2119 2364 2120 2365 2121 2359 2123 2367 2124 2368 2126 2351 2128 2112 2129 2373 2130 2374 2135 2375 2137 2376 2141 2377 2142 2378 2143 2379 2144 2380 2145 2381 2146 2382 2147 2375 2150 2374 2152 2386 2153 2387 2158 2388 2160 2389 2164 2390 2165 2391 2166 2392 2170 2393 2171 2394 2172 2395 2173 2388 2176 2387 2178 2401 2179 2402 2186 2403 2188 2404 2190 2405 2191 2406 2195 2410 2199 2411 2200 2412 2201 2413 2204 2416 2205 2417 2206 2418 2208 2420 2209 2421 2210 2422 2212 2424 2215 2426 2218 2428 2220 2430 2222 2432 2224 2434 2230 0", {"rules.rivet", 0, "look.rivet", 412, "arena.rivet", 454, "fighter.rivet", 701, "combat.rivet", 809, "shots.rivet", 967, "weapons.rivet", 1248, "round.rivet", 1483, "shop.rivet", 1785, "screen.rivet", 1959, "main.rivet", 2437}, debug.info(1, "l") - 11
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
		return tostring(v)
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
local function side_name(side)
	if side == "Red" then
		return "Red"
	else
		return "Blue"
	end
end
local function weapon_name(weapon)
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
local function ability_name(ability)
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
local function gun(weapon)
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
local function weapon_says(weapon)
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
local function ability_says(ability)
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
local function fly(at, speed, dt)
	return at + speed * dt
end
local function fall(speed, dt, drops)
	return if drops then speed - Vector3.new(0, 60 * dt, 0) else speed
end
local function weapon_price(weapon)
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
local function ability_price(ability)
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
local function upgrade_price(level)
	local _1 = math.round(30 * 2 ^ (level - 2))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
end
local function clock(seconds)
	local s = seconds % 60
	return `{seconds // 60}:{if s < 10 then "0" else ""}{s}`
end
local RED = Color3.fromRGB(220, 64, 64)
local BLUE = Color3.fromRGB(64, 128, 235)
local GOLD = Color3.fromRGB(240, 196, 80)
local PANEL = Color3.fromRGB(26, 28, 36)
local DARK = Color3.fromRGB(16, 17, 22)
local GREY = Color3.fromRGB(92, 94, 104)
local GREEN = Color3.fromRGB(70, 170, 100)
local LIGHT = Color3.fromRGB(238, 238, 232)
local ROBUX = Color3.fromRGB(0, 176, 111)
local function side_color(side)
	if side == "Red" then
		return RED
	else
		return BLUE
	end
end
local function maybe_color(side)
	return if side ~= nil then side_color(side) else GREY
end
local function shot_size(weapon)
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
local function ability_color(ability)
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
local function beacon_of(side)
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == side then
			return beacon_
		end
	end
	return nil
end
local function beacon_hp(side)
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
local function relays_up(side)
	local n = 0
	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == side and rivet_Relay_hp(relay_) > 0 then
			n += 1
		end
	end
	return n
end
local note = ""
local notes = 0
local function tell(text)
	note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note = notes
	task.delay(4, rivet_thread("`after` at fighter.rivet:26", function()
		if notes == this_note then
			note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end
remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local feed = {}
local function fell(line)
	table.insert(feed, {fell = line, ends = os.clock() + 8})
	rivet_show(rivet_shows[2])
	local feed_len = #feed
	if feed_len > 5 then
		local last = {}
		for i = feed_len - 4, feed_len do
			table.insert(last, feed[i] or rivet_past_end(feed, i))
		end
		feed = last
		rivet_show(rivet_shows[2])
	end
	task.delay(8.1, rivet_thread("`after` at combat.rivet:52", function()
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
remote_fell.OnClientEvent:Connect(rivet_thread("remote `fell`", fell, true))
local drawn = {}
local ids = {}
local function shots_flew(list)
	for _, f in list do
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
		local f_id = f.id
		drawn[f_id] = {part = part, speed = f.speed, drops = gun(f.weapon).drops}
		table.insert(ids, f_id)
	end
end
remote_shots_flew.OnClientEvent:Connect(rivet_thread("remote `shots_flew`", shots_flew, true))
local function shots_landed(list)
	for _, l in list do
		local d = drawn[l.id]
		if d ~= nil then
			d.part:Destroy()
			drawn[l.id] = nil
		end
		local l_blast = l.blast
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
remote_shots_landed.OnClientEvent:Connect(rivet_thread("remote `shots_landed`", shots_landed, true))
function flash(at, color, size)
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
	RunService.RenderStepped:Connect(rivet_thread("`on` at shots.rivet:274", function(dt)
		for _, id in ids do
			local d = drawn[id]
			if d == nil then
				continue
			end
			local d_part = d.part
			d_part.Position = fly(d_part.Position, d.speed, dt)
			d.speed = fall(d.speed, dt, d.drops)
		end
	end, true))
end
local fire_ready = true
local ability_ready = true
local function fired(seconds)
	fire_ready = false
	rivet_show(rivet_shows[3])
	task.delay(seconds, rivet_thread("`after` at weapons.rivet:40", function()
		fire_ready = true
		rivet_show(rivet_shows[3])
	end, true))
end
remote_fired.OnClientEvent:Connect(rivet_thread("remote `fired`", fired, true))
local function ability_used(seconds)
	ability_ready = false
	rivet_show(rivet_shows[4])
	task.delay(seconds, rivet_thread("`after` at weapons.rivet:47", function()
		ability_ready = true
		rivet_show(rivet_shows[4])
	end, true))
end
remote_ability_used.OnClientEvent:Connect(rivet_thread("remote `ability_used`", ability_used, true))
local function ring(at, color, size)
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
local view = {stage = "Waiting", seconds = 0, red_kills = 0, blue_kills = 0, red_players = 0, blue_players = 0, ready = 0, waiting = 0}
local mine = nil
local board = {}
local results = {winner = nil, best = "", rows = {}}
local picked = nil
local is_ready = false
local function show_round(round)
	view = round
	rivet_show(rivet_shows[5])
end
remote_show_round.OnClientEvent:Connect(rivet_thread("remote `show_round`", show_round, true))
local function show_side(side)
	mine = side
	rivet_show(rivet_shows[6])
end
remote_show_side.OnClientEvent:Connect(rivet_thread("remote `show_side`", show_side, true))
local function show_lobby()
	mine = nil
	rivet_show(rivet_shows[6])
	picked = nil
	rivet_show(rivet_shows[9])
	is_ready = false
	rivet_show(rivet_shows[10])
end
remote_show_lobby.OnClientEvent:Connect(rivet_thread("remote `show_lobby`", show_lobby, true))
local function show_board(rows_)
	board = rows_
	rivet_show(rivet_shows[7])
end
remote_show_board.OnClientEvent:Connect(rivet_thread("remote `show_board`", show_board, true))
local function show_results(end_)
	results = end_
	rivet_show(rivet_shows[8])
end
remote_show_results.OnClientEvent:Connect(rivet_thread("remote `show_results`", show_results, true))
local function show_pick(side, ok)
	picked = side
	rivet_show(rivet_shows[9])
	is_ready = ok
	rivet_show(rivet_shows[10])
end
remote_show_pick.OnClientEvent:Connect(rivet_thread("remote `show_pick`", show_pick, true))
local shop_open = false
local function pay_color(cost)
	return if Fighter.record.coins >= cost then GREEN else GREY
end
local function weapon_button(weapon)
	local level = Fighter.record.guns[weapon]
	if level == nil then
		return `{weapon_price(weapon)}`
	end
	return if level >= 5 then "Best" else `Level {level + 1}: {upgrade_price(level + 1)}`
end
local function weapon_cost(weapon)
	local level = Fighter.record.guns[weapon]
	if level == nil then
		return weapon_price(weapon)
	end
	return if level >= 5 then 1000000 else upgrade_price(level + 1)
end
local function weapon_row(weapon, order)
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
				local level = Fighter.record.guns[weapon]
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
			remote_hold:FireServer(weapon)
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
			remote_buy_weapon:FireServer(weapon)
		end, true))
	end
	return frame
end
local function ability_row(ability, order)
	local owned = Fighter.record.powers[ability] == true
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
			remote_buy_ability:FireServer(ability)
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
local health = 100
local max_health = 100
local board_open = false
local function round_text()
	local _41 = view.stage
	if _41 == "Waiting" then
		return "Waiting for players"
	elseif _41 == "Starting" then
		return `The match starts in {view.seconds}`
	elseif _41 == "Fighting" then
		return clock(view.seconds)
	else
		local side = results.winner
		if side ~= nil then
			return `{side_name(side)} wins!`
		else
			return "A draw"
		end
	end
end
local function side_text()
	local side = mine
	if side ~= nil then
		return `You are {side_name(side)}: break the other beacon`
	else
		return "In the lobby"
	end
end
local function kills(side)
	return if side == "Red" then view.red_kills else view.blue_kills
end
local function relay_marks(side)
	local up = relays_up(side)
	return if up == 0 then "relays down" else if up == 1 then "1 relay" else `{up} relays`
end
local function beacon_bar(side, x)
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
	local weapon = Fighter.record.weapon
	local level = Fighter.record.guns[weapon] or 1
	return `{weapon_name(weapon)} {level}: click`
end
local function owned_text()
	local text = ""
	local key = 1
	for _, weapon in weapons() do
		if Fighter.record.guns[weapon] ~= nil then
			text = text .. `{key} {weapon_name(weapon)}   `
		end
		key += 1
	end
	return text
end
local function pick_color(side)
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
local function row_label(row, order)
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
local function rows_of(list, side)
	local out = {}
	for _, row in list do
		if row.side == side then
			table.insert(out, row)
		end
	end
	return out
end
local function side_title(side)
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
local function result_list(side, x)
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
		local function _51()
			for _, row in rows_of(results.rows, side) do
				rivet_row(row, function()
					row_label(row, 1).Parent = frame______
				end)
			end
		end
		rivet_rows(frame______, _51, rivet_shows[8])
	end
	return frame______
end
local function board_list(side, x)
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
		local function _53()
			for _, row in rows_of(board, side) do
				rivet_row(row, function()
					row_label(row, 1).Parent = frame_______
				end)
			end
		end
		rivet_rows(frame_______, _53, rivet_shows[7])
	end
	return frame_______
end
local function feed_text(line)
	local line_fell = line.fell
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
				local function _65()
					for _, line in feed do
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
					remote_pick:FireServer("Red")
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
					remote_pick:FireServer("Blue")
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
						local side = results.winner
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
			humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:446", function(now)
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
		UserInputService.InputBegan:Connect(rivet_thread("`on` at screen.rivet:457", function(input, typing)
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
				remote_hold:FireServer("Blaster")
			elseif key == Enum.KeyCode.Two then
				remote_hold:FireServer("Scatter")
			elseif key == Enum.KeyCode.Three then
				remote_hold:FireServer("Lance")
			elseif key == Enum.KeyCode.Four then
				remote_hold:FireServer("Mortar")
			end
		end, true))
	end
	_54()
end
return nil
