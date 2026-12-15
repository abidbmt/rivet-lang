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
	local map, files, shift = "1 0 1824 3036 1846 0 1848 1805 1858 2387 1866 3569 1882 3580 1894 30 1895 37 1896 38 1897 37 1898 39 1899 37 1900 40 1901 37 1902 41 1903 37 1904 30 1906 47 1907 57 1908 47 1910 63 1911 72 1912 73 1913 72 1914 74 1915 72 1916 75 1917 72 1918 76 1919 72 1920 63 1923 82 1924 83 1925 82 1926 84 1927 82 1928 85 1929 82 1930 63 1933 94 1934 63 1937 109 1938 63 1940 161 1941 162 1942 163 1943 162 1945 369 1946 370 1947 371 1950 374 1961 371 1963 516 1964 525 1965 526 1966 527 1967 528 1968 529 1969 530 1970 531 1971 532 1973 534 1974 535 1975 536 1976 535 1977 537 1978 535 1979 534 1981 548 1982 549 1983 548 1985 567 1986 568 1987 569 1988 568 1989 570 1990 568 1991 571 1992 568 1993 572 1994 568 1995 573 1996 568 1997 567 1999 577 2000 578 2001 579 2002 578 2003 580 2004 578 2005 577 2007 596 2008 597 2009 596 2011 601 2012 602 2014 604 2015 605 2018 608 2019 609 2020 608 2022 613 2023 614 2024 615 2026 617 2027 618 2028 619 2029 621 2033 622 2037 626 2038 622 2040 629 2041 630 2052 629 2054 933 2056 935 2057 936 2060 937 2063 940 2069 941 2070 942 2071 943 2072 944 2073 945 2074 944 2076 949 2077 950 2083 951 2084 950 2086 1176 2087 1177 2089 1179 2090 1180 2092 1181 2093 1182 2095 1184 2096 1185 2097 1186 2103 1179 2105 1239 2106 1240 2107 1241 2109 1243 2110 1244 2112 1246 2114 1248 2117 1251 2118 1252 2119 1253 2120 1254 2121 1253 2123 1258 2124 1259 2126 1261 2129 1262 2130 1263 2132 1265 2133 1266 2137 1270 2143 1271 2144 1270 2146 1475 2147 1476 2148 1477 2149 1478 2150 1479 2151 1480 2152 1481 2153 1482 2155 1484 2156 1485 2158 1486 2159 1487 2160 1488 2161 1489 2162 1490 2163 1491 2164 1492 2165 1493 2166 1494 2167 1486 2169 1497 2171 1498 2172 1499 2173 1500 2174 1501 2175 1502 2176 1503 2177 1504 2178 1505 2179 1497 2182 1508 2183 1485 2184 1511 2185 1485 2187 1514 2188 1516 2190 1517 2191 1518 2193 1520 2194 1521 2195 1522 2205 1523 2206 1524 2208 1525 2213 1526 2215 1528 2217 1525 2220 1532 2223 1533 2224 1534 2225 1535 2227 1537 2228 1538 2233 1542 2244 1544 2245 1545 2255 1546 2256 1547 2261 1515 2268 1552 2269 1553 2270 1555 2276 1557 2279 1558 2280 1559 2282 1561 2283 1562 2284 1563 2285 1564 2286 1565 2287 1566 2290 1569 2292 1571 2293 1572 2294 1573 2295 1574 2298 1577 2301 1578 2305 1582 2306 1583 2316 1584 2318 1585 2322 1588 2325 1592 2326 1593 2339 1595 2340 1596 2346 1597 2347 1598 2349 1600 2353 1643 2354 1649 2355 1650 2356 1649 2357 1651 2358 1649 2359 1652 2360 1649 2361 1643 2364 1674 2365 1643 2367 2063 2369 2065 2370 2066 2374 2065 2378 2302 2380 2304 2381 2306 2385 2305 2391 2317 2402 2318 2412 2319 2422 2320 2429 2321 2440 2883 2441 2884 2442 2885 2443 2886 2444 2887 2445 2888 2446 2889 2447 2890 2448 2891 2449 2892 2450 2893 2451 2894 2452 2895 2453 2898 2456 2901 2460 2902 2465 2903 2469 2901 2471 2907 2472 2908 2473 2909 2479 2911 2486 2912 2487 2913 2489 2915 2490 2916 2492 2918 2493 2919 2494 2920 2497 2923 2498 2924 2499 2925 2502 2928 2503 2929 2504 2930 2506 2932 2513 2938 2514 2939 2515 2940 2516 2941 2518 2943 2519 2944 2521 2945 2525 2943 2529 2948 2530 2949 2532 2950 2536 2948 2537 2955 2538 2956 2539 2957 2540 2958 2542 2960 2543 2961 2545 2963 2546 2964 2547 2965 2550 2968 2551 2965 2553 2971 2554 2972 2556 2974 2557 2975 2560 2978 2561 2979 2563 2981 2564 2982 2567 2985 2568 2986 2569 2987 2570 2988 2576 2989 2577 2990 2578 2991 2579 2992 2580 2993 2581 2994 2584 2997 2585 2998 2588 3244 2596 3337 2597 3338 2598 3337 2600 3347 2601 3348 2602 3349 2603 3350 2606 3351 2609 3354 2612 3351 2614 3359 2615 3360 2616 3361 2619 3360 2621 3385 2622 3386 2623 3387 2624 3388 2626 3391 2627 3392 2628 3391 2630 3396 2631 3397 2633 3399 2634 3400 2637 3403 2638 3400 2640 3407 2641 3408 2642 3407 2644 3411 2645 3412 2646 3413 2647 3414 2648 3415 2649 3416 2650 3417 2652 3418 2653 3419 2660 3412 2661 3419 2663 3423 2664 3424 2665 3425 2666 3426 2667 3427 2668 3428 2669 3429 2670 3430 2671 3431 2672 3424 2673 3423 2675 3435 2676 3436 2677 3437 2678 3438 2679 3439 2680 3440 2681 3441 2682 3442 2683 3443 2685 3444 2686 3445 2693 3436 2694 3445 2696 3451 2697 3452 2700 3453 2701 3454 2703 3456 2705 3457 2706 3458 2707 3459 2709 3460 2714 3461 2716 3462 2717 3463 2723 3465 2725 3466 2727 3467 2733 3468 2742 3469 2743 3465 2746 3472 2749 3457 2759 3476 2762 3452 2763 3476 2765 3481 2766 3482 2767 3484 2768 3485 2769 3486 2770 3487 2771 3488 2772 3489 2773 3490 2774 3491 2775 3492 2776 3484 2777 3482 2779 3496 2780 3497 2783 3498 2789 3499 2790 3500 2791 3501 2792 3502 2794 3504 2796 3505 2803 3508 2807 3509 2813 3512 2817 3513 2823 3516 2825 3517 2832 3498 2835 3497 2836 3498 2838 3524 2839 3525 2845 3526 2846 3525 2848 3529 2849 3530 2850 3531 2851 3530 2853 3534 2854 3535 2855 3536 2856 3535 2857 3537 2858 3535 2859 3538 2860 3535 2861 3539 2862 3535 2863 3534 2865 3543 2866 3544 2867 3545 2868 3544 2869 3546 2870 3544 2871 3547 2872 3544 2873 3543 2875 3551 2876 3552 2877 3553 2878 3552 2880 3591 2894 3603 2908 3616 2922 3625 2936 3557 2937 3558 2948 3559 2951 3560 2958 3561 2961 3562 2967 3563 2976 3564 2977 3561 2981 3560 2982 3568 2983 3575 2986 3559 2987 3578 2990 3579 2991 3580 2994 3578 2995 3583 2996 3584 2997 3585 2998 3586 2999 3587 3001 3588 3007 3589 3008 3590 3010 3591 3024 3592 3025 3593 3026 3590 3029 3596 3032 3583 3034 3599 3036 3600 3037 3601 3038 3602 3039 3603 3053 3604 3055 3605 3064 3606 3065 3607 3066 3599 3069 3610 3071 3611 3073 3612 3078 3613 3079 3614 3081 3615 3086 3616 3100 3617 3101 3618 3102 3619 3103 3610 3106 3622 3108 3623 3109 3624 3110 3625 3124 3626 3125 3622 3128 3629 3129 3630 3132 3558 3133 3630 3135 3634 3136 3635 3137 3637 3138 3638 3139 3639 3140 3640 3142 3641 3148 3642 3149 3643 3155 3645 3157 3646 3159 3647 3162 3649 3163 3650 3166 3653 3167 3654 3174 3658 3176 3659 3179 3661 3180 3662 3187 3666 3189 3667 3192 3669 3193 3670 3213 3671 3214 3672 3227 3637 3228 3672 3230 3678 3231 3679 3242 3678 3244 3682 3245 3683 3248 3684 3252 3685 3256 3691 3263 3683 3264 3691 3266 3697 3267 3698 3268 3699 3269 3700 3270 3701 3272 3702 3277 3704 3278 3705 3279 3706 3281 3707 3283 3709 3284 3710 3287 3698 3288 3710 3290 3715 3291 3716 3292 3717 3294 3719 3295 3720 3298 3723 3301 3724 3302 3723 3303 3725 3304 3723 3305 3726 3306 3723 3307 3720 3309 3730 3310 3731 3326 3732 3328 3734 3329 3735 3330 3736 3331 3737 3335 3741 3336 3737 3338 3744 3339 3745 3340 3747 3344 3748 3345 3749 3347 3750 3349 3752 3350 3753 3351 3754 3353 3756 3357 3747 3358 3756 3360 3763 3361 3764 3362 3766 3364 3767 3370 3768 3372 3769 3375 3771 3376 3772 3379 3775 3381 3777 3383 3778 3388 3781 3391 3782 3392 3783 3393 3784 3394 3785 3395 3786 3396 3787 3397 3788 3398 3782 3399 3791 3401 3792 3403 3794 3404 3795 3407 3781 3408 3799 3410 3801 3412 3802 3414 3803 3417 3809 3418 3810 3427 3815 3428 3816 3431 3818 3432 3819 3435 3822 3437 3823 3440 3825 3441 3826 3448 3830 3450 3831 3454 3833 3455 3834 3465 3838 3467 3840 3469 3841 3472 3843 3473 3844 3479 3766 3480 3844 3482 3850 3483 3851 3484 3852 3485 3853 3486 3854 3487 3855 3488 3856 3489 3857 3490 3858 3491 3859 3492 3860 3494 3861 3495 3862 3502 3851 3503 3862 3505 3867 3506 3868 3507 3870 3508 3871 3515 3873 3516 3874 3517 3875 3520 3878 3521 3879 3522 3880 3525 3883 3526 3884 3528 3886 3530 3887 3543 3890 3545 3891 3551 3894 3555 3895 3561 3898 3565 3899 3571 3902 3573 3903 3584 3906 3585 3907 3586 3870 3587 3907 3589 3911 3590 3912 3593 3913 3594 3912 3595 3914 3596 3912 3598 3915 3599 3912 3600 3911 3602 3919 3603 3920 3606 3921 3615 3922 3616 3923 3618 3924 3623 3925 3624 3926 3625 3927 3626 3928 3627 3929 3628 3920 3629 3919 3631 3933 3632 3934 3633 3935 3637 3938 3638 3939 3642 3942 3648 3943 3649 3944 3650 3945 3651 3946 3653 3948 3655 3949 3661 3952 3663 3953 3668 3956 3671 3942 3674 3961 3675 3962 3681 3963 3683 3965 3700 3966 3705 4067 3707 4068 3708 4069 3709 4070 3710 4071 3716 4072 3718 4074 3719 4075 3722 4078 3723 4079 3726 4082 3727 4083 3728 4084 3729 4085 3730 4086 3737 0", {"rules.rivet", 0, "look.rivet", 512, "map.rivet", 550, "near.rivet", 966, "ranks.rivet", 1098, "controls.rivet", 1142, "rivet/note.rivet", 1175, "trucks.rivet", 1189, "bases.rivet", 1625, "squads.rivet", 1966, "front.rivet", 2307, "wounds.rivet", 2497, "guns.rivet", 2683, "army.rivet", 2999, "spawns.rivet", 3235, "rivet/time.rivet", 3335, "screen.rivet", 3367, "main.rivet", 3975}, debug.info(1, "l") - 12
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

function rivet_top.Role_all()
	return {0, 1, 2, 3, 4, 5}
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

function rivet_top.Kind_all()
	return {0, 1, 2}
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
			for _, kind: number in rivet_top.Kind_all() do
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
		for _, role: number in rivet_top.Role_all() do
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
			all = rivet_top.Role_all,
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
			all = rivet_top.Kind_all,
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
