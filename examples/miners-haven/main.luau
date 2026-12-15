--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_pending = setmetatable({}, { __mode = "k" })

local function rivet_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = rivet_pending[co]

	if list == nil then
		rivet_pending[co] = { f }
	else
		table.insert(list, f)
	end

	return f
end

local function rivet_done(f: () -> ())
	local list = rivet_pending[coroutine.running()]

	while true do
		local g = table.remove(list)
		g()

		if g == f then
			return
		end
	end
end

local rivet_thread, rivet_unwind

do
	local map, files, shift = "1 0 837 30 839 33 840 34 843 33 845 38 846 39 849 38 851 65 852 77 853 78 855 82 856 83 862 84 868 86 869 87 872 90 878 91 884 93 885 94 886 95 887 96 888 97 889 98 891 99 892 100 899 102 903 103 910 104 918 102 921 108 922 109 923 110 924 111 930 112 932 114 933 115 934 116 935 117 940 122 941 117 943 128 944 133 948 134 949 133 951 135 952 133 953 128 955 189 956 190 957 189 959 194 960 195 966 196 967 197 968 199 971 200 974 203 975 204 976 205 978 206 980 208 981 209 989 212 992 213 995 216 998 217 999 218 1003 222 1006 223 1009 226 1010 223 1012 230 1013 231 1014 232 1015 233 1018 236 1024 238 1025 239 1034 248 1035 249 1036 248 1038 253 1039 254 1045 255 1051 256 1057 257 1063 259 1064 257 1066 263 1067 264 1090 263 1092 268 1093 269 1096 270 1100 275 1101 276 1102 277 1106 282 1107 283 1108 284 1109 285 1114 290 1115 291 1125 292 1131 293 1132 294 1135 298 1136 299 1139 303 1140 304 1143 308 1144 309 1150 310 1151 311 1154 315 1155 316 1156 317 1159 321 1160 322 1163 326 1164 327 1171 328 1181 330 1191 331 1192 332 1195 335 1198 339 1199 340 1211 341 1224 342 1225 343 1228 347 1229 348 1241 349 1254 351 1256 363 1259 367 1260 368 1261 369 1262 370 1274 372 1276 374 1277 375 1278 376 1279 377 1282 380 1283 382 1285 393 1290 394 1291 395 1292 396 1293 397 1297 401 1298 402 1299 403 1302 407 1303 408 1315 409 1333 410 1335 411 1342 415 1343 416 1344 417 1345 418 1346 419 1363 420 1369 421 1370 422 1371 423 1374 427 1375 428 1376 429 1377 430 1380 435 1381 436 1393 437 1399 439 1407 440 1408 441 1409 442 1410 439 1413 445 1414 446 1415 447 1417 449 1418 450 1419 451 1429 452 1430 453 1431 454 1437 462 1438 463 1440 465 1441 466 1442 467 1445 470 1446 471 1447 472 1450 475 1451 476 1453 478 1454 479 1455 480 1458 483 1459 484 1460 485 1461 486 1462 487 1463 488 1465 490 1466 491 1472 493 1480 494 1481 495 1482 496 1483 493 1486 499 1488 501 1489 502 1491 503 1495 507 1496 508 1501 515 1502 516 1508 517 1510 519 1511 520 1513 522 1514 523 1516 525 1517 526 1520 529 1526 530 1530 531 1531 532 1532 533 1533 534 1534 535 1535 536 1541 538 1542 539 1548 546 1549 547 1555 549 1557 557 1558 558 1559 559 1571 561 1572 562 1574 564 1575 565 1581 566 1591 573 1592 574 1593 575 1595 577 1596 578 1598 580 1599 581 1602 584 1603 585 1613 586 1619 587 1620 588 1621 589 1622 590 1623 591 1624 592 1625 593 1639 600 1640 601 1647 602 1653 604 1654 605 1656 607 1657 608 1659 610 1660 611 1663 614 1664 615 1667 618 1668 619 1678 620 1681 623 1690 630 1691 631 1697 633 1699 640 1700 641 1702 643 1703 644 1704 645 1705 646 1708 649 1710 651 1711 652 1712 653 1715 656 1716 658 1717 659 1723 661 1724 662 1730 664 1731 665 1732 666 1735 669 1737 671 1738 672 1740 673 1747 674 1769 675 1776 676 1798 674 1799 672 1802 680 1808 682 1809 683 1812 686 1815 689 1820 696 1821 697 1828 698 1840 700 1842 707 1843 708 1845 710 1846 711 1847 712 1848 713 1851 716 1852 717 1853 719 1855 721 1856 722 1857 723 1860 726 1861 728 1862 729 1868 730 1875 731 1877 733 1878 734 1879 735 1882 738 1888 739 1894 741 1895 742 1898 745 1899 746 1900 747 1902 748 1903 750 1906 751 1908 753 1915 756 1918 759 1919 760 1924 767 1925 768 1931 770 1933 777 1934 778 1944 780 1945 781 1947 783 1948 784 1949 785 1952 786 1953 787 1966 789 1969 790 1972 793 1982 795 1983 796 1984 797 1987 800 1989 801 1995 802 2001 804 2002 805 2004 806 2007 807 2008 808 2010 806 2013 812 2017 816 2023 824 2024 825 2031 826 2043 827 2045 829 2046 830 2047 831 2054 832 2059 837 2060 838 2062 840 2063 841 2065 843 2066 844 2069 847 2075 849 2076 850 2079 853 2080 854 2090 855 2091 856 2092 857 2093 858 2099 859 2100 860 2101 861 2103 863 2104 864 2106 866 2107 867 2110 870 2111 871 2113 872 2115 874 2122 883 2123 884 2129 885 2135 886 2137 888 2138 889 2140 891 2141 892 2142 893 2146 897 2147 898 2148 899 2150 901 2151 902 2152 903 2161 905 2162 906 2163 907 2166 910 2173 911 2174 912 2175 913 2182 917 2185 920 2191 921 2197 922 2198 923 2207 924 2208 925 2209 926 2210 927 2211 928 2217 929 2218 930 2223 947 2224 948 2231 949 2237 951 2239 960 2240 961 2246 962 2247 963 2248 964 2249 965 2250 966 2252 968 2253 969 2259 971 2267 972 2268 973 2269 971 2272 976 2273 977 2279 978 2280 979 2284 980 2288 984 2289 985 2290 986 2292 988 2293 989 2294 990 2297 993 2298 994 2306 998 2307 999 2308 1000 2320 1002 2321 1003 2323 1005 2324 1006 2327 1009 2328 1010 2331 1013 2337 1014 2351 1015 2364 1016 2377 1017 2379 1019 2380 1020 2381 1021 2384 1024 2385 1025 2386 1026 2392 1034 2393 1035 2400 1036 2406 1038 2407 1039 2408 1040 2420 1042 2421 1043 2423 1045 2424 1046 2427 1049 2428 1050 2429 1051 2432 1054 2438 1055 2458 1056 2471 1057 2472 1058 2473 1059 2474 1060 2476 1062 2477 1063 2478 1064 2480 1066 2481 1067 2482 1068 2483 1069 2484 1070 2486 1071 2487 1072 2490 1075 2491 1076 2494 1079 2500 1080 2501 1081 2502 1082 2504 1084 2505 1085 2511 1087 2512 1088 2518 1089 2522 1090 2526 1094 2527 1095 2534 1104 2535 1105 2538 1106 2541 1109 2544 1111 2545 1112 2546 1113 2550 1117 2552 1124 2553 1125 2559 1127 2560 1128 2563 1131 2569 1132 2573 1143 2574 1144 2587 1146 2588 1147 2598 1149 2599 1157 2600 1158 2610 1159 2611 1160 2615 1169 2616 1170 2617 1171 2620 1174 2621 1175 2622 1176 2624 1178 2625 1179 2626 1180 2627 1181 2632 1222 2634 1719 2635 1720 2636 1729 2639 1730 2641 1731 2643 1732 2645 1733 2647 1734 2649 1735 2651 1736 2653 1737 2655 1738 2657 1739 2659 1740 2661 1741 2663 1742 2665 1743 2667 1744 2670 1747 2671 1744 2673 1751 2674 1752 2675 1753 2678 1756 2684 1757 2690 1759 2691 1760 2694 1763 2700 1765 2701 1766 2709 1768 2710 1769 2713 1772 2714 1773 2722 1780 2723 1773 2725 1785 2726 1786 2736 1787 2751 1788 2758 1789 2764 1791 2765 1792 2768 1795 2769 1796 2772 1799 2773 1800 2774 1801 2775 1802 2778 1807 2779 1808 2781 1810 2782 1811 2788 1812 2803 1814 2819 1815 2822 1818 2823 1819 2829 1820 2835 1821 2845 1822 2847 1824 2848 1825 2851 1828 2853 1830 2854 1831 2855 1832 2858 1835 2875 1837 2876 1838 2877 1839 2878 1840 2880 1842 2882 1844 2883 1845 2891 1850 2893 1860 2894 1861 2895 1862 2897 1864 2898 1865 2899 1866 2900 1867 2901 1868 2902 1869 2906 1873 2909 1869 2911 1877 2912 1878 2913 1877 2915 1928 2916 1929 2917 1930 2918 1931 2922 1935 2923 1931 2925 1971 2926 1972 2932 1974 2933 1975 2936 1978 2942 1979 2943 1978 2945 1982 2958 1984 2959 1985 2962 1988 2963 1989 2964 1988 2966 1991 2967 1988 2969 1992 2973 1993 2974 1992 2975 1994 2976 1992 2977 1971 2979 1999 2980 2000 2983 2001 2986 2004 2987 2005 2990 2008 2991 2009 2992 2011 2995 2012 3001 2013 3002 2014 3005 2017 3007 2019 3011 2020 3014 2019 3015 2021 3018 2019 3019 2022 3020 2019 3022 2025 3023 2026 3024 2028 3027 2029 3030 2032 3031 2029 3033 2037 3034 2038 3040 2039 3050 2040 3052 2042 3053 2043 3064 2046 3065 2047 3068 2058 3069 2067 3076 2068 3077 2069 3080 2072 3082 2073 3083 2074 3084 2075 3087 2078 3094 2079 3096 2080 3097 2081 3098 2080 3100 2085 3101 2086 3102 2087 3103 2088 3110 2089 3114 2093 3116 2095 3117 2096 3124 2097 3130 2104 3131 2105 3132 2104 3134 2109 3135 2110 3136 2109 3138 2114 3139 2115 3140 2114 3142 2120 3143 2121 3144 2122 3147 2125 3148 2122 3150 2130 3151 2131 3158 2132 3159 2133 3176 2134 3177 2135 3180 2138 3184 2139 3185 2140 3188 2143 3189 2144 3193 2147 3196 2148 3203 2149 3204 2148 3206 2153 3208 2157 3209 2158 3219 2159 3220 2160 3222 2162 3223 2163 3224 2164 3226 2165 3227 2166 3228 2167 3230 2168 3236 2170 3247 2173 3249 2175 3252 2178 3253 2175 3255 2182 3256 2183 3258 2185 3261 2186 3266 2189 3267 2190 3268 2189 3270 2195 3271 2196 3273 2197 3275 2199 3276 2200 3279 2202 3280 2203 3281 2204 3286 2209 3287 2204 3289 2213 3290 2214 3296 2215 3297 2214 3299 2219 3300 2220 3301 2221 3304 2224 3306 2225 3313 2226 3315 2228 3316 2229 3317 2230 3318 2231 3322 2235 3339 2236 3340 2235 3342 2241 3343 2242 3351 2243 3352 2244 3353 2245 3354 2242 3357 2248 3361 2249 3362 2250 3363 2251 3364 2250 3366 2255 3367 2256 3368 2257 3371 2260 3377 2261 3381 2262 3382 2263 3383 2262 3385 2267 3386 2268 3389 2272 3390 2273 3391 2274 3394 2277 3400 2278 3404 2279 3405 2280 3406 2279 3408 2285 3409 2286 3410 2287 3414 2288 3416 2289 3422 2290 3425 2293 3435 2294 3436 2295 3446 2297 3447 2298 3450 2301 3451 2298 3453 2306 3454 2307 3455 2308 3458 2311 3460 2313 3461 2314 3462 2315 3466 2319 3472 2320 3473 2319 3475 2324 3476 2325 3477 2326 3480 2329 3484 2330 3486 2331 3492 2332 3493 2331 3495 2336 3496 2337 3497 2338 3500 2341 3507 2342 3510 2345 3514 2346 3516 2347 3522 2348 3523 2347 3525 2352 3526 2353 3527 2354 3530 2357 3536 2358 3537 2359 3541 2360 3542 2361 3543 2360 3545 2365 3546 2366 3547 2367 3550 2370 3554 2371 3555 2372 3557 2373 3563 2374 3564 2373 3566 2378 3567 2379 3568 2380 3575 2385 3576 2386 3577 2387 3584 2392 3585 2393 3586 2394 3587 2395 3590 2399 3591 2400 3592 2401 3593 2402 3596 2405 3597 2406 3600 2409 3606 2410 3610 2411 3611 2412 3612 2411 3614 2417 3615 2418 3616 2419 3619 2422 3625 2423 3626 2424 3627 2425 3631 2426 3632 2425 3634 2430 3635 2431 3636 2432 3639 2435 3642 2436 3644 2438 3645 2439 3646 2440 3650 2444 3651 2440 3653 2449 3654 2450 3657 2451 3660 2452 3661 2453 3664 2456 3665 2457 3668 2460 3674 2461 3678 2462 3679 2463 3680 2462 3682 2468 3683 2469 3684 2470 3687 2473 3693 2474 3695 2476 3696 2477 3697 2478 3701 2482 3705 2483 3706 2484 3707 2483 3709 2489 3710 2490 3711 2491 3717 2492 3723 2495 3724 2496 3725 2497 3729 2501 3730 2502 3732 2503 3733 2502 3735 2508 3736 2509 3740 2508 3742 2513 3743 2514 3753 2516 3754 2517 3757 2520 3758 2521 3761 2524 3763 2525 3769 2526 3774 2528 3775 2529 3778 2532 3779 2529 3781 2537 3782 2538 3783 2539 3786 2542 3793 2543 3794 2544 3798 2545 3799 2546 3801 2548 3819 2551 3822 2554 3829 2555 3833 2556 3834 2555 3836 2561 3837 2562 3840 2563 3843 2564 3844 2565 3847 2568 3848 2569 3851 2572 3857 2573 3861 2574 3862 2575 3863 2574 3865 2579 3866 2580 3876 2581 3878 2583 3879 2584 3883 2589 3884 2590 3891 2589 3893 2595 3894 2596 3895 2597 3898 2600 3911 2601 3912 2602 3913 2603 3915 2605 3916 2606 3917 2607 3919 2609 3920 2610 3924 2614 3925 2615 3927 2617 3934 2618 3939 2623 3940 2618 3942 2627 3943 2628 3944 2627 3946 2632 3947 2633 3948 2632 3950 2638 3951 2639 3952 2640 3955 2643 3972 2644 3973 2645 3974 2646 3980 2647 3981 2649 3984 2650 3986 2652 3987 2653 3991 2657 4001 2658 4003 2660 4004 2661 4007 2664 4008 2661 4010 2668 4011 2669 4012 2668 4014 2673 4015 2674 4016 2673 4018 2679 4019 2680 4020 2681 4023 2684 4027 2685 4029 2687 4030 2688 4031 2689 4051 2690 4052 2691 4054 2693 4055 2694 4059 2698 4060 2694 4062 2702 4063 2703 4064 2704 4074 2705 4084 2706 4086 2707 4087 2708 4090 2713 4091 2714 4093 2715 4094 2716 4096 2718 4097 2719 4099 2721 4100 2722 4101 2723 4105 2727 4108 2730 4109 2731 4110 2730 4112 2735 4113 2736 4114 2737 4117 2740 4120 2742 4121 2743 4122 2744 4127 2750 4128 2751 4129 2750 4131 2755 4132 2756 4133 2755 4135 2761 4136 2762 4137 2763 4140 2766 4160 2767 4162 2769 4163 2770 4164 2771 4169 2778 4171 2781 4172 2782 4174 2784 4175 2785 4179 2791 4180 2792 4182 2794 4183 2795 4189 2800 4190 2801 4191 2802 4194 2805 4200 2806 4201 2807 4202 2808 4206 2809 4207 2810 4208 2809 4210 2815 4211 2816 4212 2817 4215 2820 4216 2821 4218 2823 4219 2824 4220 2825 4221 2826 4225 2830 4230 2831 4232 2832 4238 2833 4239 2832 4241 2838 4242 2839 4243 2840 4246 2843 4250 2845 4251 2846 4254 2849 4267 2851 4268 2852 4285 2853 4288 2856 4293 2858 4294 2859 4297 2862 4298 2863 4299 2862 4301 2868 4302 2869 4303 2870 4304 2871 4305 2872 4308 2875 4310 2876 4311 2877 4313 2879 4314 2880 4315 2881 4317 2883 4318 2884 4321 2887 4323 2888 4325 2890 4326 2891 4330 2895 4334 2899 4335 2895 4337 2904 4338 2905 4340 2907 4341 2908 4344 2909 4347 2910 4350 2913 4353 2916 4354 2917 4357 2920 4359 2921 4365 2922 4369 2923 4370 2924 4371 2925 4372 2926 4373 2927 4374 2926 4376 2932 4377 2933 4378 2934 4384 2935 4386 2937 4387 2938 4389 2940 4392 2943 4396 2944 4399 2947 4400 2948 4401 2947 4403 2952 4404 2953 4405 2954 4406 2955 4411 2962 4412 2963 4413 2964 4416 2967 4422 2969 4425 2970 4428 2971 4430 2973 4433 2974 4435 2976 4438 2977 4441 2980 4442 2977 4444 2985 4445 2986 4455 2987 4465 2988 4475 2990 4476 2991 4477 2992 4478 2993 4479 2994 4480 2995 4487 3003 4488 3004 4489 3005 4492 3008 4494 3009 4496 3010 4502 3011 4503 3010 4505 3016 4506 3017 4507 3018 4510 3021 4516 3022 4521 3024 4522 3025 4523 3026 4526 3029 4527 3026 4529 3033 4530 3034 4531 3033 4533 3038 4534 3039 4535 3038 4537 3044 4538 3045 4539 3046 4542 3049 4548 3050 4550 3052 4551 3053 4554 3056 4558 3057 4559 3058 4560 3057 4562 3063 4563 3064 4565 3066 4568 3067 4569 3066 4570 3069 4571 3066 4572 3071 4573 3066 4574 3073 4575 3066 4576 3075 4577 3066 4580 3078 4583 3079 4584 3080 4585 3079 4587 3085 4588 3086 4589 3087 4592 3090 4598 3091 4599 3093 4600 3103 4605 3105 4606 3106 4609 3109 4610 3110 4611 3109 4613 3114 4615 3118 4616 3119 4617 3120 4620 3123 4626 3124 4628 3126 4629 3127 4632 3130 4633 3131 4636 3134 4637 3135 4640 3138 4644 3139 4645 3140 4646 3139 4648 3145 4649 3146 4650 3147 4653 3150 4659 3151 4672 3152 4673 3154 4687 3155 4690 3158 4694 3159 4695 3160 4696 3159 4698 3165 4699 3166 4706 3167 4707 3168 4710 3171 4714 3172 4715 3173 4717 3175 4718 3176 4721 3179 4724 3182 4728 3183 4732 3184 4734 3186 4735 3187 4738 3190 4739 3187 4741 3194 4743 3201 4744 3202 4751 3203 4754 3204 4755 3205 4756 3204 4758 3211 4759 3212 4760 3213 4763 3216 4769 3218 4770 3219 4772 3221 4773 3222 4774 3223 4777 3226 4778 3227 4795 3228 4799 3232 4800 3228 4802 3236 4803 3239 4805 3248 4806 3249 4807 3251 4810 3252 4811 3253 4812 3254 4813 3255 4816 3258 4817 3259 4818 3260 4821 3263 4822 3260 4824 3267 4825 3268 4826 3267 4828 3272 4829 3273 4830 3272 4832 3278 4833 3279 4834 3281 4841 3282 4842 3283 4845 3286 4847 3287 4848 3288 4849 3289 4852 3292 4853 3293 4856 3296 4863 3297 4865 3298 4866 3299 4867 3298 4869 3304 4870 3305 4873 3307 4874 3308 4875 3309 4877 3310 4883 3312 4886 3313 4888 3315 4891 3316 4893 3318 4897 3319 4899 3320 4905 3322 4908 3325 4909 3322 4911 3330 4912 3331 4913 3332 4916 3335 4923 3336 4924 3337 4927 3340 4929 3341 4930 3342 4931 3343 4934 3346 4936 3347 4938 3348 4945 3349 4946 3348 4948 3354 4949 3355 4952 3359 4953 3360 4954 3361 4957 3364 4963 3365 4967 3366 4968 3367 4974 3369 4975 3370 4976 3372 4979 3373 4982 3376 4985 3379 4986 3380 4996 3381 4997 3382 4998 3383 5002 3384 5003 3385 5004 3386 5005 3387 5007 3389 5008 3390 5009 3391 5010 3393 5013 3394 5017 3398 5018 3394 5020 3404 5021 3405 5022 3406 5023 3407 5026 3410 5029 3413 5035 3414 5039 3415 5041 3416 5047 3417 5048 3418 5049 3417 5051 3422 5052 3423 5053 3424 5054 3425 5058 3430 5059 3431 5060 3433 5063 3434 5065 3444 5068 3445 5069 3446 5072 3449 5073 3450 5076 3453 5082 3454 5086 3455 5087 3454 5089 3460 5090 3461 5092 3463 5094 3481 5095 3482 5096 3483 5097 3482 5099 3488 5100 3489 5101 3490 5104 3493 5110 3495 5111 3496 5115 3497 5117 3499 5121 3500 5122 3501 5124 3503 5128 3504 5130 3506 5134 3507 5137 3510 5138 3507 5140 3515 5141 3516 5142 3517 5145 3520 5151 3521 5153 3523 5154 3524 5155 3525 5158 3528 5160 3530 5161 3531 5164 3534 5165 3535 5168 3538 5169 3539 5172 3542 5173 3543 5176 3546 5177 3547 5179 3549 5182 3552 5185 3553 5187 3555 5190 3558 5191 3559 5194 3560 5195 3561 5196 3560 5198 3565 5199 3566 5203 3568 5204 3569 5208 3574 5209 3575 5210 3576 5211 3577 5214 3580 5217 3583 5224 3584 5225 3585 5228 3588 5230 3589 5231 3590 5232 3591 5233 3592 5236 3595 5243 3596 5245 3597 5246 3598 5247 3599 5248 3598 5250 3604 5251 3605 5254 3607 5255 3608 5256 3609 5261 3616 5262 3617 5263 3618 5266 3621 5272 3622 5276 3623 5277 3624 5278 3625 5279 3626 5280 3627 5281 3628 5283 3630 5284 3631 5285 3632 5289 3633 5290 3634 5291 3635 5294 3638 5295 3635 5297 3643 5298 3644 5308 3645 5318 3646 5328 3648 5329 3649 5330 3650 5331 3651 5335 3655 5338 3660 5339 3661 5340 3662 5341 3663 5342 3664 5343 3665 5344 3666 5346 3668 5347 3669 5353 3676 5354 3677 5361 3678 5365 3679 5366 3680 5367 3679 5369 3685 5370 3686 5380 3688 5381 3689 5384 3692 5394 3694 5395 3695 5405 3696 5406 3697 5416 3699 5417 3700 5418 3701 5422 3705 5425 3708 5426 3709 5430 3710 5431 3711 5432 3710 5434 3716 5435 3717 5436 3718 5439 3721 5445 3722 5446 3723 5452 3724 5462 3725 5465 3726 5476 3727 5477 3726 5479 3731 5480 3732 5481 3733 5498 3735 5499 3736 5500 3737 5501 3738 5516 3739 5518 3741 5519 3742 5520 3743 5523 3746 5524 3747 5528 3748 5529 3749 5530 3750 5531 3751 5536 3757 5538 3760 5539 3761 5549 3762 5555 3763 5561 3765 5562 3766 5565 3769 5566 3770 5574 3772 5575 3773 5576 3774 5577 3775 5578 3776 5579 3777 5584 3782 5587 3783 5590 3786 5593 3787 5596 3790 5598 3792 5599 3793 5600 3794 5601 3795 5602 3796 5605 3799 5608 3800 5611 3803 5614 3804 5619 3809 5626 3815 5627 3816 5628 3817 5630 3819 5631 3820 5635 3825 5636 3826 5643 3827 5646 3830 5659 3832 5660 3833 5663 3836 5664 3837 5666 3838 5667 3839 5668 3838 5670 3863 5671 3864 5673 3866 5674 3867 5677 3870 5679 3872 5680 3873 5683 3876 5684 3877 5686 3879 5688 3881 5691 3884 5695 3885 5697 3887 5698 3888 5715 3890 5716 3892 5717 3893 5718 3894 5719 3891 5721 3897 5722 3898 5723 3899 5728 3904 5729 3899 5731 3908 5732 3909 5733 3912 5735 3926 5736 3927 5737 3928 5740 3931 5746 3932 5747 3933 5751 3934 5752 3935 5753 3934 5755 3939 5756 3954 5757 3965 5758 3978 5760 3981 5761 3982 5763 3984 5764 3985 5768 3991 5769 3992 5776 3993 5777 3995 5787 3996 5788 3997 5791 4000 5794 4003 5799 4005 5800 4006 5804 4011 5805 4012 5806 4013 5809 4016 5810 4017 5811 4018 5812 4017 5814 4022 5815 4023 5816 4022 5818 4027 5819 4028 5820 4027 5822 4032 5823 4033 5824 4032 5826 4037 5828 4040 5829 4041 5830 4042 5831 4043 5836 4052 5837 4053 5840 4055 5841 4056 5842 4057 5845 4058 5846 4059 5847 4060 5848 4061 5851 4064 5852 4065 5854 4066 5860 4067 5864 4068 5865 4069 5868 4072 5869 4073 5872 4076 5876 4077 5877 4078 5878 4077 5880 4083 5881 4084 5883 4085 5890 4086 5894 4087 5895 4088 5896 4087 5898 4093 5899 4094 5905 4095 5915 4097 5916 4098 5917 4099 5918 4101 5919 4117 5920 4118 5925 4119 5931 4120 5934 4123 5937 4124 5940 4127 5943 4128 5944 4129 5945 4128 5947 4134 5948 4135 5949 4136 5950 4137 5953 4140 5956 4143 5962 4144 5966 4145 5967 4146 5968 4147 5969 4146 5971 4151 5972 4152 5973 4153 5976 4156 5986 4157 6003 4158 6020 4159 6021 4160 6022 4161 6023 4162 6026 4163 6027 4164 6033 4166 6034 4167 6035 4168 6039 4174 6040 4175 6050 4176 6060 4177 6070 4178 6076 4179 6078 4181 6079 4182 6089 4184 6090 4185 6093 4188 6094 4189 6095 4191 6098 4192 6101 4195 6102 4196 6103 4197 6104 4198 6105 4200 6108 4201 6112 4205 6115 4209 6116 4210 6119 4214 6120 4215 6123 4219 6124 4220 6144 4219 6146 4225 6147 4226 6149 4227 6150 4229 6156 4231 6157 4232 6164 4233 6167 4236 6168 4237 6169 4239 6173 4240 6190 4241 6191 4242 6194 4245 6195 4242 6197 4249 6198 4250 6199 4251 6202 4254 6203 4251 6205 4259 6206 4260 6207 4261 6210 4264 6211 4265 6214 4268 6220 4270 6221 4271 6225 4272 6228 4275 6229 4272 6231 4280 6232 4281 6238 4282 6248 4284 6249 4292 6250 4306 6251 4292 6253 4311 6254 4312 6255 4313 6258 4316 6259 4317 6260 4319 6276 4320 6279 4323 6280 4324 6284 4325 6285 4326 6286 4325 6288 4337 6290 4340 6291 4341 6293 4342 6295 4344 6296 4345 6300 4351 6301 4352 6302 4353 6305 4356 6311 4357 6317 4358 6319 4360 6320 4361 6321 4362 6324 4363 6329 4368 6331 4370 6332 4371 6335 4374 6338 4375 6354 4376 6358 4380 6359 4381 6360 4382 6361 4383 6362 4382 6364 4387 6365 4388 6375 4389 6385 4390 6391 4391 6393 4393 6394 4394 6400 4395 6401 4396 6403 4397 6409 4399 6410 4400 6413 4401 6417 4405 6418 4406 6419 4408 6426 4409 6428 4411 6431 4414 6440 4415 6441 4416 6442 4417 6446 4422 6448 4434 6449 4435 6450 4436 6451 4437 6454 4440 6455 4441 6458 4444 6459 4441 6461 4448 6462 4449 6463 4450 6466 4453 6470 4455 6471 4456 6477 4458 6478 4459 6485 4460 6486 4461 6491 4468 6492 4469 6502 4470 6503 4471 6505 4473 6506 4474 6509 4477 6511 4479 6512 4480 6518 4482 6528 4483 6531 4486 6532 4487 6533 4488 6534 4489 6535 4490 6538 4493 6539 4494 6541 4496 6542 4497 6544 4499 6551 4505 6552 4506 6553 4507 6554 4508 6561 4509 6564 4512 6571 4513 6572 4514 6577 4519 6591 4520 6595 4526 6596 4527 6606 4529 6607 4530 6610 4533 6612 4534 6613 4535 6614 4536 6616 4538 6617 4539 6627 4540 6637 4541 6647 4542 6649 4543 6650 4544 6651 4545 6653 4547 6654 4548 6655 4549 6659 4553 6662 4556 6663 4557 6666 4560 6683 4561 6684 4562 6685 4563 6687 4565 6688 4566 6689 4567 6693 4571 6694 4567 6696 4575 6697 4585 6699 4596 6700 4597 6710 4599 6711 4600 6712 4601 6713 4602 6714 4603 6720 4611 6721 4612 6731 4614 6732 4615 6733 4616 6743 4617 6746 4620 6747 4621 6751 4622 6752 4623 6753 4622 6755 4628 6756 4629 6766 4630 6767 4631 6768 4632 6770 4634 6771 4635 6774 4638 6775 4639 6785 4641 6786 4642 6789 4645 6790 4646 6796 4647 6797 4649 6800 4650 6803 4653 6804 4654 6807 4657 6808 4658 6809 4659 6810 4660 6811 4662 6814 4663 6818 4667 6819 4668 6820 4669 6827 4675 6828 4676 6829 4677 6830 4676 6832 4681 6833 4682 6835 4684 6836 4685 6837 4686 6844 4687 6849 4692 6863 4693 6866 4696 6880 4697 6881 4698 6885 4703 6886 4704 6896 4706 6897 4707 6898 4708 6899 4709 6909 4710 6912 4713 6918 4714 6922 4715 6923 4716 6924 4715 6926 4737 6928 4821 6929 4822 6930 4823 6931 4824 6938 4825 6940 4827 6941 4828 6948 4836 6949 4837 6950 4838 6951 4839 6953 4841 6954 4842 6957 4844 6960 4846 6963 4847 6964 4848 6965 4849 6967 4851 6969 4853 6970 4854 6973 4856 6975 4857 6977 4859 6980 4860 6983 4863 6984 4864 6986 4866 6988 4868 6992 4871 6993 4868 6995 4875 6996 4876 6999 4877 7002 4880 7003 4877 7005 4885 7006 4886 7012 4887 7022 4888 7028 4889 7029 4890 7030 4891 7031 4892 7033 4894 7034 4895 7035 4896 7036 4897 7039 4900 7040 4897 7042 5017 7043 5802 7045 5826 7046 5827 7052 5829 7055 5830 7058 5833 7059 5835 7062 5836 7065 5839 7066 5836 7068 5843 7069 5844 7079 5846 7080 5847 7084 5852 7085 5853 7091 5854 7105 5855 7111 5857 7112 5858 7116 5865 7117 5866 7123 5868 7124 5869 7125 5870 7131 5872 7132 5873 7138 0", {"world.rivet", 0, "ore.rivet", 65, "mine.rivet", 123, "odd_mines.rivet", 242, "rivet/prelude.rivet", 1162, "mines.rivet", 1184, "money.rivet", 1849, "upgrader.rivet", 1894, "odd_upgraders.rivet", 2048, "upgraders.rivet", 4901, "main.rivet", 5860}, debug.info(1, "l") - 49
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

	-- What a thread left to clean up when it stopped or `until` ended it:
	-- each `defer` it reached, last first. Their stops, as text, or nil.
	function rivet_unwind(thread: thread): string?
		local list = rivet_pending[thread]

		if list == nil then
			return nil
		end

		rivet_pending[thread] = nil
		local failed

		for i = #list, 1, -1 do
			local ok, message = xpcall(list[i], trace)

			if not ok then
				failed = if failed then `{failed}\n{message}` else message
			end
		end

		return failed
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
				local failed = rivet_unwind(coroutine.running())

				if failed then
					text ..= `\nthen, cleaning up: {failed}`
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

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local rivet_started = 0

local function rivet_end(thread: thread)
	local status = coroutine.status(thread)

	if status == "suspended" then
		task.cancel(thread)
		local failed = rivet_unwind(thread)

		if failed then
			task.spawn(error, `{failed}\n  in a \`defer\`, run as \`until\` ended its thread`, 0)
		end
	elseif status ~= "dead" then
		task.defer(rivet_end, thread)
	end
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

			local ending = {}

			for thread, n in bag.threads do
				table.insert(ending, { n, thread })
			end

			table.sort(ending, function(a, b)
				return a[1] > b[1]
			end)

			for _, t in ending do
				rivet_end(t[2])
			end
		end)
	end

	if type(item) == "thread" then
		rivet_started += 1
		bag.threads[item] = rivet_started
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
		rivet_end(item)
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

local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)

	if c ~= nil and c:IsA(class) then
		return c
	end

	return nil
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Storage = {"ServerStorage", "MoneyStorage", "Instance", "Currency", "BindableEvent", "AwardBadge", "BindableFunction", "AwardItem", "BindableFunction", "NightTime", "BoolValue"}
local rivet_kids_Remotes = {"ReplicatedStorage", "Click", "RemoteEvent", "RemoteDrop", "RemoteEvent", "Wub", "RemoteEvent", "MOTD", "IntValue"}
local rivet_kids_Tycoon = {"Model", "Base", "Part", "Owner", "StringValue"}
local rivet_kids_Island = {"Workspace", "Tycoons", "Model", "DroppedParts", "Instance"}
local rivet_kids_Ore = {"BasePart", "Cash", "NumberValue"}
local rivet_kids_Dropper__Drop = {"BasePart"}
local rivet_kids_Dropper = {"Model", "Drop", rivet_kids_Dropper__Drop}
local rivet_kids_Miner = {"Player"}
local rivet_kids_Haunted = {"Model", "Ghost", "BasePart", "Ghosts", "Instance"}
local rivet_kids_Item = {"Model", "Hitbox", "BasePart", "Model", "Model"}

local function rivet_is_Tycoon(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Base")

	if c1 == nil or not c1:IsA("Part") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("Owner")

	if c2 == nil or not c2:IsA("StringValue") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local function rivet_is_Item(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Hitbox")

	if c1 == nil or not c1:IsA("BasePart") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("Model")

	if c2 == nil or not c2:IsA("Model") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local When_Clicked = table.freeze({"Clicked"})
local When_Called = table.freeze({"Called"})
local Takes_Any = table.freeze({"Any"})
local remainder, flash_to, burn, put_out, cleanse, burn_down, reel, radiate, light_dragonglass, glow_arcane, hear
local storage = rivet_as_kids(ServerStorage, rivet_kids_Storage, false) or error("`ServerStorage as? Storage` is nil")

local function owner_of(tycoon)
	local _1 = Players:FindFirstChild(rivet_child_sure(tycoon, "Owner").Value)
	if _1 ~= nil and not _1:IsA("Player") then _1 = nil end
	return _1
end

local function purse_of(player)
	local _2 = rivet_child_sure(storage, "MoneyStorage"):FindFirstChild(player.Name)
	if _2 ~= nil and not _2:IsA("NumberValue") then _2 = nil end
	return _2
end

local remotes = rivet_as_kids(ReplicatedStorage, rivet_kids_Remotes, false) or error("`ReplicatedStorage as? Remotes` is nil")
PhysicsService:RegisterCollisionGroup("DroppedOre")
PhysicsService:CollisionGroupSetCollidable("DroppedOre", "DroppedOre", false)

local function new_ore(item, name: string)
	local tycoon = rivet_as_kids(item.Parent, rivet_kids_Tycoon)

	if tycoon == nil then
		return nil
	end

	local producing_ = rivet_child(tycoon, "Producing", "BoolValue")

	if producing_ == nil then
		return nil
	end

	if not producing_.Value then
		return nil
	end

	local island = rivet_as_kids(workspace, rivet_kids_Island, false)

	if island == nil then
		return nil
	end

	local parent = rivet_child_sure(island, "DroppedParts"):FindFirstChild(tycoon.Name)

	if parent == nil then
		return nil
	end

	local part = Instance.new("Part")
	part.Size = Vector3.new(1, 1, 1)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Name = name
	part.CollisionGroup = "DroppedOre"

	do
		do
			local _3 = Instance.new("NumberValue")
			_3.Name = "Cash"
			_3.Value = 1
			_3.Parent = part
		end

		local folder_ = Instance.new("Folder")
		folder_.Name = "OreInfo"

		do
			do
				local _4 = Instance.new("NumberValue")
				_4.Name = "Created"
				_4.Value = os.time()
				_4.Parent = folder_
			end

			do
				local _5 = Instance.new("ObjectValue")
				_5.Name = "Origin"
				_5.Value = item
				_5.Parent = folder_
			end
		end

		folder_.Parent = part
	end

	part:AddTag("DroppedOre")
	part.Parent = parent
	local ore = rivet_as_kids(part, rivet_kids_Ore, false) or error("`part as? Ore` is nil")
	local player = owner_of(tycoon)

	if player == nil then
		return ore
	end

	ore:SetNetworkOwner(player)

	if player:FindFirstChild(`Badge{1612341794}`) == nil then
		ore:GetPropertyChangedSignal("Reflectance"):Connect(rivet_thread("`on` at ore.rivet:50", function()
			if ore.Reflectance >= 0.5 then
				rivet_child_sure(storage, "AwardBadge"):Invoke(player, 1612341794)
			end
		end))
	end

	return ore
end

@native local function Worth_roll(self: {any})
	local _6 = self[1]

	if _6 == "Fixed" then
		local worth = self[2]
		return worth
	else
		local low, high, times = self[2], self[3], self[4]
		return math.random(low, high) * times
	end
end

@native local function brick(name: string)
	return BrickColor.new(name).Color
end

@native local function drop_at(mine: {any}, item, at: CFrame)
	local ore = new_ore(item, item.Name)

	if ore == nil then
		return nil
	end

	rivet_child_sure(ore, "Cash").Value = Worth_roll(mine.worth)
	ore.Material = mine.material
	local color: Color3? = mine.color

	if color ~= nil then
		ore.Color = color
	end

	ore.Reflectance = mine.reflectance
	ore.Transparency = mine.transparency
	local mine_size: number = mine.size
	ore.Size = Vector3.new(mine_size, mine_size, mine_size)
	ore.CFrame = at - Vector3.new(0, mine.below, 0)

	for _, mark: string in mine.marks do
		do
			local _7 = Instance.new("BoolValue")
			_7.Name = mark
			_7.Value = true
			_7.Parent = ore
		end
	end

	local tag: string? = mine.tag

	if tag ~= nil then
		ore:AddTag(tag)
	end

	local lasts: number? = mine.lasts

	if lasts ~= nil then
		task.delay(lasts, rivet_thread("`after` at mine.rivet:94", function()
			ore:Destroy()
		end, true))
	end

	local then_ = mine["then"]

	if then_ ~= nil then
		then_(ore, item)
	end

	return ore
end

@native local function drop(mine: {any}, item, parts)
	for i = 1, mine.count do
		if i > 1 then
			task.wait(mine.apart)
		end

		local _8 = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

		if _8 == nil then
			continue
		end

		if not mine.quiet then
			local it = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it ~= nil then
				it:Play()
			end
		end
	end
end

local function base_of(item)
	return rivet_as_kids(item.Parent, rivet_kids_Tycoon)
end

local function ore_of_base(part, item)
	local ore = rivet_as_kids(part, rivet_kids_Ore, false)

	if ore == nil then
		return nil
	end

	local base = base_of(item)

	if base == nil then
		return nil
	end

	local island = rivet_as_kids(workspace, rivet_kids_Island, false)

	if island == nil then
		return nil
	end

	local folder = rivet_child_sure(island, "DroppedParts"):FindFirstChild(base.Name)

	if folder == nil then
		return nil
	end

	return if ore:IsDescendantOf(folder) then ore else nil
end

@native local function producing(item)
	local _10
	local it__
	local it_ = base_of(item)

	if it_ ~= nil then
		it__ = rivet_child(it_, "Producing", "BoolValue")
	else
		it__ = nil
	end

	if it__ ~= nil then
		_10 = it__.Value
	else
		_10 = nil
	end

	local _9 = _10

	if _9 == nil then
		_9 = false
	end

	return _9
end

@native local function copy_into(source, into)
	local copy = if source ~= nil then source:Clone() else nil

	if copy ~= nil then
		copy.Parent = into
	end
end

@native local function wait_while_there(ore)
	while ore.Parent ~= nil do
		task.wait(1)
	end
end

local function grow_later(ore, _)
	rivet_until(task.delay(30, rivet_thread("`after` at odd_mines.rivet:41", function()
		ore.Size *= 2
		local ore_Cash = rivet_child_sure(ore, "Cash")
		ore_Cash.Value *= 4
	end, true)), ore)
end

local function twin_at_drop2(ore, item)
	local second = rivet_child_sure(item, "Model"):FindFirstChild("Drop2")

	if second ~= nil and not second:IsA("BasePart") then
		second = nil
	end

	if second == nil then
		return
	end

	local twin = ore:Clone()

	if twin == nil then
		return
	end

	twin.CFrame = second.CFrame
	twin.Parent = ore.Parent
end

local function heavy(ore, _)
	ore.CustomPhysicalProperties = PhysicalProperties.new(8, 0.5, 0)
end

local function red_or_green(ore, _)
	ore.Color = brick(if math.random(1, 2) == 1 then "Bright red" else "Bright green")
end

local function from_orbit(ore, item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local off: vector = Vector3.new(math.random(-300, 300) / 50, math.random(50, 70), math.random(-300, 300) / 50)
	ore.CFrame = rivet_child_sure(parts, "Drop").CFrame + off
end

local function spinner(ore, item)
	ore.Size = Vector3.new(1, 0.5, 1)
	copy_into(rivet_child_sure(item, "Model"):FindFirstChild("Mesh"), ore)
end

local function thrown(ore, _)
	ore.AssemblyLinearVelocity = Vector3.new(math.random(-30, 30), math.random(-10, 10), math.random(-30, 30))
end

local function shot_burning(ore, item)
	local item_Model_ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model_, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local _11
	local it____ = item_Model_:FindFirstChild("FlamePart")

	if it____ ~= nil then
		_11 = it____:FindFirstChild("Fire")
	else
		_11 = nil
	end

	copy_into(_11, ore)
	local thump
	local it_____ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

	if it_____ ~= nil then
		thump = it_____:Clone()
	else
		thump = nil
	end

	if thump ~= nil then
		thump.Parent = ore
		thump:Play()
	end

	ore.AssemblyLinearVelocity = rivet_child_sure(parts, "Drop").CFrame.LookVector * math.random(45, 75) + Vector3.new(0, 20, 0)
end

local function by_clovers(ore, item)
	local _12 = base_of(item)

	if _12 == nil then
		return
	end

	local owner = rivet_as_kids(owner_of(_12), rivet_kids_Miner, false)

	if owner == nil then
		return
	end

	local clovers: number
	local it______ = rivet_child(owner, "Clovers", "IntValue")

	if it______ ~= nil then
		clovers = it______.Value
	else
		clovers = nil
	end

	if clovers == nil then
		clovers = 0
	end

	rivet_child_sure(ore, "Cash").Value = 2500 * (clovers * 2 + 1)
	ore.Reflectance = math.min(clovers, 100) / 200
end

local function by_crystals(ore, item)
	local _13 = base_of(item)

	if _13 == nil then
		return
	end

	local owner = rivet_as_kids(owner_of(_13), rivet_kids_Miner, false)

	if owner == nil then
		return
	end

	local crystals: number
	local it_______ = rivet_child(owner, "Crystals", "NumberValue")

	if it_______ ~= nil then
		crystals = it_______.Value
	else
		crystals = nil
	end

	if crystals == nil then
		crystals = 0
	end

	local _14 = if crystals >= 10000 then {10000, 500000000} else if crystals >= 1000 then {1000, 50000000} else if crystals >= 100 then {100, 5000000} else if crystals >= 10 then {50, 1000000} else {1, 500000}
	local low: number, high: number = _14[1], _14[2]
	rivet_child_sure(ore, "Cash").Value = math.random(low, high)
end

@native local function for_the_poor(ore, item)
	local holder = rivet_child_sure(item, "Model"):FindFirstChild("DropperScript")
	copy_into(if holder ~= nil then holder:FindFirstChild("face") else nil, ore)
	local _15 = base_of(item)

	if _15 == nil then
		return
	end

	local owner = owner_of(_15)

	if owner == nil then
		return
	end

	local purse = purse_of(owner)

	if purse == nil then
		warn("Mine could not find owner")
		rivet_child_sure(ore, "Cash").Value = 10000
		return
	end

	local money_: number = (purse or error("`purse` is nil")).Value
	local steps: {any} = {{1000, 50000, 0}, {1000000, 10000, 0}, {100000000, 100000, 0}, {100000000000, 1000000, 0}, {1000000000000000, 10000000, 0}, {100000000000000000, 25000000, 0}, {100000000000000000000, 100000000, 0.1}, {1e27, 250000000, 0.12}}

	for _, below_worth_shine in steps do
		local below: number = below_worth_shine[1]
		local worth: number = below_worth_shine[2]
		local shine: number = below_worth_shine[3]

		if money_ < below then
			rivet_child_sure(ore, "Cash").Value = worth
			ore.Reflectance = shine
			return
		end
	end

	rivet_child_sure(ore, "Cash").Value = 500000000
	ore.Reflectance = 0.2
	copy_into(if holder ~= nil then holder:FindFirstChild("Mesh") else nil, ore)
end

local function by_twitch(ore, item)
	local _16 = base_of(item)

	if _16 == nil then
		return
	end

	local owner = rivet_as_kids(owner_of(_16), rivet_kids_Miner, false)

	if owner == nil then
		return
	end

	local ore_Cash_ = rivet_child_sure(ore, "Cash")
	local _17 = ore_Cash_.Value
	local _19
	local it__________ = rivet_child(owner, "TwitchPoints", "NumberValue")

	if it__________ ~= nil then
		_19 = it__________.Value
	else
		_19 = nil
	end

	local _18 = _19

	if _18 == nil then
		_18 = 0
	end

	ore_Cash_.Value = _17 * (1 + _18 / 7)
	ore.Reflectance = math.random(0, 5) / 100

	do
		local _20 = Instance.new("PointLight")
		_20.Brightness = 0.2
		_20.Parent = ore
	end
end

local function radiant(ore, item)
	local times: number = math.random(1, 10)
	ore.Reflectance = (times - 1) * 0.1
	rivet_child_sure(ore, "Cash").Value = math.random(10, 3000) * 100 * times
	local source
	local it___________ = rivet_child_sure(item, "Model"):FindFirstChild("LightSource")

	if it___________ ~= nil then
		source = it___________:FindFirstChild("PointLight")
	else
		source = nil
	end

	if source ~= nil and not source:IsA("PointLight") then
		source = nil
	end

	if source == nil then
		return
	end

	local light = source:Clone()

	if light == nil then
		return
	end

	light.Range = 12 * times
	light.Brightness = 1.5 * times
	light.Parent = ore
end

local function wub_ore(ore, _)
	ore.Transparency = math.random(1, 5) / 10
	ore.Reflectance = (math.random(1, 20) - 1) / 20
	ore.Size = Vector3.new(1, 1.5, 1)
end

local function wub(item)
	local _21 = base_of(item)

	if _21 == nil then
		return
	end

	local owner = owner_of(_21)

	if owner == nil then
		return
	end

	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local tag = owner:FindFirstChild("Wub")

	if tag ~= nil and not tag:IsA("BoolValue") then
		tag = nil
	end

	if tag == nil then
		local _22 = Instance.new("BoolValue")
		_22.Name = "Wub"
		_22.Value = false
		_22.Parent = owner
		tag = _22
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:203", @native function()
		while true do
			task.wait(math.random(3, 6))

			if not tag.Value then
				tag.Value = true
				local it____________ = rivet_child_sure(parts, "Drop"):FindFirstChild("Wub")

				if it____________ ~= nil and not it____________:IsA("Sound") then
					it____________ = nil
				end

				if it____________ ~= nil then
					it____________:Play()
				end

				rivet_child_sure(remotes, "Wub"):FireClient(owner)
				task.wait(4)
				tag.Value = false
			end
		end
	end)), item))
end

local function present(ore, item)
	local chance: number = math.random(1, 15)

	if chance <= 7 then
		ore.Color = brick("Lime green")
		return
	end

	if chance <= 14 then
		ore.Color = brick("Really red")
		return
	end

	ore.Color = brick("Lily white")
	local folder = ore.Parent

	rivet_until(task.delay(math.random(2, 20), rivet_thread("`after` at odd_mines.rivet:236", function()
		if ore.Parent ~= folder then
			return
		end

		local at: CFrame = ore.CFrame
		ore.Anchored = true
		ore.CanCollide = false
		ore.Size = Vector3.new(3, 3, 3)
		ore.Transparency = 0.4
		ore.CFrame = at

		ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:248", function(hit)
			local gift = rivet_as_kids(hit, rivet_kids_Ore, false)

			if gift == nil then
				return
			end

			local count = gift:FindFirstChild("XMASGIFT")

			if count ~= nil and not count:IsA("IntValue") then
				count = nil
			end

			if count == nil then
				local _23 = Instance.new("IntValue")
				_23.Name = "XMASGIFT"
				_23.Value = 0
				_23.Parent = gift
				count = _23
			end

			count.Value += 1

			if count.Value <= 5 then
				local gift_Cash = rivet_child_sure(gift, "Cash")
				gift_Cash.Value *= 1.07
				gift.Reflectance += 0.03
			end
		end, true))

		task.delay(30, rivet_thread("`after` at odd_mines.rivet:265", function()
			ore:Destroy()
		end, true))
	end, true)), ore)
end

local function scorpium(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local dropped: number = 0

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:277", @native function()
		task.wait(math.random(1, 1000) / 500)

		while true do
			task.wait(if dropped >= 12598 then 0.6 else 1)

			if not producing(item) then
				continue
			end

			local ore = new_ore(item, item.Name)

			if ore == nil then
				continue
			end

			local _24 = rivet_child_sure(ore, "Cash")
			local _25 = math.floor(1000000000 * (dropped ^ 1.2 / 1000))
			if _25 * 0 ~= 0 then rivet_whole("math.floor") end
			_24.Value = _25
			ore.Material = Enum.Material.Neon
			ore.Reflectance = 0.25
			ore.Transparency = 0.7 - dropped / 21600
			ore.Color = brick("Bright orange")
			ore.CFrame = rivet_child_sure(parts, "Drop").CFrame
			local it_____________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it_____________ ~= nil then
				it_____________:Play()
			end

			if dropped <= 12600 then
				dropped += 1
			end
		end
	end)), item))
end

local function superunobtainium(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local mine: {any} = {worth = {"Between", 30000, 4500000, 1}, material = Enum.Material.Foil, color = brick("Hot pink"), reflectance = 1, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:315", @native function()
		task.wait(math.random(1, 1000) / 500)
		local _27 = base_of(item)

		if _27 == nil then
			return
		end

		local _26 = owner_of(_27)

		if _26 == nil then
			return
		end

		while true do
			task.wait(math.random(1, 10) / 5)

			if producing(item) then
				local _28 = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

				if _28 == nil then
					continue
				end

				local it______________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

				if it______________ ~= nil then
					it______________:Play()
				end
			end
		end
	end)), item))
end

local function onyx(item)
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:332", @native function()
		task.wait(math.random(1, 1000) / 500)

		while true do
			task.wait(1)

			if not producing(item) then
				continue
			end

			for _, name: string in {"Drop1", "Drop2"} do
				local at = rivet_child_sure(item, "Model"):FindFirstChild(name)

				if at ~= nil and not at:IsA("BasePart") then
					at = nil
				end

				if at == nil then
					continue
				end

				local ore = new_ore(item, item.Name)

				if ore == nil then
					continue
				end

				local size: number = math.random(60, 200) / 100
				ore.Material = Enum.Material.Foil
				ore.Color = Color3.new(0, 0, 0)
				rivet_child_sure(ore, "Cash").Value = 25000000000000 * size ^ 3
				ore.Size = Vector3.new(size, size, size)
				ore.CFrame = at.CFrame - Vector3.new(0, size, 0)
				local it_______________ = at:FindFirstChild("Thump")

				if it_______________ ~= nil and not it_______________:IsA("Sound") then
					it_______________ = nil
				end

				if it_______________ ~= nil then
					it_______________:Play()
				end
			end
		end
	end)), item))
end

local function at_each_drop(item, mine: {any}, seconds: number, also_at_drop: boolean)
	local item_Model__ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model__, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local drops = item_Model__:FindFirstChild("Drops")

	if drops == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:362", @native function()
		task.wait(math.random(1, 1000) / 500)

		while true do
			task.wait(seconds)

			if not producing(item) then
				continue
			end

			if also_at_drop then
				drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)
			end

			for _, point in drops:GetChildren() do
				local at = point

				if not at:IsA("BasePart") then
					at = nil
				end

				if at == nil then
					continue
				end

				drop_at(mine, item, at.CFrame)
			end

			local it________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it________________ ~= nil then
				it________________:Play()
			end
		end
	end)), item))
end

local function hades_fang(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local mine: {any} = {worth = {"Fixed", 10000000}, material = Enum.Material.Granite, color = brick("White"), size = 1.2, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:398", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		while true do
			if not producing(item) then
				task.wait(1)
				continue
			end

			local dropped = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

			if dropped == nil then
				task.wait(1)
				continue
			end

			local fang = dropped or error("`dropped` is nil")
			fang.CollisionGroup = "Default"
			local it_________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it_________________ ~= nil then
				it_________________:Play()
			end

			fang.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:419", @native function(hit)
				local other = ore_of_base(hit, item)

				if other == nil then
					return
				end

				for _, child in other:GetChildren() do
					if child.Name == "Cash" or child.Name == "Tracker" or child.Name == "OreInfo" then
						continue
					end

					local had = fang:FindFirstChild(child.Name)

					if had == nil then
						child.Parent = fang
					else
						local count = had

						if count ~= nil and not count:IsA("IntValue") then
							count = nil
						end

						if count ~= nil then
							local _29 = count.Value
							local _31
							local it__________________ = child

							if not it__________________:IsA("IntValue") then
								it__________________ = nil
							end

							if it__________________ ~= nil then
								_31 = it__________________.Value
							else
								_31 = nil
							end

							local _30 = _31

							if _30 == nil then
								_30 = 0
							end

							count.Value = _29 + _30
						else
							local count = had

							if count ~= nil and not count:IsA("NumberValue") then
								count = nil
							end

							if count ~= nil then
								local _32 = count.Value
								local _34
								local it___________________ = child

								if not it___________________:IsA("NumberValue") then
									it___________________ = nil
								end

								if it___________________ ~= nil then
									_34 = it___________________.Value
								else
									_34 = nil
								end

								local _33 = _34

								if _33 == nil then
									_33 = 0
								end

								count.Value = _32 + _33
							end
						end
					end
				end

				local fang_Cash = rivet_child_sure(fang, "Cash")
				local _35 = fang_Cash.Value
				local _36 = math.ceil(rivet_child_sure(other, "Cash").Value * 1.2)
				if _36 * 0 ~= 0 then rivet_whole("math.ceil") end
				fang_Cash.Value = _35 + _36

				if other.Reflectance > 0 then
					fang.Reflectance += other.Reflectance
				end

				other:Destroy()
			end, true))

			wait_while_there(fang)
		end
	end)), item))
end

local function autumn_breeze(item)
	local item_Model___ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model___, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local _37 = item_Model___:GetChildren()
	local _38 = {}
	local _39 = 0

	for _, child in _37 do
		if child.Name == "Leaf" then
			_39 += 1
			_38[_39] = child
		end
	end

	local leaves: {any} = _38
	local mine: {any} = {worth = {"Fixed", 0}, material = Enum.Material.Grass, color = brick("Deep orange"), size = 1.3, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:465", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		while #leaves > 0 do
			if not producing(item) then
				task.wait(1)
				continue
			end

			local leaf = rivet_list_remove(leaves, math.random(1, #leaves))
			leaf:Destroy()
			local dropped = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

			if dropped == nil then
				task.wait(1)
				continue
			end

			local ore = dropped or error("`dropped` is nil")
			ore.CollisionGroup = "Default"
			local it____________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it____________________ ~= nil then
				it____________________:Play()
			end

			local _40 = base_of(item)

			if _40 == nil then
				return
			end

			local owner = owner_of(_40)
			local upgraded: boolean = false

			ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:491", function(hit)
				if upgraded then
					return
				end

				local other = ore_of_base(hit, item)

				if other == nil then
					return
				end

				local breeze = other:FindFirstChild("Breeze")

				if breeze ~= nil and not breeze:IsA("IntValue") then
					breeze = nil
				end

				if ((if breeze ~= nil then breeze.Value else nil) or 0) >= 7 then
					return
				end

				upgraded = true
				rivet_child_sure(storage, "Currency"):Fire(owner, other, "+50%", Color3.new(1, 0.7, 0.3), 1, 148746016)
				local other_Cash = rivet_child_sure(other, "Cash")
				other_Cash.Value *= 1.5
				other.Reflectance += 0.1
				local had = breeze

				if had ~= nil then
					had.Value += 1
				else
					do
						local _41 = Instance.new("IntValue")
						_41.Name = "Breeze"
						_41.Parent = other
					end
				end

				ore:Destroy()
			end, true))

			wait_while_there(ore)
			task.wait(2)
		end
	end)), item))
end

@native local function boomite(item)
	local emitter = rivet_child_sure(item, "Model"):FindFirstChild("Emitt")

	if emitter == nil then
		return
	end

	local mine: {any} = {worth = {"Fixed", 5000000}, material = Enum.Material.Granite, color = brick("Deep orange"), below = 0.1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	for i = 1, 4 do
		local at = rivet_child_sure(item, "Model"):FindFirstChild(`Drop{i}`)

		if at ~= nil and not at:IsA("BasePart") then
			at = nil
		end

		if at == nil then
			continue
		end

		task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:538", @native function()
			task.wait(math.random(1, 1000) / 500)

			while true do
				if producing(item) then
					local ore = drop_at(mine, item, at.CFrame)

					if ore ~= nil then
						copy_into(emitter:FindFirstChild("Fire"), ore)
						local boom
						local it______________________ = emitter:FindFirstChild("Explode")

						if it______________________ ~= nil then
							boom = it______________________:Clone()
						else
							boom = nil
						end

						if boom ~= nil and not boom:IsA("Sound") then
							boom = nil
						end

						local sound = boom

						if sound ~= nil then
							sound.Parent = ore
						end

						local it_______________________ = at:FindFirstChild("Thump")

						if it_______________________ ~= nil and not it_______________________:IsA("Sound") then
							it_______________________ = nil
						end

						if it_______________________ ~= nil then
							it_______________________:Play()
						end

						ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:553", function(hit)
							if hit:FindFirstChild("Fuel") == nil then
								return
							end

							hit:Destroy()

							do
								local _42 = Instance.new("Explosion")
								_42.Position = ore.Position
								_42.Parent = workspace
							end

							local it________________________ = boom

							if it________________________ ~= nil then
								it________________________:Play()
							end

							if math.random(2, 9) == 7 then
								ore:Destroy()
							else
								local ore_Cash__ = rivet_child_sure(ore, "Cash")

								if ore_Cash__.Value < 1e25 then
									ore_Cash__.Value *= 10
									ore.Reflectance += 0.3
								end
							end
						end, true))

						wait_while_there(ore)
					end
				end

				task.wait(1)
			end
		end)), item))
	end
end

local function symmetrium(item, rate: number, counts_drops: boolean)
	local item_Model____ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model____, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local _43 = item_Model____:GetChildren()
	local _44 = {}
	local _45 = 0

	for _, child in _43 do
		if child:FindFirstChild("Fire") ~= nil then
			_45 += 1
			_44[_45] = child
		end
	end

	local fires: {any} = _44
	local dropped: number = 0

	@native local function burn_(lit: boolean)
		for _, part in fires do
			local fire = part:FindFirstChild("Fire")

			if fire ~= nil and not fire:IsA("Fire") then
				fire = nil
			end

			if fire ~= nil then
				fire.Enabled = lit
			end
		end
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:595", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		while true do
			task.wait()

			if not producing(item) then
				continue
			end

			local ore = new_ore(item, item.Name)

			if ore == nil then
				continue
			end

			if counts_drops and dropped <= 500 then
				dropped += 1
			end

			rivet_child_sure(ore, "Cash").Value = math.random(10000000) * 1000 * (if counts_drops then dropped / 100 + 1 else 1)
			local _46
			local it_________________________ = rivet_child_sure(item, "Model"):FindFirstChild("FirePart")

			if it_________________________ ~= nil then
				_46 = it_________________________:FindFirstChild("Fire")
			else
				_46 = nil
			end

			copy_into(_46, ore)
			ore.Material = Enum.Material.Neon
			ore.Color = brick("Dark blue")
			ore.CFrame = rivet_child_sure(parts, "Drop").CFrame
			local it__________________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it__________________________ ~= nil then
				it__________________________:Play()
			end

			local folder = ore.Parent
			local grown: number = 0
			burn_(true)

			while true do
				task.wait(1)

				if ore.Parent ~= folder or folder == nil then
					break
				end

				if grown < 400 then
					local ore_Cash___ = rivet_child_sure(ore, "Cash")
					ore_Cash___.Value *= rate
					grown += 1
				else
					burn_(false)
				end
			end
		end
	end)), item))
end

local function symmetryte(item)
	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local base = base_of(item)

	if base == nil then
		return
	end

	local ores: {any} = {}

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:646", @native function()
		task.wait(math.random(1, 1000) / 500 + 1)

		for _, other in base:GetChildren() do
			if other.Name == item.Name and other ~= item then
				return
			end
		end

		while true do
			task.wait(1)
			local i: number = 1

			while i <= #ores do
				local ore = ores[i] or rivet_past_end(ores, i)
				local folder
				local it___________________________ = rivet_as_kids(workspace, rivet_kids_Island, false)

				if it___________________________ ~= nil then
					folder = rivet_child_sure(it___________________________, "DroppedParts"):FindFirstChild(base.Name)
				else
					folder = nil
				end

				if ore.Parent == nil or ore.Parent ~= folder then
					rivet_list_remove(ores, i)
					continue
				end

				local count = ore:FindFirstChild("SymCount")

				if count ~= nil and not count:IsA("IntValue") then
					count = nil
				end

				if count ~= nil then
					if count.Value < 400 then
						count.Value += 1
						local ore_Cash____ = rivet_child_sure(ore, "Cash")
						local _47 = math.ceil(ore_Cash____.Value * 1.013)
						if _47 * 0 ~= 0 then rivet_whole("math.ceil") end
						ore_Cash____.Value = _47
					end
				end

				i += 1
			end

			local ore = new_ore(item, item.Name)

			if ore == nil then
				continue
			end

			do
				local _48 = Instance.new("IntValue")
				_48.Name = "SymCount"
				_48.Parent = ore
			end

			rivet_child_sure(ore, "Cash").Value = math.random(10000000) * 5000
			local fire
			local it____________________________ = rivet_child_sure(item, "Model"):FindFirstChild("FirePart")

			if it____________________________ ~= nil then
				fire = it____________________________:FindFirstChild("Fire")
			else
				fire = nil
			end

			copy_into(fire, ore)
			copy_into(fire, ore)
			ore.Material = Enum.Material.Neon
			ore.Color = brick("Dark blue")
			local it_____________________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

			if it_____________________________ ~= nil then
				it_____________________________:Play()
			end

			ore.CFrame = rivet_child_sure(parts, "Drop").CFrame
			table.insert(ores, ore)
		end
	end)), item))
end

local function spook_demon(item)
	local item_Model_____ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model_____, rivet_kids_Haunted, false)

	if parts == nil then
		return
	end

	local drop_ = rivet_as_kids(item_Model_____, rivet_kids_Dropper, false)

	if drop_ == nil then
		return
	end

	local mine: {any} = {worth = {"Fixed", 0}, material = Enum.Material.Neon, color = brick("Alder"), transparency = 0.6, reflectance = 0.04, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	@native local function ghost_at(position: vector)
		local ghost = rivet_child_sure(parts, "Ghost"):Clone()

		if ghost == nil then
			return
		end

		ghost.Parent = rivet_child_sure(parts, "Ghosts")
		ghost.CFrame = CFrame.new(position - Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, math.rad(math.random(0, 359)), 0)
		ghost.CanCollide = false
		ghost.Anchored = true
		local id: string = HttpService:GenerateGUID(false)

		ghost.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:726", function(hit)
			local ore = rivet_as_kids(hit, rivet_kids_Ore, false)

			if ore == nil then
				return
			end

			local count = ore:FindFirstChild("ghostCount")

			if count ~= nil and not count:IsA("IntValue") then
				count = nil
			end

			if count == nil then
				local _49 = Instance.new("IntValue")
				_49.Name = "ghostCount"
				_49.Parent = ore
				count = _49
			end

			if ore:FindFirstChild(id) == nil and count.Value <= 10 then
				do
					local _50 = Instance.new("IntValue")
					_50.Name = id
					_50.Parent = ore
				end

				count.Value += 1
				local ore_Cash_____ = rivet_child_sure(ore, "Cash")
				local _51 = math.floor(ore_Cash_____.Value * 2)
				if _51 * 0 ~= 0 then rivet_whole("math.floor") end
				ore_Cash_____.Value = _51
				ore.Reflectance += 0.01
			end
		end, true))

		rivet_tag(ghost, "Ghost")
		local count: number = 0
		local oldest = nil

		for _, one in rivet_tagged("Ghost", "BasePart") do
			count += 1
			oldest = oldest or one
		end

		if count >= 6 then
			local it______________________________ = oldest

			if it______________________________ ~= nil then
				it______________________________:Destroy()
			end
		end
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:756", @native function()
		task.wait(math.random(1, 1000) / 500)
		local _52 = base_of(item)

		if _52 == nil then
			return
		end

		local owner = rivet_as_kids(owner_of(_52), rivet_kids_Miner, false)

		if owner == nil then
			return
		end

		while true do
			task.wait(1)

			if owner.Parent == nil then
				return
			end

			if not producing(item) then
				continue
			end

			local ore = drop_at(mine, item, rivet_child_sure(drop_, "Drop").CFrame)

			if ore == nil then
				continue
			end

			local owner_Crates = rivet_child(owner, "Crates", "IntValue")
			local inferno: number
			local it________________________________ = if owner_Crates ~= nil then rivet_child(owner_Crates, "Inferno", "IntValue") else nil

			if it________________________________ ~= nil then
				inferno = it________________________________.Value
			else
				inferno = nil
			end

			if inferno == nil then
				inferno = 0
			end

			local pumpkin: number
			local it__________________________________ = if owner_Crates ~= nil then rivet_child(owner_Crates, "Pumpkin", "IntValue") else nil

			if it__________________________________ ~= nil then
				pumpkin = it__________________________________.Value
			else
				pumpkin = nil
			end

			if pumpkin == nil then
				pumpkin = 0
			end

			local rebirths: number
			local it___________________________________ = rivet_child(owner, "Rebirths", "IntValue")

			if it___________________________________ ~= nil then
				rebirths = it___________________________________.Value
			else
				rebirths = nil
			end

			if rebirths == nil then
				rebirths = 0
			end

			rivet_child_sure(ore, "Cash").Value = 100000000 * (inferno + 1) * (pumpkin + 1) * rivet_child_sure(remotes, "MOTD").Value * (rebirths + 1)

			ore.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:777", function(hit)
				if hit:FindFirstChild("Fuel") == nil then
					return
				end

				hit:Destroy()
				ghost_at(ore.Position)
				ore:Destroy()
			end, true))
		end
	end)), item))
end

local function spook_lord(item)
	local item_Model______ = rivet_child_sure(item, "Model")
	local parts = rivet_as_kids(item_Model______, rivet_kids_Haunted, false)

	if parts == nil then
		return
	end

	local drop_ = rivet_as_kids(item_Model______, rivet_kids_Dropper, false)

	if drop_ == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_mines.rivet:796", @native function()
		task.wait(math.random(1, 1000) / 500)
		local _53 = base_of(item)

		if _53 == nil then
			return
		end

		local owner = rivet_as_kids(owner_of(_53), rivet_kids_Miner, false)

		if owner == nil then
			return
		end

		while true do
			task.wait(1)

			if owner.Parent == nil then
				return
			end

			for i = 1, 2 do
				if not producing(item) then
					continue
				end

				local ore = new_ore(item, item.Name)

				if ore == nil then
					continue
				end

				local inferno: number
				local it_____________________________________
				local it____________________________________ = rivet_child(owner, "Crates", "IntValue")

				if it____________________________________ ~= nil then
					it_____________________________________ = rivet_child(it____________________________________, "Inferno", "IntValue")
				else
					it_____________________________________ = nil
				end

				if it_____________________________________ ~= nil then
					inferno = it_____________________________________.Value
				else
					inferno = nil
				end

				if inferno == nil then
					inferno = 0
				end

				local rebirths: number
				local it______________________________________ = rivet_child(owner, "Rebirths", "IntValue")

				if it______________________________________ ~= nil then
					rebirths = it______________________________________.Value
				else
					rebirths = nil
				end

				if rebirths == nil then
					rebirths = 0
				end

				rivet_child_sure(ore, "Cash").Value = 1000000 * (inferno + 1) * rivet_child_sure(remotes, "MOTD").Value * (rebirths + 1)
				ore.Material = Enum.Material.Neon
				ore.Transparency = 0.6
				ore.Reflectance = 0.06

				if i == 1 then
					ore.Color = brick("Alder")
					ore.CFrame = rivet_child_sure(drop_, "Drop").CFrame - Vector3.new(0, 1, 0)
				else
					ore.Color = brick("Bright red")
					ore.CFrame = rivet_child_sure(drop_, "Drop").CFrame + Vector3.new(math.random(-20, 20), math.random(-3, 10), math.random(-20, 20))
					ore.Rotation = Vector3.new(math.random(-180, 180), math.random(-180, 180), math.random(-180, 180))
					local scale: number = math.random(1, 15) / 3
					local ore_Cash______ = rivet_child_sure(ore, "Cash")
					ore_Cash______.Value *= scale
					ore.Size = Vector3.new(scale, scale, scale)
					ore.Transparency = 1 - scale / 10
				end

				if math.random(1, 100) ~= 77 then
					continue
				end

				local ghost = rivet_child_sure(parts, "Ghost"):Clone()

				if ghost == nil then
					continue
				end

				ghost.Parent = rivet_child_sure(parts, "Ghosts")
				ghost.CFrame = rivet_child_sure(parts, "Ghost").CFrame + Vector3.new(math.random(-60, 60), math.random(-12, -5), math.random(-60, 60))
				ghost.Rotation = Vector3.new(math.random(-180, 180), math.random(-180, 180), 0)

				ghost.Touched:Connect(rivet_thread("`on` at odd_mines.rivet:842", function(hit)
					local lifted = rivet_as_kids(hit, rivet_kids_Ore, false)

					if lifted == nil then
						return
					end

					if lifted:FindFirstChild("Ghosted") == nil then
						do
							local _54 = Instance.new("BoolValue")
							_54.Name = "Ghosted"
							_54.Parent = lifted
						end

						local lifted_Cash = rivet_child_sure(lifted, "Cash")
						local _55 = math.floor(lifted_Cash.Value * 3)
						if _55 * 0 ~= 0 then rivet_whole("math.floor") end
						lifted_Cash.Value = _55
						lifted.Reflectance += 0.04
					end
				end, true))

				task.delay(math.random(30, 200), rivet_thread("`after` at odd_mines.rivet:852", function()
					ghost:Destroy()
				end, true))
			end
		end
	end)), item))
end

@native local function dragonglass(item, parts, streak: {any})
	local streak_calls: number = streak.calls

	if streak_calls <= 1000 then
		streak.calls = streak_calls + 1
	end

	local streak_calls_: number = streak.calls
	local now: number = streak_calls_

	task.delay(5, rivet_thread("`after` at odd_mines.rivet:869", function()
		if streak.calls == now then
			streak.calls = 0
		end
	end, true))

	local mine: {any} = {worth = {"Fixed", 4000000000 * streak_calls_}, material = Enum.Material.Granite, color = brick("Alder"), below = 2, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}

	for i = 1, 3 do
		local ore = drop_at(mine, item, rivet_child_sure(parts, "Drop").CFrame)

		if ore == nil then
			continue
		end

		if i ~= 2 then
			ore.Reflectance = 0.2
		end

		local it_______________________________________ = rivet_child(rivet_child_sure(parts, "Drop"), "Thump", "Sound")

		if it_______________________________________ ~= nil then
			it_______________________________________:Play()
		end

		task.wait(0.1)
	end
end

@native local function octagnium(item)
	local _56 = rivet_child_sure(item, "Model"):GetChildren()
	local _57 = {}
	local _58 = 0

	for _, child in _56 do
		if child.Name == "Drop" then
			_58 += 1
			_57[_58] = child
		end
	end

	local drops: {any} = _57

	for i = 1, #drops do
		local at = drops[i] or rivet_past_end(drops, i)

		if not at:IsA("BasePart") then
			at = nil
		end

		if at == nil then
			continue
		end

		local mine: {any} = {worth = {"Fixed", 10000000000 * i * 1000}, material = Enum.Material.Neon, color = brick("Alder"), reflectance = 1.5, below = 2, when = {"Every", 2}, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}
		drop_at(mine, item, at.CFrame)
		local it________________________________________ = at:FindFirstChild("Thump")

		if it________________________________________ ~= nil and not it________________________________________:IsA("Sound") then
			it________________________________________ = nil
		end

		if it________________________________________ ~= nil then
			it________________________________________:Play()
		end

		task.wait()
		task.wait(0.15)
	end
end

local function every(seconds: number, turn, life)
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

local mines: {any} = {["'Ol Faithful"] = {worth = {"Fixed", 25000000}, material = Enum.Material.CorrodedMetal, below = 1, ["then"] = grow_later, when = {"Every", 2}, start = 2, count = 1, apart = 0, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Clovium Mine"] = {worth = {"Fixed", 2500}, when = {"Every", 1}, material = Enum.Material.Cobblestone, color = brick("Bright green"), below = 1, ["then"] = by_clovers, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Copper Mine"] = {worth = {"Fixed", 20}, when = {"Every", 7}, count = 3, apart = 0.1, material = Enum.Material.Slate, color = brick("Nougat"), below = 1, start = 2, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Crucible Iron Mine"] = {worth = {"Fixed", 2}, when = {"Every", 3}, ["then"] = twin_at_drop2, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Diamond Mine"] = {worth = {"Fixed", 500}, material = Enum.Material.Foil, color = brick("Teal"), size = 0.7, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Emerald Mine"] = {worth = {"Fixed", 4000}, when = {"Every", 2.5}, material = Enum.Material.Foil, color = Color3.new(0, 1, 0.5490196078431373), size = 1.4, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Gargantium Mine"] = {worth = {"Fixed", 1e22}, when = {"Every", 0.3}, start = 0.6, material = Enum.Material.Neon, color = Color3.fromRGB(190, 104, 98), reflectance = -0.2, transparency = 0.3, size = 1.8, tag = "Gargantium", ["then"] = heavy, count = 1, apart = 0, below = 0, marks = {}, lasts = nil, quiet = false, owned = false}, ["Giftium Mine"] = {worth = {"Fixed", 5000}, when = {"Every", 1}, material = Enum.Material.Granite, below = 1, ["then"] = red_or_green, start = 2, count = 1, apart = 0, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Gold Excavator"] = {worth = {"Fixed", 250}, when = When_Clicked, material = Enum.Material.Foil, color = brick("New Yeller"), size = 2, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Incendium Mine"] = {worth = {"Between", 9000000, 90000000, 50000}, when = {"Every", 0.13}, material = Enum.Material.Neon, color = brick("Dark blue"), reflectance = 1, transparency = 0.5, quiet = true, ["then"] = shot_burning, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, owned = false}, ["Iron Excavator"] = {worth = {"Fixed", 20}, when = When_Clicked, size = 2, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Newtonium Excavator"] = {worth = {"Fixed", 45000000000000}, when = When_Clicked, material = Enum.Material.Foil, color = brick("Lime green"), reflectance = 0.4, transparency = 0.2, size = 2, start = 2, count = 1, apart = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Noobite Mine"] = {worth = {"Fixed", 10000}, color = brick("Bright yellow"), below = 1, ["then"] = for_the_poor, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Orbital Antimatter Uplink"] = {worth = {"Fixed", 100000}, color = brick("Royal purple"), transparency = 0.7, ["then"] = from_orbit, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Osmium Excavator"] = {worth = {"Fixed", 40000}, when = When_Clicked, material = Enum.Material.Pebble, color = brick("White"), size = 2, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Plutonium Excavator"] = {worth = {"Fixed", 20000}, when = When_Clicked, material = Enum.Material.Granite, color = brick("Royal purple"), size = 2, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Precursor Mine"] = {worth = {"Between", 1000000, 5000000, 1000}, material = Enum.Material.Neon, color = Color3.fromRGB(226, 155, 64), transparency = 0.2, tag = "Precursor", when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, size = 1, below = 0, marks = {}, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Radium Mine"] = {worth = {"Fixed", 0}, when = {"Every", 4}, count = 5, material = Enum.Material.Foil, color = brick("New Yeller"), transparency = 0.2, below = 1, ["then"] = radiant, owned = true, start = 2, apart = 0, reflectance = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Remote Ambrosia Mine"] = {worth = {"Fixed", 800000000}, when = When_Called, material = Enum.Material.Granite, color = brick("Bright yellow"), size = 1.4, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Diamond Mine"] = {worth = {"Fixed", 1000}, when = When_Called, material = Enum.Material.Foil, color = brick("Teal"), size = 1.2, below = 2, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Iron Mine"] = {worth = {"Fixed", 10}, when = When_Called, size = 1.4, below = 2, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Opal Mine"] = {worth = {"Fixed", 16000}, when = When_Called, material = Enum.Material.CorrodedMetal, color = brick("Alder"), size = 0.8, below = 2, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Remote Osmium Mine"] = {worth = {"Fixed", 25000}, when = When_Called, material = Enum.Material.Pebble, color = brick("Light stone grey"), size = 1.4, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Santa's Workshop"] = {worth = {"Fixed", 550000000}, when = {"Every", 0.6}, material = Enum.Material.Fabric, reflectance = 0.1, below = 1, quiet = true, ["then"] = present, start = 2, count = 1, apart = 0, color = nil, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, owned = false}, ["Spinnerite Mine"] = {worth = {"Fixed", 500}, below = 1, ["then"] = spinner, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Spookmaster-5000"] = {worth = {"Fixed", 950000000}, when = {"Every", 0.3}, color = Color3.new(0, 0, 0), reflectance = 0.1, transparency = 0.99, below = 1, quiet = true, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, size = 1, marks = {}, tag = nil, lasts = nil, owned = false, ["then"] = nil}, ["Twitchite Mine"] = {worth = {"Between", 50000, 3000000, 200}, when = {"Every", 0.7}, material = Enum.Material.Sand, color = brick("Magenta"), below = 1, ["then"] = by_twitch, owned = true, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Unobtanium Mine"] = {worth = {"Fixed", 1}, material = Enum.Material.Foil, color = brick("Hot pink"), reflectance = 0.7, below = 1, ["then"] = by_crystals, owned = true, when = {"Every", 2}, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Wubium Mine"] = {worth = {"Between", 300000, 800000, 1000}, when = {"Every", 0.1}, count = 3, color = brick("Bright purple"), ["then"] = wub_ore, owned = true, start = 2, apart = 0, material = Enum.Material.Plastic, reflectance = 0, transparency = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false}, ["Yunium Mine"] = {worth = {"Between", 50000, 5000000, 500}, when = {"Every", 1}, material = Enum.Material.Neon, transparency = 0.3, color = brick("New Yeller"), ["then"] = thrown, start = 2, count = 1, apart = 0, reflectance = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false}, ["Ambrosia Mine"] = {worth = {"Fixed", 495000000}, when = {"Every", 1}, material = Enum.Material.Granite, color = brick("Bright yellow"), size = 0.7, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Atomium Mine"] = {worth = {"Between", 700000, 5000000, 5000}, when = {"Every", 0.3}, material = Enum.Material.Neon, color = brick("Electric blue"), reflectance = 0.12, transparency = 0.3, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Basic Iron Mine"] = {worth = {"Fixed", 2}, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Berezium Mine"] = {worth = {"Between", 3000, 5000, 1}, when = {"Every", 1}, material = Enum.Material.Pebble, color = brick("Bright orange"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Bismuth Mine"] = {worth = {"Fixed", 45000}, when = {"Every", 4}, material = Enum.Material.CorrodedMetal, color = brick("Toothpaste"), size = 0.8, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Breech Loader"] = {worth = {"Between", 9000000, 90000000, 10000}, when = {"Every", 0.2}, material = Enum.Material.Neon, color = brick("Bright blue"), reflectance = 0.11, transparency = 0.2, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Coal Mine"] = {worth = {"Fixed", 0}, when = {"Every", 3}, material = Enum.Material.Slate, color = brick("Black"), below = 1, marks = {"Fuel"}, lasts = 20, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, tag = nil, quiet = false, owned = false, ["then"] = nil}, ["Crystal Mine"] = {worth = {"Fixed", 35}, when = {"Every", 3}, color = brick("Hot pink"), transparency = 0.5, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Cupcakium Mine"] = {worth = {"Fixed", 20000}, when = {"Every", 1}, material = Enum.Material.Sand, color = Color3.fromRGB(255, 152, 220), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Darkmatter Mine"] = {worth = {"Fixed", 14000000}, material = Enum.Material.Foil, color = brick("Royal purple"), transparency = 0.5, size = 0.5, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Diamond Breech Loader"] = {worth = {"Fixed", 1000000000000000}, when = {"Every", 0.2}, material = Enum.Material.Foil, color = brick("Toothpaste"), reflectance = 0.9, transparency = 0, size = 1.5, start = 2, count = 1, apart = 0, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Fire Mine"] = {worth = {"Fixed", 700}, when = {"Every", 4}, material = Enum.Material.Granite, color = Color3.fromRGB(255, 0, 0), reflectance = 0.12, below = 1, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Firecrystal Mine"] = {worth = {"Fixed", 473000}, when = {"Every", 3}, color = brick("Really red"), transparency = 0.5, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Fool's Gold Mine"] = {worth = {"Fixed", 100000}, material = Enum.Material.Foil, color = brick("New Yeller"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Frostarium Mine"] = {worth = {"Between", 1000, 5000, 1}, when = {"Every", 4}, material = Enum.Material.Granite, color = brick("Institutional white"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Gold Mine"] = {worth = {"Fixed", 75}, material = Enum.Material.Foil, color = brick("New Yeller"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Hyper MIne"] = {worth = {"Fixed", 500}, material = Enum.Material.Neon, below = 1, marks = {"Hyper"}, when = {"Every", 2}, start = 2, count = 1, apart = 0, color = nil, reflectance = 0, transparency = 0, size = 1, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Ice Mine"] = {worth = {"Fixed", 500}, when = {"Every", 3}, material = Enum.Material.Marble, color = Color3.fromRGB(0, 255, 255), reflectance = 0.07, transparency = 0.3, below = 1, start = 2, count = 1, apart = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Iron Mine-Chan"] = {worth = {"Fixed", 50000}, when = {"Every", 3}, below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Lightning Mine"] = {worth = {"Fixed", 300}, when = {"Every", 1}, material = Enum.Material.Slate, color = Color3.fromRGB(255, 255, 0), reflectance = 0.06, below = 1, start = 2, count = 1, apart = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Diamond Drill"] = {worth = {"Fixed", 9500000}, when = {"Every", 0.7}, start = 2, material = Enum.Material.Foil, color = brick("Toothpaste"), reflectance = -0.1, size = 4, below = 1, count = 1, apart = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Diamond Mine"] = {worth = {"Fixed", 750000}, when = {"Every", 10}, start = 6, material = Enum.Material.Foil, color = brick("Toothpaste"), reflectance = -0.07, size = 3, below = 1, count = 1, apart = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Gold Mine"] = {worth = {"Fixed", 20700}, when = {"Every", 12}, start = 6, material = Enum.Material.Foil, color = brick("New Yeller"), size = 3, below = 1, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Massive Iron Mine"] = {worth = {"Fixed", 10000}, when = {"Every", 9}, start = 6, size = 4, below = 1, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Mithril Mine"] = {worth = {"Fixed", 75000}, material = Enum.Material.Marble, color = brick("Deep blue"), size = 0.8, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Newtonium Mine"] = {worth = {"Between", 100000, 5000000, 1000}, when = {"Every", 0.5}, material = Enum.Material.Foil, color = brick("Lime green"), reflectance = 0.12, transparency = 0.2, start = 2, count = 1, apart = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Ninja Diamond Mine"] = {worth = {"Fixed", 1000}, material = Enum.Material.Foil, color = brick("Teal"), size = 0.7, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Opal Mine"] = {worth = {"Fixed", 8000}, material = Enum.Material.CorrodedMetal, color = brick("Alder"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Osmium Mine"] = {worth = {"Fixed", 15000}, when = {"Every", 3}, material = Enum.Material.Pebble, color = brick("Light stone grey"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Painite Mine"] = {worth = {"Fixed", 56000}, when = {"Every", 0.8}, material = Enum.Material.Granite, color = brick("Really red"), below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Platinum Mine"] = {worth = {"Fixed", 200}, material = Enum.Material.Granite, color = brick("Institutional white"), size = 1.2, below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Plutonium Mine"] = {worth = {"Fixed", 5500}, material = Enum.Material.Granite, color = brick("Royal purple"), below = 1, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Silver Mine"] = {worth = {"Fixed", 5}, when = {"Every", 0.7}, color = brick("White"), below = 1, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, reflectance = 0, transparency = 0, size = 1, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Tiny Iron Mine"] = {worth = {"Fixed", 100000}, when = {"Every", 1}, start = 6, size = 12, below = 1, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Uranium Mine"] = {worth = {"Fixed", 3000}, when = {"Every", 3}, material = Enum.Material.Granite, color = brick("Lime green"), size = 1.3, below = 1, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, ["Yuge Iron Mine"] = {worth = {"Fixed", 1000}, below = 0.2, size = 0.2, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}}

local function start_odd(item)
	local coal: {any} = {worth = {"Fixed", 0}, material = Enum.Material.Slate, color = BrickColor.new("Black").Color, marks = {"Fuel"}, below = 1, lasts = 20, when = {"Every", 2}, start = 2, count = 1, apart = 0, reflectance = 0, transparency = 0, size = 1, tag = nil, quiet = false, owned = false, ["then"] = nil}
	local _59 = item.Name

	if _59 == "Autumn Breeze" then
		autumn_breeze(item)
	elseif _59 == "Boomite Mine" then
		boomite(item)
	elseif _59 == "Hades' Fang" then
		hades_fang(item)
	elseif _59 == "Onyx Mine" then
		onyx(item)
	elseif _59 == "Scorpium Mine" then
		scorpium(item)
	elseif _59 == "SpookDemon-66,666" then
		spook_demon(item)
	elseif _59 == "SpookLord-95,000" then
		spook_lord(item)
	elseif _59 == "Superunobtainium Mine" then
		superunobtainium(item)
	elseif _59 == "Symcorpium Mine" then
		symmetrium(item, 1.0134, true)
	elseif _59 == "Symmetrium Mine" then
		symmetrium(item, 1.013, false)
	elseif _59 == "Symmetryte Mine" then
		symmetryte(item)
	elseif _59 == "Spitfire Iron Mine" then
		at_each_drop(item, {worth = {"Fixed", 2}, when = {"Every", 2}, start = 2, count = 1, apart = 0, material = Enum.Material.Plastic, color = nil, reflectance = 0, transparency = 0, size = 1, below = 0, marks = {}, tag = nil, lasts = nil, quiet = false, owned = false, ["then"] = nil}, 2, false)
	elseif _59 == "Spooky Coal Mine" then
		at_each_drop(item, coal, 4, true)
	elseif _59 == "Triple Coal Mine" then
		at_each_drop(item, coal, 3.5, false)
	else
		return false
	end

	return true
end

local function start_mine(item)
	if start_odd(item) then
		return true
	end

	local mine: {any} = mines[item.Name]

	if mine == nil then
		return false
	end

	local parts = rivet_as_kids(rivet_child_sure(item, "Model"), rivet_kids_Dropper, false)

	if parts == nil then
		return false
	end

	if item.Name == "Wubium Mine" then
		wub(item)
	end

	local _60 = mine.when
	local _61 = _60[1]

	if _61 == "Every" then
		local seconds = _60[2]

		rivet_until(task.delay(math.random() * mine.start, rivet_thread("`after` at mines.rivet:581", function()
			local _62 = rivet_as_kids(item.Parent, rivet_kids_Tycoon)

			if _62 == nil then
				return
			end

			local owner = owner_of(_62)

			if mine.owned and owner == nil then
				return
			end

			local _63 = rivet_thread("`every` at mines.rivet:588", function()
				drop(mine, item, parts)
			end)

			every(seconds, _63, rivet_life(item))
		end, true)), item)
	else
	end

	return true
end

rivet_child_sure(remotes, "Click").OnServerEvent:Connect(rivet_thread("`on` at mines.rivet:601", function(_, target)
	local button = target

	if not (typeof(button) == "Instance" and button:IsA("BasePart")) then
		button = nil
	end

	if button == nil then
		return
	end

	local _64
	local it_________________________________________ = button.Parent

	if it_________________________________________ ~= nil then
		_64 = it_________________________________________.Parent
	else
		_64 = nil
	end

	local item, _65, _66 = rivet_is_Item(_64)

	if item == nil then
		return
	end

	local item_Model = _66
	local parts = rivet_as_kids(item_Model, rivet_kids_Dropper, false)

	if parts == nil then
		return
	end

	local mine: {any} = mines[item.Name]

	if mine == nil then
		return
	end

	if mine.when ~= When_Clicked or button.Parent ~= item_Model or not (rivet_as_kids(item.Parent, rivet_kids_Tycoon) ~= nil) then
		return
	end

	if button.BrickColor ~= BrickColor.new("Lime green") then
		return
	end

	button.BrickColor = BrickColor.new("Really red")
	drop(mine, item, parts)
	task.wait(0.5)
	button.BrickColor = BrickColor.new("Lime green")
end))

local busy: {any} = {}
local streaks: {any} = {}

rivet_child_sure(remotes, "RemoteDrop").OnServerEvent:Connect(rivet_thread("`on` at mines.rivet:626", @native function(who)
	local player = rivet_as_kids(who, rivet_kids_Miner, false)

	if player == nil then
		return
	end

	local _67
	local it__________________________________________ = rivet_child(player, "ActiveTycoon", "ObjectValue")

	if it__________________________________________ ~= nil then
		_67 = it__________________________________________.Value
	else
		_67 = nil
	end

	local base = rivet_as_kids(_67, rivet_kids_Tycoon)

	if base == nil then
		return
	end

	local _69
	local it___________________________________________ = rivet_child(base, "Producing", "BoolValue")

	if it___________________________________________ ~= nil then
		_69 = it___________________________________________.Value
	else
		_69 = nil
	end

	local _68 = _69

	if _68 == nil then
		_68 = false
	end

	if not _68 then
		return
	end

	for _, child in base:GetChildren() do
		local item, _70, _71 = rivet_is_Item(child)

		if item == nil then
			continue
		end

		local parts = rivet_as_kids(_71, rivet_kids_Dropper, false)

		if parts == nil then
			continue
		end

		local _72
		local it____________________________________________: {any}? = mines[item.Name]

		if it____________________________________________ ~= nil then
			_72 = it____________________________________________.when
		else
			_72 = nil
		end

		local called: boolean = _72 == When_Called
		local odd: boolean = item.Name == "Dragonglass Mine" or item.Name == "Remote Octagnium Mine"

		if not (called or odd) or busy[item] ~= nil then
			continue
		end

		busy[item] = true

		task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at mines.rivet:646", function()
			local _73 = rivet_defer(function()
				busy[item] = nil
			end)

			local it______________________________________________
			local it_____________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Light")

			if it_____________________________________________ ~= nil then
				it______________________________________________ = it_____________________________________________:FindFirstChild("Sound")
			else
				it______________________________________________ = nil
			end

			if it______________________________________________ ~= nil and not it______________________________________________:IsA("Sound") then
				it______________________________________________ = nil
			end

			if it______________________________________________ ~= nil then
				it______________________________________________:Play()
			end

			if item.Name == "Dragonglass Mine" then
				local streak: {any} = streaks[item] or {calls = 0}
				streaks[item] = streak
				dragonglass(item, parts, streak)
			elseif item.Name == "Remote Octagnium Mine" then
				octagnium(item)
			else
				drop(mines[item.Name] or error("`mines[item.Name]` is nil"), item, parts)
				task.wait(0.3)
			end

			rivet_done(_73)
		end)), item))
	end
end, true))

local suffixes: {any} = {"k", "M", "B", "T", "qd", "Qn", "sx", "Sp", "O", "N", "de", "Ud", "DD", "tdD", "qdD", "QnD", "sxD", "SpD", "OcD", "NvD", "Vgn", "UVg", "DVg", "TVg", "qtV", "QnV", "SeV", "SPG", "OVG", "NVG", "TGN", "UTG", "DTG", "tsTG", "qtTG", "QnTG", "ssTG", "SpTG", "OcTG", "NoTG", "QdDR", "uQDR", "dQDR", "tQDR", "qdQDR", "QnQDR", "sxQDR", "SpQDR", "OQDDr", "NQDDr", "qQGNT", "uQGNT", "dQGNT", "tQGNT", "qdQGNT", "QnQGNT", "sxQGNT", "SpQGNT", "OQQGNT", "NQQGNT", "SXGNTL"}

@native local function short(amount: number)
	local sign: string = if amount < 0 then "-" else ""
	local size: number = math.abs(amount)

	for i = 1, #suffixes do
		if size < 10 ^ (3 * i) then
			local text: string = `{size / 10 ^ (3 * (i - 1))}`
			local figures: number = if string.sub(text, 4, 4) == "." then 3 else 4
			local suffix: string = if i > 1 then suffixes[i - 1] else ""
			return sign .. string.sub(text, 1, figures) .. suffix
		end
	end

	local _74 = math.floor(size)
	if _74 * 0 ~= 0 then rivet_whole("math.floor") end
	return `{sign}{_74}`
end

local function money(amount: number)
	return if amount < 0 then "(-$" .. short(math.abs(amount)) .. ")" else "$" .. short(amount)
end

@native local function tier_of(tiers: {any}, cash: number)
	for _, tier: {any} in tiers do
		if cash <= tier.upto then
			return tier
		end
	end

	return nil
end

local function takes(up: {any}, ore)
	local _75 = up.takes
	local _76 = _75[1]

	if _76 == "Once" then
		local tag = _75[2]

		if ore:FindFirstChild(tag) ~= nil then
			return false
		end

		do
			local _77 = Instance.new("BoolValue")
			_77.Name = tag
			_77.Parent = ore
		end

		return true
	elseif _76 == "Upto" then
		local tag, times = _75[2], _75[3]
		local count = ore:FindFirstChild(tag)

		if count ~= nil and not count:IsA("IntValue") then
			count = nil
		end

		if count == nil then
			local _78 = Instance.new("IntValue")
			_78.Name = tag
			_78.Parent = ore
			count = _78
		end

		if count.Value >= times then
			return false
		end

		count.Value += 1
		return true
	elseif _76 == "Below" then
		local cash = _75[2]
		return rivet_child_sure(ore, "Cash").Value <= cash
	elseif _76 == "Between" then
		local low, high = _75[2], _75[3]
		local ore_Cash_______ = rivet_child_sure(ore, "Cash")
		return ore_Cash_______.Value <= high and ore_Cash_______.Value >= low
	elseif _76 == "Dull" then
		local shine = _75[2]
		return ore.Reflectance <= shine
	else
		return true
	end
end

local function upgrade(up: {any}, ore, item)
	local does = up.does

	if does ~= nil then
		return does(ore, item)
	end

	if not takes(up, ore) then
		return false
	end

	local times: number = up.times
	local shine: number = up.shine
	local up_tiers: {any} = up.tiers

	if #up_tiers > 0 then
		local tier: {any} = tier_of(up_tiers, rivet_child_sure(ore, "Cash").Value)

		if tier == nil then
			return false
		end

		times = tier.times
		shine = tier.shine
	end

	local ore_Cash________ = rivet_child_sure(ore, "Cash")
	local worth: number = ore_Cash________.Value * times
	local rounded: number
	local _79 = up.round

	if _79 == 0 then
		local _80 = math.floor(worth)
		if _80 * 0 ~= 0 then rivet_whole("math.floor") end
		rounded = _80
	elseif _79 == 1 then
		local _81 = math.ceil(worth)
		if _81 * 0 ~= 0 then rivet_whole("math.ceil") end
		rounded = _81
	else
		rounded = worth
	end

	ore_Cash________.Value = rounded + up.plus
	ore.Reflectance += shine
	local then_ = up["then"]

	if then_ ~= nil then
		then_(ore, item)
	end

	return true
end

local function refuse(item, up: {any})
	local part = rivet_child_sure(item, "Model"):FindFirstChild(up.part)

	if part == nil then
		return
	end

	local face = rivet_child_sure(item, "Model"):FindFirstChild(up.face or up.part)

	if face ~= nil and not face:IsA("BasePart") then
		face = nil
	end

	if face == nil then
		return
	end

	face.Color = up.dark

	if not up.quiet then
		local it_______________________________________________ = face:FindFirstChild("Error") or part:FindFirstChild("Error")

		if it_______________________________________________ ~= nil and not it_______________________________________________:IsA("Sound") then
			it_______________________________________________ = nil
		end

		if it_______________________________________________ ~= nil then
			it_______________________________________________:Play()
		end
	end

	task.wait(up.flash)
	face.Color = up.back
end

local function counted(ore, tag: string, upto: number, first: number, first_shine: number, times: number, shine: number)
	local count = ore:FindFirstChild(tag)

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count ~= nil then
		if count.Value >= upto then
			return false
		end

		local ore_Cash_________ = rivet_child_sure(ore, "Cash")
		ore_Cash_________.Value *= times
		ore.Reflectance += shine
		count.Value += 1
		return true
	end

	do
		local _82 = Instance.new("IntValue")
		_82.Name = tag
		_82.Value = 1
		_82.Parent = ore
	end

	local ore_Cash__________ = rivet_child_sure(ore, "Cash")
	ore_Cash__________.Value *= first
	ore.Reflectance += first_shine
	return true
end

local function flash(item, parts: {any}, back: string, seconds: number)
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:38", @native function()
		for _, name: string in parts do
			local part = rivet_child_sure(item, "Model"):FindFirstChild(name)

			if part ~= nil and not part:IsA("BasePart") then
				part = nil
			end

			if part ~= nil then
				part.BrickColor = BrickColor.new("Black")
			end
		end

		task.wait(seconds)

		for _, name: string in parts do
			local part = rivet_child_sure(item, "Model"):FindFirstChild(name)

			if part ~= nil and not part:IsA("BasePart") then
				part = nil
			end

			if part ~= nil then
				part.BrickColor = BrickColor.new(back)
			end
		end
	end)), item))
end

local function ion_field(ore, _)
	return counted(ore, "IonField", 4, 2.5, 0.09, 1.8, 0.05)
end

local function snowglobe(ore, _)
	return counted(ore, "snowglobe", 4, 2.5, 0.07, 1.5, 0.05)
end

local function ore_stopper(ore, _)
	return counted(ore, "Porty", 31, 1.12, 0.05, 1.15, 0.05)
end

local function macrowave(ore, _)
	if ore:FindFirstChild("PortyMac") ~= nil and rivet_child_sure(ore, "Cash").Value >= 10 ^ 18 then
		return false
	end

	return counted(ore, "PortyMac", 7, 1.8, 0.05, 1.8, 0.05)
end

local function steamer(ore, item)
	local count = ore:FindFirstChild("Steamed")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count ~= nil then
		if count.Value >= 4 then
			local it_________________________________________________
			local it________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

			if it________________________________________________ ~= nil then
				it_________________________________________________ = it________________________________________________:FindFirstChild("Error")
			else
				it_________________________________________________ = nil
			end

			if it_________________________________________________ ~= nil and not it_________________________________________________:IsA("Sound") then
				it_________________________________________________ = nil
			end

			if it_________________________________________________ ~= nil then
				it_________________________________________________:Play()
			end

			flash(item, {"Upgrade", "Upgradetop"}, "Bright bluish green", 0.1)
			return true
		end

		local ore_Cash___________ = rivet_child_sure(ore, "Cash")
		local _83 = math.ceil(ore_Cash___________.Value * 1.6)
		if _83 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash___________.Value = _83
		count.Value += 1
		return true
	end

	if ore.Reflectance <= 0 then
		local ore_Cash____________ = rivet_child_sure(ore, "Cash")
		ore_Cash____________.Value *= 3
	end

	local ore_Cash_____________ = rivet_child_sure(ore, "Cash")
	ore_Cash_____________.Value *= 2

	do
		local _84 = Instance.new("IntValue")
		_84.Name = "Steamed"
		_84.Value = 1
		_84.Parent = ore
	end

	return true
end

local plasma: {any} = {}

local function plasma_polisher(ore, item)
	local part = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if part ~= nil and not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return true
	end

	local charge: number = (plasma[item] or 9) + 1
	plasma[item] = charge

	if charge >= 10 then
		if ore:FindFirstChild("Plasma") == nil then
			local ore_Cash______________ = rivet_child_sure(ore, "Cash")
			ore_Cash______________.Value *= 4
			ore.Reflectance += 0.05
			plasma[item] = 0
			part.BrickColor = BrickColor.new("Black")

			do
				local _85 = Instance.new("BoolValue")
				_85.Name = "Plasma"
				_85.Parent = ore
			end
		else
			local it__________________________________________________ = part:FindFirstChild("Error")

			if it__________________________________________________ ~= nil and not it__________________________________________________:IsA("Sound") then
				it__________________________________________________ = nil
			end

			if it__________________________________________________ ~= nil then
				it__________________________________________________:Play()
			end
		end
	elseif charge == 9 then
		part.BrickColor = BrickColor.new("Hot pink")
	else
		part.BrickColor = BrickColor.new("Black")
	end

	return true
end

local function purifier(ore, _)
	local ore_Cash_______________ = rivet_child_sure(ore, "Cash")
	ore_Cash_______________.Value += 9
	local ore_Cash________________ = rivet_child_sure(ore, "Cash")

	if ore_Cash________________.Value < 1000 then
		local _86 = math.ceil(ore_Cash________________.Value * 1.1)
		if _86 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash________________.Value = _86
	end

	ore.Reflectance += 0.05
	return true
end

local function flamethrower(ore, _)
	local ore_Cash_________________ = rivet_child_sure(ore, "Cash")
	ore_Cash_________________.Value += 5000
	ore.Reflectance += 0.09

	if ore:FindFirstChild("Fire") == nil then
		local fire = Instance.new("Fire")
		fire.Parent = ore

		rivet_until(task.delay(5, rivet_thread("`after` at odd_upgraders.rivet:154", function()
			if fire.Parent == ore then
				ore:Destroy()
			end
		end, true)), ore)
	end

	return true
end

local function freon_sprayer(ore, _)
	local it___________________________________________________ = ore:FindFirstChild("Fire")

	if it___________________________________________________ ~= nil then
		it___________________________________________________:Destroy()
	end

	return true
end

local function freon_bombarder(ore, item)
	if ore:FindFirstChild("FreonBomb") ~= nil then
		return true
	end

	local material: string = `{ore.Material}`

	do
		local _87 = Instance.new("StringValue")
		_87.Name = "FreonBomb"
		_87.Value = string.match(material, "%a+$") or material
		_87.Parent = ore
	end

	ore.Material = Enum.Material.Ice

	ore.ChildAdded:Connect(rivet_thread("`on` at odd_upgraders.rivet:180", function(child)
		if child:IsA("Fire") then
			task.wait()
			child:Destroy()
		end
	end))

	local it_____________________________________________________
	local it____________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if it____________________________________________________ ~= nil then
		it_____________________________________________________ = it____________________________________________________:FindFirstChild("Freeze")
	else
		it_____________________________________________________ = nil
	end

	if it_____________________________________________________ ~= nil and not it_____________________________________________________:IsA("Sound") then
		it_____________________________________________________ = nil
	end

	if it_____________________________________________________ ~= nil then
		it_____________________________________________________:Play()
	end

	return true
end

local function leprechaun(ore, _)
	local count = ore:FindFirstChild("LepRuneCount")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count == nil then
		local _88 = Instance.new("IntValue")
		_88.Name = "LepRuneCount"
		_88.Value = 1
		_88.Parent = ore
		count = _88
	end

	local ore_Cash__________________ = rivet_child_sure(ore, "Cash")
	local _89 = math.ceil(ore_Cash__________________.Value * (1 + 1 / count.Value))
	if _89 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash__________________.Value = _89
	ore.Reflectance += 0.04
	count.Value += 1
	return true
end

local function beehive(ore, _)
	if ore:FindFirstChild("Beehive") ~= nil then
		return false
	end

	do
		local _90 = Instance.new("BoolValue")
		_90.Name = "Beehive"
		_90.Parent = ore
	end

	local ore_Cash___________________ = rivet_child_sure(ore, "Cash")
	local _91 = math.ceil((ore_Cash___________________.Value + 10000) * 3.5)
	if _91 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash___________________.Value = _91
	ore.Reflectance += 0.2
	return true
end

local function sink(ore, _)
	ore.Transparency = 1
end

local function birthday(ore, _)
	if ore:FindFirstChild("Bday") ~= nil or rivet_child_sure(ore, "Cash").Value > 1000000000000 then
		return false
	end

	do
		local _92 = Instance.new("BoolValue")
		_92.Name = "Bday"
		_92.Parent = ore
	end

	local ore_Cash____________________ = rivet_child_sure(ore, "Cash")
	local _93 = math.floor(ore_Cash____________________.Value * 2.5)
	if _93 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash____________________.Value = _93
	ore.Reflectance += 0.05
	return true
end

local function caramel_cake(ore, item)
	if ore:FindFirstChild("Birthday3") == nil then
		local ore_Cash_____________________ = rivet_child_sure(ore, "Cash")
		local _94 = math.floor(ore_Cash_____________________.Value * 15)
		if _94 * 0 ~= 0 then rivet_whole("math.floor") end
		ore_Cash_____________________.Value = _94
		ore.Reflectance += 0.3

		do
			local _95 = Instance.new("ObjectValue")
			_95.Name = "Birthday3"
			_95.Parent = ore
		end

		return true
	end

	local part = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if part ~= nil and not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return true
	end

	part.BrickColor = BrickColor.new("Black")
	local it______________________________________________________ = part:FindFirstChild("Error")

	if it______________________________________________________ ~= nil and not it______________________________________________________:IsA("Sound") then
		it______________________________________________________ = nil
	end

	if it______________________________________________________ ~= nil then
		it______________________________________________________:Play()
	end

	rivet_until(task.delay(0.15, rivet_thread("`after` at odd_upgraders.rivet:249", function()
		part.Color = Color3.fromRGB(170, 85, 0)
	end, true)), item)

	return true
end

@native local function tesla_reset(ore, _)
	if ore:FindFirstChild("Reset") ~= nil then
		return false
	end

	local kept_: {any} = {["Cash"] = true, ["Negated"] = true, ["UltimateSacrifice"] = true, ["OreInfo"] = true}

	for _, child in ore:GetChildren() do
		if not (kept_[child.Name] ~= nil) then
			child:Destroy()
		end
	end

	do
		local _96 = Instance.new("BoolValue")
		_96.Name = "Reset"
		_96.Parent = ore
	end

	return true
end

local function magnifier(ore, _)
	if ore.Reflectance > 0 or ore:FindFirstChild("BlueUpgrade") ~= nil then
		return false
	end

	local ore_Cash______________________ = rivet_child_sure(ore, "Cash")
	local _97 = math.floor(ore_Cash______________________.Value * 5)
	if _97 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash______________________.Value = _97
	ore.Reflectance += 0.08

	do
		local _98 = Instance.new("BoolValue")
		_98.Name = "BlueUpgrade"
		_98.Parent = ore
	end

	return true
end

function rivet_top.gingerbread(ore, _)
	if ore:FindFirstChild("Gingerbread") ~= nil then
		return false
	end

	local part = ore

	if not part:IsA("Part") then
		part = nil
	end

	if part ~= nil then
		part.Shape = Enum.PartType.Ball
	end

	local ore_Cash_______________________ = rivet_child_sure(ore, "Cash")
	local _99 = math.floor(ore_Cash_______________________.Value * 5)
	if _99 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_______________________.Value = _99
	ore.Reflectance += 0.13

	do
		local _100 = Instance.new("BoolValue")
		_100.Name = "Gingerbread"
		_100.Parent = ore
	end

	return true
end

function rivet_top.deluxe_sleigh(ore, _)
	if ore:FindFirstChild("SantaS2") ~= nil then
		return false
	end

	do
		local _101 = Instance.new("BoolValue")
		_101.Name = "SantaS2"
		_101.Parent = ore
	end

	local times: number = if ore:FindFirstChild("SantaS") ~= nil then 4 else 3
	local ore_Cash________________________ = rivet_child_sure(ore, "Cash")
	local _102 = math.floor(ore_Cash________________________.Value * times)
	if _102 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash________________________.Value = _102
	ore.Reflectance += 0.07
	return true
end

function rivet_top.strawberry_cake(ore, _)
	if ore:FindFirstChild("Birthday2") ~= nil then
		return false
	end

	local ore_Cash_________________________ = rivet_child_sure(ore, "Cash")
	local _103 = math.floor(ore_Cash_________________________.Value * 10)
	if _103 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_________________________.Value = _103
	ore.Reflectance += 0.3
	ore.BrickColor = BrickColor.new("Pink")

	do
		local _104 = Instance.new("ObjectValue")
		_104.Name = "Birthday2"
		_104.Parent = ore
	end

	return true
end

function rivet_top.astral_setter(ore, _)
	rivet_until(task.delay(math.random(5, 200), rivet_thread("`after` at odd_upgraders.rivet:331", function()
		local ore_Cash__________________________ = rivet_child_sure(ore, "Cash")
		local _105 = math.ceil(ore_Cash__________________________.Value * (math.random(5, 100) / 10))
		if _105 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash__________________________.Value = _105
	end, true)), ore)
end

function rivet_top.astral_predicter(ore, _)
	rivet_until(task.delay(math.random(5, 120), rivet_thread("`after` at odd_upgraders.rivet:338", function()
		local ore_Cash___________________________ = rivet_child_sure(ore, "Cash")
		local _106 = math.ceil(ore_Cash___________________________.Value * (math.random(45, 65) / 10))
		if _106 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash___________________________.Value = _106
	end, true)), ore)
end

function rivet_top.freeze(ore, _)
	ore.Material = Enum.Material.Ice
	ore.BrickColor = BrickColor.new("Pastel blue")
	ore.Name = "Iced"
end

function rivet_top.azure(ore, _)
	if ore:FindFirstChild("Sparkles") ~= nil or ore:FindFirstChild("Smoke") ~= nil or ore:FindFirstChild("Fire") ~= nil then
		ore:Destroy()
		return true
	end

	if ore:FindFirstChild("Azure") ~= nil then
		return false
	end

	do
		local _107 = Instance.new("BoolValue")
		_107.Name = "Azure"
		_107.Parent = ore
	end

	local ore_Cash____________________________ = rivet_child_sure(ore, "Cash")
	local _108 = math.floor(ore_Cash____________________________.Value * 4)
	if _108 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash____________________________.Value = _108
	ore.Reflectance += 0.05
	return true
end

function rivet_top.angels_blessing(ore, _)
	if ore:FindFirstChild("Angelic") ~= nil then
		return false
	end

	do
		local _109 = Instance.new("BoolValue")
		_109.Name = "Angelic"
		_109.Parent = ore
	end

	local held: number = #ore:GetChildren()
	local times: number = math.max(30 - (if held <= 4 then 0 else held), 3)
	local ore_Cash_____________________________ = rivet_child_sure(ore, "Cash")
	local _110 = math.ceil(ore_Cash_____________________________.Value * times)
	if _110 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash_____________________________.Value = _110
	return true
end

function rivet_top.nova_star(ore, item)
	if ore:FindFirstChild("NovaStar") ~= nil then
		return false
	end

	local tag = Instance.new("BoolValue")
	tag.Name = "NovaStar"
	tag.Parent = ore
	flash_to(item, "Upgrade", brick("Pastel violet"), brick("Alder"), 0.1)

	rivet_until(task.delay(5.1, rivet_thread("`after` at odd_upgraders.rivet:390", function()
		if tag.Parent == ore then
			tag:Destroy()
		end
	end, true)), ore)

	return true
end

function rivet_top.eggcelent(ore, _)
	local ore_Cash______________________________ = rivet_child_sure(ore, "Cash")

	if ore_Cash______________________________.Value < 1000000 then
		local _111 = math.ceil(ore_Cash______________________________.Value * 3)
		if _111 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash______________________________.Value = _111
		ore.Reflectance += 0.08
		return true
	end

	if ore:FindFirstChild("Eggcellent") ~= nil then
		return false
	end

	do
		local _112 = Instance.new("BoolValue")
		_112.Name = "Eggcellent"
		_112.Parent = ore
	end

	local ore_Cash_______________________________ = rivet_child_sure(ore, "Cash")
	local _113 = math.floor(ore_Cash_______________________________.Value * 2)
	if _113 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_______________________________.Value = _113
	ore.Reflectance += 0.05
	return true
end

@native function rivet_top.vesterian(ore, _)
	if ore:FindFirstChild("Vesterian") ~= nil then
		return false
	end

	do
		local _114 = Instance.new("BoolValue")
		_114.Name = "Vesterian"
		_114.Parent = ore
	end

	local times: number = 2

	for _, player in rivet_playing() do
		if player:FindFirstChild("Vesterian") ~= nil then
			times += 1
		end
	end

	local ore_Cash________________________________ = rivet_child_sure(ore, "Cash")
	local _115 = math.floor(ore_Cash________________________________.Value * times)
	if _115 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash________________________________.Value = _115
	ore.Reflectance += 0.1
	return true
end

@native function rivet_top.wild_spore(ore, _)
	if ore:FindFirstChild("Spore") == nil then
		do
			local _116 = Instance.new("BoolValue")
			_116.Name = "Spore"
			_116.Parent = ore
		end

		local ore_Cash_________________________________ = rivet_child_sure(ore, "Cash")
		local _117 = math.floor(ore_Cash_________________________________.Value * 2)
		if _117 * 0 ~= 0 then rivet_whole("math.floor") end
		ore_Cash_________________________________.Value = _117
	end

	for _, child in ore:GetChildren() do
		if child:IsA("Fire") or child.Name == "Radio" or child:IsA("Smoke") then
			child:Destroy()
		end
	end

	ore.Reflectance += 0.03
	local ore_Cash__________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash__________________________________.Value += remainder(ore_Cash__________________________________.Value, 10000)
	return true
end

function remainder(n: number, step: number)
	local _118 = n / step
	local _119 = n // step
	if _119 * 0 ~= 0 then rivet_whole("math.floor") end
	return (_118 - _119) * step
end

function rivet_top.executive(ore, item)
	local part = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if part ~= nil and not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return true
	end

	if part.BrickColor ~= BrickColor.new("Really red") then
		return true
	end

	if ore:FindFirstChild("Exec") ~= nil then
		return false
	end

	part.BrickColor = BrickColor.new("Black")

	do
		local _120 = Instance.new("BoolValue")
		_120.Name = "Exec"
		_120.Parent = ore
	end

	local ore_Cash___________________________________ = rivet_child_sure(ore, "Cash")
	local _121 = math.ceil(ore_Cash___________________________________.Value * 5)
	if _121 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash___________________________________.Value = _121

	rivet_until(task.delay(4, rivet_thread("`after` at odd_upgraders.rivet:480", function()
		part.BrickColor = BrickColor.new("Really red")
	end, true)), item)

	return true
end

function rivet_top.collider(ore, item)
	if ore:FindFirstChild("BodyVelocity") ~= nil then
		return true
	end

	local count = ore:FindFirstChild("Collider")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count ~= nil then
		if count.Value <= 10 then
			local ore_Cash____________________________________ = rivet_child_sure(ore, "Cash")
			local _122 = math.ceil(ore_Cash____________________________________.Value * 3)
			if _122 * 0 ~= 0 then rivet_whole("math.ceil") end
			ore_Cash____________________________________.Value = _122
			ore.Reflectance += 1
			count.Value += 1
		else
			local it________________________________________________________
			local it_______________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Cannon")

			if it_______________________________________________________ ~= nil then
				it________________________________________________________ = it_______________________________________________________:FindFirstChild("Error")
			else
				it________________________________________________________ = nil
			end

			if it________________________________________________________ ~= nil and not it________________________________________________________:IsA("Sound") then
				it________________________________________________________ = nil
			end

			if it________________________________________________________ ~= nil then
				it________________________________________________________:Play()
			end
		end

		return true
	end

	do
		local _123 = Instance.new("IntValue")
		_123.Name = "Collider"
		_123.Value = 1
		_123.Parent = ore
	end

	local ore_Cash_____________________________________ = rivet_child_sure(ore, "Cash")
	local _124 = math.ceil(ore_Cash_____________________________________.Value * 5)
	if _124 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash_____________________________________.Value = _124
	return true
end

function rivet_top.satellite_beam(ore, _)
	local ore_Cash______________________________________ = rivet_child_sure(ore, "Cash")

	if ore_Cash______________________________________.Value <= 1000000 then
		local _125 = 1000 + math.ceil(ore_Cash______________________________________.Value * 2)
		if _125 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash______________________________________.Value = _125
		ore.Reflectance += 0.5
		return true
	end

	if ore:FindFirstChild("SatelliteBeam") ~= nil then
		return false
	end

	do
		local _126 = Instance.new("BoolValue")
		_126.Name = "SatelliteBeam"
		_126.Parent = ore
	end

	local ore_Cash_______________________________________ = rivet_child_sure(ore, "Cash")
	local _127 = math.floor(ore_Cash_______________________________________.Value * 3)
	if _127 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_______________________________________.Value = _127
	ore.Reflectance += 0.7
	return true
end

function flash_to(item, name: string, dark: Color3, back: Color3, seconds: number)
	local part = rivet_child_sure(item, "Model"):FindFirstChild(name)

	if part ~= nil and not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return
	end

	part.Color = dark

	rivet_until(task.delay(seconds, rivet_thread("`after` at odd_upgraders.rivet:535", function()
		part.Color = back
	end, true)), item)
end

local function kept(item, name: string)
	local it_________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("UpgraderShip")

	if it_________________________________________________________ ~= nil then
		return it_________________________________________________________:FindFirstChild(name)
	else
		return nil
	end
end

local function educate(ore, item, seconds: number, times: number)
	if ore:FindFirstChild("Educated") ~= nil then
		return true
	end

	local education
	local it__________________________________________________________ = kept(item, "Educated")

	if it__________________________________________________________ ~= nil then
		education = it__________________________________________________________:Clone()
	else
		education = nil
	end

	if education == nil then
		return true
	end

	education.Parent = ore
	ore.Reflectance += 0.1
	local shine: number = ore.Reflectance

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:557", @native function()
		for _ = 1, seconds do
			task.wait(1)

			if ore.Reflectance ~= shine then
				ore:Destroy()
			end
		end

		if education.Parent == ore then
			local ore_Cash________________________________________ = rivet_child_sure(ore, "Cash")
			ore_Cash________________________________________.Value *= times
			local emitter = education

			if not emitter:IsA("ParticleEmitter") then
				emitter = nil
			end

			if emitter ~= nil then
				emitter.Enabled = false
			end
		end
	end)), ore))

	return true
end

function rivet_top.indoctrinator(ore, item)
	return educate(ore, item, 66, 666)
end

function rivet_top.illuminator(ore, item)
	return educate(ore, item, 4, 7)
end

local function track(ore, item, lit, back)
	if ore:FindFirstChild("Tracker") ~= nil then
		return true
	end

	local tracker
	local it___________________________________________________________ = kept(item, "Tracker")

	if it___________________________________________________________ ~= nil then
		tracker = it___________________________________________________________:Clone()
	else
		tracker = nil
	end

	if tracker ~= nil and not tracker:IsA("BillboardGui") then
		tracker = nil
	end

	if tracker == nil then
		return true
	end

	tracker.Parent = ore
	tracker.Adornee = ore
	local label = tracker:FindFirstChild("Value")

	if label ~= nil and not label:IsA("TextLabel") then
		label = nil
	end

	local cash = rivet_child_sure(ore, "Cash")
	local label = label

	if label ~= nil then
		label.Text = money(cash.Value)

		cash.Changed:Connect(rivet_thread("`on` at odd_upgraders.rivet:604", function(worth: number)
			label.Text = money(worth)
		end, true))
	end

	local part = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if part ~= nil and not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return true
	end

	part.Material = lit

	rivet_until(task.delay(0.1, rivet_thread("`after` at odd_upgraders.rivet:612", function()
		part.Material = back
	end, true)), item)

	return true
end

function rivet_top.ore_tracker(ore, item)
	return track(ore, item, Enum.Material.Neon, Enum.Material.SmoothPlastic)
end

function rivet_top.premium_tracker(ore, item)
	return track(ore, item, Enum.Material.Foil, Enum.Material.Neon)
end

function rivet_top.chemical(ore, item)
	if rivet_child_sure(ore, "Cash").Value <= 0 or ore:FindFirstChild("Smoke") ~= nil then
		return false
	end

	local ore_Cash_________________________________________ = rivet_child_sure(ore, "Cash")
	local _128 = math.floor(ore_Cash_________________________________________.Value * 1.8)
	if _128 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_________________________________________.Value = _128
	ore.Reflectance += 0.1

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:639", function()
		task.wait(math.random(1, 5))
		local smoke
		local it_____________________________________________________________
		local it____________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("SmokePart")

		if it____________________________________________________________ ~= nil then
			it_____________________________________________________________ = it____________________________________________________________:FindFirstChild("Smoke")
		else
			it_____________________________________________________________ = nil
		end

		if it_____________________________________________________________ ~= nil then
			smoke = it_____________________________________________________________:Clone()
		else
			smoke = nil
		end

		if smoke == nil then
			return
		end

		smoke.Parent = ore
		task.wait(math.random(1, 3))

		if ore:FindFirstChild("Smoke") ~= nil then
			ore:Destroy()
		end
	end)), ore))

	return true
end

local function explode(ore, item, radius: number)
	local fire_part = rivet_child_sure(item, "Model"):FindFirstChild("FirePart")
	local it_______________________________________________________________ = if fire_part ~= nil then fire_part:FindFirstChild("Error") else nil

	if it_______________________________________________________________ ~= nil and not it_______________________________________________________________:IsA("Sound") then
		it_______________________________________________________________ = nil
	end

	if it_______________________________________________________________ ~= nil then
		it_______________________________________________________________:Play()
	end

	local it_________________________________________________________________ = if fire_part ~= nil then fire_part:FindFirstChild("Explode") else nil

	if it_________________________________________________________________ ~= nil and not it_________________________________________________________________:IsA("Sound") then
		it_________________________________________________________________ = nil
	end

	if it_________________________________________________________________ ~= nil then
		it_________________________________________________________________:Play()
	end

	local boom = Instance.new("Explosion")
	boom.Parent = workspace
	boom.BlastRadius *= radius
	boom.Position = ore.Position
end

local function blast(ore, item, times: number, shine: number, sides: number, radius: number)
	local ore_Cash__________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash__________________________________________.Value *= times
	ore.Reflectance += shine
	local chance: number = math.random(1, sides)

	if chance >= 9 then
		explode(ore, item, radius)

		if chance == 10 then
			rivet_until(task.delay(0, rivet_thread("`after` at odd_upgraders.rivet:674", function()
				ore:Destroy()
			end, true)), ore)
		end

		return true
	end

	burn(ore, 3)
	return true
end

function burn(ore, seconds: number)
	if ore:FindFirstChild("Fire") ~= nil then
		return
	end

	local fire = Instance.new("Fire")
	fire.Parent = ore

	rivet_until(task.delay(seconds, rivet_thread("`after` at odd_upgraders.rivet:694", function()
		if fire.Parent == ore then
			ore:Destroy()
		end
	end, true)), ore)
end

function rivet_top.dragon_blaster(ore, item)
	return blast(ore, item, 4, 0.1, 10, 2)
end

function rivet_top.big_bad_blaster(ore, item)
	return blast(ore, item, 2.65, 0.05, 11, 1.6)
end

function rivet_top.golden_flame(ore, item)
	if ore:FindFirstChild("Fire") ~= nil then
		return
	end

	local flame
	local it___________________________________________________________________
	local it__________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("FlameBase")

	if it__________________________________________________________________ ~= nil then
		it___________________________________________________________________ = it__________________________________________________________________:FindFirstChild("Fire")
	else
		it___________________________________________________________________ = nil
	end

	if it___________________________________________________________________ ~= nil then
		flame = it___________________________________________________________________:Clone()
	else
		flame = nil
	end

	if flame == nil then
		return
	end

	flame.Parent = ore

	rivet_until(task.delay(6, rivet_thread("`after` at odd_upgraders.rivet:721", function()
		if flame.Parent == ore then
			ore:Destroy()
		end
	end, true)), ore)
end

local charges: {any} = {}

local function start_charge(item)
	charges[item] = 0

	item.Destroying:Connect(rivet_thread("`on` at odd_upgraders.rivet:736", function()
		charges[item] = nil
	end, true))
end

function rivet_top.start_rush(item)
	start_charge(item)

	local _129 = rivet_thread("`every` at odd_upgraders.rivet:746", function()
		charges[item] = math.clamp((charges[item] or 0) - 5, 0, 40)
	end, true)

	every(1, _129, rivet_life(item))
end

function rivet_top.rush(ore, item)
	if ore:FindFirstChild("Rushh") ~= nil then
		return false
	end

	do
		local _130 = Instance.new("BoolValue")
		_130.Name = "Rushh"
		_130.Parent = ore
	end

	local count: number = (charges[item] or 0) + 1
	charges[item] = count
	local ore_Cash___________________________________________ = rivet_child_sure(ore, "Cash")
	local _131 = math.ceil(ore_Cash___________________________________________.Value + count / 10) + count * 500
	if _131 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash___________________________________________.Value = _131
	ore.Reflectance += 0.2
	return true
end

@native function rivet_top.tesla_refute(ore, _)
	if ore:FindFirstChild("Reset") ~= nil then
		return false
	end

	local kept_: {any} = {["Cash"] = true, ["Negated"] = true, ["UltimateSacrifice"] = true, ["OreInfo"] = true}
	local count: number = 0

	for _, child in ore:GetChildren() do
		if not (kept_[child.Name] ~= nil) then
			child:Destroy()
			count += 1
		end
	end

	local ore_Cash____________________________________________ = rivet_child_sure(ore, "Cash")
	local _132 = ore_Cash____________________________________________.Value
	local _133 = math.ceil(math.min(count, 150) / 15)
	if _133 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash____________________________________________.Value = _132 * _133
	ore.Reflectance += 0.1

	do
		local _134 = Instance.new("BoolValue")
		_134.Name = "Reset"
		_134.Parent = ore
	end

	return true
end

function rivet_top.ore_cannon(ore, item)
	if ore:FindFirstChild("BodyVelocity") ~= nil then
		return true
	end

	local launch = Instance.new("BoolValue")
	launch.Name = "BodyVelocity"
	launch.Parent = ore

	rivet_until(task.delay(0.1, rivet_thread("`after` at odd_upgraders.rivet:797", function()
		launch:Destroy()
	end, true)), ore)

	local count = ore:FindFirstChild("Cannon")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count == nil then
		local _135 = Instance.new("IntValue")
		_135.Name = "Cannon"
		_135.Parent = ore
		count = _135
	end

	if count.Value > 4 then
		local it_____________________________________________________________________
		local it____________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Cannon")

		if it____________________________________________________________________ ~= nil then
			it_____________________________________________________________________ = it____________________________________________________________________:FindFirstChild("Error")
		else
			it_____________________________________________________________________ = nil
		end

		if it_____________________________________________________________________ ~= nil and not it_____________________________________________________________________:IsA("Sound") then
			it_____________________________________________________________________ = nil
		end

		if it_____________________________________________________________________ ~= nil then
			it_____________________________________________________________________:Play()
		end

		return true
	end

	local ore_Cash_____________________________________________ = rivet_child_sure(ore, "Cash")
	local _136 = math.ceil(ore_Cash_____________________________________________.Value * 1.5)
	if _136 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash_____________________________________________.Value = _136

	if count.Value > 0 then
		ore.Reflectance += 0.025
	end

	count.Value += 1
	return true
end

function rivet_top.hydra_blaster(ore, item)
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:821", @native function()
		for _ = 1, 3 do
			if ore:FindFirstChild("Cash") == nil then
				break
			end

			local ore_Cash______________________________________________ = rivet_child_sure(ore, "Cash")
			ore_Cash______________________________________________.Value *= 7
			ore.Reflectance += 0.15
			local chance: number = math.random(1, 10)

			if chance >= 9 then
				explode(ore, item, 1.2)
				task.wait()

				if chance == 10 then
					ore:Destroy()
				end
			elseif ore:FindFirstChild("Fire") == nil then
				local fire = Instance.new("Fire")
				fire.Parent = ore
				task.wait(3)

				if fire.Parent == ore then
					ore:Destroy()
				end
			end

			task.wait()
		end
	end)), ore))

	return true
end

function rivet_top.vampire_spore(ore, item)
	local charge: number = charges[item] or 0

	if charge < 100 then
		local ore_Cash_______________________________________________ = rivet_child_sure(ore, "Cash")

		if ore_Cash_______________________________________________.Value > 2 then
			local _137 = math.floor(ore_Cash_______________________________________________.Value * 0.5)
			if _137 * 0 ~= 0 then rivet_whole("math.floor") end
			ore_Cash_______________________________________________.Value = _137
			charges[item] = charge + 1
		end

		return true
	end

	if ore:FindFirstChild("Vampire") ~= nil then
		return false
	end

	charges[item] = 0

	do
		local _138 = Instance.new("BoolValue")
		_138.Name = "Vampire"
		_138.Parent = ore
	end

	local ore_Cash________________________________________________ = rivet_child_sure(ore, "Cash")
	local _139 = math.floor(ore_Cash________________________________________________.Value * 5000)
	if _139 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash________________________________________________.Value = _139
	ore.Reflectance += 2
	ore.BrickColor = BrickColor.new("Dark red")
	ore.Transparency = 0
	ore.Material = Enum.Material.Neon
	return true
end

function rivet_top.deadly_spore(ore, _)
	if ore:FindFirstChild("Spore") == nil then
		do
			local _140 = Instance.new("BoolValue")
			_140.Name = "Spore"
			_140.Parent = ore
		end

		local times: number = 5

		if ore:FindFirstChild("Fire") ~= nil then
			times += 2
		elseif ore:FindFirstChild("Smoke") ~= nil or ore:FindFirstChild("Radio") ~= nil then
			times += 1
		end

		local ore_Cash_________________________________________________ = rivet_child_sure(ore, "Cash")
		local _141 = math.floor(ore_Cash_________________________________________________.Value * times)
		if _141 * 0 ~= 0 then rivet_whole("math.floor") end
		ore_Cash_________________________________________________.Value = _141
		ore.Reflectance += 0.06
	end

	put_out(ore)
	return true
end

@native function put_out(ore)
	for _, child in ore:GetChildren() do
		if child:IsA("Fire") or child:IsA("Smoke") or child.Name == "Radio" or child.Name == "Radioactive" then
			child:Destroy()
		end
	end
end

function rivet_top.christmas_past(ore, _)
	if ore:FindFirstChild("ChristmasPast") ~= nil then
		return false
	end

	do
		local _142 = Instance.new("BoolValue")
		_142.Name = "ChristmasPast"
		_142.Parent = ore
	end

	local ore_Cash__________________________________________________ = rivet_child_sure(ore, "Cash")

	if ore_Cash__________________________________________________.Value > 500 then
		local _143 = math.ceil(ore_Cash__________________________________________________.Value * 2.45)
		if _143 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash__________________________________________________.Value = _143
		ore.Reflectance += 0.1
	elseif ore_Cash__________________________________________________.Value > 10 then
		local _144 = math.ceil(ore_Cash__________________________________________________.Value * 1000)
		if _144 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash__________________________________________________.Value = _144
		ore.Reflectance += 0.5
	else
		local _145 = math.ceil(ore_Cash__________________________________________________.Value * 10000)
		if _145 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash__________________________________________________.Value = _145
		ore.Reflectance += 1
	end

	return true
end

local function sweep(item)
	local scan = rivet_child_sure(item, "Model"):FindFirstChild("Scan")

	if scan ~= nil and not scan:IsA("BasePart") then
		scan = nil
	end

	if scan == nil then
		return
	end

	local near = rivet_child_sure(item, "Model"):FindFirstChild("Des1")

	if near ~= nil and not near:IsA("BasePart") then
		near = nil
	end

	if near == nil then
		return
	end

	local far = rivet_child_sure(item, "Model"):FindFirstChild("Des2")

	if far ~= nil and not far:IsA("BasePart") then
		far = nil
	end

	if far == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:942", @native function()
		while true do
			for _, end_ in {far, near} do
				for _ = 1, 30 do
					scan.CFrame -= (scan.Position - end_.Position) / 20
					task.wait()
				end
			end
		end
	end)), item))
end

function rivet_top.twitch_scan(ore, _)
	if ore:FindFirstChild("Scanned") ~= nil then
		return false
	end

	local ore_Cash___________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash___________________________________________________.Value = (ore_Cash___________________________________________________.Value + 1000) * 5
	ore.Reflectance += 0.09

	do
		local _146 = Instance.new("BoolValue")
		_146.Name = "Scanned"
		_146.Parent = ore
	end

	return true
end

local function ancient(ore, times: number)
	if ore:FindFirstChild("AncientTemple") ~= nil then
		return false
	end

	do
		local _147 = Instance.new("BoolValue")
		_147.Name = "AncientTemple"
		_147.Parent = ore
	end

	local ore_Cash____________________________________________________ = rivet_child_sure(ore, "Cash")
	local _148 = math.floor(ore_Cash____________________________________________________.Value * math.max(remainder(ore_Cash____________________________________________________.Value, 7) * times, 1))
	if _148 * 0 ~= 0 then rivet_whole("math.floor") end
	local worth: number = _148

	if worth > ore_Cash____________________________________________________.Value then
		ore_Cash____________________________________________________.Value = worth
		ore.Reflectance += 0.05
	end

	return true
end

function rivet_top.ancient_temple(ore, _)
	return ancient(ore, 1)
end

function rivet_top.ancient_coliseum(ore, _)
	return ancient(ore, 4)
end

function rivet_top.spectral(ore, _)
	if ore:FindFirstChild("Spectral") ~= nil then
		return false
	end

	do
		local _149 = Instance.new("BoolValue")
		_149.Name = "Spectral"
		_149.Parent = ore
	end

	local count: number = #ore:GetChildren()

	if count > 40 then
		return false
	end

	local ore_Cash_____________________________________________________ = rivet_child_sure(ore, "Cash")
	local _150 = math.floor(ore_Cash_____________________________________________________.Value * (4.5 - count / 10))
	if _150 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_____________________________________________________.Value = _150
	ore.Reflectance += 0.1
	return true
end

function rivet_top.large_ore(ore, _)
	local ore_Cash______________________________________________________ = rivet_child_sure(ore, "Cash")
	local cash: number = ore_Cash______________________________________________________.Value
	local _151

	if cash <= 5000 then
		_151 = {1.5, 0.05}
	elseif cash < 10000 then
		_151 = {1.2, 0.02}
	elseif cash < 15000 then
		_151 = {1.05, 0.005}
	elseif cash < 50000 then
		_151 = {1.01, 0.001}
	else
		return false
	end

	local times: number, shine: number = _151[1], _151[2]
	local _152 = math.ceil(cash * times)
	if _152 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash______________________________________________________.Value = _152
	ore.Reflectance += shine
	return true
end

function rivet_top.pizza_parlor(ore, _)
	if ore:FindFirstChild("OverClockedPizza") ~= nil then
		return false
	end

	do
		local _153 = Instance.new("BoolValue")
		_153.Name = "OverClockedPizza"
		_153.Parent = ore
	end

	local shine: number = ore.Reflectance
	local times: number = if shine <= -0.07 then 50000 else if shine <= -0.02 then 500 else if shine <= 0.04 then 25 else 5
	local ore_Cash_______________________________________________________ = rivet_child_sure(ore, "Cash")
	local _154 = math.floor(ore_Cash_______________________________________________________.Value * times)
	if _154 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_______________________________________________________.Value = _154

	if shine <= -0.07 then
		ore.Reflectance += 1
	end

	ore.Reflectance += 0.05
	return true
end

rivet_top.spooky = {["Hades' Fang"] = true, ["Nightmare"] = true, ["SpookDemon-66,666"] = true, ["SpookLord-95,000"] = true, ["Spookmaster-5000"] = true}

function rivet_top.great_pumpkin(ore, _)
	if ore:FindFirstChild("GreatPumpkin") ~= nil then
		return false
	end

	do
		local _155 = Instance.new("BoolValue")
		_155.Name = "GreatPumpkin"
		_155.Parent = ore
	end

	local times: number = 3

	if ore:FindFirstChild("PumpkinHero") ~= nil then
		times *= 2
	end

	if ore:FindFirstChild("PumpkinPatch") ~= nil then
		times *= 2
	end

	if rivet_top.spooky[ore.Name] ~= nil then
		times *= 10
	end

	local ore_Cash________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _156 = math.floor(ore_Cash________________________________________________________.Value * times)
	if _156 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash________________________________________________________.Value = _156
	ore.Reflectance += 0.05
	return true
end

function rivet_top.virtual_enhancer(ore, _)
	if ore:FindFirstChild("Digital") ~= nil then
		return false
	end

	do
		local _157 = Instance.new("BoolValue")
		_157.Name = "Digital"
		_157.Parent = ore
	end

	local origin
	local it______________________________________________________________________ = ore:FindFirstChild("OreInfo")

	if it______________________________________________________________________ ~= nil then
		origin = it______________________________________________________________________:FindFirstChild("Origin")
	else
		origin = nil
	end

	if origin ~= nil and not origin:IsA("ObjectValue") then
		origin = nil
	end

	local rate: number = 1
	local hitbox
	local it________________________________________________________________________ = if origin ~= nil then origin.Value else nil

	if it________________________________________________________________________ ~= nil then
		hitbox = it________________________________________________________________________:FindFirstChild("Hitbox")
	else
		hitbox = nil
	end

	if hitbox ~= nil and not hitbox:IsA("BasePart") then
		hitbox = nil
	end

	if hitbox ~= nil then
		rate = math.clamp(vector.magnitude(ore.Position - hitbox.Position) / 10, 1, 30)
	end

	local ore_Cash_________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _158 = math.floor(ore_Cash_________________________________________________________.Value * rate)
	if _158 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_________________________________________________________.Value = _158
	ore.Reflectance += rate / 5 * 0.05
	return true
end

function rivet_top.loop_de_loop(ore, _)
	local loops = ore:FindFirstChild("Loopd")

	if loops ~= nil and not loops:IsA("IntValue") then
		loops = nil
	end

	if loops ~= nil then
		if loops.Value <= 0 or rivet_child_sure(ore, "Cash").Value >= 10 ^ 35 then
			return false
		end

		local ore_Cash__________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _159 = math.ceil(ore_Cash__________________________________________________________.Value * 2)
		if _159 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash__________________________________________________________.Value = _159
		ore.Reflectance += 0.2
		loops.Value += 1

		rivet_until(task.delay(2, rivet_thread("`after` at odd_upgraders.rivet:1127", function()
			loops.Value -= 1
		end, true)), ore)

		return true
	end

	local loops = Instance.new("IntValue")
	loops.Name = "Loopd"
	loops.Value = 1
	loops.Parent = ore
	local ore_Cash___________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _160 = math.ceil(ore_Cash___________________________________________________________.Value * 3)
	if _160 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash___________________________________________________________.Value = _160
	ore.Reflectance += 0.23

	rivet_until(task.delay(3, rivet_thread("`after` at odd_upgraders.rivet:1138", function()
		loops.Value -= 1
	end, true)), ore)

	return true
end

local precise: {any} = {{upto = 500000, times = 1.4, shine = 0.05}, {upto = 5000000, times = 1.15, shine = 0.02}, {upto = 100000000, times = 1.05, shine = 0.01}}

local function refine(ore, tiers: {any})
	local ore_Cash____________________________________________________________ = rivet_child_sure(ore, "Cash")
	local tier: {any} = tier_of(tiers, ore_Cash____________________________________________________________.Value)

	if tier == nil then
		return false
	end

	local _161 = math.floor(ore_Cash____________________________________________________________.Value * tier.times)
	if _161 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash____________________________________________________________.Value = _161
	ore.Reflectance += tier.shine
	return true
end

function rivet_top.precision(ore, item)
	if ore.Size.X <= 1.3 then
		return refine(ore, precise)
	end

	do
		local _162 = Instance.new("Fire")
		_162.Size = 1
		_162.Parent = ore
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:1170", function()
		task.wait(3)

		if ore:FindFirstChild("Fire") ~= nil then
			ore:Destroy()
			return
		end

		if not refine(ore, precise) then
			local it__________________________________________________________________________
			local it_________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

			if it_________________________________________________________________________ ~= nil then
				it__________________________________________________________________________ = it_________________________________________________________________________:FindFirstChild("Error")
			else
				it__________________________________________________________________________ = nil
			end

			if it__________________________________________________________________________ ~= nil and not it__________________________________________________________________________:IsA("Sound") then
				it__________________________________________________________________________ = nil
			end

			if it__________________________________________________________________________ ~= nil then
				it__________________________________________________________________________:Play()
			end

			flash(item, {"Upgrade"}, "Deep orange", 0.1)
		end
	end)), ore))

	return true
end

rivet_top.supressed = {{upto = 10 ^ 23, times = 1.7, shine = 0.05}}
rivet_top.blasted = {{upto = 500000000, times = 1.45, shine = 0.05}, {upto = 5000000000, times = 1.25, shine = 0.04}, {upto = 50000000000, times = 1.15, shine = 0.03}, {upto = 500000000000, times = 1.05, shine = 0.01}}

local function freon(ore, item, tiers: {any})
	local toothpaste: Color3 = brick("Toothpaste")
	local fire = ore:FindFirstChild("Fire")

	if fire ~= nil then
		fire:Destroy()
		flash_to(item, "Upgrade", brick("White"), toothpaste, 0.1)
		flash_to(item, "Upgrade2", toothpaste, toothpaste, 0.1)
		return true
	end

	if not refine(ore, tiers) then
		flash_to(item, "Upgrade2", brick("Bright red"), toothpaste, 0.1)
		return false
	end

	return true
end

function rivet_top.freon_supressor(ore, item)
	return freon(ore, item, rivet_top.supressed)
end

function rivet_top.freon_blast(ore, item)
	return freon(ore, item, rivet_top.blasted)
end

function rivet_top.heat_condenser(ore, _)
	local burning: boolean = ore:FindFirstChild("Fire") ~= nil
	local count = ore:FindFirstChild("Condense")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count ~= nil then
		if count.Value > 3 or not burning then
			return false
		end

		local ore_Cash_____________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash_____________________________________________________________.Value *= 2
		ore.Reflectance += 0.1
		count.Value += 1
		return true
	end

	if not burning then
		return false
	end

	do
		local _163 = Instance.new("IntValue")
		_163.Name = "Condense"
		_163.Value = 1
		_163.Parent = ore
	end

	local ore_Cash______________________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash______________________________________________________________.Value = ore_Cash______________________________________________________________.Value * 3 + 10000
	ore.Reflectance += 0.1
	return true
end

function rivet_top.winterheart(ore, _)
	local ore_Cash_______________________________________________________________ = rivet_child_sure(ore, "Cash")
	local cash: number = ore_Cash_______________________________________________________________.Value

	if cash < 0 then
		ore_Cash_______________________________________________________________.Value = 1000000000
		ore.Reflectance = 1

		do
			local _164 = Instance.new("BoolValue")
			_164.Name = "Frostheart"
			_164.Parent = ore
		end
	elseif cash <= 500 then
		local _165 = math.ceil(cash)
		if _165 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash_______________________________________________________________.Value = _165 ^ 2
		ore.Reflectance += 0.5
	elseif cash <= 10000000 then
		local _166 = math.floor(cash * 5)
		if _166 * 0 ~= 0 then rivet_whole("math.floor") end
		ore_Cash_______________________________________________________________.Value = _166
		ore.Reflectance += 0.1
	elseif ore:FindFirstChild("Frostheart") == nil then
		local _167 = rivet_child_sure(ore, "Cash")
		local _168 = math.floor(cash * 3)
		if _168 * 0 ~= 0 then rivet_whole("math.floor") end
		_167.Value = _168
		ore.Reflectance += 0.05

		do
			local _169 = Instance.new("BoolValue")
			_169.Name = "Frostheart"
			_169.Parent = ore
		end
	else
		return false
	end

	return true
end

function rivet_top.ore_roaster(ore, _)
	if ore:FindFirstChild("Fire") == nil then
		return false
	end

	local count = ore:FindFirstChild("Roaster")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count ~= nil then
		if count.Value > 5 then
			return false
		end

		local ore_Cash________________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash________________________________________________________________.Value *= 2 - count.Value / 5
		ore.Reflectance += 0.05
		count.Value += 1
		return true
	end

	local ore_Cash_________________________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash_________________________________________________________________.Value *= 2
	ore.Reflectance += 0.05

	do
		local _170 = Instance.new("IntValue")
		_170.Name = "Roaster"
		_170.Value = 1
		_170.Parent = ore
	end

	return true
end

function rivet_top.scorch(ore, _)
	burn(ore, 4)
end

function rivet_top.burst(ore, item)
	if ore:FindFirstChild("BurstRef") ~= nil then
		return false
	end

	do
		local _171 = Instance.new("BoolValue")
		_171.Name = "BurstRef"
		_171.Parent = ore
	end

	local ore_Cash__________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _172 = math.floor(ore_Cash__________________________________________________________________.Value * 1.1)
	if _172 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash__________________________________________________________________.Value = _172
	local charge: number = (charges[item] or 0) + 1
	local glass = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if glass ~= nil and not glass:IsA("BasePart") then
		glass = nil
	end

	if charge < 11 then
		charges[item] = charge
		local glass = glass

		if glass ~= nil then
			glass.Transparency = 1 - charge / 10
		end

		return true
	end

	charges[item] = 0
	local charger = rivet_child_sure(item, "Model"):FindFirstChild("Charge")

	if charger ~= nil and not charger:IsA("BasePart") then
		charger = nil
	end

	if charger == nil then
		return true
	end

	charger.Material = Enum.Material.Neon
	charger.Transparency = 0.4
	local ore_Cash___________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _173 = math.floor(ore_Cash___________________________________________________________________.Value * 500)
	if _173 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash___________________________________________________________________.Value = _173
	ore.Reflectance = 0.2 + ore.Reflectance * 2
	ore.BrickColor = BrickColor.new("Bright red")
	ore.Material = Enum.Material.Neon
	ore.Transparency = 0

	rivet_until(task.delay(0.1, rivet_thread("`after` at odd_upgraders.rivet:1341", function()
		charger.Material = Enum.Material.SmoothPlastic
		charger.Transparency = 0.7
		local glass = glass

		if glass ~= nil then
			glass.Transparency = 1 - (charges[item] or 0) / 10
		end
	end, true)), item)

	return true
end

function rivet_top.azure_spore(ore, _)
	if ore:FindFirstChild("Azure") ~= nil or ore:FindFirstChild("Spore") ~= nil then
		rivet_until(task.delay(0.1, rivet_thread("`after` at odd_upgraders.rivet:1358", function()
			cleanse(ore)
		end, true)), ore)

		return false
	end

	do
		local _174 = Instance.new("BoolValue")
		_174.Name = "Azure"
		_174.Parent = ore
	end

	local ore_Cash____________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _175 = math.floor(ore_Cash____________________________________________________________________.Value * 10)
	if _175 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash____________________________________________________________________.Value = _175
	ore.Reflectance += 0.12

	do
		local _176 = Instance.new("BoolValue")
		_176.Name = "Spore"
		_176.Parent = ore
	end

	cleanse(ore)
	return true
end

function cleanse(ore)
	put_out(ore)
	ore.Reflectance += 0.03
	local ore_Cash_____________________________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash_____________________________________________________________________.Value += remainder(ore_Cash_____________________________________________________________________.Value, 50000)
end

function rivet_top.endpoint(ore, _)
	local shine: number = ore.Reflectance
	local ore_Cash______________________________________________________________________ = rivet_child_sure(ore, "Cash")

	if ore_Cash______________________________________________________________________.Value <= 2500000 then
		local _177 = if shine >= 2 then {3.2, 0.15} else if shine >= 1 then {2.4, 0.1} else if shine >= 0.35 then {1.75, 0.07} else {1.6, 0.04}
		local times: number, more: number = _177[1], _177[2]
		local _178 = math.floor(ore_Cash______________________________________________________________________.Value * times)
		if _178 * 0 ~= 0 then rivet_whole("math.floor") end
		ore_Cash______________________________________________________________________.Value = _178
		ore.Reflectance += more
		return true
	end

	if ore:FindFirstChild("Endpoint") ~= nil or shine < 1.5 then
		return false
	end

	do
		local _179 = Instance.new("BoolValue")
		_179.Name = "Endpoint"
		_179.Parent = ore
	end

	local ore_Cash_______________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _180 = math.ceil(ore_Cash_______________________________________________________________________.Value * 1.8)
	if _180 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash_______________________________________________________________________.Value = _180
	return true
end

function rivet_top.raised_wide(ore, _)
	local ore_Cash________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local cash: number = ore_Cash________________________________________________________________________.Value
	local _181 = if cash < 100 then {250, 0.05} else if cash < 1000 then {1000, 0.05} else if cash < 10000 then {7500, 0.08} else if cash < 15000 then {10000, 0.05} else if cash < 25000 then {15000, 0.05} else if cash < 50000 then {25000, 0.05} else if cash < 100000 then {40000, 0.05} else {50000, 0.05}
	local more: number, shine: number = _181[1], _181[2]
	ore_Cash________________________________________________________________________.Value = cash + more
	ore.Reflectance += shine
	return true
end

function rivet_top.scorching(ore, item)
	if ore:FindFirstChild("Scorched") ~= nil then
		return false
	end

	do
		local _182 = Instance.new("BoolValue")
		_182.Name = "Scorched"
		_182.Parent = ore
	end

	if ore:FindFirstChild("Fire") ~= nil then
		local ore_Cash_________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _183 = math.floor(ore_Cash_________________________________________________________________________.Value * 2)
		if _183 * 0 ~= 0 then rivet_whole("math.floor") end
		ore_Cash_________________________________________________________________________.Value = _183
		ore.Reflectance += 0.05
	elseif ore.Material == Enum.Material.Ice then
		local ore_Cash__________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _184 = math.ceil(ore_Cash__________________________________________________________________________.Value * 6)
		if _184 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash__________________________________________________________________________.Value = _184
		ore.Reflectance += 0.15
		flash_to(item, "Upgrade", Color3.new(0.7, 0.7, 1), brick("Light orange"), 0.1)
	elseif ore.Material == Enum.Material.DiamondPlate then
		local ore_Cash___________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _185 = math.ceil(ore_Cash___________________________________________________________________________.Value * 5)
		if _185 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash___________________________________________________________________________.Value = _185
		ore.Reflectance += 0.12
	else
		local ore_Cash____________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _186 = math.ceil(ore_Cash____________________________________________________________________________.Value * 4)
		if _186 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash____________________________________________________________________________.Value = _186
		ore.Reflectance += 0.1
	end

	return true
end

function rivet_top.dystopian(ore, item)
	if ore:FindFirstChild("Dystopian") ~= nil then
		return false
	end

	do
		local _187 = Instance.new("BoolValue")
		_187.Name = "Dystopian"
		_187.Parent = ore
	end

	local love: number = charges[item] or 0

	if love <= 6000 then
		love += 1
		charges[item] = love
	end

	local style: number = 3

	if ore:FindFirstChild("Fire") ~= nil then
		style += 4
	end

	if ore:FindFirstChild("Sparkles") ~= nil then
		style += 7
	end

	if ore:FindFirstChild("Smoke") ~= nil then
		style += 5
	end

	if ore:FindFirstChild("Radioactive") ~= nil then
		style += 12
	end

	if ore.Reflectance > 2 then
		style += 7
	elseif ore.Reflectance > 1 then
		style += 4
	end

	local ore_Cash_____________________________________________________________________________ = rivet_child_sure(ore, "Cash")

	if ore_Cash_____________________________________________________________________________.Value == 2 then
		style += 500
	elseif ore_Cash_____________________________________________________________________________.Value == 1337 then
		style += 75000
	end

	style += love / 1500
	local _188 = math.ceil(ore_Cash_____________________________________________________________________________.Value * style)
	if _188 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash_____________________________________________________________________________.Value = _188
	ore.Reflectance += 1
	return true
end

local function hatch(ore)
	local wait = Instance.new("BoolValue")
	wait.Name = "EggDebounce"
	wait.Parent = ore

	rivet_until(task.delay(6, rivet_thread("`after` at odd_upgraders.rivet:1520", function()
		wait:Destroy()
	end, true)), ore)
end

function rivet_top.diamond_egg(ore, _)
	if ore:FindFirstChild("EggDebounce") ~= nil then
		rivet_until(task.delay(0.1, rivet_thread("`after` at odd_upgraders.rivet:1528", function()
			hatch(ore)
		end, true)), ore)

		return false
	end

	local count = ore:FindFirstChild("DiamondEgg")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count ~= nil then
		if count.Value > 3 then
			return false
		end

		local ore_Cash______________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash______________________________________________________________________________.Value *= 2.5
		ore.Reflectance += 0.06
		count.Value += 1
		hatch(ore)
		return true
	end

	do
		local _189 = Instance.new("IntValue")
		_189.Name = "DiamondEgg"
		_189.Value = 1
		_189.Parent = ore
	end

	local ore_Cash_______________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash_______________________________________________________________________________.Value *= 2.5
	ore.Reflectance += 0.07
	hatch(ore)
	return true
end

function rivet_top.yellow_trans(ore, _)
	local fire = Instance.new("Fire")
	fire.Parent = ore

	rivet_until(task.delay(3, rivet_thread("`after` at odd_upgraders.rivet:1559", function()
		if fire.Parent == ore then
			ore:Destroy()
		end
	end, true)), ore)
end

function rivet_top.molten_forge(ore, _)
	if ore:FindFirstChild("MoltenForge") ~= nil then
		return false
	end

	do
		local _190 = Instance.new("BoolValue")
		_190.Name = "MoltenForge"
		_190.Parent = ore
	end

	local ore_Cash________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _191 = math.floor(ore_Cash________________________________________________________________________________.Value * 3)
	if _191 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash________________________________________________________________________________.Value = _191
	ore.Reflectance += 0.05
	local color: BrickColor = ore.BrickColor
	local was: PhysicalProperties = ore.CurrentPhysicalProperties
	ore.CustomPhysicalProperties = PhysicalProperties.new(0.1, 0, was.Elasticity)
	ore.Material = Enum.Material.Neon
	ore.BrickColor = BrickColor.new("Neon orange")

	rivet_until(task.delay(math.random(50, 100) / 75, rivet_thread("`after` at odd_upgraders.rivet:1582", function()
		ore.Material = Enum.Material.DiamondPlate
		local ore_Cash_________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _192 = math.floor(ore_Cash_________________________________________________________________________________.Value * 2)
		if _192 * 0 ~= 0 then rivet_whole("math.floor") end
		ore_Cash_________________________________________________________________________________.Value = _192
		ore.Reflectance += 0.05
		ore.CustomPhysicalProperties = PhysicalProperties.new(was.Density * 2.5, was.Friction, was.Elasticity)
		ore.BrickColor = color
	end, true)), ore)

	return true
end

function rivet_top.start_welder(item)
	local heat = rivet_child_sure(item, "Model"):FindFirstChild("Count")

	if heat ~= nil and not heat:IsA("IntValue") then
		heat = nil
	end

	if heat == nil then
		return
	end

	local lava = rivet_child_sure(item, "Model"):FindFirstChild("Lava")

	if lava ~= nil and not lava:IsA("BasePart") then
		lava = nil
	end

	if lava == nil then
		return
	end

	local face = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if face ~= nil and not face:IsA("BasePart") then
		face = nil
	end

	if face == nil then
		return
	end

	lava.Touched:Connect(rivet_thread("`on` at odd_upgraders.rivet:1600", function(hit)
		if hit:FindFirstChild("Fuel") ~= nil then
			hit:Destroy()
			heat.Value += 1
		end
	end, true))

	burn_down(item, heat, face, "White")
end

function burn_down(item, heat, face, lit: string)
	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:1613", @native function()
		while true do
			if heat.Value > 0 then
				face.BrickColor = BrickColor.new(lit)
				task.wait(1)
				heat.Value -= 1
			else
				face.BrickColor = BrickColor.new("Black")
				task.wait(1)
			end
		end
	end)), item))
end

function rivet_top.first_weld(ore)
	do
		local _193 = Instance.new("NumberValue")
		_193.Name = "Welding"
		_193.Value = 1
		_193.Parent = ore
	end

	local ore_Cash__________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _194 = math.ceil(ore_Cash__________________________________________________________________________________.Value * 2)
	if _194 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash__________________________________________________________________________________.Value = _194
	ore.Reflectance += 0.05
	return true
end

function rivet_top.welder(ore, item)
	local heat = rivet_child_sure(item, "Model"):FindFirstChild("Count")

	if heat ~= nil and not heat:IsA("IntValue") then
		heat = nil
	end

	if heat == nil then
		return true
	end

	if heat.Value <= 0 then
		return true
	end

	local welds = ore:FindFirstChild("Welding")

	if welds ~= nil and not welds:IsA("NumberValue") then
		welds = nil
	end

	if welds == nil then
		return rivet_top.first_weld(ore)
	end

	if welds.Value >= math.random(3, 5) then
		local face = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

		if face ~= nil and not face:IsA("BasePart") then
			face = nil
		end

		if face == nil then
			return true
		end

		face.BrickColor = BrickColor.new("Black")
		local it___________________________________________________________________________ = face:FindFirstChild("Error")

		if it___________________________________________________________________________ ~= nil and not it___________________________________________________________________________:IsA("Sound") then
			it___________________________________________________________________________ = nil
		end

		if it___________________________________________________________________________ ~= nil then
			it___________________________________________________________________________:Play()
		end

		rivet_until(task.delay(0.1, rivet_thread("`after` at odd_upgraders.rivet:1651", function()
			if face.BrickColor == BrickColor.new("Black") then
				face.BrickColor = BrickColor.new("White")
			end
		end, true)), item)

		return true
	end

	welds.Value += 1
	local ore_Cash___________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _195 = math.ceil(ore_Cash___________________________________________________________________________________.Value * 1.75)
	if _195 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash___________________________________________________________________________________.Value = _195
	ore.Reflectance += 0.05
	return true
end

function rivet_top.pirate_cove(ore, item)
	if ore:FindFirstChild("Pirateee") ~= nil then
		return false
	end

	do
		local _196 = Instance.new("BoolValue")
		_196.Name = "Pirateee"
		_196.Parent = ore
	end

	charges[item] = 0
	local hook = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if hook == nil then
		return true
	end

	local rope = hook:FindFirstChild("RopeConstraint")

	if rope ~= nil and not rope:IsA("RopeConstraint") then
		rope = nil
	end

	if rope == nil then
		return true
	end

	local _197 = hook:FindFirstChild("Attachment")
	if _197 ~= nil and not _197:IsA("Attachment") then _197 = nil end
	rope.Attachment0 = _197
	local _199 = ore:FindFirstChild("Attachment")
	if _199 ~= nil and not _199:IsA("Attachment") then _199 = nil end
	local _198 = _199

	if _198 == nil then
		local _200 = Instance.new("Attachment")
		_200.Parent = ore
		_198 = _200
	end

	rope.Attachment1 = _198
	return true
end

function rivet_top.start_pirate(item)
	start_charge(item)
	local rope
	local it____________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if it____________________________________________________________________________ ~= nil then
		rope = it____________________________________________________________________________:FindFirstChild("RopeConstraint")
	else
		rope = nil
	end

	if rope ~= nil and not rope:IsA("RopeConstraint") then
		rope = nil
	end

	if rope == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:1687", @native function()
		while true do
			task.wait(0.5)
			local _201
			local it_____________________________________________________________________________ = rope.Attachment1

			if it_____________________________________________________________________________ ~= nil then
				_201 = it_____________________________________________________________________________.Parent
			else
				_201 = nil
			end

			local ore = rivet_as_kids(_201, rivet_kids_Ore)

			if ore == nil then
				continue
			end

			local count: number = charges[item] or 0

			if count >= 25 then
				rope.Attachment1 = nil
				continue
			end

			charges[item] = count + 1
			local ore_Cash____________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
			local _202 = math.ceil(ore_Cash____________________________________________________________________________________.Value * 1.13)
			if _202 * 0 ~= 0 then rivet_whole("math.ceil") end
			ore_Cash____________________________________________________________________________________.Value = _202
			ore.Reflectance += 0.01
			rope.Color = BrickColor.new("Bright yellow")
			task.wait(0.1)
			rope.Color = BrickColor.new("Earth orange")
		end
	end)), item))
end

local daylit: {any} = {}

function rivet_top.start_lunar(item)
	local glass = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if glass ~= nil and not glass:IsA("BasePart") then
		glass = nil
	end

	if glass == nil then
		return
	end

	local glow = glass:FindFirstChild("Particle")

	if glow ~= nil and not glow:IsA("ParticleEmitter") then
		glow = nil
	end

	local light = glass:FindFirstChild("PointLight")

	if light ~= nil and not light:IsA("PointLight") then
		light = nil
	end

	item.Destroying:Connect(rivet_thread("`on` at odd_upgraders.rivet:1717", function()
		daylit[item] = nil
	end, true))

	local function _203(night: boolean)
		local _204 = daylit[item]

		if _204 == nil then
			_204 = false
		end

		local was_night: boolean = not _204

		if not night then
			if was_night then
				task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:1726", @native function()
					for _ = 1, 10 do
						glass.Transparency += 0.05
						task.wait()
					end
				end)), item))
			end

			local glow = glow

			if glow ~= nil then
				glow.Enabled = false
			end

			local light = light

			if light ~= nil then
				light.Enabled = false
			end

			daylit[item] = true
		else
			if not was_night then
				task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:1745", @native function()
					for _ = 1, 10 do
						glass.Transparency -= 0.05
						task.wait()
					end

					local glow = glow

					if glow ~= nil then
						glow.Enabled = true
					end

					local light = light

					if light ~= nil then
						light.Enabled = true
					end
				end)), item))
			end

			daylit[item] = false
		end
	end

	rivet_top.every_night(item, _203)
end

function rivet_top.every_night(item, then_)
	local night = rivet_child_sure(storage, "NightTime")
	then_(night.Value)

	rivet_until(night.Changed:Connect(rivet_thread("`on` at odd_upgraders.rivet:1771", function()
		then_(night.Value)
	end, true)), item)
end

function rivet_top.lunar(ore, item)
	local _205 = daylit[item]

	if _205 == nil then
		_205 = false
	end

	if _205 then
		return true
	end

	local count = ore:FindFirstChild("Lunar")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count == nil then
		local _206 = Instance.new("IntValue")
		_206.Name = "Lunar"
		_206.Parent = ore
		count = _206
	end

	if count.Value >= 3 then
		return false
	end

	count.Value += 1
	local ore_Cash_____________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash_____________________________________________________________________________________.Value *= 2
	ore.Reflectance += 0.05
	return true
end

local function shine_star(ore, item, star: {any})
	local cash: number = rivet_child_sure(ore, "Cash").Value

	if cash > star.cap then
		return false
	end

	local times: number = star.times

	if ore:FindFirstChild("NovaStar") ~= nil then
		times = times * star.nova
	end

	if cash >= star.tenth then
		times = 1 + (times - 1) * 0.1
	elseif cash >= star.quarter then
		times = 1 + (times - 1) * 0.25
	elseif cash >= star.half then
		times = 1 + (times - 1) * 0.5
	end

	local _207 = rivet_child_sure(ore, "Cash")
	local _208 = math.floor(cash * times)
	if _208 * 0 ~= 0 then rivet_whole("math.floor") end
	_207.Value = _208
	ore.Reflectance += star.shine

	if ore:FindFirstChild("Fire") == nil then
		local own: Color3
		local it______________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild(star.part)

		if it______________________________________________________________________________ ~= nil and not it______________________________________________________________________________:IsA("BasePart") then
			it______________________________________________________________________________ = nil
		end

		if it______________________________________________________________________________ ~= nil then
			own = it______________________________________________________________________________.Color
		else
			own = nil
		end

		if own == nil then
			own = Color3.new(1, 1, 1)
		end

		local fire = Instance.new("Fire")
		fire.Heat = star.heat
		fire.Color = star.color or own
		fire.SecondaryColor = star.dark or own
		fire.Parent = ore

		rivet_until(task.delay(star.burns, rivet_thread("`after` at odd_upgraders.rivet:1849", function()
			if fire.Parent == ore then
				ore:Destroy()
			end
		end, true)), ore)
	end

	return true
end

local ember: Color3 = Color3.fromRGB(236, 56, 32)
local cinder: Color3 = Color3.fromRGB(139, 35, 28)
rivet_top.catalyzed = {cap = 10 ^ 60, times = 1.6, nova = 3, tenth = 10 ^ 55, quarter = 10 ^ 50, half = 10 ^ 40, shine = 0.045, heat = 17, color = ember, dark = cinder, burns = 3, part = "Upgrade"}

function rivet_top.catalyzed_star(ore, item)
	if ore:FindFirstChild("CataStar") ~= nil then
		return shine_star(ore, item, rivet_top.catalyzed)
	end

	do
		local _209 = Instance.new("BoolValue")
		_209.Name = "CataStar"
		_209.Parent = ore
	end

	local marked: boolean = ore:FindFirstChild("NovaStar") ~= nil
	local ore_Cash______________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _210 = math.floor(ore_Cash______________________________________________________________________________________.Value * (if marked then 20 else 5))
	if _210 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash______________________________________________________________________________________.Value = _210
	ore.Reflectance += 0.1
	return true
end

rivet_top.morning = {cap = 10 ^ 60, times = 1.7, nova = 4, tenth = 10 ^ 55, quarter = 10 ^ 50, half = 10 ^ 40, shine = 0.03, heat = 15, color = ember, dark = cinder, burns = 2, part = "Upgrade"}
rivet_top.neutron = {cap = 10 ^ 72, times = 1.65, nova = 4, tenth = 10 ^ 65, quarter = 10 ^ 60, half = 10 ^ 50, shine = 0.05, heat = 15, color = nil, dark = nil, burns = 3, part = "Upgrade"}
rivet_top.neutron_far = {cap = 10 ^ 72, times = 2, nova = 4, tenth = 10 ^ 65, quarter = 10 ^ 60, half = 10 ^ 50, shine = 0.07, heat = 15, part = "Upgrade2", color = nil, dark = nil, burns = 3}
local stamps: {any} = {}

local function start_stamp(item)
	stamps[item] = HttpService:GenerateGUID()

	item.Destroying:Connect(rivet_thread("`on` at odd_upgraders.rivet:1936", function()
		stamps[item] = nil
	end, true))
end

function rivet_top.stamp(ore, name: string)
	local last = ore:FindFirstChild(name)

	if last ~= nil and not last:IsA("NumberValue") then
		last = nil
	end

	if last ~= nil then
		local since: number = os.clock() - last.Value
		local _211 = since <= 1.5

		if _211 then
			local _212 = math.random(-150, 150)
			local _213 = math.ceil(since * 150)
			if _213 * 0 ~= 0 then rivet_whole("math.ceil") end
			_211 = _212 >= _213
		end

		if _211 then
			ore:Destroy()
			return
		end

		last:Destroy()
	end

	local mark = Instance.new("NumberValue")
	mark.Name = name
	mark.Value = os.clock()
	mark.Parent = ore

	rivet_until(task.delay(1.5, rivet_thread("`after` at odd_upgraders.rivet:1957", function()
		mark:Destroy()
	end, true)), ore)
end

local function marking_star(ore, item, star: {any}, mark: string)
	if not shine_star(ore, item, star) then
		return false
	end

	local name: string = stamps[item] or "Star"
	rivet_top.stamp(ore, name .. mark)
	return true
end

function rivet_top.morning_star(ore, item)
	return marking_star(ore, item, rivet_top.morning, "")
end

function rivet_top.neutron_star(ore, item)
	return marking_star(ore, item, rivet_top.neutron, "")
end

function rivet_top.neutron_far_side(ore, item)
	return marking_star(ore, item, rivet_top.neutron_far, "2")
end

rivet_top.spared = {["Cash"] = true, ["Negated"] = true, ["OreInfo"] = true, ["Reset"] = true}

@native local function sacrifice(ore)
	for _, child in ore:GetChildren() do
		if not (rivet_top.spared[child.Name] ~= nil) then
			child:Destroy()
		end
	end
end

function rivet_top.ultimate_sacrifice(ore, item)
	local ore_Cash_______________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local cash: number = ore_Cash_______________________________________________________________________________________.Value

	if ore.Reflectance <= 0 then
		local small: boolean = cash < 1000000000
		local _214 = math.ceil(cash * (if small then 25 else 50))
		if _214 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash_______________________________________________________________________________________.Value = _214
		ore.Reflectance = if small then 0.5 else 1
		local back: string = if small then "Lily white" else "Bright yellow"
		flash_to(item, "Upgrade", brick("Hot pink"), brick(back), 0.1)
		return true
	end

	if ore:FindFirstChild("UltimateSacrifice") == nil then
		sacrifice(ore)

		do
			local _215 = Instance.new("BoolValue")
			_215.Name = "UltimateSacrifice"
			_215.Parent = ore
		end

		local _216 = rivet_child_sure(ore, "Cash")
		local _217 = 5000 + math.floor(cash * 2.5)
		if _217 * 0 ~= 0 then rivet_whole("math.floor") end
		_216.Value = _217
		ore.Reflectance += 0.15
		return true
	end

	if cash >= 10 ^ 15 then
		return false
	end

	local _218 = rivet_child_sure(ore, "Cash")
	local _219 = math.ceil(cash * 1.05)
	if _219 * 0 ~= 0 then rivet_whole("math.ceil") end
	_218.Value = _219
	ore.Reflectance += 0.01
	return true
end

function rivet_top.final_sacrifice(ore)
	sacrifice(ore)

	do
		local _220 = Instance.new("NumberValue")
		_220.Name = "UltimateSacrifice"
		_220.Value = os.time()
		_220.Parent = ore
	end

	local ore_Cash________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _221 = math.ceil(ore_Cash________________________________________________________________________________________.Value * 50)
	if _221 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash________________________________________________________________________________________.Value = _221
	ore.Reflectance += 0.15
	return true
end

function rivet_top.final_upgrader(ore, _)
	local mark = ore:FindFirstChild("UltimateSacrifice")

	if mark == nil then
		return rivet_top.final_sacrifice(ore)
	end

	local since = mark

	if not since:IsA("NumberValue") then
		since = nil
	end

	if since == nil then
		return true
	end

	if since.Value > 0 and ore:FindFirstChild("ULTSAFTEY") == nil then
		local waited: number = os.time() - since.Value
		since.Value = -999
		local times: number = if waited >= 3600 then 1000 else if waited >= 1800 then 500 else if waited >= 600 then 250 else if waited >= 300 then 150 else if waited >= 180 then 50 else if waited >= 60 then 25 else 5
		ore.Reflectance += 0.25
		local ore_Cash_________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _222 = math.ceil(ore_Cash_________________________________________________________________________________________.Value * times)
		if _222 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash_________________________________________________________________________________________.Value = _222

		do
			local _223 = Instance.new("BoolValue")
			_223.Name = "ULTSAFTEY"
			_223.Parent = ore
		end

		return true
	end

	local ore_Cash__________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")

	if ore_Cash__________________________________________________________________________________________.Value >= 10 ^ 20 then
		return false
	end

	local _224 = math.ceil(ore_Cash__________________________________________________________________________________________.Value * 1.35)
	if _224 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash__________________________________________________________________________________________.Value = _224
	ore.Reflectance += 0.03
	return true
end

function rivet_top.ore_crane(ore, item)
	if ore:FindFirstChild("Crane") ~= nil then
		rivet_until(task.delay(0.1, rivet_thread("`after` at odd_upgraders.rivet:2088", function()
			reel(ore, item)
		end, true)), ore)

		return false
	end

	do
		local _225 = Instance.new("BoolValue")
		_225.Name = "Crane"
		_225.Parent = ore
	end

	local ore_Cash___________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _226 = math.floor(ore_Cash___________________________________________________________________________________________.Value * 3)
	if _226 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash___________________________________________________________________________________________.Value = _226
	ore.Reflectance += 0.05
	reel(ore, item)
	return true
end

function reel(ore, item)
	if ore:FindFirstChild("Rope") ~= nil then
		return
	end

	local crane = rivet_child_sure(item, "Model"):FindFirstChild("Crane")

	if crane ~= nil and not crane:IsA("BasePart") then
		crane = nil
	end

	if crane == nil then
		return
	end

	local rope
	local it_______________________________________________________________________________ = crane:FindFirstChild("Rope")

	if it_______________________________________________________________________________ ~= nil then
		rope = it_______________________________________________________________________________:Clone()
	else
		rope = nil
	end

	if rope ~= nil and not rope:IsA("RopeConstraint") then
		rope = nil
	end

	if rope == nil then
		return
	end

	local hook
	local it________________________________________________________________________________ = crane:FindFirstChild("PartAttach")

	if it________________________________________________________________________________ ~= nil then
		hook = it________________________________________________________________________________:Clone()
	else
		hook = nil
	end

	if hook ~= nil and not hook:IsA("Attachment") then
		hook = nil
	end

	if hook == nil then
		return
	end

	hook.Parent = ore
	rope.Parent = ore
	rope.Length = vector.magnitude(crane.Position - ore.Position)
	local _227 = crane:FindFirstChild("Attachment")
	if _227 ~= nil and not _227:IsA("Attachment") then _227 = nil end
	rope.Attachment0 = _227
	rope.Attachment1 = hook
	local it_________________________________________________________________________________ = TweenService:Create(rope, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {["Length"] = 1})

	if it_________________________________________________________________________________ ~= nil then
		it_________________________________________________________________________________:Play()
	end

	rivet_until(task.delay(1, rivet_thread("`after` at odd_upgraders.rivet:2118", function()
		rope:Destroy()
		hook:Destroy()
	end, true)), ore)
end

local function start_clicks(item, rest: number)
	local count = rivet_child_sure(item, "Model"):FindFirstChild("Count")

	if count ~= nil and not count:IsA("IntValue") then
		count = nil
	end

	if count == nil then
		return
	end

	local face = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if face ~= nil and not face:IsA("BasePart") then
		face = nil
	end

	if face == nil then
		return
	end

	local button = rivet_child_sure(item, "Model"):FindFirstChild("Click")

	if button ~= nil and not button:IsA("BasePart") then
		button = nil
	end

	if button == nil then
		return
	end

	local light = button:FindFirstChild("PointLight")

	if light ~= nil and not light:IsA("PointLight") then
		light = nil
	end

	local ready: boolean = true

	rivet_until(rivet_child_sure(remotes, "Click").OnServerEvent:Connect(rivet_thread("`on` at odd_upgraders.rivet:2133", function(_, target)
		local clicked = target

		if not (typeof(clicked) == "Instance" and clicked:IsA("Instance")) then
			clicked = nil
		end

		if clicked == nil then
			return
		end

		if clicked.Parent ~= rivet_child_sure(item, "Model") or not ready then
			return
		end

		ready = false
		button.BrickColor = BrickColor.new("Black")
		local light = light

		if light ~= nil then
			light.Enabled = false
		end

		count.Value += 1
		task.wait(rest)
		ready = true
		button.BrickColor = BrickColor.new("Lime green")
		local light = light

		if light ~= nil then
			light.Enabled = true
		end
	end)), item)

	burn_down(item, count, face, "New Yeller")
end

function rivet_top.start_lightning(item)
	start_clicks(item, 0.2)
end

function rivet_top.start_predicter(item)
	start_clicks(item, 0.15)
end

local function charged(item)
	local _229
	local it__________________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Count")

	if it__________________________________________________________________________________ ~= nil and not it__________________________________________________________________________________:IsA("IntValue") then
		it__________________________________________________________________________________ = nil
	end

	if it__________________________________________________________________________________ ~= nil then
		_229 = it__________________________________________________________________________________.Value
	else
		_229 = nil
	end

	local _228 = _229

	if _228 == nil then
		_228 = 0
	end

	return _228 > 0
end

local function strike(ore, item, low: number, high: number, shine: number)
	local ore_Cash____________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash____________________________________________________________________________________________.Value *= math.random(low, high)
	ore.Reflectance += shine
	local bolts = ore:FindFirstChild("Thunderbolt")

	if bolts ~= nil and not bolts:IsA("NumberValue") then
		bolts = nil
	end

	if bolts == nil then
		do
			local _230 = Instance.new("NumberValue")
			_230.Name = "Thunderbolt"
			_230.Value = 1
			_230.Parent = ore
		end

		return true
	end

	local struck = bolts or error("`bolts` is nil")
	struck.Value += 1
	local _231 = math.floor(struck.Value) + 2
	if _231 * 0 ~= 0 then rivet_whole("math.floor") end

	if math.random(1, _231) > 4 then
		local it____________________________________________________________________________________
		local it___________________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

		if it___________________________________________________________________________________ ~= nil then
			it____________________________________________________________________________________ = it___________________________________________________________________________________:FindFirstChild("Error")
		else
			it____________________________________________________________________________________ = nil
		end

		if it____________________________________________________________________________________ ~= nil and not it____________________________________________________________________________________:IsA("Sound") then
			it____________________________________________________________________________________ = nil
		end

		if it____________________________________________________________________________________ ~= nil then
			it____________________________________________________________________________________:Play()
		end

		ore:Destroy()
		return false
	end

	return true
end

function rivet_top.lightning(ore, item)
	if charged(item) then
		strike(ore, item, 2, 7, 0.05)
	end

	return true
end

function rivet_top.predicter(ore, item)
	if not charged(item) or not strike(ore, item, 3, 8, 0.08) then
		return true
	end

	if ore:FindFirstChild("Astral") ~= nil then
		return false
	end

	do
		local _232 = Instance.new("BoolValue")
		_232.Name = "Astral"
		_232.Parent = ore
	end

	rivet_until(task.delay(math.random(10, 30), rivet_thread("`after` at odd_upgraders.rivet:2222", function()
		local ore_Cash_____________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		local _233 = math.ceil(ore_Cash_____________________________________________________________________________________________.Value * 6)
		if _233 * 0 ~= 0 then rivet_whole("math.ceil") end
		ore_Cash_____________________________________________________________________________________________.Value = _233
		ore.Reflectance += 1
	end, true)), ore)

	return true
end

@native function rivet_top.heat_of(machine)
	local model = machine:FindFirstChild("Model")

	if model == nil then
		return 0
	end

	local tier = machine:FindFirstChild("Tier")

	if tier ~= nil and not tier:IsA("IntValue") then
		tier = nil
	end

	if tier == nil then
		return 0
	end

	local times: number = if model:FindFirstChild("Upgrade") ~= nil then 6 else if model:FindFirstChild("Drop") ~= nil or model:FindFirstChild("Conv") ~= nil then 2 else 1
	local each: number = if tier.Value == 30 then 0.04 else if tier.Value == 31 then 0.06 else if tier.Value == 32 then 0.1 else if tier.Value == 33 then 0.07 else if tier.Value > 5 then 0.03 else 0.005
	return each * times
end

@native function rivet_top.vulcan(ore, item)
	if CollectionService:HasTag(ore, "Vulcan") then
		return false
	end

	CollectionService:AddTag(ore, "Vulcan")
	local heat: number = 0
	local _235
	local it_____________________________________________________________________________________ = item.Parent

	if it_____________________________________________________________________________________ ~= nil then
		_235 = it_____________________________________________________________________________________:GetChildren()
	else
		_235 = nil
	end

	local _234 = _235

	if _234 == nil then
		_234 = {}
	end

	for _, machine in _234 do
		heat = heat + rivet_top.heat_of(machine)
	end

	local held: number = math.min(#ore:GetChildren() / 30, 7)
	local ore_Cash______________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _236 = math.ceil(ore_Cash______________________________________________________________________________________________.Value * (1 + math.min(heat, 50) * held))
	if _236 * 0 ~= 0 then rivet_whole("math.ceil") end
	ore_Cash______________________________________________________________________________________________.Value = _236
	ore.Reflectance += 0.1
	return true
end

local tixed: {any} = {}

function rivet_top.start_tixicator(item)
	local held = Instance.new("Folder")
	rivet_until({ Disconnect = function() held:Destroy() end }, item)
	tixed[item] = {held = held, count = 0, worth = 0}

	item.Destroying:Connect(rivet_thread("`on` at odd_upgraders.rivet:2296", function()
		tixed[item] = nil
	end, true))
end

@native function rivet_top.tixicator(ore, item)
	if ore:FindFirstChild("TIX") ~= nil then
		return false
	end

	do
		local _237 = Instance.new("BoolValue")
		_237.Name = "TIX"
		_237.Parent = ore
	end

	local tix: {any} = tixed[item]

	if tix == nil then
		return true
	end

	tix.count += 1

	for _, child in ore:GetChildren() do
		if child.Name ~= "Cash" and tix.held:FindFirstChild(child.Name) == nil then
			local copy = child:Clone()

			if copy ~= nil then
				copy.Parent = tix.held
			end
		end
	end

	tix.worth += rivet_child_sure(ore, "Cash").Value

	if tix.count < 10 then
		return true
	end

	local base = rivet_as_kids(item.Parent, rivet_kids_Tycoon)

	if base ~= nil then
		local _239
		local it______________________________________________________________________________________ = rivet_child(base, "Producing", "BoolValue")

		if it______________________________________________________________________________________ ~= nil then
			_239 = it______________________________________________________________________________________.Value
		else
			_239 = nil
		end

		local _238 = _239

		if _238 == nil then
			_238 = false
		end

		if _238 then
			rivet_top.print_tix(ore, item, base, tix)
		end
	end

	tix.held:ClearAllChildren()
	tix.count = 0
	tix.worth = 0
	return true
end

@native function rivet_top.print_tix(ore, item, base, tix: {any})
	local mold = rivet_child_sure(item, "Model"):FindFirstChild("Tix")

	if mold ~= nil and not mold:IsA("BasePart") then
		mold = nil
	end

	if mold == nil then
		return
	end

	local face = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if face ~= nil and not face:IsA("BasePart") then
		face = nil
	end

	if face == nil then
		return
	end

	local island = rivet_as_kids(workspace, rivet_kids_Island, false)

	if island == nil then
		return
	end

	local folder = rivet_child_sure(island, "DroppedParts"):FindFirstChild(base.Name)

	for _ = 1, 6 do
		local part = mold:Clone()

		if part == nil then
			continue
		end

		part.Name = "DroppedPart"
		part.Reflectance = 2

		do
			local _240 = Instance.new("BoolValue")
			_240.Name = "TIX"
			_240.Parent = part
		end

		for _, child in tix.held:GetChildren() do
			local copy = child:Clone()

			if copy ~= nil then
				copy.Parent = part
			end
		end

		part.Anchored = false
		part.Parent = folder
		local owner = ore:GetNetworkOwner()

		if owner ~= nil and not owner:IsA("Player") then
			owner = nil
		end

		if owner ~= nil then
			part:SetNetworkOwner(owner)
		else
			part:SetNetworkOwner()
		end

		do
			local _241 = Instance.new("NumberValue")
			_241.Name = "Cash"
			local _242 = math.ceil(tix.worth / 6)
			if _242 * 0 ~= 0 then rivet_whole("math.ceil") end
			_241.Value = _242
			_241.Parent = part
		end

		local nudge: vector = Vector3.new(math.random(-5, 5) / 10, math.random(-5, 5) / 10, math.random(-5, 5) / 10)
		part.CFrame = face.CFrame + nudge
		part.CollisionGroup = "DroppedOre"
	end
end

rivet_top.radiating = {{upto = 50000, times = 3.5, shine = 0.08}, {upto = 1000000, times = 3, shine = 0.07}, {upto = 2000000, times = 2.75, shine = 0.06}, {upto = 4000000, times = 2.5, shine = 0.05}, {upto = 10000000, times = 2.25, shine = 0.05}, {upto = 5000000000, times = 2, shine = 0.05}, {upto = 500000000000, times = 1.5, shine = 0.05}}

function rivet_top.radioactive(ore, _)
	if refine(ore, rivet_top.radiating) then
		radiate(ore)
		return true
	end

	rivet_until(task.delay(0.5, rivet_thread("`after` at odd_upgraders.rivet:2392", function()
		radiate(ore)
	end, true)), ore)

	return false
end

function radiate(ore)
	if ore:FindFirstChild("Radio") ~= nil then
		return
	end

	local mark = Instance.new("BoolValue")
	mark.Name = "Radio"
	mark.Parent = ore

	rivet_until(task.delay(6, rivet_thread("`after` at odd_upgraders.rivet:2407", function()
		local island = rivet_as_kids(workspace, rivet_kids_Island, false)

		if island == nil then
			return
		end

		if ore:IsDescendantOf(rivet_child_sure(island, "DroppedParts")) and mark.Parent == ore then
			do
				local _243 = Instance.new("Explosion")
				_243.DestroyJointRadiusPercent = 0
				_243.Position = ore.Position
				_243.Parent = workspace
			end

			task.wait(0.1)
			ore:Destroy()
		end
	end)), ore)
end

function rivet_top.start_dragonglass(item)
	local active = rivet_child_sure(item, "Model"):FindFirstChild("Activated")

	if active ~= nil and not active:IsA("BoolValue") then
		active = nil
	end

	if active == nil then
		return
	end

	start_charge(item)
	light_dragonglass(item, active.Value)

	active.Changed:Connect(rivet_thread("`on` at odd_upgraders.rivet:2425", function(_: boolean)
		light_dragonglass(item, active.Value)
	end, true))

	local ready: boolean = true

	rivet_until(rivet_child_sure(remotes, "RemoteDrop").OnServerEvent:Connect(rivet_thread("`on` at odd_upgraders.rivet:2431", function(who)
		local player = rivet_as_kids(who, rivet_kids_Miner, false)

		if player == nil then
			return
		end

		local _244
		local it_______________________________________________________________________________________ = rivet_child(player, "ActiveTycoon", "ObjectValue")

		if it_______________________________________________________________________________________ ~= nil then
			_244 = it_______________________________________________________________________________________.Value
		else
			_244 = nil
		end

		if _244 ~= item.Parent or not ready then
			return
		end

		ready = false
		charges[item] = (charges[item] or 0) + 1
		active.Value = true
		task.wait(0.1)
		ready = true
	end)), item)

	local _245 = rivet_thread("`every` at odd_upgraders.rivet:2445", function()
		local charge: number = charges[item] or 0

		if charge > 0 then
			charges[item] = charge - 1
		else
			active.Value = false
		end
	end, true)

	every(2, _245, rivet_life(item))
end

@native function light_dragonglass(item, lit: boolean)
	for _, child in rivet_child_sure(item, "Model"):GetChildren() do
		if child.Name == "Fire" then
			local fire = child:FindFirstChild("Fire")

			if fire ~= nil and not fire:IsA("ParticleEmitter") then
				fire = nil
			end

			if fire ~= nil then
				fire.Enabled = lit
			end
		elseif child.Name == "ChangeColor" then
			local part = child

			if not part:IsA("BasePart") then
				part = nil
			end

			if part ~= nil then
				local color: string = if lit then "Bright violet" else "Black"
				part.BrickColor = BrickColor.new(color)
			end
		end
	end

	local flames
	local it________________________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("FirePart")

	if it________________________________________________________________________________________ ~= nil then
		flames = it________________________________________________________________________________________:FindFirstChild("Flames")
	else
		flames = nil
	end

	if flames ~= nil and not flames:IsA("Fire") then
		flames = nil
	end

	if flames ~= nil then
		flames.Enabled = lit
	end
end

function rivet_top.dragonglass_blaster(ore, item)
	local active = rivet_child_sure(item, "Model"):FindFirstChild("Activated")

	if active ~= nil and not active:IsA("BoolValue") then
		active = nil
	end

	if active == nil then
		return true
	end

	if not active.Value then
		return true
	end

	local ore_Cash_______________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	ore_Cash_______________________________________________________________________________________________.Value *= 8
	ore.Reflectance += 0.15
	local chance: number = math.random(1, 10)
	local fire_part = rivet_child_sure(item, "Model"):FindFirstChild("FirePart")

	if chance >= 9 then
		local it__________________________________________________________________________________________ = if fire_part ~= nil then fire_part:FindFirstChild("Error") else nil

		if it__________________________________________________________________________________________ ~= nil and not it__________________________________________________________________________________________:IsA("Sound") then
			it__________________________________________________________________________________________ = nil
		end

		if it__________________________________________________________________________________________ ~= nil then
			it__________________________________________________________________________________________:Play()
		end

		local it____________________________________________________________________________________________ = if fire_part ~= nil then fire_part:FindFirstChild("Explode") else nil

		if it____________________________________________________________________________________________ ~= nil and not it____________________________________________________________________________________________:IsA("Sound") then
			it____________________________________________________________________________________________ = nil
		end

		if it____________________________________________________________________________________________ ~= nil then
			it____________________________________________________________________________________________:Play()
		end

		local it______________________________________________________________________________________________ = if fire_part ~= nil then fire_part:FindFirstChild("Roar") else nil

		if it______________________________________________________________________________________________ ~= nil and not it______________________________________________________________________________________________:IsA("Sound") then
			it______________________________________________________________________________________________ = nil
		end

		if it______________________________________________________________________________________________ ~= nil then
			it______________________________________________________________________________________________:Play()
		end

		local boom = Instance.new("Explosion")
		boom.Parent = workspace
		boom.Position = ore.Position
		boom.BlastPressure *= 5
		boom.BlastRadius *= 1.2

		if chance == 10 then
			rivet_until(task.delay(0, rivet_thread("`after` at odd_upgraders.rivet:2500", function()
				ore:Destroy()
			end, true)), ore)
		end

		return true
	end

	if ore:FindFirstChild("Fire") ~= nil then
		return true
	end

	local fire
	local it________________________________________________________________________________________________ = if fire_part ~= nil then fire_part:FindFirstChild("Flames") else nil

	if it________________________________________________________________________________________________ ~= nil then
		fire = it________________________________________________________________________________________________:Clone()
	else
		fire = nil
	end

	if fire ~= nil and not fire:IsA("Fire") then
		fire = nil
	end

	if fire == nil then
		return true
	end

	fire.Enabled = true
	fire.Name = "Fire"
	fire.Parent = ore

	rivet_until(task.delay(2, rivet_thread("`after` at odd_upgraders.rivet:2517", function()
		if fire.Parent == ore then
			ore:Destroy()
		end
	end, true)), ore)

	return true
end

rivet_top.rainbow = {"Really red", "Bright orange", "New Yeller", "Lime green", "Teal", "Really blue", "Royal purple"}
rivet_top.rainbow_times = {["Bright orange"] = 1.25, ["Lime green"] = 1.55, ["New Yeller"] = 1.4, ["Really blue"] = 1.85, ["Really red"] = 1.05, ["Royal purple"] = 2, ["Teal"] = 1.7}

function rivet_top.start_rainbow(item)
	local face = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if face ~= nil and not face:IsA("BasePart") then
		face = nil
	end

	if face == nil then
		return
	end

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at odd_upgraders.rivet:2551", @native function()
		while true do
			for _, color: string in rivet_top.rainbow do
				face.BrickColor = BrickColor.new(color)
				task.wait(0.3)
			end
		end
	end)), item))
end

function rivet_top.rainbow_upgrader(ore, item)
	local face = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if face ~= nil and not face:IsA("BasePart") then
		face = nil
	end

	if face == nil then
		return true
	end

	if rivet_child_sure(ore, "Cash").Value > 100000000 then
		face.BrickColor = BrickColor.new("Black")
		local it_________________________________________________________________________________________________ = face:FindFirstChild("Error")

		if it_________________________________________________________________________________________________ ~= nil and not it_________________________________________________________________________________________________:IsA("Sound") then
			it_________________________________________________________________________________________________ = nil
		end

		if it_________________________________________________________________________________________________ ~= nil then
			it_________________________________________________________________________________________________:Play()
		end

		return true
	end

	local times: number = rivet_top.rainbow_times[face.BrickColor.Name] or 1.4
	local ore_Cash________________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _246 = math.floor(ore_Cash________________________________________________________________________________________________.Value * times)
	if _246 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash________________________________________________________________________________________________.Value = _246
	ore.Reflectance += 0.05
	return true
end

function rivet_top.start_arcane(item)
	local charge = rivet_child_sure(item, "Model"):FindFirstChild("Charge")

	if charge ~= nil and not charge:IsA("IntValue") then
		charge = nil
	end

	if charge == nil then
		return
	end

	local last: number = os.time()
	local ready: boolean = true
	glow_arcane(item, charge.Value)

	charge.Changed:Connect(rivet_thread("`on` at odd_upgraders.rivet:2586", function(_: number)
		glow_arcane(item, charge.Value)
	end, true))

	rivet_until(rivet_child_sure(remotes, "Click").OnServerEvent:Connect(rivet_thread("`on` at odd_upgraders.rivet:2590", function(_, target)
		local button = target

		if not (typeof(button) == "Instance" and button:IsA("BasePart")) then
			button = nil
		end

		if button == nil then
			return
		end

		if button.Parent ~= rivet_child_sure(item, "Model") or not ready then
			return
		end

		ready = false
		local light = button:FindFirstChild("PointLight")

		if light ~= nil and not light:IsA("PointLight") then
			light = nil
		end

		button.BrickColor = BrickColor.new("Black")
		local light = light

		if light ~= nil then
			light.Enabled = false
		end

		if charge.Value < 50 then
			charge.Value += 1
		end

		last = os.time()
		task.wait(0.15)
		ready = true
		button.Color = Color3.fromRGB(91, 154, 76)
		local light = light

		if light ~= nil then
			light.Enabled = true
		end
	end)), item)

	local _247 = rivet_thread("`every` at odd_upgraders.rivet:2619", function()
		if charge.Value > 0 and os.time() - last > 30 then
			charge.Value -= 1
		end
	end, true)

	every(1, _247, rivet_life(item))
end

@native local function arcane_color(charge: number)
	local power: number = charge / 50
	return Color3.fromRGB(248 * power, 217 * power, 109 * power)
end

@native function glow_arcane(item, charge: number)
	local power: number = charge / 50

	for _, child in rivet_child_sure(item, "Model"):GetChildren() do
		if child.Name == "Upgrader" or child.Name == "ChargePart" then
			local part = child

			if not part:IsA("BasePart") then
				part = nil
			end

			if part ~= nil then
				part.Color = arcane_color(charge)
			end
		end
	end

	local light
	local it__________________________________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")

	if it__________________________________________________________________________________________________ ~= nil then
		light = it__________________________________________________________________________________________________:FindFirstChild("PointLight")
	else
		light = nil
	end

	if light ~= nil and not light:IsA("PointLight") then
		light = nil
	end

	if light ~= nil then
		light.Brightness = power * 3
	end

	local beam
	local it___________________________________________________________________________________________________ = rivet_child_sure(item, "Model"):FindFirstChild("BeamPart")

	if it___________________________________________________________________________________________________ ~= nil then
		beam = it___________________________________________________________________________________________________:FindFirstChild("Beam")
	else
		beam = nil
	end

	if beam ~= nil and not beam:IsA("Beam") then
		beam = nil
	end

	if beam ~= nil then
		beam.LightEmission = power
		beam.Enabled = charge ~= 0
	end
end

function rivet_top.arcane(ore, item)
	local charge = rivet_child_sure(item, "Model"):FindFirstChild("Charge")

	if charge ~= nil and not charge:IsA("IntValue") then
		charge = nil
	end

	if charge == nil then
		return true
	end

	if ore:FindFirstChild("ArcaneBolt") ~= nil then
		local face = rivet_child_sure(item, "Model"):FindFirstChild("Upgrade")
		flash_to(item, "Upgrade", brick("Black"), arcane_color(charge.Value), 0.1)
		local it_____________________________________________________________________________________________________ = if face ~= nil then face:FindFirstChild("Error") else nil

		if it_____________________________________________________________________________________________________ ~= nil and not it_____________________________________________________________________________________________________:IsA("Sound") then
			it_____________________________________________________________________________________________________ = nil
		end

		if it_____________________________________________________________________________________________________ ~= nil then
			it_____________________________________________________________________________________________________:Play()
		end

		return true
	end

	do
		local _248 = Instance.new("BoolValue")
		_248.Name = "ArcaneBolt"
		_248.Parent = ore
	end

	local ore_Cash_________________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
	local _249 = math.floor(ore_Cash_________________________________________________________________________________________________.Value * charge.Value)
	if _249 * 0 ~= 0 then rivet_whole("math.floor") end
	ore_Cash_________________________________________________________________________________________________.Value = _249
	ore.Reflectance += 15
	return true
end

local gambles: {any} = {["Aether Schrodinger"] = {shine = 1, lucky = 9, gift = 10 ^ 14, blast = 1.4, low = -1000, fling = 7, sparkle = 20, sparkles = Color3.new(1, 0, 0), rest = 4.2, back = "Teal", glow = "Hot pink", burning = 1}, ["Final Eclipse Gate"] = {shine = 0.6, lucky = 7.5, gift = 10 ^ 16, blast = 1.3, low = 1, fling = 5, sparkle = 20, sparkles = Color3.new(0, 1, 0), rest = 4, glow = "Hot pink", back = "Really blue", burning = 1}, ["Flaming Schrodinger"] = {shine = 0.4, lucky = 4.2, gift = 10 ^ 11, blast = 0.7, low = -100, fling = 2.2, sparkle = 7, sparkles = Color3.new(1, 0, 0), rest = 2.7, glow = "Hot pink", back = "Really blue", burning = 1}, ["Frozen Eclipse"] = {shine = 0.6, lucky = 7, gift = 10 ^ 15, blast = 1.5, low = -1000, fling = 3.5, sparkle = 13, sparkles = Color3.new(1, 1, 1), rest = 3, back = "Lily white", burning = 1.35, glow = "Hot pink"}, ["Gate of Eclipse"] = {shine = 0.5, lucky = 6.4, gift = 10 ^ 15, blast = 1.5, low = -1000, fling = 3.2, sparkle = 11, sparkles = Color3.new(1, 1, 1), rest = 2.8, glow = "Hot pink", back = "Really blue", burning = 1}, ["Schrodinger Evaluator"] = {shine = 0.3, lucky = 3.2, gift = 10 ^ 9, blast = 0.6, low = 1, fling = 2.2, sparkle = 6, glow = "New Yeller", rest = 2.1, sparkles = nil, back = "Really blue", burning = 1}, ["Super Schrodinger"] = {shine = 0.4, lucky = 7, gift = 10 ^ 13, blast = 1.2, low = -100, fling = 4.5, sparkle = 20, sparkles = Color3.new(1, 1, 1), rest = 4, glow = "Hot pink", back = "Really blue", burning = 1}}

@native local function flash_special(item, color: string, back: string)
	for _, child in rivet_child_sure(item, "Model"):GetChildren() do
		if child.Name == "Special" then
			local part = child

			if not part:IsA("BasePart") then
				part = nil
			end

			if part ~= nil then
				part.BrickColor = BrickColor.new(color)

				rivet_until(task.delay(0.2, rivet_thread("`after` at odd_upgraders.rivet:2779", function()
					part.BrickColor = BrickColor.new(back)
				end, true)), item)
			end
		end
	end
end

local function roll(ore, item, gamble: {any})
	ore.Reflectance += gamble.shine
	local burning: number = if ore:FindFirstChild("Fire") ~= nil then gamble.burning else 1
	local roll_: number = math.random(1, 20)

	if roll_ == 1 then
		local ore_Cash__________________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash__________________________________________________________________________________________________.Value = ore_Cash__________________________________________________________________________________________________.Value * gamble.lucky * burning
	elseif roll_ == 2 then
		local ore_Cash___________________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash___________________________________________________________________________________________________.Value += gamble.gift * burning
	elseif roll_ == 3 then
		local boom = Instance.new("Explosion")
		boom.Position = ore.Position
		boom.Parent = workspace
		boom.BlastRadius *= gamble.blast
		flash_special(item, "Really red", gamble.back)
		return 0.2
	elseif roll_ == 4 then
		rivet_child_sure(ore, "Cash").Value = gamble.low
	elseif roll_ == 5 then
		ore.AssemblyLinearVelocity = Vector3.new(math.random(-300, 300), math.random(-300, 300), math.random(-300, 300))
		local ore_Cash____________________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash____________________________________________________________________________________________________.Value = ore_Cash____________________________________________________________________________________________________.Value * gamble.fling * burning
	elseif roll_ == 6 then
		local ore_Cash_____________________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash_____________________________________________________________________________________________________.Value = ore_Cash_____________________________________________________________________________________________________.Value * gamble.sparkle * burning
		local sparkles = Instance.new("Sparkles")
		sparkles.Parent = ore
		local color: Color3? = gamble.sparkles

		if color ~= nil then
			sparkles.SparkleColor = color
		end

		flash_special(item, gamble.glow, gamble.back)
		return 0.2
	elseif roll_ < 12 then
		ore:Destroy()
	else
		local ore_Cash______________________________________________________________________________________________________ = rivet_child_sure(ore, "Cash")
		ore_Cash______________________________________________________________________________________________________.Value = ore_Cash______________________________________________________________________________________________________.Value * gamble.rest * burning
	end

	return 0
end

local function schrodinger(ore, item)
	local gamble: {any}? = gambles[item.Name]

	if gamble ~= nil then
		roll(ore, item, gamble)
	end

	return true
end

function rivet_top.aether(ore, item)
	local gamble: {any} = gambles[item.Name]

	if gamble == nil then
		return true
	end

	local block = rivet_child_sure(item, "Model"):FindFirstChild("Block")

	if block ~= nil and not block:IsA("BasePart") then
		block = nil
	end

	if block == nil then
		return true
	end

	do
		local _250 = Instance.new("BoolValue")
		_250.Name = "Aether"
		_250.Parent = ore
	end

	block.BrickColor = BrickColor.new("Black")
	block.Transparency = 0
	block.CanCollide = true
	local shown: number = roll(ore, item, gamble)

	rivet_until(task.delay(1 + shown, rivet_thread("`after` at odd_upgraders.rivet:2846", function()
		block.BrickColor = BrickColor.new("Bright bluish green")
		block.Transparency = 0.75
		block.CanCollide = false
	end, true)), item)

	return true
end

local upgraders: {any} = {["100M Upgrader"] = {takes = {"Once", "100M"}, times = 2, shine = 0.05, back = brick("Gold"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Advanced Ore Atomizer"] = {takes = {"Below", 10 ^ 21}, times = 1.4, shine = 0.05, back = brick("Deep orange"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Advanced Ore Scanner"] = {takes = {"Once", "Scanned"}, times = 3, round = 2, shine = 0.05, flash = 0.15, back = brick("Really red"), part = "Scan", start = sweep, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, ["then"] = nil, does = nil}, ["Aether Schrodinger"] = {does = rivet_top.aether, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Alien Relic"] = {takes = {"Once", "Alien"}, times = 4, shine = -0.05, back = brick("Lilac"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ancient Coliseum"] = {back = brick("White"), does = rivet_top.ancient_coliseum, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ancient Temple"] = {back = brick("White"), does = rivet_top.ancient_temple, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Angel's Blessing"] = {back = Color3.fromRGB(255, 219, 252), does = rivet_top.angels_blessing, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Arcane Lightning"] = {does = rivet_top.arcane, start = rivet_top.start_arcane, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Astral Predicter"] = {takes = {"Once", "Astral"}, round = 2, shine = 0.05, back = brick("Ghost grey"), ["then"] = rivet_top.astral_predicter, times = 1, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", does = nil, start = nil}, ["Astral Setter"] = {takes = {"Once", "Astral"}, round = 2, shine = 0.05, back = brick("White"), ["then"] = rivet_top.astral_setter, times = 1, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", does = nil, start = nil}, ["Azure Refiner"] = {back = brick("Bright blue"), does = rivet_top.azure, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Azure Spore"] = {back = brick("Teal"), does = rivet_top.azure_spore, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Big Bad Blaster"] = {does = rivet_top.big_bad_blaster, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Big Bertha"] = {takes = {"Once", "Bertha"}, times = 12, shine = 0.1, back = brick("Eggplant"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Birthday Upgrader"] = {back = brick("Hot pink"), does = birthday, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Burst Refiner"] = {back = brick("Bright red"), face = "Upgrade", part = "Charge", does = rivet_top.burst, start = start_charge, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, quiet = false, ["then"] = nil}, ["Caramel Birthday Cake"] = {does = caramel_cake, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Catalyzed Star"] = {back = brick("Bright red"), does = rivet_top.catalyzed_star, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Chemical Refiner"] = {flash = 0.15, back = brick("Lime green"), does = rivet_top.chemical, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Clockwork"] = {takes = {"Once", "Clockwork"}, times = 5, shine = 0.05, back = brick("New Yeller"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Clover Refiner"] = {takes = {"Once", "Clovered"}, times = 1.8, shine = 0.04, back = brick("Shamrock"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Clover Shrine"] = {takes = {"Once", "CloverShrine"}, times = 3, back = brick("Artichoke"), round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Cursed Ore Purifier"] = {plus = 40000, round = 2, shine = 0.09, takes = Takes_Any, times = 1, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Deadly Spore"] = {does = rivet_top.deadly_spore, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Diamond Egg"] = {back = brick("White"), does = rivet_top.diamond_egg, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Digital Ore Cleaner "] = {tiers = {{upto = 100000000, times = 2, shine = 0.07}, {upto = 1000000000, times = 1.3, shine = 0.05}, {upto = 500000000000, times = 1.1, shine = 0.02}, {upto = 10000000000000, times = 1.04, shine = 0.01}}, back = brick("Lime green"), takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Dragon Blaster"] = {does = rivet_top.dragon_blaster, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Dragonglass Blaster"] = {does = rivet_top.dragonglass_blaster, start = rivet_top.start_dragonglass, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Drone Upgrader"] = {takes = {"Once", "Drone"}, times = 2, plus = 10000, shine = 0.04, back = brick("Neon orange"), round = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Dystopian Refiner"] = {back = brick("Lily white"), does = rivet_top.dystopian, start = start_charge, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Eggcelent Upgrader"] = {back = brick("Pastel violet"), does = rivet_top.eggcelent, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Endpoint Refiner"] = {back = brick("Medium blue"), does = rivet_top.endpoint, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Executive Pillars"] = {flash = 0.2, back = brick("Really red"), does = rivet_top.executive, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Festive Spirit"] = {takes = {"Once", "Festive"}, times = 2, flash = 0.2, back = brick("White"), round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Final Eclipse Gate"] = {does = schrodinger, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Fine-Point Upgrader"] = {plus = 10, round = 2, shine = 0.05, takes = Takes_Any, times = 1, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Flaming Ore Scanner"] = {takes = {"Once", "Scanned"}, times = 5, round = 2, shine = 0.05, flash = 0.15, back = brick("Deep orange"), part = "Scan", ["then"] = rivet_top.scorch, start = sweep, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, does = nil}, ["Flaming Schrodinger"] = {does = schrodinger, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Freon Bombarder"] = {does = freon_bombarder, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Freon Sprayer"] = {does = freon_sprayer, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Freon Supressor"] = {back = brick("Toothpaste"), does = rivet_top.freon_supressor, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Freon-Blast Upgrader"] = {back = brick("Toothpaste"), does = rivet_top.freon_blast, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Frozen Eclipse"] = {does = schrodinger, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Gate of Eclipse"] = {does = schrodinger, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ghost of Christmas Past"] = {flash = 0.15, back = brick("Bright violet"), does = rivet_top.christmas_past, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Gingerbread House"] = {back = brick("Forest green"), does = rivet_top.gingerbread, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Golden Clover Blaster"] = {takes = {"Once", "GoldClover"}, times = 4, shine = 0.08, back = brick("Hot pink"), ["then"] = rivet_top.golden_flame, round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", does = nil, start = nil}, ["Great Pumpkin"] = {back = brick("Hot pink"), does = rivet_top.great_pumpkin, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Heat Condenser"] = {back = brick("Bright blue"), does = rivet_top.heat_condenser, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Hopeless Bog"] = {takes = {"Once", "Bogg"}, times = 2, shine = 0.03, back = brick("Hot pink"), ["then"] = sink, round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", does = nil, start = nil}, ["Hydra Blaster"] = {does = rivet_top.hydra_blaster, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Industrial Ore Welder"] = {does = rivet_top.welder, start = rivet_top.start_welder, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Ion FIeld"] = {back = brick("Neon orange"), does = ion_field, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Jagged Enhancer"] = {takes = {"Dull", 0.14}, times = 3.5, round = 1, shine = 0.07, back = brick("Dark blue"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Large Ore Upgrader"] = {flash = 0.15, back = brick("New Yeller"), does = rivet_top.large_ore, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Leprechaun's Rune"] = {does = leprechaun, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Lightningbolt Predicter"] = {back = brick("Bright yellow"), does = rivet_top.predicter, start = rivet_top.start_predicter, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Lightningbolt Refiner"] = {does = rivet_top.lightning, start = rivet_top.start_lightning, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Loop-de-Loop"] = {back = brick("Persimmon"), does = rivet_top.loop_de_loop, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Lunar Refiner"] = {flash = 0.2, back = brick("Royal purple"), does = rivet_top.lunar, start = rivet_top.start_lunar, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Molten Forge"] = {back = brick("Hot pink"), does = rivet_top.molten_forge, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Molten Upgrader"] = {takes = {"Between", 10 ^ 12, 50 * 10 ^ 18}, times = 1.8, shine = 0.05, back = brick("Deep orange"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Morning Star"] = {back = brick("Deep orange"), does = rivet_top.morning_star, start = start_stamp, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Neutron Star"] = {back = brick("Pastel light blue"), does = rivet_top.neutron_star, start = start_stamp, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Nova Star"] = {back = brick("Alder"), does = rivet_top.nova_star, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Orbitable Upgrader"] = {takes = {"Upto", "Orby", 4}, times = 1.4, round = 2, shine = 0.05, back = brick("Really red"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Cannon"] = {part = "Cannon", does = rivet_top.ore_cannon, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, ["then"] = nil, start = nil}, ["Ore Collider"] = {part = "Cannon", does = rivet_top.collider, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, ["then"] = nil, start = nil}, ["Ore Crane"] = {back = brick("Steel blue"), does = rivet_top.ore_crane, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Hoister"] = {takes = {"Once", "Hoist"}, times = 2.5, shine = 0.07, back = brick("Royal purple"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Illuminator"] = {does = rivet_top.illuminator, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Indoctrinator"] = {does = rivet_top.indoctrinator, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Magnifier"] = {back = brick("Really blue"), does = magnifier, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Negator"] = {takes = {"Once", "Negated"}, times = 1.3, shine = -0.08, back = brick("Royal purple"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Purifier Machine"] = {does = purifier, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Recliner"] = {takes = {"Upto", "Recliner", 4}, times = 1.5, round = 2, shine = 0.06, back = brick("Bright blueish green"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Roaster"] = {back = brick("Deep orange"), does = rivet_top.ore_roaster, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Scanner"] = {takes = {"Once", "Scanned"}, times = 2.5, round = 2, shine = 0.05, flash = 0.15, back = brick("Really red"), part = "Scan", start = sweep, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, ["then"] = nil, does = nil}, ["Ore Steamer"] = {does = steamer, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Thermocrusher"] = {takes = {"Below", 10 ^ 25}, times = 1.3, shine = 0.05, back = brick("Deep orange"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Tixicator"] = {back = brick("Gold"), does = rivet_top.tixicator, start = rivet_top.start_tixicator, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Ore Tracker"] = {does = rivet_top.ore_tracker, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Ore Transistor"] = {takes = {"Between", 10 ^ 24, 10 ^ 30}, times = 1.45, shine = 0.05, flash = 0.15, back = brick("White"), round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Transponder"] = {takes = {"Below", 10 ^ 33}, times = 2, shine = 0.05, flash = 0.15, back = brick("Lime green"), round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Winder"] = {takes = {"Upto", "Winder", 4}, times = 3, round = 2, shine = 0.1, back = brick("Bright green"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Ore Zapper"] = {takes = {"Upto", "Zappy", 4}, times = 1.25, round = 2, shine = 0.05, back = brick("New Yeller"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Overhang Upgrader"] = {takes = {"Once", "Overhang"}, times = 4, plus = 10000, shine = 0.1, back = brick("Bright orange"), round = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Overlord Device"] = {takes = {"Once", "Overlord"}, times = 10, shine = 1, back = brick("Deep orange"), face = "FakeUpgrade", round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Permafrost Refiner"] = {takes = {"Once", "PermaFrost"}, times = 3, shine = 0.07, flash = 0.2, back = brick("Pastel blue"), ["then"] = rivet_top.freeze, round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", does = nil, start = nil}, ["Pinapple Refiner"] = {takes = {"Once", "Pineapple"}, times = 2, shine = 0.05, flash = 0.2, back = brick("New Yeller"), round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Pirate Cove"] = {back = brick("Beige"), does = rivet_top.pirate_cove, start = rivet_top.start_pirate, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Pizza Blaster"] = {takes = {"Once", "PizzaBlast"}, times = 4, shine = 0.05, back = brick("Bright orange"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Pizza Parlor"] = {back = brick("Bright red"), does = rivet_top.pizza_parlor, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Plasma Iron Polisher"] = {does = plasma_polisher, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Portable Flamethrower"] = {does = flamethrower, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Portable Macrowave"] = {back = brick("Sea green"), does = macrowave, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Portable Ore Advancer"] = {takes = {"Upto", "Porty", 31}, times = 1.05, round = 2, shine = 0.03, back = brick("Royal purple"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Portable Ore Enhancer"] = {takes = {"Upto", "Porty", 31}, times = 1.08, round = 2, shine = 0.04, back = brick("Baby blue"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Portable Ore Stopper"] = {back = brick("Pastel green"), does = ore_stopper, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Precision Refiner"] = {back = brick("Deep orange"), does = rivet_top.precision, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Premium Tracker"] = {does = rivet_top.premium_tracker, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Professional Upgrader"] = {takes = {"Upto", "Professional", 4}, times = 1.3, round = 2, shine = 0.05, flash = 0.2, back = brick("Really red"), plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Pumpkin Hero"] = {takes = {"Once", "PumpkinHero"}, times = 2, plus = 1000, shine = 0.04, back = brick("Reddish brown"), round = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Pumpkin Patch"] = {takes = {"Once", "PumpkinPatch"}, times = 2, shine = 0.04, back = brick("Bright orange"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Quantum Clockwork"] = {takes = {"Once", "OverClocked"}, times = 4.5, round = 1, shine = 0.06, back = brick("New Yeller"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Quantum Ore Cleaner "] = {takes = {"Once", "OverClocked"}, times = 4, shine = 0.05, back = brick("Hot pink"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Quantum Ore Polisher"] = {takes = {"Once", "OverClocked"}, times = 7, shine = 0.09, back = brick("Hot pink"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Radioactive Refiner"] = {flash = 0.5, back = brick("Lavender"), does = rivet_top.radioactive, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Rainbow Refiner"] = {takes = {"Once", "Cloveredd"}, times = 4, shine = 0.07, back = brick("Shamrock"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Rainbow Upgrader"] = {does = rivet_top.rainbow_upgrader, start = rivet_top.start_rainbow, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Raised Wide Upgrader"] = {does = rivet_top.raised_wide, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Robotic Enhancer"] = {takes = {"Below", 300000000}, times = 4, shine = 0.08, back = brick("Really red"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Rush Upgrader"] = {back = brick("Lily white"), does = rivet_top.rush, start = rivet_top.start_rush, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Santa's Deluxe Sleigh"] = {flash = 0.2, back = brick("Daisy orange"), does = rivet_top.deluxe_sleigh, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Santa's Sleigh"] = {takes = {"Once", "SantaS"}, times = 2, shine = 0.05, flash = 0.2, back = brick("Steel blue"), round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Satellite Beam"] = {back = brick("Lily white"), does = rivet_top.satellite_beam, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Saturated Catalyst"] = {takes = {"Once", "Catalyst"}, times = 7, shine = 0.05, back = brick("Really red"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Schrodinger Evaluator"] = {does = schrodinger, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Scorching Heat"] = {back = brick("Light orange"), does = rivet_top.scorching, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Serpentine Upgrader"] = {takes = {"Below", 10000000000000}, times = 1.4, shine = 0.05, back = brick("Olivine"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Snowglobe Refiner"] = {back = brick("Toothpaste"), does = snowglobe, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Solar Large Upgrader"] = {takes = {"Below", 50000}, times = 1.35, shine = 0.05, flash = 0.15, back = brick("New Yeller"), round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Spectral Upgrader"] = {back = brick("Medium blue"), does = rivet_top.spectral, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Spooktastic Refiner"] = {takes = {"Below", 5000000}, times = 1.75, shine = 0.04, flash = 0.15, back = brick("Bright orange"), round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Statue of Knowledge"] = {takes = {"Once", "Knowledgee"}, times = 2.5, round = 1, shine = 0.07, back = brick("Bright yellow"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Strawberry Cake"] = {flash = 0.15, back = brick("Pink"), does = rivet_top.strawberry_cake, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Super Schrodinger"] = {does = schrodinger, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Suspended Lava Refiner"] = {takes = {"Below", 10 ^ 27}, times = 1.15, shine = 0.05, flash = 0.15, dark = brick("New Yeller"), back = brick("Really red"), round = 0, plus = 0, tiers = {}, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Suspended Refiner"] = {takes = {"Below", 10 ^ 18}, times = 1.7, shine = 0.05, flash = 0.15, back = brick("Lime green"), round = 0, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Tesla Refuter"] = {flash = 0.2, dark = brick("Really red"), back = brick("Bright yellow"), quiet = true, does = rivet_top.tesla_refute, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, face = nil, part = "Upgrade", ["then"] = nil, start = nil}, ["Tesla Resetter"] = {flash = 0.2, dark = brick("Really red"), back = brick("Bright yellow"), quiet = true, does = tesla_reset, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, face = nil, part = "Upgrade", ["then"] = nil, start = nil}, ["The Beehive"] = {back = brick("Neon orange"), does = beehive, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["The Catalyst"] = {takes = {"Once", "Catalyst"}, times = 4, shine = 0.05, back = brick("Really red"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["The Final Upgrader"] = {flash = 0.2, dark = brick("Really red"), back = brick("Lily white"), does = rivet_top.final_upgrader, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["The Grand Prism"] = {takes = {"Once", "Prism"}, times = 100, shine = 1, back = brick("Hot pink"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["The Ultimate Sacrifice"] = {flash = 0.2, dark = brick("Really red"), back = brick("Lily white"), does = rivet_top.ultimate_sacrifice, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Transylvanian Refiner"] = {takes = {"Once", "RedTrans"}, times = 2.5, back = brick("Really red"), part = "UpgradeRed", round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, ["then"] = nil, does = nil, start = nil}, ["Tropical Breeze"] = {takes = {"Once", "TropicBreeze"}, times = 6, shine = 0.3, back = brick("Moss"), face = "FakeUpgrade", round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["True Overlord Device"] = {takes = {"Once", "Overlord"}, times = 100, shine = 1, back = brick("Eggplant"), round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Twitch Scanner"] = {flash = 0.15, back = brick("Royal purple"), part = "Scan", does = rivet_top.twitch_scan, start = sweep, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, quiet = false, ["then"] = nil}, ["Twitch-Powered Upgrader"] = {takes = {"Once", "Twitch"}, times = 1.6, round = 2, shine = 0.05, flash = 0.2, back = brick("Royal purple"), quiet = true, plus = 0, tiers = {}, dark = BrickColor.new("Black").Color, face = nil, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Utopian Refiner"] = {takes = {"Once", "Utopian"}, times = 20, round = 1, shine = 0.07, back = brick("Lily white"), plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Vampire Spore"] = {back = brick("Dark red"), does = rivet_top.vampire_spore, start = start_charge, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil}, ["Vesterian Upgrader"] = {back = Color3.fromRGB(253, 234, 141), does = rivet_top.vesterian, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Virtual Enhancer"] = {back = brick("Pastel blue-green"), does = rivet_top.virtual_enhancer, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Vulcan's Grasp"] = {back = brick("Neon orange"), does = rivet_top.vulcan, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Way-Up-High Upgrader"] = {tiers = {{upto = 4000000, times = 1.8, shine = 0.07}, {upto = 10000000, times = 1.4, shine = 0.05}, {upto = 500000000, times = 1.2, shine = 0.03}, {upto = 1000000000, times = 1.05, shine = 0.01}}, back = brick("Institutional white"), takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, does = nil, start = nil}, ["Wild Spore"] = {does = rivet_top.wild_spore, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, back = BrickColor.new("Medium stone grey").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}, ["Winterheart"] = {back = brick("Pearl"), does = rivet_top.winterheart, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, part = "Upgrade", ["then"] = nil, start = nil}}
local also: {any} = {["Quantum Clockwork"] = {takes = {"Once", "Clockwork"}, times = 5.5, shine = 0.06, back = brick("New Yeller"), face = "Upgrade", part = "Upgrade2", round = 0, plus = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, quiet = false, ["then"] = nil, does = nil, start = nil}, ["Neutron Star"] = {back = brick("Pastel light blue"), part = "Upgrade2", does = rivet_top.neutron_far_side, takes = Takes_Any, times = 1, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, ["then"] = nil, start = nil}, ["Transylvanian Refiner"] = {takes = {"Once", "YellowTrans"}, times = 2.5, back = brick("Deep orange"), part = "UpgradeYellow", ["then"] = rivet_top.yellow_trans, round = 0, plus = 0, shine = 0, tiers = {}, flash = 0.1, dark = BrickColor.new("Black").Color, face = nil, quiet = false, does = nil, start = nil}}

function rivet_top.start_upgrader(item)
	local up: {any} = upgraders[item.Name]

	if up == nil then
		return false
	end

	local start = up.start

	if start ~= nil then
		start(item)
	end

	hear(item, up)
	local second: {any}? = also[item.Name]

	if second ~= nil then
		hear(item, second)
	end

	return true
end

function hear(item, up: {any})
	local part = rivet_child_sure(item, "Model"):FindFirstChild(up.part)

	if part ~= nil and not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return
	end

	part.Touched:Connect(rivet_thread("`on` at upgraders.rivet:945", function(hit)
		rivet_top.touch(item, up.part, hit)
	end))
end

function rivet_top.touch(item, part: string, hit)
	local first: {any} = upgraders[item.Name]

	if first == nil then
		return
	end

	local up: {any}

	if first.part == part then
		up = first
	else
		local _251 = also[item.Name]

		if _251 == nil then
			return
		end

		up = _251
	end

	local ore = rivet_as_kids(hit, rivet_kids_Ore, false)

	if ore == nil then
		return
	end

	if not upgrade(up, ore, item) then
		refuse(item, up)
	end
end

task.spawn(rivet_thread("`spawn` at main.rivet:5", @native function()
	local island = rivet_wait_kids(workspace, nil, rivet_kids_Island, "main.rivet:6")

	if island == nil then
		return
	end

	for _, tycoon in rivet_child_sure(island, "Tycoons"):GetChildren() do
		tycoon.ChildAdded:Connect(rivet_thread("`on` at main.rivet:9", function(child)
			local item = rivet_as_kids(child, rivet_kids_Item)

			if item == nil then
				return
			end

			if not start_mine(item) then
				rivet_top.start_upgrader(item)
			end
		end, true))
	end
end))

return {
	["world"] = {
		owner_of = owner_of,
		purse_of = purse_of,
	},
	["ore"] = {
		new_ore = new_ore,
	},
	["mine"] = {
		brick = brick,
		drop_at = drop_at,
		drop = drop,
		Worth = {
			roll = Worth_roll,
		},
	},
	["odd_mines"] = {
		grow_later = grow_later,
		twin_at_drop2 = twin_at_drop2,
		heavy = heavy,
		red_or_green = red_or_green,
		from_orbit = from_orbit,
		spinner = spinner,
		thrown = thrown,
		shot_burning = shot_burning,
		by_clovers = by_clovers,
		by_crystals = by_crystals,
		for_the_poor = for_the_poor,
		by_twitch = by_twitch,
		radiant = radiant,
		wub_ore = wub_ore,
		wub = wub,
		present = present,
		scorpium = scorpium,
		superunobtainium = superunobtainium,
		onyx = onyx,
		at_each_drop = at_each_drop,
		hades_fang = hades_fang,
		autumn_breeze = autumn_breeze,
		boomite = boomite,
		symmetrium = symmetrium,
		symmetryte = symmetryte,
		spook_demon = spook_demon,
		spook_lord = spook_lord,
		dragonglass = dragonglass,
		octagnium = octagnium,
	},
	["mines"] = {
		start_mine = start_mine,
	},
	["money"] = {
		short = short,
		money = money,
	},
	["upgrader"] = {
		tier_of = tier_of,
		upgrade = upgrade,
		refuse = refuse,
		Rounding = {
			Down = 0,
			Up = 1,
			Off = 2,
		},
	},
	["odd_upgraders"] = {
		ion_field = ion_field,
		snowglobe = snowglobe,
		ore_stopper = ore_stopper,
		macrowave = macrowave,
		steamer = steamer,
		plasma_polisher = plasma_polisher,
		purifier = purifier,
		flamethrower = flamethrower,
		freon_sprayer = freon_sprayer,
		freon_bombarder = freon_bombarder,
		leprechaun = leprechaun,
		beehive = beehive,
		sink = sink,
		birthday = birthday,
		caramel_cake = caramel_cake,
		tesla_reset = tesla_reset,
		magnifier = magnifier,
		gingerbread = rivet_top.gingerbread,
		deluxe_sleigh = rivet_top.deluxe_sleigh,
		strawberry_cake = rivet_top.strawberry_cake,
		astral_setter = rivet_top.astral_setter,
		astral_predicter = rivet_top.astral_predicter,
		freeze = rivet_top.freeze,
		azure = rivet_top.azure,
		angels_blessing = rivet_top.angels_blessing,
		nova_star = rivet_top.nova_star,
		eggcelent = rivet_top.eggcelent,
		vesterian = rivet_top.vesterian,
		wild_spore = rivet_top.wild_spore,
		executive = rivet_top.executive,
		collider = rivet_top.collider,
		satellite_beam = rivet_top.satellite_beam,
		indoctrinator = rivet_top.indoctrinator,
		illuminator = rivet_top.illuminator,
		ore_tracker = rivet_top.ore_tracker,
		premium_tracker = rivet_top.premium_tracker,
		chemical = rivet_top.chemical,
		dragon_blaster = rivet_top.dragon_blaster,
		big_bad_blaster = rivet_top.big_bad_blaster,
		golden_flame = rivet_top.golden_flame,
		start_charge = start_charge,
		start_rush = rivet_top.start_rush,
		rush = rivet_top.rush,
		tesla_refute = rivet_top.tesla_refute,
		ore_cannon = rivet_top.ore_cannon,
		hydra_blaster = rivet_top.hydra_blaster,
		vampire_spore = rivet_top.vampire_spore,
		deadly_spore = rivet_top.deadly_spore,
		christmas_past = rivet_top.christmas_past,
		sweep = sweep,
		twitch_scan = rivet_top.twitch_scan,
		ancient_temple = rivet_top.ancient_temple,
		ancient_coliseum = rivet_top.ancient_coliseum,
		spectral = rivet_top.spectral,
		large_ore = rivet_top.large_ore,
		pizza_parlor = rivet_top.pizza_parlor,
		great_pumpkin = rivet_top.great_pumpkin,
		virtual_enhancer = rivet_top.virtual_enhancer,
		loop_de_loop = rivet_top.loop_de_loop,
		precision = rivet_top.precision,
		freon_supressor = rivet_top.freon_supressor,
		freon_blast = rivet_top.freon_blast,
		heat_condenser = rivet_top.heat_condenser,
		winterheart = rivet_top.winterheart,
		ore_roaster = rivet_top.ore_roaster,
		scorch = rivet_top.scorch,
		burst = rivet_top.burst,
		azure_spore = rivet_top.azure_spore,
		endpoint = rivet_top.endpoint,
		raised_wide = rivet_top.raised_wide,
		scorching = rivet_top.scorching,
		dystopian = rivet_top.dystopian,
		diamond_egg = rivet_top.diamond_egg,
		yellow_trans = rivet_top.yellow_trans,
		molten_forge = rivet_top.molten_forge,
		start_welder = rivet_top.start_welder,
		welder = rivet_top.welder,
		pirate_cove = rivet_top.pirate_cove,
		start_pirate = rivet_top.start_pirate,
		start_lunar = rivet_top.start_lunar,
		lunar = rivet_top.lunar,
		catalyzed_star = rivet_top.catalyzed_star,
		start_stamp = start_stamp,
		morning_star = rivet_top.morning_star,
		neutron_star = rivet_top.neutron_star,
		neutron_far_side = rivet_top.neutron_far_side,
		ultimate_sacrifice = rivet_top.ultimate_sacrifice,
		final_upgrader = rivet_top.final_upgrader,
		ore_crane = rivet_top.ore_crane,
		start_lightning = rivet_top.start_lightning,
		start_predicter = rivet_top.start_predicter,
		lightning = rivet_top.lightning,
		predicter = rivet_top.predicter,
		vulcan = rivet_top.vulcan,
		start_tixicator = rivet_top.start_tixicator,
		tixicator = rivet_top.tixicator,
		radioactive = rivet_top.radioactive,
		start_dragonglass = rivet_top.start_dragonglass,
		dragonglass_blaster = rivet_top.dragonglass_blaster,
		start_rainbow = rivet_top.start_rainbow,
		rainbow_upgrader = rivet_top.rainbow_upgrader,
		start_arcane = rivet_top.start_arcane,
		arcane = rivet_top.arcane,
		schrodinger = schrodinger,
		aether = rivet_top.aether,
	},
	["upgraders"] = {
		start_upgrader = rivet_top.start_upgrader,
		touch = rivet_top.touch,
	},
}
