--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1692 2293 1703 0 1705 2995 1717 45 1718 59 1719 72 1720 86 1722 100 1723 107 1724 108 1725 107 1726 109 1727 107 1728 110 1729 107 1730 111 1731 107 1732 100 1735 116 1736 117 1737 116 1738 118 1739 116 1740 119 1741 116 1742 120 1743 116 1744 100 1746 193 1747 194 1748 195 1749 194 1751 200 1752 201 1753 200 1755 205 1756 206 1757 205 1759 296 1760 297 1761 296 1763 301 1764 302 1765 301 1767 306 1768 307 1769 308 1770 307 1772 320 1773 321 1774 322 1775 323 1777 325 1778 326 1779 328 1780 326 1782 338 1783 339 1786 341 1789 343 1790 344 1791 343 1792 346 1793 343 1794 347 1795 343 1796 339 1798 352 1799 353 1800 354 1803 357 1804 358 1805 357 1806 359 1809 354 1811 522 1812 523 1813 524 1814 525 1815 526 1816 527 1817 528 1818 529 1819 530 1820 531 1821 532 1822 533 1823 534 1825 536 1826 537 1827 538 1828 537 1829 539 1830 537 1831 536 1833 543 1834 544 1835 545 1836 544 1837 546 1838 544 1839 543 1841 918 1842 919 1843 918 1845 983 1846 984 1847 983 1849 987 1850 988 1851 987 1853 1823 1854 1824 1857 1827 1858 1828 1860 1831 1861 1832 1862 1833 1863 1834 1867 1838 1868 1839 1871 1842 1872 1843 1873 1844 1874 1845 1875 1846 1876 1847 1877 1848 1878 1849 1879 1850 1880 1851 1881 1852 1882 1853 1883 1843 1884 1842 1886 1857 1887 1858 1888 1859 1889 1860 1890 1861 1891 1862 1892 1863 1893 1864 1894 1865 1895 1866 1896 1858 1897 1857 1899 1871 1900 1872 1903 1873 1904 1875 1905 1873 1907 1885 1908 1886 1911 1887 1914 1890 1915 1891 1916 1893 1919 1905 1920 1906 1921 1908 1924 1909 1931 1912 1934 1915 1935 1916 1939 1919 1940 1920 1941 1919 1943 1924 1947 1925 1949 1926 1950 1927 1951 1928 1952 1929 1953 1930 1954 1931 1955 1932 1956 1933 1957 1925 1960 1936 1962 1937 1963 1938 1964 1939 1965 1940 1966 1941 1967 1942 1968 1943 1969 1944 1970 1936 1974 1924 1977 1948 1978 1949 1981 1950 1991 1951 1995 1955 1996 1951 1998 1958 1999 1959 2000 1960 2006 1962 2007 1963 2010 1966 2011 1967 2013 1969 2014 1971 2024 1972 2026 1975 2036 1976 2040 1982 2041 1983 2044 1984 2045 1983 2046 1985 2047 1983 2048 1986 2049 1983 2050 1987 2051 1983 2052 1988 2053 1983 2054 1989 2055 1983 2057 1992 2058 1993 2059 1994 2060 1995 2061 1996 2063 1998 2064 1999 2066 2000 2067 2001 2068 2002 2069 2003 2070 2004 2071 2005 2072 2006 2073 1999 2077 1992 2079 2010 2080 2011 2085 2016 2086 2017 2088 2019 2089 2020 2093 2021 2096 2023 2102 2025 2103 2026 2106 2029 2107 2030 2108 2031 2109 2032 2110 2033 2112 2036 2113 2037 2116 2038 2117 2039 2121 2043 2125 2047 2131 2048 2134 2051 2140 2052 2141 2053 2143 2055 2144 2056 2148 2060 2154 2061 2159 2016 2163 2069 2164 2071 2167 2072 2173 2073 2174 2074 2175 2075 2176 2076 2177 2077 2178 2078 2182 2070 2189 2083 2190 2084 2210 2085 2213 2083 2215 2088 2216 2089 2217 2090 2218 2089 2220 2093 2221 2094 2222 2096 2225 2097 2226 2096 2227 2098 2228 2096 2229 2099 2230 2096 2231 2100 2232 2096 2233 2101 2234 2096 2235 2094 2237 2106 2238 2107 2239 2108 2240 2109 2241 2110 2242 2111 2243 2112 2244 2111 2246 2115 2247 2116 2249 2119 2250 2120 2251 2121 2260 2122 2261 2123 2262 2124 2264 2125 2265 2127 2267 2128 2268 2129 2269 2130 2270 2131 2271 2132 2272 2133 2273 2134 2274 2135 2275 2136 2276 2138 2277 2139 2278 2140 2279 2141 2281 2142 2282 2143 2285 2146 2287 2147 2289 2149 2290 2150 2291 2151 2292 2152 2293 2153 2295 2155 2296 2156 2297 2157 2299 2158 2301 2160 2305 2161 2318 2162 2319 2163 2321 2165 2323 2166 2324 2167 2326 2168 2329 2172 2331 2174 2332 2175 2335 2176 2336 2177 2337 2178 2341 2182 2342 2183 2344 2185 2345 2186 2346 2188 2349 2189 2350 2190 2356 2196 2357 2199 2363 2200 2364 2201 2366 2203 2367 2204 2373 2205 2374 2206 2375 2207 2376 2208 2378 2210 2379 2211 2382 2214 2385 2217 2388 2218 2389 2219 2398 2224 2399 2225 2401 2227 2402 2228 2404 2229 2405 2230 2407 2232 2408 2233 2409 2234 2415 2227 2416 2287 2427 2288 2438 2289 2449 2845 2450 2846 2451 2845 2453 2855 2454 2856 2455 2857 2456 2858 2459 2859 2462 2862 2465 2859 2467 2867 2468 2868 2469 2869 2472 2868 2474 2914 2476 2916 2477 2917 2478 2916 2480 2920 2481 2921 2482 2920 2484 2924 2485 2925 2488 2926 2489 2925 2490 2927 2491 2925 2492 2928 2499 2925 2500 2924 2502 2932 2503 2933 2506 2934 2507 2933 2508 2936 2509 2933 2510 2937 2513 2933 2515 2945 2516 2946 2517 2947 2518 2948 2519 2949 2521 2950 2522 2951 2525 2952 2530 2953 2531 2954 2532 2955 2533 2956 2534 2957 2535 2958 2536 2959 2537 2951 2541 2946 2542 2951 2544 2964 2545 2965 2546 2966 2547 2967 2548 2968 2549 2969 2550 2970 2552 2971 2553 2972 2559 2974 2560 2975 2561 2976 2563 2977 2564 2978 2571 2974 2573 2981 2575 2982 2576 2983 2577 2984 2578 2985 2579 2986 2580 2987 2581 2988 2582 2981 2586 2965 2587 2981 2589 2993 2590 2994 2591 2995 2592 2996 2594 2997 2604 2998 2613 2999 2614 3000 2616 3001 2617 3002 2624 3005 2625 3006 2630 3009 2631 3006 2633 3012 2634 3013 2639 3014 2641 3015 2642 3016 2643 3017 2644 3018 2645 3019 2646 3020 2647 3021 2648 3014 2651 3024 2653 3025 2654 3026 2655 3027 2656 3028 2657 3029 2658 3030 2659 3031 2660 3024 2663 3034 2665 3035 2666 3036 2667 3037 2668 3038 2669 3039 2670 3040 2671 3041 2672 3034 2676 3013 2677 3034 2679 3046 2680 3047 2681 3048 2685 3058 2699 3052 2701 3053 2702 3054 2708 3056 2714 3057 2715 3058 2729 3059 2730 3060 2731 3061 2732 3062 2733 3063 2734 3064 2735 3065 2736 3066 2738 3067 2739 3068 2746 3057 2747 3071 2748 3072 2749 3073 2750 3074 2751 3075 2753 3076 2759 3077 2760 3078 2761 3079 2764 3071 2766 3082 2769 3083 2780 3084 2781 3085 2782 3086 2783 3087 2785 3088 2796 3089 2797 3090 2798 3091 2799 3082 2802 3095 2803 3096 2804 3097 2805 3098 2806 3099 2808 3100 2809 3101 2815 3103 2817 3104 2819 3105 2820 3106 2821 3107 2822 3108 2823 3109 2824 3110 2825 3111 2826 3112 2827 3104 2840 3095 2841 3118 2842 3119 2843 3120 2845 3121 2851 3122 2852 3123 2853 3124 2855 3126 2858 3127 2863 3128 2864 3129 2865 3130 2866 3131 2867 3132 2868 3133 2869 3134 2870 3135 2871 3126 2874 3138 2876 3139 2877 3140 2878 3141 2879 3142 2880 3143 2881 3144 2882 3145 2883 3146 2885 3147 2890 3138 2893 3150 2894 3151 2895 3152 2896 3153 2897 3154 2899 3155 2900 3156 2907 3150 2910 3118 2911 3161 2912 3162 2913 3163 2914 3164 2915 3165 2916 3166 2918 3167 2924 3168 2925 3169 2931 3171 2934 3172 2939 3173 2940 3174 2941 3175 2942 3176 2943 3177 2944 3178 2945 3171 2948 3181 2949 3182 2950 3183 2951 3184 2953 3185 2954 3186 2961 3187 2962 3188 2963 3189 2964 3190 2967 3181 2969 3193 2972 3194 2977 3195 2978 3196 2979 3197 2980 3198 2981 3199 2982 3200 2983 3193 2987 3161 2988 3205 2989 3206 2990 3207 2991 3208 2992 3209 2993 3210 2995 3211 3001 3212 3002 3213 3008 3214 3016 3216 3021 3217 3027 3219 3029 3220 3030 3221 3031 3222 3032 3223 3033 3224 3034 3225 3035 3219 3038 3228 3040 3229 3053 3216 3056 3205 3058 3234 3063 3235 3068 3236 3069 3237 3070 3238 3071 3239 3072 3240 3073 3241 3074 3242 3075 3243 3077 3244 3082 3234 3086 3056 3088 3248 3089 3249 3090 3250 3093 3253 3096 3256 3097 3257 3098 3258 3101 3261 3104 3264 3105 3265 3106 3266 3109 3269 3110 3270 3113 3273 3114 3274 3120 3276 3121 3277 3124 3280 3125 3281 3126 3282 3127 3283 3128 3284 3131 3287 3132 3288 3136 3291 3137 3292 3142 3295 3143 3296 3148 3299 3149 3300 3154 3303 3155 3304 3164 0", {"moves.rivet", 0, "look.rivet", 516, "field.rivet", 548, "fighters.rivet", 850, "combat.rivet", 1117, "bots.rivet", 1454, "draw.rivet", 1780, "rivet/note.rivet", 2223, "battle.rivet", 2237, "rivet/time.rivet", 2843, "screen.rivet", 2875, "main.rivet", 3306}, debug.info(1, "l") - 16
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

local rivet_ticks = { { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- battle
	rivet_set(), -- feed
	rivet_set(), -- board
	rivet_set(), -- board_open
	rivet_set(), -- Battle.best
	rivet_set(), -- Battle.boars_left
	rivet_set(), -- Battle.boars_up
	rivet_set(), -- Battle.ends
	rivet_set(), -- Battle.stage
	rivet_set(), -- Battle.stags_left
	rivet_set(), -- Battle.stags_up
	rivet_set(), -- Battle.winner
	rivet_set(), -- Warrior.combo
	rivet_set(), -- Warrior.pick
	rivet_set(), -- Warrior.side
	rivet_set(), -- Warrior.wire
	false,
	false,
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- the clock
}

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[20]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[21]) rivet_clock = nil if not ok then error(message, 0) end end)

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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local Act_Light = table.freeze({"Light"})
local Act_Heavy = table.freeze({"Heavy"})
local Act_Block = table.freeze({"Block"})
local Act_Lower = table.freeze({"Lower"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_heard = rivet_remotes:WaitForChild("heard")
local remote_bots_at = rivet_remotes:WaitForChild("bots_at")
local remote_bots_at_sure = rivet_remotes:WaitForChild("bots_at!")
local remote_throw_me = rivet_remotes:WaitForChild("throw_me")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_ask = rivet_remotes:WaitForChild("ask")
local remote_choose = rivet_remotes:WaitForChild("choose")
local remote_synced_battle = rivet_remotes:WaitForChild("synced_battle")
local remote_synced_feed = rivet_remotes:WaitForChild("synced_feed")
local remote_synced_board = rivet_remotes:WaitForChild("synced_board")

local function rivet_newest(f: (buffer, any) -> ())
	local last = nil

	return function(b: buffer, x: any)
		local n = buffer.readu16(b, 0)

		if last ~= nil then
			local ahead = (n - last) % 65536

			if ahead == 0 or ahead >= 32768 then
				return
			end
		end

		last = n
		f(b, x)
	end
end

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

	local cases_News = {Came = 0, Took = 1, Struck = 2, Fell = 3, Went = 4}
	local cases_Act = {Light = 0, Heavy = 1, Block = 2, Lower = 3, Dodge = 4}

	@native function rivet_unpack.heard(b, x)
		local len, at = buffer.len(b), 0
		local xn = 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local c4 = buffer.readu8(b, at)
			at += 1
			local v3

			if c4 == 0 then
				local v5
				v5, at = readint(b, at, len)
				local v6 = buffer.readu8(b, at)
				local v7 = buffer.readu8(b, at + 1)
				local v8
				local t9 = buffer.readu8(b, at + 2)
				at += 3

				if t9 == 1 then
					xn += 1
					local v10 = x[xn]
					v8 = v10
				end

				local v11 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				v3 = {"Came", v5, v6, v7, v8, v11}
				at += 12
			elseif c4 == 1 then
				local v12
				v12, at = readint(b, at, len)
				local v13 = buffer.readu8(b, at)
				at += 1
				local v14
				v14, at = readint(b, at, len)
				local v15 = buffer.readu8(b, at) == 1
				local v16 = buffer.readf64(b, at + 1)
				local v17 = buffer.readf64(b, at + 9)
				v3 = {"Took", v12, v13, v14, v15, v16, v17}
				at += 17
			elseif c4 == 2 then
				local v18
				v18, at = readint(b, at, len)
				local v19
				v19, at = readint(b, at, len)
				local v20 = buffer.readu8(b, at)
				at += 1
				local v21
				v21, at = readint(b, at, len)
				v3 = {"Struck", v18, v19, v20, v21}
			elseif c4 == 3 then
				local v22
				v22, at = readint(b, at, len)
				local v23
				v23, at = readint(b, at, len)
				v3 = {"Fell", v22, v23}
			else
				local v24
				v24, at = readint(b, at, len)
				v3 = {"Went", v24}
			end

			a1[i2] = v3
		end

		return a1
	end

	@native function rivet_unpack.bots_at(b, x)
		local len, at = buffer.len(b), 2
		local a1 = buffer.readf64(b, at)
		at += 8
		local n1
		n1, at = readuint(b, at, len)
		local a2 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4 = buffer.readu16(b, at)
				local v5 = buffer.readi16(b, at + 2)
				local v6 = buffer.readi16(b, at + 4)
				local v7 = buffer.readi16(b, at + 6)
				local v8 = buffer.readu8(b, at + 8)
				v3 = {wire = v4, x = v5, y = v6, z = v7, face = v8}
			end

			a2[i2] = v3
			at += 9
		end

		return a1, a2
	end

	function rivet_pack.ask(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, cases_Act[c1])
		at += 1

		if c1 == "Dodge" then
			local p2 = a1[2]
			buffer.writef32(out, at, p2.X)
			buffer.writef32(out, at + 4, p2.Y)
			buffer.writef32(out, at + 8, p2.Z)
			at += 12
		end

		return taken(at)
	end

	function rivet_pack.choose(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_unpack.synced_battle(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1 = buffer.readu8(b, at)
			local v2 = buffer.readf64(b, at + 1)
			at += 9
			local v3
			v3, at = readint(b, at, len)
			local v4
			v4, at = readint(b, at, len)
			local v5
			v5, at = readint(b, at, len)
			local v6
			v6, at = readint(b, at, len)
			local v7
			local t8 = buffer.readu8(b, at)
			at += 1

			if t8 == 1 then
				local v9 = buffer.readu8(b, at)
				v7 = v9
				at += 1
			end

			local n11
			n11, at = readuint(b, at, len)
			local v10 = buffer.readstring(b, at, n11)
			at += n11
			a1 = {stage = v1, ends = v2, stags_left = v3, boars_left = v4, stags_up = v5, boars_up = v6, winner = v7, best = v10}
		end

		return a1
	end

	@native function rivet_unpack.synced_feed(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local n4
			n4, at = readuint(b, at, len)
			local v3 = buffer.readstring(b, at, n4)
			at += n4
			a1[i2] = v3
		end

		return a1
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
				local v6 = buffer.readu8(b, at)
				local v7 = buffer.readu8(b, at + 1)
				at += 2
				local v8
				v8, at = readint(b, at, len)
				local v9
				v9, at = readint(b, at, len)
				v3 = {name = v4, side = v6, weapon = v7, takedowns = v8, falls = v9}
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

local input_Controls, input_Controls_actions = rivet_input("Controls", {
	{ "light", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Strike" },
	{ "heavy", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonR1 } }, "Heavy" },
	{ "block", "Bool", { { KeyCode = Enum.KeyCode.MouseRightButton }, { KeyCode = Enum.KeyCode.ButtonL2 } }, "Block" },
	{ "dodge", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonB } }, "Dodge" },
	{ "board", "Bool", { { KeyCode = Enum.KeyCode.Tab }, { KeyCode = Enum.KeyCode.ButtonSelect } }, "Board" },
	{ "sword", "Bool", { { KeyCode = Enum.KeyCode.One }, { KeyCode = Enum.KeyCode.DPadUp } }, nil },
	{ "greataxe", "Bool", { { KeyCode = Enum.KeyCode.Two }, { KeyCode = Enum.KeyCode.DPadRight } }, nil },
	{ "spear", "Bool", { { KeyCode = Enum.KeyCode.Three }, { KeyCode = Enum.KeyCode.DPadDown } }, nil },
	{ "daggers", "Bool", { { KeyCode = Enum.KeyCode.Four }, { KeyCode = Enum.KeyCode.DPadLeft } }, nil },
})

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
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

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Clash = {
	swish = { name = "swish", class = "Sound", id = "rbxassetid://9120972444", props = { Volume = 0.5, RollOffMaxDistance = 70 } },
	block = { name = "block", class = "Sound", id = "rbxassetid://9120811299", props = { Volume = 0.8, RollOffMaxDistance = 80 } },
	wound = { name = "wound", class = "Sound", id = "rbxassetid://9120871244", props = { Volume = 0.7, RollOffMaxDistance = 80 } },
}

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

		rivet_show_sets(nil, nil, table.unpack(shows))
	end)

	return mine
end

local Warrior = rivet_mine("Warrior", function()
	return {side = nil, pick = 0, wire = 0, hp = 100, stamina = 100, combo = 0}
end, {
	{"side", {maybe = {cases = {"Stags", "Boars"}}}, nil},
	{"pick", {cases = {"Sword", "Greataxe", "Spear", "Daggers"}}, nil},
	{"wire", "int", nil},
	{"hp", "int", nil},
	{"stamina", "int", nil},
	{"combo", "int", nil},
}, rivet_shows[14], rivet_shows[15], rivet_shows[16], rivet_shows[17])

local leave

local function rivet_show_Weapon(value: number)
	if value == 0 then
		return "Sword"
	elseif value == 1 then
		return "Greataxe"
	elseif value == 2 then
		return "Spear"
	else
		return "Daggers"
	end
end

local SWORD: {any} = {lights = {{name = "slash", plane = 0, wind = 0.3, swing = 0.18, recover = 0.3, from = 75, to = -75, reach = 6, damage = 22, stamina = 8, stagger = 0.5, near = 0, knock = 0, breaks = false}, {name = "backhand", plane = 0, wind = 0.28, swing = 0.18, recover = 0.3, from = -75, to = 75, reach = 6, damage = 22, stamina = 8, stagger = 0.5, near = 0, knock = 0, breaks = false}, {name = "cleave", plane = 1, wind = 0.34, swing = 0.16, recover = 0.32, from = 75, to = -25, reach = 6, damage = 28, stamina = 10, stagger = 0.55, near = 0, knock = 0, breaks = false}, {name = "lunge", plane = 2, wind = 0.3, swing = 0.14, recover = 0.4, reach = 6.8, near = 1.5, damage = 30, stamina = 10, stagger = 0.6, knock = 42, from = 0, to = 0, breaks = false}}, heavy = {name = "great slash", plane = 0, wind = 0.65, swing = 0.24, recover = 0.5, from = 100, to = -100, reach = 6.5, damage = 45, stamina = 20, stagger = 0.8, knock = 30, breaks = true, near = 0}, blade = 3.6, grip = 0.6, walk = 15, guard = 0.6}
local GREATAXE: {any} = {lights = {{name = "chop", plane = 0, wind = 0.48, swing = 0.24, recover = 0.42, from = 85, to = -85, reach = 7, damage = 34, stamina = 12, stagger = 0.7, near = 0, knock = 0, breaks = false}, {name = "hew", plane = 1, wind = 0.5, swing = 0.2, recover = 0.45, from = 80, to = -30, reach = 7, near = 1, damage = 40, stamina = 13, stagger = 0.75, knock = 0, breaks = false}, {name = "reap", plane = 0, wind = 0.5, swing = 0.28, recover = 0.55, from = -105, to = 105, reach = 7.2, damage = 42, stamina = 14, stagger = 0.8, knock = 55, near = 0, breaks = false}}, heavy = {name = "headsman", plane = 1, wind = 0.9, swing = 0.22, recover = 0.7, from = 85, to = -35, reach = 7.4, near = 1, damage = 70, stamina = 26, stagger = 1.1, knock = 45, breaks = true}, blade = 4.4, grip = 1.2, walk = 13, guard = 0.8}
local SPEAR: {any} = {lights = {{name = "jab", plane = 2, wind = 0.3, swing = 0.15, recover = 0.32, reach = 9.5, near = 3, damage = 20, stamina = 7, stagger = 0.45, from = 0, to = 0, knock = 0, breaks = false}, {name = "sweep", plane = 0, wind = 0.34, swing = 0.2, recover = 0.36, from = 45, to = -45, reach = 8.5, near = 2.5, damage = 18, stamina = 8, stagger = 0.45, knock = 0, breaks = false}, {name = "jab", plane = 2, wind = 0.28, swing = 0.15, recover = 0.32, reach = 9.5, near = 3, damage = 24, stamina = 7, stagger = 0.5, from = 0, to = 0, knock = 0, breaks = false}, {name = "drive", plane = 2, wind = 0.34, swing = 0.16, recover = 0.45, reach = 10, near = 3, damage = 26, stamina = 10, stagger = 0.6, knock = 45, from = 0, to = 0, breaks = false}}, heavy = {name = "skewer", plane = 2, wind = 0.7, swing = 0.18, recover = 0.55, reach = 11, near = 3, damage = 48, stamina = 20, stagger = 0.85, knock = 35, breaks = true, from = 0, to = 0}, blade = 7.5, grip = -1.5, walk = 14, guard = 0.7}
local DAGGERS: {any} = {lights = {{name = "cut", plane = 0, wind = 0.17, swing = 0.11, recover = 0.2, from = 60, to = -60, reach = 4.6, damage = 12, stamina = 5, stagger = 0.35, near = 0, knock = 0, breaks = false}, {name = "cut", plane = 0, wind = 0.17, swing = 0.11, recover = 0.2, from = -60, to = 60, reach = 4.6, damage = 12, stamina = 5, stagger = 0.35, near = 0, knock = 0, breaks = false}, {name = "stab", plane = 2, wind = 0.18, swing = 0.1, recover = 0.22, reach = 4.8, near = 1, damage = 14, stamina = 5, stagger = 0.4, from = 0, to = 0, knock = 0, breaks = false}, {name = "flurry", plane = 1, wind = 0.22, swing = 0.12, recover = 0.35, from = 70, to = -30, reach = 4.6, damage = 18, stamina = 7, stagger = 0.5, knock = 30, near = 0, breaks = false}}, heavy = {name = "gut", plane = 2, wind = 0.45, swing = 0.14, recover = 0.4, reach = 5.2, near = 1, damage = 34, stamina = 15, stagger = 0.7, knock = 20, breaks = true, from = 0, to = 0}, blade = 1.6, grip = 0.2, walk = 17, guard = 0.9}

@native local function Weapon_set(self: number)
	if self == 0 then
		return SWORD
	elseif self == 1 then
		return GREATAXE
	elseif self == 2 then
		return SPEAR
	else
		return DAGGERS
	end
end

local function Weapon_told(self: number)
	if self == 0 then
		return "Even: a slash each way, one from above, a thrust to finish"
	elseif self == 1 then
		return "Slow and wide: each blow hits hard and throws them back"
	elseif self == 2 then
		return "Long and narrow: thrusts that keep them at a distance"
	else
		return "Quick and short: four cuts before they can answer"
	end
end

local function eased(move: {any}, at: number)
	local x: number = math.clamp(at / move.swing, 0, 1)
	return x * x * (3 - 2 * x)
end

@native local function blade_angle(move: {any}, at: number)
	return math.lerp(move.from, move.to, eased(move, at))
end

local function thrust_reach(move: {any}, at: number)
	return math.lerp(move.near, move.reach, eased(move, at))
end

@native local function face_of(look: vector)
	return math.atan2(look.X, look.Z)
end

local function facing_at(at: vector, face: number)
	return CFrame.new(at) * CFrame.Angles(0, face + math.pi, 0)
end

local function toward(face: number, turn: number)
	local way: number = face - math.rad(turn)
	return Vector3.new(math.sin(way), 0, math.cos(way))
end

local RESTING: {any} = {turn = 40, out = 1.2, aim = 25, pitch = 55}
local GUARDING: {any} = {turn = 0, out = 1.6, aim = -80, pitch = 25}
local REELING: {any} = {turn = 50, out = 0.8, aim = 60, pitch = -35}
local FALLEN: {any} = {turn = 30, out = 0.6, aim = 30, pitch = -80}

local function between(a: {any}, b: {any}, x: number)
	local k: number = math.clamp(x, 0, 1)
	return {turn = math.lerp(a.turn, b.turn, k), out = math.lerp(a.out, b.out, k), aim = math.lerp(a.aim, b.aim, k), pitch = math.lerp(a.pitch, b.pitch, k)}
end

local function swinging(set: {any}, move: {any}, at: number)
	local set_grip: number = set.grip
	local set_blade: number = set.blade
	local tip: number = move.reach - set_grip - set_blade
	local _1 = move.plane

	if _1 == 0 then
		local turn: number = blade_angle(move, at)
		return {turn = turn, out = tip, aim = turn, pitch = 0}
	elseif _1 == 1 then
		return {turn = 0, out = tip, aim = 0, pitch = blade_angle(move, at)}
	else
		return {turn = 0, out = math.max(0.3, thrust_reach(move, at) - set_grip - set_blade), aim = 0, pitch = 0}
	end
end

@native local function pose_of(set: {any}, move: {any}, attacking: boolean, t: number, wind: number)
	if not attacking then
		return RESTING
	end

	if t < wind then
		return between(RESTING, swinging(set, move, 0), t / wind)
	else
		local move_swing_: number = move.swing
		return if t < wind + move_swing_ then swinging(set, move, t - wind) else between(swinging(set, move, move_swing_), RESTING, (t - wind - move_swing_) / move.recover)
	end
end

local DARK_STONE: Color3 = Color3.fromRGB(84, 80, 76)
local STEEL: Color3 = Color3.fromRGB(196, 200, 206)
local WOOD: Color3 = Color3.fromRGB(110, 78, 50)
local SKIN: Color3 = Color3.fromRGB(226, 186, 150)
local STAG: Color3 = Color3.fromRGB(52, 104, 196)
local BOAR: Color3 = Color3.fromRGB(184, 52, 44)
local PANEL: Color3 = Color3.fromRGB(24, 22, 28)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
local DIM: Color3 = Color3.fromRGB(160, 154, 146)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)
local HURT: Color3 = Color3.fromRGB(230, 60, 50)
local SPARK: Color3 = Color3.fromRGB(255, 230, 150)
local STAMINA_GREEN: Color3 = Color3.fromRGB(110, 200, 90)

local function side_color(side: number)
	if side == 0 then
		return STAG
	else
		return BOAR
	end
end

@native local function side_name(side: number)
	if side == 0 then
		return "Stags"
	else
		return "Boars"
	end
end

@native local function move_of(set: {any}, move: number, heavy: boolean)
	return if heavy then set.heavy else set.lights[move] or rivet_past_end(set.lights, move)
end

@native local function place_of(spot: {any})
	return Vector3.new(spot.x / 4, spot.y / 4, spot.z / 4)
end

@native local function face_from(spot: {any})
	return spot.face / 256 * 2 * math.pi
end

local drawn: {any} = {}
local folder = Instance.new("Folder")
folder.Name = "Fighters"
folder.Parent = workspace
local guessed: number? = nil
local guessed_heavy: boolean = false

local function guess(heavy: boolean)
	if guessed == nil then
		guessed = (rivet_clock or workspace:GetServerTimeNow())
		guessed_heavy = heavy
	end
end

local function unguess()
	guessed = nil
end

local function blade_of(set: {any}, color: Color3)
	local _2 = Instance.new("Part")
	_2.Name = "Blade"
	_2.Size = Vector3.new(0.25, 0.4, set.blade)
	_2.Color = color
	_2.Material = Enum.Material.Metal
	_2.Reflectance = 0.2
	_2.Anchored = true
	_2.CanCollide = false
	_2.CanQuery = false
	_2.CastShadow = false
	_2.Parent = folder
	return _2
end

local function limb(name: string, size: vector, color: Color3, parent)
	local _3 = Instance.new("Part")
	_3.Name = name
	_3.Size = size
	_3.Color = color
	_3.Material = Enum.Material.SmoothPlastic
	_3.Anchored = true
	_3.CanCollide = false
	_3.CanQuery = false
	_3.Parent = parent
	return _3
end

local function body_of(side: number)
	local model = Instance.new("Model")
	model.Name = "Soldier"
	model.Parent = folder
	local cloth: Color3 = side_color(side)
	return {limb("Torso", Vector3.new(2, 2, 1), cloth, model), limb("Head", Vector3.new(1.2, 1.2, 1.2), SKIN, model), limb("LeftLeg", Vector3.new(0.9, 2, 0.9), DARK_STONE, model), limb("RightLeg", Vector3.new(0.9, 2, 0.9), DARK_STONE, model), limb("LeftArm", Vector3.new(0.8, 2, 0.8), cloth, model), limb("RightArm", Vector3.new(0.8, 0.8, 2), cloth, model)}
end

@native local function arrive(wire: number, side: number, weapon: number, player, at: vector)
	local old: {any}? = drawn[wire]

	if old ~= nil then
		leave(old)
	end

	local set: {any} = Weapon_set(weapon)
	local color: Color3 = if weapon == 2 then WOOD else STEEL
	drawn[wire] = {wire = wire, side = side, weapon = weapon, player = player, parts = if player == nil then body_of(side) else {}, blade = blade_of(set, color), was_at = at, now_at = at, stance = 0, move = 1, heavy = false, since = (rivet_clock or workspace:GetServerTimeNow()), wind = 0, was_face = 0, was_when = (rivet_clock or workspace:GetServerTimeNow()), now_face = 0, now_when = (rivet_clock or workspace:GetServerTimeNow()), stride = 0, fell_at = nil}
end

@native function leave(d: {any})
	d.blade:Destroy()
	local d_parts: {any} = d.parts

	if #d_parts > 0 then
		local it_ = d_parts[1].Parent

		if it_ ~= nil then
			it_:Destroy()
		end
	end

	drawn[d.wire] = nil
end

@native local function holder_of(d: {any})
	local d_parts_: {any} = d.parts
	return if #d_parts_ > 0 then d_parts_[1] else d.blade
end

@native local function mine()
	return Warrior.record.wire
end

local sparks_at = Instance.new("Attachment")

do
	do
		do
			local _4 = Instance.new("ParticleEmitter")
			_4.Name = "Sparks"
			_4.Color = ColorSequence.new(SPARK)
			_4.LightEmission = 1
			_4.Rate = 0
			_4.Lifetime = NumberRange.new(0.15, 0.35)
			_4.Speed = NumberRange.new(14, 26)
			_4.SpreadAngle = Vector2.new(180, 180)
			_4.Size = NumberSequence.new(0.25, 0)
			_4.Parent = sparks_at
		end

		do
			local _5 = Instance.new("ParticleEmitter")
			_5.Name = "Blood"
			_5.Color = ColorSequence.new(HURT)
			_5.Rate = 0
			_5.Lifetime = NumberRange.new(0.3, 0.5)
			_5.Speed = NumberRange.new(6, 12)
			_5.SpreadAngle = Vector2.new(60, 60)
			_5.Acceleration = Vector3.new(0, -40, 0)
			_5.Size = NumberSequence.new(0.35, 0)
			_5.Parent = sparks_at
		end
	end

	sparks_at.Parent = workspace.Terrain
end

local function where_drawn(d: {any})
	local player = d.player

	if player ~= nil then
		local root
		local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it__ ~= nil then
			root = rivet_child_sure(it__, "HumanoidRootPart")
		else
			root = nil
		end

		if root ~= nil then
			return root.Position - Vector3.new(0, 3, 0)
		end
	end

	return d.now_at
end

@native local function show_strike(d: {any}, by: number, how: number, amount: number)
	local at: vector = where_drawn(d) + Vector3.new(0, 3, 0)
	local camera = workspace.CurrentCamera

	if camera == nil then
		return
	end

	if vector.magnitude(camera.CFrame.Position - at) > 140 then
		return
	end

	sparks_at.WorldPosition = at
	local holder = holder_of(d)

	if how == 0 then
		local it___ = sparks_at:FindFirstChild("Blood")

		if it___ ~= nil and not it___:IsA("ParticleEmitter") then
			it___ = nil
		end

		if it___ ~= nil then
			it___:Emit(10)
		end

		rivet_sound_play(rivet_asset(asset_Clash.wound, holder))
	elseif how == 1 or how == 2 or how == 3 or how == 4 then
		local it____ = sparks_at:FindFirstChild("Sparks")

		if it____ ~= nil and not it____:IsA("ParticleEmitter") then
			it____ = nil
		end

		if it____ ~= nil then
			it____:Emit(if how == 2 then 30 else 14)
		end

		rivet_sound_play(rivet_asset(asset_Clash.block, holder))
	else
	end

	if by == mine() or d.wire == mine() then
		local text: string

		if how == 0 then
			text = `{amount}`
		elseif how == 1 then
			text = "blocked"
		elseif how == 2 then
			text = "parried!"
		elseif how == 3 then
			text = "guard broken"
		elseif how == 4 then
			text = "glanced off"
		else
			text = "dodged"
		end

		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.new(0, 120, 0, 36)
		tag.StudsOffsetWorldSpace = Vector3.new(0, 2, 0)
		tag.AlwaysOnTop = true
		tag.Adornee = sparks_at

		do
			do
				local _6 = Instance.new("TextLabel")
				_6.Text = text
				_6.Size = UDim2.new(1, 0, 1, 0)
				_6.BackgroundTransparency = 1
				_6.TextColor3 = if how == 0 then HURT else SPARK
				_6.TextStrokeTransparency = 0.3
				_6.TextScaled = true
				_6.Font = Enum.Font.BuilderSansBold
				_6.Parent = tag
			end
		end

		tag.Parent = folder

		task.delay(0.7, rivet_thread("`after` at draw.rivet:230", function()
			tag:Destroy()
		end, true))
	end
end

@native local function heard(list: {any})
	local now: number = (rivet_clock or workspace:GetServerTimeNow())

	for _, item: {any} in list do
		local _7 = item[1]

		if _7 == "Came" then
			local wire, side, weapon, player, at = item[2], item[3], item[4], item[5], item[6]
			arrive(wire, side, weapon, player, at)
		elseif _7 == "Took" then
			local wire, stance, move, heavy, since, wind = item[2], item[3], item[4], item[5], item[6], item[7]
			local d: {any} = drawn[wire]

			if d == nil then
				continue
			end

			if stance == 1 and d.stance ~= 1 then
				rivet_sound_play(rivet_asset(asset_Clash.swish, holder_of(d)))
			end

			d.stance = stance
			d.move = math.max(move, 1)
			d.heavy = heavy
			d.since = since
			d.wind = wind

			if wire == mine() and stance == 1 then
				local guess_: number? = guessed

				if guess_ ~= nil then
					if heavy == guessed_heavy and now - guess_ < 0.6 then
						d.since = guess_
					end
				end

				guessed = nil
			end
		elseif _7 == "Struck" then
			local wire, by, how, amount = item[2], item[3], item[4], item[5]
			local d: {any} = drawn[wire]

			if d == nil then
				continue
			end

			show_strike(d, by, how, amount)
		elseif _7 == "Fell" then
			local wire = item[2]
			local d: {any} = drawn[wire]

			if d == nil then
				continue
			end

			d.stance = 5
			d.fell_at = now

			if #d.parts == 0 then
				leave(d)
			end
		else
			local wire = item[2]
			local d: {any} = drawn[wire]

			if d == nil then
				continue
			end

			leave(d)
		end
	end
end

remote_heard.OnClientEvent:Connect(rivet_thread("remote `heard`", function(...)
	heard(rivet_unpack.heard(...))
end, true))

@native local function bots_at(when: number, spots: {any})
	local drawn: {any} = drawn

	for _, spot: {any} in spots do
		local d: {any} = drawn[spot.wire]

		if d == nil then
			continue
		end

		d.was_at = d.now_at
		d.was_face = d.now_face
		d.was_when = d.now_when
		d.now_at = place_of(spot)
		d.now_face = face_from(spot)
		d.now_when = when
	end
end

local remote_bots_at_heard = rivet_thread("remote `bots_at`", rivet_newest(function(...)
	bots_at(rivet_unpack.bots_at(...))
end), true)

remote_bots_at.OnClientEvent:Connect(remote_bots_at_heard)
remote_bots_at_sure.OnClientEvent:Connect(remote_bots_at_heard)

local function throw_me(push: vector)
	local root
	local it______
	local it_____ = Players.LocalPlayer

	if it_____ ~= nil then
		it______ = rivet_as_kids(it_____.Character, rivet_kids_Character, false)
	else
		it______ = nil
	end

	if it______ ~= nil then
		root = rivet_child_sure(it______, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	root.AssemblyLinearVelocity = push + Vector3.new(0, 14, 0)
end

remote_throw_me.OnClientEvent:Connect(rivet_thread("remote `throw_me`", throw_me, true))

local function turn_between(a: number, b: number, x: number)
	local d: number = (b - a + math.pi) % (2 * math.pi) - math.pi
	return a + d * x
end

local function pose_now(d: {any}, t: number)
	local set: {any} = Weapon_set(d.weapon)
	local _8 = d.stance

	if _8 == 0 or _8 == 3 then
		return RESTING
	elseif _8 == 2 then
		return GUARDING
	elseif _8 == 4 then
		return REELING
	elseif _8 == 5 then
		return FALLEN
	else
		return pose_of(set, move_of(set, d.move, d.heavy), true, t, d.wind)
	end
end

local function blade_frame(set: {any}, feet: vector, face: number, pose: {any})
	local shoulder: vector = feet + Vector3.new(0, 3.5, 0)
	local hand: vector = shoulder + toward(face, pose.turn) * pose.out
	local up: number = math.rad(pose.pitch)
	local way: vector = toward(face, pose.aim) * math.cos(up) + Vector3.new(0, math.sin(up), 0)
	local middle: vector = hand + way * (set.grip + set.blade / 2)
	return CFrame.lookAt(middle, middle + way)
end

local moving: {any} = {}
local frames: {any} = {}

local function draw_body(d: {any}, feet: vector, face: number, pose: {any}, dt: number)
	local base: CFrame = facing_at(feet, face)
	local fallen: number
	local fell_: number? = d.fell_at

	if fell_ ~= nil then
		fallen = math.min(1, ((rivet_clock or workspace:GetServerTimeNow()) - fell_) / 0.5)
	else
		fallen = 0
	end

	local tipped: CFrame = base * CFrame.Angles(-fallen * math.pi / 2, 0, 0)
	local walking: boolean = vector.magnitude(d.now_at - d.was_at) > 0.05
	local d_stride: number = if walking then d.stride + dt * 9 else d.stride * 0.8
	d.stride = d_stride
	local swing: number = math.sin(d_stride) * 0.6
	local d_parts__: {any} = d.parts
	table.insert(moving, d_parts__[1] or rivet_past_end(d_parts__, 1))
	table.insert(frames, tipped * CFrame.new(0, 3, 0))
	table.insert(moving, d_parts__[2] or rivet_past_end(d_parts__, 2))
	table.insert(frames, tipped * CFrame.new(0, 4.6, 0))
	table.insert(moving, d_parts__[3] or rivet_past_end(d_parts__, 3))
	table.insert(frames, tipped * CFrame.new(-0.5, 2, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -1, 0))
	table.insert(moving, d_parts__[4] or rivet_past_end(d_parts__, 4))
	table.insert(frames, tipped * CFrame.new(0.5, 2, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -1, 0))
	table.insert(moving, d_parts__[5] or rivet_past_end(d_parts__, 5))
	table.insert(frames, tipped * CFrame.new(-1.4, 3, 0))
	local shoulder: vector = (tipped * CFrame.new(1.4, 3.9, 0)).Position
	local hand: vector = feet + Vector3.new(0, 3.5, 0) + toward(face, pose.turn) * pose.out
	local reach: number = vector.magnitude(hand - shoulder)
	local d_parts_item = d_parts__[6] or rivet_past_end(d_parts__, 6)
	table.insert(moving, d_parts_item)
	table.insert(frames, CFrame.lookAt((shoulder + hand) / 2, hand) * CFrame.new(0, 0, 0))
	d_parts_item.Size = Vector3.new(0.8, 0.8, math.max(0.8, reach))
end

do
	local function _9()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")

		RunService.RenderStepped:Connect(rivet_thread("`on` at draw.rivet:369", @native function(dt: number)
			local now: number = (rivet_clock or workspace:GetServerTimeNow())
			local behind: number = now - 0.1
			table.clear(moving)
			table.clear(frames)

			for wire: number, d: {any} in table.clone(drawn) do
				local set: {any} = Weapon_set(d.weapon)
				local d_now_at: vector = d.now_at
				local feet: vector = d_now_at
				local d_now_face: number = d.now_face
				local face: number = d_now_face
				local d_player = d.player
				local player = d_player

				if player ~= nil then
					local root
					local it_______ = rivet_as_kids(player.Character, rivet_kids_Character, false)

					if it_______ ~= nil then
						root = rivet_child_sure(it_______, "HumanoidRootPart")
					else
						root = nil
					end

					if root == nil then
						continue
					end

					feet = root.Position - Vector3.new(0, 3, 0)
					face = face_of(root.CFrame.LookVector)
				else
					local d_was_when: number = d.was_when
					local span: number = d.now_when - d_was_when
					local x: number = if span > 0.001 then math.clamp((behind - d_was_when) / span, 0, 1.5) else 1
					local d_was_at: vector = d.was_at
					feet = d_was_at + (d_now_at - d_was_at) * x
					face = turn_between(d.was_face, d_now_face, math.min(x, 1))
				end

				local pose: {any} = pose_now(d, (if wire == mine() or d_player ~= nil then now else behind) - d.since)

				if wire == mine() then
					local guess_: number? = guessed

					if guess_ ~= nil then
						local next: number = if Warrior.record.combo >= #set.lights then 1 else Warrior.record.combo + 1
						local move: {any} = move_of(set, next, guessed_heavy)
						pose = pose_of(set, move, true, now - guess_, move.wind)
					end
				end

				table.insert(moving, d.blade)
				table.insert(frames, blade_frame(set, feet, face, pose))

				if #d.parts > 0 then
					draw_body(d, feet, face, pose, dt)
					local fell_: number? = d.fell_at

					if fell_ ~= nil then
						if now - fell_ > 3 then
							leave(d)
						end
					end
				end
			end

			workspace:BulkMoveTo(moving, frames, Enum.BulkMoveMode.FireCFrameChanged)
			local body = rivet_as_kids(me.Character, rivet_kids_Character, false)

			if body == nil then
				return
			end

			local fighting__: boolean = Warrior.record.wire ~= 0
			rivet_child_sure(body, "Humanoid").AutoRotate = not fighting__

			if fighting__ then
				local camera = workspace.CurrentCamera

				if camera == nil then
					return
				end

				local look: vector = camera.CFrame.LookVector
				local root = rivet_child_sure(body, "HumanoidRootPart")
				root.CFrame = facing_at(root.Position, face_of(Vector3.new(look.X, 0, look.Z)))
				rivet_child_sure(body, "Humanoid").CameraOffset = Vector3.new(1.6, 0.6, 0)

				if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
					UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
				end
			else
				rivet_child_sure(body, "Humanoid").CameraOffset = Vector3.new(0, 0, 0)
			end

			local guess_: number? = guessed

			if guess_ ~= nil then
				if now - guess_ > 1 then
					guessed = nil
				end
			end
		end, true))
	end

	_9()
end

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
local battle: {any} = {stage = 0, ends = (rivet_clock or workspace:GetServerTimeNow()), stags_left = 0, boars_left = 0, stags_up = 0, boars_up = 0, winner = nil, best = ""}

local function synced_battle(value: {any})
	battle = value
	rivet_show(rivet_shows[2])
end

remote_synced_battle.OnClientEvent:Connect(rivet_thread("remote `synced_battle`", function(...)
	synced_battle(rivet_unpack.synced_battle(...))
end, true))

local feed: {any} = {}

local function synced_feed(value: {any})
	feed = value
	rivet_show(rivet_shows[3])
end

remote_synced_feed.OnClientEvent:Connect(rivet_thread("remote `synced_feed`", function(...)
	synced_feed(rivet_unpack.synced_feed(...))
end, true))

local board: {any} = {}

local function synced_board(value: {any})
	board = value
	rivet_show(rivet_shows[4])
end

remote_synced_board.OnClientEvent:Connect(rivet_thread("remote `synced_board`", function(...)
	synced_board(rivet_unpack.synced_board(...))
end, true))

@native local function whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native local function clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _10 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _10 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _10
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _11 = math.floor(math.max(seconds, 0) + 1e-6)
	if _11 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_11)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _12 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _12 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_12 / scale, places)
end

local board_open: boolean = false

local function fighting_()
	return Warrior.record.wire ~= 0
end

local function left_of_(side: number)
	return if side == 0 then battle.stags_left + battle.stags_up else battle.boars_left + battle.boars_up
end

@native local function top_text()
	local _13 = battle.stage

	if _13 == 0 then
		return "The battle starts in " .. clock_to(battle.ends, 0)
	elseif _13 == 1 then
		return clock_to(battle.ends, 0)
	else
		local side: number? = battle.winner

		if side ~= nil then
			return "The " .. side_name(side) .. " hold the field"
		else
			return "Neither side holds the field"
		end
	end
end

local function waiting_text()
	local battle_stage: number = battle.stage

	if battle_stage == 0 then
		return "Pick your weapon: 1 to 4"
	elseif battle_stage == 1 then
		return "You go in with the next wave. Pick your weapon: 1 to 4"
	else
		local battle_best: string = battle.best
		return if battle_best ~= "" then "Best fighter: " .. battle_best else ""
	end
end

local function side_count(side: number, x: number)
	local frame = Instance.new("Frame")
	frame.Position = UDim2.new(x, 0, 0, 0)
	frame.Size = UDim2.new(0.5, -8, 1, 0)
	frame.BackgroundTransparency = 1

	do
		do
			local _14 = Instance.new("TextLabel")

			local function _15()
				_14.Text = `{side_name(side)}  {left_of_(side)}`
			end

			rivet_follow(_14, _15, rivet_shows[2], rivet_shows[7], rivet_shows[8], rivet_shows[11], rivet_shows[12])
			_14.Size = UDim2.new(1, 0, 1, 0)
			_14.BackgroundTransparency = 1
			_14.TextColor3 = side_color(side)
			_14.TextStrokeTransparency = 0.4
			_14.TextScaled = true
			_14.Font = Enum.Font.BuilderSansBold
			_14.TextXAlignment = if side == 0 then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
			_14.Parent = frame
		end
	end

	return frame
end

local function bar(value: number, most: number, color: Color3, y: number, label: string)
	local frame_ = Instance.new("Frame")
	frame_.AnchorPoint = Vector2.new(0.5, 1)
	frame_.Position = UDim2.new(0.5, 0, 1, y)
	frame_.Size = UDim2.new(0, 320, 0, 16)
	frame_.BackgroundColor3 = PANEL
	frame_.BackgroundTransparency = 0.3

	do
		do
			local _16 = Instance.new("UICorner")
			_16.CornerRadius = UDim.new(0, 6)
			_16.Parent = frame_
		end

		local frame__ = Instance.new("Frame")
		frame__.Size = UDim2.new(math.clamp(value / most, 0, 1), 0, 1, 0)
		frame__.BackgroundColor3 = color

		do
			do
				local _17 = Instance.new("UICorner")
				_17.CornerRadius = UDim.new(0, 6)
				_17.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _18 = Instance.new("TextLabel")
			_18.Text = label
			_18.Size = UDim2.new(1, 0, 1, 0)
			_18.BackgroundTransparency = 1
			_18.TextColor3 = LIGHT
			_18.TextStrokeTransparency = 0.5
			_18.TextScaled = true
			_18.Font = Enum.Font.BuilderSansBold
			_18.Parent = frame_
		end
	end

	return frame_
end

local function weapon_button(weapon: number, n: number)
	local button = Instance.new("TextButton")
	button.Text = `{n}  {rivet_show_Weapon(weapon)}`
	button.Size = UDim2.new(0, 150, 0, 44)

	local function _19()
		if Warrior.record.pick == weapon then
			button.BackgroundColor3 = GOLD
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _19, rivet_shows[15])

	local function _20()
		if Warrior.record.pick == weapon then
			button.TextColor3 = PANEL
		else
			button.TextColor3 = LIGHT
		end
	end

	rivet_follow(button, _20, rivet_shows[15])
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _21 = Instance.new("UICorner")
			_21.CornerRadius = UDim.new(0, 8)
			_21.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:130", function()
		local _22 = buffer.create(1)
		buffer.writeu8(_22, 0, weapon)
		remote_choose:FireServer(_22)
	end, true))

	return button
end

local function board_row(row: {any})
	local frame___ = Instance.new("Frame")
	frame___.Size = UDim2.new(1, 0, 0, 28)
	frame___.BackgroundTransparency = 1

	do
		do
			local _23 = Instance.new("TextLabel")
			_23.Text = row.name
			_23.Size = UDim2.new(0.45, 0, 1, 0)
			_23.BackgroundTransparency = 1
			_23.TextColor3 = side_color(row.side)
			_23.TextScaled = true
			_23.Font = Enum.Font.BuilderSansBold
			_23.TextXAlignment = Enum.TextXAlignment.Left
			_23.Parent = frame___
		end

		do
			local _24 = Instance.new("TextLabel")
			_24.Text = rivet_show_Weapon(row.weapon)
			_24.Position = UDim2.new(0.45, 0, 0, 0)
			_24.Size = UDim2.new(0.25, 0, 1, 0)
			_24.BackgroundTransparency = 1
			_24.TextColor3 = DIM
			_24.TextScaled = true
			_24.Font = Enum.Font.BuilderSans
			_24.Parent = frame___
		end

		do
			local _25 = Instance.new("TextLabel")
			_25.Text = `{row.takedowns} / {row.falls}`
			_25.Position = UDim2.new(0.7, 0, 0, 0)
			_25.Size = UDim2.new(0.3, 0, 1, 0)
			_25.BackgroundTransparency = 1
			_25.TextColor3 = LIGHT
			_25.TextScaled = true
			_25.Font = Enum.Font.BuilderSans
			_25.Parent = frame___
		end
	end

	return frame___
end

local function press(what: {any})
	if fighting_() then
		remote_ask:FireServer(rivet_pack.ask(what))
	end
end

table.insert(rivet_tick_runs, @native function()
	local _26 = rivet_ticks[1]
	local _27, _28 = _26[1], _26[2]

	for _29 = #_27, 1, -1 do
		local _30 = top_text()

		if _30 ~= _28[_29] then
			_28[_29] = _30
			_27[_29].Text = _30
		end
	end
end)

do
	local function _31()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:179")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Fray"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = false

		do
			local textlabel = Instance.new("TextLabel")
			local _32 = rivet_tick(rivet_ticks[1], textlabel, nil)

			local function _33()
				local _34
				_34 = top_text()
				local _35 = _32[1]

				if _35 ~= nil and _34 ~= rivet_ticks[1][2][_35] then
					rivet_ticks[1][2][_35] = _34
					textlabel.Text = _34
				end
			end

			rivet_follow(textlabel, _33, rivet_shows[2], rivet_shows[9], rivet_shows[10], rivet_shows[13])
			textlabel.AnchorPoint = Vector2.new(0.5, 0)
			textlabel.Position = UDim2.new(0.5, 0, 0, 8)
			textlabel.Size = UDim2.new(0, 420, 0, 34)
			textlabel.BackgroundColor3 = PANEL
			textlabel.BackgroundTransparency = 0.35
			textlabel.TextColor3 = LIGHT
			textlabel.TextScaled = true
			textlabel.Font = Enum.Font.BuilderSansBold

			do
				do
					local _36 = Instance.new("UICorner")
					_36.CornerRadius = UDim.new(0, 8)
					_36.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local frame____ = Instance.new("Frame")
			frame____.AnchorPoint = Vector2.new(0.5, 0)
			frame____.Position = UDim2.new(0.5, 0, 0, 46)
			frame____.Size = UDim2.new(0, 420, 0, 28)
			frame____.BackgroundTransparency = 1

			local function _37()
				frame____.Visible = battle.stage ~= 0
			end

			rivet_follow(frame____, _37, rivet_shows[2], rivet_shows[10])

			do
				side_count(0, 0).Parent = frame____
				side_count(1, 0.5).Parent = frame____
			end

			frame____.Parent = screengui

			do
				local _38 = Instance.new("TextLabel")

				local function _39()
					local side: number? = Warrior.record.side

					if side ~= nil then
						_38.Text = "You fight for the " .. side_name(side)
					else
						_38.Text = ""
					end
				end

				rivet_follow(_38, _39, rivet_shows[16])
				_38.AnchorPoint = Vector2.new(0.5, 0)
				_38.Position = UDim2.new(0.5, 0, 0, 78)
				_38.Size = UDim2.new(0, 300, 0, 22)
				_38.BackgroundTransparency = 1

				local function _40()
					local side: number? = Warrior.record.side

					if side ~= nil then
						_38.TextColor3 = side_color(side)
					else
						_38.TextColor3 = LIGHT
					end
				end

				rivet_follow(_38, _40, rivet_shows[16])
				_38.TextStrokeTransparency = 0.5
				_38.TextScaled = true
				_38.Font = Enum.Font.BuilderSans
				_38.Parent = screengui
			end

			local frame_____ = Instance.new("Frame")
			frame_____.AnchorPoint = Vector2.new(1, 0)
			frame_____.Position = UDim2.new(1, -10, 0, 10)
			frame_____.Size = UDim2.new(0, 320, 0, 150)
			frame_____.BackgroundTransparency = 1

			do
				do
					local _41 = Instance.new("UIListLayout")
					_41.Padding = UDim.new(0, 2)
					_41.Parent = frame_____
				end

				@native local function _42()
					local function _43(line: string, _44)
						do
							local _45 = Instance.new("TextLabel")
							_45.Text = line
							_45.Size = UDim2.new(1, 0, 0, 24)
							_45.BackgroundColor3 = PANEL
							_45.BackgroundTransparency = 0.45
							_45.TextColor3 = LIGHT
							_45.TextScaled = true
							_45.Font = Enum.Font.BuilderSans
							_45.TextXAlignment = Enum.TextXAlignment.Right
							_45.Parent = frame_____
							rivet_made(_44, _45)
						end
					end

					for _, line: string in feed do
						rivet_row(line, _43)
					end
				end

				rivet_rows(frame_____, _42, true, "deep", rivet_shows[3])
			end

			frame_____.Parent = screengui
			local frame______ = Instance.new("Frame")
			frame______.Size = UDim2.new(1, 0, 1, 0)
			frame______.BackgroundTransparency = 1

			local function _46()
				frame______.Visible = fighting_()
			end

			rivet_follow(frame______, _46, rivet_shows[17])

			do
				bar(Warrior.record.hp, 100, HURT, -64, `{Warrior.record.hp}`).Parent = frame______
				bar(Warrior.record.stamina, 100, STAMINA_GREEN, -42, "stamina").Parent = frame______

				do
					local _47 = Instance.new("TextLabel")

					local function _48()
						_47.Text = `{rivet_show_Weapon(Warrior.record.pick)}  ·  combo {Warrior.record.combo} of {#Weapon_set(Warrior.record.pick).lights}`
					end

					rivet_follow(_47, _48, rivet_shows[14], rivet_shows[15])
					_47.AnchorPoint = Vector2.new(0.5, 1)
					_47.Position = UDim2.new(0.5, 0, 1, -86)
					_47.Size = UDim2.new(0, 320, 0, 22)
					_47.BackgroundTransparency = 1
					_47.TextColor3 = LIGHT
					_47.TextStrokeTransparency = 0.4
					_47.TextScaled = true
					_47.Font = Enum.Font.BuilderSansBold
					_47.Parent = frame______
				end

				do
					local _49 = Instance.new("TextLabel")
					_49.Text = "Click: strike   E: heavy   Right click: block   Q: dodge"
					_49.AnchorPoint = Vector2.new(0.5, 1)
					_49.Position = UDim2.new(0.5, 0, 1, -16)
					_49.Size = UDim2.new(0, 420, 0, 18)
					_49.BackgroundTransparency = 1
					_49.TextColor3 = DIM
					_49.TextScaled = true
					_49.Font = Enum.Font.BuilderSans

					local function _50()
						_49.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
					end

					rivet_follow(_49, _50, rivet_shows[20])
					_49.Parent = frame______
				end

				local frame_______ = Instance.new("Frame")
				frame_______.AnchorPoint = Vector2.new(0.5, 0.5)
				frame_______.Position = UDim2.new(0.5, 0, 0.5, 0)
				frame_______.Size = UDim2.new(0, 6, 0, 6)
				frame_______.BackgroundColor3 = LIGHT

				do
					do
						local _51 = Instance.new("UICorner")
						_51.CornerRadius = UDim.new(1, 0)
						_51.Parent = frame_______
					end
				end

				frame_______.Parent = frame______
			end

			frame______.Parent = screengui
			local frame________ = Instance.new("Frame")
			frame________.AnchorPoint = Vector2.new(0.5, 1)
			frame________.Position = UDim2.new(0.5, 0, 1, -24)
			frame________.Size = UDim2.new(0, 640, 0, 120)
			frame________.BackgroundColor3 = PANEL
			frame________.BackgroundTransparency = 0.25

			local function _52()
				frame________.Visible = not fighting_()
			end

			rivet_follow(frame________, _52, rivet_shows[17])

			do
				do
					local _53 = Instance.new("UICorner")
					_53.CornerRadius = UDim.new(0, 10)
					_53.Parent = frame________
				end

				do
					local _54 = Instance.new("TextLabel")

					local function _55()
						_54.Text = waiting_text()
					end

					rivet_follow(_54, _55, rivet_shows[2], rivet_shows[6], rivet_shows[10])
					_54.Position = UDim2.new(0, 12, 0, 8)
					_54.Size = UDim2.new(1, -24, 0, 26)
					_54.BackgroundTransparency = 1
					_54.TextColor3 = LIGHT
					_54.TextScaled = true
					_54.Font = Enum.Font.BuilderSansBold
					_54.Parent = frame________
				end

				local frame_________ = Instance.new("Frame")
				frame_________.Position = UDim2.new(0, 12, 0, 40)
				frame_________.Size = UDim2.new(1, -24, 0, 44)
				frame_________.BackgroundTransparency = 1

				do
					do
						local _56 = Instance.new("UIListLayout")
						_56.FillDirection = Enum.FillDirection.Horizontal
						_56.Padding = UDim.new(0, 6)
						_56.Parent = frame_________
					end

					weapon_button(0, 1).Parent = frame_________
					weapon_button(1, 2).Parent = frame_________
					weapon_button(2, 3).Parent = frame_________
					weapon_button(3, 4).Parent = frame_________
				end

				frame_________.Parent = frame________

				do
					local _57 = Instance.new("TextLabel")

					local function _58()
						_57.Text = Weapon_told(Warrior.record.pick)
					end

					rivet_follow(_57, _58, rivet_shows[15])
					_57.Position = UDim2.new(0, 12, 0, 90)
					_57.Size = UDim2.new(1, -24, 0, 22)
					_57.BackgroundTransparency = 1
					_57.TextColor3 = DIM
					_57.TextScaled = true
					_57.Font = Enum.Font.BuilderSans
					_57.Parent = frame________
				end
			end

			frame________.Parent = screengui
			local frame__________ = Instance.new("Frame")
			frame__________.AnchorPoint = Vector2.new(0.5, 0.5)
			frame__________.Position = UDim2.new(0.5, 0, 0.5, 0)
			frame__________.Size = UDim2.new(0, 460, 0, 360)
			frame__________.BackgroundColor3 = PANEL
			frame__________.BackgroundTransparency = 0.15

			local function _59()
				frame__________.Visible = board_open or battle.stage == 2
			end

			rivet_follow(frame__________, _59, rivet_shows[2], rivet_shows[5], rivet_shows[10])

			do
				do
					local _60 = Instance.new("UICorner")
					_60.CornerRadius = UDim.new(0, 10)
					_60.Parent = frame__________
				end

				do
					local _61 = Instance.new("UIPadding")
					_61.PaddingTop = UDim.new(0, 10)
					_61.PaddingLeft = UDim.new(0, 14)
					_61.PaddingRight = UDim.new(0, 14)
					_61.Parent = frame__________
				end

				local frame___________ = Instance.new("Frame")
				frame___________.Size = UDim2.new(1, 0, 1, 0)
				frame___________.BackgroundTransparency = 1

				do
					do
						local _62 = Instance.new("UIListLayout")
						_62.Padding = UDim.new(0, 2)
						_62.Parent = frame___________
					end

					do
						local _63 = Instance.new("TextLabel")
						_63.Text = "Takedowns / falls"
						_63.Size = UDim2.new(1, 0, 0, 26)
						_63.BackgroundTransparency = 1
						_63.TextColor3 = GOLD
						_63.TextScaled = true
						_63.Font = Enum.Font.BuilderSansBold
						_63.Parent = frame___________
					end

					@native local function _64()
						local function _65(row: {any}, _66)
							local _67 = board_row(row)
							_67.Parent = frame___________
							rivet_made(_66, _67)
						end

						for _, row: {any} in board do
							rivet_row(row, _65)
						end
					end

					rivet_rows(frame___________, _64, true, "flat", rivet_shows[4])
				end

				frame___________.Parent = frame__________
			end

			frame__________.Parent = screengui

			do
				local _68 = Instance.new("TextLabel")
				_68.AutoLocalize = false
				_68.RichText = true

				local function _69()
					_68.Text = note
				end

				rivet_follow(_68, _69, rivet_shows[1])
				_68.AnchorPoint = Vector2.new(0.5, 0.5)
				_68.Position = UDim2.new(0.5, 0, 0.3, 0)
				_68.Size = UDim2.new(0, 520, 0, 40)
				_68.BackgroundTransparency = 1
				_68.TextColor3 = GOLD
				_68.TextStrokeTransparency = 0.3
				_68.TextScaled = true
				_68.Font = Enum.Font.BuilderSansBold

				local function _70()
					_68.Visible = note ~= ""
				end

				rivet_follow(_68, _70, rivet_shows[1])
				_68.Parent = screengui
			end
		end

		screengui.Parent = gui

		input_Controls_actions.light.Pressed:Connect(rivet_thread("`on` at screen.rivet:373", function()
			if fighting_() then
				guess(false)
			end

			press(Act_Light)
		end, true))

		input_Controls_actions.heavy.Pressed:Connect(rivet_thread("`on` at screen.rivet:381", function()
			if fighting_() then
				guess(true)
			end

			press(Act_Heavy)
		end, true))

		input_Controls_actions.block.Pressed:Connect(rivet_thread("`on` at screen.rivet:389", function()
			unguess()
			press(Act_Block)
		end, true))

		input_Controls_actions.block.Released:Connect(rivet_thread("`on` at screen.rivet:394", function()
			press(Act_Lower)
		end, true))

		input_Controls_actions.dodge.Pressed:Connect(rivet_thread("`on` at screen.rivet:398", function()
			local body = rivet_as_kids(me.Character, rivet_kids_Character, false)

			if body == nil then
				return
			end

			if not fighting_() or Warrior.record.stamina < 18 then
				return
			end

			local root = rivet_child_sure(body, "HumanoidRootPart")
			local moving: vector = rivet_child_sure(body, "Humanoid").MoveDirection
			local way: vector = if vector.magnitude(moving) > 0.1 then vector.normalize(moving) else -toward(face_of(root.CFrame.LookVector), 0)
			root.AssemblyLinearVelocity = way * 38 + Vector3.new(0, 6, 0)
			press({"Dodge", way})
		end, true))

		input_Controls_actions.board.Pressed:Connect(rivet_thread("`on` at screen.rivet:412", function()
			board_open = not board_open
			rivet_show(rivet_shows[5])
		end, true))

		input_Controls_actions.sword.Pressed:Connect(rivet_thread("`on` at screen.rivet:416", function()
			local _71 = buffer.create(1)
			buffer.writeu8(_71, 0, 0)
			remote_choose:FireServer(_71)
		end, true))

		input_Controls_actions.greataxe.Pressed:Connect(rivet_thread("`on` at screen.rivet:420", function()
			local _72 = buffer.create(1)
			buffer.writeu8(_72, 0, 1)
			remote_choose:FireServer(_72)
		end, true))

		input_Controls_actions.spear.Pressed:Connect(rivet_thread("`on` at screen.rivet:424", function()
			local _73 = buffer.create(1)
			buffer.writeu8(_73, 0, 2)
			remote_choose:FireServer(_73)
		end, true))

		input_Controls_actions.daggers.Pressed:Connect(rivet_thread("`on` at screen.rivet:428", function()
			local _74 = buffer.create(1)
			buffer.writeu8(_74, 0, 3)
			remote_choose:FireServer(_74)
		end, true))
	end

	_31()
end

return {
	["moves"] = {
		eased = eased,
		blade_angle = blade_angle,
		thrust_reach = thrust_reach,
		face_of = face_of,
		facing_at = facing_at,
		toward = toward,
		pose_of = pose_of,
		Plane = {
			Flat = 0,
			Down = 1,
			Thrust = 2,
		},
		Weapon = {
			Sword = 0,
			Greataxe = 1,
			Spear = 2,
			Daggers = 3,
			set = Weapon_set,
			told = Weapon_told,
		},
	},
	["look"] = {
		side_color = side_color,
		side_name = side_name,
	},
	["field"] = {
		Side = {
			Stags = 0,
			Boars = 1,
		},
	},
	["fighters"] = {
		move_of = move_of,
		place_of = place_of,
		face_from = face_from,
		Shown = {
			Ready = 0,
			Attacking = 1,
			Blocking = 2,
			Dodging = 3,
			Staggered = 4,
			Down = 5,
		},
		Strike = {
			Hurt = 0,
			Stopped = 1,
			Parried = 2,
			Broke = 3,
			Glanced = 4,
			Dodged = 5,
		},
	},
	["combat"] = {},
	["bots"] = {},
	["draw"] = {
		guess = guess,
		unguess = unguess,
	},
	["battle"] = {
		Stage = {
			Mustering = 0,
			Fighting = 1,
			Over = 2,
		},
	},
}
