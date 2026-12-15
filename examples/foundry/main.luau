--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2763 1718 2772 0 2858 1710 2867 1771 2871 1932 2875 0 2877 1549 2887 1841 2895 7 2896 8 2897 9 2900 12 2901 13 2902 14 2904 16 2905 17 2906 18 2907 19 2912 39 2913 40 2914 41 2915 42 2917 45 2918 46 2920 48 2921 49 2924 52 2926 54 2927 55 2931 60 2932 61 2933 62 2936 65 2937 66 2939 68 2940 69 2941 70 2942 71 2947 77 2948 78 2951 79 2952 80 2955 83 2973 85 2974 86 2978 87 2979 88 2984 95 2985 96 2986 97 2989 100 2990 101 2992 103 2993 104 2994 105 2996 107 3000 111 3001 112 3004 115 3005 116 3006 117 3008 119 3013 125 3014 126 3015 127 3018 130 3019 131 3020 132 3022 134 3023 135 3027 139 3028 140 3029 141 3032 144 3034 145 3052 147 3053 148 3054 149 3058 153 3060 155 3061 159 3062 160 3063 161 3065 163 3066 164 3069 167 3070 168 3074 155 3075 174 3076 175 3077 174 3079 245 3080 246 3082 248 3083 249 3086 252 3087 253 3090 256 3091 257 3094 260 3095 261 3098 264 3099 265 3102 268 3103 269 3106 272 3107 273 3110 276 3112 278 3113 279 3114 278 3115 280 3116 278 3117 281 3118 278 3119 282 3120 278 3121 283 3122 278 3123 284 3124 278 3125 285 3126 278 3127 286 3128 278 3129 287 3130 278 3131 288 3132 278 3133 289 3134 278 3135 290 3136 278 3137 291 3138 278 3139 292 3140 278 3141 293 3142 278 3143 294 3144 278 3145 295 3146 278 3147 296 3148 278 3149 297 3150 278 3151 298 3152 278 3153 299 3154 278 3155 300 3156 278 3157 301 3158 278 3159 302 3160 278 3161 303 3162 278 3163 304 3164 278 3165 305 3166 278 3167 306 3168 278 3169 307 3170 278 3171 308 3172 278 3173 309 3174 278 3175 310 3176 278 3177 311 3178 278 3179 312 3180 278 3181 313 3182 278 3183 314 3184 278 3185 315 3186 278 3187 316 3188 278 3189 317 3190 278 3191 318 3192 278 3193 319 3194 278 3195 320 3196 278 3197 321 3198 278 3199 322 3200 278 3201 323 3202 278 3203 324 3204 278 3205 276 3207 329 3208 330 3210 332 3211 334 3212 332 3213 341 3214 332 3215 356 3216 332 3217 363 3218 332 3219 372 3220 332 3221 381 3222 332 3223 388 3224 332 3225 395 3226 332 3227 404 3228 332 3229 413 3230 332 3231 422 3232 332 3233 431 3234 332 3235 442 3236 332 3237 451 3238 332 3239 460 3240 332 3241 471 3242 332 3243 478 3244 332 3245 489 3246 332 3247 497 3248 332 3249 330 3251 502 3252 503 3254 505 3255 507 3256 505 3257 516 3258 505 3259 529 3260 505 3261 540 3262 505 3263 547 3264 505 3265 556 3266 505 3267 569 3268 505 3269 576 3270 505 3271 583 3272 505 3273 590 3274 505 3275 597 3276 505 3277 603 3278 505 3279 503 3281 608 3282 609 3283 610 3284 609 3285 611 3286 609 3287 608 3289 616 3290 617 3291 618 3292 617 3293 619 3294 617 3295 620 3296 617 3297 621 3298 617 3299 616 3301 627 3302 628 3303 629 3304 628 3305 630 3306 628 3307 631 3308 628 3309 627 3311 636 3312 637 3313 638 3314 637 3315 639 3316 637 3317 640 3318 637 3319 641 3320 637 3321 642 3322 637 3323 643 3324 637 3325 644 3326 637 3327 645 3328 637 3329 646 3330 637 3331 647 3332 637 3333 648 3334 637 3335 649 3336 637 3337 650 3338 637 3339 651 3340 637 3341 652 3342 637 3343 653 3344 637 3345 654 3346 637 3347 655 3348 637 3349 656 3350 637 3351 657 3352 637 3353 658 3354 637 3355 659 3356 637 3357 660 3358 637 3359 661 3360 637 3361 662 3362 637 3363 663 3364 637 3365 664 3366 637 3367 665 3368 637 3369 666 3370 637 3371 667 3372 637 3373 668 3374 637 3375 669 3376 637 3377 670 3378 637 3379 671 3380 637 3381 672 3382 637 3383 673 3384 637 3385 636 3387 678 3388 679 3389 680 3390 679 3391 681 3392 679 3393 682 3394 679 3395 683 3396 679 3397 684 3398 679 3399 678 3401 689 3402 690 3403 691 3404 690 3405 692 3406 690 3407 693 3408 690 3409 694 3410 690 3411 695 3412 690 3413 696 3414 690 3415 697 3416 690 3417 698 3418 690 3419 699 3420 690 3421 700 3422 690 3423 701 3424 690 3425 702 3426 690 3427 703 3428 690 3429 704 3430 690 3431 705 3432 690 3433 706 3434 690 3435 707 3436 690 3437 708 3438 690 3439 709 3440 690 3441 710 3442 690 3443 711 3444 690 3445 712 3446 690 3447 713 3448 690 3449 714 3450 690 3451 715 3452 690 3453 716 3454 690 3455 717 3456 690 3457 718 3458 690 3459 719 3460 690 3461 720 3462 690 3463 721 3464 690 3465 722 3466 690 3467 723 3468 690 3469 724 3470 690 3471 725 3472 690 3473 726 3474 690 3475 727 3476 690 3477 728 3478 690 3479 689 3481 735 3482 736 3483 737 3484 736 3485 738 3486 736 3487 739 3488 736 3489 741 3492 742 3493 741 3494 743 3495 741 3496 744 3497 741 3498 745 3499 741 3501 748 3502 741 3503 750 3504 741 3505 752 3508 753 3509 752 3510 754 3511 752 3513 757 3514 752 3515 760 3518 761 3519 760 3520 762 3521 760 3522 763 3523 760 3524 764 3525 760 3526 765 3527 760 3529 768 3530 760 3531 770 3532 760 3533 772 3536 773 3537 772 3538 774 3539 772 3541 777 3542 772 3543 779 3544 772 3545 780 3546 772 3547 781 3548 772 3549 782 3550 772 3551 783 3552 772 3553 785 3556 786 3557 785 3558 787 3559 785 3561 790 3562 785 3563 792 3564 785 3565 794 3568 795 3569 794 3570 796 3571 794 3573 799 3574 794 3575 801 3576 794 3577 802 3578 794 3579 735 3581 809 3582 810 3583 811 3584 810 3585 812 3586 810 3587 813 3588 810 3589 814 3590 810 3591 815 3592 810 3593 816 3594 810 3595 817 3596 810 3597 818 3598 810 3599 819 3600 810 3601 820 3602 810 3603 821 3604 810 3605 809 3607 827 3608 828 3609 829 3611 831 3612 832 3615 835 3616 836 3617 837 3619 839 3620 840 3621 841 3622 842 3625 845 3626 842 3628 851 3629 852 3630 853 3633 856 3634 857 3636 858 3637 859 3638 860 3639 859 3641 866 3642 867 3643 868 3646 871 3649 872 3650 873 3652 875 3653 876 3656 879 3657 880 3658 881 3659 882 3661 884 3662 885 3665 888 3666 889 3667 888 3669 896 3670 897 3671 898 3674 901 3675 898 3677 907 3678 908 3679 907 3681 914 3682 915 3683 916 3685 917 3686 916 3688 922 3689 923 3692 924 3695 927 3696 928 3699 931 3700 932 3703 935 3704 932 3706 940 3707 941 3708 940 3710 951 3711 963 3712 951 3715 967 3716 968 3717 967 3718 969 3719 967 3720 970 3721 967 3722 971 3723 967 3724 972 3725 967 3726 973 3727 967 3728 974 3729 967 3730 975 3731 967 3732 951 3735 980 3736 981 3737 980 3738 982 3739 980 3740 983 3741 980 3742 984 3743 980 3744 985 3745 980 3746 951 3749 991 3750 992 3751 991 3752 993 3753 991 3754 994 3755 991 3756 995 3757 991 3758 996 3759 991 3760 997 3761 991 3762 998 3763 991 3764 951 3767 1003 3768 951 3771 1007 3772 951 3775 1012 3776 1013 3777 1012 3778 1014 3779 1012 3780 1015 3781 1012 3782 951 3785 1020 3786 1021 3787 1020 3788 1022 3789 1020 3790 1023 3791 1020 3792 951 3795 1028 3796 1029 3797 1028 3798 1030 3799 1028 3800 1031 3801 1028 3802 951 3805 1037 3806 1038 3807 1037 3808 1039 3809 1037 3810 1040 3811 1037 3812 1041 3813 1037 3814 951 3817 1047 3818 1048 3819 1047 3820 1049 3821 1047 3822 1050 3823 1047 3824 1051 3825 1047 3826 951 3829 1057 3830 1058 3831 1057 3832 1059 3833 1057 3834 1060 3835 1057 3836 951 3839 1066 3840 1067 3841 1066 3842 1068 3843 1066 3844 1069 3845 1066 3846 951 3849 1074 3850 1075 3851 1074 3852 1076 3853 1074 3854 1077 3855 1074 3856 951 3859 1082 3860 1083 3861 1082 3862 1084 3863 1082 3864 1085 3865 1082 3866 951 3869 1091 3870 1092 3871 1091 3872 1093 3873 1091 3874 951 3876 1098 3877 1103 3878 1098 3880 1108 3881 1115 3882 1116 3883 1115 3884 1117 3885 1115 3886 1118 3887 1115 3888 1108 3890 1124 3891 1130 3892 1131 3893 1130 3894 1132 3895 1130 3896 1133 3897 1130 3898 1124 3901 1138 3902 1139 3903 1138 3904 1140 3905 1138 3906 1141 3907 1138 3908 1124 3911 1146 3912 1147 3913 1146 3914 1148 3915 1146 3916 1149 3917 1146 3918 1124 3921 1154 3922 1155 3923 1154 3924 1156 3925 1154 3926 1157 3927 1154 3928 1124 3931 1163 3932 1164 3933 1163 3934 1165 3935 1163 3936 1124 3938 1196 3939 1197 3940 1198 3941 1199 3942 1200 3943 1201 3944 1202 3945 1203 3946 1204 3948 1206 3949 1207 3952 1210 3953 1211 3955 1213 3957 1215 3958 1216 3960 1218 3961 1219 3963 1221 3964 1222 3967 1225 3969 1227 3970 1228 3971 1229 3973 1231 3974 1232 3979 1237 3980 1232 3982 1241 3983 1242 3984 1241 3986 1246 3987 1247 3988 1246 3990 1252 3991 1253 3997 1254 4000 1256 4001 1257 4004 1260 4005 1261 4006 1260 4008 1265 4009 1266 4010 1267 4012 1268 4014 1269 4017 1271 4018 1272 4021 1275 4022 1272 4024 1279 4025 1280 4026 1281 4027 1280 4029 1286 4030 1287 4032 1289 4033 1290 4036 1293 4037 1294 4038 1293 4040 1298 4041 1299 4043 1301 4044 1302 4047 1305 4048 1302 4050 1309 4051 1310 4052 1311 4055 1314 4056 1311 4058 1318 4059 1319 4060 1318 4062 1324 4063 1325 4065 1327 4066 1328 4069 1331 4070 1328 4072 1336 4073 1337 4074 1338 4077 1339 4087 1340 4097 1341 4099 1343 4100 1344 4103 1347 4104 1348 4107 1351 4108 1352 4111 1355 4112 1352 4114 1359 4115 1360 4117 1362 4118 1363 4121 1366 4122 1363 4124 1369 4125 1370 4126 1369 4128 1458 4129 1459 4130 1460 4131 1461 4132 1462 4133 1463 4134 1464 4135 1465 4136 1466 4137 1467 4138 1468 4139 1469 4140 1470 4141 1471 4143 1474 4144 1475 4145 1476 4146 1477 4147 1478 4148 1479 4149 1480 4150 1481 4151 1482 4152 1483 4153 1484 4154 1485 4155 1475 4156 1474 4158 1489 4159 1490 4160 1491 4161 1492 4162 1491 4164 1496 4165 1497 4167 1498 4168 1499 4169 1500 4171 1502 4172 1504 4173 1505 4174 1506 4175 1507 4177 1510 4178 1511 4179 1512 4181 1515 4182 1516 4183 1517 4184 1518 4186 1521 4187 1522 4188 1523 4190 1526 4191 1527 4192 1528 4193 1529 4194 1530 4195 1531 4197 1534 4198 1535 4199 1536 4201 1539 4204 1543 4205 1539 4207 1548 4208 1549 4210 1551 4213 1552 4214 1551 4215 1553 4216 1551 4217 1554 4218 1551 4220 1557 4221 1558 4222 1559 4223 1560 4224 1561 4225 1562 4226 1563 4227 1564 4228 1565 4229 1568 4231 1570 4232 1571 4233 1572 4234 1573 4235 1574 4236 1575 4237 1576 4238 1577 4239 1578 4240 1579 4241 1580 4242 1571 4243 1570 4245 1584 4246 1585 4247 1586 4248 1587 4249 1588 4250 1589 4252 1591 4253 1593 4255 1596 4257 1599 4258 1600 4261 1604 4262 1600 4264 1615 4266 1619 4267 1620 4268 1621 4274 1623 4278 1632 4279 1633 4281 1635 4285 1636 4292 1637 4295 1638 4299 1642 4301 1635 4305 1645 4306 1635 4308 1650 4309 1651 4310 1652 4312 1654 4313 1655 4319 1656 4321 1658 4322 1659 4323 1660 4327 1664 4332 1665 4333 1664 4335 1718 4345 1719 4357 1722 4370 1729 4371 1731 4377 1732 4380 1730 4396 1776 4397 1777 4403 1778 4404 1777 4406 1781 4407 1782 4413 1783 4414 1785 4417 1786 4418 1787 4421 1790 4422 1791 4425 1794 4426 1795 4429 1798 4430 1799 4433 1803 4434 1804 4440 1806 4441 1807 4444 1810 4445 1807 4447 1813 4448 1814 4449 1813 4451 1818 4454 1819 4458 1823 4459 1824 4460 1825 4461 1826 4467 1827 4473 1828 4474 1829 4475 1828 4477 1839 4478 1840 4479 1841 4480 1842 4481 1843 4482 1844 4483 1845 4484 1846 4485 1847 4486 1848 4487 1849 4488 1840 4489 1839 4491 1853 4492 1854 4493 1856 4497 1857 4498 1858 4500 1860 4501 1861 4507 1862 4508 1863 4509 1864 4510 1865 4511 1866 4517 1918 4518 1927 4519 1918 4521 1938 4522 1939 4523 1940 4524 1943 4526 1946 4527 1947 4528 1946 4530 1950 4531 1951 4534 1952 4535 1953 4537 1955 4538 1956 4542 1960 4543 1961 4549 1962 4550 1961 4552 1965 4553 1966 4560 1965 4562 1970 4563 1971 4564 1972 4565 1973 4566 1975 4567 1973 4569 1984 4570 1985 4576 1986 4586 1987 4587 1986 4589 1990 4590 1991 4596 1992 4597 1991 4599 1996 4600 1997 4606 1998 4607 1997 4609 2001 4610 2002 4613 2003 4614 2004 4618 2008 4619 2004 4621 2012 4622 2013 4623 2012 4625 2017 4626 2018 4632 2019 4639 2020 4641 2022 4642 2023 4645 2026 4646 2023 4648 2029 4649 2030 4655 2031 4656 2032 4657 2033 4658 2034 4659 2035 4660 2036 4661 2037 4662 2038 4663 2039 4664 2040 4670 2045 4671 2046 4677 2047 4685 2049 4686 2050 4687 2051 4688 2052 4691 2055 4692 2056 4693 2057 4697 2058 4700 2061 4703 2062 4705 2063 4708 2066 4711 2067 4712 2068 4713 2069 4716 2072 4719 2075 4720 2076 4721 2077 4724 2080 4725 2081 4726 2082 4727 2083 4731 2087 4732 2083 4734 2092 4735 2093 4736 2094 4737 2095 4739 2097 4740 2098 4741 2099 4744 2102 4745 2104 4748 2105 4749 2106 4750 2105 4751 2108 4752 2105 4753 2110 4754 2105 4756 2113 4757 2114 4758 2115 4762 2119 4763 2115 4765 2122 4766 2123 4772 2124 4778 2125 4784 2127 4785 2128 4788 2131 4789 2134 4792 2135 4795 2136 4796 2137 4797 2138 4798 2139 4802 2140 4805 2143 4808 2144 4809 2145 4810 2146 4811 2147 4815 2148 4819 2152 4822 2153 4828 2155 4829 2156 4830 2157 4835 2163 4836 2164 4842 2165 4848 2167 4849 2168 4850 2169 4854 2173 4857 2174 4858 2175 4861 2178 4864 2179 4865 2180 4866 2181 4869 2185 4870 2186 4871 2187 4877 2188 4878 2189 4883 2196 4884 2197 4890 2198 4896 2199 4902 2201 4903 2202 4904 2203 4907 2206 4910 2207 4911 2208 4912 2209 4915 2212 4921 2213 4922 2214 4924 2216 4925 2217 4928 2220 4929 2221 4932 2224 4933 2225 4934 2226 4936 2228 4937 2229 4938 2230 4941 2233 4947 2234 4949 2237 4950 2238 4951 2239 4952 2240 4956 2241 4960 2245 4963 2249 4964 2250 4965 2251 4966 2252 4967 2253 4968 2254 4971 2258 4972 2259 4978 2260 4984 2261 4985 2262 4986 2263 4989 2267 4990 2268 4991 2269 4997 2270 4998 2272 5001 2273 5002 2274 5005 2277 5008 2278 5009 2279 5014 2284 5015 2285 5021 2286 5027 2288 5028 2289 5034 2291 5042 2295 5043 2296 5046 2299 5047 2300 5050 2303 5051 2304 5054 2307 5055 2308 5058 2311 5059 2312 5060 2313 5062 2315 5063 2316 5064 2317 5065 2318 5073 2325 5074 2326 5076 2327 5077 2328 5078 2329 5079 2328 5081 2332 5082 2333 5083 2334 5084 2335 5087 2338 5088 2339 5089 2340 5090 2341 5092 2343 5093 2344 5096 2345 5100 2349 5103 2350 5104 2351 5105 2352 5106 2353 5107 2354 5110 2357 5111 2358 5112 2359 5113 2360 5116 2363 5117 2364 5120 2369 5121 2370 5122 2371 5125 2373 5131 2374 5133 2377 5139 2378 5145 2379 5147 2382 5148 2383 5154 2391 5155 2392 5157 2394 5158 2395 5161 2397 5162 2398 5163 2399 5169 2508 5170 2509 5171 2510 5172 2513 5174 2520 5175 2521 5176 2522 5177 2523 5178 2524 5179 2525 5180 2526 5181 2527 5182 2528 5183 2521 5184 2520 5186 2533 5187 2534 5188 2536 5190 2538 5199 2543 5200 2544 5202 2546 5203 2547 5204 2548 5205 2549 5206 2550 5207 2551 5208 2553 5209 2554 5210 2555 5211 2556 5212 2557 5213 2558 5214 2559 5215 2560 5216 2561 5217 2562 5218 2553 5219 2565 5220 2567 5223 2568 5227 2569 5229 2570 5230 2571 5231 2572 5232 2573 5233 2574 5234 2575 5235 2569 5239 2568 5244 2584 5245 2585 5251 2586 5252 2587 5253 2588 5254 2589 5255 2591 5258 2593 5259 2594 5260 2595 5261 2596 5262 2597 5263 2598 5265 2600 5266 2601 5267 2602 5271 2606 5272 2607 5273 2608 5276 2611 5277 2612 5279 2614 5281 2615 5282 2616 5283 2617 5284 2618 5285 2619 5286 2620 5287 2621 5288 2622 5289 2614 5291 2625 5292 2626 5294 2628 5295 2629 5298 2632 5307 2706 5308 2707 5309 2708 5310 2711 5313 2713 5314 2714 5315 2715 5316 2716 5317 2717 5318 2718 5319 2719 5321 2720 5322 2719 5324 2724 5325 2725 5335 2724 5337 2729 5338 2730 5342 2733 5343 2734 5344 2733 5346 2738 5347 2739 5365 2740 5367 2741 5368 2743 5371 2744 5374 2745 5379 2748 5382 2749 5386 2753 5387 2754 5397 2755 5398 2756 5399 2757 5400 2758 5403 2761 5404 2762 5421 2763 5425 2767 5426 2768 5427 2769 5429 2771 5432 2772 5435 2775 5437 2776 5438 2777 5439 2778 5443 2784 5444 2785 5445 2786 5448 2789 5450 2791 5451 2792 5452 2793 5455 2796 5456 2797 5457 2798 5459 2800 5460 2801 5462 2803 5482 2806 5483 2803 5485 2811 5486 2812 5492 2814 5493 2815 5496 2818 5498 2819 5502 2820 5507 2822 5508 2823 5511 2826 5513 2827 5514 2828 5521 2832 5522 2833 5523 2834 5525 2836 5526 2837 5536 2838 5539 2841 5545 2842 5547 2844 5548 2845 5549 2846 5553 2850 5554 2846 5556 2854 5557 2855 5559 2857 5560 2858 5566 2860 5567 2861 5568 2862 5569 2863 5573 2867 5574 2863 5576 2872 5577 2873 5578 2874 5580 2876 5581 2877 5584 2880 5589 2881 5590 2882 5591 2883 5596 2885 5597 2886 5598 2887 5618 2890 5622 2894 5625 2897 5626 2898 5627 2899 5628 2900 5629 2902 5630 2903 5631 2904 5632 2905 5633 2906 5634 2907 5635 2908 5636 2909 5637 2910 5638 2911 5639 2912 5640 2913 5641 2916 5644 2920 5645 2921 5656 2922 5657 2924 5663 2925 5664 2924 5665 2926 5666 2924 5667 2927 5668 2924 5669 2928 5670 2924 5672 2931 5675 2934 5676 2935 5682 2936 5688 2937 5691 2938 5693 2940 5694 2941 5697 2944 5701 2946 5704 2947 5706 2949 5712 2953 5713 2954 5714 2955 5715 2956 5737 2960 5738 2961 5739 2962 5740 2963 5762 2967 5763 2968 5768 2975 5769 2976 5770 2977 5773 2980 5776 2982 5779 2983 5783 2987 5785 2988 5788 2993 5789 2994 5790 2995 5792 2997 5793 2998 5794 2999 5804 3000 5807 3003 5812 3004 5813 3005 5814 3006 5815 3007 5816 3008 5820 3009 5821 3010 5822 3011 5826 3015 5828 3017 5829 3018 5830 3019 5833 3022 5839 3024 5842 3025 5843 3026 5847 3030 5848 3031 5850 3033 5851 3034 5852 3035 5857 3040 5859 3042 5860 3043 5863 3044 5867 3048 5868 3049 5871 3052 5872 3053 5875 3056 5876 3057 5877 3058 5878 3057 5880 3061 5881 3062 5883 3064 5884 3065 5885 3066 5889 3070 5906 3072 5907 3073 5908 3074 5909 3075 5913 3079 5931 3083 5932 3084 5933 3085 5936 3088 5937 3089 5940 3092 5941 3093 5942 3094 5946 3150 5947 3151 5948 3150 5950 3155 5951 3156 5952 3157 5953 3158 5954 3159 5955 3160 5956 3161 5957 3162 5958 3163 5959 3164 5960 3165 5961 3166 5963 3168 5964 3169 5973 3156 5975 3172 5976 3173 5980 3178 5981 3179 5982 3180 5983 3181 5987 3187 5988 3188 5994 3190 5995 3191 5998 3194 6004 3195 6005 3196 6006 3197 6007 3198 6008 3199 6009 3200 6013 3201 6016 3203 6022 3204 6028 3205 6034 3206 6037 3210 6038 3211 6044 3212 6050 3214 6051 3215 6054 3218 6060 3219 6061 3220 6062 3221 6063 3222 6064 3223 6065 3224 6066 3225 6072 3229 6073 3230 6079 3231 6085 3233 6086 3234 6089 3237 6097 3239 6098 3240 6101 3243 6102 3244 6103 3245 6104 3246 6105 3247 6109 3248 6115 3253 6116 3254 6122 3255 6128 3256 6130 3258 6131 3259 6134 3262 6135 3263 6136 3264 6137 3265 6138 3266 6144 3270 6145 3271 6146 3272 6152 3274 6155 3275 6158 3278 6160 3280 6161 3281 6162 3282 6165 3285 6166 3286 6168 3288 6169 3289 6173 3293 6177 3297 6178 3298 6181 3301 6182 3302 6185 3305 6186 3306 6189 3309 6190 3310 6193 3313 6194 3314 6197 3317 6198 3318 6199 3319 6200 3320 6206 3322 6209 3323 6212 3324 6216 3328 6221 3382 6222 3383 6223 3384 6225 3386 6226 3387 6227 3388 6228 3389 6231 3392 6234 3396 6235 3397 6236 3398 6240 3416 6243 3419 6244 3420 6245 3421 6251 3423 6252 3424 6254 3425 6261 3428 6266 3432 6267 3433 6294 3432 6296 3437 6297 3438 6299 3440 6300 3441 6302 3442 6303 3443 6304 3445 6309 3447 6314 3453 6315 3454 6316 3455 6322 3456 6327 3459 6330 3463 6331 3464 6333 3466 6334 3467 6335 3468 6336 3469 6337 3470 6339 3471 6340 3472 6341 3473 6356 3474 6358 3476 6359 3477 6362 3480 6364 3482 6365 3483 6368 3486 6369 3487 6384 3488 6385 3489 6386 3490 6388 3492 6389 3493 6394 3762 6396 3768 6397 3769 6399 3770 6400 3771 6402 3773 6403 3774 6406 3777 6408 3779 6409 3780 6410 3781 6411 3782 6412 3783 6414 3785 6415 3786 6418 3789 6422 3790 6423 3791 6427 3795 6428 3796 6430 3797 6432 3799 6433 3800 6438 3802 6445 3806 6446 3807 6450 3812 6451 3813 6452 3814 6453 3815 6454 3816 6457 3819 6463 3820 6464 3822 6467 3823 6470 3826 6474 3869 6476 3871 6477 3872 6480 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/language.rivet", 177, "rivet/text.rivet", 804, "rules.rivet", 947, "look.rivet", 1455, "rivet/hits.rivet", 1605, "body.rivet", 1666, "rivet/note.rivet", 1868, "items.rivet", 1882, "hall.rivet", 2503, "sounds.rivet", 2633, "foes.rivet", 2659, "guns.rivet", 3139, "rivet/round.rivet", 3381, "waves.rivet", 3400, "hands.rivet", 3496, "melee.rivet", 3754, "main.rivet", 3865}, debug.info(1, "l") - 17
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

local function rivet_go(m: any, from: number, to: number, place: string, ...)
	if not m[from][to] then
		error(`{place} can't go from {m.names[from]} to {m.names[to]}: {m.ways[from]}`, 2)
	end
end

local rivet_goes_Mind = {
	names = { "Walk", "WindUp", "Aim", "Stagger", "Broken" },
	ways = {
		"Walk goes to WindUp, Aim, Stagger or Broken",
		"WindUp goes to Walk, Stagger or Broken",
		"Aim goes to Walk, Stagger or Broken",
		"Stagger goes to Stagger, Walk or Broken",
		"Broken is an end: it goes nowhere",
	},
	{ [2] = true, [3] = true, [4] = true, [5] = true },
	{ [1] = true, [4] = true, [5] = true },
	{ [1] = true, [4] = true, [5] = true },
	{ [4] = true, [1] = true, [5] = true },
	{},
}

local rivet_goes_Stage = {
	names = { "Break", "Fight", "Lost" },
	ways = {
		"Break goes to Break or Fight",
		"Fight goes to Break or Lost",
		"Lost goes to Break",
	},
	{ [1] = true, [2] = true },
	{ [1] = true, [3] = true },
	{ [1] = true },
}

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
	rivet_set(), -- Smith.best_wave
	rivet_set(), -- Smith.coins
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

local rivet_names_Kind = {"Sword", "Axe", "Mace", "Pistol", "Rifle", "PistolMag", "RifleMag", "Scrap"}
local rivet_names_Hand = {"Left", "Right"}
local rivet_names_Slot = {"LeftHip", "RightHip", "Back"}
local rivet_names_Place = {"Loose", "Held", "Stowed", "Flying"}

local function rivet_Item_kind(i: Instance): any
	local v = i:GetAttribute("kind")
	local c = if type(v) == "string" then table.find(rivet_names_Kind, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 7
end

local function rivet_Item_place(i: Instance): any
	local v = i:GetAttribute("place")
	local c = if type(v) == "string" then table.find(rivet_names_Place, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Item_hand(i: Instance): any
	local v = i:GetAttribute("hand")
	local c = if type(v) == "string" then table.find(rivet_names_Hand, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 1
end

local function rivet_Item_both(i: Instance): any
	local v = i:GetAttribute("both")

	if type(v) == "boolean" then
		return v
	end

	return false
end

local function rivet_Item_slot(i: Instance): any
	local v = i:GetAttribute("slot")
	local c = if type(v) == "string" then table.find(rivet_names_Slot, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Item_rounds(i: Instance): any
	local v = i:GetAttribute("rounds")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Item_loaded(i: Instance): any
	local v = i:GetAttribute("loaded")

	if type(v) == "boolean" then
		return v
	end

	return false
end

local function rivet_Item_chambered(i: Instance): any
	local v = i:GetAttribute("chambered")

	if type(v) == "boolean" then
		return v
	end

	return false
end

local function rivet_RackSpot_kind(i: Instance): any
	local v = i:GetAttribute("kind")
	local c = if type(v) == "string" then table.find(rivet_names_Kind, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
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

local function rivet_is_Character(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local Mind_Walk = table.freeze({"Walk"})
local Mind_Broken = table.freeze({"Broken"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_wears_headset = Instance.new("RemoteEvent")
remote_wears_headset.Name = "wears_headset"
remote_wears_headset.Parent = rivet_remotes
local remote_buzz = Instance.new("RemoteEvent")
remote_buzz.Name = "buzz"
remote_buzz.Parent = rivet_remotes
local remote_recoil = Instance.new("RemoteEvent")
remote_recoil.Name = "recoil"
remote_recoil.Parent = rivet_remotes
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_standing = Instance.new("RemoteEvent")
remote_synced_standing.Name = "synced_standing"
remote_synced_standing.Parent = rivet_remotes
local remote_synced_stage = Instance.new("RemoteEvent")
remote_synced_stage.Name = "synced_stage"
remote_synced_stage.Parent = rivet_remotes
local remote_input_Body_grip_left = Instance.new("RemoteEvent")
remote_input_Body_grip_left.Name = "input Body.grip_left"
remote_input_Body_grip_left.Parent = rivet_remotes
local remote_input_Body_grip_right = Instance.new("RemoteEvent")
remote_input_Body_grip_right.Name = "input Body.grip_right"
remote_input_Body_grip_right.Parent = rivet_remotes
local remote_input_Body_trigger_left = Instance.new("RemoteEvent")
remote_input_Body_trigger_left.Name = "input Body.trigger_left"
remote_input_Body_trigger_left.Parent = rivet_remotes
local remote_input_Body_trigger_right = Instance.new("RemoteEvent")
remote_input_Body_trigger_right.Name = "input Body.trigger_right"
remote_input_Body_trigger_right.Parent = rivet_remotes
local remote_input_Body_eject_left = Instance.new("RemoteEvent")
remote_input_Body_eject_left.Name = "input Body.eject_left"
remote_input_Body_eject_left.Parent = rivet_remotes
local remote_input_Body_eject_right = Instance.new("RemoteEvent")
remote_input_Body_eject_right.Name = "input Body.eject_right"
remote_input_Body_eject_right.Parent = rivet_remotes
local remote_input_Body_reload = Instance.new("RemoteEvent")
remote_input_Body_reload.Name = "input Body.reload"
remote_input_Body_reload.Parent = rivet_remotes
local remote_input_Body_poses = Instance.new("RemoteEvent")
remote_input_Body_poses.Name = "input Body poses"
remote_input_Body_poses.Parent = rivet_remotes
local remote_input_Body_poses_stream = Instance.new("UnreliableRemoteEvent")
remote_input_Body_poses_stream.Name = "input Body poses~"
remote_input_Body_poses_stream.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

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

local remote_wears_headset_limit = rivet_limit(2)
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

	function rivet_pack.buzz(a1, a2)
		local out, at = buffer.create(9), 0
		buffer.writeu8(out, at, a1)
		buffer.writef64(out, at + 1, a2)
		return out
	end

	function rivet_pack.recoil(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.synced_standing(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_stage(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Break" then 0 elseif c1 == "Fight" then 1 else 2)
		at += 1

		if c1 == "Break" then
			at = int(at, a1[2])
			buffer.writef64(out, at, a1[3])
			at += 8
		elseif c1 == "Fight" then
			at = int(at, a1[2])
		elseif c1 == "Lost" then
			at = int(at, a1[2])
			buffer.writef64(out, at, a1[3])
			at += 8
		end

		return taken(at)
	end
end

local function rivet_heard(actions: { any }, sure: RemoteEvent?, stream: UnreliableRemoteEvent?)
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }

	-- The heads and hands the server hears, in the order a client sends
	-- them, and where each is before its client sent one: from the
	-- character, the head over its root and the hands before it.
	local tracked = {}

	for _, a in actions do
		if a[2] == "Pose" and a[3] ~= nil then
			table.insert(tracked, a)
		end
	end

	heard.tracked = tracked

	heard.sure = sure

	local function root_of(player)
		local c = player.Character
		local root = c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
		return if root ~= nil and root:IsA("BasePart") then root else nil
	end

	local function head_of(player, root)
		local h = player.Character and player.Character:FindFirstChild("Head")
		return if h ~= nil and h:IsA("BasePart") then h.CFrame else root.CFrame * CFrame.new(0, 1.5, 0)
	end

	local function resting(player, track)
		local root = root_of(player)

		if root == nil then
			return CFrame.identity
		end

		local head = head_of(player, root)

		if track == "Head" then
			return head
		end

		return head * CFrame.new(if track == "LeftHand" then -1 else 1, -1.5, -1)
	end

	heard.resting = resting

	local named = {}

	for _, a in actions do
		named[a[1]] = a
	end

	local function fresh(player)
		local t = {}

		for _, a in actions do
			if a[3] == "changes" and a[2] ~= "Pose" then
				t[a[1]] = rest[a[2]]
			end
		end

		setmetatable(t, {
			__index = function(_, k)
				local a = named[k]
				return if a ~= nil and a[2] == "Pose" then resting(player, a[4]) else nil
			end,
		})

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh(player)
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = rivet_ring
		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if kind == "Pose" then
			heard[n] = { StateChanged = event() }
			continue
		end

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v)
			if not allowed(player) then
				return
			elseif kind == "Bool" then
				if type(v) ~= "boolean" then
					return
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh(player)
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" then
				if v then
					noted(player, pressed)
					s.Pressed.fire(player)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	-- A client's heads and hands, numbered so an older one that arrives
	-- late changes nothing: each a finite CFrame, the head pulled back to
	-- its reach of the character's root and each hand to its reach of the
	-- head. All are dropped while the player has no character.
	local numbers = {}

	local streamed = {}

	local function pulled(cf: CFrame, from: Vector3, reach: number): CFrame
		local d = cf.Position - from

		if vector.magnitude(d) <= reach then
			return cf
		end

		return cf.Rotation + (from + vector.normalize(d) * reach)
	end

	local function took(player, n, ...)
		local last = numbers[player]

		if type(n) ~= "number" or not (n > (last or -math.huge)) or select('#', ...) ~= #tracked then
			return
		end

		local root = root_of(player)

		if root == nil then
			return
		end

		local got = { ... }

		for i = 1, #tracked do
			local v = got[i]

			if typeof(v) ~= "CFrame" then
				return
			end

			local x, y, z, a, b, c, d, e, f, g, h, k = v:GetComponents()

			if (x + y + z + a + b + c + d + e + f + g + h + k) * 0 ~= 0 then
				return
			end
		end

		numbers[player] = n

		local head = nil

		for i, a in tracked do
			if a[4] == "Head" then
				got[i] = pulled(got[i], root.Position, a[5])
				head = got[i]
			end
		end

		head = head or head_of(player, root)

		for i, a in tracked do
			if a[4] ~= "Head" then
				got[i] = pulled(got[i], head.Position, a[5])
			end
		end

		local state = heard.states[player]

		if state == nil then
			state = fresh(player)
			heard.states[player] = state
		end

		for i, a in tracked do
			if rawget(state, a[1]) ~= got[i] then
				state[a[1]] = got[i]
				heard[a[1]].StateChanged.fire(player, got[i])
			end
		end
	end

	if sure ~= nil and stream ~= nil then
		-- With each press, as it goes; between them, at most 30 a second.
		sure.OnServerEvent:Connect(function(player, ...)
			if allowed(player) then
				took(player, ...)
			end
		end)

		stream.OnServerEvent:Connect(function(player, ...)
			local now = os.clock()

			local c = streamed[player]

			if c == nil or now - c[1] >= 1 then
				c = { now, 0 }
				streamed[player] = c
			end

			c[2] += 1

			if c[2] <= 30 then
				took(player, ...)
			end
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
		numbers[player] = nil
		streamed[player] = nil
	end)

	return heard
end

local input_Body = rivet_heard({
	{ "head", "Pose", "changes", "Head", 3 },
	{ "left", "Pose", "changes", "LeftHand", 4 },
	{ "right", "Pose", "changes", "RightHand", 4 },
	{ "grip_left", "Bool", "changes", remote_input_Body_grip_left, nil, 5, 6 },
	{ "grip_right", "Bool", "changes", remote_input_Body_grip_right, nil, 8, 9 },
	{ "trigger_left", "Bool", "presses", remote_input_Body_trigger_left, nil, 11 },
	{ "trigger_right", "Bool", "presses", remote_input_Body_trigger_right, nil, 12 },
	{ "eject_left", "Bool", "presses", remote_input_Body_eject_left, nil, 13 },
	{ "eject_right", "Bool", "presses", remote_input_Body_eject_right, nil, 14 },
	{ "reload", "Bool", "presses", remote_input_Body_reload, nil, 15 },
}, remote_input_Body_poses, remote_input_Body_poses_stream)

rivet_said[2] = {"Body.head.StateChanged", false, "v"}
rivet_said[3] = {"Body.left.StateChanged", false, "v"}
rivet_said[4] = {"Body.right.StateChanged", false, "v"}
rivet_said[5] = {"Body.grip_left.Pressed", false}
rivet_said[6] = {"Body.grip_left.Released", false}
rivet_said[7] = {"Body.grip_left.StateChanged", false, "v"}
rivet_said[8] = {"Body.grip_right.Pressed", false}
rivet_said[9] = {"Body.grip_right.Released", false}
rivet_said[10] = {"Body.grip_right.StateChanged", false, "v"}
rivet_said[11] = {"Body.trigger_left.Pressed", false}
rivet_said[12] = {"Body.trigger_right.Pressed", false}
rivet_said[13] = {"Body.eject_left.Pressed", false}
rivet_said[14] = {"Body.eject_right.Pressed", false}
rivet_said[15] = {"Body.reload.Pressed", false}

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Gun = {
	pistol = { name = "pistol", class = "Sound", id = "rbxassetid://9117399569", props = { Volume = 0.9, RollOffMaxDistance = 160 } },
	rifle = { name = "rifle", class = "Sound", id = "rbxassetid://9118173739", props = { Volume = 1, RollOffMaxDistance = 220 } },
	magazine = { name = "magazine", class = "Sound", id = "rbxassetid://9113104176", props = { Volume = 0.7, RollOffMaxDistance = 40 } },
}

local asset_Steel = {
	swish = { name = "swish", class = "Sound", id = "rbxassetid://9120972444", props = { Volume = 0.6, RollOffMaxDistance = 50 } },
	hit = { name = "hit", class = "Sound", id = "rbxassetid://9116653976", props = { Volume = 0.9, RollOffMaxDistance = 90 } },
	clang = { name = "clang", class = "Sound", id = "rbxassetid://9119072660", props = { Volume = 1, RollOffMaxDistance = 90 } },
	wreck = { name = "wreck", class = "Sound", id = "rbxassetid://9116673678", props = { Volume = 1, RollOffMaxDistance = 140 } },
}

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

local Smith = rivet_saved("Smith", function()
	return {coins = 0, best_wave = 0, owned = {[0] = true, [3] = true}}
end, {
	{"coins", "int", nil},
	{"best_wave", "int", nil},
	{"owned", {key = {cases = {"Sword", "Axe", "Mace", "Pistol", "Rifle", "PistolMag", "RifleMag", "Scrap"}}, set = true}, nil},
}, rivet_dirty)

Smith.remote = rivet_mirror_remote("Smith")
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

local Fighter = rivet_per_player(function()
	return {health = 100, down = false, headset = false, kills = 0}
end, { "health", "down", "headset", "kills" })

rivet_mirror_kind(Fighter, "Fighter", {
	{"health", "number", nil},
	{"down", "bool", nil},
})

local Trails = rivet_per_player(function()
	return {left = {at = Vector3.new(0, 0, 0), time = 0, speed = Vector3.new(0, 0, 0)}, right = {at = Vector3.new(0, 0, 0), time = 0, speed = Vector3.new(0, 0, 0)}}
end, { "left", "right" })

local Grasps = rivet_per_player(function()
	return {left = {item = nil, offset = CFrame.new(), support = nil, slide = nil, slide_from = 0, racked = false}, right = {item = nil, offset = CFrame.new(), support = nil, slide = nil, slide_from = 0, racked = false}, given = {}}
end, { "left", "right", "given" })

rivet_per_player_start()

function rivet_top.rivet_show_Foe(value: number)
	if value == 0 then
		return "Brawler"
	elseif value == 1 then
		return "Bearer"
	else
		return "Gunner"
	end
end

function rivet_top.rivet_show_Hand(value: number)
	if value == 0 then
		return "Left"
	else
		return "Right"
	end
end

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

local players_in: {any} = {}
local players_loading: {any} = {}
rivet_top.players_heard = false
local greeters: {any} = {}

@native function rivet_top.player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		rivet_top.greet(g, player)
	end
end

@native function rivet_top.player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			rivet_top.player_comes(player)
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
		local _1 = players_in
		local _2 = 0

		for _3 = 1, #_1 do
			local p = _1[_3]

			if p ~= player then
				_2 += 1
				_1[_2] = p
			end
		end

		for _3 = #_1, _2 + 1, -1 do
			_1[_3] = nil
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
			rivet_top.player_comes(player)
		else
			rivet_top.player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		rivet_top.player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			rivet_top.player_loads(player)
		end
	end
end

@native function rivet_top.greet(g: {any}, player)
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
		local _4 = greeters
		local _5 = 0

		for _6 = 1, #_4 do
			local x = _4[_6]

			if x ~= g then
				_5 += 1
				_4[_5] = x
			end
		end

		for _6 = #_4, _5 + 1, -1 do
			_4[_6] = nil
		end
	end

	for player, stay in table.clone(g.stays) do
		g.stays[player] = nil
		rivet_life_end(stay)
	end
end

hear_players()

@native function rivet_top.Players_entered(self, heard_, life)
	hear_players()
	local g: {any} = {heard = heard_, stays = {}, live = true}
	table.insert(greeters, g)

	for _, player in table.clone(players_in) do
		rivet_top.greet(g, player)
	end

	life:Connect(rivet_thread("`on` at rivet/players.rivet:145", function()
		rivet_top.drop_greeter(g)
	end, true))
end

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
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
	local _7 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _7[1], _7[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

@native function rivet_top.short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _8 = math.floor(math.abs(n))
	if _8 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _8)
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
	local _9 = rivet_tuple(2, rivet_top.ordinal_parts(rivet_top.ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _9[1], _9[2]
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

function rivet_top.Kind_weapons()
	return {0, 1, 2, 3, 4}
end

@native local function Kind_name(self: number)
	if self == 0 then
		return "Sword"
	elseif self == 1 then
		return "Axe"
	elseif self == 2 then
		return "Mace"
	elseif self == 3 then
		return "Pistol"
	elseif self == 4 then
		return "Rifle"
	elseif self == 5 then
		return "Pistol magazine"
	elseif self == 6 then
		return "Rifle magazine"
	else
		return "Scrap"
	end
end

@native local function Kind_price(self: number)
	if self == 0 or self == 3 then
		return 0
	elseif self == 1 then
		return 60
	elseif self == 2 then
		return 120
	elseif self == 4 then
		return 200
	else
		return 0
	end
end

local function Kind_weight(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 1.6
	elseif self == 2 then
		return 2.4
	elseif self == 3 then
		return 0.6
	elseif self == 4 then
		return 2
	elseif self == 5 or self == 6 then
		return 0.2
	else
		return 1.5
	end
end

@native function rivet_top.Kind_is_blade(self: number)
	return self == 0 or self == 1 or self == 2
end

@native local function Kind_is_gun(self: number)
	return self == 3 or self == 4
end

local function Kind_magazine(self: number)
	if self == 3 then
		return 5
	elseif self == 4 then
		return 6
	else
		return nil
	end
end

@native local function Kind_rounds(self: number)
	if self == 3 or self == 5 then
		return 12
	elseif self == 4 or self == 6 then
		return 20
	else
		return 0
	end
end

function rivet_top.Kind_shot_damage(self: number)
	if self == 3 then
		return 26
	elseif self == 4 then
		return 42
	else
		return 0
	end
end

function rivet_top.Kind_edge(self: number)
	if self == 0 then
		return 0.4, 3.8
	elseif self == 1 then
		return 2.2, 3
	elseif self == 2 then
		return 2.3, 3.1
	else
		return 0, 0
	end
end

function rivet_top.Kind_swing_damage(self: number)
	if self == 0 then
		return 1.5, 45
	elseif self == 1 then
		return 2.1, 60
	elseif self == 2 then
		return 2.6, 70
	else
		return 0, 0
	end
end

function rivet_top.Kind_support(self: number)
	if self == 0 or self == 1 or self == 2 then
		return Vector3.new(0, 0, 0.55)
	elseif self == 4 then
		return Vector3.new(0, -0.25, -1.7)
	else
		return nil
	end
end

function rivet_top.Kind_muzzle(self: number)
	if self == 3 then
		return Vector3.new(0, 0.3, -1)
	elseif self == 4 then
		return Vector3.new(0, 0.2, -2.9)
	else
		return Vector3.new(0, 0, 0)
	end
end

function rivet_top.Kind_well(self: number)
	if self == 3 then
		return Vector3.new(0, -0.5, 0.05)
	elseif self == 4 then
		return Vector3.new(0, -0.45, -0.7)
	else
		return Vector3.new(0, 0, 0)
	end
end

function rivet_top.Kind_slide(self: number)
	if self == 3 then
		return Vector3.new(0, 0.3, 0.3)
	elseif self == 4 then
		return Vector3.new(0, 0.3, 0.35)
	else
		return Vector3.new(0, 0, 0)
	end
end

@native local function Kind_fits(self: number, slot: number)
	if slot == 0 or slot == 1 then
		return self == 0 or self == 1 or self == 3
	else
		return self == 4 or self == 2 or self == 0
	end
end

local function Hand_other(self: number)
	return if self == 0 then 1 else 0
end

function rivet_top.Slot_spot(self: number)
	if self == 0 then
		return CFrame.new(-1.1, -0.9, -0.1) * CFrame.Angles(math.rad(-80), 0, 0)
	elseif self == 1 then
		return CFrame.new(1.1, -0.9, -0.1) * CFrame.Angles(math.rad(-80), 0, 0)
	else
		return CFrame.new(0, 0.6, 0.75) * CFrame.Angles(math.rad(-60), 0, math.rad(35))
	end
end

function rivet_top.Foe_health(self: number)
	if self == 0 then
		return 80
	elseif self == 1 then
		return 120
	else
		return 60
	end
end

function rivet_top.Foe_speed(self: number)
	if self == 0 then
		return 9
	elseif self == 1 then
		return 6.5
	else
		return 7.5
	end
end

@native function rivet_top.Foe_strike(self: number)
	if self == 0 then
		return 14
	elseif self == 1 then
		return 20
	else
		return 12
	end
end

function rivet_top.Foe_reward(self: number)
	if self == 0 then
		return 5
	elseif self == 1 then
		return 8
	else
		return 7
	end
end

function rivet_top.Foe_range(self: number)
	if self == 0 or self == 1 then
		return 4.5
	else
		return 30
	end
end

@native local function segment_gap(a0: vector, a1: vector, b0: vector, b1: vector)
	local d1: vector = a1 - a0
	local d2: vector = b1 - b0
	local r: vector = a0 - b0
	local a: number = vector.dot(d1, d1)
	local e: number = vector.dot(d2, d2)
	local f: number = vector.dot(d2, r)
	local s: number = 0
	local t: number = 0

	if a <= 1e-9 and e <= 1e-9 then
		return vector.magnitude(r)
	end

	if a <= 1e-9 then
		t = math.clamp(f / e, 0, 1)
	else
		local c: number = vector.dot(d1, r)

		if e <= 1e-9 then
			s = math.clamp(-c / a, 0, 1)
		else
			local b: number = vector.dot(d1, d2)
			local denom: number = a * e - b * b

			if denom > 1e-9 then
				s = math.clamp((b * f - c * e) / denom, 0, 1)
			end

			t = (b * s + f) / e

			if t < 0 then
				t = 0
				s = math.clamp(-c / a, 0, 1)
			elseif t > 1 then
				t = 1
				s = math.clamp((b - c) / a, 0, 1)
			end
		end
	end

	return vector.magnitude(a0 + d1 * s - (b0 + d2 * t))
end

@native function rivet_top.point_gap(p: vector, a: vector, b: vector)
	return segment_gap(p, p, a, b)
end

function rivet_top.one_hand(hand: CFrame)
	return hand
end

local function two_hands(kind: number, main: CFrame, other: vector)
	local support: vector = rivet_top.Kind_support(kind)

	if support == nil then
		return main
	end

	local main_Position: vector = main.Position
	local toward: vector = other - main_Position

	if vector.magnitude(toward) < 0.05 then
		return main
	end

	local along: vector = if support.Z < 0 then vector.normalize(toward) else -vector.normalize(toward)
	return CFrame.lookAt(main_Position, main_Position + along, main.UpVector)
end

local function follow(was: CFrame, to: CFrame, weight: number, dt: number)
	local t: number = math.clamp(1 - math.exp(-dt * 30 / weight), 0, 1)
	local was_Position: vector = was.Position
	local at: vector = was_Position + (to.Position - was_Position) * t
	local was_LookVector: vector = was.LookVector
	local look: vector = was_LookVector + (to.LookVector - was_LookVector) * t
	local was_UpVector: vector = was.UpVector
	local up: vector = was_UpVector + (to.UpVector - was_UpVector) * t

	if vector.magnitude(look) < 0.01 then
		return to
	end

	return CFrame.lookAt(at, at + look, up)
end

@native function rivet_top.edge_of(kind: number, at: CFrame)
	local from: number, to: number = rivet_top.Kind_edge(kind)
	return at * Vector3.new(0, 0, -from), at * Vector3.new(0, 0, -to)
end

@native local function blow(kind: number, speed: number, stab: boolean)
	local per: number, most: number = rivet_top.Kind_swing_damage(kind)

	if speed < 9 then
		return 0
	end

	local done: number = (speed - 9) * per * (if stab then 1.5 else 1)
	return math.min(done, most)
end

@native local function is_stab(kind: number, before: CFrame, after: CFrame)
	local moved: vector = after.Position - before.Position

	if vector.magnitude(moved) < 0.05 or kind ~= 0 then
		return false
	end

	return vector.dot(vector.normalize(moved), after.LookVector) >= 0.8
end

function rivet_top.speed_of(before: vector, after: vector, seconds: number)
	if seconds <= 0 then
		return Vector3.new(0, 0, 0)
	end

	return (after - before) / math.max(seconds, 0.016666666666666666)
end

@native function rivet_top.blocks(edge_from: vector, edge_to: vector, from: vector, to: vector)
	return segment_gap(edge_from, edge_to, from, to) <= 0.6
end

local function on_shield(at: vector, facing: vector, from: vector)
	local toward: vector = Vector3.new(from.X - at.X, 0, from.Z - at.Z)

	if vector.magnitude(toward) < 0.01 then
		return true
	end

	return vector.dot(vector.normalize(toward), vector.normalize(Vector3.new(facing.X, 0, facing.Z))) > 0.35
end

@native local function wave_of(wave: number, players: number)
	local more: number = 1 + 0.5 * math.max(players - 1, 0)
	local _10 = math.floor((2 + wave) * more)
	if _10 * 0 ~= 0 then rivet_whole("math.floor") end
	local brawlers: number = _10
	local gunners: number

	if wave >= 2 then
		local _11 = math.floor(wave / 2 * more)
		if _11 * 0 ~= 0 then rivet_whole("math.floor") end
		gunners = _11
	else
		gunners = 0
	end

	local bearers: number

	if wave >= 3 then
		local _12 = math.floor((wave - 1) / 2 * more)
		if _12 * 0 ~= 0 then rivet_whole("math.floor") end
		bearers = _12
	else
		bearers = 0
	end

	local out: {any} = {}

	for _ = 1, brawlers do
		table.insert(out, 0)
	end

	for _ = 1, bearers do
		table.insert(out, 1)
	end

	for _ = 1, gunners do
		table.insert(out, 2)
	end

	return out
end

local function ammo_text(chambered: boolean, rounds: number, loaded: boolean)
	local chamber_: string = if chambered then "+1" else ""

	if not loaded then
		return "no magazine" .. chamber_
	end

	return `{rounds}{chamber_}`
end

@native local function coins_text(coins: number)
	return rivet_top.count(coins, "coin", nil, 13)
end

rivet_top.SOOT = Color3.fromRGB(38, 34, 32)
local IRON: Color3 = Color3.fromRGB(78, 76, 80)
rivet_top.RUST = Color3.fromRGB(132, 72, 44)
local STEEL: Color3 = Color3.fromRGB(176, 182, 190)
local BRASS: Color3 = Color3.fromRGB(196, 150, 64)
local EMBER: Color3 = Color3.fromRGB(255, 120, 40)
local WOOD: Color3 = Color3.fromRGB(110, 74, 44)
rivet_top.LEATHER = Color3.fromRGB(70, 44, 30)
rivet_top.SKIN = Color3.fromRGB(226, 186, 150)
rivet_top.GHOST = Color3.fromRGB(150, 210, 255)
local PANEL: Color3 = Color3.fromRGB(18, 20, 24)
local LIGHT: Color3 = Color3.fromRGB(236, 232, 224)
rivet_top.HURT = Color3.fromRGB(230, 70, 60)
rivet_top.GOOD = Color3.fromRGB(120, 220, 120)

local function piece(model, name: string, size: vector, at: CFrame, color: Color3, material)
	local _13 = Instance.new("Part")
	_13.Name = name
	_13.Size = size
	_13.CFrame = at
	_13.Color = color
	_13.Material = material
	_13.Anchored = true
	_13.CanCollide = false
	_13.CanTouch = false
	_13.CanQuery = false
	_13.Parent = model
	return _13
end

function rivet_top.ball(model, name: string, size: number, at: vector, color: Color3, material)
	local part = piece(model, name, Vector3.new(size, size, size), CFrame.new(at), color, material)
	part.Shape = Enum.PartType.Ball
	return part
end

@native function rivet_top.item_model(kind: number)
	local model = Instance.new("Model")
	model.Name = Kind_name(kind)
	local grip_ = piece(model, "Grip", Vector3.new(0.3, 0.3, 0.3), CFrame.new(0, 0, 0), rivet_top.LEATHER, Enum.Material.Fabric)
	grip_.Transparency = 1
	model.PrimaryPart = grip_

	if kind == 0 then
		piece(model, "Handle", Vector3.new(0.28, 0.28, 0.9), CFrame.new(0, 0, 0.05), rivet_top.LEATHER, Enum.Material.Fabric)
		piece(model, "Guard", Vector3.new(1.2, 0.2, 0.25), CFrame.new(0, 0, -0.45), BRASS, Enum.Material.Metal)
		piece(model, "Blade", Vector3.new(0.12, 0.45, 3.4), CFrame.new(0, 0, -2.15), STEEL, Enum.Material.Metal)
		rivet_top.ball(model, "Pommel", 0.35, Vector3.new(0, 0, 0.6), BRASS, Enum.Material.Metal)
	elseif kind == 1 then
		piece(model, "Handle", Vector3.new(0.25, 0.25, 3.3), CFrame.new(0, 0, -1.1), WOOD, Enum.Material.Wood)
		piece(model, "Head", Vector3.new(0.2, 1.3, 0.9), CFrame.new(0, 0.45, -2.6), STEEL, Enum.Material.Metal)
		piece(model, "Back", Vector3.new(0.3, 0.4, 0.5), CFrame.new(0, -0.25, -2.6), IRON, Enum.Material.Metal)
	elseif kind == 2 then
		piece(model, "Handle", Vector3.new(0.26, 0.26, 2.6), CFrame.new(0, 0, -0.8), WOOD, Enum.Material.Wood)
		rivet_top.ball(model, "Head", 1.15, Vector3.new(0, 0, -2.7), IRON, Enum.Material.Metal)
		piece(model, "Spikes", Vector3.new(1.5, 0.3, 0.3), CFrame.new(0, 0, -2.7), STEEL, Enum.Material.Metal)
		piece(model, "Spikes2", Vector3.new(0.3, 1.5, 0.3), CFrame.new(0, 0, -2.7), STEEL, Enum.Material.Metal)
	elseif kind == 3 then
		piece(model, "Handle", Vector3.new(0.28, 0.75, 0.38), CFrame.new(0, -0.2, 0.05) * CFrame.Angles(math.rad(-12), 0, 0), IRON, Enum.Material.Metal)
		piece(model, "Slide", Vector3.new(0.3, 0.32, 1.3), CFrame.new(0, 0.3, -0.35), STEEL, Enum.Material.Metal)
		piece(model, "Sight", Vector3.new(0.08, 0.1, 0.08), CFrame.new(0, 0.5, -0.9), EMBER, Enum.Material.Neon)
	elseif kind == 4 then
		piece(model, "Stock", Vector3.new(0.3, 0.6, 1.1), CFrame.new(0, -0.05, 0.75), WOOD, Enum.Material.Wood)
		piece(model, "Handle", Vector3.new(0.26, 0.6, 0.3), CFrame.new(0, -0.3, 0.05), IRON, Enum.Material.Metal)
		piece(model, "Body", Vector3.new(0.32, 0.45, 2), CFrame.new(0, 0.15, -0.8), IRON, Enum.Material.Metal)
		piece(model, "Barrel", Vector3.new(0.14, 0.14, 1.4), CFrame.new(0, 0.2, -2.3), STEEL, Enum.Material.Metal)
		piece(model, "Foregrip", Vector3.new(0.26, 0.5, 0.4), CFrame.new(0, -0.25, -1.7), WOOD, Enum.Material.Wood)
		piece(model, "Sight", Vector3.new(0.08, 0.12, 0.08), CFrame.new(0, 0.46, -2.8), EMBER, Enum.Material.Neon)
	elseif kind == 5 or kind == 6 then
		local tall: number = if kind == 6 then 0.9 else 0.65
		piece(model, "Body", Vector3.new(0.24, tall, 0.32), CFrame.new(0, 0, 0), IRON, Enum.Material.Metal)
		piece(model, "Rounds", Vector3.new(0.16, 0.08, 0.24), CFrame.new(0, tall / 2, 0), BRASS, Enum.Material.Metal)
	else
		piece(model, "Plate", Vector3.new(1.2, 0.8, 1.6), CFrame.new(0, 0, 0), rivet_top.RUST, Enum.Material.CorrodedMetal)
	end

	return model
end

function rivet_top.foe_model(foe: number)
	local model = Instance.new("Model")
	model.Name = rivet_top.rivet_show_Foe(foe)
	local color: Color3

	if foe == 0 then
		color = rivet_top.RUST
	elseif foe == 1 then
		color = IRON
	else
		color = BRASS
	end

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Parent = model
	model.PrimaryPart = root

	local function solid(name: string, size: vector, at: CFrame, c: Color3, material)
		local _14 = Instance.new("Part")
		_14.Name = name
		_14.Size = size
		_14.CFrame = at
		_14.Color = c
		_14.Material = material
		_14.Anchored = true
		_14.CanCollide = false
		_14.CanTouch = false
		_14.Parent = model
		return _14
	end

	solid("LeftLeg", Vector3.new(0.7, 1.4, 0.7), CFrame.new(-0.6, 0.7, 0), IRON, Enum.Material.Metal)
	solid("RightLeg", Vector3.new(0.7, 1.4, 0.7), CFrame.new(0.6, 0.7, 0), IRON, Enum.Material.Metal)
	solid("Body", Vector3.new(2.4, 2.8, 1.4), CFrame.new(0, 2.8, 0), color, Enum.Material.CorrodedMetal)
	solid("Head", Vector3.new(1.3, 1.2, 1.2), CFrame.new(0, 5.1, 0), color, Enum.Material.Metal)
	solid("Eye", Vector3.new(0.8, 0.25, 0.1), CFrame.new(0, 5.199999999999999, -0.6), EMBER, Enum.Material.Neon)
	solid("Arm", Vector3.new(0.6, 0.6, 2.4), CFrame.new(1.6, 3.2, -0.9), IRON, Enum.Material.Metal)

	if foe == 0 then
		solid("Fist", Vector3.new(0.9, 0.9, 0.9), CFrame.new(1.6, 3.2, -2.2), STEEL, Enum.Material.Metal)
	elseif foe == 1 then
		solid("Shield", Vector3.new(2.6, 3.2, 0.3), CFrame.new(-0.2, 2.8, -1.2), STEEL, Enum.Material.DiamondPlate)
	else
		solid("Gun", Vector3.new(0.4, 0.4, 1.4), CFrame.new(1.6, 3.4, -2.6), PANEL, Enum.Material.Metal)
		solid("Muzzle", Vector3.new(0.3, 0.3, 0.1), CFrame.new(1.6, 3.4, -3.35), EMBER, Enum.Material.Neon)
	end

	return model
end

rivet_top.params = RaycastParams.new()

local function ray(from: vector, to: vector, except: {any})
	rivet_top.params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, rivet_top.params)

	if found == nil then
		return nil
	end

	local found_Instance = found.Instance
	return {part = found_Instance, at = found.Position, normal = found.Normal, player = rivet_top.player_of(found_Instance)}
end

@native function rivet_top.player_of(part)
	local at = part.Parent

	while true do
		local here = at

		if here ~= nil then
			local body = here

			if not body:IsA("Model") then
				body = nil
			end

			if body ~= nil then
				local player = Players:GetPlayerFromCharacter(body)

				if player ~= nil then
					return player
				end
			end

			at = here.Parent
		else
			break
		end
	end

	return nil
end

@native function rivet_top.players_near(at: vector, reach: number, except: {any})
	local near: {any} = {}
	local away: {any} = {}

	for _, player in Players_playing(Players) do
		local body, _15, _16 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_16.Position - at)

		if distance <= reach and _15.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _17(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _17)
	return near
end

Smith.loaded:Connect(rivet_thread("`on` at body.rivet:52", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _18 = Instance.new("Folder")
		_18.Name = "leaderstats"
		_18.Parent = rivet_player
		rivet_board = _18
	end

	do
		local _19 = Instance.new("IntValue")
		_19.Name = "Coins"

		local function _20()
			_19.Value = rivet_it.coins
		end

		rivet_follow(_19, _20, rivet_shows[8])
		_19.Parent = rivet_board
	end

	do
		local _21 = Instance.new("IntValue")
		_21.Name = "Best wave"

		local function _22()
			_21.Value = rivet_it.best_wave
		end

		rivet_follow(_21, _22, rivet_shows[7])
		_21.Parent = rivet_board
	end
end, true))

local function wears_headset(player, worn: boolean)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	fighter.headset = worn
end

remote_wears_headset.OnServerEvent:Connect(function(player, worn)
	if not remote_wears_headset_limit(player) then
		return
	end

	if not (type(worn) == "boolean") then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, worn
	wears_headset(player, worn)
end)

rivet_said[1] = {"wears_headset", false, "v"}

function rivet_top.trail_of(player, hand: number)
	local trails: {any} = Trails.of[player]

	if trails == nil then
		return nil
	end

	return if hand == 0 then trails.left else trails.right
end

function rivet_top.heard(player, hand: number, at: CFrame)
	local trail: {any} = rivet_top.trail_of(player, hand)

	if trail == nil then
		return
	end

	local now: number = os.clock()
	local trail_time: number = trail.time

	if trail_time > 0 and now > trail_time then
		local fresh: vector = rivet_top.speed_of(trail.at, at.Position, now - trail_time)
		trail.speed = trail.speed * 0.3 + fresh * 0.7
	end

	trail.at = at.Position
	trail.time = now
end

input_Body.left.StateChanged:Connect(rivet_thread("`on` at body.rivet:128", function(player, at: CFrame)
	rivet_top.heard(player, 0, at)
end, true, nil, 3))

input_Body.right.StateChanged:Connect(rivet_thread("`on` at body.rivet:132", function(player, at: CFrame)
	rivet_top.heard(player, 1, at)
end, true, nil, 4))

@native function rivet_top.hand_speed(player, hand: number)
	local trail: {any} = rivet_top.trail_of(player, hand)

	if trail == nil then
		return Vector3.new(0, 0, 0)
	end

	if os.clock() - trail.time > 0.2 then
		return Vector3.new(0, 0, 0)
	end

	return trail.speed
end

function rivet_top.pose_of(player, hand: number)
	return if hand == 0 then input_Body.of(player).left else input_Body.of(player).right
end

local hands_folder = Instance.new("Folder")
hands_folder.Name = "Hands"
hands_folder.Parent = workspace
local held_folder = Instance.new("Folder")
held_folder.Name = "Held"
held_folder.Parent = workspace

local function hand_of(player, hand: number)
	local held__: CFrame = rivet_top.pose_of(player, hand)
	local from: vector = input_Body.of(player).head.Position
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return held__
	end

	local hit: {any} = ray(from, held__.Position, {character, hands_folder, held_folder})

	if hit == nil then
		return held__
	end

	local back: vector = vector.normalize(held__.Position - from) * 0.15
	return held__.Rotation + (hit.at - back)
end

function rivet_top.hand_part(player, hand: number, parent)
	local _23 = Instance.new("Part")
	_23.Name = player.Name .. " " .. rivet_top.rivet_show_Hand(hand)
	_23.Size = Vector3.new(0.45, 0.35, 0.7)
	_23.Color = rivet_top.SKIN
	_23.Material = Enum.Material.SmoothPlastic
	_23.Anchored = true
	_23.CanCollide = false
	_23.CanQuery = false
	_23.CanTouch = false
	_23.Parent = parent
	return rivet_tag(_23, "HandPart", "owner_id", player.UserId, "hand", rivet_names_Hand[hand + 1])
end

local _24 = rivet_thread("`entered` at body.rivet:187", function(player, stay)
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	local pair = Instance.new("Folder")
	pair.Name = player.Name
	pair.Parent = hands_folder
	rivet_tie({ Disconnect = function() pair:Destroy() end }, stay)
	local left = rivet_top.hand_part(player, 0, pair)
	local right = rivet_top.hand_part(player, 1, pair)

	rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at body.rivet:194", @native function()
		local fighter: {any} = Fighter.of[player]

		if fighter == nil then
			return
		end

		local shown: boolean = not fighter.down and rivet_as_kids(player.Character, rivet_kids_Character, false) ~= nil
		left.Transparency = if shown then 0 else 1
		right.Transparency = if shown then 0 else 1
		left.CFrame = hand_of(player, 0)
		right.CFrame = hand_of(player, 1)
	end, true)), stay)
end, true)

rivet_top.Players_entered(Players, _24, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

function rivet_top.Grasp_empty(self: {any})
	return self.item == nil and self.support == nil and self.slide == nil
end

local holders: {any} = {}
local flights: {any} = {}
local dropped_at: {any} = {}
rivet_top.shop_open = true

function rivet_top.holder_of(item)
	return holders[item]
end

function rivet_top.set_holder(item, player)
	local who = player

	if who ~= nil then
		holders[item] = who
		item:SetAttribute("holder_id", who.UserId)
	else
		holders[item] = nil
		item:SetAttribute("holder_id", 0)
	end
end

@native local function grasp_of(player, hand: number)
	local pair: {any} = Grasps.of[player]

	if pair == nil then
		return nil
	end

	return if hand == 0 then pair.left else pair.right
end

@native local function held(player, hand: number)
	local it: {any}? = grasp_of(player, hand)

	if it ~= nil then
		return it.item
	else
		return nil
	end
end

@native local function make_item(kind: number, at: CFrame)
	local model = rivet_top.item_model(kind)
	model:PivotTo(at)
	model.Parent = workspace
	return rivet_tag(model, "Item", "kind", rivet_names_Kind[kind + 1], "rounds", Kind_rounds(kind), "loaded", Kind_is_gun(kind), "chambered", Kind_is_gun(kind))
end

@native local function root_of(player)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return nil
	end

	local root = character:FindFirstChild("HumanoidRootPart")

	if root ~= nil and not root:IsA("BasePart") then
		root = nil
	end

	if root == nil then
		return nil
	end

	return root.CFrame
end

@native function rivet_top.slot_at(player, slot: number)
	local root: CFrame = root_of(player)

	if root == nil then
		return nil
	end

	return root * rivet_top.Slot_spot(slot)
end

function rivet_top.pouch_at(player)
	local root: CFrame = root_of(player)

	if root == nil then
		return nil
	end

	return root * Vector3.new(0, 1.1, -0.7)
end

@native function rivet_top.stowed(player, slot: number)
	local holders: {any} = holders

	for _, item in rivet_tagged("Item", "Model") do
		if rivet_Item_place(item) == 2 and holders[item] == player and rivet_Item_slot(item) == slot then
			return item
		end
	end

	return nil
end

function rivet_top.point_on(item, local_: vector)
	return item:GetPivot() * local_
end

local function held_frame(item)
	local player = holders[item]

	if player == nil then
		return nil
	end

	local item_hand_: number = rivet_Item_hand(item)
	local grasp: {any} = grasp_of(player, item_hand_)

	if grasp == nil then
		return nil
	end

	local main: CFrame = hand_of(player, item_hand_) * grasp.offset

	if rivet_Item_both(item) then
		return two_hands(rivet_Item_kind(item), main, hand_of(player, Hand_other(rivet_Item_hand(item))).Position)
	end

	return main
end

@native local function take(player, hand: number, item, offset: CFrame)
	local grasp: {any} = grasp_of(player, hand)

	if grasp == nil then
		return
	end

	grasp.item = item
	grasp.offset = offset
	item:SetAttribute("place", rivet_names_Place[1 + 1])
	rivet_top.set_holder(item, player)
	item:SetAttribute("hand", rivet_names_Hand[hand + 1])
	item:SetAttribute("both", false)
	item.Parent = held_folder
	flights[item] = nil
	dropped_at[item] = nil
	local _25 = buffer.create(9)
	buffer.writeu8(_25, 0, hand)
	buffer.writef64(_25, 1, 0.3)
	remote_buzz:FireClient(player, _25)
end

function rivet_top.from_rack(player, hand: number, kind: number, at: CFrame)
	local smith: {any} = Smith.saves[player]

	if smith == nil then
		return
	end

	local _26 = Grasps.of[player]

	if _26 == nil then
		return
	end

	local mine: {any} = _26.given

	if not (smith.owned[kind] ~= nil) then
		if not rivet_top.shop_open then
			remote_tell:FireClient(player, "The rack sells between waves")
			return
		end

		if smith.coins < Kind_price(kind) then
			remote_tell:FireClient(player, `The {rivet_rich(Kind_name(kind))} costs {rivet_rich(coins_text(Kind_price(kind)))}`)
			local _27 = buffer.create(9)
			buffer.writeu8(_27, 0, hand)
			buffer.writef64(_27, 1, 0.1)
			remote_buzz:FireClient(player, _27)
			return
		end

		smith.coins -= Kind_price(kind)
		rivet_show(rivet_shows[8])
		rivet_dirty(Smith, smith)
		smith.owned[kind] = true
		rivet_dirty(Smith, smith)
		remote_tell:FireClient(player, `Bought the {rivet_rich(Kind_name(kind))}`)
	end

	local last = mine[kind]

	if last ~= nil then
		if last.Parent ~= nil and (rivet_Item_place(last) == 1 or rivet_Item_place(last) == 2) and holders[last] == player then
			remote_tell:FireClient(player, `You have the {rivet_rich(Kind_name(kind))} already`)
			return
		end

		last:Destroy()
	end

	local item = make_item(kind, at)
	mine[kind] = item
	take(player, hand, item, CFrame.new())
end

@native function rivet_top.rack_at(at: vector)
	for _, spot in rivet_tagged("RackSpot", "Part") do
		if vector.magnitude(spot.Position - at) <= 1.4 then
			return rivet_RackSpot_kind(spot)
		end
	end

	return nil
end

@native function rivet_top.nearest_loose(player, at: CFrame, far: boolean)
	local best = nil
	local best_gap: number = 0.9
	local head: vector = input_Body.of(player).head.Position

	for _, item in rivet_tagged("Item", "Model") do
		if rivet_Item_place(item) ~= 0 then
			continue
		end

		local grip_: vector = item:GetPivot().Position
		local gap: number

		if far then
			local along: vector = vector.normalize(at.Position - head) * 10
			gap = rivet_top.point_gap(grip_, head, head + along) - 0.6
		elseif rivet_Item_kind(item) == 7 then
			gap = vector.magnitude(grip_ - at.Position) - 0.8
		else
			gap = vector.magnitude(grip_ - at.Position)
		end

		if gap <= best_gap then
			best = item
			best_gap = gap
		end
	end

	return best
end

@native function rivet_top.grab(player, hand: number)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	local grasp: {any} = grasp_of(player, hand)

	if grasp == nil then
		return
	end

	local other: {any} = grasp_of(player, Hand_other(hand))

	if other == nil then
		return
	end

	if fighter.down or not rivet_top.Grasp_empty(grasp) then
		return
	end

	local at: CFrame = hand_of(player, hand)
	local gun = other.item

	if gun ~= nil then
		local gun_kind: number = rivet_Item_kind(gun)

		if Kind_is_gun(gun_kind) and vector.magnitude(rivet_top.point_on(gun, rivet_top.Kind_slide(gun_kind)) - at.Position) <= 0.5 then
			grasp.slide = gun
			grasp.slide_from = (gun:GetPivot():Inverse() * at.Position).Z
			grasp.racked = false
			local _28 = buffer.create(9)
			buffer.writeu8(_28, 0, hand)
			buffer.writef64(_28, 1, 0.2)
			remote_buzz:FireClient(player, _28)
			return
		end

		local support: vector? = rivet_top.Kind_support(rivet_Item_kind(gun))

		if support ~= nil then
			if not rivet_Item_both(gun) and vector.magnitude(rivet_top.point_on(gun, support) - at.Position) <= 0.5 then
				grasp.support = gun
				gun:SetAttribute("both", true)
				local _29 = buffer.create(9)
				buffer.writeu8(_29, 0, hand)
				buffer.writef64(_29, 1, 0.2)
				remote_buzz:FireClient(player, _29)
				return
			end
		end

		local magazine: number? = Kind_magazine(rivet_Item_kind(gun))

		if magazine ~= nil then
			local pouch: vector = rivet_top.pouch_at(player)

			if pouch == nil then
				return
			end

			if vector.magnitude(pouch - at.Position) <= 1 then
				take(player, hand, make_item(magazine, at), CFrame.new())
				return
			end
		end
	end

	for slot: number = 0, 2 do
		local item = rivet_top.stowed(player, slot)

		if item == nil then
			continue
		end

		local spot: CFrame = rivet_top.slot_at(player, slot)

		if spot == nil then
			continue
		end

		if vector.magnitude(spot.Position - at.Position) <= 1 then
			take(player, hand, item, CFrame.new())
			return
		end
	end

	local kind: number? = rivet_top.rack_at(at.Position)

	if kind ~= nil then
		rivet_top.from_rack(player, hand, kind, at)
		return
	end

	local item = rivet_top.nearest_loose(player, at, not fighter.headset)

	if item ~= nil then
		local offset: CFrame = if rivet_Item_kind(item) == 7 then at:Inverse() * item:GetPivot() else CFrame.new()
		take(player, hand, item, offset)
		return
	end

	if not fighter.headset then
		for slot: number = 0, 2 do
			local item = rivet_top.stowed(player, slot)

			if item == nil then
				continue
			end

			take(player, hand, item, CFrame.new())
			return
		end
	end
end

@native function rivet_top.let_go(player, hand: number)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	local grasp: {any} = grasp_of(player, hand)

	if grasp == nil then
		return
	end

	local other: {any} = grasp_of(player, Hand_other(hand))

	if other == nil then
		return
	end

	if grasp.slide ~= nil then
		grasp.slide = nil
		return
	end

	local item = grasp.support

	if item ~= nil then
		grasp.support = nil
		item:SetAttribute("both", false)
		return
	end

	local item = grasp.item

	if item == nil then
		return
	end

	grasp.item = nil
	item:SetAttribute("both", false)

	if other.support == item then
		other.support = nil
	end

	if other.slide == item then
		other.slide = nil
	end

	local at: CFrame = hand_of(player, hand)
	local speed: vector = rivet_top.hand_speed(player, hand)
	local thrown: boolean = vector.magnitude(speed) >= 5

	for slot: number = 0, 2 do
		if not Kind_fits(rivet_Item_kind(item), slot) or rivet_top.stowed(player, slot) ~= nil then
			continue
		end

		local spot: CFrame = rivet_top.slot_at(player, slot)

		if spot == nil then
			continue
		end

		local near: boolean = vector.magnitude(spot.Position - at.Position) <= 1

		if near or not fighter.headset and not thrown and not fighter.down then
			item:SetAttribute("place", rivet_names_Place[2 + 1])
			item:SetAttribute("slot", rivet_names_Slot[slot + 1])
			local _30 = buffer.create(9)
			buffer.writeu8(_30, 0, hand)
			buffer.writef64(_30, 1, 0.2)
			remote_buzz:FireClient(player, _30)
			return
		end
	end

	rivet_top.launch(item, if thrown then speed * 1.3 else speed * 0.3)
end

@native function rivet_top.launch(item, speed: vector)
	item:SetAttribute("place", rivet_names_Place[3 + 1])
	item:SetAttribute("both", false)
	rivet_top.set_holder(item, nil)
	item.Parent = workspace
	flights[item] = speed
end

function rivet_top.use_up(player, hand: number)
	local grasp: {any} = grasp_of(player, hand)

	if grasp == nil then
		return
	end

	local item = grasp.item

	if item == nil then
		return
	end

	grasp.item = nil
	holders[item] = nil
	item:Destroy()
end

@native function rivet_top.drop_all(player)
	for hand: number = 0, 1 do
		local grasp: {any} = grasp_of(player, hand)

		if grasp == nil then
			continue
		end

		grasp.slide = nil
		local item = grasp.support

		if item ~= nil then
			grasp.support = nil
			item:SetAttribute("both", false)
		end

		local item = grasp.item

		if item ~= nil then
			grasp.item = nil
			rivet_top.launch(item, Vector3.new(0, 0, 0))
		end
	end
end

local function grip(player, hand: number, down: boolean)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	local grasp: {any} = grasp_of(player, hand)

	if grasp == nil then
		return
	end

	if fighter.headset then
		if down then
			rivet_top.grab(player, hand)
		else
			rivet_top.let_go(player, hand)
		end
	elseif down then
		if rivet_top.Grasp_empty(grasp) then
			rivet_top.grab(player, hand)
		else
			rivet_top.let_go(player, hand)
		end
	end
end

input_Body.grip_left.Pressed:Connect(rivet_thread("`on` at items.rivet:413", function(player)
	grip(player, 0, true)
end, true, nil, 5))

input_Body.grip_left.Released:Connect(rivet_thread("`on` at items.rivet:417", function(player)
	grip(player, 0, false)
end, true, nil, 6))

input_Body.grip_right.Pressed:Connect(rivet_thread("`on` at items.rivet:421", function(player)
	grip(player, 1, true)
end, true, nil, 8))

input_Body.grip_right.Released:Connect(rivet_thread("`on` at items.rivet:425", function(player)
	grip(player, 1, false)
end, true, nil, 9))

local _31 = rivet_thread("`entered` at items.rivet:429", function(player, stay)
	stay:Connect(rivet_thread("`on` at items.rivet:430", @native function()
		rivet_top.drop_all(player)

		for _, item in rivet_tagged("Item", "Model") do
			if holders[item] == player then
				holders[item] = nil
				item:Destroy()
			end
		end
	end, true))
end, true)

rivet_top.Players_entered(Players, _31, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

function rivet_top.lying(at: vector, normal: vector, was: CFrame)
	local was_LookVector_: vector = was.LookVector
	local look: vector = Vector3.new(was_LookVector_.X, 0, was_LookVector_.Z)
	local flat: vector = if vector.magnitude(look) < 0.1 then Vector3.new(0, 0, -1) else vector.normalize(look)
	local rest: vector = at + normal * 0.25
	return CFrame.lookAt(rest, rest + flat)
end

@native function rivet_top.fly(item, speed: vector, dt: number)
	if item.Parent == nil then
		flights[item] = nil
		return
	end

	local was: CFrame = item:GetPivot()
	local now: vector = speed + Vector3.new(0, -196.2, 0) * dt
	local to: vector = was.Position + now * dt
	local skip: {any} = {hands_folder, held_folder, item}

	for _, other in Players_playing(Players) do
		local body = rivet_as_kids(other.Character, rivet_kids_Character, false)

		if body ~= nil then
			table.insert(skip, body)
		end
	end

	local hit: {any}? = ray(was.Position, to + vector.normalize(now) * 0.3, skip)

	if hit ~= nil then
		item:PivotTo(rivet_top.lying(hit.at, hit.normal, was))
		item:SetAttribute("place", rivet_names_Place[0 + 1])
		flights[item] = nil
		dropped_at[item] = os.clock()
		return
	end

	if to.Y < -60 then
		flights[item] = nil
		item:Destroy()
		return
	end

	item:PivotTo(was.Rotation + to)
	flights[item] = now
end

RunService.Heartbeat:Connect(rivet_thread("`on` at items.rivet:487", @native function(dt: number)
	for _, item in rivet_tagged("Item", "Model") do
		local _32 = rivet_Item_place(item)

		if _32 == 1 then
			local to: CFrame = held_frame(item)

			if to == nil then
				continue
			end

			item:PivotTo(follow(item:GetPivot(), to, Kind_weight(rivet_Item_kind(item)), dt))
		elseif _32 == 2 then
			local owner = holders[item]

			if owner == nil then
				continue
			end

			local spot: CFrame = rivet_top.slot_at(owner, rivet_Item_slot(item))

			if spot == nil then
				continue
			end

			item:PivotTo(spot)
		elseif _32 == 3 then
			local speed: vector = flights[item] or Vector3.new(0, 0, 0)
			rivet_top.fly(item, speed, dt)
		else
		end
	end
end, true))

local _33 = rivet_thread("`every` at items.rivet:509", @native function()
	local now: number = os.clock()

	for item, at: number in table.clone(dropped_at) do
		local item_kind: number = rivet_Item_kind(item)
		local keep: number = if item_kind == 5 or item_kind == 6 then 30 else 120

		if rivet_Item_place(item) == 0 and item_kind ~= 7 and now - at > keep then
			dropped_at[item] = nil
			item:Destroy()
		end
	end
end, true)

rivet_top.every(5, _33, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_top.SPAWN = Vector3.new(0, 3, 24)
rivet_top.GALLERY = Vector3.new(0, 27, 62)
rivet_top.RACK_AT = Vector3.new(0, 0, -58)
rivet_top.DOORS = {Vector3.new(-60, 0, -40), Vector3.new(60, 0, -40), Vector3.new(-60, 0, 40), Vector3.new(60, 0, 40)}

@native local function block(name: string, size: vector, at: CFrame, color: Color3, material, parent)
	local _34 = Instance.new("Part")
	_34.Name = name
	_34.Size = size
	_34.CFrame = at
	_34.Color = color
	_34.Material = material
	_34.Anchored = true
	_34.Parent = parent
	return _34
end

@native function rivet_top.furnace(at: vector, parent)
	block("Furnace", Vector3.new(9, 30, 9), CFrame.new(at + Vector3.new(0, 15, 0)), rivet_top.RUST, Enum.Material.Brick, parent)
	local mouth = block("Mouth", Vector3.new(5, 4, 0.4), CFrame.new(at + Vector3.new(0, 3, -4.6)), EMBER, Enum.Material.Neon, parent)

	do
		local _35 = Instance.new("PointLight")
		_35.Color = EMBER
		_35.Brightness = 3
		_35.Range = 28
		_35.Parent = mouth
	end
end

@native function rivet_top.rack(parent)
	block("Rack", Vector3.new(36, 9, 1), CFrame.new(rivet_top.RACK_AT + Vector3.new(0, 4.5, -1.2)), WOOD, Enum.Material.Wood, parent)

	for i: number, kind: number in rivet_top.Kind_weapons() do
		local x: number = (i - 3) * 7
		local at: vector = rivet_top.RACK_AT + Vector3.new(x, 4.2, 0)
		local shown = rivet_top.item_model(kind)
		shown:PivotTo(CFrame.new(at) * CFrame.Angles(math.rad(90), 0, 0))
		shown.Parent = parent
		local _36 = Instance.new("Part")
		_36.Name = Kind_name(kind) .. " spot"
		_36.Size = Vector3.new(2, 2, 2)
		_36.CFrame = CFrame.new(at)
		_36.Transparency = 1
		_36.Anchored = true
		_36.CanCollide = false
		_36.CanQuery = false
		_36.CanTouch = false
		_36.Parent = parent
		rivet_tag(_36, "RackSpot", "kind", rivet_names_Kind[kind + 1])
		local price: string = if Kind_price(kind) == 0 then "free" else coins_text(Kind_price(kind))
		local part_ = block(Kind_name(kind) .. " sign", Vector3.new(5, 1.4, 0.2), CFrame.new(rivet_top.RACK_AT + Vector3.new(x, 1.4, -0.6)), PANEL, Enum.Material.SmoothPlastic, parent)

		do
			local surfacegui = Instance.new("SurfaceGui")
			surfacegui.Face = Enum.NormalId.Front

			do
				do
					local _37 = Instance.new("TextLabel")
					_37.Text = Kind_name(kind) .. "\n" .. price
					_37.Size = UDim2.new(1, 0, 1, 0)
					_37.BackgroundTransparency = 1
					_37.TextColor3 = BRASS
					_37.TextScaled = true
					_37.Font = Enum.Font.BuilderSansBold
					_37.Parent = surfacegui
				end
			end

			surfacegui.Parent = part_
		end
	end
end

@native function rivet_top.build_hall()
	local it___ = workspace:FindFirstChild("Baseplate")

	if it___ ~= nil then
		it___:Destroy()
	end

	workspace.Gravity = 196.2
	Lighting.ClockTime = 0
	Lighting.Ambient = Color3.fromRGB(60, 52, 48)
	Lighting.OutdoorAmbient = Color3.fromRGB(40, 36, 34)
	local hall = Instance.new("Model")
	hall.Name = "Foundry"
	hall.Parent = workspace
	block("Floor", Vector3.new(140, 2, 140), CFrame.new(0, -1, 0), rivet_top.SOOT, Enum.Material.Concrete, hall)
	block("North wall", Vector3.new(140, 40, 2), CFrame.new(0, 20, -71), IRON, Enum.Material.CorrodedMetal, hall)
	block("South wall", Vector3.new(140, 40, 2), CFrame.new(0, 20, 71), IRON, Enum.Material.CorrodedMetal, hall)
	block("West wall", Vector3.new(2, 40, 140), CFrame.new(-71, 20, 0), IRON, Enum.Material.CorrodedMetal, hall)
	block("East wall", Vector3.new(2, 40, 140), CFrame.new(71, 20, 0), IRON, Enum.Material.CorrodedMetal, hall)
	block("Roof", Vector3.new(140, 2, 140), CFrame.new(0, 41, 0), rivet_top.SOOT, Enum.Material.Metal, hall)

	for _, x: number in {-25, 25} do
		for _, z: number in {-25, 25} do
			rivet_top.furnace(Vector3.new(x, 0, z), hall)
		end
	end

	for i: number, door: vector in rivet_top.DOORS do
		local side: number = if door.X < 0 then -1 else 1
		block(`Door {i}`, Vector3.new(1, 12, 10), CFrame.new(door + Vector3.new(side * 9.6, 6, 0)), EMBER, Enum.Material.Neon, hall)
	end

	block("Balcony", Vector3.new(40, 1, 12), CFrame.new(rivet_top.GALLERY + Vector3.new(0, -3.5, 2)), IRON, Enum.Material.DiamondPlate, hall)
	block("Railing", Vector3.new(40, 3, 0.4), CFrame.new(rivet_top.GALLERY + Vector3.new(0, -1.5, -4)), BRASS, Enum.Material.Metal, hall)

	do
		local _38 = Instance.new("SpawnLocation")
		_38.Name = "Start"
		_38.Size = Vector3.new(10, 1, 10)
		_38.CFrame = CFrame.new(rivet_top.SPAWN + Vector3.new(0, -3.4, 0))
		_38.Color = IRON
		_38.Material = Enum.Material.DiamondPlate
		_38.Anchored = true
		_38.Neutral = true
		_38.Parent = hall
	end

	block("Bench", Vector3.new(10, 3.2, 3), CFrame.new(Vector3.new(0, 1.6, 12)), WOOD, Enum.Material.Wood, hall)
	rivet_top.rack(hall)

	for _, at: vector in {Vector3.new(-3, 3.6, 12), Vector3.new(3, 3.6, 12), Vector3.new(-30, 0.4, 0), Vector3.new(30, 0.4, 6), Vector3.new(10, 0.4, -30), Vector3.new(-14, 0.4, -20)} do
		make_item(7, CFrame.new(at))
	end

	do
		local _39 = Instance.new("PointLight")
		_39.Color = LIGHT
		_39.Brightness = 1
		_39.Range = 40
		_39.Parent = block("Lamp", Vector3.new(2, 1, 2), CFrame.new(0, 38, 0), LIGHT, Enum.Material.Neon, hall)
	end
end

local automatons: {any} = {}
local bolts: {any} = {}
rivet_top.scraps = {}
local standing: number = 0
rivet_syncs[1] = rivet_sync(function() return standing end, function(v) remote_synced_standing:FireAllClients(rivet_pack.synced_standing(v)) end, function(p, v) remote_synced_standing:FireClient(p, rivet_pack.synced_standing(v)) end)

@native local function spawn_foe(foe: number, at: vector)
	local model = rivet_top.foe_model(foe)
	model:PivotTo(CFrame.new(at))
	model.Parent = workspace
	local automaton: {any} = {foe = foe, model = model, at = at, health = rivet_top.Foe_health(foe), facing = Vector3.new(0, 0, -1), mind = Mind_Walk, rests = 0, struck_by = {}}
	table.insert(automatons, automaton)
	standing += 1
	rivet_synced(1)
	return automaton
end

function rivet_top.foe_of(part)
	local _40 = nil

	for _, a: {any} in automatons do
		if part:IsDescendantOf(a.model) then
			_40 = a
			break
		end
	end

	return _40
end

@native function rivet_top.body_of(a: {any})
	local a_at: vector = a.at
	return a_at + Vector3.new(0, 0.8, 0), a_at + Vector3.new(0, 4.6, 0)
end

@native function rivet_top.head_of(a: {any})
	return a.at + Vector3.new(0, 5.1, 0)
end

@native function rivet_top.wreck(a: {any}, by)
	local _41
	local _42 = a.mind
	local _43 = _42[1]

	if _43 == "Walk" then
		_41 = 1
	elseif _43 == "WindUp" then
		_41 = 2
	elseif _43 == "Aim" then
		_41 = 3
	elseif _43 == "Stagger" then
		_41 = 4
	else
		_41 = 5
	end

	rivet_go(rivet_goes_Mind, _41, 5, "a.mind")
	a.mind = Mind_Broken
	standing -= 1
	rivet_synced(1)
	rivet_sound_play(rivet_asset(asset_Steel.wreck, a.model.PrimaryPart or error("`a.model.PrimaryPart` is nil")))
	local player = by

	if player ~= nil then
		local smith: {any}? = Smith.saves[player]

		if smith ~= nil then
			smith.coins += rivet_top.Foe_reward(a.foe)
			rivet_show(rivet_shows[8])
			rivet_dirty(Smith, smith)
		end

		local fighter: {any}? = Fighter.of[player]

		if fighter ~= nil then
			fighter.kills += 1
		end
	end

	for _, piece_ in a.model:GetDescendants() do
		local part = piece_

		if not part:IsA("BasePart") then
			part = nil
		end

		if part == nil then
			continue
		end

		part.CanQuery = false
		local speed: vector = Vector3.new(math.random(-12, 12), math.random(8, 20), math.random(-12, 12))
		local spin: CFrame = CFrame.Angles(math.random() * 0.3, math.random() * 0.3, math.random() * 0.3)
		table.insert(rivet_top.scraps, {part = part, speed = speed, spin = spin})
	end

	task.delay(4, rivet_thread("`after` at foes.rivet:102", @native function()
		do
			local _44 = 0

			for _45 = 1, #rivet_top.scraps do
				local piece_ = rivet_top.scraps[_45]

				if not piece_.part:IsDescendantOf(a.model) then
					_44 += 1
					rivet_top.scraps[_44] = piece_
				end
			end

			for _45 = #rivet_top.scraps, _44 + 1, -1 do
				rivet_top.scraps[_45] = nil
			end
		end

		a.model:Destroy()
	end, true))
end

RunService.Heartbeat:Connect(rivet_thread("`on` at foes.rivet:108", @native function(dt: number)
	for _, piece_: {any} in rivet_top.scraps do
		local piece_part = piece_.part
		local at: CFrame = piece_part.CFrame
		local at_Position: vector = at.Position

		if at_Position.Y <= piece_part.Size.Y / 2 and piece_.speed.Y <= 0 then
			continue
		end

		local piece_speed: vector = piece_.speed + Vector3.new(0, -196.2, 0) * dt
		piece_.speed = piece_speed
		local to: vector = at_Position + piece_speed * dt
		local rest: vector = Vector3.new(to.X, math.max(to.Y, piece_part.Size.Y / 2), to.Z)
		piece_part.CFrame = at.Rotation * piece_.spin + rest
	end
end, true))

@native function rivet_top.hurt_foe(a: {any}, damage: number, by, at: vector, from: vector)
	if a.mind == Mind_Broken or damage <= 0 then
		return false
	end

	local on_head: boolean = vector.magnitude(at - rivet_top.head_of(a)) <= 0.9

	if a.foe == 1 and not on_head and on_shield(a.at, a.facing, from) then
		rivet_sound_play(rivet_asset(asset_Steel.clang, a.model.PrimaryPart or error("`a.model.PrimaryPart` is nil")))
		return false
	end

	local done: number = if on_head then damage * 1.5 else damage
	a.health -= done
	rivet_sound_play(rivet_asset(asset_Steel.hit, a.model.PrimaryPart or error("`a.model.PrimaryPart` is nil")))

	if a.health <= 0 then
		rivet_top.wreck(a, by)
	elseif done >= 28 then
		local _46
		local _47 = a.mind
		local _48 = _47[1]

		if _48 == "Walk" then
			_46 = 1
		elseif _48 == "WindUp" then
			_46 = 2
		elseif _48 == "Aim" then
			_46 = 3
		elseif _48 == "Stagger" then
			_46 = 4
		else
			_46 = 5
		end

		rivet_go(rivet_goes_Mind, _46, 4, "a.mind")
		a.mind = {"Stagger", os.clock() + 0.8}
	end

	return true
end

@native local function hurt_player(player, damage: number)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	if fighter.down then
		return
	end

	fighter.health = math.max(fighter.health - damage, 0)
	rivet_dirty(Fighter, fighter)
	local _49 = buffer.create(9)
	buffer.writeu8(_49, 0, 0)
	buffer.writef64(_49, 1, 0.8)
	remote_buzz:FireClient(player, _49)
	local _50 = buffer.create(9)
	buffer.writeu8(_50, 0, 1)
	buffer.writef64(_50, 1, 0.8)
	remote_buzz:FireClient(player, _50)

	if fighter.health > 0 then
		return
	end

	fighter.down = true
	rivet_dirty(Fighter, fighter)
	rivet_top.drop_all(player)
	local it____ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it____ ~= nil then
		it____:PivotTo(CFrame.new(rivet_top.GALLERY))
	end
end

@native function rivet_top.target_of(a: {any})
	local best = nil
	local near: number = math.huge

	for _, player in Players_playing(Players) do
		local _51
		local it_____: {any}? = Fighter.of[player]

		if it_____ ~= nil then
			_51 = it_____.down
		else
			_51 = nil
		end

		if _51 ~= false then
			continue
		end

		local root: CFrame = root_of(player)

		if root == nil then
			continue
		end

		local away: number = vector.magnitude(root.Position - a.at)

		if away < near then
			best = player
			near = away
		end
	end

	return best
end

@native function rivet_top.blades_of(player)
	local out: {any} = {}

	for hand: number = 0, 1 do
		local item = held(player, hand)

		if item == nil then
			continue
		end

		if rivet_top.Kind_is_blade(rivet_Item_kind(item)) then
			local frame: CFrame = item:GetPivot()
			local _, tip: vector = rivet_top.edge_of(rivet_Item_kind(item), frame)
			table.insert(out, {hand, frame.Position, tip})
		end
	end

	return out
end

@native function rivet_top.strike(a: {any}, player)
	local head: vector = input_Body.of(player).head.Position
	local from: vector = a.at + Vector3.new(0, 3.4, 0) + a.facing * 1.2

	if vector.magnitude(head - from) > rivet_top.Foe_range(a.foe) + 1.5 then
		return
	end

	for _, hand_grip_tip in rivet_top.blades_of(player) do
		local hand: number = hand_grip_tip[1]
		local grip_: vector = hand_grip_tip[2]
		local tip: vector = hand_grip_tip[3]

		if rivet_top.blocks(grip_, tip, from, head) then
			rivet_sound_play(rivet_asset(asset_Steel.clang, a.model.PrimaryPart or error("`a.model.PrimaryPart` is nil")))
			local _52 = buffer.create(9)
			buffer.writeu8(_52, 0, hand)
			buffer.writef64(_52, 1, 0.9)
			remote_buzz:FireClient(player, _52)

			if vector.magnitude(rivet_top.hand_speed(player, hand)) >= 10 then
				a.at -= a.facing * 3
				local _53
				local _54 = a.mind
				local _55 = _54[1]

				if _55 == "Walk" then
					_53 = 1
				elseif _55 == "WindUp" then
					_53 = 2
				elseif _55 == "Aim" then
					_53 = 3
				elseif _55 == "Stagger" then
					_53 = 4
				else
					_53 = 5
				end

				rivet_go(rivet_goes_Mind, _53, 4, "a.mind")
				a.mind = {"Stagger", os.clock() + 1.4}
			end

			return
		end
	end

	hurt_player(player, rivet_top.Foe_strike(a.foe))
end

function rivet_top.shoot(a: {any}, player)
	local from: vector = a.at + Vector3.new(0, 3.4, 0) + a.facing * 3
	local head: vector = input_Body.of(player).head.Position
	local speed: vector = vector.normalize(head - from) * 32
	local part = Instance.new("Part")
	part.Name = "Bolt"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.6, 0.6, 0.6)
	part.CFrame = CFrame.new(from)
	part.Color = EMBER
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = workspace
	table.insert(bolts, {part = part, at = from, speed = speed, from = a, back_by = nil, life = 4})
end

function rivet_top.pose_arm(a: {any}, now: number)
	local a_model = a.model
	local arm = a_model:FindFirstChild("Arm")

	if arm ~= nil and not arm:IsA("BasePart") then
		arm = nil
	end

	if arm == nil then
		return
	end

	local at: CFrame = a_model:GetPivot()
	local lift: number
	local _56 = a.mind
	local _57 = _56[1]

	if _57 == "WindUp" then
		local strikes = _56[2]
		lift = math.rad(70) * math.clamp(1 - (strikes - now) / 0.6, 0, 1)
	elseif _57 == "Aim" then
		lift = math.rad(10)
	elseif _57 == "Stagger" then
		lift = math.rad(-30)
	else
		lift = 0
	end

	arm.CFrame = at * CFrame.new(1.6, 3.2, 0) * CFrame.Angles(lift, 0, 0) * CFrame.new(0, 0, -0.9)
end

@native function rivet_top.step(a: {any}, dt: number, now: number)
	local player = rivet_top.target_of(a)

	if player == nil then
		return
	end

	local root: CFrame = root_of(player)

	if root == nil then
		return
	end

	local root_Position: vector = root.Position
	local a_at_: vector = a.at
	local toward: vector = Vector3.new(root_Position.X - a_at_.X, 0, root_Position.Z - a_at_.Z)
	local away: number = vector.magnitude(toward)

	if away > 0.01 then
		a.facing = vector.normalize(toward)
	end

	local _58 = a.mind
	local _59 = _58[1]

	if _59 == "Walk" then
		local a_foe: number = a.foe

		if away > rivet_top.Foe_range(a_foe) then
			a.at = a_at_ + a.facing * math.min(rivet_top.Foe_speed(a_foe) * dt, away - rivet_top.Foe_range(a_foe))
		elseif now >= a.rests then
			local rivet_held_: {any} = if a_foe == 2 then {"Aim", now + 1} else {"WindUp", now + 0.6}
			a.mind = rivet_held_
		end
	elseif _59 == "WindUp" then
		local strikes = _58[2]

		if now >= strikes then
			rivet_top.strike(a, player)
			a.rests = now + 1.2
			local _60
			local _61 = a.mind
			local _62 = _61[1]

			if _62 == "Walk" then
				_60 = 1
			elseif _62 == "WindUp" then
				_60 = 2
			elseif _62 == "Aim" then
				_60 = 3
			elseif _62 == "Stagger" then
				_60 = 4
			else
				_60 = 5
			end

			rivet_go(rivet_goes_Mind, _60, 1, "a.mind")
			a.mind = Mind_Walk
		end
	elseif _59 == "Aim" then
		local shoots = _58[2]

		if now >= shoots then
			rivet_top.shoot(a, player)
			a.rests = now + 2.5
			local _63
			local _64 = a.mind
			local _65 = _64[1]

			if _65 == "Walk" then
				_63 = 1
			elseif _65 == "WindUp" then
				_63 = 2
			elseif _65 == "Aim" then
				_63 = 3
			elseif _65 == "Stagger" then
				_63 = 4
			else
				_63 = 5
			end

			rivet_go(rivet_goes_Mind, _63, 1, "a.mind")
			a.mind = Mind_Walk
		end
	elseif _59 == "Stagger" then
		local ends = _58[2]

		if now >= ends then
			a.mind = Mind_Walk
		end
	else
	end

	for _, other: {any} in automatons do
		if other == a or other.mind == Mind_Broken then
			continue
		end

		local a_at__: vector = a.at
		local other_at: vector = other.at
		local apart: vector = Vector3.new(a_at__.X - other_at.X, 0, a_at__.Z - other_at.Z)
		local apart_Magnitude: number = vector.magnitude(apart)

		if apart_Magnitude < 2.6 and apart_Magnitude > 0.01 then
			a.at = a_at__ + vector.normalize(apart) * (2.6 - apart_Magnitude) / 2
		end
	end

	local a_at___: vector = a.at
	a.model:PivotTo(CFrame.lookAt(a_at___, a_at___ + a.facing))
	rivet_top.pose_arm(a, now)
end

@native function rivet_top.fly_(bolt: {any}, dt: number)
	local to: vector = bolt.at + bolt.speed * dt
	bolt.life -= dt

	if bolt.back_by == nil then
		for _, player in Players_playing(Players) do
			local _66
			local it______: {any}? = Fighter.of[player]

			if it______ ~= nil then
				_66 = it______.down
			else
				_66 = nil
			end

			if _66 ~= false then
				continue
			end

			for _, hand_grip_tip_ in rivet_top.blades_of(player) do
				local hand: number = hand_grip_tip_[1]
				local grip_: vector = hand_grip_tip_[2]
				local tip: vector = hand_grip_tip_[3]

				if segment_gap(grip_, tip, bolt.at, to) <= 0.5 then
					bolt.back_by = player
					local home: vector = rivet_top.head_of(bolt.from)
					bolt.speed = vector.normalize(home - to) * 32 * 1.5
					local _67 = buffer.create(9)
					buffer.writeu8(_67, 0, hand)
					buffer.writef64(_67, 1, 0.7)
					remote_buzz:FireClient(player, _67)
					rivet_sound_play(rivet_asset(asset_Steel.clang, bolt.part))
					bolt.at = to
					return true
				end
			end

			local head: vector = input_Body.of(player).head.Position

			if rivet_top.point_gap(head, bolt.at, to) <= 1.1 then
				hurt_player(player, rivet_top.Foe_strike(bolt.from.foe) * 1.5)
				return false
			end

			local root: CFrame = root_of(player)

			if root == nil then
				continue
			end

			local root_Position_: vector = root.Position

			if segment_gap(root_Position_ - Vector3.new(0, 2, 0), root_Position_ + Vector3.new(0, 0.8, 0), bolt.at, to) <= 1.1 then
				hurt_player(player, rivet_top.Foe_strike(bolt.from.foe))
				return false
			end
		end
	else
		for _, a: {any} in automatons do
			local low: vector, high: vector = rivet_top.body_of(a)

			if a.mind ~= Mind_Broken and segment_gap(low, high, bolt.at, to) <= 1.3 then
				rivet_top.hurt_foe(a, 40, bolt.back_by, to, bolt.at)
				return false
			end
		end
	end

	local skip: {any} = {hands_folder, held_folder}

	for _, player in Players_playing(Players) do
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body ~= nil then
			table.insert(skip, body)
		end
	end

	for _, a: {any} in automatons do
		table.insert(skip, a.model)
	end

	if ray(bolt.at, to, skip) ~= nil or bolt.life <= 0 then
		return false
	end

	bolt.at = to
	bolt.part.CFrame = CFrame.new(to)
	return true
end

RunService.Heartbeat:Connect(rivet_thread("`on` at foes.rivet:402", @native function(dt: number)
	local now: number = os.clock()

	for _, a: {any} in automatons do
		if a.mind ~= Mind_Broken then
			rivet_top.step(a, dt, now)
		end
	end

	do
		local _68 = 0

		for _69 = 1, #automatons do
			local a = automatons[_69]

			if a.mind ~= Mind_Broken then
				_68 += 1
				automatons[_68] = a
			end
		end

		for _69 = #automatons, _68 + 1, -1 do
			automatons[_69] = nil
		end
	end

	for _, bolt: {any} in bolts do
		if not rivet_top.fly_(bolt, dt) then
			bolt.life = 0
			bolt.part:Destroy()
		end
	end

	do
		local _70 = 0

		for _71 = 1, #bolts do
			local bolt = bolts[_71]

			if bolt.life > 0 then
				_70 += 1
				bolts[_70] = bolt
			end
		end

		for _71 = #bolts, _70 + 1, -1 do
			bolts[_71] = nil
		end
	end
end, true))

@native function rivet_top.clear_foes()
	for _, a: {any} in automatons do
		a.model:Destroy()
	end

	for _, bolt: {any} in bolts do
		bolt.part:Destroy()
	end

	table.clear(automatons)
	table.clear(bolts)
	standing = 0
	rivet_synced(1)
end

function rivet_top.sound_of(gun)
	return if rivet_Item_kind(gun) == 4 then rivet_asset(asset_Gun.rifle, gun) else rivet_asset(asset_Gun.pistol, gun)
end

function rivet_top.flash(at: vector)
	local light = Instance.new("Part")
	light.Name = "Flash"
	light.Shape = Enum.PartType.Ball
	light.Size = Vector3.new(0.5, 0.5, 0.5)
	light.CFrame = CFrame.new(at)
	light.Color = EMBER
	light.Material = Enum.Material.Neon
	light.Anchored = true
	light.CanCollide = false
	light.CanQuery = false
	light.CanTouch = false

	do
		do
			local _72 = Instance.new("PointLight")
			_72.Color = EMBER
			_72.Brightness = 6
			_72.Range = 14
			_72.Parent = light
		end
	end

	light.Parent = workspace

	task.delay(0.06, rivet_thread("`after` at guns.rivet:33", function()
		light:Destroy()
	end, true))
end

@native function rivet_top.chamber(gun)
	if rivet_Item_loaded(gun) and rivet_Item_rounds(gun) > 0 then
		gun:SetAttribute("rounds", rivet_Item_rounds(gun) - 1)
		gun:SetAttribute("chambered", true)
	end
end

function rivet_top.fire(player, hand: number)
	local gun = held(player, hand)

	if gun == nil then
		return
	end

	if not Kind_is_gun(rivet_Item_kind(gun)) or not rivet_Item_chambered(gun) then
		return
	end

	local frame: CFrame = held_frame(gun)

	if frame == nil then
		return
	end

	local muzzle: vector = frame * rivet_top.Kind_muzzle(rivet_Item_kind(gun))
	gun:SetAttribute("chambered", false)
	rivet_top.chamber(gun)
	rivet_top.flash(muzzle)
	rivet_sound_play(rivet_top.sound_of(gun))
	local _73 = buffer.create(9)
	buffer.writeu8(_73, 0, hand)
	buffer.writef64(_73, 1, if rivet_Item_kind(gun) == 4 then 0.9 else 0.6)
	remote_buzz:FireClient(player, _73)
	local _74 = buffer.create(1)
	buffer.writeu8(_74, 0, hand)
	remote_recoil:FireClient(player, _74)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return
	end

	local hit: {any} = ray(muzzle, muzzle + frame.LookVector * 300, {character, hands_folder, held_folder})

	if hit == nil then
		return
	end

	local foe: {any} = rivet_top.foe_of(hit.part)

	if foe == nil then
		return
	end

	rivet_top.hurt_foe(foe, rivet_top.Kind_shot_damage(rivet_Item_kind(gun)), player, hit.at, muzzle)
end

function rivet_top.eject(player, hand: number)
	local gun = held(player, hand)

	if gun == nil then
		return
	end

	local magazine: number = Kind_magazine(rivet_Item_kind(gun))

	if magazine == nil then
		return
	end

	if not rivet_Item_loaded(gun) then
		return
	end

	local frame: CFrame = held_frame(gun)

	if frame == nil then
		return
	end

	local out = make_item(magazine, frame * CFrame.new(rivet_top.Kind_well(rivet_Item_kind(gun))))
	out:SetAttribute("rounds", rivet_Item_rounds(gun))
	gun:SetAttribute("loaded", false)
	gun:SetAttribute("rounds", 0)
	rivet_top.launch(out, frame.UpVector * -4)
	rivet_sound_play(rivet_asset(asset_Gun.magazine, gun))
	local _75 = buffer.create(9)
	buffer.writeu8(_75, 0, hand)
	buffer.writef64(_75, 1, 0.2)
	remote_buzz:FireClient(player, _75)
end

function rivet_top.insert(player, hand: number)
	local magazine = held(player, hand)

	if magazine == nil then
		return
	end

	local gun = held(player, Hand_other(hand))

	if gun == nil then
		return
	end

	if rivet_Item_loaded(gun) or Kind_magazine(rivet_Item_kind(gun)) ~= rivet_Item_kind(magazine) then
		return
	end

	local _76 = held_frame(gun)

	if _76 == nil then
		return
	end

	local well: vector = _76 * rivet_top.Kind_well(rivet_Item_kind(gun))

	if vector.magnitude(magazine:GetPivot().Position - well) > 0.45 then
		return
	end

	gun:SetAttribute("loaded", true)
	gun:SetAttribute("rounds", rivet_Item_rounds(magazine))
	rivet_top.use_up(player, hand)
	rivet_sound_play(rivet_asset(asset_Gun.magazine, gun))
	local _77 = buffer.create(9)
	buffer.writeu8(_77, 0, hand)
	buffer.writef64(_77, 1, 0.4)
	remote_buzz:FireClient(player, _77)
	local _78 = buffer.create(9)
	buffer.writeu8(_78, 0, Hand_other(hand))
	buffer.writef64(_78, 1, 0.4)
	remote_buzz:FireClient(player, _78)
end

function rivet_top.pull(player, hand: number, grasp: {any})
	local gun = grasp.slide

	if gun == nil then
		return
	end

	local frame: CFrame = held_frame(gun)

	if frame == nil then
		return
	end

	local back: number = (frame:Inverse() * hand_of(player, hand).Position).Z - grasp.slide_from

	if grasp.racked or back < 0.25 then
		return
	end

	grasp.racked = true
	gun:SetAttribute("chambered", false)
	rivet_top.chamber(gun)
	rivet_sound_play(rivet_asset(asset_Gun.magazine, gun))
	local _79 = buffer.create(9)
	buffer.writeu8(_79, 0, hand)
	buffer.writef64(_79, 1, 0.5)
	remote_buzz:FireClient(player, _79)
end

@native function rivet_top.reload(player)
	for _, hand: number in {1, 0} do
		local gun = held(player, hand)

		if gun == nil then
			continue
		end

		local gun_kind_: number = rivet_Item_kind(gun)

		if not Kind_is_gun(gun_kind_) or rivet_Item_loaded(gun) and rivet_Item_rounds(gun) == Kind_rounds(gun_kind_) and rivet_Item_chambered(gun) then
			continue
		end

		rivet_sound_play(rivet_asset(asset_Gun.magazine, gun))

		task.delay(1.2, rivet_thread("`after` at guns.rivet:141", function()
			if held(player, hand) ~= gun then
				return
			end

			gun:SetAttribute("loaded", true)
			gun:SetAttribute("rounds", Kind_rounds(rivet_Item_kind(gun)))

			if not rivet_Item_chambered(gun) then
				rivet_top.chamber(gun)
			end
		end, true))

		return
	end
end

input_Body.trigger_left.Pressed:Connect(rivet_thread("`on` at guns.rivet:158", function(player)
	rivet_top.fire(player, 0)
end, true, nil, 11))

input_Body.trigger_right.Pressed:Connect(rivet_thread("`on` at guns.rivet:162", function(player)
	rivet_top.fire(player, 1)
end, true, nil, 12))

input_Body.eject_left.Pressed:Connect(rivet_thread("`on` at guns.rivet:166", function(player)
	rivet_top.eject(player, 0)
end, true, nil, 13))

input_Body.eject_right.Pressed:Connect(rivet_thread("`on` at guns.rivet:170", function(player)
	rivet_top.eject(player, 1)
end, true, nil, 14))

input_Body.reload.Pressed:Connect(rivet_thread("`on` at guns.rivet:174", function(player)
	rivet_top.reload(player)
end, true, nil, 15))

RunService.Heartbeat:Connect(rivet_thread("`on` at guns.rivet:178", @native function()
	for _, player in Players_playing(Players) do
		for hand: number = 0, 1 do
			local grasp: {any} = grasp_of(player, hand)

			if grasp == nil then
				continue
			end

			local item = grasp.item

			if item ~= nil then
				local item_kind_: number = rivet_Item_kind(item)

				if item_kind_ == 5 or item_kind_ == 6 then
					rivet_top.insert(player, hand)
				end
			end

			rivet_top.pull(player, hand, grasp)
		end
	end
end, true))

@native function rivet_top.count_down(seconds: number, shown)
	local ends: number = os.clock() + seconds
	local left: number = seconds

	while left > 0 do
		shown(left)
		task.wait(ends - (left - 1) - os.clock())
		left -= 1
	end

	shown(0)
end

@native function rivet_top.wait_for_players(count_: number)
	while #Players_playing(Players) < count_ do
		task.wait(1)
	end
end

local stage: {any} = {"Break", 1, workspace:GetServerTimeNow()}
rivet_syncs[2] = rivet_sync(function() return stage end, function(v) remote_synced_stage:FireAllClients(rivet_pack.synced_stage(v)) end, function(p, v) remote_synced_stage:FireClient(p, rivet_pack.synced_stage(v)) end)

@native function rivet_top.revive_all()
	for _, player in Players_playing(Players) do
		local fighter: {any} = Fighter.of[player]

		if fighter == nil then
			continue
		end

		if fighter.down then
			fighter.down = false
			rivet_dirty(Fighter, fighter)
			local it_______ = rivet_as_kids(player.Character, rivet_kids_Character, false)

			if it_______ ~= nil then
				it_______:PivotTo(CFrame.new(rivet_top.SPAWN + Vector3.new(math.random(-4, 4), 0, math.random(-3, 3))))
			end
		end

		fighter.health = 100
		rivet_dirty(Fighter, fighter)
	end
end

@native function rivet_top.fighting()
	local _80 = Players_playing(Players)

	local function _81(p)
		local _82
		local it________: {any}? = Fighter.of[p]

		if it________ ~= nil then
			_82 = it________.down
		else
			_82 = nil
		end

		return _82 == false
	end

	local _83 = _81
	local _84 = {}
	local _85 = 0

	for _, _86 in _80 do
		if _83(_86) then
			_85 += 1
			_84[_85] = _86
		end
	end

	return #_84
end

@native function rivet_top.send_wave(wave: number)
	local foes: {any} = wave_of(wave, #Players_playing(Players))

	for i: number, foe: number in foes do
		local _87 = (i - 1) % rivet_nonzero(#rivet_top.DOORS, "%") + 1
		local door: vector = rivet_top.DOORS[_87] or rivet_past_end(rivet_top.DOORS, _87)
		spawn_foe(foe, door + Vector3.new(0, 0, math.random(-3, 3)))
		task.wait(1)
		local _88 = stage
		local _89 = _88[1]

		if _89 == "Fight" and _88[2] == wave then
		else
			return
		end
	end
end

@native function rivet_top.held_(wave: number)
	for _, player in Players_playing(Players) do
		local smith: {any} = Smith.saves[player]

		if smith == nil then
			continue
		end

		smith.best_wave = math.max(smith.best_wave, wave)
		rivet_show(rivet_shows[7])
		rivet_dirty(Smith, smith)
	end

	remote_tell:FireAllClients(`Wave {wave} held`)
end

@native function rivet_top.run_waves()
	local wave: number = 1

	while true do
		rivet_top.wait_for_players(1)
		rivet_top.revive_all()
		rivet_top.shop_open = true
		stage = {"Break", wave, workspace:GetServerTimeNow() + 25}
		rivet_synced(2)
		task.wait(25)
		rivet_top.shop_open = false
		local _90
		local _91 = stage
		local _92 = _91[1]

		if _92 == "Break" then
			_90 = 1
		elseif _92 == "Fight" then
			_90 = 2
		else
			_90 = 3
		end

		rivet_go(rivet_goes_Stage, _90, 2, "stage")
		stage = {"Fight", wave}
		rivet_synced(2)
		remote_tell:FireAllClients(`Wave {wave}`)

		task.spawn(rivet_thread("`spawn` at waves.rivet:76", function()
			rivet_top.send_wave(wave)
		end))

		task.wait(1)

		while standing > 0 and rivet_top.fighting() > 0 do
			task.wait(0.5)
		end

		if rivet_top.fighting() == 0 then
			local _93
			local _94 = stage
			local _95 = _94[1]

			if _95 == "Break" then
				_93 = 1
			elseif _95 == "Fight" then
				_93 = 2
			else
				_93 = 3
			end

			rivet_go(rivet_goes_Stage, _93, 3, "stage")
			stage = {"Lost", wave, workspace:GetServerTimeNow() + 8}
			rivet_synced(2)
			task.wait(8)
			rivet_top.clear_foes()
			wave = 1
		else
			rivet_top.held_(wave)
			wave += 1
		end
	end
end

rivet_top.last = {}

@native function rivet_top.swing(item, player, was: CFrame, now: CFrame, dt: number)
	local item_kind__: number = rivet_Item_kind(item)
	local from_low: vector, from_tip: vector = rivet_top.edge_of(item_kind__, was)
	local low: vector, tip: vector = rivet_top.edge_of(item_kind__, now)
	local speed: number = vector.magnitude(tip - from_tip) / math.max(dt, 0.016666666666666666)

	if speed < 9 then
		return
	end

	local clock: number = os.clock()

	for _, a: {any} in automatons do
		local bottom: vector, top: vector = rivet_top.body_of(a)
		local head: vector = rivet_top.head_of(a)
		local on_body: boolean = math.min(segment_gap(from_tip, tip, bottom, top), segment_gap(low, tip, bottom, top)) <= 1.3
		local on_head: boolean = math.min(segment_gap(from_tip, tip, head, head), segment_gap(low, tip, head, head)) <= 0.9

		if not (on_body or on_head) then
			continue
		end

		local a_struck_by: {any} = a.struck_by
		local struck: number? = a_struck_by[player]

		if struck ~= nil then
			if clock - struck < 0.4 then
				continue
			end
		end

		a_struck_by[player] = clock
		local item_kind___: number = rivet_Item_kind(item)
		local damage: number = blow(item_kind___, speed, is_stab(item_kind___, was, now))
		local at: vector = if on_head then head else tip

		if rivet_top.hurt_foe(a, damage, player, at, from_low) then
			local _96 = buffer.create(9)
			buffer.writeu8(_96, 0, rivet_Item_hand(item))
			buffer.writef64(_96, 1, math.clamp(damage / 50, 0.2, 1))
			remote_buzz:FireClient(player, _96)
		else
			local _97 = buffer.create(9)
			buffer.writeu8(_97, 0, rivet_Item_hand(item))
			buffer.writef64(_97, 1, 0.8)
			remote_buzz:FireClient(player, _97)
		end
	end

	if speed > 18 then
		rivet_sound_play(rivet_asset(asset_Steel.swish, item))
	end
end

RunService.Heartbeat:Connect(rivet_thread("`on` at melee.rivet:58", @native function(dt: number)
	for _, item in rivet_tagged("Item", "Model") do
		if not rivet_top.Kind_is_blade(rivet_Item_kind(item)) or rivet_Item_place(item) ~= 1 then
			rivet_top.last[item] = nil
			continue
		end

		local player = rivet_top.holder_of(item)

		if player == nil then
			continue
		end

		local now: CFrame = item:GetPivot()
		local was: CFrame? = rivet_top.last[item]

		if was ~= nil then
			rivet_top.swing(item, player, was, now, dt)
		end

		rivet_top.last[item] = now
	end
end, true))

rivet_top.build_hall()

task.spawn(rivet_thread("`spawn` at main.rivet:6", function()
	rivet_top.run_waves()
end))

rivet_saved_start({Smith})

return {
	["rules"] = {
		segment_gap = segment_gap,
		point_gap = rivet_top.point_gap,
		one_hand = rivet_top.one_hand,
		two_hands = two_hands,
		follow = follow,
		edge_of = rivet_top.edge_of,
		blow = blow,
		is_stab = is_stab,
		speed_of = rivet_top.speed_of,
		blocks = rivet_top.blocks,
		on_shield = on_shield,
		wave_of = wave_of,
		ammo_text = ammo_text,
		coins_text = coins_text,
		Kind = {
			Sword = 0,
			Axe = 1,
			Mace = 2,
			Pistol = 3,
			Rifle = 4,
			PistolMag = 5,
			RifleMag = 6,
			Scrap = 7,
			weapons = rivet_top.Kind_weapons,
			name = Kind_name,
			price = Kind_price,
			weight = Kind_weight,
			is_blade = rivet_top.Kind_is_blade,
			is_gun = Kind_is_gun,
			magazine = Kind_magazine,
			rounds = Kind_rounds,
			shot_damage = rivet_top.Kind_shot_damage,
			edge = rivet_top.Kind_edge,
			swing_damage = rivet_top.Kind_swing_damage,
			support = rivet_top.Kind_support,
			muzzle = rivet_top.Kind_muzzle,
			well = rivet_top.Kind_well,
			slide = rivet_top.Kind_slide,
			fits = Kind_fits,
		},
		Hand = {
			Left = 0,
			Right = 1,
			other = Hand_other,
		},
		Slot = {
			LeftHip = 0,
			RightHip = 1,
			Back = 2,
			spot = rivet_top.Slot_spot,
		},
		Foe = {
			Brawler = 0,
			Bearer = 1,
			Gunner = 2,
			health = rivet_top.Foe_health,
			speed = rivet_top.Foe_speed,
			strike = rivet_top.Foe_strike,
			reward = rivet_top.Foe_reward,
			range = rivet_top.Foe_range,
		},
	},
	["look"] = {
		item_model = rivet_top.item_model,
		foe_model = rivet_top.foe_model,
	},
	["body"] = {
		hand_speed = rivet_top.hand_speed,
		pose_of = rivet_top.pose_of,
		hand_of = hand_of,
	},
	["items"] = {
		holder_of = rivet_top.holder_of,
		grasp_of = grasp_of,
		held = held,
		make_item = make_item,
		root_of = root_of,
		slot_at = rivet_top.slot_at,
		pouch_at = rivet_top.pouch_at,
		stowed = rivet_top.stowed,
		point_on = rivet_top.point_on,
		held_frame = held_frame,
		grab = rivet_top.grab,
		let_go = rivet_top.let_go,
		launch = rivet_top.launch,
		use_up = rivet_top.use_up,
		drop_all = rivet_top.drop_all,
		Grasp = {
			empty = rivet_top.Grasp_empty,
		},
		Place = {
			Loose = 0,
			Held = 1,
			Stowed = 2,
			Flying = 3,
		},
	},
	["hall"] = {
		build_hall = rivet_top.build_hall,
	},
	["sounds"] = {},
	["foes"] = {
		spawn_foe = spawn_foe,
		foe_of = rivet_top.foe_of,
		body_of = rivet_top.body_of,
		head_of = rivet_top.head_of,
		hurt_foe = rivet_top.hurt_foe,
		hurt_player = hurt_player,
		clear_foes = rivet_top.clear_foes,
	},
	["guns"] = {
		fire = rivet_top.fire,
		eject = rivet_top.eject,
	},
	["waves"] = {
		run_waves = rivet_top.run_waves,
	},
}
