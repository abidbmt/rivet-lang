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
	local map, files, shift = "1 0 2195 1270 2207 1300 2217 3364 2223 0 2225 4504 2241 49 2242 63 2245 64 2246 63 2247 65 2248 63 2249 49 2251 243 2252 297 2253 298 2254 297 2255 307 2256 297 2257 316 2258 297 2259 325 2260 297 2261 334 2262 297 2263 344 2264 297 2265 352 2266 297 2267 360 2268 297 2269 369 2270 297 2271 376 2272 297 2273 388 2274 297 2275 396 2276 297 2277 408 2278 297 2279 420 2280 297 2281 429 2282 297 2283 441 2284 297 2285 450 2286 297 2287 460 2288 297 2289 469 2290 297 2291 483 2292 297 2293 491 2294 297 2295 500 2296 297 2297 509 2298 297 2299 520 2300 297 2301 529 2302 297 2303 539 2304 297 2305 547 2306 297 2307 559 2308 297 2309 566 2310 297 2311 575 2312 297 2313 583 2314 297 2315 595 2316 297 2317 607 2318 297 2319 619 2320 297 2321 627 2322 297 2323 636 2324 297 2325 645 2326 297 2327 654 2328 297 2329 667 2330 297 2331 678 2332 297 2333 689 2334 297 2335 701 2336 297 2337 713 2338 297 2339 725 2340 297 2341 733 2342 297 2343 745 2344 297 2345 757 2346 297 2347 770 2348 297 2349 781 2350 297 2351 793 2352 297 2353 804 2354 297 2355 243 2357 992 2358 993 2359 992 2361 996 2362 997 2363 996 2365 1017 2366 1018 2367 1017 2369 1037 2370 1038 2372 1040 2373 1041 2375 1042 2376 1043 2378 1045 2379 1046 2380 1047 2386 1040 2387 1073 2389 1173 2390 1174 2391 1175 2394 1178 2395 1179 2396 1181 2397 1182 2399 1183 2410 1184 2411 1185 2412 1186 2413 1187 2414 1190 2415 1191 2416 1192 2417 1193 2419 1195 2420 1196 2429 1190 2431 1199 2432 1200 2433 1201 2438 1173 2440 1270 2441 1282 2443 1284 2444 1285 2447 1288 2448 1285 2450 1585 2451 1586 2452 1587 2465 1589 2466 1590 2467 1591 2468 1592 2469 1593 2471 1595 2472 1596 2474 1597 2475 1598 2476 1599 2477 1600 2478 1601 2479 1602 2480 1603 2481 1596 2485 1589 2487 1607 2488 1608 2492 1585 2496 1613 2497 1614 2500 1613 2502 1617 2503 1618 2509 1619 2519 1620 2522 1892 2523 1900 2524 1901 2525 1900 2526 1920 2527 1900 2528 1941 2529 1900 2530 1966 2531 1900 2532 1983 2533 1900 2534 1892 2536 2738 2537 2739 2538 2740 2539 2741 2540 2742 2541 2743 2542 2744 2543 2745 2545 2747 2546 2748 2551 2749 2553 2750 2554 2751 2555 2752 2568 2753 2569 2754 2570 2755 2571 2756 2572 2749 2576 2748 2579 2739 2581 2761 2582 2762 2586 2738 2587 2906 2588 2907 2589 2908 2590 2909 2592 2911 2593 2912 2594 2913 2595 2914 2596 2915 2597 2916 2598 2917 2599 2918 2600 2919 2601 2920 2602 2921 2603 2922 2604 2912 2605 2911 2607 2927 2608 2928 2609 2930 2613 2931 2614 2932 2615 2933 2616 2934 2618 2936 2620 2937 2625 2930 2626 2937 2628 2942 2629 2943 2630 2945 2634 2946 2635 2947 2636 2948 2637 2949 2640 2945 2641 2949 2643 2953 2644 2954 2645 2956 2649 2957 2650 2958 2651 2959 2654 2956 2655 2959 2657 2963 2658 2964 2659 2966 2662 2967 2663 2966 2664 2968 2665 2966 2666 2969 2667 2966 2668 2970 2669 2966 2670 2971 2671 2966 2672 2964 2674 2976 2675 2977 2676 2978 2677 2979 2678 2980 2679 2981 2681 2983 2682 2984 2692 2985 2693 2986 2696 2989 2697 2991 2698 2992 2699 2993 2700 2994 2701 2995 2703 2997 2704 2998 2706 2999 2707 3000 2709 3001 2718 3002 2719 3003 2720 3004 2721 3005 2722 2998 2725 3008 2726 3009 2727 3010 2728 3011 2729 3012 2731 3013 2738 3014 2739 3015 2742 3016 2747 3017 2748 3018 2749 3015 2753 3008 2756 2991 2757 3023 2759 3025 2760 3026 2761 3027 2763 3028 2764 3029 2765 3030 2766 3031 2768 3033 2769 3034 2770 3035 2773 3037 2774 3038 2781 3102 2783 3103 2789 3105 2790 3106 2791 3107 2794 3110 2795 3111 2796 3112 2805 3171 2806 3172 2807 3171 2809 3195 2810 3196 2811 3195 2813 3310 2814 3315 2815 3316 2816 3315 2817 3324 2818 3315 2819 3310 2821 3370 2822 3371 2823 3370 2825 3464 2826 3465 2829 3466 2830 3465 2831 3467 2832 3465 2834 3470 2835 3471 2836 3472 2837 3473 2838 3474 2839 3475 2840 3476 2841 3477 2842 3478 2843 3479 2844 3480 2845 3483 2847 3485 2848 3486 2849 3487 2850 3488 2851 3489 2854 3492 2855 3493 2859 3464 2863 3525 2864 3526 2865 3527 2866 3526 2867 3528 2868 3526 2869 3525 2871 3657 2872 3658 2874 3660 2875 3661 2878 3664 2879 3665 2882 3668 2883 3669 2886 3672 2887 3673 2890 3676 2891 3677 2894 3680 2895 3681 2898 3684 2899 3685 2902 3688 2904 3690 2905 3691 2906 3690 2907 3692 2908 3690 2909 3693 2910 3690 2911 3694 2912 3690 2913 3695 2914 3690 2915 3696 2916 3690 2917 3697 2918 3690 2919 3698 2920 3690 2921 3699 2922 3690 2923 3700 2924 3690 2925 3701 2926 3690 2927 3702 2928 3690 2929 3703 2930 3690 2931 3704 2932 3690 2933 3705 2934 3690 2935 3706 2936 3690 2937 3707 2938 3690 2939 3708 2940 3690 2941 3709 2942 3690 2943 3710 2944 3690 2945 3711 2946 3690 2947 3712 2948 3690 2949 3713 2950 3690 2951 3714 2952 3690 2953 3715 2954 3690 2955 3716 2956 3690 2957 3717 2958 3690 2959 3718 2960 3690 2961 3719 2962 3690 2963 3720 2964 3690 2965 3721 2966 3690 2967 3722 2968 3690 2969 3723 2970 3690 2971 3724 2972 3690 2973 3725 2974 3690 2975 3726 2976 3690 2977 3727 2978 3690 2979 3728 2980 3690 2981 3729 2982 3690 2983 3730 2984 3690 2985 3731 2986 3690 2987 3732 2988 3690 2989 3733 2990 3690 2991 3734 2992 3690 2993 3735 2994 3690 2995 3736 2996 3690 2997 3688 2999 4020 3000 4021 3001 4022 3002 4021 3003 4023 3004 4021 3005 4020 3007 4028 3008 4029 3009 4030 3010 4029 3011 4031 3012 4029 3013 4032 3014 4029 3015 4033 3016 4029 3017 4028 3019 4039 3020 4040 3021 4041 3022 4040 3023 4042 3024 4040 3025 4043 3026 4040 3027 4039 3029 4239 3030 4240 3031 4241 3033 4243 3034 4244 3037 4247 3038 4248 3039 4249 3041 4251 3042 4252 3043 4253 3044 4254 3047 4257 3048 4254 3050 4263 3051 4264 3052 4265 3055 4268 3056 4269 3058 4270 3059 4271 3060 4272 3061 4271 3063 4352 3064 4353 3065 4352 3067 4357 3068 4358 3069 4357 3071 4368 3072 4369 3073 4370 3074 4371 3075 4372 3076 4373 3077 4374 3078 4375 3079 4376 3080 4377 3081 4387 3082 4388 3083 4389 3084 4390 3085 4391 3086 4392 3088 4394 3089 4395 3090 4396 3091 4397 3092 4398 3093 4399 3095 4400 3096 4401 3102 4403 3103 4404 3104 4405 3105 4406 3107 4407 3108 4408 3115 4403 3117 4411 3119 4412 3120 4413 3121 4414 3122 4415 3123 4416 3124 4417 3125 4418 3126 4411 3130 4395 3131 4411 3133 4423 3134 4424 3135 4425 3136 4426 3137 4428 3138 4429 3139 4430 3140 4431 3141 4432 3143 4433 3144 4434 3146 4435 3147 4436 3149 4437 3154 4438 3155 4439 3156 4440 3157 4441 3158 4442 3159 4434 3162 4445 3164 4446 3165 4447 3166 4448 3168 4449 3173 4450 3174 4451 3175 4452 3176 4453 3177 4454 3178 4445 3181 4457 3188 4458 3195 4459 3205 4428 3206 4459 3208 4463 3209 4464 3213 4467 3214 4468 3215 4470 3216 4471 3218 4472 3227 4473 3229 4474 3230 4475 3236 4477 3238 4478 3239 4479 3240 4480 3241 4481 3243 4482 3248 4483 3249 4484 3250 4485 3251 4486 3252 4487 3253 4477 3257 4491 3258 4492 3262 4495 3263 4492 3265 4498 3266 4499 3267 4501 3268 4502 3269 4503 3270 4504 3271 4505 3272 4506 3273 4507 3274 4508 3276 4511 3277 4512 3278 4513 3284 4517 3285 4513 3287 4520 3288 4521 3294 4523 3295 4524 3298 4527 3300 4524 3302 4530 3303 4531 3309 4533 3310 4534 3311 4533 3312 4535 3328 4536 3329 4535 3330 4538 3331 4535 3332 4533 3333 4531 3335 4542 3336 4543 3342 4545 3343 4543 3345 4552 3346 4553 3347 4554 3348 4555 3349 4556 3350 4557 3351 4558 3353 4559 3359 4561 3365 4562 3373 4564 3375 4565 3376 4566 3378 4567 3383 4568 3384 4569 3385 4570 3386 4564 3389 4573 3395 4574 3401 4576 3403 4577 3408 4573 3409 4581 3410 4582 3411 4583 3412 4584 3413 4585 3414 4586 3416 4587 3417 4588 3424 4590 3426 4591 3433 4581 3435 4595 3437 4596 3438 4597 3439 4598 3441 4599 3461 4600 3462 4601 3463 4602 3464 4595 3467 4605 3468 4606 3469 4607 3470 4608 3472 4609 3477 4610 3478 4611 3479 4612 3481 4613 3486 4605 3487 4616 3488 4617 3489 4618 3490 4619 3492 4620 3497 4621 3498 4622 3499 4623 3501 4624 3506 4616 3508 4627 3509 4628 3515 4629 3528 4631 3529 4632 3530 4633 3533 4635 3537 4639 3538 4640 3544 4641 3550 4642 3553 4644 3554 4645 3556 4647 3560 4553 3561 4647 3563 4653 3564 4654 3568 4655 3570 4656 3571 4657 3573 4658 3578 4659 3579 4660 3580 4661 3581 4662 3582 4655 3585 4665 3586 4666 3587 4667 3588 4668 3589 4669 3590 4670 3591 4671 3592 4672 3594 4673 3599 4665 3601 4676 3602 4677 3607 4654 3608 4677 3610 4682 3611 4683 3612 4684 3613 4685 3614 4686 3615 4687 3616 4688 3617 4689 3618 4690 3619 4683 3620 4682 3622 4694 3623 4695 3624 4697 3625 4698 3626 4699 3627 4700 3628 4701 3629 4702 3631 4703 3637 4704 3638 4705 3644 4706 3652 4707 3658 4709 3660 4710 3661 4711 3663 4712 3668 4713 3669 4714 3670 4715 3671 4709 3674 4718 3675 4719 3676 4720 3677 4721 3678 4722 3679 4723 3680 4724 3681 4725 3682 4726 3685 4727 3688 4728 3693 4697 3694 4728 3696 4733 3697 4734 3698 4735 3699 4737 3700 4738 3701 4739 3702 4740 3703 4741 3705 4742 3714 4743 3716 4744 3722 4745 3723 4746 3725 4747 3726 4748 3728 4749 3733 4750 3734 4751 3735 4746 3739 4737 3740 4746 3742 4756 3743 4757 3744 4758 3745 4759 3746 4761 3747 4762 3748 4763 3749 4764 3751 4765 3752 4766 3758 4768 3760 4769 3761 4770 3762 4771 3763 4772 3764 4768 3767 4775 3769 4776 3770 4777 3771 4778 3772 4779 3773 4775 3776 4782 3778 4783 3779 4784 3780 4785 3781 4786 3782 4787 3783 4788 3784 4789 3785 4790 3786 4791 3787 4782 3791 4761 3792 4782 3794 4796 3795 4797 3796 4798 3797 4799 3798 4800 3799 4801 3801 4802 3802 4803 3809 4804 3810 4805 3813 4797 3814 4805 3816 4809 3817 4810 3818 4811 3819 4813 3824 4814 3830 4815 3838 4817 3840 4818 3841 4819 3842 4820 3843 4821 3844 4822 3845 4823 3846 4824 3847 4825 3848 4817 3851 4828 3853 4829 3854 4830 3855 4831 3856 4832 3858 4833 3867 4834 3868 4835 3869 4836 3870 4828 3873 4839 3874 4840 3875 4841 3876 4842 3877 4843 3878 4844 3879 4845 3880 4846 3881 4847 3883 4848 3884 4849 3891 4839 3893 4852 3894 4853 3897 4813 3898 4853 3900 4858 3901 4859 3902 4860 3903 4861 3904 4862 3905 4863 3906 4864 3908 4865 3914 4867 3920 4868 3928 4870 3930 4871 3931 4872 3932 4873 3933 4874 3934 4875 3935 4876 3936 4877 3937 4870 3940 4880 3941 4881 3942 4882 3943 4883 3944 4884 3945 4885 3946 4886 3947 4887 3948 4888 3949 4880 3951 4891 3952 4892 3956 4895 3957 4896 3958 4897 3959 4898 3960 4899 3961 4900 3963 4901 3964 4902 3970 4904 3972 4905 3977 4895 3978 4859 3979 4895 3981 4911 3982 4912 3983 4913 3984 4914 3985 4915 3987 4916 3993 4918 3995 4919 3996 4920 3997 4921 3998 4922 3999 4923 4000 4924 4001 4925 4002 4926 4003 4918 4006 4929 4007 4930 4008 4931 4009 4932 4010 4933 4011 4934 4012 4935 4013 4936 4014 4937 4016 4938 4017 4939 4024 4929 4026 4942 4027 4943 4030 4912 4031 4943 4033 4948 4035 4949 4041 4950 4047 4952 4048 4953 4049 4954 4053 4957 4054 4958 4055 4959 4059 4962 4060 4963 4061 4964 4063 4965 4068 4966 4069 4967 4070 4968 4071 4969 4073 4972 4074 4973 4075 4974 4076 4975 4080 4978 4081 4979 4086 4983 4087 4984 4088 4985 4091 4988 4092 4989 4093 4990 4095 4992 4096 4993 4097 4994 4100 4997 4101 4998 4104 5001 4105 5002 4109 5006 4115 5007 4116 5008 4117 5009 4118 5010 4119 5011 4120 5012 4121 5013 4123 5015 4125 5016 4126 5017 4127 5018 4128 5019 4129 5015 4132 5020 4137 5021 4138 5022 4139 5023 4140 5024 4141 5015 4145 5006 4151 0", {"items.rivet", 0, "stats.rivet", 815, "levels.rivet", 989, "rivet/note.rivet", 1036, "loot.rivet", 1050, "rivet/prelude.rivet", 1226, "hero.rivet", 1248, "rivet/hits.rivet", 1808, "foes.rivet", 1869, "fight.rivet", 2815, "looks.rivet", 2903, "moves.rivet", 3043, "shop.rivet", 3162, "skills.rivet", 3299, "rivet/language.rivet", 3589, "rivet/text.rivet", 4216, "screen.rivet", 4359, "world.rivet", 5027, "main.rivet", 5221}, debug.info(1, "l") - 17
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

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- bag_open
	rivet_set(), -- stats_open
	rivet_set(), -- picked
	rivet_set(), -- shop_open
	rivet_set(), -- Stack.count
	rivet_set(), -- Stack.item
	rivet_set(), -- Hero.bag
	rivet_set(), -- Hero.gold
	rivet_set(), -- Hero.level
	rivet_set(), -- Hero.points
	rivet_set(), -- Vitals.fallen
	rivet_set(), -- Vitals.stamina
	rivet_set(), -- Vitals.tired
	rivet_set(), -- the items of every [Stack]
	rivet_set(), -- the entries of every [Stat: int]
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

rivet_watch_tag("Loot", "Part", "count", rivet_shows[17])
rivet_watch_tag("Foe", "Part", "level", rivet_shows[18])
rivet_watch_tag("Foe", "Part", "health", rivet_shows[19])
rivet_watch_tag("Foe", "Part", "max_health", rivet_shows[20])
rivet_watch_tag("Foe", "Part", "giant", rivet_shows[21])
rivet_watch_tag("Keeper", "Part", "name", rivet_shows[22])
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
}, rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[15], rivet_shows[16])

local Vitals = rivet_mine("Vitals", function()
	return {stats = {level = 1, str = 0, int = 0, dex = 0, vit = 0, damage = 0, defense = 0, max_health = 20, max_mana = 5, health_regen = 0.74, mana_regen = 1.035, attack_speed = 0, critical_chance = 0, block_chance = 0, jump = 75, walk_speed = 18, stamina = 3, luck = 1, greed = 1, wisdom = 1, woodcutting = 1, mining = 1}, mana = 5, fallen = false, stamina = 3, tired = false}
end, {
	{"stats", rivet_shape_Stats, nil},
	{"mana", "number", nil},
	{"fallen", "bool", nil},
	{"stamina", "number", nil},
	{"tired", "bool", nil},
}, rivet_shows[12], rivet_shows[13], rivet_shows[14])

local Casting = rivet_mine("Casting", function()
	return {cooling = {}}
end, {
	{"cooling", {key = {cases = {"Regeneration", "GroundSlam"}}, set = true}, nil},
})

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

	rivet_follow(prompt, _25, rivet_shows[17])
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

	task.delay(3, rivet_thread("`after` at hero.rivet:359", function()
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

				rivet_follow(_34, _35, rivet_shows[18], rivet_shows[21])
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

			rivet_follow(frame, _36, rivet_shows[19], rivet_shows[20])

			do
				do
					local _37 = Instance.new("Frame")

					local function _38()
						_37.Size = UDim2.new(math.clamp(rivet_Foe_health(foe) / rivet_Foe_max_health(foe), 0, 1), 0, 1, 0)
					end

					rivet_follow(_37, _38, rivet_shows[19], rivet_shows[20])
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
local health: number = 0
local max_health: number = 1
local bag_open: boolean = false
local stats_open: boolean = false
local picked: number? = nil
local shop_open: boolean = false

local function bar(color: Color3, filled: number, text: string, y: number)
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
		frame__.Size = UDim2.new(math.clamp(filled, 0, 1), 0, 1, 0)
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
			_43.Text = text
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
	local next_: number = exp_to_next_level(hero.level)
	local frame___ = Instance.new("Frame")
	frame___.AnchorPoint = Vector2.new(0, 1)
	frame___.Position = UDim2.new(0, 16, 1, -16)
	frame___.Size = UDim2.new(0, 300, 0, 110)
	frame___.BackgroundTransparency = 1

	do
		do
			local _44 = Instance.new("TextLabel")
			_44.Size = UDim2.new(0, 140, 0, 26)
			_44.BackgroundTransparency = 1

			local function _45()
				_44.Text = `Lvl.{hero.level}`
			end

			rivet_follow(_44, _45, rivet_shows[10])
			_44.TextColor3 = LIGHT
			_44.TextStrokeTransparency = 0.4
			_44.Font = Enum.Font.SourceSansBold
			_44.TextScaled = true
			_44.TextXAlignment = Enum.TextXAlignment.Left
			_44.Parent = frame___
		end

		do
			local _46 = Instance.new("TextLabel")
			_46.Position = UDim2.new(1, -140, 0, 0)
			_46.Size = UDim2.new(0, 140, 0, 26)
			_46.BackgroundTransparency = 1

			local function _47()
				_46.Text = grouped(hero.gold, 0, 13) .. " gold"
			end

			rivet_follow(_46, _47, rivet_shows[9])
			_46.TextColor3 = GOLD
			_46.TextStrokeTransparency = 0.4
			_46.Font = Enum.Font.SourceSansBold
			_46.TextScaled = true
			_46.TextXAlignment = Enum.TextXAlignment.Right
			_46.Parent = frame___
		end

		local _48 = health / max_health
		local _49 = math.floor(health)
		if _49 * 0 ~= 0 then rivet_whole("math.floor") end
		local _50 = _49
		local _51 = math.floor(max_health)
		if _51 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(HEALTH, _48, `{_50} / {_51}`, 30).Parent = frame___
		local vitals_mana: number = vitals.mana
		local vitals_stats____: {any} = vitals.stats
		local vitals_stats_max_mana: number = vitals_stats____.max_mana
		local _52 = vitals_mana / vitals_stats_max_mana
		local _53 = math.floor(vitals_mana)
		if _53 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(rivet_top.MANA, _52, `{_53} / {vitals_stats_max_mana}`, 56).Parent = frame___
		local hero_exp: number = hero.exp
		local _54 = hero_exp / next_
		local _55 = math.floor(hero_exp)
		if _55 * 0 ~= 0 then rivet_whole("math.floor") end
		local _56 = _55
		local _57 = math.floor(next_)
		if _57 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(rivet_top.EXP, _54, `{_56} / {_57} exp`, 82).Parent = frame___
	end

	return frame___
end

function rivet_top.stack_text(stack: {any})
	local stack_count__: number = stack.count
	return if stack_count__ > 1 then `{stack_count__}` else ""
end

function rivet_top.cell(stack: {any}, place: number)
	local info: {any} = Item_info(stack.item)
	local button = Instance.new("ImageButton")
	button.Size = UDim2.new(0, 52, 0, 52)

	local function _58()
		if picked == place then
			button.BackgroundColor3 = EDGE
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _58, rivet_shows[4])
	button.Image = info.icon

	do
		do
			local _59 = Instance.new("UICorner")
			_59.CornerRadius = UDim.new(0, 6)
			_59.Parent = button
		end

		do
			local _60 = Instance.new("TextLabel")
			_60.AnchorPoint = Vector2.new(1, 1)
			_60.Position = UDim2.new(1, -3, 1, -1)
			_60.Size = UDim2.new(0, 30, 0, 18)
			_60.BackgroundTransparency = 1

			local function _61()
				_60.Text = rivet_top.stack_text(stack)
			end

			rivet_follow(_60, _61, rivet_shows[6])
			_60.TextColor3 = LIGHT
			_60.TextStrokeTransparency = 0.3
			_60.Font = Enum.Font.SourceSansBold
			_60.TextScaled = true
			_60.TextXAlignment = Enum.TextXAlignment.Right
			_60.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:132", function()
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
	button.Text = rivet_top.rivet_show_Slot(slot) .. ": " .. ((if item ~= nil then Item_info(item).name else nil) or "nothing")
	button.TextColor3 = if item == nil then DIM else LIGHT
	button.Font = Enum.Font.SourceSans
	button.TextScaled = true
	button.TextXAlignment = Enum.TextXAlignment.Left

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:152", function()
		if item ~= nil then
			local _62 = buffer.create(1)
			buffer.writeu8(_62, 0, slot)
			remote_unequip:FireServer(_62)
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

	local _63 = Hero.record.bag
	return _63[place] or rivet_past_end(_63, place)
end

function rivet_top.action_text(stack: {any}?)
	local info: {any} = if stack ~= nil then Item_info(stack.item) else nil

	if info == nil then
		return ""
	end

	if info.slot ~= nil then
		return "Wear"
	else
		local _65
		local it_______________________________: {any}? = info.effect

		if it_______________________________ ~= nil then
			_65 = rivet_top.Effect_usable(it_______________________________)
		else
			_65 = nil
		end

		local _64 = _65

		if _64 == nil then
			_64 = false
		end

		if _64 then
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

	local function _66()
		frame____.Visible = bag_open
	end

	rivet_follow(frame____, _66, rivet_shows[2])

	do
		local _67 = Instance.new("UICorner")
		_67.CornerRadius = UDim.new(0, 10)
		_67.Parent = frame____
	end

	do
		local _68 = Instance.new("UIPadding")
		_68.PaddingTop = UDim.new(0, 10)
		_68.PaddingLeft = UDim.new(0, 10)
		_68.PaddingRight = UDim.new(0, 10)
		_68.Parent = frame____
	end

	do
		local _69 = Instance.new("TextLabel")
		_69.Size = UDim2.new(1, 0, 0, 26)
		_69.BackgroundTransparency = 1

		local function _70()
			_69.Text = `Bag  {#Hero.record.bag} / {40}`
		end

		rivet_follow(_69, _70, rivet_shows[8], rivet_shows[15])
		_69.TextColor3 = LIGHT
		_69.Font = Enum.Font.SourceSansBold
		_69.TextScaled = true
		_69.Parent = frame____
	end

	local frame_____ = Instance.new("Frame")
	frame_____.Position = UDim2.new(0, 0, 0, 32)
	frame_____.Size = UDim2.new(1, 0, 0, 180)
	frame_____.BackgroundTransparency = 1

	do
		do
			local _71 = Instance.new("UIListLayout")
			_71.Padding = UDim.new(0, 2)
			_71.Parent = frame_____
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
			local _72 = Instance.new("UIGridLayout")
			_72.CellSize = UDim2.new(0, 52, 0, 52)
			_72.CellPadding = UDim2.new(0, 6, 0, 6)
			_72.Parent = scrollingframe
		end

		@native local function _73()
			for place: number, stack: {any} in Hero.record.bag do
				rivet_top.cell(stack, place).Parent = scrollingframe
			end
		end

		rivet_remake(scrollingframe, _73, rivet_shows[8])
	end

	scrollingframe.Parent = frame____

	do
		local _74 = Instance.new("TextLabel")
		_74.Position = UDim2.new(0, 0, 0, 446)
		_74.Size = UDim2.new(1, 0, 0, 22)
		_74.BackgroundTransparency = 1

		local function _75()
			local _77
			local it________________________________: {any}? = picked_stack()

			if it________________________________ ~= nil then
				_77 = Item_info(it________________________________.item).about
			else
				_77 = nil
			end

			local _76 = _77

			if _76 == nil then
				_76 = ""
			end

			_74.Text = _76
		end

		rivet_follow(_74, _75, rivet_shows[4], rivet_shows[7], rivet_shows[8], rivet_shows[15])
		_74.TextColor3 = DIM
		_74.Font = Enum.Font.SourceSans
		_74.TextScaled = true
		_74.Parent = frame____
	end

	local act = Instance.new("TextButton")
	act.Position = UDim2.new(0, 0, 0, 474)
	act.Size = UDim2.new(0.48, 0, 0, 34)
	act.BackgroundColor3 = EDGE

	local function _78()
		act.Text = rivet_top.action_text(picked_stack())
	end

	rivet_follow(act, _78, rivet_shows[4], rivet_shows[7], rivet_shows[8], rivet_shows[15])
	act.TextColor3 = LIGHT
	act.Font = Enum.Font.SourceSansBold
	act.TextScaled = true

	local function _79()
		act.Visible = rivet_top.action_text(picked_stack()) ~= ""
	end

	rivet_follow(act, _79, rivet_shows[4], rivet_shows[7], rivet_shows[8], rivet_shows[15])
	act.Parent = frame____
	local drop = Instance.new("TextButton")
	drop.Position = UDim2.new(0.52, 0, 0, 474)
	drop.Size = UDim2.new(0.48, 0, 0, 34)
	drop.BackgroundColor3 = EDGE

	local function _80()
		drop.Text = rivet_top.drop_text(picked_stack())
	end

	rivet_follow(drop, _80, rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[15])
	drop.TextColor3 = LIGHT
	drop.Font = Enum.Font.SourceSansBold
	drop.TextScaled = true

	local function _81()
		drop.Visible = picked_stack() ~= nil
	end

	rivet_follow(drop, _81, rivet_shows[4], rivet_shows[8], rivet_shows[15])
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
			rivet_show(rivet_shows[4])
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
		rivet_show(rivet_shows[4])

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
		local _82 = Instance.new("TextLabel")
		_82.Size = UDim2.new(1, -40, 1, 0)
		_82.BackgroundTransparency = 1

		local function _83()
			_82.Text = `{name}  {Hero.record.points[stat] or 0}`
		end

		rivet_follow(_82, _83, rivet_shows[11], rivet_shows[16])
		_82.TextColor3 = LIGHT
		_82.Font = Enum.Font.SourceSansBold
		_82.TextScaled = true
		_82.TextXAlignment = Enum.TextXAlignment.Left
		_82.Parent = frame______
	end

	local plus = Instance.new("TextButton")
	plus.Position = UDim2.new(1, -34, 0, 0)
	plus.Size = UDim2.new(0, 34, 1, 0)
	plus.BackgroundColor3 = EDGE
	plus.Text = "+"
	plus.TextColor3 = LIGHT
	plus.Font = Enum.Font.SourceSansBold
	plus.TextScaled = true

	local function _84()
		plus.Visible = Hero_points_left(Hero.record) > 0
	end

	rivet_follow(plus, _84, rivet_shows[10], rivet_shows[11], rivet_shows[16])
	plus.Parent = frame______

	plus.Activated:Connect(rivet_thread("`on` at screen.rivet:317", function()
		local _85 = buffer.create(1)
		buffer.writeu8(_85, 0, stat)
		remote_raise:FireServer(_85)
	end, true))

	return frame______
end

local function line(text: string)
	local _86 = Instance.new("TextLabel")
	_86.Size = UDim2.new(1, 0, 0, 22)
	_86.BackgroundTransparency = 1
	_86.Text = text
	_86.TextColor3 = DIM
	_86.Font = Enum.Font.SourceSans
	_86.TextScaled = true
	_86.TextXAlignment = Enum.TextXAlignment.Left
	return _86
end

function rivet_top.stats_window()
	local stats: {any} = Vitals.record.stats
	local frame_______ = Instance.new("Frame")
	frame_______.AnchorPoint = Vector2.new(0, 0.5)
	frame_______.Position = UDim2.new(0, 16, 0.5, -40)
	frame_______.Size = UDim2.new(0, 260, 0, 420)
	frame_______.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame_______.BackgroundTransparency = 0.1

	local function _87()
		frame_______.Visible = stats_open
	end

	rivet_follow(frame_______, _87, rivet_shows[3])

	do
		do
			local _88 = Instance.new("UICorner")
			_88.CornerRadius = UDim.new(0, 10)
			_88.Parent = frame_______
		end

		do
			local _89 = Instance.new("UIPadding")
			_89.PaddingTop = UDim.new(0, 10)
			_89.PaddingLeft = UDim.new(0, 12)
			_89.PaddingRight = UDim.new(0, 12)
			_89.Parent = frame_______
		end

		do
			local _90 = Instance.new("UIListLayout")
			_90.Padding = UDim.new(0, 4)
			_90.Parent = frame_______
		end

		do
			local _91 = Instance.new("TextLabel")
			_91.Size = UDim2.new(1, 0, 0, 26)
			_91.BackgroundTransparency = 1

			local function _92()
				_91.Text = `{Hero_points_left(Hero.record)} points left`
			end

			rivet_follow(_91, _92, rivet_shows[10], rivet_shows[11], rivet_shows[16])
			_91.TextColor3 = GOLD
			_91.Font = Enum.Font.SourceSansBold
			_91.TextScaled = true
			_91.Parent = frame_______
		end

		stat_row(0, "STR").Parent = frame_______
		stat_row(2, "DEX").Parent = frame_______
		stat_row(1, "INT").Parent = frame_______
		stat_row(3, "VIT").Parent = frame_______
		line(`Damage {stats.damage}`).Parent = frame_______
		line(`Defense {stats.defense}`).Parent = frame_______
		line(`Health {stats.max_health}`).Parent = frame_______
		line(`Mana {stats.max_mana}`).Parent = frame_______
		local _93 = math.floor(stats.critical_chance * 1000)
		if _93 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Critical {_93 / 10}%`).Parent = frame_______
		local _94 = math.floor(stats.block_chance * 1000)
		if _94 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Block {_94 / 10}%`).Parent = frame_______
		local _95 = math.floor(stats.attack_speed * 100)
		if _95 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Attack speed {_95 / 100}`).Parent = frame_______
	end

	return frame_______
end

function rivet_top.stamina_bar()
	local vitals: {any} = Vitals.record
	local most: number = vitals.stats.stamina
	local frame________ = Instance.new("Frame")
	frame________.AnchorPoint = Vector2.new(0, 0.5)
	frame________.Position = UDim2.new(0.5, 60, 0.5, 0)
	frame________.Size = UDim2.new(0, 10, 0, most * 10)
	frame________.BackgroundColor3 = PANEL

	local function _96()
		if vitals.tired then
			frame________.BorderSizePixel = 2
		else
			frame________.BorderSizePixel = 0
		end
	end

	rivet_follow(frame________, _96, rivet_shows[14])
	frame________.BorderColor3 = rivet_top.TIRED

	local function _97()
		frame________.Visible = vitals.stamina < most
	end

	rivet_follow(frame________, _97, rivet_shows[13])

	do
		do
			local _98 = Instance.new("Frame")
			_98.AnchorPoint = Vector2.new(0, 1)
			_98.Position = UDim2.new(0, 0, 1, 0)

			local function _99()
				_98.Size = UDim2.new(1, 0, math.clamp(vitals.stamina / most, 0, 1), 0)
			end

			rivet_follow(_98, _99, rivet_shows[13])
			_98.BackgroundColor3 = rivet_top.STAMINA
			_98.BorderSizePixel = 0
			_98.Parent = frame________
		end
	end

	return frame________
end

function rivet_top.skill_button(skill: number, action)
	local info: {any} = Skill_info(skill)
	local cooling: boolean = Casting.record.cooling[skill] ~= nil
	local short_: boolean = Vitals.record.mana < info.mana
	local frame_________ = Instance.new("Frame")
	frame_________.Size = UDim2.new(0, 64, 0, 64)
	frame_________.BackgroundColor3 = PANEL
	frame_________.BorderSizePixel = 0

	do
		do
			local _100 = Instance.new("UICorner")
			_100.CornerRadius = UDim.new(0, 8)
			_100.Parent = frame_________
		end

		do
			local _101 = Instance.new("ImageLabel")
			_101.Size = UDim2.new(1, 0, 1, 0)
			_101.BackgroundTransparency = 1
			_101.Image = rivet_top.icon_of(skill)
			_101.ImageTransparency = if cooling or short_ then 0.6 else 0
			_101.Parent = frame_________
		end

		do
			local _102 = Instance.new("InputActionLabel")
			_102.AnchorPoint = Vector2.new(0, 0)
			_102.Position = UDim2.new(0, 2, 0, 2)
			_102.Size = UDim2.new(0, 20, 0, 20)
			_102.InputAction = action
			_102.Parent = frame_________
		end

		do
			local _103 = Instance.new("TextLabel")
			_103.AnchorPoint = Vector2.new(0.5, 0)
			_103.Position = UDim2.new(0.5, 0, 1, 2)
			_103.Size = UDim2.new(1, 20, 0, 16)
			_103.BackgroundTransparency = 1
			_103.Text = `{info.name}  {info.mana} MP`
			_103.TextColor3 = if short_ then HEALTH else DIM
			_103.TextStrokeTransparency = 0.5
			_103.Font = Enum.Font.SourceSans
			_103.TextScaled = true
			_103.Parent = frame_________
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
			local _104 = Instance.new("UIListLayout")
			_104.FillDirection = Enum.FillDirection.Horizontal
			_104.Padding = UDim.new(0, 12)
			_104.Parent = frame__________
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
		local _105 = Instance.new("UICorner")
		_105.CornerRadius = UDim.new(0, 6)
		_105.Parent = frame___________
	end

	do
		local _106 = Instance.new("ImageLabel")
		_106.Size = UDim2.new(0, 44, 0, 44)
		_106.BackgroundTransparency = 1
		_106.Image = info.icon
		_106.Parent = frame___________
	end

	do
		local _107 = Instance.new("TextLabel")
		_107.Position = UDim2.new(0, 52, 0, 2)
		_107.Size = UDim2.new(1, -140, 0, 22)
		_107.BackgroundTransparency = 1
		_107.Text = info.name
		_107.TextColor3 = LIGHT
		_107.Font = Enum.Font.SourceSansBold
		_107.TextScaled = true
		_107.TextXAlignment = Enum.TextXAlignment.Left
		_107.Parent = frame___________
	end

	do
		local _108 = Instance.new("TextLabel")
		_108.Position = UDim2.new(0, 52, 0, 24)
		_108.Size = UDim2.new(1, -140, 0, 18)
		_108.BackgroundTransparency = 1
		_108.Text = grouped(cost, 0, 13) .. " gold"

		local function _109()
			if Hero.record.gold >= cost then
				_108.TextColor3 = GOLD
			else
				_108.TextColor3 = DIM
			end
		end

		rivet_follow(_108, _109, rivet_shows[9])
		_108.Font = Enum.Font.SourceSans
		_108.TextScaled = true
		_108.TextXAlignment = Enum.TextXAlignment.Left
		_108.Parent = frame___________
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
			local _110 = Instance.new("UICorner")
			_110.CornerRadius = UDim.new(0, 6)
			_110.Parent = buying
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

	local function _111()
		frame____________.Visible = shop_open
	end

	rivet_follow(frame____________, _111, rivet_shows[5])

	do
		local _112 = Instance.new("UICorner")
		_112.CornerRadius = UDim.new(0, 10)
		_112.Parent = frame____________
	end

	do
		local _113 = Instance.new("UIPadding")
		_113.PaddingTop = UDim.new(0, 10)
		_113.PaddingLeft = UDim.new(0, 10)
		_113.PaddingRight = UDim.new(0, 10)
		_113.Parent = frame____________
	end

	do
		local _114 = Instance.new("TextLabel")
		_114.Size = UDim2.new(1, -40, 0, 26)
		_114.BackgroundTransparency = 1
		_114.Text = "Shop"
		_114.TextColor3 = LIGHT
		_114.Font = Enum.Font.SourceSansBold
		_114.TextScaled = true
		_114.TextXAlignment = Enum.TextXAlignment.Left
		_114.Parent = frame____________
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
		rivet_show(rivet_shows[5])
	end, true))

	local scrollingframe_ = Instance.new("ScrollingFrame")
	scrollingframe_.Position = UDim2.new(0, 0, 0, 34)
	scrollingframe_.Size = UDim2.new(1, 0, 1, -44)
	scrollingframe_.BackgroundTransparency = 1
	scrollingframe_.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingframe_.CanvasSize = UDim2.new(0, 0, 0, 0)

	do
		do
			local _115 = Instance.new("UIListLayout")
			_115.Padding = UDim.new(0, 4)
			_115.Parent = scrollingframe_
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

	local function _116()
		frame_____________.Visible = Vitals.record.fallen
	end

	rivet_follow(frame_____________, _116, rivet_shows[12])

	do
		local _117 = Instance.new("TextLabel")
		_117.AnchorPoint = Vector2.new(0.5, 0.5)
		_117.Position = UDim2.new(0.5, 0, 0.4, 0)
		_117.Size = UDim2.new(0, 420, 0, 60)
		_117.BackgroundTransparency = 1
		_117.Text = "You have fallen"
		_117.TextColor3 = LIGHT
		_117.Font = Enum.Font.SourceSansBold
		_117.TextScaled = true
		_117.Parent = frame_____________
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
			local _118 = Instance.new("UICorner")
			_118.CornerRadius = UDim.new(0, 8)
			_118.Parent = home
		end
	end

	home.Parent = frame_____________

	home.Activated:Connect(rivet_thread("`on` at screen.rivet:583", function()
		remote_go_home:FireServer()
	end, true))

	return frame_____________
end

do
	local function _119()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:591")

		if gui == nil then
			return
		end

		input_Menus_actions.bag.Pressed:Connect(rivet_thread("`on` at screen.rivet:593", function()
			bag_open = not bag_open
			picked = nil
			rivet_show_sets(nil, nil, rivet_shows[2], rivet_shows[4])
		end, true))

		input_Menus_actions.stats.Pressed:Connect(rivet_thread("`on` at screen.rivet:598", function()
			stats_open = not stats_open
			shop_open = false
			rivet_show_sets(nil, nil, rivet_shows[3], rivet_shows[5])
		end, true))

		rivet_tag_signal("Keeper", "Part", true):Connect(rivet_thread("`on` at screen.rivet:603", function(keeper)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Shop"

			local function _120()
				prompt.ObjectText = rivet_Keeper_name(keeper)
			end

			rivet_follow(prompt, _120, rivet_shows[22])
			prompt.MaxActivationDistance = 12
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			prompt.Parent = keeper

			prompt.Triggered:Connect(rivet_thread("`on` at screen.rivet:613", function()
				shop_open = true
				stats_open = false
				bag_open = true
				rivet_show_sets(nil, nil, rivet_shows[2], rivet_shows[3], rivet_shows[5])
			end, true))

			prompt.PromptHidden:Connect(rivet_thread("`on` at screen.rivet:619", function()
				shop_open = false
				rivet_show(rivet_shows[5])
			end, true))
		end, true))

		rivet_live.spawned():Connect(rivet_thread("`on` at screen.rivet:624", function(player, character, life)
			if player ~= me then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			health = humanoid.Health
			max_health = humanoid.MaxHealth

			rivet_tie(humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:633", function(now: number)
				health = now
				max_health = humanoid.MaxHealth
			end, true)), life)

			rivet_tie(humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(rivet_thread("`on` at screen.rivet:638", function()
				max_health = humanoid.MaxHealth
			end, true)), life)

			life:Connect(rivet_thread("`on` at screen.rivet:642", function()
				health = 0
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
				local _121 = Instance.new("TextLabel")
				_121.AnchorPoint = Vector2.new(0.5, 0)
				_121.Position = UDim2.new(0.5, 0, 0, 60)
				_121.Size = UDim2.new(0, 500, 0, 30)
				_121.BackgroundTransparency = 1
				_121.AutoLocalize = false
				_121.RichText = true

				local function _122()
					_121.Text = rivet_top.note
				end

				rivet_follow(_121, _122, rivet_shows[1])
				_121.TextColor3 = LIGHT
				_121.TextStrokeTransparency = 0.3
				_121.Font = Enum.Font.SourceSansBold
				_121.TextScaled = true
				_121.Parent = screengui
			end
		end

		screengui.Parent = gui
	end

	_119()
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
