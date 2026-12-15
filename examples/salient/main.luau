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
	local map, files, shift = "1 0 3100 1102 3113 0 3199 1119 3203 3036 3227 0 3229 1805 3239 2387 3247 3569 3263 3580 3275 6 3276 11 3277 12 3278 11 3279 13 3280 11 3281 6 3284 19 3285 20 3286 19 3287 21 3288 19 3289 6 3292 26 3293 6 3295 30 3296 37 3297 38 3298 37 3299 39 3300 37 3301 40 3302 37 3303 41 3304 37 3305 30 3307 47 3308 57 3309 47 3311 63 3312 72 3313 73 3314 72 3315 74 3316 72 3317 75 3318 72 3319 76 3320 72 3321 63 3324 82 3325 83 3326 82 3327 84 3328 82 3329 85 3330 82 3331 63 3334 90 3335 63 3338 94 3339 63 3342 98 3343 99 3344 98 3345 100 3346 98 3347 101 3348 98 3349 102 3350 98 3351 103 3352 98 3353 104 3354 98 3355 63 3358 109 3359 63 3361 114 3362 120 3363 121 3364 120 3365 122 3366 120 3367 123 3368 120 3369 114 3371 161 3372 162 3373 163 3374 162 3376 167 3377 168 3378 169 3379 170 3381 172 3382 173 3383 174 3384 175 3385 176 3388 179 3389 176 3391 183 3392 184 3393 185 3394 186 3395 187 3396 188 3397 189 3398 190 3400 192 3405 193 3406 194 3407 195 3410 198 3413 201 3414 202 3415 203 3416 204 3418 206 3419 207 3423 211 3424 207 3426 215 3427 216 3428 217 3431 224 3432 217 3434 232 3435 233 3438 232 3440 237 3441 243 3442 237 3444 247 3445 248 3447 250 3448 251 3449 252 3452 254 3455 256 3460 260 3461 256 3463 264 3464 265 3465 266 3468 269 3470 271 3471 272 3474 275 3475 272 3477 279 3478 280 3479 281 3480 282 3481 281 3483 293 3484 294 3485 295 3486 296 3487 297 3490 299 3491 300 3493 301 3496 304 3497 305 3499 306 3502 309 3503 310 3505 311 3508 314 3509 315 3511 316 3514 319 3515 316 3517 322 3518 328 3522 329 3523 328 3524 330 3525 328 3526 322 3528 336 3529 337 3530 338 3533 341 3534 342 3537 345 3538 346 3541 349 3542 350 3552 351 3556 355 3557 356 3560 359 3561 356 3563 369 3564 370 3565 371 3568 374 3579 371 3581 378 3582 389 3585 390 3586 389 3587 391 3588 389 3589 392 3590 389 3591 393 3592 389 3593 394 3594 389 3595 395 3596 389 3598 396 3599 389 3600 397 3601 389 3602 378 3604 402 3606 404 3607 405 3608 406 3610 408 3615 409 3616 410 3620 413 3621 410 3623 515 3624 516 3625 517 3626 518 3627 519 3628 520 3629 521 3630 522 3631 523 3632 524 3633 525 3634 526 3635 527 3636 528 3637 529 3638 530 3639 531 3640 532 3642 534 3643 535 3644 536 3645 535 3646 537 3647 535 3648 534 3650 541 3651 542 3652 543 3653 542 3654 544 3655 542 3656 541 3658 548 3659 549 3660 548 3662 567 3663 568 3664 569 3665 568 3666 570 3667 568 3668 571 3669 568 3670 572 3671 568 3672 573 3673 568 3674 567 3676 577 3677 578 3678 579 3679 578 3680 580 3681 578 3682 577 3684 584 3685 585 3686 586 3687 585 3688 587 3689 585 3690 584 3692 591 3693 592 3694 593 3695 592 3697 596 3698 597 3699 596 3701 601 3702 602 3704 604 3705 605 3708 608 3709 609 3710 608 3712 613 3713 614 3714 615 3716 617 3717 618 3718 619 3719 621 3723 622 3727 626 3728 622 3730 629 3731 630 3742 629 3744 634 3748 636 3749 637 3750 638 3751 639 3752 640 3753 641 3754 642 3755 643 3756 644 3757 645 3758 646 3759 637 3760 636 3762 651 3763 652 3766 653 3767 654 3770 656 3771 657 3772 658 3773 659 3774 660 3775 661 3776 662 3777 663 3778 656 3779 654 3781 667 3782 670 3784 672 3785 673 3787 675 3788 676 3789 677 3791 679 3792 680 3793 681 3795 683 3801 689 3802 693 3803 695 3804 704 3806 713 3808 714 3809 715 3810 716 3811 717 3812 718 3813 719 3814 720 3815 721 3816 722 3817 723 3818 713 3820 726 3821 727 3822 728 3823 729 3827 734 3828 738 3829 739 3830 740 3831 741 3832 742 3835 745 3836 746 3838 748 3839 749 3840 750 3841 751 3842 752 3844 754 3846 755 3847 756 3848 757 3849 758 3850 759 3851 760 3852 761 3853 762 3854 754 3858 768 3859 769 3860 770 3861 774 3863 775 3865 776 3866 777 3867 778 3868 780 3869 781 3870 782 3871 783 3872 787 3873 788 3874 789 3875 790 3876 791 3877 774 3878 794 3879 774 3881 797 3882 798 3883 800 3887 801 3889 802 3890 803 3891 804 3892 805 3896 808 3897 809 3900 800 3904 814 3905 815 3906 816 3907 817 3911 821 3912 817 3914 824 3915 825 3917 835 3918 836 3919 837 3921 839 3922 840 3925 843 3926 844 3928 846 3930 847 3931 848 3932 849 3933 850 3934 851 3935 852 3936 853 3937 854 3938 855 3939 846 3944 861 3945 862 3946 864 3947 865 3949 867 3954 868 3957 871 3960 874 3961 875 3962 876 3963 877 3965 879 3970 880 3974 889 3975 890 3976 891 3977 892 3978 893 3979 894 3980 895 3981 896 3982 897 3984 899 3985 900 3986 901 3987 903 3988 905 3989 906 3990 907 3991 908 3992 909 3993 910 3994 911 3995 903 3998 917 3999 918 4000 919 4001 920 4002 921 4005 925 4006 926 4007 927 4008 928 4009 929 4010 928 4012 949 4013 950 4019 951 4020 950 4022 977 4024 979 4025 980 4028 981 4031 982 4032 981 4034 986 4035 987 4036 988 4038 990 4039 991 4045 993 4046 994 4049 997 4062 998 4063 999 4065 1000 4066 1001 4068 1003 4071 1004 4073 1006 4078 1012 4079 1013 4080 1014 4083 1015 4085 1017 4086 1018 4087 1019 4093 1021 4094 1022 4100 1023 4101 1025 4105 1026 4111 1032 4112 1026 4114 1037 4115 1038 4116 1037 4118 1041 4119 1042 4122 1043 4124 1045 4129 1048 4132 1053 4133 1054 4134 1055 4136 1057 4137 1058 4140 1059 4143 1060 4144 1061 4147 1064 4150 1066 4153 1067 4154 1068 4157 1071 4159 1064 4162 1075 4168 1076 4174 1077 4176 1078 4177 1079 4178 1080 4179 1081 4180 1082 4181 1081 4183 1102 4184 1114 4185 1102 4197 1112 4210 1119 4220 1120 4233 1125 4234 1126 4240 1127 4241 1128 4243 1130 4246 1131 4250 1134 4253 1135 4255 1136 4257 1137 4260 1138 4262 1139 4267 1236 4269 1239 4270 1240 4271 1241 4273 1243 4274 1244 4276 1246 4278 1248 4281 1251 4282 1252 4283 1253 4284 1254 4285 1253 4287 1258 4288 1259 4290 1261 4293 1262 4294 1263 4296 1265 4297 1266 4301 1270 4307 1271 4308 1270 4310 1274 4311 1275 4322 1274 4324 1278 4325 1279 4336 1278 4338 1282 4339 1283 4342 1284 4345 1287 4346 1288 4347 1287 4349 1291 4350 1292 4352 1294 4353 1295 4354 1296 4356 1298 4357 1299 4358 1300 4360 1302 4361 1303 4362 1304 4363 1305 4368 1310 4369 1311 4371 1313 4372 1314 4374 1316 4375 1317 4376 1319 4379 1320 4382 1323 4384 1324 4385 1325 4386 1326 4391 1331 4392 1332 4393 1331 4395 1344 4396 1345 4398 1347 4399 1348 4401 1350 4402 1351 4403 1353 4406 1354 4408 1356 4413 1361 4414 1362 4420 1363 4421 1365 4439 1366 4442 1367 4446 1371 4450 1376 4451 1377 4457 1379 4458 1380 4461 1383 4464 1384 4465 1385 4468 1388 4481 1390 4482 1388 4484 1392 4485 1393 4486 1394 4488 1396 4491 1399 4495 1402 4496 1403 4497 1404 4498 1405 4501 1408 4519 1409 4525 1410 4527 1411 4529 1413 4532 1414 4536 1419 4537 1420 4538 1421 4539 1422 4544 1427 4545 1429 4551 1430 4557 1432 4558 1433 4562 1428 4578 1438 4579 1439 4595 1441 4596 1442 4597 1443 4600 1446 4601 1447 4602 1448 4605 1451 4611 1453 4614 1454 4617 1457 4618 1458 4619 1459 4620 1460 4621 1461 4622 1460 4624 1643 4625 1649 4626 1650 4627 1649 4628 1651 4629 1649 4630 1652 4631 1649 4632 1643 4635 1658 4636 1659 4637 1658 4638 1660 4639 1658 4640 1661 4641 1658 4642 1643 4645 1666 4646 1667 4647 1666 4648 1668 4649 1666 4650 1669 4651 1666 4652 1643 4655 1674 4656 1643 4658 1693 4659 1694 4661 1696 4662 1697 4663 1698 4667 1702 4668 1698 4670 1705 4671 1706 4690 1705 4692 1709 4694 1712 4695 1713 4696 1714 4699 1717 4709 1718 4712 1721 4713 1718 4715 1724 4716 1726 4722 1728 4723 1729 4726 1732 4729 1725 4741 1736 4742 1737 4754 1738 4757 1741 4763 1743 4764 1744 4767 1747 4768 1749 4769 1751 4770 1752 4772 1753 4778 1754 4783 1755 4784 1756 4785 1757 4786 1749 4787 1762 4788 1763 4789 1762 4791 1767 4792 1768 4794 1769 4795 1770 4796 1771 4797 1770 4799 1774 4800 1775 4811 1774 4813 1779 4847 1781 4853 1783 4854 1784 4857 1787 4860 1788 4864 1780 4867 1793 4868 1794 4874 1796 4877 1797 4880 1800 4881 1801 4882 1803 4883 1805 4884 1806 4885 1807 4886 1808 4887 1809 4888 1810 4889 1811 4890 1812 4891 1813 4892 1803 4893 1819 4894 1803 4896 1822 4897 1823 4901 1824 4902 1825 4906 1829 4907 1825 4909 1833 4910 1834 4916 1835 4918 1837 4919 1838 4922 1841 4924 1843 4925 1844 4928 1847 4929 1848 4930 1849 4931 1848 4933 1853 4934 1855 4940 1856 4942 1858 4943 1859 4946 1862 4947 1864 4948 1866 4949 1867 4951 1868 4956 1869 4957 1870 4958 1871 4959 1872 4960 1864 4963 1854 4975 1879 4976 1880 4979 1882 4980 1883 4983 1886 4984 1887 4985 1888 4988 1891 4989 1892 4990 1893 4991 1894 4993 1896 4994 1897 4997 1900 5001 1904 5004 1905 5007 1906 5008 1907 5009 1908 5012 1911 5015 1914 5016 1911 5018 1917 5019 1918 5022 1919 5026 1923 5027 1924 5028 1925 5030 1926 5071 1927 5112 1929 5113 1930 5115 1932 5116 1933 5117 1934 5120 1937 5123 1940 5128 1946 5129 1947 5130 1948 5133 1951 5134 1952 5137 1955 5138 1956 5142 2024 5143 2025 5145 2027 5146 2028 5159 2029 5170 2028 5172 2032 5173 2033 5175 2035 5176 2036 5177 2037 5197 2041 5198 2037 5200 2045 5201 2046 5236 2045 5238 2055 5239 2056 5241 2058 5242 2059 5246 2069 5247 2070 5250 2071 5251 2072 5255 2076 5256 2072 5258 2079 5259 2080 5265 2081 5284 2085 5285 2086 5291 2087 5297 2088 5299 2090 5302 2091 5306 2094 5325 2096 5326 2097 5328 2099 5330 2101 5333 2102 5337 2105 5340 2108 5343 2111 5344 2113 5350 2114 5351 2115 5352 2116 5353 2117 5354 2118 5356 2119 5358 2120 5361 2112 5377 2123 5400 2125 5406 2126 5422 2128 5423 2129 5426 2132 5428 2134 5429 2135 5433 2138 5434 2139 5436 2140 5439 2124 5442 2143 5443 2145 5446 2144 5458 2149 5480 2151 5486 2153 5487 2154 5490 2157 5493 2158 5494 2159 5497 2162 5498 2163 5501 2166 5503 2167 5506 2150 5509 2171 5510 2173 5516 2174 5522 2175 5524 2177 5525 2178 5528 2181 5529 2182 5530 2183 5533 2186 5535 2187 5560 2189 5561 2190 5562 2191 5565 2194 5576 2198 5577 2199 5578 2200 5581 2203 5587 2204 5588 2206 5589 2208 5590 2209 5592 2210 5598 2211 5603 2212 5604 2213 5605 2214 5606 2215 5607 2206 5609 2221 5610 2222 5614 2172 5626 2227 5627 2229 5633 2231 5634 2232 5638 2228 5654 2237 5655 2238 5656 2239 5657 2240 5659 2241 5700 2242 5741 2244 5742 2245 5747 2250 5748 2251 5749 2252 5750 2253 5754 2257 5755 2253 5757 2260 5758 2261 5766 2262 5767 2261 5780 2260 5782 2270 5783 2271 5784 2272 5786 2274 5787 2275 5793 2276 5794 2278 5798 2279 5801 2281 5802 2283 5803 2281 5824 2278 5825 2295 5826 2278 5828 2298 5832 2317 5834 2318 5836 2319 5838 2320 5840 2321 5843 2324 5844 2325 5847 2326 5853 2327 5854 2326 5868 2324 5870 2331 5871 2332 5872 2333 5873 2332 5874 2334 5875 2332 5876 2331 5878 2338 5879 2339 5880 2340 5883 2341 5888 2345 5889 2346 5890 2347 5891 2348 5896 2354 5897 2355 5898 2356 5901 2359 5910 2361 5911 2362 5912 2363 5913 2364 5914 2366 5915 2375 5917 2377 5918 2378 5919 2379 5923 2383 5928 2386 5929 2387 5930 2388 5933 2391 5934 2392 5936 2394 5937 2395 5942 2401 5943 2402 5945 2404 5946 2405 5950 2409 5951 2410 5953 2411 5954 2413 5957 2414 5959 2416 5962 2419 5963 2420 5969 2421 5970 2423 5980 2424 5985 2430 5986 2431 5988 2432 5990 2433 5992 2434 5994 2435 5997 2437 5998 2438 6001 2441 6004 2443 6005 2444 6011 2446 6014 2447 6019 2451 6021 2452 6025 2457 6026 2458 6027 2459 6041 2460 6044 2508 6045 2509 6051 2511 6052 2512 6055 2515 6057 2516 6060 2518 6061 2519 6062 2520 6063 2521 6064 2522 6068 2527 6069 2528 6075 2530 6078 2531 6081 2532 6084 2535 6086 2536 6088 2537 6090 2538 6091 2539 6094 2542 6095 2544 6105 2545 6109 2543 6121 2550 6122 2551 6124 2553 6125 2554 6131 2556 6134 2557 6137 2559 6138 2560 6141 2563 6146 2568 6147 2569 6149 2570 6151 2571 6154 2575 6155 2576 6158 2577 6164 2578 6165 2577 6178 2575 6180 2583 6181 2584 6187 2586 6188 2587 6191 2590 6192 2591 6195 2592 6196 2593 6200 2597 6201 2598 6202 2599 6205 2602 6206 2603 6209 2606 6210 2607 6214 2611 6215 2612 6221 2614 6222 2615 6226 2619 6227 2620 6233 2622 6234 2623 6238 2627 6239 2628 6245 2630 6246 2631 6250 2637 6251 2638 6253 2640 6254 2641 6260 2642 6262 2644 6263 2645 6264 2646 6267 2649 6271 2652 6277 2653 6279 2655 6280 2656 6282 2658 6283 2659 6284 2660 6285 2661 6288 2665 6289 2666 6291 2667 6293 2668 6294 2669 6297 2673 6298 2674 6299 2675 6301 2677 6308 2718 6309 2719 6311 2723 6320 2724 6321 2725 6322 2726 6323 2727 6324 2728 6325 2729 6326 2730 6328 2732 6329 2733 6335 2735 6336 2736 6339 2739 6345 2741 6349 2742 6355 2744 6356 2745 6357 2746 6358 2747 6363 2752 6366 2753 6368 2755 6369 2756 6370 2757 6371 2758 6374 2759 6377 2762 6380 2765 6381 2766 6382 2767 6385 2770 6386 2771 6387 2772 6390 2776 6391 2777 6393 2779 6394 2780 6396 2782 6403 2783 6409 2787 6410 2788 6416 2790 6419 2791 6420 2792 6425 2798 6426 2799 6427 2800 6429 2801 6431 2802 6436 2808 6437 2810 6443 2811 6444 2812 6446 2814 6447 2815 6450 2818 6451 2819 6454 2822 6467 2824 6468 2825 6471 2828 6472 2829 6473 2830 6475 2831 6476 2832 6477 2833 6478 2835 6480 2844 6482 2846 6483 2847 6484 2848 6492 2852 6494 2854 6495 2855 6496 2856 6500 2809 6524 2860 6525 2862 6531 2863 6533 2865 6534 2866 6537 2869 6539 2870 6542 2861 6553 3066 6554 3067 6555 3068 6556 3069 6557 3070 6558 3073 6559 3074 6560 3075 6561 3076 6562 3077 6564 3080 6565 3081 6566 3082 6567 3081 6568 3083 6569 3081 6570 3080 6572 3088 6573 3089 6600 3088 6602 3093 6603 3094 6604 3093 6606 3098 6607 3099 6613 3101 6614 3102 6617 3105 6618 3102 6620 3108 6621 3109 6631 3108 6633 3113 6634 3114 6637 3115 6643 3116 6644 3115 6658 3113 6660 3121 6661 3122 6667 3124 6670 3125 6671 3126 6672 3127 6673 3128 6677 3133 6678 3134 6680 3135 6682 3136 6684 3137 6686 3138 6688 3139 6690 3140 6692 3141 6694 3142 6697 3146 6698 3147 6704 3149 6707 3151 6709 3152 6711 3153 6713 3154 6715 3155 6717 3156 6718 3158 6721 3159 6722 3160 6728 3167 6729 3168 6735 3170 6738 3172 6740 3173 6742 3175 6745 3176 6746 3177 6752 3185 6753 3186 6759 3187 6762 3188 6764 3190 6765 3191 6771 3192 6777 3195 6780 3196 6785 3200 6788 3203 6791 3204 6795 3209 6796 3211 6802 3212 6804 3214 6805 3215 6808 3218 6811 3219 6816 3223 6817 3224 6820 3225 6822 3226 6824 3227 6825 3228 6828 3210 6839 3244 6842 3247 6843 3248 6846 3250 6847 3251 6848 3250 6849 3253 6850 3250 6851 3255 6857 3257 6860 3258 6863 3261 6864 3262 6865 3261 6866 3247 6868 3267 6870 3269 6871 3270 6874 3272 6875 3273 6881 3275 6882 3276 6885 3279 6888 3281 6894 3282 6896 3284 6899 3285 6913 3286 6914 3287 6916 3289 6919 3292 6925 3298 6960 3300 6966 3302 6967 3303 6970 3306 6972 3307 6974 3308 6978 3299 6981 3311 6982 3313 6985 3314 6990 3312 7002 3337 7003 3338 7004 3337 7006 3347 7007 3348 7008 3349 7009 3350 7012 3351 7015 3354 7018 3351 7020 3359 7021 3360 7022 3361 7025 3360 7027 3365 7028 3366 7029 3365 7031 3391 7032 3392 7033 3391 7035 3396 7036 3397 7038 3399 7039 3400 7042 3403 7043 3400 7045 3407 7046 3408 7047 3407 7049 3990 7050 3991 7051 3992 7052 3993 7053 3994 7055 3996 7056 3997 7059 4000 7060 4001 7061 4002 7064 4005 7065 4006 7068 4009 7069 4010 7072 4013 7073 4014 7076 4017 7077 4018 7080 4021 7081 4022 7084 4026 7085 4027 7086 4028 7087 4029 7090 4032 7091 4033 7094 4036 7095 4037 7097 4039 7098 4040 7108 4044 7109 4045 7110 4046 7113 4049 7114 4050 7115 4051 7116 4052 7119 4056 7120 4057 7122 4059 7123 4060 7124 4061 7125 4062 7126 4063 7130 0", {"rules.rivet", 0, "look.rivet", 512, "map.rivet", 550, "near.rivet", 966, "ranks.rivet", 1098, "controls.rivet", 1142, "rivet/note.rivet", 1175, "trucks.rivet", 1189, "bases.rivet", 1625, "squads.rivet", 1966, "front.rivet", 2307, "wounds.rivet", 2497, "guns.rivet", 2683, "army.rivet", 2999, "spawns.rivet", 3235, "rivet/time.rivet", 3335, "screen.rivet", 3367, "main.rivet", 3975}, debug.info(1, "l") - 17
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

			if at + 14 > room then
				grow(at + 14)
			end

			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			buffer.writeu8(out, at + 12, if v3.down then 1 else 0)
			buffer.writeu8(out, at + 13, if v3.leader then 1 else 0)
			at += 14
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

local Score = rivet_per_player(function()
	return {xp = 0}
end, { "xp" })

local Soldier = rivet_per_player(function()
	return {side = 0, role = 0, squad = 0, life = 0, health = 100, bleeding = false, bleeds_out = workspace:GetServerTimeNow(), bandages = 2, rounds = 0, magazines = 0, reloading = false, reloaded = workspace:GetServerTimeNow(), next_shot = workspace:GetServerTimeNow(), spawn = 0, radio = 0, ready = false, truck = 0, doing = 0, doing_since = workspace:GetServerTimeNow(), doing_on = nil, crate_ready = workspace:GetServerTimeNow(), at = Vector3.new(0, 0, 0), seen = {}, seen_next = 1, tracers = {}}
end, { "side", "role", "squad", "life", "health", "bleeding", "bleeds_out", "bandages", "rounds", "magazines", "reloading", "reloaded", "next_shot", "spawn", "radio", "ready", "truck", "doing", "doing_since", "doing_on", "crate_ready", "at", "seen", "seen_next", "tracers" })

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

function rivet_top.Side_all()
	return {0, 1}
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

function rivet_top.Role_all()
	return {0, 1, 2, 3, 4, 5}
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
	local _1 = math.round(rivet_top.Gun_spec(gun).damage * rivet_top.Zone_scale(zone))
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	return _1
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
	local _2 = self[1]

	if _2 == "Won" then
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

	for _, side: number in rivet_top.Side_all() do
		local _3 = nil

		for _, p: {any} in points do
			if p.held == side then
				_3 = p
				break
			end
		end

		if _3 == nil then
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

	local _4 = {}
	local _5 = 0

	for _, r: number in taken do
		if r == role then
			_5 += 1
			_4[_5] = r
		end
	end

	return #_4 < rivet_top.Role_most(role)
end

function rivet_top.Deed_xp(self: {any})
	local _6 = self[1]

	if _6 == "Took" then
		return 50
	elseif _6 == "Held" then
		return 1
	elseif _6 == "Hit" then
		return 2
	elseif _6 == "Downed" then
		return 10
	elseif _6 == "Revived" then
		return 15
	elseif _6 == "Bandaged" then
		return 3
	elseif _6 == "Carried" then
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
	local _7 = rivet_top.bridges()
	local _8 = nil

	for _, b: number in _7 do
		if math.abs(b - x) < 9 then
			_8 = b
			break
		end
	end

	return _8
end

rivet_top.world = Instance.new("Folder")
rivet_top.world.Name = "Map"
rivet_top.world.Parent = workspace

@native function rivet_top.block(name: string, size: vector, frame: CFrame, color: Color3, material)
	local _9 = Instance.new("Part")
	_9.Name = name
	_9.Size = size
	_9.CFrame = frame
	_9.Color = color
	_9.Material = material
	_9.Anchored = true
	_9.TopSurface = Enum.SurfaceType.Smooth
	_9.BottomSurface = Enum.SurfaceType.Smooth
	_9.Parent = rivet_top.world
	return _9
end

function rivet_top.slope(name: string, high: vector, low: vector, wide: number, rise: number, color: Color3)
	local low_X: number = low.X
	local low_Z: number = low.Z
	local run: number = vector.magnitude(Vector3.new(low_X, 0, low_Z) - Vector3.new(high.X, 0, high.Z))
	local middle: vector = (high + low) / 2
	local middle_X: number = middle.X
	local middle_Z: number = middle.Z
	local facing: CFrame = CFrame.lookAt(Vector3.new(middle_X, 0, middle_Z), Vector3.new(low_X, 0, low_Z))
	local _10 = Instance.new("WedgePart")
	_10.Name = name
	_10.Size = Vector3.new(wide, rise, run)
	_10.CFrame = CFrame.new(middle_X, middle.Y, middle_Z) * facing.Rotation
	_10.Color = color
	_10.Material = Enum.Material.Grass
	_10.Anchored = true
	_10.Parent = rivet_top.world
	return _10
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
	rivet_top.slope("Bank", Vector3.new(0, -2.5, 160), Vector3.new(0, -2.5, 170), 2048, 5, rivet_top.DIRT)
	rivet_top.slope("Bank", Vector3.new(0, -2.5, 200), Vector3.new(0, -2.5, 190), 2048, 5, rivet_top.DIRT)

	do
		local _11 = Instance.new("Part")
		_11.Name = "Water"
		_11.Size = Vector3.new(2048, 3.5, 40)
		_11.CFrame = CFrame.new(0, -3.25, 180)
		_11.Color = rivet_top.WATER
		_11.Material = Enum.Material.Glass
		_11.Transparency = 0.35
		_11.Anchored = true
		_11.CanCollide = false
		_11.CanQuery = false
		_11.Parent = rivet_top.world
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
	rivet_top.slope("Ridge", Vector3.new(x, 9, z - 12), Vector3.new(x, 9, z - 12 - 26), long, 18, rivet_top.GRASS)
	rivet_top.slope("Ridge", Vector3.new(x, 9, z + 12), Vector3.new(x, 9, z + 12 + 26), long, 18, rivet_top.GRASS)
end

@native function rivet_top.roads()
	local stops: {any} = rivet_top.road_stops()

	for i = 1, #stops - 1 do
		local a: vector = stops[i] or rivet_past_end(stops, i)
		local b: vector = stops[i + 1] or rivet_past_end(stops, i + 1)
		local long: number = vector.magnitude(b - a)
		local middle: vector = (a + b) / 2

		do
			local _12 = Instance.new("Part")
			_12.Name = "Road"
			_12.Size = Vector3.new(14, 0.2, long)
			_12.CFrame = CFrame.lookAt(middle + Vector3.new(0, 0.1, 0), b + Vector3.new(0, 0.1, 0))
			_12.Color = rivet_top.ROAD
			_12.Material = Enum.Material.Asphalt
			_12.Anchored = true
			_12.CanCollide = false
			_12.Parent = rivet_top.world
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
				local _13 = Instance.new("Part")
				_13.Name = "Leaves"
				_13.Shape = Enum.PartType.Ball
				_13.Size = Vector3.new(1, 1, 1) * dice:NextNumber(9, 14)
				_13.CFrame = CFrame.new(at + Vector3.new(0, tall + 2, 0))
				_13.Color = rivet_top.LEAVES
				_13.Material = Enum.Material.Grass
				_13.Anchored = true
				_13.CastShadow = true
				_13.Parent = rivet_top.world
			end
		end
	end
end

@native function rivet_top.base(side: number)
	local middle: vector = rivet_top.main_at(side)
	local color: Color3 = rivet_top.side_color(side)
	rivet_top.block("Pad", Vector3.new(160, 0.4, 160), CFrame.new(middle + Vector3.new(0, 0.2, 0)), rivet_top.STONE, Enum.Material.Concrete)

	for _, dx_dz_wide_deep in {{0, -80, 160, 1}, {0, 80, 160, 1}, {-80, 0, 1, 160}, {80, 0, 1, 160}} do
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
		local _14 = Instance.new("Part")
		_14.Name = `Flag{i}`
		_14.Size = Vector3.new(1, 24, 1)
		_14.CFrame = CFrame.new(at + Vector3.new(0, 12, 0))
		_14.Color = rivet_top.NEUTRAL
		_14.Material = Enum.Material.Neon
		_14.Anchored = true
		_14.Parent = rivet_top.world
		rivet_tag(_14, "Flag", "index", i)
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
	local _15 = x // 128 + 32
	if _15 * 0 ~= 0 then rivet_whole("math.floor") end
	local cx: number = math.clamp(_15, 0, 63)
	local _16 = z // 128 + 32
	if _16 * 0 ~= 0 then rivet_whole("math.floor") end
	local cz: number = math.clamp(_16, 0, 63)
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
		local _17 = soldier.seen_next
		if soldier_seen[_17] == nil then rivet_past_end(soldier_seen, _17) end
		soldier_seen[_17] = seen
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
		local _18 = Instance.new("Folder")
		_18.Name = "leaderstats"
		_18.Parent = rivet_player
		rivet_board = _18
	end

	do
		local _19 = Instance.new("StringValue")
		_19.Name = "Rank"

		local function _20()
			_19.Value = rivet_top.Record_rank(rivet_it)
		end

		rivet_follow(_19, _20, rivet_shows[17])
		_19.Parent = rivet_board
	end
end, true))

Score.added:Connect(rivet_thread("`on` at ranks.rivet:21", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _21 = Instance.new("Folder")
		_21.Name = "leaderstats"
		_21.Parent = rivet_player
		rivet_board = _21
	end

	do
		local _22 = Instance.new("IntValue")
		_22.Name = "Score"

		local function _23()
			_22.Value = rivet_it.xp
		end

		rivet_follow(_22, _23, rivet_shows[18])
		_22.Parent = rivet_board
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

	local _24 = deed[1]

	if _24 == "Took" then
		record.taken += 1
	elseif _24 == "Downed" then
		record.downed += 1
	elseif _24 == "Revived" then
		record.revived += 1
	elseif _24 == "Carried" then
		local supply = deed[2]
		record.carried += supply
	elseif _24 == "Built" then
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
	local _25 = rivet_top.trucks
	local _26 = nil

	for _, t: {any} in _25 do
		if t.id == id then
			_26 = t
			break
		end
	end

	return _26
end

function rivet_top.truck_near(side: number, at: vector)
	local _27 = rivet_top.trucks
	local _28 = nil

	for _, t: {any} in _27 do
		if t.side == side and vector.magnitude(t.frame.Position - at) <= 40 then
			_28 = t
			break
		end
	end

	return _28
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

@native function rivet_top.park_trucks()
	table.clear(rivet_top.trucks)
	local id: number = 0

	for _, side: number in {0, 1} do
		local base_: vector = rivet_top.main_at(side)
		local facing: number = if side == 0 then 0 else math.pi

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
		local _29 = soldier_truck ~= 0

		if _29 then
			local _30 = list
			local _31 = nil

			for _, t: {any} in _30 do
				if t.id == soldier_truck then
					_31 = t
					break
				end
			end

			_29 = _31 == nil
		end

		if _29 then
			local own: {any}? = rivet_top.truck_of(soldier_truck)

			if own ~= nil then
				table.insert(list, rivet_top.view(own))
			end
		end

		remote_show_trucks_latest(player, rivet_pack.show_trucks(list))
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

	local _32 = rivet_top.trucks
	local _33 = nil

	for _, t: {any} in _32 do
		if t.side == soldier.side and vector.magnitude(t.frame.Position - soldier.at) <= 10 and #t.riders + 1 < 4 + (if t.driver == nil then 1 else 0) then
			_33 = t
			break
		end
	end

	local truck: {any} = _33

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
		local _34 = truck.riders
		local _35 = 0

		for _36 = 1, #_34 do
			local r = _34[_36]

			if r ~= player then
				_35 += 1
				_34[_35] = r
			end
		end

		for _36 = #_34, _35 + 1, -1 do
			_34[_36] = nil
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
	local _37 = rivet_top.trucks
	local _38 = nil

	for _, t: {any} in _37 do
		if t.side == soldier.side and vector.magnitude(t.frame.Position - soldier.at) <= 11 then
			_38 = t
			break
		end
	end

	local truck: {any} = _38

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

function rivet_top.Kind_all()
	return {0, 1, 2}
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
	local _39 = rivet_top.radios_of(side)

	local function _40(r)
		local _41 = r:GetAttribute("Id")
		if not (type(_41) == "number" and _41 % 1 == 0) then _41 = nil end
		return _41 == id
	end

	local _42 = _40
	local _43 = nil

	for _, _44 in _39 do
		if _42(_44) then
			_43 = _44
			break
		end
	end

	return _43
end

rivet_top.next_radio = 0

function rivet_top.radio_refused(side: number, at: vector, radios: {any})
	if vector.magnitude(at - rivet_top.main_at(side)) < 300 then
		return "Too near the main base."
	end

	local _45 = nil

	for _, r: vector in radios do
		if vector.magnitude(r - at) < 200 then
			_45 = r
			break
		end
	end

	if _45 ~= nil then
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
	local _46 = rivet_top.radios_of(soldier_side)
	local _47 = table.create(#_46)

	for _48, r in _46 do
		_47[_48] = r.Position
	end

	local why: string? = rivet_top.radio_refused(soldier_side, soldier_at_, _47)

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
	local _49 = Instance.new("Part")
	_49.Name = "Radio"
	_49.Size = Vector3.new(2, 3, 1.5)

	local function _50()
		_49.CFrame = CFrame.new(soldier.at - Vector3.new(0, 1.5, 0))
	end

	rivet_follow(_49, _50, rivet_shows[19])

	local function _51()
		_49.Color = rivet_top.side_color(soldier.side)
	end

	rivet_follow(_49, _51, rivet_shows[27])
	_49.Material = Enum.Material.Metal
	_49.Anchored = true
	_49.Parent = workspace
	local radio = rivet_tag(_49, "Radio", "side", rivet_names_Side[soldier.side + 1])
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
	local _52 = rivet_top.radios_of(side)
	local _53 = nil

	for _, r in _52 do
		if vector.magnitude(r.Position - at) <= reach then
			_53 = r
			break
		end
	end

	return _53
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
	local _54 = Instance.new("Part")
	_54.Name = rivet_top.rivet_show_Kind(kind)
	_54.Size = size
	_54.CFrame = CFrame.new(Vector3.new(at.X, size.Y / 2, at.Z)) * CFrame.Angles(0, turn, 0)
	_54.Color = if kind == 1 then rivet_top.STONE else rivet_top.SAND
	_54.Material = if kind == 1 then Enum.Material.Concrete else Enum.Material.Fabric
	_54.Transparency = 0.6
	_54.CanCollide = false
	_54.Anchored = true
	_54.Parent = workspace
	rivet_tag(_54, "Piece", "side", rivet_names_Side[soldier.side + 1], "kind", rivet_names_Kind[kind + 1])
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
	local _55 = Instance.new("Part")
	_55.Name = "Crate"
	_55.Size = Vector3.new(3, 2, 2)

	local function _56()
		_55.CFrame = CFrame.new(soldier.at - Vector3.new(0, 2, 0))
	end

	rivet_follow(_55, _56, rivet_shows[19])
	_55.Color = rivet_top.SAND
	_55.Material = Enum.Material.WoodPlanks
	_55.Anchored = true
	_55.Parent = workspace
	rivet_tag(_55, "Crate", "side", rivet_names_Side[soldier.side + 1])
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

		local function _57(p)
			local _59
			local it_____: {any}? = Soldier.of[p]

			if it_____ ~= nil then
				_59 = it_____.side
			else
				_59 = nil
			end

			local _58 = _59 == rivet_top.Side_other(rivet_Radio_side(radio))

			if _58 then
				local _60
				local it______: {any}? = Soldier.of[p]

				if it______ ~= nil then
					_60 = it______.life
				else
					_60 = nil
				end

				_58 = _60 == 1
			end

			return _58
		end

		local _61 = _57
		local _62 = {}
		local _63 = 0

		for _, _64 in near do
			if _61(_64) then
				_63 += 1
				_62[_63] = _64
			end
		end

		local enemies: {any} = _62

		local function _65(p)
			local _67
			local it_______: {any}? = Soldier.of[p]

			if it_______ ~= nil then
				_67 = it_______.side
			else
				_67 = nil
			end

			local _66 = _67 == rivet_Radio_side(radio)

			if _66 then
				local _68
				local it________: {any}? = Soldier.of[p]

				if it________ ~= nil then
					_68 = it________.life
				else
					_68 = nil
				end

				_66 = _68 == 1
			end

			return _66
		end

		local _69 = _65
		local _70 = {}
		local _71 = 0

		for _, _72 in near do
			if _69(_72) then
				_71 += 1
				_70[_71] = _72
			end
		end

		local friends: {any} = _70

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

	local _73 = rivet_top.squads
	local _74 = nil

	for _, s: {any} in _73 do
		if s.id == id then
			_74 = s
			break
		end
	end

	return _74
end

@native function rivet_top.roles_in(squad: {any}, except)
	local roles: {any} = {}

	for _, member in squad.members do
		if member ~= except then
			local _75 = roles
			local _77
			local it__________: {any}? = Soldier.of[member]

			if it__________ ~= nil then
				_77 = it__________.role
			else
				_77 = nil
			end

			local _76 = _77

			if _76 == nil then
				continue
			end

			table.insert(_75, _76)
		end
	end

	return roles
end

function rivet_top.views(side: number)
	local _78 = rivet_top.squads
	local _79 = {}
	local _80 = 0

	for _, s: {any} in _78 do
		if s.side == side then
			_80 += 1
			_79[_80] = s
		end
	end

	local _81 = _79

	local function _82(s: {any})
		local _83 = s.id
		local _84 = s.name
		local _85 = s.leader.DisplayName
		local _86 = s.members
		local _87 = table.create(#_86)

		for _88, m in _86 do
			_87[_88] = m.DisplayName
		end

		return {id = _83, name = _84, leader = _85, members = _87, roles = rivet_top.roles_in(s, nil)}
	end

	local _89 = _82
	local _90 = table.create(#_81)

	for _91, _92 in _81 do
		_90[_91] = _89(_92)
	end

	return _90
end

@native function rivet_top.send_squads(side: number)
	local list: {any} = rivet_top.views(side)

	for _, player in rivet_top.army(side) do
		remote_show_squads:FireClient(player, rivet_pack.show_squads(list))
	end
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
		local _93 = rivet_top.squads
		local _94 = 0

		for _95 = 1, #_93 do
			local s = _93[_95]

			if s.id ~= squad.id then
				_94 += 1
				_93[_94] = s
			end
		end

		for _95 = #_93, _94 + 1, -1 do
			_93[_95] = nil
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
		local _96 = 0

		for _97 = 1, #squad_members do
			local m = squad_members[_97]

			if m ~= player then
				_96 += 1
				squad_members[_96] = m
			end
		end

		for _97 = #squad_members, _96 + 1, -1 do
			squad_members[_97] = nil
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

	local _98 = rivet_top.squads
	local _99 = nil

	for _, s: {any} in _98 do
		if s.id == id then
			_99 = s
			break
		end
	end

	local squad: {any} = _99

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

	local function _100(p)
		local _101
		local it____________: {any}? = Soldier.of[p]

		if it____________ ~= nil then
			_101 = it____________.side
		else
			_101 = nil
		end

		return _101 ~= soldier.side
	end

	local _102 = _100
	local _103 = nil

	for _, _104 in near do
		if _102(_104) then
			_103 = _104
			break
		end
	end

	local enemy = _103

	if enemy ~= nil then
		remote_tell:FireClient(player, "Too near the enemy.")
		return
	end

	local _105 = nil

	for _, p in near do
		if p ~= player and table.find(squad.members, p) ~= nil and vector.magnitude((Soldier.of[p] or error("`Soldier.of(p)` is nil")).at - soldier.at) <= 40 then
			_105 = p
			break
		end
	end

	local mate = _105

	if mate == nil then
		remote_tell:FireClient(player, "A squadmate must be near.")
		return
	end

	local it_____________ = rivet_top.rally_of(squad)

	if it_____________ ~= nil then
		it_____________:Destroy()
	end

	squad.rally_ready = now + 60
	local _106 = Instance.new("Part")
	_106.Name = "Rally"
	_106.Size = Vector3.new(2, 1.2, 1.4)

	local function _107()
		_106.CFrame = CFrame.new(soldier.at - Vector3.new(0, 2.4, 0))
	end

	rivet_follow(_106, _107, rivet_shows[19])

	local function _108()
		_106.Color = rivet_top.side_color(soldier.side)
	end

	rivet_follow(_106, _108, rivet_shows[27])
	_106.Material = Enum.Material.Fabric
	_106.Anchored = true
	_106.CanCollide = false
	_106.Parent = workspace
	rivet_tag(_106, "Rally", "squad", squad.id, "side", rivet_names_Side[soldier.side + 1])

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

		local function _109(p)
			local _111
			local it______________: {any}? = Soldier.of[p]

			if it______________ ~= nil then
				_111 = it______________.side
			else
				_111 = nil
			end

			local _110 = _111 == rivet_top.Side_other(rivet_Rally_side(rally))

			if _110 then
				local _112
				local it_______________: {any}? = Soldier.of[p]

				if it_______________ ~= nil then
					_112 = it_______________.life
				else
					_112 = nil
				end

				_110 = _112 == 1
			end

			return _110
		end

		local _113 = _109
		local _114 = {}
		local _115 = 0

		for _, _116 in near do
			if _113(_116) then
				_115 += 1
				_114[_115] = _116
			end
		end

		local enemies: {any} = _114

		local function _117(p)
			local _119
			local it________________: {any}? = Soldier.of[p]

			if it________________ ~= nil then
				_119 = it________________.side
			else
				_119 = nil
			end

			local _118 = _119 == rivet_Rally_side(rally)

			if _118 then
				local _120
				local it_________________: {any}? = Soldier.of[p]

				if it_________________ ~= nil then
					_120 = it_________________.life
				else
					_120 = nil
				end

				_118 = _120 == 1
			end

			return _118
		end

		local _121 = _117
		local _122 = {}
		local _123 = 0

		for _, _124 in near do
			if _121(_124) then
				_123 += 1
				_122[_123] = _124
			end
		end

		local friends: {any} = _122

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
	local _125 = rivet_top.radios_of(side)

	local function _126(r)
		local _128 = r:GetAttribute("Id")
		if not (type(_128) == "number" and _128 % 1 == 0) then _128 = nil end
		local _127 = _128

		if _127 == nil then
			_127 = 0
		end

		return {id = _127, at = r.Position, supply = rivet_Radio_supply(r), threat = rivet_Radio_threat(r)}
	end

	local _129 = _126
	local _130 = table.create(#_125)

	for _131, _132 in _125 do
		_130[_131] = _129(_132)
	end

	return _130
end

@native function rivet_top.send_teams()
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
			local _133 = squad.members

			local function _134(m)
				local other: {any}? = Soldier.of[m]
				return {name = m.DisplayName, at = (if other ~= nil then other.at else nil) or Vector3.new(0, 0, 0), down = (if other ~= nil then other.life else nil) == 2, leader = m == squad.leader}
			end

			local _135 = _134
			local _136 = table.create(#_133)

			for _137, _138 in _133 do
				_136[_137] = _135(_138)
			end

			local _139 = _136
			local _140 = {}
			local _141 = 0

			for _, m: {any} in _139 do
				if m.at.Y < 400 then
					_141 += 1
					_140[_141] = m
				end
			end

			view_ = {mates = _140, mark = squad.mark, rally = rivet_top.rally_spot(squad.id), bases = bases}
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
	local _142 = rivet_top.bodies_near(rivet_top.point_at(i), 60)

	local function _143(p)
		local soldier: {any} = Soldier.of[p]

		if soldier == nil then
			return false
		end

		return soldier.side == side and soldier.life == 1
	end

	local _144 = _143
	local _145 = {}
	local _146 = 0

	for _, _147 in _142 do
		if _144(_147) then
			_146 += 1
			_145[_146] = _147
		end
	end

	return _145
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

	local _148 = rivet_top.points
	local _149 = table.create(#_148)

	for _150, p: {any} in _148 do
		_149[_150] = rivet_top.Point_copy_of(p)
	end

	local before: {any} = _149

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

		local _151 = change[1]

		if _151 == "Same" then
		elseif _151 == "Lost" then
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
		local _152
		local it____________________: {any}? = Soldier.of[player]

		if it____________________ ~= nil then
			_152 = it____________________.side
		else
			_152 = nil
		end

		if _152 == winner then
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

function rivet_top.field(player, at: vector)
	local soldier: {any} = Soldier.of[player] or error("`Soldier.of(player)` is nil")
	local _153
	local _154 = soldier.life

	if _154 == 0 then
		_153 = 1
	elseif _154 == 1 then
		_153 = 2
	else
		_153 = 3
	end

	rivet_go(rivet_goes_Life, _153, 2, "soldier.life")
	soldier.life = 1
	rivet_dirty(Soldier, soldier)
	;(rivet_as_kids(player.Character, rivet_kids_Character, false) or error("`player.Character` is nil")):PivotTo(CFrame.new(at + Vector3.new(0, 3, 0)))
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
		rivet_remove(Round, round)

		if rivet_top.alive(victim) then
			rivet_top.hurt(victim, rivet_top.wound(Round_gun[rivet_slot(Round, round)], zone), Round_by[rivet_slot(Round, round)])
			rivet_top.credit(Round_by[rivet_slot(Round, round)], Deed_Hit)
			local _162 = buffer.create(1)
			buffer.writeu8(_162, 0, zone)
			remote_hit_mark:FireClient(Round_by[rivet_slot(Round, round)], _162)
			remote_hurt_you:FireClient(victim, Round_at[rivet_slot(Round, round)])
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
			local _163 = Round[5]

			for _164 = 1, Round[1] do
				local round = _163[_164]

				if round then
					rivet_top.step_round(round, _164)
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

function rivet_top.settle_reload(soldier: {any})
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

function rivet_top.army(side: number)
	local _165 = rivet_playing()

	local function _166(p)
		local _167
		local it_________________________: {any}? = Soldier.of[p]

		if it_________________________ ~= nil then
			_167 = it_________________________.side
		else
			_167 = nil
		end

		return _167 == side
	end

	local _168 = _166
	local _169 = {}
	local _170 = 0

	for _, _171 in _165 do
		if _168(_171) then
			_170 += 1
			_169[_170] = _171
		end
	end

	return _169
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

function rivet_top.alive(player)
	local _172
	local it__________________________: {any}? = Soldier.of[player]

	if it__________________________ ~= nil then
		_172 = it__________________________.life
	else
		_172 = nil
	end

	return _172 == 1
end

function rivet_top.fighting(side: number)
	local _173 = rivet_playing()

	local function _174(p)
		local soldier: {any} = Soldier.of[p]

		if soldier == nil then
			return false
		end

		return soldier.side == side and soldier.life == 1
	end

	local _175 = _174
	local _176 = {}
	local _177 = 0

	for _, _178 in _173 do
		if _175(_178) then
			_177 += 1
			_176[_177] = _178
		end
	end

	return _176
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

	rivet_tie(player.CharacterAdded:Connect(rivet_thread("`on` at army.rivet:191", function(body)
		local character = rivet_wait_kids(body, nil, rivet_kids_Character, "army.rivet:192")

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
	local _179 = soldier.spawn

	if _179 == 0 then
		local half: number = 70
		return rivet_top.main_at(soldier.side) + Vector3.new(dice:NextNumber(-70, 70), 4, dice:NextNumber(-70, 70))
	elseif _179 == 1 then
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

		local _180 = soldier.life

		if _180 == 0 then
			local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

			if body == nil then
				continue
			end

			soldier.ready = false
			rivet_dirty(Soldier, soldier)
			local at: vector? = rivet_top.spot_for(soldier, rivet_top.dice)

			if at ~= nil then
				local _181
				local _182 = soldier.life

				if _182 == 0 then
					_181 = 1
				elseif _182 == 1 then
					_181 = 2
				else
					_181 = 3
				end

				rivet_go(rivet_goes_Life, _181, 2, "soldier.life")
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

function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _183 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _183 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _183
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _184 = math.floor(math.max(seconds, 0) + 1e-6)
	if _184 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_184)
end

function rivet_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _185 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _185 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_185 / scale, places)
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

task.spawn(rivet_every(0.05, rivet_thread("`every` at main.rivet:57", function()
	rivet_top.send_trucks()
end, true)))

task.spawn(rivet_every(0.25, rivet_thread("`every` at main.rivet:61", @native function()
	rivet_top.work_on()

	for _, player in rivet_playing() do
		local _186 = Soldier.of[player]

		if _186 == nil then
			continue
		end

		rivet_top.settle_reload(_186)
	end
end, true)))

task.spawn(rivet_every(0.5, rivet_thread("`every` at main.rivet:69", function()
	rivet_top.push_points(0.5)
	rivet_top.send_teams()
end, true)))

task.spawn(rivet_every(1, rivet_thread("`every` at main.rivet:74", function()
	rivet_top.bleed()
	rivet_top.overrun_rallies()
	rivet_top.overrun_radios()
end, true)))

task.spawn(rivet_every(15, rivet_thread("`every` at main.rivet:81", function()
	rivet_top.spawn_wave()

	if rivet_top.result ~= Outcome_Going then
		task.wait(20)
		rivet_top.clear_bases()
		rivet_top.park_trucks()
		rivet_top.start_match()
	end
end)))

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
			all = rivet_top.Side_all,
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
			all = rivet_top.Role_all,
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
			all = rivet_top.Kind_all,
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
