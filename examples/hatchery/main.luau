--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2298 1652 2309 0 2311 7 2312 8 2313 9 2316 12 2317 13 2318 14 2320 16 2321 17 2322 18 2323 19 2328 39 2329 40 2330 41 2331 42 2333 45 2334 46 2336 48 2337 49 2340 52 2342 54 2343 55 2347 60 2348 61 2349 62 2352 65 2353 66 2355 68 2356 69 2357 70 2358 71 2363 77 2364 78 2367 79 2368 80 2371 83 2389 85 2390 86 2394 87 2395 88 2400 95 2401 96 2402 97 2405 100 2406 101 2408 103 2409 104 2410 105 2412 107 2416 111 2417 112 2420 115 2421 116 2422 117 2424 119 2429 125 2430 126 2431 127 2434 130 2435 131 2436 132 2438 134 2439 135 2443 139 2444 140 2445 141 2448 144 2450 145 2468 147 2471 148 2472 149 2476 153 2478 155 2479 159 2480 160 2481 161 2483 163 2484 164 2487 167 2488 168 2492 155 2493 174 2494 175 2495 174 2497 223 2498 224 2499 225 2500 226 2501 227 2502 228 2503 229 2505 233 2506 234 2507 235 2510 238 2516 240 2519 241 2522 244 2523 245 2524 246 2526 248 2527 249 2530 252 2532 253 2533 254 2534 256 2535 254 2537 267 2538 268 2539 269 2540 271 2541 272 2542 273 2543 274 2544 275 2545 276 2546 277 2547 278 2548 279 2549 280 2550 282 2551 280 2553 303 2554 304 2555 305 2556 307 2557 308 2558 309 2559 310 2560 311 2561 312 2562 313 2563 314 2564 315 2565 316 2566 317 2567 318 2568 320 2570 338 2571 339 2574 342 2575 344 2577 350 2578 351 2581 354 2582 355 2583 356 2584 358 2585 356 2587 366 2588 367 2589 368 2591 370 2592 371 2598 372 2599 373 2601 375 2604 376 2605 377 2606 378 2607 380 2610 381 2612 383 2613 384 2617 388 2618 389 2619 390 2622 393 2623 394 2626 397 2627 398 2628 399 2629 400 2630 399 2632 404 2633 405 2634 406 2636 408 2637 409 2638 410 2640 412 2641 413 2642 414 2643 415 2644 416 2646 418 2647 419 2652 421 2653 422 2655 423 2658 424 2660 426 2661 427 2662 428 2663 429 2666 422 2670 435 2671 436 2672 437 2675 440 2678 441 2681 442 2684 443 2689 448 2692 449 2693 450 2694 451 2698 455 2699 456 2702 457 2708 465 2709 466 2712 469 2714 471 2715 472 2718 473 2719 474 2721 476 2722 477 2725 480 2726 481 2729 484 2730 485 2735 490 2738 495 2739 496 2740 497 2743 500 2744 502 2747 503 2748 504 2751 507 2757 508 2774 510 2775 511 2778 514 2779 515 2785 516 2786 517 2790 521 2791 524 2793 526 2794 527 2797 530 2798 531 2799 532 2800 533 2802 535 2803 536 2809 538 2812 539 2816 543 2817 539 2819 521 2820 549 2821 550 2822 552 2825 553 2827 555 2829 557 2830 558 2831 559 2836 564 2837 565 2840 568 2841 569 2842 570 2844 572 2845 573 2850 645 2851 646 2853 648 2854 649 2857 652 2858 653 2861 656 2862 657 2865 660 2866 661 2869 664 2870 665 2873 668 2874 669 2877 672 2878 673 2881 676 2883 678 2884 679 2885 678 2886 680 2887 678 2888 681 2889 678 2890 682 2891 678 2892 683 2893 678 2894 684 2895 678 2896 685 2897 678 2898 686 2899 678 2900 687 2901 678 2902 688 2903 678 2904 689 2905 678 2906 690 2907 678 2908 691 2909 678 2910 692 2911 678 2912 693 2913 678 2914 694 2915 678 2916 695 2917 678 2918 696 2919 678 2920 697 2921 678 2922 698 2923 678 2924 699 2925 678 2926 700 2927 678 2928 701 2929 678 2930 702 2931 678 2932 703 2933 678 2934 704 2935 678 2936 705 2937 678 2938 706 2939 678 2940 707 2941 678 2942 708 2943 678 2944 709 2945 678 2946 710 2947 678 2948 711 2949 678 2950 712 2951 678 2952 713 2953 678 2954 714 2955 678 2956 715 2957 678 2958 716 2959 678 2960 717 2961 678 2962 718 2963 678 2964 719 2965 678 2966 720 2967 678 2968 721 2969 678 2970 722 2971 678 2972 723 2973 678 2974 724 2975 678 2976 676 2978 729 2979 730 2981 732 2982 734 2983 732 2984 741 2985 732 2986 756 2987 732 2988 763 2989 732 2990 772 2991 732 2992 781 2993 732 2994 788 2995 732 2996 795 2997 732 2998 804 2999 732 3000 813 3001 732 3002 822 3003 732 3004 831 3005 732 3006 842 3007 732 3008 851 3009 732 3010 860 3011 732 3012 871 3013 732 3014 878 3015 732 3016 889 3017 732 3018 897 3019 732 3020 730 3022 902 3023 903 3025 905 3026 907 3027 905 3028 916 3029 905 3030 929 3031 905 3032 940 3033 905 3034 947 3035 905 3036 956 3037 905 3038 969 3039 905 3040 976 3041 905 3042 983 3043 905 3044 990 3045 905 3046 997 3047 905 3048 1003 3049 905 3050 903 3052 1008 3053 1009 3054 1010 3055 1009 3056 1011 3057 1009 3058 1008 3060 1016 3061 1017 3062 1018 3063 1017 3064 1019 3065 1017 3066 1020 3067 1017 3068 1021 3069 1017 3070 1016 3072 1027 3073 1028 3074 1029 3075 1028 3076 1030 3077 1028 3078 1031 3079 1028 3080 1027 3082 1036 3083 1037 3084 1038 3085 1037 3086 1039 3087 1037 3088 1040 3089 1037 3090 1041 3091 1037 3092 1042 3093 1037 3094 1043 3095 1037 3096 1044 3097 1037 3098 1045 3099 1037 3100 1046 3101 1037 3102 1047 3103 1037 3104 1048 3105 1037 3106 1049 3107 1037 3108 1050 3109 1037 3110 1051 3111 1037 3112 1052 3113 1037 3114 1053 3115 1037 3116 1054 3117 1037 3118 1055 3119 1037 3120 1056 3121 1037 3122 1057 3123 1037 3124 1058 3125 1037 3126 1059 3127 1037 3128 1060 3129 1037 3130 1061 3131 1037 3132 1062 3133 1037 3134 1063 3135 1037 3136 1064 3137 1037 3138 1065 3139 1037 3140 1066 3141 1037 3142 1067 3143 1037 3144 1068 3145 1037 3146 1069 3147 1037 3148 1070 3149 1037 3150 1071 3151 1037 3152 1072 3153 1037 3154 1073 3155 1037 3156 1036 3158 1078 3159 1079 3160 1080 3161 1079 3162 1081 3163 1079 3164 1082 3165 1079 3166 1083 3167 1079 3168 1084 3169 1079 3170 1078 3172 1089 3173 1090 3174 1091 3175 1090 3176 1092 3177 1090 3178 1093 3179 1090 3180 1094 3181 1090 3182 1095 3183 1090 3184 1096 3185 1090 3186 1097 3187 1090 3188 1098 3189 1090 3190 1099 3191 1090 3192 1100 3193 1090 3194 1101 3195 1090 3196 1102 3197 1090 3198 1103 3199 1090 3200 1104 3201 1090 3202 1105 3203 1090 3204 1106 3205 1090 3206 1107 3207 1090 3208 1108 3209 1090 3210 1109 3211 1090 3212 1110 3213 1090 3214 1111 3215 1090 3216 1112 3217 1090 3218 1113 3219 1090 3220 1114 3221 1090 3222 1115 3223 1090 3224 1116 3225 1090 3226 1117 3227 1090 3228 1118 3229 1090 3230 1119 3231 1090 3232 1120 3233 1090 3234 1121 3235 1090 3236 1122 3237 1090 3238 1123 3239 1090 3240 1124 3241 1090 3242 1125 3243 1090 3244 1126 3245 1090 3246 1127 3247 1090 3248 1128 3249 1090 3250 1089 3252 1135 3253 1136 3254 1137 3255 1136 3256 1138 3257 1136 3258 1139 3259 1136 3260 1141 3263 1142 3264 1141 3265 1143 3266 1141 3267 1144 3268 1141 3269 1145 3270 1141 3272 1148 3273 1141 3274 1150 3275 1141 3276 1152 3279 1153 3280 1152 3281 1154 3282 1152 3284 1157 3285 1152 3286 1160 3289 1161 3290 1160 3291 1162 3292 1160 3293 1163 3294 1160 3295 1164 3296 1160 3297 1165 3298 1160 3300 1168 3301 1160 3302 1170 3303 1160 3304 1172 3307 1173 3308 1172 3309 1174 3310 1172 3312 1177 3313 1172 3314 1179 3315 1172 3316 1180 3317 1172 3318 1181 3319 1172 3320 1182 3321 1172 3322 1183 3323 1172 3324 1185 3327 1186 3328 1185 3329 1187 3330 1185 3332 1190 3333 1185 3334 1192 3335 1185 3336 1194 3339 1195 3340 1194 3341 1196 3342 1194 3344 1199 3345 1194 3346 1201 3347 1194 3348 1202 3349 1194 3350 1135 3352 1209 3353 1210 3354 1211 3355 1210 3356 1212 3357 1210 3358 1213 3359 1210 3360 1214 3361 1210 3362 1215 3363 1210 3364 1216 3365 1210 3366 1217 3367 1210 3368 1218 3369 1210 3370 1219 3371 1210 3372 1220 3373 1210 3374 1221 3375 1210 3376 1209 3378 1227 3379 1228 3380 1229 3382 1231 3383 1232 3386 1235 3387 1236 3388 1237 3390 1239 3391 1240 3392 1241 3393 1242 3396 1245 3397 1242 3399 1251 3400 1252 3401 1253 3404 1256 3405 1257 3407 1258 3408 1259 3409 1260 3410 1259 3412 1266 3413 1267 3414 1268 3417 1271 3420 1272 3421 1273 3423 1275 3424 1276 3427 1279 3428 1280 3429 1281 3430 1282 3432 1284 3433 1285 3436 1288 3437 1289 3438 1288 3440 1296 3441 1297 3442 1298 3445 1301 3446 1298 3448 1307 3449 1308 3450 1307 3452 1314 3453 1315 3454 1316 3456 1317 3457 1316 3459 1322 3460 1323 3463 1324 3466 1327 3467 1328 3470 1331 3471 1332 3474 1335 3475 1332 3477 1340 3478 1341 3479 1340 3481 1350 3482 1351 3484 1353 3485 1354 3488 1357 3490 1359 3491 1360 3493 1362 3494 1363 3498 1367 3501 1368 3504 1371 3505 1368 3507 1377 3508 1386 3509 1387 3510 1386 3511 1388 3512 1386 3513 1389 3514 1386 3515 1390 3516 1386 3517 1391 3518 1386 3519 1377 3522 1397 3523 1398 3524 1397 3525 1399 3526 1397 3527 1400 3528 1397 3529 1401 3530 1397 3531 1402 3532 1397 3533 1377 3536 1408 3537 1377 3539 1416 3541 1420 3542 1421 3544 1423 3545 1424 3564 1425 3566 1427 3567 1428 3570 1431 3573 1434 3574 1431 3576 1442 3577 1443 3582 1442 3584 1447 3585 1448 3587 1450 3588 1451 3591 1454 3594 1451 3596 1458 3597 1459 3598 1458 3600 1463 3601 1464 3604 1463 3606 1468 3607 1469 3610 1468 3612 1473 3613 1474 3615 1476 3616 1477 3619 1480 3620 1477 3622 1502 3623 1503 3624 1504 3625 1505 3626 1506 3627 1507 3628 1508 3629 1509 3630 1510 3632 1512 3633 1513 3634 1514 3635 1513 3636 1515 3637 1513 3638 1516 3639 1513 3640 1517 3641 1513 3642 1518 3643 1513 3644 1512 3646 1527 3659 1528 3660 1527 3661 1529 3662 1527 3664 1530 3665 1527 3667 1531 3668 1527 3670 1532 3671 1527 3673 1533 3674 1527 3676 1534 3677 1527 3679 1535 3680 1527 3682 1536 3683 1527 3685 1537 3686 1527 3688 1538 3689 1527 3691 1539 3692 1527 3693 1540 3694 1527 3695 1541 3696 1527 3697 1542 3698 1527 3699 1543 3700 1527 3702 1544 3703 1527 3706 1548 3716 1549 3717 1548 3718 1550 3719 1548 3720 1551 3721 1548 3724 1555 3725 1556 3726 1557 3727 1556 3728 1558 3729 1556 3730 1559 3731 1556 3732 1560 3733 1556 3734 1561 3735 1556 3736 1555 3738 1566 3739 1567 3740 1568 3741 1567 3742 1569 3743 1567 3744 1570 3745 1567 3746 1571 3747 1567 3748 1572 3749 1567 3750 1566 3752 1576 3753 1577 3772 1576 3774 1590 3779 1591 3780 1590 3781 1592 3782 1590 3784 1593 3785 1590 3787 1594 3788 1590 3790 1595 3791 1590 3793 1596 3794 1590 3796 1597 3797 1590 3799 1598 3800 1590 3802 1599 3803 1590 3805 1600 3806 1590 3808 1601 3809 1590 3811 1602 3812 1590 3813 1603 3814 1590 3815 1604 3816 1590 3817 1605 3818 1590 3819 1606 3820 1590 3822 1607 3823 1590 3826 1610 3828 1611 3829 1610 3830 1612 3831 1610 3832 1613 3833 1610 3836 1617 3837 1618 3838 1619 3839 1618 3840 1620 3841 1618 3842 1621 3843 1618 3844 1622 3845 1618 3846 1623 3847 1618 3848 1617 3850 1628 3851 1629 3852 1630 3853 1629 3854 1631 3855 1629 3856 1632 3857 1629 3858 1633 3859 1629 3860 1634 3861 1629 3862 1628 3864 1638 3865 1639 3884 1638 3886 1652 3896 1653 3909 1669 3911 1670 3914 1672 3915 1673 3918 1675 3919 1676 3924 1681 3925 1682 3926 1683 3932 1684 3942 1688 3943 1689 3974 1690 3981 1692 3982 1693 3986 1696 3991 1741 3992 1742 3993 1743 3995 1746 3996 1747 3997 1748 3998 1749 3999 1750 4000 1751 4001 1752 4002 1753 4003 1754 4004 1755 4005 1756 4006 1747 4007 1746 4009 1761 4010 1762 4011 1764 4012 1765 4013 1766 4014 1767 4015 1768 4016 1769 4017 1770 4018 1762 4021 1777 4022 1778 4028 1779 4029 1781 4033 1782 4035 1783 4036 1784 4037 1785 4038 1786 4039 1787 4040 1788 4041 1782 4044 1791 4046 1792 4047 1793 4048 1794 4049 1795 4050 1796 4051 1797 4052 1798 4053 1791 4056 1801 4058 1802 4059 1803 4060 1804 4061 1805 4062 1806 4063 1807 4064 1801 4067 1810 4069 1811 4070 1812 4071 1813 4072 1814 4073 1815 4074 1816 4075 1810 4078 1819 4080 1820 4081 1821 4082 1822 4083 1823 4084 1824 4085 1825 4086 1819 4090 1781 4091 1829 4092 1830 4093 1831 4094 1832 4095 1833 4096 1834 4099 1837 4101 1839 4102 1840 4103 1842 4104 1843 4105 1844 4106 1845 4107 1846 4108 1847 4109 1848 4110 1849 4111 1850 4112 1851 4113 1842 4114 1840 4116 1856 4117 1857 4118 1858 4121 1861 4122 1862 4123 1863 4129 1867 4130 1868 4131 1869 4137 1870 4138 1872 4141 1873 4142 1874 4145 1877 4147 1878 4148 1879 4154 1884 4155 1885 4158 1886 4159 1887 4162 1890 4164 1892 4165 1893 4166 1894 4168 1895 4172 1897 4173 1898 4177 1902 4179 1903 4182 1906 4183 1907 4184 1909 4187 1910 4188 1911 4191 1914 4194 1915 4196 1916 4199 1919 4200 1920 4201 1922 4204 1923 4205 1924 4208 1927 4211 1928 4214 1929 4217 1932 4218 1933 4219 1932 4221 1937 4222 1938 4228 1940 4229 1941 4230 1942 4235 1943 4239 1947 4240 1948 4241 1949 4242 1950 4246 1954 4247 1955 4248 1956 4249 1957 4254 1962 4255 1963 4261 1964 4264 2215 4265 0", {"rivet/prelude.rivet", 0, "rivet/players.rivet", 22, "rivet/parts.rivet", 177, "rivet/language.rivet", 577, "rivet/text.rivet", 1204, "rivet/random.rivet", 1347, "rules.rivet", 1372, "look.rivet", 1499, "say.rivet", 1520, "spanish.rivet", 1584, "flock.rivet", 1646, "rivet/note.rivet", 1697, "meadow.rivet", 1711, "screen.rivet", 2057, "main.rivet", 2212}, debug.info(1, "l") - 11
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
		local first = table.create(3, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(3, false)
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
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 3))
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

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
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

local function rivet_hex(colour: Color3): string
	return string.format("#%02x%02x%02x", math.floor(colour.R * 255 + 0.5), math.floor(colour.G * 255 + 0.5), math.floor(colour.B * 255 + 0.5))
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
	rivet_set(), -- Flock.coins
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

local rivet_names_Sign = {"Incubator", "Baskets", "Hearth"}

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

local Say_Empty = table.freeze({"Empty"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_synced_feed = Instance.new("RemoteEvent")
remote_synced_feed.Name = "synced_feed"
remote_synced_feed.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_input_Hands_work = Instance.new("RemoteEvent")
remote_input_Hands_work.Name = "input Hands.work"
remote_input_Hands_work.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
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

	local cases_Say = {Full = 0, Empty = 1, Hatched = 2, RareHatch = 3, BasketCosts = 4, BiggerBasket = 5, WarmthCosts = 6, Warmer = 7, Coins = 8, Basket = 9, Odds = 10, Prices = 11, YourFlock = 12, HowTo = 13, RareHatches = 14, Richest = 15, Place = 16}

	@native function rivet_pack.synced_feed(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			local c5 = v3[1]

			if at + 1 > room then
				grow(at + 1)
			end

			buffer.writeu8(out, at, cases_Say[c5])
			at += 1

			if c5 == "Full" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
			elseif c5 == "Hatched" then
				local m6, n7 = v3[2], 0

				for _ in m6 do
					n7 += 1
				end

				if at + 8 > room then
					grow(at + 8)
				end

				at = uint(out, at, n7)

				for k8, v9 in m6 do
					if at + 17 > room then
						grow(at + 17)
					end

					buffer.writeu8(out, at, k8)
					at += 1
					at = int(at, v9)
				end
			elseif c5 == "RareHatch" then
				at = str(at, v3[2])

				if at + 17 > room then
					grow(at + 17)
				end

				buffer.writeu8(out, at, v3[3])
				at += 1
				at = int(at, v3[4])
			elseif c5 == "BasketCosts" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
			elseif c5 == "BiggerBasket" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
			elseif c5 == "WarmthCosts" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
			elseif c5 == "Warmer" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
			elseif c5 == "Coins" then
				if at + 32 > room then
					grow(at + 32)
				end

				at = int(at, v3[2])
				at = int(at, v3[3])
			elseif c5 == "Basket" then
				if at + 32 > room then
					grow(at + 32)
				end

				at = int(at, v3[2])
				at = int(at, v3[3])
			elseif c5 == "Odds" then
				if at + 33 > room then
					grow(at + 33)
				end

				buffer.writeu8(out, at, v3[2])
				at += 1
				at = int(at, v3[3])
				at = int(at, v3[4])
			elseif c5 == "Prices" then
				if at + 32 > room then
					grow(at + 32)
				end

				at = int(at, v3[2])
				at = int(at, v3[3])
			elseif c5 == "Place" then
				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[2])
				at = str(at, v3[3])

				if at + 16 > room then
					grow(at + 16)
				end

				at = int(at, v3[4])
			end
		end

		return taken(at)
	end

	@native function rivet_pack.synced_board(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 16 > room then
				grow(at + 16)
			end

			at = int(at, v3.coins)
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

local input_Hands = rivet_heard({
	{ "work", "Bool", "presses", remote_input_Hands_work, nil, 1 },
})

rivet_said[1] = {"Hands.work.Pressed", false}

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

local Flock = rivet_saved("Flock", function()
	return {coins = 0, eggs = 0, birds = {}, basket = 0, warmth = 0}
end, {
	{"coins", "int", nil},
	{"eggs", "int", nil},
	{"birds", {key = {cases = {"Sparrow", "Goose", "Owl", "Peacock", "Phoenix"}}, map = "int"}, nil},
	{"basket", "int", nil},
	{"warmth", "int", nil},
}, rivet_dirty)

Flock.remote = rivet_mirror_remote("Flock")
local greet, Say_text_in_English, Sign_text_in_English, counted, one, hatched, Say_text_in_Spanish, Sign_text_in_Spanish, counted_, one_, hatched_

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

local players_in: {any} = {}
local players_loading: {any} = {}
local players_heard: boolean = false
local greeters: {any} = {}

@native local function player_comes(player)
	players_loading[player] = nil

	if player.Parent == nil or table.find(players_in, player) ~= nil then
		return
	end

	table.insert(players_in, player)

	for _, g: {any} in table.clone(greeters) do
		greet(g, player)
	end
end

@native local function player_loads(player)
	if players_loading[player] ~= nil then
		return
	end

	local watch = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	players_loading[player] = watch

	rivet_tie(player:GetPropertyChangedSignal("Presence"):Connect(rivet_thread("`on` at rivet/players.rivet:46", function()
		if player.Presence == Enum.PlayerPresence.Connected then
			rivet_life_end(watch)
			player_comes(player)
		end
	end, true)), watch)
end

@native local function player_leaves(player)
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
	if players_heard then
		return
	end

	players_heard = true
	local always = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	rivet_tie(Players.PlayerAdded:Connect(rivet_thread("`on` at rivet/players.rivet:81", function(player)
		if player.Presence == Enum.PlayerPresence.Connected then
			player_comes(player)
		else
			player_loads(player)
		end
	end, true)), always)

	rivet_tie(Players.PlayerRemoving:Connect(rivet_thread("`on` at rivet/players.rivet:89", function(player)
		player_leaves(player)
	end, true)), always)

	for _, player in Players:GetPlayers() do
		if player.Presence == Enum.PlayerPresence.Connected then
			table.insert(players_in, player)
		else
			player_loads(player)
		end
	end
end

@native function greet(g: {any}, player)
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

@native local function drop_greeter(g: {any})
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

	local g_stays_: {any} = g.stays

	for player, stay in table.clone(g_stays_) do
		g_stays_[player] = nil
		rivet_life_end(stay)
	end
end

hear_players()

@native local function Players_entered(self, heard, life)
	hear_players()
	local g: {any} = {heard = heard, stays = {}, live = true}
	table.insert(greeters, g)

	for _, player in table.clone(players_in) do
		greet(g, player)
	end

	life:Connect(rivet_thread("`on` at rivet/players.rivet:145", function()
		drop_greeter(g)
	end, true))
end

local function Players_playing(self)
	hear_players()
	return table.clone(players_in)
end

local part_hearers: {any} = {}
local parts_beat = nil
local parts_clock: number = 0
local roots_last: {any} = {}
local roots_spare: {any} = {}
local stays_ending: {any} = {}
local stays_coming: {any} = {}

@native local function body_box(player)
	if player.Presence ~= Enum.PlayerPresence.Connected then
		return nil
	end

	local body, _7, _8 = rivet_is_Character(player.Character, false)

	if body == nil then
		return nil
	end

	local body_Humanoid = _7

	if body_Humanoid.Health <= 0 then
		return nil
	end

	local root = _8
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

@native local function boxes_overlap(a: CFrame, ha: vector, b: CFrame, hb: vector)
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

@native local function box_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector)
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

@native local function body_boxes()
	local seen: {any} = roots_spare
	local bodies: {any} = {}

	for _, player in Players:GetPlayers() do
		local b: {any} = body_box(player)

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

	roots_spare = roots_last
	roots_last = seen
	table.clear(roots_spare)
	return bodies
end

@native local function parts_frame(dt: number)
	parts_clock += dt
	local bodies: {any} = body_boxes()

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

				if near and boxes_overlap(at, half, b_at_, b.half) then
					now[b.player] = true
				else
					local d: vector? = b.moved

					if d ~= nil then
						local swept: boolean = vector.magnitude(middle - b_at_Position + d / 2) <= b_reach + reach + vector.magnitude(d) / 2

						if swept and box_sweeps(at, half, b_at_, b.half, d) then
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

			local passed: {any}? = crossed

			if passed ~= nil then
				local h_inside: {any} = h.inside

				for _, b: {any} in bodies do
					local b_player = b.player

					if passed[b_player] ~= nil and h_inside[b_player] == nil then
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
			local run = c_h.heard

			if not c.through then
				c_h.inside[c.player] = stay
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

@native local function drop_hearer(part, h: {any})
	if not h.live then
		return
	end

	h.live = false
	local h_inside__: {any} = h.inside

	for player, stay in table.clone(h_inside__) do
		h_inside__[player] = nil
		rivet_life_end(stay)
	end

	local heard: {any} = part_hearers[part]

	if heard == nil then
		return
	end

	do
		local _9 = 0

		for _10 = 1, #heard do
			local x = heard[_10]

			if x ~= h then
				_9 += 1
				heard[_9] = x
			end
		end

		for _10 = #heard, _9 + 1, -1 do
			heard[_10] = nil
		end
	end

	if #heard == 0 then
		part_hearers[part] = nil
	end

	if next(part_hearers) == nil then
		local it = parts_beat

		if it ~= nil then
			rivet_life_end(it)
		end

		parts_beat = nil
		table.clear(roots_last)
	end
end

@native local function BasePart_players(self)
	local out: {any} = {}

	if not self:IsDescendantOf(workspace) then
		return out
	end

	local at: CFrame = self.CFrame
	local half: vector = self.Size / 2
	local middle: vector = at.Position
	local reach: number = vector.magnitude(half)

	for _, player in Players:GetPlayers() do
		local b: {any} = body_box(player)

		if b == nil then
			continue
		end

		local b_at: CFrame = b.at

		if vector.magnitude(middle - b_at.Position) <= b.reach + reach and boxes_overlap(at, half, b_at, b.half) then
			table.insert(out, player)
		end
	end

	return out
end

local function BasePart_entered(self, heard, life)
	local h: {any} = {heard = heard, inside = {}, live = true}
	local part = self
	local mine: {any}? = part_hearers[part]

	if mine ~= nil then
		table.insert(mine, h)
	else
		part_hearers[part] = {h}

		part.Destroying:Connect(rivet_thread("`on` at rivet/parts.rivet:380", @native function()
			for _, x: {any} in table.clone(part_hearers[part] or {}) do
				drop_hearer(part, x)
			end
		end, true))
	end

	life:Connect(rivet_thread("`on` at rivet/parts.rivet:387", function()
		drop_hearer(part, h)
	end, true))

	if parts_beat == nil then
		local b = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
		parts_beat = b

		rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at rivet/parts.rivet:395", @native function(dt: number)
			parts_frame(dt)
		end, true)), b)
	end
end

local function language_of_locale(locale: string)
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

local function plural_of(n: number, language: number)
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

local function ordinal_plural_of(n: number, language: number)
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

local function decimal_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return "."
	else
		return ","
	end
end

local function group_sign(language: number)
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

local function grouping(language: number)
	if language == 0 or language == 5 or language == 14 or language == 18 or language == 22 or language == 24 or language == 29 or language == 32 or language == 39 or language == 40 then
		return 3, 3, 5
	elseif language == 2 or language == 21 then
		return 3, 2, 4
	else
		return 3, 3, 4
	end
end

local function list_two(language: number)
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

local function list_more(language: number)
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

local function list_last(language: number)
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

local function ordinal_parts(place: number, language: number)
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

local function suffix(step: number)
	if step == 1 then
		return "K"
	elseif step == 2 then
		return "M"
	elseif step == 3 then
		return "B"
	elseif step == 4 then
		return "T"
	elseif step == 5 then
		return "Qd"
	elseif step == 6 then
		return "Qn"
	elseif step == 7 then
		return "Sx"
	elseif step == 8 then
		return "Sp"
	elseif step == 9 then
		return "Oc"
	elseif step == 10 then
		return "No"
	else
		return "Dc"
	end
end

@native local function commas(digits: string, language: number)
	local first: number, rest: number, least: number = grouping(language)
	local size: number = string.len(digits)

	if size < least then
		return digits
	end

	local sign: string = group_sign(language)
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
	local _11 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _11[1], _11[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else decimal_sign(language) .. string.sub(part, 2)
	return sign .. commas(whole, language) .. fraction
end

@native local function short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _12 = math.floor(math.abs(n))
	if _12 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _12)
	local sign: string = if n <= -1 then "-" else ""
	local size: number = string.len(digits)

	if size <= 3 then
		return sign .. digits
	end

	local step: number = math.min((size - 1) // 3, 11)
	local head: number = size - step * 3
	local shown: string = string.sub(digits, 1, math.max(head, 3))
	local after: string = string.sub(shown, head + 1)

	while string.sub(after, -1) == "0" do
		after = string.sub(after, 1, -2)
	end

	local point: string = if after == "" then "" else decimal_sign(language) .. after
	return sign .. string.sub(shown, 1, head) .. point .. suffix(step)
end

local function count(n: number, one__: string, many: string?, language: number)
	if plural_of(n, language) == 1 then
		return grouped(n, 0, language) .. " " .. one__
	end

	return grouped(n, 0, language) .. " " .. (many or one__ .. "s")
end

local function plural(n: number, language: number)
	return plural_of(n, language)
end

local function ordinal(n: number, language: number)
	local number: string = grouped(n, 0, language)
	local _13 = rivet_tuple(2, ordinal_parts(ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _13[1], _13[2]
	return before .. number .. after
end

local function listed(names: {any}, language: number)
	local names_len: number = #names

	if names_len == 0 then
		return ""
	end

	if names_len == 1 then
		return names[1]
	end

	if names_len == 2 then
		return names[1] .. list_two(language) .. names[2]
	end

	return table.concat(rivet_sub_list(names, 1, names_len - 1), list_more(language)) .. list_last(language) .. names[names_len]
end

local function language_of(player)
	return language_of_locale(player.LocaleId) or 13
end

@native local function pick(items: {any}, chance_, roll: number)
	local all: number = 0

	for _, item in items do
		all = all + chance_(item)
	end

	local left: number = roll * all

	for _, item in items do
		left = left - chance_(item)

		if left < 0 then
			return item
		end
	end

	local items_len: number = #items

	if items_len == 0 then
		return nil
	end

	return items[items_len]
end

@native local function Bird_coins(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 8
	elseif self == 2 then
		return 60
	elseif self == 3 then
		return 900
	else
		return 25000
	end
end

local function Bird_base_chance(self: number)
	if self == 0 then
		return 7000
	elseif self == 1 then
		return 2300
	elseif self == 2 then
		return 600
	elseif self == 3 then
		return 90
	else
		return 10
	end
end

@native local function Bird_rare(self: number)
	return self == 2 or self == 3 or self == 4
end

local START: vector = Vector3.new(0, 3, 40)

@native local function chance(bird: number, warmth: number)
	local lift: number = 1.5 ^ warmth

	if bird == 0 then
		local _14 = {0, 1, 2, 3, 4}
		local _15 = {}
		local _16 = 0

		for _, b: number in _14 do
			if b ~= 0 then
				_16 += 1
				_15[_16] = b
			end
		end

		local _17 = _15
		local _18 = table.create(#_17)

		for _19, b: number in _17 do
			_18[_19] = chance(b, warmth)
		end

		local rarer: {any} = _18
		local taken: number = 0

		for _, c: number in rarer do
			taken += c
		end

		return math.max(10000 - taken, 1000)
	end

	return if Bird_rare(bird) then Bird_base_chance(bird) * lift else Bird_base_chance(bird)
end

@native local function hatch_of(roll: number, warmth: number)
	local function _20(b: number)
		return chance(b, warmth)
	end

	return pick({0, 1, 2, 3, 4}, _20, roll) or 0
end

@native local function odds(bird: number, warmth: number)
	local all: number = 0

	for b: number = 0, 4 do
		all = all + chance(b, warmth)
	end

	local _21 = math.round(all / chance(bird, warmth))
	if _21 * 0 ~= 0 then rivet_whole("math.round") end
	return _21
end

local function basket_holds(size: number)
	return 3 + size * 2
end

local function basket_price(size: number)
	local _22 = math.round(50 * 6 ^ size)
	if _22 * 0 ~= 0 then rivet_whole("math.round") end
	return _22
end

local function warmth_price(warmth: number)
	local _23 = math.round(200 * 8 ^ warmth)
	if _23 * 0 ~= 0 then rivet_whole("math.round") end
	return _23
end

@native local function income(birds: {any})
	local coins: number = 0

	for bird: number, n: number in birds do
		coins = coins + Bird_coins(bird) * n
	end

	return coins
end

local GRASS: Color3 = Color3.fromRGB(110, 168, 72)
local STRAW: Color3 = Color3.fromRGB(222, 196, 120)
local WOOD: Color3 = Color3.fromRGB(122, 84, 52)
local SHELL: Color3 = Color3.fromRGB(250, 244, 228)
local EMBER: Color3 = Color3.fromRGB(240, 120, 40)
local PANEL: Color3 = Color3.fromRGB(28, 32, 30)
local LIGHT: Color3 = Color3.fromRGB(246, 242, 230)
local DIM: Color3 = Color3.fromRGB(160, 164, 150)
local GOLD: Color3 = Color3.fromRGB(255, 206, 84)

local function bird_colour(bird: number)
	if bird == 0 then
		return Color3.fromRGB(176, 136, 96)
	elseif bird == 1 then
		return Color3.fromRGB(236, 236, 236)
	elseif bird == 2 then
		return Color3.fromRGB(150, 110, 200)
	elseif bird == 3 then
		return Color3.fromRGB(40, 170, 190)
	else
		return Color3.fromRGB(255, 96, 40)
	end
end

local function Say_text(self: {any}, language: number)
	if language == 40 then
		return Say_text_in_Spanish(self)
	else
		return Say_text_in_English(self)
	end
end

function Say_text_in_English(self: {any})
	local _24 = self[1]

	if _24 == "Full" then
		local holds = self[2]
		return `Your basket holds {rivet_rich(count(holds, "egg", nil, 13))}: hatch them at the incubator`
	elseif _24 == "Empty" then
		return "Your basket is empty: pick up eggs on the meadow"
	elseif _24 == "Hatched" then
		local got = self[2]
		return `You hatched {rivet_rich(listed(hatched(got), 13))}`
	elseif _24 == "RareHatch" then
		local who, bird, odds_ = self[2], self[3], self[4]
		return `<b>{rivet_rich(who)}</b> hatched <font color="{rivet_hex(bird_colour(bird))}">{rivet_rich(one(bird))}</font>, 1 in {rivet_rich(grouped(odds_, 0, 13))}`
	elseif _24 == "BasketCosts" then
		local price = self[2]
		return `A bigger basket costs <b>{rivet_rich(short(price, 13))}</b> coins`
	elseif _24 == "BiggerBasket" then
		local holds = self[2]
		return `Your basket holds <b>{rivet_rich(count(holds, "egg", nil, 13))}</b> now`
	elseif _24 == "WarmthCosts" then
		local price = self[2]
		return `More warmth costs <b>{rivet_rich(short(price, 13))}</b> coins`
	elseif _24 == "Warmer" then
		local warmth = self[2]
		return `The incubator is warmer: warmth <b>{warmth}</b>`
	elseif _24 == "Coins" then
		local coins, income_ = self[2], self[3]
		return `<b>{rivet_rich(short(coins, 13))}</b> coins <font color="{rivet_hex(DIM)}">+{rivet_rich(grouped(income_, 0, 13))} a second</font>`
	elseif _24 == "Basket" then
		local eggs, holds = self[2], self[3]
		return `Basket: {rivet_rich(count(eggs, "egg", nil, 13))} of {holds}`
	elseif _24 == "Odds" then
		local bird, held, odds_ = self[2], self[3], self[4]
		return `<font color="{rivet_hex(bird_colour(bird))}"><b>{rivet_rich(counted(bird, held))}</b></font> <font color="{rivet_hex(DIM)}">1 in {rivet_rich(grouped(odds_, 0, 13))}</font>`
	elseif _24 == "Prices" then
		local basket, warmth = self[2], self[3]
		return `Basket <b>{rivet_rich(short(basket, 13))}</b>, warmth <b>{rivet_rich(short(warmth, 13))}</b>`
	elseif _24 == "YourFlock" then
		return "Your flock"
	elseif _24 == "HowTo" then
		return "Hatch, or buy, where you stand"
	elseif _24 == "RareHatches" then
		return "Rare hatches"
	elseif _24 == "Richest" then
		return "Richest flocks"
	else
		local place, name, coins = self[2], self[3], self[4]
		return `{rivet_rich(ordinal(place, 13))} <b>{rivet_rich(name)}</b> {rivet_rich(short(coins, 13))}`
	end
end

local function Sign_text(self: number, language: number)
	if language == 40 then
		return Sign_text_in_Spanish(self)
	else
		return Sign_text_in_English(self)
	end
end

function Sign_text_in_English(self: number)
	if self == 0 then
		return "<b>Incubator</b>"
	elseif self == 1 then
		return "<b>Baskets</b><br/>each holds two more"
	else
		return "<b>Hearth</b><br/>rare birds hatch more"
	end
end

function counted(bird: number, n: number)
	if bird == 0 then
		return count(n, "Sparrow", nil, 13)
	elseif bird == 1 then
		return count(n, "Goose", "Geese", 13)
	elseif bird == 2 then
		return count(n, "Owl", nil, 13)
	elseif bird == 3 then
		return count(n, "Peacock", nil, 13)
	else
		return count(n, "Phoenix", "Phoenixes", 13)
	end
end

function one(bird: number)
	if bird == 0 then
		return "a Sparrow"
	elseif bird == 1 then
		return "a Goose"
	elseif bird == 2 then
		return "an Owl"
	elseif bird == 3 then
		return "a Peacock"
	else
		return "a Phoenix"
	end
end

function hatched(got: {any})
	local _25 = {0, 1, 2, 3, 4}
	local _26 = {}
	local _27 = 0

	for _, b: number in _25 do
		if (got[b] or 0) > 0 then
			_27 += 1
			_26[_27] = b
		end
	end

	local _28 = _26
	local _29 = table.create(#_28)

	for _30, b: number in _28 do
		_29[_30] = counted(b, got[b] or 0)
	end

	return _29
end

function Say_text_in_Spanish(self: {any})
	local _31 = self[1]

	if _31 == "Full" then
		local holds = self[2]
		return `Tu cesta lleva {rivet_rich(count(holds, "huevo", "huevos", 40))}: incúbalos en la incubadora`
	elseif _31 == "Empty" then
		return "Tu cesta está vacía: recoge huevos en el prado"
	elseif _31 == "Hatched" then
		local got = self[2]
		return `Incubaste {rivet_rich(listed(hatched_(got), 40))}`
	elseif _31 == "RareHatch" then
		local who, bird, odds_ = self[2], self[3], self[4]
		return `<b>{rivet_rich(who)}</b> incubó <font color="{rivet_hex(bird_colour(bird))}">{rivet_rich(one_(bird))}</font>, 1 de cada {rivet_rich(grouped(odds_, 0, 40))}`
	elseif _31 == "BasketCosts" then
		local price = self[2]
		return `Una cesta más grande cuesta <b>{rivet_rich(short(price, 40))}</b> monedas`
	elseif _31 == "BiggerBasket" then
		local holds = self[2]
		return `Tu cesta lleva <b>{rivet_rich(count(holds, "huevo", "huevos", 40))}</b> ahora`
	elseif _31 == "WarmthCosts" then
		local price = self[2]
		return `Más calor cuesta <b>{rivet_rich(short(price, 40))}</b> monedas`
	elseif _31 == "Warmer" then
		local warmth = self[2]
		return `La incubadora está más caliente: calor <b>{warmth}</b>`
	elseif _31 == "Coins" then
		local coins, income_ = self[2], self[3]
		return `<b>{rivet_rich(short(coins, 40))}</b> monedas <font color="{rivet_hex(DIM)}">+{rivet_rich(grouped(income_, 0, 40))} por segundo</font>`
	elseif _31 == "Basket" then
		local eggs, holds = self[2], self[3]
		return `Cesta: {rivet_rich(count(eggs, "huevo", "huevos", 40))} de {holds}`
	elseif _31 == "Odds" then
		local bird, held, odds_ = self[2], self[3], self[4]
		return `<font color="{rivet_hex(bird_colour(bird))}"><b>{rivet_rich(counted_(bird, held))}</b></font> <font color="{rivet_hex(DIM)}">1 de cada {rivet_rich(grouped(odds_, 0, 40))}</font>`
	elseif _31 == "Prices" then
		local basket, warmth = self[2], self[3]
		return `Cesta <b>{rivet_rich(short(basket, 40))}</b>, calor <b>{rivet_rich(short(warmth, 40))}</b>`
	elseif _31 == "YourFlock" then
		return "Tu bandada"
	elseif _31 == "HowTo" then
		return "Incuba o compra donde estés"
	elseif _31 == "RareHatches" then
		return "Nacimientos raros"
	elseif _31 == "Richest" then
		return "Bandadas más ricas"
	else
		local place, name, coins = self[2], self[3], self[4]
		return `{rivet_rich(ordinal(place, 40))} <b>{rivet_rich(name)}</b> {rivet_rich(short(coins, 40))}`
	end
end

function Sign_text_in_Spanish(self: number)
	if self == 0 then
		return "<b>Incubadora</b>"
	elseif self == 1 then
		return "<b>Cestas</b><br/>cada una lleva dos más"
	else
		return "<b>Hogar</b><br/>los pájaros raros nacen más"
	end
end

function counted_(bird: number, n: number)
	if bird == 0 then
		return count(n, "Gorrión", "Gorriones", 40)
	elseif bird == 1 then
		return count(n, "Ganso", "Gansos", 40)
	elseif bird == 2 then
		return count(n, "Búho", "Búhos", 40)
	elseif bird == 3 then
		return count(n, "Pavo real", "Pavos reales", 40)
	else
		return count(n, "Fénix", "Fénix", 40)
	end
end

function one_(bird: number)
	if bird == 0 then
		return "un Gorrión"
	elseif bird == 1 then
		return "un Ganso"
	elseif bird == 2 then
		return "un Búho"
	elseif bird == 3 then
		return "un Pavo real"
	else
		return "un Fénix"
	end
end

function hatched_(got: {any})
	local _32 = {0, 1, 2, 3, 4}
	local _33 = {}
	local _34 = 0

	for _, b: number in _32 do
		if (got[b] or 0) > 0 then
			_34 += 1
			_33[_34] = b
		end
	end

	local _35 = _33
	local _36 = table.create(#_35)

	for _37, b: number in _35 do
		_36[_37] = counted_(b, got[b] or 0)
	end

	return _36
end

Flock.loaded:Connect(rivet_thread("`on` at flock.rivet:6", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _38 = Instance.new("Folder")
		_38.Name = "leaderstats"
		_38.Parent = rivet_player
		rivet_board = _38
	end

	do
		local _39 = Instance.new("IntValue")
		_39.Name = "Coins"

		local function _40()
			_39.Value = rivet_it.coins
		end

		rivet_follow(_39, _40, rivet_shows[6])
		_39.Parent = rivet_board
	end
end, true))

local feed: {any} = {}
rivet_syncs[1] = rivet_sync(function() return feed end, function(v) remote_synced_feed:FireAllClients(rivet_pack.synced_feed(v)) end, function(p, v) remote_synced_feed:FireClient(p, rivet_pack.synced_feed(v)) end)
local board: {any} = {}
rivet_syncs[2] = rivet_sync(function() return board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

@native local function tell_all(line: {any})
	table.insert(feed, line)
	rivet_synced(1)

	if #feed > 5 then
		rivet_list_remove(feed, 1)
		rivet_synced(1)
	end
end

local _41 = rivet_thread("`entered` at flock.rivet:35", function(player, stay)
	local _42 = rivet_thread("`every` at flock.rivet:36", function()
		local flock: {any} = Flock.saves[player]

		if flock == nil then
			return
		end

		flock.coins += income(flock.birds)
		rivet_show(rivet_shows[6])
		rivet_dirty(Flock, flock)
	end, true)

	every(1, _42, stay)
end, true)

Players_entered(Players, _41, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

local _43 = rivet_thread("`every` at flock.rivet:42", @native function()
	local _44 = Players_playing(Players)

	local function _45(p)
		local _46 = p.DisplayName
		local _48
		local it_: {any}? = Flock.saves[p]

		if it_ ~= nil then
			_48 = it_.coins
		else
			_48 = nil
		end

		local _47 = _48

		if _47 == nil then
			_47 = 0
		end

		return {name = _46, coins = _47}
	end

	local _49 = _45
	local _50 = table.create(#_44)

	for _51, _52 in _44 do
		_50[_51] = _49(_52)
	end

	local rows: {any} = _50

	local function _53(a: {any}, b: {any})
		return a.coins > b.coins
	end

	rivet_sort(rows, _53)
	rivet_synced(2)

	while #rows > 5 do
		table.remove(rows)
		rivet_synced(2)
	end

	board = rows
	rivet_synced(2)
end, true)

every(1, _43, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
local INCUBATOR_AT: vector = Vector3.new(0, 3, -30)
local STALL_AT: vector = Vector3.new(-34, 3, 0)
local HEARTH_AT: vector = Vector3.new(34, 3, 0)

local function area(name: string, at: vector, parent)
	local _54 = Instance.new("Part")
	_54.Name = name
	_54.Size = Vector3.new(12, 6, 10)
	_54.CFrame = CFrame.new(at)
	_54.Transparency = 1
	_54.Anchored = true
	_54.CanCollide = false
	_54.CanQuery = false
	_54.CanTouch = false
	_54.Parent = parent
	return _54
end

local function board_over(says: number, at: vector, parent)
	local _55 = Instance.new("Part")
	_55.Name = "Sign"
	_55.Size = Vector3.new(10, 3, 0.4)
	_55.CFrame = CFrame.new(at + Vector3.new(0, 7, -5))
	_55.Color = WOOD
	_55.Material = Enum.Material.Wood
	_55.Anchored = true
	_55.Parent = parent
	rivet_tag(_55, "Board", "says", rivet_names_Sign[says + 1])
end

local function build_meadow()
	local it__ = workspace:FindFirstChild("Baseplate")

	if it__ ~= nil then
		it__:Destroy()
	end

	Lighting.ClockTime = 15
	local meadow = Instance.new("Model")
	meadow.Name = "Hatchery"

	do
		do
			local _56 = Instance.new("Part")
			_56.Name = "Meadow"
			_56.Size = Vector3.new(160, 2, 160)
			_56.CFrame = CFrame.new(0, -1, 0)
			_56.Color = GRASS
			_56.Material = Enum.Material.Grass
			_56.Anchored = true
			_56.Parent = meadow
		end

		do
			local _57 = Instance.new("SpawnLocation")
			_57.Name = "Start"
			_57.Size = Vector3.new(10, 1, 10)
			_57.CFrame = CFrame.new(START + Vector3.new(0, -2.5, 0))
			_57.Color = STRAW
			_57.Material = Enum.Material.Fabric
			_57.Anchored = true
			_57.Neutral = true
			_57.Parent = meadow
		end

		do
			local _58 = Instance.new("Part")
			_58.Name = "Nest box"
			_58.Size = Vector3.new(8, 3, 4)
			_58.CFrame = CFrame.new(INCUBATOR_AT + Vector3.new(0, -1.5, -4))
			_58.Color = STRAW
			_58.Material = Enum.Material.Fabric
			_58.Anchored = true
			_58.Parent = meadow
		end

		do
			local _59 = Instance.new("Part")
			_59.Name = "Counter"
			_59.Size = Vector3.new(8, 3, 2)
			_59.CFrame = CFrame.new(STALL_AT + Vector3.new(0, -1.5, -5))
			_59.Color = WOOD
			_59.Material = Enum.Material.Wood
			_59.Anchored = true
			_59.Parent = meadow
		end

		do
			local _60 = Instance.new("Part")
			_60.Name = "Fire"
			_60.Size = Vector3.new(4, 2, 4)
			_60.CFrame = CFrame.new(HEARTH_AT + Vector3.new(0, -2, -4))
			_60.Color = EMBER
			_60.Material = Enum.Material.Neon
			_60.Anchored = true
			_60.Parent = meadow
		end
	end

	meadow.Parent = workspace
	board_over(0, INCUBATOR_AT, meadow)
	board_over(1, STALL_AT, meadow)
	board_over(2, HEARTH_AT, meadow)
	rivet_tag(area("Incubator", INCUBATOR_AT, meadow), "Incubator")
	rivet_tag(area("Stall", STALL_AT, meadow), "Stall")
	rivet_tag(area("Hearth", HEARTH_AT, meadow), "Hearth")
end

local laid: number = 0

@native local function lay(at: vector)
	laid += 1
	local _61 = Instance.new("Part")
	_61.Name = "Egg"
	_61.Shape = Enum.PartType.Ball
	_61.Size = Vector3.new(1.6, 2, 1.6)
	_61.CFrame = CFrame.new(at)
	_61.Color = SHELL
	_61.Material = Enum.Material.SmoothPlastic
	_61.Anchored = true
	_61.CanCollide = false
	_61.Parent = workspace
	return rivet_tag(_61, "Egg")
end

local function lay_somewhere()
	local z: number = if math.random() < 0.5 then math.random(-70, -45) else math.random(54, 70)
	lay(Vector3.new(math.random(-60, 60), 1, z))
end

local _62 = rivet_thread("`every` at meadow.rivet:150", function()
	if laid < 14 then
		lay_somewhere()
	end
end, true)

every(1.5, _62, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

rivet_tag_signal("Egg", "Part", true):Connect(rivet_thread("`on` at meadow.rivet:156", function(egg)
	local _63 = rivet_thread("`entered` at meadow.rivet:157", function(player)
		local flock: {any} = Flock.saves[player]

		if flock == nil then
			return
		end

		local holds: number = basket_holds(flock.basket)
		local flock_eggs: number = flock.eggs

		if flock_eggs >= holds then
			remote_tell:FireClient(player, Say_text({"Full", holds}, language_of(player)))
			return
		end

		flock.eggs = flock_eggs + 1
		rivet_dirty(Flock, flock)
		laid -= 1
		egg:Destroy()
	end, true)

	BasePart_entered(egg, _63, rivet_life(egg))
end, true))

@native local function hatch(player, flock: {any}, roll)
	local flock_eggs_: number = flock.eggs

	if flock_eggs_ == 0 then
		remote_tell:FireClient(player, Say_text(Say_Empty, language_of(player)))
		return
	end

	local got: {any} = {}

	for _ = 1, flock_eggs_ do
		local bird: number = hatch_of(roll(), flock.warmth)
		got[bird] = (got[bird] or 0) + 1
		rivet_dirty(Flock)
		local flock_birds: {any} = flock.birds
		flock_birds[bird] = (flock_birds[bird] or 0) + 1
		rivet_dirty(Flock, flock)

		if Bird_rare(bird) then
			tell_all({"RareHatch", player.DisplayName, bird, odds(bird, flock.warmth)})
		end
	end

	flock.eggs = 0
	rivet_dirty(Flock, flock)
	remote_tell:FireClient(player, Say_text({"Hatched", got}, language_of(player)))
end

local function buy_basket(player, flock: {any})
	local price: number = basket_price(flock.basket)
	local flock_coins: number = flock.coins

	if flock_coins < price then
		remote_tell:FireClient(player, Say_text({"BasketCosts", price}, language_of(player)))
		return
	end

	flock.coins = flock_coins - price
	rivet_show(rivet_shows[6])
	rivet_dirty(Flock, flock)
	flock.basket += 1
	rivet_dirty(Flock, flock)
	remote_tell:FireClient(player, Say_text({"BiggerBasket", basket_holds(flock.basket)}, language_of(player)))
end

local function buy_warmth(player, flock: {any})
	local price: number = warmth_price(flock.warmth)
	local flock_coins_: number = flock.coins

	if flock_coins_ < price then
		remote_tell:FireClient(player, Say_text({"WarmthCosts", price}, language_of(player)))
		return
	end

	flock.coins = flock_coins_ - price
	rivet_show(rivet_shows[6])
	rivet_dirty(Flock, flock)
	local flock_warmth: number = flock.warmth + 1
	flock.warmth = flock_warmth
	rivet_dirty(Flock, flock)
	remote_tell:FireClient(player, Say_text({"Warmer", flock_warmth}, language_of(player)))
end

local function stands_in(player, area_)
	return table.find(BasePart_players(area_), player) ~= nil
end

input_Hands.work.Pressed:Connect(rivet_thread("`on` at meadow.rivet:226", @native function(player)
	local flock: {any} = Flock.saves[player]

	if flock == nil then
		return
	end

	for _, incubator in rivet_tagged("Incubator", "Part") do
		if stands_in(player, incubator) then
			local function _64()
				return math.random()
			end

			hatch(player, flock, _64)
			return
		end
	end

	for _, stall in rivet_tagged("Stall", "Part") do
		if stands_in(player, stall) then
			buy_basket(player, flock)
			return
		end
	end

	for _, hearth in rivet_tagged("Hearth", "Part") do
		if stands_in(player, hearth) then
			buy_warmth(player, flock)
			return
		end
	end
end, true, nil, 1))

local function put(player, at: vector)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	body:PivotTo(CFrame.new(at))
end

build_meadow()
rivet_saved_start({Flock})

return {
	["rules"] = {
		chance = chance,
		hatch_of = hatch_of,
		odds = odds,
		basket_holds = basket_holds,
		basket_price = basket_price,
		warmth_price = warmth_price,
		income = income,
		Bird = {
			Sparrow = 0,
			Goose = 1,
			Owl = 2,
			Peacock = 3,
			Phoenix = 4,
			coins = Bird_coins,
			base_chance = Bird_base_chance,
			rare = Bird_rare,
		},
	},
	["look"] = {
		bird_colour = bird_colour,
	},
	["say"] = {
		Say = {
			text = Say_text,
			text_in_English = Say_text_in_English,
			text_in_Spanish = Say_text_in_Spanish,
		},
		Sign = {
			Incubator = 0,
			Baskets = 1,
			Hearth = 2,
			text = Sign_text,
			text_in_English = Sign_text_in_English,
			text_in_Spanish = Sign_text_in_Spanish,
		},
	},
	["flock"] = {
		tell_all = tell_all,
	},
	["meadow"] = {
		build_meadow = build_meadow,
		hatch = hatch,
		put = put,
	},
}
