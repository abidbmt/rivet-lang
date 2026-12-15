--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Teams = game:GetService("Teams")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 3158 1090 3171 0 3257 1107 3261 3008 3285 0 3287 1795 3297 2398 3305 3832 3321 3843 3333 6 3334 11 3335 12 3336 11 3337 13 3338 11 3339 6 3342 19 3343 20 3344 19 3345 21 3346 19 3347 6 3349 26 3350 33 3351 34 3352 33 3353 35 3354 33 3355 36 3356 33 3357 37 3358 33 3359 26 3361 43 3362 53 3363 43 3365 59 3366 68 3367 69 3368 68 3369 70 3370 68 3371 71 3372 68 3373 72 3374 68 3375 59 3378 78 3379 79 3380 78 3381 80 3382 78 3383 81 3384 78 3385 59 3388 86 3389 59 3392 90 3393 59 3396 94 3397 95 3398 94 3399 96 3400 94 3401 97 3402 94 3403 98 3404 94 3405 99 3406 94 3407 100 3408 94 3409 59 3411 106 3412 112 3413 113 3414 112 3415 114 3416 112 3417 115 3418 112 3419 106 3421 153 3422 154 3423 155 3424 154 3426 159 3427 160 3428 161 3429 162 3431 164 3432 165 3433 166 3434 167 3435 168 3438 171 3439 168 3441 175 3442 176 3443 177 3444 178 3445 179 3446 180 3447 181 3448 182 3450 184 3455 185 3456 186 3457 187 3460 190 3463 193 3464 194 3465 195 3466 196 3468 198 3469 199 3473 203 3474 199 3476 207 3477 208 3478 209 3481 216 3482 209 3484 224 3485 225 3486 224 3488 229 3489 235 3490 229 3492 239 3493 240 3495 242 3496 243 3497 244 3500 246 3503 248 3508 252 3509 248 3511 256 3512 257 3513 258 3516 261 3518 263 3519 264 3522 267 3523 264 3525 271 3526 272 3527 273 3528 274 3529 273 3531 285 3532 286 3533 287 3534 288 3535 289 3538 291 3539 292 3541 293 3544 296 3545 297 3547 298 3550 301 3551 302 3553 303 3556 306 3557 307 3559 308 3562 311 3563 308 3565 314 3566 320 3570 321 3571 320 3572 322 3573 320 3574 314 3576 328 3577 329 3578 330 3581 333 3582 334 3585 337 3586 338 3589 341 3590 342 3600 343 3604 347 3605 348 3608 351 3609 348 3611 361 3612 362 3613 363 3616 366 3627 363 3629 370 3630 381 3633 382 3634 381 3635 383 3636 381 3637 384 3638 381 3639 385 3640 381 3641 386 3642 381 3643 387 3644 381 3646 388 3647 381 3648 389 3649 381 3650 370 3652 394 3654 396 3655 397 3656 398 3658 400 3663 401 3664 402 3668 405 3669 402 3671 507 3672 508 3673 509 3674 510 3675 511 3676 512 3677 513 3678 514 3679 515 3680 516 3681 517 3682 518 3683 519 3684 520 3685 521 3686 522 3687 523 3688 524 3690 526 3691 527 3692 528 3693 527 3694 529 3695 527 3696 526 3698 533 3699 534 3700 535 3701 534 3702 536 3703 534 3704 533 3706 540 3707 541 3708 540 3710 559 3711 560 3712 561 3713 560 3714 562 3715 560 3716 563 3717 560 3718 564 3719 560 3720 565 3721 560 3722 559 3724 569 3725 570 3726 571 3727 570 3728 572 3729 570 3730 569 3732 576 3733 577 3734 578 3735 577 3736 579 3737 577 3738 576 3740 583 3741 584 3742 585 3743 584 3745 588 3746 589 3747 588 3749 593 3750 594 3752 596 3753 597 3756 600 3757 601 3758 600 3760 605 3761 606 3762 607 3764 609 3765 610 3766 611 3767 613 3771 614 3775 618 3776 614 3778 621 3779 622 3790 621 3792 626 3796 628 3797 629 3798 630 3799 631 3800 632 3801 633 3802 634 3803 635 3804 636 3805 637 3806 638 3807 629 3808 628 3810 643 3811 644 3812 646 3813 647 3814 648 3815 649 3816 650 3817 651 3818 652 3819 653 3820 646 3821 644 3823 657 3824 660 3826 662 3827 663 3829 665 3830 666 3831 667 3833 669 3834 670 3835 671 3837 673 3843 679 3844 683 3845 685 3846 687 3848 689 3850 690 3851 691 3852 692 3853 693 3854 694 3855 695 3856 696 3857 697 3858 698 3859 699 3860 689 3862 702 3863 703 3864 704 3865 705 3869 710 3870 714 3871 715 3872 716 3873 717 3874 718 3877 721 3878 722 3880 724 3881 725 3882 726 3883 727 3884 728 3886 730 3888 731 3889 732 3890 733 3891 734 3892 735 3893 736 3894 737 3895 738 3896 730 3900 744 3901 745 3902 746 3903 750 3905 751 3907 752 3908 753 3909 754 3910 756 3911 757 3912 758 3913 759 3914 763 3915 764 3916 765 3917 766 3918 767 3919 750 3920 770 3921 750 3923 773 3924 774 3925 776 3929 777 3931 778 3932 779 3933 780 3934 781 3938 784 3939 785 3942 776 3946 790 3947 791 3948 792 3949 793 3953 797 3954 793 3956 800 3957 801 3959 811 3960 812 3961 813 3963 815 3964 816 3967 819 3968 820 3970 822 3972 823 3973 824 3974 825 3975 826 3976 827 3977 828 3978 829 3979 830 3980 831 3981 822 3986 837 3987 838 3988 840 3989 841 3990 845 3991 846 3993 849 3998 856 4001 859 4004 862 4005 863 4006 864 4007 865 4009 867 4014 868 4018 877 4019 878 4020 879 4021 880 4022 881 4023 882 4024 883 4025 884 4026 885 4028 887 4029 888 4030 889 4031 891 4032 893 4033 894 4034 895 4035 896 4036 897 4037 898 4038 899 4039 891 4042 905 4043 906 4044 907 4045 908 4046 909 4049 913 4050 914 4051 915 4052 916 4053 917 4054 916 4056 937 4057 938 4063 939 4064 938 4066 965 4068 967 4069 968 4072 969 4075 970 4076 969 4078 974 4079 975 4080 976 4082 978 4083 979 4089 981 4090 982 4093 985 4106 986 4107 987 4109 988 4110 989 4112 991 4115 992 4117 994 4122 1000 4123 1001 4124 1002 4127 1003 4129 1005 4130 1006 4131 1007 4137 1009 4138 1010 4144 1011 4145 1013 4149 1014 4155 1020 4156 1014 4158 1025 4159 1026 4160 1025 4162 1029 4163 1030 4166 1031 4168 1033 4173 1036 4176 1041 4177 1042 4178 1043 4180 1045 4181 1046 4184 1047 4187 1048 4188 1049 4191 1052 4194 1054 4197 1055 4198 1056 4201 1059 4203 1052 4206 1063 4212 1064 4218 1065 4220 1066 4221 1067 4222 1068 4223 1069 4224 1070 4225 1069 4227 1090 4228 1102 4229 1090 4241 1100 4254 1107 4264 1108 4277 1113 4278 1114 4284 1115 4285 1116 4287 1118 4290 1119 4294 1122 4297 1123 4299 1124 4301 1125 4304 1126 4306 1127 4311 1224 4313 1227 4314 1228 4315 1229 4317 1231 4318 1232 4320 1234 4322 1236 4325 1239 4326 1240 4327 1241 4328 1242 4329 1241 4331 1246 4332 1247 4334 1249 4337 1250 4338 1251 4340 1253 4341 1254 4345 1258 4351 1259 4352 1258 4354 1262 4355 1263 4366 1262 4368 1266 4369 1267 4380 1266 4382 1270 4383 1271 4386 1272 4389 1275 4390 1276 4391 1275 4393 1279 4394 1280 4395 1281 4397 1283 4398 1284 4399 1285 4401 1287 4402 1288 4403 1289 4405 1291 4406 1292 4407 1293 4408 1294 4413 1299 4414 1300 4416 1302 4417 1303 4419 1305 4420 1306 4421 1308 4424 1309 4427 1312 4429 1313 4430 1314 4431 1315 4436 1320 4437 1321 4438 1320 4440 1335 4441 1336 4442 1337 4444 1339 4445 1340 4447 1342 4448 1343 4449 1345 4452 1346 4454 1348 4459 1353 4460 1354 4466 1355 4467 1357 4485 1358 4488 1359 4492 1363 4509 1364 4514 1370 4515 1371 4521 1373 4522 1374 4525 1377 4528 1378 4529 1379 4532 1382 4545 1384 4546 1382 4548 1386 4549 1387 4550 1388 4552 1390 4555 1393 4559 1396 4560 1397 4561 1398 4562 1399 4565 1402 4583 1403 4589 1404 4591 1405 4593 1407 4596 1408 4600 1413 4601 1414 4602 1415 4603 1416 4608 1421 4609 1423 4615 1424 4621 1426 4622 1427 4626 1422 4642 1432 4643 1433 4659 1435 4660 1436 4661 1437 4664 1440 4665 1441 4666 1442 4669 1445 4675 1447 4678 1448 4681 1451 4682 1452 4683 1453 4684 1454 4685 1455 4686 1454 4688 1637 4689 1643 4690 1644 4691 1643 4692 1645 4693 1643 4694 1646 4695 1643 4696 1637 4699 1652 4700 1653 4701 1652 4702 1654 4703 1652 4704 1655 4705 1652 4706 1637 4709 1660 4710 1661 4711 1660 4712 1662 4713 1660 4714 1663 4715 1660 4716 1637 4718 1683 4719 1684 4721 1686 4722 1687 4723 1688 4727 1692 4728 1688 4730 1695 4731 1696 4750 1695 4752 1699 4754 1702 4755 1703 4756 1704 4759 1707 4769 1708 4772 1711 4773 1708 4775 1714 4776 1716 4782 1718 4783 1719 4786 1722 4789 1715 4801 1726 4802 1727 4814 1728 4817 1731 4823 1733 4824 1734 4827 1737 4828 1739 4829 1741 4830 1742 4832 1743 4838 1744 4843 1745 4844 1746 4845 1747 4846 1739 4847 1752 4848 1753 4849 1752 4851 1757 4852 1758 4854 1759 4855 1760 4856 1761 4857 1760 4859 1764 4860 1765 4871 1764 4873 1769 4907 1771 4913 1773 4914 1774 4917 1777 4920 1778 4924 1770 4927 1783 4928 1784 4934 1786 4937 1787 4940 1790 4941 1791 4942 1793 4943 1795 4944 1796 4945 1797 4946 1798 4947 1799 4948 1800 4949 1801 4950 1802 4951 1803 4952 1793 4953 1809 4954 1793 4956 1812 4957 1813 4961 1814 4962 1815 4966 1819 4967 1815 4969 1823 4970 1824 4976 1825 4978 1827 4979 1828 4982 1831 4984 1833 4985 1834 4988 1837 4989 1838 4990 1839 4991 1838 4993 1843 4994 1845 5000 1846 5002 1848 5003 1849 5006 1852 5007 1854 5008 1856 5009 1857 5011 1858 5016 1859 5017 1860 5018 1861 5019 1862 5020 1854 5023 1844 5035 1869 5036 1870 5039 1872 5040 1873 5043 1876 5044 1877 5045 1878 5048 1881 5049 1882 5050 1883 5051 1884 5053 1886 5054 1887 5057 1890 5061 1894 5064 1895 5067 1896 5068 1897 5069 1898 5072 1901 5075 1904 5076 1901 5078 1907 5079 1908 5081 1909 5085 1913 5086 1914 5087 1915 5089 1916 5130 1917 5171 1919 5172 1920 5174 1922 5175 1923 5176 1924 5179 1927 5182 1930 5187 1936 5188 1937 5189 1938 5192 1941 5193 1942 5196 1945 5197 1946 5201 2014 5202 2015 5204 2017 5205 2018 5218 2019 5229 2018 5231 2022 5232 2023 5234 2025 5235 2026 5236 2027 5256 2031 5257 2027 5259 2035 5260 2036 5295 2035 5297 2045 5299 2048 5300 2049 5301 2050 5305 2054 5306 2055 5307 2056 5308 2057 5309 2058 5311 2060 5312 2061 5318 2063 5319 2064 5320 2065 5325 2070 5328 2079 5329 2080 5332 2081 5333 2082 5337 2086 5338 2082 5340 2089 5341 2090 5347 2091 5366 2095 5367 2096 5373 2097 5379 2098 5381 2100 5384 2101 5388 2104 5407 2106 5408 2107 5410 2109 5412 2111 5415 2112 5419 2115 5422 2118 5425 2121 5426 2123 5432 2124 5433 2125 5434 2126 5435 2127 5436 2128 5438 2129 5440 2130 5443 2122 5459 2133 5482 2135 5488 2136 5504 2138 5505 2139 5508 2142 5510 2144 5511 2145 5515 2148 5516 2149 5518 2150 5521 2134 5524 2153 5525 2155 5528 2154 5540 2159 5562 2161 5568 2163 5569 2164 5572 2167 5575 2168 5576 2169 5579 2172 5580 2173 5583 2176 5585 2177 5588 2160 5591 2181 5592 2183 5598 2184 5604 2185 5606 2187 5607 2188 5610 2191 5611 2192 5612 2193 5615 2196 5617 2197 5642 2199 5643 2200 5644 2201 5647 2204 5658 2208 5659 2209 5660 2210 5663 2213 5669 2214 5670 2216 5671 2218 5672 2219 5674 2220 5680 2221 5685 2222 5686 2223 5687 2224 5688 2225 5689 2216 5691 2231 5692 2232 5696 2182 5708 2237 5709 2239 5715 2241 5716 2242 5720 2238 5736 2247 5737 2248 5738 2249 5739 2250 5741 2251 5782 2252 5823 2254 5824 2255 5829 2260 5830 2261 5831 2262 5832 2263 5836 2267 5837 2263 5839 2270 5840 2271 5848 2272 5849 2271 5862 2270 5864 2280 5865 2281 5866 2282 5867 2283 5869 2285 5870 2286 5876 2287 5877 2289 5881 2290 5884 2292 5885 2294 5886 2292 5907 2289 5908 2306 5909 2289 5911 2309 5915 2328 5917 2329 5919 2330 5921 2331 5923 2332 5926 2335 5927 2336 5930 2337 5936 2338 5937 2337 5951 2335 5953 2342 5954 2343 5955 2344 5956 2343 5957 2345 5958 2343 5959 2342 5961 2349 5962 2350 5963 2351 5966 2352 5971 2356 5972 2357 5973 2358 5974 2359 5979 2365 5980 2366 5981 2367 5984 2370 5993 2372 5994 2373 5995 2374 5996 2375 5997 2377 5998 2386 6000 2388 6001 2389 6002 2390 6006 2394 6011 2397 6012 2398 6013 2399 6016 2402 6017 2403 6019 2405 6020 2406 6025 2412 6026 2413 6028 2415 6029 2416 6033 2420 6034 2421 6036 2422 6037 2424 6040 2425 6042 2427 6045 2430 6046 2431 6052 2432 6053 2434 6063 2435 6068 2441 6069 2442 6071 2443 6073 2444 6075 2445 6077 2446 6080 2448 6081 2449 6084 2452 6087 2454 6088 2455 6094 2457 6097 2458 6102 2462 6104 2463 6108 2476 6109 2477 6115 2479 6116 2480 6119 2483 6121 2484 6124 2486 6125 2487 6126 2488 6127 2489 6128 2490 6132 2495 6133 2496 6139 2498 6142 2499 6145 2500 6148 2503 6150 2504 6152 2505 6154 2506 6155 2507 6158 2510 6159 2512 6169 2513 6173 2511 6185 2518 6186 2519 6188 2521 6189 2522 6195 2524 6198 2525 6201 2527 6202 2528 6205 2531 6210 2536 6211 2537 6213 2538 6215 2539 6218 2543 6219 2544 6222 2545 6228 2546 6229 2545 6242 2543 6244 2551 6245 2552 6251 2554 6252 2555 6255 2558 6256 2559 6259 2560 6260 2561 6264 2565 6265 2566 6266 2567 6269 2570 6270 2571 6273 2574 6274 2575 6278 2579 6279 2580 6285 2582 6286 2583 6290 2587 6291 2588 6297 2590 6298 2591 6302 2595 6303 2596 6309 2598 6310 2599 6314 2605 6315 2606 6317 2608 6318 2609 6324 2610 6326 2612 6327 2613 6328 2614 6331 2617 6335 2620 6341 2621 6343 2623 6344 2624 6346 2626 6347 2627 6348 2628 6349 2629 6352 2633 6353 2634 6355 2635 6357 2636 6358 2637 6361 2641 6362 2642 6363 2643 6365 2645 6372 2686 6373 2687 6375 2691 6384 2692 6385 2693 6386 2694 6387 2695 6388 2696 6389 2697 6390 2698 6392 2700 6393 2701 6399 2703 6400 2704 6403 2707 6409 2709 6413 2710 6419 2712 6420 2713 6421 2714 6422 2715 6427 2720 6430 2721 6431 2722 6432 2723 6433 2725 6435 2727 6436 2728 6437 225 6438 2728 6439 2729 6440 2730 6443 2731 6446 2734 6449 2737 6450 2738 6451 2739 6454 2742 6455 2743 6456 2744 6459 2748 6460 2749 6462 2751 6463 2752 6465 2754 6472 2755 6478 2759 6479 2760 6485 2762 6488 2763 6489 2764 6494 2770 6495 2771 6496 2772 6498 2773 6500 2774 6505 2780 6506 2782 6512 2783 6513 2784 6515 2786 6516 2787 6519 2790 6520 2791 6523 2794 6536 2796 6537 2797 6540 2800 6541 2801 6542 2802 6544 2803 6545 2804 6546 2805 6547 2807 6549 2816 6551 2818 6552 2819 6553 2820 6561 2824 6563 2826 6564 2827 6565 2828 6569 2781 6593 2832 6594 2834 6600 2835 6602 2837 6603 2838 6606 2841 6608 2842 6611 2833 6622 3039 6623 3040 6624 3041 6625 3042 6626 3043 6627 3046 6628 3047 6629 3048 6630 3049 6631 3050 6633 3053 6634 3054 6635 3055 6636 3054 6637 3056 6638 3054 6639 3053 6641 3061 6642 3062 6669 3061 6671 3066 6672 3067 6673 3066 6675 3071 6676 3072 6682 3074 6683 3075 6686 3078 6687 3075 6689 3081 6690 3082 6700 3081 6702 3086 6703 3087 6706 3088 6712 3089 6713 3088 6727 3086 6729 3094 6730 3095 6736 3097 6739 3098 6740 3099 6741 3100 6742 3101 6746 3106 6747 3107 6748 3108 6750 3109 6752 3110 6754 3111 6756 3112 6758 3113 6760 3114 6762 3115 6765 3119 6766 3120 6772 3122 6775 3124 6777 3125 6779 3126 6781 3127 6783 3128 6785 3129 6786 3131 6789 3132 6790 3133 6796 3140 6797 3141 6803 3143 6806 3145 6808 3146 6810 3148 6813 3149 6814 3150 6820 3158 6821 3159 6827 3160 6830 3161 6832 3163 6833 3164 6839 3165 6845 3168 6848 3169 6853 3173 6856 3176 6859 3177 6863 3182 6864 3184 6870 3185 6872 3187 6873 3188 6876 3191 6879 3192 6884 3196 6885 3197 6888 3198 6890 3199 6892 3200 6893 3201 6896 3183 6907 3217 6910 3220 6911 3221 6914 3223 6915 3224 6916 3223 6917 3226 6918 3223 6919 3228 6925 3230 6928 3231 6931 3234 6932 3235 6933 3234 6934 3220 6936 3240 6938 3242 6939 3243 6942 3245 6943 3246 6949 3248 6950 3249 6953 3252 6956 3254 6962 3255 6964 3257 6967 3258 6981 3259 6982 3260 6984 3262 6987 3265 6993 3271 7028 3273 7034 3275 7035 3276 7038 3279 7040 3280 7042 3281 7046 3272 7049 3284 7050 3286 7053 3287 7058 3285 7070 3325 7071 3326 7072 3327 7075 3328 7089 3329 7090 3330 7093 3333 7094 3334 7095 3333 7097 3338 7098 3339 7099 3340 7100 3339 7102 3600 7103 3601 7104 3600 7106 3610 7107 3611 7108 3612 7109 3613 7112 3614 7115 3617 7118 3614 7120 3622 7121 3623 7122 3624 7125 3623 7127 3628 7128 3629 7129 3628 7131 3654 7132 3655 7133 3654 7135 3659 7136 3660 7138 3662 7139 3663 7142 3666 7143 3663 7145 3670 7146 3671 7147 3670 7149 4245 7150 4246 7151 4247 7154 4250 7155 4251 7156 4252 7158 4254 7159 4255 7160 4256 7161 4257 7166 4275 7167 4276 7168 4277 7169 4278 7170 4279 7172 4281 7173 4282 7176 4285 7177 4286 7178 4287 7181 4290 7182 4291 7185 4294 7186 4295 7189 4298 7190 4299 7193 4302 7194 4303 7197 4306 7198 4307 7201 4311 7202 4312 7203 4313 7204 4314 7207 4317 7208 4318 7213 4321 7214 4322 7216 4324 7217 4325 7229 4329 7230 4330 7231 4331 7236 4334 7237 4335 7238 4336 7239 4337 7244 4341 7245 4342 7247 4344 7248 4345 7249 4346 7250 4347 7251 4348 7256 0", {"rules.rivet", 0, "look.rivet", 504, "map.rivet", 542, "near.rivet", 954, "ranks.rivet", 1086, "controls.rivet", 1130, "rivet/note.rivet", 1163, "trucks.rivet", 1177, "bases.rivet", 1619, "squads.rivet", 1956, "front.rivet", 2318, "wounds.rivet", 2465, "guns.rivet", 2651, "army.rivet", 2971, "spawns.rivet", 3208, "played.rivet", 3308, "rivet/time.rivet", 3598, "screen.rivet", 3630, "rivet/prelude.rivet", 4238, "main.rivet", 4260}, debug.info(1, "l") - 17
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
		local first = table.create(6, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(6, false)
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
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 6))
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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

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

local Round = rivet_entity("Round", {"at", "speed", "by", "side", "gun", "seen", "age"})
local Round_at, Round_speed, Round_by, Round_side, Round_gun, Round_seen, Round_age = Round.at, Round.speed, Round.by, Round.side, Round.gun, Round.seen, Round.age

local function rivet_add_Round(v1, v2, v3, v4, v5, v6, v7)
	local free = Round[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Round[1] + 1
		Round[1] = s
	end

	Round[2] += 1
	local n = (Round[4][s] or 0) + 1
	Round[4][s] = n
	local h = s + n * 16777216
	Round[5][s] = h
	Round_at[s] = v1
	Round_speed[s] = v2
	Round_by[s] = v3
	Round_side[s] = v4
	Round_gun[s] = v5
	Round_seen[s] = v6
	Round_age[s] = v7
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

local function rivet_go(m: any, from: number, to: number, place: string, ...)
	if not m[from][to] then
		error(`{place} can't go from {m.names[from]} to {m.names[to]}: {m.ways[from]}`, 2)
	end
end

local rivet_goes_Life = {
	names = { "Waiting", "Alive", "Down" },
	ways = {
		"Waiting goes to Alive",
		"Alive goes to Down or Waiting",
		"Down goes to Alive or Waiting",
	},
	{ [2] = true },
	{ [3] = true, [1] = true },
	{ [2] = true, [1] = true },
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
	rivet_set(), -- Record.xp
	rivet_set(), -- Score.xp
	rivet_set(), -- Soldier.at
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
	rivet_set(), -- Soldier.side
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

local rivet_names_Side = {"North", "South"}
local rivet_names_Kind = {"Sandbags", "Wall", "Ammo"}

local function rivet_Flag_index(i: Instance): any
	local v = i:GetAttribute("index")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Radio_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Radio_supply(i: Instance): any
	local v = i:GetAttribute("supply")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Radio_threat(i: Instance): any
	local v = i:GetAttribute("threat")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Piece_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Piece_kind(i: Instance): any
	local v = i:GetAttribute("kind")
	local c = if type(v) == "string" then table.find(rivet_names_Kind, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Piece_done(i: Instance): any
	local v = i:GetAttribute("done")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Crate_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Crate_uses(i: Instance): any
	local v = i:GetAttribute("uses")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 4
end

local function rivet_Rally_squad(i: Instance): any
	local v = i:GetAttribute("squad")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 0
end

local function rivet_Rally_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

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

local function rivet_kids_why(x: Instance, kind: any, path: string): string?
	local function a(class: string): string
		local an = string.find(class, "^[AEIO]") ~= nil or string.find(class, "^Un[^i]") ~= nil
		return if an then `an {class}` else `a {class}`
	end

	local class = if type(kind) == "string" then kind else kind[1]

	if not x:IsA(class) then
		return `\`{path}\` is {a(x.ClassName)}, not {a(class)} ({x:GetFullName()})`
	end

	if type(kind) == "string" then
		return nil
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `\`{path}.{kind[i]}\` is missing from {x:GetFullName()}`
		end

		local why = rivet_kids_why(c, kind[i + 1], `{path}.{kind[i]}`)

		if why ~= nil then
			return why
		end
	end

	return nil
end

local function rivet_as_kids_sure(x: Instance?, kids: { any }, what: string, name: string, class: boolean?, ...): Instance
	local found = rivet_as_kids(x, kids, class)

	if found ~= nil then
		return found
	end

	local why = if x == nil then nil else rivet_kids_why(x, kids, name)

	if why == nil then
		error(`\`{what}\` is nil`, 2)
	end

	error(`\`{what}\` is nil: {why}`, 2)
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
local Change_Same = table.freeze({"Same"})
local Outcome_Going = table.freeze({"Going"})
local Outcome_Draw = table.freeze({"Draw"})
local Deed_Took = table.freeze({"Took"})
local Deed_Held = table.freeze({"Held"})
local Deed_Hit = table.freeze({"Hit"})
local Deed_Downed = table.freeze({"Downed"})
local Deed_Revived = table.freeze({"Revived"})
local Deed_Bandaged = table.freeze({"Bandaged"})
local Deed_Built = table.freeze({"Built"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_steer = Instance.new("RemoteEvent")
remote_steer.Name = "steer"
remote_steer.Parent = rivet_remotes
local remote_show_trucks = Instance.new("UnreliableRemoteEvent")
remote_show_trucks.Name = "show_trucks"
remote_show_trucks.Parent = rivet_remotes
local remote_show_trucks_sure = Instance.new("RemoteEvent")
remote_show_trucks_sure.Name = "show_trucks!"
remote_show_trucks_sure.Parent = rivet_remotes
local remote_build_radio = Instance.new("RemoteEvent")
remote_build_radio.Name = "build_radio"
remote_build_radio.Parent = rivet_remotes
local remote_place_piece = Instance.new("RemoteEvent")
remote_place_piece.Name = "place_piece"
remote_place_piece.Parent = rivet_remotes
local remote_drop_crate = Instance.new("RemoteEvent")
remote_drop_crate.Name = "drop_crate"
remote_drop_crate.Parent = rivet_remotes
local remote_show_squads = Instance.new("RemoteEvent")
remote_show_squads.Name = "show_squads"
remote_show_squads.Parent = rivet_remotes
local remote_create_squad = Instance.new("RemoteEvent")
remote_create_squad.Name = "create_squad"
remote_create_squad.Parent = rivet_remotes
local remote_join_squad = Instance.new("RemoteEvent")
remote_join_squad.Name = "join_squad"
remote_join_squad.Parent = rivet_remotes
local remote_quit_squad = Instance.new("RemoteEvent")
remote_quit_squad.Name = "quit_squad"
remote_quit_squad.Parent = rivet_remotes
local remote_pick_role = Instance.new("RemoteEvent")
remote_pick_role.Name = "pick_role"
remote_pick_role.Parent = rivet_remotes
local remote_drop_rally = Instance.new("RemoteEvent")
remote_drop_rally.Name = "drop_rally"
remote_drop_rally.Parent = rivet_remotes
local remote_mark_map = Instance.new("RemoteEvent")
remote_mark_map.Name = "mark_map"
remote_mark_map.Parent = rivet_remotes
local remote_show_team = Instance.new("UnreliableRemoteEvent")
remote_show_team.Name = "show_team"
remote_show_team.Parent = rivet_remotes
local remote_show_team_sure = Instance.new("RemoteEvent")
remote_show_team_sure.Name = "show_team!"
remote_show_team_sure.Parent = rivet_remotes
local remote_give_up = Instance.new("RemoteEvent")
remote_give_up.Name = "give_up"
remote_give_up.Parent = rivet_remotes
local remote_fire = Instance.new("RemoteEvent")
remote_fire.Name = "fire"
remote_fire.Parent = rivet_remotes
local remote_reload = Instance.new("RemoteEvent")
remote_reload.Name = "reload"
remote_reload.Parent = rivet_remotes
local remote_tracers = Instance.new("RemoteEvent")
remote_tracers.Name = "tracers"
remote_tracers.Parent = rivet_remotes
local remote_hit_mark = Instance.new("RemoteEvent")
remote_hit_mark.Name = "hit_mark"
remote_hit_mark.Parent = rivet_remotes
local remote_hurt_you = Instance.new("RemoteEvent")
remote_hurt_you.Name = "hurt_you"
remote_hurt_you.Parent = rivet_remotes
local remote_switch_side = Instance.new("RemoteEvent")
remote_switch_side.Name = "switch_side"
remote_switch_side.Parent = rivet_remotes
local remote_deploy = Instance.new("RemoteEvent")
remote_deploy.Name = "deploy"
remote_deploy.Parent = rivet_remotes
local remote_hold_back = Instance.new("RemoteEvent")
remote_hold_back.Name = "hold_back"
remote_hold_back.Parent = rivet_remotes
local remote_synced_points = Instance.new("RemoteEvent")
remote_synced_points.Name = "synced_points"
remote_synced_points.Parent = rivet_remotes
local remote_synced_north_tickets = Instance.new("RemoteEvent")
remote_synced_north_tickets.Name = "synced_north_tickets"
remote_synced_north_tickets.Parent = rivet_remotes
local remote_synced_south_tickets = Instance.new("RemoteEvent")
remote_synced_south_tickets.Name = "synced_south_tickets"
remote_synced_south_tickets.Parent = rivet_remotes
local remote_synced_ends = Instance.new("RemoteEvent")
remote_synced_ends.Name = "synced_ends"
remote_synced_ends.Parent = rivet_remotes
local remote_synced_result = Instance.new("RemoteEvent")
remote_synced_result.Name = "synced_result"
remote_synced_result.Parent = rivet_remotes
local remote_synced_next_wave = Instance.new("RemoteEvent")
remote_synced_next_wave.Name = "synced_next_wave"
remote_synced_next_wave.Parent = rivet_remotes
local remote_input_Act_work = Instance.new("RemoteEvent")
remote_input_Act_work.Name = "input Act.work"
remote_input_Act_work.Parent = rivet_remotes
local remote_input_Act_bandage = Instance.new("RemoteEvent")
remote_input_Act_bandage.Name = "input Act.bandage"
remote_input_Act_bandage.Parent = rivet_remotes
local remote_input_Act_ride = Instance.new("RemoteEvent")
remote_input_Act_ride.Name = "input Act.ride"
remote_input_Act_ride.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_latest(fast: any, sure: any)
	local count, everyone, waiting, known = 0, nil, {}, {}

	local function fire(remote: any, player: any, b: buffer, x: any)
		if player and x then
			remote:FireClient(player, b, x)
		elseif player then
			remote:FireClient(player, b)
		elseif x then
			remote:FireAllClients(b, x)
		else
			remote:FireAllClients(b)
		end
	end

	local Players = game:GetService("Players")

	Players.PlayerAdded:Connect(function(player)
		if everyone ~= nil then
			known[player] = true
			fire(sure, player, everyone[1], everyone[2])
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		waiting[player] = nil
		known[player] = nil
	end)

	return function(player: any, b: buffer, x: any)
		count = (count + 1) % 65536
		buffer.writeu16(b, 0, count)
		local key = player or true
		local call = { b, x }

		if not player then
			everyone = call
		end

		-- An unreliable message holds at most 997 bytes; each value beside
		-- the buffer is counted as 16.
		if buffer.len(b) + (if x then 16 * #x else 0) > 997 or (player and not known[player]) then
			if player then
				known[player] = true
			end

			waiting[key] = nil
			fire(sure, player, b, x)
			return
		end

		fire(fast, player, b, x)

		if waiting[key] == nil then
			task.delay(2, function()
				local c = waiting[key]
				waiting[key] = nil

				if c ~= nil then
					fire(sure, player, c[1], c[2])
				end
			end)
		end

		waiting[key] = call
	end
end

local remote_show_trucks_latest = rivet_latest(remote_show_trucks, remote_show_trucks_sure)
local remote_show_team_latest = rivet_latest(remote_show_team, remote_show_team_sure)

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

local remote_steer_limit = rivet_limit(30)
local remote_build_radio_limit = rivet_limit(1)
local remote_place_piece_limit = rivet_limit(2)
local remote_drop_crate_limit = rivet_limit(1)
local remote_create_squad_limit = rivet_limit(1)
local remote_join_squad_limit = rivet_limit(2)
local remote_quit_squad_limit = rivet_limit(2)
local remote_pick_role_limit = rivet_limit(2)
local remote_drop_rally_limit = rivet_limit(1)
local remote_mark_map_limit = rivet_limit(2)
local remote_give_up_limit = rivet_limit(1)
local remote_fire_limit = rivet_limit(15)
local remote_reload_limit = rivet_limit(2)
local remote_switch_side_limit = rivet_limit(1)
local remote_deploy_limit = rivet_limit(4)
local remote_hold_back_limit = rivet_limit(4)
local remote_input_Act_ride_limit = rivet_limit(2)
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

	@native function rivet_pack.show_trucks(a1)
		local at = 2
		local x, xn = {}, 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]

			if at + 90 > room then
				grow(at + 90)
			end

			at = int(at, v3.id)
			buffer.writeu8(out, at, v3.side)

			do
				local c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16 = v3.frame:GetComponents()
				buffer.writef32(out, at + 1, c5)
				buffer.writef32(out, at + 5, c6)
				buffer.writef32(out, at + 9, c7)
				buffer.writef32(out, at + 13, c8)
				buffer.writef32(out, at + 17, c9)
				buffer.writef32(out, at + 21, c10)
				buffer.writef32(out, at + 25, c11)
				buffer.writef32(out, at + 29, c12)
				buffer.writef32(out, at + 33, c13)
				buffer.writef32(out, at + 37, c14)
				buffer.writef32(out, at + 41, c15)
				buffer.writef32(out, at + 45, c16)
			end

			buffer.writef64(out, at + 49, v3.speed)
			at += 57
			at = int(at, v3.supply)

			if v3.driver == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				xn += 1
				x[xn] = v3.driver
				at += 1
			end

			local l17 = v3.riders
			local n20 = #l17

			if at + 8 > room then
				grow(at + 8)
			end

			at = uint(out, at, n20)

			for i18 = 1, n20 do
				local v19 = l17[i18]
				xn += 1
				x[xn] = v19
			end
		end

		return taken(at), x
	end

	function rivet_unpack.place_piece(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 21 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 2 then
			return false
		end

		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))

		if (a2.X + a2.Y + a2.Z) * 0 ~= 0 then
			return false
		end

		local a3 = buffer.readf64(b, at + 13)

		if a3 * 0 ~= 0 then
			return false
		end

		return true, a1, a2, a3
	end

	@native function rivet_pack.show_squads(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.id)
			at = str(at, v3.name)
			at = str(at, v3.leader)
			local l5 = v3.members
			local n8 = #l5

			if at + 8 > room then
				grow(at + 8)
			end

			at = uint(out, at, n8)

			for i6 = 1, n8 do
				local v7 = l5[i6]
				at = str(at, v7)
			end

			local l9 = v3.roles
			local n12 = #l9

			if at + 8 + n12 * 1 > room then
				grow(at + 8 + n12 * 1)
			end

			at = uint(out, at, n12)

			for i10 = 1, n12 do
				local v11 = l9[i10]
				buffer.writeu8(out, at, v11)
				at += 1
			end
		end

		return taken(at)
	end

	function rivet_unpack.join_squad(b, x)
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

	function rivet_unpack.pick_role(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 5 then
			return false
		end

		return true, a1
	end

	@native function rivet_pack.show_team(a1)
		local at = 2
		local l1 = a1.mates
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 13 > room then
				grow(at + 13)
			end

			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			buffer.writeu8(out, at + 12, (if v3.down then 1 else 0) + (if v3.leader then 2 else 0))
			at += 13
		end

		if at + 26 > room then
			grow(at + 26)
		end

		if a1.mark == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			local p6 = a1.mark
			buffer.writef32(out, at + 1, p6.X)
			buffer.writef32(out, at + 5, p6.Y)
			buffer.writef32(out, at + 9, p6.Z)
			at += 13
		end

		if a1.rally == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			local p7 = a1.rally
			buffer.writef32(out, at + 1, p7.X)
			buffer.writef32(out, at + 5, p7.Y)
			buffer.writef32(out, at + 9, p7.Z)
			at += 13
		end

		local l8 = a1.bases
		local n11 = #l8

		if at + 8 + n11 * 60 > room then
			grow(at + 8 + n11 * 60)
		end

		at = uint(out, at, n11)

		for i9 = 1, n11 do
			local v10 = l8[i9]
			at = int(at, v10.id)
			local p12 = v10.at
			buffer.writef32(out, at, p12.X)
			buffer.writef32(out, at + 4, p12.Y)
			buffer.writef32(out, at + 8, p12.Z)
			at += 12
			at = int(at, v10.supply)
			at = int(at, v10.threat)
		end

		return taken(at)
	end

	@native function rivet_pack.tracers(a1)
		local n1 = #a1
		local out, at = buffer.create(n1 * 33), 0
		local l2 = a1

		for i3 = 1, n1 do
			local v4 = l2[i3]
			local p5 = v4.from
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			local p6 = v4.speed
			buffer.writef32(out, at + 12, p6.X)
			buffer.writef32(out, at + 16, p6.Y)
			buffer.writef32(out, at + 20, p6.Z)
			buffer.writef64(out, at + 24, v4.fired)
			buffer.writeu8(out, at + 32, v4.side)
			at += 33
		end

		return out
	end

	function rivet_pack.hit_mark(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_unpack.deploy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0

		if at + 1 > len then
			return false
		end

		local a1 = buffer.readu8(b, at)

		if a1 > 2 then
			return false
		end

		at += 1
		local a2
		a2, at = readint(b, at, len)

		if a2 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end

	@native function rivet_pack.synced_points(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 26 > room then
			grow(at + 8 + n4 * 26)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3.index)

			if v3.held == nil then
				buffer.writeu8(out, at, 0)
				at += 1
			else
				buffer.writeu8(out, at, 1)
				buffer.writeu8(out, at + 1, v3.held)
				at += 2
			end

			buffer.writef64(out, at, v3.bar)
			at += 8
		end

		return taken(at)
	end

	function rivet_pack.synced_north_tickets(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_south_tickets(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_result(a1)
		local at = 0
		local c1 = a1[1]
		buffer.writeu8(out, at, if c1 == "Going" then 0 elseif c1 == "Won" then 1 else 2)
		at += 1

		if c1 == "Won" then
			buffer.writeu8(out, at, a1[2])
			at += 1
		end

		return taken(at)
	end
end

local function rivet_heard(actions: { any })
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

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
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
				state = fresh()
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

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Act = rivet_heard({
	{ "work", "Bool", "changes", remote_input_Act_work, nil, 17, 18 },
	{ "bandage", "Bool", "changes", remote_input_Act_bandage, nil, 20, 21 },
	{ "ride", "Bool", "presses", remote_input_Act_ride, remote_input_Act_ride_limit, 23 },
})

rivet_said[17] = {"Act.work.Pressed", false}
rivet_said[18] = {"Act.work.Released", false}
rivet_said[19] = {"Act.work.StateChanged", false, "v"}
rivet_said[20] = {"Act.bandage.Pressed", false}
rivet_said[21] = {"Act.bandage.Released", false}
rivet_said[22] = {"Act.bandage.StateChanged", false, "v"}
rivet_said[23] = {"Act.ride.Pressed", false}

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

local Record = rivet_saved("Record", function()
	return {xp = 0, taken = 0, downed = 0, revived = 0, carried = 0, built = 0, wins = 0, matches = 0}
end, {
	{"xp", "int", nil},
	{"taken", "int", nil},
	{"downed", "int", nil},
	{"revived", "int", nil},
	{"carried", "int", nil},
	{"built", "int", nil},
	{"wins", "int", nil},
	{"matches", "int", nil},
}, false)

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

local Score = rivet_per_player(function()
	return {xp = 0}
end, { "xp" })

local Soldier = rivet_per_player(function()
	return {side = 0, role = 0, squad = 0, life = 0, health = 100, bleeding = false, bleeds_out = workspace:GetServerTimeNow(), bandages = 2, rounds = 0, magazines = 0, reloading = false, reloaded = workspace:GetServerTimeNow(), next_shot = workspace:GetServerTimeNow(), spawn = 0, radio = 0, ready = false, truck = 0, doing = 0, doing_since = workspace:GetServerTimeNow(), doing_on = nil, crate_ready = workspace:GetServerTimeNow(), at = Vector3.new(0, 0, 0), seen = {}, seen_next = 1, tracers = {}, squads_for = nil}
end, { "side", "role", "squad", "life", "health", "bleeding", "bleeds_out", "bandages", "rounds", "magazines", "reloading", "reloaded", "next_shot", "spawn", "radio", "ready", "truck", "doing", "doing_since", "doing_on", "crate_ready", "at", "seen", "seen_next", "tracers", "squads_for" })

rivet_mirror_kind(Soldier, "Soldier", {
	{"side", {cases = {"North", "South"}}, nil},
	{"role", {cases = {"Rifleman", "Medic", "Gunner", "Marksman", "Engineer", "Leader"}}, nil},
	{"squad", "int", nil},
	{"life", {cases = {"Waiting", "Alive", "Down"}}, nil},
	{"health", "int", nil},
	{"bleeding", "bool", nil},
	{"bleeds_out", "number", nil},
	{"bandages", "int", nil},
	{"rounds", "int", nil},
	{"magazines", "int", nil},
	{"reloading", "bool", nil},
	{"spawn", {cases = {"Main", "Rally", "Radio"}}, nil},
	{"radio", "int", nil},
	{"ready", "bool", nil},
	{"truck", "int", nil},
	{"doing", {cases = {"Nothing", "Reviving", "Bandaging", "Digging"}}, nil},
	{"doing_since", "number", nil},
})

rivet_per_player_start()

function rivet_top.rivet_show_Kind(value: number)
	if value == 0 then
		return "Sandbags"
	elseif value == 1 then
		return "Wall"
	else
		return "Ammo"
	end
end

@native function rivet_top.rivet_show_Side(value: number)
	if value == 0 then
		return "North"
	else
		return "South"
	end
end

function rivet_top.rivet_show_Role(value: number)
	if value == 0 then
		return "Rifleman"
	elseif value == 1 then
		return "Medic"
	elseif value == 2 then
		return "Gunner"
	elseif value == 3 then
		return "Marksman"
	elseif value == 4 then
		return "Engineer"
	else
		return "Leader"
	end
end

function rivet_top.rivet_show_Gun(value: number)
	if value == 0 then
		return "Rifle"
	elseif value == 1 then
		return "Carbine"
	elseif value == 2 then
		return "Machinegun"
	else
		return "Marksman"
	end
end

@native function rivet_top.Side_other(self: number)
	if self == 0 then
		return 1
	else
		return 0
	end
end

function rivet_top.Side_ahead(self: number)
	if self == 0 then
		return 1
	else
		return -1
	end
end

function rivet_top.Gun_spec(self: number)
	if self == 0 then
		return {speed = 2600, damage = 38, per_minute = 600, magazine = 30, spares = 6, reload = 2.4, auto = true}
	elseif self == 1 then
		return {speed = 2300, damage = 34, per_minute = 700, magazine = 30, spares = 4, reload = 2.2, auto = true}
	elseif self == 2 then
		return {speed = 2700, damage = 40, per_minute = 750, magazine = 100, spares = 2, reload = 6, auto = true}
	else
		return {speed = 3000, damage = 70, per_minute = 120, magazine = 10, spares = 5, reload = 3, auto = false}
	end
end

function rivet_top.GunSpec_wait(self: {any})
	return 60 / self.per_minute
end

function rivet_top.Role_gun(self: number)
	if self == 0 or self == 5 then
		return 0
	elseif self == 1 or self == 4 then
		return 1
	elseif self == 2 then
		return 2
	else
		return 3
	end
end

function rivet_top.Role_most(self: number)
	if self == 5 or self == 2 or self == 3 then
		return 1
	elseif self == 1 or self == 4 then
		return 2
	else
		return 8
	end
end

function rivet_top.Role_bandages(self: number)
	return if self == 1 then 10 else 2
end

function rivet_top.Role_builds(self: number)
	return self == 5 or self == 4
end

function rivet_top.Role_says(self: number)
	if self == 0 then
		return "A rifle and two bandages."
	elseif self == 1 then
		return "Brings the downed back, and carries ten bandages."
	elseif self == 2 then
		return "A machine gun with a hundred rounds a belt."
	elseif self == 3 then
		return "A rifle that reaches far, ten rounds at a time."
	elseif self == 4 then
		return "Builds, and drops ammunition crates."
	else
		return "Drops the squad's rally, builds forward bases, marks the map."
	end
end

function rivet_top.Zone_scale(self: number)
	if self == 0 then
		return 2.7
	elseif self == 1 then
		return 1
	else
		return 0.7
	end
end

@native function rivet_top.fly_round(at: vector, speed: vector, dt: number)
	local falling: vector = speed - Vector3.new(0, 196.2 * dt, 0)
	return at + falling * dt, falling
end

@native function rivet_top.round_after(at: vector, speed: vector, seconds: number)
	local place: vector = at
	local going: vector = speed
	local left: number = seconds

	while left >= 0.016666666666666666 do
		local next: vector, falling: vector = rivet_top.fly_round(place, going, 0.016666666666666666)
		place = next
		going = falling
		left -= 0.016666666666666666
	end

	return place, going
end

@native function rivet_top.line_box(a: vector, b: vector, frame: CFrame, size: vector)
	local back: CFrame = frame:Inverse()
	local from: vector = back * a
	local to: vector = back * b
	local way: vector = to - from
	local half: vector = size / 2
	local enter: number = 0
	local leave: number = 1

	for _, start_step_edge in {{from.X, way.X, half.X}, {from.Y, way.Y, half.Y}, {from.Z, way.Z, half.Z}} do
		local start_: number = start_step_edge[1]
		local step: number = start_step_edge[2]
		local edge: number = start_step_edge[3]

		if -1e-9 < step and step < 1e-9 then
			if math.abs(start_) > edge then
				return nil
			end

			continue
		end

		local t1: number = (-edge - start_) / step
		local t2: number = (edge - start_) / step
		enter = math.max(enter, math.min(t1, t2))
		leave = math.min(leave, math.max(t1, t2))

		if enter > leave then
			return nil
		end
	end

	return enter
end

@native function rivet_top.body_boxes(root: CFrame, down: boolean)
	if down then
		return {{0, root * CFrame.new(0, -2.2, -2.6), Vector3.new(1.3, 1.3, 1.3)}, {1, root * CFrame.new(0, -2.2, -0.6), Vector3.new(2.2, 1.2, 2.4)}, {2, root * CFrame.new(0, -2.2, 1.8), Vector3.new(2, 1.2, 2.4)}}
	end

	return {{0, root * CFrame.new(0, 1.6, 0), Vector3.new(1.3, 1.3, 1.3)}, {1, root, Vector3.new(2.2, 2.2, 1.4)}, {2, root * CFrame.new(0, -2.1, 0), Vector3.new(2, 2.2, 1.3)}}
end

function rivet_top.wound(gun: number, zone: number)
	return math.round(rivet_top.Gun_spec(gun).damage * rivet_top.Zone_scale(zone))
end

function rivet_top.Point_copy_of(self: {any})
	return {index = self.index, held = self.held, bar = self.bar}
end

@native function rivet_top.start_points()
	local points: {any} = {}

	for i = 1, 5 do
		if i == 1 then
			table.insert(points, {index = i, held = 0, bar = 1})
			rivet_synced(1)
		elseif i == 5 then
			table.insert(points, {index = i, held = 1, bar = -1})
			rivet_synced(1)
		else
			table.insert(points, {index = i, held = nil, bar = 0})
			rivet_synced(1)
		end
	end

	return points
end

@native function rivet_top.may_push(points: {any}, i: number, side: number)
	if (points[i] or rivet_past_end(points, i)).held == side then
		return true
	end

	local before: number = i - rivet_top.Side_ahead(side)

	if before < 1 or before > 5 then
		return true
	end

	return (points[before] or rivet_past_end(points, before)).held == side
end

@native function rivet_top.push_rate(north: number, south: number)
	local lead: number = math.clamp(north - south, -4, 4)
	local base_: number = if lead == 0 then 0 else (1 + (math.abs(lead) - 1) * 0.5) / 60
	return base_ * math.sign(lead)
end

@native function rivet_top.push_point(point: {any}, north: number, south: number, dt: number, north_may: boolean, south_may: boolean)
	local n: number = if north_may then north else 0
	local s: number = if south_may then south else 0
	local before: number? = point.held
	point.bar = math.clamp(point.bar + rivet_top.push_rate(n, s) * dt, -1, 1)
	rivet_synced(1)

	if before == 0 and point.bar <= 0 then
		point.held = nil
		rivet_synced(1)
		return {"Lost", 0}
	end

	if before == 1 and point.bar >= 0 then
		point.held = nil
		rivet_synced(1)
		return {"Lost", 1}
	end

	if before == nil and point.bar >= 1 then
		point.held = 0
		rivet_synced(1)
		return {"Taken", 0}
	end

	if before == nil and point.bar <= -1 then
		point.held = 1
		rivet_synced(1)
		return {"Taken", 1}
	end

	return Change_Same
end

function rivet_top.Outcome_winner(self: {any})
	local _1 = self[1]

	if _1 == "Won" then
		local by = self[2]
		return by
	else
		return nil
	end
end

@native function rivet_top.outcome(points: {any}, north: number, south: number, seconds_left: number)
	if north <= 0 and south <= 0 then
		return Outcome_Draw
	end

	if north <= 0 then
		return {"Won", 1}
	end

	if south <= 0 then
		return {"Won", 0}
	end

	for side: number = 0, 1 do
		local _2 = nil

		for _, p: {any} in points do
			if p.held == side then
				_2 = p
				break
			end
		end

		if _2 == nil then
			return {"Won", rivet_top.Side_other(side)}
		end
	end

	if seconds_left > 0 then
		return Outcome_Going
	end

	return if north > south then {"Won", 0} else if south > north then {"Won", 1} else Outcome_Draw
end

function rivet_top.role_free(taken: {any}, role: number)
	if #taken >= 8 then
		return false
	end

	local _3 = {}
	local _4 = 0

	for _, r: number in taken do
		if r == role then
			_4 += 1
			_3[_4] = r
		end
	end

	return #_3 < rivet_top.Role_most(role)
end

function rivet_top.Deed_xp(self: {any})
	local _5 = self[1]

	if _5 == "Took" then
		return 50
	elseif _5 == "Held" then
		return 1
	elseif _5 == "Hit" then
		return 2
	elseif _5 == "Downed" then
		return 10
	elseif _5 == "Revived" then
		return 15
	elseif _5 == "Bandaged" then
		return 3
	elseif _5 == "Carried" then
		local supply = self[2]
		return supply // 20
	else
		return 5
	end
end

rivet_top.RANKS = {"Private", "Corporal", "Sergeant", "Lieutenant", "Captain", "Major", "Colonel"}

@native function rivet_top.rank_of(xp: number)
	local at: number = 1
	local need: number = 200

	if at < #rivet_top.RANKS and xp >= need then
		local RANKS: {any} = rivet_top.RANKS
		local RANKS_len: number = #RANKS

		while at < RANKS_len and xp >= need do
			at += 1
			need *= 3
		end
	end

	return rivet_top.RANKS[at] or rivet_past_end(rivet_top.RANKS, at)
end

rivet_top.GRASS = Color3.fromRGB(96, 128, 66)
rivet_top.DIRT = Color3.fromRGB(122, 98, 70)
rivet_top.ROAD = Color3.fromRGB(110, 104, 96)
rivet_top.STONE = Color3.fromRGB(150, 146, 138)
rivet_top.PLASTER = Color3.fromRGB(214, 204, 182)
rivet_top.ROOF = Color3.fromRGB(128, 58, 44)
rivet_top.WATER = Color3.fromRGB(58, 98, 128)
rivet_top.BARK = Color3.fromRGB(90, 66, 44)
rivet_top.LEAVES = Color3.fromRGB(58, 92, 48)
rivet_top.SAND = Color3.fromRGB(176, 158, 112)
rivet_top.NEUTRAL = Color3.fromRGB(200, 200, 200)
rivet_top.PANEL = Color3.fromRGB(24, 26, 30)
rivet_top.TEXT = Color3.fromRGB(235, 235, 228)
rivet_top.DIM = Color3.fromRGB(150, 150, 146)
rivet_top.WARN = Color3.fromRGB(230, 90, 70)
rivet_top.GOOD = Color3.fromRGB(120, 210, 120)
rivet_top.SQUAD = Color3.fromRGB(120, 220, 120)
rivet_top.MARK = Color3.fromRGB(255, 210, 80)

function rivet_top.side_color(side: number)
	if side == 0 then
		return Color3.fromRGB(80, 130, 230)
	else
		return Color3.fromRGB(220, 80, 70)
	end
end

function rivet_top.side_brick(side: number)
	if side == 0 then
		return BrickColor.new("Bright blue")
	else
		return BrickColor.new("Bright red")
	end
end

@native function rivet_top.held_color(side: number?)
	return if side ~= nil then rivet_top.side_color(side) else rivet_top.NEUTRAL
end

@native function rivet_top.point_at(i: number)
	if i == 1 then
		return Vector3.new(-260, 0, -700)
	elseif i == 2 then
		return Vector3.new(220, 0, -360)
	elseif i == 3 then
		return Vector3.new(-120, 0, 0)
	elseif i == 4 then
		return Vector3.new(300, 0, 360)
	else
		return Vector3.new(-200, 0, 700)
	end
end

@native function rivet_top.main_at(side: number)
	if side == 0 then
		return Vector3.new(0, 0, -930)
	else
		return Vector3.new(0, 0, 930)
	end
end

function rivet_top.deploy_at(side: number)
	if side == 0 then
		return Vector3.new(-60, 604, 0)
	else
		return Vector3.new(60, 604, 0)
	end
end

function rivet_top.in_main(side: number, at: vector)
	local middle: vector = rivet_top.main_at(side)
	return math.abs(at.X - middle.X) <= 80 and math.abs(at.Z - middle.Z) <= 80
end

function rivet_top.in_river(at: vector)
	return math.abs(at.Z - 180) < 20 and rivet_top.bridge_near(at.X) == nil
end

@native function rivet_top.road_stops()
	local stops: {any} = {rivet_top.main_at(0)}

	for i = 1, 5 do
		table.insert(stops, rivet_top.point_at(i))
	end

	table.insert(stops, rivet_top.main_at(1))
	return stops
end

@native function rivet_top.bridges()
	local stops: {any} = rivet_top.road_stops()
	local crossing: number = 0

	for i = 1, #stops - 1 do
		local a: vector = stops[i]
		local b: vector = stops[i + 1]
		local a_Z: number = a.Z
		local b_Z: number = b.Z

		if (a_Z - 180) * (b_Z - 180) < 0 then
			crossing = math.lerp(a.X, b.X, (180 - a_Z) / (b_Z - a_Z))
		end
	end

	return {crossing - 600, crossing, crossing + 560}
end

function rivet_top.bridge_near(x: number)
	local _6 = rivet_top.bridges()
	local _7 = nil

	for _, b: number in _6 do
		if math.abs(b - x) < 9 then
			_7 = b
			break
		end
	end

	return _7
end

rivet_top.world = Instance.new("Folder")
rivet_top.world.Name = "Map"
rivet_top.world.Parent = workspace

@native function rivet_top.block(name: string, size: vector, frame: CFrame, color: Color3, material)
	local _8 = Instance.new("Part")
	_8.Name = name
	_8.Size = size
	_8.CFrame = frame
	_8.Color = color
	_8.Material = material
	_8.Anchored = true
	_8.TopSurface = Enum.SurfaceType.Smooth
	_8.BottomSurface = Enum.SurfaceType.Smooth
	_8.Parent = rivet_top.world
	return _8
end

function rivet_top.slope(name: string, top: vector, bottom: vector, wide: number, color: Color3)
	local facing: CFrame = CFrame.lookAt((top + bottom) / 2, bottom)
	local _9 = Instance.new("Part")
	_9.Name = name
	_9.Size = Vector3.new(wide, 4, vector.magnitude(bottom - top))
	_9.CFrame = facing * CFrame.new(0, -2, 0)
	_9.Color = color
	_9.Material = Enum.Material.Grass
	_9.Anchored = true
	_9.Parent = rivet_top.world
	return _9
end

@native function rivet_top.ground()
	local tiles: number = math.round(16)

	for i = 1, tiles do
		local x: number = -1024 + (i - 0.5) * 128

		for j = 1, tiles do
			local z0: number = -1024 + (j - 1) * 128
			local z1: number = z0 + 128

			if z0 < 160 and z1 > 200 then
				rivet_top.block("Ground", Vector3.new(128, 4, 160 - z0), CFrame.new(x, -2, (z0 + 160) / 2), rivet_top.GRASS, Enum.Material.Grass)
				rivet_top.block("Ground", Vector3.new(128, 4, z1 - 200), CFrame.new(x, -2, (200 + z1) / 2), rivet_top.GRASS, Enum.Material.Grass)
			else
				rivet_top.block("Ground", Vector3.new(128, 4, 128), CFrame.new(x, -2, (z0 + z1) / 2), rivet_top.GRASS, Enum.Material.Grass)
			end
		end
	end
end

@native function rivet_top.river()
	rivet_top.block("Riverbed", Vector3.new(2048, 2, 20), CFrame.new(0, -6, 180), rivet_top.SAND, Enum.Material.Sand)
	rivet_top.slope("Bank", Vector3.new(0, 0, 160), Vector3.new(0, -5, 170), 2048, rivet_top.DIRT)
	rivet_top.slope("Bank", Vector3.new(0, 0, 200), Vector3.new(0, -5, 190), 2048, rivet_top.DIRT)

	do
		local _10 = Instance.new("Part")
		_10.Name = "Water"
		_10.Size = Vector3.new(2048, 3.5, 40)
		_10.CFrame = CFrame.new(0, -3.25, 180)
		_10.Color = rivet_top.WATER
		_10.Material = Enum.Material.Glass
		_10.Transparency = 0.35
		_10.Anchored = true
		_10.CanCollide = false
		_10.CanQuery = false
		_10.Parent = rivet_top.world
	end

	for _, x: number in rivet_top.bridges() do
		rivet_top.block("Bridge", Vector3.new(16, 1, 52), CFrame.new(x, 0.5, 180), rivet_top.STONE, Enum.Material.Cobblestone)
		rivet_top.block("Rail", Vector3.new(1, 3, 52), CFrame.new(x - 8, 2.5, 180), rivet_top.STONE, Enum.Material.Cobblestone)
		rivet_top.block("Rail", Vector3.new(1, 3, 52), CFrame.new(x + 8, 2.5, 180), rivet_top.STONE, Enum.Material.Cobblestone)
	end
end

function rivet_top.ridge(z: number, from_x: number, to_x: number)
	local long: number = to_x - from_x
	local x: number = (from_x + to_x) / 2
	rivet_top.block("Ridge", Vector3.new(long, 18, 24), CFrame.new(x, 9, z), rivet_top.GRASS, Enum.Material.Grass)
	rivet_top.slope("Ridge", Vector3.new(x, 18, z - 12), Vector3.new(x, 0, z - 12 - 26), long, rivet_top.GRASS)
	rivet_top.slope("Ridge", Vector3.new(x, 18, z + 12), Vector3.new(x, 0, z + 12 + 26), long, rivet_top.GRASS)
end

@native function rivet_top.roads()
	local stops: {any} = rivet_top.road_stops()

	for i = 1, #stops - 1 do
		local a: vector = stops[i] or rivet_past_end(stops, i)
		local b: vector = stops[i + 1] or rivet_past_end(stops, i + 1)
		local long: number = vector.magnitude(b - a)
		local middle: vector = (a + b) / 2

		do
			local _11 = Instance.new("Part")
			_11.Name = "Road"
			_11.Size = Vector3.new(14, 0.2, long)
			_11.CFrame = CFrame.lookAt(middle + Vector3.new(0, 0.1, 0), b + Vector3.new(0, 0.1, 0))
			_11.Color = rivet_top.ROAD
			_11.Material = Enum.Material.Asphalt
			_11.Anchored = true
			_11.CanCollide = false
			_11.Parent = rivet_top.world
		end
	end
end

@native function rivet_top.house(at: vector, door_to: vector, wide: number, rise: number)
	local face: CFrame = CFrame.lookAt(at, Vector3.new(door_to.X, at.Y, door_to.Z))
	local half: number = wide / 2
	local built = Instance.new("Model")
	built.Name = "House"
	local floor = rivet_top.block("Floor", Vector3.new(wide, 1, wide), face * CFrame.new(0, 0.5, 0), rivet_top.DIRT, Enum.Material.WoodPlanks)
	floor.Parent = built
	built.PrimaryPart = floor
	rivet_top.block("Wall", Vector3.new(1, rise, wide), face * CFrame.new(-half, rise / 2, 0), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Wall", Vector3.new(1, rise, wide), face * CFrame.new(half, rise / 2, 0), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	local side: number = (wide - 4.5) / 2
	rivet_top.block("Wall", Vector3.new(side, rise, 1), face * CFrame.new(-(4.5 + side) / 2, rise / 2, -half), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Wall", Vector3.new(side, rise, 1), face * CFrame.new((4.5 + side) / 2, rise / 2, -half), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Wall", Vector3.new(4.5, rise - 7.5, 1), face * CFrame.new(0, (rise + 7.5) / 2, -half), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Wall", Vector3.new(side, rise, 1), face * CFrame.new(-(4.5 + side) / 2, rise / 2, half), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Wall", Vector3.new(side, rise, 1), face * CFrame.new((4.5 + side) / 2, rise / 2, half), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Wall", Vector3.new(4.5, 3.5, 1), face * CFrame.new(0, 1.75, half), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Wall", Vector3.new(4.5, rise - 6.5, 1), face * CFrame.new(0, (rise + 6.5) / 2, half), rivet_top.PLASTER, Enum.Material.Plaster).Parent = built
	rivet_top.block("Roof", Vector3.new(wide + 2, 1, wide + 2), face * CFrame.new(0, rise + 0.5, 0), rivet_top.ROOF, Enum.Material.Slate).Parent = built
	built.Parent = rivet_top.world
	return built
end

@native function rivet_top.town(i: number, dice: Random)
	local middle: vector = rivet_top.point_at(i)
	local model_ = Instance.new("Model")
	model_.Name = `Town{i}`

	do
		do
			for k = 1, 9 do
				local angle: number = (k - 1) / 9 * math.pi * 2 + dice:NextNumber(-0.12, 0.12)
				local far: number = dice:NextNumber(54, 86)
				local at: vector = middle + Vector3.new(math.cos(angle) * far, 0, math.sin(angle) * far)
				rivet_top.house(at, middle, dice:NextInteger(18, 26), dice:NextInteger(10, 14)).Parent = model_
			end
		end

		rivet_top.block("Wall", Vector3.new(10, 3, 2), CFrame.new(middle + Vector3.new(-14, 1.5, 8)), rivet_top.SAND, Enum.Material.Fabric).Parent = model_
		rivet_top.block("Wall", Vector3.new(2, 3, 10), CFrame.new(middle + Vector3.new(12, 1.5, -10)), rivet_top.SAND, Enum.Material.Fabric).Parent = model_
	end

	model_.Parent = rivet_top.world
	return model_
end

@native function rivet_top.clear_for_tree(at: vector)
	for i = 1, 5 do
		if vector.magnitude(at - rivet_top.point_at(i)) < 110 then
			return false
		end
	end

	return math.abs(at.Z - 180) > 40 and not rivet_top.in_main(0, at) and not rivet_top.in_main(1, at)
end

@native function rivet_top.woods(dice: Random)
	local middles: {any} = {Vector3.new(-650, 0, -560), Vector3.new(520, 0, -700), Vector3.new(-500, 0, -150), Vector3.new(560, 0, 60), Vector3.new(-620, 0, 420), Vector3.new(420, 0, 680), Vector3.new(60, 0, -60)}

	for _, middle: vector in middles do
		for _ = 1, 55 do
			local at: vector = middle + Vector3.new(dice:NextNumber(-110, 110), 0, dice:NextNumber(-110, 110))

			if not rivet_top.clear_for_tree(at) then
				continue
			end

			local tall: number = dice:NextNumber(12, 20)
			rivet_top.block("Trunk", Vector3.new(1.6, tall, 1.6), CFrame.new(at + Vector3.new(0, tall / 2, 0)), rivet_top.BARK, Enum.Material.Wood)

			do
				local _12 = Instance.new("Part")
				_12.Name = "Leaves"
				_12.Shape = Enum.PartType.Ball
				_12.Size = Vector3.new(1, 1, 1) * dice:NextNumber(9, 14)
				_12.CFrame = CFrame.new(at + Vector3.new(0, tall + 2, 0))
				_12.Color = rivet_top.LEAVES
				_12.Material = Enum.Material.Grass
				_12.Anchored = true
				_12.CastShadow = true
				_12.Parent = rivet_top.world
			end
		end
	end
end

@native function rivet_top.base(side: number)
	local middle: vector = rivet_top.main_at(side)
	local color: Color3 = rivet_top.side_color(side)
	rivet_top.block("Pad", Vector3.new(160, 0.4, 160), CFrame.new(middle + Vector3.new(0, 0.2, 0)), rivet_top.STONE, Enum.Material.Concrete)
	local field__: number = if side == 0 then 80 else -80
	local back: number = -field__

	for _, dx_dz_wide_deep in {{0, back, 160, 1}, {-80, 0, 1, 160}, {80, 0, 1, 160}, {-47.5, field__, 65, 1}, {47.5, field__, 65, 1}} do
		local dx: number = dx_dz_wide_deep[1]
		local dz: number = dx_dz_wide_deep[2]
		local wide: number = dx_dz_wide_deep[3]
		local deep: number = dx_dz_wide_deep[4]
		rivet_top.block("Fence", Vector3.new(wide, 4, deep), CFrame.new(middle + Vector3.new(dx, 2, dz)), color, Enum.Material.Metal)
	end

	rivet_top.block("Flag", Vector3.new(1, 30, 1), CFrame.new(middle + Vector3.new(0, 15, 0)), color, Enum.Material.Metal)
end

@native function rivet_top.deploy_room(side: number)
	local at: vector = rivet_top.deploy_at(side)
	local color: Color3 = rivet_top.side_color(side)
	rivet_top.block("Deploy", Vector3.new(50, 1, 50), CFrame.new(at - Vector3.new(0, 4.5, 0)), color, Enum.Material.Metal)

	for _, dx_dz_wide_deep_ in {{0, -25, 50, 1}, {0, 25, 50, 1}, {-25, 0, 1, 50}, {25, 0, 1, 50}} do
		local dx: number = dx_dz_wide_deep_[1]
		local dz: number = dx_dz_wide_deep_[2]
		local wide: number = dx_dz_wide_deep_[3]
		local deep: number = dx_dz_wide_deep_[4]
		rivet_top.block("Deploy", Vector3.new(wide, 12, deep), CFrame.new(at + Vector3.new(dx, 2, dz)), color, Enum.Material.Glass)
	end
end

@native function rivet_top.build_map()
	local dice: Random = Random.new(1944)
	rivet_top.ground()
	rivet_top.river()
	rivet_top.ridge(-520, -900, -80)
	rivet_top.ridge(-520, 320, 900)
	rivet_top.ridge(540, -820, 20)
	rivet_top.ridge(540, 380, 1000)
	rivet_top.roads()

	for i = 1, 5 do
		rivet_top.town(i, dice)
		local at: vector = rivet_top.point_at(i)
		local _13 = Instance.new("Part")
		_13.Name = `Flag{i}`
		_13.Size = Vector3.new(1, 24, 1)
		_13.CFrame = CFrame.new(at + Vector3.new(0, 12, 0))
		_13.Color = rivet_top.NEUTRAL
		_13.Material = Enum.Material.Neon
		_13.Anchored = true
		_13.Parent = rivet_top.world
		rivet_tag(_13, "Flag", "index", i)
	end

	rivet_top.woods(dice)
	rivet_top.base(0)
	rivet_top.base(1)
	rivet_top.deploy_room(0)
	rivet_top.deploy_room(1)
end

function rivet_top.map_rays()
	local rays: RaycastParams = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Include
	rays.FilterDescendantsInstances = {rivet_top.world}
	return rays
end

function rivet_top.ground_under(at: vector, rays: RaycastParams)
	local hit: RaycastResult = workspace:Raycast(at + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), rays)

	if hit == nil then
		return nil
	end

	return hit.Position
end

rivet_top.cells = {}

@native function rivet_top.cell_of(x: number, z: number)
	local _14 = x // 128 + 32
	if _14 * 0 ~= 0 then rivet_whole("math.floor") end
	local cx: number = math.clamp(_14, 0, 63)
	local _15 = z // 128 + 32
	if _15 * 0 ~= 0 then rivet_whole("math.floor") end
	local cz: number = math.clamp(_15, 0, 63)
	return cx * 64 + cz
end

@native function rivet_top.track_bodies()
	table.clear(rivet_top.cells)
	local now: number = workspace:GetServerTimeNow()

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		if soldier.life == 0 then
			continue
		end

		local root
		local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it ~= nil then
			root = rivet_child_sure(it, "HumanoidRootPart")
		else
			root = nil
		end

		if root == nil then
			continue
		end

		local frame: CFrame = root.CFrame
		soldier.at = frame.Position
		rivet_show(rivet_shows[23])
		rivet_top.remember(soldier, {at = now, frame = frame, down = soldier.life == 2})
		local soldier_at: vector = soldier.at
		local key: number = rivet_top.cell_of(soldier_at.X, soldier_at.Z)
		local list: {any}? = rivet_top.cells[key]

		if list ~= nil then
			table.insert(list, player)
		else
			rivet_top.cells[key] = {player}
		end
	end
end

@native function rivet_top.bodies_near(at: vector, reach: number)
	local found: {any} = {}
	local at_X: number = at.X
	local at_Z: number = at.Z
	local low: number = rivet_top.cell_of(at_X - reach, at_Z - reach)
	local high: number = rivet_top.cell_of(at_X + reach, at_Z + reach)

	for cx = low // 64, high // 64 do
		for cz = low % 64, high % 64 do
			local list: {any} = rivet_top.cells[cx * 64 + cz]

			if list == nil then
				continue
			end

			for _, player in list do
				local soldier: {any} = Soldier.of[player]

				if soldier == nil then
					continue
				end

				local gap: vector = soldier.at - at
				local gap_X: number = gap.X
				local gap_Z: number = gap.Z

				if gap_X * gap_X + gap_Z * gap_Z <= reach * reach then
					table.insert(found, player)
				end
			end
		end
	end

	return found
end

@native function rivet_top.watchers(at: vector, reach: number)
	return rivet_top.bodies_near(at, reach)
end

@native function rivet_top.remember(soldier: {any}, seen: {any})
	local soldier_seen: {any} = soldier.seen

	if #soldier_seen < 30 then
		table.insert(soldier_seen, seen)
	else
		local _16 = soldier.seen_next
		if soldier_seen[_16] == nil then rivet_past_end(soldier_seen, _16) end
		soldier_seen[_16] = seen
	end

	soldier.seen_next = soldier.seen_next % 30 + 1
end

@native function rivet_top.seen_at(soldier: {any}, when: number)
	local before: {any}? = nil
	local after: {any}? = nil

	for _, seen: {any} in soldier.seen do
		local seen_at_: number = seen.at

		if seen_at_ <= when then
			local b: {any}? = before

			if b ~= nil then
				if b.at < seen_at_ then
					before = seen
				end
			else
				before = seen
			end
		else
			local a: {any}? = after

			if a ~= nil then
				if seen_at_ < a.at then
					after = seen
				end
			else
				after = seen
			end
		end
	end

	local a: {any} = before

	if a == nil then
		return after
	end

	local b: {any} = after

	if b == nil then
		return a
	end

	local a_at: number = a.at
	local t: number = (when - a_at) / (b.at - a_at)
	local near: {any} = if t < 0.5 then a else b
	local from: vector = a.frame.Position
	local to: vector = b.frame.Position
	local at: vector = Vector3.new(math.lerp(from.X, to.X, t), math.lerp(from.Y, to.Y, t), math.lerp(from.Z, to.Z, t))
	return {at = when, frame = near.frame.Rotation + at, down = near.down}
end

function rivet_top.Record_rank(self: {any})
	return rivet_top.rank_of(self.xp)
end

Record.loaded:Connect(rivet_thread("`on` at ranks.rivet:4", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _17 = Instance.new("Folder")
		_17.Name = "leaderstats"
		_17.Parent = rivet_player
		rivet_board = _17
	end

	do
		local _18 = Instance.new("StringValue")
		_18.Name = "Rank"

		local function _19()
			_18.Value = rivet_top.Record_rank(rivet_it)
		end

		rivet_follow(_18, _19, rivet_shows[21])
		_18.Parent = rivet_board
	end
end, true))

Score.added:Connect(rivet_thread("`on` at ranks.rivet:21", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _20 = Instance.new("Folder")
		_20.Name = "leaderstats"
		_20.Parent = rivet_player
		rivet_board = _20
	end

	do
		local _21 = Instance.new("IntValue")
		_21.Name = "Score"

		local function _22()
			_21.Value = rivet_it.xp
		end

		rivet_follow(_21, _22, rivet_shows[22])
		_21.Parent = rivet_board
	end
end, true))

@native function rivet_top.credit(player, deed: {any})
	local record: {any} = Record.saves[player]

	if record == nil then
		return
	end

	local earned: number = rivet_top.Deed_xp(deed)
	record.xp += earned
	rivet_show(rivet_shows[21])
	local score: {any}? = Score.of[player]

	if score ~= nil then
		score.xp += earned
		rivet_show(rivet_shows[22])
	end

	local _23 = deed[1]

	if _23 == "Took" then
		record.taken += 1
	elseif _23 == "Downed" then
		record.downed += 1
	elseif _23 == "Revived" then
		record.revived += 1
	elseif _23 == "Carried" then
		local supply = deed[2]
		record.carried += supply
	elseif _23 == "Built" then
		record.built += 1
	else
	end
end

rivet_top.trucks = {}

@native function rivet_top.drive(frame: CFrame, speed: number, input: Vector2, dt: number)
	local going: number = speed
	local throttle: number = input.Y

	if throttle > 0.05 then
		going += if going < 0 then 45 * dt else 22 * throttle * dt
	elseif throttle < -0.05 then
		going -= if going > 0 then 45 * dt else 22 * -throttle * dt
	else
		going = going - math.sign(going) * math.min(math.abs(going), 8 * dt)
	end

	going = math.clamp(going, -15, 60)
	local turn: number = -input.X * 0.9 * math.clamp(going / 20, -1, 1) * dt
	local turned: CFrame = frame * CFrame.Angles(0, turn, 0)
	return turned + turned.LookVector * going * dt, going
end

@native function rivet_top.settle(from: CFrame, to: CFrame, speed: number, rays: RaycastParams)
	local from_Position: vector = from.Position
	local ahead: vector = to.Position - from_Position
	local ahead_Magnitude: number = vector.magnitude(ahead)

	if ahead_Magnitude > 0 then
		local low: vector = from_Position + Vector3.new(0, 2, 0)
		local wall: RaycastResult? = workspace:Raycast(low, vector.normalize(ahead) * (ahead_Magnitude + 6), rays)

		if ((if wall ~= nil then wall.Normal.Y else nil) or 1) < 0.6 or rivet_top.in_river(to.Position) or math.abs(to.X) > 1000 or math.abs(to.Z) > 1000 then
			return from, 0
		end
	end

	local ground_: vector = rivet_top.ground_under(to.Position, rays)

	if ground_ == nil then
		return from, 0
	end

	return to.Rotation + Vector3.new(to.X, ground_.Y + 3, to.Z), speed
end

@native function rivet_top.truck_of(id: number)
	local _24 = rivet_top.trucks
	local _25 = nil

	for _, t: {any} in _24 do
		if t.id == id then
			_25 = t
			break
		end
	end

	return _25
end

function rivet_top.truck_near(side: number, at: vector)
	local _26 = rivet_top.trucks
	local _27 = nil

	for _, t: {any} in _26 do
		if t.side == side and vector.magnitude(t.frame.Position - at) <= 40 then
			_27 = t
			break
		end
	end

	return _27
end

function rivet_top.take_supply(truck: {any}, supply: number)
	local truck_supply: number = truck.supply

	if truck_supply < supply then
		return false
	end

	truck.supply = truck_supply - supply
	return true
end

rivet_top.rays = rivet_top.map_rays()
rivet_top.behind = 0
rivet_top.send_turn = 0

@native function rivet_top.park_trucks()
	table.clear(rivet_top.trucks)
	local id: number = 0

	for side: number = 0, 1 do
		local base_: vector = rivet_top.main_at(side)
		local facing: number = if side == 0 then math.pi else 0

		for k = 1, 3 do
			id += 1
			local home: CFrame = CFrame.new(base_ + Vector3.new((k - 2) * 14, 3, 0)) * CFrame.Angles(0, facing, 0)
			table.insert(rivet_top.trucks, {id = id, side = side, frame = home, home = home, speed = 0, supply = 0, driver = nil, riders = {}, drive = Vector2.new(0, 0)})
		end
	end
end

@native function rivet_top.step_trucks(dt: number)
	rivet_top.behind += dt

	while rivet_top.behind >= 0.016666666666666666 do
		rivet_top.behind -= 0.016666666666666666

		for _, truck: {any} in rivet_top.trucks do
			local input: Vector2 = if truck.driver ~= nil then truck.drive else Vector2.new(0, 0)
			local truck_speed: number = truck.speed

			if truck_speed == 0 and input.Magnitude < 0.05 then
				continue
			end

			local truck_frame: CFrame = truck.frame
			local moved: CFrame, speed: number = rivet_top.drive(truck_frame, truck_speed, input, 0.016666666666666666)
			local frame: CFrame, kept: number = rivet_top.settle(truck_frame, moved, speed, rivet_top.rays)
			truck.frame = frame
			truck.speed = kept
		end
	end
end

@native function rivet_top.view(truck: {any})
	return {id = truck.id, side = truck.side, frame = truck.frame, speed = truck.speed, supply = truck.supply, driver = truck.driver, riders = truck.riders}
end

@native function rivet_top.send_trucks()
	rivet_top.send_turn += 1
	local near: {any} = {}

	for _, truck: {any} in rivet_top.trucks do
		local shown: {any} = rivet_top.view(truck)

		for _, player in rivet_top.watchers(truck.frame.Position, 900) do
			local key: number = player.UserId
			local list: {any}? = near[key]

			if list ~= nil then
				table.insert(list, shown)
			else
				near[key] = {shown}
			end
		end
	end

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		local list: {any} = near[player.UserId] or {}
		local soldier_truck: number = soldier.truck
		local _28 = soldier_truck ~= 0

		if _28 then
			local _29 = list
			local _30 = nil

			for _, t: {any} in _29 do
				if t.id == soldier_truck then
					_30 = t
					break
				end
			end

			_28 = _30 == nil
		end

		if _28 then
			local own: {any}? = rivet_top.truck_of(soldier_truck)

			if own ~= nil then
				table.insert(list, rivet_top.view(own))
			end
		end

		local _31 = rivet_top.send_turn % 20 == 0

		if not _31 then
			local _32 = list
			local _33 = nil

			for _, t: {any} in _32 do
				if t.speed ~= 0 or t.driver ~= nil then
					_33 = t
					break
				end
			end

			_31 = _33 ~= nil
		end

		if _31 then
			remote_show_trucks_latest(player, rivet_pack.show_trucks(list))
		end
	end
end

function rivet_top.ride(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.life ~= 1 then
		return
	end

	local truck: {any}? = rivet_top.truck_of(soldier.truck)

	if truck ~= nil then
		rivet_top.get_out(player, truck)
		return
	end

	local _34 = rivet_top.trucks
	local _35 = nil

	for _, t: {any} in _34 do
		if t.side == soldier.side and vector.magnitude(t.frame.Position - soldier.at) <= 10 and #t.riders + 1 < 4 + (if t.driver == nil then 1 else 0) then
			_35 = t
			break
		end
	end

	local truck: {any} = _35

	if truck == nil then
		return
	end

	if truck.driver == nil then
		truck.driver = player
		truck.drive = Vector2.new(0, 0)
	else
		table.insert(truck.riders, player)
	end

	soldier.truck = truck.id
	rivet_dirty(Soldier, soldier)
end

@native function rivet_top.get_out(player, truck: {any})
	if truck.driver == player then
		truck.driver = nil
		truck.drive = Vector2.new(0, 0)
	end

	do
		local _36 = truck.riders
		local _37 = 0

		for _38 = 1, #_36 do
			local r = _36[_38]

			if r ~= player then
				_37 += 1
				_36[_37] = r
			end
		end

		for _38 = #_36, _37 + 1, -1 do
			_36[_38] = nil
		end
	end

	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	soldier.truck = 0
	rivet_dirty(Soldier, soldier)
	local truck_frame_: CFrame = truck.frame
	local side: vector = truck_frame_.RightVector * -6
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body ~= nil then
		body:PivotTo(CFrame.new(truck_frame_.Position + side + Vector3.new(0, 1, 0)))
	end
end

@native function rivet_top.leave_trucks(player)
	for _, truck: {any} in rivet_top.trucks do
		if truck.driver == player or table.find(truck.riders, player) ~= nil then
			rivet_top.get_out(player, truck)
		end
	end
end

local function steer(player, drive_: Vector2)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local truck: {any} = rivet_top.truck_of(soldier.truck)

	if truck == nil then
		return
	end

	if truck.driver == player then
		truck.drive = Vector2.new(math.clamp(drive_.X, -1, 1), math.clamp(drive_.Y, -1, 1))
	end
end

remote_steer.OnServerEvent:Connect(rivet_thread("remote `steer`", function(player, drive_)
	if not remote_steer_limit(player) then
		return
	end

	if not (typeof(drive_) == "Vector2" and (drive_.X + drive_.Y) * 0 == 0) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, drive_
	steer(player, drive_)
end, true, nil, 1))

rivet_said[1] = {"steer", false, "v"}

function rivet_top.load_or_unload(player, soldier: {any})
	local _39 = rivet_top.trucks
	local _40 = nil

	for _, t: {any} in _39 do
		if t.side == soldier.side and vector.magnitude(t.frame.Position - soldier.at) <= 11 then
			_40 = t
			break
		end
	end

	local truck: {any} = _40

	if truck == nil then
		return false
	end

	if rivet_top.in_main(soldier.side, truck.frame.Position) then
		if truck.supply >= 1000 then
			return false
		end

		truck.supply = 1000
		remote_tell:FireClient(player, `Loaded {rivet_rich(`{1000}`)} supply.`)
		return true
	end

	local radio = rivet_top.radio_near(soldier.side, truck.frame.Position, 40)

	if radio == nil then
		return false
	end

	local truck_supply_: number = truck.supply

	if truck_supply_ == 0 then
		return false
	end

	local given: number = rivet_top.fill_radio(radio, truck_supply_)
	truck.supply -= given
	rivet_top.credit(player, {"Carried", given})
	remote_tell:FireClient(player, `Unloaded {rivet_rich(`{given}`)} supply.`)
	return true
end

function rivet_top.Kind_cost(self: number)
	if self == 0 then
		return 50
	elseif self == 1 then
		return 100
	else
		return 100
	end
end

@native function rivet_top.Kind_work(self: number)
	if self == 0 then
		return 4
	elseif self == 1 then
		return 8
	else
		return 3
	end
end

function rivet_top.Kind_size(self: number)
	if self == 0 then
		return Vector3.new(8, 3, 2)
	elseif self == 1 then
		return Vector3.new(12, 8, 1.5)
	else
		return Vector3.new(3, 2, 2)
	end
end

@native function rivet_top.radios_of(side: number)
	local found: {any} = {}

	for _, radio in rivet_tagged("Radio", "Part") do
		if rivet_Radio_side(radio) == side then
			table.insert(found, radio)
		end
	end

	return found
end

function rivet_top.radio_by_id(side: number, id: number)
	local _41 = rivet_top.radios_of(side)

	local function _42(r)
		local _43 = r:GetAttribute("Id")
		if not (type(_43) == "number" and _43 % 1 == 0) then _43 = nil end
		return _43 == id
	end

	local _44 = _42
	local _45 = nil

	for _, _46 in _41 do
		if _44(_46) then
			_45 = _46
			break
		end
	end

	return _45
end

rivet_top.next_radio = 0

function rivet_top.radio_refused(side: number, at: vector, radios: {any})
	if vector.magnitude(at - rivet_top.main_at(side)) < 300 then
		return "Too near the main base."
	end

	local _47 = nil

	for _, r: vector in radios do
		if vector.magnitude(r - at) < 200 then
			_47 = r
			break
		end
	end

	if _47 ~= nil then
		return "Too near another base."
	end

	return nil
end

local function build_radio(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.role ~= 5 or soldier.life ~= 1 or soldier.truck ~= 0 then
		return
	end

	remote_tell:FireClient(player, rivet_rich(rivet_top.raise_radio(soldier)))
end

remote_build_radio.OnServerEvent:Connect(rivet_thread("remote `build_radio`", function(player)
	if not remote_build_radio_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	build_radio(player)
end, true, nil, 2))

rivet_said[2] = {"build_radio", false}

function rivet_top.raise_radio(soldier: {any})
	local soldier_side: number = soldier.side
	local soldier_at_: vector = soldier.at
	local _48 = rivet_top.radios_of(soldier_side)
	local _49 = table.create(#_48)

	for _50, r in _48 do
		_49[_50] = r.Position
	end

	local why: string? = rivet_top.radio_refused(soldier_side, soldier_at_, _49)

	if why ~= nil then
		return why
	end

	local truck: {any} = rivet_top.truck_near(soldier_side, soldier_at_)

	if truck == nil then
		return "A truck with supply must be near."
	end

	if not rivet_top.take_supply(truck, 300) then
		return `The truck needs {300} supply.`
	end

	rivet_top.next_radio += 1
	local _51 = Instance.new("Part")
	_51.Name = "Radio"
	_51.Size = Vector3.new(2, 3, 1.5)

	local function _52()
		_51.CFrame = CFrame.new(soldier.at - Vector3.new(0, 1.5, 0))
	end

	rivet_follow(_51, _52, rivet_shows[23])

	local function _53()
		_51.Color = rivet_top.side_color(soldier.side)
	end

	rivet_follow(_51, _53, rivet_shows[37])
	_51.Material = Enum.Material.Metal
	_51.Anchored = true
	_51.Parent = workspace
	local radio = rivet_tag(_51, "Radio", "side", rivet_names_Side[soldier.side + 1])
	radio:SetAttribute("Id", rivet_top.next_radio)
	return "Base built. Unload a truck here to fill it."
end

function rivet_top.fill_radio(radio, supply: number)
	local radio_supply: number = rivet_Radio_supply(radio)
	local room: number = 3000 - radio_supply
	local taken: number = math.min(room, supply)
	radio:SetAttribute("supply", radio_supply + taken)
	return taken
end

function rivet_top.radio_near(side: number, at: vector, reach: number)
	local _54 = rivet_top.radios_of(side)
	local _55 = nil

	for _, r in _54 do
		if vector.magnitude(r.Position - at) <= reach then
			_55 = r
			break
		end
	end

	return _55
end

local function place_piece(player, rivet_b)
	if not remote_place_piece_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 21 then
		return
	end

	local rivet_at = 0
	local kind = buffer.readu8(rivet_b, rivet_at)

	if kind > 2 then
		return
	end

	local at = vector.create(buffer.readf32(rivet_b, rivet_at + 1), buffer.readf32(rivet_b, rivet_at + 5), buffer.readf32(rivet_b, rivet_at + 9))

	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end

	local turn = buffer.readf64(rivet_b, rivet_at + 13)

	if turn * 0 ~= 0 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, rivet_b
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if not rivet_top.Role_builds(soldier.role) or soldier.life ~= 1 or vector.magnitude(at - soldier.at) > 16 then
		return
	end

	local why: string? = rivet_top.lay_piece(soldier, kind, at, turn)

	if why ~= nil then
		remote_tell:FireClient(player, rivet_rich(why))
	end
end

remote_place_piece.OnServerEvent:Connect(rivet_thread("remote `place_piece`", place_piece, true, nil, 3))
rivet_said[3] = {"place_piece", rivet_unpack.place_piece, {"Sandbags", "Wall", "Ammo"}, "v", "v"}

function rivet_top.lay_piece(soldier: {any}, kind: number, at: vector, turn: number)
	local radio = rivet_top.radio_near(soldier.side, at, 70)

	if radio == nil then
		return "Build near a forward base."
	end

	local radio_supply_: number = rivet_Radio_supply(radio)

	if radio_supply_ < rivet_top.Kind_cost(kind) then
		return `The base needs {rivet_top.Kind_cost(kind)} supply.`
	end

	radio:SetAttribute("supply", radio_supply_ - rivet_top.Kind_cost(kind))
	local size: vector = rivet_top.Kind_size(kind)
	local _56 = Instance.new("Part")
	_56.Name = rivet_top.rivet_show_Kind(kind)
	_56.Size = size
	_56.CFrame = CFrame.new(Vector3.new(at.X, size.Y / 2, at.Z)) * CFrame.Angles(0, turn, 0)
	_56.Color = if kind == 1 then rivet_top.STONE else rivet_top.SAND
	_56.Material = if kind == 1 then Enum.Material.Concrete else Enum.Material.Fabric
	_56.Transparency = 0.6
	_56.CanCollide = false
	_56.Anchored = true
	_56.Parent = workspace
	rivet_tag(_56, "Piece", "side", rivet_names_Side[soldier.side + 1], "kind", rivet_names_Kind[kind + 1])
	return nil
end

@native function rivet_top.piece_near(soldier: {any})
	local soldier_side_: number = soldier.side
	local soldier_at__: vector = soldier.at

	for _, piece in rivet_tagged("Piece", "Part") do
		if rivet_Piece_side(piece) == soldier_side_ and rivet_Piece_done(piece) < rivet_top.Kind_work(rivet_Piece_kind(piece)) and vector.magnitude(piece.Position - soldier_at__) <= 5 + piece.Size.X / 2 then
			return piece
		end
	end

	return nil
end

@native function rivet_top.dig(player, soldier: {any})
	local piece = rivet_top.piece_near(soldier)

	if piece == nil then
		return false
	end

	piece:SetAttribute("done", rivet_Piece_done(piece) + 1)

	if rivet_Piece_done(piece) < rivet_top.Kind_work(rivet_Piece_kind(piece)) then
		return true
	end

	rivet_top.credit(player, Deed_Built)

	if rivet_Piece_kind(piece) == 2 then
		rivet_tag(piece, "Crate", "side", rivet_names_Side[rivet_Piece_side(piece) + 1], "uses", 10)
	end

	piece.Transparency = 0
	piece.CanCollide = true
	return false
end

local function drop_crate(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local now: number = workspace:GetServerTimeNow()

	if soldier.role ~= 4 or soldier.life ~= 1 or now < soldier.crate_ready then
		return
	end

	soldier.crate_ready = now + 120
	local _57 = Instance.new("Part")
	_57.Name = "Crate"
	_57.Size = Vector3.new(3, 2, 2)

	local function _58()
		_57.CFrame = CFrame.new(soldier.at - Vector3.new(0, 2, 0))
	end

	rivet_follow(_57, _58, rivet_shows[23])
	_57.Color = rivet_top.SAND
	_57.Material = Enum.Material.WoodPlanks
	_57.Anchored = true
	_57.Parent = workspace
	rivet_tag(_57, "Crate", "side", rivet_names_Side[soldier.side + 1])
end

remote_drop_crate.OnServerEvent:Connect(rivet_thread("remote `drop_crate`", function(player)
	if not remote_drop_crate_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 4
	drop_crate(player)
end, true, nil, 4))

rivet_said[4] = {"drop_crate", false}

@native function rivet_top.resupply(player, soldier: {any})
	local soldier_role: number = soldier.role
	local spec: {any} = rivet_top.Gun_spec(rivet_top.Role_gun(soldier_role))

	if soldier.magazines >= spec.spares and soldier.bandages >= rivet_top.Role_bandages(soldier_role) then
		return false
	end

	if rivet_top.in_main(soldier.side, soldier.at) then
		rivet_top.equip_spares(soldier)
		return true
	end

	for _, crate in rivet_tagged("Crate", "Part") do
		if rivet_Crate_side(crate) == soldier.side and rivet_Crate_uses(crate) > 0 and vector.magnitude(crate.Position - soldier.at) <= 7 then
			crate:SetAttribute("uses", rivet_Crate_uses(crate) - 1)
			rivet_top.equip_spares(soldier)

			if rivet_Crate_uses(crate) == 0 then
				crate:Destroy()
			end

			return true
		end
	end

	local radio = rivet_top.radio_near(soldier.side, soldier.at, 9)

	if radio ~= nil then
		local radio_supply__: number = rivet_Radio_supply(radio)

		if radio_supply__ >= 10 then
			radio:SetAttribute("supply", radio_supply__ - 10)
			rivet_top.equip_spares(soldier)
			return true
		end

		remote_tell:FireClient(player, "The base has no supply.")
	end

	return false
end

@native function rivet_top.equip_spares(soldier: {any})
	soldier.magazines = rivet_top.Gun_spec(rivet_top.Role_gun(soldier.role)).spares
	rivet_dirty(Soldier, soldier)
	soldier.bandages = rivet_top.Role_bandages(soldier.role)
	rivet_dirty(Soldier, soldier)
end

@native function rivet_top.overrun_radios()
	for _, radio in rivet_tagged("Radio", "Part") do
		local near: {any} = rivet_top.bodies_near(radio.Position, 25)

		local function _59(p)
			local _61
			local it_____: {any}? = Soldier.of[p]

			if it_____ ~= nil then
				_61 = it_____.side
			else
				_61 = nil
			end

			local _60 = _61 == rivet_top.Side_other(rivet_Radio_side(radio))

			if _60 then
				local _62
				local it______: {any}? = Soldier.of[p]

				if it______ ~= nil then
					_62 = it______.life
				else
					_62 = nil
				end

				_60 = _62 == 1
			end

			return _60
		end

		local _63 = _59
		local _64 = {}
		local _65 = 0

		for _, _66 in near do
			if _63(_66) then
				_65 += 1
				_64[_65] = _66
			end
		end

		local enemies: {any} = _64

		local function _67(p)
			local _69
			local it_______: {any}? = Soldier.of[p]

			if it_______ ~= nil then
				_69 = it_______.side
			else
				_69 = nil
			end

			local _68 = _69 == rivet_Radio_side(radio)

			if _68 then
				local _70
				local it________: {any}? = Soldier.of[p]

				if it________ ~= nil then
					_70 = it________.life
				else
					_70 = nil
				end

				_68 = _70 == 1
			end

			return _68
		end

		local _71 = _67
		local _72 = {}
		local _73 = 0

		for _, _74 in near do
			if _71(_74) then
				_73 += 1
				_72[_73] = _74
			end
		end

		local friends: {any} = _72

		if #enemies > 0 and #friends == 0 then
			radio:SetAttribute("threat", rivet_Radio_threat(radio) + 1)

			if rivet_Radio_threat(radio) >= 10 then
				for _, player in enemies do
					rivet_top.credit(player, Deed_Took)
				end

				radio:Destroy()
			end
		else
			radio:SetAttribute("threat", 0)
		end
	end
end

@native function rivet_top.clear_bases()
	for _, radio in rivet_tagged("Radio", "Part") do
		radio:Destroy()
	end

	for _, piece in rivet_tagged("Piece", "Part") do
		piece:Destroy()
	end

	for _, crate in rivet_tagged("Crate", "Part") do
		crate:Destroy()
	end
end

rivet_top.squads = {}
rivet_top.next_squad = 0

@native function rivet_top.squad_of(player)
	local id: number
	local it_________: {any}? = Soldier.of[player]

	if it_________ ~= nil then
		id = it_________.squad
	else
		id = nil
	end

	if id == nil then
		return nil
	end

	local _75 = rivet_top.squads
	local _76 = nil

	for _, s: {any} in _75 do
		if s.id == id then
			_76 = s
			break
		end
	end

	return _76
end

@native function rivet_top.roles_in(squad: {any}, except)
	local roles: {any} = {}

	for _, member in squad.members do
		if member ~= except then
			local _77 = roles
			local _79
			local it__________: {any}? = Soldier.of[member]

			if it__________ ~= nil then
				_79 = it__________.role
			else
				_79 = nil
			end

			local _78 = _79

			if _78 == nil then
				continue
			end

			table.insert(_77, _78)
		end
	end

	return roles
end

@native function rivet_top.views(side: number)
	local _80 = rivet_top.squads
	local _81 = {}
	local _82 = 0

	for _, s: {any} in _80 do
		if s.side == side then
			_82 += 1
			_81[_82] = s
		end
	end

	local _83 = _81

	local function _84(s: {any})
		local _85 = s.id
		local _86 = s.name
		local _87 = s.leader.DisplayName
		local _88 = s.members
		local _89 = table.create(#_88)

		for _90, m in _88 do
			_89[_90] = m.DisplayName
		end

		return {id = _85, name = _86, leader = _87, members = _89, roles = rivet_top.roles_in(s, nil)}
	end

	local _91 = _84
	local _92 = table.create(#_83)

	for _93, _94 in _83 do
		_92[_93] = _91(_94)
	end

	return _92
end

rivet_top.squads_changed = {}

function rivet_top.send_squads(side: number)
	if not (table.find(rivet_top.squads_changed, side) ~= nil) then
		table.insert(rivet_top.squads_changed, side)
	end
end

@native function rivet_top.flush_squads()
	for side: number = 0, 1 do
		local soldiers: {any} = rivet_top.army(side)
		local all: boolean = table.find(rivet_top.squads_changed, side) ~= nil
		local list: {any} = rivet_top.views(side)

		for _, player in soldiers do
			local soldier: {any} = Soldier.of[player]

			if soldier == nil then
				continue
			end

			if all or soldier.squads_for ~= side then
				remote_show_squads:FireClient(player, rivet_pack.show_squads(list))
				soldier.squads_for = side
			end
		end
	end

	table.clear(rivet_top.squads_changed)
end

@native function rivet_top.rally_of(squad: {any})
	local squad_id_: number = squad.id

	for _, rally in rivet_tagged("Rally", "Part") do
		if rivet_Rally_squad(rally) == squad_id_ then
			return rally
		end
	end

	return nil
end

@native function rivet_top.disband(squad: {any})
	local it___________ = rivet_top.rally_of(squad)

	if it___________ ~= nil then
		it___________:Destroy()
	end

	do
		local _95 = rivet_top.squads
		local _96 = 0

		for _97 = 1, #_95 do
			local s = _95[_97]

			if s.id ~= squad.id then
				_96 += 1
				_95[_96] = s
			end
		end

		for _97 = #_95, _96 + 1, -1 do
			_95[_97] = nil
		end
	end
end

@native function rivet_top.leave_squad(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local squad: {any} = rivet_top.squad_of(player)

	if squad == nil then
		return
	end

	soldier.squad = 0
	rivet_dirty(Soldier, soldier)
	local soldier_role_: number = soldier.role

	if soldier_role_ == 5 or soldier_role_ ~= 0 and not rivet_top.role_free(rivet_top.roles_in(squad, player), soldier_role_) then
		soldier.role = 0
		rivet_dirty(Soldier, soldier)
	end

	local squad_members: {any} = squad.members

	do
		local _98 = 0

		for _99 = 1, #squad_members do
			local m = squad_members[_99]

			if m ~= player then
				_98 += 1
				squad_members[_98] = m
			end
		end

		for _99 = #squad_members, _98 + 1, -1 do
			squad_members[_99] = nil
		end
	end

	if #squad_members == 0 then
		rivet_top.disband(squad)
	elseif squad.leader == player then
		local squad_leader = squad_members[1]
		squad.leader = squad_leader
		local next: {any}? = Soldier.of[squad_leader]

		if next ~= nil then
			next.role = 5
			rivet_dirty(Soldier, next)
		end

		remote_tell:FireClient(squad.leader, `You lead {rivet_rich(squad.name)} now.`)
	end

	rivet_top.send_squads(soldier.side)
end

local function create_squad(player, name: string)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	rivet_top.leave_squad(player)
	rivet_top.next_squad += 1
	local named: string = if string.len(name) == 0 then `Squad {rivet_top.next_squad}` else name
	table.insert(rivet_top.squads, {id = rivet_top.next_squad, side = soldier.side, name = named, leader = player, members = {player}, mark = nil, rally_ready = workspace:GetServerTimeNow()})
	soldier.squad = rivet_top.next_squad
	rivet_dirty(Soldier, soldier)
	soldier.role = 5
	rivet_dirty(Soldier, soldier)
	rivet_top.send_squads(soldier.side)
end

remote_create_squad.OnServerEvent:Connect(rivet_thread("remote `create_squad`", function(player, name)
	if not remote_create_squad_limit(player) then
		return
	end

	if not (type(name) == "string" and #name <= 96 and (utf8.len(name) or 25) <= 24) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 5, name
	create_squad(player, name)
end, true, nil, 5))

rivet_said[5] = {"create_squad", false, "s"}

local function join_squad(player, rivet_b)
	if not remote_join_squad_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local id
	id, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if id == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 6, rivet_b
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local _100 = rivet_top.squads
	local _101 = nil

	for _, s: {any} in _100 do
		if s.id == id then
			_101 = s
			break
		end
	end

	local squad: {any} = _101

	if squad == nil then
		return
	end

	if squad.side ~= soldier.side or #squad.members >= 8 or table.find(squad.members, player) ~= nil then
		return
	end

	rivet_top.leave_squad(player)

	if not rivet_top.role_free(rivet_top.roles_in(squad, nil), soldier.role) then
		soldier.role = 0
		rivet_dirty(Soldier, soldier)
	end

	table.insert(squad.members, player)
	soldier.squad = squad.id
	rivet_dirty(Soldier, soldier)
	rivet_top.send_squads(soldier.side)
end

remote_join_squad.OnServerEvent:Connect(rivet_thread("remote `join_squad`", join_squad, true, nil, 6))
rivet_said[6] = {"join_squad", rivet_unpack.join_squad, "v"}

local function quit_squad(player)
	rivet_top.leave_squad(player)
end

remote_quit_squad.OnServerEvent:Connect(rivet_thread("remote `quit_squad`", function(player)
	if not remote_quit_squad_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 7
	quit_squad(player)
end, true, nil, 7))

rivet_said[7] = {"quit_squad", false}

local function pick_role(player, rivet_b)
	if not remote_pick_role_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local role = buffer.readu8(rivet_b, rivet_at)

	if role > 5 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 8, rivet_b
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.life ~= 0 or role == 5 or soldier.role == 5 then
		return
	end

	local squad: {any}? = rivet_top.squad_of(player)

	if squad ~= nil then
		if not rivet_top.role_free(rivet_top.roles_in(squad, player), role) then
			return
		end
	elseif role ~= 0 then
		remote_tell:FireClient(player, "Join a squad to take that role.")
		return
	end

	soldier.role = role
	rivet_dirty(Soldier, soldier)
	rivet_top.send_squads(soldier.side)
end

remote_pick_role.OnServerEvent:Connect(rivet_thread("remote `pick_role`", pick_role, true, nil, 8))
rivet_said[8] = {"pick_role", rivet_unpack.pick_role, {"Rifleman", "Medic", "Gunner", "Marksman", "Engineer", "Leader"}}

@native local function drop_rally(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local squad: {any} = rivet_top.squad_of(player)

	if squad == nil then
		return
	end

	local now: number = workspace:GetServerTimeNow()

	if squad.leader ~= player or soldier.life ~= 1 or now < squad.rally_ready then
		return
	end

	if rivet_top.in_main(soldier.side, soldier.at) then
		remote_tell:FireClient(player, "Not in the main base.")
		return
	end

	local near: {any} = rivet_top.bodies_near(soldier.at, 60)

	local function _102(p)
		local _103
		local it____________: {any}? = Soldier.of[p]

		if it____________ ~= nil then
			_103 = it____________.side
		else
			_103 = nil
		end

		return _103 ~= soldier.side
	end

	local _104 = _102
	local _105 = nil

	for _, _106 in near do
		if _104(_106) then
			_105 = _106
			break
		end
	end

	local enemy = _105

	if enemy ~= nil then
		remote_tell:FireClient(player, "Too near the enemy.")
		return
	end

	local _107 = nil

	for _, p in near do
		if p ~= player and table.find(squad.members, p) ~= nil and vector.magnitude((Soldier.of[p] or error("`Soldier.of(p)` is nil")).at - soldier.at) <= 40 then
			_107 = p
			break
		end
	end

	local mate = _107

	if mate == nil then
		remote_tell:FireClient(player, "A squadmate must be near.")
		return
	end

	local it_____________ = rivet_top.rally_of(squad)

	if it_____________ ~= nil then
		it_____________:Destroy()
	end

	squad.rally_ready = now + 60
	local _108 = Instance.new("Part")
	_108.Name = "Rally"
	_108.Size = Vector3.new(2, 1.2, 1.4)

	local function _109()
		_108.CFrame = CFrame.new(soldier.at - Vector3.new(0, 2.4, 0))
	end

	rivet_follow(_108, _109, rivet_shows[23])

	local function _110()
		_108.Color = rivet_top.side_color(soldier.side)
	end

	rivet_follow(_108, _110, rivet_shows[37])
	_108.Material = Enum.Material.Fabric
	_108.Anchored = true
	_108.CanCollide = false
	_108.Parent = workspace
	rivet_tag(_108, "Rally", "squad", squad.id, "side", rivet_names_Side[soldier.side + 1])

	for _, member in squad.members do
		remote_tell:FireClient(member, `{rivet_rich(player.DisplayName)} dropped a rally.`)
	end
end

remote_drop_rally.OnServerEvent:Connect(rivet_thread("remote `drop_rally`", function(player)
	if not remote_drop_rally_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 9
	drop_rally(player)
end, true, nil, 9))

rivet_said[9] = {"drop_rally", false}

local function mark_map(player, at: vector)
	local squad: {any} = rivet_top.squad_of(player)

	if squad == nil then
		return
	end

	if squad.leader == player then
		squad.mark = Vector3.new(at.X, 0, at.Z)
	end
end

remote_mark_map.OnServerEvent:Connect(rivet_thread("remote `mark_map`", function(player, at)
	if not remote_mark_map_limit(player) then
		return
	end

	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 10, at
	mark_map(player, at)
end, true, nil, 10))

rivet_said[10] = {"mark_map", false, "v"}

@native function rivet_top.overrun_rallies()
	for _, rally in rivet_tagged("Rally", "Part") do
		local at: vector = rally.Position
		local near: {any} = rivet_top.bodies_near(at, 25)

		local function _111(p)
			local _113
			local it______________: {any}? = Soldier.of[p]

			if it______________ ~= nil then
				_113 = it______________.side
			else
				_113 = nil
			end

			local _112 = _113 == rivet_top.Side_other(rivet_Rally_side(rally))

			if _112 then
				local _114
				local it_______________: {any}? = Soldier.of[p]

				if it_______________ ~= nil then
					_114 = it_______________.life
				else
					_114 = nil
				end

				_112 = _114 == 1
			end

			return _112
		end

		local _115 = _111
		local _116 = {}
		local _117 = 0

		for _, _118 in near do
			if _115(_118) then
				_117 += 1
				_116[_117] = _118
			end
		end

		local enemies: {any} = _116

		local function _119(p)
			local _121
			local it________________: {any}? = Soldier.of[p]

			if it________________ ~= nil then
				_121 = it________________.side
			else
				_121 = nil
			end

			local _120 = _121 == rivet_Rally_side(rally)

			if _120 then
				local _122
				local it_________________: {any}? = Soldier.of[p]

				if it_________________ ~= nil then
					_122 = it_________________.life
				else
					_122 = nil
				end

				_120 = _122 == 1
			end

			return _120
		end

		local _123 = _119
		local _124 = {}
		local _125 = 0

		for _, _126 in near do
			if _123(_126) then
				_125 += 1
				_124[_125] = _126
			end
		end

		local friends: {any} = _124

		if #enemies > 0 and #friends == 0 then
			rally:Destroy()
		end
	end
end

@native function rivet_top.rally_spot(squad_id: number)
	for _, rally in rivet_tagged("Rally", "Part") do
		if rivet_Rally_squad(rally) == squad_id then
			return rally.Position + Vector3.new(0, 3, 0)
		end
	end

	return nil
end

function rivet_top.bases_of(side: number)
	local _127 = rivet_top.radios_of(side)

	local function _128(r)
		local _130 = r:GetAttribute("Id")
		if not (type(_130) == "number" and _130 % 1 == 0) then _130 = nil end
		local _129 = _130

		if _129 == nil then
			_129 = 0
		end

		return {id = _129, at = r.Position, supply = rivet_Radio_supply(r), threat = rivet_Radio_threat(r)}
	end

	local _131 = _128
	local _132 = table.create(#_127)

	for _133, _134 in _127 do
		_132[_133] = _131(_134)
	end

	return _132
end

@native function rivet_top.send_teams()
	rivet_top.flush_squads()
	local north: {any} = rivet_top.bases_of(0)
	local south: {any} = rivet_top.bases_of(1)

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		local bases: {any} = if soldier.side == 0 then north else south
		local view_: {any}
		local squad: {any}? = rivet_top.squad_of(player)

		if squad ~= nil then
			local _135 = squad.members

			local function _136(m)
				local other: {any}? = Soldier.of[m]
				return {name = m.DisplayName, at = (if other ~= nil then other.at else nil) or Vector3.new(0, 0, 0), down = (if other ~= nil then other.life else nil) == 2, leader = m == squad.leader}
			end

			local _137 = _136
			local _138 = table.create(#_135)

			for _139, _140 in _135 do
				_138[_139] = _137(_140)
			end

			local _141 = _138
			local _142 = {}
			local _143 = 0

			for _, m: {any} in _141 do
				if m.at.Y < 400 then
					_143 += 1
					_142[_143] = m
				end
			end

			view_ = {mates = _142, mark = squad.mark, rally = rivet_top.rally_spot(squad.id), bases = bases}
		else
			view_ = {mates = {}, mark = nil, rally = nil, bases = bases}
		end

		remote_show_team_latest(player, rivet_pack.show_team(view_))
	end
end

rivet_top.points = {}
rivet_syncs[1] = rivet_sync(function() return rivet_top.points end, function(v) remote_synced_points:FireAllClients(rivet_pack.synced_points(v)) end, function(p, v) remote_synced_points:FireClient(p, rivet_pack.synced_points(v)) end)
rivet_top.north_tickets = 250
rivet_syncs[2] = rivet_sync(function() return rivet_top.north_tickets end, function(v) remote_synced_north_tickets:FireAllClients(rivet_pack.synced_north_tickets(v)) end, function(p, v) remote_synced_north_tickets:FireClient(p, rivet_pack.synced_north_tickets(v)) end)
rivet_top.south_tickets = 250
rivet_syncs[3] = rivet_sync(function() return rivet_top.south_tickets end, function(v) remote_synced_south_tickets:FireAllClients(rivet_pack.synced_south_tickets(v)) end, function(p, v) remote_synced_south_tickets:FireClient(p, rivet_pack.synced_south_tickets(v)) end)
rivet_top.ends = workspace:GetServerTimeNow() + 2400
rivet_syncs[4] = rivet_sync(function() return rivet_top.ends end, function(v) remote_synced_ends:FireAllClients(v) end, function(p, v) remote_synced_ends:FireClient(p, v) end)
rivet_top.result = Outcome_Going
rivet_syncs[5] = rivet_sync(function() return rivet_top.result end, function(v) remote_synced_result:FireAllClients(rivet_pack.synced_result(v)) end, function(p, v) remote_synced_result:FireClient(p, rivet_pack.synced_result(v)) end)

@native function rivet_top.in_point(i: number, side: number)
	local _144 = rivet_top.bodies_near(rivet_top.point_at(i), 60)

	local function _145(p)
		local soldier: {any} = Soldier.of[p]

		if soldier == nil then
			return false
		end

		return soldier.side == side and soldier.life == 1
	end

	local _146 = _145
	local _147 = {}
	local _148 = 0

	for _, _149 in _144 do
		if _146(_149) then
			_148 += 1
			_147[_148] = _149
		end
	end

	return _147
end

function rivet_top.tickets_of(side: number)
	if side == 0 then
		return rivet_top.north_tickets
	else
		return rivet_top.south_tickets
	end
end

@native function rivet_top.lose_tickets(side: number, count: number)
	if side == 0 then
		rivet_top.north_tickets = math.max(rivet_top.north_tickets - count, 0)
		rivet_synced(2)
	else
		rivet_top.south_tickets = math.max(rivet_top.south_tickets - count, 0)
		rivet_synced(3)
	end
end

@native function rivet_top.color_flag(i: number)
	for _, flag in rivet_tagged("Flag", "Part") do
		if rivet_Flag_index(flag) == i then
			flag.Color = rivet_top.held_color((rivet_top.points[i] or rivet_past_end(rivet_top.points, i)).held)
		end
	end
end

@native function rivet_top.push_points(dt: number)
	if rivet_top.result ~= Outcome_Going then
		return
	end

	local _150 = rivet_top.points
	local _151 = table.create(#_150)

	for _152, p: {any} in _150 do
		_151[_152] = rivet_top.Point_copy_of(p)
	end

	local before: {any} = _151

	for i = 1, 5 do
		local north: {any} = rivet_top.in_point(i, 0)
		local south: {any} = rivet_top.in_point(i, 1)
		local point: {any} = rivet_top.points[i] or rivet_past_end(rivet_top.points, i)
		local change: {any} = rivet_top.push_point(point, #north, #south, dt, rivet_top.may_push(before, i, 0), rivet_top.may_push(before, i, 1))
		local rate: number = rivet_top.push_rate(#north, #south)

		if rate ~= 0 and point.held == nil then
			for _, player in if rate > 0 then north else south do
				rivet_top.credit(player, Deed_Held)
			end
		end

		local _153 = change[1]

		if _153 == "Same" then
		elseif _153 == "Lost" then
			local by = change[2]
			rivet_top.lose_tickets(by, 20)
			remote_tell:FireAllClients(`{rivet_rich(rivet_top.rivet_show_Side(by))} lost point {i}.`)
			rivet_top.color_flag(i)
		else
			local by = change[2]
			remote_tell:FireAllClients(`{rivet_rich(rivet_top.rivet_show_Side(by))} took point {i}.`)
			rivet_top.color_flag(i)

			for _, player in if by == 0 then north else south do
				rivet_top.credit(player, Deed_Took)
			end
		end
	end

	local left: number = rivet_top.ends - workspace:GetServerTimeNow()
	local now: {any} = rivet_top.outcome(rivet_top.points, rivet_top.north_tickets, rivet_top.south_tickets, left)

	if now ~= Outcome_Going then
		rivet_top.finish(now)
	end
end

@native function rivet_top.finish(now: {any})
	rivet_top.result = now
	rivet_synced(5)
	local winner: number? = rivet_top.Outcome_winner(now)
	local side: number? = winner

	if side ~= nil then
		remote_tell:FireAllClients(`{rivet_rich(rivet_top.rivet_show_Side(side))} wins.`)
	else
		remote_tell:FireAllClients("A draw.")
	end

	for _, player in rivet_playing() do
		local record: {any} = Record.saves[player]

		if record == nil then
			continue
		end

		record.matches += 1
		local _154
		local it____________________: {any}? = Soldier.of[player]

		if it____________________ ~= nil then
			_154 = it____________________.side
		else
			_154 = nil
		end

		if _154 == winner then
			record.wins += 1
		end
	end
end

@native function rivet_top.start_match()
	rivet_top.points = rivet_top.start_points()
	rivet_synced(1)
	rivet_top.north_tickets = 250
	rivet_synced(2)
	rivet_top.south_tickets = 250
	rivet_synced(3)
	rivet_top.ends = workspace:GetServerTimeNow() + 2400
	rivet_synced(4)
	rivet_top.result = Outcome_Going
	rivet_synced(5)

	for i = 1, 5 do
		rivet_top.color_flag(i)
	end

	rivet_reset(Score)
	rivet_show(rivet_shows[22])

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		local soldier_life: number = soldier.life

		if soldier_life == 1 or soldier_life == 2 then
			soldier.life = 0
			rivet_dirty(Soldier, soldier)
		else
		end

		soldier.ready = false
		rivet_dirty(Soldier, soldier)
		rivet_top.to_deploy(player)
	end
end

function rivet_top.hurt(player, damage: number, by)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.life ~= 1 then
		return
	end

	soldier.health -= damage
	rivet_dirty(Soldier, soldier)
	soldier.bleeding = true
	rivet_dirty(Soldier, soldier)

	if soldier.health <= 0 then
		rivet_top.go_down(player)
		rivet_top.credit(by, Deed_Downed)
		remote_tell:FireClient(by, `You downed {rivet_rich(player.DisplayName)}.`)
		remote_tell:FireClient(player, `Downed by {rivet_rich(by.DisplayName)}. A medic can bring you back.`)
	end
end

@native function rivet_top.die(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local soldier_life_: number = soldier.life

	if soldier_life_ == 2 or soldier_life_ == 1 then
		soldier.life = 0
		rivet_dirty(Soldier, soldier)
	else
		return
	end

	soldier.ready = false
	rivet_dirty(Soldier, soldier)
	soldier.doing = 0
	rivet_dirty(Soldier, soldier)
	soldier.truck = 0
	rivet_dirty(Soldier, soldier)
	rivet_top.lose_tickets(soldier.side, 1)
	rivet_top.to_deploy(player)
end

local function give_up(player)
	local _155
	local it_____________________: {any}? = Soldier.of[player]

	if it_____________________ ~= nil then
		_155 = it_____________________.life
	else
		_155 = nil
	end

	if _155 == 2 then
		rivet_top.die(player)
	end
end

remote_give_up.OnServerEvent:Connect(rivet_thread("remote `give_up`", function(player)
	if not remote_give_up_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 11
	give_up(player)
end, true, nil, 11))

rivet_said[11] = {"give_up", false}

@native function rivet_top.bleed()
	local now: number = workspace:GetServerTimeNow()

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		local soldier_life__: number = soldier.life

		if soldier_life__ == 1 and soldier.bleeding then
			soldier.health -= math.round(1)
			rivet_dirty(Soldier, soldier)

			if soldier.health <= 0 then
				rivet_top.go_down(player)
			end
		elseif soldier_life__ == 2 and now >= soldier.bleeds_out then
			rivet_top.die(player)
		end
	end
end

@native function rivet_top.start(soldier: {any}, doing: number, target)
	soldier.doing = doing
	rivet_dirty(Soldier, soldier)
	soldier.doing_since = workspace:GetServerTimeNow()
	rivet_dirty(Soldier, soldier)
	soldier.doing_on = target
end

function rivet_top.downed_near(player, soldier: {any})
	local _156 = rivet_top.bodies_near(soldier.at, 5)

	local function _157(p)
		local other: {any} = Soldier.of[p]

		if other == nil then
			return false
		end

		return p ~= player and other.side == soldier.side and other.life == 2
	end

	local _158 = _157
	local _159 = nil

	for _, _160 in _156 do
		if _158(_160) then
			_159 = _160
			break
		end
	end

	return _159
end

function rivet_top.work_pressed(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.life ~= 1 or soldier.truck ~= 0 then
		return
	end

	if soldier.role == 1 then
		local downed = rivet_top.downed_near(player, soldier)

		if downed ~= nil then
			rivet_top.start(soldier, 1, downed)
			return
		end
	end

	if rivet_top.piece_near(soldier) ~= nil then
		rivet_top.start(soldier, 3, nil)
		return
	end

	if rivet_top.load_or_unload(player, soldier) then
		return
	end

	if rivet_top.resupply(player, soldier) then
		remote_tell:FireClient(player, "Resupplied.")
	end
end

function rivet_top.work_released(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.doing ~= 2 then
		rivet_top.start(soldier, 0, nil)
	end
end

function rivet_top.bandage_pressed(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.life == 1 and soldier.bleeding and soldier.bandages > 0 then
		rivet_top.start(soldier, 2, nil)
	end
end

function rivet_top.bandage_released(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.doing == 2 then
		rivet_top.start(soldier, 0, nil)
	end
end

@native function rivet_top.work_on()
	local now: number = workspace:GetServerTimeNow()

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		local took: number = now - soldier.doing_since

		if soldier.doing ~= 0 and soldier.life ~= 1 then
			rivet_top.start(soldier, 0, nil)
			continue
		end

		local _161 = soldier.doing

		if _161 == 0 then
		elseif _161 == 1 then
			local downed = soldier.doing_on

			if downed == nil then
				continue
			end

			local other: {any}? = Soldier.of[downed]

			if (if other ~= nil then other.life else nil) ~= 2 or vector.magnitude((other or error("`other` is nil")).at - soldier.at) > 7 then
				rivet_top.start(soldier, 0, nil)
			elseif took >= 3 then
				rivet_top.stand_up(downed, 50)
				rivet_top.credit(player, Deed_Revived)
				remote_tell:FireClient(downed, `{rivet_rich(player.DisplayName)} brought you back.`)
				rivet_top.start(soldier, 0, nil)
			end
		elseif _161 == 2 then
			if took >= 3 then
				soldier.bleeding = false
				rivet_dirty(Soldier, soldier)
				soldier.bandages -= 1
				rivet_dirty(Soldier, soldier)
				rivet_top.credit(player, Deed_Bandaged)
				rivet_top.start(soldier, 0, nil)
			end
		else
			if took >= 1 then
				if rivet_top.dig(player, soldier) then
					rivet_top.start(soldier, 3, nil)
				else
					rivet_top.start(soldier, 0, nil)
				end
			end
		end
	end
end

rivet_top.rays_ = rivet_top.map_rays()
rivet_top.behind_ = 0

@native function rivet_top.step_round(round, round_slot)
	if not round_slot then
		round_slot = round % 16777216

		if Round[5][round_slot] ~= round then
			round_slot = nil
		end
	end

	local next: vector, falling: vector = rivet_top.fly_round(Round_at[round_slot or rivet_slot(Round, round)], Round_speed[round_slot], 0.016666666666666666)
	local line: vector = next - Round_at[round_slot]
	local wall: RaycastResult? = workspace:Raycast(Round_at[round_slot], line, rivet_top.rays_)
	local first: number = if wall ~= nil then vector.magnitude(wall.Position - Round_at[rivet_slot(Round, round)]) / vector.magnitude(line) else 1
	local struck = nil
	local zone: number = 1
	local when: number = Round_seen[rivet_slot(Round, round)] + Round_age[rivet_slot(Round, round)]

	for _, player in rivet_top.bodies_near((Round_at[rivet_slot(Round, round)] + next) / 2, vector.magnitude(line) / 2 + 12) do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		if player == Round_by[rivet_slot(Round, round)] or soldier.side == Round_side[rivet_slot(Round, round)] then
			continue
		end

		local seen: {any} = rivet_top.seen_at(soldier, when)

		if seen == nil then
			continue
		end

		for _, part_frame_size in rivet_top.body_boxes(seen.frame, seen.down) do
			local part: number = part_frame_size[1]
			local frame: CFrame = part_frame_size[2]
			local size: vector = part_frame_size[3]
			local t: number = rivet_top.line_box(Round_at[rivet_slot(Round, round)], next, frame, size)

			if t == nil then
				continue
			end

			if t < first then
				first = t
				struck = player
				zone = part
			end
		end
	end

	local victim = struck

	if victim ~= nil then
		local gun: number = Round_gun[rivet_slot(Round, round)]
		local by = Round_by[rivet_slot(Round, round)]
		local at: vector = Round_at[rivet_slot(Round, round)]
		rivet_remove(Round, round)

		if rivet_top.alive(victim) then
			local _162 = rivet_top.wound(gun, zone)
			if _162 * 0 ~= 0 then rivet_whole("math.round") end
			rivet_top.hurt(victim, _162, by)
			rivet_top.credit(by, Deed_Hit)
			local _163 = buffer.create(1)
			buffer.writeu8(_163, 0, zone)
			remote_hit_mark:FireClient(by, _163)
			remote_hurt_you:FireClient(victim, at)
		end

		return
	end

	if wall ~= nil or Round_age[rivet_slot(Round, round)] + 0.016666666666666666 > 2 then
		rivet_remove(Round, round)
		return
	end

	Round_at[rivet_slot(Round, round)] = next
	Round_speed[rivet_slot(Round, round)] = falling
	Round_age[rivet_slot(Round, round)] += 0.016666666666666666
end

@native function rivet_top.step_rounds(dt: number)
	rivet_top.behind_ += dt

	while rivet_top.behind_ >= 0.016666666666666666 do
		rivet_top.behind_ -= 0.016666666666666666

		do
			local _164 = Round[5]

			for _165 = 1, Round[1] do
				local round = _164[_165]

				if round then
					rivet_top.step_round(round, _165)
				end
			end
		end
	end

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		local soldier_tracers: {any} = soldier.tracers

		if #soldier_tracers > 0 then
			remote_tracers:FireClient(player, rivet_pack.tracers(soldier_tracers))
			soldier.tracers = {}
		end
	end
end

@native function rivet_top.settle_reload(soldier: {any})
	if soldier.reloading and workspace:GetServerTimeNow() >= soldier.reloaded then
		soldier.reloading = false
		rivet_dirty(Soldier, soldier)
		soldier.rounds = rivet_top.Gun_spec(rivet_top.Role_gun(soldier.role)).magazine
		rivet_dirty(Soldier, soldier)
		soldier.magazines -= 1
		rivet_dirty(Soldier, soldier)
	end
end

@native local function fire(player, from: vector, way: vector, fired: number)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local now: number = workspace:GetServerTimeNow()
	rivet_top.settle_reload(soldier)

	if soldier.life ~= 1 or soldier.reloading or soldier.rounds <= 0 or soldier.truck ~= 0 then
		return
	end

	if fired > now + 0.05 or fired < now - 1 or fired < soldier.next_shot - 0.02 or vector.magnitude(way) < 0.5 then
		return
	end

	local head: vector
	local it_______________________: {any}? = rivet_top.seen_at(soldier, fired)

	if it_______________________ ~= nil then
		head = it_______________________.frame.Position
	else
		head = nil
	end

	if head == nil then
		head = soldier.at
	end

	if vector.magnitude(from - head) > 8 then
		return
	end

	local gun: number = rivet_top.Role_gun(soldier.role)
	local spec: {any} = rivet_top.Gun_spec(gun)
	soldier.rounds -= 1
	rivet_dirty(Soldier, soldier)
	soldier.next_shot = fired + rivet_top.GunSpec_wait(spec)
	local seen: number = math.max(fired - 0.1 - now, -0.3)
	local speed: vector = vector.normalize(way) * spec.speed
	local soldier_side__: number = soldier.side
	local round = rivet_add_Round(from, speed, player, soldier_side__, gun, now + seen, 0)
	local tracer: {any} = {from = from, speed = speed, fired = fired, side = soldier_side__}

	for _, watcher in rivet_top.watchers(from, 600) do
		if watcher ~= player then
			local it________________________: {any}? = Soldier.of[watcher]

			if it________________________ ~= nil then
				table.insert(it________________________.tracers, tracer)
			end
		end
	end

	local missed: number = math.min(now - fired, 0.3)

	while missed >= 0.016666666666666666 and rivet_has(Round, round) do
		rivet_top.step_round(round)
		missed -= 0.016666666666666666
	end
end

remote_fire.OnServerEvent:Connect(rivet_thread("remote `fire`", function(player, from, way, fired)
	if not remote_fire_limit(player) then
		return
	end

	if not (typeof(from) == "Vector3" and (from.X + from.Y + from.Z) * 0 == 0) then
		return
	end

	if not (typeof(way) == "Vector3" and (way.X + way.Y + way.Z) * 0 == 0) then
		return
	end

	if not (type(fired) == "number" and fired * 0 == 0) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4], rivet_r[5], rivet_r[6] = rivet_r[1], player, rivet_stamp + 12, from, way, fired
	fire(player, from, way, fired)
end, true, nil, 12))

rivet_said[12] = {"fire", false, "v", "v", "v"}

local function reload(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local spec: {any} = rivet_top.Gun_spec(rivet_top.Role_gun(soldier.role))

	if soldier.life ~= 1 or soldier.reloading or soldier.magazines <= 0 or soldier.rounds >= spec.magazine then
		return
	end

	soldier.reloading = true
	rivet_dirty(Soldier, soldier)
	soldier.reloaded = workspace:GetServerTimeNow() + spec.reload
end

remote_reload.OnServerEvent:Connect(rivet_thread("remote `reload`", function(player)
	if not remote_reload_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 13
	reload(player)
end, true, nil, 13))

rivet_said[13] = {"reload", false}
rivet_top.north_team = Instance.new("Team")
rivet_top.north_team.Name = "North"
rivet_top.north_team.TeamColor = rivet_top.side_brick(0)
rivet_top.north_team.AutoAssignable = false
rivet_top.north_team.Parent = Teams
rivet_top.south_team = Instance.new("Team")
rivet_top.south_team.Name = "South"
rivet_top.south_team.TeamColor = rivet_top.side_brick(1)
rivet_top.south_team.AutoAssignable = false
rivet_top.south_team.Parent = Teams

function rivet_top.team_of(side: number)
	if side == 0 then
		return rivet_top.north_team
	else
		return rivet_top.south_team
	end
end

@native function rivet_top.army(side: number)
	local _166 = rivet_playing()

	local function _167(p)
		local _168
		local it_________________________: {any}? = Soldier.of[p]

		if it_________________________ ~= nil then
			_168 = it_________________________.side
		else
			_168 = nil
		end

		return _168 == side
	end

	local _169 = _167
	local _170 = {}
	local _171 = 0

	for _, _172 in _166 do
		if _169(_172) then
			_171 += 1
			_170[_171] = _172
		end
	end

	return _170
end

function rivet_top.smaller_side(north: number, south: number)
	return if south < north then 1 else 0
end

function rivet_top.body_of(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return nil
	end

	if soldier.life == 0 then
		return nil
	end

	return rivet_as_kids(player.Character, rivet_kids_Character, false)
end

@native function rivet_top.alive(player)
	local _173
	local it__________________________: {any}? = Soldier.of[player]

	if it__________________________ ~= nil then
		_173 = it__________________________.life
	else
		_173 = nil
	end

	return _173 == 1
end

function rivet_top.fighting(side: number)
	local _174 = rivet_playing()

	local function _175(p)
		local soldier: {any} = Soldier.of[p]

		if soldier == nil then
			return false
		end

		return soldier.side == side and soldier.life == 1
	end

	local _176 = _175
	local _177 = {}
	local _178 = 0

	for _, _179 in _174 do
		if _176(_179) then
			_178 += 1
			_177[_178] = _179
		end
	end

	return _177
end

@native function rivet_top.to_deploy(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body ~= nil then
		body:PivotTo(CFrame.new(rivet_top.deploy_at(soldier.side)))
		rivet_child_sure(body, "Humanoid").WalkSpeed = 16
		rivet_child_sure(body, "Humanoid").JumpHeight = 7.2
		rivet_child_sure(body, "Humanoid").PlatformStand = false
	end
end

@native function rivet_top.equip(soldier: {any})
	local spec: {any} = rivet_top.Gun_spec(rivet_top.Role_gun(soldier.role))
	soldier.rounds = spec.magazine
	rivet_dirty(Soldier, soldier)
	soldier.magazines = spec.spares
	rivet_dirty(Soldier, soldier)
	soldier.reloading = false
	rivet_dirty(Soldier, soldier)
	soldier.bandages = rivet_top.Role_bandages(soldier.role)
	rivet_dirty(Soldier, soldier)
	soldier.health = 100
	rivet_dirty(Soldier, soldier)
	soldier.bleeding = false
	rivet_dirty(Soldier, soldier)
	soldier.doing = 0
	rivet_dirty(Soldier, soldier)
	soldier.doing_on = nil
end

@native function rivet_top.go_down(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local soldier_life___: number = soldier.life

	if soldier_life___ == 1 then
		soldier.life = 2
		rivet_dirty(Soldier, soldier)
		soldier.bleeds_out = workspace:GetServerTimeNow() + 60
		rivet_dirty(Soldier, soldier)
		soldier.health = 0
		rivet_dirty(Soldier, soldier)
		soldier.bleeding = false
		rivet_dirty(Soldier, soldier)
		soldier.doing = 0
		rivet_dirty(Soldier, soldier)
		soldier.doing_on = nil
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body ~= nil then
			rivet_child_sure(body, "Humanoid").WalkSpeed = 0
			rivet_child_sure(body, "Humanoid").JumpHeight = 0
		end
	else
	end
end

@native function rivet_top.stand_up(player, health: number)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local soldier_life____: number = soldier.life

	if soldier_life____ == 2 then
		soldier.life = 1
		rivet_dirty(Soldier, soldier)
		soldier.health = health
		rivet_dirty(Soldier, soldier)
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body ~= nil then
			rivet_child_sure(body, "Humanoid").WalkSpeed = 16
			rivet_child_sure(body, "Humanoid").JumpHeight = 7.2
		end
	else
	end
end

function rivet_top.enlist(player, stay)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	soldier.side = rivet_top.smaller_side(#rivet_top.army(0) - 1, #rivet_top.army(1))
	rivet_show(rivet_shows[37])
	rivet_dirty(Soldier, soldier)
	player.Team = rivet_top.team_of(soldier.side)

	rivet_tie(player.CharacterAdded:Connect(rivet_thread("`on` at army.rivet:192", function(body)
		local character = rivet_wait_kids(body, nil, rivet_kids_Character, "army.rivet:193")

		if character == nil then
			return
		end

		local now: {any} = Soldier.of[player]

		if now == nil then
			return
		end

		local now_life: number = now.life

		if now_life == 1 or now_life == 2 then
			now.life = 0
			rivet_dirty(Soldier, now)
		else
		end

		character:PivotTo(CFrame.new(rivet_top.deploy_at(now.side)))
	end)), stay)

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body ~= nil then
		body:PivotTo(CFrame.new(rivet_top.deploy_at(soldier.side)))
	end
end

local function switch_side(player)
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	local to: number = rivet_top.Side_other(soldier.side)

	if #rivet_top.army(to) >= #rivet_top.army(soldier.side) then
		return
	end

	local soldier_life_____: number = soldier.life

	if soldier_life_____ == 1 or soldier_life_____ == 2 then
		soldier.life = 0
		rivet_dirty(Soldier, soldier)
	else
	end

	rivet_top.leave_squad(player)
	soldier.side = to
	rivet_show(rivet_shows[37])
	rivet_dirty(Soldier, soldier)
	soldier.ready = false
	rivet_dirty(Soldier, soldier)
	soldier.spawn = 0
	rivet_dirty(Soldier, soldier)
	player.Team = rivet_top.team_of(to)
	rivet_top.to_deploy(player)
end

remote_switch_side.OnServerEvent:Connect(rivet_thread("remote `switch_side`", function(player)
	if not remote_switch_side_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 14
	switch_side(player)
end, true, nil, 14))

rivet_said[14] = {"switch_side", false}
rivet_top.next_wave = workspace:GetServerTimeNow()
rivet_syncs[6] = rivet_sync(function() return rivet_top.next_wave end, function(v) remote_synced_next_wave:FireAllClients(v) end, function(p, v) remote_synced_next_wave:FireClient(p, v) end)

@native function rivet_top.spot_for(soldier: {any}, dice: Random)
	local _180 = soldier.spawn

	if _180 == 0 then
		local half: number = 70
		return rivet_top.main_at(soldier.side) + Vector3.new(dice:NextNumber(-70, 70), 4, dice:NextNumber(-70, 70))
	elseif _180 == 1 then
		return rivet_top.rally_spot(soldier.squad)
	else
		local radio = rivet_top.radio_by_id(soldier.side, soldier.radio)

		if radio == nil then
			return nil
		end

		local radio_supply___: number = rivet_Radio_supply(radio)

		if radio_supply___ < 5 then
			return nil
		end

		radio:SetAttribute("supply", radio_supply___ - 5)
		return radio.Position + Vector3.new(dice:NextNumber(-6, 6), 3, dice:NextNumber(-6, 6))
	end
end

rivet_top.dice = Random.new()

@native function rivet_top.spawn_wave()
	rivet_top.next_wave = workspace:GetServerTimeNow() + 15
	rivet_synced(6)

	for _, player in rivet_playing() do
		local soldier: {any} = Soldier.of[player]

		if soldier == nil then
			continue
		end

		if not soldier.ready then
			continue
		end

		local _181 = soldier.life

		if _181 == 0 then
			local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

			if body == nil then
				continue
			end

			soldier.ready = false
			rivet_dirty(Soldier, soldier)
			local at: vector? = rivet_top.spot_for(soldier, rivet_top.dice)

			if at ~= nil then
				local _182
				local _183 = soldier.life

				if _183 == 0 then
					_182 = 1
				elseif _183 == 1 then
					_182 = 2
				else
					_182 = 3
				end

				rivet_go(rivet_goes_Life, _182, 2, "soldier.life")
				soldier.life = 1
				rivet_dirty(Soldier, soldier)
				rivet_top.equip(soldier)
				body:PivotTo(CFrame.new(at))
			else
				remote_tell:FireClient(player, "That spawn is gone. Pick another.")
			end
		else
			soldier.ready = false
			rivet_dirty(Soldier, soldier)
		end
	end
end

local function deploy(player, rivet_b)
	if not remote_deploy_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0

	if rivet_at + 1 > rivet_len then
		return
	end

	local spawn = buffer.readu8(rivet_b, rivet_at)

	if spawn > 2 then
		return
	end

	rivet_at += 1
	local radio
	radio, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if radio == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 15, rivet_b
	local soldier: {any} = Soldier.of[player]

	if soldier == nil then
		return
	end

	if soldier.life ~= 0 then
		return
	end

	soldier.spawn = spawn
	rivet_dirty(Soldier, soldier)
	soldier.radio = radio
	rivet_dirty(Soldier, soldier)
	soldier.ready = true
	rivet_dirty(Soldier, soldier)
end

remote_deploy.OnServerEvent:Connect(rivet_thread("remote `deploy`", deploy, true, nil, 15))
rivet_said[15] = {"deploy", rivet_unpack.deploy, {"Main", "Rally", "Radio"}, "v"}

local function hold_back(player)
	local soldier: {any}? = Soldier.of[player]

	if soldier ~= nil then
		soldier.ready = false
		rivet_dirty(Soldier, soldier)
	end
end

remote_hold_back.OnServerEvent:Connect(rivet_thread("remote `hold_back`", function(player)
	if not remote_hold_back_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 16
	hold_back(player)
end, true, nil, 16))

rivet_said[16] = {"hold_back", false}

@native function rivet_top.field(player, at: vector, side: number)
	local soldier: {any} = Soldier.of[player] or error("`Soldier.of(player)` is nil")
	soldier.side = side
	rivet_show(rivet_shows[37])
	rivet_dirty(Soldier, soldier)
	local _184
	local _185 = soldier.life

	if _185 == 0 then
		_184 = 1
	elseif _185 == 1 then
		_184 = 2
	else
		_184 = 3
	end

	rivet_go(rivet_goes_Life, _184, 2, "soldier.life")
	soldier.life = 1
	rivet_dirty(Soldier, soldier)
	rivet_top.equip(soldier)
	rivet_as_kids_sure(player.Character, rivet_kids_Character, "player.Character", "Character", false):PivotTo(CFrame.new(at + Vector3.new(0, 3, 0)))
end

@native function rivet_top.chest(player)
	return rivet_child_sure(rivet_as_kids_sure(player.Character, rivet_kids_Character, "player.Character", "Character", false), "HumanoidRootPart").Position
end

@native function rivet_top.aim(player, at: vector)
	local from: vector = rivet_top.chest(player) + Vector3.new(0, 1.5, 0)
	return from, vector.normalize(at - from)
end

function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _186 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _186 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _186
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _187 = math.floor(math.max(seconds, 0) + 1e-6)
	if _187 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_187)
end

function rivet_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _188 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _188 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_188 / scale, places)
end

function rivet_top.clock_since(start_: number, places: number)
	return rivet_top.clock(workspace:GetServerTimeNow() - start_, places)
end

function rivet_top.bearing(way: vector)
	return math.atan2(way.X, -way.Z)
end

function rivet_top.off_heading(to: number, from: number)
	local turn: number = (to - from) % (math.pi * 2)

	if turn > math.pi then
		turn -= math.pi * 2
	end

	return turn
end

function rivet_top.on_map(at: vector)
	return UDim2.new((at.X + 1024) / 2048, 0, (at.Z + 1024) / 2048, 0)
end

function rivet_top.every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start_: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start_ + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start_) // seconds + 1)
		end
	end)), life))
end

rivet_top.build_map()
Players.CharacterAutoLoads = true
Players.RespawnTime = 3
rivet_top.park_trucks()
rivet_top.start_match()

rivet_game_entered():Connect(rivet_thread("`on` at main.rivet:21", function(player, stay)
	rivet_top.enlist(player, stay)
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at main.rivet:25", function(player)
	rivet_top.leave_trucks(player)
	rivet_top.leave_squad(player)
end, true))

input_Act.work.Pressed:Connect(rivet_thread("`on` at main.rivet:30", function(player)
	rivet_top.work_pressed(player)
end, true, nil, 17))

input_Act.work.Released:Connect(rivet_thread("`on` at main.rivet:34", function(player)
	rivet_top.work_released(player)
end, true, nil, 18))

input_Act.bandage.Pressed:Connect(rivet_thread("`on` at main.rivet:38", function(player)
	rivet_top.bandage_pressed(player)
end, true, nil, 20))

input_Act.bandage.Released:Connect(rivet_thread("`on` at main.rivet:42", function(player)
	rivet_top.bandage_released(player)
end, true, nil, 21))

input_Act.ride.Pressed:Connect(rivet_thread("`on` at main.rivet:46", function(player)
	rivet_top.ride(player)
end, true, nil, 23))

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:51", @native function(dt: number)
	rivet_top.track_bodies()
	rivet_top.step_rounds(dt)
	rivet_top.step_trucks(dt)
end, true))

local _189 = rivet_thread("`every` at main.rivet:57", function()
	rivet_top.send_trucks()
end, true)

rivet_top.every(0.05, _189, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local _190 = rivet_thread("`every` at main.rivet:61", @native function()
	rivet_top.work_on()

	for _, player in rivet_playing() do
		local _191 = Soldier.of[player]

		if _191 == nil then
			continue
		end

		rivet_top.settle_reload(_191)
	end
end, true)

rivet_top.every(0.25, _190, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local _192 = rivet_thread("`every` at main.rivet:69", function()
	rivet_top.push_points(0.5)
	rivet_top.send_teams()
end, true)

rivet_top.every(0.5, _192, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local _193 = rivet_thread("`every` at main.rivet:74", function()
	rivet_top.bleed()
	rivet_top.overrun_rallies()
	rivet_top.overrun_radios()
end, true)

rivet_top.every(1, _193, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local _194 = rivet_thread("`every` at main.rivet:81", function()
	rivet_top.spawn_wave()

	if rivet_top.result ~= Outcome_Going then
		task.wait(20)
		rivet_top.clear_bases()
		rivet_top.park_trucks()
		rivet_top.start_match()
	end
end)

rivet_top.every(15, _194, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_saved_start({Record})

return {
	["rules"] = {
		fly_round = rivet_top.fly_round,
		round_after = rivet_top.round_after,
		line_box = rivet_top.line_box,
		body_boxes = rivet_top.body_boxes,
		wound = rivet_top.wound,
		start_points = rivet_top.start_points,
		may_push = rivet_top.may_push,
		push_rate = rivet_top.push_rate,
		push_point = rivet_top.push_point,
		outcome = rivet_top.outcome,
		role_free = rivet_top.role_free,
		rank_of = rivet_top.rank_of,
		GunSpec = {
			wait = rivet_top.GunSpec_wait,
		},
		Point = {
			copy_of = rivet_top.Point_copy_of,
		},
		Side = {
			North = 0,
			South = 1,
			other = rivet_top.Side_other,
			ahead = rivet_top.Side_ahead,
		},
		Gun = {
			Rifle = 0,
			Carbine = 1,
			Machinegun = 2,
			Marksman = 3,
			spec = rivet_top.Gun_spec,
		},
		Role = {
			Rifleman = 0,
			Medic = 1,
			Gunner = 2,
			Marksman = 3,
			Engineer = 4,
			Leader = 5,
			gun = rivet_top.Role_gun,
			most = rivet_top.Role_most,
			bandages = rivet_top.Role_bandages,
			builds = rivet_top.Role_builds,
			says = rivet_top.Role_says,
		},
		Zone = {
			Head = 0,
			Chest = 1,
			Legs = 2,
			scale = rivet_top.Zone_scale,
		},
		Outcome = {
			winner = rivet_top.Outcome_winner,
		},
		Deed = {
			xp = rivet_top.Deed_xp,
		},
	},
	["look"] = {
		side_color = rivet_top.side_color,
		side_brick = rivet_top.side_brick,
		held_color = rivet_top.held_color,
	},
	["map"] = {
		point_at = rivet_top.point_at,
		main_at = rivet_top.main_at,
		deploy_at = rivet_top.deploy_at,
		in_main = rivet_top.in_main,
		in_river = rivet_top.in_river,
		road_stops = rivet_top.road_stops,
		bridges = rivet_top.bridges,
		bridge_near = rivet_top.bridge_near,
		build_map = rivet_top.build_map,
		map_rays = rivet_top.map_rays,
		ground_under = rivet_top.ground_under,
	},
	["near"] = {
		track_bodies = rivet_top.track_bodies,
		bodies_near = rivet_top.bodies_near,
		watchers = rivet_top.watchers,
		remember = rivet_top.remember,
		seen_at = rivet_top.seen_at,
	},
	["ranks"] = {
		credit = rivet_top.credit,
	},
	["controls"] = {},
	["trucks"] = {
		drive = rivet_top.drive,
		settle = rivet_top.settle,
		truck_of = rivet_top.truck_of,
		truck_near = rivet_top.truck_near,
		take_supply = rivet_top.take_supply,
		park_trucks = rivet_top.park_trucks,
		step_trucks = rivet_top.step_trucks,
		send_trucks = rivet_top.send_trucks,
		ride = rivet_top.ride,
		get_out = rivet_top.get_out,
		leave_trucks = rivet_top.leave_trucks,
		load_or_unload = rivet_top.load_or_unload,
	},
	["bases"] = {
		radios_of = rivet_top.radios_of,
		radio_by_id = rivet_top.radio_by_id,
		radio_refused = rivet_top.radio_refused,
		fill_radio = rivet_top.fill_radio,
		radio_near = rivet_top.radio_near,
		piece_near = rivet_top.piece_near,
		dig = rivet_top.dig,
		resupply = rivet_top.resupply,
		overrun_radios = rivet_top.overrun_radios,
		clear_bases = rivet_top.clear_bases,
		Kind = {
			Sandbags = 0,
			Wall = 1,
			Ammo = 2,
			cost = rivet_top.Kind_cost,
			work = rivet_top.Kind_work,
			size = rivet_top.Kind_size,
		},
	},
	["squads"] = {
		squad_of = rivet_top.squad_of,
		send_squads = rivet_top.send_squads,
		leave_squad = rivet_top.leave_squad,
		overrun_rallies = rivet_top.overrun_rallies,
		rally_spot = rivet_top.rally_spot,
		send_teams = rivet_top.send_teams,
	},
	["front"] = {
		tickets_of = rivet_top.tickets_of,
		lose_tickets = rivet_top.lose_tickets,
		push_points = rivet_top.push_points,
		start_match = rivet_top.start_match,
	},
	["wounds"] = {
		hurt = rivet_top.hurt,
		die = rivet_top.die,
		bleed = rivet_top.bleed,
		work_pressed = rivet_top.work_pressed,
		work_released = rivet_top.work_released,
		bandage_pressed = rivet_top.bandage_pressed,
		bandage_released = rivet_top.bandage_released,
		work_on = rivet_top.work_on,
	},
	["guns"] = {
		step_rounds = rivet_top.step_rounds,
		settle_reload = rivet_top.settle_reload,
	},
	["army"] = {
		team_of = rivet_top.team_of,
		army = rivet_top.army,
		smaller_side = rivet_top.smaller_side,
		body_of = rivet_top.body_of,
		alive = rivet_top.alive,
		fighting = rivet_top.fighting,
		to_deploy = rivet_top.to_deploy,
		equip = rivet_top.equip,
		go_down = rivet_top.go_down,
		stand_up = rivet_top.stand_up,
		enlist = rivet_top.enlist,
		Life = {
			Waiting = 0,
			Alive = 1,
			Down = 2,
		},
		Spawn = {
			Main = 0,
			Rally = 1,
			Radio = 2,
		},
		Doing = {
			Nothing = 0,
			Reviving = 1,
			Bandaging = 2,
			Digging = 3,
		},
	},
	["spawns"] = {
		spawn_wave = rivet_top.spawn_wave,
	},
	["screen"] = {
		bearing = rivet_top.bearing,
		off_heading = rivet_top.off_heading,
	},
}
