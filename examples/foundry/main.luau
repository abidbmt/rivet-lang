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
	local map, files, shift = "1 0 2879 1545 2888 0 2974 1537 2983 1598 2987 1763 2991 0 2993 1376 3003 1668 3011 68 3012 69 3014 71 3015 72 3018 75 3019 76 3022 79 3023 80 3026 83 3027 84 3030 87 3031 88 3034 91 3035 92 3038 95 3039 96 3042 99 3044 101 3045 102 3046 101 3047 103 3048 101 3049 104 3050 101 3051 105 3052 101 3053 106 3054 101 3055 107 3056 101 3057 108 3058 101 3059 109 3060 101 3061 110 3062 101 3063 111 3064 101 3065 112 3066 101 3067 113 3068 101 3069 114 3070 101 3071 115 3072 101 3073 116 3074 101 3075 117 3076 101 3077 118 3078 101 3079 119 3080 101 3081 120 3082 101 3083 121 3084 101 3085 122 3086 101 3087 123 3088 101 3089 124 3090 101 3091 125 3092 101 3093 126 3094 101 3095 127 3096 101 3097 128 3098 101 3099 129 3100 101 3101 130 3102 101 3103 131 3104 101 3105 132 3106 101 3107 133 3108 101 3109 134 3110 101 3111 135 3112 101 3113 136 3114 101 3115 137 3116 101 3117 138 3118 101 3119 139 3120 101 3121 140 3122 101 3123 141 3124 101 3125 142 3126 101 3127 143 3128 101 3129 144 3130 101 3131 145 3132 101 3133 146 3134 101 3135 147 3136 101 3137 99 3139 152 3140 153 3142 155 3143 157 3144 155 3145 164 3146 155 3147 179 3148 155 3149 186 3150 155 3151 195 3152 155 3153 204 3154 155 3155 211 3156 155 3157 218 3158 155 3159 227 3160 155 3161 236 3162 155 3163 245 3164 155 3165 254 3166 155 3167 265 3168 155 3169 274 3170 155 3171 283 3172 155 3173 294 3174 155 3175 301 3176 155 3177 312 3178 155 3179 320 3180 155 3181 153 3183 325 3184 326 3186 328 3187 330 3188 328 3189 339 3190 328 3191 352 3192 328 3193 363 3194 328 3195 370 3196 328 3197 379 3198 328 3199 392 3200 328 3201 399 3202 328 3203 406 3204 328 3205 413 3206 328 3207 420 3208 328 3209 426 3210 328 3211 326 3213 431 3214 432 3215 433 3216 432 3217 434 3218 432 3219 431 3221 439 3222 440 3223 441 3224 440 3225 442 3226 440 3227 443 3228 440 3229 444 3230 440 3231 439 3233 450 3234 451 3235 452 3236 451 3237 453 3238 451 3239 454 3240 451 3241 450 3243 459 3244 460 3245 461 3246 460 3247 462 3248 460 3249 463 3250 460 3251 464 3252 460 3253 465 3254 460 3255 466 3256 460 3257 467 3258 460 3259 468 3260 460 3261 469 3262 460 3263 470 3264 460 3265 471 3266 460 3267 472 3268 460 3269 473 3270 460 3271 474 3272 460 3273 475 3274 460 3275 476 3276 460 3277 477 3278 460 3279 478 3280 460 3281 479 3282 460 3283 480 3284 460 3285 481 3286 460 3287 482 3288 460 3289 483 3290 460 3291 484 3292 460 3293 485 3294 460 3295 486 3296 460 3297 487 3298 460 3299 488 3300 460 3301 489 3302 460 3303 490 3304 460 3305 491 3306 460 3307 492 3308 460 3309 493 3310 460 3311 494 3312 460 3313 495 3314 460 3315 496 3316 460 3317 459 3319 501 3320 502 3321 503 3322 502 3323 504 3324 502 3325 505 3326 502 3327 506 3328 502 3329 507 3330 502 3331 501 3333 512 3334 513 3335 514 3336 513 3337 515 3338 513 3339 516 3340 513 3341 517 3342 513 3343 518 3344 513 3345 519 3346 513 3347 520 3348 513 3349 521 3350 513 3351 522 3352 513 3353 523 3354 513 3355 524 3356 513 3357 525 3358 513 3359 526 3360 513 3361 527 3362 513 3363 528 3364 513 3365 529 3366 513 3367 530 3368 513 3369 531 3370 513 3371 532 3372 513 3373 533 3374 513 3375 534 3376 513 3377 535 3378 513 3379 536 3380 513 3381 537 3382 513 3383 538 3384 513 3385 539 3386 513 3387 540 3388 513 3389 541 3390 513 3391 542 3392 513 3393 543 3394 513 3395 544 3396 513 3397 545 3398 513 3399 546 3400 513 3401 547 3402 513 3403 548 3404 513 3405 549 3406 513 3407 550 3408 513 3409 551 3410 513 3411 512 3413 558 3414 559 3415 560 3416 559 3417 561 3418 559 3419 562 3420 559 3421 564 3424 565 3425 564 3426 566 3427 564 3428 567 3429 564 3430 568 3431 564 3433 571 3434 564 3435 573 3436 564 3437 575 3440 576 3441 575 3442 577 3443 575 3445 580 3446 575 3447 583 3450 584 3451 583 3452 585 3453 583 3454 586 3455 583 3456 587 3457 583 3458 588 3459 583 3461 591 3462 583 3463 593 3464 583 3465 595 3468 596 3469 595 3470 597 3471 595 3473 600 3474 595 3475 602 3476 595 3477 603 3478 595 3479 604 3480 595 3481 605 3482 595 3483 606 3484 595 3485 608 3488 609 3489 608 3490 610 3491 608 3493 613 3494 608 3495 615 3496 608 3497 617 3500 618 3501 617 3502 619 3503 617 3505 622 3506 617 3507 624 3508 617 3509 625 3510 617 3511 558 3513 632 3514 633 3515 634 3516 633 3517 635 3518 633 3519 636 3520 633 3521 637 3522 633 3523 638 3524 633 3525 639 3526 633 3527 640 3528 633 3529 641 3530 633 3531 642 3532 633 3533 643 3534 633 3535 644 3536 633 3537 632 3539 650 3540 651 3541 652 3543 654 3544 655 3547 658 3548 659 3549 660 3551 662 3552 663 3553 664 3554 665 3557 668 3558 665 3560 674 3561 675 3562 676 3565 679 3566 680 3568 681 3569 682 3570 683 3571 682 3573 689 3574 690 3575 691 3578 694 3581 695 3582 696 3584 698 3585 699 3588 702 3589 703 3590 704 3591 705 3593 707 3594 708 3597 711 3598 712 3599 711 3601 719 3602 720 3603 721 3606 724 3607 721 3609 730 3610 731 3611 730 3613 737 3614 738 3615 739 3617 740 3618 739 3620 745 3621 746 3624 747 3627 750 3628 751 3631 754 3632 755 3635 758 3636 755 3638 763 3639 764 3640 763 3642 774 3643 786 3644 774 3647 790 3648 791 3649 790 3650 792 3651 790 3652 793 3653 790 3654 794 3655 790 3656 795 3657 790 3658 796 3659 790 3660 797 3661 790 3662 798 3663 790 3664 774 3667 803 3668 804 3669 803 3670 805 3671 803 3672 806 3673 803 3674 807 3675 803 3676 808 3677 803 3678 774 3681 814 3682 815 3683 814 3684 816 3685 814 3686 817 3687 814 3688 818 3689 814 3690 819 3691 814 3692 820 3693 814 3694 821 3695 814 3696 774 3699 826 3700 774 3703 830 3704 774 3707 835 3708 836 3709 835 3710 837 3711 835 3712 838 3713 835 3714 774 3717 843 3718 844 3719 843 3720 845 3721 843 3722 846 3723 843 3724 774 3727 851 3728 852 3729 851 3730 853 3731 851 3732 854 3733 851 3734 774 3737 860 3738 861 3739 860 3740 862 3741 860 3742 863 3743 860 3744 864 3745 860 3746 774 3749 870 3750 871 3751 870 3752 872 3753 870 3754 873 3755 870 3756 874 3757 870 3758 774 3761 880 3762 881 3763 880 3764 882 3765 880 3766 883 3767 880 3768 774 3771 889 3772 890 3773 889 3774 891 3775 889 3776 892 3777 889 3778 774 3781 897 3782 898 3783 897 3784 899 3785 897 3786 900 3787 897 3788 774 3791 905 3792 906 3793 905 3794 907 3795 905 3796 908 3797 905 3798 774 3801 914 3802 915 3803 914 3804 916 3805 914 3806 774 3808 921 3809 926 3810 921 3812 931 3813 937 3814 931 3817 942 3818 943 3819 942 3820 944 3821 942 3822 945 3823 942 3824 931 3826 951 3827 957 3828 958 3829 957 3830 959 3831 957 3832 960 3833 957 3834 951 3837 965 3838 966 3839 965 3840 967 3841 965 3842 968 3843 965 3844 951 3847 973 3848 974 3849 973 3850 975 3851 973 3852 976 3853 973 3854 951 3857 981 3858 982 3859 981 3860 983 3861 981 3862 984 3863 981 3864 951 3867 990 3868 991 3869 990 3870 992 3871 990 3872 951 3874 1023 3875 1024 3876 1025 3877 1026 3878 1027 3879 1028 3880 1029 3881 1030 3882 1031 3884 1033 3885 1034 3888 1037 3889 1038 3891 1040 3893 1042 3894 1043 3896 1045 3897 1046 3899 1048 3900 1049 3903 1052 3905 1054 3906 1055 3907 1056 3909 1058 3910 1059 3915 1064 3916 1059 3918 1068 3919 1069 3920 1068 3922 1073 3923 1074 3924 1073 3926 1079 3927 1080 3933 1081 3936 1083 3937 1084 3940 1087 3941 1088 3942 1087 3944 1092 3945 1093 3946 1094 3948 1095 3950 1096 3953 1098 3954 1099 3957 1102 3958 1099 3960 1106 3961 1107 3962 1108 3963 1107 3965 1113 3966 1114 3968 1116 3969 1117 3972 1120 3973 1121 3974 1120 3976 1125 3977 1126 3979 1128 3980 1129 3983 1132 3984 1129 3986 1136 3987 1137 3988 1138 3991 1141 3992 1138 3994 1145 3995 1146 3996 1145 3998 1151 3999 1152 4001 1154 4002 1155 4005 1158 4006 1155 4008 1163 4009 1164 4010 1165 4013 1166 4023 1167 4033 1168 4035 1170 4036 1171 4039 1174 4040 1175 4043 1178 4044 1179 4047 1182 4048 1179 4050 1186 4051 1187 4053 1189 4054 1190 4057 1193 4058 1190 4060 1196 4061 1197 4062 1196 4064 1285 4065 1286 4066 1287 4067 1288 4068 1289 4069 1290 4070 1291 4071 1292 4072 1293 4073 1294 4074 1295 4075 1296 4076 1297 4077 1298 4079 1301 4080 1302 4081 1303 4082 1304 4083 1305 4084 1306 4085 1307 4086 1308 4087 1309 4088 1310 4089 1311 4090 1312 4091 1302 4092 1301 4094 1316 4095 1317 4096 1318 4097 1319 4098 1318 4100 1323 4101 1324 4103 1325 4104 1326 4105 1327 4107 1329 4108 1331 4109 1332 4110 1333 4111 1334 4113 1337 4114 1338 4115 1339 4117 1342 4118 1343 4119 1344 4120 1345 4122 1348 4123 1349 4124 1350 4126 1353 4127 1354 4128 1355 4129 1356 4130 1357 4131 1358 4133 1361 4134 1362 4135 1363 4137 1366 4140 1370 4141 1366 4143 1375 4144 1376 4146 1378 4149 1379 4150 1378 4151 1380 4152 1378 4153 1381 4154 1378 4156 1384 4157 1385 4158 1386 4159 1387 4160 1388 4161 1389 4162 1390 4163 1391 4164 1392 4165 1395 4167 1397 4168 1398 4169 1399 4170 1400 4171 1401 4172 1402 4173 1403 4174 1404 4175 1405 4176 1406 4177 1407 4178 1398 4179 1397 4181 1411 4182 1412 4183 1413 4184 1414 4185 1415 4186 1416 4188 1418 4189 1420 4191 1423 4193 1426 4194 1427 4197 1431 4198 1427 4200 1442 4202 1446 4203 1447 4204 1448 4210 1450 4214 1459 4215 1460 4217 1462 4221 1463 4228 1464 4231 1465 4235 1469 4237 1462 4241 1472 4242 1462 4244 1477 4245 1478 4246 1479 4248 1481 4249 1482 4255 1483 4257 1485 4258 1486 4259 1487 4263 1491 4268 1492 4269 1491 4271 1545 4281 1546 4293 1549 4306 1556 4307 1558 4313 1559 4316 1557 4332 1603 4333 1604 4339 1605 4340 1604 4342 1608 4343 1609 4349 1610 4350 1612 4353 1613 4354 1614 4357 1617 4358 1618 4361 1621 4362 1622 4365 1625 4366 1626 4369 1630 4370 1631 4376 1633 4377 1634 4380 1637 4381 1634 4383 1640 4384 1641 4385 1640 4387 1645 4390 1646 4394 1650 4395 1651 4396 1652 4397 1653 4403 1654 4409 1655 4410 1656 4411 1655 4413 1666 4414 1667 4415 1668 4416 1669 4417 1670 4418 1671 4419 1672 4420 1673 4421 1674 4422 1675 4423 1676 4424 1667 4425 1666 4427 1680 4428 1681 4429 1683 4432 1684 4433 1685 4435 1687 4436 1688 4442 1689 4443 1690 4444 1691 4445 1692 4446 1693 4449 1696 4450 1697 4454 1749 4455 1758 4456 1749 4458 1769 4459 1770 4460 1771 4461 1774 4463 1777 4464 1778 4465 1777 4467 1781 4468 1782 4471 1783 4472 1784 4474 1786 4475 1787 4479 1791 4480 1792 4486 1793 4487 1792 4489 1796 4490 1797 4497 1796 4499 1801 4500 1802 4501 1803 4502 1804 4503 1806 4504 1804 4506 1815 4507 1816 4513 1817 4523 1818 4524 1817 4526 1821 4527 1822 4533 1823 4534 1822 4536 1827 4537 1828 4543 1829 4544 1828 4546 1832 4547 1833 4550 1834 4551 1835 4555 1839 4556 1835 4558 1843 4559 1844 4560 1843 4562 1848 4563 1849 4569 1850 4576 1851 4578 1853 4579 1854 4582 1857 4583 1854 4585 1860 4586 1861 4592 1862 4593 1863 4594 1864 4595 1865 4596 1866 4597 1867 4598 1868 4599 1869 4600 1870 4601 1871 4607 1876 4608 1877 4614 1878 4622 1880 4623 1881 4624 1882 4625 1883 4628 1886 4629 1887 4630 1888 4634 1889 4637 1892 4640 1893 4642 1894 4645 1897 4648 1898 4649 1899 4650 1900 4653 1903 4656 1906 4657 1907 4658 1908 4661 1911 4662 1912 4663 1913 4664 1914 4668 1918 4669 1914 4671 1923 4672 1924 4673 1925 4674 1926 4676 1928 4677 1929 4678 1930 4681 1933 4682 1935 4685 1936 4686 1937 4687 1936 4688 1939 4689 1936 4690 1941 4691 1936 4693 1944 4694 1945 4695 1946 4699 1950 4700 1946 4702 1953 4703 1954 4709 1955 4715 1956 4721 1958 4722 1959 4725 1962 4726 1965 4729 1966 4732 1967 4733 1968 4734 1969 4735 1970 4739 1971 4742 1974 4745 1975 4746 1976 4747 1977 4748 1978 4752 1979 4756 1983 4759 1984 4765 1986 4766 1987 4767 1988 4772 1994 4773 1995 4779 1996 4785 1998 4786 1999 4787 2000 4791 2004 4794 2005 4795 2006 4798 2009 4801 2010 4802 2011 4803 2012 4806 2016 4807 2017 4808 2018 4814 2019 4815 2020 4820 2027 4821 2028 4827 2029 4833 2030 4839 2032 4840 2033 4841 2034 4844 2037 4847 2038 4848 2039 4849 2040 4852 2043 4858 2044 4859 2045 4861 2047 4862 2048 4865 2051 4866 2052 4869 2055 4870 2056 4871 2057 4873 2059 4874 2060 4875 2061 4878 2064 4884 2065 4886 2068 4887 2069 4888 2070 4889 2071 4893 2072 4897 2076 4900 2080 4901 2081 4902 2082 4903 2083 4904 2084 4905 2085 4908 2089 4909 2090 4915 2091 4921 2092 4922 2093 4923 2094 4926 2098 4927 2099 4928 2100 4934 2101 4935 2103 4938 2104 4939 2105 4942 2108 4945 2109 4946 2110 4951 2115 4952 2116 4958 2117 4964 2119 4965 2120 4971 2122 4979 2126 4980 2127 4983 2130 4984 2131 4987 2134 4988 2135 4991 2138 4992 2139 4995 2142 4996 2143 4997 2144 4999 2146 5000 2147 5001 2148 5002 2149 5008 2156 5009 2157 5011 2158 5012 2159 5013 2160 5014 2159 5016 2163 5017 2164 5018 2165 5019 2166 5022 2169 5023 2170 5024 2171 5025 2172 5027 2174 5028 2175 5031 2176 5035 2180 5038 2181 5039 2182 5040 2183 5041 2184 5042 2185 5045 2188 5046 2189 5047 2190 5048 2191 5051 2194 5052 2195 5055 2200 5056 2201 5057 2202 5060 2204 5066 2205 5068 2208 5074 2209 5080 2210 5082 2213 5083 2214 5089 2222 5090 2223 5092 2225 5093 2226 5096 2228 5097 2229 5098 2230 5103 2337 5104 2338 5105 2339 5106 2342 5108 2349 5109 2350 5110 2351 5111 2352 5112 2353 5113 2354 5114 2355 5115 2356 5116 2357 5117 2350 5118 2349 5120 2362 5121 2363 5122 2365 5124 2367 5133 2372 5134 2373 5136 2375 5137 2376 5138 2377 5139 2378 5140 2379 5141 2380 5142 2382 5143 2383 5144 2384 5145 2385 5146 2386 5147 2387 5148 2388 5149 2389 5150 2390 5151 2391 5152 2382 5153 2394 5154 2396 5157 2397 5161 2398 5163 2399 5164 2400 5165 2401 5166 2402 5167 2403 5168 2404 5169 2398 5173 2397 5178 2413 5179 2414 5185 2415 5186 2416 5187 2417 5188 2418 5189 2420 5192 2422 5193 2423 5194 2424 5195 2425 5196 2426 5197 2427 5199 2429 5200 2430 5201 2431 5205 2435 5206 2436 5207 2437 5210 2440 5211 2441 5213 2443 5215 2444 5216 2445 5217 2446 5218 2447 5219 2448 5220 2449 5221 2450 5222 2451 5223 2443 5225 2454 5226 2455 5228 2457 5229 2458 5232 2461 5241 2535 5242 2536 5243 2537 5244 2540 5247 2542 5248 2543 5249 2544 5250 2545 5251 2546 5252 2547 5253 2548 5255 2549 5256 2548 5258 2553 5259 2554 5269 2553 5271 2558 5272 2559 5276 2562 5277 2563 5278 2562 5280 2567 5281 2568 5299 2569 5301 2570 5302 2572 5305 2573 5308 2574 5313 2577 5316 2578 5320 2582 5321 2583 5331 2584 5332 2585 5333 2586 5334 2587 5337 2590 5338 2591 5355 2592 5359 2596 5360 2597 5361 2598 5363 2600 5366 2601 5369 2604 5371 2605 5372 2606 5373 2607 5377 2613 5378 2614 5379 2615 5382 2618 5384 2620 5385 2621 5386 2622 5389 2625 5390 2626 5391 2627 5393 2629 5394 2630 5396 2632 5416 2635 5417 2632 5419 2640 5420 2641 5426 2643 5427 2644 5430 2647 5432 2648 5436 2649 5441 2651 5442 2652 5445 2655 5447 2656 5448 2657 5455 2661 5456 2662 5457 2663 5459 2665 5460 2666 5470 2667 5473 2670 5479 2671 5481 2673 5482 2674 5483 2675 5487 2679 5488 2675 5490 2683 5491 2684 5493 2686 5494 2687 5500 2689 5501 2690 5502 2691 5503 2692 5507 2696 5508 2692 5510 2701 5511 2702 5512 2703 5514 2705 5515 2706 5518 2709 5523 2710 5524 2711 5525 2712 5530 2714 5531 2715 5532 2716 5552 2719 5556 2723 5559 2726 5560 2727 5561 2728 5562 2729 5563 2731 5564 2732 5565 2733 5566 2734 5567 2735 5568 2736 5569 2737 5570 2738 5571 2739 5572 2740 5573 2741 5574 2742 5575 2745 5578 2749 5579 2750 5589 2751 5590 2753 5596 2754 5597 2753 5598 2755 5599 2753 5600 2756 5601 2753 5602 2757 5603 2753 5605 2760 5608 2763 5609 2764 5615 2765 5621 2766 5624 2767 5626 2769 5627 2770 5630 2773 5634 2775 5637 2776 5639 2778 5645 2782 5646 2783 5647 2784 5648 2785 5670 2789 5671 2790 5672 2791 5673 2792 5695 2796 5696 2797 5701 2804 5702 2805 5703 2806 5706 2809 5709 2811 5712 2812 5716 2816 5718 2817 5721 2822 5722 2823 5723 2824 5725 2826 5726 2827 5727 2828 5737 2829 5740 2832 5745 2833 5746 2834 5747 2835 5748 2836 5749 2837 5753 2838 5754 2839 5755 2840 5759 2844 5761 2846 5762 2847 5763 2848 5766 2851 5772 2853 5775 2854 5776 2855 5780 2859 5781 2860 5783 2862 5784 2863 5785 2864 5790 2869 5792 2871 5793 2872 5796 2873 5800 2877 5801 2878 5804 2881 5805 2882 5808 2885 5809 2886 5810 2887 5811 2886 5813 2890 5814 2891 5816 2893 5817 2894 5818 2895 5822 2899 5839 2901 5840 2902 5841 2903 5842 2904 5846 2908 5864 2912 5865 2913 5866 2914 5869 2917 5870 2918 5873 2921 5874 2922 5875 2923 5879 2979 5880 2980 5881 2979 5883 2984 5884 2985 5885 2986 5886 2987 5887 2988 5888 2989 5889 2990 5890 2991 5891 2992 5892 2993 5893 2994 5894 2995 5896 2997 5897 2998 5906 2985 5908 3001 5909 3002 5913 3007 5914 3008 5915 3009 5916 3010 5920 3016 5921 3017 5927 3019 5928 3020 5931 3023 5937 3024 5938 3025 5939 3026 5940 3027 5941 3028 5942 3029 5946 3030 5949 3032 5955 3033 5961 3034 5967 3035 5970 3039 5971 3040 5977 3041 5983 3043 5984 3044 5987 3047 5993 3048 5994 3049 5995 3050 5996 3051 5997 3052 5998 3053 5999 3054 6005 3058 6006 3059 6012 3060 6018 3062 6019 3063 6022 3066 6030 3068 6031 3069 6034 3072 6035 3073 6036 3074 6037 3075 6038 3076 6042 3077 6048 3082 6049 3083 6055 3084 6061 3085 6063 3087 6064 3088 6067 3091 6068 3092 6069 3093 6070 3094 6071 3095 6077 3099 6078 3100 6079 3101 6085 3103 6088 3104 6091 3107 6093 3109 6094 3110 6095 3111 6098 3114 6099 3115 6101 3117 6102 3118 6106 3122 6110 3126 6111 3127 6114 3130 6115 3131 6118 3134 6119 3135 6122 3138 6123 3139 6126 3142 6127 3143 6130 3146 6131 3147 6132 3148 6133 3149 6139 3151 6142 3152 6145 3153 6149 3157 6154 3211 6155 3212 6156 3213 6158 3215 6159 3216 6160 3217 6161 3218 6164 3221 6167 3225 6168 3226 6169 3227 6173 3245 6176 3248 6177 3249 6178 3250 6184 3252 6185 3253 6187 3254 6194 3257 6199 3261 6200 3262 6227 3261 6229 3266 6230 3267 6232 3269 6233 3270 6235 3271 6236 3272 6237 3274 6242 3276 6247 3282 6248 3283 6249 3284 6255 3285 6260 3288 6263 3292 6264 3293 6266 3295 6267 3296 6268 3297 6269 3298 6270 3299 6272 3300 6273 3301 6274 3302 6289 3303 6291 3305 6292 3306 6295 3309 6297 3311 6298 3312 6301 3315 6302 3316 6317 3317 6318 3318 6319 3319 6321 3321 6322 3322 6327 3591 6329 3597 6330 3598 6332 3599 6333 3600 6335 3602 6336 3603 6339 3606 6341 3608 6342 3609 6343 3610 6344 3611 6345 3612 6347 3614 6348 3615 6351 3618 6355 3619 6356 3620 6360 3624 6361 3625 6363 3626 6365 3628 6366 3629 6371 3631 6378 3635 6379 3636 6383 3641 6384 3642 6385 3643 6386 3644 6387 3645 6390 3648 6396 3649 6397 3651 6400 3652 6403 3655 6407 3698 6409 3700 6410 3701 6413 0", {"rivet/language.rivet", 0, "rivet/text.rivet", 627, "rules.rivet", 770, "look.rivet", 1282, "rivet/hits.rivet", 1432, "body.rivet", 1493, "rivet/note.rivet", 1699, "items.rivet", 1713, "hall.rivet", 2332, "sounds.rivet", 2462, "foes.rivet", 2488, "guns.rivet", 2968, "rivet/round.rivet", 3210, "waves.rivet", 3229, "hands.rivet", 3325, "melee.rivet", 3583, "main.rivet", 3694}, debug.info(1, "l") - 17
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

local function rivet_per_player(fresh: () -> any, keys: { string })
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

local function grouped(n: number, places: number, language: number)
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
		return grouped(n, 0, language) .. " " .. one
	end

	return grouped(n, 0, language) .. " " .. (many or one .. "s")
end

function rivet_top.plural(n: number, language: number)
	return rivet_top.plural_of(n, language)
end

function rivet_top.ordinal(n: number, language: number)
	local number: string = grouped(n, 0, language)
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

function rivet_top.Slot_all()
	return {0, 1, 2}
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

local function piece(model, name: string, size: vector, at: CFrame, color: Color3, material)
	local _7 = Instance.new("Part")
	_7.Name = name
	_7.Size = size
	_7.CFrame = at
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
		local _8 = Instance.new("Part")
		_8.Name = name
		_8.Size = size
		_8.CFrame = at
		_8.Color = c
		_8.Material = material
		_8.Anchored = true
		_8.CanCollide = false
		_8.CanTouch = false
		_8.Parent = model
		return _8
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
		local body, _9, _10 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_10.Position - at)

		if distance <= reach and _9.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _11(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _11)
	return near
end

Smith.loaded:Connect(rivet_thread("`on` at body.rivet:52", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _12 = Instance.new("Folder")
		_12.Name = "leaderstats"
		_12.Parent = rivet_player
		rivet_board = _12
	end

	do
		local _13 = Instance.new("IntValue")
		_13.Name = "Coins"

		local function _14()
			_13.Value = rivet_it.coins
		end

		rivet_follow(_13, _14, rivet_shows[8])
		_13.Parent = rivet_board
	end

	do
		local _15 = Instance.new("IntValue")
		_15.Name = "Best wave"

		local function _16()
			_15.Value = rivet_it.best_wave
		end

		rivet_follow(_15, _16, rivet_shows[7])
		_15.Parent = rivet_board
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
	local _17 = Instance.new("Part")
	_17.Name = player.Name .. " " .. rivet_top.rivet_show_Hand(hand)
	_17.Size = Vector3.new(0.45, 0.35, 0.7)
	_17.Color = rivet_top.SKIN
	_17.Material = Enum.Material.SmoothPlastic
	_17.Anchored = true
	_17.CanCollide = false
	_17.CanQuery = false
	_17.CanTouch = false
	_17.Parent = parent
	return rivet_tag(_17, "HandPart", "owner_id", player.UserId, "hand", rivet_names_Hand[hand + 1])
end

rivet_game_entered():Connect(rivet_thread("`on` at body.rivet:187", function(player, stay)
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	local pair = Instance.new("Folder")
	pair.Name = player.Name
	pair.Parent = hands_folder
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

	stay:Connect(rivet_thread("`on` at body.rivet:203", function()
		pair:Destroy()
	end, true))
end, true))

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
	local _18 = buffer.create(9)
	buffer.writeu8(_18, 0, hand)
	buffer.writef64(_18, 1, 0.3)
	remote_buzz:FireClient(player, _18)
end

function rivet_top.from_rack(player, hand: number, kind: number, at: CFrame)
	local smith: {any} = Smith.saves[player]

	if smith == nil then
		return
	end

	local _19 = Grasps.of[player]

	if _19 == nil then
		return
	end

	local mine: {any} = _19.given

	if not (smith.owned[kind] ~= nil) then
		if not rivet_top.shop_open then
			remote_tell:FireClient(player, "The rack sells between waves")
			return
		end

		if smith.coins < Kind_price(kind) then
			remote_tell:FireClient(player, `The {rivet_rich(Kind_name(kind))} costs {rivet_rich(coins_text(Kind_price(kind)))}`)
			local _20 = buffer.create(9)
			buffer.writeu8(_20, 0, hand)
			buffer.writef64(_20, 1, 0.1)
			remote_buzz:FireClient(player, _20)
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
			local _21 = buffer.create(9)
			buffer.writeu8(_21, 0, hand)
			buffer.writef64(_21, 1, 0.2)
			remote_buzz:FireClient(player, _21)
			return
		end

		local support: vector? = rivet_top.Kind_support(rivet_Item_kind(gun))

		if support ~= nil then
			if not rivet_Item_both(gun) and vector.magnitude(rivet_top.point_on(gun, support) - at.Position) <= 0.5 then
				grasp.support = gun
				gun:SetAttribute("both", true)
				local _22 = buffer.create(9)
				buffer.writeu8(_22, 0, hand)
				buffer.writef64(_22, 1, 0.2)
				remote_buzz:FireClient(player, _22)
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

	for _, slot: number in rivet_top.Slot_all() do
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
		for _, slot: number in rivet_top.Slot_all() do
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

	for _, slot: number in rivet_top.Slot_all() do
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
			local _23 = buffer.create(9)
			buffer.writeu8(_23, 0, hand)
			buffer.writef64(_23, 1, 0.2)
			remote_buzz:FireClient(player, _23)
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
	for _, hand: number in {0, 1} do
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
		local _24 = rivet_Item_place(item)

		if _24 == 1 then
			local to: CFrame = held_frame(item)

			if to == nil then
				continue
			end

			item:PivotTo(follow(item:GetPivot(), to, Kind_weight(rivet_Item_kind(item)), dt))
		elseif _24 == 2 then
			local owner = holders[item]

			if owner == nil then
				continue
			end

			local spot: CFrame = rivet_top.slot_at(owner, rivet_Item_slot(item))

			if spot == nil then
				continue
			end

			item:PivotTo(spot)
		elseif _24 == 3 then
			local speed: vector = flights[item] or Vector3.new(0, 0, 0)
			rivet_top.fly(item, speed, dt)
		else
		end
	end
end, true))

task.spawn(rivet_every(5, rivet_thread("`every` at items.rivet:509", @native function()
	local now: number = os.clock()

	for item, at: number in table.clone(dropped_at) do
		local item_kind: number = rivet_Item_kind(item)
		local keep: number = if item_kind == 5 or item_kind == 6 then 30 else 120

		if rivet_Item_place(item) == 0 and item_kind ~= 7 and now - at > keep then
			dropped_at[item] = nil
			item:Destroy()
		end
	end
end, true)))

rivet_top.SPAWN = Vector3.new(0, 3, 24)
rivet_top.GALLERY = Vector3.new(0, 27, 62)
rivet_top.RACK_AT = Vector3.new(0, 0, -58)
rivet_top.DOORS = {Vector3.new(-60, 0, -40), Vector3.new(60, 0, -40), Vector3.new(-60, 0, 40), Vector3.new(60, 0, 40)}

@native local function block(name: string, size: vector, at: CFrame, color: Color3, material, parent)
	local _25 = Instance.new("Part")
	_25.Name = name
	_25.Size = size
	_25.CFrame = at
	_25.Color = color
	_25.Material = material
	_25.Anchored = true
	_25.Parent = parent
	return _25
end

@native function rivet_top.furnace(at: vector, parent)
	block("Furnace", Vector3.new(9, 30, 9), CFrame.new(at + Vector3.new(0, 15, 0)), rivet_top.RUST, Enum.Material.Brick, parent)
	local mouth = block("Mouth", Vector3.new(5, 4, 0.4), CFrame.new(at + Vector3.new(0, 3, -4.6)), EMBER, Enum.Material.Neon, parent)

	do
		local _26 = Instance.new("PointLight")
		_26.Color = EMBER
		_26.Brightness = 3
		_26.Range = 28
		_26.Parent = mouth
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
		local _27 = Instance.new("Part")
		_27.Name = Kind_name(kind) .. " spot"
		_27.Size = Vector3.new(2, 2, 2)
		_27.CFrame = CFrame.new(at)
		_27.Transparency = 1
		_27.Anchored = true
		_27.CanCollide = false
		_27.CanQuery = false
		_27.CanTouch = false
		_27.Parent = parent
		rivet_tag(_27, "RackSpot", "kind", rivet_names_Kind[kind + 1])
		local price: string = if Kind_price(kind) == 0 then "free" else coins_text(Kind_price(kind))
		local part_ = block(Kind_name(kind) .. " sign", Vector3.new(5, 1.4, 0.2), CFrame.new(rivet_top.RACK_AT + Vector3.new(x, 1.4, -0.6)), PANEL, Enum.Material.SmoothPlastic, parent)

		do
			local surfacegui = Instance.new("SurfaceGui")
			surfacegui.Face = Enum.NormalId.Front

			do
				do
					local _28 = Instance.new("TextLabel")
					_28.Text = Kind_name(kind) .. "\n" .. price
					_28.Size = UDim2.new(1, 0, 1, 0)
					_28.BackgroundTransparency = 1
					_28.TextColor3 = BRASS
					_28.TextScaled = true
					_28.Font = Enum.Font.BuilderSansBold
					_28.Parent = surfacegui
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
		local _29 = Instance.new("SpawnLocation")
		_29.Name = "Start"
		_29.Size = Vector3.new(10, 1, 10)
		_29.CFrame = CFrame.new(rivet_top.SPAWN + Vector3.new(0, -3.4, 0))
		_29.Color = IRON
		_29.Material = Enum.Material.DiamondPlate
		_29.Anchored = true
		_29.Neutral = true
		_29.Parent = hall
	end

	block("Bench", Vector3.new(10, 3.2, 3), CFrame.new(Vector3.new(0, 1.6, 12)), WOOD, Enum.Material.Wood, hall)
	rivet_top.rack(hall)

	for _, at: vector in {Vector3.new(-3, 3.6, 12), Vector3.new(3, 3.6, 12), Vector3.new(-30, 0.4, 0), Vector3.new(30, 0.4, 6), Vector3.new(10, 0.4, -30), Vector3.new(-14, 0.4, -20)} do
		make_item(7, CFrame.new(at))
	end

	do
		local _30 = Instance.new("PointLight")
		_30.Color = LIGHT
		_30.Brightness = 1
		_30.Range = 40
		_30.Parent = block("Lamp", Vector3.new(2, 1, 2), CFrame.new(0, 38, 0), LIGHT, Enum.Material.Neon, hall)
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
	local _31 = nil

	for _, a: {any} in automatons do
		if part:IsDescendantOf(a.model) then
			_31 = a
			break
		end
	end

	return _31
end

@native function rivet_top.body_of(a: {any})
	local a_at: vector = a.at
	return a_at + Vector3.new(0, 0.8, 0), a_at + Vector3.new(0, 4.6, 0)
end

@native function rivet_top.head_of(a: {any})
	return a.at + Vector3.new(0, 5.1, 0)
end

@native function rivet_top.wreck(a: {any}, by)
	local _32
	local _33 = a.mind
	local _34 = _33[1]

	if _34 == "Walk" then
		_32 = 1
	elseif _34 == "WindUp" then
		_32 = 2
	elseif _34 == "Aim" then
		_32 = 3
	elseif _34 == "Stagger" then
		_32 = 4
	else
		_32 = 5
	end

	rivet_go(rivet_goes_Mind, _32, 5, "a.mind")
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
			local _35 = 0

			for _36 = 1, #rivet_top.scraps do
				local piece_ = rivet_top.scraps[_36]

				if not piece_.part:IsDescendantOf(a.model) then
					_35 += 1
					rivet_top.scraps[_35] = piece_
				end
			end

			for _36 = #rivet_top.scraps, _35 + 1, -1 do
				rivet_top.scraps[_36] = nil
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
		local _37
		local _38 = a.mind
		local _39 = _38[1]

		if _39 == "Walk" then
			_37 = 1
		elseif _39 == "WindUp" then
			_37 = 2
		elseif _39 == "Aim" then
			_37 = 3
		elseif _39 == "Stagger" then
			_37 = 4
		else
			_37 = 5
		end

		rivet_go(rivet_goes_Mind, _37, 4, "a.mind")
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
	local _40 = buffer.create(9)
	buffer.writeu8(_40, 0, 0)
	buffer.writef64(_40, 1, 0.8)
	remote_buzz:FireClient(player, _40)
	local _41 = buffer.create(9)
	buffer.writeu8(_41, 0, 1)
	buffer.writef64(_41, 1, 0.8)
	remote_buzz:FireClient(player, _41)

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
		local _42
		local it_____: {any}? = Fighter.of[player]

		if it_____ ~= nil then
			_42 = it_____.down
		else
			_42 = nil
		end

		if _42 ~= false then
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

	for _, hand: number in {0, 1} do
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
			local _43 = buffer.create(9)
			buffer.writeu8(_43, 0, hand)
			buffer.writef64(_43, 1, 0.9)
			remote_buzz:FireClient(player, _43)

			if vector.magnitude(rivet_top.hand_speed(player, hand)) >= 10 then
				a.at -= a.facing * 3
				local _44
				local _45 = a.mind
				local _46 = _45[1]

				if _46 == "Walk" then
					_44 = 1
				elseif _46 == "WindUp" then
					_44 = 2
				elseif _46 == "Aim" then
					_44 = 3
				elseif _46 == "Stagger" then
					_44 = 4
				else
					_44 = 5
				end

				rivet_go(rivet_goes_Mind, _44, 4, "a.mind")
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
	local arm = a.model:FindFirstChild("Arm")

	if arm ~= nil and not arm:IsA("BasePart") then
		arm = nil
	end

	if arm == nil then
		return
	end

	local at: CFrame = a.model:GetPivot()
	local lift: number
	local _47 = a.mind
	local _48 = _47[1]

	if _48 == "WindUp" then
		local strikes = _47[2]
		lift = math.rad(70) * math.clamp(1 - (strikes - now) / 0.6, 0, 1)
	elseif _48 == "Aim" then
		lift = math.rad(10)
	elseif _48 == "Stagger" then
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

	local _49 = a.mind
	local _50 = _49[1]

	if _50 == "Walk" then
		local a_foe: number = a.foe

		if away > rivet_top.Foe_range(a_foe) then
			a.at = a_at_ + a.facing * math.min(rivet_top.Foe_speed(a_foe) * dt, away - rivet_top.Foe_range(a_foe))
		elseif now >= a.rests then
			local rivet_held_: {any} = if a_foe == 2 then {"Aim", now + 1} else {"WindUp", now + 0.6}
			a.mind = rivet_held_
		end
	elseif _50 == "WindUp" then
		local strikes = _49[2]

		if now >= strikes then
			rivet_top.strike(a, player)
			a.rests = now + 1.2
			local _51
			local _52 = a.mind
			local _53 = _52[1]

			if _53 == "Walk" then
				_51 = 1
			elseif _53 == "WindUp" then
				_51 = 2
			elseif _53 == "Aim" then
				_51 = 3
			elseif _53 == "Stagger" then
				_51 = 4
			else
				_51 = 5
			end

			rivet_go(rivet_goes_Mind, _51, 1, "a.mind")
			a.mind = Mind_Walk
		end
	elseif _50 == "Aim" then
		local shoots = _49[2]

		if now >= shoots then
			rivet_top.shoot(a, player)
			a.rests = now + 2.5
			local _54
			local _55 = a.mind
			local _56 = _55[1]

			if _56 == "Walk" then
				_54 = 1
			elseif _56 == "WindUp" then
				_54 = 2
			elseif _56 == "Aim" then
				_54 = 3
			elseif _56 == "Stagger" then
				_54 = 4
			else
				_54 = 5
			end

			rivet_go(rivet_goes_Mind, _54, 1, "a.mind")
			a.mind = Mind_Walk
		end
	elseif _50 == "Stagger" then
		local ends = _49[2]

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
			local _57
			local it______: {any}? = Fighter.of[player]

			if it______ ~= nil then
				_57 = it______.down
			else
				_57 = nil
			end

			if _57 ~= false then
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
					local _58 = buffer.create(9)
					buffer.writeu8(_58, 0, hand)
					buffer.writef64(_58, 1, 0.7)
					remote_buzz:FireClient(player, _58)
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
		local _59 = 0

		for _60 = 1, #automatons do
			local a = automatons[_60]

			if a.mind ~= Mind_Broken then
				_59 += 1
				automatons[_59] = a
			end
		end

		for _60 = #automatons, _59 + 1, -1 do
			automatons[_60] = nil
		end
	end

	for _, bolt: {any} in bolts do
		if not rivet_top.fly_(bolt, dt) then
			bolt.life = 0
			bolt.part:Destroy()
		end
	end

	do
		local _61 = 0

		for _62 = 1, #bolts do
			local bolt = bolts[_62]

			if bolt.life > 0 then
				_61 += 1
				bolts[_61] = bolt
			end
		end

		for _62 = #bolts, _61 + 1, -1 do
			bolts[_62] = nil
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
			local _63 = Instance.new("PointLight")
			_63.Color = EMBER
			_63.Brightness = 6
			_63.Range = 14
			_63.Parent = light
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
	local _64 = buffer.create(9)
	buffer.writeu8(_64, 0, hand)
	buffer.writef64(_64, 1, if rivet_Item_kind(gun) == 4 then 0.9 else 0.6)
	remote_buzz:FireClient(player, _64)
	local _65 = buffer.create(1)
	buffer.writeu8(_65, 0, hand)
	remote_recoil:FireClient(player, _65)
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
	local _66 = buffer.create(9)
	buffer.writeu8(_66, 0, hand)
	buffer.writef64(_66, 1, 0.2)
	remote_buzz:FireClient(player, _66)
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

	local _67 = held_frame(gun)

	if _67 == nil then
		return
	end

	local well: vector = _67 * rivet_top.Kind_well(rivet_Item_kind(gun))

	if vector.magnitude(magazine:GetPivot().Position - well) > 0.45 then
		return
	end

	gun:SetAttribute("loaded", true)
	gun:SetAttribute("rounds", rivet_Item_rounds(magazine))
	rivet_top.use_up(player, hand)
	rivet_sound_play(rivet_asset(asset_Gun.magazine, gun))
	local _68 = buffer.create(9)
	buffer.writeu8(_68, 0, hand)
	buffer.writef64(_68, 1, 0.4)
	remote_buzz:FireClient(player, _68)
	local _69 = buffer.create(9)
	buffer.writeu8(_69, 0, Hand_other(hand))
	buffer.writef64(_69, 1, 0.4)
	remote_buzz:FireClient(player, _69)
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
	local _70 = buffer.create(9)
	buffer.writeu8(_70, 0, hand)
	buffer.writef64(_70, 1, 0.5)
	remote_buzz:FireClient(player, _70)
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
		for _, hand: number in {0, 1} do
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
	local _71 = rivet_playing()

	local function _72(p)
		local _73
		local it________: {any}? = Fighter.of[p]

		if it________ ~= nil then
			_73 = it________.down
		else
			_73 = nil
		end

		return _73 == false
	end

	local _74 = _72
	local _75 = {}
	local _76 = 0

	for _, _77 in _71 do
		if _74(_77) then
			_76 += 1
			_75[_76] = _77
		end
	end

	return #_75
end

@native function rivet_top.send_wave(wave: number)
	local foes: {any} = wave_of(wave, #rivet_playing())

	for i: number, foe: number in foes do
		local _78 = (i - 1) % rivet_nonzero(#rivet_top.DOORS, "%") + 1
		local door: vector = rivet_top.DOORS[_78] or rivet_past_end(rivet_top.DOORS, _78)
		spawn_foe(foe, door + Vector3.new(0, 0, math.random(-3, 3)))
		task.wait(1)
		local _79 = stage
		local _80 = _79[1]

		if _80 == "Fight" and _79[2] == wave then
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
		local _81
		local _82 = stage
		local _83 = _82[1]

		if _83 == "Break" then
			_81 = 1
		elseif _83 == "Fight" then
			_81 = 2
		else
			_81 = 3
		end

		rivet_go(rivet_goes_Stage, _81, 2, "stage")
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
			local _84
			local _85 = stage
			local _86 = _85[1]

			if _86 == "Break" then
				_84 = 1
			elseif _86 == "Fight" then
				_84 = 2
			else
				_84 = 3
			end

			rivet_go(rivet_goes_Stage, _84, 3, "stage")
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
			local _87 = buffer.create(9)
			buffer.writeu8(_87, 0, rivet_Item_hand(item))
			buffer.writef64(_87, 1, math.clamp(damage / 50, 0.2, 1))
			remote_buzz:FireClient(player, _87)
		else
			local _88 = buffer.create(9)
			buffer.writeu8(_88, 0, rivet_Item_hand(item))
			buffer.writef64(_88, 1, 0.8)
			remote_buzz:FireClient(player, _88)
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
			all = rivet_top.Slot_all,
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
