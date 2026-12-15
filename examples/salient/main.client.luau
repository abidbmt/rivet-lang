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
	local map, files, shift = "1 0 1880 3008 1902 0 1904 1795 1914 2398 1922 3832 1938 3843 1950 26 1951 33 1952 34 1953 33 1954 35 1955 33 1956 36 1957 33 1958 37 1959 33 1960 26 1962 43 1963 53 1964 43 1966 59 1967 68 1968 69 1969 68 1970 70 1971 68 1972 71 1973 68 1974 72 1975 68 1976 59 1979 78 1980 79 1981 78 1982 80 1983 78 1984 81 1985 78 1986 59 1989 90 1990 59 1992 153 1993 154 1994 155 1995 154 1997 361 1998 362 1999 363 2002 366 2013 363 2015 508 2016 517 2017 518 2018 519 2019 520 2020 521 2021 522 2022 523 2023 524 2025 526 2026 527 2027 528 2028 527 2029 529 2030 527 2031 526 2033 540 2034 541 2035 540 2037 559 2038 560 2039 561 2040 560 2041 562 2042 560 2043 563 2044 560 2045 564 2046 560 2047 565 2048 560 2049 559 2051 569 2052 570 2053 571 2054 570 2055 572 2056 570 2057 569 2059 588 2060 589 2061 588 2063 593 2064 594 2066 596 2067 597 2070 600 2071 601 2072 600 2074 605 2075 606 2076 607 2078 609 2079 610 2080 611 2081 613 2085 614 2089 618 2090 614 2092 621 2093 622 2104 621 2106 921 2108 923 2109 924 2112 925 2115 928 2121 929 2122 930 2123 931 2124 932 2125 933 2126 932 2128 937 2129 938 2135 939 2136 938 2138 1164 2139 1165 2141 1167 2142 1168 2144 1169 2145 1170 2147 1172 2148 1173 2149 1174 2155 1167 2157 1227 2158 1228 2159 1229 2161 1231 2162 1232 2164 1234 2166 1236 2169 1239 2170 1240 2171 1241 2172 1242 2173 1241 2175 1246 2176 1247 2178 1249 2181 1250 2182 1251 2184 1253 2185 1254 2189 1258 2195 1259 2196 1258 2198 1469 2199 1470 2200 1471 2201 1472 2202 1473 2203 1474 2204 1475 2205 1476 2207 1478 2208 1479 2210 1480 2211 1481 2212 1482 2213 1483 2214 1484 2215 1485 2216 1486 2217 1487 2218 1488 2219 1480 2221 1491 2223 1492 2224 1493 2225 1494 2226 1495 2227 1496 2228 1497 2229 1498 2230 1499 2231 1491 2234 1502 2235 1479 2236 1505 2237 1479 2239 1508 2240 1510 2242 1511 2243 1512 2245 1514 2246 1515 2247 1516 2257 1517 2258 1518 2260 1519 2265 1520 2267 1522 2269 1519 2272 1526 2275 1527 2276 1528 2277 1529 2279 1531 2280 1532 2285 1536 2296 1538 2297 1539 2307 1540 2308 1541 2313 1509 2320 1546 2321 1547 2322 1549 2328 1551 2331 1552 2332 1553 2334 1555 2335 1556 2336 1557 2337 1558 2338 1559 2339 1560 2342 1563 2344 1565 2345 1566 2346 1567 2347 1568 2350 1571 2353 1572 2357 1576 2358 1577 2368 1578 2370 1579 2374 1582 2377 1586 2378 1587 2391 1589 2392 1590 2398 1591 2399 1592 2401 1594 2405 1637 2406 1643 2407 1644 2408 1643 2409 1645 2410 1643 2411 1646 2412 1643 2413 1637 2415 2073 2417 2075 2418 2076 2422 2075 2426 2313 2428 2315 2429 2317 2433 2316 2439 2328 2450 2329 2461 2330 2472 2331 2480 2332 2491 2855 2492 2856 2493 2857 2494 2858 2495 2859 2496 2860 2497 2861 2498 2862 2499 2863 2500 2864 2501 2865 2502 2866 2503 2867 2504 2870 2507 2873 2511 2874 2516 2875 2520 2873 2522 2879 2523 2880 2524 2881 2530 2883 2537 2884 2538 2885 2540 2887 2541 2888 2543 2890 2544 2891 2545 2892 2548 2895 2549 2896 2550 2897 2553 2900 2554 2901 2555 2902 2557 2904 2564 2910 2565 2911 2566 2912 2567 2913 2569 2915 2570 2916 2572 2917 2576 2915 2580 2920 2581 2921 2583 2922 2587 2920 2588 2927 2589 2928 2590 2929 2591 2930 2593 2932 2594 2933 2596 2935 2597 2936 2598 2937 2601 2940 2602 2937 2604 2943 2605 2944 2607 2946 2608 2947 2611 2950 2612 2951 2614 2953 2615 2954 2618 2957 2619 2958 2620 2959 2621 2960 2627 2961 2628 2962 2629 2963 2630 2964 2631 2965 2632 2966 2635 2969 2636 2970 2639 3217 2648 3600 2649 3601 2650 3600 2652 3610 2653 3611 2654 3612 2655 3613 2658 3614 2661 3617 2664 3614 2666 3622 2667 3623 2668 3624 2671 3623 2673 3648 2674 3649 2675 3650 2676 3651 2678 3654 2679 3655 2680 3654 2682 3659 2683 3660 2685 3662 2686 3663 2689 3666 2690 3663 2692 3670 2693 3671 2694 3670 2696 3674 2697 3675 2698 3676 2699 3677 2700 3678 2701 3679 2702 3680 2704 3681 2705 3682 2712 3675 2713 3682 2715 3686 2716 3687 2718 3688 2724 3689 2725 3690 2726 3691 2728 3692 2734 3693 2735 3694 2736 3687 2737 3686 2739 3698 2740 3699 2742 3700 2748 3701 2750 3702 2756 3703 2757 3704 2758 3705 2759 3706 2761 3707 2762 3708 2769 3699 2770 3708 2772 3714 2773 3715 2776 3716 2782 3717 2788 3719 2790 3720 2791 3721 2792 3722 2794 3723 2799 3724 2801 3725 2802 3726 2808 3728 2810 3729 2812 3730 2818 3731 2827 3732 2828 3728 2831 3735 2834 3720 2845 3739 2852 3715 2853 3739 2855 3744 2856 3745 2861 3747 2862 3748 2864 3749 2870 3750 2872 3751 2878 3752 2880 3753 2886 3754 2887 3755 2888 3747 2889 3745 2891 3759 2892 3760 2895 3761 2901 3762 2907 3763 2913 3764 2919 3765 2925 3767 2927 3768 2939 3771 2943 3772 2949 3775 2953 3776 2959 3779 2961 3780 2972 3761 2975 3760 2976 3761 2978 3787 2979 3788 2985 3789 2986 3788 2988 3792 2989 3793 2990 3794 2991 3793 2993 3797 2994 3798 2995 3799 2996 3798 2997 3800 2998 3798 2999 3801 3000 3798 3001 3802 3002 3798 3003 3797 3005 3806 3006 3807 3007 3808 3008 3807 3009 3809 3010 3807 3011 3810 3012 3807 3013 3806 3015 3814 3016 3815 3017 3816 3018 3815 3020 3854 3034 3866 3048 3879 3062 3888 3076 3820 3077 3821 3088 3822 3091 3823 3098 3824 3101 3825 3107 3826 3116 3827 3117 3824 3121 3823 3123 3831 3124 3832 3125 3831 3128 3835 3129 3831 3132 3838 3135 3822 3136 3841 3139 3842 3145 3843 3152 3841 3153 3846 3154 3847 3155 3848 3156 3849 3157 3850 3159 3851 3165 3852 3166 3853 3168 3854 3182 3855 3183 3856 3184 3853 3187 3859 3194 3846 3196 3862 3198 3863 3199 3864 3200 3865 3201 3866 3215 3867 3217 3868 3226 3869 3227 3870 3228 3862 3231 3873 3233 3874 3235 3875 3240 3876 3241 3877 3243 3878 3248 3879 3262 3880 3263 3881 3264 3882 3265 3873 3268 3885 3270 3886 3271 3887 3272 3888 3286 3889 3287 3885 3290 3892 3291 3893 3294 3821 3295 3893 3297 3897 3298 3898 3299 3900 3300 3901 3301 3902 3302 3903 3304 3904 3310 3905 3311 3906 3317 3908 3319 3909 3321 3910 3324 3912 3325 3913 3328 3916 3329 3917 3336 3921 3338 3922 3341 3924 3342 3925 3349 3929 3351 3930 3354 3932 3355 3933 3375 3934 3376 3935 3389 3900 3390 3935 3392 3941 3393 3942 3404 3941 3406 3945 3407 3946 3410 3947 3414 3948 3418 3954 3425 3946 3426 3954 3428 3960 3429 3961 3430 3962 3431 3963 3432 3964 3434 3965 3439 3967 3441 3968 3446 3969 3448 3970 3450 3972 3451 3973 3454 3961 3455 3973 3457 3978 3458 3979 3459 3980 3461 3982 3462 3983 3465 3986 3468 3987 3469 3986 3470 3988 3471 3986 3472 3989 3473 3986 3474 3983 3476 3993 3477 3994 3493 3995 3495 3997 3496 3998 3497 3999 3498 4000 3502 4004 3503 4000 3505 4007 3506 4008 3511 4010 3526 4011 3528 4012 3535 4013 3537 4015 3538 4016 3539 4017 3541 4019 3545 4010 3546 4019 3548 4026 3549 4027 3550 4029 3552 4030 3558 4031 3567 4032 3570 4034 3571 4035 3574 4038 3576 4040 3578 4041 3583 4044 3586 4045 3587 4046 3588 4047 3589 4048 3590 4049 3591 4050 3592 4051 3593 4045 3594 4054 3596 4055 3598 4057 3599 4058 3602 4044 3603 4062 3605 4064 3607 4065 3609 4066 3610 4067 3611 4066 3614 4069 3615 4066 3620 4072 3621 4073 3630 4078 3631 4079 3634 4081 3635 4082 3638 4085 3640 4086 3643 4088 3644 4089 3651 4093 3653 4094 3657 4096 3658 4097 3669 4101 3675 4103 3677 4104 3680 4106 3681 4107 3687 4029 3688 4107 3690 4113 3691 4114 3692 4115 3694 4116 3700 4117 3701 4118 3703 4119 3709 4120 3710 4121 3711 4122 3712 4123 3714 4124 3715 4125 3722 4114 3723 4125 3725 4130 3726 4131 3727 4133 3728 4134 3735 4136 3736 4137 3737 4138 3740 4141 3741 4142 3742 4143 3745 4146 3746 4147 3748 4149 3750 4150 3768 4153 3770 4154 3780 4157 3784 4158 3790 4161 3794 4162 3800 4165 3802 4166 3814 4169 3820 4170 3825 4133 3826 4170 3828 4174 3829 4175 3832 4176 3833 4175 3834 4177 3835 4175 3837 4178 3838 4175 3839 4174 3841 4182 3842 4183 3846 4184 3855 4185 3856 4186 3858 4187 3863 4188 3864 4189 3865 4190 3866 4191 3867 4192 3868 4183 3869 4182 3871 4196 3872 4197 3873 4198 3877 4201 3878 4202 3882 4205 3888 4206 3889 4207 3890 4208 3891 4209 3893 4211 3895 4212 3901 4215 3903 4216 3908 4219 3911 4205 3914 4224 3915 4225 3921 4226 3923 4228 3940 4229 3945 4352 3947 4353 3948 4354 3949 4355 3950 4356 3956 4357 3958 4359 3959 4360 3962 4363 3963 4364 3966 4367 3967 4368 3968 4369 3969 4370 3970 4371 3977 0", {"rules.rivet", 0, "look.rivet", 504, "map.rivet", 542, "near.rivet", 954, "ranks.rivet", 1086, "controls.rivet", 1130, "rivet/note.rivet", 1163, "trucks.rivet", 1177, "bases.rivet", 1619, "squads.rivet", 1956, "front.rivet", 2318, "wounds.rivet", 2465, "guns.rivet", 2651, "army.rivet", 2971, "spawns.rivet", 3208, "played.rivet", 3308, "rivet/time.rivet", 3598, "screen.rivet", 3630, "rivet/prelude.rivet", 4238, "main.rivet", 4260}, debug.info(1, "l") - 12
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
	rivet_set(), -- north_tickets
	rivet_set(), -- south_tickets
	rivet_set(), -- ends
	rivet_set(), -- result
	rivet_set(), -- last_hit
	rivet_set(), -- hit_shown
	rivet_set(), -- hurt_from
	rivet_set(), -- hurt_shown
	rivet_set(), -- next_wave
	rivet_set(), -- heading
	rivet_set(), -- standing
	rivet_set(), -- map_open
	rivet_set(), -- squads_open
	rivet_set(), -- Point.bar
	rivet_set(), -- Point.held
	false,
	false,
	false,
	rivet_set(), -- Soldier.bandages
	rivet_set(), -- Soldier.bleeding
	rivet_set(), -- Soldier.bleeds_out
	rivet_set(), -- Soldier.doing
	rivet_set(), -- Soldier.doing_since
	rivet_set(), -- Soldier.health
	rivet_set(), -- Soldier.life
	rivet_set(), -- Soldier.magazines
	rivet_set(), -- Soldier.radio
	rivet_set(), -- Soldier.ready
	rivet_set(), -- Soldier.reloading
	rivet_set(), -- Soldier.role
	rivet_set(), -- Soldier.rounds
	rivet_set(), -- Soldier.side
	rivet_set(), -- Soldier.spawn
	rivet_set(), -- Soldier.squad
	rivet_set(), -- Soldier.truck
	rivet_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[41]) rivet_clock = nil if not ok then error(message, 0) end end)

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
					local w10 = buffer.readu8(b, at + 12)
					local v8 = w10 % 2 == 1
					local v9 = w10 // 2 == 1
					v4 = {name = v5, at = v7, down = v8, leader = v9}
				end

				v1[i3] = v4
				at += 13
			end

			local v11
			local t12 = buffer.readu8(b, at)
			at += 1

			if t12 == 1 then
				local v13 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				v11 = v13
				at += 12
			end

			local v14
			local t15 = buffer.readu8(b, at)
			at += 1

			if t15 == 1 then
				local v16 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
				v14 = v16
				at += 12
			end

			local n18
			n18, at = readuint(b, at, len)
			local v17 = table.create(n18)

			for i19 = 1, n18 do
				local v20

				do
					local v21
					v21, at = readint(b, at, len)
					local v22 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
					at += 12
					local v23
					v23, at = readint(b, at, len)
					local v24
					v24, at = readint(b, at, len)
					v20 = {id = v21, at = v22, supply = v23, threat = v24}
				end

				v17[i19] = v20
			end

			a1 = {mates = v1, mark = v11, rally = v14, bases = v17}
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
}, rivet_shows[24], rivet_shows[25], rivet_shows[26], rivet_shows[27], rivet_shows[28], rivet_shows[29], rivet_shows[30], rivet_shows[31], rivet_shows[32], rivet_shows[33], rivet_shows[34], rivet_shows[35], rivet_shows[36], rivet_shows[37], rivet_shows[38], rivet_shows[39], rivet_shows[40])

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
	rivet_show(rivet_shows[6])
end

remote_synced_north_tickets.OnClientEvent:Connect(rivet_thread("remote `synced_north_tickets`", function(...)
	synced_north_tickets(rivet_unpack.synced_north_tickets(...))
end, true))

local south_tickets: number = 250

local function synced_south_tickets(value: number)
	south_tickets = value
	rivet_show(rivet_shows[7])
end

remote_synced_south_tickets.OnClientEvent:Connect(rivet_thread("remote `synced_south_tickets`", function(...)
	synced_south_tickets(rivet_unpack.synced_south_tickets(...))
end, true))

local ends: number = (rivet_clock or workspace:GetServerTimeNow()) + 2400

local function synced_ends(value: number)
	ends = value
	rivet_show(rivet_shows[8])
end

remote_synced_ends.OnClientEvent:Connect(rivet_thread("remote `synced_ends`", synced_ends, true))
local result: {any} = Outcome_Going

local function synced_result(value: {any})
	result = value
	rivet_show(rivet_shows[9])
end

remote_synced_result.OnClientEvent:Connect(rivet_thread("remote `synced_result`", function(...)
	synced_result(rivet_unpack.synced_result(...))
end, true))

@native function rivet_top.draw_tracer(from: vector, speed: vector, fired: number, side: number)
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
		rivet_top.draw_tracer(tracer_from, tracer_speed, tracer_fired, tracer_side)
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
rivet_top.hurt_shown = (rivet_clock or workspace:GetServerTimeNow())

local function hit_mark(zone: number)
	rivet_top.last_hit = zone
	rivet_show(rivet_shows[10])
	rivet_top.hit_shown = (rivet_clock or workspace:GetServerTimeNow())
	rivet_show(rivet_shows[11])
end

remote_hit_mark.OnClientEvent:Connect(rivet_thread("remote `hit_mark`", function(...)
	hit_mark(rivet_unpack.hit_mark(...))
end, true))

local function hurt_you(from: vector)
	rivet_top.hurt_from = from
	rivet_show(rivet_shows[12])
	rivet_top.hurt_shown = (rivet_clock or workspace:GetServerTimeNow())
	rivet_show(rivet_shows[13])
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
	rivet_top.draw_tracer(from, way * spec.speed, now, me.side)
	local kick: number = if spec.auto then 0.35 else 1.6
	camera.CFrame *= CFrame.Angles(math.rad(kick), math.rad(math.random() * 0.4 - 0.2), 0)
end

function rivet_top.press_trigger()
	rivet_top.pressed = true
end

rivet_top.next_wave = (rivet_clock or workspace:GetServerTimeNow())

local function synced_next_wave(value: number)
	rivet_top.next_wave = value
	rivet_show(rivet_shows[14])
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

local function label(text: string, position: UDim2, size: UDim2, color: Color3, text_get, text_sets, color_get, color_sets)
	local _16 = Instance.new("TextLabel")

	local function _17()
		local text: string = if text_get then text_get() else text
		_16.Text = text
	end

	rivet_follow_given(_16, _17, text_sets)
	_16.Position = position
	_16.Size = size
	_16.BackgroundTransparency = 1

	local function _18()
		local color: Color3 = if color_get then color_get() else color
		_16.TextColor3 = color
	end

	rivet_follow_given(_16, _18, color_sets)
	_16.TextScaled = true
	_16.Font = Enum.Font.BuilderSansBold
	return _16
end

local function button(text: string, size: UDim2, color: Color3, text_get_, text_sets_, color_get_, color_sets_)
	local textbutton = Instance.new("TextButton")

	local function _19()
		local text: string = if text_get_ then text_get_() else text
		textbutton.Text = text
	end

	rivet_follow_given(textbutton, _19, text_sets_)
	textbutton.Size = size

	local function _20()
		local color: Color3 = if color_get_ then color_get_() else color
		textbutton.BackgroundColor3 = color
	end

	rivet_follow_given(textbutton, _20, color_sets_)
	textbutton.TextColor3 = TEXT
	textbutton.TextScaled = true
	textbutton.Font = Enum.Font.BuilderSansBold
	textbutton.AutoButtonColor = true

	do
		do
			local _21 = Instance.new("UICorner")
			_21.CornerRadius = UDim.new(0, 6)
			_21.Parent = textbutton
		end
	end

	return textbutton
end

function rivet_top.lane()
	local frame__ = panel(UDim2.new(0.5, -230, 0, 8), UDim2.new(0, 460, 0, 74))

	do
		local function _22()
			return `{north_tickets}`
		end

		label(_22(), UDim2.new(0, 6, 0, 6), UDim2.new(0, 60, 0, 30), side_color(0), _22, { rivet_shows[6] }).Parent = frame__

		local function _23()
			return `{south_tickets}`
		end

		label(_23(), UDim2.new(1, -66, 0, 6), UDim2.new(0, 60, 0, 30), side_color(1), _23, { rivet_shows[7] }).Parent = frame__

		@native local function _24()
			local function _25(point: {any}, _26)
				local frame___ = Instance.new("Frame")
				frame___.Position = UDim2.new(0, 80 + (point.index - 1) * 62, 0, 6)
				frame___.Size = UDim2.new(0, 52, 0, 30)

				local function _27()
					frame___.BackgroundColor3 = held_color(point.held)
				end

				rivet_follow(frame___, _27, rivet_shows[20])
				frame___.BorderSizePixel = 0

				do
					do
						local _28 = Instance.new("UICorner")
						_28.CornerRadius = UDim.new(0, 4)
						_28.Parent = frame___
					end

					do
						local _29 = Instance.new("Frame")
						_29.Position = UDim2.new(0, 0, 1, -5)

						local function _30()
							_29.Size = UDim2.new(math.abs(point.bar), 0, 0, 5)
						end

						rivet_follow(_29, _30, rivet_shows[19])

						local function _31()
							if point.bar >= 0 then
								_29.BackgroundColor3 = side_color(0)
							else
								_29.BackgroundColor3 = side_color(1)
							end
						end

						rivet_follow(_29, _31, rivet_shows[19])
						_29.BorderSizePixel = 0
						_29.Parent = frame___
					end

					label(`{point.index}`, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, -5), Color3.fromRGB(235, 235, 228)).Parent = frame___
				end

				frame___.Parent = frame__
				rivet_made(_26, frame___)
			end

			for _, point: {any} in points do
				rivet_row(point, _25)
			end
		end

		rivet_rows(frame__, _24, true, "flat", nil, rivet_shows[5])

		local function _32()
			return clock_to(ends, 0)
		end

		label(_32(), UDim2.new(0.5, -50, 0, 42), UDim2.new(0, 100, 0, 26), DIM, _32, { rivet_shows[8], rivet_shows[41] }).Parent = frame__
	end

	return frame__
end

local function compass_mark(text: string, at: vector, color: Color3, at_get, at_sets, color_get__, color_sets__)
	local function turn_get()
		local at: vector = if at_get then at_get() else at
		return off_heading(bearing(at - standing), rivet_top.heading)
	end

	local _33 = Instance.new("TextLabel")
	_33.Text = text

	local function _34()
		local turn: number = turn_get()
		_33.Position = UDim2.new(0.5 + turn / math.pi, -12, 0, 0)
	end

	rivet_follow_given(_33, _34, rivet_given({ rivet_shows[15], rivet_shows[16] }, at_sets))
	_33.Size = UDim2.new(0, 24, 1, 0)

	local function _35()
		local turn: number = turn_get()
		_33.Visible = math.abs(turn) < math.pi / 2
	end

	rivet_follow_given(_33, _35, rivet_given({ rivet_shows[15], rivet_shows[16] }, at_sets))
	_33.BackgroundTransparency = 1

	local function _36()
		local color: Color3 = if color_get__ then color_get__() else color
		_33.TextColor3 = color
	end

	rivet_follow_given(_33, _36, color_sets__)
	_33.TextScaled = true
	_33.Font = Enum.Font.BuilderSansBold
	return _33
end

function rivet_top.compass()
	local frame____ = panel(UDim2.new(0.5, -200, 0, 88), UDim2.new(0, 400, 0, 26))

	do
		local frame_____ = Instance.new("Frame")
		frame_____.ClipsDescendants = true
		frame_____.Size = UDim2.new(1, 0, 1, 0)
		frame_____.BackgroundTransparency = 1

		do
			local function _37()
				return standing + Vector3.new(0, 0, -1000)
			end

			compass_mark("N", _37(), TEXT, _37, { rivet_shows[16] }).Parent = frame_____

			local function _38()
				return standing + Vector3.new(1000, 0, 0)
			end

			compass_mark("E", _38(), DIM, _38, { rivet_shows[16] }).Parent = frame_____

			local function _39()
				return standing + Vector3.new(0, 0, 1000)
			end

			compass_mark("S", _39(), DIM, _39, { rivet_shows[16] }).Parent = frame_____

			local function _40()
				return standing + Vector3.new(-1000, 0, 0)
			end

			compass_mark("W", _40(), DIM, _40, { rivet_shows[16] }).Parent = frame_____

			@native local function _41()
				for _, point: {any} in points do
					local point_index: number = point.index

					local function _42()
						return held_color(point.held)
					end

					compass_mark(`{point_index}`, point_at(point_index), _42(), nil, nil, _42, { rivet_shows[20] }).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _41, rivet_shows[5])

			local function _43()
				local mark: vector? = team.mark

				if mark ~= nil then
					compass_mark("◆", mark, MARK).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _43, rivet_shows[4])

			local function _44()
				local rally: vector? = team.rally

				if rally ~= nil then
					compass_mark("R", rally, SQUAD).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _44, rivet_shows[4])

			@native local function _45()
				for _, base_: {any} in team.bases do
					local function _46()
						return side_color(Soldier.record.side)
					end

					compass_mark("B", base_.at, _46(), nil, nil, _46, { rivet_shows[37] }).Parent = frame_____
				end
			end

			rivet_remake(frame_____, _45, rivet_shows[4])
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
	local _47 = rivet_ticks[1]
	local _48, _49 = _47[1], _47[2]

	for _50 = #_48, 1, -1 do
		local _51 = UDim2.new(math.min(((rivet_clock or workspace:GetServerTimeNow()) - Soldier.record.doing_since) / rivet_top.doing_takes(Soldier.record.doing), 1), 0, 1, 0)

		if _51 ~= _49[_50] then
			_49[_50] = _51
			_48[_50].Size = _51
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _52 = rivet_ticks[2]
	local _53, _54 = _52[1], _52[2]

	for _55 = #_53, 1, -1 do
		local _56 = (rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hit_shown < 0.25

		if _56 ~= _54[_55] then
			_54[_55] = _56
			_53[_55].Visible = _56
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _57 = rivet_ticks[3]
	local _58, _59 = _57[1], _57[2]

	for _60 = #_58, 1, -1 do
		local _61 = (rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hurt_shown < 1

		if _61 ~= _59[_60] then
			_59[_60] = _61
			_58[_60].Visible = _61
		end
	end
end)

table.insert(rivet_tick_runs, @native function()
	local _62 = rivet_ticks[4]
	local _63, _64 = _62[1], _62[2]

	for _65 = #_63, 1, -1 do
		local _66 = math.min(0.7 + ((rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hurt_shown) * 1.5, 1)

		if _66 ~= _64[_65] then
			_64[_65] = _66
			_63[_65].BackgroundTransparency = _66
		end
	end
end)

function rivet_top.field_()
	local frame______ = Instance.new("Frame")
	frame______.Size = UDim2.new(1, 0, 1, 0)
	frame______.BackgroundTransparency = 1

	local function _67()
		frame______.Visible = Soldier.record.life == 1
	end

	rivet_follow(frame______, _67, rivet_shows[30])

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
					local _68 = Instance.new("Frame")

					local function _69()
						_68.Size = UDim2.new(Soldier.record.health / 100, 0, 1, 0)
					end

					rivet_follow(_68, _69, rivet_shows[29])

					local function _70()
						if Soldier.record.bleeding then
							_68.BackgroundColor3 = WARN
						else
							_68.BackgroundColor3 = GOOD
						end
					end

					rivet_follow(_68, _70, rivet_shows[25])
					_68.BorderSizePixel = 0
					_68.Parent = frame________
				end
			end

			frame________.Parent = frame_______

			local function _71()
				return if Soldier.record.bleeding then `Bleeding: hold B to bandage ({Soldier.record.bandages})` else `{rivet_show_Role(Soldier.record.role)}, {Soldier.record.bandages} bandages`
			end

			local function _72()
				return if Soldier.record.bleeding then WARN else TEXT
			end

			label(_71(), UDim2.new(0, 8, 0, 30), UDim2.new(1, -16, 0, 22), _72(), _71, { rivet_shows[24], rivet_shows[25], rivet_shows[35] }, _72, { rivet_shows[25] }).Parent = frame_______
			label("F: revive, build, load, ammo   E: truck", UDim2.new(0, 8, 0, 52), UDim2.new(1, -16, 0, 16), DIM).Parent = frame_______
		end

		frame_______.Parent = frame______
		local frame_________ = panel(UDim2.new(1, -232, 1, -86), UDim2.new(0, 220, 0, 74))

		do
			local function _73()
				return rivet_top.ammo_text()
			end

			label(_73(), UDim2.new(0, 8, 0, 6), UDim2.new(1, -16, 0, 36), Color3.fromRGB(235, 235, 228), _73, { rivet_shows[31], rivet_shows[34], rivet_shows[36] }).Parent = frame_________

			local function _74()
				return rivet_top.rivet_show_Gun(Role_gun(Soldier.record.role)) .. "   R: reload"
			end

			label(_74(), UDim2.new(0, 8, 0, 44), UDim2.new(1, -16, 0, 22), DIM, _74, { rivet_shows[35] }).Parent = frame_________
		end

		frame_________.Parent = frame______
		local frame__________ = Instance.new("Frame")
		frame__________.Position = UDim2.new(0.5, -100, 0.7, 0)
		frame__________.Size = UDim2.new(0, 200, 0, 12)
		frame__________.BackgroundColor3 = NEUTRAL
		frame__________.BorderSizePixel = 0

		local function _75()
			frame__________.Visible = Soldier.record.doing ~= 0
		end

		rivet_follow(frame__________, _75, rivet_shows[27])

		do
			do
				local _76 = Instance.new("Frame")
				local _77 = rivet_tick(rivet_ticks[1], _76, nil)

				local function _78()
					local _79
					_79 = UDim2.new(math.min(((rivet_clock or workspace:GetServerTimeNow()) - Soldier.record.doing_since) / rivet_top.doing_takes(Soldier.record.doing), 1), 0, 1, 0)
					local _80 = _77[1]

					if _80 ~= nil and _79 ~= rivet_ticks[1][2][_80] then
						rivet_ticks[1][2][_80] = _79
						_76.Size = _79
					end
				end

				rivet_follow(_76, _78, rivet_shows[27], rivet_shows[28])
				_76.BackgroundColor3 = GOOD
				_76.BorderSizePixel = 0
				_76.Parent = frame__________
			end

			local function _81()
				return rivet_top.doing_text(Soldier.record.doing)
			end

			label(_81(), UDim2.new(0, 0, -2, 0), UDim2.new(1, 0, 2, 0), Color3.fromRGB(235, 235, 228), _81, { rivet_shows[27] }).Parent = frame__________
		end

		frame__________.Parent = frame______

		do
			local _82 = Instance.new("TextLabel")
			_82.Text = "×"
			_82.Position = UDim2.new(0.5, -14, 0.5, -14)
			_82.Size = UDim2.new(0, 28, 0, 28)
			local _83 = rivet_tick(rivet_ticks[2], _82, nil)

			local function _84()
				local _85
				_85 = (rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hit_shown < 0.25
				local _86 = _83[1]

				if _86 ~= nil and _85 ~= rivet_ticks[2][2][_86] then
					rivet_ticks[2][2][_86] = _85
					_82.Visible = _85
				end
			end

			rivet_follow(_82, _84, rivet_shows[11])
			_82.BackgroundTransparency = 1

			local function _87()
				if rivet_top.last_hit == 0 then
					_82.TextColor3 = WARN
				else
					_82.TextColor3 = TEXT
				end
			end

			rivet_follow(_82, _87, rivet_shows[10])
			_82.TextScaled = true
			_82.Font = Enum.Font.BuilderSansBold
			_82.Parent = frame______
		end

		do
			local _88 = Instance.new("TextLabel")
			_88.Text = "▲"

			local function _89()
				_88.Position = rivet_top.hurt_mark()
			end

			rivet_follow(_88, _89, rivet_shows[12], rivet_shows[15], rivet_shows[16])
			_88.Size = UDim2.new(0, 30, 0, 30)
			_88.AnchorPoint = Vector2.new(0.5, 0.5)

			local function _90()
				_88.Rotation = math.deg(rivet_top.hurt_turn())
			end

			rivet_follow(_88, _90, rivet_shows[12], rivet_shows[15], rivet_shows[16])
			local _91 = rivet_tick(rivet_ticks[3], _88, nil)

			local function _92()
				local _93
				_93 = (rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hurt_shown < 1
				local _94 = _91[1]

				if _94 ~= nil and _93 ~= rivet_ticks[3][2][_94] then
					rivet_ticks[3][2][_94] = _93
					_88.Visible = _93
				end
			end

			rivet_follow(_88, _92, rivet_shows[13])
			_88.BackgroundTransparency = 1
			_88.TextColor3 = WARN
			_88.TextScaled = true
			_88.Parent = frame______
		end

		do
			local _95 = Instance.new("Frame")
			_95.Size = UDim2.new(1, 0, 1, 0)
			_95.BackgroundColor3 = WARN
			local _96 = rivet_tick(rivet_ticks[4], _95, nil)

			local function _97()
				local _98
				_98 = math.min(0.7 + ((rivet_clock or workspace:GetServerTimeNow()) - rivet_top.hurt_shown) * 1.5, 1)
				local _99 = _96[1]

				if _99 ~= nil and _98 ~= rivet_ticks[4][2][_99] then
					rivet_ticks[4][2][_99] = _98
					_95.BackgroundTransparency = _98
				end
			end

			rivet_follow(_95, _97, rivet_shows[13])
			_95.BorderSizePixel = 0
			_95.Parent = frame______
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

	local function _100()
		frame___________.Visible = Role_builds(me.role)
	end

	rivet_follow(frame___________, _100, rivet_shows[35])

	do
		do
			local _101 = Instance.new("UIListLayout")
			_101.Padding = UDim.new(0, 6)
			_101.Parent = frame___________
		end

		local function _102()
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

		rivet_remake(frame___________, _102, rivet_shows[35])

		local function _103()
			if me.role == 4 then
				local crate = button("Drop crate", UDim2.new(1, 0, 0, 30), Color3.fromRGB(24, 26, 30))
				crate.Parent = frame___________

				crate.Activated:Connect(rivet_thread("`on` at screen.rivet:294", function()
					remote_drop_crate:FireServer()
				end, true))
			end
		end

		rivet_remake(frame___________, _103, rivet_shows[35])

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
					local _104 = buffer.create(21)
					buffer.writeu8(_104, 0, kind)
					local _105 = root.Position + ahead * 7
					buffer.writef32(_104, 1, _105.X)
					buffer.writef32(_104, 5, _105.Y)
					buffer.writef32(_104, 9, _105.Z)
					buffer.writef64(_104, 13, math.atan2(-ahead.X, -ahead.Z))
					remote_place_piece:FireServer(_104)
				end, true))
			end
		end
	end

	return frame___________
end

function rivet_top.my_truck()
	local _106 = rivet_top.near_trucks
	local _107 = nil

	for _, t: {any} in _106 do
		if t.id == Soldier.record.truck then
			_107 = t
			break
		end
	end

	return _107
end

function rivet_top.truck_panel()
	local frame____________ = panel(UDim2.new(0.5, -130, 1, -150), UDim2.new(0, 260, 0, 54))

	do
		local function _108()
			local truck: {any}? = rivet_top.my_truck()

			if truck ~= nil then
				local _109 = truck.supply
				local _110 = math.round(math.abs(truck.speed))
				if _110 * 0 ~= 0 then rivet_whole("math.round") end
				label(`{_109} supply   {_110} studs/s`, UDim2.new(0, 8, 0, 4), UDim2.new(1, -16, 0, 26), Color3.fromRGB(235, 235, 228)).Parent = frame____________
				label("WASD to drive, E to get out", UDim2.new(0, 8, 0, 30), UDim2.new(1, -16, 0, 20), DIM).Parent = frame____________
			end
		end

		rivet_remake(frame____________, _108, rivet_shows[2], rivet_shows[40])
	end

	return frame____________
end

function rivet_top.down_screen()
	local frame_____________ = Instance.new("Frame")
	frame_____________.Size = UDim2.new(1, 0, 1, 0)
	frame_____________.BackgroundColor3 = WARN
	frame_____________.BackgroundTransparency = 0.8

	local function _111()
		frame_____________.Visible = Soldier.record.life == 2
	end

	rivet_follow(frame_____________, _111, rivet_shows[30])
	label("You are down", UDim2.new(0.5, -200, 0.35, 0), UDim2.new(0, 400, 0, 50), Color3.fromRGB(235, 235, 228)).Parent = frame_____________

	local function _112()
		return "Bleeding out in " .. clock_to(Soldier.record.bleeds_out, 0) .. ". A medic can bring you back."
	end

	label(_112(), UDim2.new(0.5, -260, 0.35, 56), UDim2.new(0, 520, 0, 30), Color3.fromRGB(235, 235, 228), _112, { rivet_shows[26], rivet_shows[41] }).Parent = frame_____________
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

	local _113 = me.spawn

	if _113 == 0 then
		return "Spawning at the main base in " .. wave
	elseif _113 == 1 then
		return "Spawning at the rally in " .. wave
	else
		return `Spawning at base {me.radio} in {wave}`
	end
end

@native function rivet_top.my_roles()
	local _114 = squad_list
	local _115 = nil

	for _, s: {any} in _114 do
		if s.id == Soldier.record.squad then
			_115 = s
			break
		end
	end

	local mine: {any} = _115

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
	local function mine_get()
		return squad.id == Soldier.record.squad
	end

	local mine: boolean = mine_get()
	local frame______________ = Instance.new("Frame")
	frame______________.Size = UDim2.new(1, 0, 0, 30)

	local function _116()
		local mine: boolean = mine_get()

		if mine then
			frame______________.BackgroundColor3 = SQUAD
		else
			frame______________.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(frame______________, _116, rivet_shows[39])
	frame______________.BackgroundTransparency = 0.4
	label(`{squad.name}  {#squad.members}/8  {squad.leader}`, UDim2.new(0, 6, 0, 2), UDim2.new(0.7, -6, 1, -4), Color3.fromRGB(235, 235, 228)).Parent = frame______________

	local function _117()
		local mine: boolean = mine_get()
		return if mine then "Leave" else "Join"
	end

	local go = button(_117(), UDim2.new(0.3, -4, 1, -4), Color3.fromRGB(24, 26, 30), _117, { rivet_shows[39] })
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
		local _118 = Instance.new("UIListLayout")
		_118.Padding = UDim.new(0, 6)
		_118.Parent = frame_______________
	end

	local function _119()
		return rivet_show_Side(me.side) .. ", " .. rivet_show_Role(me.role)
	end

	local function _120()
		return side_color(me.side)
	end

	label(_119(), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 30), _120(), _119, { rivet_shows[35], rivet_shows[37] }, _120, { rivet_shows[37] }).Parent = frame_______________
	local switch = button("Switch side", UDim2.new(1, 0, 0, 26), Color3.fromRGB(24, 26, 30))
	switch.Parent = frame_______________

	switch.Activated:Connect(rivet_thread("`on` at screen.rivet:404", function()
		remote_switch_side:FireServer()
	end, true))

	label("Squads", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 24), DIM).Parent = frame_______________

	@native local function _121()
		for _, squad: {any} in squad_list do
			rivet_top.squad_row(squad).Parent = frame_______________
		end
	end

	rivet_remake(frame_______________, _121, rivet_shows[3])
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
					local function _122()
						return if role_free(rivet_top.my_roles(), role) or role == me.role then rivet_show_Role(role) else rivet_show_Role(role) .. " (full)"
					end

					local function _123()
						return if role == me.role then SQUAD else PANEL
					end

					local take = button(_122(), UDim2.new(1, 0, 0, 26), _123(), _122, { rivet_shows[3], rivet_shows[35], rivet_shows[39] }, _123, { rivet_shows[35] })
					take.Parent = frame_______________

					take.Activated:Connect(rivet_thread("`on` at screen.rivet:442", function()
						local _124 = buffer.create(1)
						buffer.writeu8(_124, 0, role)
						remote_pick_role:FireServer(_124)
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

	local function _125()
		if team.rally ~= nil then
			local rally = button("Squad rally", UDim2.new(1, 0, 0, 26), SQUAD)
			rally.Parent = frame_______________

			rally.Activated:Connect(rivet_thread("`on` at screen.rivet:458", function()
				remote_deploy:FireServer(rivet_pack.deploy(1, 0))
			end, true))
		end
	end

	rivet_remake(frame_______________, _125, rivet_shows[4])

	@native local function _126()
		local function _127(base_: {any}, _128)
			local at = button(`Base {base_.id}, {base_.supply} supply`, UDim2.new(1, 0, 0, 26), Color3.fromRGB(24, 26, 30))
			at.Parent = frame_______________
			rivet_made(_128, at)

			at.Activated:Connect(rivet_thread("`on` at screen.rivet:466", function()
				remote_deploy:FireServer(rivet_pack.deploy(2, base_.id))
			end, true))
		end

		for _, base_: {any} in team.bases do
			rivet_row(base_, _127)
		end
	end

	rivet_rows(frame_______________, _126, true, "flat", { at = true, threat = true }, rivet_shows[4])

	local function _129()
		return rivet_top.spawn_text()
	end

	label(_129(), UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 40), TEXT, _129, { rivet_shows[14], rivet_shows[32], rivet_shows[33], rivet_shows[38], rivet_shows[41] }).Parent = frame_______________

	local function _130()
		if me.ready then
			local back = button("Hold back", UDim2.new(1, 0, 0, 26), WARN)
			back.Parent = frame_______________

			back.Activated:Connect(rivet_thread("`on` at screen.rivet:476", function()
				remote_hold_back:FireServer()
			end, true))
		end
	end

	rivet_remake(frame_______________, _130, rivet_shows[33])
	return frame_______________
end

local function map_dot(text: string, at: vector, color: Color3, size: number, at_get_, at_sets_, color_get___, color_sets___)
	local textlabel = Instance.new("TextLabel")
	textlabel.Text = text

	local function _131()
		local at: vector = if at_get_ then at_get_() else at
		textlabel.Position = rivet_top.on_map(at)
	end

	rivet_follow_given(textlabel, _131, at_sets_)
	textlabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textlabel.Size = UDim2.new(0, size, 0, size)

	local function _132()
		local color: Color3 = if color_get___ then color_get___() else color
		textlabel.BackgroundColor3 = color
	end

	rivet_follow_given(textlabel, _132, color_sets___)
	textlabel.BackgroundTransparency = 0.1
	textlabel.TextColor3 = PANEL
	textlabel.TextScaled = true
	textlabel.Font = Enum.Font.BuilderSansBold

	do
		do
			local _133 = Instance.new("UICorner")
			_133.CornerRadius = UDim.new(0.5, 0)
			_133.Parent = textlabel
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

	@native local function _134()
		local function _135(point: {any}, _136)
			local point_index_: number = point.index

			local function _137()
				return held_color(point.held)
			end

			local _138 = map_dot(`{point_index_}`, point_at(point_index_), _137(), 22, nil, nil, _137, { rivet_shows[20] })
			_138.Parent = frame_________________
			rivet_made(_136, _138)
		end

		for _, point: {any} in points do
			rivet_row(point, _135)
		end
	end

	rivet_rows(frame_________________, _134, true, "flat", { bar = true }, rivet_shows[5])

	@native local function _139()
		for _, base_: {any} in team.bases do
			local function _140()
				return side_color(me.side)
			end

			map_dot("B", base_.at, _140(), 16, nil, nil, _140, { rivet_shows[37] }).Parent = frame_________________
		end
	end

	rivet_remake(frame_________________, _139, rivet_shows[4])

	local function _141()
		local rally: vector? = team.rally

		if rally ~= nil then
			map_dot("R", rally, SQUAD, 14).Parent = frame_________________
		end
	end

	rivet_remake(frame_________________, _141, rivet_shows[4])

	local function _142()
		local mark: vector? = team.mark

		if mark ~= nil then
			map_dot("◆", mark, MARK, 16).Parent = frame_________________
		end
	end

	rivet_remake(frame_________________, _142, rivet_shows[4])

	@native local function _143()
		local function _144(mate: {any}, _145)
			local _146 = map_dot(if mate.leader then "L" else "", mate.at, if mate.down then WARN else SQUAD, 10)
			_146.Parent = frame_________________
			rivet_made(_145, _146)
		end

		for _, mate: {any} in team.mates do
			rivet_row(mate, _144)
		end
	end

	rivet_rows(frame_________________, _143, true, "flat", { name = true }, rivet_shows[4])

	local function _147()
		return standing
	end

	map_dot("▲", _147(), TEXT, 12, _147, { rivet_shows[16] }).Parent = frame_________________

	local function _148()
		return if me.role == 5 then "Click to mark the map" else ""
	end

	label(_148(), UDim2.new(0, 0, 1, -24), UDim2.new(1, 0, 0, 22), DIM, _148, { rivet_shows[35] }).Parent = frame_________________
	return frame_________________
end

function rivet_top.result_text(now: {any})
	local _149 = now[1]

	if _149 == "Going" then
		return ""
	elseif _149 == "Draw" then
		return "A draw. A new match starts soon."
	else
		local by = now[2]
		return rivet_show_Side(by) .. " wins. A new match starts soon."
	end
end

function rivet_top.notice()
	local _150 = Instance.new("TextLabel")
	_150.AutoLocalize = false
	_150.RichText = true

	local function _151()
		if result ~= Outcome_Going then
			_150.Text = rivet_rich(rivet_top.result_text(result))
		else
			_150.Text = note
		end
	end

	rivet_follow(_150, _151, rivet_shows[1], rivet_shows[9])
	_150.Position = UDim2.new(0.5, -300, 0.2, 0)
	_150.Size = UDim2.new(0, 600, 0, 34)

	local function _152()
		_150.Visible = result ~= Outcome_Going or note ~= ""
	end

	rivet_follow(_150, _152, rivet_shows[1], rivet_shows[9])
	_150.BackgroundColor3 = PANEL
	_150.BackgroundTransparency = 0.3
	_150.TextColor3 = TEXT
	_150.TextScaled = true
	_150.Font = Enum.Font.BuilderSansBold
	return _150
end

function rivet_top.show_screens(gui)
	input_Hands_actions.map.Pressed:Connect(rivet_thread("`on` at screen.rivet:567", function()
		rivet_top.map_open = not rivet_top.map_open
		rivet_show(rivet_shows[17])
	end, true))

	input_Hands_actions.squads.Pressed:Connect(rivet_thread("`on` at screen.rivet:571", function()
		rivet_top.squads_open = not rivet_top.squads_open
		rivet_show(rivet_shows[18])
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

		local function _153()
			if Soldier.record.life == 0 or rivet_top.squads_open then
				rivet_top.deploy_screen().Parent = screengui
			end
		end

		rivet_remake(screengui, _153, rivet_shows[18], rivet_shows[30])

		local function _154()
			if rivet_top.map_open or Soldier.record.life == 0 then
				rivet_top.map_screen().Parent = screengui
			end
		end

		rivet_remake(screengui, _154, rivet_shows[17], rivet_shows[30])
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
	rivet_show(rivet_shows[15])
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
		rivet_show(rivet_shows[16])
	end
end

do
	local function _155()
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

	_155()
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
