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
	local map, files, shift = "1 0 1737 2373 1748 0 1750 3075 1762 45 1763 59 1764 72 1765 86 1767 100 1768 107 1769 108 1770 107 1771 109 1772 107 1773 110 1774 107 1775 111 1776 107 1777 100 1780 116 1781 117 1782 116 1783 118 1784 116 1785 119 1786 116 1787 120 1788 116 1789 100 1791 193 1792 194 1793 195 1794 194 1796 200 1797 201 1798 200 1800 205 1801 206 1802 205 1804 296 1805 297 1806 296 1808 301 1809 302 1810 301 1812 306 1813 307 1814 308 1815 307 1817 320 1818 321 1819 322 1820 323 1822 325 1823 326 1824 328 1825 326 1827 338 1828 339 1831 341 1834 343 1835 344 1836 343 1837 346 1838 343 1839 347 1840 343 1841 339 1843 352 1844 353 1845 354 1848 357 1849 358 1850 357 1851 359 1854 354 1856 522 1857 523 1858 524 1859 525 1860 526 1861 527 1862 528 1863 529 1864 530 1865 531 1866 532 1867 533 1868 534 1870 536 1871 537 1872 538 1873 537 1874 539 1875 537 1876 536 1878 543 1879 544 1880 545 1881 544 1882 546 1883 544 1884 543 1886 918 1887 919 1888 918 1890 983 1891 984 1892 983 1894 987 1895 988 1896 987 1898 1847 1899 1848 1902 1852 1903 1860 1904 1863 1905 1864 1907 1867 1908 1868 1909 1869 1910 1870 1914 1874 1915 1875 1918 1878 1919 1879 1920 1880 1921 1881 1922 1882 1923 1883 1924 1884 1925 1885 1926 1886 1927 1887 1928 1888 1929 1889 1930 1879 1931 1878 1933 1893 1934 1894 1935 1895 1936 1896 1937 1897 1938 1898 1939 1899 1940 1900 1941 1901 1942 1902 1943 1894 1944 1893 1946 1907 1947 1908 1948 1910 1951 1911 1952 1912 1953 1913 1954 1915 1957 1916 1960 1919 1963 1922 1966 1924 1967 1922 1969 1934 1970 1935 1973 1936 1976 1939 1977 1940 1978 1942 1981 1953 1982 1954 1983 1956 1986 1957 1989 1958 1992 1961 1995 1964 1998 1967 1999 1968 2003 1971 2004 1972 2005 1971 2007 1976 2011 1977 2013 1978 2014 1979 2015 1980 2016 1981 2017 1982 2018 1983 2019 1984 2020 1985 2021 1977 2024 1988 2026 1989 2027 1990 2028 1991 2029 1992 2030 1993 2031 1994 2032 1995 2033 1996 2034 1988 2038 1976 2041 2000 2042 2001 2045 2002 2055 2003 2059 2007 2060 2003 2062 2010 2063 2011 2064 2012 2070 2014 2071 2015 2074 2018 2075 2019 2077 2021 2078 2023 2088 2024 2090 2027 2100 2028 2104 2034 2105 2035 2108 2036 2109 2035 2110 2037 2111 2035 2112 2038 2113 2035 2114 2039 2115 2035 2116 2040 2117 2035 2118 2041 2119 2035 2121 2044 2122 2045 2123 2046 2124 2047 2125 2048 2127 2050 2128 2051 2130 2052 2131 2053 2132 2054 2133 2055 2134 2056 2135 2057 2136 2058 2137 2051 2141 2044 2143 2062 2144 2063 2149 2068 2150 2069 2152 2071 2153 2072 2157 2073 2160 2075 2166 2077 2167 2078 2170 2081 2171 2082 2172 2083 2173 2084 2174 2085 2176 2088 2177 2089 2180 2090 2181 2091 2185 2095 2189 2099 2195 2100 2198 2103 2204 2104 2205 2105 2207 2107 2208 2108 2212 2112 2218 2113 2223 2068 2227 2121 2228 2123 2231 2124 2237 2125 2238 2126 2239 2127 2240 2128 2241 2129 2242 2130 2246 2122 2253 2135 2254 2136 2274 2137 2277 2135 2279 2140 2280 2141 2281 2142 2282 2141 2284 2145 2285 2146 2286 2148 2289 2149 2290 2148 2291 2150 2292 2148 2293 2151 2294 2148 2295 2152 2296 2148 2297 2153 2298 2148 2299 2146 2301 2158 2302 2159 2303 2160 2304 2161 2305 2162 2306 2163 2307 2164 2308 2163 2310 2167 2311 2168 2313 2171 2314 2172 2315 2173 2324 2174 2325 2175 2326 2176 2328 2177 2329 2179 2331 2180 2332 2181 2333 2182 2334 2183 2335 2184 2336 2185 2337 2186 2338 2187 2339 2188 2340 2190 2341 2191 2342 2192 2343 2193 2345 2194 2346 2197 2349 2198 2350 2199 2354 2203 2356 2204 2358 2206 2359 2207 2360 2208 2361 2209 2374 2210 2375 2211 2376 2212 2377 2213 2379 2215 2380 2217 2381 2218 2382 2219 2385 2222 2386 2223 2387 2224 2390 2227 2391 2228 2393 2229 2395 2231 2399 2232 2412 2233 2413 2234 2415 2236 2417 2237 2418 2238 2420 2239 2421 2242 2422 2243 2424 2245 2425 2246 2429 2251 2431 2253 2432 2254 2435 2255 2436 2256 2437 2257 2441 2261 2442 2262 2444 2264 2445 2265 2446 2266 2447 2268 2450 2269 2451 2270 2457 2276 2458 2279 2464 2280 2465 2281 2467 2283 2468 2284 2474 2285 2475 2286 2476 2287 2477 2288 2479 2290 2480 2291 2483 2294 2486 2297 2489 2298 2490 2299 2499 2304 2500 2305 2502 2307 2503 2308 2505 2309 2506 2310 2508 2312 2509 2313 2510 2314 2516 2307 2517 2367 2528 2368 2539 2369 2550 2925 2551 2926 2552 2925 2554 2935 2555 2936 2556 2937 2557 2938 2560 2939 2563 2942 2566 2939 2568 2947 2569 2948 2570 2949 2573 2948 2575 2994 2577 2996 2578 2997 2579 2996 2581 3000 2582 3001 2583 3000 2585 3004 2586 3005 2589 3006 2590 3005 2591 3007 2592 3005 2593 3008 2600 3005 2601 3004 2603 3012 2604 3013 2607 3014 2608 3013 2609 3016 2610 3013 2611 3017 2614 3013 2616 3025 2617 3026 2618 3027 2619 3028 2620 3029 2622 3030 2623 3031 2626 3032 2631 3033 2632 3034 2633 3035 2634 3036 2635 3037 2636 3038 2637 3039 2638 3031 2642 3026 2643 3031 2645 3044 2646 3045 2647 3046 2648 3047 2649 3048 2650 3049 2651 3050 2653 3051 2654 3052 2660 3054 2662 3055 2668 3056 2670 3057 2671 3058 2678 3054 2680 3061 2683 3062 2689 3063 2690 3064 2691 3065 2692 3066 2693 3067 2694 3068 2695 3061 2699 3045 2700 3061 2702 3073 2703 3074 2704 3075 2705 3076 2707 3077 2717 3078 2726 3079 2727 3080 2729 3081 2730 3082 2737 3085 2738 3086 2743 3089 2744 3086 2746 3092 2747 3093 2752 3094 2754 3095 2755 3096 2756 3097 2757 3098 2758 3099 2759 3100 2760 3101 2761 3094 2764 3104 2766 3105 2767 3106 2768 3107 2769 3108 2770 3109 2771 3110 2772 3111 2773 3104 2776 3114 2778 3115 2779 3116 2780 3117 2781 3118 2782 3119 2783 3120 2784 3121 2785 3114 2789 3093 2790 3114 2792 3126 2793 3127 2794 3128 2798 3138 2812 3132 2814 3133 2815 3134 2821 3136 2827 3137 2828 3138 2842 3139 2843 3140 2844 3141 2845 3142 2846 3143 2847 3144 2848 3145 2849 3146 2851 3147 2852 3148 2859 3137 2860 3151 2861 3152 2862 3153 2863 3154 2864 3155 2866 3156 2872 3157 2873 3158 2874 3159 2877 3151 2879 3162 2882 3163 2893 3164 2894 3165 2895 3166 2896 3167 2898 3168 2909 3169 2910 3170 2911 3171 2912 3162 2915 3175 2916 3176 2917 3177 2918 3178 2919 3179 2921 3180 2922 3181 2928 3183 2930 3184 2932 3185 2933 3186 2934 3187 2935 3188 2936 3189 2937 3190 2938 3191 2939 3192 2940 3184 2953 3175 2954 3198 2955 3199 2956 3200 2958 3201 2964 3202 2965 3203 2975 3204 2981 3206 2984 3207 2989 3208 2990 3209 2991 3210 2992 3211 2993 3212 2994 3213 2995 3214 2996 3215 2997 3206 3000 3218 3002 3219 3003 3220 3004 3221 3005 3222 3006 3223 3007 3224 3008 3225 3009 3226 3011 3227 3016 3218 3019 3230 3020 3231 3021 3232 3022 3233 3023 3234 3025 3235 3026 3236 3033 3230 3036 3198 3037 3241 3038 3242 3039 3243 3040 3244 3041 3245 3042 3246 3044 3247 3050 3248 3051 3249 3057 3251 3060 3252 3065 3253 3066 3254 3067 3255 3068 3256 3069 3257 3070 3258 3071 3251 3074 3261 3075 3262 3076 3263 3077 3264 3079 3265 3080 3266 3087 3267 3088 3268 3089 3269 3090 3270 3093 3261 3095 3273 3098 3274 3103 3275 3104 3276 3105 3277 3106 3278 3107 3279 3108 3280 3109 3273 3113 3241 3114 3285 3115 3286 3116 3287 3117 3288 3118 3289 3119 3290 3121 3291 3127 3292 3128 3293 3134 3294 3142 3296 3147 3297 3153 3299 3155 3300 3156 3301 3157 3302 3158 3303 3159 3304 3160 3305 3161 3299 3164 3308 3166 3309 3179 3296 3182 3285 3184 3314 3189 3315 3194 3316 3195 3317 3196 3318 3197 3319 3198 3320 3199 3321 3200 3322 3201 3323 3203 3324 3208 3314 3212 3136 3214 3328 3215 3329 3216 3330 3219 3333 3222 3336 3223 3337 3224 3338 3227 3341 3230 3344 3231 3345 3232 3346 3235 3349 3236 3350 3239 3353 3240 3354 3246 3356 3247 3357 3250 3360 3251 3361 3252 3362 3253 3363 3254 3364 3257 3367 3258 3368 3262 3371 3263 3372 3268 3375 3269 3376 3274 3379 3275 3380 3280 3383 3281 3384 3290 0", {"moves.rivet", 0, "look.rivet", 516, "field.rivet", 548, "fighters.rivet", 850, "combat.rivet", 1117, "bots.rivet", 1454, "rivet/prelude.rivet", 1780, "draw.rivet", 1802, "rivet/note.rivet", 2303, "battle.rivet", 2317, "rivet/time.rivet", 2923, "screen.rivet", 2955, "main.rivet", 3386}, debug.info(1, "l") - 16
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
	rivet_set(), -- Warrior.hp
	rivet_set(), -- Warrior.pick
	rivet_set(), -- Warrior.side
	rivet_set(), -- Warrior.stamina
	rivet_set(), -- Warrior.wire
	false,
	false,
	rivet_set(), -- UserInputService.PreferredInput
	rivet_set(), -- the clock
}

game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function() rivet_show(rivet_shows[22]) end)
game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[23]) rivet_clock = nil if not ok then error(message, 0) end end)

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
}, rivet_shows[14], rivet_shows[15], rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[19])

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

local function bar(value: number, most: number, color: Color3, y: number, label: string, value_get, value_sets, label_get, label_sets)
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

		local function _18()
			local value: number = if value_get then value_get() else value
			frame__.Size = UDim2.new(math.clamp(value / most, 0, 1), 0, 1, 0)
		end

		rivet_follow_given(frame__, _18, value_sets)
		frame__.BackgroundColor3 = color

		do
			do
				local _19 = Instance.new("UICorner")
				_19.CornerRadius = UDim.new(0, 6)
				_19.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _20 = Instance.new("TextLabel")

			local function _21()
				local label: string = if label_get then label_get() else label
				_20.Text = label
			end

			rivet_follow_given(_20, _21, label_sets)
			_20.Size = UDim2.new(1, 0, 1, 0)
			_20.BackgroundTransparency = 1
			_20.TextColor3 = LIGHT
			_20.TextStrokeTransparency = 0.5
			_20.TextScaled = true
			_20.Font = Enum.Font.BuilderSansBold
			_20.Parent = frame_
		end
	end

	return frame_
end

local function weapon_button(weapon: number, n: number)
	local button = Instance.new("TextButton")
	button.Text = `{n}  {rivet_show_Weapon(weapon)}`
	button.Size = UDim2.new(0, 150, 0, 44)

	local function _22()
		if Warrior.record.pick == weapon then
			button.BackgroundColor3 = GOLD
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _22, rivet_shows[16])

	local function _23()
		if Warrior.record.pick == weapon then
			button.TextColor3 = PANEL
		else
			button.TextColor3 = LIGHT
		end
	end

	rivet_follow(button, _23, rivet_shows[16])
	button.TextScaled = true
	button.Font = Enum.Font.BuilderSansBold

	do
		do
			local _24 = Instance.new("UICorner")
			_24.CornerRadius = UDim.new(0, 8)
			_24.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:130", function()
		local _25 = buffer.create(1)
		buffer.writeu8(_25, 0, weapon)
		remote_choose:FireServer(_25)
	end, true))

	return button
end

local function board_row(row: {any})
	local frame___ = Instance.new("Frame")
	frame___.Size = UDim2.new(1, 0, 0, 28)
	frame___.BackgroundTransparency = 1

	do
		do
			local _26 = Instance.new("TextLabel")
			_26.Text = row.name
			_26.Size = UDim2.new(0.45, 0, 1, 0)
			_26.BackgroundTransparency = 1
			_26.TextColor3 = side_color(row.side)
			_26.TextScaled = true
			_26.Font = Enum.Font.BuilderSansBold
			_26.TextXAlignment = Enum.TextXAlignment.Left
			_26.Parent = frame___
		end

		do
			local _27 = Instance.new("TextLabel")
			_27.Text = rivet_show_Weapon(row.weapon)
			_27.Position = UDim2.new(0.45, 0, 0, 0)
			_27.Size = UDim2.new(0.25, 0, 1, 0)
			_27.BackgroundTransparency = 1
			_27.TextColor3 = DIM
			_27.TextScaled = true
			_27.Font = Enum.Font.BuilderSans
			_27.Parent = frame___
		end

		do
			local _28 = Instance.new("TextLabel")
			_28.Text = `{row.takedowns} / {row.falls}`
			_28.Position = UDim2.new(0.7, 0, 0, 0)
			_28.Size = UDim2.new(0.3, 0, 1, 0)
			_28.BackgroundTransparency = 1
			_28.TextColor3 = LIGHT
			_28.TextScaled = true
			_28.Font = Enum.Font.BuilderSans
			_28.Parent = frame___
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
	local _29 = rivet_ticks[1]
	local _30, _31 = _29[1], _29[2]

	for _32 = #_30, 1, -1 do
		local _33 = top_text()

		if _33 ~= _31[_32] then
			_31[_32] = _33
			_30[_32].Text = _33
		end
	end
end)

do
	local function _34()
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
			local _35 = rivet_tick(rivet_ticks[1], textlabel, nil)

			local function _36()
				local _37
				_37 = top_text()
				local _38 = _35[1]

				if _38 ~= nil and _37 ~= rivet_ticks[1][2][_38] then
					rivet_ticks[1][2][_38] = _37
					textlabel.Text = _37
				end
			end

			rivet_follow(textlabel, _36, rivet_shows[2], rivet_shows[9], rivet_shows[10], rivet_shows[13])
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
					local _39 = Instance.new("UICorner")
					_39.CornerRadius = UDim.new(0, 8)
					_39.Parent = textlabel
				end
			end

			textlabel.Parent = screengui
			local frame____ = Instance.new("Frame")
			frame____.AnchorPoint = Vector2.new(0.5, 0)
			frame____.Position = UDim2.new(0.5, 0, 0, 46)
			frame____.Size = UDim2.new(0, 420, 0, 28)
			frame____.BackgroundTransparency = 1

			local function _40()
				frame____.Visible = battle.stage ~= 0
			end

			rivet_follow(frame____, _40, rivet_shows[2], rivet_shows[10])

			do
				side_count(0, 0).Parent = frame____
				side_count(1, 0.5).Parent = frame____
			end

			frame____.Parent = screengui

			do
				local _41 = Instance.new("TextLabel")

				local function _42()
					local side: number? = Warrior.record.side

					if side ~= nil then
						_41.Text = "You fight for the " .. side_name(side)
					else
						_41.Text = ""
					end
				end

				rivet_follow(_41, _42, rivet_shows[17])
				_41.AnchorPoint = Vector2.new(0.5, 0)
				_41.Position = UDim2.new(0.5, 0, 0, 78)
				_41.Size = UDim2.new(0, 300, 0, 22)
				_41.BackgroundTransparency = 1

				local function _43()
					local side: number? = Warrior.record.side

					if side ~= nil then
						_41.TextColor3 = side_color(side)
					else
						_41.TextColor3 = LIGHT
					end
				end

				rivet_follow(_41, _43, rivet_shows[17])
				_41.TextStrokeTransparency = 0.5
				_41.TextScaled = true
				_41.Font = Enum.Font.BuilderSans
				_41.Parent = screengui
			end

			local frame_____ = Instance.new("Frame")
			frame_____.AnchorPoint = Vector2.new(1, 0)
			frame_____.Position = UDim2.new(1, -10, 0, 10)
			frame_____.Size = UDim2.new(0, 320, 0, 150)
			frame_____.BackgroundTransparency = 1

			do
				do
					local _44 = Instance.new("UIListLayout")
					_44.Padding = UDim.new(0, 2)
					_44.Parent = frame_____
				end

				@native local function _45()
					local function _46(line: string, _47)
						do
							local _48 = Instance.new("TextLabel")
							_48.Text = line
							_48.Size = UDim2.new(1, 0, 0, 24)
							_48.BackgroundColor3 = PANEL
							_48.BackgroundTransparency = 0.45
							_48.TextColor3 = LIGHT
							_48.TextScaled = true
							_48.Font = Enum.Font.BuilderSans
							_48.TextXAlignment = Enum.TextXAlignment.Right
							_48.Parent = frame_____
							rivet_made(_47, _48)
						end
					end

					for _, line: string in feed do
						rivet_row(line, _46)
					end
				end

				rivet_rows(frame_____, _45, true, "deep", rivet_shows[3])
			end

			frame_____.Parent = screengui
			local frame______ = Instance.new("Frame")
			frame______.Size = UDim2.new(1, 0, 1, 0)
			frame______.BackgroundTransparency = 1

			local function _49()
				frame______.Visible = fighting_()
			end

			rivet_follow(frame______, _49, rivet_shows[19])

			do
				local function _50()
					return Warrior.record.hp
				end

				local function _51()
					return `{Warrior.record.hp}`
				end

				bar(_50(), 100, HURT, -64, _51(), _50, { rivet_shows[15] }, _51, { rivet_shows[15] }).Parent = frame______

				local function _52()
					return Warrior.record.stamina
				end

				bar(_52(), 100, STAMINA_GREEN, -42, "stamina", _52, { rivet_shows[18] }).Parent = frame______

				do
					local _53 = Instance.new("TextLabel")

					local function _54()
						_53.Text = `{rivet_show_Weapon(Warrior.record.pick)}  ·  combo {Warrior.record.combo} of {#Weapon_set(Warrior.record.pick).lights}`
					end

					rivet_follow(_53, _54, rivet_shows[14], rivet_shows[16])
					_53.AnchorPoint = Vector2.new(0.5, 1)
					_53.Position = UDim2.new(0.5, 0, 1, -86)
					_53.Size = UDim2.new(0, 320, 0, 22)
					_53.BackgroundTransparency = 1
					_53.TextColor3 = LIGHT
					_53.TextStrokeTransparency = 0.4
					_53.TextScaled = true
					_53.Font = Enum.Font.BuilderSansBold
					_53.Parent = frame______
				end

				do
					local _55 = Instance.new("TextLabel")
					_55.Text = "Click: strike   E: heavy   Right click: block   Q: dodge"
					_55.AnchorPoint = Vector2.new(0.5, 1)
					_55.Position = UDim2.new(0.5, 0, 1, -16)
					_55.Size = UDim2.new(0, 420, 0, 18)
					_55.BackgroundTransparency = 1
					_55.TextColor3 = DIM
					_55.TextScaled = true
					_55.Font = Enum.Font.BuilderSans

					local function _56()
						_55.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
					end

					rivet_follow(_55, _56, rivet_shows[22])
					_55.Parent = frame______
				end

				local frame_______ = Instance.new("Frame")
				frame_______.AnchorPoint = Vector2.new(0.5, 0.5)
				frame_______.Position = UDim2.new(0.5, 0, 0.5, 0)
				frame_______.Size = UDim2.new(0, 6, 0, 6)
				frame_______.BackgroundColor3 = LIGHT

				do
					do
						local _57 = Instance.new("UICorner")
						_57.CornerRadius = UDim.new(1, 0)
						_57.Parent = frame_______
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

			local function _58()
				frame________.Visible = not fighting_()
			end

			rivet_follow(frame________, _58, rivet_shows[19])

			do
				do
					local _59 = Instance.new("UICorner")
					_59.CornerRadius = UDim.new(0, 10)
					_59.Parent = frame________
				end

				do
					local _60 = Instance.new("TextLabel")

					local function _61()
						_60.Text = waiting_text()
					end

					rivet_follow(_60, _61, rivet_shows[2], rivet_shows[6], rivet_shows[10])
					_60.Position = UDim2.new(0, 12, 0, 8)
					_60.Size = UDim2.new(1, -24, 0, 26)
					_60.BackgroundTransparency = 1
					_60.TextColor3 = LIGHT
					_60.TextScaled = true
					_60.Font = Enum.Font.BuilderSansBold
					_60.Parent = frame________
				end

				local frame_________ = Instance.new("Frame")
				frame_________.Position = UDim2.new(0, 12, 0, 40)
				frame_________.Size = UDim2.new(1, -24, 0, 44)
				frame_________.BackgroundTransparency = 1

				do
					do
						local _62 = Instance.new("UIListLayout")
						_62.FillDirection = Enum.FillDirection.Horizontal
						_62.Padding = UDim.new(0, 6)
						_62.Parent = frame_________
					end

					weapon_button(0, 1).Parent = frame_________
					weapon_button(1, 2).Parent = frame_________
					weapon_button(2, 3).Parent = frame_________
					weapon_button(3, 4).Parent = frame_________
				end

				frame_________.Parent = frame________

				do
					local _63 = Instance.new("TextLabel")

					local function _64()
						_63.Text = Weapon_told(Warrior.record.pick)
					end

					rivet_follow(_63, _64, rivet_shows[16])
					_63.Position = UDim2.new(0, 12, 0, 90)
					_63.Size = UDim2.new(1, -24, 0, 22)
					_63.BackgroundTransparency = 1
					_63.TextColor3 = DIM
					_63.TextScaled = true
					_63.Font = Enum.Font.BuilderSans
					_63.Parent = frame________
				end
			end

			frame________.Parent = screengui
			local frame__________ = Instance.new("Frame")
			frame__________.AnchorPoint = Vector2.new(0.5, 0.5)
			frame__________.Position = UDim2.new(0.5, 0, 0.5, 0)
			frame__________.Size = UDim2.new(0, 460, 0, 360)
			frame__________.BackgroundColor3 = PANEL
			frame__________.BackgroundTransparency = 0.15

			local function _65()
				frame__________.Visible = board_open or battle.stage == 2
			end

			rivet_follow(frame__________, _65, rivet_shows[2], rivet_shows[5], rivet_shows[10])

			do
				do
					local _66 = Instance.new("UICorner")
					_66.CornerRadius = UDim.new(0, 10)
					_66.Parent = frame__________
				end

				do
					local _67 = Instance.new("UIPadding")
					_67.PaddingTop = UDim.new(0, 10)
					_67.PaddingLeft = UDim.new(0, 14)
					_67.PaddingRight = UDim.new(0, 14)
					_67.Parent = frame__________
				end

				local frame___________ = Instance.new("Frame")
				frame___________.Size = UDim2.new(1, 0, 1, 0)
				frame___________.BackgroundTransparency = 1

				do
					do
						local _68 = Instance.new("UIListLayout")
						_68.Padding = UDim.new(0, 2)
						_68.Parent = frame___________
					end

					do
						local _69 = Instance.new("TextLabel")
						_69.Text = "Takedowns / falls"
						_69.Size = UDim2.new(1, 0, 0, 26)
						_69.BackgroundTransparency = 1
						_69.TextColor3 = GOLD
						_69.TextScaled = true
						_69.Font = Enum.Font.BuilderSansBold
						_69.Parent = frame___________
					end

					@native local function _70()
						local function _71(row: {any}, _72)
							local _73 = board_row(row)
							_73.Parent = frame___________
							rivet_made(_72, _73)
						end

						for _, row: {any} in board do
							rivet_row(row, _71)
						end
					end

					rivet_rows(frame___________, _70, true, "flat", rivet_shows[4])
				end

				frame___________.Parent = frame__________
			end

			frame__________.Parent = screengui

			do
				local _74 = Instance.new("TextLabel")
				_74.AutoLocalize = false
				_74.RichText = true

				local function _75()
					_74.Text = note
				end

				rivet_follow(_74, _75, rivet_shows[1])
				_74.AnchorPoint = Vector2.new(0.5, 0.5)
				_74.Position = UDim2.new(0.5, 0, 0.3, 0)
				_74.Size = UDim2.new(0, 520, 0, 40)
				_74.BackgroundTransparency = 1
				_74.TextColor3 = GOLD
				_74.TextStrokeTransparency = 0.3
				_74.TextScaled = true
				_74.Font = Enum.Font.BuilderSansBold

				local function _76()
					_74.Visible = note ~= ""
				end

				rivet_follow(_74, _76, rivet_shows[1])
				_74.Parent = screengui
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
			local _77 = buffer.create(1)
			buffer.writeu8(_77, 0, 0)
			remote_choose:FireServer(_77)
		end, true))

		input_Controls_actions.greataxe.Pressed:Connect(rivet_thread("`on` at screen.rivet:420", function()
			local _78 = buffer.create(1)
			buffer.writeu8(_78, 0, 1)
			remote_choose:FireServer(_78)
		end, true))

		input_Controls_actions.spear.Pressed:Connect(rivet_thread("`on` at screen.rivet:424", function()
			local _79 = buffer.create(1)
			buffer.writeu8(_79, 0, 2)
			remote_choose:FireServer(_79)
		end, true))

		input_Controls_actions.daggers.Pressed:Connect(rivet_thread("`on` at screen.rivet:428", function()
			local _80 = buffer.create(1)
			buffer.writeu8(_80, 0, 3)
			remote_choose:FireServer(_80)
		end, true))
	end

	_34()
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
