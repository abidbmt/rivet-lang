--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 2260 3363 2274 30 2275 31 2276 30 2278 34 2279 35 2280 34 2282 47 2283 48 2284 47 2286 102 2287 106 2288 102 2291 111 2293 112 2294 111 2296 169 2297 176 2298 177 2299 176 2300 178 2301 176 2302 179 2303 176 2304 180 2305 176 2306 169 2308 185 2309 201 2310 202 2311 201 2312 203 2313 201 2314 204 2315 201 2316 205 2317 201 2318 185 2321 210 2323 212 2324 213 2325 214 2329 218 2330 214 2332 257 2333 267 2334 268 2335 267 2336 269 2337 267 2338 270 2339 267 2340 271 2341 267 2342 272 2343 267 2344 273 2345 267 2346 274 2347 267 2348 257 2351 332 2352 333 2353 332 2354 334 2355 332 2356 335 2357 332 2358 336 2359 332 2360 257 2363 380 2364 381 2365 380 2366 382 2367 380 2368 383 2369 380 2370 384 2371 380 2372 385 2373 380 2374 386 2375 380 2376 387 2377 380 2378 257 2380 435 2381 451 2382 452 2383 451 2384 453 2385 451 2386 454 2387 451 2388 455 2389 451 2390 456 2391 451 2392 457 2393 451 2394 458 2395 451 2396 459 2397 451 2398 460 2399 451 2400 461 2401 451 2402 462 2403 451 2404 463 2405 451 2406 464 2407 451 2408 435 2411 470 2412 471 2413 470 2414 472 2415 470 2416 473 2417 470 2418 474 2419 470 2420 435 2423 491 2424 492 2425 491 2426 493 2427 491 2428 494 2429 491 2430 495 2431 491 2432 496 2433 491 2434 497 2435 491 2436 498 2437 491 2438 499 2439 491 2440 500 2441 491 2442 435 2445 537 2446 538 2447 537 2448 539 2449 537 2450 540 2451 537 2452 541 2453 537 2454 542 2455 537 2456 543 2457 537 2458 435 2461 548 2462 549 2463 548 2464 550 2465 548 2466 551 2467 548 2468 435 2471 556 2472 557 2473 556 2474 558 2475 556 2476 559 2477 556 2478 560 2479 556 2480 435 2483 566 2484 435 2486 614 2487 625 2488 626 2489 625 2490 627 2491 625 2492 628 2493 625 2494 629 2495 625 2496 630 2497 625 2498 631 2499 625 2500 632 2501 625 2502 633 2503 625 2504 614 2507 658 2508 659 2509 658 2510 660 2511 658 2512 661 2513 658 2514 662 2515 658 2516 663 2517 658 2518 614 2520 794 2521 795 2522 796 2523 795 2524 797 2525 795 2526 798 2527 795 2528 799 2529 795 2530 800 2531 795 2532 801 2533 795 2534 802 2535 795 2536 803 2537 795 2538 794 2540 808 2541 809 2542 808 2544 812 2545 813 2546 814 2547 813 2548 815 2549 813 2550 816 2551 813 2552 817 2553 813 2554 818 2555 813 2556 812 2558 822 2559 823 2560 824 2561 823 2562 825 2563 823 2564 826 2565 823 2566 827 2567 823 2568 828 2569 823 2570 822 2572 832 2573 845 2574 832 2577 853 2578 832 2581 862 2582 863 2585 866 2586 867 2587 866 2589 832 2590 871 2591 872 2594 875 2595 876 2596 877 2597 878 2600 832 2601 895 2602 896 2603 897 2606 832 2607 902 2611 903 2612 904 2613 905 2616 908 2617 909 2618 910 2619 911 2624 832 2625 918 2626 919 2627 920 2628 921 2633 926 2634 921 2636 832 2637 930 2638 931 2639 932 2640 933 2646 832 2647 941 2648 943 2651 944 2652 945 2655 948 2656 945 2658 832 2659 953 2660 954 2662 956 2663 957 2664 958 2665 959 2666 960 2668 962 2669 963 2672 966 2673 967 2677 832 2678 972 2679 973 2683 832 2684 978 2685 987 2686 988 2688 990 2689 991 2690 992 2691 993 2696 998 2697 999 2698 1000 2699 1001 2701 1004 2702 1005 2703 1006 2705 1008 2706 1009 2709 1012 2710 1013 2711 1014 2712 1015 2714 1017 2715 1018 2719 1022 2720 1018 2722 3598 2723 3599 2725 3601 2726 3602 2728 3603 2729 3604 2731 3606 2732 3607 2733 3608 2739 3601 2740 3920 2751 3921 2761 3922 2772 4264 2773 4265 2774 4266 2776 4269 2777 4270 2779 4272 2780 4273 2781 4274 2782 4275 2787 4280 2788 4281 2794 4282 2795 4284 2799 4285 2802 4288 2804 4289 2805 4288 2807 4292 2808 4293 2809 4294 2810 4293 2812 4297 2813 4298 2814 4299 2816 4301 2817 4302 2818 4303 2820 4305 2821 4306 2822 4308 2825 4309 2827 4311 2830 4314 2833 4315 2835 4317 2839 4321 2840 4323 2842 4324 2844 4325 2846 4326 2847 4327 2851 4340 2852 4341 2853 4342 2854 4343 2855 4344 2856 4345 2857 4346 2858 4347 2859 4348 2860 4349 2861 4350 2863 4352 2864 4353 2865 4354 2866 4353 2867 4355 2868 4353 2869 4356 2870 4353 2871 4357 2872 4353 2873 4358 2874 4353 2875 4359 2876 4353 2877 4360 2878 4353 2879 4361 2880 4353 2881 4362 2882 4353 2883 4352 2885 4367 2886 4368 2887 4369 2888 4368 2889 4370 2890 4368 2891 4371 2892 4368 2893 4372 2894 4368 2895 4373 2896 4368 2897 4374 2898 4368 2899 4375 2900 4368 2901 4367 2903 4379 2904 4380 2905 4381 2906 4380 2907 4382 2908 4380 2909 4383 2910 4380 2911 4384 2912 4380 2913 4385 2914 4380 2915 4379 2917 4389 2918 4390 2919 4391 2920 4390 2921 4392 2922 4390 2923 4393 2924 4390 2925 4394 2926 4390 2927 4395 2928 4390 2929 4396 2930 4390 2931 4389 2933 4400 2934 4401 2935 4402 2936 4401 2937 4403 2938 4401 2939 4404 2940 4401 2941 4405 2942 4401 2943 4400 2945 4452 2946 4453 2947 4454 2948 4457 2949 4458 2950 4459 2951 4460 2952 4461 2953 4462 2955 4464 2956 4465 2957 4464 2959 4468 2960 4469 2961 4471 2964 4472 2967 4475 2971 4472 2973 4478 2974 4479 2975 4480 2977 4482 2978 4483 2979 4484 2980 4485 2981 4486 2982 4487 2983 4488 2984 4489 2985 4490 2986 4491 2987 4483 2988 4482 2989 4493 2990 4494 2991 4495 2992 4496 2993 4497 2994 4498 2995 4499 2996 4500 2997 4493 2998 4482 2999 4502 3000 4503 3001 4504 3002 4505 3003 4506 3004 4507 3005 4508 3006 4509 3007 4502 3008 4482 3009 4511 3010 4512 3011 4513 3012 4514 3013 4515 3014 4516 3015 4517 3016 4518 3017 4519 3018 4511 3019 4482 3020 4521 3021 4482 3022 4480 3024 4526 3025 4527 3026 4528 3027 4529 3028 4530 3029 4531 3031 4534 3033 4535 3034 4536 3035 4537 3036 4538 3037 4539 3038 4540 3039 4541 3040 4534 3042 4544 3043 4545 3046 4547 3047 4548 3049 4550 3050 4551 3052 4552 3055 4555 3056 4556 3058 4557 3060 4558 3066 4559 3071 4560 3072 4561 3073 4562 3074 4563 3075 4564 3076 4556 3078 4567 3083 4571 3084 4572 3085 4574 3088 4575 3092 4580 3093 4581 3097 4585 3100 4588 3101 4589 3102 4590 3103 4591 3104 4592 3106 4595 3107 4596 3108 4597 3110 4598 3111 4599 3112 4600 3113 4601 3114 4602 3115 4603 3116 4604 3117 4605 3118 4606 3119 4607 3120 4597 3121 4610 3122 4611 3125 4614 3126 4615 3131 4621 3132 4622 3133 4623 3136 4626 3137 4627 3139 4629 3140 4630 3143 4631 3146 4632 3148 4634 3149 4635 3150 4636 3151 4637 3153 4639 3154 4640 3162 4646 3163 4647 3164 4648 3168 4652 3169 4653 3171 4655 3172 4656 3174 4657 3178 4661 3179 4662 3183 4663 3188 4666 3206 4668 3207 4669 3210 4672 3213 4673 3214 4674 3215 4675 3219 4679 3220 4680 3221 4681 3224 4684 3225 4685 3228 4688 3230 4689 3232 4690 3233 4691 3236 4679 3240 4694 3241 4695 3244 4694 3246 4699 3291 4700 3293 4702 3294 4703 3297 4704 3298 4705 3300 4706 3304 4710 3305 4711 3306 4712 3307 4713 3308 4714 3310 4715 3316 4717 3317 4718 3318 4719 3319 4720 3320 4721 3321 4722 3322 4723 3323 4724 3324 4725 3325 4728 3330 4744 3339 4745 3345 4746 3346 4747 3347 4748 3348 4749 3349 4750 3350 4751 3351 4752 3352 4753 3353 4754 3354 4755 3358 4699 3360 4759 3361 4760 3362 4761 3363 4760 3365 4764 3366 4765 3368 4766 3369 4768 3370 4769 3371 4770 3372 4771 3373 4772 3374 4773 3375 4774 3376 4775 3377 4768 3378 4766 3380 4779 3381 4780 3387 4782 3388 4783 3391 4784 3392 4785 3393 4786 3395 4787 3401 4788 3405 4792 3406 4793 3410 4794 3411 4795 3413 4797 3415 4798 3424 4802 3427 4779 3431 4805 3434 4806 3440 4807 3442 4809 3448 4810 3449 4811 3450 4813 3451 4814 3452 4815 3453 4816 3454 4817 3455 4818 3456 4819 3457 4820 3458 4821 3459 4824 3463 4805 3465 4828 3466 4829 3467 4830 3470 4831 3471 4832 3474 4835 3482 4828 3486 4840 3487 4841 3488 4842 3490 4844 3491 4845 3492 4846 3493 4847 3495 4849 3496 4850 3497 4851 3500 4854 3501 4855 3503 4856 3505 4857 3507 4859 3508 4860 3512 4864 3513 4865 3516 4868 3523 4869 3525 4871 3526 4872 3527 4873 3528 4874 3531 4877 3532 4878 3538 4882 3539 4883 3543 4957 3544 4958 3545 4959 3546 4960 3547 4961 3548 4962 3549 4963 3550 4964 3551 4965 3552 4966 3554 4968 3555 4969 3558 4971 3559 4972 3560 4973 3566 4978 3567 4979 3568 4980 3584 4984 3585 4985 3586 4986 3591 4990 3592 4991 3595 4990 3597 4994 3598 4995 3599 4994 3601 4998 3602 4999 3603 4998 3605 5003 3606 5004 3607 5005 3608 5007 3612 5008 3615 5010 3616 5011 3617 5012 3621 5016 3622 5012 3624 5019 3625 5020 3628 5021 3632 5023 3633 5024 3634 5025 3635 5027 3638 5028 3642 5032 3643 5028 3645 5035 3646 5036 3648 5038 3649 5039 3652 5040 3656 5044 3657 5040 3659 5047 3660 5048 3679 5047 3681 5051 3682 5052 3683 5054 3686 5055 3687 5056 3690 5059 3691 5060 3694 5061 3696 5063 3698 5064 3702 5067 3706 5070 3707 5071 3709 5072 3712 5075 3715 5076 3716 5077 3718 5078 3719 5079 3721 5080 3725 5084 3726 5085 3727 5086 3732 5091 3733 5092 3738 5095 3739 5097 3745 5098 3751 5099 3757 5100 3763 5101 3764 5102 3766 5104 3767 5105 3768 5106 3771 5109 3773 5111 3774 5112 3778 5117 3809 5118 3811 5119 3812 5120 3816 5124 3817 5125 3830 5126 3832 5127 3833 5128 3834 5127 3836 5132 3837 5133 3843 5134 3844 5135 3847 5137 3848 5138 3851 5139 3854 5142 3858 5146 3859 5147 3860 5148 3862 5150 3863 5151 3866 5152 3867 5153 3868 5154 3872 5158 3875 5161 3877 5163 3878 5164 3881 5167 3882 5168 3883 5169 3884 5170 3887 5173 3890 5174 3891 5175 3892 5176 3896 5180 3899 5181 3901 5183 3902 5184 3903 5185 3906 5188 3907 5189 3908 5190 3912 5194 3918 5196 3928 5197 3929 5198 3930 5199 3934 5203 3937 5207 3938 5208 3939 5209 3945 5208 3947 5212 3948 5213 3949 5214 3950 5216 3966 5217 3967 5218 3970 5221 3971 5222 3972 5223 3975 5226 3977 5228 3978 5229 3982 5233 3983 5234 3984 5235 3985 5234 3987 5239 3988 5240 3989 5241 3995 5242 3997 5244 3998 5245 4001 5248 4002 5250 4005 5251 4008 5254 4009 5255 4010 5256 4014 5260 4015 5261 4018 5264 4021 5267 4023 5269 4024 5270 4027 5273 4037 5274 4038 5275 4041 5278 4044 5281 4045 5278 4047 5284 4048 5285 4052 5286 4053 5285 4055 5287 4056 5285 4058 5288 4059 5285 4060 5289 4061 5285 4062 5290 4063 5285 4065 5291 4066 5285 4067 5292 4068 5285 4069 5293 4070 5285 4071 5284 4073 5297 4074 5298 4078 5299 4079 5298 4081 5300 4082 5298 4084 5301 4085 5298 4086 5302 4087 5298 4088 5297 4090 5306 4091 5307 4095 5309 4096 5310 4100 5313 4101 5314 4103 5316 4108 5320 4109 5321 4111 5323 4114 5327 4115 5328 4117 5330 4120 5331 4123 5332 4125 5333 4129 5337 4130 5338 4132 5340 4133 5341 4137 5345 4139 5346 4140 5347 4142 5349 4143 5350 4146 5353 4149 5354 4150 5355 4153 5358 4154 5359 4156 5360 4159 5363 4160 5364 4163 5367 4164 5368 4165 5369 4168 5372 4169 5373 4170 5374 4173 5377 4176 5380 4177 5381 4180 5384 4181 5385 4184 5388 4185 5389 4188 5392 4189 5393 4192 5396 4193 5397 4196 5400 4197 5401 4200 5404 4201 5405 4204 5408 4205 5409 4208 5413 4209 5414 4211 5416 4212 5417 4213 5418 4217 5422 4218 5423 4219 5424 4222 5427 4227 5428 4228 5429 4229 5430 4230 5431 4232 5432 4234 5433 4238 5436 4239 5437 4241 5439 4242 5440 4243 5441 4247 5445 4248 5446 4252 5450 4253 5451 4254 5452 4255 5453 4256 5454 4257 5455 4258 5456 4259 5457 4261 5460 4262 5461 4263 5462 4266 5465 4267 5466 4271 5470 4274 5471 4277 5472 4278 5473 4279 5474 4292 5475 4293 5476 4294 5477 4295 5478 4298 5481 4306 5632 4307 5633 4308 5632 4310 5642 4311 5643 4312 5644 4313 5645 4316 5646 4319 5649 4322 5646 4324 5654 4325 5655 4326 5656 4329 5655 4331 5693 4332 5694 4333 5695 4335 5697 4336 5698 4337 5699 4338 5700 4339 5701 4340 5702 4341 5703 4342 5704 4343 5705 4344 5706 4345 5698 4346 5697 4348 5710 4349 5711 4350 5710 4352 5715 4353 5716 4359 5718 4361 5720 4362 5721 4363 5722 4365 5724 4366 5725 4367 5726 4373 5730 4375 5732 4376 5733 4377 5734 4381 5738 4382 5739 4384 5741 4385 5742 4386 5743 4389 5745 4394 5750 4398 5753 4399 5754 4400 5755 4401 5754 4402 5756 4403 5754 4404 5757 4405 5754 4406 5758 4407 5754 4408 5759 4409 5754 4410 5760 4411 5754 4412 5753 4414 5764 4415 5766 4417 5768 4418 5769 4419 5770 4420 5771 4423 5775 4425 5777 4426 5778 4429 5779 4432 5780 4435 5782 4436 5783 4439 5786 4440 5787 4443 5790 4447 5793 4448 5794 4449 5795 4450 5794 4452 5798 4453 5799 4457 5800 4458 5802 4460 5803 4471 5804 4472 5805 4473 5806 4474 5807 4475 5802 4477 5810 4478 5811 4481 5814 4483 5815 4484 5816 4485 5817 4486 5818 4487 5819 4488 5820 4489 5815 4491 5823 4492 5824 4498 5799 4499 5824 4501 5830 4502 5831 4506 5832 4507 5831 4509 5833 4510 5831 4511 5834 4512 5831 4513 5835 4514 5831 4515 5830 4517 5839 4518 5840 4519 5841 4521 5842 4526 5843 4527 5844 4528 5845 4529 5846 4530 5847 4532 5849 4538 5850 4539 5852 4545 5853 4551 5855 4553 5856 4560 5852 4561 5860 4562 5861 4563 5862 4564 5863 4565 5864 4566 5865 4567 5866 4568 5860 4570 5869 4571 5870 4584 5871 4595 5872 4604 5875 4605 5876 4606 5877 4607 5878 4608 5879 4609 5880 4610 5881 4611 5875 4613 5884 4614 5885 4617 5840 4618 5885 4620 5890 4621 5891 4622 5892 4624 5893 4629 5894 4630 5895 4631 5896 4632 5897 4634 5898 4635 5899 4641 5900 4642 5902 4648 5903 4654 5904 4656 5906 4658 5907 4661 5908 4674 5909 4676 5910 4686 5911 4687 5912 4688 5907 4701 5902 4704 5891 4705 5902 4707 5919 4708 5920 4709 5921 4711 5922 4716 5923 4717 5924 4718 5925 4720 5926 4721 5927 4723 5928 4726 5929 4734 5930 4741 5931 4747 5932 4748 5928 4761 5937 4767 5938 4769 5939 4799 5942 4800 5943 4802 5944 4808 5945 4813 5946 4815 5947 4816 5948 4824 5942 4827 5937 4828 5952 4834 5954 4835 5955 4836 5956 4837 5957 4839 5958 4843 5961 4844 5958 4846 5964 4847 5967 4848 5968 4854 5969 4856 5971 4857 5972 4860 5975 4867 5976 4868 5975 4870 5977 4871 5975 4883 5980 4884 5981 4887 5984 4890 5987 4893 5988 4896 5991 4898 5993 4899 5994 4902 5995 4907 5999 4909 6001 4910 6002 4913 6003 4917 6007 4918 6008 4921 6009 4925 6013 4926 6009 4928 6016 4929 6017 4930 6018 4931 6019 4932 6020 4933 6019 4935 6024 4936 6025 4938 6026 4944 6027 4949 6028 4951 6029 4960 6030 4961 6031 4962 6032 4964 6033 4965 6034 4972 6037 4973 6038 4976 6041 4977 6038 4979 6044 4980 6045 4982 6047 4983 6048 4986 6051 4987 6048 4989 6054 4990 6055 4992 6057 4993 6058 4996 6061 5003 6058 5005 6064 5006 6065 5007 6066 5009 6067 5014 6068 5015 6069 5016 6070 5017 6071 5018 6072 5020 6073 5021 6074 5027 6075 5028 6077 5034 6078 5041 6080 5043 6081 5048 6077 5051 6065 5052 6077 5054 6088 5055 6089 5056 6091 5057 6092 5059 6093 5065 6094 5071 6095 5076 6096 5077 6097 5079 6098 5080 6099 5088 6091 5089 6099 5091 6103 5093 6104 5099 6105 5105 6107 5111 6108 5124 6109 5127 6108 5129 6112 5131 6113 5132 6112 5135 6114 5145 6115 5150 6116 5151 6117 5152 6118 5153 6119 5154 6120 5155 6121 5156 6122 5157 6112 5160 6125 5162 6126 5163 6127 5165 6128 5170 6129 5171 6130 5172 6131 5173 6132 5174 6133 5175 6134 5176 6125 5179 6137 5180 6138 5181 6139 5182 6140 5183 6141 5186 6107 5188 6144 5189 6145 5192 6146 5195 6147 5196 6148 5200 6152 5207 0", {"numbers.rivet", 0, "rules.rivet", 157, "map.rivet", 778, "state.rivet", 1062, "paths.rivet", 1402, "sight.rivet", 1671, "halls.rivet", 1757, "work.rivet", 1940, "units.rivet", 2230, "orders.rivet", 2666, "computer.rivet", 2963, "wire.rivet", 3308, "rivet/note.rivet", 3597, "step.rivet", 3611, "record.rivet", 3826, "play.rivet", 3851, "view.rivet", 4243, "look.rivet", 4329, "show.rivet", 4407, "controls.rivet", 4885, "scale.rivet", 5484, "rivet/time.rivet", 5630, "screen.rivet", 5662, "main.rivet", 6154}, debug.info(1, "l") - 17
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

local function rivet_every(seconds: number, turn: () -> (), ...): () -> ()
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`, 2)
	end

	return function()
		local start, n = os.clock(), 1

		while true do
			task.wait(start + n * seconds - os.clock())
			local ok, message = pcall(turn)

			if not ok then
				task.spawn(error, message, 0)
			end

			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end
end

local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local rivet_value_none = {}
local rivet_value_weak = {__mode = "v"}

local rivet_value_up = setmetatable({}, {__mode = "k"})

local function rivet_value_key(v: any): any
	if v == nil then
		return rivet_value_none
	end

	local kind = type(v)

	if kind == "number" and v ~= v then
		return string.pack("<d", v)
	elseif kind == "vector" and v ~= v then
		return string.pack("<ddd", v.X, v.Y, v.Z)
	end

	return v
end

local function rivet_value_find(pool: any, made: any, ...: any): any
	local n = select("#", ...)

	local row = pool

	for i = 1, n do
		local key = rivet_value_key((select(i, ...)))

		local found = row[key]

		if found == nil then
			found = if i == n then made else setmetatable({}, rivet_value_weak)

			row[key] = found

			if row ~= pool then
				rivet_value_up[found] = row
			end
		end

		row = found
	end

	return row
end

local rivet_pool_Cost = setmetatable({}, rivet_value_weak)

local function rivet_make_Cost(v1: any, v2: any, v3: any, v4: any): any
	local row = rivet_pool_Cost[v1]
	row = row and row[v2]
	row = row and row[v3]
	local made = row and row[v4]

	if made == nil then
		made = rivet_value_find(rivet_pool_Cost, {food = v1, wood = v2, gold = v3, stone = v4}, v1, v2, v3, v4)
	end

	return made
end

local rivet_pool_Dot = setmetatable({}, rivet_value_weak)

@native local function rivet_make_Dot(v1: any, v2: any, v3: any): any
	local row = rivet_pool_Dot[v1]
	row = row and row[v2]
	local made = row and row[v3]

	if made == nil then
		made = rivet_value_find(rivet_pool_Dot, {x = v1, y = v2, side = v3}, v1, v2, v3)
	end

	return made
end

local rivet_pool_Run = setmetatable({}, rivet_value_weak)

@native local function rivet_make_Run(v1: any, v2: any, v3: any, v4: any): any
	local row = rivet_pool_Run[v1]
	row = row and row[v2]
	row = row and row[v3]
	local made = row and row[v4]

	if made == nil then
		made = rivet_value_find(rivet_pool_Run, {row = v1, from = v2, count = v3, land = v4}, v1, v2, v3, v4)
	end

	return made
end

local Cost_50_0_0_0 = rivet_make_Cost(50, 0, 0, 0)
local Cost_80_0_0_0 = rivet_make_Cost(80, 0, 0, 0)
local Cost_35_25_0_0 = rivet_make_Cost(35, 25, 0, 0)
local Cost_60_0_20_0 = rivet_make_Cost(60, 0, 20, 0)
local Cost_0_25_45_0 = rivet_make_Cost(0, 25, 45, 0)
local Cost_60_0_75_0 = rivet_make_Cost(60, 0, 75, 0)
local Cost_0_160_75_0 = rivet_make_Cost(0, 160, 75, 0)
local Cost_0_275_0_100 = rivet_make_Cost(0, 275, 0, 100)
local Cost_0_25_0_0 = rivet_make_Cost(0, 25, 0, 0)
local Cost_0_100_0_0 = rivet_make_Cost(0, 100, 0, 0)
local Cost_0_60_0_0 = rivet_make_Cost(0, 60, 0, 0)
local Cost_0_175_0_0 = rivet_make_Cost(0, 175, 0, 0)
local Cost_0_200_0_0 = rivet_make_Cost(0, 200, 0, 0)
local Cost_0_150_0_0 = rivet_make_Cost(0, 150, 0, 0)
local Cost_0_25_0_125 = rivet_make_Cost(0, 25, 0, 125)
local Cost_0_0_0_5 = rivet_make_Cost(0, 0, 0, 5)
local Cost_100_50_0_0 = rivet_make_Cost(100, 50, 0, 0)
local Cost_75_75_0_0 = rivet_make_Cost(75, 75, 0, 0)
local Cost_100_0_50_0 = rivet_make_Cost(100, 0, 50, 0)
local Cost_100_0_0_0 = rivet_make_Cost(100, 0, 0, 0)
local Cost_200_0_120_0 = rivet_make_Cost(200, 0, 120, 0)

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

local Flying = rivet_entity("Flying", {"part", "from", "to", "started", "lasts"})
local Flying_part, Flying_from, Flying_to, Flying_started, Flying_lasts = Flying.part, Flying.from, Flying.to, Flying.started, Flying.lasts

local function rivet_add_Flying(v1, v2, v3, v4, v5)
	local free = Flying[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Flying[1] + 1
		Flying[1] = s
	end

	Flying[2] += 1
	local n = (Flying[4][s] or 0) + 1
	Flying[4][s] = n
	local h = s + n * 16777216
	Flying[5][s] = h
	Flying_part[s] = v1
	Flying_from[s] = v2
	Flying_to[s] = v3
	Flying_started[s] = v4
	Flying_lasts[s] = v5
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

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- lobby
	rivet_set(), -- outcome
	rivet_set(), -- focus_x
	rivet_set(), -- focus_z
	rivet_set(), -- height
	rivet_set(), -- shown
	rivet_set(), -- known
	false,
	rivet_set(), -- selected
	rivet_set(), -- picked_building
	rivet_set(), -- page
	rivet_set(), -- hint
	rivet_set(), -- drag_from
	rivet_set(), -- drag_to
	rivet_set(), -- runs
	rivet_set(), -- dots
	rivet_set(), -- Commander.food
	rivet_set(), -- Commander.gold
	rivet_set(), -- Commander.learned
	rivet_set(), -- Commander.out
	rivet_set(), -- Commander.stone
	rivet_set(), -- Commander.wood
	false,
	false,
	rivet_set(), -- Seat.computer
	rivet_set(), -- Seat.team
	rivet_set(), -- Lobby.phase
	rivet_set(), -- Lobby.seats
	rivet_set(), -- the entries of every Set[Tech]
}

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

local Order_Stop = table.freeze({"Stop"})
local Phase_Lobby = table.freeze({"Lobby"})
local Phase_Playing = table.freeze({"Playing"})
local Phase_Over = table.freeze({"Over"})
local Act_Charge = table.freeze({"Charge"})
local Act_Stop = table.freeze({"Stop"})
local Act_Cancel = table.freeze({"Cancel"})
local Act_Resign = table.freeze({"Resign"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_set_ready = rivet_remotes:WaitForChild("set_ready")
local remote_set_team = rivet_remotes:WaitForChild("set_team")
local remote_add_computer = rivet_remotes:WaitForChild("add_computer")
local remote_remove_computer = rivet_remotes:WaitForChild("remove_computer")
local remote_command = rivet_remotes:WaitForChild("command")
local remote_place = rivet_remotes:WaitForChild("place")
local remote_train = rivet_remotes:WaitForChild("train")
local remote_learn = rivet_remotes:WaitForChild("learn")
local remote_cancel = rivet_remotes:WaitForChild("cancel")
local remote_rally = rivet_remotes:WaitForChild("rally")
local remote_resign = rivet_remotes:WaitForChild("resign")
local remote_begin_match = rivet_remotes:WaitForChild("begin_match")
local remote_look_home = rivet_remotes:WaitForChild("look_home")
local remote_see_units = rivet_remotes:WaitForChild("see_units")
local remote_see_buildings = rivet_remotes:WaitForChild("see_buildings")
local remote_see_shots = rivet_remotes:WaitForChild("see_shots")
local remote_see_cleared = rivet_remotes:WaitForChild("see_cleared")
local remote_synced_lobby = rivet_remotes:WaitForChild("synced_lobby")
local remote_synced_battle = rivet_remotes:WaitForChild("synced_battle")
local remote_synced_outcome = rivet_remotes:WaitForChild("synced_outcome")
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

	local cases_Order = {Move = 0, Charge = 1, Strike = 2, Raze = 3, Gather = 4, Build = 5, Stop = 6}
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_pack.set_team(a1, a2)
		local at = 0
		at = int(at, a1)
		at = int(at, a2)
		return taken(at)
	end

	function rivet_pack.remove_computer(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	@native function rivet_pack.command(a1, a2)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 16 > room then
			grow(at + 8 + n4 * 16)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3)
		end

		if at + 33 > room then
			grow(at + 33)
		end

		local c5 = a2[1]
		buffer.writeu8(out, at, cases_Order[c5])
		at += 1

		if c5 == "Move" then
			at = int(at, a2[2])
			at = int(at, a2[3])
		elseif c5 == "Charge" then
			at = int(at, a2[2])
			at = int(at, a2[3])
		elseif c5 == "Strike" then
			at = int(at, a2[2])
		elseif c5 == "Raze" then
			at = int(at, a2[2])
		elseif c5 == "Gather" then
			at = int(at, a2[2])
		elseif c5 == "Build" then
			at = int(at, a2[2])
		end

		return taken(at)
	end

	@native function rivet_pack.place(a1, a2, a3, a4)
		local at = 0
		buffer.writeu8(out, at, a1)
		at += 1
		at = int(at, a2)
		at = int(at, a3)
		local l1 = a4
		local n4 = #l1

		if at + 8 + n4 * 16 > room then
			grow(at + 8 + n4 * 16)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3)
		end

		return taken(at)
	end

	function rivet_pack.train(a1, a2)
		local at = 0
		at = int(at, a1)
		buffer.writeu8(out, at, a2)
		at += 1
		return taken(at)
	end

	function rivet_pack.learn(a1, a2)
		local at = 0
		at = int(at, a1)
		buffer.writeu8(out, at, a2)
		at += 1
		return taken(at)
	end

	function rivet_pack.cancel(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.rally(a1, a2, a3)
		local at = 0
		at = int(at, a1)
		at = int(at, a2)
		at = int(at, a3)
		return taken(at)
	end

	function rivet_unpack.begin_match(b, x)
		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)
		local a2
		a2, at = readint(b, at, len)
		return a1, a2
	end

	@native function rivet_unpack.see_units(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3
			v3, at = readint(b, at, len)
			a1[i2] = v3
		end

		local n4
		n4, at = readuint(b, at, len)
		local a2 = table.create(n4)

		for i5 = 1, n4 do
			local v6

			do
				local v7 = buffer.readu8(b, at)
				local v8 = buffer.readu8(b, at + 1)
				local v9

				do
					at += 2
					local v10
					v10, at = readint(b, at, len)
					local v11 = buffer.readu16(b, at)
					local v12 = buffer.readu16(b, at + 2)
					local v13 = buffer.readu8(b, at + 4)
					local v14 = buffer.readu8(b, at + 5)
					local v15 = buffer.readu8(b, at + 6)
					v9 = {id = v10, x = v11, z = v12, face = v13, health = v14, act = v15}
				end

				v6 = {kind = v7, side = v8, move = v9}
			end

			a2[i5] = v6
			at += 7
		end

		local n16
		n16, at = readuint(b, at, len)
		local a3 = table.create(n16)

		for i17 = 1, n16 do
			local v18

			do
				local v19
				v19, at = readint(b, at, len)
				local v20 = buffer.readu16(b, at)
				local v21 = buffer.readu16(b, at + 2)
				local v22 = buffer.readu8(b, at + 4)
				local v23 = buffer.readu8(b, at + 5)
				local v24 = buffer.readu8(b, at + 6)
				v18 = {id = v19, x = v20, z = v21, face = v22, health = v23, act = v24}
			end

			a3[i17] = v18
			at += 7
		end

		return a1, a2, a3
	end

	@native function rivet_unpack.see_buildings(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3
			v3, at = readint(b, at, len)
			a1[i2] = v3
		end

		local n4
		n4, at = readuint(b, at, len)
		local a2 = table.create(n4)

		for i5 = 1, n4 do
			local v6

			do
				local v7
				v7, at = readint(b, at, len)
				local v8 = buffer.readu8(b, at)
				local v9 = buffer.readu8(b, at + 1)
				local v10 = buffer.readu8(b, at + 2)
				local v11 = buffer.readu8(b, at + 3)
				local v12 = buffer.readu8(b, at + 4)
				at += 5
				local v13
				v13, at = readint(b, at, len)
				local v14 = buffer.readu8(b, at) == 1
				at += 1
				local n16
				n16, at = readuint(b, at, len)
				local v15 = table.create(n16)

				for i17 = 1, n16 do
					local c19 = buffer.readu8(b, at)
					at += 1
					local v18

					if c19 == 0 then
						local v20 = buffer.readu8(b, at)
						v18 = {"Train", v20}
						at += 1
					else
						local v21 = buffer.readu8(b, at)
						v18 = {"Learn", v21}
						at += 1
					end

					v15[i17] = v18
				end

				v6 = {number = v7, kind = v8, side = v9, cx = v10, cz = v11, health = v12, progress = v13, done = v14, jobs = v15}
			end

			a2[i5] = v6
		end

		return a1, a2
	end

	@native function rivet_unpack.see_shots(b, x)
		local len, at = buffer.len(b), 0
		local n1 = len // 9
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3

			do
				local v4 = buffer.readu16(b, at)
				local v5 = buffer.readu16(b, at + 2)
				local v6 = buffer.readu16(b, at + 4)
				local v7 = buffer.readu16(b, at + 6)
				local v8 = buffer.readu8(b, at + 8)
				v3 = {from_x = v4, from_z = v5, to_x = v6, to_z = v7, steps = v8}
			end

			a1[i2] = v3
			at += 9
		end

		return a1
	end

	@native function rivet_unpack.see_cleared(b, x)
		local len, at = buffer.len(b), 0
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local v3
			v3, at = readint(b, at, len)
			a1[i2] = v3
		end

		return a1
	end

	@native function rivet_unpack.synced_lobby(b, x)
		local len, at = buffer.len(b), 0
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
					local v7
					v7, at = readint(b, at, len)
					local v8
					v8, at = readint(b, at, len)
					local v9 = buffer.readu8(b, at) == 1
					local v10 = buffer.readu8(b, at + 1) == 1
					v4 = {name = v5, user = v7, team = v8, computer = v9, ready = v10}
				end

				v1[i3] = v4
				at += 2
			end

			local c12 = buffer.readu8(b, at)
			at += 1
			local v11

			if c12 == 0 then
				v11 = Phase_Lobby
			elseif c12 == 1 then
				local v13 = buffer.readf64(b, at)
				v11 = {"Starting", v13}
				at += 8
			elseif c12 == 2 then
				v11 = Phase_Playing
			else
				v11 = Phase_Over
			end

			local v14 = buffer.readu8(b, at)
			a1 = {seats = v1, phase = v11, seed = v14}
		end

		return a1
	end

	@native function rivet_unpack.synced_battle(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local v1
			v1, at = readint(b, at, len)
			local n3
			n3, at = readuint(b, at, len)
			local v2 = table.create(n3)

			for i4 = 1, n3 do
				local v5

				do
					local n7
					n7, at = readuint(b, at, len)
					local v6 = buffer.readstring(b, at, n7)
					at += n7
					local v8
					v8, at = readint(b, at, len)
					local v9
					v9, at = readint(b, at, len)
					local v10 = buffer.readu8(b, at) == 1
					local v11 = buffer.readu8(b, at + 1) == 1
					v5 = {name = v6, user = v8, team = v9, computer = v10, ready = v11}
				end

				v2[i4] = v5
				at += 2
			end

			local v12
			v12, at = readint(b, at, len)
			a1 = {seed = v1, seats = v2, tick = v12}
		end

		return a1
	end

	@native function rivet_unpack.synced_outcome(b, x)
		local len, at = buffer.len(b), 0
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
					local v7
					v7, at = readint(b, at, len)
					local v8 = buffer.readu8(b, at) == 1
					at += 1
					local v9
					v9, at = readint(b, at, len)
					local v10
					v10, at = readint(b, at, len)
					local v11
					v11, at = readint(b, at, len)
					local v12
					v12, at = readint(b, at, len)
					local v13
					v13, at = readint(b, at, len)
					local v14
					v14, at = readint(b, at, len)
					v4 = {name = v5, team = v7, won = v8, made = v9, lost = v10, kills = v11, razed = v12, gathered = v13, built = v14}
				end

				v1[i3] = v4
			end

			local v15
			v15, at = readint(b, at, len)
			local v16
			v16, at = readint(b, at, len)
			a1 = {standings = v1, check = v15, steps = v16}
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

local input_Look, input_Look_actions = rivet_input("Look", {
	{ "pan", "Direction2D", { { Up = Enum.KeyCode.Up, Left = Enum.KeyCode.Left, Down = Enum.KeyCode.Down, Right = Enum.KeyCode.Right }, { KeyCode = Enum.KeyCode.Thumbstick1 } }, nil },
	{ "zoom", "Direction1D", { { Down = Enum.KeyCode.Minus, Up = Enum.KeyCode.Equals }, { Down = Enum.KeyCode.ButtonL2, Up = Enum.KeyCode.ButtonR2 } }, nil },
})

local input_Point, input_Point_actions = rivet_input("Point", {
	{ "pick", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonA } }, nil },
	{ "order", "Bool", { { KeyCode = Enum.KeyCode.MouseRightButton }, { KeyCode = Enum.KeyCode.ButtonB } }, nil },
})

local input_Point_aims = rivet_aims(input_Point, input_Point_actions, {
	{ "pick", "Select" },
	{ "order", "Order" },
})

local input_Keys, input_Keys_actions = rivet_input("Keys", {
	{ "slot1", "Bool", { { KeyCode = Enum.KeyCode.Q }, { KeyCode = Enum.KeyCode.ButtonX } }, nil },
	{ "slot2", "Bool", { { KeyCode = Enum.KeyCode.W }, { KeyCode = Enum.KeyCode.ButtonY } }, nil },
	{ "slot3", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonL1 } }, nil },
	{ "slot4", "Bool", { { KeyCode = Enum.KeyCode.R }, { KeyCode = Enum.KeyCode.ButtonR1 } }, nil },
	{ "slot5", "Bool", { { KeyCode = Enum.KeyCode.A }, { KeyCode = Enum.KeyCode.DPadUp } }, nil },
	{ "slot6", "Bool", { { KeyCode = Enum.KeyCode.S }, { KeyCode = Enum.KeyCode.DPadRight } }, nil },
	{ "slot7", "Bool", { { KeyCode = Enum.KeyCode.D }, { KeyCode = Enum.KeyCode.DPadDown } }, nil },
	{ "slot8", "Bool", { { KeyCode = Enum.KeyCode.F }, { KeyCode = Enum.KeyCode.DPadLeft } }, nil },
	{ "idle", "Bool", { { KeyCode = Enum.KeyCode.Period }, { KeyCode = Enum.KeyCode.ButtonL3 } }, "Idle worker" },
	{ "army", "Bool", { { KeyCode = Enum.KeyCode.Comma }, { KeyCode = Enum.KeyCode.ButtonR3 } }, "Army" },
	{ "adding", "Bool", { { KeyCode = Enum.KeyCode.LeftShift }, { KeyCode = Enum.KeyCode.ButtonSelect } }, "Add" },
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

local Commander = rivet_mine("Commander", function()
	return {side = 0, food = 0, wood = 0, gold = 0, stone = 0, pop = 0, room = 0, learned = {}, out = false}
end, {
	{"side", "int", nil},
	{"food", "int", nil},
	{"wood", "int", nil},
	{"gold", "int", nil},
	{"stone", "int", nil},
	{"pop", "int", nil},
	{"room", "int", nil},
	{"learned", {key = {cases = {"Tools", "Baskets", "Forging", "IronCasting", "Fletching", "Bodkin", "Scale", "ChainMail"}}, set = true}, nil},
	{"out", "bool", nil},
}, rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[21], rivet_shows[22], rivet_shows[23], rivet_shows[30])

@native local function cell_x(cell: number)
	return cell % 128
end

@native local function cell_z(cell: number)
	return cell // 128
end

@native local function on_map(cx: number, cz: number)
	return cx >= 0 and cz >= 0 and cx < 128 and cz < 128
end

local function Dice_seeded(seed: number)
	return {state = seed % 2147483646 + 1}
end

@native local function Dice_roll(self: {any}, low: number, high: number)
	local self_state: number = self.state * 48271 % 2147483647
	self.state = self_state
	return low + self_state % rivet_nonzero(high - low + 1, "%")
end

@native function rivet_top.Res_name(self: number)
	if self == 0 then
		return "food"
	elseif self == 1 then
		return "wood"
	elseif self == 2 then
		return "gold"
	else
		return "stone"
	end
end

@native function rivet_top.Cost_of(self: {any}, res: number)
	if res == 0 then
		return self.food
	elseif res == 1 then
		return self.wood
	elseif res == 2 then
		return self.gold
	else
		return self.stone
	end
end

@native local function Cost_text(self: {any})
	local parts: {any} = {}

	for res: number = 0, 3 do
		if rivet_top.Cost_of(self, res) > 0 then
			table.insert(parts, `{rivet_top.Cost_of(self, res)} {rivet_top.Res_name(res)}`)
		end
	end

	return table.concat(parts, ", ")
end

@native local function Kind_name(self: number)
	if self == 0 then
		return "Worker"
	elseif self == 1 then
		return "Scout"
	elseif self == 2 then
		return "Spearman"
	elseif self == 3 then
		return "Swordsman"
	elseif self == 4 then
		return "Archer"
	elseif self == 5 then
		return "Knight"
	else
		return "Ram"
	end
end

@native local function Kind_sight(self: number)
	if self == 1 then
		return 8
	elseif self == 4 then
		return 6
	elseif self == 6 then
		return 3
	else
		return 4
	end
end

@native local function Kind_cost(self: number)
	if self == 0 then
		return Cost_50_0_0_0
	elseif self == 1 then
		return Cost_80_0_0_0
	elseif self == 2 then
		return Cost_35_25_0_0
	elseif self == 3 then
		return Cost_60_0_20_0
	elseif self == 4 then
		return Cost_0_25_45_0
	elseif self == 5 then
		return Cost_60_0_75_0
	else
		return Cost_0_160_75_0
	end
end

local function Build_name(self: number)
	if self == 0 then
		return "Town Center"
	elseif self == 1 then
		return "House"
	elseif self == 2 then
		return "Lumber Camp"
	elseif self == 3 then
		return "Mining Camp"
	elseif self == 4 then
		return "Mill"
	elseif self == 5 then
		return "Farm"
	elseif self == 6 then
		return "Barracks"
	elseif self == 7 then
		return "Archery Range"
	elseif self == 8 then
		return "Stable"
	elseif self == 9 then
		return "Siege Workshop"
	elseif self == 10 then
		return "Blacksmith"
	elseif self == 11 then
		return "Tower"
	else
		return "Wall"
	end
end

@native local function Build_size(self: number)
	if self == 0 then
		return 4
	elseif self == 1 or self == 2 or self == 3 or self == 4 then
		return 2
	elseif self == 5 or self == 6 or self == 7 or self == 8 or self == 9 or self == 10 then
		return 3
	else
		return 1
	end
end

local function Build_cost(self: number)
	if self == 0 then
		return Cost_0_275_0_100
	elseif self == 1 then
		return Cost_0_25_0_0
	elseif self == 2 or self == 3 or self == 4 then
		return Cost_0_100_0_0
	elseif self == 5 then
		return Cost_0_60_0_0
	elseif self == 6 or self == 7 or self == 8 then
		return Cost_0_175_0_0
	elseif self == 9 then
		return Cost_0_200_0_0
	elseif self == 10 then
		return Cost_0_150_0_0
	elseif self == 11 then
		return Cost_0_25_0_125
	else
		return Cost_0_0_0_5
	end
end

@native function rivet_top.Build_trains(self: number)
	if self == 0 then
		return {0}
	elseif self == 6 then
		return {2, 3}
	elseif self == 7 then
		return {4}
	elseif self == 8 then
		return {1, 5}
	elseif self == 9 then
		return {6}
	else
		return {}
	end
end

@native function rivet_top.Build_researches(self: number)
	if self == 0 then
		return {0, 1}
	elseif self == 10 then
		return {2, 3, 4, 5, 6, 7}
	else
		return {}
	end
end

@native function rivet_top.Build_sight(self: number)
	if self == 0 then
		return 8
	elseif self == 11 then
		return 9
	elseif self == 12 or self == 5 then
		return 2
	else
		return 4
	end
end

@native function rivet_top.Build_blocks(self: number)
	return self ~= 5
end

function rivet_top.Tech_name(self: number)
	if self == 0 then
		return "Tools"
	elseif self == 1 then
		return "Baskets"
	elseif self == 2 then
		return "Forging"
	elseif self == 3 then
		return "Iron Casting"
	elseif self == 4 then
		return "Fletching"
	elseif self == 5 then
		return "Bodkin Arrows"
	elseif self == 6 then
		return "Scale Armor"
	else
		return "Chain Mail"
	end
end

@native local function Tech_cost(self: number)
	if self == 0 then
		return Cost_100_50_0_0
	elseif self == 1 then
		return Cost_75_75_0_0
	elseif self == 2 or self == 4 then
		return Cost_100_0_50_0
	elseif self == 6 then
		return Cost_100_0_0_0
	else
		return Cost_200_0_120_0
	end
end

function rivet_top.slot(place__: number)
	if place__ == 1 then
		return 108, 64
	elseif place__ == 2 then
		return 95, 95
	elseif place__ == 3 then
		return 64, 108
	elseif place__ == 4 then
		return 33, 95
	elseif place__ == 5 then
		return 20, 64
	elseif place__ == 6 then
		return 33, 33
	elseif place__ == 7 then
		return 64, 20
	else
		return 95, 33
	end
end

@native local function start_of(side: number, sides: number)
	return rivet_top.slot(1 + (side - 1) * 8 // math.max(sides, 1))
end

@native function rivet_top.res_of(land: number)
	if land == 2 then
		return 1
	elseif land == 3 then
		return 2
	elseif land == 4 then
		return 3
	elseif land == 5 then
		return 0
	else
		return nil
	end
end

function rivet_top.amount_of(land: number)
	if land == 2 then
		return 100
	elseif land == 3 then
		return 800
	elseif land == 4 then
		return 350
	elseif land == 5 then
		return 125
	else
		return 0
	end
end

@native local function Ground_land_at(self: {any}, cell: number)
	return buffer.readu8(self.land, cell)
end

function rivet_top.Ground_building_at(self: {any}, cell: number)
	return buffer.readu16(self.built, cell * 2)
end

@native function rivet_top.Ground_free(self: {any}, cx: number, cz: number)
	if not on_map(cx, cz) then
		return false
	end

	local cell: number = cz * 128 + cx
	return Ground_land_at(self, cell) == 0 and rivet_top.Ground_building_at(self, cell) == 0
end

@native local function Ground_set(self: {any}, cx: number, cz: number, land: number)
	if not on_map(cx, cz) then
		return
	end

	local cell: number = cz * 128 + cx
	buffer.writeu8(self.land, cell, land)
	buffer.writeu16(self.left, cell * 2, rivet_top.amount_of(land))
	buffer.writeu8(self.walk, cell, if land == 0 and rivet_top.Ground_building_at(self, cell) == 0 then 1 else 0)
end

@native function rivet_top.Ground_bare(self: {any}, cell: number)
	buffer.writeu8(self.land, cell, 0)
	buffer.writeu16(self.left, cell * 2, 0)
	buffer.writeu8(self.walk, cell, if rivet_top.Ground_building_at(self, cell) == 0 then 1 else 0)
end

@native function rivet_top.Ground_mark(self: {any}, cx: number, cz: number, size: number, building: number, blocks: boolean)
	local self_built: buffer = self.built
	local self_walk: buffer = self.walk

	for z = cz, cz + size - 1 do
		for x = cx, cx + size - 1 do
			if not on_map(x, z) then
				continue
			end

			local cell: number = z * 128 + x
			buffer.writeu16(self_built, cell * 2, building)
			local open: boolean = Ground_land_at(self, cell) == 0 and (building == 0 or not blocks)
			buffer.writeu8(self_walk, cell, if open then 1 else 0)
		end
	end
end

@native local function Ground_fits(self: {any}, cx: number, cz: number, size: number)
	for z = cz, cz + size - 1 do
		for x = cx, cx + size - 1 do
			if not rivet_top.Ground_free(self, x, z) then
				return false
			end
		end
	end

	return true
end

@native function rivet_top.Ground_circle(self: {any}, cx: number, cz: number, radius: number, land: number)
	for z = cz - radius, cz + radius do
		for x = cx - radius, cx + radius do
			if (x - cx) * (x - cx) + (z - cz) * (z - cz) <= radius * radius then
				Ground_set(self, x, z, land)
			end
		end
	end
end

@native function rivet_top.Ground_from_starts(self: {any}, cx: number, cz: number)
	local nearest: number = 65536
	local self_sides: number = self.sides

	for side = 1, self_sides do
		local sx: number, sz: number = start_of(side, self_sides)
		nearest = math.min(nearest, (cx - sx) * (cx - sx) + (cz - sz) * (cz - sz))
	end

	return nearest
end

@native function rivet_top.Ground_scatter(self: {any}, dice: {any}, count_: number, land: number, low: number, high: number, room: number)
	local made: number = 0
	local tries: number = 0

	while made < count_ and tries < count_ * 20 do
		tries += 1
		local cx: number = Dice_roll(dice, 8, 119)
		local cz: number = Dice_roll(dice, 8, 119)
		local radius: number = Dice_roll(dice, low, high)

		if rivet_top.Ground_from_starts(self, cx, cz) < (room + radius) * (room + radius) then
			continue
		end

		rivet_top.Ground_circle(self, cx, cz, radius, land)
		made += 1
	end
end

@native local function Ground_row(self: {any}, cx: number, cz: number, count_: number, land: number)
	for i = 0, count_ - 1 do
		Ground_set(self, cx + i, cz, land)
	end
end

@native local function Ground_make(seed: number, sides: number)
	local ground: {any} = {seed = seed, sides = sides, land = buffer.create(16384), left = buffer.create(32768), built = buffer.create(32768), walk = buffer.create(16384)}
	buffer.fill(ground.walk, 0, 1)
	local dice: {any} = Dice_seeded(seed)

	for z = 0, 127 do
		for x = 0, 127 do
			if x < 2 or z < 2 or x >= 126 or z >= 126 then
				Ground_set(ground, x, z, 2)
			end
		end
	end

	rivet_top.Ground_scatter(ground, dice, 3, 1, 4, 7, 16)
	rivet_top.Ground_scatter(ground, dice, 26, 2, 2, 5, 12)
	rivet_top.Ground_scatter(ground, dice, 4, 3, 1, 1, 18)
	rivet_top.Ground_scatter(ground, dice, 3, 4, 1, 1, 18)

	for side = 1, sides do
		local sx: number, sz: number = start_of(side, sides)
		rivet_top.Ground_circle(ground, sx, sz, 10, 0)

		for z = sz - 3, sz + 3 do
			Ground_row(ground, sx + 7, z, 3, 2)
		end

		Ground_row(ground, sx - 7, sz - 7, 3, 3)
		Ground_row(ground, sx - 7, sz - 6, 2, 3)
		Ground_row(ground, sx + 5, sz + 7, 2, 4)
		Ground_row(ground, sx + 5, sz + 8, 2, 4)

		for z = sz + 2, sz + 6 do
			Ground_set(ground, sx - 8, z, 5)
		end
	end

	return ground
end

rivet_top.note = ""
rivet_top.notes = 0

local function tell(text: string)
	rivet_top.note = text
	rivet_show(rivet_shows[1])
	rivet_top.notes += 1
	local this_note: number = rivet_top.notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if rivet_top.notes == this_note then
			rivet_top.note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
local lobby: {any} = {seats = {}, phase = Phase_Lobby, seed = 0}

local function synced_lobby(value: {any})
	lobby = value
	rivet_show(rivet_shows[2])
end

remote_synced_lobby.OnClientEvent:Connect(rivet_thread("remote `synced_lobby`", function(...)
	synced_lobby(rivet_unpack.synced_lobby(...))
end, true))

rivet_top.battle = {seed = 0, seats = {}, tick = 0}

local function synced_battle(value: {any})
	rivet_top.battle = value
end

remote_synced_battle.OnClientEvent:Connect(rivet_thread("remote `synced_battle`", function(...)
	synced_battle(rivet_unpack.synced_battle(...))
end, true))

local outcome: {any} = {standings = {}, check = 0, steps = 0}

local function synced_outcome(value: {any})
	outcome = value
	rivet_show(rivet_shows[3])
end

remote_synced_outcome.OnClientEvent:Connect(rivet_thread("remote `synced_outcome`", function(...)
	synced_outcome(rivet_unpack.synced_outcome(...))
end, true))

rivet_top.focus_x = 256
rivet_top.focus_z = 256
local height: number = 70

function rivet_top.home()
	local mine_: number = Commander.record.side

	if mine_ >= 1 then
		local cx: number, cz: number = start_of(mine_, math.max(#rivet_top.battle.seats, 1))
		rivet_top.focus_x = cx * 4
		rivet_top.focus_z = cz * 4
		rivet_show_sets(nil, nil, rivet_shows[4], rivet_shows[5])
	end
end

local function ground_at(x: number, y: number)
	local camera = workspace.CurrentCamera

	if camera == nil then
		return nil
	end

	local ray: Ray = camera:ViewportPointToRay(x, y)
	local ray_Direction: vector = ray.Direction
	local ray_Direction_Y: number = ray_Direction.Y

	if ray_Direction_Y >= 0 then
		return nil
	end

	local ray_Origin: vector = ray.Origin
	local t: number = -ray_Origin.Y / ray_Direction_Y
	return ray_Origin + ray_Direction * t
end

function rivet_top.mouse_on_ground()
	local at: Vector2 = UserInputService:GetMouseLocation()
	return ground_at(at.X, at.Y)
end

do
	local camera = workspace.CurrentCamera or error("`workspace.CurrentCamera` is nil")
	camera.CameraType = Enum.CameraType.Scriptable

	RunService.RenderStepped:Connect(rivet_thread("`on` at view.rivet:58", @native function(dt: number)
		local size: Vector2 = camera.ViewportSize
		local pan: Vector2 = input_Look_actions.pan:GetState()

		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			local mouse: Vector2 = UserInputService:GetMouseLocation()
			local mouse_X: number = mouse.X

			if mouse_X <= 12 then
				pan = pan + Vector2.new(-1, 0)
			elseif mouse_X >= size.X - 12 then
				pan = pan + Vector2.new(1, 0)
			end

			local mouse_Y: number = mouse.Y

			if mouse_Y <= 12 then
				pan = pan + Vector2.new(0, 1)
			elseif mouse_Y >= size.Y - 12 then
				pan = pan + Vector2.new(0, -1)
			end
		end

		local speed: number = 80 * height / 70 * dt
		rivet_top.focus_x = math.clamp(rivet_top.focus_x + pan.X * speed, 0, 512)
		rivet_show(rivet_shows[4])
		rivet_top.focus_z = math.clamp(rivet_top.focus_z - pan.Y * speed, 0, 512)
		rivet_show(rivet_shows[5])
		height = math.clamp(height - input_Look_actions.zoom:GetState() * 90 * dt, 30, 160)
		rivet_show(rivet_shows[6])
		local focus: vector = Vector3.new(rivet_top.focus_x, 0, rivet_top.focus_z)
		camera.CFrame = CFrame.lookAt(focus + Vector3.new(0, height, height * 0.65), focus)
	end, true))
end

rivet_top.GRASS_COLOR = Color3.fromRGB(110, 150, 70)
rivet_top.TREE_COLOR = Color3.fromRGB(40, 95, 45)
rivet_top.WATER_COLOR = Color3.fromRGB(60, 110, 170)
rivet_top.GOLD_COLOR = Color3.fromRGB(230, 190, 60)
rivet_top.STONE_COLOR = Color3.fromRGB(150, 150, 145)
rivet_top.BERRY_COLOR = Color3.fromRGB(170, 50, 90)
rivet_top.FOG_COLOR = Color3.fromRGB(10, 12, 16)
local PANEL_COLOR: Color3 = Color3.fromRGB(30, 28, 24)
local TEXT_COLOR: Color3 = Color3.fromRGB(240, 232, 210)
local GOOD: Color3 = Color3.fromRGB(90, 200, 90)
rivet_top.BAD = Color3.fromRGB(220, 70, 60)

@native function rivet_top.side_color(side: number)
	if side == 1 then
		return Color3.fromRGB(60, 110, 230)
	elseif side == 2 then
		return Color3.fromRGB(220, 50, 50)
	elseif side == 3 then
		return Color3.fromRGB(60, 180, 70)
	elseif side == 4 then
		return Color3.fromRGB(230, 210, 50)
	elseif side == 5 then
		return Color3.fromRGB(40, 200, 210)
	elseif side == 6 then
		return Color3.fromRGB(170, 70, 200)
	elseif side == 7 then
		return Color3.fromRGB(150, 150, 150)
	elseif side == 8 then
		return Color3.fromRGB(240, 140, 40)
	else
		return Color3.fromRGB(255, 255, 255)
	end
end

@native function rivet_top.unit_size(kind: number)
	if kind == 0 then
		return Vector3.new(1.2, 2.2, 1.2)
	elseif kind == 1 then
		return Vector3.new(1.6, 2.6, 2.6)
	elseif kind == 2 then
		return Vector3.new(1.4, 3.2, 1.4)
	elseif kind == 3 then
		return Vector3.new(1.6, 3, 1.6)
	elseif kind == 4 then
		return Vector3.new(1.3, 2.8, 1.3)
	elseif kind == 5 then
		return Vector3.new(2, 3.6, 3)
	else
		return Vector3.new(3, 2.4, 4.2)
	end
end

@native function rivet_top.unit_material(kind: number)
	if kind == 0 then
		return Enum.Material.SmoothPlastic
	elseif kind == 1 or kind == 5 then
		return Enum.Material.Fabric
	elseif kind == 2 or kind == 3 then
		return Enum.Material.Metal
	elseif kind == 4 then
		return Enum.Material.Wood
	else
		return Enum.Material.WoodPlanks
	end
end

function rivet_top.building_height(kind: number)
	if kind == 0 then
		return 9
	elseif kind == 11 then
		return 12
	elseif kind == 12 then
		return 5
	elseif kind == 5 then
		return 0.4
	elseif kind == 1 then
		return 4
	else
		return 6
	end
end

function rivet_top.building_material(kind: number)
	if kind == 5 then
		return Enum.Material.Grass
	elseif kind == 12 or kind == 11 then
		return Enum.Material.Cobblestone
	elseif kind == 0 then
		return Enum.Material.Brick
	else
		return Enum.Material.WoodPlanks
	end
end

local ground: {any}? = nil
local shown: {any} = {}
local known: {any} = {}
rivet_top.buildings_changed = 0
rivet_top.map_parts = {}
rivet_top.world = nil
rivet_top.fog = {}
rivet_top.fog_state = {}
rivet_top.explored = {}

@native local function studs(steps: number)
	return steps / 4
end

function rivet_top.folder(name: string)
	local old = workspace:FindFirstChild(name)
	local gone = old

	if gone ~= nil then
		gone:Destroy()
	end

	local _1 = Instance.new("Folder")
	_1.Name = name
	_1.Parent = workspace
	return _1
end

@native function rivet_top.cell_part(cell: number, land: number, into)
	local x: number = cell_x(cell) * 4 + 2
	local z: number = cell_z(cell) * 4 + 2

	if land == 2 then
		local _2 = Instance.new("Part")
		_2.Name = "Tree"
		_2.Size = Vector3.new(2.6, 7, 2.6)
		_2.CFrame = CFrame.new(x, 3.5, z)
		_2.Color = rivet_top.TREE_COLOR
		_2.Material = Enum.Material.Grass
		_2.Anchored = true
		_2.CastShadow = false
		_2.Parent = into
		return _2
	elseif land == 3 then
		local _3 = Instance.new("Part")
		_3.Name = "Gold"
		_3.Size = Vector3.new(3.6, 1.6, 3.6)
		_3.CFrame = CFrame.new(x, 0.8, z)
		_3.Color = rivet_top.GOLD_COLOR
		_3.Material = Enum.Material.Foil
		_3.Anchored = true
		_3.Parent = into
		return _3
	elseif land == 4 then
		local _4 = Instance.new("Part")
		_4.Name = "Stone"
		_4.Size = Vector3.new(3.6, 1.8, 3.6)
		_4.CFrame = CFrame.new(x, 0.9, z)
		_4.Color = rivet_top.STONE_COLOR
		_4.Material = Enum.Material.Slate
		_4.Anchored = true
		_4.Parent = into
		return _4
	elseif land == 5 then
		local _5 = Instance.new("Part")
		_5.Name = "Berries"
		_5.Shape = Enum.PartType.Ball
		_5.Size = Vector3.new(2.4, 2.4, 2.4)
		_5.CFrame = CFrame.new(x, 1.2, z)
		_5.Color = rivet_top.BERRY_COLOR
		_5.Material = Enum.Material.Grass
		_5.Anchored = true
		_5.Parent = into
		return _5
	else
		return nil
	end
end

@native function rivet_top.draw_map(seed: number, sides: number)
	local made: {any} = Ground_make(seed, sides)
	ground = made
	local into = rivet_top.folder("Map")
	rivet_top.world = into
	table.clear(rivet_top.map_parts)

	do
		local _6 = Instance.new("Part")
		_6.Name = "Ground"
		_6.Size = Vector3.new(512, 2, 512)
		_6.CFrame = CFrame.new(256, -1, 256)
		_6.Color = rivet_top.GRASS_COLOR
		_6.Material = Enum.Material.Grass
		_6.Anchored = true
		_6.Parent = into
	end

	for z = 0, 127 do
		local run: number = 0
		local run_shows = rivet_set()

		for x = 0, 128 do
			local wet: boolean = x < 128 and Ground_land_at(made, z * 128 + x) == 1

			if wet then
				run += 1
				rivet_show(run_shows)
				continue
			end

			if run > 0 then
				do
					local _7 = Instance.new("Part")
					_7.Name = "Water"

					local function _8()
						_7.Size = Vector3.new(run * 4, 0.4, 4)
					end

					rivet_follow(_7, _8, run_shows)

					local function _9()
						_7.CFrame = CFrame.new((x - run / 2) * 4, 0.1, z * 4 + 2)
					end

					rivet_follow(_7, _9, run_shows)
					_7.Color = rivet_top.WATER_COLOR
					_7.Material = Enum.Material.Glass
					_7.Transparency = 0.2
					_7.Anchored = true
					_7.Parent = into
				end

				run = 0
				rivet_show(run_shows)
			end
		end

		for x = 0, 127 do
			local cell: number = z * 128 + x
			local part = rivet_top.cell_part(cell, Ground_land_at(made, cell), into)

			if part ~= nil then
				rivet_top.map_parts[cell] = part
			end
		end

		if z % 8 == 7 then
			task.wait()
		end
	end

	rivet_top.draw_fog()
end

@native function rivet_top.draw_fog()
	local into = rivet_top.folder("Fog")
	table.clear(rivet_top.fog)
	table.clear(rivet_top.fog_state)
	table.clear(rivet_top.explored)

	for tz = 0, 31 do
		for tx = 0, 31 do
			local _10 = rivet_top.fog
			local _11 = Instance.new("Part")
			_11.Name = "Fog"
			_11.Size = Vector3.new(16, 9, 16)
			_11.CFrame = CFrame.new(tx * 16 + 8, 4.4, tz * 16 + 8)
			_11.Color = rivet_top.FOG_COLOR
			_11.Material = Enum.Material.SmoothPlastic
			_11.CanCollide = false
			_11.CanQuery = false
			_11.CastShadow = false
			_11.Anchored = true
			_11.Parent = into
			table.insert(_10, _11)
			table.insert(rivet_top.fog_state, 0)
			table.insert(rivet_top.explored, false)
		end

		if tz % 8 == 7 then
			task.wait()
		end
	end
end

@native function rivet_top.update_fog()
	if #rivet_top.fog == 0 then
		return
	end

	local mine_: number = Commander.record.side
	local lit: {any} = table.create(1024, false)

	@native local function light(x: number, z: number, sight: number)
		local _12 = x // 16
		if _12 * 0 ~= 0 then rivet_whole("math.floor") end
		local tx: number = _12
		local _13 = z // 16
		if _13 * 0 ~= 0 then rivet_whole("math.floor") end
		local tz: number = _13
		local reach_: number = (sight + 4 - 1) // 4

		for dz = -reach_, reach_ do
			for dx = -reach_, reach_ do
				local ax: number = tx + dx
				local az: number = tz + dz

				if ax >= 0 and az >= 0 and ax < 32 and az < 32 and dx * dx + dz * dz <= reach_ * reach_ + 1 then
					local _14 = az * 32 + ax + 1
					if lit[_14] == nil then rivet_past_end(lit, _14) end
					lit[_14] = true
				end
			end
		end
	end

	for _, unit: {any} in table.clone(shown) do
		if mine_ < 1 or unit.side == mine_ then
			light(unit.to_x, unit.to_z, Kind_sight(unit.kind))
		end
	end

	for _, building: {any} in table.clone(known) do
		local view: {any} = building.view

		if mine_ < 1 or view.side == mine_ then
			local view_kind: number = view.kind
			local size: number = Build_size(view_kind)
			light((view.cx + size / 2) * 4, (view.cz + size / 2) * 4, rivet_top.Build_sight(view_kind))
		end
	end

	for i: number, part in rivet_top.fog do
		local _15 = lit[i]
		if _15 == nil then rivet_past_end(lit, i) end

		if _15 then
			local _16 = rivet_top.explored
			if _16[i] == nil then rivet_past_end(_16, i) end
			_16[i] = true
		end

		local state: number
		local _17 = lit[i]
		if _17 == nil then rivet_past_end(lit, i) end

		if _17 then
			state = 2
		else
			local _18 = rivet_top.explored
			local _19 = _18[i]
			if _19 == nil then rivet_past_end(_18, i) end

			if _19 then
				state = 1
			else
				state = 0
			end
		end

		if state == (rivet_top.fog_state[i] or rivet_past_end(rivet_top.fog_state, i)) then
			continue
		end

		local _20 = rivet_top.fog_state
		if _20[i] == nil then rivet_past_end(_20, i) end
		_20[i] = state
		part.Transparency = if state == 2 then 1 else if state == 1 then 0.55 else 0
		part.Size = Vector3.new(part.Size.X, if state == 0 then 9 else 0.2, part.Size.Z)
		part.Position = Vector3.new(part.Position.X, if state == 0 then 4.4 else 0.25, part.Position.Z)
	end
end

@native local function begin_match(seed: number, sides: number)
	for _, unit: {any} in table.clone(shown) do
		unit.part:Destroy()
	end

	for _, building: {any} in table.clone(known) do
		building.part:Destroy()
	end

	table.clear(shown)
	rivet_show(rivet_shows[7])
	table.clear(known)
	rivet_show(rivet_shows[8])
	rivet_top.buildings_changed += 1
	rivet_top.draw_map(seed, sides)
end

remote_begin_match.OnClientEvent:Connect(rivet_thread("remote `begin_match`", function(...)
	begin_match(rivet_unpack.begin_match(...))
end))

local function look_home()
	rivet_top.home()
end

remote_look_home.OnClientEvent:Connect(rivet_thread("remote `look_home`", look_home, true))

@native local function see_units(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n1
	rivet_n1, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
	local gone = table.create(rivet_n1)

	for rivet_i2 = 1, rivet_n1 do
		local rivet_v3
		rivet_v3, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
		gone[rivet_i2] = rivet_v3
	end

	local rivet_n4
	rivet_n4, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
	local fresh = table.create(rivet_n4)

	for rivet_i5 = 1, rivet_n4 do
		local rivet_v6

		do
			local rivet_v7 = buffer.readu8(rivet_b, rivet_at)
			local rivet_v8 = buffer.readu8(rivet_b, rivet_at + 1)
			local rivet_v9

			do
				rivet_at += 2
				local rivet_v10
				rivet_v10, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
				local rivet_v11 = buffer.readu16(rivet_b, rivet_at)
				local rivet_v12 = buffer.readu16(rivet_b, rivet_at + 2)
				local rivet_v13 = buffer.readu8(rivet_b, rivet_at + 4)
				local rivet_v14 = buffer.readu8(rivet_b, rivet_at + 5)
				local rivet_v15 = buffer.readu8(rivet_b, rivet_at + 6)
				rivet_v9 = {id = rivet_v10, x = rivet_v11, z = rivet_v12, face = rivet_v13, health = rivet_v14, act = rivet_v15}
			end

			rivet_v6 = {kind = rivet_v7, side = rivet_v8, move = rivet_v9}
		end

		fresh[rivet_i5] = rivet_v6
		rivet_at += 7
	end

	local rivet_n
	rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
	local now: number = os.clock()

	for _, id: number in gone do
		local unit: {any}? = shown[id]

		if unit ~= nil then
			unit.part:Destroy()
			shown[id] = nil
			rivet_show(rivet_shows[7])
			rivet_top.unselect(id)
		end
	end

	for _, view: {any} in fresh do
		local move: {any} = view.move
		local x: number = studs(move.x)
		local z: number = studs(move.z)
		local view_kind_: number = view.kind
		local size: vector = rivet_top.unit_size(view_kind_)
		local into = rivet_top.world

		if into == nil then
			continue
		end

		local part = Instance.new("Part")
		part.Name = `{move.id}`
		part.Size = size
		part.CFrame = CFrame.new(x, size.Y / 2, z)
		part.Color = rivet_top.side_color(view.side)
		part.Material = rivet_top.unit_material(view_kind_)
		part.Anchored = true
		part.CanCollide = false
		part.Parent = into
		local move_id: number = move.id
		shown[move_id] = {id = move_id, kind = view.kind, side = view.side, part = part, from_x = x, from_z = z, to_x = x, to_z = z, since = now, face = move.face * math.pi / 8, health = move.health, act = move.act, moving = true}
		rivet_show(rivet_shows[7])
	end

	for _ = 1, rivet_n do
		local move_id_
		move_id_, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)
		local move_x = buffer.readu16(rivet_b, rivet_at)
		local move_z = buffer.readu16(rivet_b, rivet_at + 2)
		local move_face = buffer.readu8(rivet_b, rivet_at + 4)
		local move_health = buffer.readu8(rivet_b, rivet_at + 5)
		local move_act = buffer.readu8(rivet_b, rivet_at + 6)
		rivet_at += 7
		local unit: {any} = shown[move_id_]

		if unit == nil then
			continue
		end

		local at_x: number, at_z: number = rivet_top.drawn_at(unit, now)
		unit.from_x = at_x
		unit.from_z = at_z
		unit.to_x = studs(move_x)
		unit.to_z = studs(move_z)
		unit.since = now
		unit.face = move_face * math.pi / 8
		unit.health = move_health
		unit.act = move_act
		unit.moving = true
	end
end

remote_see_units.OnClientEvent:Connect(rivet_thread("remote `see_units`", see_units, true))

@native function rivet_top.drawn_at(unit: {any}, now: number)
	local t: number = math.clamp((now - unit.since) / 0.1, 0, 1)
	return math.lerp(unit.from_x, unit.to_x, t), math.lerp(unit.from_z, unit.to_z, t)
end

@native function rivet_top.hall_part(view: {any}, into)
	local view_kind__: number = view.kind
	local size: number = Build_size(view_kind__) * 4 - 0.4
	local height: number = rivet_top.building_height(view_kind__)
	local _21 = Instance.new("Part")
	_21.Name = Build_name(view_kind__)
	_21.Size = Vector3.new(size, height, size)
	_21.CFrame = CFrame.new((view.cx + Build_size(view_kind__) / 2) * 4, height / 2, (view.cz + Build_size(view_kind__) / 2) * 4)
	_21.Color = rivet_top.side_color(view.side)
	_21.Material = rivet_top.building_material(view_kind__)
	_21.Anchored = true
	_21.Parent = into
	return _21
end

@native local function see_buildings(gone: {any}, changed: {any})
	local into = rivet_top.world

	if into == nil then
		return
	end

	for _, number: number in gone do
		local building: {any}? = known[number]

		if building ~= nil then
			local was: {any} = building.view
			building.part:Destroy()
			known[number] = nil
			rivet_show(rivet_shows[8])
			local it_________: {any}? = ground

			if it_________ ~= nil then
				rivet_top.Ground_mark(it_________, was.cx, was.cz, Build_size(was.kind), 0, false)
			end

			rivet_top.unselect_building(number)
		end
	end

	for _, view: {any} in changed do
		local view_number: number = view.number
		local building: {any}? = known[view_number]

		if building ~= nil then
			building.view = view
			building.part.Transparency = if view.done then 0 else 0.55
		else
			known[view_number] = {view = view, part = rivet_top.hall_part(view, into)}
			rivet_show(rivet_shows[8])
			local it__________: {any}? = ground

			if it__________ ~= nil then
				local view_kind___: number = view.kind
				rivet_top.Ground_mark(it__________, view.cx, view.cz, Build_size(view_kind___), view.number, rivet_top.Build_blocks(view_kind___))
			end
		end
	end

	rivet_top.buildings_changed += 1
end

remote_see_buildings.OnClientEvent:Connect(rivet_thread("remote `see_buildings`", function(...)
	see_buildings(rivet_unpack.see_buildings(...))
end, true))

@native local function see_shots(rivet_b: buffer, rivet_x)
	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local rivet_n = rivet_len // 9
	local into = rivet_top.world

	if into == nil then
		return
	end

	local now: number = os.clock()

	for rivet_at = rivet_at, rivet_at + (rivet_n - 1) * 9, 9 do
		local shot_from_x_ = buffer.readu16(rivet_b, rivet_at)
		local shot_from_z_ = buffer.readu16(rivet_b, rivet_at + 2)
		local shot_to_x_ = buffer.readu16(rivet_b, rivet_at + 4)
		local shot_to_z_ = buffer.readu16(rivet_b, rivet_at + 6)
		local shot_steps = buffer.readu8(rivet_b, rivet_at + 8)
		local from: vector = Vector3.new(studs(shot_from_x_), 2.5, studs(shot_from_z_))
		local to: vector = Vector3.new(studs(shot_to_x_), 1.5, studs(shot_to_z_))
		local part = Instance.new("Part")
		part.Name = "Arrow"
		part.Size = Vector3.new(0.2, 0.2, 1.6)
		part.CFrame = CFrame.lookAt(from, to)
		part.Color = Color3.fromRGB(80, 60, 40)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.Parent = into
		rivet_add_Flying(part, from, to, now, shot_steps * 0.1)
	end
end

remote_see_shots.OnClientEvent:Connect(rivet_thread("remote `see_shots`", see_shots, true))

@native local function see_cleared(cells: {any})
	for _, cell: number in cells do
		local part = rivet_top.map_parts[cell]

		if part ~= nil then
			part:Destroy()
			rivet_top.map_parts[cell] = nil
		end

		local it___________: {any}? = ground

		if it___________ ~= nil then
			rivet_top.Ground_bare(it___________, cell)
		end
	end
end

remote_see_cleared.OnClientEvent:Connect(rivet_thread("remote `see_cleared`", function(...)
	see_cleared(rivet_unpack.see_cleared(...))
end, true))

do
	local parts: {any} = {}
	local places: {any} = {}

	RunService.RenderStepped:Connect(rivet_thread("`on` at show.rivet:437", @native function()
		local now: number = os.clock()
		table.clear(parts)
		table.clear(places)

		for _, unit: {any} in shown do
			if not unit.moving then
				continue
			end

			local x: number, z: number = rivet_top.drawn_at(unit, now)
			local unit_act: number = unit.act
			local lift: number = if unit_act == 2 then 0.3 * math.abs(math.sin(now * 12)) else 0
			local unit_part = unit.part
			table.insert(parts, unit_part)
			table.insert(places, CFrame.new(x, unit_part.Size.Y / 2 + lift, z) * CFrame.Angles(0, -unit.face + math.pi / 2, 0))

			if now - unit.since >= 0.1 and unit_act ~= 2 then
				unit.moving = false
			end
		end

		if #parts > 0 then
			workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end

		do
			local _22, Flying_part_, Flying_from_, Flying_to_, Flying_started_, Flying_lasts_ = Flying[5], Flying.part, Flying.from, Flying.to, Flying.started, Flying.lasts

			for _23 = 1, Flying[1] do
				local arrow = _22[_23]

				if arrow then
					local t: number = (now - Flying_started_[_23]) / Flying_lasts_[_23]

					if t >= 1 then
						Flying_part_[_23]:Destroy()
						rivet_remove(Flying, arrow)
						continue
					end

					local at: vector = Flying_from_[_23]:Lerp(Flying_to_[_23], t) + Vector3.new(0, 4 * t * (1 - t) * 3, 0)
					Flying_part_[_23].CFrame = CFrame.lookAt(at, Flying_to_[_23])
				end
			end
		end
	end, true))

	task.spawn(rivet_every(0.25, rivet_thread("`every` at show.rivet:475", function()
		rivet_top.update_fog()
	end, true)))
end

local selected: {any} = {}
local picked_building: number = 0
rivet_top.placing = nil
rivet_top.charging = false
rivet_top.page = 1
rivet_top.hint = ""
rivet_top.drag_from = nil
rivet_top.drag_to = Vector2.new(0, 0)
rivet_top.pressed_at = nil
rivet_top.next_idle = 0

local function say(text: string)
	rivet_top.hint = text
	rivet_show(rivet_shows[13])

	task.delay(3, rivet_thread("`after` at controls.rivet:86", function()
		if rivet_top.hint == text then
			rivet_top.hint = ""
			rivet_show(rivet_shows[13])
		end
	end, true))
end

@native function rivet_top.unselect(id: number)
	if table.find(selected, id) ~= nil then
		local _24 = selected
		local _25 = {}
		local _26 = 0

		for _, s: number in _24 do
			if s ~= id then
				_26 += 1
				_25[_26] = s
			end
		end

		selected = _25
		rivet_show(rivet_shows[10])
	end
end

@native function rivet_top.unselect_building(number: number)
	if picked_building == number then
		picked_building = 0
		rivet_show(rivet_shows[11])
	end
end

function rivet_top.steps_of(studs_: number)
	local _27 = math.round(studs_ * 256 / 4)
	if _27 * 0 ~= 0 then rivet_whole("math.round") end
	return _27
end

function rivet_top.mine()
	return Commander.record.side
end

@native function rivet_top.own(unit: {any})
	return unit.side == rivet_top.mine()
end

@native function rivet_top.unit_at(at: vector)
	local best: {any}? = nil
	local best_far: number = 3
	local at_X: number = at.X
	local at_Z: number = at.Z

	for _, unit: {any} in shown do
		local unit_part_ = unit.part
		local far: number = Vector2.new(unit_part_.Position.X - at_X, unit_part_.Position.Z - at_Z).Magnitude

		if far < best_far then
			best = unit
			best_far = far
		end
	end

	return best
end

@native function rivet_top.building_at(at: vector)
	local _28 = at.X // 4
	if _28 * 0 ~= 0 then rivet_whole("math.floor") end
	local cx: number = _28
	local _29 = at.Z // 4
	if _29 * 0 ~= 0 then rivet_whole("math.floor") end
	local cz: number = _29

	for _, building: {any} in known do
		local view: {any} = building.view
		local size: number = Build_size(view.kind)
		local view_cx: number = view.cx

		if cx >= view_cx and cz >= view.cz and cx < view_cx + size and cz < view.cz + size then
			return building
		end
	end

	return nil
end

@native function rivet_top.selected_units()
	local units: {any} = {}

	for _, id: number in selected do
		local unit: {any}? = shown[id]

		if unit ~= nil then
			table.insert(units, unit)
		end
	end

	return units
end

function rivet_top.selected_workers()
	local _30 = rivet_top.selected_units()
	local _31 = {}
	local _32 = 0

	for _, u: {any} in _30 do
		if u.kind == 0 then
			_32 += 1
			_31[_32] = u
		end
	end

	local _33 = _31
	local _34 = table.create(#_33)

	for _35, u: {any} in _33 do
		_34[_35] = u.id
	end

	return _34
end

function rivet_top.pick_at(at: vector)
	local adding: boolean = input_Keys_actions.adding:GetState()
	local unit: {any}? = rivet_top.unit_at(at)

	if unit ~= nil then
		if not rivet_top.own(unit) then
			return
		end

		if adding then
			local unit_id: number = unit.id

			if table.find(selected, unit_id) ~= nil then
				rivet_top.unselect(unit_id)
			else
				selected = table.clone(selected)
				rivet_show(rivet_shows[10])
				table.insert(selected, unit.id)
				rivet_show(rivet_shows[10])
			end
		else
			selected = {unit.id}
			rivet_show(rivet_shows[10])
		end

		picked_building = 0
		rivet_top.page = 1
		rivet_show_sets(nil, nil, rivet_shows[11], rivet_shows[12])
		return
	end

	local building: {any}? = rivet_top.building_at(at)

	if building ~= nil then
		if building.view.side == rivet_top.mine() then
			selected = {}
			rivet_show(rivet_shows[10])
			picked_building = building.view.number
			rivet_top.page = 1
			rivet_show_sets(nil, nil, rivet_shows[11], rivet_shows[12])
			return
		end
	end

	if not adding then
		selected = {}
		picked_building = 0
		rivet_show_sets(nil, nil, rivet_shows[10], rivet_shows[11])
	end
end

@native function rivet_top.left_of(a: vector, b: vector, p: vector)
	local a_X: number = a.X
	local a_Z: number = a.Z
	return (b.X - a_X) * (p.Z - a_Z) - (b.Z - a_Z) * (p.X - a_X) >= 0
end

@native function rivet_top.pick_box(from: Vector2, to: Vector2)
	local a: vector = ground_at(math.min(from.X, to.X), math.min(from.Y, to.Y))

	if a == nil then
		return
	end

	local b: vector = ground_at(math.max(from.X, to.X), math.min(from.Y, to.Y))

	if b == nil then
		return
	end

	local c: vector = ground_at(math.max(from.X, to.X), math.max(from.Y, to.Y))

	if c == nil then
		return
	end

	local d: vector = ground_at(math.min(from.X, to.X), math.max(from.Y, to.Y))

	if d == nil then
		return
	end

	local side: boolean = rivet_top.left_of(a, b, c)
	local picked: {any} = if input_Keys_actions.adding:GetState() then table.clone(selected) else {}

	for _, unit: {any} in shown do
		if not rivet_top.own(unit) or table.find(picked, unit.id) ~= nil then
			continue
		end

		local p: vector = Vector3.new(unit.to_x, 0, unit.to_z)

		if rivet_top.left_of(a, b, p) == side and rivet_top.left_of(b, c, p) == side and rivet_top.left_of(c, d, p) == side and rivet_top.left_of(d, a, p) == side then
			table.insert(picked, unit.id)
		end
	end

	local function _36(id: number)
		local _38
		local it____________: {any}? = shown[id]

		if it____________ ~= nil then
			_38 = it____________.kind
		else
			_38 = nil
		end

		local _37 = _38

		if _37 == nil then
			_37 = 0
		end

		return _37 ~= 0
	end

	local _39 = _36
	local _40 = {}
	local _41 = 0

	for _, _42 in picked do
		if _39(_42) then
			_41 += 1
			_40[_41] = _42
		end
	end

	local soldiers: {any} = _40
	local soldiers_len: number = #soldiers
	selected = if soldiers_len > 0 and soldiers_len < #picked then soldiers else picked
	picked_building = 0
	rivet_top.page = 1
	rivet_show_sets(nil, nil, rivet_shows[10], rivet_shows[11], rivet_shows[12])
end

function rivet_top.over_screen(at: Vector2)
	local size: Vector2
	local it_____________ = workspace.CurrentCamera

	if it_____________ ~= nil then
		size = it_____________.ViewportSize
	else
		size = nil
	end

	if size == nil then
		return false
	end

	local at_X_: number = at.X
	local on_minimap: boolean = at_X_ < 208 and at.Y > size.Y - 192 - 16
	local on_panel: boolean = math.abs(at_X_ - (size.X / 2 + 96)) < 260 and at.Y > size.Y - 170 - 8
	return at.Y < 36 or on_minimap or on_panel
end

function rivet_top.end_drag()
	local from: Vector2 = rivet_top.drag_from

	if from == nil then
		return
	end

	local to: Vector2 = UserInputService:GetMouseLocation()
	rivet_top.drag_from = nil
	rivet_show(rivet_shows[14])

	if (to - from).Magnitude < 6 then
		local at: vector? = rivet_top.pressed_at

		if at ~= nil then
			rivet_top.pick_at(at)
		end
	else
		rivet_top.pick_box(from, to)
	end
end

function rivet_top.order_at(at: vector)
	local x: number = rivet_top.steps_of(at.X)
	local z: number = rivet_top.steps_of(at.Z)

	if picked_building ~= 0 then
		local building: {any}? = known[picked_building]

		if building ~= nil then
			if #rivet_top.Build_trains(building.view.kind) > 0 then
				remote_rally:FireServer(rivet_pack.rally(picked_building, x, z))
				say("Rally point set")
			end
		end

		return
	end

	local ids: {any} = table.clone(selected)

	if #ids == 0 then
		return
	end

	if rivet_top.charging then
		rivet_top.charging = false
		remote_command:FireServer(rivet_pack.command(ids, {"Charge", x, z}))
		return
	end

	local unit: {any}? = rivet_top.unit_at(at)

	if unit ~= nil then
		if not rivet_top.own(unit) then
			remote_command:FireServer(rivet_pack.command(ids, {"Strike", unit.id}))
			return
		end
	end

	local building: {any}? = rivet_top.building_at(at)

	if building ~= nil then
		local view: {any} = building.view

		if view.side ~= rivet_top.mine() then
			remote_command:FireServer(rivet_pack.command(ids, {"Raze", view.number}))
			return
		end

		if not view.done or view.kind == 5 then
			remote_command:FireServer(rivet_pack.command(ids, {"Build", view.number}))
			return
		end
	end

	local _43 = at.Z // 4
	if _43 * 0 ~= 0 then rivet_whole("math.floor") end
	local _44 = math.clamp(_43, 0, 127) * 128
	local _45 = at.X // 4
	if _45 * 0 ~= 0 then rivet_whole("math.floor") end
	local cell: number = _44 + math.clamp(_45, 0, 127)
	local land: number?
	local it______________: {any}? = ground

	if it______________ ~= nil then
		land = Ground_land_at(it______________, cell)
	else
		land = nil
	end

	if land ~= nil then
		if rivet_top.res_of(land) ~= nil then
			remote_command:FireServer(rivet_pack.command(ids, {"Gather", cell}))
			return
		end
	end

	remote_command:FireServer(rivet_pack.command(ids, {"Move", x, z}))
end

function rivet_top.corner_under(kind: number, at: vector)
	local size: number = Build_size(kind)
	local _46 = math.floor(at.X / 4 - size / 2 + 0.5)
	if _46 * 0 ~= 0 then rivet_whole("math.floor") end
	local _47 = _46
	local _48 = math.floor(at.Z / 4 - size / 2 + 0.5)
	if _48 * 0 ~= 0 then rivet_whole("math.floor") end
	return _47, _48
end

function rivet_top.place_at(kind: number, at: vector)
	local workers: {any} = rivet_top.selected_workers()
	local cx: number, cz: number = rivet_top.corner_under(kind, at)
	local _50
	local it_______________: {any}? = ground

	if it_______________ ~= nil then
		_50 = Ground_fits(it_______________, cx, cz, Build_size(kind))
	else
		_50 = nil
	end

	local _49 = _50

	if _49 == nil then
		_49 = false
	end

	if not _49 then
		say("It doesn't fit there")
		return
	end

	if not rivet_top.can_pay(Build_cost(kind)) then
		say("Not enough to build a " .. Build_name(kind) .. ": " .. Cost_text(Build_cost(kind)))
		return
	end

	remote_place:FireServer(rivet_pack.place(kind, cx, cz, workers))

	if not input_Keys_actions.adding:GetState() then
		rivet_top.placing = nil
	end
end

function rivet_top.can_pay(cost: {any})
	local c: {any} = Commander.record
	return c.food >= cost.food and c.wood >= cost.wood and c.gold >= cost.gold and c.stone >= cost.stone
end

@native function rivet_top.acts()
	if picked_building ~= 0 then
		local building: {any} = known[picked_building]

		if building == nil then
			return {}
		end

		local view: {any} = building.view

		if not view.done then
			return {Act_Cancel}
		end

		local list: {any} = {}
		local view_kind____: number = view.kind

		for _, kind: number in rivet_top.Build_trains(view_kind____) do
			table.insert(list, {"Train", kind})
		end

		for _, tech: number in rivet_top.Build_researches(view_kind____) do
			if not (Commander.record.learned[tech] ~= nil) then
				table.insert(list, {"Learn", tech})
			end
		end

		if #view.jobs > 0 then
			table.insert(list, Act_Cancel)
		end

		return list
	end

	local units: {any} = rivet_top.selected_units()

	if #units == 0 then
		return {Act_Resign}
	end

	local _51 = nil

	for _, u: {any} in units do
		if u.kind == 0 then
			_51 = u
			break
		end
	end

	if _51 ~= nil then
		if rivet_top.page == 1 then
			return {{"Place", 1}, {"Place", 2}, {"Place", 3}, {"Place", 4}, {"Place", 5}, {"Place", 6}, {"Place", 7}, {"Page", 2}}
		end

		return {{"Place", 8}, {"Place", 9}, {"Place", 10}, {"Place", 11}, {"Place", 12}, Act_Stop, {"Page", 1}}
	end

	return {Act_Charge, Act_Stop}
end

function rivet_top.act_label(act_: {any})
	local _52 = act_[1]

	if _52 == "Place" then
		local kind = act_[2]
		return Build_name(kind)
	elseif _52 == "Train" then
		local kind = act_[2]
		return Kind_name(kind)
	elseif _52 == "Learn" then
		local tech = act_[2]
		return rivet_top.Tech_name(tech)
	elseif _52 == "Charge" then
		return "Attack move"
	elseif _52 == "Stop" then
		return "Stop"
	elseif _52 == "Page" then
		local to = act_[2]
		return if to == 2 then "More" else "Back"
	elseif _52 == "Cancel" then
		return "Cancel"
	else
		return "Resign"
	end
end

function rivet_top.act_cost(act_: {any})
	local _53 = act_[1]

	if _53 == "Place" then
		local kind = act_[2]
		return Build_cost(kind)
	elseif _53 == "Train" then
		local kind = act_[2]
		return Kind_cost(kind)
	elseif _53 == "Learn" then
		local tech = act_[2]
		return Tech_cost(tech)
	else
		return nil
	end
end

function rivet_top.do_act(act_: {any})
	local _54 = act_[1]

	if _54 == "Place" then
		local kind = act_[2]
		rivet_top.placing = kind
		say("Place the " .. Build_name(kind) .. ": left button to build, right button to stop")
	elseif _54 == "Train" then
		local kind = act_[2]

		if not rivet_top.can_pay(Kind_cost(kind)) then
			say("Not enough for a " .. Kind_name(kind) .. ": " .. Cost_text(Kind_cost(kind)))
		else
			remote_train:FireServer(rivet_pack.train(picked_building, kind))
		end
	elseif _54 == "Learn" then
		local tech = act_[2]

		if not rivet_top.can_pay(Tech_cost(tech)) then
			say("Not enough for " .. rivet_top.Tech_name(tech) .. ": " .. Cost_text(Tech_cost(tech)))
		else
			remote_learn:FireServer(rivet_pack.learn(picked_building, tech))
		end
	elseif _54 == "Charge" then
		rivet_top.charging = true
		say("Right button where to attack")
	elseif _54 == "Stop" then
		remote_command:FireServer(rivet_pack.command(table.clone(selected), Order_Stop))
	elseif _54 == "Page" then
		local to = act_[2]
		rivet_top.page = to
		rivet_show(rivet_shows[12])
	elseif _54 == "Cancel" then
		remote_cancel:FireServer(rivet_pack.cancel(picked_building))
	else
		remote_resign:FireServer()
	end
end

local function slot_(n: number)
	local list: {any} = rivet_top.acts()

	if n <= #list then
		rivet_top.do_act(list[n] or rivet_past_end(list, n))
	end
end

do
	local function _55()
		input_Point_aims.pick:Connect(rivet_thread("`on` at controls.rivet:461", function(aim: {any})
			local mouse: Vector2 = UserInputService:GetMouseLocation()

			if rivet_top.over_screen(mouse) then
				return
			end

			local kind: number? = rivet_top.placing

			if kind ~= nil then
				rivet_top.place_at(kind, aim.at)
				return
			end

			rivet_top.drag_from = mouse
			rivet_top.drag_to = mouse
			rivet_show_sets(nil, nil, rivet_shows[14], rivet_shows[15])
			rivet_top.pressed_at = aim.at
		end, true))

		input_Point_actions.pick.Released:Connect(rivet_thread("`on` at controls.rivet:478", function()
			rivet_top.end_drag()
		end, true))

		input_Point_aims.order:Connect(rivet_thread("`on` at controls.rivet:482", function(aim: {any})
			if rivet_top.over_screen(UserInputService:GetMouseLocation()) then
				return
			end

			if rivet_top.placing ~= nil then
				rivet_top.placing = nil
				return
			end

			rivet_top.order_at(aim.at)
		end, true))

		input_Keys_actions.slot1.Pressed:Connect(rivet_thread("`on` at controls.rivet:495", function()
			slot_(1)
		end, true))

		input_Keys_actions.slot2.Pressed:Connect(rivet_thread("`on` at controls.rivet:499", function()
			slot_(2)
		end, true))

		input_Keys_actions.slot3.Pressed:Connect(rivet_thread("`on` at controls.rivet:503", function()
			slot_(3)
		end, true))

		input_Keys_actions.slot4.Pressed:Connect(rivet_thread("`on` at controls.rivet:507", function()
			slot_(4)
		end, true))

		input_Keys_actions.slot5.Pressed:Connect(rivet_thread("`on` at controls.rivet:511", function()
			slot_(5)
		end, true))

		input_Keys_actions.slot6.Pressed:Connect(rivet_thread("`on` at controls.rivet:515", function()
			slot_(6)
		end, true))

		input_Keys_actions.slot7.Pressed:Connect(rivet_thread("`on` at controls.rivet:519", function()
			slot_(7)
		end, true))

		input_Keys_actions.slot8.Pressed:Connect(rivet_thread("`on` at controls.rivet:523", function()
			slot_(8)
		end, true))

		input_Keys_actions.idle.Pressed:Connect(rivet_thread("`on` at controls.rivet:528", @native function()
			local idle: {any} = {}

			for _, unit: {any} in shown do
				if rivet_top.own(unit) and unit.kind == 0 and unit.act == 0 then
					table.insert(idle, unit)
				end
			end

			if #idle == 0 then
				say("No idle workers")
				return
			end

			local function _56(a: {any}, b: {any})
				return a.id < b.id
			end

			rivet_sort(idle, _56)
			rivet_top.next_idle = rivet_top.next_idle % rivet_nonzero(#idle, "%") + 1
			local unit: {any} = idle[rivet_top.next_idle] or rivet_past_end(idle, rivet_top.next_idle)
			selected = {unit.id}
			picked_building = 0
			rivet_show_sets(nil, nil, rivet_shows[10], rivet_shows[11])
			rivet_top.focus_x = unit.to_x
			rivet_show(rivet_shows[4])
			rivet_top.focus_z = unit.to_z
			rivet_show(rivet_shows[5])
		end, true))

		input_Keys_actions.army.Pressed:Connect(rivet_thread("`on` at controls.rivet:551", @native function()
			local army: {any} = {}

			for id: number, unit: {any} in shown do
				if rivet_top.own(unit) and unit.kind ~= 0 then
					table.insert(army, id)
				end
			end

			selected = army
			picked_building = 0
			rivet_show_sets(nil, nil, rivet_shows[10], rivet_shows[11])
		end, true))

		local ghost = Instance.new("Part")
		ghost.Name = "Placing"
		ghost.Anchored = true
		ghost.CanCollide = false
		ghost.CanQuery = false
		ghost.Transparency = 1
		ghost.Material = Enum.Material.ForceField
		ghost.Parent = workspace

		RunService.RenderStepped:Connect(rivet_thread("`on` at controls.rivet:575", @native function()
			if rivet_top.drag_from ~= nil then
				rivet_top.drag_to = UserInputService:GetMouseLocation()
				rivet_show(rivet_shows[15])

				if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
					rivet_top.end_drag()
				end
			end

			local kind: number? = rivet_top.placing

			if kind ~= nil then
				local at: vector? = rivet_top.mouse_on_ground()

				if at ~= nil then
					local cx: number, cz: number = rivet_top.corner_under(kind, at)
					local size: number = Build_size(kind) * 4
					local fits: boolean
					local it________________: {any}? = ground

					if it________________ ~= nil then
						fits = Ground_fits(it________________, cx, cz, Build_size(kind))
					else
						fits = nil
					end

					if fits == nil then
						fits = false
					end

					ghost.Size = Vector3.new(size, 3, size)
					ghost.CFrame = CFrame.new(cx * 4 + size / 2, 1.5, cz * 4 + size / 2)
					ghost.Color = if fits then GOOD else rivet_top.BAD
					ghost.Transparency = 0.3
				end
			else
				ghost.Transparency = 1
			end
		end, true))
	end

	_55()
end

function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _57 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _57 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _57
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _58 = math.floor(math.max(seconds, 0) + 1e-6)
	if _58 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_58)
end

function rivet_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _59 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _59 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_59 / scale, places)
end

rivet_top.runs = {}
rivet_top.painted_seed = -1
rivet_top.dots = {}

local function label(text: string, size: UDim2, at: UDim2)
	local _60 = Instance.new("TextLabel")
	_60.Text = text
	_60.Size = size
	_60.Position = at
	_60.BackgroundTransparency = 1
	_60.TextColor3 = TEXT_COLOR
	_60.Font = Enum.Font.GothamMedium
	_60.TextScaled = true
	_60.TextXAlignment = Enum.TextXAlignment.Left
	return _60
end

function rivet_top.playing()
	return lobby.phase == Phase_Playing
end

@native function rivet_top.paint_tiles()
	local made: {any} = ground

	if made == nil then
		return
	end

	local painted: {any} = {}

	for tz = 0, 31 do
		for tx = 0, 31 do
			local counts: {any} = {0, 0, 0, 0, 0, 0}

			for z = tz * 4, tz * 4 + 4 - 1 do
				for x = tx * 4, tx * 4 + 4 - 1 do
					local _61 = Ground_land_at(made, z * 128 + x) + 1
					if counts[_61] == nil then rivet_past_end(counts, _61) end
					counts[_61] += 1
				end
			end

			local most: number = 1

			for i = 2, 6 do
				if counts[i] > counts[most] then
					most = i
				end
			end

			local land: number = most - 1
			local last: number = #painted

			if last > 0 and painted[last].row == tz and painted[last].land == land then
				local run: {any} = painted[last]
				local _62 = rivet_make_Run(tz, run.from, run.count + 1, land)
				painted[last] = _62
			elseif land ~= 0 then
				table.insert(painted, rivet_make_Run(tz, tx, 1, land))
			end
		end
	end

	rivet_top.runs = painted
	rivet_show(rivet_shows[16])
end

function rivet_top.land_color(land: number)
	if land == 1 then
		return rivet_top.WATER_COLOR
	elseif land == 2 then
		return rivet_top.TREE_COLOR
	elseif land == 3 then
		return rivet_top.GOLD_COLOR
	elseif land == 4 then
		return rivet_top.STONE_COLOR
	elseif land == 5 then
		return rivet_top.BERRY_COLOR
	else
		return rivet_top.GRASS_COLOR
	end
end

@native function rivet_top.place_dots()
	local placed: {any} = {}

	for _, building: {any} in known do
		local view: {any} = building.view
		local size: number = Build_size(view.kind)
		table.insert(placed, rivet_make_Dot((view.cx + size / 2) * 4 / 512, (view.cz + size / 2) * 4 / 512, view.side))
	end

	local taken: {any} = {}

	for _, unit: {any} in shown do
		local _63 = math.round(unit.to_x / 8)
		if _63 * 0 ~= 0 then rivet_whole("math.round") end
		local gx: number = _63
		local _64 = math.round(unit.to_z / 8)
		if _64 * 0 ~= 0 then rivet_whole("math.round") end
		local gz: number = _64
		local unit_side: number = unit.side
		local key: number = (gz * 128 + gx) * 16 + unit_side

		if taken[key] ~= nil then
			continue
		end

		taken[key] = true
		table.insert(placed, rivet_make_Dot(gx * 8 / 512, gz * 8 / 512, unit_side))
	end

	rivet_top.dots = placed
	rivet_show(rivet_shows[17])
end

function rivet_top.top_text()
	local c: {any} = Commander.record
	return `Food {c.food}    Wood {c.wood}    Gold {c.gold}    Stone {c.stone}    Pop {c.pop}/{c.room}    {rivet_top.clock(rivet_top.battle.tick * 0.1, 0)}`
end

function rivet_top.seat_row(seat: {any}, i: number)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 34)
	frame.BackgroundColor3 = rivet_top.side_color(i)
	frame.BackgroundTransparency = 0.4
	label(seat.name .. (if seat.computer then "" else if seat.ready then "  ready" else ""), UDim2.new(0.55, 0, 1, 0), UDim2.new(0, 8, 0, 0)).Parent = frame
	local team = Instance.new("TextButton")

	local function _65()
		local seat_team: number = seat.team

		if seat_team == 0 then
			team.Text = "No team"
		else
			team.Text = `Team {seat_team}`
		end
	end

	rivet_follow(team, _65, rivet_shows[27])
	team.Size = UDim2.new(0.22, 0, 1, -6)
	team.Position = UDim2.new(0.56, 0, 0, 3)
	team.BackgroundColor3 = PANEL_COLOR
	team.TextColor3 = TEXT_COLOR
	team.Parent = frame

	team.Activated:Connect(rivet_thread("`on` at screen.rivet:148", function()
		remote_set_team:FireServer(rivet_pack.set_team(i, (seat.team + 1) % 5))
	end, true))

	local function _66()
		if seat.computer then
			local remove = Instance.new("TextButton")
			remove.Text = "Remove"
			remove.Size = UDim2.new(0.18, 0, 1, -6)
			remove.Position = UDim2.new(0.8, 0, 0, 3)
			remove.BackgroundColor3 = rivet_top.BAD
			remove.TextColor3 = TEXT_COLOR
			remove.Parent = frame

			remove.Activated:Connect(rivet_thread("`on` at screen.rivet:161", function()
				remote_remove_computer:FireServer(rivet_pack.remove_computer(i))
			end, true))
		end
	end

	rivet_remake(frame, _66, rivet_shows[26])
	return frame
end

function rivet_top.lobby_text()
	local _67 = lobby.phase
	local _68 = _67[1]

	if _68 == "Lobby" then
		return "Frontier: press Ready to start"
	elseif _68 == "Starting" then
		local at = _67[2]
		return "Starting in " .. rivet_top.clock_to(at, 0)
	elseif _68 == "Playing" then
		return ""
	else
		return "The match is over"
	end
end

function rivet_top.lobby_panel()
	local frame_ = Instance.new("Frame")
	frame_.Name = "Lobby"

	local function _69()
		frame_.Visible = lobby.phase ~= Phase_Playing and lobby.phase ~= Phase_Over
	end

	rivet_follow(frame_, _69, rivet_shows[2], rivet_shows[28])
	frame_.AnchorPoint = Vector2.new(0.5, 0.5)
	frame_.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame_.Size = UDim2.new(0, 420, 0, 420)
	frame_.BackgroundColor3 = PANEL_COLOR
	frame_.BackgroundTransparency = 0.1

	do
		local _70 = Instance.new("UICorner")
		_70.CornerRadius = UDim.new(0, 10)
		_70.Parent = frame_
	end

	label(rivet_top.lobby_text(), UDim2.new(1, -16, 0, 36), UDim2.new(0, 8, 0, 8)).Parent = frame_
	local frame__ = Instance.new("Frame")
	frame__.Position = UDim2.new(0, 8, 0, 52)
	frame__.Size = UDim2.new(1, -16, 0, 290)
	frame__.BackgroundTransparency = 1

	do
		do
			local _71 = Instance.new("UIListLayout")
			_71.Padding = UDim.new(0, 4)
			_71.Parent = frame__
		end

		@native local function _72()
			for i: number, seat: {any} in lobby.seats do
				rivet_top.seat_row(seat, i).Parent = frame__
			end
		end

		rivet_remake(frame__, _72, rivet_shows[2], rivet_shows[29])
	end

	frame__.Parent = frame_
	local ready = Instance.new("TextButton")
	ready.Text = "Ready"
	ready.Position = UDim2.new(0, 8, 1, -60)
	ready.Size = UDim2.new(0.48, -8, 0, 50)
	ready.BackgroundColor3 = GOOD
	ready.TextColor3 = TEXT_COLOR
	ready.TextScaled = true
	ready.Parent = frame_

	ready.Activated:Connect(rivet_thread("`on` at screen.rivet:207", function()
		local me: number
		local it_________________ = Players.LocalPlayer

		if it_________________ ~= nil then
			me = it_________________.UserId
		else
			me = nil
		end

		if me == nil then
			me = 0
		end

		local _73 = lobby.seats
		local _74 = nil

		for _, s: {any} in _73 do
			if s.user == me and not s.computer then
				_74 = s
				break
			end
		end

		local mine_: {any}? = _74
		local _75 = if mine_ ~= nil then mine_.ready else nil

		if _75 == nil then
			_75 = false
		end

		remote_set_ready:FireServer(not _75)
	end, true))

	local computer = Instance.new("TextButton")
	computer.Text = "Add computer"
	computer.Position = UDim2.new(0.52, 0, 1, -60)
	computer.Size = UDim2.new(0.48, -8, 0, 50)
	computer.BackgroundColor3 = PANEL_COLOR
	computer.TextColor3 = TEXT_COLOR
	computer.TextScaled = true
	computer.Parent = frame_

	computer.Activated:Connect(rivet_thread("`on` at screen.rivet:222", function()
		remote_add_computer:FireServer()
	end, true))

	return frame_
end

function rivet_top.results_panel()
	local frame___ = Instance.new("Frame")
	frame___.Name = "Results"

	local function _76()
		frame___.Visible = lobby.phase == Phase_Over
	end

	rivet_follow(frame___, _76, rivet_shows[2], rivet_shows[28])
	frame___.AnchorPoint = Vector2.new(0.5, 0.5)
	frame___.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame___.Size = UDim2.new(0, 640, 0, 360)
	frame___.BackgroundColor3 = PANEL_COLOR

	do
		do
			local _77 = Instance.new("UICorner")
			_77.CornerRadius = UDim.new(0, 10)
			_77.Parent = frame___
		end

		label(`After {rivet_top.clock(outcome.steps * 0.1, 0)}: check number {outcome.check}`, UDim2.new(1, -16, 0, 30), UDim2.new(0, 8, 0, 8)).Parent = frame___
		local frame____ = Instance.new("Frame")
		frame____.Position = UDim2.new(0, 8, 0, 48)
		frame____.Size = UDim2.new(1, -16, 1, -56)
		frame____.BackgroundTransparency = 1

		do
			do
				local _78 = Instance.new("UIListLayout")
				_78.Padding = UDim.new(0, 4)
				_78.Parent = frame____
			end

			label("Side          made  lost  kills  razed  gathered  built", UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, 0)).Parent = frame____

			@native local function _79()
				local function _80(standing: {any}, _81)
					do
						local _82 = Instance.new("TextLabel")

						local function _83(standing: {any})
							_82.Text = `{if standing.won then "WON " else ""}{standing.name}    {standing.made}    {standing.lost}    {standing.kills}    {standing.razed}    {standing.gathered}    {standing.built}`
						end

						_83(standing)
						rivet_field(_81, _83, "built")
						rivet_field(_81, _83, "gathered")
						rivet_field(_81, _83, "kills")
						rivet_field(_81, _83, "lost")
						rivet_field(_81, _83, "made")
						rivet_field(_81, _83, "name")
						rivet_field(_81, _83, "razed")
						rivet_field(_81, _83, "won")
						_82.Size = UDim2.new(1, 0, 0, 28)

						local function _84(standing: {any})
							if standing.won then
								_82.BackgroundColor3 = GOOD
							else
								_82.BackgroundColor3 = PANEL_COLOR
							end
						end

						_84(standing)
						rivet_field(_81, _84, "won")
						_82.TextColor3 = TEXT_COLOR
						_82.TextScaled = true
						_82.Parent = frame____
						rivet_made(_81, _82)
					end
				end

				for _, standing: {any} in outcome.standings do
					rivet_row(standing, _80)
				end
			end

			rivet_rows(frame____, _79, true, "flat", { name = true, team = true, won = true, made = true, lost = true, kills = true, razed = true, gathered = true, built = true }, rivet_shows[3])
		end

		frame____.Parent = frame___
	end

	return frame___
end

function rivet_top.minimap()
	local map = Instance.new("Frame")
	map.Name = "Minimap"

	local function _85()
		map.Visible = rivet_top.playing()
	end

	rivet_follow(map, _85, rivet_shows[2], rivet_shows[28])
	map.Position = UDim2.new(0, 8, 1, -200)
	map.Size = UDim2.new(0, 192, 0, 192)
	map.BackgroundColor3 = rivet_top.GRASS_COLOR

	do
		@native local function _86()
			local function _87(run: {any}, _88)
				do
					local _89 = Instance.new("Frame")

					local function _90(run: {any})
						_89.Position = UDim2.new(run.from / 32, 0, run.row / 32, 0)
					end

					_90(run)
					rivet_field(_88, _90, "from")
					rivet_field(_88, _90, "row")

					local function _91(run: {any})
						_89.Size = UDim2.new(run.count / 32, 0, 0.03125, 0)
					end

					_91(run)
					rivet_field(_88, _91, "count")

					local function _92(run: {any})
						_89.BackgroundColor3 = rivet_top.land_color(run.land)
					end

					_92(run)
					rivet_field(_88, _92, "land")
					_89.BorderSizePixel = 0
					_89.Parent = map
					rivet_made(_88, _89)
				end
			end

			for _, run: {any} in rivet_top.runs do
				rivet_row(run, _87)
			end
		end

		rivet_rows(map, _86, true, "flat", { row = true, from = true, count = true, land = true }, rivet_shows[16])
	end

	local marks = Instance.new("Frame")
	marks.Name = "Marks"
	marks.Size = UDim2.new(1, 0, 1, 0)
	marks.BackgroundTransparency = 1

	do
		@native local function _93()
			local function _94(dot: {any}, _95)
				do
					local _96 = Instance.new("Frame")

					local function _97(dot: {any})
						_96.Position = UDim2.new(dot.x, -2, dot.y, -2)
					end

					_97(dot)
					rivet_field(_95, _97, "x")
					rivet_field(_95, _97, "y")
					_96.Size = UDim2.new(0, 4, 0, 4)

					local function _98(dot: {any})
						_96.BackgroundColor3 = rivet_top.side_color(dot.side)
					end

					_98(dot)
					rivet_field(_95, _98, "side")
					_96.BorderSizePixel = 0
					_96.Parent = marks
					rivet_made(_95, _96)
				end
			end

			for _, dot: {any} in rivet_top.dots do
				rivet_row(dot, _94)
			end
		end

		rivet_rows(marks, _93, true, "flat", { x = true, y = true, side = true }, rivet_shows[17])
		local frame_____ = Instance.new("Frame")
		frame_____.Name = "Camera"

		local function _99()
			frame_____.Position = UDim2.new(rivet_top.focus_x / 512, -height / 2, rivet_top.focus_z / 512, -height / 3)
		end

		rivet_follow(frame_____, _99, rivet_shows[4], rivet_shows[5], rivet_shows[6])

		local function _100()
			frame_____.Size = UDim2.new(0, height, 0, height * 0.66)
		end

		rivet_follow(frame_____, _100, rivet_shows[6])
		frame_____.BackgroundTransparency = 1

		do
			do
				local _101 = Instance.new("UIStroke")
				_101.Color = TEXT_COLOR
				_101.Thickness = 1
				_101.Parent = frame_____
			end
		end

		frame_____.Parent = marks
	end

	marks.Parent = map
	local jump = Instance.new("TextButton")
	jump.Text = ""
	jump.Size = UDim2.new(1, 0, 1, 0)
	jump.BackgroundTransparency = 1
	jump.Parent = marks

	jump.Activated:Connect(rivet_thread("`on` at screen.rivet:292", function()
		local mouse: Vector2 = UserInputService:GetMouseLocation()
		local at: Vector2 = mouse - map.AbsolutePosition
		rivet_top.focus_x = math.clamp(at.X / 192, 0, 1) * 128 * 4
		rivet_show(rivet_shows[4])
		rivet_top.focus_z = math.clamp(at.Y / 192, 0, 1) * 128 * 4
		rivet_show(rivet_shows[5])
	end, true))

	return map
end

@native function rivet_top.selection_text()
	if picked_building ~= 0 then
		local building: {any} = known[picked_building]

		if building == nil then
			return ""
		end

		local view: {any} = building.view

		if not view.done then
			return `{Build_name(view.kind)}: being built, {view.progress * 5}%`
		end

		local _102 = view.jobs

		local function _103(job: {any})
			local _104 = job[1]

			if _104 == "Train" then
				local kind = job[2]
				return Kind_name(kind)
			else
				local tech = job[2]
				return rivet_top.Tech_name(tech)
			end
		end

		local _105 = _103
		local _106 = table.create(#_102)

		for _107, _108 in _102 do
			_106[_107] = _105(_108)
		end

		local queue: {any} = _106

		if #queue == 0 then
			return `{Build_name(view.kind)}: {view.health}% health`
		end

		return `{Build_name(view.kind)}: {view.health}% health. Making {table.concat(queue, ", ")}, the first {view.progress * 5}% done`
	end

	local selected_len: number = #selected

	if selected_len == 0 then
		return "Nothing selected"
	end

	local counts: {any} = {}

	for _, id: number in selected do
		local unit: {any}? = shown[id]

		if unit ~= nil then
			local unit_kind: number = unit.kind
			counts[unit_kind] = (counts[unit_kind] or 0) + 1
		end
	end

	local parts: {any} = {}

	for kind: number = 0, 6 do
		local n: number? = counts[kind]

		if n ~= nil then
			table.insert(parts, `{n} {Kind_name(kind)}`)
		end
	end

	if selected_len == 1 then
		local unit: {any}? = shown[selected[1]]

		if unit ~= nil then
			return `{Kind_name(unit.kind)}: {unit.health}% health`
		end
	end

	return table.concat(parts, ", ")
end

function rivet_top.act_text(act_: {any}, i: number)
	local keys: {any} = {"Q", "W", "E", "R", "A", "S", "D", "F"}
	local cost: {any}? = rivet_top.act_cost(act_)
	local price: string = if cost ~= nil then "\n" .. Cost_text(cost) else ""
	return (keys[i] or rivet_past_end(keys, i)) .. ": " .. rivet_top.act_label(act_) .. price
end

function rivet_top.act_button(i: number)
	local button = Instance.new("TextButton")

	local function _109()
		button.Text = rivet_top.slot_text(i)
	end

	rivet_follow(button, _109, rivet_shows[7], rivet_shows[8], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[20], rivet_shows[30])

	local function _110()
		button.Visible = i <= #rivet_top.acts()
	end

	rivet_follow(button, _110, rivet_shows[7], rivet_shows[8], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[20], rivet_shows[30])
	button.Size = UDim2.new(0, 116, 0, 52)

	local function _111()
		if rivet_top.slot_affordable(i) then
			button.BackgroundColor3 = PANEL_COLOR
		else
			button.BackgroundColor3 = Color3.fromRGB(70, 40, 36)
		end
	end

	rivet_follow(button, _111, rivet_shows[7], rivet_shows[8], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[22], rivet_shows[23], rivet_shows[30])
	button.TextColor3 = TEXT_COLOR
	button.TextScaled = true
	button.AutoButtonColor = true

	do
		do
			local _112 = Instance.new("UICorner")
			_112.CornerRadius = UDim.new(0, 6)
			_112.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:375", function()
		slot_(i)
	end, true))

	return button
end

function rivet_top.slot_text(i: number)
	local list: {any} = rivet_top.acts()

	if i > #list then
		return ""
	end

	return rivet_top.act_text(list[i] or rivet_past_end(list, i), i)
end

function rivet_top.slot_affordable(i: number)
	local list: {any} = rivet_top.acts()

	if i > #list then
		return true
	end

	local cost: {any}? = rivet_top.act_cost(list[i] or rivet_past_end(list, i))

	if cost ~= nil then
		return rivet_top.can_pay(cost)
	else
		return true
	end
end

function rivet_top.panel()
	local frame______ = Instance.new("Frame")
	frame______.Name = "Panel"

	local function _113()
		frame______.Visible = rivet_top.playing()
	end

	rivet_follow(frame______, _113, rivet_shows[2], rivet_shows[28])
	frame______.AnchorPoint = Vector2.new(0.5, 1)
	frame______.Position = UDim2.new(0.5, 96, 1, -8)
	frame______.Size = UDim2.new(0, 520, 0, 170)
	frame______.BackgroundColor3 = PANEL_COLOR
	frame______.BackgroundTransparency = 0.15

	do
		do
			local _114 = Instance.new("UICorner")
			_114.CornerRadius = UDim.new(0, 8)
			_114.Parent = frame______
		end

		label(rivet_top.selection_text(), UDim2.new(1, -16, 0, 24), UDim2.new(0, 8, 0, 6)).Parent = frame______
		local frame_______ = Instance.new("Frame")
		frame_______.Position = UDim2.new(0, 8, 0, 38)
		frame_______.Size = UDim2.new(1, -16, 1, -46)
		frame_______.BackgroundTransparency = 1

		do
			do
				local _115 = Instance.new("UIGridLayout")
				_115.CellSize = UDim2.new(0, 120, 0, 58)
				_115.CellPadding = UDim2.new(0, 4, 0, 4)
				_115.Parent = frame_______
			end

			do
				for i = 1, 8 do
					rivet_top.act_button(i).Parent = frame_______
				end
			end
		end

		frame_______.Parent = frame______
	end

	return frame______
end

function rivet_top.drag_box()
	local from: Vector2 = rivet_top.drag_from or Vector2.new(0, 0)
	local frame________ = Instance.new("Frame")
	frame________.Name = "Drag"

	local function _116()
		frame________.Visible = rivet_top.drag_from ~= nil
	end

	rivet_follow(frame________, _116, rivet_shows[14])

	local function _117()
		frame________.Position = UDim2.new(0, math.min(from.X, rivet_top.drag_to.X), 0, math.min(from.Y, rivet_top.drag_to.Y))
	end

	rivet_follow(frame________, _117, rivet_shows[15])

	local function _118()
		frame________.Size = UDim2.new(0, math.abs(rivet_top.drag_to.X - from.X), 0, math.abs(rivet_top.drag_to.Y - from.Y))
	end

	rivet_follow(frame________, _118, rivet_shows[15])
	frame________.BackgroundColor3 = GOOD
	frame________.BackgroundTransparency = 0.8

	do
		do
			local _119 = Instance.new("UIStroke")
			_119.Color = GOOD
			_119.Thickness = 1
			_119.Parent = frame________
		end
	end

	return frame________
end

do
	local function _120()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:443")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Frontier"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = true

		do
			local frame_________ = Instance.new("Frame")
			frame_________.Name = "Top"

			local function _121()
				frame_________.Visible = rivet_top.playing()
			end

			rivet_follow(frame_________, _121, rivet_shows[2], rivet_shows[28])
			frame_________.Size = UDim2.new(1, 0, 0, 36)
			frame_________.BackgroundColor3 = PANEL_COLOR
			frame_________.BackgroundTransparency = 0.2

			do
				label(rivet_top.top_text(), UDim2.new(1, -16, 1, -8), UDim2.new(0, 8, 0, 4)).Parent = frame_________
			end

			frame_________.Parent = screengui

			do
				local _122 = Instance.new("TextLabel")
				_122.Name = "Hint"
				_122.AutoLocalize = false
				_122.RichText = true

				local function _123()
					if rivet_top.hint ~= "" then
						_122.Text = rivet_rich(rivet_top.hint)
					else
						_122.Text = rivet_top.note
					end
				end

				rivet_follow(_122, _123, rivet_shows[1], rivet_shows[13])

				local function _124()
					_122.Visible = rivet_top.hint ~= "" or rivet_top.note ~= ""
				end

				rivet_follow(_122, _124, rivet_shows[1], rivet_shows[13])
				_122.AnchorPoint = Vector2.new(0.5, 0)
				_122.Position = UDim2.new(0.5, 0, 0, 44)
				_122.Size = UDim2.new(0, 600, 0, 28)
				_122.BackgroundColor3 = PANEL_COLOR
				_122.BackgroundTransparency = 0.3
				_122.TextColor3 = TEXT_COLOR
				_122.TextScaled = true
				_122.Parent = screengui
			end

			do
				local _125 = Instance.new("TextLabel")
				_125.Name = "Out"
				_125.Text = "Your side is out. You can watch until the match ends."

				local function _126()
					_125.Visible = rivet_top.playing() and Commander.record.out
				end

				rivet_follow(_125, _126, rivet_shows[2], rivet_shows[21], rivet_shows[28])
				_125.AnchorPoint = Vector2.new(0.5, 0)
				_125.Position = UDim2.new(0.5, 0, 0, 80)
				_125.Size = UDim2.new(0, 500, 0, 28)
				_125.BackgroundColor3 = rivet_top.BAD
				_125.TextColor3 = TEXT_COLOR
				_125.TextScaled = true
				_125.Parent = screengui
			end

			rivet_top.lobby_panel().Parent = screengui
			rivet_top.results_panel().Parent = screengui
			rivet_top.minimap().Parent = screengui
			rivet_top.panel().Parent = screengui
			rivet_top.drag_box().Parent = screengui
		end

		screengui.Parent = gui

		task.spawn(rivet_every(0.5, rivet_thread("`every` at screen.rivet:482", function()
			local made: {any}? = ground

			if made ~= nil then
				local made_seed: number = made.seed

				if made_seed ~= rivet_top.painted_seed then
					rivet_top.painted_seed = made_seed
					rivet_top.paint_tiles()
				end
			end

			rivet_top.place_dots()
		end, true)))
	end

	_120()
end

return {
	["numbers"] = {
		cell_x = cell_x,
		cell_z = cell_z,
		on_map = on_map,
		Dice = {
			seeded = Dice_seeded,
			roll = Dice_roll,
		},
	},
	["rules"] = {
		Cost = {
			of = rivet_top.Cost_of,
			text = Cost_text,
		},
		Res = {
			Food = 0,
			Wood = 1,
			Gold = 2,
			Stone = 3,
			name = rivet_top.Res_name,
		},
		Kind = {
			Worker = 0,
			Scout = 1,
			Spearman = 2,
			Swordsman = 3,
			Archer = 4,
			Knight = 5,
			Ram = 6,
			name = Kind_name,
			sight = Kind_sight,
			cost = Kind_cost,
		},
		Build = {
			TownCenter = 0,
			House = 1,
			LumberCamp = 2,
			MiningCamp = 3,
			Mill = 4,
			Farm = 5,
			Barracks = 6,
			Range = 7,
			Stable = 8,
			Workshop = 9,
			Blacksmith = 10,
			Tower = 11,
			Wall = 12,
			name = Build_name,
			size = Build_size,
			cost = Build_cost,
			trains = rivet_top.Build_trains,
			researches = rivet_top.Build_researches,
			sight = rivet_top.Build_sight,
			blocks = rivet_top.Build_blocks,
		},
		Tech = {
			Tools = 0,
			Baskets = 1,
			Forging = 2,
			IronCasting = 3,
			Fletching = 4,
			Bodkin = 5,
			Scale = 6,
			ChainMail = 7,
			name = rivet_top.Tech_name,
			cost = Tech_cost,
		},
	},
	["map"] = {
		start_of = start_of,
		res_of = rivet_top.res_of,
		Ground = {
			land_at = Ground_land_at,
			building_at = rivet_top.Ground_building_at,
			free = rivet_top.Ground_free,
			set = Ground_set,
			bare = rivet_top.Ground_bare,
			mark = rivet_top.Ground_mark,
			fits = Ground_fits,
			circle = rivet_top.Ground_circle,
			from_starts = rivet_top.Ground_from_starts,
			scatter = rivet_top.Ground_scatter,
			row = Ground_row,
			make = Ground_make,
		},
	},
	["state"] = {},
	["paths"] = {},
	["sight"] = {},
	["halls"] = {},
	["work"] = {},
	["units"] = {},
	["orders"] = {},
	["computer"] = {},
	["wire"] = {},
	["step"] = {},
	["record"] = {},
	["play"] = {},
	["view"] = {
		home = rivet_top.home,
		ground_at = ground_at,
		mouse_on_ground = rivet_top.mouse_on_ground,
	},
	["look"] = {
		side_color = rivet_top.side_color,
		unit_size = rivet_top.unit_size,
		unit_material = rivet_top.unit_material,
		building_height = rivet_top.building_height,
		building_material = rivet_top.building_material,
	},
	["show"] = {},
	["controls"] = {
		say = say,
		unselect = rivet_top.unselect,
		unselect_building = rivet_top.unselect_building,
		selected_workers = rivet_top.selected_workers,
		corner_under = rivet_top.corner_under,
		can_pay = rivet_top.can_pay,
		acts = rivet_top.acts,
		act_label = rivet_top.act_label,
		act_cost = rivet_top.act_cost,
		do_act = rivet_top.do_act,
		slot = slot_,
	},
}
