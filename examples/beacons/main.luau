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
	local map, files, shift = "1 0 2254 802 2269 0 2355 456 2359 0 2362 575 2370 825 2382 862 2394 3 2395 8 2396 9 2397 8 2398 10 2399 8 2400 3 2402 15 2403 22 2404 23 2405 22 2406 24 2407 22 2408 25 2409 22 2410 26 2411 22 2412 15 2415 31 2416 32 2417 31 2418 33 2419 31 2420 34 2421 31 2422 35 2423 31 2424 15 2427 40 2428 41 2429 40 2430 42 2431 40 2432 43 2433 40 2434 44 2435 40 2436 15 2439 49 2440 15 2442 53 2443 60 2444 61 2445 60 2446 62 2447 60 2448 63 2449 60 2450 64 2451 60 2452 53 2455 70 2456 71 2457 70 2458 72 2459 70 2460 73 2461 70 2462 74 2463 70 2464 53 2467 79 2468 80 2469 79 2470 81 2471 79 2472 82 2473 79 2474 83 2475 79 2476 53 2479 88 2480 53 2482 126 2483 127 2484 128 2485 129 2488 131 2489 132 2494 135 2495 136 2498 135 2500 140 2501 141 2502 142 2505 145 2508 142 2510 149 2511 150 2512 149 2514 154 2515 155 2516 156 2517 157 2518 158 2523 162 2524 163 2525 162 2527 166 2528 167 2529 166 2531 171 2532 172 2533 173 2535 174 2536 175 2537 176 2538 177 2539 176 2541 187 2542 188 2543 187 2545 201 2546 202 2551 206 2552 207 2553 208 2556 211 2557 212 2558 213 2562 217 2563 213 2565 221 2566 222 2567 223 2570 226 2571 227 2574 230 2575 227 2577 234 2578 235 2581 234 2583 238 2584 239 2585 238 2587 243 2588 244 2589 245 2592 248 2593 249 2596 252 2597 249 2599 255 2600 256 2601 255 2603 266 2604 267 2605 266 2607 389 2608 390 2609 391 2610 392 2611 393 2612 394 2613 395 2614 396 2615 397 2616 398 2618 400 2619 401 2620 402 2621 401 2622 403 2623 401 2624 400 2626 407 2627 408 2628 407 2630 412 2631 413 2632 414 2633 413 2634 415 2635 413 2636 416 2637 413 2638 417 2639 413 2640 412 2642 421 2643 422 2644 423 2645 422 2646 424 2647 422 2648 425 2649 422 2650 426 2651 422 2652 421 2654 434 2655 469 2656 470 2657 471 2658 472 2659 473 2660 476 2661 477 2662 478 2663 479 2664 480 2666 483 2667 484 2668 485 2669 484 2670 486 2671 484 2672 483 2674 490 2675 491 2676 490 2678 494 2679 495 2680 494 2682 498 2683 499 2685 501 2686 502 2696 503 2700 507 2701 503 2703 510 2704 511 2705 512 2706 513 2710 517 2711 513 2713 520 2714 521 2730 520 2732 524 2733 525 2735 527 2736 528 2737 529 2741 533 2742 529 2744 537 2745 538 2747 540 2749 541 2750 542 2751 543 2752 544 2753 545 2754 546 2756 547 2765 548 2766 549 2767 550 2768 551 2769 540 2771 554 2773 555 2774 556 2776 557 2785 558 2786 554 2789 562 2790 563 2793 564 2798 565 2800 566 2809 567 2810 563 2812 570 2815 573 2816 574 2817 575 2818 576 2819 577 2820 578 2821 579 2822 580 2823 581 2824 582 2825 583 2826 586 2829 589 2830 590 2831 591 2832 592 2833 593 2834 594 2835 595 2836 596 2837 597 2838 600 2841 603 2842 604 2844 605 2845 606 2846 607 2847 608 2848 609 2849 610 2850 611 2851 612 2852 604 2854 615 2856 616 2857 617 2858 618 2859 619 2860 620 2861 621 2862 622 2863 623 2864 624 2865 615 2867 627 2868 628 2869 629 2872 633 2873 634 2875 636 2877 637 2878 638 2879 639 2880 640 2881 641 2882 642 2883 643 2884 636 2886 646 2887 647 2889 648 2890 649 2891 650 2892 651 2893 652 2894 653 2895 654 2896 647 2899 658 2900 659 2901 661 2902 662 2903 663 2904 664 2905 665 2906 666 2907 667 2909 669 2910 670 2914 671 2916 672 2917 673 2918 674 2919 675 2920 676 2921 677 2922 678 2923 679 2924 671 2928 670 2931 661 2933 684 2935 685 2936 686 2937 687 2938 688 2939 689 2940 690 2941 691 2942 684 2945 696 2946 697 2947 698 2950 701 2951 702 2952 703 2953 704 2957 709 2958 710 2964 711 2967 715 2968 716 2970 718 2971 719 2972 720 2976 747 2977 748 2978 749 2979 750 2985 752 2989 761 2990 762 2992 764 2996 765 3003 766 3006 767 3010 771 3012 764 3016 774 3017 764 3019 779 3020 780 3022 782 3023 783 3029 785 3030 786 3034 790 3039 791 3040 790 3042 794 3043 795 3049 796 3050 795 3052 802 3062 803 3074 806 3087 822 3109 824 3115 825 3116 827 3119 828 3120 829 3121 830 3124 833 3125 835 3128 836 3129 837 3132 840 3134 841 3136 842 3137 843 3140 846 3141 848 3144 849 3145 850 3148 853 3150 854 3152 855 3154 856 3157 823 3160 859 3182 861 3188 862 3190 864 3191 865 3193 866 3194 867 3197 870 3198 872 3201 873 3202 874 3205 877 3207 878 3209 879 3211 880 3214 860 3217 884 3239 886 3245 888 3246 889 3247 890 3250 893 3254 885 3257 897 3258 899 3260 900 3262 901 3265 909 3267 910 3270 913 3271 914 3278 913 3280 946 3281 947 3287 948 3288 947 3290 952 3291 953 3293 955 3294 956 3300 958 3301 959 3305 963 3306 959 3308 967 3309 968 3322 969 3328 970 3329 971 3330 973 3333 974 3336 977 3337 978 3340 981 3341 983 3344 984 3348 987 3349 988 3352 989 3356 992 3362 994 3365 995 3368 998 3369 999 3375 1000 3378 1001 3380 1002 3383 1005 3384 1006 3387 1007 3390 1010 3391 1011 3392 1013 3395 1014 3399 1018 3400 1019 3403 1020 3406 1023 3407 1024 3408 1026 3411 1027 3414 1030 3415 1031 3416 1032 3420 1037 3421 1038 3423 1039 3427 1041 3428 1042 3429 1043 3431 1045 3432 1046 3433 1047 3434 1048 3437 1051 3440 1055 3441 1056 3442 1057 3446 1099 3447 1100 3448 1101 3449 1102 3450 1103 3452 1105 3453 1106 3454 1107 3455 1108 3460 1113 3461 1114 3462 1116 3463 1127 3466 1130 3467 1131 3468 1130 3470 1134 3471 1135 3472 1134 3474 1139 3475 1140 3476 1141 3477 1142 3481 1144 3482 1145 3483 1146 3484 1147 3486 1149 3487 1150 3492 1155 3493 1156 3494 1157 3496 1159 3497 1160 3502 1165 3503 1166 3504 1167 3506 1169 3507 1170 3512 1175 3513 1176 3523 1177 3526 1180 3546 1181 3548 1183 3549 1184 3554 1189 3555 1190 3556 1191 3558 1193 3559 1194 3562 1197 3565 1206 3566 1207 3567 1208 3568 1209 3572 1211 3573 1212 3574 1213 3575 1214 3578 1217 3579 1218 3583 1222 3584 1223 3585 1224 3586 1225 3589 1228 3590 1229 3594 1233 3595 1234 3596 1235 3597 1236 3600 1239 3601 1240 3605 1244 3606 1245 3616 1246 3619 1249 3620 1250 3621 1251 3624 1254 3626 1256 3627 1257 3628 1258 3631 1261 3635 1266 3636 1267 3637 1268 3638 1269 3641 1270 3642 1271 3644 1273 3645 1274 3647 1276 3651 1280 3668 1282 3669 1283 3670 1284 3673 1287 3674 1288 3675 1289 3679 1293 3680 1294 3681 1295 3684 1298 3686 1300 3687 1301 3688 1302 3692 1391 3694 1434 3695 1436 3696 1437 3699 1440 3705 1441 3711 1442 3717 1443 3730 1444 3731 1445 3737 1446 3738 1447 3740 1449 3741 1450 3744 1453 3746 1455 3747 1456 3750 1459 3752 1460 3753 1461 3755 1463 3756 1464 3757 1465 3760 1468 3765 1469 3769 1435 3785 1482 3786 1484 3787 1485 3790 1488 3796 1489 3802 1490 3808 1491 3821 1492 3823 1494 3824 1495 3827 1498 3829 1500 3830 1501 3833 1504 3834 1505 3836 1507 3837 1508 3839 1509 3841 1510 3843 1511 3847 1483 3859 1515 3860 1516 3861 1517 3862 1518 3865 1522 3866 1523 3867 1525 3868 1526 3869 1527 3870 1528 3871 1529 3872 1530 3873 1531 3874 1532 3875 1533 3876 1534 3877 1535 3878 1536 3880 1539 3887 1541 3888 1542 3892 1547 3893 1548 3894 1549 3904 1550 3907 1553 3920 1554 3923 1557 3926 1561 3927 1562 3928 1563 3929 1565 3930 1566 3931 1567 3932 1568 3933 1569 3934 1570 3935 1571 3937 1573 3938 1574 3940 1575 3941 1576 3942 1577 3943 1578 3944 1579 3945 1580 3946 1581 3947 1582 3948 1574 3952 1565 3953 1586 3955 1588 3956 1589 3958 1591 3959 1592 3960 1593 3961 1594 3967 1595 3968 1596 3971 1599 3975 1604 3976 1605 4007 1606 4021 1605 4023 1609 4024 1610 4025 1611 4029 1661 4031 1662 4033 1663 4036 1683 4058 1685 4064 1687 4065 1688 4066 1689 4070 1684 4073 1693 4074 1695 4080 1697 4081 1698 4082 1699 4086 1694 4098 1703 4099 1705 4105 1707 4106 1708 4107 1709 4111 1704 4126 1713 4128 1715 4129 1716 4131 1718 4132 1719 4142 1720 4146 1724 4147 1720 4149 1727 4150 1728 4152 1730 4153 1731 4163 1732 4167 1736 4168 1732 4170 1739 4171 1740 4173 1742 4174 1743 4180 1744 4186 1746 4191 1756 4192 1746 4194 1759 4195 1760 4196 1761 4198 1763 4199 1764 4201 1766 4202 1767 4203 1768 4207 1772 4208 1768 4210 1776 4211 1777 4212 1778 4218 1779 4219 1780 4220 1781 4221 1782 4224 1783 4228 1787 4229 1788 4231 1789 4232 1790 4233 1791 4234 1792 4237 1794 4238 1795 4251 1796 4257 1797 4258 1798 4261 1800 4262 1801 4266 1803 4270 1806 4271 1814 4275 1818 4276 1819 4277 1820 4278 1821 4279 1822 4280 1823 4282 1824 4283 1825 4285 1826 4289 1828 4290 1829 4293 1832 4294 1833 4297 1836 4298 1837 4299 1838 4300 1839 4301 1840 4302 1841 4303 1842 4306 1845 4307 1846 4308 1847 4310 1848 4311 1849 4313 1850 4316 1852 4317 1853 4318 1854 4320 1856 4321 1857 4324 1860 4326 1862 4327 1863 4332 1867 4333 1868 4338 1875 4339 1876 4341 1877 4343 1878 4345 1879 4347 1880 4351 2091 4352 2092 4353 2091 4355 2101 4356 2102 4357 2103 4358 2104 4361 2105 4364 2108 4367 2105 4369 2113 4370 2114 4371 2115 4374 2114 4376 2119 4377 2120 4378 2119 4380 2703 4382 2705 4383 2706 4386 0", {"rules.rivet", 0, "look.rivet", 386, "arena.rivet", 428, "rivet/note.rivet", 722, "rivet/hits.rivet", 736, "fighter.rivet", 797, "combat.rivet", 902, "rivet/round.rivet", 1040, "shots.rivet", 1059, "weapons.rivet", 1382, "round.rivet", 1613, "shop.rivet", 1881, "rivet/time.rivet", 2089, "screen.rivet", 2121, "main.rivet", 2699}, debug.info(1, "l") - 12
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
	rivet_set(), -- Fighter.wins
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

rivet_watch_tag("Beacon", "BasePart", "hp", rivet_shows[31])
rivet_watch_tag("Relay", "BasePart", "side", rivet_shows[32])
rivet_watch_tag("Relay", "BasePart", "hp", rivet_shows[33])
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
local remote_fired = Instance.new("RemoteEvent")
remote_fired.Name = "fired"
remote_fired.Parent = rivet_remotes
local remote_ability_used = Instance.new("RemoteEvent")
remote_ability_used.Name = "ability_used"
remote_ability_used.Parent = rivet_remotes
local remote_ring = Instance.new("RemoteEvent")
remote_ring.Name = "ring"
remote_ring.Parent = rivet_remotes
local remote_fire = Instance.new("RemoteEvent")
remote_fire.Name = "fire"
remote_fire.Parent = rivet_remotes
local remote_use_ability = Instance.new("RemoteEvent")
remote_use_ability.Name = "use_ability"
remote_use_ability.Parent = rivet_remotes
local remote_show_side = Instance.new("RemoteEvent")
remote_show_side.Name = "show_side"
remote_show_side.Parent = rivet_remotes
local remote_show_lobby = Instance.new("RemoteEvent")
remote_show_lobby.Name = "show_lobby"
remote_show_lobby.Parent = rivet_remotes
local remote_show_pick = Instance.new("RemoteEvent")
remote_show_pick.Name = "show_pick"
remote_show_pick.Parent = rivet_remotes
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

	function rivet_pack.show_side(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.show_pick(a1, a2)
		local at = 0

		if a1 == nil then
			buffer.writeu8(out, at, 0)
			at += 1
		else
			buffer.writeu8(out, at, 1)
			buffer.writeu8(out, at + 1, a1)
			at += 2
		end

		buffer.writeu8(out, at, if a2 then 1 else 0)
		at += 1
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

	-- A struct a client reads as `.mine` has a RemoteEvent, by its name.
	local folder = nil

	for _, saved in kinds do
		if saved.mirror then
			if folder == nil then
				folder = Instance.new("Folder")
				folder.Name = "RivetSaved"
			end

			local remote = Instance.new("RemoteEvent")
			remote.Name = saved.name
			remote.Parent = folder
			saved.remote = remote
		end
	end

	if folder ~= nil then
		folder.Parent = game:GetService("ReplicatedStorage")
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

local Soldier = rivet_per_player(function()
	return {pick = nil, ready = false, side = nil, kills = 0, deaths = 0, hurt = 0, broke = 0, shield = 0, fire = 0, ability = 0}
end, { "pick", "ready", "side", "kills", "deaths", "hurt", "broke", "shield", "fire", "ability" })

rivet_per_player_start()
local distance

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

local function rivet_show_Ability(value: number)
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

local function Weapon_all()
	return {0, 1, 2, 3}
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

local function Ability_cooldown(self: number)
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

function rivet_top.Ability_all()
	return {0, 1, 2, 3}
end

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

@native function rivet_top.inside(at: vector, box: {any})
	local box_at: vector = box.at
	local box_size: vector = box.size
	return math.abs(at.X - box_at.X) <= box_size.X / 2 and math.abs(at.Y - box_at.Y) <= box_size.Y / 2 and math.abs(at.Z - box_at.Z) <= box_size.Z / 2
end

@native local function blocked(at: vector, boxes: {any})
	if at.Y < 0 then
		return true
	end

	for _, box: {any} in boxes do
		if rivet_top.inside(at, box) then
			return true
		end
	end

	return false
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
	local _4 = math.round(30 * 2 ^ (level - 2))
	if _4 * 0 ~= 0 then rivet_whole("math.round") end
	return _4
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

local function maybe_color(side: number?)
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

local function ability_color(ability: number)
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

@native local function team_of(side: number)
	if side == 0 then
		return rivet_top.red_team
	else
		return rivet_top.blue_team
	end
end

local function base_x(side: number)
	return if side == 0 then -130 else 130
end

@native local function spawn_at(side: number)
	return Vector3.new(base_x(side) * 0.88, 4, 0)
end

@native local function count(side: number)
	local n: number = 0

	for _, player in rivet_playing() do
		local _5
		local it: {any}? = Soldier.of[player]

		if it ~= nil then
			_5 = it.side
		else
			_5 = nil
		end

		if _5 == side then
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
	local _7
	local it_ = rivet_top.beacon_of(side)

	if it_ ~= nil then
		_7 = rivet_Beacon_hp(it_)
	else
		_7 = nil
	end

	local _6 = _7

	if _6 == nil then
		_6 = 0
	end

	return _6
end

@native local function relays_up(side: number)
	local n: number = 0

	for _, relay_ in rivet_tagged("Relay", "BasePart") do
		if rivet_Relay_side(relay_) == side and rivet_Relay_hp(relay_) > 0 then
			n += 1
		end
	end

	return n
end

rivet_tag_signal("Beacon", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:109", function(beacon_)
	local color: Color3 = side_color(rivet_Beacon_side(beacon_))

	do
		local _8 = Instance.new("Part")
		_8.Name = "Core"
		_8.Shape = Enum.PartType.Ball
		_8.Size = beacon_.Size * 0.7
		_8.CFrame = beacon_.CFrame
		_8.Color = color
		_8.Material = Enum.Material.Neon

		local function _9()
			if rivet_Beacon_hp(beacon_) > 0 then
				_8.Transparency = 0
			else
				_8.Transparency = 1
			end
		end

		rivet_follow(_8, _9, rivet_shows[31])
		_8.Anchored = true
		_8.CanCollide = false
		_8.CanQuery = false
		_8.Parent = beacon_
	end

	do
		local _10 = Instance.new("PointLight")
		_10.Color = color
		_10.Range = 32

		local function _11()
			if rivet_Beacon_hp(beacon_) > 0 then
				_10.Brightness = 3
			else
				_10.Brightness = 0
			end
		end

		rivet_follow(_10, _11, rivet_shows[31])
		_10.Parent = beacon_
	end
end, true))

rivet_tag_signal("Relay", "BasePart", true):Connect(rivet_thread("`on` at arena.rivet:134", function(relay_)
	do
		local _12 = Instance.new("PointLight")

		local function _13()
			_12.Color = side_color(rivet_Relay_side(relay_))
		end

		rivet_follow(_12, _13, rivet_shows[32])
		_12.Range = 16

		local function _14()
			if rivet_Relay_hp(relay_) > 0 then
				_12.Brightness = 2
			else
				_12.Brightness = 0
			end
		end

		rivet_follow(_12, _14, rivet_shows[33])
		_12.Parent = relay_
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

local function relay(side: number, z: number)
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

local function base(side: number)
	do
		local _15 = Instance.new("Part")
		_15.Name = "Base"
		_15.Size = Vector3.new(50, 1, 90)
		_15.CFrame = CFrame.new(Vector3.new(base_x(side) * 0.96, 0.6, 0))
		_15.Color = side_color(side)
		_15.Material = Enum.Material.Glass
		_15.Transparency = 0.4
		_15.Anchored = true
		_15.Parent = workspace
	end

	do
		local _16 = Instance.new("SpawnLocation")
		_16.Name = rivet_show_Side(side) .. "Spawn"
		_16.Size = Vector3.new(10, 1, 10)
		_16.CFrame = CFrame.new(spawn_at(side) - Vector3.new(0, 3, 0))
		_16.TeamColor = team_of(side).TeamColor
		_16.Neutral = false
		_16.AllowTeamChangeOnTouch = false
		_16.Duration = 3
		_16.Anchored = true
		_16.Parent = workspace
	end

	rivet_top.beacon(side)
	relay(side, -36)
	relay(side, 36)
end

@native function rivet_top.build_arena()
	Players.RespawnTime = 5

	do
		local _17 = Instance.new("Part")
		_17.Name = "Field"
		_17.Size = Vector3.new(320, 2, 170)
		_17.CFrame = CFrame.new(Vector3.new(0, -1, 0))
		_17.Color = Color3.fromRGB(64, 92, 70)
		_17.Material = Enum.Material.Grass
		_17.Anchored = true
		_17.Parent = workspace
	end

	for _, box: {any} in covers() do
		do
			local _18 = Instance.new("Part")
			_18.Name = "Cover"
			_18.Size = box.size
			_18.CFrame = CFrame.new(box.at)
			_18.Color = SLATE
			_18.Material = Enum.Material.Concrete
			_18.Anchored = true
			_18.Parent = workspace
		end
	end

	base(0)
	base(1)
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
				local _19 = Instance.new("TextLabel")
				_19.Text = "BEACONS"
				_19.Size = UDim2.new(1, 0, 0.3, 0)
				_19.Position = UDim2.new(0, 0, 0.35, 0)
				_19.BackgroundTransparency = 1
				_19.TextColor3 = GOLD
				_19.TextTransparency = 0.6
				_19.TextScaled = true
				_19.Font = Enum.Font.BuilderSansBold
				_19.Parent = surfacegui
			end
		end

		surfacegui.Parent = part_
	end

	part_.Parent = workspace

	do
		local _20 = Instance.new("SpawnLocation")
		_20.Name = "LobbySpawn"
		_20.Size = Vector3.new(12, 1, 12)
		_20.CFrame = CFrame.new(LOBBY + Vector3.new(0, 0.5, 0))
		_20.Color = LIGHT
		_20.Neutral = true
		_20.Anchored = true
		_20.Parent = workspace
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

@native local function send_to(player, at: vector)
	local character = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if character == nil then
		return
	end

	character:PivotTo(CFrame.new(at))
end

@native function rivet_top.back_to_lobby()
	rivet_reset(Soldier)

	for _, player in rivet_playing() do
		player.Team = nil
		send_to(player, LOBBY + Vector3.new(math.random(-12, 12), 4, math.random(-12, 12)))
	end
end

function rivet_top.ray(from: vector, to: vector, except: {any})
	local params: RaycastParams = RaycastParams.new()
	params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, params)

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

	for _, player in rivet_playing() do
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body == nil then
			continue
		end

		if rivet_child_sure(body, "Humanoid").Health > 0 and vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at) <= reach and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
		end
	end

	local function _21(a, b)
		return distance(a, at) < distance(b, at)
	end

	rivet_sort(near, _21)
	return near
end

function distance(player, at: vector)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return math.huge
	end

	return vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at)
end

Fighter.loaded:Connect(rivet_thread("`on` at fighter.rivet:5", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _22 = Instance.new("Folder")
		_22.Name = "leaderstats"
		_22.Parent = rivet_player
		rivet_board = _22
	end

	do
		local _23 = Instance.new("IntValue")
		_23.Name = "Wins"

		local function _24()
			_23.Value = rivet_it.wins
		end

		rivet_follow(_23, _24, rivet_shows[22])
		_23.Parent = rivet_board
	end

	do
		local _25 = Instance.new("IntValue")
		_25.Name = "Kills"

		local function _26()
			_25.Value = rivet_it.kills
		end

		rivet_follow(_25, _26, rivet_shows[20])
		_25.Parent = rivet_board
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
			remote_tell:FireClient(player, "Your " .. name .. " is at its best")
			return
		end

		local cost: number = upgrade_price(level + 1)
		local fighter_coins: number = fighter.coins

		if fighter_coins < cost then
			remote_tell:FireClient(player, `{name} {level + 1}: {cost} coins, and you have {fighter_coins}`)
			return
		end

		fighter.coins -= cost
		rivet_dirty(Fighter, fighter)
		fighter.guns[weapon] = level + 1
		rivet_dirty(Fighter, fighter)
		remote_tell:FireClient(player, `{name} {level + 1}: every shot hits harder`)
		return
	end

	local cost: number = Weapon_price(weapon)
	local fighter_coins_: number = fighter.coins

	if fighter_coins_ < cost then
		remote_tell:FireClient(player, `The {name}: {cost} coins, and you have {fighter_coins_}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.guns[weapon] = 1
	rivet_dirty(Fighter, fighter)
	fighter.weapon = weapon
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, "The " .. name .. " is yours, and in your hands")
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
		remote_tell:FireClient(player, name .. " is ready on Q")
		return
	end

	local cost: number = Ability_price(ability)
	local fighter_coins__: number = fighter.coins

	if fighter_coins__ < cost then
		remote_tell:FireClient(player, `{name}: {cost} coins, and you have {fighter_coins__}`)
		return
	end

	fighter.coins -= cost
	rivet_dirty(Fighter, fighter)
	fighter.powers[ability] = true
	rivet_dirty(Fighter, fighter)
	fighter.ability = ability
	rivet_dirty(Fighter, fighter)
	remote_tell:FireClient(player, name .. " is yours, ready on Q")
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
		remote_tell:FireClient(player, "Buy the " .. rivet_show_Weapon(weapon) .. " in the shop (B) first")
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
	local _27 = player

	if _27 == nil then
		return nil
	end

	return Soldier.of[_27]
end

@native local function body_of(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return nil
	end

	return if rivet_child_sure(body, "Humanoid").Health > 0 then body else nil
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

@native local function hurt(player, damage_: number, by, with_: string, side: number)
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
	remote_tell:FireClient(taker, `You took down {player.DisplayName}: +{5} coins`)
end

@native function rivet_top.hit_beacon(beacon_, damage_: number, by)
	local beacon_hp__: number = rivet_Beacon_hp(beacon_)

	if beacon_hp__ <= 0 then
		return
	end

	local taken: number = math.min(beacon_hp__, beacon_damage(damage_, relays_up(rivet_Beacon_side(beacon_))))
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
	local _28 = math.round(full * Weapon_gun(shot.weapon).walls)
	if _28 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _28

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
		local _29
		local it___: {any}? = Soldier.of[player]

		if it___ ~= nil then
			_29 = it___.side
		else
			_29 = nil
		end

		if _29 ~= enemy then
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
			hurt(player, hit, shot.by, rivet_top.with(shot), shot.side)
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
	local _30 = math.round(power(shot) * g.walls)
	if _30 * 0 ~= 0 then rivet_whole("math.round") end
	local walls: number = _30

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
		local _31
		local it______: {any}? = Soldier.of[player]

		if it______ ~= nil then
			_31 = it______.side
		else
			_31 = nil
		end

		if _31 ~= enemy or shot.last == player then
			continue
		end

		if g.splash > 0 then
			land(shot)
			return
		end

		hurt(player, power(shot), shot.by, rivet_top.with(shot), shot.side)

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
		local _32 = 0

		for _33 = 1, #shots do
			local shot = shots[_33]

			if not shot.done then
				_32 += 1
				shots[_32] = shot
			end
		end

		for _33 = #shots, _32 + 1, -1 do
			shots[_33] = nil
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
	local now: number = os.clock()

	if now < soldier_.fire then
		return
	end

	local hand: vector = root.Position + Vector3.new(0, 1.5, 0)

	if vector.magnitude(at - hand) < 1 then
		return
	end

	local g_wait: number = g.wait
	soldier_.fire = now + g_wait
	remote_fired:FireClient(player, g_wait)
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

	local now: number = os.clock()

	if now < soldier_.ability then
		return
	end

	soldier_.ability = now + Ability_cooldown(ability)
	remote_ability_used:FireClient(player, Ability_cooldown(ability))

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
		local _34 = Instance.new("WeldConstraint")
		_34.Part0 = root
		_34.Part1 = bubble
		_34.Parent = bubble
	end

	task.delay(4, rivet_thread("`after` at weapons.rivet:159", function()
		bubble:Destroy()
	end, true))
end

@native function rivet_top.mend(root, side: number)
	for _, player in players_near(root.Position, 18, {}) do
		local _35
		local it_________: {any}? = Soldier.of[player]

		if it_________ ~= nil then
			_35 = it_________.side
		else
			_35 = nil
		end

		if _35 ~= side then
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
			local _36 = Instance.new("Part")
			_36.Name = "Eye"
			_36.Shape = Enum.PartType.Ball
			_36.Size = Vector3.new(1.6, 1.6, 1.6)
			_36.CFrame = CFrame.new(Vector3.new(at.X, 4.4, at.Z))
			_36.Color = ability_color(3)
			_36.Material = Enum.Material.Neon
			_36.Anchored = true
			_36.CanCollide = false
			_36.Parent = part
		end
	end

	part.Parent = workspace
	local turret = rivet_tag(part, "Turret", "side", rivet_names_Side[side + 1], "hp", 80)

	task.spawn(rivet_until(coroutine.create(rivet_thread("`spawn` at weapons.rivet:206", @native function()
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
	local _37 = players_near(from, 70, {})

	local function _38(p)
		local _39
		local it___________: {any}? = Soldier.of[p]

		if it___________ ~= nil then
			_39 = it___________.side
		else
			_39 = nil
		end

		return _39 == enemy
	end

	local _40 = _38
	local _41 = nil

	for _, _42 in _37 do
		if _40(_42) then
			_41 = _42
			break
		end
	end

	local player = _41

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
		remote_show_pick:FireClient(player, rivet_pack.show_pick(side, soldier_.ready))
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
		remote_show_pick:FireClient(player, rivet_pack.show_pick(nil, soldier_.ready))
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
		remote_show_pick:FireClient(player, rivet_pack.show_pick(soldier_.pick, ok))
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
		local _43
		local it______________: {any}? = Soldier.of[player]

		if it______________ ~= nil then
			_43 = it______________.pick
		else
			_43 = nil
		end

		if _43 == side then
			n += 1
		end
	end

	return n
end

@native function rivet_top.ready_count()
	local n: number = 0

	for _, player in rivet_playing() do
		local _44
		local it_______________: {any}? = Soldier.of[player]

		if it_______________ ~= nil then
			_44 = it_______________.ready
		else
			_44 = nil
		end

		if _44 == true then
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
		player.Team = team_of(side)
		local _45 = buffer.create(1)
		buffer.writeu8(_45, 0, side)
		remote_show_side:FireClient(player, _45)
		send_to(player, spawn_at(side) + Vector3.new(math.random(-6, 6), 0, math.random(-10, 10)))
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
			rivet_show(rivet_shows[22])
			rivet_dirty(Fighter, fighter)
		elseif won ~= nil then
			fighter.losses += 1
			rivet_dirty(Fighter, fighter)
		end

		local result: string = if won == nil then "A draw" else if won == side then "Your beacon held. You win!" else rivet_show_Side(side) .. " lost this one"
		remote_tell:FireClient(player, `{result} +{coins} coins`)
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

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at round.rivet:215", @native function(dt: number)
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
	remote_show_lobby:FireAllClients()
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

task.spawn(rivet_every(0.25, rivet_thread("`every` at round.rivet:262", function()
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
end, true)))

@native function rivet_top.whole_clock(whole: number)
	return if whole < 3600 then string.format("%d:%02d", whole // 60, whole % 60) else string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

@native function rivet_top.clock(seconds: number, places: number)
	if places > 0 then
		local scale: number = 10 ^ places
		local _46 = math.floor(math.max(seconds, 0) * scale + 1e-6)
		if _46 * 0 ~= 0 then rivet_whole("math.floor") end
		local ticks: number = _46
		return string.format(`%s.%0{places}d`, rivet_top.whole_clock(ticks // scale), ticks % scale)
	end

	local _47 = math.floor(math.max(seconds, 0) + 1e-6)
	if _47 * 0 ~= 0 then rivet_whole("math.floor") end
	return rivet_top.whole_clock(_47)
end

@native local function clock_to(ends: number, places: number)
	local scale: number = 10 ^ places
	local _48 = math.ceil((ends - workspace:GetServerTimeNow()) * scale - 1e-6)
	if _48 * 0 ~= 0 then rivet_whole("math.ceil") end
	return rivet_top.clock(_48 / scale, places)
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
			all = Weapon_all,
		},
		Ability = {
			Dash = 0,
			Shield = 1,
			Mend = 2,
			Turret = 3,
			says = rivet_top.Ability_says,
			cooldown = Ability_cooldown,
			price = Ability_price,
			all = rivet_top.Ability_all,
		},
	},
	["look"] = {
		side_color = side_color,
		maybe_color = maybe_color,
		shot_size = rivet_top.shot_size,
		ability_color = ability_color,
	},
	["arena"] = {
		team_of = team_of,
		base_x = base_x,
		spawn_at = spawn_at,
		count = count,
		beacon_of = rivet_top.beacon_of,
		beacon_hp = beacon_hp,
		relays_up = relays_up,
		build_arena = rivet_top.build_arena,
		mend_field = rivet_top.mend_field,
		send_to = send_to,
		back_to_lobby = rivet_top.back_to_lobby,
	},
	["combat"] = {
		body_of = body_of,
		shielded = rivet_top.shielded,
		hurt = hurt,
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
