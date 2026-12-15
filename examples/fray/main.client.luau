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
	local map, files, shift = "1 0 1706 2373 1717 0 1719 3075 1731 45 1732 59 1733 72 1734 86 1736 100 1737 107 1738 108 1739 107 1740 109 1741 107 1742 110 1743 107 1744 111 1745 107 1746 100 1749 116 1750 117 1751 116 1752 118 1753 116 1754 119 1755 116 1756 120 1757 116 1758 100 1760 193 1761 194 1762 195 1763 194 1765 200 1766 201 1767 200 1769 205 1770 206 1771 205 1773 296 1774 297 1775 296 1777 301 1778 302 1779 301 1781 306 1782 307 1783 308 1784 307 1786 320 1787 321 1788 322 1789 323 1791 325 1792 326 1793 328 1794 326 1796 338 1797 339 1800 341 1803 343 1804 344 1805 343 1806 346 1807 343 1808 347 1809 343 1810 339 1812 352 1813 353 1814 354 1817 357 1818 358 1819 357 1820 359 1823 354 1825 522 1826 523 1827 524 1828 525 1829 526 1830 527 1831 528 1832 529 1833 530 1834 531 1835 532 1836 533 1837 534 1839 536 1840 537 1841 538 1842 537 1843 539 1844 537 1845 536 1847 543 1848 544 1849 545 1850 544 1851 546 1852 544 1853 543 1855 918 1856 919 1857 918 1859 983 1860 984 1861 983 1863 987 1864 988 1865 987 1867 1847 1868 1848 1871 1852 1872 1860 1873 1863 1874 1864 1876 1867 1877 1868 1878 1869 1879 1870 1883 1874 1884 1875 1887 1878 1888 1879 1889 1880 1890 1881 1891 1882 1892 1883 1893 1884 1894 1885 1895 1886 1896 1887 1897 1888 1898 1889 1899 1879 1900 1878 1902 1893 1903 1894 1904 1895 1905 1896 1906 1897 1907 1898 1908 1899 1909 1900 1910 1901 1911 1902 1912 1894 1913 1893 1915 1907 1916 1908 1917 1910 1920 1911 1921 1912 1922 1913 1923 1915 1926 1916 1929 1919 1932 1922 1935 1924 1936 1922 1938 1934 1939 1935 1942 1936 1945 1939 1946 1940 1947 1942 1950 1953 1951 1954 1952 1956 1955 1957 1958 1958 1961 1961 1964 1964 1967 1967 1968 1968 1972 1971 1973 1972 1974 1971 1976 1976 1980 1977 1982 1978 1983 1979 1984 1980 1985 1981 1986 1982 1987 1983 1988 1984 1989 1985 1990 1977 1993 1988 1995 1989 1996 1990 1997 1991 1998 1992 1999 1993 2000 1994 2001 1995 2002 1996 2003 1988 2007 1976 2010 2000 2011 2001 2014 2002 2024 2003 2028 2007 2029 2003 2031 2010 2032 2011 2033 2012 2039 2014 2040 2015 2043 2018 2044 2019 2046 2021 2047 2023 2057 2024 2059 2027 2069 2028 2073 2034 2074 2035 2077 2036 2078 2035 2079 2037 2080 2035 2081 2038 2082 2035 2083 2039 2084 2035 2085 2040 2086 2035 2087 2041 2088 2035 2090 2044 2091 2045 2092 2046 2093 2047 2094 2048 2096 2050 2097 2051 2099 2052 2100 2053 2101 2054 2102 2055 2103 2056 2104 2057 2105 2058 2106 2051 2110 2044 2112 2062 2113 2063 2118 2068 2119 2069 2121 2071 2122 2072 2126 2073 2129 2075 2135 2077 2136 2078 2139 2081 2140 2082 2141 2083 2142 2084 2143 2085 2145 2088 2146 2089 2149 2090 2150 2091 2154 2095 2158 2099 2164 2100 2167 2103 2173 2104 2174 2105 2176 2107 2177 2108 2181 2112 2187 2113 2192 2068 2196 2121 2197 2123 2200 2124 2206 2125 2207 2126 2208 2127 2209 2128 2210 2129 2211 2130 2215 2122 2222 2135 2223 2136 2243 2137 2246 2135 2248 2140 2249 2141 2250 2142 2251 2141 2253 2145 2254 2146 2255 2148 2258 2149 2259 2148 2260 2150 2261 2148 2262 2151 2263 2148 2264 2152 2265 2148 2266 2153 2267 2148 2268 2146 2270 2158 2271 2159 2272 2160 2273 2161 2274 2162 2275 2163 2276 2164 2277 2163 2279 2167 2280 2168 2282 2171 2283 2172 2284 2173 2293 2174 2294 2175 2295 2176 2297 2177 2298 2179 2300 2180 2301 2181 2302 2182 2303 2183 2304 2184 2305 2185 2306 2186 2307 2187 2308 2188 2309 2190 2310 2191 2311 2192 2312 2193 2314 2194 2315 2197 2318 2198 2319 2199 2323 2203 2325 2204 2327 2206 2328 2207 2329 2208 2330 2209 2343 2210 2344 2211 2345 2212 2346 2213 2348 2215 2349 2217 2350 2218 2351 2219 2354 2222 2355 2223 2356 2224 2359 2227 2360 2228 2362 2229 2364 2231 2368 2232 2381 2233 2382 2234 2384 2236 2386 2237 2387 2238 2389 2239 2390 2242 2391 2243 2393 2245 2394 2246 2398 2251 2400 2253 2401 2254 2404 2255 2405 2256 2406 2257 2410 2261 2411 2262 2413 2264 2414 2265 2415 2266 2416 2268 2419 2269 2420 2270 2426 2276 2427 2279 2433 2280 2434 2281 2436 2283 2437 2284 2443 2285 2444 2286 2445 2287 2446 2288 2448 2290 2449 2291 2452 2294 2455 2297 2458 2298 2459 2299 2468 2304 2469 2305 2471 2307 2472 2308 2474 2309 2475 2310 2477 2312 2478 2313 2479 2314 2485 2307 2486 2367 2497 2368 2508 2369 2519 2925 2520 2926 2521 2925 2523 2935 2524 2936 2525 2937 2526 2938 2529 2939 2532 2942 2535 2939 2537 2947 2538 2948 2539 2949 2542 2948 2544 2994 2546 2996 2547 2997 2548 2996 2550 3000 2551 3001 2552 3000 2554 3004 2555 3005 2558 3006 2559 3005 2560 3007 2561 3005 2562 3008 2569 3005 2570 3004 2572 3012 2573 3013 2576 3014 2577 3013 2578 3016 2579 3013 2580 3017 2583 3013 2585 3025 2586 3026 2587 3027 2588 3028 2589 3029 2591 3030 2592 3031 2595 3032 2600 3033 2601 3034 2602 3035 2603 3036 2604 3037 2605 3038 2606 3039 2607 3031 2611 3026 2612 3031 2614 3044 2615 3045 2616 3046 2617 3047 2618 3048 2619 3049 2620 3050 2622 3051 2623 3052 2629 3054 2630 3055 2631 3056 2633 3057 2634 3058 2641 3054 2643 3061 2645 3062 2646 3063 2647 3064 2648 3065 2649 3066 2650 3067 2651 3068 2652 3061 2656 3045 2657 3061 2659 3073 2660 3074 2661 3075 2662 3076 2664 3077 2674 3078 2683 3079 2684 3080 2686 3081 2687 3082 2694 3085 2695 3086 2700 3089 2701 3086 2703 3092 2704 3093 2709 3094 2711 3095 2712 3096 2713 3097 2714 3098 2715 3099 2716 3100 2717 3101 2718 3094 2721 3104 2723 3105 2724 3106 2725 3107 2726 3108 2727 3109 2728 3110 2729 3111 2730 3104 2733 3114 2735 3115 2736 3116 2737 3117 2738 3118 2739 3119 2740 3120 2741 3121 2742 3114 2746 3093 2747 3114 2749 3126 2750 3127 2751 3128 2755 3138 2769 3132 2771 3133 2772 3134 2778 3136 2784 3137 2785 3138 2799 3139 2800 3140 2801 3141 2802 3142 2803 3143 2804 3144 2805 3145 2806 3146 2808 3147 2809 3148 2816 3137 2817 3151 2818 3152 2819 3153 2820 3154 2821 3155 2823 3156 2829 3157 2830 3158 2831 3159 2834 3151 2836 3162 2839 3163 2850 3164 2851 3165 2852 3166 2853 3167 2855 3168 2866 3169 2867 3170 2868 3171 2869 3162 2872 3175 2873 3176 2874 3177 2875 3178 2876 3179 2878 3180 2879 3181 2885 3183 2887 3184 2889 3185 2890 3186 2891 3187 2892 3188 2893 3189 2894 3190 2895 3191 2896 3192 2897 3184 2910 3175 2911 3198 2912 3199 2913 3200 2915 3201 2921 3202 2922 3203 2923 3204 2925 3206 2928 3207 2933 3208 2934 3209 2935 3210 2936 3211 2937 3212 2938 3213 2939 3214 2940 3215 2941 3206 2944 3218 2946 3219 2947 3220 2948 3221 2949 3222 2950 3223 2951 3224 2952 3225 2953 3226 2955 3227 2960 3218 2963 3230 2964 3231 2965 3232 2966 3233 2967 3234 2969 3235 2970 3236 2977 3230 2980 3198 2981 3241 2982 3242 2983 3243 2984 3244 2985 3245 2986 3246 2988 3247 2994 3248 2995 3249 3001 3251 3004 3252 3009 3253 3010 3254 3011 3255 3012 3256 3013 3257 3014 3258 3015 3251 3018 3261 3019 3262 3020 3263 3021 3264 3023 3265 3024 3266 3031 3267 3032 3268 3033 3269 3034 3270 3037 3261 3039 3273 3042 3274 3047 3275 3048 3276 3049 3277 3050 3278 3051 3279 3052 3280 3053 3273 3057 3241 3058 3285 3059 3286 3060 3287 3061 3288 3062 3289 3063 3290 3065 3291 3071 3292 3072 3293 3078 3294 3086 3296 3091 3297 3097 3299 3099 3300 3100 3301 3101 3302 3102 3303 3103 3304 3104 3305 3105 3299 3108 3308 3110 3309 3123 3296 3126 3285 3128 3314 3133 3315 3138 3316 3139 3317 3140 3318 3141 3319 3142 3320 3143 3321 3144 3322 3145 3323 3147 3324 3152 3314 3156 3136 3158 3328 3159 3329 3160 3330 3163 3333 3166 3336 3167 3337 3168 3338 3171 3341 3174 3344 3175 3345 3176 3346 3179 3349 3180 3350 3183 3353 3184 3354 3190 3356 3191 3357 3194 3360 3195 3361 3196 3362 3197 3363 3198 3364 3201 3367 3202 3368 3206 3371 3207 3372 3212 3375 3213 3376 3218 3379 3219 3380 3224 3383 3225 3384 3234 0", {"moves.rivet", 0, "look.rivet", 516, "field.rivet", 548, "fighters.rivet", 850, "combat.rivet", 1117, "bots.rivet", 1454, "rivet/prelude.rivet", 1780, "draw.rivet", 1802, "rivet/note.rivet", 2303, "battle.rivet", 2317, "rivet/time.rivet", 2923, "screen.rivet", 2955, "main.rivet", 3386}, debug.info(1, "l") - 16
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
				local w8 = buffer.readu8(b, at)
				local v6 = w8 % 2
				local v7 = w8 // 2
				at += 1
				local v9
				v9, at = readint(b, at, len)
				local v10
				v10, at = readint(b, at, len)
				v3 = {name = v4, side = v6, weapon = v7, takedowns = v9, falls = v10}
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
local spare: {any} = {}
local frame_count: number = 0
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

local function blade_of(set: {any}, color: Color3, parent)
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
	_2.Parent = parent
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
	local cloth: Color3 = side_color(side)
	local parts: {any}? = table.remove(spare)

	if parts ~= nil then
		(parts[1] or rivet_past_end(parts, 1)).Color = cloth
		;(parts[5] or rivet_past_end(parts, 5)).Color = cloth
		;(parts[6] or rivet_past_end(parts, 6)).Color = cloth
		local model = (parts[1] or rivet_past_end(parts, 1)).Parent

		if model ~= nil then
			model.Parent = folder
		end

		return parts
	end

	local model = Instance.new("Model")
	model.Name = "Soldier"
	model.Parent = folder
	return {limb("Torso", Vector3.new(2, 2, 1), cloth, model), limb("Head", Vector3.new(1.2, 1.2, 1.2), SKIN, model), limb("LeftLeg", Vector3.new(0.9, 2, 0.9), DARK_STONE, model), limb("RightLeg", Vector3.new(0.9, 2, 0.9), DARK_STONE, model), limb("LeftArm", Vector3.new(0.8, 2, 0.8), cloth, model), limb("RightArm", Vector3.new(0.8, 0.8, 2), cloth, model)}
end

@native local function arrive(wire: number, side: number, weapon: number, player, at: vector)
	local old: {any}? = drawn[wire]

	if old ~= nil then
		leave(old)
	end

	local set: {any} = Weapon_set(weapon)
	local color: Color3 = if weapon == 2 then WOOD else STEEL
	drawn[wire] = {wire = wire, side = side, weapon = weapon, player = player, blade = blade_of(set, color, if player == nil then nil else folder), was_at = at, now_at = at, parts = {}, stance = 0, move = 1, heavy = false, since = (rivet_clock or workspace:GetServerTimeNow()), wind = 0, was_face = 0, was_when = (rivet_clock or workspace:GetServerTimeNow()), now_face = 0, now_when = (rivet_clock or workspace:GetServerTimeNow()), stride = 0, fell_at = nil, arm = 0, last_drawn = (rivet_clock or workspace:GetServerTimeNow())}
end

@native function leave(d: {any})
	d.blade:Destroy()
	local d_parts: {any} = d.parts

	if #d_parts > 0 then
		local model = d_parts[1].Parent

		if model ~= nil then
			model.Parent = nil
		end

		table.insert(spare, d.parts)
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
		local it_ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it_ ~= nil then
			root = rivet_child_sure(it_, "HumanoidRootPart")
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
		local it__ = sparks_at:FindFirstChild("Blood")

		if it__ ~= nil and not it__:IsA("ParticleEmitter") then
			it__ = nil
		end

		if it__ ~= nil then
			it__:Emit(10)
		end

		rivet_sound_play(rivet_asset(asset_Clash.wound, holder))
	elseif how == 1 or how == 2 or how == 3 or how == 4 then
		local it___ = sparks_at:FindFirstChild("Sparks")

		if it___ ~= nil and not it___:IsA("ParticleEmitter") then
			it___ = nil
		end

		if it___ ~= nil then
			it___:Emit(if how == 2 then 30 else 14)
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

		task.delay(0.7, rivet_thread("`after` at draw.rivet:260", function()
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

			if d.player ~= nil then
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
	local it_____
	local it____ = Players.LocalPlayer

	if it____ ~= nil then
		it_____ = rivet_as_kids(it____.Character, rivet_kids_Character, false)
	else
		it_____ = nil
	end

	if it_____ ~= nil then
		root = rivet_child_sure(it_____, "HumanoidRootPart")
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
	local reach: number = math.max(0.8, vector.magnitude(hand - shoulder))
	local d_parts_item = d_parts__[6] or rivet_past_end(d_parts__, 6)
	table.insert(moving, d_parts_item)
	table.insert(frames, CFrame.lookAt((shoulder + hand) / 2, hand))
	local _9: number = reach - d.arm

	if -0.15 > _9 or _9 > 0.15 then
		d.arm = reach
		d_parts_item.Size = Vector3.new(0.8, 0.8, reach)
	end
end

do
	local function _10()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")

		RunService.RenderStepped:Connect(rivet_thread("`on` at draw.rivet:404", @native function()
			local now: number = (rivet_clock or workspace:GetServerTimeNow())
			local behind: number = now - 0.1
			local eye: vector
			local it______ = workspace.CurrentCamera

			if it______ ~= nil then
				eye = it______.CFrame.Position
			else
				eye = nil
			end

			if eye == nil then
				eye = Vector3.new(0, 0, 0)
			end

			table.clear(moving)
			table.clear(frames)
			frame_count += 1
			local made: number = 0

			for wire: number, d: {any} in table.clone(drawn) do
				if d.player == nil and #d.parts == 0 then
					if made >= 6 then
						continue
					end

					made += 1
					d.parts = body_of(d.side)
					d.blade.Parent = folder
				end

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
					local far: number = vector.magnitude(feet - eye)
					local every_: number = if far > 150 then 4 else if far > 70 then 2 else 1

					if (frame_count + wire) % every_ ~= 0 and d.fell_at == nil then
						continue
					end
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
					draw_body(d, feet, face, pose, math.min(now - d.last_drawn, 0.1))
					d.last_drawn = now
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

	_10()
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
		local _11 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _11 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _11
		return string.format(`%s.%0{places}d`, whole_clock(ticks // scale), ticks % scale)
	end

	local _12 = math.floor(math.max(seconds, 0) + 1e-6)
	if _12 * 0 ~= 0 then rivet_whole("math.floor") end
	return whole_clock(_12)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _13 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _13 * 0 ~= 0 then rivet_whole("math.ceil") end
	return clock(_13 / scale, places)
end

local board_open: boolean = false

local function fighting_()
	return Warrior.record.wire ~= 0
end

local function left_of_(side: number)
	return if side == 0 then battle.stags_left + battle.stags_up else battle.boars_left + battle.boars_up
end

@native local function top_text()
	local _14 = battle.stage

	if _14 == 0 then
		return "The battle starts in " .. clock_to(battle.ends, 0)
	elseif _14 == 1 then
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
			local _15 = Instance.new("TextLabel")

			local function _16()
				_15.Text = `{side_name(side)}  {left_of_(side)}`
			end

			rivet_follow(_15, _16, rivet_shows[2], rivet_shows[7], rivet_shows[8], rivet_shows[11], rivet_shows[12])
			_15.Size = UDim2.new(1, 0, 1, 0)
			_15.BackgroundTransparency = 1
			_15.TextColor3 = side_color(side)
			_15.TextStrokeTransparency = 0.4
			_15.TextScaled = true
			_15.Font = Enum.Font.BuilderSansBold
			_15.TextXAlignment = if side == 0 then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
			_15.Parent = frame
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
			local _17 = Instance.new("UICorner")
			_17.CornerRadius = UDim.new(0, 6)
			_17.Parent = frame_
		end

		local frame__ = Instance.new("Frame")
		frame__.Size = UDim2.new(math.clamp(value / most, 0, 1), 0, 1, 0)
		frame__.BackgroundColor3 = color

		do
			do
				local _18 = Instance.new("UICorner")
				_18.CornerRadius = UDim.new(0, 6)
				_18.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _19 = Instance.new("TextLabel")
			_19.Text = label
			_19.Size = UDim2.new(1, 0, 1, 0)
			_19.BackgroundTransparency = 1
			_19.TextColor3 = LIGHT
			_19.TextStrokeTransparency = 0.5
			_19.TextScaled = true
			_19.Font = Enum.Font.BuilderSansBold
			_19.Parent = frame_
		end
	end

	return frame_
end

local function weapon_button(weapon: number, n: number)
	local button = Instance.new("TextButton")
	button.Text = `{n}  {rivet_show_Weapon(weapon)}`
	button.Size = UDim2.new(0, 150, 0, 44)

	local function _20()
		if Warrior.record.pick == weapon then
			button.BackgroundColor3 = GOLD
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _20, rivet_shows[15])

	local function _21()
		if Warrior.record.pick == weapon then
			button.TextColor3 = PANEL
		else
			button.TextColor3 = LIGHT
		end
	end

	rivet_follow(button, _21, rivet_shows[15])
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _22 = Instance.new("UICorner")
			_22.CornerRadius = UDim.new(0, 8)
			_22.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:130", function()
		local _23 = buffer.create(1)
		buffer.writeu8(_23, 0, weapon)
		remote_choose:FireServer(_23)
	end, true))

	return button
end

local function board_row(row: {any})
	local frame___ = Instance.new("Frame")
	frame___.Size = UDim2.new(1, 0, 0, 28)
	frame___.BackgroundTransparency = 1

	do
		do
			local _24 = Instance.new("TextLabel")
			_24.Text = row.name
			_24.Size = UDim2.new(0.45, 0, 1, 0)
			_24.BackgroundTransparency = 1
			_24.TextColor3 = side_color(row.side)
			_24.TextScaled = true
			_24.Font = Enum.Font.BuilderSansBold
			_24.TextXAlignment = Enum.TextXAlignment.Left
			_24.Parent = frame___
		end

		do
			local _25 = Instance.new("TextLabel")
			_25.Text = rivet_show_Weapon(row.weapon)
			_25.Position = UDim2.new(0.45, 0, 0, 0)
			_25.Size = UDim2.new(0.25, 0, 1, 0)
			_25.BackgroundTransparency = 1
			_25.TextColor3 = DIM
			_25.TextScaled = true
			_25.Font = Enum.Font.BuilderSans
			_25.Parent = frame___
		end

		do
			local _26 = Instance.new("TextLabel")
			_26.Text = `{row.takedowns} / {row.falls}`
			_26.Position = UDim2.new(0.7, 0, 0, 0)
			_26.Size = UDim2.new(0.3, 0, 1, 0)
			_26.BackgroundTransparency = 1
			_26.TextColor3 = LIGHT
			_26.TextScaled = true
			_26.Font = Enum.Font.BuilderSans
			_26.Parent = frame___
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
	local _27 = rivet_ticks[1]
	local _28, _29 = _27[1], _27[2]

	for _30 = #_28, 1, -1 do
		local _31 = top_text()

		if _31 ~= _29[_30] then
			_29[_30] = _31
			_28[_30].Text = _31
		end
	end
end)

do
	local function _32()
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
			local _33 = rivet_tick(rivet_ticks[1], textlabel, nil)

			local function _34()
				local _35
				_35 = top_text()
				local _36 = _33[1]

				if _36 ~= nil and _35 ~= rivet_ticks[1][2][_36] then
					rivet_ticks[1][2][_36] = _35
					textlabel.Text = _35
				end
			end

			rivet_follow(textlabel, _34, rivet_shows[2], rivet_shows[9], rivet_shows[10], rivet_shows[13])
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
					local _37 = Instance.new("UICorner")
					_37.CornerRadius = UDim.new(0, 8)
					_37.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local frame____ = Instance.new("Frame")
			frame____.AnchorPoint = Vector2.new(0.5, 0)
			frame____.Position = UDim2.new(0.5, 0, 0, 46)
			frame____.Size = UDim2.new(0, 420, 0, 28)
			frame____.BackgroundTransparency = 1

			local function _38()
				frame____.Visible = battle.stage ~= 0
			end

			rivet_follow(frame____, _38, rivet_shows[2], rivet_shows[10])

			do
				side_count(0, 0).Parent = frame____
				side_count(1, 0.5).Parent = frame____
			end

			frame____.Parent = screengui

			do
				local _39 = Instance.new("TextLabel")

				local function _40()
					local side: number? = Warrior.record.side

					if side ~= nil then
						_39.Text = "You fight for the " .. side_name(side)
					else
						_39.Text = ""
					end
				end

				rivet_follow(_39, _40, rivet_shows[16])
				_39.AnchorPoint = Vector2.new(0.5, 0)
				_39.Position = UDim2.new(0.5, 0, 0, 78)
				_39.Size = UDim2.new(0, 300, 0, 22)
				_39.BackgroundTransparency = 1

				local function _41()
					local side: number? = Warrior.record.side

					if side ~= nil then
						_39.TextColor3 = side_color(side)
					else
						_39.TextColor3 = LIGHT
					end
				end

				rivet_follow(_39, _41, rivet_shows[16])
				_39.TextStrokeTransparency = 0.5
				_39.TextScaled = true
				_39.Font = Enum.Font.BuilderSans
				_39.Parent = screengui
			end

			local frame_____ = Instance.new("Frame")
			frame_____.AnchorPoint = Vector2.new(1, 0)
			frame_____.Position = UDim2.new(1, -10, 0, 10)
			frame_____.Size = UDim2.new(0, 320, 0, 150)
			frame_____.BackgroundTransparency = 1

			do
				do
					local _42 = Instance.new("UIListLayout")
					_42.Padding = UDim.new(0, 2)
					_42.Parent = frame_____
				end

				@native local function _43()
					local function _44(line: string, _45)
						do
							local _46 = Instance.new("TextLabel")
							_46.Text = line
							_46.Size = UDim2.new(1, 0, 0, 24)
							_46.BackgroundColor3 = PANEL
							_46.BackgroundTransparency = 0.45
							_46.TextColor3 = LIGHT
							_46.TextScaled = true
							_46.Font = Enum.Font.BuilderSans
							_46.TextXAlignment = Enum.TextXAlignment.Right
							_46.Parent = frame_____
							rivet_made(_45, _46)
						end
					end

					for _, line: string in feed do
						rivet_row(line, _44)
					end
				end

				rivet_rows(frame_____, _43, true, "deep", rivet_shows[3])
			end

			frame_____.Parent = screengui
			local frame______ = Instance.new("Frame")
			frame______.Size = UDim2.new(1, 0, 1, 0)
			frame______.BackgroundTransparency = 1

			local function _47()
				frame______.Visible = fighting_()
			end

			rivet_follow(frame______, _47, rivet_shows[17])

			do
				bar(Warrior.record.hp, 100, HURT, -64, `{Warrior.record.hp}`).Parent = frame______
				bar(Warrior.record.stamina, 100, STAMINA_GREEN, -42, "stamina").Parent = frame______

				do
					local _48 = Instance.new("TextLabel")

					local function _49()
						_48.Text = `{rivet_show_Weapon(Warrior.record.pick)}  ·  combo {Warrior.record.combo} of {#Weapon_set(Warrior.record.pick).lights}`
					end

					rivet_follow(_48, _49, rivet_shows[14], rivet_shows[15])
					_48.AnchorPoint = Vector2.new(0.5, 1)
					_48.Position = UDim2.new(0.5, 0, 1, -86)
					_48.Size = UDim2.new(0, 320, 0, 22)
					_48.BackgroundTransparency = 1
					_48.TextColor3 = LIGHT
					_48.TextStrokeTransparency = 0.4
					_48.TextScaled = true
					_48.Font = Enum.Font.BuilderSansBold
					_48.Parent = frame______
				end

				do
					local _50 = Instance.new("TextLabel")
					_50.Text = "Click: strike   E: heavy   Right click: block   Q: dodge"
					_50.AnchorPoint = Vector2.new(0.5, 1)
					_50.Position = UDim2.new(0.5, 0, 1, -16)
					_50.Size = UDim2.new(0, 420, 0, 18)
					_50.BackgroundTransparency = 1
					_50.TextColor3 = DIM
					_50.TextScaled = true
					_50.Font = Enum.Font.BuilderSans

					local function _51()
						_50.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
					end

					rivet_follow(_50, _51, rivet_shows[20])
					_50.Parent = frame______
				end

				local frame_______ = Instance.new("Frame")
				frame_______.AnchorPoint = Vector2.new(0.5, 0.5)
				frame_______.Position = UDim2.new(0.5, 0, 0.5, 0)
				frame_______.Size = UDim2.new(0, 6, 0, 6)
				frame_______.BackgroundColor3 = LIGHT

				do
					do
						local _52 = Instance.new("UICorner")
						_52.CornerRadius = UDim.new(1, 0)
						_52.Parent = frame_______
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

			local function _53()
				frame________.Visible = not fighting_()
			end

			rivet_follow(frame________, _53, rivet_shows[17])

			do
				do
					local _54 = Instance.new("UICorner")
					_54.CornerRadius = UDim.new(0, 10)
					_54.Parent = frame________
				end

				do
					local _55 = Instance.new("TextLabel")

					local function _56()
						_55.Text = waiting_text()
					end

					rivet_follow(_55, _56, rivet_shows[2], rivet_shows[6], rivet_shows[10])
					_55.Position = UDim2.new(0, 12, 0, 8)
					_55.Size = UDim2.new(1, -24, 0, 26)
					_55.BackgroundTransparency = 1
					_55.TextColor3 = LIGHT
					_55.TextScaled = true
					_55.Font = Enum.Font.BuilderSansBold
					_55.Parent = frame________
				end

				local frame_________ = Instance.new("Frame")
				frame_________.Position = UDim2.new(0, 12, 0, 40)
				frame_________.Size = UDim2.new(1, -24, 0, 44)
				frame_________.BackgroundTransparency = 1

				do
					do
						local _57 = Instance.new("UIListLayout")
						_57.FillDirection = Enum.FillDirection.Horizontal
						_57.Padding = UDim.new(0, 6)
						_57.Parent = frame_________
					end

					weapon_button(0, 1).Parent = frame_________
					weapon_button(1, 2).Parent = frame_________
					weapon_button(2, 3).Parent = frame_________
					weapon_button(3, 4).Parent = frame_________
				end

				frame_________.Parent = frame________

				do
					local _58 = Instance.new("TextLabel")

					local function _59()
						_58.Text = Weapon_told(Warrior.record.pick)
					end

					rivet_follow(_58, _59, rivet_shows[15])
					_58.Position = UDim2.new(0, 12, 0, 90)
					_58.Size = UDim2.new(1, -24, 0, 22)
					_58.BackgroundTransparency = 1
					_58.TextColor3 = DIM
					_58.TextScaled = true
					_58.Font = Enum.Font.BuilderSans
					_58.Parent = frame________
				end
			end

			frame________.Parent = screengui
			local frame__________ = Instance.new("Frame")
			frame__________.AnchorPoint = Vector2.new(0.5, 0.5)
			frame__________.Position = UDim2.new(0.5, 0, 0.5, 0)
			frame__________.Size = UDim2.new(0, 460, 0, 360)
			frame__________.BackgroundColor3 = PANEL
			frame__________.BackgroundTransparency = 0.15

			local function _60()
				frame__________.Visible = board_open or battle.stage == 2
			end

			rivet_follow(frame__________, _60, rivet_shows[2], rivet_shows[5], rivet_shows[10])

			do
				do
					local _61 = Instance.new("UICorner")
					_61.CornerRadius = UDim.new(0, 10)
					_61.Parent = frame__________
				end

				do
					local _62 = Instance.new("UIPadding")
					_62.PaddingTop = UDim.new(0, 10)
					_62.PaddingLeft = UDim.new(0, 14)
					_62.PaddingRight = UDim.new(0, 14)
					_62.Parent = frame__________
				end

				local frame___________ = Instance.new("Frame")
				frame___________.Size = UDim2.new(1, 0, 1, 0)
				frame___________.BackgroundTransparency = 1

				do
					do
						local _63 = Instance.new("UIListLayout")
						_63.Padding = UDim.new(0, 2)
						_63.Parent = frame___________
					end

					do
						local _64 = Instance.new("TextLabel")
						_64.Text = "Takedowns / falls"
						_64.Size = UDim2.new(1, 0, 0, 26)
						_64.BackgroundTransparency = 1
						_64.TextColor3 = GOLD
						_64.TextScaled = true
						_64.Font = Enum.Font.BuilderSansBold
						_64.Parent = frame___________
					end

					@native local function _65()
						local function _66(row: {any}, _67)
							local _68 = board_row(row)
							_68.Parent = frame___________
							rivet_made(_67, _68)
						end

						for _, row: {any} in board do
							rivet_row(row, _66)
						end
					end

					rivet_rows(frame___________, _65, true, "flat", rivet_shows[4])
				end

				frame___________.Parent = frame__________
			end

			frame__________.Parent = screengui

			do
				local _69 = Instance.new("TextLabel")
				_69.AutoLocalize = false
				_69.RichText = true

				local function _70()
					_69.Text = note
				end

				rivet_follow(_69, _70, rivet_shows[1])
				_69.AnchorPoint = Vector2.new(0.5, 0.5)
				_69.Position = UDim2.new(0.5, 0, 0.3, 0)
				_69.Size = UDim2.new(0, 520, 0, 40)
				_69.BackgroundTransparency = 1
				_69.TextColor3 = GOLD
				_69.TextStrokeTransparency = 0.3
				_69.TextScaled = true
				_69.Font = Enum.Font.BuilderSansBold

				local function _71()
					_69.Visible = note ~= ""
				end

				rivet_follow(_69, _71, rivet_shows[1])
				_69.Parent = screengui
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
			local _72 = buffer.create(1)
			buffer.writeu8(_72, 0, 0)
			remote_choose:FireServer(_72)
		end, true))

		input_Controls_actions.greataxe.Pressed:Connect(rivet_thread("`on` at screen.rivet:420", function()
			local _73 = buffer.create(1)
			buffer.writeu8(_73, 0, 1)
			remote_choose:FireServer(_73)
		end, true))

		input_Controls_actions.spear.Pressed:Connect(rivet_thread("`on` at screen.rivet:424", function()
			local _74 = buffer.create(1)
			buffer.writeu8(_74, 0, 2)
			remote_choose:FireServer(_74)
		end, true))

		input_Controls_actions.daggers.Pressed:Connect(rivet_thread("`on` at screen.rivet:428", function()
			local _75 = buffer.create(1)
			buffer.writeu8(_75, 0, 3)
			remote_choose:FireServer(_75)
		end, true))
	end

	_32()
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
