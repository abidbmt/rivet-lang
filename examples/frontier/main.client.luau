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
	local map, files, shift = "1 0 2245 3360 2259 30 2260 31 2261 30 2263 34 2264 35 2265 34 2267 47 2268 48 2269 47 2271 102 2272 106 2273 102 2276 111 2278 112 2279 111 2281 169 2282 176 2283 177 2284 176 2285 178 2286 176 2287 179 2288 176 2289 180 2290 176 2291 169 2293 185 2294 201 2295 202 2296 201 2297 203 2298 201 2299 204 2300 201 2301 205 2302 201 2303 185 2306 210 2308 212 2309 213 2310 214 2314 218 2315 214 2317 257 2318 267 2319 268 2320 267 2321 269 2322 267 2323 270 2324 267 2325 271 2326 267 2327 272 2328 267 2329 273 2330 267 2331 274 2332 267 2333 257 2336 332 2337 333 2338 332 2339 334 2340 332 2341 335 2342 332 2343 336 2344 332 2345 257 2348 380 2349 381 2350 380 2351 382 2352 380 2353 383 2354 380 2355 384 2356 380 2357 385 2358 380 2359 386 2360 380 2361 387 2362 380 2363 257 2365 435 2366 451 2367 452 2368 451 2369 453 2370 451 2371 454 2372 451 2373 455 2374 451 2375 456 2376 451 2377 457 2378 451 2379 458 2380 451 2381 459 2382 451 2383 460 2384 451 2385 461 2386 451 2387 462 2388 451 2389 463 2390 451 2391 464 2392 451 2393 435 2396 470 2397 471 2398 470 2399 472 2400 470 2401 473 2402 470 2403 474 2404 470 2405 435 2408 491 2409 492 2410 491 2411 493 2412 491 2413 494 2414 491 2415 495 2416 491 2417 496 2418 491 2419 497 2420 491 2421 498 2422 491 2423 499 2424 491 2425 500 2426 491 2427 435 2430 537 2431 538 2432 537 2433 539 2434 537 2435 540 2436 537 2437 541 2438 537 2439 542 2440 537 2441 543 2442 537 2443 435 2446 548 2447 549 2448 548 2449 550 2450 548 2451 551 2452 548 2453 435 2456 556 2457 557 2458 556 2459 558 2460 556 2461 559 2462 556 2463 560 2464 556 2465 435 2468 566 2469 435 2471 614 2472 625 2473 626 2474 625 2475 627 2476 625 2477 628 2478 625 2479 629 2480 625 2481 630 2482 625 2483 631 2484 625 2485 632 2486 625 2487 633 2488 625 2489 614 2492 658 2493 659 2494 658 2495 660 2496 658 2497 661 2498 658 2499 662 2500 658 2501 663 2502 658 2503 614 2505 794 2506 795 2507 796 2508 795 2509 797 2510 795 2511 798 2512 795 2513 799 2514 795 2515 800 2516 795 2517 801 2518 795 2519 802 2520 795 2521 803 2522 795 2523 794 2525 808 2526 809 2527 808 2529 812 2530 813 2531 814 2532 813 2533 815 2534 813 2535 816 2536 813 2537 817 2538 813 2539 818 2540 813 2541 812 2543 822 2544 823 2545 824 2546 823 2547 825 2548 823 2549 826 2550 823 2551 827 2552 823 2553 828 2554 823 2555 822 2557 832 2558 845 2559 832 2562 853 2563 832 2566 862 2567 863 2570 866 2571 867 2572 866 2574 832 2575 871 2576 872 2579 875 2580 876 2581 877 2582 878 2585 832 2586 895 2587 896 2588 897 2591 832 2592 902 2596 903 2597 904 2598 905 2601 908 2602 909 2603 910 2604 911 2609 832 2610 918 2611 919 2612 920 2613 921 2618 926 2619 921 2621 832 2622 930 2623 931 2624 932 2625 933 2631 832 2632 941 2633 943 2636 944 2637 945 2640 948 2641 945 2643 832 2644 953 2645 954 2647 956 2648 957 2649 958 2650 959 2651 960 2653 962 2654 963 2657 966 2658 967 2662 832 2663 972 2664 973 2668 832 2669 978 2670 987 2671 988 2673 990 2674 991 2675 992 2676 993 2681 998 2682 999 2683 1000 2684 1001 2686 1004 2687 1005 2688 1006 2690 1008 2691 1009 2694 1012 2695 1013 2696 1014 2697 1015 2699 1017 2700 1018 2704 1022 2705 1018 2707 3595 2708 3596 2710 3598 2711 3599 2713 3600 2714 3601 2716 3603 2717 3604 2718 3605 2724 3598 2725 3917 2736 3918 2746 3919 2757 4261 2758 4262 2759 4263 2761 4266 2762 4267 2764 4269 2765 4270 2766 4271 2767 4272 2772 4277 2773 4278 2779 4279 2780 4281 2784 4282 2787 4285 2789 4286 2790 4285 2792 4289 2793 4290 2794 4291 2795 4290 2797 4294 2798 4295 2799 4296 2801 4298 2802 4299 2803 4300 2805 4302 2806 4303 2807 4305 2810 4306 2812 4308 2815 4311 2818 4312 2820 4314 2824 4318 2825 4320 2827 4321 2829 4322 2831 4323 2832 4324 2836 4331 2837 4332 2838 4333 2839 4334 2840 4335 2841 4336 2842 4337 2843 4338 2844 4339 2845 4340 2846 4341 2848 4343 2849 4344 2850 4345 2851 4344 2852 4346 2853 4344 2854 4347 2855 4344 2856 4348 2857 4344 2858 4349 2859 4344 2860 4350 2861 4344 2862 4351 2863 4344 2864 4352 2865 4344 2866 4353 2867 4344 2868 4343 2870 4358 2871 4359 2872 4360 2873 4359 2874 4361 2875 4359 2876 4362 2877 4359 2878 4363 2879 4359 2880 4364 2881 4359 2882 4365 2883 4359 2884 4366 2885 4359 2886 4358 2888 4370 2889 4371 2890 4372 2891 4371 2892 4373 2893 4371 2894 4374 2895 4371 2896 4375 2897 4371 2898 4376 2899 4371 2900 4370 2902 4380 2903 4381 2904 4382 2905 4381 2906 4383 2907 4381 2908 4384 2909 4381 2910 4385 2911 4381 2912 4386 2913 4381 2914 4387 2915 4381 2916 4380 2918 4391 2919 4392 2920 4393 2921 4392 2922 4394 2923 4392 2924 4395 2925 4392 2926 4396 2927 4392 2928 4391 2930 4443 2931 4444 2932 4445 2933 4448 2934 4449 2935 4450 2936 4451 2937 4452 2938 4453 2940 4455 2941 4456 2942 4455 2944 4459 2945 4460 2946 4462 2949 4463 2952 4466 2956 4463 2958 4469 2959 4470 2960 4471 2962 4473 2963 4474 2964 4475 2965 4476 2966 4477 2967 4478 2968 4479 2969 4480 2970 4481 2971 4482 2972 4474 2973 4473 2974 4484 2975 4485 2976 4486 2977 4487 2978 4488 2979 4489 2980 4490 2981 4491 2982 4484 2983 4473 2984 4493 2985 4494 2986 4495 2987 4496 2988 4497 2989 4498 2990 4499 2991 4500 2992 4493 2993 4473 2994 4502 2995 4503 2996 4504 2997 4505 2998 4506 2999 4507 3000 4508 3001 4509 3002 4510 3003 4502 3004 4473 3005 4512 3006 4473 3007 4471 3009 4517 3010 4518 3011 4519 3012 4520 3013 4521 3014 4522 3016 4525 3018 4526 3019 4527 3020 4528 3021 4529 3022 4530 3023 4531 3024 4532 3025 4525 3027 4535 3028 4536 3031 4538 3032 4539 3034 4541 3035 4542 3037 4543 3040 4546 3041 4547 3043 4548 3045 4549 3051 4550 3056 4551 3057 4552 3058 4553 3059 4554 3060 4555 3061 4547 3063 4558 3068 4562 3069 4563 3070 4565 3073 4566 3078 4571 3081 4574 3082 4575 3083 4576 3084 4577 3085 4578 3087 4581 3088 4582 3089 4583 3091 4584 3092 4585 3093 4586 3094 4587 3095 4588 3096 4589 3097 4590 3098 4591 3099 4592 3100 4593 3101 4583 3102 4596 3103 4597 3108 4603 3109 4604 3110 4605 3113 4608 3114 4609 3116 4611 3117 4612 3120 4613 3123 4614 3125 4616 3126 4617 3127 4618 3128 4619 3130 4621 3131 4622 3139 4628 3140 4629 3141 4630 3145 4634 3146 4635 3148 4637 3149 4638 3151 4639 3155 4643 3156 4644 3160 4645 3165 4648 3183 4650 3184 4651 3187 4654 3190 4655 3191 4656 3192 4657 3196 4661 3197 4662 3198 4663 3201 4666 3202 4667 3205 4670 3207 4671 3209 4672 3210 4673 3213 4661 3217 4676 3218 4677 3221 4676 3223 4681 3268 4682 3270 4684 3271 4685 3274 4686 3275 4687 3277 4688 3281 4692 3282 4693 3283 4694 3284 4695 3285 4696 3287 4697 3293 4699 3294 4700 3295 4701 3296 4702 3297 4703 3298 4704 3299 4705 3300 4706 3301 4707 3302 4710 3307 4726 3316 4727 3322 4728 3323 4729 3324 4730 3325 4731 3326 4732 3327 4733 3328 4734 3329 4735 3330 4736 3331 4737 3335 4681 3337 4741 3338 4742 3339 4743 3340 4742 3342 4746 3343 4747 3345 4748 3346 4750 3347 4751 3348 4752 3349 4753 3350 4754 3351 4755 3352 4756 3353 4757 3354 4750 3355 4748 3357 4761 3358 4762 3364 4764 3365 4765 3368 4766 3369 4767 3370 4768 3372 4769 3378 4770 3382 4774 3383 4775 3387 4776 3388 4777 3390 4779 3392 4780 3401 4784 3404 4761 3408 4787 3411 4788 3417 4789 3419 4791 3425 4792 3426 4793 3427 4795 3428 4796 3429 4797 3430 4798 3431 4799 3432 4800 3433 4801 3434 4802 3435 4803 3436 4806 3440 4787 3442 4810 3443 4811 3444 4812 3447 4813 3448 4814 3451 4817 3459 4810 3463 4822 3464 4823 3465 4824 3467 4826 3468 4827 3469 4828 3470 4829 3472 4831 3473 4832 3474 4833 3477 4836 3478 4837 3480 4838 3482 4839 3484 4841 3485 4842 3489 4846 3490 4847 3493 4850 3500 4851 3502 4853 3503 4854 3504 4855 3505 4856 3508 4859 3509 4860 3515 4864 3516 4865 3520 4939 3521 4940 3522 4941 3523 4942 3524 4943 3525 4944 3526 4945 3527 4946 3528 4947 3529 4948 3531 4950 3532 4951 3535 4953 3536 4954 3537 4955 3543 4960 3544 4961 3545 4962 3561 4966 3562 4967 3563 4968 3568 4972 3569 4973 3572 4972 3574 4976 3575 4977 3576 4976 3578 4980 3579 4981 3580 4980 3582 4985 3583 4986 3584 4987 3585 4989 3589 4990 3592 4992 3593 4993 3594 4994 3598 4998 3599 4994 3601 5001 3602 5002 3605 5003 3609 5005 3610 5006 3611 5007 3612 5009 3615 5010 3619 5014 3620 5010 3622 5017 3623 5018 3625 5020 3626 5021 3629 5022 3633 5026 3634 5022 3636 5029 3637 5030 3656 5029 3658 5033 3659 5034 3660 5036 3663 5037 3664 5038 3667 5041 3668 5042 3671 5043 3673 5045 3675 5046 3679 5049 3683 5052 3684 5053 3686 5054 3689 5057 3692 5058 3693 5059 3695 5060 3696 5061 3698 5062 3702 5066 3703 5067 3704 5068 3709 5073 3710 5074 3715 5077 3716 5079 3722 5080 3728 5081 3734 5082 3740 5083 3741 5084 3743 5086 3744 5087 3745 5088 3748 5091 3750 5093 3751 5094 3755 5099 3786 5100 3788 5101 3789 5102 3793 5105 3794 5106 3795 5107 3797 5109 3798 5110 3801 5111 3802 5112 3803 5113 3807 5117 3810 5120 3812 5122 3813 5123 3816 5126 3817 5127 3818 5128 3819 5129 3822 5132 3825 5133 3826 5134 3827 5135 3831 5139 3834 5140 3836 5142 3837 5143 3838 5144 3841 5147 3842 5148 3843 5149 3847 5153 3853 5155 3863 5156 3864 5157 3865 5158 3869 5162 3872 5166 3873 5167 3874 5168 3880 5167 3882 5171 3883 5172 3884 5173 3885 5175 3901 5176 3902 5177 3905 5180 3906 5181 3907 5182 3910 5185 3912 5187 3913 5188 3917 5192 3918 5193 3919 5194 3920 5193 3922 5198 3923 5199 3924 5200 3930 5201 3932 5203 3933 5204 3936 5207 3937 5209 3940 5210 3943 5213 3944 5214 3945 5215 3949 5219 3950 5220 3953 5223 3956 5226 3958 5228 3959 5229 3962 5232 3972 5233 3973 5234 3976 5237 3979 5240 3980 5237 3982 5243 3983 5244 3987 5245 3988 5244 3990 5246 3991 5244 3993 5247 3994 5244 3995 5248 3996 5244 3997 5249 3998 5244 4000 5250 4001 5244 4002 5251 4003 5244 4004 5252 4005 5244 4006 5243 4008 5256 4009 5257 4013 5258 4014 5257 4016 5259 4017 5257 4019 5260 4020 5257 4021 5261 4022 5257 4023 5256 4025 5265 4026 5266 4030 5268 4031 5269 4035 5272 4036 5273 4038 5275 4043 5279 4044 5280 4046 5282 4049 5286 4050 5287 4052 5289 4055 5290 4058 5291 4060 5292 4064 5296 4065 5297 4067 5299 4068 5300 4072 5304 4074 5305 4075 5306 4078 5307 4079 5308 4082 5311 4084 5312 4086 5313 4089 5316 4090 5317 4096 5318 4097 5319 4100 5321 4101 5322 4104 5323 4107 5326 4111 5330 4112 5331 4113 5332 4114 5333 4117 5336 4120 5339 4121 5340 4124 5343 4125 5344 4128 5347 4129 5348 4132 5351 4133 5352 4136 5355 4137 5356 4140 5359 4141 5360 4144 5363 4145 5364 4148 5367 4149 5368 4152 5372 4153 5373 4155 5375 4156 5376 4157 5377 4161 5381 4162 5382 4163 5383 4166 5386 4171 5387 4172 5388 4173 5389 4174 5390 4176 5391 4178 5392 4182 5395 4183 5396 4185 5398 4186 5399 4187 5400 4191 5404 4192 5405 4196 5409 4197 5410 4198 5411 4199 5412 4200 5413 4201 5414 4202 5415 4203 5416 4205 5419 4206 5420 4207 5421 4211 5424 4214 5425 4217 5426 4218 5427 4219 5428 4232 5429 4233 5430 4234 5431 4235 5432 4238 5435 4246 5586 4247 5587 4248 5586 4250 5596 4251 5597 4252 5598 4253 5599 4256 5600 4259 5603 4262 5600 4264 5608 4265 5609 4266 5610 4269 5609 4271 5640 4272 5641 4273 5642 4275 5644 4276 5645 4277 5646 4278 5647 4279 5648 4280 5649 4281 5650 4282 5651 4283 5652 4284 5653 4285 5645 4286 5644 4288 5657 4289 5658 4290 5657 4292 5662 4293 5663 4299 5665 4300 5667 4308 5668 4309 5669 4311 5671 4312 5672 4313 5673 4319 5677 4321 5679 4322 5680 4323 5681 4327 5685 4331 5686 4332 5685 4333 5687 4334 5685 4335 5688 4336 5685 4337 5689 4338 5685 4339 5690 4340 5685 4341 5691 4342 5685 4348 5696 4352 5699 4353 5701 4355 5703 4356 5704 4357 5705 4358 5706 4361 5709 4362 5710 4370 5713 4374 5716 4375 5717 4376 5718 4377 5717 4379 5721 4380 5722 4384 5723 4385 5725 4387 5726 4398 5727 4399 5728 4400 5729 4401 5730 4402 5725 4404 5733 4405 5734 4408 5737 4410 5738 4411 5739 4412 5740 4413 5741 4414 5742 4415 5743 4416 5738 4418 5746 4419 5747 4425 5722 4426 5747 4428 5753 4429 5754 4433 5755 4434 5754 4436 5756 4437 5754 4438 5757 4439 5754 4440 5758 4441 5754 4442 5753 4444 5762 4445 5763 4446 5764 4448 5765 4453 5766 4454 5767 4455 5768 4456 5769 4457 5770 4459 5772 4465 5773 4466 5775 4472 5776 4478 5778 4480 5779 4487 5775 4488 5783 4489 5784 4490 5785 4491 5786 4492 5787 4493 5788 4494 5789 4495 5783 4497 5792 4498 5793 4511 5794 4522 5795 4531 5798 4532 5799 4533 5800 4534 5801 4535 5802 4536 5803 4537 5804 4538 5798 4540 5807 4541 5808 4544 5763 4545 5808 4547 5813 4548 5814 4549 5815 4551 5816 4556 5817 4557 5818 4558 5819 4559 5820 4561 5821 4562 5822 4568 5823 4569 5825 4575 5826 4581 5827 4583 5829 4585 5830 4588 5831 4601 5832 4603 5833 4613 5834 4614 5835 4615 5830 4628 5825 4631 5814 4632 5825 4634 5842 4635 5843 4636 5844 4638 5845 4643 5846 4644 5847 4645 5848 4647 5849 4648 5850 4655 5852 4657 5853 4674 5857 4680 5858 4682 5859 4712 5862 4713 5863 4715 5864 4721 5865 4726 5866 4728 5867 4729 5868 4737 5862 4740 5857 4741 5872 4747 5874 4748 5875 4749 5876 4750 5877 4752 5878 4756 5881 4757 5878 4759 5884 4760 5887 4761 5888 4767 5889 4769 5891 4770 5892 4773 5895 4780 5896 4781 5895 4783 5897 4784 5895 4796 5900 4797 5901 4800 5904 4803 5907 4806 5908 4809 5911 4811 5913 4812 5914 4815 5915 4820 5919 4822 5921 4823 5922 4826 5923 4830 5927 4831 5928 4834 5929 4838 5933 4839 5929 4841 5936 4842 5937 4843 5938 4844 5939 4845 5940 4846 5939 4848 5944 4849 5945 4851 5946 4857 5947 4862 5948 4864 5949 4873 5950 4874 5951 4875 5952 4877 5953 4878 5954 4885 5957 4886 5958 4889 5961 4890 5958 4892 5964 4893 5965 4895 5967 4896 5968 4899 5971 4900 5968 4902 5974 4903 5975 4905 5977 4906 5978 4909 5981 4916 5978 4918 5984 4919 5985 4920 5986 4922 5987 4927 5988 4928 5989 4929 5990 4930 5991 4931 5992 4933 5993 4934 5994 4940 5995 4941 5997 4947 5998 4954 6000 4956 6001 4961 5997 4964 5985 4965 5997 4967 6008 4968 6009 4969 6011 4970 6012 4972 6013 4978 6014 4984 6015 4989 6016 4990 6017 4992 6018 4993 6019 5001 6011 5002 6019 5004 6023 5006 6024 5012 6025 5018 6027 5024 6028 5037 6029 5040 6028 5042 6032 5044 6033 5045 6032 5048 6034 5058 6035 5063 6036 5064 6037 5065 6038 5066 6039 5067 6040 5068 6041 5069 6042 5070 6032 5073 6045 5075 6046 5076 6047 5078 6048 5083 6049 5084 6050 5085 6051 5086 6052 5087 6053 5088 6054 5089 6045 5092 6057 5093 6058 5094 6059 5095 6060 5096 6061 5099 6027 5101 6064 5102 6065 5105 6066 5108 6067 5109 6068 5113 6072 5120 0", {"numbers.rivet", 0, "rules.rivet", 157, "map.rivet", 778, "state.rivet", 1062, "paths.rivet", 1402, "sight.rivet", 1668, "halls.rivet", 1754, "work.rivet", 1937, "units.rivet", 2227, "orders.rivet", 2663, "computer.rivet", 2960, "wire.rivet", 3305, "rivet/note.rivet", 3594, "step.rivet", 3608, "record.rivet", 3823, "play.rivet", 3848, "view.rivet", 4240, "look.rivet", 4326, "show.rivet", 4398, "controls.rivet", 4867, "scale.rivet", 5438, "rivet/time.rivet", 5584, "screen.rivet", 5616, "main.rivet", 6074}, debug.info(1, "l") - 17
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
	rivet_set(), -- tiles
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
		local reach: number = (sight + 4 - 1) // 4

		for dz = -reach, reach do
			for dx = -reach, reach do
				local ax: number = tx + dx
				local az: number = tz + dz

				if ax >= 0 and az >= 0 and ax < 32 and az < 32 and dx * dx + dz * dz <= reach * reach + 1 then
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
end, true))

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

	RunService.RenderStepped:Connect(rivet_thread("`on` at show.rivet:428", @native function()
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

	task.spawn(rivet_every(0.25, rivet_thread("`every` at show.rivet:466", function()
		rivet_top.update_fog()
	end, true)))
end

local selected: {any} = {}
local picked_building: number = 0
rivet_top.placing = nil
rivet_top.charging = false
rivet_top.page = 1
rivet_top.hint = ""
local drag_from: Vector2? = nil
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

@native local function own(unit: {any})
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
		if not own(unit) then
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
		if not own(unit) or table.find(picked, unit.id) ~= nil then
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
		if not own(unit) then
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
	local it_____________: {any}? = ground

	if it_____________ ~= nil then
		land = Ground_land_at(it_____________, cell)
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
	local it______________: {any}? = ground

	if it______________ ~= nil then
		_50 = Ground_fits(it______________, cx, cz, Build_size(kind))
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
		input_Point_aims.pick:Connect(rivet_thread("`on` at controls.rivet:438", function(aim: {any})
			local kind: number? = rivet_top.placing

			if kind ~= nil then
				rivet_top.place_at(kind, aim.at)
				return
			end

			drag_from = UserInputService:GetMouseLocation()
			rivet_show(rivet_shows[14])
			rivet_top.drag_to = drag_from or Vector2.new(0, 0)
			rivet_show(rivet_shows[15])
			rivet_top.pressed_at = aim.at
		end, true))

		input_Point_actions.pick.Released:Connect(rivet_thread("`on` at controls.rivet:449", function()
			local from: Vector2 = drag_from

			if from == nil then
				return
			end

			local to: Vector2 = UserInputService:GetMouseLocation()
			drag_from = nil
			rivet_show(rivet_shows[14])

			if (to - from).Magnitude < 6 then
				local at: vector? = rivet_top.pressed_at

				if at ~= nil then
					rivet_top.pick_at(at)
				end
			else
				rivet_top.pick_box(from, to)
			end
		end, true))

		input_Point_aims.order:Connect(rivet_thread("`on` at controls.rivet:463", function(aim: {any})
			if rivet_top.placing ~= nil then
				rivet_top.placing = nil
				return
			end

			rivet_top.order_at(aim.at)
		end, true))

		input_Keys_actions.slot1.Pressed:Connect(rivet_thread("`on` at controls.rivet:472", function()
			slot_(1)
		end, true))

		input_Keys_actions.slot2.Pressed:Connect(rivet_thread("`on` at controls.rivet:476", function()
			slot_(2)
		end, true))

		input_Keys_actions.slot3.Pressed:Connect(rivet_thread("`on` at controls.rivet:480", function()
			slot_(3)
		end, true))

		input_Keys_actions.slot4.Pressed:Connect(rivet_thread("`on` at controls.rivet:484", function()
			slot_(4)
		end, true))

		input_Keys_actions.slot5.Pressed:Connect(rivet_thread("`on` at controls.rivet:488", function()
			slot_(5)
		end, true))

		input_Keys_actions.slot6.Pressed:Connect(rivet_thread("`on` at controls.rivet:492", function()
			slot_(6)
		end, true))

		input_Keys_actions.slot7.Pressed:Connect(rivet_thread("`on` at controls.rivet:496", function()
			slot_(7)
		end, true))

		input_Keys_actions.slot8.Pressed:Connect(rivet_thread("`on` at controls.rivet:500", function()
			slot_(8)
		end, true))

		input_Keys_actions.idle.Pressed:Connect(rivet_thread("`on` at controls.rivet:505", @native function()
			local idle: {any} = {}

			for _, unit: {any} in shown do
				if own(unit) and unit.kind == 0 and unit.act == 0 then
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

		input_Keys_actions.army.Pressed:Connect(rivet_thread("`on` at controls.rivet:528", @native function()
			local army: {any} = {}

			for id: number, unit: {any} in shown do
				if own(unit) and unit.kind ~= 0 then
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

		RunService.RenderStepped:Connect(rivet_thread("`on` at controls.rivet:552", @native function()
			if drag_from ~= nil then
				rivet_top.drag_to = UserInputService:GetMouseLocation()
				rivet_show(rivet_shows[15])
			end

			local kind: number? = rivet_top.placing

			if kind ~= nil then
				local at: vector? = rivet_top.mouse_on_ground()

				if at ~= nil then
					local cx: number, cz: number = rivet_top.corner_under(kind, at)
					local size: number = Build_size(kind) * 4
					local fits: boolean
					local it_______________: {any}? = ground

					if it_______________ ~= nil then
						fits = Ground_fits(it_______________, cx, cz, Build_size(kind))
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

rivet_top.tiles = {}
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
	local WATER_COLOR: Color3 = rivet_top.WATER_COLOR
	local TREE_COLOR: Color3 = rivet_top.TREE_COLOR
	local GOLD_COLOR: Color3 = rivet_top.GOLD_COLOR
	local STONE_COLOR: Color3 = rivet_top.STONE_COLOR
	local BERRY_COLOR: Color3 = rivet_top.BERRY_COLOR
	local GRASS_COLOR: Color3 = rivet_top.GRASS_COLOR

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

			local _62
			local _63 = most - 1

			if _63 == 1 then
				_62 = WATER_COLOR
			elseif _63 == 2 then
				_62 = TREE_COLOR
			elseif _63 == 3 then
				_62 = GOLD_COLOR
			elseif _63 == 4 then
				_62 = STONE_COLOR
			elseif _63 == 5 then
				_62 = BERRY_COLOR
			else
				_62 = GRASS_COLOR
			end

			table.insert(painted, _62)
		end
	end

	rivet_top.tiles = painted
	rivet_show(rivet_shows[16])
end

@native function rivet_top.place_dots()
	local placed: {any} = {}

	for _, building: {any} in known do
		local view: {any} = building.view
		local size: number = Build_size(view.kind)
		table.insert(placed, rivet_make_Dot((view.cx + size / 2) * 4 / 512, (view.cz + size / 2) * 4 / 512, view.side))
	end

	for _, unit: {any} in shown do
		local _64 = math.round(unit.to_x / 8) * 8
		if _64 * 0 ~= 0 then rivet_whole("math.round") end
		local _65 = _64 / 512
		local _66 = math.round(unit.to_z / 8) * 8
		if _66 * 0 ~= 0 then rivet_whole("math.round") end
		table.insert(placed, rivet_make_Dot(_65, _66 / 512, unit.side))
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

	local function _67()
		local seat_team: number = seat.team

		if seat_team == 0 then
			team.Text = "No team"
		else
			team.Text = `Team {seat_team}`
		end
	end

	rivet_follow(team, _67, rivet_shows[27])
	team.Size = UDim2.new(0.22, 0, 1, -6)
	team.Position = UDim2.new(0.56, 0, 0, 3)
	team.BackgroundColor3 = PANEL_COLOR
	team.TextColor3 = TEXT_COLOR
	team.Parent = frame

	team.Activated:Connect(rivet_thread("`on` at screen.rivet:117", function()
		remote_set_team:FireServer(rivet_pack.set_team(i, (seat.team + 1) % 5))
	end, true))

	local function _68()
		if seat.computer then
			local remove = Instance.new("TextButton")
			remove.Text = "Remove"
			remove.Size = UDim2.new(0.18, 0, 1, -6)
			remove.Position = UDim2.new(0.8, 0, 0, 3)
			remove.BackgroundColor3 = rivet_top.BAD
			remove.TextColor3 = TEXT_COLOR
			remove.Parent = frame

			remove.Activated:Connect(rivet_thread("`on` at screen.rivet:130", function()
				remote_remove_computer:FireServer(rivet_pack.remove_computer(i))
			end, true))
		end
	end

	rivet_remake(frame, _68, rivet_shows[26])
	return frame
end

function rivet_top.lobby_text()
	local _69 = lobby.phase
	local _70 = _69[1]

	if _70 == "Lobby" then
		return "Frontier: press Ready to start"
	elseif _70 == "Starting" then
		local at = _69[2]
		return "Starting in " .. rivet_top.clock_to(at, 0)
	elseif _70 == "Playing" then
		return ""
	else
		return "The match is over"
	end
end

function rivet_top.lobby_panel()
	local frame_ = Instance.new("Frame")
	frame_.Name = "Lobby"

	local function _71()
		frame_.Visible = lobby.phase ~= Phase_Playing and lobby.phase ~= Phase_Over
	end

	rivet_follow(frame_, _71, rivet_shows[2], rivet_shows[28])
	frame_.AnchorPoint = Vector2.new(0.5, 0.5)
	frame_.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame_.Size = UDim2.new(0, 420, 0, 420)
	frame_.BackgroundColor3 = PANEL_COLOR
	frame_.BackgroundTransparency = 0.1

	do
		local _72 = Instance.new("UICorner")
		_72.CornerRadius = UDim.new(0, 10)
		_72.Parent = frame_
	end

	label(rivet_top.lobby_text(), UDim2.new(1, -16, 0, 36), UDim2.new(0, 8, 0, 8)).Parent = frame_
	local frame__ = Instance.new("Frame")
	frame__.Position = UDim2.new(0, 8, 0, 52)
	frame__.Size = UDim2.new(1, -16, 0, 290)
	frame__.BackgroundTransparency = 1

	do
		do
			local _73 = Instance.new("UIListLayout")
			_73.Padding = UDim.new(0, 4)
			_73.Parent = frame__
		end

		@native local function _74()
			for i: number, seat: {any} in lobby.seats do
				rivet_top.seat_row(seat, i).Parent = frame__
			end
		end

		rivet_remake(frame__, _74, rivet_shows[2], rivet_shows[29])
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

	ready.Activated:Connect(rivet_thread("`on` at screen.rivet:176", function()
		local me: number
		local it________________ = Players.LocalPlayer

		if it________________ ~= nil then
			me = it________________.UserId
		else
			me = nil
		end

		if me == nil then
			me = 0
		end

		local _75 = lobby.seats
		local _76 = nil

		for _, s: {any} in _75 do
			if s.user == me and not s.computer then
				_76 = s
				break
			end
		end

		local mine_: {any}? = _76
		local _77 = if mine_ ~= nil then mine_.ready else nil

		if _77 == nil then
			_77 = false
		end

		remote_set_ready:FireServer(not _77)
	end, true))

	local computer = Instance.new("TextButton")
	computer.Text = "Add computer"
	computer.Position = UDim2.new(0.52, 0, 1, -60)
	computer.Size = UDim2.new(0.48, -8, 0, 50)
	computer.BackgroundColor3 = PANEL_COLOR
	computer.TextColor3 = TEXT_COLOR
	computer.TextScaled = true
	computer.Parent = frame_

	computer.Activated:Connect(rivet_thread("`on` at screen.rivet:191", function()
		remote_add_computer:FireServer()
	end, true))

	return frame_
end

function rivet_top.results_panel()
	local frame___ = Instance.new("Frame")
	frame___.Name = "Results"

	local function _78()
		frame___.Visible = lobby.phase == Phase_Over
	end

	rivet_follow(frame___, _78, rivet_shows[2], rivet_shows[28])
	frame___.AnchorPoint = Vector2.new(0.5, 0.5)
	frame___.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame___.Size = UDim2.new(0, 640, 0, 360)
	frame___.BackgroundColor3 = PANEL_COLOR

	do
		do
			local _79 = Instance.new("UICorner")
			_79.CornerRadius = UDim.new(0, 10)
			_79.Parent = frame___
		end

		label(`After {rivet_top.clock(outcome.steps * 0.1, 0)}: check number {outcome.check}`, UDim2.new(1, -16, 0, 30), UDim2.new(0, 8, 0, 8)).Parent = frame___
		local frame____ = Instance.new("Frame")
		frame____.Position = UDim2.new(0, 8, 0, 48)
		frame____.Size = UDim2.new(1, -16, 1, -56)
		frame____.BackgroundTransparency = 1

		do
			do
				local _80 = Instance.new("UIListLayout")
				_80.Padding = UDim.new(0, 4)
				_80.Parent = frame____
			end

			label("Side          made  lost  kills  razed  gathered  built", UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, 0)).Parent = frame____

			@native local function _81()
				local function _82(standing: {any}, _83)
					do
						local _84 = Instance.new("TextLabel")

						local function _85(standing: {any})
							_84.Text = `{if standing.won then "WON " else ""}{standing.name}    {standing.made}    {standing.lost}    {standing.kills}    {standing.razed}    {standing.gathered}    {standing.built}`
						end

						_85(standing)
						rivet_field(_83, _85, "built")
						rivet_field(_83, _85, "gathered")
						rivet_field(_83, _85, "kills")
						rivet_field(_83, _85, "lost")
						rivet_field(_83, _85, "made")
						rivet_field(_83, _85, "name")
						rivet_field(_83, _85, "razed")
						rivet_field(_83, _85, "won")
						_84.Size = UDim2.new(1, 0, 0, 28)

						local function _86(standing: {any})
							if standing.won then
								_84.BackgroundColor3 = GOOD
							else
								_84.BackgroundColor3 = PANEL_COLOR
							end
						end

						_86(standing)
						rivet_field(_83, _86, "won")
						_84.TextColor3 = TEXT_COLOR
						_84.TextScaled = true
						_84.Parent = frame____
						rivet_made(_83, _84)
					end
				end

				for _, standing: {any} in outcome.standings do
					rivet_row(standing, _82)
				end
			end

			rivet_rows(frame____, _81, true, "flat", { name = true, team = true, won = true, made = true, lost = true, kills = true, razed = true, gathered = true, built = true }, rivet_shows[3])
		end

		frame____.Parent = frame___
	end

	return frame___
end

function rivet_top.minimap()
	local map = Instance.new("Frame")
	map.Name = "Minimap"

	local function _87()
		map.Visible = rivet_top.playing()
	end

	rivet_follow(map, _87, rivet_shows[2], rivet_shows[28])
	map.Position = UDim2.new(0, 8, 1, -200)
	map.Size = UDim2.new(0, 192, 0, 192)
	map.BackgroundColor3 = rivet_top.FOG_COLOR

	do
		do
			local _88 = Instance.new("UIGridLayout")
			_88.CellSize = UDim2.new(0.03125, 0, 0.03125, 0)
			_88.CellPadding = UDim2.new(0, 0, 0, 0)
			_88.Parent = map
		end

		@native local function _89()
			local function _90(color: Color3, _91)
				do
					local _92 = Instance.new("Frame")
					_92.BackgroundColor3 = color
					_92.BorderSizePixel = 0
					_92.Parent = map
					rivet_made(_91, _92)
				end
			end

			for _, color: Color3 in rivet_top.tiles do
				rivet_row(color, _90)
			end
		end

		rivet_rows(map, _89, true, "deep", nil, rivet_shows[16])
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

	jump.Activated:Connect(rivet_thread("`on` at screen.rivet:258", function()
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

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:341", function()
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
	local from: Vector2 = drag_from or Vector2.new(0, 0)
	local frame________ = Instance.new("Frame")
	frame________.Name = "Drag"

	local function _116()
		frame________.Visible = drag_from ~= nil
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

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:409")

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

		task.spawn(rivet_every(0.5, rivet_thread("`every` at screen.rivet:448", function()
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
