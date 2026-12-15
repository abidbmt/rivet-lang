--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 2096 1248 2108 1278 2116 0 2118 3907 2134 49 2135 63 2138 64 2139 63 2140 65 2141 63 2142 49 2144 243 2145 297 2146 298 2147 297 2148 307 2149 297 2150 316 2151 297 2152 325 2153 297 2154 334 2155 297 2156 344 2157 297 2158 352 2159 297 2160 360 2161 297 2162 369 2163 297 2164 376 2165 297 2166 388 2167 297 2168 396 2169 297 2170 408 2171 297 2172 420 2173 297 2174 429 2175 297 2176 441 2177 297 2178 450 2179 297 2180 460 2181 297 2182 469 2183 297 2184 483 2185 297 2186 491 2187 297 2188 500 2189 297 2190 509 2191 297 2192 520 2193 297 2194 529 2195 297 2196 539 2197 297 2198 547 2199 297 2200 559 2201 297 2202 566 2203 297 2204 575 2205 297 2206 583 2207 297 2208 595 2209 297 2210 607 2211 297 2212 619 2213 297 2214 627 2215 297 2216 636 2217 297 2218 645 2219 297 2220 654 2221 297 2222 667 2223 297 2224 678 2225 297 2226 689 2227 297 2228 701 2229 297 2230 713 2231 297 2232 725 2233 297 2234 733 2235 297 2236 745 2237 297 2238 757 2239 297 2240 770 2241 297 2242 781 2243 297 2244 793 2245 297 2246 804 2247 297 2248 243 2250 992 2251 993 2252 992 2254 996 2255 997 2256 996 2258 1017 2259 1018 2260 1017 2262 1037 2263 1038 2265 1040 2266 1041 2268 1042 2269 1043 2271 1045 2272 1046 2273 1047 2279 1040 2280 1073 2282 1173 2283 1174 2284 1175 2287 1178 2288 1179 2289 1181 2290 1182 2292 1183 2303 1184 2304 1185 2305 1186 2306 1187 2307 1190 2308 1191 2309 1192 2310 1193 2312 1195 2313 1196 2322 1190 2324 1199 2325 1200 2326 1201 2331 1173 2333 1248 2334 1260 2336 1262 2337 1263 2340 1266 2341 1263 2343 1548 2344 1549 2345 1550 2358 1552 2359 1553 2360 1554 2361 1555 2362 1556 2364 1558 2365 1559 2367 1560 2368 1561 2369 1562 2370 1563 2371 1564 2372 1565 2373 1566 2374 1559 2378 1552 2380 1570 2381 1571 2385 1548 2389 1576 2390 1577 2393 1576 2395 1580 2396 1581 2402 1582 2412 1583 2415 1851 2416 1859 2417 1860 2418 1859 2419 1879 2420 1859 2421 1900 2422 1859 2423 1925 2424 1859 2425 1942 2426 1859 2427 1851 2429 2692 2430 2693 2431 2694 2432 2695 2433 2696 2434 2697 2435 2698 2436 2699 2438 2701 2439 2702 2444 2703 2446 2704 2447 2705 2448 2706 2461 2707 2462 2708 2463 2709 2464 2710 2465 2703 2469 2702 2472 2693 2474 2715 2475 2716 2479 2692 2480 2860 2481 2861 2482 2862 2483 2863 2485 2865 2486 2866 2487 2867 2488 2868 2489 2869 2490 2870 2491 2871 2492 2872 2493 2873 2494 2874 2495 2875 2496 2876 2497 2866 2498 2865 2500 2881 2501 2882 2502 2884 2506 2885 2507 2886 2508 2887 2509 2888 2511 2890 2513 2891 2518 2884 2519 2891 2521 2896 2522 2897 2523 2899 2527 2900 2528 2901 2529 2902 2530 2903 2533 2899 2534 2903 2536 2907 2537 2908 2538 2910 2542 2911 2543 2912 2544 2913 2547 2910 2548 2913 2550 2917 2551 2918 2552 2920 2555 2921 2556 2920 2557 2922 2558 2920 2559 2923 2560 2920 2561 2924 2562 2920 2563 2925 2564 2920 2565 2918 2567 2930 2568 2931 2569 2932 2570 2933 2571 2934 2572 2935 2574 2937 2575 2938 2585 2939 2586 2940 2589 2943 2590 2945 2591 2946 2592 2947 2593 2948 2594 2949 2596 2951 2597 2952 2599 2953 2600 2954 2602 2955 2611 2956 2612 2957 2613 2958 2614 2959 2615 2952 2618 2962 2619 2963 2620 2964 2621 2965 2622 2966 2624 2967 2631 2968 2632 2969 2635 2970 2640 2971 2641 2972 2642 2969 2646 2962 2649 2945 2650 2977 2652 2979 2653 2980 2654 2981 2656 2982 2657 2983 2658 2984 2659 2985 2661 2987 2662 2988 2663 2989 2666 2991 2667 2992 2674 3065 2675 3066 2677 3068 2678 3069 2681 3072 2682 3073 2685 3076 2686 3077 2689 3080 2690 3081 2693 3084 2694 3085 2697 3088 2698 3089 2701 3092 2702 3093 2705 3096 2707 3098 2708 3099 2709 3098 2710 3100 2711 3098 2712 3101 2713 3098 2714 3102 2715 3098 2716 3103 2717 3098 2718 3104 2719 3098 2720 3105 2721 3098 2722 3106 2723 3098 2724 3107 2725 3098 2726 3108 2727 3098 2728 3109 2729 3098 2730 3110 2731 3098 2732 3111 2733 3098 2734 3112 2735 3098 2736 3113 2737 3098 2738 3114 2739 3098 2740 3115 2741 3098 2742 3116 2743 3098 2744 3117 2745 3098 2746 3118 2747 3098 2748 3119 2749 3098 2750 3120 2751 3098 2752 3121 2753 3098 2754 3122 2755 3098 2756 3123 2757 3098 2758 3124 2759 3098 2760 3125 2761 3098 2762 3126 2763 3098 2764 3127 2765 3098 2766 3128 2767 3098 2768 3129 2769 3098 2770 3130 2771 3098 2772 3131 2773 3098 2774 3132 2775 3098 2776 3133 2777 3098 2778 3134 2779 3098 2780 3135 2781 3098 2782 3136 2783 3098 2784 3137 2785 3098 2786 3138 2787 3098 2788 3139 2789 3098 2790 3140 2791 3098 2792 3141 2793 3098 2794 3142 2795 3098 2796 3143 2797 3098 2798 3144 2799 3098 2800 3096 2802 3428 2803 3429 2804 3430 2805 3429 2806 3431 2807 3429 2808 3428 2810 3436 2811 3437 2812 3438 2813 3437 2814 3439 2815 3437 2816 3440 2817 3437 2818 3441 2819 3437 2820 3436 2822 3447 2823 3448 2824 3449 2825 3448 2826 3450 2827 3448 2828 3451 2829 3448 2830 3447 2832 3647 2833 3648 2834 3649 2836 3651 2837 3652 2840 3655 2841 3656 2842 3657 2844 3659 2845 3660 2846 3661 2847 3662 2850 3665 2851 3662 2853 3671 2854 3672 2855 3673 2858 3676 2859 3677 2861 3678 2862 3679 2863 3680 2864 3679 2866 3760 2867 3761 2868 3760 2870 3765 2871 3766 2872 3765 2874 3774 2875 3775 2876 3776 2877 3777 2878 3778 2879 3779 2880 3780 2881 3781 2882 3791 2883 3792 2884 3793 2885 3794 2886 3795 2888 3797 2889 3798 2890 3799 2891 3800 2892 3801 2893 3802 2895 3803 2896 3804 2902 3806 2903 3807 2904 3808 2905 3809 2907 3810 2908 3811 2915 3806 2917 3814 2919 3815 2920 3816 2921 3817 2922 3818 2923 3819 2924 3820 2925 3821 2926 3814 2930 3798 2931 3814 2933 3826 2934 3827 2935 3828 2936 3829 2937 3831 2938 3832 2939 3833 2940 3834 2941 3835 2943 3836 2944 3837 2946 3838 2947 3839 2949 3840 2954 3841 2955 3842 2956 3843 2957 3844 2958 3845 2959 3837 2962 3848 2964 3849 2965 3850 2966 3851 2968 3852 2973 3853 2974 3854 2975 3855 2976 3856 2977 3857 2978 3848 2981 3860 2988 3861 2995 3862 3005 3831 3006 3862 3008 3866 3009 3867 3013 3870 3014 3871 3015 3873 3016 3874 3018 3875 3027 3876 3029 3877 3030 3878 3036 3880 3038 3881 3039 3882 3040 3883 3041 3884 3043 3885 3048 3886 3049 3887 3050 3888 3051 3889 3052 3890 3053 3880 3057 3894 3058 3895 3062 3898 3063 3895 3065 3901 3066 3902 3067 3904 3068 3905 3069 3906 3070 3907 3071 3908 3072 3909 3073 3910 3074 3911 3076 3914 3077 3915 3078 3916 3084 3920 3085 3916 3087 3923 3088 3924 3094 3926 3095 3927 3098 3930 3100 3927 3102 3933 3103 3934 3109 3936 3110 3937 3111 3936 3112 3938 3128 3939 3129 3938 3130 3941 3131 3938 3132 3936 3133 3934 3135 3945 3136 3946 3137 3947 3138 3948 3139 3949 3140 3950 3141 3951 3143 3952 3149 3954 3155 3955 3163 3957 3165 3958 3166 3959 3168 3960 3173 3961 3174 3962 3175 3963 3176 3957 3179 3966 3185 3967 3191 3969 3193 3970 3198 3966 3199 3974 3200 3975 3201 3976 3202 3977 3203 3978 3204 3979 3206 3980 3207 3981 3214 3983 3216 3984 3223 3974 3225 3988 3227 3989 3228 3990 3229 3991 3231 3992 3251 3993 3252 3994 3253 3995 3254 3988 3257 3998 3258 3999 3259 4000 3260 4001 3262 4002 3267 4003 3268 4004 3269 4005 3271 4006 3276 3998 3277 4009 3278 4010 3279 4011 3280 4012 3281 4013 3282 4014 3283 4015 3284 4016 3286 4017 3291 4009 3293 4020 3294 4021 3300 4022 3313 4024 3314 4025 3315 4026 3318 4028 3322 4032 3323 4033 3329 4034 3330 4035 3334 3946 3335 4035 3337 4040 3338 4041 3342 4042 3344 4043 3345 4044 3347 4045 3352 4046 3353 4047 3354 4048 3355 4049 3356 4042 3359 4052 3360 4053 3361 4054 3362 4055 3363 4056 3364 4057 3365 4058 3366 4059 3368 4060 3373 4052 3375 4063 3376 4064 3381 4041 3382 4064 3384 4069 3385 4070 3386 4071 3387 4072 3388 4073 3389 4074 3390 4075 3391 4076 3392 4077 3393 4070 3394 4069 3396 4081 3397 4082 3398 4084 3399 4085 3400 4086 3401 4087 3402 4088 3403 4089 3405 4090 3411 4091 3412 4092 3418 4093 3426 4094 3432 4096 3434 4097 3435 4098 3437 4099 3442 4100 3443 4101 3444 4102 3445 4096 3448 4105 3449 4106 3450 4107 3451 4108 3452 4109 3453 4110 3454 4111 3455 4112 3456 4113 3459 4114 3462 4115 3467 4084 3468 4115 3470 4119 3471 4120 3472 4121 3473 4122 3474 4123 3476 4124 3482 4126 3484 4127 3485 4128 3486 4129 3487 4130 3488 4131 3489 4132 3490 4133 3491 4134 3492 4126 3495 4137 3496 4138 3497 4139 3498 4140 3499 4141 3500 4142 3501 4143 3502 4144 3503 4145 3505 4146 3506 4147 3513 4137 3515 4150 3516 4151 3519 4120 3520 4151 3522 4156 3524 4157 3530 4158 3536 4160 3537 4161 3538 4162 3542 4165 3543 4166 3547 4169 3548 4170 3549 4171 3552 4174 3553 4175 3554 4176 3556 4178 3557 4179 3558 4180 3561 4183 3562 4184 3565 4187 3566 4188 3570 4192 3576 4193 3577 4194 3578 4195 3579 4196 3581 4198 3583 4199 3584 4200 3585 4201 3586 4202 3587 4198 3590 4203 3595 4204 3596 4205 3597 4206 3598 4207 3599 4198 3603 4192 3609 0", {"items.rivet", 0, "stats.rivet", 815, "levels.rivet", 989, "rivet/note.rivet", 1036, "loot.rivet", 1050, "hero.rivet", 1226, "rivet/hits.rivet", 1767, "foes.rivet", 1828, "fight.rivet", 2769, "looks.rivet", 2857, "rivet/language.rivet", 2997, "rivet/text.rivet", 3624, "screen.rivet", 3767, "world.rivet", 4210, "main.rivet", 4358}, debug.info(1, "l") - 17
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

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}
local rivet_live = { players = {}, heard = {} }

function rivet_live.run(h: any, player: Player)
	local l = rivet_live.players[player]

	if h.live and l ~= nil and l.life ~= nil and h.lives[player] == nil then
		local life = rivet_life()
		h.lives[player] = life
		task.spawn(h.f, player, l.body, life)
	end
end

function rivet_live.stop(player: Player)
	local l = rivet_live.players[player]

	if l == nil then
		return
	end

	for _, c in l.hears do
		c:Disconnect()
	end

	table.clear(l.hears)
	local life = l.life
	l.life = nil
	l.body = nil

	if life == nil then
		return
	end

	for _, h in table.clone(rivet_live.heard) do
		local own = h.lives[player]

		if own ~= nil then
			h.lives[player] = nil
			rivet_life_end(own)
		end
	end

	rivet_life_end(life)
end

function rivet_live.begin(player: Player, l: any, body: Instance): boolean
	local humanoid = body:FindFirstChild("Humanoid")
	local root = body:FindFirstChild("HumanoidRootPart")

	if not body:IsA("Model") or humanoid == nil or not humanoid:IsA("Humanoid") or root == nil or not root:IsA("BasePart") then
		return false
	end

	for _, c in l.hears do
		c:Disconnect()
	end

	table.clear(l.hears)

	if humanoid.Health <= 0 then
		return true
	end

	local life = rivet_life()
	l.body = body
	l.life = life

	local function gone()
		if l.life == life then
			rivet_live.stop(player)
		end
	end

	table.insert(l.hears, humanoid:GetPropertyChangedSignal("Health"):Connect(function()
		if humanoid.Health <= 0 then
			gone()
		end
	end))

	table.insert(l.hears, humanoid.Died:Connect(gone))
	table.insert(l.hears, body.Destroying:Connect(gone))

	for _, h in table.clone(rivet_live.heard) do
		rivet_live.run(h, player)
	end

	return true
end

function rivet_live.start(player: Player, body: Instance?)
	rivet_live.stop(player)
	local l = rivet_live.players[player]

	if l == nil or body == nil or rivet_live.begin(player, l, body) then
		return
	end

	table.insert(l.hears, body.ChildAdded:Connect(function()
		if l.life == nil and player.Character == body then
			rivet_live.begin(player, l, body)
		end
	end))
end

function rivet_live.of(player: Player): any
	local l = rivet_live.players[player]
	return if l == nil then nil else l.life
end

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
	local l = { body = nil, life = nil, hears = {}, own = {} }
	rivet_live.players[player] = l

	table.insert(l.own, player.CharacterAdded:Connect(function(body)
		rivet_live.start(player, body)
	end))

	table.insert(l.own, player.CharacterRemoving:Connect(function(body)
		if l.body == nil or l.body == body then
			rivet_live.stop(player)
		end
	end))

	rivet_live.start(player, player.Character)
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end

	local l = rivet_live.players[player]

	if l ~= nil then
		rivet_live.stop(player)

		for _, c in l.own do
			c:Disconnect()
		end

		rivet_live.players[player] = nil
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
end

function rivet_live.spawned(): any
	return {
		Connect = function(_, f)
			local h = { f = f, lives = {}, live = true }
			table.insert(rivet_live.heard, h)

			for _, player in table.clone(rivet_in_list) do
				rivet_live.run(h, player)
			end

			return {
				Disconnect = function()
					if not h.live then
						return
					end

					h.live = false
					local i = table.find(rivet_live.heard, h)

					if i ~= nil then
						table.remove(rivet_live.heard, i)
					end

					for player, life in h.lives do
						h.lives[player] = nil
						rivet_life_end(life)
					end
				end,
			}
		end,
	}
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

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- bag_open
	rivet_set(), -- stats_open
	rivet_set(), -- picked
	rivet_set(), -- Stack.count
	rivet_set(), -- Stack.item
	rivet_set(), -- Hero.bag
	rivet_set(), -- Hero.gold
	rivet_set(), -- Hero.level
	rivet_set(), -- Hero.points
	rivet_set(), -- Vitals.fallen
	rivet_set(), -- the items of every [Stack]
	rivet_set(), -- the entries of every [Stat: int]
	rivet_set(), -- Loot.count
	rivet_set(), -- Foe.level
	rivet_set(), -- Foe.health
	rivet_set(), -- Foe.max_health
	rivet_set(), -- Foe.giant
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

rivet_watch_tag("Loot", "Part", "count", rivet_shows[14])
rivet_watch_tag("Foe", "Part", "level", rivet_shows[15])
rivet_watch_tag("Foe", "Part", "health", rivet_shows[16])
rivet_watch_tag("Foe", "Part", "max_health", rivet_shows[17])
rivet_watch_tag("Foe", "Part", "giant", rivet_shows[18])
local rivet_names_Item = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}
local rivet_names_Kind = {"BabyShroom", "Shroom", "ElderShroom", "Chicken", "Dummy"}
local rivet_names_Mood = {"Sleeping", "Idling", "Roaming", "Following", "AttackReady", "Attacking", "Resting", "Dead"}

local function rivet_Loot_item(i: Instance): any
	local v = i:GetAttribute("item")
	local c = if type(v) == "string" then table.find(rivet_names_Item, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 8
end

local function rivet_Loot_count(i: Instance): any
	local v = i:GetAttribute("count")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Foe_kind(i: Instance): any
	local v = i:GetAttribute("kind")
	local c = if type(v) == "string" then table.find(rivet_names_Kind, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Foe_level(i: Instance): any
	local v = i:GetAttribute("level")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Foe_health(i: Instance): any
	local v = i:GetAttribute("health")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Foe_max_health(i: Instance): any
	local v = i:GetAttribute("max_health")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Foe_mood(i: Instance): any
	local v = i:GetAttribute("mood")
	local c = if type(v) == "string" then table.find(rivet_names_Mood, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Foe_giant(i: Instance): any
	local v = i:GetAttribute("giant")

	if type(v) == "boolean" then
		return v
	end

	return false
end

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
local Effect_FullHeal = table.freeze({"FullHeal"})
local Effect_Gold = table.freeze({"Gold"})
local Effect_Rename = table.freeze({"Rename"})
local Effect_Lore = table.freeze({"Lore"})
local Effect_Megaphone = table.freeze({"Megaphone"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_pick_up = rivet_remotes:WaitForChild("pick_up")
local remote_yours = rivet_remotes:WaitForChild("yours")
local remote_raise = rivet_remotes:WaitForChild("raise")
local remote_equip = rivet_remotes:WaitForChild("equip")
local remote_unequip = rivet_remotes:WaitForChild("unequip")
local remote_use_item = rivet_remotes:WaitForChild("use_item")
local remote_drop_item = rivet_remotes:WaitForChild("drop_item")
local remote_go_home = rivet_remotes:WaitForChild("go_home")
local remote_leveled = rivet_remotes:WaitForChild("leveled")
local remote_said = rivet_remotes:WaitForChild("said")
local remote_struck = rivet_remotes:WaitForChild("struck")
local remote_input_Fight_attack = rivet_remotes:WaitForChild("input Fight.attack")
local rivet_reply = rivet_remotes:WaitForChild("rivet reply")
local rivet_ask

do
	local waiting, count = {}, 0

	rivet_reply.OnClientEvent:Connect(function(n: number, ok: boolean?, value: any?)
		local thread = waiting[n]
		waiting[n] = nil

		if thread ~= nil and coroutine.status(thread) == "suspended" then
			task.spawn(thread, ok, value)
		end
	end)

	function rivet_ask(remote: RemoteEvent, name: string, ...: any): any
		count += 1
		local n = count
		waiting[n] = coroutine.running()
		remote:FireServer(n, ...)
		local ok, value = coroutine.yield()

		if ok == true then
			return value
		elseif ok == false then
			error(`the server stopped in the remote \`{name}\``, 2)
		end

		error(`the server dropped this call to \`{name}\`: a value it would not take, or a call past its limit`, 2)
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

	function rivet_pack.raise(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.equip(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.unequip(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.use_item(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.drop_item(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_unpack.leveled(b, x)
		local len, at = buffer.len(b), 0
		local xn = 0
		xn += 1
		local a1 = x[xn]
		local a2
		a2, at = readint(b, at, len)
		return a1, a2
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

local rivet_aim_input = game:GetService("UserInputService")
local rivet_aim_taps = {}

local rivet_aim_dotted = false

local function rivet_aim_through(ray: Ray)
	local params = RaycastParams.new()
	local player = game:GetService("Players").LocalPlayer

	local character = player and player.Character

	if character ~= nil then
		params.FilterDescendantsInstances = { character }
	end

	local found = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)

	if found ~= nil then
		return { at = found.Position, part = found.Instance }
	end

	return { at = ray.Origin + ray.Direction * 1000, part = nil }
end

local function rivet_aim_now()
	local camera = workspace.CurrentCamera

	if rivet_aim_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_aim_input:GetMouseLocation()
		return rivet_aim_through(camera:ViewportPointToRay(mouse.X, mouse.Y))
	end

	local size = camera.ViewportSize
	return rivet_aim_through(camera:ViewportPointToRay(size.X / 2, size.Y / 2))
end

local function rivet_aim_dot()
	if rivet_aim_dotted then
		return
	end

	rivet_aim_dotted = true
	local player = game:GetService("Players").LocalPlayer

	local gui = player and player:WaitForChild("PlayerGui", math.huge)

	if gui == nil then
		return
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "Rivet aim"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true

	screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad

	rivet_aim_input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad
	end)

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1.5
	edge.Color = Color3.new(0, 0, 0)
	edge.Parent = dot
	dot.Parent = screen
	screen.Parent = gui
end

local function rivet_aims(context: InputContext, actions: { [string]: InputAction }, defs: { any })
	local out = {}
	local aims = {}

	local picked = nil

	local function shade()
		for _, a in aims do
			if a.button ~= nil then
				a.button.BackgroundTransparency = if a == (picked or aims[1]) then 0.1 else 0.45
			end
		end
	end

	for _, d in defs do
		local action = actions[d[1]]
		local text, hears, remote = d[2], d[3], d[4]
		local list = {}

		local pressed = {}

		function pressed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		out[d[1]] = pressed
		local tap = Instance.new("InputBinding")
		tap.Name = "Tap"
		tap.Type = Enum.InputBindingType.Scriptable
		tap.Parent = action
		local aim = { action = action, tap = tap }

		table.insert(aims, aim)

		action.Pressed:Connect(function()
			local t = rivet_aim_taps[action]
			rivet_aim_taps[action] = nil

			local where = if t ~= nil and os.clock() - t[2] < 0.5 then t[1] else rivet_aim_now()

			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], where)
				end
			end
		end)

		if remote ~= nil then
			if hears == "presses" then
				pressed:Connect(function(where)
					remote:FireServer(where.at, where.part)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			else
				pressed:Connect(function(where)
					remote:FireServer(true, where.at, where.part)
				end)

				action.Released:Connect(function()
					remote:FireServer(false)
				end)
			end
		end

		if text ~= nil then
			task.spawn(function()
				local holder = {}
				rivet_touch_button(text, holder)

				aim.button = holder.UIButton

				if aim.button ~= nil then
					aim.button.Activated:Connect(function()
						picked = aim
						shade()
					end)

					shade()
				end
			end)
		end
	end

	rivet_aim_input.TouchTapInWorld:Connect(function(position: Vector2, processed: boolean)
		local aim = picked or aims[1]

		if processed or aim == nil or not context.Enabled or not aim.action.Enabled then
			return
		end

		local camera = workspace.CurrentCamera
		rivet_aim_taps[aim.action] = { rivet_aim_through(camera:ScreenPointToRay(position.X, position.Y)), os.clock() }
		aim.tap:Fire(true)
		aim.tap:Fire(false)
	end)

	task.spawn(rivet_aim_dot)
	return out
end

local input_Fight, input_Fight_actions = rivet_input("Fight", {
	{ "attack", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, nil },
})

local input_Fight_aims = rivet_aims(input_Fight, input_Fight_actions, {
	{ "attack", nil, "presses", remote_input_Fight_attack },
})

local input_Menus, input_Menus_actions = rivet_input("Menus", {
	{ "bag", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonY } }, "Bag" },
	{ "stats", "Bool", { { KeyCode = Enum.KeyCode.C }, { KeyCode = Enum.KeyCode.ButtonX } }, "Stats" },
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

local rivet_shape_Stats = {}
local rivet_shape_Stack = {}

local function _1()
	return 1
end

local function _2()
	return 0
end

local function _3()
	return 0
end

local function _4()
	return 0
end

local function _5()
	return 0
end

local function _6()
	return 0
end

local function _7()
	return 0
end

local function _8()
	return 20
end

local function _9()
	return 5
end

local function _10()
	return 0.74
end

local function _11()
	return 1.035
end

local function _12()
	return 0
end

local function _13()
	return 0
end

local function _14()
	return 0
end

local function _15()
	return 75
end

local function _16()
	return 18
end

local function _17()
	return 3
end

local function _18()
	return 1
end

local function _19()
	return 1
end

local function _20()
	return 1
end

local function _21()
	return 1
end

local function _22()
	return 1
end

rivet_shape_Stats.fields = {
	{"level", "int", _1},
	{"str", "number", _2},
	{"int", "number", _3},
	{"dex", "number", _4},
	{"vit", "number", _5},
	{"damage", "number", _6},
	{"defense", "number", _7},
	{"max_health", "int", _8},
	{"max_mana", "int", _9},
	{"health_regen", "number", _10},
	{"mana_regen", "number", _11},
	{"attack_speed", "number", _12},
	{"critical_chance", "number", _13},
	{"block_chance", "number", _14},
	{"jump", "number", _15},
	{"walk_speed", "number", _16},
	{"stamina", "number", _17},
	{"luck", "number", _18},
	{"greed", "number", _19},
	{"wisdom", "number", _20},
	{"woodcutting", "number", _21},
	{"mining", "number", _22},
}

local function _23()
	return 1
end

rivet_shape_Stack.fields = {
	{"item", {cases = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}}, nil},
	{"count", "int", _23},
}

local Hero = rivet_mine("Hero", function()
	return {level = 1, exp = 0, gold = 10, points = {}, bag = {}, gear = {[0] = 40}, last_spot = nil}
end, {
	{"level", "int", nil},
	{"exp", "number", nil},
	{"gold", "int", nil},
	{"points", {key = {cases = {"Str", "Int", "Dex", "Vit", "Damage", "Defense", "MaxHealth", "MaxMana", "CriticalStrikeChance", "Jump", "Stamina", "Woodcutting", "Mining", "Luck"}}, map = "int"}, nil},
	{"bag", {list = rivet_shape_Stack}, nil},
	{"gear", {key = {cases = {"Weapon", "Head", "Upper", "Lower", "Offhand", "Ammo"}}, map = {cases = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}}}, nil},
	{"last_spot", {maybe = "Vector3"}, nil},
}, rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[12], rivet_shows[13])

local Vitals = rivet_mine("Vitals", function()
	return {stats = {level = 1, str = 0, int = 0, dex = 0, vit = 0, damage = 0, defense = 0, max_health = 20, max_mana = 5, health_regen = 0.74, mana_regen = 1.035, attack_speed = 0, critical_chance = 0, block_chance = 0, jump = 75, walk_speed = 18, stamina = 3, luck = 1, greed = 1, wisdom = 1, woodcutting = 1, mining = 1}, mana = 5, fallen = false}
end, {
	{"stats", rivet_shape_Stats, nil},
	{"mana", "number", nil},
	{"fallen", "bool", nil},
}, rivet_shows[11])

local say_in_chat

local function rivet_show_Slot(value: number)
	if value == 0 then
		return "Weapon"
	elseif value == 1 then
		return "Head"
	elseif value == 2 then
		return "Upper"
	elseif value == 3 then
		return "Lower"
	elseif value == 4 then
		return "Offhand"
	else
		return "Ammo"
	end
end

local function Effect_usable(self: {any})
	local _24 = self[1]

	if _24 == "Heal" or _24 == "FullHeal" or _24 == "Feast" or _24 == "Poison" or _24 == "Rune" then
		return true
	else
		return false
	end
end

@native local function Item_info(self: number)
	if self == 0 then
		return {name = "Basic Armor DEF Scroll (100%)", about = "A magical scroll that has the ability to increase an armor's defense.", rarity = 1, icon = "rbxassetid://2528903584", effect = {"Scroll", 2, 1}, buy = 12000, sell = 400, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 1 then
		return {name = "Basic Headgear Scroll (100%)", about = "A magical scroll that has the ability to increase a headgear's stats.", rarity = 1, icon = "rbxassetid://2528903584", effect = {"Scroll", 1, 1}, buy = 10000, sell = 700, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 2 then
		return {name = "Basic Weapon ATK Scroll (100%)", about = "A magical scroll that has the ability to increase a weapon's attack power.", rarity = 1, icon = "rbxassetid://2528903584", effect = {"Scroll", 0, 1}, buy = 15000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 3 then
		return {name = "Red RedApple", about = "A crisp red_apple fresh from the tree.", icon = "rbxassetid://4574376530", effect = {"Heal", 30, 0}, stack = 44, buy = 200, sell = 50, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 4 then
		return {name = "Arrow", about = "For shooting things.", icon = "rbxassetid://2744225103", slot = 5, gear = 9, stack = 999, buy = 10, sell = 3, rarity = 0, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 5 then
		return {name = "Chicken Egg", about = "Makes for a great breakfast.", icon = "rbxassetid://4635646183", stack = 99, buy = 150, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 6 then
		return {name = "Chicken Feather", about = "Plucked fresh from the source.", icon = "rbxassetid://4635643200", stack = 99, buy = 150, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 7 then
		return {name = "Chicken Leg", about = "A rare treat.", icon = "rbxassetid://5048073993", effect = {"Heal", 30, 0}, stack = 16, buy = 1000, sell = 250, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 8 then
		return {name = "Mushcoin", about = "The main currency of Vesteria", icon = "rbxassetid://2535600080", effect = Effect_Gold, stack = 99, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, buy = 0, sell = 0}
	elseif self == 9 then
		return {name = "Copper Axe", about = "A smelted bronze axe with a smoothed frame.", icon = "rbxassetid://5344159593", slot = 0, gear = 4, min_level = 5, damage = 6, bonus = {[11] = 7}, buy = 2000, sell = 700, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 10 then
		return {name = "Copper Ore", about = "An ore of shiny copper that is used in many recipes.", icon = "rbxassetid://5429389124", stack = 99, buy = 2500, sell = 250, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 11 then
		return {name = "Copper Pickaxe", about = "A smelted bronze pickaxe with a smoothed frame.", icon = "rbxassetid://5344159326", slot = 0, gear = 5, min_level = 5, damage = 6, bonus = {[12] = 7}, buy = 2000, sell = 700, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 12 then
		return {name = "Copper Sword", about = "A large sword forged from copper. It's not the strongest, but at least it's not falling apart.", icon = "rbxassetid://2528903917", slot = 0, gear = 0, min_level = 7, damage = 9, attack_speed = 3, buy = 2000, sell = 1000, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 13 then
		return {name = "Fresh Fish", about = "A tasty freshly-caught fish that restores 100 HP & MP.", icon = "rbxassetid://2528901664", effect = {"Heal", 100, 100}, stack = 99, buy = 300, sell = 80, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 14 then
		return {name = "Frying Pan", about = "You have to break a few eggs to make an omelette.", icon = "rbxassetid://4906325480", slot = 0, gear = 0, min_level = 6, damage = 7, attack_speed = 3, buy = 1300, sell = 400, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 15 then
		return {name = "Red Potion", about = "A vibrant potion", icon = "rbxassetid://2528902180", effect = {"Heal", 25, 0}, stack = 32, buy = 50, sell = 20, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 16 then
		return {name = "Hog Headdress", about = "Some hunters like to wear the remains of their enemies for good luck.", rarity = 1, icon = "rbxassetid://4899219006", slot = 1, gear = 7, min_level = 15, bonus = {[6] = 10, [13] = 1}, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1, buy = 0, sell = 0}
	elseif self == 17 then
		return {name = "Hog Meat", about = "Mmm, fresh hog. Restores 70 HP and boosts Attack for 3 minutes.", icon = "rbxassetid://3164395419", effect = {"Feast", 70, 4, 5, 180}, stack = 32, buy = 2000, sell = 200, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 18 then
		return {name = "Hog Tusk Dagger", about = "Not in a hog's face, but still used for stabbing.", rarity = 1, icon = "rbxassetid://4899155150", slot = 0, gear = 1, min_level = 6, damage = 4, attack_speed = 5, bonus = {[8] = 0.07}, buy = 800, sell = 160, upgrade = {}, effect = nil, stack = 1}
	elseif self == 19 then
		return {name = "Iron Ore", about = "Rock rich in iron. Somehow the exposed metal hasn't rusted.", icon = "rbxassetid://4849612961", stack = 99, buy = 150, sell = 30, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 20 then
		return {name = "Ink & Quill", about = "Add a line of custom lore description to your equipment.", rarity = 2, icon = "rbxassetid://2856319694", effect = Effect_Lore, buy = 1000000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 21 then
		return {name = "Name Tag", about = "Give a piece of equipment a special name.", rarity = 2, icon = "rbxassetid://2858147882", effect = Effect_Rename, buy = 2000000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 22 then
		return {name = "Leather Tunic", about = "A small tunic made of rough leather. Any protection is better than nothing.", icon = "rbxassetid://4054263398", slot = 2, gear = 8, min_level = 1, bonus = {[5] = 1}, buy = 50, sell = 40, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 23 then
		return {name = "Blue Potion", about = "A magical potion", icon = "rbxassetid://2528903811", effect = {"Heal", 0, 50}, stack = 32, buy = 70, sell = 30, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 24 then
		return {name = "Megaphone", about = "Send a message to all online Vesteria players.", rarity = 2, icon = "rbxassetid://3109212291", effect = Effect_Megaphone, stack = 99, buy = 2500, sell = 400, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 25 then
		return {name = "Elder Beard", about = "A beard stolen from an Elder Shroom", icon = "rbxassetid://2528901939", stack = 99, buy = 100, sell = 20, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 26 then
		return {name = "Mushroom Hat", about = "A unique mushroom-shaped hat found in the Mushroom Forest.", icon = "rbxassetid://2539157198", slot = 1, gear = 7, min_level = 5, bonus = {[9] = 10}, upgrade = {[9] = 1}, buy = 5000, sell = 1000, rarity = 0, damage = 0, attack_speed = nil, effect = nil, stack = 1}
	elseif self == 27 then
		return {name = "Red Mushroom", about = "A little red mushroom dropped by a felled Shroom", icon = "rbxassetid://2528902146", stack = 99, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, buy = 0}
	elseif self == 28 then
		return {name = "Mushroom Soup", about = "A hearty bowl of delicious mushroom soup. Fully recovers all HP and MP.", icon = "rbxassetid://3164341819", effect = Effect_FullHeal, stack = 8, buy = 50000, sell = 5000, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 29 then
		return {name = "Mushroom Spore", about = "A clump of spores dropped by a defeated Baby Shroom", icon = "rbxassetid://2538834712", stack = 99, buy = 100, sell = 10, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 30 then
		return {name = "Oak Axe", about = "A shoddy wooden axe that still gets the job done.", icon = "rbxassetid://5344158782", slot = 0, gear = 4, min_level = 1, damage = 2, bonus = {[11] = 3}, buy = 200, sell = 150, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 31 then
		return {name = "Oak Pickaxe", about = "A shoddy wooden pickaxe that still gets the job done.", icon = "rbxassetid://5344159105", slot = 0, gear = 5, min_level = 1, damage = 2, bonus = {[12] = 3}, buy = 200, sell = 150, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 32 then
		return {name = "Oak Polearm", about = "A sturdy polearm made from great oak. Great at felling large groups of monsters.", icon = "rbxassetid://2528901964", slot = 0, gear = 2, min_level = 6, damage = 11, attack_speed = 2, buy = 1500, sell = 450, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 33 then
		return {name = "Oak Wood", about = "The oak is well-known for its sturdy wood that is used in many recipes.", icon = "rbxassetid://5319820628", stack = 99, buy = 1000, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 34 then
		return {name = "Pear", about = "A ripe pear bustling with flavor.", icon = "rbxassetid://2661683979", effect = {"Feast", 50, 10, 1, 60}, stack = 44, buy = 500, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 35 then
		return {name = "Mushtown Rune", about = "A magical gemstone that can be used to return to Mushtown.", icon = "rbxassetid://2747737875", effect = {"Rune", "Mushtown"}, stack = 99, buy = 4000, sell = 300, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 36 then
		return {name = "Nilgarf Rune", about = "A magical gemstone that can be used to return to Nilgarf.", icon = "rbxassetid://3185379989", effect = {"Rune", "Nilgarf"}, stack = 99, buy = 4000, sell = 300, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 37 then
		return {name = "Rusty Dagger", about = "Give your enemies little tetanus kisses.", icon = "rbxassetid://2528902431", slot = 0, gear = 1, min_level = 6, damage = 4, attack_speed = 5, bonus = {[8] = 0.08}, buy = 1500, sell = 600, rarity = 0, upgrade = {}, effect = nil, stack = 1}
	elseif self == 38 then
		return {name = "Oak Shoulder Pads", about = "Wooden protection that's quite effective against soft targets.", icon = "rbxassetid://2528902858", slot = 2, gear = 8, min_level = 3, bonus = {[5] = 2}, buy = 400, sell = 200, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 39 then
		return {name = "Pots and Pans", about = "It might not be metal plate, but you're getting there.", icon = "rbxassetid://4778835694", slot = 2, gear = 8, min_level = 5, bonus = {[5] = 3}, buy = 2000, sell = 400, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 40 then
		return {name = "Stick", about = "A particularly crisp stick.", icon = "rbxassetid://2528902878", slot = 0, gear = 0, min_level = 1, damage = 1, attack_speed = 3, buy = 100, sell = 20, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 41 then
		return {name = "Stone Axe", about = "A sharp stone axe built on a sturdier oak frame.", icon = "rbxassetid://5344159446", slot = 0, gear = 4, min_level = 3, damage = 4, bonus = {[11] = 5}, buy = 500, sell = 300, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 42 then
		return {name = "Stone Pickaxe", about = "A sharp stone pickaxe built on a sturdier oak frame.", icon = "rbxassetid://5344159226", slot = 0, gear = 5, min_level = 3, damage = 4, bonus = {[12] = 5}, buy = 500, sell = 300, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 43 then
		return {name = "Stone", about = "A chunk of rock that is used in many recipes.", icon = "rbxassetid://5431762747", stack = 99, buy = 1000, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 44 then
		return {name = "Oak Bow", about = "For those who prefer to fight from afar.", icon = "rbxassetid://2744225022", slot = 0, gear = 3, min_level = 4, damage = 4, attack_speed = 2, buy = 900, sell = 160, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 45 then
		return {name = "Oak Club", about = "A heavy wooden club", icon = "rbxassetid://2528902806", slot = 0, gear = 0, min_level = 2, damage = 3, attack_speed = 3, buy = 200, sell = 150, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 46 then
		return {name = "Oak Dagger", about = "A small wooden blade that can be swung very quickly.", icon = "rbxassetid://2528902839", slot = 0, gear = 1, min_level = 4, damage = 3, attack_speed = 5, bonus = {[8] = 0.05}, buy = 700, sell = 160, rarity = 0, upgrade = {}, effect = nil, stack = 1}
	elseif self == 47 then
		return {name = "Old Fishing Rod", about = "An ancient rod once used to catch fish.", icon = "rbxassetid://2544830441", slot = 0, gear = 6, min_level = 3, damage = 26, buy = 400, sell = 150, rarity = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 48 then
		return {name = "Oak Sword", about = "A wooden apprentice sword.", icon = "rbxassetid://2528902907", slot = 0, gear = 0, min_level = 4, damage = 5, attack_speed = 3, buy = 800, sell = 160, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 49 then
		return {name = "Worn Boots", about = "A pair of hand-me-down leather boots to help you run longer.", icon = "rbxassetid://3377146671", slot = 3, gear = 8, min_level = 2, bonus = {[10] = 1}, buy = 8000, sell = 1500, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	else
		return {name = "Yellow Pufferfish", about = "You probably don't want to eat this fish.", icon = "rbxassetid://2539240983", effect = {"Poison", 500}, stack = 99, buy = 1000, sell = 500, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	end
end

local function exp_for_level(level: number)
	return 7 + 5 * (level - 2) + 4 * (level - 2) ^ 2
end

@native local function exp_to_next_level(level: number)
	return exp_for_level(level + 1)
end

local function stat_points(level: number)
	return 3 * (level - 1)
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
local shown: {any} = {}

@native local function yours(loot)
	if shown[loot] ~= nil then
		return
	end

	shown[loot] = true
	local info: {any} = Item_info(rivet_Loot_item(loot))
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Pick up"

	local function _25()
		local loot_count: number = rivet_Loot_count(loot)

		if loot_count > 1 then
			prompt.ObjectText = `{info.name} x{loot_count}`
		else
			prompt.ObjectText = info.name
		end
	end

	rivet_follow(prompt, _25, rivet_shows[14])
	prompt.MaxActivationDistance = 10
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.Parent = loot
	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 36, 0, 36)
	billboardgui.StudsOffset = Vector3.new(0, 1.6, 0)
	billboardgui.MaxDistance = 60

	do
		do
			local _26 = Instance.new("ImageLabel")
			_26.Size = UDim2.new(1, 0, 1, 0)
			_26.BackgroundTransparency = 1
			_26.Image = info.icon
			_26.Parent = billboardgui
		end
	end

	billboardgui.Parent = loot

	prompt.Triggered:Connect(rivet_thread("`on` at loot.rivet:149", function()
		if rivet_ask(remote_pick_up, "pick_up", loot) then
			prompt:Destroy()
		end
	end))
end

remote_yours.OnClientEvent:Connect(rivet_thread("remote `yours`", yours, true))

@native local function Hero_points_left(self: {any})
	local spent: number = 0

	for _, by: number in self.points do
		spent += by
	end

	return stat_points(self.level) - spent
end

local function leveled(who, level: number)
	say_in_chat(`{who.Name} has reached Lvl.{level}!`)
	local root
	local it_________ = rivet_as_kids(who.Character, rivet_kids_Character, false)

	if it_________ ~= nil then
		root = rivet_child_sure(it_________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local sign = Instance.new("BillboardGui")
	sign.Size = UDim2.new(0, 220, 0, 60)
	sign.StudsOffset = Vector3.new(0, 4, 0)
	sign.AlwaysOnTop = true
	sign.Adornee = root

	do
		do
			local _27 = Instance.new("TextLabel")
			_27.Size = UDim2.new(1, 0, 1, 0)
			_27.BackgroundTransparency = 1
			_27.Text = "LEVEL UP!"
			_27.TextColor3 = Color3.fromRGB(255, 219, 12)
			_27.TextStrokeTransparency = 0
			_27.Font = Enum.Font.SourceSansBold
			_27.TextScaled = true
			_27.Parent = sign
		end
	end

	sign.Parent = root

	task.delay(3, rivet_thread("`after` at hero.rivet:344", function()
		sign:Destroy()
	end, true))
end

remote_leveled.OnClientEvent:Connect(rivet_thread("remote `leveled`", function(...)
	leveled(rivet_unpack.leveled(...))
end, true))

local function said(text: string)
	say_in_chat(text)
end

remote_said.OnClientEvent:Connect(rivet_thread("remote `said`", said, true))

function say_in_chat(text: string)
	local channels = TextChatService:FindFirstChild("TextChannels")

	if channels == nil then
		return
	end

	local general = channels:FindFirstChild("RBXGeneral")

	if general ~= nil and not general:IsA("TextChannel") then
		general = nil
	end

	if general == nil then
		return
	end

	general:DisplaySystemMessage(text)
end

local function Kind_info(self: number)
	if self == 0 then
		return {name = "Baby Shroom", level = 1, health = 6, damage = 2, exp = 3, gold = 5, speed = 12, attack_range = 2.5, attack_speed = 4, size = 3, drops = {{item = 8, chance = 0.75}, {item = 29, chance = 1}, {item = 29, chance = 0.14285714285714285}, {item = 15, chance = 0.08333333333333333}, {item = 45, chance = 0.025}}, defense = 0, aggression_range = 35, resilient = false, scales = true}
	elseif self == 1 then
		return {name = "Shroom", level = 3, health = 14, damage = 4, exp = 7, gold = 10, speed = 17, attack_range = 3.4, attack_speed = 1.5, size = 5, drops = {{item = 8, chance = 0.75}, {item = 27, chance = 1}, {item = 27, chance = 0.14285714285714285}, {item = 15, chance = 0.1}, {item = 23, chance = 0.06666666666666667}, {item = 48, chance = 0.0125}, {item = 22, chance = 0.01}}, defense = 0, aggression_range = 35, resilient = false, scales = true}
	elseif self == 2 then
		return {name = "Elder Shroom", level = 5, health = 30, damage = 8, defense = 1, exp = 20, gold = 25, speed = 10, attack_range = 6, attack_speed = 3.2, size = 7, drops = {{item = 8, chance = 0.75}, {item = 25, chance = 1}, {item = 27, chance = 0.14285714285714285}, {item = 29, chance = 0.14285714285714285}, {item = 15, chance = 0.125}, {item = 23, chance = 0.08333333333333333}, {item = 2, chance = 0.025}, {item = 35, chance = 0.008333333333333333}, {item = 38, chance = 0.006666666666666667}, {item = 49, chance = 0.005}}, aggression_range = 35, resilient = false, scales = true}
	elseif self == 3 then
		return {name = "Chicken", level = 2, health = 10, damage = 10, exp = 10, gold = 10, speed = 6, attack_range = 2, attack_speed = 2, size = 2.5, drops = {{item = 5, chance = 0.5}, {item = 6, chance = 1}, {item = 7, chance = 0.7}}, defense = 0, aggression_range = 35, resilient = false, scales = true}
	else
		return {name = "Dummy", level = 1, health = 1000000000, damage = 0, exp = 1, gold = 0, speed = 0, attack_range = 0, attack_speed = 0, size = 5, drops = {}, resilient = true, scales = false, defense = 0, aggression_range = 35}
	end
end

local function struck(at: vector, damage: number, critical: boolean, blocked: boolean)
	local anchor = Instance.new("Part")
	anchor.Size = Vector3.new(0.1, 0.1, 0.1)
	anchor.CFrame = CFrame.new(at + Vector3.new(0, 2, 0))
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false

	do
		local billboardgui_ = Instance.new("BillboardGui")
		billboardgui_.Size = UDim2.new(0, 80, 0, 40)
		billboardgui_.AlwaysOnTop = true

		do
			do
				local _28 = Instance.new("TextLabel")
				_28.Size = UDim2.new(1, 0, 1, 0)
				_28.BackgroundTransparency = 1
				local _29

				if blocked then
					local _30 = math.floor(damage)
					if _30 * 0 ~= 0 then rivet_whole("math.floor") end
					_29 = `{_30} block`
				else
					local _31 = math.floor(damage)
					if _31 * 0 ~= 0 then rivet_whole("math.floor") end
					_29 = `{_31}`
				end

				_28.Text = _29
				_28.TextColor3 = if critical then Color3.fromRGB(255, 200, 40) else Color3.fromRGB(255, 255, 255)
				_28.TextStrokeTransparency = 0
				_28.Font = Enum.Font.SourceSansBold
				_28.TextScaled = true
				_28.Parent = billboardgui_
			end
		end

		billboardgui_.Parent = anchor
	end

	anchor.Parent = workspace

	task.delay(0.8, rivet_thread("`after` at foes.rivet:887", function()
		anchor:Destroy()
	end, true))
end

remote_struck.OnClientEvent:Connect(rivet_thread("remote `struck`", struck, true))
local WHITE: Color3 = Color3.fromRGB(245, 240, 230)
local INK: Color3 = Color3.fromRGB(30, 24, 20)
local BAR_BACK: Color3 = Color3.fromRGB(40, 20, 20)
local BAR: Color3 = Color3.fromRGB(220, 60, 50)

local function bit(name: string, shape, size: vector, color: Color3, at: CFrame)
	local _32 = Instance.new("Part")
	_32.Name = name
	_32.Shape = shape
	_32.Size = size
	_32.CFrame = at
	_32.Color = color
	_32.Material = Enum.Material.SmoothPlastic
	_32.Anchored = true
	_32.CanCollide = false
	_32.CanQuery = false
	_32.CanTouch = false
	return _32
end

local function shroom(d: number, cap: Color3, beard: boolean)
	local feet: CFrame = CFrame.new(0, -d / 2, 0)
	local model = Instance.new("Model")
	model.Name = "Look"

	do
		bit("Stem", Enum.PartType.Cylinder, Vector3.new(d * 0.55, d * 0.45, d * 0.45), WHITE, feet * CFrame.new(0, d * 0.28, 0) * CFrame.Angles(0, 0, math.rad(90))).Parent = model
		bit("Cap", Enum.PartType.Ball, Vector3.new(d, d * 0.6, d), cap, feet * CFrame.new(0, d * 0.65, 0)).Parent = model
		bit("Eye", Enum.PartType.Ball, Vector3.new(d * 0.1, d * 0.14, d * 0.1), INK, feet * CFrame.new(-d * 0.1, d * 0.34, -d * 0.22)).Parent = model
		bit("Eye", Enum.PartType.Ball, Vector3.new(d * 0.1, d * 0.14, d * 0.1), INK, feet * CFrame.new(d * 0.1, d * 0.34, -d * 0.22)).Parent = model

		do
			if beard then
				bit("Beard", Enum.PartType.Block, Vector3.new(d * 0.4, d * 0.25, d * 0.1), WHITE, feet * CFrame.new(0, d * 0.2, -d * 0.24)).Parent = model
			end
		end
	end

	return model
end

local function chicken(d: number)
	local feet: CFrame = CFrame.new(0, -d / 2, 0)
	local model_ = Instance.new("Model")
	model_.Name = "Look"

	do
		bit("Body", Enum.PartType.Ball, Vector3.new(d * 0.7, d * 0.6, d * 0.8), WHITE, feet * CFrame.new(0, d * 0.4, 0)).Parent = model_
		bit("Head", Enum.PartType.Ball, Vector3.new(d * 0.35, d * 0.35, d * 0.35), WHITE, feet * CFrame.new(0, d * 0.8, -d * 0.3)).Parent = model_
		bit("Comb", Enum.PartType.Block, Vector3.new(d * 0.06, d * 0.15, d * 0.2), Color3.fromRGB(220, 40, 40), feet * CFrame.new(0, d * 1, -d * 0.3)).Parent = model_
		bit("Beak", Enum.PartType.Block, Vector3.new(d * 0.1, d * 0.08, d * 0.15), Color3.fromRGB(240, 180, 40), feet * CFrame.new(0, d * 0.78, -d * 0.5)).Parent = model_
	end

	return model_
end

local function dummy(d: number)
	local feet: CFrame = CFrame.new(0, -d / 2, 0)
	local model__ = Instance.new("Model")
	model__.Name = "Look"

	do
		bit("Post", Enum.PartType.Block, Vector3.new(d * 0.15, d * 0.8, d * 0.15), Color3.fromRGB(124, 86, 56), feet * CFrame.new(0, d * 0.4, 0)).Parent = model__
		bit("Arms", Enum.PartType.Block, Vector3.new(d * 0.7, d * 0.12, d * 0.12), Color3.fromRGB(124, 86, 56), feet * CFrame.new(0, d * 0.65, 0)).Parent = model__
		bit("Head", Enum.PartType.Ball, Vector3.new(d * 0.35, d * 0.35, d * 0.35), Color3.fromRGB(214, 190, 120), feet * CFrame.new(0, d * 0.95, 0)).Parent = model__
	end

	return model__
end

local function look_of(foe)
	local d: number = foe.Size.X
	local _33 = rivet_Foe_kind(foe)

	if _33 == 0 then
		return shroom(d, Color3.fromRGB(235, 120, 110), false)
	elseif _33 == 1 then
		return shroom(d, Color3.fromRGB(200, 50, 45), false)
	elseif _33 == 2 then
		return shroom(d, Color3.fromRGB(140, 80, 50), true)
	elseif _33 == 3 then
		return chicken(d)
	else
		return dummy(d)
	end
end

do
	rivet_tag_signal("Foe", "Part", true):Connect(rivet_thread("`on` at looks.rivet:74", @native function(foe)
		local info: {any} = Kind_info(rivet_Foe_kind(foe))
		local look = look_of(foe)
		local parts: {any} = {}
		local rest: {any} = {}

		for _, child in look:GetChildren() do
			local part = child

			if not part:IsA("BasePart") then
				part = nil
			end

			if part == nil then
				continue
			end

			table.insert(parts, part)
			table.insert(rest, part.CFrame)
		end

		look.Parent = foe
		local billboardgui__ = Instance.new("BillboardGui")
		billboardgui__.Size = UDim2.new(0, 120, 0, 34)
		billboardgui__.StudsOffset = Vector3.new(0, foe.Size.Y * 0.8 + 1, 0)
		billboardgui__.MaxDistance = 80
		billboardgui__.Adornee = foe

		do
			do
				local _34 = Instance.new("TextLabel")
				_34.Size = UDim2.new(1, 0, 0, 20)
				_34.BackgroundTransparency = 1

				local function _35()
					if rivet_Foe_giant(foe) then
						_34.Text = `Lvl.{rivet_Foe_level(foe)} Giant {info.name}`
					else
						_34.Text = `Lvl.{rivet_Foe_level(foe)} {info.name}`
					end
				end

				rivet_follow(_34, _35, rivet_shows[15], rivet_shows[18])
				_34.TextColor3 = WHITE
				_34.TextStrokeTransparency = 0.3
				_34.Font = Enum.Font.SourceSansBold
				_34.TextScaled = true
				_34.Parent = billboardgui__
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 10, 0, 24)
			frame.Size = UDim2.new(1, -20, 0, 8)
			frame.BackgroundColor3 = BAR_BACK
			frame.BorderSizePixel = 0

			local function _36()
				local foe_health: number = rivet_Foe_health(foe)
				frame.Visible = foe_health < rivet_Foe_max_health(foe) and foe_health > 0
			end

			rivet_follow(frame, _36, rivet_shows[16], rivet_shows[17])

			do
				do
					local _37 = Instance.new("Frame")

					local function _38()
						_37.Size = UDim2.new(math.clamp(rivet_Foe_health(foe) / rivet_Foe_max_health(foe), 0, 1), 0, 1, 0)
					end

					rivet_follow(_37, _38, rivet_shows[16], rivet_shows[17])
					_37.BackgroundColor3 = BAR
					_37.BorderSizePixel = 0
					_37.Parent = frame
				end
			end

			frame.Parent = billboardgui__
		end

		billboardgui__.Parent = foe
		local clock: number = 0

		rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at looks.rivet:122", @native function(dt: number)
			clock += dt
			local foe_mood: number = rivet_Foe_mood(foe)
			local moving: boolean = foe_mood == 2 or foe_mood == 3
			local hop: number = if moving then math.abs(math.sin(clock * 10)) * foe.Size.Y * 0.08 else 0
			local squash: number = if foe_mood == 5 or foe_mood == 6 then 0.85 else 1
			local dead: boolean = foe_mood == 7
			local place: CFrame = foe.CFrame * CFrame.new(0, hop, 0)

			for i: number, part in parts do
				local at: CFrame = rest[i] or rivet_past_end(rest, i)
				local at_Position: vector = at.Position
				part.CFrame = place * CFrame.new(at_Position.X, at_Position.Y * squash, at_Position.Z) * at.Rotation

				if dead then
					part.Transparency = math.min(1, part.Transparency + dt)
				end
			end
		end, true)), foe)
	end, true))
end

local function language_of_locale(locale: string)
	local id: string = string.lower(locale)

	if id == "zh-cn" or string.sub(id, 1, 6) == "zh-cn-" then
		return 7
	end

	if id == "zh-hans" or string.sub(id, 1, 8) == "zh-hans-" then
		return 7
	end

	if id == "zh-sg" or string.sub(id, 1, 6) == "zh-sg-" then
		return 7
	end

	if id == "zh-tw" or string.sub(id, 1, 6) == "zh-tw-" then
		return 8
	end

	if id == "zh-hant" or string.sub(id, 1, 8) == "zh-hant-" then
		return 8
	end

	if id == "zh-hk" or string.sub(id, 1, 6) == "zh-hk-" then
		return 8
	end

	if id == "zh-mo" or string.sub(id, 1, 6) == "zh-mo-" then
		return 8
	end

	local head: string = string.match(id, "^%a+") or ""

	if head == "sq" then
		return 0
	elseif head == "ar" then
		return 1
	elseif head == "bn" then
		return 2
	elseif head == "nb" or head == "no" then
		return 3
	elseif head == "bs" then
		return 4
	elseif head == "bg" then
		return 5
	elseif head == "my" then
		return 6
	elseif head == "zh" then
		return 7
	elseif head == "hr" then
		return 9
	elseif head == "cs" then
		return 10
	elseif head == "da" then
		return 11
	elseif head == "nl" then
		return 12
	elseif head == "en" then
		return 13
	elseif head == "et" then
		return 14
	elseif head == "fil" or head == "tl" then
		return 15
	elseif head == "fi" then
		return 16
	elseif head == "fr" then
		return 17
	elseif head == "ka" then
		return 18
	elseif head == "de" then
		return 19
	elseif head == "el" then
		return 20
	elseif head == "hi" then
		return 21
	elseif head == "hu" then
		return 22
	elseif head == "id" then
		return 23
	elseif head == "it" then
		return 24
	elseif head == "ja" then
		return 25
	elseif head == "kk" then
		return 26
	elseif head == "km" then
		return 27
	elseif head == "ko" then
		return 28
	elseif head == "lv" then
		return 29
	elseif head == "lt" then
		return 30
	elseif head == "ms" then
		return 31
	elseif head == "pl" then
		return 32
	elseif head == "pt" then
		return 33
	elseif head == "ro" then
		return 34
	elseif head == "ru" then
		return 35
	elseif head == "sr" then
		return 36
	elseif head == "si" then
		return 37
	elseif head == "sk" then
		return 38
	elseif head == "sl" then
		return 39
	elseif head == "es" then
		return 40
	elseif head == "sv" then
		return 41
	elseif head == "th" then
		return 42
	elseif head == "tr" then
		return 43
	elseif head == "uk" then
		return 44
	elseif head == "vi" then
		return 45
	else
		return nil
	end
end

local function decimal_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return "."
	else
		return ","
	end
end

local function group_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return ","
	elseif language == 4 or language == 9 or language == 11 or language == 12 or language == 19 or language == 20 or language == 23 or language == 24 or language == 33 or language == 34 or language == 36 or language == 39 or language == 40 or language == 43 or language == 45 then
		return "."
	elseif language == 17 then
		return utf8.char(8239)
	else
		return utf8.char(160)
	end
end

local function grouping(language: number)
	if language == 0 or language == 5 or language == 14 or language == 18 or language == 22 or language == 24 or language == 29 or language == 32 or language == 39 or language == 40 then
		return 3, 3, 5
	elseif language == 2 or language == 21 then
		return 3, 2, 4
	else
		return 3, 3, 4
	end
end

@native local function commas(digits: string, language: number)
	local first: number, rest: number, least: number = grouping(language)
	local size: number = string.len(digits)

	if size < least then
		return digits
	end

	local sign: string = group_sign(language)
	local text: string = string.sub(digits, size - first + 1)
	local at: number = size - first

	while at > 0 do
		local from: number = math.max(at - rest + 1, 1)
		text = string.sub(digits, from, at) .. sign .. text
		at = from - 1
	end

	return text
end

local function grouped(n: number, places: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local text: string = string.format(`%.{places}f`, math.abs(n))
	local _39 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _39[1], _39[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else decimal_sign(language) .. string.sub(part, 2)
	return sign .. commas(whole, language) .. fraction
end

local function language_of(player)
	return language_of_locale(player.LocaleId) or 13
end

function rivet_top.language_here()
	return language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
end

local PANEL: Color3 = Color3.fromRGB(34, 30, 40)
local EDGE: Color3 = Color3.fromRGB(90, 80, 100)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 228)
local DIM: Color3 = Color3.fromRGB(160, 152, 140)
local HEALTH: Color3 = Color3.fromRGB(214, 52, 48)
local MANA: Color3 = Color3.fromRGB(60, 120, 230)
local EXP: Color3 = Color3.fromRGB(240, 200, 60)
local GOLD: Color3 = Color3.fromRGB(255, 210, 60)
local health: number = 0
local max_health: number = 1
local bag_open: boolean = false
local stats_open: boolean = false
local picked: number? = nil

local function bar(color: Color3, filled: number, text: string, y: number)
	local frame_ = Instance.new("Frame")
	frame_.Position = UDim2.new(0, 0, 0, y)
	frame_.Size = UDim2.new(1, 0, 0, 22)
	frame_.BackgroundColor3 = PANEL
	frame_.BorderSizePixel = 0

	do
		do
			local _40 = Instance.new("UICorner")
			_40.CornerRadius = UDim.new(0, 6)
			_40.Parent = frame_
		end

		local frame__ = Instance.new("Frame")
		frame__.Size = UDim2.new(math.clamp(filled, 0, 1), 0, 1, 0)
		frame__.BackgroundColor3 = color
		frame__.BorderSizePixel = 0

		do
			do
				local _41 = Instance.new("UICorner")
				_41.CornerRadius = UDim.new(0, 6)
				_41.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _42 = Instance.new("TextLabel")
			_42.Size = UDim2.new(1, 0, 1, 0)
			_42.BackgroundTransparency = 1
			_42.Text = text
			_42.TextColor3 = LIGHT
			_42.TextStrokeTransparency = 0.5
			_42.Font = Enum.Font.SourceSansBold
			_42.TextScaled = true
			_42.Parent = frame_
		end
	end

	return frame_
end

local function hud()
	local hero: {any} = Hero.record
	local vitals: {any} = Vitals.record
	local next_: number = exp_to_next_level(hero.level)
	local frame___ = Instance.new("Frame")
	frame___.AnchorPoint = Vector2.new(0, 1)
	frame___.Position = UDim2.new(0, 16, 1, -16)
	frame___.Size = UDim2.new(0, 300, 0, 110)
	frame___.BackgroundTransparency = 1

	do
		do
			local _43 = Instance.new("TextLabel")
			_43.Size = UDim2.new(0, 140, 0, 26)
			_43.BackgroundTransparency = 1

			local function _44()
				_43.Text = `Lvl.{hero.level}`
			end

			rivet_follow(_43, _44, rivet_shows[9])
			_43.TextColor3 = LIGHT
			_43.TextStrokeTransparency = 0.4
			_43.Font = Enum.Font.SourceSansBold
			_43.TextScaled = true
			_43.TextXAlignment = Enum.TextXAlignment.Left
			_43.Parent = frame___
		end

		do
			local _45 = Instance.new("TextLabel")
			_45.Position = UDim2.new(1, -140, 0, 0)
			_45.Size = UDim2.new(0, 140, 0, 26)
			_45.BackgroundTransparency = 1

			local function _46()
				_45.Text = grouped(hero.gold, 0, 13) .. " gold"
			end

			rivet_follow(_45, _46, rivet_shows[8])
			_45.TextColor3 = GOLD
			_45.TextStrokeTransparency = 0.4
			_45.Font = Enum.Font.SourceSansBold
			_45.TextScaled = true
			_45.TextXAlignment = Enum.TextXAlignment.Right
			_45.Parent = frame___
		end

		local _47 = health / max_health
		local _48 = math.floor(health)
		if _48 * 0 ~= 0 then rivet_whole("math.floor") end
		local _49 = _48
		local _50 = math.floor(max_health)
		if _50 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(HEALTH, _47, `{_49} / {_50}`, 30).Parent = frame___
		local vitals_mana: number = vitals.mana
		local vitals_stats__: {any} = vitals.stats
		local vitals_stats_max_mana: number = vitals_stats__.max_mana
		local _51 = vitals_mana / vitals_stats_max_mana
		local _52 = math.floor(vitals_mana)
		if _52 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(MANA, _51, `{_52} / {vitals_stats_max_mana}`, 56).Parent = frame___
		local hero_exp: number = hero.exp
		local _53 = hero_exp / next_
		local _54 = math.floor(hero_exp)
		if _54 * 0 ~= 0 then rivet_whole("math.floor") end
		local _55 = _54
		local _56 = math.floor(next_)
		if _56 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(EXP, _53, `{_55} / {_56} exp`, 82).Parent = frame___
	end

	return frame___
end

local function stack_text(stack: {any})
	local stack_count_: number = stack.count
	return if stack_count_ > 1 then `{stack_count_}` else ""
end

function rivet_top.cell(stack: {any}, place: number)
	local info: {any} = Item_info(stack.item)
	local button = Instance.new("ImageButton")
	button.Size = UDim2.new(0, 52, 0, 52)

	local function _57()
		if picked == place then
			button.BackgroundColor3 = EDGE
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _57, rivet_shows[4])
	button.Image = info.icon

	do
		do
			local _58 = Instance.new("UICorner")
			_58.CornerRadius = UDim.new(0, 6)
			_58.Parent = button
		end

		do
			local _59 = Instance.new("TextLabel")
			_59.AnchorPoint = Vector2.new(1, 1)
			_59.Position = UDim2.new(1, -3, 1, -1)
			_59.Size = UDim2.new(0, 30, 0, 18)
			_59.BackgroundTransparency = 1

			local function _60()
				_59.Text = stack_text(stack)
			end

			rivet_follow(_59, _60, rivet_shows[5])
			_59.TextColor3 = LIGHT
			_59.TextStrokeTransparency = 0.3
			_59.Font = Enum.Font.SourceSansBold
			_59.TextScaled = true
			_59.TextXAlignment = Enum.TextXAlignment.Right
			_59.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:127", function()
		picked = if picked == place then nil else place
		rivet_show(rivet_shows[4])
	end, true))

	return button
end

function rivet_top.worn(slot: number)
	local item: number? = Hero.record.gear[slot]
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 26)
	button.BackgroundColor3 = PANEL
	button.Text = rivet_show_Slot(slot) .. ": " .. ((if item ~= nil then Item_info(item).name else nil) or "nothing")
	button.TextColor3 = if item == nil then DIM else LIGHT
	button.Font = Enum.Font.SourceSans
	button.TextScaled = true
	button.TextXAlignment = Enum.TextXAlignment.Left

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:147", function()
		if item ~= nil then
			local _61 = buffer.create(1)
			buffer.writeu8(_61, 0, slot)
			remote_unequip:FireServer(_61)
		end
	end, true))

	return button
end

local function picked_stack()
	local place: number = picked

	if place == nil then
		return nil
	end

	if place > #Hero.record.bag then
		return nil
	end

	local _62 = Hero.record.bag
	return _62[place] or rivet_past_end(_62, place)
end

local function action_text(stack: {any}?)
	local info: {any} = if stack ~= nil then Item_info(stack.item) else nil

	if info == nil then
		return ""
	end

	if info.slot ~= nil then
		return "Wear"
	else
		local _64
		local it________________________: {any}? = info.effect

		if it________________________ ~= nil then
			_64 = Effect_usable(it________________________)
		else
			_64 = nil
		end

		local _63 = _64

		if _63 == nil then
			_63 = false
		end

		if _63 then
			return "Use"
		else
			return ""
		end
	end
end

function rivet_top.bag_window()
	local frame____ = Instance.new("Frame")
	frame____.AnchorPoint = Vector2.new(1, 0.5)
	frame____.Position = UDim2.new(1, -16, 0.5, 0)
	frame____.Size = UDim2.new(0, 380, 0, 520)
	frame____.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame____.BackgroundTransparency = 0.1

	local function _65()
		frame____.Visible = bag_open
	end

	rivet_follow(frame____, _65, rivet_shows[2])

	do
		local _66 = Instance.new("UICorner")
		_66.CornerRadius = UDim.new(0, 10)
		_66.Parent = frame____
	end

	do
		local _67 = Instance.new("UIPadding")
		_67.PaddingTop = UDim.new(0, 10)
		_67.PaddingLeft = UDim.new(0, 10)
		_67.PaddingRight = UDim.new(0, 10)
		_67.Parent = frame____
	end

	do
		local _68 = Instance.new("TextLabel")
		_68.Size = UDim2.new(1, 0, 0, 26)
		_68.BackgroundTransparency = 1

		local function _69()
			_68.Text = `Bag  {#Hero.record.bag} / {40}`
		end

		rivet_follow(_68, _69, rivet_shows[7], rivet_shows[12])
		_68.TextColor3 = LIGHT
		_68.Font = Enum.Font.SourceSansBold
		_68.TextScaled = true
		_68.Parent = frame____
	end

	local frame_____ = Instance.new("Frame")
	frame_____.Position = UDim2.new(0, 0, 0, 32)
	frame_____.Size = UDim2.new(1, 0, 0, 180)
	frame_____.BackgroundTransparency = 1

	do
		do
			local _70 = Instance.new("UIListLayout")
			_70.Padding = UDim.new(0, 2)
			_70.Parent = frame_____
		end

		do
			for slot: number = 0, 5 do
				rivet_top.worn(slot).Parent = frame_____
			end
		end
	end

	frame_____.Parent = frame____
	local scrollingframe = Instance.new("ScrollingFrame")
	scrollingframe.Position = UDim2.new(0, 0, 0, 220)
	scrollingframe.Size = UDim2.new(1, 0, 0, 220)
	scrollingframe.BackgroundTransparency = 1
	scrollingframe.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingframe.CanvasSize = UDim2.new(0, 0, 0, 0)

	do
		do
			local _71 = Instance.new("UIGridLayout")
			_71.CellSize = UDim2.new(0, 52, 0, 52)
			_71.CellPadding = UDim2.new(0, 6, 0, 6)
			_71.Parent = scrollingframe
		end

		@native local function _72()
			for place: number, stack: {any} in Hero.record.bag do
				rivet_top.cell(stack, place).Parent = scrollingframe
			end
		end

		rivet_remake(scrollingframe, _72, rivet_shows[7])
	end

	scrollingframe.Parent = frame____

	do
		local _73 = Instance.new("TextLabel")
		_73.Position = UDim2.new(0, 0, 0, 446)
		_73.Size = UDim2.new(1, 0, 0, 22)
		_73.BackgroundTransparency = 1

		local function _74()
			local _76
			local it_________________________: {any}? = picked_stack()

			if it_________________________ ~= nil then
				_76 = Item_info(it_________________________.item).about
			else
				_76 = nil
			end

			local _75 = _76

			if _75 == nil then
				_75 = ""
			end

			_73.Text = _75
		end

		rivet_follow(_73, _74, rivet_shows[4], rivet_shows[6], rivet_shows[7], rivet_shows[12])
		_73.TextColor3 = DIM
		_73.Font = Enum.Font.SourceSans
		_73.TextScaled = true
		_73.Parent = frame____
	end

	local act = Instance.new("TextButton")
	act.Position = UDim2.new(0, 0, 0, 474)
	act.Size = UDim2.new(0.48, 0, 0, 34)
	act.BackgroundColor3 = EDGE

	local function _77()
		act.Text = action_text(picked_stack())
	end

	rivet_follow(act, _77, rivet_shows[4], rivet_shows[6], rivet_shows[7], rivet_shows[12])
	act.TextColor3 = LIGHT
	act.Font = Enum.Font.SourceSansBold
	act.TextScaled = true

	local function _78()
		act.Visible = action_text(picked_stack()) ~= ""
	end

	rivet_follow(act, _78, rivet_shows[4], rivet_shows[6], rivet_shows[7], rivet_shows[12])
	act.Parent = frame____
	local drop = Instance.new("TextButton")
	drop.Position = UDim2.new(0.52, 0, 0, 474)
	drop.Size = UDim2.new(0.48, 0, 0, 34)
	drop.BackgroundColor3 = EDGE
	drop.Text = "Drop"
	drop.TextColor3 = LIGHT
	drop.Font = Enum.Font.SourceSansBold
	drop.TextScaled = true

	local function _79()
		drop.Visible = picked_stack() ~= nil
	end

	rivet_follow(drop, _79, rivet_shows[4], rivet_shows[7], rivet_shows[12])
	drop.Parent = frame____

	act.Activated:Connect(rivet_thread("`on` at screen.rivet:253", function()
		local place: number = picked

		if place == nil then
			return
		end

		local info: {any}
		local it__________________________: {any}? = picked_stack()

		if it__________________________ ~= nil then
			info = Item_info(it__________________________.item)
		else
			info = nil
		end

		if info == nil then
			return
		end

		if info.slot ~= nil then
			remote_equip:FireServer(rivet_pack.equip(place))
			picked = nil
			rivet_show(rivet_shows[4])
		else
			remote_use_item:FireServer(rivet_pack.use_item(place))
		end
	end, true))

	drop.Activated:Connect(rivet_thread("`on` at screen.rivet:265", function()
		local place: number = picked

		if place == nil then
			return
		end

		remote_drop_item:FireServer(rivet_pack.drop_item(place))
		picked = nil
		rivet_show(rivet_shows[4])
	end, true))

	return frame____
end

local function stat_row(stat: number, name: string)
	local frame______ = Instance.new("Frame")
	frame______.Size = UDim2.new(1, 0, 0, 30)
	frame______.BackgroundTransparency = 1

	do
		local _80 = Instance.new("TextLabel")
		_80.Size = UDim2.new(1, -40, 1, 0)
		_80.BackgroundTransparency = 1

		local function _81()
			_80.Text = `{name}  {Hero.record.points[stat] or 0}`
		end

		rivet_follow(_80, _81, rivet_shows[10], rivet_shows[13])
		_80.TextColor3 = LIGHT
		_80.Font = Enum.Font.SourceSansBold
		_80.TextScaled = true
		_80.TextXAlignment = Enum.TextXAlignment.Left
		_80.Parent = frame______
	end

	local plus = Instance.new("TextButton")
	plus.Position = UDim2.new(1, -34, 0, 0)
	plus.Size = UDim2.new(0, 34, 1, 0)
	plus.BackgroundColor3 = EDGE
	plus.Text = "+"
	plus.TextColor3 = LIGHT
	plus.Font = Enum.Font.SourceSansBold
	plus.TextScaled = true

	local function _82()
		plus.Visible = Hero_points_left(Hero.record) > 0
	end

	rivet_follow(plus, _82, rivet_shows[9], rivet_shows[10], rivet_shows[13])
	plus.Parent = frame______

	plus.Activated:Connect(rivet_thread("`on` at screen.rivet:296", function()
		local _83 = buffer.create(1)
		buffer.writeu8(_83, 0, stat)
		remote_raise:FireServer(_83)
	end, true))

	return frame______
end

local function line(text: string)
	local _84 = Instance.new("TextLabel")
	_84.Size = UDim2.new(1, 0, 0, 22)
	_84.BackgroundTransparency = 1
	_84.Text = text
	_84.TextColor3 = DIM
	_84.Font = Enum.Font.SourceSans
	_84.TextScaled = true
	_84.TextXAlignment = Enum.TextXAlignment.Left
	return _84
end

function rivet_top.stats_window()
	local stats: {any} = Vitals.record.stats
	local frame_______ = Instance.new("Frame")
	frame_______.AnchorPoint = Vector2.new(0, 0.5)
	frame_______.Position = UDim2.new(0, 16, 0.5, -40)
	frame_______.Size = UDim2.new(0, 260, 0, 420)
	frame_______.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame_______.BackgroundTransparency = 0.1

	local function _85()
		frame_______.Visible = stats_open
	end

	rivet_follow(frame_______, _85, rivet_shows[3])

	do
		do
			local _86 = Instance.new("UICorner")
			_86.CornerRadius = UDim.new(0, 10)
			_86.Parent = frame_______
		end

		do
			local _87 = Instance.new("UIPadding")
			_87.PaddingTop = UDim.new(0, 10)
			_87.PaddingLeft = UDim.new(0, 12)
			_87.PaddingRight = UDim.new(0, 12)
			_87.Parent = frame_______
		end

		do
			local _88 = Instance.new("UIListLayout")
			_88.Padding = UDim.new(0, 4)
			_88.Parent = frame_______
		end

		do
			local _89 = Instance.new("TextLabel")
			_89.Size = UDim2.new(1, 0, 0, 26)
			_89.BackgroundTransparency = 1

			local function _90()
				_89.Text = `{Hero_points_left(Hero.record)} points left`
			end

			rivet_follow(_89, _90, rivet_shows[9], rivet_shows[10], rivet_shows[13])
			_89.TextColor3 = GOLD
			_89.Font = Enum.Font.SourceSansBold
			_89.TextScaled = true
			_89.Parent = frame_______
		end

		stat_row(0, "STR").Parent = frame_______
		stat_row(2, "DEX").Parent = frame_______
		stat_row(1, "INT").Parent = frame_______
		stat_row(3, "VIT").Parent = frame_______
		line(`Damage {stats.damage}`).Parent = frame_______
		line(`Defense {stats.defense}`).Parent = frame_______
		line(`Health {stats.max_health}`).Parent = frame_______
		line(`Mana {stats.max_mana}`).Parent = frame_______
		local _91 = math.floor(stats.critical_chance * 1000)
		if _91 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Critical {_91 / 10}%`).Parent = frame_______
		local _92 = math.floor(stats.block_chance * 1000)
		if _92 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Block {_92 / 10}%`).Parent = frame_______
		local _93 = math.floor(stats.attack_speed * 100)
		if _93 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Attack speed {_93 / 100}`).Parent = frame_______
	end

	return frame_______
end

function rivet_top.fallen_window()
	local frame________ = Instance.new("Frame")
	frame________.Size = UDim2.new(1, 0, 1, 0)
	frame________.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	frame________.BackgroundTransparency = 0.4

	local function _94()
		frame________.Visible = Vitals.record.fallen
	end

	rivet_follow(frame________, _94, rivet_shows[11])

	do
		local _95 = Instance.new("TextLabel")
		_95.AnchorPoint = Vector2.new(0.5, 0.5)
		_95.Position = UDim2.new(0.5, 0, 0.4, 0)
		_95.Size = UDim2.new(0, 420, 0, 60)
		_95.BackgroundTransparency = 1
		_95.Text = "You have fallen"
		_95.TextColor3 = LIGHT
		_95.Font = Enum.Font.SourceSansBold
		_95.TextScaled = true
		_95.Parent = frame________
	end

	local home = Instance.new("TextButton")
	home.AnchorPoint = Vector2.new(0.5, 0.5)
	home.Position = UDim2.new(0.5, 0, 0.55, 0)
	home.Size = UDim2.new(0, 320, 0, 50)
	home.BackgroundColor3 = EDGE
	home.Text = "Return to Mushtown (lose 10% gold)"
	home.TextColor3 = LIGHT
	home.Font = Enum.Font.SourceSansBold
	home.TextScaled = true

	do
		do
			local _96 = Instance.new("UICorner")
			_96.CornerRadius = UDim.new(0, 8)
			_96.Parent = home
		end
	end

	home.Parent = frame________

	home.Activated:Connect(rivet_thread("`on` at screen.rivet:383", function()
		remote_go_home:FireServer()
	end, true))

	return frame________
end

do
	local function _97()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:391")

		if gui == nil then
			return
		end

		input_Menus_actions.bag.Pressed:Connect(rivet_thread("`on` at screen.rivet:393", function()
			bag_open = not bag_open
			picked = nil
			rivet_show_sets(nil, nil, rivet_shows[2], rivet_shows[4])
		end, true))

		input_Menus_actions.stats.Pressed:Connect(rivet_thread("`on` at screen.rivet:398", function()
			stats_open = not stats_open
			rivet_show(rivet_shows[3])
		end, true))

		rivet_live.spawned():Connect(rivet_thread("`on` at screen.rivet:402", function(player, character, life)
			if player ~= me then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			health = humanoid.Health
			max_health = humanoid.MaxHealth

			rivet_tie(humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:411", function(now: number)
				health = now
				max_health = humanoid.MaxHealth
			end, true)), life)

			rivet_tie(humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(rivet_thread("`on` at screen.rivet:416", function()
				max_health = humanoid.MaxHealth
			end, true)), life)

			life:Connect(rivet_thread("`on` at screen.rivet:420", function()
				health = 0
			end, true))
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Vesteria"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = true

		do
			hud().Parent = screengui
			rivet_top.bag_window().Parent = screengui
			rivet_top.stats_window().Parent = screengui
			rivet_top.fallen_window().Parent = screengui

			do
				local _98 = Instance.new("TextLabel")
				_98.AnchorPoint = Vector2.new(0.5, 0)
				_98.Position = UDim2.new(0.5, 0, 0, 60)
				_98.Size = UDim2.new(0, 500, 0, 30)
				_98.BackgroundTransparency = 1
				_98.AutoLocalize = false
				_98.RichText = true

				local function _99()
					_98.Text = note
				end

				rivet_follow(_98, _99, rivet_shows[1])
				_98.TextColor3 = LIGHT
				_98.TextStrokeTransparency = 0.3
				_98.Font = Enum.Font.SourceSansBold
				_98.TextScaled = true
				_98.Parent = screengui
			end
		end

		screengui.Parent = gui
	end

	_97()
end

return {
	["items"] = {
		Rarity = {
			Common = 0,
			Rare = 1,
			Legendary = 2,
		},
		Slot = {
			Weapon = 0,
			Head = 1,
			Upper = 2,
			Lower = 3,
			Offhand = 4,
			Ammo = 5,
		},
		Gear = {
			Sword = 0,
			Dagger = 1,
			Greatsword = 2,
			Bow = 3,
			Axe = 4,
			Pickaxe = 5,
			FishingRod = 6,
			Hat = 7,
			Armor = 8,
			Arrow = 9,
		},
		Stat = {
			Str = 0,
			Int = 1,
			Dex = 2,
			Vit = 3,
			Damage = 4,
			Defense = 5,
			MaxHealth = 6,
			MaxMana = 7,
			CriticalStrikeChance = 8,
			Jump = 9,
			Stamina = 10,
			Woodcutting = 11,
			Mining = 12,
			Luck = 13,
		},
		Effect = {
			usable = Effect_usable,
		},
		Item = {
			ArmorScroll = 0,
			HeadgearScroll = 1,
			WeaponScroll = 2,
			RedApple = 3,
			Arrow = 4,
			ChickenEgg = 5,
			ChickenFeather = 6,
			ChickenLeg = 7,
			Mushcoin = 8,
			CopperAxe = 9,
			CopperOre = 10,
			CopperPickaxe = 11,
			CopperSword = 12,
			Fish = 13,
			FryingPan = 14,
			RedPotion = 15,
			HogHeaddress = 16,
			HogMeat = 17,
			HogTuskDagger = 18,
			IronOre = 19,
			InkAndQuill = 20,
			NameTag = 21,
			LeatherTunic = 22,
			BluePotion = 23,
			Megaphone = 24,
			ElderBeard = 25,
			MushroomHat = 26,
			RedMushroom = 27,
			MushroomSoup = 28,
			MushroomSpore = 29,
			OakAxe = 30,
			OakPickaxe = 31,
			OakPolearm = 32,
			OakWood = 33,
			Pear = 34,
			RuneMushtown = 35,
			RuneNilgarf = 36,
			RustyDagger = 37,
			OakShoulderPads = 38,
			PotsAndPans = 39,
			Stick = 40,
			StoneAxe = 41,
			StonePickaxe = 42,
			Stone = 43,
			OakBow = 44,
			OakClub = 45,
			OakDagger = 46,
			OldFishingRod = 47,
			OakSword = 48,
			WornBoots = 49,
			YellowPufferfish = 50,
			info = Item_info,
		},
	},
	["stats"] = {},
	["levels"] = {
		exp_for_level = exp_for_level,
		exp_to_next_level = exp_to_next_level,
		stat_points = stat_points,
	},
	["loot"] = {},
	["hero"] = {},
	["foes"] = {
		Kind = {
			BabyShroom = 0,
			Shroom = 1,
			ElderShroom = 2,
			Chicken = 3,
			Dummy = 4,
			info = Kind_info,
		},
		Mood = {
			Sleeping = 0,
			Idling = 1,
			Roaming = 2,
			Following = 3,
			AttackReady = 4,
			Attacking = 5,
			Resting = 6,
			Dead = 7,
		},
	},
	["fight"] = {},
	["world"] = {},
}
