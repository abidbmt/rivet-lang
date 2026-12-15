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
	local map, files, shift = "1 0 2227 2056 2240 0 2326 2085 2337 0 2339 7 2340 8 2341 9 2344 12 2345 13 2346 14 2348 16 2349 17 2350 18 2351 19 2356 39 2357 40 2358 41 2359 42 2361 45 2362 46 2364 48 2365 49 2368 52 2370 54 2371 55 2375 60 2376 61 2377 62 2380 65 2381 66 2383 68 2384 69 2385 70 2386 71 2391 77 2392 78 2395 79 2396 80 2399 83 2417 85 2418 86 2422 87 2423 88 2428 95 2429 96 2430 97 2433 100 2434 101 2436 103 2437 104 2438 105 2440 107 2444 111 2445 112 2448 115 2449 116 2450 117 2452 119 2457 125 2458 126 2459 127 2462 130 2463 131 2464 132 2466 134 2467 135 2471 153 2473 155 2474 174 2475 175 2476 174 2478 223 2479 224 2480 225 2481 226 2482 227 2483 228 2484 229 2486 233 2487 234 2488 235 2491 238 2497 240 2500 241 2503 244 2504 245 2505 246 2507 248 2508 249 2511 252 2513 253 2514 254 2515 256 2516 254 2518 267 2519 268 2520 269 2521 271 2522 272 2523 273 2524 274 2525 275 2526 276 2527 277 2528 278 2529 279 2530 280 2531 282 2532 280 2534 303 2535 304 2536 305 2537 307 2538 308 2539 309 2540 310 2541 311 2542 312 2543 313 2544 314 2545 315 2546 316 2547 317 2548 318 2549 320 2551 338 2552 339 2555 342 2556 344 2558 350 2559 351 2562 354 2563 355 2564 356 2565 358 2566 356 2568 366 2569 367 2570 368 2572 370 2573 371 2579 372 2580 373 2582 375 2585 376 2586 377 2587 378 2588 380 2591 381 2593 383 2594 384 2598 388 2599 389 2600 390 2603 393 2604 394 2607 397 2608 398 2609 399 2610 400 2611 399 2613 404 2614 405 2615 406 2617 408 2618 409 2619 410 2621 412 2622 413 2623 414 2624 415 2625 416 2627 418 2628 419 2633 421 2634 422 2636 423 2639 424 2641 426 2642 427 2643 428 2644 429 2647 422 2651 435 2652 436 2653 437 2656 440 2659 441 2662 442 2665 443 2670 448 2673 449 2674 450 2675 451 2679 455 2680 456 2683 457 2689 465 2690 466 2693 469 2695 471 2696 472 2699 473 2700 474 2703 476 2704 477 2707 480 2708 481 2711 484 2712 485 2717 490 2720 495 2721 496 2722 497 2725 500 2727 502 2728 503 2729 504 2732 507 2738 508 2755 510 2756 511 2759 514 2760 515 2766 516 2767 517 2771 521 2772 549 2773 550 2774 552 2777 553 2779 555 2781 557 2782 558 2783 559 2788 564 2789 565 2792 568 2793 569 2794 570 2796 572 2797 573 2802 591 2803 592 2804 591 2806 595 2807 596 2808 595 2810 599 2811 600 2812 599 2814 603 2815 604 2816 603 2818 607 2819 608 2820 607 2822 611 2823 612 2824 611 2826 616 2827 617 2828 618 2829 619 2830 618 2832 637 2833 643 2834 644 2835 643 2836 645 2837 643 2838 646 2839 643 2840 637 2843 652 2844 653 2845 652 2846 654 2847 652 2848 655 2849 652 2850 637 2853 661 2854 662 2855 661 2856 663 2857 661 2858 664 2859 661 2860 637 2863 669 2864 670 2865 669 2866 671 2867 669 2868 672 2869 669 2870 637 2872 689 2873 747 2874 689 2877 752 2879 753 2880 754 2881 755 2882 754 2884 689 2885 759 2889 763 2890 764 2891 763 2893 820 2894 821 2895 820 2897 875 2898 876 2899 875 2901 933 2902 943 2903 944 2904 943 2906 933 2907 948 2908 949 2909 948 2911 933 2912 954 2916 933 2917 959 2918 933 2921 964 2922 965 2925 966 2926 967 2927 966 2929 933 2930 973 2931 974 2932 973 2934 933 2935 978 2936 979 2937 978 2939 933 2940 984 2941 985 2942 987 2945 988 2946 989 2949 992 2950 989 2952 933 2953 997 2954 933 2956 1001 2957 1002 2958 1001 2960 1010 2961 1011 2962 1010 2964 1015 2965 1016 2966 1017 2968 1019 2969 1020 2970 1021 2974 1025 2975 1021 2977 1119 2978 1120 2979 1119 2981 1124 2982 1125 2983 1126 2986 1129 2987 1130 2989 1132 2990 1133 2991 1134 2994 1137 2997 1141 2998 1142 2999 1144 3003 1145 3007 1150 3008 1151 3009 1152 3010 1154 3013 1155 3015 1157 3019 1162 3020 1163 3021 1164 3025 1165 3026 1166 3027 1167 3028 1169 3029 1170 3030 1169 3032 1174 3033 1175 3034 1174 3036 1179 3037 1180 3038 1179 3040 1184 3041 1185 3042 1184 3044 1188 3045 1189 3046 1188 3048 1192 3049 1193 3050 1194 3051 1195 3052 1196 3053 1197 3054 1198 3056 1200 3058 1201 3060 1202 3061 1203 3063 1205 3064 1206 3065 1207 3066 1208 3067 1209 3068 1210 3069 1211 3070 1212 3071 1213 3072 1214 3073 1217 3075 1218 3076 1220 3077 1221 3078 1222 3079 1223 3080 1224 3081 1225 3082 1227 3084 1229 3085 1230 3086 1231 3087 1232 3089 1233 3090 1234 3093 1238 3094 1239 3095 1240 3099 1242 3100 1243 3102 1245 3104 1247 3105 1248 3109 1252 3110 1253 3111 1254 3112 1257 3113 1258 3114 1259 3115 1260 3118 1261 3119 1262 3120 1263 3121 1265 3122 1268 3123 1269 3124 1271 3126 1277 3127 1278 3128 1279 3129 1280 3130 1281 3132 1283 3134 1284 3137 1286 3138 1287 3140 1289 3141 1290 3143 1292 3146 1295 3149 1297 3150 1298 3154 1304 3155 1305 3156 1306 3157 1307 3158 1308 3160 1310 3161 1311 3162 1312 3165 1315 3166 1316 3167 1317 3168 1318 3170 1321 3171 1322 3172 1323 3174 1324 3180 1325 3184 1327 3185 1328 3188 1331 3189 1332 3190 1333 3193 1336 3194 1337 3195 1338 3197 1339 3198 1340 3200 1342 3201 1343 3204 1346 3205 1347 3206 1348 3207 1349 3208 1350 3209 1351 3210 1352 3211 1353 3212 1354 3213 1355 3214 1357 3215 1361 3216 1362 3219 1365 3220 1366 3224 1373 3225 1374 3226 1373 3228 1379 3229 1380 3230 1381 3233 1384 3234 1385 3236 1387 3237 1388 3238 1390 3242 1391 3243 1392 3247 1396 3248 1397 3249 1399 3252 1400 3257 1404 3258 1405 3259 1406 3260 1407 3261 1408 3262 1409 3263 1410 3264 1411 3265 1412 3266 1413 3267 1414 3268 1415 3269 1417 3270 1418 3271 1419 3272 1420 3273 1421 3274 1422 3275 1423 3276 1424 3278 1456 3279 1457 3280 1458 3281 1457 3282 1459 3283 1457 3284 1460 3285 1457 3286 1456 3288 1464 3289 1465 3291 1467 3292 1468 3293 1467 3294 1485 3295 1467 3296 1500 3297 1467 3298 1465 3300 1517 3301 1518 3302 1519 3303 1518 3304 1520 3305 1518 3306 1521 3307 1518 3308 1517 3310 1525 3311 1526 3312 1525 3314 1531 3315 1532 3316 1533 3317 1534 3318 1536 3320 1537 3321 1538 3322 1539 3323 1540 3324 1541 3325 1542 3326 1543 3327 1544 3328 1545 3329 1546 3330 1548 3334 1549 3343 1537 3344 1552 3346 1554 3348 1555 3349 1557 3350 1558 3351 1559 3352 1560 3353 1561 3354 1562 3355 1563 3356 1564 3357 1565 3358 1566 3359 1567 3360 1557 3362 1570 3371 1573 3372 1574 3373 1575 3374 1576 3375 1577 3376 1578 3377 1579 3378 1580 3379 1573 3381 1583 3388 1585 3395 1586 3397 1587 3398 1588 3399 1589 3400 1590 3401 1591 3402 1592 3403 1593 3404 1586 3408 1585 3409 1536 3410 1598 3411 1536 3413 1603 3414 1604 3418 1608 3419 1609 3420 1611 3421 1612 3422 1613 3423 1614 3424 1615 3425 1616 3426 1617 3427 1618 3428 1619 3429 1620 3430 1621 3432 1623 3433 1624 3442 1611 3444 1627 3445 1628 3449 1634 3450 1635 3451 1636 3452 1637 3454 1639 3455 1640 3461 1641 3462 1640 3465 1637 3467 1673 3468 1674 3469 1675 3470 1674 3471 1676 3472 1674 3473 1677 3474 1674 3475 1673 3477 1682 3478 1683 3479 1684 3480 1685 3482 1687 3483 1688 3484 1689 3487 1692 3490 1693 3491 1694 3497 1697 3498 1694 3500 1702 3501 1703 3502 1704 3503 1705 3504 1704 3506 1709 3507 1710 3508 1711 3509 1710 3511 1765 3512 1766 3513 1765 3515 1770 3516 1771 3517 1772 3519 1773 3521 1774 3523 1776 3524 1777 3527 1780 3530 1781 3533 1782 3534 1783 3535 1784 3536 1785 3537 1786 3540 1789 3541 1790 3544 1793 3546 1794 3547 1793 3549 1819 3550 1820 3552 1821 3553 1822 3554 1824 3558 1826 3559 1827 3564 1831 3565 1832 3566 1833 3569 1836 3570 1837 3571 1838 3576 1842 3577 1843 3579 1845 3584 1849 3585 1850 3587 1852 3588 1853 3593 1859 3594 1853 3596 1874 3597 1875 3598 1876 3600 1877 3601 1878 3602 1879 3603 1881 3604 1882 3605 1883 3606 1884 3608 1886 3609 1887 3611 1889 3614 1892 3615 1893 3618 1896 3619 1893 3621 1908 3622 1909 3623 1908 3625 1923 3626 1924 3627 1925 3628 1924 3629 1926 3630 1924 3631 1927 3632 1924 3633 1928 3634 1924 3635 1929 3636 1924 3637 1923 3639 1983 3640 1984 3641 1983 3643 2056 3644 2072 3647 2056 3659 2057 3671 2062 3683 2070 3696 2094 3697 2095 3698 2094 3700 2112 3703 2115 3704 2116 3705 2117 3706 2119 3708 2125 3709 2119 3711 2129 3712 2130 3713 2131 3716 2130 3718 2135 3719 2136 3720 2137 3721 2139 3722 2137 3724 2146 3726 2148 3727 2149 3733 2153 3734 2154 3738 2187 3742 2190 3743 2191 3744 2190 3746 2194 3747 2195 3748 2196 3750 2198 3751 2199 3752 2200 3756 2204 3757 2205 3761 2209 3762 2205 3764 2213 3765 2214 3768 2215 3769 2216 3773 2221 3806 2223 3812 2224 3818 2225 3819 2226 3825 2228 3826 2229 3829 2232 3830 2233 3831 2234 3834 2237 3835 2238 3836 2240 3838 2242 3839 2243 3840 2244 3843 2247 3844 2248 3850 2249 3851 2250 3852 2251 3853 2252 3854 2255 3855 2256 3856 2257 3858 2259 3859 2260 3860 2261 3861 2262 3864 2263 3865 2264 3872 2271 3875 2222 3878 2275 3879 2277 3885 2278 3891 2280 3892 2281 3894 2283 3898 2276 3910 2289 3932 2291 3938 2292 3944 2293 3950 2294 3951 2296 3952 2297 3955 2298 3957 2299 3959 2300 3960 2302 3963 2303 3964 2302 3965 2304 3966 2302 3967 2305 3968 2302 3969 2306 3970 2302 3972 2309 3974 2311 3975 2312 3979 2290 3982 2317 3983 2318 3984 2319 3987 2320 3988 2321 3989 2322 3990 2323 3991 2325 3994 2326 3997 2329 3998 2326 4000 2333 4001 2334 4002 2335 4004 2336 4007 2339 4008 2340 4014 2341 4016 2343 4017 2344 4020 2347 4022 2348 4023 2349 4025 2350 4028 2351 4030 2353 4033 2354 4034 2355 4035 2356 4036 1711 4037 2356 4038 2357 4041 2358 4043 2359 4045 2360 4050 2366 4051 2367 4052 2368 4053 2369 4055 2371 4056 2372 4062 2373 4068 2374 4074 2376 4075 2377 4078 2380 4079 2381 4081 2383 4082 2384 4083 2385 4086 2388 4092 2391 4093 2392 4096 2394 4100 2398 4104 2400 4107 2401 4117 2410 4118 2411 4119 2412 4120 2413 4125 2420 4126 2422 4127 2420 4129 2421 4146 2425 4147 2426 4153 2427 4159 2428 4161 2430 4162 2431 4165 2434 4166 2431 4168 2437 4169 2439 4175 2440 4191 2441 4193 2442 4195 2443 4196 2442 4198 2438 4222 2446 4244 2448 4250 2450 4251 2451 4254 2454 4255 2455 4256 2456 4259 2459 4262 2460 4264 2461 4267 2447 4270 2466 4271 2467 4277 2468 4283 2469 4289 2470 4290 2471 4291 2472 4295 2474 4296 2475 4297 2476 4298 2477 4299 2478 4303 2625 4304 2631 4305 2632 4306 2631 4307 2633 4308 2631 4309 2634 4310 2631 4311 2625 4313 2684 4314 2685 4317 2684 4319 2689 4320 2690 4322 2692 4323 2693 4326 2696 4327 2697 4328 2696 4330 2700 4331 2701 4332 2702 4333 2703 4334 2704 4335 2705 4337 2706 4338 2707 4339 2708 4340 2709 4341 2710 4342 2712 4343 2710 4345 2723 4346 2724 4347 2725 4348 2726 4349 2727 4350 2728 4352 2730 4358 2757 4359 2758 4360 2757 4362 2910 4363 2911 4366 2912 4369 2915 4370 2916 4371 2915 4373 2919 4374 2920 4376 2922 4377 2923 4378 2924 4382 2929 4383 2930 4384 2931 4385 2932 4386 2931 4388 2936 4389 2937 4390 2938 4391 2939 4392 2940 4393 2941 4394 2940 4396 2944 4397 2945 4398 2944 4400 2948 4401 2949 4403 2950 4406 2954 4407 2955 4408 2956 4409 2957 4410 2958 4413 2962 4414 2963 4415 2964 4416 2965 4419 2969 4420 2970 4421 2971 4422 2972 4424 2974 4425 2975 4426 2976 4429 2979 4430 2980 4432 2982 4433 2983 4437 2987 4438 2983 4440 2991 4441 2992 4442 2993 4443 2994 4444 2995 4445 2994 4447 3046 4448 3047 4449 3048 4450 3049 4452 3051 4453 3052 4454 3053 4455 3054 4458 3057 4459 3054 4461 3162 4462 3163 4463 3164 4464 3165 4465 3166 4466 3167 4467 3168 4468 3167 4470 3235 4471 3236 4474 3237 4476 3239 4477 3240 4478 3241 4479 3242 4482 3245 4483 3246 4484 3245 4486 3249 4487 3250 4490 3251 4493 3253 4494 3254 4497 3256 4498 3257 4500 3258 4501 3259 4503 3260 4508 3261 4509 3262 4510 3263 4511 3264 4512 3265 4513 3266 4514 3267 4515 3268 4516 3257 4518 3271 4522 3274 4527 3279 4528 3280 4530 3282 4532 3283 4533 3284 4534 3285 4535 3286 4536 3287 4537 3288 4538 3289 4539 3290 4540 3282 4543 3296 4544 3297 4545 3298 4547 3300 4549 3301 4550 3302 4551 3303 4552 3304 4553 3305 4554 3306 4555 3307 4556 3300 4558 3310 4559 3311 4563 3316 4564 3317 4567 3318 4569 3319 4570 3320 4571 3321 4572 3324 4573 3325 4575 3327 4576 3328 4577 3329 4578 3332 4579 3333 4581 3335 4583 3336 4584 3337 4585 3338 4586 3339 4587 3340 4588 3341 4589 3342 4590 3343 4591 3335 4594 3347 4595 3348 4596 3349 4597 3350 4601 3354 4602 3355 4604 3356 4605 3357 4606 3358 4607 3359 4608 3360 4609 3361 4610 3362 4611 3355 4613 3365 4615 3366 4616 3367 4617 3368 4618 3369 4619 3370 4620 3371 4621 3372 4622 3373 4623 3365 4626 3378 4627 3379 4629 3380 4630 3381 4631 3382 4632 3383 4633 3384 4634 3385 4635 3386 4636 3387 4637 3388 4638 3389 4639 3379 4642 3393 4643 3394 4646 3395 4647 3396 4648 3397 4649 3398 4650 3399 4653 3400 4655 3402 4656 3403 4657 3404 4660 3407 4661 3408 4663 3410 4664 3411 4665 3412 4668 3415 4669 3416 4670 3417 4672 3419 4673 3420 4674 3421 4677 3424 4678 3425 4681 3428 4682 3429 4683 3430 4684 3431 4685 3432 4686 3433 4687 3434 4688 3435 4689 3436 4691 3438 4692 3439 4698 3440 4700 3441 4701 3442 4702 3443 4703 3444 4704 3445 4705 3446 4706 3447 4707 3440 4711 3439 4714 3428 4715 3452 4718 3455 4721 3457 4722 3458 4723 3459 4725 3460 4726 3461 4728 3462 4733 3463 4734 3464 4735 3465 4736 3466 4737 3467 4738 3468 4739 3469 4740 3459 4743 3473 4748 3477 4749 3478 4752 3479 4753 3480 4754 3481 4755 3482 4756 3484 4757 3485 4759 3487 4760 3488 4763 3491 4765 3493 4767 3494 4768 3495 4769 3496 4770 3497 4771 3498 4772 3499 4773 3500 4774 3493 4776 3503 4777 3504 4778 3505 4779 3506 4780 3507 4781 3508 4782 3509 4783 3510 4785 3512 4786 3513 4792 3514 4794 3515 4795 3516 4796 3517 4797 3518 4798 3519 4799 3520 4800 3521 4801 3514 4805 3513 4808 3503 4810 3526 4812 3527 4813 3528 4814 3529 4815 3530 4816 3531 4817 3532 4818 3533 4819 3526 4821 3536 4823 3537 4824 3538 4825 3539 4826 3540 4827 3541 4828 3542 4829 3543 4830 3544 4831 3536 4834 3548 4835 3549 4837 3551 4839 3552 4840 3553 4841 3554 4842 3555 4843 3556 4844 3557 4845 3558 4846 3559 4847 3551 4849 3562 4850 3563 4851 3564 4852 3565 4853 3566 4854 3567 4855 3568 4856 3569 4858 3571 4859 3572 4868 3562 4871 3576 4872 3577 4873 3576 4875 3586 4876 3587 4877 3588 4878 3589 4881 3590 4884 3593 4887 3590 4889 3598 4890 3599 4891 3600 4894 3599 4896 3604 4897 3605 4898 3604 4900 3616 4901 3617 4902 3616 4904 3633 4905 3634 4906 3635 4908 3636 4910 3637 4914 3641 4915 3642 4916 3643 4919 3644 4920 3643 4922 3647 4923 3649 4929 3651 4930 3652 4931 3653 4934 3656 4936 3657 4939 3648 4951 3660 4952 3661 4958 3662 4964 3664 4965 3665 4968 3668 4969 3669 4973 3672 4974 3673 4976 3674 4979 3677 4980 3678 4981 3679 4983 3680 4987 3682 4988 3683 4992 3686 4995 3689 4996 3690 5000 3693 5001 3694 5002 3696 5003 3697 5004 3698 5005 3699 5006 3700 5007 3701 5008 3702 5009 3703 5010 3704 5012 3706 5013 3707 5018 3708 5020 3709 5021 3710 5022 3711 5023 3712 5024 3713 5025 3714 5026 3715 5027 3708 5031 3707 5034 3696 5036 3720 5040 3726 5042 3727 5043 3728 5044 3729 5045 3730 5046 3731 5047 3732 5048 3733 5049 3734 5050 3735 5051 3736 5052 3726 5055 3740 5056 3741 5063 3826 5064 3827 5066 3829 5067 3830 5070 3833 5071 3834 5074 3837 5075 3838 5078 3841 5079 3842 5082 3845 5083 3846 5086 3849 5087 3850 5090 3853 5091 3854 5094 3857 5096 3859 5097 3860 5098 3859 5099 3861 5100 3859 5101 3862 5102 3859 5103 3863 5104 3859 5105 3864 5106 3859 5107 3865 5108 3859 5109 3866 5110 3859 5111 3867 5112 3859 5113 3868 5114 3859 5115 3869 5116 3859 5117 3870 5118 3859 5119 3871 5120 3859 5121 3872 5122 3859 5123 3873 5124 3859 5125 3874 5126 3859 5127 3875 5128 3859 5129 3876 5130 3859 5131 3877 5132 3859 5133 3878 5134 3859 5135 3879 5136 3859 5137 3880 5138 3859 5139 3881 5140 3859 5141 3882 5142 3859 5143 3883 5144 3859 5145 3884 5146 3859 5147 3885 5148 3859 5149 3886 5150 3859 5151 3887 5152 3859 5153 3888 5154 3859 5155 3889 5156 3859 5157 3890 5158 3859 5159 3891 5160 3859 5161 3892 5162 3859 5163 3893 5164 3859 5165 3894 5166 3859 5167 3895 5168 3859 5169 3896 5170 3859 5171 3897 5172 3859 5173 3898 5174 3859 5175 3899 5176 3859 5177 3900 5178 3859 5179 3901 5180 3859 5181 3902 5182 3859 5183 3903 5184 3859 5185 3904 5186 3859 5187 3905 5188 3859 5189 3857 5191 3910 5192 3911 5194 3913 5195 3915 5196 3913 5197 3922 5198 3913 5199 3937 5200 3913 5201 3944 5202 3913 5203 3953 5204 3913 5205 3962 5206 3913 5207 3969 5208 3913 5209 3976 5210 3913 5211 3985 5212 3913 5213 3994 5214 3913 5215 4003 5216 3913 5217 4012 5218 3913 5219 4023 5220 3913 5221 4032 5222 3913 5223 4041 5224 3913 5225 4052 5226 3913 5227 4059 5228 3913 5229 4070 5230 3913 5231 4078 5232 3913 5233 3911 5235 4083 5236 4084 5238 4086 5239 4088 5240 4086 5241 4097 5242 4086 5243 4110 5244 4086 5245 4121 5246 4086 5247 4128 5248 4086 5249 4137 5250 4086 5251 4150 5252 4086 5253 4157 5254 4086 5255 4164 5256 4086 5257 4171 5258 4086 5259 4178 5260 4086 5261 4184 5262 4086 5263 4084 5265 4189 5266 4190 5267 4191 5268 4190 5269 4192 5270 4190 5271 4189 5273 4197 5274 4198 5275 4199 5276 4198 5277 4200 5278 4198 5279 4201 5280 4198 5281 4202 5282 4198 5283 4197 5285 4208 5286 4209 5287 4210 5288 4209 5289 4211 5290 4209 5291 4212 5292 4209 5293 4208 5295 4217 5296 4218 5297 4219 5298 4218 5299 4220 5300 4218 5301 4221 5302 4218 5303 4222 5304 4218 5305 4223 5306 4218 5307 4224 5308 4218 5309 4225 5310 4218 5311 4226 5312 4218 5313 4227 5314 4218 5315 4228 5316 4218 5317 4229 5318 4218 5319 4230 5320 4218 5321 4231 5322 4218 5323 4232 5324 4218 5325 4233 5326 4218 5327 4234 5328 4218 5329 4235 5330 4218 5331 4236 5332 4218 5333 4237 5334 4218 5335 4238 5336 4218 5337 4239 5338 4218 5339 4240 5340 4218 5341 4241 5342 4218 5343 4242 5344 4218 5345 4243 5346 4218 5347 4244 5348 4218 5349 4245 5350 4218 5351 4246 5352 4218 5353 4247 5354 4218 5355 4248 5356 4218 5357 4249 5358 4218 5359 4250 5360 4218 5361 4251 5362 4218 5363 4252 5364 4218 5365 4253 5366 4218 5367 4254 5368 4218 5369 4217 5371 4259 5372 4260 5373 4261 5374 4260 5375 4262 5376 4260 5377 4263 5378 4260 5379 4264 5380 4260 5381 4265 5382 4260 5383 4259 5385 4270 5386 4271 5387 4272 5388 4271 5389 4273 5390 4271 5391 4274 5392 4271 5393 4275 5394 4271 5395 4276 5396 4271 5397 4277 5398 4271 5399 4278 5400 4271 5401 4279 5402 4271 5403 4280 5404 4271 5405 4281 5406 4271 5407 4282 5408 4271 5409 4283 5410 4271 5411 4284 5412 4271 5413 4285 5414 4271 5415 4286 5416 4271 5417 4287 5418 4271 5419 4288 5420 4271 5421 4289 5422 4271 5423 4290 5424 4271 5425 4291 5426 4271 5427 4292 5428 4271 5429 4293 5430 4271 5431 4294 5432 4271 5433 4295 5434 4271 5435 4296 5436 4271 5437 4297 5438 4271 5439 4298 5440 4271 5441 4299 5442 4271 5443 4300 5444 4271 5445 4301 5446 4271 5447 4302 5448 4271 5449 4303 5450 4271 5451 4304 5452 4271 5453 4305 5454 4271 5455 4306 5456 4271 5457 4307 5458 4271 5459 4308 5460 4271 5461 4309 5462 4271 5463 4270 5465 4316 5466 4317 5467 4318 5468 4317 5469 4319 5470 4317 5471 4320 5472 4317 5473 4322 5476 4323 5477 4322 5478 4324 5479 4322 5480 4325 5481 4322 5482 4326 5483 4322 5485 4329 5486 4322 5487 4331 5488 4322 5489 4333 5492 4334 5493 4333 5494 4335 5495 4333 5497 4338 5498 4333 5499 4341 5502 4342 5503 4341 5504 4343 5505 4341 5506 4344 5507 4341 5508 4345 5509 4341 5510 4346 5511 4341 5513 4349 5514 4341 5515 4351 5516 4341 5517 4353 5520 4354 5521 4353 5522 4355 5523 4353 5525 4358 5526 4353 5527 4360 5528 4353 5529 4361 5530 4353 5531 4362 5532 4353 5533 4363 5534 4353 5535 4364 5536 4353 5537 4366 5540 4367 5541 4366 5542 4368 5543 4366 5545 4371 5546 4366 5547 4373 5548 4366 5549 4375 5552 4376 5553 4375 5554 4377 5555 4375 5557 4380 5558 4375 5559 4382 5560 4375 5561 4383 5562 4375 5563 4316 5565 4390 5566 4391 5567 4392 5568 4391 5569 4393 5570 4391 5571 4394 5572 4391 5573 4395 5574 4391 5575 4396 5576 4391 5577 4397 5578 4391 5579 4398 5580 4391 5581 4399 5582 4391 5583 4400 5584 4391 5585 4401 5586 4391 5587 4402 5588 4391 5589 4390 5591 4408 5592 4409 5593 4410 5595 4412 5596 4413 5599 4416 5600 4417 5601 4418 5603 4420 5604 4421 5605 4422 5606 4423 5609 4426 5610 4423 5612 4432 5613 4433 5614 4434 5617 4437 5618 4438 5620 4439 5621 4440 5622 4441 5623 4440 5625 4447 5626 4448 5627 4449 5630 4452 5633 4453 5634 4454 5636 4456 5637 4457 5640 4460 5641 4461 5642 4462 5643 4463 5645 4465 5646 4466 5649 4469 5650 4470 5651 4469 5653 4477 5654 4478 5655 4479 5658 4482 5659 4479 5661 4488 5662 4489 5663 4488 5665 4495 5666 4496 5667 4497 5669 4498 5670 4497 5672 4503 5673 4504 5676 4505 5679 4508 5680 4509 5683 4512 5684 4513 5687 4516 5688 4513 5690 4521 5691 4522 5692 4521 5694 5028 5695 5029 5696 5030 5697 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/parts.rivet", 177, "units.rivet", 577, "airframes.rivet", 633, "airports.rivet", 929, "flight.rivet", 1051, "look.rivet", 1403, "craft.rivet", 1424, "rivet/note.rivet", 1643, "jobs.rivet", 1657, "watch.rivet", 1735, "pilot.rivet", 2050, "weather.rivet", 2102, "flights.rivet", 2173, "cockpit.rivet", 2583, "envelope.rivet", 2902, "map.rivet", 3225, "rivet/time.rivet", 3574, "rings.rivet", 3606, "rivet/language.rivet", 3758, "rivet/text.rivet", 4385, "screen.rivet", 4528, "main.rivet", 5023}, debug.info(1, "l") - 17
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
	false,
	rivet_set(), -- Logbook.flown
	false,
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
		local _2 = players_in
		local _3 = 0

		for _4 = 1, #_2 do
			local p = _2[_4]

			if p ~= player then
				_3 += 1
				_2[_3] = p
			end
		end

		for _4 = #_2, _3 + 1, -1 do
			_2[_4] = nil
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

hear_players()

function rivet_top.Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

local part_hearers: {any} = {}
rivet_top.parts_beat = nil
local parts_clock: number = 0
local roots_last: {any} = {}
rivet_top.roots_spare = {}
local stays_ending: {any} = {}
local stays_coming: {any} = {}

@native function rivet_top.body_box(player)
	if player.Presence ~= Enum.PlayerPresence.Connected then
		return nil
	end

	local body, _5, _6 = rivet_is_Character(player.Character, false)

	if body == nil then
		return nil
	end

	local body_Humanoid = _5

	if body_Humanoid.Health <= 0 then
		return nil
	end

	local root = _6
	local size: vector = root.Size
	local legs: number = body_Humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local size_Y: number = size.Y
	local down: number = size_Y / 2 + legs + 0.5
	local up: number = size_Y / 2 + 1.5
	local half: vector = Vector3.new(size.X / 2, (up + down) / 2, size.Z / 2)
	return {player = player, at = root.CFrame * CFrame.new(0, (up - down) / 2, 0), half = half, reach = vector.magnitude(half), root = root, moved = nil}
end

@native function rivet_top.boxes_overlap(a: CFrame, ha: vector, b: CFrame, hb: vector)
	local a0: vector, a1: vector, a2: vector = a.RightVector, a.UpVector, a.LookVector
	local b0: vector, b1: vector, b2: vector = b.RightVector, b.UpVector, b.LookVector
	local r00: number, r01: number, r02: number = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10: number, r11: number, r12: number = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20: number, r21: number, r22: number = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00: number, q01: number, q02: number = math.abs(r00) + 1e-5, math.abs(r01) + 1e-5, math.abs(r02) + 1e-5
	local q10: number, q11: number, q12: number = math.abs(r10) + 1e-5, math.abs(r11) + 1e-5, math.abs(r12) + 1e-5
	local q20: number, q21: number, q22: number = math.abs(r20) + 1e-5, math.abs(r21) + 1e-5, math.abs(r22) + 1e-5
	local d: vector = b.Position - a.Position
	local t0: number, t1: number, t2: number = vector.dot(d, a0), vector.dot(d, a1), vector.dot(d, a2)
	local x0: number, x1: number, x2: number = ha.X, ha.Y, ha.Z
	local y0: number, y1: number, y2: number = hb.X, hb.Y, hb.Z
	return not (math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 or math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 or math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 or math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 or math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 or math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 or math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 or math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 or math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 or math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 or math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 or math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 or math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 or math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 or math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20)
end

@native function rivet_top.box_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector)
	local a0: vector, a1: vector, a2: vector = a.RightVector, a.UpVector, a.LookVector
	local b0: vector, b1: vector, b2: vector = b.RightVector, b.UpVector, b.LookVector
	local r00: number, r01: number, r02: number = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10: number, r11: number, r12: number = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20: number, r21: number, r22: number = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00: number, q01: number, q02: number = math.abs(r00) + 1e-5, math.abs(r01) + 1e-5, math.abs(r02) + 1e-5
	local q10: number, q11: number, q12: number = math.abs(r10) + 1e-5, math.abs(r11) + 1e-5, math.abs(r12) + 1e-5
	local q20: number, q21: number, q22: number = math.abs(r20) + 1e-5, math.abs(r21) + 1e-5, math.abs(r22) + 1e-5
	local c: vector = b.Position - d / 2 - a.Position
	local t0: number, t1: number, t2: number = vector.dot(c, a0), vector.dot(c, a1), vector.dot(c, a2)
	local u0: number, u1: number, u2: number = vector.dot(d, a0) / 2, vector.dot(d, a1) / 2, vector.dot(d, a2) / 2
	local v0: number, v1: number, v2: number = vector.dot(d, b0) / 2, vector.dot(d, b1) / 2, vector.dot(d, b2) / 2
	local x0: number, x1: number, x2: number = ha.X, ha.Y, ha.Z
	local y0: number, y1: number, y2: number = hb.X, hb.Y, hb.Z
	local by_faces: boolean = math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 + math.abs(u0) or math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 + math.abs(u1) or math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 + math.abs(u2) or math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 + math.abs(v0) or math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 + math.abs(v1) or math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 + math.abs(v2) or math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 + math.abs(u2 * r10 - u1 * r20) or math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 + math.abs(u2 * r11 - u1 * r21) or math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 + math.abs(u2 * r12 - u1 * r22) or math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 + math.abs(u0 * r20 - u2 * r00) or math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 + math.abs(u0 * r21 - u2 * r01) or math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 + math.abs(u0 * r22 - u2 * r02) or math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 + math.abs(u1 * r00 - u0 * r10) or math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 + math.abs(u1 * r01 - u0 * r11) or math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 + math.abs(u1 * r02 - u0 * r12)

	if by_faces then
		return false
	end

	local n: number = (math.abs(u0) + math.abs(u1) + math.abs(u2)) * 1e-5
	local by_way: boolean = math.abs(u1 * t2 - u2 * t1) > x1 * math.abs(u2) + x2 * math.abs(u1) + y0 * math.abs(u1 * r20 - u2 * r10) + y1 * math.abs(u1 * r21 - u2 * r11) + y2 * math.abs(u1 * r22 - u2 * r12) + n or math.abs(u2 * t0 - u0 * t2) > x0 * math.abs(u2) + x2 * math.abs(u0) + y0 * math.abs(u2 * r00 - u0 * r20) + y1 * math.abs(u2 * r01 - u0 * r21) + y2 * math.abs(u2 * r02 - u0 * r22) + n or math.abs(u0 * t1 - u1 * t0) > x0 * math.abs(u1) + x1 * math.abs(u0) + y0 * math.abs(u0 * r10 - u1 * r00) + y1 * math.abs(u0 * r11 - u1 * r01) + y2 * math.abs(u0 * r12 - u1 * r02) + n

	if by_way then
		return false
	end

	local w00: number, w10: number, w20: number = v1 * r02 - v2 * r01, v1 * r12 - v2 * r11, v1 * r22 - v2 * r21
	local w01: number, w11: number, w21: number = v2 * r00 - v0 * r02, v2 * r10 - v0 * r12, v2 * r20 - v0 * r22
	local w02: number, w12: number, w22: number = v0 * r01 - v1 * r00, v0 * r11 - v1 * r10, v0 * r21 - v1 * r20
	return not (math.abs(t0 * w00 + t1 * w10 + t2 * w20) > x0 * math.abs(w00) + x1 * math.abs(w10) + x2 * math.abs(w20) + y1 * math.abs(v2) + y2 * math.abs(v1) + n or math.abs(t0 * w01 + t1 * w11 + t2 * w21) > x0 * math.abs(w01) + x1 * math.abs(w11) + x2 * math.abs(w21) + y0 * math.abs(v2) + y2 * math.abs(v0) + n or math.abs(t0 * w02 + t1 * w12 + t2 * w22) > x0 * math.abs(w02) + x1 * math.abs(w12) + x2 * math.abs(w22) + y0 * math.abs(v1) + y1 * math.abs(v0) + n)
end

@native function rivet_top.body_boxes()
	local seen: {any} = rivet_top.roots_spare
	local bodies: {any} = {}

	for _, player in Players:GetPlayers() do
		local b: {any} = rivet_top.body_box(player)

		if b == nil then
			continue
		end

		local here: vector = b.at.Position
		local b_root = b.root
		local was: {any} = roots_last[b_root] or {at = here, since = parts_clock, speed = 0}
		local was_at: vector = was.at

		if here ~= was_at then
			local d: vector = here - was_at
			local far: number = vector.magnitude(d)
			local speed: number = 0
			local b_half: vector = b.half

			if far > math.min(b_half.X, b_half.Y, b_half.Z) then
				speed = vector.magnitude(b_root.AssemblyLinearVelocity)

				if far <= math.max(speed, was.speed) * (parts_clock - was.since) * 1.5 then
					b.moved = d
				end
			end

			was.at = here
			was.since = parts_clock
			was.speed = speed
		end

		seen[b_root] = was
		table.insert(bodies, b)
	end

	rivet_top.roots_spare = roots_last
	roots_last = seen
	table.clear(rivet_top.roots_spare)
	return bodies
end

@native function rivet_top.parts_frame(dt: number)
	parts_clock += dt
	local bodies: {any} = rivet_top.body_boxes()

	for part, heard: {any} in part_hearers do
		local now: {any} = {}
		local crossed: {any}? = nil

		if part:IsDescendantOf(workspace) then
			local at: CFrame = part.CFrame
			local half: vector = part.Size / 2
			local middle: vector = at.Position
			local reach: number = vector.magnitude(half)

			for _, b: {any} in bodies do
				local b_at_: CFrame = b.at
				local b_at_Position: vector = b_at_.Position
				local b_reach: number = b.reach
				local near: boolean = vector.magnitude(middle - b_at_Position) <= b_reach + reach

				if near and rivet_top.boxes_overlap(at, half, b_at_, b.half) then
					now[b.player] = true
				else
					local d: vector? = b.moved

					if d ~= nil then
						local swept: boolean = vector.magnitude(middle - b_at_Position + d / 2) <= b_reach + reach + vector.magnitude(d) / 2

						if swept and rivet_top.box_sweeps(at, half, b_at_, b.half, d) then
							local more: {any} = crossed or {}
							more[b.player] = true
							crossed = more
						end
					end
				end
			end
		end

		for _, h: {any} in heard do
			if not h.live then
				continue
			end

			local passed_: {any}? = crossed

			if passed_ ~= nil then
				local h_inside: {any} = h.inside

				for _, b: {any} in bodies do
					local b_player = b.player

					if passed_[b_player] ~= nil and h_inside[b_player] == nil then
						table.insert(stays_coming, {h = h, part = part, player = b_player, through = true})
					end
				end
			end

			local h_inside_: {any} = h.inside

			for player, stay in h_inside_ do
				if not (now[player] ~= nil) then
					h_inside_[player] = nil
					table.insert(stays_ending, stay)
				end
			end

			for _, b: {any} in bodies do
				local b_player_ = b.player

				if now[b_player_] ~= nil and h_inside_[b_player_] == nil then
					table.insert(stays_coming, {h = h, part = part, player = b_player_, through = false})
				end
			end
		end
	end

	for _, stay in stays_ending do
		rivet_life_end(stay)
	end

	table.clear(stays_ending)

	for _, c: {any} in stays_coming do
		local c_h: {any} = c.h

		if c_h.live and c_h.inside[c.player] == nil and c.part.Parent ~= nil then
			local stay = rivet_life(c.part)
			local c_h_: {any} = c.h
			local run = c_h_.heard

			if not c.through then
				c_h_.inside[c.player] = stay
			end

			task.spawn(rivet_thread("`spawn` at rivet/parts.rivet:303", function()
				rivet_run(run, c.player, stay)
			end))

			if c.through then
				rivet_life_end(stay)
			end
		end
	end

	table.clear(stays_coming)
end

@native function rivet_top.drop_hearer(part, h: {any})
	if not h.live then
		return
	end

	h.live = false

	for player, stay in table.clone(h.inside) do
		h.inside[player] = nil
		rivet_life_end(stay)
	end

	local heard: {any} = part_hearers[part]

	if heard == nil then
		return
	end

	do
		local _7 = 0

		for _8 = 1, #heard do
			local x = heard[_8]

			if x ~= h then
				_7 += 1
				heard[_7] = x
			end
		end

		for _8 = #heard, _7 + 1, -1 do
			heard[_8] = nil
		end
	end

	if #heard == 0 then
		part_hearers[part] = nil
	end

	if next(part_hearers) == nil then
		local it = rivet_top.parts_beat

		if it ~= nil then
			rivet_life_end(it)
		end

		rivet_top.parts_beat = nil
		table.clear(roots_last)
	end
end

@native function rivet_top.BasePart_entered(self, heard, life)
	local h: {any} = {heard = heard, inside = {}, live = true}
	local part = self
	local mine: {any}? = part_hearers[part]

	if mine ~= nil then
		table.insert(mine, h)
	else
		part_hearers[part] = {h}

		part.Destroying:Connect(rivet_thread("`on` at rivet/parts.rivet:380", @native function()
			for _, x: {any} in table.clone(part_hearers[part] or {}) do
				rivet_top.drop_hearer(part, x)
			end
		end, true))
	end

	life:Connect(rivet_thread("`on` at rivet/parts.rivet:387", function()
		rivet_top.drop_hearer(part, h)
	end, true))

	if rivet_top.parts_beat == nil then
		local b = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
		rivet_top.parts_beat = b

		rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at rivet/parts.rivet:395", @native function(dt: number)
			rivet_top.parts_frame(dt)
		end, true)), b)
	end
end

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

local function Airframe_mass(self: {any}, fuel: number)
	return self.empty + fuel
end

function rivet_top.Airframe_spring(self: {any})
	local self_legs: {any} = self.legs
	local share: number = Airframe_mass(self, self.fuel) / #self_legs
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
	local _9 = math.round(facing / 10)
	if _9 * 0 ~= 0 then rivet_whole("math.round") end
	local n: number = _9
	local shown: number = if n == 0 then 36 else n
	return if shown < 10 then `0{shown}` else `{shown}`
end

local function Airport_place_of(self: {any}, at: vector, way: number)
	local from: vector = at - Airport_threshold(self, way)
	return metres(vector.dot(from, Airport_along(self, way))), metres(vector.dot(from, Airport_across(self)))
end

local function Airport_on_runway(self: {any}, at: vector)
	local down: number, off: number = Airport_place_of(self, at, 1)
	return down > -40 and down < self.length + 10 and math.abs(off) < self.width / 2 + 3
end

@native function rivet_top.Airport_spots(self: {any})
	local side: vector = Airport_across(self)
	local out: {any} = {}
	local self_centre_: vector = self.centre

	for i = 1, 6 do
		local at: vector = self_centre_ + side * studs(65) + Airport_along(self, 1) * studs((i - 3.5) * 60)
		table.insert(out, CFrame.lookAt(at, at - side))
	end

	return out
end

@native function rivet_top.Airport_distance(self: {any}, other: {any})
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
		if vector.magnitude(airport.centre - at) < vector.magnitude((all[best] or rivet_past_end(all, best)).centre - at) then
			best = i
		end
	end

	return best, metres(vector.magnitude((all[best] or rivet_past_end(all, best)).centre - at))
end

@native local function parked(frame: {any}, at: CFrame)
	return {frame = frame, at = at, fuel = frame.fuel, speed = Vector3.new(0, 0, 0), spin = Vector3.new(0, 0, 0), running = true, thrust = 0, gear = 1, flaps = 0, clock = 0, alpha = 0, airspeed = 0, load = 1, height = 1000, wheels = 0, stalling = false, overspeed = false, afterburner = false, touchdown = nil, wreck = nil}
end

@native local function fly(flight: {any}, controls: {any}, wind: vector, ground_, dt: number)
	if flight.wreck ~= nil then
		return
	end

	flight.clock = math.min(flight.clock + dt, 0.1)
	rivet_top.feel_height(flight, ground_)

	while flight.clock >= 0.004166666666666667 do
		flight.clock -= 0.004166666666666667
		rivet_top.step(flight, controls, wind, ground_)
	end

	rivet_top.check_hard_points(flight, ground_)
end

@native function rivet_top.settle(flight: {any}, ground_, seconds: number)
	local held: {any} = {brakes = 1, pitch = 0, roll = 0, yaw = 0, throttle = 0, flaps = 0, gear_down = true, trim = 0}
	local _10 = math.round(seconds * 60)
	if _10 * 0 ~= 0 then rivet_whole("math.round") end

	for _ = 1, _10 do
		fly(flight, held, Vector3.new(0, 0, 0), ground_, 0.016666666666666666)
	end
end

function rivet_top.feel_height(flight: {any}, ground_)
	local from: vector = flight.at.Position
	local reach: number = studs(300)
	local touch: {any}? = ground_(from, Vector3.new(0, -reach, 0))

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

@native function rivet_top.step(flight: {any}, controls: {any}, wind: vector, ground_)
	local frame: {any} = flight.frame
	local cf: CFrame = flight.at
	local right: vector = cf.RightVector
	local up: vector = cf.UpVector
	local ahead: vector = cf.LookVector
	local flight_fuel: number = flight.fuel
	local mass: number = Airframe_mass(frame, flight_fuel)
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
	local wheel_force: vector, wheel_torque: vector = rivet_top.wheels(flight, controls, ground_)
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

@native function rivet_top.wheels(flight: {any}, controls: {any}, ground_)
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
		torque = torque + rivet_top.to_body(cf, vector.cross(arm, push))
	end

	if touching > 0 and flight.wheels == 0 and flight.touchdown == nil then
		local flight_speed__: vector = flight.speed
		flight.touchdown = {sink = -flight_speed__.Y, speed = vector.magnitude(Vector3.new(flight_speed__.X, 0, flight_speed__.Z)), at = cf.Position}
	end

	flight.wheels = touching
	return force, torque
end

@native function rivet_top.check_hard_points(flight: {any}, ground_)
	if flight.height > 40 or flight.wreck ~= nil then
		return
	end

	local cf: CFrame = flight.at
	local gear_up: boolean = flight.gear < 0.99

	for _, point: vector in flight.frame.hard_points do
		local tip: vector = rivet_top.point_of(cf, point)
		local cf_Position: vector = cf.Position
		local touch: {any}? = ground_(cf_Position, tip - cf_Position)

		if touch ~= nil then
			flight.wreck = if touch.water then 1 else 0
			return
		end
	end

	if gear_up then
		local belly: vector = rivet_top.point_of(cf, (flight.frame.legs[2] or rivet_past_end(flight.frame.legs, 2)).at)
		local cf_Position_: vector = cf.Position

		if ground_(cf_Position_, belly - cf_Position_) ~= nil then
			flight.wreck = 0
		end
	end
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
	body.RootPriority = 127
	local hold_at = Instance.new("Attachment")
	hold_at.Name = "Centre"
	hold_at.Parent = body

	do
		local _11 = Instance.new("VectorForce")
		_11.Name = "Hold"
		_11.Attachment0 = hold_at
		_11.RelativeTo = Enum.ActuatorRelativeTo.World
		_11.ApplyAtCenterOfMass = true
		_11.Parent = body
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
				local _12 = Instance.new("WeldConstraint")
				_12.Part0 = body
				_12.Part1 = part
				_12.Parent = model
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
		local _13 = Instance.new("WeldConstraint")
		_13.Part0 = body
		_13.Part1 = seat
		_13.Parent = model
	end

	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 160, 0, 26)
	billboardgui.StudsOffset = Vector3.new(0, studs(frame.span / 6) + 4, 0)
	billboardgui.MaxDistance = 1500
	billboardgui.Adornee = body

	do
		do
			local _14 = Instance.new("TextLabel")
			_14.Text = pilot.DisplayName
			_14.Size = UDim2.new(1, 0, 1, 0)
			_14.BackgroundTransparency = 1
			_14.TextColor3 = PAINT
			_14.TextStrokeTransparency = 0.3
			_14.TextScaled = true
			_14.Font = Enum.Font.GothamBold
			_14.Parent = billboardgui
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
			local _15 = Instance.new("Smoke")
			_15.Size = 20
			_15.RiseVelocity = 20
			_15.Color = ASPHALT
			_15.Parent = fire
		end
	end

	fire.Parent = workspace

	task.delay(6, rivet_thread("`after` at craft.rivet:203", function()
		fire:Destroy()
	end, true))
end

function rivet_top.probe_of(world)
	local look: RaycastParams = RaycastParams.new()
	look.FilterType = Enum.RaycastFilterType.Include
	look.FilterDescendantsInstances = {world}

	local function _16(from: vector, toward__: vector)
		local hit: RaycastResult = workspace:Raycast(from, toward__, look)

		if hit == nil then
			return nil
		end

		return {at = hit.Position, normal = hit.Normal, water = hit.Instance.Name == "Sea"}
	end

	return _16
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

		local _17 = math.round(rivet_top.Plane_seats(plane) * (0.5 + roll * 0.5))
		if _17 * 0 ~= 0 then rivet_whole("math.round") end
		local load: number = math.max(1, _17)
		local km: number = rivet_top.Airport_distance(here, there) / 1000
		local _18 = out
		local _19 = math.round(km * rivet_top.rate(plane, load))
		if _19 * 0 ~= 0 then rivet_whole("math.round") end
		table.insert(_18, {from = at, to = i, load = load, pay = _19, plane = plane, due = workspace:GetServerTimeNow()})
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
	local _20 = watch.phase
	local _21 = _20[1]

	if _21 == "Parked" then
		if speed > 1 then
			watch.phase = {"Taxiing", sample_.at}
		end
	elseif _21 == "Taxiing" then
		local from = _20[2]

		if aloft_ then
			watch.phase = {"Flying", sample_.now, sample_.at, sinking}
			return {"TookOff", from}
		end

		if speed < 1 then
			watch.phase = Phase_Parked
			return {"Stopped", sample_.at}
		end
	elseif _21 == "Flying" then
		local since, took_off, sink = _20[2], _20[3], _20[4]

		if aloft_ then
			watch.phase = {"Flying", since, took_off, sinking}
		else
			watch.phase = {"Landing", sample_, math.max(sink, sinking), 0}
		end
	elseif _21 == "Landing" then
		local down, sink, bounces = _20[2], _20[3], _20[4]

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
	local down: number, off: number = Airport_place_of(airport, touched_at, way)
	local fpm: number = feet_per_minute(sink)
	local landed_on: boolean = Airport_on_runway(airport, touched_at)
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
	local _22 = math.round(self.flown / 360)
	if _22 * 0 ~= 0 then rivet_whole("math.round") end
	return _22 / 10
end

Logbook.loaded:Connect(rivet_thread("`on` at pilot.rivet:6", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _23 = Instance.new("Folder")
		_23.Name = "leaderstats"
		_23.Parent = rivet_player
		rivet_board = _23
	end

	do
		local _24 = Instance.new("IntValue")
		_24.Name = "Money"

		local function _25()
			_24.Value = rivet_it.money
		end

		rivet_follow(_24, _25, rivet_shows[25])
		_24.Parent = rivet_board
	end

	do
		local _26 = Instance.new("IntValue")
		_26.Name = "Landings"

		local function _27()
			_26.Value = rivet_it.landings
		end

		rivet_follow(_26, _27, rivet_shows[24])
		_26.Parent = rivet_board
	end

	do
		local _28 = Instance.new("NumberValue")
		_28.Name = "Hours"

		local function _29()
			_28.Value = rivet_top.Logbook_hours(rivet_it)
		end

		rivet_follow(_28, _29, rivet_shows[22])
		_28.Parent = rivet_board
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
	local _30 = math.round(math.deg(math.atan2(from.X, -from.Z)) + 360) % 360
	if _30 * 0 ~= 0 then rivet_whole("math.round") end
	return _30
end

function rivet_top.change(turn: number, strength: number)
	local angle: number = turn * 2 * math.pi
	local speed: number = 2 + strength * 10
	return {wind = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * speed, gusts = 0.5 + strength * 3, seed = turn * 97.3}
end

Lighting.ClockTime = 9

local _31 = rivet_thread("`every` at weather.rivet:46", function()
	weather = rivet_top.change(math.random(), math.random())
	rivet_synced(1)
end, true)

rivet_top.every(240, _31, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local _32 = rivet_thread("`every` at weather.rivet:51", function()
	Lighting.ClockTime = (Lighting.ClockTime + 0.008333333333333333) % 24
end, true)

rivet_top.every(1, _32, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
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
	body:PivotTo(seat.CFrame * CFrame.new(0, 3, 0))
	seat:Sit(rivet_child_sure(body, "Humanoid"))

	seat:GetPropertyChangedSignal("Occupant"):Connect(rivet_thread("`on` at flights.rivet:86", function()
		if seat.Occupant == nil then
			task.delay(1, rivet_thread("`after` at flights.rivet:88", function()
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
	rivet_show(rivet_shows[25])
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

	task.spawn(rivet_thread("`spawn` at flights.rivet:138", function()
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

	local _33 = airports()
	local airport: {any} = _33[at] or rivet_past_end(_33, at)
	local report: {any} = judge(airport, down, sink, bounces)
	pilot.landing = report
	rivet_dirty(Pilot, pilot)
	book.landings += 1
	rivet_show(rivet_shows[24])
	rivet_dirty(Logbook, book)
	book.best_grade = better(book.best_grade, report.grade)
	rivet_dirty(Logbook, book)
	local job: {any}? = pilot.job

	if job ~= nil then
		if job.to == at and sortie.took_off_from == job.from then
			local late: boolean = workspace:GetServerTimeNow() > job.due
			local _34 = payout(job, rivet_top.grade_pays(report.grade), late)
			if _34 * 0 ~= 0 then rivet_whole("math.round") end
			local paid: number = _34
			book.money += paid
			rivet_show(rivet_shows[25])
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
	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at flights.rivet:194", @native function(dt: number)
		local now: number = os.clock()
		local wind: number = vector.magnitude(weather.wind) * 2 + weather.gusts * 2

		for _, player in rivet_top.Players_playing(Players) do
			local pilot: {any} = Pilot.of[player]

			if pilot == nil then
				continue
			end

			local sortie: {any} = pilot.sortie

			if sortie == nil then
				continue
			end

			local shell, _35 = rivet_is_Shell(sortie.craft, false)

			if shell == nil then
				continue
			end

			if _35.Anchored then
				continue
			end

			local frame: {any} = Plane_frame(sortie.plane)
			local sample_: {any} = rivet_top.sample_of(shell, frame, world, now)

			if observe(sortie.watch, frame, sample_, wind) then
				rivet_top.put_back(player, pilot)
				continue
			end

			local _36 = follow(sortie.watch, sample_)
			local _37 = _36[1]

			if _37 == "Nothing" then
			elseif _37 == "TookOff" then
				local from = _36[2]
				local at: number, far: number = nearest(from)
				sortie.took_off_from = if far < 3000 then at else 0
			elseif _37 == "Landed" then
				local down, sink, bounces = _36[2], _36[3], _36[4]
				rivet_top.landed(player, pilot, sortie, down, sink, bounces)
			else
			end

			local _38 = sortie.watch.phase
			local _39 = _38[1]

			if _39 == "Flying" then
				local book: {any}? = Logbook.saves[player]

				if book ~= nil then
					book.flown += dt
					rivet_show(rivet_shows[22])
					rivet_dirty(Logbook, book)
				end
			else
			end
		end
	end, true)), world)
end

Players.PlayerRemoving:Connect(rivet_thread("`on` at flights.rivet:237", @native function(player)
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

	local _40 = rivet_top.board(player)
	local _41 = nil

	for _, j: {any} in _40 do
		if j.to == to then
			_41 = j
			break
		end
	end

	local job: {any} = _41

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
	rivet_show(rivet_shows[25])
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

	local shell, _42 = rivet_is_Shell(sortie.craft, false)

	if shell == nil then
		return
	end

	local from: vector = _42.Position
	local way: vector = to - from
	local _43 = math.ceil(metres(vector.magnitude(way)) / speed / 0.1)
	if _43 * 0 ~= 0 then rivet_whole("math.ceil") end
	local steps: number = math.max(1, _43)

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
	local _44 = math.round(math.deg(math.atan2(direction.X, -direction.Z)) + 360) % 360
	if _44 * 0 ~= 0 then rivet_whole("math.round") end
	return _44
end

function rivet_top.destination(at: vector, job_to: number)
	local all: {any} = airports()

	if job_to > 0 then
		return all[job_to] or rivet_past_end(all, job_to)
	end

	local near: number, _ = nearest(at)
	return all[near] or rivet_past_end(all, near)
end

local function approach_to(airport: {any}, at: vector, facing: vector, wind: vector)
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
	return {plane = Plane_title(frame.plane), airspeed = knots(flight.airspeed), altitude = feet(metres(cf_Position__.Y)), above_ground = feet(flight_height), climb = climb, heading = rivet_top.heading_of(look), pitch = math.deg(math.asin(math.clamp(look.Y, -1, 1))), bank = math.deg(math.atan2(-cf.RightVector.Y, cf.UpVector.Y)), power = flight_thrust_, afterburner = flight.afterburner, flaps = flight.flaps, gear = flight_gear_, fuel = flight.fuel / frame.fuel, load = flight.load, alpha = math.deg(flight.alpha), trim = controls.trim, braking = controls.brakes > 0, parking = parking, stalling = flight.stalling, overspeed = flight.overspeed, sinking_fast = low and climb < -1500 and flight.wheels == 0, gear_warning = low and flight_gear_ < 1 and flight_thrust_ < 0.3 and flight.wheels == 0, approach = approach_to(rivet_top.destination(cf_Position__, job_to), cf_Position__, look, wind)}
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

@native local function stall_speed(plane: number, flaps: number)
	local frame: {any} = Plane_frame(plane)
	local most: number, _ = rivet_top.lift_of(frame, frame.stall_angle - flaps * 0.03, flaps)
	local weight: number = Airframe_mass(frame, frame.fuel) * 9.81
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
				local _45 = Instance.new("Part")
				_45.Name = "Sea"
				_45.Size = Vector3.new(2048, 4, 2048)

				local function _46()
					_45.CFrame = CFrame.new(x + 1024, -2, z + 1024)
				end

				rivet_follow(_45, _46, x_shows, z_shows)
				_45.Color = rivet_top.SEA
				_45.Material = Enum.Material.SmoothPlastic
				_45.Reflectance = 0.05
				_45.Transparency = 0.1
				_45.Anchored = true
				_45.CanCollide = false
				_45.CanTouch = false
				_45.Parent = tiles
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
		local _47 = Instance.new("Part")
		_47.Name = "Ground"
		_47.Shape = Enum.PartType.Cylinder
		_47.Size = Vector3.new(deep, across, across)
		_47.CFrame = CFrame.new(at.X, top - deep / 2, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
		_47.Color = color
		_47.Material = material
		_47.Anchored = true
		_47.Parent = parent
	end
end

@native function rivet_top.ground(parent, middle: vector, along: vector, long: number, across: number, top: number, color: Color3, material)
	local deep: number = top + 40
	local at: vector = Vector3.new(middle.X, top - deep / 2, middle.Z)

	do
		local _48 = Instance.new("Part")
		_48.Name = "Ground"
		_48.Size = Vector3.new(across, deep, long)
		_48.CFrame = CFrame.lookAt(at, at + along)
		_48.Color = color
		_48.Material = material
		_48.Anchored = true
		_48.Parent = parent
	end

	for _, way: number in {1, -1} do
		rivet_top.disc(parent, middle + along * (way * long / 2), across, top - 0.5, color, material)
	end
end

@native function rivet_top.island(world, airport: {any}, dice: Random)
	local land = Instance.new("Model")
	land.Name = airport.name
	land.Parent = world
	local airport_centre: vector = airport.centre
	local top: number = airport_centre.Y
	local along: vector = Airport_along(airport, 1)
	local side: vector = Airport_across(airport)
	local reach: number = studs(airport.length / 2) + 500
	rivet_top.ground(land, airport_centre + side * 200, along, reach * 2, 2000, top - 5, rivet_top.SAND, Enum.Material.Sand)
	rivet_top.ground(land, airport.centre + side * 150, along, reach * 2, 1700, top - 1, rivet_top.GRASS, Enum.Material.Grass)

	for _ = 1, 14 do
		local down: number = dice:NextNumber(-reach, reach)
		local size: number = dice:NextNumber(250, 700)
		local out: number = (dice:NextNumber(400, 650) + size / 2) * (if dice:NextNumber() < 0.5 then -1 else 1)
		local at: vector = airport.centre + along * down + side * out

		do
			local _49 = Instance.new("Part")
			_49.Name = "Hill"
			_49.Shape = Enum.PartType.Ball
			_49.Size = Vector3.new(size, size, size)
			_49.CFrame = CFrame.new(at.X, top - size * 0.3, at.Z)
			_49.Color = if size > 550 then rivet_top.ROCK else rivet_top.GRASS
			_49.Material = if size > 550 then Enum.Material.Rock else Enum.Material.Grass
			_49.Anchored = true
			_49.Parent = land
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
		local _50 = Instance.new("Part")
		_50.Name = "Trunk"
		_50.Size = Vector3.new(2, 14, 2)
		_50.CFrame = CFrame.new(foot + Vector3.new(0, 7, 0))
		_50.Color = rivet_top.BARK
		_50.Material = Enum.Material.Wood
		_50.Anchored = true
		_50.Parent = parent
	end

	do
		local _51 = Instance.new("Part")
		_51.Name = "Leaves"
		_51.Shape = Enum.PartType.Ball
		_51.Size = Vector3.new(14, 14, 14)
		_51.CFrame = CFrame.new(foot + Vector3.new(0, 17, 0))
		_51.Color = rivet_top.LEAF
		_51.Material = Enum.Material.Grass
		_51.Anchored = true
		_51.Parent = parent
	end
end

@native local function slab(parent, at: vector, facing: vector, size: vector, color: Color3, material, solid: boolean)
	do
		local _52 = Instance.new("Part")
		_52.Name = if solid then "Paving" else "Paint"
		_52.Size = size
		_52.CFrame = CFrame.lookAt(at, at + facing)
		_52.Color = color
		_52.Material = material
		_52.Anchored = true
		_52.CanCollide = solid
		_52.CanQuery = solid
		_52.CanTouch = false
		_52.Parent = parent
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
	local _53 = math.ceil(long / 2000)
	if _53 * 0 ~= 0 then rivet_whole("math.ceil") end
	local pieces_: number = _53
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
					local _54 = Instance.new("TextLabel")
					_54.Text = Airport_number(airport, way)
					_54.Size = UDim2.new(1, 0, 1, 0)
					_54.Rotation = 180
					_54.BackgroundTransparency = 1
					_54.TextColor3 = PAINT
					_54.TextScaled = true
					_54.Font = Enum.Font.GothamBlack
					_54.Parent = surfacegui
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
				local _55 = Instance.new("Part")
				_55.Name = "Light"
				_55.Size = Vector3.new(1.2, 1.2, 1.2)

				local function _56()
					_55.CFrame = CFrame.new(airport.centre + along * lamp + side * (k * (wide / 2 + 4)) + Vector3.new(0, 0.6, 0))
				end

				rivet_follow(_55, _56, lamp_shows)
				_55.Color = LAMP
				_55.Material = Enum.Material.Neon
				_55.Anchored = true
				_55.CanCollide = false
				_55.CanQuery = false
				_55.CanTouch = false
				_55.Parent = strip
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
	local ground_: vector = Vector3.new(0, -0.5, 0)
	local middle: vector = airport.centre + side * 130
	slab(yard, middle + ground_, along, Vector3.new(140, 1, 720), rivet_top.CONCRETE, Enum.Material.Concrete, true)
	slab(yard, airport.centre + side * 70 + ground_ + Vector3.new(0, 0.25, 0), side, Vector3.new(36, 1, 70), ASPHALT, Enum.Material.Asphalt, true)

	for _, spot: CFrame in rivet_top.Airport_spots(airport) do
		slab(yard, spot.Position + Vector3.new(0, 0.15, 0), spot.LookVector, Vector3.new(1, 0.1, 50), LAMP, Enum.Material.SmoothPlastic, false)
	end

	local tower_at: vector = middle + side * 110 + along * 150

	do
		local _57 = Instance.new("Part")
		_57.Name = "Tower"
		_57.Size = Vector3.new(18, 70, 18)
		_57.CFrame = CFrame.new(tower_at + Vector3.new(0, 35, 0))
		_57.Color = rivet_top.CONCRETE
		_57.Material = Enum.Material.Concrete
		_57.Anchored = true
		_57.Parent = yard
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
				local _58 = Instance.new("TextLabel")
				_58.Text = airport.name .. " (" .. airport.code .. ")"
				_58.Size = UDim2.new(1, 0, 1, 0)
				_58.BackgroundTransparency = 1
				_58.TextColor3 = PAINT
				_58.TextStrokeTransparency = 0.4
				_58.TextScaled = true
				_58.Font = Enum.Font.GothamBold
				_58.Parent = billboardgui_
			end
		end

		billboardgui_.Parent = part_
	end

	part_.Parent = yard

	do
		local _59 = Instance.new("Part")
		_59.Name = "Hangar"
		_59.Size = Vector3.new(90, 40, 70)
		_59.CFrame = CFrame.lookAt(middle + side * 110 - along * 120 + Vector3.new(0, 20, 0), middle - along * 120 + Vector3.new(0, 20, 0))
		_59.Color = rivet_top.ROCK
		_59.Material = Enum.Material.DiamondPlate
		_59.Anchored = true
		_59.Parent = yard
	end

	do
		local _60 = Instance.new("SpawnLocation")
		_60.Name = airport.code .. " spawn"
		_60.Size = Vector3.new(12, 1, 12)
		_60.CFrame = CFrame.new(middle + side * 55)
		_60.Anchored = true
		_60.Neutral = true
		_60.Transparency = 1
		_60.CanCollide = false
		_60.Parent = yard
	end
end

function rivet_top.lighthouse(world, at: vector)
	rivet_top.disc(world, at, 160, 6, rivet_top.ROCK, Enum.Material.Rock)

	do
		local _61 = Instance.new("Part")
		_61.Name = "Lighthouse"
		_61.Shape = Enum.PartType.Cylinder
		_61.Size = Vector3.new(110, 26, 26)
		_61.CFrame = CFrame.new(at + Vector3.new(0, 61, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		_61.Color = PAINT
		_61.Material = Enum.Material.SmoothPlastic
		_61.Anchored = true
		_61.Parent = world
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
			local _62 = Instance.new("PointLight")
			_62.Range = 60
			_62.Brightness = 3
			_62.Color = LAMP
			_62.Parent = part__
		end
	end

	part__.Parent = world
end

@native function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _63 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _63 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _63
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _64 = math.floor(math.max(seconds, 0) + 1e-6)
	if _64 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_64)
end

@native function rivet_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _65 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _65 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_65 / scale, places)
end

@native function rivet_top.clock_since(start: number, places: number)
	return rivet_top.clock(workspace:GetServerTimeNow() - start, places)
end

@native local function gates()
	return {Vector3.new(3200, 140, 0), Vector3.new(4400, 200, 1600), Vector3.new(3000, 170, 2800), Vector3.new(1200, 140, 2600), Vector3.new(-800, 200, 2700), Vector3.new(-2800, 240, 1800), Vector3.new(-3800, 180, 0), Vector3.new(-2800, 140, -1800), Vector3.new(-800, 110, -1900), Vector3.new(1200, 90, -1800), Vector3.new(3000, 70, -600)}
end

@native function rivet_top.gate_frame(i: number)
	local all: {any} = gates()
	local _66 = math.max(i - 1, 1)
	local before: vector = all[_66] or rivet_past_end(all, _66)
	local _67 = math.min(i + 1, #all)
	local after: vector = all[_67] or rivet_past_end(all, _67)
	local all_item: vector = all[i] or rivet_past_end(all, i)
	return CFrame.lookAt(all_item, all_item + (after - before))
end

local function lap_pays(seconds: number, best: number)
	local record: boolean = best == 0 or seconds < best
	local _68 = math.round(math.clamp(400 - seconds, 50, 250))
	if _68 * 0 ~= 0 then rivet_whole("math.round") end
	local pay: number = _68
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
	local pay: number, record: boolean = lap_pays(seconds, book.best_rings)
	pilot.ring_next = 0
	rivet_dirty(Pilot, pilot)
	book.money += pay
	rivet_show(rivet_shows[25])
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
					local _69 = Instance.new("TextLabel")
					_69.Text = `{i}`
					_69.Size = UDim2.new(1, 0, 1, 0)
					_69.BackgroundTransparency = 1
					_69.TextColor3 = GATE
					_69.TextStrokeTransparency = 0.2
					_69.TextScaled = true
					_69.Font = Enum.Font.GothamBlack
					_69.Parent = billboardgui__
				end
			end

			billboardgui__.Parent = zone
		end

		zone.Parent = course

		for _, offset_size in {{Vector3.new(0, 45, 0), Vector3.new(94, 4, 4)}, {Vector3.new(0, -45, 0), Vector3.new(94, 4, 4)}, {Vector3.new(45, 0, 0), Vector3.new(4, 90, 4)}, {Vector3.new(-45, 0, 0), Vector3.new(4, 90, 4)}} do
			local offset: vector = offset_size[1]
			local size: vector = offset_size[2]

			do
				local _70 = Instance.new("Part")
				_70.Name = "Frame"
				_70.Size = size
				_70.CFrame = frame * CFrame.new(offset)
				_70.Color = GATE
				_70.Material = Enum.Material.Neon
				_70.Anchored = true
				_70.CanCollide = false
				_70.CanQuery = false
				_70.CanTouch = false
				_70.Parent = course
			end
		end

		local _71 = rivet_thread("`entered` at rings.rivet:134", function(player)
			rivet_top.passed(player, i)
		end, true)

		rivet_top.BasePart_entered(zone, _71, rivet_life(zone))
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
	local _72 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _72[1], _72[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

@native function rivet_top.short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _73 = math.floor(math.abs(n))
	if _73 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _73)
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
	local _74 = rivet_tuple(2, rivet_top.ordinal_parts(rivet_top.ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _74[1], _74[2]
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
			mass = Airframe_mass,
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
			place_of = Airport_place_of,
			on_runway = Airport_on_runway,
			spots = rivet_top.Airport_spots,
			distance = rivet_top.Airport_distance,
		},
	},
	["flight"] = {
		parked = parked,
		fly = fly,
		settle = rivet_top.settle,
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
	["craft"] = {
		build_craft = rivet_top.build_craft,
		hold_up = rivet_top.hold_up,
		wreckage = rivet_top.wreckage,
		probe_of = rivet_top.probe_of,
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
		approach_to = approach_to,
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
		lap_pays = lap_pays,
		build_gates = rivet_top.build_gates,
	},
}
