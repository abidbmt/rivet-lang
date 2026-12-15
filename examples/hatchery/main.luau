--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Lighting = game:GetService("Lighting")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2627 1079 2638 0 2640 68 2641 69 2643 71 2644 72 2647 75 2648 76 2651 79 2652 80 2655 83 2656 84 2659 87 2660 88 2663 91 2664 92 2667 95 2668 96 2671 99 2673 101 2674 102 2675 101 2676 103 2677 101 2678 104 2679 101 2680 105 2681 101 2682 106 2683 101 2684 107 2685 101 2686 108 2687 101 2688 109 2689 101 2690 110 2691 101 2692 111 2693 101 2694 112 2695 101 2696 113 2697 101 2698 114 2699 101 2700 115 2701 101 2702 116 2703 101 2704 117 2705 101 2706 118 2707 101 2708 119 2709 101 2710 120 2711 101 2712 121 2713 101 2714 122 2715 101 2716 123 2717 101 2718 124 2719 101 2720 125 2721 101 2722 126 2723 101 2724 127 2725 101 2726 128 2727 101 2728 129 2729 101 2730 130 2731 101 2732 131 2733 101 2734 132 2735 101 2736 133 2737 101 2738 134 2739 101 2740 135 2741 101 2742 136 2743 101 2744 137 2745 101 2746 138 2747 101 2748 139 2749 101 2750 140 2751 101 2752 141 2753 101 2754 142 2755 101 2756 143 2757 101 2758 144 2759 101 2760 145 2761 101 2762 146 2763 101 2764 147 2765 101 2766 99 2768 152 2769 153 2771 155 2772 157 2773 155 2774 164 2775 155 2776 179 2777 155 2778 186 2779 155 2780 195 2781 155 2782 204 2783 155 2784 211 2785 155 2786 218 2787 155 2788 227 2789 155 2790 236 2791 155 2792 245 2793 155 2794 254 2795 155 2796 265 2797 155 2798 274 2799 155 2800 283 2801 155 2802 294 2803 155 2804 301 2805 155 2806 312 2807 155 2808 320 2809 155 2810 153 2812 325 2813 326 2815 328 2816 330 2817 328 2818 339 2819 328 2820 352 2821 328 2822 363 2823 328 2824 370 2825 328 2826 379 2827 328 2828 392 2829 328 2830 399 2831 328 2832 406 2833 328 2834 413 2835 328 2836 420 2837 328 2838 426 2839 328 2840 326 2842 431 2843 432 2844 433 2845 432 2846 434 2847 432 2848 431 2850 439 2851 440 2852 441 2853 440 2854 442 2855 440 2856 443 2857 440 2858 444 2859 440 2860 439 2862 450 2863 451 2864 452 2865 451 2866 453 2867 451 2868 454 2869 451 2870 450 2872 459 2873 460 2874 461 2875 460 2876 462 2877 460 2878 463 2879 460 2880 464 2881 460 2882 465 2883 460 2884 466 2885 460 2886 467 2887 460 2888 468 2889 460 2890 469 2891 460 2892 470 2893 460 2894 471 2895 460 2896 472 2897 460 2898 473 2899 460 2900 474 2901 460 2902 475 2903 460 2904 476 2905 460 2906 477 2907 460 2908 478 2909 460 2910 479 2911 460 2912 480 2913 460 2914 481 2915 460 2916 482 2917 460 2918 483 2919 460 2920 484 2921 460 2922 485 2923 460 2924 486 2925 460 2926 487 2927 460 2928 488 2929 460 2930 489 2931 460 2932 490 2933 460 2934 491 2935 460 2936 492 2937 460 2938 493 2939 460 2940 494 2941 460 2942 495 2943 460 2944 496 2945 460 2946 459 2948 501 2949 502 2950 503 2951 502 2952 504 2953 502 2954 505 2955 502 2956 506 2957 502 2958 507 2959 502 2960 501 2962 512 2963 513 2964 514 2965 513 2966 515 2967 513 2968 516 2969 513 2970 517 2971 513 2972 518 2973 513 2974 519 2975 513 2976 520 2977 513 2978 521 2979 513 2980 522 2981 513 2982 523 2983 513 2984 524 2985 513 2986 525 2987 513 2988 526 2989 513 2990 527 2991 513 2992 528 2993 513 2994 529 2995 513 2996 530 2997 513 2998 531 2999 513 3000 532 3001 513 3002 533 3003 513 3004 534 3005 513 3006 535 3007 513 3008 536 3009 513 3010 537 3011 513 3012 538 3013 513 3014 539 3015 513 3016 540 3017 513 3018 541 3019 513 3020 542 3021 513 3022 543 3023 513 3024 544 3025 513 3026 545 3027 513 3028 546 3029 513 3030 547 3031 513 3032 548 3033 513 3034 549 3035 513 3036 550 3037 513 3038 551 3039 513 3040 512 3042 558 3043 559 3044 560 3045 559 3046 561 3047 559 3048 562 3049 559 3050 564 3053 565 3054 564 3055 566 3056 564 3057 567 3058 564 3059 568 3060 564 3062 571 3063 564 3064 573 3065 564 3066 575 3069 576 3070 575 3071 577 3072 575 3074 580 3075 575 3076 583 3079 584 3080 583 3081 585 3082 583 3083 586 3084 583 3085 587 3086 583 3087 588 3088 583 3090 591 3091 583 3092 593 3093 583 3094 595 3097 596 3098 595 3099 597 3100 595 3102 600 3103 595 3104 602 3105 595 3106 603 3107 595 3108 604 3109 595 3110 605 3111 595 3112 606 3113 595 3114 608 3117 609 3118 608 3119 610 3120 608 3122 613 3123 608 3124 615 3125 608 3126 617 3129 618 3130 617 3131 619 3132 617 3134 622 3135 617 3136 624 3137 617 3138 625 3139 617 3140 558 3142 632 3143 633 3144 634 3145 633 3146 635 3147 633 3148 636 3149 633 3150 637 3151 633 3152 638 3153 633 3154 639 3155 633 3156 640 3157 633 3158 641 3159 633 3160 642 3161 633 3162 643 3163 633 3164 644 3165 633 3166 632 3168 650 3169 651 3170 652 3172 654 3173 655 3176 658 3177 659 3178 660 3180 662 3181 663 3182 664 3183 665 3186 668 3187 665 3189 674 3190 675 3191 676 3194 679 3195 680 3197 681 3198 682 3199 683 3200 682 3202 689 3203 690 3204 691 3207 694 3210 695 3211 696 3213 698 3214 699 3217 702 3218 703 3219 704 3220 705 3222 707 3223 708 3226 711 3227 712 3228 711 3230 719 3231 720 3232 721 3235 724 3236 721 3238 730 3239 731 3240 730 3242 737 3243 738 3244 739 3246 740 3247 739 3249 745 3250 746 3253 747 3256 750 3257 751 3260 754 3261 755 3264 758 3265 755 3267 763 3268 764 3269 763 3271 773 3272 774 3274 776 3275 777 3278 780 3280 782 3281 783 3283 785 3284 786 3288 790 3291 791 3294 794 3295 791 3297 800 3298 808 3299 800 3302 813 3303 814 3304 813 3305 815 3306 813 3307 816 3308 813 3309 817 3310 813 3311 818 3312 813 3313 800 3316 824 3317 825 3318 824 3319 826 3320 824 3321 827 3322 824 3323 828 3324 824 3325 829 3326 824 3327 800 3330 835 3331 800 3333 843 3335 847 3336 848 3338 850 3339 851 3358 852 3360 854 3361 855 3364 858 3367 861 3368 858 3370 869 3371 870 3376 869 3378 874 3379 875 3381 877 3382 878 3385 881 3388 878 3390 885 3391 886 3392 885 3394 890 3395 891 3398 890 3400 895 3401 896 3404 895 3406 900 3407 901 3409 903 3410 904 3413 907 3414 904 3416 929 3417 930 3418 931 3419 932 3420 933 3421 934 3422 935 3423 936 3424 937 3426 939 3427 940 3428 941 3429 940 3430 942 3431 940 3432 943 3433 940 3434 944 3435 940 3436 945 3437 940 3438 939 3440 954 3453 955 3454 954 3455 956 3456 954 3458 957 3459 954 3461 958 3462 954 3464 959 3465 954 3467 960 3468 954 3470 961 3471 954 3473 962 3474 954 3476 963 3477 954 3479 964 3480 954 3482 965 3483 954 3485 966 3486 954 3487 967 3488 954 3489 968 3490 954 3491 969 3492 954 3493 970 3494 954 3496 971 3497 954 3500 975 3510 976 3511 975 3512 977 3513 975 3514 978 3515 975 3518 982 3519 983 3520 984 3521 983 3522 985 3523 983 3524 986 3525 983 3526 987 3527 983 3528 988 3529 983 3530 982 3532 993 3533 994 3534 995 3535 994 3536 996 3537 994 3538 997 3539 994 3540 998 3541 994 3542 999 3543 994 3544 993 3546 1003 3547 1004 3566 1003 3568 1017 3573 1018 3574 1017 3575 1019 3576 1017 3578 1020 3579 1017 3581 1021 3582 1017 3584 1022 3585 1017 3587 1023 3588 1017 3590 1024 3591 1017 3593 1025 3594 1017 3596 1026 3597 1017 3599 1027 3600 1017 3602 1028 3603 1017 3605 1029 3606 1017 3607 1030 3608 1017 3609 1031 3610 1017 3611 1032 3612 1017 3613 1033 3614 1017 3616 1034 3617 1017 3620 1037 3622 1038 3623 1037 3624 1039 3625 1037 3626 1040 3627 1037 3630 1044 3631 1045 3632 1046 3633 1045 3634 1047 3635 1045 3636 1048 3637 1045 3638 1049 3639 1045 3640 1050 3641 1045 3642 1044 3644 1055 3645 1056 3646 1057 3647 1056 3648 1058 3649 1056 3650 1059 3651 1056 3652 1060 3653 1056 3654 1061 3655 1056 3656 1055 3658 1065 3659 1066 3678 1065 3680 1079 3690 1080 3703 1096 3705 1097 3708 1099 3709 1100 3712 1102 3713 1103 3718 1108 3719 1109 3720 1110 3726 1111 3732 1115 3733 1116 3764 1117 3771 1119 3772 1120 3776 1123 3780 1168 3781 1169 3782 1170 3784 1173 3785 1174 3786 1175 3787 1176 3788 1177 3789 1178 3790 1179 3791 1180 3792 1181 3793 1182 3794 1183 3795 1174 3796 1173 3798 1188 3799 1189 3800 1191 3801 1192 3802 1193 3803 1194 3804 1195 3805 1196 3806 1197 3807 1189 3810 1204 3811 1205 3817 1206 3818 1208 3822 1209 3824 1210 3825 1211 3826 1212 3827 1213 3828 1214 3829 1215 3830 1209 3833 1218 3835 1219 3836 1220 3837 1221 3838 1222 3839 1223 3840 1224 3841 1225 3842 1218 3845 1228 3847 1229 3848 1230 3849 1231 3850 1232 3851 1233 3852 1234 3853 1228 3856 1237 3858 1238 3859 1239 3860 1240 3861 1241 3862 1242 3863 1243 3864 1237 3867 1246 3869 1247 3870 1248 3871 1249 3872 1250 3873 1251 3874 1252 3875 1246 3879 1208 3880 1256 3881 1257 3882 1258 3883 1259 3884 1260 3885 1261 3888 1264 3890 1266 3891 1267 3892 1269 3893 1270 3894 1271 3895 1272 3896 1273 3897 1274 3898 1275 3899 1276 3900 1277 3901 1278 3902 1269 3903 1267 3905 1283 3906 1284 3907 1285 3910 1288 3911 1289 3912 1290 3916 1294 3917 1295 3918 1296 3924 1297 3925 1299 3928 1300 3929 1301 3932 1304 3934 1305 3935 1306 3939 1311 3940 1312 3943 1313 3944 1314 3947 1317 3949 1319 3950 1320 3951 1321 3953 1322 3957 1324 3958 1325 3962 1329 3964 1330 3967 1333 3968 1334 3969 1336 3972 1337 3973 1338 3976 1341 3979 1342 3981 1343 3984 1346 3985 1347 3986 1349 3989 1350 3990 1351 3993 1354 3996 1355 3999 1356 4002 1359 4003 1360 4004 1359 4006 1364 4007 1365 4013 1367 4014 1368 4015 1369 4020 1370 4024 1374 4025 1375 4026 1376 4027 1377 4031 1381 4032 1382 4033 1383 4034 1384 4039 1389 4040 1390 4046 1391 4049 1642 4050 0", {"rivet/language.rivet", 0, "rivet/text.rivet", 627, "rivet/random.rivet", 770, "rules.rivet", 795, "look.rivet", 926, "say.rivet", 947, "spanish.rivet", 1011, "flock.rivet", 1073, "rivet/note.rivet", 1124, "meadow.rivet", 1138, "screen.rivet", 1484, "main.rivet", 1639}, debug.info(1, "l") - 9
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

			local ok, message = xpcall(f, trace, ...)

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

local rivet_rich_escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

local function rivet_rich(text: string): string
	return (string.gsub(text, "[&<>\"']", rivet_rich_escapes))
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

local rivet_zone_players = game:GetService("Players")
local rivet_zones = {}
local rivet_zone_beat = nil
local rivet_zone_time = 0
local rivet_zone_last = {}
local rivet_zone_spare = {}

local function rivet_body(player: any): (CFrame?, vector, number, BasePart?)
	local body = player.Character

	if body == nil or player.Presence ~= Enum.PlayerPresence.Connected then
		return nil, vector.zero, 0, nil
	end

	local root = body:FindFirstChild("HumanoidRootPart")
	local humanoid = body:FindFirstChildOfClass("Humanoid")

	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil, vector.zero, 0, nil
	end

	local size: vector = root.Size
	local legs: number = humanoid.HipHeight

	if legs <= 0 then
		legs = 2
	end

	local down = size.y / 2 + legs + 0.5
	local up = size.y / 2 + 1.5
	local half = vector.create(size.x / 2, (up + down) / 2, size.z / 2)
	return root.CFrame * CFrame.new(0, (up - down) / 2, 0), half, vector.magnitude(half), root
end

local function rivet_overlaps(a: CFrame, ha: vector, b: CFrame, hb: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local d = b.Position - a.Position
	local t0, t1, t2 = vector.dot(d, a0), vector.dot(d, a1), vector.dot(d, a2)
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 then return false end
	return true
end

local function rivet_sweeps(a: CFrame, ha: vector, b: CFrame, hb: vector, d: vector): boolean
	local a0, a1, a2 = a.RightVector, a.UpVector, a.LookVector
	local b0, b1, b2 = b.RightVector, b.UpVector, b.LookVector
	local e = 0.00001
	local r00, r01, r02 = vector.dot(a0, b0), vector.dot(a0, b1), vector.dot(a0, b2)
	local r10, r11, r12 = vector.dot(a1, b0), vector.dot(a1, b1), vector.dot(a1, b2)
	local r20, r21, r22 = vector.dot(a2, b0), vector.dot(a2, b1), vector.dot(a2, b2)
	local q00, q01, q02 = math.abs(r00) + e, math.abs(r01) + e, math.abs(r02) + e
	local q10, q11, q12 = math.abs(r10) + e, math.abs(r11) + e, math.abs(r12) + e
	local q20, q21, q22 = math.abs(r20) + e, math.abs(r21) + e, math.abs(r22) + e
	local c = b.Position - d / 2 - a.Position
	local t0, t1, t2 = vector.dot(c, a0), vector.dot(c, a1), vector.dot(c, a2)
	local u0, u1, u2 = vector.dot(d, a0) / 2, vector.dot(d, a1) / 2, vector.dot(d, a2) / 2
	local v0, v1, v2 = vector.dot(d, b0) / 2, vector.dot(d, b1) / 2, vector.dot(d, b2) / 2
	local x0, x1, x2 = ha.x, ha.y, ha.z
	local y0, y1, y2 = hb.x, hb.y, hb.z
	if math.abs(t0) > x0 + y0 * q00 + y1 * q01 + y2 * q02 + math.abs(u0) then return false end
	if math.abs(t1) > x1 + y0 * q10 + y1 * q11 + y2 * q12 + math.abs(u1) then return false end
	if math.abs(t2) > x2 + y0 * q20 + y1 * q21 + y2 * q22 + math.abs(u2) then return false end
	if math.abs(t0 * r00 + t1 * r10 + t2 * r20) > x0 * q00 + x1 * q10 + x2 * q20 + y0 + math.abs(v0) then return false end
	if math.abs(t0 * r01 + t1 * r11 + t2 * r21) > x0 * q01 + x1 * q11 + x2 * q21 + y1 + math.abs(v1) then return false end
	if math.abs(t0 * r02 + t1 * r12 + t2 * r22) > x0 * q02 + x1 * q12 + x2 * q22 + y2 + math.abs(v2) then return false end
	if math.abs(t2 * r10 - t1 * r20) > x1 * q20 + x2 * q10 + y1 * q02 + y2 * q01 + math.abs(u2 * r10 - u1 * r20) then return false end
	if math.abs(t2 * r11 - t1 * r21) > x1 * q21 + x2 * q11 + y0 * q02 + y2 * q00 + math.abs(u2 * r11 - u1 * r21) then return false end
	if math.abs(t2 * r12 - t1 * r22) > x1 * q22 + x2 * q12 + y0 * q01 + y1 * q00 + math.abs(u2 * r12 - u1 * r22) then return false end
	if math.abs(t0 * r20 - t2 * r00) > x0 * q20 + x2 * q00 + y1 * q12 + y2 * q11 + math.abs(u0 * r20 - u2 * r00) then return false end
	if math.abs(t0 * r21 - t2 * r01) > x0 * q21 + x2 * q01 + y0 * q12 + y2 * q10 + math.abs(u0 * r21 - u2 * r01) then return false end
	if math.abs(t0 * r22 - t2 * r02) > x0 * q22 + x2 * q02 + y0 * q11 + y1 * q10 + math.abs(u0 * r22 - u2 * r02) then return false end
	if math.abs(t1 * r00 - t0 * r10) > x0 * q10 + x1 * q00 + y1 * q22 + y2 * q21 + math.abs(u1 * r00 - u0 * r10) then return false end
	if math.abs(t1 * r01 - t0 * r11) > x0 * q11 + x1 * q01 + y0 * q22 + y2 * q20 + math.abs(u1 * r01 - u0 * r11) then return false end
	if math.abs(t1 * r02 - t0 * r12) > x0 * q12 + x1 * q02 + y0 * q21 + y1 * q20 + math.abs(u1 * r02 - u0 * r12) then return false end
	local n = (math.abs(u0) + math.abs(u1) + math.abs(u2)) * e
	if math.abs(u1 * t2 - u2 * t1) > x1 * math.abs(u2) + x2 * math.abs(u1) + y0 * math.abs(u1 * r20 - u2 * r10) + y1 * math.abs(u1 * r21 - u2 * r11) + y2 * math.abs(u1 * r22 - u2 * r12) + n then return false end
	if math.abs(u2 * t0 - u0 * t2) > x0 * math.abs(u2) + x2 * math.abs(u0) + y0 * math.abs(u2 * r00 - u0 * r20) + y1 * math.abs(u2 * r01 - u0 * r21) + y2 * math.abs(u2 * r02 - u0 * r22) + n then return false end
	if math.abs(u0 * t1 - u1 * t0) > x0 * math.abs(u1) + x1 * math.abs(u0) + y0 * math.abs(u0 * r10 - u1 * r00) + y1 * math.abs(u0 * r11 - u1 * r01) + y2 * math.abs(u0 * r12 - u1 * r02) + n then return false end
	local w00, w10, w20 = v1 * r02 - v2 * r01, v1 * r12 - v2 * r11, v1 * r22 - v2 * r21
	local w01, w11, w21 = v2 * r00 - v0 * r02, v2 * r10 - v0 * r12, v2 * r20 - v0 * r22
	local w02, w12, w22 = v0 * r01 - v1 * r00, v0 * r11 - v1 * r10, v0 * r21 - v1 * r20
	if math.abs(t0 * w00 + t1 * w10 + t2 * w20) > x0 * math.abs(w00) + x1 * math.abs(w10) + x2 * math.abs(w20) + y1 * math.abs(v2) + y2 * math.abs(v1) + n then return false end
	if math.abs(t0 * w01 + t1 * w11 + t2 * w21) > x0 * math.abs(w01) + x1 * math.abs(w11) + x2 * math.abs(w21) + y0 * math.abs(v2) + y2 * math.abs(v0) + n then return false end
	if math.abs(t0 * w02 + t1 * w12 + t2 * w22) > x0 * math.abs(w02) + x1 * math.abs(w12) + x2 * math.abs(w22) + y0 * math.abs(v1) + y1 * math.abs(v0) + n then return false end
	return true
end

local function rivet_inside(part: BasePart): { Player }
	local out = {}

	if not part:IsDescendantOf(workspace) then
		return out
	end

	local pcf = part.CFrame
	local phalf: vector = part.Size / 2
	local pat, preach = pcf.Position, vector.magnitude(phalf)

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach = rivet_body(player)

		if cf ~= nil and vector.magnitude(pat - cf.Position) <= reach + preach and rivet_overlaps(pcf, phalf, cf, half) then
			table.insert(out, player)
		end
	end

	return out
end

local function rivet_zone_step(dt: number)
	rivet_zone_time += dt
	local time = rivet_zone_time
	local last = rivet_zone_last
	local seen = rivet_zone_spare
	local bodies = {}

	for _, player in rivet_zone_players:GetPlayers() do
		local cf, half, reach, root = rivet_body(player)

		if cf ~= nil then
			local at = cf.Position
			local was = last[root]
			local moved = nil

			if was == nil then
				was = { at = at, since = time, speed = 0 }
			elseif at ~= was.at then
				local d = at - was.at
				local far = vector.magnitude(d)
				local speed = 0

				if far > math.min(half.x, half.y, half.z) then
					speed = vector.magnitude((root :: BasePart).AssemblyLinearVelocity)

					if far <= math.max(speed, was.speed) * (time - was.since) * 1.5 then
						moved = d
					end
				end

				was.at = at
				was.since = time
				was.speed = speed
			end

			seen[root] = was
			table.insert(bodies, { player, cf, half, reach, moved })
		end
	end

	rivet_zone_last = seen
	rivet_zone_spare = last
	table.clear(last)

	for part, zone in rivet_zones do
		local now = {}
		local crossed = nil

		if part:IsDescendantOf(workspace) then
			local pcf = part.CFrame
			local phalf: vector = part.Size / 2
			local pat, preach = pcf.Position, vector.magnitude(phalf)

			for _, b in bodies do
				local cf, d = b[2], b[5]

				if vector.magnitude(pat - cf.Position) <= b[4] + preach and rivet_overlaps(pcf, phalf, cf, b[3]) then
					now[b[1]] = true
				elseif d ~= nil and vector.magnitude(pat - cf.Position + d / 2) <= b[4] + preach + vector.magnitude(d) / 2 and rivet_sweeps(pcf, phalf, cf, b[3], d) then
					crossed = crossed or {}
					crossed[b[1]] = true
				end
			end
		end

		for _, h in table.clone(zone.heard) do
			if h.live then
				if crossed ~= nil then
					for _, b in bodies do
						local player = b[1]

						if crossed[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
							local stay = rivet_life(part)
							task.spawn(h.f, player, stay)
							rivet_life_end(stay)
						end
					end
				end

				for player, stay in h.inside do
					if not now[player] then
						h.inside[player] = nil
						rivet_life_end(stay)
					end
				end

				for _, b in bodies do
					local player = b[1]

					if now[player] and h.inside[player] == nil and h.live and part.Parent ~= nil then
						local stay = rivet_life(part)
						h.inside[player] = stay
						task.spawn(h.f, player, stay)
					end
				end
			end
		end
	end
end

local function rivet_zone_drop(part: BasePart, h: any)
	local zone = rivet_zones[part]

	if not h.live then
		return
	end

	h.live = false

	for player, stay in h.inside do
		h.inside[player] = nil
		rivet_life_end(stay)
	end

	if zone ~= nil then
		local i = table.find(zone.heard, h)

		if i ~= nil then
			table.remove(zone.heard, i)
		end

		if #zone.heard == 0 then
			rivet_zones[part] = nil
			zone.gone:Disconnect()

			if next(rivet_zones) == nil and rivet_zone_beat ~= nil then
				rivet_zone_beat:Disconnect()
				rivet_zone_beat = nil
				table.clear(rivet_zone_last)
			end
		end
	end
end

local function rivet_entered(part: BasePart): any
	return {
		Connect = function(_, f)
			local h = { f = f, inside = {}, live = true }
			local zone = rivet_zones[part]

			if zone == nil then
				zone = { heard = {} }

				zone.gone = part.Destroying:Connect(function()
					for _, x in table.clone(zone.heard) do
						rivet_zone_drop(part, x)
					end
				end)

				rivet_zones[part] = zone
			end

			table.insert(zone.heard, h)

			if rivet_zone_beat == nil then
				rivet_zone_beat = game:GetService("RunService").Heartbeat:Connect(rivet_zone_step)
			end

			return {
				Disconnect = function()
					rivet_zone_drop(part, h)
				end,
			}
		end,
	}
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

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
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

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = DataStoreService:GetDataStore(saved.name)
			stores[saved] = s
		end

		return s
	end

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = DataStoreService:GetDataStore("RivetTrades")
		end

		return trades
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
			warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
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
local Say_text_in_English, Sign_text_in_English, counted, one, hatched, Say_text_in_Spanish, Sign_text_in_Spanish, counted_, one_, hatched_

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
	local _1 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _1[1], _1[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else decimal_sign(language) .. string.sub(part, 2)
	return sign .. commas(whole, language) .. fraction
end

@native local function short(n: number, language: number)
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
	local _3 = rivet_tuple(2, ordinal_parts(ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _3[1], _3[2]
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

local function Bird_all()
	return {0, 1, 2, 3, 4}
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
		local _4 = Bird_all()
		local _5 = {}
		local _6 = 0

		for _, b: number in _4 do
			if b ~= 0 then
				_6 += 1
				_5[_6] = b
			end
		end

		local _7 = _5
		local _8 = table.create(#_7)

		for _9, b: number in _7 do
			_8[_9] = chance(b, warmth)
		end

		local rarer: {any} = _8
		local taken: number = 0

		for _, c: number in rarer do
			taken += c
		end

		return math.max(10000 - taken, 1000)
	end

	return if Bird_rare(bird) then Bird_base_chance(bird) * lift else Bird_base_chance(bird)
end

@native local function hatch_of(roll: number, warmth: number)
	local function _10(b: number)
		return chance(b, warmth)
	end

	return pick(Bird_all(), _10, roll) or 0
end

@native local function odds(bird: number, warmth: number)
	local all: number = 0

	for _, b: number in Bird_all() do
		all = all + chance(b, warmth)
	end

	local _11 = math.round(all / chance(bird, warmth))
	if _11 * 0 ~= 0 then rivet_whole("math.round") end
	return _11
end

local function basket_holds(size: number)
	return 3 + size * 2
end

local function basket_price(size: number)
	local _12 = math.round(50 * 6 ^ size)
	if _12 * 0 ~= 0 then rivet_whole("math.round") end
	return _12
end

local function warmth_price(warmth: number)
	local _13 = math.round(200 * 8 ^ warmth)
	if _13 * 0 ~= 0 then rivet_whole("math.round") end
	return _13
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
	local _14 = self[1]

	if _14 == "Full" then
		local holds = self[2]
		return `Your basket holds {rivet_rich(count(holds, "egg", nil, 13))}: hatch them at the incubator`
	elseif _14 == "Empty" then
		return "Your basket is empty: pick up eggs on the meadow"
	elseif _14 == "Hatched" then
		local got = self[2]
		return `You hatched {rivet_rich(listed(hatched(got), 13))}`
	elseif _14 == "RareHatch" then
		local who, bird, odds_ = self[2], self[3], self[4]
		return `<b>{rivet_rich(who)}</b> hatched <font color="{rivet_hex(bird_colour(bird))}">{rivet_rich(one(bird))}</font>, 1 in {rivet_rich(grouped(odds_, 0, 13))}`
	elseif _14 == "BasketCosts" then
		local price = self[2]
		return `A bigger basket costs <b>{rivet_rich(short(price, 13))}</b> coins`
	elseif _14 == "BiggerBasket" then
		local holds = self[2]
		return `Your basket holds <b>{rivet_rich(count(holds, "egg", nil, 13))}</b> now`
	elseif _14 == "WarmthCosts" then
		local price = self[2]
		return `More warmth costs <b>{rivet_rich(short(price, 13))}</b> coins`
	elseif _14 == "Warmer" then
		local warmth = self[2]
		return `The incubator is warmer: warmth <b>{warmth}</b>`
	elseif _14 == "Coins" then
		local coins, income_ = self[2], self[3]
		return `<b>{rivet_rich(short(coins, 13))}</b> coins <font color="{rivet_hex(DIM)}">+{rivet_rich(grouped(income_, 0, 13))} a second</font>`
	elseif _14 == "Basket" then
		local eggs, holds = self[2], self[3]
		return `Basket: {rivet_rich(count(eggs, "egg", nil, 13))} of {holds}`
	elseif _14 == "Odds" then
		local bird, held, odds_ = self[2], self[3], self[4]
		return `<font color="{rivet_hex(bird_colour(bird))}"><b>{rivet_rich(counted(bird, held))}</b></font> <font color="{rivet_hex(DIM)}">1 in {rivet_rich(grouped(odds_, 0, 13))}</font>`
	elseif _14 == "Prices" then
		local basket, warmth = self[2], self[3]
		return `Basket <b>{rivet_rich(short(basket, 13))}</b>, warmth <b>{rivet_rich(short(warmth, 13))}</b>`
	elseif _14 == "YourFlock" then
		return "Your flock"
	elseif _14 == "HowTo" then
		return "Hatch, or buy, where you stand"
	elseif _14 == "RareHatches" then
		return "Rare hatches"
	elseif _14 == "Richest" then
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
	local _15 = Bird_all()
	local _16 = {}
	local _17 = 0

	for _, b: number in _15 do
		if (got[b] or 0) > 0 then
			_17 += 1
			_16[_17] = b
		end
	end

	local _18 = _16
	local _19 = table.create(#_18)

	for _20, b: number in _18 do
		_19[_20] = counted(b, got[b] or 0)
	end

	return _19
end

function Say_text_in_Spanish(self: {any})
	local _21 = self[1]

	if _21 == "Full" then
		local holds = self[2]
		return `Tu cesta lleva {rivet_rich(count(holds, "huevo", "huevos", 40))}: incúbalos en la incubadora`
	elseif _21 == "Empty" then
		return "Tu cesta está vacía: recoge huevos en el prado"
	elseif _21 == "Hatched" then
		local got = self[2]
		return `Incubaste {rivet_rich(listed(hatched_(got), 40))}`
	elseif _21 == "RareHatch" then
		local who, bird, odds_ = self[2], self[3], self[4]
		return `<b>{rivet_rich(who)}</b> incubó <font color="{rivet_hex(bird_colour(bird))}">{rivet_rich(one_(bird))}</font>, 1 de cada {rivet_rich(grouped(odds_, 0, 40))}`
	elseif _21 == "BasketCosts" then
		local price = self[2]
		return `Una cesta más grande cuesta <b>{rivet_rich(short(price, 40))}</b> monedas`
	elseif _21 == "BiggerBasket" then
		local holds = self[2]
		return `Tu cesta lleva <b>{rivet_rich(count(holds, "huevo", "huevos", 40))}</b> ahora`
	elseif _21 == "WarmthCosts" then
		local price = self[2]
		return `Más calor cuesta <b>{rivet_rich(short(price, 40))}</b> monedas`
	elseif _21 == "Warmer" then
		local warmth = self[2]
		return `La incubadora está más caliente: calor <b>{warmth}</b>`
	elseif _21 == "Coins" then
		local coins, income_ = self[2], self[3]
		return `<b>{rivet_rich(short(coins, 40))}</b> monedas <font color="{rivet_hex(DIM)}">+{rivet_rich(grouped(income_, 0, 40))} por segundo</font>`
	elseif _21 == "Basket" then
		local eggs, holds = self[2], self[3]
		return `Cesta: {rivet_rich(count(eggs, "huevo", "huevos", 40))} de {holds}`
	elseif _21 == "Odds" then
		local bird, held, odds_ = self[2], self[3], self[4]
		return `<font color="{rivet_hex(bird_colour(bird))}"><b>{rivet_rich(counted_(bird, held))}</b></font> <font color="{rivet_hex(DIM)}">1 de cada {rivet_rich(grouped(odds_, 0, 40))}</font>`
	elseif _21 == "Prices" then
		local basket, warmth = self[2], self[3]
		return `Cesta <b>{rivet_rich(short(basket, 40))}</b>, calor <b>{rivet_rich(short(warmth, 40))}</b>`
	elseif _21 == "YourFlock" then
		return "Tu bandada"
	elseif _21 == "HowTo" then
		return "Incuba o compra donde estés"
	elseif _21 == "RareHatches" then
		return "Nacimientos raros"
	elseif _21 == "Richest" then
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
	local _22 = Bird_all()
	local _23 = {}
	local _24 = 0

	for _, b: number in _22 do
		if (got[b] or 0) > 0 then
			_24 += 1
			_23[_24] = b
		end
	end

	local _25 = _23
	local _26 = table.create(#_25)

	for _27, b: number in _25 do
		_26[_27] = counted_(b, got[b] or 0)
	end

	return _26
end

Flock.loaded:Connect(rivet_thread("`on` at flock.rivet:6", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _28 = Instance.new("Folder")
		_28.Name = "leaderstats"
		_28.Parent = rivet_player
		rivet_board = _28
	end

	do
		local _29 = Instance.new("IntValue")
		_29.Name = "Coins"

		local function _30()
			_29.Value = rivet_it.coins
		end

		rivet_follow(_29, _30, rivet_shows[6])
		_29.Parent = rivet_board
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

rivet_game_entered():Connect(rivet_thread("`on` at flock.rivet:35", function(player, stay)
	task.spawn(rivet_tie(coroutine.create(rivet_every(1, rivet_thread("`every` at flock.rivet:36", function()
		local flock: {any} = Flock.saves[player]

		if flock == nil then
			return
		end

		flock.coins += income(flock.birds)
		rivet_show(rivet_shows[6])
		rivet_dirty(Flock, flock)
	end, true))), stay))
end, true))

task.spawn(rivet_every(1, rivet_thread("`every` at flock.rivet:42", @native function()
	local _31 = rivet_playing()

	local function _32(p)
		local _33 = p.DisplayName
		local _35
		local it: {any}? = Flock.saves[p]

		if it ~= nil then
			_35 = it.coins
		else
			_35 = nil
		end

		local _34 = _35

		if _34 == nil then
			_34 = 0
		end

		return {name = _33, coins = _34}
	end

	local _36 = _32
	local _37 = table.create(#_31)

	for _38, _39 in _31 do
		_37[_38] = _36(_39)
	end

	local rows: {any} = _37

	local function _40(a: {any}, b: {any})
		return a.coins > b.coins
	end

	rivet_sort(rows, _40)
	rivet_synced(2)

	while #rows > 5 do
		table.remove(rows)
		rivet_synced(2)
	end

	board = rows
	rivet_synced(2)
end, true)))

local INCUBATOR_AT: vector = Vector3.new(0, 3, -30)
local STALL_AT: vector = Vector3.new(-34, 3, 0)
local HEARTH_AT: vector = Vector3.new(34, 3, 0)

local function area(name: string, at: vector, parent)
	local _41 = Instance.new("Part")
	_41.Name = name
	_41.Size = Vector3.new(12, 6, 10)
	_41.CFrame = CFrame.new(at)
	_41.Transparency = 1
	_41.Anchored = true
	_41.CanCollide = false
	_41.CanQuery = false
	_41.CanTouch = false
	_41.Parent = parent
	return _41
end

local function board_over(says: number, at: vector, parent)
	local _42 = Instance.new("Part")
	_42.Name = "Sign"
	_42.Size = Vector3.new(10, 3, 0.4)
	_42.CFrame = CFrame.new(at + Vector3.new(0, 7, -5))
	_42.Color = WOOD
	_42.Material = Enum.Material.Wood
	_42.Anchored = true
	_42.Parent = parent
	rivet_tag(_42, "Board", "says", rivet_names_Sign[says + 1])
end

local function build_meadow()
	local it_ = workspace:FindFirstChild("Baseplate")

	if it_ ~= nil then
		it_:Destroy()
	end

	Lighting.ClockTime = 15
	local meadow = Instance.new("Model")
	meadow.Name = "Hatchery"

	do
		do
			local _43 = Instance.new("Part")
			_43.Name = "Meadow"
			_43.Size = Vector3.new(160, 2, 160)
			_43.CFrame = CFrame.new(0, -1, 0)
			_43.Color = GRASS
			_43.Material = Enum.Material.Grass
			_43.Anchored = true
			_43.Parent = meadow
		end

		do
			local _44 = Instance.new("SpawnLocation")
			_44.Name = "Start"
			_44.Size = Vector3.new(10, 1, 10)
			_44.CFrame = CFrame.new(START + Vector3.new(0, -2.5, 0))
			_44.Color = STRAW
			_44.Material = Enum.Material.Fabric
			_44.Anchored = true
			_44.Neutral = true
			_44.Parent = meadow
		end

		do
			local _45 = Instance.new("Part")
			_45.Name = "Nest box"
			_45.Size = Vector3.new(8, 3, 4)
			_45.CFrame = CFrame.new(INCUBATOR_AT + Vector3.new(0, -1.5, -4))
			_45.Color = STRAW
			_45.Material = Enum.Material.Fabric
			_45.Anchored = true
			_45.Parent = meadow
		end

		do
			local _46 = Instance.new("Part")
			_46.Name = "Counter"
			_46.Size = Vector3.new(8, 3, 2)
			_46.CFrame = CFrame.new(STALL_AT + Vector3.new(0, -1.5, -5))
			_46.Color = WOOD
			_46.Material = Enum.Material.Wood
			_46.Anchored = true
			_46.Parent = meadow
		end

		do
			local _47 = Instance.new("Part")
			_47.Name = "Fire"
			_47.Size = Vector3.new(4, 2, 4)
			_47.CFrame = CFrame.new(HEARTH_AT + Vector3.new(0, -2, -4))
			_47.Color = EMBER
			_47.Material = Enum.Material.Neon
			_47.Anchored = true
			_47.Parent = meadow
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
	local _48 = Instance.new("Part")
	_48.Name = "Egg"
	_48.Shape = Enum.PartType.Ball
	_48.Size = Vector3.new(1.6, 2, 1.6)
	_48.CFrame = CFrame.new(at)
	_48.Color = SHELL
	_48.Material = Enum.Material.SmoothPlastic
	_48.Anchored = true
	_48.CanCollide = false
	_48.Parent = workspace
	return rivet_tag(_48, "Egg")
end

local function lay_somewhere()
	local z: number = if math.random() < 0.5 then math.random(-70, -45) else math.random(54, 70)
	lay(Vector3.new(math.random(-60, 60), 1, z))
end

task.spawn(rivet_every(1.5, rivet_thread("`every` at meadow.rivet:150", function()
	if laid < 14 then
		lay_somewhere()
	end
end, true)))

rivet_tag_signal("Egg", "Part", true):Connect(rivet_thread("`on` at meadow.rivet:156", function(egg)
	rivet_entered(egg):Connect(rivet_thread("`on` at meadow.rivet:157", function(player)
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
	end, true))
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
	return table.find(rivet_inside(area_), player) ~= nil
end

input_Hands.work.Pressed:Connect(rivet_thread("`on` at meadow.rivet:226", @native function(player)
	local flock: {any} = Flock.saves[player]

	if flock == nil then
		return
	end

	for _, incubator in rivet_tagged("Incubator", "Part") do
		if stands_in(player, incubator) then
			local function _49()
				return math.random()
			end

			hatch(player, flock, _49)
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
			all = Bird_all,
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
