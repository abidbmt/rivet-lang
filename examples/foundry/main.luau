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
	local map, files, shift = "1 0 2909 1541 2918 0 3004 1533 3013 1594 3017 1777 3021 0 3023 1372 3033 1664 3041 68 3042 69 3044 71 3045 72 3048 75 3049 76 3052 79 3053 80 3056 83 3057 84 3060 87 3061 88 3064 91 3065 92 3068 95 3069 96 3072 99 3074 101 3075 102 3076 101 3077 103 3078 101 3079 104 3080 101 3081 105 3082 101 3083 106 3084 101 3085 107 3086 101 3087 108 3088 101 3089 109 3090 101 3091 110 3092 101 3093 111 3094 101 3095 112 3096 101 3097 113 3098 101 3099 114 3100 101 3101 115 3102 101 3103 116 3104 101 3105 117 3106 101 3107 118 3108 101 3109 119 3110 101 3111 120 3112 101 3113 121 3114 101 3115 122 3116 101 3117 123 3118 101 3119 124 3120 101 3121 125 3122 101 3123 126 3124 101 3125 127 3126 101 3127 128 3128 101 3129 129 3130 101 3131 130 3132 101 3133 131 3134 101 3135 132 3136 101 3137 133 3138 101 3139 134 3140 101 3141 135 3142 101 3143 136 3144 101 3145 137 3146 101 3147 138 3148 101 3149 139 3150 101 3151 140 3152 101 3153 141 3154 101 3155 142 3156 101 3157 143 3158 101 3159 144 3160 101 3161 145 3162 101 3163 146 3164 101 3165 147 3166 101 3167 99 3169 152 3170 153 3172 155 3173 157 3174 155 3175 164 3176 155 3177 179 3178 155 3179 186 3180 155 3181 195 3182 155 3183 204 3184 155 3185 211 3186 155 3187 218 3188 155 3189 227 3190 155 3191 236 3192 155 3193 245 3194 155 3195 254 3196 155 3197 265 3198 155 3199 274 3200 155 3201 283 3202 155 3203 294 3204 155 3205 301 3206 155 3207 312 3208 155 3209 320 3210 155 3211 153 3213 325 3214 326 3216 328 3217 330 3218 328 3219 339 3220 328 3221 352 3222 328 3223 363 3224 328 3225 370 3226 328 3227 379 3228 328 3229 392 3230 328 3231 399 3232 328 3233 406 3234 328 3235 413 3236 328 3237 420 3238 328 3239 426 3240 328 3241 326 3243 431 3244 432 3245 433 3246 432 3247 434 3248 432 3249 431 3251 439 3252 440 3253 441 3254 440 3255 442 3256 440 3257 443 3258 440 3259 444 3260 440 3261 439 3263 450 3264 451 3265 452 3266 451 3267 453 3268 451 3269 454 3270 451 3271 450 3273 459 3274 460 3275 461 3276 460 3277 462 3278 460 3279 463 3280 460 3281 464 3282 460 3283 465 3284 460 3285 466 3286 460 3287 467 3288 460 3289 468 3290 460 3291 469 3292 460 3293 470 3294 460 3295 471 3296 460 3297 472 3298 460 3299 473 3300 460 3301 474 3302 460 3303 475 3304 460 3305 476 3306 460 3307 477 3308 460 3309 478 3310 460 3311 479 3312 460 3313 480 3314 460 3315 481 3316 460 3317 482 3318 460 3319 483 3320 460 3321 484 3322 460 3323 485 3324 460 3325 486 3326 460 3327 487 3328 460 3329 488 3330 460 3331 489 3332 460 3333 490 3334 460 3335 491 3336 460 3337 492 3338 460 3339 493 3340 460 3341 494 3342 460 3343 495 3344 460 3345 496 3346 460 3347 459 3349 501 3350 502 3351 503 3352 502 3353 504 3354 502 3355 505 3356 502 3357 506 3358 502 3359 507 3360 502 3361 501 3363 512 3364 513 3365 514 3366 513 3367 515 3368 513 3369 516 3370 513 3371 517 3372 513 3373 518 3374 513 3375 519 3376 513 3377 520 3378 513 3379 521 3380 513 3381 522 3382 513 3383 523 3384 513 3385 524 3386 513 3387 525 3388 513 3389 526 3390 513 3391 527 3392 513 3393 528 3394 513 3395 529 3396 513 3397 530 3398 513 3399 531 3400 513 3401 532 3402 513 3403 533 3404 513 3405 534 3406 513 3407 535 3408 513 3409 536 3410 513 3411 537 3412 513 3413 538 3414 513 3415 539 3416 513 3417 540 3418 513 3419 541 3420 513 3421 542 3422 513 3423 543 3424 513 3425 544 3426 513 3427 545 3428 513 3429 546 3430 513 3431 547 3432 513 3433 548 3434 513 3435 549 3436 513 3437 550 3438 513 3439 551 3440 513 3441 512 3443 558 3444 559 3445 560 3446 559 3447 561 3448 559 3449 562 3450 559 3451 564 3454 565 3455 564 3456 566 3457 564 3458 567 3459 564 3460 568 3461 564 3463 571 3464 564 3465 573 3466 564 3467 575 3470 576 3471 575 3472 577 3473 575 3475 580 3476 575 3477 583 3480 584 3481 583 3482 585 3483 583 3484 586 3485 583 3486 587 3487 583 3488 588 3489 583 3491 591 3492 583 3493 593 3494 583 3495 595 3498 596 3499 595 3500 597 3501 595 3503 600 3504 595 3505 602 3506 595 3507 603 3508 595 3509 604 3510 595 3511 605 3512 595 3513 606 3514 595 3515 608 3518 609 3519 608 3520 610 3521 608 3523 613 3524 608 3525 615 3526 608 3527 617 3530 618 3531 617 3532 619 3533 617 3535 622 3536 617 3537 624 3538 617 3539 625 3540 617 3541 558 3543 632 3544 633 3545 634 3546 633 3547 635 3548 633 3549 636 3550 633 3551 637 3552 633 3553 638 3554 633 3555 639 3556 633 3557 640 3558 633 3559 641 3560 633 3561 642 3562 633 3563 643 3564 633 3565 644 3566 633 3567 632 3569 650 3570 651 3571 652 3573 654 3574 655 3577 658 3578 659 3579 660 3581 662 3582 663 3583 664 3584 665 3587 668 3588 665 3590 674 3591 675 3592 676 3595 679 3596 680 3598 681 3599 682 3600 683 3601 682 3603 689 3604 690 3605 691 3608 694 3611 695 3612 696 3614 698 3615 699 3618 702 3619 703 3620 704 3621 705 3623 707 3624 708 3627 711 3628 712 3629 711 3631 719 3632 720 3633 721 3636 724 3637 721 3639 730 3640 731 3641 730 3643 737 3644 738 3645 739 3647 740 3648 739 3650 745 3651 746 3654 747 3657 750 3658 751 3661 754 3662 755 3665 758 3666 755 3668 763 3669 764 3670 763 3672 774 3673 786 3674 774 3677 790 3678 791 3679 790 3680 792 3681 790 3682 793 3683 790 3684 794 3685 790 3686 795 3687 790 3688 796 3689 790 3690 797 3691 790 3692 798 3693 790 3694 774 3697 803 3698 804 3699 803 3700 805 3701 803 3702 806 3703 803 3704 807 3705 803 3706 808 3707 803 3708 774 3711 814 3712 815 3713 814 3714 816 3715 814 3716 817 3717 814 3718 818 3719 814 3720 819 3721 814 3722 820 3723 814 3724 821 3725 814 3726 774 3729 826 3730 774 3733 830 3734 774 3737 835 3738 836 3739 835 3740 837 3741 835 3742 838 3743 835 3744 774 3747 843 3748 844 3749 843 3750 845 3751 843 3752 846 3753 843 3754 774 3757 851 3758 852 3759 851 3760 853 3761 851 3762 854 3763 851 3764 774 3767 860 3768 861 3769 860 3770 862 3771 860 3772 863 3773 860 3774 864 3775 860 3776 774 3779 870 3780 871 3781 870 3782 872 3783 870 3784 873 3785 870 3786 874 3787 870 3788 774 3791 880 3792 881 3793 880 3794 882 3795 880 3796 883 3797 880 3798 774 3801 889 3802 890 3803 889 3804 891 3805 889 3806 892 3807 889 3808 774 3811 897 3812 898 3813 897 3814 899 3815 897 3816 900 3817 897 3818 774 3821 905 3822 906 3823 905 3824 907 3825 905 3826 908 3827 905 3828 774 3831 914 3832 915 3833 914 3834 916 3835 914 3836 774 3838 921 3839 926 3840 921 3842 931 3843 938 3844 939 3845 938 3846 940 3847 938 3848 941 3849 938 3850 931 3852 947 3853 953 3854 954 3855 953 3856 955 3857 953 3858 956 3859 953 3860 947 3863 961 3864 962 3865 961 3866 963 3867 961 3868 964 3869 961 3870 947 3873 969 3874 970 3875 969 3876 971 3877 969 3878 972 3879 969 3880 947 3883 977 3884 978 3885 977 3886 979 3887 977 3888 980 3889 977 3890 947 3893 986 3894 987 3895 986 3896 988 3897 986 3898 947 3900 1019 3901 1020 3902 1021 3903 1022 3904 1023 3905 1024 3906 1025 3907 1026 3908 1027 3910 1029 3911 1030 3914 1033 3915 1034 3917 1036 3919 1038 3920 1039 3922 1041 3923 1042 3925 1044 3926 1045 3929 1048 3931 1050 3932 1051 3933 1052 3935 1054 3936 1055 3941 1060 3942 1055 3944 1064 3945 1065 3946 1064 3948 1069 3949 1070 3950 1069 3952 1075 3953 1076 3959 1077 3962 1079 3963 1080 3966 1083 3967 1084 3968 1083 3970 1088 3971 1089 3972 1090 3974 1091 3976 1092 3979 1094 3980 1095 3983 1098 3984 1095 3986 1102 3987 1103 3988 1104 3989 1103 3991 1109 3992 1110 3994 1112 3995 1113 3998 1116 3999 1117 4000 1116 4002 1121 4003 1122 4005 1124 4006 1125 4009 1128 4010 1125 4012 1132 4013 1133 4014 1134 4017 1137 4018 1134 4020 1141 4021 1142 4022 1141 4024 1147 4025 1148 4027 1150 4028 1151 4031 1154 4032 1151 4034 1159 4035 1160 4036 1161 4039 1162 4049 1163 4059 1164 4061 1166 4062 1167 4065 1170 4066 1171 4069 1174 4070 1175 4073 1178 4074 1175 4076 1182 4077 1183 4079 1185 4080 1186 4083 1189 4084 1186 4086 1192 4087 1193 4088 1192 4090 1281 4091 1282 4092 1283 4093 1284 4094 1285 4095 1286 4096 1287 4097 1288 4098 1289 4099 1290 4100 1291 4101 1292 4102 1293 4103 1294 4105 1297 4106 1298 4107 1299 4109 1300 4116 1301 4122 1302 4123 1303 4124 1304 4125 1305 4126 1306 4127 1307 4128 1308 4129 1298 4130 1297 4132 1312 4133 1313 4134 1314 4135 1315 4136 1314 4138 1319 4139 1320 4147 1321 4148 1322 4149 1323 4151 1325 4152 1327 4153 1328 4154 1329 4155 1330 4157 1333 4158 1334 4159 1335 4161 1338 4162 1339 4163 1340 4164 1341 4166 1344 4167 1345 4168 1346 4170 1349 4171 1350 4172 1351 4173 1352 4174 1353 4175 1354 4177 1357 4182 1358 4189 1359 4196 1362 4199 1366 4200 1362 4202 1371 4203 1372 4205 1374 4208 1375 4209 1374 4210 1376 4211 1374 4212 1377 4213 1374 4215 1380 4216 1381 4217 1382 4218 1383 4219 1384 4220 1385 4221 1386 4222 1387 4223 1388 4224 1391 4226 1393 4227 1394 4228 1395 4229 1396 4230 1397 4231 1398 4232 1399 4233 1400 4234 1401 4235 1402 4236 1403 4237 1394 4238 1393 4240 1407 4241 1408 4242 1409 4243 1410 4244 1411 4245 1412 4247 1414 4248 1416 4250 1419 4252 1422 4253 1423 4256 1427 4257 1423 4259 1438 4261 1442 4262 1443 4263 1444 4269 1446 4273 1455 4274 1456 4276 1458 4280 1459 4287 1460 4290 1461 4294 1465 4296 1458 4300 1468 4301 1458 4303 1473 4304 1474 4305 1475 4307 1477 4308 1478 4314 1479 4316 1481 4317 1482 4318 1483 4322 1487 4327 1488 4328 1487 4330 1541 4340 1542 4352 1545 4365 1552 4366 1554 4372 1555 4375 1553 4391 1599 4392 1600 4398 1601 4399 1600 4401 1604 4402 1605 4408 1606 4409 1608 4412 1609 4413 1610 4416 1613 4417 1614 4420 1617 4421 1618 4424 1621 4425 1622 4428 1626 4429 1627 4435 1629 4436 1630 4439 1633 4440 1630 4442 1636 4443 1637 4444 1636 4446 1641 4449 1642 4453 1646 4454 1647 4455 1648 4456 1649 4462 1650 4468 1651 4469 1652 4470 1651 4472 1662 4473 1663 4474 1664 4475 1665 4476 1666 4477 1667 4478 1668 4479 1669 4480 1670 4481 1671 4482 1672 4483 1663 4484 1662 4486 1676 4487 1677 4488 1679 4492 1680 4493 1681 4495 1683 4496 1684 4502 1685 4503 1686 4504 1687 4505 1688 4506 1689 4510 1712 4511 1713 4512 1714 4515 1717 4516 1718 4517 1719 4519 1721 4520 1722 4521 1723 4522 1724 4527 1763 4528 1772 4529 1763 4531 1783 4532 1784 4533 1785 4534 1788 4536 1791 4537 1792 4538 1791 4540 1795 4541 1796 4544 1797 4545 1798 4547 1800 4548 1801 4552 1805 4553 1806 4559 1807 4560 1806 4562 1810 4563 1811 4570 1810 4572 1815 4573 1816 4574 1817 4575 1818 4576 1820 4577 1818 4579 1829 4580 1830 4586 1831 4596 1832 4597 1831 4599 1835 4600 1836 4606 1837 4607 1836 4609 1841 4610 1842 4616 1843 4617 1842 4619 1846 4620 1847 4623 1848 4624 1849 4628 1853 4629 1849 4631 1857 4632 1858 4633 1857 4635 1862 4636 1863 4642 1864 4649 1865 4651 1867 4652 1868 4655 1871 4656 1868 4658 1874 4659 1875 4665 1876 4666 1877 4667 1878 4668 1879 4669 1880 4670 1881 4671 1882 4672 1883 4673 1884 4674 1885 4680 1890 4681 1891 4687 1892 4695 1894 4696 1895 4697 1896 4698 1897 4701 1900 4702 1901 4703 1902 4707 1903 4710 1906 4713 1907 4715 1908 4718 1911 4721 1912 4722 1913 4723 1914 4726 1917 4729 1920 4730 1921 4731 1922 4734 1925 4735 1926 4736 1927 4737 1928 4741 1932 4742 1928 4744 1937 4745 1938 4746 1939 4747 1940 4749 1942 4750 1943 4751 1944 4754 1947 4755 1949 4758 1950 4759 1951 4760 1950 4761 1953 4762 1950 4763 1955 4764 1950 4766 1958 4767 1959 4768 1960 4772 1964 4773 1960 4775 1967 4776 1968 4782 1969 4788 1970 4794 1972 4795 1973 4798 1976 4799 1979 4802 1980 4805 1981 4806 1982 4807 1983 4808 1984 4812 1985 4815 1988 4818 1989 4819 1990 4820 1991 4821 1992 4825 1993 4829 1997 4832 1998 4838 2000 4839 2001 4840 2002 4845 2008 4846 2009 4852 2010 4858 2012 4859 2013 4860 2014 4864 2018 4867 2019 4868 2020 4871 2023 4874 2024 4875 2025 4876 2026 4879 2030 4880 2031 4881 2032 4887 2033 4888 2034 4893 2041 4894 2042 4900 2043 4906 2044 4912 2046 4913 2047 4914 2048 4917 2051 4920 2052 4921 2053 4922 2054 4925 2057 4931 2058 4932 2059 4934 2061 4935 2062 4938 2065 4939 2066 4942 2069 4943 2070 4944 2071 4946 2073 4947 2074 4948 2075 4951 2078 4957 2079 4959 2082 4960 2083 4961 2084 4962 2085 4966 2086 4970 2090 4973 2094 4974 2095 4975 2096 4976 2097 4977 2098 4978 2099 4981 2103 4982 2104 4988 2105 4994 2106 4995 2107 4996 2108 4999 2112 5000 2113 5001 2114 5007 2115 5008 2117 5011 2118 5012 2119 5015 2122 5018 2123 5019 2124 5024 2129 5025 2130 5031 2131 5037 2133 5038 2134 5044 2136 5052 2140 5053 2141 5056 2144 5057 2145 5060 2148 5061 2149 5064 2152 5065 2153 5068 2156 5069 2157 5070 2158 5072 2160 5073 2161 5074 2162 5075 2163 5081 2170 5082 2171 5084 2172 5085 2173 5086 2174 5087 2173 5089 2177 5090 2178 5091 2179 5092 2180 5095 2183 5096 2184 5097 2185 5098 2186 5100 2188 5101 2189 5104 2190 5108 2194 5111 2195 5112 2196 5113 2197 5114 2198 5115 2199 5118 2202 5119 2203 5120 2204 5121 2205 5124 2208 5125 2209 5128 2214 5129 2215 5130 2216 5133 2218 5139 2219 5141 2222 5147 2223 5153 2224 5155 2227 5156 2228 5162 2236 5163 2237 5165 2239 5166 2240 5169 2242 5170 2243 5171 2244 5177 2353 5178 2354 5179 2355 5180 2358 5182 2365 5183 2366 5184 2367 5185 2368 5186 2369 5187 2370 5188 2371 5189 2372 5190 2373 5191 2366 5192 2365 5194 2378 5195 2379 5196 2381 5198 2383 5207 2388 5208 2389 5210 2391 5211 2392 5212 2393 5213 2394 5214 2395 5215 2396 5216 2398 5217 2399 5218 2400 5219 2401 5220 2402 5221 2403 5222 2404 5223 2405 5224 2406 5225 2407 5226 2398 5227 2410 5228 2412 5231 2413 5235 2414 5237 2415 5238 2416 5239 2417 5240 2418 5241 2419 5242 2420 5243 2414 5247 2413 5252 2429 5253 2430 5259 2431 5260 2432 5261 2433 5262 2434 5263 2436 5266 2438 5267 2439 5268 2440 5269 2441 5270 2442 5271 2443 5273 2445 5274 2446 5275 2447 5279 2451 5280 2452 5281 2453 5284 2456 5285 2457 5287 2459 5289 2460 5290 2461 5291 2462 5292 2463 5293 2464 5294 2465 5295 2466 5296 2467 5297 2459 5299 2470 5300 2471 5302 2473 5303 2474 5306 2477 5315 2551 5316 2552 5317 2553 5318 2556 5321 2558 5322 2559 5323 2560 5324 2561 5325 2562 5326 2563 5327 2564 5329 2565 5330 2564 5332 2569 5333 2570 5343 2569 5345 2574 5346 2575 5350 2578 5351 2579 5352 2578 5354 2583 5355 2584 5373 2585 5375 2586 5376 2588 5379 2589 5382 2590 5387 2593 5390 2594 5394 2598 5395 2599 5405 2600 5406 2601 5407 2602 5408 2603 5411 2606 5412 2607 5429 2608 5433 2612 5434 2613 5435 2614 5437 2616 5440 2617 5443 2620 5445 2621 5446 2622 5447 2623 5451 2629 5452 2630 5453 2631 5456 2634 5458 2636 5459 2637 5460 2638 5463 2641 5464 2642 5465 2643 5467 2645 5468 2646 5470 2648 5490 2651 5491 2648 5493 2656 5494 2657 5500 2659 5501 2660 5504 2663 5506 2664 5510 2665 5515 2667 5516 2668 5519 2671 5521 2672 5522 2673 5529 2677 5530 2678 5531 2679 5533 2681 5534 2682 5544 2683 5547 2686 5553 2687 5555 2689 5556 2690 5557 2691 5561 2695 5562 2691 5564 2699 5565 2700 5567 2702 5568 2703 5574 2705 5575 2706 5576 2707 5577 2708 5581 2712 5582 2708 5584 2717 5585 2718 5586 2719 5588 2721 5589 2722 5592 2725 5597 2726 5598 2727 5599 2728 5604 2730 5605 2731 5606 2732 5626 2735 5630 2739 5633 2742 5634 2743 5635 2744 5636 2745 5637 2747 5638 2748 5639 2749 5640 2750 5641 2751 5642 2752 5643 2753 5644 2754 5645 2755 5646 2756 5647 2757 5648 2758 5649 2761 5652 2765 5653 2766 5663 2767 5664 2769 5670 2770 5671 2769 5672 2771 5673 2769 5674 2772 5675 2769 5676 2773 5677 2769 5679 2776 5682 2779 5683 2780 5689 2781 5695 2782 5698 2783 5700 2785 5701 2786 5704 2789 5708 2791 5711 2792 5713 2794 5719 2798 5720 2799 5721 2800 5722 2801 5744 2805 5745 2806 5746 2807 5747 2808 5769 2812 5770 2813 5775 2820 5776 2821 5777 2822 5780 2825 5783 2827 5786 2828 5790 2832 5792 2833 5795 2838 5796 2839 5797 2840 5799 2842 5800 2843 5801 2844 5811 2845 5814 2848 5819 2849 5820 2850 5821 2851 5822 2852 5823 2853 5827 2854 5828 2855 5829 2856 5833 2860 5835 2862 5836 2863 5837 2864 5840 2867 5846 2869 5849 2870 5850 2871 5854 2875 5855 2876 5857 2878 5858 2879 5859 2880 5864 2885 5866 2887 5867 2888 5870 2889 5874 2893 5875 2894 5878 2897 5879 2898 5882 2901 5883 2902 5884 2903 5885 2902 5887 2906 5888 2907 5890 2909 5891 2910 5892 2911 5896 2915 5913 2917 5914 2918 5915 2919 5916 2920 5920 2924 5938 2928 5939 2929 5940 2930 5943 2933 5944 2934 5947 2937 5948 2938 5949 2939 5953 2995 5954 2996 5955 2995 5957 3000 5958 3001 5959 3002 5960 3003 5961 3004 5962 3005 5963 3006 5964 3007 5965 3008 5966 3009 5967 3010 5968 3011 5970 3013 5971 3014 5980 3001 5982 3017 5983 3018 5987 3023 5988 3024 5989 3025 5990 3026 5994 3032 5995 3033 6001 3035 6002 3036 6005 3039 6011 3040 6012 3041 6013 3042 6014 3043 6015 3044 6016 3045 6020 3046 6023 3048 6029 3049 6035 3050 6041 3051 6044 3055 6045 3056 6051 3057 6057 3059 6058 3060 6061 3063 6067 3064 6068 3065 6069 3066 6070 3067 6071 3068 6072 3069 6073 3070 6079 3074 6080 3075 6086 3076 6092 3078 6093 3079 6096 3082 6104 3084 6105 3085 6108 3088 6109 3089 6110 3090 6111 3091 6112 3092 6116 3093 6122 3098 6123 3099 6129 3100 6135 3101 6137 3103 6138 3104 6141 3107 6142 3108 6143 3109 6144 3110 6145 3111 6151 3115 6152 3116 6153 3117 6159 3119 6162 3120 6165 3123 6167 3125 6168 3126 6169 3127 6172 3130 6173 3131 6175 3133 6176 3134 6180 3138 6184 3142 6185 3143 6188 3146 6189 3147 6192 3150 6193 3151 6196 3154 6197 3155 6200 3158 6201 3159 6204 3162 6205 3163 6206 3164 6207 3165 6213 3167 6216 3168 6219 3169 6223 3173 6228 3227 6229 3228 6230 3229 6232 3231 6233 3232 6234 3233 6235 3234 6238 3237 6241 3241 6242 3242 6243 3243 6247 3261 6250 3264 6251 3265 6252 3266 6258 3268 6259 3269 6261 3270 6268 3273 6273 3277 6274 3278 6301 3277 6303 3282 6304 3283 6306 3285 6307 3286 6309 3287 6310 3288 6311 3290 6316 3292 6321 3298 6322 3299 6323 3300 6329 3301 6334 3304 6337 3308 6338 3309 6340 3311 6341 3312 6342 3313 6343 3314 6344 3315 6346 3316 6347 3317 6348 3318 6363 3319 6365 3321 6366 3322 6369 3325 6371 3327 6372 3328 6375 3331 6376 3332 6391 3333 6392 3334 6393 3335 6395 3337 6396 3338 6401 3607 6403 3613 6404 3614 6406 3615 6407 3616 6409 3618 6410 3619 6413 3622 6415 3624 6416 3625 6417 3626 6418 3627 6419 3628 6421 3630 6422 3631 6425 3634 6429 3635 6430 3636 6434 3640 6435 3641 6437 3642 6439 3644 6440 3645 6445 3647 6452 3651 6453 3652 6457 3657 6458 3658 6459 3659 6460 3660 6461 3661 6464 3664 6470 3665 6471 3667 6474 3668 6477 3671 6481 3714 6483 3716 6484 3717 6487 0", {"rivet/language.rivet", 0, "rivet/text.rivet", 627, "rules.rivet", 770, "look.rivet", 1278, "rivet/hits.rivet", 1428, "body.rivet", 1489, "rivet/note.rivet", 1691, "rivet/prelude.rivet", 1705, "items.rivet", 1727, "hall.rivet", 2348, "sounds.rivet", 2478, "foes.rivet", 2504, "guns.rivet", 2984, "rivet/round.rivet", 3226, "waves.rivet", 3245, "hands.rivet", 3341, "melee.rivet", 3599, "main.rivet", 3710}, debug.info(1, "l") - 17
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

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}
local rivet_in_heard = {}

local function rivet_in_run(h: any, player: Player)
	if h.live and h.stays[player] == nil then
		local stay = rivet_life()
		h.stays[player] = stay
		task.spawn(h.f, player, stay)
	end
end

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)

	for _, h in table.clone(rivet_in_heard) do
		rivet_in_run(h, player)
	end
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

	for _, h in table.clone(rivet_in_heard) do
		local stay = h.stays[player]

		if stay ~= nil then
			h.stays[player] = nil
			rivet_life_end(stay)
		end
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
end

local function rivet_game_entered(): any
	return {
		Connect = function(_, f)
			local h = { f = f, stays = {}, live = true }
			table.insert(rivet_in_heard, h)

			for _, player in table.clone(rivet_in_list) do
				rivet_in_run(h, player)
			end

			return {
				Disconnect = function()
					if not h.live then
						return
					end

					h.live = false
					local i = table.find(rivet_in_heard, h)

					if i ~= nil then
						table.remove(rivet_in_heard, i)
					end

					for player, stay in h.stays do
						h.stays[player] = nil
						rivet_life_end(stay)
					end
				end,
			}
		end,
	}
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

function rivet_top.grouped(n: number, places: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local text: string = string.format(`%.{places}f`, math.abs(n))
	local _1 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _1[1], _1[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

@native function rivet_top.short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _2 = math.floor(math.abs(n))
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _2)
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
		return rivet_top.grouped(n, 0, language) .. " " .. one
	end

	return rivet_top.grouped(n, 0, language) .. " " .. (many or one .. "s")
end

function rivet_top.plural(n: number, language: number)
	return rivet_top.plural_of(n, language)
end

function rivet_top.ordinal(n: number, language: number)
	local number: string = rivet_top.grouped(n, 0, language)
	local _3 = rivet_tuple(2, rivet_top.ordinal_parts(rivet_top.ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _3[1], _3[2]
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

@native function rivet_top.Kind_rounds(self: number)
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
	local _4 = math.floor((2 + wave) * more)
	if _4 * 0 ~= 0 then rivet_whole("math.floor") end
	local brawlers: number = _4
	local gunners: number

	if wave >= 2 then
		local _5 = math.floor(wave / 2 * more)
		if _5 * 0 ~= 0 then rivet_whole("math.floor") end
		gunners = _5
	else
		gunners = 0
	end

	local bearers: number

	if wave >= 3 then
		local _6 = math.floor((wave - 1) / 2 * more)
		if _6 * 0 ~= 0 then rivet_whole("math.floor") end
		bearers = _6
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

local function piece(model, name: string, size: vector, at: CFrame, color: Color3, material, size_get, size_sets, at_get, at_sets)
	local _7 = Instance.new("Part")
	_7.Name = name

	local function _8()
		local size: vector = if size_get then size_get() else size
		_7.Size = size
	end

	rivet_follow_given(_7, _8, size_sets)

	local function _9()
		local at: CFrame = if at_get then at_get() else at
		_7.CFrame = at
	end

	rivet_follow_given(_7, _9, at_sets)
	_7.Color = color
	_7.Material = material
	_7.Anchored = true
	_7.CanCollide = false
	_7.CanTouch = false
	_7.CanQuery = false
	_7.Parent = model
	return _7
end

function rivet_top.ball(model, name: string, size: number, at: vector, color: Color3, material)
	local part = piece(model, name, Vector3.new(size, size, size), CFrame.new(at), color, material)
	part.Shape = Enum.PartType.Ball
	return part
end

@native function rivet_top.item_model(kind: number, kind_get, kind_sets)
	local model = Instance.new("Model")

	local function _10()
		local kind: number = if kind_get then kind_get() else kind
		model.Name = Kind_name(kind)
	end

	rivet_follow_given(model, _10, kind_sets)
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
		local function tall_get()
			local kind: number = if kind_get then kind_get() else kind
			return if kind == 6 then 0.9 else 0.65
		end

		local function _11()
			local tall: number = tall_get()
			return Vector3.new(0.24, tall, 0.32)
		end

		piece(model, "Body", _11(), CFrame.new(0, 0, 0), IRON, Enum.Material.Metal, _11, kind_sets)

		local function _12()
			local tall: number = tall_get()
			return CFrame.new(0, tall / 2, 0)
		end

		piece(model, "Rounds", Vector3.new(0.16, 0.08, 0.24), _12(), BRASS, Enum.Material.Metal, nil, nil, _12, kind_sets)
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
		local _13 = Instance.new("Part")
		_13.Name = name
		_13.Size = size
		_13.CFrame = at
		_13.Color = c
		_13.Material = material
		_13.Anchored = true
		_13.CanCollide = false
		_13.CanTouch = false
		_13.Parent = model
		return _13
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

	for _, player in rivet_playing() do
		local body, _14, _15 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_15.Position - at)

		if distance <= reach and _14.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _16(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _16)
	return near
end

Smith.loaded:Connect(rivet_thread("`on` at body.rivet:52", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _17 = Instance.new("Folder")
		_17.Name = "leaderstats"
		_17.Parent = rivet_player
		rivet_board = _17
	end

	do
		local _18 = Instance.new("IntValue")
		_18.Name = "Coins"

		local function _19()
			_18.Value = rivet_it.coins
		end

		rivet_follow(_18, _19, rivet_shows[8])
		_18.Parent = rivet_board
	end

	do
		local _20 = Instance.new("IntValue")
		_20.Name = "Best wave"

		local function _21()
			_20.Value = rivet_it.best_wave
		end

		rivet_follow(_20, _21, rivet_shows[7])
		_20.Parent = rivet_board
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
	local _22 = Instance.new("Part")
	_22.Name = player.Name .. " " .. rivet_top.rivet_show_Hand(hand)
	_22.Size = Vector3.new(0.45, 0.35, 0.7)
	_22.Color = rivet_top.SKIN
	_22.Material = Enum.Material.SmoothPlastic
	_22.Anchored = true
	_22.CanCollide = false
	_22.CanQuery = false
	_22.CanTouch = false
	_22.Parent = parent
	return rivet_tag(_22, "HandPart", "owner_id", player.UserId, "hand", rivet_names_Hand[hand + 1])
end

rivet_game_entered():Connect(rivet_thread("`on` at body.rivet:187", function(player, stay)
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
end, true))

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
	return rivet_tag(model, "Item", "kind", rivet_names_Kind[kind + 1], "rounds", rivet_top.Kind_rounds(kind), "loaded", Kind_is_gun(kind), "chambered", Kind_is_gun(kind))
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
	local _23 = buffer.create(9)
	buffer.writeu8(_23, 0, hand)
	buffer.writef64(_23, 1, 0.3)
	remote_buzz:FireClient(player, _23)
end

function rivet_top.from_rack(player, hand: number, kind: number, at: CFrame)
	local smith: {any} = Smith.saves[player]

	if smith == nil then
		return
	end

	local _24 = Grasps.of[player]

	if _24 == nil then
		return
	end

	local mine: {any} = _24.given

	if not (smith.owned[kind] ~= nil) then
		if not rivet_top.shop_open then
			remote_tell:FireClient(player, "The rack sells between waves")
			return
		end

		if smith.coins < Kind_price(kind) then
			remote_tell:FireClient(player, `The {rivet_rich(Kind_name(kind))} costs {rivet_rich(coins_text(Kind_price(kind)))}`)
			local _25 = buffer.create(9)
			buffer.writeu8(_25, 0, hand)
			buffer.writef64(_25, 1, 0.1)
			remote_buzz:FireClient(player, _25)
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
			local _26 = buffer.create(9)
			buffer.writeu8(_26, 0, hand)
			buffer.writef64(_26, 1, 0.2)
			remote_buzz:FireClient(player, _26)
			return
		end

		local support: vector? = rivet_top.Kind_support(rivet_Item_kind(gun))

		if support ~= nil then
			if not rivet_Item_both(gun) and vector.magnitude(rivet_top.point_on(gun, support) - at.Position) <= 0.5 then
				grasp.support = gun
				gun:SetAttribute("both", true)
				local _27 = buffer.create(9)
				buffer.writeu8(_27, 0, hand)
				buffer.writef64(_27, 1, 0.2)
				remote_buzz:FireClient(player, _27)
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
			local _28 = buffer.create(9)
			buffer.writeu8(_28, 0, hand)
			buffer.writef64(_28, 1, 0.2)
			remote_buzz:FireClient(player, _28)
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

rivet_game_entered():Connect(rivet_thread("`on` at items.rivet:429", function(player, stay)
	stay:Connect(rivet_thread("`on` at items.rivet:430", @native function()
		rivet_top.drop_all(player)

		for _, item in rivet_tagged("Item", "Model") do
			if holders[item] == player then
				holders[item] = nil
				item:Destroy()
			end
		end
	end, true))
end, true))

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

	for _, other in rivet_playing() do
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
		local _29 = rivet_Item_place(item)

		if _29 == 1 then
			local to: CFrame = held_frame(item)

			if to == nil then
				continue
			end

			item:PivotTo(follow(item:GetPivot(), to, Kind_weight(rivet_Item_kind(item)), dt))
		elseif _29 == 2 then
			local owner = holders[item]

			if owner == nil then
				continue
			end

			local spot: CFrame = rivet_top.slot_at(owner, rivet_Item_slot(item))

			if spot == nil then
				continue
			end

			item:PivotTo(spot)
		elseif _29 == 3 then
			local speed: vector = flights[item] or Vector3.new(0, 0, 0)
			rivet_top.fly(item, speed, dt)
		else
		end
	end
end, true))

local _30 = rivet_thread("`every` at items.rivet:509", @native function()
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

rivet_top.every(5, _30, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_top.SPAWN = Vector3.new(0, 3, 24)
rivet_top.GALLERY = Vector3.new(0, 27, 62)
rivet_top.RACK_AT = Vector3.new(0, 0, -58)
rivet_top.DOORS = {Vector3.new(-60, 0, -40), Vector3.new(60, 0, -40), Vector3.new(-60, 0, 40), Vector3.new(60, 0, 40)}

@native local function block(name: string, size: vector, at: CFrame, color: Color3, material, parent)
	local _31 = Instance.new("Part")
	_31.Name = name
	_31.Size = size
	_31.CFrame = at
	_31.Color = color
	_31.Material = material
	_31.Anchored = true
	_31.Parent = parent
	return _31
end

@native function rivet_top.furnace(at: vector, parent)
	block("Furnace", Vector3.new(9, 30, 9), CFrame.new(at + Vector3.new(0, 15, 0)), rivet_top.RUST, Enum.Material.Brick, parent)
	local mouth = block("Mouth", Vector3.new(5, 4, 0.4), CFrame.new(at + Vector3.new(0, 3, -4.6)), EMBER, Enum.Material.Neon, parent)

	do
		local _32 = Instance.new("PointLight")
		_32.Color = EMBER
		_32.Brightness = 3
		_32.Range = 28
		_32.Parent = mouth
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
		local _33 = Instance.new("Part")
		_33.Name = Kind_name(kind) .. " spot"
		_33.Size = Vector3.new(2, 2, 2)
		_33.CFrame = CFrame.new(at)
		_33.Transparency = 1
		_33.Anchored = true
		_33.CanCollide = false
		_33.CanQuery = false
		_33.CanTouch = false
		_33.Parent = parent
		rivet_tag(_33, "RackSpot", "kind", rivet_names_Kind[kind + 1])
		local price: string = if Kind_price(kind) == 0 then "free" else coins_text(Kind_price(kind))
		local part_ = block(Kind_name(kind) .. " sign", Vector3.new(5, 1.4, 0.2), CFrame.new(rivet_top.RACK_AT + Vector3.new(x, 1.4, -0.6)), PANEL, Enum.Material.SmoothPlastic, parent)

		do
			local surfacegui = Instance.new("SurfaceGui")
			surfacegui.Face = Enum.NormalId.Front

			do
				do
					local _34 = Instance.new("TextLabel")
					_34.Text = Kind_name(kind) .. "\n" .. price
					_34.Size = UDim2.new(1, 0, 1, 0)
					_34.BackgroundTransparency = 1
					_34.TextColor3 = BRASS
					_34.TextScaled = true
					_34.Font = Enum.Font.BuilderSansBold
					_34.Parent = surfacegui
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
		local _35 = Instance.new("SpawnLocation")
		_35.Name = "Start"
		_35.Size = Vector3.new(10, 1, 10)
		_35.CFrame = CFrame.new(rivet_top.SPAWN + Vector3.new(0, -3.4, 0))
		_35.Color = IRON
		_35.Material = Enum.Material.DiamondPlate
		_35.Anchored = true
		_35.Neutral = true
		_35.Parent = hall
	end

	block("Bench", Vector3.new(10, 3.2, 3), CFrame.new(Vector3.new(0, 1.6, 12)), WOOD, Enum.Material.Wood, hall)
	rivet_top.rack(hall)

	for _, at: vector in {Vector3.new(-3, 3.6, 12), Vector3.new(3, 3.6, 12), Vector3.new(-30, 0.4, 0), Vector3.new(30, 0.4, 6), Vector3.new(10, 0.4, -30), Vector3.new(-14, 0.4, -20)} do
		make_item(7, CFrame.new(at))
	end

	do
		local _36 = Instance.new("PointLight")
		_36.Color = LIGHT
		_36.Brightness = 1
		_36.Range = 40
		_36.Parent = block("Lamp", Vector3.new(2, 1, 2), CFrame.new(0, 38, 0), LIGHT, Enum.Material.Neon, hall)
	end
end

local automatons: {any} = {}
local bolts: {any} = {}
rivet_top.scraps = {}
rivet_top.standing = 0
rivet_syncs[1] = rivet_sync(function() return rivet_top.standing end, function(v) remote_synced_standing:FireAllClients(rivet_pack.synced_standing(v)) end, function(p, v) remote_synced_standing:FireClient(p, rivet_pack.synced_standing(v)) end)

@native local function spawn_foe(foe: number, at: vector)
	local model = rivet_top.foe_model(foe)
	model:PivotTo(CFrame.new(at))
	model.Parent = workspace
	local automaton: {any} = {foe = foe, model = model, at = at, health = rivet_top.Foe_health(foe), facing = Vector3.new(0, 0, -1), mind = Mind_Walk, rests = 0, struck_by = {}}
	table.insert(automatons, automaton)
	rivet_top.standing += 1
	rivet_synced(1)
	return automaton
end

function rivet_top.foe_of(part)
	local _37 = nil

	for _, a: {any} in automatons do
		if part:IsDescendantOf(a.model) then
			_37 = a
			break
		end
	end

	return _37
end

@native function rivet_top.body_of(a: {any})
	local a_at: vector = a.at
	return a_at + Vector3.new(0, 0.8, 0), a_at + Vector3.new(0, 4.6, 0)
end

@native function rivet_top.head_of(a: {any})
	return a.at + Vector3.new(0, 5.1, 0)
end

@native function rivet_top.wreck(a: {any}, by)
	local _38
	local _39 = a.mind
	local _40 = _39[1]

	if _40 == "Walk" then
		_38 = 1
	elseif _40 == "WindUp" then
		_38 = 2
	elseif _40 == "Aim" then
		_38 = 3
	elseif _40 == "Stagger" then
		_38 = 4
	else
		_38 = 5
	end

	rivet_go(rivet_goes_Mind, _38, 5, "a.mind")
	a.mind = Mind_Broken
	rivet_top.standing -= 1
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
			local _41 = 0

			for _42 = 1, #rivet_top.scraps do
				local piece_ = rivet_top.scraps[_42]

				if not piece_.part:IsDescendantOf(a.model) then
					_41 += 1
					rivet_top.scraps[_41] = piece_
				end
			end

			for _42 = #rivet_top.scraps, _41 + 1, -1 do
				rivet_top.scraps[_42] = nil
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
		local _43
		local _44 = a.mind
		local _45 = _44[1]

		if _45 == "Walk" then
			_43 = 1
		elseif _45 == "WindUp" then
			_43 = 2
		elseif _45 == "Aim" then
			_43 = 3
		elseif _45 == "Stagger" then
			_43 = 4
		else
			_43 = 5
		end

		rivet_go(rivet_goes_Mind, _43, 4, "a.mind")
		a.mind = {"Stagger", os.clock() + 0.8}
	end

	return true
end

@native function rivet_top.hurt_player(player, damage: number)
	local fighter: {any} = Fighter.of[player]

	if fighter == nil then
		return
	end

	if fighter.down then
		return
	end

	fighter.health = math.max(fighter.health - damage, 0)
	rivet_dirty(Fighter, fighter)
	local _46 = buffer.create(9)
	buffer.writeu8(_46, 0, 0)
	buffer.writef64(_46, 1, 0.8)
	remote_buzz:FireClient(player, _46)
	local _47 = buffer.create(9)
	buffer.writeu8(_47, 0, 1)
	buffer.writef64(_47, 1, 0.8)
	remote_buzz:FireClient(player, _47)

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

	for _, player in rivet_playing() do
		local _48
		local it_____: {any}? = Fighter.of[player]

		if it_____ ~= nil then
			_48 = it_____.down
		else
			_48 = nil
		end

		if _48 ~= false then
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
			local _49 = buffer.create(9)
			buffer.writeu8(_49, 0, hand)
			buffer.writef64(_49, 1, 0.9)
			remote_buzz:FireClient(player, _49)

			if vector.magnitude(rivet_top.hand_speed(player, hand)) >= 10 then
				a.at -= a.facing * 3
				local _50
				local _51 = a.mind
				local _52 = _51[1]

				if _52 == "Walk" then
					_50 = 1
				elseif _52 == "WindUp" then
					_50 = 2
				elseif _52 == "Aim" then
					_50 = 3
				elseif _52 == "Stagger" then
					_50 = 4
				else
					_50 = 5
				end

				rivet_go(rivet_goes_Mind, _50, 4, "a.mind")
				a.mind = {"Stagger", os.clock() + 1.4}
			end

			return
		end
	end

	rivet_top.hurt_player(player, rivet_top.Foe_strike(a.foe))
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
	local arm = a.model:FindFirstChild("Arm")

	if arm ~= nil and not arm:IsA("BasePart") then
		arm = nil
	end

	if arm == nil then
		return
	end

	local at: CFrame = a.model:GetPivot()
	local lift: number
	local _53 = a.mind
	local _54 = _53[1]

	if _54 == "WindUp" then
		local strikes = _53[2]
		lift = math.rad(70) * math.clamp(1 - (strikes - now) / 0.6, 0, 1)
	elseif _54 == "Aim" then
		lift = math.rad(10)
	elseif _54 == "Stagger" then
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

	local _55 = a.mind
	local _56 = _55[1]

	if _56 == "Walk" then
		local a_foe: number = a.foe

		if away > rivet_top.Foe_range(a_foe) then
			a.at = a_at_ + a.facing * math.min(rivet_top.Foe_speed(a_foe) * dt, away - rivet_top.Foe_range(a_foe))
		elseif now >= a.rests then
			local rivet_held_: {any} = if a_foe == 2 then {"Aim", now + 1} else {"WindUp", now + 0.6}
			a.mind = rivet_held_
		end
	elseif _56 == "WindUp" then
		local strikes = _55[2]

		if now >= strikes then
			rivet_top.strike(a, player)
			a.rests = now + 1.2
			local _57
			local _58 = a.mind
			local _59 = _58[1]

			if _59 == "Walk" then
				_57 = 1
			elseif _59 == "WindUp" then
				_57 = 2
			elseif _59 == "Aim" then
				_57 = 3
			elseif _59 == "Stagger" then
				_57 = 4
			else
				_57 = 5
			end

			rivet_go(rivet_goes_Mind, _57, 1, "a.mind")
			a.mind = Mind_Walk
		end
	elseif _56 == "Aim" then
		local shoots = _55[2]

		if now >= shoots then
			rivet_top.shoot(a, player)
			a.rests = now + 2.5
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
	elseif _56 == "Stagger" then
		local ends = _55[2]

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
		for _, player in rivet_playing() do
			local _63
			local it______: {any}? = Fighter.of[player]

			if it______ ~= nil then
				_63 = it______.down
			else
				_63 = nil
			end

			if _63 ~= false then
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
					local _64 = buffer.create(9)
					buffer.writeu8(_64, 0, hand)
					buffer.writef64(_64, 1, 0.7)
					remote_buzz:FireClient(player, _64)
					rivet_sound_play(rivet_asset(asset_Steel.clang, bolt.part))
					bolt.at = to
					return true
				end
			end

			local head: vector = input_Body.of(player).head.Position

			if rivet_top.point_gap(head, bolt.at, to) <= 1.1 then
				rivet_top.hurt_player(player, rivet_top.Foe_strike(bolt.from.foe) * 1.5)
				return false
			end

			local root: CFrame = root_of(player)

			if root == nil then
				continue
			end

			local root_Position_: vector = root.Position

			if segment_gap(root_Position_ - Vector3.new(0, 2, 0), root_Position_ + Vector3.new(0, 0.8, 0), bolt.at, to) <= 1.1 then
				rivet_top.hurt_player(player, rivet_top.Foe_strike(bolt.from.foe))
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

	for _, player in rivet_playing() do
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
		local _65 = 0

		for _66 = 1, #automatons do
			local a = automatons[_66]

			if a.mind ~= Mind_Broken then
				_65 += 1
				automatons[_65] = a
			end
		end

		for _66 = #automatons, _65 + 1, -1 do
			automatons[_66] = nil
		end
	end

	for _, bolt: {any} in bolts do
		if not rivet_top.fly_(bolt, dt) then
			bolt.life = 0
			bolt.part:Destroy()
		end
	end

	do
		local _67 = 0

		for _68 = 1, #bolts do
			local bolt = bolts[_68]

			if bolt.life > 0 then
				_67 += 1
				bolts[_67] = bolt
			end
		end

		for _68 = #bolts, _67 + 1, -1 do
			bolts[_68] = nil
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
	rivet_top.standing = 0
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
			local _69 = Instance.new("PointLight")
			_69.Color = EMBER
			_69.Brightness = 6
			_69.Range = 14
			_69.Parent = light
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
	local _70 = buffer.create(9)
	buffer.writeu8(_70, 0, hand)
	buffer.writef64(_70, 1, if rivet_Item_kind(gun) == 4 then 0.9 else 0.6)
	remote_buzz:FireClient(player, _70)
	local _71 = buffer.create(1)
	buffer.writeu8(_71, 0, hand)
	remote_recoil:FireClient(player, _71)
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
	local _72 = buffer.create(9)
	buffer.writeu8(_72, 0, hand)
	buffer.writef64(_72, 1, 0.2)
	remote_buzz:FireClient(player, _72)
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

	local _73 = held_frame(gun)

	if _73 == nil then
		return
	end

	local well: vector = _73 * rivet_top.Kind_well(rivet_Item_kind(gun))

	if vector.magnitude(magazine:GetPivot().Position - well) > 0.45 then
		return
	end

	gun:SetAttribute("loaded", true)
	gun:SetAttribute("rounds", rivet_Item_rounds(magazine))
	rivet_top.use_up(player, hand)
	rivet_sound_play(rivet_asset(asset_Gun.magazine, gun))
	local _74 = buffer.create(9)
	buffer.writeu8(_74, 0, hand)
	buffer.writef64(_74, 1, 0.4)
	remote_buzz:FireClient(player, _74)
	local _75 = buffer.create(9)
	buffer.writeu8(_75, 0, Hand_other(hand))
	buffer.writef64(_75, 1, 0.4)
	remote_buzz:FireClient(player, _75)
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
	local _76 = buffer.create(9)
	buffer.writeu8(_76, 0, hand)
	buffer.writef64(_76, 1, 0.5)
	remote_buzz:FireClient(player, _76)
end

@native function rivet_top.reload(player)
	for _, hand: number in {1, 0} do
		local gun = held(player, hand)

		if gun == nil then
			continue
		end

		local gun_kind_: number = rivet_Item_kind(gun)

		if not Kind_is_gun(gun_kind_) or rivet_Item_loaded(gun) and rivet_Item_rounds(gun) == rivet_top.Kind_rounds(gun_kind_) and rivet_Item_chambered(gun) then
			continue
		end

		rivet_sound_play(rivet_asset(asset_Gun.magazine, gun))

		task.delay(1.2, rivet_thread("`after` at guns.rivet:141", function()
			if held(player, hand) ~= gun then
				return
			end

			gun:SetAttribute("loaded", true)
			gun:SetAttribute("rounds", rivet_top.Kind_rounds(rivet_Item_kind(gun)))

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
	for _, player in rivet_playing() do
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
	while #rivet_playing() < count_ do
		task.wait(1)
	end
end

local stage: {any} = {"Break", 1, workspace:GetServerTimeNow()}
rivet_syncs[2] = rivet_sync(function() return stage end, function(v) remote_synced_stage:FireAllClients(rivet_pack.synced_stage(v)) end, function(p, v) remote_synced_stage:FireClient(p, rivet_pack.synced_stage(v)) end)

@native function rivet_top.revive_all()
	for _, player in rivet_playing() do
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
	local _77 = rivet_playing()

	local function _78(p)
		local _79
		local it________: {any}? = Fighter.of[p]

		if it________ ~= nil then
			_79 = it________.down
		else
			_79 = nil
		end

		return _79 == false
	end

	local _80 = _78
	local _81 = {}
	local _82 = 0

	for _, _83 in _77 do
		if _80(_83) then
			_82 += 1
			_81[_82] = _83
		end
	end

	return #_81
end

@native function rivet_top.send_wave(wave: number)
	local foes: {any} = wave_of(wave, #rivet_playing())

	for i: number, foe: number in foes do
		local _84 = (i - 1) % rivet_nonzero(#rivet_top.DOORS, "%") + 1
		local door: vector = rivet_top.DOORS[_84] or rivet_past_end(rivet_top.DOORS, _84)
		spawn_foe(foe, door + Vector3.new(0, 0, math.random(-3, 3)))
		task.wait(1)
		local _85 = stage
		local _86 = _85[1]

		if _86 == "Fight" and _85[2] == wave then
		else
			return
		end
	end
end

@native function rivet_top.held_(wave: number)
	for _, player in rivet_playing() do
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
		local _87
		local _88 = stage
		local _89 = _88[1]

		if _89 == "Break" then
			_87 = 1
		elseif _89 == "Fight" then
			_87 = 2
		else
			_87 = 3
		end

		rivet_go(rivet_goes_Stage, _87, 2, "stage")
		stage = {"Fight", wave}
		rivet_synced(2)
		remote_tell:FireAllClients(`Wave {wave}`)

		task.spawn(rivet_thread("`spawn` at waves.rivet:76", function()
			rivet_top.send_wave(wave)
		end))

		task.wait(1)

		while rivet_top.standing > 0 and rivet_top.fighting() > 0 do
			task.wait(0.5)
		end

		if rivet_top.fighting() == 0 then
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

			rivet_go(rivet_goes_Stage, _90, 3, "stage")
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
			local _93 = buffer.create(9)
			buffer.writeu8(_93, 0, rivet_Item_hand(item))
			buffer.writef64(_93, 1, math.clamp(damage / 50, 0.2, 1))
			remote_buzz:FireClient(player, _93)
		else
			local _94 = buffer.create(9)
			buffer.writeu8(_94, 0, rivet_Item_hand(item))
			buffer.writef64(_94, 1, 0.8)
			remote_buzz:FireClient(player, _94)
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
			rounds = rivet_top.Kind_rounds,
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
		hurt_player = rivet_top.hurt_player,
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
