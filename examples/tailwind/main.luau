--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2554 1455 2567 0 2653 1484 2664 0 2666 14 2667 15 2668 14 2670 18 2671 19 2672 18 2674 22 2675 23 2676 22 2678 26 2679 27 2680 26 2682 30 2683 31 2684 30 2686 34 2687 35 2688 34 2690 39 2691 40 2692 41 2693 42 2694 41 2696 60 2697 66 2698 67 2699 66 2700 68 2701 66 2702 69 2703 66 2704 60 2707 75 2708 76 2709 75 2710 77 2711 75 2712 78 2713 75 2714 60 2717 84 2718 85 2719 84 2720 86 2721 84 2722 87 2723 84 2724 60 2727 92 2728 93 2729 92 2730 94 2731 92 2732 95 2733 92 2734 60 2736 112 2737 170 2738 112 2741 175 2743 176 2744 177 2745 178 2746 177 2748 112 2749 182 2753 186 2754 187 2755 186 2757 243 2758 244 2759 243 2761 298 2762 299 2763 298 2765 356 2766 366 2767 367 2768 366 2770 356 2771 371 2772 372 2773 371 2775 356 2776 377 2780 356 2781 382 2782 356 2785 387 2786 388 2789 389 2790 390 2791 389 2793 356 2794 396 2795 397 2796 396 2798 356 2799 401 2800 402 2801 401 2803 356 2804 407 2805 408 2806 410 2809 411 2810 412 2813 415 2814 412 2816 356 2817 420 2818 356 2820 424 2821 425 2822 424 2824 433 2825 434 2826 433 2828 438 2829 439 2830 440 2832 442 2833 443 2834 444 2838 448 2839 444 2841 475 2842 476 2843 477 2844 478 2845 479 2846 480 2847 481 2848 482 2849 483 2850 484 2851 485 2852 486 2853 488 2854 489 2855 490 2856 491 2857 492 2858 493 2859 494 2860 495 2862 526 2863 527 2864 528 2865 527 2866 529 2867 527 2868 530 2869 527 2870 526 2872 534 2873 535 2875 537 2876 538 2877 537 2878 555 2879 537 2880 570 2881 537 2882 535 2884 587 2885 588 2886 589 2887 588 2888 590 2889 588 2890 591 2891 588 2892 587 2894 595 2895 596 2896 595 2898 601 2899 602 2900 603 2901 604 2902 606 2904 607 2905 608 2906 609 2907 610 2908 611 2909 612 2910 613 2911 614 2912 615 2913 617 2917 618 2926 607 2927 621 2929 623 2931 624 2932 626 2933 627 2934 628 2935 629 2936 630 2937 631 2938 632 2939 633 2940 634 2941 635 2942 636 2943 626 2945 639 2954 642 2955 643 2956 644 2957 645 2958 646 2959 647 2960 648 2961 649 2962 642 2964 652 2971 654 2978 655 2980 656 2981 657 2982 658 2983 659 2984 660 2985 661 2986 662 2987 655 2991 654 2992 606 2993 667 2994 606 2996 672 2997 673 3001 677 3002 678 3003 680 3004 681 3005 682 3006 683 3007 684 3008 685 3009 686 3010 687 3011 688 3012 689 3013 690 3015 692 3016 693 3025 680 3027 696 3028 697 3032 767 3033 768 3034 767 3036 772 3037 773 3038 774 3041 777 3042 778 3044 780 3045 781 3046 782 3049 785 3052 789 3053 790 3054 791 3055 793 3058 794 3060 796 3064 801 3065 802 3066 803 3070 804 3071 805 3072 806 3073 808 3074 809 3075 808 3077 813 3078 814 3079 813 3081 818 3082 819 3083 818 3085 823 3086 824 3087 823 3089 827 3090 828 3091 827 3093 831 3094 832 3095 833 3096 834 3097 835 3098 836 3099 837 3101 839 3103 840 3105 841 3106 842 3108 844 3109 845 3110 846 3111 847 3112 848 3113 849 3114 850 3115 851 3116 852 3117 853 3118 856 3120 857 3121 859 3122 860 3123 861 3124 862 3125 863 3126 864 3127 866 3129 868 3130 869 3131 870 3132 871 3134 872 3135 873 3138 877 3139 878 3140 879 3144 881 3145 882 3147 884 3149 886 3150 887 3154 891 3155 892 3156 893 3157 896 3158 897 3159 898 3160 899 3163 900 3164 901 3165 902 3166 904 3167 907 3168 908 3169 910 3171 916 3172 917 3173 918 3174 919 3175 920 3177 922 3179 923 3182 925 3183 926 3185 928 3186 929 3188 931 3191 934 3194 936 3195 937 3199 943 3200 944 3201 945 3202 946 3203 947 3205 949 3206 950 3207 951 3210 954 3211 955 3212 956 3213 957 3215 960 3216 961 3217 962 3219 963 3225 964 3229 966 3230 967 3233 970 3234 971 3235 972 3238 975 3239 976 3240 977 3242 978 3243 979 3245 981 3246 982 3249 985 3250 986 3251 987 3252 988 3253 989 3254 990 3255 991 3256 992 3257 993 3258 994 3259 996 3260 1000 3261 1001 3264 1004 3265 1005 3269 1012 3270 1013 3271 1012 3273 1018 3274 1019 3275 1020 3278 1023 3279 1024 3281 1026 3282 1027 3283 1029 3287 1030 3288 1031 3292 1035 3293 1036 3294 1038 3297 1039 3302 1072 3303 1073 3304 1074 3305 1073 3306 1075 3307 1073 3308 1076 3309 1073 3310 1072 3312 1081 3313 1082 3314 1083 3315 1084 3317 1086 3318 1087 3319 1088 3322 1091 3325 1092 3326 1093 3332 1096 3333 1093 3335 1101 3336 1102 3337 1103 3338 1104 3339 1103 3341 1108 3342 1109 3343 1110 3344 1109 3346 1164 3347 1165 3348 1164 3350 1169 3351 1170 3352 1171 3354 1172 3356 1173 3358 1175 3359 1176 3362 1179 3365 1180 3368 1181 3369 1182 3370 1183 3371 1184 3372 1185 3375 1188 3376 1189 3379 1192 3381 1193 3382 1192 3384 1218 3385 1219 3387 1220 3388 1221 3389 1223 3393 1225 3394 1226 3399 1230 3400 1231 3401 1232 3404 1235 3405 1236 3406 1237 3411 1241 3412 1242 3414 1244 3419 1248 3420 1249 3422 1251 3423 1252 3428 1258 3429 1252 3431 1273 3432 1274 3433 1275 3435 1276 3436 1277 3437 1278 3438 1280 3439 1281 3440 1282 3441 1283 3443 1285 3444 1286 3446 1288 3449 1291 3450 1292 3453 1295 3454 1292 3456 1307 3457 1308 3458 1307 3460 1322 3461 1323 3462 1324 3463 1323 3464 1325 3465 1323 3466 1326 3467 1323 3468 1327 3469 1323 3470 1328 3471 1323 3472 1322 3474 1382 3475 1383 3476 1382 3478 1455 3479 1471 3482 1455 3494 1456 3506 1461 3518 1469 3531 1493 3532 1494 3533 1493 3535 1511 3538 1514 3539 1515 3540 1516 3541 1518 3543 1524 3544 1518 3546 1528 3547 1529 3548 1530 3551 1529 3553 1534 3554 1535 3555 1536 3556 1538 3557 1536 3559 1545 3561 1547 3562 1548 3566 1552 3567 1553 3570 1586 3574 1589 3575 1590 3576 1589 3578 1593 3579 1594 3580 1595 3582 1597 3583 1598 3584 1599 3588 1603 3589 1604 3593 1608 3594 1604 3596 1612 3597 1613 3600 1614 3601 1615 3605 1620 3638 1622 3644 1623 3650 1624 3651 1625 3657 1627 3658 1628 3661 1631 3662 1632 3663 1633 3666 1636 3667 1637 3668 1639 3670 1641 3671 1642 3672 1643 3675 1646 3676 1647 3682 1648 3683 1649 3684 1650 3685 1651 3686 1652 3687 1653 3689 1655 3690 1656 3691 1657 3692 1658 3695 1659 3696 1660 3703 1667 3706 1621 3709 1671 3710 1673 3716 1674 3722 1676 3723 1677 3725 1679 3729 1672 3741 1685 3763 1687 3769 1688 3775 1689 3781 1690 3782 1692 3783 1693 3786 1694 3788 1695 3790 1696 3791 1698 3794 1699 3795 1698 3796 1700 3797 1698 3798 1701 3799 1698 3800 1702 3801 1698 3803 1705 3805 1707 3806 1708 3810 1686 3813 1713 3814 1714 3815 1715 3818 1716 3819 1717 3820 1718 3821 1719 3822 1721 3825 1722 3828 1725 3829 1722 3831 1729 3832 1730 3833 1731 3835 1732 3838 1735 3839 1736 3845 1737 3847 1739 3848 1740 3851 1743 3853 1744 3854 1745 3856 1746 3859 1747 3861 1749 3864 1750 3865 1751 3866 1752 3867 1110 3868 1752 3869 1753 3872 1754 3874 1755 3876 1756 3881 1762 3882 1763 3883 1764 3884 1765 3886 1767 3887 1768 3893 1769 3899 1770 3905 1772 3906 1773 3909 1776 3910 1777 3912 1779 3913 1780 3914 1781 3917 1784 3923 1787 3924 1788 3927 1790 3931 1794 3935 1796 3938 1797 3948 1806 3949 1807 3950 1808 3951 1809 3956 1816 3957 1818 3958 1816 3960 1817 3977 1821 3978 1822 3984 1823 3990 1824 3992 1826 3993 1827 3996 1830 3997 1827 3999 1833 4000 1835 4006 1836 4022 1837 4024 1838 4026 1839 4027 1838 4029 1834 4053 1842 4075 1844 4081 1846 4082 1847 4085 1850 4086 1851 4087 1852 4090 1855 4093 1856 4095 1857 4098 1843 4101 1862 4102 1863 4108 1864 4114 1865 4120 1866 4121 1867 4122 1868 4126 1870 4127 1871 4128 1872 4129 1873 4130 1874 4134 1998 4135 2004 4136 2005 4137 2004 4138 2006 4139 2004 4140 2007 4141 2004 4142 1998 4144 2057 4145 2058 4148 2057 4150 2062 4151 2063 4153 2065 4154 2066 4157 2069 4158 2070 4159 2069 4161 2073 4162 2074 4163 2075 4164 2076 4165 2077 4166 2078 4168 2079 4169 2080 4170 2081 4171 2082 4172 2083 4173 2085 4174 2083 4176 2096 4177 2097 4178 2098 4179 2099 4180 2100 4181 2101 4183 2103 4189 2130 4190 2131 4191 2130 4193 2284 4194 2285 4197 2286 4200 2289 4201 2290 4202 2289 4204 2293 4205 2294 4207 2296 4208 2297 4209 2298 4213 2303 4214 2304 4215 2305 4216 2306 4217 2305 4219 2310 4220 2311 4221 2312 4222 2313 4223 2314 4224 2315 4225 2314 4227 2318 4228 2319 4229 2318 4231 2322 4232 2323 4234 2324 4237 2328 4238 2329 4239 2330 4240 2331 4241 2332 4244 2336 4245 2337 4246 2338 4247 2339 4250 2343 4251 2344 4252 2345 4253 2346 4255 2348 4256 2349 4257 2350 4260 2353 4261 2354 4263 2356 4264 2357 4268 2361 4269 2357 4271 2365 4272 2366 4273 2367 4274 2368 4275 2369 4276 2368 4278 2420 4279 2421 4280 2422 4281 2423 4283 2425 4284 2426 4285 2427 4286 2428 4289 2431 4290 2428 4292 2536 4293 2537 4294 2538 4295 2539 4296 2540 4297 2541 4298 2542 4299 2541 4301 2609 4302 2610 4305 2611 4307 2613 4308 2614 4309 2615 4310 2616 4313 2619 4314 2620 4315 2619 4317 2623 4318 2624 4321 2625 4324 2627 4325 2628 4328 2630 4329 2631 4331 2632 4332 2633 4334 2634 4339 2635 4340 2636 4341 2637 4342 2638 4343 2639 4344 2640 4345 2641 4346 2642 4347 2631 4349 2645 4353 2648 4358 2653 4359 2654 4361 2656 4363 2657 4364 2658 4365 2659 4366 2660 4367 2661 4368 2662 4369 2663 4370 2664 4371 2656 4374 2669 4375 2670 4378 2671 4379 2672 4380 2673 4381 2674 4382 2675 4384 2677 4385 2678 4386 2679 4387 2680 4388 2681 4391 2684 4392 2685 4393 2686 4394 2687 4395 2688 4397 2690 4399 2691 4400 2692 4401 2693 4402 2694 4403 2695 4404 2696 4405 2697 4406 2698 4407 2690 4410 2702 4411 2703 4412 2704 4413 2705 4417 2709 4418 2710 4420 2711 4421 2712 4422 2713 4423 2714 4424 2715 4425 2716 4426 2717 4427 2710 4429 2720 4431 2721 4432 2722 4433 2723 4434 2724 4435 2725 4436 2726 4437 2727 4438 2728 4439 2720 4442 2733 4443 2734 4445 2735 4446 2736 4447 2737 4448 2738 4449 2739 4450 2740 4451 2741 4452 2742 4453 2743 4454 2744 4455 2734 4458 2748 4459 2749 4462 2750 4463 2751 4464 2752 4465 2753 4466 2754 4469 2755 4471 2757 4472 2758 4473 2759 4476 2762 4477 2763 4479 2765 4480 2766 4481 2767 4484 2770 4485 2771 4486 2772 4488 2774 4489 2775 4490 2776 4493 2779 4494 2780 4497 2783 4498 2784 4499 2785 4500 2786 4501 2787 4502 2788 4503 2789 4504 2790 4505 2791 4507 2793 4508 2794 4514 2795 4516 2796 4517 2797 4518 2798 4519 2799 4520 2800 4521 2801 4522 2802 4523 2795 4527 2794 4530 2783 4531 2807 4534 2810 4537 2812 4538 2813 4539 2814 4541 2815 4542 2816 4544 2817 4549 2818 4550 2819 4551 2820 4552 2821 4553 2822 4554 2823 4555 2824 4556 2814 4559 2828 4564 2832 4565 2833 4568 2834 4569 2835 4570 2836 4571 2837 4572 2839 4573 2840 4575 2842 4576 2843 4579 2846 4581 2848 4583 2849 4584 2850 4585 2851 4586 2852 4587 2853 4588 2854 4589 2855 4590 2848 4592 2858 4593 2859 4594 2860 4595 2861 4596 2862 4597 2863 4598 2864 4599 2865 4601 2867 4602 2868 4608 2869 4610 2870 4611 2871 4612 2872 4613 2873 4614 2874 4615 2875 4616 2876 4617 2869 4621 2868 4624 2858 4626 2881 4628 2882 4629 2883 4630 2884 4631 2885 4632 2886 4633 2887 4634 2888 4635 2881 4637 2891 4639 2892 4640 2893 4641 2894 4642 2895 4643 2896 4644 2897 4645 2898 4646 2899 4647 2891 4650 2903 4651 2904 4653 2906 4655 2907 4656 2908 4657 2909 4658 2910 4659 2911 4660 2912 4661 2913 4662 2914 4663 2906 4665 2917 4666 2918 4667 2919 4668 2920 4669 2921 4670 2922 4671 2923 4672 2924 4674 2926 4675 2927 4684 2917 4687 2931 4688 2932 4689 2931 4691 2941 4692 2942 4693 2943 4694 2944 4697 2945 4700 2948 4703 2945 4705 2953 4706 2954 4707 2955 4710 2954 4712 2959 4713 2960 4714 2959 4716 2971 4717 2972 4718 2971 4720 2988 4721 2989 4722 2990 4724 2991 4726 2992 4730 2996 4731 2997 4732 2998 4735 2999 4736 2998 4738 3002 4739 3004 4745 3006 4746 3007 4747 3008 4750 3011 4752 3012 4755 3003 4767 3015 4768 3016 4774 3017 4780 3019 4781 3020 4784 3023 4785 3024 4789 3027 4790 3028 4792 3029 4795 3032 4796 3033 4797 3034 4799 3035 4803 3037 4804 3038 4808 3041 4811 3044 4812 3045 4816 3048 4817 3049 4818 3051 4819 3052 4820 3053 4821 3054 4822 3055 4823 3056 4824 3057 4825 3058 4826 3059 4828 3061 4829 3062 4834 3063 4836 3064 4837 3065 4838 3066 4839 3067 4840 3068 4841 3069 4842 3070 4843 3063 4847 3062 4850 3051 4852 3075 4856 3081 4858 3082 4859 3083 4860 3084 4861 3085 4862 3086 4863 3087 4864 3088 4865 3089 4866 3090 4867 3091 4868 3081 4871 3095 4872 3096 4877 3181 4878 3182 4880 3184 4881 3185 4884 3188 4885 3189 4888 3192 4889 3193 4892 3196 4893 3197 4896 3200 4897 3201 4900 3204 4901 3205 4904 3208 4905 3209 4908 3212 4910 3214 4911 3215 4912 3214 4913 3216 4914 3214 4915 3217 4916 3214 4917 3218 4918 3214 4919 3219 4920 3214 4921 3220 4922 3214 4923 3221 4924 3214 4925 3222 4926 3214 4927 3223 4928 3214 4929 3224 4930 3214 4931 3225 4932 3214 4933 3226 4934 3214 4935 3227 4936 3214 4937 3228 4938 3214 4939 3229 4940 3214 4941 3230 4942 3214 4943 3231 4944 3214 4945 3232 4946 3214 4947 3233 4948 3214 4949 3234 4950 3214 4951 3235 4952 3214 4953 3236 4954 3214 4955 3237 4956 3214 4957 3238 4958 3214 4959 3239 4960 3214 4961 3240 4962 3214 4963 3241 4964 3214 4965 3242 4966 3214 4967 3243 4968 3214 4969 3244 4970 3214 4971 3245 4972 3214 4973 3246 4974 3214 4975 3247 4976 3214 4977 3248 4978 3214 4979 3249 4980 3214 4981 3250 4982 3214 4983 3251 4984 3214 4985 3252 4986 3214 4987 3253 4988 3214 4989 3254 4990 3214 4991 3255 4992 3214 4993 3256 4994 3214 4995 3257 4996 3214 4997 3258 4998 3214 4999 3259 5000 3214 5001 3260 5002 3214 5003 3212 5005 3265 5006 3266 5008 3268 5009 3270 5010 3268 5011 3277 5012 3268 5013 3292 5014 3268 5015 3299 5016 3268 5017 3308 5018 3268 5019 3317 5020 3268 5021 3324 5022 3268 5023 3331 5024 3268 5025 3340 5026 3268 5027 3349 5028 3268 5029 3358 5030 3268 5031 3367 5032 3268 5033 3378 5034 3268 5035 3387 5036 3268 5037 3396 5038 3268 5039 3407 5040 3268 5041 3414 5042 3268 5043 3425 5044 3268 5045 3433 5046 3268 5047 3266 5049 3438 5050 3439 5052 3441 5053 3443 5054 3441 5055 3452 5056 3441 5057 3465 5058 3441 5059 3476 5060 3441 5061 3483 5062 3441 5063 3492 5064 3441 5065 3505 5066 3441 5067 3512 5068 3441 5069 3519 5070 3441 5071 3526 5072 3441 5073 3533 5074 3441 5075 3539 5076 3441 5077 3439 5079 3544 5080 3545 5081 3546 5082 3545 5083 3547 5084 3545 5085 3544 5087 3552 5088 3553 5089 3554 5090 3553 5091 3555 5092 3553 5093 3556 5094 3553 5095 3557 5096 3553 5097 3552 5099 3563 5100 3564 5101 3565 5102 3564 5103 3566 5104 3564 5105 3567 5106 3564 5107 3563 5109 3572 5110 3573 5111 3574 5112 3573 5113 3575 5114 3573 5115 3576 5116 3573 5117 3577 5118 3573 5119 3578 5120 3573 5121 3579 5122 3573 5123 3580 5124 3573 5125 3581 5126 3573 5127 3582 5128 3573 5129 3583 5130 3573 5131 3584 5132 3573 5133 3585 5134 3573 5135 3586 5136 3573 5137 3587 5138 3573 5139 3588 5140 3573 5141 3589 5142 3573 5143 3590 5144 3573 5145 3591 5146 3573 5147 3592 5148 3573 5149 3593 5150 3573 5151 3594 5152 3573 5153 3595 5154 3573 5155 3596 5156 3573 5157 3597 5158 3573 5159 3598 5160 3573 5161 3599 5162 3573 5163 3600 5164 3573 5165 3601 5166 3573 5167 3602 5168 3573 5169 3603 5170 3573 5171 3604 5172 3573 5173 3605 5174 3573 5175 3606 5176 3573 5177 3607 5178 3573 5179 3608 5180 3573 5181 3609 5182 3573 5183 3572 5185 3614 5186 3615 5187 3616 5188 3615 5189 3617 5190 3615 5191 3618 5192 3615 5193 3619 5194 3615 5195 3620 5196 3615 5197 3614 5199 3625 5200 3626 5201 3627 5202 3626 5203 3628 5204 3626 5205 3629 5206 3626 5207 3630 5208 3626 5209 3631 5210 3626 5211 3632 5212 3626 5213 3633 5214 3626 5215 3634 5216 3626 5217 3635 5218 3626 5219 3636 5220 3626 5221 3637 5222 3626 5223 3638 5224 3626 5225 3639 5226 3626 5227 3640 5228 3626 5229 3641 5230 3626 5231 3642 5232 3626 5233 3643 5234 3626 5235 3644 5236 3626 5237 3645 5238 3626 5239 3646 5240 3626 5241 3647 5242 3626 5243 3648 5244 3626 5245 3649 5246 3626 5247 3650 5248 3626 5249 3651 5250 3626 5251 3652 5252 3626 5253 3653 5254 3626 5255 3654 5256 3626 5257 3655 5258 3626 5259 3656 5260 3626 5261 3657 5262 3626 5263 3658 5264 3626 5265 3659 5266 3626 5267 3660 5268 3626 5269 3661 5270 3626 5271 3662 5272 3626 5273 3663 5274 3626 5275 3664 5276 3626 5277 3625 5279 3671 5280 3672 5281 3673 5282 3672 5283 3674 5284 3672 5285 3675 5286 3672 5287 3677 5290 3678 5291 3677 5292 3679 5293 3677 5294 3680 5295 3677 5296 3681 5297 3677 5299 3684 5300 3677 5301 3686 5302 3677 5303 3688 5306 3689 5307 3688 5308 3690 5309 3688 5311 3693 5312 3688 5313 3696 5316 3697 5317 3696 5318 3698 5319 3696 5320 3699 5321 3696 5322 3700 5323 3696 5324 3701 5325 3696 5327 3704 5328 3696 5329 3706 5330 3696 5331 3708 5334 3709 5335 3708 5336 3710 5337 3708 5339 3713 5340 3708 5341 3715 5342 3708 5343 3716 5344 3708 5345 3717 5346 3708 5347 3718 5348 3708 5349 3719 5350 3708 5351 3721 5354 3722 5355 3721 5356 3723 5357 3721 5359 3726 5360 3721 5361 3728 5362 3721 5363 3730 5366 3731 5367 3730 5368 3732 5369 3730 5371 3735 5372 3730 5373 3737 5374 3730 5375 3738 5376 3730 5377 3671 5379 3745 5380 3746 5381 3747 5382 3746 5383 3748 5384 3746 5385 3749 5386 3746 5387 3750 5388 3746 5389 3751 5390 3746 5391 3752 5392 3746 5393 3753 5394 3746 5395 3754 5396 3746 5397 3755 5398 3746 5399 3756 5400 3746 5401 3757 5402 3746 5403 3745 5405 3763 5406 3764 5407 3765 5409 3767 5410 3768 5413 3771 5414 3772 5415 3773 5417 3775 5418 3776 5419 3777 5420 3778 5423 3781 5424 3778 5426 3787 5427 3788 5428 3789 5431 3792 5432 3793 5434 3794 5435 3795 5436 3796 5437 3795 5439 3802 5440 3803 5441 3804 5444 3807 5447 3808 5448 3809 5450 3811 5451 3812 5454 3815 5455 3816 5456 3817 5457 3818 5459 3820 5460 3821 5463 3824 5464 3825 5465 3824 5467 3832 5468 3833 5469 3834 5472 3837 5473 3834 5475 3843 5476 3844 5477 3843 5479 3850 5480 3851 5481 3852 5483 3853 5484 3852 5486 3858 5487 3859 5490 3860 5493 3863 5494 3864 5497 3867 5498 3868 5501 3871 5502 3868 5504 3876 5505 3877 5506 3876 5508 4241 5509 4242 5510 4243 5511 0", {"units.rivet", 0, "airframes.rivet", 56, "airports.rivet", 352, "look.rivet", 474, "craft.rivet", 495, "flight.rivet", 699, "rivet/note.rivet", 1042, "jobs.rivet", 1056, "watch.rivet", 1134, "pilot.rivet", 1449, "weather.rivet", 1501, "flights.rivet", 1572, "cockpit.rivet", 1956, "envelope.rivet", 2276, "map.rivet", 2599, "rivet/time.rivet", 2929, "rings.rivet", 2961, "rivet/language.rivet", 3113, "rivet/text.rivet", 3740, "screen.rivet", 3883, "main.rivet", 4236}, debug.info(1, "l") - 17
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

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
			row = row[1]
		end

		row[1] = first
		rivet_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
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
		local remote = rivet_said[n]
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

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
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

local rivet_zone_players = game:GetService("Players")
local rivet_zones = {}
local rivet_zone_beat = nil
local rivet_zone_time = 0
local rivet_zone_last = {}
local rivet_zone_spare = {}

local function rivet_body(player: any): (CFrame?, vector, number, BasePart?)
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

local function rivet_overlaps(a: CFrame, ha: vector, b: CFrame, hb: vector): boolean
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

local function rivet_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector): boolean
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

local function rivet_inside(part: BasePart): { Player }
	local out = {}

	if not part:IsDescendantOf(workspace) then
		return out
	end

	local pcf = part.CFrame
	local phalf: vector = part.Size / 2
	local pat, preach = pcf.Position, vector.magnitude(phalf)

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach = rivet_body(player)

		if cf ~= nil and vector.magnitude(pat - cf.Position) <= reach + preach and rivet_overlaps(pcf, phalf, cf, half) then
			table.insert(out, player)
		end
	end

	return out
end

local function rivet_zone_step(dt: number)
	rivet_zone_time += dt
	local time = rivet_zone_time
	local last = rivet_zone_last
	local seen = rivet_zone_spare
	local bodies = {}

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach, root = rivet_body(player)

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

	rivet_zone_last = seen
	rivet_zone_spare = last
	table.clear(last)

	for part, zone in rivet_zones do
		local now = {}
		local crossed = nil

		if part:IsDescendantOf(workspace) then
			local pcf = part.CFrame
			local phalf: vector = part.Size / 2
			local pat, preach = pcf.Position, vector.magnitude(phalf)

			for _, b in bodies do
				local cf, d = b[2], b[5]

				if vector.magnitude(pat - cf.Position) <= b[4] + preach and rivet_overlaps(pcf, phalf, cf, b[3]) then
					now[b[1]] = true
				elseif d ~= nil and vector.magnitude(pat - cf.Position + d / 2) <= b[4] + preach + vector.magnitude(d) / 2 and rivet_sweeps(pcf, phalf, cf, b[3], d) then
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
							local stay = rivet_life(part)
							task.spawn(h.f, player, stay)
							rivet_life_end(stay)
						end
					end
				end

				for player, stay in h.inside do
					if not now[player] then
						h.inside[player] = nil
						rivet_life_end(stay)
					end
				end

				for _, b in bodies do
					local player = b[1]

					if now[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
						local stay = rivet_life(part)
						h.inside[player] = stay
						task.spawn(h.f, player, stay)
					end
				end
			end
		end
	end
end

local function rivet_zone_drop(part: BasePart, h: any)
	local zone = rivet_zones[part]

	if not h.live then
		return
	end

	h.live = false

	for player, stay in h.inside do
		h.inside[player] = nil
		rivet_life_end(stay)
	end

	if zone ~= nil then
		local i = table.find(zone.heard, h)

		if i ~= nil then
			table.remove(zone.heard, i)
		end

		if #zone.heard == 0 then
			rivet_zones[part] = nil
			zone.gone:Disconnect()

			if next(rivet_zones) == nil and rivet_zone_beat ~= nil then
				rivet_zone_beat:Disconnect()
				rivet_zone_beat = nil
				table.clear(rivet_zone_last)
			end
		end
	end
end

local function rivet_entered(part: BasePart): any
	return {
		Connect = function(_, f)
			local h = { f = f, inside = {}, live = true }
			local zone = rivet_zones[part]

			if zone == nil then
				zone = { heard = {} }

				zone.gone = part.Destroying:Connect(function()
					for _, x in table.clone(zone.heard) do
						rivet_zone_drop(part, x)
					end
				end)

				rivet_zones[part] = zone
			end

			table.insert(zone.heard, h)

			if rivet_zone_beat == nil then
				rivet_zone_beat = game:GetService("RunService").Heartbeat:Connect(rivet_zone_step)
			end

			return {
				Disconnect = function()
					rivet_zone_drop(part, h)
				end,
			}
		end,
	}
end

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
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
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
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

local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false

local function rivet_sync_copy(v: any): any
	if type(v) ~= "table" then
		return v
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end

	return out
end

local function rivet_sync_send()
	rivet_sync_going = false

	for s in rivet_sync_due do
		local v = s.get()

		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end

	table.clear(rivet_sync_due)
end

local function rivet_synced(i: number)
	local s = rivet_syncs[i]

	if s == nil then
		return
	end

	rivet_sync_due[s] = true

	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end

local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()) }
	local first = rivet_sync_copy(s.sent)

	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)

	return s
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
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- Logbook.flown
	rivet_set(), -- Logbook.landings
	rivet_set(), -- Logbook.money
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

local rivet_names_Plane = {"Trainer", "Airliner", "Jet"}

local function rivet_Craft_pilot(i: Instance): any
	local v = i:GetAttribute("pilot")

	if typeof(v) == "InstanceHandle" then
		v = v:Get()

		if v ~= nil and v.Parent ~= nil and v:IsA("Player") then
			return v
		end
	end

	return nil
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

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Shell__Body = {"Part", "Hold", "VectorForce"}
local rivet_kids_Shell = {"Model", "Body", rivet_kids_Shell__Body, "Seat", "Seat"}

local function rivet_is_Shell(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Body")

	if rivet_as_kids(c1, rivet_kids_Shell__Body) == nil then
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
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_fly = Instance.new("RemoteEvent")
remote_fly.Name = "fly"
remote_fly.Parent = rivet_remotes
local remote_park = Instance.new("RemoteEvent")
remote_park.Name = "park"
remote_park.Parent = rivet_remotes
local remote_crashed = Instance.new("RemoteEvent")
remote_crashed.Name = "crashed"
remote_crashed.Parent = rivet_remotes
local remote_jobs_here = Instance.new("RemoteEvent")
remote_jobs_here.Name = "jobs_here"
remote_jobs_here.Parent = rivet_remotes
local remote_take_job = Instance.new("RemoteEvent")
remote_take_job.Name = "take_job"
remote_take_job.Parent = rivet_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_start_rings = Instance.new("RemoteEvent")
remote_start_rings.Name = "start_rings"
remote_start_rings.Parent = rivet_remotes
local remote_synced_weather = Instance.new("RemoteEvent")
remote_synced_weather.Name = "synced_weather"
remote_synced_weather.Parent = rivet_remotes
local rivet_reply = Instance.new("RemoteEvent")
rivet_reply.Name = "rivet reply"
rivet_reply.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_answer(player: Player, n: number, ok: boolean?, value: any?)
	if player.Parent ~= nil then
		rivet_reply:FireClient(player, n, ok, value)
	end
end

local function rivet_unanswered(player: Player, n: any)
	if type(n) == "number" then
		rivet_answer(player, n, false)
	end
end

local function rivet_limit(per_second: number): (Player) -> boolean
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

local remote_fly_limit = rivet_limit(1)
local remote_park_limit = rivet_limit(1)
local remote_crashed_limit = rivet_limit(1)
local remote_jobs_here_limit = rivet_limit(2)
local remote_take_job_limit = rivet_limit(2)
local remote_buy_limit = rivet_limit(1)
local remote_start_rings_limit = rivet_limit(1)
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

	function rivet_unpack.fly(b, x)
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

	function rivet_unpack.crashed(b, x)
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

	function rivet_unpack.take_job(b, x)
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

	function rivet_unpack.buy(b, x)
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

	function rivet_pack.synced_weather(a1)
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

local rivet_sending = false
local rivet_changed = {}

-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function rivet_send()
	rivet_sending = false

	for saved in rivet_changed do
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
						local fits, value = rivet_encode(field[2], v)

						if fits and (first or not rivet_same(last[name], value)) then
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

	table.clear(rivet_changed)
end

local function rivet_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end

	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end

	rivet_changed[saved] = true

	if not rivet_sending then
		rivet_sending = true
		task.defer(rivet_send)
	end
end

-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local rivet_mirrors = nil

local function rivet_mirror_remote(name: string): RemoteEvent
	if rivet_mirrors == nil then
		rivet_mirrors = Instance.new("Folder")
		rivet_mirrors.Name = "RivetSaved"
		rivet_mirrors.Parent = game:GetService("ReplicatedStorage")
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = rivet_mirrors
	return remote
end

local function rivet_mirror_kind(kind: any, name: string, fields: { any })
	kind.fields = fields
	kind.saves = kind.of
	kind.changed = {}
	kind.sent = setmetatable({}, { __mode = "k" })
	kind.changed_all = false
	kind.remote = rivet_mirror_remote(name)

	kind.added:Connect(function(_, record)
		rivet_dirty(kind, record)
	end)
end

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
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

local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?, play: any?)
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
			trades = open("RivetTrades")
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

				if meta.rivet_lock ~= session.lock then
					lost = true
					return nil
				end

				lost, left_out = false, 0
				local out = if type(data) == "table" then data else {}

				-- A trade not yet marked in RivetTrades is written as if it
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
						local fits, value = rivet_encode(field[2], v)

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
				out.rivet_receipts = if #session.bought > 0 then table.clone(session.bought) else nil

				out.rivet_trade = if trade ~= nil and trade.marked
					then { id = trade.id, before = trade.before, cleared = trade.cleared }
					else nil

				if last then
					meta.rivet_lock = nil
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
					local held = meta.rivet_lock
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
					meta.rivet_lock = lock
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
		local held = if ok and type(raw) == "table" then raw.rivet_trade else nil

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
			if type(raw) == "table" and type(raw.rivet_receipts) == "table" then
				for _, id in raw.rivet_receipts do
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
						local fits, value = rivet_decode(field[2], v)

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

local rivet_shape_Job = {}
local rivet_shape_Landing = {}

local function _1()
	return workspace:GetServerTimeNow()
end

rivet_shape_Job.fields = {
	{"from", "int", nil},
	{"to", "int", nil},
	{"load", "int", nil},
	{"pay", "int", nil},
	{"plane", {cases = {"Trainer", "Airliner", "Jet"}}, nil},
	{"due", "number", _1},
}

rivet_shape_Landing.fields = {
	{"airport", "string", nil},
	{"runway", "string", nil},
	{"grade", "string", nil},
	{"sink", "number", nil},
	{"off_centre", "number", nil},
	{"down", "number", nil},
	{"bounces", "int", nil},
	{"on_runway", "bool", nil},
}

local Logbook = rivet_saved("Logbook", function()
	return {money = 300, flown = 0, landings = 0, best_grade = "-", jobs = 0, owned = {[0] = true}, best_rings = 0}
end, {
	{"money", "int", nil},
	{"flown", "number", nil},
	{"landings", "int", nil},
	{"best_grade", "string", nil},
	{"jobs", "int", nil},
	{"owned", {key = {cases = {"Trainer", "Airliner", "Jet"}}, set = true}, nil},
	{"best_rings", "number", nil},
}, rivet_dirty)

Logbook.remote = rivet_mirror_remote("Logbook")
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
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
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Pilot = rivet_per_player(function()
	return {sortie = nil, job = nil, landing = nil, ring_next = 0, ring_started = workspace:GetServerTimeNow()}
end, { "sortie", "job", "landing", "ring_next", "ring_started" })

rivet_mirror_kind(Pilot, "Pilot", {
	{"job", {maybe = rivet_shape_Job}, nil},
	{"landing", {maybe = rivet_shape_Landing}, nil},
	{"ring_next", "int", nil},
	{"ring_started", "number", nil},
})

rivet_per_player_start()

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

@native function rivet_top.Plane_seats(self: number)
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
		return rivet_top.trainer()
	elseif self == 1 then
		return rivet_top.airliner()
	else
		return rivet_top.jet()
	end
end

function rivet_top.Airframe_mass(self: {any}, fuel: number)
	return self.empty + fuel
end

function rivet_top.Airframe_spring(self: {any})
	local self_legs: {any} = self.legs
	local share: number = rivet_top.Airframe_mass(self, self.fuel) / #self_legs
	local travel: number = (self_legs[1] or rivet_past_end(self_legs, 1)).travel
	local stiff: number = share * 9.81 / (travel * self.sag)
	return stiff, 1.5 * math.sqrt(stiff * share)
end

function rivet_top.Airframe_aspect(self: {any})
	local self_span: number = self.span
	return self_span * self_span / self.wing
end

function rivet_top.trainer()
	return {plane = 0, empty = 920, fuel = 80, wing = 16.2, span = 11, chord = 1.5, inertia = Vector3.new(1825, 2667, 1285), lift_zero = 0.3, lift_slope = 4.6, stall_angle = 0.26, flap_lift = 0.7, oswald = 0.6, drag_zero = 0.032, flap_drag = 0.05, gear_drag = 0, thrust = 2300, propeller = true, prop_speed = 90, burn = 0.06, spool = 1.5, wash = 14, pitch_zero = 0.04, pitch_stability = 0.9, pitch_damping = 12, elevator = 0.3, trim_power = 0.06, roll_damping = 0.47, aileron = 0.05, dihedral = 0.09, yaw_stability = 0.065, yaw_damping = 0.1, rudder = 0.025, side_force = 0.31, steering = 0.4, legs = {{at = Vector3.new(0, -1.5, -1.6), travel = 0.25, steers = true, brakes = false}, {at = Vector3.new(-1.2, -1.5, 0.3), travel = 0.25, steers = false, brakes = true}, {at = Vector3.new(1.2, -1.5, 0.3), travel = 0.25, steers = false, brakes = true}}, hard_points = {Vector3.new(0, -0.2, -3.6), Vector3.new(0, 0.2, 4.6), Vector3.new(-5.4, 0.5, 0.2), Vector3.new(5.4, 0.5, 0.2), Vector3.new(0, 1.4, 0)}, limit_speed = 84, limit_load = 4.4, limit_sink = 3.6, rotate = 55, approach = 65, cruise = 110, afterburner = 1, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

function rivet_top.airliner()
	return {plane = 1, empty = 52000, fuel = 13000, wing = 122.6, span = 34, chord = 4.2, inertia = Vector3.new(4600000, 6300000, 2000000), lift_zero = 0.25, lift_slope = 5.5, stall_angle = 0.24, flap_lift = 1.2, oswald = 0.8, drag_zero = 0.022, flap_drag = 0.06, gear_drag = 0.015, thrust = 230000, propeller = false, burn = 2.2, spool = 5, pitch_zero = 0.03, pitch_stability = 1.1, pitch_damping = 20, elevator = 0.3, trim_power = 0.06, roll_damping = 0.5, aileron = 0.04, dihedral = 0.1, yaw_stability = 0.1, yaw_damping = 0.15, rudder = 0.03, side_force = 0.6, steering = 0.35, legs = {{at = Vector3.new(0, -3.6, -12.5), travel = 0.45, steers = true, brakes = false}, {at = Vector3.new(-3.8, -3.6, 1.2), travel = 0.45, steers = false, brakes = true}, {at = Vector3.new(3.8, -3.6, 1.2), travel = 0.45, steers = false, brakes = true}}, hard_points = {Vector3.new(0, -1.6, -18.5), Vector3.new(0, -0.5, 18), Vector3.new(-17, 0.8, 3), Vector3.new(17, 0.8, 3), Vector3.new(0, 6, 16)}, limit_speed = 180, limit_load = 2.5, limit_sink = 3, rotate = 140, approach = 140, cruise = 300, prop_speed = 0, afterburner = 1, wash = 0, sag = 0.4, rolling = 0.02, braking = 0.6, grip = 0.8, flap_time = 6, gear_time = 5}
end

function rivet_top.jet()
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

function rivet_top.Airport_runway(self: {any})
	local self_centre: vector = self.centre
	return CFrame.lookAt(self_centre, self_centre + Airport_along(self, 1))
end

local function Airport_threshold(self: {any}, way: number)
	return self.centre - Airport_along(self, way) * studs(self.length / 2 - 30)
end

@native local function Airport_number(self: {any}, way: number)
	local facing: number = (self.heading + (if way == 1 then 0 else 180)) % 360
	local _2 = math.round(facing / 10)
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	local n: number = _2
	local shown: number = if n == 0 then 36 else n
	return if shown < 10 then `0{shown}` else `{shown}`
end

function rivet_top.Airport_place_of(self: {any}, at: vector, way: number)
	local from: vector = at - Airport_threshold(self, way)
	return metres(vector.dot(from, Airport_along(self, way))), metres(vector.dot(from, Airport_across(self)))
end

function rivet_top.Airport_on_runway(self: {any}, at: vector)
	local down: number, off: number = rivet_top.Airport_place_of(self, at, 1)
	return down > -40 and down < self.length + 10 and math.abs(off) < self.width / 2 + 3
end

@native function rivet_top.Airport_spots(self: {any})
	local side: vector = Airport_across(self)
	local out: {any} = {}
	local self_centre_: vector = self.centre

	for i = 1, 6 do
		local at: vector = self_centre_ + side * studs(130) + Airport_along(self, 1) * studs((i - 3.5) * 60)
		table.insert(out, CFrame.lookAt(at, at - side))
	end

	return out
end

@native function rivet_top.Airport_distance(self: {any}, other: {any})
	return metres(vector.magnitude(other.centre - self.centre))
end

local function airports()
	return {{name = "Gull Bay", code = "GUL", centre = Vector3.new(0, 12, 0), heading = 90, length = 2400, width = 45}, {name = "Pine Ridge", code = "PNR", centre = Vector3.new(11000, 40, -7000), heading = 10, length = 1900, width = 45}, {name = "Coral Key", code = "CRK", centre = Vector3.new(-10000, 8, -9000), heading = 220, length = 1400, width = 45}}
end

local function runway_in_use(airport: {any}, wind: vector)
	return if vector.dot(Airport_along(airport, 1), wind) <= 0 then 1 else -1
end

@native local function nearest(at: vector)
	local all: {any} = airports()
	local best: number = 1

	for i: number, airport: {any} in all do
		if vector.magnitude(airport.centre - at) < vector.magnitude((all[best] or rivet_past_end(all, best)).centre - at) then
			best = i
		end
	end

	return best, metres(vector.magnitude((all[best] or rivet_past_end(all, best)).centre - at))
end

rivet_top.SEA = Color3.fromRGB(38, 104, 150)
rivet_top.SAND = Color3.fromRGB(222, 204, 160)
rivet_top.GRASS = Color3.fromRGB(96, 140, 70)
rivet_top.ROCK = Color3.fromRGB(120, 116, 104)
local ASPHALT: Color3 = Color3.fromRGB(52, 54, 58)
local PAINT: Color3 = Color3.fromRGB(236, 236, 230)
local LAMP: Color3 = Color3.fromRGB(255, 214, 120)
rivet_top.CONCRETE = Color3.fromRGB(150, 150, 146)
local GLASS: Color3 = Color3.fromRGB(150, 200, 230)
rivet_top.LEAF = Color3.fromRGB(56, 104, 56)
rivet_top.BARK = Color3.fromRGB(100, 74, 52)
local GATE: Color3 = Color3.fromRGB(255, 120, 40)
rivet_top.PANEL = Color3.fromRGB(16, 22, 30)
local INK: Color3 = Color3.fromRGB(230, 236, 240)
local DIM: Color3 = Color3.fromRGB(140, 150, 160)
rivet_top.GOOD = Color3.fromRGB(110, 220, 130)
local WARN: Color3 = Color3.fromRGB(255, 180, 60)
local ALARM: Color3 = Color3.fromRGB(255, 80, 70)
rivet_top.SKY = Color3.fromRGB(70, 140, 210)
rivet_top.EARTH = Color3.fromRGB(140, 100, 60)

function rivet_top.livery(plane: number)
	if plane == 0 then
		return Color3.fromRGB(200, 60, 50)
	elseif plane == 1 then
		return Color3.fromRGB(40, 90, 170)
	else
		return Color3.fromRGB(110, 120, 130)
	end
end

function rivet_top.pieces(plane: number)
	local stripe: Color3 = rivet_top.livery(plane)

	if plane == 0 then
		return {{name = "Fuselage", size = Vector3.new(1.3, 1.5, 6.4), at = Vector3.new(0, 0, 0), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Cowling", size = Vector3.new(1.2, 1.2, 1.3), at = Vector3.new(0, -0.1, -3.7), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Propeller", size = Vector3.new(0.12, 2, 0.12), at = Vector3.new(0, -0.1, -4.45), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Cabin", size = Vector3.new(1.25, 0.8, 1.8), at = Vector3.new(0, 0.9, -1), color = GLASS, material = Enum.Material.Glass, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Tailboom", size = Vector3.new(0.7, 0.8, 2.6), at = Vector3.new(0, 0.25, 4.3), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wing", size = Vector3.new(11, 0.18, 1.5), at = Vector3.new(0, 1.35, -0.6), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wingtips", size = Vector3.new(11.1, 0.2, 0.4), at = Vector3.new(0, 1.36, -1.2), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Stabiliser", size = Vector3.new(3.4, 0.12, 1), at = Vector3.new(0, 0.3, 5.2), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Fin", size = Vector3.new(0.12, 1.5, 1.1), at = Vector3.new(0, 1.2, 5.3), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Strut", size = Vector3.new(0.1, 1.4, 0.1), at = Vector3.new(-1.2, -0.8, 0.3), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Strut", size = Vector3.new(0.1, 1.4, 0.1), at = Vector3.new(1.2, -0.8, 0.3), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Strut", size = Vector3.new(0.1, 1.2, 0.1), at = Vector3.new(0, -0.9, -1.6), color = ASPHALT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.25, 0.6, 0.6), at = Vector3.new(-1.2, -1.2, 0.3), color = ASPHALT, shape = Enum.PartType.Cylinder, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.25, 0.6, 0.6), at = Vector3.new(1.2, -1.2, 0.3), color = ASPHALT, shape = Enum.PartType.Cylinder, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.25, 0.6, 0.6), at = Vector3.new(0, -1.2, -1.6), color = ASPHALT, shape = Enum.PartType.Cylinder, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}}
	elseif plane == 1 then
		return {{name = "Fuselage", size = Vector3.new(4, 4, 30), at = Vector3.new(0, 0, 0), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Nose", size = Vector3.new(3.9, 3.9, 3.9), at = Vector3.new(0, -0.1, -15.2), shape = Enum.PartType.Ball, color = PAINT, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Windows", size = Vector3.new(2.6, 0.6, 1), at = Vector3.new(0, 0.9, -16.3), color = GLASS, material = Enum.Material.Glass, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Cheatline", size = Vector3.new(4.05, 0.5, 30), at = Vector3.new(0, 0.4, 0), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Tailcone", size = Vector3.new(2.6, 2.6, 6), at = Vector3.new(0, 0.6, 17.5), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wing", size = Vector3.new(34, 0.5, 4.2), at = Vector3.new(0, -1.4, 1), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Engine", size = Vector3.new(3.6, 1.9, 1.9), at = Vector3.new(-5.8, -2.6, -0.5), color = stripe, shape = Enum.PartType.Cylinder, turn = Vector3.new(0, 90, 0), material = Enum.Material.SmoothPlastic}, {name = "Engine", size = Vector3.new(3.6, 1.9, 1.9), at = Vector3.new(5.8, -2.6, -0.5), color = stripe, shape = Enum.PartType.Cylinder, turn = Vector3.new(0, 90, 0), material = Enum.Material.SmoothPlastic}, {name = "Stabiliser", size = Vector3.new(12, 0.3, 3), at = Vector3.new(0, 1, 17), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Fin", size = Vector3.new(0.4, 6, 4), at = Vector3.new(0, 4.5, 17), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(1.1, 1.1, 1.1), at = Vector3.new(-3.8, -3.1, 1.2), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(1.1, 1.1, 1.1), at = Vector3.new(3.8, -3.1, 1.2), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.9, 0.9, 0.9), at = Vector3.new(0, -3.2, -12.5), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}}
	else
		return {{name = "Fuselage", size = Vector3.new(1.4, 1.6, 11), at = Vector3.new(0, 0, 0), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Nose", size = Vector3.new(1, 1, 3), at = Vector3.new(0, -0.1, -7), shape = Enum.PartType.Ball, color = PAINT, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Canopy", size = Vector3.new(0.9, 0.7, 2.2), at = Vector3.new(0, 1, -3.4), color = GLASS, material = Enum.Material.Glass, shape = Enum.PartType.Ball, turn = Vector3.new(0, 0, 0)}, {name = "Wing", size = Vector3.new(9.4, 0.2, 3.6), at = Vector3.new(0, -0.2, 1.4), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Wingtips", size = Vector3.new(9.5, 0.25, 0.6), at = Vector3.new(0, -0.2, 2.6), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Stabiliser", size = Vector3.new(5.6, 0.15, 1.8), at = Vector3.new(0, -0.1, 5.4), color = PAINT, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Fin", size = Vector3.new(0.15, 2.8, 2.4), at = Vector3.new(0, 1.9, 5), color = stripe, material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Block, turn = Vector3.new(0, 0, 0)}, {name = "Nozzle", size = Vector3.new(1.2, 1.2, 1.2), at = Vector3.new(0, 0, 6), color = ASPHALT, shape = Enum.PartType.Cylinder, turn = Vector3.new(0, 90, 0), material = Enum.Material.SmoothPlastic}, {name = "Wheel", size = Vector3.new(0.6, 0.6, 0.6), at = Vector3.new(-1.2, -1.7, 0.6), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.6, 0.6, 0.6), at = Vector3.new(1.2, -1.7, 0.6), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}, {name = "Wheel", size = Vector3.new(0.5, 0.5, 0.5), at = Vector3.new(0, -1.75, -4.5), color = ASPHALT, shape = Enum.PartType.Ball, material = Enum.Material.SmoothPlastic, turn = Vector3.new(0, 0, 0)}}
	end
end

function rivet_top.seat_of(plane: number)
	if plane == 0 then
		return Vector3.new(0, -0.4, -1)
	elseif plane == 1 then
		return Vector3.new(-0.8, 0.2, -14.5)
	else
		return Vector3.new(0, 0.2, -3.4)
	end
end

function rivet_top.studs_of(metres_: vector)
	return Vector3.new(studs(metres_.X), studs(metres_.Y), studs(metres_.Z))
end

function rivet_top.build_craft(plane: number, at: CFrame, pilot, parent)
	local frame: {any} = Plane_frame(plane)
	local leg: {any} = frame.legs[2] or rivet_past_end(frame.legs, 2)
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
	local hold_at = Instance.new("Attachment")
	hold_at.Name = "Centre"
	hold_at.Parent = body

	do
		local _3 = Instance.new("VectorForce")
		_3.Name = "Hold"
		_3.Attachment0 = hold_at
		_3.RelativeTo = Enum.ActuatorRelativeTo.World
		_3.ApplyAtCenterOfMass = true
		_3.Parent = body
	end

	body.Parent = model
	model.PrimaryPart = body

	do
		for _, piece: {any} in rivet_top.pieces(plane) do
			local turn: vector = piece.turn
			local part = Instance.new("Part")
			part.Name = piece.name
			part.Size = rivet_top.studs_of(piece.size)
			part.Shape = piece.shape
			part.CFrame = root_at * CFrame.new(rivet_top.studs_of(piece.at)) * CFrame.Angles(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z))
			part.Color = piece.color
			part.Material = piece.material
			part.CanCollide = false
			part.CanTouch = false
			part.Massless = true
			part.EnableFluidForces = false
			part.Parent = model

			do
				local _4 = Instance.new("WeldConstraint")
				_4.Part0 = body
				_4.Part1 = part
				_4.Parent = model
			end
		end
	end

	local seat = Instance.new("Seat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 0.4, 2)
	seat.CFrame = root_at * CFrame.new(rivet_top.studs_of(rivet_top.seat_of(plane)))
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false
	seat.Massless = true
	seat.Parent = model

	do
		local _5 = Instance.new("WeldConstraint")
		_5.Part0 = body
		_5.Part1 = seat
		_5.Parent = model
	end

	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 160, 0, 26)
	billboardgui.StudsOffset = Vector3.new(0, studs(frame.span / 6) + 4, 0)
	billboardgui.MaxDistance = 1500
	billboardgui.Adornee = body

	do
		do
			local _6 = Instance.new("TextLabel")
			_6.Text = pilot.DisplayName
			_6.Size = UDim2.new(1, 0, 1, 0)
			_6.BackgroundTransparency = 1
			_6.TextColor3 = PAINT
			_6.TextStrokeTransparency = 0.3
			_6.TextScaled = true
			_6.Font = Enum.Font.GothamBold
			_6.Parent = billboardgui
		end
	end

	billboardgui.Parent = model
	model.Parent = parent
	return rivet_tag(model, "Craft", "plane", rivet_names_Plane[plane + 1], "pilot", pilot)
end

function rivet_top.hold_up(shell)
	local shell_Body = rivet_child_sure(shell, "Body")
	rivet_child_sure(shell_Body, "Hold").Force = Vector3.new(0, shell_Body.AssemblyMass * workspace.Gravity, 0)
end

function rivet_top.wreckage(at: vector, frame: {any})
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
			local _7 = Instance.new("Smoke")
			_7.Size = 20
			_7.RiseVelocity = 20
			_7.Color = ASPHALT
			_7.Parent = fire
		end
	end

	fire.Parent = workspace

	task.delay(6, rivet_thread("`after` at craft.rivet:201", function()
		fire:Destroy()
	end, true))
end

function rivet_top.parked(frame: {any}, at: CFrame)
	return {frame = frame, at = at, fuel = frame.fuel, speed = Vector3.new(0, 0, 0), spin = Vector3.new(0, 0, 0), running = true, thrust = 0, gear = 1, flaps = 0, clock = 0, alpha = 0, airspeed = 0, load = 1, height = 1000, wheels = 0, stalling = false, overspeed = false, afterburner = false, touchdown = nil, wreck = nil}
end

@native local function fly(flight: {any}, controls: {any}, wind: vector, ground, dt: number)
	if flight.wreck ~= nil then
		return
	end

	flight.clock = math.min(flight.clock + dt, 0.1)
	rivet_top.feel_height(flight, ground)

	while flight.clock >= 0.004166666666666667 do
		flight.clock -= 0.004166666666666667
		rivet_top.step(flight, controls, wind, ground)
	end

	rivet_top.check_hard_points(flight, ground)
end

function rivet_top.feel_height(flight: {any}, ground)
	local from: vector = flight.at.Position
	local reach: number = studs(300)
	local touch: {any}? = ground(from, Vector3.new(0, -reach, 0))

	if touch ~= nil then
		flight.height = (from.Y - touch.at.Y) * 0.5
	else
		flight.height = 300
	end
end

function rivet_top.lift_of(frame: {any}, alpha: number, flaps: number)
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

@native function rivet_top.to_body(cf: CFrame, v: vector)
	return Vector3.new(vector.dot(v, cf.RightVector), vector.dot(v, cf.UpVector), -vector.dot(v, cf.LookVector))
end

@native function rivet_top.point_of(cf: CFrame, metres_: vector)
	return cf.Position + to_world(cf, metres_ / 0.5)
end

function rivet_top.toward(value: number, goal: number, most: number)
	return if value < goal then math.min(value + most, goal) else math.max(value - most, goal)
end

@native function rivet_top.step(flight: {any}, controls: {any}, wind: vector, ground)
	local frame: {any} = flight.frame
	local cf: CFrame = flight.at
	local right: vector = cf.RightVector
	local up: vector = cf.UpVector
	local ahead: vector = cf.LookVector
	local flight_fuel: number = flight.fuel
	local mass: number = rivet_top.Airframe_mass(frame, flight_fuel)
	local flight_gear: number = rivet_top.toward(flight.gear, if controls.gear_down then 1 else 0, 0.004166666666666667 / frame.gear_time)
	flight.gear = flight_gear
	local flight_flaps: number = rivet_top.toward(flight.flaps, math.clamp(controls.flaps, 0, 1), 0.004166666666666667 / frame.flap_time)
	flight.flaps = flight_flaps
	local wanted: number = if flight.running and flight_fuel > 0 then math.clamp(controls.throttle, 0, 1) else 0
	local flight_thrust: number = rivet_top.toward(flight.thrust, wanted, 0.004166666666666667 / frame.spool)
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
	local lift: number, past: number = rivet_top.lift_of(frame, alpha, flight_flaps)
	flight.stalling = past > 0.25 and v > 5
	local induced: number = lift * lift / (math.pi * rivet_top.Airframe_aspect(frame) * frame.oswald) * (0.4 + 0.6 * ground_effect)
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
	local wheel_force: vector, wheel_torque: vector = rivet_top.wheels(flight, controls, ground)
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

@native function rivet_top.wheels(flight: {any}, controls: {any}, ground)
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
	local stiff: number, damp: number = rivet_top.Airframe_spring(frame)

	for _, leg: {any} in frame.legs do
		local bottom: vector = rivet_top.point_of(cf, leg.at)
		local leg_travel: number = leg.travel
		local from: vector = bottom + up * studs(leg_travel + 0.5)
		local touch: {any} = ground(from, up * -studs(leg_travel + 0.5))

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
		torque = torque + rivet_top.to_body(cf, vector.cross(arm, push))
	end

	if touching > 0 and flight.wheels == 0 and flight.touchdown == nil then
		local flight_speed__: vector = flight.speed
		flight.touchdown = {sink = -flight_speed__.Y, speed = vector.magnitude(Vector3.new(flight_speed__.X, 0, flight_speed__.Z)), at = cf.Position}
	end

	flight.wheels = touching
	return force, torque
end

@native function rivet_top.check_hard_points(flight: {any}, ground)
	if flight.height > 40 or flight.wreck ~= nil then
		return
	end

	local cf: CFrame = flight.at
	local gear_up: boolean = flight.gear < 0.99

	for _, point: vector in flight.frame.hard_points do
		local tip: vector = rivet_top.point_of(cf, point)
		local cf_Position: vector = cf.Position
		local touch: {any}? = ground(cf_Position, tip - cf_Position)

		if touch ~= nil then
			flight.wreck = if touch.water then 1 else 0
			return
		end
	end

	if gear_up then
		local belly: vector = rivet_top.point_of(cf, (flight.frame.legs[2] or rivet_past_end(flight.frame.legs, 2)).at)
		local cf_Position_: vector = cf.Position

		if ground(cf_Position_, belly - cf_Position_) ~= nil then
			flight.wreck = 0
		end
	end
end

@native function rivet_top.rate(plane: number, load: number)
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
	local here: {any} = all[at] or rivet_past_end(all, at)
	local out: {any} = {}

	for i: number, there: {any} in all do
		if i == at then
			continue
		end

		local _8 = math.round(rivet_top.Plane_seats(plane) * (0.5 + roll * 0.5))
		if _8 * 0 ~= 0 then rivet_whole("math.round") end
		local load: number = math.max(1, _8)
		local km: number = rivet_top.Airport_distance(here, there) / 1000
		local _9 = out
		local _10 = math.round(km * rivet_top.rate(plane, load))
		if _10 * 0 ~= 0 then rivet_whole("math.round") end
		table.insert(_9, {from = at, to = i, load = load, pay = _10, plane = plane, due = workspace:GetServerTimeNow()})
	end

	return out
end

function rivet_top.allowed(job: {any})
	local all: {any} = airports()
	local metres_: number = rivet_top.Airport_distance(all[job.from] or rivet_past_end(all, job.from), all[job.to] or rivet_past_end(all, job.to))
	return metres_ / mps_of(Plane_frame(job.plane).cruise) * 1.5 + 180
end

local function payout(job: {any}, grade_pays_: number, late: boolean)
	local paid: number = job.pay * grade_pays_
	return math.round(if late then paid * 0.7 else paid)
end

function rivet_top.fastest(frame: {any}, wind: number)
	return frame.limit_speed * 1.25 + wind + 15
end

@native local function observe(watch: {any}, frame: {any}, sample_: {any}, wind: number)
	local most: number = rivet_top.fastest(frame, wind)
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
	local _11 = watch.phase
	local _12 = _11[1]

	if _12 == "Parked" then
		if speed > 1 then
			watch.phase = {"Taxiing", sample_.at}
		end
	elseif _12 == "Taxiing" then
		local from = _11[2]

		if aloft_ then
			watch.phase = {"Flying", sample_.now, sample_.at, sinking}
			return {"TookOff", from}
		end

		if speed < 1 then
			watch.phase = Phase_Parked
			return {"Stopped", sample_.at}
		end
	elseif _12 == "Flying" then
		local since, took_off, sink = _11[2], _11[3], _11[4]

		if aloft_ then
			watch.phase = {"Flying", since, took_off, sinking}
		else
			watch.phase = {"Landing", sample_, math.max(sink, sinking), 0}
		end
	elseif _12 == "Landing" then
		local down, sink, bounces = _11[2], _11[3], _11[4]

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
	local down: number, off: number = rivet_top.Airport_place_of(airport, touched_at, way)
	local fpm: number = feet_per_minute(sink)
	local landed_on: boolean = rivet_top.Airport_on_runway(airport, touched_at)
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

	return {airport = airport.name, runway = Airport_number(airport, way), grade = rivet_top.grade_of(score), sink = fpm, off_centre = off, down = down, bounces = bounces, on_runway = landed_on}
end

function rivet_top.grade_of(score: number)
	return if score >= 90 then "A" else if score >= 75 then "B" else if score >= 60 then "C" else if score >= 45 then "D" else "F"
end

function rivet_top.grade_pays(grade: string)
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

function rivet_top.Logbook_hours(self: {any})
	local _13 = math.round(self.flown / 360)
	if _13 * 0 ~= 0 then rivet_whole("math.round") end
	return _13 / 10
end

Logbook.loaded:Connect(rivet_thread("`on` at pilot.rivet:6", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _14 = Instance.new("Folder")
		_14.Name = "leaderstats"
		_14.Parent = rivet_player
		rivet_board = _14
	end

	do
		local _15 = Instance.new("IntValue")
		_15.Name = "Money"

		local function _16()
			_15.Value = rivet_it.money
		end

		rivet_follow(_15, _16, rivet_shows[12])
		_15.Parent = rivet_board
	end

	do
		local _17 = Instance.new("IntValue")
		_17.Name = "Landings"

		local function _18()
			_17.Value = rivet_it.landings
		end

		rivet_follow(_17, _18, rivet_shows[11])
		_17.Parent = rivet_board
	end

	do
		local _19 = Instance.new("NumberValue")
		_19.Name = "Hours"

		local function _20()
			_19.Value = rivet_top.Logbook_hours(rivet_it)
		end

		rivet_follow(_19, _20, rivet_shows[10])
		_19.Parent = rivet_board
	end
end, true))

local function better(a: string, b: string)
	return if a == "-" then b else if b == "-" then a else if a < b then a else b
end

local weather: {any} = {wind = Vector3.new(-5, 0, 1), gusts = 1.5, seed = 0.5}
rivet_syncs[1] = rivet_sync(function() return weather end, function(v) remote_synced_weather:FireAllClients(rivet_pack.synced_weather(v)) end, function(p, v) remote_synced_weather:FireClient(p, rivet_pack.synced_weather(v)) end)

@native local function wind_at(air: {any}, at: vector, now: number)
	local height: number = math.max(metres(at.Y), 0)
	local grows: number = 1 + math.min(height, 1500) / 1500
	local air_seed: number = air.seed
	local gust: vector = Vector3.new(math.noise(now * 0.35, air_seed, 0.5), math.noise(now * 0.5, air_seed, 3.5) * 0.3, math.noise(now * 0.35, air_seed, 7.5))
	return air.wind * grows + gust * air.gusts * 2
end

local function wind_from(air: {any})
	local from: vector = -air.wind
	local _21 = math.round(math.deg(math.atan2(from.X, -from.Z)) + 360) % 360
	if _21 * 0 ~= 0 then rivet_whole("math.round") end
	return _21
end

function rivet_top.change(turn: number, strength: number)
	local angle: number = turn * 2 * math.pi
	local speed: number = 2 + strength * 10
	return {wind = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * speed, gusts = 0.5 + strength * 3, seed = turn * 97.3}
end

Lighting.ClockTime = 9

task.spawn(rivet_every(240, rivet_thread("`every` at weather.rivet:46", function()
	weather = rivet_top.change(math.random(), math.random())
	rivet_synced(1)
end, true)))

task.spawn(rivet_every(1, rivet_thread("`every` at weather.rivet:51", function()
	Lighting.ClockTime = (Lighting.ClockTime + 0.008333333333333333) % 24
end, true)))

rivet_top.hangar = Instance.new("Folder")
rivet_top.hangar.Name = "Aircraft"
rivet_top.hangar.Parent = workspace

function rivet_top.repair_cost(plane: number)
	return 100 + Plane_price(plane) // 10
end

@native function rivet_top.free_spot(airport: {any})
	for _, spot: CFrame in rivet_top.Airport_spots(airport) do
		local taken: boolean = false

		for _, craft in rivet_tagged("Craft", "Model") do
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

local function fly_(player, rivet_b)
	if not remote_fly_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local at
	at, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if at == nil then
		return
	end

	if rivet_at + 1 > rivet_len then
		return
	end

	local plane = buffer.readu8(rivet_b, rivet_at)

	if plane > 2 then
		return
	end

	if rivet_at + 1 ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	local all: {any} = airports()
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	if at < 1 or at > #all then
		return
	end

	if not (book.owned[plane] ~= nil) then
		remote_tell:FireClient(player, `You don't own the {rivet_rich(Plane_title(plane))} yet.`)
		return
	end

	put_away(pilot)
	local airport: {any} = all[at] or rivet_past_end(all, at)
	local spot: CFrame = rivet_top.free_spot(airport) or CFrame.new(0, 0, 0)

	if vector.magnitude(spot.Position) == 0 then
		remote_tell:FireClient(player, `Every spot at {rivet_rich(airport.name)} is taken.`)
		return
	end

	local craft = rivet_top.build_craft(plane, spot, player, rivet_top.hangar)
	local shell = rivet_as_kids(craft, rivet_kids_Shell, false)

	if shell == nil then
		return
	end

	pilot.sortie = {craft = craft, plane = plane, watch = {seen_at = nil, seen_when = 0, last = 0, owed = 0, phase = Phase_Parked}, took_off_from = 0}
	rivet_child_sure(shell, "Body").Anchored = false
	rivet_child_sure(shell, "Body"):SetNetworkOwner(player)
	rivet_top.hold_up(shell)
	local seat = rivet_child_sure(shell, "Seat")
	seat:Sit(rivet_child_sure(body, "Humanoid"))

	seat:GetPropertyChangedSignal("Occupant"):Connect(rivet_thread("`on` at flights.rivet:83", function()
		if seat.Occupant == nil then
			task.delay(1, rivet_thread("`after` at flights.rivet:85", function()
				local now: {any}? = pilot.sortie

				if now ~= nil then
					if now.craft == craft then
						put_away(pilot)
					end
				end
			end, true))
		end
	end, true))

	remote_tell:FireClient(player, `{rivet_rich(Plane_title(plane))} at {rivet_rich(airport.name)}. Runway {rivet_rich(Airport_number(airport, 1))}/{rivet_rich(Airport_number(airport, -1))}.`)
end

remote_fly.OnServerEvent:Connect(rivet_thread("remote `fly`", fly_, true, nil, 1))
rivet_said[1] = {"fly", rivet_unpack.fly, "v", {"Trainer", "Airliner", "Jet"}}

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

remote_park.OnServerEvent:Connect(rivet_thread("remote `park`", function(player)
	if not remote_park_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	park(player)
end, true, nil, 2))

rivet_said[2] = {"park", false}

local function crashed(player, rivet_b)
	if not remote_crashed_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local why = buffer.readu8(rivet_b, rivet_at)

	if why > 3 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, rivet_b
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

	local cost: number = rivet_top.repair_cost(sortie.plane)
	rivet_top.wreckage(sortie.craft:GetPivot().Position, Plane_frame(sortie.plane))
	book.money = math.max(0, book.money - cost)
	rivet_show(rivet_shows[12])
	rivet_dirty(Logbook, book)
	pilot.job = nil
	rivet_dirty(Pilot, pilot)
	pilot.ring_next = 0
	rivet_dirty(Pilot, pilot)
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

	remote_tell:FireClient(player, `Your {rivet_rich(Plane_title(sortie.plane))} {rivet_rich(what)}. Repairs: {cost}.`)

	task.spawn(rivet_thread("`spawn` at flights.rivet:135", function()
		player:LoadCharacterAsync()
	end))
end

remote_crashed.OnServerEvent:Connect(rivet_thread("remote `crashed`", crashed, true, nil, 3))
rivet_said[3] = {"crashed", rivet_unpack.crashed, {"Ground", "Water", "Gear", "Overstress"}}

function rivet_top.sample_of(shell, frame: {any}, world, now: number)
	local at: vector = rivet_child_sure(shell, "Body").Position
	local frame_legs: {any} = frame.legs
	local frame_legs_item: {any} = frame_legs[2] or rivet_past_end(frame_legs, 2)
	local rest: number = -frame_legs_item.at.Y - frame_legs_item.travel * frame.sag
	local below: number = 1000
	local look: RaycastParams = RaycastParams.new()
	look.FilterType = Enum.RaycastFilterType.Include
	look.FilterDescendantsInstances = {world}
	local hit: RaycastResult? = workspace:Raycast(at, Vector3.new(0, -4000, 0), look)

	if hit ~= nil then
		below = metres(at.Y - hit.Position.Y) - rest
	end

	return {at = at, velocity = rivet_child_sure(shell, "Body").AssemblyLinearVelocity * 0.5, wheels_up = below, now = now}
end

function rivet_top.put_back(player, pilot: {any})
	put_away(pilot)
	pilot.job = nil
	rivet_dirty(Pilot, pilot)
	remote_tell:FireClient(player, "Your aircraft moved further than it can fly, so it was taken back to the hangar.")
end

function rivet_top.landed(player, pilot: {any}, sortie: {any}, down: {any}, sink: number, bounces: number)
	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	local at: number, far: number = nearest(down.at)

	if far > 3000 then
		return
	end

	local _22 = airports()
	local airport: {any} = _22[at] or rivet_past_end(_22, at)
	local report: {any} = judge(airport, down, sink, bounces)
	pilot.landing = report
	rivet_dirty(Pilot, pilot)
	book.landings += 1
	rivet_show(rivet_shows[11])
	rivet_dirty(Logbook, book)
	book.best_grade = better(book.best_grade, report.grade)
	rivet_dirty(Logbook, book)
	local job: {any}? = pilot.job

	if job ~= nil then
		if job.to == at and sortie.took_off_from == job.from then
			local late: boolean = workspace:GetServerTimeNow() > job.due
			local _23 = payout(job, rivet_top.grade_pays(report.grade), late)
			if _23 * 0 ~= 0 then rivet_whole("math.round") end
			local paid: number = _23
			book.money += paid
			rivet_show(rivet_shows[12])
			rivet_dirty(Logbook, book)
			book.jobs += 1
			rivet_dirty(Logbook, book)
			pilot.job = nil
			rivet_dirty(Pilot, pilot)
			remote_tell:FireClient(player, `{job.load} aboard to {rivet_rich(airport.name)}: paid {paid}{rivet_rich(if late then ", late" else "")}.`)
		end
	end
end

function rivet_top.watch_every_aircraft(world)
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at flights.rivet:191", @native function(dt: number)
		local now: number = os.clock()
		local wind: number = vector.magnitude(weather.wind) * 2 + weather.gusts * 2

		for _, player in rivet_playing() do
			local pilot: {any} = Pilot.of[player]

			if pilot == nil then
				continue
			end

			local sortie: {any} = pilot.sortie

			if sortie == nil then
				continue
			end

			local shell, _24 = rivet_is_Shell(sortie.craft, false)

			if shell == nil then
				continue
			end

			if _24.Anchored then
				continue
			end

			local frame: {any} = Plane_frame(sortie.plane)
			local sample_: {any} = rivet_top.sample_of(shell, frame, world, now)

			if observe(sortie.watch, frame, sample_, wind) then
				rivet_top.put_back(player, pilot)
				continue
			end

			local _25 = follow(sortie.watch, sample_)
			local _26 = _25[1]

			if _26 == "Nothing" then
			elseif _26 == "TookOff" then
				local from = _25[2]
				local at: number, far: number = nearest(from)
				sortie.took_off_from = if far < 3000 then at else 0
			elseif _26 == "Landed" then
				local down, sink, bounces = _25[2], _25[3], _25[4]
				rivet_top.landed(player, pilot, sortie, down, sink, bounces)
			else
			end

			local _27 = sortie.watch.phase
			local _28 = _27[1]

			if _28 == "Flying" then
				local book: {any}? = Logbook.saves[player]

				if book ~= nil then
					book.flown += dt
					rivet_show(rivet_shows[10])
					rivet_dirty(Logbook, book)
				end
			else
			end
		end
	end, true)), world)
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at flights.rivet:234", @native function(player)
	for _, craft in rivet_tagged("Craft", "Model") do
		if rivet_Craft_pilot(craft) == player then
			craft:Destroy()
		end
	end
end, true))

local function jobs_here(player)
	return rivet_top.board(player)
end

remote_jobs_here.OnServerEvent:Connect(rivet_thread("remote `jobs_here`", function(player, rivet_n)
	if type(rivet_n) ~= "number" then
		return
	end

	if not remote_jobs_here_limit(player) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 4
	rivet_answer(player, rivet_n, true, jobs_here(player))
end, true, rivet_unanswered, 4))

rivet_said[4] = {"jobs_here", false}

function rivet_top.board(player)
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

	local _29 = rivet_top.board(player)
	local _30 = nil

	for _, j: {any} in _29 do
		if j.to == to then
			_30 = j
			break
		end
	end

	local job: {any} = _30

	if job == nil then
		return false
	end

	job.due = workspace:GetServerTimeNow() + rivet_top.allowed(job)
	rivet_dirty(Pilot)
	pilot.job = job
	rivet_dirty(Pilot, pilot)
	return true
end

remote_take_job.OnServerEvent:Connect(rivet_thread("remote `take_job`", function(player, rivet_n, rivet_b)
	if type(rivet_n) ~= "number" then
		return
	end

	if not remote_take_job_limit(player) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_ok, to = rivet_unpack.take_job(rivet_b)

	if not rivet_ok then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 5, rivet_b
	rivet_answer(player, rivet_n, true, take_job(player, to))
end, true, rivet_unanswered, 5))

rivet_said[5] = {"take_job", rivet_unpack.take_job, "v"}

local function buy(player, rivet_b)
	if not remote_buy_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local plane = buffer.readu8(rivet_b, rivet_at)

	if plane > 2 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 6, rivet_b
	local book: {any} = Logbook.saves[player]

	if book == nil then
		return
	end

	if book.owned[plane] ~= nil then
		return
	end

	if book.money < Plane_price(plane) then
		remote_tell:FireClient(player, `The {rivet_rich(Plane_title(plane))} costs {Plane_price(plane)}.`)
		return
	end

	book.money -= Plane_price(plane)
	rivet_show(rivet_shows[12])
	rivet_dirty(Logbook, book)
	book.owned[plane] = true
	rivet_dirty(Logbook, book)
	remote_tell:FireClient(player, `The {rivet_rich(Plane_title(plane))} is yours.`)
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", buy, true, nil, 6))
rivet_said[6] = {"buy", rivet_unpack.buy, {"Trainer", "Airliner", "Jet"}}

@native local function glide(player, to: vector, speed: number)
	local pilot: {any} = Pilot.of[player]

	if pilot == nil then
		return
	end

	local sortie: {any} = pilot.sortie

	if sortie == nil then
		return
	end

	local shell, _31 = rivet_is_Shell(sortie.craft, false)

	if shell == nil then
		return
	end

	local from: vector = _31.Position
	local way: vector = to - from
	local _32 = math.ceil(metres(vector.magnitude(way)) / speed / 0.1)
	if _32 * 0 ~= 0 then rivet_whole("math.ceil") end
	local steps: number = math.max(1, _32)

	for i = 1, steps do
		local at: vector = from + way * (i / steps)
		rivet_child_sure(shell, "Body").CFrame = CFrame.lookAt(at, at + Vector3.new(way.X, 0, way.Z))
		rivet_child_sure(shell, "Body").AssemblyLinearVelocity = vector.normalize(way) * (speed / 0.5)
		task.wait(0.1)
	end
end

function rivet_top.View_next(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 2
	else
		return 0
	end
end

function rivet_top.heading_of(direction: vector)
	local _33 = math.round(math.deg(math.atan2(direction.X, -direction.Z)) + 360) % 360
	if _33 * 0 ~= 0 then rivet_whole("math.round") end
	return _33
end

function rivet_top.destination(at: vector, job_to: number)
	local all: {any} = airports()

	if job_to > 0 then
		return all[job_to] or rivet_past_end(all, job_to)
	end

	local near: number, _ = nearest(at)
	return all[near] or rivet_past_end(all, near)
end

function rivet_top.approach_to(airport: {any}, at: vector, facing: vector, wind: vector)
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
	return {airport = airport.name, code = airport.code, runway = Airport_number(airport, way), bearing = rivet_top.heading_of(flat_), distance = distance, above_path = feet(metres(at.Y - threshold.Y) - path), lined_up = lined_up}
end

function rivet_top.read(flight: {any}, job_to: number, wind: vector)
	local cf: CFrame = flight.at
	local look: vector = cf.LookVector
	local frame: {any} = flight.frame
	local climb: number = feet_per_minute(flight.speed.Y)
	local flight_height: number = flight.height
	local low: boolean = flight_height < 150
	local cf_Position__: vector = cf.Position
	local flight_thrust_: number = flight.thrust
	local flight_gear_: number = flight.gear
	return {plane = Plane_title(frame.plane), airspeed = knots(flight.airspeed), altitude = feet(metres(cf_Position__.Y)), above_ground = feet(flight_height), climb = climb, heading = rivet_top.heading_of(look), pitch = math.deg(math.asin(math.clamp(look.Y, -1, 1))), bank = math.deg(math.atan2(-cf.RightVector.Y, cf.UpVector.Y)), power = flight_thrust_, afterburner = flight.afterburner, flaps = flight.flaps, gear = flight_gear_, fuel = flight.fuel / frame.fuel, load = flight.load, alpha = math.deg(flight.alpha), trim = controls.trim, braking = controls.brakes > 0, parking = parking, stalling = flight.stalling, overspeed = flight.overspeed, sinking_fast = low and climb < -1500 and flight.wheels == 0, gear_warning = low and flight_gear_ < 1 and flight_thrust_ < 0.3 and flight.wheels == 0, approach = rivet_top.approach_to(rivet_top.destination(cf_Position__, job_to), cf_Position__, look, wind)}
end

function rivet_top.toward_(value: number, goal: number, most: number)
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
	local leg: {any} = frame.legs[2] or rivet_past_end(frame.legs, 2)
	return rivet_top.parked(frame, CFrame.new(0, studs(-leg.at.Y - leg.travel * frame.sag), 0))
end

@native local function aloft(plane: number, height: number, speed: number)
	local flight: {any} = rivet_top.parked(Plane_frame(plane), CFrame.new(0, studs(height), 0))
	flight.speed = Vector3.new(0, 0, -mps_of(speed))
	flight.thrust = 0.6
	flight.gear = 0
	return flight
end

@native local function height_of(flight: {any})
	return metres(flight.at.Position.Y)
end

@native function rivet_top.wings_level(flight: {any}, controls: {any})
	local flight_spin__: vector = flight.spin
	controls.roll = math.clamp(flight.at.RightVector.Y * 3 + flight_spin__.Z * 1.5, -1, 1)
	controls.yaw = math.clamp(flight_spin__.Y * -2, -1, 1)
end

@native function rivet_top.hold_height(flight: {any}, height: number, controls: {any})
	local off: number = height_of(flight) - height
	local gentle: number = (60 / math.max(flight.airspeed, 60)) ^ 2
	controls.pitch = math.clamp((-off * 0.02 - flight.speed.Y * 0.1 - flight.spin.X * 1.5) * gentle, -1, 1)
	rivet_top.wings_level(flight, controls)
end

@native function rivet_top.hold_speed(flight: {any}, speed: number, controls: {any})
	local off: number = flight.airspeed - mps_of(speed)
	controls.pitch = math.clamp(off * 0.08 - flight.spin.X * 2, -1, 1)
	rivet_top.wings_level(flight, controls)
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

@native function rivet_top.stall_speed(plane: number, flaps: number)
	local frame: {any} = Plane_frame(plane)
	local most: number, _ = rivet_top.lift_of(frame, frame.stall_angle - flaps * 0.03, flaps)
	local weight: number = rivet_top.Airframe_mass(frame, frame.fuel) * 9.81
	return knots(math.sqrt(2 * weight / (density(0) * frame.wing * most)))
end

@native function rivet_top.full_power(plane: number)
	local flight: {any} = aloft(plane, 500, Plane_frame(plane).cruise)
	local controls: {any} = {throttle = 1, gear_down = false, pitch = 0, roll = 0, yaw = 0, flaps = 0, brakes = 0, trim = 0}
	local t: number = 0

	while t < 150 and flight.wreck == nil do
		rivet_top.hold_height(flight, 500, controls)
		fly(flight, controls, Vector3.new(0, 0, 0), flat, 0.016666666666666666)
		t += 0.016666666666666666
	end

	return flight
end

@native function rivet_top.land_at(plane: number, sink: number)
	local flight: {any} = on_runway(plane)
	flight.at += Vector3.new(0, studs(0.2), 0)
	flight.speed = Vector3.new(0, -sink, -mps_of(Plane_frame(plane).approach))
	flight.gear = 1
	calm(flight, {pitch = 0, roll = 0, yaw = 0, throttle = 0, flaps = 0, gear_down = true, brakes = 0, trim = 0}, 3)
	return flight
end

@native function rivet_top.build_map()
	local world = Instance.new("Folder")
	world.Name = "World"
	world.Parent = workspace
	rivet_top.sea(world)

	for i: number, airport: {any} in airports() do
		rivet_top.island(world, airport, Random.new(i * 7919))
		rivet_top.runway(world, airport)
		rivet_top.apron(world, airport)
	end

	rivet_top.lighthouse(world, Vector3.new(2600, 0, 1500))
	return world
end

@native function rivet_top.sea(world)
	local tiles = Instance.new("Folder")
	tiles.Name = "Sea"
	tiles.Parent = world
	local x: number = -16384
	local x_shows = rivet_set()

	while x < 16384 do
		local z: number = -16384
		local z_shows = rivet_set()

		while z < 16384 do
			do
				local _34 = Instance.new("Part")
				_34.Name = "Sea"
				_34.Size = Vector3.new(2048, 4, 2048)

				local function _35()
					_34.CFrame = CFrame.new(x + 1024, -2, z + 1024)
				end

				rivet_follow(_34, _35, x_shows, z_shows)
				_34.Color = rivet_top.SEA
				_34.Material = Enum.Material.SmoothPlastic
				_34.Reflectance = 0.05
				_34.Transparency = 0.1
				_34.Anchored = true
				_34.CanCollide = false
				_34.CanTouch = false
				_34.Parent = tiles
			end

			z += 2048
			rivet_show(z_shows)
		end

		x += 2048
		rivet_show(x_shows)
	end
end

@native function rivet_top.disc(parent, at: vector, across: number, top: number, color: Color3, material)
	local deep: number = top + 40

	do
		local _36 = Instance.new("Part")
		_36.Name = "Ground"
		_36.Shape = Enum.PartType.Cylinder
		_36.Size = Vector3.new(deep, across, across)
		_36.CFrame = CFrame.new(at.X, top - deep / 2, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
		_36.Color = color
		_36.Material = material
		_36.Anchored = true
		_36.Parent = parent
	end
end

@native function rivet_top.island(world, airport: {any}, dice: Random)
	local land = Instance.new("Model")
	land.Name = airport.name
	land.Parent = world
	local top: number = airport.centre.Y
	local along: vector = Airport_along(airport, 1)
	local side: vector = Airport_across(airport)
	local reach: number = studs(airport.length / 2) + 500
	local d: number = -reach

	while d <= reach do
		local at: vector = airport.centre + along * d
		rivet_top.disc(land, at + side * 200, 2000, top - 4, rivet_top.SAND, Enum.Material.Sand)
		rivet_top.disc(land, at + side * 150, 1700, top, rivet_top.GRASS, Enum.Material.Grass)
		d += 800
	end

	for _ = 1, 14 do
		local down: number = dice:NextNumber(-reach, reach)
		local out: number = dice:NextNumber(600, 950) * (if dice:NextNumber() < 0.5 then -1 else 1)
		local size: number = dice:NextNumber(250, 700)
		local at: vector = airport.centre + along * down + side * out

		do
			local _37 = Instance.new("Part")
			_37.Name = "Hill"
			_37.Shape = Enum.PartType.Ball
			_37.Size = Vector3.new(size, size, size)
			_37.CFrame = CFrame.new(at.X, top - size * 0.3, at.Z)
			_37.Color = if size > 550 then rivet_top.ROCK else rivet_top.GRASS
			_37.Material = if size > 550 then Enum.Material.Rock else Enum.Material.Grass
			_37.Anchored = true
			_37.Parent = land
		end
	end

	for _ = 1, 60 do
		local down: number = dice:NextNumber(-reach, reach)
		local out: number = dice:NextNumber(300, 800) * (if dice:NextNumber() < 0.5 then -1 else 1)
		rivet_top.tree(land, airport.centre + along * down + side * out)
	end
end

@native function rivet_top.tree(parent, foot: vector)
	do
		local _38 = Instance.new("Part")
		_38.Name = "Trunk"
		_38.Size = Vector3.new(2, 14, 2)
		_38.CFrame = CFrame.new(foot + Vector3.new(0, 7, 0))
		_38.Color = rivet_top.BARK
		_38.Material = Enum.Material.Wood
		_38.Anchored = true
		_38.Parent = parent
	end

	do
		local _39 = Instance.new("Part")
		_39.Name = "Leaves"
		_39.Shape = Enum.PartType.Ball
		_39.Size = Vector3.new(14, 14, 14)
		_39.CFrame = CFrame.new(foot + Vector3.new(0, 17, 0))
		_39.Color = rivet_top.LEAF
		_39.Material = Enum.Material.Grass
		_39.Anchored = true
		_39.Parent = parent
	end
end

@native local function slab(parent, at: vector, facing: vector, size: vector, color: Color3, material, solid: boolean)
	do
		local _40 = Instance.new("Part")
		_40.Name = if solid then "Paving" else "Paint"
		_40.Size = size
		_40.CFrame = CFrame.lookAt(at, at + facing)
		_40.Color = color
		_40.Material = material
		_40.Anchored = true
		_40.CanCollide = solid
		_40.CanQuery = solid
		_40.CanTouch = false
		_40.Parent = parent
	end
end

@native function rivet_top.runway(world, airport: {any})
	local strip = Instance.new("Model")
	strip.Name = "Runway " .. Airport_number(airport, 1) .. "/" .. Airport_number(airport, -1)
	strip.Parent = world
	local along: vector = Airport_along(airport, 1)
	local side: vector = Airport_across(airport)
	local long: number = studs(airport.length)
	local wide: number = studs(airport.width)
	local _41 = math.ceil(long / 2000)
	if _41 * 0 ~= 0 then rivet_whole("math.ceil") end
	local pieces_: number = _41
	local piece: number = long / pieces_

	for i = 1, pieces_ do
		local at: vector = airport.centre + along * ((i - 0.5) * piece - long / 2) - Vector3.new(0, 0.5, 0)
		slab(strip, at, along, Vector3.new(wide, 1, piece), ASPHALT, Enum.Material.Asphalt, true)
	end

	local paint: vector = Vector3.new(0, 0.06, 0)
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
					local _42 = Instance.new("TextLabel")
					_42.Text = Airport_number(airport, way)
					_42.Size = UDim2.new(1, 0, 1, 0)
					_42.Rotation = 180
					_42.BackgroundTransparency = 1
					_42.TextColor3 = PAINT
					_42.TextScaled = true
					_42.Font = Enum.Font.GothamBlack
					_42.Parent = surfacegui
				end
			end

			surfacegui.Parent = sign
		end

		sign.Parent = strip
		sign.Name = "Number " .. Airport_number(airport, way)
	end

	local lamp: number = -long / 2
	local lamp_shows = rivet_set()

	while lamp <= long / 2 do
		for _, k: number in {-1, 1} do
			do
				local _43 = Instance.new("Part")
				_43.Name = "Light"
				_43.Size = Vector3.new(1.2, 1.2, 1.2)

				local function _44()
					_43.CFrame = CFrame.new(airport.centre + along * lamp + side * (k * (wide / 2 + 4)) + Vector3.new(0, 0.6, 0))
				end

				rivet_follow(_43, _44, lamp_shows)
				_43.Color = LAMP
				_43.Material = Enum.Material.Neon
				_43.Anchored = true
				_43.CanCollide = false
				_43.CanQuery = false
				_43.CanTouch = false
				_43.Parent = strip
			end
		end

		lamp += 120
		rivet_show(lamp_shows)
	end
end

@native function rivet_top.apron(world, airport: {any})
	local yard = Instance.new("Model")
	yard.Name = airport.name .. " apron"
	yard.Parent = world
	local along: vector = Airport_along(airport, 1)
	local side: vector = Airport_across(airport)
	local ground: vector = Vector3.new(0, -0.5, 0)
	local middle: vector = airport.centre + side * 130
	slab(yard, middle + ground, along, Vector3.new(140, 1, 420), rivet_top.CONCRETE, Enum.Material.Concrete, true)
	slab(yard, airport.centre + side * 70 + ground + Vector3.new(0, 0.02, 0), side, Vector3.new(36, 1, 70), ASPHALT, Enum.Material.Asphalt, true)

	for _, spot: CFrame in rivet_top.Airport_spots(airport) do
		slab(yard, spot.Position + Vector3.new(0, 0.06, 0), spot.LookVector, Vector3.new(1, 0.1, 50), LAMP, Enum.Material.SmoothPlastic, false)
	end

	local tower_at: vector = middle + side * 110 + along * 150

	do
		local _45 = Instance.new("Part")
		_45.Name = "Tower"
		_45.Size = Vector3.new(18, 70, 18)
		_45.CFrame = CFrame.new(tower_at + Vector3.new(0, 35, 0))
		_45.Color = rivet_top.CONCRETE
		_45.Material = Enum.Material.Concrete
		_45.Anchored = true
		_45.Parent = yard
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
				local _46 = Instance.new("TextLabel")
				_46.Text = airport.name .. " (" .. airport.code .. ")"
				_46.Size = UDim2.new(1, 0, 1, 0)
				_46.BackgroundTransparency = 1
				_46.TextColor3 = PAINT
				_46.TextStrokeTransparency = 0.4
				_46.TextScaled = true
				_46.Font = Enum.Font.GothamBold
				_46.Parent = billboardgui_
			end
		end

		billboardgui_.Parent = part_
	end

	part_.Parent = yard

	do
		local _47 = Instance.new("Part")
		_47.Name = "Hangar"
		_47.Size = Vector3.new(90, 40, 70)
		_47.CFrame = CFrame.lookAt(middle + side * 110 - along * 120 + Vector3.new(0, 20, 0), middle - along * 120 + Vector3.new(0, 20, 0))
		_47.Color = rivet_top.ROCK
		_47.Material = Enum.Material.DiamondPlate
		_47.Anchored = true
		_47.Parent = yard
	end

	do
		local _48 = Instance.new("SpawnLocation")
		_48.Name = airport.code .. " spawn"
		_48.Size = Vector3.new(12, 1, 12)
		_48.CFrame = CFrame.new(middle + side * 50 + along * 150)
		_48.Anchored = true
		_48.Neutral = true
		_48.Transparency = 1
		_48.CanCollide = false
		_48.Parent = yard
	end
end

function rivet_top.lighthouse(world, at: vector)
	rivet_top.disc(world, at, 160, 6, rivet_top.ROCK, Enum.Material.Rock)

	do
		local _49 = Instance.new("Part")
		_49.Name = "Lighthouse"
		_49.Shape = Enum.PartType.Cylinder
		_49.Size = Vector3.new(110, 26, 26)
		_49.CFrame = CFrame.new(at + Vector3.new(0, 61, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		_49.Color = PAINT
		_49.Material = Enum.Material.SmoothPlastic
		_49.Anchored = true
		_49.Parent = world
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
			local _50 = Instance.new("PointLight")
			_50.Range = 60
			_50.Brightness = 3
			_50.Color = LAMP
			_50.Parent = part__
		end
	end

	part__.Parent = world
end

function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _51 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _51 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _51
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _52 = math.floor(math.max(seconds, 0) + 1e-6)
	if _52 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_52)
end

function rivet_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _53 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _53 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_53 / scale, places)
end

function rivet_top.clock_since(start: number, places: number)
	return rivet_top.clock(workspace:GetServerTimeNow() - start, places)
end

local function gates()
	return {Vector3.new(3200, 140, 0), Vector3.new(4400, 200, 1600), Vector3.new(3000, 170, 2800), Vector3.new(1200, 140, 2600), Vector3.new(-800, 200, 2700), Vector3.new(-2800, 240, 1800), Vector3.new(-3800, 180, 0), Vector3.new(-2800, 140, -1800), Vector3.new(-800, 110, -1900), Vector3.new(1200, 90, -1800), Vector3.new(3000, 70, -600)}
end

@native function rivet_top.gate_frame(i: number)
	local all: {any} = gates()
	local _54 = math.max(i - 1, 1)
	local before: vector = all[_54] or rivet_past_end(all, _54)
	local _55 = math.min(i + 1, #all)
	local after: vector = all[_55] or rivet_past_end(all, _55)
	local all_item: vector = all[i] or rivet_past_end(all, i)
	return CFrame.lookAt(all_item, all_item + (after - before))
end

function rivet_top.lap_pays(seconds: number, best: number)
	local record: boolean = best == 0 or seconds < best
	local _56 = math.round(math.clamp(400 - seconds, 50, 250))
	if _56 * 0 ~= 0 then rivet_whole("math.round") end
	local pay: number = _56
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
	rivet_dirty(Pilot, pilot)
	remote_tell:FireClient(player, "Fly through the orange gates in order. The clock starts at the first.")
end

remote_start_rings.OnServerEvent:Connect(rivet_thread("remote `start_rings`", function(player)
	if not remote_start_rings_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 7
	start_rings(player)
end, true, nil, 7))

rivet_said[7] = {"start_rings", false}

@native function rivet_top.passed(player, gate: number)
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
		rivet_dirty(Pilot, pilot)
	end

	if gate < #gates() then
		pilot.ring_next = gate + 1
		rivet_dirty(Pilot, pilot)
		return
	end

	local seconds: number = workspace:GetServerTimeNow() - pilot.ring_started
	local pay: number, record: boolean = rivet_top.lap_pays(seconds, book.best_rings)
	pilot.ring_next = 0
	rivet_dirty(Pilot, pilot)
	book.money += pay
	rivet_show(rivet_shows[12])
	rivet_dirty(Logbook, book)

	if record then
		book.best_rings = seconds
		rivet_dirty(Logbook, book)
	end

	remote_tell:FireClient(player, `Course flown in {rivet_rich(rivet_top.clock(seconds, 1))}{rivet_rich(if record then ", your best" else "")}: paid {pay}.`)
end

@native function rivet_top.build_gates(world)
	local course = Instance.new("Folder")
	course.Name = "Rings"
	course.Parent = world

	for i = 1, #gates() do
		local frame: CFrame = rivet_top.gate_frame(i)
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
					local _57 = Instance.new("TextLabel")
					_57.Text = `{i}`
					_57.Size = UDim2.new(1, 0, 1, 0)
					_57.BackgroundTransparency = 1
					_57.TextColor3 = GATE
					_57.TextStrokeTransparency = 0.2
					_57.TextScaled = true
					_57.Font = Enum.Font.GothamBlack
					_57.Parent = billboardgui__
				end
			end

			billboardgui__.Parent = zone
		end

		zone.Parent = course

		for _, offset_size in {{Vector3.new(0, 45, 0), Vector3.new(94, 4, 4)}, {Vector3.new(0, -45, 0), Vector3.new(94, 4, 4)}, {Vector3.new(45, 0, 0), Vector3.new(4, 90, 4)}, {Vector3.new(-45, 0, 0), Vector3.new(4, 90, 4)}} do
			local offset: vector = offset_size[1]
			local size: vector = offset_size[2]

			do
				local _58 = Instance.new("Part")
				_58.Name = "Frame"
				_58.Size = size
				_58.CFrame = frame * CFrame.new(offset)
				_58.Color = GATE
				_58.Material = Enum.Material.Neon
				_58.Anchored = true
				_58.CanCollide = false
				_58.CanQuery = false
				_58.CanTouch = false
				_58.Parent = course
			end
		end

		rivet_entered(zone):Connect(rivet_thread("`on` at rings.rivet:134", function(player)
			rivet_top.passed(player, i)
		end, true))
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

function rivet_top.plural_of(n: number, language: number)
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

function rivet_top.ordinal_plural_of(n: number, language: number)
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

function rivet_top.list_two(language: number)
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

function rivet_top.list_more(language: number)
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

function rivet_top.list_last(language: number)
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

function rivet_top.ordinal_parts(place: number, language: number)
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

function rivet_top.suffix(step_: number)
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
	local _59 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _59[1], _59[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

@native function rivet_top.short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _60 = math.floor(math.abs(n))
	if _60 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _60)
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

	local point: string = if after == "" then "" else rivet_top.decimal_sign(language) .. after
	return sign .. string.sub(shown, 1, head) .. point .. rivet_top.suffix(step_)
end

function rivet_top.count(n: number, one: string, many: string?, language: number)
	if rivet_top.plural_of(n, language) == 1 then
		return grouped(n, 0, language) .. " " .. one
	end

	return grouped(n, 0, language) .. " " .. (many or one .. "s")
end

function rivet_top.plural(n: number, language: number)
	return rivet_top.plural_of(n, language)
end

function rivet_top.ordinal(n: number, language: number)
	local number: string = grouped(n, 0, language)
	local _61 = rivet_tuple(2, rivet_top.ordinal_parts(rivet_top.ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _61[1], _61[2]
	return before .. number .. after
end

function rivet_top.listed(names: {any}, language: number)
	local names_len: number = #names

	if names_len == 0 then
		return ""
	end

	if names_len == 1 then
		return names[1]
	end

	if names_len == 2 then
		return names[1] .. rivet_top.list_two(language) .. names[2]
	end

	return table.concat(rivet_sub_list(names, 1, names_len - 1), rivet_top.list_more(language)) .. rivet_top.list_last(language) .. names[names_len]
end

function rivet_top.language_of(player)
	return rivet_top.language_of_locale(player.LocaleId) or 13
end

rivet_top.world = rivet_top.build_map()
rivet_top.build_gates(rivet_top.world)
rivet_top.watch_every_aircraft(rivet_top.world)
rivet_saved_start({Logbook})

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
			mass = rivet_top.Airframe_mass,
			spring = rivet_top.Airframe_spring,
			aspect = rivet_top.Airframe_aspect,
		},
		Plane = {
			Trainer = 0,
			Airliner = 1,
			Jet = 2,
			title = Plane_title,
			price = Plane_price,
			seats = rivet_top.Plane_seats,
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
			runway = rivet_top.Airport_runway,
			threshold = Airport_threshold,
			number = Airport_number,
			place_of = rivet_top.Airport_place_of,
			on_runway = rivet_top.Airport_on_runway,
			spots = rivet_top.Airport_spots,
			distance = rivet_top.Airport_distance,
		},
	},
	["craft"] = {
		build_craft = rivet_top.build_craft,
		hold_up = rivet_top.hold_up,
		wreckage = rivet_top.wreckage,
	},
	["flight"] = {
		parked = rivet_top.parked,
		fly = fly,
		lift_of = rivet_top.lift_of,
		to_world = to_world,
		to_body = rivet_top.to_body,
		point_of = rivet_top.point_of,
		Wreck = {
			Ground = 0,
			Water = 1,
			Gear = 2,
			Overstress = 3,
		},
	},
	["jobs"] = {
		offers = offers,
		allowed = rivet_top.allowed,
		payout = payout,
	},
	["watch"] = {
		fastest = rivet_top.fastest,
		observe = observe,
		follow = follow,
		judge = judge,
		grade_of = rivet_top.grade_of,
		grade_pays = rivet_top.grade_pays,
	},
	["pilot"] = {
		better = better,
	},
	["weather"] = {
		wind_at = wind_at,
		wind_from = wind_from,
		change = rivet_top.change,
	},
	["flights"] = {
		repair_cost = rivet_top.repair_cost,
		watch_every_aircraft = rivet_top.watch_every_aircraft,
	},
	["cockpit"] = {
		approach_to = rivet_top.approach_to,
		View = {
			Chase = 0,
			Cockpit = 1,
			Wide = 2,
			next = rivet_top.View_next,
		},
	},
	["map"] = {
		build_map = rivet_top.build_map,
	},
	["rings"] = {
		gates = gates,
		gate_frame = rivet_top.gate_frame,
		lap_pays = rivet_top.lap_pays,
		build_gates = rivet_top.build_gates,
	},
}
