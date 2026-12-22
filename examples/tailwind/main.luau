--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from main.av at -O1. Edit the Anvil file, not this one.
local anvil_top = {}
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local anvil_thread, anvil_ring, anvil_stamp, anvil_said

do
	local map, files, shift = "1 0 2567 1479 2580 0 2666 1508 2677 0 2679 14 2680 15 2681 14 2683 18 2684 19 2685 18 2687 22 2688 23 2689 22 2691 26 2692 27 2693 26 2695 30 2696 31 2697 30 2699 34 2700 35 2701 34 2703 39 2704 40 2705 41 2706 42 2707 41 2709 60 2710 66 2711 67 2712 66 2713 68 2714 66 2715 69 2716 66 2717 60 2720 75 2721 76 2722 75 2723 77 2724 75 2725 78 2726 75 2727 60 2730 84 2731 85 2732 84 2733 86 2734 84 2735 87 2736 84 2737 60 2740 92 2741 93 2742 92 2743 94 2744 92 2745 95 2746 92 2747 60 2749 112 2750 170 2751 112 2754 175 2756 176 2757 177 2758 178 2759 177 2761 112 2762 182 2766 186 2767 187 2768 186 2770 243 2771 244 2772 243 2774 298 2775 299 2776 298 2778 356 2779 366 2780 367 2781 366 2783 356 2784 371 2785 372 2786 371 2788 356 2789 377 2793 356 2794 382 2795 356 2798 387 2799 388 2802 389 2803 390 2804 389 2806 356 2807 396 2808 397 2809 396 2811 356 2812 401 2813 402 2814 401 2816 356 2817 407 2818 408 2819 410 2822 411 2823 412 2826 415 2827 412 2829 356 2830 420 2831 356 2833 424 2834 425 2835 424 2837 433 2838 434 2839 433 2841 438 2842 439 2843 440 2845 442 2846 443 2847 444 2851 448 2852 444 2854 542 2855 543 2856 542 2858 547 2859 548 2860 549 2863 552 2864 553 2866 555 2867 556 2868 557 2871 560 2874 564 2875 565 2876 567 2880 568 2884 573 2885 574 2886 575 2887 577 2890 578 2892 580 2896 585 2897 586 2898 587 2902 588 2903 589 2904 590 2905 592 2906 593 2907 592 2909 597 2910 598 2911 597 2913 602 2914 603 2915 602 2917 607 2918 608 2919 607 2921 611 2922 612 2923 611 2925 615 2926 616 2927 617 2928 618 2929 619 2930 620 2931 621 2933 623 2935 624 2937 625 2938 626 2940 628 2941 629 2942 630 2943 631 2944 632 2945 633 2946 634 2947 635 2948 636 2949 637 2950 640 2952 641 2953 643 2954 644 2955 645 2956 646 2957 647 2958 648 2959 650 2961 652 2962 653 2963 654 2964 655 2966 656 2967 657 2970 661 2971 662 2972 663 2976 665 2977 666 2979 668 2981 670 2982 671 2986 675 2987 676 2988 677 2989 680 2990 681 2991 682 2992 683 2995 684 2996 685 2997 686 2998 688 2999 691 3000 692 3001 694 3003 700 3004 701 3005 702 3006 703 3007 704 3009 706 3011 707 3014 709 3015 710 3017 712 3018 713 3020 715 3023 718 3026 720 3027 721 3031 727 3032 728 3033 729 3034 730 3035 731 3037 733 3038 734 3039 735 3042 738 3043 739 3044 740 3045 741 3047 744 3048 745 3049 746 3051 747 3057 748 3061 750 3062 751 3065 754 3066 755 3067 756 3070 759 3071 760 3072 761 3074 762 3075 763 3077 765 3078 766 3081 769 3082 770 3083 771 3084 772 3085 773 3086 774 3087 775 3088 776 3089 777 3090 778 3091 780 3092 784 3093 785 3096 788 3097 789 3101 796 3102 797 3103 796 3105 802 3106 803 3107 804 3110 807 3111 808 3113 810 3114 811 3115 813 3119 814 3120 815 3124 819 3125 820 3126 822 3129 823 3134 827 3135 828 3136 829 3137 830 3138 831 3139 832 3140 833 3141 834 3142 835 3143 836 3144 837 3145 838 3146 840 3147 841 3148 842 3149 843 3150 844 3151 845 3152 846 3153 847 3155 879 3156 880 3157 881 3158 880 3159 882 3160 880 3161 883 3162 880 3163 879 3165 887 3166 888 3168 890 3169 891 3170 890 3171 908 3172 890 3173 923 3174 890 3175 888 3177 940 3178 941 3179 942 3180 941 3181 943 3182 941 3183 944 3184 941 3185 940 3187 948 3188 949 3189 948 3191 954 3192 955 3193 956 3194 957 3195 959 3197 960 3198 961 3199 962 3200 963 3201 964 3202 965 3203 966 3204 967 3205 968 3206 969 3207 971 3211 972 3220 960 3221 975 3223 977 3225 978 3226 980 3227 981 3228 982 3229 983 3230 984 3231 985 3232 986 3233 987 3234 988 3235 989 3236 990 3237 980 3239 993 3248 996 3249 997 3250 998 3251 999 3252 1000 3253 1001 3254 1002 3255 1003 3256 996 3258 1006 3265 1008 3272 1009 3274 1010 3275 1011 3276 1012 3277 1013 3278 1014 3279 1015 3280 1016 3281 1009 3285 1008 3286 959 3287 1021 3288 959 3290 1026 3291 1027 3295 1031 3296 1032 3297 1034 3298 1035 3299 1036 3300 1037 3301 1038 3302 1039 3303 1040 3304 1041 3305 1042 3306 1043 3307 1044 3309 1046 3310 1047 3319 1034 3321 1050 3322 1051 3326 1057 3327 1058 3328 1059 3329 1060 3331 1062 3332 1063 3338 1064 3339 1063 3342 1060 3344 1096 3345 1097 3346 1098 3347 1097 3348 1099 3349 1097 3350 1100 3351 1097 3352 1096 3354 1105 3355 1106 3356 1107 3357 1108 3359 1110 3360 1111 3361 1112 3364 1115 3367 1116 3368 1117 3374 1120 3375 1117 3377 1125 3378 1126 3379 1127 3380 1128 3381 1127 3383 1132 3384 1133 3385 1134 3386 1133 3388 1188 3389 1189 3390 1188 3392 1193 3393 1194 3394 1195 3396 1196 3398 1197 3400 1199 3401 1200 3404 1203 3407 1204 3410 1205 3411 1206 3412 1207 3413 1208 3414 1209 3417 1212 3418 1213 3421 1216 3423 1217 3424 1216 3426 1242 3427 1243 3429 1244 3430 1245 3431 1247 3435 1249 3436 1250 3441 1254 3442 1255 3443 1256 3446 1259 3447 1260 3448 1261 3453 1265 3454 1266 3456 1268 3461 1272 3462 1273 3464 1275 3465 1276 3470 1282 3471 1276 3473 1297 3474 1298 3475 1299 3477 1300 3478 1301 3479 1302 3480 1304 3481 1305 3482 1306 3483 1307 3485 1309 3486 1310 3488 1312 3491 1315 3492 1316 3495 1319 3496 1316 3498 1331 3499 1332 3500 1331 3502 1346 3503 1347 3504 1348 3505 1347 3506 1349 3507 1347 3508 1350 3509 1347 3510 1351 3511 1347 3512 1352 3513 1347 3514 1346 3516 1406 3517 1407 3518 1406 3520 1479 3521 1495 3524 1479 3536 1480 3548 1485 3560 1493 3573 1517 3574 1518 3575 1517 3577 1532 3578 1533 3579 1534 3582 1537 3583 1538 3584 1539 3586 1541 3587 1542 3588 1543 3589 1544 3594 1557 3597 1560 3598 1561 3599 1562 3600 1564 3602 1570 3603 1564 3605 1574 3606 1575 3607 1576 3610 1575 3612 1580 3613 1581 3614 1582 3615 1584 3616 1582 3618 1591 3620 1593 3621 1594 3627 1598 3628 1599 3632 1632 3636 1635 3637 1636 3638 1635 3640 1639 3641 1640 3642 1641 3644 1643 3645 1644 3646 1645 3650 1649 3651 1650 3655 1654 3656 1650 3658 1658 3659 1659 3662 1660 3663 1661 3667 1666 3700 1668 3706 1669 3712 1670 3713 1671 3719 1673 3720 1674 3723 1677 3724 1678 3725 1679 3728 1682 3729 1683 3730 1685 3732 1687 3733 1688 3734 1689 3737 1692 3738 1693 3744 1694 3745 1695 3746 1696 3747 1697 3748 1700 3749 1701 3750 1702 3752 1704 3753 1705 3754 1706 3755 1707 3758 1708 3759 1709 3766 1716 3769 1667 3772 1720 3773 1722 3779 1723 3785 1725 3786 1726 3788 1728 3792 1721 3804 1734 3826 1736 3832 1737 3838 1738 3844 1739 3845 1741 3846 1742 3849 1743 3851 1744 3853 1745 3854 1747 3857 1748 3858 1747 3859 1749 3860 1747 3861 1750 3862 1747 3863 1751 3864 1747 3866 1754 3868 1756 3869 1757 3873 1735 3876 1762 3877 1763 3878 1764 3881 1765 3882 1766 3883 1767 3884 1768 3885 1770 3888 1771 3891 1774 3892 1771 3894 1778 3895 1779 3896 1780 3898 1781 3901 1784 3902 1785 3908 1786 3910 1788 3911 1789 3914 1792 3916 1793 3917 1794 3919 1795 3922 1796 3924 1798 3927 1799 3928 1800 3929 1801 3930 1134 3931 1801 3932 1802 3935 1803 3937 1804 3939 1805 3944 1811 3945 1812 3946 1813 3947 1814 3949 1816 3950 1817 3956 1818 3962 1819 3968 1821 3969 1822 3972 1825 3973 1826 3975 1828 3976 1829 3977 1830 3980 1833 3986 1836 3987 1837 3990 1839 3994 1843 3998 1845 4001 1846 4011 1855 4012 1856 4013 1857 4014 1858 4019 1865 4020 1867 4021 1865 4023 1866 4040 1870 4041 1871 4047 1872 4053 1873 4055 1875 4056 1876 4059 1879 4060 1876 4062 1882 4063 1884 4069 1885 4085 1886 4087 1887 4089 1888 4090 1887 4092 1883 4116 1891 4138 1893 4144 1895 4145 1896 4148 1899 4149 1900 4150 1901 4153 1904 4156 1905 4158 1906 4161 1892 4164 1911 4165 1912 4171 1913 4177 1914 4183 1915 4184 1916 4185 1917 4189 1919 4190 1920 4191 1921 4192 1922 4193 1923 4197 2070 4198 2076 4199 2077 4200 2076 4201 2078 4202 2076 4203 2079 4204 2076 4205 2070 4207 2129 4208 2130 4211 2129 4213 2134 4214 2135 4216 2137 4217 2138 4220 2141 4221 2142 4222 2141 4224 2145 4225 2146 4226 2147 4227 2148 4228 2149 4229 2150 4231 2151 4232 2152 4233 2153 4234 2154 4235 2155 4236 2157 4237 2155 4239 2168 4240 2169 4241 2170 4242 2171 4243 2172 4244 2173 4246 2175 4252 2202 4253 2203 4254 2202 4256 2355 4257 2356 4260 2357 4263 2360 4264 2361 4265 2360 4267 2364 4268 2365 4270 2367 4271 2368 4272 2369 4276 2374 4277 2375 4278 2376 4279 2377 4280 2376 4282 2381 4283 2382 4284 2383 4285 2384 4286 2385 4287 2386 4288 2385 4290 2389 4291 2390 4292 2389 4294 2393 4295 2394 4297 2395 4300 2399 4301 2400 4302 2401 4303 2402 4304 2403 4307 2407 4308 2408 4309 2409 4310 2410 4313 2414 4314 2415 4315 2416 4316 2417 4318 2419 4319 2420 4320 2421 4323 2424 4324 2425 4326 2427 4327 2428 4331 2432 4332 2428 4334 2436 4335 2437 4336 2438 4337 2439 4338 2440 4339 2439 4341 2491 4342 2492 4343 2493 4344 2494 4346 2496 4347 2497 4348 2498 4349 2499 4352 2502 4353 2499 4355 2607 4356 2608 4357 2609 4358 2610 4359 2611 4360 2612 4361 2613 4362 2612 4364 2680 4365 2681 4368 2682 4370 2684 4371 2685 4372 2686 4373 2687 4376 2690 4377 2691 4378 2690 4380 2694 4381 2695 4384 2696 4387 2698 4388 2699 4391 2701 4392 2702 4394 2703 4395 2704 4397 2705 4402 2706 4403 2707 4404 2708 4405 2709 4406 2710 4407 2711 4408 2712 4409 2713 4410 2702 4412 2716 4416 2719 4421 2724 4422 2725 4424 2727 4426 2728 4427 2729 4428 2730 4429 2731 4430 2732 4431 2733 4432 2734 4433 2735 4434 2727 4437 2741 4438 2742 4439 2743 4441 2745 4443 2746 4444 2747 4445 2748 4446 2749 4447 2750 4448 2751 4449 2752 4450 2745 4452 2755 4453 2756 4457 2761 4458 2762 4461 2763 4463 2764 4464 2765 4465 2766 4466 2769 4467 2770 4469 2772 4470 2773 4471 2774 4472 2777 4473 2778 4475 2780 4477 2781 4478 2782 4479 2783 4480 2784 4481 2785 4482 2786 4483 2787 4484 2788 4485 2780 4488 2792 4489 2793 4490 2794 4491 2795 4495 2799 4496 2800 4498 2801 4499 2802 4500 2803 4501 2804 4502 2805 4503 2806 4504 2807 4505 2800 4507 2810 4509 2811 4510 2812 4511 2813 4512 2814 4513 2815 4514 2816 4515 2817 4516 2818 4517 2810 4520 2823 4521 2824 4523 2825 4524 2826 4525 2827 4526 2828 4527 2829 4528 2830 4529 2831 4530 2832 4531 2833 4532 2834 4533 2824 4536 2838 4537 2839 4540 2840 4541 2841 4542 2842 4543 2843 4544 2844 4547 2845 4549 2847 4550 2848 4551 2849 4554 2852 4555 2853 4557 2855 4558 2856 4559 2857 4562 2860 4563 2861 4564 2862 4566 2864 4567 2865 4568 2866 4571 2869 4572 2870 4575 2873 4576 2874 4577 2875 4578 2876 4579 2877 4580 2878 4581 2879 4582 2880 4583 2881 4585 2883 4586 2884 4592 2885 4594 2886 4595 2887 4596 2888 4597 2889 4598 2890 4599 2891 4600 2892 4601 2885 4605 2884 4608 2873 4609 2897 4612 2900 4615 2902 4616 2903 4617 2904 4619 2905 4620 2906 4622 2907 4627 2908 4628 2909 4629 2910 4630 2911 4631 2912 4632 2913 4633 2914 4634 2904 4637 2918 4642 2922 4643 2923 4646 2924 4647 2925 4648 2926 4649 2927 4650 2929 4651 2930 4653 2932 4654 2933 4657 2936 4659 2938 4661 2939 4662 2940 4663 2941 4664 2942 4665 2943 4666 2944 4667 2945 4668 2938 4670 2948 4671 2949 4672 2950 4673 2951 4674 2952 4675 2953 4676 2954 4677 2955 4679 2957 4680 2958 4686 2959 4688 2960 4689 2961 4690 2962 4691 2963 4692 2964 4693 2965 4694 2966 4695 2959 4699 2958 4702 2948 4704 2971 4706 2972 4707 2973 4708 2974 4709 2975 4710 2976 4711 2977 4712 2978 4713 2971 4715 2981 4717 2982 4718 2983 4719 2984 4720 2985 4721 2986 4722 2987 4723 2988 4724 2989 4725 2981 4728 2993 4729 2994 4731 2996 4733 2997 4734 2998 4735 2999 4736 3000 4737 3001 4738 3002 4739 3003 4740 3004 4741 2996 4743 3007 4744 3008 4745 3009 4746 3010 4747 3011 4748 3012 4749 3013 4750 3014 4752 3016 4753 3017 4762 3007 4765 3021 4766 3022 4767 3021 4769 3031 4770 3032 4771 3033 4772 3034 4775 3035 4778 3038 4781 3035 4783 3043 4784 3044 4785 3045 4788 3044 4790 3049 4791 3050 4792 3049 4794 3061 4795 3062 4796 3061 4798 3078 4799 3079 4800 3080 4802 3081 4804 3082 4808 3086 4809 3087 4810 3088 4813 3089 4814 3088 4816 3092 4817 3094 4823 3096 4824 3097 4825 3098 4828 3101 4830 3102 4833 3093 4845 3105 4846 3106 4852 3107 4858 3109 4859 3110 4862 3113 4863 3114 4867 3117 4868 3118 4870 3119 4873 3122 4874 3123 4875 3124 4877 3125 4881 3127 4882 3128 4886 3131 4889 3134 4890 3135 4894 3138 4895 3139 4896 3141 4897 3142 4898 3143 4899 3144 4900 3145 4901 3146 4902 3147 4903 3148 4904 3149 4906 3151 4907 3152 4912 3153 4914 3154 4915 3155 4916 3156 4917 3157 4918 3158 4919 3159 4920 3160 4921 3153 4925 3152 4928 3141 4930 3165 4934 3171 4936 3172 4937 3173 4938 3174 4939 3175 4940 3176 4941 3177 4942 3178 4943 3179 4944 3180 4945 3181 4946 3171 4949 3185 4950 3186 4955 3271 4956 3272 4958 3274 4959 3275 4962 3278 4963 3279 4966 3282 4967 3283 4970 3286 4971 3287 4974 3290 4975 3291 4978 3294 4979 3295 4982 3298 4983 3299 4986 3302 4988 3304 4989 3305 4990 3304 4991 3306 4992 3304 4993 3307 4994 3304 4995 3308 4996 3304 4997 3309 4998 3304 4999 3310 5000 3304 5001 3311 5002 3304 5003 3312 5004 3304 5005 3313 5006 3304 5007 3314 5008 3304 5009 3315 5010 3304 5011 3316 5012 3304 5013 3317 5014 3304 5015 3318 5016 3304 5017 3319 5018 3304 5019 3320 5020 3304 5021 3321 5022 3304 5023 3322 5024 3304 5025 3323 5026 3304 5027 3324 5028 3304 5029 3325 5030 3304 5031 3326 5032 3304 5033 3327 5034 3304 5035 3328 5036 3304 5037 3329 5038 3304 5039 3330 5040 3304 5041 3331 5042 3304 5043 3332 5044 3304 5045 3333 5046 3304 5047 3334 5048 3304 5049 3335 5050 3304 5051 3336 5052 3304 5053 3337 5054 3304 5055 3338 5056 3304 5057 3339 5058 3304 5059 3340 5060 3304 5061 3341 5062 3304 5063 3342 5064 3304 5065 3343 5066 3304 5067 3344 5068 3304 5069 3345 5070 3304 5071 3346 5072 3304 5073 3347 5074 3304 5075 3348 5076 3304 5077 3349 5078 3304 5079 3350 5080 3304 5081 3302 5083 3355 5084 3356 5086 3358 5087 3360 5088 3358 5089 3367 5090 3358 5091 3382 5092 3358 5093 3389 5094 3358 5095 3398 5096 3358 5097 3407 5098 3358 5099 3414 5100 3358 5101 3421 5102 3358 5103 3430 5104 3358 5105 3439 5106 3358 5107 3448 5108 3358 5109 3457 5110 3358 5111 3468 5112 3358 5113 3477 5114 3358 5115 3486 5116 3358 5117 3497 5118 3358 5119 3504 5120 3358 5121 3515 5122 3358 5123 3523 5124 3358 5125 3356 5127 3528 5128 3529 5130 3531 5131 3533 5132 3531 5133 3542 5134 3531 5135 3555 5136 3531 5137 3566 5138 3531 5139 3573 5140 3531 5141 3582 5142 3531 5143 3595 5144 3531 5145 3602 5146 3531 5147 3609 5148 3531 5149 3616 5150 3531 5151 3623 5152 3531 5153 3629 5154 3531 5155 3529 5157 3634 5158 3635 5159 3636 5160 3635 5161 3637 5162 3635 5163 3634 5165 3642 5166 3643 5167 3644 5168 3643 5169 3645 5170 3643 5171 3646 5172 3643 5173 3647 5174 3643 5175 3642 5177 3653 5178 3654 5179 3655 5180 3654 5181 3656 5182 3654 5183 3657 5184 3654 5185 3653 5187 3662 5188 3663 5189 3664 5190 3663 5191 3665 5192 3663 5193 3666 5194 3663 5195 3667 5196 3663 5197 3668 5198 3663 5199 3669 5200 3663 5201 3670 5202 3663 5203 3671 5204 3663 5205 3672 5206 3663 5207 3673 5208 3663 5209 3674 5210 3663 5211 3675 5212 3663 5213 3676 5214 3663 5215 3677 5216 3663 5217 3678 5218 3663 5219 3679 5220 3663 5221 3680 5222 3663 5223 3681 5224 3663 5225 3682 5226 3663 5227 3683 5228 3663 5229 3684 5230 3663 5231 3685 5232 3663 5233 3686 5234 3663 5235 3687 5236 3663 5237 3688 5238 3663 5239 3689 5240 3663 5241 3690 5242 3663 5243 3691 5244 3663 5245 3692 5246 3663 5247 3693 5248 3663 5249 3694 5250 3663 5251 3695 5252 3663 5253 3696 5254 3663 5255 3697 5256 3663 5257 3698 5258 3663 5259 3699 5260 3663 5261 3662 5263 3704 5264 3705 5265 3706 5266 3705 5267 3707 5268 3705 5269 3708 5270 3705 5271 3709 5272 3705 5273 3710 5274 3705 5275 3704 5277 3715 5278 3716 5279 3717 5280 3716 5281 3718 5282 3716 5283 3719 5284 3716 5285 3720 5286 3716 5287 3721 5288 3716 5289 3722 5290 3716 5291 3723 5292 3716 5293 3724 5294 3716 5295 3725 5296 3716 5297 3726 5298 3716 5299 3727 5300 3716 5301 3728 5302 3716 5303 3729 5304 3716 5305 3730 5306 3716 5307 3731 5308 3716 5309 3732 5310 3716 5311 3733 5312 3716 5313 3734 5314 3716 5315 3735 5316 3716 5317 3736 5318 3716 5319 3737 5320 3716 5321 3738 5322 3716 5323 3739 5324 3716 5325 3740 5326 3716 5327 3741 5328 3716 5329 3742 5330 3716 5331 3743 5332 3716 5333 3744 5334 3716 5335 3745 5336 3716 5337 3746 5338 3716 5339 3747 5340 3716 5341 3748 5342 3716 5343 3749 5344 3716 5345 3750 5346 3716 5347 3751 5348 3716 5349 3752 5350 3716 5351 3753 5352 3716 5353 3754 5354 3716 5355 3715 5357 3761 5358 3762 5359 3763 5360 3762 5361 3764 5362 3762 5363 3765 5364 3762 5365 3767 5368 3768 5369 3767 5370 3769 5371 3767 5372 3770 5373 3767 5374 3771 5375 3767 5377 3774 5378 3767 5379 3776 5380 3767 5381 3778 5384 3779 5385 3778 5386 3780 5387 3778 5389 3783 5390 3778 5391 3786 5394 3787 5395 3786 5396 3788 5397 3786 5398 3789 5399 3786 5400 3790 5401 3786 5402 3791 5403 3786 5405 3794 5406 3786 5407 3796 5408 3786 5409 3798 5412 3799 5413 3798 5414 3800 5415 3798 5417 3803 5418 3798 5419 3805 5420 3798 5421 3806 5422 3798 5423 3807 5424 3798 5425 3808 5426 3798 5427 3809 5428 3798 5429 3811 5432 3812 5433 3811 5434 3813 5435 3811 5437 3816 5438 3811 5439 3818 5440 3811 5441 3820 5444 3821 5445 3820 5446 3822 5447 3820 5449 3825 5450 3820 5451 3827 5452 3820 5453 3828 5454 3820 5455 3761 5457 3835 5458 3836 5459 3837 5460 3836 5461 3838 5462 3836 5463 3839 5464 3836 5465 3840 5466 3836 5467 3841 5468 3836 5469 3842 5470 3836 5471 3843 5472 3836 5473 3844 5474 3836 5475 3845 5476 3836 5477 3846 5478 3836 5479 3847 5480 3836 5481 3835 5483 3853 5484 3854 5485 3855 5487 3857 5488 3858 5491 3861 5492 3862 5493 3863 5495 3865 5496 3866 5497 3867 5498 3868 5501 3871 5502 3868 5504 3877 5505 3878 5506 3879 5509 3882 5510 3883 5512 3884 5513 3885 5514 3886 5515 3885 5517 3892 5518 3893 5519 3894 5522 3897 5525 3898 5526 3899 5528 3901 5529 3902 5532 3905 5533 3906 5534 3907 5535 3908 5537 3910 5538 3911 5541 3914 5542 3915 5543 3914 5545 3922 5546 3923 5547 3924 5550 3927 5551 3924 5553 3933 5554 3934 5555 3933 5557 3940 5558 3941 5559 3942 5561 3943 5562 3942 5564 3948 5565 3949 5568 3950 5571 3953 5572 3954 5575 3957 5576 3958 5579 3961 5580 3958 5582 3966 5583 3967 5584 3966 5586 4473 5587 4474 5588 4475 5589 0", {"units.av", 0, "airframes.av", 56, "airports.av", 352, "flight.av", 474, "look.av", 826, "craft.av", 847, "anvil/note.av", 1066, "jobs.av", 1080, "watch.av", 1158, "pilot.av", 1473, "anvil/prelude.av", 1525, "weather.av", 1547, "flights.av", 1618, "cockpit.av", 2028, "envelope.av", 2347, "map.av", 2670, "anvil/time.av", 3019, "rings.av", 3051, "anvil/language.av", 3203, "anvil/text.av", 3830, "screen.av", 3973, "main.av", 4468}, debug.info(1, "l") - 17
	local source = debug.info(1, "s")
	local starts, lines

	-- The Anvil place, as `file:line`, of one of this module's Luau lines.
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
		return string.find(at, "^anvil[/.]") ~= nil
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

	-- The last calls the server heard, for a stop to name. `anvil_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `anvil_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	anvil_said, anvil_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
			row = row[1]
		end

		row[1] = first
		anvil_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		anvil_stamp = os.clock() * 1000 // 1 * 4096
	end)

	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = anvil_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1

		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))

			if read[1] and read[2] then
				values, first = read, 3
			end
		end

		local out = {}

		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end

		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
	end

	-- On Roblox, a stop's first line (its Anvil place and message) is the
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

	function anvil_thread(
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, anvil_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end

					row = row[1]
				end

				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
				end

				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local function anvil_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local function anvil_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function anvil_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
end

local anvil_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function anvil_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function anvil_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end

	return { ... }
end

local anvil_owned = setmetatable({}, { __mode = "k" })

local function anvil_until<T>(item: T, owner: Instance): T
	local bag = anvil_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		anvil_owned[owner] = bag

		owner.Destroying:Connect(function()
			anvil_owned[owner] = nil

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

local anvil_tied = 0
local anvil_lives = {}
anvil_lives.__index = anvil_lives
local anvil_weak = { __mode = "k" }

local function anvil_untie(item: any)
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

local function anvil_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		anvil_untie(item)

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
			anvil_tied += 1
			items[a] = anvil_tied
			life.a = false
		end

		if b then
			anvil_tied += 1
			items[b] = anvil_tied
			life.b = false
		end
	end

	anvil_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, anvil_weak)
			life.threads = threads
		end

		threads[item] = anvil_tied
	else
		items[item] = anvil_tied
	end

	return item
end

local function anvil_loose(life: any, item: any)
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

local function anvil_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function anvil_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == anvil_lives then
			anvil_loose(up, life)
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
				anvil_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				anvil_untie(a)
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

	table.sort(ending, anvil_last_first)

	for _, e in ending do
		anvil_untie(e[2])
	end
end

anvil_lives.Disconnect = anvil_life_end

function anvil_lives.Connect(life: any, f: () -> ()): any
	anvil_tie(f, life)

	return {
		Disconnect = function()
			anvil_loose(life, f)
		end,
	}
end

local function anvil_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == anvil_lives then
		life.up = within
		anvil_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			anvil_life_end(life)
		end)
	end

	return life
end

local anvil_zone_players = game:GetService("Players")
local anvil_zones = {}
local anvil_zone_beat = nil
local anvil_zone_time = 0
local anvil_zone_last = {}
local anvil_zone_spare = {}

local function anvil_body(player: any): (CFrame?, vector, number, BasePart?)
	local body = player.Character

	if body == nil or player.Presence ~= Enum.PlayerPresence.Connected then
		return nil, vector.zero, 0, nil
	end

	local root = body:FindFirstChild("HumanoidRootPart")
	local humanoid = body:FindFirstChildOfClass("Humanoid")

	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil, vector.zero, 0, nil
	end

	local size: vector = root.Size
	local legs: number = humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local down = size.y / 2 + legs + 0.5
	local up = size.y / 2 + 1.5
	local half = vector.create(size.x / 2, (up + down) / 2, size.z / 2)
	return root.CFrame * CFrame.new(0, (up - down) / 2, 0), half, vector.magnitude(half), root
end

local function anvil_overlaps(a: CFrame, ha: vector, b: CFrame, hb: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local d = b.Position - a.Position
	local t0, t1, t2 = vector.dot(d, a0), vector.dot(d, a1), vector.dot(d, a2)
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 then return false end
	return true
end

local function anvil_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local c = b.Position - d / 2 - a.Position
	local t0, t1, t2 = vector.dot(c, a0), vector.dot(c, a1), vector.dot(c, a2)
	local u0, u1, u2 = vector.dot(d, a0) / 2, vector.dot(d, a1) / 2, vector.dot(d, a2) / 2
	local v0, v1, v2 = vector.dot(d, b0) / 2, vector.dot(d, b1) / 2, vector.dot(d, b2) / 2
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 + math.abs(u0) then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 + math.abs(u1) then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 + math.abs(u2) then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 + math.abs(v0) then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 + math.abs(v1) then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 + math.abs(v2) then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 + math.abs(u2 * r10 - u1 * r20) then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 + math.abs(u2 * r11 - u1 * r21) then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 + math.abs(u2 * r12 - u1 * r22) then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 + math.abs(u0 * r20 - u2 * r00) then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 + math.abs(u0 * r21 - u2 * r01) then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 + math.abs(u0 * r22 - u2 * r02) then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 + math.abs(u1 * r00 - u0 * r10) then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 + math.abs(u1 * r01 - u0 * r11) then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 + math.abs(u1 * r02 - u0 * r12) then return false end
	local n = (math.abs(u0) + math.abs(u1) + math.abs(u2)) * e
	if math.abs(u1 * t2 - u2 * t1) > x1 * math.abs(u2) + x2 * math.abs(u1) + y0 * math.abs(u1 * r20 - u2 * r10) + y1 * math.abs(u1 * r21 - u2 * r11) + y2 * math.abs(u1 * r22 - u2 * r12) + n then return false end
	if math.abs(u2 * t0 - u0 * t2) > x0 * math.abs(u2) + x2 * math.abs(u0) + y0 * math.abs(u2 * r00 - u0 * r20) + y1 * math.abs(u2 * r01 - u0 * r21) + y2 * math.abs(u2 * r02 - u0 * r22) + n then return false end
	if math.abs(u0 * t1 - u1 * t0) > x0 * math.abs(u1) + x1 * math.abs(u0) + y0 * math.abs(u0 * r10 - u1 * r00) + y1 * math.abs(u0 * r11 - u1 * r01) + y2 * math.abs(u0 * r12 - u1 * r02) + n then return false end
	local w00, w10, w20 = v1 * r02 - v2 * r01, v1 * r12 - v2 * r11, v1 * r22 - v2 * r21
	local w01, w11, w21 = v2 * r00 - v0 * r02, v2 * r10 - v0 * r12, v2 * r20 - v0 * r22
	local w02, w12, w22 = v0 * r01 - v1 * r00, v0 * r11 - v1 * r10, v0 * r21 - v1 * r20
	if math.abs(t0 * w00 + t1 * w10 + t2 * w20) > x0 * math.abs(w00) + x1 * math.abs(w10) + x2 * math.abs(w20) + y1 * math.abs(v2) + y2 * math.abs(v1) + n then return false end
	if math.abs(t0 * w01 + t1 * w11 + t2 * w21) > x0 * math.abs(w01) + x1 * math.abs(w11) + x2 * math.abs(w21) + y0 * math.abs(v2) + y2 * math.abs(v0) + n then return false end
	if math.abs(t0 * w02 + t1 * w12 + t2 * w22) > x0 * math.abs(w02) + x1 * math.abs(w12) + x2 * math.abs(w22) + y0 * math.abs(v1) + y1 * math.abs(v0) + n then return false end
	return true
end

local function anvil_inside(part: BasePart): { Player }
	local out = {}

	if not part:IsDescendantOf(workspace) then
		return out
	end

	local pcf = part.CFrame
	local phalf: vector = part.Size / 2
	local pat, preach = pcf.Position, vector.magnitude(phalf)

	for _, player in anvil_zone_players:GetPlayers() do
		local cf, half, reach = anvil_body(player)

		if cf ~= nil and vector.magnitude(pat - cf.Position) <= reach + preach and anvil_overlaps(pcf, phalf, cf, half) then
			table.insert(out, player)
		end
	end

	return out
end

local function anvil_zone_step(dt: number)
	anvil_zone_time += dt
	local time = anvil_zone_time
	local last = anvil_zone_last
	local seen = anvil_zone_spare
	local bodies = {}

	for _, player in anvil_zone_players:GetPlayers() do
		local cf, half, reach, root = anvil_body(player)

		if cf ~= nil then
			local at = cf.Position
			local was = last[root]
			local moved = nil

			if was == nil then
				was = { at = at, since = time, speed = 0 }
			elseif at ~= was.at then
				local d = at - was.at
				local far = vector.magnitude(d)
				local speed = 0

				if far > math.min(half.x, half.y, half.z) then
					speed = vector.magnitude((root :: BasePart).AssemblyLinearVelocity)

					if far <= math.max(speed, was.speed) * (time - was.since) * 1.5 then
						moved = d
					end
				end

				was.at = at
				was.since = time
				was.speed = speed
			end

			seen[root] = was
			table.insert(bodies, { player, cf, half, reach, moved })
		end
	end

	anvil_zone_last = seen
	anvil_zone_spare = last
	table.clear(last)

	for part, zone in anvil_zones do
		local now = {}
		local crossed = nil

		if part:IsDescendantOf(workspace) then
			local pcf = part.CFrame
			local phalf: vector = part.Size / 2
			local pat, preach = pcf.Position, vector.magnitude(phalf)

			for _, b in bodies do
				local cf, d = b[2], b[5]

				if vector.magnitude(pat - cf.Position) <= b[4] + preach and anvil_overlaps(pcf, phalf, cf, b[3]) then
					now[b[1]] = true
				elseif d ~= nil and vector.magnitude(pat - cf.Position + d / 2) <= b[4] + preach + vector.magnitude(d) / 2 and anvil_sweeps(pcf, phalf, cf, b[3], d) then
					crossed = crossed or {}
					crossed[b[1]] = true
				end
			end
		end

		for _, h in table.clone(zone.heard) do
			if h.live then
				if crossed ~= nil then
					for _, b in bodies do
						local player = b[1]

						if crossed[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
							local stay = anvil_life(part)
							task.spawn(h.f, player, stay)
							anvil_life_end(stay)
						end
					end
				end

				for player, stay in h.inside do
					if not now[player] then
						h.inside[player] = nil
						anvil_life_end(stay)
					end
				end

				for _, b in bodies do
					local player = b[1]

					if now[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
						local stay = anvil_life(part)
						h.inside[player] = stay
						task.spawn(h.f, player, stay)
					end
				end
			end
		end
	end
end

local function anvil_zone_drop(part: BasePart, h: any)
	local zone = anvil_zones[part]

	if not h.live then
		return
	end

	h.live = false

	for player, stay in h.inside do
		h.inside[player] = nil
		anvil_life_end(stay)
	end

	if zone ~= nil then
		local i = table.find(zone.heard, h)

		if i ~= nil then
			table.remove(zone.heard, i)
		end

		if #zone.heard == 0 then
			anvil_zones[part] = nil
			zone.gone:Disconnect()

			if next(anvil_zones) == nil and anvil_zone_beat ~= nil then
				anvil_zone_beat:Disconnect()
				anvil_zone_beat = nil
				table.clear(anvil_zone_last)
			end
		end
	end
end

local function anvil_entered(part: BasePart): any
	return {
		Connect = function(_, f)
			local h = { f = f, inside = {}, live = true }
			local zone = anvil_zones[part]

			if zone == nil then
				zone = { heard = {} }

				zone.gone = part.Destroying:Connect(function()
					for _, x in table.clone(zone.heard) do
						anvil_zone_drop(part, x)
					end
				end)

				anvil_zones[part] = zone
			end

			table.insert(zone.heard, h)

			if anvil_zone_beat == nil then
				anvil_zone_beat = game:GetService("RunService").Heartbeat:Connect(anvil_zone_step)
			end

			return {
				Disconnect = function()
					anvil_zone_drop(part, h)
				end,
			}
		end,
	}
end

local anvil_in_players = game:GetService("Players")
local anvil_in_list = {}
local anvil_in_waits = {}

local function anvil_in_come(player: Player)
	anvil_in_waits[player] = nil

	if player.Parent == nil or table.find(anvil_in_list, player) ~= nil then
		return
	end

	table.insert(anvil_in_list, player)
end

local function anvil_in_join(player: Player)
	if anvil_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		anvil_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			anvil_in_come(player)
		end
	end)

	anvil_in_waits[player] = watch
end

anvil_in_players.PlayerAdded:Connect(anvil_in_join)

anvil_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = anvil_in_waits[player]

	if watch ~= nil then
		anvil_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(anvil_in_list, player)

	if i ~= nil then
		table.remove(anvil_in_list, i)
	end
end)

for _, player in anvil_in_players:GetPlayers() do
	anvil_in_join(player)
end

local function anvil_playing(): { Player }
	return table.clone(anvil_in_list)
end

local function anvil_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not anvil_same(v, b[k]) then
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

local anvil_syncs = {}
local anvil_sync_due = {}
local anvil_sync_going = false

local function anvil_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = anvil_sync_copy(x)
	end

	return out
end

local function anvil_sync_send()
	anvil_sync_going = false

	for s in anvil_sync_due do
		local v = s.get()

		if not anvil_same(v, s.sent) then
			s.sent = anvil_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(anvil_sync_due)
end

local function anvil_synced(i: number)
	local s = anvil_syncs[i]

	if s == nil then
		return
	end

	anvil_sync_due[s] = true

	if not anvil_sync_going then
		anvil_sync_going = true
		task.defer(anvil_sync_send)
	end
end

local function anvil_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = anvil_sync_copy(get()) }
	local first = anvil_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not anvil_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
end

local anvil_scope: { any }? = nil

type AnvilSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function anvil_set(): AnvilSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function anvil_show_each(set: AnvilSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function anvil_show(set: AnvilSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		anvil_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function anvil_show_sets(item: any?, field: string?, ...: AnvilSet)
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
local function anvil_join(sets: { AnvilSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end

local function anvil_leave(sets: { AnvilSet }, show: (any?, string?) -> ())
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

local function anvil_follow(instance: Instance, show: () -> (), ...: AnvilSet)
	show()
	local sets = { ... }
	anvil_join(sets, show)

	local function stop()
		anvil_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, instance)
end

local function anvil_remake(owner: Instance, body: () -> (), ...: AnvilSet)
	local sets = { ... }
	local made, inner = {}, {}

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = anvil_scope
		anvil_scope = inner
		local ok, err = pcall(body)
		anvil_scope = outer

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
		anvil_leave(sets, show)
		clear()
	end

	anvil_join(sets, show)
	run()

	if anvil_scope ~= nil then
		table.insert(anvil_scope, stop)
	end

	anvil_until({ Disconnect = stop }, owner)
end

local anvil_shows = {
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	anvil_set(), -- Logbook.flown
	false,
	anvil_set(), -- Logbook.landings
	anvil_set(), -- Logbook.money
}

local anvil_tags = game:GetService("CollectionService")

local function anvil_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function anvil_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function anvil_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in anvil_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function anvil_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return anvil_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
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

			local gone = anvil_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = anvil_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in anvil_tags:GetTagged(tag) do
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

local anvil_names_Plane = {"Trainer", "Airliner", "Jet"}

local function anvil_Craft_pilot(i: Instance): any
	local v = i:GetAttribute("pilot")

	if typeof(v) == "InstanceHandle" then
		v = v:Get()

		if v ~= nil and v.Parent ~= nil and v:IsA("Player") then
			return v
		end
	end

	return nil
end

local function anvil_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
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
		elseif anvil_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function anvil_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local anvil_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local anvil_kids_Shell__Body = {"Part", "Hold", "VectorForce"}
local anvil_kids_Shell = {"Model", "Body", anvil_kids_Shell__Body, "Seat", "Seat"}

local function anvil_is_Shell(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Body")

	if anvil_as_kids(c1, anvil_kids_Shell__Body) == nil then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("Seat")

	if c2 == nil or not c2:IsA("Seat") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local Phase_Parked = table.freeze({"Parked"})
local Happened_Nothing = table.freeze({"Nothing"})
local anvil_remotes = Instance.new("Folder")
anvil_remotes.Name = "AnvilRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = anvil_remotes
local remote_fly = Instance.new("RemoteEvent")
remote_fly.Name = "fly"
remote_fly.Parent = anvil_remotes
local remote_park = Instance.new("RemoteEvent")
remote_park.Name = "park"
remote_park.Parent = anvil_remotes
local remote_crashed = Instance.new("RemoteEvent")
remote_crashed.Name = "crashed"
remote_crashed.Parent = anvil_remotes
local remote_jobs_here = Instance.new("RemoteEvent")
remote_jobs_here.Name = "jobs_here"
remote_jobs_here.Parent = anvil_remotes
local remote_take_job = Instance.new("RemoteEvent")
remote_take_job.Name = "take_job"
remote_take_job.Parent = anvil_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = anvil_remotes
local remote_start_rings = Instance.new("RemoteEvent")
remote_start_rings.Name = "start_rings"
remote_start_rings.Parent = anvil_remotes
local remote_synced_weather = Instance.new("RemoteEvent")
remote_synced_weather.Name = "synced_weather"
remote_synced_weather.Parent = anvil_remotes
local anvil_reply = Instance.new("RemoteEvent")
anvil_reply.Name = "anvil reply"
anvil_reply.Parent = anvil_remotes
anvil_remotes.Parent = game:GetService("ReplicatedStorage")

local function anvil_answer(player: Player, n: number, ok: boolean?, value: any?)
	if player.Parent ~= nil then
		anvil_reply:FireClient(player, n, ok, value)
	end
end

local function anvil_unanswered(player: Player, n: any)
	if type(n) == "number" then
		anvil_answer(player, n, false)
	end
end

local function anvil_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return function(player)
		local now = os.clock()
		local bucket = buckets[player]

		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end

		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now

		if calls < 1 then
			bucket[1] = calls
			return false
		end

		bucket[1] = calls - 1
		return true
	end
end

local remote_fly_limit = anvil_limit(1)
local remote_park_limit = anvil_limit(1)
local remote_crashed_limit = anvil_limit(1)
local remote_jobs_here_limit = anvil_limit(2)
local remote_take_job_limit = anvil_limit(2)
local remote_buy_limit = anvil_limit(1)
local remote_start_rings_limit = anvil_limit(1)
local anvil_readuint, anvil_readint
local anvil_pack, anvil_unpack = {}, {}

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

	anvil_readuint, anvil_readint = readuint, readint

	function anvil_unpack.fly(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at + 1 > len then
			return false
		end

		local a2 = buffer.readu8(b, at)

		if a2 > 2 then
			return false
		end

		if at + 1 ~= len then
			return false
		end

		return true, a1, a2
	end

	function anvil_unpack.crashed(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 3 then
			return false
		end

		return true, a1
	end

	function anvil_unpack.take_job(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function anvil_unpack.buy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 2 then
			return false
		end

		return true, a1
	end

	function anvil_pack.synced_weather(a1)
		local out, at = buffer.create(28), 0
		local p1 = a1.wind
		buffer.writef32(out, at, p1.X)
		buffer.writef32(out, at + 4, p1.Y)
		buffer.writef32(out, at + 8, p1.Z)
		buffer.writef64(out, at + 12, a1.gusts)
		buffer.writef64(out, at + 20, a1.seed)
		return out
	end
end

-- How a data store keeps each kind of value: JSON, so a Vector3 is three
-- numbers and an enum's case is its name. A value that does not fit its
-- shape gives false.
local function anvil_decode(shape: any, raw: any): (boolean, any)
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

		return anvil_decode(shape.maybe, raw)
	elseif type(raw) ~= "table" then
		return false, nil
	elseif shape.list then
		-- An item that does not fit is left out.
		local out = {}

		for _, item in ipairs(raw) do
			local fits, value = anvil_decode(shape.list, item)

			if fits and value ~= nil then
				table.insert(out, value)
			end
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in raw do
			local key_fits, key = anvil_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			local fits, value = anvil_decode(shape.map, item)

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
				fits, value = anvil_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			elseif item ~= false then
				fits, value = anvil_decode(shape.key, item)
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

		local fits, value = anvil_decode(field[2], v)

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
local function anvil_encode(shape: any, v: any): (boolean, any)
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

		return anvil_encode(shape.maybe, v)
	elseif shape.list then
		local out = {}

		for _, item in v do
			local fits, value = anvil_encode(shape.list, item)

			if not fits then
				return false, nil
			end

			table.insert(out, value)
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in v do
			local fits, value = anvil_encode(shape.map, item)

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
		local fits, value = anvil_encode(field[2], v[field[1]])

		if not fits then
			return false, nil
		end

		out[field[1]] = value
	end

	return true, out
end

local anvil_sending = false
local anvil_changed = {}

-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function anvil_send()
	anvil_sending = false

	for saved in anvil_changed do
		local all = saved.changed_all
		saved.changed_all = false

		for player, record in saved.saves do
			if all or saved.changed[record] then
				local last = saved.sent[record]
				local first = last == nil

				if first then
					last = {}
					saved.sent[record] = last
				end

				local out, any = {}, first

				for _, field in saved.fields do
					local name = field[1]
					local v = record[name]

					if v == nil then
						if last[name] ~= nil then
							last[name] = nil
							out["-nil"] = out["-nil"] or {}
							table.insert(out["-nil"], name)
							any = true
						end
					else
						local fits, value = anvil_encode(field[2], v)

						if fits and (first or not anvil_same(last[name], value)) then
							out[name] = value
							last[name] = value
							any = true
						end
					end
				end

				if any then
					saved.remote:FireClient(player, out)
				end
			end
		end

		table.clear(saved.changed)
	end

	table.clear(anvil_changed)
end

local function anvil_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end

	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end

	anvil_changed[saved] = true

	if not anvil_sending then
		anvil_sending = true
		task.defer(anvil_send)
	end
end

-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local anvil_mirrors = nil

local function anvil_mirror_remote(name: string): RemoteEvent
	if anvil_mirrors == nil then
		anvil_mirrors = Instance.new("Folder")
		anvil_mirrors.Name = "AnvilSaved"
		anvil_mirrors.Parent = game:GetService("ReplicatedStorage")
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = anvil_mirrors
	return remote
end

local function anvil_mirror_kind(kind: any, name: string, fields: { any })
	kind.fields = fields
	kind.saves = kind.of
	kind.changed = {}
	kind.sent = setmetatable({}, { __mode = "k" })
	kind.changed_all = false
	kind.remote = anvil_mirror_remote(name)

	kind.added:Connect(function(_, record)
		anvil_dirty(kind, record)
	end)
end

local function anvil_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local handlers = {}

	return {
		name = name,
		-- Its data store: its name, or the old name `@was` gives.
		store = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		touched = touched,
		changed = {},
		sent = setmetatable({}, { __mode = "k" }),
		changed_all = false,
		saves = {},
		sessions = {},
		handlers = handlers,
		loaded = {
			Connect = function(_, f)
				table.insert(handlers, f)

				return {
					Disconnect = function()
						local i = table.find(handlers, f)

						if i ~= nil then
							table.remove(handlers, i)
						end
					end,
				}
			end,
		},
	}
end

local function anvil_saved_start(kinds: { any }, products: { [number]: { any } }?, play: any?)
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	local HttpService = game:GetService("HttpService")

	-- A join waits this long for another server to let go of a player's
	-- save, then takes it; a lock no save has touched for STALE is taken at
	-- once. Each save is written every EVERY seconds, which keeps its lock.
	local WAIT, STALE, EVERY = 30, 180, 60

	-- Codes that no retry can mend: a bad request, Studio without API access,
	-- a server shutting down, bad metadata.
	local final = {
		[101] = true, [102] = true, [103] = true, [104] = true, [105] = true, [106] = true,
		[107] = true, [401] = true, [402] = true, [403] = true, [509] = true, [511] = true,
		[512] = true, [513] = true,
	}

	-- Four tries, about 1, 2 and 4 seconds apart, each with up to a second
	-- more at random so servers don't retry together.
	-- In a test, `crash(after_writes: n)` stops this server just after its
	-- next n writes: each thread that asked for a request before then never
	-- hears back, nothing more is written, and the locks stay. Players who
	-- join again come to what is in effect a new server.
	local crash = { epoch = 0, writes = nil, sessions = setmetatable({}, { __mode = "k" }) }

	local function hang()
		while true do
			task.wait(3600)
		end
	end

	local function attempt(f, at: number)
		if at ~= crash.epoch then
			hang()
		end

		local err

		for try = 1, 4 do
			local ok, result = pcall(f)

			if at ~= crash.epoch then
				hang()
			end

			if ok then
				return true, result
			end

			err = result
			local text = tostring(err)
			local code = tonumber(string.match(text, "^(%d%d%d):"))

			if (code ~= nil and final[code]) or string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end

			if try < 4 then
				task.wait(2 ^ (try - 1) + math.random())
			end
		end

		return false, err
	end

	-- In Studio every store is opened under the scope "studio", so a
	-- playtest never loads, locks or writes a live player's save.
	local studio = game:GetService("RunService"):IsStudio()

	local function open(name: string): DataStore
		if studio then
			return DataStoreService:GetDataStore(name, "studio")
		end

		return DataStoreService:GetDataStore(name)
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = open(saved.store)
			stores[saved] = s
		end

		return s
	end

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = open("AnvilTrades")
		end

		return trades
	end

	-- Studio without access to data stores says so once, not for each save
	-- of each player.
	local told = false

	local function not_loaded(saved, player, err)
		local text = tostring(err)

		if studio and (string.find(text, "403", 1, true) or string.find(text, "publish", 1, true)) then
			if not told then
				told = true

				if string.find(text, "publish", 1, true) then
					warn("This place is not published, so it has no data stores: saves start fresh and are not kept")
				else
					warn("Studio has no access to data stores (File, Experience Settings, Security), so saves start fresh and are not kept")
				end
			end

			return
		end

		warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
	end

	local function wrote(_: number) end

	-- One write, with the lock checked inside the same UpdateAsync: if
	-- another server has taken the save, nothing is written and this server
	-- stops saving it. Keys the struct doesn't know are kept, so an older
	-- server never erases what a newer one added.
	local function write(saved, player, session)
		local record = session.record
		local last = session.final
		local lost, left_out = false, 0

		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function(data, info)
				local meta = if info then info:GetMetadata() else {}

				if meta.anvil_lock ~= session.lock then
					lost = true
					return nil
				end

				lost, left_out = false, 0
				local out = if type(data) == "table" then data else {}

				-- A trade not yet marked in AnvilTrades is written as if it
				-- hadn't happened; once marked, with what it changed as it
				-- was before, which a load reads unless the trade is done.
				local trade = session.trade
				local hide = trade ~= nil and not trade.marked

				for _, field in saved.fields do
					local v = record[field[1]]

					if hide and trade.changed[field[1]] then
						out[field[1]] = trade.before[field[1]]
					elseif v == nil then
						out[field[1]] = nil
					else
						local fits, value = anvil_encode(field[2], v)

						if fits then
							out[field[1]] = value
						else
							left_out += 1
						end
					end

					if field[4] ~= nil then
						out[field[4]] = nil
					end
				end

				-- The purchases given, newest last, so none is given twice.
				out.anvil_receipts = if #session.bought > 0 then table.clone(session.bought) else nil

				out.anvil_trade = if trade ~= nil and trade.marked
					then { id = trade.id, before = trade.before, cleared = trade.cleared }
					else nil

				if last then
					meta.anvil_lock = nil
				end

				return out, { player.UserId }, meta
			end)
		end, session.epoch)

		if ok and not lost then
			wrote(session.epoch)
		end

		session.ok = ok and not lost

		if lost then
			session.live = false
			warn(`{saved.name} for {player.Name} was taken by another server, so this one stops saving it`)
		elseif not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		else
			if last then
				session.live = false
			end

			if left_out > 0 then
				warn(`{saved.name} for {player.Name}: a value was NaN, infinite or not UTF-8, so its field keeps what was saved before`)
			end
		end
	end

	-- Saves of one player's record run one at a time, in order; a save asked
	-- for while one runs is one more write after it, of the latest record.
	local busy = 0

	local function save(saved, player, session, last)
		if not session.live then
			return
		end

		if last then
			-- A trade under way ends first, so the last save holds its end.
			while session.trade ~= nil and session.live do
				task.wait()
			end

			if not session.live then
				return
			end

			session.final = true
		end

		if session.busy then
			session.again = true
			return
		end

		session.busy = true
		busy += 1

		repeat
			session.again = false
			write(saved, player, session)
		until not session.again or not session.live

		session.busy = false
		busy -= 1
	end

	-- A save written now, after any already running, with what the record
	-- holds now: whether it was written.
	local function save_now(saved, player, session)
		session.ok = false
		save(saved, player, session, false)

		while session.busy do
			task.wait()
		end

		return session.ok and session.live
	end

	local function load(saved, player)
		local key = "player_" .. player.UserId
		local lock = HttpService:GenerateGUID(false)
		local started = os.clock()
		local at = crash.epoch
		local ok, err, blocked, taken, raw

		while true do
			ok, err = attempt(function()
				store(saved):UpdateAsync(key, function(data, info)
					local meta = if info then info:GetMetadata() else {}
					local held = meta.anvil_lock
					blocked, taken = false, false

					if held ~= nil and held ~= lock then
						if DateTime.now().UnixTimestampMillis - info.UpdatedTime < STALE * 1000
							and os.clock() - started < WAIT

						then
							blocked = true
							return nil
						end

						taken = true
					end

					raw = data
					meta.anvil_lock = lock
					return (if data == nil then {} else data), { player.UserId }, meta
				end)
			end, at)

			if ok and not blocked then
				wrote(at)
			end

			if not ok or not blocked or player.Parent == nil then
				break
			end

			task.wait(3)
		end

		ok = ok and not blocked

		-- A save that holds a trade: done, or still pending and undone now,
		-- so the server that started it can't finish it after this one read.
		local held = if ok and type(raw) == "table" then raw.anvil_trade else nil

		if type(held) == "table" and type(held.id) == "string" then
			local status, changed = nil, false

			ok, err = attempt(function()
				trade_store():UpdateAsync(held.id, function(old)
					status, changed = old, false

					if old == "pending" then
						status, changed = "undone", true
						return "undone"
					end

					return nil
				end)
			end, at)

			if ok and changed then
				wrote(at)
			end

			if ok and status == "undone" then
				if type(held.before) == "table" then
					for name, v in held.before do
						raw[name] = v
					end
				end

				if type(held.cleared) == "table" then
					for _, name in held.cleared do
						raw[name] = nil
					end
				end
			end
		end

		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end

		local record = saved.fresh()

		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {}, trade = nil, epoch = at,
		}

		crash.sessions[session] = true

		if ok then
			if type(raw) == "table" and type(raw.anvil_receipts) == "table" then
				for _, id in raw.anvil_receipts do
					if type(id) == "string" and not session.receipts[id] then
						session.receipts[id] = true
						table.insert(session.bought, id)
					end
				end
			end

			if type(raw) == "table" then
				for _, field in saved.fields do
					local v = raw[field[1]]

					if v == nil and field[4] ~= nil then
						v = raw[field[4]]
					end

					if v ~= nil then
						local fits, value = anvil_decode(field[2], v)

						if fits then
							record[field[1]] = value
						end
					end
				end
			end
		elseif player.Parent ~= nil then
			not_loaded(saved, player, err)
		end

		if player.Parent == nil then
			-- Left while it loaded: let go of the lock.
			save(saved, player, session, true)
			return
		end

		saved.saves[player] = record
		saved.sessions[player] = session

		if saved.mirror then
			saved.mirror(saved, record)
		end

		for _, f in saved.handlers do
			task.spawn(f, player, record)
		end

		-- Each player's first save comes at a random time in the period, so
		-- servers that start together don't all write together.
		task.wait(math.random() * EVERY)

		while session.live and not session.final do
			save(saved, player, session, false)
			task.wait(EVERY)
		end
	end

	local function join(player)
		for _, saved in kinds do
			task.spawn(load, saved, player)
		end
	end

	Players.PlayerAdded:Connect(join)

	-- A purchase of a product: given once, in the player's save, which is
	-- written before Roblox hears it was given. If anything fails, Roblox
	-- is told it is not given yet, and asks again later, on this server or
	-- the next one the player joins.
	if products ~= nil then
		local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

		game:GetService("MarketplaceService").ProcessReceipt = function(info)
			local product = products[info.ProductId]

			if product == nil then
				warn(`a purchase of product {info.ProductId}, which this game doesn't sell, waits`)
				return NOT_YET
			end

			local saved, give = product[1], product[3]
			local player = Players:GetPlayerByUserId(info.PlayerId)

			-- Bought outside the game, it comes as they join: wait for their save.
			local started = os.clock()

			while player ~= nil and player.Parent ~= nil and saved.sessions[player] == nil and os.clock() - started < 60 do
				task.wait(0.5)
			end

			local session = if player ~= nil then saved.sessions[player] else nil

			if session == nil or not session.live then
				return NOT_YET
			end

			local id = tostring(info.PurchaseId)

			if not session.receipts[id] then
				local given, err = pcall(give, player, saved.saves[player])

				if not given then
					task.spawn(error, err, 0)
					return NOT_YET
				end

				session.receipts[id] = true
				table.insert(session.bought, id)

				if #session.bought > 100 then
					session.receipts[table.remove(session.bought, 1)] = nil
				end
			end

			if save_now(saved, player, session) then
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end

			return NOT_YET
		end
	end

	for _, player in Players:GetPlayers() do
		join(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local session = saved.sessions[player]
			saved.saves[player] = nil
			saved.sessions[player] = nil

			if session ~= nil then
				task.spawn(save, saved, player, session, true)
			end
		end
	end)

	-- Roblox says this server will restart, for an update or for its own
	-- maintenance, usually some minutes ahead: every save is written at
	-- once, and keeps its lock, since the players are still here.
	game.ServerRestartScheduled:Connect(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, false)
			end
		end
	end)

	game:BindToClose(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, true)
			end
		end

		local started = os.clock()

		while busy > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end

local anvil_shape_Job = {}
local anvil_shape_Landing = {}

local function _1()
	return workspace:GetServerTimeNow()
end

anvil_shape_Job.fields = {
	{"from", "int", nil},
	{"to", "int", nil},
	{"load", "int", nil},
	{"pay", "int", nil},
	{"plane", {cases = {"Trainer", "Airliner", "Jet"}}, nil},
	{"due", "number", _1},
}

anvil_shape_Landing.fields = {
	{"airport", "string", nil},
	{"runway", "string", nil},
	{"grade", "string", nil},
	{"sink", "number", nil},
	{"off_centre", "number", nil},
	{"down", "number", nil},
	{"bounces", "int", nil},
	{"on_runway", "bool", nil},
}

local Logbook = anvil_saved("Logbook", function()
	return {money = 300, flown = 0, landings = 0, best_grade = "-", jobs = 0, owned = {[0] = true}, best_rings = 0}
end, {
	{"money", "int", nil},
	{"flown", "number", nil},
	{"landings", "int", nil},
	{"best_grade", "string", nil},
	{"jobs", "int", nil},
	{"owned", {key = {cases = {"Trainer", "Airliner", "Jet"}}, set = true}, nil},
	{"best_rings", "number", nil},
}, anvil_dirty)

Logbook.remote = anvil_mirror_remote("Logbook")
local anvil_joined = {}
local anvil_per_players = {}

local function anvil_per_player(fresh: () -> any, keys: { string }, life: { string }?)
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in anvil_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(anvil_per_players, kind)
	return kind
end

local function anvil_join(p: Player)
	if table.find(anvil_joined, p) ~= nil then
		return
	end

	table.insert(anvil_joined, p)

	for _, kind in anvil_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function anvil_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(anvil_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(anvil_joined, p)

			if i ~= nil then
				table.remove(anvil_joined, i)
			end

			for _, kind in anvil_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		anvil_join(p)
	end
end

local function anvil_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Pilot = anvil_per_player(function()
	return {sortie = nil, job = nil, landing = nil, ring_next = 0, ring_started = workspace:GetServerTimeNow()}
end, { "sortie", "job", "landing", "ring_next", "ring_started" })

anvil_mirror_kind(Pilot, "Pilot", {
	{"job", {maybe = anvil_shape_Job}, nil},
	{"landing", {maybe = anvil_shape_Landing}, nil},
	{"ring_next", "int", nil},
	{"ring_started", "number", nil},
})

anvil_per_player_start()

@native local function knots(mps: number)
	return mps * 1.943844
end

local function mps_of(speed: number)
	return speed / 1.943844
end

local function feet(metres_: number)
	return metres_ * 3.28084
end

local function feet_per_minute(mps: number)
	return mps * 3.28084 * 60
end

@native local function studs(metres_: number)
	return metres_ / 0.5
end

@native local function metres(studs_: number)
	return studs_ * 0.5
end

local function density(height: number)
	local h: number = math.clamp(height, -500, 11000)
	local temperature: number = 288.15 - 0.0065 * h
	return 1.225 * (temperature / 288.15) ^ 4.2559
end

local function Plane_title(self: number)
	if self == 0 then
		return "Trainer"
	elseif self == 1 then
		return "Airliner"
	else
		return "Jet"
	end
end

local function Plane_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 2500
	else
		return 6000
	end
end

@native function anvil_top.Plane_seats(self: number)
	if self == 0 then
		return 3
	elseif self == 1 then
		return 150
	else
		return 1
	end
end

@native local function Plane_frame(self: number)
	if self == 0 then
		return anvil_top.trainer()
	elseif self == 1 then
		return anvil_top.airliner()
	else
		return anvil_top.jet()
	end
end

function anvil_top.Airframe_mass(self: {any}, fuel: number)
	return self.empty + fuel
end

function anvil_top.Airframe_spring(self: {any})
	local self_legs: {any} = self.legs
	local share: number = anvil_top.Airframe_mass(self, self.fuel) / #self_legs
	local travel: number = (self_legs[1] or anvil_past_end(self_legs, 1)).travel
	local stiff: number = share * 9.81 / (travel * self.sag)
	return stiff, 1.5 * math.sqrt(stiff * share)
end

function anvil_top.Airframe_aspect(self: {any})
	local self_span: number = self.span
	return self_span * self_span / self.wing
end

function anvil_top.trainer()
	return {plane = 0, empty = 920, fuel = 80, wing = 16.2, span = 11, chord = 1.5, inertia = Vector3.new(1825, 2667, 1285), lift_zero = 0.3, lift_slope = 4.6, stall_angle = 0.26, flap_lift = 0.7, oswald = 0.6, drag_zero = 0.032, flap_drag = 0.05, gear_drag = 0, thrust = 2300, propeller = true, prop_speed = 90, burn = 0.06, spool = 1.5, wash = 14, pitch_zero = 0.04, pitch_stability = 0.9, pitch_damping = 12, elevator = 0.3, trim_power = 0.06, roll_damping = 0.47, aileron = 0.05, dihedral = 0.09, yaw_stability = 0.065, yaw_damping = 0.1, rudder = 0.025, side_force = 0.31, steering = 0.4, legs = {{at = Vector3.new(0, -1.5, -1.6), travel = 0.25, steers = true, brakes = false}, {at = Vector3.new(-1.2, -1.5, 0.3), travel = 0.25, steers = false, brakes = true}, {at = Vector3.new(1.2, -1.5, 0.3), travel = 0.25, steers = false, brakes = true}}, hard_points = {Vector3.new(0, -0.2, -3.6), Vector3.new(0, 0.2, 4.6), Vector3.new(-5.4, 0.5, 0.2), Vector3.new(5.4, 0.5, 0.2), Vector3.new(0, 1.4, 0)}, limit_speed = 84, limit_load = 4.4, limit_sink = 3.6, rotate = 55, approach = 65, cruise = 110, afterburner = 1, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

function anvil_top.airliner()
	return {plane = 1, empty = 52000, fuel = 13000, wing = 122.6, span = 34, chord = 4.2, inertia = Vector3.new(4600000, 6300000, 2000000), lift_zero = 0.25, lift_slope = 5.5, stall_angle = 0.24, flap_lift = 1.2, oswald = 0.8, drag_zero = 0.022, flap_drag = 0.06, gear_drag = 0.015, thrust = 230000, propeller = false, burn = 2.2, spool = 5, pitch_zero = 0.03, pitch_stability = 1.1, pitch_damping = 20, elevator = 0.3, trim_power = 0.06, roll_damping = 0.5, aileron = 0.04, dihedral = 0.1, yaw_stability = 0.1, yaw_damping = 0.15, rudder = 0.03, side_force = 0.6, steering = 0.35, legs = {{at = Vector3.new(0, -3.6, -12.5), travel = 0.45, steers = true, brakes = false}, {at = Vector3.new(-3.8, -3.6, 1.2), travel = 0.45, steers = false, brakes = true}, {at = Vector3.new(3.8, -3.6, 1.2), travel = 0.45, steers = false, brakes = true}}, hard_points = {Vector3.new(0, -1.6, -18.5), Vector3.new(0, -0.5, 18), Vector3.new(-17, 0.8, 3), Vector3.new(17, 0.8, 3), Vector3.new(0, 6, 16)}, limit_speed = 180, limit_load = 2.5, limit_sink = 3, rotate = 140, approach = 140, cruise = 300, prop_speed = 0, afterburner = 1, wash = 0, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

function anvil_top.jet()
	return {plane = 2, empty = 9000, fuel = 3000, wing = 27.9, span = 9.45, chord = 3.45, inertia = Vector3.new(75674, 85552, 12875), lift_zero = 0.05, lift_slope = 4, stall_angle = 0.35, flap_lift = 0.3, oswald = 0.8, drag_zero = 0.021, flap_drag = 0.03, gear_drag = 0.012, thrust = 76000, propeller = false, afterburner = 1.65, burn = 2.5, spool = 3, pitch_zero = 0.01, pitch_stability = 0.6, pitch_damping = 6, elevator = 0.2, trim_power = 0.04, roll_damping = 0.3, aileron = 0.025, dihedral = 0.05, yaw_stability = 0.08, yaw_damping = 0.12, rudder = 0.02, side_force = 0.5, steering = 0.3, legs = {{at = Vector3.new(0, -2, -4.5), travel = 0.3, steers = true, brakes = false}, {at = Vector3.new(-1.2, -2, 0.6), travel = 0.3, steers = false, brakes = true}, {at = Vector3.new(1.2, -2, 0.6), travel = 0.3, steers = false, brakes = true}}, hard_points = {Vector3.new(0, 0, -8.5), Vector3.new(0, -0.6, 6.8), Vector3.new(-4.7, 0, 2), Vector3.new(4.7, 0, 2), Vector3.new(0, 3.2, 5.5)}, limit_speed = 400, limit_load = 9, limit_sink = 3.5, rotate = 150, approach = 160, cruise = 450, prop_speed = 0, wash = 0, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

@native local function Airport_along(self: {any}, way: number)
	local r: number = math.rad(self.heading)
	return Vector3.new(math.sin(r), 0, -math.cos(r)) * way
end

local function Airport_across(self: {any})
	local a: vector = Airport_along(self, 1)
	return Vector3.new(-a.Z, 0, a.X)
end

function anvil_top.Airport_runway(self: {any})
	local self_centre: vector = self.centre
	return CFrame.lookAt(self_centre, self_centre + Airport_along(self, 1))
end

local function Airport_threshold(self: {any}, way: number)
	return self.centre - Airport_along(self, way) * studs(self.length / 2 - 30)
end

@native local function Airport_number(self: {any}, way: number)
	local facing: number = (self.heading + (if way == 1 then 0 else 180)) % 360
	local _2 = math.round(facing / 10)
	if _2 * 0 ~= 0 then anvil_whole("math.round") end
	local n: number = _2
	local shown: number = if n == 0 then 36 else n
	return if shown < 10 then `0{shown}` else `{shown}`
end

function anvil_top.Airport_place_of(self: {any}, at: vector, way: number)
	local from: vector = at - Airport_threshold(self, way)
	return metres(vector.dot(from, Airport_along(self, way))), metres(vector.dot(from, Airport_across(self)))
end

function anvil_top.Airport_on_runway(self: {any}, at: vector)
	local down: number, off: number = anvil_top.Airport_place_of(self, at, 1)
	return down > -40 and down < self.length + 10 and math.abs(off) < self.width / 2 + 3
end

@native function anvil_top.Airport_spots(self: {any})
	local side: vector = Airport_across(self)
	local out: {any} = {}
	local self_centre_: vector = self.centre

	for i = 1, 6 do
		local at: vector = self_centre_ + side * studs(65) + Airport_along(self, 1) * studs((i - 3.5) * 60)
		table.insert(out, CFrame.lookAt(at, at - side))
	end

	return out
end

@native function anvil_top.Airport_distance(self: {any}, other: {any})
	return metres(vector.magnitude(other.centre - self.centre))
end

@native local function airports()
	return {{name = "Gull Bay", code = "GUL", centre = Vector3.new(0, 12, 0), heading = 90, length = 2400, width = 45}, {name = "Pine Ridge", code = "PNR", centre = Vector3.new(11000, 40, -7000), heading = 10, length = 1900, width = 45}, {name = "Coral Key", code = "CRK", centre = Vector3.new(-10000, 8, -9000), heading = 220, length = 1400, width = 45}}
end

local function runway_in_use(airport: {any}, wind: vector)
	return if vector.dot(Airport_along(airport, 1), wind) <= 0 then 1 else -1
end

@native local function nearest(at: vector)
	local all: {any} = airports()
	local best: number = 1

	for i: number, airport: {any} in all do
		if vector.magnitude(airport.centre - at) < vector.magnitude((all[best] or anvil_past_end(all, best)).centre - at) then
			best = i
		end
	end

	return best, metres(vector.magnitude((all[best] or anvil_past_end(all, best)).centre - at))
end

@native local function parked(frame: {any}, at: CFrame)
	return {frame = frame, at = at, fuel = frame.fuel, speed = Vector3.new(0, 0, 0), spin = Vector3.new(0, 0, 0), running = true, thrust = 0, gear = 1, flaps = 0, clock = 0, alpha = 0, airspeed = 0, load = 1, height = 1000, wheels = 0, stalling = false, overspeed = false, afterburner = false, touchdown = nil, wreck = nil}
end

@native local function fly(flight: {any}, controls: {any}, wind: vector, ground_, dt: number)
	if flight.wreck ~= nil then
		return
	end

	flight.clock = math.min(flight.clock + dt, 0.1)
	anvil_top.feel_height(flight, ground_)

	while flight.clock >= 0.004166666666666667 do
		flight.clock -= 0.004166666666666667
		anvil_top.step(flight, controls, wind, ground_)
	end

	anvil_top.check_hard_points(flight, ground_)
end

@native function anvil_top.settle(flight: {any}, ground_, seconds: number)
	local held: {any} = {brakes = 1, pitch = 0, roll = 0, yaw = 0, throttle = 0, flaps = 0, gear_down = true, trim = 0}
	local _3 = math.round(seconds * 60)
	if _3 * 0 ~= 0 then anvil_whole("math.round") end

	for _ = 1, _3 do
		fly(flight, held, Vector3.new(0, 0, 0), ground_, 0.016666666666666666)
	end
end

function anvil_top.feel_height(flight: {any}, ground_)
	local from: vector = flight.at.Position
	local reach: number = studs(300)
	local touch: {any}? = ground_(from, Vector3.new(0, -reach, 0))

	if touch ~= nil then
		flight.height = (from.Y - touch.at.Y) * 0.5
	else
		flight.height = 300
	end
end

function anvil_top.lift_of(frame: {any}, alpha: number, flaps: number)
	local stall: number = frame.stall_angle - flaps * 0.03
	local frame_lift_zero: number = frame.lift_zero
	local frame_lift_slope: number = frame.lift_slope
	local frame_flap_lift: number = frame.flap_lift
	local straight: number = frame_lift_zero + frame_lift_slope * alpha + frame_flap_lift * flaps
	local plate: number = 1.1 * math.sin(2 * alpha)
	local past: number = math.clamp((math.abs(alpha) - stall) / 0.12, 0, 1)
	local top: number = frame_lift_zero + frame_lift_slope * stall * math.sign(alpha) + frame_flap_lift * flaps
	local before: number = if math.abs(alpha) > stall then top else straight
	return math.lerp(before, plate, past), past
end

@native local function to_world(cf: CFrame, v: vector)
	return cf.RightVector * v.X + cf.UpVector * v.Y - cf.LookVector * v.Z
end

@native function anvil_top.to_body(cf: CFrame, v: vector)
	return Vector3.new(vector.dot(v, cf.RightVector), vector.dot(v, cf.UpVector), -vector.dot(v, cf.LookVector))
end

@native function anvil_top.point_of(cf: CFrame, metres_: vector)
	return cf.Position + to_world(cf, metres_ / 0.5)
end

function anvil_top.toward(value: number, goal: number, most: number)
	return if value < goal then math.min(value + most, goal) else math.max(value - most, goal)
end

@native function anvil_top.step(flight: {any}, controls: {any}, wind: vector, ground_)
	local frame: {any} = flight.frame
	local cf: CFrame = flight.at
	local right: vector = cf.RightVector
	local up: vector = cf.UpVector
	local ahead: vector = cf.LookVector
	local flight_fuel: number = flight.fuel
	local mass: number = anvil_top.Airframe_mass(frame, flight_fuel)
	local flight_gear: number = anvil_top.toward(flight.gear, if controls.gear_down then 1 else 0, 0.004166666666666667 / frame.gear_time)
	flight.gear = flight_gear
	local flight_flaps: number = anvil_top.toward(flight.flaps, math.clamp(controls.flaps, 0, 1), 0.004166666666666667 / frame.flap_time)
	flight.flaps = flight_flaps
	local wanted: number = if flight.running and flight_fuel > 0 then math.clamp(controls.throttle, 0, 1) else 0
	local flight_thrust: number = anvil_top.toward(flight.thrust, wanted, 0.004166666666666667 / frame.spool)
	flight.thrust = flight_thrust
	local rho: number = density(cf.Position.Y * 0.5)
	local air: vector = flight.speed - wind
	local v: number = vector.magnitude(air)
	local along: number = vector.dot(air, ahead)
	local across: number = vector.dot(air, right)
	local alpha: number = if v > 1 then math.atan2(-vector.dot(air, up), along) else 0
	local beta: number = if v > 1 then math.asin(math.clamp(across / v, -1, 1)) else 0
	local q: number = 0.5 * rho * v * v
	flight.alpha = alpha
	flight.airspeed = v
	local frame_span: number = frame.span
	local low: number = 16 * flight.height / frame_span
	local ground_effect: number = low * low / (1 + low * low)
	local lift: number, past: number = anvil_top.lift_of(frame, alpha, flight_flaps)
	flight.stalling = past > 0.25 and v > 5
	local induced: number = lift * lift / (math.pi * anvil_top.Airframe_aspect(frame) * frame.oswald) * (0.4 + 0.6 * ground_effect)
	local sideways: number = math.sin(alpha) ^ 2 * past
	local compress: number = math.clamp((v / 340 - 0.85) / 0.2, 0, 1) * 0.04
	local drag: number = frame.drag_zero + frame.flap_drag * flight_flaps + frame.gear_drag * flight_gear + induced + sideways + compress
	local force: vector = Vector3.new(0, -9.81 * mass, 0)

	if v > 1 then
		local wind_dir: vector = air / v
		local lift_dir: vector = vector.normalize(vector.cross(right, wind_dir))
		local frame_wing: number = frame.wing
		force = force + lift_dir * (q * frame_wing * lift)
		force = force - wind_dir * (q * frame_wing * drag)
		force = force - right * (q * frame_wing * frame.side_force * beta)
	end

	local thin: number = rho / 1.225
	local push: number = frame.thrust * flight_thrust * thin ^ 0.75
	local frame_afterburner: number = frame.afterburner
	local flight_afterburner: boolean = frame_afterburner > 1 and flight_thrust > 0.95
	flight.afterburner = flight_afterburner

	if frame.propeller then
		push = push * math.max(0.1, 1 - (along / frame.prop_speed) ^ 2)
	else
		push = push * (1 - 0.3 * math.clamp(along / 340, 0, 1))

		if flight_afterburner then
			push *= frame_afterburner
		end
	end

	force = force + ahead * push
	local burning: number = if flight_afterburner then frame.burn * 2.5 else frame.burn * flight_thrust
	flight.fuel = math.max(0, flight_fuel - (0.08 * frame.burn + burning) * 0.004166666666666667)
	local wash: number = frame.wash * flight_thrust
	local q_tail: number = q + 0.5 * rho * wash * wash
	local slow: number = math.max(v, 5)
	local flight_spin: vector = flight.spin
	local frame_chord: number = frame.chord
	local pitch_rate: number = flight_spin.X * frame_chord / (2 * slow)
	local yaw_rate: number = flight_spin.Y * frame_span / (2 * slow)
	local roll_rate: number = flight_spin.Z * frame_span / (2 * slow)
	local stable_alpha: number = math.clamp(alpha, -0.5, 0.5)
	local pitch: number = q * (frame.pitch_zero + frame.trim_power * controls.trim - frame.pitch_stability * stable_alpha - frame.pitch_damping * pitch_rate) + q_tail * frame.elevator * controls.pitch
	local yaw: number = q * (-frame.yaw_stability * beta - frame.yaw_damping * yaw_rate) - q_tail * frame.rudder * controls.yaw
	local roll: number = q * (frame.dihedral * beta - frame.roll_damping * roll_rate - frame.aileron * controls.roll * (1 - 0.6 * past))
	local frame_wing_: number = frame.wing
	local torque: vector = Vector3.new(pitch * frame_wing_ * frame_chord, yaw * frame_wing_ * frame_span, roll * frame_wing_ * frame_span)
	local aero_up: number = vector.dot(force, up) + 9.81 * mass * up.Y
	local wheel_force: vector, wheel_torque: vector = anvil_top.wheels(flight, controls, ground_)
	force += wheel_force
	torque += wheel_torque
	local flight_load: number = aero_up / (mass * 9.81)
	flight.load = flight_load
	local flight_speed: vector = flight.speed + force / mass * 0.004166666666666667
	flight.speed = flight_speed
	local frame_inertia: vector = frame.inertia
	local flight_spin_: vector = flight.spin + Vector3.new(torque.X / frame_inertia.X, torque.Y / frame_inertia.Y, torque.Z / frame_inertia.Z) * 0.004166666666666667
	flight.spin = flight_spin_
	local turn: number = vector.magnitude(flight_spin_) * 0.004166666666666667
	local moved: vector = flight_speed * 0.008333333333333333

	if turn > 1e-9 then
		flight.at = cf * CFrame.fromAxisAngle(vector.normalize(flight_spin_), turn) + moved
	else
		flight.at = cf + moved
	end

	local frame_limit_speed: number = frame.limit_speed
	flight.overspeed = v > frame_limit_speed

	if v > frame_limit_speed * 1.2 or math.abs(flight_load) > frame.limit_load * 1.5 then
		flight.wreck = 3
	end
end

@native function anvil_top.wheels(flight: {any}, controls: {any}, ground_)
	local force: vector = Vector3.new(0, 0, 0)
	local torque: vector = Vector3.new(0, 0, 0)
	local frame: {any} = flight.frame
	local touching: number = 0

	if flight.gear < 0.99 or flight.height > 30 then
		flight.wheels = 0
		return force, torque
	end

	local cf: CFrame = flight.at
	local up: vector = cf.UpVector
	local spin: vector = to_world(cf, flight.spin)
	local stiff: number, damp: number = anvil_top.Airframe_spring(frame)

	for _, leg: {any} in frame.legs do
		local bottom: vector = anvil_top.point_of(cf, leg.at)
		local leg_travel: number = leg.travel
		local from: vector = bottom + up * studs(leg_travel + 0.5)
		local touch: {any} = ground_(from, up * -studs(leg_travel + 0.5))

		if touch == nil then
			continue
		end

		local leg_travel_: number = leg.travel
		local touch_at: vector = touch.at
		local squeezed: number = leg_travel_ + 0.5 - vector.magnitude(from - touch_at) * 0.5

		if squeezed <= 0 then
			continue
		end

		if touch.water then
			flight.wreck = 1
			continue
		end

		touching += 1
		local arm: vector = (touch_at - cf.Position) * 0.5
		local flight_speed_: vector = flight.speed
		local moving: vector = flight_speed_ + vector.cross(spin, arm)
		local n: vector = touch.normal
		local closing: number = -vector.dot(moving, n)

		if closing > frame.limit_sink then
			flight.wreck = 2
		end

		local hold: number = math.max(0, stiff * math.min(squeezed, leg_travel_) + damp * closing)
		local bottomed: number = math.max(0, squeezed - leg_travel_) * stiff * 20
		local normal: number = hold + bottomed
		local steer_: number = if leg.steers then controls.yaw * frame.steering / (1 + vector.magnitude(flight_speed_) / 15) else 0
		local pointing: vector = to_world(cf, Vector3.new(math.sin(steer_), 0, -math.cos(steer_)))
		local rolling_dir: vector = vector.normalize(pointing - n * vector.dot(pointing, n))
		local side_dir: vector = vector.cross(rolling_dir, n)
		local roll_speed: number = vector.dot(moving, rolling_dir)
		local side_speed: number = vector.dot(moving, side_dir)
		local braking: number = if leg.brakes then frame.braking * math.clamp(controls.brakes, 0, 1) else 0
		local push: vector = n * normal - rolling_dir * ((frame.rolling + braking) * normal * math.clamp(roll_speed / 0.3, -1, 1)) - side_dir * (frame.grip * normal * math.clamp(side_speed / 0.3, -1, 1))
		force += push
		torque = torque + anvil_top.to_body(cf, vector.cross(arm, push))
	end

	if touching > 0 and flight.wheels == 0 and flight.touchdown == nil then
		local flight_speed__: vector = flight.speed
		flight.touchdown = {sink = -flight_speed__.Y, speed = vector.magnitude(Vector3.new(flight_speed__.X, 0, flight_speed__.Z)), at = cf.Position}
	end

	flight.wheels = touching
	return force, torque
end

@native function anvil_top.check_hard_points(flight: {any}, ground_)
	if flight.height > 40 or flight.wreck ~= nil then
		return
	end

	local cf: CFrame = flight.at
	local gear_up: boolean = flight.gear < 0.99

	for _, point: vector in flight.frame.hard_points do
		local tip: vector = anvil_top.point_of(cf, point)
		local cf_Position: vector = cf.Position
		local touch: {any}? = ground_(cf_Position, tip - cf_Position)

		if touch ~= nil then
			flight.wreck = if touch.water then 1 else 0
			return
		end
	end

	if gear_up then
		local belly: vector = anvil_top.point_of(cf, (flight.frame.legs[2] or anvil_past_end(flight.frame.legs, 2)).at)
		local cf_Position_: vector = cf.Position

		if ground_(cf_Position_, belly - cf_Position_) ~= nil then
			flight.wreck = 0
		end
	end
end

anvil_top.SEA = Color3.fromRGB(38, 104, 150)
anvil_top.SAND = Color3.fromRGB(222, 204, 160)
anvil_top.GRASS = Color3.fromRGB(96, 140, 70)
anvil_top.ROCK = Color3.fromRGB(120, 116, 104)
local ASPHALT: Color3 = Color3.fromRGB(52, 54, 58)
local PAINT: Color3 = Color3.fromRGB(236, 236, 230)
local LAMP: Color3 = Color3.fromRGB(255, 214, 120)
anvil_top.CONCRETE = Color3.fromRGB(150, 150, 146)
local GLASS: Color3 = Color3.fromRGB(150, 200, 230)
anvil_top.LEAF = Color3.fromRGB(56, 104, 56)
anvil_top.BARK = Color3.fromRGB(100, 74, 52)
local GATE: Color3 = Color3.fromRGB(255, 120, 40)
anvil_top.PANEL = Color3.fromRGB(16, 22, 30)
local INK: Color3 = Color3.fromRGB(230, 236, 240)
local DIM: Color3 = Color3.fromRGB(140, 150, 160)
anvil_top.GOOD = Color3.fromRGB(110, 220, 130)
local WARN: Color3 = Color3.fromRGB(255, 180, 60)
local ALARM: Color3 = Color3.fromRGB(255, 80, 70)
anvil_top.SKY = Color3.fromRGB(70, 140, 210)
anvil_top.EARTH = Color3.fromRGB(140, 100, 60)

function anvil_top.livery(plane: number)
	if plane == 0 then
		return Color3.fromRGB(200, 60, 50)
	elseif plane == 1 then
		return Color3.fromRGB(40, 90, 170)
	else
		return Color3.fromRGB(110, 120, 130)
	end
end

function anvil_top.pieces(plane: number)
	local stripe: Color3 = anvil_top.livery(plane)

	if plane == 0 then
		return {{name = "Fuselage", size = Vector3.new(1.3, 1.5, 6.4), at = Vector3.new(0, 0, 0), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Cowling", size = Vector3.new(1.2, 1.2, 1.3), at = Vector3.new(0, -0.1, -3.7), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Propeller", size = Vector3.new(0.12, 2, 0.12), at = Vector3.new(0, -0.1, -4.45), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Cabin", size = Vector3.new(1.25, 0.8, 1.8), at = Vector3.new(0, 0.9, -1), color = GLASS, material = Enum.Material.Glass, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Tailboom", size = Vector3.new(0.7, 0.8, 2.6), at = Vector3.new(0, 0.25, 4.3), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wing", size = Vector3.new(11, 0.18, 1.5), at = Vector3.new(0, 1.35, -0.6), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wingtips", size = Vector3.new(11.1, 0.2, 0.4), at = Vector3.new(0, 1.36, -1.2), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Stabiliser", size = Vector3.new(3.4, 0.12, 1), at = Vector3.new(0, 0.3, 5.2), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Fin", size = Vector3.new(0.12, 1.5, 1.1), at = Vector3.new(0, 1.2, 5.3), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Strut", size = Vector3.new(0.1, 1.4, 0.1), at = Vector3.new(-1.2, -0.8, 0.3), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Strut", size = Vector3.new(0.1, 1.4, 0.1), at = Vector3.new(1.2, -0.8, 0.3), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Strut", size = Vector3.new(0.1, 1.2, 0.1), at = Vector3.new(0, -0.9, -1.6), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.25, 0.6, 0.6), at = Vector3.new(-1.2, -1.2, 0.3), color = ASPHALT, shape = Enum.PartType.Cylinder, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.25, 0.6, 0.6), at = Vector3.new(1.2, -1.2, 0.3), color = ASPHALT, shape = Enum.PartType.Cylinder, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.25, 0.6, 0.6), at = Vector3.new(0, -1.2, -1.6), color = ASPHALT, shape = Enum.PartType.Cylinder, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}}
	elseif plane == 1 then
		return {{name = "Fuselage", size = Vector3.new(4, 4, 30), at = Vector3.new(0, 0, 0), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Nose", size = Vector3.new(3.9, 3.9, 3.9), at = Vector3.new(0, -0.1, -15.2), shape = Enum.PartType.Ball, color = PAINT, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Windows", size = Vector3.new(2.6, 0.6, 1), at = Vector3.new(0, 0.9, -16.3), color = GLASS, material = Enum.Material.Glass, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Cheatline", size = Vector3.new(4.05, 0.5, 30), at = Vector3.new(0, 0.4, 0), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Tailcone", size = Vector3.new(2.6, 2.6, 6), at = Vector3.new(0, 0.6, 17.5), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wing", size = Vector3.new(34, 0.5, 4.2), at = Vector3.new(0, -1.4, 1), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Engine", size = Vector3.new(3.6, 1.9, 1.9), at = Vector3.new(-5.8, -2.6, -0.5), color = stripe, shape = Enum.PartType.Cylinder, turn = Vector3.new(0, 90, 0), material = Enum.Material.SmoothPlastic}, {name = "Engine", size = Vector3.new(3.6, 1.9, 1.9), at = Vector3.new(5.8, -2.6, -0.5), color = stripe, shape = Enum.PartType.Cylinder, turn = Vector3.new(0, 90, 0), material = Enum.Material.SmoothPlastic}, {name = "Stabiliser", size = Vector3.new(12, 0.3, 3), at = Vector3.new(0, 1, 17), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Fin", size = Vector3.new(0.4, 6, 4), at = Vector3.new(0, 4.5, 17), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(1.1, 1.1, 1.1), at = Vector3.new(-3.8, -3.1, 1.2), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(1.1, 1.1, 1.1), at = Vector3.new(3.8, -3.1, 1.2), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.9, 0.9, 0.9), at = Vector3.new(0, -3.2, -12.5), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}}
	else
		return {{name = "Fuselage", size = Vector3.new(1.4, 1.6, 11), at = Vector3.new(0, 0, 0), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Nose", size = Vector3.new(1, 1, 3), at = Vector3.new(0, -0.1, -7), shape = Enum.PartType.Ball, color = PAINT, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Canopy", size = Vector3.new(0.9, 0.7, 2.2), at = Vector3.new(0, 1, -3.4), color = GLASS, material = Enum.Material.Glass, shape = Enum.PartType.Ball, turn = Vector3.new(0, 0, 0)}, {name = "Wing", size = Vector3.new(9.4, 0.2, 3.6), at = Vector3.new(0, -0.2, 1.4), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wingtips", size = Vector3.new(9.5, 0.25, 0.6), at = Vector3.new(0, -0.2, 2.6), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Stabiliser", size = Vector3.new(5.6, 0.15, 1.8), at = Vector3.new(0, -0.1, 5.4), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Fin", size = Vector3.new(0.15, 2.8, 2.4), at = Vector3.new(0, 1.9, 5), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Nozzle", size = Vector3.new(1.2, 1.2, 1.2), at = Vector3.new(0, 0, 6), color = ASPHALT, shape = Enum.PartType.Cylinder, turn = Vector3.new(0, 90, 0), material = Enum.Material.SmoothPlastic}, {name = "Wheel", size = Vector3.new(0.6, 0.6, 0.6), at = Vector3.new(-1.2, -1.7, 0.6), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.6, 0.6, 0.6), at = Vector3.new(1.2, -1.7, 0.6), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.5, 0.5, 0.5), at = Vector3.new(0, -1.75, -4.5), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}}
	end
end

function anvil_top.seat_of(plane: number)
	if plane == 0 then
		return Vector3.new(0, -0.4, -1)
	elseif plane == 1 then
		return Vector3.new(-0.8, 0.2, -14.5)
	else
		return Vector3.new(0, 0.2, -3.4)
	end
end

function anvil_top.studs_of(metres_: vector)
	return Vector3.new(studs(metres_.X), studs(metres_.Y), studs(metres_.Z))
end

function anvil_top.build_craft(plane: number, at: CFrame, pilot, parent)
	local frame: {any} = Plane_frame(plane)
	local leg: {any} = frame.legs[2] or anvil_past_end(frame.legs, 2)
	local root_at: CFrame = at * CFrame.new(0, studs(-leg.at.Y - leg.travel * frame.sag), 0)
	local model = Instance.new("Model")
	model.Name = pilot.Name .. "'s " .. Plane_title(plane)
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(1, 1, 1)
	body.CFrame = root_at
	body.Transparency = 1
	body.CanCollide = false
	body.CanQuery = false
	body.CanTouch = false
	body.Anchored = true
	body.RootPriority = 127
	local hold_at = Instance.new("Attachment")
	hold_at.Name = "Centre"
	hold_at.Parent = body

	do
		local _4 = Instance.new("VectorForce")
		_4.Name = "Hold"
		_4.Attachment0 = hold_at
		_4.RelativeTo = Enum.ActuatorRelativeTo.World
		_4.ApplyAtCenterOfMass = true
		_4.Parent = body
	end

	body.Parent = model
	model.PrimaryPart = body

	do
		for _, piece: {any} in anvil_top.pieces(plane) do
			local turn: vector = piece.turn
			local part = Instance.new("Part")
			part.Name = piece.name
			part.Size = anvil_top.studs_of(piece.size)
			part.Shape = piece.shape
			part.CFrame = root_at * CFrame.new(anvil_top.studs_of(piece.at)) * CFrame.Angles(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z))
			part.Color = piece.color
			part.Material = piece.material
			part.CanCollide = false
			part.CanTouch = false
			part.Massless = true
			part.EnableFluidForces = false
			part.Parent = model

			do
				local _5 = Instance.new("WeldConstraint")
				_5.Part0 = body
				_5.Part1 = part
				_5.Parent = model
			end
		end
	end

	local seat = Instance.new("Seat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 0.4, 2)
	seat.CFrame = root_at * CFrame.new(anvil_top.studs_of(anvil_top.seat_of(plane)))
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false
	seat.Massless = true
	seat.Parent = model

	do
		local _6 = Instance.new("WeldConstraint")
		_6.Part0 = body
		_6.Part1 = seat
		_6.Parent = model
	end

	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 160, 0, 26)
	billboardgui.StudsOffset = Vector3.new(0, studs(frame.span / 6) + 4, 0)
	billboardgui.MaxDistance = 1500
	billboardgui.Adornee = body

	do
		do
			local _7 = Instance.new("TextLabel")
			_7.Text = pilot.DisplayName
			_7.Size = UDim2.new(1, 0, 1, 0)
			_7.BackgroundTransparency = 1
			_7.TextColor3 = PAINT
			_7.TextStrokeTransparency = 0.3
			_7.TextScaled = true
			_7.Font = Enum.Font.GothamBold
			_7.Parent = billboardgui
		end
	end

	billboardgui.Parent = model
	model.Parent = parent
	return anvil_tag(model, "Craft", "plane", anvil_names_Plane[plane + 1], "pilot", pilot)
end

function anvil_top.hold_up(shell)
	local shell_Body = anvil_child_sure(shell, "Body")
	anvil_child_sure(shell_Body, "Hold").Force = Vector3.new(0, shell_Body.AssemblyMass * workspace.Gravity, 0)
end

function anvil_top.wreckage(at: vector, frame: {any})
	local size: number = studs(frame.span / 2)
	local fire = Instance.new("Part")
	fire.Name = "Wreck"
	fire.Shape = Enum.PartType.Ball
	fire.Size = Vector3.new(size, size, size)
	fire.CFrame = CFrame.new(at)
	fire.Color = ALARM
	fire.Material = Enum.Material.Neon
	fire.Transparency = 0.2
	fire.Anchored = true
	fire.CanCollide = false
	fire.CanQuery = false

	do
		do
			local _8 = Instance.new("Smoke")
			_8.Size = 20
			_8.RiseVelocity = 20
			_8.Color = ASPHALT
			_8.Parent = fire
		end
	end

	fire.Parent = workspace

	task.delay(6, anvil_thread("`after` at craft.av:203", function()
		fire:Destroy()
	end, true))
end

function anvil_top.probe_of(world)
	local look: RaycastParams = RaycastParams.new()
	look.FilterType = Enum.RaycastFilterType.Include
	look.FilterDescendantsInstances = {world}

	local function _9(from: vector, toward__: vector)
		local hit: RaycastResult = workspace:Raycast(from, toward__, look)

		if hit == nil then
			return nil
		end

		return {at = hit.Position, normal = hit.Normal, water = hit.Instance.Name == "Sea"}
	end

	return _9
end

@native function anvil_top.rate(plane: number, load: number)
	if plane == 0 then
		return 40 + load * 10
	elseif plane == 1 then
		return 30 + load * 0.8
	else
		return 110
	end
end

@native local function offers(at: number, plane: number, roll: number)
	local all: {any} = airports()
	local here: {any} = all[at] or anvil_past_end(all, at)
	local out: {any} = {}

	for i: number, there: {any} in all do
		if i == at then
			continue
		end

		local _10 = math.round(anvil_top.Plane_seats(plane) * (0.5 + roll * 0.5))
		if _10 * 0 ~= 0 then anvil_whole("math.round") end
		local load: number = math.max(1, _10)
		local km: number = anvil_top.Airport_distance(here, there) / 1000
		local _11 = out
		local _12 = math.round(km * anvil_top.rate(plane, load))
		if _12 * 0 ~= 0 then anvil_whole("math.round") end
		table.insert(_11, {from = at, to = i, load = load, pay = _12, plane = plane, due = workspace:GetServerTimeNow()})
	end

	return out
end

function anvil_top.allowed(job: {any})
	local all: {any} = airports()
	local metres_: number = anvil_top.Airport_distance(all[job.from] or anvil_past_end(all, job.from), all[job.to] or anvil_past_end(all, job.to))
	return metres_ / mps_of(Plane_frame(job.plane).cruise) * 1.5 + 180
end

local function payout(job: {any}, grade_pays_: number, late: boolean)
	local paid: number = job.pay * grade_pays_
	return math.round(if late then paid * 0.7 else paid)
end

function anvil_top.fastest(frame: {any}, wind: number)
	return frame.limit_speed * 1.25 + wind + 15
end

@native local function observe(watch: {any}, frame: {any}, sample_: {any}, wind: number)
	local most: number = anvil_top.fastest(frame, wind)
	local watch_last: number = watch.last
	local dt: number = if watch_last == 0 then 0 else sample_.now - watch_last
	local sample_now: number = sample_.now
	watch.last = sample_now
	local speed: number = vector.magnitude(sample_.velocity)

	if speed > most then
		watch.owed += (speed - most) * dt
	end

	local seen: vector? = watch.seen_at

	if seen ~= nil then
		local sample_at: vector = sample_.at

		if seen ~= sample_at then
			local went: number = metres(vector.magnitude(sample_at - seen))
			local could: number = most * (sample_now - watch.seen_when)
			watch.owed += math.max(0, went - could)
			watch.seen_at = sample_at
			watch.seen_when = sample_now
		end
	else
		watch.seen_at = sample_.at
		watch.seen_when = sample_now
	end

	local watch_owed: number = math.max(0, watch.owed - 30 * dt)
	watch.owed = watch_owed
	return watch_owed > 400
end

@native local function follow(watch: {any}, sample_: {any})
	local sample_velocity: vector = sample_.velocity
	local speed: number = vector.magnitude(Vector3.new(sample_velocity.X, 0, sample_velocity.Z))
	local aloft_: boolean = sample_.wheels_up > 1.5
	local sinking: number = -sample_velocity.Y
	local _13 = watch.phase
	local _14 = _13[1]

	if _14 == "Parked" then
		if speed > 1 then
			watch.phase = {"Taxiing", sample_.at}
		end
	elseif _14 == "Taxiing" then
		local from = _13[2]

		if aloft_ then
			watch.phase = {"Flying", sample_.now, sample_.at, sinking}
			return {"TookOff", from}
		end

		if speed < 1 then
			watch.phase = Phase_Parked
			return {"Stopped", sample_.at}
		end
	elseif _14 == "Flying" then
		local since, took_off, sink = _13[2], _13[3], _13[4]

		if aloft_ then
			watch.phase = {"Flying", since, took_off, sinking}
		else
			watch.phase = {"Landing", sample_, math.max(sink, sinking), 0}
		end
	elseif _14 == "Landing" then
		local down, sink, bounces = _13[2], _13[3], _13[4]

		if aloft_ then
			watch.phase = {"Landing", down, sink, bounces + 1}
		elseif speed < 15 then
			watch.phase = {"Taxiing", sample_.at}
			return {"Landed", down, sink, bounces}
		end
	else
	end

	return Happened_Nothing
end

local function judge(airport: {any}, touched: {any}, sink: number, bounces: number)
	local way: number = if vector.dot(touched.velocity, Airport_along(airport, 1)) >= 0 then 1 else -1
	local touched_at: vector = touched.at
	local down: number, off: number = anvil_top.Airport_place_of(airport, touched_at, way)
	local fpm: number = feet_per_minute(sink)
	local landed_on: boolean = anvil_top.Airport_on_runway(airport, touched_at)
	local score: number = 100
	local rate_: number = fpm
	score = score - math.max(0, rate_ - 150) * 0.1
	score = score - math.max(0, math.abs(off) - 1.5) * 3
	score -= bounces * 15

	if down < 0 then
		score -= 50
	elseif down > 600 then
		score -= (down - 600) * 0.05
	end

	if not landed_on then
		score = 0
	end

	return {airport = airport.name, runway = Airport_number(airport, way), grade = anvil_top.grade_of(score), sink = fpm, off_centre = off, down = down, bounces = bounces, on_runway = landed_on}
end

function anvil_top.grade_of(score: number)
	return if score >= 90 then "A" else if score >= 75 then "B" else if score >= 60 then "C" else if score >= 45 then "D" else "F"
end

function anvil_top.grade_pays(grade: string)
	if grade == "A" then
		return 1.25
	elseif grade == "B" then
		return 1.1
	elseif grade == "C" then
		return 1
	elseif grade == "D" then
		return 0.8
	else
		return 0.5
	end
end

local function sample(x: number, speed: number, up: number, climb: number, now: number)
	return {at = Vector3.new(x, 12, 0), velocity = Vector3.new(speed, climb, 0), wheels_up = up, now = now}
end

function anvil_top.Logbook_hours(self: {any})
	local _15 = math.round(self.flown / 360)
	if _15 * 0 ~= 0 then anvil_whole("math.round") end
	return _15 / 10
end

Logbook.loaded:Connect(anvil_thread("`on` at pilot.av:6", function(anvil_player, anvil_it: {any})
	local anvil_board = anvil_player:FindFirstChild("leaderstats")

	if anvil_board == nil then
		local _16 = Instance.new("Folder")
		_16.Name = "leaderstats"
		_16.Parent = anvil_player
		anvil_board = _16
	end

	do
		local _17 = Instance.new("IntValue")
		_17.Name = "Money"

		local function _18()
			_17.Value = anvil_it.money
		end

		anvil_follow(_17, _18, anvil_shows[25])
		_17.Parent = anvil_board
	end

	do
		local _19 = Instance.new("IntValue")
		_19.Name = "Landings"

		local function _20()
			_19.Value = anvil_it.landings
		end

		anvil_follow(_19, _20, anvil_shows[24])
		_19.Parent = anvil_board
	end

	do
		local _21 = Instance.new("NumberValue")
		_21.Name = "Hours"

		local function _22()
			_21.Value = anvil_top.Logbook_hours(anvil_it)
		end

		anvil_follow(_21, _22, anvil_shows[22])
		_21.Parent = anvil_board
	end
end, true))

function anvil_top.better(a: string, b: string)
	return if a == "-" then b else if b == "-" then a else if a < b then a else b
end

function anvil_top.every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(anvil_tie(coroutine.create(anvil_thread("`spawn` at anvil/prelude.av:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			anvil_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

local weather: {any} = {wind = Vector3.new(-5, 0, 1), gusts = 1.5, seed = 0.5}
anvil_syncs[1] = anvil_sync(function() return weather end, function(v) remote_synced_weather:FireAllClients(anvil_pack.synced_weather(v)) end, function(p, v) remote_synced_weather:FireClient(p, anvil_pack.synced_weather(v)) end)

@native function anvil_top.wind_at(air: {any}, at: vector, now: number)
	local height: number = math.max(metres(at.Y), 0)
	local grows: number = 1 + math.min(height, 1500) / 1500
	local air_seed: number = air.seed
	local gust: vector = Vector3.new(math.noise(now * 0.35, air_seed, 0.5), math.noise(now * 0.5, air_seed, 3.5) * 0.3, math.noise(now * 0.35, air_seed, 7.5))
	return air.wind * grows + gust * air.gusts * 2
end

function anvil_top.wind_from(air: {any})
	local from: vector = -air.wind
	local _23 = math.round(math.deg(math.atan2(from.X, -from.Z)) + 360) % 360
	if _23 * 0 ~= 0 then anvil_whole("math.round") end
	return _23
end

function anvil_top.change(turn: number, strength: number)
	local angle: number = turn * 2 * math.pi
	local speed: number = 2 + strength * 10
	return {wind = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * speed, gusts = 0.5 + strength * 3, seed = turn * 97.3}
end

Lighting.ClockTime = 9

local _24 = anvil_thread("`every` at weather.av:46", function()
	weather = anvil_top.change(math.random(), math.random())
	anvil_synced(1)
end, true)

anvil_top.every(240, _24, setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives))

local _25 = anvil_thread("`every` at weather.av:51", function()
	Lighting.ClockTime = (Lighting.ClockTime + 0.008333333333333333) % 24
end, true)

anvil_top.every(1, _25, setmetatable({ a = false, b = false, items = false, up = false }, anvil_lives))
anvil_top.hangar = Instance.new("Folder")
anvil_top.hangar.Name = "Aircraft"
anvil_top.hangar.Parent = workspace

function anvil_top.repair_cost(plane: number)
	return 100 + Plane_price(plane) // 10
end

@native function anvil_top.free_spot(airport: {any})
	for _, spot: CFrame in anvil_top.Airport_spots(airport) do
		local taken: boolean = false

		for _, craft in anvil_tagged("Craft", "Model") do
			if vector.magnitude(craft:GetPivot().Position - spot.Position) < 40 then
				taken = true
			end
		end

		if not taken then
			return spot
		end
	end

	return nil
end

local function put_away(pilot: {any})
	local sortie: {any}? = pilot.sortie

	if sortie ~= nil then
		sortie.craft:Destroy()
		pilot.sortie = nil
	end
end

local function fly_(player, anvil_b)
	if not remote_fly_limit(player) then
		return
	end

	if type(anvil_b) ~= "buffer" then
		return
	end

	local anvil_len, anvil_at = buffer.len(anvil_b), 0
	local at
	at, anvil_at = anvil_readint(anvil_b, anvil_at, anvil_len)

	if at == nil then
		return
	end

	if anvil_at + 1 > anvil_len then
		return
	end

	local plane = buffer.readu8(anvil_b, anvil_at)

	if plane > 2 then
		return
	end

	if anvil_at + 1 ~= anvil_len then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 1, anvil_b
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	local all: {any} = airports()
	local body = anvil_as_kids(player.Character, anvil_kids_Character, false)

	if body == nil then
		return
	end

	if at < 1 or at > #all then
		return
	end

	if not (book.owned[plane] ~= nil) then
		remote_tell:FireClient(player, `You don't own the {anvil_rich(Plane_title(plane))} yet.`)
		return
	end

	put_away(pilot)
	local airport: {any} = all[at] or anvil_past_end(all, at)
	local spot: CFrame = anvil_top.free_spot(airport) or CFrame.new(0, 0, 0)

	if vector.magnitude(spot.Position) == 0 then
		remote_tell:FireClient(player, `Every spot at {anvil_rich(airport.name)} is taken.`)
		return
	end

	local craft = anvil_top.build_craft(plane, spot, player, anvil_top.hangar)
	local shell = anvil_as_kids(craft, anvil_kids_Shell, false)

	if shell == nil then
		return
	end

	pilot.sortie = {craft = craft, plane = plane, watch = {seen_at = nil, seen_when = 0, last = 0, owed = 0, phase = Phase_Parked}, took_off_from = 0}
	anvil_child_sure(shell, "Body").Anchored = false
	anvil_child_sure(shell, "Body"):SetNetworkOwner(player)
	anvil_top.hold_up(shell)
	local seat = anvil_child_sure(shell, "Seat")
	body:PivotTo(seat.CFrame * CFrame.new(0, 3, 0))
	seat:Sit(anvil_child_sure(body, "Humanoid"))

	seat:GetPropertyChangedSignal("Occupant"):Connect(anvil_thread("`on` at flights.av:86", function()
		if seat.Occupant == nil then
			task.delay(1, anvil_thread("`after` at flights.av:88", function()
				local now: {any}? = pilot.sortie

				if now ~= nil then
					if now.craft == craft then
						put_away(pilot)
					end
				end
			end, true))
		end
	end, true))

	remote_tell:FireClient(player, `{anvil_rich(Plane_title(plane))} at {anvil_rich(airport.name)}. Runway {anvil_rich(Airport_number(airport, 1))}/{anvil_rich(Airport_number(airport, -1))}.`)
end

remote_fly.OnServerEvent:Connect(anvil_thread("remote `fly`", fly_, true, nil, 1))
anvil_said[1] = {"fly", anvil_unpack.fly, "v", {"Trainer", "Airliner", "Jet"}}

local function park(player)
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	local sortie: {any} = pilot.sortie

	if sortie == nil then
		return
	end

	if sortie.watch.phase == Phase_Parked then
		put_away(pilot)
	else
		remote_tell:FireClient(player, "Stop first: park with the brakes on.")
	end
end

remote_park.OnServerEvent:Connect(anvil_thread("remote `park`", function(player)
	if not remote_park_limit(player) then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 2
	park(player)
end, true, nil, 2))

anvil_said[2] = {"park", false}

local function crashed(player, anvil_b)
	if not remote_crashed_limit(player) then
		return
	end

	if type(anvil_b) ~= "buffer" then
		return
	end

	if buffer.len(anvil_b) ~= 1 then
		return
	end

	local anvil_at = 0
	local why = buffer.readu8(anvil_b, anvil_at)

	if why > 3 then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 3, anvil_b
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	local sortie: {any} = pilot.sortie

	if sortie == nil then
		return
	end

	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	local cost: number = anvil_top.repair_cost(sortie.plane)
	anvil_top.wreckage(sortie.craft:GetPivot().Position, Plane_frame(sortie.plane))
	book.money = math.max(0, book.money - cost)
	anvil_show(anvil_shows[25])
	anvil_dirty(Logbook, book)
	pilot.job = nil
	anvil_dirty(Pilot, pilot)
	pilot.ring_next = 0
	anvil_dirty(Pilot, pilot)
	put_away(pilot)
	local what: string

	if why == 0 then
		what = "hit the ground"
	elseif why == 1 then
		what = "went into the sea"
	elseif why == 2 then
		what = "landed too hard, and the gear gave way"
	else
		what = "was flown past its limits and broke up"
	end

	remote_tell:FireClient(player, `Your {anvil_rich(Plane_title(sortie.plane))} {anvil_rich(what)}. Repairs: {cost}.`)

	task.spawn(anvil_thread("`spawn` at flights.av:138", function()
		player:LoadCharacterAsync()
	end))
end

remote_crashed.OnServerEvent:Connect(anvil_thread("remote `crashed`", crashed, true, nil, 3))
anvil_said[3] = {"crashed", anvil_unpack.crashed, {"Ground", "Water", "Gear", "Overstress"}}

function anvil_top.sample_of(shell, frame: {any}, world, now: number)
	local at: vector = anvil_child_sure(shell, "Body").Position
	local frame_legs: {any} = frame.legs
	local frame_legs_item: {any} = frame_legs[2] or anvil_past_end(frame_legs, 2)
	local rest: number = -frame_legs_item.at.Y - frame_legs_item.travel * frame.sag
	local below: number = 1000
	local look: RaycastParams = RaycastParams.new()
	look.FilterType = Enum.RaycastFilterType.Include
	look.FilterDescendantsInstances = {world}
	local hit: RaycastResult? = workspace:Raycast(at, Vector3.new(0, -4000, 0), look)

	if hit ~= nil then
		below = metres(at.Y - hit.Position.Y) - rest
	end

	return {at = at, velocity = anvil_child_sure(shell, "Body").AssemblyLinearVelocity * 0.5, wheels_up = below, now = now}
end

function anvil_top.put_back(player, pilot: {any})
	put_away(pilot)
	pilot.job = nil
	anvil_dirty(Pilot, pilot)
	remote_tell:FireClient(player, "Your aircraft moved further than it can fly, so it was taken back to the hangar.")
end

function anvil_top.landed(player, pilot: {any}, sortie: {any}, down: {any}, sink: number, bounces: number)
	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	local at: number, far: number = nearest(down.at)

	if far > 3000 then
		return
	end

	local _26 = airports()
	local airport: {any} = _26[at] or anvil_past_end(_26, at)
	local report: {any} = judge(airport, down, sink, bounces)
	pilot.landing = report
	anvil_dirty(Pilot, pilot)
	book.landings += 1
	anvil_show(anvil_shows[24])
	anvil_dirty(Logbook, book)
	book.best_grade = anvil_top.better(book.best_grade, report.grade)
	anvil_dirty(Logbook, book)
	local job: {any}? = pilot.job

	if job ~= nil then
		if job.to == at and sortie.took_off_from == job.from then
			local late: boolean = workspace:GetServerTimeNow() > job.due
			local _27 = payout(job, anvil_top.grade_pays(report.grade), late)
			if _27 * 0 ~= 0 then anvil_whole("math.round") end
			local paid: number = _27
			book.money += paid
			anvil_show(anvil_shows[25])
			anvil_dirty(Logbook, book)
			book.jobs += 1
			anvil_dirty(Logbook, book)
			pilot.job = nil
			anvil_dirty(Pilot, pilot)
			remote_tell:FireClient(player, `{job.load} aboard to {anvil_rich(airport.name)}: paid {paid}{anvil_rich(if late then ", late" else "")}.`)
		end
	end
end

function anvil_top.watch_every_aircraft(world)
	anvil_until(RunService.Heartbeat:Connect(anvil_thread("`on` at flights.av:194", @native function(dt: number)
		local now: number = os.clock()
		local wind: number = vector.magnitude(weather.wind) * 2 + weather.gusts * 2

		for _, player in anvil_playing() do
			local pilot: {any} = Pilot.of[player]

			if pilot == nil then
				continue
			end

			local sortie: {any} = pilot.sortie

			if sortie == nil then
				continue
			end

			local shell, _28 = anvil_is_Shell(sortie.craft, false)

			if shell == nil then
				continue
			end

			if _28.Anchored then
				continue
			end

			local frame: {any} = Plane_frame(sortie.plane)
			local sample_: {any} = anvil_top.sample_of(shell, frame, world, now)

			if observe(sortie.watch, frame, sample_, wind) then
				anvil_top.put_back(player, pilot)
				continue
			end

			local _29 = follow(sortie.watch, sample_)
			local _30 = _29[1]

			if _30 == "Nothing" then
			elseif _30 == "TookOff" then
				local from = _29[2]
				local at: number, far: number = nearest(from)
				sortie.took_off_from = if far < 3000 then at else 0
			elseif _30 == "Landed" then
				local down, sink, bounces = _29[2], _29[3], _29[4]
				anvil_top.landed(player, pilot, sortie, down, sink, bounces)
			else
			end

			local _31 = sortie.watch.phase
			local _32 = _31[1]

			if _32 == "Flying" then
				local book: {any}? = Logbook.saves[player]

				if book ~= nil then
					book.flown += dt
					anvil_show(anvil_shows[22])
					anvil_dirty(Logbook, book)
				end
			else
			end
		end
	end, true)), world)
end

Players.PlayerRemoving:Connect(anvil_thread("`on` at flights.av:237", @native function(player)
	for _, craft in anvil_tagged("Craft", "Model") do
		if anvil_Craft_pilot(craft) == player then
			craft:Destroy()
		end
	end
end, true))

local function jobs_here(player)
	return anvil_top.board(player)
end

remote_jobs_here.OnServerEvent:Connect(anvil_thread("remote `jobs_here`", function(player, anvil_n)
	if type(anvil_n) ~= "number" then
		return
	end

	if not remote_jobs_here_limit(player) then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 4
	anvil_answer(player, anvil_n, true, jobs_here(player))
end, true, anvil_unanswered, 4))

anvil_said[4] = {"jobs_here", false}

function anvil_top.board(player)
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return {}
	end

	local sortie: {any} = pilot.sortie

	if sortie == nil then
		return {}
	end

	local at: number, far: number = nearest(sortie.craft:GetPivot().Position)

	if far > 1500 then
		return {}
	end

	return offers(at, sortie.plane, os.time() // 60 % 5 / 4)
end

local function take_job(player, to: number)
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return false
	end

	local _33 = anvil_top.board(player)
	local _34 = nil

	for _, j: {any} in _33 do
		if j.to == to then
			_34 = j
			break
		end
	end

	local job: {any} = _34

	if job == nil then
		return false
	end

	job.due = workspace:GetServerTimeNow() + anvil_top.allowed(job)
	anvil_dirty(Pilot)
	pilot.job = job
	anvil_dirty(Pilot, pilot)
	return true
end

remote_take_job.OnServerEvent:Connect(anvil_thread("remote `take_job`", function(player, anvil_n, anvil_b)
	if type(anvil_n) ~= "number" then
		return
	end

	if not remote_take_job_limit(player) then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_ok, to = anvil_unpack.take_job(anvil_b)

	if not anvil_ok then
		anvil_answer(player, anvil_n)
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 5, anvil_b
	anvil_answer(player, anvil_n, true, take_job(player, to))
end, true, anvil_unanswered, 5))

anvil_said[5] = {"take_job", anvil_unpack.take_job, "v"}

local function buy(player, anvil_b)
	if not remote_buy_limit(player) then
		return
	end

	if type(anvil_b) ~= "buffer" then
		return
	end

	if buffer.len(anvil_b) ~= 1 then
		return
	end

	local anvil_at = 0
	local plane = buffer.readu8(anvil_b, anvil_at)

	if plane > 2 then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3], anvil_r[4] = anvil_r[1], player, anvil_stamp + 6, anvil_b
	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	if book.owned[plane] ~= nil then
		return
	end

	if book.money < Plane_price(plane) then
		remote_tell:FireClient(player, `The {anvil_rich(Plane_title(plane))} costs {Plane_price(plane)}.`)
		return
	end

	book.money -= Plane_price(plane)
	anvil_show(anvil_shows[25])
	anvil_dirty(Logbook, book)
	book.owned[plane] = true
	anvil_dirty(Logbook, book)
	remote_tell:FireClient(player, `The {anvil_rich(Plane_title(plane))} is yours.`)
end

remote_buy.OnServerEvent:Connect(anvil_thread("remote `buy`", buy, true, nil, 6))
anvil_said[6] = {"buy", anvil_unpack.buy, {"Trainer", "Airliner", "Jet"}}

@native local function glide(player, to: vector, speed: number)
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	local sortie: {any} = pilot.sortie

	if sortie == nil then
		return
	end

	local shell, _35 = anvil_is_Shell(sortie.craft, false)

	if shell == nil then
		return
	end

	local from: vector = _35.Position
	local way: vector = to - from
	local _36 = math.ceil(metres(vector.magnitude(way)) / speed / 0.1)
	if _36 * 0 ~= 0 then anvil_whole("math.ceil") end
	local steps: number = math.max(1, _36)

	for i = 1, steps do
		local at: vector = from + way * (i / steps)
		anvil_child_sure(shell, "Body").CFrame = CFrame.lookAt(at, at + Vector3.new(way.X, 0, way.Z))
		anvil_child_sure(shell, "Body").AssemblyLinearVelocity = vector.normalize(way) * (speed / 0.5)
		task.wait(0.1)
	end
end

function anvil_top.View_next(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 2
	else
		return 0
	end
end

function anvil_top.heading_of(direction: vector)
	local _37 = math.round(math.deg(math.atan2(direction.X, -direction.Z)) + 360) % 360
	if _37 * 0 ~= 0 then anvil_whole("math.round") end
	return _37
end

function anvil_top.destination(at: vector, job_to: number)
	local all: {any} = airports()

	if job_to > 0 then
		return all[job_to] or anvil_past_end(all, job_to)
	end

	local near: number, _ = nearest(at)
	return all[near] or anvil_past_end(all, near)
end

function anvil_top.approach_to(airport: {any}, at: vector, facing: vector, wind: vector)
	local way: number = runway_in_use(airport, wind)
	local threshold: vector = Airport_threshold(airport, way)
	local to: vector = threshold - at
	local flat_: vector = Vector3.new(to.X, 0, to.Z)
	local flat_Magnitude: number = vector.magnitude(flat_)
	local distance: number = metres(flat_Magnitude)
	local along: vector = Airport_along(airport, way)
	local behind: boolean = flat_Magnitude > 1 and vector.dot(vector.normalize(flat_), along) > 0.9
	local pointing: vector = Vector3.new(facing.X, 0, facing.Z)
	local lined_up: boolean = behind and vector.magnitude(pointing) > 0.1 and vector.dot(vector.normalize(pointing), along) > 0.85 and distance < 12000
	local path: number = distance * math.tan(math.rad(3))
	return {airport = airport.name, code = airport.code, runway = Airport_number(airport, way), bearing = anvil_top.heading_of(flat_), distance = distance, above_path = feet(metres(at.Y - threshold.Y) - path), lined_up = lined_up}
end

function anvil_top.read(flight: {any}, job_to: number, wind: vector)
	local cf: CFrame = flight.at
	local look: vector = cf.LookVector
	local frame: {any} = flight.frame
	local climb: number = feet_per_minute(flight.speed.Y)
	local flight_height: number = flight.height
	local low: boolean = flight_height < 150
	local cf_Position__: vector = cf.Position
	local flight_thrust_: number = flight.thrust
	local flight_gear_: number = flight.gear
	return {plane = Plane_title(frame.plane), airspeed = knots(flight.airspeed), altitude = feet(metres(cf_Position__.Y)), above_ground = feet(flight_height), climb = climb, heading = anvil_top.heading_of(look), pitch = math.deg(math.asin(math.clamp(look.Y, -1, 1))), bank = math.deg(math.atan2(-cf.RightVector.Y, cf.UpVector.Y)), power = flight_thrust_, afterburner = flight.afterburner, flaps = flight.flaps, gear = flight_gear_, fuel = flight.fuel / frame.fuel, load = flight.load, alpha = math.deg(flight.alpha), trim = controls.trim, braking = controls.brakes > 0, parking = parking, stalling = flight.stalling, overspeed = flight.overspeed, sinking_fast = low and climb < -1500 and flight.wheels == 0, gear_warning = low and flight_gear_ < 1 and flight_thrust_ < 0.3 and flight.wheels == 0, approach = anvil_top.approach_to(anvil_top.destination(cf_Position__, job_to), cf_Position__, look, wind)}
end

function anvil_top.toward_(value: number, goal: number, most: number)
	return if value < goal then math.min(value + most, goal) else math.max(value - most, goal)
end

local function flat(from: vector, toward__: vector)
	local from_Y: number = from.Y

	if from_Y < 0 or from_Y + toward__.Y >= 0 then
		return nil
	end

	local at: vector = from + toward__ * (from_Y / -toward__.Y)
	return {at = at, normal = Vector3.new(0, 1, 0), water = at.X > 2000}
end

@native local function calm(flight: {any}, controls: {any}, seconds: number)
	local t: number = 0

	while t < seconds and flight.wreck == nil do
		fly(flight, controls, Vector3.new(0, 0, 0), flat, 0.016666666666666666)
		t += 0.016666666666666666
	end
end

@native local function on_runway(plane: number)
	local frame: {any} = Plane_frame(plane)
	local leg: {any} = frame.legs[2] or anvil_past_end(frame.legs, 2)
	return parked(frame, CFrame.new(0, studs(-leg.at.Y - leg.travel * frame.sag), 0))
end

@native local function aloft(plane: number, height: number, speed: number)
	local flight: {any} = parked(Plane_frame(plane), CFrame.new(0, studs(height), 0))
	flight.speed = Vector3.new(0, 0, -mps_of(speed))
	flight.thrust = 0.6
	flight.gear = 0
	return flight
end

@native local function height_of(flight: {any})
	return metres(flight.at.Position.Y)
end

@native function anvil_top.wings_level(flight: {any}, controls: {any})
	local flight_spin__: vector = flight.spin
	controls.roll = math.clamp(flight.at.RightVector.Y * 3 + flight_spin__.Z * 1.5, -1, 1)
	controls.yaw = math.clamp(flight_spin__.Y * -2, -1, 1)
end

@native function anvil_top.hold_height(flight: {any}, height: number, controls: {any})
	local off: number = height_of(flight) - height
	local gentle: number = (60 / math.max(flight.airspeed, 60)) ^ 2
	controls.pitch = math.clamp((-off * 0.02 - flight.speed.Y * 0.1 - flight.spin.X * 1.5) * gentle, -1, 1)
	anvil_top.wings_level(flight, controls)
end

@native function anvil_top.hold_speed(flight: {any}, speed: number, controls: {any})
	local off: number = flight.airspeed - mps_of(speed)
	controls.pitch = math.clamp(off * 0.08 - flight.spin.X * 2, -1, 1)
	anvil_top.wings_level(flight, controls)
end

@native local function take_off(flight: {any}, wind: vector)
	local controls: {any} = {throttle = 1, flaps = if flight.frame.plane == 1 then 0.5 else 0, pitch = 0, roll = 0, yaw = 0, gear_down = true, brakes = 0, trim = 0}
	local rolled: number = 0
	local t: number = 0

	while t < 120 and flight.wreck == nil and height_of(flight) < 60 do
		if knots(flight.airspeed) > flight.frame.rotate then
			controls.pitch = math.clamp(0.6 - flight.spin.X * 2 - (flight.at.LookVector.Y - 0.15) * 4, -1, 1)
		end

		fly(flight, controls, wind, flat, 0.016666666666666666)
		t += 0.016666666666666666

		if flight.wheels > 0 then
			rolled = metres(-flight.at.Position.Z)
		end
	end

	return rolled
end

@native function anvil_top.stall_speed(plane: number, flaps: number)
	local frame: {any} = Plane_frame(plane)
	local most: number, _ = anvil_top.lift_of(frame, frame.stall_angle - flaps * 0.03, flaps)
	local weight: number = anvil_top.Airframe_mass(frame, frame.fuel) * 9.81
	return knots(math.sqrt(2 * weight / (density(0) * frame.wing * most)))
end

@native function anvil_top.full_power(plane: number)
	local flight: {any} = aloft(plane, 500, Plane_frame(plane).cruise)
	local controls: {any} = {throttle = 1, gear_down = false, pitch = 0, roll = 0, yaw = 0, flaps = 0, brakes = 0, trim = 0}
	local t: number = 0

	while t < 150 and flight.wreck == nil do
		anvil_top.hold_height(flight, 500, controls)
		fly(flight, controls, Vector3.new(0, 0, 0), flat, 0.016666666666666666)
		t += 0.016666666666666666
	end

	return flight
end

@native function anvil_top.land_at(plane: number, sink: number)
	local flight: {any} = on_runway(plane)
	flight.at += Vector3.new(0, studs(0.2), 0)
	flight.speed = Vector3.new(0, -sink, -mps_of(Plane_frame(plane).approach))
	flight.gear = 1
	calm(flight, {pitch = 0, roll = 0, yaw = 0, throttle = 0, flaps = 0, gear_down = true, brakes = 0, trim = 0}, 3)
	return flight
end

@native function anvil_top.build_map()
	local world = Instance.new("Folder")
	world.Name = "World"
	world.Parent = workspace
	anvil_top.sea(world)

	for i: number, airport: {any} in airports() do
		anvil_top.island(world, airport, Random.new(i * 7919))
		anvil_top.runway(world, airport)
		anvil_top.apron(world, airport)
	end

	anvil_top.lighthouse(world, Vector3.new(2600, 0, 1500))
	return world
end

@native function anvil_top.sea(world)
	local tiles = Instance.new("Folder")
	tiles.Name = "Sea"
	tiles.Parent = world
	local x: number = -16384
	local x_shows = anvil_set()

	while x < 16384 do
		local z: number = -16384
		local z_shows = anvil_set()

		while z < 16384 do
			do
				local _38 = Instance.new("Part")
				_38.Name = "Sea"
				_38.Size = Vector3.new(2048, 4, 2048)

				local function _39()
					_38.CFrame = CFrame.new(x + 1024, -2, z + 1024)
				end

				anvil_follow(_38, _39, x_shows, z_shows)
				_38.Color = anvil_top.SEA
				_38.Material = Enum.Material.SmoothPlastic
				_38.Reflectance = 0.05
				_38.Transparency = 0.1
				_38.Anchored = true
				_38.CanCollide = false
				_38.CanTouch = false
				_38.Parent = tiles
			end

			z += 2048
			anvil_show(z_shows)
		end

		x += 2048
		anvil_show(x_shows)
	end
end

@native function anvil_top.disc(parent, at: vector, across: number, top: number, color: Color3, material)
	local deep: number = top + 40

	do
		local _40 = Instance.new("Part")
		_40.Name = "Ground"
		_40.Shape = Enum.PartType.Cylinder
		_40.Size = Vector3.new(deep, across, across)
		_40.CFrame = CFrame.new(at.X, top - deep / 2, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
		_40.Color = color
		_40.Material = material
		_40.Anchored = true
		_40.Parent = parent
	end
end

@native function anvil_top.ground(parent, middle: vector, along: vector, long: number, across: number, top: number, color: Color3, material)
	local deep: number = top + 40
	local at: vector = Vector3.new(middle.X, top - deep / 2, middle.Z)

	do
		local _41 = Instance.new("Part")
		_41.Name = "Ground"
		_41.Size = Vector3.new(across, deep, long)
		_41.CFrame = CFrame.lookAt(at, at + along)
		_41.Color = color
		_41.Material = material
		_41.Anchored = true
		_41.Parent = parent
	end

	for _, way: number in {1, -1} do
		anvil_top.disc(parent, middle + along * (way * long / 2), across, top - 0.5, color, material)
	end
end

@native function anvil_top.island(world, airport: {any}, dice: Random)
	local land = Instance.new("Model")
	land.Name = airport.name
	land.Parent = world
	local airport_centre: vector = airport.centre
	local top: number = airport_centre.Y
	local along: vector = Airport_along(airport, 1)
	local side: vector = Airport_across(airport)
	local reach: number = studs(airport.length / 2) + 500
	anvil_top.ground(land, airport_centre + side * 200, along, reach * 2, 2000, top - 5, anvil_top.SAND, Enum.Material.Sand)
	anvil_top.ground(land, airport.centre + side * 150, along, reach * 2, 1700, top - 1, anvil_top.GRASS, Enum.Material.Grass)

	for _ = 1, 14 do
		local down: number = dice:NextNumber(-reach, reach)
		local size: number = dice:NextNumber(250, 700)
		local out: number = (dice:NextNumber(400, 650) + size / 2) * (if dice:NextNumber() < 0.5 then -1 else 1)
		local at: vector = airport.centre + along * down + side * out

		do
			local _42 = Instance.new("Part")
			_42.Name = "Hill"
			_42.Shape = Enum.PartType.Ball
			_42.Size = Vector3.new(size, size, size)
			_42.CFrame = CFrame.new(at.X, top - size * 0.3, at.Z)
			_42.Color = if size > 550 then anvil_top.ROCK else anvil_top.GRASS
			_42.Material = if size > 550 then Enum.Material.Rock else Enum.Material.Grass
			_42.Anchored = true
			_42.Parent = land
		end
	end

	for _ = 1, 60 do
		local down: number = dice:NextNumber(-reach, reach)
		local out: number = dice:NextNumber(300, 800) * (if dice:NextNumber() < 0.5 then -1 else 1)
		anvil_top.tree(land, airport.centre + along * down + side * out)
	end
end

@native function anvil_top.tree(parent, foot: vector)
	do
		local _43 = Instance.new("Part")
		_43.Name = "Trunk"
		_43.Size = Vector3.new(2, 14, 2)
		_43.CFrame = CFrame.new(foot + Vector3.new(0, 7, 0))
		_43.Color = anvil_top.BARK
		_43.Material = Enum.Material.Wood
		_43.Anchored = true
		_43.Parent = parent
	end

	do
		local _44 = Instance.new("Part")
		_44.Name = "Leaves"
		_44.Shape = Enum.PartType.Ball
		_44.Size = Vector3.new(14, 14, 14)
		_44.CFrame = CFrame.new(foot + Vector3.new(0, 17, 0))
		_44.Color = anvil_top.LEAF
		_44.Material = Enum.Material.Grass
		_44.Anchored = true
		_44.Parent = parent
	end
end

@native local function slab(parent, at: vector, facing: vector, size: vector, color: Color3, material, solid: boolean)
	do
		local _45 = Instance.new("Part")
		_45.Name = if solid then "Paving" else "Paint"
		_45.Size = size
		_45.CFrame = CFrame.lookAt(at, at + facing)
		_45.Color = color
		_45.Material = material
		_45.Anchored = true
		_45.CanCollide = solid
		_45.CanQuery = solid
		_45.CanTouch = false
		_45.Parent = parent
	end
end

@native function anvil_top.runway(world, airport: {any})
	local strip = Instance.new("Model")
	strip.Name = "Runway " .. Airport_number(airport, 1) .. "/" .. Airport_number(airport, -1)
	strip.Parent = world
	local along: vector = Airport_along(airport, 1)
	local side: vector = Airport_across(airport)
	local long: number = studs(airport.length)
	local wide: number = studs(airport.width)
	local _46 = math.ceil(long / 2000)
	if _46 * 0 ~= 0 then anvil_whole("math.ceil") end
	local pieces_: number = _46
	local piece: number = long / pieces_

	for i = 1, pieces_ do
		local at: vector = airport.centre + along * ((i - 0.5) * piece - long / 2) - Vector3.new(0, 0.5, 0)
		slab(strip, at, along, Vector3.new(wide, 1, piece), ASPHALT, Enum.Material.Asphalt, true)
	end

	local paint: vector = Vector3.new(0, 0.15, 0)
	local d: number = -long / 2 + 180

	while d < long / 2 - 180 do
		slab(strip, airport.centre + along * d + paint, along, Vector3.new(1.2, 0.1, 30), PAINT, Enum.Material.SmoothPlastic, false)
		d += 60
	end

	for _, way: number in {1, -1} do
		local end_: vector = airport.centre - along * (way * long / 2)
		local toward__: vector = along * way

		for k = 1, 8 do
			local x: number = (k - 4.5) * (wide / 9)
			slab(strip, end_ + toward__ * 30 + side * x + paint, toward__, Vector3.new(wide / 20, 0.1, 50), PAINT, Enum.Material.SmoothPlastic, false)
		end

		for _, k: number in {-1, 1} do
			slab(strip, end_ + toward__ * studs(300) + side * (k * wide / 4) + paint, toward__, Vector3.new(wide / 8, 0.1, 90), PAINT, Enum.Material.SmoothPlastic, false)
		end

		local sign = Instance.new("Part")
		sign.Name = "Number"
		sign.Size = Vector3.new(wide * 0.6, 0.1, 70)
		sign.CFrame = CFrame.lookAt(end_ + toward__ * 120 + paint, end_ + toward__ * 121 + paint)
		sign.Transparency = 1
		sign.Anchored = true
		sign.CanCollide = false
		sign.CanQuery = false
		sign.CanTouch = false

		do
			local surfacegui = Instance.new("SurfaceGui")
			surfacegui.Face = Enum.NormalId.Top
			surfacegui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			surfacegui.PixelsPerStud = 8

			do
				do
					local _47 = Instance.new("TextLabel")
					_47.Text = Airport_number(airport, way)
					_47.Size = UDim2.new(1, 0, 1, 0)
					_47.Rotation = 180
					_47.BackgroundTransparency = 1
					_47.TextColor3 = PAINT
					_47.TextScaled = true
					_47.Font = Enum.Font.GothamBlack
					_47.Parent = surfacegui
				end
			end

			surfacegui.Parent = sign
		end

		sign.Parent = strip
		sign.Name = "Number " .. Airport_number(airport, way)
	end

	local lamp: number = -long / 2
	local lamp_shows = anvil_set()

	while lamp <= long / 2 do
		for _, k: number in {-1, 1} do
			do
				local _48 = Instance.new("Part")
				_48.Name = "Light"
				_48.Size = Vector3.new(1.2, 1.2, 1.2)

				local function _49()
					_48.CFrame = CFrame.new(airport.centre + along * lamp + side * (k * (wide / 2 + 4)) + Vector3.new(0, 0.6, 0))
				end

				anvil_follow(_48, _49, lamp_shows)
				_48.Color = LAMP
				_48.Material = Enum.Material.Neon
				_48.Anchored = true
				_48.CanCollide = false
				_48.CanQuery = false
				_48.CanTouch = false
				_48.Parent = strip
			end
		end

		lamp += 120
		anvil_show(lamp_shows)
	end
end

@native function anvil_top.apron(world, airport: {any})
	local yard = Instance.new("Model")
	yard.Name = airport.name .. " apron"
	yard.Parent = world
	local along: vector = Airport_along(airport, 1)
	local side: vector = Airport_across(airport)
	local ground_: vector = Vector3.new(0, -0.5, 0)
	local middle: vector = airport.centre + side * 130
	slab(yard, middle + ground_, along, Vector3.new(140, 1, 720), anvil_top.CONCRETE, Enum.Material.Concrete, true)
	slab(yard, airport.centre + side * 70 + ground_ + Vector3.new(0, 0.25, 0), side, Vector3.new(36, 1, 70), ASPHALT, Enum.Material.Asphalt, true)

	for _, spot: CFrame in anvil_top.Airport_spots(airport) do
		slab(yard, spot.Position + Vector3.new(0, 0.15, 0), spot.LookVector, Vector3.new(1, 0.1, 50), LAMP, Enum.Material.SmoothPlastic, false)
	end

	local tower_at: vector = middle + side * 110 + along * 150

	do
		local _50 = Instance.new("Part")
		_50.Name = "Tower"
		_50.Size = Vector3.new(18, 70, 18)
		_50.CFrame = CFrame.new(tower_at + Vector3.new(0, 35, 0))
		_50.Color = anvil_top.CONCRETE
		_50.Material = Enum.Material.Concrete
		_50.Anchored = true
		_50.Parent = yard
	end

	local part_ = Instance.new("Part")
	part_.Name = "Cab"
	part_.Size = Vector3.new(28, 14, 28)
	part_.CFrame = CFrame.new(tower_at + Vector3.new(0, 77, 0))
	part_.Color = GLASS
	part_.Material = Enum.Material.Glass
	part_.Transparency = 0.3
	part_.Anchored = true

	do
		local billboardgui_ = Instance.new("BillboardGui")
		billboardgui_.Size = UDim2.new(0, 240, 0, 50)
		billboardgui_.StudsOffset = Vector3.new(0, 16, 0)
		billboardgui_.MaxDistance = 3000

		do
			do
				local _51 = Instance.new("TextLabel")
				_51.Text = airport.name .. " (" .. airport.code .. ")"
				_51.Size = UDim2.new(1, 0, 1, 0)
				_51.BackgroundTransparency = 1
				_51.TextColor3 = PAINT
				_51.TextStrokeTransparency = 0.4
				_51.TextScaled = true
				_51.Font = Enum.Font.GothamBold
				_51.Parent = billboardgui_
			end
		end

		billboardgui_.Parent = part_
	end

	part_.Parent = yard

	do
		local _52 = Instance.new("Part")
		_52.Name = "Hangar"
		_52.Size = Vector3.new(90, 40, 70)
		_52.CFrame = CFrame.lookAt(middle + side * 110 - along * 120 + Vector3.new(0, 20, 0), middle - along * 120 + Vector3.new(0, 20, 0))
		_52.Color = anvil_top.ROCK
		_52.Material = Enum.Material.DiamondPlate
		_52.Anchored = true
		_52.Parent = yard
	end

	do
		local _53 = Instance.new("SpawnLocation")
		_53.Name = airport.code .. " spawn"
		_53.Size = Vector3.new(12, 1, 12)
		_53.CFrame = CFrame.new(middle + side * 55)
		_53.Anchored = true
		_53.Neutral = true
		_53.Transparency = 1
		_53.CanCollide = false
		_53.Parent = yard
	end
end

function anvil_top.lighthouse(world, at: vector)
	anvil_top.disc(world, at, 160, 6, anvil_top.ROCK, Enum.Material.Rock)

	do
		local _54 = Instance.new("Part")
		_54.Name = "Lighthouse"
		_54.Shape = Enum.PartType.Cylinder
		_54.Size = Vector3.new(110, 26, 26)
		_54.CFrame = CFrame.new(at + Vector3.new(0, 61, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		_54.Color = PAINT
		_54.Material = Enum.Material.SmoothPlastic
		_54.Anchored = true
		_54.Parent = world
	end

	local part__ = Instance.new("Part")
	part__.Name = "Lamp"
	part__.Shape = Enum.PartType.Ball
	part__.Size = Vector3.new(18, 18, 18)
	part__.CFrame = CFrame.new(at + Vector3.new(0, 122, 0))
	part__.Color = LAMP
	part__.Material = Enum.Material.Neon
	part__.Anchored = true

	do
		do
			local _55 = Instance.new("PointLight")
			_55.Range = 60
			_55.Brightness = 3
			_55.Color = LAMP
			_55.Parent = part__
		end
	end

	part__.Parent = world
end

@native function anvil_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native function anvil_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _56 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _56 * 0 ~= 0 then anvil_whole("math.floor") end
		local ticks: number = _56
		return string.format(`%s.%0{places}d`, anvil_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _57 = math.floor(math.max(seconds, 0) + 1e-6)
	if _57 * 0 ~= 0 then anvil_whole("math.floor") end
	return anvil_top.whole_clock(_57)
end

@native function anvil_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _58 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _58 * 0 ~= 0 then anvil_whole("math.ceil") end
	return anvil_top.clock(_58 / scale, places)
end

@native function anvil_top.clock_since(start: number, places: number)
	return anvil_top.clock(workspace:GetServerTimeNow() - start, places)
end

@native local function gates()
	return {Vector3.new(3200, 140, 0), Vector3.new(4400, 200, 1600), Vector3.new(3000, 170, 2800), Vector3.new(1200, 140, 2600), Vector3.new(-800, 200, 2700), Vector3.new(-2800, 240, 1800), Vector3.new(-3800, 180, 0), Vector3.new(-2800, 140, -1800), Vector3.new(-800, 110, -1900), Vector3.new(1200, 90, -1800), Vector3.new(3000, 70, -600)}
end

@native function anvil_top.gate_frame(i: number)
	local all: {any} = gates()
	local _59 = math.max(i - 1, 1)
	local before: vector = all[_59] or anvil_past_end(all, _59)
	local _60 = math.min(i + 1, #all)
	local after: vector = all[_60] or anvil_past_end(all, _60)
	local all_item: vector = all[i] or anvil_past_end(all, i)
	return CFrame.lookAt(all_item, all_item + (after - before))
end

function anvil_top.lap_pays(seconds: number, best: number)
	local record: boolean = best == 0 or seconds < best
	local _61 = math.round(math.clamp(400 - seconds, 50, 250))
	if _61 * 0 ~= 0 then anvil_whole("math.round") end
	local pay: number = _61
	return if record then pay + 100 else pay, record
end

local function start_rings(player)
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	if pilot.sortie == nil then
		remote_tell:FireClient(player, "Take off first: the course starts east of Gull Bay.")
		return
	end

	pilot.ring_next = 1
	anvil_dirty(Pilot, pilot)
	remote_tell:FireClient(player, "Fly through the orange gates in order. The clock starts at the first.")
end

remote_start_rings.OnServerEvent:Connect(anvil_thread("remote `start_rings`", function(player)
	if not remote_start_rings_limit(player) then
		return
	end

	local anvil_r = anvil_ring
	anvil_ring, anvil_r[2], anvil_r[3] = anvil_r[1], player, anvil_stamp + 7
	start_rings(player)
end, true, nil, 7))

anvil_said[7] = {"start_rings", false}

@native function anvil_top.passed(player, gate: number)
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	if pilot.ring_next ~= gate or pilot.sortie == nil then
		return
	end

	if gate == 1 then
		pilot.ring_started = workspace:GetServerTimeNow()
		anvil_dirty(Pilot, pilot)
	end

	if gate < #gates() then
		pilot.ring_next = gate + 1
		anvil_dirty(Pilot, pilot)
		return
	end

	local seconds: number = workspace:GetServerTimeNow() - pilot.ring_started
	local pay: number, record: boolean = anvil_top.lap_pays(seconds, book.best_rings)
	pilot.ring_next = 0
	anvil_dirty(Pilot, pilot)
	book.money += pay
	anvil_show(anvil_shows[25])
	anvil_dirty(Logbook, book)

	if record then
		book.best_rings = seconds
		anvil_dirty(Logbook, book)
	end

	remote_tell:FireClient(player, `Course flown in {anvil_rich(anvil_top.clock(seconds, 1))}{anvil_rich(if record then ", your best" else "")}: paid {pay}.`)
end

@native function anvil_top.build_gates(world)
	local course = Instance.new("Folder")
	course.Name = "Rings"
	course.Parent = world

	for i = 1, #gates() do
		local frame: CFrame = anvil_top.gate_frame(i)
		local zone = Instance.new("Part")
		zone.Name = `Gate {i}`
		zone.Size = Vector3.new(90, 90, 6)
		zone.CFrame = frame
		zone.Transparency = 1
		zone.Anchored = true
		zone.CanCollide = false
		zone.CanQuery = false
		zone.CanTouch = false

		do
			local billboardgui__ = Instance.new("BillboardGui")
			billboardgui__.Size = UDim2.new(0, 60, 0, 30)
			billboardgui__.MaxDistance = 4000

			do
				do
					local _62 = Instance.new("TextLabel")
					_62.Text = `{i}`
					_62.Size = UDim2.new(1, 0, 1, 0)
					_62.BackgroundTransparency = 1
					_62.TextColor3 = GATE
					_62.TextStrokeTransparency = 0.2
					_62.TextScaled = true
					_62.Font = Enum.Font.GothamBlack
					_62.Parent = billboardgui__
				end
			end

			billboardgui__.Parent = zone
		end

		zone.Parent = course

		for _, offset_size in {{Vector3.new(0, 45, 0), Vector3.new(94, 4, 4)}, {Vector3.new(0, -45, 0), Vector3.new(94, 4, 4)}, {Vector3.new(45, 0, 0), Vector3.new(4, 90, 4)}, {Vector3.new(-45, 0, 0), Vector3.new(4, 90, 4)}} do
			local offset: vector = offset_size[1]
			local size: vector = offset_size[2]

			do
				local _63 = Instance.new("Part")
				_63.Name = "Frame"
				_63.Size = size
				_63.CFrame = frame * CFrame.new(offset)
				_63.Color = GATE
				_63.Material = Enum.Material.Neon
				_63.Anchored = true
				_63.CanCollide = false
				_63.CanQuery = false
				_63.CanTouch = false
				_63.Parent = course
			end
		end

		anvil_entered(zone):Connect(anvil_thread("`on` at rings.av:134", function(player)
			anvil_top.passed(player, i)
		end, true))
	end
end

function anvil_top.language_of_locale(locale: string)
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

function anvil_top.plural_of(n: number, language: number)
	local i: number = math.abs(n)

	if language == 0 or language == 3 or language == 5 or language == 11 or language == 18 or language == 20 or language == 22 or language == 26 or language == 43 then
		return if i == 1 then 1 else 5
	elseif language == 1 then
		return if i == 0 then 0 else if i == 1 then 1 else if i == 2 then 2 else if i % 100 >= 3 and i % 100 <= 10 then 3 else if i % 100 >= 11 and i % 100 <= 99 then 4 else 5
	elseif language == 2 or language == 21 then
		return if i == 0 or i == 1 then 1 else 5
	elseif language == 4 or language == 9 or language == 36 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else 5
	elseif language == 10 or language == 38 then
		return if i == 1 then 1 else if i >= 2 and i <= 4 then 3 else 5
	elseif language == 12 or language == 13 or language == 14 or language == 16 or language == 19 or language == 41 then
		return if i == 1 then 1 else 5
	elseif language == 15 then
		return if i == 1 or i == 2 or i == 3 or i % 10 ~= 4 and i % 10 ~= 6 and i % 10 ~= 9 then 1 else 5
	elseif language == 17 then
		return if i == 0 or i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 24 then
		return if i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 29 then
		return if i % 10 == 0 or i % 100 >= 11 and i % 100 <= 19 then 0 else if i % 10 == 1 and i % 100 ~= 11 then 1 else 5
	elseif language == 30 then
		return if i % 10 == 1 and not (i % 100 >= 11 and i % 100 <= 19) then 1 else if i % 10 >= 2 and i % 10 <= 9 and not (i % 100 >= 11 and i % 100 <= 19) then 3 else 5
	elseif language == 32 then
		return if i == 1 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else if i ~= 1 and i % 10 >= 0 and i % 10 <= 1 or i % 10 >= 5 and i % 10 <= 9 or i % 100 >= 12 and i % 100 <= 14 then 4 else 5
	elseif language == 33 then
		return if i >= 0 and i <= 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 34 then
		return if i == 1 then 1 else if i == 0 or i ~= 1 and i % 100 >= 1 and i % 100 <= 19 then 3 else 5
	elseif language == 35 or language == 44 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else if i % 10 == 0 or i % 10 >= 5 and i % 10 <= 9 or i % 100 >= 11 and i % 100 <= 14 then 4 else 5
	elseif language == 37 then
		return if i == 0 or i == 1 then 1 else 5
	elseif language == 39 then
		return if i % 100 == 1 then 1 else if i % 100 == 2 then 2 else if i % 100 >= 3 and i % 100 <= 4 then 3 else 5
	elseif language == 40 then
		return if i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	else
		return 5
	end
end

function anvil_top.ordinal_plural_of(n: number, language: number)
	local i: number = math.abs(n)

	if language == 0 then
		return if i == 1 then 1 else if i % 10 == 4 and i % 100 ~= 14 then 4 else 5
	elseif language == 2 then
		return if i == 1 or i == 5 or i == 7 or i == 8 or i == 9 or i == 10 then 1 else if i == 2 or i == 3 then 2 else if i == 4 then 3 else if i == 6 then 4 else 5
	elseif language == 13 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 == 2 and i % 100 ~= 12 then 2 else if i % 10 == 3 and i % 100 ~= 13 then 3 else 5
	elseif language == 15 or language == 17 or language == 31 or language == 34 or language == 45 then
		return if i == 1 then 1 else 5
	elseif language == 18 then
		return if i == 1 then 1 else if i == 0 or (i % 100 >= 2 and i % 100 <= 20 or i % 100 == 40 or i % 100 == 60 or i % 100 == 80) then 4 else 5
	elseif language == 21 then
		return if i == 1 then 1 else if i == 2 or i == 3 then 2 else if i == 4 then 3 else if i == 6 then 4 else 5
	elseif language == 22 then
		return if i == 1 or i == 5 then 1 else 5
	elseif language == 24 then
		return if i == 11 or i == 8 or i == 80 or i == 800 then 4 else 5
	elseif language == 26 then
		return if i % 10 == 6 or i % 10 == 9 or i % 10 == 0 and i ~= 0 then 4 else 5
	elseif language == 41 then
		return if (i % 10 == 1 or i % 10 == 2) and i % 100 ~= 11 and i % 100 ~= 12 then 1 else 5
	elseif language == 44 then
		return if i % 10 == 3 and i % 100 ~= 13 then 3 else 5
	else
		return 5
	end
end

function anvil_top.decimal_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return "."
	else
		return ","
	end
end

function anvil_top.group_sign(language: number)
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

function anvil_top.grouping(language: number)
	if language == 0 or language == 5 or language == 14 or language == 18 or language == 22 or language == 24 or language == 29 or language == 32 or language == 39 or language == 40 then
		return 3, 3, 5
	elseif language == 2 or language == 21 then
		return 3, 2, 4
	else
		return 3, 3, 4
	end
end

function anvil_top.list_two(language: number)
	if language == 0 then
		return " dhe "
	elseif language == 1 then
		return " و"
	elseif language == 2 then
		return " এবং "
	elseif language == 3 or language == 11 then
		return " og "
	elseif language == 5 or language == 35 or language == 36 then
		return " и "
	elseif language == 6 then
		return "နှင့် "
	elseif language == 7 or language == 8 then
		return "和"
	elseif language == 10 or language == 38 then
		return " a" .. utf8.char(160)
	elseif language == 12 then
		return " en "
	elseif language == 13 then
		return " and "
	elseif language == 14 or language == 16 then
		return " ja "
	elseif language == 15 then
		return " at "
	elseif language == 17 then
		return " et "
	elseif language == 18 then
		return " და "
	elseif language == 19 then
		return " und "
	elseif language == 20 then
		return " και "
	elseif language == 21 then
		return " और "
	elseif language == 22 then
		return " és "
	elseif language == 23 or language == 31 then
		return " dan "
	elseif language == 24 or language == 33 then
		return " e "
	elseif language == 25 then
		return "、"
	elseif language == 26 then
		return " және "
	elseif language == 27 then
		return " និង" .. utf8.char(8203)
	elseif language == 28 then
		return " 및 "
	elseif language == 29 then
		return " un "
	elseif language == 30 then
		return " ir "
	elseif language == 34 then
		return " și "
	elseif language == 37 then
		return " සහ "
	elseif language == 39 then
		return " in "
	elseif language == 40 then
		return " y "
	elseif language == 41 then
		return " och "
	elseif language == 42 then
		return "และ"
	elseif language == 43 then
		return " ve "
	elseif language == 44 then
		return " і "
	elseif language == 45 then
		return " và "
	else
		return " i "
	end
end

function anvil_top.list_more(language: number)
	if language == 1 then
		return " و"
	elseif language == 6 then
		return " - "
	elseif language == 7 or language == 8 or language == 25 then
		return "、"
	elseif language == 42 then
		return " "
	else
		return ", "
	end
end

function anvil_top.list_last(language: number)
	if language == 0 then
		return " dhe "
	elseif language == 1 then
		return " و"
	elseif language == 2 then
		return " এবং "
	elseif language == 3 or language == 11 then
		return " og "
	elseif language == 5 or language == 35 or language == 36 then
		return " и "
	elseif language == 6 then
		return "နှင့် "
	elseif language == 7 or language == 8 then
		return "和"
	elseif language == 10 then
		return " a" .. utf8.char(160)
	elseif language == 12 then
		return " en "
	elseif language == 13 then
		return " and "
	elseif language == 14 or language == 16 then
		return " ja "
	elseif language == 15 then
		return ", at "
	elseif language == 17 then
		return " et "
	elseif language == 18 then
		return " და "
	elseif language == 19 then
		return " und "
	elseif language == 20 then
		return " και "
	elseif language == 21 then
		return ", और "
	elseif language == 22 then
		return " és "
	elseif language == 23 then
		return ", dan "
	elseif language == 24 or language == 33 then
		return " e "
	elseif language == 25 then
		return "、"
	elseif language == 26 then
		return ", "
	elseif language == 27 then
		return " និង "
	elseif language == 28 then
		return " 및 "
	elseif language == 29 then
		return " un "
	elseif language == 30 then
		return " ir "
	elseif language == 31 then
		return " dan "
	elseif language == 34 then
		return " și "
	elseif language == 37 then
		return ", සහ "
	elseif language == 38 then
		return " a "
	elseif language == 39 then
		return " in "
	elseif language == 40 then
		return " y "
	elseif language == 41 then
		return " och "
	elseif language == 42 then
		return " และ"
	elseif language == 43 then
		return " ve "
	elseif language == 44 then
		return " і "
	elseif language == 45 then
		return " và "
	else
		return " i "
	end
end

function anvil_top.ordinal_parts(place: number, language: number)
	if language == 1 or language == 20 or language == 35 then
		return "", ""
	elseif language == 7 or language == 8 or language == 25 then
		return "第", ""
	elseif language == 12 then
		return "", "e"
	elseif language == 13 then
		local after: string

		if place == 1 then
			after = "st"
		elseif place == 2 then
			after = "nd"
		elseif place == 3 then
			after = "rd"
		else
			after = "th"
		end

		return "", after
	elseif language == 15 then
		return "ika", ""
	elseif language == 17 then
		local after: string

		if place == 1 then
			after = "er"
		else
			after = "e"
		end

		return "", after
	elseif language == 21 then
		local after: string

		if place == 1 then
			after = "ला"
		elseif place == 2 then
			after = "रा"
		elseif place == 3 then
			after = "था"
		elseif place == 4 then
			after = "ठा"
		else
			after = "वाँ"
		end

		return "", after
	elseif language == 23 then
		return "ke-", ""
	elseif language == 26 then
		local after: string

		if place == 4 then
			after = "-шы"
		else
			after = "-ші"
		end

		return "", after
	elseif language == 27 then
		return "ទី", ""
	elseif language == 28 then
		return "", "번째"
	elseif language == 33 then
		return "", "º"
	elseif language == 34 then
		return "", "a"
	elseif language == 40 then
		return "", ".º"
	elseif language == 41 then
		local after: string

		if place == 1 then
			after = ":a"
		else
			after = ":e"
		end

		return "", after
	elseif language == 42 then
		return "ที่" .. utf8.char(160), ""
	elseif language == 44 then
		local after: string

		if place == 3 then
			after = "-ій"
		else
			after = "-ий"
		end

		return "", after
	elseif language == 45 then
		return "thứ ", ""
	else
		return nil
	end
end

function anvil_top.suffix(step_: number)
	if step_ == 1 then
		return "K"
	elseif step_ == 2 then
		return "M"
	elseif step_ == 3 then
		return "B"
	elseif step_ == 4 then
		return "T"
	elseif step_ == 5 then
		return "Qd"
	elseif step_ == 6 then
		return "Qn"
	elseif step_ == 7 then
		return "Sx"
	elseif step_ == 8 then
		return "Sp"
	elseif step_ == 9 then
		return "Oc"
	elseif step_ == 10 then
		return "No"
	else
		return "Dc"
	end
end

@native function anvil_top.commas(digits: string, language: number)
	local first: number, rest: number, least: number = anvil_top.grouping(language)
	local size: number = string.len(digits)

	if size < least then
		return digits
	end

	local sign: string = anvil_top.group_sign(language)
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
	local _64 = anvil_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _64[1], _64[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else anvil_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. anvil_top.commas(whole, language) .. fraction
end

@native function anvil_top.short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _65 = math.floor(math.abs(n))
	if _65 * 0 ~= 0 then anvil_whole("math.floor") end
	local digits: string = string.format("%.0f", _65)
	local sign: string = if n <= -1 then "-" else ""
	local size: number = string.len(digits)

	if size <= 3 then
		return sign .. digits
	end

	local step_: number = math.min((size - 1) // 3, 11)
	local head: number = size - step_ * 3
	local shown: string = string.sub(digits, 1, math.max(head, 3))
	local after: string = string.sub(shown, head + 1)

	while string.sub(after, -1) == "0" do
		after = string.sub(after, 1, -2)
	end

	local point: string = if after == "" then "" else anvil_top.decimal_sign(language) .. after
	return sign .. string.sub(shown, 1, head) .. point .. anvil_top.suffix(step_)
end

function anvil_top.count(n: number, one: string, many: string?, language: number)
	if anvil_top.plural_of(n, language) == 1 then
		return grouped(n, 0, language) .. " " .. one
	end

	return grouped(n, 0, language) .. " " .. (many or one .. "s")
end

function anvil_top.plural(n: number, language: number)
	return anvil_top.plural_of(n, language)
end

function anvil_top.ordinal(n: number, language: number)
	local number: string = grouped(n, 0, language)
	local _66 = anvil_tuple(2, anvil_top.ordinal_parts(anvil_top.ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _66[1], _66[2]
	return before .. number .. after
end

function anvil_top.listed(names: {any}, language: number)
	local names_len: number = #names

	if names_len == 0 then
		return ""
	end

	if names_len == 1 then
		return names[1]
	end

	if names_len == 2 then
		return names[1] .. anvil_top.list_two(language) .. names[2]
	end

	return table.concat(anvil_sub_list(names, 1, names_len - 1), anvil_top.list_more(language)) .. anvil_top.list_last(language) .. names[names_len]
end

function anvil_top.language_of(player)
	return anvil_top.language_of_locale(player.LocaleId) or 13
end

anvil_top.world = anvil_top.build_map()
anvil_top.build_gates(anvil_top.world)
anvil_top.watch_every_aircraft(anvil_top.world)
anvil_saved_start({Logbook})

return {
	["units"] = {
		knots = knots,
		mps_of = mps_of,
		feet = feet,
		feet_per_minute = feet_per_minute,
		studs = studs,
		metres = metres,
		density = density,
	},
	["airframes"] = {
		Airframe = {
			mass = anvil_top.Airframe_mass,
			spring = anvil_top.Airframe_spring,
			aspect = anvil_top.Airframe_aspect,
		},
		Plane = {
			Trainer = 0,
			Airliner = 1,
			Jet = 2,
			title = Plane_title,
			price = Plane_price,
			seats = anvil_top.Plane_seats,
			frame = Plane_frame,
		},
	},
	["airports"] = {
		airports = airports,
		runway_in_use = runway_in_use,
		nearest = nearest,
		Airport = {
			along = Airport_along,
			across = Airport_across,
			runway = anvil_top.Airport_runway,
			threshold = Airport_threshold,
			number = Airport_number,
			place_of = anvil_top.Airport_place_of,
			on_runway = anvil_top.Airport_on_runway,
			spots = anvil_top.Airport_spots,
			distance = anvil_top.Airport_distance,
		},
	},
	["flight"] = {
		parked = parked,
		fly = fly,
		settle = anvil_top.settle,
		lift_of = anvil_top.lift_of,
		to_world = to_world,
		to_body = anvil_top.to_body,
		point_of = anvil_top.point_of,
		Wreck = {
			Ground = 0,
			Water = 1,
			Gear = 2,
			Overstress = 3,
		},
	},
	["craft"] = {
		build_craft = anvil_top.build_craft,
		hold_up = anvil_top.hold_up,
		wreckage = anvil_top.wreckage,
		probe_of = anvil_top.probe_of,
	},
	["jobs"] = {
		offers = offers,
		allowed = anvil_top.allowed,
		payout = payout,
	},
	["watch"] = {
		fastest = anvil_top.fastest,
		observe = observe,
		follow = follow,
		judge = judge,
		grade_of = anvil_top.grade_of,
		grade_pays = anvil_top.grade_pays,
	},
	["pilot"] = {
		better = anvil_top.better,
	},
	["weather"] = {
		wind_at = anvil_top.wind_at,
		wind_from = anvil_top.wind_from,
		change = anvil_top.change,
	},
	["flights"] = {
		repair_cost = anvil_top.repair_cost,
		watch_every_aircraft = anvil_top.watch_every_aircraft,
	},
	["cockpit"] = {
		approach_to = anvil_top.approach_to,
		View = {
			Chase = 0,
			Cockpit = 1,
			Wide = 2,
			next = anvil_top.View_next,
		},
	},
	["map"] = {
		build_map = anvil_top.build_map,
	},
	["rings"] = {
		gates = gates,
		gate_frame = anvil_top.gate_frame,
		lap_pays = anvil_top.lap_pays,
		build_gates = anvil_top.build_gates,
	},
}
