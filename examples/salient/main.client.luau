--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local rivet_thread

do
	local map, files, shift = "1 0 1837 3185 1859 0 1861 1972 1871 2575 1879 4009 1895 4020 1907 203 1908 210 1909 211 1910 210 1911 212 1912 210 1913 213 1914 210 1915 214 1916 210 1917 203 1919 220 1920 230 1921 220 1923 236 1924 245 1925 246 1926 245 1927 247 1928 245 1929 248 1930 245 1931 249 1932 245 1933 236 1936 255 1937 256 1938 255 1939 257 1940 255 1941 258 1942 255 1943 236 1946 267 1947 236 1949 330 1950 331 1951 332 1952 331 1954 538 1955 539 1956 540 1959 543 1970 540 1972 685 1973 694 1974 695 1975 696 1976 697 1977 698 1978 699 1979 700 1980 701 1982 703 1983 704 1984 705 1985 704 1986 706 1987 704 1988 703 1990 717 1991 718 1992 717 1994 736 1995 737 1996 738 1997 737 1998 739 1999 737 2000 740 2001 737 2002 741 2003 737 2004 742 2005 737 2006 736 2008 746 2009 747 2010 748 2011 747 2012 749 2013 747 2014 746 2016 765 2017 766 2018 765 2020 770 2021 771 2023 773 2024 774 2027 777 2028 778 2029 777 2031 782 2032 783 2033 784 2035 786 2036 787 2037 788 2038 790 2042 791 2046 795 2047 791 2049 798 2050 799 2061 798 2063 1098 2065 1100 2066 1101 2069 1102 2072 1105 2078 1106 2079 1107 2080 1108 2081 1109 2082 1110 2083 1109 2085 1114 2086 1115 2092 1116 2093 1115 2095 1341 2096 1342 2098 1344 2099 1345 2101 1346 2102 1347 2104 1349 2105 1350 2106 1351 2112 1344 2114 1404 2115 1405 2116 1406 2118 1408 2119 1409 2121 1411 2123 1413 2126 1416 2127 1417 2128 1418 2129 1419 2130 1418 2132 1423 2133 1424 2135 1426 2138 1427 2139 1428 2141 1430 2142 1431 2146 1435 2152 1436 2153 1435 2155 1646 2156 1647 2157 1648 2158 1649 2159 1650 2160 1651 2161 1652 2162 1653 2164 1655 2165 1656 2167 1657 2168 1658 2169 1659 2170 1660 2171 1661 2172 1662 2173 1663 2174 1664 2175 1665 2176 1657 2178 1668 2180 1669 2181 1670 2182 1671 2183 1672 2184 1673 2185 1674 2186 1675 2187 1676 2188 1668 2191 1679 2192 1656 2193 1682 2194 1656 2196 1685 2197 1687 2199 1688 2200 1689 2202 1691 2203 1692 2204 1693 2214 1694 2215 1695 2217 1696 2222 1697 2224 1699 2226 1696 2229 1703 2232 1704 2233 1705 2234 1706 2236 1708 2237 1709 2242 1713 2253 1715 2254 1716 2264 1717 2265 1718 2270 1686 2277 1723 2278 1724 2279 1726 2285 1728 2288 1729 2289 1730 2291 1732 2292 1733 2293 1734 2294 1735 2295 1736 2296 1737 2299 1740 2301 1742 2302 1743 2303 1744 2304 1745 2307 1748 2310 1749 2314 1753 2315 1754 2325 1755 2327 1756 2331 1759 2334 1763 2335 1764 2348 1766 2349 1767 2355 1768 2356 1769 2358 1771 2362 1814 2363 1820 2364 1821 2365 1820 2366 1822 2367 1820 2368 1823 2369 1820 2370 1814 2372 2250 2374 2252 2375 2253 2379 2252 2383 2490 2385 2492 2386 2494 2390 2493 2396 2505 2407 2506 2417 2507 2427 2508 2434 2509 2445 3032 2446 3033 2447 3034 2448 3035 2449 3036 2450 3037 2451 3038 2452 3039 2453 3040 2454 3041 2455 3042 2456 3043 2457 3044 2458 3047 2461 3050 2465 3051 2470 3052 2474 3050 2476 3056 2477 3057 2478 3058 2484 3060 2491 3061 2492 3062 2494 3064 2495 3065 2497 3067 2498 3068 2499 3069 2502 3072 2503 3073 2504 3074 2507 3077 2508 3078 2509 3079 2511 3081 2518 3087 2519 3088 2520 3089 2521 3090 2523 3092 2524 3093 2526 3094 2530 3092 2534 3097 2535 3098 2537 3099 2541 3097 2542 3104 2543 3105 2544 3106 2545 3107 2547 3109 2548 3110 2550 3112 2551 3113 2552 3114 2555 3117 2556 3114 2558 3120 2559 3121 2561 3123 2562 3124 2565 3127 2566 3128 2568 3130 2569 3131 2572 3134 2573 3135 2574 3136 2575 3137 2581 3138 2582 3139 2583 3140 2584 3141 2585 3142 2586 3143 2589 3146 2590 3147 2593 3394 2601 3777 2602 3778 2603 3777 2605 3787 2606 3788 2607 3789 2608 3790 2611 3791 2614 3794 2617 3791 2619 3799 2620 3800 2621 3801 2624 3800 2626 3825 2627 3826 2628 3827 2629 3828 2631 3831 2632 3832 2633 3831 2635 3836 2636 3837 2638 3839 2639 3840 2642 3843 2643 3840 2645 3847 2646 3848 2647 3847 2649 3851 2650 3852 2651 3853 2652 3854 2653 3855 2654 3856 2655 3857 2657 3858 2658 3859 2665 3852 2666 3859 2668 3863 2669 3864 2670 3865 2671 3866 2672 3867 2673 3868 2674 3869 2675 3870 2676 3871 2677 3864 2678 3863 2680 3875 2681 3876 2682 3877 2683 3878 2684 3879 2685 3880 2686 3881 2687 3882 2688 3883 2690 3884 2691 3885 2698 3876 2699 3885 2701 3891 2702 3892 2705 3893 2706 3894 2708 3896 2710 3897 2711 3898 2712 3899 2714 3900 2719 3901 2721 3902 2722 3903 2728 3905 2730 3906 2732 3907 2738 3908 2747 3909 2748 3905 2751 3912 2754 3897 2764 3916 2767 3892 2768 3916 2770 3921 2771 3922 2772 3924 2773 3925 2774 3926 2775 3927 2776 3928 2777 3929 2778 3930 2779 3931 2780 3932 2781 3924 2782 3922 2784 3936 2785 3937 2788 3938 2794 3939 2795 3940 2796 3941 2797 3942 2799 3944 2801 3945 2808 3948 2812 3949 2818 3952 2822 3953 2828 3956 2830 3957 2837 3938 2840 3937 2841 3938 2843 3964 2844 3965 2850 3966 2851 3965 2853 3969 2854 3970 2855 3971 2856 3970 2858 3974 2859 3975 2860 3976 2861 3975 2862 3977 2863 3975 2864 3978 2865 3975 2866 3979 2867 3975 2868 3974 2870 3983 2871 3984 2872 3985 2873 3984 2874 3986 2875 3984 2876 3987 2877 3984 2878 3983 2880 3991 2881 3992 2882 3993 2883 3992 2885 4031 2899 4043 2913 4056 2927 4065 2941 3997 2942 3998 2953 3999 2956 4000 2963 4001 2966 4002 2972 4003 2981 4004 2982 4001 2986 4000 2987 4008 2988 4015 2991 3999 2992 4018 2995 4019 2996 4020 2999 4018 3000 4023 3001 4024 3002 4025 3003 4026 3004 4027 3006 4028 3012 4029 3013 4030 3015 4031 3029 4032 3030 4033 3031 4030 3034 4036 3037 4023 3039 4039 3041 4040 3042 4041 3043 4042 3044 4043 3058 4044 3060 4045 3069 4046 3070 4047 3071 4039 3074 4050 3076 4051 3078 4052 3083 4053 3084 4054 3086 4055 3091 4056 3105 4057 3106 4058 3107 4059 3108 4050 3111 4062 3113 4063 3114 4064 3115 4065 3129 4066 3130 4062 3133 4069 3134 4070 3137 3998 3138 4070 3140 4074 3141 4075 3142 4077 3143 4078 3144 4079 3145 4080 3147 4081 3153 4082 3154 4083 3160 4085 3162 4086 3164 4087 3167 4089 3168 4090 3171 4093 3172 4094 3179 4098 3181 4099 3184 4101 3185 4102 3192 4106 3194 4107 3197 4109 3198 4110 3218 4111 3219 4112 3232 4077 3233 4112 3235 4118 3236 4119 3247 4118 3249 4122 3250 4123 3253 4124 3257 4125 3261 4131 3268 4123 3269 4131 3271 4137 3272 4138 3273 4139 3274 4140 3275 4141 3277 4142 3282 4144 3283 4145 3284 4146 3286 4147 3288 4149 3289 4150 3292 4138 3293 4150 3295 4155 3296 4156 3297 4157 3299 4159 3300 4160 3303 4163 3306 4164 3307 4163 3308 4165 3309 4163 3310 4166 3311 4163 3312 4160 3314 4170 3315 4171 3331 4172 3333 4174 3334 4175 3335 4176 3336 4177 3340 4181 3341 4177 3343 4184 3344 4185 3345 4187 3349 4188 3350 4189 3352 4190 3354 4192 3355 4193 3356 4194 3358 4196 3362 4187 3363 4196 3365 4203 3366 4204 3367 4206 3369 4207 3375 4208 3377 4209 3380 4211 3381 4212 3384 4215 3386 4217 3388 4218 3393 4221 3396 4222 3397 4223 3398 4224 3399 4225 3400 4226 3401 4227 3402 4228 3403 4222 3404 4231 3406 4232 3408 4234 3409 4235 3412 4221 3413 4239 3415 4241 3417 4242 3419 4243 3422 4249 3423 4250 3432 4255 3433 4256 3436 4258 3437 4259 3440 4262 3442 4263 3445 4265 3446 4266 3453 4270 3455 4271 3459 4273 3460 4274 3470 4278 3472 4280 3474 4281 3477 4283 3478 4284 3484 4206 3485 4284 3487 4290 3488 4291 3489 4292 3490 4293 3491 4294 3492 4295 3493 4296 3494 4297 3495 4298 3496 4299 3497 4300 3499 4301 3500 4302 3507 4291 3508 4302 3510 4307 3511 4308 3512 4310 3513 4311 3520 4313 3521 4314 3522 4315 3525 4318 3526 4319 3527 4320 3530 4323 3531 4324 3533 4326 3535 4327 3548 4330 3550 4331 3556 4334 3560 4335 3566 4338 3570 4339 3576 4342 3578 4343 3589 4346 3590 4347 3591 4310 3592 4347 3594 4351 3595 4352 3598 4353 3599 4352 3600 4354 3601 4352 3603 4355 3604 4352 3605 4351 3607 4359 3608 4360 3612 4361 3621 4362 3622 4363 3624 4364 3629 4365 3630 4366 3631 4367 3632 4368 3633 4369 3634 4360 3635 4359 3637 4373 3638 4374 3639 4375 3643 4378 3644 4379 3648 4382 3654 4383 3655 4384 3656 4385 3657 4386 3659 4388 3661 4389 3667 4392 3669 4393 3674 4396 3677 4382 3680 4401 3681 4402 3687 4403 3689 4405 3706 4406 3711 4507 3713 4508 3714 4509 3715 4510 3716 4511 3722 4512 3724 4514 3725 4515 3728 4518 3729 4519 3732 4522 3733 4523 3734 4524 3735 4525 3736 4526 3743 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rules.rivet", 177, "look.rivet", 681, "map.rivet", 719, "near.rivet", 1131, "ranks.rivet", 1263, "controls.rivet", 1307, "rivet/note.rivet", 1340, "trucks.rivet", 1354, "bases.rivet", 1796, "squads.rivet", 2133, "front.rivet", 2495, "wounds.rivet", 2642, "guns.rivet", 2828, "army.rivet", 3148, "spawns.rivet", 3385, "played.rivet", 3485, "rivet/time.rivet", 3775, "screen.rivet", 3807, "main.rivet", 4415}, debug.info(1, "l") - 12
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

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function rivet_entity(name: string, keys: { string }): any
	local e: any = { 0, 0, {}, {}, {}, name, keys }

	for _, k in keys do
		e[k] = {}
	end

	return e
end

local function rivet_remove(e: any, h: number)
	local s = h % 16777216
	local ids = e[5]

	if ids[s] ~= h then
		return
	end

	ids[s] = false
	e[2] -= 1
	local free = e[3]
	free[#free + 1] = s

	for _, k in e[7] do
		e[k][s] = nil
	end
end

local function rivet_has(e: any, h: number): boolean
	return e[5][h % 16777216] == h
end

local function rivet_slot(e: any, h: number, ...): number
	local s = h % 16777216

	if e[5][s] == h then
		return s
	end

	error(`this {e[6]} was removed`, 2)
end

local Streak = rivet_entity("Streak", {"part", "at", "speed", "fired", "flown"})
local Streak_part, Streak_at, Streak_speed, Streak_fired, Streak_flown = Streak.part, Streak.at, Streak.speed, Streak.fired, Streak.flown

local function rivet_add_Streak(v1, v2, v3, v4, v5)
	local free = Streak[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Streak[1] + 1
		Streak[1] = s
	end

	Streak[2] += 1
	local n = (Streak[4][s] or 0) + 1
	Streak[4][s] = n
	local h = s + n * 16777216
	Streak[5][s] = h
	Streak_part[s] = v1
	Streak_at[s] = v2
	Streak_speed[s] = v3
	Streak_fired[s] = v4
	Streak_flown[s] = v5
	return h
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

local function rivet_field(row: any, set: (any) -> (), field: string)
	local fields = row.fields

	if fields == nil then
		row.fields = { [field] = set }
	else
		local before = fields[field]

		fields[field] = if before == nil
			then set
			else function(item)
				before(item)
				set(item)
			end
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, fields: { [string]: boolean }?, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local rows = {}

	-- Each item's row, or false when the item has two.
	local by_item = {}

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
		-- One item's field changed: its row's properties that read it are
		-- set again, and the row stays. Anything else runs the whole list.
		if field ~= nil and fields ~= nil and fields[field] then
			local r = by_item[item]

			if r then
				r.item[field] = if flat then item[field] else rivet_copy(item[field], 1)
				local setters = r.fields
				local set = setters and setters[field]

				if set ~= nil then
					set(item)
				end

				return
			end
		end

		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		table.clear(by_item)

		local function keep(r, item)
			by_item[item] = if by_item[item] == nil then r else false
			table.insert(new, r)
		end

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and rivet_same(r.item, item) then
				taken[at] = true
				keep(r, item)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and rivet_same(r.item, item) then
					taken[i] = true
					keep(r, item)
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

			keep(r, item)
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
		table.clear(by_item)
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

local rivet_ticks = { { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} } }

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- near_trucks
	rivet_set(), -- squad_list
	rivet_set(), -- team
	rivet_set(), -- points
	rivet_set(), -- result
	rivet_set(), -- last_hit
	rivet_set(), -- hit_shown
	rivet_set(), -- hurt_from
	rivet_set(), -- hurt_shown
	rivet_set(), -- heading
	rivet_set(), -- standing
	rivet_set(), -- map_open
	rivet_set(), -- squads_open
	rivet_set(), -- Point.bar
	rivet_set(), -- Point.held
	false,
	false,
	false,
	rivet_set(), -- Soldier.bleeding
	rivet_set(), -- Soldier.doing
	rivet_set(), -- Soldier.doing_since
	rivet_set(), -- Soldier.health
	rivet_set(), -- Soldier.life
	rivet_set(), -- Soldier.ready
	rivet_set(), -- Soldier.role
	rivet_set(), -- Soldier.side
	rivet_set(), -- Soldier.truck
	rivet_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[29]) rivet_clock = nil if not ok then error(message, 0) end end)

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
local Outcome_Going = table.freeze({"Going"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_steer = rivet_remotes:WaitForChild("steer")
local remote_show_trucks = rivet_remotes:WaitForChild("show_trucks")
local remote_show_trucks_sure = rivet_remotes:WaitForChild("show_trucks!")
local remote_build_radio = rivet_remotes:WaitForChild("build_radio")
local remote_place_piece = rivet_remotes:WaitForChild("place_piece")
local remote_drop_crate = rivet_remotes:WaitForChild("drop_crate")
local remote_show_squads = rivet_remotes:WaitForChild("show_squads")
local remote_create_squad = rivet_remotes:WaitForChild("create_squad")
local remote_join_squad = rivet_remotes:WaitForChild("join_squad")
local remote_quit_squad = rivet_remotes:WaitForChild("quit_squad")
local remote_pick_role = rivet_remotes:WaitForChild("pick_role")
local remote_drop_rally = rivet_remotes:WaitForChild("drop_rally")
local remote_mark_map = rivet_remotes:WaitForChild("mark_map")
local remote_show_team = rivet_remotes:WaitForChild("show_team")
local remote_show_team_sure = rivet_remotes:WaitForChild("show_team!")
local remote_give_up = rivet_remotes:WaitForChild("give_up")
local remote_fire = rivet_remotes:WaitForChild("fire")
local remote_reload = rivet_remotes:WaitForChild("reload")
local remote_tracers = rivet_remotes:WaitForChild("tracers")
local remote_hit_mark = rivet_remotes:WaitForChild("hit_mark")
local remote_hurt_you = rivet_remotes:WaitForChild("hurt_you")
local remote_switch_side = rivet_remotes:WaitForChild("switch_side")
local remote_deploy = rivet_remotes:WaitForChild("deploy")
local remote_hold_back = rivet_remotes:WaitForChild("hold_back")
local remote_synced_points = rivet_remotes:WaitForChild("synced_points")
local remote_synced_north_tickets = rivet_remotes:WaitForChild("synced_north_tickets")
local remote_synced_south_tickets = rivet_remotes:WaitForChild("synced_south_tickets")
local remote_synced_ends = rivet_remotes:WaitForChild("synced_ends")
local remote_synced_result = rivet_remotes:WaitForChild("synced_result")
local remote_synced_next_wave = rivet_remotes:WaitForChild("synced_next_wave")
local remote_input_Act_work = rivet_remotes:WaitForChild("input Act.work")
local remote_input_Act_bandage = rivet_remotes:WaitForChild("input Act.bandage")
local remote_input_Act_ride = rivet_remotes:WaitForChild("input Act.ride")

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

local rivet_readuint, rivet_readint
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

	rivet_readuint, rivet_readint = readuint, readint

	@native function rivet_unpack.show_trucks(b, x)
		local len, at = buffer.len(b), 2
		local xn = 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local v5 = buffer.readu8(b, at)
				local v6 = CFrame.new(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9), buffer.readf32(b, at + 13), buffer.readf32(b, at + 17), buffer.readf32(b, at + 21), buffer.readf32(b, at + 25), buffer.readf32(b, at + 29), buffer.readf32(b, at + 33), buffer.readf32(b, at + 37), buffer.readf32(b, at + 41), buffer.readf32(b, at + 45))
				local v7 = buffer.readf64(b, at + 49)
				at += 57
				local v8
				v8, at = readint(b, at, len)
				local v9
				local t10 = buffer.readu8(b, at)
				at += 1

				if t10 == 1 then
					xn += 1
					local v11 = x[xn]
					v9 = v11
				end

				local n13
				n13, at = readuint(b, at, len)
				local v12 = table.create(n13)

				for i14 = 1, n13 do
					xn += 1
					local v15 = x[xn]
					v12[i14] = v15
				end

				v3 = {id = v4, side = v5, frame = v6, speed = v7, supply = v8, driver = v9, riders = v12}
			end

			a1[i2] = v3
		end

		return a1
	end

	function rivet_pack.place_piece(a1, a2, a3)
		local out, at = buffer.create(21), 0
		buffer.writeu8(out, at, a1)
		buffer.writef32(out, at + 1, a2.X)
		buffer.writef32(out, at + 5, a2.Y)
		buffer.writef32(out, at + 9, a2.Z)
		buffer.writef64(out, at + 13, a3)
		return out
	end

	@native function rivet_unpack.show_squads(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local n6
				n6, at = readuint(b, at, len)
				local v5 = buffer.readstring(b, at, n6)
				at += n6
				local n8
				n8, at = readuint(b, at, len)
				local v7 = buffer.readstring(b, at, n8)
				at += n8
				local n10
				n10, at = readuint(b, at, len)
				local v9 = table.create(n10)

				for i11 = 1, n10 do
					local n13
					n13, at = readuint(b, at, len)
					local v12 = buffer.readstring(b, at, n13)
					at += n13
					v9[i11] = v12
				end

				local n15
				n15, at = readuint(b, at, len)
				local v14 = table.create(n15)

				for i16 = 1, n15 do
					local v17 = buffer.readu8(b, at)
					v14[i16] = v17
					at += 1
				end

				v3 = {id = v4, name = v5, leader = v7, members = v9, roles = v14}
			end

			a1[i2] = v3
		end

		return a1
	end

	function rivet_pack.join_squad(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.pick_role(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	@native function rivet_unpack.show_team(b, x)
		local len, at = buffer.len(b), 2
		local a1

		do
			local n2
			n2, at = readuint(b, at, len)
			local v1 = table.create(n2)

			for i3 = 1, n2 do
				local v4

				do
					local n6
					n6, at = readuint(b, at, len)
					local v5 = buffer.readstring(b, at, n6)
					at += n6
					local v7 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
					local v8 = buffer.readu8(b, at + 12) == 1
					local v9 = buffer.readu8(b, at + 13) == 1
					v4 = {name = v5, at = v7, down = v8, leader = v9}
				end

				v1[i3] = v4
				at += 14
			end

			local v10
			local t11 = buffer.readu8(b, at)
			at += 1

			if t11 == 1 then
				local v12 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				v10 = v12
				at += 12
			end

			local v13
			local t14 = buffer.readu8(b, at)
			at += 1

			if t14 == 1 then
				local v15 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				v13 = v15
				at += 12
			end

			local n17
			n17, at = readuint(b, at, len)
			local v16 = table.create(n17)

			for i18 = 1, n17 do
				local v19

				do
					local v20
					v20, at = readint(b, at, len)
					local v21 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
					at += 12
					local v22
					v22, at = readint(b, at, len)
					local v23
					v23, at = readint(b, at, len)
					v19 = {id = v20, at = v21, supply = v22, threat = v23}
				end

				v16[i18] = v19
			end

			a1 = {mates = v1, mark = v10, rally = v13, bases = v16}
		end

		return a1
	end

	@native function rivet_unpack.tracers(b, x)
		local len, at = buffer.len(b), 0
		local n1 = len // 33
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				local v5 = vector.create(buffer.readf32(b, at + 12), buffer.readf32(b, at + 16), buffer.readf32(b, at + 20))
				local v6 = buffer.readf64(b, at + 24)
				local v7 = buffer.readu8(b, at + 32)
				v3 = {from = v4, speed = v5, fired = v6, side = v7}
			end

			a1[i2] = v3
			at += 33
		end

		return a1
	end

	function rivet_unpack.hit_mark(b, x)
		local at = 0
		local a1 = buffer.readu8(b, at)
		return a1
	end

	function rivet_pack.deploy(a1, a2)
		local at = 0
		buffer.writeu8(out, at, a1)
		at += 1
		at = int(at, a2)
		return taken(at)
	end

	@native function rivet_unpack.synced_points(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4
				v4, at = readint(b, at, len)
				local v5
				local t6 = buffer.readu8(b, at)
				at += 1

				if t6 == 1 then
					local v7 = buffer.readu8(b, at)
					v5 = v7
					at += 1
				end

				local v8 = buffer.readf64(b, at)
				v3 = {index = v4, held = v5, bar = v8}
			end

			a1[i2] = v3
			at += 8
		end

		return a1
	end

	function rivet_unpack.synced_north_tickets(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_south_tickets(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		return a1
	end

	function rivet_unpack.synced_result(b, x)
		local len, at = buffer.len(b), 0
		local c1 = buffer.readu8(b, at)
		at += 1
		local a1

		if c1 == 0 then
			a1 = Outcome_Going
		elseif c1 == 1 then
			local v2 = buffer.readu8(b, at)
			a1 = {"Won", v2}
			at += 1
		else
			a1 = {"Draw"}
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

local input_Act, input_Act_actions = rivet_input("Act", {
	{ "work", "Bool", { { KeyCode = Enum.KeyCode.F }, { KeyCode = Enum.KeyCode.ButtonY } }, "Work", "changes", remote_input_Act_work },
	{ "bandage", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonB } }, "Bandage", "changes", remote_input_Act_bandage },
	{ "ride", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Vehicle", "presses", remote_input_Act_ride },
})

local input_Hands, input_Hands_actions = rivet_input("Hands", {
	{ "fire", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Fire" },
	{ "reload", "Bool", { { KeyCode = Enum.KeyCode.R }, { KeyCode = Enum.KeyCode.ButtonX } }, "Reload" },
	{ "map", "Bool", { { KeyCode = Enum.KeyCode.M }, { KeyCode = Enum.KeyCode.DPadUp } }, "Map" },
	{ "squads", "Bool", { { KeyCode = Enum.KeyCode.Tab }, { KeyCode = Enum.KeyCode.DPadDown } }, "Squads" },
})

local input_Wheel, input_Wheel_actions = rivet_input("Wheel", {
	{ "drive", "Direction2D", { { Up = Enum.KeyCode.W, Left = Enum.KeyCode.A, Down = Enum.KeyCode.S, Right = Enum.KeyCode.D }, { KeyCode = Enum.KeyCode.Thumbstick1 } }, nil },
})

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

local Soldier = rivet_mine("Soldier", function()
	return {side = 0, role = 0, squad = 0, life = 0, health = 100, bleeding = false, bleeds_out = (rivet_clock or workspace:GetServerTimeNow()), bandages = 2, rounds = 0, magazines = 0, reloading = false, spawn = 0, radio = 0, ready = false, truck = 0, doing = 0, doing_since = (rivet_clock or workspace:GetServerTimeNow())}
end, {
	{"side", {cases = {"North", "South"}}, nil},
	{"role", {cases = {"Rifleman", "Medic", "Gunner", "Marksman", "Engineer", "Leader"}}, nil},
	{"squad", "int", nil},
	{"life", {cases = {"Waiting", "Alive", "Down"}}, nil},
	{"health", "int", nil},
	{"bleeding", "bool", nil},
	{"bleeds_out", "number", nil},
	{"bandages", "int", nil},
	{"rounds", "int", nil},
	{"magazines", "int", nil},
	{"reloading", "bool", nil},
	{"spawn", {cases = {"Main", "Rally", "Radio"}}, nil},
	{"radio", "int", nil},
	{"ready", "bool", nil},
	{"truck", "int", nil},
	{"doing", {cases = {"Nothing", "Reviving", "Bandaging", "Digging"}}, nil},
	{"doing_since", "number", nil},
}, rivet_shows[20], rivet_shows[21], rivet_shows[22], rivet_shows[23], rivet_shows[24], rivet_shows[25], rivet_shows[26], rivet_shows[27], rivet_shows[28])

local bridge_near

local function rivet_show_Kind(value: number)
	if value == 0 then
		return "Sandbags"
	elseif value == 1 then
		return "Wall"
	else
		return "Ammo"
	end
end

@native local function rivet_show_Side(value: number)
	if value == 0 then
		return "North"
	else
		return "South"
	end
end

local function rivet_show_Role(value: number)
	if value == 0 then
		return "Rifleman"
	elseif value == 1 then
		return "Medic"
	elseif value == 2 then
		return "Gunner"
	elseif value == 3 then
		return "Marksman"
	elseif value == 4 then
		return "Engineer"
	else
		return "Leader"
	end
end

function rivet_top.rivet_show_Gun(value: number)
	if value == 0 then
		return "Rifle"
	elseif value == 1 then
		return "Carbine"
	elseif value == 2 then
		return "Machinegun"
	else
		return "Marksman"
	end
end

local function Gun_spec(self: number)
	if self == 0 then
		return {speed = 2600, damage = 38, per_minute = 600, magazine = 30, spares = 6, reload = 2.4, auto = true}
	elseif self == 1 then
		return {speed = 2300, damage = 34, per_minute = 700, magazine = 30, spares = 4, reload = 2.2, auto = true}
	elseif self == 2 then
		return {speed = 2700, damage = 40, per_minute = 750, magazine = 100, spares = 2, reload = 6, auto = true}
	else
		return {speed = 3000, damage = 70, per_minute = 120, magazine = 10, spares = 5, reload = 3, auto = false}
	end
end

local function GunSpec_wait(self: {any})
	return 60 / self.per_minute
end

local function Role_gun(self: number)
	if self == 0 or self == 5 then
		return 0
	elseif self == 1 or self == 4 then
		return 1
	elseif self == 2 then
		return 2
	else
		return 3
	end
end

function rivet_top.Role_most(self: number)
	if self == 5 or self == 2 or self == 3 then
		return 1
	elseif self == 1 or self == 4 then
		return 2
	else
		return 8
	end
end

local function Role_builds(self: number)
	return self == 5 or self == 4
end

@native local function fly_round(at: vector, speed: vector, dt: number)
	local falling: vector = speed - Vector3.new(0, 196.2 * dt, 0)
	return at + falling * dt, falling
end

local function role_free(taken: {any}, role: number)
	if #taken >= 8 then
		return false
	end

	local _1 = {}
	local _2 = 0

	for _, r: number in taken do
		if r == role then
			_2 += 1
			_1[_2] = r
		end
	end

	return #_1 < rivet_top.Role_most(role)
end

local DIRT: Color3 = Color3.fromRGB(122, 98, 70)
local NEUTRAL: Color3 = Color3.fromRGB(200, 200, 200)
local PANEL: Color3 = Color3.fromRGB(24, 26, 30)
local TEXT: Color3 = Color3.fromRGB(235, 235, 228)
local DIM: Color3 = Color3.fromRGB(150, 150, 146)
local WARN: Color3 = Color3.fromRGB(230, 90, 70)
local GOOD: Color3 = Color3.fromRGB(120, 210, 120)
local SQUAD: Color3 = Color3.fromRGB(120, 220, 120)
local MARK: Color3 = Color3.fromRGB(255, 210, 80)

local function side_color(side: number)
	if side == 0 then
		return Color3.fromRGB(80, 130, 230)
	else
		return Color3.fromRGB(220, 80, 70)
	end
end

@native local function held_color(side: number?)
	return if side ~= nil then side_color(side) else NEUTRAL
end

@native local function point_at(i: number)
	if i == 1 then
		return Vector3.new(-260, 0, -700)
	elseif i == 2 then
		return Vector3.new(220, 0, -360)
	elseif i == 3 then
		return Vector3.new(-120, 0, 0)
	elseif i == 4 then
		return Vector3.new(300, 0, 360)
	else
		return Vector3.new(-200, 0, 700)
	end
end

@native local function main_at(side: number)
	if side == 0 then
		return Vector3.new(0, 0, -930)
	else
		return Vector3.new(0, 0, 930)
	end
end

local function in_river(at: vector)
	return math.abs(at.Z - 180) < 20 and bridge_near(at.X) == nil
end

@native local function road_stops()
	local stops: {any} = {main_at(0)}

	for i = 1, 5 do
		table.insert(stops, point_at(i))
	end

	table.insert(stops, main_at(1))
	return stops
end

@native local function bridges()
	local stops: {any} = road_stops()
	local crossing: number = 0

	for i = 1, #stops - 1 do
		local a: vector = stops[i]
		local b: vector = stops[i + 1]
		local a_Z: number = a.Z
		local b_Z: number = b.Z

		if (a_Z - 180) * (b_Z - 180) < 0 then
			crossing = math.lerp(a.X, b.X, (180 - a_Z) / (b_Z - a_Z))
		end
	end

	return {crossing - 600, crossing, crossing + 560}
end

function bridge_near(x: number)
	local _3 = bridges()
	local _4 = nil

	for _, b: number in _3 do
		if math.abs(b - x) < 9 then
			_4 = b
			break
		end
	end

	return _4
end

rivet_top.seen_rays = nil

local function client_rays()
	local ready: RaycastParams? = rivet_top.seen_rays

	if ready ~= nil then
		return ready
	end

	local folder = workspace:FindFirstChild("Map")

	if folder == nil then
		return nil
	end

	local rays: RaycastParams = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Include
	rays.FilterDescendantsInstances = {folder}
	rivet_top.seen_rays = rays
	return rays
end

function rivet_top.ground_under(at: vector, rays: RaycastParams)
	local hit: RaycastResult = workspace:Raycast(at + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), rays)

	if hit == nil then
		return nil
	end

	return hit.Position
end

local note: string = ""
local notes: number = 0

@native local function tell(text: string)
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

@native local function drive(frame: CFrame, speed: number, input: Vector2, dt: number)
	local going: number = speed
	local throttle: number = input.Y

	if throttle > 0.05 then
		going += if going < 0 then 45 * dt else 22 * throttle * dt
	elseif throttle < -0.05 then
		going -= if going > 0 then 45 * dt else 22 * -throttle * dt
	else
		going = going - math.sign(going) * math.min(math.abs(going), 8 * dt)
	end

	going = math.clamp(going, -15, 60)
	local turn: number = -input.X * 0.9 * math.clamp(going / 20, -1, 1) * dt
	local turned: CFrame = frame * CFrame.Angles(0, turn, 0)
	return turned + turned.LookVector * going * dt, going
end

@native local function settle(from: CFrame, to: CFrame, speed: number, rays: RaycastParams)
	local from_Position: vector = from.Position
	local ahead: vector = to.Position - from_Position
	local ahead_Magnitude: number = vector.magnitude(ahead)

	if ahead_Magnitude > 0 then
		local low: vector = from_Position + Vector3.new(0, 2, 0)
		local wall: RaycastResult? = workspace:Raycast(low, vector.normalize(ahead) * (ahead_Magnitude + 6), rays)

		if ((if wall ~= nil then wall.Normal.Y else nil) or 1) < 0.6 or in_river(to.Position) or math.abs(to.X) > 1000 or math.abs(to.Z) > 1000 then
			return from, 0
		end
	end

	local ground_: vector = rivet_top.ground_under(to.Position, rays)

	if ground_ == nil then
		return from, 0
	end

	return to.Rotation + Vector3.new(to.X, ground_.Y + 3, to.Z), speed
end

local drawn: {any} = {}
local driving: {any}? = nil
local mine_frame: CFrame = CFrame.new()
rivet_top.mine_speed = 0
local mine_behind: number = 0
rivet_top.sent_drive = Vector2.new(0, 0)
rivet_top.sent_at = (rivet_clock or workspace:GetServerTimeNow())
rivet_top.near_trucks = {}

@native function rivet_top.truck_model(side: number, frame: CFrame)
	local model = Instance.new("Model")
	model.Name = "Truck"
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(8, 4, 18)
	body.CFrame = frame
	body.Color = DIRT
	body.Material = Enum.Material.Metal
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = false
	body.Parent = model

	do
		local _5 = Instance.new("Part")
		_5.Name = "Cab"
		_5.Size = Vector3.new(8, 4, 5)
		_5.CFrame = frame * CFrame.new(0, 3.5, -6)
		_5.Color = side_color(side)
		_5.Material = Enum.Material.Metal
		_5.Anchored = true
		_5.CanCollide = false
		_5.CanQuery = false
		_5.Parent = model
	end

	model.PrimaryPart = body
	model.Parent = workspace
	return model, body
end

@native local function show_trucks(list: {any})
	rivet_top.near_trucks = list
	rivet_show(rivet_shows[2])
	local now: number = (rivet_clock or workspace:GetServerTimeNow())
	local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")

	for _, view_: {any} in list do
		if view_.driver == me then
			local _6
			local it__: {any}? = driving

			if it__ ~= nil then
				_6 = it__.id
			else
				_6 = nil
			end

			if _6 ~= view_.id then
				mine_frame = view_.frame
				rivet_top.mine_speed = view_.speed
			else
				local mine_frame_Position: vector = mine_frame.Position
				local view_frame: CFrame = view_.frame
				local view_frame_Position: vector = view_frame.Position

				if vector.magnitude(mine_frame_Position - view_frame_Position) > 8 then
					mine_frame = view_frame
				else
					mine_frame = mine_frame.Rotation:Lerp(view_frame.Rotation, 0.1) + mine_frame_Position:Lerp(view_frame_Position, 0.15)
				end
			end
		end

		local shown: {any}? = drawn[view_.id]

		if shown ~= nil then
			shown.target = view_.frame
			shown.speed = view_.speed
			shown.seen = now
		else
			local model, body = rivet_top.truck_model(view_.side, view_.frame)
			local view_frame_: CFrame = view_.frame
			drawn[view_.id] = {model = model, body = body, frame = view_frame_, target = view_frame_, speed = view_.speed, seen = now}
		end
	end

	local _7 = nil

	for _, v: {any} in list do
		if v.driver == me then
			_7 = v
			break
		end
	end

	driving = _7

	for id: number, shown: {any} in table.clone(drawn) do
		local _8 = nil

		for _, v: {any} in list do
			if v.id == id then
				_8 = v
				break
			end
		end

		if _8 == nil then
			shown.model:Destroy()
			drawn[id] = nil
		end
	end
end

local remote_show_trucks_heard = rivet_thread("remote `show_trucks`", rivet_newest(function(...)
	show_trucks(rivet_unpack.show_trucks(...))
end), true)

remote_show_trucks.OnClientEvent:Connect(remote_show_trucks_heard)
remote_show_trucks_sure.OnClientEvent:Connect(remote_show_trucks_heard)

@native function rivet_top.draw_trucks(dt: number)
	local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
	local rays: RaycastParams = client_rays()

	if rays == nil then
		return
	end

	local own: {any}? = driving

	if own ~= nil then
		local input: Vector2 = input_Wheel_actions.drive:GetState()
		mine_behind += dt

		while mine_behind >= 0.016666666666666666 do
			mine_behind -= 0.016666666666666666
			local moved: CFrame, speed: number = drive(mine_frame, rivet_top.mine_speed, input, 0.016666666666666666)
			local frame: CFrame, kept: number = settle(mine_frame, moved, speed, rays)
			mine_frame = frame
			rivet_top.mine_speed = kept
		end

		local now: number = (rivet_clock or workspace:GetServerTimeNow())

		if (input - rivet_top.sent_drive).Magnitude > 0.05 and now - rivet_top.sent_at > 0.06666666666666667 then
			remote_steer:FireServer(input)
			rivet_top.sent_drive = input
			rivet_top.sent_at = now
		end

		local shown: {any}? = drawn[own.id]

		if shown ~= nil then
			shown.frame = mine_frame
		end
	end

	for id: number, shown: {any} in table.clone(drawn) do
		local _9
		local it___: {any}? = driving

		if it___ ~= nil then
			_9 = it___.id
		else
			_9 = nil
		end

		if _9 ~= id then
			local shown_target: CFrame = shown.target
			local ahead: CFrame = shown_target + shown_target.LookVector * shown.speed * math.min((rivet_clock or workspace:GetServerTimeNow()) - shown.seen, 0.2)
			local shown_frame: CFrame = shown.frame
			shown.frame = shown_frame.Rotation:Lerp(ahead.Rotation, math.min(dt * 10, 1)) + shown_frame.Position:Lerp(ahead.Position, math.min(dt * 10, 1))
		end

		shown.model:PivotTo(shown.frame)
	end

	local seat: number = Soldier.record.truck
	local root
	local it____ = rivet_as_kids(me.Character, rivet_kids_Character, false)

	if it____ ~= nil then
		root = rivet_child_sure(it____, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	if seat ~= 0 then
		local shown: {any} = drawn[seat]

		if shown == nil then
			return
		end

		root.Anchored = true
		root.CFrame = shown.frame * CFrame.new(0, 5, -4)
	elseif root.Anchored then
		root.Anchored = false
	end
end

local function Kind_cost(self: number)
	if self == 0 then
		return 50
	elseif self == 1 then
		return 100
	else
		return 100
	end
end

local squad_list: {any} = {}

@native local function show_squads(list: {any})
	squad_list = list
	rivet_show(rivet_shows[3])
end

remote_show_squads.OnClientEvent:Connect(rivet_thread("remote `show_squads`", function(...)
	show_squads(rivet_unpack.show_squads(...))
end, true))

local team: {any} = {mates = {}, mark = nil, rally = nil, bases = {}}

@native local function show_team(view_: {any})
	team = view_
	rivet_show(rivet_shows[4])
end

local remote_show_team_heard = rivet_thread("remote `show_team`", rivet_newest(function(...)
	show_team(rivet_unpack.show_team(...))
end), true)

remote_show_team.OnClientEvent:Connect(remote_show_team_heard)
remote_show_team_sure.OnClientEvent:Connect(remote_show_team_heard)
local points: {any} = {}

local function synced_points(value: {any})
	points = value
	rivet_show(rivet_shows[5])
end

remote_synced_points.OnClientEvent:Connect(rivet_thread("remote `synced_points`", function(...)
	synced_points(rivet_unpack.synced_points(...))
end, true))

local north_tickets: number = 250

local function synced_north_tickets(value: number)
	north_tickets = value
end

remote_synced_north_tickets.OnClientEvent:Connect(rivet_thread("remote `synced_north_tickets`", function(...)
	synced_north_tickets(rivet_unpack.synced_north_tickets(...))
end, true))

local south_tickets: number = 250

local function synced_south_tickets(value: number)
	south_tickets = value
end

remote_synced_south_tickets.OnClientEvent:Connect(rivet_thread("remote `synced_south_tickets`", function(...)
	synced_south_tickets(rivet_unpack.synced_south_tickets(...))
end, true))

local ends: number = (rivet_clock or workspace:GetServerTimeNow()) + 2400

local function synced_ends(value: number)
	ends = value
end

remote_synced_ends.OnClientEvent:Connect(rivet_thread("remote `synced_ends`", synced_ends, true))
local result: {any} = Outcome_Going

local function synced_result(value: {any})
	result = value
	rivet_show(rivet_shows[6])
end

remote_synced_result.OnClientEvent:Connect(rivet_thread("remote `synced_result`", function(...)
	synced_result(rivet_unpack.synced_result(...))
end, true))

@native local function draw_tracer(from: vector, speed: vector, fired: number, side: number)
	local part = Instance.new("Part")
	part.Name = "Tracer"
	part.Size = Vector3.new(0.15, 0.15, 6)
	part.CFrame = CFrame.lookAt(from, from + speed)
	part.Color = side_color(side)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = workspace
	rivet_add_Streak(part, from, speed, fired, 0)
end

@native local function tracers(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n = rivet_len // 33

	for rivet_at = rivet_at, rivet_at + (rivet_n - 1) * 33, 33 do
		local tracer_from = vector.create(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))
		local tracer_speed = vector.create(buffer.readf32(rivet_b, rivet_at + 12), buffer.readf32(rivet_b, rivet_at + 16), buffer.readf32(rivet_b, rivet_at + 20))
		local tracer_fired = buffer.readf64(rivet_b, rivet_at + 24)
		local tracer_side = buffer.readu8(rivet_b, rivet_at + 32)
		draw_tracer(tracer_from, tracer_speed, tracer_fired, tracer_side)
	end
end

remote_tracers.OnClientEvent:Connect(rivet_thread("remote `tracers`", tracers, true))

@native function rivet_top.fly_streaks()
	local now: number = (rivet_clock or workspace:GetServerTimeNow())
	local rays: RaycastParams = client_rays()

	if rays == nil then
		return
	end

	do
		local _10, Streak_fired_ = Streak[5], Streak.fired

		for _11 = 1, Streak[1] do
			local streak = _10[_11]

			if streak then
				local due: number = now - Streak_fired_[_11]
				local gone: boolean = false

				while Streak_flown[rivet_slot(Streak, streak)] + 0.016666666666666666 <= due do
					local next: vector, falling: vector = fly_round(Streak_at[rivet_slot(Streak, streak)], Streak_speed[rivet_slot(Streak, streak)], 0.016666666666666666)

					if workspace:Raycast(Streak_at[rivet_slot(Streak, streak)], next - Streak_at[rivet_slot(Streak, streak)], rays) ~= nil or Streak_flown[rivet_slot(Streak, streak)] > 2 then
						gone = true
						break
					end

					Streak_at[rivet_slot(Streak, streak)] = next
					Streak_speed[rivet_slot(Streak, streak)] = falling
					Streak_flown[rivet_slot(Streak, streak)] += 0.016666666666666666
				end

				if gone then
					Streak_part[rivet_slot(Streak, streak)]:Destroy()
					rivet_remove(Streak, streak)
				else
					Streak_part[rivet_slot(Streak, streak)].CFrame = CFrame.lookAt(Streak_at[rivet_slot(Streak, streak)], Streak_at[rivet_slot(Streak, streak)] + Streak_speed[rivet_slot(Streak, streak)])
				end
			end
		end
	end
end

rivet_top.last_hit = nil
rivet_top.hit_shown = (rivet_clock or workspace:GetServerTimeNow())
rivet_top.hurt_from = nil
local hurt_shown: number = (rivet_clock or workspace:GetServerTimeNow())

local function hit_mark(zone: number)
	rivet_top.last_hit = zone
	rivet_show(rivet_shows[7])
	rivet_top.hit_shown = (rivet_clock or workspace:GetServerTimeNow())
	rivet_show(rivet_shows[8])
end

remote_hit_mark.OnClientEvent:Connect(rivet_thread("remote `hit_mark`", function(...)
	hit_mark(rivet_unpack.hit_mark(...))
end, true))

local function hurt_you(from: vector)
	rivet_top.hurt_from = from
	rivet_show(rivet_shows[9])
	hurt_shown = (rivet_clock or workspace:GetServerTimeNow())
	rivet_show(rivet_shows[10])
end

remote_hurt_you.OnClientEvent:Connect(rivet_thread("remote `hurt_you`", hurt_you, true))
local spent: number = 0
local counted: number = 0
rivet_top.next_shot = (rivet_clock or workspace:GetServerTimeNow())
rivet_top.pressed = false

function rivet_top.loaded()
	local rounds: number = Soldier.record.rounds

	if rounds ~= counted then
		spent = if rounds > counted then 0 else math.max(spent - (counted - rounds), 0)
		counted = rounds
	end

	return rounds - spent
end

function rivet_top.pull_trigger()
	local me: {any} = Soldier.record

	if me.life ~= 1 or me.reloading or me.truck ~= 0 or rivet_top.loaded() <= 0 then
		return
	end

	local spec: {any} = Gun_spec(Role_gun(me.role))
	local now: number = (rivet_clock or workspace:GetServerTimeNow())

	if now < rivet_top.next_shot or not (input_Hands_actions.fire:GetState() and spec.auto or rivet_top.pressed) then
		return
	end

	rivet_top.pressed = false
	rivet_top.next_shot = now + GunSpec_wait(spec)
	spent += 1
	local camera = workspace.CurrentCamera

	if camera == nil then
		return
	end

	local from: vector = camera.CFrame.Position
	local way: vector = camera.CFrame.LookVector
	remote_fire:FireServer(from, way, now)
	draw_tracer(from, way * spec.speed, now, me.side)
	local kick: number = if spec.auto then 0.35 else 1.6
	camera.CFrame *= CFrame.Angles(math.rad(kick), math.rad(math.random() * 0.4 - 0.2), 0)
end

function rivet_top.press_trigger()
	rivet_top.pressed = true
end

rivet_top.next_wave = (rivet_clock or workspace:GetServerTimeNow())

local function synced_next_wave(value: number)
	rivet_top.next_wave = value
end

remote_synced_next_wave.OnClientEvent:Connect(rivet_thread("remote `synced_next_wave`", synced_next_wave, true))

function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _12 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _12 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _12
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _13 = math.floor(math.max(seconds, 0) + 1e-6)
	if _13 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_13)
end

local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _14 = math.ceil((ends - (rivet_clock or workspace:GetServerTimeNow())) * scale - 1e-6)
	if _14 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_14 / scale, places)
end

rivet_top.heading = 0
local standing: vector = Vector3.new(0, 0, 0)
rivet_top.map_open = false
rivet_top.squads_open = false

local function bearing(way: vector)
	return math.atan2(way.X, -way.Z)
end

local function off_heading(to: number, from: number)
	local turn: number = (to - from) % (math.pi * 2)

	if turn > math.pi then
		turn -= math.pi * 2
	end

	return turn
end

function rivet_top.on_map(at: vector)
	return UDim2.new((at.X + 1024) / 2048, 0, (at.Z + 1024) / 2048, 0)
end

local function panel(position: UDim2, size: UDim2)
	local frame_ = Instance.new("Frame")
	frame_.Position = position
	frame_.Size = size
	frame_.BackgroundColor3 = PANEL
	frame_.BackgroundTransparency = 0.25
	frame_.BorderSizePixel = 0

	do
		do
			local _15 = Instance.new("UICorner")
			_15.CornerRadius = UDim.new(0, 6)
			_15.Parent = frame_
		end
	end

	return frame_
end

local function label(text: string, position: UDim2, size: UDim2, color: Color3)
	local _16 = Instance.new("TextLabel")
	_16.Text = text
	_16.Position = position
	_16.Size = size
	_16.BackgroundTransparency = 1
	_16.TextColor3 = color
	_16.TextScaled = true
	_16.Font = Enum.Font.BuilderSansBold
	return _16
end

local function button(text: string, size: UDim2, color: Color3)
	local textbutton = Instance.new("TextButton")
	textbutton.Text = text
	textbutton.Size = size
	textbutton.BackgroundColor3 = color
	textbutton.TextColor3 = TEXT
	textbutton.TextScaled = true
	textbutton.Font = Enum.Font.BuilderSansBold
	textbutton.AutoButtonColor = true

	do
		do
			local _17 = Instance.new("UICorner")
			_17.CornerRadius = UDim.new(0, 6)
			_17.Parent = textbutton
		end
	end

	return textbutton
end

function rivet_top.lane()
	local frame__ = panel(UDim2.new(0.5, -230, 0, 8), UDim2.new(0, 460, 0, 74))

	do
		label(`{north_tickets}`, UDim2.new(0, 6, 0, 6), UDim2.new(0, 60, 0, 30), side_color(0)).Parent = frame__
		label(`{south_tickets}`, UDim2.new(1, -66, 0, 6), UDim2.new(0, 60, 0, 30), side_color(1)).Parent = frame__

		@native local function _18()
			local function _19(point: {any}, _20)
				local frame___ = Instance.new("Frame")
				frame___.Position = UDim2.new(0, 80 + (point.index - 1) * 62, 0, 6)
				frame___.Size = UDim2.new(0, 52, 0, 30)

				local function _21()
					frame___.BackgroundColor3 = held_color(point.held)
				end

				rivet_follow(frame___, _21, rivet_shows[16])
				frame___.BorderSizePixel = 0

				do
					do
						local _22 = Instance.new("UICorner")
						_22.CornerRadius = UDim.new(0, 4)
						_22.Parent = frame___
					end

					do
						local _23 = Instance.new("Frame")
						_23.Position = UDim2.new(0, 0, 1, -5)

						local function _24()
							_23.Size = UDim2.new(math.abs(point.bar), 0, 0, 5)
						end

						rivet_follow(_23, _24, rivet_shows[15])

						local function _25()
							if point.bar >= 0 then
								_23.BackgroundColor3 = side_color(0)
							else
								_23.BackgroundColor3 = side_color(1)
							end
						end

						rivet_follow(_23, _25, rivet_shows[15])
						_23.BorderSizePixel = 0
						_23.Parent = frame___
					end

					label(`{point.index}`, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, -5), Color3.fromRGB(235, 235, 228)).Parent = frame___
				end

				frame___.Parent = frame__
				rivet_made(_20, frame___)
			end

			for _, point: {any} in points do
				rivet_row(point, _19)
			end
		end

		rivet_rows(frame__, _18, true, "flat", nil, rivet_shows[5])
		label(clock_to(ends, 0), UDim2.new(0.5, -50, 0, 42), UDim2.new(0, 100, 0, 26), DIM).Parent = frame__
	end

	return frame__
end

local function compass_mark(text: string, at: vector, color: Color3)
	local turn: number = off_heading(bearing(at - standing), rivet_top.heading)
	local _26 = Instance.new("TextLabel")
	_26.Text = text
	_26.Position = UDim2.new(0.5 + turn / math.pi, -12, 0, 0)
	_26.Size = UDim2.new(0, 24, 1, 0)
	_26.Visible = math.abs(turn) < math.pi / 2
	_26.BackgroundTransparency = 1
	_26.TextColor3 = color
	_26.TextScaled = true
	_26.Font = Enum.Font.BuilderSansBold
	return _26
end

function rivet_top.compass()
	local frame____ = panel(UDim2.new(0.5, -200, 0, 88), UDim2.new(0, 400, 0, 26))

	do
		local frame_____ = Instance.new("Frame")
		frame_____.ClipsDescendants = true
		frame_____.Size = UDim2.new(1, 0, 1, 0)
		frame_____.BackgroundTransparency = 1

		do
			compass_mark("N", standing + Vector3.new(0, 0, -1000), TEXT).Parent = frame_____
			compass_mark("E", standing + Vector3.new(1000, 0, 0), DIM).Parent = frame_____
			compass_mark("S", standing + Vector3.new(0, 0, 1000), DIM).Parent = frame_____
			compass_mark("W", standing + Vector3.new(-1000, 0, 0), DIM).Parent = frame_____

			@native local function _27()
				for _, point: {any} in points do
					local point_index: number = point.index
					compass_mark(`{point_index}`, point_at(point_index), held_color(point.held)).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _27, rivet_shows[5])

			local function _28()
				local mark: vector? = team.mark

				if mark ~= nil then
					compass_mark("◆", mark, MARK).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _28, rivet_shows[4])

			local function _29()
				local rally: vector? = team.rally

				if rally ~= nil then
					compass_mark("R", rally, SQUAD).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _29, rivet_shows[4])

			@native local function _30()
				for _, base_: {any} in team.bases do
					compass_mark("B", base_.at, side_color(Soldier.record.side)).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _30, rivet_shows[4])
		end

		frame_____.Parent = frame____
	end

	return frame____
end

function rivet_top.hurt_turn()
	local from: vector = rivet_top.hurt_from

	if from == nil then
		return 0
	end

	return off_heading(bearing(from - standing), rivet_top.heading)
end

function rivet_top.hurt_mark()
	local turn: number = rivet_top.hurt_turn()
	return UDim2.new(0.5, math.sin(turn) * 90, 0.5, -math.cos(turn) * 90)
end

function rivet_top.doing_text(doing: number)
	if doing == 0 then
		return ""
	elseif doing == 1 then
		return "Reviving"
	elseif doing == 2 then
		return "Bandaging"
	else
		return "Building"
	end
end

@native function rivet_top.doing_takes(doing: number)
	if doing == 1 then
		return 3
	elseif doing == 2 then
		return 3
	else
		return 1
	end
end

function rivet_top.ammo_text()
	local me: {any} = Soldier.record
	return if me.reloading then "Reloading" else `{me.rounds}  |  {me.magazines}`
end

table.insert(rivet_tick_runs, @native function()
	local _31 = rivet_ticks[1]
	local _32, _33 = _31[1], _31[2]

	for _34 = #_32, 1, -1 do
		local _35 = UDim2.new(math.min(((rivet_clock or workspace:GetServerTimeNow()) - Soldier.record.doing_since) / rivet_top.doing_takes(Soldier.record.doing), 1), 0, 1, 0)

		if _35 ~= _33[_34] then
			_33[_34] = _35
			_32[_34].Size = _35
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _36 = rivet_ticks[2]
	local _37, _38 = _36[1], _36[2]

	for _39 = #_37, 1, -1 do
		local _40 = (rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hit_shown < 0.25

		if _40 ~= _38[_39] then
			_38[_39] = _40
			_37[_39].Visible = _40
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _41 = rivet_ticks[3]
	local _42, _43 = _41[1], _41[2]

	for _44 = #_42, 1, -1 do
		local _45 = (rivet_clock or workspace:GetServerTimeNow()) - hurt_shown < 1

		if _45 ~= _43[_44] then
			_43[_44] = _45
			_42[_44].Visible = _45
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _46 = rivet_ticks[4]
	local _47, _48 = _46[1], _46[2]

	for _49 = #_47, 1, -1 do
		local _50 = math.min(0.7 + ((rivet_clock or workspace:GetServerTimeNow()) - hurt_shown) * 1.5, 1)

		if _50 ~= _48[_49] then
			_48[_49] = _50
			_47[_49].BackgroundTransparency = _50
		end
	end
end)

function rivet_top.field_()
	local frame______ = Instance.new("Frame")
	frame______.Size = UDim2.new(1, 0, 1, 0)
	frame______.BackgroundTransparency = 1

	local function _51()
		frame______.Visible = Soldier.record.life == 1
	end

	rivet_follow(frame______, _51, rivet_shows[24])

	do
		local frame_______ = panel(UDim2.new(0, 12, 1, -86), UDim2.new(0, 260, 0, 74))

		do
			local frame________ = Instance.new("Frame")
			frame________.Position = UDim2.new(0, 8, 0, 8)
			frame________.Size = UDim2.new(1, -16, 0, 16)
			frame________.BackgroundColor3 = NEUTRAL
			frame________.BorderSizePixel = 0

			do
				do
					local _52 = Instance.new("Frame")

					local function _53()
						_52.Size = UDim2.new(Soldier.record.health / 100, 0, 1, 0)
					end

					rivet_follow(_52, _53, rivet_shows[23])

					local function _54()
						if Soldier.record.bleeding then
							_52.BackgroundColor3 = WARN
						else
							_52.BackgroundColor3 = GOOD
						end
					end

					rivet_follow(_52, _54, rivet_shows[20])
					_52.BorderSizePixel = 0
					_52.Parent = frame________
				end
			end

			frame________.Parent = frame_______
			label(if Soldier.record.bleeding then `Bleeding: hold B to bandage ({Soldier.record.bandages})` else `{rivet_show_Role(Soldier.record.role)}, {Soldier.record.bandages} bandages`, UDim2.new(0, 8, 0, 30), UDim2.new(1, -16, 0, 22), if Soldier.record.bleeding then WARN else TEXT).Parent = frame_______
			label("F: revive, build, load, ammo   E: truck", UDim2.new(0, 8, 0, 52), UDim2.new(1, -16, 0, 16), DIM).Parent = frame_______
		end

		frame_______.Parent = frame______
		local frame_________ = panel(UDim2.new(1, -232, 1, -86), UDim2.new(0, 220, 0, 74))

		do
			label(rivet_top.ammo_text(), UDim2.new(0, 8, 0, 6), UDim2.new(1, -16, 0, 36), Color3.fromRGB(235, 235, 228)).Parent = frame_________
			label(rivet_top.rivet_show_Gun(Role_gun(Soldier.record.role)) .. "   R: reload", UDim2.new(0, 8, 0, 44), UDim2.new(1, -16, 0, 22), DIM).Parent = frame_________
		end

		frame_________.Parent = frame______
		local frame__________ = Instance.new("Frame")
		frame__________.Position = UDim2.new(0.5, -100, 0.7, 0)
		frame__________.Size = UDim2.new(0, 200, 0, 12)
		frame__________.BackgroundColor3 = NEUTRAL
		frame__________.BorderSizePixel = 0

		local function _55()
			frame__________.Visible = Soldier.record.doing ~= 0
		end

		rivet_follow(frame__________, _55, rivet_shows[21])

		do
			do
				local _56 = Instance.new("Frame")
				local _57 = rivet_tick(rivet_ticks[1], _56, nil)

				local function _58()
					local _59
					_59 = UDim2.new(math.min(((rivet_clock or workspace:GetServerTimeNow()) - Soldier.record.doing_since) / rivet_top.doing_takes(Soldier.record.doing), 1), 0, 1, 0)
					local _60 = _57[1]

					if _60 ~= nil and _59 ~= rivet_ticks[1][2][_60] then
						rivet_ticks[1][2][_60] = _59
						_56.Size = _59
					end
				end

				rivet_follow(_56, _58, rivet_shows[21], rivet_shows[22])
				_56.BackgroundColor3 = GOOD
				_56.BorderSizePixel = 0
				_56.Parent = frame__________
			end

			label(rivet_top.doing_text(Soldier.record.doing), UDim2.new(0, 0, -2, 0), UDim2.new(1, 0, 2, 0), Color3.fromRGB(235, 235, 228)).Parent = frame__________
		end

		frame__________.Parent = frame______

		do
			local _61 = Instance.new("TextLabel")
			_61.Text = "×"
			_61.Position = UDim2.new(0.5, -14, 0.5, -14)
			_61.Size = UDim2.new(0, 28, 0, 28)
			local _62 = rivet_tick(rivet_ticks[2], _61, nil)

			local function _63()
				local _64
				_64 = (rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hit_shown < 0.25
				local _65 = _62[1]

				if _65 ~= nil and _64 ~= rivet_ticks[2][2][_65] then
					rivet_ticks[2][2][_65] = _64
					_61.Visible = _64
				end
			end

			rivet_follow(_61, _63, rivet_shows[8])
			_61.BackgroundTransparency = 1

			local function _66()
				if rivet_top.last_hit == 0 then
					_61.TextColor3 = WARN
				else
					_61.TextColor3 = TEXT
				end
			end

			rivet_follow(_61, _66, rivet_shows[7])
			_61.TextScaled = true
			_61.Font = Enum.Font.BuilderSansBold
			_61.Parent = frame______
		end

		do
			local _67 = Instance.new("TextLabel")
			_67.Text = "▲"

			local function _68()
				_67.Position = rivet_top.hurt_mark()
			end

			rivet_follow(_67, _68, rivet_shows[9], rivet_shows[11], rivet_shows[12])
			_67.Size = UDim2.new(0, 30, 0, 30)
			_67.AnchorPoint = Vector2.new(0.5, 0.5)

			local function _69()
				_67.Rotation = math.deg(rivet_top.hurt_turn())
			end

			rivet_follow(_67, _69, rivet_shows[9], rivet_shows[11], rivet_shows[12])
			local _70 = rivet_tick(rivet_ticks[3], _67, nil)

			local function _71()
				local _72
				_72 = (rivet_clock or workspace:GetServerTimeNow()) - hurt_shown < 1
				local _73 = _70[1]

				if _73 ~= nil and _72 ~= rivet_ticks[3][2][_73] then
					rivet_ticks[3][2][_73] = _72
					_67.Visible = _72
				end
			end

			rivet_follow(_67, _71, rivet_shows[10])
			_67.BackgroundTransparency = 1
			_67.TextColor3 = WARN
			_67.TextScaled = true
			_67.Parent = frame______
		end

		do
			local _74 = Instance.new("Frame")
			_74.Size = UDim2.new(1, 0, 1, 0)
			_74.BackgroundColor3 = WARN
			local _75 = rivet_tick(rivet_ticks[4], _74, nil)

			local function _76()
				local _77
				_77 = math.min(0.7 + ((rivet_clock or workspace:GetServerTimeNow()) - hurt_shown) * 1.5, 1)
				local _78 = _75[1]

				if _78 ~= nil and _77 ~= rivet_ticks[4][2][_78] then
					rivet_ticks[4][2][_78] = _77
					_74.BackgroundTransparency = _77
				end
			end

			rivet_follow(_74, _76, rivet_shows[10])
			_74.BorderSizePixel = 0
			_74.Parent = frame______
		end

		rivet_top.builder().Parent = frame______
		rivet_top.truck_panel().Parent = frame______
	end

	return frame______
end

function rivet_top.builder()
	local me: {any} = Soldier.record
	local frame___________ = Instance.new("Frame")
	frame___________.Position = UDim2.new(0, 12, 0.5, -110)
	frame___________.Size = UDim2.new(0, 140, 0, 220)
	frame___________.BackgroundTransparency = 1

	local function _79()
		frame___________.Visible = Role_builds(me.role)
	end

	rivet_follow(frame___________, _79, rivet_shows[26])

	do
		do
			local _80 = Instance.new("UIListLayout")
			_80.Padding = UDim.new(0, 6)
			_80.Parent = frame___________
		end

		local function _81()
			if me.role == 5 then
				local rally = button("Drop rally", UDim2.new(1, 0, 0, 30), Color3.fromRGB(24, 26, 30))
				rally.Parent = frame___________
				local radio = button("Build base", UDim2.new(1, 0, 0, 30), Color3.fromRGB(24, 26, 30))
				radio.Parent = frame___________

				rally.Activated:Connect(rivet_thread("`on` at screen.rivet:282", function()
					remote_drop_rally:FireServer()
				end, true))

				radio.Activated:Connect(rivet_thread("`on` at screen.rivet:286", function()
					remote_build_radio:FireServer()
				end, true))
			end
		end

		rivet_remake(frame___________, _81, rivet_shows[26])

		local function _82()
			if me.role == 4 then
				local crate = button("Drop crate", UDim2.new(1, 0, 0, 30), Color3.fromRGB(24, 26, 30))
				crate.Parent = frame___________

				crate.Activated:Connect(rivet_thread("`on` at screen.rivet:294", function()
					remote_drop_crate:FireServer()
				end, true))
			end
		end

		rivet_remake(frame___________, _82, rivet_shows[26])

		do
			for kind: number = 0, 2 do
				local piece = button(`{rivet_show_Kind(kind)} ({Kind_cost(kind)})`, UDim2.new(1, 0, 0, 30), Color3.fromRGB(24, 26, 30))
				piece.Parent = frame___________

				piece.Activated:Connect(rivet_thread("`on` at screen.rivet:302", function()
					local root
					local it____________________________
					local it___________________________ = Players.LocalPlayer

					if it___________________________ ~= nil then
						it____________________________ = rivet_as_kids(it___________________________.Character, rivet_kids_Character, false)
					else
						it____________________________ = nil
					end

					if it____________________________ ~= nil then
						root = rivet_child_sure(it____________________________, "HumanoidRootPart")
					else
						root = nil
					end

					if root == nil then
						return
					end

					local ahead: vector = root.CFrame.LookVector
					local _83 = buffer.create(21)
					buffer.writeu8(_83, 0, kind)
					local _84 = root.Position + ahead * 7
					buffer.writef32(_83, 1, _84.X)
					buffer.writef32(_83, 5, _84.Y)
					buffer.writef32(_83, 9, _84.Z)
					buffer.writef64(_83, 13, math.atan2(-ahead.X, -ahead.Z))
					remote_place_piece:FireServer(_83)
				end, true))
			end
		end
	end

	return frame___________
end

function rivet_top.my_truck()
	local _85 = rivet_top.near_trucks
	local _86 = nil

	for _, t: {any} in _85 do
		if t.id == Soldier.record.truck then
			_86 = t
			break
		end
	end

	return _86
end

function rivet_top.truck_panel()
	local frame____________ = panel(UDim2.new(0.5, -130, 1, -150), UDim2.new(0, 260, 0, 54))

	do
		local function _87()
			local truck: {any}? = rivet_top.my_truck()

			if truck ~= nil then
				local _88 = truck.supply
				local _89 = math.round(math.abs(truck.speed))
				if _89 * 0 ~= 0 then rivet_whole("math.round") end
				label(`{_88} supply   {_89} studs/s`, UDim2.new(0, 8, 0, 4), UDim2.new(1, -16, 0, 26), Color3.fromRGB(235, 235, 228)).Parent = frame____________
				label("WASD to drive, E to get out", UDim2.new(0, 8, 0, 30), UDim2.new(1, -16, 0, 20), DIM).Parent = frame____________
			end
		end

		rivet_remake(frame____________, _87, rivet_shows[2], rivet_shows[28])
	end

	return frame____________
end

function rivet_top.down_screen()
	local frame_____________ = Instance.new("Frame")
	frame_____________.Size = UDim2.new(1, 0, 1, 0)
	frame_____________.BackgroundColor3 = WARN
	frame_____________.BackgroundTransparency = 0.8

	local function _90()
		frame_____________.Visible = Soldier.record.life == 2
	end

	rivet_follow(frame_____________, _90, rivet_shows[24])
	label("You are down", UDim2.new(0.5, -200, 0.35, 0), UDim2.new(0, 400, 0, 50), Color3.fromRGB(235, 235, 228)).Parent = frame_____________
	label("Bleeding out in " .. clock_to(Soldier.record.bleeds_out, 0) .. ". A medic can bring you back.", UDim2.new(0.5, -260, 0.35, 56), UDim2.new(0, 520, 0, 30), Color3.fromRGB(235, 235, 228)).Parent = frame_____________
	local up = button("Give up", UDim2.new(0, 160, 0, 40), WARN)
	up.Parent = frame_____________
	up.Position = UDim2.new(0.5, -80, 0.35, 100)

	up.Activated:Connect(rivet_thread("`on` at screen.rivet:342", function()
		remote_give_up:FireServer()
	end, true))

	return frame_____________
end

function rivet_top.spawn_text()
	local me: {any} = Soldier.record
	local wave: string = clock_to(rivet_top.next_wave, 0)

	if not me.ready then
		return "Pick a spawn. The next wave is in " .. wave .. "."
	end

	local _91 = me.spawn

	if _91 == 0 then
		return "Spawning at the main base in " .. wave
	elseif _91 == 1 then
		return "Spawning at the rally in " .. wave
	else
		return `Spawning at base {me.radio} in {wave}`
	end
end

@native function rivet_top.my_roles()
	local _92 = squad_list
	local _93 = nil

	for _, s: {any} in _92 do
		if s.id == Soldier.record.squad then
			_93 = s
			break
		end
	end

	local mine: {any} = _93

	if mine == nil then
		return {}
	end

	local roles: {any} = table.clone(mine.roles)

	for i: number, role: number in roles do
		if role == Soldier.record.role then
			rivet_list_remove(roles, i)
			break
		end
	end

	return roles
end

function rivet_top.squad_row(squad: {any})
	local mine: boolean = squad.id == Soldier.record.squad
	local frame______________ = Instance.new("Frame")
	frame______________.Size = UDim2.new(1, 0, 0, 30)
	frame______________.BackgroundColor3 = if mine then SQUAD else PANEL
	frame______________.BackgroundTransparency = 0.4
	label(`{squad.name}  {#squad.members}/8  {squad.leader}`, UDim2.new(0, 6, 0, 2), UDim2.new(0.7, -6, 1, -4), Color3.fromRGB(235, 235, 228)).Parent = frame______________
	local go = button(if mine then "Leave" else "Join", UDim2.new(0.3, -4, 1, -4), Color3.fromRGB(24, 26, 30))
	go.Parent = frame______________
	go.Position = UDim2.new(0.7, 0, 0, 2)

	go.Activated:Connect(rivet_thread("`on` at screen.rivet:385", function()
		if mine then
			remote_quit_squad:FireServer()
		else
			remote_join_squad:FireServer(rivet_pack.join_squad(squad.id))
		end
	end, true))

	return frame______________
end

function rivet_top.deploy_screen()
	local me: {any} = Soldier.record
	local frame_______________ = panel(UDim2.new(0, 12, 0, 130), UDim2.new(0, 330, 1, -150))

	do
		local _94 = Instance.new("UIListLayout")
		_94.Padding = UDim.new(0, 6)
		_94.Parent = frame_______________
	end

	local me_side: number = me.side
	label(rivet_show_Side(me_side) .. ", " .. rivet_show_Role(me.role), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 30), side_color(me_side)).Parent = frame_______________
	local switch = button("Switch side", UDim2.new(1, 0, 0, 26), Color3.fromRGB(24, 26, 30))
	switch.Parent = frame_______________

	switch.Activated:Connect(rivet_thread("`on` at screen.rivet:404", function()
		remote_switch_side:FireServer()
	end, true))

	label("Squads", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 24), DIM).Parent = frame_______________

	@native local function _95()
		for _, squad: {any} in squad_list do
			rivet_top.squad_row(squad).Parent = frame_______________
		end
	end

	rivet_remake(frame_______________, _95, rivet_shows[3])
	local frame________________ = Instance.new("Frame")
	frame________________.Size = UDim2.new(1, 0, 0, 30)
	frame________________.BackgroundTransparency = 1
	local named = Instance.new("TextBox")
	named.PlaceholderText = "Squad name"
	named.Text = ""
	named.Size = UDim2.new(0.6, -4, 1, 0)
	named.BackgroundColor3 = PANEL
	named.TextColor3 = TEXT
	named.TextScaled = true
	named.Parent = frame________________
	local make = button("Make squad", UDim2.new(0.4, 0, 1, 0), Color3.fromRGB(24, 26, 30))
	make.Parent = frame________________
	make.Position = UDim2.new(0.6, 0, 0, 0)

	make.Activated:Connect(rivet_thread("`on` at screen.rivet:427", function()
		remote_create_squad:FireServer(named.Text)
	end, true))

	frame________________.Parent = frame_______________
	label("Roles", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 24), DIM).Parent = frame_______________

	do
		for role: number = 0, 5 do
			do
				if role ~= 5 then
					local take = button(if role_free(rivet_top.my_roles(), role) or role == me.role then rivet_show_Role(role) else rivet_show_Role(role) .. " (full)", UDim2.new(1, 0, 0, 26), if role == me.role then SQUAD else PANEL)
					take.Parent = frame_______________

					take.Activated:Connect(rivet_thread("`on` at screen.rivet:442", function()
						local _96 = buffer.create(1)
						buffer.writeu8(_96, 0, role)
						remote_pick_role:FireServer(_96)
					end, true))
				end
			end
		end
	end

	label("Spawn", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 24), DIM).Parent = frame_______________
	local main = button("Main base", UDim2.new(1, 0, 0, 26), Color3.fromRGB(24, 26, 30))
	main.Parent = frame_______________

	main.Activated:Connect(rivet_thread("`on` at screen.rivet:451", function()
		remote_deploy:FireServer(rivet_pack.deploy(0, 0))
	end, true))

	local function _97()
		if team.rally ~= nil then
			local rally = button("Squad rally", UDim2.new(1, 0, 0, 26), SQUAD)
			rally.Parent = frame_______________

			rally.Activated:Connect(rivet_thread("`on` at screen.rivet:458", function()
				remote_deploy:FireServer(rivet_pack.deploy(1, 0))
			end, true))
		end
	end

	rivet_remake(frame_______________, _97, rivet_shows[4])

	@native local function _98()
		local function _99(base_: {any}, _100)
			local at = button(`Base {base_.id}, {base_.supply} supply`, UDim2.new(1, 0, 0, 26), Color3.fromRGB(24, 26, 30))
			at.Parent = frame_______________
			rivet_made(_100, at)

			at.Activated:Connect(rivet_thread("`on` at screen.rivet:466", function()
				remote_deploy:FireServer(rivet_pack.deploy(2, base_.id))
			end, true))
		end

		for _, base_: {any} in team.bases do
			rivet_row(base_, _99)
		end
	end

	rivet_rows(frame_______________, _98, true, "flat", { at = true, threat = true }, rivet_shows[4])
	label(rivet_top.spawn_text(), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 40), TEXT).Parent = frame_______________

	local function _101()
		if me.ready then
			local back = button("Hold back", UDim2.new(1, 0, 0, 26), WARN)
			back.Parent = frame_______________

			back.Activated:Connect(rivet_thread("`on` at screen.rivet:476", function()
				remote_hold_back:FireServer()
			end, true))
		end
	end

	rivet_remake(frame_______________, _101, rivet_shows[25])
	return frame_______________
end

local function map_dot(text: string, at: vector, color: Color3, size: number)
	local textlabel = Instance.new("TextLabel")
	textlabel.Text = text
	textlabel.Position = rivet_top.on_map(at)
	textlabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textlabel.Size = UDim2.new(0, size, 0, size)
	textlabel.BackgroundColor3 = color
	textlabel.BackgroundTransparency = 0.1
	textlabel.TextColor3 = PANEL
	textlabel.TextScaled = true
	textlabel.Font = Enum.Font.BuilderSansBold

	do
		do
			local _102 = Instance.new("UICorner")
			_102.CornerRadius = UDim.new(0.5, 0)
			_102.Parent = textlabel
		end
	end

	return textlabel
end

function rivet_top.map_screen()
	local me: {any} = Soldier.record
	local frame_________________ = panel(UDim2.new(0.5, -250, 0.5, -230), UDim2.new(0, 500, 0, 500))
	local area = Instance.new("TextButton")
	area.Text = ""
	area.Size = UDim2.new(1, 0, 1, 0)
	area.BackgroundTransparency = 1
	area.AutoButtonColor = false
	area.Parent = frame_________________

	area.Activated:Connect(rivet_thread("`on` at screen.rivet:506", function(input)
		if Soldier.record.role ~= 5 then
			return
		end

		local x: number = (input.Position.X - area.AbsolutePosition.X) / area.AbsoluteSize.X
		local y: number = (input.Position.Y - area.AbsolutePosition.Y) / area.AbsoluteSize.Y
		remote_mark_map:FireServer(Vector3.new(x * 2 * 1024 - 1024, 0, y * 2 * 1024 - 1024))
	end, true))

	map_dot("N", main_at(0), side_color(0), 24).Parent = frame_________________
	map_dot("S", main_at(1), side_color(1), 24).Parent = frame_________________

	@native local function _103()
		local function _104(point: {any}, _105)
			local point_index_: number = point.index
			local _106 = map_dot(`{point_index_}`, point_at(point_index_), held_color(point.held), 22)
			_106.Parent = frame_________________
			rivet_made(_105, _106)
		end

		for _, point: {any} in points do
			rivet_row(point, _104)
		end
	end

	rivet_rows(frame_________________, _103, true, "flat", { bar = true }, rivet_shows[5])

	@native local function _107()
		for _, base_: {any} in team.bases do
			map_dot("B", base_.at, side_color(me.side), 16).Parent = frame_________________
		end
	end

	rivet_remake(frame_________________, _107, rivet_shows[4])

	local function _108()
		local rally: vector? = team.rally

		if rally ~= nil then
			map_dot("R", rally, SQUAD, 14).Parent = frame_________________
		end
	end

	rivet_remake(frame_________________, _108, rivet_shows[4])

	local function _109()
		local mark: vector? = team.mark

		if mark ~= nil then
			map_dot("◆", mark, MARK, 16).Parent = frame_________________
		end
	end

	rivet_remake(frame_________________, _109, rivet_shows[4])

	@native local function _110()
		local function _111(mate: {any}, _112)
			local _113 = map_dot(if mate.leader then "L" else "", mate.at, if mate.down then WARN else SQUAD, 10)
			_113.Parent = frame_________________
			rivet_made(_112, _113)
		end

		for _, mate: {any} in team.mates do
			rivet_row(mate, _111)
		end
	end

	rivet_rows(frame_________________, _110, true, "flat", { name = true }, rivet_shows[4])
	map_dot("▲", standing, TEXT, 12).Parent = frame_________________
	label(if me.role == 5 then "Click to mark the map" else "", UDim2.new(0, 0, 1, -24), UDim2.new(1, 0, 0, 22), DIM).Parent = frame_________________
	return frame_________________
end

function rivet_top.result_text(now: {any})
	local _114 = now[1]

	if _114 == "Going" then
		return ""
	elseif _114 == "Draw" then
		return "A draw. A new match starts soon."
	else
		local by = now[2]
		return rivet_show_Side(by) .. " wins. A new match starts soon."
	end
end

function rivet_top.notice()
	local _115 = Instance.new("TextLabel")
	_115.AutoLocalize = false
	_115.RichText = true

	local function _116()
		if result ~= Outcome_Going then
			_115.Text = rivet_rich(rivet_top.result_text(result))
		else
			_115.Text = note
		end
	end

	rivet_follow(_115, _116, rivet_shows[1], rivet_shows[6])
	_115.Position = UDim2.new(0.5, -300, 0.2, 0)
	_115.Size = UDim2.new(0, 600, 0, 34)

	local function _117()
		_115.Visible = result ~= Outcome_Going or note ~= ""
	end

	rivet_follow(_115, _117, rivet_shows[1], rivet_shows[6])
	_115.BackgroundColor3 = PANEL
	_115.BackgroundTransparency = 0.3
	_115.TextColor3 = TEXT
	_115.TextScaled = true
	_115.Font = Enum.Font.BuilderSansBold
	return _115
end

function rivet_top.show_screens(gui)
	input_Hands_actions.map.Pressed:Connect(rivet_thread("`on` at screen.rivet:567", function()
		rivet_top.map_open = not rivet_top.map_open
		rivet_show(rivet_shows[13])
	end, true))

	input_Hands_actions.squads.Pressed:Connect(rivet_thread("`on` at screen.rivet:571", function()
		rivet_top.squads_open = not rivet_top.squads_open
		rivet_show(rivet_shows[14])
	end, true))

	local screengui = Instance.new("ScreenGui")
	screengui.Name = "Salient"
	screengui.ResetOnSpawn = false
	screengui.IgnoreGuiInset = false

	do
		rivet_top.lane().Parent = screengui
		rivet_top.compass().Parent = screengui
		rivet_top.field_().Parent = screengui
		rivet_top.down_screen().Parent = screengui

		local function _118()
			if Soldier.record.life == 0 or rivet_top.squads_open then
				rivet_top.deploy_screen().Parent = screengui
			end
		end

		rivet_remake(screengui, _118, rivet_shows[14], rivet_shows[24])

		local function _119()
			if rivet_top.map_open or Soldier.record.life == 0 then
				rivet_top.map_screen().Parent = screengui
			end
		end

		rivet_remake(screengui, _119, rivet_shows[13], rivet_shows[24])
		rivet_top.notice().Parent = screengui
	end

	screengui.Parent = gui
end

function rivet_top.follow_camera()
	local camera = workspace.CurrentCamera

	if camera == nil then
		return
	end

	rivet_top.heading = bearing(camera.CFrame.LookVector)
	rivet_show(rivet_shows[11])
	local root
	local it______________________________
	local it_____________________________ = Players.LocalPlayer

	if it_____________________________ ~= nil then
		it______________________________ = rivet_as_kids(it_____________________________.Character, rivet_kids_Character, false)
	else
		it______________________________ = nil
	end

	if it______________________________ ~= nil then
		root = rivet_child_sure(it______________________________, "HumanoidRootPart")
	else
		root = nil
	end

	if root ~= nil then
		standing = root.Position
		rivet_show(rivet_shows[12])
	end
end

do
	local function _120()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		me.CameraMode = Enum.CameraMode.LockFirstPerson
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "main.rivet:96")

		if gui == nil then
			return
		end

		rivet_top.show_screens(gui)

		input_Hands_actions.fire.Pressed:Connect(rivet_thread("`on` at main.rivet:99", function()
			rivet_top.press_trigger()
		end, true))

		input_Hands_actions.reload.Pressed:Connect(rivet_thread("`on` at main.rivet:103", function()
			remote_reload:FireServer()
		end, true))

		RunService.RenderStepped:Connect(rivet_thread("`on` at main.rivet:107", @native function(dt: number)
			rivet_top.follow_camera()
			rivet_top.pull_trigger()
			rivet_top.fly_streaks()
			rivet_top.draw_trucks(dt)
		end, true))
	end

	_120()
end

return {
	["rules"] = {
		fly_round = fly_round,
		role_free = role_free,
		GunSpec = {
			wait = GunSpec_wait,
		},
		Side = {
			North = 0,
			South = 1,
		},
		Gun = {
			Rifle = 0,
			Carbine = 1,
			Machinegun = 2,
			Marksman = 3,
			spec = Gun_spec,
		},
		Role = {
			Rifleman = 0,
			Medic = 1,
			Gunner = 2,
			Marksman = 3,
			Engineer = 4,
			Leader = 5,
			gun = Role_gun,
			most = rivet_top.Role_most,
			builds = Role_builds,
		},
		Zone = {
			Head = 0,
			Chest = 1,
			Legs = 2,
		},
	},
	["look"] = {
		side_color = side_color,
		held_color = held_color,
	},
	["map"] = {
		point_at = point_at,
		main_at = main_at,
		in_river = in_river,
		road_stops = road_stops,
		bridges = bridges,
		bridge_near = bridge_near,
		client_rays = client_rays,
		ground_under = rivet_top.ground_under,
	},
	["near"] = {},
	["ranks"] = {},
	["controls"] = {},
	["trucks"] = {
		drive = drive,
		settle = settle,
		draw_trucks = rivet_top.draw_trucks,
	},
	["bases"] = {
		Kind = {
			Sandbags = 0,
			Wall = 1,
			Ammo = 2,
			cost = Kind_cost,
		},
	},
	["squads"] = {},
	["front"] = {},
	["wounds"] = {},
	["guns"] = {
		fly_streaks = rivet_top.fly_streaks,
		pull_trigger = rivet_top.pull_trigger,
		press_trigger = rivet_top.press_trigger,
	},
	["army"] = {
		Life = {
			Waiting = 0,
			Alive = 1,
			Down = 2,
		},
		Spawn = {
			Main = 0,
			Rally = 1,
			Radio = 2,
		},
		Doing = {
			Nothing = 0,
			Reviving = 1,
			Bandaging = 2,
			Digging = 3,
		},
	},
	["spawns"] = {},
	["screen"] = {
		bearing = bearing,
		off_heading = off_heading,
		show_screens = rivet_top.show_screens,
		follow_camera = rivet_top.follow_camera,
	},
}
