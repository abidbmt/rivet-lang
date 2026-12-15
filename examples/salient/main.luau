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
	local map, files, shift = "1 0 3099 1090 3112 0 3198 1107 3202 3008 3226 0 3228 1795 3238 2398 3246 3832 3262 3843 3274 6 3275 11 3276 12 3277 11 3278 13 3279 11 3280 6 3283 19 3284 20 3285 19 3286 21 3287 19 3288 6 3290 26 3291 33 3292 34 3293 33 3294 35 3295 33 3296 36 3297 33 3298 37 3299 33 3300 26 3302 43 3303 53 3304 43 3306 59 3307 68 3308 69 3309 68 3310 70 3311 68 3312 71 3313 68 3314 72 3315 68 3316 59 3319 78 3320 79 3321 78 3322 80 3323 78 3324 81 3325 78 3326 59 3329 86 3330 59 3333 90 3334 59 3337 94 3338 95 3339 94 3340 96 3341 94 3342 97 3343 94 3344 98 3345 94 3346 99 3347 94 3348 100 3349 94 3350 59 3352 106 3353 112 3354 113 3355 112 3356 114 3357 112 3358 115 3359 112 3360 106 3362 153 3363 154 3364 155 3365 154 3367 159 3368 160 3369 161 3370 162 3372 164 3373 165 3374 166 3375 167 3376 168 3379 171 3380 168 3382 175 3383 176 3384 177 3385 178 3386 179 3387 180 3388 181 3389 182 3391 184 3396 185 3397 186 3398 187 3401 190 3404 193 3405 194 3406 195 3407 196 3409 198 3410 199 3414 203 3415 199 3417 207 3418 208 3419 209 3422 216 3423 209 3425 224 3426 225 3427 224 3429 229 3430 235 3431 229 3433 239 3434 240 3436 242 3437 243 3438 244 3441 246 3444 248 3449 252 3450 248 3452 256 3453 257 3454 258 3457 261 3459 263 3460 264 3463 267 3464 264 3466 271 3467 272 3468 273 3469 274 3470 273 3472 285 3473 286 3474 287 3475 288 3476 289 3479 291 3480 292 3482 293 3485 296 3486 297 3488 298 3491 301 3492 302 3494 303 3497 306 3498 307 3500 308 3503 311 3504 308 3506 314 3507 320 3511 321 3512 320 3513 322 3514 320 3515 314 3517 328 3518 329 3519 330 3522 333 3523 334 3526 337 3527 338 3530 341 3531 342 3541 343 3545 347 3546 348 3549 351 3550 348 3552 361 3553 362 3554 363 3557 366 3568 363 3570 370 3571 381 3574 382 3575 381 3576 383 3577 381 3578 384 3579 381 3580 385 3581 381 3582 386 3583 381 3584 387 3585 381 3587 388 3588 381 3589 389 3590 381 3591 370 3593 394 3595 396 3596 397 3597 398 3599 400 3604 401 3605 402 3609 405 3610 402 3612 507 3613 508 3614 509 3615 510 3616 511 3617 512 3618 513 3619 514 3620 515 3621 516 3622 517 3623 518 3624 519 3625 520 3626 521 3627 522 3628 523 3629 524 3631 526 3632 527 3633 528 3634 527 3635 529 3636 527 3637 526 3639 533 3640 534 3641 535 3642 534 3643 536 3644 534 3645 533 3647 540 3648 541 3649 540 3651 559 3652 560 3653 561 3654 560 3655 562 3656 560 3657 563 3658 560 3659 564 3660 560 3661 565 3662 560 3663 559 3665 569 3666 570 3667 571 3668 570 3669 572 3670 570 3671 569 3673 576 3674 577 3675 578 3676 577 3677 579 3678 577 3679 576 3681 583 3682 584 3683 585 3684 584 3686 588 3687 589 3688 588 3690 593 3691 594 3693 596 3694 597 3697 600 3698 601 3699 600 3701 605 3702 606 3703 607 3705 609 3706 610 3707 611 3708 613 3712 614 3716 618 3717 614 3719 621 3720 622 3731 621 3733 626 3737 628 3738 629 3739 630 3740 631 3741 632 3742 633 3743 634 3744 635 3745 636 3746 637 3747 638 3748 629 3749 628 3751 643 3752 644 3753 646 3754 647 3755 648 3756 649 3757 650 3758 651 3759 652 3760 653 3761 646 3762 644 3764 657 3765 660 3767 662 3768 663 3770 665 3771 666 3772 667 3774 669 3775 670 3776 671 3778 673 3784 679 3785 683 3786 685 3787 687 3789 689 3791 690 3792 691 3793 692 3794 693 3795 694 3796 695 3797 696 3798 697 3799 698 3800 699 3801 689 3803 702 3804 703 3805 704 3806 705 3810 710 3811 714 3812 715 3813 716 3814 717 3815 718 3818 721 3819 722 3821 724 3822 725 3823 726 3824 727 3825 728 3827 730 3829 731 3830 732 3831 733 3832 734 3833 735 3834 736 3835 737 3836 738 3837 730 3841 744 3842 745 3843 746 3844 750 3846 751 3848 752 3849 753 3850 754 3851 756 3852 757 3853 758 3854 759 3855 763 3856 764 3857 765 3858 766 3859 767 3860 750 3861 770 3862 750 3864 773 3865 774 3866 776 3870 777 3872 778 3873 779 3874 780 3875 781 3879 784 3880 785 3883 776 3887 790 3888 791 3889 792 3890 793 3894 797 3895 793 3897 800 3898 801 3900 811 3901 812 3902 813 3904 815 3905 816 3908 819 3909 820 3911 822 3913 823 3914 824 3915 825 3916 826 3917 827 3918 828 3919 829 3920 830 3921 831 3922 822 3927 837 3928 838 3929 840 3930 841 3931 845 3932 846 3934 849 3939 856 3942 859 3945 862 3946 863 3947 864 3948 865 3950 867 3955 868 3959 877 3960 878 3961 879 3962 880 3963 881 3964 882 3965 883 3966 884 3967 885 3969 887 3970 888 3971 889 3972 891 3973 893 3974 894 3975 895 3976 896 3977 897 3978 898 3979 899 3980 891 3983 905 3984 906 3985 907 3986 908 3987 909 3990 913 3991 914 3992 915 3993 916 3994 917 3995 916 3997 937 3998 938 4004 939 4005 938 4007 965 4009 967 4010 968 4013 969 4016 970 4017 969 4019 974 4020 975 4021 976 4023 978 4024 979 4030 981 4031 982 4034 985 4047 986 4048 987 4050 988 4051 989 4053 991 4056 992 4058 994 4063 1000 4064 1001 4065 1002 4068 1003 4070 1005 4071 1006 4072 1007 4078 1009 4079 1010 4085 1011 4086 1013 4090 1014 4096 1020 4097 1014 4099 1025 4100 1026 4101 1025 4103 1029 4104 1030 4107 1031 4109 1033 4114 1036 4117 1041 4118 1042 4119 1043 4121 1045 4122 1046 4125 1047 4128 1048 4129 1049 4132 1052 4135 1054 4138 1055 4139 1056 4142 1059 4144 1052 4147 1063 4153 1064 4159 1065 4161 1066 4162 1067 4163 1068 4164 1069 4165 1070 4166 1069 4168 1090 4169 1102 4170 1090 4182 1100 4195 1107 4205 1108 4218 1113 4219 1114 4225 1115 4226 1116 4228 1118 4231 1119 4235 1122 4238 1123 4240 1124 4242 1125 4245 1126 4247 1127 4252 1224 4254 1227 4255 1228 4256 1229 4258 1231 4259 1232 4261 1234 4263 1236 4266 1239 4267 1240 4268 1241 4269 1242 4270 1241 4272 1246 4273 1247 4275 1249 4278 1250 4279 1251 4281 1253 4282 1254 4286 1258 4292 1259 4293 1258 4295 1262 4296 1263 4307 1262 4309 1266 4310 1267 4321 1266 4323 1270 4324 1271 4327 1272 4330 1275 4331 1276 4332 1275 4334 1279 4335 1280 4336 1281 4338 1283 4339 1284 4340 1285 4342 1287 4343 1288 4344 1289 4346 1291 4347 1292 4348 1293 4349 1294 4354 1299 4355 1300 4357 1302 4358 1303 4360 1305 4361 1306 4362 1308 4365 1309 4368 1312 4370 1313 4371 1314 4372 1315 4377 1320 4378 1321 4379 1320 4381 1335 4382 1336 4383 1337 4385 1339 4386 1340 4388 1342 4389 1343 4390 1345 4393 1346 4395 1348 4400 1353 4401 1354 4407 1355 4408 1357 4426 1358 4429 1359 4433 1363 4450 1364 4455 1370 4456 1371 4462 1373 4463 1374 4466 1377 4469 1378 4470 1379 4473 1382 4486 1384 4487 1382 4489 1386 4490 1387 4491 1388 4493 1390 4496 1393 4500 1396 4501 1397 4502 1398 4503 1399 4506 1402 4524 1403 4530 1404 4532 1405 4534 1407 4537 1408 4541 1413 4542 1414 4543 1415 4544 1416 4549 1421 4550 1423 4556 1424 4562 1426 4563 1427 4567 1422 4583 1432 4584 1433 4600 1435 4601 1436 4602 1437 4605 1440 4606 1441 4607 1442 4610 1445 4616 1447 4619 1448 4622 1451 4623 1452 4624 1453 4625 1454 4626 1455 4627 1454 4629 1637 4630 1643 4631 1644 4632 1643 4633 1645 4634 1643 4635 1646 4636 1643 4637 1637 4640 1652 4641 1653 4642 1652 4643 1654 4644 1652 4645 1655 4646 1652 4647 1637 4650 1660 4651 1661 4652 1660 4653 1662 4654 1660 4655 1663 4656 1660 4657 1637 4659 1683 4660 1684 4662 1686 4663 1687 4664 1688 4668 1692 4669 1688 4671 1695 4672 1696 4691 1695 4693 1699 4695 1702 4696 1703 4697 1704 4700 1707 4710 1708 4713 1711 4714 1708 4716 1714 4717 1716 4723 1718 4724 1719 4727 1722 4730 1715 4742 1726 4743 1727 4755 1728 4758 1731 4764 1733 4765 1734 4768 1737 4769 1739 4770 1741 4771 1742 4773 1743 4779 1744 4784 1745 4785 1746 4786 1747 4787 1739 4788 1752 4789 1753 4790 1752 4792 1757 4793 1758 4795 1759 4796 1760 4797 1761 4798 1760 4800 1764 4801 1765 4812 1764 4814 1769 4848 1771 4854 1773 4855 1774 4858 1777 4861 1778 4865 1770 4868 1783 4869 1784 4875 1786 4878 1787 4881 1790 4882 1791 4883 1793 4884 1795 4885 1796 4886 1797 4887 1798 4888 1799 4889 1800 4890 1801 4891 1802 4892 1803 4893 1793 4894 1809 4895 1793 4897 1812 4898 1813 4902 1814 4903 1815 4907 1819 4908 1815 4910 1823 4911 1824 4917 1825 4919 1827 4920 1828 4923 1831 4925 1833 4926 1834 4929 1837 4930 1838 4931 1839 4932 1838 4934 1843 4935 1845 4941 1846 4943 1848 4944 1849 4947 1852 4948 1854 4949 1856 4950 1857 4952 1858 4957 1859 4958 1860 4959 1861 4960 1862 4961 1854 4964 1844 4976 1869 4977 1870 4980 1872 4981 1873 4984 1876 4985 1877 4986 1878 4989 1881 4990 1882 4991 1883 4992 1884 4994 1886 4995 1887 4998 1890 5002 1894 5005 1895 5008 1896 5009 1897 5010 1898 5013 1901 5016 1904 5017 1901 5019 1907 5020 1908 5023 1909 5027 1913 5028 1914 5029 1915 5031 1916 5072 1917 5113 1919 5114 1920 5116 1922 5117 1923 5118 1924 5121 1927 5124 1930 5129 1936 5130 1937 5131 1938 5134 1941 5135 1942 5138 1945 5139 1946 5143 2014 5144 2015 5146 2017 5147 2018 5160 2019 5171 2018 5173 2022 5174 2023 5176 2025 5177 2026 5178 2027 5198 2031 5199 2027 5201 2035 5202 2036 5237 2035 5239 2045 5241 2048 5242 2049 5243 2050 5247 2054 5248 2055 5249 2056 5250 2057 5251 2058 5253 2060 5254 2061 5260 2063 5261 2064 5262 2065 5267 2070 5270 2079 5271 2080 5274 2081 5275 2082 5279 2086 5280 2082 5282 2089 5283 2090 5289 2091 5308 2095 5309 2096 5315 2097 5321 2098 5323 2100 5326 2101 5330 2104 5349 2106 5350 2107 5352 2109 5354 2111 5357 2112 5361 2115 5364 2118 5367 2121 5368 2123 5374 2124 5375 2125 5376 2126 5377 2127 5378 2128 5380 2129 5382 2130 5385 2122 5401 2133 5424 2135 5430 2136 5446 2138 5447 2139 5450 2142 5452 2144 5453 2145 5457 2148 5458 2149 5460 2150 5463 2134 5466 2153 5467 2155 5470 2154 5482 2159 5504 2161 5510 2163 5511 2164 5514 2167 5517 2168 5518 2169 5521 2172 5522 2173 5525 2176 5527 2177 5530 2160 5533 2181 5534 2183 5540 2184 5546 2185 5548 2187 5549 2188 5552 2191 5553 2192 5554 2193 5557 2196 5559 2197 5584 2199 5585 2200 5586 2201 5589 2204 5600 2208 5601 2209 5602 2210 5605 2213 5611 2214 5612 2216 5613 2218 5614 2219 5616 2220 5622 2221 5627 2222 5628 2223 5629 2224 5630 2225 5631 2216 5633 2231 5634 2232 5638 2182 5650 2237 5651 2239 5657 2241 5658 2242 5662 2238 5678 2247 5679 2248 5680 2249 5681 2250 5683 2251 5724 2252 5765 2254 5766 2255 5771 2260 5772 2261 5773 2262 5774 2263 5778 2267 5779 2263 5781 2270 5782 2271 5790 2272 5791 2271 5804 2270 5806 2280 5807 2281 5808 2282 5809 2283 5811 2285 5812 2286 5818 2287 5819 2289 5823 2290 5826 2292 5827 2294 5828 2292 5849 2289 5850 2306 5851 2289 5853 2309 5857 2328 5859 2329 5861 2330 5863 2331 5865 2332 5868 2335 5869 2336 5872 2337 5878 2338 5879 2337 5893 2335 5895 2342 5896 2343 5897 2344 5898 2343 5899 2345 5900 2343 5901 2342 5903 2349 5904 2350 5905 2351 5908 2352 5913 2356 5914 2357 5915 2358 5916 2359 5921 2365 5922 2366 5923 2367 5926 2370 5935 2372 5936 2373 5937 2374 5938 2375 5939 2377 5940 2386 5942 2388 5943 2389 5944 2390 5948 2394 5953 2397 5954 2398 5955 2399 5958 2402 5959 2403 5961 2405 5962 2406 5967 2412 5968 2413 5970 2415 5971 2416 5975 2420 5976 2421 5978 2422 5979 2424 5982 2425 5984 2427 5987 2430 5988 2431 5994 2432 5995 2434 6005 2435 6010 2441 6011 2442 6013 2443 6015 2444 6017 2445 6019 2446 6022 2448 6023 2449 6026 2452 6029 2454 6030 2455 6036 2457 6039 2458 6044 2462 6046 2463 6050 2476 6051 2477 6057 2479 6058 2480 6061 2483 6063 2484 6066 2486 6067 2487 6068 2488 6069 2489 6070 2490 6074 2495 6075 2496 6081 2498 6084 2499 6087 2500 6090 2503 6092 2504 6094 2505 6096 2506 6097 2507 6100 2510 6101 2512 6111 2513 6115 2511 6127 2518 6128 2519 6130 2521 6131 2522 6137 2524 6140 2525 6143 2527 6144 2528 6147 2531 6152 2536 6153 2537 6155 2538 6157 2539 6160 2543 6161 2544 6164 2545 6170 2546 6171 2545 6184 2543 6186 2551 6187 2552 6193 2554 6194 2555 6197 2558 6198 2559 6201 2560 6202 2561 6206 2565 6207 2566 6208 2567 6211 2570 6212 2571 6215 2574 6216 2575 6220 2579 6221 2580 6227 2582 6228 2583 6232 2587 6233 2588 6239 2590 6240 2591 6244 2595 6245 2596 6251 2598 6252 2599 6256 2605 6257 2606 6259 2608 6260 2609 6266 2610 6268 2612 6269 2613 6270 2614 6273 2617 6277 2620 6283 2621 6285 2623 6286 2624 6288 2626 6289 2627 6290 2628 6291 2629 6294 2633 6295 2634 6297 2635 6299 2636 6300 2637 6303 2641 6304 2642 6305 2643 6307 2645 6314 2686 6315 2687 6317 2691 6326 2692 6327 2693 6328 2694 6329 2695 6330 2696 6331 2697 6332 2698 6334 2700 6335 2701 6341 2703 6342 2704 6345 2707 6351 2709 6355 2710 6361 2712 6362 2713 6363 2714 6364 2715 6369 2720 6372 2721 6373 2722 6374 2723 6375 2725 6377 2727 6378 2728 6379 225 6380 2728 6381 2729 6382 2730 6385 2731 6388 2734 6391 2737 6392 2738 6393 2739 6396 2742 6397 2743 6398 2744 6401 2748 6402 2749 6404 2751 6405 2752 6407 2754 6414 2755 6420 2759 6421 2760 6427 2762 6430 2763 6431 2764 6436 2770 6437 2771 6438 2772 6440 2773 6442 2774 6447 2780 6448 2782 6454 2783 6455 2784 6457 2786 6458 2787 6461 2790 6462 2791 6465 2794 6478 2796 6479 2797 6482 2800 6483 2801 6484 2802 6486 2803 6487 2804 6488 2805 6489 2807 6491 2816 6493 2818 6494 2819 6495 2820 6503 2824 6505 2826 6506 2827 6507 2828 6511 2781 6535 2832 6536 2834 6542 2835 6544 2837 6545 2838 6548 2841 6550 2842 6553 2833 6564 3039 6565 3040 6566 3041 6567 3042 6568 3043 6569 3046 6570 3047 6571 3048 6572 3049 6573 3050 6575 3053 6576 3054 6577 3055 6578 3054 6579 3056 6580 3054 6581 3053 6583 3061 6584 3062 6611 3061 6613 3066 6614 3067 6615 3066 6617 3071 6618 3072 6624 3074 6625 3075 6628 3078 6629 3075 6631 3081 6632 3082 6642 3081 6644 3086 6645 3087 6648 3088 6654 3089 6655 3088 6669 3086 6671 3094 6672 3095 6678 3097 6681 3098 6682 3099 6683 3100 6684 3101 6688 3106 6689 3107 6691 3108 6693 3109 6695 3110 6697 3111 6699 3112 6701 3113 6703 3114 6705 3115 6708 3119 6709 3120 6715 3122 6718 3124 6720 3125 6722 3126 6724 3127 6726 3128 6728 3129 6729 3131 6732 3132 6733 3133 6739 3140 6740 3141 6746 3143 6749 3145 6751 3146 6753 3148 6756 3149 6757 3150 6763 3158 6764 3159 6770 3160 6773 3161 6775 3163 6776 3164 6782 3165 6788 3168 6791 3169 6796 3173 6799 3176 6802 3177 6806 3182 6807 3184 6813 3185 6815 3187 6816 3188 6819 3191 6822 3192 6827 3196 6828 3197 6831 3198 6833 3199 6835 3200 6836 3201 6839 3183 6850 3217 6853 3220 6854 3221 6857 3223 6858 3224 6859 3223 6860 3226 6861 3223 6862 3228 6868 3230 6871 3231 6874 3234 6875 3235 6876 3234 6877 3220 6879 3240 6881 3242 6882 3243 6885 3245 6886 3246 6892 3248 6893 3249 6896 3252 6899 3254 6905 3255 6907 3257 6910 3258 6924 3259 6925 3260 6927 3262 6930 3265 6936 3271 6971 3273 6977 3275 6978 3276 6981 3279 6983 3280 6985 3281 6989 3272 6992 3284 6993 3286 6996 3287 7001 3285 7013 3325 7014 3326 7015 3327 7018 3328 7032 3329 7033 3330 7036 3333 7037 3334 7038 3333 7040 3338 7041 3339 7042 3340 7043 3339 7045 3600 7046 3601 7047 3600 7049 3610 7050 3611 7051 3612 7052 3613 7055 3614 7058 3617 7061 3614 7063 3622 7064 3623 7065 3624 7068 3623 7070 3628 7071 3629 7072 3628 7074 3654 7075 3655 7076 3654 7078 3659 7079 3660 7081 3662 7082 3663 7085 3666 7086 3663 7088 3670 7089 3671 7090 3670 7092 4245 7093 4246 7094 4247 7097 4250 7098 4251 7099 4252 7101 4254 7102 4255 7103 4256 7104 4257 7109 4275 7110 4276 7111 4277 7112 4278 7113 4279 7115 4281 7116 4282 7119 4285 7120 4286 7121 4287 7124 4290 7125 4291 7128 4294 7129 4295 7132 4298 7133 4299 7136 4302 7137 4303 7140 4306 7141 4307 7144 4311 7145 4312 7146 4313 7147 4314 7150 4317 7151 4318 7156 4321 7157 4322 7159 4324 7160 4325 7172 4329 7173 4330 7174 4331 7179 4334 7180 4335 7181 4336 7182 4337 7187 4341 7188 4342 7190 4344 7191 4345 7192 4346 7193 4347 7194 4348 7199 0", {"rules.rivet", 0, "look.rivet", 504, "map.rivet", 542, "near.rivet", 954, "ranks.rivet", 1086, "controls.rivet", 1130, "rivet/note.rivet", 1163, "trucks.rivet", 1177, "bases.rivet", 1619, "squads.rivet", 1956, "front.rivet", 2318, "wounds.rivet", 2465, "guns.rivet", 2651, "army.rivet", 2971, "spawns.rivet", 3208, "played.rivet", 3308, "rivet/time.rivet", 3598, "screen.rivet", 3630, "rivet/prelude.rivet", 4238, "main.rivet", 4260}, debug.info(1, "l") - 17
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
		rivet_show(rivet_shows[19])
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

		rivet_follow(_18, _19, rivet_shows[17])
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

		rivet_follow(_21, _22, rivet_shows[18])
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
	rivet_show(rivet_shows[17])
	local score: {any}? = Score.of[player]

	if score ~= nil then
		score.xp += earned
		rivet_show(rivet_shows[18])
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

	rivet_follow(_51, _52, rivet_shows[19])

	local function _53()
		_51.Color = rivet_top.side_color(soldier.side)
	end

	rivet_follow(_51, _53, rivet_shows[27])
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

	rivet_follow(_57, _58, rivet_shows[19])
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
	local soldier_role_: number = soldier.role
	soldier.magazines = rivet_top.Gun_spec(rivet_top.Role_gun(soldier_role_)).spares
	rivet_dirty(Soldier, soldier)
	soldier.bandages = rivet_top.Role_bandages(soldier_role_)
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
	local soldier_role__: number = soldier.role

	if soldier_role__ == 5 or soldier_role__ ~= 0 and not rivet_top.role_free(rivet_top.roles_in(squad, player), soldier_role__) then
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

	rivet_follow(_108, _109, rivet_shows[19])

	local function _110()
		_108.Color = rivet_top.side_color(soldier.side)
	end

	rivet_follow(_108, _110, rivet_shows[27])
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
	rivet_show(rivet_shows[18])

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
	local soldier_role___: number = soldier.role
	local spec: {any} = rivet_top.Gun_spec(rivet_top.Role_gun(soldier_role___))
	soldier.rounds = spec.magazine
	rivet_dirty(Soldier, soldier)
	soldier.magazines = spec.spares
	rivet_dirty(Soldier, soldier)
	soldier.reloading = false
	rivet_dirty(Soldier, soldier)
	soldier.bandages = rivet_top.Role_bandages(soldier_role___)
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
	rivet_show(rivet_shows[27])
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
	rivet_show(rivet_shows[27])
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
	rivet_show(rivet_shows[27])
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
	;(rivet_as_kids(player.Character, rivet_kids_Character, false) or error("`player.Character` is nil")):PivotTo(CFrame.new(at + Vector3.new(0, 3, 0)))
end

@native function rivet_top.chest(player)
	return rivet_child_sure(rivet_as_kids(player.Character, rivet_kids_Character, false) or error("`player.Character` is nil"), "HumanoidRootPart").Position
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
