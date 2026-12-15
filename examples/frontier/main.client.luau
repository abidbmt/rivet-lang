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
	local map, files, shift = "1 0 2460 3540 2474 7 2475 8 2476 9 2479 12 2480 13 2481 14 2483 16 2484 17 2485 18 2486 19 2491 207 2492 208 2493 207 2495 211 2496 212 2497 211 2499 224 2500 225 2501 224 2503 279 2504 283 2505 279 2508 288 2510 289 2511 288 2513 346 2514 353 2515 354 2516 353 2517 355 2518 353 2519 356 2520 353 2521 357 2522 353 2523 346 2525 362 2526 378 2527 379 2528 378 2529 380 2530 378 2531 381 2532 378 2533 382 2534 378 2535 362 2538 387 2540 389 2541 390 2542 391 2546 395 2547 391 2549 434 2550 444 2551 445 2552 444 2553 446 2554 444 2555 447 2556 444 2557 448 2558 444 2559 449 2560 444 2561 450 2562 444 2563 451 2564 444 2565 434 2568 509 2569 510 2570 509 2571 511 2572 509 2573 512 2574 509 2575 513 2576 509 2577 434 2580 557 2581 558 2582 557 2583 559 2584 557 2585 560 2586 557 2587 561 2588 557 2589 562 2590 557 2591 563 2592 557 2593 564 2594 557 2595 434 2597 612 2598 628 2599 629 2600 628 2601 630 2602 628 2603 631 2604 628 2605 632 2606 628 2607 633 2608 628 2609 634 2610 628 2611 635 2612 628 2613 636 2614 628 2615 637 2616 628 2617 638 2618 628 2619 639 2620 628 2621 640 2622 628 2623 641 2624 628 2625 612 2628 647 2629 648 2630 647 2631 649 2632 647 2633 650 2634 647 2635 651 2636 647 2637 612 2640 668 2641 669 2642 668 2643 670 2644 668 2645 671 2646 668 2647 672 2648 668 2649 673 2650 668 2651 674 2652 668 2653 675 2654 668 2655 676 2656 668 2657 677 2658 668 2659 612 2662 714 2663 715 2664 714 2665 716 2666 714 2667 717 2668 714 2669 718 2670 714 2671 719 2672 714 2673 720 2674 714 2675 612 2678 725 2679 726 2680 725 2681 727 2682 725 2683 728 2684 725 2685 612 2688 733 2689 734 2690 733 2691 735 2692 733 2693 736 2694 733 2695 737 2696 733 2697 612 2700 743 2701 612 2703 791 2704 802 2705 803 2706 802 2707 804 2708 802 2709 805 2710 802 2711 806 2712 802 2713 807 2714 802 2715 808 2716 802 2717 809 2718 802 2719 810 2720 802 2721 791 2724 835 2725 836 2726 835 2727 837 2728 835 2729 838 2730 835 2731 839 2732 835 2733 840 2734 835 2735 791 2737 971 2738 972 2739 973 2740 972 2741 974 2742 972 2743 975 2744 972 2745 976 2746 972 2747 977 2748 972 2749 978 2750 972 2751 979 2752 972 2753 980 2754 972 2755 971 2757 985 2758 986 2759 985 2761 989 2762 990 2763 991 2764 990 2765 992 2766 990 2767 993 2768 990 2769 994 2770 990 2771 995 2772 990 2773 989 2775 999 2776 1000 2777 1001 2778 1000 2779 1002 2780 1000 2781 1003 2782 1000 2783 1004 2784 1000 2785 1005 2786 1000 2787 999 2789 1009 2790 1022 2791 1009 2794 1030 2795 1009 2798 1039 2799 1040 2802 1043 2803 1044 2804 1043 2806 1009 2807 1048 2808 1049 2811 1052 2812 1053 2813 1054 2814 1055 2817 1009 2818 1072 2819 1073 2820 1074 2823 1009 2824 1079 2828 1080 2829 1081 2830 1082 2833 1085 2834 1086 2835 1087 2836 1088 2841 1009 2842 1095 2843 1096 2844 1097 2845 1098 2850 1103 2851 1098 2853 1009 2854 1107 2855 1108 2856 1109 2857 1110 2863 1009 2864 1118 2865 1120 2868 1121 2869 1122 2872 1125 2873 1122 2875 1009 2876 1130 2877 1131 2879 1133 2880 1134 2881 1135 2882 1136 2883 1137 2885 1139 2886 1140 2889 1143 2890 1144 2894 1009 2895 1149 2896 1150 2900 1009 2901 1155 2902 1164 2903 1165 2905 1167 2906 1168 2907 1169 2908 1170 2913 1175 2914 1176 2915 1177 2916 1178 2918 1181 2919 1182 2920 1183 2922 1185 2923 1186 2926 1189 2927 1190 2928 1191 2929 1192 2931 1194 2932 1195 2936 1199 2937 1195 2939 3775 2940 3776 2942 3778 2943 3779 2945 3780 2946 3781 2948 3783 2949 3784 2950 3785 2956 3778 2957 4097 2968 4098 2978 4099 2989 4441 2990 4442 2991 4443 2993 4446 2994 4447 2996 4449 2997 4450 2998 4451 2999 4452 3004 4457 3005 4458 3011 4459 3012 4461 3016 4462 3019 4465 3021 4466 3022 4465 3024 4469 3025 4470 3026 4471 3027 4470 3029 4474 3030 4475 3031 4476 3033 4478 3034 4479 3035 4480 3037 4482 3038 4483 3039 4485 3042 4486 3044 4488 3047 4491 3050 4492 3052 4494 3056 4498 3057 4500 3059 4501 3061 4502 3063 4503 3064 4504 3068 4517 3069 4518 3070 4519 3071 4520 3072 4521 3073 4522 3074 4523 3075 4524 3076 4525 3077 4526 3078 4527 3080 4529 3081 4530 3082 4531 3083 4530 3084 4532 3085 4530 3086 4533 3087 4530 3088 4534 3089 4530 3090 4535 3091 4530 3092 4536 3093 4530 3094 4537 3095 4530 3096 4538 3097 4530 3098 4539 3099 4530 3100 4529 3102 4544 3103 4545 3104 4546 3105 4545 3106 4547 3107 4545 3108 4548 3109 4545 3110 4549 3111 4545 3112 4550 3113 4545 3114 4551 3115 4545 3116 4552 3117 4545 3118 4544 3120 4556 3121 4557 3122 4558 3123 4557 3124 4559 3125 4557 3126 4560 3127 4557 3128 4561 3129 4557 3130 4562 3131 4557 3132 4556 3134 4566 3135 4567 3136 4568 3137 4567 3138 4569 3139 4567 3140 4570 3141 4567 3142 4571 3143 4567 3144 4572 3145 4567 3146 4573 3147 4567 3148 4566 3150 4577 3151 4578 3152 4579 3153 4578 3154 4580 3155 4578 3156 4581 3157 4578 3158 4582 3159 4578 3160 4577 3162 4629 3163 4630 3164 4631 3165 4634 3166 4635 3167 4636 3168 4637 3169 4638 3170 4639 3172 4641 3173 4642 3174 4641 3176 4645 3177 4646 3178 4648 3181 4649 3184 4652 3188 4649 3190 4655 3191 4656 3192 4657 3194 4659 3195 4660 3196 4661 3197 4662 3198 4663 3199 4664 3200 4665 3201 4666 3202 4667 3203 4668 3204 4660 3205 4659 3206 4670 3207 4671 3208 4672 3209 4673 3210 4674 3211 4675 3212 4676 3213 4677 3214 4670 3215 4659 3216 4679 3217 4680 3218 4681 3219 4682 3220 4683 3221 4684 3222 4685 3223 4686 3224 4679 3225 4659 3226 4688 3227 4689 3228 4690 3229 4691 3230 4692 3231 4693 3232 4694 3233 4695 3234 4696 3235 4688 3236 4659 3237 4698 3238 4659 3239 4657 3241 4703 3242 4704 3243 4705 3244 4706 3245 4707 3246 4708 3248 4711 3250 4712 3251 4713 3252 4714 3253 4715 3254 4716 3255 4717 3256 4718 3257 4711 3259 4721 3260 4722 3263 4724 3264 4725 3266 4727 3267 4728 3269 4729 3272 4732 3273 4733 3275 4734 3277 4735 3283 4736 3288 4737 3289 4738 3290 4739 3291 4740 3292 4741 3293 4733 3295 4744 3300 4748 3301 4749 3302 4751 3305 4752 3309 4757 3310 4758 3314 4762 3317 4765 3318 4766 3319 4767 3320 4768 3321 4769 3323 4772 3324 4773 3325 4774 3327 4775 3328 4776 3329 4777 3330 4778 3331 4779 3332 4780 3333 4781 3334 4782 3335 4783 3336 4784 3337 4774 3338 4787 3339 4788 3342 4791 3343 4792 3348 4798 3349 4799 3350 4800 3353 4803 3354 4804 3356 4806 3357 4807 3360 4808 3363 4809 3365 4811 3366 4812 3367 4813 3368 4814 3370 4816 3371 4817 3379 4823 3380 4824 3381 4825 3385 4829 3386 4830 3388 4832 3389 4833 3391 4834 3395 4838 3396 4839 3400 4840 3405 4843 3423 4845 3424 4846 3427 4849 3430 4850 3431 4851 3432 4852 3436 4856 3437 4857 3438 4858 3441 4861 3442 4862 3445 4865 3447 4866 3449 4867 3450 4868 3453 4856 3457 4871 3458 4872 3461 4871 3463 4876 3508 4877 3510 4879 3511 4880 3514 4881 3515 4882 3517 4883 3521 4887 3522 4888 3523 4889 3524 4890 3525 4891 3527 4892 3533 4894 3534 4895 3535 4896 3536 4897 3537 4898 3538 4899 3539 4900 3540 4901 3541 4902 3542 4905 3547 4921 3556 4922 3562 4923 3563 4924 3564 4925 3565 4926 3566 4927 3567 4928 3568 4929 3569 4930 3570 4931 3571 4932 3575 4876 3577 4936 3578 4937 3579 4938 3580 4937 3582 4941 3583 4942 3585 4943 3586 4945 3587 4946 3588 4947 3589 4948 3590 4949 3591 4950 3592 4951 3593 4952 3594 4945 3595 4943 3597 4956 3598 4957 3604 4959 3605 4960 3608 4961 3609 4962 3610 4963 3612 4964 3618 4965 3622 4969 3623 4970 3627 4971 3628 4972 3630 4974 3632 4975 3641 4979 3644 4956 3648 4982 3651 4983 3657 4984 3659 4986 3665 4987 3666 4988 3667 4990 3668 4991 3669 4992 3670 4993 3671 4994 3672 4995 3673 4996 3674 4997 3675 4998 3676 5001 3680 4982 3682 5005 3683 5006 3684 5007 3687 5008 3688 5009 3691 5012 3699 5005 3703 5017 3704 5018 3705 5019 3707 5021 3708 5022 3709 5023 3710 5024 3712 5026 3713 5027 3714 5028 3717 5031 3718 5032 3720 5033 3722 5034 3724 5036 3725 5037 3729 5041 3730 5042 3733 5045 3740 5046 3742 5048 3743 5049 3744 5050 3745 5051 3748 5054 3749 5055 3755 5059 3756 5060 3762 5134 3763 5135 3764 5136 3765 5137 3766 5138 3767 5139 3768 5140 3769 5141 3770 5142 3771 5143 3773 5145 3774 5146 3777 5148 3778 5149 3779 5150 3785 5155 3786 5156 3787 5157 3803 5161 3804 5162 3805 5163 3810 5167 3811 5168 3814 5167 3816 5171 3817 5172 3818 5171 3820 5175 3821 5176 3822 5175 3824 5180 3825 5181 3826 5182 3827 5184 3831 5185 3834 5187 3835 5188 3836 5189 3840 5193 3841 5189 3843 5196 3844 5197 3847 5198 3851 5200 3852 5201 3853 5202 3854 5204 3857 5205 3861 5209 3862 5205 3864 5212 3865 5213 3867 5215 3868 5216 3871 5217 3875 5221 3876 5217 3878 5224 3879 5225 3898 5224 3900 5228 3901 5229 3902 5231 3905 5232 3906 5233 3909 5236 3910 5237 3913 5238 3915 5240 3917 5241 3921 5244 3925 5247 3926 5248 3928 5249 3931 5252 3934 5253 3935 5254 3937 5255 3938 5256 3940 5257 3944 5261 3945 5262 3946 5263 3951 5268 3952 5269 3957 5272 3958 5274 3964 5275 3970 5276 3976 5277 3982 5278 3983 5279 3985 5281 3986 5282 3987 5283 3990 5286 3992 5288 3993 5289 3997 5294 4028 5295 4030 5296 4031 5297 4035 5301 4036 5302 4049 5303 4051 5304 4052 5305 4053 5304 4055 5309 4056 5310 4062 5311 4063 5312 4066 5314 4067 5315 4070 5316 4073 5319 4077 5323 4078 5324 4079 5325 4081 5327 4082 5328 4085 5329 4086 5330 4087 5331 4091 5335 4094 5338 4096 5340 4097 5341 4100 5344 4101 5345 4102 5346 4103 5347 4106 5350 4109 5351 4110 5352 4111 5353 4115 5357 4118 5358 4120 5360 4121 5361 4122 5362 4125 5365 4126 5366 4127 5367 4131 5371 4137 5373 4147 5374 4148 5375 4149 5376 4153 5380 4156 5384 4157 5385 4158 5386 4164 5385 4166 5389 4167 5390 4168 5391 4169 5393 4185 5394 4186 5395 4189 5398 4190 5399 4191 5400 4194 5403 4196 5405 4197 5406 4201 5410 4202 5411 4203 5412 4204 5411 4206 5416 4207 5417 4208 5418 4214 5419 4216 5421 4217 5422 4220 5425 4221 5427 4224 5428 4227 5431 4228 5432 4229 5433 4233 5437 4234 5438 4237 5441 4240 5444 4242 5446 4243 5447 4246 5450 4256 5451 4257 5452 4260 5455 4263 5458 4264 5455 4266 5461 4267 5462 4271 5463 4272 5462 4274 5464 4275 5462 4277 5465 4278 5462 4279 5466 4280 5462 4281 5467 4282 5462 4284 5468 4285 5462 4286 5469 4287 5462 4288 5470 4289 5462 4290 5461 4292 5474 4293 5475 4297 5476 4298 5475 4300 5477 4301 5475 4303 5478 4304 5475 4305 5479 4306 5475 4307 5474 4309 5483 4310 5484 4314 5486 4315 5487 4319 5490 4320 5491 4322 5493 4327 5497 4328 5498 4330 5500 4333 5504 4334 5505 4336 5507 4339 5508 4342 5509 4344 5510 4348 5514 4349 5515 4351 5517 4352 5518 4356 5522 4358 5523 4359 5524 4361 5526 4362 5527 4365 5530 4368 5531 4369 5532 4372 5535 4373 5536 4375 5537 4378 5540 4379 5541 4382 5544 4383 5545 4384 5546 4387 5549 4388 5550 4389 5551 4392 5554 4395 5557 4396 5558 4399 5561 4400 5562 4403 5565 4404 5566 4407 5569 4408 5570 4411 5573 4412 5574 4415 5577 4416 5578 4419 5581 4420 5582 4423 5585 4424 5586 4427 5590 4428 5591 4430 5593 4431 5594 4432 5595 4436 5599 4437 5600 4438 5601 4441 5604 4446 5605 4447 5606 4448 5607 4449 5608 4451 5609 4453 5610 4457 5613 4458 5614 4460 5616 4461 5617 4462 5618 4466 5622 4467 5623 4471 5627 4472 5628 4473 5629 4474 5630 4475 5631 4476 5632 4477 5633 4478 5634 4480 5637 4481 5638 4482 5639 4485 5642 4486 5643 4490 5647 4493 5648 4496 5649 4497 5650 4498 5651 4511 5652 4512 5653 4513 5654 4514 5655 4517 5658 4525 5809 4526 5810 4527 5809 4529 5819 4530 5820 4531 5821 4532 5822 4535 5823 4538 5826 4541 5823 4543 5831 4544 5832 4545 5833 4548 5832 4550 5870 4551 5871 4552 5872 4554 5874 4555 5875 4556 5876 4557 5877 4558 5878 4559 5879 4560 5880 4561 5881 4562 5882 4563 5883 4564 5875 4565 5874 4567 5887 4568 5888 4569 5887 4571 5892 4572 5893 4578 5895 4580 5897 4581 5898 4582 5899 4584 5901 4585 5902 4586 5903 4592 5907 4594 5909 4595 5910 4596 5911 4600 5915 4601 5916 4603 5918 4604 5919 4605 5920 4608 5922 4613 5927 4617 5930 4618 5931 4619 5932 4620 5931 4621 5933 4622 5931 4623 5934 4624 5931 4625 5935 4626 5931 4627 5936 4628 5931 4629 5937 4630 5931 4631 5930 4633 5941 4634 5943 4636 5945 4637 5946 4638 5947 4639 5948 4642 5952 4644 5954 4645 5955 4648 5956 4651 5957 4654 5959 4655 5960 4658 5963 4659 5964 4662 5967 4666 5970 4667 5971 4668 5972 4669 5971 4671 5975 4672 5976 4676 5977 4677 5979 4679 5980 4690 5981 4691 5982 4692 5983 4693 5984 4694 5979 4696 5987 4697 5988 4700 5991 4702 5992 4703 5993 4704 5994 4705 5995 4706 5996 4707 5997 4708 5992 4710 6000 4711 6001 4717 5976 4718 6001 4720 6007 4721 6008 4725 6009 4726 6008 4728 6010 4729 6008 4730 6011 4731 6008 4732 6012 4733 6008 4734 6007 4736 6016 4737 6017 4738 6018 4740 6019 4745 6020 4746 6021 4747 6022 4748 6023 4749 6024 4751 6026 4757 6027 4758 6029 4764 6030 4770 6032 4772 6033 4779 6029 4780 6037 4781 6038 4782 6039 4783 6040 4784 6041 4785 6042 4786 6043 4787 6037 4789 6046 4790 6047 4803 6048 4814 6049 4823 6052 4824 6053 4825 6054 4826 6055 4827 6056 4828 6057 4829 6058 4830 6052 4832 6061 4833 6062 4836 6017 4837 6062 4839 6067 4840 6068 4841 6069 4843 6070 4848 6071 4849 6072 4850 6073 4851 6074 4853 6075 4854 6076 4860 6077 4861 6079 4867 6080 4873 6081 4875 6083 4877 6084 4880 6085 4893 6086 4895 6087 4905 6088 4906 6089 4907 6084 4920 6079 4923 6068 4924 6079 4926 6096 4927 6097 4928 6098 4930 6099 4935 6100 4936 6101 4937 6102 4939 6103 4940 6104 4942 6105 4945 6106 4953 6107 4960 6108 4966 6109 4967 6105 4980 6114 4986 6115 4988 6116 5018 6119 5019 6120 5021 6121 5027 6122 5032 6123 5034 6124 5035 6125 5043 6119 5046 6114 5047 6129 5053 6131 5054 6132 5055 6133 5056 6134 5058 6135 5062 6138 5063 6135 5065 6141 5066 6144 5067 6145 5073 6146 5075 6148 5076 6149 5079 6152 5086 6153 5087 6152 5089 6154 5090 6152 5102 6157 5103 6158 5106 6161 5109 6164 5112 6165 5115 6168 5117 6170 5118 6171 5121 6172 5126 6176 5128 6178 5129 6179 5132 6180 5136 6184 5137 6185 5140 6186 5144 6190 5145 6186 5147 6193 5148 6194 5149 6195 5150 6196 5151 6197 5152 6196 5154 6201 5155 6202 5157 6203 5163 6204 5168 6205 5170 6206 5179 6207 5180 6208 5181 6209 5183 6210 5184 6211 5191 6214 5192 6215 5195 6218 5196 6215 5198 6221 5199 6222 5201 6224 5202 6225 5205 6228 5206 6225 5208 6231 5209 6232 5211 6234 5212 6235 5215 6238 5222 6235 5224 6241 5225 6242 5226 6243 5228 6244 5233 6245 5234 6246 5235 6247 5236 6248 5237 6249 5239 6250 5240 6251 5246 6252 5247 6254 5253 6255 5260 6257 5262 6258 5267 6254 5270 6242 5271 6254 5273 6265 5274 6266 5275 6268 5276 6269 5278 6270 5284 6271 5290 6272 5295 6273 5296 6274 5298 6275 5299 6276 5307 6268 5308 6276 5310 6280 5312 6281 5318 6282 5324 6284 5330 6285 5343 6286 5346 6285 5348 6289 5350 6290 5351 6289 5354 6291 5364 6292 5369 6293 5370 6294 5371 6295 5372 6296 5373 6297 5374 6298 5375 6299 5376 6289 5379 6302 5381 6303 5382 6304 5384 6305 5389 6306 5390 6307 5391 6308 5392 6309 5393 6310 5394 6311 5395 6302 5398 6314 5399 6315 5400 6316 5401 6317 5402 6318 5405 6284 5407 6321 5408 6322 5411 6323 5414 6324 5415 6325 5419 6329 5428 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "numbers.rivet", 177, "rules.rivet", 334, "map.rivet", 955, "state.rivet", 1239, "paths.rivet", 1579, "sight.rivet", 1848, "halls.rivet", 1934, "work.rivet", 2117, "units.rivet", 2407, "orders.rivet", 2843, "computer.rivet", 3140, "wire.rivet", 3485, "rivet/note.rivet", 3774, "step.rivet", 3788, "record.rivet", 4003, "play.rivet", 4028, "view.rivet", 4420, "look.rivet", 4506, "show.rivet", 4584, "controls.rivet", 5062, "scale.rivet", 5661, "rivet/time.rivet", 5807, "screen.rivet", 5839, "main.rivet", 6331}, debug.info(1, "l") - 17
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

function rivet_top.every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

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

@native function rivet_top.Cost_text(self: {any})
	local parts: {any} = {}

	for res: number = 0, 3 do
		if rivet_top.Cost_of(self, res) > 0 then
			table.insert(parts, `{rivet_top.Cost_of(self, res)} {rivet_top.Res_name(res)}`)
		end
	end

	return table.concat(parts, ", ")
end

@native function rivet_top.Kind_name(self: number)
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

@native function rivet_top.Kind_sight(self: number)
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

@native function rivet_top.Ground_set(self: {any}, cx: number, cz: number, land: number)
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

@native function rivet_top.Ground_fits(self: {any}, cx: number, cz: number, size: number)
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
				rivet_top.Ground_set(self, x, z, land)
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

@native function rivet_top.Ground_row(self: {any}, cx: number, cz: number, count_: number, land: number)
	for i = 0, count_ - 1 do
		rivet_top.Ground_set(self, cx + i, cz, land)
	end
end

@native local function Ground_make(seed: number, sides: number)
	local ground: {any} = {seed = seed, sides = sides, land = buffer.create(16384), left = buffer.create(32768), built = buffer.create(32768), walk = buffer.create(16384)}
	buffer.fill(ground.walk, 0, 1)
	local dice: {any} = Dice_seeded(seed)

	for z = 0, 127 do
		for x = 0, 127 do
			if x < 2 or z < 2 or x >= 126 or z >= 126 then
				rivet_top.Ground_set(ground, x, z, 2)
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
			rivet_top.Ground_row(ground, sx + 7, z, 3, 2)
		end

		rivet_top.Ground_row(ground, sx - 7, sz - 7, 3, 3)
		rivet_top.Ground_row(ground, sx - 7, sz - 6, 2, 3)
		rivet_top.Ground_row(ground, sx + 5, sz + 7, 2, 4)
		rivet_top.Ground_row(ground, sx + 5, sz + 8, 2, 4)

		for z = sz + 2, sz + 6 do
			rivet_top.Ground_set(ground, sx - 8, z, 5)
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

function rivet_top.ground_at(x: number, y: number)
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
	return rivet_top.ground_at(at.X, at.Y)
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
rivet_top.GOOD = Color3.fromRGB(90, 200, 90)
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
			light(unit.to_x, unit.to_z, rivet_top.Kind_sight(unit.kind))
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

	local _24 = rivet_thread("`every` at show.rivet:475", function()
		rivet_top.update_fog()
	end, true)

	rivet_top.every(0.25, _24, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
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
		local _25 = selected
		local _26 = {}
		local _27 = 0

		for _, s: number in _25 do
			if s ~= id then
				_27 += 1
				_26[_27] = s
			end
		end

		selected = _26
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
	local _28 = math.round(studs_ * 256 / 4)
	if _28 * 0 ~= 0 then rivet_whole("math.round") end
	return _28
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
	local _29 = at.X // 4
	if _29 * 0 ~= 0 then rivet_whole("math.floor") end
	local cx: number = _29
	local _30 = at.Z // 4
	if _30 * 0 ~= 0 then rivet_whole("math.floor") end
	local cz: number = _30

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
	local _31 = rivet_top.selected_units()
	local _32 = {}
	local _33 = 0

	for _, u: {any} in _31 do
		if u.kind == 0 then
			_33 += 1
			_32[_33] = u
		end
	end

	local _34 = _32
	local _35 = table.create(#_34)

	for _36, u: {any} in _34 do
		_35[_36] = u.id
	end

	return _35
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
	local a: vector = rivet_top.ground_at(math.min(from.X, to.X), math.min(from.Y, to.Y))

	if a == nil then
		return
	end

	local b: vector = rivet_top.ground_at(math.max(from.X, to.X), math.min(from.Y, to.Y))

	if b == nil then
		return
	end

	local c: vector = rivet_top.ground_at(math.max(from.X, to.X), math.max(from.Y, to.Y))

	if c == nil then
		return
	end

	local d: vector = rivet_top.ground_at(math.min(from.X, to.X), math.max(from.Y, to.Y))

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

	local function _37(id: number)
		local _39
		local it____________: {any}? = shown[id]

		if it____________ ~= nil then
			_39 = it____________.kind
		else
			_39 = nil
		end

		local _38 = _39

		if _38 == nil then
			_38 = 0
		end

		return _38 ~= 0
	end

	local _40 = _37
	local _41 = {}
	local _42 = 0

	for _, _43 in picked do
		if _40(_43) then
			_42 += 1
			_41[_42] = _43
		end
	end

	local soldiers: {any} = _41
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

	local _44 = at.Z // 4
	if _44 * 0 ~= 0 then rivet_whole("math.floor") end
	local _45 = math.clamp(_44, 0, 127) * 128
	local _46 = at.X // 4
	if _46 * 0 ~= 0 then rivet_whole("math.floor") end
	local cell: number = _45 + math.clamp(_46, 0, 127)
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
	local _47 = math.floor(at.X / 4 - size / 2 + 0.5)
	if _47 * 0 ~= 0 then rivet_whole("math.floor") end
	local _48 = _47
	local _49 = math.floor(at.Z / 4 - size / 2 + 0.5)
	if _49 * 0 ~= 0 then rivet_whole("math.floor") end
	return _48, _49
end

function rivet_top.place_at(kind: number, at: vector)
	local workers: {any} = rivet_top.selected_workers()
	local cx: number, cz: number = rivet_top.corner_under(kind, at)
	local _51
	local it_______________: {any}? = ground

	if it_______________ ~= nil then
		_51 = rivet_top.Ground_fits(it_______________, cx, cz, Build_size(kind))
	else
		_51 = nil
	end

	local _50 = _51

	if _50 == nil then
		_50 = false
	end

	if not _50 then
		say("It doesn't fit there")
		return
	end

	if not rivet_top.can_pay(Build_cost(kind)) then
		say("Not enough to build a " .. Build_name(kind) .. ": " .. rivet_top.Cost_text(Build_cost(kind)))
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

	local _52 = nil

	for _, u: {any} in units do
		if u.kind == 0 then
			_52 = u
			break
		end
	end

	if _52 ~= nil then
		if rivet_top.page == 1 then
			return {{"Place", 1}, {"Place", 2}, {"Place", 3}, {"Place", 4}, {"Place", 5}, {"Place", 6}, {"Place", 7}, {"Page", 2}}
		end

		return {{"Place", 8}, {"Place", 9}, {"Place", 10}, {"Place", 11}, {"Place", 12}, Act_Stop, {"Page", 1}}
	end

	return {Act_Charge, Act_Stop}
end

function rivet_top.act_label(act_: {any})
	local _53 = act_[1]

	if _53 == "Place" then
		local kind = act_[2]
		return Build_name(kind)
	elseif _53 == "Train" then
		local kind = act_[2]
		return rivet_top.Kind_name(kind)
	elseif _53 == "Learn" then
		local tech = act_[2]
		return rivet_top.Tech_name(tech)
	elseif _53 == "Charge" then
		return "Attack move"
	elseif _53 == "Stop" then
		return "Stop"
	elseif _53 == "Page" then
		local to = act_[2]
		return if to == 2 then "More" else "Back"
	elseif _53 == "Cancel" then
		return "Cancel"
	else
		return "Resign"
	end
end

function rivet_top.act_cost(act_: {any})
	local _54 = act_[1]

	if _54 == "Place" then
		local kind = act_[2]
		return Build_cost(kind)
	elseif _54 == "Train" then
		local kind = act_[2]
		return Kind_cost(kind)
	elseif _54 == "Learn" then
		local tech = act_[2]
		return Tech_cost(tech)
	else
		return nil
	end
end

function rivet_top.do_act(act_: {any})
	local _55 = act_[1]

	if _55 == "Place" then
		local kind = act_[2]
		rivet_top.placing = kind
		say("Place the " .. Build_name(kind) .. ": left button to build, right button to stop")
	elseif _55 == "Train" then
		local kind = act_[2]

		if not rivet_top.can_pay(Kind_cost(kind)) then
			say("Not enough for a " .. rivet_top.Kind_name(kind) .. ": " .. rivet_top.Cost_text(Kind_cost(kind)))
		else
			remote_train:FireServer(rivet_pack.train(picked_building, kind))
		end
	elseif _55 == "Learn" then
		local tech = act_[2]

		if not rivet_top.can_pay(Tech_cost(tech)) then
			say("Not enough for " .. rivet_top.Tech_name(tech) .. ": " .. rivet_top.Cost_text(Tech_cost(tech)))
		else
			remote_learn:FireServer(rivet_pack.learn(picked_building, tech))
		end
	elseif _55 == "Charge" then
		rivet_top.charging = true
		say("Right button where to attack")
	elseif _55 == "Stop" then
		remote_command:FireServer(rivet_pack.command(table.clone(selected), Order_Stop))
	elseif _55 == "Page" then
		local to = act_[2]
		rivet_top.page = to
		rivet_show(rivet_shows[12])
	elseif _55 == "Cancel" then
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
	local function _56()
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

			local function _57(a: {any}, b: {any})
				return a.id < b.id
			end

			rivet_sort(idle, _57)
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
						fits = rivet_top.Ground_fits(it________________, cx, cz, Build_size(kind))
					else
						fits = nil
					end

					if fits == nil then
						fits = false
					end

					ghost.Size = Vector3.new(size, 3, size)
					ghost.CFrame = CFrame.new(cx * 4 + size / 2, 1.5, cz * 4 + size / 2)
					ghost.Color = if fits then rivet_top.GOOD else rivet_top.BAD
					ghost.Transparency = 0.3
				end
			else
				ghost.Transparency = 1
			end
		end, true))
	end

	_56()
end

function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _58 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _58 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _58
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _59 = math.floor(math.max(seconds, 0) + 1e-6)
	if _59 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_59)
end

function rivet_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _60 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _60 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_60 / scale, places)
end

rivet_top.runs = {}
rivet_top.painted_seed = -1
rivet_top.dots = {}

function rivet_top.label(text: string, size: UDim2, at: UDim2)
	local _61 = Instance.new("TextLabel")
	_61.Text = text
	_61.Size = size
	_61.Position = at
	_61.BackgroundTransparency = 1
	_61.TextColor3 = TEXT_COLOR
	_61.Font = Enum.Font.GothamMedium
	_61.TextScaled = true
	_61.TextXAlignment = Enum.TextXAlignment.Left
	return _61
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
					local _62 = Ground_land_at(made, z * 128 + x) + 1
					if counts[_62] == nil then rivet_past_end(counts, _62) end
					counts[_62] += 1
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
				local _63 = rivet_make_Run(tz, run.from, run.count + 1, land)
				painted[last] = _63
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
		local _64 = math.round(unit.to_x / 8)
		if _64 * 0 ~= 0 then rivet_whole("math.round") end
		local gx: number = _64
		local _65 = math.round(unit.to_z / 8)
		if _65 * 0 ~= 0 then rivet_whole("math.round") end
		local gz: number = _65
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
	rivet_top.label(seat.name .. (if seat.computer then "" else if seat.ready then "  ready" else ""), UDim2.new(0.55, 0, 1, 0), UDim2.new(0, 8, 0, 0)).Parent = frame
	local team = Instance.new("TextButton")

	local function _66()
		local seat_team: number = seat.team

		if seat_team == 0 then
			team.Text = "No team"
		else
			team.Text = `Team {seat_team}`
		end
	end

	rivet_follow(team, _66, rivet_shows[27])
	team.Size = UDim2.new(0.22, 0, 1, -6)
	team.Position = UDim2.new(0.56, 0, 0, 3)
	team.BackgroundColor3 = PANEL_COLOR
	team.TextColor3 = TEXT_COLOR
	team.Parent = frame

	team.Activated:Connect(rivet_thread("`on` at screen.rivet:148", function()
		remote_set_team:FireServer(rivet_pack.set_team(i, (seat.team + 1) % 5))
	end, true))

	local function _67()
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

	rivet_remake(frame, _67, rivet_shows[26])
	return frame
end

function rivet_top.lobby_text()
	local _68 = lobby.phase
	local _69 = _68[1]

	if _69 == "Lobby" then
		return "Frontier: press Ready to start"
	elseif _69 == "Starting" then
		local at = _68[2]
		return "Starting in " .. rivet_top.clock_to(at, 0)
	elseif _69 == "Playing" then
		return ""
	else
		return "The match is over"
	end
end

function rivet_top.lobby_panel()
	local frame_ = Instance.new("Frame")
	frame_.Name = "Lobby"

	local function _70()
		frame_.Visible = lobby.phase ~= Phase_Playing and lobby.phase ~= Phase_Over
	end

	rivet_follow(frame_, _70, rivet_shows[2], rivet_shows[28])
	frame_.AnchorPoint = Vector2.new(0.5, 0.5)
	frame_.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame_.Size = UDim2.new(0, 420, 0, 420)
	frame_.BackgroundColor3 = PANEL_COLOR
	frame_.BackgroundTransparency = 0.1

	do
		local _71 = Instance.new("UICorner")
		_71.CornerRadius = UDim.new(0, 10)
		_71.Parent = frame_
	end

	rivet_top.label(rivet_top.lobby_text(), UDim2.new(1, -16, 0, 36), UDim2.new(0, 8, 0, 8)).Parent = frame_
	local frame__ = Instance.new("Frame")
	frame__.Position = UDim2.new(0, 8, 0, 52)
	frame__.Size = UDim2.new(1, -16, 0, 290)
	frame__.BackgroundTransparency = 1

	do
		do
			local _72 = Instance.new("UIListLayout")
			_72.Padding = UDim.new(0, 4)
			_72.Parent = frame__
		end

		@native local function _73()
			for i: number, seat: {any} in lobby.seats do
				rivet_top.seat_row(seat, i).Parent = frame__
			end
		end

		rivet_remake(frame__, _73, rivet_shows[2], rivet_shows[29])
	end

	frame__.Parent = frame_
	local ready = Instance.new("TextButton")
	ready.Text = "Ready"
	ready.Position = UDim2.new(0, 8, 1, -60)
	ready.Size = UDim2.new(0.48, -8, 0, 50)
	ready.BackgroundColor3 = rivet_top.GOOD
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

		local _74 = lobby.seats
		local _75 = nil

		for _, s: {any} in _74 do
			if s.user == me and not s.computer then
				_75 = s
				break
			end
		end

		local mine_: {any}? = _75
		local _76 = if mine_ ~= nil then mine_.ready else nil

		if _76 == nil then
			_76 = false
		end

		remote_set_ready:FireServer(not _76)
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

	local function _77()
		frame___.Visible = lobby.phase == Phase_Over
	end

	rivet_follow(frame___, _77, rivet_shows[2], rivet_shows[28])
	frame___.AnchorPoint = Vector2.new(0.5, 0.5)
	frame___.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame___.Size = UDim2.new(0, 640, 0, 360)
	frame___.BackgroundColor3 = PANEL_COLOR

	do
		do
			local _78 = Instance.new("UICorner")
			_78.CornerRadius = UDim.new(0, 10)
			_78.Parent = frame___
		end

		rivet_top.label(`After {rivet_top.clock(outcome.steps * 0.1, 0)}: check number {outcome.check}`, UDim2.new(1, -16, 0, 30), UDim2.new(0, 8, 0, 8)).Parent = frame___
		local frame____ = Instance.new("Frame")
		frame____.Position = UDim2.new(0, 8, 0, 48)
		frame____.Size = UDim2.new(1, -16, 1, -56)
		frame____.BackgroundTransparency = 1

		do
			do
				local _79 = Instance.new("UIListLayout")
				_79.Padding = UDim.new(0, 4)
				_79.Parent = frame____
			end

			rivet_top.label("Side          made  lost  kills  razed  gathered  built", UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, 0)).Parent = frame____

			@native local function _80()
				local function _81(standing: {any}, _82)
					do
						local _83 = Instance.new("TextLabel")

						local function _84(standing: {any})
							_83.Text = `{if standing.won then "WON " else ""}{standing.name}    {standing.made}    {standing.lost}    {standing.kills}    {standing.razed}    {standing.gathered}    {standing.built}`
						end

						_84(standing)
						rivet_field(_82, _84, "built")
						rivet_field(_82, _84, "gathered")
						rivet_field(_82, _84, "kills")
						rivet_field(_82, _84, "lost")
						rivet_field(_82, _84, "made")
						rivet_field(_82, _84, "name")
						rivet_field(_82, _84, "razed")
						rivet_field(_82, _84, "won")
						_83.Size = UDim2.new(1, 0, 0, 28)

						local function _85(standing: {any})
							if standing.won then
								_83.BackgroundColor3 = rivet_top.GOOD
							else
								_83.BackgroundColor3 = PANEL_COLOR
							end
						end

						_85(standing)
						rivet_field(_82, _85, "won")
						_83.TextColor3 = TEXT_COLOR
						_83.TextScaled = true
						_83.Parent = frame____
						rivet_made(_82, _83)
					end
				end

				for _, standing: {any} in outcome.standings do
					rivet_row(standing, _81)
				end
			end

			rivet_rows(frame____, _80, true, "flat", { name = true, team = true, won = true, made = true, lost = true, kills = true, razed = true, gathered = true, built = true }, rivet_shows[3])
		end

		frame____.Parent = frame___
	end

	return frame___
end

function rivet_top.minimap()
	local map = Instance.new("Frame")
	map.Name = "Minimap"

	local function _86()
		map.Visible = rivet_top.playing()
	end

	rivet_follow(map, _86, rivet_shows[2], rivet_shows[28])
	map.Position = UDim2.new(0, 8, 1, -200)
	map.Size = UDim2.new(0, 192, 0, 192)
	map.BackgroundColor3 = rivet_top.GRASS_COLOR

	do
		@native local function _87()
			local function _88(run: {any}, _89)
				do
					local _90 = Instance.new("Frame")

					local function _91(run: {any})
						_90.Position = UDim2.new(run.from / 32, 0, run.row / 32, 0)
					end

					_91(run)
					rivet_field(_89, _91, "from")
					rivet_field(_89, _91, "row")

					local function _92(run: {any})
						_90.Size = UDim2.new(run.count / 32, 0, 0.03125, 0)
					end

					_92(run)
					rivet_field(_89, _92, "count")

					local function _93(run: {any})
						_90.BackgroundColor3 = rivet_top.land_color(run.land)
					end

					_93(run)
					rivet_field(_89, _93, "land")
					_90.BorderSizePixel = 0
					_90.Parent = map
					rivet_made(_89, _90)
				end
			end

			for _, run: {any} in rivet_top.runs do
				rivet_row(run, _88)
			end
		end

		rivet_rows(map, _87, true, "flat", { row = true, from = true, count = true, land = true }, rivet_shows[16])
	end

	local marks = Instance.new("Frame")
	marks.Name = "Marks"
	marks.Size = UDim2.new(1, 0, 1, 0)
	marks.BackgroundTransparency = 1

	do
		@native local function _94()
			local function _95(dot: {any}, _96)
				do
					local _97 = Instance.new("Frame")

					local function _98(dot: {any})
						_97.Position = UDim2.new(dot.x, -2, dot.y, -2)
					end

					_98(dot)
					rivet_field(_96, _98, "x")
					rivet_field(_96, _98, "y")
					_97.Size = UDim2.new(0, 4, 0, 4)

					local function _99(dot: {any})
						_97.BackgroundColor3 = rivet_top.side_color(dot.side)
					end

					_99(dot)
					rivet_field(_96, _99, "side")
					_97.BorderSizePixel = 0
					_97.Parent = marks
					rivet_made(_96, _97)
				end
			end

			for _, dot: {any} in rivet_top.dots do
				rivet_row(dot, _95)
			end
		end

		rivet_rows(marks, _94, true, "flat", { x = true, y = true, side = true }, rivet_shows[17])
		local frame_____ = Instance.new("Frame")
		frame_____.Name = "Camera"

		local function _100()
			frame_____.Position = UDim2.new(rivet_top.focus_x / 512, -height / 2, rivet_top.focus_z / 512, -height / 3)
		end

		rivet_follow(frame_____, _100, rivet_shows[4], rivet_shows[5], rivet_shows[6])

		local function _101()
			frame_____.Size = UDim2.new(0, height, 0, height * 0.66)
		end

		rivet_follow(frame_____, _101, rivet_shows[6])
		frame_____.BackgroundTransparency = 1

		do
			do
				local _102 = Instance.new("UIStroke")
				_102.Color = TEXT_COLOR
				_102.Thickness = 1
				_102.Parent = frame_____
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

		local _103 = view.jobs

		local function _104(job: {any})
			local _105 = job[1]

			if _105 == "Train" then
				local kind = job[2]
				return rivet_top.Kind_name(kind)
			else
				local tech = job[2]
				return rivet_top.Tech_name(tech)
			end
		end

		local _106 = _104
		local _107 = table.create(#_103)

		for _108, _109 in _103 do
			_107[_108] = _106(_109)
		end

		local queue: {any} = _107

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
			table.insert(parts, `{n} {rivet_top.Kind_name(kind)}`)
		end
	end

	if selected_len == 1 then
		local unit: {any}? = shown[selected[1]]

		if unit ~= nil then
			return `{rivet_top.Kind_name(unit.kind)}: {unit.health}% health`
		end
	end

	return table.concat(parts, ", ")
end

function rivet_top.act_text(act_: {any}, i: number)
	local keys: {any} = {"Q", "W", "E", "R", "A", "S", "D", "F"}
	local cost: {any}? = rivet_top.act_cost(act_)
	local price: string = if cost ~= nil then "\n" .. rivet_top.Cost_text(cost) else ""
	return (keys[i] or rivet_past_end(keys, i)) .. ": " .. rivet_top.act_label(act_) .. price
end

function rivet_top.act_button(i: number)
	local button = Instance.new("TextButton")

	local function _110()
		button.Text = rivet_top.slot_text(i)
	end

	rivet_follow(button, _110, rivet_shows[7], rivet_shows[8], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[20], rivet_shows[30])

	local function _111()
		button.Visible = i <= #rivet_top.acts()
	end

	rivet_follow(button, _111, rivet_shows[7], rivet_shows[8], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[20], rivet_shows[30])
	button.Size = UDim2.new(0, 116, 0, 52)

	local function _112()
		if rivet_top.slot_affordable(i) then
			button.BackgroundColor3 = PANEL_COLOR
		else
			button.BackgroundColor3 = Color3.fromRGB(70, 40, 36)
		end
	end

	rivet_follow(button, _112, rivet_shows[7], rivet_shows[8], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[18], rivet_shows[19], rivet_shows[20], rivet_shows[22], rivet_shows[23], rivet_shows[30])
	button.TextColor3 = TEXT_COLOR
	button.TextScaled = true
	button.AutoButtonColor = true

	do
		do
			local _113 = Instance.new("UICorner")
			_113.CornerRadius = UDim.new(0, 6)
			_113.Parent = button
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

	local function _114()
		frame______.Visible = rivet_top.playing()
	end

	rivet_follow(frame______, _114, rivet_shows[2], rivet_shows[28])
	frame______.AnchorPoint = Vector2.new(0.5, 1)
	frame______.Position = UDim2.new(0.5, 96, 1, -8)
	frame______.Size = UDim2.new(0, 520, 0, 170)
	frame______.BackgroundColor3 = PANEL_COLOR
	frame______.BackgroundTransparency = 0.15

	do
		do
			local _115 = Instance.new("UICorner")
			_115.CornerRadius = UDim.new(0, 8)
			_115.Parent = frame______
		end

		rivet_top.label(rivet_top.selection_text(), UDim2.new(1, -16, 0, 24), UDim2.new(0, 8, 0, 6)).Parent = frame______
		local frame_______ = Instance.new("Frame")
		frame_______.Position = UDim2.new(0, 8, 0, 38)
		frame_______.Size = UDim2.new(1, -16, 1, -46)
		frame_______.BackgroundTransparency = 1

		do
			do
				local _116 = Instance.new("UIGridLayout")
				_116.CellSize = UDim2.new(0, 120, 0, 58)
				_116.CellPadding = UDim2.new(0, 4, 0, 4)
				_116.Parent = frame_______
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

	local function _117()
		frame________.Visible = rivet_top.drag_from ~= nil
	end

	rivet_follow(frame________, _117, rivet_shows[14])

	local function _118()
		frame________.Position = UDim2.new(0, math.min(from.X, rivet_top.drag_to.X), 0, math.min(from.Y, rivet_top.drag_to.Y))
	end

	rivet_follow(frame________, _118, rivet_shows[15])

	local function _119()
		frame________.Size = UDim2.new(0, math.abs(rivet_top.drag_to.X - from.X), 0, math.abs(rivet_top.drag_to.Y - from.Y))
	end

	rivet_follow(frame________, _119, rivet_shows[15])
	frame________.BackgroundColor3 = rivet_top.GOOD
	frame________.BackgroundTransparency = 0.8

	do
		do
			local _120 = Instance.new("UIStroke")
			_120.Color = rivet_top.GOOD
			_120.Thickness = 1
			_120.Parent = frame________
		end
	end

	return frame________
end

do
	local function _121()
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

			local function _122()
				frame_________.Visible = rivet_top.playing()
			end

			rivet_follow(frame_________, _122, rivet_shows[2], rivet_shows[28])
			frame_________.Size = UDim2.new(1, 0, 0, 36)
			frame_________.BackgroundColor3 = PANEL_COLOR
			frame_________.BackgroundTransparency = 0.2

			do
				rivet_top.label(rivet_top.top_text(), UDim2.new(1, -16, 1, -8), UDim2.new(0, 8, 0, 4)).Parent = frame_________
			end

			frame_________.Parent = screengui

			do
				local _123 = Instance.new("TextLabel")
				_123.Name = "Hint"
				_123.AutoLocalize = false
				_123.RichText = true

				local function _124()
					if rivet_top.hint ~= "" then
						_123.Text = rivet_rich(rivet_top.hint)
					else
						_123.Text = rivet_top.note
					end
				end

				rivet_follow(_123, _124, rivet_shows[1], rivet_shows[13])

				local function _125()
					_123.Visible = rivet_top.hint ~= "" or rivet_top.note ~= ""
				end

				rivet_follow(_123, _125, rivet_shows[1], rivet_shows[13])
				_123.AnchorPoint = Vector2.new(0.5, 0)
				_123.Position = UDim2.new(0.5, 0, 0, 44)
				_123.Size = UDim2.new(0, 600, 0, 28)
				_123.BackgroundColor3 = PANEL_COLOR
				_123.BackgroundTransparency = 0.3
				_123.TextColor3 = TEXT_COLOR
				_123.TextScaled = true
				_123.Parent = screengui
			end

			do
				local _126 = Instance.new("TextLabel")
				_126.Name = "Out"
				_126.Text = "Your side is out. You can watch until the match ends."

				local function _127()
					_126.Visible = rivet_top.playing() and Commander.record.out
				end

				rivet_follow(_126, _127, rivet_shows[2], rivet_shows[21], rivet_shows[28])
				_126.AnchorPoint = Vector2.new(0.5, 0)
				_126.Position = UDim2.new(0.5, 0, 0, 80)
				_126.Size = UDim2.new(0, 500, 0, 28)
				_126.BackgroundColor3 = rivet_top.BAD
				_126.TextColor3 = TEXT_COLOR
				_126.TextScaled = true
				_126.Parent = screengui
			end

			rivet_top.lobby_panel().Parent = screengui
			rivet_top.results_panel().Parent = screengui
			rivet_top.minimap().Parent = screengui
			rivet_top.panel().Parent = screengui
			rivet_top.drag_box().Parent = screengui
		end

		screengui.Parent = gui

		local _128 = rivet_thread("`every` at screen.rivet:482", function()
			local made: {any}? = ground

			if made ~= nil then
				local made_seed: number = made.seed

				if made_seed ~= rivet_top.painted_seed then
					rivet_top.painted_seed = made_seed
					rivet_top.paint_tiles()
				end
			end

			rivet_top.place_dots()
		end, true)

		rivet_top.every(0.5, _128, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
	end

	_121()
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
			text = rivet_top.Cost_text,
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
			name = rivet_top.Kind_name,
			sight = rivet_top.Kind_sight,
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
			set = rivet_top.Ground_set,
			bare = rivet_top.Ground_bare,
			mark = rivet_top.Ground_mark,
			fits = rivet_top.Ground_fits,
			circle = rivet_top.Ground_circle,
			from_starts = rivet_top.Ground_from_starts,
			scatter = rivet_top.Ground_scatter,
			row = rivet_top.Ground_row,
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
		ground_at = rivet_top.ground_at,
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
