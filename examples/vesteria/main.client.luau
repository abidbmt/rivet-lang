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
	local map, files, shift = "1 0 2256 1272 2268 1302 2278 3366 2284 0 2286 4506 2302 49 2303 63 2306 64 2307 63 2308 65 2309 63 2310 49 2312 243 2313 297 2314 298 2315 297 2316 307 2317 297 2318 316 2319 297 2320 325 2321 297 2322 334 2323 297 2324 344 2325 297 2326 352 2327 297 2328 360 2329 297 2330 369 2331 297 2332 376 2333 297 2334 388 2335 297 2336 396 2337 297 2338 408 2339 297 2340 420 2341 297 2342 429 2343 297 2344 441 2345 297 2346 450 2347 297 2348 460 2349 297 2350 469 2351 297 2352 483 2353 297 2354 491 2355 297 2356 500 2357 297 2358 509 2359 297 2360 520 2361 297 2362 529 2363 297 2364 539 2365 297 2366 547 2367 297 2368 559 2369 297 2370 566 2371 297 2372 575 2373 297 2374 583 2375 297 2376 595 2377 297 2378 607 2379 297 2380 619 2381 297 2382 627 2383 297 2384 636 2385 297 2386 645 2387 297 2388 654 2389 297 2390 667 2391 297 2392 678 2393 297 2394 689 2395 297 2396 701 2397 297 2398 713 2399 297 2400 725 2401 297 2402 733 2403 297 2404 745 2405 297 2406 757 2407 297 2408 770 2409 297 2410 781 2411 297 2412 793 2413 297 2414 804 2415 297 2416 243 2418 992 2419 993 2420 992 2422 996 2423 997 2424 996 2426 1017 2427 1018 2428 1017 2430 1037 2431 1038 2433 1040 2434 1041 2436 1042 2437 1043 2439 1045 2440 1046 2441 1047 2447 1040 2448 1073 2450 1173 2451 1174 2452 1175 2455 1178 2456 1179 2457 1181 2458 1182 2460 1183 2471 1184 2472 1185 2473 1186 2474 1187 2475 1190 2476 1191 2477 1192 2478 1193 2480 1195 2481 1196 2490 1190 2492 1199 2493 1200 2494 1201 2499 1173 2500 1263 2502 1272 2503 1284 2505 1286 2506 1287 2509 1290 2510 1287 2512 1587 2513 1588 2514 1589 2527 1591 2528 1592 2529 1593 2530 1594 2531 1595 2533 1597 2534 1598 2536 1599 2537 1600 2538 1601 2539 1602 2540 1603 2541 1604 2542 1605 2543 1598 2547 1591 2549 1609 2550 1610 2554 1587 2558 1615 2559 1616 2562 1615 2564 1619 2565 1620 2571 1621 2581 1622 2584 1894 2585 1902 2586 1903 2587 1902 2588 1922 2589 1902 2590 1943 2591 1902 2592 1968 2593 1902 2594 1985 2595 1902 2596 1894 2598 2740 2599 2741 2600 2742 2601 2743 2602 2744 2603 2745 2604 2746 2605 2747 2607 2749 2608 2750 2613 2751 2615 2752 2616 2753 2617 2754 2630 2755 2631 2756 2632 2757 2633 2758 2634 2751 2638 2750 2641 2741 2643 2763 2644 2764 2648 2740 2649 2908 2650 2909 2651 2910 2652 2911 2654 2913 2655 2914 2656 2915 2657 2916 2658 2917 2659 2918 2660 2919 2661 2920 2662 2921 2663 2922 2664 2923 2665 2924 2666 2914 2667 2913 2669 2929 2670 2930 2671 2932 2675 2933 2676 2934 2677 2935 2678 2936 2680 2938 2682 2939 2687 2932 2688 2939 2690 2944 2691 2945 2692 2947 2696 2948 2697 2949 2698 2950 2699 2951 2702 2947 2703 2951 2705 2955 2706 2956 2707 2958 2711 2959 2712 2960 2713 2961 2716 2958 2717 2961 2719 2965 2720 2966 2721 2968 2724 2969 2725 2968 2726 2970 2727 2968 2728 2971 2729 2968 2730 2972 2731 2968 2732 2973 2733 2968 2734 2966 2736 2978 2737 2979 2738 2980 2739 2981 2740 2982 2741 2983 2743 2985 2744 2986 2754 2987 2755 2988 2758 2991 2759 2993 2760 2994 2761 2995 2762 2996 2763 2997 2765 2999 2766 3000 2768 3001 2769 3002 2771 3003 2780 3004 2781 3005 2782 3006 2783 3007 2784 3000 2787 3010 2788 3011 2789 3012 2790 3013 2791 3014 2793 3015 2800 3016 2801 3017 2804 3018 2809 3019 2810 3020 2811 3017 2815 3010 2818 2993 2819 3025 2821 3027 2822 3028 2823 3029 2825 3030 2826 3031 2827 3032 2828 3033 2830 3035 2831 3036 2832 3037 2835 3039 2836 3040 2843 3104 2845 3105 2851 3107 2852 3108 2853 3109 2856 3112 2857 3113 2858 3114 2867 3173 2868 3174 2869 3173 2871 3197 2872 3198 2873 3197 2875 3312 2876 3317 2877 3318 2878 3317 2879 3326 2880 3317 2881 3312 2883 3372 2884 3373 2885 3372 2887 3466 2888 3467 2891 3468 2892 3467 2893 3469 2894 3467 2896 3472 2897 3473 2898 3474 2899 3475 2900 3476 2901 3477 2902 3478 2903 3479 2904 3480 2905 3481 2906 3482 2907 3485 2909 3487 2910 3488 2911 3489 2912 3490 2913 3491 2916 3494 2917 3495 2921 3466 2925 3527 2926 3528 2927 3529 2928 3528 2929 3530 2930 3528 2931 3527 2933 3659 2934 3660 2936 3662 2937 3663 2940 3666 2941 3667 2944 3670 2945 3671 2948 3674 2949 3675 2952 3678 2953 3679 2956 3682 2957 3683 2960 3686 2961 3687 2964 3690 2966 3692 2967 3693 2968 3692 2969 3694 2970 3692 2971 3695 2972 3692 2973 3696 2974 3692 2975 3697 2976 3692 2977 3698 2978 3692 2979 3699 2980 3692 2981 3700 2982 3692 2983 3701 2984 3692 2985 3702 2986 3692 2987 3703 2988 3692 2989 3704 2990 3692 2991 3705 2992 3692 2993 3706 2994 3692 2995 3707 2996 3692 2997 3708 2998 3692 2999 3709 3000 3692 3001 3710 3002 3692 3003 3711 3004 3692 3005 3712 3006 3692 3007 3713 3008 3692 3009 3714 3010 3692 3011 3715 3012 3692 3013 3716 3014 3692 3015 3717 3016 3692 3017 3718 3018 3692 3019 3719 3020 3692 3021 3720 3022 3692 3023 3721 3024 3692 3025 3722 3026 3692 3027 3723 3028 3692 3029 3724 3030 3692 3031 3725 3032 3692 3033 3726 3034 3692 3035 3727 3036 3692 3037 3728 3038 3692 3039 3729 3040 3692 3041 3730 3042 3692 3043 3731 3044 3692 3045 3732 3046 3692 3047 3733 3048 3692 3049 3734 3050 3692 3051 3735 3052 3692 3053 3736 3054 3692 3055 3737 3056 3692 3057 3738 3058 3692 3059 3690 3061 4022 3062 4023 3063 4024 3064 4023 3065 4025 3066 4023 3067 4022 3069 4030 3070 4031 3071 4032 3072 4031 3073 4033 3074 4031 3075 4034 3076 4031 3077 4035 3078 4031 3079 4030 3081 4041 3082 4042 3083 4043 3084 4042 3085 4044 3086 4042 3087 4045 3088 4042 3089 4041 3091 4241 3092 4242 3093 4243 3095 4245 3096 4246 3099 4249 3100 4250 3101 4251 3103 4253 3104 4254 3105 4255 3106 4256 3109 4259 3110 4256 3112 4265 3113 4266 3114 4267 3117 4270 3118 4271 3120 4272 3121 4273 3122 4274 3123 4273 3125 4354 3126 4355 3127 4354 3129 4359 3130 4360 3131 4359 3133 4370 3134 4371 3135 4372 3136 4373 3137 4374 3138 4375 3139 4376 3140 4377 3141 4378 3142 4379 3143 4389 3144 4390 3145 4391 3146 4392 3147 4393 3148 4394 3150 4396 3151 4397 3152 4398 3153 4399 3154 4400 3155 4401 3157 4402 3158 4403 3164 4405 3166 4406 3172 4407 3173 4408 3175 4409 3176 4410 3183 4405 3185 4413 3187 4414 3188 4415 3190 4416 3196 4417 3197 4418 3198 4419 3199 4420 3200 4413 3204 4397 3205 4413 3207 4425 3208 4426 3209 4427 3211 4428 3215 4430 3216 4431 3217 4432 3218 4433 3219 4434 3221 4435 3222 4436 3224 4437 3225 4438 3227 4439 3232 4440 3233 4441 3234 4442 3235 4443 3236 4444 3237 4436 3240 4447 3242 4448 3243 4449 3244 4450 3246 4451 3251 4452 3252 4453 3253 4454 3254 4455 3255 4456 3256 4447 3259 4459 3274 4460 3286 4461 3304 4430 3305 4461 3307 4465 3308 4466 3312 4469 3313 4470 3317 4472 3318 4473 3320 4474 3330 4475 3337 4476 3338 4477 3344 4479 3346 4480 3347 4481 3348 4482 3349 4483 3351 4484 3356 4485 3357 4486 3358 4487 3359 4488 3360 4489 3361 4479 3365 4493 3366 4494 3370 4497 3371 4494 3373 4500 3374 4501 3379 4503 3380 4504 3381 4505 3383 4506 3390 4507 3401 4508 3402 4509 3403 4510 3405 4513 3406 4514 3407 4515 3413 4519 3414 4515 3416 4522 3417 4523 3423 4525 3424 4526 3427 4529 3429 4526 3431 4532 3432 4533 3438 4535 3439 4536 3440 4535 3441 4537 3457 4538 3458 4537 3459 4540 3460 4537 3461 4535 3462 4533 3464 4544 3465 4545 3471 4547 3472 4545 3474 4554 3475 4555 3476 4556 3477 4557 3478 4558 3479 4559 3480 4560 3482 4561 3488 4563 3494 4564 3502 4566 3504 4567 3505 4568 3507 4569 3512 4570 3513 4571 3514 4572 3515 4566 3518 4575 3524 4576 3530 4578 3532 4579 3537 4575 3538 4583 3539 4584 3540 4585 3541 4586 3542 4587 3543 4588 3545 4589 3546 4590 3553 4592 3555 4593 3562 4583 3564 4597 3566 4598 3567 4599 3568 4600 3570 4601 3590 4602 3591 4603 3592 4604 3593 4597 3596 4607 3597 4608 3598 4609 3599 4610 3601 4611 3606 4612 3607 4613 3608 4614 3610 4615 3615 4607 3616 4618 3617 4619 3618 4620 3619 4621 3621 4622 3626 4623 3627 4624 3628 4625 3630 4626 3635 4618 3637 4629 3638 4630 3644 4631 3657 4633 3658 4634 3659 4635 3662 4637 3666 4641 3667 4642 3673 4643 3679 4644 3682 4646 3683 4647 3685 4649 3689 4555 3690 4649 3692 4655 3693 4656 3697 4657 3699 4658 3700 4659 3702 4660 3707 4661 3708 4662 3709 4663 3710 4664 3711 4657 3714 4667 3715 4668 3716 4669 3717 4670 3718 4671 3719 4672 3720 4673 3721 4674 3723 4675 3728 4667 3730 4678 3731 4679 3736 4656 3737 4679 3739 4684 3740 4685 3741 4686 3742 4687 3744 4688 3750 4689 3751 4690 3752 4691 3753 4692 3754 4685 3755 4684 3757 4696 3758 4697 3762 4699 3763 4700 3764 4701 3765 4702 3766 4703 3767 4704 3769 4705 3775 4706 3776 4707 3782 4708 3790 4709 3796 4711 3798 4712 3799 4713 3801 4714 3806 4715 3807 4716 3808 4717 3809 4711 3812 4720 3813 4721 3814 4722 3815 4723 3817 4724 3824 4725 3831 4726 3838 4727 3845 4728 3854 4729 3863 4730 3873 4699 3874 4730 3876 4735 3877 4736 3879 4737 3883 4739 3884 4740 3885 4741 3887 4742 3893 4743 3895 4744 3904 4745 3906 4746 3913 4747 3914 4748 3916 4749 3917 4750 3919 4751 3925 4752 3926 4753 3927 4748 3931 4739 3932 4748 3934 4758 3935 4759 3937 4760 3941 4761 3945 4763 3946 4764 3947 4765 3948 4766 3950 4767 3951 4768 3957 4770 3959 4771 3960 4772 3961 4773 3963 4774 3975 4770 3978 4777 3980 4778 3981 4779 3982 4780 3983 4781 3984 4777 3987 4784 3989 4785 3990 4786 3991 4787 3992 4788 3993 4789 3995 4790 4006 4791 4007 4792 4008 4793 4009 4784 4013 4763 4014 4784 4016 4798 4017 4799 4018 4800 4019 4801 4020 4802 4021 4803 4023 4804 4024 4805 4031 4806 4032 4807 4035 4799 4036 4807 4038 4811 4039 4812 4040 4813 4041 4815 4046 4816 4052 4817 4060 4819 4062 4820 4063 4821 4064 4822 4065 4823 4066 4824 4067 4825 4068 4826 4069 4827 4070 4819 4073 4830 4075 4831 4076 4832 4077 4833 4078 4834 4080 4835 4089 4836 4090 4837 4091 4838 4092 4830 4095 4841 4096 4842 4097 4843 4098 4844 4099 4845 4100 4846 4101 4847 4102 4848 4103 4849 4105 4850 4106 4851 4113 4841 4115 4854 4116 4855 4119 4815 4120 4855 4122 4860 4123 4861 4124 4862 4125 4863 4126 4864 4127 4865 4128 4866 4130 4867 4136 4869 4142 4870 4150 4872 4152 4873 4153 4874 4154 4875 4155 4876 4156 4877 4157 4878 4158 4879 4159 4872 4162 4882 4163 4883 4164 4884 4165 4885 4166 4886 4167 4887 4168 4888 4169 4889 4170 4890 4171 4882 4173 4893 4174 4894 4178 4897 4179 4898 4180 4899 4181 4900 4182 4901 4183 4902 4185 4903 4186 4904 4192 4906 4194 4907 4199 4897 4200 4861 4201 4897 4203 4913 4204 4914 4205 4915 4206 4916 4207 4917 4209 4918 4215 4920 4217 4921 4218 4922 4219 4923 4220 4924 4221 4925 4222 4926 4223 4927 4224 4928 4225 4920 4228 4931 4229 4932 4230 4933 4231 4934 4232 4935 4233 4936 4234 4937 4235 4938 4236 4939 4238 4940 4239 4941 4246 4931 4248 4944 4249 4945 4252 4914 4253 4945 4255 4950 4257 4951 4263 4952 4269 4954 4270 4955 4271 4956 4275 4959 4276 4960 4277 4961 4281 4964 4282 4965 4283 4966 4285 4967 4290 4968 4291 4969 4292 4970 4293 4971 4295 4974 4296 4975 4297 4976 4298 4977 4302 4980 4303 4981 4308 4985 4309 4986 4310 4987 4313 4990 4314 4991 4316 4992 4319 4994 4320 4995 4322 4996 4326 4999 4327 5000 4331 5003 4332 5004 4337 5008 4343 5009 4344 5010 4345 5011 4346 5012 4347 5013 4348 5014 4349 5015 4351 5017 4353 5018 4354 5019 4355 5020 4356 5021 4357 5017 4360 5022 4365 5023 4366 5024 4367 5025 4368 5026 4369 5017 4373 5008 4379 0", {"items.rivet", 0, "stats.rivet", 815, "levels.rivet", 989, "rivet/note.rivet", 1036, "loot.rivet", 1050, "rivet/prelude.rivet", 1226, "hero.rivet", 1248, "rivet/hits.rivet", 1810, "foes.rivet", 1871, "fight.rivet", 2817, "looks.rivet", 2905, "moves.rivet", 3045, "shop.rivet", 3164, "skills.rivet", 3301, "rivet/language.rivet", 3591, "rivet/text.rivet", 4218, "screen.rivet", 4361, "world.rivet", 5029, "main.rivet", 5223}, debug.info(1, "l") - 17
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

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function rivet_hex(colour: Color3): string
	return string.format("#%02x%02x%02x", math.floor(colour.R * 255 + 0.5), math.floor(colour.G * 255 + 0.5), math.floor(colour.B * 255 + 0.5))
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
	rivet_set(), -- shop_open
	rivet_set(), -- Stats.attack_speed
	rivet_set(), -- Stats.block_chance
	rivet_set(), -- Stats.critical_chance
	rivet_set(), -- Stats.damage
	rivet_set(), -- Stats.defense
	rivet_set(), -- Stats.max_health
	rivet_set(), -- Stats.max_mana
	rivet_set(), -- Stats.stamina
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
	rivet_set(), -- Vitals.stamina
	rivet_set(), -- Vitals.stats
	rivet_set(), -- Vitals.tired
	rivet_set(), -- Casting.cooling
	rivet_set(), -- the items of every [Stack]
	rivet_set(), -- the entries of every [Stat: int]
	rivet_set(), -- the entries of every [Slot: Item]
	rivet_set(), -- the entries of every Set[Skill]
	rivet_set(), -- Loot.count
	rivet_set(), -- Foe.level
	rivet_set(), -- Foe.health
	rivet_set(), -- Foe.max_health
	rivet_set(), -- Foe.giant
	rivet_set(), -- Keeper.name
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

rivet_watch_tag("Loot", "Part", "count", rivet_shows[34])
rivet_watch_tag("Foe", "Part", "level", rivet_shows[35])
rivet_watch_tag("Foe", "Part", "health", rivet_shows[36])
rivet_watch_tag("Foe", "Part", "max_health", rivet_shows[37])
rivet_watch_tag("Foe", "Part", "giant", rivet_shows[38])
rivet_watch_tag("Keeper", "Part", "name", rivet_shows[39])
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

local function rivet_Keeper_name(i: Instance): any
	local v = i:GetAttribute("name")

	if type(v) == "string" then
		return v
	end

	return "Shopkeeper"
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
local remote_jumped = rivet_remotes:WaitForChild("jumped")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_sell = rivet_remotes:WaitForChild("sell")
local remote_cast_seen = rivet_remotes:WaitForChild("cast_seen")
local remote_input_Fight_attack = rivet_remotes:WaitForChild("input Fight.attack")
local remote_input_Move_run = rivet_remotes:WaitForChild("input Move.run")
local remote_input_Cast_regenerate = rivet_remotes:WaitForChild("input Cast.regenerate")
local remote_input_Cast_slam = rivet_remotes:WaitForChild("input Cast.slam")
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

	function rivet_pack.buy(a1, a2)
		local at = 0
		buffer.writeu8(out, at, a1)
		at += 1
		at = int(at, a2)
		return taken(at)
	end

	function rivet_pack.sell(a1, a2)
		local at = 0
		at = int(at, a1)
		at = int(at, a2)
		return taken(at)
	end

	function rivet_unpack.cast_seen(b, x)
		local at = 0
		local a1 = buffer.readu8(b, at)
		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))
		local a3 = buffer.readf64(b, at + 13)
		return a1, a2, a3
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

local input_Move, input_Move_actions = rivet_input("Move", {
	{ "run", "Bool", { { KeyCode = Enum.KeyCode.LeftShift }, { KeyCode = Enum.KeyCode.ButtonL3 } }, "Run", "changes", remote_input_Move_run },
})

local input_Cast, input_Cast_actions = rivet_input("Cast", {
	{ "regenerate", "Bool", { { KeyCode = Enum.KeyCode.One }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Heal", "presses", remote_input_Cast_regenerate },
	{ "slam", "Bool", { { KeyCode = Enum.KeyCode.Two }, { KeyCode = Enum.KeyCode.ButtonR1 } }, "Slam", "presses", remote_input_Cast_slam },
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
	elseif shape.set then
		-- Kept as a map to true. A map to bools an older save kept holds the
		-- keys set to true, and a list holds its items.
		local out = {}

		for k, item in raw do
			local fits, value

			if item == true then
				fits, value = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			elseif item ~= false then
				fits, value = rivet_decode(shape.key, item)
			end

			if fits and value ~= nil then
				out[value] = true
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
	elseif shape.set then
		local out = {}

		for k in v do
			if shape.key == "string" and utf8.len(k) == nil then
				return false, nil
			end

			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = true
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
	elseif shape.map or shape.set then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end

		for k, item in new do
			old[k] = if shape.set then true else rivet_merge(shape.map, old[k], item)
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
}, rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[21], rivet_shows[22], rivet_shows[23], rivet_shows[30], rivet_shows[31], rivet_shows[32])

local Vitals = rivet_mine("Vitals", function()
	return {stats = {level = 1, str = 0, int = 0, dex = 0, vit = 0, damage = 0, defense = 0, max_health = 20, max_mana = 5, health_regen = 0.74, mana_regen = 1.035, attack_speed = 0, critical_chance = 0, block_chance = 0, jump = 75, walk_speed = 18, stamina = 3, luck = 1, greed = 1, wisdom = 1, woodcutting = 1, mining = 1}, mana = 5, fallen = false, stamina = 3, tired = false}
end, {
	{"stats", rivet_shape_Stats, nil},
	{"mana", "number", nil},
	{"fallen", "bool", nil},
	{"stamina", "number", nil},
	{"tired", "bool", nil},
}, rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13], rivet_shows[14], rivet_shows[15], rivet_shows[24], rivet_shows[25], rivet_shows[26], rivet_shows[27], rivet_shows[28])

local Casting = rivet_mine("Casting", function()
	return {cooling = {}}
end, {
	{"cooling", {key = {cases = {"Regeneration", "GroundSlam"}}, set = true}, nil},
}, rivet_shows[29], rivet_shows[33])

local say_in_chat, grown

function rivet_top.rivet_show_Slot(value: number)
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

function rivet_top.Effect_usable(self: {any})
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

function rivet_top.exp_for_level(level: number)
	return 7 + 5 * (level - 2) + 4 * (level - 2) ^ 2
end

@native local function exp_to_next_level(level: number)
	return rivet_top.exp_for_level(level + 1)
end

local function stat_points(level: number)
	return 3 * (level - 1)
end

rivet_top.note = ""
local notes: number = 0

local function tell(text: string)
	rivet_top.note = text
	rivet_show(rivet_shows[1])
	notes += 1
	local this_note: number = notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if notes == this_note then
			rivet_top.note = ""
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

	rivet_follow(prompt, _25, rivet_shows[34])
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
rivet_top.LEVEL_UP = Color3.fromRGB(255, 219, 12)

@native local function Hero_points_left(self: {any})
	local spent: number = 0

	for _, by: number in self.points do
		spent += by
	end

	return stat_points(self.level) - spent
end

local function leveled(who, level: number)
	say_in_chat(`<font color="{rivet_hex(rivet_top.LEVEL_UP)}"><b>{rivet_rich(who.Name)} has reached Lvl.{level}!</b></font>`)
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

	task.delay(3, rivet_thread("`after` at hero.rivet:361", function()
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

	task.delay(0.8, rivet_thread("`after` at foes.rivet:892", function()
		anchor:Destroy()
	end, true))
end

remote_struck.OnClientEvent:Connect(rivet_thread("remote `struck`", struck, true))
local WHITE: Color3 = Color3.fromRGB(245, 240, 230)
local INK: Color3 = Color3.fromRGB(30, 24, 20)
rivet_top.BAR_BACK = Color3.fromRGB(40, 20, 20)
rivet_top.BAR = Color3.fromRGB(220, 60, 50)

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

function rivet_top.chicken(d: number)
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

function rivet_top.dummy(d: number)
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

function rivet_top.look_of(foe)
	local d: number = foe.Size.X
	local _33 = rivet_Foe_kind(foe)

	if _33 == 0 then
		return shroom(d, Color3.fromRGB(235, 120, 110), false)
	elseif _33 == 1 then
		return shroom(d, Color3.fromRGB(200, 50, 45), false)
	elseif _33 == 2 then
		return shroom(d, Color3.fromRGB(140, 80, 50), true)
	elseif _33 == 3 then
		return rivet_top.chicken(d)
	else
		return rivet_top.dummy(d)
	end
end

do
	rivet_tag_signal("Foe", "Part", true):Connect(rivet_thread("`on` at looks.rivet:74", @native function(foe)
		local info: {any} = Kind_info(rivet_Foe_kind(foe))
		local look = rivet_top.look_of(foe)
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

				rivet_follow(_34, _35, rivet_shows[35], rivet_shows[38])
				_34.TextColor3 = WHITE
				_34.TextStrokeTransparency = 0.3
				_34.Font = Enum.Font.SourceSansBold
				_34.TextScaled = true
				_34.Parent = billboardgui__
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 10, 0, 24)
			frame.Size = UDim2.new(1, -20, 0, 8)
			frame.BackgroundColor3 = rivet_top.BAR_BACK
			frame.BorderSizePixel = 0

			local function _36()
				local foe_health: number = rivet_Foe_health(foe)
				frame.Visible = foe_health < rivet_Foe_max_health(foe) and foe_health > 0
			end

			rivet_follow(frame, _36, rivet_shows[36], rivet_shows[37])

			do
				do
					local _37 = Instance.new("Frame")

					local function _38()
						_37.Size = UDim2.new(math.clamp(rivet_Foe_health(foe) / rivet_Foe_max_health(foe), 0, 1), 0, 1, 0)
					end

					rivet_follow(_37, _38, rivet_shows[36], rivet_shows[37])
					_37.BackgroundColor3 = rivet_top.BAR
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

do
	local function _39()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		rivet_live.spawned():Connect(rivet_thread("`on` at moves.rivet:62", function(player, character, life)
			if player ~= me then
				return
			end

			rivet_tie(rivet_child_sure(character, "Humanoid").StateChanged:Connect(rivet_thread("`on` at moves.rivet:67", function(_, now)
				if now == Enum.HumanoidStateType.Jumping then
					remote_jumped:FireServer()
				end
			end, true)), life)
		end, true))
	end

	_39()
end

local function shelf()
	return {15, 23, 3, 4, 22, 38, 48, 46, 45, 44, 30, 31, 47, 35}
end

local function price(item: number)
	return math.max(Item_info(item).buy, 1)
end

local function Skill_info(self: number)
	if self == 0 then
		return {name = "Regeneration", about = "Heals every player near you.", mana = 5, cooldown = 10, windup = 1, radius = 10}
	else
		return {name = "Ground Slam", about = "Strikes every monster around you.", mana = 10, cooldown = 15, windup = 0.5, radius = 15 * grown()}
	end
end

function grown()
	return 1.2
end

@native local function cast_seen(skill: number, at: vector, radius: number)
	local color: Color3

	if skill == 0 then
		color = Color3.fromRGB(120, 230, 120)
	else
		color = Color3.fromRGB(150, 110, 70)
	end

	local ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.4, 1, 1)
	ring.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Color = color
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.3
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.Parent = workspace
	local clock: number = 0

	rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at skills.rivet:186", @native function(dt: number)
		clock += dt
		local wide: number = radius * 2 * math.min(clock / 0.25, 1)
		ring.Size = Vector3.new(0.4, wide, wide)
		ring.Transparency = math.lerp(0.3, 1, math.min(clock, 1))
	end, true)), ring)

	task.delay(1, rivet_thread("`after` at skills.rivet:193", function()
		ring:Destroy()
	end, true))
end

remote_cast_seen.OnClientEvent:Connect(rivet_thread("remote `cast_seen`", function(...)
	cast_seen(rivet_unpack.cast_seen(...))
end, true))

function rivet_top.icon_of(skill: number)
	if skill == 0 then
		return "rbxassetid://2528901754"
	else
		return "rbxassetid://3736598447"
	end
end

function rivet_top.language_of_locale(locale: string)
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

function rivet_top.group_sign(language: number)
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

function rivet_top.grouping(language: number)
	if language == 0 or language == 5 or language == 14 or language == 18 or language == 22 or language == 24 or language == 29 or language == 32 or language == 39 or language == 40 then
		return 3, 3, 5
	elseif language == 2 or language == 21 then
		return 3, 2, 4
	else
		return 3, 3, 4
	end
end

@native function rivet_top.commas(digits: string, language: number)
	local first: number, rest: number, least: number = rivet_top.grouping(language)
	local size: number = string.len(digits)

	if size < least then
		return digits
	end

	local sign: string = rivet_top.group_sign(language)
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
	local _40 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _40[1], _40[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

function rivet_top.language_of(player)
	return rivet_top.language_of_locale(player.LocaleId) or 13
end

function rivet_top.language_here()
	return rivet_top.language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
end

local PANEL: Color3 = Color3.fromRGB(34, 30, 40)
local EDGE: Color3 = Color3.fromRGB(90, 80, 100)
local LIGHT: Color3 = Color3.fromRGB(240, 236, 228)
local DIM: Color3 = Color3.fromRGB(160, 152, 140)
local HEALTH: Color3 = Color3.fromRGB(214, 52, 48)
rivet_top.MANA = Color3.fromRGB(60, 120, 230)
rivet_top.EXP = Color3.fromRGB(240, 200, 60)
local GOLD: Color3 = Color3.fromRGB(255, 210, 60)
rivet_top.STAMINA = Color3.fromRGB(46, 153, 46)
rivet_top.TIRED = Color3.fromRGB(255, 255, 127)
rivet_top.health = 0
rivet_top.max_health = 1
rivet_top.bag_open = false
rivet_top.stats_open = false
local picked: number? = nil
local shop_open: boolean = false

local function bar(color: Color3, filled: number, text: string, y: number, filled_get, filled_sets, text_get, text_sets)
	local frame_ = Instance.new("Frame")
	frame_.Position = UDim2.new(0, 0, 0, y)
	frame_.Size = UDim2.new(1, 0, 0, 22)
	frame_.BackgroundColor3 = PANEL
	frame_.BorderSizePixel = 0

	do
		do
			local _41 = Instance.new("UICorner")
			_41.CornerRadius = UDim.new(0, 6)
			_41.Parent = frame_
		end

		local frame__ = Instance.new("Frame")

		local function _42()
			local filled: number = if filled_get then filled_get() else filled
			frame__.Size = UDim2.new(math.clamp(filled, 0, 1), 0, 1, 0)
		end

		rivet_follow_given(frame__, _42, filled_sets)
		frame__.BackgroundColor3 = color
		frame__.BorderSizePixel = 0

		do
			do
				local _43 = Instance.new("UICorner")
				_43.CornerRadius = UDim.new(0, 6)
				_43.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _44 = Instance.new("TextLabel")
			_44.Size = UDim2.new(1, 0, 1, 0)
			_44.BackgroundTransparency = 1

			local function _45()
				local text: string = if text_get then text_get() else text
				_44.Text = text
			end

			rivet_follow_given(_44, _45, text_sets)
			_44.TextColor3 = LIGHT
			_44.TextStrokeTransparency = 0.5
			_44.Font = Enum.Font.SourceSansBold
			_44.TextScaled = true
			_44.Parent = frame_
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
			local _46 = Instance.new("TextLabel")
			_46.Size = UDim2.new(0, 140, 0, 26)
			_46.BackgroundTransparency = 1

			local function _47()
				_46.Text = `Lvl.{hero.level}`
			end

			rivet_follow(_46, _47, rivet_shows[22])
			_46.TextColor3 = LIGHT
			_46.TextStrokeTransparency = 0.4
			_46.Font = Enum.Font.SourceSansBold
			_46.TextScaled = true
			_46.TextXAlignment = Enum.TextXAlignment.Left
			_46.Parent = frame___
		end

		do
			local _48 = Instance.new("TextLabel")
			_48.Position = UDim2.new(1, -140, 0, 0)
			_48.Size = UDim2.new(0, 140, 0, 26)
			_48.BackgroundTransparency = 1

			local function _49()
				_48.Text = grouped(hero.gold, 0, 13) .. " gold"
			end

			rivet_follow(_48, _49, rivet_shows[21])
			_48.TextColor3 = GOLD
			_48.TextStrokeTransparency = 0.4
			_48.Font = Enum.Font.SourceSansBold
			_48.TextScaled = true
			_48.TextXAlignment = Enum.TextXAlignment.Right
			_48.Parent = frame___
		end

		local function _50()
			return rivet_top.health / rivet_top.max_health
		end

		local function _51()
			local _52 = math.floor(rivet_top.health)
			if _52 * 0 ~= 0 then rivet_whole("math.floor") end
			local _53 = _52
			local _54 = math.floor(rivet_top.max_health)
			if _54 * 0 ~= 0 then rivet_whole("math.floor") end
			return `{_53} / {_54}`
		end

		bar(HEALTH, _50(), _51(), 30, _50, { rivet_shows[2], rivet_shows[3] }, _51, { rivet_shows[2], rivet_shows[3] }).Parent = frame___

		local function _55()
			return vitals.mana / vitals.stats.max_mana
		end

		local function _56()
			local _57 = math.floor(vitals.mana)
			if _57 * 0 ~= 0 then rivet_whole("math.floor") end
			return `{_57} / {vitals.stats.max_mana}`
		end

		bar(rivet_top.MANA, _55(), _56(), 56, _55, { rivet_shows[14], rivet_shows[25], rivet_shows[27] }, _56, { rivet_shows[14], rivet_shows[25], rivet_shows[27] }).Parent = frame___

		local function _58()
			local next_: number = next_get()
			return hero.exp / next_
		end

		local function _59()
			local next_: number = next_get()
			local _60 = math.floor(hero.exp)
			if _60 * 0 ~= 0 then rivet_whole("math.floor") end
			local _61 = _60
			local _62 = math.floor(next_)
			if _62 * 0 ~= 0 then rivet_whole("math.floor") end
			return `{_61} / {_62} exp`
		end

		bar(rivet_top.EXP, _58(), _59(), 82, _58, { rivet_shows[19], rivet_shows[22] }, _59, { rivet_shows[19], rivet_shows[22] }).Parent = frame___
	end

	return frame___
end

function rivet_top.stack_text(stack: {any})
	local stack_count__: number = stack.count
	return if stack_count__ > 1 then `{stack_count__}` else ""
end

function rivet_top.cell(stack: {any}, place: number)
	local function info_get()
		return Item_info(stack.item)
	end

	local button = Instance.new("ImageButton")
	button.Size = UDim2.new(0, 52, 0, 52)

	local function _63()
		if picked == place then
			button.BackgroundColor3 = EDGE
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _63, rivet_shows[6])

	local function _64()
		local info: {any} = info_get()
		button.Image = info.icon
	end

	rivet_follow(button, _64, rivet_shows[17])

	do
		do
			local _65 = Instance.new("UICorner")
			_65.CornerRadius = UDim.new(0, 6)
			_65.Parent = button
		end

		do
			local _66 = Instance.new("TextLabel")
			_66.AnchorPoint = Vector2.new(1, 1)
			_66.Position = UDim2.new(1, -3, 1, -1)
			_66.Size = UDim2.new(0, 30, 0, 18)
			_66.BackgroundTransparency = 1

			local function _67()
				_66.Text = rivet_top.stack_text(stack)
			end

			rivet_follow(_66, _67, rivet_shows[16])
			_66.TextColor3 = LIGHT
			_66.TextStrokeTransparency = 0.3
			_66.Font = Enum.Font.SourceSansBold
			_66.TextScaled = true
			_66.TextXAlignment = Enum.TextXAlignment.Right
			_66.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:132", function()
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

	local function _68()
		local item: number? = item_get()
		button.Text = rivet_top.rivet_show_Slot(slot) .. ": " .. ((if item ~= nil then Item_info(item).name else nil) or "nothing")
	end

	rivet_follow(button, _68, rivet_shows[20], rivet_shows[32])

	local function _69()
		local item: number? = item_get()

		if item == nil then
			button.TextColor3 = DIM
		else
			button.TextColor3 = LIGHT
		end
	end

	rivet_follow(button, _69, rivet_shows[20], rivet_shows[32])
	button.Font = Enum.Font.SourceSans
	button.TextScaled = true
	button.TextXAlignment = Enum.TextXAlignment.Left

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:152", function()
		if item ~= nil then
			local _70 = buffer.create(1)
			buffer.writeu8(_70, 0, slot)
			remote_unequip:FireServer(_70)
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

	local _71 = Hero.record.bag
	return _71[place] or rivet_past_end(_71, place)
end

function rivet_top.action_text(stack: {any}?)
	local info: {any} = if stack ~= nil then Item_info(stack.item) else nil

	if info == nil then
		return ""
	end

	if info.slot ~= nil then
		return "Wear"
	else
		local _73
		local it_______________________________: {any}? = info.effect

		if it_______________________________ ~= nil then
			_73 = rivet_top.Effect_usable(it_______________________________)
		else
			_73 = nil
		end

		local _72 = _73

		if _72 == nil then
			_72 = false
		end

		if _72 then
			return "Use"
		else
			return ""
		end
	end
end

function rivet_top.drop_text(stack: {any}?)
	local held: {any} = stack

	if held == nil then
		return ""
	end

	return if shop_open then "Sell for " .. grouped(Item_info(held.item).sell * held.count, 0, 13) else "Drop"
end

function rivet_top.bag_window()
	local frame____ = Instance.new("Frame")
	frame____.AnchorPoint = Vector2.new(1, 0.5)
	frame____.Position = UDim2.new(1, -16, 0.5, 0)
	frame____.Size = UDim2.new(0, 380, 0, 520)
	frame____.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame____.BackgroundTransparency = 0.1

	local function _74()
		frame____.Visible = rivet_top.bag_open
	end

	rivet_follow(frame____, _74, rivet_shows[4])

	do
		local _75 = Instance.new("UICorner")
		_75.CornerRadius = UDim.new(0, 10)
		_75.Parent = frame____
	end

	do
		local _76 = Instance.new("UIPadding")
		_76.PaddingTop = UDim.new(0, 10)
		_76.PaddingLeft = UDim.new(0, 10)
		_76.PaddingRight = UDim.new(0, 10)
		_76.Parent = frame____
	end

	do
		local _77 = Instance.new("TextLabel")
		_77.Size = UDim2.new(1, 0, 0, 26)
		_77.BackgroundTransparency = 1

		local function _78()
			_77.Text = `Bag  {#Hero.record.bag} / {40}`
		end

		rivet_follow(_77, _78, rivet_shows[18], rivet_shows[30])
		_77.TextColor3 = LIGHT
		_77.Font = Enum.Font.SourceSansBold
		_77.TextScaled = true
		_77.Parent = frame____
	end

	local frame_____ = Instance.new("Frame")
	frame_____.Position = UDim2.new(0, 0, 0, 32)
	frame_____.Size = UDim2.new(1, 0, 0, 180)
	frame_____.BackgroundTransparency = 1

	do
		do
			local _79 = Instance.new("UIListLayout")
			_79.Padding = UDim.new(0, 2)
			_79.Parent = frame_____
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
			local _80 = Instance.new("UIGridLayout")
			_80.CellSize = UDim2.new(0, 52, 0, 52)
			_80.CellPadding = UDim2.new(0, 6, 0, 6)
			_80.Parent = scrollingframe
		end

		@native local function _81()
			for place: number, stack: {any} in Hero.record.bag do
				rivet_top.cell(stack, place).Parent = scrollingframe
			end
		end

		rivet_remake(scrollingframe, _81, rivet_shows[18])
	end

	scrollingframe.Parent = frame____

	do
		local _82 = Instance.new("TextLabel")
		_82.Position = UDim2.new(0, 0, 0, 446)
		_82.Size = UDim2.new(1, 0, 0, 22)
		_82.BackgroundTransparency = 1

		local function _83()
			local _85
			local it________________________________: {any}? = picked_stack()

			if it________________________________ ~= nil then
				_85 = Item_info(it________________________________.item).about
			else
				_85 = nil
			end

			local _84 = _85

			if _84 == nil then
				_84 = ""
			end

			_82.Text = _84
		end

		rivet_follow(_82, _83, rivet_shows[6], rivet_shows[17], rivet_shows[18], rivet_shows[30])
		_82.TextColor3 = DIM
		_82.Font = Enum.Font.SourceSans
		_82.TextScaled = true
		_82.Parent = frame____
	end

	local act = Instance.new("TextButton")
	act.Position = UDim2.new(0, 0, 0, 474)
	act.Size = UDim2.new(0.48, 0, 0, 34)
	act.BackgroundColor3 = EDGE

	local function _86()
		act.Text = rivet_top.action_text(picked_stack())
	end

	rivet_follow(act, _86, rivet_shows[6], rivet_shows[17], rivet_shows[18], rivet_shows[30])
	act.TextColor3 = LIGHT
	act.Font = Enum.Font.SourceSansBold
	act.TextScaled = true

	local function _87()
		act.Visible = rivet_top.action_text(picked_stack()) ~= ""
	end

	rivet_follow(act, _87, rivet_shows[6], rivet_shows[17], rivet_shows[18], rivet_shows[30])
	act.Parent = frame____
	local drop = Instance.new("TextButton")
	drop.Position = UDim2.new(0.52, 0, 0, 474)
	drop.Size = UDim2.new(0.48, 0, 0, 34)
	drop.BackgroundColor3 = EDGE

	local function _88()
		drop.Text = rivet_top.drop_text(picked_stack())
	end

	rivet_follow(drop, _88, rivet_shows[6], rivet_shows[7], rivet_shows[16], rivet_shows[17], rivet_shows[18], rivet_shows[30])
	drop.TextColor3 = LIGHT
	drop.Font = Enum.Font.SourceSansBold
	drop.TextScaled = true

	local function _89()
		drop.Visible = picked_stack() ~= nil
	end

	rivet_follow(drop, _89, rivet_shows[6], rivet_shows[18], rivet_shows[30])
	drop.Parent = frame____

	act.Activated:Connect(rivet_thread("`on` at screen.rivet:268", function()
		local place: number = picked

		if place == nil then
			return
		end

		local info: {any}
		local it_________________________________: {any}? = picked_stack()

		if it_________________________________ ~= nil then
			info = Item_info(it_________________________________.item)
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

	drop.Activated:Connect(rivet_thread("`on` at screen.rivet:280", function()
		local place: number = picked

		if place == nil then
			return
		end

		local stack: {any} = picked_stack()

		if stack == nil then
			return
		end

		picked = nil
		rivet_show(rivet_shows[6])

		if shop_open then
			rivet_ask(remote_sell, "sell", rivet_pack.sell(place, stack.count))
		else
			remote_drop_item:FireServer(rivet_pack.drop_item(place))
		end
	end))

	return frame____
end

local function stat_row(stat: number, name: string)
	local frame______ = Instance.new("Frame")
	frame______.Size = UDim2.new(1, 0, 0, 30)
	frame______.BackgroundTransparency = 1

	do
		local _90 = Instance.new("TextLabel")
		_90.Size = UDim2.new(1, -40, 1, 0)
		_90.BackgroundTransparency = 1

		local function _91()
			_90.Text = `{name}  {Hero.record.points[stat] or 0}`
		end

		rivet_follow(_90, _91, rivet_shows[23], rivet_shows[31])
		_90.TextColor3 = LIGHT
		_90.Font = Enum.Font.SourceSansBold
		_90.TextScaled = true
		_90.TextXAlignment = Enum.TextXAlignment.Left
		_90.Parent = frame______
	end

	local plus = Instance.new("TextButton")
	plus.Position = UDim2.new(1, -34, 0, 0)
	plus.Size = UDim2.new(0, 34, 1, 0)
	plus.BackgroundColor3 = EDGE
	plus.Text = "+"
	plus.TextColor3 = LIGHT
	plus.Font = Enum.Font.SourceSansBold
	plus.TextScaled = true

	local function _92()
		plus.Visible = Hero_points_left(Hero.record) > 0
	end

	rivet_follow(plus, _92, rivet_shows[22], rivet_shows[23], rivet_shows[31])
	plus.Parent = frame______

	plus.Activated:Connect(rivet_thread("`on` at screen.rivet:317", function()
		local _93 = buffer.create(1)
		buffer.writeu8(_93, 0, stat)
		remote_raise:FireServer(_93)
	end, true))

	return frame______
end

local function line(text: string, text_get_, text_sets_)
	local _94 = Instance.new("TextLabel")
	_94.Size = UDim2.new(1, 0, 0, 22)
	_94.BackgroundTransparency = 1

	local function _95()
		local text: string = if text_get_ then text_get_() else text
		_94.Text = text
	end

	rivet_follow_given(_94, _95, text_sets_)
	_94.TextColor3 = DIM
	_94.Font = Enum.Font.SourceSans
	_94.TextScaled = true
	_94.TextXAlignment = Enum.TextXAlignment.Left
	return _94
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

	local function _96()
		frame_______.Visible = rivet_top.stats_open
	end

	rivet_follow(frame_______, _96, rivet_shows[5])

	do
		do
			local _97 = Instance.new("UICorner")
			_97.CornerRadius = UDim.new(0, 10)
			_97.Parent = frame_______
		end

		do
			local _98 = Instance.new("UIPadding")
			_98.PaddingTop = UDim.new(0, 10)
			_98.PaddingLeft = UDim.new(0, 12)
			_98.PaddingRight = UDim.new(0, 12)
			_98.Parent = frame_______
		end

		do
			local _99 = Instance.new("UIListLayout")
			_99.Padding = UDim.new(0, 4)
			_99.Parent = frame_______
		end

		do
			local _100 = Instance.new("TextLabel")
			_100.Size = UDim2.new(1, 0, 0, 26)
			_100.BackgroundTransparency = 1

			local function _101()
				_100.Text = `{Hero_points_left(Hero.record)} points left`
			end

			rivet_follow(_100, _101, rivet_shows[22], rivet_shows[23], rivet_shows[31])
			_100.TextColor3 = GOLD
			_100.Font = Enum.Font.SourceSansBold
			_100.TextScaled = true
			_100.Parent = frame_______
		end

		stat_row(0, "STR").Parent = frame_______
		stat_row(2, "DEX").Parent = frame_______
		stat_row(1, "INT").Parent = frame_______
		stat_row(3, "VIT").Parent = frame_______

		local function _102()
			local stats: {any} = stats_get()
			return `Damage {stats.damage}`
		end

		line(_102(), _102, { rivet_shows[11], rivet_shows[27] }).Parent = frame_______

		local function _103()
			local stats: {any} = stats_get()
			return `Defense {stats.defense}`
		end

		line(_103(), _103, { rivet_shows[12], rivet_shows[27] }).Parent = frame_______

		local function _104()
			local stats: {any} = stats_get()
			return `Health {stats.max_health}`
		end

		line(_104(), _104, { rivet_shows[13], rivet_shows[27] }).Parent = frame_______

		local function _105()
			local stats: {any} = stats_get()
			return `Mana {stats.max_mana}`
		end

		line(_105(), _105, { rivet_shows[14], rivet_shows[27] }).Parent = frame_______

		local function _106()
			local stats: {any} = stats_get()
			local _107 = math.floor(stats.critical_chance * 1000)
			if _107 * 0 ~= 0 then rivet_whole("math.floor") end
			return `Critical {_107 / 10}%`
		end

		line(_106(), _106, { rivet_shows[10], rivet_shows[27] }).Parent = frame_______

		local function _108()
			local stats: {any} = stats_get()
			local _109 = math.floor(stats.block_chance * 1000)
			if _109 * 0 ~= 0 then rivet_whole("math.floor") end
			return `Block {_109 / 10}%`
		end

		line(_108(), _108, { rivet_shows[9], rivet_shows[27] }).Parent = frame_______

		local function _110()
			local stats: {any} = stats_get()
			local _111 = math.floor(stats.attack_speed * 100)
			if _111 * 0 ~= 0 then rivet_whole("math.floor") end
			return `Attack speed {_111 / 100}`
		end

		line(_110(), _110, { rivet_shows[8], rivet_shows[27] }).Parent = frame_______
	end

	return frame_______
end

function rivet_top.stamina_bar()
	local vitals: {any} = Vitals.record

	local function most_get()
		return vitals.stats.stamina
	end

	local frame________ = Instance.new("Frame")
	frame________.AnchorPoint = Vector2.new(0, 0.5)
	frame________.Position = UDim2.new(0.5, 60, 0.5, 0)

	local function _112()
		local most: number = most_get()
		frame________.Size = UDim2.new(0, 10, 0, most * 10)
	end

	rivet_follow(frame________, _112, rivet_shows[15], rivet_shows[27])
	frame________.BackgroundColor3 = PANEL

	local function _113()
		if vitals.tired then
			frame________.BorderSizePixel = 2
		else
			frame________.BorderSizePixel = 0
		end
	end

	rivet_follow(frame________, _113, rivet_shows[28])
	frame________.BorderColor3 = rivet_top.TIRED

	local function _114()
		local most: number = most_get()
		frame________.Visible = vitals.stamina < most
	end

	rivet_follow(frame________, _114, rivet_shows[15], rivet_shows[26], rivet_shows[27])

	do
		do
			local _115 = Instance.new("Frame")
			_115.AnchorPoint = Vector2.new(0, 1)
			_115.Position = UDim2.new(0, 0, 1, 0)

			local function _116()
				local most: number = most_get()
				_115.Size = UDim2.new(1, 0, math.clamp(vitals.stamina / most, 0, 1), 0)
			end

			rivet_follow(_115, _116, rivet_shows[15], rivet_shows[26], rivet_shows[27])
			_115.BackgroundColor3 = rivet_top.STAMINA
			_115.BorderSizePixel = 0
			_115.Parent = frame________
		end
	end

	return frame________
end

function rivet_top.skill_button(skill: number, action)
	local info: {any} = Skill_info(skill)

	local function cooling_get()
		return Casting.record.cooling[skill] ~= nil
	end

	local function short_get()
		return Vitals.record.mana < info.mana
	end

	local frame_________ = Instance.new("Frame")
	frame_________.Size = UDim2.new(0, 64, 0, 64)
	frame_________.BackgroundColor3 = PANEL
	frame_________.BorderSizePixel = 0

	do
		do
			local _117 = Instance.new("UICorner")
			_117.CornerRadius = UDim.new(0, 8)
			_117.Parent = frame_________
		end

		do
			local _118 = Instance.new("ImageLabel")
			_118.Size = UDim2.new(1, 0, 1, 0)
			_118.BackgroundTransparency = 1
			_118.Image = rivet_top.icon_of(skill)

			local function _119()
				local cooling: boolean = cooling_get()
				local short_: boolean = short_get()

				if cooling or short_ then
					_118.ImageTransparency = 0.6
				else
					_118.ImageTransparency = 0
				end
			end

			rivet_follow(_118, _119, rivet_shows[25], rivet_shows[29], rivet_shows[33])
			_118.Parent = frame_________
		end

		do
			local _120 = Instance.new("InputActionLabel")
			_120.AnchorPoint = Vector2.new(0, 0)
			_120.Position = UDim2.new(0, 2, 0, 2)
			_120.Size = UDim2.new(0, 20, 0, 20)
			_120.InputAction = action
			_120.Parent = frame_________
		end

		do
			local _121 = Instance.new("TextLabel")
			_121.AnchorPoint = Vector2.new(0.5, 0)
			_121.Position = UDim2.new(0.5, 0, 1, 2)
			_121.Size = UDim2.new(1, 20, 0, 16)
			_121.BackgroundTransparency = 1
			_121.Text = `{info.name}  {info.mana} MP`

			local function _122()
				local short_: boolean = short_get()

				if short_ then
					_121.TextColor3 = HEALTH
				else
					_121.TextColor3 = DIM
				end
			end

			rivet_follow(_121, _122, rivet_shows[25])
			_121.TextStrokeTransparency = 0.5
			_121.Font = Enum.Font.SourceSans
			_121.TextScaled = true
			_121.Parent = frame_________
		end
	end

	return frame_________
end

function rivet_top.skill_bar()
	local frame__________ = Instance.new("Frame")
	frame__________.AnchorPoint = Vector2.new(0.5, 1)
	frame__________.Position = UDim2.new(0.5, 0, 1, -30)
	frame__________.Size = UDim2.new(0, 140, 0, 64)
	frame__________.BackgroundTransparency = 1

	do
		do
			local _123 = Instance.new("UIListLayout")
			_123.FillDirection = Enum.FillDirection.Horizontal
			_123.Padding = UDim.new(0, 12)
			_123.Parent = frame__________
		end

		rivet_top.skill_button(0, input_Cast_actions.regenerate).Parent = frame__________
		rivet_top.skill_button(1, input_Cast_actions.slam).Parent = frame__________
	end

	return frame__________
end

function rivet_top.ware(item: number)
	local info: {any} = Item_info(item)
	local cost: number = price(item)
	local frame___________ = Instance.new("Frame")
	frame___________.Size = UDim2.new(1, 0, 0, 44)
	frame___________.BackgroundColor3 = PANEL
	frame___________.BorderSizePixel = 0

	do
		local _124 = Instance.new("UICorner")
		_124.CornerRadius = UDim.new(0, 6)
		_124.Parent = frame___________
	end

	do
		local _125 = Instance.new("ImageLabel")
		_125.Size = UDim2.new(0, 44, 0, 44)
		_125.BackgroundTransparency = 1
		_125.Image = info.icon
		_125.Parent = frame___________
	end

	do
		local _126 = Instance.new("TextLabel")
		_126.Position = UDim2.new(0, 52, 0, 2)
		_126.Size = UDim2.new(1, -140, 0, 22)
		_126.BackgroundTransparency = 1
		_126.Text = info.name
		_126.TextColor3 = LIGHT
		_126.Font = Enum.Font.SourceSansBold
		_126.TextScaled = true
		_126.TextXAlignment = Enum.TextXAlignment.Left
		_126.Parent = frame___________
	end

	do
		local _127 = Instance.new("TextLabel")
		_127.Position = UDim2.new(0, 52, 0, 24)
		_127.Size = UDim2.new(1, -140, 0, 18)
		_127.BackgroundTransparency = 1
		_127.Text = grouped(cost, 0, 13) .. " gold"

		local function _128()
			if Hero.record.gold >= cost then
				_127.TextColor3 = GOLD
			else
				_127.TextColor3 = DIM
			end
		end

		rivet_follow(_127, _128, rivet_shows[21])
		_127.Font = Enum.Font.SourceSans
		_127.TextScaled = true
		_127.TextXAlignment = Enum.TextXAlignment.Left
		_127.Parent = frame___________
	end

	local buying = Instance.new("TextButton")
	buying.AnchorPoint = Vector2.new(1, 0.5)
	buying.Position = UDim2.new(1, -6, 0.5, 0)
	buying.Size = UDim2.new(0, 76, 0, 32)
	buying.BackgroundColor3 = EDGE
	buying.Text = "Buy"
	buying.TextColor3 = LIGHT
	buying.Font = Enum.Font.SourceSansBold
	buying.TextScaled = true

	do
		do
			local _129 = Instance.new("UICorner")
			_129.CornerRadius = UDim.new(0, 6)
			_129.Parent = buying
		end
	end

	buying.Parent = frame___________

	buying.Activated:Connect(rivet_thread("`on` at screen.rivet:493", function()
		rivet_ask(remote_buy, "buy", rivet_pack.buy(item, 1))
	end))

	return frame___________
end

function rivet_top.shop_window()
	local frame____________ = Instance.new("Frame")
	frame____________.AnchorPoint = Vector2.new(0, 0.5)
	frame____________.Position = UDim2.new(0, 16, 0.5, -40)
	frame____________.Size = UDim2.new(0, 320, 0, 460)
	frame____________.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame____________.BackgroundTransparency = 0.1

	local function _130()
		frame____________.Visible = shop_open
	end

	rivet_follow(frame____________, _130, rivet_shows[7])

	do
		local _131 = Instance.new("UICorner")
		_131.CornerRadius = UDim.new(0, 10)
		_131.Parent = frame____________
	end

	do
		local _132 = Instance.new("UIPadding")
		_132.PaddingTop = UDim.new(0, 10)
		_132.PaddingLeft = UDim.new(0, 10)
		_132.PaddingRight = UDim.new(0, 10)
		_132.Parent = frame____________
	end

	do
		local _133 = Instance.new("TextLabel")
		_133.Size = UDim2.new(1, -40, 0, 26)
		_133.BackgroundTransparency = 1
		_133.Text = "Shop"
		_133.TextColor3 = LIGHT
		_133.Font = Enum.Font.SourceSansBold
		_133.TextScaled = true
		_133.TextXAlignment = Enum.TextXAlignment.Left
		_133.Parent = frame____________
	end

	local close = Instance.new("TextButton")
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, 0, 0, 0)
	close.Size = UDim2.new(0, 30, 0, 26)
	close.BackgroundColor3 = EDGE
	close.Text = "X"
	close.TextColor3 = LIGHT
	close.Font = Enum.Font.SourceSansBold
	close.TextScaled = true
	close.Parent = frame____________

	close.Activated:Connect(rivet_thread("`on` at screen.rivet:532", function()
		shop_open = false
		rivet_show(rivet_shows[7])
	end, true))

	local scrollingframe_ = Instance.new("ScrollingFrame")
	scrollingframe_.Position = UDim2.new(0, 0, 0, 34)
	scrollingframe_.Size = UDim2.new(1, 0, 1, -44)
	scrollingframe_.BackgroundTransparency = 1
	scrollingframe_.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingframe_.CanvasSize = UDim2.new(0, 0, 0, 0)

	do
		do
			local _134 = Instance.new("UIListLayout")
			_134.Padding = UDim.new(0, 4)
			_134.Parent = scrollingframe_
		end

		do
			for _, item: number in shelf() do
				rivet_top.ware(item).Parent = scrollingframe_
			end
		end
	end

	scrollingframe_.Parent = frame____________
	return frame____________
end

function rivet_top.fallen_window()
	local frame_____________ = Instance.new("Frame")
	frame_____________.Size = UDim2.new(1, 0, 1, 0)
	frame_____________.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	frame_____________.BackgroundTransparency = 0.4

	local function _135()
		frame_____________.Visible = Vitals.record.fallen
	end

	rivet_follow(frame_____________, _135, rivet_shows[24])

	do
		local _136 = Instance.new("TextLabel")
		_136.AnchorPoint = Vector2.new(0.5, 0.5)
		_136.Position = UDim2.new(0.5, 0, 0.4, 0)
		_136.Size = UDim2.new(0, 420, 0, 60)
		_136.BackgroundTransparency = 1
		_136.Text = "You have fallen"
		_136.TextColor3 = LIGHT
		_136.Font = Enum.Font.SourceSansBold
		_136.TextScaled = true
		_136.Parent = frame_____________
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
			local _137 = Instance.new("UICorner")
			_137.CornerRadius = UDim.new(0, 8)
			_137.Parent = home
		end
	end

	home.Parent = frame_____________

	home.Activated:Connect(rivet_thread("`on` at screen.rivet:583", function()
		remote_go_home:FireServer()
	end, true))

	return frame_____________
end

do
	local function _138()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:591")

		if gui == nil then
			return
		end

		input_Menus_actions.bag.Pressed:Connect(rivet_thread("`on` at screen.rivet:593", function()
			rivet_top.bag_open = not rivet_top.bag_open
			picked = nil
			rivet_show_sets(nil, nil, rivet_shows[4], rivet_shows[6])
		end, true))

		input_Menus_actions.stats.Pressed:Connect(rivet_thread("`on` at screen.rivet:598", function()
			rivet_top.stats_open = not rivet_top.stats_open
			shop_open = false
			rivet_show_sets(nil, nil, rivet_shows[5], rivet_shows[7])
		end, true))

		rivet_tag_signal("Keeper", "Part", true):Connect(rivet_thread("`on` at screen.rivet:603", function(keeper)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Shop"

			local function _139()
				prompt.ObjectText = rivet_Keeper_name(keeper)
			end

			rivet_follow(prompt, _139, rivet_shows[39])
			prompt.MaxActivationDistance = 12
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			prompt.Parent = keeper

			prompt.Triggered:Connect(rivet_thread("`on` at screen.rivet:613", function()
				shop_open = true
				rivet_top.stats_open = false
				rivet_top.bag_open = true
				rivet_show_sets(nil, nil, rivet_shows[4], rivet_shows[5], rivet_shows[7])
			end, true))

			prompt.PromptHidden:Connect(rivet_thread("`on` at screen.rivet:619", function()
				shop_open = false
				rivet_show(rivet_shows[7])
			end, true))
		end, true))

		rivet_live.spawned():Connect(rivet_thread("`on` at screen.rivet:624", function(player, character, life)
			if player ~= me then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			rivet_top.health = humanoid.Health
			rivet_show(rivet_shows[2])
			rivet_top.max_health = humanoid.MaxHealth
			rivet_show(rivet_shows[3])

			rivet_tie(humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:633", function(now: number)
				rivet_top.health = now
				rivet_show(rivet_shows[2])
				rivet_top.max_health = humanoid.MaxHealth
				rivet_show(rivet_shows[3])
			end, true)), life)

			rivet_tie(humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(rivet_thread("`on` at screen.rivet:638", function()
				rivet_top.max_health = humanoid.MaxHealth
				rivet_show(rivet_shows[3])
			end, true)), life)

			life:Connect(rivet_thread("`on` at screen.rivet:642", function()
				rivet_top.health = 0
				rivet_show(rivet_shows[2])
			end, true))
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Vesteria"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = true

		do
			rivet_top.hud().Parent = screengui
			rivet_top.skill_bar().Parent = screengui
			rivet_top.stamina_bar().Parent = screengui
			rivet_top.bag_window().Parent = screengui
			rivet_top.stats_window().Parent = screengui
			rivet_top.shop_window().Parent = screengui
			rivet_top.fallen_window().Parent = screengui

			do
				local _140 = Instance.new("TextLabel")
				_140.AnchorPoint = Vector2.new(0.5, 0)
				_140.Position = UDim2.new(0.5, 0, 0, 60)
				_140.Size = UDim2.new(0, 500, 0, 30)
				_140.BackgroundTransparency = 1
				_140.AutoLocalize = false
				_140.RichText = true

				local function _141()
					_140.Text = rivet_top.note
				end

				rivet_follow(_140, _141, rivet_shows[1])
				_140.TextColor3 = LIGHT
				_140.TextStrokeTransparency = 0.3
				_140.Font = Enum.Font.SourceSansBold
				_140.TextScaled = true
				_140.Parent = screengui
			end
		end

		screengui.Parent = gui
	end

	_138()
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
			usable = rivet_top.Effect_usable,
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
		exp_for_level = rivet_top.exp_for_level,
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
	["moves"] = {},
	["shop"] = {
		shelf = shelf,
		price = price,
	},
	["skills"] = {
		icon_of = rivet_top.icon_of,
		Skill = {
			Regeneration = 0,
			GroundSlam = 1,
			info = Skill_info,
		},
	},
	["world"] = {},
}
