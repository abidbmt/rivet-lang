--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 1976 1642 1988 1672 1998 3736 2004 0 2006 4876 2022 39 2023 40 2024 41 2025 42 2027 45 2028 46 2030 48 2031 49 2034 52 2036 54 2037 55 2041 60 2042 61 2043 62 2046 65 2047 66 2049 68 2050 69 2051 70 2052 71 2057 77 2058 78 2061 79 2062 80 2065 83 2083 85 2084 86 2088 87 2089 88 2094 95 2095 96 2096 97 2099 100 2100 101 2102 103 2103 104 2104 105 2106 107 2110 111 2111 112 2114 115 2115 116 2116 117 2118 119 2123 125 2124 126 2125 127 2128 130 2129 131 2130 132 2132 134 2133 135 2137 139 2138 140 2139 141 2142 144 2144 145 2162 147 2163 148 2164 149 2168 155 2169 159 2170 160 2171 161 2173 163 2174 164 2177 167 2178 168 2182 155 2183 174 2184 175 2185 174 2187 203 2188 204 2189 205 2191 208 2192 209 2198 210 2199 211 2200 212 2201 213 2202 214 2203 215 2209 217 2210 218 2214 219 2215 220 2219 224 2222 232 2223 233 2229 234 2235 235 2236 236 2238 238 2239 239 2242 242 2243 243 2244 244 2245 245 2246 246 2247 247 2249 249 2250 250 2251 251 2255 255 2256 256 2257 257 2258 258 2263 263 2264 264 2265 265 2269 269 2270 270 2273 273 2274 270 2276 278 2277 279 2278 280 2284 282 2285 283 2288 286 2289 287 2291 289 2292 290 2298 292 2299 293 2304 299 2305 300 2311 301 2317 303 2318 304 2321 307 2322 308 2323 309 2325 311 2326 312 2330 316 2331 317 2332 318 2335 321 2337 322 2355 324 2356 325 2357 326 2361 331 2362 332 2363 333 2365 335 2366 336 2369 339 2370 340 2373 341 2377 345 2378 346 2379 347 2382 350 2387 354 2388 355 2389 356 2392 359 2393 360 2395 362 2396 363 2402 369 2403 374 2404 375 2405 376 2407 378 2408 379 2411 382 2412 383 2416 443 2417 457 2420 458 2421 457 2422 459 2423 457 2424 443 2426 637 2427 691 2428 692 2429 691 2430 701 2431 691 2432 710 2433 691 2434 719 2435 691 2436 728 2437 691 2438 738 2439 691 2440 746 2441 691 2442 754 2443 691 2444 763 2445 691 2446 770 2447 691 2448 782 2449 691 2450 790 2451 691 2452 802 2453 691 2454 814 2455 691 2456 823 2457 691 2458 835 2459 691 2460 844 2461 691 2462 854 2463 691 2464 863 2465 691 2466 877 2467 691 2468 885 2469 691 2470 894 2471 691 2472 903 2473 691 2474 914 2475 691 2476 923 2477 691 2478 933 2479 691 2480 941 2481 691 2482 953 2483 691 2484 960 2485 691 2486 969 2487 691 2488 977 2489 691 2490 989 2491 691 2492 1001 2493 691 2494 1013 2495 691 2496 1021 2497 691 2498 1030 2499 691 2500 1039 2501 691 2502 1048 2503 691 2504 1061 2505 691 2506 1072 2507 691 2508 1083 2509 691 2510 1095 2511 691 2512 1107 2513 691 2514 1119 2515 691 2516 1127 2517 691 2518 1139 2519 691 2520 1151 2521 691 2522 1164 2523 691 2524 1175 2525 691 2526 1187 2527 691 2528 1198 2529 691 2530 637 2532 1386 2533 1387 2534 1386 2536 1390 2537 1391 2538 1390 2540 1411 2541 1412 2542 1411 2544 1431 2545 1432 2547 1434 2548 1435 2550 1436 2551 1437 2553 1439 2554 1440 2555 1441 2561 1434 2562 1467 2564 1567 2565 1568 2566 1569 2569 1572 2570 1573 2571 1575 2572 1576 2574 1577 2585 1578 2586 1579 2587 1580 2588 1581 2589 1584 2590 1585 2591 1586 2592 1587 2594 1589 2595 1590 2604 1584 2606 1593 2607 1594 2608 1595 2613 1567 2615 1642 2616 1654 2618 1656 2619 1657 2622 1660 2623 1657 2625 1957 2626 1958 2627 1959 2640 1961 2641 1962 2642 1963 2643 1964 2644 1965 2646 1967 2647 1968 2649 1969 2650 1970 2651 1971 2652 1972 2653 1973 2654 1974 2655 1975 2656 1968 2660 1961 2662 1979 2663 1980 2667 1957 2671 1985 2672 1986 2675 1985 2677 1989 2678 1990 2684 1991 2694 1992 2697 2264 2698 2272 2699 2273 2700 2272 2701 2292 2702 2272 2703 2313 2704 2272 2705 2338 2706 2272 2707 2355 2708 2272 2709 2264 2711 3110 2712 3111 2713 3112 2714 3113 2715 3114 2716 3115 2717 3116 2718 3117 2720 3119 2721 3120 2726 3121 2728 3122 2729 3123 2730 3124 2743 3125 2744 3126 2745 3127 2746 3128 2747 3121 2751 3120 2754 3111 2756 3133 2757 3134 2761 3110 2762 3278 2763 3279 2764 3280 2765 3281 2767 3283 2768 3284 2769 3285 2770 3286 2771 3287 2772 3288 2773 3289 2774 3290 2775 3291 2776 3292 2777 3293 2778 3294 2779 3284 2780 3283 2782 3299 2783 3300 2784 3302 2788 3303 2789 3304 2790 3305 2791 3306 2793 3308 2795 3309 2800 3302 2801 3309 2803 3314 2804 3315 2805 3317 2809 3318 2810 3319 2811 3320 2812 3321 2815 3317 2816 3321 2818 3325 2819 3326 2820 3328 2824 3329 2825 3330 2826 3331 2829 3328 2830 3331 2832 3335 2833 3336 2834 3338 2837 3339 2838 3338 2839 3340 2840 3338 2841 3341 2842 3338 2843 3342 2844 3338 2845 3343 2846 3338 2847 3336 2849 3348 2850 3349 2851 3350 2852 3351 2853 3352 2854 3353 2856 3355 2857 3356 2867 3357 2868 3358 2871 3361 2872 3363 2873 3364 2874 3365 2875 3366 2876 3367 2878 3369 2879 3370 2881 3371 2882 3372 2884 3373 2893 3374 2894 3375 2895 3376 2896 3377 2897 3370 2900 3380 2901 3381 2902 3382 2903 3383 2904 3384 2906 3385 2913 3386 2914 3387 2917 3388 2922 3389 2923 3390 2924 3387 2928 3380 2931 3363 2932 3395 2934 3397 2935 3398 2936 3399 2938 3400 2939 3401 2940 3402 2941 3403 2943 3405 2944 3406 2945 3407 2948 3409 2949 3410 2956 3474 2958 3475 2964 3477 2965 3478 2966 3479 2969 3482 2970 3483 2971 3484 2982 3543 2983 3544 2984 3543 2986 3567 2987 3568 2988 3567 2990 3682 2991 3687 2992 3688 2993 3687 2994 3696 2995 3687 2996 3682 2998 3742 2999 3743 3000 3742 3002 3836 3003 3837 3006 3838 3007 3837 3008 3839 3009 3837 3011 3842 3012 3843 3013 3844 3014 3845 3015 3846 3016 3847 3017 3848 3018 3849 3019 3850 3020 3851 3021 3852 3022 3855 3024 3857 3025 3858 3026 3859 3027 3860 3028 3861 3031 3864 3032 3865 3036 3836 3040 3897 3041 3898 3042 3899 3043 3898 3044 3900 3045 3898 3046 3897 3048 4029 3049 4030 3051 4032 3052 4033 3055 4036 3056 4037 3059 4040 3060 4041 3063 4044 3064 4045 3067 4048 3068 4049 3071 4052 3072 4053 3075 4056 3076 4057 3079 4060 3081 4062 3082 4063 3083 4062 3084 4064 3085 4062 3086 4065 3087 4062 3088 4066 3089 4062 3090 4067 3091 4062 3092 4068 3093 4062 3094 4069 3095 4062 3096 4070 3097 4062 3098 4071 3099 4062 3100 4072 3101 4062 3102 4073 3103 4062 3104 4074 3105 4062 3106 4075 3107 4062 3108 4076 3109 4062 3110 4077 3111 4062 3112 4078 3113 4062 3114 4079 3115 4062 3116 4080 3117 4062 3118 4081 3119 4062 3120 4082 3121 4062 3122 4083 3123 4062 3124 4084 3125 4062 3126 4085 3127 4062 3128 4086 3129 4062 3130 4087 3131 4062 3132 4088 3133 4062 3134 4089 3135 4062 3136 4090 3137 4062 3138 4091 3139 4062 3140 4092 3141 4062 3142 4093 3143 4062 3144 4094 3145 4062 3146 4095 3147 4062 3148 4096 3149 4062 3150 4097 3151 4062 3152 4098 3153 4062 3154 4099 3155 4062 3156 4100 3157 4062 3158 4101 3159 4062 3160 4102 3161 4062 3162 4103 3163 4062 3164 4104 3165 4062 3166 4105 3167 4062 3168 4106 3169 4062 3170 4107 3171 4062 3172 4108 3173 4062 3174 4060 3176 4392 3177 4393 3178 4394 3179 4393 3180 4395 3181 4393 3182 4392 3184 4400 3185 4401 3186 4402 3187 4401 3188 4403 3189 4401 3190 4404 3191 4401 3192 4405 3193 4401 3194 4400 3196 4411 3197 4412 3198 4413 3199 4412 3200 4414 3201 4412 3202 4415 3203 4412 3204 4411 3206 4611 3207 4612 3208 4613 3210 4615 3211 4616 3214 4619 3215 4620 3216 4621 3218 4623 3219 4624 3220 4625 3221 4626 3224 4629 3225 4626 3227 4635 3228 4636 3229 4637 3232 4640 3233 4641 3235 4642 3236 4643 3237 4644 3238 4643 3240 4724 3241 4725 3242 4724 3244 4729 3245 4730 3246 4729 3248 4740 3249 4741 3250 4742 3251 4743 3252 4744 3253 4745 3254 4746 3255 4747 3256 4748 3257 4749 3258 4759 3259 4760 3260 4761 3261 4762 3262 4763 3263 4764 3265 4766 3266 4767 3267 4768 3268 4769 3269 4770 3270 4771 3272 4772 3273 4773 3279 4775 3280 4776 3281 4777 3282 4778 3284 4779 3285 4780 3292 4775 3294 4783 3296 4784 3297 4785 3298 4786 3299 4787 3300 4788 3301 4789 3302 4790 3303 4783 3307 4767 3308 4783 3310 4795 3311 4796 3312 4797 3313 4798 3314 4800 3315 4801 3316 4802 3317 4803 3318 4804 3320 4805 3321 4806 3323 4807 3324 4808 3326 4809 3331 4810 3332 4811 3333 4812 3334 4813 3335 4814 3336 4806 3339 4817 3341 4818 3342 4819 3343 4820 3345 4821 3350 4822 3351 4823 3352 4824 3353 4825 3354 4826 3355 4817 3358 4829 3365 4830 3372 4831 3382 4800 3383 4831 3385 4835 3386 4836 3390 4839 3391 4840 3392 4842 3393 4843 3395 4844 3404 4845 3406 4846 3407 4847 3413 4849 3415 4850 3416 4851 3417 4852 3418 4853 3420 4854 3425 4855 3426 4856 3427 4857 3428 4858 3429 4859 3430 4849 3434 4863 3435 4864 3439 4867 3440 4864 3442 4870 3443 4871 3444 4873 3445 4874 3446 4875 3447 4876 3448 4877 3449 4878 3450 4879 3451 4880 3453 4883 3454 4884 3455 4885 3461 4889 3462 4885 3464 4892 3465 4893 3471 4895 3472 4896 3475 4899 3477 4896 3479 4902 3480 4903 3486 4905 3487 4906 3488 4905 3489 4907 3505 4908 3506 4907 3507 4910 3508 4907 3509 4905 3510 4903 3512 4914 3513 4915 3519 4917 3520 4915 3522 4924 3523 4925 3524 4926 3525 4927 3526 4928 3527 4929 3528 4930 3530 4931 3536 4933 3542 4934 3550 4936 3552 4937 3553 4938 3555 4939 3560 4940 3561 4941 3562 4942 3563 4936 3566 4945 3572 4946 3578 4948 3580 4949 3585 4945 3586 4953 3587 4954 3588 4955 3589 4956 3590 4957 3591 4958 3593 4959 3594 4960 3601 4962 3603 4963 3610 4953 3612 4967 3614 4968 3615 4969 3616 4970 3618 4971 3638 4972 3639 4973 3640 4974 3641 4967 3644 4977 3645 4978 3646 4979 3647 4980 3649 4981 3654 4982 3655 4983 3656 4984 3658 4985 3663 4977 3664 4988 3665 4989 3666 4990 3667 4991 3669 4992 3674 4993 3675 4994 3676 4995 3678 4996 3683 4988 3685 4999 3686 5000 3692 5001 3705 5003 3706 5004 3707 5005 3710 5007 3714 5011 3715 5012 3721 5013 3727 5014 3730 5016 3731 5017 3733 5019 3737 4925 3738 5019 3740 5025 3741 5026 3745 5027 3747 5028 3748 5029 3750 5030 3755 5031 3756 5032 3757 5033 3758 5034 3759 5027 3762 5037 3763 5038 3764 5039 3765 5040 3766 5041 3767 5042 3768 5043 3769 5044 3771 5045 3776 5037 3778 5048 3779 5049 3784 5026 3785 5049 3787 5054 3788 5055 3789 5056 3790 5057 3791 5058 3792 5059 3793 5060 3794 5061 3795 5062 3796 5055 3797 5054 3799 5066 3800 5067 3801 5069 3802 5070 3803 5071 3804 5072 3805 5073 3806 5074 3808 5075 3814 5076 3815 5077 3821 5078 3829 5079 3835 5081 3837 5082 3838 5083 3840 5084 3845 5085 3846 5086 3847 5087 3848 5081 3851 5090 3852 5091 3853 5092 3854 5093 3855 5094 3856 5095 3857 5096 3858 5097 3859 5098 3862 5099 3865 5100 3870 5069 3871 5100 3873 5105 3874 5106 3875 5107 3876 5109 3877 5110 3878 5111 3879 5112 3880 5113 3882 5114 3891 5115 3893 5116 3899 5117 3900 5118 3902 5119 3903 5120 3905 5121 3910 5122 3911 5123 3912 5118 3916 5109 3917 5118 3919 5128 3920 5129 3921 5130 3922 5131 3923 5133 3924 5134 3925 5135 3926 5136 3928 5137 3929 5138 3935 5140 3937 5141 3938 5142 3939 5143 3940 5144 3941 5140 3944 5147 3946 5148 3947 5149 3948 5150 3949 5151 3950 5147 3953 5154 3955 5155 3956 5156 3957 5157 3958 5158 3959 5159 3960 5160 3961 5161 3962 5162 3963 5163 3964 5154 3968 5133 3969 5154 3971 5168 3972 5169 3973 5170 3974 5171 3975 5172 3976 5173 3978 5174 3979 5175 3986 5176 3987 5177 3990 5169 3991 5177 3993 5181 3994 5182 3995 5183 3996 5185 4001 5186 4007 5187 4015 5189 4017 5190 4018 5191 4019 5192 4020 5193 4021 5194 4022 5195 4023 5196 4024 5197 4025 5189 4028 5200 4030 5201 4031 5202 4032 5203 4033 5204 4035 5205 4044 5206 4045 5207 4046 5208 4047 5200 4050 5211 4051 5212 4052 5213 4053 5214 4054 5215 4055 5216 4056 5217 4057 5218 4058 5219 4060 5220 4061 5221 4068 5211 4070 5224 4071 5225 4074 5185 4075 5225 4077 5230 4078 5231 4079 5232 4080 5233 4081 5234 4082 5235 4083 5236 4085 5237 4091 5239 4097 5240 4105 5242 4107 5243 4108 5244 4109 5245 4110 5246 4111 5247 4112 5248 4113 5249 4114 5242 4117 5252 4118 5253 4119 5254 4120 5255 4121 5256 4122 5257 4123 5258 4124 5259 4125 5260 4126 5252 4128 5263 4129 5264 4133 5267 4134 5268 4135 5269 4136 5270 4137 5271 4138 5272 4140 5273 4141 5274 4147 5276 4149 5277 4154 5267 4155 5231 4156 5267 4158 5283 4159 5284 4160 5285 4161 5286 4162 5287 4164 5288 4170 5290 4172 5291 4173 5292 4174 5293 4175 5294 4176 5295 4177 5296 4178 5297 4179 5298 4180 5290 4183 5301 4184 5302 4185 5303 4186 5304 4187 5305 4188 5306 4189 5307 4190 5308 4191 5309 4193 5310 4194 5311 4201 5301 4203 5314 4204 5315 4207 5284 4208 5315 4210 5320 4212 5321 4218 5322 4224 5324 4225 5325 4226 5326 4230 5329 4231 5330 4232 5331 4236 5334 4237 5335 4238 5336 4240 5337 4245 5338 4246 5339 4247 5340 4248 5341 4250 5344 4251 5345 4252 5346 4253 5347 4257 5350 4258 5351 4263 5355 4264 5356 4265 5357 4268 5360 4269 5361 4270 5362 4272 5364 4273 5365 4274 5366 4277 5369 4278 5370 4281 5373 4282 5374 4287 5378 4293 5379 4294 5380 4295 5381 4296 5382 4297 5383 4298 5384 4299 5385 4301 5387 4303 5388 4304 5389 4305 5390 4306 5391 4307 5387 4310 5392 4315 5393 4316 5394 4317 5395 4318 5396 4319 5387 4323 5378 4329 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/lives.rivet", 177, "items.rivet", 394, "stats.rivet", 1209, "levels.rivet", 1383, "rivet/note.rivet", 1430, "loot.rivet", 1444, "hero.rivet", 1620, "rivet/hits.rivet", 2180, "foes.rivet", 2241, "fight.rivet", 3187, "looks.rivet", 3275, "moves.rivet", 3415, "shop.rivet", 3534, "skills.rivet", 3671, "rivet/language.rivet", 3961, "rivet/text.rivet", 4588, "screen.rivet", 4731, "world.rivet", 5399, "main.rivet", 5593}, debug.info(1, "l") - 17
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

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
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

local greet, give_life, say_in_chat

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

local players_in: {any} = {}
local players_loading: {any} = {}
rivet_top.players_heard = false
local greeters: {any} = {}

@native local function player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		greet(g, player)
	end
end

@native local function player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			player_comes(player)
		end
	end, true)), watch)
end

@native function rivet_top.player_leaves(player)
	local watch = players_loading[player]

	if watch ~= nil then
		players_loading[player] = nil
		rivet_life_end(watch)
	end

	do
		local _24 = players_in
		local _25 = 0

		for _26 = 1, #_24 do
			local p = _24[_26]

			if p ~= player then
				_25 += 1
				_24[_25] = p
			end
		end

		for _26 = #_24, _25 + 1, -1 do
			_24[_26] = nil
		end
	end

	for _, g: {any} in table.clone(greeters) do
		local g_stays: {any} = g.stays
		local stay = g_stays[player]

		if stay ~= nil then
			g_stays[player] = nil
			rivet_life_end(stay)
		end
	end
end

@native local function hear_players()
	if rivet_top.players_heard then
		return
	end

	rivet_top.players_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_tie(Players.PlayerAdded:Connect(rivet_thread("`on` at rivet/players.rivet:81", function(player)
		if player.Presence == Enum.PlayerPresence.Connected then
			player_comes(player)
		else
			player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		rivet_top.player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			player_loads(player)
		end
	end
end

@native function greet(g: {any}, player)
	if not g.live or g.stays[player] ~= nil then
		return
	end

	local stay = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = g.heard
	g.stays[player] = stay

	task.spawn(rivet_thread("`spawn` at rivet/players.rivet:112", function()
		rivet_run(run, player, stay)
	end))
end

@native function rivet_top.drop_greeter(g: {any})
	if not g.live then
		return
	end

	g.live = false

	do
		local _27 = greeters
		local _28 = 0

		for _29 = 1, #_27 do
			local x = _27[_29]

			if x ~= g then
				_28 += 1
				_27[_28] = x
			end
		end

		for _29 = #_27, _28 + 1, -1 do
			_27[_29] = nil
		end
	end

	for player, stay in table.clone(g.stays) do
		g.stays[player] = nil
		rivet_life_end(stay)
	end
end

@native function rivet_top.Players_entered(self, heard, life)
	hear_players()
	local g: {any} = {heard = heard, stays = {}, live = true}
	table.insert(greeters, g)

	for _, player in table.clone(players_in) do
		greet(g, player)
	end

	life:Connect(rivet_thread("`on` at rivet/players.rivet:145", function()
		rivet_top.drop_greeter(g)
	end, true))
end

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

local spawners: {any} = {}
local livings: {any} = {}
rivet_top.lives_heard = false

@native local function life_stops(player, l: {any})
	local it = l.watch

	if it ~= nil then
		rivet_life_end(it)
	end

	l.watch = nil
	local life = l.life
	l.life = nil
	l.body = nil
	l.character = nil
	local ended = life

	if ended == nil then
		return
	end

	for _, s: {any} in table.clone(spawners) do
		local s_lives: {any} = s.lives
		local own = s_lives[player]

		if own ~= nil then
			s_lives[player] = nil
			rivet_life_end(own)
		end
	end

	rivet_life_end(ended)
end

@native local function life_begins(player, l: {any}, body)
	local character = rivet_as_kids(body, rivet_kids_Character, false)

	if character == nil then
		return false
	end

	local it_ = l.watch

	if it_ ~= nil then
		rivet_life_end(it_)
	end

	l.watch = nil
	local humanoid = rivet_child_sure(character, "Humanoid")

	if humanoid.Health <= 0 then
		return true
	end

	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	l.body = body
	l.character = character
	l.life = life
	l.watch = watch

	rivet_tie(humanoid:GetPropertyChangedSignal("Health"):Connect(rivet_thread("`on` at rivet/lives.rivet:72", function()
		if humanoid.Health <= 0 and l.life == life then
			life_stops(player, l)
		end
	end, true)), watch)

	if RunService:IsRunning() then
		rivet_tie(humanoid.Died:Connect(rivet_thread("`on` at rivet/lives.rivet:79", function()
			if l.life == life then
				life_stops(player, l)
			end
		end, true)), watch)
	end

	rivet_tie(body.Destroying:Connect(rivet_thread("`on` at rivet/lives.rivet:86", function()
		if l.life == life then
			life_stops(player, l)
		end
	end, true)), watch)

	for _, s: {any} in table.clone(spawners) do
		give_life(s, player)
	end

	return true
end

local function life_starts(player, l: {any}, body)
	life_stops(player, l)
	local b = body

	if b == nil then
		return
	end

	if life_begins(player, l, b) then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	l.watch = watch

	rivet_tie(b.ChildAdded:Connect(rivet_thread("`on` at rivet/lives.rivet:112", function()
		local now = player.Character

		if now ~= nil and not now:IsA("Model") then
			now = nil
		end

		if l.life == nil and now == b then
			life_begins(player, l, b)
		end
	end, true)), watch)
end

@native function give_life(s: {any}, player)
	local l: {any} = livings[player]

	if l == nil then
		return
	end

	local character = l.character

	if character == nil then
		return
	end

	if not s.live or l.life == nil or s.lives[player] ~= nil then
		return
	end

	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	local run = s.heard
	s.lives[player] = life

	task.spawn(rivet_thread("`spawn` at rivet/lives.rivet:134", function()
		rivet_run(run, player, character, life)
	end))
end

@native function rivet_top.drop_spawner(s: {any})
	if not s.live then
		return
	end

	s.live = false

	do
		local _30 = spawners
		local _31 = 0

		for _32 = 1, #_30 do
			local x = _30[_32]

			if x ~= s then
				_31 += 1
				_30[_31] = x
			end
		end

		for _32 = #_30, _31 + 1, -1 do
			_30[_32] = nil
		end
	end

	for player, life in table.clone(s.lives) do
		s.lives[player] = nil
		rivet_life_end(life)
	end
end

function rivet_top.lives_come(player, stay)
	local l: {any} = {body = nil, character = nil, life = nil, watch = nil}
	livings[player] = l

	rivet_tie(player.CharacterAdded:Connect(rivet_thread("`on` at rivet/lives.rivet:158", function(body)
		life_starts(player, l, body)
	end, true)), stay)

	rivet_tie(player.CharacterRemoving:Connect(rivet_thread("`on` at rivet/lives.rivet:162", function(body)
		local l_body = l.body

		if l_body == nil or l_body == body then
			life_stops(player, l)
		end
	end, true)), stay)

	stay:Connect(rivet_thread("`on` at rivet/lives.rivet:168", function()
		life_stops(player, l)
		livings[player] = nil
	end, true))

	local _33 = player.Character
	if _33 ~= nil and not _33:IsA("Model") then _33 = nil end
	life_starts(player, l, _33)
end

local function hear_lives()
	if rivet_top.lives_heard then
		return
	end

	rivet_top.lives_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	local _34 = rivet_thread("`entered` at rivet/lives.rivet:185", function(player, stay)
		rivet_top.lives_come(player, stay)
	end, true)

	rivet_top.Players_entered(Players, _34, always)
end

@native local function Players_spawned(self, heard, life)
	hear_lives()
	local s: {any} = {heard = heard, lives = {}, live = true}
	table.insert(spawners, s)

	for _, player in Players_playing(Players) do
		give_life(s, player)
	end

	life:Connect(rivet_thread("`on` at rivet/lives.rivet:205", function()
		rivet_top.drop_spawner(s)
	end, true))
end

function rivet_top.Effect_usable(self: {any})
	local _35 = self[1]

	if _35 == "Heal" or _35 == "FullHeal" or _35 == "Feast" or _35 == "Poison" or _35 == "Rune" then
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

	local function _36()
		local loot_count: number = rivet_Loot_count(loot)

		if loot_count > 1 then
			prompt.ObjectText = `{info.name} x{loot_count}`
		else
			prompt.ObjectText = info.name
		end
	end

	rivet_follow(prompt, _36, rivet_shows[17])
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
			local _37 = Instance.new("ImageLabel")
			_37.Size = UDim2.new(1, 0, 1, 0)
			_37.BackgroundTransparency = 1
			_37.Image = info.icon
			_37.Parent = billboardgui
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
	local it____________ = rivet_as_kids(who.Character, rivet_kids_Character, false)

	if it____________ ~= nil then
		root = rivet_child_sure(it____________, "HumanoidRootPart")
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
			local _38 = Instance.new("TextLabel")
			_38.Size = UDim2.new(1, 0, 1, 0)
			_38.BackgroundTransparency = 1
			_38.Text = "LEVEL UP!"
			_38.TextColor3 = Color3.fromRGB(255, 219, 12)
			_38.TextStrokeTransparency = 0
			_38.Font = Enum.Font.SourceSansBold
			_38.TextScaled = true
			_38.Parent = sign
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
				local _39 = Instance.new("TextLabel")
				_39.Size = UDim2.new(1, 0, 1, 0)
				_39.BackgroundTransparency = 1
				local _40

				if blocked then
					local _41 = math.floor(damage)
					if _41 * 0 ~= 0 then rivet_whole("math.floor") end
					_40 = `{_41} block`
				else
					local _42 = math.floor(damage)
					if _42 * 0 ~= 0 then rivet_whole("math.floor") end
					_40 = `{_42}`
				end

				_39.Text = _40
				_39.TextColor3 = if critical then Color3.fromRGB(255, 200, 40) else Color3.fromRGB(255, 255, 255)
				_39.TextStrokeTransparency = 0
				_39.Font = Enum.Font.SourceSansBold
				_39.TextScaled = true
				_39.Parent = billboardgui_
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
rivet_top.INK = Color3.fromRGB(30, 24, 20)
rivet_top.BAR_BACK = Color3.fromRGB(40, 20, 20)
rivet_top.BAR = Color3.fromRGB(220, 60, 50)

local function bit(name: string, shape, size: vector, color: Color3, at: CFrame)
	local _43 = Instance.new("Part")
	_43.Name = name
	_43.Shape = shape
	_43.Size = size
	_43.CFrame = at
	_43.Color = color
	_43.Material = Enum.Material.SmoothPlastic
	_43.Anchored = true
	_43.CanCollide = false
	_43.CanQuery = false
	_43.CanTouch = false
	return _43
end

local function shroom(d: number, cap: Color3, beard: boolean)
	local feet: CFrame = CFrame.new(0, -d / 2, 0)
	local model = Instance.new("Model")
	model.Name = "Look"

	do
		bit("Stem", Enum.PartType.Cylinder, Vector3.new(d * 0.55, d * 0.45, d * 0.45), WHITE, feet * CFrame.new(0, d * 0.28, 0) * CFrame.Angles(0, 0, math.rad(90))).Parent = model
		bit("Cap", Enum.PartType.Ball, Vector3.new(d, d * 0.6, d), cap, feet * CFrame.new(0, d * 0.65, 0)).Parent = model
		bit("Eye", Enum.PartType.Ball, Vector3.new(d * 0.1, d * 0.14, d * 0.1), rivet_top.INK, feet * CFrame.new(-d * 0.1, d * 0.34, -d * 0.22)).Parent = model
		bit("Eye", Enum.PartType.Ball, Vector3.new(d * 0.1, d * 0.14, d * 0.1), rivet_top.INK, feet * CFrame.new(d * 0.1, d * 0.34, -d * 0.22)).Parent = model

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
	local _44 = rivet_Foe_kind(foe)

	if _44 == 0 then
		return shroom(d, Color3.fromRGB(235, 120, 110), false)
	elseif _44 == 1 then
		return shroom(d, Color3.fromRGB(200, 50, 45), false)
	elseif _44 == 2 then
		return shroom(d, Color3.fromRGB(140, 80, 50), true)
	elseif _44 == 3 then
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
				local _45 = Instance.new("TextLabel")
				_45.Size = UDim2.new(1, 0, 0, 20)
				_45.BackgroundTransparency = 1

				local function _46()
					if rivet_Foe_giant(foe) then
						_45.Text = `Lvl.{rivet_Foe_level(foe)} Giant {info.name}`
					else
						_45.Text = `Lvl.{rivet_Foe_level(foe)} {info.name}`
					end
				end

				rivet_follow(_45, _46, rivet_shows[18], rivet_shows[21])
				_45.TextColor3 = WHITE
				_45.TextStrokeTransparency = 0.3
				_45.Font = Enum.Font.SourceSansBold
				_45.TextScaled = true
				_45.Parent = billboardgui__
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 10, 0, 24)
			frame.Size = UDim2.new(1, -20, 0, 8)
			frame.BackgroundColor3 = rivet_top.BAR_BACK
			frame.BorderSizePixel = 0

			local function _47()
				local foe_health: number = rivet_Foe_health(foe)
				frame.Visible = foe_health < rivet_Foe_max_health(foe) and foe_health > 0
			end

			rivet_follow(frame, _47, rivet_shows[19], rivet_shows[20])

			do
				do
					local _48 = Instance.new("Frame")

					local function _49()
						_48.Size = UDim2.new(math.clamp(rivet_Foe_health(foe) / rivet_Foe_max_health(foe), 0, 1), 0, 1, 0)
					end

					rivet_follow(_48, _49, rivet_shows[19], rivet_shows[20])
					_48.BackgroundColor3 = rivet_top.BAR
					_48.BorderSizePixel = 0
					_48.Parent = frame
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
	local function _50()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local _51 = rivet_thread("`spawned` at moves.rivet:62", function(player, character, life)
			if player ~= me then
				return
			end

			rivet_tie(rivet_child_sure(character, "Humanoid").StateChanged:Connect(rivet_thread("`on` at moves.rivet:67", function(_, now)
				if now == Enum.HumanoidStateType.Jumping then
					remote_jumped:FireServer()
				end
			end, true)), life)
		end, true)

		Players_spawned(Players, _51, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
	end

	_50()
end

function rivet_top.shelf()
	return {15, 23, 3, 4, 22, 38, 48, 46, 45, 44, 30, 31, 47, 35}
end

function rivet_top.price(item: number)
	return math.max(Item_info(item).buy, 1)
end

local function Skill_info(self: number)
	if self == 0 then
		return {name = "Regeneration", about = "Heals every player near you.", mana = 5, cooldown = 10, windup = 1, radius = 10}
	else
		return {name = "Ground Slam", about = "Strikes every monster around you.", mana = 10, cooldown = 15, windup = 0.5, radius = 15 * rivet_top.grown()}
	end
end

function rivet_top.grown()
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

function rivet_top.decimal_sign(language: number)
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
	local _52 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _52[1], _52[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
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
rivet_top.HEALTH = Color3.fromRGB(214, 52, 48)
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

local function bar(color: Color3, filled: number, text: string, y: number)
	local frame_ = Instance.new("Frame")
	frame_.Position = UDim2.new(0, 0, 0, y)
	frame_.Size = UDim2.new(1, 0, 0, 22)
	frame_.BackgroundColor3 = PANEL
	frame_.BorderSizePixel = 0

	do
		do
			local _53 = Instance.new("UICorner")
			_53.CornerRadius = UDim.new(0, 6)
			_53.Parent = frame_
		end

		local frame__ = Instance.new("Frame")
		frame__.Size = UDim2.new(math.clamp(filled, 0, 1), 0, 1, 0)
		frame__.BackgroundColor3 = color
		frame__.BorderSizePixel = 0

		do
			do
				local _54 = Instance.new("UICorner")
				_54.CornerRadius = UDim.new(0, 6)
				_54.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _55 = Instance.new("TextLabel")
			_55.Size = UDim2.new(1, 0, 1, 0)
			_55.BackgroundTransparency = 1
			_55.Text = text
			_55.TextColor3 = LIGHT
			_55.TextStrokeTransparency = 0.5
			_55.Font = Enum.Font.SourceSansBold
			_55.TextScaled = true
			_55.Parent = frame_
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
			local _56 = Instance.new("TextLabel")
			_56.Size = UDim2.new(0, 140, 0, 26)
			_56.BackgroundTransparency = 1

			local function _57()
				_56.Text = `Lvl.{hero.level}`
			end

			rivet_follow(_56, _57, rivet_shows[10])
			_56.TextColor3 = LIGHT
			_56.TextStrokeTransparency = 0.4
			_56.Font = Enum.Font.SourceSansBold
			_56.TextScaled = true
			_56.TextXAlignment = Enum.TextXAlignment.Left
			_56.Parent = frame___
		end

		do
			local _58 = Instance.new("TextLabel")
			_58.Position = UDim2.new(1, -140, 0, 0)
			_58.Size = UDim2.new(0, 140, 0, 26)
			_58.BackgroundTransparency = 1

			local function _59()
				_58.Text = grouped(hero.gold, 0, 13) .. " gold"
			end

			rivet_follow(_58, _59, rivet_shows[9])
			_58.TextColor3 = GOLD
			_58.TextStrokeTransparency = 0.4
			_58.Font = Enum.Font.SourceSansBold
			_58.TextScaled = true
			_58.TextXAlignment = Enum.TextXAlignment.Right
			_58.Parent = frame___
		end

		local _60 = rivet_top.health / rivet_top.max_health
		local _61 = math.floor(rivet_top.health)
		if _61 * 0 ~= 0 then rivet_whole("math.floor") end
		local _62 = _61
		local _63 = math.floor(rivet_top.max_health)
		if _63 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(rivet_top.HEALTH, _60, `{_62} / {_63}`, 30).Parent = frame___
		local vitals_mana: number = vitals.mana
		local vitals_stats____: {any} = vitals.stats
		local vitals_stats_max_mana: number = vitals_stats____.max_mana
		local _64 = vitals_mana / vitals_stats_max_mana
		local _65 = math.floor(vitals_mana)
		if _65 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(rivet_top.MANA, _64, `{_65} / {vitals_stats_max_mana}`, 56).Parent = frame___
		local hero_exp: number = hero.exp
		local _66 = hero_exp / next_
		local _67 = math.floor(hero_exp)
		if _67 * 0 ~= 0 then rivet_whole("math.floor") end
		local _68 = _67
		local _69 = math.floor(next_)
		if _69 * 0 ~= 0 then rivet_whole("math.floor") end
		bar(rivet_top.EXP, _66, `{_68} / {_69} exp`, 82).Parent = frame___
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

	local function _70()
		if picked == place then
			button.BackgroundColor3 = EDGE
		else
			button.BackgroundColor3 = PANEL
		end
	end

	rivet_follow(button, _70, rivet_shows[4])
	button.Image = info.icon

	do
		do
			local _71 = Instance.new("UICorner")
			_71.CornerRadius = UDim.new(0, 6)
			_71.Parent = button
		end

		do
			local _72 = Instance.new("TextLabel")
			_72.AnchorPoint = Vector2.new(1, 1)
			_72.Position = UDim2.new(1, -3, 1, -1)
			_72.Size = UDim2.new(0, 30, 0, 18)
			_72.BackgroundTransparency = 1

			local function _73()
				_72.Text = rivet_top.stack_text(stack)
			end

			rivet_follow(_72, _73, rivet_shows[6])
			_72.TextColor3 = LIGHT
			_72.TextStrokeTransparency = 0.3
			_72.Font = Enum.Font.SourceSansBold
			_72.TextScaled = true
			_72.TextXAlignment = Enum.TextXAlignment.Right
			_72.Parent = button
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
			local _74 = buffer.create(1)
			buffer.writeu8(_74, 0, slot)
			remote_unequip:FireServer(_74)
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

	local _75 = Hero.record.bag
	return _75[place] or rivet_past_end(_75, place)
end

function rivet_top.action_text(stack: {any}?)
	local info: {any} = if stack ~= nil then Item_info(stack.item) else nil

	if info == nil then
		return ""
	end

	if info.slot ~= nil then
		return "Wear"
	else
		local _77
		local it__________________________________: {any}? = info.effect

		if it__________________________________ ~= nil then
			_77 = rivet_top.Effect_usable(it__________________________________)
		else
			_77 = nil
		end

		local _76 = _77

		if _76 == nil then
			_76 = false
		end

		if _76 then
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

	local function _78()
		frame____.Visible = rivet_top.bag_open
	end

	rivet_follow(frame____, _78, rivet_shows[2])

	do
		local _79 = Instance.new("UICorner")
		_79.CornerRadius = UDim.new(0, 10)
		_79.Parent = frame____
	end

	do
		local _80 = Instance.new("UIPadding")
		_80.PaddingTop = UDim.new(0, 10)
		_80.PaddingLeft = UDim.new(0, 10)
		_80.PaddingRight = UDim.new(0, 10)
		_80.Parent = frame____
	end

	do
		local _81 = Instance.new("TextLabel")
		_81.Size = UDim2.new(1, 0, 0, 26)
		_81.BackgroundTransparency = 1

		local function _82()
			_81.Text = `Bag  {#Hero.record.bag} / {40}`
		end

		rivet_follow(_81, _82, rivet_shows[8], rivet_shows[15])
		_81.TextColor3 = LIGHT
		_81.Font = Enum.Font.SourceSansBold
		_81.TextScaled = true
		_81.Parent = frame____
	end

	local frame_____ = Instance.new("Frame")
	frame_____.Position = UDim2.new(0, 0, 0, 32)
	frame_____.Size = UDim2.new(1, 0, 0, 180)
	frame_____.BackgroundTransparency = 1

	do
		do
			local _83 = Instance.new("UIListLayout")
			_83.Padding = UDim.new(0, 2)
			_83.Parent = frame_____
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
			local _84 = Instance.new("UIGridLayout")
			_84.CellSize = UDim2.new(0, 52, 0, 52)
			_84.CellPadding = UDim2.new(0, 6, 0, 6)
			_84.Parent = scrollingframe
		end

		@native local function _85()
			for place: number, stack: {any} in Hero.record.bag do
				rivet_top.cell(stack, place).Parent = scrollingframe
			end
		end

		rivet_remake(scrollingframe, _85, rivet_shows[8])
	end

	scrollingframe.Parent = frame____

	do
		local _86 = Instance.new("TextLabel")
		_86.Position = UDim2.new(0, 0, 0, 446)
		_86.Size = UDim2.new(1, 0, 0, 22)
		_86.BackgroundTransparency = 1

		local function _87()
			local _89
			local it___________________________________: {any}? = picked_stack()

			if it___________________________________ ~= nil then
				_89 = Item_info(it___________________________________.item).about
			else
				_89 = nil
			end

			local _88 = _89

			if _88 == nil then
				_88 = ""
			end

			_86.Text = _88
		end

		rivet_follow(_86, _87, rivet_shows[4], rivet_shows[7], rivet_shows[8], rivet_shows[15])
		_86.TextColor3 = DIM
		_86.Font = Enum.Font.SourceSans
		_86.TextScaled = true
		_86.Parent = frame____
	end

	local act = Instance.new("TextButton")
	act.Position = UDim2.new(0, 0, 0, 474)
	act.Size = UDim2.new(0.48, 0, 0, 34)
	act.BackgroundColor3 = EDGE

	local function _90()
		act.Text = rivet_top.action_text(picked_stack())
	end

	rivet_follow(act, _90, rivet_shows[4], rivet_shows[7], rivet_shows[8], rivet_shows[15])
	act.TextColor3 = LIGHT
	act.Font = Enum.Font.SourceSansBold
	act.TextScaled = true

	local function _91()
		act.Visible = rivet_top.action_text(picked_stack()) ~= ""
	end

	rivet_follow(act, _91, rivet_shows[4], rivet_shows[7], rivet_shows[8], rivet_shows[15])
	act.Parent = frame____
	local drop = Instance.new("TextButton")
	drop.Position = UDim2.new(0.52, 0, 0, 474)
	drop.Size = UDim2.new(0.48, 0, 0, 34)
	drop.BackgroundColor3 = EDGE

	local function _92()
		drop.Text = rivet_top.drop_text(picked_stack())
	end

	rivet_follow(drop, _92, rivet_shows[4], rivet_shows[5], rivet_shows[6], rivet_shows[7], rivet_shows[8], rivet_shows[15])
	drop.TextColor3 = LIGHT
	drop.Font = Enum.Font.SourceSansBold
	drop.TextScaled = true

	local function _93()
		drop.Visible = picked_stack() ~= nil
	end

	rivet_follow(drop, _93, rivet_shows[4], rivet_shows[8], rivet_shows[15])
	drop.Parent = frame____

	act.Activated:Connect(rivet_thread("`on` at screen.rivet:268", function()
		local place: number = picked

		if place == nil then
			return
		end

		local info: {any}
		local it____________________________________: {any}? = picked_stack()

		if it____________________________________ ~= nil then
			info = Item_info(it____________________________________.item)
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
		local _94 = Instance.new("TextLabel")
		_94.Size = UDim2.new(1, -40, 1, 0)
		_94.BackgroundTransparency = 1

		local function _95()
			_94.Text = `{name}  {Hero.record.points[stat] or 0}`
		end

		rivet_follow(_94, _95, rivet_shows[11], rivet_shows[16])
		_94.TextColor3 = LIGHT
		_94.Font = Enum.Font.SourceSansBold
		_94.TextScaled = true
		_94.TextXAlignment = Enum.TextXAlignment.Left
		_94.Parent = frame______
	end

	local plus = Instance.new("TextButton")
	plus.Position = UDim2.new(1, -34, 0, 0)
	plus.Size = UDim2.new(0, 34, 1, 0)
	plus.BackgroundColor3 = EDGE
	plus.Text = "+"
	plus.TextColor3 = LIGHT
	plus.Font = Enum.Font.SourceSansBold
	plus.TextScaled = true

	local function _96()
		plus.Visible = Hero_points_left(Hero.record) > 0
	end

	rivet_follow(plus, _96, rivet_shows[10], rivet_shows[11], rivet_shows[16])
	plus.Parent = frame______

	plus.Activated:Connect(rivet_thread("`on` at screen.rivet:317", function()
		local _97 = buffer.create(1)
		buffer.writeu8(_97, 0, stat)
		remote_raise:FireServer(_97)
	end, true))

	return frame______
end

local function line(text: string)
	local _98 = Instance.new("TextLabel")
	_98.Size = UDim2.new(1, 0, 0, 22)
	_98.BackgroundTransparency = 1
	_98.Text = text
	_98.TextColor3 = DIM
	_98.Font = Enum.Font.SourceSans
	_98.TextScaled = true
	_98.TextXAlignment = Enum.TextXAlignment.Left
	return _98
end

function rivet_top.stats_window()
	local stats: {any} = Vitals.record.stats
	local frame_______ = Instance.new("Frame")
	frame_______.AnchorPoint = Vector2.new(0, 0.5)
	frame_______.Position = UDim2.new(0, 16, 0.5, -40)
	frame_______.Size = UDim2.new(0, 260, 0, 420)
	frame_______.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame_______.BackgroundTransparency = 0.1

	local function _99()
		frame_______.Visible = rivet_top.stats_open
	end

	rivet_follow(frame_______, _99, rivet_shows[3])

	do
		do
			local _100 = Instance.new("UICorner")
			_100.CornerRadius = UDim.new(0, 10)
			_100.Parent = frame_______
		end

		do
			local _101 = Instance.new("UIPadding")
			_101.PaddingTop = UDim.new(0, 10)
			_101.PaddingLeft = UDim.new(0, 12)
			_101.PaddingRight = UDim.new(0, 12)
			_101.Parent = frame_______
		end

		do
			local _102 = Instance.new("UIListLayout")
			_102.Padding = UDim.new(0, 4)
			_102.Parent = frame_______
		end

		do
			local _103 = Instance.new("TextLabel")
			_103.Size = UDim2.new(1, 0, 0, 26)
			_103.BackgroundTransparency = 1

			local function _104()
				_103.Text = `{Hero_points_left(Hero.record)} points left`
			end

			rivet_follow(_103, _104, rivet_shows[10], rivet_shows[11], rivet_shows[16])
			_103.TextColor3 = GOLD
			_103.Font = Enum.Font.SourceSansBold
			_103.TextScaled = true
			_103.Parent = frame_______
		end

		stat_row(0, "STR").Parent = frame_______
		stat_row(2, "DEX").Parent = frame_______
		stat_row(1, "INT").Parent = frame_______
		stat_row(3, "VIT").Parent = frame_______
		line(`Damage {stats.damage}`).Parent = frame_______
		line(`Defense {stats.defense}`).Parent = frame_______
		line(`Health {stats.max_health}`).Parent = frame_______
		line(`Mana {stats.max_mana}`).Parent = frame_______
		local _105 = math.floor(stats.critical_chance * 1000)
		if _105 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Critical {_105 / 10}%`).Parent = frame_______
		local _106 = math.floor(stats.block_chance * 1000)
		if _106 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Block {_106 / 10}%`).Parent = frame_______
		local _107 = math.floor(stats.attack_speed * 100)
		if _107 * 0 ~= 0 then rivet_whole("math.floor") end
		line(`Attack speed {_107 / 100}`).Parent = frame_______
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

	local function _108()
		if vitals.tired then
			frame________.BorderSizePixel = 2
		else
			frame________.BorderSizePixel = 0
		end
	end

	rivet_follow(frame________, _108, rivet_shows[14])
	frame________.BorderColor3 = rivet_top.TIRED

	local function _109()
		frame________.Visible = vitals.stamina < most
	end

	rivet_follow(frame________, _109, rivet_shows[13])

	do
		do
			local _110 = Instance.new("Frame")
			_110.AnchorPoint = Vector2.new(0, 1)
			_110.Position = UDim2.new(0, 0, 1, 0)

			local function _111()
				_110.Size = UDim2.new(1, 0, math.clamp(vitals.stamina / most, 0, 1), 0)
			end

			rivet_follow(_110, _111, rivet_shows[13])
			_110.BackgroundColor3 = rivet_top.STAMINA
			_110.BorderSizePixel = 0
			_110.Parent = frame________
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
			local _112 = Instance.new("UICorner")
			_112.CornerRadius = UDim.new(0, 8)
			_112.Parent = frame_________
		end

		do
			local _113 = Instance.new("ImageLabel")
			_113.Size = UDim2.new(1, 0, 1, 0)
			_113.BackgroundTransparency = 1
			_113.Image = rivet_top.icon_of(skill)
			_113.ImageTransparency = if cooling or short_ then 0.6 else 0
			_113.Parent = frame_________
		end

		do
			local _114 = Instance.new("InputActionLabel")
			_114.AnchorPoint = Vector2.new(0, 0)
			_114.Position = UDim2.new(0, 2, 0, 2)
			_114.Size = UDim2.new(0, 20, 0, 20)
			_114.InputAction = action
			_114.Parent = frame_________
		end

		do
			local _115 = Instance.new("TextLabel")
			_115.AnchorPoint = Vector2.new(0.5, 0)
			_115.Position = UDim2.new(0.5, 0, 1, 2)
			_115.Size = UDim2.new(1, 20, 0, 16)
			_115.BackgroundTransparency = 1
			_115.Text = `{info.name}  {info.mana} MP`
			_115.TextColor3 = if short_ then rivet_top.HEALTH else DIM
			_115.TextStrokeTransparency = 0.5
			_115.Font = Enum.Font.SourceSans
			_115.TextScaled = true
			_115.Parent = frame_________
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
			local _116 = Instance.new("UIListLayout")
			_116.FillDirection = Enum.FillDirection.Horizontal
			_116.Padding = UDim.new(0, 12)
			_116.Parent = frame__________
		end

		rivet_top.skill_button(0, input_Cast_actions.regenerate).Parent = frame__________
		rivet_top.skill_button(1, input_Cast_actions.slam).Parent = frame__________
	end

	return frame__________
end

function rivet_top.ware(item: number)
	local info: {any} = Item_info(item)
	local cost: number = rivet_top.price(item)
	local frame___________ = Instance.new("Frame")
	frame___________.Size = UDim2.new(1, 0, 0, 44)
	frame___________.BackgroundColor3 = PANEL
	frame___________.BorderSizePixel = 0

	do
		local _117 = Instance.new("UICorner")
		_117.CornerRadius = UDim.new(0, 6)
		_117.Parent = frame___________
	end

	do
		local _118 = Instance.new("ImageLabel")
		_118.Size = UDim2.new(0, 44, 0, 44)
		_118.BackgroundTransparency = 1
		_118.Image = info.icon
		_118.Parent = frame___________
	end

	do
		local _119 = Instance.new("TextLabel")
		_119.Position = UDim2.new(0, 52, 0, 2)
		_119.Size = UDim2.new(1, -140, 0, 22)
		_119.BackgroundTransparency = 1
		_119.Text = info.name
		_119.TextColor3 = LIGHT
		_119.Font = Enum.Font.SourceSansBold
		_119.TextScaled = true
		_119.TextXAlignment = Enum.TextXAlignment.Left
		_119.Parent = frame___________
	end

	do
		local _120 = Instance.new("TextLabel")
		_120.Position = UDim2.new(0, 52, 0, 24)
		_120.Size = UDim2.new(1, -140, 0, 18)
		_120.BackgroundTransparency = 1
		_120.Text = grouped(cost, 0, 13) .. " gold"

		local function _121()
			if Hero.record.gold >= cost then
				_120.TextColor3 = GOLD
			else
				_120.TextColor3 = DIM
			end
		end

		rivet_follow(_120, _121, rivet_shows[9])
		_120.Font = Enum.Font.SourceSans
		_120.TextScaled = true
		_120.TextXAlignment = Enum.TextXAlignment.Left
		_120.Parent = frame___________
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
			local _122 = Instance.new("UICorner")
			_122.CornerRadius = UDim.new(0, 6)
			_122.Parent = buying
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

	local function _123()
		frame____________.Visible = shop_open
	end

	rivet_follow(frame____________, _123, rivet_shows[5])

	do
		local _124 = Instance.new("UICorner")
		_124.CornerRadius = UDim.new(0, 10)
		_124.Parent = frame____________
	end

	do
		local _125 = Instance.new("UIPadding")
		_125.PaddingTop = UDim.new(0, 10)
		_125.PaddingLeft = UDim.new(0, 10)
		_125.PaddingRight = UDim.new(0, 10)
		_125.Parent = frame____________
	end

	do
		local _126 = Instance.new("TextLabel")
		_126.Size = UDim2.new(1, -40, 0, 26)
		_126.BackgroundTransparency = 1
		_126.Text = "Shop"
		_126.TextColor3 = LIGHT
		_126.Font = Enum.Font.SourceSansBold
		_126.TextScaled = true
		_126.TextXAlignment = Enum.TextXAlignment.Left
		_126.Parent = frame____________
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
			local _127 = Instance.new("UIListLayout")
			_127.Padding = UDim.new(0, 4)
			_127.Parent = scrollingframe_
		end

		do
			for _, item: number in rivet_top.shelf() do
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

	local function _128()
		frame_____________.Visible = Vitals.record.fallen
	end

	rivet_follow(frame_____________, _128, rivet_shows[12])

	do
		local _129 = Instance.new("TextLabel")
		_129.AnchorPoint = Vector2.new(0.5, 0.5)
		_129.Position = UDim2.new(0.5, 0, 0.4, 0)
		_129.Size = UDim2.new(0, 420, 0, 60)
		_129.BackgroundTransparency = 1
		_129.Text = "You have fallen"
		_129.TextColor3 = LIGHT
		_129.Font = Enum.Font.SourceSansBold
		_129.TextScaled = true
		_129.Parent = frame_____________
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
			local _130 = Instance.new("UICorner")
			_130.CornerRadius = UDim.new(0, 8)
			_130.Parent = home
		end
	end

	home.Parent = frame_____________

	home.Activated:Connect(rivet_thread("`on` at screen.rivet:583", function()
		remote_go_home:FireServer()
	end, true))

	return frame_____________
end

do
	local function _131()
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
			rivet_show_sets(nil, nil, rivet_shows[2], rivet_shows[4])
		end, true))

		input_Menus_actions.stats.Pressed:Connect(rivet_thread("`on` at screen.rivet:598", function()
			rivet_top.stats_open = not rivet_top.stats_open
			shop_open = false
			rivet_show_sets(nil, nil, rivet_shows[3], rivet_shows[5])
		end, true))

		rivet_tag_signal("Keeper", "Part", true):Connect(rivet_thread("`on` at screen.rivet:603", function(keeper)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Shop"

			local function _132()
				prompt.ObjectText = rivet_Keeper_name(keeper)
			end

			rivet_follow(prompt, _132, rivet_shows[22])
			prompt.MaxActivationDistance = 12
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			prompt.Parent = keeper

			prompt.Triggered:Connect(rivet_thread("`on` at screen.rivet:613", function()
				shop_open = true
				rivet_top.stats_open = false
				rivet_top.bag_open = true
				rivet_show_sets(nil, nil, rivet_shows[2], rivet_shows[3], rivet_shows[5])
			end, true))

			prompt.PromptHidden:Connect(rivet_thread("`on` at screen.rivet:619", function()
				shop_open = false
				rivet_show(rivet_shows[5])
			end, true))
		end, true))

		local _133 = rivet_thread("`spawned` at screen.rivet:624", function(player, character, life)
			if player ~= me then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			rivet_top.health = humanoid.Health
			rivet_top.max_health = humanoid.MaxHealth

			rivet_tie(humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:633", function(now: number)
				rivet_top.health = now
				rivet_top.max_health = humanoid.MaxHealth
			end, true)), life)

			rivet_tie(humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(rivet_thread("`on` at screen.rivet:638", function()
				rivet_top.max_health = humanoid.MaxHealth
			end, true)), life)

			life:Connect(rivet_thread("`on` at screen.rivet:642", function()
				rivet_top.health = 0
			end, true))
		end, true)

		Players_spawned(Players, _133, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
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
				local _134 = Instance.new("TextLabel")
				_134.AnchorPoint = Vector2.new(0.5, 0)
				_134.Position = UDim2.new(0.5, 0, 0, 60)
				_134.Size = UDim2.new(0, 500, 0, 30)
				_134.BackgroundTransparency = 1
				_134.AutoLocalize = false
				_134.RichText = true

				local function _135()
					_134.Text = rivet_top.note
				end

				rivet_follow(_134, _135, rivet_shows[1])
				_134.TextColor3 = LIGHT
				_134.TextStrokeTransparency = 0.3
				_134.Font = Enum.Font.SourceSansBold
				_134.TextScaled = true
				_134.Parent = screengui
			end
		end

		screengui.Parent = gui
	end

	_131()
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
		shelf = rivet_top.shelf,
		price = rivet_top.price,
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
