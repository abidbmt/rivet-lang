--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Teams = game:GetService("Teams")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 2507 798 2523 0 2732 439 2744 0 2746 558 2754 821 2766 858 2778 3 2779 8 2780 9 2781 8 2782 10 2783 8 2784 3 2786 15 2787 22 2788 23 2789 22 2790 24 2791 22 2792 25 2793 22 2794 26 2795 22 2796 15 2799 31 2800 32 2801 31 2802 33 2803 31 2804 34 2805 31 2806 35 2807 31 2808 15 2811 40 2812 41 2813 40 2814 42 2815 40 2816 43 2817 40 2818 44 2819 40 2820 15 2822 49 2823 56 2824 57 2825 56 2826 58 2827 56 2828 59 2829 56 2830 60 2831 56 2832 49 2835 66 2836 67 2837 66 2838 68 2839 66 2840 69 2841 66 2842 70 2843 66 2844 49 2847 75 2848 76 2849 75 2850 77 2851 75 2852 78 2853 75 2854 79 2855 75 2856 49 2858 439 2863 118 2864 119 2865 120 2866 121 2869 123 2870 124 2875 127 2876 128 2879 127 2881 132 2882 133 2883 134 2886 137 2889 134 2891 141 2892 142 2893 141 2895 146 2896 147 2897 148 2898 149 2899 150 2904 154 2905 155 2906 154 2908 158 2909 159 2910 158 2912 163 2913 164 2914 165 2916 166 2917 167 2918 168 2919 169 2920 168 2922 179 2923 180 2924 179 2926 193 2927 194 2932 198 2933 199 2949 198 2951 203 2952 204 2953 205 2956 208 2957 209 2960 212 2961 209 2963 216 2964 217 2967 216 2969 220 2970 221 2971 220 2973 225 2974 226 2975 227 2978 230 2979 231 2982 234 2983 231 2985 237 2986 238 2987 237 2989 248 2990 249 2991 248 2993 371 2994 372 2995 373 2996 374 2997 375 2998 376 2999 377 3000 378 3001 379 3002 380 3004 382 3005 383 3006 384 3007 383 3008 385 3009 383 3010 382 3012 389 3013 390 3014 389 3016 394 3017 395 3018 396 3019 395 3020 397 3021 395 3022 398 3023 395 3024 399 3025 395 3026 394 3028 403 3029 404 3030 405 3031 404 3032 406 3033 404 3034 407 3035 404 3036 408 3037 404 3038 403 3040 416 3041 452 3042 453 3043 454 3044 455 3045 456 3046 459 3047 460 3048 461 3049 462 3050 463 3052 466 3053 467 3054 468 3055 467 3056 469 3057 467 3058 466 3060 473 3061 474 3062 473 3064 477 3065 478 3066 477 3068 481 3069 482 3071 484 3072 485 3082 486 3086 490 3087 486 3089 493 3090 494 3091 495 3092 496 3096 500 3097 496 3099 503 3100 504 3116 503 3118 507 3119 508 3121 510 3122 511 3123 512 3127 516 3128 512 3130 520 3131 521 3133 523 3135 524 3136 525 3137 526 3138 527 3139 528 3140 529 3142 530 3151 531 3152 532 3153 533 3154 534 3155 523 3157 537 3159 538 3160 539 3162 540 3171 541 3172 537 3175 545 3176 546 3179 547 3184 548 3186 549 3195 550 3196 546 3198 553 3201 556 3202 557 3203 558 3204 559 3205 560 3206 561 3207 562 3208 563 3209 564 3210 565 3211 566 3212 569 3215 572 3216 573 3217 574 3218 575 3219 576 3220 577 3221 578 3222 579 3223 580 3224 583 3227 586 3228 587 3230 588 3231 589 3232 590 3233 591 3234 592 3235 593 3236 594 3237 595 3238 587 3240 598 3242 599 3243 600 3244 601 3245 602 3246 603 3247 604 3248 605 3249 606 3250 607 3251 598 3253 610 3254 611 3255 612 3258 616 3259 617 3261 619 3263 620 3264 621 3265 622 3266 623 3267 624 3268 625 3269 626 3270 619 3272 629 3273 630 3275 631 3276 632 3277 633 3278 634 3279 635 3280 636 3281 637 3282 630 3285 641 3286 642 3287 644 3288 645 3289 646 3290 647 3291 648 3292 649 3293 650 3295 652 3296 653 3300 654 3302 655 3303 656 3304 657 3305 658 3306 659 3307 660 3308 661 3309 662 3310 654 3314 653 3317 644 3319 667 3321 668 3322 669 3323 670 3324 671 3325 672 3326 673 3327 674 3328 667 3331 679 3332 680 3333 681 3336 684 3337 685 3338 686 3339 687 3343 692 3344 693 3350 694 3353 698 3354 699 3357 701 3358 702 3359 703 3363 742 3365 746 3366 747 3367 748 3373 750 3377 759 3378 760 3380 762 3384 763 3391 764 3394 765 3398 769 3400 762 3404 772 3405 762 3407 777 3408 778 3409 779 3411 781 3412 782 3418 783 3420 785 3421 786 3422 787 3426 791 3431 792 3432 791 3434 798 3444 799 3456 802 3469 818 3491 820 3497 821 3498 823 3501 824 3502 825 3503 826 3506 829 3507 831 3510 832 3511 833 3514 836 3516 837 3518 838 3519 839 3522 842 3523 844 3526 845 3527 846 3530 849 3532 850 3534 851 3536 852 3539 819 3542 855 3564 857 3570 858 3572 860 3573 861 3575 862 3576 863 3579 866 3580 868 3583 869 3584 870 3587 873 3589 874 3591 875 3593 876 3596 856 3599 880 3621 882 3627 884 3628 885 3629 886 3632 889 3636 881 3639 893 3640 895 3642 896 3644 897 3647 905 3649 906 3652 909 3653 910 3660 909 3662 942 3663 943 3669 944 3670 943 3672 948 3673 949 3675 951 3676 952 3682 954 3683 955 3687 959 3688 955 3690 963 3691 964 3704 965 3710 966 3711 967 3712 969 3715 970 3718 973 3719 974 3722 977 3723 979 3726 980 3730 983 3731 984 3734 985 3738 988 3744 990 3747 991 3750 994 3751 995 3757 996 3760 997 3762 998 3765 1001 3766 1002 3769 1003 3772 1006 3773 1007 3774 1009 3777 1010 3781 1014 3782 1015 3785 1016 3788 1019 3789 1020 3790 1022 3793 1023 3796 1026 3797 1027 3798 1028 3802 1033 3803 1034 3805 1035 3809 1037 3810 1038 3811 1039 3813 1041 3814 1042 3815 1043 3816 1044 3819 1047 3822 1051 3823 1052 3824 1053 3828 1095 3829 1096 3830 1097 3831 1098 3832 1099 3834 1101 3835 1102 3836 1103 3837 1104 3842 1109 3843 1110 3844 1112 3845 1123 3848 1126 3849 1127 3850 1126 3852 1130 3853 1131 3854 1130 3856 1135 3857 1136 3858 1137 3859 1138 3863 1140 3864 1141 3865 1142 3866 1143 3868 1145 3869 1146 3874 1151 3875 1152 3876 1153 3878 1155 3879 1156 3884 1161 3885 1162 3886 1163 3888 1165 3889 1166 3894 1171 3895 1172 3905 1173 3908 1176 3928 1177 3930 1179 3931 1180 3936 1185 3937 1186 3938 1187 3940 1189 3941 1190 3944 1193 3947 1202 3948 1203 3949 1204 3950 1205 3954 1207 3955 1208 3956 1209 3957 1210 3960 1213 3961 1214 3965 1218 3966 1219 3967 1220 3968 1221 3971 1224 3972 1225 3976 1229 3977 1230 3978 1231 3979 1232 3982 1235 3983 1236 3987 1240 3988 1241 3998 1242 4001 1245 4002 1246 4003 1247 4006 1250 4008 1252 4009 1253 4010 1254 4013 1257 4017 1262 4018 1263 4019 1264 4020 1265 4023 1266 4024 1267 4026 1269 4027 1270 4029 1272 4033 1276 4050 1278 4051 1279 4052 1280 4055 1283 4056 1284 4057 1285 4061 1289 4062 1290 4063 1291 4066 1294 4068 1296 4069 1297 4070 1298 4074 1387 4076 1410 4077 1412 4078 1413 4081 1416 4087 1417 4093 1418 4099 1419 4112 1420 4113 1421 4119 1422 4120 1423 4122 1425 4123 1426 4126 1429 4128 1431 4129 1432 4132 1435 4134 1436 4136 1438 4137 1439 4138 1440 4141 1443 4146 1444 4150 1411 4166 1457 4167 1459 4168 1460 4171 1463 4177 1464 4183 1465 4189 1466 4202 1467 4204 1469 4205 1470 4208 1473 4210 1475 4211 1476 4214 1479 4217 1481 4218 1482 4220 1483 4222 1484 4224 1485 4228 1458 4240 1489 4241 1490 4242 1491 4243 1492 4246 1496 4247 1497 4248 1499 4249 1500 4250 1501 4251 1502 4252 1503 4253 1504 4254 1505 4255 1506 4256 1507 4257 1508 4258 1509 4259 1510 4261 1513 4268 1515 4269 1516 4273 1521 4274 1522 4275 1523 4285 1524 4288 1527 4301 1528 4304 1531 4307 1535 4308 1536 4309 1537 4310 1539 4311 1540 4312 1541 4313 1542 4314 1543 4315 1544 4316 1545 4318 1547 4319 1548 4321 1549 4322 1550 4323 1551 4324 1552 4325 1553 4326 1554 4327 1555 4328 1556 4329 1548 4333 1539 4334 1560 4336 1562 4337 1563 4339 1565 4340 1566 4341 1567 4342 1568 4348 1569 4349 1570 4352 1573 4356 1578 4357 1579 4388 1580 4402 1579 4404 1583 4405 1584 4406 1585 4410 1594 4411 1595 4412 1596 4415 1599 4416 1600 4417 1601 4419 1603 4420 1604 4421 1605 4422 1606 4427 1657 4429 1658 4431 1659 4434 1661 4456 1663 4462 1665 4463 1666 4468 1662 4471 1670 4472 1672 4478 1674 4479 1675 4484 1671 4496 1679 4497 1681 4503 1683 4504 1684 4509 1680 4524 1688 4526 1690 4527 1691 4529 1693 4530 1694 4540 1695 4544 1699 4545 1695 4547 1702 4548 1703 4550 1705 4551 1706 4561 1707 4565 1711 4566 1707 4568 1714 4569 1715 4571 1717 4572 1718 4578 1719 4584 1721 4589 1731 4590 1721 4592 1734 4593 1735 4594 1736 4596 1738 4597 1739 4599 1741 4600 1742 4601 1743 4605 1747 4606 1743 4608 1751 4609 1752 4610 1753 4616 1754 4617 1755 4619 1756 4620 1757 4624 1761 4625 1762 4627 1763 4628 1764 4629 1765 4630 1766 4633 1768 4634 1769 4647 1770 4653 1771 4654 1772 4657 1774 4658 1775 4662 1777 4666 1780 4667 1788 4671 1792 4672 1793 4673 1794 4674 1795 4675 1796 4676 1797 4678 1798 4679 1799 4681 1800 4685 1802 4686 1803 4689 1806 4690 1807 4693 1810 4694 1811 4695 1812 4696 1813 4697 1814 4698 1815 4701 1818 4702 1819 4703 1820 4705 1821 4706 1822 4708 1823 4711 1825 4712 1826 4713 1827 4715 1829 4716 1830 4719 1833 4721 1835 4722 1836 4727 1840 4728 1841 4733 1848 4734 1849 4736 1850 4738 1851 4740 1852 4742 1853 4748 2064 4749 2065 4750 2064 4752 2074 4753 2075 4754 2076 4755 2077 4758 2078 4761 2081 4764 2078 4766 2086 4767 2087 4768 2088 4771 2087 4773 2092 4774 2093 4775 2092 4777 2685 4779 2687 4780 2688 4783 0", {"rules.rivet", 0, "look.rivet", 368, "arena.rivet", 410, "rivet/note.rivet", 718, "rivet/hits.rivet", 732, "fighter.rivet", 793, "combat.rivet", 898, "rivet/round.rivet", 1036, "shots.rivet", 1055, "weapons.rivet", 1378, "rivet/prelude.rivet", 1587, "round.rivet", 1609, "shop.rivet", 1854, "rivet/time.rivet", 2062, "screen.rivet", 2094, "main.rivet", 2681}, debug.info(1, "l") - 12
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
	rivet_set(), -- Fighter.kills
	false,
	false,
	rivet_set(), -- Fighter.wins
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- Beacon.hp
	rivet_set(), -- Relay.side
	rivet_set(), -- Relay.hp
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

local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })

	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end

		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true

			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end

	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)

	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end

rivet_watch_tag("Beacon", "BasePart", "hp", rivet_shows[33])
rivet_watch_tag("Relay", "BasePart", "side", rivet_shows[34])
rivet_watch_tag("Relay", "BasePart", "hp", rivet_shows[35])
local rivet_names_Side = {"Red", "Blue"}

local function rivet_Beacon_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Beacon_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1000
end

local function rivet_Relay_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Relay_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 300
end

local function rivet_Turret_side(i: Instance): any
	local v = i:GetAttribute("side")
	local c = if type(v) == "string" then table.find(rivet_names_Side, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Turret_hp(i: Instance): any
	local v = i:GetAttribute("hp")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 80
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

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_buy_weapon = Instance.new("RemoteEvent")
remote_buy_weapon.Name = "buy_weapon"
remote_buy_weapon.Parent = rivet_remotes
local remote_buy_ability = Instance.new("RemoteEvent")
remote_buy_ability.Name = "buy_ability"
remote_buy_ability.Parent = rivet_remotes
local remote_hold = Instance.new("RemoteEvent")
remote_hold.Name = "hold"
remote_hold.Parent = rivet_remotes
local remote_fell = Instance.new("RemoteEvent")
remote_fell.Name = "fell"
remote_fell.Parent = rivet_remotes
local remote_shots_flew = Instance.new("RemoteEvent")
remote_shots_flew.Name = "shots_flew"
remote_shots_flew.Parent = rivet_remotes
local remote_shots_landed = Instance.new("RemoteEvent")
remote_shots_landed.Name = "shots_landed"
remote_shots_landed.Parent = rivet_remotes
local remote_ring = Instance.new("RemoteEvent")
remote_ring.Name = "ring"
remote_ring.Parent = rivet_remotes
local remote_fire = Instance.new("RemoteEvent")
remote_fire.Name = "fire"
remote_fire.Parent = rivet_remotes
local remote_use_ability = Instance.new("RemoteEvent")
remote_use_ability.Name = "use_ability"
remote_use_ability.Parent = rivet_remotes
local remote_pick = Instance.new("RemoteEvent")
remote_pick.Name = "pick"
remote_pick.Parent = rivet_remotes
local remote_pick_any = Instance.new("RemoteEvent")
remote_pick_any.Name = "pick_any"
remote_pick_any.Parent = rivet_remotes
local remote_set_ready = Instance.new("RemoteEvent")
remote_set_ready.Name = "set_ready"
remote_set_ready.Parent = rivet_remotes
local remote_synced_red_kills = Instance.new("RemoteEvent")
remote_synced_red_kills.Name = "synced_red_kills"
remote_synced_red_kills.Parent = rivet_remotes
local remote_synced_blue_kills = Instance.new("RemoteEvent")
remote_synced_blue_kills.Name = "synced_blue_kills"
remote_synced_blue_kills.Parent = rivet_remotes
local remote_synced_round = Instance.new("RemoteEvent")
remote_synced_round.Name = "synced_round"
remote_synced_round.Parent = rivet_remotes
local remote_synced_board = Instance.new("RemoteEvent")
remote_synced_board.Name = "synced_board"
remote_synced_board.Parent = rivet_remotes
local remote_synced_results = Instance.new("RemoteEvent")
remote_synced_results.Name = "synced_results"
remote_synced_results.Parent = rivet_remotes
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

local remote_buy_weapon_limit = rivet_limit(4)
local remote_buy_ability_limit = rivet_limit(4)
local remote_hold_limit = rivet_limit(6)
local remote_fire_limit = rivet_limit(12)
local remote_use_ability_limit = rivet_limit(4)
local remote_pick_limit = rivet_limit(4)
local remote_pick_any_limit = rivet_limit(4)
local remote_set_ready_limit = rivet_limit(4)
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

	function rivet_unpack.buy_weapon(b, x)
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

	function rivet_unpack.buy_ability(b, x)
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

	function rivet_unpack.hold(b, x)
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

	function rivet_pack.fell(a1)
		local at = 0
		at = str(at, a1.by)
		at = str(at, a1.who)
		at = str(at, a1.with)

		if at + 1 > room then
			grow(at + 1)
		end

		buffer.writeu8(out, at, a1.side)
		at += 1
		return taken(at)
	end

	@native function rivet_pack.shots_flew(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 42 > room then
			grow(at + 8 + n4 * 42)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3.id)
			buffer.writeu8(out, at, v3.weapon)
			buffer.writeu8(out, at + 1, v3.side)
			local p5 = v3.at
			buffer.writef32(out, at + 2, p5.X)
			buffer.writef32(out, at + 6, p5.Y)
			buffer.writef32(out, at + 10, p5.Z)
			local p6 = v3.speed
			buffer.writef32(out, at + 14, p6.X)
			buffer.writef32(out, at + 18, p6.Y)
			buffer.writef32(out, at + 22, p6.Z)
			at += 26
		end

		return taken(at)
	end

	@native function rivet_pack.shots_landed(a1)
		local at = 0
		local l1 = a1
		local n4 = #l1

		if at + 8 + n4 * 37 > room then
			grow(at + 8 + n4 * 37)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = int(at, v3.id)
			local p5 = v3.at
			buffer.writef32(out, at, p5.X)
			buffer.writef32(out, at + 4, p5.Y)
			buffer.writef32(out, at + 8, p5.Z)
			buffer.writef64(out, at + 12, v3.blast)
			buffer.writeu8(out, at + 20, v3.side)
			at += 21
		end

		return taken(at)
	end

	function rivet_unpack.pick(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 1 then
			return false
		end

		return true, a1
	end

	function rivet_pack.synced_red_kills(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_blue_kills(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.synced_round(a1)
		local at = 0
		buffer.writeu8(out, at, a1.stage)
		buffer.writef64(out, at + 1, a1.ends)
		at += 9
		at = int(at, a1.red_players)
		at = int(at, a1.blue_players)
		at = int(at, a1.ready)
		at = int(at, a1.waiting)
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

			if at + 65 > room then
				grow(at + 65)
			end

			buffer.writeu8(out, at, v3.side)
			at += 1
			at = int(at, v3.kills)
			at = int(at, v3.deaths)
			at = int(at, v3.hurt)
			at = int(at, v3.broke)
		end

		return taken(at)
	end

	@native function rivet_pack.synced_results(a1)
		local at = 0

		if a1.winner == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			buffer.writeu8(out, at + 1, a1.winner)
			at += 2
		end

		at = str(at, a1.best)
		local l1 = a1.rows
		local n4 = #l1

		if at + 8 > room then
			grow(at + 8)
		end

		at = uint(out, at, n4)

		for i2 = 1, n4 do
			local v3 = l1[i2]
			at = str(at, v3.name)

			if at + 65 > room then
				grow(at + 65)
			end

			buffer.writeu8(out, at, v3.side)
			at += 1
			at = int(at, v3.kills)
			at = int(at, v3.deaths)
			at = int(at, v3.hurt)
			at = int(at, v3.broke)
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

local Fighter = rivet_saved("Fighter", function()
	return {wins = 0, kills = 0, coins = 0, losses = 0, deaths = 0, guns = {[0] = 1}, powers = {[0] = true}, weapon = 0, ability = 0, packs = 0}
end, {
	{"wins", "int", nil},
	{"kills", "int", nil},
	{"coins", "int", nil},
	{"losses", "int", nil},
	{"deaths", "int", nil},
	{"guns", {key = {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, map = "int"}, nil},
	{"powers", {key = {cases = {"Dash", "Shield", "Mend", "Turret"}}, set = true}, nil},
	{"weapon", {cases = {"Blaster", "Scatter", "Lance", "Mortar"}}, nil},
	{"ability", {cases = {"Dash", "Shield", "Mend", "Turret"}}, nil},
	{"packs", "int", nil},
}, rivet_dirty)

Fighter.remote = rivet_mirror_remote("Fighter")
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	if life ~= nil then
		local heard = {}
		kind.life_keys = life
		kind.life_heard = heard

		kind.life = {
			Connect = function(_, f)
				table.insert(heard, f)
			end,
		}

		function kind.life_reset(x: any)
			local new = fresh()

			for _, k in life do
				x[k] = new[k]
			end
		end
	end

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

	local function life_ended(p: Player)
		task.defer(function()
			for _, kind in rivet_per_players do
				local x = kind.of[p]

				if x ~= nil and kind.life ~= nil then
					for _, f in kind.life_heard do
						f(p, x)
					end
				end
			end
		end)
	end

	local function watch(p: Player)
		local ends = {}

		local function each(body: Model)
			if ends[body] ~= nil then
				return
			end

			local links = {}
			local ended = false

			local function done()
				if ended then
					return
				end

				ended = true
				ends[body] = nil

				for _, c in links do
					c:Disconnect()
				end

				life_ended(p)
			end

			ends[body] = done

			local function heard(h: Instance)
				if not h:IsA("Humanoid") then
					return false
				end

				local humanoid = h :: Humanoid

				table.insert(links, humanoid:GetPropertyChangedSignal("Health"):Connect(function()
					if humanoid.Health <= 0 then
						done()
					end
				end))

				table.insert(links, humanoid.Died:Connect(done))

				if humanoid.Health <= 0 then
					done()
				end

				return true
			end

			local h = body:FindFirstChildOfClass("Humanoid")

			if h == nil or not heard(h) then
				local waiting

				waiting = body.ChildAdded:Connect(function(x)
					if heard(x) then
						waiting:Disconnect()
					end
				end)

				table.insert(links, waiting)
			end

			table.insert(links, body.Destroying:Connect(done))
		end

		p.CharacterAdded:Connect(each)

		p.CharacterRemoving:Connect(function(body)
			local f = ends[body]

			if f ~= nil then
				f()
			end
		end)

		if p.Character ~= nil then
			each(p.Character)
		end
	end

	Players.PlayerAdded:Connect(watch)

	for _, p in Players:GetPlayers() do
		watch(p)
	end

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

local Soldier = rivet_per_player(function()
	return {pick = nil, ready = false, side = nil, kills = 0, deaths = 0, hurt = 0, broke = 0, shield = 0, fire_ready = workspace:GetServerTimeNow(), ability_ready = workspace:GetServerTimeNow()}
end, { "pick", "ready", "side", "kills", "deaths", "hurt", "broke", "shield", "fire_ready", "ability_ready" }, { "shield", "fire_ready", "ability_ready" })

rivet_mirror_kind(Soldier, "Soldier", {
	{"pick", {maybe = {cases = {"Red", "Blue"}}}, nil},
	{"ready", "bool", nil},
	{"side", {maybe = {cases = {"Red", "Blue"}}}, nil},
	{"fire_ready", "number", nil},
	{"ability_ready", "number", nil},
})

rivet_per_player_start()

@native local function rivet_show_Side(value: number)
	if value == 0 then
		return "Red"
	else
		return "Blue"
	end
end

@native local function rivet_show_Weapon(value: number)
	if value == 0 then
		return "Blaster"
	elseif value == 1 then
		return "Scatter"
	elseif value == 2 then
		return "Lance"
	else
		return "Mortar"
	end
end

@native local function rivet_show_Ability(value: number)
	if value == 0 then
		return "Dash"
	elseif value == 1 then
		return "Shield"
	elseif value == 2 then
		return "Mend"
	else
		return "Turret"
	end
end

@native local function Side_other(self: number)
	if self == 0 then
		return 1
	else
		return 0
	end
end

@native local function Weapon_gun(self: number)
	if self == 0 then
		return {damage = 14, speed = 110, reach = 180, wait = 0.35, pellets = 1, spread = 0, splash = 0, drops = false, pierces = false, walls = 1}
	elseif self == 1 then
		return {damage = 8, speed = 140, reach = 70, wait = 0.9, pellets = 6, spread = 4, splash = 0, drops = false, pierces = false, walls = 1}
	elseif self == 2 then
		return {damage = 40, speed = 420, reach = 320, wait = 1.4, pierces = true, pellets = 1, spread = 0, splash = 0, drops = false, walls = 1}
	else
		return {damage = 50, speed = 75, reach = 260, wait = 2.2, splash = 12, drops = true, walls = 1.5, pellets = 1, spread = 0, pierces = false}
	end
end

function rivet_top.Weapon_says(self: number)
	if self == 0 then
		return "Steady orbs. Good at any range."
	elseif self == 1 then
		return "Six pellets at once. Deadly up close."
	elseif self == 2 then
		return "A fast bolt through everyone in its way."
	else
		return "A shell that lands where you aim. Breaks beacons."
	end
end

local function Weapon_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 60
	elseif self == 2 then
		return 120
	else
		return 200
	end
end

function rivet_top.Ability_says(self: number)
	if self == 0 then
		return "A quick jump the way you face."
	elseif self == 1 then
		return "A bubble that stops enemy shots for 4 s."
	elseif self == 2 then
		return "Heals you and your side near you."
	else
		return "A turret that fires at enemies for 12 s."
	end
end

function rivet_top.Ability_cooldown(self: number)
	if self == 0 then
		return 4
	elseif self == 1 then
		return 14
	elseif self == 2 then
		return 12
	else
		return 20
	end
end

local function Ability_price(self: number)
	if self == 0 then
		return 0
	elseif self == 1 then
		return 80
	elseif self == 2 then
		return 80
	else
		return 150
	end
end

Soldier.life:Connect(rivet_thread("`on` at arena.rivet:29", function(player, soldier_: {any})
	Soldier.life_reset(soldier_)
	rivet_dirty(Soldier, soldier_)
end, true))

local function damage(weapon: number, level: number, flown: number)
	local g: {any} = Weapon_gun(weapon)
	local full: number = g.damage * (1 + (level - 1) * 0.12)
	local g_reach: number = g.reach
	local near: number = g_reach / 3

	if g.drops or flown <= near then
		local _1 = math.round(full)
		if _1 * 0 ~= 0 then rivet_whole("math.round") end
		return _1
	end

	local past: number = math.min(1, (flown - near) / (g_reach - near))
	local _2 = math.round(full * (1 - past / 2))
	if _2 * 0 ~= 0 then rivet_whole("math.round") end
	return _2
end

@native local function blast(full: number, d: number, radius: number)
	if d > radius then
		return 0
	end

	local _3 = math.round(full * (1 - d / radius / 2))
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	return _3
end

local function beacon_damage(damage_: number, relays: number)
	return if relays > 0 then damage_ // 2 else damage_
end

@native local function pellet(aim: vector, i: number, pellets: number, spread: number)
	local turn: number = math.rad((i - (pellets + 1) / 2) * spread)
	local c: number = math.cos(turn)
	local s: number = math.sin(turn)
	local aim_X: number = aim.X
	local aim_Z: number = aim.Z
	return Vector3.new(aim_X * c - aim_Z * s, aim.Y, aim_X * s + aim_Z * c)
end

@native local function fly(at: vector, speed: vector, dt: number)
	return at + speed * dt
end

@native local function fall(speed: vector, dt: number, drops: boolean)
	return if drops then speed - Vector3.new(0, 60 * dt, 0) else speed
end

local function lob(from: vector, to: vector, across: number, reach: number)
	local flat: vector = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local flat_Magnitude: number = vector.magnitude(flat)
	local far: number = math.clamp(flat_Magnitude, 4, reach * 0.6)
	local way: vector = if flat_Magnitude > 0.01 then vector.normalize(flat) else Vector3.new(1, 0, 0)
	local t: number = far / across
	local up: number = 60 * t / 2 + (to.Y - from.Y) / t
	return way * across + Vector3.new(0, up, 0)
end

local function covers()
	return {{at = Vector3.new(-24, 3, -40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(24, 3, -40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(-24, 3, 40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(24, 3, 40), size = Vector3.new(4, 6, 16)}, {at = Vector3.new(0, 4, 0), size = Vector3.new(6, 8, 24)}, {at = Vector3.new(-60, 3, 0), size = Vector3.new(14, 6, 4)}, {at = Vector3.new(60, 3, 0), size = Vector3.new(14, 6, 4)}, {at = Vector3.new(-80, 5, -55), size = Vector3.new(12, 10, 12)}, {at = Vector3.new(80, 5, 55), size = Vector3.new(12, 10, 12)}}
end

function rivet_top.inside(at: vector, box: {any})
	local box_at: vector = box.at
	local box_size: vector = box.size
	return math.abs(at.X - box_at.X) <= box_size.X / 2 and math.abs(at.Y - box_at.Y) <= box_size.Y / 2 and math.abs(at.Z - box_at.Z) <= box_size.Z / 2
end

@native local function blocked(at: vector, boxes: {any})
	local _4 = at.Y < 0

	if not _4 then
		local _5 = nil

		for _, box: {any} in boxes do
			if rivet_top.inside(at, box) then
				_5 = box
				break
			end
		end

		_4 = _5 ~= nil
	end

	return _4
end

@native local function pick_side(wants: number?, red: number, blue: number)
	if wants == 0 and red <= blue then
		return 0
	end

	if wants == 1 and blue <= red then
		return 1
	end

	return if blue < red then 1 else 0
end

local function upgrade_price(level: number)
	local _6 = math.round(30 * 2 ^ (level - 2))
	if _6 * 0 ~= 0 then rivet_whole("math.round") end
	return _6
end

local function over(red: number, blue: number, seconds_left: number)
	return red <= 0 or blue <= 0 or seconds_left <= 0
end

local function winner(red: number, blue: number, red_kills: number, blue_kills: number)
	if red ~= blue then
		return if red > blue then 0 else 1
	end

	if red_kills ~= blue_kills then
		return if red_kills > blue_kills then 0 else 1
	end

	return nil
end

@native local function reward(won: boolean, draw: boolean)
	return if won then 40 else if draw then 20 else 10
end

@native local function score(kills_: number, deaths: number, hurt_: number, broke: number)
	return kills_ * 100 + hurt_ + broke - deaths * 25
end

local RED: Color3 = Color3.fromRGB(220, 64, 64)
local BLUE: Color3 = Color3.fromRGB(64, 128, 235)
local GOLD: Color3 = Color3.fromRGB(240, 196, 80)
local PANEL: Color3 = Color3.fromRGB(26, 28, 36)
local DARK: Color3 = Color3.fromRGB(16, 17, 22)
local GREY: Color3 = Color3.fromRGB(92, 94, 104)
local GREEN: Color3 = Color3.fromRGB(70, 170, 100)
local LIGHT: Color3 = Color3.fromRGB(238, 238, 232)
local SLATE: Color3 = Color3.fromRGB(70, 74, 86)
rivet_top.ROBUX = Color3.fromRGB(0, 176, 111)

@native local function side_color(side: number)
	if side == 0 then
		return RED
	else
		return BLUE
	end
end

@native local function maybe_color(side: number?)
	return if side ~= nil then side_color(side) else GREY
end

@native function rivet_top.shot_size(weapon: number)
	if weapon == 0 then
		return 1.6
	elseif weapon == 1 then
		return 0.8
	elseif weapon == 2 then
		return 1
	else
		return 2.4
	end
end

@native local function ability_color(ability: number)
	if ability == 0 then
		return GOLD
	elseif ability == 1 then
		return Color3.fromRGB(120, 200, 255)
	elseif ability == 2 then
		return GREEN
	else
		return Color3.fromRGB(200, 150, 255)
	end
end

local LOBBY: vector = Vector3.new(0, 160, 0)
rivet_top.red_team = Instance.new("Team")
rivet_top.red_team.Name = "Red"
rivet_top.red_team.TeamColor = BrickColor.Red()
rivet_top.red_team.AutoAssignable = false
rivet_top.red_team.Parent = Teams
rivet_top.blue_team = Instance.new("Team")
rivet_top.blue_team.Name = "Blue"
rivet_top.blue_team.TeamColor = BrickColor.Blue()
rivet_top.blue_team.AutoAssignable = false
rivet_top.blue_team.Parent = Teams

@native function rivet_top.team_of(side: number)
	if side == 0 then
		return rivet_top.red_team
	else
		return rivet_top.blue_team
	end
end

local function base_x(side: number)
	return if side == 0 then -130 else 130
end

@native function rivet_top.spawn_at(side: number)
	return Vector3.new(base_x(side) * 0.88, 4, 0)
end

@native local function count(side: number)
	local n: number = 0

	for _, player in rivet_playing() do
		local _7
		local it: {any}? = Soldier.of[player]

		if it ~= nil then
			_7 = it.side
		else
			_7 = nil
		end

		if _7 == side then
			n += 1
		end
	end

	return n
end

@native function rivet_top.beacon_of(side: number)
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == side then
			return beacon_
		end
	end

	return nil
end

local function beacon_hp(side: number)
	local _9
	local it_ = rivet_top.beacon_of(side)

	if it_ ~= nil then
		_9 = rivet_Beacon_hp(it_)
	else
		_9 = nil
	end

	local _8 = _9

	if _8 == nil then
		_8 = 0
	end

	return _8
end

@native function rivet_top.relays_up(side: number)
	local n: number = 0

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == side and rivet_Relay_hp(relay_) > 0 then
			n += 1
		end
	end

	return n
end

rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:110", function(beacon_)
	local color: Color3 = side_color(rivet_Beacon_side(beacon_))

	do
		local _10 = Instance.new("Part")
		_10.Name = "Core"
		_10.Shape = Enum.PartType.Ball
		_10.Size = beacon_.Size * 0.7
		_10.CFrame = beacon_.CFrame
		_10.Color = color
		_10.Material = Enum.Material.Neon

		local function _11()
			if rivet_Beacon_hp(beacon_) > 0 then
				_10.Transparency = 0
			else
				_10.Transparency = 1
			end
		end

		rivet_follow(_10, _11, rivet_shows[33])
		_10.Anchored = true
		_10.CanCollide = false
		_10.CanQuery = false
		_10.Parent = beacon_
	end

	do
		local _12 = Instance.new("PointLight")
		_12.Color = color
		_12.Range = 32

		local function _13()
			if rivet_Beacon_hp(beacon_) > 0 then
				_12.Brightness = 3
			else
				_12.Brightness = 0
			end
		end

		rivet_follow(_12, _13, rivet_shows[33])
		_12.Parent = beacon_
	end
end, true))

rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:135", function(relay_)
	do
		local _14 = Instance.new("PointLight")

		local function _15()
			_14.Color = side_color(rivet_Relay_side(relay_))
		end

		rivet_follow(_14, _15, rivet_shows[34])
		_14.Range = 16

		local function _16()
			if rivet_Relay_hp(relay_) > 0 then
				_14.Brightness = 2
			else
				_14.Brightness = 0
			end
		end

		rivet_follow(_14, _16, rivet_shows[35])
		_14.Parent = relay_
	end

	relay_.Transparency = 0.1
end, true))

function rivet_top.beacon(side: number)
	local part = Instance.new("Part")
	part.Name = rivet_show_Side(side) .. "Beacon"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(11, 11, 11)
	part.CFrame = CFrame.new(Vector3.new(base_x(side) * 1.07, 8, 0))
	part.Color = side_color(side)
	part.Material = Enum.Material.Glass
	part.Transparency = 0.5
	part.Anchored = true
	part.Parent = workspace
	rivet_tag(part, "Beacon", "side", rivet_names_Side[side + 1], "hp", 1000)
end

function rivet_top.relay(side: number, z: number)
	local part = Instance.new("Part")
	part.Name = rivet_show_Side(side) .. "Relay"
	part.Size = Vector3.new(3, 9, 3)
	part.CFrame = CFrame.new(Vector3.new(base_x(side) * 0.8, 4.5, z))
	part.Color = side_color(side)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.Parent = workspace
	rivet_tag(part, "Relay", "side", rivet_names_Side[side + 1], "hp", 300)
end

function rivet_top.base(side: number)
	do
		local _17 = Instance.new("Part")
		_17.Name = "Base"
		_17.Size = Vector3.new(50, 1, 90)
		_17.CFrame = CFrame.new(Vector3.new(base_x(side) * 0.96, 0.6, 0))
		_17.Color = side_color(side)
		_17.Material = Enum.Material.Glass
		_17.Transparency = 0.4
		_17.Anchored = true
		_17.Parent = workspace
	end

	do
		local _18 = Instance.new("SpawnLocation")
		_18.Name = rivet_show_Side(side) .. "Spawn"
		_18.Size = Vector3.new(10, 1, 10)
		_18.CFrame = CFrame.new(rivet_top.spawn_at(side) - Vector3.new(0, 3, 0))
		_18.TeamColor = rivet_top.team_of(side).TeamColor
		_18.Neutral = false
		_18.AllowTeamChangeOnTouch = false
		_18.Duration = 3
		_18.Anchored = true
		_18.Parent = workspace
	end

	rivet_top.beacon(side)
	rivet_top.relay(side, -36)
	rivet_top.relay(side, 36)
end

@native function rivet_top.build_arena()
	Players.RespawnTime = 5

	do
		local _19 = Instance.new("Part")
		_19.Name = "Field"
		_19.Size = Vector3.new(320, 2, 170)
		_19.CFrame = CFrame.new(Vector3.new(0, -1, 0))
		_19.Color = Color3.fromRGB(64, 92, 70)
		_19.Material = Enum.Material.Grass
		_19.Anchored = true
		_19.Parent = workspace
	end

	for _, box: {any} in covers() do
		do
			local _20 = Instance.new("Part")
			_20.Name = "Cover"
			_20.Size = box.size
			_20.CFrame = CFrame.new(box.at)
			_20.Color = SLATE
			_20.Material = Enum.Material.Concrete
			_20.Anchored = true
			_20.Parent = workspace
		end
	end

	rivet_top.base(0)
	rivet_top.base(1)
	local part_ = Instance.new("Part")
	part_.Name = "Lobby"
	part_.Size = Vector3.new(60, 2, 60)
	part_.CFrame = CFrame.new(LOBBY - Vector3.new(0, 1, 0))
	part_.Color = SLATE
	part_.Material = Enum.Material.Marble
	part_.Anchored = true

	do
		local surfacegui = Instance.new("SurfaceGui")
		surfacegui.Face = Enum.NormalId.Top

		do
			do
				local _21 = Instance.new("TextLabel")
				_21.Text = "BEACONS"
				_21.Size = UDim2.new(1, 0, 0.3, 0)
				_21.Position = UDim2.new(0, 0, 0.35, 0)
				_21.BackgroundTransparency = 1
				_21.TextColor3 = GOLD
				_21.TextTransparency = 0.6
				_21.TextScaled = true
				_21.Font = Enum.Font.BuilderSansBold
				_21.Parent = surfacegui
			end
		end

		surfacegui.Parent = part_
	end

	part_.Parent = workspace

	do
		local _22 = Instance.new("SpawnLocation")
		_22.Name = "LobbySpawn"
		_22.Size = Vector3.new(12, 1, 12)
		_22.CFrame = CFrame.new(LOBBY + Vector3.new(0, 0.5, 0))
		_22.Color = LIGHT
		_22.Neutral = true
		_22.Anchored = true
		_22.Parent = workspace
	end
end

@native function rivet_top.mend_field()
	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		beacon_:SetAttribute("hp", 1000)
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		relay_:SetAttribute("hp", 300)
		relay_.Transparency = 0.1
		relay_.CanCollide = true
	end
end

@native function rivet_top.send_to(player, at: vector)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return
	end

	character:PivotTo(CFrame.new(at))
end

@native function rivet_top.back_to_lobby()
	rivet_reset(Soldier)
	rivet_dirty(Soldier)

	for _, player in rivet_playing() do
		player.Team = nil
		rivet_top.send_to(player, LOBBY + Vector3.new(math.random(-12, 12), 4, math.random(-12, 12)))
	end
end

rivet_top.params = RaycastParams.new()

function rivet_top.ray(from: vector, to: vector, except: {any})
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

@native local function players_near(at: vector, reach: number, except: {any})
	local near: {any} = {}
	local away: {any} = {}

	for _, player in rivet_playing() do
		local body, _23, _24 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_24.Position - at)

		if distance <= reach and _23.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _25(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _25)
	return near
end

Fighter.loaded:Connect(rivet_thread("`on` at fighter.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _26 = Instance.new("Folder")
		_26.Name = "leaderstats"
		_26.Parent = rivet_player
		rivet_board = _26
	end

	do
		local _27 = Instance.new("IntValue")
		_27.Name = "Wins"

		local function _28()
			_27.Value = rivet_it.wins
		end

		rivet_follow(_27, _28, rivet_shows[23])
		_27.Parent = rivet_board
	end

	do
		local _29 = Instance.new("IntValue")
		_29.Name = "Kills"

		local function _30()
			_29.Value = rivet_it.kills
		end

		rivet_follow(_29, _30, rivet_shows[20])
		_29.Parent = rivet_board
	end
end, true))

local function buy_weapon(player, rivet_b)
	if not remote_buy_weapon_limit(player) then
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
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local name: string = rivet_show_Weapon(weapon)
	local level: number? = fighter.guns[weapon]

	if level ~= nil then
		if level >= 5 then
			remote_tell:FireClient(player, `Your {rivet_rich(name)} is at its best`)
			return
		end

		local cost: number = upgrade_price(level + 1)
		local fighter_coins: number = fighter.coins

		if fighter_coins < cost then
			remote_tell:FireClient(player, `{rivet_rich(name)} {level + 1}: {cost} coins, and you have {fighter_coins}`)
			return
		end

		fighter.coins -= cost
		rivet_dirty(Fighter, fighter)
		fighter.guns[weapon] = level + 1
		rivet_dirty(Fighter, fighter)
		remote_tell:FireClient(player, `{rivet_rich(name)} {level + 1}: every shot hits harder`)
		return
	end

	local cost: number = Weapon_price(weapon)
	local fighter_coins_: number = fighter.coins

	if fighter_coins_ < cost then
		remote_tell:FireClient(player, `The {rivet_rich(name)}: {cost} coins, and you have {fighter_coins_}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.guns[weapon] = 1
	rivet_dirty(Fighter, fighter)
	fighter.weapon = weapon
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `The {rivet_rich(name)} is yours, and in your hands`)
end

remote_buy_weapon.OnServerEvent:Connect(rivet_thread("remote `buy_weapon`", buy_weapon, true, nil, 1))
rivet_said[1] = {"buy_weapon", rivet_unpack.buy_weapon, {"Blaster", "Scatter", "Lance", "Mortar"}}

local function buy_ability(player, rivet_b)
	if not remote_buy_ability_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local ability = buffer.readu8(rivet_b, rivet_at)

	if ability > 3 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local name: string = rivet_show_Ability(ability)

	if fighter.powers[ability] ~= nil then
		fighter.ability = ability
		rivet_dirty(Fighter, fighter)
		remote_tell:FireClient(player, `{rivet_rich(name)} is ready on Q`)
		return
	end

	local cost: number = Ability_price(ability)
	local fighter_coins__: number = fighter.coins

	if fighter_coins__ < cost then
		remote_tell:FireClient(player, `{rivet_rich(name)}: {cost} coins, and you have {fighter_coins__}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.powers[ability] = true
	rivet_dirty(Fighter, fighter)
	fighter.ability = ability
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `{rivet_rich(name)} is yours, ready on Q`)
end

remote_buy_ability.OnServerEvent:Connect(rivet_thread("remote `buy_ability`", buy_ability, true, nil, 2))
rivet_said[2] = {"buy_ability", rivet_unpack.buy_ability, {"Dash", "Shield", "Mend", "Turret"}}

local function hold(player, rivet_b)
	if not remote_hold_limit(player) then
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
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, rivet_b
	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	if fighter.guns[weapon] == nil then
		remote_tell:FireClient(player, `Buy the {rivet_rich(rivet_show_Weapon(weapon))} in the shop (B) first`)
		return
	end

	fighter.weapon = weapon
	rivet_dirty(Fighter, fighter)
end

remote_hold.OnServerEvent:Connect(rivet_thread("remote `hold`", hold, true, nil, 3))
rivet_said[3] = {"hold", rivet_unpack.hold, {"Blaster", "Scatter", "Lance", "Mortar"}}

local function coin_pack(player, fighter: {any})
	fighter.coins += 250
	rivet_dirty(Fighter, fighter)
	fighter.packs += 1
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, `Thank you! +{250} coins`)
end

local red_kills: number = 0
rivet_syncs[1] = rivet_sync(function() return red_kills end, function(v) remote_synced_red_kills:FireAllClients(rivet_pack.synced_red_kills(v)) end, function(p, v) remote_synced_red_kills:FireClient(p, rivet_pack.synced_red_kills(v)) end)
local blue_kills: number = 0
rivet_syncs[2] = rivet_sync(function() return blue_kills end, function(v) remote_synced_blue_kills:FireAllClients(rivet_pack.synced_blue_kills(v)) end, function(p, v) remote_synced_blue_kills:FireClient(p, rivet_pack.synced_blue_kills(v)) end)

local function soldier(player)
	local _31 = player

	if _31 == nil then
		return nil
	end

	return Soldier.of[_31]
end

@native local function body_of(player)
	local body, _32 = rivet_is_Character(player.Character, false)

	if body == nil then
		return nil
	end

	return if _32.Health > 0 then body else nil
end

@native function rivet_top.shielded(at: vector, side: number)
	local now: number = os.clock()

	for _, player in players_near(at, 8, {}) do
		local soldier_: {any} = Soldier.of[player]

		if soldier_ == nil then
			continue
		end

		if soldier_.side == Side_other(side) and soldier_.shield >= now then
			return true
		end
	end

	return false
end

@native function rivet_top.hurt(player, damage_: number, by, with_: string, side: number)
	local humanoid
	local it__ = body_of(player)

	if it__ ~= nil then
		humanoid = rivet_child_sure(it__, "Humanoid")
	else
		humanoid = nil
	end

	if humanoid == nil then
		return
	end

	local fallen: {any} = Soldier.of[player]

	if fallen == nil then
		return
	end

	local fell_now: boolean = humanoid.Health - damage_ <= 0
	humanoid:TakeDamage(damage_)
	local s: {any}? = soldier(by)

	if s ~= nil then
		s.hurt += damage_
	end

	if not fell_now then
		return
	end

	fallen.deaths += 1
	local lost: {any}? = Fighter.saves[player]

	if lost ~= nil then
		lost.deaths += 1
		rivet_dirty(Fighter, lost)
	end

	if side == 0 then
		red_kills += 1
		rivet_synced(1)
	else
		blue_kills += 1
		rivet_synced(2)
	end

	local taker = by

	if taker == nil then
		return
	end

	local s: {any}? = Soldier.of[taker]

	if s ~= nil then
		s.kills += 1
	end

	remote_fell:FireAllClients(rivet_pack.fell({by = taker.DisplayName, who = player.DisplayName, with = with_, side = side}))
	local fighter: {any} = Fighter.saves[taker]

	if fighter == nil then
		return
	end

	fighter.kills += 1
	rivet_show(rivet_shows[20])
	rivet_dirty(Fighter, fighter)
	fighter.coins += 5
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(taker, `You took down {rivet_rich(player.DisplayName)}: +{5} coins`)
end

@native function rivet_top.hit_beacon(beacon_, damage_: number, by)
	local beacon_hp__: number = rivet_Beacon_hp(beacon_)

	if beacon_hp__ <= 0 then
		return
	end

	local taken: number = math.min(beacon_hp__, beacon_damage(damage_, rivet_top.relays_up(rivet_Beacon_side(beacon_))))
	beacon_:SetAttribute("hp", beacon_hp__ - taken)
	local s: {any}? = soldier(by)

	if s ~= nil then
		s.broke += taken
	end
end

@native function rivet_top.hit_relay(relay_, damage_: number, by)
	local relay_hp_: number = rivet_Relay_hp(relay_)

	if relay_hp_ <= 0 then
		return
	end

	local taken: number = math.min(relay_hp_, damage_)
	relay_:SetAttribute("hp", relay_hp_ - taken)
	local s: {any}? = soldier(by)

	if s ~= nil then
		s.broke += taken
	end

	if rivet_Relay_hp(relay_) <= 0 then
		relay_.Transparency = 0.85
		relay_.CanCollide = false
	end
end

function rivet_top.fresh_tallies()
	red_kills = 0
	rivet_synced(1)
	blue_kills = 0
	rivet_synced(2)
end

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

local shots: {any} = {}
rivet_top.COVER = covers()
local next_id: number = 0
local flew: {any} = {}
local landed: {any} = {}

Players.PlayerRemoving:Connect(rivet_thread("`on` at shots.rivet:46", @native function(player)
	for _, shot: {any} in shots do
		if shot.by == player then
			shot.by = nil
		end
	end
end, true))

@native local function launch(weapon: number, side: number, by, level: number, at: vector, speed: vector, turret: boolean)
	next_id += 1
	table.insert(shots, {id = next_id, weapon = weapon, side = side, by = by, level = level, at = at, speed = speed, turret = turret, flown = 0, last = nil, done = false})
	table.insert(flew, {id = next_id, weapon = weapon, side = side, at = at, speed = speed})
end

@native local function power(shot: {any})
	return if shot.turret then 9 else damage(shot.weapon, shot.level, shot.flown)
end

@native function rivet_top.with(shot: {any})
	return if shot.turret then "Turret" else rivet_show_Weapon(shot.weapon)
end

@native function rivet_top.burst(shot: {any}, radius: number)
	local enemy: number = Side_other(shot.side)
	local full: number = power(shot)
	local _33 = math.round(full * Weapon_gun(shot.weapon).walls)
	if _33 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _33

	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == enemy then
			local d: number = math.max(0, vector.magnitude(beacon_.Position - shot.at) - beacon_.Size.X / 2)
			local hit: number = blast(walls, d, radius)

			if hit > 0 then
				rivet_top.hit_beacon(beacon_, hit, shot.by)
			end
		end
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == enemy then
			local hit: number = blast(walls, vector.magnitude(relay_.Position - shot.at), radius)

			if hit > 0 then
				rivet_top.hit_relay(relay_, hit, shot.by)
			end
		end
	end

	for _, turret in rivet_tagged("Turret", "BasePart") do
		if rivet_Turret_side(turret) == enemy then
			local hit: number = blast(walls, vector.magnitude(turret.Position - shot.at), radius)

			if hit > 0 then
				turret:SetAttribute("hp", rivet_Turret_hp(turret) - hit)
			end
		end
	end

	for _, player in players_near(shot.at, radius, {}) do
		local _34
		local it___: {any}? = Soldier.of[player]

		if it___ ~= nil then
			_34 = it___.side
		else
			_34 = nil
		end

		if _34 ~= enemy then
			continue
		end

		local at: vector
		local it_____
		local it____ = body_of(player)

		if it____ ~= nil then
			it_____ = rivet_child_sure(it____, "HumanoidRootPart")
		else
			it_____ = nil
		end

		if it_____ ~= nil then
			at = it_____.Position
		else
			at = nil
		end

		if at == nil then
			continue
		end

		local hit: number = blast(full, vector.magnitude(at - shot.at), radius)

		if hit > 0 then
			rivet_top.hurt(player, hit, shot.by, rivet_top.with(shot), shot.side)
		end
	end
end

@native local function land(shot: {any})
	shot.done = true
	local radius: number = Weapon_gun(shot.weapon).splash

	if radius > 0 and not shot.turret then
		rivet_top.burst(shot, radius)
	end

	table.insert(landed, {id = shot.id, at = shot.at, blast = if shot.turret then 0 else radius, side = shot.side})
end

@native function rivet_top.strike(shot: {any})
	local g: {any} = Weapon_gun(shot.weapon)
	local enemy: number = Side_other(shot.side)
	local _35 = math.round(power(shot) * g.walls)
	if _35 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _35

	for _, beacon_ in rivet_tagged("Beacon", "BasePart") do
		if rivet_Beacon_side(beacon_) == enemy and vector.magnitude(beacon_.Position - shot.at) < beacon_.Size.X / 2 + 1 then
			if g.splash == 0 then
				rivet_top.hit_beacon(beacon_, walls, shot.by)
			end

			land(shot)
			return
		end
	end

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == enemy and rivet_Relay_hp(relay_) > 0 and vector.magnitude(relay_.Position - shot.at) < 4 then
			if g.splash == 0 then
				rivet_top.hit_relay(relay_, walls, shot.by)
			end

			land(shot)
			return
		end
	end

	for _, turret in rivet_tagged("Turret", "BasePart") do
		if rivet_Turret_side(turret) == enemy and vector.magnitude(turret.Position - shot.at) < 3 then
			if g.splash == 0 then
				turret:SetAttribute("hp", rivet_Turret_hp(turret) - walls)
			end

			land(shot)
			return
		end
	end

	for _, player in players_near(shot.at, 3.5, {}) do
		local _36
		local it______: {any}? = Soldier.of[player]

		if it______ ~= nil then
			_36 = it______.side
		else
			_36 = nil
		end

		if _36 ~= enemy or shot.last == player then
			continue
		end

		if g.splash > 0 then
			land(shot)
			return
		end

		rivet_top.hurt(player, power(shot), shot.by, rivet_top.with(shot), shot.side)

		if not g.pierces then
			land(shot)
			return
		end

		shot.last = player
	end
end

@native function rivet_top.step_shots(dt: number)
	for _, shot: {any} in shots do
		local g: {any} = Weapon_gun(shot.weapon)
		local shot_speed: vector = shot.speed
		local shot_at: vector = fly(shot.at, shot_speed, dt)
		shot.at = shot_at
		shot.flown += vector.magnitude(shot_speed) * dt
		shot.speed = fall(shot_speed, dt, g.drops)

		if rivet_top.shielded(shot_at, shot.side) or blocked(shot.at, rivet_top.COVER) or shot.flown > g.reach then
			land(shot)
		else
			rivet_top.strike(shot)
		end
	end

	do
		local _37 = 0

		for _38 = 1, #shots do
			local shot = shots[_38]

			if not shot.done then
				_37 += 1
				shots[_37] = shot
			end
		end

		for _38 = #shots, _37 + 1, -1 do
			shots[_38] = nil
		end
	end

	if #flew > 0 then
		remote_shots_flew:FireAllClients(rivet_pack.shots_flew(flew))
		flew = {}
	end

	if #landed > 0 then
		remote_shots_landed:FireAllClients(rivet_pack.shots_landed(landed))
		landed = {}
	end
end

@native function rivet_top.clear_shots()
	for _, shot: {any} in shots do
		table.insert(landed, {id = shot.id, at = shot.at, blast = 0, side = shot.side})
	end

	table.clear(shots)

	if #landed > 0 then
		remote_shots_landed:FireAllClients(rivet_pack.shots_landed(landed))
		landed = {}
	end
end

local fighting: boolean = false

@native local function fire(player, at: vector)
	if not fighting then
		return
	end

	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	local side: number = soldier_.side

	if side == nil then
		return
	end

	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local root
	local it_______ = body_of(player)

	if it_______ ~= nil then
		root = rivet_child_sure(it_______, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local weapon: number = fighter.weapon
	local level: number = fighter.guns[weapon]

	if level == nil then
		return
	end

	local g: {any} = Weapon_gun(weapon)
	local now: number = workspace:GetServerTimeNow()

	if now < soldier_.fire_ready then
		return
	end

	local hand: vector = root.Position + Vector3.new(0, 1.5, 0)

	if vector.magnitude(at - hand) < 1 then
		return
	end

	soldier_.fire_ready = now + g.wait
	rivet_dirty(Soldier, soldier_)
	local aim: vector = vector.normalize(at - hand)

	if g.drops then
		launch(weapon, side, player, level, hand + aim * 2, lob(hand, at, g.speed, g.reach), false)
		return
	end

	local g_pellets: number = g.pellets
	local g_spread: number = g.spread
	local g_speed: number = g.speed

	for i = 1, g_pellets do
		launch(weapon, side, player, level, hand + aim * 3, pellet(aim, i, g_pellets, g_spread) * g_speed, false)
	end
end

remote_fire.OnServerEvent:Connect(rivet_thread("remote `fire`", function(player, at)
	if not remote_fire_limit(player) then
		return
	end

	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 4, at
	fire(player, at)
end, true, nil, 4))

rivet_said[4] = {"fire", false, "v"}

local function use_ability(player)
	if not fighting then
		return
	end

	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	local side: number = soldier_.side

	if side == nil then
		return
	end

	local fighter: {any} = Fighter.saves[player]

	if fighter == nil then
		return
	end

	local root
	local it________ = body_of(player)

	if it________ ~= nil then
		root = rivet_child_sure(it________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local ability: number = fighter.ability

	if not (fighter.powers[ability] ~= nil) then
		return
	end

	local now: number = workspace:GetServerTimeNow()

	if now < soldier_.ability_ready then
		return
	end

	soldier_.ability_ready = now + rivet_top.Ability_cooldown(ability)
	rivet_dirty(Soldier, soldier_)

	if ability == 0 then
		rivet_top.dash(root)
	elseif ability == 1 then
		rivet_top.shield(soldier_, root)
	elseif ability == 2 then
		rivet_top.mend(root, side)
	else
		rivet_top.set_turret(player, root, side)
	end
end

remote_use_ability.OnServerEvent:Connect(rivet_thread("remote `use_ability`", function(player)
	if not remote_use_ability_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 5
	use_ability(player)
end, true, nil, 5))

rivet_said[5] = {"use_ability", false}

function rivet_top.dash(root)
	local look: vector = root.CFrame.LookVector
	local way: vector = vector.normalize(Vector3.new(look.X, 0, look.Z))
	root.CFrame += way * 22
end

function rivet_top.shield(soldier_: {any}, root)
	soldier_.shield = os.clock() + 4
	local bubble = Instance.new("Part")
	bubble.Name = "Shield"
	bubble.Shape = Enum.PartType.Ball
	bubble.Size = Vector3.new(16, 16, 16)
	bubble.CFrame = root.CFrame
	bubble.Color = ability_color(1)
	bubble.Material = Enum.Material.ForceField
	bubble.Transparency = 0.3
	bubble.CanCollide = false
	bubble.CanQuery = false
	bubble.Massless = true
	bubble.Parent = workspace

	do
		local _39 = Instance.new("WeldConstraint")
		_39.Part0 = root
		_39.Part1 = bubble
		_39.Parent = bubble
	end

	task.delay(4, rivet_thread("`after` at weapons.rivet:137", function()
		bubble:Destroy()
	end, true))
end

@native function rivet_top.mend(root, side: number)
	for _, player in players_near(root.Position, 18, {}) do
		local _40
		local it_________: {any}? = Soldier.of[player]

		if it_________ ~= nil then
			_40 = it_________.side
		else
			_40 = nil
		end

		if _40 ~= side then
			continue
		end

		local humanoid
		local it__________ = body_of(player)

		if it__________ ~= nil then
			humanoid = rivet_child_sure(it__________, "Humanoid")
		else
			humanoid = nil
		end

		if humanoid == nil then
			continue
		end

		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 35)
	end

	remote_ring:FireAllClients(root.Position, ability_color(2), 36)
end

function rivet_top.set_turret(player, root, side: number)
	local look: vector = root.CFrame.LookVector
	local at: vector = root.Position + vector.normalize(Vector3.new(look.X, 0, look.Z)) * 5
	local part = Instance.new("Part")
	part.Name = "Turret"
	part.Size = Vector3.new(2.5, 4, 2.5)
	part.CFrame = CFrame.new(Vector3.new(at.X, 2, at.Z))
	part.Color = side_color(side)
	part.Material = Enum.Material.Metal
	part.Anchored = true

	do
		do
			local _41 = Instance.new("Part")
			_41.Name = "Eye"
			_41.Shape = Enum.PartType.Ball
			_41.Size = Vector3.new(1.6, 1.6, 1.6)
			_41.CFrame = CFrame.new(Vector3.new(at.X, 4.4, at.Z))
			_41.Color = ability_color(3)
			_41.Material = Enum.Material.Neon
			_41.Anchored = true
			_41.CanCollide = false
			_41.Parent = part
		end
	end

	part.Parent = workspace
	local turret = rivet_tag(part, "Turret", "side", rivet_names_Side[side + 1], "hp", 80)

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at weapons.rivet:184", @native function()
		local ends: number = os.clock() + 12

		while os.clock() < ends and rivet_Turret_hp(turret) > 0 and fighting do
			task.wait(0.6)
			local eye: vector = turret.Position + Vector3.new(0, 2.4, 0)
			local target: vector = rivet_top.nearest(eye, Side_other(side))

			if target == nil then
				continue
			end

			local aim: vector = vector.normalize(target - eye)
			launch(0, side, player, 1, eye + aim * 2, aim * Weapon_gun(0).speed, true)
		end

		part:Destroy()
	end)), part))
end

function rivet_top.nearest(from: vector, enemy: number)
	local _42 = players_near(from, 70, {})

	local function _43(p)
		local _44
		local it___________: {any}? = Soldier.of[p]

		if it___________ ~= nil then
			_44 = it___________.side
		else
			_44 = nil
		end

		return _44 == enemy
	end

	local _45 = _43
	local _46 = nil

	for _, _47 in _42 do
		if _45(_47) then
			_46 = _47
			break
		end
	end

	local player = _46

	if player == nil then
		return nil
	end

	local it_____________
	local it____________ = body_of(player)

	if it____________ ~= nil then
		it_____________ = rivet_child_sure(it____________, "HumanoidRootPart")
	else
		it_____________ = nil
	end

	if it_____________ ~= nil then
		return it_____________.Position
	else
		return nil
	end
end

@native function rivet_top.clear_turrets()
	for _, turret in rivet_tagged("Turret", "BasePart") do
		turret:Destroy()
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

local round: {any} = {stage = 0, ends = workspace:GetServerTimeNow(), red_players = 0, blue_players = 0, ready = 0, waiting = 0}
rivet_syncs[3] = rivet_sync(function() return round end, function(v) remote_synced_round:FireAllClients(rivet_pack.synced_round(v)) end, function(p, v) remote_synced_round:FireClient(p, rivet_pack.synced_round(v)) end)
rivet_top.board = {}
rivet_syncs[4] = rivet_sync(function() return rivet_top.board end, function(v) remote_synced_board:FireAllClients(rivet_pack.synced_board(v)) end, function(p, v) remote_synced_board:FireClient(p, rivet_pack.synced_board(v)) end)
local results: {any} = {winner = nil, best = "", rows = {}}
rivet_syncs[5] = rivet_sync(function() return results end, function(v) remote_synced_results:FireAllClients(rivet_pack.synced_results(v)) end, function(p, v) remote_synced_results:FireClient(p, rivet_pack.synced_results(v)) end)

local function pick(player, rivet_b)
	if not remote_pick_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local side = buffer.readu8(rivet_b, rivet_at)

	if side > 1 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 6, rivet_b
	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	if not fighting then
		soldier_.pick = side
		rivet_dirty(Soldier, soldier_)
	end
end

remote_pick.OnServerEvent:Connect(rivet_thread("remote `pick`", pick, true, nil, 6))
rivet_said[6] = {"pick", rivet_unpack.pick, {"Red", "Blue"}}

local function pick_any(player)
	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	if not fighting then
		soldier_.pick = nil
		rivet_dirty(Soldier, soldier_)
	end
end

remote_pick_any.OnServerEvent:Connect(rivet_thread("remote `pick_any`", function(player)
	if not remote_pick_any_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 7
	pick_any(player)
end, true, nil, 7))

rivet_said[7] = {"pick_any", false}

local function set_ready(player, ok: boolean)
	local soldier_: {any} = Soldier.of[player]

	if soldier_ == nil then
		return
	end

	if not fighting then
		soldier_.ready = ok
		rivet_dirty(Soldier, soldier_)
	end
end

remote_set_ready.OnServerEvent:Connect(rivet_thread("remote `set_ready`", function(player, ok)
	if not remote_set_ready_limit(player) then
		return
	end

	if not (type(ok) == "boolean") then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 8, ok
	set_ready(player, ok)
end, true, nil, 8))

rivet_said[8] = {"set_ready", false, "v"}
local won: number? = nil

@native function rivet_top.picked_count(side: number)
	local n: number = 0

	for _, player in rivet_playing() do
		local _48
		local it______________: {any}? = Soldier.of[player]

		if it______________ ~= nil then
			_48 = it______________.pick
		else
			_48 = nil
		end

		if _48 == side then
			n += 1
		end
	end

	return n
end

@native function rivet_top.ready_count()
	local n: number = 0

	for _, player in rivet_playing() do
		local _49
		local it_______________: {any}? = Soldier.of[player]

		if it_______________ ~= nil then
			_49 = it_______________.ready
		else
			_49 = nil
		end

		if _49 == true then
			n += 1
		end
	end

	return n
end

@native function rivet_top.rows()
	local out: {any} = {}

	for _, player in rivet_playing() do
		local s: {any} = Soldier.of[player]

		if s == nil then
			continue
		end

		local side: number = s.side

		if side == nil then
			continue
		end

		table.insert(out, {name = player.DisplayName, side = side, kills = s.kills, deaths = s.deaths, hurt = s.hurt, broke = s.broke})
		rivet_synced(4)
		rivet_synced(5)
	end

	return out
end

@native function rivet_top.best_of(list: {any})
	local best: string = ""
	local high: number = -1000000

	for _, row: {any} in list do
		local s: number = score(row.kills, row.deaths, row.hurt, row.broke)

		if s > high then
			high = s
			best = row.name
		end
	end

	return best
end

@native function rivet_top.split_sides()
	for _, player in rivet_playing() do
		local soldier_: {any} = Soldier.of[player]

		if soldier_ == nil then
			continue
		end

		local side: number = pick_side(soldier_.pick, count(0), count(1))
		soldier_.side = side
		rivet_dirty(Soldier, soldier_)
		player.Team = rivet_top.team_of(side)
		rivet_top.send_to(player, rivet_top.spawn_at(side) + Vector3.new(math.random(-6, 6), 0, math.random(-10, 10)))
	end
end

@native function rivet_top.finish()
	round.stage = 3
	rivet_synced(3)
	fighting = false
	won = winner(beacon_hp(0), beacon_hp(1), red_kills, blue_kills)
	local list: {any} = rivet_top.rows()
	results = {winner = won, best = rivet_top.best_of(list), rows = list}
	rivet_synced(5)

	for _, player in rivet_playing() do
		local side: number
		local it________________: {any}? = Soldier.of[player]

		if it________________ ~= nil then
			side = it________________.side
		else
			side = nil
		end

		if side == nil then
			continue
		end

		local fighter: {any} = Fighter.saves[player]

		if fighter == nil then
			continue
		end

		local coins: number = reward(won == side, won == nil)
		fighter.coins += coins
		rivet_dirty(Fighter, fighter)

		if won == side then
			fighter.wins += 1
			rivet_show(rivet_shows[23])
			rivet_dirty(Fighter, fighter)
		elseif won ~= nil then
			fighter.losses += 1
			rivet_dirty(Fighter, fighter)
		end

		local result: string = if won == nil then "A draw" else if won == side then "Your beacon held. You win!" else rivet_show_Side(side) .. " lost this one"
		remote_tell:FireClient(player, `{rivet_rich(result)} +{coins} coins`)
	end
end

@native function rivet_top.play_match()
	won = nil
	rivet_top.mend_field()
	rivet_top.fresh_tallies()
	rivet_top.split_sides()
	round.stage = 2
	rivet_synced(3)
	fighting = true
	round.ends = workspace:GetServerTimeNow() + 240
	rivet_synced(3)
	local fight = Instance.new("Folder")
	fight.Name = "Fight"
	fight.Parent = workspace

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:193", @native function(dt: number)
		rivet_top.step_shots(dt)
	end, true)), fight)

	while not over(beacon_hp(0), beacon_hp(1), round.ends - workspace:GetServerTimeNow()) do
		task.wait(0.1)
	end

	rivet_top.finish()
	fight:Destroy()
	rivet_top.clear_shots()
	rivet_top.clear_turrets()
	task.wait(10)
	rivet_top.back_to_lobby()
end

@native function rivet_top.run_matches()
	while true do
		round.stage = 0
		rivet_synced(3)
		rivet_top.wait_for_players(1)
		round.stage = 1
		rivet_synced(3)
		round.ends = workspace:GetServerTimeNow() + 20
		rivet_synced(3)

		while workspace:GetServerTimeNow() < round.ends do
			task.wait(1)
			local all: number = #rivet_playing()

			if all == 0 then
				break
			end

			local soon: number = workspace:GetServerTimeNow() + 3

			if rivet_top.ready_count() == all and soon < round.ends then
				round.ends = soon
				rivet_synced(3)
			end
		end

		if #rivet_playing() > 0 then
			rivet_top.play_match()
		end
	end
end

local _50 = rivet_thread("`every` at round.rivet:239", function()
	round.red_players = if fighting then count(0) else rivet_top.picked_count(0)
	rivet_synced(3)
	round.blue_players = if fighting then count(1) else rivet_top.picked_count(1)
	rivet_synced(3)
	round.ready = rivet_top.ready_count()
	rivet_synced(3)
	round.waiting = #rivet_playing()
	rivet_synced(3)
	rivet_top.board = rivet_top.rows()
	rivet_synced(4)
end, true)

rivet_top.every(0.25, _50, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

@native function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _51 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _51 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _51
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _52 = math.floor(math.max(seconds, 0) + 1e-6)
	if _52 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_52)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _53 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _53 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_53 / scale, places)
end

function rivet_top.clock_since(start: number, places: number)
	return rivet_top.clock(workspace:GetServerTimeNow() - start, places)
end

rivet_top.build_arena()

task.spawn(rivet_thread("`spawn` at main.rivet:6", function()
	rivet_top.run_matches()
end))

rivet_saved_start({Fighter}, { [3746135600] = { Fighter, "coin_pack", rivet_thread("product `coin_pack`", coin_pack, true) } })

return {
	["rules"] = {
		damage = damage,
		blast = blast,
		beacon_damage = beacon_damage,
		pellet = pellet,
		fly = fly,
		fall = fall,
		lob = lob,
		covers = covers,
		inside = rivet_top.inside,
		blocked = blocked,
		pick_side = pick_side,
		upgrade_price = upgrade_price,
		over = over,
		winner = winner,
		reward = reward,
		score = score,
		Side = {
			Red = 0,
			Blue = 1,
			other = Side_other,
		},
		Weapon = {
			Blaster = 0,
			Scatter = 1,
			Lance = 2,
			Mortar = 3,
			gun = Weapon_gun,
			says = rivet_top.Weapon_says,
			price = Weapon_price,
		},
		Ability = {
			Dash = 0,
			Shield = 1,
			Mend = 2,
			Turret = 3,
			says = rivet_top.Ability_says,
			cooldown = rivet_top.Ability_cooldown,
			price = Ability_price,
		},
	},
	["look"] = {
		side_color = side_color,
		maybe_color = maybe_color,
		shot_size = rivet_top.shot_size,
		ability_color = ability_color,
	},
	["arena"] = {
		team_of = rivet_top.team_of,
		base_x = base_x,
		spawn_at = rivet_top.spawn_at,
		count = count,
		beacon_of = rivet_top.beacon_of,
		beacon_hp = beacon_hp,
		relays_up = rivet_top.relays_up,
		build_arena = rivet_top.build_arena,
		mend_field = rivet_top.mend_field,
		send_to = rivet_top.send_to,
		back_to_lobby = rivet_top.back_to_lobby,
	},
	["combat"] = {
		body_of = body_of,
		shielded = rivet_top.shielded,
		hurt = rivet_top.hurt,
		hit_beacon = rivet_top.hit_beacon,
		hit_relay = rivet_top.hit_relay,
		fresh_tallies = rivet_top.fresh_tallies,
	},
	["shots"] = {
		launch = launch,
		step_shots = rivet_top.step_shots,
		clear_shots = rivet_top.clear_shots,
	},
	["weapons"] = {
		clear_turrets = rivet_top.clear_turrets,
	},
	["round"] = {
		run_matches = rivet_top.run_matches,
		Stage = {
			Waiting = 0,
			Starting = 1,
			Fighting = 2,
			Over = 3,
		},
	},
}
