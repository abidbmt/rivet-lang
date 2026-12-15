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
	local map, files, shift = "1 0 3100 1090 3113 0 3199 1107 3203 3008 3227 0 3229 1795 3239 2398 3247 3832 3263 3843 3275 6 3276 11 3277 12 3278 11 3279 13 3280 11 3281 6 3284 19 3285 20 3286 19 3287 21 3288 19 3289 6 3291 26 3292 33 3293 34 3294 33 3295 35 3296 33 3297 36 3298 33 3299 37 3300 33 3301 26 3303 43 3304 53 3305 43 3307 59 3308 68 3309 69 3310 68 3311 70 3312 68 3313 71 3314 68 3315 72 3316 68 3317 59 3320 78 3321 79 3322 78 3323 80 3324 78 3325 81 3326 78 3327 59 3330 86 3331 59 3334 90 3335 59 3338 94 3339 95 3340 94 3341 96 3342 94 3343 97 3344 94 3345 98 3346 94 3347 99 3348 94 3349 100 3350 94 3351 59 3353 106 3354 112 3355 113 3356 112 3357 114 3358 112 3359 115 3360 112 3361 106 3363 153 3364 154 3365 155 3366 154 3368 159 3369 160 3370 161 3371 162 3373 164 3374 165 3375 166 3376 167 3377 168 3380 171 3381 168 3383 175 3384 176 3385 177 3386 178 3387 179 3388 180 3389 181 3390 182 3392 184 3397 185 3398 186 3399 187 3402 190 3405 193 3406 194 3407 195 3408 196 3410 198 3411 199 3415 203 3416 199 3418 207 3419 208 3420 209 3423 216 3424 209 3426 224 3427 225 3428 224 3430 229 3431 235 3432 229 3434 239 3435 240 3437 242 3438 243 3439 244 3442 246 3445 248 3450 252 3451 248 3453 256 3454 257 3455 258 3458 261 3460 263 3461 264 3464 267 3465 264 3467 271 3468 272 3469 273 3470 274 3471 273 3473 285 3474 286 3475 287 3476 288 3477 289 3480 291 3481 292 3483 293 3486 296 3487 297 3489 298 3492 301 3493 302 3495 303 3498 306 3499 307 3501 308 3504 311 3505 308 3507 314 3508 320 3512 321 3513 320 3514 322 3515 320 3516 314 3518 328 3519 329 3520 330 3523 333 3524 334 3527 337 3528 338 3531 341 3532 342 3542 343 3546 347 3547 348 3550 351 3551 348 3553 361 3554 362 3555 363 3558 366 3569 363 3571 370 3572 381 3575 382 3576 381 3577 383 3578 381 3579 384 3580 381 3581 385 3582 381 3583 386 3584 381 3585 387 3586 381 3588 388 3589 381 3590 389 3591 381 3592 370 3594 394 3596 396 3597 397 3598 398 3600 400 3605 401 3606 402 3610 405 3611 402 3613 507 3614 508 3615 509 3616 510 3617 511 3618 512 3619 513 3620 514 3621 515 3622 516 3623 517 3624 518 3625 519 3626 520 3627 521 3628 522 3629 523 3630 524 3632 526 3633 527 3634 528 3635 527 3636 529 3637 527 3638 526 3640 533 3641 534 3642 535 3643 534 3644 536 3645 534 3646 533 3648 540 3649 541 3650 540 3652 559 3653 560 3654 561 3655 560 3656 562 3657 560 3658 563 3659 560 3660 564 3661 560 3662 565 3663 560 3664 559 3666 569 3667 570 3668 571 3669 570 3670 572 3671 570 3672 569 3674 576 3675 577 3676 578 3677 577 3678 579 3679 577 3680 576 3682 583 3683 584 3684 585 3685 584 3687 588 3688 589 3689 588 3691 593 3692 594 3694 596 3695 597 3698 600 3699 601 3700 600 3702 605 3703 606 3704 607 3706 609 3707 610 3708 611 3709 613 3713 614 3717 618 3718 614 3720 621 3721 622 3732 621 3734 626 3738 628 3739 629 3740 630 3741 631 3742 632 3743 633 3744 634 3745 635 3746 636 3747 637 3748 638 3749 629 3750 628 3752 643 3753 644 3754 646 3755 647 3756 648 3757 649 3758 650 3759 651 3760 652 3761 653 3762 646 3763 644 3765 657 3766 660 3768 662 3769 663 3771 665 3772 666 3773 667 3775 669 3776 670 3777 671 3779 673 3785 679 3786 683 3787 685 3788 687 3790 689 3792 690 3793 691 3794 692 3795 693 3796 694 3797 695 3798 696 3799 697 3800 698 3801 699 3802 689 3804 702 3805 703 3806 704 3807 705 3811 710 3812 714 3813 715 3814 716 3815 717 3816 718 3819 721 3820 722 3822 724 3823 725 3824 726 3825 727 3826 728 3828 730 3830 731 3831 732 3832 733 3833 734 3834 735 3835 736 3836 737 3837 738 3838 730 3842 744 3843 745 3844 746 3845 750 3847 751 3849 752 3850 753 3851 754 3852 756 3853 757 3854 758 3855 759 3856 763 3857 764 3858 765 3859 766 3860 767 3861 750 3862 770 3863 750 3865 773 3866 774 3867 776 3871 777 3873 778 3874 779 3875 780 3876 781 3880 784 3881 785 3884 776 3888 790 3889 791 3890 792 3891 793 3895 797 3896 793 3898 800 3899 801 3901 811 3902 812 3903 813 3905 815 3906 816 3909 819 3910 820 3912 822 3914 823 3915 824 3916 825 3917 826 3918 827 3919 828 3920 829 3921 830 3922 831 3923 822 3928 837 3929 838 3930 840 3931 841 3932 845 3933 846 3935 849 3940 856 3943 859 3946 862 3947 863 3948 864 3949 865 3951 867 3956 868 3960 877 3961 878 3962 879 3963 880 3964 881 3965 882 3966 883 3967 884 3968 885 3970 887 3971 888 3972 889 3973 891 3974 893 3975 894 3976 895 3977 896 3978 897 3979 898 3980 899 3981 891 3984 905 3985 906 3986 907 3987 908 3988 909 3991 913 3992 914 3993 915 3994 916 3995 917 3996 916 3998 937 3999 938 4005 939 4006 938 4008 965 4010 967 4011 968 4014 969 4017 970 4018 969 4020 974 4021 975 4022 976 4024 978 4025 979 4031 981 4032 982 4035 985 4048 986 4049 987 4051 988 4052 989 4054 991 4057 992 4059 994 4064 1000 4065 1001 4066 1002 4069 1003 4071 1005 4072 1006 4073 1007 4079 1009 4080 1010 4086 1011 4087 1013 4091 1014 4097 1020 4098 1014 4100 1025 4101 1026 4102 1025 4104 1029 4105 1030 4108 1031 4110 1033 4115 1036 4118 1041 4119 1042 4120 1043 4122 1045 4123 1046 4126 1047 4129 1048 4130 1049 4133 1052 4136 1054 4139 1055 4140 1056 4143 1059 4145 1052 4148 1063 4154 1064 4160 1065 4162 1066 4163 1067 4164 1068 4165 1069 4166 1070 4167 1069 4169 1090 4170 1102 4171 1090 4183 1100 4196 1107 4206 1108 4219 1113 4220 1114 4226 1115 4227 1116 4229 1118 4232 1119 4236 1122 4239 1123 4241 1124 4243 1125 4246 1126 4248 1127 4253 1224 4255 1227 4256 1228 4257 1229 4259 1231 4260 1232 4262 1234 4264 1236 4267 1239 4268 1240 4269 1241 4270 1242 4271 1241 4273 1246 4274 1247 4276 1249 4279 1250 4280 1251 4282 1253 4283 1254 4287 1258 4293 1259 4294 1258 4296 1262 4297 1263 4308 1262 4310 1266 4311 1267 4322 1266 4324 1270 4325 1271 4328 1272 4331 1275 4332 1276 4333 1275 4335 1279 4336 1280 4337 1281 4339 1283 4340 1284 4341 1285 4343 1287 4344 1288 4345 1289 4347 1291 4348 1292 4349 1293 4350 1294 4355 1299 4356 1300 4358 1302 4359 1303 4361 1305 4362 1306 4363 1308 4366 1309 4369 1312 4371 1313 4372 1314 4373 1315 4378 1320 4379 1321 4380 1320 4382 1335 4383 1336 4384 1337 4386 1339 4387 1340 4389 1342 4390 1343 4391 1345 4394 1346 4396 1348 4401 1353 4402 1354 4408 1355 4409 1357 4427 1358 4430 1359 4434 1363 4451 1364 4456 1370 4457 1371 4463 1373 4464 1374 4467 1377 4470 1378 4471 1379 4474 1382 4487 1384 4488 1382 4490 1386 4491 1387 4492 1388 4494 1390 4497 1393 4501 1396 4502 1397 4503 1398 4504 1399 4507 1402 4525 1403 4531 1404 4533 1405 4535 1407 4538 1408 4542 1413 4543 1414 4544 1415 4545 1416 4550 1421 4551 1423 4557 1424 4563 1426 4564 1427 4568 1422 4584 1432 4585 1433 4601 1435 4602 1436 4603 1437 4606 1440 4607 1441 4608 1442 4611 1445 4617 1447 4620 1448 4623 1451 4624 1452 4625 1453 4626 1454 4627 1455 4628 1454 4630 1637 4631 1643 4632 1644 4633 1643 4634 1645 4635 1643 4636 1646 4637 1643 4638 1637 4641 1652 4642 1653 4643 1652 4644 1654 4645 1652 4646 1655 4647 1652 4648 1637 4651 1660 4652 1661 4653 1660 4654 1662 4655 1660 4656 1663 4657 1660 4658 1637 4660 1683 4661 1684 4663 1686 4664 1687 4665 1688 4669 1692 4670 1688 4672 1695 4673 1696 4692 1695 4694 1699 4696 1702 4697 1703 4698 1704 4701 1707 4711 1708 4714 1711 4715 1708 4717 1714 4718 1716 4724 1718 4725 1719 4728 1722 4731 1715 4743 1726 4744 1727 4756 1728 4759 1731 4765 1733 4766 1734 4769 1737 4770 1739 4771 1741 4772 1742 4774 1743 4780 1744 4785 1745 4786 1746 4787 1747 4788 1739 4789 1752 4790 1753 4791 1752 4793 1757 4794 1758 4796 1759 4797 1760 4798 1761 4799 1760 4801 1764 4802 1765 4813 1764 4815 1769 4849 1771 4855 1773 4856 1774 4859 1777 4862 1778 4866 1770 4869 1783 4870 1784 4876 1786 4879 1787 4882 1790 4883 1791 4884 1793 4885 1795 4886 1796 4887 1797 4888 1798 4889 1799 4890 1800 4891 1801 4892 1802 4893 1803 4894 1793 4895 1809 4896 1793 4898 1812 4899 1813 4903 1814 4904 1815 4908 1819 4909 1815 4911 1823 4912 1824 4918 1825 4920 1827 4921 1828 4924 1831 4926 1833 4927 1834 4930 1837 4931 1838 4932 1839 4933 1838 4935 1843 4936 1845 4942 1846 4944 1848 4945 1849 4948 1852 4949 1854 4950 1856 4951 1857 4953 1858 4958 1859 4959 1860 4960 1861 4961 1862 4962 1854 4965 1844 4977 1869 4978 1870 4981 1872 4982 1873 4985 1876 4986 1877 4987 1878 4990 1881 4991 1882 4992 1883 4993 1884 4995 1886 4996 1887 4999 1890 5003 1894 5006 1895 5009 1896 5010 1897 5011 1898 5014 1901 5017 1904 5018 1901 5020 1907 5021 1908 5024 1909 5028 1913 5029 1914 5030 1915 5032 1916 5073 1917 5114 1919 5115 1920 5117 1922 5118 1923 5119 1924 5122 1927 5125 1930 5130 1936 5131 1937 5132 1938 5135 1941 5136 1942 5139 1945 5140 1946 5144 2014 5145 2015 5147 2017 5148 2018 5161 2019 5172 2018 5174 2022 5175 2023 5177 2025 5178 2026 5179 2027 5199 2031 5200 2027 5202 2035 5203 2036 5238 2035 5240 2045 5242 2048 5243 2049 5244 2050 5248 2054 5249 2055 5250 2056 5251 2057 5252 2058 5254 2060 5255 2061 5261 2063 5262 2064 5263 2065 5268 2070 5271 2079 5272 2080 5275 2081 5276 2082 5280 2086 5281 2082 5283 2089 5284 2090 5290 2091 5309 2095 5310 2096 5316 2097 5322 2098 5324 2100 5327 2101 5331 2104 5350 2106 5351 2107 5353 2109 5355 2111 5358 2112 5362 2115 5365 2118 5368 2121 5369 2123 5375 2124 5376 2125 5377 2126 5378 2127 5379 2128 5381 2129 5383 2130 5386 2122 5402 2133 5425 2135 5431 2136 5447 2138 5448 2139 5451 2142 5453 2144 5454 2145 5458 2148 5459 2149 5461 2150 5464 2134 5467 2153 5468 2155 5471 2154 5483 2159 5505 2161 5511 2163 5512 2164 5515 2167 5518 2168 5519 2169 5522 2172 5523 2173 5526 2176 5528 2177 5531 2160 5534 2181 5535 2183 5541 2184 5547 2185 5549 2187 5550 2188 5553 2191 5554 2192 5555 2193 5558 2196 5560 2197 5585 2199 5586 2200 5587 2201 5590 2204 5601 2208 5602 2209 5603 2210 5606 2213 5612 2214 5613 2216 5614 2218 5615 2219 5617 2220 5623 2221 5628 2222 5629 2223 5630 2224 5631 2225 5632 2216 5634 2231 5635 2232 5639 2182 5651 2237 5652 2239 5658 2241 5659 2242 5663 2238 5679 2247 5680 2248 5681 2249 5682 2250 5684 2251 5725 2252 5766 2254 5767 2255 5772 2260 5773 2261 5774 2262 5775 2263 5779 2267 5780 2263 5782 2270 5783 2271 5791 2272 5792 2271 5805 2270 5807 2280 5808 2281 5809 2282 5810 2283 5812 2285 5813 2286 5819 2287 5820 2289 5824 2290 5827 2292 5828 2294 5829 2292 5850 2289 5851 2306 5852 2289 5854 2309 5858 2328 5860 2329 5862 2330 5864 2331 5866 2332 5869 2335 5870 2336 5873 2337 5879 2338 5880 2337 5894 2335 5896 2342 5897 2343 5898 2344 5899 2343 5900 2345 5901 2343 5902 2342 5904 2349 5905 2350 5906 2351 5909 2352 5914 2356 5915 2357 5916 2358 5917 2359 5922 2365 5923 2366 5924 2367 5927 2370 5936 2372 5937 2373 5938 2374 5939 2375 5940 2377 5941 2386 5943 2388 5944 2389 5945 2390 5949 2394 5954 2397 5955 2398 5956 2399 5959 2402 5960 2403 5962 2405 5963 2406 5968 2412 5969 2413 5971 2415 5972 2416 5976 2420 5977 2421 5979 2422 5980 2424 5983 2425 5985 2427 5988 2430 5989 2431 5995 2432 5996 2434 6006 2435 6011 2441 6012 2442 6014 2443 6016 2444 6018 2445 6020 2446 6023 2448 6024 2449 6027 2452 6030 2454 6031 2455 6037 2457 6040 2458 6045 2462 6047 2463 6051 2476 6052 2477 6058 2479 6059 2480 6062 2483 6064 2484 6067 2486 6068 2487 6069 2488 6070 2489 6071 2490 6075 2495 6076 2496 6082 2498 6085 2499 6088 2500 6091 2503 6093 2504 6095 2505 6097 2506 6098 2507 6101 2510 6102 2512 6112 2513 6116 2511 6128 2518 6129 2519 6131 2521 6132 2522 6138 2524 6141 2525 6144 2527 6145 2528 6148 2531 6153 2536 6154 2537 6156 2538 6158 2539 6161 2543 6162 2544 6165 2545 6171 2546 6172 2545 6185 2543 6187 2551 6188 2552 6194 2554 6195 2555 6198 2558 6199 2559 6202 2560 6203 2561 6207 2565 6208 2566 6209 2567 6212 2570 6213 2571 6216 2574 6217 2575 6221 2579 6222 2580 6228 2582 6229 2583 6233 2587 6234 2588 6240 2590 6241 2591 6245 2595 6246 2596 6252 2598 6253 2599 6257 2605 6258 2606 6260 2608 6261 2609 6267 2610 6269 2612 6270 2613 6271 2614 6274 2617 6278 2620 6284 2621 6286 2623 6287 2624 6289 2626 6290 2627 6291 2628 6292 2629 6295 2633 6296 2634 6298 2635 6300 2636 6301 2637 6304 2641 6305 2642 6306 2643 6308 2645 6315 2686 6316 2687 6318 2691 6327 2692 6328 2693 6329 2694 6330 2695 6331 2696 6332 2697 6333 2698 6335 2700 6336 2701 6342 2703 6343 2704 6346 2707 6352 2709 6356 2710 6362 2712 6363 2713 6364 2714 6365 2715 6370 2720 6373 2721 6374 2722 6375 2723 6376 2725 6378 2727 6379 2728 6380 225 6381 2728 6382 2729 6383 2730 6386 2731 6389 2734 6392 2737 6393 2738 6394 2739 6397 2742 6398 2743 6399 2744 6402 2748 6403 2749 6405 2751 6406 2752 6408 2754 6415 2755 6421 2759 6422 2760 6428 2762 6431 2763 6432 2764 6437 2770 6438 2771 6439 2772 6441 2773 6443 2774 6448 2780 6449 2782 6455 2783 6456 2784 6458 2786 6459 2787 6462 2790 6463 2791 6466 2794 6479 2796 6480 2797 6483 2800 6484 2801 6485 2802 6487 2803 6488 2804 6489 2805 6490 2807 6492 2816 6494 2818 6495 2819 6496 2820 6504 2824 6506 2826 6507 2827 6508 2828 6512 2781 6536 2832 6537 2834 6543 2835 6545 2837 6546 2838 6549 2841 6551 2842 6554 2833 6565 3039 6566 3040 6567 3041 6568 3042 6569 3043 6570 3046 6571 3047 6572 3048 6573 3049 6574 3050 6576 3053 6577 3054 6578 3055 6579 3054 6580 3056 6581 3054 6582 3053 6584 3061 6585 3062 6612 3061 6614 3066 6615 3067 6616 3066 6618 3071 6619 3072 6625 3074 6626 3075 6629 3078 6630 3075 6632 3081 6633 3082 6643 3081 6645 3086 6646 3087 6649 3088 6655 3089 6656 3088 6670 3086 6672 3094 6673 3095 6679 3097 6682 3098 6683 3099 6684 3100 6685 3101 6689 3106 6690 3107 6692 3108 6694 3109 6696 3110 6698 3111 6700 3112 6702 3113 6704 3114 6706 3115 6709 3119 6710 3120 6716 3122 6719 3124 6721 3125 6723 3126 6725 3127 6727 3128 6729 3129 6730 3131 6733 3132 6734 3133 6740 3140 6741 3141 6747 3143 6750 3145 6752 3146 6754 3148 6757 3149 6758 3150 6764 3158 6765 3159 6771 3160 6774 3161 6776 3163 6777 3164 6783 3165 6789 3168 6792 3169 6797 3173 6800 3176 6803 3177 6807 3182 6808 3184 6814 3185 6816 3187 6817 3188 6820 3191 6823 3192 6828 3196 6829 3197 6832 3198 6834 3199 6836 3200 6837 3201 6840 3183 6851 3217 6854 3220 6855 3221 6858 3223 6859 3224 6860 3223 6861 3226 6862 3223 6863 3228 6869 3230 6872 3231 6875 3234 6876 3235 6877 3234 6878 3220 6880 3240 6882 3242 6883 3243 6886 3245 6887 3246 6893 3248 6894 3249 6897 3252 6900 3254 6906 3255 6908 3257 6911 3258 6925 3259 6926 3260 6928 3262 6931 3265 6937 3271 6972 3273 6978 3275 6979 3276 6982 3279 6984 3280 6986 3281 6990 3272 6993 3284 6994 3286 6997 3287 7002 3285 7014 3325 7015 3326 7016 3327 7019 3328 7033 3329 7034 3330 7037 3333 7038 3334 7039 3333 7041 3338 7042 3339 7043 3340 7044 3339 7046 3600 7047 3601 7048 3600 7050 3610 7051 3611 7052 3612 7053 3613 7056 3614 7059 3617 7062 3614 7064 3622 7065 3623 7066 3624 7069 3623 7071 3628 7072 3629 7073 3628 7075 3654 7076 3655 7077 3654 7079 3659 7080 3660 7082 3662 7083 3663 7086 3666 7087 3663 7089 3670 7090 3671 7091 3670 7093 4245 7094 4246 7095 4247 7098 4250 7099 4251 7100 4252 7102 4254 7103 4255 7104 4256 7105 4257 7110 4275 7111 4276 7112 4277 7113 4278 7114 4279 7116 4281 7117 4282 7120 4285 7121 4286 7122 4287 7125 4290 7126 4291 7129 4294 7130 4295 7133 4298 7134 4299 7137 4302 7138 4303 7141 4306 7142 4307 7145 4311 7146 4312 7147 4313 7148 4314 7151 4317 7152 4318 7157 4321 7158 4322 7160 4324 7161 4325 7173 4329 7174 4330 7175 4331 7180 4334 7181 4335 7182 4336 7183 4337 7188 4341 7189 4342 7191 4344 7192 4345 7193 4346 7194 4347 7195 4348 7200 0", {"rules.rivet", 0, "look.rivet", 504, "map.rivet", 542, "near.rivet", 954, "ranks.rivet", 1086, "controls.rivet", 1130, "rivet/note.rivet", 1163, "trucks.rivet", 1177, "bases.rivet", 1619, "squads.rivet", 1956, "front.rivet", 2318, "wounds.rivet", 2465, "guns.rivet", 2651, "army.rivet", 2971, "spawns.rivet", 3208, "played.rivet", 3308, "rivet/time.rivet", 3598, "screen.rivet", 3630, "rivet/prelude.rivet", 4238, "main.rivet", 4260}, debug.info(1, "l") - 17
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
rivet_top.remote_show_team = Instance.new("UnreliableRemoteEvent")
rivet_top.remote_show_team.Name = "show_team"
rivet_top.remote_show_team.Parent = rivet_remotes
rivet_top.remote_show_team_sure = Instance.new("RemoteEvent")
rivet_top.remote_show_team_sure.Name = "show_team!"
rivet_top.remote_show_team_sure.Parent = rivet_remotes
rivet_top.remote_give_up = Instance.new("RemoteEvent")
rivet_top.remote_give_up.Name = "give_up"
rivet_top.remote_give_up.Parent = rivet_remotes
rivet_top.remote_fire = Instance.new("RemoteEvent")
rivet_top.remote_fire.Name = "fire"
rivet_top.remote_fire.Parent = rivet_remotes
rivet_top.remote_reload = Instance.new("RemoteEvent")
rivet_top.remote_reload.Name = "reload"
rivet_top.remote_reload.Parent = rivet_remotes
rivet_top.remote_tracers = Instance.new("RemoteEvent")
rivet_top.remote_tracers.Name = "tracers"
rivet_top.remote_tracers.Parent = rivet_remotes
rivet_top.remote_hit_mark = Instance.new("RemoteEvent")
rivet_top.remote_hit_mark.Name = "hit_mark"
rivet_top.remote_hit_mark.Parent = rivet_remotes
rivet_top.remote_hurt_you = Instance.new("RemoteEvent")
rivet_top.remote_hurt_you.Name = "hurt_you"
rivet_top.remote_hurt_you.Parent = rivet_remotes
rivet_top.remote_switch_side = Instance.new("RemoteEvent")
rivet_top.remote_switch_side.Name = "switch_side"
rivet_top.remote_switch_side.Parent = rivet_remotes
local remote_deploy = Instance.new("RemoteEvent")
remote_deploy.Name = "deploy"
remote_deploy.Parent = rivet_remotes
rivet_top.remote_hold_back = Instance.new("RemoteEvent")
rivet_top.remote_hold_back.Name = "hold_back"
rivet_top.remote_hold_back.Parent = rivet_remotes
rivet_top.remote_synced_points = Instance.new("RemoteEvent")
rivet_top.remote_synced_points.Name = "synced_points"
rivet_top.remote_synced_points.Parent = rivet_remotes
rivet_top.remote_synced_north_tickets = Instance.new("RemoteEvent")
rivet_top.remote_synced_north_tickets.Name = "synced_north_tickets"
rivet_top.remote_synced_north_tickets.Parent = rivet_remotes
rivet_top.remote_synced_south_tickets = Instance.new("RemoteEvent")
rivet_top.remote_synced_south_tickets.Name = "synced_south_tickets"
rivet_top.remote_synced_south_tickets.Parent = rivet_remotes
rivet_top.remote_synced_ends = Instance.new("RemoteEvent")
rivet_top.remote_synced_ends.Name = "synced_ends"
rivet_top.remote_synced_ends.Parent = rivet_remotes
rivet_top.remote_synced_result = Instance.new("RemoteEvent")
rivet_top.remote_synced_result.Name = "synced_result"
rivet_top.remote_synced_result.Parent = rivet_remotes
rivet_top.remote_synced_next_wave = Instance.new("RemoteEvent")
rivet_top.remote_synced_next_wave.Name = "synced_next_wave"
rivet_top.remote_synced_next_wave.Parent = rivet_remotes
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
rivet_top.remote_show_team_latest = rivet_latest(rivet_top.remote_show_team, rivet_top.remote_show_team_sure)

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
rivet_top.remote_give_up_limit = rivet_limit(1)
rivet_top.remote_fire_limit = rivet_limit(15)
rivet_top.remote_reload_limit = rivet_limit(2)
rivet_top.remote_switch_side_limit = rivet_limit(1)
local remote_deploy_limit = rivet_limit(4)
rivet_top.remote_hold_back_limit = rivet_limit(4)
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

		rivet_top.remote_show_team_latest(player, rivet_pack.show_team(view_))
	end
end

rivet_top.points = {}
rivet_syncs[1] = rivet_sync(function() return rivet_top.points end, function(v) rivet_top.remote_synced_points:FireAllClients(rivet_pack.synced_points(v)) end, function(p, v) rivet_top.remote_synced_points:FireClient(p, rivet_pack.synced_points(v)) end)
rivet_top.north_tickets = 250
rivet_syncs[2] = rivet_sync(function() return rivet_top.north_tickets end, function(v) rivet_top.remote_synced_north_tickets:FireAllClients(rivet_pack.synced_north_tickets(v)) end, function(p, v) rivet_top.remote_synced_north_tickets:FireClient(p, rivet_pack.synced_north_tickets(v)) end)
rivet_top.south_tickets = 250
rivet_syncs[3] = rivet_sync(function() return rivet_top.south_tickets end, function(v) rivet_top.remote_synced_south_tickets:FireAllClients(rivet_pack.synced_south_tickets(v)) end, function(p, v) rivet_top.remote_synced_south_tickets:FireClient(p, rivet_pack.synced_south_tickets(v)) end)
rivet_top.ends = workspace:GetServerTimeNow() + 2400
rivet_syncs[4] = rivet_sync(function() return rivet_top.ends end, function(v) rivet_top.remote_synced_ends:FireAllClients(v) end, function(p, v) rivet_top.remote_synced_ends:FireClient(p, v) end)
rivet_top.result = Outcome_Going
rivet_syncs[5] = rivet_sync(function() return rivet_top.result end, function(v) rivet_top.remote_synced_result:FireAllClients(rivet_pack.synced_result(v)) end, function(p, v) rivet_top.remote_synced_result:FireClient(p, rivet_pack.synced_result(v)) end)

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

rivet_top.remote_give_up.OnServerEvent:Connect(rivet_thread("remote `give_up`", function(player)
	if not rivet_top.remote_give_up_limit(player) then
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
			rivet_top.remote_hit_mark:FireClient(by, _163)
			rivet_top.remote_hurt_you:FireClient(victim, at)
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
			rivet_top.remote_tracers:FireClient(player, rivet_pack.tracers(soldier_tracers))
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

rivet_top.remote_fire.OnServerEvent:Connect(rivet_thread("remote `fire`", function(player, from, way, fired)
	if not rivet_top.remote_fire_limit(player) then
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

rivet_top.remote_reload.OnServerEvent:Connect(rivet_thread("remote `reload`", function(player)
	if not rivet_top.remote_reload_limit(player) then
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

rivet_top.remote_switch_side.OnServerEvent:Connect(rivet_thread("remote `switch_side`", function(player)
	if not rivet_top.remote_switch_side_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 14
	switch_side(player)
end, true, nil, 14))

rivet_said[14] = {"switch_side", false}
rivet_top.next_wave = workspace:GetServerTimeNow()
rivet_syncs[6] = rivet_sync(function() return rivet_top.next_wave end, function(v) rivet_top.remote_synced_next_wave:FireAllClients(v) end, function(p, v) rivet_top.remote_synced_next_wave:FireClient(p, v) end)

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

rivet_top.remote_hold_back.OnServerEvent:Connect(rivet_thread("remote `hold_back`", function(player)
	if not rivet_top.remote_hold_back_limit(player) then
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
