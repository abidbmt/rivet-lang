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
	local map, files, shift = "1 0 2153 1270 2165 1300 2173 0 2175 3929 2191 49 2192 63 2195 64 2196 63 2197 65 2198 63 2199 49 2201 243 2202 297 2203 298 2204 297 2205 307 2206 297 2207 316 2208 297 2209 325 2210 297 2211 334 2212 297 2213 344 2214 297 2215 352 2216 297 2217 360 2218 297 2219 369 2220 297 2221 376 2222 297 2223 388 2224 297 2225 396 2226 297 2227 408 2228 297 2229 420 2230 297 2231 429 2232 297 2233 441 2234 297 2235 450 2236 297 2237 460 2238 297 2239 469 2240 297 2241 483 2242 297 2243 491 2244 297 2245 500 2246 297 2247 509 2248 297 2249 520 2250 297 2251 529 2252 297 2253 539 2254 297 2255 547 2256 297 2257 559 2258 297 2259 566 2260 297 2261 575 2262 297 2263 583 2264 297 2265 595 2266 297 2267 607 2268 297 2269 619 2270 297 2271 627 2272 297 2273 636 2274 297 2275 645 2276 297 2277 654 2278 297 2279 667 2280 297 2281 678 2282 297 2283 689 2284 297 2285 701 2286 297 2287 713 2288 297 2289 725 2290 297 2291 733 2292 297 2293 745 2294 297 2295 757 2296 297 2297 770 2298 297 2299 781 2300 297 2301 793 2302 297 2303 804 2304 297 2305 243 2307 992 2308 993 2309 992 2311 996 2312 997 2313 996 2315 1017 2316 1018 2317 1017 2319 1037 2320 1038 2322 1040 2323 1041 2325 1042 2326 1043 2328 1045 2329 1046 2330 1047 2336 1040 2337 1073 2339 1173 2340 1174 2341 1175 2344 1178 2345 1179 2346 1181 2347 1182 2349 1183 2360 1184 2361 1185 2362 1186 2363 1187 2364 1190 2365 1191 2366 1192 2367 1193 2369 1195 2370 1196 2379 1190 2381 1199 2382 1200 2383 1201 2388 1173 2390 1270 2391 1282 2393 1284 2394 1285 2397 1288 2398 1285 2400 1570 2401 1571 2402 1572 2415 1574 2416 1575 2417 1576 2418 1577 2419 1578 2421 1580 2422 1581 2424 1582 2425 1583 2426 1584 2427 1585 2428 1586 2429 1587 2430 1588 2431 1581 2435 1574 2437 1592 2438 1593 2442 1570 2446 1598 2447 1599 2450 1598 2452 1602 2453 1603 2459 1604 2469 1605 2472 1873 2473 1881 2474 1882 2475 1881 2476 1901 2477 1881 2478 1922 2479 1881 2480 1947 2481 1881 2482 1964 2483 1881 2484 1873 2486 2714 2487 2715 2488 2716 2489 2717 2490 2718 2491 2719 2492 2720 2493 2721 2495 2723 2496 2724 2501 2725 2503 2726 2504 2727 2505 2728 2518 2729 2519 2730 2520 2731 2521 2732 2522 2725 2526 2724 2529 2715 2531 2737 2532 2738 2536 2714 2537 2882 2538 2883 2539 2884 2540 2885 2542 2887 2543 2888 2544 2889 2545 2890 2546 2891 2547 2892 2548 2893 2549 2894 2550 2895 2551 2896 2552 2897 2553 2898 2554 2888 2555 2887 2557 2903 2558 2904 2559 2906 2563 2907 2564 2908 2565 2909 2566 2910 2568 2912 2570 2913 2575 2906 2576 2913 2578 2918 2579 2919 2580 2921 2584 2922 2585 2923 2586 2924 2587 2925 2590 2921 2591 2925 2593 2929 2594 2930 2595 2932 2599 2933 2600 2934 2601 2935 2604 2932 2605 2935 2607 2939 2608 2940 2609 2942 2612 2943 2613 2942 2614 2944 2615 2942 2616 2945 2617 2942 2618 2946 2619 2942 2620 2947 2621 2942 2622 2940 2624 2952 2625 2953 2626 2954 2627 2955 2628 2956 2629 2957 2631 2959 2632 2960 2642 2961 2643 2962 2646 2965 2647 2967 2648 2968 2649 2969 2650 2970 2651 2971 2653 2973 2654 2974 2656 2975 2657 2976 2659 2977 2668 2978 2669 2979 2670 2980 2671 2981 2672 2974 2675 2984 2676 2985 2677 2986 2678 2987 2679 2988 2681 2989 2688 2990 2689 2991 2692 2992 2697 2993 2698 2994 2699 2991 2703 2984 2706 2967 2707 2999 2709 3001 2710 3002 2711 3003 2713 3004 2714 3005 2715 3006 2716 3007 2718 3009 2719 3010 2720 3011 2723 3013 2724 3014 2731 3087 2732 3088 2734 3090 2735 3091 2738 3094 2739 3095 2742 3098 2743 3099 2746 3102 2747 3103 2750 3106 2751 3107 2754 3110 2755 3111 2758 3114 2759 3115 2762 3118 2764 3120 2765 3121 2766 3120 2767 3122 2768 3120 2769 3123 2770 3120 2771 3124 2772 3120 2773 3125 2774 3120 2775 3126 2776 3120 2777 3127 2778 3120 2779 3128 2780 3120 2781 3129 2782 3120 2783 3130 2784 3120 2785 3131 2786 3120 2787 3132 2788 3120 2789 3133 2790 3120 2791 3134 2792 3120 2793 3135 2794 3120 2795 3136 2796 3120 2797 3137 2798 3120 2799 3138 2800 3120 2801 3139 2802 3120 2803 3140 2804 3120 2805 3141 2806 3120 2807 3142 2808 3120 2809 3143 2810 3120 2811 3144 2812 3120 2813 3145 2814 3120 2815 3146 2816 3120 2817 3147 2818 3120 2819 3148 2820 3120 2821 3149 2822 3120 2823 3150 2824 3120 2825 3151 2826 3120 2827 3152 2828 3120 2829 3153 2830 3120 2831 3154 2832 3120 2833 3155 2834 3120 2835 3156 2836 3120 2837 3157 2838 3120 2839 3158 2840 3120 2841 3159 2842 3120 2843 3160 2844 3120 2845 3161 2846 3120 2847 3162 2848 3120 2849 3163 2850 3120 2851 3164 2852 3120 2853 3165 2854 3120 2855 3166 2856 3120 2857 3118 2859 3450 2860 3451 2861 3452 2862 3451 2863 3453 2864 3451 2865 3450 2867 3458 2868 3459 2869 3460 2870 3459 2871 3461 2872 3459 2873 3462 2874 3459 2875 3463 2876 3459 2877 3458 2879 3469 2880 3470 2881 3471 2882 3470 2883 3472 2884 3470 2885 3473 2886 3470 2887 3469 2889 3669 2890 3670 2891 3671 2893 3673 2894 3674 2897 3677 2898 3678 2899 3679 2901 3681 2902 3682 2903 3683 2904 3684 2907 3687 2908 3684 2910 3693 2911 3694 2912 3695 2915 3698 2916 3699 2918 3700 2919 3701 2920 3702 2921 3701 2923 3782 2924 3783 2925 3782 2927 3787 2928 3788 2929 3787 2931 3796 2932 3797 2933 3798 2934 3799 2935 3800 2936 3801 2937 3802 2938 3803 2939 3813 2940 3814 2941 3815 2942 3816 2943 3817 2945 3819 2946 3820 2947 3821 2948 3822 2949 3823 2950 3824 2952 3825 2953 3826 2959 3828 2961 3829 2967 3830 2968 3831 2970 3832 2971 3833 2978 3828 2980 3836 2982 3837 2983 3838 2985 3839 2991 3840 2992 3841 2993 3842 2994 3843 2995 3836 2999 3820 3000 3836 3002 3848 3003 3849 3004 3850 3006 3851 3010 3853 3011 3854 3012 3855 3013 3856 3014 3857 3016 3858 3017 3859 3019 3860 3020 3861 3022 3862 3027 3863 3028 3864 3029 3865 3030 3866 3031 3867 3032 3859 3035 3870 3037 3871 3038 3872 3039 3873 3041 3874 3046 3875 3047 3876 3048 3877 3049 3878 3050 3879 3051 3870 3054 3882 3069 3883 3081 3884 3099 3853 3100 3884 3102 3888 3103 3889 3107 3892 3108 3893 3112 3895 3113 3896 3115 3897 3125 3898 3132 3899 3133 3900 3139 3902 3141 3903 3142 3904 3143 3905 3144 3906 3146 3907 3151 3908 3152 3909 3153 3910 3154 3911 3155 3912 3156 3902 3160 3916 3161 3917 3165 3920 3166 3917 3168 3923 3169 3924 3174 3926 3175 3927 3176 3928 3178 3929 3185 3930 3196 3931 3197 3932 3198 3933 3200 3936 3201 3937 3202 3938 3208 3942 3209 3938 3211 3945 3212 3946 3218 3948 3219 3949 3222 3952 3224 3949 3226 3955 3227 3956 3233 3958 3234 3959 3235 3958 3236 3960 3252 3961 3253 3960 3254 3963 3255 3960 3256 3958 3257 3956 3259 3967 3260 3968 3261 3969 3262 3970 3263 3971 3264 3972 3265 3973 3267 3974 3273 3976 3279 3977 3287 3979 3289 3980 3290 3981 3292 3982 3297 3983 3298 3984 3299 3985 3300 3979 3303 3988 3309 3989 3315 3991 3317 3992 3322 3988 3323 3996 3324 3997 3325 3998 3326 3999 3327 4000 3328 4001 3330 4002 3331 4003 3338 4005 3340 4006 3347 3996 3349 4010 3351 4011 3352 4012 3353 4013 3355 4014 3375 4015 3376 4016 3377 4017 3378 4010 3381 4020 3382 4021 3383 4022 3384 4023 3386 4024 3391 4025 3392 4026 3393 4027 3395 4028 3400 4020 3401 4031 3402 4032 3403 4033 3404 4034 3405 4035 3406 4036 3407 4037 3408 4038 3410 4039 3415 4031 3417 4042 3418 4043 3424 4044 3437 4046 3438 4047 3439 4048 3442 4050 3446 4054 3447 4055 3453 4056 3454 4057 3458 3968 3459 4057 3461 4062 3462 4063 3466 4064 3468 4065 3469 4066 3471 4067 3476 4068 3477 4069 3478 4070 3479 4071 3480 4064 3483 4074 3484 4075 3485 4076 3486 4077 3487 4078 3488 4079 3489 4080 3490 4081 3492 4082 3497 4074 3499 4085 3500 4086 3505 4063 3506 4086 3508 4091 3509 4092 3510 4093 3511 4094 3513 4095 3519 4096 3520 4097 3521 4098 3522 4099 3523 4092 3524 4091 3526 4103 3527 4104 3531 4106 3532 4107 3533 4108 3534 4109 3535 4110 3536 4111 3538 4112 3544 4113 3545 4114 3551 4115 3559 4116 3565 4118 3567 4119 3568 4120 3570 4121 3575 4122 3576 4123 3577 4124 3578 4118 3581 4127 3582 4128 3583 4129 3584 4130 3586 4131 3593 4132 3600 4133 3607 4134 3614 4135 3623 4136 3632 4137 3642 4106 3643 4137 3645 4141 3646 4142 3647 4143 3648 4144 3649 4145 3651 4146 3657 4148 3659 4149 3660 4150 3661 4151 3662 4152 3663 4153 3664 4154 3665 4155 3666 4156 3667 4148 3670 4159 3671 4160 3672 4161 3673 4162 3674 4163 3675 4164 3676 4165 3677 4166 3678 4167 3680 4168 3681 4169 3688 4159 3690 4172 3691 4173 3694 4142 3695 4173 3697 4178 3699 4179 3705 4180 3711 4182 3712 4183 3713 4184 3717 4187 3718 4188 3722 4191 3723 4192 3724 4193 3727 4196 3728 4197 3730 4198 3733 4200 3734 4201 3736 4202 3740 4205 3741 4206 3745 4209 3746 4210 3751 4214 3757 4215 3758 4216 3759 4217 3760 4218 3762 4220 3764 4221 3765 4222 3766 4223 3767 4224 3768 4220 3771 4225 3776 4226 3777 4227 3778 4228 3779 4229 3780 4220 3784 4214 3790 0", {"items.rivet", 0, "stats.rivet", 815, "levels.rivet", 989, "rivet/note.rivet", 1036, "loot.rivet", 1050, "rivet/prelude.rivet", 1226, "hero.rivet", 1248, "rivet/hits.rivet", 1789, "foes.rivet", 1850, "fight.rivet", 2791, "looks.rivet", 2879, "rivet/language.rivet", 3019, "rivet/text.rivet", 3646, "screen.rivet", 3789, "world.rivet", 4232, "main.rivet", 4380}, debug.info(1, "l") - 17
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

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- health
	rivet_set(), -- max_health
	rivet_set(), -- bag_open
	rivet_set(), -- stats_open
	rivet_set(), -- picked
	rivet_set(), -- Stats.attack_speed
	rivet_set(), -- Stats.block_chance
	rivet_set(), -- Stats.critical_chance
	rivet_set(), -- Stats.damage
	rivet_set(), -- Stats.defense
	rivet_set(), -- Stats.max_health
	rivet_set(), -- Stats.max_mana
	rivet_set(), -- Stack.count
	rivet_set(), -- Stack.item
	rivet_set(), -- Hero.bag
	rivet_set(), -- Hero.exp
	rivet_set(), -- Hero.gear
	rivet_set(), -- Hero.gold
	rivet_set(), -- Hero.level
	rivet_set(), -- Hero.points
	rivet_set(), -- Vitals.fallen
	rivet_set(), -- Vitals.mana
	rivet_set(), -- Vitals.stats
	rivet_set(), -- the items of every [Stack]
	rivet_set(), -- the entries of every [Stat: int]
	rivet_set(), -- the entries of every [Slot: Item]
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

rivet_watch_tag("Loot", "Part", "count", rivet_shows[28])
rivet_watch_tag("Foe", "Part", "level", rivet_shows[29])
rivet_watch_tag("Foe", "Part", "health", rivet_shows[30])
rivet_watch_tag("Foe", "Part", "max_health", rivet_shows[31])
rivet_watch_tag("Foe", "Part", "giant", rivet_shows[32])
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
}, rivet_shows[14], rivet_shows[15], rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[21], rivet_shows[25], rivet_shows[26], rivet_shows[27])

local Vitals = rivet_mine("Vitals", function()
	return {stats = {level = 1, str = 0, int = 0, dex = 0, vit = 0, damage = 0, defense = 0, max_health = 20, max_mana = 5, health_regen = 0.74, mana_regen = 1.035, attack_speed = 0, critical_chance = 0, block_chance = 0, jump = 75, walk_speed = 18, stamina = 3, luck = 1, greed = 1, wisdom = 1, woodcutting = 1, mining = 1}, mana = 5, fallen = false}
end, {
	{"stats", rivet_shape_Stats, nil},
	{"mana", "number", nil},
	{"fallen", "bool", nil},
}, rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13], rivet_shows[22], rivet_shows[23], rivet_shows[24])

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

	rivet_follow(prompt, _25, rivet_shows[28])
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

				rivet_follow(_34, _35, rivet_shows[29], rivet_shows[32])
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

			rivet_follow(frame, _36, rivet_shows[30], rivet_shows[31])

			do
				do
					local _37 = Instance.new("Frame")

					local function _38()
						_37.Size = UDim2.new(math.clamp(rivet_Foe_health(foe) / rivet_Foe_max_health(foe), 0, 1), 0, 1, 0)
					end

					rivet_follow(_37, _38, rivet_shows[30], rivet_shows[31])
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

local function bar(color: Color3, filled: number, text: string, y: number, filled_get, filled_sets, text_get, text_sets)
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

		local function _41()
			local filled: number = if filled_get then filled_get() else filled
			frame__.Size = UDim2.new(math.clamp(filled, 0, 1), 0, 1, 0)
		end

		rivet_follow_given(frame__, _41, filled_sets)
		frame__.BackgroundColor3 = color
		frame__.BorderSizePixel = 0

		do
			do
				local _42 = Instance.new("UICorner")
				_42.CornerRadius = UDim.new(0, 6)
				_42.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _43 = Instance.new("TextLabel")
			_43.Size = UDim2.new(1, 0, 1, 0)
			_43.BackgroundTransparency = 1

			local function _44()
				local text: string = if text_get then text_get() else text
				_43.Text = text
			end

			rivet_follow_given(_43, _44, text_sets)
			_43.TextColor3 = LIGHT
			_43.TextStrokeTransparency = 0.5
			_43.Font = Enum.Font.SourceSansBold
			_43.TextScaled = true
			_43.Parent = frame_
		end
	end

	return frame_
end

function rivet_top.hud()
	local hero: {any} = Hero.record
	local vitals: {any} = Vitals.record

	local function next_get()
		return exp_to_next_level(hero.level)
	end

	local frame___ = Instance.new("Frame")
	frame___.AnchorPoint = Vector2.new(0, 1)
	frame___.Position = UDim2.new(0, 16, 1, -16)
	frame___.Size = UDim2.new(0, 300, 0, 110)
	frame___.BackgroundTransparency = 1

	do
		do
			local _45 = Instance.new("TextLabel")
			_45.Size = UDim2.new(0, 140, 0, 26)
			_45.BackgroundTransparency = 1

			local function _46()
				_45.Text = `Lvl.{hero.level}`
			end

			rivet_follow(_45, _46, rivet_shows[20])
			_45.TextColor3 = LIGHT
			_45.TextStrokeTransparency = 0.4
			_45.Font = Enum.Font.SourceSansBold
			_45.TextScaled = true
			_45.TextXAlignment = Enum.TextXAlignment.Left
			_45.Parent = frame___
		end

		do
			local _47 = Instance.new("TextLabel")
			_47.Position = UDim2.new(1, -140, 0, 0)
			_47.Size = UDim2.new(0, 140, 0, 26)
			_47.BackgroundTransparency = 1

			local function _48()
				_47.Text = grouped(hero.gold, 0, 13) .. " gold"
			end

			rivet_follow(_47, _48, rivet_shows[19])
			_47.TextColor3 = GOLD
			_47.TextStrokeTransparency = 0.4
			_47.Font = Enum.Font.SourceSansBold
			_47.TextScaled = true
			_47.TextXAlignment = Enum.TextXAlignment.Right
			_47.Parent = frame___
		end

		local function _49()
			return health / max_health
		end

		local function _50()
			local _51 = math.floor(health)
			if _51 * 0 ~= 0 then rivet_whole("math.floor") end
			local _52 = _51
			local _53 = math.floor(max_health)
			if _53 * 0 ~= 0 then rivet_whole("math.floor") end
			return `{_52} / {_53}`
		end

		bar(HEALTH, _49(), _50(), 30, _49, { rivet_shows[2], rivet_shows[3] }, _50, { rivet_shows[2], rivet_shows[3] }).Parent = frame___

		local function _54()
			return vitals.mana / vitals.stats.max_mana
		end

		local function _55()
			local _56 = math.floor(vitals.mana)
			if _56 * 0 ~= 0 then rivet_whole("math.floor") end
			return `{_56} / {vitals.stats.max_mana}`
		end

		bar(MANA, _54(), _55(), 56, _54, { rivet_shows[13], rivet_shows[23], rivet_shows[24] }, _55, { rivet_shows[13], rivet_shows[23], rivet_shows[24] }).Parent = frame___

		local function _57()
			local next_: number = next_get()
			return hero.exp / next_
		end

		local function _58()
			local next_: number = next_get()
			local _59 = math.floor(hero.exp)
			if _59 * 0 ~= 0 then rivet_whole("math.floor") end
			local _60 = _59
			local _61 = math.floor(next_)
			if _61 * 0 ~= 0 then rivet_whole("math.floor") end
			return `{_60} / {_61} exp`
		end

		bar(EXP, _57(), _58(), 82, _57, { rivet_shows[17], rivet_shows[20] }, _58, { rivet_shows[17], rivet_shows[20] }).Parent = frame___
	end

	return frame___
end

function rivet_top.stack_text(stack: {any})
	local stack_count_: number = stack.count
	return if stack_count_ > 1 then `{stack_count_}` else ""
end

function rivet_top.cell(stack: {any}, place: number)
	local function info_get()
		return Item_info(stack.item)
	end

	local button = Instance.new("ImageButton")
	button.Size = UDim2.new(0, 52, 0, 52)

	local function _62()
		if picked == place then
			button.BackgroundColor3 = EDGE
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _62, rivet_shows[6])

	local function _63()
		local info: {any} = info_get()
		button.Image = info.icon
	end

	rivet_follow(button, _63, rivet_shows[15])

	do
		do
			local _64 = Instance.new("UICorner")
			_64.CornerRadius = UDim.new(0, 6)
			_64.Parent = button
		end

		do
			local _65 = Instance.new("TextLabel")
			_65.AnchorPoint = Vector2.new(1, 1)
			_65.Position = UDim2.new(1, -3, 1, -1)
			_65.Size = UDim2.new(0, 30, 0, 18)
			_65.BackgroundTransparency = 1

			local function _66()
				_65.Text = rivet_top.stack_text(stack)
			end

			rivet_follow(_65, _66, rivet_shows[14])
			_65.TextColor3 = LIGHT
			_65.TextStrokeTransparency = 0.3
			_65.Font = Enum.Font.SourceSansBold
			_65.TextScaled = true
			_65.TextXAlignment = Enum.TextXAlignment.Right
			_65.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:127", function()
		picked = if picked == place then nil else place
		rivet_show(rivet_shows[6])
	end, true))

	return button
end

function rivet_top.worn(slot: number)
	local function item_get()
		return Hero.record.gear[slot]
	end

	local item: number? = item_get()
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 26)
	button.BackgroundColor3 = PANEL

	local function _67()
		local item: number? = item_get()
		button.Text = rivet_show_Slot(slot) .. ": " .. ((if item ~= nil then Item_info(item).name else nil) or "nothing")
	end

	rivet_follow(button, _67, rivet_shows[18], rivet_shows[27])

	local function _68()
		local item: number? = item_get()

		if item == nil then
			button.TextColor3 = DIM
		else
			button.TextColor3 = LIGHT
		end
	end

	rivet_follow(button, _68, rivet_shows[18], rivet_shows[27])
	button.Font = Enum.Font.SourceSans
	button.TextScaled = true
	button.TextXAlignment = Enum.TextXAlignment.Left

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:147", function()
		if item ~= nil then
			local _69 = buffer.create(1)
			buffer.writeu8(_69, 0, slot)
			remote_unequip:FireServer(_69)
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

	local _70 = Hero.record.bag
	return _70[place] or rivet_past_end(_70, place)
end

local function action_text(stack: {any}?)
	local info: {any} = if stack ~= nil then Item_info(stack.item) else nil

	if info == nil then
		return ""
	end

	if info.slot ~= nil then
		return "Wear"
	else
		local _72
		local it________________________: {any}? = info.effect

		if it________________________ ~= nil then
			_72 = Effect_usable(it________________________)
		else
			_72 = nil
		end

		local _71 = _72

		if _71 == nil then
			_71 = false
		end

		if _71 then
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

	local function _73()
		frame____.Visible = bag_open
	end

	rivet_follow(frame____, _73, rivet_shows[4])

	do
		local _74 = Instance.new("UICorner")
		_74.CornerRadius = UDim.new(0, 10)
		_74.Parent = frame____
	end

	do
		local _75 = Instance.new("UIPadding")
		_75.PaddingTop = UDim.new(0, 10)
		_75.PaddingLeft = UDim.new(0, 10)
		_75.PaddingRight = UDim.new(0, 10)
		_75.Parent = frame____
	end

	do
		local _76 = Instance.new("TextLabel")
		_76.Size = UDim2.new(1, 0, 0, 26)
		_76.BackgroundTransparency = 1

		local function _77()
			_76.Text = `Bag  {#Hero.record.bag} / {40}`
		end

		rivet_follow(_76, _77, rivet_shows[16], rivet_shows[25])
		_76.TextColor3 = LIGHT
		_76.Font = Enum.Font.SourceSansBold
		_76.TextScaled = true
		_76.Parent = frame____
	end

	local frame_____ = Instance.new("Frame")
	frame_____.Position = UDim2.new(0, 0, 0, 32)
	frame_____.Size = UDim2.new(1, 0, 0, 180)
	frame_____.BackgroundTransparency = 1

	do
		do
			local _78 = Instance.new("UIListLayout")
			_78.Padding = UDim.new(0, 2)
			_78.Parent = frame_____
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
			local _79 = Instance.new("UIGridLayout")
			_79.CellSize = UDim2.new(0, 52, 0, 52)
			_79.CellPadding = UDim2.new(0, 6, 0, 6)
			_79.Parent = scrollingframe
		end

		@native local function _80()
			for place: number, stack: {any} in Hero.record.bag do
				rivet_top.cell(stack, place).Parent = scrollingframe
			end
		end

		rivet_remake(scrollingframe, _80, rivet_shows[16])
	end

	scrollingframe.Parent = frame____

	do
		local _81 = Instance.new("TextLabel")
		_81.Position = UDim2.new(0, 0, 0, 446)
		_81.Size = UDim2.new(1, 0, 0, 22)
		_81.BackgroundTransparency = 1

		local function _82()
			local _84
			local it_________________________: {any}? = picked_stack()

			if it_________________________ ~= nil then
				_84 = Item_info(it_________________________.item).about
			else
				_84 = nil
			end

			local _83 = _84

			if _83 == nil then
				_83 = ""
			end

			_81.Text = _83
		end

		rivet_follow(_81, _82, rivet_shows[6], rivet_shows[15], rivet_shows[16], rivet_shows[25])
		_81.TextColor3 = DIM
		_81.Font = Enum.Font.SourceSans
		_81.TextScaled = true
		_81.Parent = frame____
	end

	local act = Instance.new("TextButton")
	act.Position = UDim2.new(0, 0, 0, 474)
	act.Size = UDim2.new(0.48, 0, 0, 34)
	act.BackgroundColor3 = EDGE

	local function _85()
		act.Text = action_text(picked_stack())
	end

	rivet_follow(act, _85, rivet_shows[6], rivet_shows[15], rivet_shows[16], rivet_shows[25])
	act.TextColor3 = LIGHT
	act.Font = Enum.Font.SourceSansBold
	act.TextScaled = true

	local function _86()
		act.Visible = action_text(picked_stack()) ~= ""
	end

	rivet_follow(act, _86, rivet_shows[6], rivet_shows[15], rivet_shows[16], rivet_shows[25])
	act.Parent = frame____
	local drop = Instance.new("TextButton")
	drop.Position = UDim2.new(0.52, 0, 0, 474)
	drop.Size = UDim2.new(0.48, 0, 0, 34)
	drop.BackgroundColor3 = EDGE
	drop.Text = "Drop"
	drop.TextColor3 = LIGHT
	drop.Font = Enum.Font.SourceSansBold
	drop.TextScaled = true

	local function _87()
		drop.Visible = picked_stack() ~= nil
	end

	rivet_follow(drop, _87, rivet_shows[6], rivet_shows[16], rivet_shows[25])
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
			rivet_show(rivet_shows[6])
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
		rivet_show(rivet_shows[6])
	end, true))

	return frame____
end

local function stat_row(stat: number, name: string)
	local frame______ = Instance.new("Frame")
	frame______.Size = UDim2.new(1, 0, 0, 30)
	frame______.BackgroundTransparency = 1

	do
		local _88 = Instance.new("TextLabel")
		_88.Size = UDim2.new(1, -40, 1, 0)
		_88.BackgroundTransparency = 1

		local function _89()
			_88.Text = `{name}  {Hero.record.points[stat] or 0}`
		end

		rivet_follow(_88, _89, rivet_shows[21], rivet_shows[26])
		_88.TextColor3 = LIGHT
		_88.Font = Enum.Font.SourceSansBold
		_88.TextScaled = true
		_88.TextXAlignment = Enum.TextXAlignment.Left
		_88.Parent = frame______
	end

	local plus = Instance.new("TextButton")
	plus.Position = UDim2.new(1, -34, 0, 0)
	plus.Size = UDim2.new(0, 34, 1, 0)
	plus.BackgroundColor3 = EDGE
	plus.Text = "+"
	plus.TextColor3 = LIGHT
	plus.Font = Enum.Font.SourceSansBold
	plus.TextScaled = true

	local function _90()
		plus.Visible = Hero_points_left(Hero.record) > 0
	end

	rivet_follow(plus, _90, rivet_shows[20], rivet_shows[21], rivet_shows[26])
	plus.Parent = frame______

	plus.Activated:Connect(rivet_thread("`on` at screen.rivet:296", function()
		local _91 = buffer.create(1)
		buffer.writeu8(_91, 0, stat)
		remote_raise:FireServer(_91)
	end, true))

	return frame______
end

local function line(text: string, text_get_, text_sets_)
	local _92 = Instance.new("TextLabel")
	_92.Size = UDim2.new(1, 0, 0, 22)
	_92.BackgroundTransparency = 1

	local function _93()
		local text: string = if text_get_ then text_get_() else text
		_92.Text = text
	end

	rivet_follow_given(_92, _93, text_sets_)
	_92.TextColor3 = DIM
	_92.Font = Enum.Font.SourceSans
	_92.TextScaled = true
	_92.TextXAlignment = Enum.TextXAlignment.Left
	return _92
end

function rivet_top.stats_window()
	local function stats_get()
		return Vitals.record.stats
	end

	local frame_______ = Instance.new("Frame")
	frame_______.AnchorPoint = Vector2.new(0, 0.5)
	frame_______.Position = UDim2.new(0, 16, 0.5, -40)
	frame_______.Size = UDim2.new(0, 260, 0, 420)
	frame_______.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame_______.BackgroundTransparency = 0.1

	local function _94()
		frame_______.Visible = stats_open
	end

	rivet_follow(frame_______, _94, rivet_shows[5])

	do
		do
			local _95 = Instance.new("UICorner")
			_95.CornerRadius = UDim.new(0, 10)
			_95.Parent = frame_______
		end

		do
			local _96 = Instance.new("UIPadding")
			_96.PaddingTop = UDim.new(0, 10)
			_96.PaddingLeft = UDim.new(0, 12)
			_96.PaddingRight = UDim.new(0, 12)
			_96.Parent = frame_______
		end

		do
			local _97 = Instance.new("UIListLayout")
			_97.Padding = UDim.new(0, 4)
			_97.Parent = frame_______
		end

		do
			local _98 = Instance.new("TextLabel")
			_98.Size = UDim2.new(1, 0, 0, 26)
			_98.BackgroundTransparency = 1

			local function _99()
				_98.Text = `{Hero_points_left(Hero.record)} points left`
			end

			rivet_follow(_98, _99, rivet_shows[20], rivet_shows[21], rivet_shows[26])
			_98.TextColor3 = GOLD
			_98.Font = Enum.Font.SourceSansBold
			_98.TextScaled = true
			_98.Parent = frame_______
		end

		stat_row(0, "STR").Parent = frame_______
		stat_row(2, "DEX").Parent = frame_______
		stat_row(1, "INT").Parent = frame_______
		stat_row(3, "VIT").Parent = frame_______

		local function _100()
			local stats: {any} = stats_get()
			return `Damage {stats.damage}`
		end

		line(_100(), _100, { rivet_shows[10], rivet_shows[24] }).Parent = frame_______

		local function _101()
			local stats: {any} = stats_get()
			return `Defense {stats.defense}`
		end

		line(_101(), _101, { rivet_shows[11], rivet_shows[24] }).Parent = frame_______

		local function _102()
			local stats: {any} = stats_get()
			return `Health {stats.max_health}`
		end

		line(_102(), _102, { rivet_shows[12], rivet_shows[24] }).Parent = frame_______

		local function _103()
			local stats: {any} = stats_get()
			return `Mana {stats.max_mana}`
		end

		line(_103(), _103, { rivet_shows[13], rivet_shows[24] }).Parent = frame_______

		local function _104()
			local stats: {any} = stats_get()
			local _105 = math.floor(stats.critical_chance * 1000)
			if _105 * 0 ~= 0 then rivet_whole("math.floor") end
			return `Critical {_105 / 10}%`
		end

		line(_104(), _104, { rivet_shows[9], rivet_shows[24] }).Parent = frame_______

		local function _106()
			local stats: {any} = stats_get()
			local _107 = math.floor(stats.block_chance * 1000)
			if _107 * 0 ~= 0 then rivet_whole("math.floor") end
			return `Block {_107 / 10}%`
		end

		line(_106(), _106, { rivet_shows[8], rivet_shows[24] }).Parent = frame_______

		local function _108()
			local stats: {any} = stats_get()
			local _109 = math.floor(stats.attack_speed * 100)
			if _109 * 0 ~= 0 then rivet_whole("math.floor") end
			return `Attack speed {_109 / 100}`
		end

		line(_108(), _108, { rivet_shows[7], rivet_shows[24] }).Parent = frame_______
	end

	return frame_______
end

function rivet_top.fallen_window()
	local frame________ = Instance.new("Frame")
	frame________.Size = UDim2.new(1, 0, 1, 0)
	frame________.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	frame________.BackgroundTransparency = 0.4

	local function _110()
		frame________.Visible = Vitals.record.fallen
	end

	rivet_follow(frame________, _110, rivet_shows[22])

	do
		local _111 = Instance.new("TextLabel")
		_111.AnchorPoint = Vector2.new(0.5, 0.5)
		_111.Position = UDim2.new(0.5, 0, 0.4, 0)
		_111.Size = UDim2.new(0, 420, 0, 60)
		_111.BackgroundTransparency = 1
		_111.Text = "You have fallen"
		_111.TextColor3 = LIGHT
		_111.Font = Enum.Font.SourceSansBold
		_111.TextScaled = true
		_111.Parent = frame________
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
			local _112 = Instance.new("UICorner")
			_112.CornerRadius = UDim.new(0, 8)
			_112.Parent = home
		end
	end

	home.Parent = frame________

	home.Activated:Connect(rivet_thread("`on` at screen.rivet:383", function()
		remote_go_home:FireServer()
	end, true))

	return frame________
end

do
	local function _113()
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
			rivet_show_sets(nil, nil, rivet_shows[4], rivet_shows[6])
		end, true))

		input_Menus_actions.stats.Pressed:Connect(rivet_thread("`on` at screen.rivet:398", function()
			stats_open = not stats_open
			rivet_show(rivet_shows[5])
		end, true))

		rivet_live.spawned():Connect(rivet_thread("`on` at screen.rivet:402", function(player, character, life)
			if player ~= me then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			health = humanoid.Health
			rivet_show(rivet_shows[2])
			max_health = humanoid.MaxHealth
			rivet_show(rivet_shows[3])

			rivet_tie(humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:411", function(now: number)
				health = now
				rivet_show(rivet_shows[2])
				max_health = humanoid.MaxHealth
				rivet_show(rivet_shows[3])
			end, true)), life)

			rivet_tie(humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(rivet_thread("`on` at screen.rivet:416", function()
				max_health = humanoid.MaxHealth
				rivet_show(rivet_shows[3])
			end, true)), life)

			life:Connect(rivet_thread("`on` at screen.rivet:420", function()
				health = 0
				rivet_show(rivet_shows[2])
			end, true))
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Vesteria"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = true

		do
			rivet_top.hud().Parent = screengui
			rivet_top.bag_window().Parent = screengui
			rivet_top.stats_window().Parent = screengui
			rivet_top.fallen_window().Parent = screengui

			do
				local _114 = Instance.new("TextLabel")
				_114.AnchorPoint = Vector2.new(0.5, 0)
				_114.Position = UDim2.new(0.5, 0, 0, 60)
				_114.Size = UDim2.new(0, 500, 0, 30)
				_114.BackgroundTransparency = 1
				_114.AutoLocalize = false
				_114.RichText = true

				local function _115()
					_114.Text = note
				end

				rivet_follow(_114, _115, rivet_shows[1])
				_114.TextColor3 = LIGHT
				_114.TextStrokeTransparency = 0.3
				_114.Font = Enum.Font.SourceSansBold
				_114.TextScaled = true
				_114.Parent = screengui
			end
		end

		screengui.Parent = gui
	end

	_113()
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
