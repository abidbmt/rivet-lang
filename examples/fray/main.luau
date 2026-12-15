--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_trace, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2648 2387 2658 0 2744 2373 2757 0 2857 3075 2869 15 2870 32 2871 15 2873 45 2874 59 2875 72 2876 86 2878 100 2879 107 2880 108 2881 107 2882 109 2883 107 2884 110 2885 107 2886 111 2887 107 2888 100 2891 116 2892 117 2893 116 2894 118 2895 116 2896 119 2897 116 2898 120 2899 116 2900 100 2902 175 2903 176 2904 177 2905 176 2906 178 2909 175 2911 188 2912 189 2913 188 2915 193 2916 194 2917 195 2918 194 2920 200 2921 201 2922 200 2924 205 2925 206 2926 205 2928 217 2929 218 2930 219 2933 220 2934 221 2935 222 2936 223 2937 224 2938 223 2940 230 2941 231 2944 232 2947 235 2948 237 2951 239 2952 240 2953 241 2956 244 2957 245 2960 248 2961 249 2962 250 2965 253 2966 250 2967 235 2969 259 2970 260 2971 259 2973 271 2974 272 2975 273 2978 276 2981 278 2982 276 2984 287 2985 288 2986 287 2988 296 2989 297 2990 296 2992 301 2993 302 2994 301 2996 306 2997 307 2998 308 2999 307 3001 320 3002 321 3003 322 3004 323 3006 325 3007 326 3008 328 3009 326 3011 338 3012 339 3015 341 3018 343 3019 344 3020 343 3021 346 3022 343 3023 347 3024 343 3025 339 3027 352 3028 353 3029 354 3032 357 3033 358 3034 357 3035 359 3038 354 3040 375 3041 376 3045 377 3046 376 3047 378 3048 376 3049 375 3051 411 3052 412 3053 414 3056 415 3057 416 3058 417 3059 418 3064 423 3065 418 3067 519 3068 520 3069 521 3070 522 3071 523 3072 524 3073 525 3074 526 3075 527 3076 528 3077 529 3078 530 3079 531 3080 532 3081 533 3082 534 3084 536 3085 537 3086 538 3087 537 3088 539 3089 537 3090 536 3092 543 3093 544 3094 545 3095 544 3096 546 3097 544 3098 543 3100 552 3101 557 3102 558 3103 557 3104 559 3105 557 3106 552 3109 565 3110 566 3111 565 3112 567 3113 565 3114 552 3116 580 3117 584 3119 593 3120 594 3122 596 3123 597 3124 598 3127 601 3128 602 3129 603 3130 604 3131 605 3134 608 3135 609 3136 610 3137 611 3140 614 3141 611 3143 617 3145 620 3146 621 3147 622 3149 624 3150 625 3151 626 3155 630 3156 626 3158 634 3159 635 3160 636 3161 637 3165 641 3166 637 3168 646 3169 647 3174 648 3175 649 3176 650 3177 651 3179 653 3185 658 3186 659 3187 660 3190 663 3193 666 3194 667 3195 668 3196 669 3198 671 3199 672 3203 676 3204 672 3206 680 3207 681 3208 682 3210 684 3211 685 3213 686 3214 687 3217 688 3220 690 3221 691 3224 695 3225 696 3227 698 3231 702 3232 698 3234 706 3235 707 3236 708 3237 709 3238 710 3239 709 3241 714 3242 715 3243 714 3245 718 3246 719 3250 720 3252 721 3253 722 3254 723 3255 724 3256 725 3257 726 3258 720 3261 729 3263 730 3267 731 3268 732 3269 733 3270 734 3271 735 3272 736 3273 737 3274 730 3279 741 3281 742 3285 743 3286 744 3287 745 3288 746 3289 747 3290 748 3291 742 3294 751 3298 752 3299 753 3300 754 3301 755 3302 756 3303 757 3304 751 3309 761 3311 762 3313 763 3314 764 3315 765 3316 766 3317 767 3318 768 3319 769 3320 770 3321 762 3324 773 3326 774 3332 778 3334 779 3335 780 3336 781 3337 782 3338 783 3339 784 3340 785 3341 778 3344 788 3346 789 3347 790 3348 791 3349 792 3350 793 3351 794 3352 788 3356 719 3360 799 3361 800 3365 801 3367 802 3368 803 3369 804 3370 805 3371 806 3372 807 3373 801 3376 810 3378 811 3379 812 3380 813 3381 814 3382 815 3383 816 3384 817 3385 810 3389 800 3390 810 3392 918 3393 919 3394 918 3396 932 3397 933 3400 934 3401 933 3402 935 3403 933 3404 936 3405 933 3406 937 3407 933 3408 938 3409 933 3410 939 3411 933 3412 932 3414 973 3415 974 3428 973 3430 983 3431 984 3432 983 3434 987 3435 988 3436 987 3438 992 3439 993 3441 995 3442 996 3445 997 3448 1000 3449 1001 3450 1000 3452 1004 3453 1005 3456 1011 3457 1012 3459 1014 3460 1015 3462 1017 3463 1018 3465 1020 3470 1023 3477 1024 3478 1025 3480 1027 3491 1033 3492 1034 3493 1035 3496 1038 3497 1039 3498 1040 3500 1042 3501 1043 3503 1045 3504 1046 3505 1047 3509 1051 3510 1047 3512 1055 3521 1056 3522 1057 3523 1056 3524 1059 3526 1056 3527 1055 3529 1066 3530 1067 3532 1069 3533 1070 3536 1069 3538 1073 3539 1074 3540 1075 3543 1078 3553 1079 3554 1080 3557 1083 3558 1085 3561 1086 3563 1088 3564 1089 3565 1090 3572 1096 3573 1097 3574 1098 3578 1099 3581 1100 3585 1101 3588 1102 3589 1104 3592 1105 3593 1106 3599 1108 3600 1109 3601 1111 3605 1112 3612 1127 3614 1134 3623 1135 3661 1137 3666 1138 3667 1137 3669 1139 3670 1137 3672 1140 3673 1137 3675 1141 3676 1137 3677 1142 3678 1137 3681 1145 3682 1146 3685 1150 3686 1151 3689 1152 3690 1151 3691 1153 3692 1151 3693 1154 3694 1151 3695 1155 3696 1151 3697 1156 3698 1151 3699 1157 3700 1151 3701 1150 3703 1161 3712 1162 3713 1163 3716 1167 3725 1168 3730 1169 3731 1168 3732 1170 3733 1168 3734 1167 3736 1174 3745 1175 3746 1176 3747 1177 3748 1178 3749 1179 3750 1180 3751 1181 3752 1182 3753 1183 3756 1186 3765 1187 3766 1188 3769 1191 3770 1192 3771 1193 3772 1194 3773 1195 3774 1196 3775 1195 3777 1200 3786 1201 3787 1203 3790 1205 3791 1207 3795 1209 3796 1210 3799 1213 3800 1214 3801 1213 3802 1217 3803 1218 3806 1222 3807 1223 3808 1224 3809 1223 3810 1226 3811 1223 3812 1205 3813 1230 3817 1232 3818 1233 3819 1232 3820 1237 3821 1238 3824 1241 3825 1242 3826 1243 3827 1242 3828 1245 3829 1242 3830 1205 3831 1249 3835 1251 3836 1252 3837 1251 3838 1254 3839 1251 3840 1205 3842 1258 3846 1259 3847 1258 3848 1260 3849 1258 3850 1261 3851 1258 3852 1205 3853 1201 3855 1268 3864 1269 3865 1270 3868 1273 3869 1274 3871 1276 3872 1277 3876 1281 3885 1282 3886 1284 3892 1286 3893 1287 3898 1293 3899 1294 3900 1295 3904 1299 3913 1300 3914 1301 3915 1302 3916 1303 3919 1306 3936 1307 3937 1308 3938 1309 3940 1311 3941 1312 3942 1313 3945 1316 3947 1318 3948 1319 3949 1320 3950 1321 3952 1323 3953 1324 3956 1327 3960 1332 3977 1333 3983 1335 3984 1336 3985 1337 3990 1341 3991 1342 3998 1344 3999 1345 4000 1346 4003 1349 4004 1350 4006 1353 4007 1354 4008 1355 4013 1359 4018 1365 4021 1368 4023 1372 4032 1373 4041 1374 4042 1375 4044 1377 4045 1378 4046 1379 4049 1382 4050 1383 4051 1384 4053 1386 4054 1387 4059 1392 4060 1393 4062 1395 4063 1396 4064 1397 4069 1404 4078 1405 4083 1407 4084 1408 4086 1410 4087 1411 4088 1412 4089 1413 4092 1416 4093 1417 4094 1418 4099 1422 4100 1423 4103 1426 4104 1427 4109 1431 4110 1432 4115 1438 4118 1439 4119 1440 4121 1442 4125 1446 4126 1447 4129 1450 4130 1451 4131 1452 4135 1475 4137 1477 4138 1478 4144 1480 4145 1481 4148 1484 4149 1481 4151 1488 4160 1489 4164 1490 4165 1489 4167 1491 4168 1489 4170 1492 4171 1489 4173 1493 4174 1489 4175 1488 4177 1498 4178 1499 4185 1500 4190 1503 4197 1504 4198 1505 4201 1508 4206 1510 4209 1511 4218 1520 4227 1521 4228 1522 4229 1523 4231 1525 4232 1526 4233 1527 4236 1530 4238 1532 4239 1533 4240 1534 4244 1538 4245 1539 4248 1542 4255 1543 4256 1544 4259 1547 4261 1549 4262 1550 4263 1551 4269 1555 4270 1551 4272 1560 4281 1561 4283 1563 4284 1564 4285 1565 4288 1568 4293 1570 4294 1571 4295 1572 4297 1574 4298 1575 4304 1582 4305 1575 4307 1587 4324 1588 4325 1589 4326 1590 4327 1592 4330 1594 4331 1595 4333 1597 4336 1600 4339 1604 4340 1605 4341 1606 4344 1609 4347 1612 4348 1613 4351 1616 4352 1617 4355 1620 4357 1622 4358 1623 4361 1626 4366 1627 4367 1626 4368 1628 4369 1626 4370 1629 4371 1626 4372 1630 4373 1626 4375 1633 4376 1634 4379 1637 4380 1638 4381 1639 4382 1640 4386 1645 4395 1646 4396 1647 4398 1649 4399 1650 4402 1653 4405 1654 4407 1656 4411 1660 4428 1661 4430 1662 4431 1663 4432 1665 4435 1673 4436 1674 4440 1678 4449 1679 4454 1680 4455 1679 4456 1681 4457 1679 4458 1678 4460 1686 4469 1687 4471 1688 4477 1690 4481 1691 4482 1690 4483 1692 4484 1690 4486 1695 4487 1696 4488 1697 4489 1698 4490 1699 4491 1698 4493 1701 4494 1698 4495 1688 4497 1705 4498 1706 4499 1707 4500 1706 4502 1711 4511 1712 4512 1713 4513 1714 4514 1715 4515 1716 4516 1719 4519 1720 4520 1721 4524 1725 4526 1727 4527 1728 4528 1729 4531 1732 4532 1733 4533 1734 4535 1736 4536 1737 4540 1741 4542 1743 4543 1744 4546 1747 4547 1748 4548 1751 4550 1757 4551 1758 4552 1759 4556 1764 4557 1765 4559 1767 4566 1768 4567 1769 4570 1772 4571 1773 4574 1776 4575 1777 4582 1787 4583 1788 4584 1789 4587 1792 4588 1793 4589 1794 4591 1796 4592 1797 4593 1798 4594 1799 4599 2367 4601 2368 4603 2369 4606 2387 4616 2388 4628 2391 4641 2399 4642 2400 4645 2401 4650 2406 4703 2408 4716 2410 4717 2411 4721 2407 4724 2415 4746 2417 4752 2418 4754 2420 4757 2421 4761 2416 4764 2425 4765 2426 4766 2425 4768 2429 4769 2430 4770 2431 4773 2433 4778 2437 4787 2438 4790 2439 4791 2438 4792 2441 4793 2438 4794 2437 4796 2445 4805 2446 4806 2445 4808 2449 4810 2451 4811 2452 4812 2453 4813 2454 4814 2456 4834 2465 4835 2466 4836 2465 4838 2469 4839 2470 4845 2471 4851 2472 4857 2474 4858 2475 4861 2478 4862 2479 4863 2480 4864 2481 4865 2483 4866 2492 4867 2493 4869 2494 4871 2495 4874 2499 4875 2500 4882 2501 4888 2503 4889 2504 4890 2505 4891 2506 4892 2507 4895 2510 4897 2512 4898 2513 4899 2514 4902 2517 4905 2520 4906 2521 4907 2522 4913 2526 4914 2527 4920 2528 4926 2529 4929 2532 4930 2533 4933 2534 4937 2538 4938 2539 4941 2540 4944 2541 4945 2542 4947 2543 4949 2544 4952 2547 4955 2548 4958 2551 4961 2552 4965 2556 4971 2558 4974 2559 4977 2560 4980 2563 4983 2564 4988 2568 4989 2569 4992 2571 4993 2572 4999 2578 5000 2579 5002 2581 5003 2582 5009 2583 5015 2585 5019 2594 5025 2595 5026 2594 5028 2599 5029 2600 5030 2601 5032 2603 5033 2604 5046 2606 5047 2607 5049 2609 5053 2613 5054 2609 5056 2616 5057 2617 5063 2618 5065 2619 5066 2622 5068 2624 5075 2625 5076 2626 5078 2628 5079 2629 5085 2633 5086 2634 5089 2637 5090 2638 5096 2640 5097 2641 5102 2648 5103 2649 5105 2651 5106 2652 5107 2653 5108 2654 5109 2655 5110 2656 5112 2658 5119 2659 5124 2662 5125 2663 5127 2665 5134 2666 5135 2667 5136 2668 5137 2669 5140 2672 5141 2673 5143 2675 5146 2678 5149 2679 5152 2680 5154 2681 5158 2682 5166 2687 5168 2688 5171 2690 5172 2691 5173 2692 5176 2695 5178 2697 5179 2698 5180 2699 5181 2701 5190 2702 5191 2703 5197 2707 5201 2712 5202 2713 5203 2714 5204 2715 5206 2717 5207 2718 5232 2719 5236 2723 5237 2724 5238 2725 5241 2728 5246 2733 5247 2734 5256 2735 5257 2736 5258 2737 5263 2740 5264 2741 5267 2742 5268 2743 5272 2746 5273 2747 5274 2748 5280 2755 5281 2756 5282 2755 5284 2765 5285 2766 5286 2767 5287 2768 5288 2767 5290 2771 5291 2772 5293 2773 5295 2774 5298 2776 5299 2777 5302 2778 5304 2779 5324 2783 5326 2784 5327 2786 5329 2793 5331 2795 5332 2796 5335 2799 5336 2800 5337 2801 5343 2804 5344 2805 5345 2806 5351 2810 5352 2811 5355 2814 5356 2815 5357 2816 5359 2818 5360 2819 5366 2820 5372 2821 5374 2823 5375 2824 5380 2828 5382 2829 5384 2830 5386 2831 5388 2832 5389 2833 5390 2834 5393 2857 5394 2858 5407 2859 5408 2860 5409 2861 5410 2862 5411 2863 5412 2864 5413 2865 5414 2866 5415 2867 5416 2866 5418 2925 5419 2926 5420 2925 5422 2935 5423 2936 5424 2937 5425 2938 5428 2939 5431 2942 5434 2939 5436 2947 5437 2948 5438 2949 5441 2948 5443 2953 5444 2954 5445 2953 5447 3390 5448 3391 5450 3393 5451 3394 5454 3397 5455 3398 5456 3399 5460 0", {"moves.rivet", 0, "look.rivet", 516, "field.rivet", 548, "fighters.rivet", 850, "combat.rivet", 1117, "bots.rivet", 1454, "rivet/prelude.rivet", 1780, "draw.rivet", 1802, "rivet/note.rivet", 2303, "battle.rivet", 2317, "rivet/time.rivet", 2923, "screen.rivet", 2955, "main.rivet", 3386}, debug.info(1, "l") - 16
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

	rivet_trace = trace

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

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local rivet_value_none = {}
local rivet_value_weak = {__mode = "v"}

local rivet_value_up = setmetatable({}, {__mode = "k"})

local function rivet_value_key(v: any): any
	if v == nil then
		return rivet_value_none
	end

	local kind = type(v)

	if kind == "number" and v ~= v then
		return string.pack("<d", v)
	elseif kind == "vector" and v ~= v then
		return string.pack("<ddd", v.X, v.Y, v.Z)
	end

	return v
end

local function rivet_value_find(pool: any, made: any, ...: any): any
	local n = select("#", ...)

	local row = pool

	for i = 1, n do
		local key = rivet_value_key((select(i, ...)))

		local found = row[key]

		if found == nil then
			found = if i == n then made else setmetatable({}, rivet_value_weak)

			row[key] = found

			if row ~= pool then
				rivet_value_up[found] = row
			end
		end

		row = found
	end

	return row
end

local rivet_pool_Seen = setmetatable({}, rivet_value_weak)

@native local function rivet_make_Seen(v1: any, v2: any, v3: any): any
	local row = rivet_pool_Seen[v1]
	row = row and row[v2]
	local made = row and row[v3]

	if made == nil then
		made = rivet_value_find(rivet_pool_Seen, {turn = v1, far = v2, rise = v3}, v1, v2, v3)
	end

	return made
end

local rivet_pool_Wall = setmetatable({}, rivet_value_weak)

@native local function rivet_make_Wall(v1: any, v2: any): any
	local row = rivet_pool_Wall[v1]
	local made = row and row[v2]

	if made == nil then
		made = rivet_value_find(rivet_pool_Wall, {at = v1, size = v2}, v1, v2)
	end

	return made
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

local Fighter = rivet_entity("Fighter", {"side", "weapon", "player", "wire", "at", "face", "hp", "stamina", "rested", "stance", "combo", "combo_ended", "struck", "swept", "riposte", "dodge_ready", "queued", "queued_at", "push", "past", "attackers", "goal", "think_at", "calm_until", "skill", "walking", "last_by"})
local Fighter_side, Fighter_weapon, Fighter_player, Fighter_wire, Fighter_at, Fighter_face, Fighter_hp, Fighter_stamina, Fighter_rested, Fighter_stance, Fighter_combo, Fighter_combo_ended, Fighter_struck, Fighter_swept, Fighter_riposte, Fighter_dodge_ready, Fighter_queued, Fighter_queued_at, Fighter_push, Fighter_past, Fighter_attackers, Fighter_goal, Fighter_think_at, Fighter_calm_until, Fighter_skill, Fighter_walking, Fighter_last_by = Fighter.side, Fighter.weapon, Fighter.player, Fighter.wire, Fighter.at, Fighter.face, Fighter.hp, Fighter.stamina, Fighter.rested, Fighter.stance, Fighter.combo, Fighter.combo_ended, Fighter.struck, Fighter.swept, Fighter.riposte, Fighter.dodge_ready, Fighter.queued, Fighter.queued_at, Fighter.push, Fighter.past, Fighter.attackers, Fighter.goal, Fighter.think_at, Fighter.calm_until, Fighter.skill, Fighter.walking, Fighter.last_by

local function rivet_add_Fighter(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27)
	local free = Fighter[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Fighter[1] + 1
		Fighter[1] = s
	end

	Fighter[2] += 1
	local n = (Fighter[4][s] or 0) + 1
	Fighter[4][s] = n
	local h = s + n * 16777216
	Fighter[5][s] = h
	Fighter_side[s] = v1
	Fighter_weapon[s] = v2
	Fighter_player[s] = v3
	Fighter_wire[s] = v4
	Fighter_at[s] = v5
	Fighter_face[s] = v6
	Fighter_hp[s] = v7
	Fighter_stamina[s] = v8
	Fighter_rested[s] = v9
	Fighter_stance[s] = v10
	Fighter_combo[s] = v11
	Fighter_combo_ended[s] = v12
	Fighter_struck[s] = v13
	Fighter_swept[s] = v14
	Fighter_riposte[s] = v15
	Fighter_dodge_ready[s] = v16
	Fighter_queued[s] = v17
	Fighter_queued_at[s] = v18
	Fighter_push[s] = v19
	Fighter_past[s] = v20
	Fighter_attackers[s] = v21
	Fighter_goal[s] = v22
	Fighter_think_at[s] = v23
	Fighter_calm_until[s] = v24
	Fighter_skill[s] = v25
	Fighter_walking[s] = v26
	Fighter_last_by[s] = v27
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

local rivet_goes_Stance = {
	names = { "Ready", "Attacking", "Blocking", "Dodging", "Staggered", "Down" },
	ways = {
		"Ready goes to Attacking, Blocking, Dodging, Staggered or Down",
		"Attacking goes to Attacking, Ready, Blocking, Dodging, Staggered or Down",
		"Blocking goes to Ready, Attacking, Dodging, Staggered or Down",
		"Dodging goes to Ready, Staggered or Down",
		"Staggered goes to Staggered, Ready or Down",
		"Down is an end: it goes nowhere",
	},
	{ [2] = true, [3] = true, [4] = true, [5] = true, [6] = true },
	{ [2] = true, [1] = true, [3] = true, [4] = true, [5] = true, [6] = true },
	{ [1] = true, [2] = true, [4] = true, [5] = true, [6] = true },
	{ [1] = true, [5] = true, [6] = true },
	{ [5] = true, [1] = true, [6] = true },
	{},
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
	rivet_set(), -- Record.takedowns
	rivet_set(), -- Record.wins
}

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
local Phase_Winding = table.freeze({"Winding"})
local Phase_Recovering = table.freeze({"Recovering"})
local Phase_Done = table.freeze({"Done"})
local Block_Parried = table.freeze({"Parried"})
local Block_Broken = table.freeze({"Broken"})
local Stance_Ready = table.freeze({"Ready"})
local Stance_Down = table.freeze({"Down"})
local Act_Light = table.freeze({"Light"})
local Act_Heavy = table.freeze({"Heavy"})
local Act_Block = table.freeze({"Block"})
local Act_Lower = table.freeze({"Lower"})
local Goal_Muster = table.freeze({"Muster"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_heard = Instance.new("RemoteEvent")
remote_heard.Name = "heard"
remote_heard.Parent = rivet_remotes
local remote_bots_at = Instance.new("UnreliableRemoteEvent")
remote_bots_at.Name = "bots_at"
remote_bots_at.Parent = rivet_remotes
local remote_bots_at_sure = Instance.new("RemoteEvent")
remote_bots_at_sure.Name = "bots_at!"
remote_bots_at_sure.Parent = rivet_remotes
local remote_throw_me = Instance.new("RemoteEvent")
remote_throw_me.Name = "throw_me"
remote_throw_me.Parent = rivet_remotes
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_ask = Instance.new("RemoteEvent")
remote_ask.Name = "ask"
remote_ask.Parent = rivet_remotes
local remote_choose = Instance.new("RemoteEvent")
remote_choose.Name = "choose"
remote_choose.Parent = rivet_remotes
local remote_synced_battle = Instance.new("RemoteEvent")
remote_synced_battle.Name = "synced_battle"
remote_synced_battle.Parent = rivet_remotes
local remote_synced_feed = Instance.new("RemoteEvent")
remote_synced_feed.Name = "synced_feed"
remote_synced_feed.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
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

local remote_bots_at_latest = rivet_latest(remote_bots_at, remote_bots_at_sure)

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

local remote_ask_limit = rivet_limit(30)
local remote_choose_limit = rivet_limit(4)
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

	local cases_News = {Came = 0, Took = 1, Struck = 2, Fell = 3, Went = 4}
	local cases_Act = {Light = 0, Heavy = 1, Block = 2, Lower = 3, Dodge = 4}
	rivet_readuint, rivet_readint = readuint, readint

	@native function rivet_pack.heard(a1)
		local at = 0
		local x, xn = {}, 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 51 > room then
			grow(at + 8 + n4 * 51)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			local c5 = v3[1]
			buffer.writeu8(out, at, cases_News[c5])
			at += 1

			if c5 == "Came" then
				at = int(at, v3[2])
				buffer.writeu8(out, at, v3[3])
				buffer.writeu8(out, at + 1, v3[4])
				at += 2

				if v3[5] == nil then
					buffer.writeu8(out, at, 0)
					at += 1
				else
					buffer.writeu8(out, at, 1)
					xn += 1
					x[xn] = v3[5]
					at += 1
				end

				local p6 = v3[6]
				buffer.writef32(out, at, p6.X)
				buffer.writef32(out, at + 4, p6.Y)
				buffer.writef32(out, at + 8, p6.Z)
				at += 12
			elseif c5 == "Took" then
				at = int(at, v3[2])
				buffer.writeu8(out, at, v3[3])
				at += 1
				at = int(at, v3[4])
				buffer.writeu8(out, at, if v3[5] then 1 else 0)
				buffer.writef64(out, at + 1, v3[6])
				buffer.writef64(out, at + 9, v3[7])
				at += 17
			elseif c5 == "Struck" then
				at = int(at, v3[2])
				at = int(at, v3[3])
				buffer.writeu8(out, at, v3[4])
				at += 1
				at = int(at, v3[5])
			elseif c5 == "Fell" then
				at = int(at, v3[2])
				at = int(at, v3[3])
			elseif c5 == "Went" then
				at = int(at, v3[2])
			end
		end

		return taken(at), x
	end

	@native function rivet_pack.bots_at(a1, a2)
		local n1 = #a2
		local out, at = buffer.create(10 + uintsize(n1) + n1 * 9), 2
		buffer.writef64(out, at, a1)
		at += 8
		local l2 = a2
		at = uint(out, at, n1)

		for i3 = 1, n1 do
			local v4 = l2[i3]
			buffer.writeu16(out, at, v4.wire)
			buffer.writei16(out, at + 2, v4.x)
			buffer.writei16(out, at + 4, v4.y)
			buffer.writei16(out, at + 6, v4.z)
			buffer.writeu8(out, at + 8, v4.face)
			at += 9
		end

		return out
	end

	function rivet_unpack.ask(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0

		if at + 1 > len then
			return false
		end

		local c1 = buffer.readu8(b, at)

		if c1 > 4 then
			return false
		end

		at += 1
		local a1

		if c1 == 0 then
			a1 = Act_Light
		elseif c1 == 1 then
			a1 = Act_Heavy
		elseif c1 == 2 then
			a1 = Act_Block
		elseif c1 == 3 then
			a1 = Act_Lower
		else
			if at + 12 > len then
				return false
			end

			local v2 = vector.create(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))

			if (v2.X + v2.Y + v2.Z) * 0 ~= 0 then
				return false
			end

			a1 = {"Dodge", v2}
			at += 12
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function rivet_unpack.choose(b, x)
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

	function rivet_pack.synced_battle(a1)
		local at = 0
		buffer.writeu8(out, at, a1.stage)
		buffer.writef64(out, at + 1, a1.ends)
		at += 9
		at = int(at, a1.stags_left)
		at = int(at, a1.boars_left)
		at = int(at, a1.stags_up)
		at = int(at, a1.boars_up)

		if a1.winner == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			buffer.writeu8(out, at + 1, a1.winner)
			at += 2
		end

		at = str(at, a1.best)
		return taken(at)
	end

	@native function rivet_pack.synced_feed(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1
		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3)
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

			if at + 34 > room then
				grow(at + 34)
			end

			buffer.writeu8(out, at, v3.side)
			buffer.writeu8(out, at + 1, v3.weapon)
			at += 2
			at = int(at, v3.takedowns)
			at = int(at, v3.falls)
		end

		return taken(at)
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
	return {takedowns = 0, wins = 0, falls = 0, battles = 0, weapon = 0}
end, {
	{"takedowns", "int", nil},
	{"wins", "int", nil},
	{"falls", "int", nil},
	{"battles", "int", nil},
	{"weapon", {cases = {"Sword", "Greataxe", "Spear", "Daggers"}}, nil},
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

local Warrior = rivet_per_player(function()
	return {side = nil, pick = 0, wire = 0, hp = 100, stamina = 100, combo = 0, takedowns = 0, falls = 0, back_at = workspace:GetServerTimeNow(), fighter = nil}
end, { "side", "pick", "wire", "hp", "stamina", "combo", "takedowns", "falls", "back_at", "fighter" })

rivet_mirror_kind(Warrior, "Warrior", {
	{"side", {maybe = {cases = {"Stags", "Boars"}}}, nil},
	{"pick", {cases = {"Sword", "Greataxe", "Spear", "Daggers"}}, nil},
	{"wire", "int", nil},
	{"hp", "int", nil},
	{"stamina", "int", nil},
	{"combo", "int", nil},
})

rivet_per_player_start()
local rivet_events = {}
rivet_events.__index = rivet_events

local function rivet_event(): any
	return setmetatable({ list = {}, dead = 0 }, rivet_events)
end

local function rivet_fire(event: any, ...: any)
	local list = event.list

	for i = 1, #list do
		local node = list[i]
		local f = node.f

		if f then
			local ok, message = xpcall(f, rivet_trace, ...)

			if not ok then
				task.spawn(rivet_thread(node.started, error), message, 0)
			end
		end
	end
end

local function rivet_hearing_off(node: any)
	if not node.f then
		return
	end

	node.f = false
	local event = node.event
	local list = event.list
	local dead = event.dead + 1
	local n = #list

	if dead * 2 > n then
		local live = table.create(n)
		local k = 0

		for i = 1, n do
			local x = list[i]

			if x.f then
				k += 1
				live[k] = x
			end
		end

		event.list = live
		event.dead = 0
	else
		event.dead = dead
	end
end

local function rivet_event_on(event: any, started: string, f: any, life: any?): any
	local list = event.list
	local node = { f = f, started = started, event = event, Disconnect = rivet_hearing_off }
	list[#list + 1] = node

	-- `until life`: the runtime of `Lifetime`s comes first in the module.
	if life ~= nil then
		if not life.items and not life.a then
			life.a = node
		else
			rivet_tie(node, life)
		end
	end

	return node
end

rivet_events.Connect = rivet_event_on

function rivet_events.ConnectThread(event: any, f: any): any
	return rivet_event_on(event, "", function(...)
		task.spawn(f, ...)
	end)
end

local function rivet_wait_event(event: any): ...any
	local thread = coroutine.running()
	local node

	node = rivet_event_on(event, "`await`", function(...)
		node:Disconnect()

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

local stance_changed = rivet_event()
local thrown = rivet_event()
local fell = rivet_event()

function rivet_top.rivet_show_Weapon(value: number)
	if value == 0 then
		return "Sword"
	elseif value == 1 then
		return "Greataxe"
	elseif value == 2 then
		return "Spear"
	else
		return "Daggers"
	end
end

@native function rivet_top.Move_length(self: {any})
	return self.wind + self.swing + self.recover
end

local SWORD: {any} = {lights = {{name = "slash", plane = 0, wind = 0.3, swing = 0.18, recover = 0.3, from = 75, to = -75, reach = 6, damage = 22, stamina = 8, stagger = 0.5, near = 0, knock = 0, breaks = false}, {name = "backhand", plane = 0, wind = 0.28, swing = 0.18, recover = 0.3, from = -75, to = 75, reach = 6, damage = 22, stamina = 8, stagger = 0.5, near = 0, knock = 0, breaks = false}, {name = "cleave", plane = 1, wind = 0.34, swing = 0.16, recover = 0.32, from = 75, to = -25, reach = 6, damage = 28, stamina = 10, stagger = 0.55, near = 0, knock = 0, breaks = false}, {name = "lunge", plane = 2, wind = 0.3, swing = 0.14, recover = 0.4, reach = 6.8, near = 1.5, damage = 30, stamina = 10, stagger = 0.6, knock = 42, from = 0, to = 0, breaks = false}}, heavy = {name = "great slash", plane = 0, wind = 0.65, swing = 0.24, recover = 0.5, from = 100, to = -100, reach = 6.5, damage = 45, stamina = 20, stagger = 0.8, knock = 30, breaks = true, near = 0}, blade = 3.6, grip = 0.6, walk = 15, guard = 0.6}
rivet_top.GREATAXE = {lights = {{name = "chop", plane = 0, wind = 0.48, swing = 0.24, recover = 0.42, from = 85, to = -85, reach = 7, damage = 34, stamina = 12, stagger = 0.7, near = 0, knock = 0, breaks = false}, {name = "hew", plane = 1, wind = 0.5, swing = 0.2, recover = 0.45, from = 80, to = -30, reach = 7, near = 1, damage = 40, stamina = 13, stagger = 0.75, knock = 0, breaks = false}, {name = "reap", plane = 0, wind = 0.5, swing = 0.28, recover = 0.55, from = -105, to = 105, reach = 7.2, damage = 42, stamina = 14, stagger = 0.8, knock = 55, near = 0, breaks = false}}, heavy = {name = "headsman", plane = 1, wind = 0.9, swing = 0.22, recover = 0.7, from = 85, to = -35, reach = 7.4, near = 1, damage = 70, stamina = 26, stagger = 1.1, knock = 45, breaks = true}, blade = 4.4, grip = 1.2, walk = 13, guard = 0.8}
rivet_top.SPEAR = {lights = {{name = "jab", plane = 2, wind = 0.3, swing = 0.15, recover = 0.32, reach = 9.5, near = 3, damage = 20, stamina = 7, stagger = 0.45, from = 0, to = 0, knock = 0, breaks = false}, {name = "sweep", plane = 0, wind = 0.34, swing = 0.2, recover = 0.36, from = 45, to = -45, reach = 8.5, near = 2.5, damage = 18, stamina = 8, stagger = 0.45, knock = 0, breaks = false}, {name = "jab", plane = 2, wind = 0.28, swing = 0.15, recover = 0.32, reach = 9.5, near = 3, damage = 24, stamina = 7, stagger = 0.5, from = 0, to = 0, knock = 0, breaks = false}, {name = "drive", plane = 2, wind = 0.34, swing = 0.16, recover = 0.45, reach = 10, near = 3, damage = 26, stamina = 10, stagger = 0.6, knock = 45, from = 0, to = 0, breaks = false}}, heavy = {name = "skewer", plane = 2, wind = 0.7, swing = 0.18, recover = 0.55, reach = 11, near = 3, damage = 48, stamina = 20, stagger = 0.85, knock = 35, breaks = true, from = 0, to = 0}, blade = 7.5, grip = -1.5, walk = 14, guard = 0.7}
rivet_top.DAGGERS = {lights = {{name = "cut", plane = 0, wind = 0.17, swing = 0.11, recover = 0.2, from = 60, to = -60, reach = 4.6, damage = 12, stamina = 5, stagger = 0.35, near = 0, knock = 0, breaks = false}, {name = "cut", plane = 0, wind = 0.17, swing = 0.11, recover = 0.2, from = -60, to = 60, reach = 4.6, damage = 12, stamina = 5, stagger = 0.35, near = 0, knock = 0, breaks = false}, {name = "stab", plane = 2, wind = 0.18, swing = 0.1, recover = 0.22, reach = 4.8, near = 1, damage = 14, stamina = 5, stagger = 0.4, from = 0, to = 0, knock = 0, breaks = false}, {name = "flurry", plane = 1, wind = 0.22, swing = 0.12, recover = 0.35, from = 70, to = -30, reach = 4.6, damage = 18, stamina = 7, stagger = 0.5, knock = 30, near = 0, breaks = false}}, heavy = {name = "gut", plane = 2, wind = 0.45, swing = 0.14, recover = 0.4, reach = 5.2, near = 1, damage = 34, stamina = 15, stagger = 0.7, knock = 20, breaks = true, from = 0, to = 0}, blade = 1.6, grip = 0.2, walk = 17, guard = 0.9}

@native local function Weapon_set(self: number)
	if self == 0 then
		return SWORD
	elseif self == 1 then
		return rivet_top.GREATAXE
	elseif self == 2 then
		return rivet_top.SPEAR
	else
		return rivet_top.DAGGERS
	end
end

function rivet_top.Weapon_told(self: number)
	if self == 0 then
		return "Even: a slash each way, one from above, a thrust to finish"
	elseif self == 1 then
		return "Slow and wide: each blow hits hard and throws them back"
	elseif self == 2 then
		return "Long and narrow: thrusts that keep them at a distance"
	else
		return "Quick and short: four cuts before they can answer"
	end
end

local function phase_of(move: {any}, t: number, wind: number)
	if t < wind then
		return Phase_Winding
	else
		local move_swing: number = move.swing
		return if t < wind + move_swing then {"Swinging", t - wind} else if t < wind + move_swing + move.recover then Phase_Recovering else Phase_Done
	end
end

@native function rivet_top.wind_of(move: {any}, riposte: boolean)
	return if riposte then move.wind * 0.5 else move.wind
end

function rivet_top.eased(move: {any}, at: number)
	local x: number = math.clamp(at / move.swing, 0, 1)
	return x * x * (3 - 2 * x)
end

@native local function blade_angle(move: {any}, at: number)
	return math.lerp(move.from, move.to, rivet_top.eased(move, at))
end

function rivet_top.thrust_reach(move: {any}, at: number)
	return math.lerp(move.near, move.reach, rivet_top.eased(move, at))
end

@native local function seen_from(at: vector, face: number, other: vector)
	local d: vector = other - at
	local d_X: number = d.X
	local d_Z: number = d.Z
	local far: number = math.sqrt(d_X * d_X + d_Z * d_Z)
	local ahead: vector = Vector3.new(math.sin(face), 0, math.cos(face))
	local right: vector = Vector3.new(-math.cos(face), 0, math.sin(face))
	local turn: number = math.deg(math.atan2(d_X * right.X + d_Z * right.Z, d_X * ahead.X + d_Z * ahead.Z))
	local rise: number = math.deg(math.atan2(d.Y, math.max(far, 0.5)))
	return rivet_make_Seen(turn, far, rise)
end

@native function rivet_top.passes(move: {any}, before: number, now: number, seen: {any})
	local seen_far: number = seen.far

	if seen_far - 1.5 > move.reach + 0.5 or seen_far + 1.5 < move.near then
		return false
	end

	local wide: number = math.deg(math.atan(1.5 / math.max(seen_far, 0.5)))
	local _1 = move.plane

	if _1 == 0 then
		local a: number = blade_angle(move, before)
		local b: number = blade_angle(move, now)
		local seen_turn: number = seen.turn
		return seen_turn >= math.min(a, b) - wide and seen_turn <= math.max(a, b) + wide
	elseif _1 == 1 then
		if math.abs(seen.turn) > 18 + wide then
			return false
		end

		local a: number = blade_angle(move, before)
		local b: number = blade_angle(move, now)
		local seen_rise: number = seen.rise
		return seen_rise + 20 >= math.min(a, b) and seen_rise - 20 <= math.max(a, b)
	else
		return math.abs(seen.turn) <= 10 + wide and seen_far - 1.5 <= rivet_top.thrust_reach(move, now)
	end
end

function rivet_top.guarded(turn: number)
	return math.abs(turn) <= 65
end

function rivet_top.blocked(move: {any}, raised_for: number, stamina: number, guard: number)
	if raised_for <= 0.25 then
		return Block_Parried
	end

	local _2 = math.ceil(move.damage * guard)
	if _2 * 0 ~= 0 then rivet_whole("math.ceil") end
	local cost: number = _2
	return if move.breaks or cost > stamina then Block_Broken else {"Stopped", cost}
end

local function next_light(set: {any}, last: number, gap: number)
	return if last == 0 or last >= #set.lights or gap > 0.6 then 1 else last + 1
end

@native local function face_of(look: vector)
	return math.atan2(look.X, look.Z)
end

function rivet_top.facing_at(at: vector, face: number)
	return CFrame.new(at) * CFrame.Angles(0, face + math.pi, 0)
end

local function toward(face: number, turn: number)
	local way: number = face - math.rad(turn)
	return Vector3.new(math.sin(way), 0, math.cos(way))
end

rivet_top.RESTING = {turn = 40, out = 1.2, aim = 25, pitch = 55}
rivet_top.GUARDING = {turn = 0, out = 1.6, aim = -80, pitch = 25}
rivet_top.REELING = {turn = 50, out = 0.8, aim = 60, pitch = -35}
rivet_top.FALLEN = {turn = 30, out = 0.6, aim = 30, pitch = -80}

function rivet_top.between(a: {any}, b: {any}, x: number)
	local k: number = math.clamp(x, 0, 1)
	return {turn = math.lerp(a.turn, b.turn, k), out = math.lerp(a.out, b.out, k), aim = math.lerp(a.aim, b.aim, k), pitch = math.lerp(a.pitch, b.pitch, k)}
end

function rivet_top.swinging(set: {any}, move: {any}, at: number)
	local set_grip: number = set.grip
	local set_blade: number = set.blade
	local tip: number = move.reach - set_grip - set_blade
	local _3 = move.plane

	if _3 == 0 then
		local turn: number = blade_angle(move, at)
		return {turn = turn, out = tip, aim = turn, pitch = 0}
	elseif _3 == 1 then
		return {turn = 0, out = tip, aim = 0, pitch = blade_angle(move, at)}
	else
		return {turn = 0, out = math.max(0.3, rivet_top.thrust_reach(move, at) - set_grip - set_blade), aim = 0, pitch = 0}
	end
end

@native function rivet_top.pose_of(set: {any}, move: {any}, attacking: boolean, t: number, wind: number)
	if not attacking then
		return rivet_top.RESTING
	end

	if t < wind then
		return rivet_top.between(rivet_top.RESTING, rivet_top.swinging(set, move, 0), t / wind)
	else
		local move_swing_: number = move.swing
		return if t < wind + move_swing_ then rivet_top.swinging(set, move, t - wind) else rivet_top.between(rivet_top.swinging(set, move, move_swing_), rivet_top.RESTING, (t - wind - move_swing_) / move.recover)
	end
end

function rivet_top.swinging_at(phase: {any})
	local _4 = phase[1]

	if _4 == "Swinging" then
		local at = phase[2]
		return at
	else
		return -1
	end
end

@native local function struck(move: {any}, steps: number, round: {any})
	local hit: number = 0
	local move_swing__: number = move.swing

	for _, seen: {any} in round do
		for i = 1, steps do
			if rivet_top.passes(move, move_swing__ * (i - 1) / steps, move_swing__ * i / steps, seen) then
				hit += 1
				break
			end
		end
	end

	return hit
end

rivet_top.GRASS = Color3.fromRGB(104, 138, 72)
rivet_top.DIRT = Color3.fromRGB(122, 98, 70)
rivet_top.STONE = Color3.fromRGB(150, 144, 132)
rivet_top.DARK_STONE = Color3.fromRGB(84, 80, 76)
rivet_top.STEEL = Color3.fromRGB(196, 200, 206)
rivet_top.WOOD = Color3.fromRGB(110, 78, 50)
rivet_top.SKIN = Color3.fromRGB(226, 186, 150)
rivet_top.STAG = Color3.fromRGB(52, 104, 196)
rivet_top.BOAR = Color3.fromRGB(184, 52, 44)
local PANEL: Color3 = Color3.fromRGB(24, 22, 28)
local LIGHT: Color3 = Color3.fromRGB(246, 240, 226)
rivet_top.DIM = Color3.fromRGB(160, 154, 146)
rivet_top.GOLD = Color3.fromRGB(255, 206, 84)
rivet_top.HURT = Color3.fromRGB(230, 60, 50)
rivet_top.SPARK = Color3.fromRGB(255, 230, 150)
rivet_top.STAMINA_GREEN = Color3.fromRGB(110, 200, 90)

function rivet_top.side_color(side: number)
	if side == 0 then
		return rivet_top.STAG
	else
		return rivet_top.BOAR
	end
end

@native function rivet_top.side_name(side: number)
	if side == 0 then
		return "Stags"
	else
		return "Boars"
	end
end

function rivet_top.Side_other(self: number)
	if self == 0 then
		return 1
	else
		return 0
	end
end

function rivet_top.Side_end(self: number)
	if self == 0 then
		return 1
	else
		return -1
	end
end

rivet_top.TIERS = {36, 23, 11}
rivet_top.GALLERY = Vector3.new(0, 124, 0)

@native function rivet_top.ruins()
	local walls: {any} = {}

	for i = 1, 8 do
		if i % 4 == 1 then
			continue
		end

		local turn: number = (i - 1) * math.pi / 4
		local at: vector = Vector3.new(math.sin(turn) * 52, 0, math.cos(turn) * 52)
		local along: boolean = math.abs(math.cos(turn)) > math.abs(math.sin(turn))
		local size: vector = if along then Vector3.new(22, 9, 3) else Vector3.new(3, 9, 22)
		table.insert(walls, rivet_make_Wall(at, size))
	end

	for _, end_: number in {1, -1} do
		table.insert(walls, rivet_make_Wall(Vector3.new(-60, 0, end_ * 72), Vector3.new(26, 7, 3)))
		table.insert(walls, rivet_make_Wall(Vector3.new(62, 0, end_ * 66), Vector3.new(3, 7, 20)))
		table.insert(walls, rivet_make_Wall(Vector3.new(0, 0, end_ * 82), Vector3.new(16, 5, 3)))
	end

	return walls
end

rivet_top.WALLS = rivet_top.ruins()

@native function rivet_top.ground_at(x: number, z: number)
	local from_middle: number = math.sqrt(x * x + z * z)
	local high: number = 0

	for i: number, across: number in rivet_top.TIERS do
		if from_middle <= across then
			high = i * 1.8
		end
	end

	return high
end

@native function rivet_top.walled(from: vector, to: vector)
	for _, wall: {any} in rivet_top.WALLS do
		if rivet_top.crosses(from, to, wall) then
			return true
		end
	end

	return false
end

@native function rivet_top.crosses(from: vector, to: vector, wall: {any})
	local wall_at: vector = wall.at
	local wall_size: vector = wall.size
	local wall_size_X: number = wall_size.X
	local wall_size_Z: number = wall_size.Z
	local low: vector = wall_at - Vector3.new(wall_size_X / 2, 0, wall_size_Z / 2)
	local high: vector = wall_at + Vector3.new(wall_size_X / 2, wall_size.Y, wall_size_Z / 2)
	local d: vector = to - from
	local enter: number = 0
	local leave_: number = 1

	for _, start_way_lo_hi in {{from.X, d.X, low.X, high.X}, {from.Y, d.Y, low.Y, high.Y}, {from.Z, d.Z, low.Z, high.Z}} do
		local start: number = start_way_lo_hi[1]
		local way: number = start_way_lo_hi[2]
		local lo: number = start_way_lo_hi[3]
		local hi: number = start_way_lo_hi[4]

		if -1e-6 < way and way < 1e-6 then
			if start < lo or start > hi then
				return false
			end

			continue
		end

		local a: number = (lo - start) / way
		local b: number = (hi - start) / way
		enter = math.max(enter, math.min(a, b))
		leave_ = math.min(leave_, math.max(a, b))

		if enter > leave_ then
			return false
		end
	end

	return true
end

@native function rivet_top.clear_of_walls(at: vector, round: number)
	local x: number = math.clamp(at.X, -110, 110)
	local z: number = math.clamp(at.Z, -100, 100)

	for _, wall: {any} in rivet_top.WALLS do
		local wall_size_: vector = wall.size
		local half_x: number = wall_size_.X / 2 + round
		local half_z: number = wall_size_.Z / 2 + round
		local wall_at_: vector = wall.at
		local wall_at_X: number = wall_at_.X
		local dx: number = x - wall_at_X
		local wall_at_Z: number = wall_at_.Z
		local dz: number = z - wall_at_Z

		if math.abs(dx) >= half_x or math.abs(dz) >= half_z then
			continue
		end

		if half_x - math.abs(dx) < half_z - math.abs(dz) then
			x = wall_at_X + math.sign(dx) * half_x
		else
			z = wall_at_Z + math.sign(dz) * half_z
		end
	end

	return Vector3.new(x, rivet_top.ground_at(x, z), z)
end

local function muster(side: number, n: number)
	local row: number = (n - 1) // 12
	local x: number = ((n - 1) % 12 - 5.5) * 6
	local z: number = rivet_top.Side_end(side) * (92 - row * 4)
	return Vector3.new(x, 0, z)
end

function rivet_top.facing(side: number)
	return if side == 0 then math.pi else 0
end

function rivet_top.build_field()
	local model_ = Instance.new("Model")
	model_.Name = "Field"

	do
		do
			local _5 = Instance.new("Part")
			_5.Name = "Ground"
			_5.Size = Vector3.new(260, 4, 240)
			_5.Position = Vector3.new(0, -2, 0)
			_5.Color = rivet_top.GRASS
			_5.Material = Enum.Material.Grass
			_5.Anchored = true
			_5.Parent = model_
		end

		do
			for i: number, across: number in rivet_top.TIERS do
				local TIERS_len: number = #rivet_top.TIERS

				do
					local _6 = Instance.new("Part")
					_6.Name = "Hill"
					_6.Shape = Enum.PartType.Cylinder
					_6.Size = Vector3.new(i * 1.8, across * 2, across * 2)
					_6.CFrame = CFrame.new(0, i * 1.8 / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					_6.Color = if i == TIERS_len then rivet_top.STONE else rivet_top.DIRT
					_6.Material = if i == TIERS_len then Enum.Material.Cobblestone else Enum.Material.Ground
					_6.Anchored = true
					_6.Parent = model_
				end
			end
		end

		do
			for _, wall: {any} in rivet_top.WALLS do
				local wall_size__: vector = wall.size

				do
					local _7 = Instance.new("Part")
					_7.Name = "Wall"
					_7.Size = wall_size__
					_7.Position = wall.at + Vector3.new(0, wall_size__.Y / 2, 0)
					_7.Color = rivet_top.STONE
					_7.Material = Enum.Material.Cobblestone
					_7.Anchored = true
					_7.Parent = model_
				end

				local wall_size___: vector = wall.size

				do
					local _8 = Instance.new("Part")
					_8.Name = "Coping"
					_8.Size = Vector3.new(wall_size___.X + 0.6, 0.6, wall_size___.Z + 0.6)
					_8.Position = wall.at + Vector3.new(0, wall_size___.Y + 0.3, 0)
					_8.Color = rivet_top.DARK_STONE
					_8.Material = Enum.Material.Slate
					_8.Anchored = true
					_8.Parent = model_
				end
			end
		end

		do
			for side: number = 0, 1 do
				do
					local _9 = Instance.new("Part")
					_9.Name = "Muster"
					_9.Size = Vector3.new(220, 0.2, 24)
					_9.Position = Vector3.new(0, 0.1, rivet_top.Side_end(side) * 88)
					_9.Color = rivet_top.side_color(side)
					_9.Transparency = 0.75
					_9.Anchored = true
					_9.CanCollide = false
					_9.CanQuery = false
					_9.Parent = model_
				end

				do
					for _, x: number in {-104, -30, 30, 104} do
						rivet_top.banner(Vector3.new(x, 0, rivet_top.Side_end(side) * 104), side).Parent = model_
					end
				end
			end
		end

		do
			local _10 = Instance.new("SpawnLocation")
			_10.Name = "Waiting"
			_10.Size = Vector3.new(12, 1, 12)
			_10.Position = rivet_top.GALLERY - Vector3.new(0, 4, 0)
			_10.Anchored = true
			_10.Neutral = true
			_10.Transparency = 1
			_10.CanCollide = true
			_10.Parent = model_
		end

		do
			local _11 = Instance.new("Part")
			_11.Name = "Gallery"
			_11.Size = Vector3.new(40, 1, 40)
			_11.Position = rivet_top.GALLERY - Vector3.new(0, 5, 0)
			_11.Color = rivet_top.DARK_STONE
			_11.Material = Enum.Material.Slate
			_11.Anchored = true
			_11.Parent = model_
		end
	end

	model_.Parent = workspace
	return model_
end

function rivet_top.banner(at: vector, side: number)
	local model__ = Instance.new("Model")
	model__.Name = "Banner"

	do
		do
			local _12 = Instance.new("Part")
			_12.Name = "Pole"
			_12.Size = Vector3.new(0.6, 16, 0.6)
			_12.Position = at + Vector3.new(0, 8, 0)
			_12.Color = rivet_top.DARK_STONE
			_12.Material = Enum.Material.Wood
			_12.Anchored = true
			_12.Parent = model__
		end

		do
			local _13 = Instance.new("Part")
			_13.Name = "Cloth"
			_13.Size = Vector3.new(5, 7, 0.2)
			_13.Position = at + Vector3.new(2.8, 12, 0)
			_13.Color = rivet_top.side_color(side)
			_13.Material = Enum.Material.Fabric
			_13.Anchored = true
			_13.CanCollide = false
			_13.Parent = model__
		end
	end

	return model__
end

@native function rivet_top.move_of(set: {any}, move: number, heavy: boolean)
	return if heavy then set.heavy else set.lights[move] or rivet_past_end(set.lights, move)
end

@native local function shown(stance: {any})
	local _14 = stance[1]

	if _14 == "Ready" then
		return 0
	elseif _14 == "Attacking" then
		return 1
	elseif _14 == "Blocking" then
		return 2
	elseif _14 == "Dodging" then
		return 3
	elseif _14 == "Staggered" then
		return 4
	else
		return 5
	end
end

@native function rivet_top.spot_of(wire: number, at: vector, face: number)
	local _15 = math.clamp(wire, 0, 1023)
	local _16 = math.round(at.X * 4)
	if _16 * 0 ~= 0 then rivet_whole("math.round") end
	local _17 = math.clamp(_16, -32000, 32000)
	local _18 = math.round(at.Y * 4)
	if _18 * 0 ~= 0 then rivet_whole("math.round") end
	local _19 = math.clamp(_18, -32000, 32000)
	local _20 = math.round(at.Z * 4)
	if _20 * 0 ~= 0 then rivet_whole("math.round") end
	local _21 = math.clamp(_20, -32000, 32000)
	local _22 = math.round(face / (2 * math.pi) * 256) % 256
	if _22 * 0 ~= 0 then rivet_whole("math.round") end
	return {wire = _15, x = _17, y = _19, z = _21, face = _22}
end

@native function rivet_top.place_of(spot: {any})
	return Vector3.new(spot.x / 4, spot.y / 4, spot.z / 4)
end

@native function rivet_top.face_from(spot: {any})
	return spot.face / 256 * 2 * math.pi
end

rivet_top.free_wires = {}
rivet_top.wires_made = 0

function rivet_top.take_wire()
	local wire: number? = table.remove(rivet_top.free_wires)

	if wire ~= nil then
		return wire
	end

	rivet_top.wires_made += 1
	return rivet_top.wires_made
end

@native function rivet_top.give_back_wire(wire: number)
	table.insert(rivet_top.free_wires, wire)
end

rivet_top.stamps = {}
rivet_top.stamp_at = 0

@native function rivet_top.remember(now: number)
	rivet_top.stamp_at = rivet_top.stamp_at % 16 + 1

	if #rivet_top.stamps < 16 then
		table.insert(rivet_top.stamps, now)
	else
		local _23 = rivet_top.stamp_at
		if rivet_top.stamps[_23] == nil then rivet_past_end(rivet_top.stamps, _23) end
		rivet_top.stamps[_23] = now
	end

	do
		local _24, Fighter_at_, Fighter_past_ = Fighter[5], Fighter.at, Fighter.past

		for _25 = 1, Fighter[1] do
			local f = _24[_25]

			if f then
				if #Fighter_past_[_25] < 16 then
					table.insert(Fighter_past_[_25], Fighter_at_[_25])
				else
					local _26 = Fighter_past_[_25]
					local _27 = rivet_top.stamp_at
					local _28 = Fighter_at_[_25]
					if _26[_27] == nil then rivet_past_end(_26, _27) end
					_26[_27] = _28
				end
			end
		end
	end
end

@native function rivet_top.step_ago(now: number, seconds: number)
	if seconds <= 0 or #rivet_top.stamps == 0 then
		return 0
	end

	local want: number = now - math.min(seconds, 0.25)
	local best: number = 0
	local off: number = math.huge

	for i: number, stamp: number in rivet_top.stamps do
		local d: number = math.abs(stamp - want)

		if d < off then
			off = d
			best = i
		end
	end

	return best
end

@native function rivet_top.stood(f, step_: number, f_slot)
	if not f_slot then
		f_slot = f % 16777216

		if Fighter[5][f_slot] ~= f then
			f_slot = nil
		end
	end

	if step_ == 0 or step_ > #Fighter_past[f_slot or rivet_slot(Fighter, f)] then
		return Fighter_at[f_slot or rivet_slot(Fighter, f)]
	else
		local _29 = Fighter_past[f_slot or rivet_slot(Fighter, f)]
		return _29[step_] or rivet_past_end(_29, step_)
	end
end

rivet_top.cells = {}
rivet_top.used = {}

@native function rivet_top.cell_of(x: number, z: number)
	local _30 = (x // 10 + 512) * 1024 + z // 10 + 512
	if _30 * 0 ~= 0 then rivet_whole("math.floor") end
	return _30
end

@native function rivet_top.sort_into_cells()
	for _, list: {any} in rivet_top.used do
		table.clear(list)
	end

	local cells: {any} = rivet_top.cells
	local used: {any} = rivet_top.used

	do
		local _31, Fighter_at_, Fighter_stance_ = Fighter[5], Fighter.at, Fighter.stance

		for _32 = 1, Fighter[1] do
			local f = _31[_32]

			if f then
				if Fighter_stance_[_32] == Stance_Down then
					continue
				end

				local key: number = rivet_top.cell_of(Fighter_at_[_32].X, Fighter_at_[_32].Z)
				local list: {any}? = cells[key]

				if list ~= nil then
					table.insert(list, f)
				else
					local list: {any} = {f}
					cells[key] = list
					table.insert(used, list)
				end
			end
		end
	end
end

@native function rivet_top.near(at: vector, reach: number, found: {any})
	table.clear(found)
	local at_X: number = at.X
	local _33 = (at_X - reach) // 10
	if _33 * 0 ~= 0 then rivet_whole("math.floor") end
	local low_x: number = _33
	local _34 = (at_X + reach) // 10
	if _34 * 0 ~= 0 then rivet_whole("math.floor") end
	local high_x: number = _34
	local at_Z: number = at.Z
	local _35 = (at_Z - reach) // 10
	if _35 * 0 ~= 0 then rivet_whole("math.floor") end
	local low_z: number = _35
	local _36 = (at_Z + reach) // 10
	if _36 * 0 ~= 0 then rivet_whole("math.floor") end
	local high_z: number = _36
	local most: number = reach * reach
	local cells: {any} = rivet_top.cells

	for cx = low_x, high_x do
		for cz = low_z, high_z do
			local list: {any} = cells[(cx + 512) * 1024 + cz + 512]

			if list == nil then
				continue
			end

			for _, f in list do
				local d: vector = Fighter_at[rivet_slot(Fighter, f)] - at
				local d_X_: number = d.X
				local d_Z_: number = d.Z

				if d_X_ * d_X_ + d_Z_ * d_Z_ <= most then
					table.insert(found, f)
				end
			end
		end
	end
end

local news: {any} = {}

local function set_stance(f, stance: {any}, f_slot_)
	if not f_slot_ then
		f_slot_ = f % 16777216

		if Fighter[5][f_slot_] ~= f then
			f_slot_ = nil
		end
	end

	local _37
	local _38 = Fighter_stance[f_slot_ or rivet_slot(Fighter, f)]
	local _39 = _38[1]

	if _39 == "Ready" then
		_37 = 1
	elseif _39 == "Attacking" then
		_37 = 2
	elseif _39 == "Blocking" then
		_37 = 3
	elseif _39 == "Dodging" then
		_37 = 4
	elseif _39 == "Staggered" then
		_37 = 5
	else
		_37 = 6
	end

	local _40 = _37
	local _41
	local _42 = stance[1]

	if _42 == "Ready" then
		_41 = 1
	elseif _42 == "Attacking" then
		_41 = 2
	elseif _42 == "Blocking" then
		_41 = 3
	elseif _42 == "Dodging" then
		_41 = 4
	elseif _42 == "Staggered" then
		_41 = 5
	else
		_41 = 6
	end

	rivet_go(rivet_goes_Stance, _40, _41, "f.stance")
	Fighter_stance[f_slot_ or rivet_slot(Fighter, f)] = stance
	local _43
	local _44 = stance[1]

	if _44 == "Attacking" then
		local move, heavy, since, wind = stance[2], stance[3], stance[4], stance[5]
		_43 = {move, heavy, since, wind}
	elseif _44 == "Blocking" then
		local since = stance[2]
		_43 = {0, false, since, 0}
	elseif _44 == "Dodging" then
		local since = stance[2]
		_43 = {0, false, since, 0}
	elseif _44 == "Staggered" then
		local ends = stance[2]
		_43 = {0, false, ends, 0}
	else
		_43 = {0, false, workspace:GetServerTimeNow(), 0}
	end

	local move: number, heavy: boolean, since: number, wind: number = _43[1], _43[2], _43[3], _43[4]
	table.insert(news, {"Took", Fighter_wire[rivet_slot(Fighter, f)], shown(stance), move, heavy, since, wind})
	rivet_fire(stance_changed, f)
end

function rivet_top.pace(stance: {any})
	local _45 = stance[1]

	if _45 == "Ready" then
		return 1
	elseif _45 == "Attacking" then
		return 0.4
	elseif _45 == "Blocking" then
		return 0.55
	elseif _45 == "Dodging" then
		return 1
	elseif _45 == "Staggered" then
		return 0.2
	else
		return 0
	end
end

function rivet_top.spend(f, stamina: number, now: number, f_slot__)
	if not f_slot__ then
		f_slot__ = f % 16777216

		if Fighter[5][f_slot__] ~= f then
			f_slot__ = nil
		end
	end

	Fighter_stamina[f_slot__] = math.max(0, Fighter_stamina[f_slot__ or rivet_slot(Fighter, f)] - stamina)
	Fighter_rested[f_slot__] = now + 0.8
end

function rivet_top.swing_phase(f, now: number, f_slot___)
	if not f_slot___ then
		f_slot___ = f % 16777216

		if Fighter[5][f_slot___] ~= f then
			f_slot___ = nil
		end
	end

	local _46 = Fighter_stance[f_slot___ or rivet_slot(Fighter, f)]
	local _47 = _46[1]

	if _47 == "Attacking" then
		local move, heavy, since, wind = _46[2], _46[3], _46[4], _46[5]
		return phase_of(rivet_top.move_of(Weapon_set(Fighter_weapon[f_slot___]), move, heavy), now - since, wind)
	else
		return nil
	end
end

function rivet_top.start_attack(f, heavy: boolean, now: number, f_slot____)
	if not f_slot____ then
		f_slot____ = f % 16777216

		if Fighter[5][f_slot____] ~= f then
			f_slot____ = nil
		end
	end

	local set: {any} = Weapon_set(Fighter_weapon[f_slot____ or rivet_slot(Fighter, f)])
	local move: number = if heavy then 0 else next_light(set, Fighter_combo[f_slot____], now - Fighter_combo_ended[f_slot____])
	local m: {any} = rivet_top.move_of(set, move, heavy)
	Fighter_combo[f_slot____] = move
	table.clear(Fighter_struck[f_slot____])
	Fighter_swept[f_slot____] = 0
	set_stance(f, {"Attacking", move, heavy, now, rivet_top.wind_of(m, now < Fighter_riposte[f_slot____])}, f_slot____)
	Fighter_riposte[rivet_slot(Fighter, f)] = now
	rivet_top.spend(f, m.stamina, now)
end

function rivet_top.start_dodge(f, way: vector, now: number, f_slot_____)
	if not f_slot_____ then
		f_slot_____ = f % 16777216

		if Fighter[5][f_slot_____] ~= f then
			f_slot_____ = nil
		end
	end

	if now < Fighter_dodge_ready[f_slot_____ or rivet_slot(Fighter, f)] or Fighter_stamina[f_slot_____] < 18 then
		return false
	end

	local flat: vector = Vector3.new(way.X, 0, way.Z)
	local unit: vector = if vector.magnitude(flat) > 0.01 then vector.normalize(flat) else -toward(Fighter_face[f_slot_____], 0)
	set_stance(f, {"Dodging", now, unit}, f_slot_____)
	Fighter_dodge_ready[rivet_slot(Fighter, f)] = now + 0.9
	rivet_top.spend(f, 18, now)
	return true
end

function rivet_top.try_act(f, act_: {any}, now: number, f_slot______)
	if not f_slot______ then
		f_slot______ = f % 16777216

		if Fighter[5][f_slot______] ~= f then
			f_slot______ = nil
		end
	end

	local phase: {any}? = rivet_top.swing_phase(f, now, f_slot______)
	local _48 = act_[1]

	if _48 == "Light" or _48 == "Heavy" then
		local heavy: boolean = act_ == Act_Heavy
		local _49 = Fighter_stance[f_slot______ or rivet_slot(Fighter, f)]
		local _50 = _49[1]

		if _50 == "Ready" or _50 == "Blocking" then
			if Fighter_stamina[f_slot______] < 1 then
				return false
			end

			rivet_top.start_attack(f, heavy, now, f_slot______)
			return true
		elseif _50 == "Attacking" then
			if phase ~= Phase_Recovering or Fighter_stamina[f_slot______] < 1 then
				return false
			end

			Fighter_combo_ended[f_slot______] = now
			rivet_top.start_attack(f, heavy, now, f_slot______)
			return true
		else
			return false
		end
	elseif _48 == "Block" then
		local _51 = Fighter_stance[f_slot______ or rivet_slot(Fighter, f)]
		local _52 = _51[1]

		if _52 == "Ready" then
			set_stance(f, {"Blocking", now}, f_slot______)
			return true
		elseif _52 == "Attacking" then
			if phase ~= Phase_Winding or Fighter_stamina[f_slot______] < 12 then
				return false
			end

			rivet_top.spend(f, 12, now, f_slot______)
			set_stance(f, {"Blocking", now}, f_slot______)
			return true
		else
			return false
		end
	elseif _48 == "Lower" then
		local _53 = Fighter_stance[f_slot______ or rivet_slot(Fighter, f)]
		local _54 = _53[1]

		if _54 == "Blocking" then
			set_stance(f, Stance_Ready, f_slot______)
			return true
		else
			return true
		end
	else
		local way = act_[2]
		local _55 = Fighter_stance[f_slot______ or rivet_slot(Fighter, f)]
		local _56 = _55[1]

		if _56 == "Ready" or _56 == "Blocking" then
			return rivet_top.start_dodge(f, way, now, f_slot______)
		elseif _56 == "Attacking" then
			return phase == Phase_Recovering and rivet_top.start_dodge(f, way, now, f_slot______)
		else
			return false
		end
	end
end

local function act(f, act_: {any}, now: number, f_slot_______)
	if not f_slot_______ then
		f_slot_______ = f % 16777216

		if Fighter[5][f_slot_______] ~= f then
			f_slot_______ = nil
		end
	end

	if Fighter_stance[f_slot_______ or rivet_slot(Fighter, f)] == Stance_Down then
		return
	end

	if rivet_top.try_act(f, act_, now, f_slot_______) then
		Fighter_queued[rivet_slot(Fighter, f)] = nil
	elseif act_ ~= Act_Block and act_ ~= Act_Lower then
		Fighter_queued[rivet_slot(Fighter, f)] = act_
		Fighter_queued_at[rivet_slot(Fighter, f)] = now
	end
end

function rivet_top.stagger(f, seconds: number, now: number, f_slot________)
	if not f_slot________ then
		f_slot________ = f % 16777216

		if Fighter[5][f_slot________] ~= f then
			f_slot________ = nil
		end
	end

	local ends: number = now + seconds
	local _57 = Fighter_stance[f_slot________ or rivet_slot(Fighter, f)]
	local _58 = _57[1]

	if _58 == "Staggered" then
		local was = _57[2]

		if was > ends then
			ends = was
		end
	else
	end

	if Fighter_stance[f_slot________] ~= Stance_Down then
		set_stance(f, {"Staggered", ends}, f_slot________)
		Fighter_queued[rivet_slot(Fighter, f)] = nil
	end
end

@native function rivet_top.fall(f, by, f_slot_________)
	if not f_slot_________ then
		f_slot_________ = f % 16777216

		if Fighter[5][f_slot_________] ~= f then
			f_slot_________ = nil
		end
	end

	Fighter_hp[f_slot_________ or rivet_slot(Fighter, f)] = 0
	set_stance(f, Stance_Down, f_slot_________)
	table.insert(news, {"Fell", Fighter_wire[rivet_slot(Fighter, f)], (if by ~= nil then Fighter_wire[rivet_slot(Fighter, by)] else nil) or 0})
	rivet_fire(fell, f, by)
end

function rivet_top.hurt(target, by, amount: number, stagger_for: number, knock: number, now: number, target_slot, by_slot)
	if not target_slot then
		target_slot = target % 16777216

		if Fighter[5][target_slot] ~= target then
			target_slot = nil
		end
	end

	if not by_slot then
		by_slot = by % 16777216

		if Fighter[5][by_slot] ~= by then
			by_slot = nil
		end
	end

	Fighter_hp[target_slot or rivet_slot(Fighter, target)] -= amount
	Fighter_last_by[target_slot] = by
	table.insert(news, {"Struck", Fighter_wire[target_slot], Fighter_wire[by_slot or rivet_slot(Fighter, by)], 0, amount})

	if Fighter_hp[target_slot] <= 0 then
		rivet_top.fall(target, by, target_slot)
		return
	end

	rivet_top.stagger(target, stagger_for, now, target_slot)

	if knock > 0 then
		local d: vector = Fighter_at[rivet_slot(Fighter, target)] - Fighter_at[rivet_slot(Fighter, by)]
		local flat: vector = Vector3.new(d.X, 0, d.Z)
		local way: vector = if vector.magnitude(flat) > 0.01 then vector.normalize(flat) else toward(Fighter_face[rivet_slot(Fighter, by)], 0)

		if Fighter_player[rivet_slot(Fighter, target)] == nil then
			Fighter_push[rivet_slot(Fighter, target)] = way * knock
		end

		rivet_fire(thrown, target, way * knock)
	end
end

@native function rivet_top.land(by, target, m: {any}, now: number, by_slot_, target_slot_)
	if not by_slot_ then
		by_slot_ = by % 16777216

		if Fighter[5][by_slot_] ~= by then
			by_slot_ = nil
		end
	end

	if not target_slot_ then
		target_slot_ = target % 16777216

		if Fighter[5][target_slot_] ~= target then
			target_slot_ = nil
		end
	end

	local _59 = Fighter_stance[target_slot_ or rivet_slot(Fighter, target)]
	local _60 = _59[1]

	if _60 == "Dodging" then
		local since = _59[2]

		if now - since < 0.25 then
			table.insert(news, {"Struck", Fighter_wire[target_slot_], Fighter_wire[by_slot_ or rivet_slot(Fighter, by)], 5, 0})
			return
		end
	elseif _60 == "Blocking" then
		local since = _59[2]

		if rivet_top.guarded(seen_from(Fighter_at[target_slot_], Fighter_face[target_slot_], Fighter_at[by_slot_ or rivet_slot(Fighter, by)]).turn) then
			local _61 = now - since
			local _62 = math.floor(Fighter_stamina[target_slot_])
			if _62 * 0 ~= 0 then rivet_whole("math.floor") end
			local _63 = rivet_top.blocked(m, _61, _62, Weapon_set(Fighter_weapon[target_slot_]).guard)
			local _64 = _63[1]

			if _64 == "Parried" then
				table.insert(news, {"Struck", Fighter_wire[target_slot_], Fighter_wire[by_slot_], 2, 0})
				rivet_top.stagger(by, 0.9, now, by_slot_)
				Fighter_riposte[rivet_slot(Fighter, target)] = now + 1.2
			elseif _64 == "Stopped" then
				local cost = _63[2]
				table.insert(news, {"Struck", Fighter_wire[target_slot_], Fighter_wire[by_slot_], 1, 0})
				rivet_top.spend(target, cost, now, target_slot_)
			else
				table.insert(news, {"Struck", Fighter_wire[target_slot_], Fighter_wire[by_slot_], 3, 0})
				Fighter_stamina[target_slot_] = 0
				local _65 = math.round(m.damage * 0.35)
				if _65 * 0 ~= 0 then rivet_whole("math.round") end
				rivet_top.hurt(target, by, _65, 0.9, 0, now, target_slot_, by_slot_)
			end

			return
		end
	else
	end

	rivet_top.hurt(target, by, m.damage, m.stagger, m.knock, now, target_slot_, by_slot_)
end

rivet_top.found = {}

@native function rivet_top.sweep(f, m: {any}, before: number, into: number, now: number, f_slot__________)
	if not f_slot__________ then
		f_slot__________ = f % 16777216

		if Fighter[5][f_slot__________] ~= f then
			f_slot__________ = nil
		end
	end

	local lag: number
	local player = Fighter_player[f_slot__________ or rivet_slot(Fighter, f)]

	if player ~= nil then
		lag = math.min(player:GetNetworkPing() + 0.1, 0.25)
	else
		lag = 0
	end

	local step_: number = rivet_top.step_ago(now, lag)
	rivet_top.near(Fighter_at[rivet_slot(Fighter, f)], m.reach + 1.5 + 4, rivet_top.found)

	for _, target in rivet_top.found do
		if Fighter_side[rivet_slot(Fighter, target)] == Fighter_side[rivet_slot(Fighter, f)] or Fighter_stance[rivet_slot(Fighter, target)] == Stance_Down or table.find(Fighter_struck[rivet_slot(Fighter, f)], target) ~= nil then
			continue
		end

		if rivet_top.passes(m, before, into, seen_from(Fighter_at[rivet_slot(Fighter, f)], Fighter_face[rivet_slot(Fighter, f)], rivet_top.stood(target, step_))) then
			table.insert(Fighter_struck[rivet_slot(Fighter, f)], target)
			rivet_top.land(f, target, m, now)

			if shown(Fighter_stance[rivet_slot(Fighter, f)]) ~= 1 then
				return
			end
		end
	end

	if m.plane == 0 then
		local middle: vector = Fighter_at[rivet_slot(Fighter, f)] + Vector3.new(0, 2.5, 0)

		if rivet_top.walled(middle, middle + toward(Fighter_face[rivet_slot(Fighter, f)], blade_angle(m, into)) * (m.reach - 0.5)) then
			table.insert(news, {"Struck", Fighter_wire[rivet_slot(Fighter, f)], Fighter_wire[rivet_slot(Fighter, f)], 4, 0})
			rivet_top.stagger(f, 0.55, now)
		end
	end
end

@native function rivet_top.step_fighter(f, dt: number, now: number, f_slot___________)
	if not f_slot___________ then
		f_slot___________ = f % 16777216

		if Fighter[5][f_slot___________] ~= f then
			f_slot___________ = nil
		end
	end

	local _66 = Fighter_stance[f_slot___________ or rivet_slot(Fighter, f)]
	local _67 = _66[1]

	if _67 == "Attacking" then
		local move, heavy, since, wind = _66[2], _66[3], _66[4], _66[5]
		local m: {any} = rivet_top.move_of(Weapon_set(Fighter_weapon[f_slot___________]), move, heavy)
		local t: number = now - since

		if t >= wind and Fighter_swept[f_slot___________] < m.swing then
			local before: number = Fighter_swept[f_slot___________]
			Fighter_swept[f_slot___________] = math.min(t - wind, m.swing)
			rivet_top.sweep(f, m, before, Fighter_swept[f_slot___________], now, f_slot___________)
		end

		if rivet_top.swing_phase(f, now) == Phase_Done then
			Fighter_combo_ended[rivet_slot(Fighter, f)] = now
			set_stance(f, Stance_Ready)
		end
	elseif _67 == "Dodging" then
		local since, way = _66[2], _66[3]

		if Fighter_player[f_slot___________] == nil then
			Fighter_at[f_slot___________] = rivet_top.clear_of_walls(Fighter_at[f_slot___________] + way * 38 * dt, 1.5)
		end

		if now - since >= 0.35 then
			set_stance(f, Stance_Ready, f_slot___________)
		end
	elseif _67 == "Staggered" then
		local ends = _66[2]

		if now >= ends then
			set_stance(f, Stance_Ready, f_slot___________)
		end
	else
	end

	local kept: {any}? = Fighter_queued[rivet_slot(Fighter, f)]

	if kept ~= nil then
		if now - Fighter_queued_at[rivet_slot(Fighter, f)] > 0.35 then
			Fighter_queued[rivet_slot(Fighter, f)] = nil
		elseif rivet_top.try_act(f, kept, now) then
			Fighter_queued[rivet_slot(Fighter, f)] = nil
		end
	end

	if now > Fighter_rested[rivet_slot(Fighter, f)] and Fighter_stance[rivet_slot(Fighter, f)] ~= Stance_Down and shown(Fighter_stance[rivet_slot(Fighter, f)]) ~= 2 then
		Fighter_stamina[rivet_slot(Fighter, f)] = math.min(100, Fighter_stamina[rivet_slot(Fighter, f)] + 28 * dt)
	end

	if Fighter_player[rivet_slot(Fighter, f)] == nil and vector.magnitude(Fighter_push[rivet_slot(Fighter, f)]) > 0.1 then
		Fighter_at[rivet_slot(Fighter, f)] = rivet_top.clear_of_walls(Fighter_at[rivet_slot(Fighter, f)] + Fighter_push[rivet_slot(Fighter, f)] * dt, 1.5)
		Fighter_push[rivet_slot(Fighter, f)] *= math.max(0, 1 - 6 * dt)
	end
end

rivet_top.nearby = {}

@native function rivet_top.alive(f)
	local one = f

	if one == nil then
		return nil
	end

	if not rivet_has(Fighter, one) or Fighter_stance[rivet_slot(Fighter, one)] == Stance_Down then
		return nil
	end

	return one
end

function rivet_top.foe_of(bot, bot_slot)
	if not bot_slot then
		bot_slot = bot % 16777216

		if Fighter[5][bot_slot] ~= bot then
			bot_slot = nil
		end
	end

	local _68 = Fighter_goal[bot_slot or rivet_slot(Fighter, bot)]
	local _69 = _68[1]

	if _69 == "Muster" then
		return nil
	elseif _69 == "Close" then
		local foe = _68[2]
		return rivet_top.alive(foe)
	elseif _69 == "Fight" then
		local foe = _68[2]
		return rivet_top.alive(foe)
	else
		local foe = _68[2]
		return rivet_top.alive(foe)
	end
end

@native function rivet_top.count_attackers()
	do
		local _70, Fighter_attackers_ = Fighter[5], Fighter.attackers

		for _71 = 1, Fighter[1] do
			local f = _70[_71]

			if f then
				Fighter_attackers_[_71] = 0
			end
		end
	end

	do
		local _72, Fighter_player_, Fighter_goal_ = Fighter[5], Fighter.player, Fighter.goal

		for _73 = 1, Fighter[1] do
			local bot = _72[_73]

			if bot then
				if Fighter_player_[_73] ~= nil then
					continue
				end

				local _74 = Fighter_goal_[_73]
				local _75 = _74[1]

				if _75 == "Fight" then
					local foe = _74[2]
					local one = rivet_top.alive(foe)

					if one ~= nil then
						Fighter_attackers[rivet_slot(Fighter, one)] += 1
					end
				else
				end
			end
		end
	end
end

@native function rivet_top.choose_foe(bot, bot_slot_)
	if not bot_slot_ then
		bot_slot_ = bot % 16777216

		if Fighter[5][bot_slot_] ~= bot then
			bot_slot_ = nil
		end
	end

	rivet_top.near(Fighter_at[bot_slot_ or rivet_slot(Fighter, bot)], 40, rivet_top.nearby)
	local best = nil
	local best_score: number = math.huge

	for _, other in rivet_top.nearby do
		if Fighter_side[rivet_slot(Fighter, other)] == Fighter_side[bot_slot_] or Fighter_stance[rivet_slot(Fighter, other)] == Stance_Down then
			continue
		end

		local score: number = vector.magnitude(Fighter_at[rivet_slot(Fighter, other)] - Fighter_at[bot_slot_]) + Fighter_attackers[rivet_slot(Fighter, other)] * 8

		if score < best_score then
			best = other
			best_score = score
		end
	end

	if best ~= nil then
		return best
	end

	do
		local _76, Fighter_side_, Fighter_at_, Fighter_stance_ = Fighter[5], Fighter.side, Fighter.at, Fighter.stance

		for _77 = 1, Fighter[1] do
			local other = _76[_77]

			if other then
				if Fighter_side_[_77] == Fighter_side[bot_slot_] or Fighter_stance_[_77] == Stance_Down then
					continue
				end

				local d: number = vector.magnitude(Fighter_at_[_77] - Fighter_at[bot_slot_])

				if d < best_score then
					best = other
					best_score = d
				end
			end
		end
	end

	return best
end

@native function rivet_top.threat_to(bot, now: number, bot_slot__)
	if not bot_slot__ then
		bot_slot__ = bot % 16777216

		if Fighter[5][bot_slot__] ~= bot then
			bot_slot__ = nil
		end
	end

	rivet_top.near(Fighter_at[bot_slot__ or rivet_slot(Fighter, bot)], 13, rivet_top.nearby)

	for _, other in rivet_top.nearby do
		if Fighter_side[rivet_slot(Fighter, other)] == Fighter_side[bot_slot__] then
			continue
		end

		local _78 = Fighter_stance[rivet_slot(Fighter, other)]
		local _79 = _78[1]

		if _79 == "Attacking" then
			local move, heavy, since, wind = _78[2], _78[3], _78[4], _78[5]
			local reach: number = rivet_top.move_of(Weapon_set(Fighter_weapon[rivet_slot(Fighter, other)]), move, heavy).reach
			local coming: number = wind - (now - since)
			local seen: {any} = seen_from(Fighter_at[rivet_slot(Fighter, other)], Fighter_face[rivet_slot(Fighter, other)], Fighter_at[bot_slot__])

			if coming > 0 and seen.far < reach + 1.5 + 1 and math.abs(seen.turn) < 80 then
				return other
			end
		else
		end
	end

	return nil
end

function rivet_top.fight(bot, foe, now: number, bot_slot___, foe_slot)
	if not bot_slot___ then
		bot_slot___ = bot % 16777216

		if Fighter[5][bot_slot___] ~= bot then
			bot_slot___ = nil
		end
	end

	if not foe_slot then
		foe_slot = foe % 16777216

		if Fighter[5][foe_slot] ~= foe then
			foe_slot = nil
		end
	end

	local set: {any} = Weapon_set(Fighter_weapon[bot_slot___ or rivet_slot(Fighter, bot)])
	local far: number = vector.magnitude(Fighter_at[foe_slot or rivet_slot(Fighter, foe)] - Fighter_at[bot_slot___])
	local reach: number = (set.lights[1] or rivet_past_end(set.lights, 1)).reach
	local threat = rivet_top.threat_to(bot, now, bot_slot___)

	if threat ~= nil then
		if math.random() < 0.45 + Fighter_skill[bot_slot___] * 0.5 then
			act(bot, Act_Block, now, bot_slot___)
		elseif math.random() < Fighter_skill[bot_slot___] * 0.3 then
			act(bot, {"Dodge", toward(face_of(Fighter_at[bot_slot___] - Fighter_at[rivet_slot(Fighter, threat)]), if math.random() < 0.5 then 90 else -90)}, now, bot_slot___)
		end

		return
	end

	if shown(Fighter_stance[bot_slot___]) == 2 then
		if math.random() < 0.6 then
			act(bot, Act_Lower, now, bot_slot___)
		end

		return
	end

	if far > reach + 1.5 - 0.3 then
		return
	end

	if Fighter_stamina[bot_slot___] < 20 and math.random() < 0.6 then
		return
	end

	local ahead: boolean = math.abs(seen_from(Fighter_at[bot_slot___], Fighter_face[bot_slot___], Fighter_at[foe_slot]).turn) < 35

	if not ahead then
		return
	end

	local opening: number
	local _80 = Fighter_stance[foe_slot]
	local _81 = _80[1]

	if _81 == "Staggered" then
		opening = 0.8
	elseif _81 == "Attacking" then
		opening = 0.2
	elseif _81 == "Blocking" then
		opening = 0.15
	else
		opening = 0.15 + Fighter_skill[bot_slot___] * 0.15
	end

	if now < Fighter_calm_until[bot_slot___] then
		return
	end

	if math.random() < opening then
		Fighter_calm_until[bot_slot___] = now + 7 * (0.6 + math.random() * 0.8)
		local heavy: boolean = shown(Fighter_stance[foe_slot]) == 2 and math.random() < 0.6 or math.random() < 0.12
		act(bot, if heavy then Act_Heavy else Act_Light, now, bot_slot___)
	end
end

@native function rivet_top.think(bot, now: number, bot_slot____)
	if not bot_slot____ then
		bot_slot____ = bot % 16777216

		if Fighter[5][bot_slot____] ~= bot then
			bot_slot____ = nil
		end
	end

	Fighter_think_at[bot_slot____ or rivet_slot(Fighter, bot)] = now + 0.15 * (0.8 + math.random() * 0.4)
	local foe = rivet_top.foe_of(bot, bot_slot____)

	if foe == nil or math.random() < 0.1 then
		foe = rivet_top.choose_foe(bot, bot_slot____) or foe
	end

	local one = foe

	if one ~= nil then
		rivet_top.go_for(bot, one, now, bot_slot____)
	else
		Fighter_goal[bot_slot____] = Goal_Muster
	end
end

function rivet_top.go_for(bot, one, now: number, bot_slot_____, one_slot)
	if not bot_slot_____ then
		bot_slot_____ = bot % 16777216

		if Fighter[5][bot_slot_____] ~= bot then
			bot_slot_____ = nil
		end
	end

	if not one_slot then
		one_slot = one % 16777216

		if Fighter[5][one_slot] ~= one then
			one_slot = nil
		end
	end

	local _82 = Weapon_set(Fighter_weapon[bot_slot_____ or rivet_slot(Fighter, bot)]).lights
	local reach: number = (_82[1] or rivet_past_end(_82, 1)).reach
	local far: number = vector.magnitude(Fighter_at[one_slot or rivet_slot(Fighter, one)] - Fighter_at[bot_slot_____])
	local round: number = math.random() * 2 * math.pi
	local rivet_held_: {any} = if far > reach + 5 + 4 then {"Close", one} else if Fighter_attackers[one_slot] >= 2 and not rivet_top.fighting(bot, one, bot_slot_____) then {"Wait", one, round} else {"Fight", one, if math.random() < 0.5 then 1 else -1}
	Fighter_goal[bot_slot_____] = rivet_held_

	if rivet_top.fighting(bot, one, bot_slot_____) then
		rivet_top.fight(bot, one, now, bot_slot_____, one_slot)
	end
end

function rivet_top.fighting(bot, foe, bot_slot______)
	if not bot_slot______ then
		bot_slot______ = bot % 16777216

		if Fighter[5][bot_slot______] ~= bot then
			bot_slot______ = nil
		end
	end

	local _83 = Fighter_goal[bot_slot______ or rivet_slot(Fighter, bot)]
	local _84 = _83[1]

	if _84 == "Fight" then
		local them = _83[2]
		return them == foe
	else
		return false
	end
end

function rivet_top.aim_of(bot, foe, bot_slot_______)
	if not bot_slot_______ then
		bot_slot_______ = bot % 16777216

		if Fighter[5][bot_slot_______] ~= bot then
			bot_slot_______ = nil
		end
	end

	local _85 = Weapon_set(Fighter_weapon[bot_slot_______ or rivet_slot(Fighter, bot)]).lights
	local reach: number = (_85[1] or rivet_past_end(_85, 1)).reach
	local one = foe

	if one == nil then
		return Vector3.new(Fighter_at[bot_slot_______].X, 0, -rivet_top.Side_end(Fighter_side[bot_slot_______]) * 100)
	end

	local _86 = Fighter_goal[bot_slot_______]
	local _87 = _86[1]

	if _87 == "Muster" then
		return Vector3.new(Fighter_at[bot_slot_______].X, 0, -rivet_top.Side_end(Fighter_side[bot_slot_______]) * 100)
	elseif _87 == "Close" then
		return Fighter_at[rivet_slot(Fighter, one)]
	elseif _87 == "Fight" then
		local round = _86[3]
		local away: vector = Fighter_at[bot_slot_______] - Fighter_at[rivet_slot(Fighter, one)]
		local flat: vector = Vector3.new(away.X, 0, away.Z)
		local out: vector = if vector.magnitude(flat) > 0.01 then vector.normalize(flat) else toward(Fighter_face[rivet_slot(Fighter, one)], 0)
		local side: vector = Vector3.new(-out.Z, 0, out.X) * round
		return Fighter_at[rivet_slot(Fighter, one)] + out * (reach * 0.8) + side * 1.5
	else
		local round = _86[3]
		return Fighter_at[rivet_slot(Fighter, one)] + Vector3.new(math.sin(round), 0, math.cos(round)) * (reach + 5)
	end
end

function rivet_top.turn_toward(from: number, to: number, most: number)
	local d: number = (to - from + math.pi) % (2 * math.pi) - math.pi
	return from + math.clamp(d, -most, most)
end

@native function rivet_top.steer(bot, dt: number, bot_slot________)
	if not bot_slot________ then
		bot_slot________ = bot % 16777216

		if Fighter[5][bot_slot________] ~= bot then
			bot_slot________ = nil
		end
	end

	local foe = rivet_top.foe_of(bot, bot_slot________)
	local aim: vector = rivet_top.aim_of(bot, foe, bot_slot________)
	local way: vector = Vector3.new(aim.X - Fighter_at[bot_slot________ or rivet_slot(Fighter, bot)].X, 0, aim.Z - Fighter_at[bot_slot________].Z)
	local gap: number = vector.magnitude(way)
	way = if gap > 0.5 then vector.normalize(way) * math.min(1, gap / 2) else Vector3.new(0, 0, 0)
	local one = foe

	if one ~= nil then
		if gap > 2 and rivet_top.walled(Fighter_at[bot_slot________] + Vector3.new(0, 2.5, 0), Fighter_at[rivet_slot(Fighter, one)] + Vector3.new(0, 2.5, 0)) then
			way = vector.normalize(way + Vector3.new(-way.Z, 0, way.X) * 1.2)
		end
	end

	rivet_top.near(Fighter_at[bot_slot________], 3.2, rivet_top.nearby)

	for _, other in rivet_top.nearby do
		if other == bot then
			continue
		end

		local d: vector = Fighter_at[bot_slot________] - Fighter_at[rivet_slot(Fighter, other)]
		local flat: vector = Vector3.new(d.X, 0, d.Z)
		local apart: number = vector.magnitude(flat)

		if apart > 0.01 then
			way = way + vector.normalize(flat) * (3.2 - apart) / 3.2 * 1.5
		end
	end

	local speed: number = if shown(Fighter_stance[bot_slot________]) == 3 then 0 else Weapon_set(Fighter_weapon[bot_slot________]).walk * rivet_top.pace(Fighter_stance[bot_slot________])

	if vector.magnitude(way) > 1 then
		way = vector.normalize(way)
	end

	Fighter_walking[bot_slot________] = way * speed
	Fighter_at[bot_slot________] = rivet_top.clear_of_walls(Fighter_at[bot_slot________] + Fighter_walking[bot_slot________] * dt, 1.5)
	local looking: vector = if foe ~= nil then if vector.magnitude(Fighter_at[rivet_slot(Fighter, foe)] - Fighter_at[bot_slot________]) < 14 then Fighter_at[rivet_slot(Fighter, foe)] - Fighter_at[bot_slot________] else way else way

	if vector.magnitude(looking) > 0.01 then
		local most: number = if shown(Fighter_stance[bot_slot________]) == 1 then 1.2 else 7
		Fighter_face[bot_slot________] = rivet_top.turn_toward(Fighter_face[bot_slot________], face_of(looking), most * dt)
	end
end

@native function rivet_top.step_bots(dt: number, now: number)
	rivet_top.count_attackers()

	do
		local _88, Fighter_player_, Fighter_stance_, Fighter_think_at_ = Fighter[5], Fighter.player, Fighter.stance, Fighter.think_at

		for _89 = 1, Fighter[1] do
			local bot = _88[_89]

			if bot then
				if Fighter_player_[_89] ~= nil or Fighter_stance_[_89] == Stance_Down then
					continue
				end

				if now >= Fighter_think_at_[_89] then
					rivet_top.think(bot, now, _89)
				end

				if shown(Fighter_stance[rivet_slot(Fighter, bot)]) ~= 3 and vector.magnitude(Fighter_push[rivet_slot(Fighter, bot)]) < 1 then
					rivet_top.steer(bot, dt)
				end
			end
		end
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

local battle: {any} = {stage = 0, ends = workspace:GetServerTimeNow(), stags_left = 0, boars_left = 0, stags_up = 0, boars_up = 0, winner = nil, best = ""}
rivet_syncs[1] = rivet_sync(function() return battle end, function(v) remote_synced_battle:FireAllClients(rivet_pack.synced_battle(v)) end, function(p, v) remote_synced_battle:FireClient(p, rivet_pack.synced_battle(v)) end)
rivet_top.feed = {}
rivet_syncs[2] = rivet_sync(function() return rivet_top.feed end, function(v) remote_synced_feed:FireAllClients(rivet_pack.synced_feed(v)) end, function(p, v) remote_synced_feed:FireClient(p, rivet_pack.synced_feed(v)) end)
rivet_top.board = {}
rivet_syncs[3] = rivet_sync(function() return rivet_top.board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)

Record.loaded:Connect(rivet_thread("`on` at battle.rivet:70", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _90 = Instance.new("Folder")
		_90.Name = "leaderstats"
		_90.Parent = rivet_player
		rivet_board = _90
	end

	do
		local _91 = Instance.new("IntValue")
		_91.Name = "Takedowns"

		local function _92()
			_91.Value = rivet_it.takedowns
		end

		rivet_follow(_91, _92, rivet_shows[18])
		_91.Parent = rivet_board
	end

	do
		local _93 = Instance.new("IntValue")
		_93.Name = "Wins"

		local function _94()
			_93.Value = rivet_it.wins
		end

		rivet_follow(_93, _94, rivet_shows[19])
		_93.Parent = rivet_board
	end
end, true))

Record.loaded:Connect(rivet_thread("`on` at battle.rivet:82", function(player, record: {any})
	local warrior: {any}? = Warrior.of[player]

	if warrior ~= nil then
		warrior.pick = record.weapon
		rivet_dirty(Warrior, warrior)
	end
end, true))

local function ask(player, rivet_b)
	if not remote_ask_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0

	if rivet_at + 1 > rivet_len then
		return
	end

	local rivet_c1 = buffer.readu8(rivet_b, rivet_at)

	if rivet_c1 > 4 then
		return
	end

	rivet_at += 1
	local what

	if rivet_c1 == 0 then
		what = Act_Light
	elseif rivet_c1 == 1 then
		what = Act_Heavy
	elseif rivet_c1 == 2 then
		what = Act_Block
	elseif rivet_c1 == 3 then
		what = Act_Lower
	else
		if rivet_at + 12 > rivet_len then
			return
		end

		local rivet_v2 = vector.create(buffer.readf32(rivet_b, rivet_at), buffer.readf32(rivet_b, rivet_at + 4), buffer.readf32(rivet_b, rivet_at + 8))

		if (rivet_v2.X + rivet_v2.Y + rivet_v2.Z) * 0 ~= 0 then
			return
		end

		what = {"Dodge", rivet_v2}
		rivet_at += 12
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local f
	local it________: {any}? = Warrior.of[player]

	if it________ ~= nil then
		f = it________.fighter
	else
		f = nil
	end

	if f == nil then
		return
	end

	if rivet_has(Fighter, f) then
		act(f, what, workspace:GetServerTimeNow())
	end
end

remote_ask.OnServerEvent:Connect(rivet_thread("remote `ask`", ask, true, nil, 1))
rivet_said[1] = {"ask", rivet_unpack.ask, "c"}

local function choose(player, rivet_b)
	if not remote_choose_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local weapon = buffer.readu8(rivet_b, rivet_at)

	if weapon > 3 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	local warrior: {any} = Warrior.of[player]

	if warrior == nil then
		return
	end

	warrior.pick = weapon
	rivet_dirty(Warrior, warrior)
	local record: {any}? = Record.saves[player]

	if record ~= nil then
		record.weapon = weapon
	end
end

remote_choose.OnServerEvent:Connect(rivet_thread("remote `choose`", choose, true, nil, 2))
rivet_said[2] = {"choose", rivet_unpack.choose, {"Sword", "Greataxe", "Spear", "Daggers"}}

@native function rivet_top.left_of(side: number)
	return if side == 0 then battle.stags_left else battle.boars_left
end

function rivet_top.take_one(side: number)
	if side == 0 then
		battle.stags_left -= 1
		rivet_synced(1)
	else
		battle.boars_left -= 1
		rivet_synced(1)
	end
end

function rivet_top.name_of(f, f_slot____________)
	if not f_slot____________ then
		f_slot____________ = f % 16777216

		if Fighter[5][f_slot____________] ~= f then
			f_slot____________ = nil
		end
	end

	local player = Fighter_player[f_slot____________ or rivet_slot(Fighter, f)]

	if player ~= nil then
		return player.DisplayName
	else
		return "a " .. rivet_top.side_name(Fighter_side[f_slot____________]) .. " soldier"
	end
end

function rivet_top.came(f, f_slot_____________)
	if not f_slot_____________ then
		f_slot_____________ = f % 16777216

		if Fighter[5][f_slot_____________] ~= f then
			f_slot_____________ = nil
		end
	end

	return {"Came", Fighter_wire[f_slot_____________ or rivet_slot(Fighter, f)], Fighter_side[f_slot_____________], Fighter_weapon[f_slot_____________], Fighter_player[f_slot_____________], Fighter_at[f_slot_____________]}
end

rivet_top.bots_made = 0

@native function rivet_top.spawn_bot(side: number)
	rivet_top.take_one(side)
	rivet_top.bots_made += 1
	local at: vector = muster(side, math.random(1, 36))
	local _95 = {0, 1, 2, 3}
	local _96 = rivet_top.bots_made % 4 + 1
	local _97 = _95[_96] or rivet_past_end(_95, _96)
	local _98 = rivet_top.take_wire()
	local _99 = rivet_top.facing(side)
	local _100 = 0.25 + math.random() * 0.55
	local _101 = workspace:GetServerTimeNow()
	local _102 = Stance_Ready
	local _103 = workspace:GetServerTimeNow()
	local _104 = {}
	local _105 = workspace:GetServerTimeNow()
	local _106 = workspace:GetServerTimeNow()
	local _107 = workspace:GetServerTimeNow()
	local _108 = Vector3.new(0, 0, 0)
	local _109 = {}
	local _110 = Goal_Muster
	local _111 = workspace:GetServerTimeNow()
	local _112 = workspace:GetServerTimeNow()
	local _113 = Vector3.new(0, 0, 0)
	local f = rivet_add_Fighter(side, _97, nil, _98, at, _99, 100, 100, _101, _102, 0, _103, _104, 0, _105, _106, nil, _107, _108, _109, 0, _110, _111, _112, _100, _113)
	table.insert(news, rivet_top.came(f))
	return f
end

@native function rivet_top.spawn_player(player)
	local warrior: {any} = Warrior.of[player]

	if warrior == nil then
		return
	end

	local side: number = warrior.side

	if side == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	if rivet_child_sure(body, "Humanoid").Health <= 0 or warrior.fighter ~= nil or rivet_top.left_of(side) <= 0 then
		return
	end

	rivet_top.take_one(side)
	local at: vector = muster(side, math.random(1, 36))
	body:PivotTo(rivet_top.facing_at(at + Vector3.new(0, 3, 0), rivet_top.facing(side)))
	rivet_child_sure(body, "Humanoid").WalkSpeed = Weapon_set(warrior.pick).walk
	local f = rivet_add_Fighter(side, warrior.pick, player, rivet_top.take_wire(), at, rivet_top.facing(side), 100, 100, workspace:GetServerTimeNow(), Stance_Ready, 0, workspace:GetServerTimeNow(), {}, 0, workspace:GetServerTimeNow(), workspace:GetServerTimeNow(), nil, workspace:GetServerTimeNow(), Vector3.new(0, 0, 0), {}, 0, Goal_Muster, workspace:GetServerTimeNow(), workspace:GetServerTimeNow(), 0.5, Vector3.new(0, 0, 0))
	warrior.fighter = f
	warrior.wire = Fighter_wire[rivet_slot(Fighter, f)]
	rivet_dirty(Warrior, warrior)
	warrior.hp = 100
	rivet_dirty(Warrior, warrior)
	table.insert(news, rivet_top.came(f))
end

@native function rivet_top.follow_players()
	do
		local _114, Fighter_player_, Fighter_wire_, Fighter_at_, Fighter_face_, Fighter_stance_, Fighter_last_by_ = Fighter[5], Fighter.player, Fighter.wire, Fighter.at, Fighter.face, Fighter.stance, Fighter.last_by

		for _115 = 1, Fighter[1] do
			local f = _114[_115]

			if f then
				local player = Fighter_player_[_115]

				if player == nil then
					continue
				end

				if player.Parent == nil then
					table.insert(news, {"Went", Fighter_wire_[_115]})
					rivet_top.give_back_wire(Fighter_wire_[_115])
					rivet_remove(Fighter, f)
					continue
				end

				local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

				if body == nil or ((if body ~= nil then rivet_child_sure(body, "Humanoid").Health else nil) or 0) <= 0 then
					if Fighter_stance_[_115] ~= Stance_Down then
						rivet_top.fall(f, Fighter_last_by_[_115], _115)
					end

					continue
				end

				local root = rivet_child_sure(body or error("`body` is nil"), "HumanoidRootPart")
				Fighter_at_[_115] = root.Position - Vector3.new(0, 3, 0)
				Fighter_face_[_115] = face_of(root.CFrame.LookVector)
			end
		end
	end
end

rivet_event_on(stance_changed, "`on` at battle.rivet:209", function(f)
	local player = Fighter_player[rivet_slot(Fighter, f)]

	if player == nil then
		return
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	rivet_child_sure(body, "Humanoid").WalkSpeed = Weapon_set(Fighter_weapon[rivet_slot(Fighter, f)]).walk * rivet_top.pace(Fighter_stance[rivet_slot(Fighter, f)])
end)

rivet_event_on(thrown, "`on` at battle.rivet:215", function(f, push: vector)
	local player = Fighter_player[rivet_slot(Fighter, f)]

	if player ~= nil then
		remote_throw_me:FireClient(player, push)
	end
end)

rivet_event_on(fell, "`on` at battle.rivet:221", function(f, by)
	local player = Fighter_player[rivet_slot(Fighter, f)]

	if player ~= nil then
		local warrior: {any}? = Warrior.of[player]

		if warrior ~= nil then
			warrior.fighter = nil
			warrior.wire = 0
			rivet_dirty(Warrior, warrior)
			warrior.hp = 0
			rivet_dirty(Warrior, warrior)
			warrior.falls += 1
		end

		local record: {any}? = Record.saves[player]

		if record ~= nil then
			record.falls += 1
		end

		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body ~= nil then
			rivet_child_sure(body, "Humanoid").Health = 0
		end
	end

	local killer = by

	if killer == nil then
		return
	end

	local player = Fighter_player[rivet_slot(Fighter, killer)]

	if player ~= nil then
		local warrior: {any}? = Warrior.of[player]

		if warrior ~= nil then
			warrior.takedowns += 1
		end

		local record: {any}? = Record.saves[player]

		if record ~= nil then
			record.takedowns += 1
			rivet_show(rivet_shows[18])
		end
	end

	if Fighter_player[rivet_slot(Fighter, f)] ~= nil or Fighter_player[rivet_slot(Fighter, killer)] ~= nil then
		table.insert(rivet_top.feed, rivet_top.name_of(killer) .. " felled " .. rivet_top.name_of(f))
		rivet_synced(2)

		if #rivet_top.feed > 5 then
			rivet_list_remove(rivet_top.feed, 1)
			rivet_synced(2)
		end
	end
end)

@native function rivet_top.rows()
	local out: {any} = {}

	for _, player in rivet_playing() do
		local warrior: {any} = Warrior.of[player]

		if warrior == nil then
			continue
		end

		local side: number = warrior.side

		if side == nil then
			continue
		end

		table.insert(out, {name = player.DisplayName, side = side, weapon = warrior.pick, takedowns = warrior.takedowns, falls = warrior.falls})
		rivet_synced(3)
	end

	local function _116(a: {any}, b: {any})
		return a.takedowns > b.takedowns
	end

	rivet_sort(out, _116)
	rivet_synced(3)
	return out
end

@native function rivet_top.smaller_side()
	local stags: number = 0
	local boars: number = 0

	for _, player in rivet_playing() do
		local side: number
		local it__________: {any}? = Warrior.of[player]

		if it__________ ~= nil then
			side = it__________.side
		else
			side = nil
		end

		if side == nil then
			continue
		end

		if side == 0 then
			stags += 1
		else
			boars += 1
		end
	end

	return if boars < stags then 1 else 0
end

rivet_game_entered():Connect(rivet_thread("`on` at battle.rivet:299", @native function(player, _)
	local warrior: {any} = Warrior.of[player]

	if warrior == nil then
		return
	end

	warrior.side = rivet_top.smaller_side()
	rivet_dirty(Warrior, warrior)
	warrior.back_at = workspace:GetServerTimeNow()
	local all: {any} = {}

	do
		local _117, Fighter_wire_, Fighter_stance_ = Fighter[5], Fighter.wire, Fighter.stance

		for _118 = 1, Fighter[1] do
			local f = _117[_118]

			if f then
				table.insert(all, rivet_top.came(f, _118))
				local stance: number = shown(Fighter_stance_[_118])

				if stance ~= 0 then
					table.insert(all, {"Took", Fighter_wire_[_118], stance, 0, false, workspace:GetServerTimeNow(), 0})
				end
			end
		end
	end

	remote_heard:FireClient(player, rivet_pack.heard(all))
	rivet_top.board = rivet_top.rows()
	rivet_synced(3)

	player.CharacterAdded:Connect(rivet_thread("`on` at battle.rivet:320", function(body)
		local character = rivet_wait_kids(body, nil, rivet_kids_Character, "battle.rivet:321")

		if character == nil then
			return
		end

		if warrior.fighter == nil then
			character:PivotTo(CFrame.new(rivet_top.GALLERY))
		end
	end))
end, true))

rivet_top.since_spots = 0
rivet_top.spots = {}

@native function rivet_top.step(dt: number)
	local now: number = workspace:GetServerTimeNow()
	rivet_top.follow_players()
	rivet_top.sort_into_cells()
	rivet_top.remember(now)
	rivet_top.step_bots(dt, now)

	do
		local _119 = Fighter[5]

		for _120 = 1, Fighter[1] do
			local f = _119[_120]

			if f then
				rivet_top.step_fighter(f, dt, now, _120)
			end
		end
	end

	local stags: number = 0
	local boars: number = 0

	do
		local _121, Fighter_side_, Fighter_player_, Fighter_wire_, Fighter_hp_, Fighter_stamina_, Fighter_stance_, Fighter_combo_ = Fighter[5], Fighter.side, Fighter.player, Fighter.wire, Fighter.hp, Fighter.stamina, Fighter.stance, Fighter.combo

		for _122 = 1, Fighter[1] do
			local f = _121[_122]

			if f then
				if Fighter_stance_[_122] == Stance_Down then
					rivet_top.give_back_wire(Fighter_wire_[_122])
					rivet_remove(Fighter, f)
					continue
				end

				if Fighter_side_[_122] == 0 then
					stags += 1
				else
					boars += 1
				end

				local player = Fighter_player_[_122]

				if player ~= nil then
					local warrior: {any}? = Warrior.of[player]

					if warrior ~= nil then
						warrior.hp = Fighter_hp_[_122]
						rivet_dirty(Warrior, warrior)
						local _123 = math.floor(Fighter_stamina_[_122])
						if _123 * 0 ~= 0 then rivet_whole("math.floor") end
						warrior.stamina = _123
						rivet_dirty(Warrior, warrior)
						warrior.combo = Fighter_combo_[_122]
						rivet_dirty(Warrior, warrior)
					end
				end
			end
		end
	end

	battle.stags_up = stags
	rivet_synced(1)
	battle.boars_up = boars
	rivet_synced(1)

	if #news > 0 then
		remote_heard:FireAllClients(rivet_pack.heard(table.clone(news)))
		table.clear(news)
	end

	rivet_top.since_spots += dt

	if rivet_top.since_spots >= 0.05 then
		rivet_top.since_spots = 0
		table.clear(rivet_top.spots)
		local spots: {any} = rivet_top.spots

		do
			local _124, Fighter_player_, Fighter_wire_, Fighter_at_, Fighter_face_ = Fighter[5], Fighter.player, Fighter.wire, Fighter.at, Fighter.face

			for _125 = 1, Fighter[1] do
				local f = _124[_125]

				if f then
					if Fighter_player_[_125] == nil then
						table.insert(spots, rivet_top.spot_of(Fighter_wire_[_125], Fighter_at_[_125], Fighter_face_[_125]))
					end
				end
			end
		end

		remote_bots_at_latest(false, rivet_pack.bots_at(now, spots))
	end
end

@native function rivet_top.fill()
	for side: number = 0, 1 do
		local up: number = if side == 0 then battle.stags_up else battle.boars_up
		local short: number = 40 - up

		for _, player in rivet_playing() do
			local _127
			local it___________: {any}? = Warrior.of[player]

			if it___________ ~= nil then
				_127 = it___________.side
			else
				_127 = nil
			end

			local _126 = _127 == side

			if _126 then
				local _128
				local it____________: {any}? = Warrior.of[player]

				if it____________ ~= nil then
					_128 = it____________.fighter
				else
					_128 = nil
				end

				_126 = _128 == nil
			end

			if _126 then
				short -= 1
			end
		end

		for _ = 1, math.min(short, 3) do
			if rivet_top.left_of(side) <= 0 then
				break
			end

			rivet_top.spawn_bot(side)
		end
	end
end

@native function rivet_top.clear_field()
	local news: {any} = news

	do
		local _129, Fighter_wire_ = Fighter[5], Fighter.wire

		for _130 = 1, Fighter[1] do
			local f = _129[_130]

			if f then
				table.insert(news, {"Went", Fighter_wire_[_130]})
				rivet_top.give_back_wire(Fighter_wire_[_130])
				rivet_remove(Fighter, f)
			end
		end
	end

	for _, player in rivet_playing() do
		local warrior: {any}? = Warrior.of[player]

		if warrior ~= nil then
			warrior.fighter = nil
			warrior.wire = 0
			rivet_dirty(Warrior, warrior)
		end

		if rivet_as_kids(player.Character, rivet_kids_Character, false) ~= nil then
			task.spawn(rivet_thread("`spawn` at battle.rivet:430", function()
				player:LoadCharacterAsync()
			end))
		end
	end
end

function rivet_top.winner_of(stags: number, boars: number)
	return if stags > boars then 0 else if boars > stags then 1 else nil
end

function rivet_top.over()
	local stags: number = battle.stags_left + battle.stags_up
	local boars: number = battle.boars_left + battle.boars_up
	return stags == 0 or boars == 0 or workspace:GetServerTimeNow() >= battle.ends
end

@native function rivet_top.run_battle()
	battle = {stage = 0, ends = workspace:GetServerTimeNow() + 12, stags_left = 0, boars_left = 0, stags_up = 0, boars_up = 0, winner = nil, best = ""}
	rivet_synced(1)
	rivet_top.feed = {}
	rivet_synced(2)
	rivet_reset(Warrior)
	rivet_dirty(Warrior)

	for _, player in rivet_playing() do
		local warrior: {any}? = Warrior.of[player]

		if warrior ~= nil then
			warrior.side = rivet_top.smaller_side()
			rivet_dirty(Warrior, warrior)
			local _132
			local it_____________: {any}? = Record.saves[player]

			if it_____________ ~= nil then
				_132 = it_____________.weapon
			else
				_132 = nil
			end

			local _131 = _132

			if _131 == nil then
				_131 = 0
			end

			warrior.pick = _131
			rivet_dirty(Warrior, warrior)
		end
	end

	rivet_top.board = rivet_top.rows()
	rivet_synced(3)
	task.wait(12)
	battle = {stage = 1, ends = workspace:GetServerTimeNow() + 600, stags_left = 200, boars_left = 200, stags_up = 0, boars_up = 0, winner = nil, best = ""}
	rivet_synced(1)
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	for _, player in rivet_playing() do
		rivet_top.spawn_player(player)
	end

	local _133 = rivet_thread("`every` at battle.rivet:482", function()
		rivet_top.fill()
		rivet_top.board = rivet_top.rows()
		rivet_synced(3)
	end, true)

	rivet_top.every(0.2, _133, life)

	local _134 = rivet_thread("`every` at battle.rivet:487", @native function()
		for _, player in rivet_playing() do
			rivet_top.spawn_player(player)
		end
	end, true)

	rivet_top.every(8, _134, life)

	while not rivet_top.over() do
		task.wait(0.5)
	end

	rivet_life_end(life)
	local won: number? = rivet_top.winner_of(battle.stags_left + battle.stags_up, battle.boars_left + battle.boars_up)
	local final: {any} = rivet_top.rows()

	for _, player in rivet_playing() do
		local warrior: {any} = Warrior.of[player]

		if warrior == nil then
			continue
		end

		local record: {any} = Record.saves[player]

		if record == nil then
			continue
		end

		record.battles += 1

		if won ~= nil and warrior.side == won then
			record.wins += 1
			rivet_show(rivet_shows[19])
		end
	end

	battle.stage = 2
	rivet_synced(1)
	battle.winner = won
	rivet_synced(1)
	battle.best = if #final > 0 and final[1].takedowns > 0 then final[1].name else ""
	rivet_synced(1)
	battle.ends = workspace:GetServerTimeNow() + 12
	rivet_synced(1)
	remote_tell:FireAllClients(if won ~= nil then `The {rivet_rich(rivet_top.side_name(won))} hold the field` else "Neither side holds the field")
	task.wait(12)
	rivet_top.clear_field()
end

function rivet_top.foe_before(player, at: vector)
	local mine_
	local it______________: {any}? = Warrior.of[player]

	if it______________ ~= nil then
		mine_ = it______________.fighter
	else
		mine_ = nil
	end

	if mine_ == nil then
		error(player.Name .. " has no fighter")
	end

	local body = rivet_as_kids(player.Character, rivet_kids_Character, false) or error(player.Name .. " has no character")
	body:PivotTo(rivet_top.facing_at(at + Vector3.new(0, 3, 0), 0))
	local foe = rivet_top.spawn_bot(rivet_top.Side_other(Fighter_side[rivet_slot(Fighter, mine_)]))
	Fighter_weapon[rivet_slot(Fighter, foe)] = 0
	Fighter_at[rivet_slot(Fighter, foe)] = at + Vector3.new(0, 0, 4)
	Fighter_face[rivet_slot(Fighter, foe)] = math.pi
	Fighter_think_at[rivet_slot(Fighter, foe)] = workspace:GetServerTimeNow() + 100
	Fighter_goal[rivet_slot(Fighter, foe)] = {"Fight", mine_, 0}
	return foe
end

@native function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _135 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _135 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _135
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _136 = math.floor(math.max(seconds, 0) + 1e-6)
	if _136 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_136)
end

@native function rivet_top.clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _137 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _137 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_137 / scale, places)
end

function rivet_top.clock_since(start: number, places: number)
	return rivet_top.clock(workspace:GetServerTimeNow() - start, places)
end

rivet_top.build_field()
Players.RespawnTime = 3

RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:7", @native function(dt: number)
	rivet_top.step(dt)
end, true))

task.spawn(rivet_thread("`spawn` at main.rivet:11", @native function()
	while true do
		rivet_top.run_battle()
	end
end))

rivet_saved_start({Record})

return {
	["moves"] = {
		phase_of = phase_of,
		wind_of = rivet_top.wind_of,
		eased = rivet_top.eased,
		blade_angle = blade_angle,
		thrust_reach = rivet_top.thrust_reach,
		seen_from = seen_from,
		passes = rivet_top.passes,
		guarded = rivet_top.guarded,
		blocked = rivet_top.blocked,
		next_light = next_light,
		face_of = face_of,
		facing_at = rivet_top.facing_at,
		toward = toward,
		pose_of = rivet_top.pose_of,
		Move = {
			length = rivet_top.Move_length,
		},
		Plane = {
			Flat = 0,
			Down = 1,
			Thrust = 2,
		},
		Weapon = {
			Sword = 0,
			Greataxe = 1,
			Spear = 2,
			Daggers = 3,
			set = Weapon_set,
			told = rivet_top.Weapon_told,
		},
	},
	["look"] = {
		side_color = rivet_top.side_color,
		side_name = rivet_top.side_name,
	},
	["field"] = {
		ruins = rivet_top.ruins,
		ground_at = rivet_top.ground_at,
		walled = rivet_top.walled,
		clear_of_walls = rivet_top.clear_of_walls,
		muster = muster,
		facing = rivet_top.facing,
		build_field = rivet_top.build_field,
		Side = {
			Stags = 0,
			Boars = 1,
			other = rivet_top.Side_other,
			["end"] = rivet_top.Side_end,
		},
	},
	["fighters"] = {
		move_of = rivet_top.move_of,
		shown = shown,
		spot_of = rivet_top.spot_of,
		place_of = rivet_top.place_of,
		face_from = rivet_top.face_from,
		take_wire = rivet_top.take_wire,
		give_back_wire = rivet_top.give_back_wire,
		remember = rivet_top.remember,
		step_ago = rivet_top.step_ago,
		stood = rivet_top.stood,
		sort_into_cells = rivet_top.sort_into_cells,
		near = rivet_top.near,
		Shown = {
			Ready = 0,
			Attacking = 1,
			Blocking = 2,
			Dodging = 3,
			Staggered = 4,
			Down = 5,
		},
		Strike = {
			Hurt = 0,
			Stopped = 1,
			Parried = 2,
			Broke = 3,
			Glanced = 4,
			Dodged = 5,
		},
	},
	["combat"] = {
		set_stance = set_stance,
		pace = rivet_top.pace,
		swing_phase = rivet_top.swing_phase,
		act = act,
		stagger = rivet_top.stagger,
		fall = rivet_top.fall,
		hurt = rivet_top.hurt,
		step_fighter = rivet_top.step_fighter,
	},
	["bots"] = {
		foe_of = rivet_top.foe_of,
		count_attackers = rivet_top.count_attackers,
		step_bots = rivet_top.step_bots,
	},
	["draw"] = {},
	["battle"] = {
		spawn_bot = rivet_top.spawn_bot,
		step = rivet_top.step,
		winner_of = rivet_top.winner_of,
		run_battle = rivet_top.run_battle,
		Stage = {
			Mustering = 0,
			Fighting = 1,
			Over = 2,
		},
	},
}
